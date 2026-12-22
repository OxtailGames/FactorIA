// How much of the seams is in sight (model_uv_visibility.cpp): a box in the open, a crevice, a corner, open and doubled
// surfaces, hidden parts, the same numbers for the same and for a scaled model, and the fixed set of models.
#include <doctest.h>

#include <algorithm>
#include <cstdint>
#include <string>
#include <vector>

#include "../src/model_uv_visibility.h"
#include "model_uv_set.h"

using namespace fa;

namespace {

// Two triangles over the corners a b c d (counter-clockwise seen from the side they face), with their uvs.
void add_quad(ModelMesh& m, Vec3 a, Vec3 b, Vec3 c, Vec3 d, Vec2 ua = {}, Vec2 ub = {}, Vec2 uc = {}, Vec2 ud = {}) {
    const auto base = std::uint32_t(m.positions.size());
    const Vec3 n = normalize(cross(b - a, c - a));
    for (const Vec3& p : {a, b, c, d}) {
        m.positions.push_back(p);
        m.normals.push_back(n);
    }
    for (const Vec2& uv : {ua, ub, uc, ud}) m.uvs.push_back(uv);
    for (const std::uint32_t i : {0u, 1u, 2u, 0u, 2u, 3u}) m.indices.push_back(base + i);
    m.triParts.push_back(0);
    m.triParts.push_back(0);
}

// A floor of side 2h in two halves whose uvs do not meet: one seam along z through its middle.
ModelMesh split_floor(float h) {
    ModelMesh m;
    add_quad(m, {-h, 0, -h}, {-h, 0, h}, {0, 0, h}, {0, 0, -h}, {1, 1}, {1, 2}, {1.5f, 2}, {1.5f, 1});
    add_quad(m, {0, 0, -h}, {0, 0, h}, {h, 0, h}, {h, 0, -h}, {3, 1}, {3, 2}, {3.5f, 2}, {3.5f, 1});
    return m;
}

// The split floor at the bottom of a well `width` wide and `depth` deep. The walls have one uv everywhere, so the seams are the
// floor's middle and the two edges it shares with the side walls, all at the bottom.
ModelMesh well(float width, float depth) {
    const float h = width / 2;
    ModelMesh m = split_floor(h);
    add_quad(m, {-h, 0, -h}, {-h, depth, -h}, {-h, depth, h}, {-h, 0, h});  // faces +x
    add_quad(m, {h, 0, h}, {h, depth, h}, {h, depth, -h}, {h, 0, -h});      // faces -x
    add_quad(m, {h, 0, -h}, {h, depth, -h}, {-h, depth, -h}, {-h, 0, -h});  // faces +z
    add_quad(m, {-h, 0, h}, {-h, depth, h}, {h, depth, h}, {h, 0, h});      // faces -z
    return m;
}

ModelMesh scaled(ModelMesh m, float by, Vec3 move = {}) {
    for (Vec3& p : m.positions) p = p * by + move;
    return m;
}

ModelUvSeamInSight sight_of(const ModelMesh& m) {
    const ModelUvReport r = model_uv_measure(m, {});
    REQUIRE(r.seamInSight.has_value());
    return *r.seamInSight;
}

ModelUvResult unwrap(const ModelMesh& mesh, bool measured = true) {
    ModelUvOptions options;
    options.seamInSight = measured;
    auto r = model_uv_apply(mesh, {"a"}, ModelUvSettings{}, options);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    return std::move(*r);
}

// The visibility of every welded edge of a mesh.
std::vector<float> all_edges(const ModelMesh& mesh, std::size_t rayBudget = uv::kSightRayBudget,
                             int* directions = nullptr) {
    const uv::Work w = uv::make_work(mesh, {});
    std::vector<uv::SightEdge> edges;
    for (std::size_t t = 0; t < w.triangle_count(); ++t)
        for (int k = 0; k < 3; ++k) {
            const std::uint32_t a = w.corner_weld(t, k), b = w.corner_weld(t, (k + 1) % 3);
            edges.push_back({std::min(a, b), std::max(a, b)});
        }
    auto less = [](const uv::SightEdge& x, const uv::SightEdge& y) { return x.a != y.a ? x.a < y.a : x.b < y.b; };
    std::sort(edges.begin(), edges.end(), less);
    edges.erase(std::unique(edges.begin(), edges.end(),
                            [](const uv::SightEdge& x, const uv::SightEdge& y) { return x.a == y.a && x.b == y.b; }),
                edges.end());
    const uv::EdgeSight s = uv::edge_visibility(w, edges, rayBudget);
    REQUIRE(s.visibility.size() == edges.size());
    if (directions) *directions = s.directions;
    return s.visibility;
}

}  // namespace

