// How much of each edge of a mesh can be seen from outside it (model_uv_visibility.cpp). Private: the report's `seamInSight`
// (model_uv_measure.cpp) reads it for the seam edges, and a chart maker can use it as the cost of cutting an edge.
#pragma once

#include <cstddef>
#include <cstdint>
#include <vector>

#include "model_uv_internal.h"

namespace fa::uv {

// The most directions a point is looked at from (the whole sphere; a side of an edge casts about half of them) and the fewest
// it comes down to when there are too many edges.
inline constexpr int kSightMaxDirections = 128;
inline constexpr int kSightMinDirections = 16;
// Rays one call aims to stay within. A count of work, not of time: the same mesh gives the same result on any machine.
inline constexpr std::size_t kSightRayBudget = 2'000'000;

// An edge between two welded vertices (Work::welded), a < b.
struct SightEdge {
    std::uint32_t a = 0, b = 0;
};

struct EdgeSight {
    // Per edge asked for: 0 (no side of it is seen from anywhere) to 1 (every side is seen from every direction it faces).
    std::vector<float> visibility;
    int directions = 0;  // how many directions were used (0: no edges)
};

// Looks at every triangle side of every edge in `edges` (sorted by (a, b), each once; an edge no triangle of area has gets 0).
// A side is sampled at 1 to 4 points along the edge (by its length against the model's size), each just inside the triangle
// and just above it, and from each point rays go towards a fixed set of directions on the side the triangle faces (its
// winding). The side's visibility is the cosine-weighted share of the rays that leave the model; the edge's is the mean of its
// sides. When that would take more than `rayBudget` rays, fewer directions are used (halved down to kSightMinDirections) and
// then one point per side. Distances are relative to the model's bounding box, so scaling or moving the model changes nothing.
// Single threaded and deterministic.
EdgeSight edge_visibility(const Work& w, const std::vector<SightEdge>& edges, std::size_t rayBudget = kSightRayBudget);

}  // namespace fa::uv
