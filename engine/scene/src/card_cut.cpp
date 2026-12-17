// Foliage cards cut to the picture: see fa/scene/card_cut.h.
#include "fa/scene/card_cut.h"

#include <algorithm>
#include <cmath>
#include <limits>
#include <set>
#include <string>
#include <tuple>

#include "fa/core/image.h"

namespace fa {

namespace {

struct P {
    double x = 0, y = 0;
};

constexpr double kInf = std::numeric_limits<double>::infinity();

double cross3(const P& a, const P& b, const P& c) { return (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x); }

double area2(const std::vector<P>& p) {
    double s = 0;
    for (std::size_t i = 0; i < p.size(); ++i) {
        const P& a = p[i];
        const P& b = p[(i + 1) % p.size()];
        s += a.x * b.y - b.x * a.y;
    }
    return s;
}

// Closed segments (a, b) and (c, d) share a point.
bool segments_touch(const P& a, const P& b, const P& c, const P& d) {
    auto sgn = [](double v) { return v > 0 ? 1 : (v < 0 ? -1 : 0); };
    auto on = [](const P& p, const P& q, const P& r) {  // r (collinear with p q) inside their box
        return std::min(p.x, q.x) <= r.x && r.x <= std::max(p.x, q.x) && std::min(p.y, q.y) <= r.y &&
               r.y <= std::max(p.y, q.y);
    };
    const int o1 = sgn(cross3(a, b, c)), o2 = sgn(cross3(a, b, d)), o3 = sgn(cross3(c, d, a)),
              o4 = sgn(cross3(c, d, b));
    if (o1 != o2 && o3 != o4) return true;
    if (o1 == 0 && on(a, b, c)) return true;
    if (o2 == 0 && on(a, b, d)) return true;
    if (o3 == 0 && on(c, d, a)) return true;
    if (o4 == 0 && on(c, d, b)) return true;
    return false;
}

// Removes repeated and collinear vertices (a polygon in either direction). One pass over a doubly linked ring: a vertex that goes
// hands its two neighbours back to the work list, so the cost is linear (a traced outline of a big picture has thousands of vertices).
std::vector<P> clean(std::vector<P> p) {
    const std::size_t n = p.size();
    if (n < 3) return p;
    std::vector<int> prv(n), nxt(n);
    std::vector<std::uint8_t> dead(n, 0);
    std::vector<int> work(n);
    for (std::size_t i = 0; i < n; ++i) {
        prv[i] = int((i + n - 1) % n);
        nxt[i] = int((i + 1) % n);
        work[i] = int(n - 1 - i);  // popped from the back: vertex 0 first
    }
    std::size_t alive = n;
    while (!work.empty() && alive >= 3) {
        const int i = work.back();
        work.pop_back();
        if (dead[std::size_t(i)]) continue;
        const P& a = p[std::size_t(prv[std::size_t(i)])];
        const P& b = p[std::size_t(i)];
        const P& c = p[std::size_t(nxt[std::size_t(i)])];
        const bool same = (a.x == b.x && a.y == b.y);
        if (!same && !(std::fabs(cross3(a, b, c)) <= 1e-12)) continue;
        const int pi = prv[std::size_t(i)], ni = nxt[std::size_t(i)];
        nxt[std::size_t(pi)] = ni;
        prv[std::size_t(ni)] = pi;
        dead[std::size_t(i)] = 1;
        --alive;
        work.push_back(ni);
        work.push_back(pi);
    }
    std::vector<P> out;
    for (std::size_t i = 0; i < n; ++i)
        if (!dead[i]) out.push_back(p[i]);
    return out;
}

// The outline simplifier. Every step only adds area, so the polygon always contains the one it started from.
//   remove: a reflex vertex i goes (adds the triangle prev, i, next);
//   collapse: the edge i -> next is replaced by the corner x of the lines (prev, i) and (next, next2), when x lies beyond both
//   (adds the triangle i, x, next).
// The cheapest step that keeps the polygon simple goes first (ties: the lowest vertex, remove before collapse).
struct Simplifier {
    std::vector<P> v;
    std::vector<int> prev, next;
    std::vector<double> costRemove, costCollapse;
    std::vector<P> corner;  // x of the collapse of vertex i
    int count = 0;
    // The finite costs, ordered (cost, vertex, 0 = remove / 1 = collapse): the first entry is the step to try, so picking it costs
    // log n instead of a scan of every vertex (ties: the lowest vertex, remove before collapse, as the scan did).
    std::set<std::tuple<double, int, int>> queue;

