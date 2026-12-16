#include "fa/core/world_map.h"

#include <algorithm>
#include <cmath>
#include <deque>
#include <format>
#include <limits>
#include <new>
#include <queue>

#include "fa/core/det_math.h"
#include "fa/core/jobs.h"

namespace fa {

namespace {

// The grid helpers and validation shared by the algorithms below.

std::string at_pointer(std::string_view pointer, std::string_view field) {
    std::string out(pointer);
    out += '/';
    out += field;
    return out;
}

Error bad(std::string_view where, const std::string& what, const std::string& fix) {
    return make_error(std::format("{}: {}", where.empty() ? std::string_view("/") : where, what), fix);
}

bool finite(float x) { return std::isfinite(x); }

// Checks `lo <= value <= hi` (finite); the error names the field, its pointer and the range.
Result<void> in_range(std::string_view pointer, std::string_view field, float value, float lo, float hi,
                      std::string_view what = {}) {
    if (!finite(value) || value < lo || value > hi)
        return bad(at_pointer(pointer, field),
                   std::format("{} is {}, outside {} to {}{}{}", field, value, lo, hi, what.empty() ? "" : ": ", what),
                   std::format("Set \"{}\" to a number from {} to {}.", field, lo, hi));
    return {};
}

std::uint64_t cell_count(int w, int h) { return (w > 0 && h > 0) ? std::uint64_t(w) * std::uint64_t(h) : 0; }

// The rainfall at height cell (x, y) of a heights grid: bilinear in the rainfall grid, uniform when it is absent.
float rain_at(const WorldGrid& rainfall, int x, int y, int w, int h) {
    if (rainfall.empty()) return kDefaultRainfall;
    const float u = w > 1 ? float(x) / float(w - 1) : 0.0f;
    const float v = h > 1 ? float(y) / float(h - 1) : 0.0f;
    return std::clamp(rainfall.sample(u, v), 0.0f, 1.0f);
}

Result<void> check_heights_and_rain(const WorldGrid& heights, const WorldGrid& rainfall) {
    if (auto r = validate_world_grid(heights, "heights"); !r) return r;
    if (!rainfall.empty())
        if (auto r = validate_world_grid(rainfall, "rainfall"); !r) return r;
    return {};
}

}  // namespace

// ------------------------------------------------------------------------------------------------------------ grids
float WorldGrid::at(int x, int y) const {
    if (w <= 0 || h <= 0 || v.size() < cell_count(w, h)) return 0.0f;
    x = std::clamp(x, 0, w - 1);
    y = std::clamp(y, 0, h - 1);
    return v[std::size_t(y) * std::size_t(w) + std::size_t(x)];
}

float WorldGrid::sample_at(float x, float y) const {
    if (w <= 0 || h <= 0 || v.size() < cell_count(w, h)) return 0.0f;
    // NaN compares false everywhere: treat it as the first sample rather than index with it.
    if (!(x > 0.0f)) x = 0.0f;
    if (!(y > 0.0f)) y = 0.0f;
    x = std::min(x, float(w - 1));
    y = std::min(y, float(h - 1));
    const int x0 = std::min(int(std::floor(x)), w - 1);
    const int y0 = std::min(int(std::floor(y)), h - 1);
    const int x1 = std::min(x0 + 1, w - 1);
    const int y1 = std::min(y0 + 1, h - 1);
    const float fx = x - float(x0);
    const float fy = y - float(y0);
    const float a = at(x0, y0), b = at(x1, y0), c = at(x0, y1), d = at(x1, y1);
    const float top = a + (b - a) * fx;
    const float bottom = c + (d - c) * fx;
    return top + (bottom - top) * fy;
}

float WorldGrid::sample(float u, float vv) const {
    return sample_at(u * float(std::max(w - 1, 0)), vv * float(std::max(h - 1, 0)));
}

Result<void> validate_world_grid(const WorldGrid& grid, std::string_view name) {
    if (grid.w < 2 || grid.h < 2 || grid.w > kMaxHeightfieldSide || grid.h > kMaxHeightfieldSide)
        return make_error(std::format("{} is {} x {} samples: a grid is 2 to {} samples on each side", name, grid.w,
                                      grid.h, kMaxHeightfieldSide),
                          grid.empty() ? "The grid is empty: load the picture first, or leave the optional map out."
                                       : "Use a smaller or larger painted map.");
    if (cell_count(grid.w, grid.h) > kMaxWorldGridSamples)
        return make_error(
            std::format("{} has {} x {} samples, more than the {} a world map accepts", name, grid.w, grid.h,
                        kMaxWorldGridSamples),
            "A painted map is small (256 x 256 is plenty); the detail is added at the terrain's resolution.");
    if (grid.v.size() != cell_count(grid.w, grid.h))
        return make_error(std::format("{} has {} values but {} x {} samples need {}", name, grid.v.size(), grid.w,
                                      grid.h, cell_count(grid.w, grid.h)),
                          "Fill exactly w * h values, row by row (row 0 = the north / top edge).");
    if (!finite(grid.cellSize) || !(grid.cellSize > 0.0f))
        return make_error(std::format("{} has cellSize {}: it must be a finite number above 0", name, grid.cellSize),
                          "cellSize is the distance in metres between neighbouring samples.");
    for (std::size_t i = 0; i < grid.v.size(); ++i)
        if (!finite(grid.v[i]))
            return make_error(std::format("{} has a value that is not finite at column {}, row {}", name,
                                          i % std::size_t(grid.w), i / std::size_t(grid.w)),
                              "Every sample must be a finite number.");
    return {};
}

WorldGrid make_world_grid(int w, int h, float cellSize, float value) {
    WorldGrid g;
    g.w = std::max(w, 0);
    g.h = std::max(h, 0);
    g.cellSize = cellSize;
    g.v.assign(std::size_t(cell_count(g.w, g.h)), value);
    return g;
}

Result<WorldGrid> world_grid_from_u16(std::span<const std::uint16_t> samples, int w, int h, float cellSize) {
    if (w < 0 || h < 0 || samples.size() != cell_count(w, h))
        return make_error(std::format("{} samples do not fill a {} x {} map", samples.size(), w, h),
                          "Pass exactly width * height samples, row by row (row 0 = top of the image).");
    WorldGrid g;
    g.w = w;
    g.h = h;
    g.cellSize = cellSize;
    g.v.resize(samples.size());
    for (std::size_t i = 0; i < samples.size(); ++i) g.v[i] = float(samples[i]) / 65535.0f;
    if (auto r = validate_world_grid(g, "the painted map"); !r) return r.error();
    return g;
}

// ---------------------------------------------------------------------------------------------------------- parameters
Result<void> validate_world_map_params(const WorldMapParams& p, std::string_view pointer) {
    if (!finite(p.size) || !(p.size > 0.0f) || p.size > 1.0e6f)
        return bad(at_pointer(pointer, "size"),
                   std::format("size is {}: the terrain side must be above 0 and at most 1e6 metres", p.size),
                   "Set \"size\" to the side of the terrain in metres, e.g. 2048.");
    if (!finite(p.heightScale) || !(p.heightScale > 0.0f) || p.heightScale > 1.0e5f)
        return bad(at_pointer(pointer, "heightScale"),
                   std::format("heightScale is {}: it must be above 0 and at most 1e5 metres", p.heightScale),
                   "Set \"heightScale\" to the height in metres of a white pixel, e.g. 400.");
    if (auto r = in_range(pointer, "seaLevel", p.seaLevel, 0.0f, 1.0f, "a fraction of heightScale"); !r) return r;
    if (auto r = in_range(pointer, "latitudeMin", p.latitudeMin, -90.0f, 90.0f); !r) return r;
    if (auto r = in_range(pointer, "latitudeMax", p.latitudeMax, -90.0f, 90.0f); !r) return r;
    if (p.latitudeMin > p.latitudeMax)
        return bad(at_pointer(pointer, "latitudeMin"),
                   std::format("latitudeMin {} is above latitudeMax {}", p.latitudeMin, p.latitudeMax),
                   "Give the south edge first: \"latitude\": [min, max], with min <= max (north is row 0, at max).");
    if (auto r = in_range(pointer, "windDirection", p.windDirection, 0.0f, 360.0f,
                          "a compass bearing the wind blows towards");
        !r)
        return r;
    if (auto r = in_range(pointer, "detailAmplitude", p.detailAmplitude, 0.0f, 1.0f, "a fraction of heightScale"); !r)
        return r;
    if (auto r = validate_noise_params(p.noise, at_pointer(pointer, "noise")); !r) return r;
    if (auto r = validate_hydraulic_params(p.hydraulic, at_pointer(pointer, "hydraulic")); !r) return r;
    if (auto r = validate_thermal_params(p.thermal, at_pointer(pointer, "thermal")); !r) return r;
    if (auto r = in_range(pointer, "riverThreshold", p.riverThreshold, 0.0f, 1.0f, "a fraction of all the rain"); !r)
        return r;
    if (auto r = in_range(pointer, "lakeMinDepth", p.lakeMinDepth, 0.0f, 1.0e5f); !r) return r;
    if (p.lakeMinCells < 1 || p.lakeMinCells > 1000000000)
        return bad(at_pointer(pointer, "lakeMinCells"),
                   std::format("lakeMinCells is {}: it must be 1 or more", p.lakeMinCells),
                   "Set \"lakeMinCells\" to the smallest basin, in samples, that becomes a lake.");
    if (auto r = in_range(pointer, "rainShadowStrength", p.rainShadowStrength, 0.0f, 1.0f); !r) return r;
    if (auto r = in_range(pointer, "rainShadowRange", p.rainShadowRange, 0.0f, 1.0f, "a fraction of the map side"); !r)
        return r;
    return {};
}

float latitude_of_row(const WorldMapParams& params, int row, int rows) {
    if (rows <= 1) return (params.latitudeMin + params.latitudeMax) * 0.5f;
    const float t = float(std::clamp(row, 0, rows - 1)) / float(rows - 1);
    return params.latitudeMax + (params.latitudeMin - params.latitudeMax) * t;
}

int refine_detail_halo(const WorldMapParams& params) {
    // What the erosion of one tile reaches beyond it: the thermal erosion reads 3 samples away in every iteration, and a
    // droplet walks at most maxLifetime samples and its brush and bilinear corner reach radius + 2 more (see compute_region).
    if (!params.erode) return 0;
    std::int64_t reach = 3 * std::int64_t(params.thermal.iterations);
    if (params.hydraulic.droplets > 0)
        reach += std::int64_t(params.hydraulic.maxLifetime) + std::int64_t(params.hydraulic.radius) + 2;
    return int(std::min<std::int64_t>(reach, 1 << 20));
}

float sculpt_delta_metres(std::uint16_t sample, float heightScale) {
    return (float(int(sample) - int(kSculptNeutral)) * heightScale) / 65535.0f;
}

// ------------------------------------------------------------------------------------------------------------- detail
// The detail pipeline, in four steps, every one a pure function of the position and the parameters:
//  1. PRE-FIELD. Sample (x, y) is max(0, bilinear(base, u, v) x heightScale + detailAmplitude x heightScale x noise(x x cell,
//     y x cell)): the painting is the low frequency, the seeded fBm noise the high one. No state: the same value however it
//     is asked for.
//  2. DROPLETS, per TILE. The map is cut into tiles of kWorldMapTile cells (the last one also owns the final sample line).
//     Every tile throws its own droplets (hydraulic.droplets x start area / 1024^2, at least 1) from a PCG stream seeded
//     with the seed and the tile's (column, row), starting only inside the tile, on a copy of the PRE-FIELD in the tile's
//     window (the tile grown by what a droplet can reach: maxLifetime + radius + 2 samples, clamped to the grid). What the
//     droplets did to the window (after - before) is the tile's DELTA. The height of a sample is the pre-field plus the
//     deltas of every tile whose window holds it, added in tile order (row by row): no seam between tiles, and a tile's delta
//     does not depend on the order the tiles run.
//  3. THERMAL. Thermal erosion of the whole field. One pass reads three samples away (ratio, accept, take), so one iteration
//     reaches 3 samples: a window grown by 3 x iterations gives the whole-grid result for the samples inside it.
//  4. The rectangle asked for is cut out.
// The whole map is step 2 for every tile and step 3 once; a rectangle is the same code on the tiles whose window reaches
// the rectangle grown for step 3. Both add the same deltas in the same order to the same pre-field values, so they agree bit
// for bit (tested with an interior, an edge and a not tile-aligned rectangle).
namespace {

std::uint64_t splitmix64(std::uint64_t x) {
    x += 0x9E3779B97F4A7C15ULL;
    x = (x ^ (x >> 30)) * 0xBF58476D1CE4E5B9ULL;
    x = (x ^ (x >> 27)) * 0x94D049BB133111EBULL;
    return x ^ (x >> 31);
}

struct Geometry {
    int samples = 0;
    int tiles = 1;  // tiles per side
    int th = 0;     // samples the thermal erosion of a window reaches (0 without erosion)
    int hy = 0;     // samples a droplet reaches around its tile (0 without droplets)
    bool hydraulic = false;
};

Geometry make_geometry(const WorldMapParams& p, int samples) {
    Geometry g;
    g.samples = samples;
    g.tiles = std::max(1, (samples - 1 + kWorldMapTile - 1) / kWorldMapTile);
    if (p.erode) {
        g.th = int(std::min<std::int64_t>(3 * std::int64_t(p.thermal.iterations), samples));
        g.hydraulic = p.hydraulic.droplets > 0;
        if (g.hydraulic) g.hy = p.hydraulic.maxLifetime + p.hydraulic.radius + 2;
    }
    return g;
}

// The start range [s0, s1) of tile t along one axis, and its window [lo, hi] (inclusive).
int tile_s0(const Geometry&, int t) { return t * kWorldMapTile; }
int tile_s1(const Geometry& g, int t) { return std::min((t + 1) * kWorldMapTile, g.samples - 1); }
int tile_lo(const Geometry& g, int t) { return std::max(0, tile_s0(g, t) - g.hy); }
int tile_hi(const Geometry& g, int t) { return std::min(g.samples - 1, tile_s1(g, t) + g.hy); }
// The samples a tile owns along one axis: [first, end).
int owned_first(const Geometry& g, int t) { return tile_s0(g, t); }
int owned_end(const Geometry& g, int t) { return t == g.tiles - 1 ? g.samples : (t + 1) * kWorldMapTile; }

std::int64_t tile_droplets(const WorldMapParams& p, const Geometry& g, int tx, int ty) {
    if (!g.hydraulic) return 0;
    const std::int64_t area =
        std::int64_t(tile_s1(g, tx) - tile_s0(g, tx)) * std::int64_t(tile_s1(g, ty) - tile_s0(g, ty));
    if (area <= 0) return 0;
    return std::max<std::int64_t>(1, p.hydraulic.droplets * area / (std::int64_t(1024) * 1024));
}

std::uint64_t tile_seed(const WorldMapParams& p, int tx, int ty) {
    return splitmix64(splitmix64(p.seed ^ 0xA0761D6478BD642FULL) + ((std::uint64_t(ty) << 32) | std::uint64_t(tx)));
}

// The tiles along one axis whose window overlaps [a0, a1] (inclusive), ascending.
std::vector<int> tiles_reaching(const Geometry& g, int a0, int a1) {
    std::vector<int> out;
    for (int t = 0; t < g.tiles; ++t)
        if (tile_lo(g, t) <= a1 && tile_hi(g, t) >= a0) out.push_back(t);
    return out;
}

WorldRect grown(WorldRect r, int by, int samples) {
    const int x0 = std::max(0, r.x - by), y0 = std::max(0, r.y - by);
    const int x1 = std::min(samples, r.x + r.w + by), y1 = std::min(samples, r.y + r.h + by);
    return WorldRect{x0, y0, x1 - x0, y1 - y0};
}

Result<void> check_refine(const WorldGrid& base, const WorldMapParams& params, int samples) {
    if (auto r = validate_world_grid(base, "the painted elevation"); !r) return r;
    if (auto r = validate_world_map_params(params); !r) return r;
    if (samples < 2 || samples > kMaxHeightfieldSide)
        return make_error(
            std::format("samples is {}: a terrain is 2 to {} samples on each side", samples, kMaxHeightfieldSide),
            "Terrain commands use 2^k + 1 samples (33, 65, ... 4097).");
    const std::uint64_t cells = cell_count(samples, samples);
    if (cells > kMaxWorldGridSamples)
        return make_error(std::format("{} x {} samples is more than the {} a world map computes", samples, samples,
                                      kMaxWorldGridSamples),
                          "Use a lower resolution (4097 x 4097 is the usual largest).");
    if (params.detailAmplitude > 0.0f && noise_fill_work(samples, samples, params.noise) > kMaxNoiseFillWork)
        return make_error(
            std::format("the detail noise needs {} evaluations for {} x {} samples, more than the {} allowed",
                        noise_fill_work(samples, samples, params.noise), samples, samples, kMaxNoiseFillWork),
            "Use fewer noise octaves (/noise/octaves), no domain warp, or fewer samples.");
    if (params.erode) {
        const Geometry g = make_geometry(params, samples);
        std::uint64_t steps = 0;
        for (int ty = 0; ty < g.tiles; ++ty)
            for (int tx = 0; tx < g.tiles; ++tx)
                steps += std::uint64_t(tile_droplets(params, g, tx, ty)) * std::uint64_t(params.hydraulic.maxLifetime);
        if (steps > kMaxHydraulicSteps)
            return make_error(
                std::format(
                    "the droplets of a {} x {} terrain are {} steps (hydraulic.droplets per 1024 x 1024 samples "
                    "x maxLifetime x the area), more than the {} allowed",
                    samples, samples, steps, kMaxHydraulicSteps),
                "Use fewer droplets (/hydraulic/droplets is per 1024 x 1024 samples), a shorter maxLifetime or fewer "
                "samples; droplet erosion runs on one thread to keep the result identical on every machine.");
        if (thermal_work(samples, samples, params.thermal) > kMaxThermalWork)
            return make_error(
                std::format("the thermal erosion of a {} x {} terrain is {} cell updates, more than the {} allowed",
                            samples, samples, thermal_work(samples, samples, params.thermal), kMaxThermalWork),
                "Use fewer thermal iterations (/thermal/iterations) or fewer samples.");
        if (cells * (3u * sizeof(float)) > kMaxErosionScratchBytes)
            return make_error(
                std::format("the thermal erosion of {} x {} samples needs more than {} MB of working memory", samples,
                            samples, kMaxErosionScratchBytes / (1024 * 1024)),
                "Use fewer samples (about 9000 x 9000 at most with erosion) or switch \"erode\" off.");
    }
    return {};
}

// The pre-field over `box`, row by row.
Result<void> fill_pre(const WorldGrid& base, const WorldMapParams& p, int samples, WorldRect box,
                      std::vector<float>& out) {
    out.resize(std::size_t(cell_count(box.w, box.h)));
    NoiseParams np = p.noise;
    np.seed = splitmix64(p.seed ^ 0xD1B54A32D192ED03ULL);
    const float cs = p.size / float(samples - 1);
    const float amp = p.detailAmplitude * p.heightScale;
    const float inv = 1.0f / float(samples - 1);
    const std::size_t grain = std::size_t(std::max(1, 4096 / box.w));
    return jobs::parallel_for("world_map.detail", std::size_t(box.h), grain, [&](const jobs::Chunk& c) {
        for (std::size_t j = c.begin; j < c.end; ++j) {
            const int y = box.y + int(j);
            const float v = float(y) * inv;
            for (int i = 0; i < box.w; ++i) {
                const int x = box.x + i;
                float height = base.sample(float(x) * inv, v) * p.heightScale;
                if (amp > 0.0f) height += amp * sample_noise_2d(np, float(x) * cs, float(y) * cs);
                out[j * std::size_t(box.w) + std::size_t(i)] = height > 0.0f ? height : 0.0f;
            }
        }
    });
}

// The refined heights of `rect` (inside 0 .. samples), see the pipeline above.
Result<WorldGrid> compute_region(const WorldGrid& base, const WorldMapParams& p, int samples, WorldRect rect) {
    const Geometry g = make_geometry(p, samples);
    const float cs = p.size / float(samples - 1);
    const WorldRect tw = p.erode ? grown(rect, g.th, samples) : rect;  // what the thermal erosion needs
    std::vector<int> xs, ys;
    WorldRect box = tw;
    if (g.hydraulic) {
        xs = tiles_reaching(g, tw.x, tw.x + tw.w - 1);
        ys = tiles_reaching(g, tw.y, tw.y + tw.h - 1);
        int x0 = tw.x, y0 = tw.y, x1 = tw.x + tw.w - 1, y1 = tw.y + tw.h - 1;
        for (int t : xs) {
            x0 = std::min(x0, tile_lo(g, t));
            x1 = std::max(x1, tile_hi(g, t));
        }
        for (int t : ys) {
            y0 = std::min(y0, tile_lo(g, t));
            y1 = std::max(y1, tile_hi(g, t));
        }
        box = WorldRect{x0, y0, x1 - x0 + 1, y1 - y0 + 1};
    }
    std::vector<float> pre;
    if (auto r = fill_pre(base, p, samples, box, pre); !r) return r.error();

    std::vector<float> field(std::size_t(cell_count(tw.w, tw.h)));
    for (int y = 0; y < tw.h; ++y)
        std::copy_n(pre.begin() +
                        std::ptrdiff_t(std::size_t(tw.y - box.y + y) * std::size_t(box.w) + std::size_t(tw.x - box.x)),
                    std::size_t(tw.w), field.begin() + std::ptrdiff_t(std::size_t(y) * std::size_t(tw.w)));

    if (g.hydraulic) {
        std::vector<float> before, after;
        for (int ty : ys) {
            for (int tx : xs) {
                const std::int64_t n = tile_droplets(p, g, tx, ty);
                if (n <= 0) continue;
                const WorldRect win{tile_lo(g, tx), tile_lo(g, ty), tile_hi(g, tx) - tile_lo(g, tx) + 1,
                                    tile_hi(g, ty) - tile_lo(g, ty) + 1};
                before.resize(std::size_t(cell_count(win.w, win.h)));
                for (int y = 0; y < win.h; ++y)
                    std::copy_n(pre.begin() + std::ptrdiff_t(std::size_t(win.y - box.y + y) * std::size_t(box.w) +
                                                             std::size_t(win.x - box.x)),
                                std::size_t(win.w),
                                before.begin() + std::ptrdiff_t(std::size_t(y) * std::size_t(win.w)));
                after = before;
                HydraulicErosionParams hp = p.hydraulic;
                hp.seed = tile_seed(p, tx, ty);
                hp.droplets = n;
                const HydraulicStart start{tile_s0(g, tx) - win.x, tile_s0(g, ty) - win.y,
                                           tile_s1(g, tx) - tile_s0(g, tx), tile_s1(g, ty) - tile_s0(g, ty)};
                auto er = erode_hydraulic(HeightfieldView{after, win.w, win.h, cs}, hp, {}, start);
                if (!er) return er.error();
                // Add the tile's delta where the window meets the rectangle the thermal erosion needs.
                const int x0 = std::max(win.x, tw.x), x1 = std::min(win.x + win.w, tw.x + tw.w);
                const int y0 = std::max(win.y, tw.y), y1 = std::min(win.y + win.h, tw.y + tw.h);
                for (int y = y0; y < y1; ++y)
                    for (int x = x0; x < x1; ++x) {
                        const std::size_t wi = std::size_t(y - win.y) * std::size_t(win.w) + std::size_t(x - win.x);
                        field[std::size_t(y - tw.y) * std::size_t(tw.w) + std::size_t(x - tw.x)] +=
                            after[wi] - before[wi];
                    }
            }
        }
    }
    pre = std::vector<float>();
    if (p.erode && g.th > 0 && tw.w >= 2 && tw.h >= 2) {
        auto er = erode_thermal(HeightfieldView{field, tw.w, tw.h, cs}, p.thermal);
        if (!er) return er.error();
    }

    WorldGrid out;
    out.w = rect.w;
    out.h = rect.h;
    out.cellSize = cs;
    out.v.resize(std::size_t(cell_count(rect.w, rect.h)));
    for (int y = 0; y < rect.h; ++y)
        std::copy_n(field.begin() +
                        std::ptrdiff_t(std::size_t(rect.y - tw.y + y) * std::size_t(tw.w) + std::size_t(rect.x - tw.x)),
                    std::size_t(rect.w), out.v.begin() + std::ptrdiff_t(std::size_t(y) * std::size_t(rect.w)));
    for (float& v : out.v)
        if (!(v > 0.0f)) v = 0.0f;  // the droplet brush can dig below 0 where the land is flat at 0
    return out;
}

Error out_of_memory(std::string_view what) {
    return make_error(std::format("out of memory while computing {}", what),
                      "Use a smaller grid: the memory is a few bytes per sample of the terrain.");
}

}  // namespace

Result<WorldGrid> refine_detail(const WorldGrid& base, const WorldMapParams& params, int samples) {
    if (auto r = check_refine(base, params, samples); !r) return r.error();
    try {
        return compute_region(base, params, samples, WorldRect{0, 0, samples, samples});
    } catch (const std::bad_alloc&) {
        return out_of_memory("the detail");
    }
}

Result<WorldGrid> refine_detail_tile(const WorldGrid& base, const WorldMapParams& params, int samples, WorldRect rect) {
    if (auto r = check_refine(base, params, samples); !r) return r.error();
    if (rect.empty() || rect.x < 0 || rect.y < 0 || std::int64_t(rect.x) + rect.w > samples ||
        std::int64_t(rect.y) + rect.h > samples)
        return make_error(std::format("the tile x {}, y {}, {} x {} does not lie inside the {} x {} samples", rect.x,
                                      rect.y, rect.w, rect.h, samples, samples),
                          "A tile is a non-empty rectangle of sample columns and rows inside 0 .. samples.");
    try {
        return compute_region(base, params, samples, rect);
    } catch (const std::bad_alloc&) {
        return out_of_memory("the detail of a tile");
    }
}

Result<std::vector<WorldRect>> refine_detail_affected_tiles(const WorldMapParams& params, int samples, int baseW,
                                                            int baseH, WorldRect changed) {
    if (auto r = validate_world_map_params(params); !r) return r.error();
    if (samples < 2 || samples > kMaxHeightfieldSide)
        return make_error(
            std::format("samples is {}: a terrain is 2 to {} samples on each side", samples, kMaxHeightfieldSide),
            "Terrain commands use 2^k + 1 samples (33, 65, ... 4097).");
    if (baseW < 2 || baseH < 2)
        return make_error(std::format("the painted map is {} x {} pixels: it has at least 2 x 2", baseW, baseH),
                          "Pass the size of the painted elevation grid.");
    if (changed.empty() || changed.x < 0 || changed.y < 0 || std::int64_t(changed.x) + changed.w > baseW ||
        std::int64_t(changed.y) + changed.h > baseH)
        return make_error(
            std::format("the changed pixels x {}, y {}, {} x {} do not lie inside the {} x {} painted map", changed.x,
                        changed.y, changed.w, changed.h, baseW, baseH),
            "Pass a non-empty rectangle of painted-map pixels inside 0 .. width and 0 .. height.");
    const Geometry g = make_geometry(params, samples);
    // The pixels' bilinear footprint: pixel i is read by the samples with u in ((i - 1) / (W - 1), (i + 1) / (W - 1)); one
    // more sample on each side keeps float rounding of the lookup inside.
    auto lo = [&](int pixel, int pixels) {
        const std::int64_t num = std::int64_t(pixel - 1) * (samples - 1);
        return int(std::clamp<std::int64_t>(num / (pixels - 1) - 1, 0, samples - 1));
    };
    auto hi = [&](int pixel, int pixels) {
        const std::int64_t num = std::int64_t(pixel + 1) * (samples - 1);
        return int(std::clamp<std::int64_t>((num + pixels - 2) / (pixels - 1) + 1, 0, samples - 1));
    };
    int x0 = lo(changed.x, baseW), x1 = hi(changed.x + changed.w - 1, baseW);
    int y0 = lo(changed.y, baseH), y1 = hi(changed.y + changed.h - 1, baseH);
    if (g.hydraulic) {  // the delta of every tile whose window holds a changed sample changes
        const std::vector<int> xs = tiles_reaching(g, x0, x1), ys = tiles_reaching(g, y0, y1);
        for (int t : xs) {
            x0 = std::min(x0, tile_lo(g, t));
            x1 = std::max(x1, tile_hi(g, t));
        }
        for (int t : ys) {
            y0 = std::min(y0, tile_lo(g, t));
            y1 = std::max(y1, tile_hi(g, t));
        }
    }
    x0 = std::max(0, x0 - g.th);
    y0 = std::max(0, y0 - g.th);
    x1 = std::min(samples - 1, x1 + g.th);
    y1 = std::min(samples - 1, y1 + g.th);
    std::vector<WorldRect> out;
    for (int ty = 0; ty < g.tiles; ++ty) {
        if (owned_end(g, ty) <= y0 || owned_first(g, ty) > y1) continue;
        for (int tx = 0; tx < g.tiles; ++tx) {
            if (owned_end(g, tx) <= x0 || owned_first(g, tx) > x1) continue;
            out.push_back(WorldRect{owned_first(g, tx), owned_first(g, ty), owned_end(g, tx) - owned_first(g, tx),
                                    owned_end(g, ty) - owned_first(g, ty)});
        }
    }
    return out;
}

// ----------------------------------------------------------------------------------------------------------- water
// What the water functions share. Costs (n = samples of the grid, at most kMaxWorldGridSamples): the priority-flood is
// O(n log n) in the cells it holds in its frontier (about 100 to 200 ns a sample: a 4097 x 4097 grid takes a few seconds),
// everything else O(n). Memory is about 17 bytes a sample while accumulating (1.1 GB at the 2^26 cap, 0.3 GB at 4097 x
// 4097); an allocation that fails is reported as an error. Nothing here runs on more than one thread except the
// per-row passes, which write only their own rows, so the result never depends on the thread count.
namespace {

constexpr int kDx[8] = {0, 1, 1, 1, 0, -1, -1, -1};  // N, NE, E, SE, S, SW, W, NW
constexpr int kDy[8] = {-1, -1, 0, 1, 1, 1, 0, -1};
// The most rivers and river points trace_rivers returns (a deterministic count: raise riverThreshold when it is hit).
constexpr std::size_t kMaxRiverPaths = 65536;
constexpr std::size_t kMaxRiverCells = std::size_t(1) << 24;

// Priority-flood (Barnes et al.): `filled` is each cell raised to the level its water would spill over, with the map
// edge as the outlet. With `epsilon`, a raised cell is one float step above the cell that reached it first, so a filled
// depression and a flat area slope strictly down to their outlet (every cell has a strictly lower neighbour except the
// edge); without it a depression is exactly flat at its spill level. Ties in the queue go to the cell queued first, so
// the result is deterministic.
void priority_flood(const WorldGrid& g, bool epsilon, std::vector<float>& filled) {
    const int w = g.w, h = g.h;
    const std::size_t n = std::size_t(cell_count(w, h));
    filled.assign(n, 0.0f);
    std::vector<std::uint8_t> closed(n, 0);
    struct Item {
        float level;
        std::uint32_t order, idx;
    };
    auto later = [](const Item& a, const Item& b) {
        return a.level > b.level || (a.level == b.level && a.order > b.order);
    };
    std::priority_queue<Item, std::vector<Item>, decltype(later)> open(later);
    std::deque<std::uint32_t> pit;
    std::uint32_t seq = 0;
    auto seed_cell = [&](int x, int y) {
        const std::size_t i = std::size_t(y) * std::size_t(w) + std::size_t(x);
        closed[i] = 1;
        filled[i] = g.v[i];
        open.push({g.v[i], seq++, std::uint32_t(i)});
    };
    for (int x = 0; x < w; ++x) seed_cell(x, 0);
    for (int y = 1; y < h - 1; ++y) {
        seed_cell(0, y);
        seed_cell(w - 1, y);
    }
    for (int x = 0; x < w; ++x) seed_cell(x, h - 1);
    while (!pit.empty() || !open.empty()) {
        std::uint32_t c;
        if (!pit.empty()) {
            c = pit.front();
            pit.pop_front();
        } else {
            c = open.top().idx;
            open.pop();
        }
        const int cx = int(c % std::uint32_t(w)), cy = int(c / std::uint32_t(w));
        const float level = filled[c];
        for (int k = 0; k < 8; ++k) {
            const int nx = cx + kDx[k], ny = cy + kDy[k];
            if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
            const std::size_t ni = std::size_t(ny) * std::size_t(w) + std::size_t(nx);
            if (closed[ni]) continue;
            closed[ni] = 1;
            if (g.v[ni] <= level) {
                filled[ni] = epsilon ? std::nextafter(level, std::numeric_limits<float>::infinity()) : level;
                pit.push_back(std::uint32_t(ni));
            } else {
                filled[ni] = g.v[ni];
                open.push({g.v[ni], seq++, std::uint32_t(ni)});
            }
        }
    }
}

// The D8 drainage: for every cell the index of its lowest neighbour on the filled surface (ties: the first of N, NE, E, SE,
// S, SW, W, NW), or -1 for a map-edge cell, which is an outlet.
Result<std::vector<std::int32_t>> compute_down(const WorldGrid& g) {
    std::vector<float> filled;
    priority_flood(g, true, filled);
    const int w = g.w, h = g.h;
    std::vector<std::int32_t> down(filled.size(), -1);
    auto r = jobs::parallel_for(
        "world_map.drainage", std::size_t(h), std::size_t(std::max(1, 65536 / w)), [&](const jobs::Chunk& c) {
            for (std::size_t j = c.begin; j < c.end; ++j) {
                const int y = int(j);
                if (y == 0 || y == h - 1) continue;
                for (int x = 1; x < w - 1; ++x) {
                    const std::size_t i = j * std::size_t(w) + std::size_t(x);
                    std::int32_t best = -1;
                    float bestV = filled[i];
                    for (int k = 0; k < 8; ++k) {
                        const std::size_t ni = std::size_t(y + kDy[k]) * std::size_t(w) + std::size_t(x + kDx[k]);
                        if (filled[ni] < bestV) {
                            bestV = filled[ni];
                            best = std::int32_t(ni);
                        }
                    }
                    down[i] = best;
                }
            }
        });
    if (!r) return r.error();
    return down;
}

Result<void> check_lake_params(const WorldMapParams& p) {
    if (auto r = in_range("", "lakeMinDepth", p.lakeMinDepth, 0.0f, 1.0e5f); !r) return r;
    if (auto r = in_range("", "seaLevel", p.seaLevel, 0.0f, 1.0f); !r) return r;
    if (!finite(p.heightScale) || !(p.heightScale > 0.0f))
        return bad("/heightScale", std::format("heightScale is {}: it must be above 0", p.heightScale),
                   "Set \"heightScale\" to the height in metres of a white pixel.");
    if (p.lakeMinCells < 1)
        return bad("/lakeMinCells", std::format("lakeMinCells is {}: it must be 1 or more", p.lakeMinCells),
                   "Set \"lakeMinCells\" to the smallest basin, in samples, that becomes a lake.");
    return {};
}

// The basins of `g` that hold water, see fill_basins.
std::vector<LakeBasin> find_lakes(const WorldGrid& g, const WorldMapParams& p) {
    std::vector<float> level;
    priority_flood(g, false, level);
    const std::size_t n = level.size();
    const int w = g.w, h = g.h;
    const float seaMetres = p.seaLevel * p.heightScale;
    std::vector<std::uint8_t> seen(n, 0);
    std::vector<LakeBasin> lakes;
    std::vector<std::uint32_t> stack;
    for (std::size_t start = 0; start < n; ++start) {
        if (seen[start] || !(level[start] > g.v[start])) continue;
        LakeBasin b;
        b.level = level[start];
        float lowest = g.v[start];
        stack.assign(1, std::uint32_t(start));
        seen[start] = 1;
        while (!stack.empty()) {
            const std::uint32_t c = stack.back();
            stack.pop_back();
            b.cells.push_back(c);
            lowest = std::min(lowest, g.v[c]);
            const int cx = int(c % std::uint32_t(w)), cy = int(c / std::uint32_t(w));
            for (int k = 0; k < 8; ++k) {
                const int nx = cx + kDx[k], ny = cy + kDy[k];
                if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
                const std::size_t ni = std::size_t(ny) * std::size_t(w) + std::size_t(nx);
                if (seen[ni] || !(level[ni] > g.v[ni]) || level[ni] != b.level) continue;
                seen[ni] = 1;
                stack.push_back(std::uint32_t(ni));
            }
        }
        if (b.cells.size() < std::size_t(p.lakeMinCells) || b.level - lowest < p.lakeMinDepth || !(b.level > seaMetres))
            continue;
        std::sort(b.cells.begin(), b.cells.end());
        lakes.push_back(std::move(b));
    }
    std::sort(lakes.begin(), lakes.end(), [](const LakeBasin& a, const LakeBasin& b) {
        return a.cells.size() != b.cells.size() ? a.cells.size() > b.cells.size() : a.cells.front() < b.cells.front();
    });
    return lakes;
}

}  // namespace

Result<WorldGrid> flow_accumulation(const WorldGrid& heights, const WorldGrid& rainfall) {
    if (auto r = check_heights_and_rain(heights, rainfall); !r) return r.error();
    try {
        auto down = compute_down(heights);
        if (!down) return down.error();
        const std::size_t n = heights.v.size();
        std::vector<double> accum(n);
        double total = 0.0;
        for (int y = 0; y < heights.h; ++y)
            for (int x = 0; x < heights.w; ++x) {
                const double rain = double(rain_at(rainfall, x, y, heights.w, heights.h));
                accum[std::size_t(y) * std::size_t(heights.w) + std::size_t(x)] = rain;
                total += rain;
            }
        // Upstream first: a cell is handled once every cell that drains into it is.
        std::vector<std::uint8_t> pending(n, 0);
        for (std::size_t i = 0; i < n; ++i)
            if ((*down)[i] >= 0) ++pending[std::size_t((*down)[i])];
        std::vector<std::uint32_t> order;
        order.reserve(n);
        for (std::size_t i = 0; i < n; ++i)
            if (pending[i] == 0) order.push_back(std::uint32_t(i));
        for (std::size_t head = 0; head < order.size(); ++head) {
            const std::size_t c = order[head];
            const std::int32_t d = (*down)[c];
            if (d < 0) continue;
            accum[std::size_t(d)] += accum[c];
            if (--pending[std::size_t(d)] == 0) order.push_back(std::uint32_t(d));
        }
        order = std::vector<std::uint32_t>();
        WorldGrid out = make_world_grid(heights.w, heights.h, heights.cellSize);
        if (total > 0.0)
            for (std::size_t i = 0; i < n; ++i) out.v[i] = float(accum[i] / total);
        return out;
    } catch (const std::bad_alloc&) {
        return out_of_memory("the flow accumulation");
    }
}

Result<std::vector<RiverPath>> trace_rivers(const WorldGrid& heights, const WorldGrid& flow,
                                            const WorldMapParams& params) {
    if (auto r = validate_world_grid(heights, "heights"); !r) return r.error();
    if (auto r = validate_world_grid(flow, "flow"); !r) return r.error();
    if (heights.w != flow.w || heights.h != flow.h)
        return make_error(
            std::format("flow is {} x {} samples but heights is {} x {}", flow.w, flow.h, heights.w, heights.h),
            "Compute the flow with flow_accumulation(heights, rainfall) on the same heights.");
    if (auto r = in_range("", "riverThreshold", params.riverThreshold, 0.0f, 1.0f); !r) return r.error();
    if (auto r = check_lake_params(params); !r) return r.error();
    try {
        auto downR = compute_down(heights);
        if (!downR) return downR.error();
        const std::vector<std::int32_t>& down = *downR;
        const std::size_t n = heights.v.size();
        const int w = heights.w;
        // Cells that are not river: the sea and the lakes (a river ends there), and where the flow is under the threshold.
        const float seaMetres = params.seaLevel * params.heightScale;
        std::vector<std::uint8_t> river(n, 0);
        for (std::size_t i = 0; i < n; ++i)
            river[i] = flow.v[i] > 0.0f && flow.v[i] >= params.riverThreshold && !(heights.v[i] <= seaMetres);
        for (const LakeBasin& lake : find_lakes(heights, params))
            for (std::uint32_t c : lake.cells) river[c] = 0;
        std::size_t riverCells = 0;
        for (std::size_t i = 0; i < n; ++i) riverCells += river[i];
        if (riverCells > kMaxRiverCells)
            return make_error(
                std::format("{} cells are river, more than the {} a map traces", riverCells, kMaxRiverCells),
                "Raise \"riverThreshold\": it is the fraction of all the rain a cell must carry.");
        // Each river cell continues into the downstream cell through its largest upstream neighbour (ties: the lowest
        // index); the others end where they join it.
        std::vector<std::int32_t> mainUp(n, -1);
        std::vector<std::uint8_t> upstream(n, 0);
        for (std::size_t i = 0; i < n; ++i) {
            if (!river[i] || down[i] < 0 || !river[std::size_t(down[i])]) continue;
            const std::size_t d = std::size_t(down[i]);
            ++upstream[d];
            if (mainUp[d] < 0 || flow.v[i] > flow.v[std::size_t(mainUp[d])]) mainUp[d] = std::int32_t(i);
        }
        std::vector<std::uint8_t> pinned(n, 0);  // confluence cells: tributaries end on them, the smoothing leaves them
        struct Raw {
            std::vector<std::uint32_t> cells;
            float flow;
        };
        std::vector<Raw> raws;
        for (std::size_t s = 0; s < n; ++s) {
            if (!river[s] || upstream[s] != 0) continue;
            if (raws.size() >= kMaxRiverPaths)
                return make_error(std::format("more than {} rivers", kMaxRiverPaths),
                                  "Raise \"riverThreshold\": it is the fraction of all the rain a cell must carry.");
            Raw raw;
            raw.cells.push_back(std::uint32_t(s));
            std::size_t cur = s;
            raw.flow = flow.v[cur];
            for (;;) {
                const std::int32_t d = down[cur];
                if (d < 0) break;  // the map edge
                if (river[std::size_t(d)] && mainUp[std::size_t(d)] == std::int32_t(cur)) {
                    raw.cells.push_back(std::uint32_t(d));
                    cur = std::size_t(d);
                    raw.flow = flow.v[cur];
                    continue;
                }
                raw.cells.push_back(std::uint32_t(d));  // the sea, a lake, or the river this one joins
                if (river[std::size_t(d)]) pinned[std::size_t(d)] = 1;
                break;
            }
            if (raw.cells.size() < 2) continue;
            raws.push_back(std::move(raw));
        }
        std::vector<std::size_t> idx(raws.size());
        for (std::size_t i = 0; i < idx.size(); ++i) idx[i] = i;
        std::sort(idx.begin(), idx.end(), [&](std::size_t a, std::size_t b) {
            if (raws[a].flow != raws[b].flow) return raws[a].flow > raws[b].flow;
            return raws[a].cells.front() < raws[b].cells.front();  // row, then column
        });
        std::vector<RiverPath> out;
        out.reserve(raws.size());
        for (std::size_t k : idx) {
            const Raw& raw = raws[k];
            RiverPath path;
            path.flow = raw.flow;
            path.points.reserve(raw.cells.size());
            for (std::uint32_t c : raw.cells)
                path.points.push_back(Vec2(float(int(c % std::uint32_t(w))), float(int(c / std::uint32_t(w)))));
            // Two light passes of 1-2-1 smoothing; the source, the mouth and the confluence cells stay where they are.
            for (int pass = 0; pass < 2; ++pass) {
                std::vector<Vec2> next = path.points;
                for (std::size_t i = 1; i + 1 < path.points.size(); ++i) {
                    if (pinned[raw.cells[i]]) continue;
                    next[i] =
                        Vec2(0.25f * path.points[i - 1].x + 0.5f * path.points[i].x + 0.25f * path.points[i + 1].x,
                             0.25f * path.points[i - 1].y + 0.5f * path.points[i].y + 0.25f * path.points[i + 1].y);
                }
                path.points = std::move(next);
            }
            out.push_back(std::move(path));
        }
        return out;
    } catch (const std::bad_alloc&) {
        return out_of_memory("the rivers");
    }
}

Result<std::vector<LakeBasin>> fill_basins(const WorldGrid& heights, const WorldMapParams& params) {
    if (auto r = validate_world_grid(heights, "heights"); !r) return r.error();
    if (auto r = check_lake_params(params); !r) return r.error();
    try {
        return find_lakes(heights, params);
    } catch (const std::bad_alloc&) {
        return out_of_memory("the lakes");
    }
}

Result<WorldGrid> rain_shadow(const WorldGrid& heights, const WorldGrid& rainfall, const WorldMapParams& params) {
    if (auto r = check_heights_and_rain(heights, rainfall); !r) return r.error();
    if (auto r = in_range("", "rainShadowStrength", params.rainShadowStrength, 0.0f, 1.0f); !r) return r.error();
    if (auto r = in_range("", "rainShadowRange", params.rainShadowRange, 0.0f, 1.0f); !r) return r.error();
    if (auto r = in_range("", "windDirection", params.windDirection, 0.0f, 360.0f); !r) return r.error();
    if (!finite(params.heightScale) || !(params.heightScale > 0.0f))
        return bad("/heightScale", std::format("heightScale is {}: it must be above 0", params.heightScale),
                   "Set \"heightScale\" to the height in metres of a white pixel.");
    try {
        const int w = heights.w, h = heights.h;
        WorldGrid out = make_world_grid(w, h, heights.cellSize);
        const float strength = params.rainShadowStrength;
        const bool shadowOn = strength > 0.0f && params.rainShadowRange > 0.0f;

        // The shadow (0..1) is computed on a coarse grid of at most 256 x 256 cells, each the mean of a block of f x f
        // samples: terrain detail is no mountain, and the cost stays about 256 x 256 x 256 whatever the resolution.
        WorldGrid shadow;
        int f = 1;
        if (shadowOn) {
            f = std::max(1, (std::max(w, h) + 255) / 256);
            const int cw = (w + f - 1) / f, ch = (h + f - 1) / f;
            WorldGrid coarse = make_world_grid(cw, ch, heights.cellSize * float(f));
            for (int j = 0; j < ch; ++j)
                for (int i = 0; i < cw; ++i) {
                    double sum = 0.0;
                    int count = 0;
                    for (int y = j * f; y < std::min(h, (j + 1) * f); ++y)
                        for (int x = i * f; x < std::min(w, (i + 1) * f); ++x) {
                            sum += double(heights.v[std::size_t(y) * std::size_t(w) + std::size_t(x)]);
                            ++count;
                        }
                    coarse.v[std::size_t(j) * std::size_t(cw) + std::size_t(i)] = float(sum / double(count));
                }
            const float side = float(std::max(w - 1, h - 1));
            const int steps = std::clamp(int(std::ceil(params.rainShadowRange * side / float(f))), 1, std::max(cw, ch));
            float s = 0.0f, c = 1.0f;
            det::sin_cos(params.windDirection * 0.017453292519943295f, s, c);
            const float ux = -s, uy = c;  // one coarse cell UPWIND (the wind blows towards (s, -c))
            const float reference = 0.25f * params.heightScale;
            shadow = make_world_grid(cw, ch, coarse.cellSize);
            for (int j = 0; j < ch; ++j)
                for (int i = 0; i < cw; ++i) {
                    const float here = coarse.v[std::size_t(j) * std::size_t(cw) + std::size_t(i)];
                    float best = 0.0f;
                    for (int k = 1; k <= steps; ++k) {
                        const float px = float(i) + ux * float(k), py = float(j) + uy * float(k);
                        if (!(px >= 0.0f && py >= 0.0f && px <= float(cw - 1) && py <= float(ch - 1))) break;
                        const float gain = (coarse.sample_at(px, py) - here) * (1.0f - float(k) / float(steps + 1));
                        if (gain > best) best = gain;
                    }
                    shadow.v[std::size_t(j) * std::size_t(cw) + std::size_t(i)] = std::min(best / reference, 1.0f);
                }
        }
        auto r = jobs::parallel_for(
            "world_map.moisture", std::size_t(h), std::size_t(std::max(1, 65536 / w)), [&](const jobs::Chunk& chunk) {
                for (std::size_t j = chunk.begin; j < chunk.end; ++j)
                    for (int x = 0; x < w; ++x) {
                        float m = rain_at(rainfall, x, int(j), w, h);
                        if (shadowOn) {
                            const float cx = (float(x) + 0.5f) / float(f) - 0.5f,
                                        cy = (float(j) + 0.5f) / float(f) - 0.5f;
                            m *= 1.0f - strength * std::clamp(shadow.sample_at(cx, cy), 0.0f, 1.0f);
                        }
                        out.v[j * std::size_t(w) + std::size_t(x)] = std::clamp(m, 0.0f, 1.0f);
                    }
            });
        if (!r) return r.error();
        return out;
    } catch (const std::bad_alloc&) {
        return out_of_memory("the moisture");
    }
}

// ----------------------------------------------------------------------------------------------------------- biomes
Result<void> validate_biome_rules(std::span<const BiomeRule> rules, std::string_view pointer) {
    if (rules.empty() || rules.size() > std::size_t(kMaxBiomes))
        return bad(pointer, std::format("{} biome rules: a list has 1 to {}", rules.size(), kMaxBiomes),
                   "Give at least one rule (the last one is the fallback for cells no other rule matches).");
    for (std::size_t i = 0; i < rules.size(); ++i) {
        const BiomeRule& r = rules[i];
        const std::string at = std::format("{}/{}", pointer, i);
        if (r.name.empty())
            return bad(at_pointer(at, "name"), "a biome rule has no name",
                       "Give every rule a name such as \"forest\".");
        struct Range {
            const char* lo;
            const char* hi;
            float a, b, limitLo, limitHi;
        };
        const Range ranges[] = {{"minHeight", "maxHeight", r.minHeight, r.maxHeight, 0.0f, 1.0f},
                                {"minMoisture", "maxMoisture", r.minMoisture, r.maxMoisture, 0.0f, 1.0f},
                                {"minLatitude", "maxLatitude", r.minLatitude, r.maxLatitude, 0.0f, 90.0f}};
        for (const Range& g : ranges) {
            if (auto v = in_range(at, g.lo, g.a, g.limitLo, g.limitHi); !v) return v;
            if (auto v = in_range(at, g.hi, g.b, g.limitLo, g.limitHi); !v) return v;
            if (g.a > g.b)
                return bad(at_pointer(at, g.lo),
                           std::format("{} {} is above {} {} (biome '{}')", g.lo, g.a, g.hi, g.b, r.name),
                           std::format("Make {} at most {}.", g.lo, g.hi));
        }
    }
    return {};
}

Result<std::vector<std::uint8_t>> classify_biomes(const WorldGrid& heights, const WorldGrid& moisture,
                                                  const WorldMapParams& params, std::span<const BiomeRule> rules) {
    if (auto r = validate_world_grid(heights, "heights"); !r) return r.error();
    if (auto r = validate_world_grid(moisture, "moisture"); !r) return r.error();
    if (heights.w != moisture.w || heights.h != moisture.h)
        return make_error(std::format("moisture is {} x {} samples but heights is {} x {}", moisture.w, moisture.h,
                                      heights.w, heights.h),
                          "Compute the moisture with rain_shadow(heights, rainfall, params) on the same heights.");
    if (!finite(params.heightScale) || !(params.heightScale > 0.0f) || !finite(params.latitudeMin) ||
        !finite(params.latitudeMax))
        return make_error("heightScale must be above 0 and the latitudes finite",
                          "Set heightScale (metres of a white pixel) and latitudeMin / latitudeMax (degrees).");
    if (auto r = validate_biome_rules(rules, "/biomes"); !r) return r.error();
    std::vector<std::uint8_t> out(heights.v.size());
    const std::uint8_t fallback = std::uint8_t(rules.size() - 1);
    for (int y = 0; y < heights.h; ++y) {
        const float lat = std::fabs(latitude_of_row(params, y, heights.h));
        for (int x = 0; x < heights.w; ++x) {
            const std::size_t i = std::size_t(y) * std::size_t(heights.w) + std::size_t(x);
            const float hn = std::clamp(heights.v[i] / params.heightScale, 0.0f, 1.0f);
            const float m = std::clamp(moisture.v[i], 0.0f, 1.0f);
            std::uint8_t id = fallback;
            for (std::size_t k = 0; k < rules.size(); ++k) {
                const BiomeRule& r = rules[k];
                if (hn >= r.minHeight && hn <= r.maxHeight && m >= r.minMoisture && m <= r.maxMoisture &&
                    lat >= r.minLatitude && lat <= r.maxLatitude) {
                    id = std::uint8_t(k);
                    break;
                }
            }
            out[i] = id;
        }
    }
    return out;
}

}  // namespace fa
