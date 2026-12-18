// Local avoidance for many walkers on a plane (M115.2, docs/NAVIGATION.md, "Crowds"): given where each agent is, how it moves now and where
// it would like to go, the velocity it should take so that it does not run into the others. A reusable, entity-free solver: it knows nothing
// of Crowd, World or the scene, only arrays, so a flock, a swarm or another system can use it (M136.4 does).
//
// The method (a choice, not ORCA): a deterministic separation term plus a predictive one. For every neighbour of an agent (at most
// `maxNeighbours`, the nearest ones within `neighbourRadius`, ties by index):
//   * separation: when the two discs already overlap the agent is pushed straight away from the other, in proportion to the overlap;
//   * prediction: from the two current velocities the moment of the closest approach within `timeHorizon` seconds is found; when the discs
//     (grown by a small margin) would touch then, the agent steers away from where the other will be, the more the sooner and the deeper.
//     Two agents that meet head on (nothing says which side) both step to their own left (seen from above, with +y up), so they pass each other;
//   * the pushes are added in the order of the neighbours (nearest first, then lowest index), scaled by `strength` and added to the
//     preferred velocity, and the result is capped at `maxSpeed`.
// A velocity-obstacle / ORCA solver gives smoother lanes in a dense stream but needs a linear program per agent whose branches depend on
// floating-point comparisons; this one is a few multiplies per neighbour, and every sum is in a fixed order, so the same inputs give the same
// outputs on every platform and thread count. `separate` is the hard part: it moves overlapping agents apart so that discs never stay
// inside each other.
//
// Plane: positions and velocities are Vec2 in the horizontal plane (x, z of the world). Neighbours are found with a uniform grid (counting sort
// into cells of `neighbourRadius`), so a step costs O(agents * agents near each one), not O(agents^2). The scratch arrays are kept between
// calls: after the first call with a size, a call allocates nothing (scratch_capacity() stays the same).
//
// Hostile input: spans of different sizes are processed up to the shortest; an agent with a non-finite position is left out (its output is
// its preferred velocity, or zero when that is not finite either) and is nobody's neighbour; the grid never has more than kAvoidanceMaxCells
// cells, whatever the spread of the positions (the cells grow instead).
#pragma once

#include <cstddef>
#include <cstdint>
#include <span>
#include <vector>

#include "fa/core/math.h"

namespace fa {

// The most neighbours one agent considers.
inline constexpr int kAvoidanceMaxNeighbours = 64;
// The most cells of the neighbour grid (a larger spread of positions makes the cells wider, never more numerous).
inline constexpr std::int64_t kAvoidanceMaxCells = 1 << 22;

struct AvoidanceParams {
    float neighbourRadius = 3.0f;  // metres between centres within which another agent is looked at (> 0)
    int maxNeighbours = 8;         // 1..kAvoidanceMaxNeighbours
    float strength = 0.5f;         // 0..1: how much the pushes count; 0 = the preferred velocity unchanged
    float timeHorizon = 2.0f;      // seconds ahead a meeting is looked for (> 0)
    float maxSpeed = 3.0f;         // metres per second: the longest velocity the solver returns (> 0)
};

class AvoidanceSolver {
public:
    // out[i] = the velocity agent i takes: preferred[i] steered around its neighbours. `position`, `velocity` (the current one, what the
    // neighbours are predicted with), `preferred`, `radius` (metres) and `out` have one entry per agent; the shortest span sets the count.
    void solve(std::span<const Vec2> position, std::span<const Vec2> velocity, std::span<const Vec2> preferred,
               std::span<const float> radius, const AvoidanceParams& params, std::span<Vec2> out);

    // Moves agents that overlap apart, in place: each one goes `relax` (0..1) of half the overlap away from every neighbour it overlaps,
    // the moves of one round computed from the positions before the round and added in neighbour order. Returns the deepest overlap before
    // the move (0 when nobody overlapped).
    float separate(std::span<Vec2> position, std::span<const float> radius, const AvoidanceParams& params,
                   float relax = 0.8f);

    // Work done since reset_counters(): neighbour candidates examined (an agent in a cell against every agent of the nine cells around)
    // and agents solved. A count of work, not of time, so a test or a budget can rely on it.
    std::uint64_t candidates() const { return candidates_; }
    std::uint64_t agents() const { return agents_; }
    void reset_counters() { candidates_ = agents_ = 0; }
    // The elements the scratch arrays can hold without allocating: unchanged between calls with the same agents and params (a test of it).
    std::size_t scratch_capacity() const {
        return cellStart_.capacity() + cellItems_.capacity() + cellOf_.capacity() + cursor_.capacity() +
               delta_.capacity();
    }

private:
    // Fills cellStart_ / cellItems_: the agents of cell c are cellItems_[cellStart_[c] .. cellStart_[c + 1]) in ascending index.
    void build_grid(std::span<const Vec2> position, std::size_t n, float cell);
    // The nearest (up to k) neighbours of agent i within `reach` metres, sorted by (distance, index); returns how many.
    int neighbours_of(std::span<const Vec2> position, std::size_t i, float reach, int k);

    struct Near {
        float d2;
        std::int32_t index;
    };
    std::vector<std::int32_t> cellStart_, cellItems_, cellOf_, cursor_;
    std::vector<Vec2> delta_;
    Near near_[kAvoidanceMaxNeighbours];
    float minX_ = 0.0f, minZ_ = 0.0f, cell_ = 1.0f;
    std::int64_t cols_ = 1, rows_ = 1;
    std::uint64_t candidates_ = 0;
    std::uint64_t agents_ = 0;
};

}  // namespace fa
