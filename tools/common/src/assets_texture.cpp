// assets.generate_texture: procedural material textures (paper, parchment, wood, planks, leather, fabric, stone, noise,
// gradients, vignettes) written as PNG, offline: no provider, no key, no cost. The picture is a pure function of the
// arguments: every random choice comes from an integer hash of (cell, seed), never from the clock or rand().
//
// Every preset builds a height field and an albedo, shades the albedo with the height (a light from the upper left, so the
// grooves and bumps read), and optionally turns the same height field into a tangent-space normal map. With `tileable` all
// the noise wraps around the image (integer cell counts, wrapped lattice) and so does the shading, so the picture repeats
// without a seam.
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <format>
#include <string>
#include <vector>

#include "assets_internal.h"
#include "fa/core/asset_manifest.h"
#include "fa/core/image_tools.h"
#include "fa/core/strings.h"
#include "fa/tooling/asset_import.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

using u32 = std::uint32_t;
constexpr double kPi = 3.14159265358979323846;
constexpr int kMaxSide = 2048;

// ---- hashing and noise ------------------------------------------------------------------------------------------

u32 mix_bits(u32 h) {
    h ^= h >> 16;
    h *= 0x7feb352du;
    h ^= h >> 15;
    h *= 0x846ca68bu;
    h ^= h >> 16;
    return h;
}
u32 hash3(int x, int y, u32 seed) { return mix_bits(u32(x) * 0x9E3779B1u ^ mix_bits(u32(y) * 0x85EBCA77u + seed)); }
double unit(u32 h) { return double(h >> 8) * (1.0 / 16777216.0); }  // [0, 1)
double rand01(int x, int y, u32 seed) { return unit(hash3(x, y, seed)); }
int wrap_cell(int i, int period) { return period > 0 ? ((i % period) + period) % period : i; }

double clamp01(double v) { return std::clamp(v, 0.0, 1.0); }
double lerp(double a, double b, double t) { return a + (b - a) * t; }
double smoothstep(double e0, double e1, double x) {
    if (e0 == e1) return x < e0 ? 0.0 : 1.0;
    const double t = clamp01((x - e0) / (e1 - e0));
    return t * t * (3.0 - 2.0 * t);
}
double fade(double t) { return t * t * t * (t * (t * 6.0 - 15.0) + 10.0); }

// Gradient (Perlin) noise in about [-1, 1]. x and y count lattice cells; a period > 0 wraps the lattice, so the noise repeats
// every `period` cells.
double gnoise(double x, double y, int px, int py, u32 seed) {
    static const double kGrad[8][2] = {{1, 0},
                                       {-1, 0},
                                       {0, 1},
                                       {0, -1},
                                       {0.70710678, 0.70710678},
                                       {-0.70710678, 0.70710678},
                                       {0.70710678, -0.70710678},
                                       {-0.70710678, -0.70710678}};
    const double fx0 = std::floor(x), fy0 = std::floor(y);
    const int x0 = int(fx0), y0 = int(fy0);
    const double fx = x - fx0, fy = y - fy0;
    auto corner = [&](int ix, int iy, double dx, double dy) {
        const u32 h = hash3(wrap_cell(ix, px), wrap_cell(iy, py), seed) & 7u;
        return kGrad[h][0] * dx + kGrad[h][1] * dy;
    };
    const double u = fade(fx), v = fade(fy);
    const double a = lerp(corner(x0, y0, fx, fy), corner(x0 + 1, y0, fx - 1, fy), u);
    const double b = lerp(corner(x0, y0 + 1, fx, fy - 1), corner(x0 + 1, y0 + 1, fx - 1, fy - 1), u);
    return lerp(a, b, v) * 1.4142;
}

// Value noise in [0, 1].
double vnoise(double x, double y, int px, int py, u32 seed) {
    const double fx0 = std::floor(x), fy0 = std::floor(y);
    const int x0 = int(fx0), y0 = int(fy0);
    const double u = smoothstep(0, 1, x - fx0), v = smoothstep(0, 1, y - fy0);
    auto at = [&](int ix, int iy) { return rand01(wrap_cell(ix, px), wrap_cell(iy, py), seed); };
    return lerp(lerp(at(x0, y0), at(x0 + 1, y0), u), lerp(at(x0, y0 + 1), at(x0 + 1, y0 + 1), u), v);
}

// How many lattice cells a layer has across the image.
struct Cells {
    int x = 1, y = 1;
};

struct Grid {
    int w = 0, h = 0;
    bool tile = false;
    u32 seed = 0;
    // Cells of a feature about `perShortSide` times across the shorter side (or `px` pixels wide).
    Cells per_short(double perShortSide) const {
        const double s = std::min(w, h);
        return {std::max(1, int(std::lround(perShortSide * w / s))),
                std::max(1, int(std::lround(perShortSide * h / s)))};
    }
    Cells per_px(double px, double pxY = 0) const {
        if (pxY <= 0) pxY = px;
        return {std::max(1, int(std::lround(w / px))), std::max(1, int(std::lround(h / pxY)))};
    }
};

// Fractal gradient noise at the unit-square point (u, v), in about [-1, 1]. Each octave doubles the cell count, so the lattice
// of every octave still divides the image evenly and wraps. `gain` is the amplitude ratio between octaves.
double fbm(const Grid& g, double u, double v, Cells base, int octaves, double gain, u32 salt) {
    double sum = 0, amp = 1, norm = 0;
    int cx = base.x, cy = base.y;
    for (int o = 0; o < octaves; ++o) {
        sum += amp * gnoise(u * cx, v * cy, g.tile ? cx : 0, g.tile ? cy : 0, g.seed + salt * 977u + u32(o) * 131u);
        norm += amp;
        amp *= gain;
        cx *= 2;
        cy *= 2;
    }
    return sum / norm;
}

// Cellular (Worley) noise: the distances to the nearest and second nearest feature point, in cell units, and the nearest
// cell's id (a hash that is the same for the same wrapped cell).
struct Worley {
    double f1 = 9, f2 = 9;
    double edge = 9;  // distance to the border between the two nearest cells (the bisector), in the same units
    u32 id = 0;
};
Worley worley(const Grid& g, double u, double v, Cells c, double jitter, u32 salt) {
    const double x = u * c.x, y = v * c.y;
    const int ix = int(std::floor(x)), iy = int(std::floor(y));
    const double sx = double(g.w) / c.x, sy = double(g.h) / c.y, ref = std::min(sx, sy);
    Worley best;
    double p1x = 0, p1y = 0, p2x = 0, p2y = 0;
    const u32 seed = g.seed + salt * 7919u;
    for (int dy = -2; dy <= 2; ++dy) {
        for (int dx = -2; dx <= 2; ++dx) {
            const int cx = ix + dx, cy = iy + dy;
            const int wx = g.tile ? wrap_cell(cx, c.x) : cx, wy = g.tile ? wrap_cell(cy, c.y) : cy;
            const u32 hh = hash3(wx, wy, seed);
            const double fx = cx + 0.5 + (unit(hh) - 0.5) * jitter,
                         fy = cy + 0.5 + (unit(mix_bits(hh ^ 0x68bc21ebu)) - 0.5) * jitter;
            const double ddx = (fx - x) * sx / ref, ddy = (fy - y) * sy / ref;
            const double d = std::sqrt(ddx * ddx + ddy * ddy);
            if (d < best.f1) {
                best.f2 = best.f1;
                p2x = p1x;
                p2y = p1y;
                best.f1 = d;
                p1x = ddx;
                p1y = ddy;
                best.id = hh;
            } else if (d < best.f2) {
                best.f2 = d;
                p2x = ddx;
                p2y = ddy;
            }
        }
    }
    const double sep = std::sqrt((p2x - p1x) * (p2x - p1x) + (p2y - p1y) * (p2y - p1y));
    best.edge = sep > 1e-9 ? (best.f2 * best.f2 - best.f1 * best.f1) / (2.0 * sep) : 0.0;
    return best;
}

// ---- the canvas -----------------------------------------------------------------------------------------------------

struct Rgb {
    double r = 0, g = 0, b = 0, a = 1;
};
Rgb mix(const Rgb& p, const Rgb& q, double t) {
    return {lerp(p.r, q.r, t), lerp(p.g, q.g, t), lerp(p.b, q.b, t), lerp(p.a, q.a, t)};
}
Rgb scaled(const Rgb& p, double k) { return {p.r * k, p.g * k, p.b * k, p.a}; }
Rgb from_color(const Color& c) { return {c.r, c.g, c.b, c.a}; }

struct Canvas {
    int w = 0, h = 0;
    bool tile = false;
    std::vector<Rgb> px;
    std::vector<double> height;  // 0..1, drives the shading and the normal map
    Canvas(int w_, int h_, bool tile_)
        : w(w_), h(h_), tile(tile_), px(std::size_t(w_) * h_), height(std::size_t(w_) * h_, 0.5) {}
    std::size_t at(int x, int y) const { return std::size_t(y) * w + x; }
    double h_at(int x, int y) const {  // height with wrap (tileable) or clamp
        if (tile) {
            x = wrap_cell(x, w);
            y = wrap_cell(y, h);
        } else {
            x = std::clamp(x, 0, w - 1);
            y = std::clamp(y, 0, h - 1);
        }
        return height[at(x, y)];
    }
};

// Height slope per pixel, scaled so a given strength looks the same at every resolution (512 px is the reference).
void slope(const Canvas& c, int x, int y, double& dx, double& dy) {
    const double k = std::min(c.w, c.h) / 512.0;
    dx = (c.h_at(x + 1, y) - c.h_at(x - 1, y)) * 0.5 * k;
    dy = (c.h_at(x, y + 1) - c.h_at(x, y - 1)) * 0.5 * k;
}

// Light from the upper left: a slope rising towards the lower right faces the light.
void shade_by_height(Canvas& c, double strength) {
    if (strength <= 0) return;
    for (int y = 0; y < c.h; ++y) {
        for (int x = 0; x < c.w; ++x) {
            double dx, dy;
            slope(c, x, y, dx, dy);
            const double s = std::clamp(1.0 + strength * (dx + dy) * 0.75, 0.2, 1.8);
            Rgb& p = c.px[c.at(x, y)];
            p.r = p.r * s;
            p.g = p.g * s;
            p.b = p.b * s;
        }
    }
}

// A thin soft line of `weight` added to a float buffer, with wrap-around for tileable textures.
struct FibreBuffer {
    int w, h;
    bool tile;
    std::vector<double> v;
    FibreBuffer(int w_, int h_, bool tile_) : w(w_), h(h_), tile(tile_), v(std::size_t(w_) * h_, 0.0) {}
    void splat(double x, double y, double weight) {
        const double fx = std::floor(x), fy = std::floor(y), tx = x - fx, ty = y - fy;
        auto add = [&](int ix, int iy, double wgt) {
            if (tile) {
                ix = wrap_cell(ix, w);
                iy = wrap_cell(iy, h);
            } else if (ix < 0 || iy < 0 || ix >= w || iy >= h) {
                return;
            }
            v[std::size_t(iy) * w + ix] += wgt;
        };
        add(int(fx), int(fy), weight * (1 - tx) * (1 - ty));
        add(int(fx) + 1, int(fy), weight * tx * (1 - ty));
        add(int(fx), int(fy) + 1, weight * (1 - tx) * ty);
        add(int(fx) + 1, int(fy) + 1, weight * tx * ty);
    }
};

// Short wavy strands, like the fibres of paper: `count` strands of about `length` pixels at random angles.
void scatter_fibres(FibreBuffer& buf, u32 seed, int count, double length, double weight, double curl) {
    for (int i = 0; i < count; ++i) {
        const u32 hh = hash3(i, 17, seed);
        double x = unit(hh) * buf.w, y = unit(mix_bits(hh ^ 0xa511e9b3u)) * buf.h;
        double angle = unit(mix_bits(hh ^ 0x63d83595u)) * kPi * 2;
        const double len = length * (0.5 + unit(mix_bits(hh ^ 0x1b873593u)));
        for (double s = 0; s < len; s += 0.6) {
            buf.splat(x, y, weight);
            angle += (unit(hash3(i, int(s * 4), seed ^ 0x5bd1e995u)) - 0.5) * curl;
            x += std::cos(angle) * 0.6;
            y += std::sin(angle) * 0.6;
        }
    }
}

// ---- the presets ----------------------------------------------------------------------------------------------------

struct Params {
    int w = 512, h = 512;
    u32 seed = 0;
    Rgb base, accent;
    double scale = 1, rough = 0.5, vignette = -1, vignetteWidth = 0.035, angle = 0;
    bool tile = false;
    // planks only
    int plankCount = 0;         // boards across the picture's height; 0 = derived from `scale`
    double plankLength = 1.0;   // board length as a fraction of the picture's width; 0 = full width, no butt joints
    double gapWidth = 0.015;    // gap between boards as a fraction of a board's width
    double gapDarkness = 0.55;  // 0 = no darkening in the gaps, 1 = as dark as the accent allows
    // brick, tiles, cobble, concrete, metal, dirt (the level presets)
    int courses = 0;         // rows of bricks, tiles or plates from top to bottom; 0 = derived from `scale`
    double jointWidth = -1;  // mortar, grout, seam or gap, as a fraction of a course; < 0 = the preset's own
    int bond = 0;            // brick: index into kBonds
    int pattern = 0;         // tiles: index into kPatterns
    int finish = 0;          // metal: index into kFinishes
    int panels = 0;          // concrete: formwork panels across the short side; 0 = none
};

const std::vector<std::string> kBonds = {"running", "stack", "flemish"};
const std::vector<std::string> kPatterns = {"square", "hex", "herringbone"};
const std::vector<std::string> kFinishes = {"plates", "brushed", "tread"};

struct Preset {
    const char* name;
    const char* what;     // one line for the description of the command
    const char* palette;  // default colours, for the description
    Rgb base, accent;
    double vignette;  // default edge darkening (0 = none)
    bool canTile;
    bool textured;  // has its own grain; the smooth presets get a dither so they do not band
    void (*draw)(Canvas&, const Params&, const Grid&);
};

Rgb hex(u32 rgb) { return {((rgb >> 16) & 0xff) / 255.0, ((rgb >> 8) & 0xff) / 255.0, (rgb & 0xff) / 255.0, 1.0}; }

// The height, in 0..1, is stored for shading; the albedo is written by each preset.

