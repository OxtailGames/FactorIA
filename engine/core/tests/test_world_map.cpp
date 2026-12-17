// Worlds from a painted map (fa/core/world_map.h): the grid, its validation and bilinear sampling, the parameters, the biome
// classifier, and the algorithms (detail, rivers, lakes, rain shadow).
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <set>
#include <string>
#include <vector>

#include "fa/core/jobs.h"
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

// FNV-1a over the bits of floats: what the pinned cases compare.
std::uint64_t hash_floats(const std::vector<float>& v, std::uint64_t h = 1469598103934665603ULL) {
    for (float f : v) {
        std::uint32_t bits;
        std::memcpy(&bits, &f, sizeof bits);
        for (int k = 0; k < 4; ++k) {
            h ^= (bits >> (8 * k)) & 0xFFu;
            h *= 1099511628211ULL;
        }
    }
    return h;
}

std::uint64_t hash_rivers(const std::vector<RiverPath>& rivers) {
    std::uint64_t h = 1469598103934665603ULL;
    for (const RiverPath& r : rivers) {
        std::vector<float> f = {r.flow};
        for (const Vec2& p : r.points) {
            f.push_back(p.x);
            f.push_back(p.y);
        }
        h = hash_floats(f, h);
    }
    return h;
}

bool same_bits(const std::vector<float>& a, const std::vector<float>& b) {
    return a.size() == b.size() && (a.empty() || std::memcmp(a.data(), b.data(), a.size() * sizeof(float)) == 0);
}

// A valley that slopes south: a V across the columns and a 0.3 m drop per row, so all the water gathers in the middle column
// and leaves through the bottom edge.
WorldGrid valley(int n) {
    WorldGrid g = make_world_grid(n, n, 1.0f);
    const int c = n / 2;
    for (int y = 0; y < n; ++y)
        for (int x = 0; x < n; ++x)
            g.v[std::size_t(y * n + x)] = 2.0f + 0.5f * float(std::abs(x - c)) + 0.3f * float(n - 1 - y);
    return g;
}

struct PoolScope {
    explicit PoolScope(const jobs::Settings& s) { REQUIRE(jobs::start(s).ok()); }
    ~PoolScope() { jobs::stop(); }
};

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

TEST_CASE("world map: classify_biomes clamps heights and moisture to 0..1 before the rules") {
    WorldMapParams p;
    p.heightScale = 100.0f;
    const std::vector<BiomeRule> rules = {
        {"sea", 0.0f, 0.1f, 0.0f, 1.0f, 0.0f, 90.0f},
        {"snow", 0.8f, 1.0f, 0.0f, 1.0f, 0.0f, 90.0f},
        {"grass", 0.2f, 0.6f, 0.0f, 1.0f, 0.0f, 90.0f},
    };
    WorldGrid h = make_world_grid(2, 2, 1.0f), m = make_world_grid(2, 2, 1.0f, 0.5f);
    h.v = {105.0f, -2.0f, 50.0f, 95.0f};  // 1.05 x heightScale, -0.02 x heightScale
    m.v = {0.5f, 1.2f, 0.5f, -0.1f};      // out of range moisture is clamped too
    auto ids = classify_biomes(h, m, p, rules);
    REQUIRE(ids.ok());
    CHECK((*ids) == std::vector<std::uint8_t>{1, 0, 2, 1});  // the peak is snow (the top rule), the sea floor is sea
}

