// The wheeled family of vehicles (docs/VEHICLES.md): inputs, engine, clutch, gearbox, differentials, brakes and steering
// become one WheelConstraint per wheel before the physics step; after it the wheels' state, the ground under them, the pose
// of each Wheel.visual and the events are written back. Every decision is kept in the components (rpm, gear, shift timer,
// angles, the surface's grip), so what a step does is a function of the saved world: a loaded game goes on the same way.
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <map>
#include <unordered_map>
#include <utility>

#include "fa/core/det_math.h"
#include "fa/physics/physics.h"
#include "fa/platform/input.h"
#include "fa/runtime/vehicle.h"
#include "fa/runtime/vehicle_telemetry.h"
#include "fa/scene/components.h"
#include "fa/scene/vehicle.h"

namespace fa {
namespace {

constexpr float kSyncBand = 40.0f;      // rad/s the engine may be ahead of the gearbox for an engaged clutch to hold
constexpr float kGrippingSlip = 0.2f;   // slip ratio under which a driven wheel carries the vehicle with it
constexpr int kEngineSubsteps = 4;      // of the engine and clutch in one step: a light engine would oscillate in one
constexpr float kAeroRestSpeed = 1.0f;  // m/s under which no air pushes: a force would wake a parked vehicle
constexpr float kWaterRestSpeed = 0.5f;
constexpr float kWaterDrag = 500.0f;     // N per m^2 of submerged tyre and (m/s)^2 (half the density of water)
constexpr float kWaterGripLoss = 0.3f;   // of the grip, with the water at the hub
constexpr float kMinAirTime = 0.25f;     // s without a wheel on the ground before touching it again is a landing
constexpr float kUpsetUp = 0.25f;        // the vehicle's up.y under which it lies on its side or roof
constexpr float kUpsetSpeed = 2.0f;      // m/s
constexpr float kUpsetTime = 1.0f;       // s before vehicle.upset
constexpr float kMaxStateTime = 1.0e6f;  // s: airTime and upsetTime stop counting here

float finite_or_zero(float v) { return std::isfinite(v) ? v : 0.0f; }
float unit01(float v) { return clamp(finite_or_zero(v), 0.0f, 1.0f); }
float signed_unit(float v) { return clamp(finite_or_zero(v), -1.0f, 1.0f); }

// One wheel of a vehicle as it is mounted.
struct Mounted {
    Entity wheel;
    Vec3 centre;  // its centre with the vehicle standing still, in the chassis' axes, m (the scale applied)
    WheelSlot slot;
    float radius = 0.32f;
    float width = 0.22f;
    float travel = 0.18f;
    float cornerMass = 0.0f;  // kg it carries
    bool active = false;      // enabled, on an active entity
    Suspension suspension;    // of its corner
    float angle = 0.0f;       // steering and toe of this step, degrees
    // Its constraint of this step and the direction it was given: a later family (bikes) may turn it.
    std::size_t constraint = 0;
    Vec3 forward;
};

struct Rig {
    Vec3 origin, x, y, z;  // the chassis in the world: position and unit axes
    Vec3 scale{1, 1, 1};
    Vec3 com;  // centre of mass in the chassis' axes, m
    float mass = 1.0f;
    float turnZ = 0.0f;
    float wheelbase = 0.0f;
    int axles = 0;
    std::vector<Mounted> wheels;