void draw_paper(Canvas& c, const Params& p, const Grid& g) {
    FibreBuffer fibres(c.w, c.h, c.tile);
    const double area = double(c.w) * c.h / (512.0 * 512.0);
    scatter_fibres(fibres, p.seed + 11u, int(1400 * area), 9.0, 0.10, 1.2);
    FibreBuffer light(c.w, c.h, c.tile);
    scatter_fibres(light, p.seed + 12u, int(700 * area), 10.0, 0.07, 1.0);
    const Cells mottleCells = g.per_short(3.0 / p.scale), blotchCells = g.per_short(9.0 / p.scale),
                toothCells = g.per_px(2.2);
    const double amount = 0.35 + 0.65 * p.rough;
    for (int y = 0; y < c.h; ++y) {
        for (int x = 0; x < c.w; ++x) {
            const double u = (x + 0.5) / c.w, v = (y + 0.5) / c.h;
            const double mottle = fbm(g, u, v, mottleCells, 4, 0.5, 1) * 0.5 + 0.5;
            const double blotch = fbm(g, u, v, blotchCells, 3, 0.5, 2);
            const double tooth = fbm(g, u, v, toothCells, 2, 0.6, 3);
            const double f = fibres.v[c.at(x, y)], l = light.v[c.at(x, y)];
            const double t = clamp01((mottle - 0.5) * 0.9 * amount + 0.25 + blotch * 0.12 * amount + f * 1.1 * amount);
            Rgb col = mix(p.base, p.accent, t * 0.55);
            col = scaled(col, 1.0 + (tooth * 0.035 + l * 0.9) * amount);
            c.px[c.at(x, y)] = col;
            c.height[c.at(x, y)] = 0.5 + tooth * 0.18 + (f - l) * 0.5;
        }
    }
    shade_by_height(c, 0.55 + 0.6 * p.rough);
}

void draw_parchment(Canvas& c, const Params& p, const Grid& g) {
    FibreBuffer fibres(c.w, c.h, c.tile);
    const double area = double(c.w) * c.h / (512.0 * 512.0);
    scatter_fibres(fibres, p.seed + 21u, int(1000 * area), 10.0, 0.10, 1.4);
    const Cells stainCells = g.per_short(2.4 / p.scale), mottleCells = g.per_short(10.0 / p.scale),
                creaseCells = g.per_short(5.0 / p.scale), toothCells = g.per_px(2.0);
    const double amount = 0.4 + 0.6 * p.rough;
    for (int y = 0; y < c.h; ++y) {
        for (int x = 0; x < c.w; ++x) {
            const double u = (x + 0.5) / c.w, v = (y + 0.5) / c.h;
            // warm stains: big soft blotches of the darker colour
            const double stain = fbm(g, u, v, stainCells, 5, 0.55, 1) * 0.5 + 0.5;
            const double blot = smoothstep(0.30, 0.85, stain);
            const double mottle = fbm(g, u, v, mottleCells, 4, 0.5, 2);
            // creases: thin dark lines where a noise crosses zero
            const double warpU = u + 0.02 * fbm(g, u, v, creaseCells, 2, 0.5, 4),
                         warpV = v + 0.02 * fbm(g, u, v, creaseCells, 2, 0.5, 5);
            const double ridge = std::abs(fbm(g, warpU, warpV, creaseCells, 3, 0.5, 6));
            const double crease = 1.0 - smoothstep(0.0, 0.022, ridge);
            const double tooth = fbm(g, u, v, toothCells, 2, 0.6, 3);
            const double f = fibres.v[c.at(x, y)];
            double t = 0.10 + blot * 0.65 * amount + mottle * 0.10 * amount + crease * 0.12 * amount + f * 0.8;
            Rgb col = mix(p.base, p.accent, clamp01(t) * 0.80);
            col = scaled(col, 1.0 + tooth * 0.03);
            c.px[c.at(x, y)] = col;
            c.height[c.at(x, y)] = 0.5 + tooth * 0.12 - crease * 0.16 + mottle * 0.1;
        }
    }
    shade_by_height(c, 0.9);
}

void draw_wood(Canvas& c, const Params& p, const Grid& g) {
    const int rings = std::max(3, int(std::lround(16.0 / p.scale)));
    const Cells warpCells = {std::max(1, int(std::lround(2.0 / p.scale))),
                             std::max(1, int(std::lround(5.0 / p.scale)))};
    const Cells swayCells = {1, std::max(1, int(std::lround(2.0 / p.scale)))};
    const Cells streakCells = {std::max(1, int(std::lround(4.0 / p.scale))), std::max(1, int(std::lround(c.h / 2.0)))};
    const Cells poreCells = {std::max(1, int(std::lround(c.w / (10.0 * p.scale)))),
                             std::max(1, int(std::lround(c.h / 1.6)))};
    const Cells tintCells = g.per_short(1.5 / p.scale);
    const Cells widthCells = {1, std::max(1, int(std::lround(3.0 / p.scale)))};
    const double amount = 0.4 + 0.6 * p.rough;
    for (int y = 0; y < c.h; ++y) {
        for (int x = 0; x < c.w; ++x) {
            const double u = (x + 0.5) / c.w, v = (y + 0.5) / c.h;
            const double sway = fbm(g, u, v, swayCells, 2, 0.5, 7);
            const double warp = fbm(g, u, v, warpCells, 4, 0.55, 1);
            const double t = v * rings + sway * (0.9 + 1.4 * amount) + warp * (0.25 + 0.7 * amount);
            const double f = t - std::floor(t);
            // early wood fades slowly into a thin dark late-wood band that stops abruptly at the next ring
            const double late = std::pow(f, 3.2);
            const double ringContrast = 0.7 + 0.5 * (fbm(g, u, v, widthCells, 2, 0.5, 8));
            const double streak = fbm(g, u, v, streakCells, 3, 0.6, 2) * 0.5 + 0.5;
            const double pore = vnoise(u * poreCells.x, v * poreCells.y, c.tile ? poreCells.x : 0,
                                       c.tile ? poreCells.y : 0, g.seed + 9u);
            const double tint = fbm(g, u, v, tintCells, 3, 0.5, 4);
            const double poreDark = smoothstep(0.80, 0.95, pore);
            const double hair = std::pow(0.5 + 0.5 * std::sin((t * 3.7 + streak * 3.0) * kPi * 2), 8.0);
            double tone = 0.12 + hair * 0.22 * amount + late * 0.55 * ringContrast + (streak - 0.5) * 0.40 * amount +
                          tint * 0.10 - poreDark * 0.20 * amount;
            Rgb col = mix(p.base, p.accent, clamp01(tone));
            col = scaled(col, 1.0 + tint * 0.08 * amount);
            c.px[c.at(x, y)] = col;
            c.height[c.at(x, y)] = 0.5 + (streak - 0.5) * 0.30 - late * 0.12 * ringContrast - poreDark * 0.25;
        }
    }
    shade_by_height(c, 0.8);
}

void draw_planks(Canvas& c, const Params& p, const Grid& g) {
    const int rows = p.plankCount > 0 ? p.plankCount : std::max(2, int(std::lround(6.0 / p.scale)));
    const double ph = double(c.h) / rows;
    const double gap = std::max(1.0, ph * p.gapWidth), bevel = std::max(1.5, ph * 0.04 + gap * 0.5);
    // plankLength 0: every board runs from side to side and has no butt joint; otherwise `segs` boards fill a row
    const bool joined = p.plankLength > 0;
    const int segs = joined ? std::max(1, int(std::lround(1.0 / p.plankLength))) : 1;
    const Cells warpCells = {std::max(1, segs), std::max(1, rows * 3)};
    const Cells streakCells = {std::max(1, segs * 2), std::max(1, int(std::lround(c.h / 2.2)))};
    const double amount = 0.4 + 0.6 * p.rough;
    // joints of each row: `segs` boundaries around the row (the row wraps), jittered, from a per-row offset
    std::vector<std::vector<double>> joints(rows, std::vector<double>(segs));
    for (int r = 0; r < rows; ++r) {
        const double off = rand01(r, 3, p.seed + 31u) * c.w;
        for (int k = 0; joined && k < segs; ++k) {
            joints[r][k] = std::fmod(
                off + (k + (rand01(r, k + 100, p.seed + 32u) - 0.5) * 0.45) * (double(c.w) / segs) + c.w, double(c.w));
        }
        std::sort(joints[r].begin(), joints[r].end());
        if (!joined) joints[r][0] = 0;
    }
    for (int y = 0; y < c.h; ++y) {
        const int r = std::min(rows - 1, int(y / ph));
        const double local = y + 0.5 - r * ph;            // pixels from the top of the plank
        const double edge = std::min(local, ph - local);  // pixels from the nearest long edge
        for (int x = 0; x < c.w; ++x) {
            const std::vector<double>& js = joints[r];
            // the plank is the interval between two joints (the last one wraps to the first)
            int seg = int(js.size()) - 1;
            for (int k = 0; k < int(js.size()); ++k) {
                if (x + 0.5 >= js[k])
                    seg = k;
                else
                    break;
            }
            const double start = js[seg], endp = js[(seg + 1) % js.size()];
            double dStart = x + 0.5 - start;
            if (dStart < 0) dStart += c.w;
            double dEnd = endp - (x + 0.5);
            if (dEnd <= 0) dEnd += c.w;
            const double jointEdge = joined ? std::min(dStart, dEnd) : 1e9;
            const double edgeD = std::min(edge, jointEdge);
            const u32 pid = hash3(r, seg, p.seed + 33u);
            const double tone = 0.80 + 0.40 * unit(pid), shift = unit(mix_bits(pid ^ 0x2545f491u)) * 40.0;
            const double u = (x + 0.5) / c.w, v = (y + 0.5) / c.h;
            const double warp = fbm(g, u, v + shift, warpCells, 3, 0.55, 1);
            const double lv = local / ph;
            const double t = lv * (2.0 + 2.0 * unit(mix_bits(pid ^ 0x9e3779b9u))) + warp * (0.7 + 1.4 * amount) + shift;
            const double f = t - std::floor(t);
            const double ring = 0.6 * std::pow(f, 2.3) + 0.4 * (0.5 + 0.5 * std::sin(f * kPi * 2 - kPi / 2));
            const double streak = fbm(g, u + shift, v, streakCells, 3, 0.6, 2) * 0.5 + 0.5;
            double toneMix = 0.12 + ring * 0.50 + (streak - 0.5) * 0.5 * amount;
            Rgb col = scaled(mix(p.base, p.accent, clamp01(toneMix)), tone);
            double hgt = 0.5 + (streak - 0.5) * 0.15 - ring * 0.08;
            // the gaps between boards are dark, with a rounded edge on each board
            const double inBoard = smoothstep(gap * 0.5, gap * 0.5 + bevel, edgeD);
            const double gapDark = 1.0 - smoothstep(gap * 0.4, gap * 1.4, edgeD);
            col = mix(col, scaled(p.accent, 0.30), gapDark * p.gapDarkness);
            col = scaled(col, 1.0 - (0.14 * p.gapDarkness + 0.04) * (1.0 - inBoard));
            hgt = hgt * 0.25 + inBoard * 0.75;
            c.px[c.at(x, y)] = col;
            c.height[c.at(x, y)] = hgt;
        }
    }
    shade_by_height(c, 1.2);
}

void draw_leather(Canvas& c, const Params& p, const Grid& g) {
    const Cells grainCells = g.per_short(20.0 / p.scale), fineCells = g.per_short(60.0 / p.scale),
                warpCells = g.per_short(6.0 / p.scale), wearCells = g.per_short(3.0 / p.scale),
                wrinkleCells = g.per_short(8.0 / p.scale);
    const double amount = 0.4 + 0.6 * p.rough;
    for (int y = 0; y < c.h; ++y) {
        for (int x = 0; x < c.w; ++x) {
            const double u = (x + 0.5) / c.w, v = (y + 0.5) / c.h;
            const double wu = u + 0.012 * fbm(g, u, v, warpCells, 2, 0.5, 1),
                         wv = v + 0.012 * fbm(g, u, v, warpCells, 2, 0.5, 2);
            const Worley a = worley(g, wu, wv, grainCells, 0.95, 1);
            const Worley b = worley(g, wu, wv, fineCells, 0.9, 2);
            // pebbles: domed plateaus separated by narrow creases
            const double groove = smoothstep(0.0, 0.10 + 0.10 * (1.0 - amount), a.edge);
            const double dome = 1.0 - clamp01(a.f1 * 0.9);
            const double peb = groove * (0.55 + 0.45 * dome);
            const double fine = smoothstep(0.0, 0.12, b.edge);
            const double wr = std::abs(fbm(g, u, v, wrinkleCells, 3, 0.5, 3));
            const double wrinkle = 1.0 - smoothstep(0.0, 0.05, wr);
            const double wear = fbm(g, u, v, wearCells, 4, 0.55, 4) * 0.5 + 0.5;
            const double cellTone = unit(a.id) - 0.5;
            const double h = peb * 0.7 + fine * 0.10 - wrinkle * 0.18 * amount;
            double lightT = 0.50 + (wear - 0.5) * 0.9 + cellTone * 0.10 * amount;
            Rgb col = scaled(mix(scaled(p.base, 0.82), scaled(p.base, 1.12), clamp01(lightT)), 0.85 + 0.25 * peb);
            col = mix(scaled(p.accent, 0.75), col, 0.55 + 0.45 * groove);
            c.px[c.at(x, y)] = col;
            c.height[c.at(x, y)] = h;
        }
    }
    shade_by_height(c, 1.3 + 0.6 * amount);
    // a soft sheen on the bumps that face the light
    for (int y = 0; y < c.h; ++y) {
        for (int x = 0; x < c.w; ++x) {
            double dx, dy;
            slope(c, x, y, dx, dy);
            const double sheen = std::pow(clamp01((dx + dy) * 1.2), 1.6) * 0.18;
            Rgb& px = c.px[c.at(x, y)];
            px.r += sheen * px.r;
            px.g += sheen * px.g;
            px.b += sheen * px.b;
        }
    }
}

// How a woven preset differs from another: the number of threads across the short side at scale 1, how uneven the weave, the
// threads' tones and the slubs are (all 1 for fabric), and how deep the relief is shaded.
struct Weave {
    double threads = 52.0, unevenness = 1.0, toneSpread = 1.0, slubs = 1.0, relief = 1.0;
};

