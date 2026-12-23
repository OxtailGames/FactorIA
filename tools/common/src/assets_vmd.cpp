// A MikuMikuDance motion (.vmd) -> a factoria.anim3d/1 clip for an imported model, or the clip and prefab of a camera
// (docs/assets/ASSETS_CHARACTERS.md, "MMD"). A model's motion is evaluated frame by frame at 30 a second the way the
// program does it (mmd_motion.h) and the frames that a straight line between their neighbours gives are dropped. The
// same bytes come out on every platform: fa::det and no contraction of floats.
#include <algorithm>
#include <array>
#include <cmath>
#include <format>
#include <map>

#include "assets_internal.h"
#include "fa/core/det_math.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "mmd_import.h"  // kDefaultScale
#include "mmd_motion.h"
#include "mmd_vmd.h"
#include "sjis.h"
#include "vrm_import.h"  // rounded

namespace fa::mmd {

namespace {

using assets_detail::ImportOutput;
using assets_detail::ImportRequest;
using vrm_detail::rounded;

// How far the clip may be from the evaluated motion.
constexpr double kRotationTolerance = 0.05;       // degrees
constexpr double kTranslationTolerance = 0.0005;  // engine units
constexpr double kWeightTolerance = 0.002;
constexpr double kFovTolerance = 0.05;  // degrees
// A kept key at least this often (10 seconds): bounds the work of dropping the others.
constexpr std::size_t kMaxSpan = 300;
// Frames times the steps one frame costs. A dance of several minutes on a model with 500 bones is a tenth of it.
constexpr std::uint64_t kMaxMotionWork = 2'000'000'000ull;
constexpr std::size_t kMaxNamed = 20;
constexpr double kRadiansPerDegree = 0.017453292519943295;

// ---- reading a track at a frame ----------------------------------------------------------------------------------

// The value at `t` (0..1) of the Bezier easing from (0,0) to (1,1) with the control points (x1,y1) and (x2,y2), 0..127.
float ease(float t, std::uint8_t x1, std::uint8_t y1, std::uint8_t x2, std::uint8_t y2) {
    if (x1 == y1 && x2 == y2) return t;
    const auto curve = [](float s, float a, float b) {
        const float r = 1.0f - s;
        return 3.0f * r * r * s * a + 3.0f * r * s * s * b + s * s * s;
    };
    float low = 0.0f, high = 1.0f;
    for (int i = 0; i < 24; ++i) {
        const float middle = (low + high) * 0.5f;
        (curve(middle, float(x1) / 127.0f, float(x2) / 127.0f) < t ? low : high) = middle;
    }
    return curve((low + high) * 0.5f, float(y1) / 127.0f, float(y2) / 127.0f);
}

float mix(float a, float b, float t) { return a + (b - a) * t; }

// Moves `at` to the last key at or before `frame` (the first one when none is). Frames are asked for in order.
template <class Key>
void advance(const std::vector<Key>& keys, std::size_t& at, std::uint32_t frame) {
    while (at + 1 < keys.size() && keys[at + 1].frame <= frame) ++at;
}

BonePose bone_at(const std::vector<VmdBoneKey>& keys, std::size_t& at, std::uint32_t frame) {
    advance(keys, at, frame);
    const VmdBoneKey& a = keys[at];
    if (frame <= a.frame || at + 1 >= keys.size()) return {a.translation, a.rotation};
    const VmdBoneKey& b = keys[at + 1];
    const float t = float(frame - a.frame) / float(b.frame - a.frame);
    const auto w = [&](std::size_t axis) {
        return ease(t, b.curve[axis][0], b.curve[axis][1], b.curve[axis][2], b.curve[axis][3]);
    };
    return {{mix(a.translation.x, b.translation.x, w(0)), mix(a.translation.y, b.translation.y, w(1)),
             mix(a.translation.z, b.translation.z, w(2))},
            normalize(slerp(a.rotation, b.rotation, w(3)))};
}

float weight_at(const std::vector<VmdMorphKey>& keys, std::size_t& at, std::uint32_t frame) {
    advance(keys, at, frame);
    const VmdMorphKey& a = keys[at];
    if (frame <= a.frame || at + 1 >= keys.size()) return a.weight;
    const VmdMorphKey& b = keys[at + 1];
    return mix(a.weight, b.weight, float(frame - a.frame) / float(b.frame - a.frame));
}

// ---- names --------------------------------------------------------------------------------------------------------

// The model's bones or morphs by their names; a name a .vmd cut matches the first longer one that starts with it.
class Names {
public:
    void add(const std::string& name, int index) { sorted_.push_back({name, index}); }
    void sort() { std::sort(sorted_.begin(), sorted_.end()); }
    int find(const VmdName& name) const {
        auto it = std::lower_bound(sorted_.begin(), sorted_.end(), std::pair<std::string, int>{name.text, -1});
        if (it != sorted_.end() && it->first == name.text) return it->second;
        if (!name.cut || name.text.empty()) return -1;
        int found = -1;
        for (; it != sorted_.end() && it->first.starts_with(name.text); ++it)
            if (cp932_length(it->first) > cp932_length(name.text) && (found < 0 || it->second < found))
                found = it->second;
        return found;
    }

private:
    std::vector<std::pair<std::string, int>> sorted_;
};

// ---- dropping keys -------------------------------------------------------------------------------------------------

// The frames of [first, last] to keep, appended to `out`: `error(a, b, i)` is how far frame i is from the line between
// frames a and b. Splits at the worst frame until every one is within `tolerance`.
template <class Error>
void keep_between(std::size_t first, std::size_t last, const Error& error, double tolerance,
                  std::vector<std::size_t>& out) {
    out.push_back(first);
    for (std::size_t start = first; start < last;) {
        const std::size_t end = std::min(last, start + kMaxSpan);
        std::vector<std::pair<std::size_t, std::size_t>> open{{start, end}};
        while (!open.empty()) {
            const auto [a, b] = open.back();
            open.pop_back();
            std::size_t worst = a;
            double most = tolerance;
            for (std::size_t i = a + 1; i < b; ++i)
                if (const double e = error(a, b, i); e > most) {
                    most = e;
                    worst = i;
                }
            if (worst == a) {
                out.push_back(b);
            } else {
                open.push_back({worst, b});
                open.push_back({a, worst});
            }
        }
        start = end;
    }
}

// The same over a whole track: one key when it never leaves its first value.
template <class Error, class Still>
std::vector<std::size_t> keep_keys(std::size_t frames, const Error& error, const Still& still, double tolerance) {
    std::size_t i = 1;
    while (i < frames && still(i) <= tolerance) ++i;
    std::vector<std::size_t> out;
    if (i >= frames) return {0};
    keep_between(0, frames - 1, error, tolerance, out);
    return out;
}

double frame_time(std::size_t frame) { return rounded(double(frame) / kVmdFps, 6); }

double at_of(std::size_t a, std::size_t b, std::size_t i) { return double(i - a) / double(b - a); }

double gap(Vec3 a, Vec3 b) {
    const double x = double(a.x) - double(b.x), y = double(a.y) - double(b.y), z = double(a.z) - double(b.z);
    return std::sqrt(x * x + y * y + z * z);
}

// The straight line between two vectors, sampled.
double line_error(const std::vector<Vec3>& v, std::size_t a, std::size_t b, std::size_t i) {
    const float t = float(at_of(a, b, i));
    return gap({mix(v[a].x, v[b].x, t), mix(v[a].y, v[b].y, t), mix(v[a].z, v[b].z, t)}, v[i]);
}

// Half the angle in radians between two rotations, near enough for small ones and exact at 0.
double chord(Quat a, Quat b) {
    const double sign = dot(a, b) < 0.0f ? -1.0 : 1.0;
    const double x = a.x - sign * b.x, y = a.y - sign * b.y, z = a.z - sign * b.z, w = a.w - sign * b.w;
    return std::sqrt(x * x + y * y + z * z + w * w);
}

Json vector_json(Vec3 v) { return Json::array({rounded(v.x, 6), rounded(v.y, 6), rounded(v.z, 6)}); }

Json key_json(std::size_t frame, Json value) {
    return Json::object({{"t", frame_time(frame)}, {"value", std::move(value)}});
}

// The keys of a vector track, or null when it never leaves `rest`.
Json vector_keys(const std::vector<Vec3>& v, Vec3 rest, double tolerance) {
    bool moves = false;
    for (const Vec3& s : v) moves = moves || gap(s, rest) > tolerance;
    if (!moves) return Json();
    Json keys = Json::array();
    for (const std::size_t f : keep_keys(
             v.size(), [&](std::size_t a, std::size_t b, std::size_t i) { return line_error(v, a, b, i); },
             [&](std::size_t i) { return gap(v[0], v[i]); }, tolerance))
        keys.push_back(key_json(f, vector_json(v[f])));
    return keys;
}

Json rotation_keys(std::vector<Quat>& q) {
    const double tolerance = kRotationTolerance * kRadiansPerDegree * 0.5;
    bool moves = false;
    for (std::size_t i = 0; i < q.size(); ++i) {
        // A quaternion and its negative turn the same: each sample stays on the side of the one before.
        if (i && dot(q[i - 1], q[i]) < 0.0f) q[i] = {-q[i].x, -q[i].y, -q[i].z, -q[i].w};
        moves = moves || chord(q[i], Quat{}) > tolerance;
    }
    if (!moves) return Json();
    Json keys = Json::array();
    for (const std::size_t f : keep_keys(
             q.size(),
             [&](std::size_t a, std::size_t b, std::size_t i) {
                 return chord(slerp(q[a], q[b], float(at_of(a, b, i))), q[i]);
             },
             [&](std::size_t i) { return chord(q[0], q[i]); }, tolerance))
        keys.push_back(
            key_json(f, Json::array({rounded(q[f].x, 6), rounded(q[f].y, 6), rounded(q[f].z, 6), rounded(q[f].w, 6)})));
    return keys;
}

// The keys of a number track, or null when it stays at 0.
Json number_keys(const std::vector<float>& v) {
    bool moves = false;
    for (const float s : v) moves = moves || std::abs(s) > kWeightTolerance;
    if (!moves) return Json();
    Json keys = Json::array();
    for (const std::size_t f : keep_keys(
             v.size(),
             [&](std::size_t a, std::size_t b, std::size_t i) {
                 return double(std::abs(mix(v[a], v[b], float(at_of(a, b, i))) - v[i]));
             },
             [&](std::size_t i) { return double(std::abs(v[i] - v[0])); }, kWeightTolerance))
        keys.push_back(key_json(f, rounded(v[f], 6)));
    return keys;
}

// The file's name without ".anim.json" (which `dest` ends in, in any case): "shot.v2" stays apart from "shot.v3".
std::string clip_name(const std::string& dest) {
    std::string name = dest.substr(dest.find_last_of('/') + 1);
    constexpr std::size_t kSuffix = std::string_view(".anim.json").size();
    if (name.size() > kSuffix) name.resize(name.size() - kSuffix);
    return name;
}

void add_clip(ImportOutput& out, const ImportRequest& request, const Json& clip) {
    const std::string text = clip.dump() + "\n";
    out.files.push_back({request.dest, std::vector<std::uint8_t>(text.begin(), text.end())});
    out.provenance =
        Json::object({{"license", "undetermined: a motion file states no licence; see the author's notes"}});
}

// What the file holds that no clip here has, as warnings.
void unused_warnings(const Motion& m, std::vector<std::string>& warnings) {
    if (m.lightKeys || m.shadowKeys)
        warnings.push_back(
            std::format("{} light keys and {} self shadow keys were not imported.", m.lightKeys, m.shadowKeys));
    if (m.lateKeys)
        warnings.push_back(
            std::format("{} keys after frame {} (20 minutes) were left out.", m.lateKeys, kMaxMotionFrames));
    if (m.badNumbers) warnings.push_back(std::format("{} numbers were no numbers and read as 0.", m.badNumbers));
    if (m.replacedText) warnings.push_back(std::format("{} bytes of names were no text.", m.replacedText));
    warnings.push_back(
        "The motion's licence is undetermined: the format states none. Read the author's notes before you publish it "
        "and record it in assets.json.");
}

// ---- the camera ----------------------------------------------------------------------------------------------------

ImportOutput camera_clip(const Motion& m, const ImportRequest& request) {
    const float scale = float(request.scaleGiven ? request.scale : kDefaultScale);
    const std::size_t frames = std::size_t(m.camera.back().frame) + 1;
    std::vector<Vec3> positions(frames), rotations(frames);
    std::vector<float> fovs(frames);
    std::vector<std::size_t> cuts;
    for (std::size_t i = 0; i + 1 < m.camera.size(); ++i)
        if (m.camera[i + 1].frame == m.camera[i].frame + 1) cuts.push_back(m.camera[i].frame);
    std::size_t at = 0, orthographic = 0;
    for (const VmdCameraKey& k : m.camera) orthographic += k.perspective ? 0u : 1u;
    for (std::size_t f = 0; f < frames; ++f) {
        advance(m.camera, at, std::uint32_t(f));
        const VmdCameraKey& a = m.camera[at];
        VmdCameraKey now = a;
        if (f > a.frame && at + 1 < m.camera.size()) {
            const VmdCameraKey& b = m.camera[at + 1];
            const float t = float(f - a.frame) / float(b.frame - a.frame);
            const auto w = [&](std::size_t c) {
                return ease(t, b.curve[c][0], b.curve[c][2], b.curve[c][1], b.curve[c][3]);
            };
            now.center = {mix(a.center.x, b.center.x, w(0)), mix(a.center.y, b.center.y, w(1)),
                          mix(a.center.z, b.center.z, w(2))};
            const float r = w(3);
            now.rotation = {mix(a.rotation.x, b.rotation.x, r), mix(a.rotation.y, b.rotation.y, r),
                            mix(a.rotation.z, b.rotation.z, r)};
            now.distance = mix(a.distance, b.distance, w(4));
            now.fov = mix(a.fov, b.fov, w(5));
        }
        // The file holds the camera's angles turning the other way round from its bones'. Mirroring Z alone would negate
        // the turns about X and Y and keep those about Z; negated once more, X and Y keep their sign and Z changes it.
        // The program's distance is along -Z, negative in front of the subject.
        rotations[f] = {degrees(now.rotation.x), degrees(now.rotation.y), -degrees(now.rotation.z)};
        const Vec3 center{now.center.x * scale, now.center.y * scale, -now.center.z * scale};
        positions[f] = center + Quat::from_euler_deg(rotations[f]).rotate({0.0f, 0.0f, -now.distance * scale});
        fovs[f] = now.fov;
    }

    // Each run between two cuts is thinned on its own; the key before a cut holds its value.
    const auto track = [&](const char* component, const char* field, const auto& value, const auto& error,
                           double tolerance) {
        std::vector<std::size_t> kept;
        std::size_t first = 0;
        for (std::size_t c = 0; c <= cuts.size(); ++c) {
            const std::size_t last = c < cuts.size() ? cuts[c] : frames - 1;
            if (first <= last) keep_between(first, last, error, tolerance, kept);
            first = last + 1;
        }
        Json keys = Json::array();
        std::size_t cut = 0;
        for (const std::size_t f : kept) {
            Json key = key_json(f, value(f));
            while (cut < cuts.size() && cuts[cut] < f) ++cut;
            if (cut < cuts.size() && cuts[cut] == f) key["interp"] = "step";
            keys.push_back(std::move(key));
        }
        return Json::object({{"path", ""}, {"component", component}, {"field", field}, {"keys", std::move(keys)}});
    };
    Json tracks = Json::array();
    tracks.push_back(track(
        "Transform", "position", [&](std::size_t f) { return vector_json(positions[f]); },
        [&](std::size_t a, std::size_t b, std::size_t i) { return line_error(positions, a, b, i); },
        kTranslationTolerance));
    tracks.push_back(track(
        "Transform", "rotation", [&](std::size_t f) { return vector_json(rotations[f]); },
        [&](std::size_t a, std::size_t b, std::size_t i) { return line_error(rotations, a, b, i); },
        kRotationTolerance));
    tracks.push_back(track(
        "Camera", "fov", [&](std::size_t f) { return Json(rounded(fovs[f], 6)); },
        [&](std::size_t a, std::size_t b, std::size_t i) {
            return double(std::abs(mix(fovs[a], fovs[b], float(at_of(a, b, i))) - fovs[i]));
        },
        kFovTolerance));

    ImportOutput out;
    const double duration = frame_time(frames - 1);
    add_clip(
        out, request,
        Json::object(
            {{"format", "factoria.anim/1"}, {"duration", duration}, {"loop", false}, {"tracks", std::move(tracks)}}));
    const std::string name = clip_name(request.dest);
    const std::string prefabPath = request.dest.substr(0, request.dest.find_last_of('/') + 1) + name + ".prefab.json";
    const Json components = Json::object(
        {{"Transform",
          Json::object({{"position", vector_json(positions[0])}, {"rotation", vector_json(rotations[0])}})},
         {"Camera", Json::object({{"primary", false}, {"fov", rounded(fovs[0], 6)}})},
         {"Animator",
          Json::object({{"clips", Json::object({{name, request.dest}})}, {"clip", name}, {"loop", false}})}});
    const std::string text = Json::object({{"format", "factoria.prefab/1"},
                                           {"entity", Json::object({{"name", name}, {"components", components}})}})
                                 .dump(2) +
                             "\n";
    out.files.push_back({prefabPath, std::vector<std::uint8_t>(text.begin(), text.end())});

    out.details = Json::object({{"format", "vmd"},
                                {"motion", "camera"},
                                {"scale", rounded(scale, 8)},
                                {"frames", frames},
                                {"duration", duration},
                                {"cameraKeys", m.camera.size()},
                                {"cuts", cuts.size()},
                                {"lightKeys", m.lightKeys},
                                {"shadowKeys", m.shadowKeys},
                                {"license", "undetermined"},
                                {"prefab", prefabPath}});
    if (orthographic)
        out.warnings.push_back(
            std::format("{} camera keys turn perspective off; the camera stays a perspective one.", orthographic));
    unused_warnings(m, out.warnings);
    out.nextSteps = {
        "The camera: instantiate \"" + prefabPath +
            "\" and set its Camera.primary to true (and the scene's own camera to false).",
        std::format("It was scaled by {}: import it with the `scale` of the model it films.", rounded(scale, 8))};
    return out;
}

// ---- a model's motion ----------------------------------------------------------------------------------------------

Result<ImportOutput> model_clip(const Motion& m, const Rig& rig, const ImportRequest& request) {
    const std::string file = fs::path_to_utf8(request.source.filename());
    const std::size_t bones = rig.bones.size();

    // Which track of the file drives each bone and morph.
    Names boneNames;
    for (std::size_t i = 0; i < bones; ++i) boneNames.add(rig.bones[i].name, int(i));
    boneNames.sort();
    std::vector<const std::vector<VmdBoneKey>*> boneKeys(bones, nullptr);
    std::vector<std::string> missingBones, missingMorphs;
    std::size_t matchedBones = 0, lastFrame = 0;
    for (const auto& [name, keys] : m.bones) {
        const int b = boneNames.find(name);
        if (b < 0 || boneKeys[std::size_t(b)]) {
            missingBones.push_back(name.text);
            continue;
        }
        boneKeys[std::size_t(b)] = &keys;
        ++matchedBones;
        lastFrame = std::max(lastFrame, std::size_t(keys.back().frame));
    }
    Names targetNames, boneMorphNames;
    for (std::size_t i = 0; i < rig.morphs.size(); ++i) targetNames.add(rig.morphs[i].original, int(i));
    for (std::size_t i = 0; i < rig.boneMorphs.size(); ++i) boneMorphNames.add(rig.boneMorphs[i].original, int(i));
    targetNames.sort();
    boneMorphNames.sort();
    std::vector<const std::vector<VmdMorphKey>*> targetKeys(rig.morphs.size(), nullptr);
    std::vector<const std::vector<VmdMorphKey>*> boneMorphKeys(rig.boneMorphs.size(), nullptr);
    std::size_t matchedMorphs = 0;
    for (const auto& [name, keys] : m.morphs) {
        const int t = targetNames.find(name), b = boneMorphNames.find(name);
        const bool target = t >= 0 && !targetKeys[std::size_t(t)];
        const bool moved = b >= 0 && !boneMorphKeys[std::size_t(b)];
        if (target) targetKeys[std::size_t(t)] = &keys;
        if (moved) boneMorphKeys[std::size_t(b)] = &keys;
        if (!target && !moved) {
            missingMorphs.push_back(name.text);
            continue;
        }
        ++matchedMorphs;
        lastFrame = std::max(lastFrame, std::size_t(keys.back().frame));
    }
    if (matchedBones + matchedMorphs == 0)
        return make_error(std::format("{}: none of its {} bones and {} morphs is in '{}'.", file, m.bones.size(),
                                      m.morphs.size(), request.model),
                          "Name the model the motion was made for in `model` (the file says it was made on \"" +
                              m.modelName + "\").");

    // IK switches, by frame.
    std::vector<std::pair<std::uint32_t, std::vector<std::pair<int, bool>>>> switches;
    for (const auto& [frame, list] : m.ik) {
        std::vector<std::pair<int, bool>> here;
        for (const auto& [name, on] : list)
            if (const int b = boneNames.find(name); b >= 0 && rig.bones[std::size_t(b)].ikTarget >= 0)
                here.push_back({b, on});
        if (here.empty()) continue;
        lastFrame = std::max(lastFrame, std::size_t(frame));
        switches.push_back({frame, std::move(here)});
    }

    Solver solver(rig);
    const std::size_t frames = lastFrame + 1;
    std::uint64_t offsets = 0;
    for (std::size_t i = 0; i < rig.boneMorphs.size(); ++i)
        if (boneMorphKeys[i]) offsets += rig.boneMorphs[i].bones.size();
    if (solver.frame_cost() + offsets > kMaxMotionWork / frames)
        return make_error(std::format("{}: {} frames on a model with {} bones and its IK chains is too much to bake.",
                                      file, frames, bones),
                          "Cut the motion into shorter ones.");

    // The bones that can move at all: only their frames are kept.
    std::vector<char> moving(bones, 0);
    for (std::size_t i = 0; i < bones; ++i)
        if (boneKeys[i]) moving[i] = 1;
    for (std::size_t i = 0; i < rig.boneMorphs.size(); ++i)
        if (boneMorphKeys[i])
            for (const BoneOffset& o : rig.boneMorphs[i].bones) moving[std::size_t(o.bone)] = 1;
    // What takes from a moving bone moves too, along the whole chain of those that take. An IK chain is solved only when
    // the motion moves its bone, its target, a link or a bone above one of them (a motion of the face alone leaves the
    // legs without tracks); its links move then, which may bring in another chain.
    std::vector<std::vector<std::size_t>> takers(bones), children(bones), chainsOf(bones);
    for (std::size_t i = 0; i < bones; ++i) {
        const Bone& b = rig.bones[i];
        if (b.appendSource >= 0) takers[std::size_t(b.appendSource)].push_back(i);
        if (b.parent >= 0) children[std::size_t(b.parent)].push_back(i);
        if (b.ikTarget < 0) continue;
        chainsOf[i].push_back(i);
        chainsOf[std::size_t(b.ikTarget)].push_back(i);
        for (const IkLink& l : b.links) chainsOf[std::size_t(l.bone)].push_back(i);
    }
    std::vector<char> driven(bones, 0), carried(bones, 0);
    std::vector<std::size_t> pending, reached;
    for (std::size_t i = 0; i < bones; ++i)
        if (moving[i]) pending.push_back(i);
    const auto move = [&](std::size_t b) {
        if (moving[b]) return;
        moving[b] = 1;
        pending.push_back(b);
    };
    while (!pending.empty()) {
        const std::size_t from = pending.back();
        pending.pop_back();
        for (const std::size_t t : takers[from]) move(t);
        if (!carried[from]) {
            carried[from] = 1;
            reached.push_back(from);
        }
        while (!reached.empty()) {
            const std::size_t at = reached.back();
            reached.pop_back();
            for (const std::size_t c : chainsOf[at]) {
                if (driven[c]) continue;
                driven[c] = 1;
                for (const IkLink& l : rig.bones[c].links) move(std::size_t(l.bone));
            }
            for (const std::size_t c : children[at])
                if (!carried[c]) {
                    carried[c] = 1;
                    reached.push_back(c);
                }
        }
    }
    std::vector<std::size_t> kept;
    for (std::size_t i = 0; i < bones; ++i)
        if (moving[i]) kept.push_back(i);
    std::size_t weights = 0;
    for (const auto* keys : targetKeys) weights += keys ? 1u : 0u;
    const std::uint64_t bytes =
        std::uint64_t(frames) * (std::uint64_t(kept.size()) * sizeof(BonePose) + weights * sizeof(float));
    if (auto ok = check_import_limit(request.limits, ImportLimit::DecompressedBytes, bytes, file,
                                     "the baked frames (frames x bones)");
        !ok.ok())
        return ok.error();

    std::vector<std::vector<Vec3>> translations(kept.size(), std::vector<Vec3>(frames));
    std::vector<std::vector<Quat>> rotations(kept.size(), std::vector<Quat>(frames));
    std::vector<std::size_t> boneAt(bones, 0), targetAt(rig.morphs.size(), 0), morphAt(rig.boneMorphs.size(), 0);
    std::vector<std::vector<float>> targetWeights(rig.morphs.size());
    for (std::size_t i = 0; i < rig.morphs.size(); ++i)
        if (targetKeys[i]) targetWeights[i].resize(frames);
    std::vector<BonePose> animated(bones), result;
    std::vector<char> ikOn(bones, 1), solve(bones, 0);
    std::size_t next = 0;
    const float scale = float(rig.scale);
    for (std::size_t f = 0; f < frames; ++f) {
        const std::uint32_t frame = std::uint32_t(f);
        while (next < switches.size() && switches[next].first <= frame) {
            for (const auto& [bone, on] : switches[next].second) ikOn[std::size_t(bone)] = on ? 1 : 0;
            ++next;
        }
        for (std::size_t i = 0; i < bones; ++i)
            animated[i] = boneKeys[i] ? bone_at(*boneKeys[i], boneAt[i], frame) : BonePose{};
        for (std::size_t i = 0; i < rig.boneMorphs.size(); ++i) {
            if (!boneMorphKeys[i]) continue;
            const float w = weight_at(*boneMorphKeys[i], morphAt[i], frame);
            if (w == 0.0f) continue;
            for (const BoneOffset& o : rig.boneMorphs[i].bones) {
                BonePose& p = animated[std::size_t(o.bone)];
                p.translation += o.translation * w;
                p.rotation = normalize(p.rotation * share(o.rotation, w));
            }
        }
        for (std::size_t i = 0; i < rig.morphs.size(); ++i)
            if (targetKeys[i]) targetWeights[i][f] = weight_at(*targetKeys[i], targetAt[i], frame);
        for (std::size_t i = 0; i < bones; ++i) solve[i] = ikOn[i] && driven[i];
        solver.evaluate(animated, solve, result);
        for (std::size_t k = 0; k < kept.size(); ++k) {
            const BonePose& p = result[kept[k]];
            translations[k][f] = {p.translation.x * scale, p.translation.y * scale, -p.translation.z * scale};
            rotations[k][f] = {-p.rotation.x, -p.rotation.y, p.rotation.z, p.rotation.w};
        }
    }

    Json tracks = Json::array();
    std::size_t keyCount = 0, moved = 0;
    const auto add = [&](const std::string& bone, const char* channel, Json keys) {
        if (keys.is_null()) return false;
        keyCount += keys.size();
        tracks.push_back(Json::object({{"bone", bone}, {"channel", channel}, {"keys", std::move(keys)}}));
        return true;
    };
    for (std::size_t k = 0; k < kept.size(); ++k) {
        const std::string& node = rig.nodes[kept[k]];
        const bool turned = add(node, "rotation", rotation_keys(rotations[k]));
        const bool shifted = add(node, "translation", vector_keys(translations[k], Vec3{}, kTranslationTolerance));
        moved += turned || shifted ? 1u : 0u;
    }
    std::size_t faces = 0;
    for (std::size_t i = 0; i < rig.morphs.size(); ++i) {
        if (!targetKeys[i]) continue;
        Json keys = number_keys(targetWeights[i]);
        if (keys.is_null()) continue;
        keyCount += keys.size();
        ++faces;
        tracks.push_back(Json::object({{"bone", rig.meshNode},
                                       {"channel", "weights"},
                                       {"target", rig.morphs[i].name},
                                       {"keys", std::move(keys)}}));
    }

    ImportOutput out;
    const double duration = frame_time(frames - 1);
    add_clip(out, request,
             Json::object({{"format", "factoria.anim3d/1"},
                           {"rig", request.model},
                           {"duration", duration},
                           {"loop", false},
                           {"rotation", "quat"},
                           {"tracks", std::move(tracks)}}));
    const auto named = [](const std::vector<std::string>& all) {
        Json list = Json::array();
        for (std::size_t i = 0; i < all.size() && i < kMaxNamed; ++i) list.push_back(clean_name(all[i]));
        return list;
    };
    out.details = Json::object({{"format", "vmd"},
                                {"motion", "model"},
                                {"madeOn", m.modelName},
                                {"model", request.model},
                                {"frames", frames},
                                {"duration", duration},
                                {"movedBones", moved},
                                {"morphTracks", faces},
                                {"keys", keyCount},
                                {"tolerance", Json::object({{"rotationDegrees", kRotationTolerance},
                                                            {"translation", kTranslationTolerance},
                                                            {"weight", kWeightTolerance}})},
                                {"missingBones", named(missingBones)},
                                {"missingMorphs", named(missingMorphs)},
                                {"ikSwitches", switches.size()},
                                {"cameraKeys", m.camera.size()},
                                {"lightKeys", m.lightKeys},
                                {"shadowKeys", m.shadowKeys},
                                {"license", "undetermined"}});
    if (!missingBones.empty() || !missingMorphs.empty())
        out.warnings.push_back(
            std::format("{} bones and {} morphs of the motion are not in the model (the file says it "
                        "was made on \"{}\"): their keys were left out.",
                        missingBones.size(), missingMorphs.size(), m.modelName));
    if (!m.camera.empty())
        out.warnings.push_back(std::format("{} camera keys were left out: a file with a model's motion gives that "
                                           "motion only.",
                                           m.camera.size()));
    bool physics = false;
    for (const Bone& b : rig.bones) physics = physics || b.afterPhysics;
    if (physics)
        out.warnings.push_back("Bones the program deforms after its physics were evaluated without a simulation: the "
                               "clip holds none.");
    unused_warnings(m, out.warnings);
    const std::string name = clip_name(request.dest);
    out.nextSteps = {std::format("Play it on the model: set its Animator.clips to {{\"{}\": \"{}\"}} and Animator.clip "
                                 "to \"{}\".",
                                 name, request.dest, name)};
    return out;
}

}  // namespace

}  // namespace fa::mmd

