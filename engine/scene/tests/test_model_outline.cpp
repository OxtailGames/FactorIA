// The `outline` operation (model_outline.h): a drawn polygon with holes becomes a closed solid. Named shapes and a generated family
// of polygons are checked with the engine's own model check, and the errors teach.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <string>

#include "fa/core/det_math.h"
#include "fa/scene/model_check.h"
#include "fa/scene/model_doc.h"
#include "fa/scene/model_outline.h"

using namespace fa;

namespace {

constexpr double kTurn = 6.283185307179586;

Json J(const std::string& text) { return parse_json(text, "test").value(); }

// A regular polygon or, with two radii, a star: counter-clockwise.
ModelOutlineLoop ring(int n, double r0, double r1, double cx = 0, double cy = 0) {
    ModelOutlineLoop out;
    for (int i = 0; i < n; ++i) {
        const double a = kTurn * i / n + kTurn / 4, r = i % 2 ? r1 : r0;
        out.push_back({cx + r * det::f64::cos(a), cy + r * det::f64::sin(a)});
    }
    return out;
}

ModelOutlineOp op_of(ModelOutlineLoop points, int resolution = 48) {
    ModelOutlineOp op;
    op.points = std::move(points);
    op.resolution = resolution;
    return op;
}

double distance_to_loop(const ModelOutlineLoop& l, double x, double y) {
    double best = 1e300;
    for (std::size_t i = 0, j = l.size() - 1; i < l.size(); j = i++) {
        const double ax = l[j][0], ay = l[j][1], dx = l[i][0] - ax, dy = l[i][1] - ay;
        const double t = std::clamp(((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy), 0.0, 1.0);
        best = std::min(best, std::hypot(x - ax - dx * t, y - ay - dy * t));
    }
    return best;
}

// What every outline mesh must be, whatever the polygon.
void check_solid(const ModelOutlineOp& op) {
    const std::vector<ModelIssue> problems = model_outline_problems(op);
    REQUIRE_MESSAGE(problems.empty(),
                    (problems.empty() ? std::string() : problems[0].pointer + " " + problems[0].message));
    std::size_t slivers = 1;
    const ModelMesh m = model_outline_mesh(op, &slivers);
    CHECK(m.triangle_count() > 0);
    if (m.triangle_count() == 0) return;
    CHECK(slivers == 0);
    CHECK(m.normals.size() == m.vertex_count());
    CHECK(m.uvs.size() == m.vertex_count());
    CHECK(m.triParts.size() == m.triangle_count());

    const ModelMeshStats s = model_mesh_stats(m);
    CHECK(s.boundaryEdges == 0);
    CHECK(s.nonManifoldEdges == 0);
    CHECK(s.degenerateTriangles == 0);
    CHECK(s.volume > 0);

    MeshData data;
    for (std::size_t i = 0; i < m.vertex_count(); ++i) {
        data.positions.insert(data.positions.end(), {m.positions[i].x, m.positions[i].y, m.positions[i].z});
        data.normals.insert(data.normals.end(), {m.normals[i].x, m.normals[i].y, m.normals[i].z});
        data.uvs.insert(data.uvs.end(), {m.uvs[i].x, m.uvs[i].y});
    }
    data.indices = m.indices;
    data.submeshes.push_back({{}, 0, std::uint32_t(m.indices.size()), {}});
    const ModelCheckReport r = check_model_mesh(data, {});
    CHECK(r.degenerateTriangles == 0);
    CHECK(r.openEdges == 0);
    CHECK(r.nonManifoldEdges == 0);
    CHECK(r.inconsistentEdges == 0);
    CHECK(r.insideOutPieces == 0);
    CHECK(r.flippedNormalTriangles == 0);

    bool finite = true, unit = true;
    for (std::size_t i = 0; i < m.vertex_count(); ++i) {
        const Vec3 p = m.positions[i];
        finite = finite && std::isfinite(p.x) && std::isfinite(p.y) && std::isfinite(p.z);
        unit = unit && std::fabs(length(m.normals[i]) - 1.0f) < 1e-3f;
    }
    CHECK(finite);
    CHECK(unit);
}

const ModelOutlineLoop kLetter = {{-0.5, -0.6}, {-0.25, -0.6}, {-0.15, -0.3}, {0.15, -0.3},
                                  {0.25, -0.6}, {0.5, -0.6},   {0.12, 0.6},   {-0.12, 0.6}};
const ModelOutlineLoop kCounter = {{-0.09, -0.1}, {0.09, -0.1}, {0.0, 0.22}};

struct Random {
    std::uint64_t state;
    double next() {  // 0..1
        state = state * 6364136223846793005ull + 1442695040888963407ull;
        return double(state >> 11) * 0x1.0p-53;
    }
    int range(int lo, int hi) { return lo + std::min(hi - lo, int(next() * (hi - lo + 1))); }
};

bool proper_cross(const std::array<double, 2>& a, const std::array<double, 2>& b, const std::array<double, 2>& c,
                  const std::array<double, 2>& d) {
    auto side = [](const std::array<double, 2>& p, const std::array<double, 2>& q, const std::array<double, 2>& r) {
        return (q[0] - p[0]) * (r[1] - p[1]) - (q[1] - p[1]) * (r[0] - p[0]);
    };
    return side(a, b, c) * side(a, b, d) < 0 && side(c, d, a) * side(c, d, b) < 0;
}

// Random points put in an order that does not cross itself (2-opt): a polygon full of thin necks, spikes and narrow bays.
ModelOutlineLoop tangle(Random& rng, int n) {
    ModelOutlineLoop p;
    for (int i = 0; i < n; ++i) p.push_back({rng.next(), rng.next()});
    for (bool changed = true; changed;) {
        changed = false;
        for (int i = 0; i < n; ++i)
            for (int k = i + 2; k < n; ++k) {
                if (!proper_cross(p[std::size_t(i)], p[std::size_t(i + 1)], p[std::size_t(k)],
                                  p[std::size_t((k + 1) % n)]))
                    continue;
                std::reverse(p.begin() + i + 1, p.begin() + k + 1);
                changed = true;
            }
    }
    return p;
}

}  // namespace

TEST_CASE("outline: a disc with the round profile is a sphere") {
    ModelOutlineOp op = op_of(ring(128, 0.5, 0.5), 64);
    op.thickness = 1;
    check_solid(op);
    const ModelMesh m = model_outline_mesh(op);
    double worst = 0, inward = 0;
    for (std::size_t i = 0; i < m.vertex_count(); ++i) {
        const Vec3 p = m.positions[i];
        worst = std::max(worst, std::fabs(double(length(p)) - 0.5));
        inward = std::min(inward, double(dot(m.normals[i], p)));
    }
    CHECK(worst < 0.012);
    CHECK(inward >= 0);  // normals point away from the centre, front, back and rim
    CHECK(model_mesh_stats(m).volume == doctest::Approx(kTurn * 2.0 / 3.0 * 0.125).epsilon(0.02));
}

TEST_CASE("outline: a star, a letter with a hole and a shape with a thin neck are closed") {
    check_solid(op_of(ring(10, 0.5, 0.2)));
    ModelOutlineOp letter = op_of(kLetter);
    letter.holes = {kCounter};
    check_solid(letter);
    // two squares joined by a neck 0.5 mm wide, far narrower than a cell
    check_solid(op_of({{-0.5, -0.2},
                       {-0.1, -0.2},
                       {-0.1, -0.00025},
                       {0.1, -0.00025},
                       {0.1, -0.2},
                       {0.5, -0.2},
                       {0.5, 0.2},
                       {0.1, 0.2},
                       {0.1, 0.00025},
                       {-0.1, 0.00025},
                       {-0.1, 0.2},
                       {-0.5, 0.2}}));
    // a hole 0.1 mm from the border, and two holes 0.1 mm apart
    ModelOutlineOp close = op_of({{0, 0}, {1, 0}, {1, 1}, {0, 1}});
    close.holes = {{{0.0001, 0.3}, {0.3, 0.3}, {0.3, 0.6}, {0.0001, 0.6}},
                   {{0.3001, 0.3}, {0.6, 0.3}, {0.6, 0.6}, {0.3001, 0.6}}};
    check_solid(close);
    // needles: a corner of a hundredth of a degree, and a polygon a thousand times longer than wide, level and slanted
    check_solid(op_of({{0, 0}, {1, 0}, {1, 0.0002}}));
    check_solid(op_of({{0, 0}, {10, 0}, {10, 0.01}, {0, 0.01}}));
    check_solid(op_of({{0, 0}, {8.66, 5}, {8.655, 5.00866}, {-0.005, 0.00866}}, 384));
    // the smallest outline there is, at the lowest and the highest resolution
    check_solid(op_of({{0, 0}, {1, 0}, {0.3, 0.8}}, 4));
    check_solid(op_of({{0, 0}, {1, 0}, {0.3, 0.8}}, 384));
}

TEST_CASE("outline: every profile and back is closed, and clockwise input gives the same solid") {
    using Kind = ModelOutlineProfile::Kind;
    const Kind fronts[] = {Kind::Round, Kind::Cone, Kind::Smooth, Kind::Flat};
    const Kind backs[] = {Kind::Mirror, Kind::Plane, Kind::Round, Kind::Cone};
    for (Kind front : fronts)
        for (Kind back : backs) {
            ModelOutlineOp op = op_of(ring(10, 0.5, 0.25), 24);
            op.front = {front, {}};
            op.back = {back, {}};
            check_solid(op);
            const double volume = model_mesh_stats(model_outline_mesh(op)).volume;
            std::reverse(op.points.begin(), op.points.end());
            CHECK(model_mesh_stats(model_outline_mesh(op)).volume == doctest::Approx(volume).epsilon(0.01));
        }
    // a curve that goes up and comes back to nothing in the middle: front and back must not meet there
    ModelOutlineOp dish = op_of(ring(32, 0.5, 0.5));
    dish.front = {Kind::Curve, {{0, 0}, {0.3, 1}, {1, 0}}};
    check_solid(dish);
    dish.back = {Kind::Plane, {}};
    check_solid(dish);
    // a bevel narrower than a cell
    ModelOutlineOp bevel = op_of({{0, 0}, {1, 0}, {1, 1}, {0, 1}}, 16);
    bevel.front = {Kind::Cone, {}};
    bevel.width = 0.01;
    check_solid(bevel);
}

TEST_CASE("outline: a flat profile with a flat back is an extrusion with upright sides") {
    ModelOutlineOp op = op_of(kLetter);
    op.holes = {kCounter};
    op.front = {ModelOutlineProfile::Kind::Flat, {}};
    op.back = {ModelOutlineProfile::Kind::Plane, {}};
    op.thickness = 0.3;
    check_solid(op);
    const ModelMesh m = model_outline_mesh(op);
    // the letter: a trapezoid minus the notch between its legs, minus the counter
    const double area = 0.5 * (1.0 + 0.24) * 1.2 - 0.5 * (0.5 + 0.3) * 0.3 - 0.5 * 0.18 * 0.32;
    CHECK(model_mesh_stats(m).volume == doctest::Approx(area * 0.3).epsilon(1e-4));
    float lo = 1, hi = -1;
    for (const Vec3& p : m.positions) lo = std::min(lo, p.z), hi = std::max(hi, p.z);
    CHECK(lo == 0.0f);
    CHECK(hi == doctest::Approx(0.3));
}

TEST_CASE("outline: corners stay sharp, the border lies on the polygon and a flat back on its plane") {
    ModelOutlineOp op = op_of(ring(10, 0.5, 0.2), 32);
    op.back = {ModelOutlineProfile::Kind::Plane, {}};
    const ModelMesh m = model_outline_mesh(op);
    float lowest = 1;
    double offBorder = 0;
    for (const Vec3& p : m.positions) {
        lowest = std::min(lowest, p.z);
        if (p.z == 0.0f && distance_to_loop(op.points, p.x, p.y) < 0.005)
            offBorder = std::max(offBorder, distance_to_loop(op.points, p.x, p.y));
    }
    CHECK(lowest == 0.0f);
    CHECK(offBorder < 1e-6);
    for (const auto& corner : op.points) {
        bool found = false;
        for (const Vec3& p : m.positions)
            found = found || (std::fabs(p.x - corner[0]) < 1e-6 && std::fabs(p.y - corner[1]) < 1e-6 && p.z == 0.0f);
        CHECK(found);
        // and the front keeps a hard edge there: the two sides of the corner have normals of their own
        std::vector<Vec3> normals;
        for (std::size_t i = 0; i < m.vertex_count(); ++i) {
            const Vec3 p = m.positions[i];
            if (std::fabs(p.x - corner[0]) < 1e-6 && std::fabs(p.y - corner[1]) < 1e-6 && m.normals[i].z > -0.5f)
                normals.push_back(m.normals[i]);
        }
        float apart = 1;  // the smallest cosine between two of them
        for (const Vec3& a : normals)
            for (const Vec3& b : normals) apart = std::min(apart, dot(a, b));
        CHECK(apart < 0.9f);
    }
    // the height is zero on the border and grows with the distance: no vertex next to the border is high
    bool spikes = false;
    for (const Vec3& p : m.positions) {
        const double d = distance_to_loop(op.points, p.x, p.y);
        if (p.z > 0.2 * std::sqrt(std::min(1.0, d / 0.1)) + 1e-3 && d < 0.02) spikes = true;
    }
    CHECK_FALSE(spikes);
}

TEST_CASE("outline: the crest of a slanted bar runs level, not in stairs") {
    // a bar 2 long and 0.15 wide, turned so that the grid does not line up with it
    const double c = det::f64::cos(0.3), s = det::f64::sin(0.3);
    ModelOutlineLoop bar;
    for (const auto& p : {std::array<double, 2>{-1, -0.075}, {1, -0.075}, {1, 0.075}, {-1, 0.075}})
        bar.push_back({p[0] * c - p[1] * s, p[0] * s + p[1] * c});
    const ModelMesh m = model_outline_mesh(op_of(bar, 32));
    double crest[16] = {};  // the highest point over each tenth of a metre of the middle 1.6 m
    for (const Vec3& p : m.positions) {
        const double along = double(p.x) * c + double(p.y) * s;
        if (std::fabs(along) < 0.8) {
            double& highest = crest[int((along + 0.8) * 10)];
            highest = std::max(highest, double(p.z));
        }
    }
    const double low = *std::min_element(std::begin(crest), std::end(crest));
    const double high = *std::max_element(std::begin(crest), std::end(crest));
    CHECK(high > 0.09);
    CHECK(low > 0.995 * high);
}

TEST_CASE("outline: a generated family of polygons is closed and manifold") {
    using Kind = ModelOutlineProfile::Kind;
    Random rng{20260725};
    int built = 0, holed = 0;
    for (int shape = 0; shape < 400; ++shape) {
        CAPTURE(shape);
        ModelOutlineLoop outer;
        if (shape % 2 == 0) {
            outer = tangle(rng, rng.range(3, 40));
        } else {
            const int n = rng.range(3, 90);
            for (int i = 0; i < n; ++i) {
                const double a = kTurn * (i + 0.9 * rng.next()) / n, r = 0.02 + rng.next();
                outer.push_back({r * det::f64::cos(a), r * det::f64::sin(a)});
            }
        }
        // stretched up to a thousand times, turned, and scaled from millimetres to hundreds of metres
        const double squash = det::f64::pow(10.0, -3.0 * rng.next() * (shape % 3 == 0 ? 1.0 : 0.2));
        const double turn = kTurn * rng.next(), size = det::f64::pow(10.0, -2.0 + 4.0 * rng.next());
        auto place = [&](ModelOutlineLoop l) {
            for (auto& p : l) {
                const double x = p[0] * size, y = p[1] * squash * size;
                const double c = det::f64::cos(turn), s = det::f64::sin(turn);
                p = {x * c - y * s, x * s + y * c};
            }
            return l;
        };
        ModelOutlineOp op = op_of(place(outer), rng.range(4, 48));
        op.thickness = std::clamp(size * (0.001 + rng.next()), 0.001, 1000.0);
        op.front.kind = Kind(rng.range(0, 3));
        op.back.kind = rng.range(0, 2) == 0 ? Kind::Plane : Kind::Mirror;
        if (!model_outline_problems(op).empty())
            continue;  // a few tangles pinch themselves closer than the smallest gap
        for (int tries = 0; tries < 30 && op.holes.size() < 3; ++tries) {
            const double cx = rng.next() * (shape % 2 ? 1.0 : 0.5), cy = rng.next() * (shape % 2 ? 1.0 : 0.5);
            ModelOutlineLoop hole = ring(rng.range(3, 9), 0.02 + 0.2 * rng.next(), 0.02 + 0.1 * rng.next(), cx, cy);
            op.holes.push_back(place(std::move(hole)));
            if (!model_outline_problems(op).empty()) op.holes.pop_back();
        }
        holed += op.holes.empty() ? 0 : 1;
        ++built;
        check_solid(op);
    }
    CHECK(built >= 350);
    CHECK(holed >= 100);
}

TEST_CASE("outline: separate edges along one slanted line are not a crossing") {
    auto accepted = [](const ModelOutlineOp& op) {
        const auto issues = model_outline_problems(op);
        CHECK_MESSAGE(issues.empty(), (issues.empty() ? std::string() : issues[0].message));
        if (issues.empty()) check_solid(op);
    };
    // the edges 0..1 and 3..4 lie on one line, and the exact signs of their cross products are rounding noise
    accepted(op_of({{0.14, 0.1}, {0.56, 0.4}, {0.5, 0.52}, {0.63, 0.45}, {0.77, 0.55}, {0.2, 0.8}}));
    // a battlement: many collinear edges at two heights, turned
    ModelOutlineLoop battlement{{0, 0}, {1.1, 0}};
    for (int i = 5; i >= 0; --i)
        battlement.insert(battlement.end(),
                          {{(2 * i + 1) * 0.1, 0.2}, {2 * i * 0.1, 0.2}, {2 * i * 0.1, 0.1}, {(2 * i - 1) * 0.1, 0.1}});
    battlement.resize(battlement.size() - 2);  // the last tooth goes straight down to the start
    for (const double turn : {0.0, 0.1, 0.3, 0.6202494859828216, 1.0, 2.0, 2.7, 4.1}) {
        CAPTURE(turn);
        const double c = det::f64::cos(turn), s = det::f64::sin(turn);
        ModelOutlineLoop turned;
        for (const auto& p : battlement) turned.push_back({p[0] * c - p[1] * s, p[0] * s + p[1] * c});
        accepted(op_of(turned, 32));
    }
    // real crossings are still refused: at a shallow angle, and through a corner of the outline
    auto refused = [](const ModelOutlineOp& op, const char* how) {
        const auto issues = model_outline_problems(op);
        REQUIRE_FALSE(issues.empty());
        CAPTURE(issues[0].message);
        CHECK(issues[0].message.find(how) != std::string::npos);
    };
    refused(op_of({{0, 0}, {1, 0}, {1, 1}, {0.8, 0.001}, {0.2, -0.001}, {0, 1}}), "crosses");
    // below the base and back, each time through a point that lies on it: no two edges cross between their ends
    refused(op_of({{0, 0}, {1, 0}, {1, 1}, {0.7, 0}, {0.5, -0.5}, {0.3, 0}, {0, 1}}), "touches");
}

TEST_CASE("outline: a small outline far from the origin is refused, not collapsed") {
    const auto issues = model_outline_problems(op_of({{9000, 9000}, {9000.01, 9000}, {9000.005, 9000.01}}));
    REQUIRE_FALSE(issues.empty());
    CHECK(issues[0].pointer == "/points");
    CHECK(issues[0].hint.find("`position`") != std::string::npos);
    check_solid(op_of({{99, 99}, {100, 99}, {100, 100}, {99, 100}}));  // as far out as a 1 m square may be
}

TEST_CASE("outline: a thick shape keeps the small triangles that are large on its steep faces") {
    const ModelOutlineLoop strip{{0, 0}, {1, 0}, {1, 0.2}, {0, 0.2}};
    ModelOutlineOp thin = op_of(strip, 320), thick = op_of(strip, 320);
    thin.thickness = 1;
    thick.thickness = 4;
    check_solid(thick);
    // seen from above, triangles next to the border are smaller than a model check wants; on the faces they are not
    CHECK(model_outline_mesh(thick).triangle_count() == model_outline_mesh(thin).triangle_count());
}

TEST_CASE("outline: errors say where and how to fix it") {
    auto message = [](const ModelOutlineOp& op) {
        const auto issues = model_outline_problems(op);
        return issues.empty() ? std::string() : issues[0].pointer + ": " + issues[0].message + " | " + issues[0].hint;
    };
    auto has = [](const std::string& text, const char* part) { return text.find(part) != std::string::npos; };

    const std::string bow = message(op_of({{0, 0}, {1, 1}, {1, 0}, {0, 1}}));
    CHECK(has(bow, "/points/0: the edge points/0..1 crosses the edge points/2..3 at (0.5, 0.5)"));
    CHECK(has(message(op_of({{0, 0}, {1, 0}, {1, 0}, {0, 1}})), "/points/2: points/2 repeats points/1"));
    CHECK(has(message(op_of({{0, 0}, {1, 0}, {0, 1}, {0, 0}})), "leave the last point out"));
    CHECK(has(message(op_of({{0, 0}, {1, 0}, {2, 0}})), "encloses no area"));
    CHECK(has(message(op_of({{0, 0}, {1, 0}})), "at least 3 points"));
    CHECK(has(message(op_of({{0, 0}, {1, 0}, {1, 1}, {0.5, 0}, {0, 1}})), "touches the edge"));

    ModelOutlineOp op = op_of({{0, 0}, {1, 0}, {1, 1}, {0, 1}});
    op.holes = {ring(4, 0.1, 0.1, 3, 3)};
    CHECK(has(message(op), "/holes/0: holes/0 is outside the outline"));
    op.holes = {ring(4, 0.3, 0.3, 0.5, 0.5), ring(4, 0.1, 0.1, 0.5, 0.5)};
    CHECK(has(message(op), "holes/1 is inside holes/0"));
    op.holes = {{{0, 0}, {0.4, 0.2}, {0.2, 0.4}}};  // shares a corner with the outline
    CHECK(has(message(op), "touches"));
    op.holes = {ring(4, 0.2, 0.2, 0.3, 0.5), ring(4, 0.2, 0.2, 0.7, 0.5)};  // two holes that share a vertex
    CHECK(has(message(op), "touches"));

    op = op_of({{0, 0}, {1, 0}, {1, 1}, {0, 1}});
    op.thickness = 0.0001;
    CHECK(has(message(op), "/thickness"));
    op = op_of({{0, 0}, {5000, 0}, {0, 5000}});
    CHECK(has(message(op), "m long"));
    op = op_of(ring(4000, 1.0, 0.1), 384);  // a zigzag far longer than it is wide
    const std::string dense = message(op);
    CHECK(has(dense, "/resolution"));
    CHECK(has(dense, "more than 40000"));
    // the resolution it names is the largest that fits, also when every side is rounded up to whole cells
    ModelOutlineLoop comb{{0, 0}, {1, 0}};
    for (int i = 0; i < 400; ++i) {
        const double x = 1.0 - i / 400.0, half = 0.5 / 400.0;
        comb.insert(comb.end(), {{x, 1}, {x - half, 1}, {x - half, 0.1}, {x - 2 * half, 0.1}});
    }
    const std::string crowded = message(op_of(comb, 200));
    const std::size_t at = crowded.find("Lower `resolution` to ");
    REQUIRE(at != std::string::npos);
    const int fits = std::stoi(crowded.substr(at + 22));
    CHECK(message(op_of(comb, fits)).empty());
    CHECK(has(message(op_of(comb, fits + 1)), "more than 40000"));
    CHECK(model_outline_mesh(op_of({{0, 0}, {1, 0}})).empty());
}

TEST_CASE("outline: the model document reads it, and says what is wrong with it") {
    const std::string head = R"({"format":"factoria.model/1","nodes":[{"op":"outline",)";
    auto doc = parse_model_doc(J(head + R"("points":[[0,0],[1,0],[0.5,1]],"holes":[[[0.4,0.2],[0.6,0.2],[0.5,0.4]]],
        "profile":[[0,0],[0.5,1],[1,0.5]],"back":"flat","thickness":0.3,"resolution":32,"align":"bottom","part":"sign"}]})"),
                               "t.model.json");
    REQUIRE_MESSAGE(doc.ok(), (doc.ok() ? std::string() : doc.error().to_string()));
    auto build = evaluate_model(*doc);
    REQUIRE(build.ok());
    CHECK(build->data.triangle_count() > 100);
    const ModelCheckReport r = check_model_mesh(build->data, {});
    CHECK(r.openEdges == 0);
    CHECK(r.nonManifoldEdges == 0);
    CHECK(r.degenerateTriangles == 0);
    auto again = evaluate_model(*doc);
    REQUIRE(again.ok());
    CHECK(again->data.positions == build->data.positions);
    CHECK(again->data.normals == build->data.normals);
    CHECK(again->data.indices == build->data.indices);

    auto issues_of = [&](const std::string& fields) {
        std::vector<ModelIssue> issues;
        (void)parse_model_doc(J(head + fields + "}]}"), "t.model.json", &issues);
        std::string all;
        for (const ModelIssue& i : issues) all += i.pointer + ": " + i.message + " | " + i.hint + "\n";
        return all;
    };
    auto has = [](const std::string& text, const char* part) { return text.find(part) != std::string::npos; };
    CHECK(has(issues_of(R"("points":[[0,0],[1,1],[1,0],[0,1]])"), "/nodes/0/points/0"));
    CHECK(has(issues_of(R"("points":[[0,0],[1,0]])"), "3 to 4096"));
    CHECK(has(issues_of(R"("points":[[0,0],[1,0],[0,1]],"profile":"rond")"), "round"));
    CHECK(has(issues_of(R"("points":[[0,0],[1,0],[0,1]],"profile":[[0,0],[0.5,1]])"), "/nodes/0/profile/1"));
    CHECK(has(issues_of(R"("points":[[0,0],[1,0],[0,1]],"holes":[[[0,0],[1,0]]])"), "/nodes/0/holes/0"));
    CHECK(has(issues_of(R"("points":[[0,0],[1,0],[0,1]],"resolution":5000)"), "/nodes/0/resolution"));
    CHECK(has(issues_of(R"("points":[[0,0],[1,0],[0,"a"]])"), "/nodes/0/points/2/1"));
}