    void set_costs(int i, double remove, double collapse) {
        const std::size_t s = std::size_t(i);
        if (costRemove[s] < kInf) queue.erase({costRemove[s], i, 0});
        if (costCollapse[s] < kInf) queue.erase({costCollapse[s], i, 1});
        costRemove[s] = remove;
        costCollapse[s] = collapse;
        if (remove < kInf) queue.insert({remove, i, 0});
        if (collapse < kInf) queue.insert({collapse, i, 1});
    }

    explicit Simplifier(std::vector<P> poly) : v(std::move(poly)) {
        const int n = int(v.size());
        prev.resize(std::size_t(n));
        next.resize(std::size_t(n));
        for (int i = 0; i < n; ++i) {
            prev[std::size_t(i)] = (i + n - 1) % n;
            next[std::size_t(i)] = (i + 1) % n;
        }
        costRemove.assign(std::size_t(n), kInf);
        costCollapse.assign(std::size_t(n), kInf);
        corner.resize(std::size_t(n));
        count = n;
        for (int i = 0; i < n; ++i) refresh(i);
    }

    void refresh(int i) {
        const std::size_t s = std::size_t(i);
        set_costs(i, kInf, kInf);
        if (count <= 3) return;
        const int p = prev[s], n = next[s];
        const double c = cross3(v[std::size_t(p)], v[s], v[std::size_t(n)]);
        if (c <= 0) set_costs(i, -c * 0.5, kInf);
        const int q = next[std::size_t(n)];
        if (count < 4 || q == p) return;
        const P a = v[s], b = v[std::size_t(n)];
        const P d1{a.x - v[std::size_t(p)].x, a.y - v[std::size_t(p)].y};
        const P d2{v[std::size_t(q)].x - b.x, v[std::size_t(q)].y - b.y};
        const double den = d1.x * d2.y - d1.y * d2.x;
        if (std::fabs(den) < 1e-12) return;
        const P ab{b.x - a.x, b.y - a.y};
        const double t = (ab.x * d2.y - ab.y * d2.x) / den;  // x = a + t d1
        const double u = (ab.x * d1.y - ab.y * d1.x) / den;  // x = b + u d2
        if (!(t > 1e-9) || !(u < -1e-9)) return;
        const P x{a.x + t * d1.x, a.y + t * d1.y};
        const double side = cross3(a, b, x);  // the outside of a CCW polygon is on the right of a -> b
        if (!(side < 0)) return;
        corner[s] = x;
        set_costs(i, costRemove[s], -side * 0.5);
    }

    // Would the new segment (s0, s1) (s0 and s1 being vertices or the corner) touch an edge that stays?
    bool blocked_remove(int i) const {
        const int p = prev[std::size_t(i)], n = next[std::size_t(i)];
        for (int k = next[std::size_t(n)]; k != p;
             k = next[std::size_t(k)]) {  // edges n2.. -> .. p, minus those at p and n
            const int e = next[std::size_t(k)];
            if (e == p) break;
            if (segments_touch(v[std::size_t(p)], v[std::size_t(n)], v[std::size_t(k)], v[std::size_t(e)])) return true;
        }
        return false;
    }
    bool blocked_collapse(int i) const {
        const int p = prev[std::size_t(i)], n = next[std::size_t(i)], q = next[std::size_t(n)];
        const P x = corner[std::size_t(i)];
        // edges that stay: q -> ... -> p (start q, up to the edge that ends at p)
        for (int k = q; k != p; k = next[std::size_t(k)]) {
            const int e = next[std::size_t(k)];
            if (k != q && segments_touch(x, v[std::size_t(q)], v[std::size_t(k)], v[std::size_t(e)]) && e != q)
                return true;
            if (e != p && segments_touch(v[std::size_t(p)], x, v[std::size_t(k)], v[std::size_t(e)])) return true;
        }
        return false;
    }

