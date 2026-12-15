// M110 P5: a Spline that shapes a Terrain (fa/scene/terrain_spline.h): flatten and carve with a falloff, bit-for-bit restore, several
// splines composing in a fixed order, the splat layer, the re-apply when the spline changes, a moved terrain and the foliage helpers.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <cstring>
#include <string>
#include <vector>

#include "fa/scene/components.h"
#include "fa/scene/terrain.h"
#include "fa/scene/terrain_spline.h"
#include "fa/scene/world.h"

using namespace fa;

namespace {

constexpr float kScale =
    20.0f;  // metres of a white sample: one raw step is 0.0003 m, so a rounded sample is within 0.00016 m

struct Scene {
    World world;
    Entity terrain = kNullEntity;
    std::shared_ptr<TerrainHeights> h;
    std::vector<std::uint16_t> original;

    // A 64 x 64 m terrain of 65 x 65 samples (1 m cells) centred on `at`, with a bumpy surface between 4.6 and 5.5 m, and splat map 0
    // (64 x 64 texels, all layer 0) when `withSplat`.
    explicit Scene(Vec3 at = {0, 0, 0}, int samples = 65, bool withSplat = false) {
        ensure_builtin_components();
        terrain = world.create("ground");
        Transform& tr = world.add<Transform>(terrain);
        tr.position = at;
        Terrain3D& t = world.add<Terrain3D>(terrain);
        t.size = {float(samples - 1), float(samples - 1)};
        t.heightScale = kScale;
        t.heightmap = "memory.height.png";
        h = TerrainHeights::flat(samples, 0);
        for (int r = 0; r < samples; ++r)
            for (int c = 0; c < samples; ++c)
                h->data[std::size_t(r) * std::size_t(samples) + std::size_t(c)] =
                    std::uint16_t(15000 + (c * 37 + r * 91) % 3000);
        if (withSplat) {
            TerrainSplat& m = h->splat[0];
            m.size = samples - 1;
            m.rgba.assign(std::size_t(m.size) * std::size_t(m.size) * 4, 0);
            for (std::size_t p = 0; p < m.rgba.size(); p += 4) m.rgba[p] = 255;
        }
        world.terrain().adopt(terrain, t.heightmap, h);
        original = h->data;
    }

    Entity spline(const std::string& id, const char* points, float width = 6.0f) {
        Entity e = world.create(id, id);
        world.add<Transform>(e);
        Spline& s = world.add<Spline>(e);
        s.points = Json::parse(points);
        s.width = width;
        return e;
    }

    double height_at(int c, int r) const {  // metres, local to a terrain whose origin is the world's
        return double(h->data[std::size_t(r) * std::size_t(h->samples) + std::size_t(c)]) / 65535.0 * kScale;
    }
};

// A straight road along x from -20 to 20 at y = 4.
const char* kRoadX = R"([{"position":[-20,4,0],"mode":"corner"},{"position":[20,4,0],"mode":"corner"}])";
// A straight road along z from -20 to 20 at y = 7.
const char* kRoadZ = R"([{"position":[0,7,-20],"mode":"corner"},{"position":[0,7,20],"mode":"corner"}])";

// The distance on the ground from the world point of sample (c, r) of Scene{} (x = c - 32, z = r - 32) to the segment x in -20..20, z = 0.
double dist_to_road_x(int c, int r) {
    const double x = double(c) - 32.0, z = double(r) - 32.0;
    const double dx = std::max(std::fabs(x) - 20.0, 0.0);
    return std::hypot(dx, z);
}

TerrainSplineParams flatten(float falloff = 8.0f) {
    TerrainSplineParams p;
    p.falloff = falloff;
    return p;
}

}  // namespace

