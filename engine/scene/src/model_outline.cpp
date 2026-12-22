// The `outline` operation (fa/scene/model_outline.h): a closed polygon with holes, inflated by a profile of the distance to its
// border.
//
// The mesher: the border (every edge cut to the resolution) is inserted into a Delaunay triangulation on an integer lattice, its edges
// are forced in (constraints), points inside are added (a triangular grid, and rings that follow the border where the profile bends),
// and every edge left inside that joins two border points is split. Front and back are the same triangulation at two heights, so they
// share exactly the border. The orientation test is exact (64-bit integers); the in-circle test only says yes when its rounding
// error allows it, so flipping always ends.
#include "fa/scene/model_outline.h"

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <format>
#include <functional>
#include <tuple>
#include <utility>

#include "fa/core/det_math.h"

namespace fa {

namespace {

constexpr double kCosSharp = 0.81915204428899180;  // cos 35 degrees: a border vertex that turns more keeps a hard edge
constexpr std::int64_t kSub = 8;                // lattice steps per snapping step, so that eighths of a chord are exact
constexpr double kSnapSteps = double(1 << 22);  // snapping steps along the longest side of the outline
constexpr std::size_t kMaxRingPoints = 100000;  // the points added along the border
constexpr double kRowHeight = 0.86602540378443865;     // of a triangular grid, per cell
constexpr double kMinSize = 0.001, kMaxSize = 1000.0;  // metres, the longest side of the outline
constexpr double kThinnest = 10000.0;                  // thickness >= longest side / this

// ---- plane geometry ------------------------------------------------------------------------------------------------------------

struct V2 {
    double x = 0, y = 0;
};
V2 operator+(V2 a, V2 b) { return {a.x + b.x, a.y + b.y}; }
V2 operator-(V2 a, V2 b) { return {a.x - b.x, a.y - b.y}; }
V2 operator*(V2 a, double k) { return {a.x * k, a.y * k}; }
double dot2(V2 a, V2 b) { return a.x * b.x + a.y * b.y; }
double cross2(V2 a, V2 b) { return a.x * b.y - a.y * b.x; }
double length2(V2 a) { return std::sqrt(dot2(a, a)); }
V2 unit2(V2 a) {
    const double l = length2(a);
    return l > 0 ? a * (1.0 / l) : V2{};
}

double segment_distance(V2 p, V2 a, V2 b) {
    const V2 d = b - a;
    const double l2 = dot2(d, d);
    const double t = l2 > 0 ? std::clamp(dot2(p - a, d) / l2, 0.0, 1.0) : 0.0;
    return length2(p - (a + d * t));
}

// The two segments pass through each other. An end closer than `gap` to the other's line counts as on it, not as on a side:
// for two edges along one slanted line the exact signs are rounding noise. That is a contact, not a crossing, and the check of
// points against edges refuses it.
bool segments_cross(V2 a, V2 b, V2 c, V2 d, double gap) {
    if (std::max(a.x, b.x) < std::min(c.x, d.x) || std::max(c.x, d.x) < std::min(a.x, b.x) ||
        std::max(a.y, b.y) < std::min(c.y, d.y) || std::max(c.y, d.y) < std::min(a.y, b.y))
        return false;
    const auto side = [gap](V2 from, V2 to, V2 p) {
        const double o = cross2(to - from, p - from);
        return std::fabs(o) <= gap * length2(to - from) ? 0 : o > 0 ? 1 : -1;
    };
    return side(a, b, c) * side(a, b, d) < 0 && side(c, d, a) * side(c, d, b) < 0;
}

bool inside_loop(V2 p, const ModelOutlineLoop& loop) {
    bool in = false;
    for (std::size_t i = 0, j = loop.size() - 1; i < loop.size(); j = i++) {
        const V2 a{loop[i][0], loop[i][1]}, b{loop[j][0], loop[j][1]};
        if ((a.y > p.y) != (b.y > p.y) && p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x) in = !in;
    }
    return in;
}

double signed_area(const ModelOutlineLoop& loop) {
    double twice = 0;
    const V2 o{loop[0][0], loop[0][1]};
    for (std::size_t i = 0, j = loop.size() - 1; i < loop.size(); j = i++)
        twice += cross2(V2{loop[j][0], loop[j][1]} - o, V2{loop[i][0], loop[i][1]} - o);
    return twice * 0.5;
}

struct Frame {
    double minx = 0, miny = 0, maxx = 0, maxy = 0;
    double longest() const { return std::max(maxx - minx, maxy - miny); }
};
Frame frame_of(const ModelOutlineLoop& loop) {
    Frame f{loop[0][0], loop[0][1], loop[0][0], loop[0][1]};
    for (const auto& p : loop) {
        f.minx = std::min(f.minx, p[0]), f.maxx = std::max(f.maxx, p[0]);
        f.miny = std::min(f.miny, p[1]), f.maxy = std::max(f.maxy, p[1]);
    }
    return f;
}

// The smallest gap between two things of the outline that stay two things in the mesh: the engine's model checks weld positions
// closer than about a 100000th of the model.
double min_gap(double longest, double thickness) { return 3e-5 * std::max(1.0, std::max(longest, thickness)); }

double cells_along(double length, double cell) { return std::max(1.0, std::ceil(length / cell - 1e-9)); }

// ---- the distance to the border ----------------------------------------------------------------------------------------------

class SegmentTree {
public:
    struct Segment {
        V2 a, b;
    };
    explicit SegmentTree(std::vector<Segment> segments) : segments_(std::move(segments)) {
        build(0, segments_.size(), 0);
    }
    double distance(V2 p) const {
        double best = 1e300;
        std::size_t stack[64];
        std::size_t top = 0;
        stack[top++] = 0;
        while (top > 0) {
            const Node& n = nodes_[stack[--top]];
            if (box_distance(n, p) >= best) continue;
            if (n.left == 0) {
                for (std::size_t i = n.first; i < n.first + n.count; ++i)
                    best = std::min(best, segment_distance(p, segments_[i].a, segments_[i].b));
                continue;
            }
            // the nearer child last, so it is visited first
            const bool leftFirst = box_distance(nodes_[n.left], p) <= box_distance(nodes_[n.right], p);
            stack[top++] = leftFirst ? n.right : n.left;
            stack[top++] = leftFirst ? n.left : n.right;
        }
        return best;
    }

private:
    struct Node {
        V2 lo, hi;
        std::size_t first = 0, count = 0, left = 0, right = 0;
    };
    static double box_distance(const Node& n, V2 p) {
        const double dx = std::max({n.lo.x - p.x, 0.0, p.x - n.hi.x}), dy = std::max({n.lo.y - p.y, 0.0, p.y - n.hi.y});
        return std::sqrt(dx * dx + dy * dy);
    }
    std::size_t build(std::size_t first, std::size_t last, int axis) {
        const std::size_t at = nodes_.size();
        nodes_.push_back({});
        Node n;
        n.first = first;
        n.count = last - first;
        n.lo = {1e300, 1e300};
        n.hi = {-1e300, -1e300};
        for (std::size_t i = first; i < last; ++i)
            for (const V2 p : {segments_[i].a, segments_[i].b}) {
                n.lo = {std::min(n.lo.x, p.x), std::min(n.lo.y, p.y)};
                n.hi = {std::max(n.hi.x, p.x), std::max(n.hi.y, p.y)};
            }
        if (n.count > 4) {
            const std::size_t mid = first + n.count / 2;
            std::stable_sort(segments_.begin() + std::ptrdiff_t(first), segments_.begin() + std::ptrdiff_t(last),
                             [axis](const Segment& x, const Segment& y) {
                                 return axis == 0 ? x.a.x + x.b.x < y.a.x + y.b.x : x.a.y + x.b.y < y.a.y + y.b.y;
                             });
            n.left = build(first, mid, 1 - axis);
            n.right = build(mid, last, 1 - axis);
        }
        nodes_[at] = n;
        return at;
    }
    std::vector<Segment> segments_;
    std::vector<Node> nodes_;
};

// ---- the triangulation ----------------------------------------------------------------------------------------------------------

struct Pt {
    std::int64_t x = 0, y = 0;
};
// Twice the signed area of abc: above 0 when c is left of a -> b. Exact: coordinates stay within +-2^29.
std::int64_t orient(Pt a, Pt b, Pt c) { return (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x); }

// d is inside the circle through abc (counter-clockwise). "No" whenever rounding could decide it.
bool in_circle(Pt a, Pt b, Pt c, Pt d) {
    const double adx = double(a.x - d.x), ady = double(a.y - d.y), bdx = double(b.x - d.x), bdy = double(b.y - d.y),
                 cdx = double(c.x - d.x), cdy = double(c.y - d.y);
    const double alift = adx * adx + ady * ady, blift = bdx * bdx + bdy * bdy, clift = cdx * cdx + cdy * cdy;
    const double det =
        alift * (bdx * cdy - cdx * bdy) + blift * (cdx * ady - adx * cdy) + clift * (adx * bdy - bdx * ady);
    const double permanent = (std::fabs(bdx * cdy) + std::fabs(cdx * bdy)) * alift +
                             (std::fabs(cdx * ady) + std::fabs(adx * cdy)) * blift +
                             (std::fabs(adx * bdy) + std::fabs(bdx * ady)) * clift;
    return det > 1.5e-15 * permanent;
}

struct Tri {
    int v[3] = {0, 0, 0};                   // counter-clockwise
    int n[3] = {-1, -1, -1};                // the triangle across the edge opposite v[i]
    bool fixed[3] = {false, false, false};  // that edge is a piece of the border
    bool inside = false;
};

// An incremental constrained Delaunay triangulation inside one big triangle (vertices 0, 1, 2). Points lie in [0, extent]^2.
class Triangulation {
public:
    std::vector<Pt> pts;
    std::vector<Tri> tris;

    explicit Triangulation(std::int64_t extent) : cellSize_(extent / kGrid + 1) {
        pts = {{-4 * extent, -4 * extent}, {12 * extent, -4 * extent}, {-4 * extent, 12 * extent}};
        Tri t;
        t.v[0] = 0, t.v[1] = 1, t.v[2] = 2;
        tris.push_back(t);
        vertTri_ = {0, 0, 0};
        start_.assign(std::size_t(kGrid * kGrid), 0);
    }

    struct Where {
        int tri = 0;
        int edge = -1;    // >= 0: on the edge opposite v[edge]
        int vertex = -1;  // >= 0: on that vertex
    };

