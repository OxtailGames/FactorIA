// Retopology (fa/tooling/model_retopo.h): a valid quad mesh out of boxes, cylinders, tori, spheres, open and dirty
// meshes; hard edges, borders, parts and symmetry are kept, and the same input gives the same bytes.
#include <doctest.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <map>
#include <set>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/det_math.h"
#include "fa/core/hash.h"
#include "fa/scene/model_doc.h"
#include "fa/tooling/model_retopo.h"

using namespace fa;

namespace {

constexpr float kPi = 3.14159265358979f;  // the shapes use fa::det: the C library's sin differs between platforms

// A mesh being put together: triangles of the open submesh.
struct Shape {
    MeshInput in;
    std::uint32_t vertex(float x, float y, float z) {
        for (const float v : {x, y, z}) in.positions.push_back(v);
        return std::uint32_t(in.positions.size() / 3 - 1);
    }
    void triangle(std::uint32_t a, std::uint32_t b, std::uint32_t c) {
        for (const std::uint32_t v : {a, b, c}) in.indices.push_back(v);
    }
    // nu x nv cells over o + i*du + j*dv; the faces look along du x dv.
    void grid(Vec3 o, Vec3 du, Vec3 dv, int nu, int nv) {
        const std::uint32_t base = std::uint32_t(in.positions.size() / 3);
        for (int j = 0; j <= nv; ++j)
            for (int i = 0; i <= nu; ++i) {
                const Vec3 p = o + du * (float(i) / float(nu)) + dv * (float(j) / float(nv));
                vertex(p.x, p.y, p.z);
            }
        for (int j = 0; j < nv; ++j)
            for (int i = 0; i < nu; ++i) {
                const std::uint32_t a = base + std::uint32_t(j * (nu + 1) + i), b = a + 1,
                                    c = a + std::uint32_t(nu + 1), d = c + 1;
                triangle(a, b, d);
                triangle(a, d, c);
            }
    }
    // A closed or open band over a parametric surface: faces look along dv x du.
    template <class F>
    void surface(int nu, int nv, F&& at) {
        const std::uint32_t base = std::uint32_t(in.positions.size() / 3);
        for (int j = 0; j <= nv; ++j)
            for (int i = 0; i <= nu; ++i) {
                const Vec3 p = at(i % nu, j);
                vertex(p.x, p.y, p.z);
            }
        for (int j = 0; j < nv; ++j)
            for (int i = 0; i < nu; ++i) {
                const std::uint32_t a = base + std::uint32_t(j * (nu + 1) + i), u = a + 1,
                                    v = a + std::uint32_t(nu + 1), uv = v + 1;
                triangle(a, v, uv);
                triangle(a, uv, u);
            }
    }
    void end_part(const std::string& part, Color color = {1, 1, 1, 1}) {
        std::uint32_t start = 0;
        for (const MeshSubmesh& s : in.submeshes) start += s.count;
        MeshMaterial material;
        material.color = color;
        in.submeshes.push_back({material, start, std::uint32_t(in.indices.size()) - start, part});
    }
    MeshData done() {
        std::uint32_t covered = 0;
        for (const MeshSubmesh& s : in.submeshes) covered += s.count;
        if (covered < in.indices.size()) end_part("");
        in.hasIndices = true;
        auto built = build_mesh_data(in);
        REQUIRE_MESSAGE(built, (built ? std::string() : built.error().message));
        return std::move(*built);
    }
};

void add_box(Shape& s, Vec3 c, float h, int n) {
    const float d = 2 * h;
    s.grid(c + Vec3{h, -h, -h}, {0, d, 0}, {0, 0, d}, n, n);
    s.grid(c + Vec3{-h, -h, -h}, {0, 0, d}, {0, d, 0}, n, n);
    s.grid(c + Vec3{-h, -h, -h}, {d, 0, 0}, {0, 0, d}, n, n);
    s.grid(c + Vec3{-h, -h, h}, {d, 0, 0}, {0, d, 0}, n, n);
    s.grid(c + Vec3{-h, -h, -h}, {0, d, 0}, {d, 0, 0}, n, n);
    s.grid(c + Vec3{-h, h, -h}, {0, 0, d}, {d, 0, 0}, n, n);  // the top last
}

MeshData box() {
    Shape s;
    add_box(s, {0, 0, 0}, 0.5f, 4);
    return s.done();
}

MeshData torus(float cx = 0) {
    Shape s;
    s.surface(48, 24, [&](int i, int j) {
        const float u = 2 * kPi * float(i) / 48, v = 2 * kPi * float(j % 24) / 24;
        const float r = 1.0f + 0.35f * det::cos(v);
        return Vec3{cx + r * det::cos(u), 0.35f * det::sin(v), r * det::sin(u)};
    });
    return s.done();
}

MeshData sphere() {
    Shape s;
    s.surface(40, 20, [&](int i, int j) {
        if (j == 0) return Vec3{0, -1, 0};
        if (j == 20) return Vec3{0, 1, 0};
        const float u = 2 * kPi * float(i) / 40, v = kPi * (float(j) / 20 - 0.5f);
        return Vec3{det::cos(v) * det::cos(u), det::sin(v), det::cos(v) * det::sin(u)};
    });
    return s.done();
}

MeshData cylinder() {
    Shape s;
    static constexpr int around = 32;
    auto ring = [](int i, float y) {
        const float a = 2 * kPi * float(i % around) / around;
        return Vec3{0.5f * det::cos(a), y, 0.5f * det::sin(a)};
    };
    s.surface(around, 8, [&](int i, int j) { return ring(i, float(j) / 8 * 2.0f - 1.0f); });
    for (const float y : {1.0f, -1.0f}) {
        const std::uint32_t center = s.vertex(0, y, 0);
        for (int i = 0; i < around; ++i) {
            const Vec3 p = ring(i, y), q = ring(i + 1, y);
            const std::uint32_t a = s.vertex(p.x, p.y, p.z), b = s.vertex(q.x, q.y, q.z);
            if (y > 0)
                s.triangle(center, b, a);
            else
                s.triangle(center, a, b);
        }
    }
    return s.done();
}

// A sphere whose radius jumps by up to half of `amount` from vertex to vertex (the same numbers every time).
MeshData noisy_sphere(float amount) {
    std::uint32_t state = 12345;
    std::vector<float> radius(60 * 31);
    for (float& r : radius) {
        state = state * 1664525u + 1013904223u;
        r = 1 + amount * (float(state >> 8) / float(1u << 24) - 0.5f);
    }
    Shape s;
    s.surface(60, 30, [&](int i, int j) {
        if (j == 0) return Vec3{0, -1, 0};
        if (j == 30) return Vec3{0, 1, 0};
        const float u = 2 * kPi * float(i) / 60, v = kPi * (float(j) / 30 - 0.5f);
        const float r = radius[std::size_t(j * 60 + i)];
        return Vec3{r * det::cos(v) * det::cos(u), r * det::sin(v), r * det::cos(v) * det::sin(u)};
    });
    return s.done();
}

// A distance field meshed as a model document does it: thousands of small triangles, many of them slivers whose normal
// says nothing about the surface.
MeshData meshed_sdf(float voxelSize, Json children) {
    const Json doc = Json::object(
        {{"format", "factoria.model/1"},
         {"materials", Json::object({{"clay", Json::object({{"color", Json::array({0.8, 0.4, 0.2, 1})}})}})},
         {"nodes", Json::array({Json::object({{"op", "sdf"},
                                              {"voxelSize", voxelSize},
                                              {"maxError", 0},
                                              {"material", "clay"},
                                              {"children", std::move(children)}})})}});
    auto parsed = parse_model_doc(doc);
    REQUIRE_MESSAGE(parsed, (parsed ? std::string() : parsed.error().message));
    auto built = evaluate_model(*parsed);
    REQUIRE_MESSAGE(built, (built ? std::string() : built.error().message));
    return std::move(built->data);
}

Json sdf_shape(const char* op, Json fields) {
    fields["op"] = op;
    return fields;
}

// A dense sphere with its vertices moved along the surface (slivers) and off it by 5 % of the spacing.
MeshData jittered_sphere() {
    constexpr int kAround = 200, kRings = 100;
    std::uint32_t state = 98765;
    auto next = [&] {
        state = state * 1664525u + 1013904223u;
        return float(state >> 8) / float(1u << 24) - 0.5f;
    };
    std::vector<std::array<float, 3>> jitter(kAround * (kRings + 1));
    for (auto& j : jitter)
        for (float& v : j) v = next();
    Shape s;
    s.surface(kAround, kRings, [&](int i, int j) {
        if (j == 0) return Vec3{0, -1, 0};
        if (j == kRings) return Vec3{0, 1, 0};
        const auto& n = jitter[std::size_t(j * kAround + i)];
        const float spacing = kPi / kRings;
        const float u = 2 * kPi * (float(i) + 0.6f * n[0]) / kAround,
                    v = kPi * ((float(j) + 0.6f * n[1]) / kRings - 0.5f);
        const float r = 1 + 0.1f * spacing * det::cos(v) * n[2];  // the spacing shrinks towards the poles
        return Vec3{r * det::cos(v) * det::cos(u), r * det::sin(v), r * det::cos(v) * det::sin(u)};
    });
    return s.done();
}

// The result as faces over positions that are joined when they are the very same numbers.
struct Topology {
    std::vector<std::array<float, 3>> points;
    std::vector<std::vector<std::uint32_t>> faces;
    std::size_t edges = 0, borderEdges = 0, badEdges = 0;
    long euler() const { return long(points.size()) - long(edges) + long(faces.size()); }
};

Topology topology(const RetopoResult& r) {
    Topology t;
    std::map<std::array<float, 3>, std::uint32_t> ids;
    auto id = [&](std::uint32_t v) {
        const std::array<float, 3> p = {r.mesh.positions[v * 3], r.mesh.positions[v * 3 + 1],
                                        r.mesh.positions[v * 3 + 2]};
        const auto [it, added] = ids.emplace(p, std::uint32_t(t.points.size()));
        if (added) t.points.push_back(p);
        return it->second;
    };
    REQUIRE(r.quads.size() == r.mesh.submeshes.size());
    for (std::size_t s = 0; s < r.mesh.submeshes.size(); ++s) {
        const MeshSubmesh& sub = r.mesh.submeshes[s];
        const std::uint32_t* index = r.mesh.indices.data() + sub.start;
        REQUIRE(r.quads[s] * 6 <= sub.count);
        for (std::uint32_t q = 0; q < r.quads[s]; ++q) {
            const std::uint32_t* i = index + q * 6;
            CHECK(i[0] == i[3]);  // the two triangles (a b c) (a c d) of a quad
            CHECK(i[2] == i[4]);
            t.faces.push_back({id(i[0]), id(i[1]), id(i[2]), id(i[5])});
        }
        for (std::uint32_t i = r.quads[s] * 6; i < sub.count; i += 3)
            t.faces.push_back({id(index[i]), id(index[i + 1]), id(index[i + 2])});
    }
    std::map<std::pair<std::uint32_t, std::uint32_t>, int> directed;
    for (const auto& f : t.faces)
        for (std::size_t k = 0; k < f.size(); ++k) ++directed[{f[k], f[(k + 1) % f.size()]}];
    std::set<std::pair<std::uint32_t, std::uint32_t>> undirected;
    for (const auto& [e, count] : directed) {
        if (count > 1 || e.first == e.second) ++t.badEdges;
        undirected.insert({std::min(e.first, e.second), std::max(e.first, e.second)});
        if (!directed.count({e.second, e.first})) ++t.borderEdges;
    }
    t.edges = undirected.size();
    return t;
}

RetopoResult run(const MeshData& input, const RetopoOptions& options) {
    auto result = model_retopo(input, options);
    REQUIRE_MESSAGE(result, (result ? std::string() : result.error().message));
    return std::move(*result);
}

RetopoOptions faces_of(int faces) {
    RetopoOptions o;
    o.faces = faces;
    return o;
}

// What holds for every result whose input had no trouble: manifold, facing out, no new holes, the counts agree.
Topology check_valid(const RetopoResult& r) {
    const Topology t = topology(r);
    const std::string report = retopo_report_json(r.report).dump();
    INFO(report);
    CHECK(t.badEdges == 0);
    CHECK(r.report.nonManifoldEdges == 0);
    CHECK(r.report.flippedFaces == 0);
    CHECK(r.report.boundaryLoopsOut == r.report.boundaryLoopsIn);
    CHECK(r.report.faces == t.faces.size());
    CHECK(r.report.quads + r.report.triangles == r.report.faces);
    for (const std::uint32_t i : r.mesh.indices) REQUIRE(i < r.mesh.vertex_count());
    return t;
}

bool near_count(const RetopoResult& r, int wanted) {
    MESSAGE("faces " << r.report.faces << " for " << wanted);
    return std::fabs(double(r.report.faces) - wanted) <= kRetopoFaceTolerance * wanted;
}

// A roof with its ridge along z in the plane x = 0: two slopes that fall by `drop` over a metre to each side.
MeshData roof(float drop) {
    Shape s;
    s.grid({0, drop, -1}, {0, 0, 2}, {1, -drop, 0}, 8, 8);
    s.grid({-1, 0, -1}, {0, 0, 2}, {1, drop, 0}, 8, 8);
    return s.done();
}

bool warns(const RetopoResult& r, const char* text) {
    for (const std::string& w : r.report.warnings)
        if (w.find(text) != std::string::npos) return true;
    return false;
}

}  // namespace