TEST_CASE("terrain spline: flatten puts the band on the curve and leaves what is outside the falloff bit for bit") {
    Scene s;
    Entity road = s.spline("road", kRoadX);  // width 6: half 3, falloff 8: reach 11
    auto rep = terrain_spline_apply(s.world, s.terrain, road, flatten());
    REQUIRE(rep.ok());
    CHECK(rep->modifiers == 1);
    CHECK(rep->heightSamples > 0);
    int flat = 0, outside = 0, blend = 0;
    for (int r = 0; r < 65; ++r)
        for (int c = 0; c < 65; ++c) {
            const double d = dist_to_road_x(c, r);
            const std::size_t at = std::size_t(r) * 65 + std::size_t(c);
            if (d <= 3.0) {
                CHECK(std::fabs(s.height_at(c, r) - 4.0) < 1e-3);
                ++flat;
            } else if (d >= 11.01) {
                CHECK(s.h->data[at] == s.original[at]);
                ++outside;
            } else {
                // the blend lies between the original and the curve's height
                const double was = double(s.original[at]) / 65535.0 * kScale, now = s.height_at(c, r);
                CHECK(now <= was + 1e-3);
                CHECK(now >= 4.0 - 1e-3);
                ++blend;
            }
        }
    CHECK(flat > 100);
    CHECK(outside > 1000);
    CHECK(blend > 100);
    // the rectangle the report names holds every changed sample
    for (int r = 0; r < 65; ++r)
        for (int c = 0; c < 65; ++c)
            if (s.h->data[std::size_t(r) * 65 + std::size_t(c)] != s.original[std::size_t(r) * 65 + std::size_t(c)]) {
                CHECK(c >= rep->heights.c0);
                CHECK(c <= rep->heights.c1);
                CHECK(r >= rep->heights.r0);
                CHECK(r <= rep->heights.r1);
            }
    // a bigger falloff reaches farther and a falloff of 0 is a hard edge
    CHECK(terrain_spline_remove(s.world, s.terrain, road).ok());
    TerrainSplineParams hard = flatten(0.0f);
    REQUIRE(terrain_spline_apply(s.world, s.terrain, road, hard).ok());
    for (int r = 0; r < 65; ++r)
        for (int c = 0; c < 65; ++c) {
            const double d = dist_to_road_x(c, r);
            const std::size_t at = std::size_t(r) * 65 + std::size_t(c);
            if (d > 3.01) CHECK(s.h->data[at] == s.original[at]);
            if (d <= 3.0) CHECK(std::fabs(s.height_at(c, r) - 4.0) < 1e-3);
        }
}

TEST_CASE(
    "terrain spline: the edit is live for the renderer and the collider (dirty rectangle, version, terrain revision)") {
    Scene s;
    Entity road = s.spline("road", kRoadX);
    const std::uint64_t version = s.h->version;
    const std::uint64_t revision = s.world.entity_revision(s.terrain);
    REQUIRE(terrain_spline_apply(s.world, s.terrain, road, flatten()).ok());
    CHECK(s.h->version > version);
    CHECK(s.world.entity_revision(s.terrain) > revision);
    TerrainRect dirty;
    REQUIRE(s.h->dirty_since(version, dirty));
    CHECK_FALSE(dirty.empty());
    CHECK(s.h->heightsUnsaved);
    float y = 0.0f;
    REQUIRE(terrain_height_at(s.world, s.terrain, 0.0f, 0.0f, y));  // the height queries (the collider's) see the road
    CHECK(y == doctest::Approx(4.0f).epsilon(1e-3));
}

TEST_CASE("terrain spline: carve digs depth below the curve and never raises the ground") {
    Scene s;
    // a low cell in the band: below the carved bed it stays as it is
    const std::size_t low = std::size_t(32) * 65 + 32;
    s.h->data[low] = 3000;
    s.original = s.h->data;
    Entity river = s.spline("river", kRoadX);
    TerrainSplineParams p = flatten();
    p.mode = TerrainSplineMode::Carve;
    p.depth = 1.5f;
    REQUIRE(terrain_spline_apply(s.world, s.terrain, river, p).ok());
    for (int r = 0; r < 65; ++r)
        for (int c = 0; c < 65; ++c) {
            const std::size_t at = std::size_t(r) * 65 + std::size_t(c);
            if (dist_to_road_x(c, r) <= 3.0) {
                if (at == low)
                    CHECK(s.h->data[at] == 3000);
                else
                    CHECK(std::fabs(s.height_at(c, r) - 2.5) < 1e-3);
            } else if (dist_to_road_x(c, r) >= 11.01) {
                CHECK(s.h->data[at] == s.original[at]);
            }
            CHECK(s.h->data[at] <= s.original[at]);  // never raised
        }
    // applying again with another depth replaces the modifier (the bed is absolute, not dug twice)
    p.depth = 2.0f;
    auto again = terrain_spline_apply(s.world, s.terrain, river, p);
    REQUIRE(again.ok());
    CHECK(again->modifiers == 1);
    CHECK(std::fabs(s.height_at(20, 32) - 2.0) < 1e-3);
}

TEST_CASE("terrain spline: remove restores the terrain bit for bit, and so does an apply that replaced an apply") {
    Scene s;
    Entity road = s.spline("road", kRoadX);
    TerrainSplineParams p = flatten();
    REQUIRE(terrain_spline_apply(s.world, s.terrain, road, p).ok());
    CHECK(s.h->data != s.original);
    CHECK(terrain_spline_state(s.world, s.terrain) != nullptr);
    // narrower: the samples the wide one changed come back before the narrow one applies
    p.width = 2.0f;
    p.falloff = 2.0f;
    REQUIRE(terrain_spline_apply(s.world, s.terrain, road, p).ok());
    for (int r = 0; r < 65; ++r)
        for (int c = 0; c < 65; ++c)
            if (dist_to_road_x(c, r) >= 3.01)
                CHECK(s.h->data[std::size_t(r) * 65 + std::size_t(c)] ==
                      s.original[std::size_t(r) * 65 + std::size_t(c)]);
    auto gone = terrain_spline_remove(s.world, s.terrain, road);
    REQUIRE(gone.ok());
    CHECK(gone->modifiers == 0);
    CHECK(s.h->data == s.original);
    CHECK(terrain_spline_state(s.world, s.terrain) == nullptr);  // nothing is kept for a terrain with no modifier
    auto twice = terrain_spline_remove(s.world, s.terrain, road);
    REQUIRE_FALSE(twice.ok());
    CHECK(twice.error().message.find("no modifier") != std::string::npos);
}

