// Worlds from a painted map (fa/core/world_map.h): the grid, its validation and bilinear sampling, the parameters, the biome
// classifier, and the placeholder algorithms (callable, deterministic, final shapes).
#include <doctest.h>

#include <cmath>
#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/world_map.h"

using namespace fa;

namespace {

// A 3 x 3 grid with v = 10 * row + column: easy to read back.
WorldGrid ramp3() {
    WorldGrid g = make_world_grid(3, 3, 2.0f);
    for (int y = 0; y < 3; ++y)
        for (int x = 0; x < 3; ++x) g.v[std::size_t(y * 3 + x)] = float(10 * y + x);
    return g;
}

WorldGrid hill(int n, float cell, float peak) {
    WorldGrid g = make_world_grid(n, n, cell);
    for (int y = 0; y < n; ++y)
        for (int x = 0; x < n; ++x) {
            const float dx = float(x) / float(n - 1) - 0.5f, dy = float(y) / float(n - 1) - 0.5f;
            g.v[std::size_t(y * n + x)] = std::max(0.0f, peak * (1.0f - 4.0f * (dx * dx + dy * dy)));
        }
    return g;
}

}  // namespace

TEST_CASE("world map: bilinear sampling hits the corners, the centre and the edges") {
    const WorldGrid g = ramp3();
    // Row 0 is the first row (the -Z / top edge): (u, v) = (0, 0) is the north-west sample, (1, 1) the south-east one.
    CHECK(g.sample(0.0f, 0.0f) == 0.0f);
    CHECK(g.sample(1.0f, 0.0f) == 2.0f);
    CHECK(g.sample(0.0f, 1.0f) == 20.0f);
    CHECK(g.sample(1.0f, 1.0f) == 22.0f);
    CHECK(g.sample(0.5f, 0.5f) == 11.0f);
    CHECK(g.sample(0.25f, 0.0f) == doctest::Approx(0.5f));
    CHECK(g.sample(0.0f, 0.75f) == doctest::Approx(15.0f));
    CHECK(g.sample_at(0.5f, 0.5f) == doctest::Approx(5.5f));
    CHECK(g.sample_at(2.0f, 1.0f) == 12.0f);  // exact at a sample
    // Outside the grid the nearest edge answers; NaN is the first sample, never an out-of-range read.
    CHECK(g.sample(-3.0f, 0.5f) == g.sample(0.0f, 0.5f));
    CHECK(g.sample(9.0f, 9.0f) == 22.0f);
    CHECK(g.sample(std::nanf(""), 0.0f) == 0.0f);
    CHECK(g.at(-5, -5) == 0.0f);
    CHECK(g.at(99, 99) == 22.0f);
    CHECK(WorldGrid{}.sample(0.5f, 0.5f) == 0.0f);
}

TEST_CASE("world map: a grid is validated with a message that says what to fix") {
    WorldGrid g = make_world_grid(4, 4, 1.0f, 0.5f);
    CHECK(validate_world_grid(g, "elevation").ok());

    auto empty = validate_world_grid(WorldGrid{}, "rainfall");
    REQUIRE_FALSE(empty.ok());
    CHECK(empty.error().message.find("rainfall") != std::string::npos);

    WorldGrid small = make_world_grid(1, 5, 1.0f);
    CHECK_FALSE(validate_world_grid(small, "elevation").ok());

    WorldGrid wrongSize = g;
    wrongSize.v.pop_back();
    auto size = validate_world_grid(wrongSize, "elevation");
    REQUIRE_FALSE(size.ok());
    CHECK(size.error().message.find("15 values") != std::string::npos);
    CHECK_FALSE(size.error().hint.empty());

    WorldGrid cell = g;
    cell.cellSize = 0.0f;
    CHECK_FALSE(validate_world_grid(cell, "elevation").ok());
    cell.cellSize = std::nanf("");
    CHECK_FALSE(validate_world_grid(cell, "elevation").ok());

    WorldGrid nan = g;
    nan.v[6] = std::nanf("");
    auto bad = validate_world_grid(nan, "elevation");
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("column 2, row 1") != std::string::npos);

    WorldGrid huge;
    huge.w = huge.h = 16384;  // 2^28 samples: over the cap, refused before anything reads v
    auto big = validate_world_grid(huge, "elevation");
    REQUIRE_FALSE(big.ok());
    CHECK(big.error().message.find("more than") != std::string::npos);
}