TEST_CASE("seam in sight: a box in the open shows every seam it has") {
    const ModelUvResult r = unwrap(model_box({}));
    REQUIRE(r.report.seamEdges == 12);
    REQUIRE(r.report.seamInSight.has_value());
    CHECK(r.report.seamInSight->share == doctest::Approx(1.0).epsilon(0.001));
    CHECK(r.report.seamInSight->length == doctest::Approx(r.report.seamLength).epsilon(0.001));
    CHECK(r.report.seamInSight->directions == 128);
}

TEST_CASE("seam in sight: seams at the bottom of a deep well are hardly seen, the same floor in the open is") {
    const ModelUvSeamInSight open = sight_of(split_floor(0.05f));
    CHECK(open.share == doctest::Approx(1.0).epsilon(0.001));
    CHECK(open.length == doctest::Approx(0.1).epsilon(0.001));
    const ModelUvReport deep = model_uv_measure(well(0.1f, 1.0f), {});
    REQUIRE(deep.seamEdges == 3);  // the middle one and the two where the floor meets the side walls
    REQUIRE(deep.seamInSight.has_value());
    CHECK(deep.seamInSight->share < 0.05);
}

TEST_CASE("seam in sight: a seam in a square corner is seen about half") {
    ModelMesh m;
    // a floor to +x of the z axis and a wall going up from it, with different uvs along the corner
    add_quad(m, {0, 0, -2}, {0, 0, 2}, {2, 0, 2}, {2, 0, -2}, {1, 1}, {1, 2}, {2, 2}, {2, 1});
    add_quad(m, {0, 0, -2}, {0, 2, -2}, {0, 2, 2}, {0, 0, 2}, {3, 1}, {3, 2}, {4, 2}, {4, 1});
    const ModelUvReport r = model_uv_measure(m, {});
    REQUIRE(r.seamEdges == 1);
    REQUIRE(r.seamInSight.has_value());
    CHECK(r.seamInSight->share > 0.4);
    CHECK(r.seamInSight->share < 0.7);
}

TEST_CASE("edge visibility: open and doubled surfaces are seen, what is inside a solid is not") {
    ModelMesh sheet = split_floor(0.5f);
    for (const float v : all_edges(sheet)) CHECK(v == doctest::Approx(1.0).epsilon(0.001));

    // the same sheet twice, the second facing down: every edge has both sides, each in the open
    ModelMesh doubled = sheet;
    add_quad(doubled, {-0.5f, 0, -0.5f}, {0, 0, -0.5f}, {0, 0, 0.5f}, {-0.5f, 0, 0.5f});
    add_quad(doubled, {0, 0, -0.5f}, {0.5f, 0, -0.5f}, {0.5f, 0, 0.5f}, {0, 0, 0.5f});
    for (const float v : all_edges(doubled)) CHECK(v == doctest::Approx(1.0).epsilon(0.001));

    // a small box inside a big one: the small one's 18 edges (diagonals included) are never seen
    ModelMesh boxes = model_box({});
    boxes.append(scaled(model_box({}), 0.25f));
    const std::vector<float> seen = all_edges(boxes);
    CHECK(seen.size() == 36);
    CHECK(std::count(seen.begin(), seen.end(), 0.0f) == 18);
    CHECK(std::count_if(seen.begin(), seen.end(), [](float v) { return v > 0.999f; }) == 18);
}

