// Worlds from a painted map (M112, docs/BIG_WORLDS_WORLDMAP.md): the pure grid algorithms behind `terrain.from_map` and
// `tilemap.from_map`. A small painted grayscale map (elevation, and optionally rainfall) becomes a full-resolution heightfield
// that respects the painting, rivers traced downhill, lakes in basins, moisture with a rain shadow behind the mountains and a
// biome id per cell. Nothing here touches a World, a file or a command: every function takes grids and returns grids, so the
// editor can run them on a worker thread and the commands can run them in a test.
//
// STATUS. This header is the shared interface of the milestone. `WorldGrid` (sampling, validation), the parameter
// validation, `classify_biomes`, `latitude_of_row` and the sculpt helpers are complete; `refine_detail`,
// `refine_detail_tile`, `flow_accumulation`, `trace_rivers`, `fill_basins` and `rain_shadow` are deterministic placeholders
// (documented in world_map.cpp as "filled by M112 P1") with the final signatures and contracts below.
//
// ORIENTATION, stated once. Row 0 of every grid is the -Z edge of the terrain, which is the TOP edge of the painted image and
// the NORTH edge of the world (north is -Z, east is +X, as for the sun of the time of day). Column 0 is the -X (west) edge.
// A grid is indexed `v[row * w + column]`. Sample (column, row) sits at the world position
// `(column * cellSize, row * cellSize)` from the north-west corner: samples are the VERTICES of a heightfield (like
// TerrainHeights and HeightfieldView), so a painted image of N x N pixels covers N - 1 cells, and the first and last pixel
// are the edges of the terrain.
//
// UNITS.
//  - Painted grids (elevation, rainfall) hold 0..1: elevation 1 is `heightScale` metres, rainfall 1 is the wettest place.
//  - Refined heights are METRES above the lowest possible point (0 = a black pixel with no detail added), because erosion
//    and slopes need metres. `classify_biomes` and the rules turn them back into 0..1 with `heightScale`.
//  - Moisture is 0..1 (0 = desert, 1 = rainforest).
//  - Latitude is in degrees, positive north; it varies from `latitudeMax` at row 0 to `latitudeMin` at the last row.
//  - Wind direction is a compass bearing in degrees, the direction the wind blows TOWARDS, clockwise seen from above:
//    0 = towards north (-Z), 90 = towards east (+X), 180 = towards south (+Z), 270 = towards west (-X).
//
// DETERMINISM. Every function is a pure function of its arguments: float arithmetic without contraction (the engine builds
// with it off), fa/core/det_math.h for anything transcendental, a seeded PCG stream where randomness is needed, never rand()
// or the clock. The same input gives the same bits on every thread count and platform. Work is counted in 64 bits and checked
// before memory is allocated (wasm32 safe); a result never depends on the speed of the machine.
//
// TILES. `refine_detail` is DEFINED as the composition of `refine_detail_tile` over a grid of tiles of kWorldMapTile
// samples, each computed with a halo of `refine_detail_halo` samples. So rebuilding one rectangle with
// `refine_detail_tile` gives, bit for bit, the samples the whole-map call gives for that rectangle: the editor can repaint a
// stroke and rebuild only the tiles it touches.
#pragma once

#include <cstdint>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/erosion.h"
#include "fa/core/math.h"
#include "fa/core/noise.h"
#include "fa/core/types.h"

