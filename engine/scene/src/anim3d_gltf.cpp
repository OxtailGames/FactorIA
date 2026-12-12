#include "fa/scene/anim3d_gltf.h"

#include <algorithm>
#include <cmath>
#include <format>

#include "fa/core/strings.h"

namespace fa {

std::vector<std::string> gltf_animation_names(const SkeletonAsset& skeleton) { return skeleton.clip_names(); }

Result<GltfClipResult> anim3d_from_gltf(const Rig3D& rig, std::string_view animation) {
    if (!rig.skeleton) return make_error("the rig has no skeleton", "Load a skinned .glb first.");
    return anim3d_from_gltf(*rig.skeleton, rig, animation);
}

Result<GltfClipResult> anim3d_from_gltf(const SkeletonAsset& sk, const Rig3D& rig, std::string_view animation) {
    const int index = sk.find_clip(animation);
    if (index < 0) {
        const std::vector<std::string> names = gltf_animation_names(sk);
        if (names.empty())
            return make_error(
                std::format("'{}' has no animations, so there is no clip called '{}'", sk.path, animation),
                "Pass a .anim.json clip as `path` instead, or export the animation into the .glb.");
        std::string list;
        for (const std::string& n : names) list += (list.empty() ? "" : ", ") + n;
        return make_error(std::format("'{}' has no animation called '{}'", sk.path, animation),
                          did_you_mean(std::string(animation), names) + " Animations: " + list + ".");
    }
    const AnimClip& src = sk.clips[std::size_t(index)];
    GltfClipResult out;
    Anim3DClip& clip = out.clip;
    clip.quat = true;
    clip.duration = src.duration;
    clip.loop = false;
    clip.templateName = rig.templateName;
    bool cubic = false, closed = true;
    for (const AnimChannel& ch : src.channels) {
        if (ch.path == AnimPath::Weights) {
            // Morph weights: one track per target, on the node that carries the mesh (not a rig bone, so no rig lookup).
            const std::size_t width = std::size_t(std::max(ch.width, 0));
            const std::size_t perKey = ch.interp == AnimInterp::CubicSpline ? 3 : 1;
            if (width == 0 || ch.times.empty() || ch.values.size() < ch.times.size() * perKey * width) continue;
            cubic = cubic || ch.interp == AnimInterp::CubicSpline;
            for (std::size_t j = 0; j < width; ++j) {
                Anim3DTrack track;
                track.bone = sk.nodes[std::size_t(ch.node)].name;
                track.channel = Anim3DChannel::Weights;
                track.target = j < ch.targetNames.size() ? ch.targetNames[j] : std::format("target{}", j);
                for (std::size_t k = 0; k < ch.times.size(); ++k) {
                    ClipKey key;
                    key.t = ch.times[k];
                    key.interp = ch.interp == AnimInterp::Step ? ClipInterp::Step : ClipInterp::Linear;
                    key.value = {ch.values[(k * perKey + (perKey == 3 ? 1 : 0)) * width + j], 0, 0, 0};
                    track.keys.push_back(key);
                }
                if (std::fabs(track.keys.front().value[0] - track.keys.back().value[0]) > 1e-4f) closed = false;
                clip.duration = std::max(clip.duration, track.keys.back().t);
                clip.tracks.push_back(std::move(track));
            }
            continue;
        }
        const std::string& name = sk.nodes[std::size_t(ch.node)].name;
        const int bone = rig.find(name);
        if (bone < 0) {
            if (std::find(out.skippedNodes.begin(), out.skippedNodes.end(), name) == out.skippedNodes.end())
                out.skippedNodes.push_back(name);
            continue;
        }
        const std::size_t comps = ch.path == AnimPath::Rotation ? 4 : 3;
        const std::size_t perKey = ch.interp == AnimInterp::CubicSpline ? 3 : 1;
        if (ch.times.empty() || ch.values.size() < ch.times.size() * perKey * comps) continue;
        cubic = cubic || ch.interp == AnimInterp::CubicSpline;
        Anim3DTrack track;
        track.bone = name;
        track.channel = ch.path == AnimPath::Rotation      ? Anim3DChannel::Rotation
                        : ch.path == AnimPath::Translation ? Anim3DChannel::Translation
                                                           : Anim3DChannel::Scale;
        const std::size_t n = std::size_t(ch.node);
        const SkelNode& restNode = sk.nodes[n];
        const Quat restInv = restNode.rotation.conjugate();
        Quat prev{0, 0, 0, 1};
        for (std::size_t k = 0; k < ch.times.size(); ++k) {
            const float* v = ch.values.data() + (k * perKey + (perKey == 3 ? 1 : 0)) * comps;
            ClipKey key;
            key.t = ch.times[k];
            key.interp = ch.interp == AnimInterp::Step ? ClipInterp::Step : ClipInterp::Linear;
            if (comps == 4) {
                Quat q = restInv * normalize(Quat{v[0], v[1], v[2], v[3]});
                if (k > 0 && dot(q, prev) < 0) q = Quat{-q.x, -q.y, -q.z, -q.w};
                prev = q;
                key.value = {q.x, q.y, q.z, q.w};
            } else if (ch.path == AnimPath::Translation) {
                const Vec3 r = restNode.translation;
                key.value = {v[0] - r.x, v[1] - r.y, v[2] - r.z, 0};
            } else {
                const Vec3 r = restNode.scale;
                key.value = {r.x != 0 ? v[0] / r.x : 1.0f, r.y != 0 ? v[1] / r.y : 1.0f, r.z != 0 ? v[2] / r.z : 1.0f,
                             0};
            }
            track.keys.push_back(key);
        }
        const std::size_t used = comps;
        for (std::size_t c = 0; c < used; ++c)
            if (std::fabs(track.keys.front().value[c] - track.keys.back().value[c]) > 1e-4f) closed = false;
        clip.duration = std::max(clip.duration, track.keys.back().t);
        clip.tracks.push_back(std::move(track));
    }
    if (clip.tracks.empty()) {
        std::string bones;
        for (std::size_t i = 0; i < out.skippedNodes.size() && i < 6; ++i)
            bones += (bones.empty() ? "" : ", ") + out.skippedNodes[i];
        return make_error(std::format("animation '{}' of '{}' drives no bone of the rig by name{}", animation, sk.path,
                                      bones.empty() ? std::string() : " (it animates " + bones + ")"),
                          "Use the .glb whose skin the animation was made for as `rig`, or rig.bake the model first.");
    }
    clip.loop = closed;
    if (cubic) out.notes.push_back("CUBICSPLINE channels were kept as their key values with linear interpolation.");
    if (!out.skippedNodes.empty())
        out.notes.push_back(std::format("{} animated node(s) have no bone of that name in the rig and were skipped.",
                                        out.skippedNodes.size()));
    clip.generated = Json();
    return out;
}

}  // namespace fa
