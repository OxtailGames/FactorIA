// sprite.generate kinds "fish" (a side view, head on the left) and "ship" (a spaceship seen from above, nose up, mirrored).
#include <array>
#include <cstdlib>

#include "sprite_gen_internal.h"

namespace fa::assets_detail {

namespace {

// ---- fish ---------------------------------------------------------------------------------------------------------------------

void fish_dimensions(const SpriteInput& in, int& w, int& h) {
    w = in.i("size");
    h = std::max(10, w * 3 / 5);
}

SpriteMade make_fish(const SpriteInput& in) {
    Rng rng = sprite_rng(in.seed, "fish");
    int w = 0, h = 0;
    fish_dimensions(in, w, h);
    const int colors = in.i("colors"), steps = in.i("shades"), fins = in.i("fins"), stripes = in.i("stripes");
    std::string tail = in.s("tail");
    if (tail == "auto")
        tail = std::array<const char*, 3>{"forked", "round", "pointed"}[std::size_t(rng.range_int(0, 2))];

    SpriteMade m;
    m.grid = IndexGrid(w, h);
    RampSpec spec;
    spec.hues = sprite_hues(rng, in.i("hue"), colors);
    spec.steps = steps;
    const int first = sprite_add_ramps(m.palette, spec);
    const SpriteExtras ex = sprite_add_extras(m.palette);
    const int mid = steps / 2;
    const int body = sprite_ramp_index(m.palette, first, mid), belly = sprite_ramp_index(m.palette, first, mid + 1),
              dark = sprite_ramp_index(m.palette, first, mid - 1);
    const int fin = colors > 1 ? sprite_ramp_index(m.palette, first + 1, mid) : dark;

    const int cy = h / 2, finH = fins > 0 ? std::max(1, h / 8) : 0;
    const int hmax = std::max(1, ((h - 2) / 2 - finH) * in.i("depth") / 100);
    const int bodyLen = std::max(6, w * 68 / 100), x0 = 1, bodyEnd = x0 + bodyLen;
    constexpr int kPeduncle = 280;  // the body's height at the tail, in thousandths
    std::vector<int> hh(std::size_t(bodyLen), 0);
    for (int i = 0; i < bodyLen; ++i) {
        const int t = i * 1000 / (bodyLen - 1);
        int f;
        if (t <= 350) {
            const int u = (350 - t) * 1000 / 350;
            f = sprite_isqrt(1000 * 1000 - u * u);
        } else {
            f = 1000 - (t - 350) * (1000 - kPeduncle) / 650;
        }
        hh[std::size_t(i)] = (hmax * f + 500) / 1000;
        for (int dy = -hh[std::size_t(i)]; dy <= hh[std::size_t(i)]; ++dy)
            m.grid.set(x0 + i, cy + dy, dy > hh[std::size_t(i)] / 3 && dy > 0 ? belly : body);
    }
    // stripes: bands across the back and sides, spaced along the body
    for (int s = 0; s < stripes; ++s) {
        const int centre = bodyLen * (28 + 52 * (2 * s + 1) / (2 * stripes)) / 100 + rng.range_int(-1, 1);
        const int width = std::max(1, bodyLen / (stripes * 4));
        for (int i = std::max(0, centre - width / 2); i < std::min(bodyLen, centre - width / 2 + width); ++i)
            for (int dy = -hh[std::size_t(i)]; dy <= hh[std::size_t(i)]; ++dy) m.grid.set(x0 + i, cy + dy, dark);
    }
    // the tail
    const int tl = std::max(2, w - 1 - bodyEnd), tailH = std::max(hmax, (h - 2) / 2);
    const int ped = (hmax * kPeduncle + 500) / 1000;
    for (int dx = 0; dx < tl; ++dx) {
        const int frac = (dx + 1) * 1000 / tl;
        int th;
        if (tail == "round")
            th = ped + (tailH - ped) * sprite_isqrt(1000 * 1000 - (1000 - frac) * (1000 - frac)) / 1000;
        else if (tail == "pointed")
            th = frac <= 400 ? ped + (tailH - ped) * frac / 400
                             : tailH * (1000 - frac) / 600;  // widest at 40%, a point at the end
        else
            th = ped + (tailH - ped) * frac / 1000;
        for (int dy = -th; dy <= th; ++dy) {
            if (tail == "forked" && frac > 500 && std::abs(dy) * 1000 < th * (frac - 500) * 2 / 3)
                continue;  // the notch
            m.grid.set(bodyEnd + dx, cy + dy, fin);
        }
    }
    // fins: a dorsal one, then a smaller one underneath, then a second dorsal one near the tail
    const auto fin_on = [&](int from, int to, int height, bool top) {
        for (int i = std::max(0, from); i < std::min(bodyLen, to); ++i) {
            const int span = std::max(1, to - from);
            const int up = std::min(i - from + 1, to - i);  // a sharp rise to the middle and back
            const int rise = std::max(1, height * up * 2 / span);
            for (int k = 1; k <= std::min(height, rise); ++k)
                m.grid.set(x0 + i, top ? cy - hh[std::size_t(i)] - k : cy + hh[std::size_t(i)] + k, fin);
        }
    };
    if (fins >= 1) fin_on(bodyLen * 30 / 100, bodyLen * 70 / 100, finH, true);
    if (fins >= 2) fin_on(bodyLen * 45 / 100, bodyLen * 70 / 100, std::max(1, finH * 2 / 3), false);
    if (fins >= 3) fin_on(bodyLen * 72 / 100, bodyLen * 92 / 100, std::max(1, finH / 2), true);
    sprite_keep_component(m.grid, x0 + bodyLen / 2, cy);
    sprite_fill_holes(m.grid, body);

    std::vector<std::uint8_t> skip(m.grid.v.size(), 0);
    const int eyeI = std::max(2, bodyLen * 18 / 100), eyeX = x0 + eyeI,
              eyeY = cy - std::max(0, hh[std::size_t(eyeI)] / 3);
    if (w >= 24 && m.grid.at(eyeX - 1, eyeY) >= 0) {
        m.grid.set(eyeX - 1, eyeY, ex.white);
        skip[std::size_t(eyeY) * w + eyeX - 1] = 1;
    }
    m.grid.set(eyeX, eyeY, ex.ink);
    skip[std::size_t(eyeY) * w + eyeX] = 1;
    sprite_finish(m, in, 90, skip);
    return m;
}

// ---- ship ---------------------------------------------------------------------------------------------------------------------

void ship_dimensions(const SpriteInput& in, int& w, int& h) { w = h = in.i("size"); }

SpriteMade make_ship(const SpriteInput& in) {
    Rng rng = sprite_rng(in.seed, "ship");
    const int n = in.i("size"), colors = in.i("colors"), steps = in.i("shades"), wings = in.i("wings"),
              engines = in.i("engines");
    SpriteMade m;
    m.grid = IndexGrid(n, n);
    RampSpec spec;
    spec.hues = sprite_hues(rng, in.i("hue"), colors);
    spec.steps = steps;
    const int first = sprite_add_ramps(m.palette, spec);
    const SpriteExtras ex = sprite_add_extras(m.palette);
    const int hull = sprite_ramp_index(m.palette, first, steps / 2);
    const int wing = colors > 1 ? sprite_ramp_index(m.palette, first + 1, steps / 2)
                                : sprite_ramp_index(m.palette, first, steps / 2 - 1);
    const int glass = colors > 1 ? sprite_ramp_index(m.palette, first + 1, steps - 1)
                                 : sprite_ramp_index(m.palette, first, steps - 1);

    // Cells are drawn on the left half and copied to the right. `e` is a cell's distance from the middle: 0 on the middle column of
    // an odd picture, 1 for the two middle columns of an even one.
    const int xmax = (n - 1) / 2;
    const auto x_of = [&](int e) { return (n - 2 * e) / 2; };
    std::vector<std::uint8_t> skip(m.grid.v.size(), 0);
    const auto put = [&](int e, int y, int colour, bool keepOut) {
        const int x = x_of(e);
        if (x < 0 || x > xmax) return;
        for (const int px : {x, n - 1 - x}) {
            m.grid.set(px, y, colour);
            if (keepOut && m.grid.inside(px, y)) skip[std::size_t(y) * n + px] = 1;
        }
    };
    const int y0 = 1, L = n - 4;  // the hull's rows are y0 .. y0 + L - 1; the nozzles are on the row below
    const int hullHalf = std::max(2, n * 3 / 16), wingMax = std::max(hullHalf + 1, n / 2 - 1);
    // the hull: half-widths at the nose, a third, two thirds and the stern, as a share of hullHalf, joined by straight lines
    const int knots[4] = {rng.range_int(5, 20), rng.range_int(45, 75), rng.range_int(70, 100), rng.range_int(45, 90)};
    const auto hull_half = [&](int y) {
        const int t = (y - y0) * 300 / std::max(1, L - 1);  // 0..300: three segments of 100
        const int seg = std::min(2, t / 100), into = t - seg * 100;
        const int pct = knots[seg] + (knots[seg + 1] - knots[seg]) * into / 100;
        return std::max(n % 2 == 0 ? 1 : 0, hullHalf * pct / 100);
    };
    for (int y = y0; y < y0 + L; ++y)
        for (int e = (n % 2 == 0 ? 1 : 0); e <= hull_half(y); ++e) put(e, y, hull, false);
    // wings: swept triangles from the hull's side, a main pair, a smaller pair and one near the stern
    const int spanPct = in.i("wingSpan");
    for (int k = 0; k < wings; ++k) {
        const int ya = y0 + L * (k == 2 ? 62 : 34 + 8 * k) / 100,
                  rootLen = std::max(2, L * (k == 2 ? 20 : 34 - 8 * k) / 100), yb = ya + rootLen,
                  tip = yb + std::max(1, L * rng.range_int(5, 20) / 100);
        const int span = hullHalf + (wingMax - hullHalf) * spanPct / 100 * (k == 0 ? 100 : 70) / 100;
        for (int y = ya; y <= std::min(tip, y0 + L - 1); ++y) {
            const int edge = hull_half(y);
            const int outer = edge + (span - edge) * (y - ya) / std::max(1, tip - ya);
            const int inner = y <= yb ? edge + 1 : edge + (span - edge) * (y - yb) / std::max(1, tip - yb);
            for (int e = inner; e <= outer; ++e) put(e, y, wing, false);
        }
    }
    // the cockpit and the engines (kept out of the shading)
    if (in.b("cockpit")) {
        const int cy0 = y0 + L * 22 / 100, ch = std::max(1, L / 8), cw = std::max(0, hullHalf / 3);
        for (int y = cy0; y < cy0 + ch + 1; ++y)
            for (int e = (n % 2 == 0 ? 1 : 0); e <= cw; ++e)
                if (m.grid.at(x_of(e), y) >= 0) put(e, y, glass, true);
    }
    const int yEnd = y0 + L;
    const int positions[3][3] = {{0, -1, -1}, {hullHalf / 2, -1, -1}, {0, std::max(1, hullHalf * 2 / 3), -1}};
    for (int k = 0; k < engines; ++k) {
        int e = positions[engines - 1][k];
        if (e < 0) break;
        if (n % 2 == 0 && e == 0) e = 1;
        put(e, yEnd, ex.ink, true);
        put(e, yEnd + 1, ex.ember, true);
    }
    sprite_finish(m, in, 135, skip);
    return m;
}

}  // namespace

const SpriteFamily kFishFamily = {
    "fish",
    "A fish seen from the side, head on the left: a body whose profile is round at the head and slim at the tail, a "
    "forked, round "
    "or pointed tail, fins, stripes, a lighter belly and an eye, shaded from above. The seed draws the colours, the "
    "tail (when "
    "`tail` is auto) and where the stripes fall.",
    {sprite_int_param("size", 12, 96, 32,
                      "Width of the picture in pixels; the height is three fifths of it (at least 10)."),
     sprite_int_param("depth", 30, 100, 70, "How deep the body is, in percent of the height the picture leaves it."),
     sprite_int_param("fins", 0, 3, 2,
                      "0 none, 1 a dorsal fin, 2 adds one underneath, 3 adds a second dorsal fin near the tail."),
     sprite_enum_param("tail", {"forked", "round", "pointed", "auto"}, "auto",
                       "The tail's shape; auto lets the seed choose."),
     sprite_int_param("stripes", 0, 6, 2, "Dark bands across the body."),
     sprite_int_param("colors", 1, 2, 2,
                      "1: one colour ramp (the fins and the tail are its dark step); 2: a second ramp, half way around "
                      "the hue circle, for the fins and the tail."),
     sprite_shades_param(), sprite_hue_param(), sprite_outline_param(), sprite_shade_param()},
    &make_fish,
    &fish_dimensions};

const SpriteFamily kShipFamily = {
    "ship",
    "A spaceship seen from above, nose up and mirrored left to right: a hull whose width follows seeded control "
    "points, swept "
    "wings, a cockpit and engine nozzles with a flame, shaded from the upper left.",
    {sprite_int_param("size", 12, 64, 24, "Side of the picture in pixels (it is square)."),
     sprite_int_param("wings", 0, 3, 2,
                      "Pairs of wings: 1 the main pair, 2 adds a smaller pair, 3 adds one near the stern."),
     sprite_int_param("wingSpan", 20, 100, 60,
                      "How far the wings reach out, in percent of the room the picture leaves them."),
     sprite_int_param("engines", 1, 3, 2,
                      "Engine nozzles at the stern (1 in the middle, 2 a pair, 3 a pair and the middle)."),
     sprite_bool_param("cockpit", true, "Draw a cockpit window near the nose."),
     sprite_int_param("colors", 1, 2, 2,
                      "1: one colour ramp for hull, wings and window; 2: a second ramp, half way around the hue "
                      "circle, for the wings and the window."),
     sprite_shades_param(), sprite_hue_param(), sprite_outline_param(), sprite_shade_param()},
    &make_ship,
    &ship_dimensions};

}  // namespace fa::assets_detail
