// The interaction kit's step and what its stages share: hands, poses, shapes and events.
#include <algorithm>

#include "fa/platform/input.h"
#include "fa/platform/xr_hands.h"
#include "fa/physics/physics.h"
#include "fa/scene/networked.h"
#include "fa/scene/xr_origin.h"
#include "xr_interaction_common.h"
#include "xr_play.h"

namespace fa {
namespace xrkit {

Quat world_rotation(const World& world, Entity e) {
    Quat q;
    for (Entity p = e; p != kNullEntity; p = world.parent(p))
        if (const Transform* t = world.get<Transform>(p)) q = Quat::from_euler_deg(t->rotation) * q;
    return normalize(q);
}

Vec3 world_scale(const World& world, Entity e) {
    const Mat4 m = world.world_matrix(e);
    return {length(m.transform_dir({1, 0, 0})), length(m.transform_dir({0, 1, 0})), length(m.transform_dir({0, 0, 1}))};
}

bool same_turn(Quat a, Quat b) {
    const float sign = dot(a, b) < 0.0f ? -1.0f : 1.0f;
    return std::fabs(a.x - sign * b.x) <= 2e-6f && std::fabs(a.y - sign * b.y) <= 2e-6f &&
           std::fabs(a.z - sign * b.z) <= 2e-6f && std::fabs(a.w - sign * b.w) <= 2e-6f;
}

Entity body_of(const World& world, Entity e) {
    for (Entity p = e; p != kNullEntity; p = world.parent(p))
        if (world.get<CharacterController3D>(p)) return p;
    for (Entity p = e; p != kNullEntity; p = world.parent(p))
        if (world.get<XROrigin>(p)) return p;
    return e;
}

void set_world_rotation(World& world, Entity e, Quat rotation) {
    Transform* t = world.get<Transform>(e);
    if (!t) return;
    const Entity parent = world.parent(e);
    const Quat local = parent == kNullEntity ? rotation : world_rotation(world, parent).conjugate() * rotation;
    t->rotation = normalize(local).to_euler_deg();
}

void set_world_pose(World& world, Entity e, Vec3 position, Quat rotation) {
    if (length(world.world_position(e) - position) > 1e-6f) world.set_world_position(e, position);
    if (!same_turn(world_rotation(world, e), rotation)) set_world_rotation(world, e, rotation);
}

namespace {

// The collider as a box in the world: centre, half extents along its own axes. False without one.
bool shape_of(const World& world, Entity e, Vec3& centre, Vec3& half, Quat& turn, float& round) {
    const Collider3D* c = world.get<Collider3D>(e);
    if (!c) return false;
    const Vec3 scale = world_scale(world, e);
    turn = world_rotation(world, e);
    centre = world.world_position(e) + turn.rotate(c->offset * scale);
    round = 0.0f;
    switch (c->shape) {
        case ColliderShape3D::Sphere:
            half = {0, 0, 0};
            round = c->radius * std::max({scale.x, scale.y, scale.z});
            break;
        case ColliderShape3D::Capsule: {
            round = c->radius * std::max(scale.x, scale.z);
            half = {0, std::max(c->height * scale.y * 0.5f - round, 0.0f), 0};
            break;
        }
        default: half = c->size * scale * 0.5f; break;
    }
    return true;
}

}  // namespace

Vec3 centre_of(const World& world, Entity e) {
    Vec3 centre, half;
    Quat turn;
    float round = 0;
    return shape_of(world, e, centre, half, turn, round) ? centre : world.world_position(e);
}

float distance_to(const World& world, Entity e, Vec3 point) {
    Vec3 centre, half;
    Quat turn;
    float round = 0;
    if (!shape_of(world, e, centre, half, turn, round)) return length(point - world.world_position(e));
    const Vec3 local = turn.conjugate().rotate(point - centre);
    const Vec3 out{std::max(std::fabs(local.x) - half.x, 0.0f), std::max(std::fabs(local.y) - half.y, 0.0f),
                   std::max(std::fabs(local.z) - half.z, 0.0f)};
    return std::max(length(out) - round, 0.0f);
}

float radius_of(const World& world, Entity e) {
    Vec3 centre, half;
    Quat turn;
    float round = 0;
    return shape_of(world, e, centre, half, turn, round) ? length(half) + round : 0.0f;
}

bool is_below(const World& world, Entity e, Entity ancestor) {
    for (Entity p = e; p != kNullEntity; p = world.parent(p))
        if (p == ancestor) return true;
    return false;
}

float finger_depth(const World& world, Entity e, Vec3 axis, float travelled, Vec3 point) {
    Vec3 centre, half;
    Quat turn;
    float round = 0;
    if (!shape_of(world, e, centre, half, turn, round)) return -1.0f;
    const Vec3 local = turn.conjugate().rotate(axis);
    const float deep = std::fabs(local.x) * half.x + std::fabs(local.y) * half.y + std::fabs(local.z) * half.z + round;
    const float wide = std::sqrt(std::max(length_sq(half) - (deep - round) * (deep - round), 0.0f)) + round;
    const Vec3 to = point - (centre - axis * travelled);
    const float along = dot(to, axis);
    return length(to - axis * along) > wide ? -1.0f : along + deep;
}

void notify(World& world, const char* method, const char* name, Entity self, Entity other, Json value) {
    Json data = Json::object();
    if (other != kNullEntity && world.alive(other)) data["by"] = world.info(other).id;
    if (!value.is_null()) data["value"] = value;
    world.events().calls.push_back({method, self, other, std::move(value)});
    world.events().game.push_back({std::string("xr.") + name, std::move(data), self});
}

void buzz(Input& input, int side, float amplitude, float seconds) {
    if (side < 0 || !(amplitude > 0.0f)) return;
    input.haptic({side, std::min(amplitude, 1.0f), seconds, 0.0f});
}

namespace {

Hand hand_of(const Frame& frame, Entity e, const XRGrabber& grabber) {
    const World& world = frame.ctx.world;
    Input& input = frame.ctx.input;
    const xr::Tracking& tracking = input.xr_tracking();
    Hand out;
    const int side = tracking.state == xr::SessionState::Off ? -1 : xr_grabber_side(world, e, grabber);
    const bool action = !grabber.action.empty() && input.action_down(grabber.action);
    const bool wasDown = !grabber.memory.empty() && grabber.memory[0] != 0.0f;
    if (side >= 0) {
        out.side = side;
        const xr::HandState& state = tracking.hands[static_cast<std::size_t>(side)];
        const XrTrack track = side == 0 ? XrTrack::LeftHand : XrTrack::RightHand;
        xr::Pose grip, aim, poke;
        if (state.source == xr::HandSource::None || !xr_tracked_pose(tracking, track, XrPoint::Grip, grip)) return out;
        const Mat4 space = xr_world_from_tracking(world, tracking);
        const Entity origin = xr_active_origin(world);
        const Quat turn = origin == kNullEntity ? Quat{} : world_rotation(world, origin);
        out.present = true;
        out.position = space.transform_point(grip.position);
        out.rotation = normalize(turn * grip.orientation);
        out.rayOrigin = out.position;
        out.poke = out.position;
        if (xr_tracked_pose(tracking, track, XrPoint::Aim, aim)) {
            out.rayOrigin = space.transform_point(aim.position);
            out.rayDirection = normalize(turn * aim.orientation).rotate({0, 0, -1});
        }
        if (xr_tracked_pose(tracking, track, XrPoint::Poke, poke)) out.poke = space.transform_point(poke.position);
        if (state.grip.velocityValid) {
            out.velocity = space.transform_dir(state.grip.velocity);
            out.angular = state.grip.angularValid ? turn.rotate(state.grip.angularVelocity) : Vec3{};
            out.velocityValid = true;
        }
        float strength = state.joints.active
                             ? std::max(xr::pinch_strength(state.joints, 1), xr::grab_strength(state.joints))
                             : state.controls.grip;
        // Where the system says when a hand presses, its pinch counts and the joints add only the fist.
        if ((state.pinch & xr::kPinchSystem) != 0) {
            out.far = (state.pinch & xr::kPinchRay) != 0;
            strength = (state.pinch & xr::kPinchHeld) != 0 ? 1.0f
                       : state.joints.active               ? xr::grab_strength(state.joints)
                                                           : 0.0f;
        }
        // Two thresholds, so a value that trembles at one does not take and drop.
        out.down = grabber.action.empty() ? strength >= (wasDown ? 0.4f : 0.6f) : action;
    } else {
        out.present = true;
        out.position = world.world_position(e);
        out.rotation = world_rotation(world, e);
        out.rayOrigin = out.position;
        out.rayDirection = out.rotation.rotate({0, 0, -1});
        out.poke = out.position;
        out.down = grabber.action.empty() ? input.mouse_down(MouseButton::Left) : action;
        const bool mouse = grabber.pointer == XrPointer::Mouse || grabber.pointer == XrPointer::Auto;
        if (mouse && frame.ctx.mouseRay) frame.ctx.mouseRay(out.rayOrigin, out.rayDirection);
    }
    if (side >= 0 && grabber.pointer == XrPointer::Forward) {
        out.rayOrigin = world.world_position(e);
        out.rayDirection = world_rotation(world, e).rotate({0, 0, -1});
    }
    return out;
}

}  // namespace

bool hand_ray(const Frame& frame, int side, Vec3& origin, Vec3& direction) {
    const World& world = frame.ctx.world;
    const xr::Tracking& tracking = frame.ctx.input.xr_tracking();
    if (tracking.state == xr::SessionState::Off || side < 0 || side > 1) return false;
    const xr::HandState& state = tracking.hands[static_cast<std::size_t>(side)];
    xr::Pose aim;
    if (state.source == xr::HandSource::None ||
        !xr_tracked_pose(tracking, side == 0 ? XrTrack::LeftHand : XrTrack::RightHand, XrPoint::Aim, aim))
        return false;
    const Entity root = xr_active_origin(world);
    const Quat turn = root == kNullEntity ? Quat{} : world_rotation(world, root);
    origin = xr_world_from_tracking(world, tracking).transform_point(aim.position);
    direction = normalize(turn * aim.orientation).rotate({0, 0, -1});
    return true;
}

void read_hands(Frame& frame) {
    World& world = frame.ctx.world;
    const World& read = world;
    std::vector<Entity> grabbers = read.entities_with<XRGrabber>();
    std::sort(grabbers.begin(), grabbers.end(), [](Entity a, Entity b) { return a.bits() < b.bits(); });
    frame.hands.clear();
    for (Entity e : grabbers) {
        // Another player's rig: this machine's headset, mouse and actions are not its hands.
        if (!read.active_in_hierarchy(e) || network_elsewhere(read, e)) continue;
        frame.hands.emplace_back(e, hand_of(frame, e, *read.get<XRGrabber>(e)));
    }
}

}  // namespace xrkit

void xr_interaction_step(XrInteractionContext& context) {
    const World& world = context.world;
    if (!world.any<XRGrabber>() && !world.any<XRSocket>() && !world.any<XRMechanism>() && !world.any<XRLocomotion>()) {
        context.physics.set_ignored_pairs3d({});
        return;
    }
    xrkit::Frame frame{context, {}, {}, {}};
    xrkit::read_hands(frame);
    xrkit::step_locomotion(frame);  // moves the origin; reads the hands again when it did
    xrkit::step_grab(frame);
    xrkit::step_sockets(frame);
    xrkit::step_mechanisms(frame);
    context.physics.set_ignored_pairs3d(std::move(frame.ignored));
}

}  // namespace fa
