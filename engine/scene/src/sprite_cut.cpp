#include "fa/scene/sprite_cut.h"

#include <algorithm>
#include <string>

namespace fa {

int sprite_cut_budget(std::int32_t cutBudget) {
    if (cutBudget <= 0) return -1;
    return std::clamp(int(cutBudget), kCardCutMinBudget, kCardCutMaxBudget);
}

namespace {

// Pairs the triangles of the cut into quads: (p, q, r) and (p, r, s) are the two halves of the quad (p, q, r, s), which the GPU
// draws as exactly those two triangles. A triangle with no partner is a quad that repeats its last vertex. In the order of the
// triangles, so the result is the same every time.
std::vector<std::uint32_t> pair_triangles(const std::vector<std::uint32_t>& tri) {
    const std::size_t count = tri.size() / 3;
    std::vector<std::uint8_t> used(count, 0);
    std::vector<std::uint32_t> quads;
    quads.reserve(count * 4);
    for (std::size_t i = 0; i < count; ++i) {
        if (used[i]) continue;
        used[i] = 1;
        const std::uint32_t t[3] = {tri[i * 3], tri[i * 3 + 1], tri[i * 3 + 2]};
        bool paired = false;
        for (int k = 0; k < 3 && !paired; ++k) {
            const std::uint32_t p = t[k], q = t[(k + 1) % 3], r = t[(k + 2) % 3];
            // the shared edge is (r, p), walked the other way by the partner: (p, r, s)
            for (std::size_t j = i + 1; j < count && !paired; ++j) {
                if (used[j]) continue;
                for (int m = 0; m < 3; ++m) {
                    if (tri[j * 3 + std::size_t(m)] != p || tri[j * 3 + std::size_t((m + 1) % 3)] != r) continue;
                    const std::uint32_t s = tri[j * 3 + std::size_t((m + 2) % 3)];
                    quads.insert(quads.end(), {p, q, r, s});
                    used[j] = 1;
                    paired = true;
                    break;
                }
            }
        }
        if (!paired) quads.insert(quads.end(), {t[0], t[1], t[2], t[2]});
    }
    return quads;
}

}  // namespace

Result<SpriteCutShape> cut_sprite(const std::uint8_t* alpha, int width, int height, int x, int y, int w, int h,
                                  int budget, int margin) {
    if (!alpha || width <= 0 || height <= 0)
        return make_error("sprite cut: the picture is empty.",
                          "Give the alpha plane of a picture of at least one texel.");
    if (x < 0 || y < 0 || w <= 0 || h <= 0 || x > width - w || y > height - h)
        return make_error("sprite cut: the rectangle [" + std::to_string(x) + ", " + std::to_string(y) + ", " +
                              std::to_string(w) + ", " + std::to_string(h) + "] is not inside the " +
                              std::to_string(width) + " x " + std::to_string(height) + " picture.",
                          "Cut a region that lies inside the texture.");
    if (budget < kCardCutMinBudget || budget > kCardCutMaxBudget)
        return make_error("sprite cut: budget " + std::to_string(budget) + " is outside " +
                              std::to_string(kCardCutMinBudget) + ".." + std::to_string(kCardCutMaxBudget) + ".",
                          "Use Sprite.cutBudget 4..256 (12 to 32 suits most sprites).");
    if (margin < 0 || margin > 8)
        return make_error("sprite cut: margin " + std::to_string(margin) + " is outside 0..8.", "Use 1 or 2 texels.");
    if (width > kCardCutMaxSide || height > kCardCutMaxSide)
        return make_error("sprite cut: the picture is " + std::to_string(width) + " x " + std::to_string(height) +
                              " texels, more than " + std::to_string(kCardCutMaxSide) + " on a side.",
                          "A sprite sheet this big keeps its quads.");

    // The rectangle's alpha, grown by `margin` texels (a square window: the filtering reads a texel's neighbours in both axes), as a
    // picture with texels of alpha 255 where a pixel could show something. Two passes of a running maximum, rows then columns.
    const std::size_t rw = std::size_t(w), rh = std::size_t(h);
    const int top = std::max(y - margin, 0), bottom = std::min(y + h + margin, height);
    const std::size_t rows = std::size_t(bottom - top);
    std::vector<std::uint8_t> horizontal(rw * rows, 0);
    for (std::size_t j = 0; j < rows; ++j) {
        const std::uint8_t* src = alpha + std::size_t(top + int(j)) * std::size_t(width);
        for (std::size_t i = 0; i < rw; ++i) {
            const int lo = std::max(x + int(i) - margin, 0), hi = std::min(x + int(i) + margin, width - 1);
            std::uint8_t seen = 0;
            for (int k = lo; k <= hi && !seen; ++k) seen = src[k] > 0 ? 1 : 0;
            horizontal[j * rw + i] = seen;
        }
    }
    std::vector<std::uint8_t> rgba(rw * rh * 4, 0);
    std::int64_t visible = 0;
    for (std::size_t j = 0; j < rh; ++j)
        for (std::size_t i = 0; i < rw; ++i) {
            const int lo = std::max(y + int(j) - margin, 0) - top, hi = std::min(y + int(j) + margin, height - 1) - top;
            std::uint8_t seen = 0;
            for (int k = lo; k <= hi && !seen; ++k) seen = horizontal[std::size_t(k) * rw + i];
            if (!seen) continue;
            rgba[(j * rw + i) * 4 + 3] = 255;
            ++visible;
        }
    SpriteCutShape shape;
    if (visible == 0) {
        shape.transparent =
            true;  // nothing to show: the sprite draws nothing, as the quad would draw only transparent texels
        return shape;
    }

    CardCutParams params;
    params.alpha = 128;
    params.budget = budget;
    params.strips = 1;
    auto cut = cut_card(rgba.data(), w, h, params);
    if (!cut.ok()) return cut.error();
    if (cut->empty()) return shape;
    const double quadArea = double(w) * double(h);
    const double saved = (quadArea - cut->areaTexels) / quadArea;
    if (saved * 100.0 < double(kSpriteCutMinSavedPercent)) return shape;

    shape.savedFraction = saved;
    shape.positions.reserve(cut->positions.size());
    for (std::size_t k = 0; k < cut->vertex_count(); ++k) {
        shape.positions.push_back(std::clamp(cut->positions[k * 2] / float(w), 0.0f, 1.0f));
        shape.positions.push_back(std::clamp(cut->positions[k * 2 + 1] / float(h), 0.0f, 1.0f));
    }
    shape.quads = pair_triangles(cut->indices);
    return shape;
}

}  // namespace fa