void draw_weave(Canvas& c, const Params& p, const Grid& g, const Weave& wv) {
    const double s = std::min(c.w, c.h);
    // thread counts are even so the over-under pattern repeats at the edge of a tileable image
    auto even = [](double v) { return std::max(2, int(std::lround(v / 2.0)) * 2); };
    const int tx = even(wv.threads / p.scale * c.w / s), ty = even(wv.threads / p.scale * c.h / s);
    const Cells warpCells = g.per_short(5.0 / p.scale), fibreCellsA = {tx * 3, ty / 2 > 0 ? ty / 2 : 1},
                fibreCellsB = {tx / 2 > 0 ? tx / 2 : 1, ty * 3};
    const Cells mottleCells = g.per_short(2.5 / p.scale);
    const double amount = 0.3 + 0.7 * p.rough;
    // A thread a few pixels wide sampled once per pixel beats against the pixel grid (a plaid of big light and dark blocks): the
    // weave itself is averaged over n x n samples per pixel when a thread is narrower than ~5 pixels.
    const double pitch = std::min(double(c.w) / tx, double(c.h) / ty);
    const int n = std::clamp(int(std::ceil(5.0 / std::max(pitch, 0.25))), 1, 4);
    for (int y = 0; y < c.h; ++y) {
        for (int x = 0; x < c.w; ++x) {
            const double u = (x + 0.5) / c.w, v = (y + 0.5) / c.h;
            // the weave is a little uneven: the grid is pushed around by a slow noise
            const double warpX = 0.16 * wv.unevenness * amount * fbm(g, u, v, warpCells, 2, 0.5, 1),
                         warpY = 0.16 * wv.unevenness * amount * fbm(g, u, v, warpCells, 2, 0.5, 2);
            const double fib0 = fbm(g, u, v, fibreCellsA, 2, 0.5, 3), fib1 = fbm(g, u, v, fibreCellsB, 2, 0.5, 4);
            const double mottle = fbm(g, u, v, mottleCells, 3, 0.5, 5);
            Rgb sum{0, 0, 0, 0};
            double hsum = 0;
            for (int sy = 0; sy < n; ++sy) {
                for (int sx = 0; sx < n; ++sx) {
                    const double su = (x + (sx + 0.5) / n) / c.w, sv = (y + (sy + 0.5) / n) / c.h;
                    const double wx = su * tx + warpX, wy = sv * ty + warpY;
                    const int i = int(std::floor(wx)), j = int(std::floor(wy));
                    const double fx = wx - i, fy = wy - j;
                    const int ci = wrap_cell(i, tx), cj = wrap_cell(j, ty);
                    const bool vertical = ((ci + cj) & 1) == 0;  // which thread is on top in this crossing
                    const double across = vertical ? fx : fy, along = vertical ? fy : fx;
                    const int threadId = vertical ? ci : cj;
                    const u32 th = hash3(threadId, vertical ? 1 : 2, p.seed + 41u);
                    const u32 crossing =
                        hash3(ci, cj, p.seed + 43u);  // a different value at every crossing: no period in the slubs
                    const double profile = std::pow(std::sin(kPi * across), 0.75);
                    const double taper = 0.60 + 0.40 * std::pow(std::sin(kPi * along), 0.8);
                    const double slub = 1.0 - 0.12 * wv.slubs * (0.5 + unit(crossing)) *
                                                  (0.5 - 0.5 * std::sin(along * 2 * kPi + unit(th) * 6.0));
                    const double hgt = profile * taper * slub;
                    const double fib = vertical ? fib0 : fib1;
                    const double tint = 1.0 + (unit(th) - 0.5) * 0.22 * amount * wv.toneSpread +
                                        (unit(crossing) - 0.5) * 0.05 * wv.toneSpread +
                                        (vertical ? 0.015 : -0.015) * wv.toneSpread +
                                        mottle * 0.06 * amount * wv.toneSpread + fib * 0.07;
                    const Rgb col = mix(scaled(p.accent, 0.45), scaled(p.base, tint), 0.25 + 0.75 * clamp01(hgt));
                    sum.r += col.r;
                    sum.g += col.g;
                    sum.b += col.b;
                    sum.a += col.a;
                    hsum += hgt;
                }
            }
            const double inv = 1.0 / (n * n);
            c.px[c.at(x, y)] = {sum.r * inv, sum.g * inv, sum.b * inv, sum.a * inv};
            c.height[c.at(x, y)] = hsum * inv * 0.9 + (fib0 + fib1) * 0.02;
        }
    }
    shade_by_height(c, (0.8 + 0.4 * amount) * wv.relief);
}

void draw_fabric(Canvas& c, const Params& p, const Grid& g) { draw_weave(c, p, g, Weave{}); }
// Linen / bookcloth: a finer, more even weave with little contrast, for a book cover or a tablecloth.
void draw_linen(Canvas& c, const Params& p, const Grid& g) { draw_weave(c, p, g, Weave{92.0, 0.45, 0.4, 0.35, 0.55}); }

void draw_stone(Canvas& c, const Params& p, const Grid& g) {
    const Cells blockCells = g.per_short(4.5 / p.scale), warpCells = g.per_short(3.0 / p.scale),
                grainCells = g.per_short(24.0 / p.scale), crackCells = g.per_short(9.0 / p.scale),
                cloudCells = g.per_short(2.5 / p.scale), speckCells = g.per_px(1.6);
    const double amount = 0.35 + 0.65 * p.rough;
    for (int y = 0; y < c.h; ++y) {
        for (int x = 0; x < c.w; ++x) {
            const double u = (x + 0.5) / c.w, v = (y + 0.5) / c.h;
            const double wu = u + 0.035 * fbm(g, u, v, warpCells, 3, 0.5, 1),
                         wv = v + 0.035 * fbm(g, u, v, warpCells, 3, 0.5, 2);
            const Worley a = worley(g, wu, wv, blockCells, 0.85, 1);
            const double width = 0.06 + 0.05 * amount;
            const double joint = 1.0 - smoothstep(width * 0.25, width * 0.8, a.edge);
            const double blockTone = unit(a.id) - 0.5;
            const double rock = fbm(g, u, v, grainCells, 5, 0.6, 3);
            const double cloud = fbm(g, u, v, cloudCells, 4, 0.5, 4);
            const double ridged = 1.0 - std::abs(fbm(g, u, v, crackCells, 4, 0.55, 5));
            const double speck = fbm(g, u, v, speckCells, 2, 0.7, 6);
            const double edgeRound = smoothstep(0.0, 0.35, a.edge);
            const double hgt = edgeRound * 0.35 + rock * 0.20 * amount + std::pow(ridged, 5.0) * 0.18 * amount + 0.2;
            double t = 0.5 + blockTone * 0.35 + cloud * 0.30 * amount + rock * 0.18 * amount;
            Rgb col = mix(p.accent, p.base, clamp01(t));
            col = scaled(col, 1.0 + speck * 0.10 * amount - std::pow(ridged, 6.0) * 0.12);
            col = mix(col, scaled(p.accent, 0.35), joint * 0.85);
            c.px[c.at(x, y)] = col;
            c.height[c.at(x, y)] = hgt - joint * 0.22;
        }
    }
    shade_by_height(c, 1.0 + 0.6 * amount);
}

// Bark: vertical ridges that wander, deep cracks between them, and a coarse mottling.
void draw_bark(Canvas& c, const Params& p, const Grid& g) {
    const int ridges = std::max(3, int(std::lround(9.0 / p.scale)));
    const Cells warpCells = {std::max(1, int(std::lround(2.0 / p.scale))),
                             std::max(1, int(std::lround(5.0 / p.scale)))};
    const Cells crackCells = {std::max(2, ridges), std::max(1, int(std::lround(3.0 / p.scale)))};
    const Cells mottleCells = g.per_short(3.0 / p.scale), fineCells = {std::max(1, ridges * 3), std::max(1, c.h / 6)};
    const double amount = 0.4 + 0.6 * p.rough;
    for (int y = 0; y < c.h; ++y) {
        for (int x = 0; x < c.w; ++x) {
            const double u = (x + 0.5) / c.w, v = (y + 0.5) / c.h;
            const double warp = fbm(g, u, v, warpCells, 3, 0.55, 1) * (0.35 + 0.5 * amount);
            const double t = u * ridges + warp;
            const double wave = 0.5 + 0.5 * std::cos(t * kPi * 2.0);  // 1 on a ridge top, 0 in a furrow
            const double crack = 1.0 - smoothstep(0.0, 0.10, std::abs(fbm(g, u, v, crackCells, 3, 0.5, 2)));
            const double fine = fbm(g, u, v, fineCells, 2, 0.6, 3);
            const double mottle = fbm(g, u, v, mottleCells, 3, 0.5, 4);
            const double furrow = (1.0 - wave) * (1.0 - wave);
            const double tone =
                clamp01(0.62 - furrow * 0.50 * amount - crack * 0.30 * amount + fine * 0.14 * amount + mottle * 0.18);
            Rgb col = mix(p.accent, p.base, tone);
            col = scaled(col, 1.0 + fine * 0.06 * amount);
            c.px[c.at(x, y)] = col;
            c.height[c.at(x, y)] = clamp01(0.30 + wave * 0.42 - crack * 0.18 * amount + fine * 0.08);
        }
    }
    shade_by_height(c, 1.1 + 0.6 * amount);
}

// One leaf blade, tip at the top and a short stem at the bottom, on a transparent ground: a midrib, side veins that sweep
// towards the tip, and a slightly uneven edge. It is a picture for a card, so it does not repeat.
void draw_leaf(Canvas& c, const Params& p, const Grid& g) {
    const Cells edgeCells = g.per_short(6.0), toneCells = g.per_short(2.5 / p.scale);
    const double amount = 0.4 + 0.6 * p.rough;
    const double blade0 = 0.05, blade1 = 0.90;  // where the tip and the base of the blade are, from the top
    const double veinCount = std::max(3.0, std::round(7.0 / p.scale));
    const double aa = 1.5 / std::min(c.w, c.h);
    for (int y = 0; y < c.h; ++y) {
        for (int x = 0; x < c.w; ++x) {
            const double u = (x + 0.5) / c.w, v = (y + 0.5) / c.h;
            const double s = (v - blade0) / (blade1 - blade0);  // 0 at the tip, 1 at the base of the blade
            const double d = std::abs(u - 0.5);
            double cover = 0;
            double hw = 0;
            if (s > 0 && s < 1) {
                hw = 0.40 * std::sin(kPi * std::pow(s, 1.35)) *
                     (1.0 + 0.05 * amount * fbm(g, u, v, edgeCells, 2, 0.5, 1));
                cover = smoothstep(-aa, aa, hw - d);
            }
            const bool stem = v >= blade1 - 0.01 && v < 0.99 && d < 0.014;
            Rgb col = p.base;
            col.a = 0;
            double hgt = 0.5;
            if (cover > 0 || stem) {
                const double tone = fbm(g, u, v, toneCells, 3, 0.5, 2) * 0.5 + 0.5;
                const double across = hw > 1e-6 ? clamp01(d / hw) : 1.0;
                const double mid = 1.0 - smoothstep(0.004, 0.016, d);
                // side veins: lines that start at the midrib and run towards the tip, fading out near the edge
                const double phase = s * veinCount - across * 0.9;
                const double vein = std::pow(0.5 + 0.5 * std::cos(phase * kPi * 2.0), 10.0) * (1.0 - across * 0.7);
                col = mix(p.accent, p.base, clamp01(0.55 + (tone - 0.5) * 0.6 * amount + (0.5 - across) * 0.25));
                col = mix(col, scaled(p.base, 1.45), clamp01(vein * 0.55 + mid * 0.75));
                col = mix(col, scaled(p.accent, 0.8), (stem ? 0.5 : 0.0));
                col.a = stem ? 1.0 : cover;
                hgt = 0.55 - vein * 0.10 * amount + mid * 0.12 - across * 0.10;
            }
            c.px[c.at(x, y)] = col;
            c.height[c.at(x, y)] = hgt;
        }
    }
    shade_by_height(c, 0.7);
}

// A tuft of grass blades fanning out from the bottom middle, on a transparent ground: a card for a clump of grass.
void draw_grass(Canvas& c, const Params& p, const Grid& g) {
    const int blades = std::clamp(int(std::lround(16.0 / p.scale)), 4, 64);
    struct Blade {
        double base, height, lean, width, tone;
    };
    std::vector<Blade> list;
    for (int i = 0; i < blades; ++i) {
        const double a = rand01(i, 1, g.seed + 401u), b = rand01(i, 2, g.seed + 401u), d = rand01(i, 3, g.seed + 401u),
                     e = rand01(i, 4, g.seed + 401u);
        const double spread = (double(i) + 0.5) / blades - 0.5;  // blades are spread out, then jittered
        list.push_back({0.5 + spread * 0.42 + (a - 0.5) * 0.06, 0.45 + 0.5 * b, spread * 0.55 + (d - 0.5) * 0.35,
                        0.014 + 0.018 * e, e});
    }
    // far blades first: the ones with the lowest tone are drawn under the others
    std::stable_sort(list.begin(), list.end(), [](const Blade& l, const Blade& r) { return l.tone < r.tone; });
    const double aa = 1.5 / c.w;
    const double amount = 0.4 + 0.6 * p.rough;
    for (int y = 0; y < c.h; ++y) {
        for (int x = 0; x < c.w; ++x) {
            const double u = (x + 0.5) / c.w, v = (y + 0.5) / c.h;
            Rgb out = p.base;
            out.a = 0;
            double hgt = 0.3;
            for (const Blade& bl : list) {
                const double t = (1.0 - v) / bl.height;
                if (t < 0 || t > 1) continue;
                const double centre = bl.base + bl.lean * bl.height * t * t;
                const double half = bl.width * std::pow(1.0 - t, 0.8) + 0.0005;
                const double dx = std::abs(u - centre);
                const double cov = smoothstep(-aa, aa, half - dx);
                if (cov <= 0) continue;
                Rgb col = mix(p.accent, p.base, clamp01(0.25 + t * 0.7 + (bl.tone - 0.5) * 0.35 * amount));
                col = scaled(col, 1.0 + (0.5 - dx / half * 0.5) * 0.18);
                out = mix(out, col, cov);
                out.a = out.a + cov * (1.0 - out.a);
                hgt = 0.35 + t * 0.2 - (1.0 - smoothstep(0.0, half * 0.35, dx)) * 0.12;
            }
            c.px[c.at(x, y)] = out;
            c.height[c.at(x, y)] = hgt;
        }
    }
    shade_by_height(c, 0.5);
}

// Moss: soft clumps of different greens with a fine fuzz and darker pockets between them.
void draw_moss(Canvas& c, const Params& p, const Grid& g) {
    const Cells clumpCells = g.per_short(7.0 / p.scale), cloudCells = g.per_short(2.5 / p.scale),
                fuzzCells = g.per_px(2.4);
    const double amount = 0.4 + 0.6 * p.rough;
    for (int y = 0; y < c.h; ++y) {
        for (int x = 0; x < c.w; ++x) {
            const double u = (x + 0.5) / c.w, v = (y + 0.5) / c.h;
            const Worley a = worley(g, u, v, clumpCells, 0.9, 1);
            const double dome = 1.0 - smoothstep(0.0, 0.85, a.f1);
            const double cloud = fbm(g, u, v, cloudCells, 4, 0.5, 2) * 0.5 + 0.5;
            const double fuzz = fbm(g, u, v, fuzzCells, 3, 0.7, 3);
            const double tone =
                clamp01(0.20 + dome * 0.45 + cloud * 0.25 + fuzz * 0.20 * amount + (unit(a.id) - 0.5) * 0.2);
            Rgb col = mix(p.accent, p.base, tone);
            col = scaled(col, 1.0 + fuzz * 0.10 * amount);
            c.px[c.at(x, y)] = col;
            c.height[c.at(x, y)] = clamp01(0.25 + dome * 0.45 + fuzz * 0.25 * amount);
        }
    }
    shade_by_height(c, 1.0 + 0.5 * amount);
}

// Pebbles (gravel): rounded stones of different sizes and tones packed close, with dark gaps between them.
void draw_pebbles(Canvas& c, const Params& p, const Grid& g) {
    const Cells stoneCells = g.per_short(9.0 / p.scale), grainCells = g.per_px(1.8);
    const double amount = 0.4 + 0.6 * p.rough;
    for (int y = 0; y < c.h; ++y) {
        for (int x = 0; x < c.w; ++x) {
            const double u = (x + 0.5) / c.w, v = (y + 0.5) / c.h;
            const Worley a = worley(g, u, v, stoneCells, 0.55 + 0.4 * amount, 1);
            const double gap = 0.05 + 0.04 * amount;
            const double body = smoothstep(gap * 0.5, gap * 1.6, a.edge);
            const double dome = std::sqrt(smoothstep(gap, 0.45, a.edge));
            const double tone = unit(a.id), warm = unit(mix_bits(a.id ^ 0x2545f491u)) - 0.5;
            const double grain = fbm(g, u, v, grainCells, 2, 0.6, 2);
            Rgb col = mix(p.accent, p.base, clamp01(0.30 + tone * 0.70));
            col = {col.r * (1.0 + warm * 0.25), col.g * (1.0 + warm * 0.08), col.b * (1.0 - warm * 0.25), 1.0};
            col = scaled(col, 1.0 + grain * 0.12 * amount - (1.0 - dome) * 0.22);
            col = mix(scaled(p.accent, 0.4), col, body);
            c.px[c.at(x, y)] = col;
            c.height[c.at(x, y)] = clamp01(body * (0.2 + 0.6 * dome) + grain * 0.04 * amount);
        }
    }
    shade_by_height(c, 1.3);
}