    // Steps until `target` vertices are left or no step is possible.
    bool run(int target) {
        while (count > target) {
            if (queue.empty()) return false;
            const int best = std::get<1>(*queue.begin());
            const bool collapse = std::get<2>(*queue.begin()) == 1;
            const std::size_t b = std::size_t(best);
            if (collapse ? blocked_collapse(best) : blocked_remove(best)) {
                if (collapse)
                    set_costs(best, costRemove[b], kInf);
                else
                    set_costs(best, kInf, costCollapse[b]);
                continue;
            }
            const int p = prev[b], n = next[b];
            if (collapse) {
                const int q = next[std::size_t(n)];
                v[b] = corner[b];  // vertex b becomes the corner; n dies
                next[b] = q;
                prev[std::size_t(q)] = best;
                next[std::size_t(n)] = -1;
                set_costs(n, kInf, kInf);
            } else {
                next[std::size_t(p)] = n;
                prev[std::size_t(n)] = p;
                next[b] = -1;
                set_costs(best, kInf, kInf);
            }
            --count;
            // the neighbourhood changed: recompute three vertices each way
            int c = collapse ? best : p;
            for (int k = 0; k < 3; ++k) c = prev[std::size_t(c)];
            for (int k = 0; k < 8 && count > 0; ++k) {
                refresh(c);
                c = next[std::size_t(c)];
            }
        }
        return true;
    }

