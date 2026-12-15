// The building generator (model_building.h in model_modifiers.h): openings, parts, roofs, closed shells, determinism and its errors.
// The document side (knobs, the `building` operation, model.variants) is tested in test_model_knobs.cpp and
// tools/common/tests/model_doc_test.cpp.
#include <doctest.h>

#include <cmath>
#include <cstring>

#include "fa/scene/model_modifiers.h"

using namespace fa;

namespace {

ModelBuildingParams rect_params(float w = 8, float d = 6) {
    ModelBuildingParams p;
    p.footprint = {{0, 0}, {w, 0}, {w, d}, {0, d}};
    p.blindChance = 0;
    return p;
}

std::size_t triangles_of(const ModelMesh& m, BuildingSlot slot) {
    std::size_t n = 0;
    for (std::uint32_t part : m.triParts) n += part == std::uint32_t(slot);
    return n;
}

// No NaN, normals of unit length, matching sizes, triParts in range, and not one triangle without area.
void check_clean(const ModelMesh& m) {
    REQUIRE(m.positions.size() == m.normals.size());
    REQUIRE(m.positions.size() == m.uvs.size());
    REQUIRE(m.triParts.size() == m.triangle_count());
    for (const Vec3& p : m.positions) CHECK((std::isfinite(p.x) && std::isfinite(p.y) && std::isfinite(p.z)));
    for (const Vec2& uv : m.uvs) CHECK((std::isfinite(uv.x) && std::isfinite(uv.y)));
    for (std::uint32_t part : m.triParts) CHECK(part < kBuildingSlots);
    for (std::size_t t = 0; t < m.triangle_count(); ++t) {
        const Vec3 a = m.positions[m.indices[t * 3]], b = m.positions[m.indices[t * 3 + 1]],
                   c = m.positions[m.indices[t * 3 + 2]];
        const Vec3 cr = cross(b - a, c - a);
        CHECK(length(cr) > 1e-5f);
        // the triangle faces the way its corners' normals say
        CHECK(dot(cr, m.normals[m.indices[t * 3]]) > 0);
    }
}

ModelBuildingResult build(const ModelBuildingParams& p) {
    auto r = model_building(p);
    if (!r.ok()) FAIL(r.error().message);
    return std::move(*r);
}

bool same_bits(const ModelMesh& a, const ModelMesh& b) {
    return a.positions.size() == b.positions.size() &&
           std::memcmp(a.positions.data(), b.positions.data(), a.positions.size() * sizeof(Vec3)) == 0 &&
           a.indices == b.indices && a.triParts == b.triParts &&
           std::memcmp(a.uvs.data(), b.uvs.data(), a.uvs.size() * sizeof(Vec2)) == 0;
}

}  // namespace

TEST_CASE("building: a flat rectangle is one clean closed shell with a window and door count that follows the walls") {
    ModelBuildingParams p = rect_params();
    p.roof = BuildingRoof::Flat;
    const ModelBuildingResult r = build(p);
    check_clean(r.mesh);
    const ModelMeshStats s = model_mesh_stats(r.mesh);
    // the body is a closed shell; the panes, the door leaf and the sills are closed solids of their own
    CHECK(s.boundaryEdges == 0);
    CHECK(s.nonManifoldEdges == 0);
    CHECK(s.degenerateTriangles == 0);
    CHECK(s.closed());
    // walls of 8, 6, 8 and 6 m leave 6.8, 4.8, 6.8 and 4.8 m between their corners: 3, 2, 3 and 2 windows per floor, and the one
    // of the ground floor that touches the door is left out
    CHECK(r.doors == 1);
    CHECK(r.windows == 2 * 10 - 1);
    CHECK(r.blindWindows == 0);
    CHECK(r.wallHeight == doctest::Approx(6.0f));
    CHECK(r.roof == BuildingRoof::Flat);
    CHECK(triangles_of(r.mesh, BuildingSlot::Door) == 12);
    CHECK(triangles_of(r.mesh, BuildingSlot::Window) == 12 * std::size_t(r.windows));
    CHECK(triangles_of(r.mesh, BuildingSlot::Trim) > 0);
    CHECK(triangles_of(r.mesh, BuildingSlot::Roof) > 0);
    // a parapet of 0.3 m
    Vec3 bmin, bmax;
    r.mesh.bounds(bmin, bmax);
    CHECK(bmax.y == doctest::Approx(6.3f));
    CHECK(bmin.y == doctest::Approx(0.0f).epsilon(0.001));
    CHECK(bmin.x == doctest::Approx(-0.1f).epsilon(0.001));  // the sills stand 0.1 m out
    // the volume is positive (faces out) and under the footprint's prism
    CHECK(s.volume > 0);
    CHECK(s.volume < 8 * 6 * 6.3);
}

