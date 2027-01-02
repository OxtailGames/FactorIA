// The cluster hierarchy builder (mesh_clusters.h). The primitives are meshoptimizer's (meshlets, partitioning,
// simplification with locked vertices); the hierarchy, its errors and the check that keeps every cut closed are here.

#include "fa/core/features.h"
#include "fa/scene/mesh_clusters.h"

#include <meshoptimizer.h>

#include <algorithm>
#include <cmath>
#include <cstring>
#include <format>
#include <limits>
#include <utility>

#include "fa/core/det_math.h"
#include "fa/core/jobs.h"

namespace fa::clusters {
namespace {

constexpr float kTwoPi = 6.2831853071795864f;
constexpr int kTangentSteps = 4096;
constexpr float kMaxCoordinate = 1.0e7f;
constexpr float kMaxTexCoord = 32767.0f;
constexpr int kUvExponent = -16;
constexpr float kNormalWeight = 0.25f, kUvWeight = 0.25f, kColorWeight = 0.1f;
// A collapse that changes how the wind moves the surface costs more than one that changes its colour.
constexpr float kWindWeight = 0.5f;
// A simplification whose error is above this part of its group's size is tried again across the attribute seams, and
// that result is kept when its error is under this part of the first one's (simplify_group).
constexpr float kFoldedError = 0.1f, kFoldedGain = 0.25f;
// The same for the skin: the weights of a group's heaviest joints are attributes of its simplification.
constexpr float kSkinWeight = 0.5f;
constexpr std::size_t kSkinAttributes = 8;
// A skinned vertex is larger, so fewer clusters of it fit in a page: its groups are smaller.
constexpr std::uint32_t kSkinGroupClusters = 12, kMaxSkinGroupClusters = 16;
// How far (radians) a joint turns in the reference poses of a skinned mesh.
constexpr float kPoseAngle = 0.6f;

// ------------------------------------------------------------------------------------------------ closest distances

struct Point {
    double x = 0, y = 0, z = 0;
};
Point to_point(Vec3 v) { return {double(v.x), double(v.y), double(v.z)}; }
Point sub(Point a, Point b) { return {a.x - b.x, a.y - b.y, a.z - b.z}; }
Point add(Point a, Point b) { return {a.x + b.x, a.y + b.y, a.z + b.z}; }
Point mul(Point a, double s) { return {a.x * s, a.y * s, a.z * s}; }
double dot3(Point a, Point b) { return a.x * b.x + a.y * b.y + a.z * b.z; }

struct Triangle {
    Point a, b, c;
};

// The squared distance from p to the triangle (Ericson, Real-Time Collision Detection, 5.1.5).
double distance_sq(Point p, const Triangle& t) {
    const Point ab = sub(t.b, t.a), ac = sub(t.c, t.a), ap = sub(p, t.a);
    const double d1 = dot3(ab, ap), d2 = dot3(ac, ap);
    auto from = [&](Point q) { return dot3(sub(p, q), sub(p, q)); };
    if (d1 <= 0 && d2 <= 0) return from(t.a);
    const Point bp = sub(p, t.b);
    const double d3 = dot3(ab, bp), d4 = dot3(ac, bp);
    if (d3 >= 0 && d4 <= d3) return from(t.b);
    const double vc = d1 * d4 - d3 * d2;
    if (vc <= 0 && d1 >= 0 && d3 <= 0) return from(add(t.a, mul(ab, d1 / (d1 - d3))));
    const Point cp = sub(p, t.c);
    const double d5 = dot3(ab, cp), d6 = dot3(ac, cp);
    if (d6 >= 0 && d5 <= d6) return from(t.c);
    const double vb = d5 * d2 - d1 * d6;
    if (vb <= 0 && d2 >= 0 && d6 <= 0) return from(add(t.a, mul(ac, d2 / (d2 - d6))));
    const double va = d3 * d6 - d5 * d4;
    if (va <= 0 && d4 - d3 >= 0 && d5 - d6 >= 0)
        return from(add(t.b, mul(sub(t.c, t.b), (d4 - d3) / ((d4 - d3) + (d5 - d6)))));
    const double sum = va + vb + vc;
    if (!(sum > 0)) return std::min({from(t.a), from(t.b), from(t.c)});  // a triangle without area
    return from(add(t.a, add(mul(ab, vb / sum), mul(ac, vc / sum))));
}

// A tree of boxes over triangles, to find how far a point is from them.
class TriangleTree {
public:
    explicit TriangleTree(const std::vector<Triangle>& triangles) : triangles_(triangles) {
        order_.resize(triangles.size());
        for (std::size_t i = 0; i < order_.size(); ++i) order_[i] = std::uint32_t(i);
        nodes_.reserve(triangles.size());
        if (!triangles.empty()) split(0, std::uint32_t(triangles.size()));
    }

    // The squared distance to the nearest triangle; stops early once something within `enough` is found, since the
    // caller only looks for the farthest point.
    double nearest_sq(Point p, double enough) const {
        double best = std::numeric_limits<double>::max();
        std::uint32_t stack[64] = {};
        int depth = 0;
        if (!nodes_.empty()) stack[depth++] = 0;
        while (depth > 0) {
            const Node& n = nodes_[stack[--depth]];
            if (box_sq(p, n) >= best) continue;
            if (n.count > 0) {
                for (std::uint32_t i = n.first; i < n.first + n.count; ++i)
                    best = std::min(best, distance_sq(p, triangles_[order_[i]]));
                if (best <= enough) return best;
                continue;
            }
            const bool nearFirst = box_sq(p, nodes_[n.left]) <= box_sq(p, nodes_[n.right]);
            stack[depth++] = nearFirst ? n.right : n.left;
            stack[depth++] = nearFirst ? n.left : n.right;
        }
        return best;
    }

private:
    struct Node {
        Point lo, hi;
        std::uint32_t left = 0, right = 0, first = 0, count = 0;
    };

    static double box_sq(Point p, const Node& n) {
        const double dx = std::max({n.lo.x - p.x, 0.0, p.x - n.hi.x});
        const double dy = std::max({n.lo.y - p.y, 0.0, p.y - n.hi.y});
        const double dz = std::max({n.lo.z - p.z, 0.0, p.z - n.hi.z});
        return dx * dx + dy * dy + dz * dz;
    }

