// Very smooth curved surfaces, for the `unwrap` method. xatlas takes neighbouring triangles whose directions differ by less than about
// 0.8 degrees as one flat region and projects the region along its first triangle, however far it turns in total. A sphere of 450
// segments is then one "flat" piece: folded over itself, and with no border at all, which crashes its packer. Those regions are taken
// out here before xatlas sees them, and cut into patches that turn little, each projected along its own mean direction.
#include <algorithm>
#include <cfloat>
#include <cmath>
#include <functional>
#include <queue>

#include "model_uv_internal.h"

namespace fa::uv {

namespace {

// xatlas joins two faces when 1 - cos(angle) <= 1e-4; a little more here, so no region it makes is missed over a rounding.
constexpr float kSmoothDot = 1.0f - 1.05e-4f;
// How far a region may turn from its first triangle and still be left to xatlas, and a patch from its seed: 50 degrees.
constexpr float kTurnDot = 0.6427876f;
// An edge shared by more triangles than this (a broken mesh) joins only the ones next to each other in the list.
constexpr std::size_t kFan = 8;

struct Link {
    std::uint32_t from, to;  // positions in the list of triangles
};

struct Smooth {
    std::vector<Vec3> normal;          // per triangle of the list; zero: no area, never joined
    std::vector<std::uint32_t> first;  // per triangle: its first link (one more at the end)
    std::vector<Link> links;           // both ways, by `from`, then `to`
};

Smooth smooth_links(const Work& w, const std::vector<std::uint32_t>& tris) {
    const std::uint32_t n = std::uint32_t(tris.size());
    Smooth s;
    s.normal.assign(n, Vec3{});
    struct Side {
        std::uint32_t a, b, i;
    };
    std::vector<Side> sides;
    sides.reserve(tris.size() * 3);
    for (std::uint32_t i = 0; i < n; ++i) {
        const Vec3 p = w.corner_pos(tris[i], 0);
        const Vec3 c = cross(w.corner_pos(tris[i], 1) - p, w.corner_pos(tris[i], 2) - p);
        const float l = length(c);
        if (!(l * 0.5f > FLT_EPSILON) || !std::isfinite(l)) continue;  // xatlas leaves these out
        s.normal[i] = c * (1.0f / l);
        for (int k = 0; k < 3; ++k) {
            const std::uint32_t a = w.corner_weld(tris[i], k), b = w.corner_weld(tris[i], (k + 1) % 3);
            sides.push_back({std::min(a, b), std::max(a, b), i});
        }
    }
    std::sort(sides.begin(), sides.end(), [](const Side& x, const Side& y) {
        if (x.a != y.a) return x.a < y.a;
        return x.b != y.b ? x.b < y.b : x.i < y.i;
    });
    for (std::size_t i = 0; i < sides.size();) {
        std::size_t end = i + 1;
        while (end < sides.size() && sides[end].a == sides[i].a && sides[end].b == sides[i].b) ++end;
        const std::size_t reach = end - i > kFan ? 1 : kFan;
        for (std::size_t x = i; x < end; ++x)
            for (std::size_t y = x + 1; y < end && y - x <= reach; ++y) {
                if (sides[x].i == sides[y].i || dot(s.normal[sides[x].i], s.normal[sides[y].i]) < kSmoothDot) continue;
                s.links.push_back({sides[x].i, sides[y].i});
                s.links.push_back({sides[y].i, sides[x].i});
            }
        i = end;
    }
    std::sort(s.links.begin(), s.links.end(),
              [](const Link& x, const Link& y) { return x.from != y.from ? x.from < y.from : x.to < y.to; });
    s.first.assign(std::size_t(n) + 1, 0);
    for (const Link& link : s.links) ++s.first[std::size_t(link.from) + 1];
    for (std::uint32_t i = 0; i < n; ++i) s.first[i + 1] += s.first[i];
    return s;
}

struct Reached {
    float turn;  // 1 - cos of the angle to the seed
    std::uint32_t i, patch;
    bool operator>(const Reached& o) const {
        if (turn != o.turn) return turn > o.turn;
        return i != o.i ? i > o.i : patch > o.patch;
    }
};

}  // namespace

std::vector<std::uint32_t> flatten_smooth(Work& w, const std::vector<std::uint32_t>& tris,
                                          std::vector<std::uint32_t>& placed) {
    const Smooth s = smooth_links(w, tris);
    const std::uint32_t n = std::uint32_t(tris.size());
    // the triangles of the regions that turn too much
    std::vector<char> curved(n, 0), seen(n, 0);
    std::vector<std::uint32_t> region, all;
    for (std::uint32_t f = 0; f < n; ++f) {
        if (seen[f] || s.first[f] == s.first[f + 1]) continue;
        region.assign(1, f);
        seen[f] = 1;
        bool turns = false;
        for (std::size_t at = 0; at < region.size(); ++at) {
            const std::uint32_t i = region[at];
            turns = turns || dot(s.normal[f], s.normal[i]) < kTurnDot;
            for (std::uint32_t l = s.first[i]; l < s.first[i + 1]; ++l)
                if (const std::uint32_t j = s.links[l].to; !seen[j]) {
                    seen[j] = 1;
                    region.push_back(j);
                }
        }
        if (!turns) continue;
        for (std::uint32_t i : region) curved[i] = 1;
        all.insert(all.end(), region.begin(), region.end());
    }
    if (all.empty()) return tris;
    std::sort(all.begin(), all.end());

    // Seeds: a triangle no earlier seed reaches without turning too much. Then every seed grows at once, the least turned
    // triangle first, so the borders fall half way between seeds. A triangle shut in by other patches seeds its own.
    std::vector<std::uint32_t> patch(n, UINT32_MAX);
    std::uint32_t patches = 0;
    std::vector<Vec3> seedOf;  // per patch: the direction of its seed
    while (true) {
        std::fill(seen.begin(), seen.end(), char(0));
        std::priority_queue<Reached, std::vector<Reached>, std::greater<Reached>> queue;
        for (std::uint32_t f : all) {
            if (seen[f] || patch[f] != UINT32_MAX) continue;
            const Vec3 axis = s.normal[f];
            seedOf.push_back(axis);
            queue.push({0.0f, f, patches++});
            region.assign(1, f);
            seen[f] = 1;
            for (std::size_t at = 0; at < region.size(); ++at)
                for (std::uint32_t l = s.first[region[at]]; l < s.first[region[at] + 1]; ++l) {
                    const std::uint32_t j = s.links[l].to;
                    if (seen[j] || patch[j] != UINT32_MAX || dot(axis, s.normal[j]) < kTurnDot) continue;
                    seen[j] = 1;
                    region.push_back(j);
                }
        }
        if (queue.empty()) break;
        while (!queue.empty()) {
            const Reached r = queue.top();
            queue.pop();
            if (patch[r.i] != UINT32_MAX) continue;
            patch[r.i] = r.patch;
            const Vec3 axis = seedOf[r.patch];
            for (std::uint32_t l = s.first[r.i]; l < s.first[r.i + 1]; ++l) {
                const std::uint32_t j = s.links[l].to;
                if (patch[j] != UINT32_MAX) continue;
                const float c = dot(axis, s.normal[j]);
                if (c >= kTurnDot) queue.push({1.0f - c, j, r.patch});
            }
        }
    }

    // Each patch along its mean direction, with the world's up as the v of the texture where it has one. When a big flat side pulls
    // the mean too far from some triangle of the patch, along its seed, which every one of them faces.
    std::vector<Vec3> axisOf(patches, Vec3{});
    for (std::uint32_t i : all) axisOf[patch[i]] = axisOf[patch[i]] + s.normal[i] * w.area(tris[i]);
    for (std::uint32_t p = 0; p < patches; ++p) {
        const float l = length(axisOf[p]);  // zero: a patch whose seed another one took, with no triangle
        axisOf[p] = l > 0 ? axisOf[p] * (1.0f / l) : seedOf[p];
    }
    std::vector<char> pulled(patches, 0);
    for (std::uint32_t i : all)
        if (dot(axisOf[patch[i]], s.normal[i]) < kTurnDot) pulled[patch[i]] = 1;
    std::vector<Vec3> right(patches), up(patches);
    for (std::uint32_t p = 0; p < patches; ++p) {
        const Vec3 axis = pulled[p] ? seedOf[p] : axisOf[p];
        const Vec3 guide = std::fabs(axis.y) < 0.9f ? Vec3{0, 1, 0} : Vec3{0, 0, 1};
        const Vec3 side = cross(guide, axis);
        right[p] = side * (1.0f / length(side));
        up[p] = cross(axis, right[p]);
    }
    for (std::uint32_t i : all) {
        const std::uint32_t t = tris[i], p = patch[i];
        w.chart[t] = w.chartCount + std::int32_t(p);
        for (int k = 0; k < 3; ++k) {
            const Vec3 at = w.corner_pos(t, k);
            w.uv[t * 3 + std::size_t(k)] = {dot(right[p], at), -dot(up[p], at)};
        }
        placed.push_back(t);
    }
    w.chartCount += std::int32_t(patches);
    std::vector<std::uint32_t> rest;
    rest.reserve(tris.size() - all.size());
    for (std::uint32_t i = 0; i < n; ++i)
        if (!curved[i]) rest.push_back(tris[i]);
    return rest;
}

}  // namespace fa::uv