TEST_CASE("world map: detail keeps the painting, adds noise and erosion, and is deterministic") {
    WorldMapParams p;
    p.size = 64.0f;
    p.heightScale = 100.0f;
    p.seed = 7;
    const WorldGrid base = hill(8, 1.0f, 1.0f);

    auto a = refine_detail(base, p, 33);
    auto b = refine_detail(base, p, 33);
    REQUIRE(a.ok());
    REQUIRE(b.ok());
    CHECK(a->w == 33);
    CHECK(a->h == 33);
    CHECK(a->cellSize == doctest::Approx(2.0f));
    CHECK(same_bits(a->v, b->v));
    CHECK(a->at(16, 16) > a->at(0, 0));  // the painted hill is kept
    CHECK(a->at(0, 0) >= 0.0f);          // no negative heights

    // Another seed gives another world; no erosion and no detail gives exactly the painting.
    WorldMapParams other = p;
    other.seed = 8;
    CHECK_FALSE(same_bits(refine_detail(base, other, 33)->v, a->v));
    WorldMapParams plain = p;
    plain.erode = false;
    plain.detailAmplitude = 0.0f;
    auto painted = refine_detail(base, plain, 33);
    REQUIRE(painted.ok());
    for (int y = 0; y < 33; ++y)
        for (int x = 0; x < 33; ++x)
            CHECK(painted->at(x, y) == base.sample(float(x) / 32.0f, float(y) / 32.0f) * 100.0f);

    // The low frequencies are the painting: a 9 x 9 block mean of the detail follows the painted mean within the detail.
    float worst = 0.0f;
    for (int y = 4; y < 29; y += 8)
        for (int x = 4; x < 29; x += 8) {
            double mean = 0.0, ref = 0.0;
            for (int j = -4; j <= 4; ++j)
                for (int i = -4; i <= 4; ++i) {
                    mean += double(a->at(x + i, y + j));
                    ref += double(painted->at(x + i, y + j));
                }
            worst = std::max(worst, float(std::fabs(mean - ref) / 81.0));
        }
    CHECK(worst < 0.2f * 100.0f);  // the detail and the erosion move a block mean by a fraction of the relief
}

TEST_CASE("world map: a tile rebuilt alone equals the whole map bit for bit, aligned or not") {
    WorldMapParams p;
    p.size = 512.0f;
    p.heightScale = 120.0f;
    p.seed = 3;
    p.noise.frequency = 0.05f;
    const int samples = 385;  // 3 x 3 tiles: the middle one has all eight neighbours
    const WorldGrid base = hill(16, 1.0f, 1.0f);
    auto whole = refine_detail(base, p, samples);
    REQUIRE(whole.ok());
    const WorldGrid& w = *whole;

    // Erosion really changes the heights (otherwise the contract is trivial).
    WorldMapParams calm = p;
    calm.erode = false;
    CHECK_FALSE(same_bits(refine_detail(base, calm, samples)->v, w.v));

    const WorldRect rects[] = {
        {128, 128, 128, 128},  // the interior tile
        {0, 0, 128, 128},      // a corner tile
        {256, 256, 129, 129},  // the last tile, with the final sample line
        {128, 0, 128, 128},    // an edge tile
        {5, 9, 12, 7},         // not aligned, inside one tile
        {100, 90, 60, 70},     // not aligned, over four tiles
        {380, 380, 5, 5},      // the corner
    };
    for (const WorldRect& r : rects) {
        auto tile = refine_detail_tile(base, p, samples, r);
        REQUIRE(tile.ok());
        REQUIRE(tile->w == r.w);
        REQUIRE(tile->h == r.h);
        bool equal = true;
        for (int y = 0; y < r.h; ++y)
            for (int x = 0; x < r.w; ++x)
                if (std::memcmp(&tile->v[std::size_t(y * r.w + x)], &w.v[std::size_t((r.y + y) * samples + r.x + x)],
                                sizeof(float)) != 0)
                    equal = false;
        CHECK_MESSAGE(equal, "tile x " << r.x << " y " << r.y << " " << r.w << " x " << r.h);
    }

    // Without droplets, and with a few thermal iterations, the contract holds too (the halo is what the iterations reach).
    WorldMapParams thermalOnly = p;
    thermalOnly.hydraulic.droplets = 0;
    thermalOnly.thermal.iterations = 7;
    auto wholeThermal = refine_detail(base, thermalOnly, samples);
    auto tileThermal = refine_detail_tile(base, thermalOnly, samples, WorldRect{120, 130, 20, 20});
    REQUIRE(wholeThermal.ok());
    REQUIRE(tileThermal.ok());
    for (int y = 0; y < 20; ++y)
        for (int x = 0; x < 20; ++x) CHECK(tileThermal->at(x, y) == wholeThermal->at(120 + x, 130 + y));

    CHECK(refine_detail_halo(p) == 3 * 30 + 30 + 3 + 2);
    thermalOnly.erode = false;
    CHECK(refine_detail_halo(thermalOnly) == 0);
}