TEST_CASE("terrain spline: two splines compose in priority then entity order, whatever order they were applied in") {
    Scene s;
    Entity a = s.spline("a", kRoadX);
    Entity b = s.spline("b", kRoadZ);
    const std::size_t crossing = std::size_t(32) * 65 + 32;  // (0, 0): both bands are flat there

    REQUIRE(terrain_spline_apply(s.world, s.terrain, a, flatten()).ok());
    REQUIRE(terrain_spline_apply(s.world, s.terrain, b, flatten()).ok());
    const std::vector<std::uint16_t> ab = s.h->data;
    CHECK(std::fabs(s.height_at(32, 32) - 7.0) < 1e-3);  // b applies last (entity order): it wins

    REQUIRE(terrain_spline_remove(s.world, s.terrain, a).ok());
    REQUIRE(terrain_spline_remove(s.world, s.terrain, b).ok());
    CHECK(s.h->data == s.original);
    REQUIRE(terrain_spline_apply(s.world, s.terrain, b, flatten()).ok());
    REQUIRE(terrain_spline_apply(s.world, s.terrain, a, flatten()).ok());
    CHECK(s.h->data == ab);  // the same bits in the other order of calls

    // priority: a above b applies last
    TerrainSplineParams high = flatten();
    high.priority = 5;
    REQUIRE(terrain_spline_apply(s.world, s.terrain, a, high).ok());
    CHECK(std::fabs(s.height_at(32, 32) - 4.0) < 1e-3);
    CHECK(s.h->data[crossing] != ab[crossing]);

    // removing one gives the other back as if it were alone
    REQUIRE(terrain_spline_remove(s.world, s.terrain, a).ok());
    Scene alone;
    Entity b2 = alone.spline("b", kRoadZ);
    REQUIRE(terrain_spline_apply(alone.world, alone.terrain, b2, flatten()).ok());
    CHECK(s.h->data == alone.h->data);
}

TEST_CASE(
    "terrain spline: the splat layer is painted along the band with the falloff, and comes back with the terrain") {
    Scene s({0, 0, 0}, 65, true);
    const std::vector<std::uint8_t> splatBefore = s.h->splat[0].rgba;
    Entity road = s.spline("road", kRoadX);
    TerrainSplineParams p = flatten();
    p.paintLayer = 1;
    auto rep = terrain_spline_apply(s.world, s.terrain, road, p);
    REQUIRE(rep.ok());
    CHECK(rep->splatTexels > 0);
    const TerrainSplat& m = s.h->splat[0];
    auto texel = [&](int c, int r, int ch) {
        return int(m.rgba[(std::size_t(r) * 64 + std::size_t(c)) * 4 + std::size_t(ch)]);
    };
    // texel (c, r) is at x = c - 31.5, z = r - 31.5: on the road
    CHECK(texel(32, 31, 1) == 255);
    CHECK(texel(32, 31, 0) == 0);
    int blended = 0;
    for (int r = 0; r < 64; ++r)
        for (int c = 0; c < 64; ++c) {
            const double x = double(c) - 31.5, z = double(r) - 31.5;
            const double d = std::hypot(std::max(std::fabs(x) - 20.0, 0.0), z);
            const int sum = texel(c, r, 0) + texel(c, r, 1) + texel(c, r, 2) + texel(c, r, 3);
            CHECK(sum == 255);  // the weights stay whole
            if (d >= 11.01) {
                CHECK(texel(c, r, 0) == 255);
            } else if (d > 3.0 && d < 10.0) {
                CHECK(texel(c, r, 1) > 0);  // part of the layer, and less than on the road
                CHECK(texel(c, r, 1) < 255);
                ++blended;
            }
        }
    CHECK(blended > 50);
    // with paintStrength 0.5 the layer reaches half on the curve
    p.paintStrength = 0.5f;
    REQUIRE(terrain_spline_apply(s.world, s.terrain, road, p).ok());
    CHECK(texel(32, 31, 1) >= 126);
    CHECK(texel(32, 31, 1) <= 129);
    REQUIRE(terrain_spline_remove(s.world, s.terrain, road).ok());
    CHECK(m.rgba == splatBefore);
    CHECK(s.h->data == s.original);
}

