// The straight skeleton of a simple polygon (fa/scene/model_modifiers.h, straight_skeleton): the roof of a hipped building.
//
// The edges of the polygon move inwards at the same speed. A corner of the moving outline (a wavefront vertex) slides along the bisector
// of its two edges; its position at time t is `a + v * t` with `v = (n1 + n2) / (1 + n1 . n2)`, n1 and n2 being the inward unit normals of
// the two edges (so both edge lines are at distance t from their original line). The outline changes only at two kinds of event:
//   edge event:  an edge of the outline shrinks to nothing; its two corners become one corner.
//   split event: a reflex corner (a turn to the right in a counter-clockwise outline) runs into an edge of the outline and cuts it in
//                two; the outline falls apart into two loops.
// Every corner leaves a skeleton arc from where it was born to where it dies. The arcs with the polygon's own edges bound one face per
// edge: the roof plane of that edge, whose height at a node is its time. Faces are read back by walking, for every edge, the arcs that
// had that edge on one side, from its end point to its start point.
//
// The work is bounded: at most 8n + 32 events, each found by looking at every corner against every edge of its loop (O(n^2) per event, n
// at most 64 for a footprint). Events at the same time (rectangles, L and U shapes with square corners, a reflex corner meeting a corner)
// are taken one after the other: an edge event before a split event, then the lowest index; a split that hits the end of an edge leaves
// a zero length edge that the next edge event removes. Everything is in double precision with + - * / and sqrt, in a fixed order, so the
// same polygon gives the same bits. What cannot be resolved (two edges that fold onto each other in a loop of more than two corners, a
// face that does not close) is an error that says so, never a loop.
#include <algorithm>
#include <cmath>
#include <format>

#include "fa/scene/model_modifiers.h"

namespace fa {

namespace {

struct Edge {
    double dx = 0, dy = 0;  // unit direction
    double nx = 0, ny = 0;  // unit inward normal (to the left of the direction)
    double c = 0;           // the edge's line at time t is n . x = c + t
};

struct Vtx {
    double ax = 0, ay = 0;  // position at time t: a + v * t
    double vx = 0, vy = 0;
    int L = -1, R = -1;  // the edge that arrives at the corner, the one that leaves it
    int node = -1;       // the skeleton node it was born at
    int prev = -1, next = -1;
    bool alive = true;
    bool reflex = false;
};

struct Arc {
    int a, b;  // nodes
    int L, R;  // the two edges the arc runs between
};

struct Event {
    double t = 0;
    bool split = false;
    int v = -1;  // edge event: the corner that starts the edge; split event: the reflex corner
    int a = -1;  // split event: the corner that starts the edge that is hit
};

class Simulation {
public:
    explicit Simulation(const std::vector<Vec2>& poly) : n_(poly.size()) {
        double lo[2] = {1e300, 1e300}, hi[2] = {-1e300, -1e300};
        for (const Vec2& p : poly) {
            lo[0] = std::min(lo[0], double(p.x));
            lo[1] = std::min(lo[1], double(p.y));
            hi[0] = std::max(hi[0], double(p.x));
            hi[1] = std::max(hi[1], double(p.y));
        }
        scale_ = std::max({hi[0] - lo[0], hi[1] - lo[1], 1e-9});
        eps_ = 1e-6 * scale_;  // a float outline (an offset eave, say) carries errors of about 1e-7 of its size
        for (std::size_t i = 0; i < n_; ++i) nodes_.push_back({double(poly[i].x), double(poly[i].y), 0.0});
        edges_.resize(n_);
        for (std::size_t i = 0; i < n_; ++i) {
            const Vec2 p = poly[i], q = poly[(i + 1) % n_];
            const double ex = double(q.x) - p.x, ey = double(q.y) - p.y, len = std::sqrt(ex * ex + ey * ey);
            Edge& e = edges_[i];
            e.dx = ex / len;
            e.dy = ey / len;
            e.nx = -e.dy;
            e.ny = e.dx;
            e.c = e.nx * p.x + e.ny * p.y;
        }
        for (std::size_t i = 0; i < n_; ++i) {
            const int prev = int((i + n_ - 1) % n_);
            add_vertex(prev, int(i), nodes_[i].x, nodes_[i].y, 0.0, int(i));
        }
        for (std::size_t i = 0; i < n_; ++i) {
            V_[i].prev = int((i + n_ - 1) % n_);
            V_[i].next = int((i + 1) % n_);
        }
    }

