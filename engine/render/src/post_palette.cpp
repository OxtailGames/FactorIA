#include "post_palette.h"

#include <algorithm>
#include <cmath>

namespace fa::render {

int palette_lut_size(std::size_t colors) {
    return colors <= kPaletteLutBigColors ? kPaletteLutBigSize : kPaletteLutSmallSize;
}

PaletteLut build_palette_lut(const Palette& palette) {
    PaletteLut lut;
    if (palette.empty()) return lut;
    lut.size = palette_lut_size(palette.size());
    lut.cols = kPaletteLutCols;
    lut.rows = (lut.size + lut.cols - 1) / lut.cols;
    lut.colors = int(palette.size());
    lut.rgba.assign(std::size_t(lut.width()) * std::size_t(lut.height()) * 4, 255);
    const PaletteMatcher matcher(palette);
    const float step = 1.0f / float(lut.size - 1);
    for (int b = 0; b < lut.size; ++b) {
        const int tileX = (b % lut.cols) * lut.size, tileY = (b / lut.cols) * lut.size;
        for (int g = 0; g < lut.size; ++g)
            for (int r = 0; r < lut.size; ++r) {
                const float rgb[3] = {float(r) * step, float(g) * step, float(b) * step};
                const int index = std::max(matcher.nearest(rgb), 0);
                const PaletteColor& c = palette.colors[std::size_t(index)];
                std::uint8_t* px =
                    &lut.rgba[(std::size_t(tileY + g) * std::size_t(lut.width()) + std::size_t(tileX + r)) * 4];
                px[0] = c.r;
                px[1] = c.g;
                px[2] = c.b;
            }
    }
    return lut;
}

Vec3 palette_lut_lookup(const PaletteLut& lut, Vec3 c) {
    if (lut.size <= 0) return c;
    const float n = float(lut.size - 1);
    const int r = int(std::floor(saturate(c.x) * n + 0.5f));
    const int g = int(std::floor(saturate(c.y) * n + 0.5f));
    const int b = int(std::floor(saturate(c.z) * n + 0.5f));
    const int x = (b % lut.cols) * lut.size + r, y = (b / lut.cols) * lut.size + g;
    const std::uint8_t* px = &lut.rgba[(std::size_t(y) * std::size_t(lut.width()) + std::size_t(x)) * 4];
    return {float(px[0]) / 255.0f, float(px[1]) / 255.0f, float(px[2]) / 255.0f};
}

DitherImage dither_image(DitherMethod method) {
    DitherImage img;
    if (!is_ordered(method) || method == DitherMethod::None) return img;
    const OrderedMatrix& m = ordered_matrix(method);
    if (m.size <= 0) return img;
    img.size = m.size;
    img.rgba.assign(std::size_t(m.size) * std::size_t(m.size) * 4, 0);
    for (std::size_t i = 0; i < m.values.size(); ++i) {
        img.rgba[i * 4] = std::uint8_t(m.values[i] >> 8);
        img.rgba[i * 4 + 1] = std::uint8_t(m.values[i] & 255);
        img.rgba[i * 4 + 3] = 255;
    }
    return img;
}

float palette_dither_offset(DitherMethod method, int x, int y, int cell, float amplitude) {
    if (!is_ordered(method) || method == DitherMethod::None) return 0.0f;
    const OrderedMatrix& m = ordered_matrix(method);
    if (m.size <= 0) return 0.0f;
    const int c = std::max(cell, 1);
    return (m.threshold(x / c, y / c) - 0.5f) * amplitude;
}

float palette_dither_amplitude(float strength, std::size_t colors) {
    return std::clamp(strength, 0.0f, 1.0f) * dither_spread(colors);
}

Vec3 palette_color(const PaletteLut& lut, DitherMethod method, float amplitude, int cell, Vec3 c, int x, int y) {
    const float o = palette_dither_offset(method, x, y, cell, amplitude);
    return palette_lut_lookup(lut, {saturate(c.x) + o, saturate(c.y) + o, saturate(c.z) + o});
}

}  // namespace fa::render
