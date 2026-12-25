// What flies: the `AeroSurface` component (a wing, a tailplane, a fin, with its control flap), the `Rotor` component (the
// rotor of a helicopter or a drone) and the `Aircraft` component (what the pilot asks, the flying aids and the air). Their
// data, the checks between entities and the pure formulas; the engine applies the forces in the fixed step
// (engine/runtime/src/vehicle_air.cpp). docs/VEHICLES.md, "Aircraft".
//
// Conventions: forward is -Z of the entity, +X its right, +Y its up. Angles are degrees; a pilot's pitch is positive nose
// up, roll and yaw positive to the right. SI units. Every formula answers from its arguments alone, in fa::det maths.
#pragma once

#include <cstdint>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/features.h"
#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/reflect.h"
#include "fa/core/types.h"
#include "fa/scene/vehicle.h"  // VehicleSceneProblem
#include "fa/scene/world.h"

namespace fa {

// The control of the pilot that moves the flap of a surface.
enum class SurfaceControl : std::int32_t { None, Pitch, Roll, Yaw, Flaps };
// A rotor that lifts, or the small one that holds a helicopter's tail.
enum class RotorRole : std::int32_t { Main, Tail };
// The way a rotor turns seen from above its axis.
enum class RotorSpin : std::int32_t { Ccw, Cw };

// See the doc strings in aircraft.cpp (they are the documentation AIs read).
struct AeroSurface {
    float area = 2.0f;
    float chord = 1.0f;
    float aspectRatio = 0.0f;
    float efficiency = 0.85f;
    float zeroLiftAngle = 0.0f;
    float stallAngle = 15.0f;
    float drag = 0.012f;
    SurfaceControl control = SurfaceControl::None;
    float deflection = 25.0f;
    float effect = 0.4f;
    // State (read only, saved)
    float angleOfAttack = 0.0f;
    float lift = 0.0f;
    float dragForce = 0.0f;
    float controlAngle = 0.0f;
    bool stalled = false;
};

struct Rotor {
    RotorRole role = RotorRole::Main;
    float radius = 4.0f;
    float maxThrust = 20000.0f;
    RotorSpin spin = RotorSpin::Ccw;
    float torqueRatio = 0.1f;
    float cyclicAngle = 8.0f;
    float hubMoment = 0.0f;
    float damping = 0.0f;
    float spoolTime = 3.0f;
    float inflowSpeed = 40.0f;
    float groundEffect = 1.0f;
    Entity visual = kNullEntity;
    // State (read only, saved)
    float speed = 0.0f;
    float thrust = 0.0f;
    float collective = 0.0f;
    float spinAngle = 0.0f;
};

struct Aircraft {
    // What the pilot asks
    float pitch = 0.0f;
    float roll = 0.0f;
    float flaps = 0.0f;
    float climb = 0.0f;
    bool engine = true;
    bool arcade = false;
    float aimYaw = 0.0f;
    float aimPitch = 0.0f;
    Json inputActions = Json::object();
    // Flying aids
    float aid = 1.0f;
    float coordination = 1.0f;
    float stallGuard = 1.0f;
    float maxBank = 45.0f;
    float maxClimbAngle = 15.0f;
    float maxTilt = 20.0f;
    float climbRate = 4.0f;
    float yawRate = 60.0f;
    float cruiseSpeed = 40.0f;
    // The air
    float dragArea = 0.5f;
    float airDensity = 1.225f;
    float scaleHeight = 8500.0f;
    // State (read only, saved)
    float airspeed = 0.0f;
    float altitude = 0.0f;
    float angleOfAttack = 0.0f;
    float sideslip = 0.0f;
    float holdHeight = 0.0f;
    float trim = 0.0f;
    float trimRoll = 0.0f;
    bool stalled = false;
    bool holding = false;
};

// ---- the formulas ---------------------------------------------------------------------------------------------------------

// The density (kg/m^3) at `height` metres: it falls by 1/e every `scaleHeight` metres. 0 = the same at every height.
float air_density(float seaLevel, float scaleHeight, float height);

// area / chord^2 (the span over the chord), or the `aspectRatio` written on the surface.
float surface_aspect(const AeroSurface& surface);

// Lift per radian of angle of attack of a wing of this aspect ratio.
float surface_lift_slope(float aspect);

struct SurfaceCoefficients {
    float lift = 0.0f;
    float drag = 0.0f;
    bool stalled = false;
};
// The angle of attack (degrees past zero lift) at which the surface stalls with its flap at `controlDeg`: stallAngle, more
// with a flap that adds lift on that side.
float surface_stall_angle(const AeroSurface& surface, float controlDeg);

// What the surface does with the flow at `angleDeg` (any angle, -180..180 or beyond) with its flap at `controlDeg`
// (positive adds lift): a wing up to stallAngle, a flat plate past it, blended over the next degrees.
SurfaceCoefficients surface_coefficients(const AeroSurface& surface, float angleDeg, float controlDeg);

// How much more a rotor of `radius` lifts with its disc `height` metres over the ground, 1 (far) to 1.3; `share` is
// Rotor.groundEffect.
float rotor_ground_effect(float radius, float height, float share);

// The share of its thrust a rotor keeps with the air coming through it at `axial` m/s (positive: climbing into it); more
// than 1 in a descent, up to 1.3. An `inflowSpeed` of 0 keeps 1.
float rotor_inflow_share(float axial, float inflowSpeed);

// ---- the scene ------------------------------------------------------------------------------------------------------------

// `e` has an Aircraft, or an entity at or below it (not below another Vehicle) an AeroSurface or a Rotor.
bool carries_aircraft(const World& world, Entity e);

// Where the lift of the level surfaces under a vehicle acts when the angle of attack changes (the neutral point), against
// its centre of mass. A flying machine is steady in pitch when the margin is positive.
struct LiftBalance {
    Vec3 neutralPoint;       // world
    Vec3 centerOfMass;       // world
    float margin = 0.0f;     // metres the neutral point is behind the centre of mass
    float meanChord = 0.0f;  // of the level surfaces, by area
};
std::optional<LiftBalance> aircraft_balance(const World& world, Entity vehicle);

std::vector<WorldProblem> aircraft_problems(const Aircraft& aircraft);

// Appends what is wrong with the AeroSurfaces, Rotors and Aircraft of a scene; vehicle_scene_problems calls it. `part`: the
// world is one prefab, so a unit with no body above it is right.
void aircraft_scene_problems(std::vector<VehicleSceneProblem>& out, const World& world, bool part);

// Registers AeroSurface, Rotor and Aircraft (Feature::Physics3D) when the profile has it.
void register_aircraft_components(TypeRegistry& registry, FeatureSet fs);

}  // namespace fa
