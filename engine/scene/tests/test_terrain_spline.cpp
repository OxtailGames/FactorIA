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

constexpr float kScale = 20.0f;  // metres of a white sample: one raw step is 0.0003 m, so a rounded sample is within 0.00016 m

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
            for (int c = 0; c < samples; ++c) h->data[std::size_t(r) * std::size_t(samples) + std::size_t(c)] = std::uint16_t(15000 + (c * 37 + r * 91) % 3000);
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
        Entity e = world.create(id);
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

TEST_CASE("terrain spline: the edit is live for the renderer and the collider (dirty rectangle, version, terrain revision)") {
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
            if (dist_to_road_x(c, r) >= 3.01) CHECK(s.h->data[std::size_t(r) * 65 + std::size_t(c)] == s.original[std::size_t(r) * 65 + std::size_t(c)]);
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

TEST_CASE("terrain spline: the splat layer is painted along the band with the falloff, and comes back with the terrain") {
    Scene s({0, 0, 0}, 65, true);
    const std::vector<std::uint8_t> splatBefore = s.h->splat[0].rgba;
    Entity road = s.spline("road", kRoadX);
    TerrainSplineParams p = flatten();
    p.paintLayer = 1;
    auto rep = terrain_spline_apply(s.world, s.terrain, road, p);
    REQUIRE(rep.ok());
    CHECK(rep->splatTexels > 0);
    const TerrainSplat& m = s.h->splat[0];
    auto texel = [&](int c, int r, int ch) { return int(m.rgba[(std::size_t(r) * 64 + std::size_t(c)) * 4 + std::size_t(ch)]); };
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
    s.world.get<Spline>(zero)->points = Json::parse(R"([{"position":[0,0,0],"width":0},{"position":[10,0,0],"width":0}])");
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

TEST_CASE("terrain spline: terrain_splines_refresh applies again when the spline changes, and restores when it is gone") {
    Scene s;
    Entity road = s.spline("road", kRoadX);
    REQUIRE(terrain_spline_apply(s.world, s.terrain, road, flatten()).ok());
    CHECK(terrain_splines_refresh(s.world) == 0);  // nothing changed: nothing is written
    const std::vector<std::uint16_t> first = s.h->data;

    // the road moves 10 m up: the points change and the entity's revision with them
    s.world.get<Spline>(road)->points = Json::parse(R"([{"position":[-20,10,0],"mode":"corner"},{"position":[20,10,0],"mode":"corner"}])");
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
    Entity road = s.spline("road", R"([{"position":[80,14,-50],"mode":"corner"},{"position":[120,14,-50],"mode":"corner"}])");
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
