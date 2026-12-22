// The `hidden` UV method: cuts where the seams are seen least, and flattens the pieces itself (no xatlas).
//
// Per part, on the surface with its points welded:
//   1. two triangles are joined across an edge when they walk it in opposite directions (the two sides of a doubled surface are
//      told apart by their normals and stay separate), and every edge gets a price: its length times how much of it can be seen
//      (model_uv_visibility.cpp), less on a fold (an inner corner least) and on a face that looks down;
//   2. a piece is opened into a disk along cheap edges, the points where the surface closes on itself (corners) are joined to
//      the opening by cheapest paths, and the disk is laid flat: quads in a grid become a rectangle, a surface that unfolds is
//      unfolded, anything else is solved as a least squares conformal map (conjugate gradient on doubles, a fixed iteration count);
//   3. a piece that is flipped, overlaps itself or is stretched past the limits is cut along its sharp edges, then given a dart
//      to the worst point, then split in two. A single triangle or quad always lies flat, so this ends.
// Everything is walked in index order, ties are broken by index, and the arithmetic is + - * / sqrt (angles through fa::det),
// so a mesh gives the same uvs on every platform.
#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <format>
#include <functional>
#include <limits>
#include <queue>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/det_math.h"
#include "model_uv_internal.h"
#include "model_uv_visibility.h"