TEST_CASE("world map: the tiles a painted change affects are the ones that change") {
    WorldMapParams p;
    p.size = 512.0f;
    p.heightScale = 120.0f;
    p.seed = 5;
    p.noise.frequency = 0.05f;
    const int samples = 385;
    WorldGrid base = hill(16, 1.0f, 1.0f);
    auto before = refine_detail(base, p, samples);
    REQUIRE(before.ok());

    // Repaint a few pixels near the top-left corner: base pixel (1, 2) .. (2, 3).
    const WorldRect changed{1, 2, 2, 2};
    for (int y = 2; y < 4; ++y)
        for (int x = 1; x < 3; ++x) base.v[std::size_t(y * 16 + x)] += 0.3f;
    auto after = refine_detail(base, p, samples);
    REQUIRE(after.ok());
    auto tiles = refine_detail_affected_tiles(p, samples, 16, 16, changed);
    REQUIRE(tiles.ok());
    REQUIRE_FALSE(tiles->empty());
    CHECK(tiles->size() < 9);  // the far corner is untouched
    CHECK(tiles->front() == WorldRect{0, 0, 128, 128});
    std::set<std::pair<int, int>> touched;
    for (const WorldRect& t : *tiles) touched.insert({t.x / kWorldMapTile, t.y / kWorldMapTile});
    int differing = 0;
    for (int y = 0; y < samples; ++y)
        for (int x = 0; x < samples; ++x)
            if (before->at(x, y) != after->at(x, y)) {
                ++differing;
                CHECK(touched.count({std::min(x / kWorldMapTile, 2), std::min(y / kWorldMapTile, 2)}) == 1);
            }
    CHECK(differing > 0);
    // Rebuilding just those tiles gives the new whole map.
    for (const WorldRect& t : *tiles) {
        auto tile = refine_detail_tile(base, p, samples, t);
        REQUIRE(tile.ok());
        for (int y = 0; y < t.h; ++y)
            for (int x = 0; x < t.w; ++x) CHECK(tile->at(x, y) == after->at(t.x + x, t.y + y));
    }
    // A change in the middle reaches the neighbours; one corner pixel reaches fewer tiles than the middle.
    auto middle = refine_detail_affected_tiles(p, samples, 16, 16, WorldRect{7, 7, 2, 2});
    REQUIRE(middle.ok());
    CHECK(middle->size() > tiles->size());
    CHECK_FALSE(refine_detail_affected_tiles(p, samples, 16, 16, WorldRect{15, 15, 2, 2}).ok());
    CHECK_FALSE(refine_detail_affected_tiles(p, samples, 16, 16, WorldRect{}).ok());
    CHECK_FALSE(refine_detail_affected_tiles(p, 1, 16, 16, changed).ok());
}

TEST_CASE("world map: flow accumulation drains every raindrop to the edge, through basins") {
    const WorldGrid none;
    WorldGrid v = valley(33);
    auto flow = flow_accumulation(v, none);
    REQUIRE(flow.ok());
    CHECK(flow->w == 33);
    // Every drop of rain ends in an edge cell: the flow of the edge cells adds up to 1.
    auto edge_sum = [](const WorldGrid& f) {
        double sum = 0.0;
        for (int y = 0; y < f.h; ++y)
            for (int x = 0; x < f.w; ++x)
                if (x == 0 || y == 0 || x == f.w - 1 || y == f.h - 1) sum += double(f.at(x, y));
        return sum;
    };
    CHECK(edge_sum(*flow) == doctest::Approx(1.0).epsilon(1e-4));
    CHECK(flow->at(16, 32) > 0.3f);  // the mouth of the valley collects the fan above it
    CHECK(flow->at(16, 20) > flow->at(16, 10));
    CHECK(flow->at(3, 3) < 0.01f);

    // A bowl in the valley is filled and the water leaves over its lowest rim: the same sum, and the mouth still gets it.
    WorldGrid bowl = v;
    for (int y = 14; y < 19; ++y)
        for (int x = 14; x < 19; ++x) bowl.v[std::size_t(y * 33 + x)] -= 6.0f;
    auto bowlFlow = flow_accumulation(bowl, none);
    REQUIRE(bowlFlow.ok());
    CHECK(edge_sum(*bowlFlow) == doctest::Approx(1.0).epsilon(1e-4));
    CHECK(bowlFlow->at(16, 32) > 0.3f);

    // The rainfall weights the drops; a dry map has no flow; the rainfall may have another size.
    WorldGrid wet = make_world_grid(2, 2, 1.0f, 0.0f);
    wet.v = {0.0f, 1.0f, 0.0f, 1.0f};  // rain only on the east
    auto east = flow_accumulation(v, wet);
    REQUIRE(east.ok());
    CHECK(edge_sum(*east) == doctest::Approx(1.0).epsilon(1e-4));
    CHECK(east->at(2, 2) < 0.5f * flow->at(2, 2));
    auto dry = flow_accumulation(v, make_world_grid(4, 4, 1.0f, 0.0f));
    REQUIRE(dry.ok());
    CHECK(*std::max_element(dry->v.begin(), dry->v.end()) == 0.0f);

    // Flat ground is no trap: it drains outwards.
    auto flat = flow_accumulation(make_world_grid(9, 9, 1.0f, 5.0f), none);
    REQUIRE(flat.ok());
    CHECK(edge_sum(*flat) == doctest::Approx(1.0).epsilon(1e-4));
}

