// The junction kernel (spline_junction.h) and the SplineJunction component.
#include <doctest.h>

#include <cmath>
#include <cstring>
#include <map>

#include "fa/core/features.h"
#include "fa/core/reflect.h"
#include "fa/scene/model_spline.h"
#include "fa/scene/serialize.h"
#include "fa/scene/spline_junction.h"

using namespace fa;

namespace {

SplinePoint pt(float x, float y, float z, float width = 6.0f) {
    SplinePoint p;
    p.position = {x, y, z};
    p.mode = SplineMode::Corner;
    p.width = width;
    return p;
}
SplineCurve line(Vec3 a, Vec3 b, float width = 6.0f) {
    return build_spline_curve({pt(a.x, a.y, a.z, width), pt(b.x, b.y, b.z, width)}, false, SplineSpace::Space3D,
                              Vec3{0, 1, 0});
}

Vec3 vpos(const MeshData& m, std::size_t i) {
    return {m.positions[i * 3], m.positions[i * 3 + 1], m.positions[i * 3 + 2]};
}

bool has_vertex(const MeshData& m, Vec3 p, float tol = 1e-4f) {
    for (std::size_t i = 0; i < m.vertex_count(); ++i)
        if (length(vpos(m, i) - p) <= tol) return true;
    return false;
}

// The road as the system makes it: the preset "road" scaled by the width, up to the trimmed end.
MeshData road_mesh(const SplineCurve& c, bool atEnd, double trim) {
    SplineExtrudeOptions o;
    o.profile = {{-2.0f, 0.0f}, {2.0f, 0.0f}};
    o.useWidth = true;
    o.referenceWidth = 4.0f;
    o.rangeStart = atEnd ? 0.0 : trim;
    o.rangeEnd = atEnd ? c.length - trim : -1.0;
    auto m = spline_extrude(c, o);
    REQUIRE(m.ok());
    return m.value();
}

struct Net {
    std::vector<SplineCurve> curves;
    std::vector<bool> atEnd;
    std::vector<SplineJunctionArm> arms() const {
        std::vector<SplineJunctionArm> a;
        for (std::size_t i = 0; i < curves.size(); ++i) {
            SplineJunctionArm arm;
            arm.curve = &curves[i];
            arm.atEnd = atEnd[i];
            arm.halfWidth = 3.0f;
            a.push_back(arm);
        }
        return a;
    }
    // A road of 30 m that ends (or starts) at the origin and leaves in `dir`.
    void add(Vec3 dir) {
        const bool end = true;  // the curve runs towards the junction, so its END is the junction
        curves.push_back(line(dir * 30.0f, {0, 0, 0}));
        atEnd.push_back(end);
    }
};

// Boundary edges (used by exactly one triangle) of the mesh, as pairs of vertex positions.
std::vector<std::pair<Vec3, Vec3>> boundary(const MeshData& m) {
    std::map<std::pair<std::uint32_t, std::uint32_t>, int> count;
    for (std::size_t t = 0; t + 2 < m.indices.size(); t += 3)
        for (int k = 0; k < 3; ++k) {
            std::uint32_t a = m.indices[t + k], b = m.indices[t + (k + 1) % 3];
            ++count[{std::min(a, b), std::max(a, b)}];
        }
    std::vector<std::pair<Vec3, Vec3>> out;
    for (const auto& [e, n] : count)
        if (n == 1) out.push_back({vpos(m, e.first), vpos(m, e.second)});
    return out;
}

bool has_edge(const std::vector<std::pair<Vec3, Vec3>>& edges, Vec3 a, Vec3 b, float tol = 1e-4f) {
    for (const auto& e : edges)
        if ((length(e.first - a) <= tol && length(e.second - b) <= tol) ||
            (length(e.first - b) <= tol && length(e.second - a) <= tol))
            return true;
    return false;
}

void check_junction(Net& net, double expectedTrim) {
    const auto arms = net.arms();
    SplineJunctionOptions o;
    o.cornerRadius = 2.0f;
    auto r = spline_junction(arms, o);
    REQUIRE(r.ok());
    const SplineJunctionResult& j = r.value();
    REQUIRE(j.arms.size() == arms.size());
    const auto edges = boundary(j.mesh);
    // facing up, finite
    for (float f : j.mesh.positions) REQUIRE(std::isfinite(f));
    double area = 0;
    for (std::size_t t = 0; t + 2 < j.mesh.indices.size(); t += 3) {
        const Vec3 a = vpos(j.mesh, j.mesh.indices[t]), b = vpos(j.mesh, j.mesh.indices[t + 1]),
                   c = vpos(j.mesh, j.mesh.indices[t + 2]);
        const Vec3 g = cross(b - a, c - a);
        CHECK(g.y >= -1e-6f);
        area += 0.5 * double(g.y);
    }
    CHECK(area > 10.0);
    for (std::size_t i = 0; i < arms.size(); ++i) {
        CHECK(j.arms[i].trim == doctest::Approx(expectedTrim).epsilon(1e-3));
        // the cut end of the road: its two edge points are vertices of the junction, a boundary edge of it and the last ring of the road
        CHECK(has_edge(edges, j.arms[i].mouthA, j.arms[i].mouthB));
        const MeshData road = road_mesh(*arms[i].curve, arms[i].atEnd, j.arms[i].trim);
        CHECK(has_vertex(road, j.arms[i].mouthA));
        CHECK(has_vertex(road, j.arms[i].mouthB));
        CHECK(has_vertex(j.mesh, j.arms[i].mouthA));
    }
}

}  // namespace

TEST_CASE("spline junction: a T is watertight with its trimmed roads and each road is cut by half the width plus the "
          "radius") {
    Net net;
    net.add({-1, 0, 0});
    net.add({1, 0, 0});
    net.add({0, 0, 1});
    check_junction(net, 5.0);
}

