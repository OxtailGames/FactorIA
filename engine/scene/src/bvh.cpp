#include "fa/scene/bvh.h"

#include <algorithm>
#include <cmath>
#include <utility>

namespace fa {

bool TriBvh::build(const Vec3* corners, std::size_t triangleCount, const std::atomic<bool>* cancel) {
    return build(std::vector<Vec3>(corners, corners + triangleCount * 3), cancel);
}

bool TriBvh::build(std::vector<Vec3>&& corners, const std::atomic<bool>* cancel) {
    corners_ = std::move(corners);
    const std::size_t triangleCount = corners_.size() / 3;
    corners_.resize(triangleCount * 3);
    nodes_.clear();
    order_.clear();
    lo_ = hi_ = Vec3{};
    centroid_.assign(triangleCount, Vec3{});
    for (std::size_t t = 0; t < triangleCount; ++t) {
        const Vec3 a = corners_[3 * t], b = corners_[3 * t + 1], c = corners_[3 * t + 2];
        centroid_[t] = (a + b + c) / 3.0f;
        if (length(cross(b - a, c - a)) > 0.0f) order_.push_back(std::uint32_t(t));
    }
    if (order_.empty()) return true;
    nodes_.reserve(order_.size() / 2 + 2);
    build_range(0, std::uint32_t(order_.size()), cancel);
    if (cancel && cancel->load(std::memory_order_relaxed)) {
        nodes_.clear();
        order_.clear();
        return false;
    }
    lo_ = nodes_[0].lo;
    hi_ = nodes_[0].hi;
    return true;
}

std::uint32_t TriBvh::build_range(std::uint32_t first, std::uint32_t count, const std::atomic<bool>* cancel) {
    const std::uint32_t self = std::uint32_t(nodes_.size());
    nodes_.emplace_back();
    if (cancel && count > 4 && cancel->load(std::memory_order_relaxed)) {  // the caller throws the tree away
        nodes_[self].leaf = true;
        nodes_[self].a = first;
        nodes_[self].b = 0;
        return self;
    }
    Vec3 lo = corners_[3 * std::size_t(order_[first])], hi = lo;
    Vec3 clo = centroid_[order_[first]], chi = clo;
    for (std::uint32_t k = first; k < first + count; ++k) {
        for (std::size_t c = 0; c < 3; ++c) {
            lo = min(lo, corners_[3 * std::size_t(order_[k]) + c]);
            hi = max(hi, corners_[3 * std::size_t(order_[k]) + c]);
        }
        clo = min(clo, centroid_[order_[k]]);
        chi = max(chi, centroid_[order_[k]]);
    }
    nodes_[self].lo = lo;
    nodes_[self].hi = hi;
    if (count <= 4) {
        nodes_[self].leaf = true;
        nodes_[self].a = first;
        nodes_[self].b = count;
        return self;
    }
    const Vec3 ext = chi - clo;
    const int axis = ext.x >= ext.y && ext.x >= ext.z ? 0 : (ext.y >= ext.z ? 1 : 2);
    std::sort(order_.begin() + first, order_.begin() + first + count, [&](std::uint32_t l, std::uint32_t r) {
        const float cl = centroid_[l][axis], cr = centroid_[r][axis];
        return cl != cr ? cl < cr : l < r;  // a total order: the same tree on every platform
    });
    const std::uint32_t half = count / 2;
    const std::uint32_t left = build_range(first, half, cancel);
    const std::uint32_t right = build_range(first + half, count - half, cancel);
    nodes_[self].a = left;
    nodes_[self].b = right;
    return self;
}

bool TriBvh::query(Vec3 o, Vec3 d, float tmax, std::int32_t skip, bool anyHit, bool frontOnly, RayHit& out,
                   RayFilter accept, const void* context) const {
    if (nodes_.empty()) return false;
    const Vec3 inv{std::fabs(d.x) > 1e-12f ? 1.0f / d.x : 1e12f, std::fabs(d.y) > 1e-12f ? 1.0f / d.y : 1e12f,
                   std::fabs(d.z) > 1e-12f ? 1.0f / d.z : 1e12f};
    float best = tmax;
    bool hit = false;
    std::uint32_t stack[128];
    int sp = 0;
    stack[sp++] = 0;
    auto box = [&](const Node& n) {
        float t0 = 0, t1 = best;
        for (int a = 0; a < 3; ++a) {
            float ta = (n.lo[a] - o[a]) * inv[a], tb = (n.hi[a] - o[a]) * inv[a];
            if (ta > tb) std::swap(ta, tb);
            t0 = std::max(t0, ta);
            t1 = std::min(t1, tb);
            if (t0 > t1) return false;
        }
        return true;
    };
    while (sp > 0) {
        const Node& n = nodes_[stack[--sp]];
        if (!box(n)) continue;
        if (n.leaf) {
            for (std::uint32_t k = n.a; k < n.a + n.b; ++k) {
                const std::uint32_t t = order_[k];
                if (std::int32_t(t) == skip) continue;
                const Vec3 p0 = corners_[3 * std::size_t(t)], e1 = corners_[3 * std::size_t(t) + 1] - p0,
                           e2 = corners_[3 * std::size_t(t) + 2] - p0;
                const Vec3 pv = cross(d, e2);
                const float det = dot(e1, pv);
                if (std::fabs(det) < 1e-14f) continue;
                if (frontOnly && det < 0) continue;  // det > 0: the ray meets the counter-clockwise side
                const float idet = 1.0f / det;
                const Vec3 tv = o - p0;
                const float u = dot(tv, pv) * idet;
                if (u < 0 || u > 1) continue;
                const Vec3 qv = cross(tv, e1);
                const float v = dot(d, qv) * idet;
                if (v < 0 || u + v > 1) continue;
                const float tt = dot(e2, qv) * idet;
                if (tt > 1e-7f && tt < best) {
                    if (accept && !accept(context, std::int32_t(t), u, v, det > 0)) continue;
                    best = tt;
                    hit = true;
                    out.t = tt;
                    out.tri = std::int32_t(t);
                    out.u = u;
                    out.v = v;
                    if (anyHit) return true;
                }
            }
        } else {
            stack[sp++] = n.b;
            stack[sp++] = n.a;
        }
    }
    return hit;
}

bool TriBvh::closest(Vec3 o, Vec3 d, float tmax, std::int32_t skip, RayHit& hit) const {
    hit = RayHit{};
    return query(o, d, tmax, skip, false, false, hit);
}

bool TriBvh::closest_front(Vec3 o, Vec3 d, float tmax, RayHit& hit) const {
    hit = RayHit{};
    return query(o, d, tmax, -1, false, true, hit);
}

bool TriBvh::closest_where(Vec3 o, Vec3 d, float tmax, RayFilter accept, const void* context, RayHit& hit) const {
    hit = RayHit{};
    return query(o, d, tmax, -1, false, false, hit, accept, context);
}

namespace {

// Triangle against box by separating axes (Akenine-Moller): the three box axes, the triangle's normal and the nine edge crosses.
bool triangle_meets_box(const Vec3* tri, const double centre[3], const double half[3]) {
    double v[3][3];
    for (int k = 0; k < 3; ++k) {
        v[k][0] = double(tri[k].x) - centre[0];
        v[k][1] = double(tri[k].y) - centre[1];
        v[k][2] = double(tri[k].z) - centre[2];
    }
    for (int a = 0; a < 3; ++a) {
        if (std::min({v[0][a], v[1][a], v[2][a]}) > half[a] || std::max({v[0][a], v[1][a], v[2][a]}) < -half[a])
            return false;
    }
    double e[3][3];
    for (int k = 0; k < 3; ++k)
        for (int a = 0; a < 3; ++a) e[k][a] = v[(k + 1) % 3][a] - v[k][a];
    auto separates = [&](double x, double y, double z) {
        const double p0 = x * v[0][0] + y * v[0][1] + z * v[0][2];
        const double p1 = x * v[1][0] + y * v[1][1] + z * v[1][2];
        const double p2 = x * v[2][0] + y * v[2][1] + z * v[2][2];
        const double r = half[0] * std::fabs(x) + half[1] * std::fabs(y) + half[2] * std::fabs(z);
        return std::min({p0, p1, p2}) > r || std::max({p0, p1, p2}) < -r;
    };
    for (int k = 0; k < 3; ++k) {
        if (separates(0.0, -e[k][2], e[k][1])) return false;
        if (separates(e[k][2], 0.0, -e[k][0])) return false;
        if (separates(-e[k][1], e[k][0], 0.0)) return false;
    }
    return !separates(e[0][1] * e[1][2] - e[0][2] * e[1][1], e[0][2] * e[1][0] - e[0][0] * e[1][2],
                      e[0][0] * e[1][1] - e[0][1] * e[1][0]);
}

}  // namespace

bool TriBvh::overlaps_box(Vec3 lo, Vec3 hi) const {
    if (nodes_.empty()) return false;
    const double centre[3] = {0.5 * (double(lo.x) + double(hi.x)), 0.5 * (double(lo.y) + double(hi.y)),
                              0.5 * (double(lo.z) + double(hi.z))};
    const double half[3] = {0.5 * (double(hi.x) - double(lo.x)), 0.5 * (double(hi.y) - double(lo.y)),
                            0.5 * (double(hi.z) - double(lo.z))};
    std::uint32_t stack[128];
    int sp = 0;
    stack[sp++] = 0;
    while (sp > 0) {
        const Node& n = nodes_[stack[--sp]];
        if (n.lo.x > hi.x || n.hi.x < lo.x || n.lo.y > hi.y || n.hi.y < lo.y || n.lo.z > hi.z || n.hi.z < lo.z)
            continue;
        if (n.leaf) {
            for (std::uint32_t k = n.a; k < n.a + n.b; ++k)
                if (triangle_meets_box(&corners_[3 * std::size_t(order_[k])], centre, half)) return true;
            continue;
        }
        stack[sp++] = n.a;
        stack[sp++] = n.b;
    }
    return false;
}

bool TriBvh::occluded(Vec3 o, Vec3 d, float tmax, std::int32_t skip) const {
    RayHit h;
    return query(o, d, tmax, skip, true, false, h);
}

float TriBvh::nearest(Vec3 o, Vec3 d, float tmax, std::int32_t skip) const {
    RayHit h;
    return query(o, d, tmax, skip, false, false, h) ? h.t : -1.0f;
}

}  // namespace fa