TEST_CASE("terrain spline: a layer needs the splat map, and a dry run counts what it would paint without one") {
    Scene s;  // no splat map
    Entity road = s.spline("road", kRoadX);
    TerrainSplineParams p = flatten();
    p.paintLayer = 1;
    auto plan = terrain_spline_plan(s.world, s.terrain, road, p);
    REQUIRE(plan.ok());
    CHECK(plan->splatTexels > 0);
    CHECK(plan->heightSamples > 0);
    CHECK(s.h->data == s.original);  // a plan writes nothing and keeps nothing
    CHECK(terrain_spline_state(s.world, s.terrain) == nullptr);
    auto rep = terrain_spline_apply(s.world, s.terrain, road, p);
    REQUIRE_FALSE(rep.ok());
    CHECK(rep.error().message.find("splat map") != std::string::npos);
    CHECK(s.h->data == s.original);  // an error changes nothing
    CHECK(terrain_spline_state(s.world, s.terrain) == nullptr);
}

TEST_CASE("terrain spline: errors that teach") {
    Scene s;
    Entity road = s.spline("road", kRoadX);
    Entity plain = s.world.create("plain");
    s.world.add<Transform>(plain);
    auto none = terrain_spline_apply(s.world, s.terrain, plain, flatten());
    REQUIRE_FALSE(none.ok());
    CHECK(none.error().message.find("no Spline") != std::string::npos);

    Entity flat2d = s.spline("flat2d", kRoadX);
    s.world.get<Spline>(flat2d)->space = SplineSpace::Space2D;
    auto twoD = terrain_spline_apply(s.world, s.terrain, flat2d, flatten());
    REQUIRE_FALSE(twoD.ok());
    CHECK(twoD.error().message.find("2D") != std::string::npos);
    CHECK_FALSE(twoD.error().hint.empty());

    Entity one = s.spline("one", R"([{"position":[0,0,0]}])");
    auto short1 = terrain_spline_apply(s.world, s.terrain, one, flatten());
    REQUIRE_FALSE(short1.ok());
    CHECK(short1.error().message.find("fewer than 2") != std::string::npos);

    Entity zero = s.spline("zero", kRoadX, 0.0f);
    s.world.get<Spline>(zero)->points =
        Json::parse(R"([{"position":[0,0,0],"width":0},{"position":[10,0,0],"width":0}])");
    auto narrow = terrain_spline_apply(s.world, s.terrain, zero, flatten());
    REQUIRE_FALSE(narrow.ok());
    CHECK(narrow.error().message.find("no width") != std::string::npos);

    TerrainSplineParams bad = flatten();
    bad.falloff = -1.0f;
    auto neg = terrain_spline_apply(s.world, s.terrain, road, bad);
    REQUIRE_FALSE(neg.ok());
    CHECK(neg.error().message.find("falloff") != std::string::npos);
    bad = flatten();
    bad.paintLayer = 9;
    CHECK_FALSE(terrain_spline_apply(s.world, s.terrain, road, bad).ok());
    CHECK(s.h->data == s.original);
    CHECK(terrain_spline_state(s.world, s.terrain) == nullptr);
}

TEST_CASE(
    "terrain spline: terrain_splines_refresh applies again when the spline changes, and restores when it is gone") {
    Scene s;
    Entity road = s.spline("road", kRoadX);
    REQUIRE(terrain_spline_apply(s.world, s.terrain, road, flatten()).ok());
    CHECK(terrain_splines_refresh(s.world) == 0);  // nothing changed: nothing is written
    const std::vector<std::uint16_t> first = s.h->data;

    // the road moves 10 m up: the points change and the entity's revision with them
    s.world.get<Spline>(road)->points =
        Json::parse(R"([{"position":[-20,10,0],"mode":"corner"},{"position":[20,10,0],"mode":"corner"}])");
    s.world.bump_revision(road);
    CHECK(terrain_splines_refresh(s.world) == 1);
    CHECK(std::fabs(s.height_at(32, 32) - 10.0) < 1e-3);
    CHECK(terrain_splines_refresh(s.world) == 0);

    // the road moves along z by moving its entity (no revision bump is needed: the matrix differs)
    s.world.get<Transform>(road)->position = {0, 0, 10};
    CHECK(terrain_splines_refresh(s.world) == 1);
    CHECK(std::fabs(s.height_at(32, 42) - 10.0) < 1e-3);  // the road now crosses z = 10
    CHECK(s.h->data[std::size_t(32) * 65 + 32] != first[std::size_t(32) * 65 + 32]);

    // back to where it was: the same bits as the first time
    s.world.get<Transform>(road)->position = {0, 0, 0};
    s.world.get<Spline>(road)->points = Json::parse(kRoadX);
    s.world.bump_revision(road);
    CHECK(terrain_splines_refresh(s.world) == 1);
    CHECK(s.h->data == first);

    // the spline entity is destroyed: the terrain comes back
    s.world.destroy_immediate(road);
    CHECK(terrain_splines_refresh(s.world) == 1);
    CHECK(s.h->data == s.original);
    CHECK(terrain_spline_state(s.world, s.terrain) == nullptr);
}

