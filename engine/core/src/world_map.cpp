#include "fa/core/world_map.h"

#include <algorithm>
#include <cmath>
#include <format>

namespace fa {

namespace {

// What is complete in this file: WorldGrid (at, sample_at, sample), the grid and parameter validation, latitude_of_row,
// sculpt_delta_metres, classify_biomes and validate_biome_rules. What is a placeholder ("filled by M112 P1"): refine_detail,
// refine_detail_tile, flow_accumulation, trace_rivers, fill_basins and rain_shadow. Each placeholder checks its input like the
// real function will, and returns a plausible, deterministic result of the final shape, so the packages that build on the
// interface (the commands, the editor model) can be written and tested now.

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
    // The detail noise is a function of the position alone and needs no halo. Thermal erosion moves material one sample per
    // iteration; a droplet travels at most maxLifetime samples and its brush reaches `radius` more. (Placeholder value: P1
    // may tighten it, never loosen it.)
    if (!params.erode) return 0;
    const std::int64_t reach = std::int64_t(params.thermal.iterations) + std::int64_t(params.hydraulic.maxLifetime) +
                               std::int64_t(params.hydraulic.radius) + 1;
    return int(std::min<std::int64_t>(reach, 1 << 20));
}

float sculpt_delta_metres(std::uint16_t sample, float heightScale) {
    return (float(int(sample) - int(kSculptNeutral)) * heightScale) / 65535.0f;
}

// ------------------------------------------------------------------------------------------------------------- detail
// Filled by M112 P1. For now: the painted map, bilinearly resampled and scaled to metres, with no detail and no erosion. It is
// already a pure function of one sample's position, so the whole-map and tile results are equal bit for bit, as the contract
// of refine_detail_tile says; P1 keeps that equality while adding the noise (a function of the position) and the erosion
// (per tile, with the halo).
namespace {

Result<void> check_refine(const WorldGrid& base, const WorldMapParams& params, int samples) {
    if (auto r = validate_world_grid(base, "the painted elevation"); !r) return r;
    if (auto r = validate_world_map_params(params); !r) return r;
    if (samples < 2 || samples > kMaxHeightfieldSide)
        return make_error(
            std::format("samples is {}: a terrain is 2 to {} samples on each side", samples, kMaxHeightfieldSide),
            "Terrain commands use 2^k + 1 samples (33, 65, ... 4097).");
    if (cell_count(samples, samples) > kMaxWorldGridSamples)
        return make_error(std::format("{} x {} samples is more than the {} a world map computes", samples, samples,
                                      kMaxWorldGridSamples),
                          "Use a lower resolution (4097 x 4097 is the usual largest).");
    return {};
}

void fill_refined(const WorldGrid& base, const WorldMapParams& params, int samples, WorldRect rect, WorldGrid& out) {
    out.w = rect.w;
    out.h = rect.h;
    out.cellSize = params.size / float(samples - 1);
    out.v.resize(std::size_t(cell_count(rect.w, rect.h)));
    for (int y = 0; y < rect.h; ++y)
        for (int x = 0; x < rect.w; ++x) {
            const float u = float(rect.x + x) / float(samples - 1);
            const float v = float(rect.y + y) / float(samples - 1);
            out.v[std::size_t(y) * std::size_t(rect.w) + std::size_t(x)] = base.sample(u, v) * params.heightScale;
        }
}

}  // namespace

Result<WorldGrid> refine_detail(const WorldGrid& base, const WorldMapParams& params, int samples) {
    if (auto r = check_refine(base, params, samples); !r) return r.error();
    WorldGrid out;
    fill_refined(base, params, samples, WorldRect{0, 0, samples, samples}, out);
    return out;
}

Result<WorldGrid> refine_detail_tile(const WorldGrid& base, const WorldMapParams& params, int samples, WorldRect rect) {
    if (auto r = check_refine(base, params, samples); !r) return r.error();
    if (rect.empty() || rect.x < 0 || rect.y < 0 || std::int64_t(rect.x) + rect.w > samples ||
        std::int64_t(rect.y) + rect.h > samples)
        return make_error(std::format("the tile x {}, y {}, {} x {} does not lie inside the {} x {} samples", rect.x,
                                      rect.y, rect.w, rect.h, samples, samples),
                          "A tile is a non-empty rectangle of sample columns and rows inside 0 .. samples.");
    WorldGrid out;
    fill_refined(base, params, samples, rect, out);
    return out;
}

// ----------------------------------------------------------------------------------------------------------- water
// Filled by M112 P1. Placeholders: the shape of the result is final, the content is not.
Result<WorldGrid> flow_accumulation(const WorldGrid& heights, const WorldGrid& rainfall) {
    if (auto r = check_heights_and_rain(heights, rainfall); !r) return r.error();
    // Placeholder: no routing, each cell holds its own share of the rain (so the grid sums to 1).
    WorldGrid out = make_world_grid(heights.w, heights.h, heights.cellSize);
    double total = 0.0;
    for (int y = 0; y < heights.h; ++y)
        for (int x = 0; x < heights.w; ++x) {
            const float rain = rain_at(rainfall, x, y, heights.w, heights.h);
            out.v[std::size_t(y) * std::size_t(heights.w) + std::size_t(x)] = rain;
            total += double(rain);
        }
    if (total > 0.0)
        for (float& f : out.v) f = float(double(f) / total);
    return out;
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
    return std::vector<RiverPath>{};  // placeholder: no rivers
}

Result<std::vector<LakeBasin>> fill_basins(const WorldGrid& heights, const WorldMapParams& params) {
    if (auto r = validate_world_grid(heights, "heights"); !r) return r.error();
    if (auto r = in_range("", "lakeMinDepth", params.lakeMinDepth, 0.0f, 1.0e5f); !r) return r.error();
    return std::vector<LakeBasin>{};  // placeholder: no lakes
}

Result<WorldGrid> rain_shadow(const WorldGrid& heights, const WorldGrid& rainfall, const WorldMapParams& params) {
    if (auto r = check_heights_and_rain(heights, rainfall); !r) return r.error();
    if (auto r = in_range("", "rainShadowStrength", params.rainShadowStrength, 0.0f, 1.0f); !r) return r.error();
    // Placeholder: no shadow, the moisture is the rainfall sampled at every height cell.
    WorldGrid out = make_world_grid(heights.w, heights.h, heights.cellSize);
    for (int y = 0; y < heights.h; ++y)
        for (int x = 0; x < heights.w; ++x)
            out.v[std::size_t(y) * std::size_t(heights.w) + std::size_t(x)] =
                rain_at(rainfall, x, y, heights.w, heights.h);
    return out;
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
            const float hn = heights.v[i] / params.heightScale;
            const float m = moisture.v[i];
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