    Where locate(Pt q) const {
        int cur = vertTri_[std::size_t(start_[cell_of(q)])];
        const std::size_t maxSteps = tris.size() + 16;
        for (std::size_t step = 0; step < maxSteps; ++step) {
            const Tri& t = tris[std::size_t(cur)];
            int next = -1;
            for (int k = 0; k < 3 && next < 0; ++k) {
                const int i = (k + int(step % 3)) % 3;
                if (orient(pts[std::size_t(t.v[(i + 1) % 3])], pts[std::size_t(t.v[(i + 2) % 3])], q) < 0)
                    next = t.n[i];
            }
            if (next < 0) return where(cur, q);
            cur = next;
        }
        for (int k = 0; k < int(tris.size()); ++k) {  // a walk that went round in circles
            const Tri& t = tris[std::size_t(k)];
            bool in = true;
            for (int i = 0; i < 3 && in; ++i)
                in = orient(pts[std::size_t(t.v[(i + 1) % 3])], pts[std::size_t(t.v[(i + 2) % 3])], q) >= 0;
            if (in) return where(k, q);
        }
        return where(cur, q);
    }

    // Adds `q` and keeps the triangulation Delaunay; returns its vertex (the old one when there is a vertex at `q`).
    int insert(Pt q, const Where& w) {
        if (w.vertex >= 0) return w.vertex;
        const int s = add_point(q);
        if (w.edge >= 0)
            split_edge(w.tri, w.edge, s);
        else
            split_face(w.tri, s);
        legalize();
        start_[cell_of(q)] = s;
        return s;
    }

    // Splits the edge opposite v[edge] of `tri` at `q` (on that edge).
    int split_at(Pt q, int tri, int edge) { return insert(q, {tri, edge, -1}); }

    // Makes the segment a -> b an edge (splitting it at any vertex it passes through) and marks it as border.
    bool constrain(int a, int b) {
        std::vector<std::pair<int, int>> work{{a, b}};
        std::size_t done = 0;
        while (!work.empty()) {
            const auto [u, v] = work.back();
            work.pop_back();
            if (++done > pts.size() || !constrain_one(u, v, work)) return false;
        }
        return true;
    }

    // Inside = an odd number of border edges between the triangle and the outer triangle.
    void classify() {
        std::vector<int> depth(tris.size(), -1);
        std::vector<int> level{vertTri_[0]}, next;
        depth[std::size_t(vertTri_[0])] = 0;
        for (int d = 0; !level.empty(); ++d) {
            while (!level.empty()) {
                const int t = level.back();
                level.pop_back();
                tris[std::size_t(t)].inside = d % 2 == 1;
                for (int i = 0; i < 3; ++i) {
                    const int u = tris[std::size_t(t)].n[i];
                    if (u < 0 || depth[std::size_t(u)] >= 0) continue;
                    if (tris[std::size_t(t)].fixed[i]) {
                        next.push_back(u);
                    } else {
                        depth[std::size_t(u)] = d;
                        level.push_back(u);
                    }
                }
            }
            for (int u : next)
                if (depth[std::size_t(u)] < 0) {
                    depth[std::size_t(u)] = d + 1;
                    level.push_back(u);
                }
            next.clear();
        }
    }

    // True when the edge opposite v[i] of `t` leads out of the region.
    bool on_boundary(int t, int i) const {
        const int u = tris[std::size_t(t)].n[i];
        return u < 0 || !tris[std::size_t(u)].inside;
    }

private:
    static constexpr std::int64_t kGrid = 64;

    std::size_t cell_of(Pt q) const {
        const std::int64_t x = std::clamp<std::int64_t>(q.x / cellSize_, 0, kGrid - 1),
                           y = std::clamp<std::int64_t>(q.y / cellSize_, 0, kGrid - 1);
        return std::size_t(y * kGrid + x);
    }

    Where where(int k, Pt q) const {
        const Tri& t = tris[std::size_t(k)];
        Where w;
        w.tri = k;
        for (int i = 0; i < 3; ++i) {
            const Pt p = pts[std::size_t(t.v[i])];
            if (p.x == q.x && p.y == q.y) w.vertex = t.v[i];
            if (orient(pts[std::size_t(t.v[(i + 1) % 3])], pts[std::size_t(t.v[(i + 2) % 3])], q) == 0) w.edge = i;
        }
        return w;
    }

    int add_point(Pt q) {
        pts.push_back(q);
        vertTri_.push_back(0);
        return int(pts.size()) - 1;
    }

    int index_of(int t, int vertex) const {
        const Tri& T = tris[std::size_t(t)];
        return T.v[0] == vertex ? 0 : T.v[1] == vertex ? 1 : 2;
    }
    int back_index(int u, int t) const {
        const Tri& U = tris[std::size_t(u)];
        return U.n[0] == t ? 0 : U.n[1] == t ? 1 : 2;
    }
    void repoint(int u, int from, int to) {
        if (u >= 0) tris[std::size_t(u)].n[back_index(u, from)] = to;
    }
    static Tri make(int a, int b, int c, int na, int nb, int nc, bool f0, bool f1, bool f2, bool inside) {
        Tri t;
        t.v[0] = a, t.v[1] = b, t.v[2] = c;
        t.n[0] = na, t.n[1] = nb, t.n[2] = nc;
        t.fixed[0] = f0, t.fixed[1] = f1, t.fixed[2] = f2;
        t.inside = inside;
        return t;
    }

    void split_face(int t, int s) {
        const Tri o = tris[std::size_t(t)];
        const int b = int(tris.size()), c = b + 1;
        const int v0 = o.v[0], v1 = o.v[1], v2 = o.v[2];
        repoint(o.n[1], t, b);
        repoint(o.n[2], t, c);
        tris[std::size_t(t)] = make(s, v1, v2, o.n[0], b, c, o.fixed[0], false, false, o.inside);
        tris.push_back(make(s, v2, v0, o.n[1], c, t, o.fixed[1], false, false, o.inside));
        tris.push_back(make(s, v0, v1, o.n[2], t, b, o.fixed[2], false, false, o.inside));
        vertTri_[std::size_t(s)] = t;
        vertTri_[std::size_t(v1)] = t;
        vertTri_[std::size_t(v2)] = t;
        vertTri_[std::size_t(v0)] = b;
        stack_ = {t, b, c};
    }

    void split_edge(int t, int i, int s) {
        const Tri o = tris[std::size_t(t)];
        const int u = o.n[i];
        const Tri p = tris[std::size_t(u)];
        const int j = back_index(u, t);
        const int a = o.v[i], b = o.v[(i + 1) % 3], c = o.v[(i + 2) % 3], d = p.v[j];
        const int nca = o.n[(i + 1) % 3], nab = o.n[(i + 2) % 3], nbd = p.n[(j + 1) % 3], ndc = p.n[(j + 2) % 3];
        const bool fca = o.fixed[(i + 1) % 3], fab = o.fixed[(i + 2) % 3], fbd = p.fixed[(j + 1) % 3],
                   fdc = p.fixed[(j + 2) % 3], fbc = o.fixed[i];
        const int t2 = int(tris.size()), u2 = t2 + 1;
        repoint(nca, t, t2);
        repoint(nbd, u, u2);
        tris[std::size_t(t)] = make(s, a, b, nab, u2, t2, fab, fbc, false, o.inside);
        tris.push_back(make(s, c, a, nca, t, u, fca, false, fbc, o.inside));
        tris[std::size_t(u)] = make(s, d, c, ndc, t2, u2, fdc, fbc, false, p.inside);
        tris.push_back(make(s, b, d, nbd, u, t, fbd, false, fbc, p.inside));
        vertTri_[std::size_t(s)] = t;
        vertTri_[std::size_t(a)] = t;
        vertTri_[std::size_t(b)] = t;
        vertTri_[std::size_t(c)] = t2;
        vertTri_[std::size_t(d)] = u;
        stack_ = {t, t2, u, u2};
    }

    // Replaces the edge bc shared by t = (a, b, c) and its neighbour (d, c, b) with ad: t becomes (a, b, d), the neighbour (a, d, c).
    void flip(int t, int i) {
        const Tri o = tris[std::size_t(t)];
        const int u = o.n[i];
        const Tri p = tris[std::size_t(u)];
        const int j = back_index(u, t);
        const int a = o.v[i], b = o.v[(i + 1) % 3], c = o.v[(i + 2) % 3], d = p.v[j];
        const int nca = o.n[(i + 1) % 3], nab = o.n[(i + 2) % 3], nbd = p.n[(j + 1) % 3], ndc = p.n[(j + 2) % 3];
        const bool fca = o.fixed[(i + 1) % 3], fab = o.fixed[(i + 2) % 3], fbd = p.fixed[(j + 1) % 3],
                   fdc = p.fixed[(j + 2) % 3];
        repoint(nbd, u, t);
        repoint(nca, t, u);
        tris[std::size_t(t)] = make(a, b, d, nbd, u, nab, fbd, false, fab, o.inside);
        tris[std::size_t(u)] = make(a, d, c, ndc, nca, t, fdc, fca, false, p.inside);
        vertTri_[std::size_t(a)] = t;
        vertTri_[std::size_t(b)] = t;
        vertTri_[std::size_t(c)] = u;
        vertTri_[std::size_t(d)] = t;
    }

    // Whether flipping the edge opposite v[i] leaves two triangles the right way round; `d` is the vertex across it.
    bool convex(int t, int i, int& d) const {
        const Tri& T = tris[std::size_t(t)];
        const int u = T.n[i];
        if (u < 0) return false;
        d = tris[std::size_t(u)].v[back_index(u, t)];
        const Pt a = pts[std::size_t(T.v[i])], b = pts[std::size_t(T.v[(i + 1) % 3])],
                 c = pts[std::size_t(T.v[(i + 2) % 3])], q = pts[std::size_t(d)];
        return orient(a, b, q) > 0 && orient(a, q, c) > 0;
    }
    bool wants_flip(int t, int i) const {
        const Tri& T = tris[std::size_t(t)];
        int d = 0;
        if (T.fixed[i] || T.n[i] < 0 || tris[std::size_t(T.n[i])].inside != T.inside || !convex(t, i, d)) return false;
        return in_circle(pts[std::size_t(T.v[0])], pts[std::size_t(T.v[1])], pts[std::size_t(T.v[2])],
                         pts[std::size_t(d)]);
    }

    // After a split: every triangle on the stack has the new point as v[0].
    void legalize() {
        while (!stack_.empty()) {
            const int t = stack_.back();
            stack_.pop_back();
            if (!wants_flip(t, 0)) continue;
            const int u = tris[std::size_t(t)].n[0];
            flip(t, 0);
            stack_.push_back(t);
            stack_.push_back(u);
        }
    }

    // The edge {a, b} as (triangle, index of the opposite vertex); triangle -1 when there is none.
    std::pair<int, int> find_edge(int a, int b) const {
        if (a < 3) std::swap(a, b);  // the turn around a corner of the outer triangle does not close
        const int first = vertTri_[std::size_t(a)];
        int t = first;
        do {
            const int k = index_of(t, a);
            const Tri& T = tris[std::size_t(t)];
            if (T.v[(k + 1) % 3] == b) return {t, (k + 2) % 3};
            if (T.v[(k + 2) % 3] == b) return {t, (k + 1) % 3};
            t = T.n[(k + 1) % 3];
        } while (t != first && t >= 0);
        return {-1, 0};
    }