// Strata: horizontal bands of rock, each its own tone and thickness, warped a little, with a fine crack between layers.
void draw_strata(Canvas& c, const Params& p, const Grid& g) {
    const int bands = std::max(3, int(std::lround(12.0 / p.scale)));
    const Cells warpCells = {std::max(1, int(std::lround(3.0 / p.scale))),
                             std::max(1, int(std::lround(2.0 / p.scale)))};
    const Cells grainCells = g.per_short(22.0 / p.scale), cloudCells = g.per_short(3.0 / p.scale);
    const double amount = 0.35 + 0.65 * p.rough;
    for (int y = 0; y < c.h; ++y) {
        for (int x = 0; x < c.w; ++x) {
            const double u = (x + 0.5) / c.w, v = (y + 0.5) / c.h;
            const double warp = fbm(g, u, v, warpCells, 3, 0.5, 1) * (0.25 + 0.5 * amount);
            // half a layer of offset: the top and bottom edges, where the picture tiles, lie in the middle of a layer
            const double t = v * bands + 0.5 + warp;
            const int index = int(std::floor(t));
            const double f = t - std::floor(t);
            const int id = wrap_cell(index, bands);
            // a layer's tone is flat in the middle of the layer and runs into the next one's, so no layer starts with a step
            const double centred = t - 0.5;
            const int lower = int(std::floor(centred));
            const double bandTone = lerp(rand01(wrap_cell(lower, bands), 5, g.seed + 7u),
                                         rand01(wrap_cell(lower + 1, bands), 5, g.seed + 7u),
                                         smoothstep(0.25, 0.75, centred - std::floor(centred))) -
                                    0.5;
            const double bandRough = rand01(id, 6, g.seed + 7u);
            const double grain = fbm(g, u, v, grainCells, 4, 0.6, 2);
            const double cloud = fbm(g, u, v, cloudCells, 3, 0.5, 3);
            const double seam = 1.0 - smoothstep(0.0, 0.06, std::min(f, 1.0 - f));
            const double tone =
                clamp01(0.5 + bandTone * 0.55 + cloud * 0.12 * amount + grain * 0.20 * amount * (0.5 + bandRough));
            Rgb col = mix(p.accent, p.base, tone);
            col = mix(col, scaled(p.accent, 0.45), seam * 0.55);
            c.px[c.at(x, y)] = col;
            c.height[c.at(x, y)] = clamp01(0.5 + bandTone * 0.25 + grain * 0.12 * amount - seam * 0.20 + f * 0.10);
        }
    }
    shade_by_height(c, 1.0 + 0.5 * amount);
}

// ---- the level presets: brick, tiles, cobble, concrete, plaster, metal, dirt --------------------------------------------

double joint_of(const Params& p, double preset_default) { return p.jointWidth < 0 ? preset_default : p.jointWidth; }
int even_up(int v) { return v % 2 == 0 ? v : v + 1; }
double wrap_pos(double x, double period) { return x - std::floor(x / period) * period; }
int count_for(const Params& p, int perPicture) { return p.courses > 0 ? p.courses : perPicture; }

// Brick: courses of bricks laid in a bond, with mortar (`accent`), a tone of its own for every brick and chipped edges.
// A running or flemish bond shifts every second course, so the number of courses is made even: the picture still repeats.
void draw_brick(Canvas& c, const Params& p, const Grid& g) {
    const bool stack = p.bond == 1, flemish = p.bond == 2;
    int rows = count_for(p, std::max(2, int(std::lround(8.0 / p.scale))));
    if (!stack) rows = even_up(rows);
    const double ph = double(c.h) / rows;
    // a brick is about 2.4 courses long; in a flemish bond a pair (stretcher + header) is 1.5 times that
    const int cols = std::max(1, int(std::lround(c.w / (2.4 * ph * (flemish ? 1.5 : 1.0)))));
    const double unitW = double(c.w) / cols, stretcher = unitW * 2.0 / 3.0;
    const double joint = std::max(2.0, ph * joint_of(p, 0.12)), bevel = std::max(1.0, ph * 0.06);
    const double amount = 0.35 + 0.65 * p.rough;
    const Cells chipCells = g.per_px(3.0), faceCells = g.per_short(3.0 / p.scale), grainCells = g.per_px(1.6);
    for (int y = 0; y < c.h; ++y) {
        const int r = std::min(rows - 1, int(y / ph));
        const double local = y + 0.5 - r * ph;
        const double edgeY = std::min(local, ph - local);
        const double shift = (!stack && (r & 1)) ? 0.5 * unitW : 0.0;  // half a brick (half a pair when flemish)
        for (int x = 0; x < c.w; ++x) {
            const double xs = wrap_pos(x + 0.5 - shift, double(c.w));
            const int k = std::min(cols - 1, int(xs / unitW));
            const double f = xs - k * unitW;
            double start = 0, end = unitW;
            int id = k;
            if (flemish) {
                if (f < stretcher) {
                    end = stretcher;
                    id = 2 * k;
                } else {
                    start = stretcher;
                    id = 2 * k + 1;
                }
            }
            const double u = (x + 0.5) / c.w, v = (y + 0.5) / c.h;
            const double chip = fbm(g, u, v, chipCells, 2, 0.5, 3);
            const double face = fbm(g, u, v, faceCells, 3, 0.5, 2), grain = fbm(g, u, v, grainCells, 2, 0.7, 4);
            // chipped edges: the noise eats into the brick near its border
            const double d =
                std::min(std::min(f - start, end - f), edgeY) - std::max(0.0, chip - 0.1) * ph * 0.14 * amount;
            const u32 bid = hash3(r, id, p.seed + 51u);
            const double tone = 0.80 + 0.40 * unit(bid), hue = unit(mix_bits(bid ^ 0x2545f491u)) - 0.5;
            Rgb brick = {p.base.r * tone * (1.0 + hue * 0.14), p.base.g * tone * (1.0 + hue * 0.04),
                         p.base.b * tone * (1.0 - hue * 0.14), p.base.a};
            brick = scaled(brick, 1.0 + face * 0.10 * amount + grain * 0.06);
            const Rgb mortar = scaled(p.accent, 1.0 + grain * 0.16);
            const double body = smoothstep(joint * 0.5, joint * 0.5 + 1.0, d);
            const double inFace = smoothstep(joint * 0.5, joint * 0.5 + bevel, d);
            c.px[c.at(x, y)] = mix(mortar, brick, body);
            c.height[c.at(x, y)] = 0.22 + inFace * (0.45 + face * 0.06 * amount + grain * 0.03);
        }
    }
    shade_by_height(c, 1.1 + 0.5 * amount);
}

// Where a pixel is in a tiling: the distance to the nearest joint (in pixels) and a hash that is the same for the same tile.
struct TileHit {
    double d = 0;
    u32 id = 0;
};

// Tiles: square, hex or herringbone, with grout (`accent`), a tone of its own for every tile and a bevel.
void draw_tiles(Canvas& c, const Params& p, const Grid& g) {
    // square: rows x cols
    const int sqRows = count_for(p, std::max(2, int(std::lround(4.0 / p.scale))));
    const double sqH = double(c.h) / sqRows;
    const int sqCols = std::max(1, int(std::lround(c.w / sqH)));
    const double sqW = double(c.w) / sqCols;
    // hex (pointy top): the rows are even so the shifted rows wrap; regular when the picture's sides allow it
    const int hexRows = even_up(count_for(p, std::max(2, int(std::lround(4.0 / p.scale)))));
    const double hexB = double(c.h) / hexRows;
    const int hexCols = std::max(1, int(std::lround(c.w / (hexB / 0.8660254))));
    const double hexA = double(c.w) / hexCols, hexKy = hexA * 0.8660254 / hexB;
    // herringbone: 2 x 1 blocks; the arrangement repeats every 4 x 4 block units
    const int hbN = std::max(1, int(std::lround(count_for(p, std::max(4, int(std::lround(8.0 / p.scale)))) / 4.0)));
    const double hbUy = double(c.h) / (4.0 * hbN);
    const int hbM = std::max(1, int(std::lround(c.w / (4.0 * hbUy))));
    const double hbUx = double(c.w) / (4.0 * hbM);
    const int perX = 4 * hbM, perY = 4 * hbN;
    const double unitSize = p.pattern == 0 ? std::min(sqW, sqH) : p.pattern == 1 ? hexB : std::min(hbUx, hbUy) * 2.0;

    auto hit = [&](int x, int y) -> TileHit {
        const double px = x + 0.5, py = y + 0.5;
        TileHit h;
        if (p.pattern == 0) {
            const int i = std::min(sqCols - 1, int(px / sqW)), j = std::min(sqRows - 1, int(py / sqH));
            h.d = std::min({px - i * sqW, (i + 1) * sqW - px, py - j * sqH, (j + 1) * sqH - py});
            h.id = hash3(i, j, p.seed + 61u);
        } else if (p.pattern == 1) {
            const int j0 = int(std::floor(py / hexB)), i0 = int(std::floor(px / hexA));
            double f1 = 1e18, f2 = 1e18, p1x = 0, p1y = 0, p2x = 0, p2y = 0;
            for (int dj = -2; dj <= 2; ++dj) {
                for (int di = -2; di <= 2; ++di) {
                    const int i = i0 + di, j = j0 + dj;
                    const double cx = (i + 0.5 + 0.5 * (wrap_cell(j, hexRows) & 1)) * hexA, cy = (j + 0.5) * hexB;
                    const double ddx = cx - px, ddy = (cy - py) * hexKy;
                    const double dist = std::sqrt(ddx * ddx + ddy * ddy);
                    if (dist < f1) {
                        f2 = f1;
                        p2x = p1x;
                        p2y = p1y;
                        f1 = dist;
                        p1x = ddx;
                        p1y = ddy;
                        h.id = hash3(wrap_cell(i, hexCols), wrap_cell(j, hexRows), p.seed + 62u);
                    } else if (dist < f2) {
                        f2 = dist;
                        p2x = ddx;
                        p2y = ddy;
                    }
                }
            }
            const double sep = std::sqrt((p2x - p1x) * (p2x - p1x) + (p2y - p1y) * (p2y - p1y));
            h.d = sep > 1e-9 ? (f2 * f2 - f1 * f1) / (2.0 * sep) : 0.0;
        } else {
            // blocks of 2 x 1 units: a horizontal one at (a, b) with a - b a multiple of 4 covers [a, a+2] x [b, b+1] and has a
            // vertical one to its right, [a+2, a+3] x [b-1, b+1]; every point lies in exactly one of them
            const double X = px / hbUx, Y = py / hbUy;
            const int fx = int(std::floor(X)), fy = int(std::floor(Y));
            double x0 = 0, x1 = 0, y0 = 0, y1 = 0;
            int ba = 0, bb = 0, type = 0;
            for (int a = fx - 1; a <= fx; ++a) {
                if (wrap_cell(a - fy, 4) == 0) {
                    x0 = a, x1 = a + 2, y0 = fy, y1 = fy + 1;
                    ba = a, bb = fy, type = 0;
                }
            }
            for (int b = fy; b <= fy + 1; ++b) {
                const int a = fx - 2;
                if (wrap_cell(a - b, 4) == 0) {
                    x0 = a + 2, x1 = a + 3, y0 = b - 1, y1 = b + 1;
                    ba = a, bb = b, type = 1;
                }
            }
            h.d = std::min({(X - x0) * hbUx, (x1 - X) * hbUx, (Y - y0) * hbUy, (y1 - Y) * hbUy});
            h.id = hash3(wrap_cell(ba, perX), wrap_cell(bb, perY), p.seed + 63u + u32(type));
        }
        return h;
    };

    const double joint = std::max(2.0, unitSize * joint_of(p, 0.05)), bevel = std::max(1.0, unitSize * 0.03);
    const double amount = 0.35 + 0.65 * p.rough;
    const Cells faceCells = g.per_short(3.0 / p.scale), speckCells = g.per_px(1.5);
    for (int y = 0; y < c.h; ++y) {
        for (int x = 0; x < c.w; ++x) {
            const TileHit t = hit(x, y);
            const double u = (x + 0.5) / c.w, v = (y + 0.5) / c.h;
            const double face = fbm(g, u, v, faceCells, 3, 0.5, 2), speck = fbm(g, u, v, speckCells, 2, 0.6, 3);
            const double tone = 0.90 + 0.20 * unit(t.id) * (0.4 + 0.6 * amount);
            const Rgb tile = scaled(p.base, tone * (1.0 + face * 0.05 * amount + speck * 0.04));
            const Rgb grout = scaled(p.accent, 1.0 + speck * 0.12);
            const double body = smoothstep(joint * 0.5, joint * 0.5 + 1.0, t.d);
            const double inFace = smoothstep(joint * 0.5, joint * 0.5 + bevel, t.d);
            c.px[c.at(x, y)] = mix(grout, tile, body);
            c.height[c.at(x, y)] = 0.2 + inFace * (0.6 + face * 0.02 * amount);
        }
    }
    shade_by_height(c, 1.0 + 0.5 * amount);
}

// Cobble: rounded stones packed close in an irregular pattern, each its own tone, domed, with dark soil in the gaps.
void draw_cobble(Canvas& c, const Params& p, const Grid& g) {
    const Cells stoneCells = g.per_short(6.0 / p.scale), pitCells = g.per_px(1.6),
                toneCells = g.per_short(2.5 / p.scale);
    const double cellPx = std::min(double(c.w) / stoneCells.x, double(c.h) / stoneCells.y);
    const double aa = 1.0 / std::max(cellPx, 1.0);
    const double gap = joint_of(p, 0.10);
    const double amount = 0.35 + 0.65 * p.rough;
    for (int y = 0; y < c.h; ++y) {
        for (int x = 0; x < c.w; ++x) {
            const double u = (x + 0.5) / c.w, v = (y + 0.5) / c.h;
            const Worley a = worley(g, u, v, stoneCells, 0.35 + 0.35 * amount, 1);
            const double body = smoothstep(gap * 0.5 - aa, gap * 0.5 + aa, a.edge);
            const double dome = std::pow(smoothstep(gap * 0.5, gap + 0.30, a.edge), 0.6);
            const double tone = unit(a.id), warm = unit(mix_bits(a.id ^ 0x2545f491u)) - 0.5;
            const double cloud = fbm(g, u, v, toneCells, 3, 0.5, 4), pit = fbm(g, u, v, pitCells, 2, 0.7, 5);
            Rgb col = scaled(p.base, 0.78 + 0.44 * tone);
            col = {col.r * (1.0 + warm * 0.12), col.g * (1.0 + warm * 0.02), col.b * (1.0 - warm * 0.12), col.a};
            col = scaled(col, 1.0 + cloud * 0.10 * amount + pit * 0.10 * amount - (1.0 - dome) * 0.18);
            const Rgb soil = scaled(p.accent, 1.0 + pit * 0.25);
            c.px[c.at(x, y)] = mix(soil, col, body);
            c.height[c.at(x, y)] = body * (0.25 + 0.65 * dome) + pit * 0.03 * amount;
        }
    }
    shade_by_height(c, 1.2);
}

