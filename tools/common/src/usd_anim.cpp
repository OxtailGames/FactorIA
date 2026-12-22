// UsdSkel skeletons as joint nodes, and the one clip of the file: animated transforms, the SkelAnimation of each
// skeleton and the weights of its blend shapes, with the stage's time codes turned into seconds (usd_import.h).
#include <algorithm>
#include <cmath>
#include <format>

#include "usd_import.h"

namespace fa::usd {

namespace {

// Whole time codes are keyed too (angles interpolate differently from rotations), up to this many per prim.
constexpr double kMaxBakedFrames = 20000;
constexpr double kMaxTimeCode = 1e12;  // whole time codes are only counted out this far from 0

std::vector<DMat> matrices(const ValuePtr& v, std::size_t count) {
    std::vector<DMat> out;
    if (!v || v->kind != Value::Kind::Number || v->numbers.size() < count * 16) return out;
    out.resize(count);
    for (std::size_t j = 0; j < count; ++j)
        for (std::size_t i = 0; i < 16; ++i) out[j].m[i] = v->numbers[j * 16 + i];
    return out;
}

// The stage times of an attribute's samples.
void add_times(const Attribute& a, std::set<double>& out) {
    if (!a.animated()) return;
    for (const auto& [time, value] : a.property->samples) out.insert(a.site->offset + a.site->scale * time);
}

struct SkelClip {
    const Skeleton* skeleton = nullptr;
    Attribute translations, rotations, scales;
    std::vector<int> map;  // skeleton joint -> index in the animation (-1: not animated)
    std::set<double> times;
};

struct MorphClip {
    const MorphUse* use = nullptr;
    Attribute weights;
    std::vector<int> map;  // target -> index in the animation
    std::set<double> times;
};

struct XformClip {
    int node = -1;
    const Prim* prim = nullptr;
    std::set<double> times;
};

}  // namespace

Result<Skeleton*> Importer::skeleton(const std::string& path, int parent, const Context& context) {
    // A skeleton inside a prototype is a new one in every copy of it.
    const bool copied = context.copy != 0 && path_within(path, context.prototype);
    const std::string key = copied ? path + '#' + std::to_string(context.copy) : path;
    if (const auto it = skeletons.find(key); it != skeletons.end()) {
        if (it->second.animation.empty()) it->second.animation = context.animation;
        return &it->second;
    }
    auto found = stage.find(path);
    if (!found.ok()) return found.error();
    Prim* prim = *found;
    if (!prim || prim->typeName != "Skeleton") return static_cast<Skeleton*>(nullptr);
    const ValuePtr joints = value(*prim, "joints");
    if (!joints || joints->texts.empty()) {
        warn(std::format("{}: a skeleton without joints is left out.", path));
        return static_cast<Skeleton*>(nullptr);
    }
    const std::size_t count = joints->texts.size();
    if (auto fits = check_import_limit(budget.limits, ImportLimit::Nodes, out.scene.nodes.size() + count + 1, file,
                                       "nodes with the joints of " + path);
        !fits.ok())
        return fits.error();

    Skeleton s;
    if (parent >= 0) {
        s.node = parent;
    } else if (const auto it = nodeOfPath.find(path); it != nodeOfPath.end()) {
        s.node = it->second;
    } else {
        // Not part of the imported tree (hidden, or outside it): a root node where the stage puts it.
        DMat world;
        for (const Prim* at = prim; at && at->parent; at = at->parent) {
            bool reset = false;
            world = local_transform(*at, nullptr, reset) * world;
            if (reset) break;
        }
        auto node = add_node(prim->name, -1);
        if (!node.ok()) return node.error();
        place(out.scene.nodes[std::size_t(*node)], world, path);
        s.node = *node;
    }
    // Joint names are copied into every skeleton made from them.
    std::size_t bytes = 0;
    for (const std::string& joint : joints->texts) {
        if (joint.size() > kMaxPathBytes)
            return error(path, std::format("a joint name is longer than {} bytes.", kMaxPathBytes));
        bytes += joint.size() + sizeof(std::string);
    }
    if (auto r = budget.take(bytes * 2, path); !r.ok()) return r.error();
    s.joints = joints->texts;

    std::map<std::string_view, std::size_t> index;
    for (std::size_t j = 0; j < count; ++j)
        if (!index.emplace(s.joints[j], j).second) return error(path, "joints names '" + s.joints[j] + "' twice.");
    std::vector<int> above(count, -1);
    std::vector<std::size_t> depth(count, 0), order(count);
    for (std::size_t j = 0; j < count; ++j) {
        order[j] = j;
        depth[j] = std::size_t(std::count(s.joints[j].begin(), s.joints[j].end(), '/'));
        std::string_view name = s.joints[j];
        while (name.find('/') != std::string_view::npos) {
            name = name.substr(0, name.find_last_of('/'));
            if (const auto it = index.find(name); it != index.end()) {
                above[j] = int(it->second);
                break;
            }
        }
    }
    std::stable_sort(order.begin(), order.end(), [&](std::size_t a, std::size_t b) { return depth[a] < depth[b]; });

    const std::vector<DMat> bind = matrices(value(*prim, "bindTransforms"), count);
    const std::vector<DMat> rest = matrices(value(*prim, "restTransforms"), count);
    if (bind.empty() && rest.empty())
        warn(std::format("{}: no bindTransforms and no restTransforms for its {} joints.", path, count));
    std::vector<DMat> local(count), global(count);
    for (const std::size_t j : order) {
        if (!rest.empty()) {
            local[j] = rest[j];
        } else if (!bind.empty()) {
            DMat inverse;
            if (above[j] < 0)
                local[j] = bind[j];
            else if (bind[std::size_t(above[j])].inverse(inverse))
                local[j] = inverse * bind[j];
        }
        global[j] = above[j] < 0 ? local[j] : global[std::size_t(above[j])] * local[j];
    }
    s.bind = bind.empty() ? global : bind;
    for (std::size_t j = 0; j < count; ++j) {
        auto node = add_node(std::string(path_name(s.joints[j])), s.node);
        if (!node.ok()) return node.error();
        place(out.scene.nodes[std::size_t(*node)], local[j], path);
        s.nodes.push_back(*node);
    }
    for (std::size_t j = 0; j < count; ++j)
        if (above[j] >= 0) out.scene.nodes[std::size_t(s.nodes[j])].parent = s.nodes[std::size_t(above[j])];

    for (const Prim* at = prim; at && s.animation.empty(); at = at->parent)
        if (const auto targets = stage.targets(*at, "skel:animationSource"); !targets.empty())
            s.animation = targets.front();
    if (s.animation.empty()) s.animation = context.animation;
    return &skeletons.emplace(key, std::move(s)).first->second;
}

Result<void> Importer::build_clip() {
    if (!options.animations) return {};
    auto animation = [this](const std::string& path) -> Result<Prim*> {
        if (path.empty()) return static_cast<Prim*>(nullptr);
        auto found = stage.find(path);
        if (!found.ok()) return found.error();
        if (!*found || (*found)->typeName != "SkelAnimation") {
            warn(std::format("The animation source <{}> is not a SkelAnimation that exists.", path));
            return static_cast<Prim*>(nullptr);
        }
        return *found;
    };

    std::vector<XformClip> xforms;
    for (const auto& [node, prim] : animatedNodes) {
        XformClip c{node, prim, {}};
        if (const ValuePtr order = value(*prim, "xformOpOrder"))
            for (std::string_view op : order->texts) {
                if (op.starts_with("!invert!")) op.remove_prefix(8);
                add_times(stage.attribute(*prim, op), c.times);
            }
        if (!c.times.empty()) {
            // Counted with an integer: near 2^53 `t + 1` is `t` again, and a loop over doubles would never end.
            const double first = std::ceil(*c.times.begin()), last = std::floor(*c.times.rbegin());
            if (std::fabs(first) <= kMaxTimeCode && std::fabs(last) <= kMaxTimeCode && last - first <= kMaxBakedFrames)
                for (int i = 0, n = int(last - first); i <= n; ++i) c.times.insert(first + double(i));
            xforms.push_back(std::move(c));
        }
    }

    std::vector<SkelClip> skels;
    for (const auto& [path, sk] : skeletons) {
        auto prim = animation(sk.animation);
        if (!prim.ok()) return prim.error();
        if (!*prim) continue;
        const ValuePtr joints = value(**prim, "joints");
        if (!joints) continue;
        std::map<std::string_view, int> at;
        for (std::size_t j = 0; j < joints->texts.size(); ++j) at.emplace(joints->texts[j], int(j));
        SkelClip c;
        c.skeleton = &sk;
        c.translations = stage.attribute(**prim, "translations");
        c.rotations = stage.attribute(**prim, "rotations");
        c.scales = stage.attribute(**prim, "scales");
        for (const std::string& joint : sk.joints) {
            const auto it = at.find(joint);
            c.map.push_back(it == at.end() ? -1 : it->second);
        }
        add_times(c.translations, c.times);
        add_times(c.rotations, c.times);
        add_times(c.scales, c.times);
        skels.push_back(std::move(c));
    }

    std::vector<MorphClip> morphs;
    for (const MorphUse& use : morphUses) {
        auto prim = animation(use.animation);
        if (!prim.ok()) return prim.error();
        if (!*prim) continue;
        const ValuePtr shapes = value(**prim, "blendShapes");
        if (!shapes) continue;
        MorphClip c;
        c.use = &use;
        c.weights = stage.attribute(**prim, "blendShapeWeights");
        for (const std::string& name : use.names) {
            const auto it = std::find(shapes->texts.begin(), shapes->texts.end(), name);
            c.map.push_back(it == shapes->texts.end() ? -1 : int(it - shapes->texts.begin()));
        }
        add_times(c.weights, c.times);
        morphs.push_back(std::move(c));
    }

    // Seconds count from the stage's startTimeCode, or from the first key when it is earlier or there is none.
    double origin = hasStartTime ? startTime : HUGE_VAL;
    for (const XformClip& c : xforms) origin = std::min(origin, *c.times.begin());
    for (const SkelClip& c : skels)
        if (!c.times.empty()) origin = std::min(origin, *c.times.begin());
    for (const MorphClip& c : morphs)
        if (!c.times.empty()) origin = std::min(origin, *c.times.begin());

    AnimClip clip;
    clip.name = options.clipName;
    // The times of a source as the seconds of the clip, each later than the one before as a float.
    auto seconds = [&](const std::set<double>& times, std::vector<double>& codes) {
        std::vector<float> out_;
        for (const double t : times) {
            const float s = float((t - origin) / timeCodesPerSecond);
            if (!std::isfinite(s) || s < 0 || (!out_.empty() && s <= out_.back())) continue;
            out_.push_back(s);
            codes.push_back(t);
        }
        return out_;
    };
    auto add = [&clip](int node, AnimPath path, const std::vector<float>& times, std::vector<float> values, int width) {
        AnimChannel channel;
        channel.node = node;
        channel.path = path;
        channel.times = times;
        channel.values = std::move(values);
        channel.width = width;
        clip.duration = std::max(clip.duration, times.back());
        clip.channels.push_back(std::move(channel));
    };
    // A rotation key takes the sign closest to the one before.
    auto push_quat = [](std::vector<float>& to, Quat q) {
        if (to.size() >= 4) {
            const float* p = to.data() + to.size() - 4;
            if (p[0] * q.x + p[1] * q.y + p[2] * q.z + p[3] * q.w < 0) q = {-q.x, -q.y, -q.z, -q.w};
        }
        to.insert(to.end(), {q.x, q.y, q.z, q.w});
    };

    for (const XformClip& c : xforms) {
        std::vector<double> codes;
        const std::vector<float> times = seconds(c.times, codes);
        if (times.empty()) continue;
        if (auto r = budget.take(times.size() * 10 * sizeof(float), c.prim->path); !r.ok()) return r;
        const GltfSceneNode rest = out.scene.nodes[std::size_t(c.node)];
        std::vector<float> t, r, s;
        bool moves = false, turns = false, grows = false;
        auto differs = [](float a, float b) { return std::fabs(a - b) > 1e-6f * std::max(1.0f, std::fabs(b)); };
        for (const double code : codes) {
            bool reset = false;
            GltfSceneNode at;
            place(at, local_transform(*c.prim, &code, reset), c.prim->path);
            t.insert(t.end(), {at.translation.x, at.translation.y, at.translation.z});
            s.insert(s.end(), {at.scale.x, at.scale.y, at.scale.z});
            push_quat(r, at.rotation);
            moves = moves || differs(at.translation.x, rest.translation.x) ||
                    differs(at.translation.y, rest.translation.y) || differs(at.translation.z, rest.translation.z);
            grows = grows || differs(at.scale.x, rest.scale.x) || differs(at.scale.y, rest.scale.y) ||
                    differs(at.scale.z, rest.scale.z);
            const float dot = at.rotation.x * rest.rotation.x + at.rotation.y * rest.rotation.y +
                              at.rotation.z * rest.rotation.z + at.rotation.w * rest.rotation.w;
            turns = turns || std::fabs(dot) < 1.0f - 1e-7f;
        }
        if (moves) add(c.node, AnimPath::Translation, times, std::move(t), 1);
        if (turns) add(c.node, AnimPath::Rotation, times, std::move(r), 1);
        if (grows) add(c.node, AnimPath::Scale, times, std::move(s), 1);
    }

    for (const SkelClip& c : skels) {
        std::vector<double> codes;
        const std::vector<float> times = seconds(c.times, codes);
        const std::size_t joints = c.skeleton->nodes.size();
        if (auto r = budget.take(std::max<std::size_t>(times.size(), 1) * joints * 10 * sizeof(float),
                                 c.skeleton->animation);
            !r.ok())
            return r;
        std::vector<std::vector<float>> t(joints), r(joints), s(joints);
        auto sample = [&](const double* code) {
            const ValuePtr tv = code ? c.translations.at(*code) : c.translations.rest();
            const ValuePtr rv = code ? c.rotations.at(*code) : c.rotations.rest();
            const ValuePtr sv = code ? c.scales.at(*code) : c.scales.rest();
            for (std::size_t j = 0; j < joints; ++j) {
                if (c.map[j] < 0) continue;
                const std::size_t a = std::size_t(c.map[j]);
                GltfSceneNode pose = out.scene.nodes[std::size_t(c.skeleton->nodes[j])];
                if (tv && tv->numbers.size() >= a * 3 + 3)
                    pose.translation = D3{tv->numbers[a * 3], tv->numbers[a * 3 + 1], tv->numbers[a * 3 + 2]}.vec3();
                if (rv && rv->numbers.size() >= a * 4 + 4) {
                    DQuat q{rv->numbers[a * 4], rv->numbers[a * 4 + 1], rv->numbers[a * 4 + 2], rv->numbers[a * 4 + 3]};
                    const double length = std::sqrt(q.x * q.x + q.y * q.y + q.z * q.z + q.w * q.w);
                    if (length > 1e-12)
                        pose.rotation = DQuat{q.x / length, q.y / length, q.z / length, q.w / length}.quat();
                }
                if (sv && sv->numbers.size() >= a * 3 + 3)
                    pose.scale = D3{sv->numbers[a * 3], sv->numbers[a * 3 + 1], sv->numbers[a * 3 + 2]}.vec3();
                if (!code) {
                    out.scene.nodes[std::size_t(c.skeleton->nodes[j])] = pose;
                    continue;
                }
                t[j].insert(t[j].end(), {pose.translation.x, pose.translation.y, pose.translation.z});
                s[j].insert(s[j].end(), {pose.scale.x, pose.scale.y, pose.scale.z});
                push_quat(r[j], pose.rotation);
            }
        };
        if (times.empty()) {
            sample(nullptr);  // one pose: the joints take it
            continue;
        }
        for (const double code : codes) sample(&code);
        for (std::size_t j = 0; j < joints; ++j) {
            if (c.map[j] < 0) continue;
            const int node = c.skeleton->nodes[j];
            if (c.translations) add(node, AnimPath::Translation, times, std::move(t[j]), 1);
            if (c.rotations) add(node, AnimPath::Rotation, times, std::move(r[j]), 1);
            if (c.scales) add(node, AnimPath::Scale, times, std::move(s[j]), 1);
        }
    }

    for (const MorphClip& c : morphs) {
        GltfSceneMesh& mesh = out.scene.meshes[std::size_t(c.use->mesh)];
        const std::size_t targets = c.use->names.size();
        auto weight = [&](const ValuePtr& v, std::size_t target) {
            const int a = c.map[target];
            return a >= 0 && v && std::size_t(a) < v->numbers.size() ? float(v->numbers[std::size_t(a)]) : 0.0f;
        };
        const ValuePtr rest = c.weights.rest();
        for (std::size_t i = 0; i < targets; ++i) mesh.morphs.targets[i].defaultWeight = weight(rest, i);
        std::vector<double> codes;
        const std::vector<float> times = seconds(c.times, codes);
        if (times.empty()) continue;
        if (auto r = budget.take(times.size() * targets * sizeof(float), c.use->animation); !r.ok()) return r;
        std::vector<float> values;
        for (const double code : codes) {
            const ValuePtr v = c.weights.at(code);
            for (std::size_t i = 0; i < targets; ++i) values.push_back(weight(v, i));
        }
        add(c.use->node, AnimPath::Weights, times, std::move(values), int(targets));
        clip.channels.back().targetNames = c.use->names;
    }

    if (!clip.channels.empty()) out.scene.clips.push_back(std::move(clip));
    return {};
}

}  // namespace fa::usd
