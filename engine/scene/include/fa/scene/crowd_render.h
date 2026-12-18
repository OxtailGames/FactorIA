// The hand-off from the crowd system to the renderer (M115.2, docs/NAVIGATION.md, "Crowds"): the agents of every Crowd component
// (components.h) as a flat list of instances, in a fixed order. The same pattern as the Foliage instances (foliage.h): the system
// that moves the agents and the renderer that draws them meet in this one struct, so each can change without the other.
#pragma once

#include <cstdint>
#include <vector>

#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/components.h"
#include "fa/scene/world.h"

namespace fa {

// One agent as it is drawn this frame.
struct CrowdInstance {
    Entity
        crowd{};  // the entity whose Crowd owns the agent: its model, clips and impostor (several crowds share one list)
    Vec3 position{0, 0, 0};       // world metres
    float yaw = 0.0f;             // radians about +Y (0 looks along +Z)
    std::uint32_t clipIndex = 0;  // 0 idle, 1 walk, 2 run (the order of Crowd.clips)
    float clipTime =
        0.0f;  // 0..1 of the clip's length (a looping clip: the agent's phase), the renderer scales it to a frame
    std::uint32_t tint = 0xFFFFFF;  // 0xRRGGBB multiplied into the colour (0xFFFFFF = unchanged)
    std::uint8_t tier = 0;  // a CrowdTier (components.h): 0 full, 1 baked, 2 impostor (3 culled is never in the list)
    // Where the agent was one simulation step ago (CrowdRuntime::prevPosition / prevFacing; `hasPrev` false = the system keeps none): the
    // renderer draws the motion vectors of the agent from the move between the two.
    Vec3 prevPosition{0, 0, 0};
    float prevYaw = 0.0f;
    bool hasPrev = false;
};

// Appends the live agents of every active Crowd of `world` that are drawn (tier below Culled) to `out`, in a fixed order: the
// Crowd entities by entity index, then by generation, and the agents of one Crowd by their index in CrowdRuntime. A Crowd whose
// vectors differ in size contributes only as many agents as its shortest vector has (nothing is read past an array). `out` is
// not cleared, so one list can hold several worlds or passes. A world with no Crowd (or a build whose profile has no Crowd
// component) appends nothing.
void collect_crowd_instances(const World& world, std::vector<CrowdInstance>& out);

}  // namespace fa
