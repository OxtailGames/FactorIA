// Retopology, extraction: the working mesh is coarsened to the lattice of the position field by edge collapses, evened
// out by flips and smoothing, and its triangles are paired into faces (model_retopo_internal.h). A collapse or a flip
// happens only when the surface stays manifold, keeps its holes and pieces, and turns no face over.
#include <algorithm>
#include <array>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <iterator>
#include <utility>
#include <vector>

#include "fa/core/command.h"
#include "model_retopo_internal.h"

namespace fa::retopo {

namespace {

constexpr std::uint32_t kNone = 0xFFFFFFFFu;
constexpr double kTurn = 0.2;            // a face may not turn further than this cosine
constexpr std::size_t kMaxValence = 24;  // neighbours of a vertex after a collapse
constexpr int kMaxRounds = 64;           // of one collapse pass
constexpr int kFlipPasses = 10, kRelaxSteps = 4, kFinalRelaxSteps = 6;
constexpr std::size_t kPathSearch = 256;  // faces visited looking for one more pair
constexpr double kOff = 0.35;  // how far, in lattice spacings, the middle of a triangle may stand from the surface

// The constraint bits of the side of `tri` between x and y.
std::uint8_t side_flags(const Tri& tri, std::uint32_t x, std::uint32_t y) {
    for (std::size_t k = 0; k < 3; ++k)
        if (edge_key(tri.v[k], tri.v[(k + 1) % 3]) == edge_key(x, y)) return tri.f[k];
    return 0;
}

// The third corner of a triangle with x and y; `forward` says whether it walks x -> y.
std::uint32_t third(const Tri& tri, std::uint32_t x, std::uint32_t y, bool& forward) {
    for (std::size_t k = 0; k < 3; ++k) {
        const std::uint32_t a = tri.v[k], b = tri.v[(k + 1) % 3];
        if ((a == x && b == y) || (a == y && b == x)) {
            forward = a == x;
            return tri.v[(k + 2) % 3];
        }
    }
    forward = false;
    return kNone;
}

void erase_value(std::vector<std::uint32_t>& list, std::uint32_t value) {
    list.erase(std::remove(list.begin(), list.end(), value), list.end());
}

struct Extractor {
    DMesh& m;
    const Reference& ref;
    double h;
    std::vector<P> rep;          // the lattice point each vertex stands for
    std::vector<double> weight;  // how many vertices it stands for
    std::vector<std::uint32_t> nu, nv, common;

    bool on_seam(std::uint32_t v) const {
        for (std::uint32_t t : m.vt[v])
            for (std::size_t k = 0; k < 3; ++k)
                if ((m.t[t].f[k] & kSeamEdge) && (m.t[t].v[k] == v || m.t[t].v[(k + 1) % 3] == v)) return true;
        return false;
    }

    // `target` with the mirror coordinate of `v` when v lies on the mirror plane.
    P on_plane(std::uint32_t v, P target) const {
        if (m.seamAxis >= 0 && on_seam(v)) set_axis(target, m.seamAxis, axis_of(m.p[v], m.seamAxis));
        return target;
    }

    // Does the triangle cut across the surface: no face turned the same way near its middle? (Its corners are on the
    // surface, so a small one cannot.)
    bool cuts(const std::array<P, 3>& c, const P& normal, double longestSq) const {
        const double reach = kOff * h;
        if (longestSq <= 2.25 * reach * reach) return false;
        return !ref.surface.faces_like((c[0] + c[1] + c[2]) * (1.0 / 3.0), normal, reach);
    }

    // Would triangle `t` turn over (or lose its area) with `moved` standing at `at` under the name `as`?
    bool turns(std::uint32_t t, std::uint32_t moved, std::uint32_t as, const P& at) const {
        std::array<std::uint32_t, 3> id = m.t[t].v;
        std::array<P, 3> c = {m.p[id[0]], m.p[id[1]], m.p[id[2]]};
        const P before = cross(c[1] - c[0], c[2] - c[0]);
        for (std::size_t k = 0; k < 3; ++k)
            if (id[k] == moved) {
                c[k] = at;
                id[k] = as;
            }
        const P after = cross(c[1] - c[0], c[2] - c[0]);
        const double length = norm(after);
        const double longest = std::max({norm_sq(c[1] - c[0]), norm_sq(c[2] - c[1]), norm_sq(c[0] - c[2])});
        if (!(length > 1e-6 * longest)) return true;
        const P normal = after * (1.0 / length);
        if (norm(before) > 1e-9 * longest && dot(normal, unit(before)) < kTurn) return true;
        for (std::size_t k = 0; k < 3; ++k)
            if (m.kind(id[k]) == 0 && dot(normal, m.n[id[k]]) < kTurn) return true;
        return cuts(c, normal, longest);
    }