TEST_CASE("edge visibility: over the ray budget fewer directions are used, the same way every time") {
    int directions = 0;
    const std::vector<float> few = all_edges(model_box({}), 100, &directions);
    CHECK(directions == uv::kSightMinDirections);
    for (const float v : few) CHECK(v == doctest::Approx(1.0).epsilon(0.001));
    CHECK(few == all_edges(model_box({}), 100));
    // 18 edges, 36 sides of 4 points each: 64 rays a point fit in 10000, 128 do not fit in 5000
    all_edges(model_box({}), 10000, &directions);
    CHECK(directions == 128);
    all_edges(model_box({}), 5000, &directions);
    CHECK(directions == 64);
}

TEST_CASE("seam in sight: the same numbers twice, and the same share for a model scaled and moved") {
    const ModelUvResult r = unwrap(model_sphere({}));
    REQUIRE(r.report.seamInSight.has_value());
    const ModelUvSeamInSight first = *r.report.seamInSight;
    const ModelUvSeamInSight again = sight_of(r.mesh);
    CHECK(again.length == first.length);
    CHECK(again.share == first.share);
    CHECK(again.directions == first.directions);

    for (const ModelMesh& mesh : {r.mesh, well(0.1f, 0.2f)}) {
        const ModelUvSeamInSight base = sight_of(mesh);
        CHECK(base.share > 0);
        for (const float by : {0.01f, 100.0f}) {
            const ModelUvSeamInSight other = sight_of(scaled(mesh, by, {3 * by, -2 * by, by}));
            CHECK(other.share == doctest::Approx(base.share).epsilon(0.002));
            CHECK(other.length == doctest::Approx(base.length * double(by)).epsilon(0.002));
            CHECK(other.directions == base.directions);
        }
    }
}

TEST_CASE("seam in sight: left out when not asked for, and filled in later with the same numbers") {
    const ModelUvResult with = unwrap(model_cylinder({}));
    ModelUvResult without = unwrap(model_cylinder({}), false);
    CHECK_FALSE(without.report.seamInSight.has_value());
    CHECK(without.report.seamEdges == with.report.seamEdges);
    model_uv_measure_sight(without.mesh, without.report);
    REQUIRE(without.report.seamInSight.has_value());
    CHECK(without.report.seamInSight->length == with.report.seamInSight->length);
    CHECK(without.report.seamInSight->share == with.report.seamInSight->share);

    ModelMesh bare = model_box({});
    bare.uvs.clear();
    ModelUvReport none;
    model_uv_measure_sight(bare, none);
    CHECK_FALSE(none.seamInSight.has_value());
}

TEST_CASE("the fixed set of models: seam in sight, stretch and utilization of each method") {
    REQUIRE(uv_set::models().size() >= 8);
    for (const std::string& model : uv_set::models()) {
        const uv_set::Source source = uv_set::load(model);
        for (const ModelUvMethod method : uv_set::methods()) {
            auto r = uv_set::run(source, method);
            REQUIRE_MESSAGE(r.ok(), (model + " " + model_uv_method_name(method) +
                                     (r.ok() ? std::string() : ": " + r.error().to_string())));
            const ModelUvReport& report = r->report;
            MESSAGE(uv_set::row(model, method, report));
            REQUIRE(report.seamInSight.has_value());
            CHECK(report.seamInSight->share >= 0);
            CHECK(report.seamInSight->share <= 1.000001);
            CHECK(report.seamInSight->length <= report.seamLength * 1.000001);
            CHECK(report.utilization > 0);
        }
    }
}
