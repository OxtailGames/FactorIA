// An exact copy of a running World, in memory. capture() takes it and restore() puts the SAME World back the way it was, in
// place: nothing is saved to a file and no scene is instantiated again, so entity handles, slots, creation order, the random
// sequences and the runtime state of every component are what they were.
//
// Not copied, because it belongs to the machine or to whoever watches the World and not to the simulation: observers, the
// screen (safe insets, UI scale, language), import limits, the tooltip settings, open video decoders (the position is kept
// and the next video update goes back to it) and the vehicles' marks and sprays (restore() cuts them back to the past).
// Caches that live outside the World (physics bodies, script instances, sounds) are theirs to restore or rebuild.
//
// Main thread only, and not from inside a walk over the World's components.
#pragma once

#include <cstdint>
#include <memory>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/types.h"

namespace fa {

class World;

class WorldSnapshot {
public:
    WorldSnapshot();
    ~WorldSnapshot();
    WorldSnapshot(WorldSnapshot&&) noexcept;
    WorldSnapshot& operator=(WorldSnapshot&&) noexcept;

    bool empty() const;  // nothing captured into it yet
    // The memory it takes, approximately (component pools, entity slots, terrain and particles; not the strings and lists
    // inside components, nor meshes it shares with the World).
    std::size_t bytes() const;

    struct Impl;  // src/world_snapshot.cpp

private:
    friend struct SnapshotImplAccess;
    std::unique_ptr<Impl> impl_;
};

// Replaces what `out` holds with the state of `world`. A snapshot that already holds an earlier state reuses its memory:
// capturing into it again allocates nothing while the World does not grow (terrain edited in between included), and terrain,
// meshes and large arrays that did not change are not copied again.
void capture(const World& world, WorldSnapshot& out);

// Puts `world` back as capture() found it. The snapshot stays as it is and can be restored again. Entities that did not
// exist then are gone without their destroy observers being called, and their handles (index and generation) can be handed
// out again: whoever keys state by Entity reconciles after a restore. Errors: an empty snapshot, or one of another World.
Result<void> restore(const WorldSnapshot& snapshot, World& world);

// A hash of everything a snapshot holds: two Worlds with the same value have the same state, runtime state included
// (world_state_hash, state_hash.h, only covers what is saved and a few systems). Stable within one build of the engine.
std::uint64_t world_full_hash(const WorldSnapshot& snapshot);
std::uint64_t world_full_hash(const World& world);  // captures into a temporary snapshot first

// Where two snapshots differ first, for a test or a report: "entity 'hero' (#3) Animator.rt.time: 0.5 != 0.25",
// "terrain of entity #2: ...". "" when they are equal.
std::string first_difference(const WorldSnapshot& a, const WorldSnapshot& b);

// The members of component `type` that are not reflected fields and that a snapshot copies (or resets on restore):
// what snapshot_components.cpp registers for it. Empty for a type that registers none.
std::vector<std::string> snapshot_members(std::string_view type);

}  // namespace fa
