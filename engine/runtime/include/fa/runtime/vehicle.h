// The vehicle system (docs/VEHICLES.md): drives every entity with a Vehicle and a dynamic RigidBody3D. The engine calls
// before_step() right before physics.step() (the driver's inputs, the engine, the gearbox, the steering, one wheel
// constraint per wheel, the aerodynamic and water forces) and after_step() right after it (what the solver did, the ground
// under each wheel, the pose of each Wheel.visual, the events). Everything that decides the future is kept in the Vehicle
// and Wheel components, so a saved game, a rollback and a replay go on the same way.
//
// Each family of vehicle is one VehicleFamily in one source file, listed in the table of vehicle.cpp: a new family, or a new
// behaviour of one, does not touch the engine's step or the script natives.
#pragma once

#include "fa/runtime/entity_input.h"
#include <memory>
#include <span>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/physics/wheels.h"
#include "fa/runtime/vehicle_telemetry.h"
#include "fa/scene/surface.h"
#include "fa/scene/water.h"
#include "fa/scene/world.h"

namespace fa {

class EntityInputs;
class Input;
class Physics;

// What a family is given for one step.
struct VehicleContext {
    World& world;
    Physics& physics;
    const EntityInputs& inputs;    // what each vehicle's driver presses
    const SurfaceTable& surfaces;  // the project's ground surfaces
    WaterCache& water;             // the one buoyancy and water.sample use
    float dt = 0.0f;               // the fixed step, time scale included
    // In after_step(), the constraints the solver was given, as the last family left them.
    std::span<const WheelConstraint> wheels{};
    bool drawn = false;  // in after_step(): there is a renderer, so what only shows is worth making
};

class VehicleFamily {
public:
    virtual ~VehicleFamily() = default;
    // Before the physics step: reads the drivers, applies forces and appends the wheels of its vehicles.
    virtual void before_step(const VehicleContext& context, std::vector<WheelConstraint>& wheels) = 0;
    // After it: writes what happened into the components (context.physics.wheel_states()) and raises the events.
    virtual void after_step(const VehicleContext& context) = 0;
    // A scene load: forgets what it cached.
    virtual void clear() {}
    // Adds to vehicle.info what this family knows about the vehicle on `e` (every family is asked, in the table's order);
    // false when it has nothing of its own to say about it.
    virtual bool describe(const World& world, const Physics& physics, Entity e, Json& out) const = 0;
};

std::unique_ptr<VehicleFamily> make_trailer_vehicle_family();  // runs first: it writes the inputs trailers follow
std::unique_ptr<VehicleFamily> make_wheeled_vehicle_family();
std::unique_ptr<VehicleFamily> make_tracked_vehicle_family();  // runs after wheeled: it turns its wheels into tracks
std::unique_ptr<VehicleFamily> make_boat_vehicle_family();
std::unique_ptr<VehicleFamily> make_hover_vehicle_family();   // runs after boat, which reads a hovercraft's inputs
std::unique_ptr<VehicleFamily> make_assist_vehicle_family();  // runs after wheeled: stability and air control
std::unique_ptr<VehicleFamily> make_bike_vehicle_family();    // runs after wheeled: it narrows the steering of bikes
std::unique_ptr<VehicleFamily> make_air_vehicle_family();     // runs last: an aircraft's "why" is its own

// Coupling in play (vehicle.hitch, vehicle.unhitch).
struct VehicleCoupling {
    Entity trailer = kNullEntity;
    Entity tractor = kNullEntity;
    Entity hitch = kNullEntity;  // the tractor's hitch point
    float distance = 0.0f;       // metres between the two points when they were coupled
};
// Couples `e` (a trailer, or a tractor) with the nearest free hitch or coupling within `range` metres; `other` (may be
// null) names the second vehicle. Changes nothing when it fails.
Result<VehicleCoupling> vehicle_hitch(World& world, Entity e, Entity other, float range);
// Uncouples `e` from what pulls it, or, when nothing does, every trailer coupled to it; returns the trailers.
Result<std::vector<Entity>> vehicle_unhitch(World& world, Entity e);

// Fills the driver's fields of `vehicle` from its inputActions (a vehicle without them keeps what a script wrote).
void vehicle_read_inputs(const Input& input, Vehicle& vehicle);

class VehicleSystem {
public:
    VehicleSystem();
    ~VehicleSystem();
    VehicleSystem(const VehicleSystem&) = delete;
    VehicleSystem& operator=(const VehicleSystem&) = delete;

    // `surfaces` is the "surfaces" section of factoria.json.
    void before_step(World& world, Physics& physics, const EntityInputs& inputs, const Json& surfaces,
                     WaterCache& water, double dt);
    void after_step(World& world, Physics& physics, const EntityInputs& inputs, WaterCache& water, double dt,
                    bool drawn = false);
    void clear();
    // The project's surfaces as the last step read them (for the skid marks and sounds, vehicle_feel.h).
    const SurfaceTable& surfaces() const { return surfaces_; }

    // What vehicle.info answers for the vehicle on `e`.
    Json describe(const World& world, const Physics& physics, Entity e) const;

    // The vehicles recorded step by step (fa/runtime/vehicle_telemetry.h).
    VehicleTelemetry& telemetry() { return telemetry_; }

private:
    friend class EngineSnapshot;  // fa/runtime/snapshot.h
    std::vector<std::unique_ptr<VehicleFamily>> families_;
    std::vector<WheelConstraint> wheels_;
    std::size_t handed_ = 0;  // wheels handed to the physics in the last step
    Json surfaceSource_;
    SurfaceTable surfaces_;
    bool surfacesBuilt_ = false;
    VehicleTelemetry telemetry_;
};

// ---- what the ground is under a wheel (vehicle_surfaces.cpp) ---------------------------------------------------------------

struct GroundSample {
    std::string name;        // the surface (of a terrain, the layer that weighs most), after the weather
    float grip = 1.0f;       // of the surface, after the weather
    float rolling = 0.012f;  // rolling resistance coefficient
    float loose = 0.0f;
};

// The surface of the collider `ground` at `point` (world): the splat-weighted layers of a Terrain, else Collider3D.surface,
// else asphalt; then the weather of the scene.
GroundSample vehicle_ground_at(const World& world, const SurfaceTable& surfaces, Entity ground, Vec3 point);

// ---- what gameplay does with a vehicle -------------------------------------------------------------------------------------

// Puts the vehicle on `e` upright (its yaw is kept), at `position` when given, still: velocities zeroed, wheels stopped and
// nothing blended from where it was. Without a position it is lifted so it does not start inside the ground.
Result<void> vehicle_reset(World& world, Physics& physics, Entity e, const Vec3* position, const float* yawDegrees);

}  // namespace fa