TEST_CASE("world map: rivers run downhill from the sources to the edge, the sea or a lake, and tributaries join") {
    WorldMapParams p;
    p.heightScale = 100.0f;
    p.seaLevel = 0.0f;
    p.riverThreshold = 0.02f;
    const WorldGrid none;
    const WorldGrid v = valley(33);
    auto flow = flow_accumulation(v, none);
    REQUIRE(flow.ok());
    auto rivers = trace_rivers(v, *flow, p);
    REQUIRE(rivers.ok());
    REQUIRE_FALSE(rivers->empty());
    const RiverPath& main = rivers->front();
    CHECK(main.points.size() >= 10);
    CHECK(main.points.front().y < 8.0f);              // it starts in the upper part
    CHECK(main.points.back() == Vec2(16.0f, 32.0f));  // and leaves through the bottom edge
    CHECK(main.flow > 0.3f);
    for (std::size_t i = 1; i < main.points.size(); ++i) {  // downhill all the way
        CHECK(v.sample_at(main.points[i].x, main.points[i].y) <=
              v.sample_at(main.points[i - 1].x, main.points[i - 1].y) + 1e-4f);
        CHECK(std::fabs(main.points[i].x - main.points[i - 1].x) <= 1.5f);
        CHECK(std::fabs(main.points[i].y - main.points[i - 1].y) <= 1.5f);
    }
    for (std::size_t i = 1; i < rivers->size(); ++i) CHECK((*rivers)[i].flow <= (*rivers)[i - 1].flow);
    // A higher threshold keeps fewer cells; 1 keeps none above the sea.
    p.riverThreshold = 0.2f;
    auto fewer = trace_rivers(v, *flow, p);
    REQUIRE(fewer.ok());
    CHECK(fewer->front().points.front().y > main.points.front().y);
    p.riverThreshold = 1.0f;
    CHECK(trace_rivers(v, *flow, p)->empty());
    // The sea ends a river: with the sea at 6 m (0.06 of 100) the river stops on the first cell at or under it.
    p.riverThreshold = 0.02f;
    p.seaLevel = 0.06f;
    auto toSea = trace_rivers(v, *flow, p);
    REQUIRE(toSea.ok());
    REQUIRE_FALSE(toSea->empty());
    const Vec2 mouth = toSea->front().points.back();
    CHECK(v.at(int(mouth.x), int(mouth.y)) <= 6.0f);
    CHECK(mouth.y < 32.0f);

    // A river over a noisy terrain: every path ends at the edge, the sea, a lake, or exactly on a point of a larger river.
    WorldMapParams q;
    q.size = 128.0f;
    q.heightScale = 100.0f;
    q.seed = 21;
    q.riverThreshold = 0.0008f;
    q.lakeMinCells = 4;
    q.lakeMinDepth = 0.5f;
    q.hydraulic.droplets = 20000;
    auto land = refine_detail(hill(8, 1.0f, 1.0f), q, 129);
    REQUIRE(land.ok());
    auto landFlow = flow_accumulation(*land, none);
    REQUIRE(landFlow.ok());
    auto landRivers = trace_rivers(*land, *landFlow, q);
    auto landLakes = fill_basins(*land, q);
    REQUIRE(landRivers.ok());
    REQUIRE(landLakes.ok());
    REQUIRE(landRivers->size() > 3);
    std::set<std::uint32_t> lakeCells;
    for (const LakeBasin& l : *landLakes) lakeCells.insert(l.cells.begin(), l.cells.end());
    int joined = 0;
    for (std::size_t i = 0; i < landRivers->size(); ++i) {
        const RiverPath& r = (*landRivers)[i];
        REQUIRE(r.points.size() >= 2);
        const Vec2 end = r.points.back();
        const int ex = int(end.x), ey = int(end.y);
        const bool edge = ex == 0 || ey == 0 || ex == 128 || ey == 128;
        const bool sea = land->at(ex, ey) <= q.seaLevel * q.heightScale;
        const bool lake = lakeCells.count(std::uint32_t(ey * 129 + ex)) == 1;
        bool onRiver = false;
        for (std::size_t k = 0; k < landRivers->size() && !onRiver; ++k)
            if (k != i && (*landRivers)[k].flow >= r.flow)
                for (const Vec2& pt : (*landRivers)[k].points)
                    if (pt == end) onRiver = true;
        CHECK_MESSAGE((edge || sea || lake || onRiver), "river " << i << " ends at " << end.x << "," << end.y);
        if (onRiver && !edge && !sea && !lake) ++joined;
    }
    CHECK(joined > 0);

    // The same input gives the same rivers.
    auto again = trace_rivers(*land, *landFlow, q);
    REQUIRE(again.ok());
    CHECK(hash_rivers(*again) == hash_rivers(*landRivers));
}

