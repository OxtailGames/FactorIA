// Boats, and everything else that is pushed instead of rolled (docs/VEHICLES.md, "Boats"): each Propeller and Sail becomes a
// force on the RigidBody3D above it, before the physics step and after buoyancy. What a unit does next is kept in its
// component (power), so a step is a function of the saved world. The pure formulas are in fa/scene/thrust.h.
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <optional>
#include <utility>
#include <vector>

#include "fa/core/det_math.h"
#include "fa/physics/physics.h"
#include "fa/runtime/vehicle.h"
#include "fa/scene/aircraft.h"
#include "fa/scene/components.h"
#include "fa/scene/thrust.h"
#include "fa/scene/vehicle.h"
#include "fa/scene/water.h"
#include "fa/scene/wind.h"

namespace fa {
namespace {

constexpr float kSleepyFlow =
    0.2f;                         // m/s of flow past a blade or a sail under which nothing pushes: a force wakes a body
constexpr float kMaxStep = 0.2f;  // the most of a body's speed (through its medium) one step of a blade or sail takes
constexpr float kFreshWater = 1000.0f;     // kg/m^3, for a body with no Buoyancy
constexpr std::uint64_t kRippleEvery = 6;  // steps between the ripples of a wake
constexpr float kWakeSpeed = 2.0f;         // m/s from which a unit in the water leaves a wake with its engine off

float finite_or_zero(float v) { return std::isfinite(v) ? v : 0.0f; }
Vec3 finite_or_zero(Vec3 v) { return {finite_or_zero(v.x), finite_or_zero(v.y), finite_or_zero(v.z)}; }

// The body a unit pushes.
struct Hull {
    Entity entity = kNullEntity;
    Vec3 up, right, forward;  // unit axes in the world
    Vec3 com;                 // centre of mass in the world
    Vec3 velocity;
    Vec3 spin;  // rad/s
    float mass = 1.0f;

