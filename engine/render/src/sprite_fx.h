#pragma once
// SpriteFx rows (M105, docs/design/ARCHITECTURE_RENDERING_SPRITEFX.md, "Stackable 2D effects"): the per-entity values of the built-in sprite
// effects, packed as RGBA32F texels into a per-frame image the quad program reads with texelFetch (view kQuadFxView of
// render_internal.h; shaders/quad_fx.glsl declares it and decodes the rows: the two files carry the same layout). A quad of an item that has a
// row holds the index of its first texel in Vertex2D::halfH, so the values of two sprites never differ in the vertex a batch
// shares: entities with different effects still draw in one call.
//
// A row is variable in length: a header (kSpriteFxHeaderTexels), then the sections of the active effects only, in bit order. Every
// number the shader needs is already in the uv space of the picture (the flips of the sprite, the pixels of the region, the colour
// space of the author are folded here or in the shader, never in the component), so the shader walks the row without branching on
// anything but the mask:
//   header  T0 = (mask, grid, noiseScale, 0)       mask: the kFx* bits of the sections that follow; grid: 1 = a tile grid (Tilemap)
//           T1 = grid ? (origin u, origin v, stride u, stride v) : (u min, v min, u max, v max) of the frame the effects work on
//           T2 = (uv per pixel u, uv per pixel v, tile size u, tile size v)   (the last two: the grid only)
//   kSfxOutline        T = (r g b a of the outline) , (width px, 0, 0, 0)
//   kSfxInnerOutline   T = (r g b a)                , (width px, 0, 0, 0)
//   kSfxFlash          T = (r g b, amount)
//   kSfxShine          T = (r g b a)                , (progress, width, direction u, direction v)
//   kSfxGlow           T = (r g b, a * amount)      , (radius px, 0, 0, 0)
//   kSfxDissolve       T = (edge r g b, amount)     , (edge width, edge alpha, 0, 0)
//   kSfxBurn           T = (edge r g b, amount)     , (char r g b, char alpha), (edge width, direction u, direction v, edge alpha)
//   kSfxShadow         T = (r g b a)                , (offset u px, offset v px, softness px, 0)
// Bits 8..23 are the effects of part 2 (the mask is a float: exact up to 2^24).
#include <cstddef>
#include <cstdint>
#include <vector>

#include "fa/scene/components.h"

namespace fa::render {

constexpr int kSfxOutline = 1 << 0, kSfxInnerOutline = 1 << 1, kSfxFlash = 1 << 2, kSfxShine = 1 << 3, kSfxGlow = 1 << 4,
              kSfxDissolve = 1 << 5, kSfxBurn = 1 << 6, kSfxShadow = 1 << 7;
constexpr int kSpriteFxHeaderTexels = 3;
// The longest row: the header and every section of part 1 (2 + 2 + 1 + 2 + 2 + 2 + 3 + 2).
constexpr int kSpriteFxMaxTexels = kSpriteFxHeaderTexels + 16;
// A length in pixels is clamped to this (the component's range): the margin around a quad and the taps of the shader stay bounded.
constexpr float kSpriteFxMaxPixels = 64.0f;
// The texels of one frame's table, at most (kSpriteFxMaxRows rows of kSpriteFxWidth): 4 MiB of RGBA32F. A row past the cap draws without
// effects and the frame logs one warning. A count of texels, so what is drawn does not depend on the machine.
constexpr int kSpriteFxWidth = 1024, kSpriteFxMaxRows = 256;
constexpr std::size_t kSpriteFxMaxTexelCount = std::size_t(kSpriteFxWidth) * std::size_t(kSpriteFxMaxRows);

// What the effects of an entity work on: the frame of the picture they see (the outer effects stop at its edge, so the neighbours of
// a packed atlas never bleed in).
struct SpriteFxFrame {
    bool grid = false;       // a Tilemap: the frame is the tile cell the fragment is in
    float lo[2] = {0, 0};    // sprite: the frame's uv rectangle (any corner order)
    float hi[2] = {1, 1};
    float origin[2] = {0, 0};  // grid: the uv of the first cell's corner, the distance between cells and the size of one
    float stride[2] = {1, 1};
    float size[2] = {1, 1};
    float uvPerPx[2] = {1, 1};  // the uv width of one texture pixel
    bool flipX = false, flipY = false;
};

// The kFx* bits of the effects `fx` has active (0 = it draws nothing: no row, no margin).
int sprite_fx_mask(const SpriteFx& fx);
// How far the outer effects of `fx` reach from the silhouette, in pixels (0 when none is active), rounded up to a whole pixel and one
// more: the margin to add around the quad (a sprite whose quad cannot grow clips them).
float sprite_fx_margin_px(const SpriteFx& fx);
// Appends the row of `fx` for `frame` to `out` (4 floats per texel) and returns its number of texels; 0 and nothing appended when no
// effect is active.
int pack_sprite_fx(const SpriteFx& fx, const SpriteFxFrame& frame, std::vector<float>& out);

}  // namespace fa::render