TEST_CASE("world map: a basin fills to its spill level, small, shallow and sea basins are no lakes") {
    WorldMapParams p;
    p.heightScale = 100.0f;
    p.seaLevel = 0.05f;  // 5 m
    p.lakeMinCells = 16;
    p.lakeMinDepth = 2.0f;
    WorldGrid g = make_world_grid(24, 24, 1.0f, 10.0f);
    auto carve = [&](int x0, int y0, int n, float height) {
        for (int y = y0; y < y0 + n; ++y)
            for (int x = x0; x < x0 + n; ++x) g.v[std::size_t(y * 24 + x)] = height;
    };
    carve(3, 3, 5, 6.0f);  // a lake: 25 cells, 4 m deep
    g.v[std::size_t(5 * 24 + 5)] = 3.0f;
    carve(14, 3, 2, 6.0f);  // too small: 4 cells
    carve(3, 14, 5, 9.0f);  // too shallow: 1 m
    carve(14, 14, 5,
          2.0f);  // a pit whose way out is a 4 m channel to the east edge: its level is 4 m, under the 5 m sea
    for (int x = 19; x < 24; ++x) g.v[std::size_t(16 * 24 + x)] = 4.0f;
    auto lakes = fill_basins(g, p);
    REQUIRE(lakes.ok());
    REQUIRE(lakes->size() == 1);
    const LakeBasin& lake = lakes->front();
    CHECK(lake.level == 10.0f);  // the plateau around it is the spill
    CHECK(lake.cells.size() == 25);
    CHECK(std::is_sorted(lake.cells.begin(), lake.cells.end()));
    for (std::uint32_t c : lake.cells) CHECK(g.v[c] < lake.level);
    CHECK(lake.cells.front() == std::uint32_t(3 * 24 + 3));

    // Easier thresholds keep the small and the shallow ones, in decreasing size.
    p.lakeMinCells = 1;
    p.lakeMinDepth = 0.5f;
    auto more = fill_basins(g, p);
    REQUIRE(more.ok());
    REQUIRE(more->size() == 3);
    CHECK((*more)[0].cells.size() >= (*more)[1].cells.size());
    CHECK((*more)[1].cells.size() >= (*more)[2].cells.size());
    p.seaLevel = 0.0f;  // the sunken one has a 4 m level above a sea at 0
    CHECK(fill_basins(g, p)->size() == 4);

    // The spill is the lowest rim: a bowl with a notch fills only to the notch.
    WorldGrid notch = make_world_grid(16, 16, 1.0f, 10.0f);
    for (int y = 4; y < 11; ++y)
        for (int x = 4; x < 11; ++x) notch.v[std::size_t(y * 16 + x)] = 2.0f;
    for (int y = 0; y <= 3; ++y) notch.v[std::size_t(y * 16 + 7)] = 8.0f;  // a channel at 8 m from the rim to the edge
    p.lakeMinCells = 4;
    auto notched = fill_basins(notch, p);
    REQUIRE(notched.ok());
    REQUIRE(notched->size() == 1);
    CHECK(notched->front().level == 8.0f);
    CHECK(notched->front().cells.size() == 49);

    // A lake ends the river that flows into it.
    WorldMapParams r;
    r.heightScale = 100.0f;
    r.seaLevel = 0.0f;
    r.lakeMinCells = 5;
    r.lakeMinDepth = 1.0f;
    r.riverThreshold = 0.02f;
    WorldGrid bowl = valley(33);
    for (int y = 14; y < 19; ++y)
        for (int x = 14; x < 19; ++x) bowl.v[std::size_t(y * 33 + x)] -= 6.0f;
    auto bowlLakes = fill_basins(bowl, r);
    REQUIRE(bowlLakes.ok());
    REQUIRE(bowlLakes->size() >= 1);
    const LakeBasin& bl = bowlLakes->front();
    // The level is the lowest height the water can leave over: a rim cell next to the basin has exactly that height.
    std::set<std::uint32_t> inLake(bl.cells.begin(), bl.cells.end());
    float lowestRim = 1.0e9f;
    for (std::uint32_t c : bl.cells)
        for (int dy = -1; dy <= 1; ++dy)
            for (int dx = -1; dx <= 1; ++dx) {
                const std::uint32_t n = std::uint32_t((int(c) / 33 + dy) * 33 + int(c) % 33 + dx);
                if (!inLake.count(n)) lowestRim = std::min(lowestRim, bowl.v[n]);
            }
    CHECK(bl.level == lowestRim);
    auto bowlFlow = flow_accumulation(bowl, WorldGrid{});
    auto bowlRivers = trace_rivers(bowl, *bowlFlow, r);
    REQUIRE(bowlRivers.ok());
    REQUIRE(bowlRivers->size() >= 2);
    bool endsInLake = false, startsBelow = false;
    for (const RiverPath& path : *bowlRivers) {
        const std::uint32_t end = std::uint32_t(int(path.points.back().y) * 33 + int(path.points.back().x));
        if (inLake.count(end)) endsInLake = true;
        const std::uint32_t begin = std::uint32_t(int(path.points.front().y) * 33 + int(path.points.front().x));
        if (path.points.front().y > 18.0f && !inLake.count(begin)) startsBelow = true;
    }
    CHECK(endsInLake);
    CHECK(startsBelow);
}