namespace fa::uv {

namespace {

constexpr std::uint32_t kNone = 0xffffffffu;

// A piece with more triangles than this that does not simply unfold is cut in two before the solver sees it.
constexpr std::size_t kSolveTriangles = 3000;
// Triangles laid out (counting every try) before the rest is handed to xatlas: per triangle of the mesh, plus a floor.
constexpr std::size_t kWorkPerTriangle = 40, kWorkFloor = 200'000;
// Edges whose visibility is measured; beyond this, edges near each other that face the same way share one measurement.
constexpr std::size_t kMaxSightEdges = 40'000;
constexpr int kMaxDarts = 10;
constexpr int kSmoothPasses = 4;  // over the border of a halved piece

// How far a flat piece may be from its surface. Stretch is the anisotropy, scale the linear size against the piece's mean.
constexpr double kMeanStretch = 1.08;
constexpr double kWideStretch = 1.35, kWideScale = 1.3, kWideShare = 0.08;  // the share of the area that may pass these
constexpr double kMaxStretch = 2.0, kMaxScale = 2.0;                        // no triangle passes these (slivers aside)
constexpr double kSliver =
    0.02;  // area over the square of the longest side: under this a triangle's stretch is not read
constexpr double kDartShare = 0.4;  // a dart is tried when at most this share of the area is past the wide limits

// The price of cutting an edge that must not be cut: paid only when nothing else opens the piece.
constexpr double kKeepPrice = 1e6, kDiagonalPrice = 1e9;

struct P2 {
    double x = 0, y = 0;
};
P2 operator+(P2 a, P2 b) { return {a.x + b.x, a.y + b.y}; }
P2 operator-(P2 a, P2 b) { return {a.x - b.x, a.y - b.y}; }
P2 operator*(P2 a, double s) { return {a.x * s, a.y * s}; }
double cross2(P2 a, P2 b) { return a.x * b.y - a.y * b.x; }
double dot2(P2 a, P2 b) { return a.x * b.x + a.y * b.y; }
double length2(P2 a) { return std::sqrt(dot2(a, a)); }

struct P3 {
    double x = 0, y = 0, z = 0;
};
P3 operator+(P3 a, P3 b) { return {a.x + b.x, a.y + b.y, a.z + b.z}; }
P3 operator-(P3 a, P3 b) { return {a.x - b.x, a.y - b.y, a.z - b.z}; }
P3 operator*(P3 a, double s) { return {a.x * s, a.y * s, a.z * s}; }
double dot3(P3 a, P3 b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
P3 cross3(P3 a, P3 b) { return {a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x}; }
double length3(P3 a) { return std::sqrt(dot3(a, a)); }
P3 unit3(P3 a) {
    const double l = length3(a);
    return l > 0 ? a * (1.0 / l) : P3{0, 1, 0};
}

std::uint32_t find_root(std::vector<std::uint32_t>& parent, std::uint32_t i) {
    while (parent[i] != i) {
        parent[i] = parent[parent[i]];
        i = parent[i];
    }
    return i;
}
// The lower index stays the root, so the result does not depend on the order of the joins.
bool join(std::vector<std::uint32_t>& parent, std::uint32_t a, std::uint32_t b) {
    a = find_root(parent, a);
    b = find_root(parent, b);
    if (a == b) return false;
    if (a < b)
        parent[b] = a;
    else
        parent[a] = b;
    return true;
}

// The flags of a triangle side.
constexpr std::uint8_t kForced = 1;    // `cuts` names it
constexpr std::uint8_t kCut = 2;       // cut by the piece being laid out, for this try and the ones after it
constexpr std::uint8_t kKeep = 4;      // `keep` names it
constexpr std::uint8_t kDiagonal = 8;  // the diagonal of a quad

// The surface of the hidden parts. A side is 3 * triangle + k: from corner k to corner k + 1.
struct Surface {
    const Work& w;
    std::vector<P3> pos;                 // per welded vertex
    std::vector<P3> normal;              // per triangle: of the face
    std::vector<double> area;            // per triangle (0: not part of this surface)
    std::vector<std::uint32_t> partner;  // per side: the side of the neighbour, or kNone
    std::vector<std::uint8_t> flags;     // per side
    std::vector<double> price;           // per side that has a partner: what cutting there costs
    std::vector<std::uint32_t> mate;     // per triangle: the other half of its quad, or kNone

    std::uint32_t end(std::uint32_t side, int which) const {
        return w.corner_weld(side / 3, int((side % 3 + std::uint32_t(which)) % 3));
    }
    std::pair<std::uint32_t, std::uint32_t> ends(std::uint32_t side) const {
        const std::uint32_t a = end(side, 0), b = end(side, 1);
        return {std::min(a, b), std::max(a, b)};
    }
    double side_length(std::uint32_t side) const { return length3(pos[end(side, 1)] - pos[end(side, 0)]); }
};

bool has_edge(const std::vector<EdgeKey>& edges, std::pair<std::uint32_t, std::uint32_t> e) {
    return std::binary_search(edges.begin(), edges.end(), EdgeKey{e.first, e.second});
}

// ---- building the surface ----------------------------------------------------------------------------------------------------

void pair_sides(Surface& s, const std::vector<std::vector<std::uint32_t>>& partTris) {
    struct Use {
        std::uint32_t part, lo, hi, side;
        bool forward;
    };
    std::vector<Use> uses;
    for (std::size_t p = 0; p < partTris.size(); ++p)
        for (std::uint32_t t : partTris[p]) {
            if (!(s.area[t] > 0)) continue;
            for (std::uint32_t k = 0; k < 3; ++k) {
                const std::uint32_t side = t * 3 + k;
                const auto [lo, hi] = s.ends(side);
                uses.push_back({std::uint32_t(p), lo, hi, side, s.end(side, 0) == lo});
            }
        }
    std::sort(uses.begin(), uses.end(), [](const Use& a, const Use& b) {
        if (a.part != b.part) return a.part < b.part;
        if (a.lo != b.lo) return a.lo < b.lo;
        if (a.hi != b.hi) return a.hi < b.hi;
        return a.side < b.side;
    });
    // two faces folded flat onto each other are the two sides of a sheet, not one surface
    auto facing = [&](std::uint32_t f, std::uint32_t b) { return dot3(s.normal[f / 3], s.normal[b / 3]); };
    auto pair = [&](std::uint32_t f, std::uint32_t b) {
        if (s.partner[f] != kNone || s.partner[b] != kNone || facing(f, b) < -0.999) return;
        s.partner[f] = b;
        s.partner[b] = f;
    };
    std::vector<std::uint32_t> fwd, bwd;
    for (std::size_t i = 0; i < uses.size();) {
        std::size_t j = i;
        fwd.clear();
        bwd.clear();
        for (; j < uses.size() && uses[j].part == uses[i].part && uses[j].lo == uses[i].lo && uses[j].hi == uses[i].hi;
             ++j)
            (uses[j].forward ? fwd : bwd).push_back(uses[j].side);
        i = j;
        if (fwd.size() * bwd.size() > 64) {  // a fan of hundreds of faces on one edge: in index order
            for (std::size_t n = 0; n < std::min(fwd.size(), bwd.size()); ++n) pair(fwd[n], bwd[n]);
            continue;
        }
        struct Match {
            double score;
            std::uint32_t f, b;
        };
        std::vector<Match> matches;
        for (std::uint32_t f : fwd)
            for (std::uint32_t b : bwd) matches.push_back({facing(f, b), f, b});
        std::sort(matches.begin(), matches.end(), [](const Match& a, const Match& b) {
            if (a.score != b.score) return a.score > b.score;
            return a.f != b.f ? a.f < b.f : a.b < b.b;
        });
        for (const Match& m : matches) pair(m.f, m.b);
    }
}

// Pairs consecutive triangles that make a convex quad: their shared side is longer than every other side of both.
void find_quads(Surface& s, const std::vector<std::vector<std::uint32_t>>& partTris) {
    for (const std::vector<std::uint32_t>& tris : partTris)
        for (std::size_t i = 0; i + 1 < tris.size(); ++i) {
            const std::uint32_t t = tris[i], u = tris[i + 1];
            if (!(s.area[t] > 0) || !(s.area[u] > 0) || s.mate[t] != kNone || s.mate[u] != kNone) continue;
            for (std::uint32_t k = 0; k < 3; ++k) {
                const std::uint32_t side = t * 3 + k, other = s.partner[side];
                if (other == kNone || other / 3 != u || (s.flags[side] & kForced)) continue;
                const double diagonal = s.side_length(side);
                bool longest = dot3(s.normal[t], s.normal[u]) > 0.5;
                for (std::uint32_t n = 1; n < 3 && longest; ++n)
                    longest = diagonal > 1.0005 * s.side_length(t * 3 + (k + n) % 3) &&
                              diagonal > 1.0005 * s.side_length(u * 3 + (other % 3 + n) % 3);
                if (!longest) continue;
                // convex: the ends of the shared side lie on opposite sides of the line between the two other corners
                const P3 a = s.pos[s.end(side, 0)], b = s.pos[s.end(side, 1)];
                const P3 c = s.pos[s.w.corner_weld(t, int((k + 2) % 3))];
                const P3 d = s.pos[s.w.corner_weld(u, int((other % 3 + 2) % 3))];
                const P3 n = unit3(s.normal[t] + s.normal[u]);
                if (!(dot3(cross3(d - c, a - c), n) * dot3(cross3(d - c, b - c), n) < 0)) continue;
                s.mate[t] = u;
                s.mate[u] = t;
                s.flags[side] |= kDiagonal;
                s.flags[other] |= kDiagonal;
                break;
            }
        }
}

void price_edges(Surface& s) {
    struct Edge {
        std::uint32_t a, b, side;
    };
    std::vector<Edge> edges;
    for (std::uint32_t side = 0; side < s.partner.size(); ++side)
        if (s.partner[side] != kNone && side < s.partner[side]) {
            const auto [a, b] = s.ends(side);
            edges.push_back({a, b, side});
        }
    std::sort(edges.begin(), edges.end(), [](const Edge& x, const Edge& y) {
        if (x.a != y.a) return x.a < y.a;
        return x.b != y.b ? x.b < y.b : x.side < y.side;
    });
    // unique welded edges, and which of them each entry is
    std::vector<SightEdge> unique;
    std::vector<std::uint32_t> index(edges.size()), first;
    for (std::size_t i = 0; i < edges.size(); ++i) {
        if (unique.empty() || unique.back().a != edges[i].a || unique.back().b != edges[i].b) {
            unique.push_back({edges[i].a, edges[i].b});
            first.push_back(edges[i].side);
        }
        index[i] = std::uint32_t(unique.size() - 1);
    }
    // too many to look at one by one: edges in one cell of a grid whose surface faces the same octant share a measurement
    std::vector<std::uint32_t> like(unique.size());
    for (std::size_t e = 0; e < unique.size(); ++e) like[e] = std::uint32_t(e);
    if (unique.size() > kMaxSightEdges) {
        P3 lo{1e300, 1e300, 1e300}, hi{-1e300, -1e300, -1e300};
        for (const SightEdge& e : unique)
            for (const P3& p : {s.pos[e.a], s.pos[e.b]}) {
                lo = {std::min(lo.x, p.x), std::min(lo.y, p.y), std::min(lo.z, p.z)};
                hi = {std::max(hi.x, p.x), std::max(hi.y, p.y), std::max(hi.z, p.z)};
            }
        const double size = std::max({hi.x - lo.x, hi.y - lo.y, hi.z - lo.z, 1e-9});
        std::vector<std::pair<std::uint64_t, std::uint32_t>> keys(unique.size());
        for (int cells = 64;; cells = cells * 2 / 3) {
            for (std::size_t e = 0; e < unique.size(); ++e) {
                const P3 mid = (s.pos[unique[e].a] + s.pos[unique[e].b]) * 0.5 - lo;
                const P3 n = s.normal[first[e] / 3] + s.normal[s.partner[first[e]] / 3];
                auto cell = [&](double v) { return std::uint64_t(std::clamp(int(v / size * cells), 0, cells - 1)); };
                const std::uint64_t octant = (n.x < 0 ? 1u : 0u) | (n.y < 0 ? 2u : 0u) | (n.z < 0 ? 4u : 0u);
                keys[e] = {((cell(mid.x) * 64 + cell(mid.y)) * 64 + cell(mid.z)) * 8 + octant, std::uint32_t(e)};
            }
            std::sort(keys.begin(), keys.end());
            std::size_t groups = 0;
            for (std::size_t i = 0; i < keys.size(); ++i) {
                if (i == 0 || keys[i].first != keys[i - 1].first) {
                    ++groups;
                    like[keys[i].second] = keys[i].second;
                } else {
                    like[keys[i].second] = like[keys[i - 1].second];
                }
            }
            if (groups <= kMaxSightEdges || cells <= 4) break;
        }
    }
    std::vector<SightEdge> asked;
    std::vector<std::uint32_t> answer(unique.size(), 0);
    for (std::size_t e = 0; e < unique.size(); ++e)
        if (like[e] == e) {
            answer[e] = std::uint32_t(asked.size());
            asked.push_back(unique[e]);
        }
    const EdgeSight sight = edge_visibility(s.w, asked);

    for (std::size_t i = 0; i < edges.size(); ++i) {
        const std::uint32_t side = edges[i].side, other = s.partner[side];
        const std::uint32_t t = side / 3, u = other / 3;
        const double seen = double(sight.visibility[answer[like[index[i]]]]);
        // a fold hides a seam from the eye that expects an edge there, and an inner corner hides it twice
        const P3 far = s.pos[s.w.corner_weld(u, int((other % 3 + 2) % 3))] - s.pos[s.end(side, 0)];
        const bool concave = dot3(s.normal[t], far) > 0;
        const double turn = det::f64::acos(std::clamp(dot3(s.normal[t], s.normal[u]), -1.0, 1.0));
        const double fold = 1.0 - (concave ? 0.8 : 0.6) * std::min(turn / 1.5707963267948966, 1.0);
        const double cover = 1.0 - 0.5 * std::max(0.0, -unit3(s.normal[t] + s.normal[u]).y);
        double price = (s.side_length(side) + 1e-9) * (0.1 + seen) * fold * cover;
        if (s.flags[side] & kDiagonal)
            price *= kDiagonalPrice;
        else if (s.flags[side] & kKeep)
            price *= kKeepPrice;
        s.price[side] = s.price[other] = price;
    }
}

// ---- one piece ---------------------------------------------------------------------------------------------------------------

// The triangles of a piece with its own vertices: corners joined across the sides that are not cut.
struct Chart {
    std::vector<std::uint32_t> tris;               // ascending
    std::vector<std::array<std::uint32_t, 3>> cv;  // per triangle of the piece: its local vertices
    std::vector<P3> pos;                           // per local vertex
    std::vector<char> border;                      // per local vertex
    struct Edge {
        std::uint32_t a, b;  // local vertices
        std::uint32_t side;  // the global side on one of the two triangles
    };
    std::vector<Edge> inner;
    std::vector<std::uint32_t> outer;   // the cut sides, global
    std::vector<std::uint32_t> first;   // per vertex + 1: into `around`
    std::vector<std::uint32_t> around;  // the inner edges at each vertex
    int euler() const { return int(pos.size()) - int(inner.size() + outer.size()) + int(tris.size()); }
};

class Layout {
public:
    explicit Layout(Surface& surface) : s_(surface), stamp_(surface.area.size(), 0), local_(surface.area.size(), 0) {}

    // Makes `tris` the current piece.
    void take(std::vector<std::uint32_t> tris) {
        ++now_;
        c_.tris = std::move(tris);
        for (std::size_t i = 0; i < c_.tris.size(); ++i) {
            stamp_[c_.tris[i]] = now_;
            local_[c_.tris[i]] = std::uint32_t(i);
        }
        build();
    }
    const Chart& chart() const { return c_; }

    // True when the side joins two triangles of the piece, whatever this try has cut.
    bool linked(std::uint32_t side) const {
        const std::uint32_t other = s_.partner[side];
        return other != kNone && !(s_.flags[side] & kForced) && stamp_[other / 3] == now_;
    }
    // The same, and not cut.
    bool joined(std::uint32_t side) const { return !(s_.flags[side] & kCut) && linked(side); }

    void build() {
        const std::size_t n = c_.tris.size();
        std::vector<std::uint32_t> parent(n * 3);
        for (std::size_t i = 0; i < n * 3; ++i) parent[i] = std::uint32_t(i);
        for (std::size_t i = 0; i < n; ++i)
            for (std::uint32_t k = 0; k < 3; ++k) {
                const std::uint32_t side = c_.tris[i] * 3 + k;
                if (!joined(side)) continue;
                const std::uint32_t other = s_.partner[side], j = local_[other / 3], m = other % 3;
                join(parent, std::uint32_t(i) * 3 + k, j * 3 + (m + 1) % 3);
                join(parent, std::uint32_t(i) * 3 + (k + 1) % 3, j * 3 + m);
            }
        c_.cv.assign(n, {0, 0, 0});
        c_.pos.clear();
        std::vector<std::uint32_t> id(n * 3, kNone);
        for (std::size_t i = 0; i < n * 3; ++i) {
            const std::uint32_t root = find_root(parent, std::uint32_t(i));
            if (id[root] == kNone) {
                id[root] = std::uint32_t(c_.pos.size());
                c_.pos.push_back(s_.pos[s_.w.corner_weld(c_.tris[i / 3], int(i % 3))]);
            }
            c_.cv[i / 3][i % 3] = id[root];
        }
        c_.inner.clear();
        c_.outer.clear();
        c_.border.assign(c_.pos.size(), 0);
        for (std::size_t i = 0; i < n; ++i)
            for (std::uint32_t k = 0; k < 3; ++k) {
                const std::uint32_t side = c_.tris[i] * 3 + k;
                const std::uint32_t a = c_.cv[i][k], b = c_.cv[i][(k + 1) % 3];
                if (!joined(side)) {
                    c_.outer.push_back(side);
                    c_.border[a] = c_.border[b] = 1;
                } else if (side < s_.partner[side]) {
                    c_.inner.push_back({a, b, side});
                }
            }
        c_.first.assign(c_.pos.size() + 1, 0);
        for (const Chart::Edge& e : c_.inner) {
            ++c_.first[e.a + 1];
            ++c_.first[e.b + 1];
        }
        for (std::size_t v = 1; v < c_.first.size(); ++v) c_.first[v] += c_.first[v - 1];
        c_.around.assign(c_.inner.size() * 2, 0);
        std::vector<std::uint32_t> at(c_.first.begin(), c_.first.end() - 1);
        for (std::size_t e = 0; e < c_.inner.size(); ++e) {
            c_.around[at[c_.inner[e].a]++] = std::uint32_t(e);
            c_.around[at[c_.inner[e].b]++] = std::uint32_t(e);
        }
    }

    void cut_edge(std::uint32_t edge) {
        const std::uint32_t side = c_.inner[edge].side;
        s_.flags[side] |= kCut;
        s_.flags[s_.partner[side]] |= kCut;
    }

    // Forgets the cuts this piece made.
    void release() {
        for (std::uint32_t t : c_.tris)
            for (std::uint32_t k = 0; k < 3; ++k) s_.flags[t * 3 + k] &= std::uint8_t(0xFF ^ kCut);
    }

    // Cheapest paths from `sources`: every time a vertex `wanted` says yes to is reached, the path to it is cut and joins the
    // sources. Stops after `most` paths.
    void cut_paths(const std::vector<std::uint32_t>& sources, std::vector<char> wanted, std::size_t most) {
        using Item = std::pair<double, std::uint32_t>;
        std::priority_queue<Item, std::vector<Item>, std::greater<Item>> queue;
        std::vector<double> dist(c_.pos.size(), std::numeric_limits<double>::infinity());
        std::vector<std::uint32_t> from(c_.pos.size(), kNone);
        std::vector<char> in(c_.pos.size(), 0), done(c_.inner.size(), 0);
        for (std::uint32_t v : sources) {
            in[v] = 1;
            dist[v] = 0;
            queue.push({0.0, v});
        }
        std::vector<std::uint32_t> cuts;
        std::size_t paths = 0;
        while (!queue.empty() && paths < most) {
            const auto [d, v] = queue.top();
            queue.pop();
            if (d > dist[v]) continue;
            if (wanted[v] && !in[v]) {
                for (std::uint32_t at = v; !in[at] && from[at] != kNone;) {
                    const std::uint32_t e = from[at];
                    cuts.push_back(e);
                    done[e] = 1;
                    in[at] = 1;
                    dist[at] = 0;
                    queue.push({0.0, at});
                    at = c_.inner[e].a == at ? c_.inner[e].b : c_.inner[e].a;
                }
                ++paths;
                continue;
            }
            for (std::uint32_t i = c_.first[v]; i < c_.first[v + 1]; ++i) {
                const std::uint32_t e = c_.around[i];
                const std::uint32_t o = c_.inner[e].a == v ? c_.inner[e].b : c_.inner[e].a;
                const double nd = dist[v] + s_.price[c_.inner[e].side];
                if (!in[o] && !done[e] && nd < dist[o]) {
                    dist[o] = nd;
                    from[o] = e;
                    queue.push({nd, o});
                }
            }
        }
        for (std::uint32_t e : cuts) cut_edge(e);
    }

    // Cuts until the piece is a disk.
    void open() {
        if (c_.outer.empty() && c_.euler() == 2) {
            // closed like a ball: one path between two points far apart
            P3 centre{};
            for (const P3& p : c_.pos) centre = centre + p;
            centre = centre * (1.0 / double(c_.pos.size()));
            const std::uint32_t a = farthest(centre), b = farthest(c_.pos[a]);
            std::vector<char> wanted(c_.pos.size(), 0);
            wanted[b] = 1;
            cut_paths({a}, std::move(wanted), 1);
            build();
            return;
        }
        if (c_.euler() == 1) return;
        // keep a tree of triangles joined across the dearest edges; what is left over, without its dead ends, is the cut
        std::vector<std::uint32_t> order(c_.inner.size());
        for (std::size_t e = 0; e < order.size(); ++e) order[e] = std::uint32_t(e);
        std::sort(order.begin(), order.end(), [&](std::uint32_t a, std::uint32_t b) {
            const double x = s_.price[c_.inner[a].side], y = s_.price[c_.inner[b].side];
            return x != y ? x > y : a < b;
        });
        std::vector<std::uint32_t> parent(c_.tris.size());
        for (std::size_t i = 0; i < parent.size(); ++i) parent[i] = std::uint32_t(i);
        std::vector<char> cut(c_.inner.size(), 0);
        std::vector<std::uint32_t> degree(c_.pos.size(), 0);
        for (std::uint32_t e : order) {
            const std::uint32_t side = c_.inner[e].side;
            if (join(parent, local_[side / 3], local_[s_.partner[side] / 3])) continue;
            cut[e] = 1;
            ++degree[c_.inner[e].a];
            ++degree[c_.inner[e].b];
        }
        std::vector<std::uint32_t> ends;
        for (std::size_t v = 0; v < c_.pos.size(); ++v)
            if (!c_.border[v] && degree[v] == 1) ends.push_back(std::uint32_t(v));
        while (!ends.empty()) {
            const std::uint32_t v = ends.back();
            ends.pop_back();
            if (degree[v] != 1) continue;
            for (std::uint32_t i = c_.first[v]; i < c_.first[v + 1]; ++i) {
                const std::uint32_t e = c_.around[i];
                if (!cut[e]) continue;
                cut[e] = 0;
                const std::uint32_t o = c_.inner[e].a == v ? c_.inner[e].b : c_.inner[e].a;
                --degree[v];
                --degree[o];
                if (!c_.border[o] && degree[o] == 1) ends.push_back(o);
                break;
            }
        }
        for (std::size_t e = 0; e < cut.size(); ++e)
            if (cut[e]) cut_edge(std::uint32_t(e));
        build();
    }

    // Joins the corners of the surface (where it closes on itself by more than about 50 degrees) to the border of the disk.
    void open_corners() {
        std::vector<double> turn(c_.pos.size(), 0.0);
        for (std::size_t i = 0; i < c_.tris.size(); ++i)
            for (int k = 0; k < 3; ++k) {
                const P3 p = c_.pos[c_.cv[i][std::size_t(k)]];
                const P3 a = c_.pos[c_.cv[i][std::size_t((k + 1) % 3)]] - p;
                const P3 b = c_.pos[c_.cv[i][std::size_t((k + 2) % 3)]] - p;
                turn[c_.cv[i][std::size_t(k)]] += det::f64::atan2(length3(cross3(a, b)), dot3(a, b));
            }
        std::vector<char> wanted(c_.pos.size(), 0);
        std::vector<std::uint32_t> sources;
        bool any = false;
        for (std::size_t v = 0; v < c_.pos.size(); ++v) {
            if (c_.border[v])
                sources.push_back(std::uint32_t(v));
            else if (std::fabs(6.283185307179586 - turn[v]) > 0.9)
                wanted[v] = 1, any = true;
        }
        if (!any || sources.empty()) return;
        cut_paths(sources, std::move(wanted), c_.pos.size());
        build();
    }

    // A cut from the border to the inner vertex with the highest `badness`. False when there is none.
    bool dart(const std::vector<double>& badness) {
        std::uint32_t worst = kNone;
        std::vector<std::uint32_t> sources;
        for (std::size_t v = 0; v < c_.pos.size(); ++v) {
            if (c_.border[v])
                sources.push_back(std::uint32_t(v));
            else if (worst == kNone || badness[v] > badness[worst])
                worst = std::uint32_t(v);
        }
        if (worst == kNone || sources.empty()) return false;
        std::vector<char> wanted(c_.pos.size(), 0);
        wanted[worst] = 1;
        cut_paths(sources, std::move(wanted), 1);
        build();
        return true;
    }

    // ---- flattening ----

    // The triangle's shape in its own plane: corner 0 at the origin, corner 1 at (l, 0), corner 2 at (x, h), h >= 0.
    struct Shape {
        double l = 0, x = 0, h = 0;
    };
    Shape shape(std::size_t i, std::uint32_t k = 0) const {
        const P3 a = c_.pos[c_.cv[i][k]], e = c_.pos[c_.cv[i][(k + 1) % 3]] - a, f = c_.pos[c_.cv[i][(k + 2) % 3]] - a;
        const double l = length3(e);
        if (!(l > 0)) return {};
        return {l, dot3(f, e) / l, length3(cross3(e, f)) / l};
    }

    // Unfolds the piece triangle by triangle. True when the triangles agree on where every vertex is: it lies flat as it is.
    bool unfold(std::vector<P2>& uv) const {
        const std::size_t n = c_.tris.size();
        uv.assign(c_.pos.size(), P2{});
        std::vector<char> placed(c_.pos.size(), 0), seen(n, 0);
        const Shape s0 = shape(0);
        const P2 start[3] = {{0, 0}, {s0.l, 0}, {s0.x, s0.h}};
        for (int k = 0; k < 3; ++k) {
            uv[c_.cv[0][std::size_t(k)]] = start[k];
            placed[c_.cv[0][std::size_t(k)]] = 1;
        }
        std::vector<std::uint32_t> queue{0};
        seen[0] = 1;
        double area = 0, off = 0;
        // where the third corner of triangle j goes, given its side k
        auto third = [&](std::size_t j, std::uint32_t k) {
            const Shape sh = shape(j, k);
            const P2 a = uv[c_.cv[j][k]], d = uv[c_.cv[j][(k + 1) % 3]] - a;
            if (!(sh.l > 0)) return a;
            return a + d * (sh.x / sh.l) + P2{-d.y, d.x} * (sh.h / sh.l);
        };
        for (std::size_t q = 0; q < queue.size(); ++q) {
            const std::uint32_t i = queue[q];
            area += s_.area[c_.tris[i]];
            for (std::uint32_t k = 0; k < 3; ++k) {
                const std::uint32_t side = c_.tris[i] * 3 + k;
                if (!joined(side)) continue;
                const std::uint32_t other = s_.partner[side], j = local_[other / 3], m = other % 3;
                const std::uint32_t v = c_.cv[j][(m + 2) % 3];
                const P2 p = third(j, m);
                if (!placed[v]) {
                    uv[v] = p;
                    placed[v] = 1;
                } else {
                    off = std::max(off, length2(p - uv[v]));
                }
                if (!seen[j]) {
                    seen[j] = 1;
                    queue.push_back(j);
                }
            }
        }
        return queue.size() == n && off <= 1e-4 * std::sqrt(area);
    }

    // A piece made of quads that line up in rows and columns, as a rectangle with each row and column at its mean size.
    bool straighten(std::vector<P2>& uv) const {
        const std::size_t n = c_.tris.size();
        struct Quad {
            std::array<std::uint32_t, 4> v;     // around, counter-clockwise
            std::array<std::uint32_t, 4> side;  // the global side from v[i] to v[i + 1]
        };
        std::vector<Quad> quads;
        std::vector<std::uint32_t> quadOf(n, kNone);
        for (std::size_t i = 0; i < n; ++i) {
            const std::uint32_t t = c_.tris[i], u = s_.mate[t];
            if (u == kNone || stamp_[u] != now_) return false;
            if (t > u) continue;
            std::uint32_t k = 3;
            for (std::uint32_t c = 0; c < 3; ++c)
                if ((s_.flags[t * 3 + c] & kDiagonal) && joined(t * 3 + c)) k = c;
            if (k == 3) return false;
            const std::uint32_t other = s_.partner[t * 3 + k], j = local_[u], m = other % 3;
            // t = (a, b, c) with the diagonal a-b, u = (b, a, d): around the quad a, d, b, c
            const std::uint32_t a = c_.cv[i][k], b = c_.cv[i][(k + 1) % 3], c = c_.cv[i][(k + 2) % 3];
            const std::uint32_t d = c_.cv[j][(m + 2) % 3];
            quadOf[i] = quadOf[j] = std::uint32_t(quads.size());
            quads.push_back(
                {{a, d, b, c}, {u * 3 + (m + 1) % 3, u * 3 + (m + 2) % 3, t * 3 + (k + 1) % 3, t * 3 + (k + 2) % 3}});
        }
        const int none = std::numeric_limits<int>::min();
        static constexpr int kCorner[4][2] = {{0, 0}, {1, 0}, {1, 1}, {0, 1}};
        static constexpr int kStep[4][2] = {{0, -1}, {1, 0}, {0, 1}, {-1, 0}};  // bottom, right, top, left
        struct Place {
            int x = 0, y = 0, turn = -1;
        };
        std::vector<Place> place(quads.size());
        std::vector<std::array<int, 2>> at(c_.pos.size(), {none, none});
        std::vector<std::uint32_t> queue{0};
        place[0] = {0, 0, 0};
        for (std::size_t q = 0; q < queue.size(); ++q) {
            const Quad& quad = quads[queue[q]];
            const Place p = place[queue[q]];
            for (int i = 0; i < 4; ++i) {
                const int dir = (i + p.turn) % 4;
                const std::array<int, 2> here = {p.x + kCorner[dir][0], p.y + kCorner[dir][1]};
                std::array<int, 2>& was = at[quad.v[std::size_t(i)]];
                if (was[0] == none)
                    was = here;
                else if (was != here)
                    return false;
                const std::uint32_t side = quad.side[std::size_t(i)];
                if (!joined(side)) continue;
                const std::uint32_t other = s_.partner[side], o = quadOf[local_[other / 3]];
                int m = 0;
                while (m < 4 && quads[o].side[std::size_t(m)] != other) ++m;
                if (m == 4) return false;
                const Place next = {p.x + kStep[dir][0], p.y + kStep[dir][1], ((dir + 2 - m) % 4 + 4) % 4};
                if (place[o].turn < 0) {
                    place[o] = next;
                    queue.push_back(o);
                } else if (place[o].x != next.x || place[o].y != next.y || place[o].turn != next.turn) {
                    return false;
                }
            }
        }
        if (queue.size() != quads.size()) return false;
        std::vector<std::pair<int, int>> cells(quads.size());
        int minX = 0, maxX = 0, minY = 0, maxY = 0;
        for (std::size_t q = 0; q < quads.size(); ++q) {
            cells[q] = {place[q].x, place[q].y};
            minX = std::min(minX, place[q].x);
            maxX = std::max(maxX, place[q].x);
            minY = std::min(minY, place[q].y);
            maxY = std::max(maxY, place[q].y);
        }
        std::sort(cells.begin(), cells.end());
        if (std::adjacent_find(cells.begin(), cells.end()) != cells.end()) return false;
        std::vector<double> width(std::size_t(maxX - minX + 1), 0), height(std::size_t(maxY - minY + 1), 0);
        std::vector<std::uint32_t> widths(width.size(), 0), heights(height.size(), 0);
        for (std::size_t q = 0; q < quads.size(); ++q)
            for (int i = 0; i < 4; ++i) {
                const int dir = (i + place[q].turn) % 4;
                const double len =
                    length3(c_.pos[quads[q].v[std::size_t((i + 1) % 4)]] - c_.pos[quads[q].v[std::size_t(i)]]);
                if (dir % 2 == 0) {
                    width[std::size_t(place[q].x - minX)] += len;
                    ++widths[std::size_t(place[q].x - minX)];
                } else {
                    height[std::size_t(place[q].y - minY)] += len;
                    ++heights[std::size_t(place[q].y - minY)];
                }
            }
        std::vector<double> xs(width.size() + 1, 0), ys(height.size() + 1, 0);
        for (std::size_t i = 0; i < width.size(); ++i) xs[i + 1] = xs[i] + width[i] / std::max(1u, widths[i]);
        for (std::size_t i = 0; i < height.size(); ++i) ys[i + 1] = ys[i] + height[i] / std::max(1u, heights[i]);
        uv.assign(c_.pos.size(), P2{});
        for (std::size_t v = 0; v < c_.pos.size(); ++v)
            if (at[v][0] != none) uv[v] = {xs[std::size_t(at[v][0] - minX)], ys[std::size_t(at[v][1] - minY)]};
        return true;
    }

    // Least squares conformal map with two vertices pinned: conjugate gradient on the normal equations, Jacobi
    // preconditioned, starting from `uv` (or the projection on the piece's mean plane when it has one).
    void solve(std::vector<P2>& uv) const {
        const std::size_t n = c_.tris.size(), nv = c_.pos.size();
        P3 centre{}, normal{};
        double area = 0;
        for (std::size_t i = 0; i < n; ++i) {
            const std::uint32_t t = c_.tris[i];
            normal = normal + s_.normal[t] * s_.area[t];
            area += s_.area[t];
        }
        for (const P3& p : c_.pos) centre = centre + p;
        centre = centre * (1.0 / double(nv));
        if (length3(normal) > 0.5 * area) {
            const P3 z = unit3(normal);
            const P3 x = unit3(cross3(std::fabs(z.y) < 0.9 ? P3{0, 1, 0} : P3{1, 0, 0}, z)), y = cross3(z, x);
            for (std::size_t v = 0; v < nv; ++v) uv[v] = {dot3(c_.pos[v] - centre, x), dot3(c_.pos[v] - centre, y)};
        }
        const std::uint32_t pin0 = farthest(centre), pin1 = farthest(c_.pos[pin0]);
        const double span = length3(c_.pos[pin1] - c_.pos[pin0]);
        // move the start so that the pins are at (0, 0) and (span, 0)
        const P2 o = uv[pin0], d = uv[pin1] - o;
        const double dd = dot2(d, d);
        for (std::size_t v = 0; v < nv; ++v) {
            const P2 p = uv[v] - o;
            uv[v] = dd > 0 ? P2{dot2(p, d) * span / dd, cross2(d, p) * span / dd} : P2{};
        }
        uv[pin0] = {0, 0};
        uv[pin1] = {span, 0};

        // one complex equation per triangle: sum of W_j * (u_j + i v_j) = 0, W_j the edge opposite corner j
        std::vector<std::array<P2, 3>> weight(n);
        std::vector<double> diag(nv, 0.0);
        for (std::size_t i = 0; i < n; ++i) {
            const Shape sh = shape(i);
            const P2 p[3] = {{0, 0}, {sh.l, 0}, {sh.x, sh.h}};
            const double k = sh.l * sh.h > 0 ? 1.0 / std::sqrt(sh.l * sh.h) : 0.0;
            for (int j = 0; j < 3; ++j) {
                weight[i][std::size_t(j)] = (p[(j + 2) % 3] - p[(j + 1) % 3]) * k;
                const P2 q = weight[i][std::size_t(j)];
                diag[c_.cv[i][std::size_t(j)]] += dot2(q, q);
            }
        }
        auto apply = [&](const std::vector<P2>& x, std::vector<P2>& out) {
            for (std::size_t i = 0; i < n; ++i) {
                P2 r{};
                for (std::size_t j = 0; j < 3; ++j) {
                    const P2 q = weight[i][j], v = x[c_.cv[i][j]];
                    r = r + P2{q.x * v.x - q.y * v.y, q.y * v.x + q.x * v.y};
                }
                out[i] = r;
            }
        };
        auto transpose = [&](const std::vector<P2>& r, std::vector<P2>& out) {
            std::fill(out.begin(), out.end(), P2{});
            for (std::size_t i = 0; i < n; ++i)
                for (std::size_t j = 0; j < 3; ++j) {
                    const P2 q = weight[i][j];
                    P2& g = out[c_.cv[i][j]];
                    g = g + P2{q.x * r[i].x + q.y * r[i].y, -q.y * r[i].x + q.x * r[i].y};
                }
            out[pin0] = out[pin1] = P2{};
        };
        std::vector<P2> r(n), q(n), g(nv), z(nv), p(nv);
        apply(uv, r);
        for (P2& v : r) v = v * -1.0;
        transpose(r, g);
        auto precondition = [&]() {
            double gamma = 0;
            for (std::size_t v = 0; v < nv; ++v) {
                z[v] = diag[v] > 0 ? g[v] * (1.0 / diag[v]) : P2{};
                gamma += dot2(g[v], z[v]);
            }
            return gamma;
        };
        double gamma = precondition();
        const double done = gamma * 1e-18;
        p = z;
        const int iterations = std::min(900, 100 + 10 * int(std::sqrt(double(nv))));
        for (int it = 0; it < iterations && gamma > done; ++it) {
            apply(p, q);
            double qq = 0;
            for (const P2& v : q) qq += dot2(v, v);
            if (!(qq > 0)) break;
            const double alpha = gamma / qq;
            for (std::size_t v = 0; v < nv; ++v) uv[v] = uv[v] + p[v] * alpha;
            for (std::size_t i = 0; i < n; ++i) r[i] = r[i] - q[i] * alpha;
            transpose(r, g);
            const double next = precondition();
            const double beta = next / gamma;
            gamma = next;
            for (std::size_t v = 0; v < nv; ++v) p[v] = z[v] + p[v] * beta;
        }
    }

    // ---- judging ----

    // Scales `uv` to the piece's surface area, turns it to the smallest box along one of its border sides, lying down, and
    // rounds it to the floats it will leave as.
    void finish(std::vector<P2>& uv) const {
        double surface = 0, flat = 0;
        for (std::size_t i = 0; i < c_.tris.size(); ++i) {
            surface += s_.area[c_.tris[i]];
            const auto& v = c_.cv[i];
            flat += 0.5 * cross2(uv[v[1]] - uv[v[0]], uv[v[2]] - uv[v[0]]);
        }
        const double scale = std::fabs(flat) > 0 ? std::sqrt(surface / std::fabs(flat)) : 1.0;
        std::vector<std::pair<double, P2>> directions;
        for (std::uint32_t side : c_.outer) {
            const auto& v = c_.cv[local_[side / 3]];
            const P2 d = uv[v[(side % 3 + 1) % 3]] - uv[v[side % 3]];
            const double l = length2(d);
            if (l > 0) directions.push_back({l, d * (1.0 / l)});
        }
        std::stable_sort(directions.begin(), directions.end(),
                         [](const auto& a, const auto& b) { return a.first > b.first; });
        if (directions.size() > 48) directions.resize(48);
        P2 best{1, 0};
        double bestArea = std::numeric_limits<double>::infinity(), bestW = 0, bestH = 0;
        for (const auto& direction : directions) {
            const P2 d = direction.second;
            P2 lo{1e300, 1e300}, hi{-1e300, -1e300};
            for (const P2& p : uv) {
                const P2 r{dot2(d, p), cross2(d, p)};
                lo = {std::min(lo.x, r.x), std::min(lo.y, r.y)};
                hi = {std::max(hi.x, r.x), std::max(hi.y, r.y)};
            }
            const double a = (hi.x - lo.x) * (hi.y - lo.y);
            if (a < bestArea * (1 - 1e-9)) {
                best = d;
                bestArea = a;
                bestW = hi.x - lo.x;
                bestH = hi.y - lo.y;
            }
        }
        P2 lo{1e300, 1e300};
        for (P2& p : uv) {
            P2 r{dot2(best, p), cross2(best, p)};
            if (bestH > bestW) r = {r.y, -r.x};
            p = r * scale;
            lo = {std::min(lo.x, p.x), std::min(lo.y, p.y)};
        }
        for (P2& p : uv) p = {double(float(p.x - lo.x)), double(float(p.y - lo.y))};
    }

    struct Verdict {
        bool ok = false;
        double badShare = 1;          // of the area, past the wide limits or flipped
        std::vector<double> badness;  // per vertex
    };
    Verdict judge(const std::vector<P2>& uv) const {
        Verdict v;
        v.badness.assign(c_.pos.size(), 0.0);
        double total = 0, stretch = 0, wide = 0;
        bool hard = false;
        for (std::size_t i = 0; i < c_.tris.size(); ++i) {
            const Shape sh = shape(i);
            const double area = s_.area[c_.tris[i]];
            const P2 d1 = uv[c_.cv[i][1]] - uv[c_.cv[i][0]], d2 = uv[c_.cv[i][2]] - uv[c_.cv[i][0]];
            total += area;
            const double longest =
                std::max({sh.l * sh.l, sh.x * sh.x + sh.h * sh.h, (sh.l - sh.x) * (sh.l - sh.x) + sh.h * sh.h});
            const bool sliver = !(area > kSliver * longest);
            double bad = 0;
            if (!(cross2(d1, d2) > 0)) {
                hard = true;
                wide += area;
                stretch += area * kMaxStretch;
                bad = 1e9;
            } else if (sh.l > 0 && sh.h > 0) {
                const double a = d1.x / sh.l, c = d1.y / sh.l;
                const double b = (d2.x - d1.x * sh.x / sh.l) / sh.h, d = (d2.y - d1.y * sh.x / sh.l) / sh.h;
                const double e = 0.5 * (a + d), f = 0.5 * (a - d), g = 0.5 * (c + b), h = 0.5 * (c - b);
                const double q = std::sqrt(e * e + h * h), r = std::sqrt(f * f + g * g);
                const double big = q + r, small = std::fabs(q - r);
                const double aniso = small > 0 ? std::min(big / small, 1e6) : 1e6;
                const double size = std::sqrt(big * small);
                const double scale = size > 0 ? std::max(size, 1.0 / size) : 1e6;
                if (sliver) {
                    stretch += area;
                } else {
                    stretch += area * std::min(aniso, 10.0);
                    if (aniso > kMaxStretch || scale > kMaxScale) hard = true;
                    if (aniso > kWideStretch || scale > kWideScale) wide += area;
                    bad = (aniso - 1) + (scale - 1);
                }
            }
            for (std::uint32_t k : c_.cv[i]) v.badness[k] = std::max(v.badness[k], bad);
        }
        v.badShare = total > 0 ? wide / total : 0;
        v.ok = !hard && stretch <= kMeanStretch * total && wide <= kWideShare * total && !overlaps(uv);
        return v;
    }

    // Whether two triangles of the piece cover the same area (touching is not). Too much to check counts as yes.
    bool overlaps(const std::vector<P2>& uv) const {
        const std::size_t n = c_.tris.size();
        if (n < 2) return false;
        P2 lo{1e300, 1e300}, hi{-1e300, -1e300};
        for (const P2& p : uv) {
            lo = {std::min(lo.x, p.x), std::min(lo.y, p.y)};
            hi = {std::max(hi.x, p.x), std::max(hi.y, p.y)};
        }
        int cells = std::max(1, int(std::sqrt(double(n))));
        std::vector<std::pair<std::uint32_t, std::uint32_t>> in;  // (cell, triangle)
        std::vector<std::array<int, 4>> box(n);
        for (;; cells /= 2) {
            const double sx = cells / std::max(hi.x - lo.x, 1e-30), sy = cells / std::max(hi.y - lo.y, 1e-30);
            auto cell = [&](double v) { return std::clamp(int(v), 0, cells - 1); };
            std::size_t entries = 0;
            for (std::size_t i = 0; i < n; ++i) {
                const P2 a = uv[c_.cv[i][0]], b = uv[c_.cv[i][1]], c = uv[c_.cv[i][2]];
                box[i] = {cell((std::min({a.x, b.x, c.x}) - lo.x) * sx), cell((std::min({a.y, b.y, c.y}) - lo.y) * sy),
                          cell((std::max({a.x, b.x, c.x}) - lo.x) * sx), cell((std::max({a.y, b.y, c.y}) - lo.y) * sy)};
                entries += std::size_t(box[i][2] - box[i][0] + 1) * std::size_t(box[i][3] - box[i][1] + 1);
            }
            if (entries <= 24 * n + 1024 || cells == 1) break;
        }
        for (std::size_t i = 0; i < n; ++i)
            for (int y = box[i][1]; y <= box[i][3]; ++y)
                for (int x = box[i][0]; x <= box[i][2]; ++x)
                    in.push_back({std::uint32_t(y * cells + x), std::uint32_t(i)});
        std::sort(in.begin(), in.end());
        auto apart = [&](std::uint32_t i, std::uint32_t j) {
            const std::uint32_t ids[2] = {i, j};
            P2 tri[2][3];
            double size[2] = {0, 0};
            for (int t = 0; t < 2; ++t)
                for (int k = 0; k < 3; ++k) tri[t][k] = uv[c_.cv[ids[t]][std::size_t(k)]];
            for (int t = 0; t < 2; ++t)
                for (int k = 0; k < 3; ++k) size[t] = std::max(size[t], length2(tri[t][(k + 1) % 3] - tri[t][k]));
            for (int t = 0; t < 2; ++t)
                for (int k = 0; k < 3; ++k) {
                    const P2 e = tri[t][(k + 1) % 3] - tri[t][k];
                    const P2 axis{-e.y, e.x};
                    double min[2] = {1e300, 1e300}, max[2] = {-1e300, -1e300};
                    for (int u = 0; u < 2; ++u)
                        for (int m = 0; m < 3; ++m) {
                            const double d = dot2(axis, tri[u][m] - tri[t][k]);
                            min[u] = std::min(min[u], d);
                            max[u] = std::max(max[u], d);
                        }
                    const double slack = 1e-5 * length2(e) * std::min(size[0], size[1]);
                    if (max[0] <= min[1] + slack || max[1] <= min[0] + slack) return true;
                }
            return false;
        };
        std::size_t tests = 0;
        for (std::size_t a = 0; a < in.size(); ++a)
            for (std::size_t b = a + 1; b < in.size() && in[b].first == in[a].first; ++b) {
                const std::uint32_t i = in[a].second, j = in[b].second;
                // each pair once: in the first cell both cover
                const std::uint32_t home =
                    std::uint32_t(std::max(box[i][1], box[j][1]) * cells + std::max(box[i][0], box[j][0]));
                if (home != in[a].first) continue;
                if (++tests > 200 * n + 1'000'000) return true;
                if (!apart(i, j)) return true;
            }
        return false;
    }

    // ---- splitting ----

    // The pieces left by cutting every sharp edge, when they are a few and none is a crumb; else empty.
    std::vector<std::vector<std::uint32_t>> sharp_pieces() const {
        const std::size_t n = c_.tris.size();
        std::vector<std::uint32_t> parent(n);
        for (std::size_t i = 0; i < n; ++i) parent[i] = std::uint32_t(i);
        for (std::uint32_t t : c_.tris)
            for (std::uint32_t k = 0; k < 3; ++k) {
                const std::uint32_t side = t * 3 + k;
                if (!linked(side)) continue;
                const std::uint32_t u = s_.partner[side] / 3;
                if ((s_.flags[side] & (kDiagonal | kKeep)) || dot3(s_.normal[t], s_.normal[u]) > 0.6428)
                    join(parent, local_[t], local_[u]);
            }
        std::vector<std::uint32_t> id(n, kNone);
        std::vector<std::vector<std::uint32_t>> out;
        std::vector<double> area;
        double total = 0;
        for (std::size_t i = 0; i < n; ++i) {
            const std::uint32_t root = find_root(parent, std::uint32_t(i));
            if (id[root] == kNone) {
                if (out.size() == 24) return {};
                id[root] = std::uint32_t(out.size());
                out.emplace_back();
                area.push_back(0);
            }
            out[id[root]].push_back(c_.tris[i]);
            area[id[root]] += s_.area[c_.tris[i]];
            total += s_.area[c_.tris[i]];
        }
        if (out.size() < 2) return {};
        for (double a : area)
            if (a < 0.01 * total) return {};
        return out;
    }

    // The piece in two, grown from two triangles far apart so that the fronts meet on edges that are cheap to cut. Quads stay
    // whole. Empty when the piece is one triangle or one quad.
    std::vector<std::vector<std::uint32_t>> halves() const {
        const std::size_t n = c_.tris.size();
        std::vector<P3> centre(n);
        P3 mean{};
        for (std::size_t i = 0; i < n; ++i) {
            const auto& v = c_.cv[i];
            centre[i] = (c_.pos[v[0]] + c_.pos[v[1]] + c_.pos[v[2]]) * (1.0 / 3.0);
            mean = mean + centre[i] * (1.0 / double(n));
        }
        auto together = [&](std::size_t i, std::size_t j) { return i == j || s_.mate[c_.tris[i]] == c_.tris[j]; };
        std::size_t a = 0, b = n;
        for (std::size_t i = 1; i < n; ++i)
            if (length3(centre[i] - mean) > length3(centre[a] - mean)) a = i;
        for (std::size_t i = 0; i < n; ++i)
            if (!together(i, a) && (b == n || length3(centre[i] - centre[a]) > length3(centre[b] - centre[a]))) b = i;
        if (b == n) return {};
        struct Item {
            double d;
            std::uint32_t tri, side;
            bool operator>(const Item& o) const {
                if (d != o.d) return d > o.d;
                return tri != o.tri ? tri > o.tri : side > o.side;
            }
        };
        std::priority_queue<Item, std::vector<Item>, std::greater<Item>> queue;
        std::vector<std::uint8_t> label(n, 0);
        const P3 seed[2] = {s_.normal[c_.tris[a]], s_.normal[c_.tris[b]]};
        auto claim = [&](std::uint32_t i, std::uint8_t l, double d) {
            std::uint32_t both[2] = {i, i};
            const std::uint32_t mate = s_.mate[c_.tris[i]];
            if (mate != kNone && stamp_[mate] == now_) both[1] = local_[mate];
            for (int h = 0; h < (both[1] == i ? 1 : 2); ++h) label[both[h]] = l;
            for (int h = 0; h < (both[1] == i ? 1 : 2); ++h)
                for (std::uint32_t k = 0; k < 3; ++k) {
                    const std::uint32_t side = c_.tris[both[h]] * 3 + k;
                    if (!linked(side)) continue;
                    const std::uint32_t other = s_.partner[side], j = local_[other / 3];
                    if (label[j]) continue;
                    double factor = 0.2;
                    if (!(s_.flags[side] & (kDiagonal | kKeep)))
                        factor = 1 + 3 * (1 - std::min(1.0, s_.price[side] / (s_.side_length(side) + 1e-9)));
                    factor *= 1 + 2 * (1 - dot3(s_.normal[other / 3], seed[l - 1]));
                    queue.push({d + length3(centre[j] - centre[both[h]]) * factor, j, side});
                }
        };
        claim(std::uint32_t(a), 1, 0);
        claim(std::uint32_t(b), 2, 0);
        while (!queue.empty()) {
            const Item item = queue.top();
            queue.pop();
            if (label[item.tri]) continue;
            claim(item.tri, label[local_[item.side / 3]], item.d);
        }
        // the fronts meet in a zigzag: a triangle (or quad) changes side when that makes the cut cheaper
        const std::vector<std::uint8_t> grown = label;
        for (int pass = 0; pass < kSmoothPasses; ++pass) {
            bool moved = false;
            for (std::size_t i = 0; i < n; ++i) {
                std::size_t unit[2] = {i, i};
                const std::uint32_t mate = s_.mate[c_.tris[i]];
                if (mate != kNone && stamp_[mate] == now_) unit[1] = local_[mate];
                if (unit[1] < i) continue;
                const int size = unit[1] == i ? 1 : 2;
                double same = 0, other = 0;
                for (int h = 0; h < size; ++h)
                    for (std::uint32_t k = 0; k < 3; ++k) {
                        const std::uint32_t side = c_.tris[unit[h]] * 3 + k;
                        if (!linked(side)) continue;
                        const std::size_t j = local_[s_.partner[side] / 3];
                        if (j == unit[0] || j == unit[1]) continue;
                        (label[j] == label[i] ? same : other) += s_.price[side];
                    }
                if (other > same * 1.000001) {
                    const std::uint8_t to = std::uint8_t(3 - label[i]);
                    for (int h = 0; h < size; ++h) label[unit[h]] = to;
                    moved = true;
                }
            }
            if (!moved) break;
        }
        if (std::adjacent_find(label.begin(), label.end(), std::not_equal_to<>()) == label.end()) label = grown;
        std::vector<std::uint32_t> parent(n);
        for (std::size_t i = 0; i < n; ++i) parent[i] = std::uint32_t(i);
        for (std::size_t i = 0; i < n; ++i)
            for (std::uint32_t k = 0; k < 3; ++k) {
                const std::uint32_t side = c_.tris[i] * 3 + k;
                if (!linked(side)) continue;
                const std::uint32_t j = local_[s_.partner[side] / 3];
                if (label[j] == label[i]) join(parent, std::uint32_t(i), j);
            }
        std::vector<std::uint32_t> id(n, kNone);
        std::vector<std::vector<std::uint32_t>> out;
        for (std::size_t i = 0; i < n; ++i) {
            const std::uint32_t root = find_root(parent, std::uint32_t(i));
            if (id[root] == kNone) {
                id[root] = std::uint32_t(out.size());
                out.emplace_back();
            }
            out[id[root]].push_back(c_.tris[i]);
        }
        if (out.size() < 2) return {};
        return out;
    }

    // The surface area of the piece.
    double area() const {
        double sum = 0;
        for (std::uint32_t t : c_.tris) sum += s_.area[t];
        return sum;
    }

    // Whether dividing the piece's triangles into `pieces` cuts an edge `keep` names.
    bool cuts_kept(const std::vector<std::vector<std::uint32_t>>& pieces) const {
        std::vector<std::size_t> label(c_.tris.size(), 0);
        for (std::size_t p = 0; p < pieces.size(); ++p)
            for (std::uint32_t t : pieces[p]) label[local_[t]] = p;
        for (std::size_t i = 0; i < c_.tris.size(); ++i)
            for (std::uint32_t k = 0; k < 3; ++k) {
                const std::uint32_t side = c_.tris[i] * 3 + k;
                if ((s_.flags[side] & kKeep) && linked(side) && label[local_[s_.partner[side] / 3]] != label[i])
                    return true;
            }
        return false;
    }

    // Every quad and every other triangle on its own: the last resort, nothing in one of these can overlap or stretch.
    std::vector<std::vector<std::uint32_t>> units() const {
        std::vector<std::vector<std::uint32_t>> out;
        for (std::uint32_t t : c_.tris) {
            const std::uint32_t mate = s_.mate[t];
            const bool pair = mate != kNone && stamp_[mate] == now_ && !(s_.flags[t * 3] & kForced) &&
                              !(s_.flags[t * 3 + 1] & kForced) && !(s_.flags[t * 3 + 2] & kForced);
            if (!pair)
                out.push_back({t});
            else if (t < mate)
                out.push_back({t, mate});
        }
        return out;
    }

private:
    std::uint32_t farthest(P3 from) const {
        std::uint32_t best = 0;
        double far = -1;
        for (std::size_t v = 0; v < c_.pos.size(); ++v) {
            const double d = length3(c_.pos[v] - from);
            if (d > far) far = d, best = std::uint32_t(v);
        }
        return best;
    }

    Surface& s_;
    Chart c_;
    std::uint32_t now_ = 0;
    std::vector<std::uint32_t> stamp_, local_;  // per triangle: in the current piece when stamp_ == now_, and where
};

// The connected pieces of `tris` across the sides that have a partner and are not cut, in order of their first triangle.
// `parent` and `id` are room to work in, one per triangle of the mesh: made once, since a mesh may have thousands of parts.
std::vector<std::vector<std::uint32_t>> connected(const Surface& s, const std::vector<std::uint32_t>& tris,
                                                  std::vector<std::uint32_t>& parent, std::vector<std::uint32_t>& id) {
    for (std::uint32_t t : tris) {
        parent[t] = t;
        id[t] = kNone;
    }
    for (std::uint32_t t : tris)
        for (std::uint32_t k = 0; k < 3; ++k) {
            const std::uint32_t side = t * 3 + k, other = s.partner[side];
            if (other != kNone && !(s.flags[side] & kForced)) join(parent, t, other / 3);
        }
    std::vector<std::vector<std::uint32_t>> out;
    for (std::uint32_t t : tris) {
        const std::uint32_t root = find_root(parent, t);
        if (id[root] == kNone) {
            id[root] = std::uint32_t(out.size());
            out.emplace_back();
        }
        out[id[root]].push_back(t);
    }
    return out;
}

// Writes the piece's uvs into the Work, in metres. Seen from outside a triangle has a NEGATIVE area in uvs whose v grows
// downwards, so v is turned over here.
void emit(Work& w, const Chart& c, const std::vector<P2>& uv) {
    const std::int32_t chart = w.chartCount++;
    double top = 0;
    for (const P2& p : uv) top = std::max(top, p.y);
    for (std::size_t i = 0; i < c.tris.size(); ++i) {
        const std::uint32_t t = c.tris[i];
        w.chart[t] = chart;
        for (std::size_t k = 0; k < 3; ++k) {
            const P2 p = uv[c.cv[i][k]];
            w.uv[t * 3 + k] = {float(p.x), float(top - p.y)};
        }
    }
}

// Whether to halve a flat piece of `area` for its length alone: it is longer than `longest` and either a strip or a
// shape with much empty room in its box. (The halves of a long full rectangle need the same room as the whole.)
bool too_long(const std::vector<P2>& uv, double area, double longest) {
    P2 lo{1e300, 1e300}, hi{-1e300, -1e300};
    for (const P2& p : uv) {
        lo = {std::min(lo.x, p.x), std::min(lo.y, p.y)};
        hi = {std::max(hi.x, p.x), std::max(hi.y, p.y)};
    }
    const double length = std::max(hi.x - lo.x, hi.y - lo.y), width = std::min(hi.x - lo.x, hi.y - lo.y);
    return length > longest && (4 * width < length || area < 0.75 * length * width);
}

// Lays out one connected piece, cutting it into as many as it takes; `longest` is the length a flat piece should not
// pass. False when the work limit ran out.
bool lay_out(Work& w, Layout& layout, std::vector<std::uint32_t> first, double longest, std::size_t& work,
             std::size_t limit) {
    std::vector<std::vector<std::uint32_t>> stack;
    stack.push_back(std::move(first));
    std::vector<P2> uv;
    while (!stack.empty()) {
        std::vector<std::uint32_t> tris = std::move(stack.back());
        stack.pop_back();
        work += tris.size();
        if (work > limit) return false;
        layout.take(std::move(tris));
        layout.open();
        layout.open_corners();
        const Chart& c = layout.chart();
        std::vector<std::vector<std::uint32_t>> pieces;
        for (int darts = 0;; ++darts) {
            if (layout.straighten(uv)) {
                layout.finish(uv);
                if (layout.judge(uv).ok) break;
            }
            const bool flat = layout.unfold(uv);
            if (!flat && c.tris.size() > kSolveTriangles) {
                pieces = layout.sharp_pieces();
                if (pieces.empty()) pieces = layout.halves();
                if (!pieces.empty()) break;
            }
            if (!flat) layout.solve(uv);
            layout.finish(uv);
            const Layout::Verdict verdict = layout.judge(uv);
            if (verdict.ok) break;
            if (darts < kMaxDarts && verdict.badShare <= kDartShare && layout.dart(verdict.badness)) {
                work += c.tris.size();
                if (work > limit) {
                    layout.release();
                    return false;
                }
                continue;
            }
            pieces = layout.sharp_pieces();
            if (!pieces.empty()) break;
            pieces = layout.halves();
            if (!pieces.empty()) break;
            pieces = layout.units();
            if (pieces.size() > 1) break;
            pieces.clear();
            // one triangle or one quad: unfolded it has no stretch and nothing to overlap
            layout.unfold(uv);
            layout.finish(uv);
            break;
        }
        // a flat piece longer than the texture is wide would make the whole atlas twice as big: cut it in two, unless
        // that takes an edge `keep` names
        if (pieces.empty() && too_long(uv, layout.area(), longest)) {
            pieces = layout.halves();
            if (layout.cuts_kept(pieces)) pieces.clear();
        }
        if (pieces.empty()) emit(w, c, uv);
        layout.release();
        for (std::size_t i = pieces.size(); i-- > 0;) stack.push_back(std::move(pieces[i]));
    }
    return true;
}

}  // namespace

HiddenResult hidden_charts(Work& w, const HiddenRequest& request) {
    HiddenResult result;
    std::vector<std::uint32_t> parts;
    for (std::size_t p = 0; p < request.partTris.size(); ++p)
        if (!request.partTris[p].empty()) parts.push_back(std::uint32_t(p));
    if (parts.empty()) return result;
    const std::size_t triangles = w.triangle_count();
    if (triangles > kHiddenMaxTriangles) {
        result.fallback = parts;
        result.warnings.push_back(std::format(
            "uv method \"hidden\" takes meshes up to {} triangles and this one has {}: its parts were unwrapped with "
            "xatlas instead. Reduce the mesh (a `decimate` node) to use \"hidden\".",
            kHiddenMaxTriangles, triangles));
        return result;
    }

    Surface s{w, {}, {}, {}, {}, {}, {}, {}};
    s.pos.reserve(w.wpos.size());
    for (const Vec3& p : w.wpos) s.pos.push_back({double(p.x), double(p.y), double(p.z)});
    s.normal.assign(triangles, P3{0, 1, 0});
    s.area.assign(triangles, 0.0);
    s.partner.assign(triangles * 3, kNone);
    s.flags.assign(triangles * 3, 0);
    s.price.assign(triangles * 3, 0.0);
    s.mate.assign(triangles, kNone);
    for (std::uint32_t p : parts)
        for (std::uint32_t t : request.partTris[p]) {
            w.chart[t] = -2;
            const std::uint32_t a = w.corner_weld(t, 0), b = w.corner_weld(t, 1), c = w.corner_weld(t, 2);
            if (a == b || b == c || a == c) continue;
            const P3 n = cross3(s.pos[b] - s.pos[a], s.pos[c] - s.pos[a]);
            const double area = 0.5 * length3(n);
            if (!(area >= 1e-12) || !std::isfinite(area)) continue;  // no area (model_uv_measure.cpp reads none either)
            s.area[t] = area;
            s.normal[t] = unit3(n);
        }
    pair_sides(s, request.partTris);
    for (std::uint32_t side = 0; side < s.partner.size(); ++side) {
        if (s.area[side / 3] <= 0) continue;
        const auto ends = s.ends(side);
        if (has_edge(request.cuts, ends))
            s.flags[side] |= kForced;
        else if (has_edge(request.keep, ends))
            s.flags[side] |= kKeep;
    }
    find_quads(s, request.partTris);
    price_edges(s);

    Layout layout(s);
    std::size_t work = 0;
    const std::size_t limit = kWorkPerTriangle * triangles + kWorkFloor;
    bool spent = false;
    std::vector<std::uint32_t> parent(triangles), id(triangles);
    for (std::uint32_t p : parts) {
        std::vector<std::uint32_t> tris;
        for (std::uint32_t t : request.partTris[p])
            if (s.area[t] > 0) tris.push_back(t);
        if (!spent)
            for (std::vector<std::uint32_t>& piece : connected(s, tris, parent, id))
                if (!lay_out(w, layout, std::move(piece), request.longest[p], work, limit)) {
                    spent = true;
                    break;
                }
        if (spent) result.fallback.push_back(p);
    }
    if (!result.fallback.empty()) {
        std::string names;
        for (std::uint32_t p : result.fallback) names += (names.empty() ? "\"" : ", \"") + w.names[p] + "\"";
        result.warnings.push_back(
            "uv method \"hidden\" took too many tries to flatten this mesh: part " + names +
            " was unwrapped with xatlas instead. A mesh with fewer slivers and folds flattens in fewer tries.");
    }

    // the edges `keep` names that are cut all the same
    if (!request.keep.empty()) {
        struct End {
            std::uint32_t a, b, side;
        };
        std::vector<End> kept;
        for (std::uint32_t side = 0; side < s.partner.size(); ++side) {
            if (s.area[side / 3] <= 0) continue;
            if (std::binary_search(result.fallback.begin(), result.fallback.end(), w.part[side / 3])) continue;
            const auto ends = s.ends(side);
            if (has_edge(request.keep, ends)) kept.push_back({ends.first, ends.second, side});
        }
        std::sort(kept.begin(), kept.end(), [](const End& x, const End& y) {
            if (x.a != y.a) return x.a < y.a;
            return x.b != y.b ? x.b < y.b : x.side < y.side;
        });
        auto at = [&](std::uint32_t side, std::uint32_t weld) {
            const std::uint32_t t = side / 3, k = side % 3;
            return w.uv[t * 3 + (w.corner_weld(t, int(k)) == weld ? k : (k + 1) % 3)];
        };
        std::size_t cut = 0;
        for (std::size_t i = 0; i < kept.size();) {
            std::size_t j = i + 1;
            bool split = false;
            for (; j < kept.size() && kept[j].a == kept[i].a && kept[j].b == kept[i].b; ++j) {
                const std::uint32_t x = kept[i].side, y = kept[j].side;
                split = split || w.chart[x / 3] != w.chart[y / 3];
                for (std::uint32_t weld : {kept[i].a, kept[i].b})
                    split = split || length(at(x, weld) - at(y, weld)) > 1e-5f;
            }
            if (split) ++cut;
            i = j;
        }
        if (cut > 0)
            result.warnings.push_back(std::format(
                "uv.keep: {} of the edges it names were cut all the same: a piece had to be split there to lie flat, "
                "or the edge is where two parts meet (parts are always separate pieces).",
                cut));
    }
    return result;
}

void hidden_degenerate_uvs(Work& w, const std::vector<std::vector<std::uint32_t>>& partTris) {
    std::vector<char> have(w.wpos.size(), 0);
    std::vector<Vec2> uv(w.wpos.size());
    Vec2 any{};
    bool some = false;
    for (const std::vector<std::uint32_t>& tris : partTris)
        for (std::uint32_t t : tris) {
            if (w.chart[t] < 0) continue;
            for (int k = 0; k < 3; ++k) {
                const std::uint32_t v = w.corner_weld(t, k);
                if (have[v]) continue;
                have[v] = 1;
                uv[v] = w.uv[t * 3 + std::size_t(k)];
                if (!some) any = uv[v], some = true;
            }
        }
    for (const std::vector<std::uint32_t>& tris : partTris)
        for (std::uint32_t t : tris) {
            if (w.chart[t] != -2) continue;
            Vec2 c[3];
            bool all = true;
            Vec2 one = any;
            for (int k = 2; k >= 0; --k) {
                const std::uint32_t v = w.corner_weld(t, k);
                all = all && have[v];
                if (have[v]) c[k] = one = uv[v];
            }
            // corners that would give the sliver an area of texture could lie over another piece: one point instead
            if (!all || std::fabs(cross(c[1] - c[0], c[2] - c[0])) > 1e-9f) c[0] = c[1] = c[2] = one;
            for (int k = 0; k < 3; ++k) w.uv[t * 3 + std::size_t(k)] = c[k];
        }
}

}  // namespace fa::uv
