// Hovercraft: the `HoverCushion` component, on the entity with the RigidBody3D. A cushion of air carries the body over
// land and water (engine/runtime/src/vehicle_hover.cpp); Propeller children of medium "air" push and steer it
// (fa/scene/thrust.h). Data and the pure formulas. docs/VEHICLES.md, "Hovercraft".
#pragma once

#include <vector>

#include "fa/core/features.h"
#include "fa/core/math.h"
#include "fa/core/reflect.h"
#include "fa/core/types.h"
#include "fa/scene/vehicle.h"  // VehicleSceneProblem
#include "fa/scene/world.h"

namespace fa {

// See the doc strings in hover.cpp (they are the documentation AIs read).
struct HoverCushion {
    float lift = 1.0f;
    float height = 0.4f;
    Vec2 size{0.0f, 0.0f};
    Vec3 offset{0.0f, 0.0f, 0.0f};
    float damping = 0.6f;
    float maxSlope = 25.0f;
    float spinUp = 1.5f;
    float sideDrag = 0.3f;
    float yawDamping = 0.8f;
    // State (read only, saved)
    float inflation = 0.0f;
    float gap = 0.0f;
    bool overWater = false;
};

// The push of a point of the cushion `gap` m over what is under it, in shares of what holds its part of the weight: 1 at
// the ride `height`, 2 touching, nothing from twice the height up.
float hover_support(float gap, float height);
// The share of the cushion that stays in over ground sloped `slope` degrees: 1 up to maxSlope, 0 from 1.5 times that.
float hover_slope_share(float slope, float maxSlope);
// The share that stays in with `open` (0..1) of the skirt over nothing it can seal against.
float hover_seal_share(float open);

// Appends what is wrong with the HoverCushions and hovercraft of a scene; vehicle_scene_problems calls it. `part`: the
// world is one prefab.
void hover_scene_problems(std::vector<VehicleSceneProblem>& out, const World& world, bool part);

// Registers HoverCushion (Feature::Physics3D) when the profile has it.
void register_hover_components(TypeRegistry& r, FeatureSet fs);

}  // namespace fa