    Vec3 velocity_at(Vec3 p) const { return velocity + cross(spin, p - com); }
};

// The first entity at or above `e` with a RigidBody3D, when it is a dynamic one that runs.
std::optional<Hull> hull_of(const World& world, Entity e) {
    while (e != kNullEntity && !world.get<RigidBody3D>(e)) e = world.parent(e);
    if (e == kNullEntity || world.pending_destroy(e) || !world.active_in_hierarchy(e)) return std::nullopt;
    const RigidBody3D& body = *world.get<RigidBody3D>(e);
    if (body.type != BodyType::Dynamic || !(body.mass > 0.0f) || !std::isfinite(body.mass)) return std::nullopt;
    const Mat4 m = world.world_matrix(e);
    const Vec3 origin = m.transform_point({0, 0, 0});
    const Vec3 x = m.transform_point({1, 0, 0}) - origin;
    const Vec3 y = m.transform_point({0, 1, 0}) - origin;
    const Vec3 z = m.transform_point({0, 0, 1}) - origin;
    if (!(length(x) > 1e-6f && length(y) > 1e-6f && length(z) > 1e-6f)) return std::nullopt;
    Hull h;
    h.entity = e;
    h.right = normalize(x);
    h.up = normalize(y);
    h.forward = normalize(z) * -1.0f;
    const Collider3D* collider = world.get<Collider3D>(e);
    h.com = m.transform_point((collider ? collider->offset : Vec3{}) + body.centerOfMass);
    h.velocity = finite_or_zero(body.velocity);
    h.spin = finite_or_zero(body.angularVelocity) * kDegToRad;
    h.mass = body.mass;
    return h;
}

// The Vehicle at or above `e`.
const Vehicle* driver_of(const World& world, Entity e) {
    for (; e != kNullEntity; e = world.parent(e))
        if (const Vehicle* v = world.get<Vehicle>(e)) return v;
    return nullptr;
}

bool wheels_below(const World& world, Entity e) {
    std::vector<Entity> open{e};
    for (std::size_t i = 0; i < open.size(); ++i) {
        const Entity cur = open[i];
        if (world.get<Wheel>(cur)) return true;
        for (const Entity child : world.children(cur))
            if (!world.get<Vehicle>(child)) open.push_back(child);
    }
    return false;
}

float command_of(const Propeller& p, const Vehicle* v) {
    if (p.control == ThrustControl::Own || !v) return clamp(finite_or_zero(p.throttle), -1.0f, 1.0f);
    const float throttle = clamp(finite_or_zero(v->throttle), 0.0f, 1.0f);
    if (p.control == ThrustControl::Throttle) return throttle;
    if (v->gear == 0) return 0.0f;
    if (v->gear < 0) return -throttle;
    return throttle - clamp(finite_or_zero(v->brake), 0.0f, 1.0f);
}

// `force` cut to what takes at most kMaxStep of `speed` from a body of `mass` in `dt`, so no step turns it round.
Vec3 capped(Vec3 force, float mass, float speed, float dt) {
    const float size = length(force);
    const float most = kMaxStep * mass * speed / dt;
    if (!std::isfinite(size)) return {};
    return size > most && size > 0.0f ? force * (most / size) : force;
}

// `v` turned by `degrees` about the unit axis `axis`.
Vec3 turned(Vec3 v, Vec3 axis, float degrees) {
    if (degrees == 0.0f) return v;
    float s = 0.0f, c = 1.0f;
    det::sin_cos(degrees * kDegToRad, s, c);
    return v * c + cross(axis, v) * s + axis * (dot(axis, v) * (1.0f - c));
}

class BoatFamily final : public VehicleFamily {
public:
    void before_step(const VehicleContext& context, std::vector<WheelConstraint>& wheels) override;
    void after_step(const VehicleContext& context) override;
    bool describe(const World& world, const Physics& physics, Entity e, Json& out) const override;
};

template <class T>
std::vector<Entity> sorted_with(World& world) {
    std::vector<Entity> out;
    world.each<T>([&](Entity e, T&) { out.push_back(e); });
    std::sort(out.begin(), out.end(), [](Entity a, Entity b) { return a.bits() < b.bits(); });
    return out;
}

// The vehicles the wheeled family does not drive: no wheel below, something here to push them (or a boat or
// hovercraft).
bool drives_without_wheels(const World& world, Entity e) {
    const Vehicle* v = world.get<Vehicle>(e);
    return v && !wheels_below(world, e) && (v->kind != VehicleKind::Wheeled || carries_thrust(world, e));
}

void BoatFamily::before_step(const VehicleContext& context, std::vector<WheelConstraint>&) {
    World& world = context.world;
    const World& read = world;
    Physics& physics = context.physics;
    const float dt = context.dt;
    for (const Entity e : sorted_with<Vehicle>(world))
        if (read.active_in_hierarchy(e) && drives_without_wheels(read, e))
            vehicle_read_inputs(context.inputs.of(e), *world.get<Vehicle>(e));

    const std::vector<Entity> propellers = sorted_with<Propeller>(world);
    const std::vector<Entity> sails = sorted_with<Sail>(world);
    if ((propellers.empty() && sails.empty()) || !(dt > 0.0f)) return;

    // One water query for all the propellers of the step.
    std::vector<Vec3> at;
    at.reserve(propellers.size());
    for (const Entity e : propellers) at.push_back(read.world_position(e));
    std::vector<std::optional<WaterSample>> samples(at.size());
    water_sample_many(read, at, samples, &context.water);

    const SceneSettings& settings = read.settings();
    const auto wind_at = [&](Vec3 p) {
        const DVec3& o = read.origin();
        return finite_or_zero(
            scene_wind_at(settings, p + Vec3{float(o.x), float(o.y), float(o.z)}, double(read.time())));
    };

    for (std::size_t i = 0; i < propellers.size(); ++i) {
        const Entity e = propellers[i];
        if (read.pending_destroy(e) || !read.active_in_hierarchy(e)) continue;
        const std::optional<Hull> hull = hull_of(read, e);
        if (!hull) continue;
        const Propeller& p = *read.get<Propeller>(e);
        const Vehicle* driver = driver_of(read, e);
        const Vec3 pos = at[i];
        const Buoyancy* floats = read.get<Buoyancy>(hull->entity);

        const std::optional<WaterSample>& water = samples[i];
        const bool here = water && (!floats || floats->water.is_null() || floats->water == water->water);
        const float immersion = here ? thrust_immersion(water->height, pos.y, p.radius) : 0.0f;
        const float share = thrust_medium_share(p.medium, immersion);
        const bool wet = p.medium == ThrustMedium::Water || (p.medium == ThrustMedium::Any && immersion >= 0.5f);
        const float waterRho = floats ? floats->waterDensity : kFreshWater;
        // An aircraft's propellers and jets give less in the thin air of height.
        float thin = 1.0f;
        if (const Aircraft* a = wet ? nullptr : read.get<Aircraft>(hull->entity))
            thin =
                air_density(a->airDensity, a->scaleHeight, pos.y + static_cast<float>(read.origin().y)) / kAirDensity;
        const float rho = wet ? waterRho : kAirDensity * thin;
        Vec3 medium{};  // the velocity of what it works in
        if (!wet) {
            medium = wind_at(pos);
        } else if (here) {
            const float carried = floats ? floats->flowForce : 1.0f;
            medium = Vec3{water->flow.x, 0.0f, water->flow.y} * carried;
        }
        const Vec3 rel = hull->velocity_at(pos) - medium;

        const float power = thrust_spool(p.power, command_of(p, driver), p.spoolTime, dt);
        const float steer = driver ? clamp(finite_or_zero(driver->steer), -1.0f, 1.0f) : 0.0f;
        // A unit ahead of the centre of mass turns the other way, so that the steering keeps its sense.
        const float sense = dot(pos - hull->com, hull->forward) > 0.0f ? -1.0f : 1.0f;
        const Vec3 local = thrust_direction(p.pitch, p.yaw);
        const Mat4 m = read.world_matrix(e);
        Vec3 dir = m.transform_point(local) - m.transform_point({0, 0, 0});
        if (!(length(dir) > 1e-6f)) continue;
        dir = turned(normalize(dir), hull->up, steer * sense * clamp(finite_or_zero(p.steerAngle), 0.0f, 90.0f));

        const float along = dot(rel, dir) * (power < 0.0f ? -1.0f : 1.0f);
        const float thrust =
            finite_or_zero(thrust_newtons(power, p.maxThrust, p.reverse, p.zeroThrustSpeed, along) * share * thin);
        if (thrust != 0.0f) physics.apply_force_at_point(world, hull->entity, dir * thrust, pos);

        if (p.rudderArea > 0.0f && share > 0.0f) {
            // The blade moves through its medium with the boat, and ahead the wash of the propeller blows past it too:
            // past no more of it than the jet is wide, so the wash never turns more than the thrust that makes it.
            const float area = clamp(finite_or_zero(p.rudderArea), 0.0f, 1000.0f);
            const float radius = clamp(finite_or_zero(p.radius), 0.0f, 20.0f);
            const float washed = std::min(area, kPi * radius * radius);
            const float wash = propeller_wash(thrust, rho, p.radius, dot(rel, dir));
            const Vec3 blade = rel + dir * wash;
            const float ahead = dot(blade, hull->forward), aside = dot(blade, hull->right);
            const float flow = std::sqrt(ahead * ahead + aside * aside);
            if (flow > kSleepyFlow) {
                const float angle = steer * sense * clamp(finite_or_zero(p.rudderAngle), 0.0f, 60.0f);
                Vec2 in = rudder_force(rho * share, washed, angle, ahead, aside);
                // Turned far, the blade would push the jet back harder than the propeller pushes it: no jet does that.
                const Vec2 still =
                    rudder_force(rho * share, washed, angle, dot(rel, hull->forward), dot(rel, hull->right));
                const float most = std::fabs(thrust) + std::fabs(still.y);
                in.y = clamp(in.y, -most, most);
                const Vec2 out =
                    rudder_force(rho * share, area - washed, angle, dot(rel, hull->forward), dot(rel, hull->right));
                const Vec3 force =
                    capped(hull->right * (in.x + out.x) + hull->forward * (in.y + out.y), hull->mass, flow, dt);
                if (force != Vec3{}) physics.apply_force_at_point(world, hull->entity, force, pos);
            }
        }

        // The wake: ripples on the water behind a unit that works or moves in it (what is drawn, not what is simulated).
        if (p.medium != ThrustMedium::Air && here && immersion > 0.0f && read.frame() % kRippleEvery == 0) {
            const float speed = length(rel);
            if (thrust != 0.0f || speed > kWakeSpeed) {
                WaterRippleRequest ripple;
                const DVec3& o = read.origin();
                ripple.x = o.x + double(pos.x);
                ripple.z = o.z + double(pos.z);
                ripple.radius = clamp(3.0f * p.radius, kWaterRippleMinRadius, kWaterRippleMaxRadius);
                ripple.strength = clamp(finite_or_zero(speed / 15.0f + std::fabs(power) * 0.3f), 0.0f, 1.0f);
                ripple.water = water->water;
                ripple.time = read.time();
                water_ripple_queue(world).push(ripple);
            }
        }

        if (p.power != power || p.thrust != thrust || p.immersion != immersion) {
            Propeller& out = *world.get<Propeller>(e);
            out.power = power;
            out.thrust = thrust;
            out.immersion = immersion;
        }
    }

    for (const Entity e : sails) {
        if (read.pending_destroy(e) || !read.active_in_hierarchy(e)) continue;
        const std::optional<Hull> hull = hull_of(read, e);
        if (!hull) continue;
        const Sail& sail = *read.get<Sail>(e);
        const Vec3 pos = read.world_position(e);
        const Vec3 apparent = wind_at(pos) - hull->velocity_at(pos);
        const float ahead = dot(apparent, hull->forward), aside = dot(apparent, hull->right);
        const float wind = std::sqrt(ahead * ahead + aside * aside);
        const SailForce f = sail_force(sail, ahead, aside, sail.boomAngle);
        float pushed = 0.0f;
        if (wind > kSleepyFlow) {
            const Vec3 force = capped(hull->forward * f.ahead + hull->right * f.aside, hull->mass, wind, dt);
            if (force != Vec3{}) physics.apply_force_at_point(world, hull->entity, force, pos);
            pushed = length(force);
        }
        if (sail.boomAngle != f.boomAngle || sail.force != pushed) {
            Sail& out = *world.get<Sail>(e);
            out.boomAngle = f.boomAngle;
            out.force = pushed;
        }
    }
}

void BoatFamily::after_step(const VehicleContext& context) {
    World& world = context.world;
    const World& read = world;
    for (const Entity e : sorted_with<Vehicle>(world)) {
        if (read.get<Vehicle>(e)->kind == VehicleKind::Wheeled || wheels_below(read, e)) continue;
        const std::optional<Hull> hull = hull_of(read, e);
        if (!hull || hull->entity != e) continue;
        const float speed = finite_or_zero(dot(hull->velocity, hull->forward));
        if (read.get<Vehicle>(e)->speed != speed) world.get<Vehicle>(e)->speed = speed;
    }
}

bool BoatFamily::describe(const World& world, const Physics& physics, Entity e, Json& out) const {
    const Vehicle* v = world.get<Vehicle>(e);
    if (!v || v->kind == VehicleKind::Wheeled) return false;
    const auto round3 = [](float x) { return std::round(static_cast<double>(x) * 1000.0) / 1000.0; };
    out["kind"] = v->kind == VehicleKind::Boat ? "boat" : "hovercraft";
    out["speed"] = round3(v->speed);
    out["speedKmh"] = round3(v->speed * 3.6f);
    out["inputs"] = {
        {"throttle", round3(v->throttle)}, {"brake", round3(v->brake)}, {"steer", round3(v->steer)}, {"gear", v->gear}};
    out["sleeping"] = physics.sleeping3d(e);
    Json propellers = Json::array(), sails = Json::array();
    // What keeps the propellers from pushing: the vehicle's pedals (those it drives), their own throttle, the medium.
    bool pushes = false, driven = false, commanded = false, inMedium = false, inWater = false;
    std::vector<Entity> open{e};
    for (std::size_t i = 0; i < open.size(); ++i) {
        const Entity cur = open[i];
        if (const Propeller* p = world.get<Propeller>(cur)) {
            propellers.push_back({{"id", world.id_of(cur)},
                                  {"name", world.info(cur).name},
                                  {"power", round3(p->power)},
                                  {"thrust", round3(p->thrust)},
                                  {"immersion", round3(p->immersion)}});
            if (p->maxThrust > 0.0f) {  // one of 0 is a rudder
                pushes = true;
                driven = driven || p->control != ThrustControl::Own;
                commanded = commanded || command_of(*p, v) != 0.0f;
                inMedium = inMedium || thrust_medium_share(p->medium, p->immersion) > 0.0f;
                inWater = inWater || p->medium == ThrustMedium::Water;
            }
        }
        if (const Sail* s = world.get<Sail>(cur))
            sails.push_back({{"id", world.id_of(cur)},
                             {"name", world.info(cur).name},
                             {"boomAngle", round3(s->boomAngle)},
                             {"force", round3(s->force)}});
        for (const Entity child : world.children(cur))
            if (!world.get<Vehicle>(child)) open.push_back(child);
    }
    Json why = Json::array();
    const RigidBody3D* body = world.get<RigidBody3D>(e);
    if (!world.active_in_hierarchy(e)) why.push_back("the entity is inactive");
    if (!body)
        why.push_back("the entity has no RigidBody3D: add a dynamic one with the vehicle's mass");
    else if (body->type != BodyType::Dynamic)
        why.push_back("RigidBody3D.type is not \"dynamic\"");
    if (propellers.empty() && sails.empty()) why.push_back("nothing pushes it: add a child with a Propeller or a Sail");
    if (sails.empty() && !propellers.empty() && !pushes)
        why.push_back("every Propeller has maxThrust 0, which is a rudder alone: give one some maxThrust");
    if (sails.empty() && pushes) {
        if (!commanded && !driven)
            why.push_back("Propeller.throttle is 0, and its control is \"own\"");
        else if (!commanded && v->gear == 0)
            why.push_back("gear is 0 (neutral)");
        else if (!commanded && v->gear < 0)
            why.push_back("gear is -1 and throttle is 0: astern, the throttle pushes and the brake does nothing");
        else if (!commanded)
            why.push_back(v->throttle > 0.0f ? "throttle and brake cancel out" : "no throttle");
        if (!inMedium)
            why.push_back(inWater
                              ? "no propeller was in the water at the last step: lower its entity under the hull, or "
                                "add an entity with a Water"
                              : "the propellers with medium \"air\" were under water at the last step: raise them");
    }
    out["why"] = std::move(why);
    out["propellers"] = std::move(propellers);
    out["sails"] = std::move(sails);
    return true;
}

}  // namespace

std::unique_ptr<VehicleFamily> make_boat_vehicle_family() { return std::make_unique<BoatFamily>(); }

}  // namespace fa
