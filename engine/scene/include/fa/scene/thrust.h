// What pushes a body that wheels do not: the `Propeller` component (a propeller, a jet or a fan, in water or in air, with
// a rudder behind it if it has one) and the `Sail` component, both on an entity at or below the one with the RigidBody3D.
// Their data, the checks between entities and the pure formulas; the engine applies the forces in the fixed step
// (engine/runtime/src/vehicle_boat.cpp). docs/VEHICLES.md, "Boats".
//
// Conventions: forward is -Z of the entity, +X its right. Angles are degrees, positive to the right (pitch: up). SI units.
// Every formula answers from its arguments alone, in fa::det maths, and gives zero for numbers that make no sense.
#pragma once

#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/features.h"
#include "fa/core/math.h"
#include "fa/core/reflect.h"
#include "fa/core/types.h"
#include "fa/scene/vehicle.h"  // VehicleSceneProblem
#include "fa/scene/world.h"

namespace fa {

// Where a Propeller pushes: in water (nothing out of it), in air (nothing under water) or anywhere.
enum class ThrustMedium : std::int32_t { Water, Air, Any };
// What sets how hard a Propeller works: the Vehicle above it (its pedals and gear), its own `throttle`, or that Vehicle's
// throttle alone.
enum class ThrustControl : std::int32_t { Vehicle, Own, Throttle };

// See the doc strings in thrust.cpp (they are the documentation AIs read).
struct Propeller {
    ThrustMedium medium = ThrustMedium::Water;
    ThrustControl control = ThrustControl::Vehicle;
    float throttle = 0.0f;
    float maxThrust = 2000.0f;
    float reverse = 0.4f;
    float spoolTime = 0.5f;
    float zeroThrustSpeed = 0.0f;
    float pitch = 0.0f;
    float yaw = 0.0f;
    float radius = 0.2f;
    float steerAngle = 0.0f;
    float rudderArea = 0.0f;
    float rudderAngle = 30.0f;
    // State (read only, saved)
    float power = 0.0f;
    float thrust = 0.0f;
    float immersion = 0.0f;
};

struct Sail {
    float area = 8.0f;
    float maxBoomAngle = 80.0f;
    float sheet = 0.5f;
    bool autoTrim = false;
    // State (read only, saved)
    float boomAngle = 0.0f;
    float force = 0.0f;
};

// The share (0..1) of a disc of `radius` standing upright with its centre at height `y` that is under water whose surface is
// at `waterHeight`; a radius of 0 is a point, in or out.
float thrust_immersion(float waterHeight, float y, float radius);

// The share of its push a Propeller of `medium` has with `immersion` of it under water.
float thrust_medium_share(ThrustMedium medium, float immersion);

// `power` (-1..1) one step of `dt` later, on the way to `command`: from 0 to 1 takes `spoolTime` seconds.
float thrust_spool(float power, float command, float spoolTime, float dt);

// The thrust (N, negative astern) at `power`, with `along` m/s the speed of the unit through the water or air the way it
// pushes: maxThrust (times `reverse` astern), falling to nothing at zeroThrustSpeed when that is above 0.
float thrust_newtons(float power, float maxThrust, float reverse, float zeroThrustSpeed, float along);

// The way a unit with `pitch` and `yaw` pushes, in the space of its entity (a unit vector; 0, 0 = -Z).
Vec3 thrust_direction(float pitchDeg, float yawDeg);

// The speed a propeller of `radius` adds to the flow behind it when it gives `thrust` N at `speed` m/s through a medium of
// `density` (momentum theory): what a rudder in its wash feels on top of the boat's own speed. 0 astern.
float propeller_wash(float thrust, float density, float radius, float speed);

// The force (N) on a rudder blade of `area` turned `angleDeg`, moving at `ahead` m/s forwards and `aside` m/s to the right
// through its medium: x = to the right, y = forwards. The blade acts as a fin (it resists moving sideways) and turns the
// boat the way the angle says; backing, it has half the force.
Vec2 rudder_force(float density, float area, float angleDeg, float ahead, float aside);

struct SailForce {
    float boomAngle = 0.0f;  // degrees, positive with the boom out to the right
    float ahead = 0.0f;      // N forwards
    float aside = 0.0f;      // N to the right
};
// What a sail does with an apparent wind that blows at `ahead` m/s forwards and `aside` m/s to the right (so a head wind has
// ahead < 0). The boom swings to leeward until the sheet stops it; a sail that is not stopped flaps and gives no force.
// `boomWas` keeps a boom that runs before the wind on its side.
SailForce sail_force(const Sail& sail, float ahead, float aside, float boomWas);

// Some entity at or below `e` (not below another Vehicle) carries a Propeller or a Sail.
bool carries_thrust(const World& world, Entity e);

// Appends what is wrong with the Propellers, Sails and boats of a scene; vehicle_scene_problems calls it. `part`: the world
// is one prefab, so a unit with no body above it is right.
void thrust_scene_problems(std::vector<VehicleSceneProblem>& out, const World& world, bool part);

// Registers Propeller and Sail (Feature::Physics3D) when the profile has it.
void register_thrust_components(TypeRegistry& registry, FeatureSet fs);

}  // namespace fa