namespace fa {

inline constexpr int kWorldMapTile = 128;  // samples per side of the tiles refine_detail is made of
inline constexpr int kMaxBiomes = 255;     // a biome id fits a byte and 255 is "no biome" in a BiomeGrid
inline constexpr std::uint8_t kNoBiome =
    255;  // the id of a cell no rule was run on (never produced by classify_biomes)
inline constexpr float kDefaultRainfall = 0.5f;         // the rainfall of a map that has none
inline constexpr std::uint16_t kSculptNeutral = 32768;  // a sculpt PNG sample that changes nothing
// The most samples of a grid the algorithms accept (the heightfield side cap squared would be a 1 GB grid): 2^26 (8192 x 8192).
inline constexpr std::uint64_t kMaxWorldGridSamples = std::uint64_t(1) << 26;

// ------------------------------------------------------------------------------------------------------------ grids
// A rectangle of samples, half-open: columns x .. x + w - 1, rows y .. y + h - 1. Empty when w or h is not positive.
struct WorldRect {
    int x = 0, y = 0, w = 0, h = 0;
    bool empty() const { return w <= 0 || h <= 0; }
    friend bool operator==(const WorldRect&, const WorldRect&) = default;
};

// A grid of floats (see the orientation and units in the header comment). An empty grid (w == 0) means "absent": the
// functions that take an optional grid (rainfall) read it as a uniform kDefaultRainfall.
struct WorldGrid {
    int w = 0;              // samples per row (columns)
    int h = 0;              // rows
    float cellSize = 1.0f;  // metres between neighbouring samples, finite and > 0
    std::vector<float> v;   // w * h values, row by row (row 0 = the -Z / top-of-image edge)