    std::uint32_t split(std::uint32_t first, std::uint32_t count) {
        const std::uint32_t index = std::uint32_t(nodes_.size());
        nodes_.emplace_back();
        Node node;
        node.lo = node.hi = triangles_[order_[first]].a;
        for (std::uint32_t i = first; i < first + count; ++i) {
            const Triangle& t = triangles_[order_[i]];
            for (const Point* q : {&t.a, &t.b, &t.c}) {
                node.lo = {std::min(node.lo.x, q->x), std::min(node.lo.y, q->y), std::min(node.lo.z, q->z)};
                node.hi = {std::max(node.hi.x, q->x), std::max(node.hi.y, q->y), std::max(node.hi.z, q->z)};
            }
        }
        if (count <= 4) {
            node.first = first;
            node.count = count;
        } else {
            const Point size = sub(node.hi, node.lo);
            const int axis = size.x >= size.y && size.x >= size.z ? 0 : size.y >= size.z ? 1 : 2;
            auto key = [&](std::uint32_t i) {
                const Triangle& t = triangles_[i];
                if (axis == 0) return t.a.x + t.b.x + t.c.x;
                if (axis == 1) return t.a.y + t.b.y + t.c.y;
                return t.a.z + t.b.z + t.c.z;
            };
            // A full order (the index breaks ties), so that every standard library makes the same tree.
            std::sort(order_.begin() + first, order_.begin() + first + count, [&](std::uint32_t l, std::uint32_t r) {
                const double kl = key(l), kr = key(r);
                return kl != kr ? kl < kr : l < r;
            });
            node.left = split(first, count / 2);
            node.right = split(first + count / 2, count - count / 2);
        }
        nodes_[index] = node;
        return index;
    }

