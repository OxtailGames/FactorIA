// Animation stacks (fbx_scene.h).
//
// A stack is a clip. It holds layers, a layer holds curve nodes (one per animated property), a curve node holds one curve
// per component. LAYERS are merged per component, on the values of the properties (angles included): the first layer
// replaces the property's value, a later one adds to it (BlendMode additive; a scale multiplies) or goes towards its own
// (override), by its Weight; a muted layer does not count.
//
// Keys are written as they are where glTF can say the same: one layer at full weight, every component keyed at the same
// times and one kind of interpolation (linear, constant, or unweighted cubic for translations and scales; a linear
// rotation also needs a single turning axis and less than 180 degrees between keys). Everything else is sampled at the
// file's frame rate, plus every key time, and written as linear keys.
#include <algorithm>
#include <bit>
#include <cmath>
#include <format>

#include "fbx_scene.h"

namespace fa::fbx {

namespace {

constexpr double kTicksPerSecond = 46186158000.0;  // FbxTime
constexpr double kStepGap = 1e-4;                  // seconds before a step, when a constant segment is sampled

enum class Interp : std::uint8_t { Constant, Linear, Cubic };

struct Key {
    double t = 0, v = 0;
    Interp interp = Interp::Linear;
    bool constantNext = false, weighted = false;
    double slope = 0, nextSlope = 0;                    // value per second: leaving this key, reaching the next
    double weight = 1.0 / 3.0, nextWeight = 1.0 / 3.0;  // of those two tangents, as a part of the segment
};

struct Curve {
    std::vector<Key> keys;

