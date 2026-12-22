// Retopology, preparation: cleaning the input into a manifold surface, the mirror cut, the working mesh with its
// constraint edges, its subdivision, and the closest-point tree (model_retopo_internal.h).
#include <algorithm>
#include <array>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <limits>
#include <map>
#include <numeric>
#include <queue>
#include <utility>
#include <vector>

#include "fa/core/det_math.h"
#include "fa/core/command.h"
#include "model_retopo_internal.h"

namespace fa::retopo {

namespace {

constexpr std::uint32_t kNone = 0xFFFFFFFFu;

// One use of an undirected edge by a triangle; sorted by (key, tri).
struct Use {
    std::uint64_t key;
    std::uint32_t tri;
    bool forward;  // walked from the lower vertex to the higher
    bool operator<(const Use& o) const { return key != o.key ? key < o.key : tri < o.tri; }
};

std::vector<Use> edge_uses(const std::vector<std::array<std::uint32_t, 3>>& t) {
    std::vector<Use> uses;
    uses.reserve(t.size() * 3);
    for (std::size_t i = 0; i < t.size(); ++i)
        for (int k = 0; k < 3; ++k) {
            const std::uint32_t a = t[i][std::size_t(k)], b = t[i][std::size_t((k + 1) % 3)];
            uses.push_back({edge_key(a, b), std::uint32_t(i), a < b});
        }
    std::sort(uses.begin(), uses.end());
    return uses;
}

void drop_unused_vertices(Soup& s) {
    std::vector<std::uint32_t> map(s.p.size(), kNone);
    std::vector<P> p;
    for (auto& tri : s.t)
        for (std::uint32_t& v : tri) {
            if (map[v] == kNone) {
                map[v] = std::uint32_t(p.size());
                p.push_back(s.p[v]);
            }
            v = map[v];
        }
    s.p = std::move(p);
}

// A triangle whose three corners are on a line (or two of them are one vertex).
bool is_flat(const Soup& s, const std::array<std::uint32_t, 3>& t) {
    if (t[0] == t[1] || t[1] == t[2] || t[2] == t[0]) return true;
    const P a = s.p[t[0]], b = s.p[t[1]], c = s.p[t[2]];
    const double longest = std::max({norm_sq(b - a), norm_sq(c - b), norm_sq(a - c)});
    return norm_sq(cross(b - a, c - a)) <= 1e-12 * longest * longest;
}

}  // namespace

void weld(Soup& s, double eps) {
    // Only the vertices in use: a loose one far away would stretch the grid below until everything falls in one cell.
    drop_unused_vertices(s);
    if (s.p.empty()) return;
    P lo = s.p[0];
    for (const P& v : s.p) lo = {std::min(lo.x, v.x), std::min(lo.y, v.y), std::min(lo.z, v.z)};
    const double cell = std::max(eps * 4.0, 1e-12);
    auto coord = [&](double v) {
        return std::uint64_t(std::min(std::max(std::floor(v / cell), 0.0), double((1u << 21) - 2)));
    };
    auto key_of = [](std::uint64_t x, std::uint64_t y, std::uint64_t z) { return (x << 42) | (y << 21) | z; };
    std::vector<std::pair<std::uint64_t, std::uint32_t>> cells(s.p.size());
    for (std::size_t i = 0; i < s.p.size(); ++i)
        cells[i] = {key_of(coord(s.p[i].x - lo.x), coord(s.p[i].y - lo.y), coord(s.p[i].z - lo.z)), std::uint32_t(i)};
    std::sort(cells.begin(), cells.end());
    // Vertices are visited cell by cell, so the list of the ones kept stays sorted by cell and can be searched. Kept
    // ones are further than `eps` from each other: a cell holds few of them, whatever the input.
    std::vector<std::uint32_t> rep(s.p.size(), kNone);
    std::vector<std::pair<std::uint64_t, std::uint32_t>> kept;
    for (const auto& [own, i] : cells) {
        const std::uint64_t x = own >> 42, y = (own >> 21) & 0x1FFFFF, z = own & 0x1FFFFF;
        std::uint32_t found = kNone;
        for (std::uint64_t cx = x > 0 ? x - 1 : 0; cx <= x + 1; ++cx)
            for (std::uint64_t cy = y > 0 ? y - 1 : 0; cy <= y + 1; ++cy) {
                const std::uint64_t first = key_of(cx, cy, z > 0 ? z - 1 : 0), last = key_of(cx, cy, z + 1);
                for (auto it = std::lower_bound(kept.begin(), kept.end(), std::make_pair(first, std::uint32_t(0)));
                     it != kept.end() && it->first <= last; ++it)
                    if (it->second < found && norm_sq(s.p[i] - s.p[it->second]) <= eps * eps) found = it->second;
            }
        if (found == kNone) kept.push_back({own, i});
        rep[i] = found == kNone ? i : found;
    }
    for (auto& tri : s.t)
        for (std::uint32_t& v : tri) v = rep[v];
    drop_unused_vertices(s);
}

void remove_bad_triangles(Soup& s, CleanStats& stats) {
    // Slivers first: the middle corner of a flat triangle is put into the neighbour across its long side, which closes
    // the crack that dropping the sliver alone would leave. A few passes, since a neighbour can be flat itself.
    for (int pass = 0; pass < 4; ++pass) {
        bool anyFlat = false;
        for (std::size_t i = 0; i < s.t.size() && !anyFlat; ++i) anyFlat = is_flat(s, s.t[i]);
        if (!anyFlat) break;
        const std::vector<Use> uses = edge_uses(s.t);
        std::vector<std::uint8_t> touched(s.t.size(), 0), gone(s.t.size(), 0);
        std::vector<std::array<std::uint32_t, 3>> added;
        std::vector<std::uint32_t> addedRegion;
        bool changed = false;
        const std::size_t count = s.t.size();
        for (std::size_t i = 0; i < count; ++i) {
            if (touched[i] || !is_flat(s, s.t[i])) continue;
            const std::array<std::uint32_t, 3> t = s.t[i];
            if (t[0] == t[1] || t[1] == t[2] || t[2] == t[0]) continue;  // nothing to repair: dropped below
            int longest = 0;
            double best = -1;
            for (int k = 0; k < 3; ++k) {
                const double l = norm_sq(s.p[t[std::size_t((k + 1) % 3)]] - s.p[t[std::size_t(k)]]);
                if (l > best) {
                    best = l;
                    longest = k;
                }
            }
            const std::uint32_t a = t[std::size_t(longest)], b = t[std::size_t((longest + 1) % 3)],
                                mid = t[std::size_t((longest + 2) % 3)];
            const std::uint64_t key = edge_key(a, b);
            auto it = std::lower_bound(uses.begin(), uses.end(), Use{key, 0, false});
            for (; it != uses.end() && it->key == key; ++it) {
                const std::uint32_t o = it->tri;
                if (o == i || touched[o] || is_flat(s, s.t[o])) continue;
                const std::array<std::uint32_t, 3> other = s.t[o];
                int k = 0;
                while (k < 3 && edge_key(other[std::size_t(k)], other[std::size_t((k + 1) % 3)]) != key) ++k;
                if (k == 3) continue;
                const std::uint32_t x = other[std::size_t(k)], y = other[std::size_t((k + 1) % 3)],
                                    z = other[std::size_t((k + 2) % 3)];
                if (z == mid) continue;  // the same face the other way round: left to the repeated-face step
                s.t[o] = {x, mid, z};
                added.push_back({mid, y, z});
                addedRegion.push_back(s.region[o]);
                touched[o] = touched[i] = 1;
                gone[i] = 1;
                ++stats.degenerate;
                changed = true;
                break;
            }
        }
        if (!changed) break;
        std::size_t n = 0;
        for (std::size_t i = 0; i < count; ++i)
            if (!gone[i]) {
                s.t[n] = s.t[i];
                s.region[n] = s.region[i];
                ++n;
            }
        s.t.resize(n);
        s.region.resize(n);
        s.t.insert(s.t.end(), added.begin(), added.end());
        s.region.insert(s.region.end(), addedRegion.begin(), addedRegion.end());
    }
    // Whatever is still flat goes, then second copies of a face (the first one stays).
    std::vector<std::uint8_t> keep(s.t.size(), 1);
    std::vector<std::pair<std::array<std::uint32_t, 3>, std::uint32_t>> faces;
    faces.reserve(s.t.size());
    for (std::size_t i = 0; i < s.t.size(); ++i) {
        if (is_flat(s, s.t[i])) {
            keep[i] = 0;
            ++stats.degenerate;
            continue;
        }
        std::array<std::uint32_t, 3> sorted = s.t[i];
        std::sort(sorted.begin(), sorted.end());
        faces.push_back({sorted, std::uint32_t(i)});
    }
    std::sort(faces.begin(), faces.end());
    for (std::size_t i = 1; i < faces.size(); ++i)
        if (faces[i].first == faces[i - 1].first) {
            keep[faces[i].second] = 0;
            ++stats.duplicate;
        }
    std::size_t n = 0;
    for (std::size_t i = 0; i < s.t.size(); ++i)
        if (keep[i]) {
            s.t[n] = s.t[i];
            s.region[n] = s.region[i];
            ++n;
        }
    s.t.resize(n);
    s.region.resize(n);
    drop_unused_vertices(s);
}

void orient(Soup& s, CleanStats& stats) {
    const std::vector<Use> uses = edge_uses(s.t);
    // Neighbours across edges with exactly two faces, and whether they disagree there.
    std::vector<std::array<std::uint32_t, 3>> next(s.t.size(), {kNone, kNone, kNone});
    std::vector<std::array<std::uint8_t, 3>> differs(s.t.size(), {0, 0, 0});
    auto link = [&](std::uint32_t a, std::uint32_t b, bool same) {
        for (std::size_t k = 0; k < 3; ++k)
            if (next[a][k] == kNone) {
                next[a][k] = b;
                differs[a][k] = same ? 1 : 0;
                return;
            }
    };
    for (std::size_t i = 0; i < uses.size();) {
        std::size_t j = i + 1;
        while (j < uses.size() && uses[j].key == uses[i].key) ++j;
        if (j - i == 2) {
            const bool same = uses[i].forward == uses[i + 1].forward;
            link(uses[i].tri, uses[i + 1].tri, same);
            link(uses[i + 1].tri, uses[i].tri, same);
        }
        i = j;
    }
    std::vector<std::uint8_t> seen(s.t.size(), 0), flip(s.t.size(), 0);
    std::vector<std::uint32_t> piece;
    for (std::size_t start = 0; start < s.t.size(); ++start) {
        if (seen[start]) continue;
        piece.assign(1, std::uint32_t(start));
        seen[start] = 1;
        for (std::size_t head = 0; head < piece.size(); ++head) {
            const std::uint32_t c = piece[head];
            for (std::size_t k = 0; k < 3; ++k) {
                const std::uint32_t o = next[c][k];
                if (o == kNone || seen[o]) continue;
                seen[o] = 1;
                flip[o] = std::uint8_t(flip[c] ^ differs[c][k]);
                piece.push_back(o);
            }
        }
        std::size_t flipped = 0;
        for (std::uint32_t c : piece) flipped += flip[c];
        const bool invert = flipped * 2 > piece.size();
        for (std::uint32_t c : piece) {
            if ((flip[c] != 0) == invert) continue;
            std::swap(s.t[c][1], s.t[c][2]);
            ++stats.reoriented;
        }
    }
}

void make_manifold(Soup& s, CleanStats& stats) {
    bool first = true;
    for (int round = 0; round < 8; ++round) {
        // Fans: corners of one vertex joined across the edges that are regular (two faces, opposite directions).
        const std::vector<Use> uses = edge_uses(s.t);
        std::vector<std::uint32_t> parent(s.t.size() * 3);
        std::iota(parent.begin(), parent.end(), 0u);
        auto find = [&](std::uint32_t x) {
            while (parent[x] != x) {
                parent[x] = parent[parent[x]];
                x = parent[x];
            }
            return x;
        };
        auto corner_of = [&](std::uint32_t tri, std::uint32_t v) {
            for (std::uint32_t k = 0; k < 3; ++k)
                if (s.t[tri][k] == v) return tri * 3 + k;
            return tri * 3;
        };
        for (std::size_t i = 0; i < uses.size();) {
            std::size_t j = i + 1;
            while (j < uses.size() && uses[j].key == uses[i].key) ++j;
            if (j - i == 2 && uses[i].forward != uses[i + 1].forward) {
                for (const std::uint32_t v : {std::uint32_t(uses[i].key >> 32), std::uint32_t(uses[i].key)}) {
                    const std::uint32_t a = find(corner_of(uses[i].tri, v)), b = find(corner_of(uses[i + 1].tri, v));
                    if (a != b) parent[std::max(a, b)] = std::min(a, b);
                }
            } else if (first && j - i > 1) {
                ++stats.nonManifoldEdges;
            }
            i = j;
        }
        first = false;
        std::vector<std::uint32_t> owner(s.p.size(), kNone);  // the fan that keeps the vertex
        std::vector<std::uint32_t> copy(s.t.size() * 3, kNone);
        for (std::size_t c = 0; c < s.t.size() * 3; ++c) {
            std::uint32_t& v = s.t[c / 3][c % 3];
            const std::uint32_t root = find(std::uint32_t(c));
            if (copy[root] == kNone) {
                if (owner[v] == kNone) {
                    owner[v] = root;
                    copy[root] = v;
                } else {
                    copy[root] = std::uint32_t(s.p.size());
                    const P at = s.p[v];
                    s.p.push_back(at);
                    owner.push_back(root);
                }
            }
            v = copy[root];
        }
        // An edge can still be shared by too many faces when they are joined through other edges at both ends: the
        // faces beyond the first regular pair get corners of their own.
        const std::vector<Use> after = edge_uses(s.t);
        std::vector<std::uint8_t> isolate(s.t.size(), 0);
        bool bad = false;
        for (std::size_t i = 0; i < after.size();) {
            std::size_t j = i + 1;
            while (j < after.size() && after[j].key == after[i].key) ++j;
            if (j - i > 2 || (j - i == 2 && after[i].forward == after[i + 1].forward)) {
                bool paired = false;
                for (std::size_t k = i + 1; k < j; ++k) {
                    if (!paired && after[k].forward != after[i].forward) {
                        paired = true;
                        continue;
                    }
                    isolate[after[k].tri] = 1;
                    bad = true;
                }
            }
            i = j;
        }
        if (!bad) break;
        for (std::size_t i = 0; i < s.t.size(); ++i) {
            if (!isolate[i]) continue;
            for (std::uint32_t& v : s.t[i]) {
                const P at = s.p[v];
                v = std::uint32_t(s.p.size());
                s.p.push_back(at);
            }
        }
    }
    drop_unused_vertices(s);
}

Soup clip_half(const Soup& s, int axis, double at, double snap) {
    Soup out;
    out.p = s.p;
    std::vector<double> d(s.p.size());
    for (std::size_t i = 0; i < s.p.size(); ++i) {
        d[i] = axis_of(out.p[i], axis) - at;
        if (std::fabs(d[i]) <= snap) {
            d[i] = 0;
            set_axis(out.p[i], axis, at);
        }
    }
    std::map<std::uint64_t, std::uint32_t> cuts;  // edge -> the vertex where it crosses the plane
    auto crossing = [&](std::uint32_t a, std::uint32_t b) {
        const std::uint64_t key = edge_key(a, b);
        const auto it = cuts.find(key);
        if (it != cuts.end()) return it->second;
        const std::uint32_t lo = std::min(a, b), hi = std::max(a, b);  // the same point from either face
        const double t = d[lo] / (d[lo] - d[hi]);
        const P from = out.p[lo], to = out.p[hi];
        P point = from + (to - from) * t;
        set_axis(point, axis, at);
        const std::uint32_t id = std::uint32_t(out.p.size());
        out.p.push_back(point);
        cuts.emplace(key, id);
        return id;
    };
    for (std::size_t i = 0; i < s.t.size(); ++i) {
        const auto& t = s.t[i];
        const double high = std::max({d[t[0]], d[t[1]], d[t[2]]}), low = std::min({d[t[0]], d[t[1]], d[t[2]]});
        if (!(high > 0)) continue;  // the other side, or lying in the plane (the mirror would double it)
        if (low >= 0) {
            out.t.push_back(t);
            out.region.push_back(s.region[i]);
            continue;
        }
        std::array<std::uint32_t, 4> poly{};
        std::size_t n = 0;
        for (std::size_t k = 0; k < 3; ++k) {
            const std::uint32_t a = t[k], b = t[(k + 1) % 3];
            if (d[a] >= 0 && n < 4) poly[n++] = a;
            if (((d[a] > 0 && d[b] < 0) || (d[a] < 0 && d[b] > 0)) && n < 4) poly[n++] = crossing(a, b);
        }
        for (std::size_t k = 1; k + 1 < n; ++k) {
            out.t.push_back({poly[0], poly[k], poly[k + 1]});
            out.region.push_back(s.region[i]);
        }
    }
    drop_unused_vertices(out);
    return out;
}

// ---- working mesh ---------------------------------------------------------------------------------------------------

void DMesh::neighbors(std::uint32_t v, std::vector<std::uint32_t>& out) const {
    out.clear();
    for (std::uint32_t i : vt[v])
        for (std::uint32_t o : t[i].v)
            if (o != v) out.push_back(o);
    std::sort(out.begin(), out.end());
    out.erase(std::unique(out.begin(), out.end()), out.end());
}

int DMesh::edge_tris(std::uint32_t a, std::uint32_t b, std::array<std::uint32_t, 4>& out) const {
    // The shorter of the two lists is read: a vertex with tens of thousands of triangles would otherwise make every
    // walk around it quadratic.
    if (vt[b].size() < vt[a].size()) std::swap(a, b);
    int count = 0;
    for (std::uint32_t i : vt[a]) {
        const Tri& tri = t[i];
        if ((tri.v[0] == b || tri.v[1] == b || tri.v[2] == b) && count < 4) out[std::size_t(count++)] = i;
    }
    return count;
}

std::uint8_t DMesh::edge_flags(std::uint32_t a, std::uint32_t b) const {
    std::uint8_t flags = 0;
    if (vt[b].size() < vt[a].size()) std::swap(a, b);
    for (std::uint32_t i : vt[a]) {
        const Tri& tri = t[i];
        for (std::size_t k = 0; k < 3; ++k) {
            const std::uint32_t x = tri.v[k], y = tri.v[(k + 1) % 3];
            if ((x == a && y == b) || (x == b && y == a)) flags |= tri.f[k];
        }
    }
    return flags;
}

void DMesh::set_edge_flags(std::uint32_t a, std::uint32_t b, std::uint8_t flags) {
    if (vt[b].size() < vt[a].size()) std::swap(a, b);
    for (std::uint32_t i : vt[a]) {
        Tri& tri = t[i];
        for (std::size_t k = 0; k < 3; ++k) {
            const std::uint32_t x = tri.v[k], y = tri.v[(k + 1) % 3];
            if ((x == a && y == b) || (x == b && y == a)) tri.f[k] = flags;
        }
    }
}

int DMesh::kind(std::uint32_t v) const {
    if (corner[v]) return 2;
    // The distinct neighbours across constraint sides: two make a line, anything else but none is a corner.
    std::array<std::uint32_t, 3> found{};
    int count = 0;
    for (std::uint32_t i : vt[v]) {
        const Tri& tri = t[i];
        for (std::size_t k = 0; k < 3; ++k) {
            if (!tri.f[k]) continue;
            const std::uint32_t x = tri.v[k], y = tri.v[(k + 1) % 3];
            if (x != v && y != v) continue;
            const std::uint32_t o = x == v ? y : x;
            bool known = false;
            for (int j = 0; j < count; ++j) known = known || found[std::size_t(j)] == o;
            if (known) continue;
            if (count == 3) return 2;
            found[std::size_t(count++)] = o;
        }
    }
    return count == 0 ? 0 : count == 2 ? 1 : 2;
}

P DMesh::cross_of(std::uint32_t tri) const {
    const Tri& s = t[tri];
    return cross(p[s.v[1]] - p[s.v[0]], p[s.v[2]] - p[s.v[0]]);
}

void DMesh::compute_normals() {
    n.assign(p.size(), P{});
    for (std::size_t i = 0; i < t.size(); ++i) {
        if (!t[i].alive) continue;
        const P c = cross_of(std::uint32_t(i));
        for (std::uint32_t v : t[i].v) n[v] += c;
    }
    for (std::size_t v = 0; v < p.size(); ++v) {
        const P fallback = vt[v].empty() ? P{0, 1, 0} : unit(cross_of(vt[v][0]), P{0, 1, 0});
        n[v] = unit(n[v], fallback);
    }
}

namespace {

// The point of the triangle closest to p, as barycentric weights (the regions of its corners, sides and face).
std::array<double, 3> closest_weights(const P& p, const P& a, const P& b, const P& c) {
    const P ab = b - a, ac = c - a, ap = p - a;
    const double d1 = dot(ab, ap), d2 = dot(ac, ap);
    if (d1 <= 0 && d2 <= 0) return {1, 0, 0};
    const P bp = p - b;
    const double d3 = dot(ab, bp), d4 = dot(ac, bp);
    if (d3 >= 0 && d4 <= d3) return {0, 1, 0};
    const double vc = d1 * d4 - d3 * d2;
    if (vc <= 0 && d1 >= 0 && d3 <= 0) {
        const double v = d1 - d3 > 0 ? d1 / (d1 - d3) : 0;
        return {1 - v, v, 0};
    }
    const P cp = p - c;
    const double d5 = dot(ab, cp), d6 = dot(ac, cp);
    if (d6 >= 0 && d5 <= d6) return {0, 0, 1};
    const double vb = d5 * d2 - d1 * d6;
    if (vb <= 0 && d2 >= 0 && d6 <= 0) {
        const double w = d2 - d6 > 0 ? d2 / (d2 - d6) : 0;
        return {1 - w, 0, w};
    }
    const double va = d3 * d6 - d5 * d4;
    if (va <= 0 && (d4 - d3) >= 0 && (d5 - d6) >= 0) {
        const double sum = (d4 - d3) + (d5 - d6);
        const double w = sum > 0 ? (d4 - d3) / sum : 0;
        return {0, 1 - w, w};
    }
    const double total = va + vb + vc;
    if (!(total > 0)) return {1, 0, 0};
    const double v = vb / total, w = vc / total;
    return {1 - v - w, v, w};
}

// The radius, in face sizes, the angle at an edge is measured over, and the most triangles read for one edge (a count,
// so that a fan of thousands of triangles costs the same everywhere).
constexpr double kAngleRadius = 0.25;
constexpr std::size_t kAngleTriangles = 192;
// A well-shaped triangle whose longest side is over this, in face sizes, has a normal that is taken as it is.
constexpr double kFairTriangle = 0.5;
// A triangle whose height on its longest side is under this share of that side is a sliver: its normal says little.
constexpr double kSliver = 0.15;
// Triangles turned further than this (cosine of 105 degrees) from the outward direction of the edge belong to the other
// side of a thin part.
constexpr double kCosOpposite = -0.25;

double longest_side_sq(const DMesh& m, std::uint32_t tri) {
    const Tri& s = m.t[tri];
    return std::max(
        {norm_sq(m.p[s.v[1]] - m.p[s.v[0]]), norm_sq(m.p[s.v[2]] - m.p[s.v[1]]), norm_sq(m.p[s.v[0]] - m.p[s.v[2]])});
}

bool is_sliver(const DMesh& m, std::uint32_t tri) { return norm(m.cross_of(tri)) < kSliver * longest_side_sq(m, tri); }

// The angle across an edge as the surface round it has it, not as the two triangles beside it do: on a dense mesh (a
// meshed distance field, a scan) a sliver's normal is nearly random, and the noise of many joins into long lines.
class EdgeAngle {
public:
    EdgeAngle(const DMesh& m, double radius) : m_(m), radius_(radius), seen_(m.t.size(), 0), normal_(m.p.size()) {
        for (std::uint32_t i = 0; i < m.t.size(); ++i) {
            const P c = m.cross_of(i);
            for (std::uint32_t v : m.t[i].v) normal_[v] += c;
        }
    }

