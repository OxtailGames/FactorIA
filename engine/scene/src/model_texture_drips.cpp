// The "drips" mask of a texturing section: seeds on the steep surfaces walk down the mesh, triangle by triangle, and the texels near
// their paths are marked. See model_texture_internal.h. Deterministic: integer hashes, + - * / sqrt, loops in index order.
#include <algorithm>
#include <cmath>

#include "model_texture_internal.h"

namespace fa::mt {

namespace {

constexpr int kMaxPoints = 128;      // of one drip
constexpr int kMaxCrossings = 4096;  // triangle edges one drip may cross
constexpr float kFlat = 0.2f;    // the part of gravity along the surface below which water stays (about 11.5 degrees)
constexpr float kUnder = -0.5f;  // a normal looking this far down: the drip falls off

struct Seg {
    Vec3 a, b, n;  // ends and the normal of the surface it lies on
    float ra = 0, rb = 0;
};

// For each triangle edge (corner k to k + 1) the triangle across it, -1 at an open edge. Where more than two share an edge, the one
// that continues the surface best.
std::vector<std::array<std::int32_t, 3>> neighbours(const Geo& g) {
    std::vector<Vec3> places;
    const std::vector<std::uint32_t> weld = weld_vertices(g, places);
    struct E {
        std::uint32_t a, b, tri;
        int k;
    };
    std::vector<E> edges;
    edges.reserve(g.tri.size() * 3);
    for (std::size_t t = 0; t < g.tri.size(); ++t) {
        if (!(g.area[t] > 0)) continue;
        for (int k = 0; k < 3; ++k) {
            const std::uint32_t a = weld[g.tri[t][std::size_t(k)]], b = weld[g.tri[t][std::size_t((k + 1) % 3)]];
            if (a != b) edges.push_back({std::min(a, b), std::max(a, b), std::uint32_t(t), k});
        }
    }
    std::sort(edges.begin(), edges.end(),
              [](const E& l, const E& r) { return l.a != r.a ? l.a < r.a : (l.b != r.b ? l.b < r.b : l.tri < r.tri); });
    std::vector<std::array<std::int32_t, 3>> out(g.tri.size(), {-1, -1, -1});
    for (std::size_t i = 0; i < edges.size();) {
        std::size_t j = i + 1;
        while (j < edges.size() && edges[j].a == edges[i].a && edges[j].b == edges[i].b) ++j;
        // (a handful at most on a sane mesh; the cap keeps a degenerate one from being quadratic)
        const std::size_t end = std::min(j, i + 16);
        for (std::size_t x = i; x < end; ++x) {
            float best = -2;
            for (std::size_t y = i; y < end; ++y) {
                if (edges[y].tri == edges[x].tri) continue;
                const float same = dot(g.faceN[edges[x].tri], g.faceN[edges[y].tri]);
                if (same > best) {
                    best = same;
                    out[edges[x].tri][std::size_t(edges[x].k)] = std::int32_t(edges[y].tri);
                }
            }
        }
        i = j;
    }
    return out;
}

struct Walker {
    const Geo& g;
    const std::vector<std::array<std::int32_t, 3>>& next;
    std::vector<Seg>& segs;

