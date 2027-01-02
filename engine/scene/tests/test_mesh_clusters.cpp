// M129.2: meshes cut into clusters. Every cut of the hierarchy is one surface, whatever the view; errors and spheres
// only grow upwards; the distance to the source stays under the stated error; the same input gives the same bytes.

#include <doctest.h>

#include <algorithm>
#include <bit>
#include <chrono>
#include <cmath>
#include <cstddef>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <limits>
#include <map>
#include <set>

#include "fa/core/det_math.h"
#include "fa/core/hash.h"
#include "fa/core/jobs.h"
#include "mesh_cluster_shapes.h"

using namespace fa;
using namespace fa::clusters;
using namespace fa::cluster_shapes;

namespace {

using Position = std::array<std::int32_t, 3>;

std::uint32_t position_id(std::map<Position, std::uint32_t>& ids, const Position& p) {
    return ids.emplace(p, std::uint32_t(ids.size())).first->second;
}

struct EdgeCount {
    int sum = 0;   // +1 and -1 by direction
    int uses = 0;  // triangles on the edge
};
using Edges = std::map<std::pair<std::uint32_t, std::uint32_t>, EdgeCount>;

Edges edges_of(const Built& b, const std::vector<std::uint32_t>& list, std::map<Position, std::uint32_t>& ids) {
    Edges edges;
    for (const std::uint32_t id : list) {
        const Cluster& c = b.clusters[id];
        for (std::size_t t = 0; t < c.triangleCount; ++t) {
            std::uint32_t p[3] = {};
            for (std::size_t k = 0; k < 3; ++k)
                p[k] =
                    position_id(ids, b.vertices[b.vertex_of(c, b.triangles[(c.firstTriangle + t) * 3 + k])].position);
            for (std::size_t k = 0; k < 3; ++k) {
                const std::uint32_t u = p[k], v = p[(k + 1) % 3];
                EdgeCount& e = edges[{std::min(u, v), std::max(u, v)}];
                e.sum += u < v ? 1 : -1;
                ++e.uses;
            }
        }
    }
    return edges;
}

std::vector<std::uint32_t> source_clusters(const Built& b) {
    std::vector<std::uint32_t> list;
    for (std::size_t i = 0; i < b.clusters.size(); ++i)
        if (b.clusters[i].group < 0) list.push_back(std::uint32_t(i));
    return list;
}

// The positions on an open or unbalanced edge of the source.
std::set<std::uint32_t> source_boundary(const Built& b, std::map<Position, std::uint32_t>& ids) {
    std::set<std::uint32_t> boundary;
    for (const auto& [edge, count] : edges_of(b, source_clusters(b), ids))
        if (count.sum != 0 || count.uses == 1) {
            boundary.insert(edge.first);
            boundary.insert(edge.second);
        }
    return boundary;
}

// The number of edges a cut leaves open (or unbalanced) away from the source's own boundary.
int cracks(const Built& b, const std::vector<std::uint32_t>& cut, std::map<Position, std::uint32_t>& ids,
           const std::set<std::uint32_t>& boundary) {
    int bad = 0;
    for (const auto& [edge, count] : edges_of(b, cut, ids))
        if ((count.sum != 0 || count.uses == 1) && !(boundary.count(edge.first) && boundary.count(edge.second))) ++bad;
    return bad;
}

std::vector<View> viewpoints(const Built& b) {
    const Vec3 middle = (b.boundsMin + b.boundsMax) * 0.5f;
    const float size = std::max(length(b.boundsMax - b.boundsMin), 0.001f);
    std::vector<View> views;
    for (int i = 0; i < 20; ++i) {
        // Directions spread over the sphere, and distances from inside the mesh to far away.
        const float y = 1.0f - 2.0f * (float(i) + 0.5f) / 20.0f;
        const float r = std::sqrt(std::max(0.0f, 1.0f - y * y));
        const float a = 2.39996f * float(i);
        const Vec3 direction{r * det::cos(a), y, r * det::sin(a)};
        const float away = size * (i % 4 == 0 ? 0.1f : i % 4 == 1 ? 0.6f : i % 4 == 2 ? 2.0f : 12.0f);
        views.push_back({middle + direction * away, 900.0f, 0.01f});
    }
    return views;
}

// 50 pixel errors from nothing to more than the whole mesh.
std::vector<float> pixel_errors() {
    std::vector<float> list{0.0f};
    float e = 0.01f;
    for (int i = 1; i < 50; ++i, e *= 1.3f) list.push_back(e);
    return list;
}

void check_hierarchy(const Built& b) {
    for (const Cluster& c : b.clusters) {
        CHECK(c.triangleCount >= 1);
        CHECK(c.triangleCount <= kMaxClusterTriangles);
        CHECK(c.vertexCount <= kMaxClusterVertices);
        for (std::size_t i = 0; i < c.vertexCount; ++i) REQUIRE(b.vertices[b.vertex_of(c, i)].part == c.part);
        for (std::size_t i = 0; i < std::size_t(c.triangleCount) * 3; ++i)
            REQUIRE(b.triangles[std::size_t(c.firstTriangle) * 3 + i] < c.vertexCount);
        if (c.parent < 0 || c.group < 0) continue;
        const Group& own = b.groups[std::size_t(c.group)];
        const Group& up = b.groups[std::size_t(c.parent)];
        CHECK(up.error >= own.error);
        CHECK(up.level > own.level);
        CHECK(distance(up.sphere.center, own.sphere.center) + own.sphere.radius <= up.sphere.radius);
    }
    std::vector<std::size_t> children(b.groups.size(), 0);
    for (const Cluster& c : b.clusters)
        if (c.parent >= 0) ++children[std::size_t(c.parent)];
    for (const std::size_t n : children) {
        CHECK(n >= 1);
        CHECK(n <= kMaxGroupClusters);
    }
}

// Every cut of 50 pixel errors and 20 viewpoints is closed where the source was; returns how many mix levels.
int check_cuts(const Built& b) {
    std::map<Position, std::uint32_t> ids;
    const std::set<std::uint32_t> boundary = source_boundary(b, ids);
    std::set<std::vector<std::uint32_t>> seen;
    int mixed = 0;
    for (const View& view : viewpoints(b))
        for (const float e : pixel_errors()) {
            std::vector<std::uint32_t> cut = choose_clusters(b.clusters, b.groups, view, e);
            REQUIRE(!cut.empty());
            if (!seen.insert(cut).second) continue;
            std::set<std::uint32_t> levels;
            for (const std::uint32_t id : cut)
                levels.insert(b.clusters[id].group < 0 ? 0 : b.groups[std::size_t(b.clusters[id].group)].level);
            if (levels.size() > 1) ++mixed;
            REQUIRE(cracks(b, cut, ids, boundary) == 0);
        }
    // The extremes: the source itself, and the roots.
    std::vector<std::uint32_t> roots;
    for (std::size_t i = 0; i < b.clusters.size(); ++i)
        if (b.clusters[i].parent < 0) roots.push_back(std::uint32_t(i));
    CHECK(cracks(b, roots, ids, boundary) == 0);
    CHECK(choose_clusters(b.clusters, b.groups, {Vec3{1e6f, 0, 0}, 900.0f, 0.01f}, 1e9f) == roots);
    CHECK(choose_clusters(b.clusters, b.groups, {Vec3{}, 900.0f, 0.01f}, 0.0f) == source_clusters(b));
    return mixed;
}

double point_triangle(Vec3 p, Vec3 a, Vec3 b, Vec3 c) {
    const Vec3 n = cross(b - a, c - a);
    const float area = length_sq(n);
    if (area > 0) {
        const float inside0 = dot(cross(b - a, p - a), n), inside1 = dot(cross(c - b, p - b), n),
                    inside2 = dot(cross(a - c, p - c), n);
        if (inside0 >= 0 && inside1 >= 0 && inside2 >= 0) return std::fabs(dot(p - a, n)) / std::sqrt(area);
    }
    auto segment = [&](Vec3 u, Vec3 v) {
        const Vec3 d = v - u;
        const float l = length_sq(d);
        const float t = l > 0 ? std::clamp(dot(p - u, d) / l, 0.0f, 1.0f) : 0.0f;
        return distance(p, u + d * t);
    };
    return std::min({segment(a, b), segment(b, c), segment(c, a)});
}

// The farthest a source vertex (one in `every`) is from the cut's surface.
double measured_error(const Built& b, const std::vector<std::uint32_t>& cut, std::size_t every) {
    std::vector<Vec3> corners;
    for (const std::uint32_t id : cut) {
        const Cluster& c = b.clusters[id];
        for (std::size_t i = 0; i < std::size_t(c.triangleCount) * 3; ++i)
            corners.push_back(decode_position(
                b.grid, b.vertices[b.vertex_of(c, b.triangles[std::size_t(c.firstTriangle) * 3 + i])].position));
    }
    double worst = 0;
    for (std::size_t v = 0; v < b.vertices.size(); v += every) {
        const Vec3 p = decode_position(b.grid, b.vertices[v].position);
        double best = 1e30;
        for (std::size_t t = 0; t < corners.size() && best > worst; t += 3)
            best = std::min(best, point_triangle(p, corners[t], corners[t + 1], corners[t + 2]));
        worst = std::max(worst, best);
    }
    return worst;
}

// The stated error covers the distance, within one grid step and 10 % (it is measured at vertices, edges and centres).
void check_distance(const Built& b) {
    for (const float pixels : {0.5f, 4.0f, 40.0f}) {
        const View view{(b.boundsMin + b.boundsMax) * 0.5f + Vec3{0, 0, 3.0f * length(b.boundsMax - b.boundsMin)},
                        900.0f, 0.01f};
        const std::vector<std::uint32_t> cut = choose_clusters(b.clusters, b.groups, view, pixels);
        double stated = 0;
        for (const std::uint32_t id : cut)
            if (b.clusters[id].group >= 0)
                stated = std::max(stated, double(b.groups[std::size_t(b.clusters[id].group)].error));
        const double measured = measured_error(b, cut, std::max<std::size_t>(1, b.vertices.size() / 1500));
        INFO("pixels ", pixels, " stated ", stated, " measured ", measured, " clusters ", cut.size());
        CHECK(measured <= stated * 1.1 + double(b.grid.step));
    }
}

std::string digest(const Built& b) {
    std::string bytes;
    auto put = [&](const void* data, std::size_t size) { bytes.append(static_cast<const char*>(data), size); };
    for (const Vertex& v : b.vertices) put(&v, offsetof(Vertex, color1));
    if (b.attributes & kHasColors1)
        for (const Vertex& v : b.vertices) put(&v.color1, sizeof v.color1);
    put(b.clusterVertices.data(), b.clusterVertices.size() * sizeof(std::uint32_t));
    put(b.triangles.data(), b.triangles.size());
    for (const Cluster& c : b.clusters) {
        const std::int32_t links[4] = {std::int32_t(c.part), c.group, c.parent, std::int32_t(c.triangleCount)};
        put(links, sizeof links);
        put(&c.bounds, sizeof c.bounds);
    }
    for (const Group& g : b.groups) {
        put(&g.sphere, sizeof g.sphere);
        put(&g.error, sizeof g.error);
    }
    put(&b.grid, sizeof b.grid);
    return sha256_hex(bytes).substr(0, 16);
}

Built built_of(const Source& s) {
    auto r = build(s);
    if (!r.ok()) FAIL(r.error().message);
    return std::move(*r);
}

void check_all(const Built& b) {
    check_hierarchy(b);
    CHECK(check_cuts(b) > 0);
    check_distance(b);
}

}  // namespace