TEST_CASE("building: no door, no windows, and a blind window rate that follows the seed") {
    ModelBuildingParams p = rect_params();
    p.roof = BuildingRoof::Flat;
    p.door = -1;
    ModelBuildingResult r = build(p);
    CHECK(r.doors == 0);
    CHECK(r.windows == 20);
    CHECK(triangles_of(r.mesh, BuildingSlot::Door) == 0);
    CHECK(model_mesh_stats(r.mesh).closed());

    p.windowWidth = 0;
    r = build(p);
    CHECK(r.windows == 0);
    CHECK(triangles_of(r.mesh, BuildingSlot::Window) == 0);
    CHECK(model_mesh_stats(r.mesh).closed());

    p.windowWidth = 1.2f;
    p.blindChance = 1;
    r = build(p);
    CHECK(r.windows == 0);
    CHECK(r.blindWindows == 20);
    CHECK(triangles_of(r.mesh, BuildingSlot::Trim) >= 20 * 12);  // a sill each

    p.blindChance = 0.5f;
    p.seed = 1;
    const ModelBuildingResult a = build(p);
    p.seed = 2;
    const ModelBuildingResult b = build(p);
    CHECK(a.windows + a.blindWindows == 20);
    CHECK(a.blindWindows > 0);
    CHECK(a.windows > 0);
    CHECK_FALSE(same_bits(a.mesh, b.mesh));
}

TEST_CASE("building: a wall too short for a window has none") {
    ModelBuildingParams p;
    p.footprint = {{0, 0}, {1.2f, 0}, {1.2f, 6}, {0, 6}};  // the short walls leave 0.6 m
    p.blindChance = 0;
    p.roof = BuildingRoof::Flat;
    p.door = -1;
    p.floors = 1;
    const ModelBuildingResult r = build(p);
    CHECK(r.windows == 4);  // the two 6 m walls hold two each (5.4 m between the corner margins), the 1.2 m ones none
    CHECK(model_mesh_stats(r.mesh).closed());
}

TEST_CASE("building: an L-shaped footprint is a closed shell, a gabled roof on it falls back to flat with a warning") {
    ModelBuildingParams p;
    p.footprint = {{0, 0}, {8, 0}, {8, 4}, {4, 4}, {4, 8}, {0, 8}};
    p.blindChance = 0;
    p.roof = BuildingRoof::Gabled;
    const ModelBuildingResult r = build(p);
    check_clean(r.mesh);
    const ModelMeshStats s = model_mesh_stats(r.mesh);
    CHECK(s.closed());
    CHECK(s.degenerateTriangles == 0);
    CHECK(r.roof == BuildingRoof::Flat);
    REQUIRE(r.warnings.size() == 1);
    CHECK(r.warnings[0].find("flat") != std::string::npos);
    CHECK(r.windows > 0);
    CHECK(r.doors == 1);
    // the footprint area is 48 m2: the shell's volume is walls and slabs, between 0.5 and 48 * 6.3
    CHECK(s.volume > 20);
    CHECK(s.volume < 48 * 6.3);

    ModelBuildingParams flat = p;
    flat.roof = BuildingRoof::Flat;
    CHECK(build(flat).warnings.empty());
}

