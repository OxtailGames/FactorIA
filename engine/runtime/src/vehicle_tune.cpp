// The checks and the test drives of fa/runtime/vehicle_tune.h.
#include "fa/runtime/vehicle_tune.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <memory>
#include <optional>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/det_math.h"
#include "fa/physics/physics.h"
#include "fa/platform/input.h"
#include "fa/runtime/vehicle.h"
#include "fa/runtime/vehicle_telemetry.h"
#include "fa/scene/aircraft.h"
#include "fa/scene/components.h"
#include "fa/scene/tracks.h"
#include "fa/scene/vehicle.h"
#include "fa/scene/water.h"

namespace fa {
namespace {

constexpr float kHundred = 100.0f / 3.6f;  // m/s
constexpr float kRoadSize = 12000.0f;      // m: more than a test drive covers
constexpr int kSettleSteps = 120;
constexpr float kAccelSeconds = 45.0f;
constexpr float kBrakeSeconds = 20.0f;
constexpr float kCircleSeconds = 40.0f;
constexpr float kCircleSteer = 0.4f;
constexpr float kCircleRamp = 0.8f;   // m/s of target speed gained each second
constexpr float kCircleStart = 3.0f;  // m/s
constexpr float kCircleMost = 40.0f;  // m/s
// The two ends' slip angles at the limit: they differ by more than kBalanceAngle degrees before the car is not neutral.
// A road car is set up to push a little, so understeer is a problem only when the front slips twice what the rear does,
// and oversteer only when the car spins or the difference is kOversteerAngle.
constexpr float kBalanceAngle = 2.0f;
constexpr float kUndersteerRatio = 2.0f;
constexpr float kOversteerAngle = 4.0f;
// The top gear sets the top speed when the limiter comes before this share of the speed the power would reach: a note,
// and a problem below the lower share in a gearbox with more than one gear (a kart is geared so on purpose).
constexpr float kGearingNote = 0.9f;
constexpr float kGearingProblem = 0.7f;

double rounded(double v, int decimals) {
    if (!std::isfinite(v)) return 0.0;
    double scale = 1.0;  // no std::pow: a reported value is the same on every platform
    for (int i = 0; i < decimals; ++i) scale *= 10.0;
    const double r = std::round(v * scale) / scale;
    return r == 0.0 ? 0.0 : r;
}

struct Report {
    Json findings = Json::array();
    Json notes = Json::array();
    bool ok = true;

    // One finding per code and entity (the first one said stands); "setup" collects what the scene checks say, each once.
    void add(bool problem, const char* code, const std::string& entity, const std::string& field,
             const std::string& message) {
        for (const Json& f : findings)
            if (f.value("code", "") == code && f.value("entity", "") == entity &&
                (std::string(code) != "setup" || f.value("message", "") == message))
                return;
        if (problem) ok = false;
        findings.push_back(Json::object({{"severity", problem ? "problem" : "note"},
                                         {"code", code},
                                         {"entity", entity},
                                         {"field", field},
                                         {"message", message}}));
    }
};

// What a copy of the vehicle needs: its components, and each wheel's where it hangs.
struct Specimen {
    std::string id;
    Vehicle vehicle;
    RigidBody3D body;
    Collider3D collider;
    Vec3 scale{1, 1, 1};
    Vec3 gravity{0, -kVehicleGravity, 0};
    std::optional<Tracks> tracks;
    struct Part {
        std::string id;
        Wheel wheel;
        Vec3 local;  // in the chassis' axes, before its scale
    };
    std::vector<Part> wheels;
    float rest = 0.0f;  // the chassis' height over the road with its wheels resting on it
};

// The drives of one copy on a flat road.
struct Rig3D {
    World world;
    Physics physics;
    Input input;
    VehicleSystem vehicles;
    WaterCache water;
    const Json& surfaces;
    float dt;
    Entity car = kNullEntity;
    std::vector<Entity> wheels;

    Rig3D(const Specimen& s, const Json& surfaceSection, const VehicleTuneSettings& settings)
        : surfaces(surfaceSection), dt(settings.step) {
        PhysicsSettings ps;
        ps.pixelsPerMeter = settings.pixelsPerMeter;
        physics.init(ps);
        world.settings().gravity3D = s.gravity;
        const Entity road = world.create("road", "tune_road");
        world.add<Transform>(road).position = {0.0f, -0.5f, 0.0f};
        world.add<Collider3D>(road).size = {kRoadSize, 1.0f, kRoadSize};

        car = world.create(s.id, s.id);
        Transform& t = world.add<Transform>(car);
        t.position = {0.0f, s.rest, 0.0f};
        t.scale = s.scale;
        world.add<Collider3D>(car) = s.collider;
        world.add<RigidBody3D>(car) = s.body;
        world.add<Vehicle>(car) = s.vehicle;
        if (s.tracks) world.add<Tracks>(car) = *s.tracks;
        for (const Specimen::Part& part : s.wheels) {
            const Entity e = world.create(part.id, part.id);
            world.add<Transform>(e).position = part.local;
            world.add<Wheel>(e) = part.wheel;
            world.set_parent(e, car);
            wheels.push_back(e);
        }
    }