    bool empty() const { return w == 0 || h == 0; }
    // The value of sample (x, y); x and y are clamped to the grid, an empty grid gives 0.
    float at(int x, int y) const;
    // Bilinear sample at a position in SAMPLE units: (0, 0) is the first sample, (w - 1, h - 1) the last. Positions outside
    // the grid are clamped to the edge (so a lookup never reads outside); an empty grid gives 0. Exact at integer positions.
    float sample_at(float x, float y) const;
    // Bilinear sample at a normalised position: u runs 0..1 from the first to the last column (west to east) and v 0..1 from
    // the first to the last row (north to south), so (0, 0) is the north-west sample and (1, 1) the south-east one. Clamped.
    float sample(float u, float v) const;
};

// Checks a grid and says what is wrong, with `name` ("elevation") in the message: w and h in 2..kMaxHeightfieldSide and at
// most kMaxWorldGridSamples samples (counted in 64 bits), `v.size() == w * h`, cellSize finite and > 0, every value finite.
// An EMPTY grid is an error here; the caller that accepts an absent grid checks `empty()` first.
Result<void> validate_world_grid(const WorldGrid& grid, std::string_view name);

// A grid of `w` x `h` samples, all `value`, `cellSize` metres apart. No size check (validate_world_grid does it).
WorldGrid make_world_grid(int w, int h, float cellSize, float value = 0.0f);

// A painted map as a grid: 16-bit samples (row 0 = top of the image) divided by 65535, so 0..1. An 8-bit image the caller
// widened to 16 bits (x * 257) is exact too. Errors: a size that is not w x h samples, or a size validate_world_grid refuses.
Result<WorldGrid> world_grid_from_u16(std::span<const std::uint16_t> samples, int w, int h, float cellSize);

// ---------------------------------------------------------------------------------------------------------- parameters
// Everything the algorithms need that is not a grid. The scene document `*.worldmap.json` (fa/scene/world_map_doc.h) maps
// onto it; the defaults are the document's defaults.
struct WorldMapParams {
    std::uint64_t seed = 0;      // seeds the detail noise and the erosion droplets; the same seed gives the same world
    float size = 2048.0f;        // metres of the terrain side: the cellSize of the refined grid is size / (samples - 1)
    float heightScale = 400.0f;  // metres of elevation 1.0 (a white pixel), > 0
    float seaLevel = 0.1f;  // 0..1 of heightScale: below it is sea; rivers end there and lakes are never made under it
    float latitudeMin = 30.0f;    // degrees, -90..90: the latitude of the LAST row (south edge)
    float latitudeMax = 50.0f;    // degrees, -90..90 and >= latitudeMin: the latitude of row 0 (north edge)
    float windDirection = 90.0f;  // degrees, the bearing the wind blows TOWARDS (see the header); 0..360, 360 = 0
    // Detail (refine_detail). The painted map is kept at low frequency; noise and erosion add the high frequency.
    float detailAmplitude = 0.08f;  // 0..1 of heightScale: the height of the added detail at its strongest
    NoiseParams noise;  // the detail noise (fBm Perlin by default; its `seed` is replaced by WorldMapParams::seed
                        // mixed with the tile, so a document sets only the shape); `output` is ignored
    bool erode = true;  // run the erosion below on the detail
    HydraulicErosionParams
        hydraulic;  // droplets per tile are `hydraulic.droplets` x tile area / 1024^2 (at least 1); `seed`
                    // is replaced by a seed derived from WorldMapParams::seed and the tile
    ThermalErosionParams thermal;  // run on every tile after the droplets
    // Rivers and lakes.
    float riverThreshold =
        0.02f;                  // 0..1: a cell is river when this fraction of all the rain of the map drains through it
    float lakeMinDepth = 2.0f;  // metres: a basin that would fill less than this deep is no lake (>= 0)
    int lakeMinCells = 16;      // a basin of fewer cells is no lake (>= 1)
    // Rain shadow.
    float rainShadowStrength = 0.8f;  // 0..1: how much of its moisture the air loses crossing a mountain (0 = off)
    float rainShadowRange = 0.25f;    // 0..1 of the map side: how far upwind a mountain dries the ground
};

// Checks every field (finite, in range, latitudeMin <= latitudeMax) and the detail noise and erosion parameters; `pointer` is
// the JSON pointer of the parameters in the caller's document, put in front of the field name in the error.
Result<void> validate_world_map_params(const WorldMapParams& params, std::string_view pointer = "");

// The latitude (degrees) of `row` of a grid of `rows` rows: latitudeMax at row 0, latitudeMin at the last row, linear.
// A grid of one row gives the middle.
float latitude_of_row(const WorldMapParams& params, int row, int rows);

// The number of samples of halo a tile needs around its rectangle for refine_detail_tile to equal the whole-map result:
// what the detail noise, the thermal erosion (one sample per iteration) and the droplets' brush reach.
int refine_detail_halo(const WorldMapParams& params);

// The metres a sculpt PNG sample adds: (sample - kSculptNeutral) * heightScale / 65535. 32768 is 0 (see the document).
float sculpt_delta_metres(std::uint16_t sample, float heightScale);

// ------------------------------------------------------------------------------------------------------------- detail
// Turns the painted elevation `base` (0..1, any size of at least 2 x 2) into a heightfield of `samples` x `samples` heights in
// metres with `params.size` / (samples - 1) metres between samples. The painted map is the low frequency of the result (the
// bilinear lookup of `base`, times heightScale) and the noise and erosion add the high frequency on top, so a mountain
// painted here is a mountain in the result. `samples` is 2..kMaxHeightfieldSide (the terrain commands use 2^k + 1, 33..4097).
// Errors, before any work: an invalid `base` or `params`, a `samples` out of range or over kMaxWorldGridSamples, erosion work
// over the caps of fa/core/erosion.h (counted per tile).
Result<WorldGrid> refine_detail(const WorldGrid& base, const WorldMapParams& params, int samples);

// The samples of `rect` of the result of refine_detail(base, params, samples), alone: a grid of rect.w x rect.h samples with
// the same cellSize. `rect` must lie inside 0..samples (a teaching error otherwise). The computation runs on the rectangle
// grown by refine_detail_halo(params) and clamped to the grid, so it equals the whole-map result bit for bit. For the
// editor: a stroke touches a few tiles, and each is rebuilt with this.
Result<WorldGrid> refine_detail_tile(const WorldGrid& base, const WorldMapParams& params, int samples, WorldRect rect);

// ----------------------------------------------------------------------------------------------------------- water
// The water a map collects. `rainfall` is a 0..1 grid of any size (it is sampled bilinearly at each height cell) or EMPTY for
// a uniform kDefaultRainfall. Result grids have the size of `heights`.
//
// Priority-flood fills every pit of `heights` to the level its water would spill over, then each cell drains to its lowest
// neighbour of 8 (D8; ties go to the first in the order N, NE, E, SE, S, SW, W, NW); the rain of a cell is added to every cell
// downstream. The result is, per cell, the fraction (0..1) of ALL the rain of the map that passes through it: it is 1 at a
// mouth that drains the whole map, and independent of the grid's resolution, so `riverThreshold` means the same at any size.
Result<WorldGrid> flow_accumulation(const WorldGrid& heights, const WorldGrid& rainfall);

// One river: a polyline of grid positions in SAMPLE units (fractional, (x, y) = (column, row)) from its source downhill to
// its mouth (the sea, a lake, or the edge of the map).
struct RiverPath {
    std::vector<Vec2> points;  // at least 2 points, source first; consecutive points are about one sample apart
    float flow = 0.0f;         // the flow (fraction of all the rain, as flow_accumulation) at the mouth
};

// The rivers of a map: every cell whose `flow` (from flow_accumulation) is at least `params.riverThreshold` is river; the
// cells are joined into paths that follow the drainage, starting at each source (a river cell with no river cell upstream)
// and ending at the sea (heights <= seaLevel x heightScale), at a lake or at the map edge; a tributary ends where it joins
// the larger river (its last point is a point of that river). Ordered by decreasing `flow`, ties by the position of the
// source (row, then column), so the order is stable. The polylines are smoothed lightly but never leave the cells of the
// drainage. `heights` and `flow` must have the same size.
Result<std::vector<RiverPath>> trace_rivers(const WorldGrid& heights, const WorldGrid& flow,
                                            const WorldMapParams& params);

// A lake: a basin of `heights` that holds water.
struct LakeBasin {
    float level = 0.0f;                // metres: the height of the surface (the level the basin spills over)
    std::vector<std::uint32_t> cells;  // the samples (row * w + column) below `level`, ascending
};

// The basins of a heightfield that would hold water: the pits that priority-flood raises, grouped (8-connected) into one
// basin each, kept when they are at least lakeMinCells large and lakeMinDepth deep and their level is above the sea.
// Ordered by decreasing cell count, ties by the lowest cell index.
Result<std::vector<LakeBasin>> fill_basins(const WorldGrid& heights, const WorldMapParams& params);

// The moisture (0..1) of every cell: the rainfall, dried behind mountains. The air moves along `windDirection`; a cell
// loses moisture in proportion to the height that the terrain gained upwind within `rainShadowRange` of the map side,
// scaled by `rainShadowStrength` (windward slopes keep their rain, leeward ones lose it). Strength 0 gives the rainfall
// itself. The result has the size of `heights`.
Result<WorldGrid> rain_shadow(const WorldGrid& heights, const WorldGrid& rainfall, const WorldMapParams& params);

// ----------------------------------------------------------------------------------------------------------- biomes
// One biome rule of the classifier. Ranges are inclusive at both ends. `name` is for messages and tests (the id of a biome is
// its index in the rule list).
struct BiomeRule {
    std::string name;
    float minHeight = 0.0f, maxHeight = 1.0f;      // 0..1 of heightScale
    float minMoisture = 0.0f, maxMoisture = 1.0f;  // 0..1
    float minLatitude = 0.0f,
          maxLatitude = 90.0f;  // degrees, of the ABSOLUTE latitude |lat| (0 = equator, 90 = a pole)
};

// Checks a rule list: 1..kMaxBiomes rules, each with a non-empty name, ranges inside their limits and min <= max. Errors
// name the rule's index (`pointer` + "/<i>/maxHeight") and the fix.
Result<void> validate_biome_rules(std::span<const BiomeRule> rules, std::string_view pointer = "");

// The biome id of every cell (an index into `rules`), row by row, the size of `heights`. For each cell: height / heightScale,
// the cell's moisture and |latitude_of_row| are tested against the rules IN ORDER and the FIRST rule that holds wins, so put
// the specific biomes (snow, beach) before the general ones. A cell no rule matches takes the LAST rule, which is therefore
// the fallback of the list. `heights` (metres) and `moisture` (0..1) must have the same size. Complete (not a placeholder).
Result<std::vector<std::uint8_t>> classify_biomes(const WorldGrid& heights, const WorldGrid& moisture,
                                                  const WorldMapParams& params, std::span<const BiomeRule> rules);

}  // namespace fa