TEST_CASE("building: a gabled roof's ridge stands (short side / 2 + overhang) * tan(pitch) above the walls") {
    ModelBuildingParams p = rect_params();
    p.roof = BuildingRoof::Gabled;
    p.roofPitch = 30;
    p.roofOverhang = 0.4f;
    ModelBuildingResult r = build(p);
    check_clean(r.mesh);
    CHECK(model_mesh_stats(r.mesh).closed());
    Vec3 bmin, bmax;
    r.mesh.bounds(bmin, bmax);
    CHECK(bmax.y == doctest::Approx(6.0f + (3.0f + 0.4f) * std::tan(30.0f * 3.14159265f / 180)).epsilon(0.001));
    // the roof reaches 0.4 m past the walls on every side
    CHECK(bmin.x == doctest::Approx(-0.4f).epsilon(0.001));
    CHECK(bmax.x == doctest::Approx(8.4f).epsilon(0.001));
    CHECK(bmin.z == doctest::Approx(-0.4f).epsilon(0.001));
    // the ridge runs along the longer side: two points at the top, at x = -0.4 and 8.4, z = 3
    int ridge = 0;
    for (const Vec3& v : r.mesh.positions)
        if (std::fabs(v.y - bmax.y) < 1e-3f) {
            CHECK(v.z == doctest::Approx(3.0f).epsilon(0.001));
            ++ridge;
        }
    CHECK(ridge > 0);
    // a steeper pitch is a higher ridge
    p.roofPitch = 45;
    r = build(p);
    r.mesh.bounds(bmin, bmax);
    CHECK(bmax.y == doctest::Approx(6.0f + 3.4f).epsilon(0.001));

    // flush on the walls the shell is closed too (the foot of the roof is the top of the walls)
    p.roofOverhang = 0;
    r = build(p);
    CHECK(model_mesh_stats(r.mesh).closed());
    r.mesh.bounds(bmin, bmax);
    CHECK(bmax.y == doctest::Approx(6.0f + 3.0f).epsilon(0.001));
    CHECK(bmin.x == doctest::Approx(-0.1f).epsilon(0.001));  // the sills stand 0.1 m out
}

TEST_CASE("building: a shed roof rises across the short side") {
    ModelBuildingParams p = rect_params();
    p.roof = BuildingRoof::Shed;
    p.roofPitch = 20;
    p.roofOverhang = 0.5f;
    const ModelBuildingResult r = build(p);
    check_clean(r.mesh);
    CHECK(r.roof == BuildingRoof::Shed);
    CHECK(model_mesh_stats(r.mesh).closed());
    Vec3 bmin, bmax;
    r.mesh.bounds(bmin, bmax);
    CHECK(bmax.y == doctest::Approx(6.0f + 2 * (3.0f + 0.5f) * std::tan(20.0f * 3.14159265f / 180)).epsilon(0.001));
}

TEST_CASE("building: a rotated rectangle gets its roof along its own long side") {
    ModelBuildingParams p;
    // 10 x 4 turned by 30 degrees
    const float c = 0.8660254f, s = 0.5f;
    auto turn = [&](float x, float z) { return Vec2{x * c - z * s, x * s + z * c}; };
    p.footprint = {turn(0, 0), turn(10, 0), turn(10, 4), turn(0, 4)};
    p.blindChance = 0;
    p.roof = BuildingRoof::Gabled;
    p.roofOverhang = 0.3f;
    p.roofPitch = 35;
    const ModelBuildingResult r = build(p);
    check_clean(r.mesh);
    CHECK(model_mesh_stats(r.mesh).closed());
    Vec3 bmin, bmax;
    r.mesh.bounds(bmin, bmax);
    CHECK(bmax.y == doctest::Approx(6.0f + (2.0f + 0.3f) * std::tan(35.0f * 3.14159265f / 180)).epsilon(0.002));
}