// The bounds on distance and on irregular vertices stand about half as much again above what was measured (in the
// comments: the largest distance to the original, the share of regular vertices).
TEST_CASE("retopo: a sphere becomes quads near the count asked for") {
    const RetopoResult r = run(sphere(), faces_of(800));
    const Topology t = check_valid(r);
    CHECK(t.borderEdges == 0);
    CHECK(t.euler() == 2);
    CHECK(r.report.triangles == 0);
    CHECK(r.report.quadShare == 1.0);
    CHECK(near_count(r, 800));
    CHECK(r.report.degenerateRemoved > 0);                             // the triangles at the poles
    CHECK(r.report.maxDistance < 0.019);                               // 0.0123
    CHECK(r.report.meanDistance < 0.0032);                             // 0.0021
    CHECK(r.report.maxMissing < 0.019);                                // 0.0127
    CHECK(r.report.irregularVertices < r.report.vertices * 13 / 100);  // 0.913 regular
}

TEST_CASE("retopo: a torus keeps its hole") {
    const RetopoResult r = run(torus(), faces_of(1000));
    const Topology t = check_valid(r);
    CHECK(t.borderEdges == 0);
    CHECK(t.euler() == 0);
    CHECK(r.report.quadShare == 1.0);
    CHECK(near_count(r, 1000));
    CHECK(r.report.maxDistance < 0.023);                              // 0.0154
    CHECK(r.report.maxMissing < 0.04);                                // 0.0267
    CHECK(r.report.irregularVertices < r.report.vertices * 9 / 100);  // 0.941 regular
}