    // Removes u by moving it onto v. False (and nothing changed) when that would damage the surface.
    bool collapse(std::uint32_t u, std::uint32_t v) {
        std::array<std::uint32_t, 4> around{};
        const int count = m.edge_tris(u, v, around);
        if (count < 1 || count > 2) return false;
        const std::uint8_t flags = m.edge_flags(u, v);
        const int ku = m.kind(u), kv = m.kind(v);
        if (flags ? ku > 1 : ku > 0) return false;  // u may only slide along the line it is on

        std::array<std::uint32_t, 2> opposite = {kNone, kNone};
        for (int c = 0; c < count; ++c) {
            bool forward = false;
            opposite[std::size_t(c)] = third(m.t[around[std::size_t(c)]], u, v, forward);
        }
        m.neighbors(u, nu);
        m.neighbors(v, nv);
        common.clear();
        std::set_intersection(nu.begin(), nu.end(), nv.begin(), nv.end(), std::back_inserter(common));
        if (common.size() != std::size_t(count)) return false;  // it would pinch the surface
        for (int c = 0; c < count; ++c) {
            const std::uint32_t x = opposite[std::size_t(c)];
            if (x == kNone || (m.edge_flags(u, x) && m.edge_flags(v, x))) return false;  // two lines would become one
        }
        if (nu.size() + nv.size() - common.size() - 2 > kMaxValence) return false;
        if (m.seamAxis >= 0 &&
            on_seam(v))  // no new edge from seam to seam across a half (mirrored it would have four faces)
            for (std::uint32_t x : nu)
                if (x != v && !std::binary_search(common.begin(), common.end(), x) && on_seam(x) &&
                    !(m.edge_flags(u, x) & kSeamEdge))
                    return false;
        for (std::uint32_t t : m.vt[u]) {
            const Tri& tri = m.t[t];
            if (tri.v[0] == v || tri.v[1] == v || tri.v[2] == v) continue;
            std::array<std::uint32_t, 2> other{};
            std::size_t n = 0;
            for (std::uint32_t x : tri.v)
                if (x != u && n < 2) other[n++] = x;
            for (std::uint32_t s : m.vt[v]) {
                const auto& w = m.t[s].v;
                const bool hasU = w[0] == u || w[1] == u || w[2] == u;
                if (!hasU && (w[0] == other[0] || w[1] == other[0] || w[2] == other[0]) &&
                    (w[0] == other[1] || w[1] == other[1] || w[2] == other[1]))
                    return false;  // the face exists already
            }
        }

        auto allowed = [&](const P& at) {
            for (std::uint32_t t : m.vt[u]) {
                const auto& w = m.t[t].v;
                if (w[0] != v && w[1] != v && w[2] != v && turns(t, u, v, at)) return false;
            }
            for (std::uint32_t t : m.vt[v]) {
                const auto& w = m.t[t].v;
                if (w[0] != u && w[1] != u && w[2] != u && turns(t, v, v, at)) return false;
            }
            return true;
        };
        P target = m.p[v];
        if (ku == kv && kv < 2) {
            const double wu = weight[u], wv = weight[v];
            const P middle = (m.p[u] * wu + m.p[v] * wv) * (1.0 / (wu + wv));
            target =
                on_plane(v, kv == 0 ? ref.surface.closest(middle, &m.n[v]).point : ref.lines.closest(middle).point);
        }
        if (!allowed(target)) {
            target = m.p[v];
            if (!allowed(target)) return false;
        }

        std::array<std::uint8_t, 2> merged = {0, 0};
        for (int c = 0; c < count; ++c)
            merged[std::size_t(c)] =
                std::uint8_t(m.edge_flags(u, opposite[std::size_t(c)]) | m.edge_flags(v, opposite[std::size_t(c)]));
        const std::vector<std::uint32_t> tris = m.vt[u];
        for (std::uint32_t t : tris) {
            Tri& tri = m.t[t];
            if (tri.v[0] == v || tri.v[1] == v || tri.v[2] == v) {
                tri.alive = false;
                for (std::uint32_t x : tri.v) erase_value(m.vt[x], t);
            } else {
                for (std::uint32_t& x : tri.v)
                    if (x == u) x = v;
                m.vt[v].push_back(t);
            }
        }
        m.vt[u].clear();
        for (int c = 0; c < count; ++c) m.set_edge_flags(v, opposite[std::size_t(c)], merged[std::size_t(c)]);
        m.p[v] = target;
        if (ku == kv) {
            rep[v] = (rep[u] * weight[u] + rep[v] * weight[v]) * (1.0 / (weight[u] + weight[v]));
            weight[v] += weight[u];
        }
        return true;
    }

