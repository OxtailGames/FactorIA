// XRLocomotion: what moves the XROrigin. Teleport, turns, smooth movement, climbing, the capsule that follows the
// head, and the comfort vignette.
#include <algorithm>

#include "fa/core/det_math.h"
#include "fa/physics/nav.h"
#include "fa/physics/physics.h"
#include "fa/platform/input.h"
#include "fa/scene/screen_fx.h"
#include "fa/scene/xr_origin.h"
#include "xr_interaction_common.h"
#include "xr_play.h"

namespace fa::xrkit {
namespace {

constexpr int kArcSteps = 90;
constexpr float kArcSeconds = 1.0f / 30.0f;

float yaw_of(Quat q) {
    const Vec3 f = q.rotate({0, 0, -1});
    return degrees(det::atan2(-f.x, -f.z));
}

Vec3 flat(Vec3 v) { return {v.x, 0.0f, v.z}; }

// The stick of one hand: x = right, y = forward. Zero without a controller.
Vec2 stick_of(const Frame& frame, XrSide side) {
    const xr::Tracking& tracking = frame.ctx.input.xr_tracking();
    if (tracking.state == xr::SessionState::Off) return {0, 0};
    const xr::HandState& hand = tracking.hands[static_cast<std::size_t>(side)];
    return hand.source == xr::HandSource::Controller ? hand.controls.stick : Vec2{0, 0};
}

Vec3 head_position(const World& world, Entity origin) {
    const Entity head = xr_head_camera(world, origin);
    return world.world_position(head == kNullEntity ? origin : head);
}

// Turns the origin about the head, so the player stays where they are and faces elsewhere.
void turn_about_head(World& world, Entity origin, float yawDegrees) {
    const Vec3 head = head_position(world, origin);
    const Vec3 at = world.world_position(origin);
    const Quat turn = Quat::axis_angle_deg({0, 1, 0}, yawDegrees);
    const Vec3 arm = turn.rotate(flat(at - head));
    set_world_pose(world, origin, {head.x + arm.x, at.y, head.z + arm.z}, turn * world_rotation(world, origin));
}

bool may_land(Frame& frame, const XRLocomotion& l, Entity origin, const RaycastHit& hit) {
    World& world = frame.ctx.world;
    const World& read = world;
    if (hit.normal.y < det::cos(radians(clamp(l.maxSlope, 0.0f, 90.0f))) - 1e-4f) return false;
    if (l.teleportMask != -1) {
        const Collider3D* c = read.get<Collider3D>(hit.entity);
        const int layer = c ? c->layer : 0;
        if (layer < 0 || layer > 31 || (static_cast<std::uint32_t>(l.teleportMask) & (1u << layer)) == 0u)
            return false;
    }
    if (l.teleportTags.is_array() && !l.teleportTags.empty()) {
        bool tagged = false;
        for (Entity p = hit.entity; p != kNullEntity && !tagged; p = read.parent(p))
            for (const Json& tag : l.teleportTags)
                tagged = tagged || (tag.is_string() && read.has_tag(p, tag.get<std::string>()));
        if (!tagged) return false;
    }
    if (l.navMesh) {
        const Result<NavPath> path =
            frame.ctx.physics.nav_find_path(world, read.world_position(origin), hit.point);
        if (!path || !path->found) return false;
    }
    // Room to stand: a small sphere above the point, clear of everything solid.
    const CharacterController3D* body = read.get<CharacterController3D>(origin);
    const float radius = body ? body->radius : 0.2f;
    const std::int32_t mask = body ? body->mask : -1;
    for (Entity e : frame.ctx.physics.overlap_sphere3d(world, hit.point + Vec3{0, radius + 0.08f, 0}, radius, mask)) {
        const Collider3D* c = read.get<Collider3D>(e);
        if (!c || c->isTrigger || is_below(read, e, origin)) continue;
        bool held = false;
        for (const auto& [grabber, hand] : frame.hands) held = held || read.get<XRGrabber>(grabber)->held == e;
        if (!held) return false;
    }
    return true;
}

// The arc from the hand: where it lands and whether one may go there.
void aim_arc(Frame& frame, XRLocomotion& l, Entity origin, Vec3 from, Vec3 direction) {
    Vec3 point = from, velocity = direction * l.arcSpeed;
    const Vec3 gravity{0, -9.81f, 0};
    l.aimValid = false;
    RaycastOptions options;
    options.ignore = origin;
    options.ignoreTriggers = true;
    for (int i = 0; i < kArcSteps; ++i) {
        const Vec3 next = point + velocity * kArcSeconds + gravity * (0.5f * kArcSeconds * kArcSeconds);
        velocity += gravity * kArcSeconds;
        const Vec3 segment = next - point;
        const float d = length(segment);
        if (d > 1e-5f) {
            const auto hit =
                frame.ctx.physics.raycast3d(frame.ctx.world, point, segment * (1.0f / d), d, options);
            if (hit) {
                l.aimPoint = hit->point;
                l.aimValid = may_land(frame, l, origin, *hit);
                return;
            }
        }
        point = next;
    }
    l.aimPoint = point;
}

void place_marker(World& world, const XRLocomotion& l) {
    if (l.marker == kNullEntity || !world.alive(l.marker)) return;
    const bool show = l.aiming && l.aimValid;
    if (std::as_const(world).info(l.marker).active != show)
        world.unedited([&] { world.set_active(l.marker, show); });
    if (show) set_world_pose(world, l.marker, l.aimPoint, Quat::axis_angle_deg({0, 1, 0}, l.aimYaw));
}

void screen_fade(World& world, Entity camera, float seconds, bool in) {
    ScreenFxOptions options = screen_fx_defaults(ScreenFxKind::Fade);
    options.duration = seconds;
    options.color = {0, 0, 0, 1};
    options.fadeIn = in;
    (void)screen_fx_start(world, camera, options);
}

void teleport(Frame& frame, XRLocomotion& l, Entity origin, Vec3 point, bool turned, float yaw) {
    World& world = frame.ctx.world;
    if (turned) {
        const Entity head = xr_head_camera(world, origin);
        const float now = yaw_of(world_rotation(world, head == kNullEntity ? origin : head));
        turn_about_head(world, origin, yaw - now);
    }
    const Vec3 offset = flat(head_position(world, origin) - world.world_position(origin));
    world.set_world_position(origin, point - offset);
    if (std::as_const(world).get<CharacterController3D>(origin)) {
        CharacterController3D& body = *world.get<CharacterController3D>(origin);
        const Vec3 local = world_rotation(world, origin).conjugate().rotate(offset);
        body.center = {local.x, body.center.y, local.z};
        body.velocity = {};
    }
    l.fallSpeed = 0.0f;
    l.blocked = false;
    if (l.fade > 0.0f) screen_fade(world, xr_head_camera(world, origin), l.fade, true);
    notify(world, "onTeleport", "teleport", origin, kNullEntity,
           Json::array({round_to(point.x, 0.001f), round_to(point.y, 0.001f), round_to(point.z, 0.001f)}));
}

// The capsule goes where the head went; what a wall keeps it from doing is given back by `wall`.
void follow_head(Frame& frame, XRLocomotion& l, Entity origin) {
    World& world = frame.ctx.world;
    const World& read = world;
    const Entity camera = xr_head_camera(read, origin);
    if (camera == kNullEntity) return;
    const Vec3 at = read.world_position(origin);
    const Quat turn = world_rotation(read, origin);
    const Vec3 head = turn.conjugate().rotate(read.world_position(camera) - at);
    {
        const CharacterController3D& body = *read.get<CharacterController3D>(origin);
        const float height = clamp(head.y + 0.1f, body.radius * 2.0f, 3.0f);
        if (std::fabs(height - body.height) > 0.02f || std::fabs(body.center.y - body.height * 0.5f) > 0.02f) {
            CharacterController3D& changed = *world.get<CharacterController3D>(origin);
            changed.height = height;
            changed.center.y = height * 0.5f;
        }
    }
    const Vec3 before = read.get<CharacterController3D>(origin)->center;
    const Vec3 follow = turn.rotate(Vec3{head.x - before.x, 0.0f, head.z - before.z});
    if (length(follow) < 1e-4f && !l.blocked) return;
    const auto result = frame.ctx.physics.move_character(world, origin, follow);
    if (!result) return;
    const Vec3 moved = flat(result->moved);
    world.set_world_position(origin, at);  // the head has moved already: only the capsule follows
    const Vec3 rest = follow - moved;
    CharacterController3D& body = *world.get<CharacterController3D>(origin);
    bool blocked = false;
    if (length(rest) > 0.01f && l.wall == XrWall::Push) {
        body.center = {head.x, body.center.y, head.z};
        world.set_world_position(origin, at - rest);
    } else {
        const Vec3 local = turn.conjugate().rotate(moved);
        body.center = {before.x + local.x, body.center.y, before.z + local.z};
        blocked = l.wall == XrWall::Fade && length(rest) > 0.1f;
    }
    if (blocked != l.blocked) {
        l.blocked = blocked;
        screen_fade(world, camera, 0.15f, !blocked);
    }
}

}  // namespace

void step_locomotion(Frame& frame) {
    World& world = frame.ctx.world;
    const World& read = world;
    const Entity origin = xr_active_origin(read);
    if (origin == kNullEntity || !read.get<XRLocomotion>(origin) || !read.active_in_hierarchy(origin)) return;
    if (!read.get<XRLocomotion>(origin)->enabled) return;
    XRLocomotion& l = *world.get<XRLocomotion>(origin);
    const float dt = frame.ctx.dt;
    const Vec3 startAt = read.world_position(origin);
    const Quat startTurn = world_rotation(read, origin);

    if (l.recentre) {
        l.recentre = false;
        const Entity camera = xr_head_camera(read, origin);
        if (camera != kNullEntity) {
            turn_about_head(world, origin, yaw_of(startTurn) - yaw_of(world_rotation(read, camera)));
            const Vec3 over = flat(startAt - read.world_position(camera));
            world.set_world_position(origin, read.world_position(origin) + over);
        }
    }

    float turned = 0.0f;  // degrees per second, of the turns the player sees happen
    if (l.turnBy != 0.0f) {
        turn_about_head(world, origin, l.turnBy);
        l.turnBy = 0.0f;
    }
    const Vec2 turnStick = stick_of(frame, l.turnHand);
    if (l.turn == XrTurn::Snap) {
        const bool pushed = std::fabs(turnStick.x) > 0.7f && std::fabs(turnStick.y) < 0.5f;
        if (pushed && !l.turnLatched) {
            turn_about_head(world, origin, turnStick.x > 0.0f ? -l.snapAngle : l.snapAngle);
            l.turnLatched = true;
        } else if (l.turnLatched && std::fabs(turnStick.x) < 0.3f) {
            l.turnLatched = false;
        }
    } else if (l.turn == XrTurn::Smooth && std::fabs(turnStick.x) > 0.15f && !l.aiming) {
        turn_about_head(world, origin, -turnStick.x * l.turnSpeed * dt);
        turned = std::fabs(turnStick.x) * l.turnSpeed;
    }

    if (l.teleportRequest) {
        l.teleportRequest = false;
        teleport(frame, l, origin, l.teleportTo, l.teleportTurn, l.teleportYaw);
    }
    const Vec2 aim = l.teleport ? stick_of(frame, l.teleportHand) : Vec2{0, 0};
    Vec3 from, direction;
    const bool pointing = hand_ray(frame, static_cast<int>(l.teleportHand), from, direction);
    const float pushed = std::sqrt(aim.x * aim.x + aim.y * aim.y);
    if (l.teleport && pointing && (aim.y > 0.7f || (l.aiming && pushed >= 0.3f && aim.y > -0.5f))) {
        l.aiming = true;
        const float facing = degrees(det::atan2(-direction.x, -direction.z));
        // The stick turns the arrival: up keeps the hand's heading, right turns right.
        l.aimYaw = round_to(facing - degrees(det::atan2(aim.x, aim.y)), 0.1f);
        aim_arc(frame, l, origin, from, direction);
    } else if (l.aiming) {
        l.aiming = false;
        if (pointing && pushed < 0.3f && l.aimValid) teleport(frame, l, origin, l.aimPoint, true, l.aimYaw);
        l.aimValid = false;
    }
    place_marker(world, l);

    // The newest hand on a climbable thing pulls the player.
    const Hand* climbing = nullptr;
    Vec3 grip{};
    float newest = 1e30f;
    if (l.climb) {
        for (const auto& [grabber, hand] : frame.hands) {
            const XRGrabber& g = *read.get<XRGrabber>(grabber);
            if (!hand.present || g.held == kNullEntity || !read.alive(g.held) || g.memory.size() <= memory::kCount) continue;
            const XRGrabbable* what = read.get<XRGrabbable>(g.held);
            if (!what || what->mode != XrGrabMode::Climb || !is_below(read, grabber, origin)) continue;
            if (g.memory[memory::kCount] < newest) newest = g.memory[memory::kCount], climbing = &hand, grip = g.heldPosition;
        }
    }

    const bool hasBody = read.get<CharacterController3D>(origin) != nullptr;
    if (hasBody) follow_head(frame, l, origin);

    Vec3 delta = l.moveBy;
    l.moveBy = {};
    Vec3 walked{};
    if (climbing) {
        delta += grip - climbing->position;
        walked = grip - climbing->position;
        l.fallSpeed = 0.0f;
    } else if (l.move == XrMove::Smooth) {
        const Vec2 stick = stick_of(frame, l.moveHand);
        const float push = std::sqrt(stick.x * stick.x + stick.y * stick.y);
        if (push > 0.15f) {
            const Entity camera = xr_head_camera(read, origin);
            float yaw = yaw_of(world_rotation(read, camera == kNullEntity ? origin : camera));
            Vec3 at, ahead;
            if (l.direction == XrMoveDirection::Hand && hand_ray(frame, static_cast<int>(l.moveHand), at, ahead))
                yaw = degrees(det::atan2(-ahead.x, -ahead.z));
            const float s = det::sin(radians(yaw)), c = det::cos(radians(yaw));
            const Vec3 forward{-s, 0, -c}, right{c, 0, -s};
            walked = (forward * stick.y + right * stick.x) * (l.speed * dt / std::max(push, 1.0f));
            delta += walked;
        }
    }

    if (hasBody) {
        if (!climbing) {
            l.fallSpeed += std::max(-read.settings().gravity3D.y, 0.0f) * dt;
            delta.y -= l.fallSpeed * dt;
        }
        const auto result = frame.ctx.physics.move_character(world, origin, delta);
        if (result && result->isGrounded) l.fallSpeed = 0.0f;
    } else if (length(delta) > 0.0f) {
        world.set_world_position(origin, read.world_position(origin) + delta);
    }

    // The vignette closes with the movement the body does not feel: the stick's and the climb's, not one's own.
    const float speed = length(walked) / dt;
    const float amount = clamp(std::max(speed / std::max(l.speed, 0.5f), turned / 45.0f), 0.0f, 1.0f);
    const float target = l.vignette * amount;
    const float reach = 8.0f * dt * std::max(l.vignette, 0.1f);
    const float next = round_to(l.vignetteNow + clamp(target - l.vignetteNow, -reach, reach), 0.001f);
    if (next != l.vignetteNow) l.vignetteNow = next;
    frame.carried = walked * (1.0f / dt);

    if (length(read.world_position(origin) - startAt) > 1e-6f ||
        std::fabs(dot(world_rotation(read, origin), startTurn)) < 1.0f - 1e-7f) {
        if (frame.ctx.replaceTracked) frame.ctx.replaceTracked();
        read_hands(frame);
    }
}

}  // namespace fa::xrkit