    // "" on success.
    std::string run() {
        int live = int(n_);
        const int maxEvents = 8 * int(n_) + 32;
        int events = 0;
        while (live > 0) {
            if (++events > maxEvents)
                return std::format("the outline needs more than {} events (the edges fold onto each other)", maxEvents);
            Event ev;
            if (!next_event(ev)) {
                if (collapse_flat_loops(live)) continue;
                return "a part of the outline stops moving (two of its edges lie on each other)";
            }
            now_ = std::max(now_, ev.t);
            if (ev.split) {
                if (!do_split(ev, live)) return "a corner of the outline meets the edge it comes from";
            } else {
                do_edge(ev, live);
            }
        }
        return {};
    }

    // Faces of the polygon's edges; "" on success.
    std::string faces(std::vector<SkeletonNode>& outNodes, std::vector<std::vector<int>>& outFaces) {
        const int total = int(nodes_.size());
        std::vector<int> rep(static_cast<std::size_t>(total), 0);
        const double epsU = 1e-6 * scale_;
        for (int i = 0; i < total; ++i) {
            rep[std::size_t(i)] = i;
            if (i < int(n_)) continue;
            for (int j = int(n_); j < i; ++j)
                if (rep[std::size_t(j)] == j &&
                    std::fabs(nodes_[std::size_t(i)].x - nodes_[std::size_t(j)].x) <= epsU &&
                    std::fabs(nodes_[std::size_t(i)].y - nodes_[std::size_t(j)].y) <= epsU &&
                    std::fabs(nodes_[std::size_t(i)].t - nodes_[std::size_t(j)].t) <= epsU) {
                    rep[std::size_t(i)] = j;
                    break;
                }
        }
        outNodes = nodes_;
        // A node that is not used is left in the list (harmless); faces refer to representatives only.
        std::vector<Arc> arcs;
        for (const Arc& a : arcs_) {
            const Arc r{rep[std::size_t(a.a)], rep[std::size_t(a.b)], a.L, a.R};
            if (r.a != r.b) arcs.push_back(r);
        }
        outFaces.assign(n_, {});
        for (std::size_t e = 0; e < n_; ++e) {
            std::vector<int> mine;
            for (std::size_t k = 0; k < arcs.size(); ++k)
                if (arcs[k].L == int(e) || arcs[k].R == int(e)) mine.push_back(int(k));
            std::vector<char> used(mine.size(), 0);
            const int start = int((e + 1) % n_), target = int(e);
            std::vector<int> chain = {start};
            int at = start;
            std::size_t usedCount = 0;
            while (at != target) {
                int pick = -1;
                for (std::size_t k = 0; k < mine.size(); ++k) {
                    if (used[k]) continue;
                    const Arc& a = arcs[std::size_t(mine[k])];
                    if (a.a != at && a.b != at) continue;
                    if (pick >= 0) return std::format("edge {}: its roof face branches at a node", e);
                    pick = int(k);
                }
                if (pick < 0) return std::format("edge {}: its roof face does not close", e);
                used[std::size_t(pick)] = 1;
                ++usedCount;
                const Arc& a = arcs[std::size_t(mine[std::size_t(pick)])];
                at = a.a == at ? a.b : a.a;
                chain.push_back(at);
                if (chain.size() > mine.size() + 2) return std::format("edge {}: its roof face does not close", e);
            }
            // Arcs left over must lie between nodes of the chain (a doubled arc); anything else is a face that did not close.
            for (std::size_t k = 0; k < mine.size(); ++k) {
                if (used[k]) continue;
                const Arc& a = arcs[std::size_t(mine[k])];
                const bool onA = std::find(chain.begin(), chain.end(), a.a) != chain.end();
                const bool onB = std::find(chain.begin(), chain.end(), a.b) != chain.end();
                if (!(onA && onB)) return std::format("edge {}: its roof face does not close", e);
            }
            (void)usedCount;
            // the polygon: the eave from the edge's start to its end, then the chain from the end back to the start
            std::vector<int>& face = outFaces[e];
            face.push_back(int(e));
            for (std::size_t k = 0; k + 1 < chain.size(); ++k) face.push_back(chain[k]);
        }
        return {};
    }

private:
    std::size_t n_;
    double scale_ = 1, eps_ = 0, now_ = 0;
    std::vector<Edge> edges_;
    std::vector<Vtx> V_;
    std::vector<SkeletonNode> nodes_;
    std::vector<Arc> arcs_;