TEST_CASE("mesh clusters: a sphere cuts closed at every error and reduces to a few triangles") {
    const Built b = built_of(sphere(120, 160));
    check_all(b);
    CHECK(b.coarsestTriangles * 50 <= b.sourceTriangles);  // under 2 %
    CHECK(b.levels >= 5);
    CHECK(b.droppedTriangles > 0);  // the slivers at the poles have two corners in one place
}

// The corners at a pole may not move: the collapses went elsewhere until half of the sphere lay flat, still closed.
TEST_CASE("mesh clusters: a sphere with a repeated texture keeps its surface at every level") {
    Source s = sphere(96, 192);
    for (Vec2& uv : s.uv0) uv = {uv.x * 4.0f, uv.y * 2.0f};
    s.tangents.clear();
    const Built b = built_of(s);
    const auto area = [&](bool roots) {
        double sum = 0;
        for (const Cluster& c : b.clusters) {
            if (roots ? c.parent >= 0 : c.group >= 0) continue;
            const auto at = [&](std::size_t i) {
                return decode_position(
                    b.grid, b.vertices[b.vertex_of(c, b.triangles[std::size_t(c.firstTriangle) * 3 + i])].position);
            };
            for (std::size_t t = 0; t < std::size_t(c.triangleCount) * 3; t += 3)
                sum += 0.5 * double(length(cross(at(t + 1) - at(t), at(t + 2) - at(t))));
        }
        return sum;
    };
    CHECK(area(true) > area(false) * 0.85);
}