// Concrete: a smooth grey with pores, soft stains and rain streaks; `panels` adds formwork seams and tie holes.
void draw_concrete(Canvas& c, const Params& p, const Grid& g) {
    const double s = std::min(c.w, c.h);
    const Cells cloudCells = g.per_short(2.5 / p.scale), blotchCells = g.per_short(6.0 / p.scale),
                fineCells = g.per_px(2.0), poreCells = g.per_px(1.7);
    const Cells streakCells = {std::max(1, int(std::lround(10.0 / p.scale * c.w / s))),
                               std::max(1, int(std::lround(1.5 / p.scale)))};
    const double amount = 0.3 + 0.7 * p.rough;
    const int pnx = p.panels > 0 ? std::max(1, int(std::lround(p.panels * c.w / s))) : 0,
              pny = p.panels > 0 ? std::max(1, int(std::lround(p.panels * c.h / s))) : 0;
    const double pw = pnx > 0 ? double(c.w) / pnx : 1.0, phh = pny > 0 ? double(c.h) / pny : 1.0;
    const double seamW = std::max(1.5, std::min(pw, phh) * joint_of(p, 0.012)),
                 holeR = std::max(1.5, std::min(pw, phh) * 0.025);
    for (int y = 0; y < c.h; ++y) {
        for (int x = 0; x < c.w; ++x) {
            const double u = (x + 0.5) / c.w, v = (y + 0.5) / c.h;
            const double cloud = fbm(g, u, v, cloudCells, 4, 0.5, 1), blotch = fbm(g, u, v, blotchCells, 3, 0.5, 2),
                         fine = fbm(g, u, v, fineCells, 2, 0.6, 3);
            const double stain = smoothstep(0.15, 0.55, blotch) * amount;
            const double streak = smoothstep(0.05, 0.6, fbm(g, u, v, streakCells, 3, 0.6, 4)) * amount;
            const double pore = smoothstep(0.86, 0.96,
                                           vnoise(u * poreCells.x, v * poreCells.y, g.tile ? poreCells.x : 0,
                                                  g.tile ? poreCells.y : 0, g.seed + 5u));
            double tone = 1.0 + cloud * 0.07 + fine * 0.05 * amount - stain * 0.16 - streak * 0.10 - pore * 0.28;
            double hgt = 0.5 + cloud * 0.04 + fine * 0.05 - pore * 0.25;
            double seam = 0, hole = 0;
            if (pnx > 0) {
                const double px = x + 0.5, py = y + 0.5;
                const double lx = px - std::floor(px / pw) * pw, ly = py - std::floor(py / phh) * phh;
                const double dseam = std::min({lx, pw - lx, ly, phh - ly});
                seam = 1.0 - smoothstep(seamW * 0.5, seamW * 0.5 + 1.5, dseam);
                const double qx = (std::floor(lx / (pw * 0.5)) + 0.5) * pw * 0.5,
                             qy = (std::floor(ly / (phh * 0.5)) + 0.5) * phh * 0.5;
                const double hd = std::sqrt((lx - qx) * (lx - qx) + (ly - qy) * (ly - qy));
                hole = 1.0 - smoothstep(holeR * 0.85, holeR * 1.15, hd);
                tone -= seam * 0.25 + hole * 0.40;
                hgt -= seam * 0.30 + hole * 0.40;
            }
            const Rgb col =
                scaled(mix(p.base, p.accent, clamp01(stain * 0.35 + streak * 0.2 + pore * 0.5)), std::max(tone, 0.2));
            c.px[c.at(x, y)] = col;
            c.height[c.at(x, y)] = hgt;
        }
    }
    shade_by_height(c, 0.8 + 0.5 * amount);
}

// Plaster: a smooth coat with soft undulations, hairline cracks and patches where it was mended.
void draw_plaster(Canvas& c, const Params& p, const Grid& g) {
    const Cells waveCells = g.per_short(2.0 / p.scale), patchCells = g.per_short(3.0 / p.scale),
                crackCells = g.per_short(5.0 / p.scale), areaCells = g.per_short(2.0 / p.scale),
                grainCells = g.per_px(2.0);
    const double amount = 0.3 + 0.7 * p.rough;
    const double crackW = 0.008 + 0.012 * amount;
    for (int y = 0; y < c.h; ++y) {
        for (int x = 0; x < c.w; ++x) {
            const double u = (x + 0.5) / c.w, v = (y + 0.5) / c.h;
            const double wave = fbm(g, u, v, waveCells, 3, 0.5, 1), grain = fbm(g, u, v, grainCells, 2, 0.6, 3);
            const double patchField = fbm(g, u, v, patchCells, 3, 0.5, 2);
            const double patchMask = smoothstep(0.26, 0.30, patchField) * amount;
            const double patchEdge = (1.0 - smoothstep(0.0, 0.025, std::abs(patchField - 0.28))) * amount;
            const double wu = u + 0.02 * fbm(g, u, v, crackCells, 2, 0.5, 4),
                         wv = v + 0.02 * fbm(g, u, v, crackCells, 2, 0.5, 7);
            const double ridge = std::abs(fbm(g, wu, wv, crackCells, 4, 0.5, 5));
            const double area = smoothstep(-0.1, 0.25, fbm(g, u, v, areaCells, 2, 0.5, 6));
            const double crack = (1.0 - smoothstep(0.0, crackW, ridge)) * area;
            Rgb col = scaled(p.base, 1.0 + wave * 0.05 + grain * 0.03);
            col = mix(col, scaled(p.base, 1.06), patchMask);
            col = mix(col, p.accent, patchEdge * 0.18);
            col = mix(col, p.accent, crack * 0.75);
            c.px[c.at(x, y)] = col;
            c.height[c.at(x, y)] =
                0.5 + wave * 0.08 + grain * 0.03 + patchMask * 0.06 + patchEdge * 0.04 - crack * 0.25;
        }
    }
    shade_by_height(c, 0.9);
}

// Metal: `plates` (bolted plates with seams and rivets), `brushed` (fine streaks along the width) or `tread` (a diamond tread
// plate with raised lugs at right angles to each other).
void draw_metal_plates(Canvas& c, const Params& p, const Grid& g) {
    const int rows = count_for(p, std::max(2, int(std::lround(3.0 / p.scale))));
    const double ph = double(c.h) / rows;
    const int cols = std::max(1, int(std::lround(c.w / (1.6 * ph))));
    const double pw = double(c.w) / cols;
    const double seam = std::max(2.0, ph * joint_of(p, 0.03)), bevel = std::max(1.5, ph * 0.04);
    const double inset = ph * 0.12, rr = std::max(1.5, ph * 0.04);
    const double amount = 0.35 + 0.65 * p.rough;
    const Cells brushCells = {std::max(1, int(std::lround(3.0 / p.scale))), g.per_px(1.2).y},
                wearCells = g.per_short(3.0 / p.scale), scratchCells = {2, g.per_px(0.8).y};
    for (int y = 0; y < c.h; ++y) {
        const int j = std::min(rows - 1, int(y / ph));
        const double ly = y + 0.5 - j * ph;
        for (int x = 0; x < c.w; ++x) {
            const int i = std::min(cols - 1, int(x / pw));
            const double lx = x + 0.5 - i * pw;
            const double d = std::min({lx, pw - lx, ly, ph - ly});
            const u32 pid = hash3(i, j, p.seed + 71u);
            const double u = (x + 0.5) / c.w, v = (y + 0.5) / c.h;
            const double brush = fbm(g, u, v, brushCells, 3, 0.65, 3), wear = fbm(g, u, v, wearCells, 3, 0.5, 4);
            const double scratch = smoothstep(0.30, 0.60, fbm(g, u, v, scratchCells, 2, 0.6, 5)) * amount;
            const double qx = lx < pw * 0.5 ? inset : pw - inset, qy = ly < ph * 0.5 ? inset : ph - inset;
            const double rd = std::sqrt((lx - qx) * (lx - qx) + (ly - qy) * (ly - qy));
            const double rivet = 1.0 - smoothstep(rr * 0.85, rr * 1.15, rd);
            const double dome = rivet * std::sqrt(std::max(0.0, 1.0 - (rd / rr) * (rd / rr)));
            const double body = smoothstep(seam * 0.5, seam * 0.5 + 1.0, d);
            const double inFace = smoothstep(seam * 0.5, seam * 0.5 + bevel, d);
            Rgb plate = scaled(p.base, (0.88 + 0.24 * unit(pid)) *
                                           (1.0 + brush * 0.07 * amount + wear * 0.06 * amount + scratch * 0.10));
            plate = scaled(plate, 1.0 + dome * 0.25);
            c.px[c.at(x, y)] = mix(scaled(p.accent, 1.0 + brush * 0.1), plate, body);
            c.height[c.at(x, y)] = 0.25 + inFace * (0.45 + brush * 0.02) + dome * 0.25;
        }
    }
    shade_by_height(c, 1.2);
}

void draw_metal_brushed(Canvas& c, const Params& p, const Grid& g) {
    const Cells brushCells = {std::max(1, int(std::lround(3.0 / p.scale))), g.per_px(1.2).y},
                bandCells = {1, g.per_short(4.0 / p.scale).y}, scratchCells = {2, g.per_px(0.8).y},
                wearCells = g.per_short(2.5 / p.scale);
    const double amount = 0.3 + 0.7 * p.rough;
    for (int y = 0; y < c.h; ++y) {
        for (int x = 0; x < c.w; ++x) {
            const double u = (x + 0.5) / c.w, v = (y + 0.5) / c.h;
            const double brush = fbm(g, u, v, brushCells, 3, 0.65, 3), band = fbm(g, u, v, bandCells, 2, 0.5, 4),
                         wear = fbm(g, u, v, wearCells, 3, 0.5, 6);
            const double scratch = smoothstep(0.35, 0.65, fbm(g, u, v, scratchCells, 2, 0.6, 5)) * amount;
            Rgb col = scaled(p.base, 1.0 + brush * 0.12 * amount + band * 0.08 + wear * 0.05);
            col = mix(col, scaled(p.accent, 2.0), scratch * 0.25);
            c.px[c.at(x, y)] = col;
            c.height[c.at(x, y)] = 0.5 + brush * 0.04 * amount - scratch * 0.04;
        }
    }
    shade_by_height(c, 0.6);
}

void draw_metal_tread(Canvas& c, const Params& p, const Grid& g) {
    const double s = std::min(c.w, c.h);
    const int nx = even_up(std::max(2, int(std::lround(7.0 / p.scale * c.w / s)))),
              ny = even_up(std::max(2, int(std::lround(7.0 / p.scale * c.h / s))));
    const double cw = double(c.w) / nx, ch = double(c.h) / ny, ky = cw / ch;
    const double halfLen = 0.36 * cw, width = 0.09 * cw, aa = 1.0;
    const double amount = 0.3 + 0.7 * p.rough;
    const Cells wearCells = g.per_short(3.0 / p.scale), grainCells = g.per_px(1.6);
    const double c45 = 0.70710678;
    for (int y = 0; y < c.h; ++y) {
        const int j = std::min(ny - 1, int(y / ch));
        for (int x = 0; x < c.w; ++x) {
            const int i = std::min(nx - 1, int(x / cw));
            const double dx = x + 0.5 - (i + 0.5) * cw, dy = (y + 0.5 - (j + 0.5) * ch) * ky;
            const double sign = ((i + j) & 1) ? 1.0 : -1.0;
            const double along = (dx + sign * dy) * c45, across = (-sign * dx + dy) * c45;
            const double q = std::max(std::abs(along) - (halfLen - width), 0.0);
            const double dist = std::sqrt(q * q + across * across);
            const double lug = 1.0 - smoothstep(width - aa, width + aa, dist);
            const double top = std::sqrt(clamp01(1.0 - dist / width));
            const double u = (x + 0.5) / c.w, v = (y + 0.5) / c.h;
            const double wear = fbm(g, u, v, wearCells, 3, 0.5, 4), grain = fbm(g, u, v, grainCells, 2, 0.6, 5);
            Rgb col = scaled(p.base, 1.0 + wear * 0.08 * amount + grain * 0.05 * amount);
            col = mix(scaled(col, 0.72), scaled(col, 1.08), lug);
            c.px[c.at(x, y)] = col;
            c.height[c.at(x, y)] = 0.25 + lug * (0.35 + 0.35 * top) + grain * 0.02;
        }
    }
    shade_by_height(c, 1.1);
}

void draw_metal(Canvas& c, const Params& p, const Grid& g) {
    if (p.finish == 1)
        draw_metal_brushed(c, p, g);
    else if (p.finish == 2)
        draw_metal_tread(c, p, g);
    else
        draw_metal_plates(c, p, g);
}

// Dirt: soil with clods, fine grain, damp patches and small stones half buried in it.
void draw_dirt(Canvas& c, const Params& p, const Grid& g) {
    const Cells clodCells = g.per_short(8.0 / p.scale), moistCells = g.per_short(2.5 / p.scale),
                grainCells = g.per_px(1.5), stoneCells = g.per_short(14.0 / p.scale);
    const double amount = 0.35 + 0.65 * p.rough;
    const double cellPx = std::min(double(c.w) / stoneCells.x, double(c.h) / stoneCells.y);
    const double aa = 1.0 / std::max(cellPx, 1.0);
    for (int y = 0; y < c.h; ++y) {
        for (int x = 0; x < c.w; ++x) {
            const double u = (x + 0.5) / c.w, v = (y + 0.5) / c.h;
            const double clod = fbm(g, u, v, clodCells, 4, 0.55, 1), grain = fbm(g, u, v, grainCells, 3, 0.65, 2);
            const double moist = smoothstep(-0.1, 0.4, fbm(g, u, v, moistCells, 3, 0.5, 3));
            const Worley w = worley(g, u, v, stoneCells, 0.7, 4);
            // a quarter of the cells hold a stone; its size follows the cell's hash
            const bool hasStone = unit(mix_bits(w.id ^ 0x9e3779b9u)) < 0.25;
            const double radius = 0.12 + 0.18 * unit(mix_bits(w.id ^ 0x2545f491u));
            const double stone = hasStone ? 1.0 - smoothstep(radius - aa, radius + aa, w.f1) : 0.0;
            const double stoneDome = hasStone ? std::sqrt(clamp01(1.0 - w.f1 / radius)) : 0.0;
            Rgb col = mix(p.base, p.accent, clamp01(0.30 + moist * 0.45 * amount + clod * 0.25 * amount));
            col = scaled(col, 1.0 + grain * 0.14 * amount);
            const Rgb rock = scaled({0.55, 0.52, 0.47, 1.0}, 0.8 + 0.4 * unit(w.id));
            c.px[c.at(x, y)] = mix(col, scaled(rock, 1.0 - (1.0 - stoneDome) * 0.25), stone);
            c.height[c.at(x, y)] = 0.4 + clod * 0.14 * amount + grain * 0.06 + stone * (0.15 + 0.25 * stoneDome);
        }
    }
    shade_by_height(c, 1.1 + 0.5 * amount);
}