    int new_node(double x, double y, double t) {
        nodes_.push_back({x, y, t});
        return int(nodes_.size()) - 1;
    }
    int add_vertex(int L, int R, double x, double y, double t, int node) {
        Vtx v;
        v.L = L;
        v.R = R;
        v.node = node;
        const Edge& a = edges_[std::size_t(L)];
        const Edge& b = edges_[std::size_t(R)];
        const double denom = 1.0 + a.nx * b.nx + a.ny * b.ny;
        if (denom > 1e-12) {
            v.vx = (a.nx + b.nx) / denom;
            v.vy = (a.ny + b.ny) / denom;
        }
        v.ax = x - v.vx * t;
        v.ay = y - v.vy * t;
        v.reflex = a.dx * b.dy - a.dy * b.dx < 1e-6;  // a straight corner can run into an edge too
        V_.push_back(v);
        return int(V_.size()) - 1;
    }
    void pos(const Vtx& v, double t, double& x, double& y) const {
        x = v.ax + v.vx * t;
        y = v.ay + v.vy * t;
    }
    int loop_size(int v) const {
        int count = 1;
        for (int k = V_[std::size_t(v)].next; k != v; k = V_[std::size_t(k)].next) {
            ++count;
            if (count > int(V_.size()) + 1) break;
        }
        return count;
    }

    // The earliest event: edge events before split events at the same time (within eps_), then the lowest corner.
    bool next_event(Event& best) const {
        bool found = false;
        auto consider = [&](const Event& e) {
            if (e.t > 2.0 * scale_)
                return;  // no part of an outline of this size lasts longer: rounding noise of parallel edges
            const bool better = !found || e.t < best.t - eps_ || (e.t <= best.t + eps_ && !e.split && best.split);
            if (!better) return;
            best = e;
            found = true;
        };
        const int count = int(V_.size());
        // pass 1: edge events
        for (int i = 0; i < count; ++i) {
            const Vtx& A = V_[std::size_t(i)];
            if (!A.alive) continue;
            const Vtx& B = V_[std::size_t(A.next)];
            const Edge& E = edges_[std::size_t(A.R)];
            double ax, ay, bx, by;
            pos(A, now_, ax, ay);
            pos(B, now_, bx, by);
            const double len = E.dx * (bx - ax) + E.dy * (by - ay);
            const double rate = E.dx * (B.vx - A.vx) + E.dy * (B.vy - A.vy);
            Event ev;
            ev.v = i;
            if (len <= eps_) {
                if (rate > 1e-12) continue;  // a new edge that grows
                ev.t = now_;
            } else {
                if (rate >= -1e-12) continue;
                ev.t = now_ + len / -rate;
            }
            consider(ev);
        }
        // pass 2: split events, every reflex corner against every edge of its own loop
        for (int i = 0; i < count; ++i) {
            const Vtx& V = V_[std::size_t(i)];
            if (!V.alive || !V.reflex) continue;
            for (int a = V.next; a != i; a = V_[std::size_t(a)].next) {
                const Vtx& A = V_[std::size_t(a)];
                const Vtx& B = V_[std::size_t(A.next)];
                if (A.R == V.L || A.R == V.R) continue;
                const Edge& E = edges_[std::size_t(A.R)];
                const double den = E.nx * V.vx + E.ny * V.vy - 1.0;
                if (den >= -1e-12) continue;
                double t = (E.c - (E.nx * V.ax + E.ny * V.ay)) / den;
                if (t < now_ - eps_) continue;
                t = std::max(t, now_);
                double xx, xy, ax, ay, bx, by;
                pos(V, t, xx, xy);
                pos(A, t, ax, ay);
                pos(B, t, bx, by);
                if (E.dx * (xx - ax) + E.dy * (xy - ay) < -eps_) continue;
                if (E.dx * (bx - xx) + E.dy * (by - xy) < -eps_) continue;
                Event ev;
                ev.t = t;
                ev.split = true;
                ev.v = i;
                ev.a = a;
                consider(ev);
            }
        }
        return found;
    }

