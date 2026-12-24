#include "fa/runtime/vehicle.h"

#include <algorithm>
#include <cmath>

#include <utility>

#include "fa/core/det_math.h"
#include "fa/physics/physics.h"
#include "fa/scene/aircraft.h"
#include "fa/scene/components.h"
#include "fa/scene/hover.h"
#include "fa/scene/thrust.h"
#include "fa/scene/vehicle.h"

namespace fa {
namespace {

// The families of vehicle, in the order they run.
using FamilyFactory = std::unique_ptr<VehicleFamily> (*)();
constexpr FamilyFactory kVehicleFamilies[] = {
    make_trailer_vehicle_family, make_wheeled_vehicle_family, make_tracked_vehicle_family, make_assist_vehicle_family,
    make_bike_vehicle_family,    make_boat_vehicle_family,    make_hover_vehicle_family,   make_air_vehicle_family,
};

}  // namespace

VehicleSystem::VehicleSystem() {
    for (const FamilyFactory make : kVehicleFamilies) families_.push_back(make());
}

VehicleSystem::~VehicleSystem() = default;

void VehicleSystem::before_step(World& world, Physics& physics, const EntityInputs& inputs, const Json& surfaces,
                                WaterCache& water, double dt) {
    if (!(dt > 0.0) || !std::isfinite(dt)) return;
    if (!surfacesBuilt_ || surfaceSource_ != surfaces) {
        surfaceSource_ = surfaces;
        surfaces_ = surface_table(surfaces);
        surfacesBuilt_ = true;
    }
    wheels_.clear();
    const VehicleContext context{world, physics, inputs, surfaces_, water, static_cast<float>(dt)};
    for (const auto& family : families_) family->before_step(context, wheels_);
    // A world without wheels never calls the solver; one that just lost them all hands it the empty list once.
    if (!wheels_.empty() || handed_ > 0) physics.set_wheels(wheels_);
    handed_ = wheels_.size();
}

void VehicleSystem::after_step(World& world, Physics& physics, const EntityInputs& inputs, WaterCache& water, double dt,
                               bool drawn) {
    if (!(dt > 0.0) || !std::isfinite(dt)) return;
    const VehicleContext context{world, physics, inputs, surfaces_, water, static_cast<float>(dt), wheels_, drawn};
    for (const auto& family : families_) family->after_step(context);
    if (!telemetry_.empty()) telemetry_.sample(world, physics, static_cast<float>(dt));
}

void VehicleSystem::clear() {
    for (const auto& family : families_) family->clear();
    telemetry_.clear();
    wheels_.clear();
    handed_ = 0;
    surfacesBuilt_ = false;
}

Json VehicleSystem::describe(const World& world, const Physics& physics, Entity e) const {
    Json out = Json::object({{"id", world.id_of(e)}});
    for (const auto& family : families_) family->describe(world, physics, e, out);
    return out;
}

Result<void> vehicle_reset(World& world, Physics& physics, Entity e, const Vec3* position, const float* yawDegrees) {
    if (!world.alive(e) || !std::as_const(world).get<Vehicle>(e))
        return Error{"the entity has no Vehicle", "Give the entity that has the Vehicle component."};
    const Mat4 m = world.world_matrix(e);
    const Vec3 origin = m.transform_point({0, 0, 0});
    const Vec3 forward = normalize(m.transform_point({0, 0, -1}) - origin);
    float yaw = 0.0f;
    if (yawDegrees) {
        yaw = *yawDegrees;
    } else if (std::fabs(forward.x) > 1e-6f || std::fabs(forward.z) > 1e-6f) {
        yaw = degrees(det::atan2(-forward.x, -forward.z));
    }
    Vec3 to = origin;
    if (position) {
        to = *position;
    } else {
        const Collider3D* c = std::as_const(world).get<Collider3D>(e);
        const float scale = length(m.transform_point({0, 1, 0}) - origin);
        to.y += c ? 0.5f * std::fabs(c->size.y) * scale : 1.0f;
    }
    Transform* t = world.get<Transform>(e);
    if (!t) return Error{"the vehicle has no Transform", "Add a Transform to the entity."};
    const Entity parent = world.parent(e);
    Quat above;  // the world rotation of the parent
    for (Entity p = parent; !p.is_null(); p = world.parent(p))
        if (const Transform* pt = std::as_const(world).get<Transform>(p))
            above = Quat::from_euler_deg(pt->rotation) * above;
    t->rotation =
        parent.is_null() ? Vec3{0, yaw, 0} : (above.conjugate() * Quat::axis_angle_deg({0, 1, 0}, yaw)).to_euler_deg();
    world.set_world_position(e, to);
    if (RigidBody3D* body = world.get<RigidBody3D>(e)) {
        body->velocity = {};
        body->angularVelocity = {};
    }
    physics.set_velocity(world, e, {});
    // The wheels of this vehicle stop, and what was drawn does not travel to the new place. Rotors under power keep
    // turning, or a helicopter moved in the air would drop while they spool up again.
    const Aircraft* pilot = std::as_const(world).get<Aircraft>(e);
    const bool powered = !pilot || pilot->engine;
    std::vector<Entity> open{e};
    while (!open.empty()) {
        const Entity cur = open.back();
        open.pop_back();
        world.interp_teleport(cur);
        if (Wheel* w = world.get<Wheel>(cur)) {
            w->angularSpeed = 0.0f;
            w->slipRatio = 0.0f;
            w->slipAngle = 0.0f;
        }
        if (Propeller* p = world.get<Propeller>(cur)) {
            p->power = 0.0f;
            p->thrust = 0.0f;
        }
        if (HoverCushion* cushion = world.get<HoverCushion>(cur))  // a craft put back is as it was running
            cushion->inflation = clamp(std::isfinite(cushion->lift) ? cushion->lift : 0.0f, 0.0f, 1.0f);
        if (Sail* sail = world.get<Sail>(cur)) {
            sail->boomAngle = 0.0f;
            sail->force = 0.0f;
        }
        if (AeroSurface* s = world.get<AeroSurface>(cur)) {
            s->angleOfAttack = s->lift = s->dragForce = s->controlAngle = 0.0f;
            s->stalled = false;
        }
        if (Rotor* r = world.get<Rotor>(cur)) {
            if (!powered) r->speed = 0.0f;
            r->thrust = r->collective = r->spinAngle = 0.0f;
        }
        if (Aircraft* air = world.get<Aircraft>(cur)) {
            air->airspeed = air->angleOfAttack = air->sideslip = air->trim = air->trimRoll = 0.0f;
            air->stalled = air->holding = false;
        }
        for (const Entity child : world.children(cur))
            if (!std::as_const(world).get<Vehicle>(child)) open.push_back(child);
    }
    if (Vehicle* v = world.get<Vehicle>(e)) {
        v->speed = 0.0f;
        v->airTime = 0.0f;
        v->upsetTime = 0.0f;
        v->steerInput = 0.0f;
        v->absActive = v->tractionActive = v->stabilityActive = v->steerAssistActive = false;
    }
    return {};
}

}  // namespace fa
