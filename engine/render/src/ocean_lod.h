// The level of detail of the ocean (M109 W4a, docs/rendering/RENDERING_3D_WATER.md, "The ocean"): the CPU side, free of any GPU call so
// tests can look at it. The same idea as the terrain's (terrain_lod.h, CDLOD): a quadtree of square nodes, each drawn as ONE shared patch of
// (P + 1) x (P + 1) vertices placed over it, the vertices of an odd row or column morphing toward the coarser level as the camera moves
// away, so a node that changes level never pops and two neighbours of different levels share their edge exactly (no cracks).
//
// What is different from the terrain: the ocean has no edge. The nodes are the cells of a grid ALIGNED TO THE WORLD (a node of level l is
// kOceanNodeSize * 2^l metres wide and starts at a multiple of its size), so the vertices stay where they are while the camera moves (the
// waves do not "swim") and only the choice of nodes and the morph depend on the camera. The distances are 3D (the camera's height above
// the still level counts: seen from high up the water needs fewer vertices) and the morph moves the DISPLACED point, not the rest one, so
// the crests of two neighbours meet too. The ocean reaches the far plane of the camera: levels are added until their range does.
//
// ocean_vertex_position() and ocean_displacement() are the CPU twins of vertex() in shaders/water3d.glsl and fa_water_disp_fade() in
// shaders/water_waves.glsl; the tests prove the edges and the match with water_sample_waves() with them.
#pragma once

#include <cstdint>
#include <functional>
#include <vector>

#include "fa/core/math.h"
#include "fa/scene/water.h"