    Vehicle& drive() { return *world.get<Vehicle>(car); }

    void step() {
        vehicles.before_step(world, physics, input, surfaces, water, static_cast<double>(dt));
        physics.step(world, dt);
        vehicles.after_step(world, physics, input, water, static_cast<double>(dt));
        world.events().game.clear();
    }

    Vec3 axis(Vec3 local) const {
        const Mat4 m = world.world_matrix(car);
        return normalize(m.transform_point(local) - m.transform_point({0, 0, 0}));
    }
    Vec3 velocity() const { return world.get<RigidBody3D>(car)->velocity; }
    const Wheel& wheel(std::size_t i) const { return *world.get<Wheel>(wheels[i]); }
    bool finite() const {
        const Vec3 p = world.world_position(car);
        return std::isfinite(p.x) && std::isfinite(p.y) && std::isfinite(p.z);
    }
};

// Seconds each wheel spent pressed into its bump stop, in the air, locked and spinning.
struct WheelTimes {
    std::vector<float> bottomed, air, locked, spin;

    explicit WheelTimes(std::size_t n) : bottomed(n), air(n), locked(n), spin(n) {}

    void add(const Rig3D& rig, const VehicleLayout& layout) {
        const float speed = rig.world.get<Vehicle>(rig.car)->speed;
        for (std::size_t i = 0; i < layout.wheels.size(); ++i) {
            const Wheel& w = rig.wheel(i);
            const VehicleWheelLayout& l = layout.wheels[i];
            if (!l.active) continue;
            if (!w.grounded) {
                air[i] += rig.dt;
                continue;
            }
            const float stop = l.bumpStop > 0.0f ? l.travel - l.bumpStop : l.travel * 0.98f;
            if (w.compression >= stop) bottomed[i] += rig.dt;
            if (std::fabs(speed) < 2.0f) continue;
            if (speed > 0.0f && w.slipRatio < -0.9f) locked[i] += rig.dt;
            if (speed * w.slipRatio > 0.0f && std::fabs(w.slipRatio) > 0.2f) spin[i] += rig.dt;
        }
    }
};

struct Balance {
    float latG = 0.0f;
    float front = 0.0f;  // mean slip angle of the front axle's wheels, degrees
    float rear = 0.0f;
};

// Every wheel on the middle line: a two-wheeler, which holds itself up by leaning.
bool single_track(const VehicleLayout& layout) {
    for (const VehicleWheelLayout& w : layout.wheels)
        if (w.active && w.slot.side != 0) return false;
    return true;
}

int rear_axle(const VehicleLayout& layout) {
    int last = 0;
    for (const VehicleWheelLayout& w : layout.wheels)
        if (w.active) last = std::max(last, w.slot.axle);
    return last;
}

void check_static(Report& report, const World& world, Entity e, const Specimen& s, const VehicleLayout& layout,
                  const Json& surfaces, float dt) {
    const Vehicle& v = s.vehicle;
    std::vector<std::string> mine{s.id};
    for (const Specimen::Part& part : s.wheels) mine.push_back(part.id);
    for (const VehicleSceneProblem& p : vehicle_scene_problems(world, surface_table(surfaces), dt)) {
        if (std::find(mine.begin(), mine.end(), p.entity) == mine.end()) continue;
        if (p.message.find("too stiff") != std::string::npos) continue;  // said below, with its field
        const bool tipping = p.message.find("rolls over") != std::string::npos;
        report.add(p.error, tipping ? "high_centre_of_mass" : "setup", p.entity,
                   tipping ? "RigidBody3D.centerOfMass" : "", p.message + ". " + p.hint);
    }
    for (std::size_t i = 0; i < layout.wheels.size(); ++i) {
        const Wheel& w = s.wheels[i].wheel;
        const VehicleWheelLayout& l = layout.wheels[i];
        if (!l.active) continue;
        if (suspension_step_ratio(w.suspensionFrequency, dt) > kSuspensionStepLimit)
            report.add(
                true, "spring_unstable", s.wheels[i].id, "Wheel.suspensionFrequency",
                std::format("The spring is too stiff for the physics step and would shake itself apart: {} Hz at "
                            "{} steps a second. Keep it under {} Hz or raise physics.fixedHz.",
                            rounded(w.suspensionFrequency, 2), std::lround(1.0f / dt),
                            rounded(suspension_max_frequency(dt), 1)));
        const float usable = l.travel - l.bumpStop;
        if (l.sag >= usable)
            report.add(true, "bottoms_out_at_rest", s.wheels[i].id, "Wheel.suspensionFrequency",
                       std::format("The car's own weight compresses this spring {} m of the {} m before the bump stop: "
                                   "it rests on the stop. Raise Wheel.suspensionFrequency (stiffer) or "
                                   "Wheel.suspensionTravel.",
                                   rounded(l.sag, 3), rounded(usable, 3)));
        else if (l.sag > 0.7f * usable)
            report.add(false, "little_bump_travel", s.wheels[i].id, "Wheel.suspensionTravel",
                       std::format("Standing still, {} of {} m of travel before the bump stop is used: a bump or hard "
                                   "braking bottoms it. Raise Wheel.suspensionTravel or suspensionFrequency.",
                                   rounded(l.sag, 3), rounded(usable, 3)));
        if (l.sag < 0.02f && l.sag > 0.0f)
            report.add(false, "little_droop", s.wheels[i].id, "Wheel.suspensionFrequency",
                       std::format("The wheel can only drop {} m below where it rests, so it leaves the ground over "
                                   "small dips. Lower Wheel.suspensionFrequency (softer).",
                                   rounded(l.sag, 3)));
    }
    bool driven = false;
    for (const VehicleWheelLayout& l : layout.wheels) driven = driven || (l.active && l.slot.driven);
    if (!driven)
        report.add(true, "no_driven_wheel", s.id, "Vehicle.drive",
                   "No wheel is driven: set Vehicle.drive, or Wheel.driven on the wheels that pull.");
    if (vehicle_torque_curve(v).empty())
        report.add(false, "no_engine", s.id, "Vehicle.torqueCurve",
                   "There is no engine (Vehicle.torqueCurve is empty): right for a trailer, not for a car.");
    if (v.transmission == Transmission::Automatic) {
        if (v.shiftUpRpm >= v.maxRpm && vehicle_gear_ratios(v).size() > 1)
            report.add(true, "never_shifts_up", s.id, "Vehicle.shiftUpRpm",
                       std::format("The automatic shifts up above {} rpm, which the limiter ({} rpm) never lets the "
                                   "engine pass: it stays in first. Set shiftUpRpm below maxRpm.",
                                   std::lround(v.shiftUpRpm), std::lround(v.maxRpm)));
        if (v.shiftDownRpm >= v.shiftUpRpm)
            report.add(true, "shift_points_crossed", s.id, "Vehicle.shiftDownRpm",
                       "Vehicle.shiftDownRpm is not below shiftUpRpm, so the gearbox hunts: lower it.");
    }
}

// Whether the top gear reaches the limiter before the air stops the car: then the gearing sets the top speed.
void check_gearing(Report& report, const Specimen& s, const VehicleLayout& layout, Json& measured) {
    const Vehicle& v = s.vehicle;
    const std::vector<Vec2> curve = vehicle_torque_curve(v);
    const std::vector<float> gears = vehicle_gear_ratios(v);
    if (curve.empty() || gears.empty()) return;
    float radius = 0.0f;
    int driven = 0;
    for (const VehicleWheelLayout& l : layout.wheels)
        if (l.active && l.slot.driven) radius += l.radius, ++driven;
    if (driven == 0) return;
    radius /= static_cast<float>(driven);
    const float ratio = std::fabs(gears.back() * v.finalDrive);
    if (!(ratio > 0.0f) || !(v.maxRpm > 0.0f)) return;
    const float geared = rpm_to_omega(v.maxRpm) / ratio * radius;
    float power = 0.0f;  // W, the most the engine gives under the limiter
    for (int i = 1; i <= 200; ++i) {
        const float rpm = v.maxRpm * static_cast<float>(i) / 201.0f;
        power = std::max(power, vehicle_curve_at(curve, rpm) * rpm_to_omega(rpm));
    }
    // The speed at which drag and rolling resistance take all of that power.
    float low = 0.0f, high = 300.0f;
    for (int i = 0; i < 40; ++i) {
        const float mid = 0.5f * (low + high);
        const float needed = (aero_drag(v.dragArea, mid) + 0.012f * layout.mass * kVehicleGravity) * mid;
        (needed > power ? high : low) = mid;
    }
    measured["gearedTopSpeedKmh"] = rounded(geared * 3.6f, 0);
    if (geared < kGearingNote * low)
        report.add(
            gears.size() > 1 && geared < kGearingProblem * low, "gearing_limits_top_speed", s.id, "Vehicle.finalDrive",
            std::format("The top speed is limited by the gearing: the engine reaches the limiter in top gear at "
                        "{} km/h while it has the power for about {} km/h. Lower Vehicle.finalDrive to about {} "
                        "or add a taller gear.",
                        std::lround(geared * 3.6f), std::lround(low * 3.6f), rounded(v.finalDrive * geared / low, 2)));
}

struct Accel {
    float top = 0.0f;     // m/s
    float to100 = -1.0f;  // s
    float rpmAtTop = 0.0f;
    int gearAtTop = 0;
};

void check_rest(Report& report, const Specimen& s, const Json& surfaces, const VehicleTuneSettings& settings,
                const VehicleLayout& layout, Json& measured) {
    Rig3D rig(s, surfaces, settings);
    rig.drive().brake = 1.0f;
    for (int i = 0; i < kSettleSteps; ++i) rig.step();
    Json wheels = Json::array();
    for (std::size_t i = 0; i < rig.wheels.size(); ++i) {
        const Wheel& w = rig.wheel(i);
        const VehicleWheelLayout& l = layout.wheels[i];
        wheels.push_back(Json::object({{"id", s.wheels[i].id},
                                       {"grounded", w.grounded},
                                       {"compression", rounded(w.compression, 3)},
                                       {"travel", rounded(l.travel, 3)},
                                       {"load", std::lround(w.load)}}));
        if (l.active && !w.grounded)
            report.add(true, "wheel_off_ground", s.wheels[i].id, "Wheel.suspensionTravel",
                       "Standing on a flat road this wheel does not touch it: check where the wheel entity is, or "
                       "whether the Collider3D rests on the road (raise Collider3D.offset or make it smaller).");
    }
    measured["rest"] = Json::object({{"wheels", std::move(wheels)}});
    if (rig.axis({0, 1, 0}).y < 0.7f)
        report.add(true, "tips_over_at_rest", s.id, "RigidBody3D.centerOfMass",
                   "It does not stay on its wheels standing still: check the centre of mass and the wheel positions.");
}

Accel check_acceleration(Report& report, const Specimen& s, const Json& surfaces, const VehicleTuneSettings& settings,
                         const VehicleLayout& layout) {
    Rig3D rig(s, surfaces, settings);
    for (int i = 0; i < kSettleSteps / 2; ++i) rig.step();
    rig.drive().throttle = 1.0f;
    WheelTimes times(layout.wheels.size());
    Accel out;
    const int steps = static_cast<int>(kAccelSeconds / rig.dt);
    const int window = static_cast<int>(3.0f / rig.dt);
    float before = 0.0f;
    for (int i = 0; i < steps && rig.finite(); ++i) {
        rig.step();
        const Vehicle& v = rig.drive();
        times.add(rig, layout);
        if (out.to100 < 0.0f && v.speed >= kHundred) out.to100 = static_cast<float>(i + 1) * rig.dt;
        if (v.speed > out.top) {
            out.top = v.speed;
            out.rpmAtTop = v.rpm;
            out.gearAtTop = v.currentGear;
        }
        if (i > 0 && i % window == 0) {
            if (out.top - before < 0.15f) break;  // it gains no more
            before = out.top;
        }
    }
    float spinning = 0.0f, wheelie = 0.0f, bottomed = 0.0f;
    std::size_t bottomedAt = 0;
    for (std::size_t i = 0; i < layout.wheels.size(); ++i) {
        spinning = std::max(spinning, times.spin[i]);
        if (layout.wheels[i].slot.axle == 0) wheelie = std::max(wheelie, times.air[i]);
        if (times.bottomed[i] > bottomed) bottomed = times.bottomed[i], bottomedAt = i;
    }
    if (out.top < 1.0f)
        report.add(true, "does_not_move", s.id, "Vehicle.torqueCurve",
                   "Full throttle on a flat road does not move it: check the torque curve, the gears, clutchTorque and "
                   "the driven wheels (vehicle.info says why).");
    if (spinning > 2.0f)
        report.add(false, "wheelspin", s.id, "Wheel.tyreGrip",
                   std::format("The driven wheels spin for {} s at full throttle: more Wheel.tyreGrip, a longer first "
                               "gear (Vehicle.gears) or Vehicle.drive \"all\".",
                               rounded(spinning, 1)));
    if (wheelie > 0.25f)
        report.add(!single_track(layout), "front_wheels_lift", s.id, "RigidBody3D.centerOfMass",
                   "The front wheels leave the road under full throttle: move the centre of mass forward and down "
                   "(RigidBody3D.centerOfMass) or cut the low-gear torque.");
    if (bottomed > 0.3f)
        report.add(!single_track(layout), "bottoms_out", s.wheels[bottomedAt].id, "Wheel.suspensionFrequency",
                   std::format("The suspension bottoms out under acceleration ({} s on the bump stop): raise "
                               "Wheel.suspensionFrequency or suspensionTravel.",
                               rounded(bottomed, 1)));
    return out;
}

void check_braking(Report& report, const Specimen& s, const Json& surfaces, const VehicleTuneSettings& settings,
                   const VehicleLayout& layout, float topSpeed, Json& measured) {
    const float from = std::min(kHundred, 0.9f * topSpeed);
    if (from < 5.0f) return;
    Rig3D rig(s, surfaces, settings);
    for (int i = 0; i < kSettleSteps / 2; ++i) rig.step();
    rig.drive().throttle = 1.0f;
    const int most = static_cast<int>(kAccelSeconds / rig.dt);
    int i = 0;
    for (; i < most && rig.drive().speed < from && rig.finite(); ++i) rig.step();
    if (i >= most || !rig.finite()) return;
    const float entry = rig.drive().speed;
    rig.drive().throttle = 0.0f;
    rig.drive().brake = 1.0f;
    WheelTimes times(layout.wheels.size());
    const Vec3 start = rig.world.world_position(rig.car);
    const int steps = static_cast<int>(kBrakeSeconds / rig.dt);
    int k = 0;
    for (; k < steps && length(rig.velocity()) > 0.5f && rig.finite(); ++k) {
        rig.step();
        times.add(rig, layout);
    }
    const float distance = length(rig.world.world_position(rig.car) - start);
    const float meanG = distance > 0.0f ? entry * entry / (2.0f * distance) / kVehicleGravity : 0.0f;
    if (k >= steps) {
        report.add(true, "does_not_stop", s.id, "Wheel.brakeTorque",
                   "The brakes do not stop it in 20 s: raise Wheel.brakeTorque.");
        return;
    }
    measured["braking"] = Json::object(
        {{"fromKmh", rounded(entry * 3.6f, 0)}, {"distance", rounded(distance, 1)}, {"meanG", rounded(meanG, 2)}});
    if (meanG < 0.5f)
        report.add(true, "weak_brakes", s.id, "Wheel.brakeTorque",
                   std::format("Braking from {} km/h takes {} m ({} g); a car on dry road does about 0.9 g. Raise "
                               "Wheel.brakeTorque.",
                               std::lround(entry * 3.6f), std::lround(distance), rounded(meanG, 2)));
    const int rear = rear_axle(layout);
    float locked = 0.0f, lifted = 0.0f, bottomed = 0.0f;
    std::size_t lockedAt = 0, bottomedAt = 0;
    for (std::size_t w = 0; w < layout.wheels.size(); ++w) {
        if (times.locked[w] > locked) locked = times.locked[w], lockedAt = w;
        if (rear > 0 && layout.wheels[w].slot.axle == rear) lifted = std::max(lifted, times.air[w]);
        if (times.bottomed[w] > bottomed) bottomed = times.bottomed[w], bottomedAt = w;
    }
    if (locked > 0.5f)
        report.add(false, "wheels_lock", s.wheels[lockedAt].id, "Wheel.brakeTorque",
                   std::format("This wheel locks for {} s under full brakes: lower Wheel.brakeTorque (less on the rear "
                               "than on the front).",
                               rounded(locked, 1)));
    if (lifted > 0.25f)
        report.add(true, "rear_wheels_lift", s.id, "RigidBody3D.centerOfMass",
                   "The rear wheels leave the road under braking: lower the centre of mass or move it back "
                   "(RigidBody3D.centerOfMass), or stiffen the front springs.");
    if (bottomed > 0.3f)
        report.add(!single_track(layout), "bottoms_out", s.wheels[bottomedAt].id, "Wheel.suspensionFrequency",
                   std::format("The suspension bottoms out under braking ({} s on the bump stop): raise "
                               "Wheel.suspensionFrequency or suspensionTravel.",
                               rounded(bottomed, 1)));
}

void check_circle(Report& report, const Specimen& s, const Json& surfaces, const VehicleTuneSettings& settings,
                  const VehicleLayout& layout, Json& measured) {
    bool steered = false;
    for (const VehicleWheelLayout& l : layout.wheels) steered = steered || (l.active && l.slot.steered);
    const int rear = rear_axle(layout);
    if (s.tracks) {
        report.notes.push_back("no cornering test: a tracked vehicle turns by the speeds of its two tracks");
        return;
    }
    if (!steered || rear == 0 || single_track(layout)) {
        report.notes.push_back(
            "no cornering test: it needs steered wheels, two axles and wheels on both sides (a two-wheeler leans)");
        return;
    }
    Rig3D rig(s, surfaces, settings);
    for (int i = 0; i < kSettleSteps / 2; ++i) rig.step();
    rig.drive().steer = kCircleSteer;
    std::vector<Balance> samples;
    std::vector<float> history;  // lateral accelerations of the last half second
    const std::size_t span = static_cast<std::size_t>(std::max(1.0f, std::round(0.5f / rig.dt)));
    Vec3 before = rig.velocity();
    const int steps = static_cast<int>(kCircleSeconds / rig.dt);
    float maxG = 0.0f, insideAir = 0.0f, liftG = 0.0f, outside = 0.0f;
    std::size_t liftAt = 0, outsideAt = 0;
    bool spun = false, rolled = false;
    float rolledG = 0.0f;
    WheelTimes times(layout.wheels.size());
    for (int i = 0; i < steps && rig.finite(); ++i) {
        const float target = std::min(kCircleStart + kCircleRamp * static_cast<float>(i) * rig.dt, kCircleMost);
        Vehicle& v = rig.drive();
        v.throttle = clamp(0.6f * (target - v.speed), 0.0f, 1.0f);
        v.brake = v.speed > target + 2.0f ? 0.3f : 0.0f;
        rig.step();
        const Vec3 velocity = rig.velocity();
        const Vec3 right = rig.axis({1, 0, 0});
        const Vec3 forward = rig.axis({0, 0, -1});
        const float across = dot((velocity - before) * (1.0f / rig.dt), right);
        before = velocity;
        history.push_back(across);
        if (history.size() > span) history.erase(history.begin());
        if (i < static_cast<int>(1.0f / rig.dt)) continue;
        float mean = 0.0f;
        for (const float a : history) mean += a;
        const float latG = std::fabs(mean) / static_cast<float>(history.size()) / kVehicleGravity;
        if (rig.axis({0, 1, 0}).y < 0.5f) {
            rolled = true;
            rolledG = maxG;
            break;
        }
        const float pace = length(velocity);
        if (pace > 4.0f && dot(velocity, forward) < 0.6f * pace) {
            spun = true;
            break;
        }
        times.add(rig, layout);
        Balance b;
        b.latG = latG;
        int fronts = 0, rears = 0;
        for (std::size_t w = 0; w < layout.wheels.size(); ++w) {
            const Wheel& wheel = rig.wheel(w);
            const VehicleWheelLayout& l = layout.wheels[w];
            if (!l.active) continue;
            // Steering right, the wheels on the right are the inner ones.
            if (l.slot.side > 0 && !wheel.grounded) {
                if (insideAir == 0.0f) liftG = latG, liftAt = w;
                insideAir += rig.dt;
            }
            if (!wheel.grounded) continue;
            if (l.slot.axle == 0) b.front += std::fabs(wheel.slipAngle), ++fronts;
            if (l.slot.axle == rear) b.rear += std::fabs(wheel.slipAngle), ++rears;
        }
        maxG = std::max(maxG, latG);
        if (fronts == 0 || rears == 0) continue;
        b.front /= static_cast<float>(fronts);
        b.rear /= static_cast<float>(rears);
        samples.push_back(b);
    }
    for (std::size_t w = 0; w < layout.wheels.size(); ++w)
        if (times.bottomed[w] > outside) outside = times.bottomed[w], outsideAt = w;

    double front = 0.0, back = 0.0;
    int count = 0;
    for (const Balance& b : samples) {
        if (b.latG < 0.8f * maxG) continue;
        front += b.front;
        back += b.rear;
        ++count;
    }
    if (count > 0) front /= count, back /= count;
    // A spin with both ends slipping about alike, or the front more, comes from the throttle, not from the balance.
    const bool powerSpin = spun && back - front <= kBalanceAngle;
    const char* balance = "neutral";
    if ((spun && !powerSpin) || back - front > kBalanceAngle)
        balance = "oversteer";
    else if (front - back > kBalanceAngle)
        balance = "understeer";
    measured["cornering"] = Json::object({{"maxLateralG", rounded(maxG, 2)},
                                          {"balance", balance},
                                          {"frontSlipAngle", rounded(front, 1)},
                                          {"rearSlipAngle", rounded(back, 1)},
                                          {"spun", spun},
                                          {"rolledOver", rolled}});
    if (rolled)
        report.add(
            true, "rolls_over", s.id, "RigidBody3D.centerOfMass",
            std::format("It rolls over in a turn at about {} g, before the tyres let go: lower the centre of mass "
                        "(RigidBody3D.centerOfMass), widen the track or lower Wheel.tyreGrip.",
                        rounded(rolledG, 2)));
    if (insideAir > 0.25f)
        report.add(true, "inside_wheel_lifts", s.wheels[liftAt].id, "Wheel.antiRoll",
                   std::format("This inside wheel leaves the road in a turn (from about {} g): lower Wheel.antiRoll, "
                               "give it more Wheel.suspensionTravel and droop (a lower suspensionFrequency), or lower "
                               "the centre of mass.",
                               rounded(liftG, 2)));
    if (std::string(balance) == "understeer")
        report.add(front > kUndersteerRatio * back, "understeer", s.id, "Wheel.tyreGrip",
                   std::format("It understeers: at the limit the front tyres slip {} degrees and the rear {}, so it "
                               "runs wide. Give the front more Wheel.tyreGrip, lower the front Wheel.antiRoll or "
                               "suspensionFrequency, stiffen the rear, or move the centre of mass back.",
                               rounded(front, 1), rounded(back, 1)));
    if (powerSpin)
        report.add(false, "power_oversteer", s.id, "Vehicle.drive",
                   std::format("At the limit (about {} g) the throttle spins the car. If that is not wanted: more rear "
                               "Wheel.tyreGrip, less low-gear torque, or Vehicle.drive \"all\" or \"front\".",
                               rounded(maxG, 2)));
    if (std::string(balance) == "oversteer")
        report.add(
            spun || back - front > kOversteerAngle, "oversteer", s.id, "Wheel.tyreGrip",
            std::format("It oversteers{}: the rear lets go first (front {} degrees, rear {}). Give the rear more "
                        "Wheel.tyreGrip, lower the rear Wheel.antiRoll or suspensionFrequency, or move the "
                        "centre of mass forward.",
                        spun ? " and spins" : "", rounded(front, 1), rounded(back, 1)));
    if (outside > 0.5f)
        report.add(false, "bottoms_out_cornering", s.wheels[outsideAt].id, "Wheel.antiRoll",
                   std::format("This wheel rides its bump stop in a turn ({} s): raise Wheel.antiRoll, "
                               "suspensionFrequency or suspensionTravel.",
                               rounded(outside, 1)));
}

// What vehicle_tune_prepare read of the world, and the report so far: the drives need nothing else.
struct Plan {
    Report report;
    Json measured = Json::object();
    std::string id;
    Specimen specimen;
    VehicleLayout layout;
    Json surfaces;
    VehicleTuneSettings settings;