    std::vector<std::uint64_t> edges() const {
        std::vector<std::uint64_t> out;
        for (const Tri& tri : m.t)
            if (tri.alive)
                for (std::size_t k = 0; k < 3; ++k) out.push_back(edge_key(tri.v[k], tri.v[(k + 1) % 3]));
        std::sort(out.begin(), out.end());
        out.erase(std::unique(out.begin(), out.end()), out.end());
        return out;
    }

    // Collapses the edges shorter than `limit`, measured between lattice points or between the vertices, shortest
    // first.
    bool collapse_pass(double limit, bool lattice) {
        struct Candidate {
            double key;
            std::uint32_t a, b;
        };
        std::vector<Candidate> list;
        std::vector<std::uint8_t> touched;
        for (int round = 0; round < kMaxRounds; ++round) {
            if (command_cancelled()) return false;
            list.clear();
            for (std::uint64_t e : edges()) {
                const std::uint32_t a = std::uint32_t(e >> 32), b = std::uint32_t(e);
                const double d = lattice ? norm_sq(rep[a] - rep[b]) : norm_sq(m.p[a] - m.p[b]);
                if (d < limit * limit) list.push_back({d, a, b});
            }
            std::sort(list.begin(), list.end(), [](const Candidate& x, const Candidate& y) {
                if (x.key != y.key) return x.key < y.key;
                return x.a != y.a ? x.a < y.a : x.b < y.b;
            });
            touched.assign(m.p.size(), 0);
            std::size_t done = 0;
            for (const Candidate& c : list) {
                // A round may take long (around a vertex shared by thousands of thin triangles), so a cancel is seen
                // in the middle of it, here and in the loops below.
                if (command_cancelled()) return false;
                if (touched[c.a] || touched[c.b] || m.vt[c.a].empty() || m.vt[c.b].empty()) continue;
                std::uint32_t from = c.b, to = c.a;  // the freer one goes, then the lighter one
                const int ka = m.kind(c.a), kb = m.kind(c.b);
                if (ka < kb || (ka == kb && weight[c.a] < weight[c.b])) std::swap(from, to);
                if (collapse(from, to) || collapse(to, from)) {
                    touched[c.a] = touched[c.b] = 1;
                    ++done;
                }
            }
            if (done == 0) break;
        }
        return true;
    }