TEST_CASE("retopo: the edges and corners of a box stay where they are") {
    const RetopoResult r = run(box(), faces_of(600));
    const Topology t = check_valid(r);
    CHECK(t.borderEdges == 0);
    CHECK(t.euler() == 2);
    CHECK(near_count(r, 600));
    CHECK(r.report.hardEdgeLength == doctest::Approx(12.0));
    CHECK(r.report.hardEdgeKept == 1.0);
    CHECK(r.report.maxDistance < 1e-6);
    CHECK(r.report.maxMissing < 1e-6);
    CHECK(r.report.irregularVertices < r.report.vertices * 5 / 100);  // 0.967 regular
    int corners = 0;
    for (const auto& p : t.points)
        if (std::fabs(p[0]) == 0.5f && std::fabs(p[1]) == 0.5f && std::fabs(p[2]) == 0.5f) ++corners;
    CHECK(corners == 8);
}

TEST_CASE("retopo: the rims of a cylinder stay edges") {
    const RetopoResult r = run(cylinder(), faces_of(700));
    const Topology t = check_valid(r);
    CHECK(t.borderEdges == 0);
    CHECK(t.euler() == 2);
    CHECK(near_count(r, 700));
    CHECK(r.report.hardEdgeKept > 0.99);
    CHECK(r.report.maxDistance < 0.009);                              // 0.0060
    CHECK(r.report.irregularVertices < r.report.vertices * 8 / 100);  // 0.939 regular
}