TEST_CASE("terrain spline: a terrain that is moved is shaped in world metres") {
    Scene s({100.0f, 10.0f, -50.0f});
    // a road in world space along x at y = 14, through the terrain's centre
    Entity road =
        s.spline("road", R"([{"position":[80,14,-50],"mode":"corner"},{"position":[120,14,-50],"mode":"corner"}])");
    REQUIRE(terrain_spline_apply(s.world, s.terrain, road, flatten()).ok());
    float y = 0.0f;
    REQUIRE(terrain_height_at(s.world, s.terrain, 100.0f, -50.0f, y));
    CHECK(y == doctest::Approx(14.0f).epsilon(1e-3));
    REQUIRE(terrain_height_at(s.world, s.terrain, 110.0f, -52.0f, y));
    CHECK(y == doctest::Approx(14.0f).epsilon(1e-3));
    REQUIRE(terrain_height_at(s.world, s.terrain, 100.0f, -30.0f, y));  // 20 m off the road: the original ground
    CHECK(y == doctest::Approx(10.0f + float(s.original[std::size_t(52) * 65 + 32]) / 65535.0f * kScale).epsilon(1e-4));
}

TEST_CASE("terrain spline: a short road on a large terrain touches only its own rectangle") {
    Scene s({0, 0, 0}, 1025);
    const char* pts = R"([{"position":[-20,4,-300],"mode":"corner"},{"position":[20,4,-300],"mode":"corner"}])";
    Entity road = s.spline("road", pts);
    auto rep = terrain_spline_apply(s.world, s.terrain, road, flatten());
    REQUIRE(rep.ok());
    const int w = rep->heights.c1 - rep->heights.c0 + 1, hgt = rep->heights.r1 - rep->heights.r0 + 1;
    CHECK(w < 70);  // the road is 40 m long and reaches 11 m past its ends
    CHECK(hgt < 30);
    std::size_t changed = 0;
    for (std::size_t i = 0; i < s.h->data.size(); ++i)
        if (s.h->data[i] != s.original[i]) {
            ++changed;
            const int c = int(i % 1025), r = int(i / 1025);
            CHECK(c >= rep->heights.c0);
            CHECK(c <= rep->heights.c1);
            CHECK(r >= rep->heights.r0);
            CHECK(r <= rep->heights.r1);
        }
    CHECK(changed > 0);
    // the pristine data is kept for the tiles the band touches, not for the whole terrain
    CHECK(rep->pristineBytes < std::uint64_t(1025) * 1025 * 2 / 4);
    REQUIRE(terrain_spline_remove(s.world, s.terrain, road).ok());
    CHECK(s.h->data == s.original);
}

TEST_CASE("terrain spline: the foliage inside the flat band is found, and put back where it was") {
    Scene s;
    Entity road = s.spline("road", kRoadX);
    auto band = TerrainSplineBand::make(s.world, road, flatten());
    REQUIRE(band.ok());
    std::vector<FoliageInstance> inst(6);
    const Vec3 pos[6] = {{0, 0, 0}, {0, 0, 2.9f}, {5, 0, 3.5f}, {-10, 0, -2.0f}, {30, 0, 0}, {19, 0, -5}};
    for (int i = 0; i < 6; ++i) {
        inst[std::size_t(i)].position = pos[i];
        inst[std::size_t(i)].scale = 1.0f + float(i);
    }
    const std::vector<std::uint32_t> in = terrain_spline_foliage_inside(band.value(), Mat4::identity(), inst);
    REQUIRE(in.size() == 3);
    CHECK(in[0] == 0);
    CHECK(in[1] == 1);
    CHECK(in[2] == 3);
    // a Foliage entity moved 10 m along z: the same instances are 10 m off, so none of them is inside any more except the ones
    // that were 10 m the other way
    Mat4 moved = Mat4::identity();
    moved.m[14] = 10.0f;
    CHECK(terrain_spline_foliage_inside(band.value(), moved, inst).size() == 0);

    TerrainSplineFoliage rec;
    rec.originalCount = 6;
    rec.indices = in;
    std::vector<FoliageInstance> kept;
    for (std::size_t i = 0; i < inst.size(); ++i) {
        if (std::find(in.begin(), in.end(), std::uint32_t(i)) != in.end())
            rec.instances.push_back(inst[i]);
        else
            kept.push_back(inst[i]);
    }
    const std::vector<FoliageInstance> back = terrain_spline_foliage_restore(kept, rec);
    REQUIRE(back.size() == 6);
    for (std::size_t i = 0; i < 6; ++i) CHECK(back[i].scale == inst[i].scale);
    // a file that is not what it was (another count): the instances go after the others
    kept.pop_back();
    const std::vector<FoliageInstance> appended = terrain_spline_foliage_restore(kept, rec);
    REQUIRE(appended.size() == 2 + 3);
    CHECK(appended[1].scale == kept[1].scale);
    CHECK(appended[2].scale == inst[0].scale);
}