TEST_CASE("world map: the lee of a ridge is drier than its windward side") {
    WorldMapParams p;
    p.heightScale = 100.0f;
    p.rainShadowStrength = 0.8f;
    p.rainShadowRange = 0.25f;
    p.windDirection = 90.0f;  // towards the east: the wind comes from the west
    WorldGrid ridge = make_world_grid(33, 33, 1.0f);
    for (int y = 0; y < 33; ++y)
        for (int x = 0; x < 33; ++x)
            ridge.v[std::size_t(y * 33 + x)] = 100.0f * std::max(0.0f, 1.0f - std::fabs(float(x - 16)) / 4.0f);
    const WorldGrid none;
    auto m = rain_shadow(ridge, none, p);
    REQUIRE(m.ok());
    CHECK(m->at(8, 16) == doctest::Approx(0.5f));   // upwind of the ridge: the rain is untouched
    CHECK(m->at(13, 16) == doctest::Approx(0.5f));  // the windward slope keeps its rain
    CHECK(m->at(20, 16) < 0.15f);                   // the lee, near the ridge
    CHECK(m->at(20, 16) < m->at(8, 16));
    CHECK(m->at(24, 16) > m->at(20, 16));           // it recovers with the distance
    CHECK(m->at(30, 16) == doctest::Approx(0.5f));  // beyond the range (8 cells)
    for (float f : m->v) CHECK((f >= 0.0f && f <= 1.0f));
    // The wind from the east flips it.
    p.windDirection = 270.0f;
    auto flipped = rain_shadow(ridge, none, p);
    REQUIRE(flipped.ok());
    CHECK(flipped->at(12, 16) < 0.15f);
    CHECK(flipped->at(20, 16) == doctest::Approx(0.5f));
    // A north-south wind does not shade the columns of a ridge that runs north-south.
    p.windDirection = 0.0f;
    auto northward = rain_shadow(ridge, none, p);
    REQUIRE(northward.ok());
    CHECK(northward->at(20, 16) == doctest::Approx(0.5f));
    // Strength 0 is the rainfall itself, sampled bilinearly; the rainfall may have another size.
    p.windDirection = 90.0f;
    p.rainShadowStrength = 0.0f;
    const WorldGrid rain = make_world_grid(4, 4, 1.0f, 0.25f);
    auto off = rain_shadow(ridge, rain, p);
    REQUIRE(off.ok());
    for (float f : off->v) CHECK(f == doctest::Approx(0.25f));
    // A big grid is shaded too (the shadow is computed on a coarse grid): a wide ridge on 513 x 513.
    WorldGrid big = make_world_grid(513, 513, 1.0f);
    for (int y = 0; y < 513; ++y)
        for (int x = 0; x < 513; ++x)
            big.v[std::size_t(y * 513 + x)] = 100.0f * std::max(0.0f, 1.0f - std::fabs(float(x - 256)) / 64.0f);
    p.rainShadowStrength = 0.8f;
    auto bigM = rain_shadow(big, none, p);
    REQUIRE(bigM.ok());
    CHECK(bigM->at(300, 100) < 0.15f);
    CHECK(bigM->at(100, 100) == doctest::Approx(0.5f));
}

