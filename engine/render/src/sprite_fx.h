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
//   header  T0 = (mask, grid, noiseScale, time)    mask: the kFx* bits of the sections that follow; grid: 1 = a tile grid (Tilemap);
//                                                  time: the clock of the moving effects in seconds (0 under reduce motion)
//           T1 = grid ? (origin u, origin v, stride u, stride v) : (u min, v min, u max, v max) of the frame the effects work on
//           T2 = (uv per pixel u, uv per pixel v, tile size u, tile size v)   (the last two: the grid only)
//   kSfxOutline        T = (r g b a of the outline) , (width px, 0, 0, 0)
//   kSfxInnerOutline   T = (r g b a)                , (width px, 0, 0, 0)
//   kSfxFlash          T = (r g b, amount)
//   kSfxShine          T = (r g b a)                , (progress, width, direction u, direction v)
//   kSfxGlow           T = (r g b, a * amount)      , (radius px, 0, 0, 0)
//   kSfxDissolve       T = (edge r g b, amount)     , (edge width, edge alpha, 0, 0)
//   kSfxBurn           T = (edge r g b, amount)     , (char r g b, char alpha), (edge width, direction u, direction v, edge alpha)
//   kSfxShadow         T = (r g b a)                , (offset u px, offset v px, softness px, taps)  taps = the neighbour taps of the blur (8, or 0 when sharp)
// The outline, inner outline and glow rows carry the number of rings the shader walks: outline / inner outline T1 = (width px, rings, 0, 0), glow
// T1 = (radius px, rings, 0, 0). A loop bound read from the table is not a constant, so no compiler unrolls the loops into a hundred taps.
// Part 2 (bits 8..17, the mask is a float: exact up to 2^24; bits 18..23 stay free):
//   kSfxGlitch         T = (amount, band height px, shift px, steps per second)
//   kSfxColorSplit     T = (offset u px, offset v px, 0, 0)         the red channel moves towards it, the blue one the other way
//   kSfxWave           T = (amplitude u px, amplitude v px, length px, ripples per second)
//   kSfxWobble         T = (amount, cycles per second, 0, 0)
//   kSfxPixelate       T = (block px, 0, 0, 0)
//   kSfxHue            T = (cos, sin, 0, 0) of the turn
//   kSfxPalette        T = (amount, tolerance, pairs, 0), then per pair (from r g b, 0) and (to r g b, strength)
//   kSfxHologram       T = (r g b, amount)          , (line px, flicker, lines per second, 0)
//   kSfxGradient       T = (A r g b, amount)        , (B r g b, direction as an angle in the uv axes, radians)
//   kSfxWind           T = (strength u px, sways per second, lean u px, 1 when the top of the picture is its low v)
#include <cstddef>
#include <cstdint>
#include <vector>

#include "fa/scene/components.h"
#include "fa/scene/wind.h"