TEST_CASE("retopo: the same bytes on every platform") {
    auto hash = [](const RetopoResult& r) {
        std::string bytes;  // little-endian on every platform the engine runs on
        bytes.append(reinterpret_cast<const char*>(r.mesh.positions.data()), r.mesh.positions.size() * sizeof(float));
        bytes.append(reinterpret_cast<const char*>(r.mesh.indices.data()),
                     r.mesh.indices.size() * sizeof(r.mesh.indices[0]));
        return sha256_hex(bytes);
    };
    CHECK(hash(run(cylinder(), faces_of(700))) == "360d47d05e728d4ebe339c0ba5f146f474949b0c28fdb5190105006a1b637fdc");
    CHECK(hash(run(torus(), faces_of(1000))) == "88777bd82f896797d51efe101411a8714ec283cf4751c652c4392440c8e8090a");
}

TEST_CASE("retopo: an open grid keeps its one border and its colours") {
    Shape s;
    s.grid({-1, 0, -1}, {0, 0, 2}, {2, 0, 0}, 12, 12);
    for (std::size_t v = 0; v * 3 < s.in.positions.size(); ++v) {
        const float x = s.in.positions[v * 3];
        for (const float c : {(x + 1) * 0.5f, 0.0f, 0.0f, 1.0f}) s.in.colors.push_back(c);
    }
    const RetopoResult r = run(s.done(), faces_of(400));
    const Topology t = check_valid(r);
    CHECK(t.borderEdges > 0);
    CHECK(r.report.boundaryLoopsIn == 1);
    CHECK(t.euler() == 1);
    CHECK(near_count(r, 400));
    CHECK(r.report.irregularVertices == 0);
    CHECK(r.report.maxMissing < 1e-6);
    REQUIRE(r.mesh.colors.size() == r.mesh.vertex_count() * 4);
    for (std::size_t v = 0; v < r.mesh.vertex_count(); ++v)
        REQUIRE(r.mesh.colors[v * 4] == doctest::Approx((r.mesh.positions[v * 3] + 1) * 0.5f).epsilon(0.001));
}

