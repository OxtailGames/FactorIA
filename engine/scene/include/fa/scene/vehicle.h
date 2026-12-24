// Wheeled vehicles: the `Vehicle` component (on the entity with the RigidBody3D: what the driver asks, the engine, the
// gearbox, the drive, the steering and the aerodynamics) and the `Wheel` component (on child entities: the suspension, the
// brakes and the tyre). Data, its checks and the parsing of its lists; the maths is in fa/scene/vehicle_math.h and the
// ground surfaces in fa/scene/surface.h. docs/VEHICLES.md.
#pragma once

#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/features.h"
#include "fa/core/math.h"
#include "fa/core/reflect.h"
#include "fa/core/types.h"
#include "fa/scene/components_world.h"  // WorldProblem
#include "fa/scene/surface.h"
#include "fa/scene/vehicle_math.h"
#include "fa/scene/world.h"

namespace fa {

// Families of vehicle. Wheeled: each Wheel child is a suspended, driven wheel. Boat: Propeller and Sail children push it
// (fa/scene/thrust.h). Hovercraft: a HoverCushion carries it (fa/scene/hover.h) and they push it.
enum class VehicleKind : std::int32_t { Wheeled, Boat, Hovercraft };
enum class WheelCast : std::int32_t { Ray, Sphere };
// What holds up a two-wheeled vehicle that is standing still.
enum class VehicleStand : std::int32_t { Auto, Rider, None };

// See the doc strings in vehicle.cpp (they are the documentation AIs read).
struct Vehicle {
    VehicleKind kind = VehicleKind::Wheeled;
    // What the driver asks
    float throttle = 0.0f;
    float brake = 0.0f;
    float steer = 0.0f;
    float handbrake = 0.0f;
    float clutch = 0.0f;
    std::int32_t gear = 1;
    Json inputActions = Json::object();
    // Engine
    Json torqueCurve = default_torque_curve();
    float idleRpm = 850.0f;
    float maxRpm = 6500.0f;
    float engineInertia = 0.15f;
    float engineBraking = 60.0f;
    // Gearbox
    Transmission transmission = Transmission::Automatic;
    Json gears = default_gears();
    float reverseRatio = 3.4f;
    float finalDrive = 3.7f;
    float shiftUpRpm = 5800.0f;
    float shiftDownRpm = 2200.0f;
    float shiftTime = 0.25f;
    bool autoReverse = true;
    float clutchTorque = 400.0f;
    // Drive
    DriveLayout drive = DriveLayout::Front;
    float frontShare = 0.4f;
    DifferentialKind frontDifferential = DifferentialKind::Open;
    float frontDiffPreload = 50.0f;
    float frontDiffLock = 0.3f;
    DifferentialKind rearDifferential = DifferentialKind::Open;
    float rearDiffPreload = 50.0f;
    float rearDiffLock = 0.3f;
    // Steering
    float maxSteerAngle = 35.0f;
    float highSpeedSteerAngle = 10.0f;
    float steerFadeSpeed = 30.0f;
    float steerRate = 120.0f;
    float ackermann = 1.0f;
    // Aerodynamics
    float dragArea = 0.66f;
    float downforceArea = 0.0f;
    float downforceBalance = 0.5f;
    // Balance of a vehicle whose wheels are all in one line (a motorbike)
    VehicleStand stand = VehicleStand::Auto;
    float maxLean = 45.0f;
    float leanRate = 90.0f;
    float fallAngle = 65.0f;
    float pitchAssist = 1.0f;
    // Driving aids, 0 off to 1 full
    float abs = 0.0f;
    float tractionControl = 0.0f;
    float stability = 0.0f;
    float steerAssist = 0.0f;
    float airControl = 0.0f;
    // Ramps of a keyboard's steering, per second; 0 = at once
    float steerRise = 0.0f;
    float steerFall = 0.0f;
    Json setup = Json::object();  // what vehicle.create and vehicle.apply_preset note for themselves
    // State (read only, saved)
    float rpm = 0.0f;
    std::int32_t currentGear = 0;
    std::int32_t targetGear = 0;
    float shiftTimer = 0.0f;
    float clutchEngagement = 0.0f;
    float speed = 0.0f;
    float steeringAngle = 0.0f;
    float airTime = 0.0f;
    float upsetTime = 0.0f;
    float leanTarget = 0.0f;
    float couplingGap = 0.0f;
    float steerInput = 0.0f;
    bool absActive = false;
    bool tractionActive = false;
    bool stabilityActive = false;
    bool steerAssistActive = false;