TEST_CASE("terrain spline: a sculpt outside the bands stays, inside the curve's rectangle too") {
    Scene s;
    Entity road = s.spline("road", kRoadX);
    const std::size_t far =
        std::size_t(42) * 65 +
        2;  // x = -30, z = 10: inside the rectangle (reach 11 around the curve), 14 m from the curve
    REQUIRE(dist_to_road_x(2, 42) > 11.0);
    REQUIRE(terrain_spline_apply(s.world, s.terrain, road, flatten()).ok());
    s.h->data[far] = std::uint16_t(s.h->data[far] + 500);  // what terrain.sculpt does to a sample
    s.h->mark_dirty({2, 42, 2, 42});
    std::vector<std::uint16_t> sculpted = s.original;
    sculpted[far] = s.h->data[far];

    // a refresh after an edit of the spline (a gizmo drag) keeps it
    s.world.get<Spline>(road)->points =
        Json::parse(R"([{"position":[-20,9,0],"mode":"corner"},{"position":[20,9,0],"mode":"corner"}])");
    s.world.bump_revision(road);
    CHECK(terrain_splines_refresh(s.world) == 1);
    CHECK(s.h->data[far] == sculpted[far]);
    CHECK(std::fabs(s.height_at(32, 32) - 9.0) < 1e-3);

    // removing it too: every other sample is the original
    auto rep = terrain_spline_remove(s.world, s.terrain, road);
    REQUIRE(rep.ok());
    CHECK(rep->heightSamples > 0);  // the samples it put back
    CHECK(s.h->data == sculpted);

    // a sample only the second spline writes, sculpted after the first was applied, comes back as it was sculpted, not as it was loaded
    Entity a = s.spline("a", kRoadX);
    Entity b = s.spline("b", kRoadZ);
    REQUIRE(terrain_spline_apply(s.world, s.terrain, a, flatten()).ok());
    const std::size_t end = std::size_t(52) * 65 + 32;  // x = 0, z = 20: the end of b, away from a
    REQUIRE(dist_to_road_x(32, 52) > 11.0);
    s.h->data[end] = std::uint16_t(s.h->data[end] + 700);
    const std::uint16_t sculptedEnd = s.h->data[end];
    REQUIRE(terrain_spline_apply(s.world, s.terrain, b, flatten()).ok());
    CHECK(s.h->data[end] != sculptedEnd);
    REQUIRE(terrain_spline_remove(s.world, s.terrain, b).ok());
    CHECK(s.h->data[end] == sculptedEnd);
    REQUIRE(terrain_spline_remove(s.world, s.terrain, a).ok());
    CHECK(s.h->data[end] == sculptedEnd);
    CHECK(s.h->data[far] == sculpted[far]);
}

TEST_CASE("terrain spline: the modifiers survive the scene being loaded again (new entity handles, the same ids)") {
    Scene s;
    Entity road = s.spline("road", kRoadX);
    REQUIRE(terrain_spline_apply(s.world, s.terrain, road, flatten()).ok());
    const std::vector<std::uint16_t> shaped = s.h->data;

    // The editor's Play: a copy of the terrain's heights (state included), the world cleared and filled with the same entities again.
    auto kept = s.h->clone();
    s.world.clear();
    s.terrain = s.world.create("ground");
    s.world.add<Transform>(s.terrain);
    Terrain3D& t = s.world.add<Terrain3D>(s.terrain);
    t.size = {64.0f, 64.0f};
    t.heightScale = kScale;
    t.heightmap = "memory.height.png";
    s.world.terrain().adopt(s.terrain, t.heightmap, kept);
    s.h = kept;
    CHECK(terrain_splines_refresh(s.world) ==
          1);  // the spline is not there yet: its modifier is gone and the ground comes back
    CHECK(s.h->data == s.original);
    CHECK(terrain_spline_state(s.world, s.terrain) == nullptr);

    // The same, but the spline is loaded before the first frame (what a scene load does): the road is still there, bit for bit.
    Scene again;
    Entity r2 = again.spline("road", kRoadX);
    REQUIRE(terrain_spline_apply(again.world, again.terrain, r2, flatten()).ok());
    auto kept2 = again.h->clone();
    again.world.clear();
    again.terrain = again.world.create("ground");
    again.world.add<Transform>(again.terrain);
    Terrain3D& t2 = again.world.add<Terrain3D>(again.terrain);
    t2.size = {64.0f, 64.0f};
    t2.heightScale = kScale;
    t2.heightmap = "memory.height.png";
    again.world.terrain().adopt(again.terrain, t2.heightmap, kept2);
    again.h = kept2;
    Entity r3 = again.spline("road", kRoadX);
    CHECK(r3 != r2);
    terrain_splines_refresh(again.world);
    CHECK(again.h->data == shaped);
    const TerrainSplineState* st = terrain_spline_state(again.world, again.terrain);
    REQUIRE(st);
    REQUIRE(st->entries.size() == 1);
    CHECK(st->entries[0].spline == r3);

    // and it is the modifier of the new entity: editing it applies again, removing it restores the ground
    again.world.get<Spline>(r3)->points =
        Json::parse(R"([{"position":[-20,10,0],"mode":"corner"},{"position":[20,10,0],"mode":"corner"}])");
    again.world.bump_revision(r3);
    CHECK(terrain_splines_refresh(again.world) == 1);
    CHECK(std::fabs(again.height_at(32, 32) - 10.0) < 1e-3);
    REQUIRE(terrain_spline_remove(again.world, again.terrain, r3).ok());
    CHECK(again.h->data == again.original);
}