TEST_CASE("retopo: two pieces stay two pieces, and parts keep their names and materials") {
    Shape two;
    add_box(two, {-1.5f, 0, 0}, 0.5f, 2);
    two.end_part("left", {1, 0, 0, 1});
    add_box(two, {1.5f, 0, 0}, 0.5f, 2);
    two.end_part("right", {0, 1, 0, 1});
    const RetopoResult r = run(two.done(), faces_of(500));
    const Topology t = check_valid(r);
    CHECK(t.euler() == 4);
    CHECK(near_count(r, 500));
    REQUIRE(r.mesh.submeshes.size() == 2);
    CHECK(r.mesh.submeshes[0].part == "left");
    CHECK(r.mesh.submeshes[1].part == "right");
    CHECK(r.mesh.submeshes[0].material.color.r == 1.0f);
    CHECK(r.mesh.submeshes[1].material.color.g == 1.0f);

    // A part border inside one surface: the lid of a box.
    Shape lidded;
    add_box(lidded, {0, 0, 0}, 0.5f, 3);
    const std::uint32_t lid = 3 * 3 * 2 * 3;
    MeshMaterial material;
    lidded.in.submeshes.push_back({material, 0, std::uint32_t(lidded.in.indices.size()) - lid, "body"});
    lidded.in.submeshes.push_back({material, std::uint32_t(lidded.in.indices.size()) - lid, lid, "lid"});
    const RetopoResult l = run(lidded.done(), faces_of(300));
    check_valid(l);
    REQUIRE(l.mesh.submeshes.size() == 2);
    CHECK(l.mesh.submeshes[1].part == "lid");
    const MeshSubmesh& top = l.mesh.submeshes[1];
    for (std::uint32_t i = top.start; i < top.start + top.count; ++i)
        CHECK(l.mesh.positions[l.mesh.indices[i] * 3 + 1] == doctest::Approx(0.5f));
}

TEST_CASE("retopo: a dirty mesh is cleaned and reported") {
    Shape s;
    // Every triangle with vertices of its own, then a second copy of one face (both ways round), a face turned over,
    // and two triangles without area.
    Shape clean;
    clean.grid({-1, 0, -1}, {0, 0, 2}, {2, 0, 0}, 6, 6);
    for (std::size_t i = 0; i < clean.in.indices.size(); i += 3) {
        std::array<std::uint32_t, 3> v{};
        for (std::size_t k = 0; k < 3; ++k) {
            const float* p = &clean.in.positions[std::size_t(clean.in.indices[i + k]) * 3];
            v[k] = s.vertex(p[0], p[1], p[2]);
        }
        if (i == 30)
            s.triangle(v[0], v[2], v[1]);
        else
            s.triangle(v[0], v[1], v[2]);
    }
    s.triangle(0, 1, 2);
    s.triangle(2, 1, 0);
    s.triangle(0, 0, 1);
    const std::uint32_t a = s.vertex(3, 0, 0), b = s.vertex(4, 0, 0), c = s.vertex(5, 0, 0);
    s.triangle(a, b, c);
    const RetopoResult r = run(s.done(), faces_of(300));
    const Topology t = check_valid(r);
    CHECK(r.report.duplicateRemoved == 2);
    CHECK(r.report.degenerateRemoved == 2);
    CHECK(r.report.reoriented == 1);
    CHECK(r.report.boundaryLoopsIn == 1);
    CHECK(t.euler() == 1);
}

TEST_CASE("retopo: three faces on one edge are cut apart and said so") {
    Shape s;
    s.grid({0, 0, 0}, {0, 0, 1}, {1, 0, 0}, 1, 1);
    s.grid({0, 0, 0}, {0, 0, 1}, {0, 1, 0}, 1, 1);
    s.grid({0, 0, 0}, {0, 0, 1}, {-1, 0, 0}, 1, 1);
    const RetopoResult r = run(s.done(), faces_of(200));
    const Topology t = topology(r);
    CHECK(r.report.nonManifoldCut > 0);
    CHECK(r.report.nonManifoldEdges == 0);
    CHECK(!r.report.warnings.empty());
    CHECK(t.faces.size() == r.report.faces);
}

TEST_CASE("retopo: symmetry gives two halves that are each other's mirror") {
    RetopoOptions o = faces_of(900);
    o.symmetry = RetopoSymmetry::X;
    const RetopoResult r = run(torus(), o);
    const Topology t = check_valid(r);
    CHECK(t.borderEdges == 0);
    CHECK(t.euler() == 0);
    CHECK(near_count(r, 900));
    CHECK(r.report.maxDistance < 0.02);  // 0.0133
    std::set<std::array<float, 3>> points(t.points.begin(), t.points.end());
    std::size_t onPlane = 0, unmatched = 0;
    for (const auto& p : t.points) {
        if (p[0] == 0.0f) ++onPlane;
        if (p[0] != 0.0f && std::fabs(p[0]) < 1e-5f) ++unmatched;  // near the plane means on it
        if (!points.count({p[0] == 0.0f ? p[0] : -p[0], p[1], p[2]})) ++unmatched;
    }
    CHECK(onPlane > 8);
    CHECK(unmatched == 0);

    o.symmetryAt = 10.0;
    auto none = model_retopo(torus(), o);
    REQUIRE(!none);
    CHECK(none.error().message.rfind("/symmetry", 0) == 0);
}