    static Json default_torque_curve();
    static Json default_gears();
};

// See the doc strings in vehicle.cpp. The entity's position is the centre of the wheel with the car standing still.
struct Wheel {
    Entity visual = kNullEntity;
    float radius = 0.32f;
    float width = 0.22f;
    float inertia = 1.0f;
    WheelCast cast = WheelCast::Ray;
    // Suspension
    float suspensionTravel = 0.18f;
    float suspensionFrequency = 1.6f;
    float bumpDamping = 0.35f;
    float reboundDamping = 0.55f;
    float bumpStop = 0.04f;
    float antiRoll = 8000.0f;
    // Brakes and roles
    float brakeTorque = 1200.0f;
    float handbrakeTorque = 2000.0f;
    std::int32_t axle = -1;
    WheelRole steered = WheelRole::Auto;
    WheelRole driven = WheelRole::Auto;
    WheelRole handbrake = WheelRole::Auto;
    float toe = 0.0f;
    // Tyre
    std::string tyre = "road";
    Json tyreCurve = Json::object();
    float tyreGrip = 1.0f;
    bool enabled = true;
    // State (read only, saved)
    float angularSpeed = 0.0f;
    float spinAngle = 0.0f;
    float compression = 0.0f;
    float load = 0.0f;
    float slipRatio = 0.0f;
    float slipAngle = 0.0f;
    float steeringAngle = 0.0f;
    bool grounded = false;
    std::string surface;
    float surfaceGrip = 1.0f;
    float surfaceRolling = 0.012f;
    float waterDepth = 0.0f;
};

inline constexpr std::size_t kVehicleMaxEngineLoops = 4;

// What a vehicle looks, sounds and feels like (M122): presentation only, nothing here changes how it drives. A vehicle
// without one gets the defaults (marks, dust and rumble, no sound). See the doc strings in vehicle.cpp.
struct VehicleEffects {
    bool skidMarks = true;
    float markSeconds = 90.0f;  // 0 = they stay until the cap takes them
    bool dust = true;
    float dustAmount = 1.0f;
    bool rumble = true;
    float rumbleStrength = 1.0f;
    float volume = 1.0f;
    Json engineLoops = Json::array();  // [{"clip": "assets/...", "rpm": 2000}], 1 to 4
    std::string squealSound;
    std::string gravelSound;
    std::string windSound;
    std::string gearSound;
    std::string impactSound;
};

// What is wrong in the data of one component (pointers relative to it, like water_problems).
std::vector<WorldProblem> vehicle_problems(const Vehicle& vehicle);
std::vector<WorldProblem> wheel_problems(const Wheel& wheel);
std::vector<WorldProblem> vehicle_effects_problems(const VehicleEffects& effects);

// The lists of the components as numbers. A value vehicle_problems reports as an error is left out (a curve stops being
// read at the bad point), so these never fail.
std::vector<Vec2> vehicle_torque_curve(const Vehicle& vehicle);  // (rpm, Nm); empty = no engine
std::vector<float> vehicle_gear_ratios(const Vehicle& vehicle);
// The gearbox of `vehicle` for shift_step. `gears` must be vehicle_gear_ratios(vehicle) and outlive the result.
GearboxSettings vehicle_gearbox(const Vehicle& vehicle, const std::vector<float>& gears);
// The tyre of `wheel`: its preset (road for an unknown name) with what tyreCurve replaces.
TyreCurve wheel_tyre_curve(const Wheel& wheel);

struct VehicleSceneProblem {
    bool error = true;
    std::string entity;  // id of the entity to fix
    std::string message;
    std::string hint;
};

// What is wrong between the entities of a scene: a Wheel with no Vehicle above it, a Vehicle without wheels or without a
// dynamic RigidBody3D, a suspension too stiff for the fixed step, a centre of mass so high over the track that the vehicle
// tips before it slides, a visual that would move the car, and a Collider3D or Terrain layer naming a surface that
// `surfaces` does not have. The centre of mass is the centre of the Collider3D plus RigidBody3D.centerOfMass.
// `part`: the world is one prefab, which may be a piece of a vehicle, so a Wheel with no Vehicle above it is right.
std::vector<VehicleSceneProblem> vehicle_scene_problems(const World& world, const SurfaceTable& surfaces, float fixedDt,
                                                        bool part = false);

// Registers Vehicle and Wheel (Feature::Physics3D) when the profile has it.
void register_vehicle_components(TypeRegistry& registry, FeatureSet fs);

}  // namespace fa
