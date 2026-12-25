// FollowCamera (fa/runtime/follow_camera_system.h).
#include "fa/runtime/follow_camera_system.h"

#include <algorithm>
#include <cmath>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/det_math.h"
#include "fa/physics/physics.h"
#include "fa/platform/input.h"
#include "fa/scene/components.h"
#include "fa/scene/follow_camera.h"

namespace fa {

namespace {

constexpr float kDegrees = 57.29577951308232f;
constexpr float kJump = 20.0f;      // m in a step: a teleport, not a move
constexpr float kMostTrail = 3.0f;  // m the followed point may be from the target

float finite(float v, float fallback = 0.0f) { return std::isfinite(v) ? v : fallback; }

// An angle difference in -180..180.
float wrap(float degrees) {
    if (!std::isfinite(degrees)) return 0.0f;
    degrees = std::fmod(degrees, 360.0f);
    if (degrees > 180.0f) degrees -= 360.0f;
    if (degrees < -180.0f) degrees += 360.0f;
    return degrees;
}

// A critically damped spring taking `error` to zero in about `seconds`.
void spring(float& error, float& speed, float seconds, float dt) {
    if (!(seconds > 0.001f)) {
        error = speed = 0.0f;
        return;
    }
    const float omega = 2.0f / seconds;
    const float decay = float(det::exp(double(-omega * dt)));
    const float pull = (speed + omega * error) * dt;
    speed = finite((speed - omega * pull) * decay);
    error = finite((error + pull) * decay);
}

// The share of the way to a goal that a step of `dt` covers, for a lag of `seconds`.
float eased(float seconds, float dt) {
    return seconds > 0.001f ? 1.0f - float(det::exp(double(-3.0f * dt / seconds))) : 1.0f;
}

// `v` (right, up, back) turned by the heading, then pitched: a positive pitch lifts the front, so what is behind goes down.
Vec3 turned(Vec3 v, float heading, float pitch) {
    const float cp = det::cos(pitch / kDegrees), sp = det::sin(pitch / kDegrees);
    const float ch = det::cos(heading / kDegrees), sh = det::sin(heading / kDegrees);
    const float y = v.y * cp - v.z * sp;
    const float z = v.y * sp + v.z * cp;
    return {v.x * ch + z * sh, y, -v.x * sh + z * ch};
}

void turn_by_input(FollowCamera& fc, const Input& input, float dt) {
    if (!fc.inputActions.is_object() || fc.inputActions.empty()) return;
    int player = -1;
    if (const auto it = fc.inputActions.find("player"); it != fc.inputActions.end() && it->is_number())
        player = int(std::clamp(it->get<double>(), 0.0, 16.0));
    const auto value = [&](const char* key) {
        const auto it = fc.inputActions.find(key);
        if (it == fc.inputActions.end() || !it->is_string()) return 0.0f;
        const std::string action = it->get<std::string>();
        return finite(player >= 0 ? input.player_action_value(player, action) : input.action_value(action));
    };
    const float speed = std::max(fc.orbitSpeed, 0.0f) * dt;
    fc.yaw = wrap(fc.yaw + (value("left") - value("right")) * speed);
    fc.pitch = std::clamp(fc.pitch + (value("down") - value("up")) * speed, -80.0f, 80.0f);
}

// The body the target is part of: the camera's cast passes through it and its children.
Entity body_of(const World& world, Entity target) {
    int depth = 0;
    for (Entity e = target; !e.is_null() && depth < 64; e = world.parent(e), ++depth)
        if (world.get<RigidBody3D>(e) || world.get<CharacterController3D>(e)) return e;
    return target;
}

void follow(World& world, Physics& physics, const Input& input, Entity cam, FollowCamera& fc, float dt) {
    const Entity target = fc.target;
    if (target.is_null() || target == cam || !world.alive(target)) {
        fc.started = false;
        return;
    }
    const Mat4 tm = world.world_matrix(target);
    const Vec3 focus = tm.translation();
    if (!std::isfinite(focus.x) || !std::isfinite(focus.y) || !std::isfinite(focus.z)) return;
    Vec3 forward = tm.transform_dir({0.0f, 0.0f, -1.0f});
    forward = length_sq(forward) > 1e-12f ? normalize(forward) : Vec3{0.0f, 0.0f, -1.0f};
    const bool first = !fc.started || fc.followed != target;
    fc.followed = target;

    // How the target moves. A jump (a teleport, the floating origin) says nothing about its speed.
    bool jumped = false;
    Vec3 changed{};
    if (first) {
        fc.velocity = fc.arm = fc.armSpeed = fc.angleSpeed = fc.leadSpeed = {};
    } else {
        const Vec3 moved = focus - fc.lastTarget;
        jumped = !(length(moved) <= kJump);
        if (!jumped) {
            const Vec3 now = moved * (1.0f / dt);
            changed = now - fc.velocity;
            fc.velocity = now;
            if (length(changed) > 30.0f) changed = {};  // no vehicle does that in a step: it was placed
        }
    }
    fc.lastTarget = focus;
    const float speed = length(fc.velocity);
    const Vec3 flat{fc.velocity.x, 0.0f, fc.velocity.z};
    const float flatSpeed = length(flat);

    if (fc.mode == FollowMode::Orbit) turn_by_input(fc, input, dt);

    // Where it looks from: the heading and pitch it goes to.
    float heading = first ? 0.0f : fc.angles.x;
    float pitch = 0.0f;
    if (fc.mode == FollowMode::Chase) {
        // Nose up or down, the target has no heading of its own: the last one stays (angles.x has the yaw in it).
        heading = forward.x * forward.x + forward.z * forward.z > 0.04f ? det::atan2(-forward.x, -forward.z) * kDegrees
                                                                        : heading - (first ? 0.0f : fc.yaw);
        if (fc.velocityHeading > 0.0f && flatSpeed > 2.0f) {
            const float along = det::atan2(-flat.x, -flat.z) * kDegrees;
            // Moving backwards is not a drift: the blend goes away before the side it turns to could flip.
            const float off = wrap(along - heading);
            const float drift = std::clamp((150.0f - std::fabs(off)) / 60.0f, 0.0f, 1.0f);
            heading += off * drift * std::clamp(fc.velocityHeading, 0.0f, 1.0f);
        }
        heading = wrap(heading + fc.yaw);
        if (fc.followPitch) pitch = det::asin(std::clamp(forward.y, -1.0f, 1.0f)) * kDegrees;
    } else if (fc.mode == FollowMode::Orbit) {
        heading = wrap(fc.yaw);
        pitch = -std::clamp(fc.pitch, -80.0f, 80.0f);
    } else {
        heading = 0.0f;
    }

    if (first) {
        fc.angles.x = heading;
        fc.angles.y = pitch;
    } else {
        float headingError = wrap(fc.angles.x - heading), pitchError = wrap(fc.angles.y - pitch);
        spring(headingError, fc.angleSpeed.x, fc.turnSmoothing, dt);
        spring(pitchError, fc.angleSpeed.y, fc.turnSmoothing, dt);
        fc.angles.x = wrap(heading + headingError);
        fc.angles.y = wrap(pitch + pitchError);
        // The followed point keeps its own speed when the target's changes, then springs back.
        fc.armSpeed = fc.armSpeed - changed;
        spring(fc.arm.x, fc.armSpeed.x, fc.smoothing, dt);
        spring(fc.arm.y, fc.armSpeed.y, fc.heightSmoothing, dt);
        spring(fc.arm.z, fc.armSpeed.z, fc.smoothing, dt);
        if (const float trail = length(fc.arm); trail > kMostTrail) fc.arm = fc.arm * (kMostTrail / trail);
    }

    Vec3 lead = flat * std::max(fc.lookAhead, 0.0f);
    if (const float l = length(lead); l > std::max(fc.maxLookAhead, 0.0f))
        lead = lead * (std::max(fc.maxLookAhead, 0.0f) / l);
    if (first) {
        fc.lead = lead;
    } else {
        Vec3 error = fc.lead - lead;
        const float seconds = std::max(fc.turnSmoothing, 0.1f);
        spring(error.x, fc.leadSpeed.x, seconds, dt);
        spring(error.y, fc.leadSpeed.y, seconds, dt);
        spring(error.z, fc.leadSpeed.z, seconds, dt);
        fc.lead = lead + error;
    }

    const Vec3 origin = focus + fc.arm + fc.lookOffset;
    const Vec3 arm = fc.mode == FollowMode::Fixed ? fc.offset : turned(fc.offset, fc.angles.x, fc.angles.y);
    const Vec3 wanted = focus + fc.arm + arm;
    Vec3 out = wanted - origin;
    const float full = length(out);
    out = full > 1e-4f ? out * (1.0f / full) : Vec3{0.0f, 0.0f, 1.0f};

    // Comes closer instead of going through what is in the way.
    float hard = full, soft = full;
    if (fc.avoidObstacles && full > 0.01f) {
        RaycastOptions options;
        options.mask = fc.collisionMask;
        options.ignore = body_of(world, target);
        CastShape shape;
        shape.radius = std::max(fc.radius, 0.01f);
        if (const auto hit = physics.shape_cast3d(world, shape, origin, wanted, options))
            hard = std::min(full, std::max(hit->distance, 0.0f));
        // A wider sphere sees it coming, so the camera starts moving before it has to.
        shape.radius *= 2.5f;
        if (const auto hit = physics.shape_cast3d(world, shape, origin, wanted, options))
            if (hit->distance > shape.radius) soft = std::min(full, hit->distance + shape.radius);
    }
    const float goal = std::min(hard, soft);
    float distance = first ? goal : fc.angles.z;
    distance += (goal - distance) * eased(goal < distance ? 0.2f : fc.returnSmoothing, dt);
    distance = finite(std::clamp(distance, 0.0f, hard), hard);
    fc.angles.z = distance;

    const Vec3 at = origin + out * distance;
    Vec3 look = origin + fc.lead - at;
    if (!(length_sq(look) > 1e-8f)) look = out * -1.0f;
    const Entity parent = world.parent(cam);
    Vec3 place = at;
    if (!parent.is_null()) {
        const Mat4 inverse = world.world_matrix(parent).inverse();
        place = inverse.transform_point(at);
        look = inverse.transform_dir(look);
    }
    look = normalize(look);
    if (Transform* t = world.get<Transform>(cam)) {
        t->position = place;
        if (look.x * look.x + look.z * look.z > 1e-8f) t->rotation.y = det::atan2(-look.x, -look.z) * kDegrees;
        t->rotation.x = det::asin(std::clamp(look.y, -1.0f, 1.0f)) * kDegrees;
        t->rotation.z = 0.0f;
    }
    if (Camera* c = world.get<Camera>(cam); c && (fc.speedFov != 0.0f || fc.baseFov > 0.0f)) {
        if (!(fc.baseFov > 0.0f)) fc.baseFov = c->fov;
        const float share = std::clamp(speed / std::max(fc.speedFovAt, 1.0f), 0.0f, 1.0f);
        const float fov = std::clamp(fc.baseFov + fc.speedFov * share, 10.0f, 160.0f);
        c->fov += (fov - c->fov) * eased(first ? 0.0f : 0.5f, dt);
    }
    fc.started = true;
    if (first || jumped) world.interp_teleport(cam);
}

}  // namespace

void update_follow_cameras(World& world, Physics& physics, const EntityInputs& inputs, float dt) {
    if (!(dt > 0.0f) || world.count<FollowCamera>() == 0) return;
    std::vector<Entity> cameras;  // the casts must not run inside the walk over the components
    world.each<FollowCamera>([&](Entity e, FollowCamera&) {
        if (world.active_in_hierarchy(e)) cameras.push_back(e);
    });
    for (const Entity e : cameras)
        if (FollowCamera* fc = world.get<FollowCamera>(e)) follow(world, physics, inputs.of(e), e, *fc, dt);
}

}  // namespace fa
