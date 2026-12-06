// The retro 3D look of one mesh (M80.4, docs/rendering/RENDERING_RETRO3D.md): a MeshRenderer's own values over the
// whole-game defaults of SceneSettings.retro3d*.
#pragma once

#include <algorithm>
#include <cstdint>

#include "fa/scene/components.h"

namespace fa {

struct Retro3dLook {
    int snap = 0;          // the vertex grid's height in pixels; 0 = no snapping
    bool affine = false;   // screen-space linear texture coordinates
    bool nearest = false;  // the base texture is sampled without filtering
    int depth = 0;         // bits per colour channel the lit colour is quantised to; 0 = off
    bool dither = false;   // the 4x4 ordered dither before the quantising
    bool operator==(const Retro3dLook& o) const {
        return snap == o.snap && affine == o.affine && nearest == o.nearest && depth == o.depth && dither == o.dither;
    }
    // True when any effect is on (the mesh then needs the retro uniforms).
    bool any() const { return snap > 0 || affine || nearest || depth > 0; }
};

// The look the scene's defaults give, with no MeshRenderer override.
inline Retro3dLook scene_retro3d(const SceneSettings& ss) {
    Retro3dLook l;
    l.snap = std::clamp<int>(ss.retro3dVertexSnap, 0, 4096);
    l.affine = ss.retro3dAffine;
    l.nearest = ss.retro3dFilter == SceneFilter::Nearest;
    l.depth = std::clamp<int>(ss.retro3dColorDepth, 0, 8);
    l.dither = ss.retro3dColorDither;
    return l;
}

// A MeshRenderer's field when it overrides the scene's value, else the scene's.
inline Retro3dLook resolve_retro3d(const MeshRenderer& m, const Retro3dLook& scene) {
    Retro3dLook l = scene;
    if (m.vertexSnap >= 0) l.snap = std::min<int>(m.vertexSnap, 4096);
    if (m.affine != Retro3dToggle::Inherit) l.affine = m.affine == Retro3dToggle::On;
    if (m.filter != MeshFilter::Inherit) l.nearest = m.filter == MeshFilter::Nearest;
    if (m.colorDepth >= 0) l.depth = std::min<int>(m.colorDepth, 8);
    if (m.colorDither != Retro3dToggle::Inherit) l.dither = m.colorDither == Retro3dToggle::On;
    return l;
}
inline Retro3dLook resolve_retro3d(const MeshRenderer& m, const SceneSettings& ss) {
    return resolve_retro3d(m, scene_retro3d(ss));
}

// 0 when the MeshRenderer overrides nothing, else a hash of its overrides: two meshes that differ in a retro override must not share
// an instanced draw (the retro values are uniforms of the draw), and a mesh that overrides nothing keeps the batches it always had.
inline std::uint64_t retro3d_override_key(const MeshRenderer& m) {
    if (m.vertexSnap < 0 && m.affine == Retro3dToggle::Inherit && m.filter == MeshFilter::Inherit && m.colorDepth < 0 &&
        m.colorDither == Retro3dToggle::Inherit)
        return 0;
    std::uint64_t h = 0xcbf29ce484222325ull;
    auto mix = [&h](std::uint64_t v) {
        h ^= v + 0x9e3779b97f4a7c15ull + (h << 6) + (h >> 2);
        h *= 0x100000001b3ull;
    };
    mix(static_cast<std::uint64_t>(static_cast<std::int64_t>(m.vertexSnap) + 2));
    mix(static_cast<std::uint64_t>(m.affine));
    mix(static_cast<std::uint64_t>(m.filter));
    mix(static_cast<std::uint64_t>(static_cast<std::int64_t>(m.colorDepth) + 2));
    mix(static_cast<std::uint64_t>(m.colorDither));
    return h | 1u;  // never 0
}

}  // namespace fa