    bool mark(int a, int b) {
        const auto [t, i] = find_edge(a, b);
        if (t < 0) return false;
        tris[std::size_t(t)].fixed[i] = true;
        const int u = tris[std::size_t(t)].n[i];
        if (u >= 0) tris[std::size_t(u)].fixed[back_index(u, t)] = true;
        return true;
    }

    bool crosses(int a, int b, int c, int d) const {
        if (c == a || c == b || d == a || d == b) return false;
        const Pt A = pts[std::size_t(a)], B = pts[std::size_t(b)], C = pts[std::size_t(c)], D = pts[std::size_t(d)];
        const std::int64_t o1 = orient(A, B, C), o2 = orient(A, B, D), o3 = orient(C, D, A), o4 = orient(C, D, B);
        return ((o1 > 0 && o2 < 0) || (o1 < 0 && o2 > 0)) && ((o3 > 0 && o4 < 0) || (o3 < 0 && o4 > 0));
    }

    // One segment (Sloan's edge flipping). A vertex on the segment splits it: the two halves go back on `work`.
    bool constrain_one(int a, int b, std::vector<std::pair<int, int>>& work) {
        if (a == b || mark(a, b)) return true;
        const Pt A = pts[std::size_t(a)], B = pts[std::size_t(b)];
        const int first = vertTri_[std::size_t(a)];
        int t = first, start = -1, p1 = -1, p2 = -1, opposite = 0;
        do {
            const int k = index_of(t, a);
            const Tri& T = tris[std::size_t(t)];
            const int q1 = T.v[(k + 1) % 3], q2 = T.v[(k + 2) % 3];
            const Pt Q1 = pts[std::size_t(q1)];
            const std::int64_t o1 = orient(A, Q1, B);
            if (o1 == 0 && (Q1.x - A.x) * (B.x - A.x) + (Q1.y - A.y) * (B.y - A.y) > 0) {
                work.push_back({a, q1});
                work.push_back({q1, b});
                return true;
            }
            if (o1 > 0 && orient(A, pts[std::size_t(q2)], B) < 0) {
                start = t, p1 = q1, p2 = q2, opposite = k;
                break;
            }
            t = T.n[(k + 1) % 3];
        } while (t != first && t >= 0);
        if (start < 0) return false;

        std::vector<std::pair<int, int>> crossed{{p1, p2}};
        int cur = start, edge = opposite;
        for (std::size_t step = 0;; ++step) {
            const int u = tris[std::size_t(cur)].n[edge];
            if (u < 0 || step > tris.size()) return false;
            const int d = tris[std::size_t(u)].v[back_index(u, cur)];
            if (d == b) break;
            const std::int64_t side = orient(A, B, pts[std::size_t(d)]);
            if (side == 0) {
                work.push_back({a, d});
                work.push_back({d, b});
                return true;
            }
            const int drop = side > 0 ? p2 : p1;  // p1 is right of a -> b, p2 left of it
            (side > 0 ? p2 : p1) = d;
            cur = u;
            edge = index_of(u, drop);
            crossed.push_back({p1, p2});
        }

        std::vector<std::pair<int, int>> made;
        const std::size_t limit = 64 + 8 * crossed.size() * crossed.size();
        for (std::size_t head = 0; head < crossed.size(); ++head) {
            if (head > limit) return false;
            const auto [x, y] = crossed[head];
            const auto [tri, i] = find_edge(x, y);
            if (tri < 0) return false;
            int d = 0;
            if (!convex(tri, i, d)) {
                crossed.push_back({x, y});
                continue;
            }
            const int apex = tris[std::size_t(tri)].v[i];
            flip(tri, i);
            if (crosses(a, b, apex, d))
                crossed.push_back({apex, d});
            else
                made.push_back({apex, d});
        }
        if (!mark(a, b)) return false;
        for (int pass = 0; pass < 8; ++pass) {  // back to Delaunay around the new edge
            bool changed = false;
            for (auto& [x, y] : made) {
                const auto [tri, i] = find_edge(x, y);
                int d = 0;
                if (tri < 0 || tris[std::size_t(tri)].fixed[i] || !convex(tri, i, d)) continue;
                const Tri& T = tris[std::size_t(tri)];
                if (!in_circle(pts[std::size_t(T.v[0])], pts[std::size_t(T.v[1])], pts[std::size_t(T.v[2])],
                               pts[std::size_t(d)]))
                    continue;
                const int apex = T.v[i];
                flip(tri, i);
                x = apex, y = d;
                changed = true;
            }
            if (!changed) break;
        }
        return true;
    }

    std::int64_t cellSize_;
    std::vector<int> vertTri_;  // a triangle of each vertex
    std::vector<int> start_;    // per cell of a coarse grid: the last vertex added there, where a walk starts
    std::vector<int> stack_;
};

// ---- the profiles ----------------------------------------------------------------------------------------------------------------

double profile_height(const ModelOutlineProfile& p, double t) {
    switch (p.kind) {
        case ModelOutlineProfile::Kind::Round: return std::sqrt(t * (2 - t));
        case ModelOutlineProfile::Kind::Cone: return t;
        case ModelOutlineProfile::Kind::Smooth: return t * t * (3 - 2 * t);
        case ModelOutlineProfile::Kind::Flat: return 1;
        case ModelOutlineProfile::Kind::Curve: {
            std::size_t i = 1;
            while (i + 1 < p.curve.size() && p.curve[i][0] < t) ++i;
            const double t0 = p.curve[i - 1][0], t1 = p.curve[i][0];
            const double k = t1 > t0 ? std::clamp((t - t0) / (t1 - t0), 0.0, 1.0) : 0.0;
            return p.curve[i - 1][1] + (p.curve[i][1] - p.curve[i - 1][1]) * k;
        }
        case ModelOutlineProfile::Kind::Mirror:
        case ModelOutlineProfile::Kind::Plane: break;
    }
    return 0;
}

// The distances from the border (in shares of the width, above 0) where a profile bends, so that rows of points can follow them. A
// bevel (a `width`) can be only a cell or two wide: a curved one gets rows of its own all the way up.
void profile_bends(const ModelOutlineProfile& p, bool widthGiven, std::vector<double>& out) {
    using Kind = ModelOutlineProfile::Kind;
    if (p.kind == Kind::Curve) {
        for (const auto& point : p.curve)
            if (point[0] > 0 && (point[0] < 1 || widthGiven)) out.push_back(point[0]);
    } else if (widthGiven && p.kind == Kind::Cone) {
        out.push_back(1);
    } else if (widthGiven && p.kind == Kind::Smooth) {
        out.insert(out.end(), {0.25, 0.5, 0.75, 1.0});
    } else if (widthGiven && p.kind == Kind::Round) {
        out.insert(out.end(), {0.1, 0.35, 0.65, 1.0});
    }
}

// ---- the build --------------------------------------------------------------------------------------------------------------------

struct Border {
    V2 m;          // the inward direction at the vertex (between the inward normals of its two edges)
    V2 inN, outN;  // the inward normal of the edge that arrives and of the one that leaves
    bool sharp = false;
};

// The inward normals of the two edges at a border vertex (the region is on the left of prev -> here -> next).
Border border_of(V2 prev, V2 here, V2 next) {
    const V2 e0 = unit2(here - prev), e1 = unit2(next - here);
    Border b;
    b.inN = {-e0.y, e0.x};
    b.outN = {-e1.y, e1.x};
    b.sharp = dot2(e0, e1) < kCosSharp;
    const V2 sum = b.inN + b.outN;
    if (length2(sum) > 0.2)
        b.m = unit2(sum);
    else  // a needle: the normals cancel, the edges give the direction
        b.m = unit2(cross2(e0, e1) > 0 ? e1 - e0 : e0 - e1);
    return b;
}

// The cross product of two sides of a triangle, in double.
std::array<double, 3> cross_of(Vec3 a, Vec3 b, Vec3 c) {
    const double ux = double(b.x) - a.x, uy = double(b.y) - a.y, uz = double(b.z) - a.z;
    const double vx = double(c.x) - a.x, vy = double(c.y) - a.y, vz = double(c.z) - a.z;
    return {uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx};
}

// ---- slivers ---------------------------------------------------------------------------------------------------------------------

// Short edges of a drawing can leave triangles with almost no area (on the faces, or on the wall below a short border edge), which a
// model check drops as degenerate and then finds the mesh open. A sliver's longest edge is flipped or covered by a point of its
// neighbour, or one of its inner points steps aside; a sliver on the border has its shortest edge made into one point, which moves
// the outline by that edge at most. Every
// step keeps the mesh a manifold, with no new inner edge from border to border unless `chords` says those are fine (a prism).
// "Thin" is measured on the two faces as they will stand: a small triangle on a steep part of a face is a large one in space.
class SliverCleanup {
public:
    std::vector<std::array<int, 3>>& tris;  // a removed one is {-1, -1, -1}

    // The heights of a point on the front and the back face, in lattice units; `border` says it is on the outline.
    using Lift = std::function<std::array<double, 2>(Pt, bool border)>;

    // `area`: the smallest twice-area wanted, in lattice units; `wall`: the length a border edge needs for its wall (0 = no wall);
    // `reach`: the longest edge that may become a point.
    SliverCleanup(std::vector<std::array<int, 3>>& t, std::vector<Pt>& pts, double area, double wall, double reach,
                  bool chords, Lift lift)
        : tris(t), pts_(pts), area_(area), wall_(wall), reach_(reach), chords_(chords), lift_(std::move(lift)),
          of_(pts.size()) {
        for (std::size_t n = 0; n < tris.size(); ++n)
            for (int v : tris[n]) of_[std::size_t(v)].push_back(int(n));
    }

    // Returns how many triangles are still thinner than a model check accepts (half the area asked for here), on the faces or on the
    // wall below a short border edge.
    std::size_t run() {
        std::vector<int> todo;
        for (int n = int(tris.size()) - 1; n >= 0; --n)
            if (bad(n)) todo.push_back(n);
        std::size_t left = 4 * tris.size();
        while (!todo.empty() && left > 0) {
            const int n = todo.back();
            todo.pop_back();
            if (tris[std::size_t(n)][0] < 0 || !bad(n)) continue;
            --left;
            // a step aside that does not mend everything around the point comes last: repeating it would creep forever
            if (!nudge(n, todo, area_) && !open_up(n, todo) && !collapse(n, todo)) nudge(n, todo, 0);
        }
        std::size_t slivers = 0;
        for (std::size_t n = 0; n < tris.size(); ++n)
            if (tris[n][0] >= 0 && (thin(tris[n], 0.5 * area_) || short_border(int(n), 0.5 * wall_))) ++slivers;
        std::erase_if(tris, [](const std::array<int, 3>& t) { return t[0] < 0; });  // the lists of `of_` end here
        return slivers;
    }

private:
    double area2(int a, int b, int c) const {
        return double(orient(pts_[std::size_t(a)], pts_[std::size_t(b)], pts_[std::size_t(c)]));
    }
    double length_of(int a, int b) const {
        return det::f64::hypot(double(pts_[std::size_t(a)].x - pts_[std::size_t(b)].x),
                               double(pts_[std::size_t(a)].y - pts_[std::size_t(b)].y));
    }
    static bool has(const std::array<int, 3>& t, int v) { return t[0] == v || t[1] == v || t[2] == v; }