    double at(double t) const {
        if (t <= keys.front().t) return keys.front().v;
        if (t >= keys.back().t) return keys.back().v;
        const auto next =
            std::upper_bound(keys.begin(), keys.end(), t, [](double time, const Key& k) { return time < k.t; });
        const Key& b = *next;
        const Key& a = *(next - 1);
        const double dt = b.t - a.t;
        double s = (t - a.t) / dt;
        if (a.interp == Interp::Constant) return a.constantNext ? b.v : a.v;
        if (a.interp == Interp::Linear) return a.v + (b.v - a.v) * s;
        auto bezier = [](double p0, double p1, double p2, double p3, double x) {
            const double y = 1.0 - x;
            return y * y * y * p0 + 3 * y * y * x * p1 + 3 * y * x * x * p2 + x * x * x * p3;
        };
        if (a.weighted) {  // the Bezier's time is not linear in its parameter: solve it
            double low = 0, high = 1;
            for (int i = 0; i < 48; ++i) {
                const double mid = (low + high) * 0.5;
                if (bezier(0, a.weight, 1 - a.nextWeight, 1, mid) < s)
                    low = mid;
                else
                    high = mid;
            }
            s = (low + high) * 0.5;
        }
        return bezier(a.v, a.v + a.slope * dt * a.weight, b.v - a.nextSlope * dt * a.nextWeight, b.v, s);
    }
};

Curve read_curve(Importer& im, const Object& object) {
    Curve out;
    std::vector<std::int64_t> times, flags, counts;
    std::vector<double> values, data;
    const Node& node = *object.node;
    if (!read_ints(child_array(node, "KeyTime"), times) || !read_doubles(child_array(node, "KeyValueFloat"), values) ||
        times.size() != values.size()) {
        im.warn("An animation curve whose times and values do not match is left out.");
        return out;
    }
    const Value* attributes = child_array(node, "KeyAttrDataFloat");
    if (!read_ints(child_array(node, "KeyAttrFlags"), flags) ||
        !read_ints(child_array(node, "KeyAttrRefCount"), counts) || flags.size() != counts.size())
        flags.clear();
    if (array_size(attributes) != flags.size() * 4) attributes = nullptr;

    std::size_t group = 0;
    std::int64_t used = 0;
    for (std::size_t i = 0; i < times.size(); ++i) {
        while (group < flags.size() && used >= counts[group]) {
            ++group;
            used = 0;
        }
        ++used;
        Key k;
        k.t = double(times[i]) / kTicksPerSecond;
        k.v = values[i];
        if (group < flags.size()) {
            const std::int64_t f = flags[group];
            k.interp = f & 0x8 ? Interp::Cubic : f & 0x2 ? Interp::Constant : Interp::Linear;
            k.constantNext = k.interp == Interp::Constant && (f & 0x100);
            if (k.interp == Interp::Cubic && (f & 0x200)) {
                im.warn("TCB tangents are not imported: those segments are linear.");
                k.interp = Interp::Linear;
            }
            if (k.interp == Interp::Cubic && attributes) {
                auto number = [&](std::size_t at) {
                    const double v = array_number(*attributes, group * 4 + at);
                    return std::isfinite(v) && std::fabs(v) < 1e20 ? v : 0.0;
                };
                k.slope = number(0);
                k.nextSlope = number(1);
                if (f & 0x03000000) {
                    // Two 16-bit weights (in 1/9999) stored in the bits of a float; an ASCII file writes those bits
                    // as a whole number.
                    const double raw = array_number(*attributes, group * 4 + 2);
                    std::uint32_t bits = 0;
                    if (im.doc.binary)
                        bits = std::bit_cast<std::uint32_t>(to_float(raw));
                    else if (raw >= 0 && raw < 4294967296.0)
                        bits = std::uint32_t(raw);
                    auto weight = [](std::uint32_t half) { return std::clamp(double(half) / 9999.0, 0.0, 1.0); };
                    if (f & 0x01000000) k.weight = weight(bits & 0xFFFF);
                    if (f & 0x02000000) k.nextWeight = weight(bits >> 16);
                    k.weighted = k.weight != k.nextWeight || std::fabs(k.weight - 1.0 / 3.0) > 1e-3;
                }
            }
        }
        if (!out.keys.empty() && !(k.t > out.keys.back().t)) {
            im.warn("An animation curve has keys out of order: the ones that go back in time are left out.");
            continue;
        }
        out.keys.push_back(k);
    }
    return out;
}

enum Property { kTranslation, kRotation, kScaling, kPercent, kVisibility };

// What one layer says about one property.
struct Layered {
    int layer = 0;
    double weight = 1.0;
    bool additive = false;
    std::array<const Curve*, 3> curve{};
    std::array<std::optional<double>, 3> fallback;  // the curve node's own value of a component without a curve
};

using Animated = std::map<std::pair<std::int64_t, int>, std::vector<Layered>>;  // (object, Property)

// The value of a property at time t: `value` is what the object holds, the layers change it.
D3 evaluate(const std::vector<Layered>& layers, D3 value, bool scale, double t) {
    for (const Layered& l : layers)
        for (int c = 0; c < 3; ++c) {
            const Curve* curve = l.curve[std::size_t(c)];
            if (!curve && !l.fallback[std::size_t(c)]) continue;
            const double v = curve ? curve->at(t) : *l.fallback[std::size_t(c)];
            double& out = value.at(c);
            if (!l.additive)
                out += (v - out) * l.weight;
            else if (scale)
                out *= 1.0 + (v - 1.0) * l.weight;
            else
                out += v * l.weight;
        }
    return value;
}

struct Range {
    double start = 0, stop = 0;
};

// The one interpolation and the key times that say the property exactly, or nothing.
struct Exact {
    Interp interp = Interp::Linear;
    std::vector<double> times;
};

std::optional<Exact> exact_keys(const std::vector<Layered>& layers, const Range& range) {
    if (layers.size() != 1 || layers[0].weight != 1.0 || layers[0].additive) return std::nullopt;
    Exact out;
    bool first = true, typed = false;
    for (const Curve* curve : layers[0].curve) {
        if (!curve) continue;
        const std::vector<Key>& keys = curve->keys;
        if (first) {
            for (const Key& k : keys) out.times.push_back(k.t);
            first = false;
        } else if (out.times.size() != keys.size() || !std::equal(keys.begin(), keys.end(), out.times.begin(),
                                                                  [](const Key& k, double t) { return k.t == t; })) {
            return std::nullopt;
        }
        for (std::size_t i = 0; i + 1 < keys.size(); ++i) {
            if (keys[i].constantNext || keys[i].weighted) return std::nullopt;
            if (typed && keys[i].interp != out.interp) return std::nullopt;
            out.interp = keys[i].interp;
            typed = true;
        }
    }
    if (out.times.empty() || out.times.front() < range.start || out.times.back() > range.stop) return std::nullopt;
    return out;
}

struct Builder {
    Importer& im;
    Range range;
    std::uint64_t samples = 0;  // over all channels, bounded like vertices