    // Swaps the diagonal of two triangles where the other one is shorter.
    bool flip_edges() {
        for (int pass = 0; pass < kFlipPasses; ++pass) {
            if (command_cancelled()) return false;
            std::vector<std::uint8_t> touched(m.t.size(), 0);
            std::size_t done = 0;
            for (std::uint64_t e : edges()) {
                std::uint32_t u = std::uint32_t(e >> 32), v = std::uint32_t(e);
                std::array<std::uint32_t, 4> around{};
                if (m.edge_tris(u, v, around) != 2 || m.edge_flags(u, v)) continue;
                std::uint32_t t1 = around[0], t2 = around[1];
                if (touched[t1] || touched[t2]) continue;
                bool forward = false, other = false;
                std::uint32_t a = third(m.t[t1], u, v, forward);
                std::uint32_t b = third(m.t[t2], u, v, other);
                if (!forward) {  // t1 walks u -> v, t2 walks v -> u
                    std::swap(t1, t2);
                    std::swap(a, b);
                }
                if (a == b || a == kNone || b == kNone) continue;
                if (m.seamAxis >= 0 && on_seam(a) && on_seam(b)) continue;
                if (!(norm_sq(m.p[a] - m.p[b]) < 0.96 * norm_sq(m.p[u] - m.p[v]))) continue;
                m.neighbors(u, nu);
                m.neighbors(v, nv);
                if (nu.size() <= 3 || nv.size() <= 3) continue;
                std::array<std::uint32_t, 4> existing{};
                if (m.edge_tris(a, b, existing) > 0) continue;
                const P c1 = m.cross_of(t1), c2 = m.cross_of(t2);
                const P average = unit(c1 + c2);
                auto fine = [&](std::uint32_t x, std::uint32_t y, std::uint32_t z) {
                    const P c = cross(m.p[y] - m.p[x], m.p[z] - m.p[x]);
                    const double longest =
                        std::max({norm_sq(m.p[y] - m.p[x]), norm_sq(m.p[z] - m.p[y]), norm_sq(m.p[x] - m.p[z])});
                    if (!(norm(c) > 1e-6 * longest)) return false;
                    const P n = unit(c);
                    return dot(n, average) > 0.5 && dot(n, unit(c1)) > kTurn && dot(n, unit(c2)) > kTurn &&
                           !cuts({m.p[x], m.p[y], m.p[z]}, n, longest);
                };
                if (!fine(u, b, a) || !fine(v, a, b)) continue;
                const std::uint8_t ub = side_flags(m.t[t2], u, b), bv = side_flags(m.t[t2], b, v),
                                   va = side_flags(m.t[t1], v, a), au = side_flags(m.t[t1], a, u);
                m.t[t1].v = {u, b, a};
                m.t[t1].f = {ub, 0, au};
                m.t[t2].v = {v, a, b};
                m.t[t2].f = {va, 0, bv};
                erase_value(m.vt[v], t1);
                m.vt[b].push_back(t1);
                erase_value(m.vt[u], t2);
                m.vt[a].push_back(t2);
                touched[t1] = touched[t2] = 1;
                ++done;
            }
            if (done == 0) break;
        }
        return true;
    }

    bool try_move(std::uint32_t v, const P& target) {
        for (std::uint32_t t : m.vt[v])
            if (turns(t, v, v, target)) return false;
        m.p[v] = target;
        return true;
    }

    // Puts every vertex on its lattice point, then spreads them evenly.
    bool settle() {
        for (std::size_t i = 0; i < m.p.size(); ++i) {
            if (command_cancelled()) return false;
            const std::uint32_t v = std::uint32_t(i);
            if (m.vt[v].empty()) continue;
            const int kind = m.kind(v);
            if (kind == 2) continue;
            const P target =
                on_plane(v, kind == 0 ? ref.surface.closest(rep[v], &m.n[v]).point : ref.lines.closest(rep[v]).point);
            if (!try_move(v, target)) try_move(v, on_plane(v, (target + m.p[v]) * 0.5));
        }
        std::vector<std::uint32_t> around;
        for (int step = 0; step < kRelaxSteps; ++step) {
            if (command_cancelled()) return false;
            for (std::size_t i = 0; i < m.p.size(); ++i) {
                if (command_cancelled()) return false;
                const std::uint32_t v = std::uint32_t(i);
                if (m.vt[v].empty()) continue;
                const int kind = m.kind(v);
                if (kind == 2) continue;
                m.neighbors(v, around);
                P sum{};
                std::size_t n = 0;
                for (std::uint32_t x : around)
                    if (kind == 0 || m.edge_flags(v, x)) {
                        sum += m.p[x];
                        ++n;
                    }
                if (n < 2) continue;
                const P middle = sum * (1.0 / double(n));
                try_move(v, on_plane(v, kind == 0 ? ref.surface.closest(middle, &m.n[v]).point
                                                  : ref.lines.closest(middle).point));
            }
        }
        return true;
    }