    // The cosine of the angle between the two sides of the edge a-b of the triangles x and y: each side is the normal,
    // weighted by area (a sliver weighs nothing), of the triangles within the radius on its side of the plane through
    // the edge that halves the angle. `raw` when one side has nothing to say.
    double cosine(std::uint32_t a, std::uint32_t b, std::uint32_t x, std::uint32_t y, double raw) {
        const P mid = (m_.p[a] + m_.p[b]) * 0.5;
        const P along = unit(m_.p[b] - m_.p[a]);
        const P around = unit(normal_[a] + normal_[b]);
        // The halving plane comes from the directions the two triangles leave the edge in, which depend neither on their
        // sizes nor on a sliver's normal.
        const double base = norm(m_.p[b] - m_.p[a]);
        auto wing = [&](std::uint32_t tri) {
            for (std::uint32_t v : m_.t[tri].v)
                if (v != a && v != b) return m_.p[v] - mid;
            return P{};
        };
        auto away = [&](std::uint32_t tri) {
            const P to = wing(tri), side = to - along * dot(to, along);
            const bool clear = norm(side) >= kSliver * std::max(norm(to), base);
            return clear ? unit(side) : P{};
        };
        P towards = away(x) - away(y);
        if (!(norm(towards) > 0.1)) {  // two slivers, or folded back on each other
            towards = cross(around, along);
            if (dot(wing(x), towards) < 0) towards = -towards;
        }
        towards = unit(towards);
        P out = unit(cross(along, towards));
        if (dot(out, around) < 0) out = -out;
        collect(mid, x, y);
        std::array<P, 2> sum{};
        for (const Near& entry : near_) {
            const P c = m_.cross_of(entry.tri);
            std::size_t side = entry.tri == x ? 0 : 1;
            if (entry.tri != x && entry.tri != y) {
                // what faces the other way is the far side of a thin part, not one of the two sides of this edge
                if (!(dot(unit(c), out) > kCosOpposite)) continue;
                const Tri& s = m_.t[entry.tri];
                const P center = (m_.p[s.v[0]] + m_.p[s.v[1]] + m_.p[s.v[2]]) * (1.0 / 3.0);
                side = dot(center - mid, towards) >= 0 ? 0 : 1;
            }
            sum[side] += c;
        }
        if (norm_sq(sum[0]) == 0 || norm_sq(sum[1]) == 0) return raw;
        return dot(unit(sum[0]), unit(sum[1]));
    }

private:
    struct Near {
        double distSq;
        std::uint32_t tri;
        bool operator<(const Near& o) const { return distSq != o.distSq ? distSq < o.distSq : tri < o.tri; }
    };