    // The triangles on the edge a-b (one for the border, two inside), leaving out `skip`.
    int other(int a, int b, int skip) const {
        for (int n : of_[std::size_t(a)])
            if (n != skip && has(tris[std::size_t(n)], b)) return n;
        return -1;
    }
    bool border(int v) const {
        for (int n : of_[std::size_t(v)])
            for (int w : tris[std::size_t(n)])
                if (w != v && other(v, w, n) < 0) return true;
        return false;
    }
    bool joined(int a, int b) const { return other(a, b, -1) >= 0; }

    // Whether the triangle has less than twice-area `wanted` on one of the faces.
    bool thin(const std::array<int, 3>& t, double wanted) const {
        const double flat = area2(t[0], t[1], t[2]);
        if (flat > wanted) return false;  // a face is never smaller than the triangle seen from above
        if (flat <= 0) return true;
        std::array<std::array<double, 2>, 3> z;
        for (int i = 0; i < 3; ++i) z[i] = lift_(pts_[std::size_t(t[i])], border(t[i]));
        const Pt a = pts_[std::size_t(t[0])], b = pts_[std::size_t(t[1])], c = pts_[std::size_t(t[2])];
        const double ux = double(b.x - a.x), uy = double(b.y - a.y), vx = double(c.x - a.x), vy = double(c.y - a.y);
        for (int s = 0; s < 2; ++s) {
            const double uz = z[1][s] - z[0][s], vz = z[2][s] - z[0][s];
            const double x = uy * vz - uz * vy, y = uz * vx - ux * vz;
            if (x * x + y * y + flat * flat <= wanted * wanted) return true;
        }
        return false;
    }

    // Whether the triangle has a border edge shorter than `wanted`: the wall below it would be a sliver.
    bool short_border(int n, double wanted) const {
        const auto& t = tris[std::size_t(n)];
        for (int i = 0; i < 3 && wanted > 0; ++i)
            if (length_of(t[i], t[(i + 1) % 3]) < wanted && other(t[i], t[(i + 1) % 3], n) < 0) return true;
        return false;
    }

    bool bad(int n) const { return thin(tris[std::size_t(n)], area_) || short_border(n, wall_); }

    // Takes the sliver's longest edge away: flips it, or when that is not allowed (it would join two border points) or does not
    // help, puts a point inside the triangle on the other side and joins it to the four corners.
    bool open_up(int n, std::vector<int>& todo) {
        const auto t = tris[std::size_t(n)];
        int k = 0;  // t[k] is opposite the longest edge
        for (int i = 1; i < 3; ++i)
            if (length_of(t[(i + 1) % 3], t[(i + 2) % 3]) > length_of(t[(k + 1) % 3], t[(k + 2) % 3])) k = i;
        const int c = t[k], a = t[(k + 1) % 3], b = t[(k + 2) % 3];
        const int u = other(a, b, n);
        if (u < 0) return false;
        int d = -1;
        for (int v : tris[std::size_t(u)])
            if (v != a && v != b) d = v;
        const double now = area2(c, a, b);
        if (now >= area_) return false;
        if (area2(c, a, d) > now && area2(c, d, b) > now && !joined(c, d) && (chords_ || !(border(c) && border(d)))) {
            tris[std::size_t(n)] = {c, a, d};
            tris[std::size_t(u)] = {c, d, b};
            std::erase(of_[std::size_t(b)], n);
            std::erase(of_[std::size_t(a)], u);
            of_[std::size_t(c)].push_back(u);
            of_[std::size_t(d)].push_back(n);
            todo.push_back(n);
            todo.push_back(u);
            return true;
        }
        const Pt A = pts_[std::size_t(a)], B = pts_[std::size_t(b)], D = pts_[std::size_t(d)];
        for (const int w : {1, 2, 4}) {  // the middle of that triangle, else nearer to its far corner
            const Pt q{(A.x + B.x + w * D.x) / (2 + w), (A.y + B.y + w * D.y) / (2 + w)};
            const int g = int(pts_.size());
            pts_.push_back(q);
            if (std::min({area2(g, c, a), area2(g, a, d), area2(g, d, b), area2(g, b, c)}) <= now) {
                pts_.pop_back();
                continue;
            }
            const int m = int(tris.size()), o = m + 1;
            tris[std::size_t(n)] = {g, c, a};
            tris[std::size_t(u)] = {g, a, d};
            tris.push_back({g, d, b});
            tris.push_back({g, b, c});
            of_.push_back({n, u, m, o});
            std::erase(of_[std::size_t(b)], n);
            std::erase(of_[std::size_t(b)], u);
            std::erase(of_[std::size_t(d)], u);
            of_[std::size_t(b)].insert(of_[std::size_t(b)].end(), {m, o});
            of_[std::size_t(c)].push_back(o);
            of_[std::size_t(d)].insert(of_[std::size_t(d)].end(), {u, m});
            todo.insert(todo.end(), {n, u, m, o});
            return true;
        }
        return false;
    }

    // Moves an inner point of the sliver a little, when that makes the smallest triangle around it larger and at least `wanted`:
    // first away from the line of the other two, then an eighth of a turn further each time; the best place wins.
    bool nudge(int n, std::vector<int>& todo, double wanted) {
        const auto t = tris[std::size_t(n)];
        if (area2(t[0], t[1], t[2]) >= area_) return false;
        for (int i = 0; i < 3; ++i) {
            const int v = t[i];
            if (border(v)) continue;
            const Pt from = pts_[std::size_t(v)], a = pts_[std::size_t(t[(i + 1) % 3])],
                     b = pts_[std::size_t(t[(i + 2) % 3])];
            double x = double(a.y - b.y),
                   y = double(b.x - a.x);  // the direction in which this triangle's area grows fastest
            const double length = det::f64::hypot(x, y);
            if (length <= 0) continue;
            x /= length, y /= length;
            const double least = smallest(v), needed = (area_ - area2(t[0], t[1], t[2])) / length;
            Pt best = from;
            double most = least;
            for (int turn = 0; turn < 8; ++turn) {
                for (double step = 16 * needed; step > needed / 16; step *= 0.5) {
                    pts_[std::size_t(v)] = {from.x + std::llround(x * step), from.y + std::llround(y * step)};
                    if (const double s = smallest(v); s > most) most = s, best = pts_[std::size_t(v)];
                }
                std::tie(x, y) = std::make_pair((x - y) * 0.7071067811865476, (x + y) * 0.7071067811865476);
            }
            if (most <= least || most < wanted) {
                pts_[std::size_t(v)] = from;
                continue;
            }
            pts_[std::size_t(v)] = best;
            for (int m : of_[std::size_t(v)]) todo.push_back(m);
            return true;
        }
        return false;
    }

    // The smallest twice-area of the triangles at a point (negative: one is folded over).
    double smallest(int v) const {
        double least = 1e300;
        for (int m : of_[std::size_t(v)]) {
            const auto& t = tris[std::size_t(m)];
            least = std::min(least, area2(t[0], t[1], t[2]));
        }
        return least;
    }

    bool collapse(int n, std::vector<int>& todo) {
        const auto t = tris[std::size_t(n)];
        std::array<int, 3> order{0, 1, 2};
        std::stable_sort(order.begin(), order.end(), [&](int x, int y) {
            return length_of(t[x], t[(x + 1) % 3]) < length_of(t[y], t[(y + 1) % 3]);
        });
        for (int i : order) {
            int keep = t[i], gone = t[(i + 1) % 3];
            if (length_of(keep, gone) > reach_) break;
            if (border(gone) && !border(keep)) std::swap(keep, gone);
            if (try_collapse(keep, gone, todo) || (border(gone) && try_collapse(gone, keep, todo))) return true;
        }
        return false;
    }

    // Moves `gone` onto `keep`, unless that would fold a triangle or pinch the surface.
    bool try_collapse(int keep, int gone, std::vector<int>& todo) {
        const bool outer = border(gone);
        if (outer && (!border(keep) || other(keep, gone, other(keep, gone, -1)) >= 0)) return false;
        for (int n : of_[std::size_t(gone)]) {
            const auto& t = tris[std::size_t(n)];
            for (int x : t) {
                if (x == gone || x == keep) continue;
                // a neighbour of both must close a triangle with the edge; a new neighbour of a border point must be inside
                if (joined(keep, x)) {
                    bool apex = false;
                    for (int m : of_[std::size_t(gone)])
                        apex = apex || (has(tris[std::size_t(m)], keep) && has(tris[std::size_t(m)], x));
                    if (!apex) return false;
                } else if (!chords_ && !outer && border(keep) && border(x)) {
                    return false;
                }
            }
            if (has(t, keep)) continue;
            std::array<int, 3> moved = t;
            for (int& v : moved)
                if (v == gone) v = keep;
            if (area2(moved[0], moved[1], moved[2]) <= 0) return false;
        }
        const std::vector<int> around = of_[std::size_t(gone)];
        for (int n : around) {
            auto& t = tris[std::size_t(n)];
            if (has(t, keep)) {
                for (int v : t)
                    if (v != gone) std::erase(of_[std::size_t(v)], n);
                t = {-1, -1, -1};
                continue;
            }
            for (int& v : t)
                if (v == gone) v = keep;
            of_[std::size_t(keep)].push_back(n);
        }
        of_[std::size_t(gone)].clear();
        for (int n : of_[std::size_t(keep)]) todo.push_back(n);
        return true;
    }

    std::vector<Pt>& pts_;
    double area_, wall_, reach_;
    bool chords_;
    Lift lift_;
    std::vector<std::vector<int>> of_;  // the triangles at each point
};

class Builder {
public:
    Builder(const ModelOutlineOp& op, int resolution)
        : op_(op), frame_(frame_of(op.points)), longest_(frame_.longest()), unit_(longest_ / kSnapSteps / double(kSub)),
          cell_(longest_ / resolution), gap_(min_gap(longest_, op.thickness)), cdt_(std::int64_t(1 << 22) * kSub) {}