    // ---- pairing ----------------------------------------------------------------------------------------------------

    struct Pairing {
        std::uint32_t a, b;  // triangles
        double score;
    };

    // The quad that the two triangles of edge (u, v) make, or false when it would be a bad one.
    bool quad_of(std::uint32_t u, std::uint32_t v, std::uint32_t t1, std::uint32_t t2,
                 std::array<std::uint32_t, 4>& quad, const std::vector<P>& q, double& score) const {
        bool forward = false, other = false;
        std::uint32_t a = third(m.t[t1], u, v, forward);
        std::uint32_t b = third(m.t[t2], u, v, other);
        if (!forward) {
            std::swap(t1, t2);
            std::swap(a, b);
        }
        if (a == kNone || b == kNone || a == b) return false;
        quad = {u, b, v, a};
        const P c1 = unit(m.cross_of(t1)), c2 = unit(m.cross_of(t2));
        const double flat = dot(c1, c2);
        if (!(flat > kTurn)) return false;
        const P normal = unit(c1 + c2);
        double square = 0, align = 0;
        for (std::size_t i = 0; i < 4; ++i) {
            const P here = m.p[quad[i]];
            const P next = unit(m.p[quad[(i + 1) % 4]] - here), previous = unit(m.p[quad[(i + 3) % 4]] - here);
            const double cosine = dot(next, previous);
            if (!(dot(cross(next, previous), normal) > 0.17) || cosine < -0.94)
                return false;  // concave or a straight angle
            square = std::max(square, std::fabs(cosine));
            const P along = q[quad[i]], across = cross(m.n[quad[i]], along);
            align += std::min(std::fabs(dot(next, along)), std::fabs(dot(next, across)));
        }
        score = square + 0.5 * (1.0 - flat) + 0.25 * align;
        return true;
    }

    // Pairs triangles into quads: the best shaped first, then longer chains of swaps that free one more pair.
    std::vector<std::uint32_t> pair_triangles(const std::vector<P>& q) const {
        std::vector<Pairing> list;
        for (std::uint64_t e : edges()) {
            const std::uint32_t u = std::uint32_t(e >> 32), v = std::uint32_t(e);
            std::array<std::uint32_t, 4> around{}, quad{};
            if (m.edge_tris(u, v, around) != 2 || m.edge_flags(u, v)) continue;
            if (m.t[around[0]].region != m.t[around[1]].region) continue;
            double score = 0;
            if (quad_of(u, v, around[0], around[1], quad, q, score)) list.push_back({around[0], around[1], score});
        }
        std::stable_sort(list.begin(), list.end(),
                         [](const Pairing& x, const Pairing& y) { return x.score < y.score; });
        std::vector<std::uint32_t> partner(m.t.size(), kNone);
        std::vector<std::array<std::uint32_t, 3>> next(m.t.size(), {kNone, kNone, kNone});  // best partner first
        for (const Pairing& c : list) {
            for (const auto& [from, to] : {std::make_pair(c.a, c.b), std::make_pair(c.b, c.a)})
                for (std::uint32_t& slot : next[from])
                    if (slot == kNone) {
                        slot = to;
                        break;
                    }
            if (partner[c.a] == kNone && partner[c.b] == kNone) {
                partner[c.a] = c.b;
                partner[c.b] = c.a;
            }
        }
        std::vector<std::uint32_t> seen(m.t.size(), kNone), via(m.t.size(), kNone), mid(m.t.size(), kNone), queue;
        for (std::size_t i = 0; i < m.t.size(); ++i) {
            const std::uint32_t start = std::uint32_t(i);
            if (!m.t[i].alive || partner[i] != kNone) continue;
            queue.assign(1, start);
            seen[i] = start;
            bool found = false;
            for (std::size_t head = 0; head < queue.size() && !found && queue.size() < kPathSearch; ++head) {
                const std::uint32_t x = queue[head];
                for (std::uint32_t y : next[x]) {
                    if (y == kNone || y == partner[x] || seen[y] == start) continue;
                    if (partner[y] == kNone) {
                        std::uint32_t a = x, b = y;
                        for (;;) {  // swap the pairs back along the path
                            partner[a] = b;
                            partner[b] = a;
                            if (a == start) break;
                            b = mid[a];
                            a = via[a];
                        }
                        found = true;
                        break;
                    }
                    const std::uint32_t z = partner[y];
                    if (seen[z] == start) continue;
                    seen[y] = seen[z] = start;
                    via[z] = x;
                    mid[z] = y;
                    queue.push_back(z);
                }
            }
        }
        return partner;
    }