    // x, y and the triangles reached from them through triangles within the radius of `mid`, nearest first.
    void collect(const P& mid, std::uint32_t x, std::uint32_t y) {
        gather(mid, x, y);
        std::sort(near_.begin(), near_.end());
    }

    void gather(const P& mid, std::uint32_t x, std::uint32_t y) {
        ++stamp_;
        near_.assign({{0, x}, {0, y}});
        seen_[x] = seen_[y] = stamp_;
        std::size_t looked = 0;
        for (std::size_t i = 0; i < near_.size(); ++i)
            for (std::uint32_t v : m_.t[near_[i].tri].v)
                for (std::uint32_t t : m_.vt[v]) {
                    if (seen_[t] == stamp_) continue;
                    // over a limit: stop, not go on through the rest of a fan of thousands for every edge of its rim
                    if (near_.size() >= kAngleTriangles || ++looked > 8 * kAngleTriangles) return;
                    seen_[t] = stamp_;
                    const Tri& s = m_.t[t];
                    const P &p = m_.p[s.v[0]], &q = m_.p[s.v[1]], &r = m_.p[s.v[2]];
                    const auto w = closest_weights(mid, p, q, r);
                    const double d = norm_sq(p * w[0] + q * w[1] + r * w[2] - mid);
                    if (d <= radius_ * radius_) near_.push_back({d, t});
                }
    }