TEST_CASE("world map: 16-bit samples become a 0..1 grid, row 0 first") {
    const std::vector<std::uint16_t> px = {0, 65535, 32768, 0};
    auto g = world_grid_from_u16(px, 2, 2, 4.0f);
    REQUIRE(g.ok());
    CHECK(g->v[0] == 0.0f);
    CHECK(g->v[1] == 1.0f);
    CHECK(g->v[2] == doctest::Approx(0.5f).epsilon(0.001));
    CHECK(g->cellSize == 4.0f);
    CHECK_FALSE(world_grid_from_u16(px, 3, 2, 1.0f).ok());
    CHECK(sculpt_delta_metres(kSculptNeutral, 400.0f) == 0.0f);
    CHECK(sculpt_delta_metres(65535, 400.0f) > 0.0f);
    CHECK(sculpt_delta_metres(0, 400.0f) < 0.0f);
}

TEST_CASE("world map: parameters are checked with their pointer") {
    WorldMapParams p;
    CHECK(validate_world_map_params(p).ok());

    p.latitudeMin = 60.0f;
    p.latitudeMax = 40.0f;
    auto lat = validate_world_map_params(p, "/worldmap");
    REQUIRE_FALSE(lat.ok());
    CHECK(lat.error().message.find("/worldmap/latitudeMin") != std::string::npos);
    CHECK_FALSE(lat.error().hint.empty());

    p = WorldMapParams{};
    p.heightScale = 0.0f;
    CHECK_FALSE(validate_world_map_params(p).ok());
    p = WorldMapParams{};
    p.windDirection = 400.0f;
    CHECK_FALSE(validate_world_map_params(p).ok());
    p = WorldMapParams{};
    p.noise.octaves = 0;
    auto noise = validate_world_map_params(p, "/p");
    REQUIRE_FALSE(noise.ok());
    CHECK(noise.error().message.find("/p/noise") != std::string::npos);

    p = WorldMapParams{};
    p.latitudeMax = 50.0f;
    p.latitudeMin = 30.0f;
    CHECK(latitude_of_row(p, 0, 11) == 50.0f);
    CHECK(latitude_of_row(p, 10, 11) == 30.0f);
    CHECK(latitude_of_row(p, 5, 11) == doctest::Approx(40.0f));
    CHECK(latitude_of_row(p, 0, 1) == 40.0f);
    CHECK(refine_detail_halo(p) > 0);
    p.erode = false;
    CHECK(refine_detail_halo(p) == 0);
}

TEST_CASE("world map: biome rules are validated and the first match wins, the last is the fallback") {
    const std::vector<BiomeRule> rules = {
        {"sea", 0.0f, 0.1f, 0.0f, 1.0f, 0.0f, 90.0f},
        {"snow", 0.8f, 1.0f, 0.0f, 1.0f, 0.0f, 90.0f},
        {"desert", 0.0f, 1.0f, 0.0f, 0.2f, 0.0f, 90.0f},
        {"grass", 0.0f, 1.0f, 0.0f, 1.0f, 0.0f, 90.0f},
    };
    CHECK(validate_biome_rules(rules).ok());

    WorldMapParams p;
    p.heightScale = 100.0f;
    WorldGrid h = make_world_grid(2, 2, 1.0f), m = make_world_grid(2, 2, 1.0f);
    h.v = {5.0f, 90.0f, 50.0f, 50.0f};  // sea, snow, then two mid heights
    m.v = {0.0f, 0.0f, 0.1f, 0.9f};     // the sea cell is dry too: the first rule wins
    auto ids = classify_biomes(h, m, p, rules);
    REQUIRE(ids.ok());
    CHECK((*ids) == std::vector<std::uint8_t>{0, 1, 2, 3});

    // A cell no rule holds takes the last rule.
    const std::vector<BiomeRule> narrow = {{"a", 0.0f, 0.1f, 0.0f, 1.0f, 0.0f, 90.0f},
                                           {"b", 0.2f, 0.3f, 0.0f, 1.0f, 0.0f, 90.0f}};
    h.v = {95.0f, 95.0f, 95.0f, 5.0f};
    auto fallback = classify_biomes(h, m, p, narrow);
    REQUIRE(fallback.ok());
    CHECK((*fallback) == std::vector<std::uint8_t>{1, 1, 1, 0});

    // Latitude: row 0 is latitudeMax, and the SIGN does not matter (|latitude|).
    p.latitudeMin = -60.0f;
    p.latitudeMax = -10.0f;
    const std::vector<BiomeRule> byLat = {{"polar", 0.0f, 1.0f, 0.0f, 1.0f, 50.0f, 90.0f},
                                          {"other", 0.0f, 1.0f, 0.0f, 1.0f, 0.0f, 90.0f}};
    auto lat = classify_biomes(h, m, p, byLat);
    REQUIRE(lat.ok());
    CHECK((*lat) == std::vector<std::uint8_t>{1, 1, 0, 0});  // row 0 is -10 (other), row 1 is -60 (polar)

    // Errors name the rule and the field.
    std::vector<BiomeRule> bad = rules;
    bad[2].minMoisture = 0.9f;
    bad[2].maxMoisture = 0.1f;
    auto inverted = validate_biome_rules(bad, "/biomes");
    REQUIRE_FALSE(inverted.ok());
    CHECK(inverted.error().message.find("/biomes/2/minMoisture") != std::string::npos);
    bad = rules;
    bad[0].name.clear();
    CHECK_FALSE(validate_biome_rules(bad).ok());
    CHECK_FALSE(validate_biome_rules(std::vector<BiomeRule>{}).ok());
    WorldGrid wrong = make_world_grid(3, 3, 1.0f);
    CHECK_FALSE(classify_biomes(h, wrong, p, rules).ok());
}

