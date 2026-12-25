// The real world inside a game (M124; docs/XR_MIXED_REALITY.md): surfaces that show it through the picture. Names are
// about the thing, not the device, so a phone's augmented reality can use the same ones.
#pragma once

#include <cstdint>
#include <string>

#include "fa/core/json.h"
#include "fa/core/math.h"

namespace fa {

class TypeRegistry;

enum class RealSurfaceShow : std::int32_t { Hole, Shadows };

// See the doc strings in real_world.cpp.
struct RealSurface {
    RealSurfaceShow show = RealSurfaceShow::Hole;
    float shadowStrength = 0.6f;
    bool onlyInPassthrough = false;
};

// The player's room under an XROrigin: what the engine makes of each piece (docs/XR_MIXED_REALITY.md, "The room").
struct RealRoom {
    bool enabled = true;
    Json prefabs = Json::object();  // {label or "*": prefab path}
    bool colliders = true;
    bool occluders = true;
    bool navigation = false;
};

// Written by the engine on the entity of one piece of the room.
struct RealPiece {
    std::string piece;
    std::string label;
    Vec3 size{};
    Json polygon = Json::array();  // [[x, z], ...]
    std::int32_t version = 0;
    std::string made;
};

// An entity that stands where an anchor of this name is (game.xr.anchors; docs/XR_MIXED_REALITY.md, "Anchors").
struct RealAnchor {
    std::string anchor;
    std::string state = "none";  // written by the engine
};

void register_real_world_components(TypeRegistry& registry);

}  // namespace fa