TEST_CASE("world map: every algorithm gives the same bits on 0, 1 and many job threads") {
    WorldMapParams p;
    p.size = 256.0f;
    p.heightScale = 100.0f;
    p.seed = 99;
    p.lakeMinCells = 3;
    p.lakeMinDepth = 0.2f;
    p.riverThreshold = 0.005f;
    const WorldGrid base = hill(16, 1.0f, 1.0f);
    auto run = [&]() {
        std::vector<std::uint64_t> hashes;
        auto land = refine_detail(base, p, 257);
        REQUIRE(land.ok());
        hashes.push_back(hash_floats(land->v));
        auto tile = refine_detail_tile(base, p, 257, WorldRect{100, 100, 90, 90});
        REQUIRE(tile.ok());
        hashes.push_back(hash_floats(tile->v));
        auto flow = flow_accumulation(*land, WorldGrid{});
        REQUIRE(flow.ok());
        hashes.push_back(hash_floats(flow->v));
        auto rivers = trace_rivers(*land, *flow, p);
        REQUIRE(rivers.ok());
        hashes.push_back(hash_rivers(*rivers));
        auto lakes = fill_basins(*land, p);
        REQUIRE(lakes.ok());
        std::vector<float> lakeData;
        for (const LakeBasin& l : *lakes) {
            lakeData.push_back(l.level);
            for (std::uint32_t c : l.cells) lakeData.push_back(float(c));
        }
        hashes.push_back(hash_floats(lakeData));
        auto moisture = rain_shadow(*land, WorldGrid{}, p);
        REQUIRE(moisture.ok());
        hashes.push_back(hash_floats(moisture->v));
        return hashes;
    };
    const std::vector<std::uint64_t> reference = run();  // no pool
    for (const jobs::Settings& s :
         {jobs::Settings::inline_jobs(), jobs::Settings::threads(1), jobs::Settings::threads(4)}) {
        PoolScope pool(s);
        CHECK(run() == reference);
    }
}

TEST_CASE("world map: refined heights are never below 0, also over a flat sea with erosion") {
    WorldMapParams p;
    p.size = 64.0f;
    p.heightScale = 100.0f;
    p.seed = 3;
    p.hydraulic.droplets = 20000;
    WorldGrid base = make_world_grid(8, 8, 1.0f);
    for (float& v : base.v) v = 0.0f;  // a flat sea
    for (int y = 5; y < 8; ++y)
        for (int x = 5; x < 8; ++x) base.v[std::size_t(y * 8 + x)] = 0.6f;  // with a coast
    auto land = refine_detail(base, p, 65);
    REQUIRE(land.ok());
    for (float v : land->v) CHECK(v >= 0.0f);
}