namespace fa::render {

// The width of a node of level 0, metres. shaders/water3d.glsl has the same number (FA_OCEAN_NODE0); a test keeps them equal.
inline constexpr float kOceanNodeSize = 8.0f;
inline constexpr int kOceanMaxLevel = 12;              // the widest node is kOceanNodeSize * 4096 = 32 km
inline constexpr float kOceanMaxDistance = 100000.0f;  // the ocean is not drawn farther than this from the camera
inline constexpr int kOceanMaxNodes = 4096;            // a safety net: a selection never gets near it
// Water.nearDetail: the most levels finer than level 0 (nodes of 4 m and 2 m). With `fine` of them the finest node is s0 =
// kOceanNodeSize / 2^fine wide and every range below is the same rule with that s0, so the whole tree keeps its guarantees.
inline constexpr int kOceanMaxFineLevels = 2;

// The waves of the vertex stage fade out by the distance, each at its own wavelength L: fully there up to start * P * L metres from the camera,
// gone from end * P * L (P = the cells of a patch side: a wave needs more than a few vertices to be drawn). The fragment stage fades the
// waves it sums farther, where they would be under a pixel: from start * L to end * L. shaders/water_waves.glsl has the same numbers.
inline constexpr float kOceanVertexFadeStart = 0.5f, kOceanVertexFadeEnd = 1.5f;
inline constexpr float kOceanFragmentFadeStart = 30.0f, kOceanFragmentFadeEnd = 120.0f;
// The water thins out (its alpha goes to 0) from this share of the distance to the far plane to the far plane itself: the horizon blends into
// what is behind (the sky, the fog). shaders/water_waves.glsl has the same number.
inline constexpr float kOceanHazeStart = 0.15f;

// The cells of a side of the shared patch for the quality knob `detail` (0..1): 16 at 1, 12 at 0.75, 8 at 0.5 and below. Always even (the
// morph pairs the vertices).
int ocean_patch_cells(float detail);

// Level l: nodes kOceanNodeSize * 2^l wide; l is negative for the finer levels (kOceanMaxFineLevels).
float ocean_node_size(int level);
// The distance (3D, from the camera to the box of the node) under which a node of `level` splits into its four children, so a node of
// `level` is drawn from ocean_range(level - 1) to ocean_range(level) (the finest, -fine, from the camera): 6 s - 3 s0 for the node
// size s and the finest node's s0. A fine
// node next to a coarser one is then within the half of the range the coarse one has not started to morph in.
float ocean_range(int level, int fine = 0);
// The vertices of a node of `level` morph toward `level + 1` between ocean_morph_start(level) and ocean_range(level).
float ocean_morph_start(int level, int fine = 0);
// 0..1 for a vertex of a node of `level` at `distance` from the camera.
float ocean_morph(int level, float distance, int fine = 0);

struct OceanNode {
    int level = 0;
    std::int32_t ix = 0, iz = 0;  // the cell of the grid of its level: it covers [ix, ix + 1) * size
    float size() const { return ocean_node_size(level); }
    float x0() const { return float(double(ix) * double(size())); }
    float z0() const { return float(double(iz) * double(size())); }
};

struct OceanSelection {
    std::vector<OceanNode> nodes;
    std::uint32_t visited = 0;  // nodes looked at (the work of the selection)
    int topLevel = 0;
};

// Picks the nodes that draw the ocean for a camera at `camera` over a surface at `level` (world y), as far as `farDistance` (the camera's
// far plane, at most kOceanMaxDistance): the root nodes (the widest, ocean_range(topLevel) >= farDistance) around the camera split into four
// while the camera is nearer than the range of the next finer level. `visible(bmin, bmax)` (the frustum test in world space; null = all) drops
// a node, and everything under it, whose box it rejects; the box is the node's footprint with the y range `margin` metres either side of
// the level. The order is deterministic (depth first, row by row). A non-finite or huge camera selects nothing.
void select_ocean_nodes(Vec3 camera, float level, float farDistance, float margin,
                        const std::function<bool(Vec3, Vec3)>& visible, OceanSelection& out, int fine = 0);

// What the vertex stage is given: the wave pack of the draw (pack_water_waves_anchored of ocean_gpu_set, 65 vec4) and its anchor, the clock,
// the camera, the level and the patch cells.
struct OceanVertexParams {
    const float* pack = nullptr;
    float time = 0.0f;
    float anchorX = 0.0f, anchorZ = 0.0f;
    Vec3 camera;
    float level = 0.0f;
    int patchCells = 16;
    int fineLevels = 0;  // the selection's `fine`
};

// fa_water_disp_fade(): the displacement (x, z horizontal, y height above the still level) of the waves of the pack at the REST point
// `rest` (world minus anchor), each faded by `dist` as the vertex stage fades them.
Vec3 ocean_displacement(const OceanVertexParams& p, Vec2 rest, float dist);

// One vertex of a node, after the waves and the morph: the CPU twin of the vertex stage. gx, gz are 0..patchCells. `morph` (optional) gets the
// morph factor of the vertex (0 for a vertex of an even row and column).
Vec3 ocean_vertex_position(const OceanVertexParams& p, const OceanNode& node, int gx, int gz, float* morph = nullptr);
// The rest position of the vertex before the waves, morphed: what the fragment stage's varying is (+ the anchor).
Vec2 ocean_vertex_lattice(const OceanVertexParams& p, const OceanNode& node, int gx, int gz);

// The wave set the GPU is given: the same waves, the ones that shape the surface most first (the largest height times wavenumber), so the fragment stage that
// sums only the first N of them keeps what is seen. The sum, and so the CPU sampling, is the same.
WaterWaveSet ocean_gpu_set(const WaterWaveSet& set);

// How the foam of the ocean is decided (the jacobian of the waves, shaders/water3d.glsl): foam where 1 - J is above `threshold`'s distance
// from 1, softly over `width`. J varies about 1 with the standard deviation sqrt(variance) (the sum of the squares of Q A k over two); the
// threshold puts `coverage` (0..1) of the surface above it, so the fraction of foam follows the wind (water_whitecap_coverage) and not
// the choppiness, which the set normalises. coverage 0: no foam.
struct OceanFoamPlan {
    float threshold = -10.0f;  // foam where the jacobian is below this
    float width = 0.05f;
    float variance = 0.0f;
    float coverage = 0.0f;
};
OceanFoamPlan ocean_foam_plan(const WaterWaveSet& set, float coverage);

}  // namespace fa::render