TEST_CASE("retopo: triangles may stay when quads only are not asked for") {
    RetopoOptions o = faces_of(600);
    o.allQuads = false;
    const RetopoResult r = run(sphere(), o);
    const Topology t = check_valid(r);
    CHECK(t.euler() == 2);
    CHECK(r.report.quadShare > 0.98);     // 0.994
    CHECK(r.report.maxDistance < 0.016);  // 0.0107
    CHECK(near_count(r, 600));
}

TEST_CASE("retopo: a ridge on the mirror plane stays a hard edge") {
    const RetopoResult plain = run(roof(1.0f), faces_of(200));
    RetopoOptions o = faces_of(200);
    o.symmetry = RetopoSymmetry::X;
    const RetopoResult mirrored = run(roof(1.0f), o);
    check_valid(mirrored);
    CHECK(plain.report.hardEdgeLength == doctest::Approx(2.0));  // the ridge
    CHECK(mirrored.report.hardEdgeLength == doctest::Approx(2.0));
    CHECK(mirrored.report.hardEdgeKept > 0.999);
    // Each vertex of the ridge is there twice, with the normal of one slope each.
    std::size_t ridge = 0;
    for (std::size_t v = 0; v < mirrored.mesh.vertex_count(); ++v) {
        if (mirrored.mesh.positions[v * 3] != 0.0f || std::fabs(mirrored.mesh.positions[v * 3 + 1] - 1.0f) > 1e-5f)
            continue;
        ++ridge;
        CHECK(std::fabs(mirrored.mesh.normals[v * 3]) == doctest::Approx(0.7071).epsilon(0.01));
    }
    CHECK(ridge > 4);

    // A flat plate, and slopes that meet at less than keepHard, are not marked.
    for (const float drop : {0.0f, 0.15f}) {
        CAPTURE(drop);
        const RetopoResult flat = run(roof(drop), o);
        check_valid(flat);
        CHECK(flat.report.hardEdgeLength == 0);
    }
}

TEST_CASE("retopo: symmetry on a mesh whose sides differ says so, and does not ask for more faces") {
    RetopoOptions o = faces_of(900);
    o.symmetry = RetopoSymmetry::X;
    const RetopoResult r = run(torus(0.3f), o);
    bool said = false;
    for (const std::string& w : r.report.warnings) {
        CAPTURE(w);
        said = said || w.find("two sides of the input differ") != std::string::npos;
        CHECK(w.find("smaller than a face") == std::string::npos);  // the advice for a mesh that is not mirrored
    }
    CHECK(said);
}

TEST_CASE("retopo: a loose vertex far away changes nothing") {
    // A box far from the origin, its triangles not sharing vertices: welding has all the work to do.
    Shape indexed;
    add_box(indexed, {100, 100, 100}, 0.5f, 16);
    Shape apart;
    for (const std::uint32_t i : indexed.in.indices) {
        const float* p = &indexed.in.positions[std::size_t(i) * 3];
        apart.in.indices.push_back(apart.vertex(p[0], p[1], p[2]));
    }
    Shape stray = apart;
    stray.vertex(0, 0, 0);  // in no triangle
    const RetopoResult without = run(apart.done(), faces_of(600)), with = run(stray.done(), faces_of(600));
    check_valid(with);
    CHECK(with.mesh.positions == without.mesh.positions);
    CHECK(with.mesh.indices == without.mesh.indices);
    CHECK(retopo_report_json(with.report).dump() == retopo_report_json(without.report).dump());
}

TEST_CASE("retopo: the same input gives the same bytes") {
    const MeshData input = torus();
    const RetopoResult a = run(input, faces_of(500)), b = run(input, faces_of(500));
    CHECK(a.mesh.positions == b.mesh.positions);
    CHECK(a.mesh.normals == b.mesh.normals);
    CHECK(a.mesh.indices == b.mesh.indices);
    CHECK(a.quads == b.quads);
    CHECK(retopo_report_json(a.report).dump() == retopo_report_json(b.report).dump());
}

TEST_CASE("retopo: fewer faces than the constraints need is warned, not hidden") {
    const RetopoResult r = run(cylinder(), faces_of(4));
    check_valid(r);
    CHECK(r.report.faces > 5);
    CHECK(!r.report.warnings.empty());
}

TEST_CASE("retopo: a count too small for a shape gives more faces, not faces across it") {
    for (const int asked : {50, 100}) {
        CAPTURE(asked);
        const RetopoResult r = run(torus(), faces_of(asked));
        const Topology t = check_valid(r);
        CHECK(t.euler() == 0);
        CHECK(r.report.faces > std::size_t(asked));  // 144 and 188: a tube of radius 0.35 needs them
        CHECK(r.report.maxDistance < 0.14);          // 0.095 and 0.071, under half the tube's radius
        CHECK(!r.report.warnings.empty());
    }
    const RetopoResult r = run(sphere(), faces_of(50));
    check_valid(r);
    // 44: at this size one split or one collapse more is a tenth of the count, and float sin and cos differ by a bit
    // between platforms.
    CHECK(r.report.faces >= 30);
    CHECK(r.report.faces <= 75);
    CHECK(r.report.maxDistance < 0.21);  // 0.142
}

