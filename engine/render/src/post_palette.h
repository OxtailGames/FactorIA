// The palette effect of the final pass (M80, PostProcess.palette*): the CPU side. The nearest-colour table the GPU reads, the dither
// matrix images, and the CPU form of the shader's palette step (post.glsl, apply_palette) that the tests compare the GPU's picture with.
//
// How the GPU finds the colour. A shader cannot search a palette of 256 colours per pixel, so the nearest colour is worked out ONCE per
// palette, for a grid of `size` values per channel, and the shader reads the grid by texel: the picture's colour (after the dither
// offset) goes to the nearest grid cell, `round(c * (size - 1))`, and the cell holds the palette colour that is nearest to that cell's own
// colour in OKLab (fa/core/palette.h). The cells include 0 and 1 exactly, so black and white stay what they are. The grid is 64 per channel
// for a palette of up to 64 colours (1 MB) and 32 for a larger one (128 KB): a colour is moved by at most half a grid step (0.8 % or
// 1.6 % of the range) before the search, which only matters for a colour that is almost halfway between two palette colours. The table
// is a 2D strip (the slices tiled `kPaletteLutCols` across, as the .cube grade's one), because not every backend has 3D textures.
//
// The dither. The matrix is a texture of ranks (fa/core/dither.h, `ordered_matrix`): the offset of a pixel is (threshold - 0.5) times the
// amplitude, the threshold (rank + 0.5) / (n * n) of the matrix cell the pixel falls in (the matrix tiles; one cell is `cell` pixels
// wide), the amplitude PostProcess.paletteDitherStrength times dither_spread(colours) (the same offset the image tools' ordered dither
// uses, so a picture dithered offline and a frame dithered here look alike). The same offset is added to all three channels.
#pragma once

#include <cstdint>
#include <string_view>
#include <vector>

#include "fa/core/dither.h"
#include "fa/core/math.h"
#include "fa/core/palette.h"

namespace fa::render {

// The palette used when PostProcess.palette is empty.
inline constexpr std::string_view kDefaultPalette = "handheld4";

inline constexpr int kPaletteLutCols = 8;               // slices across the strip
inline constexpr int kPaletteLutBigSize = 64;           // cells per channel for a palette of up to kPaletteLutBigColors colours
inline constexpr int kPaletteLutSmallSize = 32;         // cells per channel for a larger one
inline constexpr std::size_t kPaletteLutBigColors = 64;

// Cells per channel of the table for a palette of `colors` entries.
int palette_lut_size(std::size_t colors);

struct PaletteLut {
    int size = 0, cols = 0, rows = 0;  // cells per channel; the slices (one per blue value, size x size) tiled cols across, rows down
    int colors = 0;                    // the palette's entries
    std::vector<std::uint8_t> rgba;    // width() x height(), the palette colour of each cell, alpha 255
    int width() const { return cols * size; }
    int height() const { return rows * size; }
    std::size_t bytes() const { return rgba.size(); }
};
// The table of `palette` (empty, size 0, for a palette without colours). The work is size^3 nearest-colour searches, a count that does
// not depend on the palette's contents beyond its size (64^3 for up to 64 colours, 32^3 above).
PaletteLut build_palette_lut(const Palette& palette);
// The palette colour (0..1) the table gives `c` (each channel clamped to 0..1 first): the shader's lookup.
Vec3 palette_lut_lookup(const PaletteLut& lut, Vec3 c);

// The ordered dither's matrix as the image the GPU reads: size x size RGBA8, r = rank / 256, g = rank % 256, b = 0, a = 255. Empty
// (size 0) for a method that is not ordered or None. The matrices are 2, 4, 8, 16, 8 (clustered dots) and 64 (blue noise) wide: a power of
// two, which the shader relies on.
struct DitherImage {
    int size = 0;
    std::vector<std::uint8_t> rgba;
};
DitherImage dither_image(DitherMethod method);

// The offset the matrix adds to the colour of the pixel (x, y) of the camera's own rectangle (top-left origin); `cell` pixels per matrix
// cell (>= 1); 0 for a method that is not ordered.
float palette_dither_offset(DitherMethod method, int x, int y, int cell, float amplitude);
// The amplitude of the offset: strength (0..1) times the spread of a palette with `colors` entries.
float palette_dither_amplitude(float strength, std::size_t colors);
// The whole palette step on a colour (0..1) at pixel (x, y): the dither offset, then the table.
Vec3 palette_color(const PaletteLut& lut, DitherMethod method, float amplitude, int cell, Vec3 c, int x, int y);

}  // namespace fa::render