void draw_value(Canvas& c, const Params& p, const Grid& g) {
    const Cells cells = g.per_short(8.0 / p.scale);
    for (int y = 0; y < c.h; ++y) {
        for (int x = 0; x < c.w; ++x) {
            const double u = (x + 0.5) / c.w, v = (y + 0.5) / c.h;
            const double n = vnoise(u * cells.x, v * cells.y, c.tile ? cells.x : 0, c.tile ? cells.y : 0, g.seed + 1u);
            c.px[c.at(x, y)] = mix(p.base, p.accent, n);
            c.height[c.at(x, y)] = n;
        }
    }
}

void draw_fbm(Canvas& c, const Params& p, const Grid& g) {
    const Cells cells = g.per_short(4.0 / p.scale);
    const int octaves = 3 + int(std::lround(p.rough * 4));
    const double gain = 0.35 + 0.35 * p.rough;
    for (int y = 0; y < c.h; ++y) {
        for (int x = 0; x < c.w; ++x) {
            const double u = (x + 0.5) / c.w, v = (y + 0.5) / c.h;
            const double n = clamp01(0.5 + 0.55 * fbm(g, u, v, cells, octaves, gain, 1));
            c.px[c.at(x, y)] = mix(p.base, p.accent, n);
            c.height[c.at(x, y)] = n;
        }
    }
}

void draw_cellular(Canvas& c, const Params& p, const Grid& g) {
    const Cells cells = g.per_short(8.0 / p.scale);
    const double jitter = 0.4 + 0.6 * p.rough;
    for (int y = 0; y < c.h; ++y) {
        for (int x = 0; x < c.w; ++x) {
            const double u = (x + 0.5) / c.w, v = (y + 0.5) / c.h;
            const Worley w = worley(g, u, v, cells, jitter, 1);
            const double n = clamp01(w.f1 * 1.05);
            c.px[c.at(x, y)] = mix(p.base, p.accent, n);
            c.height[c.at(x, y)] = 1.0 - n;
        }
    }
}

void draw_gradient(Canvas& c, const Params& p, const Grid&) {
    const double a = p.angle * kPi / 180.0;
    const double dx = std::sin(a), dy = std::cos(a);  // angle 0: top to bottom; 90: left to right
    const double half = 0.5 * (std::abs(dx) + std::abs(dy));
    for (int y = 0; y < c.h; ++y) {
        for (int x = 0; x < c.w; ++x) {
            const double u = (x + 0.5) / c.w - 0.5, v = (y + 0.5) / c.h - 0.5;
            const double t = clamp01((u * dx + v * dy) / (2 * half * p.scale) + 0.5);
            c.px[c.at(x, y)] = mix(p.base, p.accent, t);
            c.height[c.at(x, y)] = t;
        }
    }
}

// Distance from the middle, 0 at the centre and 1 at the corners (an ellipse that touches the four corners).
double radial_distance(const Canvas& c, int x, int y) {
    const double u = ((x + 0.5) / c.w - 0.5) * 2, v = ((y + 0.5) / c.h - 0.5) * 2;
    return std::sqrt(u * u + v * v) / std::sqrt(2.0);
}

void draw_radial(Canvas& c, const Params& p, const Grid&) {
    for (int y = 0; y < c.h; ++y) {
        for (int x = 0; x < c.w; ++x) {
            const double t = clamp01(radial_distance(c, x, y) / p.scale);
            c.px[c.at(x, y)] = mix(p.base, p.accent, smoothstep(0, 1, t));
            c.height[c.at(x, y)] = 1.0 - t;
        }
    }
}

void draw_vignette(Canvas& c, const Params& p, const Grid&) {
    const double outer = std::clamp(1.0 * p.scale, 0.2, 3.0);
    const double inner = outer * (1.0 - (0.15 + 0.85 * p.rough) * 0.95);
    for (int y = 0; y < c.h; ++y) {
        for (int x = 0; x < c.w; ++x) {
            const double t = smoothstep(inner, outer, radial_distance(c, x, y));
            Rgb col = p.base;
            col.a = p.base.a * p.vignette * t;
            c.px[c.at(x, y)] = col;
            c.height[c.at(x, y)] = 1.0 - t;
        }
    }
}

const Preset kPresets[] = {
    {"paper", "cream paper: fibres, mottling and a fine tooth", "#efe6d2 paper, #bba67f shadow tone", hex(0xefe6d2),
     hex(0xbba67f), 0, true, true, draw_paper},
    {"parchment", "old parchment: warm stains, creases and (when not tileable) darkened edges",
     "#e1c98f skin, #8b5a2b stain", hex(0xe1c98f), hex(0x8b5a2b), 0.5, true, true, draw_parchment},
    {"wood", "wood grain: growth rings, streaks and pores along the width", "#b07a45 light wood, #4f2f17 late wood",
     hex(0xb07a45), hex(0x4f2f17), 0, true, true, draw_wood},
    {"planks", "wooden planks (a floor or a desk top) with joints, gaps and a different grain in every board",
     "#a9743f wood, #3d2412 gaps and grain", hex(0xa9743f), hex(0x3d2412), 0, true, true, draw_planks},
    {"leather", "pebbled leather with creases, wear and a soft sheen", "#7a4a2a leather, #2a150a creases",
     hex(0x7a4a2a), hex(0x2a150a), 0, true, true, draw_leather},
    {"fabric", "woven cloth (plain weave): threads that go over and under, slubs and uneven tone",
     "#c4b490 thread, #6b5c3e shadows", hex(0xc4b490), hex(0x6b5c3e), 0, true, true, draw_fabric},
    {"linen", "linen or bookcloth: a fine, even, low-contrast weave (finer and quieter than fabric)",
     "#d9cfb6 thread, #a99d82 shadows", hex(0xd9cfb6), hex(0xa99d82), 0, true, true, draw_linen},
    {"stone", "flagstone: blocks with joints, grain, cracks and speckles", "#9a968e stone, #4a4640 joints and cracks",
     hex(0x9a968e), hex(0x4a4640), 0, true, true, draw_stone},
    {"bark", "tree bark: wandering vertical ridges with deep furrows, cracks and mottling",
     "#8a6a4a ridges, #2b1d12 furrows", hex(0x8a6a4a), hex(0x2b1d12), 0, true, true, draw_bark},
    {"leaf",
     "one leaf (tip at the top, a short stem at the bottom) with a midrib and side veins, transparent outside the "
     "blade; "
     "for a card, never repeats",
     "#4f8a3a leaf, #1f4a1c shade", hex(0x4f8a3a), hex(0x1f4a1c), 0, false, true, draw_leaf},
    {"grass", "a tuft of grass blades fanning out from the bottom middle, transparent around them; never repeats",
     "#7fae45 tips, #2d5a1e base", hex(0x7fae45), hex(0x2d5a1e), 0, false, true, draw_grass},
    {"moss", "moss: soft clumps in different greens with a fine fuzz and dark pockets", "#6f9a3a moss, #263d14 pockets",
     hex(0x6f9a3a), hex(0x263d14), 0, true, true, draw_moss},
    {"pebbles", "gravel: rounded stones of different tones packed close, with dark gaps",
     "#b3aa9a stones, #2f2b26 gaps", hex(0xb3aa9a), hex(0x2f2b26), 0, true, true, draw_pebbles},
    {"strata", "layered rock: horizontal bands with their own tones, a fine seam between layers and grain",
     "#b8a58a light layers, #5a4a3a dark layers", hex(0xb8a58a), hex(0x5a4a3a), 0, true, true, draw_strata},
    {"brick",
     "brick wall: courses in a `bond` (running, stack, flemish), mortar in `accent`, a tone for every brick and "
     "chipped "
     "edges",
     "#9b4a35 brick, #b9b2a2 mortar", hex(0x9b4a35), hex(0xb9b2a2), 0, true, true, draw_brick},
    {"tiles",
     "floor or wall tiles in a `pattern` (square, hex, herringbone), grout in `accent`, a tone for every tile and a "
     "bevel",
     "#c9c3b6 tile, #6f6a60 grout", hex(0xc9c3b6), hex(0x6f6a60), 0, true, true, draw_tiles},
    {"cobble", "cobblestones: rounded stones packed close, each its own tone, with dark soil in the gaps",
     "#8a8780 stone, #2e2b27 gaps", hex(0x8a8780), hex(0x2e2b27), 0, true, true, draw_cobble},
    {"concrete",
     "concrete: smooth grey with pores, stains and rain streaks; `panels` adds formwork seams and tie holes",
     "#9a9a96 concrete, #4a4a46 stains and pores", hex(0x9a9a96), hex(0x4a4a46), 0, true, true, draw_concrete},
    {"plaster", "plaster: a smooth coat with soft undulations, hairline cracks and mended patches",
     "#d8d2c4 plaster, #6e675a cracks", hex(0xd8d2c4), hex(0x6e675a), 0, true, true, draw_plaster},
    {"metal",
     "metal in a `finish`: plates (bolted plates with seams and rivets), brushed (fine streaks) or tread (diamond "
     "tread "
     "plate)",
     "#8f969c steel, #30353a seams", hex(0x8f969c), hex(0x30353a), 0, true, true, draw_metal},
    {"dirt", "soil: clods, fine grain, damp patches and small half-buried stones", "#6b4a2f soil, #2e1f12 damp",
     hex(0x6b4a2f), hex(0x2e1f12), 0, true, true, draw_dirt},
    {"value", "value noise (smooth blobs) from `color` to `accent`", "#202020 to #f2f2f2", hex(0x202020), hex(0xf2f2f2),
     0, true, false, draw_value},
    {"fbm", "fractal noise (clouds; `roughness` adds octaves) from `color` to `accent`", "#202020 to #f2f2f2",
     hex(0x202020), hex(0xf2f2f2), 0, true, false, draw_fbm},
    {"cellular", "cellular (Worley) noise: distance to the nearest point, from `color` (at a point) to `accent`",
     "#202020 to #f2f2f2", hex(0x202020), hex(0xf2f2f2), 0, true, false, draw_cellular},
    {"gradient", "a linear gradient from `color` to `accent` along `angle` (the alphas of the colours are blended too)",
     "#f4ead5 to #8c6a42", hex(0xf4ead5), hex(0x8c6a42), 0, false, false, draw_gradient},
    {"radial",
     "a radial gradient: `color` in the middle to `accent` at the corners (`scale` is the radius, 1 = the corners)",
     "#f4ead5 to #5a3d22", hex(0xf4ead5), hex(0x5a3d22), 0, false, false, draw_radial},
    {"vignette",
     "a transparent middle fading to `color` at the edges (an overlay for a scene: put it over a Sprite); `vignette` "
     "is its strongest alpha",
     "#000000", hex(0x000000), hex(0x000000), 0.85, false, false, draw_vignette},
};

const Preset* find_preset(const std::string& name) {
    for (const Preset& p : kPresets) {
        if (name == p.name) return &p;
    }
    return nullptr;
}

std::vector<std::string> preset_names() {
    std::vector<std::string> out;
    for (const Preset& p : kPresets) out.push_back(p.name);
    return out;
}

// Darkens the edges with a worn border, towards a dark version of the accent colour: a burnt page, a thumbed book. The border
// is `p.vignetteWidth` of the picture's short side wide, and its inner edge is irregular: a slow noise moves it in and out by
// about its own width, and a finer one eats into it, so it reads as wear, not as a frame. (It used to be a uniform band
// about 0.17 wide; vignetteWidth 0.17 gives that width back.)
void apply_edge_vignette(Canvas& c, const Params& p, const Grid& g, double amount) {
    const double width = std::max(p.vignetteWidth, 1e-4);
    const Cells slow = g.per_short(7.0), fine = g.per_short(40.0), grit = g.per_px(1.5);
    const double shortSide = std::min(c.w, c.h);
    const Rgb dark = scaled(p.accent, 0.5);
    for (int y = 0; y < c.h; ++y) {
        for (int x = 0; x < c.w; ++x) {
            const double u = (x + 0.5) / c.w, v = (y + 0.5) / c.h;
            const double d = std::min({u * c.w, (1 - u) * c.w, v * c.h, (1 - v) * c.h}) /
                             shortSide;  // distance to the nearest edge, in short sides
            const double ragged =
                d - width * (0.55 * fbm(g, u, v, slow, 3, 0.55, 90) + 0.35 * fbm(g, u, v, fine, 3, 0.55, 91));
            double burn = smoothstep(width * 1.15, width * 0.0, ragged);
            burn *= 0.8 + 0.2 * fbm(g, u, v, grit, 2, 0.6, 92);
            burn = clamp01(burn * (0.4 + amount * 1.2));
            Rgb& px = c.px[c.at(x, y)];
            px = mix(px, {dark.r * (px.r + 0.35), dark.g * (px.g + 0.35), dark.b * (px.b + 0.35), px.a}, burn);
        }
    }
}

// ---- output ---------------------------------------------------------------------------------------------------------

std::uint8_t to_byte(double v, double dither) {
    return std::uint8_t(std::clamp(std::floor(v * 255.0 + 0.5 + dither), 0.0, 255.0));
}

// Triangular dither of about one level, so smooth gradients do not band.
double dither_at(int x, int y, u32 seed) { return rand01(x, y, seed + 0xd17e5u) - rand01(x, y, seed + 0xd17e6u); }

Image to_image(const Canvas& c, u32 seed, bool dither) {
    Image img;
    img.width = c.w;
    img.height = c.h;
    img.rgba.resize(std::size_t(c.w) * c.h * 4);
    for (int y = 0; y < c.h; ++y) {
        for (int x = 0; x < c.w; ++x) {
            const Rgb& p = c.px[c.at(x, y)];
            std::uint8_t* o = &img.rgba[c.at(x, y) * 4];
            const double d = dither ? dither_at(x, y, seed) : 0.0;
            o[0] = to_byte(p.r, d);
            o[1] = to_byte(p.g, d);
            o[2] = to_byte(p.b, d);
            o[3] = to_byte(p.a, d);
        }
    }
    return img;
}

// Tangent-space normal map (+X right, +Y up the picture, like Sprite.normalMap and glTF) from the height field.
Image normal_map(const Canvas& c, double strength) {
    return normal_map_from_height(c.height, c.w, c.h, c.tile, strength);
}

// ---- the command ----------------------------------------------------------------------------------------------------

constexpr const char* kCommand = "assets.generate_texture";

// Where an argument error is reported: "<command> <prefix>/<key>: ...". assets.generate_texture uses its own name and no prefix;
// a procedural layer of an image document names the document file and the layer's JSON pointer.
struct ArgCtx {
    std::string command = kCommand;
    std::string prefix;
};

double number_arg(const ArgCtx& c, const Json& a, const char* key, double def, double lo, double hi, const char* hint) {
    auto it = a.find(key);
    if (it == a.end() || it->is_null()) return def;
    if (!it->is_number()) arg_error(c.command.c_str(), c.prefix + "/" + key, "expected a number.", hint);
    const double v = it->get<double>();
    if (!(v >= lo && v <= hi))
        arg_error(c.command.c_str(), c.prefix + "/" + key, std::format("{} is outside {} to {}.", v, lo, hi), hint);
    return v;
}