TEST_CASE("retopo: loose sharp edges of a slightly noisy surface are smoothed over, and said") {
    const RetopoResult r = run(noisy_sphere(0.02f), faces_of(1000));
    check_valid(r);
    CHECK(r.report.smoothedEdges > 0);  // 202
    CHECK(warns(r, "were smoothed over"));
    CHECK(near_count(r, 1000));
    // A clean mesh has none.
    CHECK(run(box(), faces_of(600)).report.smoothedEdges == 0);
    CHECK(run(cylinder(), faces_of(700)).report.smoothedEdges == 0);
}

TEST_CASE("retopo: a loose crease does not take the edges it hangs on with it") {
    // a box that is small for the faces asked for, with a dent whose creases end in the middle of its top
    for (const float dent : {0.15f, 0.2f}) {
        Shape s;
        add_box(s, {0, 0, 0}, 0.5f, 4);
        std::vector<float>& p = s.in.positions;
        for (std::size_t i = 0; i + 2 < p.size(); i += 3)
            if (p[i + 1] > 0.49f && std::abs(p[i] - 0.25f) < 0.01f && std::abs(p[i + 2] - 0.25f) < 0.01f)
                p[i + 1] -= dent;
        const MeshData input = s.done();
        const RetopoResult r = run(input, faces_of(100));
        CHECK(r.report.smoothedEdges > 0);                        // the creases of the dent
        CHECK(r.report.hardEdgeLength == doctest::Approx(12.0));  // the twelve edges of the box
        CHECK(r.report.hardEdgeKept == doctest::Approx(1.0));
        check_valid(r);
    }
}

TEST_CASE("retopo: noise read as hard edges is said, and keepHard lets it go") {
    const RetopoResult hard = run(noisy_sphere(0.15f), faces_of(1000));
    CHECK(hard.report.hardEdgeLength > 0);
    CHECK(hard.report.flippedFaces > 0);
    CHECK(warns(hard, "keepHard"));
    CHECK(topology(hard).badEdges == 0);
    const MeshData input = noisy_sphere(0.02f);

    RetopoOptions o = faces_of(1000);
    o.keepHard = 180;
    const RetopoResult soft = run(input, o);
    check_valid(soft);
    CHECK(near_count(soft, 1000));
}

TEST_CASE("retopo: the slivers of a meshed distance field are not read as hard edges") {
    // a ball with two arms, blended: smooth everywhere, so the default keepHard finds nothing to keep
    const MeshData input = meshed_sdf(
        0.03f, Json::array({sdf_shape("sdf_sphere", Json::object({{"radius", 0.5}})),
                            sdf_shape("sdf_capsule", Json::object({{"radius", 0.2},
                                                                   {"height", 1.2},
                                                                   {"smooth", 0.15},
                                                                   {"position", Json::array({0.3, 0.3, 0})},
                                                                   {"rotation", Json::array({0, 0, -50})}})),
                            sdf_shape("sdf_capsule", Json::object({{"radius", 0.2},
                                                                   {"height", 1.2},
                                                                   {"smooth", 0.15},
                                                                   {"position", Json::array({-0.3, 0.3, 0})},
                                                                   {"rotation", Json::array({0, 0, 50})}}))}));
    const RetopoResult r = run(input, faces_of(600));
    MESSAGE("input triangles " << r.report.inputTriangles << ", hard " << r.report.hardEdgeLength << ", max "
                               << r.report.maxDistance);
    check_valid(r);
    CHECK(near_count(r, 600));
    CHECK(r.report.hardEdgeLength < 0.2);
}

TEST_CASE("retopo: the real creases of a meshed distance field are kept") {
    // a box and a cylinder on it, not blended: the twelve box edges (4 * 1.8 = 7.2) stay, and of the two rims
    // (2 * 1.57), which the mesher cuts into two steps a voxel wide, what still is a line
    const MeshData input = meshed_sdf(
        0.014f, Json::array({sdf_shape("sdf_box", Json::object({{"size", Json::array({1.0, 0.2, 0.6})}})),
                             sdf_shape("sdf_cylinder", Json::object({{"radius", 0.25},
                                                                     {"height", 0.3},
                                                                     {"position", Json::array({0.1, 0.25, 0.02})}}))}));
    const RetopoResult r = run(input, faces_of(800));
    MESSAGE("input triangles " << r.report.inputTriangles << ", hard " << r.report.hardEdgeLength << ", max "
                               << r.report.maxDistance);
    check_valid(r);
    CHECK(r.report.hardEdgeLength > 7.0);
    CHECK(r.report.hardEdgeLength < 11.4);
    CHECK(r.report.hardEdgeKept > 0.95);
    CHECK(near_count(r, 800));
}

