// Visibility of edges from outside the model: rays from just above each side of an edge, towards a fixed set of directions,
// against a TriBvh of the whole model (model_uv_visibility.h). The geometry is first moved to the middle of its bounding box
// and scaled to a diagonal of 1, so every distance below is a share of the model's size.
#include "model_uv_visibility.h"

#include <algorithm>
#include <cmath>

#include "fa/core/det_math.h"
#include "fa/scene/bvh.h"

namespace fa::uv {

namespace {

constexpr float kLift = 1e-4f;       // how far above its triangle a point is, so the triangle itself does not hide it
constexpr double kInset = 2e-3;      // how far inside its triangle a point is from the edge
constexpr double kSampleStep = 0.1;  // one point per this much edge length...
constexpr int kMaxSamples = 4;       // ... and no more than these
constexpr float kRayLength = 4.0f;   // beyond the model's diagonal (1) from any point of it
constexpr float kGrazing = 1e-3f;    // directions this flat against the surface weigh nothing worth a ray

// A Fibonacci set: `n` directions spread evenly over the sphere.
std::vector<Vec3> sphere_directions(int n) {
    constexpr double kGoldenAngle = 2.39996322972865332;
    std::vector<Vec3> out;
    out.reserve(std::size_t(n));
    for (int i = 0; i < n; ++i) {
        const double y = 1.0 - (2.0 * i + 1.0) / n;
        const double r = std::sqrt(1.0 - y * y);
        const double phi = kGoldenAngle * i;
        out.push_back({float(r * det::f64::cos(phi)), float(y), float(r * det::f64::sin(phi))});
    }
    return out;
}

// One side of an edge: corner `corner` to the next one of triangle `tri`.
struct Side {
    std::uint32_t edge, tri;
    int corner;
};

}  // namespace

EdgeSight edge_visibility(const Work& w, const std::vector<SightEdge>& edges, std::size_t rayBudget) {
    EdgeSight out;
    out.visibility.assign(edges.size(), 0.0f);
    if (edges.empty() || w.wpos.empty()) return out;

    Vec3 lo = w.wpos[0], hi = w.wpos[0];
    for (const Vec3& p : w.wpos) {
        lo = min(lo, p);
        hi = max(hi, p);
    }
    const double cx = 0.5 * (double(lo.x) + double(hi.x)), cy = 0.5 * (double(lo.y) + double(hi.y)),
                 cz = 0.5 * (double(lo.z) + double(hi.z));
    const double dx = double(hi.x) - double(lo.x), dy = double(hi.y) - double(lo.y), dz = double(hi.z) - double(lo.z);
    const double diagonal = std::sqrt(dx * dx + dy * dy + dz * dz);
    if (!(diagonal > 0)) return out;
    std::vector<Vec3> unit(w.wpos.size());
    for (std::size_t i = 0; i < unit.size(); ++i)
        unit[i] = {float((double(w.wpos[i].x) - cx) / diagonal), float((double(w.wpos[i].y) - cy) / diagonal),
                   float((double(w.wpos[i].z) - cz) / diagonal)};

    const std::size_t tris = w.triangle_count();
    std::vector<Vec3> corners;
    corners.reserve(tris * 3);
    for (std::size_t t = 0; t < tris; ++t)
        for (int k = 0; k < 3; ++k) corners.push_back(unit[w.corner_weld(t, k)]);

    std::vector<Side> sides;
    for (std::size_t t = 0; t < tris; ++t) {
        const Vec3 a = corners[t * 3], b = corners[t * 3 + 1], c = corners[t * 3 + 2];
        if (!(length(cross(b - a, c - a)) > 1e-12f)) continue;  // no area: it faces nowhere
        for (int k = 0; k < 3; ++k) {
            std::uint32_t from = w.corner_weld(t, k), to = w.corner_weld(t, (k + 1) % 3);
            if (from > to) std::swap(from, to);
            const auto it = std::lower_bound(
                edges.begin(), edges.end(), SightEdge{from, to},
                [](const SightEdge& x, const SightEdge& y) { return x.a != y.a ? x.a < y.a : x.b < y.b; });
            if (it != edges.end() && it->a == from && it->b == to)
                sides.push_back({std::uint32_t(it - edges.begin()), std::uint32_t(t), k});
        }
    }
    std::stable_sort(sides.begin(), sides.end(), [](const Side& x, const Side& y) { return x.edge < y.edge; });

    auto samples_of = [&](const Side& s) {
        const Vec3 a = corners[s.tri * 3 + std::size_t(s.corner)],
                   b = corners[s.tri * 3 + std::size_t((s.corner + 1) % 3)];
        return std::clamp(int(std::ceil(double(length(b - a)) / kSampleStep)), 1, kMaxSamples);
    };
    std::size_t points = 0;
    for (const Side& s : sides) points += std::size_t(samples_of(s));
    // Each point casts about half the directions (those its side faces).
    int directions = kSightMaxDirections;
    while (directions > kSightMinDirections && points * std::size_t(directions / 2) > rayBudget) directions /= 2;
    const bool onePoint = points * std::size_t(directions / 2) > rayBudget;
    out.directions = directions;
    const std::vector<Vec3> dirs = sphere_directions(directions);

    TriBvh bvh;
    bvh.build(std::vector<Vec3>(corners));

    std::vector<double> sum(edges.size(), 0.0);
    std::vector<std::uint32_t> count(edges.size(), 0);
    for (const Side& s : sides) {
        const Vec3 a = corners[s.tri * 3 + std::size_t(s.corner)],
                   b = corners[s.tri * 3 + std::size_t((s.corner + 1) % 3)],
                   c = corners[s.tri * 3 + std::size_t((s.corner + 2) % 3)];
        const Vec3 face = cross(b - a, c - a);
        const float twiceArea = length(face), edgeLength = length(b - a);  // both above 0: the triangle has area
        // Not fa::normalize: a small triangle of a dense mesh is shorter than its epsilon here.
        const Vec3 n = face / twiceArea;
        const double height = double(twiceArea) / double(edgeLength);
        const float inward = float(std::min(0.5, kInset / height));
        const int samples = onePoint ? 1 : samples_of(s);
        double seen = 0, total = 0;
        for (int i = 0; i < samples; ++i) {
            const Vec3 onEdge = a + (b - a) * ((float(i) + 0.5f) / float(samples));
            const Vec3 p = onEdge + (c - onEdge) * inward + n * kLift;
            for (const Vec3& d : dirs) {
                const float facing = dot(n, d);
                if (facing <= kGrazing) continue;
                total += double(facing);
                if (!bvh.occluded(p, d, kRayLength, std::int32_t(s.tri))) seen += double(facing);
            }
        }
        if (total > 0) {
            sum[s.edge] += seen / total;
            ++count[s.edge];
        }
    }
    for (std::size_t e = 0; e < edges.size(); ++e)
        if (count[e] > 0) out.visibility[e] = float(sum[e] / double(count[e]));
    return out;
}

}  // namespace fa::uv
