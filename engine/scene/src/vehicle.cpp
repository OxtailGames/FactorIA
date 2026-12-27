#include "fa/scene/vehicle.h"

#include <algorithm>
#include <cmath>
#include <format>

#include "fa/core/json.h"
#include "fa/core/strings.h"
#include "fa/scene/aircraft.h"
#include "fa/scene/components.h"
#include "fa/scene/hover.h"
#include "fa/scene/thrust.h"
#include "fa/scene/tracks.h"

namespace fa {
namespace {

std::string num(double v) { return std::format("{:g}", v); }

void problem(std::vector<WorldProblem>* out, bool error, std::string pointer, std::string message, std::string hint) {
    if (out) out->push_back({error, std::move(pointer), std::move(message), std::move(hint)});
}

// [[x, y], ...] with x ascending: the points up to the first bad one.
std::vector<Vec2> read_points(const Json& j, const std::string& pointer, const std::string& what, double xMax,
                              double yMax, const char* example, std::vector<WorldProblem>* problems) {
    std::vector<Vec2> points;
    const std::string how = std::string("Write it as points, x ascending, for example ") + example + ".";
    if (!j.is_array()) {
        problem(problems, true, pointer, what + " must be a list of [x, y] points, got " + describe_json_value(j), how);
        return points;
    }
    if (j.size() > static_cast<std::size_t>(kVehicleMaxCurvePoints)) {
        problem(problems, true, pointer,
                what + " has " + std::to_string(j.size()) + " points, more than " +
                    std::to_string(kVehicleMaxCurvePoints),
                "Keep the points that shape the curve.");
        return points;
    }
    points.reserve(j.size());
    for (std::size_t i = 0; i < j.size(); ++i) {
        const std::string at = pointer + "/" + std::to_string(i);
        const Json& p = j[i];
        if (!p.is_array() || p.size() != 2 || !p[0].is_number() || !p[1].is_number()) {
            problem(problems, true, at,
                    what + " point " + std::to_string(i) + " is not [x, y]: " + describe_json_value(p), how);
            break;
        }
        const double x = p[0].get<double>(), y = p[1].get<double>();
        if (!(x >= 0.0 && x <= xMax) || !(y >= 0.0 && y <= yMax)) {
            problem(problems, true, at,
                    what + " point " + std::to_string(i) + " is [" + num(x) + ", " + num(y) + "], outside x 0.." +
                        num(xMax) + " and y 0.." + num(yMax),
                    how);
            break;
        }
        if (!points.empty() && !(static_cast<float>(x) > points.back().x)) {
            problem(problems, true, at,
                    what + " points are out of order: x " + num(x) + " comes after " + num(points.back().x),
                    "Sort the points by x and give each x once.");
            break;
        }
        points.push_back({static_cast<float>(x), static_cast<float>(y)});
    }
    return points;
}

std::vector<Vec2> read_torque_curve(const Json& j, std::vector<WorldProblem>* problems) {
    return read_points(j, "/torqueCurve", "Vehicle.torqueCurve (rpm, Nm)", 100000.0, 1000000.0,
                       "[[1000, 180], [3000, 260], [6500, 190]]", problems);
}

std::vector<float> read_gears(const Json& j, std::vector<WorldProblem>* problems) {
    std::vector<float> gears;
    const char* example = "[3.6, 2.1, 1.45, 1.1, 0.9]";
    if (!j.is_array() || j.empty() || j.size() > static_cast<std::size_t>(kVehicleMaxGears)) {
        problem(problems, true, "/gears",
                "Vehicle.gears must list 1 to " + std::to_string(kVehicleMaxGears) + " forward ratios, got " +
                    describe_json_value(j),
                std::string("For example ") + example + " (one ratio [1] for an electric motor).");
        return gears;
    }
    for (std::size_t i = 0; i < j.size(); ++i) {
        const std::string at = "/gears/" + std::to_string(i);
        const double r = j[i].is_number() ? j[i].get<double>() : 0.0;
        if (!(r > 0.0 && r <= 100.0)) {
            problem(problems, true, at,
                    "Vehicle.gears ratio " + std::to_string(i) + " must be a number above 0 and at most 100, got " +
                        describe_json_value(j[i]),
                    std::string("For example ") + example + "; reverse has its own field, reverseRatio.");
            break;
        }
        if (!gears.empty() && !(static_cast<float>(r) < gears.back()))
            problem(problems, false, at,
                    "Vehicle.gears do not descend: gear " + std::to_string(i + 1) + " (" + num(r) +
                        ") is not taller than gear " + std::to_string(i) + " (" + num(gears.back()) + ")",
                    "List the ratios from first gear (the largest) to top gear.");
        gears.push_back(static_cast<float>(r));
    }
    return gears;
}

const std::vector<std::string>& input_keys() {
    static const std::vector<std::string> keys = {"throttle", "brake",  "steerLeft", "steerRight", "handbrake",
                                                  "clutch",   "gearUp", "gearDown",  "player"};
    return keys;
}

TyreCurve read_tyre(const Wheel& wheel, std::vector<WorldProblem>* problems) {
    TyreCurve curve;
    if (!tyre_preset(wheel.tyre, curve)) {
        problem(problems, true, "/tyre", "Wheel.tyre: there is no tyre called \"" + wheel.tyre + "\"",
                did_you_mean(wheel.tyre, tyre_preset_names()));
        tyre_preset("road", curve);
    }
    const Json& j = wheel.tyreCurve;
    if (j.is_null()) return curve;
    if (!j.is_object()) {
        problem(problems, true, "/tyreCurve", "Wheel.tyreCurve must be an object, got " + describe_json_value(j),
                "For example {\"lateral\": [[8, 1.0], [30, 0.8]]}; {} keeps the preset.");
        return curve;
    }
    static const std::vector<std::string> keys = {"longitudinal", "lateral", "loadSensitivity", "looseGrip"};
    for (auto it = j.begin(); it != j.end(); ++it) {
        const std::string at = "/tyreCurve/" + it.key();
        if (it.key() == "longitudinal" || it.key() == "lateral") {
            const bool side = it.key() == "lateral";
            std::vector<Vec2> points =
                read_points(it.value(), at, "Wheel.tyreCurve." + it.key(), side ? 90.0 : 100.0, 5.0,
                            side ? "[[8, 1.0], [30, 0.8]]" : "[[0.1, 1.05], [1, 0.8]]", problems);
            if (!points.empty() && tyre_curve_peak(points) > 0.0f)
                (side ? curve.lateral : curve.longitudinal) = std::move(points);
            else if (it.value().is_array())
                problem(problems, true, at, "Wheel.tyreCurve." + it.key() + " never grips",
                        "Give at least one point with slip above 0 and friction above 0.");
        } else if (it.key() == "loadSensitivity" || it.key() == "looseGrip") {
            const bool loose = it.key() == "looseGrip";
            const double most = loose ? 3.0 : 1.0;
            const double v = it.value().is_number() ? it.value().get<double>() : -1.0;
            if (v >= 0.0 && v <= most)
                (loose ? curve.looseGrip : curve.loadSensitivity) = static_cast<float>(v);
            else
                problem(problems, true, at,
                        "Wheel.tyreCurve." + it.key() + " must be a number from 0 to " + num(most) + ", got " +
                            describe_json_value(it.value()),
                        loose ? "1 treats loose ground like the surface says." : "The road tyre has 0.1.");
        } else {
            problem(problems, false, at, "Wheel.tyreCurve has an unknown key \"" + it.key() + "\", which is ignored",
                    did_you_mean(it.key(), keys));
        }
    }
    return curve;
}

}  // namespace

Json Vehicle::default_torque_curve() {
    return Json::array({Json::array({1000, 180}), Json::array({2000, 240}), Json::array({3000, 260}),
                        Json::array({4500, 255}), Json::array({5500, 230}), Json::array({6500, 190})});
}

Json Vehicle::default_gears() { return Json::array({3.6, 2.1, 1.45, 1.1, 0.9, 0.75}); }

std::vector<WorldProblem> vehicle_effects_problems(const VehicleEffects& e) {
    std::vector<WorldProblem> out;
    const char* how = "For example [{\"clip\": \"assets/engine_low.wav\", \"rpm\": 1500}]: 1 to 4 loops.";
    const Json& loops = e.engineLoops;
    if (loops.is_null()) return out;
    if (!loops.is_array()) {
        problem(&out, true, "/engineLoops",
                "VehicleEffects.engineLoops must be a list of {\"clip\", \"rpm\"}, got " + describe_json_value(loops),
                how);
        return out;
    }
    if (loops.size() > kVehicleMaxEngineLoops)
        problem(&out, true, "/engineLoops",
                "VehicleEffects.engineLoops has " + std::to_string(loops.size()) + " loops, more than " +
                    std::to_string(kVehicleMaxEngineLoops),
                "The first ones would sound alone. Keep up to 4, spread over the engine's speeds.");
    static const std::vector<std::string> keys = {"clip", "rpm"};
    for (std::size_t i = 0; i < loops.size(); ++i) {
        const std::string at = "/engineLoops/" + std::to_string(i);
        const std::string name = "VehicleEffects.engineLoops[" + std::to_string(i) + "]";
        const Json& loop = loops[i];
        if (!loop.is_object()) {
            problem(&out, true, at, name + " must be {\"clip\", \"rpm\"}, got " + describe_json_value(loop), how);
            continue;
        }
        const auto clip = loop.find("clip"), rpm = loop.find("rpm");
        if (clip == loop.end() || !clip->is_string() || clip->get<std::string>().empty())
            problem(&out, true, at + "/clip", name + " has no clip, so it does not sound",
                    "Give the path of a sound that loops without a click.");
        if (rpm == loop.end() || !rpm->is_number() || !(rpm->get<double>() > 0.0))
            problem(&out, true, at + "/rpm", name + " has no rpm above 0, so it does not sound",
                    "Give the engine speed the recording was made at: the pitch follows from it.");
        for (auto it = loop.begin(); it != loop.end(); ++it)
            if (it.key() != "clip" && it.key() != "rpm")
                problem(&out, false, at + "/" + it.key(),
                        name + " has an unknown key \"" + it.key() + "\", which is ignored",
                        did_you_mean(it.key(), keys));
    }
    return out;
}

std::vector<WorldProblem> vehicle_problems(const Vehicle& v) {
    std::vector<WorldProblem> out;
    const std::vector<Vec2> curve = read_torque_curve(v.torqueCurve, &out);
    if (!(v.maxRpm > v.idleRpm))
        problem(&out, true, "/maxRpm",
                "Vehicle.maxRpm (" + num(v.maxRpm) + ") is not above idleRpm (" + num(v.idleRpm) + ")",
                "Set maxRpm to where the limiter cuts, above the idle speed.");
    float peak = 0.0f;
    for (const Vec2& p : curve) peak = std::max(peak, p.y);
    if (peak > v.clutchTorque)
        problem(&out, false, "/clutchTorque",
                "Vehicle.clutchTorque (" + num(v.clutchTorque) + " Nm) is under the engine's peak (" + num(peak) +
                    " Nm): the clutch slips at full throttle",
                "Set it to about 1.5 times the highest torque of torqueCurve.");
    const std::vector<float> gears = read_gears(v.gears, &out);
    if (v.transmission == Transmission::Automatic) {
        if (!(v.shiftDownRpm < v.shiftUpRpm)) {
            problem(&out, true, "/shiftDownRpm",
                    "Vehicle.shiftDownRpm (" + num(v.shiftDownRpm) + ") is not below shiftUpRpm (" + num(v.shiftUpRpm) +
                        ")",
                    "Leave a wide band between them, for example 2200 and 5800.");
        } else {
            for (std::size_t i = 0; i + 1 < gears.size(); ++i) {
                const float after = v.shiftUpRpm * gears[i + 1] / gears[i];
                if (after > v.shiftDownRpm) continue;
                problem(&out, false, "/shiftDownRpm",
                        "Vehicle never shifts up from gear " + std::to_string(i + 1) +
                            " at shiftUpRpm: the next gear " + "would run at " + num(std::round(after)) +
                            " rpm, not above shiftDownRpm",
                        "Lower shiftDownRpm under that, raise shiftUpRpm or put the two ratios closer.");
                break;
            }
        }
        if (!curve.empty() && !(v.shiftUpRpm < v.maxRpm) && gears.size() > 1)
            problem(&out, false, "/shiftUpRpm",
                    "Vehicle.shiftUpRpm (" + num(v.shiftUpRpm) + ") is not under maxRpm (" + num(v.maxRpm) +
                        "): the limiter stops the engine before the box shifts",
                    "Shift a few hundred rpm under the limiter.");
    }
    const Json& actions = v.inputActions;
    if (actions.is_null()) return out;
    if (!actions.is_object()) {
        problem(&out, true, "/inputActions",
                "Vehicle.inputActions must be an object, got " + describe_json_value(actions),
                "For example {\"throttle\": \"accelerate\", \"brake\": \"brake\"}; {} reads no input.");
        return out;
    }
    for (auto it = actions.begin(); it != actions.end(); ++it) {
        const std::string at = "/inputActions/" + it.key();
        const std::vector<std::string>& keys = input_keys();
        if (std::find(keys.begin(), keys.end(), it.key()) == keys.end()) {
            problem(&out, false, at, "Vehicle.inputActions has an unknown key \"" + it.key() + "\", which is ignored",
                    did_you_mean(it.key(), keys));
        } else if (it.key() == "player") {
            const double p = it.value().is_number_integer() ? it.value().get<double>() : -1.0;
            if (!(p >= 0.0 && p <= 3.0))
                problem(&out, true, at,
                        "Vehicle.inputActions.player must be a local player from 0 to 3, got " +
                            describe_json_value(it.value()),
                        "Leave it out to read every device.");
        } else if (!it.value().is_string()) {
            problem(&out, true, at,
                    "Vehicle.inputActions." + it.key() + " must be the name of an input action, got " +
                        describe_json_value(it.value()),
                    "Name an action of \"input.actions\" in factoria.json.");
        }
    }
    return out;
}

std::vector<WorldProblem> wheel_problems(const Wheel& w) {
    std::vector<WorldProblem> out;
    read_tyre(w, &out);
    if (w.bumpStop > w.suspensionTravel)
        problem(&out, false, "/bumpStop",
                "Wheel.bumpStop (" + num(w.bumpStop) + " m) is longer than suspensionTravel (" +
                    num(w.suspensionTravel) + " m): all of the travel is bump stop",
                "Keep the bump stop to the last part of the travel.");
    const float sag = suspension_setup(w.suspensionFrequency, 0.0f, 0.0f, w.suspensionTravel, w.bumpStop, 1.0f).sag;
    if (sag >= w.suspensionTravel - w.bumpStop)
        problem(&out, false, "/suspensionFrequency",
                "Wheel: the car rests on the bump stop, since a " + num(w.suspensionFrequency) + " Hz spring sags " +
                    std::format("{:.3f}", sag) + " m of the " + num(w.suspensionTravel) + " m of travel",
                "Raise suspensionFrequency or suspensionTravel.");
    return out;
}

std::vector<Vec2> vehicle_torque_curve(const Vehicle& vehicle) {
    return read_torque_curve(vehicle.torqueCurve, nullptr);
}

std::vector<float> vehicle_gear_ratios(const Vehicle& vehicle) { return read_gears(vehicle.gears, nullptr); }

GearboxSettings vehicle_gearbox(const Vehicle& v, const std::vector<float>& gears) {
    GearboxSettings box;
    box.gears = gears;
    box.reverseRatio = v.reverseRatio;
    box.finalDrive = v.finalDrive;
    box.transmission = v.transmission;
    box.shiftUpRpm = v.shiftUpRpm;
    box.shiftDownRpm = v.shiftDownRpm;
    box.shiftTime = v.shiftTime;
    box.autoReverse = v.autoReverse;
    return box;
}

TyreCurve wheel_tyre_curve(const Wheel& wheel) { return read_tyre(wheel, nullptr); }

// ---- the checks between entities ------------------------------------------------------------------------------------------

namespace {

struct Axes {
    Vec3 origin, x, y, z;
    // `p` (world) in the frame: metres along the vehicle's axes, its scale left in the distances.
    Vec3 local(Vec3 p) const {
        const Vec3 d = p - origin;
        return {dot(d, x), dot(d, y), dot(d, z)};
    }
};

Axes axes_of(const World& world, Entity e) {
    const Mat4 m = world.world_matrix(e);
    Axes a;
    a.origin = m.transform_point({0, 0, 0});
    a.x = normalize(m.transform_point({1, 0, 0}) - a.origin);
    a.y = normalize(m.transform_point({0, 1, 0}) - a.origin);
    a.z = normalize(m.transform_point({0, 0, 1}) - a.origin);
    return a;
}

void check_surface_name(std::vector<VehicleSceneProblem>& out, const SurfaceTable& surfaces, const std::string& entity,
                        const std::string& where, const std::string& name) {
    if (name.empty() || surfaces.find(name)) return;
    out.push_back({true, entity, where + " names the surface \"" + name + "\", which does not exist",
                   did_you_mean(name, surfaces.names()) +
                       " Add it under \"surfaces\" in factoria.json or use one of the built-ins."});
}

bool carries_wheel(const World& world, Entity e) {
    if (world.get<Wheel>(e)) return true;
    for (Entity child : world.children(e))
        if (carries_wheel(world, child)) return true;
    return false;
}

void check_vehicle(std::vector<VehicleSceneProblem>& out, const World& world, Entity e, const Vehicle& vehicle,
                   const std::vector<Entity>& wheels, float fixedDt) {
    const std::string id = world.id_of(e);
    const RigidBody3D* body = world.get<RigidBody3D>(e);
    // A vehicle with no wheel that is a boat, or that something pushes, needs nothing of what follows the body.
    const bool hull = wheels.empty() && (vehicle.kind != VehicleKind::Wheeled || carries_thrust(world, e) ||
                                         world.get<HoverCushion>(e) != nullptr || carries_aircraft(world, e));
    if (!body)
        out.push_back({true, id, "Vehicle has no RigidBody3D, so it cannot move",
                       "Add a RigidBody3D (dynamic, with the car's mass) and a Collider3D to the same entity."});
    else if (body->type != BodyType::Dynamic)
        out.push_back({true, id,
                       std::string("Vehicle's RigidBody3D is not dynamic, so ") +
                           (hull ? "nothing can push it" : "the wheels cannot push it"),
                       "Set RigidBody3D.type to \"dynamic\"."});
    if (hull) return;
    if (wheels.empty()) {
        out.push_back({false, id, "Vehicle has no wheels",
                       "Add child entities with a Wheel component where the centre of each wheel is."});
        return;
    }
    const Axes frame = axes_of(world, e);
    const Collider3D* collider = world.get<Collider3D>(e);
    const Vec3 massAt = (collider ? collider->offset : Vec3{0, 0, 0}) + (body ? body->centerOfMass : Vec3{0, 0, 0});
    const Vec3 com = frame.local(world.world_matrix(e).transform_point(massAt));
    float ground = 0.0f, widest = 0.0f;
    std::vector<WheelPlacement> places;
    std::vector<Vec3> at;
    places.reserve(wheels.size());
    at.reserve(wheels.size());
    for (Entity w : wheels) {
        const Wheel& wheel = *world.get<Wheel>(w);
        const Vec3 p = frame.local(world.world_position(w));
        ground = at.empty() ? p.y - wheel.radius : std::min(ground, p.y - wheel.radius);
        at.push_back(p);
        places.push_back({p.x, p.z, wheel.axle, wheel.steered, wheel.driven, wheel.handbrake});
    }
    const std::vector<WheelSlot> slots = wheel_layout(places, vehicle.drive);
    for (std::size_t i = 0; i < at.size(); ++i)
        for (std::size_t j = i + 1; j < at.size(); ++j)
            if (slots[i].axle == slots[j].axle) widest = std::max(widest, std::fabs(at[i].x - at[j].x));
    // Standing still on a slope or in a turn, the body tips about the outer wheels once the sideways pull passes
    // half the track over the height of the centre of mass (in g).
    const float height = com.y - ground;
    if (widest > 0.1f && height > 0.0f && 0.5f * widest / height < 0.5f)
        out.push_back({false, id,
                       "Vehicle's centre of mass is " + std::format("{:.2f}", height) + " m above the ground on a " +
                           std::format("{:.2f}", widest) + " m track: it rolls over at about " +
                           std::format("{:.2f}", 0.5f * widest / height) + " g sideways",
                       "Lower the centre of mass (RigidBody3D.centerOfMass) or widen the track."});
    for (std::size_t i = 0; i < wheels.size(); ++i) {
        const Wheel& wheel = *world.get<Wheel>(wheels[i]);
        const std::string wheelId = world.id_of(wheels[i]);
        if (suspension_step_ratio(wheel.suspensionFrequency, fixedDt) > kSuspensionStepLimit)
            out.push_back({false, wheelId,
                           "Wheel's suspension is too stiff for the physics step: " + num(wheel.suspensionFrequency) +
                               " Hz at " + num(std::round(1.0f / fixedDt)) + " steps a second",
                           "Keep suspensionFrequency under " +
                               std::format("{:.1f}", suspension_max_frequency(fixedDt)) +
                               " Hz or raise physics.fixedHz in factoria.json."});
        if (wheel.visual == e || (wheel.visual != kNullEntity && wheel.visual == wheels[i]))
            out.push_back({true, wheelId,
                           std::string("Wheel.visual is ") + (wheel.visual == e ? "the vehicle" : "the wheel") +
                               " itself, so moving it would move what drives",
                           "Point visual at a child entity that holds only the wheel's model."});
        else if (wheel.visual != kNullEntity && carries_wheel(world, wheel.visual))
            out.push_back(
                {true, wheelId,
                 "Wheel.visual is '" + world.id_of(wheel.visual) +
                     "', which is a wheel or has one below it, so moving it would move where a wheel is fixed",
                 "Point visual at an entity that holds only this wheel's model."});
    }
}

}  // namespace

std::vector<VehicleSceneProblem> vehicle_scene_problems(const World& world, const SurfaceTable& surfaces, float fixedDt,
                                                        bool part) {
    std::vector<VehicleSceneProblem> out;
    std::vector<Entity> vehicles;
    std::vector<std::vector<Entity>> wheels;
    const std::vector<Entity> all = world.entities();
    for (Entity e : all)
        if (world.get<Vehicle>(e)) {
            vehicles.push_back(e);
            wheels.emplace_back();
        }
    for (Entity e : all) {
        if (const Collider3D* c = world.get<Collider3D>(e))
            check_surface_name(out, surfaces, world.id_of(e), "Collider3D.surface", c->surface);
        if (const Terrain3D* terrain = world.get<Terrain3D>(e); terrain && terrain->layers.is_array())
            for (std::size_t i = 0; i < terrain->layers.size(); ++i) {
                const Json& layer = terrain->layers[i];
                if (!layer.is_object()) continue;
                const auto name = layer.find("surface");
                if (name != layer.end() && name->is_string())
                    check_surface_name(out, surfaces, world.id_of(e), "Terrain.layers[" + std::to_string(i) + "]",
                                       name->get<std::string>());
            }
        if (!world.get<Wheel>(e)) continue;
        Entity owner = world.parent(e);
        while (owner != kNullEntity && !world.get<Vehicle>(owner)) owner = world.parent(owner);
        if (owner == kNullEntity) {
            if (world.get<Vehicle>(e))
                out.push_back({true, world.id_of(e), "Wheel is on the same entity as the Vehicle",
                               "Put it on a child entity placed where the centre of the wheel is."});
            else if (!part)
                out.push_back(
                    {true, world.id_of(e), "Wheel has no Vehicle above it",
                     "Make the entity a child of the one with the Vehicle and RigidBody3D, or remove the Wheel."});
            continue;
        }
        const auto found = std::find(vehicles.begin(), vehicles.end(), owner);
        if (found != vehicles.end()) wheels[static_cast<std::size_t>(found - vehicles.begin())].push_back(e);
    }
    for (std::size_t i = 0; i < vehicles.size(); ++i) {
        if (wheels[i].size() > static_cast<std::size_t>(kVehicleMaxWheels)) {
            out.push_back({true, world.id_of(vehicles[i]),
                           "Vehicle has " + std::to_string(wheels[i].size()) + " wheels, more than " +
                               std::to_string(kVehicleMaxWheels),
                           "Split it into a tractor and trailers."});
            continue;
        }
        check_vehicle(out, world, vehicles[i], *world.get<Vehicle>(vehicles[i]), wheels[i], fixedDt);
    }
    thrust_scene_problems(out, world, part);
    track_scene_problems(out, world);
    hover_scene_problems(out, world, part);
    aircraft_scene_problems(out, world, part);
    return out;
}

// ---- reflection -----------------------------------------------------------------------------------------------------------

void register_vehicle_components(TypeRegistry& r, FeatureSet fs) {
    if (!feature_on(fs, Feature::Physics3D)) return;
    r.add<Vehicle>(
         "Vehicle",
         "A vehicle: put it on the entity that has the RigidBody3D and Collider3D of the body, and give it child "
         "entities with a Wheel component (kind wheeled; a Tracks beside this component makes it tracked) or with "
         "Propeller and Sail components (kind boat, or hovercraft with a HoverCushion). It holds "
         "what the driver asks (throttle, brake, steer...), the engine, the "
         "gearbox, which wheels are driven and through which differentials, the steering and the air, and the state "
         "the "
         "simulation writes back. Forward is the entity's -Z. The default numbers are a front-wheel drive mid-size car "
         "(give its RigidBody3D about 1400 kg). Units are SI: m/s, Nm, kg. docs/VEHICLES.md.",
         "3D")
        .enum_field(
            "kind", &Vehicle::kind, {"wheeled", "boat", "hovercraft"},
            "The family of vehicle. `wheeled`: rolls on its Wheel children. `boat`: pushed by its Propeller and "
            "Sail children (give its body a Buoyancy to float); of the fields here a boat reads throttle, "
            "brake, steer, gear and inputActions, and writes speed. `hovercraft`: carried by its HoverCushion "
            "and pushed by Propeller children in air; reads and writes what a boat does.")
        .field("throttle", &Vehicle::throttle, "Input: the accelerator pedal, 0 released to 1 floored.")
        .range(0, 1)
        .field(
            "brake", &Vehicle::brake,
            "Input: the brake pedal, 0..1 of each wheel's brakeTorque. With autoReverse it also drives backwards once "
            "stopped.")
        .range(0, 1)
        .field("steer", &Vehicle::steer, "Input: the steering wheel, -1 full left to 1 full right.")
        .range(-1, 1)
        .field("handbrake", &Vehicle::handbrake,
               "Input: the handbrake, 0..1 of the handbrakeTorque of the wheels it holds.")
        .range(0, 1)
        .field("clutch", &Vehicle::clutch,
               "Input: the clutch pedal, 0 engaged to 1 pressed. The automatic clutch works without it.")
        .range(0, 1)
        .field(
            "gear", &Vehicle::gear,
            "Input: the gear asked for: -1 reverse, 0 neutral, 1 and up a forward gear. With an automatic gearbox any "
            "positive number is drive. The gear engaged is currentGear.")
        .range(-1, 16)
        .field("inputActions", &Vehicle::inputActions,
               "Names of the project's input actions that drive this vehicle, all optional: {\"throttle\", \"brake\", "
               "\"steerLeft\", \"steerRight\", \"handbrake\", \"clutch\", \"gearUp\", \"gearDown\"}, and \"player\" "
               "(0..3) to read one local player's devices. {} reads no input: a script or command writes the input "
               "fields.")
        .elements("string")
        .field("torqueCurve", &Vehicle::torqueCurve,
               "Engine: torque at full throttle as [[rpm, Nm], ...], rpm ascending, at most 64 points, linear between "
               "them. [] = no engine (a trailer).")
        .elements("list")
        .field("idleRpm", &Vehicle::idleRpm,
               "Engine: the speed it holds with the pedal released. 0 for an electric motor.")
        .range(0, 20000)
        .field("maxRpm", &Vehicle::maxRpm, "Engine: the limiter. No torque at or above it.")
        .range(100, 30000)
        .field("engineInertia", &Vehicle::engineInertia,
               "Engine: rotational inertia of the engine and flywheel, kg m^2. Less revs faster.")
        .range(0.005f, 100)
        .field(
            "engineBraking", &Vehicle::engineBraking,
            "Engine: the torque it holds back with at maxRpm with the pedal released, Nm; in proportion to rpm below.")
        .range(0, 100000)
        .enum_field("transmission", &Vehicle::transmission, {"automatic", "manual"},
                    "Gearbox: `automatic` shifts by shiftUpRpm and shiftDownRpm; `manual` engages the gear asked for.")
        .field("gears", &Vehicle::gears,
               "Gearbox: the forward ratios from first to top, each smaller than the one before, at most 16.")
        .elements("number")
        .field("reverseRatio", &Vehicle::reverseRatio, "Gearbox: the ratio of reverse.")
        .range(0.01f, 100)
        .field("finalDrive", &Vehicle::finalDrive,
               "Gearbox: the ratio of the final drive, which multiplies every gear.")
        .range(0.01f, 100)
        .field("shiftUpRpm", &Vehicle::shiftUpRpm, "Gearbox (automatic): shift up above this engine speed.")
        .range(0, 30000)
        .field("shiftDownRpm", &Vehicle::shiftDownRpm, "Gearbox (automatic): shift down below this engine speed.")
        .range(0, 30000)
        .field("shiftTime", &Vehicle::shiftTime, "Gearbox: seconds a gear change takes, with no drive meanwhile.")
        .range(0, 5)
        .field(
            "autoReverse", &Vehicle::autoReverse,
            "Gearbox (automatic): holding the brake at a standstill engages reverse, where the brake pedal drives and "
            "the throttle brakes; the throttle at a standstill goes back to drive.")
        .field("clutchTorque", &Vehicle::clutchTorque,
               "Gearbox: the most torque the clutch passes before it slips, Nm. Keep it above the engine's peak.")
        .range(0, 1000000)
        .enum_field("drive", &Vehicle::drive, {"front", "rear", "all"},
                    "Drive: which wheels the engine turns, unless a Wheel says otherwise. `front`: the front axle; "
                    "`rear`: every other axle; `all`: all of them.")
        .field(
            "frontShare", &Vehicle::frontShare,
            "Drive (all): the share of the torque that goes to the front axle, 0..1; the other axles split the rest.")
        .range(0, 1)
        .enum_field(
            "frontDifferential", &Vehicle::frontDifferential, {"open", "limitedSlip", "locked"},
            "Drive: the differential of the front axle. `open`: both wheels get the same torque, so one can spin "
            "alone; `limitedSlip`: moves torque to the slower wheel up to its preload and lock; `locked`: both "
            "wheels turn alike.")
        .field("frontDiffPreload", &Vehicle::frontDiffPreload,
               "Drive: the torque a front limitedSlip moves even with no throttle, Nm.")
        .range(0, 100000)
        .field("frontDiffLock", &Vehicle::frontDiffLock,
               "Drive: the share of the axle's torque a front limitedSlip can move on top of the preload, 0..1.")
        .range(0, 1)
        .enum_field("rearDifferential", &Vehicle::rearDifferential, {"open", "limitedSlip", "locked"},
                    "Drive: the differential of every axle behind the front one; as frontDifferential.")
        .field("rearDiffPreload", &Vehicle::rearDiffPreload,
               "Drive: the torque a rear limitedSlip moves even with no throttle, Nm.")
        .range(0, 100000)
        .field("rearDiffLock", &Vehicle::rearDiffLock,
               "Drive: the share of the axle's torque a rear limitedSlip can move on top of the preload, 0..1.")
        .range(0, 1)
        .field("maxSteerAngle", &Vehicle::maxSteerAngle,
               "Steering: the most the steered wheels turn standing, degrees.")
        .range(0, 75)
        .field(
            "highSpeedSteerAngle", &Vehicle::highSpeedSteerAngle,
            "Steering: the most they turn at steerFadeSpeed and above, degrees; in between the limit is linear in the "
            "speed.")
        .range(0, 75)
        .field("steerFadeSpeed", &Vehicle::steerFadeSpeed,
               "Steering: the speed at which the limit reaches highSpeedSteerAngle, m/s. 0 = always that one.")
        .range(0, 500)
        .field("steerRate", &Vehicle::steerRate, "Steering: how fast the wheels turn towards what is asked, degrees/s.")
        .range(1, 3600)
        .field(
            "ackermann", &Vehicle::ackermann,
            "Steering: 0 turns both wheels of an axle alike, 1 turns the inner one more so both roll about one centre.")
        .range(0, 1)
        .field("dragArea", &Vehicle::dragArea,
               "Air: drag coefficient times frontal area, m^2. A car is about 0.6 to 0.8.")
        .range(0, 1000)
        .field("downforceArea", &Vehicle::downforceArea,
               "Air: lift coefficient times area pressing down, m^2. 0 = no downforce.")
        .range(0, 1000)
        .field("downforceBalance", &Vehicle::downforceBalance, "Air: the share of the downforce on the front, 0..1.")
        .range(0, 1)
        .enum_field("stand", &Vehicle::stand, {"auto", "rider", "none"},
                    "Balance (wheels all on the centre line, a motorbike): what holds it up standing still. `auto`: it "
                    "stays upright. `rider`: a foot down, upright until something tilts it past 20 degrees. `none`: "
                    "nothing, it falls over below walking pace. Rolling, all three balance the same.")
        .field("maxLean", &Vehicle::maxLean,
               "Balance: the most it leans in a turn, degrees. At speed the steering turns no more than this lean "
               "can hold.")
        .range(0, 70)
        .field("leanRate", &Vehicle::leanRate, "Balance: how fast the lean it aims for changes, degrees/s.")
        .range(1, 720)
        .field("fallAngle", &Vehicle::fallAngle,
               "Balance: tilted more than this it is not held up any more and falls, degrees. 0 = nothing balances "
               "it, and the steering is that of a car.")
        .range(0, 85)
        .field("pitchAssist", &Vehicle::pitchAssist,
               "Balance: how strongly a lifted end is brought down. 1 = no wheelie and no stoppie, 0 = both are free.")
        .range(0, 1)
        .field(
            "abs", &Vehicle::abs,
            "Aids: anti-lock brakes, 0 off to 1 full. A wheel the brake would lock keeps turning, at 1 near the slip "
            "of the tyre's most grip and with side grip left to steer; less allows more slip. Not while the "
            "handbrake holds that wheel.")
        .range(0, 1)
        .field("tractionControl", &Vehicle::tractionControl,
               "Aids: traction control, 0 off to 1 full. The engine spins a driven wheel no faster than the ground "
               "plus, at 1, the slip of the tyre's most grip; less allows more spin.")
        .range(0, 1)
        .field("stability", &Vehicle::stability,
               "Aids: stability control, 0 off to 1 full. Going forwards it brakes one wheel and cuts the engine when "
               "the vehicle turns faster or slower than its steering asks. Not on a vehicle without an engine (a "
               "trailer) or with its wheels in line (a bike).")
        .range(0, 1)
        .field("steerAssist", &Vehicle::steerAssist,
               "Aids: 0 off to 1 full. Turns the steered wheels no further than the tyres can use at the speed, and "
               "steers into a slide. Not on a vehicle with its wheels in line, which narrows its own steering.")
        .range(0, 1)
        .field("airControl", &Vehicle::airControl,
               "Aids: turning in the air, 0 off to 1 full. With no wheel on the ground the throttle pitches the nose "
               "down, the brake lifts it and the steering turns the vehicle; on its roof or side they rock it the same "
               "way.")
        .range(0, 1)
        .field("steerRise", &Vehicle::steerRise,
               "Keys: how fast a `steer` of exactly -1 or 1 is taken up, per second (4 = in a quarter of a second). "
               "0 = at once. A value in between (a stick) is taken as it is.")
        .range(0, 100)
        .field("steerFall", &Vehicle::steerFall,
               "Keys: how fast `steerInput` returns when `steer` goes back to exactly 0 or changes side, per second; "
               "0 = at once.")
        .range(0, 100)
        .field("setup", &Vehicle::setup,
               "Setup: what vehicle.create and vehicle.apply_preset note for themselves (preset, feel and how the "
               "model was taken apart). The simulation does not read it; {} on a vehicle made by hand.")
        .field("rpm", &Vehicle::rpm, "State: engine speed, revolutions per minute.")
        .read_only()
        .field("currentGear", &Vehicle::currentGear, "State: the gear engaged, -1 reverse, 0 neutral.")
        .read_only()
        .field("targetGear", &Vehicle::targetGear, "State: the gear a change in progress is going to.")
        .read_only()
        .field("shiftTimer", &Vehicle::shiftTimer, "State: seconds left of a gear change, 0 = none.")
        .read_only()
        .field("clutchEngagement", &Vehicle::clutchEngagement, "State: how much the clutch takes up, 0 out to 1 in.")
        .read_only()
        .field("speed", &Vehicle::speed, "State: speed along the vehicle's forward axis, m/s; negative backwards.")
        .read_only()
        .field("steeringAngle", &Vehicle::steeringAngle,
               "State: the angle of the steering at the middle of the front axle, degrees, positive to the right.")
        .read_only()
        .field("airTime", &Vehicle::airTime, "State: seconds since a wheel last touched the ground, 0 on the ground.")
        .read_only()
        .field("upsetTime", &Vehicle::upsetTime,
               "State: seconds the vehicle has been lying on its side or roof, nearly still; 0 upright.")
        .read_only()
        .field("leanTarget", &Vehicle::leanTarget,
               "State: the lean a balanced vehicle aims for, degrees, positive to the right.")
        .read_only()
        .field("couplingGap", &Vehicle::couplingGap,
               "State: metres the coupling point of a trailer just hitched still travels to sit on the hitch; 0 home.")
        .read_only()
        .field("steerInput", &Vehicle::steerInput,
               "State: the steer input that turns the wheels: `steer` after steerRise and steerFall, -1 to 1.")
        .read_only()
        .field("absActive", &Vehicle::absActive, "State: the anti-lock brakes let off a brake in the last step.")
        .read_only()
        .field("tractionActive", &Vehicle::tractionActive,
               "State: traction control held back a wheel's spin in the last step.")
        .read_only()
        .field("stabilityActive", &Vehicle::stabilityActive,
               "State: stability control braked a wheel in the last step.")
        .read_only()
        .field("steerAssistActive", &Vehicle::steerAssistActive,
               "State: the steering aid turned the wheels other than asked in the last step.")
        .read_only();

    r.add<Wheel>(
         "Wheel",
         "One wheel of a Vehicle, on a child entity (at any depth) placed where the wheel's centre is with the car "
         "standing still. It holds the suspension, the brakes, whether it steers or drives and the tyre; `visual` is "
         "the "
         "model that shows it. The simulation writes back the wheel's speed, compression, load, slip and the surface "
         "under it. The axle, the side and, on `auto`, the roles follow from where the wheels are. docs/VEHICLES.md.",
         "3D")
        .field(
            "visual", &Wheel::visual,
            "The entity that shows this wheel, moved and turned with it; not the wheel or the vehicle. None = nothing "
            "is moved.")
        .field("radius", &Wheel::radius, "Radius of the tyre, m.")
        .range(0.01f, 20)
        .field("width", &Wheel::width, "Width of the tyre, m.")
        .range(0.01f, 20)
        .field("inertia", &Wheel::inertia, "Rotational inertia of the wheel about its axle, kg m^2.")
        .range(0.001f, 100000)
        .enum_field("cast", &Wheel::cast, {"ray", "sphere"},
                    "How the ground is found: `ray` from the hub straight down, cheap; `sphere` of the wheel's radius, "
                    "which rides over edges and steps smoothly.")
        .field("suspensionTravel", &Wheel::suspensionTravel, "Suspension: from fully extended to fully compressed, m.")
        .range(0, 10)
        .field(
            "suspensionFrequency", &Wheel::suspensionFrequency,
            "Suspension: how fast the body bounces on it, Hz: 1.2 soft, 1.6 a road car, 3 and up a race car. It sets "
            "the spring from the weight the wheel carries, and the sag standing still is 9.81 / (2 pi f)^2 m.")
        .range(0.3f, 30)
        .field("bumpDamping", &Wheel::bumpDamping,
               "Suspension: damping while compressing, as a share of critical damping.")
        .range(0, 5)
        .field("reboundDamping", &Wheel::reboundDamping,
               "Suspension: damping while extending, as a share of critical damping.")
        .range(0, 5)
        .field("bumpStop", &Wheel::bumpStop,
               "Suspension: the last metres of the travel, where a bump stop five times as stiff presses too.")
        .range(0, 10)
        .field("antiRoll", &Wheel::antiRoll,
               "Suspension: the anti-roll bar between the wheels of the axle, N per m of difference in compression.")
        .range(0, 10000000)
        .field("brakeTorque", &Wheel::brakeTorque, "Brakes: torque at full brake pedal, Nm.")
        .range(0, 1000000)
        .field("handbrakeTorque", &Wheel::handbrakeTorque,
               "Brakes: torque at full handbrake, Nm, on a wheel the handbrake holds.")
        .range(0, 1000000)
        .field(
            "axle", &Wheel::axle,
            "Axle number, 0 the front one. -1 = from the position: wheels within 0.3 m along the vehicle are one axle.")
        .range(-1, 63)
        .enum_field(
            "steered", &Wheel::steered, {"auto", "yes", "no"},
            "Whether it steers. `auto`: the front axle does. A steered wheel behind the others turns the opposite "
            "way.")
        .enum_field("driven", &Wheel::driven, {"auto", "yes", "no"},
                    "Whether the engine turns it. `auto`: as Vehicle.drive says.")
        .enum_field("handbrake", &Wheel::handbrake, {"auto", "yes", "no"},
                    "Whether the handbrake holds it. `auto`: every axle but the front one.")
        .field("toe", &Wheel::toe,
               "Toe, degrees: positive points the front of the wheel towards the middle of the car (toe-in).")
        .range(-10, 10)
        .field("tyre", &Wheel::tyre, "Tyre preset: road, sport, race, offroad, truck, kart, drift or motorbike.")
        .field(
            "tyreCurve", &Wheel::tyreCurve,
            "Replaces parts of the preset: {\"longitudinal\": [[slip ratio, friction], ...], \"lateral\": [[slip "
            "angle in degrees, friction], ...], \"loadSensitivity\": 0..1, \"looseGrip\": 0..3}. The curves start at "
            "[0, 0] and hold their last value.")
        .field("tyreGrip", &Wheel::tyreGrip, "Times the friction of the tyre: above 1 grips more.")
        .range(0, 10)
        .field("enabled", &Wheel::enabled,
               "false: the wheel is off (lost or raised): it carries nothing, drives nothing and brakes nothing.")
        .field("angularSpeed", &Wheel::angularSpeed, "State: spin of the wheel, rad/s, positive rolling forwards.")
        .read_only()
        .field("spinAngle", &Wheel::spinAngle, "State: how far round the wheel has turned, degrees 0..360.")
        .read_only()
        .field("compression", &Wheel::compression, "State: compression of the suspension from fully extended, m.")
        .read_only()
        .field("load", &Wheel::load, "State: the force pressing the tyre on the ground, N.")
        .read_only()
        .field("slipRatio", &Wheel::slipRatio,
               "State: longitudinal slip: 0 rolling freely, positive spinning, -1 locked going forwards.")
        .read_only()
        .field("slipAngle", &Wheel::slipAngle,
               "State: the angle between where the wheel points and where it goes, degrees, positive sliding right.")
        .read_only()
        .field("steeringAngle", &Wheel::steeringAngle,
               "State: the angle this wheel is turned, degrees, positive to the right, toe included.")
        .read_only()
        .field("grounded", &Wheel::grounded, "State: the tyre touches something.")
        .read_only()
        .field("surface", &Wheel::surface, "State: the name of the surface under the tyre; empty in the air.")
        .read_only()
        .field("surfaceGrip", &Wheel::surfaceGrip,
               "State: what the ground last under the tyre multiplies its friction by (surface, weather and tyre).")
        .read_only()
        .field("surfaceRolling", &Wheel::surfaceRolling,
               "State: the rolling resistance of the ground last under the tyre.")
        .read_only()
        .field("waterDepth", &Wheel::waterDepth, "State: metres of water over the bottom of the tyre; 0 when dry.")
        .read_only();
    r.add<VehicleEffects>(
         "VehicleEffects",
         "Skid marks, dust, sound and rumble of a Vehicle, on the same entity. Presentation only: it never changes how "
         "the vehicle drives. Without it a vehicle has marks, dust and rumble, and no sound (vehicle.create adds one "
         "with sounds of its own). docs/VEHICLES.md, \"Feel\".",
         "3D")
        .field("skidMarks", &VehicleEffects::skidMarks,
               "The wheels leave marks: when they slide, and always on loose ground (dirt, sand, snow). Only on what "
               "does not move.")
        .field("markSeconds", &VehicleEffects::markSeconds,
               "Seconds a mark lasts; it fades over the last third. 0 = until the scene's skidMarkPoints takes it.")
        .range(0, 3600)
        .field("dust", &VehicleEffects::dust,
               "The wheels throw dust, snow or water, by the surface's dust and dustColor and the water on it.")
        .field("dustAmount", &VehicleEffects::dustAmount, "Times the particles of the dust; 1 = normal.")
        .range(0, 4)
        .field("rumble", &VehicleEffects::rumble,
               "Shake the gamepad on wheel slip, kerbs and hard landings, when the vehicle reads a player's "
               "inputActions.")
        .field("rumbleStrength", &VehicleEffects::rumbleStrength, "Times the strength of the rumble, 0..1.")
        .range(0, 1)
        .field("volume", &VehicleEffects::volume, "Times the volume of every sound below, 0..1.")
        .range(0, 1)
        .field("engineLoops", &VehicleEffects::engineLoops,
               "The engine: 1 to 4 loops, each {\"clip\": \"assets/x.wav\", \"rpm\": 3000} where rpm is the engine "
               "speed the clip sounds at. The two nearest to Vehicle.rpm cross-fade and their pitch follows.")
        .elements("object")
        .field("squealSound", &VehicleEffects::squealSound, "Loop heard while a tyre slides on hard ground.")
        .field("gravelSound", &VehicleEffects::gravelSound, "Loop heard while the wheels roll on loose ground.")
        .field("windSound", &VehicleEffects::windSound, "Loop that grows with speed, from 15 m/s.")
        .field("gearSound", &VehicleEffects::gearSound, "Played at each gear change.")
        .field("impactSound", &VehicleEffects::impactSound, "Played at a hard landing.");
}

}  // namespace fa