TEST_CASE("building: the knobs of the shape change the output") {
    ModelBuildingParams p = rect_params();
    p.roof = BuildingRoof::Flat;
    p.floors = 2;
    Vec3 bmin, bmax;
    build(p).mesh.bounds(bmin, bmax);
    const float h2 = bmax.y;
    p.floors = 3;
    const ModelBuildingResult r3 = build(p);
    r3.mesh.bounds(bmin, bmax);
    CHECK(bmax.y == doctest::Approx(h2 + 3.0f));
    CHECK(r3.windows > 20);
    CHECK(model_mesh_stats(r3.mesh).closed());

    p.floorHeight = 3.5f;
    build(p).mesh.bounds(bmin, bmax);
    CHECK(bmax.y == doctest::Approx(3 * 3.5f + 0.3f));

    p.wallThickness = 0.5f;
    const ModelBuildingResult thick = build(p);
    CHECK(model_mesh_stats(thick.mesh).closed());
    p.windowSpacing = 4.0f;
    CHECK(build(p).windows < thick.windows);
}

TEST_CASE(
    "building: a clockwise footprint gives the same building, and `door` counts the edges as the points were written") {
    ModelBuildingParams ccw = rect_params();
    ccw.roof = BuildingRoof::Flat;
    ccw.door = 1;  // the wall from (8, 0) to (8, 6)
    ModelBuildingParams cw = ccw;
    cw.footprint = {{0, 0}, {0, 6}, {8, 6}, {8, 0}};  // clockwise; edge 2 runs from (8, 6) to (8, 0)
    cw.door = 2;
    const ModelBuildingResult a = build(ccw), b = build(cw);
    CHECK(model_mesh_stats(a.mesh).closed());
    CHECK(model_mesh_stats(b.mesh).closed());
    CHECK(a.windows == b.windows);
    CHECK(a.mesh.triangle_count() == b.mesh.triangle_count());
    // the door leaf is on the x = 8 wall in both
    for (const ModelBuildingResult* r : {&a, &b}) {
        Vec3 lo{1e9f, 1e9f, 1e9f}, hi{-1e9f, -1e9f, -1e9f};
        for (std::size_t t = 0; t < r->mesh.triangle_count(); ++t) {
            if (r->mesh.triParts[t] != std::uint32_t(BuildingSlot::Door)) continue;
            for (int k = 0; k < 3; ++k) {
                const Vec3 v = r->mesh.positions[r->mesh.indices[t * 3 + std::size_t(k)]];
                lo = {std::min(lo.x, v.x), std::min(lo.y, v.y), std::min(lo.z, v.z)};
                hi = {std::max(hi.x, v.x), std::max(hi.y, v.y), std::max(hi.z, v.z)};
            }
        }
        CHECK(lo.x > 7.5f);
        CHECK(hi.x < 8.0f);
        CHECK(0.5f * (lo.z + hi.z) == doctest::Approx(3.0f).epsilon(0.001));
        CHECK(hi.y - lo.y == doctest::Approx(2.1f).epsilon(0.02));
    }
}

TEST_CASE("building: floor slabs add closed solids inside, and uvs are in metres") {
    ModelBuildingParams p = rect_params();
    p.roof = BuildingRoof::Flat;
    const std::size_t without = build(p).mesh.triangle_count();
    p.floorSlabs = true;
    const ModelBuildingResult r = build(p);
    CHECK(r.mesh.triangle_count() > without);
    CHECK(model_mesh_stats(r.mesh).closed());
    // the first wall (along +X at z = 0) has uvs that grow 1 per metre along it
    for (std::size_t t = 0; t < r.mesh.triangle_count(); ++t) {
        const Vec3 n = r.mesh.normals[r.mesh.indices[t * 3]];
        if (n.z > -0.99f || r.mesh.triParts[t] != std::uint32_t(BuildingSlot::Wall)) continue;
        const std::uint32_t a = r.mesh.indices[t * 3], b = r.mesh.indices[t * 3 + 1];
        const Vec3 pa = r.mesh.positions[a], pb = r.mesh.positions[b];
        if (std::fabs(pa.y - pb.y) < 1e-4f && std::fabs(pa.x - pb.x) > 0.5f) {
            CHECK(std::fabs(r.mesh.uvs[a].x - r.mesh.uvs[b].x) ==
                  doctest::Approx(std::fabs(pa.x - pb.x)).epsilon(0.001));
            break;
        }
    }
}