TEST_CASE("terrain spline: the order of two splines of one priority follows their ids, not their handles") {
    Scene s;
    Entity z = s.spline("zroad", kRoadZ);  // created first: the smaller handle
    Entity a = s.spline("aroad", kRoadX);
    REQUIRE(terrain_spline_apply(s.world, s.terrain, z, flatten()).ok());
    REQUIRE(terrain_spline_apply(s.world, s.terrain, a, flatten()).ok());
    const TerrainSplineState* st = terrain_spline_state(s.world, s.terrain);
    REQUIRE(st);
    CHECK(st->entries[0].splineId == "aroad");
    CHECK(st->entries[1].splineId == "zroad");
    CHECK(std::fabs(s.height_at(32, 32) - 7.0) < 1e-3);  // zroad applies last
}

TEST_CASE("terrain spline: a height outside the terrain's range is counted, not silent") {
    Scene s;
    Entity high =
        s.spline("high", R"([{"position":[-20,30,0],"mode":"corner"},{"position":[20,30,0],"mode":"corner"}])");
    auto plan = terrain_spline_plan(s.world, s.terrain, high, flatten());
    REQUIRE(plan.ok());
    CHECK(plan->clamped == plan->heightSamples);
    CHECK(plan->clamped > 0);
    auto rep = terrain_spline_apply(s.world, s.terrain, high, flatten());
    REQUIRE(rep.ok());
    CHECK(rep->clamped == rep->heightSamples);
    CHECK(s.h->data[std::size_t(32) * 65 + 32] == 65535);
    REQUIRE(terrain_spline_remove(s.world, s.terrain, high).ok());
    // inside the range nothing is clamped; carving a bed under the range is, carving one above it is not
    Entity road = s.spline("road", kRoadX);
    CHECK(terrain_spline_plan(s.world, s.terrain, road, flatten())->clamped == 0);
    TerrainSplineParams carve = flatten();
    carve.mode = TerrainSplineMode::Carve;
    carve.depth = 10.0f;  // 4 - 10 m: under the range
    CHECK(terrain_spline_plan(s.world, s.terrain, road, carve)->clamped > 0);
    CHECK(terrain_spline_plan(s.world, s.terrain, high, carve)->clamped == 0);
}

TEST_CASE("terrain spline: a re-apply the budget refuses changes nothing and is tried again") {
    Scene s(Vec3{0, 0, 0}, 257);  // 4 x 4 tiles
    Entity road = s.spline("road", kRoadX);
    REQUIRE(terrain_spline_apply(s.world, s.terrain, road, flatten()).ok());
    const std::vector<std::uint16_t> shaped = s.h->data;
    TerrainSplineState& st = *s.h->splines;
    const std::uint64_t bytes = st.pristineBytes;
    const std::uint64_t revision = st.entries[0].revision;

    st.pristineBytes = kTerrainSplineMaxPristineBytes;  // the budget is used up
    s.world.get<Spline>(road)->points =
        Json::parse(R"([{"position":[-20,4,-100],"mode":"corner"},{"position":[20,4,-100],"mode":"corner"}])");
    s.world.bump_revision(road);
    CHECK(terrain_splines_refresh(s.world) == 0);
    CHECK(s.h->data == shaped);
    CHECK(st.entries[0].revision == revision);  // still stale
    CHECK_FALSE(st.problem.empty());
    CHECK(terrain_splines_refresh(s.world) == 0);

    st.pristineBytes = bytes;
    CHECK(terrain_splines_refresh(s.world) == 1);
    CHECK(st.problem.empty());
    CHECK(s.h->data != shaped);
    CHECK(std::fabs(s.height_at(128, 28) - 4.0) < 1e-3);  // z = -100
    REQUIRE(terrain_spline_remove(s.world, s.terrain, road).ok());
    CHECK(s.h->data == s.original);

    // an apply the budget refuses adds no modifier
    Entity second = s.spline("second", kRoadZ);
    REQUIRE(terrain_spline_apply(s.world, s.terrain, second, flatten()).ok());
    s.h->splines->pristineBytes = kTerrainSplineMaxPristineBytes;
    Entity third =
        s.spline("third", R"([{"position":[-20,4,-100],"mode":"corner"},{"position":[20,4,-100],"mode":"corner"}])");
    const auto before = s.h->data;
    CHECK_FALSE(terrain_spline_apply(s.world, s.terrain, third, flatten()).ok());
    CHECK(s.h->data == before);
    CHECK(s.h->splines->entries.size() == 1);
}