    void link(int a, int b) {
        V_[std::size_t(a)].next = b;
        V_[std::size_t(b)].prev = a;
    }

    // A loop of two corners is what is left of a part that has closed up: a ridge (or a point).
    void finish_if_pair(int v, int& live) {
        const int w = V_[std::size_t(v)].next;
        if (w == v || V_[std::size_t(w)].next != v) return;
        double xv, yv, xw, yw;
        pos(V_[std::size_t(v)], now_, xv, yv);
        pos(V_[std::size_t(w)], now_, xw, yw);
        const int nv = new_node(xv, yv, now_), nw = new_node(xw, yw, now_);
        const Vtx& A = V_[std::size_t(v)];
        const Vtx& B = V_[std::size_t(w)];
        arcs_.push_back({A.node, nv, A.L, A.R});
        arcs_.push_back({B.node, nw, B.L, B.R});
        arcs_.push_back({nv, nw, A.L, A.R});
        V_[std::size_t(v)].alive = false;
        V_[std::size_t(w)].alive = false;
        live -= 2;
    }

    // Several parts of the outline can close in the same instant (a T whose arm and bar are both 4 wide): what is left is
    // a loop whose corners all lie on one line. Its edges lie on each other there; the stretches of the line they share
    // are the last ridges. Returns true if a loop was finished.
    bool collapse_flat_loops(int& live) {
        const double flat = 1e-6 * scale_;
        bool any = false;
        std::vector<char> seen(V_.size(), 0);
        const int count = int(V_.size());
        for (int i = 0; i < count; ++i) {
            if (!V_[std::size_t(i)].alive || seen[std::size_t(i)]) continue;
            std::vector<int> loop;
            for (int k = i; seen[std::size_t(k)] == 0; k = V_[std::size_t(k)].next) {
                seen[std::size_t(k)] = 1;
                loop.push_back(k);
            }
            if (loop.size() < 3) continue;
            std::vector<double> px(loop.size()), py(loop.size());
            for (std::size_t k = 0; k < loop.size(); ++k) pos(V_[std::size_t(loop[k])], now_, px[k], py[k]);
            // the line through the two corners farthest apart
            std::size_t fa = 0, fb = 0;
            double far2 = -1;
            for (std::size_t a = 0; a < loop.size(); ++a)
                for (std::size_t b = a + 1; b < loop.size(); ++b) {
                    const double d2 = (px[a] - px[b]) * (px[a] - px[b]) + (py[a] - py[b]) * (py[a] - py[b]);
                    if (d2 > far2) far2 = d2, fa = a, fb = b;
                }
            const double len = std::sqrt(far2);
            if (len <= flat) continue;
            const double dx = (px[fb] - px[fa]) / len, dy = (py[fb] - py[fa]) / len;
            bool isFlat = true;
            std::vector<double> along(loop.size());
            for (std::size_t k = 0; k < loop.size(); ++k) {
                if (std::fabs(dx * (py[k] - py[fa]) - dy * (px[k] - px[fa])) > flat) isFlat = false;
                along[k] = dx * (px[k] - px[fa]) + dy * (py[k] - py[fa]);
            }
            if (!isFlat) continue;
            std::vector<std::size_t> order(loop.size());
            for (std::size_t k = 0; k < order.size(); ++k) order[k] = k;
            std::sort(order.begin(), order.end(),
                      [&](std::size_t a, std::size_t b) { return along[a] != along[b] ? along[a] < along[b] : a < b; });
            std::vector<int> node(loop.size());
            for (std::size_t k = 0; k < loop.size(); ++k) {
                const Vtx& A = V_[std::size_t(loop[k])];
                node[k] = new_node(px[k], py[k], now_);
                arcs_.push_back({A.node, node[k], A.L, A.R});
            }
            std::vector<Arc> ridges;
            for (std::size_t j = 0; j + 1 < order.size(); ++j) {
                const std::size_t a = order[j], b = order[j + 1];
                if (along[b] - along[a] <= flat) continue;
                int cover[2] = {-1, -1};
                int covers = 0;
                for (std::size_t k = 0; k < loop.size(); ++k) {
                    const std::size_t nk =
                        std::size_t(std::find(loop.begin(), loop.end(), V_[std::size_t(loop[k])].next) - loop.begin());
                    const double lo = std::min(along[k], along[nk]), hi = std::max(along[k], along[nk]);
                    if (lo <= along[a] + flat && hi >= along[b] - flat) {
                        if (covers < 2) cover[covers] = V_[std::size_t(loop[k])].R;
                        ++covers;
                    }
                }
                if (covers != 2) return false;
                ridges.push_back({node[a], node[b], cover[0], cover[1]});
            }
            for (const Arc& r : ridges) arcs_.push_back(r);
            for (int k : loop) V_[std::size_t(k)].alive = false;
            live -= int(loop.size());
            any = true;
        }
        return any;
    }