    Vec3 to_world(Vec3 p) const { return origin + x * p.x + y * p.y + z * p.z; }
};

void set_pose(const World& world, Entity e, Rig& rig) {
    const Mat4 m = world.world_matrix(e);
    rig.origin = m.transform_point({0, 0, 0});
    const Vec3 x = m.transform_point({1, 0, 0}) - rig.origin;
    const Vec3 y = m.transform_point({0, 1, 0}) - rig.origin;
    const Vec3 z = m.transform_point({0, 0, 1}) - rig.origin;
    rig.scale = {length(x), length(y), length(z)};
    rig.x = normalize(x);
    rig.y = normalize(y);
    rig.z = normalize(z);
}

Mat4 local_of(const World& world, Entity e) {
    const Transform* t = world.get<Transform>(e);
    return t ? Mat4::trs(t->position, t->rotation, t->scale) : Mat4::identity();
}

// The Wheel entities of the vehicle on `chassis` (those under another Vehicle are that one's), in id order.
std::vector<Entity> wheel_entities(const World& world, Entity chassis) {
    std::vector<Entity> found;
    std::vector<Entity> open{world.children(chassis)};
    while (!open.empty()) {
        const Entity e = open.back();
        open.pop_back();
        if (world.get<Vehicle>(e)) continue;
        if (world.get<Wheel>(e)) found.push_back(e);
        const std::vector<Entity>& children = world.children(e);
        open.insert(open.end(), children.begin(), children.end());
    }
    std::sort(found.begin(), found.end(), [&](Entity a, Entity b) { return world.id_of(a) < world.id_of(b); });
    if (found.size() > static_cast<std::size_t>(kVehicleMaxWheels)) found.resize(kVehicleMaxWheels);
    return found;
}

// Where the wheels are, what they do and what each carries. False without wheels.
bool build_rig(const World& world, Entity chassis, const Vehicle& vehicle, float dt, Rig& rig) {
    const std::vector<Entity> wheels = wheel_entities(world, chassis);
    if (wheels.empty()) return false;
    set_pose(world, chassis, rig);
    const RigidBody3D* body = world.get<RigidBody3D>(chassis);
    const Collider3D* collider = world.get<Collider3D>(chassis);
    rig.mass = body && std::isfinite(body->mass) ? std::max(body->mass, 0.001f) : 1.0f;
    const Vec3 massAt = (collider ? collider->offset : Vec3{}) + (body ? body->centerOfMass : Vec3{});
    rig.com = {massAt.x * rig.scale.x, massAt.y * rig.scale.y, massAt.z * rig.scale.z};

    std::vector<WheelPlacement> places;
    places.reserve(wheels.size());
    rig.wheels.clear();
    rig.wheels.reserve(wheels.size());
    for (const Entity e : wheels) {
        const Wheel& w = *world.get<Wheel>(e);
        Mat4 local = local_of(world, e);
        for (Entity p = world.parent(e); !p.is_null() && p != chassis; p = world.parent(p))
            local = local_of(world, p) * local;
        const Vec3 at = local.translation();
        Mounted m;
        m.wheel = e;
        m.centre = {at.x * rig.scale.x, at.y * rig.scale.y, at.z * rig.scale.z};
        m.radius = std::max(finite_or_zero(w.radius) * rig.scale.y, 0.01f);
        m.width = std::max(finite_or_zero(w.width) * rig.scale.x, 0.0f);
        m.travel = std::max(finite_or_zero(w.suspensionTravel) * rig.scale.y, 0.0f);
        m.active = w.enabled && world.active_in_hierarchy(e);
        places.push_back({m.centre.x, m.centre.z, w.axle, w.steered, w.driven, w.handbrake});
        rig.wheels.push_back(m);
    }
    const std::vector<WheelSlot> slots = wheel_layout(places, vehicle.drive);
    const SteeringGeometry geometry = steering_geometry(places, slots);
    rig.turnZ = geometry.turnZ;
    rig.wheelbase = geometry.wheelbase;
    rig.axles = 0;

    std::vector<Vec2> ground;  // the wheels that carry the vehicle
    std::vector<std::size_t> carriers;
    for (std::size_t i = 0; i < rig.wheels.size(); ++i) {
        rig.wheels[i].slot = slots[i];
        rig.axles = std::max(rig.axles, slots[i].axle + 1);
        if (!rig.wheels[i].active) continue;
        ground.push_back({rig.wheels[i].centre.x, rig.wheels[i].centre.z});
        carriers.push_back(i);
    }
    const std::vector<float> masses = corner_masses(ground, {rig.com.x, rig.com.z}, rig.mass);
    const float fastest = suspension_max_frequency(dt);
    for (std::size_t k = 0; k < carriers.size() && k < masses.size(); ++k) {
        Mounted& m = rig.wheels[carriers[k]];
        const Wheel& w = *world.get<Wheel>(m.wheel);
        m.cornerMass = masses[k];
        // A scaled vehicle's springs are stiffened so that it sags in proportion to its size.
        float frequency = w.suspensionFrequency / std::sqrt(std::max(rig.scale.y, 0.01f));
        if (fastest > 0.0f) frequency = std::min(frequency, fastest);
        m.suspension = suspension_setup(frequency, w.bumpDamping, w.reboundDamping, m.travel,
                                        finite_or_zero(w.bumpStop) * rig.scale.y, m.cornerMass);
    }
    return true;
}

// The share of the drive torque of each wheel's axle (by wheel; 0 for a wheel that is not driven or not active) and how many
// wheels share it.
struct Drive {
    std::vector<float> axleShare;  // by axle
    std::vector<int> axleWheels;   // active driven wheels, by axle
};

Drive drive_of(const Rig& rig, const Vehicle& vehicle) {
    Drive d;
    d.axleWheels.assign(static_cast<std::size_t>(rig.axles), 0);
    for (const Mounted& m : rig.wheels)
        if (m.active && m.slot.driven) ++d.axleWheels[static_cast<std::size_t>(m.slot.axle)];
    std::vector<std::uint8_t> driven(d.axleWheels.size());
    for (std::size_t i = 0; i < driven.size(); ++i) driven[i] = d.axleWheels[i] > 0 ? 1 : 0;
    d.axleShare = axle_torque_shares(driven, vehicle.drive, vehicle.frontShare);
    return d;
}

// The speed of the gearbox's output from its wheels: the mean of each driven axle, weighted by its share.
float drive_omega(const World& world, const Rig& rig, const Drive& drive) {
    float omega = 0.0f;
    for (const Mounted& m : rig.wheels) {
        if (!m.active || !m.slot.driven) continue;
        const std::size_t axle = static_cast<std::size_t>(m.slot.axle);
        omega += finite_or_zero(world.get<Wheel>(m.wheel)->angularSpeed) * drive.axleShare[axle] /
                 static_cast<float>(drive.axleWheels[axle]);
    }
    return omega;
}

}  // namespace

void vehicle_read_inputs(const Input& input, Vehicle& v) {
    if (!v.inputActions.is_object() || v.inputActions.empty()) return;
    int player = -1;
    if (const auto it = v.inputActions.find("player"); it != v.inputActions.end() && it->is_number())
        player = static_cast<int>(std::clamp(it->get<double>(), 0.0, static_cast<double>(kMaxPlayers - 1)));
    const auto action = [&](const char* key) -> const std::string* {
        const auto it = v.inputActions.find(key);
        return it != v.inputActions.end() && it->is_string() ? it->get_ptr<const std::string*>() : nullptr;
    };
    const auto value = [&](const std::string* name) {
        if (!name) return 0.0f;
        return player >= 0 ? input.player_action_value(player, *name) : input.action_value(*name);
    };
    const auto pressed = [&](const std::string* name) {
        if (!name) return false;
        return player >= 0 ? input.player_action_pressed(player, *name) : input.action_pressed(*name);
    };
    if (const std::string* a = action("throttle")) v.throttle = unit01(value(a));
    if (const std::string* a = action("brake")) v.brake = unit01(value(a));
    const std::string* left = action("steerLeft");
    const std::string* right = action("steerRight");
    if (left || right) v.steer = signed_unit(value(right) - value(left));
    if (const std::string* a = action("handbrake")) v.handbrake = unit01(value(a));
    if (const std::string* a = action("clutch")) v.clutch = unit01(value(a));
    // An automatic has a selector (reverse, neutral, drive); a manual goes through its gears.
    const int top = v.transmission == Transmission::Automatic ? 1 : static_cast<int>(vehicle_gear_ratios(v).size());
    if (pressed(action("gearUp"))) v.gear = std::min(std::max(v.gear, -1) + 1, top);
    if (pressed(action("gearDown"))) v.gear = std::max(std::min(v.gear, top) - 1, -1);
}

namespace {

// What parsing the lists of a component gives, kept while the lists stay the same (a step parses nothing).
struct EngineData {
    Json torqueSource, gearSource;
    std::vector<Vec2> torque;
    std::vector<float> gears;
    std::uint64_t seen = 0;
};
struct TyreData {
    std::string name;
    Json curveSource;
    TyreCurve curve;
    std::uint64_t seen = 0;
};

// What before_step knows and after_step needs.
struct Run {
    Entity chassis;
    Rig rig;
    std::vector<float> tyreLoose;  // by wheel: the tyre's looseGrip
    float ratio = 0.0f;
    bool locked = false;  // the clutch holds: the engine turns with the wheels
    float fall = 0.0f;    // m/s downwards before the step
};

class WheeledFamily final : public VehicleFamily {
public:
    void before_step(const VehicleContext& context, std::vector<WheelConstraint>& wheels) override;
    void after_step(const VehicleContext& context) override;
    void clear() override {
        runs_.clear();
        engines_.clear();
        tyres_.clear();
        tick_ = 0;
    }
    bool describe(const World& world, const Physics& physics, Entity e, Json& out) const override;

private:
    void drive(const VehicleContext& context, Run& run, std::vector<WheelConstraint>& wheels);
    const EngineData& engine_data(Entity e, const Vehicle& v);
    const TyreCurve& tyre_of(Entity e, const Wheel& w);
    float aided_angle(const World& world, const Rig& rig, const Vehicle& v, float speed, float side);

