// The skinning of the ray tracing scene (M79 P1k; docs/design/ARCHITECTURE_RT_SCENE.md, "Skinned meshes"): what the compute kernel
// engine/render/shaders/rt_skin.glsl reads and writes, and its twin on the CPU. A skinned mesh is drawn by the vertex shader with the
// Animator's palette (mesh_common.glsl, fa_skin_matrix); the acceleration structure must hold the same triangles, so the kernel does the
// same blend of the same joints (four or eight) for every vertex and writes the positions the BLAS of that instance is built from.
#pragma once

#include <algorithm>
#include <cstdint>
#include <cstring>
#include <vector>

#include "fa/core/math.h"
#include "morph.h"
#include "render_internal.h"

namespace fa::render {

// The slots of rt_skin.glsl (the sokol-shdc macros of its generated header have the same values: renderer_rt.cpp checks it at compile time).
inline constexpr int kRtSkinViewVertices = 0;  // readonly: MeshVertex of the part (13 floats, the position first)
inline constexpr int kRtSkinViewInfluences =
    1;  // readonly: SkinVertex of the part (5 words: four joint bytes, four weights) or SkinVertexWide (8 words)
inline constexpr int kRtSkinViewPalette =
    2;  // readonly: the palettes of the frame, 3 vec4 rows per joint, one after the other
inline constexpr int kRtSkinViewOut = 3;  // writeonly: kRtSkinPositionWords or kRtSkinVertexWords floats per vertex
inline constexpr int kRtSkinViewDeltas =
    4;  // readonly: the deltas of the part's morph targets, [target][vertex][position, normal, tangent] floats (M108.1)
inline constexpr int kRtSkinUniformParams = 0;         // RtSkinParams
inline constexpr std::uint32_t kRtSkinGroupSize = 64;  // threads per group (local_size_x of the kernel)
// The floats of the largest palette (kMaxSkinJoints joints). A palette in the buffer takes only its own skin's: rt_skin_palette_joints.
inline constexpr std::uint32_t kRtSkinMaxPaletteFloats = kPrevPaletteTexels * 4;
// The joints a palette of `paletteSize` matrices has in the buffer (an empty one is one identity joint, as in the palette image).
inline std::uint32_t rt_skin_palette_joints(std::size_t paletteSize) {
    return std::uint32_t(std::clamp<std::size_t>(paletteSize, 1, std::size_t(kMaxSkinJoints)));
}
// One dispatch has at most 65535 groups on every API: the most vertices one part can have to be skinned for the ray tracing scene.
inline constexpr std::uint32_t kRtSkinMaxPartVertices = 65535u * kRtSkinGroupSize;

// The kernel's uniforms (rt_skin.glsl, block rt_skin_params; renderer_rt.cpp checks the size against the generated header).
inline constexpr int kRtSkinFlagJoints = 1;    // dims[3]: the part has joints (the influences and the palette are read)
inline constexpr int kRtSkinFlagWide = 2;      // dims[3]: the influences are SkinVertexWide
inline constexpr int kRtSkinFlagLimit4 = 4;    // dims[3]: of a wide vertex only the first four influences, renormalised
inline constexpr int kRtSkinFlagSurfaces = 8;  // dims[3]: write the normal and the tangent behind each position (M125)
inline constexpr int kRtSkinFlagDeltaNormals = 16;   // dims[3]: the morph deltas hold normals
inline constexpr int kRtSkinFlagDeltaTangents = 32;  // dims[3]: the morph deltas hold tangents
inline constexpr int kRtSkinJointsShift = 8;         // dims[3]: the joints of the palette, above the flags
// The floats of one vertex in the kernel's output: the position alone, or position, normal and tangent.xyzw.
inline constexpr std::uint32_t kRtSkinPositionWords = 3;
inline constexpr std::uint32_t kRtSkinVertexWords = 10;
inline constexpr int kRtSkinMaxMorphs = kMorphMaxActive;
struct RtSkinParams {
    std::int32_t dims[4] = {0, 0, 0,
                            0};  // vertex count, first palette row, morph targets blended, flags and palette joints
    float morph[kRtSkinMaxMorphs / 2][4] = {};  // two per row: (target, weight, target, weight)
};
// Fills the morph part of `p` from the targets a draw blends (the same list the main pass's header holds).
inline void rt_skin_pack_morph(const MorphActive& a, RtSkinParams& p) {
    const int n = std::clamp(a.count, 0, kRtSkinMaxMorphs);
    p.dims[2] = n;
    for (int k = 0; k < n; ++k) {
        float* row = p.morph[k / 2];
        row[(k % 2) * 2] = float(a.target[std::size_t(k)]);
        row[(k % 2) * 2 + 1] = a.weight[std::size_t(k)];
    }
}

// The palette as the kernel and the vertex shader read it (pack_palette_texels in renderer_draw.cpp): joint j is rows 3j .. 3j+2, row r of its 3x4
// matrix holds m.at(c, r) in component c. Writes 12 floats per joint, rt_skin_palette_joints(palette.size()) joints.
inline void rt_skin_pack_palette(const std::vector<Mat4>& palette, float* out) {
    for (std::size_t j = 0, n = rt_skin_palette_joints(palette.size()); j < n; ++j) {
        const Mat4 m = j < palette.size() ? palette[j] : Mat4::identity();
        for (int r = 0; r < 3; ++r)
            for (int c = 0; c < 4; ++c) out[(j * 3 + r) * 4 + c] = m.at(c, r);
    }
}

// The morph blend of one vertex, in the kernel's order (the position, then weight * delta of every active target in list order): `deltas`
// is [target][vertex][xyz] for `vertexCount` vertices (MorphData::positions); a null `a` or no targets leave the position as it is.
inline Vec3 rt_morph_position(const MeshVertex& v, std::uint32_t vertex, std::uint32_t vertexCount, const float* deltas,
                              const MorphActive* a) {
    Vec3 p{v.px, v.py, v.pz};
    if (!a || !deltas) return p;
    for (int k = 0; k < std::min(a->count, kRtSkinMaxMorphs); ++k) {
        const float w = a->weight[std::size_t(k)];
        const float* d = deltas + (std::size_t(a->target[std::size_t(k)]) * vertexCount + vertex) * 3;
        p.x += w * d[0];
        p.y += w * d[1];
        p.z += w * d[2];
    }
    return p;
}

// The blended 3x4 matrix of one vertex, in the kernel's order of operations (float adds of weight * row) and the vertex stage's: `rows` is a
// packed palette of `joints` joints; a joint index past it counts as the identity (never a read out of range). `Skin` is SkinVertex or
// SkinVertexWide; `limit` (4 or 8, QualityLimits::maxSkinInfluences) is the most influences taken, and a vertex cut short is renormalised.
template <class Skin>
inline void rt_skin_matrix(const Skin& s, const float* rows, std::uint32_t joints, int limit, float (&r)[3][4]) {
    for (auto& row : r)
        for (float& c : row) c = 0.0f;
    const int count = std::min(skin_influences(s), limit);
    float total = 0.0f;
    for (int i = 0; i < count; ++i) {
        const std::uint32_t j = std::uint32_t(skin_joint(s, i));
        const float w = skin_weight(s, i);
        total += w;
        for (int k = 0; k < 3; ++k)
            for (int c = 0; c < 4; ++c)
                r[k][c] += (j < joints ? rows[(j * 3 + std::uint32_t(k)) * 4 + std::uint32_t(c)] : float(k == c)) * w;
    }
    if (count < skin_influences(s) && total > 0.0f)
        for (auto& row : r)
            for (float& c : row) c /= total;
}
// The kernel's maths for one vertex. `p` is the position (already morphed, when the part has morph targets: rt_morph_position).
template <class Skin>
inline Vec3 rt_skin_position(const Vec3& p, const Skin& s, const float* rows, std::uint32_t joints, int limit = 8) {
    float r[3][4];
    rt_skin_matrix(s, rows, joints, limit, r);
    const auto dot4 = [&](int k) { return r[k][0] * p.x + r[k][1] * p.y + r[k][2] * p.z + r[k][3]; };
    return {dot4(0), dot4(1), dot4(2)};
}
// The kernel's normal and tangent of one vertex (already morphed) under the blend of its joints: the normal by the cofactor of
// the blend's 3x3, the tangent by the 3x3 itself, the handedness turned by a mirroring blend.
struct RtSkinnedFrame {
    Vec3 normal{};
    Vec3 tangent{};
    float handedness = 1.0f;
};
template <class Skin>
inline RtSkinnedFrame rt_skin_frame(const Vec3& n, const Vec3& t, float handedness, const Skin& s, const float* rows,
                                    std::uint32_t joints, int limit = 8) {
    float r[3][4];
    rt_skin_matrix(s, rows, joints, limit, r);
    const Vec3 r0{r[0][0], r[0][1], r[0][2]}, r1{r[1][0], r[1][1], r[1][2]}, r2{r[2][0], r[2][1], r[2][2]};
    const Vec3 c0 = cross(r1, r2), c1 = cross(r2, r0), c2 = cross(r0, r1);
    const float mirror = dot(r0, c0) < 0.0f ? -1.0f : 1.0f;
    return {Vec3{dot(c0, n), dot(c1, n), dot(c2, n)} * mirror, Vec3{dot(r0, t), dot(r1, t), dot(r2, t)},
            handedness * mirror};
}
template <class Skin>
inline Vec3 rt_skin_position(const MeshVertex& v, const Skin& s, const float* rows, std::uint32_t joints,
                             int limit = 8) {
    return rt_skin_position(Vec3{v.px, v.py, v.pz}, s, rows, joints, limit);
}

}  // namespace fa::render