TEST_CASE("spline junction: an X, a Y and a bend") {
    Net x;
    x.add({-1, 0, 0});
    x.add({1, 0, 0});
    x.add({0, 0, 1});
    x.add({0, 0, -1});
    check_junction(x, 5.0);

    // two roads at 90 degrees: the same corner, no straight side
    Net bend;
    bend.add({-1, 0, 0});
    bend.add({0, 0, 1});
    check_junction(bend, 5.0);

    // a Y: the roads leave 120 degrees apart; the sharp corner is farther out, so the trim is longer than for 90 degrees
    Net y;
    y.add({1, 0, 0});
    y.add({-0.5f, 0, 0.866025f});
    y.add({-0.5f, 0, -0.866025f});
    const auto arms = y.arms();
    auto r = spline_junction(arms, {});
    REQUIRE(r.ok());
    // (half + half * cos(120) ) / sin(120) = 3 * 0.5 / 0.866 = 1.732, plus k = 2 / tan(60 deg) = 1.155
    for (const auto& a : r.value().arms) CHECK(a.trim == doctest::Approx(1.732 + 1.155).epsilon(1e-2));
}

TEST_CASE(
    "spline junction: two straight roads leave a surface of minTrim on each side, and sharp corners need no radius") {
    Net net;
    net.add({-1, 0, 0});
    net.add({1, 0, 0});
    SplineJunctionOptions o;
    o.minTrim = 0.5f;
    auto r = spline_junction(net.arms(), o);
    REQUIRE(r.ok());
    CHECK(r.value().arms[0].trim == doctest::Approx(0.5));
    CHECK(r.value().mesh.triangle_count() == 2);

    Net t;
    t.add({-1, 0, 0});
    t.add({1, 0, 0});
    t.add({0, 0, 1});
    SplineJunctionOptions sharp;
    sharp.cornerRadius = 0.0f;
    auto s = spline_junction(t.arms(), sharp);
    REQUIRE(s.ok());
    for (const auto& a : s.value().arms) CHECK(a.trim == doctest::Approx(3.0).epsilon(1e-3));
}

TEST_CASE("spline junction: the same input gives the same bytes") {
    Net net;
    net.add({-1, 0, 0});
    net.add({1, 0, 0});
    net.add({0, 0, 1});
    auto a = spline_junction(net.arms(), {});
    auto b = spline_junction(net.arms(), {});
    REQUIRE(a.ok());
    REQUIRE(b.ok());
    const MeshData& x = a.value().mesh;
    const MeshData& y = b.value().mesh;
    REQUIRE(x.positions.size() == y.positions.size());
    CHECK(std::memcmp(x.positions.data(), y.positions.data(), x.positions.size() * sizeof(float)) == 0);
    CHECK(std::memcmp(x.uvs.data(), y.uvs.data(), x.uvs.size() * sizeof(float)) == 0);
    CHECK(x.indices == y.indices);
}

TEST_CASE("spline junction: errors say what is wrong and what to do") {
    Net net;
    net.add({-1, 0, 0});
    auto one = spline_junction(net.arms(), {});
    REQUIRE_FALSE(one.ok());
    CHECK(one.error().message.find("2 to 6") != std::string::npos);

    // an end 5 m from the others
    Net apart;
    apart.add({-1, 0, 0});
    apart.curves.push_back(line({5, 0, 30}, {5, 0, 0}));
    apart.atEnd.push_back(true);
    auto far = spline_junction(apart.arms(), {});
    REQUIRE_FALSE(far.ok());
    CHECK(far.error().hint.find("spline.connect") != std::string::npos);

    // two roads in the same direction
    Net same;
    same.add({-1, 0, 0});
    same.add({-1, 0, 0});
    auto two = spline_junction(same.arms(), {});
    REQUIRE_FALSE(two.ok());
    CHECK_MESSAGE(two.error().message.find("same direction") != std::string::npos, two.error().message);

    // a road shorter than its trim
    Net shortRoad;
    shortRoad.add({-1, 0, 0});
    shortRoad.curves.push_back(line({0, 0, 3}, {0, 0, 0}));
    shortRoad.atEnd.push_back(true);
    auto s = spline_junction(shortRoad.arms(), {});
    REQUIRE_FALSE(s.ok());
    CHECK(s.error().message.find("needs") != std::string::npos);
    CHECK(s.error().hint.find("cornerRadius") != std::string::npos);
}

TEST_CASE("spline junction: the component is reflected, round trips and its problems carry a pointer") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree has no SplineJunction (it draws a 3D mesh)
    ensure_builtin_components();
    const TypeInfo* t = TypeRegistry::global().find("SplineJunction");
    REQUIRE(t != nullptr);
    CHECK_FALSE(t->doc.empty());
    for (const FieldInfo& f : t->fields) CHECK_MESSAGE(!f.doc.empty(), f.name);

    SplineJunction j;
    CHECK_FALSE(spline_junction_problems(j).empty());  // no arms
    j.arms = Json::parse(R"([{"spline":"a","end":"end"},{"spline":"b","end":"strat"}])");
    const auto p = spline_junction_problems(j);
    REQUIRE(p.size() == 1);
    CHECK(p[0].pointer == "/arms/1/end");
    CHECK(p[0].hint.find("start") != std::string::npos);
    j.arms = Json::parse(R"([{"spline":"a","end":"end"},{"spline":"a","end":"end"}])");
    CHECK(spline_junction_problems(j).size() == 1);
    j.arms = Json::parse(R"([{"spline":"a","end":"end"},{"spline":"b","end":"start","width":6}])");
    CHECK(spline_junction_problems(j).empty());
}
