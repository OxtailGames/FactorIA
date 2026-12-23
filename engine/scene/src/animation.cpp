#include "fa/scene/animation.h"
#include "fa/scene/anim_blend.h"
#include "fa/scene/anim_clip.h"
#include "fa/scene/anim_graph.h"
#include "fa/scene/anim_layers.h"
#include "fa/scene/feel.h"

#include <algorithm>
#include <atomic>
#include <cctype>
#include <cmath>
#include <limits>
#include <utility>
#include <cstring>
#include <cstdlib>
#include <format>

#include "fa/core/det_math.h"
#include "fa/core/features.h"
#include "fa/core/fs.h"
#include "fa/core/jobs.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/scene/anim3d.h"
#include "fa/scene/anim3d_additive.h"
#include "fa/scene/camera_query.h"
#include "fa/scene/components.h"
#include "fa/scene/spring_bones.h"

#include "anim_layers_runtime.h"
#include "clip_animator.h"

namespace fa {

AnimLayersBox::AnimLayersBox() = default;
AnimLayersBox::~AnimLayersBox() = default;
AnimLayersBox::AnimLayersBox(const AnimLayersBox& other)
    : p_(other.p_ ? std::make_unique<AnimLayers>(*other.p_) : nullptr) {}
AnimLayersBox& AnimLayersBox::operator=(const AnimLayersBox& other) {
    if (this != &other) p_ = other.p_ ? std::make_unique<AnimLayers>(*other.p_) : nullptr;
    return *this;
}
AnimLayersBox::AnimLayersBox(AnimLayersBox&&) noexcept = default;
AnimLayersBox& AnimLayersBox::operator=(AnimLayersBox&&) noexcept = default;
AnimLayers& AnimLayersBox::ensure() {
    if (!p_) p_ = std::make_unique<AnimLayers>();
    return *p_;
}
void AnimLayersBox::reset() { p_.reset(); }

// ================================================================================================ sampling ======

namespace {

// The rest pose written over `p`, keeping its storage.
void rest_pose_into(const SkeletonAsset& sk, Pose& p) {
    p.translation.clear();
    p.rotation.clear();
    p.scale.clear();
    p.weights.clear();
    p.translation.reserve(sk.nodes.size());
    p.rotation.reserve(sk.nodes.size());
    p.scale.reserve(sk.nodes.size());
    for (const SkelNode& n : sk.nodes) {
        p.translation.push_back(n.translation);
        p.rotation.push_back(n.rotation);
        p.scale.push_back(n.scale);
    }
}

// `r` moved `w` of the way to `b` (the same skeleton's pose).
void blend_into(Pose& r, const Pose& b, float w) {
    for (std::size_t i = 0; i < r.translation.size(); ++i) {
        r.translation[i] = r.translation[i] + (b.translation[i] - r.translation[i]) * w;
        r.scale[i] = r.scale[i] + (b.scale[i] - r.scale[i]) * w;
        r.rotation[i] = slerp(r.rotation[i], b.rotation[i], w);
    }
    // Morph weights: a target both poses drive is blended; one only `r` drives (or only b) counts as 0 on the other side, so it
    // fades out (in) with the cross-fade. A target neither drives is not in the result.
    for (const auto& [name, bv] : b.weights) {
        const float* ap = r.find_weight(name);
        const float av = ap ? *ap : 0.0f;
        r.set_weight(name, av + (bv - av) * w);
    }
    for (auto& [name, av] : r.weights)
        if (!b.find_weight(name)) av = av * (1.0f - w);
}

}  // namespace

Pose rest_pose(const SkeletonAsset& sk) {
    Pose p;
    rest_pose_into(sk, p);
    return p;
}

namespace {

struct Key {
    std::size_t i0 = 0, i1 = 0;  // keys around the time
    float t = 0.0f;              // 0..1 between them
    float span = 0.0f;           // seconds between them
};

Key find_key(const std::vector<float>& times, float time) {
    Key k;
    const std::size_t n = times.size();
    if (n == 0 || time <= times.front()) return k;
    if (time >= times.back()) {
        k.i0 = k.i1 = n - 1;
        return k;
    }
    // First key later than time; the one before it starts the span.
    const std::size_t hi = std::size_t(std::upper_bound(times.begin(), times.end(), time) - times.begin());
    k.i0 = hi - 1;
    k.i1 = hi;
    k.span = times[k.i1] - times[k.i0];
    k.t = k.span > 1e-9f ? (time - times[k.i0]) / k.span : 0.0f;
    return k;
}

// Reads the `comps` floats of the value (not the tangents) of key i.
void value_at(const AnimChannel& c, std::size_t comps, std::size_t i, float* out) {
    const std::size_t base = (c.interp == AnimInterp::CubicSpline ? i * 3 + 1 : i) * comps;
    for (std::size_t k = 0; k < comps; ++k) out[k] = c.values[base + k];
}
void tangent_at(const AnimChannel& c, std::size_t comps, std::size_t i, bool out, float* dst) {
    const std::size_t base = (i * 3 + (out ? 2 : 0)) * comps;
    for (std::size_t k = 0; k < comps; ++k) dst[k] = c.values[base + k];
}

// The value of a channel at `time`, comps floats (3 or 4).
void sample_channel(const AnimChannel& c, float time, float* out) {
    const std::size_t comps = c.path == AnimPath::Rotation ? 4 : 3;
    const Key k = find_key(c.times, time);
    float a[4], b[4];
    value_at(c, comps, k.i0, a);
    if (k.i0 == k.i1 || c.interp == AnimInterp::Step) {
        for (std::size_t j = 0; j < comps; ++j) out[j] = a[j];
        return;
    }
    value_at(c, comps, k.i1, b);
    if (c.interp == AnimInterp::Linear) {
        if (comps == 4) {
            const Quat q = slerp(Quat{a[0], a[1], a[2], a[3]}, Quat{b[0], b[1], b[2], b[3]}, k.t);
            out[0] = q.x;
            out[1] = q.y;
            out[2] = q.z;
            out[3] = q.w;
        } else {
            for (std::size_t j = 0; j < 3; ++j) out[j] = a[j] + (b[j] - a[j]) * k.t;
        }
        return;
    }
    // CUBICSPLINE: Hermite with the out tangent of the first key and the in tangent of the second, scaled by the span.
    float m0[4], m1[4];
    tangent_at(c, comps, k.i0, true, m0);
    tangent_at(c, comps, k.i1, false, m1);
    const float t = k.t, t2 = t * t, t3 = t2 * t;
    const float h00 = 2 * t3 - 3 * t2 + 1, h10 = t3 - 2 * t2 + t, h01 = -2 * t3 + 3 * t2, h11 = t3 - t2;
    for (std::size_t j = 0; j < comps; ++j)
        out[j] = h00 * a[j] + h10 * k.span * m0[j] + h01 * b[j] + h11 * k.span * m1[j];
    if (comps == 4) {
        const Quat q = normalize(Quat{out[0], out[1], out[2], out[3]});
        out[0] = q.x;
        out[1] = q.y;
        out[2] = q.z;
        out[3] = q.w;
    }
}

// The `width` weights of a Weights channel at `time` into out[0..width): lerp per target (Linear), the key's values (Step),
// Hermite per target (CubicSpline), the way a bone channel is sampled. `scratch` holds the working arrays (reused by the caller).
void sample_weights(const AnimChannel& c, float time, std::vector<float>& scratch, float* out) {
    const std::size_t width = std::size_t(c.width);
    scratch.resize(4 * width);
    float* a = scratch.data();
    float* b = a + width;
    float* m0 = b + width;
    float* m1 = m0 + width;
    const Key k = find_key(c.times, time);
    value_at(c, width, k.i0, a);
    if (k.i0 == k.i1 || c.interp == AnimInterp::Step) {
        for (std::size_t j = 0; j < width; ++j) out[j] = a[j];
        return;
    }
    value_at(c, width, k.i1, b);
    if (c.interp == AnimInterp::Linear) {
        for (std::size_t j = 0; j < width; ++j) out[j] = a[j] + (b[j] - a[j]) * k.t;
        return;
    }
    tangent_at(c, width, k.i0, true, m0);
    tangent_at(c, width, k.i1, false, m1);
    const float t = k.t, t2 = t * t, t3 = t2 * t;
    const float h00 = 2 * t3 - 3 * t2 + 1, h10 = t3 - 2 * t2 + t, h01 = -2 * t3 + 3 * t2, h11 = t3 - t2;
    for (std::size_t j = 0; j < width; ++j)
        out[j] = h00 * a[j] + h10 * k.span * m0[j] + h01 * b[j] + h11 * k.span * m1[j];
}

// What a masked layer reads of its clips: the channels of the nodes marked, and the morph weights or not.
struct SampleFilter {
    const std::uint8_t* nodes = nullptr;  // one per node of the skeleton; null: all of them
    bool morphs = true;
};

void sample_filtered(const SkeletonAsset& sk, const AnimClip& clip, float time, Pose& pose, const SampleFilter& only) {
    time = std::clamp(time, 0.0f, clip.duration);
    for (const AnimChannel& c : clip.channels) {
        if (c.node < 0 || std::size_t(c.node) >= sk.nodes.size() || c.times.empty()) continue;
        if (c.path == AnimPath::Weights ? !only.morphs : only.nodes && !only.nodes[std::size_t(c.node)]) continue;
        if (c.path == AnimPath::Weights) {
            // A morph target weight, written by target name; a later channel of the clip naming the same target wins.
            const std::size_t width = std::size_t(std::max(c.width, 0));
            if (width == 0 || c.targetNames.size() < width ||
                c.values.size() < width * c.times.size() * (c.interp == AnimInterp::CubicSpline ? 3 : 1))
                continue;
            thread_local std::vector<float> scratch, sampled;
            sampled.resize(width);
            sample_weights(c, time, scratch, sampled.data());
            for (std::size_t j = 0; j < width; ++j) pose.set_weight(c.targetNames[j], sampled[j]);
            continue;
        }
        float v[4];
        sample_channel(c, time, v);
        const std::size_t n = std::size_t(c.node);
        if (c.path == AnimPath::Translation)
            pose.translation[n] = {v[0], v[1], v[2]};
        else if (c.path == AnimPath::Scale)
            pose.scale[n] = {v[0], v[1], v[2]};
        else
            pose.rotation[n] = normalize(Quat{v[0], v[1], v[2], v[3]});
    }
}

}  // namespace

void sample_clip(const SkeletonAsset& sk, const AnimClip& clip, float time, Pose& pose) {
    sample_filtered(sk, clip, time, pose, {});
}

Pose blend_poses(const Pose& a, const Pose& b, float w) {
    Pose r = a;
    blend_into(r, b, w);
    return r;
}

void pose_globals_into(const SkeletonAsset& sk, const Pose& pose, std::vector<Mat4>& g) {
    g.assign(sk.nodes.size(), Mat4{});
    for (int n : sk.order) {
        const Mat4 local = Mat4::translate(pose.translation[std::size_t(n)]) *
                           Mat4::from_quat(pose.rotation[std::size_t(n)]) * Mat4::scale(pose.scale[std::size_t(n)]);
        const int p = sk.nodes[std::size_t(n)].parent;
        g[std::size_t(n)] = p < 0 ? local : g[std::size_t(p)] * local;
    }
}

std::vector<Mat4> pose_globals(const SkeletonAsset& sk, const Pose& pose) {
    std::vector<Mat4> g;
    pose_globals_into(sk, pose, g);
    return g;
}

std::vector<Mat4> skin_palette(const SkeletonAsset& sk, const Pose& pose, int skin) {
    std::vector<Mat4> out;
    if (skin < 0 || std::size_t(skin) >= sk.skins.size()) return out;
    const std::vector<Mat4> g = pose_globals(sk, pose);
    const SkelSkin& s = sk.skins[std::size_t(skin)];
    for (std::size_t j = 0; j < s.joints.size(); ++j) out.push_back(g[std::size_t(s.joints[j])] * s.inverseBind[j]);
    return out;
}

// ============================================================================================ state machine ======

namespace {

// A written `time` that moves more than this is a jump of the pose, not a move (BoneAttachment velocities).
constexpr float kSeekCut = 0.1f;

void emit(World& w, const std::string& name, Entity source, Json data) {
    data["id"] = w.id_of(source);
    w.events().game.push_back(GameEvent{name, std::move(data), source});
}

void warn_once(World& w, Entity e, Animator& a, const std::string& msg) {
    if (a.rt.warned) return;
    a.rt.warned = true;
    if (a.rt.layer.empty())
        FA_WARN("animation", "entity '{}' Animator: {}", w.id_of(e), msg);
    else
        FA_WARN("animation", "entity '{}' Animator: layer '{}': {}", w.id_of(e), a.rt.layer, msg);
}

// The layer an event comes from, for anim_emit_exits and the like: null for the Animator itself.
const std::string* layer_of(const Animator& a) { return a.rt.layer.empty() ? nullptr : &a.rt.layer; }

// ---- clips: the glTF's own animations, then the 3D clip files of `clips` (rt.extraClips) ----

const std::vector<AnimClip>& extra_clips(const AnimatorRuntime& rt) {
    static const std::vector<AnimClip> none;
    return rt.extraClips ? *rt.extraClips : none;
}

const AnimClip& clip_ref(const AnimatorRuntime& rt, int index) {
    const std::size_t own = rt.skeleton->clips.size();
    return std::size_t(index) < own ? rt.skeleton->clips[std::size_t(index)]
                                    : extra_clips(rt)[std::size_t(index) - own];
}

// Index of the clip called `name`: a clip file of `clips` first (it is the explicit choice), then the glTF's animations. -1 if none.
int find_clip_index(const AnimatorRuntime& rt, std::string_view name) {
    const std::size_t own = rt.skeleton->clips.size();
    const std::vector<AnimClip>& extra = extra_clips(rt);
    for (std::size_t i = 0; i < extra.size(); ++i)
        if (extra[i].name == name) return int(own + i);
    return rt.skeleton->find_clip(name);
}

std::vector<std::string> all_clip_names(const AnimatorRuntime& rt) {
    std::vector<std::string> names = rt.skeleton->clip_names();
    for (const AnimClip& c : extra_clips(rt)) names.push_back(c.name);
    return names;
}

void warn_once(World& w, Entity e, Animator& a, const std::string& msg);
void compose_sources(Animator& a, Pose& pose, Pose& layer, Pose& voice, const Pose* under = nullptr,
                     bool atStart = false, const SampleFilter& only = {});

// How the next source comes in over what plays.
struct Fade {
    Fade(float seconds = 0.0f) : time(seconds) {}  // NOLINT: a plain number of seconds is a fade
    float time = 0.0f;
    int curve = 0;        // an index of clip_ease_names()
    bool frozen = false;  // from the pose as it is now, stopped
};

// Leaves in rt.sources what fades out under `next`: the source on top, with its own `loop` and direction (a.loop may
// already be the next state's); one that was still fading out under it is dropped. A frozen fade keeps the mix there is
// now as a pose.
void fade_out_top(Animator& a, AnimSource& next, const Fade& fade) {
    AnimatorRuntime& rt = a.rt;
    rt.sources.back().time = a.time;
    // A layer has no picture of its own to keep: its frozen source is its clip (or blend), held where it was.
    if (fade.frozen && rt.layer.empty()) {
        static thread_local Pose pose, layer, voice;
        compose_sources(a, pose, layer, voice);
        rt.frozenPose = pose;
    }
    AnimSource old = std::move(rt.sources.back());
    old.fadeElapsed = old.fadeDuration = 0.0f;
    old.fadeCurve = 0;
    old.reverse = rt.machine.reverse;
    old.frozen = fade.frozen;
    next.fadeDuration = fade.time;
    next.fadeCurve = fade.curve;
    rt.sources.clear();
    rt.sources.reserve(2);
    rt.sources.push_back(std::move(old));
}

// What the script or the machine puts on top starts forwards, with no transition that could be locked.
void reset_fade_rules(AnimatorRuntime& rt) {
    rt.machine.reverse = false;
    rt.machine.fadeTail = false;
    rt.machine.interrupt = AnimInterrupt::Destination;
    rt.machine.fadeFrom.clear();
}

// The clip that plays (the top source), or -1.
int current_clip(const AnimatorRuntime& rt) { return rt.sources.empty() ? -1 : rt.sources.back().clip; }

// The next number above `t`: the end of a window that has to include `t`.
float just_after(float t) { return std::nextafter(t, std::numeric_limits<float>::infinity()); }

// The top source takes the Animator's own time and loop, which scripts may have changed.
void sync_top(Animator& a) {
    if (a.rt.sources.empty()) return;
    a.rt.sources.back().time = a.time;
    a.rt.sources.back().loop = a.loop;
}

// ---- blend states (anim_blend.h): a source whose clips are mixed by parameters -------------------------------------

// The sync markers of a clip as parts of its length, in order: the graph file's for that name, else the clip's own.
void clip_marks(const AnimatorRuntime& rt, const AnimClip& c, std::vector<AnimPhaseMark>& out) {
    out.clear();
    if (!(c.duration > 0.0f)) return;
    auto add = [&](const std::string& name, float time) {
        if (!std::isfinite(time) || time < 0.0f) return;
        const float phase = time / c.duration;
        out.push_back({name, phase < 1.0f ? phase : 0.0f});
    };
    const Json* own = nullptr;
    if (rt.graph.markers.is_object())
        if (const auto it = rt.graph.markers.find(c.name); it != rt.graph.markers.end() && it->is_array()) own = &*it;
    if (own) {
        for (const Json& m : *own) {
            if (!m.is_object()) continue;
            const auto name = m.find("name"), time = m.find("time");
            if (name == m.end() || !name->is_string() || time == m.end() || !time->is_number()) continue;
            add(name->get<std::string>(), float(std::clamp(time->get<double>(), 0.0, 1.0e9)));
        }
    } else {
        for (const AnimMarker& m : c.markers) add(m.name, m.time);
    }
    std::stable_sort(out.begin(), out.end(),
                     [](const AnimPhaseMark& a, const AnimPhaseMark& b) { return a.phase < b.phase; });
}

// The clips behind the points of a blend: their indices, lengths and the track of their markers. False when one is gone.
bool bind_blend(const AnimatorRuntime& rt, AnimBlendLayer& b) {
    const AnimBlendDef& def = *b.def;
    if (b.voices.size() != def.points.size()) return false;
    std::vector<std::vector<AnimPhaseMark>> marks(def.points.size());
    for (std::size_t i = 0; i < def.points.size(); ++i) {
        AnimBlendVoice& v = b.voices[i];
        v.clip = find_clip_index(rt, def.points[i].clip);
        if (v.clip < 0) return false;
        const AnimClip& c = clip_ref(rt, v.clip);
        v.duration = c.duration;
        v.root = {};
        clip_marks(rt, c, marks[i]);
    }
    anim_sync_track(marks, b.marks, b.markAt, b.markLen);
    return true;
}

// A blend's source shows its heaviest clip as its `clip` and `time`.
void show_dominant(AnimSource& s) {
    if (s.blend.voices.empty()) return;
    const AnimBlendVoice& v = s.blend.voices[std::min(std::size_t(s.blend.dominant), s.blend.voices.size() - 1)];
    s.clip = v.clip;
    s.time = v.time;
}

// Puts `next` in the place of the clips of `clips`: what plays keeps its clips by name (their indices change).
void rebind_clips(AnimatorRuntime& rt, std::shared_ptr<const std::vector<AnimClip>> next) {
    const std::string playing = rt.activeClip;
    // The names of the clips fading out (the indices are about to change).
    std::vector<std::string> fading;
    for (std::size_t i = 0; i + 1 < rt.sources.size(); ++i) {
        const int clip = rt.sources[i].clip;
        const bool valid = std::size_t(clip) < rt.skeleton->clips.size() + extra_clips(rt).size();
        fading.push_back(valid ? clip_ref(rt, clip).name : std::string());
    }
    for (AnimSource& s : rt.sources) s.root = {};  // the clips behind the indices may have changed
    rt.extraClips = std::move(next);
    // The clip that plays may have a new index (or be gone, and with it the whole mix).
    if (!playing.empty() && !rt.sources.empty()) {
        rt.sources.back().clip = find_clip_index(rt, playing);
        if (rt.sources.back().clip < 0) {
            rt.activeClip.clear();
            rt.sources.clear();
        }
    }
    for (std::size_t i = fading.size(); i-- > 0 && i + 1 < rt.sources.size();) {
        rt.sources[i].clip = find_clip_index(rt, fading[i]);
        if (rt.sources[i].clip < 0) rt.sources.erase(rt.sources.begin() + std::ptrdiff_t(i));
    }
    // A blend keeps its place; one that lost a clip goes, like a clip that is gone.
    for (std::size_t i = rt.sources.size(); i-- > 0;) {
        AnimSource& s = rt.sources[i];
        if (!s.blend.def || bind_blend(rt, s.blend)) continue;
        if (i + 1 == rt.sources.size()) rt.activeClip.clear();
        rt.sources.erase(rt.sources.begin() + std::ptrdiff_t(i));
    }
    if (rt.sources.size() == 1) rt.sources[0].fadeElapsed = rt.sources[0].fadeDuration = 0.0f;
}

// Builds rt.extraClips from `clips` (name -> *.anim.json of format factoria.anim3d/1) for the skeleton in rt. Runs again when `clips`
// changes. A file that does not load, or a 2D clip, is skipped with one warning; a track on a bone the model lacks is dropped and said.
void sync_extra_clips(World& w, Entity e, Animator& a) {
    AnimatorRuntime& rt = a.rt;
    if (rt.extraClipsBuilt && rt.extraClipsFrom == a.clips) return;
    auto built = std::make_shared<std::vector<AnimClip>>();
    rt.clipWarnings.clear();
    rt.extraClipsBuilt = true;
    rt.extraClipsFrom = a.clips;
    if (a.clips.is_object()) {
        for (auto it = a.clips.begin(); it != a.clips.end(); ++it) {
            if (!it.value().is_string() || it.value().get<std::string>().empty()) {
                rt.clipWarnings.push_back(
                    std::format("clip '{}': the value must be the path of a .anim.json file, got {}", it.key(),
                                describe_json_value(it.value())));
                continue;
            }
            const std::string path = it.value().get<std::string>();
            auto loaded = load_anim3d(path);
            if (!loaded) {
                rt.clipWarnings.push_back(std::format("clip '{}': {}", it.key(), loaded.error().to_string()));
                continue;
            }
            const Anim3DBinding binding = bind_anim3d(**loaded, *rt.skeleton);
            if (!binding.missing.empty()) {
                std::string list;
                for (std::size_t i = 0; i < binding.missing.size() && i < 6; ++i)
                    list += (i ? ", " : "") + binding.missing[i];
                if (binding.missing.size() > 6) list += std::format(" and {} more", binding.missing.size() - 6);
                rt.clipWarnings.push_back(std::format(
                    "clip '{}' ({}) drives bones the model '{}' does not have ({}); those tracks are skipped. "
                    "anim3d.retarget carries a clip over to another skeleton",
                    it.key(), path, rt.skeletonPath, list));
            }
            built->push_back(anim3d_to_anim_clip(**loaded, binding, *rt.skeleton, it.key()));
        }
    }
    for (const std::string& m : rt.clipWarnings) FA_WARN("animation", "entity '{}' Animator: {}", w.id_of(e), m);
    rebind_clips(rt, std::move(built));
}

// The skeleton to play: `model`, else the mesh of the MeshRenderer on the entity. Null when there is none.
bool resolve_skeleton(World& w, Entity e, Animator& a, std::string* why = nullptr) {
    if (!a.rt.layer.empty()) return a.rt.skeleton != nullptr;  // a layer plays on the skeleton of its Animator
    static const std::string none;
    const MeshRenderer* mr = a.model.empty() ? w.get<MeshRenderer>(e) : nullptr;
    const std::string& path = !a.model.empty() ? a.model : mr ? mr->mesh : none;  // no copy: this runs every step
    auto fail = [&](std::string m) {
        if (why) *why = std::move(m);
        return false;
    };
    // The keyframed 2D clips are in every profile; the glTF skeleton is not (a constant in a playable tree, so the loader and the
    // sampling below are dropped from the small player).
    if (!feature_on(player_features(), Feature::Mesh3D)) {
        if (path.empty())
            return fail(
                "no 2D clips to play: set `clips` (name -> *.anim.json), the 'playable' profile has no glTF skeletons");
        return fail(feature_unavailable_error("An Animator with the glTF model '" + path + "'", Feature::Mesh3D,
                                              "the `model` of the Animator (animate with `clips`, the 2D clip files)")
                        .to_string());
    }
    if (path.empty()) return fail("no model: add a MeshRenderer whose `mesh` is a .gltf/.glb file, or set `model`");
    const bool sameLimits =
        a.rt.skeletonLimitsGen == w.import_limits_generation();  // the project's importLimits did not change since
    if (path == a.rt.skeletonPath && a.rt.skeleton && sameLimits) {
        sync_extra_clips(w, e, a);
        return true;
    }
    if (path == a.rt.skeletonPath && !a.rt.skeleton && sameLimits)
        return fail("the model '" + path + "' could not be loaded");
    if (!ends_with(path, ".gltf") && !ends_with(path, ".glb"))
        return fail("'" + path + "' is not a .gltf/.glb file (a built-in shape has no skeleton)");
    a.rt.skeletonPath = path;
    a.rt.skeletonLimitsGen = w.import_limits_generation();
    a.rt.skeleton = nullptr;
    a.rt.frozenPose = {};
    a.rt.extraClips = nullptr;
    a.rt.extraClipsBuilt = false;
    auto r = load_skeleton(path, w.import_limits());
    if (!r) return fail(r.error().to_string());
    a.rt.skeleton = *r;
    sync_extra_clips(w, e, a);
    return true;
}

// `restart`: the clip starts again even when it is the one that plays, cross-fading from itself.
Result<void> play_clip(World& w, Entity e, Animator& a, std::string_view clip, const Fade& fade, bool restart = false) {
    std::string why;
    if (!resolve_skeleton(w, e, a, &why)) return make_error("cannot play '" + std::string(clip) + "': " + why);
    AnimatorRuntime& rt = a.rt;
    const SkeletonAsset& sk = *rt.skeleton;
    const int idx = find_clip_index(rt, clip);
    if (idx < 0) {
        const std::vector<std::string> names = all_clip_names(rt);
        std::string hint =
            names.empty()
                ? "The file contains no animations; add 3D clips with Animator.clips (anim3d.generate makes one)."
                : did_you_mean(std::string(clip), names);
        for (const std::string& m : rt.clipWarnings) hint += " " + m + ".";
        if (const Json& states = *anim_machine(a).states; states.is_object() && !states.empty()) {
            std::vector<std::string> known = names;
            for (const std::string& path : anim_state_paths(states)) known.push_back(path);
            hint += " Or name a state: " + did_you_mean(std::string(clip), known);
        }
        return make_error(std::format("'{}' has no animation clip '{}'", sk.path, clip), hint);
    }
    const int playing = current_clip(rt);
    const bool blended = !rt.sources.empty() && rt.sources.back().blend.def;  // the clip takes the blend's place
    if (!restart && playing == idx && a.playing && !rt.finished && !blended) {
        a.clip = rt.activeClip;
        return {};
    }
    AnimSource next;
    next.clip = idx;
    if (fade.time > 0.0f && playing >= 0 && (restart || playing != idx || blended)) {
        fade_out_top(a, next, fade);
    } else {
        rt.sources.clear();
        rt.cutPending = true;
    }
    reset_fade_rules(rt);
    rt.sources.push_back(next);
    rt.activeClip = a.clip = std::string(clip);
    rt.prevTime = -1.0f;
    rt.finished = false;
    a.time = rt.lastTime = 0.0f;
    a.playing = true;
    const Json& states = *anim_machine(a).states;
    if (clip_ref(rt, idx).loop >= 0 && !(states.is_object() && !states.empty()))
        a.loop = clip_ref(rt, idx).loop == 1;  // the clip file's own `loop`
    rt.sources.back().loop = a.loop;
    return {};
}

// The Animator's `clip` and `time` while a blend is on top: the dominant clip's.
void publish_top(Animator& a) {
    AnimatorRuntime& rt = a.rt;
    const AnimSource& top = rt.sources.back();
    const std::string& name = clip_ref(rt, top.clip).name;
    if (rt.activeClip != name) rt.activeClip = name;
    if (a.clip != name) a.clip = name;
    a.time = rt.lastTime = top.time;
}

// The blend of the state `name` as a source, its clips bound and weighed; nothing is placed yet. Sets the Animator's
// loop from the clips when the state says nothing. False (and one warning) when no point can be played.
bool make_blend(World& w, Entity e, Animator& a, const std::string& name, const AnimStateDef& def, AnimSource& out) {
    AnimatorRuntime& rt = a.rt;
    auto parsed = std::make_shared<AnimBlendDef>();
    for (const AnimGraphIssue& issue : read_anim_blend(*def.blend, "/blend", *parsed))
        if (!issue.warning)
            warn_once(w, e, a, std::format("state '{}': {}: {} {}", name, issue.pointer, issue.message, issue.hint));
    std::erase_if(parsed->points, [&](const AnimBlendPoint& p) {
        if (find_clip_index(rt, p.clip) >= 0) return false;
        warn_once(w, e, a,
                  std::format("state '{}': '{}' has no animation clip '{}'. {}", name, rt.skeleton->path, p.clip,
                              did_you_mean(p.clip, all_clip_names(rt))));
        return true;
    });
    if (parsed->points.empty()) return false;
    out = {};
    AnimBlendLayer& b = out.blend;
    b.state = name;
    b.voices.resize(parsed->points.size());
    b.def = std::move(parsed);
    if (!bind_blend(rt, b)) return false;
    anim_blend_update(b, a.values);
    if (!def.hasLoop)
        for (const AnimBlendVoice& v : b.voices)
            if (const int loop = clip_ref(rt, v.clip).loop; loop >= 0) {
                a.loop = loop == 1;
                break;
            }
    out.loop = a.loop;
    return true;
}

// apply_state for a state with `blend`.
bool apply_blend(World& w, Entity e, Animator& a, const std::string& name, const AnimStateDef& def, const Fade& fade,
                 bool restart) {
    std::string why;
    if (!resolve_skeleton(w, e, a, &why)) {
        warn_once(w, e, a, std::format("state '{}': {}", name, why));
        return false;
    }
    AnimatorRuntime& rt = a.rt;
    AnimSource next;
    if (!make_blend(w, e, a, name, def, next)) return false;
    AnimBlendLayer& b = next.blend;
    if (!restart && !rt.sources.empty() && rt.sources.back().blend.def && rt.sources.back().blend.state == name) {
        // The graph file changed: the blend of this state goes on from where it was, fading as it was.
        const AnimSource& old = rt.sources.back();
        next.fadeElapsed = old.fadeElapsed;
        next.fadeDuration = old.fadeDuration;
        next.fadeCurve = old.fadeCurve;
        anim_blend_place(b, old.blend.phase, next.loop);
        if (!b.def->sync)  // each clip at its own time
            for (std::size_t i = 0; i < b.voices.size(); ++i)
                for (std::size_t j = 0; j < old.blend.voices.size(); ++j)
                    if (old.blend.def->points[j].clip == b.def->points[i].clip)
                        b.voices[i].time = b.voices[i].from = old.blend.voices[j].time;
        b.fresh = old.blend.fresh;
        rt.sources.back() = std::move(next);
        show_dominant(rt.sources.back());
        publish_top(a);
        return false;
    }
    double phase = 0.0;
    if (b.def->sync) phase = anim_blend_shared_phase(b, std::size_t(b.dominant), 0.0f, next.loop);
    anim_blend_place(b, phase, next.loop);  // the dominant clip starts at its beginning, the others in step with it
    b.fresh = true;
    if (fade.time > 0.0f && current_clip(rt) >= 0) {
        fade_out_top(a, next, fade);
    } else {
        rt.sources.clear();
        rt.cutPending = true;
    }
    reset_fade_rules(rt);
    rt.sources.push_back(std::move(next));
    show_dominant(rt.sources.back());
    rt.prevTime = -1.0f;
    rt.finished = false;
    a.playing = true;
    publish_top(a);
    return true;
}

// Where the clip on top is between its sync markers, for a transition with `sync`.
struct SyncPosition {
    bool valid = false;
    std::string mark;         // the marker it passed last (empty: none) ...
    int nth = 0;              // ... and which one of that name
    double part = 0.0;        // how far it is to the next one, 0..1
    double normalized = 0.0;  // time / duration: what counts where the names do not match
};

SyncPosition sync_position(const Animator& a) {
    const AnimatorRuntime& rt = a.rt;
    SyncPosition out;
    const int clip = current_clip(rt);
    if (clip < 0 || std::size_t(clip) >= rt.skeleton->clips.size() + extra_clips(rt).size()) return out;
    const AnimClip& c = clip_ref(rt, clip);
    const AnimBlendLayer& b = rt.sources.back().blend;
    out.valid = true;
    out.normalized = c.duration > 0.0f ? std::clamp(double(a.time) / double(c.duration), 0.0, 1.0) : 0.0;
    std::vector<std::string> names;
    std::size_t at = 0;
    if (b.def && b.def->sync && !b.marks.empty()) {
        const double pos = std::clamp(b.phase, 0.0, 1.0) * double(b.marks.size());
        at = std::min(b.marks.size() - 1, std::size_t(pos));
        out.part = pos - double(at);
        names = b.marks;
    } else {
        std::vector<AnimPhaseMark> marks;
        clip_marks(rt, c, marks);
        if (marks.empty()) return out;
        const float p = float(out.normalized);
        at = marks.size() - 1;
        for (std::size_t i = 0; i < marks.size(); ++i)
            if (marks[i].phase <= p) at = i;
        const float from = marks[at].phase, to = marks[(at + 1) % marks.size()].phase;
        const float len = to > from ? to - from : to - from + 1.0f;
        const float gone = p >= from ? p - from : p - from + 1.0f;
        out.part = len > 0.0f ? std::clamp(double(gone / len), 0.0, 1.0) : 0.0;
        for (const AnimPhaseMark& m : marks) names.push_back(m.name);
    }
    out.mark = names[at];
    out.nth = int(std::count(names.begin(), names.begin() + std::ptrdiff_t(at), out.mark));
    return out;
}

// Starts what was just put on top where `from` was: at the same marker and part of the way to the next, else at the same
// part of its length.
void place_in_sync(Animator& a, const SyncPosition& from) {
    AnimatorRuntime& rt = a.rt;
    if (rt.sources.empty()) return;
    AnimSource& top = rt.sources.back();
    // The index of the mark in `names` (the nth of its name, else the first), or -1.
    auto find = [&](const std::vector<std::string>& names) {
        int first = -1, seen = 0;
        for (std::size_t i = 0; i < names.size() && !from.mark.empty(); ++i) {
            if (names[i] != from.mark) continue;
            if (seen++ == from.nth) return int(i);
            if (first < 0) first = int(i);
        }
        return first;
    };
    if (top.blend.def) {
        AnimBlendLayer& b = top.blend;
        double phase = from.normalized;
        if (b.def->sync && !b.marks.empty()) {
            const int at = find(b.marks);
            phase = at >= 0 ? (double(at) + from.part) / double(b.marks.size())
                            : anim_blend_shared_phase(b, std::size_t(b.dominant), float(from.normalized), a.loop);
        }
        anim_blend_place(b, phase, a.loop);
        show_dominant(top);
        publish_top(a);
        rt.prevTime = a.time > 0.0f ? a.time : -1.0f;
        return;
    }
    const AnimClip& c = clip_ref(rt, top.clip);
    std::vector<AnimPhaseMark> marks;
    clip_marks(rt, c, marks);
    std::vector<std::string> names;
    for (const AnimPhaseMark& m : marks) names.push_back(m.name);
    double p = from.normalized;
    if (const int at = find(names); at >= 0) {
        const float start = marks[std::size_t(at)].phase, to = marks[std::size_t(at + 1) % marks.size()].phase;
        const float len = to > start ? to - start : to - start + 1.0f;
        p = double(start) + from.part * double(len);
        if (p >= 1.0) p -= 1.0;
    }
    top.time = a.time = rt.lastTime = float(p * double(c.duration));
    rt.prevTime = a.time > 0.0f ? a.time : -1.0f;
}

// Whether what plays on top is what the state says to play (a script may have put something else there).
bool plays_state(const Animator& a, const AnimStateDef& def) {
    const AnimatorRuntime& rt = a.rt;
    if (rt.sources.empty()) return false;
    if (def.blend) return bool(rt.sources.back().blend.def) && rt.sources.back().blend.state == a.state;
    return def.clip && *def.clip == rt.activeClip;
}

// Animator.speed keeps the size of a state's speed; its direction is the runtime's.
void apply_speed(Animator& a, const AnimStateDef& def, float speed, bool content) {
    a.speed = anim_directed_speed(def, speed, a.loop, content, a.rt.machine.reverse);
}

// Sets the Animator's loop and speed from the state `name` and plays its clip or blend; `restart` false leaves a clip
// that is already the Animator's where it is, and keeps the phase of a blend that is already on top. True when what plays
// on top started anew.
bool apply_state(World& w, Entity e, Animator& a, const std::string& name, const AnimStateDef& def, const Fade& fade,
                 bool restart) {
    AnimatorRuntime& rt = a.rt;
    a.loop = def.loop;
    a.speed = def.speed;
    const float speed = anim_state_speed(def, a.values);
    if (def.blend) {
        const bool made = apply_blend(w, e, a, name, def, fade, restart);
        apply_speed(a, def, speed, plays_state(a, def));
        return made;
    }
    bool made = false;
    if (def.clip && !def.clip->empty()) {
        const bool blended = !rt.sources.empty() && rt.sources.back().blend.def;
        if (restart || blended || *def.clip != rt.activeClip) {
            const bool goesOn = !blended && a.playing && !rt.finished && rt.activeClip == *def.clip;
            auto r = play_clip(w, e, a, *def.clip, fade);
            if (!r) {
                warn_once(w, e, a, std::format("state '{}': {}", name, r.error().to_string()));
                apply_speed(a, def, speed, false);
                return false;
            }
            made = !goesOn;
        }
        const int clip = current_clip(rt);
        if (!def.hasLoop && clip >= 0 && clip_ref(rt, clip).loop >= 0)
            a.loop = clip_ref(rt, clip).loop == 1;  // a clip file's `loop` is the default of a state that does not say
        if (clip >= 0) rt.sources.back().loop = a.loop;
    }
    apply_speed(a, def, speed, plays_state(a, def));
    return made;
}

// Starts what is on top `offset` cycles in.
void place_at_offset(Animator& a, double offset) {
    AnimatorRuntime& rt = a.rt;
    if (rt.sources.empty()) return;
    AnimSource& top = rt.sources.back();
    const double at = a.loop ? offset - std::floor(offset) : std::min(offset, 1.0);
    if (top.blend.def) {
        anim_blend_place(top.blend, at, a.loop);
        show_dominant(top);
        publish_top(a);
    } else {
        const float dur = clip_ref(rt, top.clip).duration;
        top.time = a.time = rt.lastTime = float(at * double(dur));
    }
    rt.prevTime = a.time > 0.0f ? a.time : -1.0f;
}

// Goes to the state `how.to` names (a machine is entered on the way down). False when it names none (the Animator stays
// where it was). `how.kept` below 0: the machine starts, so nothing is left and no history is kept.
bool enter_state(World& w, Entity e, Animator& a, const AnimPick& how) {
    const Json& states = *anim_machine(a).states;
    if (!anim_find_state(states, how.to)) {
        warn_once(w, e, a, std::format("state '{}' is not in `states`", how.to));
        return false;
    }
    AnimMachineRuntime& mr = a.rt.machine;
    const std::string prev = a.state;
    if (how.kept >= 0) anim_record_history(states, prev, mr);
    const std::string name = anim_enter_path(w, e, a, mr, states, how.to);
    const Json* state = anim_find_state(states, name);
    if (!state) {
        warn_once(w, e, a, std::format("state '{}' is not in `states`", name));
        return false;
    }
    if (how.kept >= 0) anim_emit_exits(w, e, states, prev, name, how.kept, layer_of(a));
    a.state = mr.active = name;
    const AnimStateDef def = anim_state_def(*state, true);
    const SyncPosition from = how.sync ? sync_position(a) : SyncPosition{};
    Fade fade(how.fade);
    fade.curve = how.curve;
    fade.frozen = how.frozen;
    const bool made = apply_state(w, e, a, name, def, fade, true);
    if (made && from.valid)
        place_in_sync(a, from);
    else if (how.offset > 0.0f && plays_state(a, def))
        place_at_offset(a, double(how.offset));
    mr.cycles = double(how.offset);
    mr.fadeTail = false;
    mr.interrupt = how.interrupt;
    mr.fadeFrom = how.from;
    if (how.kept >= 0) anim_log_transition(w, a, a.rt.layer, prev, name, how);
    anim_emit_enters(w, e, states, prev, name, how.kept, layer_of(a));
    return true;
}

// Goes to `state` without a transition.
bool jump_to_state(World& w, Entity e, Animator& a, const std::string& state, float fade, int kept = kAnimMaxDepth) {
    AnimPick how;
    how.to = state;
    how.from = a.state;
    how.fade = fade;
    how.kept = kept;
    return enter_state(w, e, a, how);
}

// Whether `path` is the state that plays, or a machine around it, and what it plays has not ended: like the clip that
// already plays, `play` leaves it alone.
bool still_plays(const Animator& a, std::string_view path) {
    const Json& states = *anim_machine(a).states;
    const Json* state = anim_path_inside(states, a.state, path) ? anim_find_state(states, a.state) : nullptr;
    if (!state) return false;
    const AnimStateDef def = anim_state_def(*state, true);
    if (!def.blend && (!def.clip || def.clip->empty())) return true;
    return a.playing && !a.rt.finished && plays_state(a, def);
}

// Whether the state that plays takes no time: it has nothing to play, or a clip without length.
bool state_without_length(const Animator& a) {
    const Json* state = anim_find_state(*anim_machine(a).states, a.state);
    if (!state) return false;
    const AnimStateDef def = anim_state_def(*state, true);
    if (def.blend) return false;
    const int clip = def.clip ? find_clip_index(a.rt, *def.clip) : -1;
    return clip < 0 || !(clip_ref(a.rt, clip).duration > 0.0f);
}

bool is_fading(const AnimatorRuntime& rt) { return rt.sources.size() > 1 && rt.sources.back().fadeDuration > 0.0f; }

// At most one transition a step; true when it changed the state.
bool run_state_machine(World& w, Entity e, Animator& a) {
    const AnimMachine m = anim_machine(a);
    AnimMachineRuntime& mr = a.rt.machine;
    const AnimStep step{*m.states, *m.transitions, a.state, a.rt.finished, is_fading(a.rt), true};
    AnimPick pick;
    if (!anim_pick_transition(w, e, a, mr, step, pick)) {
        mr.shortStates = 0;
        return false;
    }
    const bool shortState = state_without_length(a);
    if (!enter_state(w, e, a, pick)) return false;
    anim_count_short(w, e, mr, shortState);
    return true;
}

// A `speed` that follows a parameter, and the direction of one that is negative.
void refresh_speed(Animator& a) {
    AnimMachineRuntime& mr = a.rt.machine;
    const Json* state = anim_find_state(*anim_machine(a).states, a.state);
    if (!state) {
        mr.reverse = false;
        return;
    }
    const AnimStateDef def = anim_state_def(*state, true);
    const bool content = plays_state(a, def);
    if (def.speedParam && content)
        apply_speed(a, def, anim_state_speed(def, a.values), true);
    else
        mr.reverse = content && def.speed < 0.0f && a.loop;
}

// The graph file changed under a playing machine: a state that is gone gives way to the start state, and the one that
// plays takes its new clip, loop and speed.
void apply_graph_change(World& w, Entity e, Animator& a, const AnimGraphChange& change) {
    const AnimResume resume = anim_graph_resume(w, e, a, change);
    if (resume.enter) jump_to_state(w, e, a, resume.state, 0.2f);
    if (resume.apply)
        if (const Json* state = anim_find_state(*anim_machine(a).states, resume.state))
            apply_state(w, e, a, resume.state, anim_state_def(*state, true), 0.2f, false);
    for (AnimSource& s : a.rt.sources)  // the file's `markers` may be other ones now
        if (s.blend.def && bind_blend(a.rt, s.blend) && s.blend.def->sync) {
            anim_blend_place(s.blend, s.blend.phase, s.loop);
            show_dominant(s);
        }
    if (!a.rt.sources.empty() && a.rt.sources.back().blend.def) publish_top(a);
}

// A script wrote another path into Animator.state: the machine goes there, without a fade.
void follow_written_state(World& w, Entity e, Animator& a) {
    AnimMachineRuntime& mr = a.rt.machine;
    if (a.state == mr.active) return;
    const Json& states = *anim_machine(a).states;
    if (a.state.empty() || !states.is_object() || states.empty()) {
        mr.active = a.state;
        return;
    }
    const std::string written = std::exchange(a.state, mr.active);
    if (!anim_find_state(states, written)) {
        warn_once(
            w, e, a,
            std::format("state '{}' is not in `states`. {}", written, did_you_mean(written, anim_state_paths(states))));
        return;
    }
    jump_to_state(w, e, a, written, 0.0f);
}

// ================================================================================================== playback ======

// The game feel actions of an event that fired (feel.h): they act on the entity that plays the clip.
void run_feel(World& w, Entity e, const std::vector<Json>& actions, const std::string& clip, float time) {
    if (actions.empty()) return;
    feel_run_clip_actions(w, e, actions, std::format("Animator '{}' clip '{}' at {:.2f} s", w.id_of(e), clip, time));
}

// The events of clip `index` in (from, to]; `everyOnly`: the ones that also fire when the clip is not a blend's heaviest.
// `backwards`: the clip plays in reverse, so those in [from, to), the later ones first.
void fire_events(World& w, Entity e, Animator& a, int index, float from, float to, bool everyOnly = false,
                 bool backwards = false) {
    struct Hit {
        float time;
        const Json* ev;
        const AnimClipEvent* own;
    };
    std::vector<Hit> hits;
    auto within = [&](float t) { return backwards ? t >= from && t < to : t > from && t <= to; };
    static const std::string none;
    const std::string& clipName = index >= 0 ? clip_ref(a.rt, index).name : none;
    if (a.events.is_array())
        for (std::size_t i = 0; i < a.events.size(); ++i) {
            const Json& ev = a.events[i];
            if (!inline_event_usable(w, e, false, i, ev)) continue;  // a wrong JSON type: said once, skipped
            const auto cit = ev.find("clip");
            if (cit == ev.end() || cit->get_ref<const std::string&>() != clipName) continue;
            if (const auto b = ev.find("blend"); everyOnly && (b == ev.end() || *b != "all")) continue;
            const auto tit = ev.find("time");
            const float t = tit != ev.end() ? tit->get<float>() : 0.0f;
            if (within(t)) hits.push_back({t, &ev, nullptr});
        }
    if (index >= 0)  // the events written in a 3D clip file
        for (const AnimClipEvent& ev : clip_ref(a.rt, index).events)
            if (within(ev.time) && (!everyOnly || ev.everyBlend)) hits.push_back({ev.time, nullptr, &ev});
    if (hits.empty()) return;
    std::stable_sort(hits.begin(), hits.end(),
                     [&](const Hit& x, const Hit& y) { return backwards ? x.time > y.time : x.time < y.time; });
    for (const Hit& h : hits) {
        if (h.own) {
            Json data = h.own->data.is_object() ? h.own->data : Json::object();
            data["clip"] = clipName;
            data["time"] = h.time;
            if (const std::string* layer = layer_of(a)) data["layer"] = *layer;
            if (!h.own->name.empty()) emit(w, h.own->name, e, std::move(data));
            run_feel(w, e, h.own->feel, clipName, h.time);
            continue;
        }
        const auto nit = h.ev->find("name");
        const std::string name = nit != h.ev->end() ? nit->get<std::string>() : std::string();
        if (!name.empty()) {
            Json data = Json::object({{"clip", clipName}, {"time", h.time}});
            if (const std::string* layer = layer_of(a)) data["layer"] = *layer;
            emit(w, name, e, std::move(data));
        }
        run_feel(w, e, feel_event_actions(*h.ev), clipName, h.time);
    }
}

// The events of one step of a blend: all those of its heaviest clip, and from the others that weigh enough only the ones
// marked for every clip of a blend. A clip at two points counts once.
void fire_blend_events(World& w, Entity e, Animator& a, const AnimBlendLayer& b, bool backwards) {
    const std::size_t dom = std::size_t(b.dominant);
    auto fire = [&](const AnimBlendVoice& v, bool everyOnly) {
        if (v.clip < 0) return;
        if (v.duration <= 0.0f) {  // it has only its start: once, as when it plays alone
            if (b.fresh) fire_events(w, e, a, v.clip, -1.0f, 0.0f, everyOnly);
            return;
        }
        if (backwards) {  // the window [time, from): where it was is included only when it has just started
            float to = b.fresh ? just_after(v.from) : v.from;
            int turns = int(std::clamp<long>(std::lround((v.time - v.from - v.moved) / v.duration), 0, 1000));
            for (; turns > 0; --turns) {
                fire_events(w, e, a, v.clip, 0.0f, to, everyOnly, true);
                to = just_after(v.duration);
            }
            fire_events(w, e, a, v.clip, v.time, to, everyOnly, true);
            return;
        }
        float from = b.fresh && v.from <= 1.0e-6f ? -1.0f : v.from;
        int wraps = a.loop ? int(std::clamp<long>(std::lround((v.from + v.moved - v.time) / v.duration), 0, 1000)) : 0;
        for (; wraps > 0; --wraps) {
            fire_events(w, e, a, v.clip, from, v.duration, everyOnly);
            from = -1.0f;
        }
        fire_events(w, e, a, v.clip, from, v.time, everyOnly);
    };
    fire(b.voices[dom], false);
    for (std::size_t i = 0; i < b.voices.size(); ++i) {
        const AnimBlendVoice& v = b.voices[i];
        bool counted = v.clip == b.voices[dom].clip;
        for (std::size_t j = 0; !counted && j < i; ++j)
            counted = b.voices[j].clip == v.clip && b.voices[j].weight > kBlendEventWeight;
        if (!counted && v.weight > kBlendEventWeight) fire(v, true);
    }
}

void emit_finished(World& w, Entity e, const Animator& a) {
    Json data = Json::object({{"clip", a.rt.activeClip}});
    if (const std::string* layer = layer_of(a)) data["layer"] = *layer;
    emit(w, "anim.finished", e, std::move(data));
}

// A layer with `sync`: its blend is put at the phase it follows, and what that moved each clip is what fires events.
// Comes back with the cycles moved. A jump of more than half a clip is a seek: it moves nothing.
double follow_blend(Animator& a, AnimSource& top) {
    static thread_local std::vector<float> was;
    was.clear();
    for (const AnimBlendVoice& v : top.blend.voices) was.push_back(v.time);
    const double before = top.blend.phase;
    anim_blend_place(top.blend, double(a.rt.syncPhase), a.loop);
    for (std::size_t i = 0; i < top.blend.voices.size(); ++i) {
        AnimBlendVoice& v = top.blend.voices[i];
        float moved = v.time - was[i];
        if (moved < 0.0f && a.loop) moved += v.duration;
        const bool seek = moved < 0.0f || moved > v.duration * 0.5f;
        v.from = seek ? v.time : was[i];
        v.moved = seek ? 0.0f : moved;
    }
    double travelled = top.blend.phase - before;
    if (travelled < 0.0) travelled += 1.0;
    return travelled > 0.5 ? 0.0 : travelled;
}

// The blend on top, one step: its phase, its events and its end.
void advance_blend_top(World& w, Entity e, Animator& a, float step) {
    AnimatorRuntime& rt = a.rt;
    AnimSource& top = rt.sources.back();
    if (!a.loop && rt.finished) {
        for (AnimBlendVoice& v : top.blend.voices) {
            v.from = v.time;
            v.moved = 0.0f;
        }
        return;
    }
    const bool backwards = rt.machine.reverse && rt.syncPhase < 0.0f;
    double travelled = 0.0;
    bool ended = false;
    if (rt.syncPhase >= 0.0f)
        travelled = follow_blend(a, top);
    else
        ended = anim_blend_advance(top.blend, backwards ? -step : step, a.loop, &travelled);
    rt.machine.cycles += travelled;
    if (!a.loop) rt.machine.cycles = std::min(rt.machine.cycles, 1.0);
    if (step > 0.0f) {
        fire_blend_events(w, e, a, top.blend, backwards);
        top.blend.fresh = false;
    }
    show_dominant(top);
    a.time = top.time;
    rt.prevTime = a.time;
    if (ended) {
        rt.finished = true;
        a.playing = false;
        rt.machine.fadeTail = rt.sources.size() > 1;
        emit_finished(w, e, a);
    }
}

// A looping clip in reverse, one step.
void advance_backwards(World& w, Entity e, Animator& a, int playing, float dur, float step) {
    AnimatorRuntime& rt = a.rt;
    float t = a.time - step;
    float to = rt.prevTime < 0.0f ? just_after(a.time) : rt.prevTime;  // where it starts counts once
    int guard = 0;
    while (t < 0.0f && step > 0.0f && ++guard < 1000) {
        fire_events(w, e, a, playing, 0.0f, to, false, true);
        to = just_after(dur);
        t += dur;
    }
    t = std::clamp(t, 0.0f, dur);
    if (step > 0.0f) fire_events(w, e, a, playing, t, to, false, true);
    a.time = t;
    if (step > 0.0f) rt.prevTime = t;
}

// The seconds the clip on top moves in a step of `dt`. A layer with `sync` moves to the point of the cycle it follows
// (a jump of more than half the clip, or back in a clip that does not loop, is a seek, which this makes).
float play_step(Animator& a, float dt) {
    AnimatorRuntime& rt = a.rt;
    if (rt.syncPhase < 0.0f || rt.sources.back().blend.def) return dt * std::max(0.0f, a.speed) * rt.speedScale;
    rt.machine.reverse = false;
    const float dur = clip_ref(rt, current_clip(rt)).duration;
    if (!(dur > 0.0f)) return 0.0f;
    float target = rt.syncPhase * dur;
    if (a.loop && target >= dur) target = std::nextafter(dur, 0.0f);
    float moved = target - a.time;
    if (moved < 0.0f && a.loop) moved += dur;
    if (moved >= 0.0f && moved <= dur * 0.5f) return moved;
    a.time = rt.lastTime = rt.prevTime = target;
    if (rt.finished && target < dur) {
        rt.finished = false;
        a.playing = true;
    }
    return 0.0f;
}

void advance(World& w, Entity e, Animator& a, float dt, float step) {
    AnimatorRuntime& rt = a.rt;
    const int playing = current_clip(rt);
    const bool blended = bool(rt.sources.back().blend.def);
    const float dur = clip_ref(rt, playing).duration;
    float t = a.time + step;
    if (blended) {
        advance_blend_top(w, e, a, step);
    } else if (dur <= 0.0f) {
        if (!rt.finished && step > 0.0f) fire_events(w, e, a, playing, rt.prevTime, 0.0f);
        a.time = 0.0f;
        rt.prevTime = 0.0f;
        // A layer's clip with no length is over as soon as it has played: a one-shot gives the layer back.
        if (!rt.layer.empty() && !a.loop && !rt.finished) {
            rt.finished = true;
            a.playing = false;
            emit_finished(w, e, a);
        }
    } else if (a.loop) {
        rt.machine.cycles += double(step) / double(dur);
        if (rt.machine.reverse) {
            advance_backwards(w, e, a, playing, dur, step);
        } else {
            int guard = 0;
            while (t >= dur && step > 0.0f && ++guard < 1000) {
                fire_events(w, e, a, playing, rt.prevTime, dur);
                rt.prevTime = -1.0f;
                t -= dur;
            }
            if (step > 0.0f) fire_events(w, e, a, playing, rt.prevTime, t);
            a.time = t;
            rt.prevTime = t;
        }
    } else if (!rt.finished) {
        rt.machine.cycles = std::min(1.0, double(t) / double(dur));
        if (t >= dur) {
            fire_events(w, e, a, playing, rt.prevTime, dur);
            a.time = dur;
            rt.prevTime = dur;
            rt.finished = true;
            a.playing = false;
            rt.machine.fadeTail = rt.sources.size() > 1;
            emit_finished(w, e, a);
        } else {
            if (step > 0.0f) fire_events(w, e, a, playing, rt.prevTime, t);
            a.time = t;
            rt.prevTime = t;
        }
    }
    rt.lastTime = a.time;
    sync_top(a);
    // The clips under it keep playing while they fade out (a frozen one stands still); a fade that is over drops what is
    // under it.
    for (std::size_t i = 0; i + 1 < rt.sources.size(); ++i) {
        AnimSource& s = rt.sources[i];
        if (s.frozen) continue;
        const float own = s.reverse ? -step : step;
        if (s.blend.def) {
            anim_blend_advance(s.blend, own, s.loop);
            show_dominant(s);
            continue;
        }
        const float fd = clip_ref(rt, s.clip).duration;
        s.time += own;
        if (fd > 0.0f) s.time = s.loop ? std::fmod(s.time, fd) : std::min(s.time, fd);
        if (s.time < 0.0f) s.time += fd > 0.0f ? fd : -s.time;
    }
    for (std::size_t i = rt.sources.size(); i-- > 1;) {
        AnimSource& s = rt.sources[i];
        if (s.fadeDuration <= 0.0f) continue;
        s.fadeElapsed += dt;
        if (s.fadeElapsed < s.fadeDuration) continue;
        s.fadeElapsed = s.fadeDuration = 0.0f;
        s.fadeCurve = 0;
        rt.sources.erase(rt.sources.begin(), rt.sources.begin() + std::ptrdiff_t(i));
        rt.machine.fadeTail = false;
        break;
    }
}

// How much of a source covers the ones under it: its weight, times how far its fade-in has gone (on its curve).
float source_share(const AnimSource& s) {
    if (s.fadeDuration <= 0.0f) return s.weight;
    float gone = std::clamp(s.fadeElapsed / s.fadeDuration, 0.0f, 1.0f);
    if (s.fadeCurve != 0) gone = std::clamp(clip_ease(s.fadeCurve, gone), 0.0f, 1.0f);
    return s.weight * gone;
}

// ============================================================================================ root motion ======
// Animator.rootMotion: the movement of the root bone is taken out of the pose and handed to the entity. It is extracted in the
// sequential part of the step (update_one); build_palette only reads what update_one stored (the start of each clip) and works on its own
// pose, so the pose jobs share nothing. Everything is + - * / and fa::det trigonometry: the same bits on every machine.

constexpr std::size_t kRootChainMax = 8;  // ancestors of the root bone that count (a rig's root has none or one)

struct RootFrame {
    Vec3 pos{0, 0, 0};  // model space
    float yaw = 0.0f;   // radians, where the root's forward (+Z) points seen from above
};
struct RootDelta {
    Vec3 d{0, 0, 0};  // displacement in the frame of the root's heading at the start
    float yaw = 0.0f;
};

float yaw_of(Vec3 forward) {
    return forward.x * forward.x + forward.z * forward.z > 1e-10f ? det::atan2(forward.x, forward.z) : 0.0f;
}
float wrap_pi(float a) {
    while (a > kPi) a -= kTau;
    while (a <= -kPi) a += kTau;
    return a;
}
// v rotated by `yaw` about +Y (forward +Z turns towards +X).
Vec3 rotate_yaw(Vec3 v, float yaw) {
    const float c = det::cos(yaw), s = det::sin(yaw);
    return {c * v.x + s * v.z, v.y, -s * v.x + c * v.z};
}

Mat4 local_matrix(Vec3 t, Quat r, Vec3 s) { return Mat4::translate(t) * Mat4::from_quat(r) * Mat4::scale(s); }

// The root bone of the model for `a.rootBone`: the bone named so, else the rig's root role, else a bone called hips or pelvis, else the
// first joint of the skin. Sets rt.rootNode and rt.rootChain; -1 when the model has none.
void resolve_root(World& w, Entity e, Animator& a) {
    AnimatorRuntime& rt = a.rt;
    const SkeletonAsset& sk = *rt.skeleton;
    if (rt.rootNode != -2 && rt.rootNodeFor == &sk && rt.rootNodeKey == a.rootBone) return;
    rt.rootNodeFor = &sk;
    rt.rootNodeKey = a.rootBone;
    for (AnimSource& s : rt.sources) {  // the start values belong to the bone they were sampled on
        s.root = {};
        for (AnimBlendVoice& v : s.blend.voices) v.root = {};
    }
    rt.rootChain.clear();
    int node = -1;
    if (!a.rootBone.empty()) {
        node = sk.find_node(a.rootBone);
        if (node < 0) {
            std::vector<std::string> names;
            for (const SkelNode& n : sk.nodes) names.push_back(n.name);
            FA_WARN("animation", "entity '{}' Animator.rootBone '{}' is not a bone of '{}': no root motion. {}",
                    w.id_of(e), a.rootBone, sk.path, did_you_mean(a.rootBone, names));
        }
    } else {
        const Rig3D rig = make_rig3d(sk, 0);
        if (rig.hasRoles) node = rig.find_role("root", 0, "");
        for (std::size_t i = 0; node < 0 && i < sk.nodes.size(); ++i) {
            std::string lower = sk.nodes[i].name;
            for (char& ch : lower) ch = char(std::tolower(static_cast<unsigned char>(ch)));
            if (lower.ends_with("hips") || lower.ends_with("pelvis")) node = int(i);
        }
        if (node < 0 && !sk.skins.empty() && !sk.skins[0].joints.empty()) node = sk.skins[0].joints[0];
    }
    rt.rootNode = node;
    for (int n = node; n >= 0 && rt.rootChain.size() < kRootChainMax; n = sk.nodes[std::size_t(n)].parent)
        rt.rootChain.insert(rt.rootChain.begin(), n);
}

// Where the root is and which way it looks, from the local transforms of the chain (top-most ancestor first).
RootFrame frame_of_chain(const std::vector<int>& chain, const Vec3* t, const Quat* r, const Vec3* s) {
    Mat4 g;
    for (std::size_t i = 0; i < chain.size(); ++i) g = g * local_matrix(t[i], r[i], s[i]);
    RootFrame f;
    f.pos = g.translation();
    f.yaw = yaw_of(g.transform_dir({0, 0, 1}));
    return f;
}

// The root at `time` of `clip`: rest values, then what the clip's channels drive on the chain's bones.
RootFrame sample_root(const SkeletonAsset& sk, const AnimClip& clip, const std::vector<int>& chain, float time) {
    Vec3 t[kRootChainMax], s[kRootChainMax];
    Quat r[kRootChainMax];
    for (std::size_t i = 0; i < chain.size(); ++i) {
        const SkelNode& n = sk.nodes[std::size_t(chain[i])];
        t[i] = n.translation;
        r[i] = n.rotation;
        s[i] = n.scale;
    }
    time = std::clamp(time, 0.0f, clip.duration);
    for (const AnimChannel& c : clip.channels) {
        if (c.path == AnimPath::Weights || c.times.empty()) continue;
        std::size_t slot = chain.size();
        for (std::size_t i = 0; i < chain.size(); ++i)
            if (chain[i] == c.node) slot = i;
        if (slot == chain.size()) continue;
        float v[4];
        sample_channel(c, time, v);
        if (c.path == AnimPath::Translation)
            t[slot] = {v[0], v[1], v[2]};
        else if (c.path == AnimPath::Scale)
            s[slot] = {v[0], v[1], v[2]};
        else
            r[slot] = normalize(Quat{v[0], v[1], v[2], v[3]});
    }
    return frame_of_chain(chain, t, r, s);
}

// The movement of the root from `ta` to `tb` of the clip, no wrap in between, in the frame of the entity at `ta`. The visible pose keeps
// the root's heading at the clip's start (`startYaw`) and the entity carries the clip's turn since, so a movement seen in the clip's own
// axes is turned back by that turn (not by the absolute heading): a clip that starts facing -Z and walks along -Z, looping or not, moves
// the entity along its own -Z, the way the pose faces.
RootDelta root_span(const SkeletonAsset& sk, const AnimClip& clip, const std::vector<int>& chain, float startYaw,
                    float ta, float tb) {
    const RootFrame fromFrame = sample_root(sk, clip, chain, ta), toFrame = sample_root(sk, clip, chain, tb);
    RootDelta out;
    out.d = rotate_yaw(toFrame.pos - fromFrame.pos, -wrap_pi(fromFrame.yaw - startYaw));
    out.yaw = wrap_pi(toFrame.yaw - fromFrame.yaw);
    return out;
}
// `next` happens after `acc`: its displacement is in the frame `acc` ended in.
void root_append(RootDelta& acc, const RootDelta& next) {
    acc.d = acc.d + rotate_yaw(next.d, acc.yaw);
    acc.yaw += next.yaw;
}

// What the root does while the clip's time goes from `t0` by `step` seconds (negative: in reverse). Forwards, a looping clip that wraps is two spans,
// (end - t0) and (t - start), as many wraps as `advance` makes; a clip that does not loop stops at its end.
RootDelta root_travel(const SkeletonAsset& sk, const AnimClip& clip, const std::vector<int>& chain, float startYaw,
                      float t0, float step, bool loop) {
    RootDelta acc;
    const float dur = clip.duration;
    if (dur <= 0.0f || step == 0.0f) return acc;
    float from = t0, t = t0 + step;
    if (step < 0.0f) {  // in reverse, which only what loops does
        int guard = 0;
        while (t < 0.0f && loop && ++guard < 1000) {
            root_append(acc, root_span(sk, clip, chain, startYaw, from, 0.0f));
            from = dur;
            t += dur;
        }
        t = std::max(t, 0.0f);
    } else if (loop) {
        int guard = 0;
        while (t >= dur && ++guard < 1000) {  // the same wraps as advance()
            root_append(acc, root_span(sk, clip, chain, startYaw, from, dur));
            from = 0.0f;
            t -= dur;
        }
    } else {
        t = std::min(t, dur);
    }
    root_append(acc, root_span(sk, clip, chain, startYaw, from, t));
    return acc;
}

// Remembers where the root starts in `clip` (time 0) for the visible pose; computed again only when the clip changes.
void ensure_root_start(const AnimatorRuntime& rt, AnimRootStart& start, int clip) {
    if (start.clip == clip) return;
    start = {};
    start.clip = clip;
    if (clip < 0) return;
    const RootFrame f = sample_root(*rt.skeleton, clip_ref(rt, clip), rt.rootChain, 0.0f);
    start.pos = f.pos;
    start.yaw = f.yaw;
}

// The root travel of a blend in the step it just made: the weighted sum of what each of its clips travelled.
void blend_travel(const AnimatorRuntime& rt, AnimSource& s) {
    RootDelta sum;
    for (const AnimBlendVoice& v : s.blend.voices) {
        if (!(v.weight > 0.0f) || v.clip < 0) continue;
        const RootDelta d =
            root_travel(*rt.skeleton, clip_ref(rt, v.clip), rt.rootChain, v.root.yaw, v.from, v.moved, s.loop);
        sum.d = sum.d + d.d * v.weight;
        sum.yaw += d.yaw * v.weight;
    }
    s.travel = sum.d;
    s.travelYaw = sum.yaw;
}

// The visible pose keeps the root where the clip starts on the extracted axes: x and z (and y with `full`) at the start values and the
// heading at the start heading. The body follows the root, so it is the same pose seen from a root that does not travel. Works on `pose`
// only (a parallel job calls it).
void remove_root_motion(const SkeletonAsset& sk, const AnimatorRuntime& rt, RootMotionMode mode,
                        const AnimSource::RootStart& start, Pose& pose) {
    if (rt.rootNode < 0 || rt.rootChain.empty() || start.clip < 0) return;
    Mat4 parent;       // global matrix of the root's parent
    Quat parentRot{};  // global rotation of the root's parent
    const std::size_t last = rt.rootChain.size() - 1;
    for (std::size_t i = 0; i < last; ++i) {
        const std::size_t n = std::size_t(rt.rootChain[i]);
        parent = parent * local_matrix(pose.translation[n], pose.rotation[n], pose.scale[n]);
        parentRot = parentRot * pose.rotation[n];
    }
    const std::size_t node = std::size_t(rt.rootNode);
    const Mat4 global = parent * local_matrix(pose.translation[node], pose.rotation[node], pose.scale[node]);
    const Vec3 pos = global.translation();
    const float turn = start.yaw - yaw_of(global.transform_dir({0, 0, 1}));
    const Vec3 wanted{start.pos.x, mode == RootMotionMode::Full ? start.pos.y : pos.y, start.pos.z};
    const Quat yawBack{0.0f, det::sin(turn * 0.5f), 0.0f, det::cos(turn * 0.5f)};
    pose.translation[node] = last == 0 ? wanted : parent.inverse().transform_point(wanted);
    pose.rotation[node] = normalize(parentRot.conjugate() * yawBack * parentRot * pose.rotation[node]);
}

// True when `s` plays a clip marked additive (of a blend: any of the clips that weigh something).
bool plays_additive(const AnimatorRuntime& rt, const AnimSource& s) {
    if (!s.blend.def) return s.clip >= 0 && clip_ref(rt, s.clip).additive;
    return std::any_of(s.blend.voices.begin(), s.blend.voices.end(), [&](const AnimBlendVoice& v) {
        return v.weight > 0.0f && v.clip >= 0 && clip_ref(rt, v.clip).additive;
    });
}

// The mix of the sources into `pose`; `layer` and `voice` are scratch. Each source starts from `under` (null: the rest
// pose; its morph weights are not taken), `atStart` takes every clip at time 0 (the reference of an additive layer) and
// `only` leaves the channels nobody will read as they start.
void compose_sources(Animator& a, Pose& pose, Pose& layer, Pose& voice, const Pose* under, bool atStart,
                     const SampleFilter& only) {
    AnimatorRuntime& rt = a.rt;
    const SkeletonAsset& sk = *rt.skeleton;
    auto start = [&](Pose& p) {
        if (!under) {
            rest_pose_into(sk, p);
            return;
        }
        p.translation = under->translation;
        p.rotation = under->rotation;
        p.scale = under->scale;
        p.weights.clear();
    };
    start(pose);
    const bool rootOn = a.rootMotion != RootMotionMode::Off && rt.rootNode >= 0;
    sync_top(a);
    for (std::size_t i = 0; i < rt.sources.size(); ++i) {
        const AnimSource& s = rt.sources[i];
        Pose& out = i == 0 ? pose : layer;
        if (i > 0) start(layer);
        // `atStart` asks for the reference of an additive layer. That of a clip marked additive is the rest pose, which
        // `out` already is: its keys are differences, applied as they are. A pose frozen mid-fade is its own reference,
        // unless the fade goes into such a clip.
        if (s.frozen && rt.frozenPose.translation.size() == sk.nodes.size()) {
            if (!(atStart && plays_additive(rt, rt.sources.back()))) out = rt.frozenPose;
        } else if (!s.blend.def) {
            // Also a frozen source a save left without its pose: its clip, held.
            if (const AnimClip& clip = clip_ref(rt, s.clip); !(atStart && clip.additive)) {
                sample_filtered(sk, clip, atStart ? 0.0f : s.time, out, only);
                if (rootOn) remove_root_motion(sk, rt, a.rootMotion, s.root, out);
            }
        } else {
            // The clips that weigh something, each mixed in by its share of the weight taken so far.
            float taken = 0.0f;
            for (const AnimBlendVoice& v : s.blend.voices) {
                if (!(v.weight > 0.0f) || v.clip < 0) continue;
                Pose& into = taken > 0.0f ? voice : out;
                if (taken > 0.0f) start(voice);
                if (const AnimClip& clip = clip_ref(rt, v.clip); !(atStart && clip.additive)) {
                    sample_filtered(sk, clip, atStart ? 0.0f : v.time, into, only);
                    if (rootOn) remove_root_motion(sk, rt, a.rootMotion, v.root, into);
                }
                taken += v.weight;
                if (&into == &voice) blend_into(out, voice, v.weight / taken);
            }
        }
        if (i > 0) blend_into(pose, layer, source_share(s));
    }
}

// ---- layers: the pose of each over the one below, on the bones of its mask ----------------------------------------

// The nodes a clip that plays turns (the others rest in the layer's own picture, model space).
void rotation_driven(const Animator& a, std::vector<std::uint8_t>& out) {
    const AnimatorRuntime& rt = a.rt;
    out.assign(rt.skeleton->nodes.size(), 0);
    auto mark = [&](int clip) {
        if (clip < 0) return;
        for (const AnimChannel& c : clip_ref(rt, clip).channels)
            if (c.path == AnimPath::Rotation && !c.times.empty() && c.node >= 0 && std::size_t(c.node) < out.size())
                out[std::size_t(c.node)] = 1;
    };
    for (const AnimSource& s : rt.sources) {
        if (!s.blend.def) {
            mark(s.clip);
            continue;
        }
        for (const AnimBlendVoice& v : s.blend.voices)
            if (v.weight > 0.0f) mark(v.clip);
    }
}

void apply_layer(AnimLayer& l, Pose& pose) {
    Animator& play = l.play;
    const SkeletonAsset& sk = *play.rt.skeleton;
    const std::size_t n = sk.nodes.size();
    if (pose.translation.size() != n) return;
    const float share = std::min(1.0f, l.share());
    // One set of buffers per thread (the poses are built as jobs).
    static thread_local Pose own, first, scratchA, scratchB;
    static thread_local std::vector<Quat> below, above, after, start;
    static thread_local std::vector<std::uint8_t> driven, needed;
    const bool additive = l.def.additive, model = l.def.modelSpace;
    // A masked layer samples the bones it writes (in model space also their ancestors) and nothing else.
    SampleFilter only;
    only.morphs = !l.def.masked || !l.def.mask.morphs.empty();
    if (l.nodeWeight.size() == n) {
        needed.assign(n, 0);
        if (play.rootMotion != RootMotionMode::Off)  // taking it out of the root reads the chain above
            for (const int node : play.rt.rootChain)
                if (node >= 0 && std::size_t(node) < n) needed[std::size_t(node)] = 1;
        for (auto it = sk.order.rbegin(); it != sk.order.rend(); ++it) {  // children first
            const std::size_t i = std::size_t(*it);
            if (l.nodeWeight[i] > 0.0f) needed[i] = 1;
            const int p = sk.nodes[i].parent;
            if (model && needed[i] && p >= 0) needed[std::size_t(p)] = 1;
        }
        only.nodes = needed.data();
    }
    compose_sources(play, own, scratchA, scratchB, additive ? nullptr : &pose, false, only);
    if (additive) compose_sources(play, first, scratchA, scratchB, nullptr, true, only);
    if (model) {
        below.resize(n);
        above.resize(n);
        after.resize(n);
        start.resize(n);
        if (!additive) rotation_driven(play, driven);
    }
    for (const int node : sk.order) {  // parents first
        const std::size_t i = std::size_t(node);
        const float t = l.nodeWeight.size() == n ? share * l.nodeWeight[i] : share;
        if (t > 0.0f) {
            if (additive) {
                pose.translation[i] = pose.translation[i] + (own.translation[i] - first.translation[i]) * t;
                pose.scale[i] = pose.scale[i] + (own.scale[i] - first.scale[i]) * t;
            } else {
                pose.translation[i] = pose.translation[i] + (own.translation[i] - pose.translation[i]) * t;
                pose.scale[i] = pose.scale[i] + (own.scale[i] - pose.scale[i]) * t;
            }
        }
        if (!model) {
            if (!(t > 0.0f)) continue;
            if (additive) {
                const Quat change = normalize(first.rotation[i].conjugate() * own.rotation[i]);
                pose.rotation[i] = normalize(pose.rotation[i] * slerp(Quat{}, change, t));
            } else {
                pose.rotation[i] = t < 1.0f ? slerp(pose.rotation[i], own.rotation[i], t) : own.rotation[i];
            }
            continue;
        }
        // Model space: `below` is what there was, `after` what there is now, `above` the layer's own picture.
        const int p = sk.nodes[i].parent;
        const std::size_t up = p < 0 ? 0 : std::size_t(p);
        const Quat local = pose.rotation[i];
        below[i] = p < 0 ? local : below[up] * local;
        const Quat mine = additive || driven[i] ? own.rotation[i] : sk.nodes[i].rotation;
        above[i] = p < 0 ? mine : above[up] * mine;
        if (additive) start[i] = p < 0 ? first.rotation[i] : start[up] * first.rotation[i];
        if (!(t > 0.0f)) {
            after[i] = p < 0 ? local : after[up] * local;
            continue;
        }
        Quat target;
        if (additive)
            target = slerp(Quat{}, normalize(above[i] * start[i].conjugate()), t) * below[i];
        else
            target = t < 1.0f ? slerp(below[i], above[i], t) : above[i];
        after[i] = normalize(target);
        pose.rotation[i] = p < 0 ? after[i] : normalize(after[up].conjugate() * after[i]);
    }
    // Morph targets: a masked layer leaves them alone unless its mask names them.
    for (const auto& [name, value] : own.weights) {
        const bool taken = !l.def.masked || std::any_of(l.def.mask.morphs.begin(), l.def.mask.morphs.end(),
                                                        [&](const std::string& m) { return glob_match(m, name); });
        if (!taken) continue;
        const float* at = pose.find_weight(name);
        const float had = at ? *at : 0.0f;
        const float* from = additive ? first.find_weight(name) : nullptr;
        const float change = additive ? value - (from ? *from : 0.0f) : value - had;
        pose.set_weight(name, had + change * share);
    }
}

void build_palette(Animator& a) {
    AnimatorRuntime& rt = a.rt;
    // One set of buffers per thread (the poses are built as jobs), so a warm step allocates nothing.
    static thread_local Pose pose, layer, voice;
    compose_sources(a, pose, layer, voice);
    anim_apply_layers(a, pose);
    rt.pose = pose;
    // IK3D replaces it when it solves; SpringBones starts from it. Only an entity with a SpringBones needs the copy: any other
    // reader falls back to `pose` while this is empty (clear keeps the capacity).
    if (rt.needsSolvedPose) {
        rt.solvedPose = pose;
    } else {
        rt.solvedPose.translation.clear();
        rt.solvedPose.rotation.clear();
        rt.solvedPose.scale.clear();
    }
    animator_apply_pose(a, pose);
}

}  // namespace

void write_morph_weights(World& w, Entity e, Animator& a) {
    const std::vector<std::pair<std::string, float>>& weights = a.rt.pose.weights;
    std::vector<std::string>& written = a.rt.morphWritten;
    if ((weights.empty() && written.empty()) || !w.alive(e)) return;
    MorphWeights* m = w.get<MorphWeights>(e);
    if (!m) {
        // The game removed the component: a release has nothing to write 0 into, and must not add the component back.
        if (weights.empty()) {
            written.clear();
            return;
        }
        m = &w.add<MorphWeights>(e);
    }
    // A target the last step wrote that no clip drives now (a cross-fade ended, the clip changed or stopped) goes back to its
    // rest value 0 once, then the game owns it again.
    for (const std::string& name : written)
        if (!a.rt.pose.find_weight(name)) morph_set_weight(*m, name, 0.0f);
    for (const auto& [name, value] : weights) morph_set_weight(*m, name, std::isfinite(value) ? value : 0.0f);
    bool same = written.size() == weights.size();
    for (std::size_t i = 0; same && i < weights.size(); ++i) same = written[i] == weights[i].first;
    if (!same) {
        written.clear();
        for (const auto& wt : weights) written.push_back(wt.first);
    }
}

void animator_apply_pose(Animator& a, const Pose& pose, bool derived) {
    AnimatorRuntime& rt = a.rt;
    const SkeletonAsset& sk = *rt.skeleton;
    // One buffer per thread (the palettes are built as jobs): the globals of a pose are not kept.
    static thread_local std::vector<Mat4> globals;
    pose_globals_into(sk, pose, globals);
    a.skinPalettes.resize(sk.skins.size());
    for (std::size_t si = 0; si < sk.skins.size(); ++si) {
        const SkelSkin& s = sk.skins[si];
        std::vector<Mat4>& out = a.skinPalettes[si];
        out.clear();
        for (std::size_t j = 0; j < s.joints.size(); ++j)
            out.push_back(globals[std::size_t(s.joints[j])] * s.inverseBind[j]);
    }
    if (a.skinPalettes.empty())
        a.palette.clear();
    else
        a.palette = a.skinPalettes[0];
    static std::atomic<std::uint64_t> counter{
        0};  // shared: a reset runtime or a re-added Animator never repeats a number
    rt.poseSerial = counter.fetch_add(1, std::memory_order_relaxed) + 1;
    if (rt.cutPending) ++rt.cuts;
    rt.cutPending = false;
    if (!derived) rt.baseSerial = rt.poseSerial;
}

namespace {

// ---- what a blend publishes: Animator.blendWeights and Animator.blendState ------------------------------------------

double rounded(float v) { return std::round(double(v) * 1.0e6) / 1.0e6; }

// The weight of each clip of the blend on top (a clip at two points counts once), written in place while the clips are
// the same ones: no allocation in a step.
void publish_weights(Animator& a) {
    const AnimatorRuntime& rt = a.rt;
    if (rt.sources.empty() || !rt.sources.back().blend.def) {
        if (!a.blendWeights.is_object() || !a.blendWeights.empty()) a.blendWeights = Json::object();
        return;
    }
    const AnimBlendLayer& b = rt.sources.back().blend;
    const auto& points = b.def->points;
    auto first = [&](std::size_t i) {
        for (std::size_t j = 0; j < i; ++j)
            if (points[j].clip == points[i].clip) return false;
        return true;
    };
    auto weight = [&](std::size_t i) {
        float sum = 0.0f;
        for (std::size_t j = i; j < points.size(); ++j)
            if (points[j].clip == points[i].clip) sum += b.voices[j].weight;
        return rounded(sum);
    };
    bool fits = a.blendWeights.is_object();
    if (fits) {
        auto it = a.blendWeights.begin();
        for (std::size_t i = 0; fits && i < points.size(); ++i) {
            if (!first(i)) continue;
            fits = it != a.blendWeights.end() && it.key() == points[i].clip;
            if (!fits) break;
            it.value() = weight(i);
            ++it;
        }
        fits = fits && it == a.blendWeights.end();
    }
    if (fits) return;
    a.blendWeights = Json::object();
    for (std::size_t i = 0; i < points.size(); ++i)
        if (first(i)) a.blendWeights[points[i].clip] = weight(i);
}

bool holds_string(const Json& object, const char* key, const std::string& value) {
    const auto it = object.find(key);
    return it != object.end() && it->is_string() && it->get_ref<const std::string&>() == value;
}

// True when blendState already has one entry per source, of its kind and name, and `machine` or not.
bool state_fits(const Json& state, const AnimatorRuntime& rt, bool machine) {
    if (!state.is_object() || state.contains("machine") != machine) return false;
    const auto layers = state.find("layers");
    if (layers == state.end() || !layers->is_array() || layers->size() != rt.sources.size()) return false;
    if (state.find("finished") == state.end()) return false;
    for (std::size_t i = 0; i < rt.sources.size(); ++i) {
        const AnimSource& s = rt.sources[i];
        const Json& l = (*layers)[i];
        if (!l.is_object() || l.find("fade") == l.end() || l.find("elapsed") == l.end()) return false;
        if (s.blend.def) {
            const auto times = l.find("times");
            if (!holds_string(l, "state", s.blend.state) || times == l.end() || !times->is_array() ||
                times->size() != s.blend.voices.size() || l.find("phase") == l.end() || l.find("fresh") == l.end())
                return false;
        } else if (!holds_string(l, "clip", clip_ref(rt, s.clip).name) || l.find("time") == l.end()) {
            return false;
        }
        if (l.find("loop") == l.end() || l.contains("curve") != (s.fadeCurve != 0) ||
            l.contains("frozen") != s.frozen || l.contains("reverse") != s.reverse)
            return false;
    }
    return true;
}

// Replaces blendState by an empty object, keeping what it holds of the layers.
void clear_blend_state(Animator& a) {
    Json kept;
    if (a.blendState.is_object())
        if (auto it = a.blendState.find("layerMachines"); it != a.blendState.end()) kept = std::move(*it);
    a.blendState = Json::object();
    if (!kept.is_null()) a.blendState["layerMachines"] = std::move(kept);
}

// What a save needs of a blend (and of a fade from or into one) and of the machine (anim_machine_saved, or a fade with
// a rule of its own), written in place while its shape stays the same. A graph that uses neither writes nothing.
void publish_state(Animator& a) {
    const AnimatorRuntime& rt = a.rt;
    const AnimMachine m = anim_machine(a);
    const bool exitTime =
        m.states->is_object() && !m.states->empty() && anim_uses_exit_time(*m.states, *m.transitions, a.state);
    const bool fading = is_fading(rt);
    const bool machine = anim_machine_saved(rt.machine, exitTime, fading);
    const bool layered = std::any_of(rt.sources.begin(), rt.sources.end(), [](const AnimSource& s) {
        return s.blend.def || s.fadeCurve != 0 || s.frozen || s.reverse;
    });
    // A layer is always written: its time and state are nowhere else.
    if (!layered && !machine && rt.layer.empty()) {
        if (!a.blendState.is_object() ||
            (!a.blendState.empty() && !(a.blendState.size() == 1 && a.blendState.contains("layerMachines"))))
            clear_blend_state(a);
        return;
    }
    if (!state_fits(a.blendState, rt, machine)) {
        Json layers = Json::array();
        for (const AnimSource& s : rt.sources) {
            Json l = Json::object();
            if (s.blend.def) {
                l["state"] = s.blend.state;
                l["phase"] = 0.0;
                Json times = Json::array();
                for (std::size_t i = 0; i < s.blend.voices.size(); ++i) times.push_back(0.0);
                l["times"] = std::move(times);
                l["fresh"] = false;
            } else {
                l["clip"] = clip_ref(rt, s.clip).name;
                l["time"] = 0.0;
            }
            l["loop"] = true;
            l["fade"] = 0.0;
            l["elapsed"] = 0.0;
            if (s.fadeCurve != 0) l["curve"] = "";
            if (s.frozen) l["frozen"] = true;
            if (s.reverse) l["reverse"] = true;
            layers.push_back(std::move(l));
        }
        clear_blend_state(a);
        a.blendState["layers"] = std::move(layers);
        a.blendState["finished"] = false;
        if (machine) a.blendState["machine"] = Json::object();
    }
    if (machine) anim_machine_save(rt.machine, exitTime, fading, *a.blendState.find("machine"));
    Json& layers = *a.blendState.find("layers");
    for (std::size_t i = 0; i < rt.sources.size(); ++i) {
        const AnimSource& s = rt.sources[i];
        Json& l = layers[i];
        if (s.blend.def) {
            *l.find("phase") = s.blend.phase;
            Json& times = *l.find("times");
            for (std::size_t v = 0; v < s.blend.voices.size(); ++v) times[v] = double(s.blend.voices[v].time);
            *l.find("fresh") = s.blend.fresh;
        } else {
            *l.find("time") = double(s.time);
        }
        *l.find("loop") = s.loop;
        *l.find("fade") = double(s.fadeDuration);
        *l.find("elapsed") = double(s.fadeElapsed);
        if (s.fadeCurve != 0) l.find("curve")->get_ref<std::string&>() = clip_ease_names()[std::size_t(s.fadeCurve)];
    }
    *a.blendState.find("finished") = rt.finished;
}

void publish_blend(Animator& a) {
    publish_weights(a);
    publish_state(a);
}

// A number of a saved blend: 0 when it is missing or no number, and within [lo, hi].
double saved_number(const Json& object, const char* key, double lo, double hi) {
    const auto it = object.find(key);
    if (it == object.end() || !it->is_number()) return 0.0;
    const double v = it->get<double>();
    return std::isfinite(v) ? std::clamp(v, lo, hi) : 0.0;
}

// Rebuilds the sources and the machine of an Animator that starts from a.blendState, written back after a save. False
// when there is nothing (or nothing usable) to restore: the machine then enters `state` as usual.
bool restore_blend(World& w, Entity e, Animator& a) {
    if (!a.blendState.is_object()) return false;
    const auto layers = a.blendState.find("layers");
    const auto machine = a.blendState.find("machine");
    const bool hasMachine = machine != a.blendState.end() && machine->is_object();
    if (layers == a.blendState.end() || !layers->is_array() || (layers->empty() && !hasMachine) || layers->size() > 2)
        return false;
    AnimatorRuntime& rt = a.rt;
    const AnimMachine m = anim_machine(a);
    if (!m.states->is_object()) return false;
    const Json* current = anim_find_state(*m.states, a.state);
    if (!current || anim_sub_states(*current)) return false;
    const AnimStateDef now = anim_state_def(*current, true);  // `speed` stays as the save wrote it into the Animator
    const bool written = a.loop;  // so does `loop`: a script may have set it after the last step
    constexpr double kLong = 1.0e9;
    std::vector<AnimSource> sources;
    sources.reserve(2);
    for (const Json& l : *layers) {
        if (!l.is_object()) return false;
        AnimSource s;
        const auto loop = l.find("loop");  // each layer goes on with its own
        const bool looped = loop != l.end() && loop->is_boolean();
        const auto state = l.find("state");
        if (state != l.end() && state->is_string()) {
            const std::string name = state->get<std::string>();
            const Json* named = anim_find_state(*m.states, name);
            if (!named) return false;
            const AnimStateDef def = anim_state_def(*named, true);
            a.loop = def.loop;
            if (!def.blend || !make_blend(w, e, a, name, def, s)) return false;
            if (looped) s.loop = loop->get<bool>();
            AnimBlendLayer& b = s.blend;
            anim_blend_place(b, saved_number(l, "phase", 0.0, 1.0), s.loop);
            const auto times = l.find("times");
            if (times != l.end() && times->is_array() && times->size() == b.voices.size())
                for (std::size_t i = 0; i < b.voices.size(); ++i)
                    if (const Json& t = (*times)[i]; t.is_number())
                        b.voices[i].time = b.voices[i].from =
                            float(std::clamp(t.get<double>(), 0.0, double(b.voices[i].duration)));
            const auto fresh = l.find("fresh");
            b.fresh = fresh != l.end() && fresh->is_boolean() && fresh->get<bool>();
            show_dominant(s);
        } else {
            const auto clip = l.find("clip");
            if (clip == l.end() || !clip->is_string()) return false;
            s.clip = find_clip_index(rt, clip->get_ref<const std::string&>());
            if (s.clip < 0) return false;
            s.time = float(saved_number(l, "time", 0.0, kLong));
            if (looped)
                s.loop = loop->get<bool>();
            else if (sources.size() + 1 == layers->size()) {
                const AnimClip& c = clip_ref(rt, s.clip);
                s.loop = !now.hasLoop && c.loop >= 0 ? c.loop == 1 : now.loop;
            }
        }
        s.fadeDuration = float(saved_number(l, "fade", 0.0, kLong));
        s.fadeElapsed = float(saved_number(l, "elapsed", 0.0, kLong));
        if (const auto curve = l.find("curve"); curve != l.end() && curve->is_string()) {
            const std::vector<std::string>& names = clip_ease_names();
            for (std::size_t i = 0; i < names.size(); ++i)
                if (names[i] == curve->get_ref<const std::string&>()) s.fadeCurve = int(i);
        }
        const auto flag = [&](const char* key) {
            const auto it = l.find(key);
            return it != l.end() && it->is_boolean() && it->get<bool>();
        };
        s.frozen = flag("frozen");  // its pose is not saved: the clip or blend is held where it was
        s.reverse = flag("reverse");
        sources.push_back(std::move(s));
    }
    rt.sources = std::move(sources);
    const auto finished = a.blendState.find("finished");
    rt.finished = finished != a.blendState.end() && finished->is_boolean() && finished->get<bool>();
    if (hasMachine) anim_machine_load(*machine, rt.machine);
    rt.machine.active = a.state;
    a.loop = written;
    if (rt.sources.empty()) return true;
    rt.sources.back().loop = written;  // the Animator's `loop` is that of what plays on top
    rt.activeClip = a.clip = clip_ref(rt, rt.sources.back().clip).name;
    a.time = rt.lastTime = rt.prevTime = rt.sources.back().time;
    return true;
}

bool wants_layers(const Animator& a);
bool step_layers(World& w, Entity e, Animator& a, float dt);

// One animator's step; true when its pose must be built again (update_animators builds the poses afterwards, as jobs).
bool update_one(World& w, Entity e, Animator& a, float dt) {
    AnimatorRuntime& rt = a.rt;
    std::string why;
    if (!resolve_skeleton(w, e, a, &why)) {
        warn_once(w, e, a, why);
        return false;
    }
    bool dirty = rt.layer.empty() && a.palette.empty();
    bool seeked = false;
    a.rootDelta = {};
    a.rootYawDelta = 0.0f;
    rt.rootPending = false;
    if (a.rootMotion != rt.rootModeSeen) {  // the pose is built with or without the root's movement
        rt.rootModeSeen = a.rootMotion;
        dirty = true;
    }
    const AnimGraphChange change = anim_graph_sync(w, e, a, true);
    if (!rt.started) {
        rt.started = true;
        dirty = true;
        const AnimMachine m = anim_machine(a);
        if (a.values.empty() && m.params->is_object()) a.values = *m.params;
        if (restore_blend(w, e, a)) {
            // a.blendState was written back after a save: the machine goes on from there, with no onEnter
            refresh_speed(a);  // which way the state plays, before a transition fades it out
        } else if (m.states->is_object() && !m.states->empty()) {
            jump_to_state(w, e, a, anim_start_state(*m.states, a.state), 0.0f, -1);
        } else if (!a.clip.empty()) {
            auto r = play_clip(w, e, a, a.clip, 0.0f);
            if (!r) warn_once(w, e, a, r.error().to_string());
        }
    } else {
        if (change.reloaded) {
            apply_graph_change(w, e, a, change);
            dirty = true;
        }
        if (a.state != rt.machine.active) {
            follow_written_state(w, e, a);
            dirty = true;
        }
        if (a.clip != rt.activeClip) {
            dirty = true;
            if (a.clip.empty()) {
                rt.activeClip.clear();
                rt.sources.clear();
                rt.cutPending = true;
                a.time = rt.lastTime = 0.0f;
            } else {
                auto r = play_clip(w, e, a, a.clip, a.fade);
                if (!r) {
                    warn_once(w, e, a, r.error().to_string());
                    a.clip = rt.activeClip;
                }
            }
        }
        if (a.time != rt.lastTime) {  // a script seeked: no events for the jump
            // A long one (the shorter way round a loop) is a cut for the bodies on bones too; a script that moves the
            // time by hand every step is not.
            float jump = std::fabs(a.time - rt.lastTime);
            const int playing = current_clip(rt);
            if (const float length = playing >= 0 ? clip_ref(rt, playing).duration : 0.0f; a.loop && length > 0.0f) {
                jump = std::fmod(jump, length);
                jump = std::min(jump, length - jump);
            }
            if (jump > kSeekCut) rt.cutPending = true;
            if (!rt.sources.empty() && rt.sources.back().blend.def) {
                AnimSource& top = rt.sources.back();
                anim_blend_seek(top.blend, a.time, a.loop);
                top.blend.fresh = false;
                show_dominant(top);
                a.time = top.time;
            }
            rt.prevTime = a.time;
            rt.lastTime = a.time;
            if (const int clip = current_clip(rt); clip >= 0 && clip_ref(rt, clip).duration > 0.0f)
                rt.machine.cycles = std::floor(rt.machine.cycles) +
                                    std::clamp(double(a.time) / double(clip_ref(rt, clip).duration), 0.0, 1.0);
            dirty = true;
            seeked = true;
        }
    }
    if (run_state_machine(w, e, a)) dirty = true;
    // The weights of every blend follow the parameters of this step.
    for (AnimSource& s : rt.sources)
        if (s.blend.def && !s.frozen) {
            if (anim_blend_update(s.blend, a.values)) dirty = true;
            show_dominant(s);
        }
    if (!rt.sources.empty() && rt.sources.back().blend.def) publish_top(a);
    refresh_speed(a);
    const bool rootOn = a.rootMotion != RootMotionMode::Off;
    if (rootOn) {
        resolve_root(w, e, a);
        if (rt.rootNode >= 0)
            for (AnimSource& s : rt.sources) {
                ensure_root_start(rt, s.root, s.clip);
                for (AnimBlendVoice& v : s.blend.voices) ensure_root_start(rt, v.root, v.clip);
            }
    }
    // A fade goes on to its end when what comes in has already ended (a clip that does not loop, shorter than the fade).
    if ((a.playing || (rt.machine.fadeTail && rt.sources.size() > 1)) && current_clip(rt) >= 0 && dt > 0.0f) {
        // What the root does this step, taken before advance() moves the times: the clip that plays and, while a fade runs, the
        // ones fading out (blended with the fade's weight, like the poses). A step that follows a seek moves nothing.
        const bool track = rootOn && rt.rootNode >= 0 && !seeked;
        const float step = play_step(a, dt);
        if (track) {
            sync_top(a);
            for (std::size_t i = 0; i < rt.sources.size(); ++i) {
                AnimSource& s = rt.sources[i];
                if (s.blend.def && !s.frozen) continue;  // known once the blend moved
                const bool under = i + 1 < rt.sources.size();
                const bool back = under ? s.reverse : rt.machine.reverse;
                RootDelta travel;
                if (!s.frozen && (under || !rt.finished))
                    travel = root_travel(*rt.skeleton, clip_ref(rt, s.clip), rt.rootChain, s.root.yaw, s.time,
                                         back ? -step : step, s.loop);
                s.travel = travel.d;
                s.travelYaw = travel.yaw;
            }
        }
        advance(w, e, a, dt, step);
        dirty = true;
        if (track) {
            RootDelta out;
            for (std::size_t i = 0; i < rt.sources.size(); ++i) {  // what is still mixed after this step
                AnimSource& s = rt.sources[i];
                if (s.blend.def && !s.frozen) blend_travel(rt, s);
                if (i == 0) {
                    out = {s.travel, s.travelYaw};
                    continue;
                }
                const float k = source_share(s);
                out.d = out.d + (s.travel - out.d) * k;
                out.yaw = out.yaw + (s.travelYaw - out.yaw) * k;
            }
            if (a.rootMotion == RootMotionMode::Planar) out.d.y = 0.0f;
            if (std::isfinite(out.d.x + out.d.y + out.d.z + out.yaw)) {
                a.rootDelta = out.d;
                a.rootYawDelta = degrees(out.yaw);
                rt.rootPending = true;
            }
        }
    }
    // The layers read this step's triggers and parameters; theirs are the Animator's to clear.
    if (rt.layer.empty() && wants_layers(a) && step_layers(w, e, a, dt)) dirty = true;
    publish_blend(a);
    if (rt.layer.empty()) rt.triggers.clear();
    return dirty;
}

// ---- layers: each plays on a hidden Animator of its own (anim_layers_runtime.h), stepped like the base ---------------

// The state of a layer that declares a clip or a blend and no `states`.
constexpr const char* kLayerState = "layer";

bool wants_layers(const Animator& a) {
    if (a.rt.layers.get()) return true;
    if (a.layers.is_array() && !a.layers.empty()) return true;
    return !a.graph.empty() && a.rt.graph.file && !a.rt.graph.file->layers.is_null();
}

// A player at its beginning, from what the layer declares.
void reset_layer(AnimLayer& l) {
    const AnimLayerDef& def = l.def;
    Animator& p = l.play;
    p = Animator{};
    p.rt.layer = def.name;
    p.rt.speedScale = def.speed;
    p.loop = def.hasLoop ? def.loop : true;
    if (!def.states.empty()) {
        p.states = def.states;
        p.transitions = def.transitions;
        p.state = def.state;
    } else {
        Json state = Json::object();
        if (!def.blend.is_null())
            state["blend"] = def.blend;
        else if (!def.clip.empty())
            state["clip"] = def.clip;
        if (def.hasLoop) state["loop"] = def.loop;
        p.states = Json::object();
        p.states[kLayerState] = std::move(state);
        p.state = kLayerState;
    }
    l.gain = 1.0f;
    l.gainRate = 0.0f;
    l.once = false;
    l.emptied = false;
    l.posed = false;
}

// What a save keeps of the layer called `name`: blendState.layerMachines.<name>.
Json& layer_slot(Animator& a, const std::string& name) {
    if (!a.blendState.is_object()) a.blendState = Json::object();
    Json& all = a.blendState["layerMachines"];
    if (!all.is_object()) all = Json::object();
    Json& slot = all[name];
    if (!slot.is_object()) slot = Json::object();
    return slot;
}

void erase_layer_slot(Animator& a, const std::string& name) {
    if (!a.blendState.is_object()) return;
    const auto all = a.blendState.find("layerMachines");
    if (all == a.blendState.end()) return;
    if (all->is_object()) all->erase(name);
    if (!all->is_object() || all->empty()) a.blendState.erase("layerMachines");
}

// The fields of the slot, after `blend` (which publish_blend writes) is in place.
void write_layer_slot(const AnimLayer& l, Json& slot) {
    const Animator& p = l.play;
    if (!holds_string(slot, "state", p.state)) slot["state"] = p.state;
    if (l.overrideWeight >= 0.0f)
        slot["weight"] = double(l.overrideWeight);
    else
        slot["weight"] = nullptr;
    slot["current"] = double(l.weight);
    slot["rate"] = double(l.rate);
    slot["gain"] = double(l.gain);
    slot["gainRate"] = double(l.gainRate);
    slot["once"] = l.once;
    slot["fadeOut"] = double(l.fadeOut);
    slot["emptied"] = l.emptied;
    slot["loop"] = p.loop;
    slot["speed"] = double(p.speed);
    slot["playing"] = p.playing;
}

// Takes what a save left of the layer, before anything else happens to it.
void restore_layer(const Animator& a, AnimLayer& l) {
    if (l.restored) return;
    l.restored = true;
    if (!a.blendState.is_object()) return;
    const auto all = a.blendState.find("layerMachines");
    if (all == a.blendState.end() || !all->is_object()) return;
    const auto it = all->find(l.def.name);
    if (it == all->end() || !it->is_object()) return;
    const Json& slot = *it;
    auto flag = [&](const char* key, bool fallback) {
        const auto f = slot.find(key);
        return f != slot.end() && f->is_boolean() ? f->get<bool>() : fallback;
    };
    if (const auto w = slot.find("weight"); w != slot.end() && w->is_number())
        l.overrideWeight = float(saved_number(slot, "weight", 0.0, 1.0));
    l.weight = float(saved_number(slot, "current", 0.0, 1.0));
    l.rate = float(saved_number(slot, "rate", 0.0, 1.0e9));
    l.gain = float(saved_number(slot, "gain", 0.0, 1.0));
    l.gainRate = float(saved_number(slot, "gainRate", -1.0e9, 1.0e9));
    l.once = flag("once", false);
    l.fadeOut = float(saved_number(slot, "fadeOut", 0.0, 1.0e9));
    l.emptied = flag("emptied", false);
    l.live = true;
    Animator& p = l.play;
    if (const auto state = slot.find("state");
        state != slot.end() && state->is_string() && anim_find_state(p.states, state->get_ref<const std::string&>()))
        p.state = state->get<std::string>();
    p.loop = flag("loop", p.loop);
    p.speed = float(saved_number(slot, "speed", 0.0, 1.0e6));
    p.playing = flag("playing", true);
    if (l.emptied) {  // there is nothing to restore nor to start
        p.rt.started = true;
        p.rt.machine.active = p.state;
    }
}

bool same_content(const AnimLayerDef& a, const AnimLayerDef& b) {
    return a.clip == b.clip && a.blend == b.blend && a.states == b.states && a.transitions == b.transitions &&
           a.state == b.state && a.hasLoop == b.hasLoop && a.loop == b.loop;
}

// The layer list follows Animator.layers and the graph file: a layer that is still there with the same clips and states
// goes on playing. True when the list was made again.
bool sync_layers(World& w, Entity e, Animator& a) {
    AnimatorRuntime& rt = a.rt;
    static const std::shared_ptr<const AnimGraphAsset> noFile;
    const std::shared_ptr<const AnimGraphAsset>& file = a.graph.empty() ? noFile : rt.graph.file;
    AnimLayers& ls = rt.layers.ensure();
    if (ls.built && ls.file == file && ls.from == a.layers) return false;
    ls.built = true;
    ls.redraw = true;
    ls.file = file;
    ls.from = a.layers;

    static const Json none;
    const Json& masks = file ? file->masks : none;
    std::vector<AnimLayerDef> fileDefs, ownDefs, defs;
    if (file) read_anim_layers(file->layers, masks, "/layers", fileDefs);  // the loader reported what is wrong there
    for (const AnimGraphIssue& issue : read_anim_layers(a.layers, masks, "/layers", ownDefs, fileDefs))
        FA_WARN("animation", "entity '{}' Animator: {}: {} {}", w.id_of(e), issue.pointer, issue.message, issue.hint);
    merge_anim_layers(fileDefs, ownDefs, defs);

    std::vector<AnimLayer> next;
    next.reserve(defs.size());
    for (AnimLayerDef& def : defs) {
        auto named = [&](const AnimLayer& o) { return o.def.name == def.name; };
        if (std::any_of(next.begin(), next.end(), named)) continue;
        const auto old = std::find_if(ls.list.begin(), ls.list.end(), named);
        if (old != ls.list.end() && same_content(old->def, def)) {
            AnimLayer l = std::move(*old);
            if (def.weight != l.def.weight || def.weightParam != l.def.weightParam) {
                l.overrideWeight = -1.0f;
                l.rate = 0.0f;
            }
            l.play.rt.speedScale = def.speed;
            l.def = std::move(def);
            l.posed = false;  // the mask may be another
            next.push_back(std::move(l));
            old->def.name.clear();
            continue;
        }
        AnimLayer l;
        l.def = std::move(def);
        reset_layer(l);
        l.weight = l.def.weightParam.empty() ? l.def.weight : 0.0f;
        if (old != ls.list.end()) {  // other clips or states: what was saved of the old ones is not for these
            erase_layer_slot(a, l.def.name);
            l.restored = true;
            old->def.name.clear();
        }
        next.push_back(std::move(l));
    }
    for (const AnimLayer& gone : ls.list)
        if (!gone.def.name.empty() &&
            std::none_of(next.begin(), next.end(), [&](const AnimLayer& o) { return o.def.name == gone.def.name; }))
            erase_layer_slot(a, gone.def.name);
    ls.list = std::move(next);
    return true;
}

// The skeleton, the clips and the markers of the Animator, on the layer's player.
void prepare_layer(World& w, Entity e, Animator& a, AnimLayer& l) {
    AnimatorRuntime& rt = a.rt;
    Animator& p = l.play;
    if (p.rt.skeleton != rt.skeleton) {
        if (p.rt.skeleton) reset_layer(l);  // another model: its clips are other ones
        l.play.rt.skeleton = rt.skeleton;
        l.posed = false;
    }
    if (p.rt.extraClips != rt.extraClips) rebind_clips(p.rt, rt.extraClips);
    if (p.rt.graph.markers != rt.graph.markers) {
        p.rt.graph.markers = rt.graph.markers;
        for (AnimSource& s : p.rt.sources)
            if (s.blend.def) bind_blend(p.rt, s.blend);
    }
    p.rootMotion = a.rootMotion;
    p.rootBone = a.rootBone;
    if (!l.posed) {
        l.posed = true;
        l.nodeWeight.clear();
        if (l.def.masked)
            for (const AnimGraphIssue& issue : anim_mask_weights(*rt.skeleton, l.def.mask, "/mask", l.nodeWeight))
                FA_WARN("animation", "entity '{}' Animator: layer '{}': {}: {} {}", w.id_of(e), l.def.name,
                        issue.pointer, issue.message, issue.hint);
    }
    restore_layer(a, l);
}

// Plays nothing from now on.
void empty_layer(AnimLayer& l) {
    l.gain = 0.0f;
    l.gainRate = 0.0f;
    l.once = false;
    l.emptied = true;
    l.play.rt.sources.clear();
    l.play.rt.activeClip.clear();
    l.play.clip.clear();
}

float layer_weight_param(const Json& values, const std::string& name) {
    if (!values.is_object()) return 0.0f;
    const auto it = values.find(name);
    if (it == values.end()) return 0.0f;
    if (it->is_boolean()) return it->get<bool>() ? 1.0f : 0.0f;
    if (!it->is_number()) return 0.0f;
    const double v = it->get<double>();
    return std::isfinite(v) ? float(std::clamp(v, 0.0, 1.0)) : 0.0f;
}

// Where a player is in its cycle, 0..1; -1 when it plays nothing that has a length.
float cycle_of(const Animator& a) {
    const AnimatorRuntime& rt = a.rt;
    if (rt.sources.empty()) return -1.0f;
    const AnimSource& top = rt.sources.back();
    if (top.blend.def) return float(std::clamp(top.blend.phase, 0.0, 1.0));
    const float dur = clip_ref(rt, top.clip).duration;
    return dur > 0.0f ? std::clamp(a.time / dur, 0.0f, 1.0f) : -1.0f;
}

// The place of the base in its cycle, for a layer with `"sync": "base"`. With a MotionMatcher it is that of the clip it
// plays, `dt` further on: the matcher advances after the layers (a jump reaches them one step later).
float base_cycle(const Animator& a, bool matched, float dt) {
    if (!matched) return cycle_of(a);
    const AnimatorRuntime& rt = a.rt;
    const float dur = rt.matchedDuration;
    if (!(dur > 0.0f)) return -1.0f;
    const float t = rt.matchedTime + std::max(dt, 0.0f);
    return (rt.matchedLoop ? std::fmod(t, dur) : std::min(t, dur)) / dur;
}

// What a layer reads of its Animator, lent for a call (and given back by the same call).
void lend(Animator& a, Animator& p, Json& blend) {
    std::swap(a.values, p.values);
    std::swap(a.events, p.events);
    std::swap(a.rt.triggers, p.rt.triggers);
    std::swap(blend, p.blendState);
}

// One step of the layers, after the base's; true when the pose changes with it.
bool step_layers(World& w, Entity e, Animator& a, float dt) {
    AnimatorRuntime& rt = a.rt;
    sync_layers(w, e, a);
    AnimLayers& ls = *rt.layers.get();
    bool dirty = std::exchange(ls.redraw, false);
    const bool matched = rt.matched && w.get<MotionMatcher>(e);
    if (ls.list.empty()) {
        if (!(a.layers.is_array() && !a.layers.empty()) && !(ls.file && !ls.file->layers.is_null())) rt.layers.reset();
        return dirty;
    }
    for (AnimLayer& l : ls.list) {
        prepare_layer(w, e, a, l);
        const float before = l.share();
        const float declared =
            l.def.weightParam.empty() ? l.def.weight : layer_weight_param(a.values, l.def.weightParam);
        const float target = l.overrideWeight >= 0.0f ? l.overrideWeight : declared;
        if (l.rate > 0.0f) {
            const float most = l.rate * dt;
            l.weight = l.weight < target ? std::min(target, l.weight + most) : std::max(target, l.weight - most);
            if (l.weight == target) l.rate = 0.0f;
        } else {
            l.weight = target;
        }
        if (l.gainRate != 0.0f) {
            l.gain = std::clamp(l.gain + l.gainRate * dt, 0.0f, 1.0f);
            if (l.gainRate < 0.0f && l.gain <= 0.0f)
                empty_layer(l);
            else if (l.gainRate > 0.0f && l.gain >= 1.0f)
                l.gainRate = 0.0f;
        }
        if (l.share() != before) dirty = true;
        if (!(l.weight > 0.0f) && !(target > 0.0f)) {  // not playing: it starts again when the weight rises
            if (l.live) {
                reset_layer(l);
                l.live = false;
                erase_layer_slot(a, l.def.name);
                dirty = true;
            }
            continue;
        }
        l.live = true;
        Animator& p = l.play;
        p.rt.syncPhase = -1.0f;  // a one-shot runs on its own time: it has to end
        if (!l.once && l.def.sync == "base") {
            p.rt.syncPhase = base_cycle(a, matched, dt);
        } else if (!l.once && !l.def.sync.empty()) {
            for (const AnimLayer& other : ls.list)
                if (&other != &l && other.def.name == l.def.sync) p.rt.syncPhase = cycle_of(other.play);
        }
        Json& slot = layer_slot(a, l.def.name);
        Json& blend = slot["blend"];
        lend(a, p, blend);
        if (!l.emptied && update_one(w, e, p, dt)) dirty = true;
        if (l.once && p.rt.finished) {  // a one-shot is over: back to what the layer declares, else it fades out
            l.once = false;
            if (l.def.has_content()) {
                jump_to_state(w, e, p, kLayerState, l.fadeOut);
                publish_blend(p);
            } else if (l.fadeOut > 0.0f) {
                l.gainRate = -1.0f / l.fadeOut;
            } else {
                empty_layer(l);
                publish_blend(p);
            }
            dirty = true;
        }
        lend(a, p, blend);
        write_layer_slot(l, slot);
    }
    if (dt > 0.0f && rt.rootNode >= 0) anim_layers_root(a);
    return dirty;
}

// animator.stop: every layer goes back to its beginning.
void stop_layers(Animator& a) {
    AnimLayers* ls = a.rt.layers.get();
    if (!ls) return;
    for (AnimLayer& l : ls->list) {
        reset_layer(l);
        l.live = false;
        l.restored = true;
        erase_layer_slot(a, l.def.name);
    }
}

// Writes what a script just did to a layer that has started, so that a save before the next step keeps it.
void save_layer(Animator& a, AnimLayer& l) {
    if (!l.play.rt.started) return;
    Json& slot = layer_slot(a, l.def.name);
    Json& blend = slot["blend"];
    lend(a, l.play, blend);
    publish_blend(l.play);
    lend(a, l.play, blend);
    write_layer_slot(l, slot);
}

// The poses of the animators that changed this step (every channel of their clips sampled, the blend of a fade, the
// skinning palettes) are built as jobs once this many skeleton nodes are to be posed and the pool has a worker thread,
// kPoseGrain animators per chunk: a node costs ~0.2 us, a chunk a few microseconds to hand out. A job writes only its
// own animators' pose and palettes, so the result is the same either way.
constexpr std::size_t kParallelPoseNodes = 512;
constexpr std::size_t kPoseGrain = 2;

}  // namespace

namespace {
// Whether the pose is built this step. `wanted`: the step changed something the pose shows. Without rateByDistance that is the whole answer.
// With it a pose that is wanted but not allowed (a far or off-screen animator, AnimatorRuntime::rateEvery) stays `palettePending` until a step
// that is allowed builds it, so a character that stopped while far still ends in its last pose when it comes back. The first pose is always built.
bool rate_allows_pose(Animator& a, bool wanted) {
    AnimatorRuntime& rt = a.rt;
    // Something hangs from a bone (BoneAttachment) or a script asks where one is: the pose reaches the simulation, which must not
    // depend on the camera.
    if (!a.rateByDistance || rt.boneTarget || rt.boneQueried || rt.ragdollPose || rt.ragdollPartial) {
        const bool owed = rt.palettePending;
        rt.palettePending = false;
        rt.rateSkipped = 0;
        return wanted || owed;
    }
    if (!wanted && !rt.palettePending) return false;
    if (!a.palette.empty()) {
        if (rt.rateEvery == 0) {
            rt.palettePending = true;
            return false;
        }
        if (std::uint32_t(rt.rateSkipped) + 1u < std::uint32_t(rt.rateEvery)) {
            ++rt.rateSkipped;
            rt.palettePending = true;
            return false;
        }
    }
    rt.rateSkipped = 0;
    rt.palettePending = false;
    return true;
}
}  // namespace

void update_animation_rates(World& world, const AnimationRateLimits& limits) {
    // `rateEvery` is rewritten for every Animator (the cheap case is one comparison): an Animator whose flag was just turned off goes back to 1.
    const Entity cam = first_rendering_camera(world);
    const Camera* camera = cam.is_null() ? nullptr : world.get<Camera>(cam);
    const bool perspective = camera && camera->projection == Projection::Perspective;
    Vec3 origin{0, 0, 0}, forward{0, 0, 1};
    float halfAngle = 0.0f;
    if (perspective) {
        const Mat4 m = world.world_matrix(cam);
        origin = Vec3{m.at(3, 0), m.at(3, 1), m.at(3, 2)};
        forward = normalize(Vec3{-m.at(2, 0), -m.at(2, 1), -m.at(2, 2)});
        // The view cone that holds the whole picture: the half diagonal of the frustum. Its aspect is the camera's rectangle of the game target
        // when both are known; else (a viewport counted in design pixels, an unknown target) the widest the cone must cover, 4:1.
        const float fov = std::clamp(camera->fov, 1.0f, 170.0f) * 3.14159265f / 180.0f;
        float aspect = 4.0f;
        if (camera->viewportSpace == ViewportSpace::Screen && limits.target.x >= 1.0f && limits.target.y >= 1.0f &&
            std::isfinite(limits.target.x) && std::isfinite(limits.target.y)) {
            const Rect vp = clamped_camera_viewport(*camera);
            const float w = limits.target.x * vp.w, h = limits.target.y * vp.h;
            if (w >= 1.0f && h >= 1.0f) aspect = std::clamp(w / h, 0.05f, 20.0f);
        }
        halfAngle = det::atan(det::tan(fov * 0.5f) * std::sqrt(1.0f + aspect * aspect));
    }
    world.each<Animator>([&](Entity e, Animator& a) {
        std::uint8_t every = 1;
        if (a.rateByDistance && perspective) {
            const Vec3 d = world.world_position(e) - origin;
            const float dist = std::sqrt(dot(d, d));
            if (std::isfinite(dist)) {
                constexpr float kMargin = 3.0f;  // metres: the character's own size around its position
                const float angle = dist > kMargin ? det::acos(std::clamp(dot(d, forward) / dist, -1.0f, 1.0f)) : 0.0f;
                const float slack = dist > kMargin ? det::asin(kMargin / dist) : 0.0f;
                if (dist > kMargin && angle > std::min(halfAngle + slack, 3.1f))
                    every = 0;
                else if (dist <= limits.fullRateDistance)
                    every = 1;
                else if (dist <= limits.bakedDistance)
                    every = 2;
                else
                    every = 4;
            }
        }
        a.rt.rateEvery = every;
    });
}

namespace animdetail {
void emit_game_event(World& w, const std::string& name, Entity source, Json data) {
    fa::emit(w, name, source, std::move(data));
}
}  // namespace animdetail

void anim_apply_layers(Animator& a, Pose& pose) {
    AnimLayers* layers = a.rt.layers.get();
    if (!layers) return;
    for (AnimLayer& l : layers->list)
        if (l.share() > 0.0f && !l.play.rt.sources.empty() && l.play.rt.skeleton == a.rt.skeleton) apply_layer(l, pose);
}

void anim_layers_root(Animator& a) {
    const AnimLayers* layers = a.rt.layers.get();
    if (!layers || a.rootMotion == RootMotionMode::Off) return;
    for (const AnimLayer& l : layers->list) {
        if (!l.def.root || !(l.share() > 0.0f) || l.play.rt.sources.empty()) continue;
        const float k = std::min(1.0f, l.share());
        a.rootDelta = a.rootDelta + (l.play.rootDelta - a.rootDelta) * k;
        a.rootYawDelta = a.rootYawDelta + (l.play.rootYawDelta - a.rootYawDelta) * k;
        a.rt.rootPending = true;
    }
}

void animator_catch_up(World& world, Entity e) {
    Animator* a = world.get<Animator>(e);
    if (!a || !a->rt.palettePending || !a->rt.skeleton) return;
    a->rt.palettePending = false;
    a->rt.rateSkipped = 0;
    build_palette(*a);
    write_morph_weights(world, e, *a);
}

void update_animators(World& world, float dt) {
    // The state machines, clips, fades and events on this thread, in the order of the animators; then the poses.
    // Both lists keep their storage from step to step (no allocation once warm).
    static thread_local std::vector<Entity> posedList;
    static thread_local std::vector<Animator*> animList;
    std::vector<Entity>& posed = posedList;  // references: the jobs below run on threads with their own lists
    std::vector<Animator*>& anims = animList;
    posed.clear();
    anims.clear();
    std::size_t nodes = 0;
    world.each<Animator>([&](Entity e, Animator& a) {
        if (!world.active_in_hierarchy(e)) return;
        if (clipanim::uses_clip_files(world, e, a))
            clipanim::update(world, e, a, dt);
        else if (!feature_on(player_features(),
                             Feature::Mesh3D)) {  // no glTF skeletons here: say so once (a compile-time branch)
            if (!a.rt.warned) {
                std::string why;
                resolve_skeleton(world, e, a, &why);
                warn_once(world, e, a, why);
            }
        } else {
            const bool changed = update_one(world, e, a, dt);
            if ((a.rt.ragdollPose || a.rt.ragdollPartial) && !world.get<Ragdoll>(e))
                a.rt.ragdollPose = a.rt.ragdollPartial = false;  // the component was removed
            // A MotionMatcher that posed the character last step writes over this one too: its pose is not built twice.
            const bool matched =
                std::exchange(a.rt.matched, false) && !a.palette.empty() && world.get<MotionMatcher>(e) != nullptr;
            if (!rate_allows_pose(a, changed)) return;
            // SpringBones start from the solved pose, and a Face turns its eye bones on top of it (update_face_eyes)
            // (a BoneAttachment reads the solved pose too)
            a.rt.needsSolvedPose = world.get<SpringBones>(e) != nullptr || world.get<Face>(e) != nullptr ||
                                   ((a.rt.boneTarget || a.rt.boneQueried) && world.get<IK3D>(e) != nullptr) ||
                                   a.rt.ragdollPose || a.rt.ragdollPartial;  // bones without a body keep this pose
            if (matched) return;
            posed.push_back(e);
            nodes += a.rt.skeleton->nodes.size();
        }
    });
    if (posed.empty()) return;
    anims.reserve(posed.size());
    for (Entity e : posed)
        if (Animator* a = world.get<Animator>(e); a && a->rt.skeleton) anims.push_back(a);
    if (nodes < kParallelPoseNodes || anims.size() < 2 || jobs::worker_count() == 0) {
        for (Animator* a : anims) build_palette(*a);
    } else {
        auto r = jobs::parallel_for("scene.animation_poses", anims.size(), kPoseGrain, [&](const jobs::Chunk& c) {
            for (std::size_t i = c.begin; i < c.end; ++i) build_palette(*anims[i]);
        });
        if (!r) FA_ERROR("animation", "building the poses of the animators failed: {}", r.error().message);
    }
    // The morph weights go into the components on this thread, in the order of the animators, after the world was iterated
    // (adding a MorphWeights moves storage that world.each walks).
    for (Entity e : posed)
        if (Animator* a = world.get<Animator>(e)) write_morph_weights(world, e, *a);
}

// ==================================================================================================== API ======

namespace {
Result<Animator*> animator_of(World& w, Entity e, const char* what) {
    Animator* a = w.get<Animator>(e);
    if (!a)
        return make_error(
            std::format("{}: entity '{}' has no Animator component", what, w.alive(e) ? w.id_of(e) : "?"),
            "Add one: entity.add(\"Animator\", {clip: \"Idle\"}) next to a MeshRenderer with a skinned glTF.");
    return a;
}
}  // namespace

const AnimClip* animator_clip(const Animator& a, std::string_view name) {
    if (!a.rt.skeleton) return nullptr;
    const int index = find_clip_index(a.rt, name);
    return index < 0 ? nullptr : &clip_ref(a.rt, index);
}

Result<void> animator_play(World& w, Entity e, std::string_view clip, float fade) {
    auto a = animator_of(w, e, "animator.play");
    if (!a) return a.error();
    if (clipanim::uses_clip_files(w, e, **a)) return clipanim::play(w, e, **a, clip, std::max(0.0f, fade));
    anim_graph_ensure(w, e, **a);
    Animator& an = **a;
    // A name that is no clip may be the path of a state.
    const Json& states = *anim_machine(an).states;
    if (states.is_object() && resolve_skeleton(w, e, an) && find_clip_index(an.rt, clip) < 0 &&
        anim_find_state(states, clip)) {
        if (!an.rt.started)
            an.state = std::string(clip);  // the first step starts there
        else if (!still_plays(an, clip) && jump_to_state(w, e, an, std::string(clip), std::max(0.0f, fade)))
            publish_blend(an);
        return {};
    }
    auto played = play_clip(w, e, an, clip, std::max(0.0f, fade));
    if (played) publish_blend(an);
    return played;
}

Result<void> animator_stop(World& w, Entity e) {
    auto an = animator_of(w, e, "animator.stop");
    if (!an) return an.error();
    Animator* a = *an;
    if (clipanim::uses_clip_files(w, e, *a)) return clipanim::stop(w, e, *a);
    a->clip.clear();
    a->rt.activeClip.clear();
    a->rt.sources.clear();
    reset_fade_rules(a->rt);
    a->rt.cutPending = true;
    a->time = a->rt.lastTime = 0.0f;
    a->playing = false;
    stop_layers(*a);
    publish_blend(*a);
    if (feature_on(player_features(), Feature::Mesh3D) && a->rt.skeleton) {
        build_palette(*a);
        write_morph_weights(w, e, *a);
    }
    return {};
}

Result<void> animator_set(World& w, Entity e, std::string_view name, const Json& value) {
    auto a = animator_of(w, e, "animator.set");
    if (!a) return a.error();
    Animator& an = **a;
    if (name == "state" && value.is_string()) {  // the path of a state: the machine goes there at its next step
        anim_graph_ensure(w, e, an);
        const Json& states = *anim_machine(an).states;
        const std::string& path = value.get_ref<const std::string&>();
        if (!anim_find_state(states, path))
            return make_error(std::format("the Animator has no state '{}'", path),
                              states.is_object() && !states.empty()
                                  ? did_you_mean(path, anim_state_paths(states))
                                  : "It has no states: declare them in `states` or a `graph` file.");
        an.state = path;
        return {};
    }
    if (!value.is_number() && !value.is_boolean())
        return make_error(std::format("animator.set('{}', {}): parameters are numbers or booleans", name,
                                      describe_json_value(value)));
    anim_graph_ensure(w, e, an);
    if (!an.values.is_object() || an.values.empty()) {
        const Json& params = *anim_machine(an).params;
        an.values = params.is_object() ? params : Json::object();
    }
    if (!an.values.contains(std::string(name))) {
        std::vector<std::string> declared;
        for (auto it = an.values.begin(); it != an.values.end(); ++it) declared.push_back(it.key());
        return make_error(std::format("the Animator has no parameter '{}'", name),
                          declared.empty()
                              ? "Declare it in the Animator's `params`, e.g. {\"" + std::string(name) + "\": 0}."
                              : did_you_mean(std::string(name), declared));
    }
    an.values[std::string(name)] = value;
    return {};
}

Result<void> animator_trigger(World& w, Entity e, std::string_view name) {
    auto a = animator_of(w, e, "animator.trigger");
    if (!a) return a.error();
    (*a)->rt.triggers.emplace_back(name);
    return {};
}

Result<Json> animator_clips(World& w, Entity e) {
    auto a = animator_of(w, e, "animator.clips");
    if (!a) return a.error();
    if (clipanim::uses_clip_files(w, e, **a)) return clipanim::clips(w, e, **a);
    std::string why;
    if (!resolve_skeleton(w, e, **a, &why)) return make_error("no clips: " + why);
    Json out = Json::array();
    for (const AnimClip& c : (*a)->rt.skeleton->clips)
        out.push_back(Json::object({{"name", c.name}, {"duration", c.duration}}));
    for (const AnimClip& c : extra_clips((*a)->rt)) {  // 3D clip files
        Json o = Json::object({{"name", c.name}, {"duration", c.duration}});
        if (c.loop >= 0) o["loop"] = c.loop == 1;
        if (auto f = (*a)->clips.find(c.name); f != (*a)->clips.end()) o["file"] = *f;
        out.push_back(o);
    }
    return out;
}

namespace {
Result<Animator*> clip_animator_of(World& w, Entity e, const char* what) {
    auto a = animator_of(w, e, what);
    if (!a) return a.error();
    if (!clipanim::uses_clip_files(w, e, **a))
        return make_error(std::format("{}: this Animator does not play 2D clips", what),
                          "2D clips are the *.anim.json files of `clips` and need an Animator with no glTF model: "
                          "entity.add(\"Animator\", {clips: {walk: \"anim/walk.anim.json\"}, clip: \"walk\"}).");
    return a;
}
}  // namespace

Result<void> animator_sample(World& w, Entity e, std::string_view clip, float time) {
    auto a = clip_animator_of(w, e, "animator.sample");
    if (!a) return a.error();
    return clipanim::sample(w, e, **a, clip, time);
}

namespace {

// The layer called `name` of a glTF Animator, its list up to date.
Result<AnimLayer*> find_layer(World& w, Entity e, Animator& a, std::string_view name) {
    anim_graph_ensure(w, e, a);
    std::vector<std::string> names;
    if (wants_layers(a)) {
        sync_layers(w, e, a);
        for (AnimLayer& l : a.rt.layers.get()->list) {
            if (l.def.name == name) return &l;
            names.push_back(l.def.name);
        }
    }
    std::string hint = "Declare `layers` on the Animator, or in its graph file.";
    if (!names.empty()) {
        std::string list;
        for (const std::string& n : names) list += (list.empty() ? "" : ", ") + n;
        hint = did_you_mean(std::string(name), names) + " Layers: " + list + ".";
    }
    return make_error(std::format("the Animator has no layer '{}'", name), hint);
}

}  // namespace

Result<Vec2> animator_aim(World& w, Entity e, Vec3 point, const AnimAim& aim, float dt) {
    auto found = animator_of(w, e, "animator.aim");
    if (!found) return found.error();
    Animator& an = **found;
    if (!std::isfinite(point.x) || !std::isfinite(point.y) || !std::isfinite(point.z))
        return make_error("animator.aim: the point is not finite", "Give a world position {x, y, z} of numbers.");
    std::string why;
    if (clipanim::uses_clip_files(w, e, an) || !resolve_skeleton(w, e, an, &why))
        return make_error("animator.aim: aiming is for the Animator of a skinned glTF model" +
                          (why.empty() ? std::string() : ": " + why));
    AnimatorRuntime& rt = an.rt;
    if (rt.aimSkeleton != rt.skeleton || rt.aimFrom != aim.from) {
        const Rig3D rig = make_rig3d(*rt.skeleton, 0);
        int node = rig.find(aim.from);
        if (node < 0) {
            std::string_view role = aim.from;
            if (role.starts_with("role:")) role.remove_prefix(5);
            std::string_view side;
            if (role.ends_with(".L") || role.ends_with(".R")) {
                side = role.ends_with(".L") ? "l" : "r";
                role.remove_suffix(2);
            }
            node = rig.find_role(role, 0, side);
        }
        if (node < 0)
            return make_error(std::format("animator.aim: the model has no bone or role '{}' to aim from", aim.from),
                              did_you_mean(aim.from, rig.bone_names()) +
                                  " Name a bone of the model with the option `from`.");
        rt.aimSkeleton = rt.skeleton;
        rt.aimFrom = aim.from;
        rt.aimOrigin = rig.rest_head(node);
    }
    anim_graph_ensure(w, e, an);
    const Json& declared = an.values.is_object() && !an.values.empty() ? an.values : *anim_machine(an).params;
    float now[2] = {0.0f, 0.0f};
    const std::string* names[2] = {&aim.yawParam, &aim.pitchParam};
    for (int i = 0; i < 2; ++i) {
        const auto value = declared.is_object() ? declared.find(*names[i]) : declared.end();
        if (!declared.is_object() || value == declared.end())
            return make_error(std::format("animator.aim: the Animator has no parameter '{}'", *names[i]),
                              "Give it the graph that anim3d.aim_offset wrote, or name its two parameters with the "
                              "option `params`.");
        if (value->is_number()) now[i] = static_cast<float>(std::clamp(value->get<double>(), -360.0, 360.0));
    }
    const Vec3 to = w.world_matrix(e).inverse().transform_point(point) - rt.aimOrigin;
    float want[2];
    aim_angles(to, want[0], want[1]);
    // Right behind (10 degrees to each side), the yaw jumps from 180 to -180: stay on the side it is already turned to.
    if (std::fabs(want[0]) > 170.0f && now[0] != 0.0f) want[0] = std::copysign(std::fabs(want[0]), now[0]);
    want[0] = std::clamp(want[0], aim.yawMin, aim.yawMax);
    want[1] = std::clamp(want[1], aim.pitchMin, aim.pitchMax);
    const float step = aim.speed * std::max(0.0f, dt);
    for (int i = 0; i < 2; ++i) {
        if (aim.speed > 0.0f) want[i] = now[i] + std::clamp(want[i] - now[i], -step, step);
        if (auto set = animator_set(w, e, *names[i], double(want[i])); !set) return set.error();
    }
    return Vec2{want[0], want[1]};
}

Result<void> animator_set_layer_weight(World& w, Entity e, std::string_view layer, float weight, float fadeSeconds) {
    auto an = animator_of(w, e, "animator.setLayerWeight");
    if (!an) return an.error();
    Animator& a = **an;
    if (clipanim::uses_clip_files(w, e, a)) {
        if (fadeSeconds > 0.0f)
            return make_error("animator.setLayerWeight: `fade` is for the layers of a glTF Animator",
                              "A 2D layer takes its weight at once: change it over some steps with a tween.");
        return clipanim::set_layer_weight(w, e, a, layer, weight);
    }
    auto found = find_layer(w, e, a, layer);
    if (!found) return found.error();
    weight = std::isfinite(weight) ? std::clamp(weight, 0.0f, 1.0f) : 0.0f;
    // An inline layer shows its weight in `layers`, like a 2D one (one that follows a parameter keeps following it
    // there, and saves keep what was set here). The list in play takes the same change, so it is not read again.
    AnimLayers& ls = *a.rt.layers.get();
    if ((*found)->def.weightParam.empty() && a.layers.is_array())
        for (std::size_t i = 0; i < a.layers.size(); ++i) {
            Json& cfg = a.layers[i];
            if (!cfg.is_object()) continue;
            const auto name = cfg.find("name");
            const bool this_one = name != cfg.end() && name->is_string() && !name->get_ref<const std::string&>().empty()
                                      ? name->get_ref<const std::string&>() == layer
                                      : std::format("layer{}", i) == layer;
            if (!this_one) continue;
            cfg["weight"] = double(weight);
            ls.from[i]["weight"] = double(weight);
            (*found)->def.weight = weight;
        }
    AnimLayer& l = **found;
    restore_layer(a, l);
    ls.redraw = true;  // a weight set at once is no change the step would see
    l.overrideWeight = weight;
    if (fadeSeconds > 0.0f && std::isfinite(fadeSeconds)) {
        l.rate = std::abs(weight - l.weight) / fadeSeconds;
    } else {
        l.rate = 0.0f;
        l.weight = weight;
    }
    save_layer(a, l);
    return {};
}

Result<void> animator_play_layer(World& w, Entity e, std::string_view layer, std::string_view clip, float fadeSeconds,
                                 const AnimLayerPlay& options) {
    auto an = animator_of(w, e, "animator.playLayer");
    if (!an) return an.error();
    Animator& a = **an;
    const float fade = std::isfinite(fadeSeconds) ? std::max(0.0f, fadeSeconds) : 0.0f;
    if (clipanim::uses_clip_files(w, e, a)) {
        if (options.once || options.fadeOut >= 0.0f)
            return make_error("animator.playLayer: `once` and `fadeOut` are for the layers of a glTF Animator",
                              "In 2D, listen to anim.finished and play the next clip.");
        return clipanim::play_layer(w, e, a, layer, clip, fade);
    }
    auto found = find_layer(w, e, a, layer);
    if (!found) return found.error();
    AnimLayer& l = **found;
    std::string why;
    if (!resolve_skeleton(w, e, a, &why))
        return make_error(std::format("cannot play '{}' on layer '{}': {}", clip, layer, why));
    prepare_layer(w, e, a, l);
    a.rt.layers.get()->redraw = true;  // what changes at once here is no change the step would see
    Animator& p = l.play;
    const float fadeOut = options.fadeOut >= 0.0f && std::isfinite(options.fadeOut) ? options.fadeOut : fade;
    if (!l.def.states.empty()) {
        if (clip.empty() || !anim_find_state(p.states, clip))
            return make_error(std::format("layer '{}' is driven by `states`", layer),
                              "Change its state with a transition, or give the layer a plain `clip`; playLayer takes "
                              "the path of one of its states: " +
                                  did_you_mean(std::string(clip), anim_state_paths(p.states)));
        if (!p.rt.started) {
            p.state = std::string(clip);
        } else if (!still_plays(p, clip)) {
            std::swap(a.values, p.values);
            jump_to_state(w, e, p, std::string(clip), fade);
            std::swap(a.values, p.values);
        }
        save_layer(a, l);
        return {};
    }
    if (clip.empty()) {
        l.once = false;
        if (p.rt.sources.empty() || !(fadeOut > 0.0f))
            empty_layer(l);
        else
            l.gainRate = -1.0f / fadeOut;
        p.rt.started = true;
        p.rt.machine.active = p.state;
        save_layer(a, l);
        return {};
    }
    const bool silent = p.rt.sources.empty() || !(l.gain > 0.0f) || l.emptied;
    if (find_clip_index(p.rt, clip) >= 0 && silent) p.rt.sources.clear();
    if (auto r = play_clip(w, e, p, clip, silent ? 0.0f : fade, options.once); !r) return r.error();
    p.rt.started = true;
    p.rt.machine.active = p.state;
    const int file = clip_ref(p.rt, current_clip(p.rt)).loop;
    p.loop = !options.once && (file >= 0 ? file == 1 : !l.def.hasLoop || l.def.loop);
    p.speed = 1.0f;
    p.rt.sources.back().loop = p.loop;
    l.once = options.once;
    l.fadeOut = fadeOut;
    l.emptied = false;
    if (silent) l.gain = fade > 0.0f ? 0.0f : 1.0f;
    l.gainRate = fade > 0.0f && l.gain < 1.0f ? 1.0f / fade : 0.0f;
    if (!(fade > 0.0f)) l.gain = 1.0f;
    save_layer(a, l);
    return {};
}

// ============================================================================================= describe and scrub ====

namespace {

// Four decimals: what is reported is the same on every machine.
double r4(double v) { return std::isfinite(v) ? std::round(v * 1.0e4) / 1.0e4 : 0.0; }

// The sources of a glTF player with what each one weighs in the pose: a source covers the ones under it by its share.
Json describe_sources(const Animator& a) {
    const AnimatorRuntime& rt = a.rt;
    Json out = Json::array();
    if (!rt.skeleton) return out;
    const std::size_t clips = rt.skeleton->clips.size() + extra_clips(rt).size();
    auto name_of = [&](int clip) {
        return clip >= 0 && std::size_t(clip) < clips ? clip_ref(rt, clip).name : std::string();
    };
    std::vector<float> weight(rt.sources.size());
    float left = 1.0f;
    for (std::size_t i = rt.sources.size(); i-- > 0;) {
        const float share = i == 0 ? 1.0f : std::clamp(source_share(rt.sources[i]), 0.0f, 1.0f);
        weight[i] = left * share;
        left *= 1.0f - share;
    }
    for (std::size_t i = 0; i < rt.sources.size(); ++i) {
        const AnimSource& s = rt.sources[i];
        const bool top = i + 1 == rt.sources.size();
        Json j = Json::object({{"clip", name_of(s.clip)},
                               {"time", r4(top && !s.blend.def ? a.time : s.time)},
                               {"weight", r4(weight[i])},
                               {"loop", top ? a.loop : s.loop}});
        if (s.fadeDuration > 0.0f)
            j["fade"] = Json::object({{"elapsed", r4(s.fadeElapsed)}, {"duration", r4(s.fadeDuration)}});
        if (s.frozen) j["frozen"] = true;
        if (s.blend.def) {
            Json voices = Json::array();
            for (const AnimBlendVoice& v : s.blend.voices)
                if (v.weight > 0.0f)
                    voices.push_back(
                        Json::object({{"clip", name_of(v.clip)}, {"weight", r4(v.weight)}, {"time", r4(v.time)}}));
            j["blend"] = Json::object({{"phase", r4(s.blend.phase)}, {"clips", std::move(voices)}});
        }
        out.push_back(std::move(j));
    }
    return out;
}

// The states `path` goes through, outermost first; a machine with `history` says what it remembers.
Json describe_open(const Json& states, const std::string& path, const AnimMachineRuntime& m) {
    Json out = Json::array();
    AnimPathLevel levels[kAnimMaxDepth];
    const int n = anim_path_levels(states, path, levels);
    std::size_t start = 0;
    for (int i = 0; i < n; ++i) {
        const std::string prefix = path.substr(0, levels[i].end);
        Json level = Json::object({{"path", prefix}, {"name", path.substr(start, levels[i].end - start)}});
        for (const auto& [machine, left] : m.history)
            if (machine == prefix) level["history"] = left;
        out.push_back(std::move(level));
        start = levels[i].end + 1;
    }
    return out;
}

Json describe_log(const Animator& a) {
    std::vector<const AnimTransitionRecord*> all;
    auto collect = [&](const AnimTransitionLog& log) {
        for (std::size_t i = 0; i < log.size(); ++i) all.push_back(&log[i]);
    };
    collect(a.rt.log);
    if (const AnimLayers* ls = a.rt.layers.get())
        for (const AnimLayer& l : ls->list) collect(l.play.rt.log);
    std::stable_sort(all.begin(), all.end(), [](const auto* x, const auto* y) { return x->step < y->step; });
    Json out = Json::array();
    for (std::size_t i = all.size() > kAnimTransitionLog ? all.size() - kAnimTransitionLog : 0; i < all.size(); ++i) {
        const AnimTransitionRecord& r = *all[i];
        Json j = Json::object({{"step", r.step}, {"from", r.from}, {"to", r.to}, {"reason", r.reason}});
        if (!r.layer.empty()) j["layer"] = r.layer;
        out.push_back(std::move(j));
    }
    return out;
}

void describe_gltf(const Animator& a, Json& out) {
    out["sources"] = describe_sources(a);
    Json layers = Json::array();
    if (const AnimLayers* ls = a.rt.layers.get())
        for (const AnimLayer& l : ls->list) {
            Json j = Json::object({{"name", l.def.name},
                                   {"mode", l.def.additive ? "additive" : "override"},
                                   {"weight", r4(l.weight)},
                                   {"share", r4(l.share())},
                                   {"playing", l.live && !l.emptied}});
            j["state"] = l.def.states.empty() ? std::string() : l.play.state;
            j["clip"] = l.play.clip;
            j["sources"] = describe_sources(l.play);
            layers.push_back(std::move(j));
        }
    out["layers"] = std::move(layers);
}

void describe_clips(const Animator& a, Json& out) {
    auto player = [](const ClipPlayer& p, double weight) {
        Json sources = Json::array();
        if (p.name.empty()) return sources;
        const bool fading = !p.from.empty() && p.fadeDuration > 0.0f;
        const double in = fading ? std::clamp(double(p.fadeElapsed / p.fadeDuration), 0.0, 1.0) : 1.0;
        if (fading)
            sources.push_back(
                Json::object({{"clip", p.from}, {"time", r4(p.fromTime)}, {"weight", r4(weight * (1.0 - in))}}));
        Json top = Json::object({{"clip", p.name}, {"time", r4(p.time)}, {"weight", r4(weight * in)}});
        if (fading) top["fade"] = Json::object({{"elapsed", r4(p.fadeElapsed)}, {"duration", r4(p.fadeDuration)}});
        sources.push_back(std::move(top));
        return sources;
    };
    const ClipRuntime* rt = a.rt.clip.get();
    out["sources"] = rt ? player(rt->main, 1.0) : Json::array();
    Json layers = Json::array();
    if (rt)
        for (const ClipLayer& l : rt->layers)
            layers.push_back(Json::object({{"name", l.name},
                                           {"mode", l.additive ? "additive" : "override"},
                                           {"weight", r4(l.weight)},
                                           {"share", r4(l.weight)},
                                           {"playing", l.started},
                                           {"state", l.state},
                                           {"clip", l.player.name},
                                           {"sources", player(l.player, l.weight)}}));
    out["layers"] = std::move(layers);
}

// Puts what is on top of `p` at `seconds`.
void seek_top(Animator& p, float seconds) {
    AnimatorRuntime& rt = p.rt;
    if (rt.sources.empty()) return;
    AnimSource& top = rt.sources.back();
    if (top.blend.def) {
        anim_blend_update(top.blend, p.values);
        anim_blend_seek(top.blend, seconds, p.loop);
        top.blend.fresh = false;
        show_dominant(top);
        p.time = top.time;
    } else {
        const float dur = clip_ref(rt, top.clip).duration;
        float at = 0.0f;
        if (dur > 0.0f)
            at = p.loop && (seconds < 0.0f || seconds > dur) ? seconds - std::floor(seconds / dur) * dur
                                                             : std::clamp(seconds, 0.0f, dur);
        top.time = p.time = at;
    }
    rt.prevTime = rt.lastTime = p.time;
}

// `live` as the next Play would have it: a copy with its graph as the file and the fields are now, the values that
// `request` gives and the start value of every other parameter.
Animator scrub_copy(World& w, Entity e, Animator& live, const AnimatorScrub& request) {
    // Before Play the entity itself takes the refresh: its runtime remembers what the file is wrong about, so a scrub on
    // every frame says it once.
    if (!live.rt.started) anim_graph_refresh(w, e, live);
    Animator a = live;
    if (live.rt.started) anim_graph_refresh(w, e, a);
    if (!a.values.is_object()) a.values = Json::object();
    for (auto it = request.values.begin(); it != request.values.end(); ++it) a.values[it.key()] = it.value();
    const Json& params = *anim_machine(a).params;
    if (params.is_object())
        for (auto it = params.begin(); it != params.end(); ++it)
            if (!a.values.contains(it.key())) a.values[it.key()] = it.value();
    return a;
}

// The state `path` of `p`, alone (no fade) at `seconds`. `p` is a copy that no world holds: nothing is entered, so no
// event fires.
void scrub_player(World& w, Entity e, Animator& p, const std::string& path, const std::optional<float>& seconds) {
    const float at = seconds ? *seconds : p.time;
    const Json& states = *anim_machine(p).states;
    if (!states.is_object() || states.empty()) {  // a plain clip
        seek_top(p, at);
        return;
    }
    const std::string name = anim_enter_path(w, e, p, p.rt.machine, states, path);
    const Json* state = anim_find_state(states, name);
    if (!state) return;
    AnimatorRuntime& rt = p.rt;
    rt.sources.clear();
    rt.activeClip.clear();
    rt.finished = false;
    p.state = rt.machine.active = name;
    p.playing = true;
    apply_state(w, e, p, name, anim_state_def(*state, true), Fade(0.0f), true);
    seek_top(p, at);
}

// What the pose leaves out as root motion is measured from the start of each clip.
void prepare_root(World& w, Entity e, Animator& p) {
    if (p.rootMotion == RootMotionMode::Off) return;
    resolve_root(w, e, p);
    if (p.rt.rootNode < 0) return;
    for (AnimSource& s : p.rt.sources) {
        ensure_root_start(p.rt, s.root, s.clip);
        for (AnimBlendVoice& v : s.blend.voices) ensure_root_start(p.rt, v.root, v.clip);
    }
}

// `a` is the copy: everything below changes it alone.
Result<Json> scrub_gltf(World& w, Entity e, Animator& a, const AnimatorScrub& request, const std::string& state) {
    const Json& states = *anim_machine(a).states;
    const bool machine = states.is_object() && !states.empty();
    if (!machine) {
        if (a.rt.sources.empty() && !a.clip.empty()) {
            auto played = play_clip(w, e, a, a.clip, Fade(0.0f));
            if (!played) return played.error();
        }
        if (a.rt.sources.size() > 1) a.rt.sources.erase(a.rt.sources.begin(), a.rt.sources.end() - 1);
    }
    scrub_player(w, e, a, state, request.time);
    prepare_root(w, e, a);
    if (wants_layers(a)) {
        sync_layers(w, e, a);
        if (AnimLayers* ls = a.rt.layers.get())
            for (AnimLayer& l : ls->list) {
                prepare_layer(w, e, a, l);
                const float declared =
                    l.def.weightParam.empty() ? l.def.weight : layer_weight_param(a.values, l.def.weightParam);
                l.weight = l.overrideWeight >= 0.0f ? l.overrideWeight : declared;
                if (!(l.weight > 0.0f) || l.emptied) continue;
                if (!l.live) l.gain = 1.0f;
                Animator& p = l.play;
                p.values = a.values;
                if (l.once)
                    seek_top(p, request.time ? *request.time : p.time);
                else
                    scrub_player(w, e, p, anim_start_state(p.states, p.state), request.time);
                prepare_root(w, e, p);
            }
    }
    build_palette(a);

    Json out = Json::object(
        {{"state", machine ? a.state : std::string()}, {"clip", a.clip}, {"time", r4(a.time)}, {"values", a.values}});
    describe_gltf(a, out);
    Json bones = Json::array();
    if (!request.bones.empty()) {
        const SkeletonAsset& sk = *a.rt.skeleton;
        const std::vector<Mat4> globals = pose_globals(sk, a.rt.pose);
        for (const std::string& name : request.bones) {
            const int node = sk.find_node(name);
            if (node < 0) {
                std::vector<std::string> names;
                for (const SkelNode& n : sk.nodes) names.push_back(n.name);
                return make_error(std::format("'{}' has no bone '{}'", sk.path, name), did_you_mean(name, names));
            }
            const Mat4& m = globals[std::size_t(node)];
            bones.push_back(Json::object(
                {{"bone", name}, {"position", Json::array({r4(m.at(3, 0)), r4(m.at(3, 1)), r4(m.at(3, 2))})}}));
        }
    }
    out["bones"] = std::move(bones);
    return out;
}

// The tracks of the 2D clip `name` of `a` at `seconds`: what the clip writes then.
Result<Json> sample_tracks(const Animator& a, const std::string& name, const std::optional<bool>& loop, float seconds,
                           float& time) {
    Json tracks = Json::array();
    time = 0.0f;
    if (name.empty()) return tracks;
    const auto file = a.clips.is_object() ? a.clips.find(name) : a.clips.end();
    if (file == a.clips.end() || !file->is_string()) {
        std::vector<std::string> names;
        for (auto it = a.clips.begin(); it != a.clips.end(); ++it) names.push_back(it.key());
        return make_error(std::format("`clips` has no clip '{}'", name), did_you_mean(name, names));
    }
    auto clip = load_anim_clip(file->get<std::string>());
    if (!clip) return clip.error();
    const float dur = (*clip)->duration;
    if (dur > 0.0f)
        time = loop.value_or((*clip)->loop) && (seconds < 0.0f || seconds > dur)
                   ? seconds - std::floor(seconds / dur) * dur
                   : std::clamp(seconds, 0.0f, dur);
    for (const ClipTrack& track : (*clip)->tracks) {
        std::array<float, 4> v{};
        const Json* raw = nullptr;
        sample_clip_track(track, time, v, &raw);
        Json value;
        if (raw) {
            value = *raw;
        } else if (track.channels <= 1) {
            value = r4(v[0]);
        } else {
            value = Json::array();
            for (int i = 0; i < std::min(track.channels, 4); ++i) value.push_back(r4(v[std::size_t(i)]));
        }
        tracks.push_back(Json::object(
            {{"path", track.path}, {"component", track.component}, {"field", track.spelled}, {"value", value}}));
    }
    return tracks;
}

Result<Json> scrub_clips(World& w, Entity e, Animator& a, const AnimatorScrub& request, const std::string& path) {
    const Json& states = *anim_machine(a).states;
    const std::string state = path.empty() ? path : anim_enter_path(w, e, a, a.rt.machine, states, path);
    std::string name = a.clip;
    std::optional<bool> loop = a.loop;
    if (!state.empty()) {
        if (const Json* s = anim_find_state(states, state)) {
            const AnimStateDef def = anim_state_def(*s, false);
            name = def.clip ? *def.clip : std::string();
            loop = def.hasLoop ? std::optional<bool>(def.loop) : std::nullopt;
        }
    }
    float time = 0.0f;
    auto tracks = sample_tracks(a, name, loop, request.time ? *request.time : a.time, time);
    if (!tracks) return tracks.error();
    return Json::object({{"state", state}, {"clip", name}, {"time", r4(time)}, {"tracks", std::move(*tracks)}});
}

}  // namespace

Result<Json> animator_describe(World& w, Entity e) {
    auto found = animator_of(w, e, "animator.state");
    if (!found) return found.error();
    Animator& a = **found;
    if (a.rt.started)
        anim_graph_ensure(w, e, a);
    else
        anim_graph_refresh(w, e, a);
    const bool flat = clipanim::uses_clip_files(w, e, a);
    const AnimMachine m = anim_machine(a);
    Json out = Json::object({{"entity", w.id_of(e)},
                             {"kind", flat ? "clips" : "skeletal"},
                             {"playing", a.playing},
                             {"state", a.state},
                             {"clip", a.clip},
                             {"time", r4(a.time)},
                             {"speed", r4(a.speed)}});
    if (!a.graph.empty()) out["graph"] = a.graph;
    out["open"] = describe_open(*m.states, a.state, a.rt.machine);
    out["cycles"] = r4(a.rt.machine.cycles);
    out["values"] = !a.values.empty() ? a.values : m.params->is_object() ? *m.params : Json::object();
    out["triggers"] = a.rt.triggers;
    if (flat) {
        describe_clips(a, out);
    } else {
        std::string why;
        if (!resolve_skeleton(w, e, a, &why)) out["problem"] = why;
        describe_gltf(a, out);
    }
    out["transitions"] = describe_log(a);
    return out;
}

Result<Json> animator_scrub(World& w, Entity e, const AnimatorScrub& request) {
    auto found = animator_of(w, e, "animator.scrub");
    if (!found) return found.error();
    const bool flat = clipanim::uses_clip_files(w, e, **found);
    std::string why;
    if (!flat && !resolve_skeleton(w, e, **found, &why)) return make_error("nothing to pose: " + why);
    Animator a = scrub_copy(w, e, **found, request);
    const Json& states = *anim_machine(a).states;
    const bool machine = states.is_object() && !states.empty();
    std::string state = request.state;
    if (!state.empty() && !(machine && anim_find_state(states, state)))
        return make_error(std::format("the Animator has no state '{}'", state),
                          machine ? did_you_mean(state, anim_state_paths(states))
                                  : "It has no states: leave `state` out to scrub its clip.");
    if (state.empty() && machine) state = anim_start_state(states, a.state);
    for (auto it = request.values.begin(); it != request.values.end(); ++it)
        if (!it->is_number() && !it->is_boolean())
            return make_error(std::format("parameter '{}' is {}: parameters are numbers or booleans", it.key(),
                                          describe_json_value(*it)));
    Result<Json> out = Json::object();
    if (flat)
        out = scrub_clips(w, e, a, request, state);
    else
        out = scrub_gltf(w, e, a, request, state);
    if (!out) return out.error();
    Json result = Json::object({{"entity", w.id_of(e)}, {"kind", flat ? "clips" : "skeletal"}});
    result.update(*out);
    return result;
}

}  // namespace fa