int size_arg(const ArgCtx& c, const Json& a, const char* key, int def) {
    auto it = a.find(key);
    if (it == a.end() || it->is_null()) return def;
    if (!it->is_number_integer() || it->get<long long>() < 8 || it->get<long long>() > kMaxSide)
        arg_error(c.command.c_str(), c.prefix + "/" + key,
                  std::format("expected a whole number of pixels from 8 to {}.", kMaxSide),
                  std::format("Make a texture up to {0}x{0} and tile it (Sprite.tiled / uvScale) for larger areas.",
                              kMaxSide));
    return int(it->get<long long>());
}

void write_png_asset(const std::string& projectDir, const std::string& rel, const Image& img, const Json& provenance) {
    bool opaque = true;
    for (std::size_t i = 3; i < img.rgba.size(); i += 4) opaque = opaque && img.rgba[i] == 255;
    std::vector<std::uint8_t> png = opaque ? encode_png_rgb(img) : encode_png(img);
    std::string err;
    if (!write_png_with_recipe(project_write_file(projectDir, rel), std::move(png), provenance.value("recipe", Json()),
                               &err))
        fail("failed", err);
    ProjectRootGuard root(projectDir);
    auto r = assets::update_entry(rel, [&](Json& e) {
        e.erase("analysis");
        e.erase("sheet");
        Json prov = provenance;
        // What the picture is for (style role) does not change because it was made again.
        if (!prov.contains("role") && e.contains("provenance") && e["provenance"].is_object() &&
            e["provenance"].contains("role"))
            prov["role"] = e["provenance"]["role"];
        e["provenance"] = prov;
    });
    if (!r.ok())
        fail("failed", "'" + rel + "' was written, but assets.json was not updated: " + r.error().message,
             r.error().hint);
    embed_recorded_source(projectDir, rel);  // the picture carries its provenance too
}

std::string checked_png_path(const std::string& path) {
    return checked_assets_png(path, kCommand, "texture", "assets/textures/paper.png");
}

// The arguments of one texture, checked: everything assets.generate_texture and a procedural layer of an image document share
// (the picture itself; the file, overwrite, author and normal map belong to the command).
struct TextureSpec {
    std::string presetName;
    const Preset* preset = nullptr;
    Params p;
    long seedArg = 0;
    Json used;  // the arguments that were used, for the notes
    std::vector<std::string> warnings;
};

const std::vector<std::string> kPictureKeys = {
    "preset",   "width",      "height",        "seed",    "color",      "accent",      "scale",    "roughness",
    "tileable", "vignette",   "vignetteWidth", "angle",   "plankCount", "plankLength", "gapWidth", "gapDarkness",
    "courses",  "jointWidth", "bond",          "pattern", "finish",     "panels"};

// A text argument that is one of `names` (case does not matter); the index of it, or `def` when the key is absent.
int enum_arg(const ArgCtx& ctx, const Json& a, const char* key, const std::vector<std::string>& names, int def) {
    auto it = a.find(key);
    if (it == a.end() || it->is_null()) return def;
    const std::string pointer = ctx.prefix + "/" + key;
    if (!it->is_string())
        arg_error(ctx.command.c_str(), pointer, "expected a string.", "One of: " + join(names, ", ") + ".");
    const std::string value = to_lower(it->get<std::string>());
    for (std::size_t i = 0; i < names.size(); ++i)
        if (names[i] == value) return int(i);
    arg_error(ctx.command.c_str(), pointer, "unknown value '" + value + "'.",
              did_you_mean(value, names) + " One of: " + join(names, ", ") + ".");
}

// Which presets an option changes (the others ignore it and say so in `warnings`).
struct OptionUse {
    const char* key;
    std::vector<std::string> presets;
};
const std::vector<OptionUse>& level_options() {
    static const std::vector<OptionUse> v = {{"courses", {"brick", "tiles", "metal"}},
                                             {"jointWidth", {"brick", "tiles", "cobble", "concrete", "metal"}},
                                             {"bond", {"brick"}},
                                             {"pattern", {"tiles"}},
                                             {"finish", {"metal"}},
                                             {"panels", {"concrete"}}};
    return v;
}

TextureSpec parse_texture_spec(const ArgCtx& ctx, const Json& a) {
    TextureSpec spec;
    spec.presetName = to_lower(tooling_detail::arg_string(a, "preset", true));
    spec.preset = find_preset(spec.presetName);
    if (!spec.preset) {
        const auto names = preset_names();
        arg_error(ctx.command.c_str(), ctx.prefix + "/preset", "unknown preset '" + spec.presetName + "'.",
                  did_you_mean(spec.presetName, names) + " Presets: " + join(names, ", ") + ".");
    }
    const Preset* preset = spec.preset;
    const std::string& presetName = spec.presetName;
    Params& p = spec.p;
    p.w = size_arg(ctx, a, "width", 512);
    p.h = size_arg(ctx, a, "height", a.contains("width") ? p.w : 512);
    p.seed = u32(mix_bits(u32(tooling_detail::arg_int(a, "seed", 0))) ^
                 mix_bits(u32(static_cast<std::int64_t>(tooling_detail::arg_int(a, "seed", 0)) >> 32) + 0x51ed27u));
    p.base = preset->base;
    p.accent = preset->accent;
    if (a.contains("color")) p.base = from_color(colour_arg(ctx.command.c_str(), a["color"], ctx.prefix + "/color"));
    if (a.contains("accent"))
        p.accent = from_color(colour_arg(ctx.command.c_str(), a["accent"], ctx.prefix + "/accent"));
    p.scale = number_arg(ctx, a, "scale", 1.0, 0.1, 10.0,
                         "1 is the preset's natural size; 2 makes every feature twice as big, 0.5 half as big.");
    p.rough = number_arg(ctx, a, "roughness", 0.5, 0.0, 1.0,
                         "0 is smooth and even, 1 is rough and uneven; 0.5 is the default.");
    p.vignette = number_arg(ctx, a, "vignette", preset->vignette, 0.0, 1.0, "0 is no darkened edge, 1 a strong one.");
    p.vignetteWidth = number_arg(
        ctx, a, "vignetteWidth", p.vignetteWidth, 0.005, 0.5,
        "A fraction of the picture's short side: 0.035 (the default) is a narrow worn edge, 0.17 a wide frame.");
    p.angle = number_arg(ctx, a, "angle", 0.0, -360.0, 360.0,
                         "Degrees: 0 runs from the top to the bottom, 90 from the left to the right.");
    p.tile = tooling_detail::arg_bool(a, "tileable", false);
    if (a.contains("plankCount") && !a["plankCount"].is_null()) {
        const Json& pc = a["plankCount"];
        if (!pc.is_number_integer() || pc.get<long long>() < 1 || pc.get<long long>() > 64)
            arg_error(ctx.command.c_str(), ctx.prefix + "/plankCount",
                      "expected a whole number of boards from 1 to 64.",
                      "It is how many boards are stacked from the top to the bottom of the picture; leave it out to "
                      "follow `scale`.");
        p.plankCount = int(pc.get<long long>());
    }
    p.plankLength = number_arg(ctx, a, "plankLength", p.plankLength, 0.0, 1.0,
                               "A fraction of the picture's width: 0 is boards that run from side to side, 0.5 is two "
                               "boards per row, 0.25 four.");
    p.gapWidth = number_arg(ctx, a, "gapWidth", p.gapWidth, 0.0, 0.2,
                            "A fraction of a board's width: 0.01 is a fine seam, 0.05 a wide gap.");
    p.gapDarkness = number_arg(ctx, a, "gapDarkness", p.gapDarkness, 0.0, 1.0,
                               "0 leaves the gaps the colour of the wood, 1 makes them as dark as the accent allows.");

    if (a.contains("courses") && !a["courses"].is_null()) {
        const Json& cr = a["courses"];
        if (!cr.is_number_integer() || cr.get<long long>() < 1 || cr.get<long long>() > 64)
            arg_error(ctx.command.c_str(), ctx.prefix + "/courses", "expected a whole number of rows from 1 to 64.",
                      "It is how many rows of bricks, tiles or plates are stacked from the top to the bottom of the "
                      "picture; leave it out to follow `scale`.");
        p.courses = int(cr.get<long long>());
    }
    p.jointWidth =
        number_arg(ctx, a, "jointWidth", p.jointWidth, 0.0, 0.5,
                   "A fraction of a course (brick), tile, plate, stone or panel: 0.03 is a fine joint, 0.12 a "
                   "thick mortar joint. Leave it out for the preset's own.");
    p.bond = enum_arg(ctx, a, "bond", kBonds, p.bond);
    p.pattern = enum_arg(ctx, a, "pattern", kPatterns, p.pattern);
    p.finish = enum_arg(ctx, a, "finish", kFinishes, p.finish);
    if (a.contains("panels") && !a["panels"].is_null()) {
        const Json& pn = a["panels"];
        if (!pn.is_number_integer() || pn.get<long long>() < 0 || pn.get<long long>() > 16)
            arg_error(ctx.command.c_str(), ctx.prefix + "/panels", "expected a whole number from 0 to 16.",
                      "It is how many formwork panels fit across the short side of the picture; 0 (the default) has no "
                      "seams and no tie holes.");
        p.panels = int(pn.get<long long>());
    }

    std::vector<std::string>& warnings = spec.warnings;
    if (p.tile && !preset->canTile) {
        warnings.push_back(std::format("tileable was ignored: a {} has an edge by nature. Use paper, wood, leather or "
                                       "another material preset to tile.",
                                       presetName));
        p.tile = false;
    }
    if (p.tile && a.contains("vignette") && p.vignette > 0 && presetName != "vignette") {
        warnings.push_back(
            "vignette was ignored: a darkened edge does not repeat. Leave tileable off for a page or a cover.");
        p.vignette = 0;
    } else if (p.tile && presetName != "vignette") {
        p.vignette = 0;  // the preset's own edge darkening (parchment) is for single pictures
    }
    if (presetName != "planks") {
        for (const char* key : {"plankCount", "plankLength", "gapWidth", "gapDarkness"})
            if (a.contains(key))
                warnings.push_back(std::string(key) + " only changes the planks preset; it was ignored.");
    }
    for (const OptionUse& opt : level_options()) {
        if (!a.contains(opt.key) || a[opt.key].is_null()) continue;
        if (std::find(opt.presets.begin(), opt.presets.end(), presetName) != opt.presets.end()) continue;
        warnings.push_back(std::string(opt.key) + " only changes the " + join(opt.presets, ", ") +
                           " presets; it was ignored.");
    }
    // jointWidth is accepted by these presets, but only some of their pictures have a joint to draw
    if (a.contains("jointWidth") && !a["jointWidth"].is_null()) {
        if (presetName == "concrete" && p.panels == 0)
            warnings.push_back(
                "jointWidth only changes the seams between formwork panels; with `panels` 0 there are none, so it "
                "was ignored. Set `panels` (1 to 16) to get seams.");
        else if (presetName == "metal" && p.finish != 0)
            warnings.push_back(
                std::format("jointWidth only changes the seams between the plates of `finish` \"plates\"; "
                            "\"{}\" has none, so it was ignored.",
                            kFinishes[std::size_t(p.finish)]));
    }
    if (a.contains("vignetteWidth") && !a["vignetteWidth"].is_null() && (presetName == "vignette" || p.vignette <= 0))
        warnings.push_back("vignetteWidth only matters when the edge is darkened (a `vignette` above 0 on a preset "
                           "other than vignette, not tileable); it was ignored.");
    if (p.angle != 0 && presetName != "gradient")
        warnings.push_back("angle only turns the gradient preset; it was ignored.");

    spec.seedArg = tooling_detail::arg_int(a, "seed", 0);
    Json used = Json::object({{"preset", presetName},
                              {"width", p.w},
                              {"height", p.h},
                              {"seed", spec.seedArg},
                              {"scale", p.scale},
                              {"roughness", p.rough}});
    if (a.contains("color")) used["color"] = a["color"];
    if (a.contains("accent")) used["accent"] = a["accent"];
    if (p.tile) used["tileable"] = true;
    if (p.vignette > 0 && presetName != "vignette") {
        used["vignette"] = p.vignette;
        used["vignetteWidth"] = p.vignetteWidth;
    }
    if (presetName == "gradient") used["angle"] = p.angle;
    if (presetName == "planks") {
        if (p.plankCount > 0) used["plankCount"] = p.plankCount;
        used["plankLength"] = p.plankLength;
        used["gapWidth"] = p.gapWidth;
        used["gapDarkness"] = p.gapDarkness;
    }
    for (const OptionUse& opt : level_options()) {
        if (!a.contains(opt.key) || a[opt.key].is_null()) continue;
        if (std::find(opt.presets.begin(), opt.presets.end(), presetName) != opt.presets.end())
            used[opt.key] = a[opt.key];
    }
    spec.used = std::move(used);
    return spec;
}

Canvas paint_texture(const TextureSpec& spec) {
    const Params& p = spec.p;
    Grid grid;
    grid.w = p.w;
    grid.h = p.h;
    grid.tile = p.tile;
    grid.seed = p.seed;
    Canvas canvas(p.w, p.h, p.tile);
    spec.preset->draw(canvas, p, grid);
    if (p.vignette > 0 && spec.presetName != "vignette") apply_edge_vignette(canvas, p, grid, p.vignette);
    return canvas;
}