TEST_CASE("retopo: a dense mesh with slivers and a little noise is a smooth surface") {
    const MeshData input = jittered_sphere();
    const RetopoResult r = run(input, faces_of(600));
    MESSAGE("hard " << r.report.hardEdgeLength << ", max " << r.report.maxDistance);
    check_valid(r);
    CHECK(near_count(r, 600));
    CHECK(r.report.hardEdgeLength < 0.2);
    CHECK(run(input, faces_of(600)).mesh.positions == r.mesh.positions);
}

TEST_CASE("retopo: a crease with slivers beside it or on it stays a line") {
    // a box whose faces are full of slivers, its twelve edges exact
    Shape b;
    add_box(b, {0, 0, 0}, 0.5f, 24);
    std::uint32_t state = 4321;
    std::map<std::array<float, 3>, std::array<float, 3>> moved;
    for (std::size_t i = 0; i + 2 < b.in.positions.size(); i += 3) {
        float* p = &b.in.positions[i];
        int onFaces = 0;
        for (int k = 0; k < 3; ++k) onFaces += std::abs(p[k]) > 0.4999f;
        if (onFaces != 1) continue;
        for (int k = 0; k < 3; ++k) {
            state = state * 1664525u + 1013904223u;
            const float r = float(state >> 8) / float(1u << 24) - 0.5f;
            p[k] += (std::abs(p[k]) > 0.4999f ? 0.1f : 0.6f) * r / 24;  // off the face by 5 % of a cell
        }
    }
    const RetopoResult box24 = run(b.done(), faces_of(600));
    check_valid(box24);
    CHECK(box24.report.hardEdgeLength == doctest::Approx(12.0));
    CHECK(box24.report.hardEdgeKept == doctest::Approx(1.0));

    // a ridge of 60 degrees with a flat sliver on every piece of it: each step is 30, under keepHard
    const float drop = 0.57735027f;  // tan 30 degrees
    Shape s;
    s.grid({0, drop, -1}, {0, 0, 2}, {1, -drop, 0}, 8, 8);  // its first 9 vertices are the ridge
    const std::uint32_t low = std::uint32_t(s.in.positions.size() / 3);
    s.grid({-1, 0, -1}, {0, 0, 2}, {0.875f, 0.875f * drop, 0}, 8, 7);  // its last 9 are next to the ridge
    for (std::uint32_t i = 0; i < 8; ++i) {
        const std::uint32_t a = i, c = low + 7 * 9 + i;
        const std::uint32_t m = s.vertex(-0.002f, drop, -1 + 0.25f * (float(i) + 0.5f));
        s.triangle(a, a + 1, m);  // the sliver, flat
        s.triangle(c, c + 1, m);
        s.triangle(c, m, a);
        s.triangle(m, c + 1, a + 1);
    }
    const RetopoResult ridge = run(s.done(), faces_of(200));
    check_valid(ridge);
    CHECK(ridge.report.hardEdgeLength == doctest::Approx(2.0).epsilon(0.01));
    CHECK(ridge.report.hardEdgeKept == doctest::Approx(1.0));
}

TEST_CASE("retopo: the long thin walls of a low step stay between hard edges") {
    // a plate of 1 x 1 with a step of 2 cm across the middle: a face of the result is ten times higher than the step
    Shape s;
    s.grid({-0.5f, 0, -0.5f}, {0, 0, 1}, {0.5f, 0, 0}, 1, 1);
    s.grid({0, 0, -0.5f}, {0, 0, 1}, {0, 0.02f, 0}, 1, 1);
    s.grid({0, 0.02f, -0.5f}, {0, 0, 1}, {0.5f, 0, 0}, 1, 1);
    const RetopoResult r = run(s.done(), faces_of(25));
    MESSAGE("hard " << r.report.hardEdgeLength << ", faces " << r.report.faces);
    CHECK(r.report.hardEdgeLength == doctest::Approx(2.0).epsilon(0.01));
}

TEST_CASE("retopo: bad input is refused with the option at fault") {
    const MeshData input = box();
    auto starts = [&](const RetopoOptions& o, const char* pointer) {
        auto result = model_retopo(input, o);
        REQUIRE(!result);
        CHECK(result.error().message.rfind(pointer, 0) == 0);
        CHECK(!result.error().hint.empty());
    };
    starts(faces_of(1), "/faces");
    starts(faces_of(kRetopoMaxFaces + 1), "/faces");
    RetopoOptions o;
    o.keepHard = -1;
    starts(o, "/keepHard");
    o.keepHard = std::nan("");
    starts(o, "/keepHard");
    o = {};
    o.symmetryAt = INFINITY;
    starts(o, "/symmetryAt");
    CHECK(!model_retopo(MeshData{}));
    MeshData broken = input;
    broken.indices[0] = 100000;
    CHECK(!model_retopo(broken));
    broken = input;
    broken.positions[0] = std::nanf("");
    CHECK(!model_retopo(broken));
}
