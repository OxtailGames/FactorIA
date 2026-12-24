#include "fa/scene/thrust.h"

#include <algorithm>
#include <cmath>

#include "fa/core/det_math.h"
#include "fa/scene/components.h"
#include "fa/scene/water.h"

namespace fa {

namespace {

constexpr float kAirRho = kAirDensity;
constexpr float kSailDrag = 0.05f;        // of the dynamic pressure on the area, along the wind
constexpr float kSailMaxNormal = 1.2f;    // the highest normal force coefficient of the cloth
constexpr float kSailDeadWind = 170.0f;   // degrees: a wind this close to dead astern leaves the boom on its side
constexpr float kSailTrimAttack = 35.0f;  // degrees of attack autoTrim aims for
constexpr float kSailHauled = 5.0f;       // degrees the boom swings with the sheet fully in
constexpr float kRudderAstern = 0.5f;     // of the force, backing

float finite(float v) { return std::isfinite(v) ? v : 0.0f; }

}  // namespace

float thrust_immersion(float waterHeight, float y, float radius) {
    const float depth = waterHeight - y;
    if (!std::isfinite(depth)) return 0.0f;
    if (!(radius > 1e-4f)) return depth > 0.0f ? 1.0f : 0.0f;
    return clamp(depth / (2.0f * radius) + 0.5f, 0.0f, 1.0f);
}

float thrust_medium_share(ThrustMedium medium, float immersion) {
    const float wet = clamp(finite(immersion), 0.0f, 1.0f);
    switch (medium) {
        case ThrustMedium::Water: return wet;
        case ThrustMedium::Air: return 1.0f - wet;
        case ThrustMedium::Any: return 1.0f;
    }
    return 0.0f;
}

float thrust_spool(float power, float command, float spoolTime, float dt) {
    const float from = clamp(finite(power), -1.0f, 1.0f);
    const float to = clamp(finite(command), -1.0f, 1.0f);
    if (!(spoolTime > 0.0f)) return to;
    const float step = std::max(finite(dt), 0.0f) / spoolTime;
    return from + clamp(to - from, -step, step);
}

float thrust_newtons(float power, float maxThrust, float reverse, float zeroThrustSpeed, float along) {
    const float p = clamp(finite(power), -1.0f, 1.0f);
    float t = p * std::max(finite(maxThrust), 0.0f);
    if (p < 0.0f) t *= clamp(finite(reverse), 0.0f, 1.0f);
    if (zeroThrustSpeed > 0.0f) t *= clamp(1.0f - std::max(finite(along), 0.0f) / zeroThrustSpeed, 0.0f, 1.0f);
    return t;
}

Vec3 thrust_direction(float pitchDeg, float yawDeg) {
    float sp = 0.0f, cp = 1.0f, sy = 0.0f, cy = 1.0f;
    det::sin_cos(finite(pitchDeg) * kDegToRad, sp, cp);
    det::sin_cos(finite(yawDeg) * kDegToRad, sy, cy);
    return {cp * sy, sp, -cp * cy};
}

float propeller_wash(float thrust, float density, float radius, float speed) {
    if (!(thrust > 0.0f) || !(density > 0.0f) || !(radius > 1e-3f)) return 0.0f;
    const float u = std::fabs(finite(speed));
    const float wash = std::sqrt(u * u + 2.0f * thrust / (density * kPi * radius * radius)) - u;
    return finite(wash);
}

Vec2 rudder_force(float density, float area, float angleDeg, float ahead, float aside) {
    const float u = finite(ahead), v = finite(aside);
    if (!(density > 0.0f) || !(area > 0.0f)) return {0, 0};
    float s = 0.0f, c = 1.0f;
    det::sin_cos(finite(angleDeg) * kDegToRad, s, c);
    // The blade's normal is (right c, forwards s); the force is along it, against the way the blade moves through it.
    const float across = v * c + u * s;
    float k = density * area * std::sqrt(u * u + v * v) * across;
    if (u < 0.0f) k *= kRudderAstern;
    return {finite(-k * c), finite(-k * s)};
}

SailForce sail_force(const Sail& sail, float ahead, float aside, float boomWas) {
    SailForce out;
    const float f = finite(ahead), r = finite(aside);
    const float wind = std::sqrt(f * f + r * r);
    const float most = clamp(finite(sail.maxBoomAngle), 0.0f, 90.0f);
    out.boomAngle = clamp(finite(boomWas), -most, most);
    if (!(wind > 1e-3f) || !(sail.area > 0.0f)) return out;
    // Where the wind blows to, seen from the mast: 0 = aft, positive to the right, 180 = dead ahead (wind from astern).
    float to = det::atan2(r, -f) * kRadToDeg;
    if (std::fabs(to) > kSailDeadWind && boomWas != 0.0f) to = std::copysign(std::fabs(to), boomWas);
    const float hauled = std::min(kSailHauled, most);
    const float limit = sail.autoTrim ? clamp(std::fabs(to) - kSailTrimAttack, hauled, most)
                                      : hauled + clamp(finite(sail.sheet), 0.0f, 1.0f) * (most - hauled);
    out.boomAngle = clamp(to, -limit, limit);
    const float attack = std::fabs(to) - std::fabs(out.boomAngle);
    if (!(attack > 0.0f)) return out;  // flapping
    float s = 0.0f, c = 1.0f;
    det::sin_cos(out.boomAngle * kDegToRad, s, c);
    // The chord runs (forwards -c, right s) from the mast; the force is along its normal, to leeward.
    float nf = s, nr = c;
    if (nf * f + nr * r < 0.0f) {
        nf = -nf;
        nr = -nr;
    }
    const float pressure = 0.5f * kAirRho * sail.area * wind * wind;
    const float normal = std::min(2.0f * det::sin(attack * kDegToRad), kSailMaxNormal) * pressure;
    const float drag = kSailDrag * pressure;
    out.ahead = finite(normal * nf + drag * f / wind);
    out.aside = finite(normal * nr + drag * r / wind);
    return out;
}

bool carries_thrust(const World& world, Entity e) {
    std::vector<Entity> open{e};
    for (std::size_t i = 0; i < open.size(); ++i) {
        const Entity cur = open[i];
        if (world.get<Propeller>(cur) || world.get<Sail>(cur)) return true;
        for (Entity child : world.children(cur))
            if (!world.get<Vehicle>(child)) open.push_back(child);
    }
    return false;
}

void thrust_scene_problems(std::vector<VehicleSceneProblem>& out, const World& world, bool part) {
    for (Entity e : world.entities()) {
        const bool propeller = world.get<Propeller>(e) != nullptr;
        if (propeller || world.get<Sail>(e)) {
            const std::string name = propeller ? "Propeller" : "Sail";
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
        const Vehicle* v = world.get<Vehicle>(e);
        if (v && v->kind == VehicleKind::Boat) {
            if (!world.get<Buoyancy>(e))
                out.push_back({false, world.id_of(e), "Vehicle of kind boat has no Buoyancy, so it sinks",
                               "Add a Buoyancy to the entity with the RigidBody3D (vehicle.create does)."});
            if (!carries_thrust(world, e))
                out.push_back({false, world.id_of(e), "Vehicle of kind boat has nothing that pushes it",
                               "Add a child entity with a Propeller or a Sail."});
        }
    }
}

void register_thrust_components(TypeRegistry& r, FeatureSet fs) {
    if (!feature_on(fs, Feature::Physics3D)) return;
    r.add<Propeller>(
         "Propeller",
         "A propeller, water jet or fan: it pushes the RigidBody3D on its entity or above it, at the point where the "
         "entity is and along the entity's -Z (turned by `pitch` and `yaw`), and can carry a rudder blade there. "
         "In water it pushes only while it is under the surface and fades as it comes out. A Vehicle above it drives "
         "it "
         "with its pedals. docs/VEHICLES.md, \"Boats\".",
         "3D")
        .enum_field("medium", &Propeller::medium, {"water", "air", "any"},
                    "What it pushes in. `water`: a boat's propeller or jet, nothing out of the water; `air`: an "
                    "aircraft's or hovercraft's, nothing under water; `any`: a rocket, the same everywhere.")
        .enum_field("control", &Propeller::control, {"vehicle", "own", "throttle"},
                    "What sets how hard it works. `vehicle`: the Vehicle above (throttle ahead, brake astern, gear -1 "
                    "turns the throttle astern, gear 0 none); with no Vehicle, its own `throttle`. `own`: always its "
                    "own `throttle` (a hovercraft's lift fan). `throttle`: the Vehicle's throttle alone, so the brake "
                    "only brakes its wheels and the gear is not read (an aeroplane).")
        .field("throttle", &Propeller::throttle,
               "Input: -1 full astern to 1 full ahead, for `control` own or with no Vehicle above.")
        .range(-1, 1)
        .field("maxThrust", &Propeller::maxThrust, "Newtons at full throttle. 0 = no engine: a rudder alone.")
        .range(0, 100000000)
        .field("reverse", &Propeller::reverse, "Share of maxThrust it gives astern, 0..1.")
        .range(0, 1)
        .field("spoolTime", &Propeller::spoolTime, "Seconds from idle to full throttle. 0 = at once.")
        .range(0, 60)
        .field("zeroThrustSpeed", &Propeller::zeroThrustSpeed,
               "Speed through the water or air, m/s, at which it stops pushing; the thrust falls in a straight line up "
               "to it. 0 = the same thrust at every speed.")
        .range(0, 2000)
        .field("pitch", &Propeller::pitch, "Degrees the thrust is tilted up from the entity's -Z.")
        .range(-90, 90)
        .field("yaw", &Propeller::yaw, "Degrees the thrust is turned to the right from the entity's -Z.")
        .range(-180, 180)
        .field("radius", &Propeller::radius,
               "Radius of the disc or nozzle, m: how it fades as it comes out of the water, and how fast its wash is.")
        .range(0, 20)
        .field("steerAngle", &Propeller::steerAngle,
               "Degrees the thrust turns at full Vehicle.steer (an outboard, a jet's nozzle). 0 = a fixed shaft.")
        .range(0, 90)
        .field(
            "rudderArea", &Propeller::rudderArea,
            "Square metres of a rudder blade behind it, which feels the boat's speed and, ahead, the wash. 0 = none.")
        .range(0, 1000)
        .field("rudderAngle", &Propeller::rudderAngle, "Degrees the rudder turns at full Vehicle.steer.")
        .range(0, 60)
        .field("power", &Propeller::power, "State: the throttle delivered after spoolTime, -1..1.")
        .read_only()
        .field("thrust", &Propeller::thrust, "State: newtons it pushed with in the last step, negative astern.")
        .read_only()
        .field("immersion", &Propeller::immersion, "State: share of the disc under water, 0..1.")
        .read_only();

    r.add<Sail>(
         "Sail",
         "A sail: the scene's wind (SceneSettings.wind) pushes the RigidBody3D on its entity or above it, at the point "
         "where the entity is (put it at the middle of the cloth). The boom swings to leeward as far as "
         "the sheet lets it. Sailing into the wind needs a keel: Buoyancy.hullDrag high to the side. docs/VEHICLES.md, "
         "\"Boats\".",
         "3D")
        .field("area", &Sail::area, "Square metres of cloth.")
        .range(0, 10000)
        .field("maxBoomAngle", &Sail::maxBoomAngle, "Degrees from the middle the boom reaches with the sheet let out.")
        .range(0, 90)
        .field("sheet", &Sail::sheet, "Input: 0 hauled in (the boom swings 5 degrees) to 1 let out (maxBoomAngle).")
        .range(0, 1)
        .field("autoTrim", &Sail::autoTrim, "true: the sheet is set for the wind every step and `sheet` is not read.")
        .field("boomAngle", &Sail::boomAngle, "State: degrees the boom is out, positive to the right.")
        .read_only()
        .field("force", &Sail::force, "State: newtons the wind pushed with in the last step.")
        .read_only();
}

}  // namespace fa