Json generate_texture(const std::string& projectDir, const Json& a) {
    if (!a.is_object())
        fail("invalid_argument", "assets.generate_texture expects an object.",
             "See the description of the command for the fields.");
    std::vector<std::string> keys = kPictureKeys;
    keys.insert(keys.end(), {"path", "normalMap", "normalStrength", "overwrite", "author"});
    check_arg_keys(kCommand, a, "", keys);
    const ArgCtx ctx;
    const std::string rel = checked_png_path(tooling_detail::arg_string(a, "path", true));
    const bool overwrite = tooling_detail::arg_bool(a, "overwrite", false);
    TextureSpec spec = parse_texture_spec(ctx, a);
    const std::string& presetName = spec.presetName;
    const Params& p = spec.p;
    const bool wantNormal = tooling_detail::arg_bool(a, "normalMap", false);
    const double normalStrength =
        number_arg(ctx, a, "normalStrength", 3.0, 0.1, 20.0, "3 is a clear relief; 1 is subtle, 10 is deep.");
    const std::string author = tooling_detail::arg_string(a, "author", false, "factoria");

    std::vector<std::string> warnings = spec.warnings;
    if (wantNormal && (presetName == "gradient" || presetName == "radial" || presetName == "vignette"))
        warnings.push_back("a gradient has no relief, so its normal map is flat.");

    std::string normalRel;
    if (wantNormal) {
        const std::string stem = rel.substr(0, rel.size() - 4);
        normalRel = checked_png_path(stem + "_n.png");
    }
    // The places it writes are judged before the picture is painted (and also with overwrite): managed folders and links out are refused.
    for (const std::string& f : {rel, normalRel})
        if (!f.empty()) (void)project_write_file(projectDir, f);
    if (!overwrite) {
        for (const std::string& f : {rel, normalRel}) {
            std::error_code ec;
            if (!f.empty() && stdfs::exists(project_write_file(projectDir, f), ec))
                fail("exists", "'" + f + "' already exists.",
                     "Pass overwrite: true to replace it, or choose another `path`.");
        }
    }
    require_usable_manifest(projectDir);

    const Canvas canvas = paint_texture(spec);
    const Image image = to_image(canvas, p.seed, !spec.preset->textured);

    const long seedArg = spec.seedArg;
    const std::string notes =
        "Procedural texture from assets.generate_texture " + spec.used.dump() + ". Same arguments, same picture.";
    const Json recipe = make_recipe(projectDir, kCommand, recipe_args(a, {{"path", rel}, {"seed", seedArg}}), {});
    auto provenance_for = [&](const std::string& extra) {
        return Json::object({{"origin", "original"},
                             {"ai", false},
                             {"kind", "image"},
                             {"provider", "factoria assets.generate_texture"},
                             {"seed", seedArg},
                             {"license", "CC0-1.0"},
                             {"author", author},
                             {"notes", notes + extra},
                             {"date", assets::today()},
                             {"recipe", recipe}});
    };
    const Json provenance = provenance_for("");
    write_png_asset(projectDir, rel, image, provenance);
    Json result = Json::object({{"path", rel},
                                {"preset", presetName},
                                {"width", p.w},
                                {"height", p.h},
                                {"seed", seedArg},
                                {"tileable", p.tile},
                                {"provenance", provenance}});
    if (wantNormal) {
        write_png_asset(projectDir, normalRel, normal_map(canvas, normalStrength),
                        provenance_for(" This is its tangent-space normal map (+Y up)."));
        result["normalMap"] = normalRel;
    }
    if (!warnings.empty()) result["warnings"] = warnings;
    result["$image"] = Json::object({{"path", project_file(projectDir, rel).string()}, {"mimeType", "image/png"}});
    Json next = Json::array({"Use it as a Sprite texture (Sprite.texture \"" + rel +
                             "\"), a MeshRenderer texture or a background; look at the picture in this result and "
                             "change the arguments if it is not what you want."});
    if (p.tile)
        next.push_back(
            "It tiles: repeat it with several Sprites side by side, or MeshRenderer.uvScale on a 3D surface.");
    if (wantNormal)
        next.push_back("Set Sprite.normalMap to \"" + normalRel +
                       "\" with lit: true (and a Light2D), or MeshRenderer.normalMap, for relief under light.");
    next.push_back("Another take: change `seed`. A different material: change `preset`, `color` and `accent`.");
    result["nextSteps"] = next;
    return result;
}

}  // namespace

Image procedural_texture_image(const Json& args, const std::string& command, const std::string& pointer,
                               std::vector<std::string>& warnings) {
    TextureSpec spec = parse_texture_spec({command, pointer}, args);
    warnings.insert(warnings.end(), spec.warnings.begin(), spec.warnings.end());
    return to_image(paint_texture(spec), spec.p.seed, !spec.preset->textured);
}

void check_procedural_texture_args(const Json& args, const std::string& command, const std::string& pointer) {
    check_arg_keys(command.c_str(), args, pointer, kPictureKeys);
    if (!args.contains("preset"))
        arg_error(command.c_str(), pointer, "missing 'preset'.", "Presets: " + join(preset_names(), ", ") + ".");
    (void)parse_texture_spec({command, pointer}, args);
}

void register_texture_command(CommandRegistry& registry, const std::string& projectDir) {
    std::string presets;
    for (const Preset& p : kPresets)
        presets += std::string("\n- ") + p.name + ": " + p.what + " (default colours " + p.palette + ").";
    CommandInfo info;
    info.name = kCommand;
    info.category = "assets";
    info.readOnly = false;
    info.summary =
        "Make a material texture (paper, parchment, wood, planks, leather, fabric, stone, brick, tiles, cobble, "
        "concrete, plaster, metal, dirt, bark, leaf, grass, moss, pebbles, strata, noise, gradient, vignette) offline: "
        "a seeded PNG, no provider and no key.";
    info.description =
        "Paints a procedural texture at `path` (under assets/, ending in .png) with no AI provider and no "
        "key: free, offline and seeded (the same arguments give the same picture with the same build of "
        "factoria; another `seed` is another take of the material). Use it for backgrounds, desks, book "
        "covers and pages, floors, walls and surfaces when no image provider is configured "
        "(assets.generate_image would fail with no_provider), or when you want a flat material you can tune. "
        "It makes surfaces, not drawings: for a picture of a subject (a portrait, an icon, an ornament) write an SVG "
        "and call assets.rasterize_svg. Records provenance in assets.json. Look at the picture in the result and "
        "adjust. " FA_COMMAND_DETAILS
        "Tuning: `color` and `accent` recolour it, `scale` makes the features bigger or smaller, `roughness` goes "
        "from smooth and even (0) to worn and uneven (1), `tileable` makes the picture repeat with no seam, "
        "`normalMap` also writes a tangent-space normal map next to it (`<name>_n.png`, +Y up) for lit "
        "sprites and 3D materials. Textures are lit from the upper left, so grooves and bumps read. The provenance "
        "entry is origin original, ai false, license CC0, with the arguments in the notes.\n"
        "Presets: " +
        presets +
        "\nExamples: "
        "{\"path\":\"assets/textures/desk.png\",\"preset\":\"planks\",\"width\":1280,\"height\":720,\"seed\":4} / "
        "{\"path\":\"assets/textures/"
        "long_planks.png\",\"preset\":\"planks\",\"plankCount\":7,\"plankLength\":0,\"gapWidth\":0.01} / "
        "{\"path\":\"assets/textures/"
        "cover.png\",\"preset\":\"leather\",\"color\":\"#5b2a1a\",\"accent\":\"#1d0d07\",\"normalMap\":true} / "
        "{\"path\":\"assets/textures/"
        "page.png\",\"preset\":\"parchment\",\"width\":640,\"height\":900,\"vignette\":0.6} / "
        "{\"path\":\"assets/textures/floor.png\",\"preset\":\"stone\",\"tileable\":true,\"scale\":2} / "
        "{\"path\":\"assets/textures/"
        "wall.png\",\"preset\":\"brick\",\"bond\":\"flemish\",\"courses\":12,\"tileable\":true} / "
        "{\"path\":\"assets/textures/deck.png\",\"preset\":\"metal\",\"finish\":\"tread\",\"tileable\":true}";
    info.inputSchema = Json::object(
        {{"type", "object"},
         {"required", Json::array({"path", "preset"})},
         {"additionalProperties", false},
         {"properties",
          Json::object(
              {{"path", Json::object({{"type", "string"},
                                      {"description", "Where to write the PNG, project-relative, under assets/ and "
                                                      "ending in .png, e.g. \"assets/textures/paper.png\"."}})},
               {"preset",
                Json::object({{"type", "string"},
                              {"enum", preset_names()},
                              {"description", "The material or pattern. See the list in the command description."}})},
               {"width", Json::object({{"type", "integer"},
                                       {"minimum", 8},
                                       {"maximum", kMaxSide},
                                       {"default", 512},
                                       {"description", "Width in pixels (up to 2048; tile it for larger areas)."}})},
               {"height",
                Json::object({{"type", "integer"},
                              {"minimum", 8},
                              {"maximum", kMaxSide},
                              {"description", "Height in pixels. Default: the width (512 when neither is given)."}})},
               {"seed", Json::object({{"type", "integer"},
                                      {"default", 0},
                                      {"description", "Chooses the take: the same arguments always give the same file; "
                                                      "change it for another sample of the material."}})},
               {"color",
                Json::object({{"description", "The main colour: \"#rrggbb\", \"#rrggbbaa\", a name like \"white\" or "
                                              "[r, g, b] in 0..1. Default: the preset's own (see the preset list). For "
                                              "vignette, the colour of the shade; for gradient, the start."}})},
               {"accent",
                Json::object({{"description", "The second colour (shadow, late wood, creases, joints, the far end of a "
                                              "gradient). Same formats as `color`. Default: the preset's own."}})},
               {"scale",
                Json::object(
                    {{"type", "number"},
                     {"minimum", 0.1},
                     {"maximum", 10},
                     {"default", 1},
                     {"description",
                      "Size of the features: 1 is the preset's natural size relative to the picture, 2 makes them "
                      "twice as big, 0.5 half as big (more planks, finer weave, smaller pebbles). For radial and "
                      "vignette it is the radius (1 reaches the corners); for gradient it stretches the ramp."}})},
               {"roughness",
                Json::object(
                    {{"type", "number"},
                     {"minimum", 0},
                     {"maximum", 1},
                     {"default", 0.5},
                     {"description",
                      "0 is smooth and even, 1 is worn and uneven (more stains, deeper creases, a rougher weave). For "
                      "vignette: the softness of the edge; for cellular: how irregular the cells are."}})},
               {"tileable",
                Json::object(
                    {{"type", "boolean"},
                     {"default", false},
                     {"description",
                      "Make the picture repeat with no seam at its edges. The material presets and the noises can; "
                      "gradient, radial and vignette have an edge by nature and ignore it (with a warning)."}})},
               {"vignette",
                Json::object({{"type", "number"},
                              {"minimum", 0},
                              {"maximum", 1},
                              {"description",
                               "Darkens the edge with a narrow, irregular worn border (a thumbed page, a burnt corner) "
                               "on any preset except gradient and radial; ignored when tileable. How strong: 0.5 for "
                               "parchment by default, 0 for the others. How wide: `vignetteWidth`. For the vignette "
                               "preset it is the alpha at the edge (default 0.85)."}})},
               {"vignetteWidth",
                Json::object({{"type", "number"},
                              {"minimum", 0.005},
                              {"maximum", 0.5},
                              {"description", "How wide the darkened edge is (see `vignette`), as a fraction of the "
                                              "picture's short side. Default 0.035: a narrow band whose inner edge is "
                                              "ragged, like wear. 0.1 is a visible frame; 0.17 gives the wide uniform "
                                              "frame that earlier versions drew. Ignored when no edge is darkened."}})},
               {"angle", Json::object({{"type", "number"},
                                       {"minimum", -360},
                                       {"maximum", 360},
                                       {"default", 0},
                                       {"description", "gradient only: direction in degrees. 0 runs from the top to "
                                                       "the bottom, 90 from the left to the right."}})},
               {"normalMap",
                Json::object({{"type", "boolean"},
                              {"default", false},
                              {"description", "Also write the tangent-space normal map of the same relief as <path "
                                              "without .png>_n.png (+X right, +Y up the picture, the convention of "
                                              "Sprite.normalMap and glTF), with its own provenance record."}})},
               {"normalStrength",
                Json::object(
                    {{"type", "number"},
                     {"minimum", 0.1},
                     {"maximum", 20},
                     {"default", 3},
                     {"description", "How deep the relief of the normal map is: 1 subtle, 3 clear, 10 deep."}})},
               {"plankCount",
                Json::object({{"type", "integer"},
                              {"minimum", 1},
                              {"maximum", 64},
                              {"description",
                               "planks only: how many boards are stacked from the top to the bottom of the picture "
                               "(each runs from left to right). Default: follows `scale` (6 at scale 1)."}})},
               {"plankLength",
                Json::object(
                    {{"type", "number"},
                     {"minimum", 0},
                     {"maximum", 1},
                     {"description",
                      "planks only (default 1): the length of a board as a fraction of the picture's width. 0 makes "
                      "every board run from side to side with no butt joint (a desk top); 1 (the default) gives each "
                      "row one joint, 0.5 two boards per row, 0.25 four. Joints are staggered row by row."}})},
               {"gapWidth",
                Json::object(
                    {{"type", "number"},
                     {"minimum", 0},
                     {"maximum", 0.2},
                     {"description", "planks only (default 0.015): the gap between boards as a fraction of a board's "
                                     "width (at least one pixel). 0.015 is a fine seam, 0.05 a wide gap."}})},
               {"gapDarkness",
                Json::object({{"type", "number"},
                              {"minimum", 0},
                              {"maximum", 1},
                              {"description",
                               "planks only (default 0.55): how dark the gaps are. 0 leaves them the colour of the "
                               "wood (only the bevel shows), 1 makes them nearly as dark as `accent` allows."}})},
               {"courses",
                Json::object(
                    {{"type", "integer"},
                     {"minimum", 1},
                     {"maximum", 64},
                     {"description",
                      "brick, tiles and metal (plates) only: how many rows of bricks, tiles or plates are stacked from "
                      "the top to the bottom of the picture. Default: follows `scale` (brick 8, tiles 4, plates 3 at "
                      "scale 1). A running or flemish brick bond and the hex tiles use an even number (an odd one is "
                      "rounded up); herringbone counts in groups of 4."}})},
               {"jointWidth",
                Json::object(
                    {{"type", "number"},
                     {"minimum", 0},
                     {"maximum", 0.5},
                     {"description",
                      "brick, tiles, cobble, concrete and metal only: the mortar, grout, gap or seam as a fraction of "
                      "a brick course, tile, plate, stone or formwork panel (at least two pixels for brick, tiles "
                      "and metal, 1.5 for concrete; cobble has no minimum). Default: brick 0.12, tiles 0.05, "
                      "cobble 0.10, concrete 0.012, metal 0.03. Concrete has seams only with `panels` above 0, "
                      "metal only with finish \"plates\"."}})},
               {"bond",
                Json::object({{"type", "string"},
                              {"enum", kBonds},
                              {"description", "brick only (default running): how the bricks are laid. running: every "
                                              "second course shifted by half a brick; stack: bricks in straight "
                                              "columns; flemish: stretchers and headers alternate in every course."}})},
               {"pattern",
                Json::object({{"type", "string"},
                              {"enum", kPatterns},
                              {"description", "tiles only (default square): the layout. square: a plain grid; hex: "
                                              "hexagons (regular when the picture's sides allow it, else squashed so "
                                              "that it still repeats); herringbone: 2 x 1 blocks at right angles."}})},
               {"finish",
                Json::object({{"type", "string"},
                              {"enum", kFinishes},
                              {"description", "metal only (default plates): plates are bolted plates with seams and "
                                              "rivets; brushed is a fine grain along the width; tread is a diamond "
                                              "tread plate."}})},
               {"panels",
                Json::object({{"type", "integer"},
                              {"minimum", 0},
                              {"maximum", 16},
                              {"description", "concrete only (default 0): how many formwork panels fit across the "
                                              "short side. Above 0 the panels get seams and four tie holes each; 0 is "
                                              "plain concrete."}})},
               {"overwrite", Json::object({{"type", "boolean"},
                                           {"default", false},
                                           {"description", "Replace the file when it already exists."}})},
               {"author",
                Json::object(
                    {{"type", "string"},
                     {"description", "Who gets the credit in the provenance record. Default: \"factoria\"."}})}})}});
    mark_paths(info.inputSchema, "write", {"path"});
    registry.add(info, [projectDir](const Json& args) { return generate_texture(projectDir, args); });
    // Capabilities (capability.h): a PNG (and its normal map) with their assets.json entries, in the project.
    declare_command_capabilities(registry, {{kCommand, capability_sets::writes_project()}});
}

}  // namespace fa::assets_detail
