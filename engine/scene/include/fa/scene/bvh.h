// A bounding volume hierarchy over triangles for ray queries, the same on every platform: the tree depends only on the
// triangles (a median split on the longest axis of the centroids, ties broken by triangle index) and the queries use + - * /
// and compares only, so a ray gives the same hit with any thread count. Used by the model texture maps (ambient occlusion,
// thickness), the lightmap baker (lightmap_bake.h) and the detail bake of tools/common. Both faces of a triangle are hit (except
// by closest_front); a triangle with no area is left out.
#pragma once

#include <atomic>
#include <cstddef>
#include <cstdint>
#include <vector>

#include "fa/core/math.h"

namespace fa {

struct RayHit {
    float t = -1;           // distance along the (unit) direction
    std::int32_t tri = -1;  // index of the triangle in the order given to build(), -1 for no hit
    float u = 0, v = 0;     // barycentric weights of corners 1 and 2 at the hit (corner 0 weighs 1 - u - v)
};

class TriBvh {
public:
    // `corners` holds three points per triangle (triangle t is corners[3t], corners[3t + 1], corners[3t + 2]); they are copied.
    // `cancel` (optional) is polled while the tree is built (one atomic load per node): when it is set the build stops, the tree is left
    // unusable (empty()) and the function returns false; true means the tree is complete. A big scene takes seconds to build.
    bool build(const Vec3* corners, std::size_t triangleCount, const std::atomic<bool>* cancel = nullptr);
    // The same, taking the corners over (moved, not copied: a caller that has just made them avoids holding them twice).
    bool build(std::vector<Vec3>&& corners, const std::atomic<bool>* cancel = nullptr);
    std::size_t triangle_count() const { return corners_.size() / 3; }
    bool empty() const { return nodes_.empty(); }
    Vec3 bounds_min() const { return lo_; }
    Vec3 bounds_max() const { return hi_; }

    // The nearest hit of the ray `origin + t * dir` (dir unit) with 1e-7 < t < tmax, ignoring triangle `skip`. False for none.
    bool closest(Vec3 origin, Vec3 dir, float tmax, std::int32_t skip, RayHit& hit) const;
    // The nearest hit whose front face the ray meets (counter-clockwise corners seen from `origin`): back faces are passed
    // through. False for none.
    bool closest_front(Vec3 origin, Vec3 dir, float tmax, RayHit& hit) const;
    // The nearest hit that `accept` takes: it is asked about every triangle the ray meets before the best one so far, with the
    // barycentric weights of the point and whether the ray meets its front face, and returns false to let the ray through
    // (a transparent texel, a back face of a one-sided surface). It must be a plain function of its arguments.
    using RayFilter = bool (*)(const void* context, std::int32_t tri, float u, float v, bool front);
    bool closest_where(Vec3 origin, Vec3 dir, float tmax, RayFilter accept, const void* context, RayHit& hit) const;
    // True when anything is hit before tmax (stops at the first one found: cheaper than closest()).
    bool occluded(Vec3 origin, Vec3 dir, float tmax, std::int32_t skip) const;
    // Distance of the nearest hit, or a negative number for none.
    float nearest(Vec3 origin, Vec3 dir, float tmax, std::int32_t skip) const;
    // True when a triangle of the tree meets the closed axis-aligned box [lo, hi] (triangles with no area are left out of the
    // tree). Separating axes in doubles, so the answer is the same on every platform.
    bool overlaps_box(Vec3 lo, Vec3 hi) const;

private:
    struct Node {
        Vec3 lo, hi;
        std::uint32_t a = 0, b = 0;  // inner: children; leaf: first (in order_) and count
        bool leaf = false;
    };
    std::uint32_t build_range(std::uint32_t first, std::uint32_t count, const std::atomic<bool>* cancel);
    bool query(Vec3 origin, Vec3 dir, float tmax, std::int32_t skip, bool anyHit, bool frontOnly, RayHit& hit,
               RayFilter accept = nullptr, const void* context = nullptr) const;
    std::vector<Vec3> corners_;
    std::vector<Node> nodes_;
    std::vector<std::uint32_t> order_;
    std::vector<Vec3> centroid_;
    Vec3 lo_{}, hi_{};
};

}  // namespace fa