namespace fa::assets_detail {

Result<ImportOutput> import_vmd_bytes(const std::vector<std::uint8_t>& bytes, const ImportRequest& request,
                                      const std::function<Result<Json>()>& model) {
    const std::string file = fs::path_to_utf8(request.source.filename());
    if (auto ok = mmd::check_scale(request.scale); !ok.ok()) return ok.error();
    auto motion = mmd::read_vmd(bytes, file, request.limits);
    if (!motion.ok()) return motion.error();
    if (motion->bones.empty() && motion->morphs.empty()) {
        if (!motion->camera.empty()) return mmd::camera_clip(*motion, request);
        return make_error(file + ": the motion has no keys of bones, morphs or the camera.",
                          "A file of light or shadow keys alone has nothing to import.");
    }
    auto gltf = model();
    if (!gltf.ok()) return gltf.error();
    auto rig = mmd::read_rig(*gltf, request.model);
    if (!rig.ok()) return rig.error();
    return mmd::model_clip(*motion, *rig, request);
}

Result<ImportOutput> import_vmd(const ImportRequest& request) {
    if (auto fits = check_file_size(request.source, request.limits); !fits.ok()) return fits.error();
    auto bytes = read_bytes(request.source);
    if (!bytes.ok()) return bytes.error();
    return import_vmd_bytes(*bytes, request, [&]() -> Result<Json> {
        if (request.model.empty())
            return make_error("A .vmd moves a model, and none was named.",
                              "Pass `model`: the .glb that assets.import wrote for the .pmx or .pmd, such as "
                              "\"assets/models/hero.glb\".");
        const stdfs::path path = project_file(request.projectDir, request.model);
        std::error_code ec;
        if (!stdfs::is_regular_file(path, ec))
            return make_error("There is no file '" + request.model + "' in the project.",
                              "Import the .pmx or .pmd first and pass its .glb as `model`.");
        if (auto fits = check_file_size(path, request.limits); !fits.ok()) return fits.error();
        auto glb = read_bytes(path);
        if (!glb.ok()) return glb.error();
        auto json = glb_json(*glb, request.model);
        if (!json.ok()) return json.error();
        return parse_json(*json, request.model);
    });
}

}  // namespace fa::assets_detail