TEST_CASE("mesh clusters: a noisy terrain keeps its border while it simplifies") {
    const Built b = built_of(terrain(140, 0.4f));
    check_all(b);
    CHECK(b.coarsestTriangles * 10 <= b.sourceTriangles);
}

TEST_CASE("mesh clusters: an open sheet with a hole opens nowhere else") { check_all(built_of(sheet(90))); }

// M129.4c1c: clusters of a mesh the wind moves. A vertex of a coarser level is a vertex of the source with its weights, so
// two levels that meet move their border the same way, and the error of a group counts the sway.
TEST_CASE("mesh clusters: wind weights stay with their vertices and count in the error") {
    Source still = sheet(90);
    Source windy = still;
    for (const Vec3& p : windy.positions) windy.colors1.push_back(windy_weights(p));
    const Built a = built_of(still), b = built_of(windy);
    CHECK((a.attributes & kHasColors1) == 0);
    CHECK((b.attributes & kHasColors1) != 0);
    check_all(b);
    for (const Cluster& c : a.clusters) CHECK(c.wind == 0);
    float step = b.grid.step;
    std::uint8_t most = 0;
    for (const Cluster& c : b.clusters) {
        std::uint8_t wind = 0;
        for (std::size_t i = 0; i < c.vertexCount; ++i) {
            const Vertex& v = b.vertices[b.vertex_of(c, i)];
            const Vec3 p = b.grid.origin +
                           Vec3{float(v.position[0]) * step, float(v.position[1]) * step, float(v.position[2]) * step};
            REQUIRE(v.color1 == windy_weights(p));
            for (int k = 0; k < 3; ++k) wind = std::max(wind, std::uint8_t((v.color1 >> (8 * k)) & 255u));
        }
        CHECK(int(c.wind) == int(wind));
        most = std::max(most, wind);
    }
    CHECK(int(most) == 255);
    // The sheet is flat at rest: only the sway can make a simplified group differ from the source.
    float stillError = 0, windyError = 0;
    for (const Group& g : a.groups) stillError = std::max(stillError, g.error);
    for (const Group& g : b.groups) windyError = std::max(windyError, g.error);
    CHECK(windyError > 0.05f);
    CHECK(windyError > stillError * 4.0f);
}

