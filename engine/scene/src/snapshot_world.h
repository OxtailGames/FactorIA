// The World's own part of a snapshot: its entity slots, its component pools and its members (world.cpp copies them).
#pragma once

#include <cstddef>
#include <cstdint>
#include <memory>
#include <string>
#include <unordered_map>
#include <vector>

#include "component_pool.h"
#include "fa/scene/world.h"
#include "snapshot_structs.h"

namespace fa {

// One entity slot of a World (World::Impl::slots).
struct WorldSlot {
    std::uint32_t generation = 0;
    bool alive = false;
    bool pending = false;
    bool pendingTree = false;     // pending, or an ancestor is: what pending_destroy() answers (set by destroy())
    bool onBone = false;          // boneFrames has an entry for it: most entities answer without a lookup
    std::uint32_t teleports = 0;  // interp_teleport calls (never reset: only a change is looked for)
    Entity parent;
    std::vector<Entity> children;
    std::uint64_t revision = 0;  // World::entity_revision: a value of `revClock`, see world.h
};

namespace snap {

struct WorldState {
    std::vector<WorldSlot> slots;
    std::vector<std::uint32_t> freeIndices;
    std::size_t aliveCount = 0;
    std::vector<std::unique_ptr<ComponentPool>> pools;  // indexed by TypeId, like the World's
    std::unordered_map<std::string, Entity> ids;
    std::uint64_t autoId = 1;
    std::vector<Entity> pending;
    std::unordered_map<std::uint64_t, Vec2> layoutOffsets;
    std::unordered_map<std::uint64_t, World::UiMotionPose> motionPoses;
    std::unordered_map<std::uint64_t, World::BoneFrame> boneFrames;
    std::unordered_map<std::uint32_t, std::vector<Entity>> boneDependents;

    SceneSettings settings;
    WorldEvents events;
    Rng rng;
    FeelState feel;
    InterpState interp;
    std::vector<Entity> boneTargets;
    UiTooltipView tooltip;
    std::uint64_t frame = 0;
    double time = 0.0;
    std::string scenePath;
    std::uint64_t sceneGeneration = 0;
    int vfxLive = 0;
    DVec3 origin;
    std::uint64_t rebaseCount = 0;
};

template <>
struct Access<World> {
    static void capture(const World& world, WorldState& out, ArrayStamps& stamps);
    // Everything but the floating origin, which restore_origin() sets once the whole World is back (its observers are
    // told of the change and may read any of it).
    static void restore(const WorldState& in, World& world, ArrayStamps& stamps);
    static void restore_origin(const WorldState& in, World& world);
};

}  // namespace snap
}  // namespace fa