    // Does the edge that starts at corner `a` have no length now and keep shrinking (or stay at no length)?
    bool collapsing(int a) const {
        const Vtx& A = V_[std::size_t(a)];
        const Vtx& B = V_[std::size_t(A.next)];
        const Edge& E = edges_[std::size_t(A.R)];
        double ax, ay, bx, by;
        pos(A, now_, ax, ay);
        pos(B, now_, bx, by);
        const double len = E.dx * (bx - ax) + E.dy * (by - ay);
        const double rate = E.dx * (B.vx - A.vx) + E.dy * (B.vy - A.vy);
        return len <= eps_ && rate <= 1e-12;
    }

    // An edge has shrunk to nothing: its two corners become one. When the next edge along the loop has shrunk to nothing in
    // the same instant (a star's tip, the corners of a regular polygon), it goes with it: merging them one at a time would
    // judge the second edge by a corner that never exists.
    void do_edge(const Event& ev, int& live) {
        int first = ev.v, last = V_[std::size_t(ev.v)].next;
        const int loop = loop_size(first);
        int count = 2;
        while (count < loop && collapsing(V_[std::size_t(first)].prev)) {
            first = V_[std::size_t(first)].prev;
            ++count;
        }
        while (count < loop && collapsing(last)) {
            last = V_[std::size_t(last)].next;
            ++count;
        }
        std::vector<int> chain;
        for (int k = first;; k = V_[std::size_t(k)].next) {
            chain.push_back(k);
            if (k == last) break;
        }
        double x = 0, y = 0;
        for (int k : chain) {
            double px, py;
            pos(V_[std::size_t(k)], now_, px, py);
            x += px;
            y += py;
        }
        x /= double(chain.size());
        y /= double(chain.size());
        const int node = new_node(x, y, now_);
        for (int k : chain) {
            const Vtx& A = V_[std::size_t(k)];
            arcs_.push_back({A.node, node, A.L, A.R});
        }
        const Vtx F = V_[std::size_t(first)], Lst = V_[std::size_t(last)];
        for (int k : chain) V_[std::size_t(k)].alive = false;
        if (count >= loop) {  // the whole loop closed to a point
            live -= count;
            return;
        }
        const int m = add_vertex(F.L, Lst.R, x, y, now_, node);
        live -= count - 1;
        link(F.prev, m);
        link(m, Lst.next);
        finish_if_pair(m, live);
    }