    // The mesh, and in `slivers` how many of its triangles are too thin for a model check.
    ModelMesh build(std::size_t& slivers) {
        slivers = 0;
        if (!add_border()) return {};
        const SegmentTree tree(segments_);
        cdt_.classify();
        add_rings(tree);
        add_grid(tree);
        peel();
        mark_border();
        // front and back of a prism never share a point, so an edge across it does no harm
        if (!prism()) split_chords(tree);
        ModelMesh mesh = emit(tree);
        slivers = slivers_;
        return mesh;
    }

private:
    bool prism() const {
        using Kind = ModelOutlineProfile::Kind;
        const Kind back = op_.back.kind == Kind::Mirror ? op_.front.kind : op_.back.kind;
        return op_.front.kind == Kind::Flat && (back == Kind::Flat || back == Kind::Plane);
    }

    Pt snap(V2 p) const {
        return {std::llround((p.x - frame_.minx) / longest_ * kSnapSteps) * kSub,
                std::llround((p.y - frame_.miny) / longest_ * kSnapSteps) * kSub};
    }
    V2 world(Pt p) const { return {frame_.minx + double(p.x) * unit_, frame_.miny + double(p.y) * unit_}; }
    V2 at(int v) const { return world(cdt_.pts[std::size_t(v)]); }

    // The edges of the outline, cut to the resolution, as constraints. Each border vertex remembers which edges it lies on.
    bool add_border() {
        struct Point {
            V2 p;
            int e0, e1;
        };
        std::vector<Point> points;
        std::vector<std::pair<std::size_t, std::size_t>> loops;  // [first, last) in `points`
        int edge = 0;
        auto loop = [&](const ModelOutlineLoop& source, bool hole) {
            std::vector<V2> p;
            for (const auto& q : source) p.push_back({q[0], q[1]});
            if ((signed_area(source) > 0) == hole) std::reverse(p.begin(), p.end());  // the region stays on the left
            const std::size_t first = points.size(), n = p.size();
            const int base = edge;
            for (std::size_t i = 0; i < n; ++i) {
                const V2 a = p[i], b = p[(i + 1) % n], prev = p[(i + n - 1) % n], after = p[(i + 2) % n];
                segments_.push_back({a, b});
                points.push_back({a, base + int((i + n - 1) % n), base + int(i)});
                const int parts = int(cells_along(length2(b - a), cell_));
                for (int k = 1; k < parts; ++k) {
                    const V2 q = a + (b - a) * (double(k) / parts);
                    // next to a needle-sharp corner the other edge is too near for a point of its own
                    if (length2(q - a) < gap_ || length2(q - b) < gap_ || segment_distance(q, prev, a) < gap_ ||
                        segment_distance(q, b, after) < gap_)
                        continue;
                    points.push_back({q, base + int(i), -1});
                }
            }
            edge += int(n);
            loops.push_back({first, points.size()});
        };
        loop(op_.points, false);
        for (const ModelOutlineLoop& hole : op_.holes) loop(hole, true);

        // inserted in bit-reversed order: points in the order of a curve would make every insertion flip everything before it
        int bits = 0;
        while ((std::size_t(1) << bits) < points.size()) ++bits;
        std::vector<int> id(points.size(), -1);
        for (std::size_t k = 0; k < (std::size_t(1) << bits); ++k) {
            std::size_t r = 0;
            for (int b = 0; b < bits; ++b) r |= ((k >> b) & 1u) << (bits - 1 - b);
            if (r >= points.size()) continue;
            const Pt q = snap(points[r].p);
            id[r] = cdt_.insert(q, cdt_.locate(q));
        }
        edges_.assign(cdt_.pts.size(), {-1, -1});
        for (std::size_t i = 0; i < points.size(); ++i) edges_[std::size_t(id[i])] = {points[i].e0, points[i].e1};
        for (const auto& [first, last] : loops) {
            std::vector<int> ids(id.begin() + std::ptrdiff_t(first), id.begin() + std::ptrdiff_t(last));
            for (std::size_t i = 0; i < ids.size(); ++i)
                if (!cdt_.constrain(ids[i], ids[(i + 1) % ids.size()])) return false;
            loopIds_.push_back(std::move(ids));
        }
        return true;
    }

    // A point inside the outline, unless a vertex is within `keep` of it.
    bool add_inside(V2 p, double keep) {
        const Pt q = snap(p);
        const auto where = cdt_.locate(q);
        const Tri& t = cdt_.tris[std::size_t(where.tri)];
        if (!t.inside || where.vertex >= 0) return false;
        if (where.edge >= 0 && t.fixed[where.edge]) return false;
        for (int v : t.v)
            if (v > 2 && length2(at(v) - world(q)) < keep) return false;
        cdt_.insert(q, where);
        return true;
    }

    // Rows of points that follow the border: just inside it for the round profile (which starts upright), and where a profile bends.
    void add_rings(const SegmentTree& tree) {
        using Kind = ModelOutlineProfile::Kind;
        double width = op_.width;
        if (width <= 0 && (op_.front.kind == Kind::Curve || op_.back.kind == Kind::Curve))
            width = largest_grid_distance(tree);
        std::vector<double> bends;
        profile_bends(op_.front, op_.width > 0, bends);
        profile_bends(op_.back, op_.width > 0, bends);
        for (double& b : bends) b *= width;
        if (op_.front.kind == Kind::Round || op_.back.kind == Kind::Round) bends.push_back(0.2 * cell_);
        std::sort(bends.begin(), bends.end());
        double last = 0;
        std::size_t added = 0;
        for (double r : bends) {
            if (r < 4 * gap_ || r - last < 4 * gap_ || r >= longest_) continue;
            last = r;
            for (const std::vector<int>& loop : loopIds_) {
                const std::size_t n = loop.size();
                V2 previous{1e300, 1e300};
                for (std::size_t i = 0; i < n && added < kMaxRingPoints; ++i) {
                    const Border b = border_of(at(loop[(i + n - 1) % n]), at(loop[i]), at(loop[(i + 1) % n]));
                    const V2 p = at(loop[i]) + b.m * (r / std::max(dot2(b.m, b.inN), 0.35));
                    if (length2(p - previous) < std::max(4 * gap_, 0.25 * cell_)) continue;
                    if (tree.distance(p) < 0.85 * r) continue;  // another part of the border is nearer
                    if (!add_inside(p, std::max(4 * gap_, std::min(0.25 * cell_, 0.6 * r)))) continue;
                    previous = p;
                    ++added;
                    rings_.push_back(r);
                }
            }
        }
        std::sort(rings_.begin(), rings_.end());
        rings_.erase(std::unique(rings_.begin(), rings_.end()), rings_.end());
    }

    // The points of the triangular grid, row by row and back and forth, centred on the outline.
    template <class F>
    void for_grid(F&& f) const {
        const double cx = (frame_.minx + frame_.maxx) * 0.5, cy = (frame_.miny + frame_.maxy) * 0.5;
        const double row = cell_ * kRowHeight;
        const int ny = int((frame_.maxy - frame_.miny) * 0.5 / row) + 1;
        const int nx = int((frame_.maxx - frame_.minx) * 0.5 / cell_) + 1;
        for (int j = -ny; j <= ny; ++j)
            for (int k = -nx - 1; k <= nx; ++k) {
                const int i = (j & 1) ? -1 - k : k;
                const V2 p{cx + (i + ((j & 1) ? 0.5 : 0.0)) * cell_, cy + j * row};
                if (p.x > frame_.minx && p.x < frame_.maxx && p.y > frame_.miny && p.y < frame_.maxy) f(p);
            }
    }

    double largest_grid_distance(const SegmentTree& tree) const {
        double best = 0;
        for_grid([&](V2 p) {
            if (cdt_.tris[std::size_t(cdt_.locate(snap(p)).tri)].inside) best = std::max(best, tree.distance(p));
        });
        return best;
    }

    // How far `p` (at distance `d` from the border) is from the medial axis going straight away from the border: the step onto
    // it when that is at most `reach`, else nothing.
    V2 to_ridge(const SegmentTree& tree, V2 p, double d, double reach) const {
        const double e = cell_ * 1e-3;
        const V2 g{tree.distance({p.x + e, p.y}) - tree.distance({p.x - e, p.y}),
                   tree.distance({p.x, p.y + e}) - tree.distance({p.x, p.y - e})};
        if (length2(g) <= 0) return {0, 0};
        const V2 u = g * (1.0 / length2(g));
        const auto rising = [&](double t) { return tree.distance(p + u * t) >= d + t * (1 - 1e-4); };
        if (rising(reach)) return {0, 0};
        double low = 0, high = reach;
        for (int i = 0; i < 16; ++i) {
            const double middle = (low + high) / 2;
            (rising(middle) ? low : high) = middle;
        }
        return u * low;
    }

    void add_grid(const SegmentTree& tree) {
        // Where the height still changes, a point next to the medial axis steps onto it: the crest of the solid then runs
        // through points, not between them (which shows as stairs in its silhouette).
        const bool prism =
            op_.front.kind == ModelOutlineProfile::Kind::Flat &&
            (op_.back.kind == ModelOutlineProfile::Kind::Flat || op_.back.kind == ModelOutlineProfile::Kind::Plane ||
             op_.back.kind == ModelOutlineProfile::Kind::Mirror);
        for_grid([&](V2 p) {
            if (!cdt_.tris[std::size_t(cdt_.locate(snap(p)).tri)].inside) return;
            double d = tree.distance(p);
            if (d < 0.2 * cell_) return;
            bool moved = false;
            if (!prism && (op_.width <= 0 || d < op_.width)) {
                const V2 step = to_ridge(tree, p, d, 0.55 * cell_);
                if (length2(step) > 0) {
                    p = p + step;
                    d = tree.distance(p);
                    moved = true;
                }
            }
            if (d < (moved ? 0.25 : 0.6) * cell_) return;
            for (double r : rings_)
                if (std::fabs(d - r) < std::min(0.35 * cell_, 0.5 * r)) return;
            add_inside(p, (moved ? 0.35 : 0.25) * cell_);
        });
    }

    bool on_one_edge(const Tri& t) const {
        for (int k = 0; k < 3; ++k)
            if (std::size_t(t.v[k]) >= edges_.size()) return false;
        for (const int e : {edges_[std::size_t(t.v[0])][0], edges_[std::size_t(t.v[0])][1]}) {
            if (e < 0) continue;
            const auto has = [&](int v) { return edges_[std::size_t(v)][0] == e || edges_[std::size_t(v)][1] == e; };
            if (has(t.v[1]) && has(t.v[2])) return true;
        }
        return false;
    }

    // Snapping can leave a triangle without area between a slanted edge and the points that cut it; it is not part of the solid.
    void peel() {
        std::vector<int> todo;
        for (int t = 0; t < int(cdt_.tris.size()); ++t)
            if (cdt_.tris[std::size_t(t)].inside) todo.push_back(t);
        while (!todo.empty()) {
            const int t = todo.back();
            todo.pop_back();
            Tri& T = cdt_.tris[std::size_t(t)];
            if (!T.inside || !on_one_edge(T)) continue;
            int outer = 0;
            for (int i = 0; i < 3; ++i) outer += cdt_.on_boundary(t, i) ? 1 : 0;
            if (outer < 2) continue;
            T.inside = false;
            for (int i = 0; i < 3; ++i)
                if (T.n[i] >= 0) todo.push_back(T.n[i]);
        }
    }