    PolyMesh build(const std::vector<std::uint32_t>& partner) const {
        PolyMesh out;
        std::vector<std::uint32_t> map(m.p.size(), kNone);
        auto vertex = [&](std::uint32_t v) {
            if (map[v] == kNone) {
                map[v] = std::uint32_t(out.p.size());
                out.p.push_back(m.p[v]);
                out.n.push_back(m.n[v]);
                out.corner.push_back(m.kind(v) == 2 ? 1 : 0);
            }
            return map[v];
        };
        for (std::size_t i = 0; i < m.t.size(); ++i) {
            const Tri& tri = m.t[i];
            if (!tri.alive) continue;
            const std::uint32_t o = partner[i];
            PolyFace face;
            face.region = tri.region;
            if (o == kNone) {
                face.n = 3;
                for (std::size_t k = 0; k < 3; ++k) face.v[k] = vertex(tri.v[k]);
                out.faces.push_back(face);
            } else if (std::size_t(o) > i) {
                face.n = 4;
                std::size_t k = 0;  // the side of this triangle that the other one shares
                const auto& w = m.t[o].v;
                auto shared = [&](std::uint32_t x) { return w[0] == x || w[1] == x || w[2] == x; };
                while (k < 2 && !(shared(tri.v[k]) && shared(tri.v[(k + 1) % 3]))) ++k;
                const std::uint32_t u = tri.v[k], v = tri.v[(k + 1) % 3], a = tri.v[(k + 2) % 3];
                bool forward = false;
                const std::uint32_t b = third(m.t[o], u, v, forward);
                face.v = {vertex(u), vertex(b), vertex(v), vertex(a)};
                out.faces.push_back(face);
            }
        }
        for (const Tri& tri : m.t) {
            if (!tri.alive) continue;
            for (std::size_t k = 0; k < 3; ++k)
                if (tri.f[k]) out.features.push_back({edge_key(map[tri.v[k]], map[tri.v[(k + 1) % 3]]), tri.f[k]});
        }
        return out;
    }
};

void sort_features(std::vector<EdgeBits>& features) {
    std::sort(features.begin(), features.end(), [](const EdgeBits& a, const EdgeBits& b) { return a.key < b.key; });
    std::size_t n = 0;
    for (std::size_t i = 0; i < features.size(); ++i) {
        if (n > 0 && features[n - 1].key == features[i].key)
            features[n - 1].bits |= features[i].bits;
        else
            features[n++] = features[i];
    }
    features.resize(n);
}

// The smallest agreement between the turn at a corner and the face's normal: 1 = convex and flat, below 0 = folded.
double face_quality(const PolyMesh& mesh, const PolyFace& f) {
    const P normal = unit(mesh.newell(f));
    double worst = 1;
    for (int i = 0; i < f.n; ++i) {
        const P here = mesh.p[f.v[std::size_t(i)]];
        const P next = mesh.p[f.v[std::size_t((i + 1) % f.n)]] - here;
        const P previous = mesh.p[f.v[std::size_t((i + f.n - 1) % f.n)]] - here;
        worst = std::min(worst, dot(unit(cross(next, previous)), normal));
    }
    return worst;
}

// Every face into one quad per corner, with a new vertex on each edge and in the middle of each face.
void split_faces(PolyMesh& mesh, const Reference& ref, int seamAxis) {
    std::vector<std::uint64_t> edges;
    for (const PolyFace& f : mesh.faces)
        for (int i = 0; i < f.n; ++i) edges.push_back(edge_key(f.v[std::size_t(i)], f.v[std::size_t((i + 1) % f.n)]));
    std::sort(edges.begin(), edges.end());
    edges.erase(std::unique(edges.begin(), edges.end()), edges.end());
    const std::uint32_t base = std::uint32_t(mesh.p.size());
    std::vector<EdgeBits> features;
    for (std::size_t i = 0; i < edges.size(); ++i) {
        if (command_cancelled()) return;  // relax() sees it too and gives up
        const std::uint32_t a = std::uint32_t(edges[i] >> 32), b = std::uint32_t(edges[i]);
        const std::uint8_t bits = mesh.edge_bits(a, b);
        const P middle = (mesh.p[a] + mesh.p[b]) * 0.5;
        const P normal = unit(mesh.n[a] + mesh.n[b], mesh.n[a]);
        P at = bits ? ref.lines.closest(middle).point : ref.surface.closest(middle, &normal).point;
        if ((bits & kSeamEdge) && seamAxis >= 0) set_axis(at, seamAxis, axis_of(mesh.p[a], seamAxis));
        const std::uint32_t id = base + std::uint32_t(i);
        mesh.p.push_back(at);
        mesh.n.push_back(normal);
        mesh.corner.push_back(0);
        if (bits) {
            features.push_back({edge_key(a, id), bits});
            features.push_back({edge_key(id, b), bits});
        }
    }
    auto middle_of = [&](std::uint32_t a, std::uint32_t b) {
        return base + std::uint32_t(std::lower_bound(edges.begin(), edges.end(), edge_key(a, b)) - edges.begin());
    };
    std::vector<PolyFace> faces;
    faces.reserve(mesh.faces.size() * 4);
    for (const PolyFace& f : mesh.faces) {
        if (command_cancelled()) return;
        const P normal = unit(mesh.newell(f));
        const P flatCenter = mesh.center(f);
        const std::uint32_t center = std::uint32_t(mesh.p.size());
        mesh.p.push_back(ref.surface.closest(flatCenter, &normal).point);
        mesh.n.push_back(normal);
        mesh.corner.push_back(0);
        const std::size_t first = faces.size();
        for (int i = 0; i < f.n; ++i) {
            const std::uint32_t v = f.v[std::size_t(i)];
            const std::uint32_t next = middle_of(v, f.v[std::size_t((i + 1) % f.n)]);
            const std::uint32_t previous = middle_of(f.v[std::size_t((i + f.n - 1) % f.n)], v);
            faces.push_back({{v, next, center, previous}, 4, f.region});
        }
        for (std::size_t i = first; i < faces.size(); ++i)
            if (face_quality(mesh, faces[i]) <= 0) {
                mesh.p[center] = flatCenter;
                break;
            }
    }
    mesh.faces = std::move(faces);
    sort_features(features);
    mesh.features = std::move(features);
}

// How far the middle of a face stands from the surface that is turned its way.
double face_off(const PolyMesh& mesh, const PolyFace& f, const Reference& ref) {
    const P normal = unit(mesh.newell(f));
    return std::sqrt(ref.surface.closest(mesh.center(f), &normal).distSq);
}

// Did moving vertex `v` (from `old`) leave one of its faces further across the surface than the worst was before, and
// more than `reach`?
bool cuts_across(PolyMesh& mesh, const std::vector<std::uint32_t>& around, std::uint32_t v, const P& old,
                 const Reference& ref, double reach) {
    double after = 0;
    for (std::uint32_t i : around) {
        const PolyFace& f = mesh.faces[i];
        if (!ref.surface.faces_like(mesh.center(f), unit(mesh.newell(f)), reach))  // the quick test
            after = std::max(after, face_off(mesh, f, ref));
    }
    if (!(after > reach)) return false;
    const P moved = mesh.p[v];
    mesh.p[v] = old;
    double before = 0;
    for (std::uint32_t i : around) before = std::max(before, face_off(mesh, mesh.faces[i], ref));
    mesh.p[v] = moved;
    return after > before;
}

// Spreads the vertices of the faces evenly over the surface and along the lines, never making a face worse than it is
// or letting one cut across the surface.
bool relax(PolyMesh& mesh, const Reference& ref, double h, int seamAxis) {
    const std::size_t count = mesh.p.size();
    std::vector<std::vector<std::uint32_t>> next(count), faces(count);
    for (std::size_t i = 0; i < mesh.faces.size(); ++i) {
        const PolyFace& f = mesh.faces[i];
        for (int k = 0; k < f.n; ++k) {
            const std::uint32_t a = f.v[std::size_t(k)], b = f.v[std::size_t((k + 1) % f.n)];
            next[a].push_back(b);
            next[b].push_back(a);
            faces[a].push_back(std::uint32_t(i));
        }
    }
    for (auto& list : next) {
        std::sort(list.begin(), list.end());
        list.erase(std::unique(list.begin(), list.end()), list.end());
    }
    std::vector<double> before;
    for (int step = 0; step < kFinalRelaxSteps; ++step) {
        if (command_cancelled()) return false;
        for (std::size_t v = 0; v < count; ++v) {
            if (command_cancelled()) return false;
            if (mesh.corner[v]) continue;
            P all{}, line{};
            std::size_t lines = 0;
            bool seam = false;
            for (std::uint32_t x : next[v]) {
                all += mesh.p[x];
                const std::uint8_t bits = mesh.edge_bits(std::uint32_t(v), x);
                if (!bits) continue;
                line += mesh.p[x];
                ++lines;
                seam = seam || (bits & kSeamEdge);
            }
            if (next[v].size() < 2 || (lines != 0 && lines != 2)) continue;
            P target;
            if (lines == 2) {
                target = ref.lines.closest(line * 0.5).point;
            } else {
                target = ref.surface.closest(all * (1.0 / double(next[v].size())), &mesh.n[v]).point;
            }
            if (seam && seamAxis >= 0) set_axis(target, seamAxis, axis_of(mesh.p[v], seamAxis));
            before.clear();
            for (std::uint32_t f : faces[v]) before.push_back(face_quality(mesh, mesh.faces[f]));
            const P old = mesh.p[v];
            mesh.p[v] = target;
            bool keep = true;
            for (std::size_t k = 0; k < faces[v].size() && keep; ++k)
                keep = !(face_quality(mesh, mesh.faces[faces[v][k]]) < std::min(before[k], 0.3));
            if (!keep || cuts_across(mesh, faces[v], std::uint32_t(v), old, ref, 0.1 * h)) mesh.p[v] = old;
        }
    }
    return true;
}

}  // namespace

std::uint8_t PolyMesh::edge_bits(std::uint32_t a, std::uint32_t b) const {
    const std::uint64_t key = edge_key(a, b);
    const auto it = std::lower_bound(features.begin(), features.end(), key,
                                     [](const EdgeBits& e, std::uint64_t k) { return e.key < k; });
    return it != features.end() && it->key == key ? it->bits : std::uint8_t(0);
}

P PolyMesh::newell(const PolyFace& f) const {
    const P base = p[f.v[0]];
    P sum{};
    for (int i = 1; i + 1 < f.n; ++i) sum += cross(p[f.v[std::size_t(i)]] - base, p[f.v[std::size_t(i + 1)]] - base);
    return sum;
}

P PolyMesh::center(const PolyFace& f) const {
    P sum{};
    for (int i = 0; i < f.n; ++i) sum += p[f.v[std::size_t(i)]];
    return sum * (1.0 / double(f.n));
}

bool extract(DMesh& m, const Fields& fields, const Reference& ref, double h, bool allQuads, PolyMesh& out) {
    report_command_progress("retopo: building faces");
    Extractor e{m, ref, h, fields.o, std::vector<double>(m.p.size(), 1.0), {}, {}, {}};
    for (std::size_t v = 0; v < m.p.size(); ++v)
        if (m.kind(std::uint32_t(v)) == 2) e.rep[v] = m.p[v];
    if (!e.collapse_pass(0.5 * h, true)) return false;
    if (!e.collapse_pass(0.55 * h, false)) return false;
    if (!e.flip_edges() || !e.settle() || !e.flip_edges()) return false;
    out = e.build(e.pair_triangles(fields.q));
    sort_features(out.features);
    if (out.faces.size() > kMaxSplitFaces) {
        out.tooLarge = true;
        return true;
    }
    if (allQuads) split_faces(out, ref, m.seamAxis);
    return relax(out, ref, h, m.seamAxis);
}

}  // namespace fa::retopo