    // One drip from point `p` of triangle `t`: at most `maxLen` metres, `radius` wide at the start.
    void walk(std::size_t t, Vec3 p, float maxLen, float radius) const {
        const float step = std::max(maxLen / 64, radius);
        float travelled = 0, lastAt = 0;
        Vec3 last = p, lastN = g.faceN[t];
        int points = 0, stuck = 0;
        std::int32_t from = -1;
        const auto radius_at = [&](float s) { return radius * (1 - 0.5f * s / maxLen); };
        const auto emit = [&] {
            if (travelled > lastAt) {
                segs.push_back({last, p, lastN, radius_at(lastAt), radius_at(travelled)});
                last = p;
                lastAt = travelled;
                ++points;
            }
        };
        float toStep = step;
        for (int crossing = 0; crossing < kMaxCrossings && points < kMaxPoints; ++crossing) {
            const Vec3 n = g.faceN[t];
            if (n.y < kUnder) break;
            const Vec3 down = Vec3{0, -1, 0} + n * n.y;  // gravity along the surface
            const float pull = length(down);
            if (pull < kFlat) break;
            const Vec3 d = down / pull;
            // the edge the path leaves the triangle by
            int exit = -1;
            float reach = 0;
            for (int k = 0; k < 3; ++k) {
                const Vec3 a = g.corner(t, k), edge = g.corner(t, (k + 1) % 3) - a;
                const Vec3 inward = cross(n, edge);
                const float il = length(inward);
                if (!(il > 1e-12f)) continue;
                const float rate = dot(d, inward) / il;
                if (rate > -1e-5f) continue;
                const float dist = std::max(0.0f, dot(p - a, inward) / il) / -rate;
                if (exit < 0 || dist < reach) exit = k, reach = dist;
            }
            if (exit < 0) break;
            // back out of the edge it has just come in by: a valley, where the water stays
            if (from >= 0 && next[t][std::size_t(exit)] == from && reach <= radius * 0.01f) break;
            const float move = std::min({reach, toStep, maxLen - travelled});
            p = p + d * move;
            travelled += move;
            toStep -= move;
            lastN = n;
            stuck = move > radius * 0.001f ? 0 : stuck + 1;
            if (stuck > 16) break;
            if (travelled >= maxLen) break;
            if (move < reach) {  // a step ended inside the triangle
                emit();
                toStep = step;
                continue;
            }
            const std::int32_t across = next[t][std::size_t(exit)];
            if (across < 0) break;
            if (dot(g.faceN[std::size_t(across)], n) < 0.94f) emit();  // the surface turns: the path bends here
            from = std::int32_t(t);
            t = std::size_t(across);
            if (toStep <= 0) {
                emit();
                toStep = step;
            }
        }
        emit();
        // the drop that gathers at the end
        segs.push_back({p, p, lastN, radius * 0.85f, radius * 0.85f});
    }
};

}  // namespace

std::vector<float> compute_drips(const Geo& g, const Texels& t, const std::vector<std::uint8_t>& from, const Drips& d) {
    std::vector<float> out(t.tri.size(), 0.0f);
    // seeds: by area, over the surfaces steep enough for water to run
    std::vector<std::uint32_t> tris;
    std::vector<double> upTo;
    double total = 0;
    for (std::size_t i = 0; i < g.tri.size(); ++i) {
        if (!from[i] || !(g.area[i] > 0) || std::fabs(g.faceN[i].y) > 0.75f) continue;
        total += double(g.area[i]);
        tris.push_back(std::uint32_t(i));
        upTo.push_back(total);
    }
    if (tris.empty() || !(total > 0) || !(d.length > 0) || !(d.width > 0)) return out;
    const auto next = neighbours(g);
    std::vector<Seg> segs;
    const Walker walker{g, next, segs};
    const int count = std::clamp(d.count, 0, kModelMaxDrips);
    for (int i = 0; i < count; ++i) {
        const auto roll = [&](int k) {
            return hash01((std::uint64_t(std::uint32_t(d.seed)) << 32) ^ (std::uint64_t(i) * 8 + std::uint64_t(k)));
        };
        const std::size_t at = std::min<std::size_t>(
            tris.size() - 1,
            std::size_t(std::lower_bound(upTo.begin(), upTo.end(), double(roll(0)) * total) - upTo.begin()));
        const std::size_t tri = tris[at];
        const float su = std::sqrt(roll(1)), r2 = roll(2);
        const Vec3 p = g.corner(tri, 0) * (1 - su) + g.corner(tri, 1) * (su * (1 - r2)) + g.corner(tri, 2) * (su * r2);
        walker.walk(tri, p, d.length * (0.5f + 0.5f * roll(3)), d.width * 0.5f * (0.7f + 0.6f * roll(4)));
    }
    if (segs.empty()) return out;

    // a grid over the paths
    float reach = 0;
    Vec3 lo = segs[0].a, hi = segs[0].a;
    for (const Seg& s : segs) {
        reach = std::max({reach, s.ra, s.rb});
        lo = min(lo, min(s.a, s.b));
        hi = max(hi, max(s.a, s.b));
    }
    lo = lo - Vec3{reach, reach, reach};
    hi = hi + Vec3{reach, reach, reach};
    const float cell = std::max(reach * 2, g.diag / 64);
    const auto cells_of = [&](float span) { return std::clamp(int(span / cell) + 1, 1, 66); };
    const int nx = cells_of(hi.x - lo.x), ny = cells_of(hi.y - lo.y), nz = cells_of(hi.z - lo.z);
    const auto along = [&](float v, float from_, int n) { return std::clamp(int((v - from_) / cell), 0, n - 1); };
    std::vector<std::vector<std::uint32_t>> cells(std::size_t(nx) * std::size_t(ny) * std::size_t(nz));
    for (std::size_t s = 0; s < segs.size(); ++s) {
        const Seg& g0 = segs[s];
        const float r = std::max(g0.ra, g0.rb);
        const Vec3 a = min(g0.a, g0.b) - Vec3{r, r, r}, b = max(g0.a, g0.b) + Vec3{r, r, r};
        for (int z = along(a.z, lo.z, nz); z <= along(b.z, lo.z, nz); ++z)
            for (int y = along(a.y, lo.y, ny); y <= along(b.y, lo.y, ny); ++y)
                for (int x = along(a.x, lo.x, nx); x <= along(b.x, lo.x, nx); ++x)
                    cells[(std::size_t(z) * std::size_t(ny) + std::size_t(y)) * std::size_t(nx) + std::size_t(x)]
                        .push_back(std::uint32_t(s));
    }
    for (std::size_t i = 0; i < t.tri.size(); ++i) {
        if (!t.has(i) || !from[std::size_t(t.tri[i])]) continue;
        const Vec3 p = texel_point(g, t, i);
        if (p.x < lo.x || p.y < lo.y || p.z < lo.z || p.x > hi.x || p.y > hi.y || p.z > hi.z) continue;
        const Vec3 n = g.faceN[std::size_t(t.tri[i])];
        const std::size_t c =
            (std::size_t(along(p.z, lo.z, nz)) * std::size_t(ny) + std::size_t(along(p.y, lo.y, ny))) *
                std::size_t(nx) +
            std::size_t(along(p.x, lo.x, nx));
        float best = 0;
        for (const std::uint32_t s : cells[c]) {
            const Seg& seg = segs[s];
            if (dot(n, seg.n) < 0.3f) continue;  // the other side of a thin wall, or round a corner it did not take
            const Vec3 ab = seg.b - seg.a;
            const float l2 = length_sq(ab);
            const float h = l2 > 0 ? saturate(dot(p - seg.a, ab) / l2) : 0.0f;
            const float r = seg.ra + (seg.rb - seg.ra) * h;
            const float dist = length(p - (seg.a + ab * h));
            if (dist >= r) continue;
            const float v = dist <= r * 0.6f ? 1.0f : smooth((r - dist) / (r * 0.4f));
            best = std::max(best, v);
        }
        out[i] = best;
    }
    return out;
}

}  // namespace fa::mt