// The mesh in a pose: the upper joint of arm() turned a quarter about its own place, every vertex by its own weights. The
// positions are replaced by the bits of the posed floats, so the checks of cracks read the surface as it is drawn.
Built bent_arm(const Built& b) {
    Built posed = b;
    for (Vertex& v : posed.vertices) {
        const Vec3 p = decode_position(b.grid, v.position);
        Vec3 at{0, 0, 0};
        for (std::size_t k = 0; k < 4; ++k) {
            const float weight = float(v.weights[k]) / 65535.0f;
            if (v.joints[k] == 1) {
                const Vec3 d = p - Vec3{0, 2, 0};
                at += (Vec3{0, 2, 0} + Vec3{-d.y, d.x, d.z}) * weight;
            } else {
                at += p * weight;
            }
        }
        v.position = {std::bit_cast<std::int32_t>(at.x), std::bit_cast<std::int32_t>(at.y),
                      std::bit_cast<std::int32_t>(at.z)};
    }
    return posed;
}

// M129.4c2: a skinned mesh is cut from its bind pose. A vertex of a coarser level is a vertex of the source with its joints
// and weights, so the two sides of a border between levels move together.
TEST_CASE("mesh clusters: a bent arm has no crack between levels") {
    const Built b = built_of(arm(160, 64));
    CHECK((b.attributes & kHasSkin) != 0);
    CHECK(b.joints == 2);
    CHECK(b.levels > 3);
    check_hierarchy(b);
    check_cuts(b);
    const Built posed = bent_arm(b);
    std::map<Position, std::uint32_t> ids;
    const std::set<std::uint32_t> boundary = source_boundary(posed, ids);
    std::set<std::vector<std::uint32_t>> seen;
    int mixed = 0;
    for (const View& view : viewpoints(b))
        for (const float e : pixel_errors()) {
            const std::vector<std::uint32_t> cut = choose_clusters(b.clusters, b.groups, view, e);
            if (!seen.insert(cut).second) continue;
            std::set<std::uint32_t> levels;
            for (const std::uint32_t id : cut)
                levels.insert(b.clusters[id].group < 0 ? 0 : b.groups[std::size_t(b.clusters[id].group)].level);
            if (levels.size() > 1) ++mixed;
            REQUIRE(cracks(posed, cut, ids, boundary) == 0);
        }
    CHECK(mixed > 0);
}

