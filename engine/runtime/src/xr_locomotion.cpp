// XRLocomotion: what moves the XROrigin. Teleport, turns, smooth movement, climbing, the capsule that follows the
// head, and the comfort vignette.
#include <algorithm>

#include "fa/core/det_math.h"
#include "fa/core/log.h"
#include "fa/physics/nav.h"
#include "fa/physics/physics.h"
#include "fa/platform/input.h"
#include "fa/scene/networked.h"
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
    if (tracking.state == xr::SessionState::Off || frame.ctx.stickTaken[static_cast<std::size_t>(side)]) return {0, 0};
    const xr::HandState& hand = tracking.hands[static_cast<std::size_t>(side)];
    return hand.source == xr::HandSource::Controller ? hand.controls.stick : Vec2{0, 0};
}

// Divides the movement of the world into the units a child of `scale` is written in.
Vec3 unscaled(Vec3 v, Vec3 scale) {
    const auto by = [](float a, float b) { return b > 1e-6f ? a / b : a; };
    return {by(v.x, scale.x), by(v.y, scale.y), by(v.z, scale.z)};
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

// Whether a hand that holds `e` takes it along: a door or a climbing hold stays where it is.
bool goes_with_hand(const World& world, Entity e) {
    const XRGrabbable* g = world.get<XRGrabbable>(e);
    return !world.get<XRMechanism>(e) && !(g && g->mode == XrGrabMode::Climb);
}

// Whether `e` goes along with the player: it hangs from the origin, a hand of theirs carries it, or it sits in a
// socket of something that does.
bool carried(const Frame& frame, Entity e, Entity origin) {
    const World& world = frame.ctx.world;
    for (int depth = 0; depth < 8 && e != kNullEntity; ++depth) {
        if (is_below(world, e, origin)) return true;
        Entity socket = kNullEntity;
        for (Entity a = e; a != kNullEntity; a = world.parent(a)) {
            for (const auto& [grabber, hand] : frame.hands)
                if (holds(*world.get<XRGrabber>(grabber), a) && is_below(world, grabber, origin) &&
                    goes_with_hand(world, a))
                    return true;
            if (socket != kNullEntity) continue;
            for (Entity s : world.entities_with<XRSocket>())
                if (world.get<XRSocket>(s)->holds == a) socket = s;
        }
        e = socket;
    }
    return false;
}

bool may_land(Frame& frame, XRLocomotion& l, Entity origin, const RaycastHit& hit) {
    World& world = frame.ctx.world;
    const World& read = world;
    if (hit.normal.y < det::cos(radians(clamp(l.maxSlope, 0.0f, 90.0f))) - 1e-4f) return false;
    if (l.teleportMask != -1) {
        const Collider3D* c = read.get<Collider3D>(hit.entity);
        const int layer = c ? c->layer : 0;
        if (layer < 0 || layer > 31 || (static_cast<std::uint32_t>(l.teleportMask) & (1u << layer)) == 0u) return false;
    }
    if (!l.teleportTags.is_null() && !(l.teleportTags.is_array() && l.teleportTags.empty())) {
        if (!l.teleportTags.is_array()) return false;
        bool tagged = false;
        for (Entity p = hit.entity; p != kNullEntity && !tagged; p = read.parent(p))
            for (const Json& tag : l.teleportTags)
                tagged = tagged || (tag.is_string() && read.has_tag(p, tag.get<std::string>()));
        if (!tagged) return false;
    }
    if (l.navMesh) {
        // From the floor under the head: the origin itself may be anywhere in the room, or off the mesh.
        const Vec3 head = head_position(read, origin);
        const Result<NavPath> path =
            frame.ctx.physics.nav_find_path(world, {head.x, read.world_position(origin).y, head.z}, hit.point);
        if (!path) {
            if (!l.navWarned) FA_WARN("xr", "XRLocomotion.navMesh: {}", path.error().to_string());
            l.navWarned = true;
            return false;
        }
        if (!path->found) return false;
    }
    // Room to stand: the whole capsule above the point, at the height it has now, clear of everything solid.
    const CharacterController3D* body = read.get<CharacterController3D>(origin);
    const Vec3 scale = world_scale(read, origin);
    const float radius = body ? body->radius * std::max(scale.x, scale.z) : 0.2f;
    const float height = body ? std::max(body->height * scale.y, 2.0f * radius) : 2.0f * radius;
    const std::int32_t mask = body ? body->mask : -1;
    const float bottom = radius + 0.08f * scale.y;
    const float top = std::max(height - radius, bottom);
    const int spheres =
        1 + static_cast<int>(std::min(std::ceil((top - bottom) / std::max(radius * 0.5f, 0.01f)), 32.0f));
    for (int i = 0; i < spheres; ++i) {
        const float up = bottom + (top - bottom) * static_cast<float>(i) / static_cast<float>(std::max(spheres - 1, 1));
        for (Entity e : frame.ctx.physics.overlap_sphere3d(world, hit.point + Vec3{0, up, 0}, radius, mask)) {
            const Collider3D* c = read.get<Collider3D>(e);
            if ((!c && !read.get<CharacterController3D>(e)) || (c && c->isTrigger) || carried(frame, e, origin))
                continue;
            return false;
        }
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
            const auto hits = frame.ctx.physics.raycast3d_all(frame.ctx.world, point, segment * (1.0f / d), d, options);
            for (const RaycastHit& hit : hits) {
                if (carried(frame, hit.entity, origin)) continue;  // what the player takes along is not in the way
                l.aimPoint = hit.point;
                l.aimValid = may_land(frame, l, origin, hit);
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
    if (std::as_const(world).info(l.marker).active != show) world.unedited([&] { world.set_active(l.marker, show); });
    if (show) set_world_pose(world, l.marker, l.aimPoint, Quat::axis_angle_deg({0, 1, 0}, l.aimYaw));
}

void screen_fade(World& world, Entity camera, float seconds, bool in) {
    ScreenFxOptions options = screen_fx_defaults(ScreenFxKind::Fade);
    options.duration = seconds;
    options.color = {0, 0, 0, 1};
    options.fadeIn = in;
    (void)screen_fx_start(world, camera, options);
}

// Takes away the black a wall left, whichever way the player comes out of it.
void clear_black(World& world, XRLocomotion& l, float seconds) {
    if (!l.blocked) return;
    l.blocked = false;
    if (world.alive(l.darkened) && std::as_const(world).get<Camera>(l.darkened))
        screen_fade(world, l.darkened, seconds, true);
    l.darkened = kNullEntity;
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
        const Vec3 local =
            unscaled(world_rotation(world, origin).conjugate().rotate(offset), world_scale(world, origin));
        body.center = {local.x, body.center.y, local.z};
        body.velocity = {};
    }
    l.fallSpeed = 0.0f;
    const Entity camera = xr_head_camera(world, origin);
    if (l.blocked)
        clear_black(world, l, l.fade);
    else if (l.fade > 0.0f && camera != kNullEntity)
        screen_fade(world, camera, l.fade, true);
    notify(world, "onTeleport", "teleport", origin, kNullEntity,
           Json::array({round_to(point.x, 0.001f), round_to(point.y, 0.001f), round_to(point.z, 0.001f)}));
}

// The capsule goes where the head went; what a wall keeps it from doing is given back by `wall`.
void follow_head(Frame& frame, XRLocomotion& l, Entity origin) {
    World& world = frame.ctx.world;
    const World& read = world;
    const Entity camera = xr_head_camera(read, origin);
    if (camera == kNullEntity) {
        clear_black(world, l, 0.15f);
        return;
    }
    const Vec3 at = read.world_position(origin);
    const Quat turn = world_rotation(read, origin);
    // The capsule's numbers are in the origin's units: a scaled origin is a giant or an ant.
    const Vec3 scale = world_scale(read, origin);
    const Vec3 head = unscaled(turn.conjugate().rotate(read.world_position(camera) - at), scale);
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
    const Vec3 follow = turn.rotate(Vec3{head.x - before.x, 0.0f, head.z - before.z} * scale);
    if (length(follow) < 1e-4f && !l.blocked) return;
    const auto result = frame.ctx.physics.move_character(world, origin, follow);
    if (!result) {  // no body to stop: nothing is in its way
        clear_black(world, l, 0.15f);
        return;
    }
    const Vec3 moved = flat(result->moved);
    world.set_world_position(origin, at);  // the head has moved already: only the capsule follows
    const Vec3 rest = follow - moved;
    CharacterController3D& body = *world.get<CharacterController3D>(origin);
    bool blocked = false;
    if (length(rest) > 0.01f * scale.y && l.wall == XrWall::Push) {
        body.center = {head.x, body.center.y, head.z};
        world.set_world_position(origin, at - rest);
    } else {
        const Vec3 local = unscaled(turn.conjugate().rotate(moved), scale);
        body.center = {before.x + local.x, body.center.y, before.z + local.z};
        blocked = l.wall == XrWall::Fade && length(rest) > 0.1f * scale.y;
    }
    if (blocked && !l.blocked) {
        l.blocked = true;
        l.darkened = camera;
        screen_fade(world, camera, 0.15f, false);
    } else if (!blocked) {
        clear_black(world, l, 0.15f);
    }
}

}  // namespace

void step_locomotion(Frame& frame) {
    World& world = frame.ctx.world;
    const World& read = world;
    const Entity origin = xr_active_origin(read);
    // What no longer moves the player lets go of what it was doing to them.
    for (Entity e : read.entities_with<XRLocomotion>()) {
        const XRLocomotion& other = *read.get<XRLocomotion>(e);
        if (e == origin && other.enabled && read.active_in_hierarchy(e)) continue;
        if (network_elsewhere(read, e)) continue;  // its own machine moves it
        if (!other.blocked && !other.aiming && !other.aimValid && other.vignetteNow == 0.0f &&
            other.fallSpeed == 0.0f && other.climbing == kNullEntity)
            continue;
        XRLocomotion& stopped = *world.get<XRLocomotion>(e);
        clear_black(world, stopped, 0.15f);
        stopped.aiming = false, stopped.aimValid = false;
        stopped.vignetteNow = 0.0f, stopped.fallSpeed = 0.0f;
        stopped.climbing = kNullEntity;
        place_marker(world, stopped);
    }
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
    const bool stickAims = l.aiming && l.turnHand == l.teleportHand;
    if (l.turn == XrTurn::Snap) {
        const bool pushed = std::fabs(turnStick.x) > 0.7f && std::fabs(turnStick.y) < 0.5f;
        if (stickAims) {
            l.turnLatched = true;  // the same stick aims: no turn until it is let go afterwards
        } else if (pushed && !l.turnLatched) {
            turn_about_head(world, origin, turnStick.x > 0.0f ? -l.snapAngle : l.snapAngle);
            l.turnLatched = true;
        } else if (l.turnLatched && std::fabs(turnStick.x) < 0.3f) {
            l.turnLatched = false;
        }
    } else if (l.turn == XrTurn::Smooth && std::fabs(turnStick.x) > 0.15f && !stickAims) {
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
        if (l.teleport && pointing && pushed < 0.3f && l.aimValid)
            teleport(frame, l, origin, l.aimPoint, true, l.aimYaw);
        l.aimValid = false;
    }
    place_marker(world, l);

    // The newest hand on a climbable thing pulls the player.
    const Hand* climbing = nullptr;
    Entity climber = kNullEntity;
    float newest = 1e30f;
    if (l.climb) {
        for (const auto& [grabber, hand] : frame.hands) {
            const XRGrabber& g = *read.get<XRGrabber>(grabber);
            if (!hand.present || !holds(g, g.held) || !read.alive(g.held) || g.memory.size() <= memory::kCount)
                continue;
            const XRGrabbable* what = read.get<XRGrabbable>(g.held);
            if (!what || what->mode != XrGrabMode::Climb || !is_below(read, grabber, origin)) continue;
            if (memory_value(g, memory::kCount) < newest)
                newest = memory_value(g, memory::kCount), climbing = &hand, climber = grabber;
        }
    }
    // A turn or a teleport took the hands along (their poses were read before it), and the points they hold with them.
    const Vec3 nowAt = read.world_position(origin);
    const Quat nowTurn = world_rotation(read, origin);
    const bool moved = length(nowAt - startAt) > 1e-6f || !same_turn(nowTurn, startTurn);
    const auto taken = [&](Vec3 p) {
        return moved ? nowAt + (nowTurn * startTurn.conjugate()).rotate(p - startAt) : p;
    };
    Vec3 handAt{}, grip{};
    if (climbing) {
        handAt = taken(climbing->position);
        const XRGrabber& g = *read.get<XRGrabber>(climber);
        grip = taken(g.heldPosition);
        // A hand that only now becomes the one that climbs starts from where it is, not from where it took hold.
        if (climber != l.climbing && memory_value(g, memory::kCount) > 1.5f) grip = handAt;
        if (length(grip - g.heldPosition) > 0.0f) world.get<XRGrabber>(climber)->heldPosition = grip;
    }
    if (l.climbing != climber) l.climbing = climber;

    const bool hasBody = read.get<CharacterController3D>(origin) != nullptr;
    if (hasBody) follow_head(frame, l, origin);

    Vec3 delta = l.moveBy;
    l.moveBy = {};
    Vec3 walked{};
    if (climbing) {
        delta += grip - handAt;
        walked = grip - handAt;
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

    if (length(read.world_position(origin) - startAt) > 1e-6f || !same_turn(world_rotation(read, origin), startTurn)) {
        if (frame.ctx.replaceTracked) frame.ctx.replaceTracked();
        read_hands(frame);
    }
}

}  // namespace fa::xrkit