    Result<void> count(std::uint64_t more) {
        samples += more;
        return check_import_limit(im.limits, ImportLimit::Vertices, samples, im.file, "animation samples");
    }

    // The times to sample: every key inside the range, the frames of the file, and just before every step.
    Result<std::vector<double>> sample_times(const std::vector<const std::vector<Layered>*>& properties) {
        const double frames = (range.stop - range.start) * im.frameRate;
        const std::uint64_t whole = frames > 0 ? std::uint64_t(std::min(frames, 1e15)) : 0;
        if (auto fits = count(whole + 2); !fits.ok()) return fits.error();
        std::vector<double> out{range.start, range.stop};
        for (std::uint64_t i = 1; i <= whole; ++i) out.push_back(range.start + double(i) / im.frameRate);
        std::uint64_t keys = 0;
        for (const auto* layers : properties)
            for (const Layered& l : *layers)
                for (const Curve* curve : l.curve)
                    if (curve) keys += curve->keys.size();
        if (auto fits = count(keys); !fits.ok()) return fits.error();
        for (const auto* layers : properties)
            for (const Layered& l : *layers)
                for (const Curve* curve : l.curve) {
                    if (!curve) continue;
                    for (std::size_t i = 0; i < curve->keys.size(); ++i) {
                        out.push_back(curve->keys[i].t);
                        if (i && curve->keys[i - 1].interp == Interp::Constant)
                            out.push_back(curve->keys[i].t - kStepGap);
                    }
                }
        std::sort(out.begin(), out.end());
        std::erase_if(out, [&](double t) { return t < range.start || t > range.stop; });
        return out;
    }

