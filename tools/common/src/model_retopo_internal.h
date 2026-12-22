// Private parts of fa/tooling/model_retopo.h: the double-precision helpers, the working triangle mesh, the
// closest-point tree and the three stages (preparation, fields, extraction). Everything is serial and ordered by index,
// so the results do not depend on the machine.
#pragma once

#include <array>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <utility>
#include <vector>

#include "fa/core/math.h"

namespace fa::retopo {

using P = DVec3;

inline P cross(const P& a, const P& b) { return {a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x}; }
inline double norm(const P& a) { return std::sqrt(a.x * a.x + a.y * a.y + a.z * a.z); }
inline double norm_sq(const P& a) { return a.x * a.x + a.y * a.y + a.z * a.z; }
inline P unit(const P& a, const P& fallback = P{}) {
    const double l = norm(a);
    return l > 1e-30 ? a * (1.0 / l) : fallback;
}
inline double axis_of(const P& a, int axis) { return axis == 0 ? a.x : axis == 1 ? a.y : a.z; }
inline void set_axis(P& a, int axis, double v) {
    if (axis == 0)
        a.x = v;
    else if (axis == 1)
        a.y = v;
    else
        a.z = v;
}
// A unit vector at a right angle to `n`, the same for the same `n`.
inline P any_tangent(const P& n) {
    const double ax = std::fabs(n.x), ay = std::fabs(n.y), az = std::fabs(n.z);
    const P axis = ax <= ay && ax <= az ? P{1, 0, 0} : (ay <= az ? P{0, 1, 0} : P{0, 0, 1});
    return unit(cross(n, axis), P{1, 0, 0});
}
inline std::uint64_t edge_key(std::uint32_t a, std::uint32_t b) {
    return a < b ? (std::uint64_t(a) << 32 | b) : (std::uint64_t(b) << 32 | a);
}

// Why an edge is a constraint (bits of a triangle side).
inline constexpr std::uint8_t kHardEdge = 1, kBorderEdge = 2, kRegionEdge = 4, kSeamEdge = 8;

// ---- the cleaned input ----------------------------------------------------------------------------------------------

struct Soup {
    std::vector<P> p;
    std::vector<std::array<std::uint32_t, 3>> t;
    std::vector<std::uint32_t> region;  // per triangle: the input submesh
};
struct CleanStats {
    std::size_t degenerate = 0, duplicate = 0, reoriented = 0, nonManifoldEdges = 0;
};
// Joins vertices closer than `eps` (to the one with the lowest index) and drops the vertices no triangle uses.
void weld(Soup& s, double eps);
// Removes triangles without area (a sliver is taken out by splitting the neighbour across its long side) and repeated
// faces.
void remove_bad_triangles(Soup& s, CleanStats& stats);
// Turns triangles so that neighbours agree (the majority of a connected piece decides).
void orient(Soup& s, CleanStats& stats);
// Splits vertices until every edge has at most two faces walking it in opposite directions and every vertex has one
// fan.
void make_manifold(Soup& s, CleanStats& stats);
// The part of the mesh with axis >= at; cut vertices lie exactly on the plane, vertices within `snap` of it are moved
// onto it.
Soup clip_half(const Soup& s, int axis, double at, double snap);

// ---- the working mesh -----------------------------------------------------------------------------------------------

struct Tri {
    std::array<std::uint32_t, 3> v{};
    std::array<std::uint8_t, 3> f{};  // constraint bits of the side from corner k to corner k + 1
    std::uint32_t region = 0;
    bool alive = true;
};

struct DMesh {
    std::vector<P> p;
    std::vector<P> n;                  // reference normal of each vertex, from the input surface
    std::vector<std::uint8_t> corner;  // pinned: never removed, never moved
    std::vector<Tri> t;
    std::vector<std::vector<std::uint32_t>> vt;  // the live triangles of each vertex
    int seamAxis = -1;                           // the mirror axis (0..2) when the mesh is one half, else -1
    std::size_t smoothedEdges = 0;               // hard edges of the input taken for noise (make_dmesh)

