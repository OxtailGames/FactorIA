// Retopology, fields: a four-way direction field and a lattice position field, smoothed from the coarsest level of a
// vertex hierarchy to the working mesh (model_retopo_internal.h). Every sweep is Gauss-Seidel in index order with a
// fixed count.
#include <algorithm>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/command.h"
#include "model_retopo_internal.h"

namespace fa::retopo {

namespace {

constexpr std::uint32_t kNone = 0xFFFFFFFFu;
constexpr int kOrientSweeps = 8, kOrientFineSweeps = 12;
constexpr int kPositionSweeps = 8, kPositionFineSweeps = 16;

struct Level {
    std::vector<P> p, n;
    std::vector<std::uint32_t> start, adj;  // the neighbours of i are adj[start[i] .. start[i + 1])
    std::vector<std::uint8_t> kind;         // DMesh::kind
    std::vector<P> line;                    // kind 1: the direction of the constraint line
    std::vector<P> bend;                    // a principal direction of curvature
    std::vector<double> bendWeight;         // and how much it pulls (0 = not at all)
    std::vector<std::uint32_t> parent;      // the vertex of the next level
};

P flat(const P& v, const P& n) { return v - n * dot(v, n); }

// Fits the shape tensor to how the normal changes towards the neighbours; a surface that bends more one way than the
// other pulls the lattice along it.
void curvature(const DMesh& m, const std::vector<std::uint8_t>& onHard, double h, Level& level) {
    const std::size_t n = level.p.size();
    level.bend.assign(n, P{});
    level.bendWeight.assign(n, 0.0);
    for (std::size_t i = 0; i < n; ++i) {
        if (level.kind[i] != 0) continue;
        const P normal = level.n[i];
        const P u = any_tangent(normal), v = cross(normal, u);
        double m00 = 0, m01 = 0, m11 = 0, m12 = 0, m22 = 0, r0 = 0, r1 = 0, r2 = 0;
        for (std::uint32_t k = level.start[i]; k < level.start[i + 1]; ++k) {
            const std::uint32_t j = level.adj[k];
            if (onHard[j]) continue;  // its normal is the average across a hard edge
            const P e = m.p[j] - m.p[i], d = level.n[j] - normal;
            const double eu = dot(e, u), ev = dot(e, v), du = dot(d, u), dv = dot(d, v);
            m00 += eu * eu;
            m01 += eu * ev;
            m11 += eu * eu + ev * ev;
            m12 += eu * ev;
            m22 += ev * ev;
            r0 += eu * du;
            r1 += ev * du + eu * dv;
            r2 += ev * dv;
        }
        const double c00 = m11 * m22 - m12 * m12, c01 = m01 * m22, c02 = m01 * m12;
        const double det = m00 * c00 - m01 * c01;
        const double scale = m00 + m11 + m22;
        if (!(det > 1e-12 * scale * scale * scale)) continue;
        // [m00 m01 0; m01 m11 m12; 0 m12 m22] [a b c] = [r0 r1 r2]
        const double a = (r0 * c00 - m01 * (r1 * m22 - m12 * r2)) / det;
        const double b = (m00 * (r1 * m22 - m12 * r2) - r0 * c01) / det;
        const double c = (m00 * (m11 * r2 - r1 * m12) - m01 * (m01 * r2) + r0 * c02) / det;
        const double half = (a - c) * 0.5, spread = std::sqrt(half * half + b * b);
        const double weight = std::min(2.0, 8.0 * spread * h);
        if (!(weight > 0.05)) continue;
        const double top = (a + c) * 0.5 + spread;
        double x = b, y = top - a;
        const double x2 = top - c, y2 = b;
        if (x2 * x2 + y2 * y2 > x * x + y * y) {
            x = x2;
            y = y2;
        }
        const P dir = unit(u * x + v * y);
        if (norm_sq(dir) == 0) continue;
        level.bend[i] = dir;
        level.bendWeight[i] = weight;
    }
}

Level finest(const DMesh& m, double h) {
    Level level;
    const std::size_t n = m.p.size();
    level.p = m.p;
    level.n = m.n;
    level.start.assign(n + 1, 0);
    level.kind.assign(n, 0);
    level.line.assign(n, P{});
    std::vector<std::uint8_t> onHard(n, 0);
    std::vector<std::uint32_t> around;
    for (std::size_t i = 0; i < n; ++i) {
        const std::uint32_t v = std::uint32_t(i);
        m.neighbors(v, around);
        level.adj.insert(level.adj.end(), around.begin(), around.end());
        level.start[i + 1] = std::uint32_t(level.adj.size());
        level.kind[i] = std::uint8_t(m.kind(v));
        std::uint32_t first = kNone, second = kNone;
        for (std::uint32_t t : m.vt[i]) {
            const Tri& tri = m.t[t];
            for (std::size_t k = 0; k < 3; ++k) {
                if (!tri.f[k]) continue;
                const std::uint32_t x = tri.v[k], y = tri.v[(k + 1) % 3];
                if (x != v && y != v) continue;
                if (tri.f[k] & kHardEdge) onHard[i] = 1;
                const std::uint32_t o = x == v ? y : x;
                if (first == kNone)
                    first = o;
                else if (o != first && second == kNone)
                    second = o;
            }
        }
        if (level.kind[i] == 1 && second != kNone) {
            const P along = m.p[second] - m.p[first];
            level.line[i] = unit(flat(along, m.n[i]), any_tangent(m.n[i]));
        }
    }
    curvature(m, onHard, h, level);
    return level;
}

// Joins pairs of neighbours that face the same way into one vertex; a constrained one keeps its place and its
// constraint.
Level coarsen(Level& fine) {
    const std::size_t n = fine.p.size();
    fine.parent.assign(n, kNone);
    Level next;
    for (std::size_t i = 0; i < n; ++i) {
        if (fine.parent[i] != kNone) continue;
        std::uint32_t best = kNone;
        double bestDot = 0.5;
        for (std::uint32_t k = fine.start[i]; k < fine.start[i + 1]; ++k) {
            const std::uint32_t j = fine.adj[k];
            if (j == i || fine.parent[j] != kNone) continue;
            const bool lines =
                fine.kind[i] == 1 && fine.kind[j] == 1 && std::fabs(dot(fine.line[i], fine.line[j])) > 0.9;
            if (fine.kind[i] != 0 && fine.kind[j] != 0 && !lines) continue;
            const double d = dot(fine.n[i], fine.n[j]);
            if (d > bestDot) {
                bestDot = d;
                best = j;
            }
        }
        const std::uint32_t id = std::uint32_t(next.p.size());
        fine.parent[i] = id;
        const std::size_t j = best == kNone ? i : best;
        fine.parent[j] = id;
        const std::size_t rep = fine.kind[j] > fine.kind[i] ? j : i;
        const bool pinned = fine.kind[rep] != 0;
        next.p.push_back(pinned ? fine.p[rep] : (fine.p[i] + fine.p[j]) * 0.5);
        next.n.push_back(pinned ? fine.n[rep] : unit(fine.n[i] + fine.n[j], fine.n[rep]));
        next.kind.push_back(fine.kind[rep]);
        next.line.push_back(fine.line[rep]);
        const std::size_t bent = fine.bendWeight[j] > fine.bendWeight[i] ? j : i;
        next.bend.push_back(fine.bend[bent]);
        next.bendWeight.push_back((fine.bendWeight[i] + fine.bendWeight[j]) * 0.5);
    }
    std::vector<std::uint64_t> edges;
    for (std::size_t i = 0; i < n; ++i)
        for (std::uint32_t k = fine.start[i]; k < fine.start[i + 1]; ++k) {
            const std::uint32_t a = fine.parent[i], b = fine.parent[fine.adj[k]];
            if (a != b) edges.push_back(std::uint64_t(a) << 32 | b);
        }
    std::sort(edges.begin(), edges.end());
    edges.erase(std::unique(edges.begin(), edges.end()), edges.end());
    next.start.assign(next.p.size() + 1, 0);
    next.adj.reserve(edges.size());
    for (const std::uint64_t e : edges) {
        ++next.start[std::size_t(e >> 32) + 1];
        next.adj.push_back(std::uint32_t(e));
    }
    for (std::size_t i = 1; i < next.start.size(); ++i) next.start[i] += next.start[i - 1];
    return next;
}

// Adds direction `other` (with its 90-degree turns) to the running `sum` (with its own), weights `have` and `weight`.
void blend(P& sum, const P& n, double have, const P& other, const P& otherNormal, double weight) {
    const std::array<P, 2> a = {sum, cross(n, sum)}, b = {other, cross(otherNormal, other)};
    std::size_t bi = 0, bj = 0;
    double best = -1, sign = 1;
    for (std::size_t i = 0; i < 2; ++i)
        for (std::size_t j = 0; j < 2; ++j) {
            const double d = dot(a[i], b[j]);
            if (std::fabs(d) > best + 1e-9) {  // a margin, so that a tie does not hang on the last bit
                best = std::fabs(d);
                sign = d < 0 ? -1.0 : 1.0;
                bi = i;
                bj = j;
            }
        }
    sum = unit(flat(a[bi] * have + b[bj] * (sign * weight), n), sum);
}

void smooth_orientation(const Level& level, std::vector<P>& q, int sweeps) {
    for (int sweep = 0; sweep < sweeps; ++sweep)
        for (std::size_t i = 0; i < level.p.size(); ++i) {
            if (level.kind[i] == 1) {
                q[i] = level.line[i];
                continue;
            }
            const P n = level.n[i];
            P sum = q[i];
            double have = 0;
            for (std::uint32_t k = level.start[i]; k < level.start[i + 1]; ++k) {
                const std::uint32_t j = level.adj[k];
                const double weight = level.kind[j] == 1 ? 2.0 : 1.0;  // the constraints reach further
                blend(sum, n, have, q[j], level.n[j], weight);
                have += weight;
            }
            if (level.bendWeight[i] > 0) blend(sum, n, have, level.bend[i], n, level.bendWeight[i]);
            q[i] = sum;
        }
}

double nearest(double x) { return std::floor(x + 0.5); }

// The lattice point of (origin, q, n x q) nearest `p`.
P snap_to(const P& origin, const P& q, const P& t, const P& p, double h) {
    return origin + q * (nearest(dot(p - origin, q) / h) * h) + t * (nearest(dot(p - origin, t) / h) * h);
}

// Puts a lattice origin where its vertex allows it.
P constrain(const Level& level, std::size_t i, const P& q, const P& origin, double h) {
    const P p = level.p[i];
    if (level.kind[i] == 2) return p;
    if (level.kind[i] == 1) {
        const P on = p + q * dot(origin - p, q);
        return on + q * (nearest(dot(p - on, q) / h) * h);
    }
    const P t = cross(level.n[i], q);
    const P flatOrigin = origin - level.n[i] * dot(origin - p, level.n[i]);
    return snap_to(flatOrigin, q, t, p, h);
}

void smooth_position(const Level& level, const std::vector<P>& q, std::vector<P>& o, double h, int sweeps) {
    for (int sweep = 0; sweep < sweeps; ++sweep)
        for (std::size_t i = 0; i < level.p.size(); ++i) {
            if (level.kind[i] == 2) {
                o[i] = level.p[i];
                continue;
            }
            const P p = level.p[i], n = level.n[i], qi = q[i], ti = cross(n, qi);
            P sum = o[i];
            double have = 0;
            for (std::uint32_t k = level.start[i]; k < level.start[i + 1]; ++k) {
                const std::uint32_t j = level.adj[k];
                const P qj = q[j], tj = cross(level.n[j], qj), mid = (p + level.p[j]) * 0.5;
                // The corners of each lattice cell around the midpoint; the closest two say how they line up.
                const P baseI =
                    sum + qi * (std::floor(dot(mid - sum, qi) / h) * h) + ti * (std::floor(dot(mid - sum, ti) / h) * h);
                const P baseJ = o[j] + qj * (std::floor(dot(mid - o[j], qj) / h) * h) +
                                tj * (std::floor(dot(mid - o[j], tj) / h) * h);
                std::array<P, 4> ci, cj;
                for (std::size_t c = 0; c < 4; ++c) {
                    ci[c] = baseI + qi * ((c & 1) ? h : 0.0) + ti * ((c & 2) ? h : 0.0);
                    cj[c] = baseJ + qj * ((c & 1) ? h : 0.0) + tj * ((c & 2) ? h : 0.0);
                }
                std::size_t a = 0, b = 0;
                double best = norm_sq(ci[0] - cj[0]);
                for (std::size_t x = 0; x < 4; ++x)
                    for (std::size_t y = 0; y < 4; ++y) {
                        const double d = norm_sq(ci[x] - cj[y]);
                        if (d < best) {
                            best = d;
                            a = x;
                            b = y;
                        }
                    }
                const double weight = level.kind[j] != 0 ? 2.0 : 1.0;
                const P wanted = cj[b] - (ci[a] - sum);
                sum = (sum * have + wanted * weight) * (1.0 / (have + weight));
                sum = sum - n * dot(sum - p, n);
                have += weight;
            }
            o[i] = constrain(level, i, qi, sum, h);
        }
}

}  // namespace

bool solve_fields(const DMesh& m, double h, Fields& out) {
    report_command_progress("retopo: direction field");
    std::vector<Level> levels;
    levels.push_back(finest(m, h));
    while (levels.size() < 24 && levels.back().p.size() > 32) {
        Level next = coarsen(levels.back());
        if (next.p.size() * 10 > levels.back().p.size() * 9) break;
        levels.push_back(std::move(next));
    }

    std::vector<std::vector<P>> q(levels.size());
    for (std::size_t l = levels.size(); l-- > 0;) {
        if (command_cancelled()) return false;
        const Level& level = levels[l];
        q[l].resize(level.p.size());
        for (std::size_t i = 0; i < level.p.size(); ++i) {
            const P n = level.n[i];
            P start = level.bendWeight[i] > 0 ? level.bend[i] : any_tangent(n);
            if (l + 1 < levels.size()) start = q[l + 1][level.parent[i]];
            if (level.kind[i] == 1) start = level.line[i];
            q[l][i] = unit(flat(start, n), any_tangent(n));
        }
        smooth_orientation(level, q[l], l == 0 ? kOrientFineSweeps : kOrientSweeps);
    }

    report_command_progress("retopo: position field");
    std::vector<std::vector<P>> o(levels.size());
    for (std::size_t l = levels.size(); l-- > 0;) {
        if (command_cancelled()) return false;
        const Level& level = levels[l];
        o[l].resize(level.p.size());
        for (std::size_t i = 0; i < level.p.size(); ++i) {
            const P start = l + 1 < levels.size() ? o[l + 1][level.parent[i]] : level.p[i];
            o[l][i] = constrain(level, i, q[l][i], start, h);
        }
        smooth_position(level, q[l], o[l], h, l == 0 ? kPositionFineSweeps : kPositionSweeps);
    }
    out.q = std::move(q[0]);
    out.o = std::move(o[0]);
    return !command_cancelled();
}

}  // namespace fa::retopo