TEST_CASE("world map: small grids are pinned bit for bit") {
    WorldMapParams p;
    p.size = 64.0f;
    p.heightScale = 100.0f;
    p.seed = 7;
    p.lakeMinCells = 2;
    p.lakeMinDepth = 0.1f;
    p.riverThreshold = 0.01f;
    const WorldGrid base = hill(8, 1.0f, 1.0f);
    auto land = refine_detail(base, p, 33);
    REQUIRE(land.ok());
    auto flow = flow_accumulation(*land, WorldGrid{});
    REQUIRE(flow.ok());
    auto rivers = trace_rivers(*land, *flow, p);
    REQUIRE(rivers.ok());
    auto moisture = rain_shadow(*land, WorldGrid{}, p);
    REQUIRE(moisture.ok());
    auto lakes = fill_basins(*land, p);
    REQUIRE(lakes.ok());
    CHECK(hash_floats(land->v) == 14489864253034763088ULL);
    CHECK(hash_floats(flow->v) == 7073861493877136986ULL);
    CHECK(hash_rivers(*rivers) == 3976582616856037741ULL);
    CHECK(hash_floats(moisture->v) == 12805122315031283441ULL);
    CHECK(lakes->size() == 0u);
    CHECK(rivers->size() == 28u);
}

TEST_CASE("world map: bad input is refused before any work, with a hint") {
    WorldMapParams p;
    p.size = 64.0f;
    const WorldGrid base = hill(8, 1.0f, 1.0f);
    CHECK_FALSE(refine_detail(base, p, 1).ok());
    CHECK_FALSE(refine_detail(base, p, kMaxHeightfieldSide + 1).ok());
    CHECK_FALSE(refine_detail(WorldGrid{}, p, 33).ok());
    CHECK_FALSE(refine_detail_tile(base, p, 33, WorldRect{30, 0, 8, 4}).ok());
    CHECK_FALSE(refine_detail_tile(base, p, 33, WorldRect{}).ok());
    WorldMapParams bad = p;
    bad.heightScale = 0.0f;
    CHECK_FALSE(refine_detail(base, bad, 33).ok());
    // The droplets of a big terrain are counted over the whole map and refused up front (a 4097 x 4097 terrain at the
    // most droplets one 1024 x 1024 area may have).
    WorldMapParams heavy = p;
    heavy.hydraulic.droplets = 8000000;
    auto capped = refine_detail(base, heavy, 4097);
    REQUIRE_FALSE(capped.ok());
    CHECK(capped.error().message.find("steps") != std::string::npos);
    CHECK_FALSE(capped.error().hint.empty());
    WorldMapParams noisy = p;
    noisy.noise.octaves = 16;
    noisy.noise.dimension = 3;  // the warp costs 3 evaluations per octave
    noisy.noise.warpAmplitude = 10.0f;
    noisy.noise.warpOctaves = 8;
    noisy.erode = false;                               // so that only the noise work can refuse it
    auto noisyBig = refine_detail(base, noisy, 8000);  // 64M samples (under the grid cap) x 40 evaluations
    REQUIRE_FALSE(noisyBig.ok());
    CHECK_MESSAGE(noisyBig.error().message.find(std::to_string(kMaxNoiseFillWork)) != std::string::npos,
                  noisyBig.error().message);
    CHECK_FALSE(noisyBig.error().hint.empty());

    const WorldGrid none;
    WorldGrid h = hill(16, 1.0f, 10.0f);
    CHECK_FALSE(flow_accumulation(WorldGrid{}, none).ok());
    CHECK_FALSE(flow_accumulation(h, make_world_grid(1, 4, 1.0f)).ok());
    auto flow = flow_accumulation(h, none);
    REQUIRE(flow.ok());
    auto mismatch = trace_rivers(h, make_world_grid(5, 5, 1.0f), p);
    REQUIRE_FALSE(mismatch.ok());
    CHECK_FALSE(mismatch.error().hint.empty());
    WorldMapParams q;
    q.riverThreshold = 2.0f;
    CHECK_FALSE(trace_rivers(h, *flow, q).ok());
    q = WorldMapParams{};
    q.lakeMinCells = 0;
    CHECK_FALSE(fill_basins(h, q).ok());
    q = WorldMapParams{};
    q.windDirection = 400.0f;
    CHECK_FALSE(rain_shadow(h, none, q).ok());
    q = WorldMapParams{};
    q.rainShadowRange = -1.0f;
    CHECK_FALSE(rain_shadow(h, none, q).ok());
    WorldGrid nan = h;
    nan.v[3] = std::nanf("");
    CHECK_FALSE(flow_accumulation(nan, none).ok());
    CHECK_FALSE(fill_basins(nan, WorldMapParams{}).ok());
}