    bool do_split(const Event& ev, int& live) {
        const int iv = ev.v, ia = ev.a;
        const int ib = V_[std::size_t(ia)].next;
        const Vtx V = V_[std::size_t(iv)];
        const int edge = V_[std::size_t(ia)].R;
        double x, y;
        pos(V, now_, x, y);
        const int node = new_node(x, y, now_);
        arcs_.push_back({V.node, node, V.L, V.R});
        const int v1 = add_vertex(V.L, edge, x, y, now_, node);
        const int v2 = add_vertex(edge, V.R, x, y, now_, node);
        V_[std::size_t(iv)].alive = false;
        ++live;
        const int vp = V.prev, vn = V.next;
        link(vp, v1);
        link(v1, ib);
        link(ia, v2);
        link(v2, vn);
        finish_if_pair(v1, live);
        finish_if_pair(v2, live);
        return true;
    }
};

}  // namespace

// The result is checked against what a straight skeleton must be, so that an outline whose edges are almost parallel (the
// corners then run off at huge speed and rounding decides the order of events) is refused instead of giving a wrong roof: every
// node lies at height `t` over the line of each face's edge, and the faces add up to the outline's area. "" when it is right.
static std::string verify_skeleton(const std::vector<Vec2>& polygon, const StraightSkeleton& sk) {
    const std::size_t n = polygon.size();
    double lo = 1e300, hi = -1e300, area = 0, faceArea = 0;
    for (const Vec2& p : polygon)
        lo = std::min({lo, double(p.x), double(p.y)}), hi = std::max({hi, double(p.x), double(p.y)});
    const double tol = 1e-4 * std::max(hi - lo, 1e-9);
    for (std::size_t e = 0; e < n; ++e) {
        const Vec2 a = polygon[e], b = polygon[(e + 1) % n];
        area += double(a.x) * b.y - double(b.x) * a.y;
        const double dx = double(b.x) - a.x, dy = double(b.y) - a.y, len = std::sqrt(dx * dx + dy * dy);
        const double nx = -(double(b.y) - a.y) / len, ny = (double(b.x) - a.x) / len;
        const std::vector<int>& face = sk.faces[e];
        double twice = 0;
        for (std::size_t i = 0; i < face.size(); ++i) {
            const SkeletonNode& p = sk.nodes[std::size_t(face[i])];
            const SkeletonNode& q = sk.nodes[std::size_t(face[(i + 1) % face.size()])];
            if (std::fabs(nx * (p.x - a.x) + ny * (p.y - a.y) - p.t) > tol)
                return std::format(
                    "the roof over edge {} does not fit (two edges that face each other are almost parallel)", e);
            twice += p.x * q.y - q.x * p.y;
        }
        if (twice < -tol * (hi - lo)) return std::format("the roof over edge {} turns over", e);
        faceArea += twice;
    }
    if (std::fabs(faceArea - area) > 1e-4 * std::fabs(area))
        return "the slopes of the roof do not add up to the outline (two edges that face each other are almost "
               "parallel)";
    return {};
}

Result<StraightSkeleton> straight_skeleton(const std::vector<Vec2>& polygon) {
    if (polygon.size() < 3)
        return make_error("a straight skeleton needs at least 3 points", "Give the corners of a polygon.");
    double area = 0;
    for (std::size_t i = 0; i < polygon.size(); ++i) {
        const Vec2 a = polygon[i], b = polygon[(i + 1) % polygon.size()];
        area += double(a.x) * b.y - double(b.x) * a.y;
        if (!(length(b - a) > 1e-6f))
            return make_error(
                std::format("polygon points {} and {} are in the same place", i, (i + 1) % polygon.size()),
                "Remove the repeated point.");
    }
    if (!(area > 0))
        return make_error("a straight skeleton needs a counter-clockwise polygon with an area",
                          "Reverse the points (the interior is on the left of the walk).");
    Simulation sim(polygon);
    std::string why = sim.run();
    StraightSkeleton out;
    if (why.empty()) why = sim.faces(out.nodes, out.faces);
    if (why.empty()) why = verify_skeleton(polygon, out);
    if (!why.empty())
        return make_error(
            "the roof cannot be built on this outline: " + why,
            "Simplify the footprint (no tiny notches or spikes, no points on a line), or use a flat roof.");
    return out;
}

}  // namespace fa
