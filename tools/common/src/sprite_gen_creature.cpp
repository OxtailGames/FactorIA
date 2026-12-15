// sprite.generate kind "creature": a pixel creature. Half of the picture is filled with noise (fa::Rng of the seed, thicker towards
// the middle), mirrored, joined to its centre, cleaned of islands and spurs, patched with a second colour, shaded, given eyes and
// outlined.
#include <cstdlib>
#include <utility>

#include "sprite_gen_internal.h"

namespace fa::assets_detail {

namespace {

void dimensions(const SpriteInput& in, int& w, int& h) { w = h = in.i("size"); }

SpriteMade make(const SpriteInput& in) {
    Rng rng = sprite_rng(in.seed, "creature");
    const int n = in.i("size"), colors = in.i("colors"), steps = in.i("shades"), density = in.i("density");
    const std::string sym = in.s("symmetry");
    const bool vertical = sym == "vertical" || sym == "both", horizontal = sym == "horizontal" || sym == "both";

    SpriteMade m;
    m.grid = IndexGrid(n, n);
    RampSpec spec;
    spec.hues = sprite_hues(rng, in.i("hue"), colors);
    spec.steps = steps;
    const int firstRamp = sprite_add_ramps(m.palette, spec);
    const SpriteExtras ex = sprite_add_extras(m.palette);
    const int base = sprite_ramp_index(m.palette, firstRamp, steps / 2);
    const int patch = colors > 1 ? sprite_ramp_index(m.palette, firstRamp + 1, steps / 2)
                                 : sprite_ramp_index(m.palette, firstRamp, steps / 2 + 1);

    // The cells that are drawn; their mirror images are copied. One cell of every group of mirrors is the canonical one.
    const int xmax = vertical ? (n - 1) / 2 : n - 2, ymax = horizontal ? (n - 1) / 2 : n - 2;
    const auto set_all = [&](int x, int y, int colour) {
        m.grid.set(x, y, colour);
        if (vertical) m.grid.set(n - 1 - x, y, colour);
        if (horizontal) m.grid.set(x, n - 1 - y, colour);
        if (vertical && horizontal) m.grid.set(n - 1 - x, n - 1 - y, colour);
    };
    const int R2 = (n - 1) * (n - 1);  // squared radius in doubled coordinates (the picture's middle is (n-1, n-1))
    for (int y = 1; y <= ymax; ++y)
        for (int x = 1; x <= xmax; ++x) {
            const int dx = 2 * x - (n - 1), dy = 2 * y - (n - 1), r2 = dx * dx + dy * dy;
            const int roll =
                rng.range_int(0, 99);  // drawn for every cell, so the picture does not depend on the others
            if (r2 >= R2) continue;
            const int weight = 100 * (R2 - r2) / R2;  // 100 in the middle, 0 at the rim
            const int pct = std::min(100, density * (30 + weight) / 100);
            const bool core = 16 * r2 < R2;
            const bool spine = (vertical && std::abs(dx) <= 2 && std::abs(dy) * 5 < 3 * (n - 1)) ||
                               (horizontal && std::abs(dy) <= 2 && std::abs(dx) * 5 < 3 * (n - 1));
            if (core || spine || roll < pct) set_all(x, y, base);
        }
    sprite_keep_component(m.grid, n / 2, n / 2);
    sprite_fill_holes(m.grid, base);
    // Spurs: a pixel that touches the body by one edge or none is cut off (judged on the picture as it was, so it stays symmetric).
    {
        std::vector<std::size_t> cut;
        for (int y = 0; y < n; ++y)
            for (int x = 0; x < n; ++x) {
                if (m.grid.at(x, y) < 0) continue;
                int touching = 0;
                for (const auto& [dx, dy] : {std::pair{1, 0}, std::pair{-1, 0}, std::pair{0, 1}, std::pair{0, -1}})
                    touching += m.grid.at(x + dx, y + dy) >= 0;
                if (touching <= 1) cut.push_back(std::size_t(y) * n + x);
            }
        for (std::size_t at : cut) m.grid.v[at] = -1;
        sprite_keep_component(m.grid, n / 2, n / 2);
    }

    // Patches: spots of the second colour, drawn on the canonical cells and copied.
    const int patches = in.i("patches");
    for (int y = 1; y <= ymax; ++y)
        for (int x = 1; x <= xmax; ++x) {
            const int roll = rng.range_int(0, 99);
            if (m.grid.at(x, y) >= 0 && roll < patches) set_all(x, y, patch);
        }

    // Eyes (kept out of the shading): a pair, or one in the middle, on the first row of the upper half that is wide enough.
    std::vector<std::uint8_t> skip(m.grid.v.size(), 0);
    const int eyes = in.i("eyes");
    if (eyes > 0) {
        int row = -1, left = 0, right = 0;
        for (int y = std::max(2, n * 3 / 8); y < n * 5 / 8 + 1 && row < 0; ++y) {
            int first = -1, last = -1;
            for (int x = 0; x < n; ++x)
                if (m.grid.at(x, y) >= 0) {
                    if (first < 0) first = x;
                    last = x;
                }
            if (first >= 0 && last - first >= 4) row = y, left = first, right = last;
        }
        if (row >= 0) {
            const auto dot = [&](int x, int y, int colour) {
                if (m.grid.at(x, y) < 0) return;
                m.grid.set(x, y, colour);
                skip[std::size_t(y) * n + x] = 1;
            };
            const bool big = n >= 20, tall = n >= 32;
            const auto eye = [&](int x, int dir) {  // x: the outer pixel of the eye, dir: +1 towards the middle
                for (int dy = 0; dy <= (tall ? 1 : 0); ++dy) {
                    if (big) dot(x, row + dy, ex.white);
                    dot(big ? x + dir : x, row + dy, ex.ink);
                }
            };
            if (eyes == 2) {
                const int x = left + std::max(1, (right - left) / 4);
                eye(x, +1);
                eye(n - 1 - x, -1);
            } else {
                const int x = (n - 1) / 2;
                eye(x, 0);
                if (n % 2 == 0) eye(x + 1, 0);
            }
        }
    }
    sprite_finish(m, in, 135, skip);
    return m;
}

}  // namespace

const SpriteFamily kCreatureFamily = {
    "creature",
    "A pixel creature drawn like the classic procedural monsters: half the picture is filled with seeded noise, "
    "thicker towards "
    "the middle, then mirrored, joined to its centre, cleaned of islands and one-pixel spurs, patched with a second "
    "colour, shaded "
    "from the upper left, given eyes and outlined. Every seed is another animal; the colours are a palette of ramps "
    "made for the "
    "picture.",
    {sprite_int_param("size", 8, 64, 16,
                      "Side of the picture in pixels (it is square); the creature fills it, with a pixel of margin for "
                      "the outline."),
     sprite_int_param(
         "density", 20, 90, 55,
         "How much of the body is filled, in percent: low gives thin spidery shapes, high gives round blobs."),
     sprite_enum_param("symmetry", {"vertical", "horizontal", "both", "none"}, "vertical",
                       "Which mirror the shape has: vertical (left and right, a creature seen from the front), "
                       "horizontal (top and bottom), both, or none."),
     sprite_int_param("colors", 1, 2, 2,
                      "1: one colour ramp (the patches are a lighter step of it); 2: a second ramp, half way around "
                      "the hue circle, for the patches."),
     sprite_shades_param(), sprite_hue_param(),
     sprite_int_param("patches", 0, 60, 15, "Share of the body in percent that takes the second colour, as spots."),
     sprite_int_param("eyes", 0, 2, 2, "0 none, 1 one eye in the middle, 2 a pair."), sprite_outline_param(),
     sprite_shade_param()},
    &make,
    &dimensions};

}  // namespace fa::assets_detail
