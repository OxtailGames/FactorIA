// Aeroplanes, helicopters and drones (docs/VEHICLES.md, "Aircraft"): each AeroSurface and Rotor becomes a force on the
// RigidBody3D above it before the physics step, and the Aircraft of that body says what the pilot asks and how much the
// flying aids help. Everything that decides the future is kept in the components, so a step is a function of the saved
// world. The pure formulas are in fa/scene/aircraft.h; Propellers are pushed by the boat family.
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <optional>
#include <tuple>
#include <utility>
#include <vector>

#include "fa/core/det_math.h"
#include "fa/physics/physics.h"
#include "fa/platform/input.h"
#include "fa/runtime/vehicle.h"
#include "fa/scene/aircraft.h"
#include "fa/scene/components.h"
#include "fa/scene/thrust.h"
#include "fa/scene/vehicle.h"
#include "fa/scene/wind.h"

namespace fa {
namespace {

constexpr float kStillAir = 0.2f;     // m/s of flow under which a surface pushes nothing: a force wakes a body
constexpr float kFlying = 5.0f;       // m/s from which the aids of an aeroplane trim and guard
constexpr float kMixShare = 0.25f;    // the share of collective a drone moves between its rotors for one control
constexpr float kUpAndDown = 0.999f;  // of the sine of an angle, so that asin stays away from its ends
constexpr float kDiscDrag = 1.2f;     // of a rotor turned by the air alone, on the area of its disc

float finite_or_zero(float v) { return std::isfinite(v) ? v : 0.0f; }
Vec3 finite_or_zero(Vec3 v) { return {finite_or_zero(v.x), finite_or_zero(v.y), finite_or_zero(v.z)}; }
float unit_range(float v) { return clamp(finite_or_zero(v), -1.0f, 1.0f); }
float wrapped(float degrees) {
    degrees = std::fmod(finite_or_zero(degrees), 360.0f);
    return degrees > 180.0f ? degrees - 360.0f : (degrees < -180.0f ? degrees + 360.0f : degrees);
}
double round3(float x) { return std::round(static_cast<double>(x) * 1000.0) / 1000.0; }

// The body a surface or a rotor pushes: unit axes, centre of mass and inertia about its own axes, all in the world.
struct Body {
    Entity entity = kNullEntity;
    Vec3 up, right, forward, com, velocity, spin;  // spin in rad/s
    float mass = 1.0f;
    float gravity = 9.81f;
    float height = 0.0f;  // from the centre of mass down to the bottom of its collider
    Vec3 inertia;         // about right, up and forward

