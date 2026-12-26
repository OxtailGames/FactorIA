// The crowd system (M115.2, docs/NAVIGATION.md, "Crowds"): moves the agents of every active Crowd component. The engine calls update() once
// per fixed step, right before physics.step() (next to BuoyancySystem). The agents are runtime data (CrowdRuntime, components.h), not
// entities and not bodies: this class owns what is not worth keeping in the component (the navigation grid, the flow fields, the work arrays).
//
// What one update does for each active Crowd, in this order, all of it a pure function of the World, the engine clock and world.rng():
//   1. Start: when the Crowd has not started or `count` changed, its agents are spawned (`count` of them, at most the preset's maxCrowdAgents)
//      inside `spawnArea`, each drawn from world.rng() mixed with `seed` and its index (position, phase, speed, tint).
//   2. Grid: a navigation grid over `bounds` at `cellSize`, built from the STATIC colliders (box, sphere, capsule; no trigger, no body that
//      moves) whose height reaches the band an agent walks through; it is rebuilt when a static collider or the Crowd's geometry changes,
//      and one flow field per goal (`goal`, or each of `goals`) is rebuilt after it.
//   3. Steering: each agent's preferred velocity follows the flow field to its goal at its own walking speed; AvoidanceSolver
//      (fa/physics/avoidance.h) steers it around the others; the velocity changes by at most kCrowdAcceleration per second; the agent moves,
//      never into a blocked cell (it slides along the wall) or out of `bounds`; overlapping agents are pushed apart.
//   4. Presentation: the facing turns toward the velocity, the clip (idle, walk or run) follows the speed, the clip phase advances, and the tier
//      (full, baked, impostor, culled) follows the distance to the rendering camera and the graphics preset. Tiers never change a position or
//      a velocity, so they are not in the state hash and a replay on a different preset moves the same agents, as long as Crowd.count
//      fits the caps (maxCrowdAgents) of both presets: with a lower cap fewer agents spawn and the crowd moves differently.
// The agents (position, velocity, facing, phase, clip, tint, walking speed, stuck time, arrival) are in world_state_hash
// (fa/scene/state_hash.h). Nothing here reads the wall clock.
#pragma once

#include <cstdint>
#include <memory>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/render/graphics_preset.h"
#include "fa/scene/components.h"
#include "fa/scene/world.h"

namespace fa {

// The rules that follow the graphics preset (render::QualityLimits): from where an agent is a baked clip or a card, and the most agents a
// frame draws.
struct CrowdLimits {
    float fullDistance =
        100000.0f;  // metres from the camera up to which an agent is skinned by its own pose (animationFullRateDistance)
    float impostorDistance =
        100000.0f;  // metres up to which an agent plays a baked clip, a card beyond (animatedImpostorDistance)
    int maxAgents =
        100000;  // the most agents of one Crowd, maxCrowdAgents (a match lifts it: every machine has them all)
    int maxDrawn = 100000;  // the most agents a frame draws, maxCrowdAgents

    static CrowdLimits from(const render::QualityLimits& q) {
        return CrowdLimits{q.animationFullRateDistance, q.animatedImpostorDistance, q.maxCrowdAgents, q.maxCrowdAgents};
    }
};

// The numbers the system works with (documented in docs/NAVIGATION.md, "Crowds"): changing one changes every crowd, so they are constants.
inline constexpr std::int64_t kCrowdMaxGridCells =
    1 << 20;  // cells of one navigation grid; a larger area gets wider cells and one WARN
inline constexpr std::int64_t kCrowdMaxFieldCells =
    16 << 20;                              // goals * cells of one Crowd; goals past it are dropped with one WARN
inline constexpr int kCrowdMaxGoals = 32;  // goals of one Crowd that count
inline constexpr float kCrowdStepHeight =
    0.3f;  // a static collider whose top is lower than this above the floor is walked over
inline constexpr float kCrowdAgentHeight =
    2.0f;  // ... and one whose bottom is higher than this above the floor is walked under
inline constexpr float kCrowdAcceleration =
    8.0f;                                       // metres per second per second an agent's velocity changes by at most
inline constexpr float kCrowdTurnRate = 12.0f;  // radians per second an agent turns to face its velocity
inline constexpr float kCrowdMaxStep =
    0.1f;  // seconds: a longer step is taken as this long (a stall never throws agents)
inline constexpr float kCrowdStuckSeconds = 2.0f;  // an agent that wants to move and does not for this long is "stuck"
inline constexpr float kCrowdIdleSpeed = 0.1f;     // below this share of `speed` an agent plays the idle clip

class CrowdSystem {
public:
    CrowdSystem();
    ~CrowdSystem();
    CrowdSystem(const CrowdSystem&) = delete;
    CrowdSystem& operator=(const CrowdSystem&) = delete;

    // Moves the agents of every active Crowd by `dt` seconds (the fixed step; non-positive or non-finite does nothing).
    void update(World& world, double dt, const CrowdLimits& limits);

    // Forgets everything it keeps (the grids, fields, work arrays): a scene load. The agents live in the components.
    void clear();

    // What spawn() did.
    struct SpawnResult {
        int spawned = 0;  // agents added
        int total = 0;    // agents the Crowd has now
        bool capped =
            false;    // fewer than asked for: the Crowd is at its cap (kMaxCrowdAgents or the preset's maxCrowdAgents)
        int cap = 0;  // that cap
    };
    // Adds `count` agents to the Crowd of `crowd` (after its first `count` when it has not started yet), inside the box [lo, hi] when
    // `hasArea`, else inside its `spawnArea`. Fails for an entity with no Crowd and for a count below 0.
    Result<SpawnResult> spawn(World& world, Entity crowd, int count, bool hasArea, Vec3 lo, Vec3 hi,
                              const CrowdLimits& limits);
    // Removes every agent of the Crowd (it does not start again until `count` changes); returns how many there were.
    Result<int> clear_agents(World& world, Entity crowd, const CrowdLimits& limits);
    // Sets where the Crowd walks: `goals` (one or more points; each agent goes to the one its index picks) or, with one point, `goal`.
    // `run` -1 leaves how the agents walk as it is, 0 walks at `speed`, 1 runs at `maxSpeed` until the next call with 0.
    Result<bool> set_goal(World& world, Entity crowd, const std::vector<Vec3>& goals, int run);
    // What the Crowd is doing: {entity, agents, full, baked, impostor, culled, meanSpeed, stuck, goals, grid: {columns, rows, cellSize,
    // blocked}, running, started}.
    Result<Json> info(World& world, Entity crowd) const;

    // For the tests and the budget: the neighbour candidates the avoidance examined, and the agents it solved, in the last update().
    std::uint64_t last_candidates() const;
    std::uint64_t last_agents() const;
    // How many navigation grids were built since clear() (a rebuild after a changed static collider counts).
    std::uint64_t grid_builds() const;

    // What it carries between steps and cannot work out again from the World and the Crowd components, for an engine
    // snapshot (fa/runtime/snapshot.h). save() reuses the memory of `out`; after load() a Crowd not in it starts over.
    struct Saved {
        struct Crowd {
            std::uint64_t entity = 0, order = 0;
            int lastCount = -1;
            std::uint32_t spawnCounter = 0;
            bool hurry = false;
            std::vector<float> dist;
        };
        std::vector<Crowd> crowds;
    };
    void save(Saved& out) const;
    void load(const Saved& from);

private:
    struct Impl;
    std::unique_ptr<Impl> impl_;
};

}  // namespace fa