    std::vector<P> result() const {
        std::vector<P> out;
        int start = -1;
        for (std::size_t i = 0; i < v.size(); ++i)
            if (next[i] >= 0) {
                start = int(i);
                break;
            }
        if (start < 0) return out;
        int k = start;
        do {
            out.push_back(v[std::size_t(k)]);
            k = next[std::size_t(k)];
        } while (k != start);
        return out;
    }
};

std::vector<P> convex_hull(std::vector<P> pts) {  // Andrew's monotone chain, counter-clockwise, no collinear points
    std::sort(pts.begin(), pts.end(), [](const P& a, const P& b) { return a.x != b.x ? a.x < b.x : a.y < b.y; });
    pts.erase(std::unique(pts.begin(), pts.end(), [](const P& a, const P& b) { return a.x == b.x && a.y == b.y; }),
              pts.end());
    if (pts.size() < 3) return pts;
    std::vector<P> h(pts.size() * 2);
    std::size_t k = 0;
    for (std::size_t i = 0; i < pts.size(); ++i) {
        while (k >= 2 && cross3(h[k - 2], h[k - 1], pts[i]) <= 0) --k;
        h[k++] = pts[i];
    }
    for (std::size_t i = pts.size() - 1, t = k + 1; i > 0; --i) {
        while (k >= t && cross3(h[k - 2], h[k - 1], pts[i - 1]) <= 0) --k;
        h[k++] = pts[i - 1];
    }
    h.resize(k - 1);
    return h;
}

std::vector<P> bounding_box(const std::vector<P>& pts) {
    double lx = kInf, ly = kInf, hx = -kInf, hy = -kInf;
    for (const P& p : pts)
        lx = std::min(lx, p.x), ly = std::min(ly, p.y), hx = std::max(hx, p.x), hy = std::max(hy, p.y);
    return {{lx, ly}, {hx, ly}, {hx, hy}, {lx, hy}};
}

// The longest outline the simplifier works on: each step checks the new edge against every other edge, so the work grows with the
// square of the vertices. A longer outline (a noisy edge of a big picture) starts from its convex hull, which has far fewer.
constexpr int kSimplifyMaxVertices = 4096;
// The most islands of one band that are compared with each other for nesting (over it the band is cut as one hull, which holds them all).
constexpr std::size_t kNestedFilterMaxIslands = 2048;

// `outline` (counter-clockwise, simple) to at most `target` vertices (>= 4) that still contain it.
std::vector<P> simplify_to(const std::vector<P>& outline, int target) {
    std::vector<P> p = clean(outline);
    if (int(p.size()) <= target) return p;
    if (int(p.size()) <= kSimplifyMaxVertices) {  // beyond that the hull is the start (a deterministic cap on the work)
        Simplifier s(p);
        if (s.run(target)) return clean(s.result());
    }
    std::vector<P> hull = convex_hull(p);
    if (int(hull.size()) <= target) return hull;
    {
        Simplifier s(hull);
        if (s.run(target)) return clean(s.result());
    }
    return bounding_box(p);
}

bool inside_polygon(const std::vector<P>& poly, const P& pt) {  // even-odd
    bool in = false;
    for (std::size_t i = 0, j = poly.size() - 1; i < poly.size(); j = i++) {
        const P& a = poly[i];
        const P& b = poly[j];
        if ((a.y > pt.y) != (b.y > pt.y) && pt.x < (b.x - a.x) * (pt.y - a.y) / (b.y - a.y) + a.x) in = !in;
    }
    return in;
}

// The outer outlines of the visible texels of a w x h mask, counter-clockwise, as vertex lists in texels. Islands are 4-connected
// (two texels that only touch at a corner are two outlines); holes are not returned (they are filled); an island inside a hole of
// another is dropped (the filled outline already covers it).
std::vector<std::vector<P>> trace_outlines(const std::vector<std::uint8_t>& vis, int w, int h) {
    auto V = [&](int x, int y) {
        return x >= 0 && y >= 0 && x < w && y < h && vis[std::size_t(y) * std::size_t(w) + std::size_t(x)] != 0;
    };
    const int vw = w + 1;
    std::vector<std::uint8_t> out(std::size_t(vw) * std::size_t(h + 1),
                                  0);  // bit d: an edge leaves this vertex in direction d
    auto at = [&](int x, int y) -> std::uint8_t& { return out[std::size_t(y) * std::size_t(vw) + std::size_t(x)]; };
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) {
            if (!V(x, y)) continue;
            if (!V(x, y - 1)) at(x, y) |= 1;          // E along the bottom edge
            if (!V(x + 1, y)) at(x + 1, y) |= 2;      // N along the right edge
            if (!V(x, y + 1)) at(x + 1, y + 1) |= 4;  // W along the top edge
            if (!V(x - 1, y)) at(x, y + 1) |= 8;      // S along the left edge
        }
    static const int dx[4] = {1, 0, -1, 0}, dy[4] = {0, 1, 0, -1};
    std::vector<std::vector<P>> loops;
    for (int sy = 0; sy <= h; ++sy)
        for (int sx = 0; sx <= w; ++sx) {
            while (at(sx, sy) != 0) {
                int d0 = 0;
                while (!(at(sx, sy) & (1 << d0))) ++d0;
                std::vector<P> loop;
                int x = sx, y = sy, d = d0;
                for (;;) {
                    loop.push_back({double(x), double(y)});
                    x += dx[d];
                    y += dy[d];
                    const int pref[3] = {(d + 1) % 4, d,
                                         (d + 3) % 4};  // the leftmost turn first: islands that touch at a corner split
                    int nd = -1;
                    for (int c : pref)
                        if (at(x, y) & (1 << c)) {
                            nd = c;
                            break;
                        }
                    if (nd < 0) break;  // cannot happen: every vertex has as many edges in as out
                    if (x == sx && y == sy && nd == d0) break;
                    at(x, y) &= std::uint8_t(~(1 << nd));
                    d = nd;
                }
                at(sx, sy) &= std::uint8_t(~(1 << d0));
                loop = clean(std::move(loop));
                if (loop.size() >= 3 && area2(loop) > 0) loops.push_back(std::move(loop));
            }
        }
    // An island inside the filled outline of a bigger one adds nothing. Compared pairwise with the areas computed once; with more
    // islands than kNestedFilterMaxIslands the comparison is skipped (the caller then cuts one hull around all of them anyway).
    if (loops.size() < 2 || loops.size() > kNestedFilterMaxIslands) return loops;
    std::vector<double> areas(loops.size());
    for (std::size_t i = 0; i < loops.size(); ++i) areas[i] = area2(loops[i]);
    std::vector<std::vector<P>> kept;
    for (std::size_t i = 0; i < loops.size(); ++i) {
        const auto& l = loops[i];
        const double ex = l[1].x - l[0].x, ey = l[1].y - l[0].y;
        const double len = std::sqrt(ex * ex + ey * ey);
        const double ux = ex / len, uy = ey / len;
        const P sample{l[0].x + ux * 0.5 - uy * 0.25, l[0].y + uy * 0.5 + ux * 0.25};
        bool nested = false;
        for (std::size_t j = 0; j < loops.size() && !nested; ++j)
            if (j != i && areas[j] > areas[i] && inside_polygon(loops[j], sample)) nested = true;
        if (!nested) kept.push_back(l);
    }
    return kept;
}

// Ear clipping of a counter-clockwise simple polygon. Appends the vertices to `positions` and the triangles to `indices`.
void triangulate(const std::vector<P>& poly, double ox, double oy, std::vector<float>& positions,
                 std::vector<std::uint32_t>& indices) {
    const std::uint32_t base = std::uint32_t(positions.size() / 2);
    for (const P& p : poly) {
        positions.push_back(float(p.x + ox));
        positions.push_back(float(p.y + oy));
    }
    std::vector<int> idx(poly.size());
    for (std::size_t i = 0; i < idx.size(); ++i) idx[i] = int(i);
    auto in_tri = [&](const P& a, const P& b, const P& c, const P& p) {
        return cross3(a, b, p) >= 0 && cross3(b, c, p) >= 0 && cross3(c, a, p) >= 0;
    };
    while (idx.size() > 3) {
        const std::size_t n = idx.size();
        std::size_t ear = n;
        std::size_t fallback = 0;
        double fallbackCross = -kInf;
        for (std::size_t i = 0; i < n && ear == n; ++i) {
            const P& a = poly[std::size_t(idx[(i + n - 1) % n])];
            const P& b = poly[std::size_t(idx[i])];
            const P& c = poly[std::size_t(idx[(i + 1) % n])];
            const double cr = cross3(a, b, c);
            if (cr > fallbackCross) fallbackCross = cr, fallback = i;
            if (cr <= 1e-12) continue;
            bool empty = true;
            for (std::size_t k = 0; k < n && empty; ++k) {
                if (k == i || k == (i + n - 1) % n || k == (i + 1) % n) continue;
                const P& q = poly[std::size_t(idx[k])];
                if ((q.x == a.x && q.y == a.y) || (q.x == b.x && q.y == b.y) || (q.x == c.x && q.y == c.y)) continue;
                if (in_tri(a, b, c, q)) empty = false;
            }
            if (empty) ear = i;
        }
        if (ear == n) ear = fallback;  // numeric trouble: clip the sharpest corner rather than loop
        indices.push_back(base + std::uint32_t(idx[(ear + n - 1) % n]));
        indices.push_back(base + std::uint32_t(idx[ear]));
        indices.push_back(base + std::uint32_t(idx[(ear + 1) % n]));
        idx.erase(idx.begin() + std::ptrdiff_t(ear));
    }
    indices.push_back(base + std::uint32_t(idx[0]));
    indices.push_back(base + std::uint32_t(idx[1]));
    indices.push_back(base + std::uint32_t(idx[2]));
}

}  // namespace

