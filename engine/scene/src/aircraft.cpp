#include "fa/scene/aircraft.h"

#include <algorithm>
#include <cmath>

#include "fa/core/det_math.h"
#include "fa/core/strings.h"
#include "fa/scene/components.h"
#include "fa/scene/thrust.h"

namespace fa {
namespace {

constexpr float kStallBlend = 8.0f;  // degrees past stallAngle over which a wing turns into a flat plate
constexpr float kFlapStall = 0.6f;   // the share of what a flap turns the zero lift that it adds to the stall
constexpr float kPlateLift = 1.1f, kPlateDrag = 1.8f;

float wrap_degrees(float a) {
    if (!std::isfinite(a)) return 0.0f;
    a = std::fmod(a, 360.0f);
    return a > 180.0f ? a - 360.0f : (a < -180.0f ? a + 360.0f : a);
}

const std::vector<std::string>& aircraft_input_keys() {
    static const std::vector<std::string> keys = {"pitchUp",   "pitchDown", "rollLeft",  "rollRight", "flapsUp",
                                                  "flapsDown", "climbUp",   "climbDown", "player"};
    return keys;
}

}  // namespace

float air_density(float seaLevel, float scaleHeight, float height) {
    if (!(seaLevel > 0.0f) || !std::isfinite(seaLevel)) return 0.0f;
    if (!(scaleHeight > 0.0f) || !std::isfinite(height)) return seaLevel;
    return seaLevel * det::exp(-clamp(height / scaleHeight, -0.5f, 30.0f));
}

float surface_aspect(const AeroSurface& s) {
    if (s.aspectRatio > 0.0f) return clamp(s.aspectRatio, 0.1f, 60.0f);
    if (!(s.area > 0.0f && s.chord > 0.0f)) return 1.0f;
    return clamp(s.area / (s.chord * s.chord), 0.1f, 60.0f);
}

float surface_lift_slope(float aspect) {
    return aspect > 0.0f && std::isfinite(aspect) ? 2.0f * kPi * aspect / (aspect + 2.0f) : 0.0f;
}

float surface_stall_angle(const AeroSurface& s, float controlDeg) {
    const float added = std::isfinite(controlDeg) ? std::max(0.0f, controlDeg) : 0.0f;
    return clamp(s.stallAngle, 1.0f, 60.0f) + added * clamp(s.effect, 0.0f, 1.0f) * kFlapStall;
}

SurfaceCoefficients surface_coefficients(const AeroSurface& s, float angleDeg, float controlDeg) {
    SurfaceCoefficients out;
    const float control = std::isfinite(controlDeg) ? controlDeg : 0.0f;
    const float effect = clamp(s.effect, 0.0f, 1.0f);
    const float zero = (std::isfinite(s.zeroLiftAngle) ? s.zeroLiftAngle : 0.0f) - control * effect;
    const float x = wrap_degrees(angleDeg - zero);
    const float size = std::fabs(x);
    // A flap put down towards the side the flow comes from holds it on a little longer: more lift at the most.
    const float stall = surface_stall_angle(s, x < 0.0f ? -control : control);
    const float t = clamp((size - stall) / kStallBlend, 0.0f, 1.0f);
    const float plate = t * t * (3.0f - 2.0f * t);
    const float aspect = surface_aspect(s);
    const float attached = surface_lift_slope(aspect) * std::min(size, stall) * kDegToRad;
    const float sign = x < 0.0f ? -1.0f : 1.0f;
    const float flatLift = kPlateLift * det::sin(2.0f * x * kDegToRad);
    out.lift = lerp(sign * attached, flatLift, plate);
    const float across = det::sin(x * kDegToRad);
    const float flap = det::sin(control * kDegToRad);
    const float induced = attached * attached / (kPi * clamp(s.efficiency, 0.1f, 1.0f) * aspect);
    out.drag =
        clamp(s.drag, 0.0f, 2.0f) + lerp(induced, kPlateDrag * across * across, plate) + 0.6f * effect * flap * flap;
    out.stalled = size > stall;
    return out;
}

float rotor_ground_effect(float radius, float height, float share) {
    if (!(radius > 0.0f) || !(height > 0.0f) || !std::isfinite(height)) return 1.0f;
    const float q = radius / (4.0f * std::max(height, 0.5f * radius));
    return 1.0f + clamp(share, 0.0f, 1.0f) * std::min(1.0f / (1.0f - q * q) - 1.0f, 0.3f);
}

float rotor_inflow_share(float axial, float inflowSpeed) {
    if (!(inflowSpeed > 0.0f) || !std::isfinite(axial)) return 1.0f;
    return clamp(1.0f - axial / inflowSpeed, 0.0f, 1.3f);
}

bool carries_aircraft(const World& world, Entity e) {
    if (world.get<Aircraft>(e)) return true;
    std::vector<Entity> open{e};
    for (std::size_t i = 0; i < open.size(); ++i) {
        const Entity cur = open[i];
        if (world.get<AeroSurface>(cur) || world.get<Rotor>(cur)) return true;
        for (const Entity child : world.children(cur))
            if (!world.get<Vehicle>(child)) open.push_back(child);
    }
    return false;
}

std::optional<LiftBalance> aircraft_balance(const World& world, Entity vehicle) {
    const RigidBody3D* body = world.get<RigidBody3D>(vehicle);
    if (!body) return std::nullopt;
    const Mat4 m = world.world_matrix(vehicle);
    const Vec3 origin = m.transform_point({0, 0, 0});
    const Vec3 up = normalize(m.transform_point({0, 1, 0}) - origin);
    const Vec3 back = normalize(m.transform_point({0, 0, 1}) - origin);
    const Collider3D* collider = world.get<Collider3D>(vehicle);
    LiftBalance out;
    out.centerOfMass = m.transform_point((collider ? collider->offset : Vec3{}) + body->centerOfMass);
    float weight = 0.0f, area = 0.0f;
    Vec3 sum{};
    std::vector<Entity> open{vehicle};
    for (std::size_t i = 0; i < open.size(); ++i) {
        const Entity cur = open[i];
        for (const Entity child : world.children(cur))
            if (!world.get<Vehicle>(child)) open.push_back(child);
        const AeroSurface* s = world.get<AeroSurface>(cur);
        if (!s || !(s->area > 0.0f)) continue;
        const Mat4 sm = world.world_matrix(cur);
        const Vec3 at = sm.transform_point({0, 0, 0});
        const float level = std::fabs(dot(normalize(sm.transform_point({0, 1, 0}) - at), up));
        // The tail works in the wing's downwash: less of its slope counts, as for any surface behind the mass.
        const float share = dot(at - out.centerOfMass, back) > s->chord ? 0.65f : 1.0f;
        const float w = surface_lift_slope(surface_aspect(*s)) * s->area * level * level * share;
        sum = sum + at * w;
        weight += w;
        area += s->area * level * level;
        out.meanChord += s->chord * s->area * level * level;
    }
    if (!(weight > 0.0f)) return std::nullopt;
    out.neutralPoint = sum * (1.0f / weight);
    out.meanChord /= area;
    out.margin = dot(out.neutralPoint - out.centerOfMass, back);
    return out;
}

std::vector<WorldProblem> aircraft_problems(const Aircraft& a) {
    std::vector<WorldProblem> out;
    const auto report = [&](bool error, std::string pointer, std::string message, std::string hint) {
        WorldProblem p;
        p.error = error;
        p.pointer = std::move(pointer);
        p.message = std::move(message);
        p.hint = std::move(hint);
        out.push_back(std::move(p));
    };
    if (a.inputActions.is_null()) return out;
    if (!a.inputActions.is_object()) {
        report(true, "/inputActions",
               "Aircraft.inputActions must be an object, got " + describe_json_value(a.inputActions),
               "Write {\"pitchUp\": \"<action>\", ...}, or {}.");
        return out;
    }
    for (auto it = a.inputActions.begin(); it != a.inputActions.end(); ++it) {
        const std::string at = "/inputActions/" + it.key();
        const std::vector<std::string>& keys = aircraft_input_keys();
        if (std::find(keys.begin(), keys.end(), it.key()) == keys.end()) {
            report(false, at, "Aircraft.inputActions has an unknown key \"" + it.key() + "\", which is ignored",
                   did_you_mean(it.key(), keys));
        } else if (it.key() == "player") {
            const double p = it.value().is_number_integer() ? it.value().get<double>() : -1.0;
            if (!(p >= 0.0 && p <= 3.0))
                report(true, at,
                       "Aircraft.inputActions.player must be a local player from 0 to 3, got " +
                           describe_json_value(it.value()),
                       "Leave it out to read every device.");
        } else if (!it.value().is_string()) {
            report(true, at,
                   "Aircraft.inputActions." + it.key() + " must be the name of an input action, got " +
                       describe_json_value(it.value()),
                   "Name an action of \"input.actions\" in factoria.json.");
        }
    }
    return out;
}

void aircraft_scene_problems(std::vector<VehicleSceneProblem>& out, const World& world, bool part) {
    for (const Entity e : world.entities()) {
        const bool surface = world.get<AeroSurface>(e) != nullptr;
        if (surface || world.get<Rotor>(e)) {
            const std::string name = surface ? "AeroSurface" : "Rotor";
            Entity body = e;
            while (body != kNullEntity && !world.get<RigidBody3D>(body)) body = world.parent(body);
            if (body == kNullEntity) {
                if (!part)
                    out.push_back(
                        {true, world.id_of(e), name + " has no RigidBody3D on it or above it to push",
                         "Make the entity a child of the one with the RigidBody3D, or remove the " + name + "."});
            } else if (world.get<RigidBody3D>(body)->type != BodyType::Dynamic) {
                out.push_back({true, world.id_of(e), name + " pushes a RigidBody3D that is not dynamic",
                               "Set RigidBody3D.type of '" + world.id_of(body) + "' to \"dynamic\"."});
            }
        }
        if (!world.get<Aircraft>(e)) continue;
        if (!world.get<Vehicle>(e) || !world.get<RigidBody3D>(e)) {
            out.push_back({true, world.id_of(e), "Aircraft needs a Vehicle and a RigidBody3D on its entity",
                           "Add them, or make one with vehicle.create."});
            continue;
        }
        std::vector<Entity> open{e};
        bool surfaces = false, rotors = false, thrust = false;
        for (std::size_t i = 0; i < open.size(); ++i) {
            surfaces = surfaces || world.get<AeroSurface>(open[i]) != nullptr;
            rotors = rotors || world.get<Rotor>(open[i]) != nullptr;
            thrust = thrust || world.get<Propeller>(open[i]) != nullptr;
            for (const Entity child : world.children(open[i]))
                if (!world.get<Vehicle>(child)) open.push_back(child);
        }
        if (!surfaces && !rotors) {
            out.push_back({false, world.id_of(e), "Aircraft has no AeroSurface and no Rotor: nothing lifts it",
                           thrust ? "Add a child entity with an AeroSurface (a wing)."
                                  : "Add child entities with AeroSurfaces or Rotors (vehicle.create does)."});
        } else if (!rotors) {
            const std::optional<LiftBalance> balance = aircraft_balance(world, e);
            if (balance && balance->margin < 0.0f)
                out.push_back({false, world.id_of(e),
                               "the centre of lift is ahead of the centre of mass: it pitches up and tumbles",
                               "Move RigidBody3D.centerOfMass forward (-Z), or give the tail surface more area."});
        }
    }
}

void register_aircraft_components(TypeRegistry& r, FeatureSet fs) {
    if (!feature_on(fs, Feature::Physics3D)) return;
    r.add<AeroSurface>(
         "AeroSurface",
         "A wing, tailplane or fin: the air pushes the RigidBody3D on its entity or above it, at the point where the "
         "entity is (put it at a quarter of the chord). Its leading edge is the entity's -Z and it lifts along its +Y: "
         "turn a fin 90 degrees about Z, pitch a wing to give it incidence, roll it for dihedral. docs/VEHICLES.md, "
         "\"Aircraft\".",
         "3D")
        .field("area", &AeroSurface::area, "Square metres of this surface.")
        .range(0, 10000)
        .field("chord", &AeroSurface::chord, "Metres from the leading to the trailing edge.")
        .range(0.01f, 100)
        .field("aspectRatio", &AeroSurface::aspectRatio,
               "Span squared over area of the whole wing this is part of. 0 = area / chord^2.")
        .range(0, 60)
        .field("efficiency", &AeroSurface::efficiency, "How close its induced drag is to the best a wing can do (1).")
        .range(0.1f, 1)
        .field("zeroLiftAngle", &AeroSurface::zeroLiftAngle,
               "Angle of attack, degrees, at which it gives no lift: negative for a cambered wing.")
        .range(-20, 20)
        .field("stallAngle", &AeroSurface::stallAngle,
               "Degrees from zeroLiftAngle at which it gives the most lift; past it the flow breaks away. A flap "
               "put down on the side the flow comes from adds to it, and so to the most it can lift.")
        .range(1, 60)
        .field("drag", &AeroSurface::drag, "Drag coefficient at zero lift, on its area.")
        .range(0, 2)
        .enum_field("control", &AeroSurface::control, {"none", "pitch", "roll", "yaw", "flaps"},
                    "The control that moves its flap: the Aircraft's pitch, roll or flaps, or yaw (Vehicle.steer). "
                    "Which way it moves follows from where the surface is against the centre of mass.")
        .field("deflection", &AeroSurface::deflection, "Degrees the flap turns at full control.")
        .range(0, 90)
        .field("effect", &AeroSurface::effect,
               "Degrees of angle of attack that one degree of flap is worth: the share of the chord it is, about "
               "(0.4), or 1 for a surface that turns whole.")
        .range(0, 1)
        .field("angleOfAttack", &AeroSurface::angleOfAttack, "State: degrees of angle of attack in the last step.")
        .read_only()
        .field("lift", &AeroSurface::lift, "State: newtons of lift in the last step, negative downwards.")
        .read_only()
        .field("dragForce", &AeroSurface::dragForce, "State: newtons of drag in the last step.")
        .read_only()
        .field("controlAngle", &AeroSurface::controlAngle, "State: degrees the flap is at, positive adding lift.")
        .read_only()
        .field("stalled", &AeroSurface::stalled,
               "State: the angle of attack is past the stall (stallAngle, more with a flap down).")
        .read_only();

    r.add<Rotor>(
         "Rotor",
         "A rotor of a helicopter or a drone: it pushes the RigidBody3D above it along the entity's +Y, at the point "
         "where the entity is. Three or more main rotors are flown by giving each its share of thrust (a drone); one "
         "or "
         "two by tilting it (cyclic). A tail rotor (role tail, turned on its side) holds the nose. "
         "docs/VEHICLES.md, \"Aircraft\".",
         "3D")
        .enum_field("role", &Rotor::role, {"main", "tail"}, "What it does: `main` lifts, `tail` holds the nose.")
        .field("radius", &Rotor::radius, "Radius of the disc, m: how near the ground it feels ground effect.")
        .range(0.01f, 100)
        .field("maxThrust", &Rotor::maxThrust,
               "Newtons at full collective and full speed, near the ground at sea level.")
        .range(0, 100000000)
        .enum_field("spin", &Rotor::spin, {"ccw", "cw"},
                    "The way it turns seen from above its axis: its drag turns the body the other way.")
        .field("torqueRatio", &Rotor::torqueRatio, "Nm of torque on the body per newton of thrust.")
        .range(0, 10)
        .field("cyclicAngle", &Rotor::cyclicAngle,
               "Degrees the thrust tilts at full pitch or roll (one or two rotors).")
        .range(0, 45)
        .field("hubMoment", &Rotor::hubMoment,
               "Nm the hub turns the body with at full pitch or roll and full speed (one or two rotors).")
        .range(0, 100000000)
        .field("damping", &Rotor::damping,
               "Nm per rad/s the disc resists the body pitching and rolling, at full speed.")
        .range(0, 100000000)
        .field("spoolTime", &Rotor::spoolTime, "Seconds from standing to full speed. 0 = at once.")
        .range(0, 120)
        .field("inflowSpeed", &Rotor::inflowSpeed,
               "Speed along its axis, m/s, at which climbing takes all its thrust; descending adds up to 30%. 0 = no "
               "such loss.")
        .range(0, 1000)
        .field("groundEffect", &Rotor::groundEffect,
               "Share of the extra lift near the ground (at most 30%, within a radius of it). 0 = none.")
        .range(0, 1)
        .field("visual", &Rotor::visual,
               "The entity that shows the blades, spun about its own Y from whatever yaw it has. None = nothing "
               "moves.")
        .field("speed", &Rotor::speed, "State: rotor speed, 0 stopped to 1.")
        .read_only()
        .field("thrust", &Rotor::thrust, "State: newtons it pushed with in the last step.")
        .read_only()
        .field("collective", &Rotor::collective, "State: share of maxThrust asked for, -1..1.")
        .read_only()
        .field("spinAngle", &Rotor::spinAngle, "State: degrees it has turned, within one turn.")
        .read_only();

    r.add<Aircraft>(
         "Aircraft",
         "Makes a Vehicle one that flies: what the pilot asks of it, the flying aids and the air around it. Goes on "
         "the "
         "entity with the Vehicle and the RigidBody3D, above its AeroSurfaces, Rotors and Propellers. Vehicle.steer is "
         "the rudder (and the nose wheel), Vehicle.throttle the throttle of the Propellers (control throttle) and, "
         "without aid, the collective of the rotors. docs/VEHICLES.md, \"Aircraft\".",
         "3D")
        .field("pitch", &Aircraft::pitch, "Input: -1 nose down to 1 nose up.")
        .range(-1, 1)
        .field("roll", &Aircraft::roll, "Input: -1 roll left to 1 roll right.")
        .range(-1, 1)
        .field("flaps", &Aircraft::flaps, "Input: 0 flaps in to 1 full flaps.")
        .range(0, 1)
        .field("climb", &Aircraft::climb,
               "Input for rotors with aid above 0: -1 descend to 1 climb at climbRate; 0 holds the height.")
        .range(-1, 1)
        .field("engine", &Aircraft::engine, "Input: false stops the rotors' engine, and they autorotate.")
        .field("arcade", &Aircraft::arcade,
               "true: an aeroplane's nose goes to aimYaw and aimPitch, whatever pitch and roll say.")
        .field("aimYaw", &Aircraft::aimYaw, "Input for arcade: heading, degrees from -Z, positive to the right.")
        .range(-360, 360)
        .field("aimPitch", &Aircraft::aimPitch, "Input for arcade: climb angle, degrees.")
        .range(-90, 90)
        .field("inputActions", &Aircraft::inputActions,
               "Names of the project's input actions that fly it, all optional: {\"pitchUp\", \"pitchDown\", "
               "\"rollLeft\", \"rollRight\", \"flapsUp\", \"flapsDown\", \"climbUp\", \"climbDown\"}, and \"player\" "
               "(0..3). Throttle and rudder are Vehicle.inputActions.")
        .elements("string")
        .field("aid", &Aircraft::aid,
               "Flying aid, 0 raw to 1. An aeroplane: sticks ask a climb angle and a bank, and hands off flies level. "
               "Rotors: sticks ask a tilt, hands off hovers, `climb` asks a climb rate.")
        .range(0, 1)
        .field("coordination", &Aircraft::coordination,
               "Aeroplane: rudder it adds to keep the nose into the air, 0..1.")
        .range(0, 1)
        .field("stallGuard", &Aircraft::stallGuard, "Aeroplane: how firmly it keeps the wing below its stall, 0..1.")
        .range(0, 1)
        .field("maxBank", &Aircraft::maxBank, "Degrees of bank at full roll with the aid.")
        .range(5, 85)
        .field("maxClimbAngle", &Aircraft::maxClimbAngle, "Degrees of climb or dive at full pitch with the aid.")
        .range(1, 60)
        .field("maxTilt", &Aircraft::maxTilt, "Rotors: degrees of tilt at full pitch or roll with the aid.")
        .range(1, 45)
        .field("climbRate", &Aircraft::climbRate, "Rotors: m/s at full climb with the aid.")
        .range(0.1f, 50)
        .field("yawRate", &Aircraft::yawRate, "Rotors: degrees per second at full Vehicle.steer with the aid.")
        .range(1, 360)
        .field("cruiseSpeed", &Aircraft::cruiseSpeed,
               "Aeroplane: m/s around which the aid is tuned; slower it moves the controls more.")
        .range(1, 500)
        .field("dragArea", &Aircraft::dragArea,
               "Drag coefficient times frontal area of the fuselage, m2: the force at the centre of mass is "
               "0.5 x density x this x speed^2. Set Vehicle.dragArea to 0.")
        .range(0, 1000)
        .field("airDensity", &Aircraft::airDensity, "kg/m3 at height 0.")
        .range(0, 100)
        .field("scaleHeight", &Aircraft::scaleHeight,
               "Metres of height over which the density falls to 37%. 0 = the same at every height.")
        .range(0, 1000000)
        .field("airspeed", &Aircraft::airspeed, "State: m/s through the air.")
        .read_only()
        .field("altitude", &Aircraft::altitude, "State: metres above the world's zero height.")
        .read_only()
        .field("angleOfAttack", &Aircraft::angleOfAttack, "State: degrees between the nose and the air, up positive.")
        .read_only()
        .field("sideslip", &Aircraft::sideslip, "State: degrees the air comes from the right of the nose.")
        .read_only()
        .field("holdHeight", &Aircraft::holdHeight, "State: the height the aid of the rotors holds.")
        .read_only()
        .field("trim", &Aircraft::trim,
               "State: what the aid has added to stay put: elevator for an aeroplane, degrees of tilt for rotors.")
        .read_only()
        .field("trimRoll", &Aircraft::trimRoll, "State: degrees of bank the aid of the rotors has added to stay put.")
        .read_only()
        .field("stalled", &Aircraft::stalled, "State: some surface is stalled.")
        .read_only()
        .field("holding", &Aircraft::holding, "State: the aid of the rotors is in the air and holds holdHeight.")
        .read_only();
}

}  // namespace fa