TEST_CASE("building: the same parameters give the same bytes") {
    ModelBuildingParams p;
    p.footprint = {{0, 0}, {10, 0}, {10, 5}, {6, 5}, {6, 9}, {0, 9}};
    p.floors = 3;
    p.blindChance = 0.3f;
    p.seed = 7;
    p.roof = BuildingRoof::Flat;
    CHECK(same_bits(build(p).mesh, build(p).mesh));
}

TEST_CASE("building: the footprint and the sizes are checked, each with the fix") {
    ModelBuildingParams p = rect_params();
    p.footprint = {{0, 0}, {4, 4}, {4, 0}, {0, 4}};  // a bow tie
    Error e = model_building_footprint_problem(p.footprint);
    CHECK(e.message.find("crosses or touches") != std::string::npos);
    CHECK_FALSE(e.hint.empty());
    CHECK_FALSE(model_building(p).ok());

    CHECK(model_building_footprint_problem({{0, 0}, {1, 0}}).message.find("3 to 64") != std::string::npos);
    CHECK_FALSE(model_building_footprint_problem({{0, 0}, {1, 0}, {2, 0}}).message.empty());
    CHECK(model_building_footprint_problem({{0, 0}, {1, 0}, {1, 0}, {0, 1}}).message.find("same place") !=
          std::string::npos);
    CHECK(model_building_footprint_problem({{0, 0}, {4, 0}, {4, 4}, {0, 4}}).message.empty());
    CHECK(model_building_footprint_problem({{0, 0}, {4, 0}, {2, 0}, {2, 4}}).message.find("overlap") !=
          std::string::npos);

    p = rect_params(1.0f, 6);
    p.wallThickness = 0.6f;
    auto thick = model_building(p);
    REQUIRE_FALSE(thick.ok());
    CHECK(thick.error().message.find("wallThickness") != std::string::npos);

    p = rect_params(8, 6);
    p.door = 9;
    auto badDoor = model_building(p);
    REQUIRE_FALSE(badDoor.ok());
    CHECK(badDoor.error().message.find("not an edge") != std::string::npos);

    p = rect_params(2, 6);
    p.door = 0;
    p.doorWidth = 1.5f;
    auto shortWall = model_building(p);
    REQUIRE_FALSE(shortWall.ok());
    CHECK(shortWall.error().message.find("door") != std::string::npos);

    p = rect_params(8, 6);
    p.windowSpacing = 0.2f;
    p.windowWidth = 0.1f;
    p.floors = 64;
    auto many = model_building(p);
    REQUIRE_FALSE(many.ok());
    CHECK(many.error().message.find("windows") != std::string::npos);
}

TEST_CASE("building: a footprint at the limit of points builds") {
    ModelBuildingParams p;
    // a 32-gon: 32 walls of about 1.2 m
    for (int k = 0; k < 32; ++k) {
        const float a = 6.2831853f * float(k) / 32;
        p.footprint.push_back({6.0f * std::cos(a), 6.0f * std::sin(a)});
    }
    p.windowWidth = 0;
    p.door = -1;
    p.floors = 1;
    const ModelBuildingResult r = build(p);
    check_clean(r.mesh);
    CHECK(model_mesh_stats(r.mesh).closed());
}