Result<CardCutResult> cut_card(const std::uint8_t* rgba, int width, int height, const CardCutParams& params, int x0,
                               int y0, int x1, int y1) {
    if (x1 < 0) x1 = width;
    if (y1 < 0) y1 = height;
    if (!rgba || width <= 0 || height <= 0)
        return make_error("card cut: the picture is empty (" + std::to_string(width) + " x " + std::to_string(height) +
                              ").",
                          "Give an RGBA picture with at least one texel.");
    if (width > kCardCutMaxSide || height > kCardCutMaxSide)
        return make_error("card cut: the picture is " + std::to_string(width) + " x " + std::to_string(height) +
                              " texels, more than " + std::to_string(kCardCutMaxSide) + " on a side.",
                          "Cut a smaller picture (a card needs far less).");
    if (x0 < 0 || y0 < 0 || x1 > width || y1 > height || x0 >= x1 || y0 >= y1)
        return make_error("card cut: the rectangle [" + std::to_string(x0) + ", " + std::to_string(y0) + ") - [" +
                              std::to_string(x1) + ", " + std::to_string(y1) + ") is not inside the " +
                              std::to_string(width) + " x " + std::to_string(height) + " picture.",
                          "Pass x0 < x1 and y0 < y1 inside the picture.");
    if (params.alpha < 0 || params.alpha > 255)
        return make_error("card cut: alpha " + std::to_string(params.alpha) + " is outside 0..255.",
                          "Pass the alpha (0..255) a texel needs to count as visible, e.g. 128.");
    if (params.budget < kCardCutMinBudget || params.budget > kCardCutMaxBudget)
        return make_error("card cut: budget " + std::to_string(params.budget) + " is outside " +
                              std::to_string(kCardCutMinBudget) + ".." + std::to_string(kCardCutMaxBudget) + ".",
                          "The quad has 4 vertices, so a budget under 4 cannot hold a card; 12 to 32 suits a leaf.");
    if (params.strips < 1 || params.strips > kCardCutMaxStrips)
        return make_error("card cut: strips " + std::to_string(params.strips) + " is outside 1.." +
                              std::to_string(kCardCutMaxStrips) + ".",
                          "Use 1 for one region or 2 to 16 bands of rows for a tall plant.");
    if (params.budget < kCardCutMinBudget * params.strips)
        return make_error("card cut: budget " + std::to_string(params.budget) + " is too small for " +
                              std::to_string(params.strips) + " strips (each needs at least 4 vertices).",
                          "Raise the budget to " + std::to_string(kCardCutMinBudget * params.strips) +
                              " or more, or use fewer strips.");

    const int rw = x1 - x0, rh = y1 - y0;
    CardCutResult res;
    res.quadAreaTexels = double(rw) * double(rh);
    const int strips = std::min(params.strips, rh);
    std::vector<std::uint8_t> vis;
    for (int s = 0; s < strips; ++s) {
        const int ra = int(std::int64_t(rh) * s / strips), rb = int(std::int64_t(rh) * (s + 1) / strips);
        const int bh = rb - ra;
        vis.assign(std::size_t(rw) * std::size_t(bh), 0);
        std::int64_t seen = 0;
        for (int y = 0; y < bh; ++y)
            for (int x = 0; x < rw; ++x) {
                const std::uint8_t a =
                    rgba[(std::size_t(y0 + ra + y) * std::size_t(width) + std::size_t(x0 + x)) * 4 + 3];
                if (a >= params.alpha) vis[std::size_t(y) * std::size_t(rw) + std::size_t(x)] = 1, ++seen;
            }
        res.visibleTexels += seen;
        if (seen == 0) continue;
        std::vector<std::vector<P>> islands = trace_outlines(vis, rw, bh);
        const int budget = params.budget / strips + (s < params.budget % strips ? 1 : 0);
        std::vector<std::vector<P>> polys;
        const int k = int(islands.size());
        if (k * kCardCutMinBudget > budget) {  // too many islands for the budget: one polygon around all of them
            std::vector<P> all;
            for (const auto& l : islands) all.insert(all.end(), l.begin(), l.end());
            polys.push_back(simplify_to(convex_hull(all), budget));
        } else {
            std::vector<double> areas(static_cast<std::size_t>(k));
            double total = 0;
            for (int i = 0; i < k; ++i) total += (areas[std::size_t(i)] = area2(islands[std::size_t(i)]));
            const int spare = budget - k * kCardCutMinBudget;
            std::vector<int> extra(static_cast<std::size_t>(k), 0);
            int given = 0;
            for (int i = 0; i < k; ++i) {
                extra[std::size_t(i)] = int(std::floor(double(spare) * areas[std::size_t(i)] / total));
                given += extra[std::size_t(i)];
            }
            // what the rounding left goes to the biggest islands first (ties: the first)
            std::vector<int> order(static_cast<std::size_t>(k), 0);
            for (int i = 0; i < k; ++i) order[std::size_t(i)] = i;
            std::stable_sort(order.begin(), order.end(),
                             [&](int a, int b) { return areas[std::size_t(a)] > areas[std::size_t(b)]; });
            for (int i = 0; given < spare && i < k; ++i, ++given) ++extra[std::size_t(order[std::size_t(i)])];
            for (int i = 0; i < k; ++i)
                polys.push_back(simplify_to(islands[std::size_t(i)], kCardCutMinBudget + extra[std::size_t(i)]));
        }
        for (const auto& poly : polys) {
            if (poly.size() < 3) continue;
            triangulate(poly, double(x0), double(y0 + ra), res.positions, res.indices);
            res.areaTexels += area2(poly) * 0.5;
            ++res.polygons;
        }
    }
    return res;
}

Result<CardCutResult> cut_card(const Image& image, const CardCutParams& params) {
    if (image.rgba.size() < std::size_t(std::max(image.width, 0)) * std::size_t(std::max(image.height, 0)) * 4)
        return make_error("card cut: the picture has fewer bytes than " + std::to_string(image.width) + " x " +
                              std::to_string(image.height) + " RGBA texels.",
                          "Decode the image to RGBA8 first (fa::load_image).");
    return cut_card(image.rgba.data(), image.width, image.height, params);
}

}  // namespace fa