    const DMesh& m_;
    double radius_;
    std::vector<std::uint32_t> seen_;
    std::uint32_t stamp_ = 0;
    std::vector<P> normal_;  // per vertex, weighted by area
    std::vector<Near> near_;
};

// Takes the hard flag off the edges that are noise rather than lines: short loose ends (less than 3 h long), small
// frayed clusters (less than 4 h across) that enclose nothing a face of the result (h x h) fits in. A line that closes
// on itself, runs from line to line or border, or is long is not touched, and a box or a button keeps its edges whatever
// loose end hangs on them. Returns how many edges were smoothed.
std::size_t drop_loose_hard_edges(DMesh& m, double h) {
    std::vector<std::vector<std::uint32_t>> hard(m.p.size());  // neighbours by edges that are only hard
    std::vector<std::uint8_t> anchored(m.p.size(), 0);         // on a border, a part border or the mirror plane
    for (const Tri& tri : m.t)
        for (std::size_t k = 0; k < 3; ++k) {
            const std::uint32_t a = tri.v[k], b = tri.v[(k + 1) % 3];
            if (tri.f[k] == kHardEdge) {
                if (std::find(hard[a].begin(), hard[a].end(), b) != hard[a].end()) continue;
                hard[a].push_back(b);
                hard[b].push_back(a);
            } else if (tri.f[k]) {
                anchored[a] = anchored[b] = 1;
            }
        }
    std::size_t dropped = 0;
    auto drop = [&](std::uint32_t a, std::uint32_t b) {
        hard[a].erase(std::find(hard[a].begin(), hard[a].end(), b));
        hard[b].erase(std::find(hard[b].begin(), hard[b].end(), a));
        m.set_edge_flags(a, b, 0);
        ++dropped;
    };
    std::vector<std::uint8_t> frayed(m.p.size(), 0);  // where a line has or had a loose end
    for (std::size_t v = 0; v < m.p.size(); ++v) frayed[v] = hard[v].size() == 1 && !anchored[v];

    // Loose ends: from the end to where the line branches or meets another one.
    std::vector<std::uint32_t> path;
    for (bool again = true; again;) {
        again = false;
        for (std::uint32_t v = 0; v < m.p.size(); ++v) {
            if (hard[v].size() != 1 || anchored[v]) continue;
            path.assign({v, hard[v][0]});
            double length = norm(m.p[path[1]] - m.p[v]);
            while (length < 3.0 * h && !anchored[path.back()] && hard[path.back()].size() == 2) {
                const std::uint32_t at = path.back(), from = path[path.size() - 2];
                const std::uint32_t next = hard[at][0] == from ? hard[at][1] : hard[at][0];
                length += norm(m.p[next] - m.p[at]);
                path.push_back(next);
            }
            const std::uint32_t end = path.back();
            if (!(length < 3.0 * h) || !(anchored[end] || hard[end].size() > 2)) continue;
            for (std::size_t i = 0; i + 1 < path.size(); ++i) drop(path[i], path[i + 1]);
            frayed[end] = 1;
            again = true;
        }
    }

    // The patches the lines that are left cut the surface into, and their areas.
    constexpr std::uint32_t kNoPatch = 0xffffffffu;
    std::vector<std::uint32_t> patch(m.t.size(), kNoPatch), todo;
    std::vector<double> area;
    for (std::uint32_t first = 0; first < m.t.size(); ++first) {
        if (patch[first] != kNoPatch) continue;
        const std::uint32_t id = std::uint32_t(area.size());
        area.push_back(0);
        patch[first] = id;
        todo.assign(1, first);
        while (!todo.empty()) {
            const std::uint32_t i = todo.back();
            todo.pop_back();
            area[id] += 0.5 * norm(m.cross_of(i));
            for (std::size_t k = 0; k < 3; ++k) {
                if (m.t[i].f[k]) continue;
                std::array<std::uint32_t, 4> beside{};
                const int count = m.edge_tris(m.t[i].v[k], m.t[i].v[(k + 1) % 3], beside);
                for (int j = 0; j < std::min(count, 4); ++j) {
                    const std::uint32_t o = beside[std::size_t(j)];
                    if (patch[o] != kNoPatch) continue;
                    patch[o] = id;
                    todo.push_back(o);
                }
            }
        }
    }

    // Small clusters that hang on nothing.
    std::vector<std::uint8_t> seen(m.p.size(), 0);
    std::vector<std::uint32_t> part;
    for (std::uint32_t v = 0; v < m.p.size(); ++v) {
        if (seen[v] || hard[v].empty()) continue;
        part.assign(1, v);
        seen[v] = 1;
        P lo = m.p[v], hi = lo;
        bool loose = false, held = false;
        for (std::size_t i = 0; i < part.size(); ++i) {
            const std::uint32_t x = part[i];
            const P q = m.p[x];
            lo = {std::min(lo.x, q.x), std::min(lo.y, q.y), std::min(lo.z, q.z)};
            hi = {std::max(hi.x, q.x), std::max(hi.y, q.y), std::max(hi.z, q.z)};
            loose = loose || frayed[x];
            held = held || anchored[x];
            for (std::uint32_t y : hard[x])
                if (!seen[y]) {
                    seen[y] = 1;
                    part.push_back(y);
                }
        }
        if (held || !loose || !(norm(hi - lo) < 4.0 * h)) continue;
        // Does it go round a patch that a face of the result fits in? The second largest patch beside it says so: the
        // largest is the surface around it.
        std::uint32_t outer = kNoPatch;
        double second = 0;
        for (std::uint32_t x : part)
            for (std::uint32_t i : m.vt[x]) {
                const std::uint32_t q = patch[i];
                if (q == outer) continue;
                if (outer == kNoPatch || area[q] > area[outer]) {
                    if (outer != kNoPatch) second = std::max(second, area[outer]);
                    outer = q;
                } else {
                    second = std::max(second, area[q]);
                }
            }
        if (second >= h * h) continue;
        for (std::uint32_t x : part)
            while (!hard[x].empty()) drop(x, hard[x].back());
    }
    return dropped;
}

}  // namespace

DMesh make_dmesh(const Soup& s, double cosKeep, int seamAxis, double at, double h) {
    DMesh m;
    m.p = s.p;
    m.seamAxis = seamAxis;
    m.corner.assign(s.p.size(), 0);
    m.vt.assign(s.p.size(), {});
    m.t.resize(s.t.size());
    for (std::size_t i = 0; i < s.t.size(); ++i) {
        m.t[i].v = s.t[i];
        m.t[i].region = s.region[i];
        for (std::uint32_t v : s.t[i]) m.vt[v].push_back(std::uint32_t(i));
    }
    auto side_of = [&](std::uint32_t tri, std::uint64_t key) -> std::size_t {
        for (std::size_t k = 0; k < 3; ++k)
            if (edge_key(m.t[tri].v[k], m.t[tri].v[(k + 1) % 3]) == key) return k;
        return 0;
    };
    const std::vector<Use> uses = edge_uses(s.t);
    std::vector<std::vector<std::uint32_t>> lines(s.p.size());  // constraint neighbours
    const double radius = kAngleRadius * h, fair = kFairTriangle * h;
    EdgeAngle angle(m, radius);
    // The normal of a triangle much smaller than a face of the result, or of a sliver smaller than one, may be noise: the
    // angle beside one is measured over the surface round the edge. A well-shaped triangle of a fair size speaks for
    // itself, and so does a sliver longer than a face: it is the wall of a low step or a groove, not noise.
    auto doubtful = [&](std::uint32_t tri) {
        const double longest = longest_side_sq(m, tri);
        return longest < fair * fair || (longest < h * h && is_sliver(m, tri));
    };
    for (std::size_t i = 0; i < uses.size();) {
        std::size_t j = i + 1;
        while (j < uses.size() && uses[j].key == uses[i].key) ++j;
        const std::uint64_t key = uses[i].key;
        const std::uint32_t a = std::uint32_t(key >> 32), b = std::uint32_t(key);
        std::uint8_t bits = 0;
        if (j - i == 1) {
            bits = kBorderEdge;
            if (seamAxis >= 0 && axis_of(s.p[a], seamAxis) == at && axis_of(s.p[b], seamAxis) == at) {
                bits |= kSeamEdge;
                // The face on the other side is the mirror image: the ridge of a roof is a hard edge too.
                const double out = axis_of(unit(m.cross_of(uses[i].tri)), seamAxis);
                if (1.0 - 2.0 * out * out < cosKeep) bits |= kHardEdge;
            }
        } else {
            const std::uint32_t x = uses[i].tri, y = uses[i + 1].tri;
            if (s.region[x] != s.region[y]) bits |= kRegionEdge;
            const double raw = dot(unit(m.cross_of(x)), unit(m.cross_of(y)));
            if (raw < cosKeep && (!(doubtful(x) || doubtful(y)) || angle.cosine(a, b, x, y, raw) < cosKeep))
                bits |= kHardEdge;
        }
        if (bits)
            for (std::size_t k = i; k < j; ++k) m.t[uses[k].tri].f[side_of(uses[k].tri, key)] = bits;
        i = j;
    }
    // The opposite error: a crease whose angle is split between the sides of a sliver lying on it, each step under
    // keepHard. When the two neighbours of the sliver differ by more than that, its longest side is asked at the same
    // small scale.
    for (std::uint32_t i = 0; i < m.t.size(); ++i) {
        Tri& tri = m.t[i];
        if ((tri.f[0] | tri.f[1] | tri.f[2]) & kHardEdge || !is_sliver(m, i)) continue;
        std::size_t k = 0;
        for (std::size_t o = 1; o < 3; ++o)
            if (norm_sq(m.p[tri.v[(o + 1) % 3]] - m.p[tri.v[o]]) > norm_sq(m.p[tri.v[(k + 1) % 3]] - m.p[tri.v[k]]))
                k = o;
        const std::uint32_t a = tri.v[k], b = tri.v[(k + 1) % 3];
        std::array<std::uint32_t, 4> beside{};
        if (tri.f[k] || m.edge_tris(a, b, beside) != 2) continue;
        const std::uint32_t o = beside[0] == i ? beside[1] : beside[0];
        // The neighbour across the other two sides of the sliver is where the second step of the angle is.
        double raw = 1.0;
        for (std::size_t other = 1; other < 3; ++other) {
            const std::uint32_t c = tri.v[(k + other) % 3], d = tri.v[(k + other + 1) % 3];
            std::array<std::uint32_t, 4> next{};
            if (m.edge_tris(c, d, next) != 2) continue;
            const std::uint32_t beyond = next[0] == i ? next[1] : next[0];
            if (!is_sliver(m, beyond)) raw = std::min(raw, dot(unit(m.cross_of(o)), unit(m.cross_of(beyond))));
        }
        if (raw < cosKeep && angle.cosine(a, b, i, o, raw) < cosKeep) m.set_edge_flags(a, b, kHardEdge);
    }
    m.smoothedEdges = drop_loose_hard_edges(m, h);
    for (std::size_t i = 0; i < uses.size(); ++i) {
        if (i > 0 && uses[i].key == uses[i - 1].key) continue;
        const std::uint32_t a = std::uint32_t(uses[i].key >> 32), b = std::uint32_t(uses[i].key);
        if (!m.t[uses[i].tri].f[side_of(uses[i].tri, uses[i].key)]) continue;
        lines[a].push_back(b);
        lines[b].push_back(a);
    }
    // Where a line ends, branches or turns sharply the vertex is pinned.
    constexpr double kCosTurn = 0.766;  // 40 degrees
    for (std::size_t v = 0; v < s.p.size(); ++v) {
        if (lines[v].empty()) continue;
        if (lines[v].size() != 2) {
            m.corner[v] = 1;
            continue;
        }
        const P d0 = unit(s.p[lines[v][0]] - s.p[v]), d1 = unit(s.p[lines[v][1]] - s.p[v]);
        if (dot(d0, d1) > -kCosTurn) m.corner[v] = 1;
    }
    m.compute_normals();
    return m;
}

bool subdivide(DMesh& m, double maxEdge, std::size_t maxTriangles) {
    struct Long {
        double lengthSq;
        std::uint32_t a, b;
        bool operator<(const Long& o) const {
            if (lengthSq != o.lengthSq) return lengthSq < o.lengthSq;
            return a != o.a ? a > o.a : b > o.b;
        }
    };
    const double limit = maxEdge * maxEdge;
    std::priority_queue<Long> queue;
    std::vector<std::uint8_t> onSeam(m.p.size(), 0);
    for (const Tri& tri : m.t)
        for (std::size_t k = 0; k < 3; ++k)
            if (tri.f[k] & kSeamEdge) onSeam[tri.v[k]] = onSeam[tri.v[(k + 1) % 3]] = 1;
    // Long edges, and edges that join two vertices of the mirror seam without being part of it: mirrored, such an edge
    // would have four faces.
    auto offer = [&](std::uint32_t a, std::uint32_t b) {
        const double l = norm_sq(m.p[a] - m.p[b]);
        if (l > limit || (onSeam[a] && onSeam[b] && !(m.edge_flags(a, b) & kSeamEdge)))
            queue.push({l, std::min(a, b), std::max(a, b)});
    };
    {
        std::vector<std::uint64_t> edges;
        edges.reserve(m.t.size() * 3);
        for (const Tri& tri : m.t)
            for (std::size_t k = 0; k < 3; ++k) edges.push_back(edge_key(tri.v[k], tri.v[(k + 1) % 3]));
        std::sort(edges.begin(), edges.end());
        edges.erase(std::unique(edges.begin(), edges.end()), edges.end());
        for (std::uint64_t key : edges) offer(std::uint32_t(key >> 32), std::uint32_t(key));
    }
    std::array<std::uint32_t, 4> around{};
    for (std::size_t splits = 0; !queue.empty(); ++splits) {
        // A vertex with a huge fan makes each split slow, so a cancel is seen in the middle of the work.
        if (splits % 1024 == 1023 && command_cancelled()) return false;
        const Long e = queue.top();
        queue.pop();
        const int count = m.edge_tris(e.a, e.b, around);
        if (count == 0) continue;
        if (m.t.size() + std::size_t(count) > maxTriangles) return false;
        const std::uint32_t mid = std::uint32_t(m.p.size());
        const P point = (m.p[e.a] + m.p[e.b]) * 0.5;
        const P normal = m.n[e.a];
        m.p.push_back(point);
        m.n.push_back(normal);
        m.corner.push_back(0);
        m.vt.emplace_back();
        onSeam.push_back((m.edge_flags(e.a, e.b) & kSeamEdge) ? 1 : 0);
        for (int c = 0; c < count; ++c) {
            const std::uint32_t id = around[std::size_t(c)];
            const Tri old = m.t[id];
            std::size_t k = 0;
            while (k < 2 && edge_key(old.v[k], old.v[(k + 1) % 3]) != edge_key(e.a, e.b)) ++k;
            const std::uint32_t x = old.v[k], y = old.v[(k + 1) % 3], z = old.v[(k + 2) % 3];
            const std::uint8_t fxy = old.f[k], fyz = old.f[(k + 1) % 3], fzx = old.f[(k + 2) % 3];
            m.t[id].v = {x, mid, z};
            m.t[id].f = {fxy, 0, fzx};
            Tri second;
            second.v = {mid, y, z};
            second.f = {fxy, fyz, 0};
            second.region = old.region;
            const std::uint32_t added = std::uint32_t(m.t.size());
            m.t.push_back(second);
            auto& ofY = m.vt[y];
            ofY.erase(std::remove(ofY.begin(), ofY.end(), id), ofY.end());
            ofY.push_back(added);
            m.vt[z].push_back(added);
            m.vt[mid].push_back(id);
            m.vt[mid].push_back(added);
            offer(mid, z);
        }
        offer(e.a, mid);
        offer(mid, e.b);
    }
    m.compute_normals();
    return true;
}

// ---- closest points -------------------------------------------------------------------------------------------------

namespace {

constexpr std::uint32_t kLeafSize = 4;

double box_distance_sq(const P& q, const P& lo, const P& hi) {
    const double dx = std::max({lo.x - q.x, q.x - hi.x, 0.0}), dy = std::max({lo.y - q.y, q.y - hi.y, 0.0}),
                 dz = std::max({lo.z - q.z, q.z - hi.z, 0.0});
    return dx * dx + dy * dy + dz * dz;
}

}  // namespace

void ClosestTree::build_triangles(std::vector<std::array<P, 3>> triangles) {
    segments_ = false;
    items_ = std::move(triangles);
    normals_.clear();
    normals_.reserve(items_.size());
    for (const auto& t : items_) normals_.push_back(unit(cross(t[1] - t[0], t[2] - t[0])));
    build();
}

void ClosestTree::build_segments(const std::vector<std::array<P, 2>>& segments) {
    segments_ = true;
    items_.clear();
    items_.reserve(segments.size());
    for (const auto& s : segments) items_.push_back({s[0], s[1], s[1]});
    normals_.clear();
    build();
}

void ClosestTree::build() {
    nodes_.clear();
    order_.resize(items_.size());
    std::iota(order_.begin(), order_.end(), 0u);
    if (!items_.empty()) build_range(0, std::uint32_t(items_.size()));
}

std::uint32_t ClosestTree::build_range(std::uint32_t first, std::uint32_t count) {
    const std::uint32_t id = std::uint32_t(nodes_.size());
    nodes_.emplace_back();
    P lo = items_[order_[first]][0], hi = lo;
    for (std::uint32_t i = first; i < first + count; ++i)
        for (const P& v : items_[order_[i]]) {
            lo = {std::min(lo.x, v.x), std::min(lo.y, v.y), std::min(lo.z, v.z)};
            hi = {std::max(hi.x, v.x), std::max(hi.y, v.y), std::max(hi.z, v.z)};
        }
    nodes_[id].lo = lo;
    nodes_[id].hi = hi;
    if (count <= kLeafSize) {
        nodes_[id].first = first;
        nodes_[id].count = count;
        return id;
    }
    const P size = hi - lo;
    const int axis = size.x >= size.y && size.x >= size.z ? 0 : (size.y >= size.z ? 1 : 2);
    auto middle = [&](std::uint32_t item) {
        const auto& t = items_[item];
        return axis_of(t[0], axis) + axis_of(t[1], axis) + axis_of(t[2], axis);
    };
    const std::uint32_t half = count / 2;
    std::nth_element(order_.begin() + first, order_.begin() + first + half, order_.begin() + first + count,
                     [&](std::uint32_t a, std::uint32_t b) {
                         const double x = middle(a), y = middle(b);
                         return x != y ? x < y : a < b;
                     });
    const std::uint32_t left = build_range(first, half);
    const std::uint32_t right = build_range(first + half, count - half);
    nodes_[id].left = left;
    nodes_[id].right = right;
    return id;
}

void ClosestTree::search(const P& q, const P* facing, Hit& best, bool any) const {
    if (nodes_.empty()) return;
    std::array<std::uint32_t, 96> stack{};  // the median split keeps the depth under 32
    std::size_t top = 0;
    stack[top++] = 0;
    while (top > 0) {
        const Node& node = nodes_[stack[--top]];
        if (box_distance_sq(q, node.lo, node.hi) > best.distSq) continue;
        if (node.count == 0) {
            const double l = box_distance_sq(q, nodes_[node.left].lo, nodes_[node.left].hi),
                         r = box_distance_sq(q, nodes_[node.right].lo, nodes_[node.right].hi);
            if (top + 2 > stack.size()) continue;
            stack[top++] = l <= r ? node.right : node.left;  // the nearer one is popped first
            stack[top++] = l <= r ? node.left : node.right;
            continue;
        }
        for (std::uint32_t i = node.first; i < node.first + node.count; ++i) {
            const std::uint32_t item = order_[i];
            const auto& t = items_[item];
            std::array<double, 3> w{};
            if (segments_) {
                const P d = t[1] - t[0];
                const double l = norm_sq(d);
                const double s = l > 0 ? std::min(std::max(dot(q - t[0], d) / l, 0.0), 1.0) : 0.0;
                w = {1 - s, s, 0};
            } else {
                if (facing && !(dot(normals_[item], *facing) > 0)) continue;
                w = closest_weights(q, t[0], t[1], t[2]);
            }
            const P point = t[0] * w[0] + t[1] * w[1] + t[2] * w[2];
            const double dist = norm_sq(q - point);
            if (dist < best.distSq || (dist == best.distSq && std::int64_t(item) < best.item)) {
                best.distSq = dist;
                best.item = std::int64_t(item);
                best.point = point;
                best.w = w;
                if (any) return;
            }
        }
    }
}

ClosestTree::Hit ClosestTree::closest(const P& q, const P* facing) const {
    Hit best;
    best.distSq = std::numeric_limits<double>::infinity();
    best.point = q;
    search(q, segments_ ? nullptr : facing, best, false);
    if (best.item < 0 && facing) search(q, nullptr, best, false);
    if (best.item < 0) best.distSq = 0;
    return best;
}

bool ClosestTree::faces_like(const P& q, const P& facing, double radius) const {
    Hit best;
    best.distSq = radius * radius;
    best.item = -1;
    search(q, &facing, best, true);  // the first one will do, and boxes of thin triangles overlap a lot
    return best.item >= 0;
}

}  // namespace fa::retopo