    void neighbors(std::uint32_t v, std::vector<std::uint32_t>& out) const;  // sorted, each once
    // The triangles with both a and b (at most two on a manifold), written to `out`; returns how many.
    int edge_tris(std::uint32_t a, std::uint32_t b, std::array<std::uint32_t, 4>& out) const;
    std::uint8_t edge_flags(std::uint32_t a, std::uint32_t b) const;
    void set_edge_flags(std::uint32_t a, std::uint32_t b, std::uint8_t flags);
    // 0 = free (may go anywhere on the surface), 1 = on a constraint line, 2 = corner (fixed).
    int kind(std::uint32_t v) const;
    P cross_of(std::uint32_t tri) const;  // unnormalised face normal
    void compute_normals();
};

// Builds the working mesh: constraint bits (hard: the faces differ by more than the angle with cosine `cosKeep`, and
// beside a sliver or a tiny triangle so does the surface round the edge),
// corners and normals. `seamAxis` >= 0: border edges lying on the plane axis = `at` are mirror seams. `h` is the size
// of a face of the result: hard edges that are short and loose next to it are dropped.
DMesh make_dmesh(const Soup& s, double cosKeep, int seamAxis, double at, double h);
// Splits the longest edges until none is longer than `maxEdge`; false when that would pass `maxTriangles` or when the
// command was cancelled.
bool subdivide(DMesh& m, double maxEdge, std::size_t maxTriangles);

// ---- closest points -------------------------------------------------------------------------------------------------

class ClosestTree {
public:
    void build_triangles(std::vector<std::array<P, 3>> triangles);
    void build_segments(const std::vector<std::array<P, 2>>& segments);
    struct Hit {
        double distSq = 0;
        std::int64_t item = -1;     // index in the list given to build, -1 = the tree is empty
        P point;                    // the closest point
        std::array<double, 3> w{};  // barycentric weights (triangles) or the two ends' weights (segments)
    };
    // The closest item. With `facing`, only triangles whose normal has a positive dot product with it; when there are
    // none, any triangle. Equal distances give the lowest index.
    Hit closest(const P& q, const P* facing = nullptr) const;
    // True when a triangle within `radius` of q has a normal with a positive dot product with `facing`.
    bool faces_like(const P& q, const P& facing, double radius) const;
    bool empty() const { return items_.empty(); }

private:
    struct Node {
        P lo, hi;
        std::uint32_t first = 0, count = 0, left = 0, right = 0;  // count > 0: leaf
    };
    void build();
    std::uint32_t build_range(std::uint32_t first, std::uint32_t count);
    // `any`: stop at the first item closer than best.distSq.
    void search(const P& q, const P* facing, Hit& best, bool any) const;
    std::vector<std::array<P, 3>> items_;
    std::vector<P> normals_;
    std::vector<std::uint32_t> order_;
    std::vector<Node> nodes_;
    bool segments_ = false;
};

// ---- fields ---------------------------------------------------------------------------------------------------------

struct Fields {
    std::vector<P> q;  // one of the four directions of the lattice, per vertex
    std::vector<P> o;  // the lattice point nearest the vertex
};
// `h` is the lattice spacing. Returns false when the command was cancelled.
bool solve_fields(const DMesh& m, double h, Fields& out);

// ---- extraction -----------------------------------------------------------------------------------------------------

struct PolyFace {
    std::array<std::uint32_t, 4> v{};
    int n = 3;
    std::uint32_t region = 0;
};
struct EdgeBits {
    std::uint64_t key = 0;
    std::uint8_t bits = 0;
};
// The most faces that are split into quads; a mesh whose constraints need more is left unsplit and marked `tooLarge`.
inline constexpr std::size_t kMaxSplitFaces = 250'000;

struct PolyMesh {
    bool tooLarge = false;
    std::vector<P> p;
    std::vector<P> n;  // reference normals
    std::vector<std::uint8_t> corner;
    std::vector<PolyFace> faces;
    std::vector<EdgeBits> features;  // sorted by key
    std::uint8_t edge_bits(std::uint32_t a, std::uint32_t b) const;
    P newell(const PolyFace& f) const;  // unnormalised face normal
    P center(const PolyFace& f) const;
};
// What vertices are put back on: the input surface and its constraint lines.
struct Reference {
    ClosestTree surface;
    ClosestTree lines;
};
// Collapses, flips and pairs the working mesh into faces. `m` is changed. Returns false when the command was cancelled.
bool extract(DMesh& m, const Fields& fields, const Reference& ref, double h, bool allQuads, PolyMesh& out);

}  // namespace fa::retopo