    void mark_border() {
        border_.assign(cdt_.pts.size(), 0);
        for (int t = 0; t < int(cdt_.tris.size()); ++t) {
            const Tri& T = cdt_.tris[std::size_t(t)];
            if (!T.inside) continue;
            for (int i = 0; i < 3; ++i)
                if (cdt_.on_boundary(t, i))
                    border_[std::size_t(T.v[(i + 1) % 3])] = border_[std::size_t(T.v[(i + 2) % 3])] = 1;
        }
    }

    // No edge inside the region may join two border vertices: front and back would both own it.
    void split_chords(const SegmentTree& tree) {
        for (bool again = true; again;) again = split_pass(tree);
        add_lone_points();
    }

    bool split_pass(const SegmentTree& tree) {
        bool split = false;
        for (int t = 0; t < int(cdt_.tris.size()); ++t) {
            for (int i = 0; i < 3; ++i) {
                const Tri& T = cdt_.tris[std::size_t(t)];
                if (!T.inside) break;
                const int a = T.v[(i + 1) % 3], c = T.v[(i + 2) % 3];
                if (cdt_.on_boundary(t, i) || !border_[std::size_t(a)] || !border_[std::size_t(c)]) continue;
                const Tri& U = cdt_.tris[std::size_t(T.n[i])];
                int across = -1;
                for (int v : U.v)
                    if (v != a && v != c) across = v;
                const Pt A = cdt_.pts[std::size_t(a)], C = cdt_.pts[std::size_t(c)];
                Pt best{};
                double bestRoom = -1;
                for (const int k : {4, 3, 5, 2, 6, 1, 7}) {  // the middle, unless a vertex is in the way
                    const Pt q{(A.x * (8 - k) + C.x * k) / 8, (A.y * (8 - k) + C.y * k) / 8};
                    const V2 p = world(q);
                    const double room =
                        std::min({length2(p - at(T.v[i])), length2(p - at(across)), 2 * tree.distance(p)});
                    if (room > bestRoom) bestRoom = room, best = q;
                    if (room > 4 * gap_) break;
                }
                cdt_.split_at(best, t, i);
                border_.resize(cdt_.pts.size(), 0);
                split = true;
                i = -1;  // the triangle at `t` is another one now
            }
        }
        return split;
    }

    // A region of a single triangle has no edge inside to split: it gets a point of its own.
    void add_lone_points() {
        for (int t = 0; t < int(cdt_.tris.size()); ++t) {
            const Tri T = cdt_.tris[std::size_t(t)];
            if (!T.inside || !border_[std::size_t(T.v[0])] || !border_[std::size_t(T.v[1])] ||
                !border_[std::size_t(T.v[2])])
                continue;
            const Pt A = cdt_.pts[std::size_t(T.v[0])], B = cdt_.pts[std::size_t(T.v[1])],
                     C = cdt_.pts[std::size_t(T.v[2])];
            const Pt q{(A.x + B.x + C.x) / 3, (A.y + B.y + C.y) / 3};
            if (orient(A, B, q) > 0 && orient(B, C, q) > 0 && orient(C, A, q) > 0) {
                cdt_.insert(q, {t, -1, -1});
                border_.resize(cdt_.pts.size(), 0);
            }
        }
    }

    // The largest distance inside: the best vertex, then a walk uphill with smaller and smaller steps.
    double inner_radius(const SegmentTree& tree, const std::vector<double>& d) const {
        std::size_t top = 0;
        for (std::size_t v = 1; v < d.size(); ++v)
            if (d[v] > d[top]) top = v;
        double best = d[top], step = cell_;
        V2 p = at(int(top));
        const V2 ways[8] = {{1, 0}, {-1, 0}, {0, 1}, {0, -1}, {0.7, 0.7}, {-0.7, 0.7}, {0.7, -0.7}, {-0.7, -0.7}};
        for (int i = 0; i < 256 && step > longest_ * 1e-6; ++i) {
            bool moved = false;
            for (const V2 w : ways) {
                const V2 q = p + w * step;
                const double dq = tree.distance(q);
                // a step shorter than the distance to the border cannot leave the region
                if (dq > best && length2(q - p) < best) {
                    p = q, best = dq, moved = true;
                    break;
                }
            }
            if (!moved) step *= 0.5;
        }
        return best;
    }

    ModelMesh emit(const SegmentTree& tree) {
        using Kind = ModelOutlineProfile::Kind;
        const ModelOutlineProfile& front = op_.front;
        const ModelOutlineProfile& back = op_.back.kind == Kind::Mirror ? op_.front : op_.back;
        const bool plane = back.kind == Kind::Plane;
        const double depth[2] = {plane ? op_.thickness : op_.thickness * 0.5, plane ? 0.0 : op_.thickness * 0.5};
        const double least[2] = {plane ? gap_ : gap_ * 0.5, plane ? 0.0 : gap_ * 0.5};  // never flat on each other
        const double sign[2] = {1.0, -1.0};
        const ModelOutlineProfile* side[2] = {&front, &back};

        double edge[2] = {depth[0] * profile_height(front, 0), -depth[1] * profile_height(back, 0)};
        const bool welded = edge[0] - edge[1] < gap_;
        if (welded) edge[0] = edge[1] = (edge[0] + edge[1]) * 0.5;

        std::vector<std::array<int, 3>> tris;
        for (const Tri& T : cdt_.tris)
            if (T.inside) tris.push_back({T.v[0], T.v[1], T.v[2]});
        // twice the area a model check wants of a triangle, with room to spare (it measures against the longest side of the box)
        const double size = std::min(std::max(longest_, op_.thickness), 4 * longest_);
        const double area = 2e-7 * size * size;
        const double wall = welded ? 0.0 : area / (edge[0] - edge[1]);
        // the height of a face (0 = front, 1 = back) at distance `d` from the border, when the profile is `width` wide
        const auto face_height = [&](int s, double d, double width) {
            const double t = width > 0 ? std::min(1.0, d / width) : 1.0;
            return sign[s] * std::max(least[s], depth[s] * profile_height(*side[s], t));
        };
        const auto distances = [&](const std::vector<int>& next) {  // of the inner points; 0 on the border
            std::vector<double> d(cdt_.pts.size(), 0.0);
            for (std::size_t v = 3; v < d.size(); ++v)
                if (next.empty() || next[v] < 0) d[v] = tree.distance(at(int(v)));
            return d;
        };
        double guess = op_.width;  // the width of the profile, worked out when the cleanup first needs a height
        const auto lift = [&](Pt p, bool border) -> std::array<double, 2> {
            if (border) return {edge[0] / unit_, edge[1] / unit_};
            if (guess <= 0) guess = inner_radius(tree, distances({}));
            const double d = tree.distance(world(p));
            return {face_height(0, d, guess) / unit_, face_height(1, d, guess) / unit_};
        };
        slivers_ =
            SliverCleanup(tris, cdt_.pts, area / (unit_ * unit_), wall / unit_, 4e-3 * longest_ / unit_, prism(), lift)
                .run();

        const std::size_t count = cdt_.pts.size();  // after the cleanup, which can add points
        std::vector<int> next(count, -1), prev(count, -1);
        {
            std::vector<std::pair<int, int>> edges;
            for (const auto& t : tris)
                for (int i = 0; i < 3; ++i) edges.push_back({t[i], t[(i + 1) % 3]});
            std::sort(edges.begin(), edges.end());
            for (const auto& [a, b] : edges)
                if (!std::binary_search(edges.begin(), edges.end(), std::pair<int, int>{b, a}))
                    next[std::size_t(a)] = b, prev[std::size_t(b)] = a;
        }

        const std::vector<double> d = distances(next);
        const double width = op_.width > 0 ? op_.width : inner_radius(tree, d);

        std::vector<double> z[2] = {std::vector<double>(count, 0.0), std::vector<double>(count, 0.0)};
        std::vector<Border> border(count);
        for (std::size_t v = 3; v < count; ++v) {
            if (next[v] >= 0 && prev[v] >= 0) {
                border[v] = border_of(at(prev[v]), at(int(v)), at(next[v]));
                z[0][v] = edge[0], z[1][v] = edge[1];
                continue;
            }
            for (int s = 0; s < 2; ++s) z[s][v] = face_height(s, d[v], width);
        }

        ModelMesh mesh;
        const double scale = 1.0 / longest_;
        auto vertex = [&](V2 p, double height, Vec3 normal, double u, double v) {
            mesh.positions.push_back(Vec3{float(p.x), float(p.y), float(height)});
            mesh.normals.push_back(normal);
            mesh.uvs.push_back(Vec2{float(u), float(v)});
            return std::uint32_t(mesh.positions.size() - 1);
        };

        // the two faces: smooth inside, a hard edge on each side of a sharp corner
        for (int s = 0; s < 2; ++s) {
            std::vector<std::array<Vec3, 2>> sum(count, {Vec3{0, 0, 0}, Vec3{0, 0, 0}});
            std::vector<std::array<std::int64_t, 2>> index(count, {-1, -1});
            std::vector<std::array<int, 3>> groups(tris.size(), {0, 0, 0});
            std::vector<Vec3> face(tris.size(), Vec3{0, 0, float(sign[s])});
            for (std::size_t t = 0; t < tris.size(); ++t) {
                const auto& tri = tris[t];
                const int order[3] = {tri[0], tri[s == 0 ? 1 : 2], tri[s == 0 ? 2 : 1]};
                Vec3 p[3];
                V2 centre{};
                for (int k = 0; k < 3; ++k) {
                    const V2 q = at(order[k]);
                    p[k] = Vec3{float(q.x), float(q.y), float(z[s][std::size_t(order[k])])};
                    centre = centre + q * (1.0 / 3.0);
                }
                // in double: the triangles of a small or needle-thin shape are below what normalize() takes for a direction
                Vec3& normal = face[t];
                const std::array<double, 3> c = cross_of(p[0], p[1], p[2]);
                const double twice = std::sqrt(c[0] * c[0] + c[1] * c[1] + c[2] * c[2]);
                if (twice > 0) normal = Vec3{float(c[0] / twice), float(c[1] / twice), float(c[2] / twice)};
                for (int k = 0; k < 3; ++k) {
                    const std::size_t v = std::size_t(tri[std::size_t(k)]);
                    if (border[v].sharp)
                        groups[t][std::size_t(k)] = cross2(border[v].m, centre - at(int(v))) < 0 ? 1 : 0;
                }
                for (int k = 0; k < 3; ++k) {
                    const Vec3 e1 = p[(k + 1) % 3] - p[k], e2 = p[(k + 2) % 3] - p[k];
                    const float angle = det::atan2(length(cross(e1, e2)), dot(e1, e2));
                    const std::size_t corner = s == 0 || k == 0 ? std::size_t(k) : std::size_t(3 - k);
                    Vec3& into = sum[std::size_t(order[k])][std::size_t(groups[t][corner])];
                    into = into + normal * angle;
                }
            }
            const bool upright = side[s]->kind == Kind::Round;
            const bool level = op_.width > 0 && (side[s]->kind == Kind::Round || side[s]->kind == Kind::Smooth);
            const Vec3 flat{0, 0, float(sign[s])};
            for (std::size_t t = 0; t < tris.size(); ++t) {
                std::uint32_t out[3];
                for (int k = 0; k < 3; ++k) {
                    const std::size_t v = std::size_t(tris[t][std::size_t(k)]);
                    const int g = groups[t][std::size_t(k)];
                    std::int64_t& id = index[v][std::size_t(g)];
                    if (id < 0) {
                        const V2 p = at(int(v));
                        Vec3 n = sum[v][std::size_t(g)];
                        n = length(n) > 0 ? normalize(n) : flat;
                        // where a curved bevel reaches the flat top the surface is level: without this, the tilt of the rows
                        // below would show as teeth in the triangles of the top
                        if (level && next[v] < 0 && d[v] >= width * 0.999) n = flat;
                        if (upright && next[v] >= 0) {
                            const Border& b = border[v];
                            const V2 in = b.sharp ? (g == 0 ? b.inN : b.outN) : b.m;
                            n = Vec3{float(-in.x), float(-in.y), 0};
                        }
                        id = vertex(p, z[s][v], n, (p.x - frame_.minx) * scale, (frame_.maxy - p.y) * scale);
                    }
                    out[k] = std::uint32_t(id);
                    // Two steep walls can meet closer than the resolution: a smooth normal that looks away from its own face would
                    // light it from behind, so that corner gets the face's normal (a crease).
                    if (dot(mesh.normals[out[k]], face[t]) < 0.05f) {
                        const V2 p = at(int(v));
                        out[k] = vertex(p, z[s][v], face[t], (p.x - frame_.minx) * scale, (frame_.maxy - p.y) * scale);
                    }
                }
                mesh.indices.insert(mesh.indices.end(), {out[0], out[s == 0 ? 1 : 2], out[s == 0 ? 2 : 1]});
            }
        }

        // the wall between them where the profiles do not end at the same height
        if (!welded) {
            std::vector<char> seen(count, 0);
            for (std::size_t first = 3; first < count; ++first) {
                double along = 0;
                for (std::size_t a = first; next[a] >= 0 && !seen[a]; a = std::size_t(next[a])) {
                    seen[a] = 1;
                    const std::size_t b = std::size_t(next[a]);
                    const V2 pa = at(int(a)), pb = at(int(b));
                    const double span = length2(pb - pa);
                    const V2 e = unit2(pb - pa), inward{-e.y, e.x};
                    const V2 na = border[a].sharp ? inward : border[a].m, nb = border[b].sharp ? inward : border[b].m;
                    const Vec3 outA{float(-na.x), float(-na.y), 0}, outB{float(-nb.x), float(-nb.y), 0};
                    const double u0 = along * scale, u1 = (along + span) * scale, deep = (edge[0] - edge[1]) * scale;
                    const std::uint32_t af = vertex(pa, edge[0], outA, u0, 0), ab = vertex(pa, edge[1], outA, u0, deep),
                                        bf = vertex(pb, edge[0], outB, u1, 0), bb = vertex(pb, edge[1], outB, u1, deep);
                    mesh.indices.insert(mesh.indices.end(), {ab, bb, bf, ab, bf, af});
                    along += span;
                }
            }
        }
        mesh.triParts.assign(mesh.triangle_count(), 0);
        return mesh;
    }

