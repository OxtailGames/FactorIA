#include "tile_shapes2d.h"

#include <algorithm>
#include <cmath>

#include "fa/scene/tile_rules.h"

namespace fa::detail {

namespace {

struct P {
    double x = 0, y = 0;
};

double cross3(const P& a, const P& b, const P& c) { return (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x); }
double dist(const P& a, const P& b) { return std::sqrt((b.x - a.x) * (b.x - a.x) + (b.y - a.y) * (b.y - a.y)); }

constexpr double kEps = 1e-9;

bool on_segment(const P& a, const P& b, const P& p) {  // p is collinear with a-b: is it between them?
    return std::min(a.x, b.x) - kEps <= p.x && p.x <= std::max(a.x, b.x) + kEps && std::min(a.y, b.y) - kEps <= p.y &&
           p.y <= std::max(a.y, b.y) + kEps;
}

// Do the segments a-b and c-d share a point (crossing, touching or overlapping)?
bool segments_touch(const P& a, const P& b, const P& c, const P& d) {
    const double o1 = cross3(a, b, c), o2 = cross3(a, b, d), o3 = cross3(c, d, a), o4 = cross3(c, d, b);
    if (((o1 > kEps && o2 < -kEps) || (o1 < -kEps && o2 > kEps)) &&
        ((o3 > kEps && o4 < -kEps) || (o3 < -kEps && o4 > kEps)))
        return true;
    if (std::fabs(o1) <= kEps && on_segment(a, b, c)) return true;
    if (std::fabs(o2) <= kEps && on_segment(a, b, d)) return true;
    if (std::fabs(o3) <= kEps && on_segment(c, d, a)) return true;
    if (std::fabs(o4) <= kEps && on_segment(c, d, b)) return true;
    return false;
}

// Is every corner of the counter-clockwise polygon `idx` (indices into `p`) a left turn (or straight)?
bool is_convex(const std::vector<P>& p, const std::vector<int>& idx) {
    const std::size_t n = idx.size();
    for (std::size_t i = 0; i < n; ++i) {
        const P &a = p[std::size_t(idx[i])], &b = p[std::size_t(idx[(i + 1) % n])],
                &c = p[std::size_t(idx[(i + 2) % n])];
        if (cross3(a, b, c) < -1e-9 * std::max(1.0, dist(a, b) * dist(b, c))) return false;
    }
    return true;
}

bool fail(std::string& why, const char* text) {
    why = text;
    return false;
}

}  // namespace

bool convex_pieces(std::span<const Vec2> polygon, std::vector<std::vector<Vec2>>& out, std::string& why) {
    std::vector<P> p;
    p.reserve(polygon.size());
    for (const Vec2& v : polygon) {
        if (!std::isfinite(v.x) || !std::isfinite(v.y)) return fail(why, "has a point that is not a finite number");
        const P q{double(v.x), double(v.y)};
        if (p.empty() || dist(p.back(), q) > 1e-6) p.push_back(q);
    }
    while (p.size() > 1 && dist(p.front(), p.back()) <= 1e-6) p.pop_back();
    if (p.size() < 3) return fail(why, "has fewer than 3 different points, so it has no area");
    {
        bool line = true;  // every point on the line through the first two: a polygon that is a segment
        for (std::size_t i = 2; i < p.size() && line; ++i)
            line = std::fabs(cross3(p[0], p[1], p[i])) <= 1e-7 * dist(p[0], p[1]) * std::max(1.0, dist(p[0], p[i]));
        if (line) return fail(why, "has no area (all its points are in a line)");
    }
    // Points that lie on the line of their neighbours are no corner: drop them (a point where the outline turns back on
    // itself is not one of them: that polygon overlaps itself).
    for (bool again = true; again && p.size() >= 3;) {
        again = false;
        for (std::size_t i = 0; i < p.size(); ++i) {
            const P &a = p[(i + p.size() - 1) % p.size()], &b = p[i], &c = p[(i + 1) % p.size()];
            const double l1 = dist(a, b), l2 = dist(b, c);
            if (std::fabs(cross3(a, b, c)) <= 1e-7 * l1 * l2) {
                if ((b.x - a.x) * (c.x - b.x) + (b.y - a.y) * (c.y - b.y) < 0.0)
                    return fail(why, "doubles back on itself (two edges lie on top of each other)");
                p.erase(p.begin() + std::ptrdiff_t(i));
                again = true;
                break;
            }
        }
    }
    if (p.size() < 3) return fail(why, "has fewer than 3 corners that are not in a line, so it has no area");
    const std::size_t n = p.size();
    for (std::size_t i = 0; i < n; ++i)
        for (std::size_t j = i + 2; j < n; ++j) {
            if (i == 0 && j == n - 1) continue;  // the last edge touches the first one at their shared point
            if (segments_touch(p[i], p[(i + 1) % n], p[j], p[(j + 1) % n]))
                return fail(why, "crosses or touches itself (a self-intersecting outline has no inside)");
        }
    double area2 = 0.0;
    for (std::size_t i = 0; i < n; ++i) {
        const P &a = p[i], &b = p[(i + 1) % n];
        area2 += a.x * b.y - b.x * a.y;
    }
    if (std::fabs(area2) < 1e-6) return fail(why, "has no area (its points are almost in a line)");
    if (area2 < 0.0) std::reverse(p.begin(), p.end());  // counter-clockwise from here on

    std::vector<int> all(n);
    for (std::size_t i = 0; i < n; ++i) all[i] = int(i);
    std::vector<std::vector<int>> polys;
    if (n <= std::size_t(kMaxPiecePoints) && is_convex(p, all)) {
        polys.push_back(all);
    } else {
        // Ear clipping: a convex corner whose triangle holds no other point is cut off.
        std::vector<int> rest = all;
        while (rest.size() > 3) {
            bool cut = false;
            const std::size_t m = rest.size();
            for (std::size_t i = 0; i < m && !cut; ++i) {
                const int ia = rest[(i + m - 1) % m], ib = rest[i], ic = rest[(i + 1) % m];
                const P &a = p[std::size_t(ia)], &b = p[std::size_t(ib)], &c = p[std::size_t(ic)];
                if (cross3(a, b, c) <= 1e-9 * std::max(1.0, dist(a, b) * dist(b, c))) continue;  // reflex or flat
                bool empty = true;
                for (int k : rest) {
                    if (k == ia || k == ib || k == ic) continue;
                    const P& q = p[std::size_t(k)];
                    if (cross3(a, b, q) >= -kEps && cross3(b, c, q) >= -kEps && cross3(c, a, q) >= -kEps) {
                        empty = false;
                        break;
                    }
                }
                if (!empty) continue;
                polys.push_back({ia, ib, ic});
                rest.erase(rest.begin() + std::ptrdiff_t(i));
                cut = true;
            }
            if (!cut) return fail(why, "could not be cut into convex pieces (is its outline a simple polygon?)");
        }
        polys.push_back(rest);
        // Hertel-Mehlhorn: join two pieces along a shared edge while the result stays convex and fits in a Box2D polygon.
        for (bool merged = true; merged;) {
            merged = false;
            for (std::size_t a = 0; a < polys.size() && !merged; ++a)
                for (std::size_t b = a + 1; b < polys.size() && !merged; ++b) {
                    const std::vector<int>&A = polys[a], &B = polys[b];
                    const std::size_t na = A.size(), nb = B.size();
                    if (na + nb - 2 > std::size_t(kMaxPiecePoints)) continue;
                    for (std::size_t i = 0; i < na && !merged; ++i)
                        for (std::size_t j = 0; j < nb && !merged; ++j) {
                            // A has the edge u -> v, B the edge v -> u.
                            if (A[i] != B[(j + 1) % nb] || A[(i + 1) % na] != B[j]) continue;
                            std::vector<int> joined;
                            for (std::size_t k = 0; k < na; ++k) joined.push_back(A[(i + 1 + k) % na]);
                            for (std::size_t k = 0; k + 2 < nb; ++k) joined.push_back(B[(j + 2 + k) % nb]);
                            if (!is_convex(p, joined)) continue;
                            polys[a] = std::move(joined);
                            polys.erase(polys.begin() + std::ptrdiff_t(b));
                            merged = true;
                        }
                }
        }
    }
    for (const std::vector<int>& poly : polys) {
        std::vector<Vec2> piece;
        piece.reserve(poly.size());
        for (int k : poly) piece.push_back({float(p[std::size_t(k)].x), float(p[std::size_t(k)].y)});
        out.push_back(std::move(piece));
    }
    return true;
}

std::vector<ShapedTile> make_shaped_tiles(const Json& tileShapes, Vec2 tileSize, std::vector<std::string>& notes) {
    std::vector<ShapedTile> out;
    Result<std::vector<TileShape>> parsed = parse_tile_shapes(tileShapes, tileSize);
    if (!parsed.ok()) {
        notes.push_back("tileShapes is not valid, so no tile has a collision shape: " + parsed.error().message);
        return out;
    }
    std::size_t pieces = 0;
    bool capNoted = false;
    for (const TileShape& entry : parsed.value()) {
        ShapedTile st;
        st.tile = entry.tile;
        for (std::size_t s = 0; s < entry.shapes.size(); ++s) {
            const TileShapePart& part = entry.shapes[s];
            std::vector<std::vector<Vec2>> cut;
            if (part.polygon) {
                std::string why;
                if (!convex_pieces(part.points, cut, why)) {
                    notes.push_back("tile " + std::to_string(entry.tile) + ", shape " + std::to_string(s) +
                                    ": the polygon " + why + "; it is left out and does not collide");
                    continue;
                }
            } else {
                cut.push_back({{part.x, part.y},
                               {part.x + part.w, part.y},
                               {part.x + part.w, part.y + part.h},
                               {part.x, part.y + part.h}});
            }
            if (pieces + cut.size() > kMaxShapedPieces) {
                if (!capNoted)
                    notes.push_back("tileShapes holds more than " + std::to_string(kMaxShapedPieces) +
                                    " convex pieces; the rest are left out (use fewer or simpler shapes)");
                capNoted = true;
                continue;
            }
            pieces += cut.size();
            for (std::vector<Vec2>& c : cut) st.pieces.push_back(std::move(c));
        }
        out.push_back(std::move(st));
    }
    std::sort(out.begin(), out.end(), [](const ShapedTile& a, const ShapedTile& b) { return a.tile < b.tile; });
    return out;
}

const ShapedTile* find_shaped_tile(const std::vector<ShapedTile>& list, int tile) {
    auto it = std::lower_bound(list.begin(), list.end(), tile, [](const ShapedTile& s, int t) { return s.tile < t; });
    return it != list.end() && it->tile == tile ? &*it : nullptr;
}

}  // namespace fa::detail