TEST_CASE("terrain spline: a refusal by the budget is not planned again until something it saw changes") {
    Scene s(Vec3{0, 0, 0}, 257);
    Entity road = s.spline("road", kRoadX);
    Entity other = s.spline("other", kRoadZ);
    REQUIRE(terrain_spline_apply(s.world, s.terrain, road, flatten()).ok());
    REQUIRE(terrain_spline_apply(s.world, s.terrain, other, flatten()).ok());
    const std::vector<std::uint16_t> shaped = s.h->data;
    TerrainSplineState& st = *s.h->splines;
    const std::uint64_t bytes = st.pristineBytes;

    st.pristineBytes = kTerrainSplineMaxPristineBytes;  // the budget is used up
    s.world.get<Spline>(road)->points =
        Json::parse(R"([{"position":[-20,4,-100],"mode":"corner"},{"position":[20,4,-100],"mode":"corner"}])");
    s.world.bump_revision(road);
    CHECK(terrain_splines_refresh(s.world) == 0);
    CHECK(st.refusals == 1);
    for (int frame = 0; frame < 5; ++frame) CHECK(terrain_splines_refresh(s.world) == 0);
    CHECK(st.refusals == 1);  // the same spline revision, matrices and bytes: not planned again
    CHECK(s.h->data == shaped);

    // the spline changes again: that is something new, so it is tried (and refused) once more
    s.world.get<Spline>(road)->points =
        Json::parse(R"([{"position":[-20,4,-90],"mode":"corner"},{"position":[20,4,-90],"mode":"corner"}])");
    s.world.bump_revision(road);
    CHECK(terrain_splines_refresh(s.world) == 0);
    CHECK(st.refusals == 2);
    CHECK(terrain_splines_refresh(s.world) == 0);
    CHECK(st.refusals == 2);

    // a spline that moves with its transform is a change too
    s.world.get<Transform>(road)->position.x = 3.0f;
    s.world.bump_revision(road);
    CHECK(terrain_splines_refresh(s.world) == 0);
    CHECK(st.refusals == 3);

    // a modifier removed is a change: it frees kept samples, so the stale one goes through
    st.pristineBytes = bytes;
    REQUIRE(terrain_spline_remove(s.world, s.terrain, other).ok());
    CHECK(terrain_splines_refresh(s.world) == 1);
    CHECK(st.problem.empty());
    CHECK_FALSE(st.refused);
}

TEST_CASE("terrain spline: a splat map that changes size drops the kept originals of the old lattice") {
    Scene s(Vec3{0, 0, 0}, 97, true);  // splat 96 x 96: tile 1 of the old lattice is 32 texels wide
    Entity road = s.spline("road", kRoadX);
    TerrainSplineParams p = flatten();
    p.paintLayer = 1;
    REQUIRE(terrain_spline_apply(s.world, s.terrain, road, p).ok());
    TerrainSplineState& st = *s.h->splines;
    REQUIRE(st.touchedSSide == 96);

    // the map is replaced by one of 128 x 128 texels, all layer 0
    TerrainSplat& m = s.h->splat[0];
    m.size = 128;
    m.rgba.assign(std::size_t(128) * 128 * 4, 0);
    for (std::size_t i = 0; i < m.rgba.size(); i += 4) m.rgba[i] = 255;
    const std::vector<std::uint8_t> fresh = m.rgba;
    s.world.get<Spline>(road)->points =
        Json::parse(R"([{"position":[-30,4,0],"mode":"corner"},{"position":[30,4,0],"mode":"corner"}])");
    s.world.bump_revision(road);
    CHECK(terrain_splines_refresh(s.world) == 1);
    CHECK(st.touchedSSide == 128);
    std::uint64_t bytes = 0;
    for (const auto& [key, patch] : st.pristine) {
        bytes += patch.before.size();
        const int side = patch.plane == TerrainPlane::Heights ? s.h->samples : 128;
        CHECK(patch.w ==
              std::min(kTerrainSplineTile, side - patch.x0));  // the tile shape of the lattice it is a part of
        CHECK(patch.h == std::min(kTerrainSplineTile, side - patch.y0));
        CHECK(patch.before.size() ==
              std::size_t(patch.w) * std::size_t(patch.h) * (patch.plane == TerrainPlane::Heights ? 2u : 4u));
    }
    CHECK(st.pristineBytes == bytes);  // the bytes counted are the bytes kept

    // taking the modifier off puts back the new map's own originals, not texels of the old one
    REQUIRE(terrain_spline_remove(s.world, s.terrain, road).ok());
    CHECK(s.h->splat[0].rgba == fresh);
    CHECK(s.h->data == s.original);
}