namespace fa::render {

constexpr int kSfxOutline = 1 << 0, kSfxInnerOutline = 1 << 1, kSfxFlash = 1 << 2, kSfxShine = 1 << 3,
              kSfxGlow = 1 << 4, kSfxDissolve = 1 << 5, kSfxBurn = 1 << 6, kSfxShadow = 1 << 7;
constexpr int kSfxGlitch = 1 << 8, kSfxColorSplit = 1 << 9, kSfxWave = 1 << 10, kSfxWobble = 1 << 11,
              kSfxPixelate = 1 << 12, kSfxHue = 1 << 13, kSfxPalette = 1 << 14, kSfxHologram = 1 << 15,
              kSfxGradient = 1 << 16, kSfxWind = 1 << 17;
// The effects that move the place the picture is read at (the quad needs room for them, like for an outer effect).
constexpr int kSfxWarp = kSfxGlitch | kSfxColorSplit | kSfxWave | kSfxWobble | kSfxWind;
constexpr int kSpriteFxHeaderTexels = 3;
constexpr int kSpriteFxMaxPalettePairs = 4;
// The longest row: the header and every section of both parts (2 + 2 + 1 + 2 + 2 + 2 + 3 + 2, then glitch .. hue 6, the palette 1 + 2 * 4, the hologram 2, the gradient 2, the wind 1).
constexpr int kSpriteFxMaxTexels = kSpriteFxHeaderTexels + 16 + 6 + 9 + 2 + 2 + 1;
// A length in pixels is clamped to this (the component's range): the margin around a quad and the taps of the shader stay bounded.
constexpr float kSpriteFxMaxPixels = 64.0f;
// The widest margin a quad grows by, whatever the sum of the effects asks (outer effects and the moving ones add up).
constexpr float kSpriteFxMaxMargin = 160.0f;
// The texels of one frame's table, at most (kSpriteFxMaxRows rows of kSpriteFxWidth): 4 MiB of RGBA32F. A row past the cap draws without
// effects and the frame logs one warning. A count of texels, so what is drawn does not depend on the machine.
constexpr int kSpriteFxWidth = 1024, kSpriteFxMaxRows = 256;
constexpr std::size_t kSpriteFxMaxTexelCount = std::size_t(kSpriteFxWidth) * std::size_t(kSpriteFxMaxRows);

// The wind sway of an entity starts this many cycles later per unit of its origin's x (world units, or pixels for a screen-space one):
// plants a unit apart sway 7 degrees out of phase, a 50 unit field covers a whole cycle.
constexpr double kSpriteFxWindPhasePerUnit = 0.02;

// What the effects of an entity work on: the frame of the picture they see (the outer effects stop at its edge, so the neighbours of
// a packed atlas never bleed in).
struct SpriteFxFrame {
    bool grid = false;     // a Tilemap: the frame is the tile cell the fragment is in
    float lo[2] = {0, 0};  // sprite: the frame's uv rectangle (any corner order)
    float hi[2] = {1, 1};
    float origin[2] = {0,
                       0};  // grid: the uv of the first cell's corner, the distance between cells and the size of one
    float stride[2] = {1, 1};
    float size[2] = {1, 1};
    float uvPerPx[2] = {1, 1};  // the uv width of one texture pixel
    bool flipX = false, flipY = false;
    double time =
        0.0;  // the clock of the moving effects in seconds (Frame::clock: a double, the phases are reduced from it)
    float worldX =
        0.0f;  // x of the entity's origin in the units of its space: offsets the phase of the wind sway (kSpriteFxWindPhasePerUnit)
    bool reduceMotion =
        false;  // the game feel's reduce motion: glitch is off, the clocks of the other moving effects stand at 0
};

// The scene's wind on a SpriteFx (M109.4): the lean and the sway `fx` has, plus what SceneSettings.wind adds at `position` (world units of the
// entity's origin; the 2D wind: x and y). Returns `&fx` when nothing changes (sceneWind 0, no wind), else `storage` holding a copy of `fx`
// with windLean moved by kSpriteFxWindLeanPerMetre pixels and windStrength by kSpriteFxWindSwayPerMetre pixels for every m/s of wind
// (the sway is the speed, whichever way it blows; the lean has the sign of the wind's x), clamped to kSpriteFxMaxPixels. With reduce motion
// the lean takes the steady wind: gusts are motion.
constexpr float kSpriteFxWindLeanPerMetre = 0.5f;
constexpr float kSpriteFxWindSwayPerMetre = 0.25f;
const SpriteFx* sprite_fx_in_wind(const SpriteFx& fx, const WindField& wind, Vec3 position, bool reduceMotion,
                                  SpriteFx& storage);

// The kFx* bits of the effects `fx` has active (0 = it draws nothing: no row, no margin).
int sprite_fx_mask(const SpriteFx& fx, bool reduceMotion = false);
// How far the effects of `fx` reach from the silhouette, in pixels (0 when none is active): the outer effects, plus the displacement
// of the ones that move the picture, plus the growth of a wobble of a frame of `frameW` x `frameH` texture pixels, rounded up to a whole
// pixel and one more: the margin to add around the quad (a sprite whose quad cannot grow clips them).
float sprite_fx_margin_px(const SpriteFx& fx, float frameW, float frameH, bool reduceMotion = false);
// A Text's glyph quads share the row of the Text (pack_sprite_fx, the frame of the row is not read) and each has two more texels after
// it: a pointer = (minus its distance back to the row, the glyph's noise cell x and y, the pass) and its frame in the atlas, the pixel
// box of the glyph (`lo`..`hi`, uv). The pass is 0 = the glyph with all its effects, 1 = only what is drawn under the glyph (outline,
// glow, shadow), 2 = only the glyph itself: a Text with outer effects draws every glyph's under layers first and the glyphs after
// them, so the outline of a letter never covers its neighbour. Appends the two texels of glyph number `glyph` (0, 1, ... the same in
// both passes: it picks the noise cell) to `out`, which holds the row from its first texel, and returns the number to write in the
// quad's Vertex2D::halfH: its pointer texel, relative to the row's first (QuadList::flatten makes it absolute).
int append_sprite_fx_glyph(std::vector<float>& out, int glyph, int pass, const float lo[2], const float hi[2]);
// Appends the row of `fx` for `frame` to `out` (4 floats per texel) and returns its number of texels; 0 and nothing appended when no
// effect is active.
int pack_sprite_fx(const SpriteFx& fx, const SpriteFxFrame& frame, std::vector<float>& out);

}  // namespace fa::render