    Json finish() {
        return Json::object({{"entity", id},
                             {"ok", report.ok},
                             {"findings", std::move(report.findings)},
                             {"measured", std::move(measured)},
                             {"notes", std::move(report.notes)}});
    }

    Json drive() {
        Specimen s = specimen;
        Vehicle& v = s.vehicle;

        // The drives change what a manual box and the automatic reverse would ask of a driver.
        if (v.transmission == Transmission::Manual) {
            v.transmission = Transmission::Automatic;
            v.shiftUpRpm = std::min(v.shiftUpRpm, 0.95f * v.maxRpm);
            v.shiftDownRpm = std::min(v.shiftDownRpm, 0.5f * v.shiftUpRpm);
            report.notes.push_back("a manual gearbox is test-driven as an automatic");
        }
        v.autoReverse = false;

        check_rest(report, s, surfaces, settings, layout, measured);
        if (vehicle_torque_curve(v).empty()) return finish();
        const Accel accel = check_acceleration(report, s, surfaces, settings, layout);
        measured["topSpeedKmh"] = rounded(accel.top * 3.6f, 0);
        measured["rpmAtTopSpeed"] = std::lround(accel.rpmAtTop);
        measured["gearAtTopSpeed"] = accel.gearAtTop;
        if (accel.to100 >= 0.0f)
            measured["zeroTo100"] = rounded(accel.to100, 1);
        else
            measured["zeroTo100"] = nullptr;
        check_braking(report, s, surfaces, settings, layout, accel.top, measured);
        // Aids that steer would hide the balance of the vehicle itself, which is what the wheels' values change.
        if (v.stability > 0.0f || v.steerAssist > 0.0f) {
            v.stability = v.steerAssist = 0.0f;
            report.notes.push_back("the circle is driven without Vehicle.stability and steerAssist: its balance is "
                                   "that of the car itself");
        }
        check_circle(report, s, surfaces, settings, layout, measured);
        return finish();
    }
};

}  // namespace

std::function<Json()> vehicle_tune_prepare(const World& world, Entity vehicle, const Json& surfaces,
                                           const VehicleTuneSettings& settings) {
    const auto plan = std::make_shared<Plan>();
    Report& report = plan->report;
    Json& measured = plan->measured;
    const std::string id = world.alive(vehicle) ? world.id_of(vehicle) : std::string();
    const float dt = settings.step > 0.0f ? settings.step : 1.0f / 60.0f;
    plan->id = id;
    const auto done = [plan] { return std::function<Json()>([plan] { return plan->finish(); }); };

    if (world.alive(vehicle) && world.get<Aircraft>(vehicle)) {
        report.add(true, "aircraft", id, "",
                   "It has an Aircraft component, and this report drives wheels on a road: it cannot fly it. Fly it "
                   "and read vehicle.info or vehicle.telemetry.");
        return done();
    }

    VehicleLayout layout;
    const RigidBody3D* body = world.alive(vehicle) ? world.get<RigidBody3D>(vehicle) : nullptr;
    const Collider3D* collider = world.alive(vehicle) ? world.get<Collider3D>(vehicle) : nullptr;
    if (!wheeled_vehicle_layout(world, vehicle, dt, layout) || !body || !collider) {
        const bool wheels = !layout.wheels.empty();
        const Vehicle* v = world.alive(vehicle) ? world.get<Vehicle>(vehicle) : nullptr;
        report.add(true, "incomplete", id, "",
                   v && v->kind != VehicleKind::Wheeled
                       ? "The report test-drives wheeled and tracked vehicles. For a boat or a hovercraft read "
                         "vehicle.info while it runs."
                   : !wheels ? "It has no Wheel: add child entities with a Wheel where the centre of each wheel is."
                             : "It needs a RigidBody3D and a Collider3D on the entity of the Vehicle.");
        return done();
    }

    Specimen& s = plan->specimen;
    s.id = id;
    s.vehicle = *world.get<Vehicle>(vehicle);
    s.body = *body;
    s.collider = *collider;
    if (const Tracks* tracks = world.get<Tracks>(vehicle)) s.tracks = *tracks;
    s.gravity = world.settings().gravity3D;
    const Mat4 m = world.world_matrix(vehicle);
    const Vec3 origin = m.transform_point({0, 0, 0});
    s.scale = {length(m.transform_point({1, 0, 0}) - origin), length(m.transform_point({0, 1, 0}) - origin),
               length(m.transform_point({0, 0, 1}) - origin)};
    float lowest = 0.0f;
    bool first = true;
    for (const VehicleWheelLayout& l : layout.wheels) {
        Specimen::Part part;
        part.id = world.id_of(l.wheel);
        part.wheel = *world.get<Wheel>(l.wheel);
        part.wheel.visual = kNullEntity;
        part.wheel.enabled = l.active;
        part.wheel.angularSpeed = part.wheel.spinAngle = part.wheel.compression = part.wheel.load = 0.0f;
        part.wheel.slipRatio = part.wheel.slipAngle = part.wheel.steeringAngle = part.wheel.waterDepth = 0.0f;
        part.wheel.grounded = false;
        part.wheel.surface.clear();
        part.wheel.surfaceGrip = 1.0f;
        part.wheel.surfaceRolling = 0.012f;
        part.local = {l.centre.x / std::max(s.scale.x, 1e-6f), l.centre.y / std::max(s.scale.y, 1e-6f),
                      l.centre.z / std::max(s.scale.z, 1e-6f)};
        if (l.active) {
            const float bottom = l.centre.y - l.radius;
            lowest = first ? bottom : std::min(lowest, bottom);
            first = false;
        }
        s.wheels.push_back(std::move(part));
    }
    s.rest = 0.005f - lowest;

    Vehicle& v = s.vehicle;
    v.throttle = v.brake = v.steer = v.handbrake = v.clutch = 0.0f;
    v.gear = 1;
    v.inputActions = Json::object();
    v.rpm = 0.0f;
    v.currentGear = v.targetGear = 0;
    v.shiftTimer = v.clutchEngagement = v.speed = v.steeringAngle = v.airTime = v.upsetTime = 0.0f;
    s.body.velocity = {};
    s.body.angularVelocity = {};
    s.collider.layer = 0;
    s.collider.mask = -1;
    s.collider.isTrigger = false;
    s.collider.enabled = true;
    s.collider.noCollideGroup.clear();
    s.collider.surface.clear();
    if (s.collider.shape == ColliderShape3D::Convex || s.collider.shape == ColliderShape3D::Mesh ||
        s.collider.shape == ColliderShape3D::Heightfield) {
        s.collider.shape = ColliderShape3D::Box;
        report.notes.push_back("the collider is a mesh: the test drives use a box of Collider3D.size");
    }

    check_static(report, world, vehicle, s, layout, surfaces, dt);
    check_gearing(report, s, layout, measured);
    if (body->type != BodyType::Dynamic || !(length(s.gravity) > 1.0f)) {
        report.notes.push_back("no test drive: it needs a dynamic RigidBody3D and gravity");
        return done();
    }

    plan->layout = layout;
    plan->surfaces = surfaces;
    plan->settings = settings;
    return [plan] { return plan->drive(); };
}

Json vehicle_tune_report(const World& world, Entity vehicle, const Json& surfaces,
                         const VehicleTuneSettings& settings) {
    return vehicle_tune_prepare(world, vehicle, surfaces, settings)();
}

}  // namespace fa