    // Appends a key when its float time is later than the last one's.
    bool time(AnimChannel& channel, double t) const {
        const float at = to_float(std::max(0.0, t - range.start));
        if (!channel.times.empty() && !(at > channel.times.back())) return false;
        channel.times.push_back(at);
        return true;
    }
};

void push(AnimChannel& c, D3 v) { c.values.insert(c.values.end(), {to_float(v.x), to_float(v.y), to_float(v.z)}); }

void push(AnimChannel& c, DQuat q) {
    // The same rotation as the key before, on its side of the sphere.
    if (c.values.size() >= 4) {
        const float* last = c.values.data() + c.values.size() - 4;
        if (double(last[0]) * q.x + double(last[1]) * q.y + double(last[2]) * q.z + double(last[3]) * q.w < 0)
            q = {-q.x, -q.y, -q.z, -q.w};
    }
    c.values.insert(c.values.end(), {to_float(q.x), to_float(q.y), to_float(q.z), to_float(q.w)});
}

// One translation or scale channel. `value` maps the property to the node's; `rate` maps a slope.
template <class Value_, class Rate>
Result<void> vector_channel(Builder& b, AnimClip& clip, int node, AnimPath path,
                            const std::vector<const std::vector<Layered>*>& inputs, const std::vector<Layered>* own,
                            Value_ value, Rate rate) {
    AnimChannel channel;
    channel.node = node;
    channel.path = path;
    const std::optional<Exact> exact = own && inputs.size() == 1 ? exact_keys(*own, b.range) : std::nullopt;
    if (exact) {
        if (auto fits = b.count(exact->times.size()); !fits.ok()) return fits.error();
        const bool cubic = exact->interp == Interp::Cubic && exact->times.size() > 1;
        channel.interp = cubic                               ? AnimInterp::CubicSpline
                         : exact->interp == Interp::Constant ? AnimInterp::Step
                                                             : AnimInterp::Linear;
        const Layered& l = own->front();
        for (std::size_t i = 0; i < exact->times.size(); ++i) {
            if (!b.time(channel, exact->times[i])) continue;
            D3 in, out;
            for (int c = 0; c < 3; ++c)
                if (const Curve* curve = l.curve[std::size_t(c)]) {
                    in.at(c) = i ? curve->keys[i - 1].nextSlope : 0.0;
                    out.at(c) = i + 1 < exact->times.size() ? curve->keys[i].slope : 0.0;
                }
            if (cubic) push(channel, rate(in));
            push(channel, value(exact->times[i]));
            if (cubic) push(channel, rate(out));
        }
        if (cubic && channel.times.size() < 2) channel.interp = AnimInterp::Linear;
    } else {
        auto times = b.sample_times(inputs);
        if (!times.ok()) return times.error();
        for (const double t : *times)
            if (b.time(channel, t)) push(channel, value(t));
    }
    if (!channel.times.empty()) clip.channels.push_back(std::move(channel));
    return {};
}

Result<void> model_channels(Builder& b, AnimClip& clip, const Model& m, const Animated& animated) {
    const std::int64_t id = m.object->id;
    auto find = [&](Property p) -> const std::vector<Layered>* {
        const auto it = animated.find({id, p});
        return it == animated.end() ? nullptr : &it->second;
    };
    const std::vector<Layered>*t = find(kTranslation), *r = find(kRotation), *s = find(kScaling);
    if (!t && !r && !s) return {};
    static const std::vector<Layered> kNone;
    auto lcl_t = [&](double at) { return evaluate(t ? *t : kNone, m.t, false, at); };
    auto lcl_r = [&](double at) { return evaluate(r ? *r : kNone, m.r, false, at); };
    auto lcl_s = [&](double at) { return evaluate(s ? *s : kNone, m.s, true, at); };

    // Pivots and offsets make the translation follow the rotation and the scale.
    const bool follows = !m.translation_is_independent() && (r || s);
    if (t || follows) {
        std::vector<const std::vector<Layered>*> inputs;
        if (t) inputs.push_back(t);
        if (follows && r) inputs.push_back(r);
        if (follows && s) inputs.push_back(s);
        auto done = vector_channel(
            b, clip, m.node, AnimPath::Translation, inputs, follows ? nullptr : t,
            [&](double at) { return m.translation_at(lcl_t(at), lcl_r(at), lcl_s(at)); },
            [](D3 slope) { return slope; });
        if (!done.ok()) return done.error();
    }
    if (s) {
        auto done = vector_channel(
            b, clip, m.node, AnimPath::Scale, {s}, s, [&](double at) { return m.scale_at(lcl_s(at)); },
            [&](D3 slope) { return m.scale_at(slope); });
        if (!done.ok()) return done.error();
    }
    if (r) {
        AnimChannel channel;
        channel.node = m.node;
        channel.path = AnimPath::Rotation;
        std::optional<Exact> exact = exact_keys(*r, b.range);
        if (exact && exact->interp == Interp::Cubic && exact->times.size() > 1) exact.reset();
        if (exact && exact->interp == Interp::Linear) {
            int turning = 0;
            bool wide = false;
            for (const Curve* curve : r->front().curve) {
                if (!curve) continue;
                bool turns = false;
                for (std::size_t i = 1; i < curve->keys.size(); ++i) {
                    const double delta = std::fabs(curve->keys[i].v - curve->keys[i - 1].v);
                    turns = turns || delta > 0;
                    wide = wide || delta >= 179.9;
                }
                turning += turns ? 1 : 0;
            }
            if (turning > 1 || wide) exact.reset();
        }
        std::vector<double> times;
        if (exact) {
            if (auto fits = b.count(exact->times.size()); !fits.ok()) return fits.error();
            if (exact->interp == Interp::Constant) channel.interp = AnimInterp::Step;
            times = exact->times;
        } else {
            auto sampled = b.sample_times({r});
            if (!sampled.ok()) return sampled.error();
            times = std::move(*sampled);
        }
        for (const double at : times)
            if (b.time(channel, at)) push(channel, m.rotation_at(lcl_r(at)));
        if (!channel.times.empty()) clip.channels.push_back(std::move(channel));
    }
    return {};
}

Result<void> weight_channels(Builder& b, AnimClip& clip, int node, const GltfSceneMesh& mesh,
                             const std::vector<MorphChannel>& channels, const Animated& animated) {
    std::vector<const std::vector<Layered>*> own(channels.size(), nullptr), inputs;
    for (std::size_t c = 0; c < channels.size(); ++c)
        if (const auto it = animated.find({channels[c].id, kPercent}); it != animated.end()) {
            own[c] = &it->second;
            inputs.push_back(&it->second);
        }
    if (inputs.empty()) return {};

    AnimChannel channel;
    channel.node = node;
    channel.path = AnimPath::Weights;
    channel.width = int(mesh.morphs.targets.size());
    for (const MeshMorphTarget& target : mesh.morphs.targets) channel.targetNames.push_back(target.name);

    // Exact: every animated shape keyed alike, linear or constant, and no in-between shapes.
    std::optional<Exact> exact;
    bool alike =
        std::all_of(channels.begin(), channels.end(), [](const MorphChannel& c) { return c.targets.size() == 1; });
    for (const auto* layers : inputs) {
        if (!alike) break;
        const std::optional<Exact> keys = exact_keys(*layers, b.range);
        alike = keys && keys->interp != Interp::Cubic &&
                (!exact || (keys->interp == exact->interp && keys->times == exact->times));
        if (alike) exact = keys;
    }
    std::vector<double> times;
    if (alike && exact) {
        if (exact->interp == Interp::Constant) channel.interp = AnimInterp::Step;
        times = exact->times;
    } else {
        auto sampled = b.sample_times(inputs);
        if (!sampled.ok()) return sampled.error();
        times = std::move(*sampled);
    }
    if (auto fits = b.count(std::uint64_t(times.size()) * mesh.morphs.targets.size()); !fits.ok()) return fits.error();
    std::vector<float> weights(mesh.morphs.targets.size());
    for (const double at : times) {
        if (!b.time(channel, at)) continue;
        for (std::size_t c = 0; c < channels.size(); ++c) {
            const MorphChannel& shape = channels[c];
            const double percent = own[c] ? evaluate(*own[c], {shape.percent, 0, 0}, false, at).x : shape.percent;
            for (std::size_t s = 0; s < shape.targets.size(); ++s)
                weights[std::size_t(shape.targets[s])] = to_float(shape.weight(s, percent));
        }
        channel.values.insert(channel.values.end(), weights.begin(), weights.end());
    }
    if (!channel.times.empty()) clip.channels.push_back(std::move(channel));
    return {};
}

struct Stack {
    const Object* object = nullptr;
    Animated animated;
};

Stack read_stack(Importer& im, const Object& object, std::map<std::int64_t, Curve>& curves) {
    Stack out;
    out.object = &object;
    const auto layers = im.connected(object.id, "AnimationLayer");
    for (std::size_t n = 0; n < layers.size(); ++n) {
        const Object& layer = *layers[n];
        if (im.number(layer, "Mute", 0) != 0) continue;
        const double weight = std::clamp(im.number(layer, "Weight", 100) / 100.0, 0.0, 1.0);
        const bool additive = n > 0 && im.number(layer, "BlendMode", 0) == 0;
        for (const Object* node : im.connected(layer.id, "AnimationCurveNode")) {
            const auto links = im.targets.find(node->id);
            if (links == im.targets.end()) continue;
            for (const Link& link : links->second) {
                const Object* target = im.find(link.other);
                if (!target || link.property.empty()) continue;
                int property = -1;
                if (target->kind == "Model") {
                    property = link.property == "Lcl Translation" ? kTranslation
                               : link.property == "Lcl Rotation"  ? kRotation
                               : link.property == "Lcl Scaling"   ? kScaling
                               : link.property == "Visibility"    ? kVisibility
                                                                  : -1;
                } else if (target->subclass == "BlendShapeChannel" && link.property == "DeformPercent") {
                    property = kPercent;
                }
                if (property < 0) {
                    if (target->kind == "AnimationLayer")
                        im.warn("Animated layer weights are not imported: each layer keeps its Weight.");
                    else
                        im.warn(std::format("The animation of '{}' of '{}' is not imported (only transforms, "
                                            "visibility and blend shapes are).",
                                            link.property, target->name));
                    continue;
                }
                Layered l;
                l.layer = int(n);
                l.weight = weight;
                l.additive = additive;
                static const char* const kNames[3][3] = {
                    {"d|X", "d|Y", "d|Z"}, {"d|DeformPercent", "", ""}, {"d|Visibility", "", ""}};
                const auto& names = kNames[property == kPercent ? 1 : property == kVisibility ? 2 : 0];
                bool any = false;
                const auto sources = im.sources.find(node->id);
                for (std::size_t c = 0; c < 3; ++c) {
                    if (!*names[c]) continue;
                    if (const Node* p = im.property(*node, names[c])) l.fallback[c] = p->number(4, 0.0);
                    if (l.fallback[c] && !(std::fabs(*l.fallback[c]) < 1e20)) l.fallback[c].reset();
                    if (sources == im.sources.end()) continue;
                    for (const Link& from : sources->second) {
                        const Object* curve = im.find(from.other);
                        if (!curve || curve->kind != "AnimationCurve" || from.property != names[c]) continue;
                        auto it = curves.find(curve->id);
                        if (it == curves.end()) it = curves.emplace(curve->id, read_curve(im, *curve)).first;
                        if (it->second.keys.empty()) continue;
                        l.curve[c] = &it->second;
                        any = true;
                        break;
                    }
                }
                if (any) out.animated[{target->id, property}].push_back(l);
            }
        }
    }
    return out;
}

// The time span of a stack: its LocalStart / LocalStop, else the first and last key.
Range stack_range(Importer& im, const Stack& stack) {
    double first = 0, last = 0;
    bool any = false;
    for (const auto& [key, layers] : stack.animated)
        for (const Layered& l : layers)
            for (const Curve* curve : l.curve) {
                if (!curve) continue;
                first = any ? std::min(first, curve->keys.front().t) : curve->keys.front().t;
                last = any ? std::max(last, curve->keys.back().t) : curve->keys.back().t;
                any = true;
            }
    Range out{first, last};
    const Node* start = im.property(*stack.object, "LocalStart");
    const Node* stop = im.property(*stack.object, "LocalStop");
    if (stop) {
        const double a = (start ? start->number(4, 0) : 0.0) / kTicksPerSecond;
        const double b = stop->number(4, 0) / kTicksPerSecond;
        if (std::isfinite(a) && std::isfinite(b) && b > a) out = {a, b};
    }
    return out;
}

}  // namespace

Result<void> Importer::build_animations() {
    std::map<std::int64_t, Curve> curves;
    std::vector<Stack> stacks;
    for (const Object* o : order)
        if (o->kind == "AnimationStack") stacks.push_back(read_stack(*this, *o, curves));

    // A mesh whose node is switched on and off moves to a child of that node, which the clips scale to 0 or 1.
    std::map<int, int> switched;  // model index -> that child
    for (std::size_t i = 0; i < models.size(); ++i) {
        const Model& m = models[i];
        const bool animatedVisibility = std::any_of(stacks.begin(), stacks.end(), [&](const Stack& s) {
            return s.animated.count({m.object->id, kVisibility}) > 0;
        });
        if (!animatedVisibility) continue;
        const auto mesh = meshNodeOf.find(int(i));
        if (mesh == meshNodeOf.end() || out.scene.nodes[std::size_t(mesh->second)].skin >= 0) {
            warn(std::format("The animated visibility of '{}' is not imported (only that of a mesh without a skin is).",
                             m.object->name));
            continue;
        }
        GltfSceneNode child;
        child.name = m.object->name + " visibility";
        child.parent = m.node;
        child.mesh = out.scene.nodes[std::size_t(m.node)].mesh;
        if (!m.visible) child.scale = {0, 0, 0};
        out.scene.nodes[std::size_t(m.node)].mesh = -1;
        switched[int(i)] = int(out.scene.nodes.size());
        out.scene.nodes.push_back(std::move(child));
    }

    std::set<std::string> names;
    Builder b{*this, {}};
    for (const Stack& stack : stacks) {
        b.range = stack_range(*this, stack);
        AnimClip clip;
        const std::string base = stack.object->name.empty() ? "Take" : stack.object->name;
        for (std::size_t i = 0; i < models.size(); ++i) {
            const Model& m = models[i];
            if (m.inheritType == 2 && m.parent >= 0 &&
                stack.animated.count({models[std::size_t(m.parent)].object->id, kScaling}))
                warn(std::format("Node '{}' ignores its parent's scale (InheritType Rrs) and that scale is animated: "
                                 "the clips keep the node's rest size.",
                                 m.object->name));
            if (auto done = model_channels(b, clip, m, stack.animated); !done.ok()) return done.error();
            const auto child = switched.find(int(i));
            const auto visibility = stack.animated.find({m.object->id, kVisibility});
            if (child == switched.end() || visibility == stack.animated.end()) continue;
            AnimChannel channel;
            channel.node = child->second;
            channel.path = AnimPath::Scale;
            channel.interp = AnimInterp::Step;
            std::vector<double> times{b.range.start};
            for (const Layered& l : visibility->second)
                if (l.curve[0])
                    for (const Key& k : l.curve[0]->keys)
                        if (k.t > b.range.start && k.t <= b.range.stop) times.push_back(k.t);
            std::sort(times.begin(), times.end());
            if (auto fits = b.count(times.size()); !fits.ok()) return fits.error();
            for (const double at : times) {
                if (!b.time(channel, at)) continue;
                const bool shown = evaluate(visibility->second, {m.visible ? 1.0 : 0.0, 0, 0}, false, at).x > 0.5;
                push(channel, shown ? D3{1, 1, 1} : D3{});
            }
            clip.channels.push_back(std::move(channel));
        }
        for (std::size_t n = 0; n < out.scene.nodes.size(); ++n) {
            const int mesh = out.scene.nodes[n].mesh;
            if (mesh < 0 || morphChannels[std::size_t(mesh)].empty()) continue;
            if (auto done = weight_channels(b, clip, int(n), out.scene.meshes[std::size_t(mesh)],
                                            morphChannels[std::size_t(mesh)], stack.animated);
                !done.ok())
                return done.error();
        }
        if (clip.channels.empty()) {
            warn(std::format("Animation '{}' moves nothing that is imported: it is left out.", base));
            continue;
        }
        clip.name = base;
        for (int n = 2; !names.insert(clip.name).second; ++n) clip.name = std::format("{}_{}", base, n);
        for (const AnimChannel& c : clip.channels) clip.duration = std::max(clip.duration, c.times.back());
        out.scene.clips.push_back(std::move(clip));
    }
    return {};
}

}  // namespace fa::fbx