    const std::vector<Triangle>& triangles_;
    std::vector<std::uint32_t> order_;
    std::vector<Node> nodes_;
};

// ------------------------------------------------------------------------------------------------------- the edges

struct Edge {
    std::uint64_t key = 0;  // the two position ids, the lower one first
    std::int32_t sign = 0;  // +1 along the key, -1 against it
};

// Every edge of the triangles (given as position ids), sorted: what is left after adding up the signs is the boundary.
std::vector<Edge> sorted_edges(const std::vector<std::uint32_t>& positionIds) {
    std::vector<Edge> edges;
    edges.reserve(positionIds.size());
    for (std::size_t i = 0; i + 2 < positionIds.size(); i += 3)
        for (int k = 0; k < 3; ++k) {
            const std::uint32_t a = positionIds[i + std::size_t(k)];
            const std::uint32_t b = positionIds[i + std::size_t((k + 1) % 3)];
            edges.push_back({std::uint64_t(std::min(a, b)) << 32 | std::max(a, b), a < b ? 1 : -1});
        }
    std::sort(edges.begin(), edges.end(), [](const Edge& l, const Edge& r) { return l.key < r.key; });
    return edges;
}

// Calls fn(low, high, signedSum, uses) for every edge of a sorted list.
template <class Fn>
void for_each_edge(const std::vector<Edge>& edges, Fn&& fn) {
    for (std::size_t i = 0; i < edges.size();) {
        std::size_t j = i;
        std::int64_t sum = 0;
        for (; j < edges.size() && edges[j].key == edges[i].key; ++j) sum += edges[j].sign;
        fn(std::uint32_t(edges[i].key >> 32), std::uint32_t(edges[i].key), sum, j - i);
        i = j;
    }
}

// ------------------------------------------------------------------------------------------------------- clusters

// A cluster before it has its place in the arrays of Built.
struct Piece {
    std::uint32_t part = 0;
    std::vector<std::uint32_t> vertices;  // into Built::vertices
    std::vector<std::uint8_t> triangles;
    Sphere bounds;
    std::array<std::int8_t, 3> coneAxis{};
    std::int8_t coneCutoff = 127;
};

struct Mesh {
    const std::vector<Vertex>& vertices;
    const std::vector<std::uint32_t>& positionIds;  // of every vertex
    float step = 0;
    float windReach = 0;  // how far the reference sway moves a vertex of weight 1; 0 without the wind stream
    const std::vector<Vec3>& pivots;  // of every joint of a skinned mesh, from the grid's origin
    // On the grid, from its origin: exact in float (20 bits times a power of two).
    Vec3 local(std::uint32_t v) const {
        const auto& q = vertices[v].position;
        return {float(q[0]) * step, float(q[1]) * step, float(q[2]) * step};
    }
};

// The distinct values of `indices`, sorted, and `indices` rewritten to point into them.
std::vector<std::uint32_t> compact(std::vector<std::uint32_t>& indices) {
    std::vector<std::uint32_t> used = indices;
    std::sort(used.begin(), used.end());
    used.erase(std::unique(used.begin(), used.end()), used.end());
    for (std::uint32_t& i : indices) i = std::uint32_t(std::lower_bound(used.begin(), used.end(), i) - used.begin());
    return used;
}

// Cuts triangles of one part (indices into the mesh's vertices) into clusters.
void clusterize(const Mesh& mesh, std::uint32_t part, std::vector<std::uint32_t> indices, std::vector<Piece>& out) {
    if (indices.empty()) return;
    const std::vector<std::uint32_t> used = compact(indices);
    std::vector<Vec3> positions(used.size());
    for (std::size_t i = 0; i < used.size(); ++i) positions[i] = mesh.local(used[i]);

    const std::size_t bound = meshopt_buildMeshletsBound(indices.size(), kMaxClusterVertices, kMaxClusterTriangles);
    std::vector<meshopt_Meshlet> meshlets(bound);
    std::vector<unsigned int> vertices(indices.size());
    std::vector<unsigned char> triangles(indices.size());
    const std::size_t count = meshopt_buildMeshlets(meshlets.data(), vertices.data(), triangles.data(), indices.data(),
                                                    indices.size(), &positions[0].x, positions.size(), sizeof(Vec3),
                                                    kMaxClusterVertices, kMaxClusterTriangles, 0.0f);
    for (std::size_t m = 0; m < count; ++m) {
        const meshopt_Meshlet& meshlet = meshlets[m];
        unsigned int* v = vertices.data() + meshlet.vertex_offset;
        unsigned char* t = triangles.data() + meshlet.triangle_offset;
        meshopt_optimizeMeshletLevel(v, meshlet.vertex_count, t, meshlet.triangle_count, 3);
        const meshopt_Bounds b =
            meshopt_computeMeshletBounds(v, t, meshlet.triangle_count, &positions[0].x, positions.size(), sizeof(Vec3));
        Piece piece;
        piece.part = part;
        piece.vertices.resize(meshlet.vertex_count);
        for (std::size_t i = 0; i < meshlet.vertex_count; ++i) piece.vertices[i] = used[v[i]];
        piece.triangles.assign(t, t + std::size_t(meshlet.triangle_count) * 3);
        piece.bounds = {{b.center[0], b.center[1], b.center[2]}, b.radius};
        piece.coneAxis = {b.cone_axis_s8[0], b.cone_axis_s8[1], b.cone_axis_s8[2]};
        piece.coneCutoff = b.cone_cutoff_s8;
        out.push_back(std::move(piece));
    }
}

// The smallest sphere around the middle of the spheres' box that holds them all.
Sphere enclose(const std::vector<Sphere>& spheres) {
    Sphere out;
    if (spheres.empty()) return out;
    Vec3 lo = spheres[0].center, hi = spheres[0].center;
    for (const Sphere& s : spheres) {
        lo = min(lo, s.center - Vec3(s.radius));
        hi = max(hi, s.center + Vec3(s.radius));
    }
    out.center = (lo + hi) * 0.5f;
    double radius = 0;
    for (const Sphere& s : spheres) {
        const Point d = sub(to_point(s.center), to_point(out.center));
        radius = std::max(radius, std::sqrt(dot3(d, d)) + double(s.radius));
    }
    // A little more than needed, so that the sphere still holds them after every rounding.
    out.radius = float(radius * 1.0001 + 1.0e-7);
    return out;
}

// ------------------------------------------------------------------------------------------------------- one group

struct GroupResult {
    bool simplified = false;
    bool refused = false;  // simplified, but it would have opened the surface
    std::vector<Piece> pieces;
    float error = 0;  // of this simplification alone
};

struct LevelContext {
    const Mesh& mesh;
    const Built& built;
    const std::vector<std::uint8_t>& locked;    // per position id: shared between two groups of this level
    const std::vector<std::uint8_t>& boundary;  // per position id: on the source's own boundary
};

// True when `after` has the same boundary as `before`, except where it moved along the mesh's own boundary without
// touching anything another group shares. That is what keeps every cut closed.
bool keeps_boundary(const LevelContext& ctx, const std::vector<std::uint32_t>& before,
                    const std::vector<std::uint32_t>& after) {
    std::vector<std::uint32_t> positions;
    positions.reserve(before.size() + after.size());
    for (const std::uint32_t v : before) positions.push_back(ctx.mesh.positionIds[v]);
    std::vector<Edge> edges = sorted_edges(positions);
    positions.clear();
    for (const std::uint32_t v : after) positions.push_back(ctx.mesh.positionIds[v]);
    std::vector<Edge> other = sorted_edges(positions);
    for (Edge& e : other) e.sign = -e.sign;
    edges.insert(edges.end(), other.begin(), other.end());
    std::sort(edges.begin(), edges.end(), [](const Edge& l, const Edge& r) { return l.key < r.key; });
    bool kept = true;
    for_each_edge(edges, [&](std::uint32_t a, std::uint32_t b, std::int64_t difference, std::size_t) {
        if (difference == 0 || a == b) return;
        if (!ctx.boundary[a] || !ctx.boundary[b] || (ctx.locked[a] && ctx.locked[b])) kept = false;
    });
    return kept;
}

// A point of a skinned vertex in a reference pose: every joint turns about its own place, neighbours in the list to
// opposite sides, about Z in pose 1 and about X in pose 2, so that the surface bends between them.
Vec3 bent(const Mesh& mesh, const Vertex& v, Vec3 p, int pose) {
    Vec3 out{0, 0, 0};
    float total = 0;
    for (std::size_t k = 0; k < 4; ++k) {
        if (v.weights[k] == 0) continue;
        const std::uint32_t joint = v.joints[k];
        const float side = ((pose == 1 ? joint : joint >> 1) & 1u) != 0 ? kPoseAngle : -kPoseAngle;
        float s = 0.0f, c = 1.0f;
        det::sin_cos(side, s, c);
        const Vec3 pivot = mesh.pivots[joint];
        const Vec3 d = p - pivot;
        const Vec3 turned = pose == 1 ? Vec3{d.x * c - d.y * s, d.x * s + d.y * c, d.z}
                                      : Vec3{d.x, d.y * c - d.z * s, d.y * s + d.z * c};
        const float weight = float(v.weights[k]) / 65535.0f;
        out += (pivot + turned) * weight;
        total += weight;
    }
    return total > 0 ? out : p;
}

// The vertex at rest (pose 0) or in one of two reference poses (1 and 2). The wind: the trunk leans, the branches swing by
// their phase and the leaves lift, each by its weight, as the three levels of the vertex stage do (fa_wind_offset). The
// skin: bent().
Vec3 posed(const Mesh& mesh, std::uint32_t v, int pose) {
    Vec3 p = mesh.local(v);
    if (pose == 0) return p;
    if (!mesh.pivots.empty()) p = bent(mesh, mesh.vertices[v], p, pose);
    const std::uint32_t w = mesh.vertices[v].color1;
    const auto weight = [w](int k) { return float((w >> (8 * k)) & 255u) / 255.0f; };
    const float trunk = weight(0) * mesh.windReach, branch = weight(1) * mesh.windReach * 0.4f,
                leaf = weight(2) * mesh.windReach * 0.1f;
    float s = 0.0f, c = 1.0f;
    det::sin_cos(weight(3) * 6.2831853f, s, c);  // the built file is the same on every platform
    if (pose == 1) return p + Vec3{trunk + branch * c, leaf, branch * s};
    return p + Vec3{leaf - branch * s, 0.0f, trunk + branch * c};
}

std::vector<Triangle> triangles_of(const Mesh& mesh, const std::vector<std::uint32_t>& indices, int pose) {
    std::vector<Triangle> out(indices.size() / 3);
    for (std::size_t i = 0; i < out.size(); ++i)
        out[i] = {to_point(posed(mesh, indices[i * 3], pose)), to_point(posed(mesh, indices[i * 3 + 1], pose)),
                  to_point(posed(mesh, indices[i * 3 + 2], pose))};
    return out;
}

// Raises `worst` (a squared distance) to that of the sample farthest from the tree.
void farthest(const TriangleTree& tree, Point sample, double& worst) {
    const double d = tree.nearest_sq(sample, worst);
    if (d > worst) worst = d;
}

// How far the two surfaces are from each other in one pose, in metres, measured at vertices, middles of edges and centres.
float deviation(const Mesh& mesh, const std::vector<std::uint32_t>& fine, const std::vector<std::uint32_t>& coarse,
                int pose) {
    const std::vector<Triangle> a = triangles_of(mesh, fine, pose), b = triangles_of(mesh, coarse, pose);
    const TriangleTree treeA(a), treeB(b);
    double worst = 0;
    std::vector<std::uint32_t> used = fine;
    std::sort(used.begin(), used.end());
    used.erase(std::unique(used.begin(), used.end()), used.end());
    for (const std::uint32_t v : used) farthest(treeB, to_point(posed(mesh, v, pose)), worst);
    for (const Triangle& t : a) farthest(treeB, mul(add(add(t.a, t.b), t.c), 1.0 / 3.0), worst);
    for (const Triangle& t : b) {
        farthest(treeA, mul(add(add(t.a, t.b), t.c), 1.0 / 3.0), worst);
        farthest(treeA, mul(add(t.a, t.b), 0.5), worst);
        farthest(treeA, mul(add(t.b, t.c), 0.5), worst);
        farthest(treeA, mul(add(t.c, t.a), 0.5), worst);
    }
    return float(std::sqrt(worst));
}

GroupResult simplify_group(const LevelContext& ctx, const std::vector<std::uint32_t>& members) {
    GroupResult result;
    std::vector<std::uint32_t> indices;  // into the mesh's vertices
    for (const std::uint32_t id : members) {
        const Cluster& c = ctx.built.clusters[id];
        const std::uint8_t* t = ctx.built.triangles.data() + std::size_t(c.firstTriangle) * 3;
        for (std::size_t i = 0; i < std::size_t(c.triangleCount) * 3; ++i)
            indices.push_back(std::uint32_t(ctx.built.vertex_of(c, t[i])));
    }
    const std::size_t triangles = indices.size() / 3;
    if (triangles < 2) return result;

    std::vector<std::uint32_t> local = indices;
    const std::vector<std::uint32_t> used = compact(local);
    const std::size_t count = used.size();
    std::vector<Vec3> positions(count);
    const std::uint32_t has = ctx.built.attributes;
    // The joints that move the group the most (the lower index on a tie).
    std::vector<std::uint32_t> heavy;
    if (has & kHasSkin) {
        std::vector<std::pair<std::uint32_t, std::uint32_t>> uses;  // joint, weight
        for (const std::uint32_t id : used) {
            const Vertex& v = ctx.mesh.vertices[id];
            for (std::size_t k = 0; k < 4; ++k)
                if (v.weights[k] != 0) uses.emplace_back(v.joints[k], v.weights[k]);
        }
        std::sort(uses.begin(), uses.end());
        std::vector<std::pair<std::uint64_t, std::uint32_t>> totals;  // total weight, joint
        for (const auto& [joint, weight] : uses) {
            if (totals.empty() || totals.back().second != joint) totals.emplace_back(0, joint);
            totals.back().first += weight;
        }
        std::sort(totals.begin(), totals.end(), [](const auto& l, const auto& r) {
            return l.first != r.first ? l.first > r.first : l.second < r.second;
        });
        for (std::size_t i = 0; i < totals.size() && i < kSkinAttributes; ++i) heavy.push_back(totals[i].second);
    }
    const std::size_t attributes = 3 + ((has & kHasUv0) ? 2u : 0u) + ((has & kHasColors) ? 3u : 0u) +
                                   ((has & kHasColors1) ? 4u : 0u) + heavy.size();
    std::vector<float> values(count * attributes);
    std::vector<float> weights(attributes);
    {
        std::size_t k = 0;
        for (int i = 0; i < 3; ++i) weights[k++] = kNormalWeight;
        if (has & kHasUv0)
            for (int i = 0; i < 2; ++i) weights[k++] = kUvWeight;
        if (has & kHasColors)
            for (int i = 0; i < 3; ++i) weights[k++] = kColorWeight;
        if (has & kHasColors1)
            for (int i = 0; i < 4; ++i) weights[k++] = kWindWeight;
        for (std::size_t i = 0; i < heavy.size(); ++i) weights[k++] = kSkinWeight;
    }
    std::vector<unsigned char> lock(count, 0);
    for (std::size_t i = 0; i < count; ++i) {
        const Vertex& v = ctx.mesh.vertices[used[i]];
        positions[i] = ctx.mesh.local(used[i]);
        float* a = values.data() + i * attributes;
        const Vec3 n = decode_normal(v.normal);
        *a++ = n.x;
        *a++ = n.y;
        *a++ = n.z;
        if (has & kHasUv0) {
            *a++ = float(v.uv0[0]) * ctx.built.grid.uvStep;
            *a++ = float(v.uv0[1]) * ctx.built.grid.uvStep;
        }
        if (has & kHasColors)
            for (int c = 0; c < 3; ++c) *a++ = float((v.color >> (8 * c)) & 255u) / 255.0f;
        if (has & kHasColors1)
            for (int c = 0; c < 4; ++c) *a++ = float((v.color1 >> (8 * c)) & 255u) / 255.0f;
        for (const std::uint32_t joint : heavy) {
            float sum = 0;
            for (std::size_t k = 0; k < 4; ++k)
                if (v.joints[k] == joint) sum += float(v.weights[k]) / 65535.0f;
            *a++ = sum;
        }
        if (ctx.locked[ctx.mesh.positionIds[used[i]]]) lock[i] = meshopt_SimplifyVertex_Lock;
    }

    std::vector<std::uint32_t> simplified(local.size());
    float quadric = 0;
    auto run = [&](unsigned int options) {
        simplified.resize(local.size());
        const std::size_t n =
            meshopt_simplifyWithAttributes(simplified.data(), local.data(), local.size(), &positions[0].x, count,
                                           sizeof(Vec3), values.data(), attributes * sizeof(float), weights.data(),
                                           attributes, lock.data(), (triangles / 2) * 3, 1.0e30f, options, &quadric);
        simplified.resize(n);
        for (std::uint32_t& i : simplified) i = used[i];
        // A triangle that ended with two corners in one place has no area: it goes.
        std::size_t kept = 0;
        for (std::size_t i = 0; i + 2 < simplified.size(); i += 3) {
            const std::uint32_t a = ctx.mesh.positionIds[simplified[i]];
            const std::uint32_t b = ctx.mesh.positionIds[simplified[i + 1]];
            const std::uint32_t c = ctx.mesh.positionIds[simplified[i + 2]];
            if (a == b || b == c || c == a) continue;
            for (std::size_t j = 0; j < 3; ++j) simplified[kept + j] = simplified[i + j];
            kept += 3;
        }
        simplified.resize(kept);
    };
    // Worth it only when a good part of the triangles went: otherwise the group waits for other neighbours.
    auto enough = [&] { return !simplified.empty() && simplified.size() / 3 <= triangles * 85 / 100; };
    auto one_part_each = [&] {
        for (std::size_t i = 0; i + 2 < simplified.size(); i += 3) {
            const std::uint32_t part = ctx.mesh.vertices[simplified[i]].part;
            if (ctx.mesh.vertices[simplified[i + 1]].part != part || ctx.mesh.vertices[simplified[i + 2]].part != part)
                return false;
        }
        return true;
    };

    run(meshopt_SimplifyErrorAbsolute);
    bool good = enough();
    if (good && !(one_part_each() && keeps_boundary(ctx, indices, simplified))) {
        good = false;
        result.refused = true;
    }
    // Seam corners that may not move (the pole of a sphere) can force the collapses elsewhere, until half of a closed
    // surface lies flat with no edge left open. Such a result is very far from its source for the group's size.
    Vec3 low = positions[0], high = positions[0];
    for (const Vec3& p : positions) {
        low = {std::min(low.x, p.x), std::min(low.y, p.y), std::min(low.z, p.z)};
        high = {std::max(high.x, p.x), std::max(high.y, p.y), std::max(high.z, p.z)};
    }
    const float size = std::max({high.x - low.x, high.y - low.y, high.z - low.z});
    const bool folded = good && quadric > size * kFoldedError;
    const std::vector<std::uint32_t> strict = folded ? simplified : std::vector<std::uint32_t>{};
    const float strictError = quadric;
    if (!good || folded) {
        // Meshes whose every edge is a seam (faceted shading, a shredded atlas) need collapses across seams. Material
        // borders and texture seams stay protected.
        std::vector<std::pair<std::uint32_t, std::uint32_t>> byPosition(count);
        for (std::size_t i = 0; i < count; ++i) byPosition[i] = {ctx.mesh.positionIds[used[i]], std::uint32_t(i)};
        std::sort(byPosition.begin(), byPosition.end());
        for (std::size_t i = 0, j = 0; i < count; i = j) {
            const Vertex& v = ctx.mesh.vertices[used[byPosition[i].second]];
            bool seam = false;
            for (j = i; j < count && byPosition[j].first == byPosition[i].first; ++j) {
                const Vertex& w = ctx.mesh.vertices[used[byPosition[j].second]];
                seam = seam || w.part != v.part || w.uv0 != v.uv0 || w.color1 != v.color1 || w.joints != v.joints ||
                       w.weights != v.weights;
            }
            if (seam)
                for (std::size_t k = i; k < j; ++k) lock[byPosition[k].second] |= meshopt_SimplifyVertex_Protect;
        }
        run(meshopt_SimplifyErrorAbsolute | meshopt_SimplifyPermissive);
        good = enough();
        if (good && !(one_part_each() && keeps_boundary(ctx, indices, simplified))) {
            good = false;
            result.refused = true;
        }
        if (folded && !(good && quadric < strictError * kFoldedGain)) {
            simplified = strict;
            quadric = strictError;
            good = true;
        }
    }
    if (!good) return result;
    result.refused = false;
    result.simplified = true;
    result.error = std::max(quadric, deviation(ctx.mesh, indices, simplified, 0));
    // A simplified group counts the sway and the bend: what is flat at rest may not be in the wind or in a pose.
    if (has & (kHasColors1 | kHasSkin))
        for (int pose = 1; pose <= 2; ++pose)
            result.error = std::max(result.error, deviation(ctx.mesh, indices, simplified, pose));

    std::vector<std::uint32_t> parts;
    for (std::size_t i = 0; i < simplified.size(); i += 3) parts.push_back(ctx.mesh.vertices[simplified[i]].part);
    std::vector<std::uint32_t> distinct = parts;
    std::sort(distinct.begin(), distinct.end());
    distinct.erase(std::unique(distinct.begin(), distinct.end()), distinct.end());
    for (const std::uint32_t part : distinct) {
        std::vector<std::uint32_t> mine;
        for (std::size_t i = 0; i < parts.size(); ++i)
            if (parts[i] == part)
                mine.insert(mine.end(), simplified.begin() + std::ptrdiff_t(i * 3),
                            simplified.begin() + std::ptrdiff_t(i * 3 + 3));
        clusterize(ctx.mesh, part, std::move(mine), result.pieces);
    }
    return result;
}

// ------------------------------------------------------------------------------------------------------- the levels

void add_piece(Built& built, Piece&& piece, std::int32_t group) {
    Cluster c;
    c.part = piece.part;
    c.group = group;
    c.bounds = piece.bounds;
    c.bounds.center += built.grid.origin;
    c.coneAxis = piece.coneAxis;
    c.coneCutoff = piece.coneCutoff;
    c.firstVertex = std::uint32_t(built.clusterVertices.size());
    c.vertexCount = std::uint32_t(piece.vertices.size());
    c.firstTriangle = std::uint32_t(built.triangles.size() / 3);
    c.triangleCount = std::uint32_t(piece.triangles.size() / 3);
    built.clusterVertices.insert(built.clusterVertices.end(), piece.vertices.begin(), piece.vertices.end());
    built.triangles.insert(built.triangles.end(), piece.triangles.begin(), piece.triangles.end());
    if (built.attributes & kHasColors1)
        for (const std::uint32_t v : piece.vertices)
            for (int k = 0; k < 3; ++k)
                c.wind = std::max(c.wind, std::uint8_t((built.vertices[v].color1 >> (8 * k)) & 255u));
    built.clusters.push_back(c);
}

bool cancelled(const BuildOptions& options) { return options.cancel && options.cancel->load(); }

Error cancelled_error() { return {"the cluster build was cancelled", "Run it again; nothing was written."}; }

Result<void> build_levels(Built& built, const Mesh& mesh, const std::vector<Vec3>& positions,
                          const std::vector<std::uint8_t>& boundary, const BuildOptions& options) {
    std::vector<std::uint32_t> pool(built.clusters.size());
    for (std::size_t i = 0; i < pool.size(); ++i) pool[i] = std::uint32_t(i);
    std::vector<std::uint8_t> locked(positions.size(), 0);
    std::vector<std::int32_t> owner(positions.size(), -1);

    while (pool.size() > 1) {
        if (cancelled(options)) return cancelled_error();
        std::vector<unsigned int> clusterPositions, clusterCounts;
        for (const std::uint32_t id : pool) {
            const Cluster& c = built.clusters[id];
            for (std::size_t i = 0; i < c.vertexCount; ++i)
                clusterPositions.push_back(mesh.positionIds[built.vertex_of(c, i)]);
            clusterCounts.push_back(c.vertexCount);
        }
        std::vector<unsigned int> group(pool.size());
        const std::uint32_t aim = (built.attributes & kHasSkin) ? kSkinGroupClusters : kGroupClusters;
        const std::uint32_t most = (built.attributes & kHasSkin) ? kMaxSkinGroupClusters : kMaxGroupClusters;
        const std::size_t groups = meshopt_partitionClusters(group.data(), clusterPositions.data(),
                                                             clusterPositions.size(), clusterCounts.data(), pool.size(),
                                                             &positions[0].x, positions.size(), sizeof(Vec3), aim);
        std::vector<std::vector<std::uint32_t>> members(groups);
        for (std::size_t i = 0; i < pool.size(); ++i) members[group[i]].push_back(pool[i]);
        // The partitioner promises at most a third more than asked for; a page needs the limit to hold whatever it does.
        const std::size_t made = members.size();
        for (std::size_t g = 0; g < made; ++g)
            while (members[g].size() > most) {
                members.emplace_back(members[g].end() - std::ptrdiff_t(aim), members[g].end());
                members[g].resize(members[g].size() - aim);
            }

        // A position two groups of this level share must not move: the groups are simplified apart.
        std::fill(locked.begin(), locked.end(), std::uint8_t(0));
        std::fill(owner.begin(), owner.end(), -1);
        for (std::size_t g = 0; g < members.size(); ++g)
            for (const std::uint32_t id : members[g]) {
                const Cluster& c = built.clusters[id];
                for (std::size_t i = 0; i < c.vertexCount; ++i) {
                    const std::uint32_t p = mesh.positionIds[built.vertex_of(c, i)];
                    if (owner[p] < 0)
                        owner[p] = std::int32_t(g);
                    else if (owner[p] != std::int32_t(g))
                        locked[p] = 1;
                }
            }

        const LevelContext ctx{mesh, built, locked, boundary};
        std::vector<GroupResult> results(members.size());
        auto done = jobs::parallel_for("clusters.simplify", members.size(), 1, [&](const jobs::Chunk& chunk) {
            for (std::size_t g = chunk.begin; g < chunk.end; ++g)
                if (!cancelled(options)) results[g] = simplify_group(ctx, members[g]);
        });
        if (!done) return done.error();
        if (cancelled(options)) return cancelled_error();

        std::vector<std::uint32_t> next;
        bool progress = false;
        for (std::size_t g = 0; g < members.size(); ++g) {
            GroupResult& r = results[g];
            if (r.refused) ++built.refusedGroups;
            if (!r.simplified) {
                next.insert(next.end(), members[g].begin(), members[g].end());
                continue;
            }
            progress = true;
            Group out;
            std::vector<Sphere> spheres;
            float below = 0;
            for (const std::uint32_t id : members[g]) {
                const Cluster& c = built.clusters[id];
                if (c.group < 0) {
                    spheres.push_back(c.bounds);
                } else {
                    const Group& child = built.groups[std::size_t(c.group)];
                    spheres.push_back(child.sphere);
                    below = std::max(below, child.error);
                    out.level = std::max(out.level, child.level);
                }
            }
            for (const Piece& p : r.pieces) spheres.push_back({p.bounds.center + built.grid.origin, p.bounds.radius});
            out.sphere = enclose(spheres);
            // What the children were off by, plus what this step added: a bound of the distance to the source.
            out.error = std::nextafter(below + r.error, std::numeric_limits<float>::max());
            ++out.level;
            const std::int32_t index = std::int32_t(built.groups.size());
            built.groups.push_back(out);
            for (const std::uint32_t id : members[g]) built.clusters[id].parent = index;
            for (Piece& p : r.pieces) {
                next.push_back(std::uint32_t(built.clusters.size()));
                add_piece(built, std::move(p), index);
            }
        }
        pool = std::move(next);
        if (!progress) break;
    }

    built.rootClusters = std::uint32_t(pool.size());
    built.coarsestTriangles = 0;
    for (const std::uint32_t id : pool) built.coarsestTriangles += built.clusters[id].triangleCount;
    built.levels = 1;
    for (const Group& g : built.groups) built.levels = std::max(built.levels, g.level + 1);
    return {};
}

// ------------------------------------------------------------------------------------------------------- the input

Result<void> check_skin(const Source& s) {
    if (s.joints.empty() && s.weights.empty()) return {};
    const std::size_t n = s.positions.size();
    if (s.joints.size() != n || s.weights.size() != n)
        return Error{std::format("joints and weights have {} and {} entries for {} positions", s.joints.size(),
                                 s.weights.size(), n),
                     "A skinned mesh has one of each per position."};
    if (s.jointCount == 0 || s.jointCount > kMaxMeshJoints)
        return Error{std::format("a skinned mesh of {} joints", s.jointCount),
                     std::format("Its skins have from 1 to {} joints together.", kMaxMeshJoints)};
    if (!s.pivots.empty() && s.pivots.size() != s.jointCount)
        return Error{std::format("{} pivots for {} joints", s.pivots.size(), s.jointCount),
                     "Give one per joint, or none."};
    for (std::size_t i = 0; i < s.pivots.size(); ++i) {
        const Vec3 p = s.pivots[i];
        if (!(std::fabs(p.x) <= kMaxCoordinate && std::fabs(p.y) <= kMaxCoordinate && std::fabs(p.z) <= kMaxCoordinate))
            return Error{std::format("joint {} is not at a finite place in the bind pose", i),
                         "Fix the model's inverse bind matrices in the tool that made it."};
    }
    for (std::size_t i = 0; i < n; ++i) {
        std::uint32_t sum = 0;
        for (std::size_t k = 0; k < 4; ++k) {
            sum += s.weights[i][k];
            if (s.weights[i][k] != 0 && s.joints[i][k] >= s.jointCount)
                return Error{std::format("joints[{}] names joint {} of {}", i, s.joints[i][k], s.jointCount),
                             "The model file is damaged: export it again."};
        }
        if (sum != 0 && sum != 65535)
            return Error{std::format("the weights of vertex {} add up to {}, not 65535", i, sum),
                         "Normalise the weights."};
    }
    return {};
}

Result<void> check(const Source& s) {
    const std::size_t n = s.positions.size();
    auto sized = [&](std::size_t size, const char* what) -> Result<void> {
        if (size == 0 || size == n) return {};
        return Error{std::format("{} has {} entries for {} positions", what, size, n),
                     "Give one per position, or none."};
    };
    if (s.indices.size() % 3 != 0)
        return Error{std::format("{} indices are not whole triangles", s.indices.size()), "Give three per triangle."};
    if (s.indices.size() / 3 > kMaxSourceTriangles || n > kMaxSourceTriangles * 3)
        return Error{std::format("{} triangles and {} vertices are too many to cluster", s.indices.size() / 3, n),
                     std::format("Split the model: the limit is {} triangles.", kMaxSourceTriangles)};
    for (const Result<void>& r :
         {sized(s.normals.size(), "normals"), sized(s.tangents.size(), "tangents"), sized(s.uv0.size(), "uv0"),
          sized(s.uv1.size(), "uv1"), sized(s.colors.size(), "colors"), sized(s.colors1.size(), "colors1")})
        if (!r) return r;
    for (std::size_t i = 0; i < s.indices.size(); ++i)
        if (s.indices[i] >= n)
            return Error{std::format("indices[{}] is {}, past the {} positions", i, s.indices[i], n),
                         "The model file is damaged: export it again."};
    for (std::size_t i = 0; i < n; ++i) {
        const Vec3 p = s.positions[i];
        // Written so that a NaN fails too.
        if (!(std::fabs(p.x) <= kMaxCoordinate && std::fabs(p.y) <= kMaxCoordinate && std::fabs(p.z) <= kMaxCoordinate))
            return Error{std::format("positions[{}] is not a finite point within 10,000 km", i),
                         "Fix the model in the tool that made it."};
    }
    auto finite = [](float a) { return std::fabs(a) <= 1.0e30f; };
    for (std::size_t i = 0; i < s.normals.size(); ++i)
        if (!(finite(s.normals[i].x) && finite(s.normals[i].y) && finite(s.normals[i].z)))
            return Error{std::format("normals[{}] is not finite", i), "Export the model with recomputed normals."};
    for (std::size_t i = 0; i < s.tangents.size(); ++i)
        if (!(finite(s.tangents[i].x) && finite(s.tangents[i].y) && finite(s.tangents[i].z) && finite(s.tangents[i].w)))
            return Error{std::format("tangents[{}] is not finite", i), "Export the model without tangents."};
    for (const auto* uv : {&s.uv0, &s.uv1})
        for (std::size_t i = 0; i < uv->size(); ++i)
            if (!(finite((*uv)[i].x) && finite((*uv)[i].y)))
                return Error{std::format("texture coordinate {} is not finite", i), "Unwrap the model again."};
    std::size_t at = 0;
    for (std::size_t p = 0; p < s.parts.size(); ++p) {
        const SourcePart& part = s.parts[p];
        if (part.firstIndex != at || part.indexCount % 3 != 0 || part.indexCount > s.indices.size() - at)
            return Error{std::format("part {} does not follow the one before it in whole triangles", p),
                         "Parts cover the indices in order."};
        at += part.indexCount;
    }
    if (!s.parts.empty() && at != s.indices.size())
        return Error{std::format("the parts cover {} of {} indices", at, s.indices.size()),
                     "Parts cover the indices in order."};
    return check_skin(s);
}

std::vector<Vec3> smooth_normals(const Source& s) {
    std::vector<Vec3> normals(s.positions.size());
    for (std::size_t i = 0; i + 2 < s.indices.size(); i += 3) {
        const Vec3 a = s.positions[s.indices[i]], b = s.positions[s.indices[i + 1]], c = s.positions[s.indices[i + 2]];
        const Vec3 face = cross(b - a, c - a);
        for (std::size_t k = 0; k < 3; ++k) normals[s.indices[i + k]] += face;
    }
    return normals;
}

std::int32_t on_grid(float value, float origin, float step) {
    const double q = std::floor((double(value) - double(origin)) / double(step) + 0.5);
    return std::int32_t(std::clamp(q, 0.0, 2147483000.0));
}

std::array<std::int32_t, 2> uv_on_grid(Vec2 uv, float step, std::uint32_t& clamped) {
    if (std::fabs(uv.x) > kMaxTexCoord || std::fabs(uv.y) > kMaxTexCoord) ++clamped;
    auto one = [&](float v) {
        return std::int32_t(std::floor(double(std::clamp(v, -kMaxTexCoord, kMaxTexCoord)) / double(step) + 0.5));
    };
    return {one(uv.x), one(uv.y)};
}

float sign_of(float v) { return v < 0 ? -1.0f : 1.0f; }

// Two directions perpendicular to a unit normal (Duff et al., Building an Orthonormal Basis, Revisited).
void basis(Vec3 n, Vec3& b1, Vec3& b2) {
    const float sign = sign_of(n.z);
    const float a = -1.0f / (sign + n.z);
    const float b = n.x * n.y * a;
    b1 = {1.0f + sign * n.x * n.x * a, sign * b, -sign * n.x};
    b2 = {b, sign + n.y * n.y * a, -n.y};
}

}  // namespace

std::array<std::int16_t, 2> encode_normal(Vec3 n) {
    const float sum = std::fabs(n.x) + std::fabs(n.y) + std::fabs(n.z);
    float x = 0, y = 0;
    if (sum > 0) {
        x = n.x / sum;
        y = n.y / sum;
        if (n.z < 0) {
            const float fx = (1.0f - std::fabs(y)) * sign_of(x);
            y = (1.0f - std::fabs(x)) * sign_of(y);
            x = fx;
        }
    }
    auto snorm = [](float v) { return std::int16_t(std::floor(std::clamp(v, -1.0f, 1.0f) * 2047.0f + 0.5f)); };
    return {snorm(x), snorm(y)};
}

Vec3 decode_normal(const std::array<std::int16_t, 2>& packed) {
    float x = std::clamp(float(packed[0]) / 2047.0f, -1.0f, 1.0f);
    float y = std::clamp(float(packed[1]) / 2047.0f, -1.0f, 1.0f);
    const float z = 1.0f - std::fabs(x) - std::fabs(y);
    if (z < 0) {
        const float fx = (1.0f - std::fabs(y)) * sign_of(x);
        y = (1.0f - std::fabs(x)) * sign_of(y);
        x = fx;
    }
    return normalize(Vec3{x, y, z});
}

std::int16_t encode_tangent(Vec3 normal, Vec4 tangent) {
    Vec3 b1, b2;
    basis(normal, b1, b2);
    const Vec3 t{tangent.x, tangent.y, tangent.z};
    const float angle = det::atan2(dot(t, b2), dot(t, b1));
    const int step = int(std::floor(angle / kTwoPi * float(kTangentSteps) + 0.5f)) & (kTangentSteps - 1);
    return std::int16_t(step * 2 + (tangent.w < 0 ? 1 : 0));
}

Vec4 decode_tangent(Vec3 normal, std::int16_t packed) {
    Vec3 b1, b2;
    basis(normal, b1, b2);
    const float angle = float((packed >> 1) & (kTangentSteps - 1)) * (kTwoPi / float(kTangentSteps));
    const Vec3 t = b1 * det::cos(angle) + b2 * det::sin(angle);
    return {t.x, t.y, t.z, (packed & 1) ? -1.0f : 1.0f};
}

Vec3 decode_position(const Quantisation& grid, const std::array<std::int32_t, 3>& q) {
    return {grid.origin.x + float(q[0]) * grid.step, grid.origin.y + float(q[1]) * grid.step,
            grid.origin.z + float(q[2]) * grid.step};
}

Quantisation choose_grid(Vec3 boundsMin, Vec3 boundsMax) {
    const Vec3 size = boundsMax - boundsMin;
    const double extent = std::max({double(size.x), double(size.y), double(size.z), 0.0});
    // The smallest exponent e with 2^e * steps >= extent.
    auto exponent = [&](double steps) {
        int e = 0;
        const double m = std::frexp(extent / steps, &e);
        return m == 0.5 ? e - 1 : e;
    };
    int e = -20;
    if (extent > 0) {
        e = exponent(65535.0);
        if (e > -10) e = std::max(-10, exponent(1048575.0));
        e = std::max(e, -24);
    }
    Quantisation grid;
    grid.step = std::ldexp(1.0f, e);
    grid.uvStep = std::ldexp(1.0f, kUvExponent);
    const double step = double(grid.step);
    grid.origin = {float(std::floor(double(boundsMin.x) / step) * step),
                   float(std::floor(double(boundsMin.y) / step) * step),
                   float(std::floor(double(boundsMin.z) / step) * step)};
    return grid;
}

std::vector<std::uint32_t> choose_clusters(const std::vector<Cluster>& clusters, const std::vector<Group>& groups,
                                           const View& view, float pixelError) {
    auto small_enough = [&](std::int32_t index) {
        if (index < 0 || std::size_t(index) >= groups.size()) return true;
        const Group& g = groups[std::size_t(index)];
        const Point d = sub(to_point(g.sphere.center), to_point(view.eye));
        const double distance = std::max(std::sqrt(dot3(d, d)) - double(g.sphere.radius), double(view.nearDistance));
        return double(g.error) * double(view.pixelsPerUnit) <= double(pixelError) * distance;
    };
    std::vector<std::uint32_t> cut;
    for (std::size_t i = 0; i < clusters.size(); ++i) {
        const Cluster& c = clusters[i];
        if (small_enough(c.group) && (c.parent < 0 || !small_enough(c.parent))) cut.push_back(std::uint32_t(i));
    }
    return cut;
}

Result<Built> build(const Source& source, const BuildOptions& options) {
    if (!feature_on(player_features(), Feature::Mesh3D))
        return feature_unavailable_error("a mesh made of clusters", Feature::Mesh3D, "the 3D meshes");
    if (auto ok = check(source); !ok) return ok.error();
    if (cancelled(options)) return cancelled_error();
    Built built;
    built.attributes = (source.tangents.empty() ? 0u : kHasTangents) | (source.uv0.empty() ? 0u : kHasUv0) |
                       (source.uv1.empty() ? 0u : kHasUv1) | (source.colors.empty() ? 0u : kHasColors) |
                       (source.colors1.empty() ? 0u : kHasColors1) | (source.joints.empty() ? 0u : kHasSkin);
    if (built.attributes & kHasSkin) built.joints = source.jointCount;
    built.parts = source.parts;
    if (built.parts.empty()) {
        SourcePart all;
        all.indexCount = std::uint32_t(source.indices.size());
        built.parts.push_back(all);
    }
    if (!source.indices.empty()) {
        built.boundsMin = built.boundsMax = source.positions[source.indices[0]];
        for (const std::uint32_t i : source.indices) {
            built.boundsMin = min(built.boundsMin, source.positions[i]);
            built.boundsMax = max(built.boundsMax, source.positions[i]);
        }
    }
    built.grid = choose_grid(built.boundsMin, built.boundsMax);

    // One vertex per source vertex and part, on the grid, then the equal ones merged.
    std::vector<std::uint32_t> corners(source.indices.size());
    std::vector<Vertex> records;
    {
        const std::vector<Vec3> made = source.normals.empty() ? smooth_normals(source) : std::vector<Vec3>{};
        const std::vector<Vec3>& normals = source.normals.empty() ? made : source.normals;
        std::vector<std::uint32_t> stamp(source.positions.size(), 0), record(source.positions.size(), 0);
        for (std::size_t p = 0; p < built.parts.size(); ++p) {
            const SourcePart& part = built.parts[p];
            for (std::size_t i = part.firstIndex; i < std::size_t(part.firstIndex) + part.indexCount; ++i) {
                const std::uint32_t v = source.indices[i];
                if (stamp[v] != std::uint32_t(p) + 1) {
                    stamp[v] = std::uint32_t(p) + 1;
                    record[v] = std::uint32_t(records.size());
                    Vertex out;
                    const Vec3 at = source.positions[v];
                    out.position = {on_grid(at.x, built.grid.origin.x, built.grid.step),
                                    on_grid(at.y, built.grid.origin.y, built.grid.step),
                                    on_grid(at.z, built.grid.origin.z, built.grid.step)};
                    Vec3 n = normalize(normals[v]);
                    if (length_sq(n) == 0) n = {0, 1, 0};
                    out.normal = encode_normal(n);
                    if (built.attributes & kHasTangents)
                        out.tangent = encode_tangent(decode_normal(out.normal), source.tangents[v]);
                    if (built.attributes & kHasUv0)
                        out.uv0 = uv_on_grid(source.uv0[v], built.grid.uvStep, built.clampedUvs);
                    if (built.attributes & kHasUv1)
                        out.uv1 = uv_on_grid(source.uv1[v], built.grid.uvStep, built.clampedUvs);
                    if (built.attributes & kHasColors) out.color = source.colors[v];
                    if (built.attributes & kHasColors1) out.color1 = source.colors1[v];
                    if (built.attributes & kHasSkin)
                        for (std::size_t k = 0; k < 4; ++k) {
                            // A weight of 0 names no joint, so that equal vertices are equal as bytes.
                            out.weights[k] = source.weights[v][k];
                            out.joints[k] = out.weights[k] != 0 ? source.joints[v][k] : std::uint16_t(0);
                        }
                    out.part = std::uint32_t(p);
                    records.push_back(out);
                }
                corners[i] = record[v];
            }
        }
    }
    if (records.empty()) return Error{"the mesh has no triangles", "Cluster a model that has some."};
    {
        std::vector<unsigned int> remap(records.size());
        const std::size_t unique = meshopt_generateVertexRemap(remap.data(), nullptr, records.size(), records.data(),
                                                               records.size(), sizeof(Vertex));
        built.vertices.resize(unique);
        for (std::size_t i = 0; i < records.size(); ++i) built.vertices[remap[i]] = records[i];
        for (std::uint32_t& c : corners) c = remap[c];
    }
    std::vector<std::uint32_t> positionIds(built.vertices.size());
    std::vector<Vec3> positions;
    {
        std::vector<std::array<std::int32_t, 3>> at(built.vertices.size());
        for (std::size_t i = 0; i < at.size(); ++i) at[i] = built.vertices[i].position;
        std::vector<unsigned int> remap(at.size());
        const std::size_t unique =
            meshopt_generateVertexRemap(remap.data(), nullptr, at.size(), at.data(), at.size(), sizeof(at[0]));
        positions.resize(unique);
        const float step = built.grid.step;
        for (std::size_t i = 0; i < at.size(); ++i) {
            positionIds[i] = remap[i];
            positions[remap[i]] = {float(at[i][0]) * step, float(at[i][1]) * step, float(at[i][2]) * step};
        }
    }

    // The triangles that have an area, part by part.
    std::vector<std::vector<std::uint32_t>> partIndices(built.parts.size());
    std::vector<std::uint32_t> keptPositions;
    std::uint64_t first = 0;
    for (std::size_t p = 0; p < built.parts.size(); ++p) {
        SourcePart& part = built.parts[p];
        for (std::size_t i = part.firstIndex; i + 2 < std::size_t(part.firstIndex) + part.indexCount; i += 3) {
            const std::uint32_t a = positionIds[corners[i]], b = positionIds[corners[i + 1]],
                                c = positionIds[corners[i + 2]];
            if (a == b || b == c || c == a) {
                ++built.droppedTriangles;
                continue;
            }
            for (std::size_t k = 0; k < 3; ++k) {
                partIndices[p].push_back(corners[i + k]);
                keptPositions.push_back(positionIds[corners[i + k]]);
            }
        }
        part.firstIndex = std::uint32_t(first);
        part.indexCount = std::uint32_t(partIndices[p].size());
        first += part.indexCount;
    }
    built.sourceTriangles = keptPositions.size() / 3;
    if (keptPositions.empty())
        return Error{"every triangle of the mesh has two corners in one place",
                     std::format("The grid step here is {} m: check the model's scale.", built.grid.step)};

    std::vector<std::uint8_t> boundary(positions.size(), 0);
    for_each_edge(sorted_edges(keptPositions),
                  [&](std::uint32_t a, std::uint32_t b, std::int64_t sum, std::size_t uses) {
                      if (sum != 0 || uses == 1) boundary[a] = boundary[b] = 1;
                  });
    keptPositions = {};

    // The reference sway of a model with wind weights: a tenth of its largest side.
    float windReach = 0;
    if (built.attributes & kHasColors1) {
        Vec3 lo = positions[0], hi = positions[0];
        for (const Vec3& p : positions) lo = min(lo, p), hi = max(hi, p);
        const Vec3 size = hi - lo;
        windReach = 0.1f * std::max({size.x, size.y, size.z});
    }
    std::vector<Vec3> pivots;  // from the grid's origin, as Mesh::local
    if (built.attributes & kHasSkin) {
        const Vec3 middle = (built.boundsMin + built.boundsMax) * 0.5f;
        for (std::size_t j = 0; j < built.joints; ++j)
            pivots.push_back((source.pivots.empty() ? middle : source.pivots[j]) - built.grid.origin);
    }
    const Mesh mesh{built.vertices, positionIds, built.grid.step, windReach, pivots};
    std::vector<std::vector<Piece>> pieces(built.parts.size());
    if (auto done = jobs::parallel_for("clusters.cut", built.parts.size(), 1,
                                       [&](const jobs::Chunk& chunk) {
                                           for (std::size_t p = chunk.begin; p < chunk.end; ++p)
                                               clusterize(mesh, std::uint32_t(p), std::move(partIndices[p]), pieces[p]);
                                       });
        !done)
        return done.error();
    for (auto& list : pieces)
        for (Piece& piece : list) add_piece(built, std::move(piece), -1);
    pieces = {};
    if (auto done = build_levels(built, mesh, positions, boundary, options); !done) return done.error();
    return built;
}

}  // namespace fa::clusters
