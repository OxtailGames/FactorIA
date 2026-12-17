// Sprites cut to the picture (M111.4c, Sprite.cutBudget; docs/rendering/RENDERING_PASSES.md "Sprites cut to the silhouette"): the polygon a sprite
// draws instead of its quad, so the GPU stops shading the transparent corners. GPU-free and deterministic (it is the card cut kernel,
// fa/scene/card_cut.h, run on the alpha of a rectangle of a picture).
//
// The polygon covers every texel with alpha > 0 and `margin` texels around it (the filtering: a bilinear sample or a mip level of the
// picture reads past the edge of a texel), so the cut never takes away a pixel that the quad would have shown. It is returned as
// quads (four vertices, a triangle repeats its last one) because that is what the renderer's batches hold, with each vertex as a
// fraction of the rectangle (0..1 across, 0..1 down from the top): the uv and the position of the vertex are both linear in it.
#pragma once

#include <cstdint>
#include <vector>

#include "fa/core/types.h"
#include "fa/scene/card_cut.h"

namespace fa {

// The least share of the rectangle (percent) a cut has to save to be worth its extra vertices: a polygon that saves less is not made,
// the sprite keeps its quad.
inline constexpr int kSpriteCutMinSavedPercent = 10;

// What Sprite.cutBudget asks for as a vertex budget: 0 or less is "no cut" (-1 here), 1..3 act as 4 (the quad itself), more than
// kCardCutMaxBudget is that.
int sprite_cut_budget(std::int32_t cutBudget);

struct SpriteCutShape {
    std::vector<float> positions;      // 2 per vertex: x across, y down, as fractions of the rectangle
    std::vector<std::uint32_t> quads;  // 4 per quad, indexing the vertices (a triangle: its last vertex twice)
    double savedFraction = 0;          // share of the rectangle the polygon leaves out, 0..1
    bool transparent = false;          // the rectangle has no visible texel (no quads either): the sprite draws nothing
    bool empty() const { return quads.empty(); }
    std::size_t vertex_count() const { return positions.size() / 2; }
};

// Cuts the rectangle (x, y, w, h) of a picture's alpha plane (`alpha`, width * height bytes, row 0 on top). `budget`: vertices
// (sprite_cut_budget's), `margin`: texels added around the visible ones (0..8). The result is empty (not an error) when the polygon would save
// less than kSpriteCutMinSavedPercent of the rectangle: the caller draws the quad then. A rectangle with no visible texel is empty too,
// with `transparent` set: the caller draws nothing. Errors: a
// rectangle outside the picture, a picture bigger than the card cutter takes, a budget or margin out of range.
Result<SpriteCutShape> cut_sprite(const std::uint8_t* alpha, int width, int height, int x, int y, int w, int h,
                                  int budget, int margin);

}  // namespace fa