// A sheet is flat at rest: only its joints can make a simplified group differ from the source, and the error says so.
TEST_CASE("mesh clusters: the error of a skinned group counts how it bends") {
    Source still = sheet(90);
    Source skinned = still;
    skinned.jointCount = 2;
    skinned.pivots = {{2, 0, 4.5f}, {7, 0, 4.5f}};
    for (const Vec3& p : skinned.positions) {
        const auto high = std::uint16_t(std::fmin(std::fmax((p.x - 3.0f) / 3.0f, 0.0f), 1.0f) * 65535.0f + 0.5f);
        skinned.joints.push_back({0, 1, 0, 0});
        skinned.weights.push_back({std::uint16_t(65535 - high), high, 0, 0});
    }
    const Built a = built_of(still), b = built_of(skinned);
    CHECK((a.attributes & kHasSkin) == 0);
    check_all(b);
    float stillError = 0, skinError = 0;
    for (const Group& g : a.groups) stillError = std::max(stillError, g.error);
    for (const Group& g : b.groups) skinError = std::max(skinError, g.error);
    CHECK(skinError > 0.05f);
    CHECK(skinError > stillError * 4.0f);
}

TEST_CASE("mesh clusters: texture seams and three materials never share a cluster") {
    const Built b = built_of(torus(150, 60));
    check_all(b);
    CHECK(b.parts.size() == 3);
    CHECK(b.coarsestTriangles * 10 <= b.sourceTriangles);
}

TEST_CASE("mesh clusters: a scan with fins, duplicate and degenerate triangles gives a sound result") {
    const Built b = built_of(scan(90));
    check_hierarchy(b);
    check_cuts(b);
    check_distance(b);
}

TEST_CASE("mesh clusters: a mesh of 100,000 triangles reaches under 2 % at its coarsest level") {
    const Built b = built_of(sphere(230, 220));
    CHECK(b.sourceTriangles > 100000);
    CHECK(b.coarsestTriangles * 50 <= b.sourceTriangles);
    check_hierarchy(b);
}

TEST_CASE("mesh clusters: the same input gives the same bytes on any number of threads") {
    const Source s = torus(120, 48);
    if (jobs::running()) jobs::stop();
    REQUIRE(jobs::start(jobs::Settings::inline_jobs()).ok());
    const std::string alone = digest(built_of(s));
    if (jobs::running()) jobs::stop();
    REQUIRE(jobs::start(jobs::Settings::threads(8)).ok());
    const std::string eight = digest(built_of(s));
    const std::string again = digest(built_of(s));
    if (jobs::running()) jobs::stop();
    CHECK(alone == eight);
    CHECK(eight == again);
    // The source is made with the engine's own sines: another platform that builds other bytes fails here. A change of
    // the builder that means to change them raises kBuilderVersion with this.
    CHECK(alone == "52e2275bd314fc3d");
}

