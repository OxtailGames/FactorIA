#include "mmd_motion.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <numeric>

#include "fa/core/det_math.h"
#include "mmd_import.h"  // kRigExtras
#include "mmd_reader.h"  // kMaxNumber

namespace fa::mmd {

namespace {

constexpr std::size_t kMaxRigBones = 65536;

// ---- reading the extras ------------------------------------------------------------------------------------------

const Json* member(const Json& object, const char* key) {
    if (!object.is_object()) return nullptr;
    const auto it = object.find(key);
    return it == object.end() ? nullptr : &*it;
}

bool number(const Json* j, float& out) {
    if (!j || !j->is_number()) return false;
    const double v = j->get<double>();
    if (!(std::abs(v) <= double(kMaxNumber))) return false;
    out = float(v);
    return true;
}

// An index into a list of `count`; -1 when it is missing or out of range.
int index_of(const Json* j, std::size_t count) {
    if (!j || !j->is_number_integer()) return -1;
    const long long v = j->get<long long>();
    return v >= 0 && v < static_cast<long long>(count) ? int(v) : -1;
}

std::string text(const Json* j) { return j && j->is_string() ? j->get<std::string>() : std::string(); }

template <std::size_t N>
bool numbers(const Json* j, std::array<float, N>& out) {
    if (!j || !j->is_array() || j->size() != N) return false;
    for (std::size_t i = 0; i < N; ++i)
        if (!number(&(*j)[i], out[i])) return false;
    return true;
}

bool vec3(const Json* j, Vec3& out) {
    std::array<float, 3> v{};
    if (!numbers(j, v)) return false;
    out = {v[0], v[1], v[2]};
    return true;
}

bool flag(const Json* j) { return j && j->is_boolean() && j->get<bool>(); }

bool read_bone(const Json& j, std::size_t count, Bone& b) {
    b.name = text(member(j, "original"));
    if (!vec3(member(j, "position"), b.position)) return false;
    b.parent = index_of(member(j, "parent"), count);
    float v = 0.0f;
    if (number(member(j, "layer"), v)) b.layer = int(clamp(v, -1000000.0f, 1000000.0f));
    b.afterPhysics = flag(member(j, "afterPhysics"));
    b.translatable = flag(member(j, "translatable"));
    if (const Json* a = member(j, "append")) {
        b.appendSource = index_of(member(*a, "source"), count);
        if (number(member(*a, "ratio"), v)) b.appendRatio = clamp(v, -10.0f, 10.0f);
        b.appendRotate = flag(member(*a, "rotate"));
        b.appendTranslate = flag(member(*a, "translate"));
        b.appendLocal = flag(member(*a, "local"));
    }
    if (const Json* ik = member(j, "ik")) {
        b.ikTarget = index_of(member(*ik, "target"), count);
        if (number(member(*ik, "loops"), v)) b.ikLoops = int(clamp(v, 0.0f, float(kMaxIkLoops)));
        if (number(member(*ik, "limit"), v)) b.ikLimit = clamp(v, 0.0f, 2.0f * kPi);
        const Json* links = member(*ik, "links");
        if (links && links->is_array())
            for (const Json& l : *links) {
                IkLink link;
                link.bone = index_of(member(l, "bone"), count);
                if (link.bone < 0 || b.links.size() >= kMaxIkLinks) continue;
                link.limited = vec3(member(l, "min"), link.min) && vec3(member(l, "max"), link.max);
                b.links.push_back(link);
            }
    }
    return true;
}

// ---- the solver --------------------------------------------------------------------------------------------------

float component(Vec3 v, int axis) { return axis == 0 ? v.x : axis == 1 ? v.y : v.z; }
Vec3 axis_vector(int axis) { return {axis == 0 ? 1.0f : 0.0f, axis == 1 ? 1.0f : 0.0f, axis == 2 ? 1.0f : 0.0f}; }

// A turn of `radians` about a unit axis.
Quat turn(Vec3 axis, float radians) {
    const float half = radians * 0.5f, s = det::sin(half);
    return {axis.x * s, axis.y * s, axis.z * s, det::cos(half)};
}

// The one axis a limited link turns about (a knee), or -1.
int hinge_axis(const IkLink& link) {
    if (!link.limited) return -1;
    int axis = -1, moving = 0;
    for (int a = 0; a < 3; ++a)
        if (component(link.min, a) != 0.0f || component(link.max, a) != 0.0f) {
            axis = a;
            ++moving;
        }
    return moving == 1 ? axis : -1;
}

}  // namespace

Quat share(Quat q, float ratio) {
    if (q.w < 0.0f) q = {-q.x, -q.y, -q.z, -q.w};
    if (ratio < 0.0f) {
        q = q.conjugate();
        ratio = -ratio;
    }
    return normalize(slerp(Quat{}, q, ratio));
}

Result<Rig> read_rig(const Json& gltf, std::string_view file) {
    const auto wrong = [&](std::string_view what) {
        return make_error(std::format("'{}' {}.", file, what),
                          "Name the .glb that assets.import wrote for a .pmx or .pmd (import the model again if it was "
                          "edited).");
    };
    const Json* nodes = member(gltf, "nodes");
    const Json* data = nullptr;
    Rig rig;
    if (nodes && nodes->is_array())
        for (const Json& node : *nodes) {
            const Json* extras = member(node, "extras");
            data = extras ? member(*extras, kRigExtras) : nullptr;
            if (data) {
                rig.meshNode = text(member(node, "name"));
                break;
            }
        }
    if (!data) return wrong("was not imported from a MikuMikuDance model: it has no \"factoriaMmd\" data");
    float scale = 0.0f;
    if (!number(member(*data, "scale"), scale) || !(scale > 0.0f)) return wrong("has no usable scale in its MMD data");
    rig.scale = scale;
    const Json* bones = member(*data, "bones");
    if (!bones || !bones->is_array() || bones->empty()) return wrong("has no bones in its MMD data");
    if (bones->size() > kMaxRigBones) return wrong("has too many bones in its MMD data");
    for (const Json& j : *bones) {
        Bone b;
        const std::string node = text(member(j, "name"));
        if (node.empty() || !read_bone(j, bones->size(), b)) return wrong("has a damaged bone in its MMD data");
        rig.bones.push_back(std::move(b));
        rig.nodes.push_back(node);
    }
    // Parents must lead to a root: 0 not looked at, 1 on the path walked now, 2 known good.
    std::vector<char> state(rig.bones.size(), 0);
    for (std::size_t i = 0; i < rig.bones.size(); ++i) {
        int p = int(i);
        while (p >= 0 && state[std::size_t(p)] == 0) {
            state[std::size_t(p)] = 1;
            p = rig.bones[std::size_t(p)].parent;
        }
        if (p >= 0 && state[std::size_t(p)] == 1) return wrong("has a loop of bone parents in its MMD data");
        for (p = int(i); p >= 0 && state[std::size_t(p)] == 1; p = rig.bones[std::size_t(p)].parent)
            state[std::size_t(p)] = 2;
    }
    if (const Json* morphs = member(*data, "morphs"); morphs && morphs->is_array())
        for (const Json& j : *morphs) {
            RigMorph m{text(member(j, "name")), text(member(j, "original"))};
            if (!m.name.empty()) rig.morphs.push_back(std::move(m));
        }
    if (const Json* morphs = member(*data, "boneMorphs"); morphs && morphs->is_array()) {
        std::size_t offsets = 0;
        for (const Json& j : *morphs) {
            RigBoneMorph m;
            m.original = text(member(j, "original"));
            const Json* list = member(j, "bones");
            if (list && list->is_array())
                for (const Json& o : *list) {
                    BoneOffset offset;
                    offset.bone = index_of(member(o, "bone"), rig.bones.size());
                    std::array<float, 4> q{};
                    if (offset.bone < 0 || !vec3(member(o, "translation"), offset.translation) ||
                        !numbers(member(o, "rotation"), q))
                        continue;
                    offset.rotation = normalize(Quat{q[0], q[1], q[2], q[3]});
                    m.bones.push_back(offset);
                }
            offsets += m.bones.size();
            if (offsets > kMaxRigBones) return wrong("has too many bone morph offsets in its MMD data");
            rig.boneMorphs.push_back(std::move(m));
        }
    }
    return rig;
}

Solver::Solver(const Rig& rig)
    : rig_(rig), order_(rig.bones.size()), appendRotation_(rig.bones.size()), ik_(rig.bones.size()),
      appendTranslation_(rig.bones.size()) {
    std::iota(order_.begin(), order_.end(), 0);
    std::stable_sort(order_.begin(), order_.end(), [&](int a, int b) {
        const Bone& x = rig_.bones[std::size_t(a)];
        const Bone& y = rig_.bones[std::size_t(b)];
        return x.afterPhysics != y.afterPhysics ? y.afterPhysics : x.layer < y.layer;
    });
}

Quat Solver::rotation_of(int bone) const {
    const std::size_t b = std::size_t(bone);
    return normalize(ik_[b] * (animated_[b].rotation * appendRotation_[b]));
}

Vec3 Solver::translation_of(int bone) const {
    return animated_[std::size_t(bone)].translation + appendTranslation_[std::size_t(bone)];
}

void Solver::global(int bone, Vec3& position, Quat& rotation) const {
    position = Vec3{};
    rotation = Quat{};
    for (int b = bone; b >= 0; b = rig_.bones[std::size_t(b)].parent) {
        const Bone& at = rig_.bones[std::size_t(b)];
        const Vec3 offset = at.parent < 0 ? at.position : at.position - rig_.bones[std::size_t(at.parent)].position;
        const Quat local = rotation_of(b);
        position = offset + translation_of(b) + local.rotate(position);
        rotation = local * rotation;
    }
}

int Solver::depth(int bone) const {
    int out = 0;
    for (int b = bone; b >= 0; b = rig_.bones[std::size_t(b)].parent) ++out;
    return out;
}

std::uint64_t Solver::frame_cost() const {
    std::uint64_t cost = rig_.bones.size();
    for (std::size_t i = 0; i < rig_.bones.size() && cost < (std::uint64_t{1} << 40); ++i) {
        const Bone& b = rig_.bones[i];
        if (b.ikTarget < 0 || b.links.empty()) continue;
        const std::uint64_t walk = 2u * std::uint64_t(depth(b.ikTarget)) + std::uint64_t(depth(int(i)));
        cost += std::uint64_t(b.ikLoops) * b.links.size() * walk;
    }
    return cost;
}

void Solver::solve_ik(int index) {
    const Bone& bone = rig_.bones[std::size_t(index)];
    const int target = bone.ikTarget;
    const float limit = bone.ikLimit > 0.0f ? bone.ikLimit : kPi;
    for (const IkLink& link : bone.links) ik_[std::size_t(link.bone)] = Quat{};
    for (int loop = 0; loop < bone.ikLoops; ++loop) {
        for (std::size_t at = 0; at < bone.links.size(); ++at) {
            const IkLink& link = bone.links[at];
            if (link.bone == target) continue;
            // The most a link turns in one round grows with its place in the chain.
            const float most = std::min(limit * float(at + 1), kPi);
            Vec3 goal, reach, pivot;
            Quat unused, frame;
            global(index, goal, unused);
            global(target, reach, unused);
            global(link.bone, pivot, frame);
            // Both directions in the link's own axes.
            const Vec3 from = frame.conjugate().rotate(reach - pivot);
            const Vec3 to = frame.conjugate().rotate(goal - pivot);
            const std::size_t l = std::size_t(link.bone);
            const Quat base = normalize(animated_[l].rotation * appendRotation_[l]);
            Quat total = rotation_of(link.bone);
            const int hinge = hinge_axis(link);
            if (hinge >= 0) {
                const Vec3 axis = axis_vector(hinge);
                float angle = 2.0f * det::atan2(component({total.x, total.y, total.z}, hinge), total.w);
                if (angle > kPi) angle -= 2.0f * kPi;
                if (angle < -kPi) angle += 2.0f * kPi;
                const Vec3 a = from - axis * dot(from, axis);
                const Vec3 b = to - axis * dot(to, axis);
                float step = 0.0f;
                if (length(a) > 1e-6f && length(b) > 1e-6f) step = det::atan2(dot(cross(a, b), axis), dot(a, b));
                float next = angle + clamp(step, -most, most);
                const float low = component(link.min, hinge), high = component(link.max, hinge);
                // On the first round a knee that would bend the wrong way takes the mirrored angle.
                if (loop == 0 && (next < low || next > high)) {
                    const float middle = (low + high) * 0.5f;
                    if ((-next >= low && -next <= high) || std::abs(middle - next) > std::abs(middle + next))
                        next = -next;
                }
                total = turn(axis, std::max(low, std::min(next, high)));
            } else {
                if (length(from) <= 1e-6f || length(to) <= 1e-6f) continue;
                const Vec3 a = normalize(from), b = normalize(to);
                Vec3 axis = cross(a, b);
                const float sine = length(axis), cosine = dot(a, b);
                if (sine <= 1e-6f) {
                    if (cosine > 0.0f) continue;
                    axis = cross(a, std::abs(a.x) < 0.9f ? Vec3{1.0f, 0.0f, 0.0f} : Vec3{0.0f, 1.0f, 0.0f});
                }
                total = normalize(total * turn(normalize(axis), std::min(det::atan2(sine, cosine), most)));
                // With limits on several axes the result depends on the order of the Euler angles, which the public
                // descriptions do not settle: the engine's order is used.
                if (link.limited) {
                    const Vec3 e = total.to_euler_deg();
                    const auto bound = [](float v, float low, float high) {
                        return std::max(degrees(low), std::min(v, degrees(high)));
                    };
                    total =
                        Quat::from_euler_deg({bound(e.x, link.min.x, link.max.x), bound(e.y, link.min.y, link.max.y),
                                              bound(e.z, link.min.z, link.max.z)});
                }
            }
            ik_[l] = normalize(total * base.conjugate());
        }
        Vec3 goal, reach;
        Quat unused;
        global(index, goal, unused);
        global(target, reach, unused);
        if (length(goal - reach) < 1e-4f) break;
    }
}

void Solver::evaluate(std::span<const BonePose> animated, std::span<const char> ikOn, std::vector<BonePose>& out) {
    animated_ = animated;
    std::fill(appendRotation_.begin(), appendRotation_.end(), Quat{});
    std::fill(appendTranslation_.begin(), appendTranslation_.end(), Vec3{});
    std::fill(ik_.begin(), ik_.end(), Quat{});
    for (const int index : order_) {
        const std::size_t i = std::size_t(index);
        const Bone& bone = rig_.bones[i];
        if (bone.appendSource >= 0 && (bone.appendRotate || bone.appendTranslate)) {
            const std::size_t s = std::size_t(bone.appendSource);
            const Bone& source = rig_.bones[s];
            // A source that itself takes from a third bone passes that on, unless this bone reads it "locally" (public
            // descriptions differ on that flag: this is the reading taken here).
            const bool chained = !bone.appendLocal && source.appendSource >= 0;
            if (bone.appendRotate) {
                const Quat own = chained && source.appendRotate ? appendRotation_[s] : animated_[s].rotation;
                appendRotation_[i] = share(normalize(ik_[s] * own), bone.appendRatio);
            }
            if (bone.appendTranslate) {
                const Vec3 own = chained && source.appendTranslate ? appendTranslation_[s] : animated_[s].translation;
                appendTranslation_[i] = own * bone.appendRatio;
            }
        }
        if (bone.ikTarget >= 0 && ikOn[i]) solve_ik(index);
    }
    out.resize(rig_.bones.size());
    for (std::size_t i = 0; i < out.size(); ++i) out[i] = {translation_of(int(i)), rotation_of(int(i))};
}

}  // namespace fa::mmd