    Vec3 velocity_at(Vec3 p) const { return velocity + cross(spin, p - com); }
};

std::optional<Body> body_of(const World& world, Entity e) {
    const RigidBody3D* rb = world.get<RigidBody3D>(e);
    if (!rb || world.pending_destroy(e) || !world.active_in_hierarchy(e)) return std::nullopt;
    if (rb->type != BodyType::Dynamic || !(rb->mass > 0.0f) || !std::isfinite(rb->mass)) return std::nullopt;
    const Mat4 m = world.world_matrix(e);
    const Vec3 origin = m.transform_point({0, 0, 0});
    const Vec3 x = m.transform_point({1, 0, 0}) - origin;
    const Vec3 y = m.transform_point({0, 1, 0}) - origin;
    const Vec3 z = m.transform_point({0, 0, 1}) - origin;
    if (!(length(x) > 1e-6f && length(y) > 1e-6f && length(z) > 1e-6f)) return std::nullopt;
    Body b;
    b.entity = e;
    b.right = normalize(x);
    b.up = normalize(y);
    b.forward = normalize(z) * -1.0f;
    const Collider3D* collider = world.get<Collider3D>(e);
    const Vec3 offset = collider ? collider->offset : Vec3{};
    b.com = m.transform_point(offset + rb->centerOfMass);
    b.velocity = finite_or_zero(rb->velocity);
    b.spin = finite_or_zero(rb->angularVelocity) * kDegToRad;
    b.mass = rb->mass;
    b.gravity = std::max(0.0f, finite_or_zero(-world.settings().gravity3D.y * rb->gravityScale));
    Vec3 size{1, 1, 1};
    if (collider) {
        const float across = 2.0f * collider->radius;
        size = collider->shape == ColliderShape3D::Box ? collider->size : Vec3{across, across, across};
    }
    size = {size.x * length(x), size.y * length(y), size.z * length(z)};
    const float low =
        0.5f * (std::fabs(b.right.y) * size.x + std::fabs(b.up.y) * size.y + std::fabs(b.forward.y) * size.z);
    b.height = std::max(0.0f, b.com.y - m.transform_point(offset).y + low);
    const float twelfth = rb->mass / 12.0f;
    const Vec3 s = rb->inertiaScale;
    b.inertia = {std::max(1e-6f, twelfth * (size.y * size.y + size.z * size.z) * s.x),
                 std::max(1e-6f, twelfth * (size.x * size.x + size.z * size.z) * s.y),
                 std::max(1e-6f, twelfth * (size.x * size.x + size.y * size.y) * s.z)};
    return b;
}

// `force` at `at` cut to what would cancel `speed` there in one step, shared among `units`: no step turns a flow round,
// however large a surface or light a body.
Vec3 clipped(const Body& b, Vec3 force, Vec3 at, float speed, float dt, std::size_t units) {
    const float size = length(force);
    if (!std::isfinite(size) || !(size > 0.0f)) return {};
    const Vec3 turn = cross(at - b.com, force * (1.0f / size));
    const float x = dot(turn, b.right), y = dot(turn, b.up), z = dot(turn, b.forward);
    const float give = 1.0f / b.mass + x * x / b.inertia.x + y * y / b.inertia.y + z * z / b.inertia.z;
    const float most = speed / (dt * give * static_cast<float>(std::max<std::size_t>(units, 1)));
    return size > most ? force * (most / size) : force;
}

// The Vehicle at or above `e`.
const Vehicle* driver_of(const World& world, Entity e) {
    for (; e != kNullEntity; e = world.parent(e))
        if (const Vehicle* v = world.get<Vehicle>(e)) return v;
    return nullptr;
}

// The entities of the vehicle on `e`: itself and what hangs from it, but no other vehicle.
std::vector<Entity> parts_of(const World& world, Entity e) {
    std::vector<Entity> open{e};
    for (std::size_t i = 0; i < open.size(); ++i)
        for (const Entity child : world.children(open[i]))
            if (!world.get<Vehicle>(child)) open.push_back(child);
    return open;
}

bool any_wheel(const World& world, const std::vector<Entity>& parts, bool grounded) {
    for (const Entity part : parts)
        if (const Wheel* w = world.get<Wheel>(part))
            if (!grounded || w->grounded) return true;
    return false;
}

void read_pilot(const Input& input, Aircraft& a) {
    if (!a.inputActions.is_object() || a.inputActions.empty()) return;
    int player = -1;
    if (const auto it = a.inputActions.find("player"); it != a.inputActions.end() && it->is_number())
        player = static_cast<int>(std::clamp(it->get<double>(), 0.0, static_cast<double>(kMaxPlayers - 1)));
    const auto action = [&](const char* key) -> const std::string* {
        const auto it = a.inputActions.find(key);
        return it != a.inputActions.end() && it->is_string() ? it->get_ptr<const std::string*>() : nullptr;
    };
    const auto value = [&](const std::string* name) {
        if (!name) return 0.0f;
        return player >= 0 ? input.player_action_value(player, *name) : input.action_value(*name);
    };
    const auto pressed = [&](const std::string* name) {
        if (!name) return false;
        return player >= 0 ? input.player_action_pressed(player, *name) : input.action_pressed(*name);
    };
    const auto axis = [&](const char* less, const char* more, float& out) {
        const std::string *low = action(less), *high = action(more);
        if (low || high) out = unit_range(value(high) - value(low));
    };
    axis("pitchDown", "pitchUp", a.pitch);
    axis("rollLeft", "rollRight", a.roll);
    axis("climbDown", "climbUp", a.climb);
    if (pressed(action("flapsDown"))) a.flaps = saturate(a.flaps + 0.5f);
    if (pressed(action("flapsUp"))) a.flaps = saturate(a.flaps - 0.5f);
}

// What the flaps of the surfaces are asked, -1..1 (flaps 0..1).
struct Sticks {
    float pitch = 0.0f, roll = 0.0f, yaw = 0.0f, flaps = 0.0f;
};

// The aids of an aeroplane: from what the pilot asks to what the surfaces get. Updates the trim in `a`.
Sticks fly_plane(const World& world, const Body& b, const std::vector<Entity>& parts, Aircraft& a, float steer,
                 Vec3 air, float dt) {
    Sticks out{unit_range(a.pitch), unit_range(a.roll), steer, saturate(finite_or_zero(a.flaps))};
    const float speed = length(air);
    float aid = saturate(a.aid);
    float pitch = out.pitch, roll = out.roll, yaw = 0.0f;
    const float maxBank = clamp(a.maxBank, 5.0f, 85.0f), maxClimb = clamp(a.maxClimbAngle, 1.0f, 60.0f);
    if (a.arcade) {
        const Vec3 way = speed > kFlying ? air : b.forward;
        const float error = wrapped(a.aimYaw - det::atan2(way.x, -way.z) * kRadToDeg);
        aid = 1.0f;
        roll = clamp(error * 1.5f / maxBank, -1.0f, 1.0f);
        pitch = clamp(finite_or_zero(a.aimPitch) / maxClimb, -1.0f, 1.0f);
        yaw = clamp(error * 0.02f, -0.5f, 0.5f);
    }
    const float slow = clamp(a.cruiseSpeed, 1.0f, 500.0f) / std::max(speed, 1.0f);
    const float gain = clamp(slow * slow, 0.25f, 1.5f);
    const float climbing = det::atan2(air.y, std::sqrt(air.x * air.x + air.z * air.z)) * kRadToDeg;
    const float bank = det::atan2(-b.right.y, b.up.y) * kRadToDeg;
    const float rolling = dot(b.spin, b.forward) * kRadToDeg, pitching = dot(b.spin, b.right) * kRadToDeg;
    const bool flying = speed > 0.4f * a.cruiseSpeed && !any_wheel(world, parts, true);
    const float error = pitch * maxClimb - climbing;
    float trim = finite_or_zero(a.trim);
    if (aid > 0.0f && flying)
        trim = clamp(trim + error * 0.05f * gain * dt, -0.7f, 0.7f);
    else
        trim *= std::max(0.0f, 1.0f - dt);
    a.trim = trim;
    const float wantPitch = clamp(gain * (0.1f * error - 0.04f * pitching) + trim, -1.0f, 1.0f);
    const float wantRoll = clamp(gain * (0.04f * (roll * maxBank - bank) - 0.015f * rolling), -1.0f, 1.0f);
    out.pitch = lerp(out.pitch, wantPitch, aid);
    out.roll = lerp(out.roll, wantRoll, aid);

    const float coordination = saturate(a.coordination);
    if (speed > kFlying) {
        // The turn the bank asks for, so that the damping of the yaw leaves it alone.
        const float turn = b.gravity * det::sin(clamp(bank, -80.0f, 80.0f) * kDegToRad) / speed * kRadToDeg;
        const float yawing = -dot(b.spin, b.up) * kRadToDeg;
        yaw += coordination * (0.06f * a.sideslip - 0.015f * (yawing - turn));
    }
    out.yaw = clamp(out.yaw + yaw, -1.0f, 1.0f);

    const float guard = saturate(a.stallGuard);
    if (guard > 0.0f && speed > kFlying) {
        float margin = 90.0f;
        for (const Entity part : parts)
            if (const AeroSurface* s = world.get<AeroSurface>(part))
                if (std::fabs(
                        dot(normalize(world.world_matrix(part).transform_point({0, 1, 0}) - world.world_position(part)),
                            b.up)) > 0.7f)
                    margin = std::min(margin, surface_stall_angle(*s, s->controlAngle) + s->zeroLiftAngle -
                                                  s->controlAngle * saturate(s->effect) - 1.5f - s->angleOfAttack);
        const float most = clamp(0.4f * margin, -1.0f, 1.0f);
        out.pitch = lerp(out.pitch, std::min(out.pitch, most), guard);
    }
    return out;
}

struct Lifter {
    Entity entity = kNullEntity;
    Vec3 at, axis, right, back;  // of the rotor, in the world
    float full = 0.0f;           // N at full collective as things are now
    float speed = 0.0f;
    float sign = 1.0f;  // +1 counter-clockwise
    float collective = 0.0f;
    float thrust = 0.0f;
};

// The dynamic bodies that joints tie to `body`, through others too (a load on a cable).
std::vector<Entity> hung_from(World& world, Entity body) {
    const World& read = world;
    std::vector<std::pair<Entity, Entity>> ties;
    world.each<Joint3D>([&](Entity e, Joint3D& j) {
        if (!j.broken && j.connected != kNullEntity && read.alive(j.connected)) ties.emplace_back(e, j.connected);
    });
    std::vector<Entity> out{body};
    const auto take = [&](Entity from, Entity to) {
        const RigidBody3D* rb = read.get<RigidBody3D>(to);
        if (rb && rb->type == BodyType::Dynamic && std::find(out.begin(), out.end(), from) != out.end() &&
            std::find(out.begin(), out.end(), to) == out.end())
            out.push_back(to);
    };
    for (std::size_t before = 0; before != out.size();) {
        before = out.size();
        for (const auto& [x, y] : ties) take(x, y), take(y, x);
    }
    out.erase(out.begin());
    return out;
}

// The ground under a rotorcraft: the first thing under `from` that is neither it nor hangs from it.
std::optional<RaycastHit> ground_below(const VehicleContext& context, const Body& b, const std::vector<Entity>& hung,
                                       Vec3 from, float reach) {
    World& world = context.world;
    const World& read = world;
    RaycastOptions options;
    options.ignore = b.entity;
    if (hung.empty()) return context.physics.raycast3d(world, from, {0, -1, 0}, reach, options);
    for (const RaycastHit& hit : context.physics.raycast3d_all(world, from, {0, -1, 0}, reach, options)) {
        Entity body = hit.entity;
        while (body != kNullEntity && !read.get<RigidBody3D>(body)) body = read.parent(body);
        if (std::find(hung.begin(), hung.end(), body) == hung.end()) return hit;
    }
    return std::nullopt;
}

// Flies the rotors of one body: how fast they turn, what each one is asked, and the forces.
void fly_rotors(const VehicleContext& context, const Body& b, const std::vector<Entity>& parts, Aircraft& a,
                const Vehicle* driver, Vec3 wind, float density, std::vector<Lifter>& mains,
                std::vector<Lifter>& tails) {
    World& world = context.world;
    const World& read = world;
    const float dt = context.dt;
    const DVec3& origin = read.origin();
    const float throttle = driver ? saturate(finite_or_zero(driver->throttle)) : 0.0f;
    const float steer = driver ? unit_range(driver->steer) : 0.0f;
    const float aid = saturate(a.aid);
    const std::vector<Entity> hung = hung_from(world, b.entity);

    const auto measure = [&](Lifter& l) {
        const Rotor& r = *read.get<Rotor>(l.entity);
        const Mat4 m = read.world_matrix(l.entity);
        l.at = m.transform_point({0, 0, 0});
        l.right = normalize(m.transform_point({1, 0, 0}) - l.at);
        l.axis = normalize(m.transform_point({0, 1, 0}) - l.at);
        l.back = normalize(m.transform_point({0, 0, 1}) - l.at);
        l.sign = r.spin == RotorSpin::Ccw ? 1.0f : -1.0f;
        const Vec3 through = b.velocity_at(l.at) - wind;
        const float axial = dot(through, l.axis);
        // The engine turns it, or, stopped, the air coming up through the disc.
        const float target =
            a.engine ? 1.0f : clamp(-axial / 8.0f, 0.0f, 1.0f) * (1.0f - 0.7f * saturate(r.collective));
        l.speed = thrust_spool(clamp(finite_or_zero(r.speed), 0.0f, 1.0f), target, r.spoolTime, dt);
        float over = 1.0f;
        if (r.role == RotorRole::Main && r.groundEffect > 0.0f && l.speed > 0.0f) {
            if (const auto hit = ground_below(context, b, hung, l.at, 2.0f * clamp(r.radius, 0.01f, 100.0f)))
                over = rotor_ground_effect(r.radius, l.at.y - hit->point.y, r.groundEffect);
        }
        l.full = clamp(finite_or_zero(r.maxThrust), 0.0f, 1e8f) * l.speed * l.speed * (density / kAirDensity) * over *
                 rotor_inflow_share(axial, r.inflowSpeed);
    };
    for (Lifter& l : mains) measure(l);
    for (Lifter& l : tails) measure(l);
    if (mains.empty()) return;

    float total = 0.0f;
    for (const Lifter& l : mains) total += l.full;

    // ---- collective: the pilot's throttle, or the height the aid holds
    const float height = b.com.y + static_cast<float>(origin.y);
    bool onGround = any_wheel(read, parts, true);
    if (!onGround) onGround = ground_below(context, b, hung, b.com, b.height + 0.15f).has_value();
    const float climb = unit_range(a.climb), rate = clamp(a.climbRate, 0.1f, 50.0f);
    float held = 0.0f;
    if (aid > 0.0f && onGround && climb <= 0.0f) {
        a.holding = false;
        a.holdHeight = height;
    } else if (aid > 0.0f) {
        if (climb != 0.0f || !a.holding) a.holdHeight = height + (climb != 0.0f ? 0.5f * b.velocity.y : 0.0f);
        a.holding = true;
        float want = climb != 0.0f ? climb * rate : clamp(finite_or_zero(a.holdHeight) - height, -rate, rate);
        if (want < -0.3f) {  // it slows down over the ground, so that it lands without a blow
            if (const auto hit = ground_below(context, b, hung, b.com, b.height + 2.0f * rate + 1.0f))
                want = std::max(want, -0.3f - 0.4f * std::max(0.0f, b.com.y - hit->point.y - b.height));
        }
        const float force = b.mass * std::max(0.0f, b.gravity + 2.5f * (want - b.velocity.y)) / std::max(b.up.y, 0.5f);
        if (total > 0.0f) held = saturate(force / total);
        if (!a.engine) {  // autorotation: flat blades keep the rotor turning, pulled only to flare over the ground
            a.holding = false;
            const float reach = b.height + 1.0f + b.velocity.y * b.velocity.y / 12.0f;
            if (!ground_below(context, b, hung, b.com, reach)) held = 0.0f;
        }
    } else {
        a.holding = false;
    }
    const float collective = lerp(throttle, held, aid);

    // ---- what the sticks ask of the body
    float p = unit_range(a.pitch), r = unit_range(a.roll), y = steer;
    const bool mixed = mains.size() >= 3;
    float armX = 0.0f, armZ = 0.0f;
    for (const Lifter& l : mains) {
        armX = std::max(armX, std::fabs(dot(l.at - b.com, b.right)));
        armZ = std::max(armZ, std::fabs(dot(l.at - b.com, b.forward)));
    }
    const float arm = tails.empty() ? 0.0f : -dot(tails.front().at - b.com, b.forward);  // metres it is behind
    const bool tail = arm > 0.1f;  // nearer than that a tail rotor turns nothing, and the main ones give the yaw
    float reaction = 0.0f;         // the yaw torque, to the right, that the main rotors put on the body
    for (const Lifter& l : mains) reaction += l.sign * read.get<Rotor>(l.entity)->torqueRatio * collective * l.full;

    if (aid > 0.0f && !onGround) {
        float byPitch = 0.0f, byRoll = 0.0f, byYaw = 0.0f;
        for (const Lifter& l : mains) {
            const Rotor& rotor = *read.get<Rotor>(l.entity);
            const Vec3 to = l.at - b.com;
            if (mixed) {
                const float x = dot(to, b.right), z = dot(to, b.forward);
                if (armZ > 1e-3f) byPitch += kMixShare * l.full * z * z / armZ;
                if (armX > 1e-3f) byRoll += kMixShare * l.full * x * x / armX;
                byYaw += kMixShare * l.full * rotor.torqueRatio;
            } else {
                const float tilt = det::sin(clamp(rotor.cyclicAngle, 0.0f, 45.0f) * kDegToRad);
                const float by = collective * l.full * tilt * dot(to, b.up) + rotor.hubMoment * l.speed * l.speed;
                byPitch += by;
                byRoll += by;
                byYaw += 0.15f * l.full * rotor.torqueRatio;  // two rotors turning against each other
            }
        }
        const float theta = det::asin(clamp(b.forward.y, -kUpAndDown, kUpAndDown)) * kRadToDeg;
        const float phi = det::atan2(-b.right.y, b.up.y) * kRadToDeg;
        Vec3 ahead{b.forward.x, 0.0f, b.forward.z};
        ahead = length(ahead) > 1e-3f ? normalize(ahead) : Vec3{0, 0, -1};
        const Vec3 aside{-ahead.z, 0.0f, ahead.x};
        const float tilt = clamp(a.maxTilt, 1.0f, 45.0f);
        // Hands off, it leans against the way it drifts until it hovers, and keeps the lean a steady push asks for.
        const float forwards = dot(b.velocity, ahead), sideways = dot(b.velocity, aside);
        const float handsP = 1.0f - saturate(4.0f * std::fabs(p)), handsR = 1.0f - saturate(4.0f * std::fabs(r));
        float trimP = finite_or_zero(a.trim), trimR = finite_or_zero(a.trimRoll);
        if (handsP >= 1.0f && std::fabs(forwards) < 4.0f) trimP = clamp(trimP + 0.4f * forwards * dt, -10.0f, 10.0f);
        if (handsR >= 1.0f && std::fabs(sideways) < 4.0f) trimR = clamp(trimR + 0.4f * sideways * dt, -10.0f, 10.0f);
        a.trim = trimP;
        a.trimRoll = trimR;
        const float brakeP = clamp(2.5f * forwards, -tilt, tilt) * handsP;
        const float brakeR = clamp(2.5f * sideways, -tilt, tilt) * handsR;
        // Short of the thrust that carries the weight, the aid eases the stick off: it gives up speed, not height.
        const float weight = b.mass * b.gravity;
        const float reach = weight > 0.0f ? saturate((total * std::max(b.up.y, 0.0f) / weight - 1.05f) / 0.2f) : 1.0f;
        const float lean = tilt * lerp(1.0f, reach, aid);
        float level = 0.0f;  // the bank that carries the push of the tail rotor
        if (tail && b.gravity > 0.0f) level = -det::atan2(reaction / arm, b.mass * b.gravity) * kRadToDeg;
        const float pitchError = (p * lean + brakeP + trimP - theta) * kDegToRad;
        const float rollError = (r * lean - brakeR - trimR + level - phi) * kDegToRad;
        const float turnRate = -dot(b.spin, b.up);
        const float wantPitch = b.inertia.x * (6.0f * pitchError - 4.5f * dot(b.spin, b.right));
        const float wantRoll = b.inertia.z * (6.0f * rollError - 4.5f * dot(b.spin, b.forward));
        const float wantYaw = b.inertia.y * 4.0f * (steer * clamp(a.yawRate, 1.0f, 360.0f) * kDegToRad - turnRate);
        p = lerp(p, byPitch > 0.0f ? clamp(wantPitch / byPitch, -1.0f, 1.0f) : 0.0f, aid);
        r = lerp(r, byRoll > 0.0f ? clamp(wantRoll / byRoll, -1.0f, 1.0f) : 0.0f, aid);
        if (tail) {
            y = wantYaw;  // Nm: the tail rotors take it below
        } else {
            y = lerp(y, byYaw > 0.0f ? clamp(wantYaw / byYaw, -1.0f, 1.0f) : 0.0f, aid);
        }
    } else if (tail) {
        y = 0.0f;
    }

    // ---- the forces
    for (Lifter& l : mains) {
        const Rotor& rotor = *read.get<Rotor>(l.entity);
        const Vec3 to = l.at - b.com;
        float share = collective;
        if (mixed && collective > 0.0f) {
            if (armZ > 1e-3f) share += kMixShare * p * dot(to, b.forward) / armZ;
            if (armX > 1e-3f) share -= kMixShare * r * dot(to, b.right) / armX;
            if (!tail) share += kMixShare * y * l.sign;
        } else if (!mixed && !tail && mains.size() == 2) {
            share += 0.15f * y * l.sign;
        }
        l.collective = saturate(share);
        const float thrust = l.collective * l.full;
        Vec3 along = l.axis;
        if (!mixed) {
            const float lean = det::sin(clamp(rotor.cyclicAngle, 0.0f, 45.0f) * kDegToRad);
            along = normalize(l.axis + l.right * (lean * r) + l.back * (lean * p));
        }
        if (thrust > 0.0f) context.physics.apply_force_at_point(world, b.entity, along * thrust, l.at);
        if (!a.engine) {  // stopped, the turning disc holds back the air that comes up through it
            const float axial = dot(b.velocity_at(l.at) - wind, l.axis);
            if (axial < 0.0f) {
                const float radius = clamp(rotor.radius, 0.01f, 100.0f);
                const float drag =
                    0.5f * density * kDiscDrag * kPi * radius * radius * axial * axial * l.speed * l.speed;
                const Vec3 force = clipped(b, l.axis * drag, l.at, -axial, dt, mains.size());
                if (force != Vec3{}) context.physics.apply_force_at_point(world, b.entity, force, l.at);
            }
        }
        Vec3 torque = l.axis * (-l.sign * clamp(rotor.torqueRatio, 0.0f, 10.0f) * thrust);
        const float turning = l.speed * l.speed;
        if (!mixed) {
            const float hub = clamp(rotor.hubMoment, 0.0f, 1e8f) * turning;
            torque = torque + b.right * (p * hub) + b.forward * (r * hub);
        }
        const float damping = clamp(rotor.damping, 0.0f, 1e8f) * turning;
        if (damping > 0.0f) {  // never more than stops the turning in one step
            const float pitching = std::min(damping, b.inertia.x / dt), rolling = std::min(damping, b.inertia.z / dt);
            torque =
                torque - b.right * (pitching * dot(b.spin, b.right)) - b.forward * (rolling * dot(b.spin, b.forward));
        }
        if (length(torque) > 0.0f) context.physics.apply_torque(world, b.entity, finite_or_zero(torque));
        l.thrust = thrust;
    }

    if (tail) {  // several tail rotors share the push
        float main = 0.0f;
        for (const Lifter& m : mains) main += m.sign * read.get<Rotor>(m.entity)->torqueRatio * m.collective * m.full;
        float most = 0.0f;
        for (const Lifter& l : tails) most += l.full;
        // Raw, the pedals turn around what cancels the torque of the main rotor (as the mixing of a real one does).
        const float raw = main / arm - steer * 0.5f * most;
        const float helped = aid > 0.0f && !onGround ? (main - y) / arm : raw;
        const float wanted = lerp(raw, helped, aid);
        for (Lifter& l : tails) {
            const float facing = dot(l.axis, b.right);
            float push = 0.0f;
            if (l.full > 0.0f && std::fabs(facing) > 0.1f) push = clamp(wanted * (l.full / most), -l.full, l.full);
            l.collective = l.full > 0.0f ? clamp(push / (l.full * (facing < 0.0f ? -1.0f : 1.0f)), -1.0f, 1.0f) : 0.0f;
            l.thrust = l.collective * l.full;
            if (l.thrust != 0.0f) context.physics.apply_force_at_point(world, b.entity, l.axis * l.thrust, l.at);
        }
    }
}

class AirFamily final : public VehicleFamily {
public:
    void before_step(const VehicleContext& context, std::vector<WheelConstraint>& wheels) override;
    void after_step(const VehicleContext& context) override;
    bool describe(const World& world, const Physics& physics, Entity e, Json& out) const override;
};

void AirFamily::before_step(const VehicleContext& context, std::vector<WheelConstraint>&) {
    World& world = context.world;
    const World& read = world;
    const float dt = context.dt;

    // What flies, by the body it pushes: (body, part), a body's Aircraft standing for itself.
    std::vector<std::pair<Entity, Entity>> found;
    const auto add = [&](Entity part) {
        if (read.pending_destroy(part) || !read.active_in_hierarchy(part)) return;
        Entity body = part;
        while (body != kNullEntity && !read.get<RigidBody3D>(body)) body = read.parent(body);
        if (body != kNullEntity) found.emplace_back(body, part);
    };
    world.each<AeroSurface>([&](Entity e, AeroSurface&) { add(e); });
    world.each<Rotor>([&](Entity e, Rotor&) { add(e); });
    world.each<Aircraft>([&](Entity e, Aircraft&) { add(e); });
    if (found.empty()) return;
    std::sort(found.begin(), found.end(), [](const auto& x, const auto& y) {
        return std::tuple(x.first.bits(), x.second.bits()) < std::tuple(y.first.bits(), y.second.bits());
    });
    found.erase(std::unique(found.begin(), found.end()), found.end());

    // The pilots first: a vehicle that no other family reads (no wheels, nothing that pushes it) reads its pedals here.
    for (std::size_t i = 0; i < found.size(); ++i) {
        const Entity e = found[i].first;
        if (i > 0 && found[i - 1].first == e) continue;
        if (Aircraft* a = world.get<Aircraft>(e)) read_pilot(context.inputs.of(e), *a);
        const Vehicle* v = read.get<Vehicle>(e);
        if (v && v->kind == VehicleKind::Wheeled && !carries_thrust(read, e) &&
            !any_wheel(read, parts_of(read, e), false))
            vehicle_read_inputs(context.inputs.of(e), *world.get<Vehicle>(e));
    }
    if (!(dt > 0.0f)) return;

    const SceneSettings& settings = read.settings();
    const DVec3& origin = read.origin();
    for (std::size_t first = 0, last = 0; first < found.size(); first = last) {
        const Entity e = found[first].first;
        while (last < found.size() && found[last].first == e) ++last;
        const std::optional<Body> body = body_of(read, e);
        if (!body) continue;
        const Body& b = *body;
        const Aircraft* pilot = read.get<Aircraft>(e);
        // Without an Aircraft there is no aid, no fuselage drag and the air of height 0.
        Aircraft a;
        if (pilot)
            a = *pilot;
        else
            a.aid = 0.0f;
        const Vehicle* driver = driver_of(read, e);
        const float steer = driver ? unit_range(driver->steer) : 0.0f;
        const Vec3 where = b.com + Vec3{float(origin.x), float(origin.y), float(origin.z)};
        const Vec3 wind = finite_or_zero(scene_wind_at(settings, where, double(read.time())));
        const float density = air_density(a.airDensity, pilot ? a.scaleHeight : 0.0f, where.y);
        const Vec3 air = b.velocity - wind;
        const float speed = length(air);

        std::vector<Entity> surfaces;
        std::vector<Lifter> mains, tails;
        for (std::size_t i = first; i < last; ++i) {
            const Entity part = found[i].second;
            if (read.get<AeroSurface>(part)) surfaces.push_back(part);
            if (const Rotor* r = read.get<Rotor>(part)) {
                Lifter l;
                l.entity = part;
                (r->role == RotorRole::Main ? mains : tails).push_back(l);
            }
        }
        const std::vector<Entity> parts = parts_of(read, e);
        a.sideslip = speed > 1.0f ? det::atan2(dot(air, b.right), std::fabs(dot(air, b.forward))) * kRadToDeg : 0.0f;
        a.angleOfAttack = speed > 1.0f ? det::atan2(-dot(air, b.up), dot(air, b.forward)) * kRadToDeg : 0.0f;

        Sticks sticks{unit_range(a.pitch), unit_range(a.roll), steer, saturate(finite_or_zero(a.flaps))};
        if (pilot && mains.empty() && !surfaces.empty()) sticks = fly_plane(read, b, parts, a, steer, air, dt);

        bool stalled = false;
        for (const Entity part : surfaces) {
            const AeroSurface& s = *read.get<AeroSurface>(part);
            const Mat4 m = read.world_matrix(part);
            const Vec3 at = m.transform_point({0, 0, 0});
            const Vec3 ahead = normalize(m.transform_point({0, 0, -1}) - at);
            const Vec3 normal = normalize(m.transform_point({0, 1, 0}) - at);
            // Which way the flap goes for the control to do what it says: by the torque of the surface's lift.
            const Vec3 torque = cross(at - b.com, normal);
            float asked = 0.0f, sense = 0.0f;
            switch (s.control) {
                case SurfaceControl::Pitch: asked = sticks.pitch, sense = dot(torque, b.right); break;
                case SurfaceControl::Roll: asked = sticks.roll, sense = dot(torque, b.forward); break;
                case SurfaceControl::Yaw: asked = sticks.yaw, sense = -dot(torque, b.up); break;
                case SurfaceControl::Flaps: asked = sticks.flaps, sense = 1.0f; break;
                case SurfaceControl::None: break;
            }
            const float control = asked * (sense < 0.0f ? -1.0f : 1.0f) * clamp(s.deflection, 0.0f, 90.0f);
            const Vec3 flow = b.velocity_at(at) - wind;
            const float vf = dot(flow, ahead), vn = dot(flow, normal);
            const float through = std::sqrt(vf * vf + vn * vn);
            const float angle = through > kStillAir ? det::atan2(-vn, vf) * kRadToDeg : 0.0f;
            float lift = 0.0f, drag = 0.0f;
            bool broken = false;
            if (through > kStillAir) {
                const SurfaceCoefficients c = surface_coefficients(s, angle, control);
                const Vec3 along = (ahead * vf + normal * vn) * (1.0f / through);
                const Vec3 across = (normal * vf - ahead * vn) * (1.0f / through);
                const float pressure = 0.5f * density * through * through * clamp(s.area, 0.0f, 10000.0f);
                const Vec3 force =
                    clipped(b, (across * c.lift - along * c.drag) * pressure, at, through, dt, surfaces.size());
                if (force != Vec3{}) context.physics.apply_force_at_point(world, b.entity, force, at);
                lift = dot(force, across);
                drag = -dot(force, along);
                broken = c.stalled && through > kFlying;
            }
            stalled = stalled || broken;
            if (s.angleOfAttack != angle || s.lift != lift || s.dragForce != drag || s.controlAngle != control ||
                s.stalled != broken) {
                AeroSurface& out = *world.get<AeroSurface>(part);
                out.angleOfAttack = angle;
                out.lift = lift;
                out.dragForce = drag;
                out.controlAngle = control;
                out.stalled = broken;
            }
        }

        if (!mains.empty() || !tails.empty()) {
            fly_rotors(context, b, parts, a, driver, wind, density, mains, tails);
            for (const std::vector<Lifter>* set : {&mains, &tails})
                for (const Lifter& l : *set) {
                    const Rotor& r = *read.get<Rotor>(l.entity);
                    const float angle = std::fmod(finite_or_zero(r.spinAngle) + l.speed * 1700.0f * dt, 360.0f);
                    if (r.speed == l.speed && r.collective == l.collective && r.thrust == l.thrust &&
                        r.spinAngle == angle)
                        continue;
                    // The visual turns by as much as the rotor did, on top of whatever yaw it was given.
                    const Entity visual = r.visual;
                    const float by = l.speed * 1700.0f * dt * l.sign;
                    if (by != 0.0f && !visual.is_null() && visual != l.entity && read.alive(visual) &&
                        !read.get<RigidBody3D>(visual) && read.get<Transform>(visual)) {
                        Transform& t = *world.get<Transform>(visual);
                        t.rotation.y = std::fmod(finite_or_zero(t.rotation.y) + by, 360.0f);
                    }
                    Rotor& out = *world.get<Rotor>(l.entity);
                    out.speed = l.speed;
                    out.collective = l.collective;
                    out.thrust = l.thrust;
                    out.spinAngle = angle;
                }
        }

        if (!pilot) continue;
        if (speed > kStillAir && a.dragArea > 0.0f) {
            const Vec3 drag =
                clipped(b, air * (-0.5f * density * clamp(a.dragArea, 0.0f, 1000.0f) * speed), b.com, speed, dt, 1);
            context.physics.apply_force_at_point(world, b.entity, drag, b.com);
        }
        a.airspeed = speed;
        a.altitude = where.y;
        a.stalled = stalled;
        const Aircraft& was = *pilot;
        if (was.airspeed != a.airspeed || was.altitude != a.altitude || was.angleOfAttack != a.angleOfAttack ||
            was.sideslip != a.sideslip || was.holdHeight != a.holdHeight || was.trim != a.trim ||
            was.trimRoll != a.trimRoll || was.stalled != a.stalled || was.holding != a.holding)
            *world.get<Aircraft>(e) = std::move(a);
    }
}

void AirFamily::after_step(const VehicleContext& context) {
    World& world = context.world;
    const World& read = world;
    std::vector<Entity> pilots;
    world.each<Aircraft>([&](Entity e, Aircraft&) { pilots.push_back(e); });
    for (const Entity e : pilots) {
        const Vehicle* v = read.get<Vehicle>(e);
        const std::optional<Body> b = body_of(read, e);
        if (!v || !b || any_wheel(read, parts_of(read, e), false)) continue;
        const float speed = finite_or_zero(dot(b->velocity, b->forward));
        if (v->speed != speed) world.get<Vehicle>(e)->speed = speed;
    }
}

bool AirFamily::describe(const World& world, const Physics& physics, Entity e, Json& out) const {
    const Vehicle* v = world.get<Vehicle>(e);
    if (!v || !carries_aircraft(world, e)) return false;
    const Aircraft* a = world.get<Aircraft>(e);
    // A car, a boat or a hovercraft with a spoiler stays what it is: it only gets the list of what the air pushes.
    const bool flies = a || (v->kind == VehicleKind::Wheeled && !any_wheel(world, parts_of(world, e), false));
    if (flies) {
        out["kind"] = "aircraft";
        out["speed"] = round3(v->speed);
        out["speedKmh"] = round3(v->speed * 3.6f);
        out["sleeping"] = physics.sleeping3d(e);
    }
    if (a) {
        out["airspeed"] = round3(a->airspeed);
        out["altitude"] = round3(a->altitude);
        out["angleOfAttack"] = round3(a->angleOfAttack);
        out["sideslip"] = round3(a->sideslip);
        out["stalled"] = a->stalled;
        out["inputs"] = {{"throttle", round3(v->throttle)},
                         {"brake", round3(v->brake)},
                         {"steer", round3(v->steer)},
                         {"pitch", round3(a->pitch)},
                         {"roll", round3(a->roll)},
                         {"flaps", round3(a->flaps)},
                         {"climb", round3(a->climb)},
                         {"engine", a->engine},
                         {"arcade", a->arcade},
                         {"aimYaw", round3(a->aimYaw)},
                         {"aimPitch", round3(a->aimPitch)}};
    }
    Json surfaces = Json::array(), rotors = Json::array(), propellers = Json::array();
    bool lifting = false, turning = false, pushing = false;
    for (const Entity part : parts_of(world, e)) {
        const std::string& name = world.info(part).name;
        if (const AeroSurface* s = world.get<AeroSurface>(part)) {
            lifting = true;
            surfaces.push_back({{"id", world.id_of(part)},
                                {"name", name},
                                {"angleOfAttack", round3(s->angleOfAttack)},
                                {"lift", round3(s->lift)},
                                {"drag", round3(s->dragForce)},
                                {"controlAngle", round3(s->controlAngle)},
                                {"stalled", s->stalled}});
        }
        if (const Rotor* r = world.get<Rotor>(part)) {
            lifting = true;
            turning = turning || r->maxThrust > 0.0f;
            rotors.push_back({{"id", world.id_of(part)},
                              {"name", name},
                              {"speed", round3(r->speed)},
                              {"collective", round3(r->collective)},
                              {"thrust", round3(r->thrust)}});
        }
        if (const Propeller* p = world.get<Propeller>(part)) {
            pushing = pushing || p->maxThrust > 0.0f;
            propellers.push_back({{"id", world.id_of(part)},
                                  {"name", name},
                                  {"power", round3(p->power)},
                                  {"thrust", round3(p->thrust)}});
        }
    }
    if (!flies) {
        if (!surfaces.empty()) out["surfaces"] = std::move(surfaces);
        if (!rotors.empty()) out["rotors"] = std::move(rotors);
        return true;
    }
    Json why = Json::array();
    const RigidBody3D* body = world.get<RigidBody3D>(e);
    if (!world.active_in_hierarchy(e)) why.push_back("the entity is inactive");
    if (!body)
        why.push_back("the entity has no RigidBody3D: add a dynamic one with the aircraft's mass");
    else if (body->type != BodyType::Dynamic)
        why.push_back("RigidBody3D.type is not \"dynamic\"");
    if (!lifting) why.push_back("nothing lifts it: add a child with an AeroSurface or a Rotor");
    if (turning && a && !a->engine) why.push_back("Aircraft.engine is false: the rotors only autorotate");
    if (turning && a && a->aid > 0.0f && a->climb <= 0.0f && !a->holding)
        why.push_back("on the ground: Aircraft.climb above 0 takes off");
    if (turning && (!a || a->aid <= 0.0f) && v->throttle <= 0.0f)
        why.push_back("no aid: Vehicle.throttle is the collective, and it is 0");
    if (!turning && pushing && v->throttle <= 0.0f) why.push_back("no throttle");
    out["why"] = std::move(why);
    out["surfaces"] = std::move(surfaces);
    out["rotors"] = std::move(rotors);
    out["propellers"] = std::move(propellers);
    return true;
}

}  // namespace

std::unique_ptr<VehicleFamily> make_air_vehicle_family() { return std::make_unique<AirFamily>(); }

}  // namespace fa