    std::vector<Run> runs_;
    std::map<std::uint64_t, EngineData> engines_;
    std::map<std::uint64_t, TyreData> tyres_;
    std::uint64_t tick_ = 0;
};

const EngineData& WheeledFamily::engine_data(Entity e, const Vehicle& v) {
    const auto [it, fresh] = engines_.try_emplace(e.bits());
    EngineData& data = it->second;
    if (fresh || data.torqueSource != v.torqueCurve || data.gearSource != v.gears) {
        data.torqueSource = v.torqueCurve;
        data.gearSource = v.gears;
        data.torque = vehicle_torque_curve(v);
        data.gears = vehicle_gear_ratios(v);
    }
    data.seen = tick_;
    return data;
}

const TyreCurve& WheeledFamily::tyre_of(Entity e, const Wheel& w) {
    const auto [it, fresh] = tyres_.try_emplace(e.bits());
    TyreData& data = it->second;
    if (fresh || data.name != w.tyre || data.curveSource != w.tyreCurve) {
        data.name = w.tyre;
        data.curveSource = w.tyreCurve;
        data.curve = wheel_tyre_curve(w);
    }
    data.seen = tick_;
    return data.curve;
}

// The angle the steering aid gives the wheels (Vehicle::steerAssist), from the tyres of the steered wheels on the
// ground. A vehicle with its wheels in line narrows its own steering (the bike family).
float WheeledFamily::aided_angle(const World& world, const Rig& rig, const Vehicle& v, float speed, float side) {
    // The handbrake turns the vehicle on purpose: the more it is pulled, the less the aid corrects.
    const float strength = v.steerAssist * (1.0f - unit01(v.handbrake));
    if (!(strength > 0.0f)) return v.steeringAngle;
    bool inLine = true;
    float grip = 0.0f, peak = 0.0f;
    int count = 0;
    for (const Mounted& m : rig.wheels) {
        if (!m.active) continue;
        inLine = inLine && std::fabs(m.centre.x) <= 0.1f;
        const Wheel& w = *world.get<Wheel>(m.wheel);
        if (!m.slot.steered || !w.grounded) continue;
        const TyreCurve& tyre = tyre_of(m.wheel, w);
        const float at = tyre_curve_peak(tyre.lateral);
        grip += tyre_curve_at(tyre.lateral, at) * std::max(finite_or_zero(w.surfaceGrip), 0.0f) *
                std::max(finite_or_zero(w.tyreGrip), 0.0f);
        peak += at;
        ++count;
    }
    if (inLine || count == 0) return v.steeringAngle;
    const float each = 1.0f / static_cast<float>(count);
    return steer_assist(v.steeringAngle, speed, side, rig.wheelbase, grip * each, peak * each, v.maxSteerAngle,
                        strength);
}

void WheeledFamily::before_step(const VehicleContext& context, std::vector<WheelConstraint>& wheels) {
    ++tick_;
    runs_.clear();
    World& world = context.world;
    const World& read = world;
    std::vector<Entity> vehicles;
    world.each<Vehicle>([&](Entity e, Vehicle&) { vehicles.push_back(e); });
    std::sort(vehicles.begin(), vehicles.end(), [&](Entity a, Entity b) { return read.id_of(a) < read.id_of(b); });
    const auto resting = [&](Entity e) {  // what is not simulated has no aid at work
        const Vehicle& v = *read.get<Vehicle>(e);
        if (!v.absActive && !v.tractionActive && !v.stabilityActive && !v.steerAssistActive) return;
        Vehicle& out = *world.get<Vehicle>(e);
        out.absActive = out.tractionActive = out.stabilityActive = out.steerAssistActive = false;
    };
    for (const Entity e : vehicles) {
        if (!read.active_in_hierarchy(e)) {
            resting(e);
            continue;
        }
        const RigidBody3D* body = read.get<RigidBody3D>(e);
        if (!body || body->type != BodyType::Dynamic) {
            resting(e);
            continue;
        }
        Run run;
        run.chassis = e;
        if (!build_rig(read, e, *read.get<Vehicle>(e), context.dt, run.rig)) {
            resting(e);
            continue;
        }
        drive(context, run, wheels);
        runs_.push_back(std::move(run));
    }
    // Forget what belonged to vehicles that are gone.
    if (tick_ % 256 == 0) {
        std::erase_if(engines_, [&](const auto& kv) { return kv.second.seen + 256 < tick_; });
        std::erase_if(tyres_, [&](const auto& kv) { return kv.second.seen + 256 < tick_; });
    }
}

void WheeledFamily::drive(const VehicleContext& context, Run& run, std::vector<WheelConstraint>& wheels) {
    World& world = context.world;
    const World& read = world;
    const Entity e = run.chassis;
    Rig& rig = run.rig;
    const float dt = context.dt;
    Vehicle& v = *world.get<Vehicle>(e);
    vehicle_read_inputs(context.inputs.of(e), v);
    const float throttle = unit01(v.throttle), brake = unit01(v.brake), handbrake = unit01(v.handbrake);
    const Vec3 velocity = read.get<RigidBody3D>(e)->velocity;
    const float speed = finite_or_zero(dot(velocity, rig.z * -1.0f));
    const float pace = finite_or_zero(length(velocity));
    run.fall = -finite_or_zero(velocity.y);

    const EngineData& data = engine_data(e, v);
    const Drive drive = drive_of(rig, v);
    const float wheelOmega = drive_omega(read, rig, drive);

    // What the gearbox turns: the driven wheels.
    float wheelInertia = 0.0f, radius = 0.0f;
    int drivenWheels = 0;
    bool gripping = false;  // some driven wheel rolls on the ground, so turning the wheels means moving the vehicle
    for (const Mounted& m : rig.wheels) {
        if (!m.active || !m.slot.driven) continue;
        wheelInertia += std::max(finite_or_zero(read.get<Wheel>(m.wheel)->inertia), 0.0f);
        radius += m.radius;
        ++drivenWheels;
        const Wheel& state = *read.get<Wheel>(m.wheel);
        gripping = gripping || (state.grounded && std::fabs(state.slipRatio) < kGrippingSlip);
    }
    radius = drivenWheels > 0 ? radius / static_cast<float>(drivenWheels) : 0.0f;

    // Gearbox. It shifts by the road speed, so a spinning or a locked wheel does not send it up or down the gears.
    const float roadRpm = radius > 0.0f ? omega_to_rpm(speed / radius) : 0.0f;
    const GearboxSettings box = vehicle_gearbox(v, data.gears);
    const GearState before{v.currentGear, v.targetGear, v.shiftTimer};
    const GearState gear = shift_step(box, before, {v.gear, throttle, brake, roadRpm, speed, pace}, dt);
    if (gear.gear != v.currentGear)
        world.events().game.push_back(GameEvent{
            "vehicle.gear", Json::object({{"id", read.id_of(e)}, {"from", v.currentGear}, {"gear", gear.gear}}), e});
    v.currentGear = gear.gear;
    v.targetGear = gear.target;
    v.shiftTimer = gear.timer;
    const Pedals pedals = gear_pedals(box, gear.gear, v.gear, throttle, brake);
    run.ratio = gear_ratio(box, gear.gear);

    // Engine and clutch
    const float idle = std::max(finite_or_zero(v.idleRpm), 0.0f);
    const float engineInertia = std::max(finite_or_zero(v.engineInertia), 0.01f);
    float rpm = finite_or_zero(v.rpm) > 0.0f ? v.rpm : idle;
    const float gearboxOmega = wheelOmega * run.ratio;
    const float gearboxRpm = omega_to_rpm(gearboxOmega);
    float engagement = 0.0f;
    if (run.ratio != 0.0f) {
        engagement = clutch_engagement(rpm, gearboxRpm, idle, v.clutch, gear.timer > 0.0f);
        // Coasting at or under idle with the foot off: the clutch is open, so a stopped vehicle gets no torque at all.
        if (pedals.throttle <= 0.001f && gearboxRpm <= idle) engagement = 0.0f;
    }
    if (drivenWheels == 0) engagement = 0.0f;

    const auto engine_at = [&](float at, float& pedal) {
        pedal = idle_throttle(at, idle, pedals.throttle);
        if (data.torque.empty()) return 0.0f;
        // The limiter with the throttle down only takes the drive away: a full engine brake there, then full torque a step
        // later, would average to nothing through a low gear and leave a spinning vehicle standing.
        if (v.maxRpm > 0.0f && at >= v.maxRpm && at < v.maxRpm * 1.05f)
            return engine_torque(data.torque, at, 0.0f, v.maxRpm, v.engineBraking) * (1.0f - pedal);
        return engine_torque(data.torque, at, pedal, v.maxRpm, v.engineBraking);
    };
    // A closed clutch holds once the engine is no longer well ahead of the gearbox. Wheels that run ahead of the engine
    // (spinning, or in the air) are held too: what a slipping clutch would take from them in one step would turn them back.
    run.locked = engagement >= 0.999f && gearboxRpm >= idle && rpm_to_omega(rpm) - gearboxOmega <= kSyncBand;
    float gearboxTorque = 0.0f;  // at the clutch
    if (run.locked) {
        float pedal = 0.0f;
        rpm = gearboxRpm;
        gearboxTorque = engine_at(rpm, pedal);
    } else {
        float omega = rpm_to_omega(rpm);
        const float gearboxInertia =
            run.ratio != 0.0f
                ? (wheelInertia + (gripping ? rig.mass * radius * radius : 0.0f)) / (run.ratio * run.ratio)
                : 0.0f;
        const float step = dt / static_cast<float>(kEngineSubsteps);
        float gearSpeed = gearboxOmega;
        for (int i = 0; i < kEngineSubsteps; ++i) {
            float pedal = 0.0f;
            const float at = omega_to_rpm(omega);
            const float torque = engine_at(at, pedal);
            const float clutch =
                clutch_torque(omega, gearSpeed, engineInertia, gearboxInertia, v.clutchTorque, engagement, step);
            float next = omega + (torque - clutch) / engineInertia * step;
            // The idle governor brings the engine up to idle, never past it: at rest the clutch must stay open.
            if (pedals.throttle <= 0.001f && at < idle && next > rpm_to_omega(idle)) next = rpm_to_omega(idle);
            omega = std::max(next, 0.0f);
            if (gearboxInertia > 0.0f) gearSpeed += clutch / gearboxInertia * step;
            gearboxTorque += clutch / static_cast<float>(kEngineSubsteps);
        }
        if (gear.timer > 0.0f) {
            // Rev matching: the engine is brought to the speed of the gear coming in, so the clutch closes on it softly.
            const float road = radius > 0.0f ? std::fabs(speed / radius * gear_ratio(box, gear.target)) : 0.0f;
            const float goal = std::max(road, rpm_to_omega(idle));
            omega = rpm_to_omega(rpm);
            omega += (goal - omega) * std::min(dt / std::max(gear.timer, dt), 1.0f);
        }
        rpm = omega_to_rpm(omega);
    }
    const float limit = std::max(finite_or_zero(v.maxRpm), 0.0f) * 1.1f;
    v.rpm = limit > 0.0f ? std::min(rpm, limit) : rpm;
    v.clutchEngagement = engagement;
    v.speed = speed;

    // Steering
    const float steerLimit = steering_limit(v.maxSteerAngle, v.highSpeedSteerAngle, v.steerFadeSpeed, std::fabs(speed));
    v.steerInput = keys_ramp(v.steerInput, signed_unit(v.steer), v.steerRise, v.steerFall, dt);
    v.steeringAngle = steering_step(v.steeringAngle, v.steerInput * steerLimit, v.steerRate, dt);
    const float road = aided_angle(read, rig, v, speed, dot(velocity, rig.x));
    v.steerAssistActive = std::fabs(road - v.steeringAngle) > 0.05f;
    for (Mounted& m : rig.wheels) {
        const Wheel& w = *read.get<Wheel>(m.wheel);
        m.angle = m.slot.steered ? ackermann_angle(road, rig.wheelbase, m.centre.x, rig.turnZ - m.centre.z, v.ackermann)
                                 : 0.0f;
        m.angle += toe_angle(w.toe, m.slot.side);
    }

    // Torque goes half to each side; the differential of an axle with a wheel on each side ties the two in the solver.
    std::vector<float> torque(rig.wheels.size(), 0.0f);
    std::vector<std::pair<Entity, float>> locks(rig.wheels.size());  // by wheel: the one tied to it, and how hard
    for (std::size_t axle = 0; axle < drive.axleShare.size(); ++axle) {
        if (drive.axleWheels[axle] == 0) continue;
        const float axleTorque = gearboxTorque * run.ratio * drive.axleShare[axle];
        int left = -1, right = -1;
        for (std::size_t i = 0; i < rig.wheels.size(); ++i) {
            const Mounted& m = rig.wheels[i];
            if (!m.active || !m.slot.driven || m.slot.axle != static_cast<int>(axle)) continue;
            torque[i] = axleTorque / static_cast<float>(drive.axleWheels[axle]);
            if (m.slot.side < 0) left = static_cast<int>(i);
            if (m.slot.side > 0) right = static_cast<int>(i);
        }
        if (drive.axleWheels[axle] != 2 || left < 0 || right < 0) continue;
        const bool front = axle == 0;
        const DifferentialKind kind = front ? v.frontDifferential : v.rearDifferential;
        if (kind == DifferentialKind::Open) continue;
        const float most = kind == DifferentialKind::Locked
                               ? 1e9f
                               : std::max(front ? v.frontDiffPreload : v.rearDiffPreload, 0.0f) +
                                     unit01(front ? v.frontDiffLock : v.rearDiffLock) * std::fabs(axleTorque);
        locks[static_cast<std::size_t>(left)] = {rig.wheels[static_cast<std::size_t>(right)].wheel, most};
    }

    // One constraint per wheel.
    run.tyreLoose.assign(rig.wheels.size(), 1.0f);
    int carrying = 0;
    for (const Mounted& m : rig.wheels) carrying += m.active ? 1 : 0;
    for (std::size_t i = 0; i < rig.wheels.size(); ++i) {
        Mounted& m = rig.wheels[i];
        const Wheel& w = *read.get<Wheel>(m.wheel);
        const TyreCurve& tyre = tyre_of(m.wheel, w);
        run.tyreLoose[i] = tyre.looseGrip;
        if (!m.active) continue;
        const float rad = radians(m.angle);
        WheelConstraint c;
        c.wheel = m.wheel;
        c.chassis = e;
        c.anchor = {m.centre.x, m.centre.y + m.travel - m.suspension.sag, m.centre.z};
        c.up = {0, 1, 0};
        c.forward = {det::sin(rad), 0.0f, -det::cos(rad)};
        m.constraint = wheels.size();
        m.forward = c.forward;
        c.restLength = m.travel;
        c.radius = m.radius;
        c.cast = w.cast;
        c.suspension = m.suspension;
        for (const Mounted& other : rig.wheels) {
            if (!other.active || other.slot.axle != m.slot.axle || m.slot.side == 0 || other.slot.side != -m.slot.side)
                continue;
            c.antiRollPartner = other.wheel;
            c.antiRollStiffness = 0.5f * (w.antiRoll + read.get<Wheel>(other.wheel)->antiRoll);
            break;
        }
        c.driveTorque = m.slot.driven ? torque[i] : 0.0f;
        c.lockPartner = locks[i].first;
        c.lockTorque = locks[i].second;
        const float depth = unit01(w.waterDepth / m.radius);
        c.brakeTorque = pedals.brake * std::max(w.brakeTorque, 0.0f) +
                        (m.slot.handbrake ? handbrake * std::max(w.handbrakeTorque, 0.0f) : 0.0f) +
                        std::max(finite_or_zero(w.surfaceRolling), 0.0f) * m.cornerMass * kVehicleGravity * m.radius;
        c.inertia = std::max(finite_or_zero(w.inertia), 0.001f);
        if (run.locked && m.slot.driven) {
            const std::size_t axle = static_cast<std::size_t>(m.slot.axle);
            c.inertia += engineInertia * run.ratio * run.ratio * drive.axleShare[axle] /
                         static_cast<float>(drive.axleWheels[axle]);
        }
        c.angularSpeed = finite_or_zero(w.angularSpeed);
        c.tyre = tyre;
        const float peak = tyre_curve_peak(tyre.longitudinal);
        const bool held = m.slot.handbrake && handbrake > 0.0f;  // the handbrake is there to lock
        c.antiLockSlip = held || pedals.brake <= 0.0f ? 0.0f : assist_slip_limit(peak, v.abs);
        c.tractionSlip = assist_slip_limit(peak, v.tractionControl);
        c.nominalLoad = m.cornerMass * kVehicleGravity;
        c.grip = std::max(finite_or_zero(w.surfaceGrip), 0.0f) * std::max(finite_or_zero(w.tyreGrip), 0.0f) *
                 (1.0f - kWaterGripLoss * depth);
        wheels.push_back(std::move(c));

        // Water holds back what wades through it.
        if (w.waterDepth > 0.0f && pace > kWaterRestSpeed) {
            const float area = m.width * std::min(w.waterDepth, 2.0f * m.radius);
            const float most = 0.25f * rig.mass / static_cast<float>(carrying) * pace / dt;
            const float force = std::min(kWaterDrag * area * pace * pace, most);
            context.physics.apply_force_at_point(world, e, velocity * (-force / pace), rig.to_world(m.centre));
        }
    }

    // Air
    if (pace > kAeroRestSpeed) {
        const float drag = aero_drag(v.dragArea, pace);
        if (drag > 0.0f) context.physics.apply_force(world, e, velocity * (-drag / pace));
        const Downforce down = aero_downforce(v.downforceArea, v.downforceBalance, std::fabs(speed));
        if (down.front > 0.0f || down.rear > 0.0f) {
            Vec3 front{}, rear{};
            int fronts = 0, rears = 0;
            for (const Mounted& m : rig.wheels) {
                if (m.slot.axle == 0) front = front + m.centre, ++fronts;
                if (m.slot.axle == rig.axles - 1) rear = rear + m.centre, ++rears;
            }
            if (fronts > 0)
                context.physics.apply_force_at_point(world, e, rig.y * -down.front,
                                                     rig.to_world(front * (1.0f / static_cast<float>(fronts))));
            if (rears > 0)
                context.physics.apply_force_at_point(world, e, rig.y * -down.rear,
                                                     rig.to_world(rear * (1.0f / static_cast<float>(rears))));
        }
    }
}

// Puts a wheel's model where its wheel is: compressed, steered and turned.
void place_visual(World& world, Entity chassis, const Rig& rig, const Mounted& m, Entity visual, float spin,
                  float compression) {
    const World& read = world;
    if (visual.is_null() || visual == chassis || visual == m.wheel || !read.alive(visual) ||
        !read.get<Transform>(visual))
        return;
    const Vec3 centre = {m.centre.x, m.centre.y + compression - m.suspension.sag, m.centre.z};
    Mat4 parent = Mat4::identity();
    Quat turned;
    bool plain = true, under = false;
    for (Entity p = read.parent(visual); !p.is_null(); p = read.parent(p)) {
        if (p == chassis) {
            under = true;
            break;
        }
        if (const Transform* t = read.get<Transform>(p)) {
            parent = local_of(read, p) * parent;
            if (t->rotation != Vec3{}) {
                turned = Quat::from_euler_deg(t->rotation) * turned;
                plain = false;
            }
        }
    }
    if (!under) return;  // a model kept elsewhere is moved by its own scripts
    const Vec3 inChassis = {centre.x / std::max(rig.scale.x, 1e-6f), centre.y / std::max(rig.scale.y, 1e-6f),
                            centre.z / std::max(rig.scale.z, 1e-6f)};
    const Vec3 position = parent.inverse().transform_point(inChassis);
    // Forward rolling turns the top of the wheel towards -Z; steering right turns its front towards +X.
    Vec3 rotation = {-spin, -m.angle, 0.0f};
    if (!plain) rotation = (turned.conjugate() * Quat::from_euler_deg(rotation)).to_euler_deg();
    const Transform& now = *read.get<Transform>(visual);
    if (now.position == position && now.rotation == rotation) return;
    Transform& t = *world.get<Transform>(visual);
    t.position = position;
    t.rotation = rotation;
}

void WheeledFamily::after_step(const VehicleContext& context) {
    World& world = context.world;
    const World& read = world;
    std::unordered_map<std::uint64_t, const WheelState*> states;
    for (const WheelState& s : context.physics.wheel_states()) states.emplace(s.wheel.bits(), &s);
    bool anyWater = false;
    world.each<Water>([&](Entity, Water&) { anyWater = true; });
    for (Run& run : runs_) {
        const Entity e = run.chassis;
        if (!read.alive(e) || !read.get<Vehicle>(e)) continue;
        Rig& rig = run.rig;
        set_pose(read, e, rig);
        int grounded = 0;
        bool antiLock = false, traction = false;
        for (std::size_t i = 0; i < rig.wheels.size(); ++i) {
            Mounted& m = rig.wheels[i];
            if (!read.alive(m.wheel) || !read.get<Wheel>(m.wheel)) continue;
            if (m.active && m.constraint < context.wheels.size() && context.wheels[m.constraint].wheel == m.wheel)
                if (const Vec3 f = context.wheels[m.constraint].forward; f != m.forward)
                    m.angle = degrees(det::atan2(f.x, -f.z));
            const auto found = states.find(m.wheel.bits());
            const WheelState* s = m.active && found != states.end() ? found->second : nullptr;
            Wheel& w = *world.get<Wheel>(m.wheel);
            w.grounded = s && s->grounded;
            antiLock = antiLock || (w.grounded && s->antiLock);
            traction = traction || (w.grounded && s->traction);
            w.compression = s ? s->compression : m.suspension.sag;
            w.load = s ? s->load : 0.0f;
            w.slipRatio = s ? s->slipRatio : 0.0f;
            w.slipAngle = s ? s->slipAngle : 0.0f;
            w.angularSpeed = s ? s->angularSpeed : 0.0f;
            w.steeringAngle = m.angle;
            float spin = std::fmod(finite_or_zero(w.spinAngle) + degrees(w.angularSpeed) * context.dt, 360.0f);
            if (spin < 0.0f) spin += 360.0f;
            w.spinAngle = spin < 360.0f ? spin : 0.0f;
            if (w.grounded) {
                ++grounded;
                const GroundSample ground = vehicle_ground_at(read, context.surfaces, s->ground, s->point);
                w.surface = ground.name;
                w.surfaceGrip = surface_grip(ground.grip, ground.loose, run.tyreLoose[i]);
                w.surfaceRolling = ground.rolling;
            } else {
                w.surface.clear();
            }
            w.waterDepth = 0.0f;
            if (anyWater && s) {
                Vec3 bottom = rig.to_world({m.centre.x, m.centre.y + w.compression - m.suspension.sag, m.centre.z});
                bottom.y -= m.radius;
                if (const auto sample = water_sample_at(read, bottom, &context.water))
                    w.waterDepth = clamp(finite_or_zero(sample->height - bottom.y), 0.0f, 2.0f * m.radius);
            }
            if (m.active) place_visual(world, e, rig, m, w.visual, w.spinAngle, w.compression);
        }

        Vehicle& v = *world.get<Vehicle>(e);
        const Vec3 velocity = read.get<RigidBody3D>(e) ? read.get<RigidBody3D>(e)->velocity : Vec3{};
        v.speed = finite_or_zero(dot(velocity, rig.z * -1.0f));
        v.absActive = antiLock;
        v.tractionActive = traction;
        if (run.locked) {
            const Drive drive = drive_of(rig, v);
            const float rpm = omega_to_rpm(drive_omega(read, rig, drive) * run.ratio);
            const float limit = std::max(finite_or_zero(v.maxRpm), 0.0f) * 1.1f;
            v.rpm = clamp(rpm, 0.0f, limit > 0.0f ? limit : std::max(rpm, 0.0f));
        }
        const bool asleep = context.physics.sleeping3d(e);
        // Leaving the ground and coming back.
        if (grounded == 0 && !asleep) {
            v.airTime = std::min(v.airTime + context.dt, kMaxStateTime);
        } else {
            if (grounded > 0 && v.airTime >= kMinAirTime)
                world.events().game.push_back(
                    GameEvent{"vehicle.landed",
                              Json::object({{"id", read.id_of(e)},
                                            {"airTime", std::round(v.airTime * 1000.0f) / 1000.0f},
                                            {"impact", std::round(std::max(run.fall, 0.0f) * 100.0f) / 100.0f}}),
                              e});
            v.airTime = 0.0f;
        }
        // Lying on its side or roof.
        if (rig.y.y < kUpsetUp && length(velocity) < kUpsetSpeed) {
            const float was = v.upsetTime;
            v.upsetTime = std::min(was + context.dt, kMaxStateTime);
            if (was < kUpsetTime && v.upsetTime >= kUpsetTime)
                world.events().game.push_back(GameEvent{"vehicle.upset", Json::object({{"id", read.id_of(e)}}), e});
        } else {
            v.upsetTime = 0.0f;
        }
    }
}

bool WheeledFamily::describe(const World& world, const Physics& physics, Entity e, Json& out) const {
    const Vehicle* v = world.get<Vehicle>(e);
    if (!v || v->kind != VehicleKind::Wheeled) return false;
    const auto round3 = [](float x) { return std::round(static_cast<double>(x) * 1000.0) / 1000.0; };
    out["speed"] = round3(v->speed);
    out["speedKmh"] = round3(v->speed * 3.6f);
    out["rpm"] = std::round(static_cast<double>(v->rpm));
    out["gear"] = v->currentGear;
    out["requestedGear"] = v->gear;
    out["clutchEngagement"] = round3(v->clutchEngagement);
    out["steeringAngle"] = round3(v->steeringAngle);
    out["inputs"] = Json::object({{"throttle", round3(v->throttle)},
                                  {"brake", round3(v->brake)},
                                  {"steer", round3(v->steer)},
                                  {"handbrake", round3(v->handbrake)},
                                  {"clutch", round3(v->clutch)}});
    if (v->inputActions.is_object() && !v->inputActions.empty()) out["inputActions"] = v->inputActions;
    const bool asleep = physics.sleeping3d(e);
    out["sleeping"] = asleep;

    const bool engineless = vehicle_torque_curve(*v).empty();
    Json why = Json::array();
    const RigidBody3D* body = world.get<RigidBody3D>(e);
    if (!world.active_in_hierarchy(e)) why.push_back("the entity is inactive");
    if (!body)
        why.push_back("the entity has no RigidBody3D: add a dynamic one with the vehicle's mass");
    else if (body->type != BodyType::Dynamic)
        why.push_back("RigidBody3D.type is not \"dynamic\"");
    if (body) out["mass"] = round3(body->mass);

    Rig rig;
    Json list = Json::array();
    int driven = 0, drivenOn = 0, enabled = 0, grounded = 0;
    if (!build_rig(world, e, *v, 0.0f, rig)) {
        why.push_back("no Wheel under the vehicle: each wheel is a child entity with a Wheel");
    } else {
        for (const Mounted& m : rig.wheels) {
            const Wheel& w = *world.get<Wheel>(m.wheel);
            if (m.active) ++enabled;
            if (m.active && w.grounded) ++grounded;
            if (m.active && m.slot.driven) {
                ++driven;
                if (w.grounded) ++drivenOn;
            }
            list.push_back(Json::object({{"id", world.id_of(m.wheel)},
                                         {"enabled", m.active},
                                         {"axle", m.slot.axle},
                                         {"steered", m.slot.steered},
                                         {"driven", m.slot.driven},
                                         {"handbrake", m.slot.handbrake},
                                         {"grounded", w.grounded},
                                         {"surface", w.surface},
                                         {"compression", round3(w.compression)},
                                         {"load", std::round(static_cast<double>(w.load))},
                                         {"slipRatio", round3(w.slipRatio)},
                                         {"slipAngle", round3(w.slipAngle)},
                                         {"steeringAngle", round3(w.steeringAngle)}}));
        }
        if (enabled == 0)
            why.push_back("every wheel is disabled (Wheel.enabled or an inactive entity)");
        else if (enabled < static_cast<int>(rig.wheels.size()))
            why.push_back(std::to_string(static_cast<int>(rig.wheels.size()) - enabled) + " wheel(s) are disabled");
        if (enabled > 0 && driven == 0 && !engineless)
            why.push_back("no driven wheel: check Vehicle.drive and Wheel.driven");
        else if (driven > 0 && drivenOn == 0)
            why.push_back(grounded == 0
                              ? "no wheel touches the ground (is there a collider under it, and did the game step?)"
                              : "no driven wheel touches the ground");
    }
    out["wheels"] = std::move(list);
    out["grounded"] = grounded;

    if (engineless) {
        // Nothing about the gearbox or the throttle: a trailer has neither.
        why.push_back("Vehicle.torqueCurve is empty: it has no engine. A trailer moves when what it is coupled to does "
                      "(vehicle.hitch; coupledTo and follows say to what); a car needs a curve (vehicle.apply_preset)");
        if (unit01(v->brake) > 0.001f) why.push_back("the brake is pressed");
        if (unit01(v->handbrake) > 0.001f) why.push_back("the handbrake is on");
        if (asleep) why.push_back("asleep, as a parked vehicle is: what pulls it wakes it");
        out["moving"] = std::fabs(v->speed) > 0.1f;
        out["why"] = std::fabs(v->speed) > 0.1f ? Json::array() : std::move(why);
        return true;
    }
    if (vehicle_gear_ratios(*v).empty()) why.push_back("Vehicle.gears is empty: no gear turns the wheels forwards");
    if (std::fabs(finite_or_zero(v->finalDrive)) <= 0.0f)
        why.push_back("Vehicle.finalDrive is 0: the engine does not reach the wheels");
    if (v->currentGear < 0 && std::fabs(finite_or_zero(v->reverseRatio)) <= 0.0f)
        why.push_back("Vehicle.reverseRatio is 0: there is no reverse");
    if (finite_or_zero(v->clutchTorque) <= 0.0f) why.push_back("Vehicle.clutchTorque is 0: the clutch carries nothing");
    const float throttle = unit01(v->throttle), brake = unit01(v->brake);
    const bool reversing = v->currentGear < 0 && v->gear > 0;  // the brake pedal drives
    if (v->gear == 0) why.push_back("Vehicle.gear is 0 (neutral)");
    if ((reversing ? brake : throttle) <= 0.001f)
        why.push_back("no throttle: set Vehicle.throttle (vehicle.set) or name its action in Vehicle.inputActions");
    if ((reversing ? throttle : brake) > 0.001f) why.push_back("the brake is pressed");
    if (unit01(v->handbrake) > 0.001f) why.push_back("the handbrake is on");
    if (unit01(v->clutch) >= 0.999f) why.push_back("the clutch pedal is pressed");
    if (asleep) why.push_back("asleep, as a parked vehicle is: the throttle, the brake or the steering wakes it");
    out["moving"] = std::fabs(v->speed) > 0.1f;
    out["why"] = std::fabs(v->speed) > 0.1f ? Json::array() : std::move(why);
    return true;
}

}  // namespace

std::unique_ptr<VehicleFamily> make_wheeled_vehicle_family() { return std::make_unique<WheeledFamily>(); }

bool wheeled_vehicle_layout(const World& world, Entity chassis, float dt, VehicleLayout& out) {
    const Vehicle* vehicle = world.alive(chassis) ? world.get<Vehicle>(chassis) : nullptr;
    Rig rig;
    if (!vehicle || vehicle->kind != VehicleKind::Wheeled || !build_rig(world, chassis, *vehicle, dt, rig))
        return false;
    out = {rig.origin, rig.x, rig.y, rig.z, rig.com, rig.mass, rig.turnZ, rig.wheelbase, {}};
    out.wheels.reserve(rig.wheels.size());
    for (const Mounted& m : rig.wheels) {
        const Wheel& w = *world.get<Wheel>(m.wheel);
        out.wheels.push_back({m.wheel, m.centre, m.slot, m.radius, m.width, m.travel, m.suspension.bumpStop,
                              m.suspension.sag, m.cornerMass, w.steeringAngle, m.active});
    }
    return true;
}

}  // namespace fa