TEST_CASE("world map: the placeholder algorithms have their final shapes and are deterministic") {
    WorldMapParams p;
    p.size = 64.0f;
    p.heightScale = 100.0f;
    const WorldGrid base = hill(8, 1.0f, 1.0f);

    auto a = refine_detail(base, p, 33);
    auto b = refine_detail(base, p, 33);
    REQUIRE(a.ok());
    REQUIRE(b.ok());
    CHECK(a->w == 33);
    CHECK(a->h == 33);
    CHECK(a->cellSize == doctest::Approx(2.0f));
    CHECK(a->v == b->v);
    CHECK(a->at(16, 16) > a->at(0, 0));  // the painted hill is kept
    CHECK(a->at(0, 0) == 0.0f);

    // A tile equals the same rectangle of the whole map, bit for bit.
    auto tile = refine_detail_tile(base, p, 33, WorldRect{5, 9, 12, 7});
    REQUIRE(tile.ok());
    CHECK(tile->w == 12);
    CHECK(tile->h == 7);
    for (int y = 0; y < 7; ++y)
        for (int x = 0; x < 12; ++x) CHECK(tile->at(x, y) == a->at(5 + x, 9 + y));
    CHECK_FALSE(refine_detail_tile(base, p, 33, WorldRect{30, 0, 8, 4}).ok());
    CHECK_FALSE(refine_detail_tile(base, p, 33, WorldRect{}).ok());
    CHECK_FALSE(refine_detail(base, p, 1).ok());
    CHECK_FALSE(refine_detail(WorldGrid{}, p, 33).ok());

    const WorldGrid none;  // no rainfall map
    auto flow = flow_accumulation(*a, none);
    auto flow2 = flow_accumulation(*a, none);
    REQUIRE(flow.ok());
    CHECK(flow->w == a->w);
    CHECK(flow->v == flow2->v);

    auto rivers = trace_rivers(*a, *flow, p);
    REQUIRE(rivers.ok());
    auto lakes = fill_basins(*a, p);
    REQUIRE(lakes.ok());
    auto moisture = rain_shadow(*a, none, p);
    REQUIRE(moisture.ok());
    CHECK(moisture->w == a->w);
    CHECK(moisture->at(3, 3) == kDefaultRainfall);

    // A rainfall of another size is sampled, not refused.
    const WorldGrid rain = make_world_grid(4, 4, 1.0f, 0.25f);
    auto wet = rain_shadow(*a, rain, p);
    REQUIRE(wet.ok());
    CHECK(wet->at(10, 10) == doctest::Approx(0.25f));

    // Mismatched grids are refused with a hint.
    auto mismatch = trace_rivers(*a, make_world_grid(5, 5, 1.0f), p);
    REQUIRE_FALSE(mismatch.ok());
    CHECK_FALSE(mismatch.error().hint.empty());
}