    const ModelOutlineOp& op_;
    Frame frame_;
    double longest_, unit_, cell_, gap_;
    Triangulation cdt_;
    std::vector<SegmentTree::Segment> segments_;
    std::vector<std::array<int, 2>> edges_;  // per border vertex of the triangulation: the outline edges it lies on
    std::vector<std::vector<int>> loopIds_;  // the border vertices of each loop, the region on the left
    std::vector<double> rings_;              // the distances that have a row of points
    std::vector<char> border_;
    std::size_t slivers_ = 0;
};

// ---- the checks ------------------------------------------------------------------------------------------------------------------

std::string at_point(V2 p) {
    auto round6 = [](double v) { return std::round(v * 1e6) / 1e6 + 0.0; };
    return std::format("({}, {})", round6(p.x), round6(p.y));
}

struct LoopRef {
    const ModelOutlineLoop* points;
    std::string name, pointer;  // "points", "holes/1"; "/points", "/holes/1"
    V2 at(std::size_t i) const {
        const auto& p = (*points)[i % points->size()];
        return {p[0], p[1]};
    }
};

std::vector<ModelIssue> geometry_problems(const ModelOutlineOp& op, double gap) {
    std::vector<ModelIssue> issues;
    std::vector<LoopRef> loops{{&op.points, "points", "/points"}};
    for (std::size_t h = 0; h < op.holes.size(); ++h)
        loops.push_back({&op.holes[h], std::format("holes/{}", h), std::format("/holes/{}", h)});

    for (const LoopRef& l : loops) {
        const std::size_t n = l.points->size();
        for (std::size_t i = 0; i < n && issues.size() < 4; ++i)
            if (length2(l.at(i + 1) - l.at(i)) < gap) {
                const std::size_t j = (i + 1) % n;
                issues.push_back(
                    {std::format("{}/{}", l.pointer, j == 0 ? i : j),
                     std::format("{}/{} repeats {}/{}: both are at {}", l.name, j == 0 ? i : j, l.name, j == 0 ? 0 : i,
                                 at_point(l.at(i))),
                     j == 0 ? "The outline closes itself: leave the last point out."
                            : std::format("Remove one of the two, or keep them at least {:.6g} m apart.", gap)});
            }
    }
    if (!issues.empty()) return issues;

    // edges that pass through each other
    struct Edge {
        std::size_t loop, i;
        V2 a, b;
    };
    std::vector<Edge> edges;
    for (std::size_t k = 0; k < loops.size(); ++k)
        for (std::size_t i = 0; i < loops[k].points->size(); ++i)
            edges.push_back({k, i, loops[k].at(i), loops[k].at(i + 1)});
    auto name = [&](const Edge& e) {
        return std::format("the edge {}/{}..{}", loops[e.loop].name, e.i, (e.i + 1) % loops[e.loop].points->size());
    };
    for (std::size_t x = 0; x < edges.size(); ++x)
        for (std::size_t y = x + 1; y < edges.size(); ++y) {
            const Edge &e = edges[x], &f = edges[y];
            if (!segments_cross(e.a, e.b, f.a, f.b, gap)) continue;
            const V2 r = e.b - e.a, s = f.b - f.a;
            const V2 hit = e.a + r * (cross2(f.a - e.a, s) / cross2(r, s));
            issues.push_back(
                {std::format("{}/{}", loops[e.loop].pointer, e.i),
                 std::format("{} crosses {} at {}", name(e), name(f), at_point(hit)),
                 "An outline must not cross itself or a hole: put the points in order around the shape, or "
                 "split the shape in two nodes."});
            return issues;
        }

    for (const LoopRef& l : loops)
        if (std::fabs(signed_area(*l.points)) < gap * frame_of(*l.points).longest()) {
            issues.push_back({l.pointer, l.name + " encloses no area: its points are on one line",
                              "Give at least three points that are not on a line."});
            return issues;
        }

    // a point on, or too near, an edge it does not belong to
    for (std::size_t k = 0; k < loops.size(); ++k)
        for (std::size_t i = 0; i < loops[k].points->size(); ++i) {
            const V2 p = loops[k].at(i);
            const std::size_t n = loops[k].points->size();
            for (const Edge& e : edges) {
                if (e.loop == k && (e.i == i || (e.i + 1) % n == i)) continue;
                if (p.x < std::min(e.a.x, e.b.x) - gap || p.x > std::max(e.a.x, e.b.x) + gap ||
                    p.y < std::min(e.a.y, e.b.y) - gap || p.y > std::max(e.a.y, e.b.y) + gap ||
                    segment_distance(p, e.a, e.b) > gap)
                    continue;
                issues.push_back(
                    {std::format("{}/{}", loops[k].pointer, i),
                     std::format("{}/{} at {} touches {}", loops[k].name, i, at_point(p), name(e)),
                     std::format(
                         "Loops and edges must not touch: leave at least {:.6g} m between them (move the point), or "
                         "make a hole that reaches the border a notch of the outline.",
                         gap)});
                return issues;
            }
        }

    for (std::size_t h = 1; h < loops.size(); ++h) {
        const V2 p = loops[h].at(0);
        if (!inside_loop(p, op.points)) {
            issues.push_back({loops[h].pointer, loops[h].name + " is outside the outline",
                              "A hole lies wholly inside `points`; for a second shape add another outline node."});
            continue;
        }
        for (std::size_t other = 1; other < loops.size(); ++other)
            if (other != h && inside_loop(p, *loops[other].points)) {
                issues.push_back(
                    {loops[h].pointer, loops[h].name + " is inside " + loops[other].name,
                     "A hole cannot hold another hole. For a shape inside a hole add another outline node."});
                break;
            }
    }
    return issues;
}

}  // namespace

bool model_outline_edges_cross(const std::array<double, 2>& a, const std::array<double, 2>& b,
                               const std::array<double, 2>& c, const std::array<double, 2>& d, double longest,
                               double thickness) {
    return segments_cross({a[0], a[1]}, {b[0], b[1]}, {c[0], c[1]}, {d[0], d[1]}, min_gap(longest, thickness));
}

bool model_outline_too_far(double longest, double away) {
    // Mesh positions are 32-bit floats: far from the origin, the points of a small drawing round onto each other. Within 10 m
    // the step between two floats is under a micrometre; further out it stays small next to a drawing a 100th as long.
    return away > std::max(10.0, 100.0 * longest);
}

ModelOpInfo model_outline_op_info() {
    auto mk = [](const char* key, const char* type, const char* doc) {
        ModelFieldInfo f;
        f.key = key;
        f.type = type;
        f.doc = doc;
        return f;
    };
    ModelFieldInfo points =
        mk("points", "points2",
           "The outline: [x, y] points in metres, in order (either way round); it closes itself. Edges must "
           "not cross or touch each other, and no point is further from (0, 0) than 10 m or 100 times the longest "
           "side, whichever is more.");
    points.required = true;
    points.minItems = 3;
    points.maxItems = double(kModelOutlineMaxPoints);
    points.min = -10000;
    points.max = 10000;
    ModelFieldInfo holes =
        mk("holes", "loops",
           "Holes through the shape, each a list of [x, y] points inside the outline, not touching it or each "
           "other. At most 4096 points in the outline and the holes together.");
    holes.maxItems = double(kModelOutlineMaxHoles);
    holes.innerMinItems = 3;
    holes.innerMaxItems = double(kModelOutlineMaxPoints);
    holes.min = -10000;
    holes.max = 10000;
    ModelFieldInfo thickness =
        mk("thickness", "number",
           "Front to back where the profile is highest, in metres. With the back \"flat\" all of it is "
           "in front of z = 0, else half on each side.");
    thickness.def = Json(0.2);
    thickness.min = 0.001;
    thickness.max = 1000;
    ModelFieldInfo profile =
        mk("profile", "profile",
           "The height of the front over the distance from the border: \"round\" (a disc becomes an "
           "ellipsoid), \"cone\" (straight slopes), \"smooth\" (eases in and out), \"flat\" (a slab with "
           "upright sides), or a curve [[t, h], ...]: t from 0 (border) to 1 (`width` and further) rising, "
           "h the share 0 to 1 of the depth.");
    profile.def = Json("round");
    profile.choices = {"round", "cone", "smooth", "flat"};
    ModelFieldInfo back =
        mk("back", "profile",
           "The back: \"mirror\" (the front, mirrored), \"flat\" (a plane at z = 0), or a profile of its own "
           "(\"round\", \"cone\", \"smooth\" or a curve [[t, h], ...]).");
    back.def = Json("mirror");
    back.choices = {"mirror", "flat", "round", "cone", "smooth"};
    ModelFieldInfo width =
        mk("width", "number",
           "The distance from the border, in metres, at which the profile reaches t = 1 (a bevel). Left out: "
           "the largest distance inside the outline, so the middle is the highest point.");
    width.min = 0.0001;
    width.max = 10000;
    ModelFieldInfo resolution =
        mk("resolution", "integer",
           "Cells along the longest side of the outline. Triangles grow with its square: 64 gives about "
           "16,000 for a disc, 384 about 540,000.");
    resolution.def = Json(64);
    resolution.min = 4;
    resolution.max = kModelOutlineMaxResolution;
    return {"outline",
            "primitive",
            "A drawn outline made solid: a closed polygon in the XY plane, with holes, whose surface rises with the "
            "distance from "
            "the border (front faces +Z). Puffy shapes, emblems, cookies, leaves, blades, signs.",
            {points, holes, thickness, profile, back, width, resolution}};
}

ModelOutlineOp model_outline_op_read(const Json& p) {
    using Kind = ModelOutlineProfile::Kind;
    ModelOutlineOp op;
    auto loop = [](const Json& list) {
        ModelOutlineLoop out;
        for (const Json& q : list) out.push_back({q[0].get<double>(), q[1].get<double>()});
        return out;
    };
    auto profile = [](const Json& v, ModelOutlineProfile fallback) {
        if (v.is_array()) {
            ModelOutlineProfile out{Kind::Curve, {}};
            for (const Json& q : v) out.curve.push_back({q[0].get<double>(), q[1].get<double>()});
            return out;
        }
        if (!v.is_string()) return fallback;
        const std::string s = v.get<std::string>();
        const Kind kind = s == "cone"     ? Kind::Cone
                          : s == "smooth" ? Kind::Smooth
                          : s == "mirror" ? Kind::Mirror
                          : s == "round"  ? Kind::Round
                                          : fallback.kind;
        return ModelOutlineProfile{kind, {}};
    };
    op.points = loop(p.at("points"));
    if (p.contains("holes"))
        for (const Json& h : p["holes"]) op.holes.push_back(loop(h));
    if (p.contains("thickness")) op.thickness = p["thickness"].get<double>();
    if (p.contains("profile")) {
        op.front = profile(p["profile"], op.front);
        if (p["profile"] == "flat") op.front.kind = Kind::Flat;
    }
    if (p.contains("back")) {
        op.back = profile(p["back"], op.back);
        if (p["back"] == "flat") op.back.kind = Kind::Plane;
    }
    if (p.contains("width")) op.width = p["width"].get<double>();
    if (p.contains("resolution")) op.resolution = p["resolution"].get<int>();
    return op;
}

std::vector<ModelIssue> model_outline_problems(const ModelOutlineOp& op) {
    std::vector<ModelIssue> issues;
    std::size_t total = op.points.size();
    for (const ModelOutlineLoop& h : op.holes) total += h.size();
    if (op.points.size() < 3 ||
        std::any_of(op.holes.begin(), op.holes.end(), [](const auto& h) { return h.size() < 3; }))
        return {{"/points", "an outline needs at least 3 points, and so does every hole", "Add points."}};
    if (total > kModelOutlineMaxPoints || op.holes.size() > kModelOutlineMaxHoles)
        return {{"/holes",
                 std::format("{} points and {} holes: at most {} points (outline and holes together) and {} holes",
                             total, op.holes.size(), kModelOutlineMaxPoints, kModelOutlineMaxHoles),
                 "Simplify the loops (fewer points along straight parts and gentle curves)."}};
    auto finite = [](const ModelOutlineLoop& l) {
        return std::all_of(l.begin(), l.end(), [](const auto& p) {
            return std::fabs(p[0]) <= 10000 && std::fabs(p[1]) <= 10000;  // false for NaN and infinity
        });
    };
    if (!finite(op.points) || !std::all_of(op.holes.begin(), op.holes.end(), finite))
        return {{"/points", "a coordinate is not a number from -10000 to 10000", "Give coordinates in metres."}};

    const double longest = frame_of(op.points).longest();
    if (!(longest >= kMinSize && longest <= kMaxSize))
        return {{"/points",
                 std::format("the outline is {:.6g} m long: from {} to {} m is allowed", longest, kMinSize, kMaxSize),
                 "Scale the points, and use the node's `scale` for other sizes."}};
    const Frame frame = frame_of(op.points);
    const double away =
        std::max({std::fabs(frame.minx), std::fabs(frame.maxx), std::fabs(frame.miny), std::fabs(frame.maxy)});
    if (model_outline_too_far(longest, away))
        return {{"/points",
                 std::format("the outline is {:.6g} m long and reaches {:.6g} m from (0, 0): too far out for its size "
                             "to keep its shape",
                             longest, away),
                 "Centre the points on (0, 0) and place the node with `position`."}};
    if (!(op.thickness >= std::max(0.001, longest / kThinnest) && op.thickness <= 1000))
        return {{"/thickness",
                 std::format(
                     "thickness {:.6g} is too small or too large for an outline {:.6g} m long: at least {:.6g} and at "
                     "most 1000",
                     op.thickness, longest, std::max(0.001, longest / kThinnest)),
                 "Make the thickness a visible share of the size."}};
    if (!(op.width >= 0 && op.width <= 10000))
        return {{"/width", "width is a distance from 0.0001 to 10000 metres", "Leave it out for the default."}};
    if (op.resolution < 4 || op.resolution > kModelOutlineMaxResolution)
        return {{"/resolution",
                 std::format("resolution {} is not from 4 to {}", op.resolution, kModelOutlineMaxResolution),
                 "64 is the default."}};

    for (const auto& [profile, key] : {std::pair{&op.front, "/profile"}, std::pair{&op.back, "/back"}}) {
        if (profile->kind != ModelOutlineProfile::Kind::Curve) continue;
        const auto& c = profile->curve;
        if (c.size() < 2 || c.size() > kModelOutlineMaxProfilePoints) {
            issues.push_back({key, std::format("a profile curve has 2 to {} points", kModelOutlineMaxProfilePoints),
                              "Example: [[0, 0], [0.3, 0.8], [1, 1]]."});
            continue;
        }
        for (std::size_t i = 0; i < c.size(); ++i) {
            const bool order = i == 0 ? c[i][0] == 0 : c[i][0] > c[i - 1][0] && (i + 1 < c.size() || c[i][0] == 1);
            if (!order || !(c[i][1] >= 0 && c[i][1] <= 1)) {
                issues.push_back({std::format("{}/{}", key, i),
                                  "a profile curve is [[t, h], ...] with t rising from 0 to 1 and h from 0 to 1",
                                  "The first t is 0, the last is 1. Example: [[0, 0], [0.3, 0.8], [1, 1]]."});
                break;
            }
        }
    }
    if (!issues.empty()) return issues;

    issues = geometry_problems(op, min_gap(longest, op.thickness));
    if (!issues.empty()) return issues;

    auto border_at = [&](int resolution) {
        const double cell = longest / resolution;
        double border = 0;
        auto measure = [&](const ModelOutlineLoop& l) {
            for (std::size_t i = 0, j = l.size() - 1; i < l.size(); j = i++)
                border += cells_along(length2({l[i][0] - l[j][0], l[i][1] - l[j][1]}), cell);
        };
        measure(op.points);
        for (const ModelOutlineLoop& h : op.holes) measure(h);
        return border;
    };
    const double border = border_at(op.resolution);
    if (border > double(kModelOutlineMaxBorderPoints)) {
        // the largest resolution that does fit (every side is rounded up to whole cells, so no rule of three gives it)
        int fits = 3, over = op.resolution;
        while (over - fits > 1) {
            const int mid = (fits + over) / 2;
            (border_at(mid) > double(kModelOutlineMaxBorderPoints) ? over : fits) = mid;
        }
        issues.push_back({"/resolution",
                          std::format("at resolution {} the border needs {} points, more than {}", op.resolution,
                                      static_cast<long long>(border), kModelOutlineMaxBorderPoints),
                          fits >= 4 ? std::format("Lower `resolution` to {}, or simplify the outline.", fits)
                                    : std::string("Simplify the outline: its length is huge for its size.")});
    }
    return issues;
}

ModelMesh model_outline_mesh(const ModelOutlineOp& op, std::size_t* left) {
    if (left != nullptr) *left = 0;
    if (op.points.size() < 3) return {};
    // Where nearly collinear parts of a drawing meet the grid, a sliver can remain that no local change removes: the same outline
    // is then cut a step finer or coarser, which puts the inner points elsewhere. The first cut without one wins.
    ModelMesh best;
    std::size_t fewest = 0;
    std::vector<int> tried;  // at the ends of the range several steps give one resolution
    for (const int step : {0, -1, 1, -2, 2, -5, 5, 9, -9, 17, -17, 33}) {
        const int resolution = std::clamp(op.resolution + step, 4, kModelOutlineMaxResolution);
        if (std::find(tried.begin(), tried.end(), resolution) != tried.end()) continue;
        tried.push_back(resolution);
        std::size_t slivers = 0;
        ModelMesh mesh = Builder(op, resolution).build(slivers);
        if (!mesh.empty() && (best.empty() || slivers < fewest)) best = std::move(mesh), fewest = slivers;
        if (!best.empty() && fewest == 0) break;
    }
    if (left != nullptr) *left = fewest;
    return best;
}

}  // namespace fa