TEST_CASE("mesh clusters: hostile input is refused with the place, or gives a sound result") {
    Source s = sheet(12);
    SUBCASE("a NaN position") {
        s.positions[3].y = std::nanf("");
        const auto r = build(s);
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("positions[3]") != std::string::npos);
    }
    SUBCASE("an index past the end") {
        s.indices[4] = 100000;
        const auto r = build(s);
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("indices[4]") != std::string::npos);
    }
    SUBCASE("a skin that does not fit its mesh") {
        const auto refused = [](const Source& bad) {
            const auto r = build(bad);
            REQUIRE_FALSE(r.ok());
            CHECK_FALSE(r.error().hint.empty());
            return r.error().message;
        };
        Source skinned = arm(8, 8);
        skinned.joints[3] = {0, 9, 0, 0};
        skinned.weights[3] = {1, 65534, 0, 0};
        CHECK(refused(skinned).find("joints[3] names joint 9 of 2") != std::string::npos);
        skinned = arm(8, 8);
        skinned.weights[5] = {100, 100, 0, 0};
        CHECK(refused(skinned).find("vertex 5") != std::string::npos);
        skinned = arm(8, 8);
        skinned.weights.pop_back();
        CHECK(refused(skinned).find("joints and weights") != std::string::npos);
        skinned = arm(8, 8);
        skinned.jointCount = 0;
        CHECK(refused(skinned).find("0 joints") != std::string::npos);
        skinned = arm(8, 8);
        skinned.pivots[1].y = std::nanf("");
        CHECK(refused(skinned).find("joint 1") != std::string::npos);
    }
    SUBCASE("parts that do not cover the indices") {
        s.parts = {{"a", 0, false, false, 0, 3}};
        CHECK_FALSE(build(s).ok());
    }
    SUBCASE("an attribute of the wrong length") {
        s.normals.resize(2);
        CHECK_FALSE(build(s).ok());
    }
    SUBCASE("nothing but points") {
        for (Vec3& p : s.positions) p = {1, 2, 3};
        const auto r = build(s);
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("two corners") != std::string::npos);
    }
    SUBCASE("no triangles") {
        s.indices.clear();
        s.parts.clear();
        CHECK_FALSE(build(s).ok());
    }
    SUBCASE("cancelled") {
        const std::atomic<bool> cancel{true};
        const auto r = build(s, {&cancel});
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("cancelled") != std::string::npos);
    }
    SUBCASE("every triangle twice, both ways") {
        const std::size_t n = s.indices.size();
        for (std::size_t i = 0; i < n; i += 3) {
            s.indices.push_back(s.indices[i]);
            s.indices.push_back(s.indices[i + 2]);
            s.indices.push_back(s.indices[i + 1]);
        }
        s.parts.clear();
        const Built b = built_of(s);
        check_hierarchy(b);
    }
}

// By hand: FA_CLUSTER_MEASURE=<thousands of triangles> prints what a build costs.
TEST_CASE("mesh clusters: measure") {
    const char* wanted = std::getenv("FA_CLUSTER_MEASURE");
    if (!wanted) return;
    const int side = int(std::sqrt(double(std::atoi(wanted)) * 500.0));
    for (const bool noisy : {false, true}) {
        const Source s = noisy ? terrain(side, 0.4f) : sphere(side, side);
        if (jobs::running()) jobs::stop();
        REQUIRE(jobs::start(jobs::Settings::automatic()).ok());
        const auto start = std::chrono::steady_clock::now();
        const Built b = built_of(s);
        const double seconds = std::chrono::duration<double>(std::chrono::steady_clock::now() - start).count();
        if (jobs::running()) jobs::stop();
        std::printf("%s: %llu triangles, %.2f s, %zu clusters, %u levels, %llu coarsest, %u roots, %u refused\n",
                    noisy ? "terrain" : "sphere", static_cast<unsigned long long>(b.sourceTriangles), seconds,
                    b.clusters.size(), b.levels, static_cast<unsigned long long>(b.coarsestTriangles), b.rootClusters,
                    b.refusedGroups);
    }
}
