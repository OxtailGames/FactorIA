// Foliage cards cut to the picture (M111.4a, docs/BIG_WORLDS_TERRAIN.md "Foliage", docs/modeling/MODELING_GAME.md
// "Foliage cards cut to the picture"): the polygon that replaces the quad of a leaf, grass or fern card, so the GPU stops shading the transparent corners.
// GPU-free and deterministic: the same picture and parameters give the same vertices on every platform (integer tracing, IEEE
// double + - * / only, no clock, no random).
//
// The polygon covers every texel whose alpha is >= `alpha` (a texel is the unit square [x, x+1] x [y, y+1] of the picture, row 0 on
// top): it is never cut into a visible pixel. How: the boundary of the visible texels is traced (marching squares on the texel grid,
// 4-connected islands), holes are filled, and the outline is simplified to the vertex budget by steps that only ever ADD area (a
// reflex vertex is removed, or an edge is replaced by the corner of its two neighbours' lines), so the result always contains the
// outline. When the budget is too small for that, the convex hull of the outline is simplified the same way and, last, the box.
// The polygon is triangulated by ear clipping. UV = position: a vertex at (x, y) texels has uv (x / width, y / height).
#pragma once

#include <cstdint>
#include <vector>

#include "fa/core/types.h"

namespace fa {

struct Image;

inline constexpr int kCardCutMinBudget =
    4;  // the quad itself has four vertices: a smaller budget cannot contain a corner
inline constexpr int kCardCutMaxBudget = 256;  // vertices of one card
inline constexpr int kCardCutMaxStrips = 16;   // strips of one card
inline constexpr int kCardCutMaxSide = 8192;   // longest side of the picture the kernel traces (texels)

struct CardCutParams {
    int alpha = 128;  // 0..255: a texel is visible when its alpha (0..255) is >= this
    int budget =
        16;  // vertices of the whole card, kCardCutMinBudget..kCardCutMaxBudget (each strip or island gets a share, at least 4)
    int strips =
        1;  // 1 = one region; n > 1 cuts the picture into n bands of rows (a tall plant: grass, fern, reed), each cut on its own
};

// The cut of one picture (or of a rectangle of it). Positions are in texels of the whole picture.
struct CardCutResult {
    std::vector<float> positions;  // 2 per vertex: x, y in texels (uv = position / size)
    std::vector<std::uint32_t>
        indices;                     // 3 per triangle, counter-clockwise in the x right, y up reading of the numbers
    int polygons = 0;                // islands or strips cut (each is triangulated on its own)
    std::int64_t visibleTexels = 0;  // texels with alpha >= the threshold
    double areaTexels = 0;           // area of the triangles, in texels
    double quadAreaTexels = 0;       // area of the rectangle that was cut: width * height
    double savedTexels() const { return quadAreaTexels - areaTexels; }
    bool empty() const { return indices.empty(); }
    std::size_t vertex_count() const { return positions.size() / 2; }
};

// Cuts the rectangle [x0, x1) x [y0, y1) of an RGBA8 picture (`rgba`, width * height * 4, row 0 on top; the whole picture when the
// rectangle is left at 0, 0, -1, -1). A rectangle with no visible texel gives an empty result (not an error). Errors: a size over
// kCardCutMaxSide, a budget or strips out of range, a rectangle outside the picture, fewer bytes than the size says.
Result<CardCutResult> cut_card(const std::uint8_t* rgba, int width, int height, const CardCutParams& params, int x0 = 0,
                               int y0 = 0, int x1 = -1, int y1 = -1);
Result<CardCutResult> cut_card(const Image& image, const CardCutParams& params);

}  // namespace fa
