// XRSocket: takes a thing that fits, moves it into place and keeps it until a hand does.
#include <algorithm>

#include "xr_interaction_common.h"

namespace fa::xrkit {
namespace {

std::vector<Entity> sockets_of(const World& world) {
    std::vector<Entity> out = world.entities_with<XRSocket>();
    std::sort(out.begin(), out.end(), [](Entity a, Entity b) { return a.bits() < b.bits(); });
    return out;
}

bool fits(const World& world, const XRSocket& s, Entity socket, Entity thing) {
    const XRGrabbable* what = world.get<XRGrabbable>(thing);
    if (!what || !what->enabled || !world.active_in_hierarchy(thing) || is_below(world, socket, thing)) return false;
    if (s.only != kNullEntity && thing != s.only) return false;
    if (s.layer >= 0) {
        const Collider3D* c = world.get<Collider3D>(thing);
        if (!c || c->layer != s.layer) return false;
    }
    if (!s.tags.is_array() || s.tags.empty()) return true;
    for (const Json& tag : s.tags)
        if (tag.is_string() && world.has_tag(thing, tag.get<std::string>())) return true;
    return false;
}

bool held_by_any(const World& world, Entity thing) {
    for (Entity e : world.entities_with<XRGrabber>())
        if (world.get<XRGrabber>(e)->held == thing) return true;
    return false;
}

void empty_socket(World& world, Entity socket, XRSocket& s) {
    const Entity thing = s.holds;
    s.holds = kNullEntity;
    s.progress = 0.0f;
    if (!world.alive(thing)) return;
    notify(world, "onUnsocket", "unsocket", socket, thing);
    notify(world, "onUnsocket", "unsocket", thing, socket);
}

void show_preview(World& world, Entity preview, bool on) {
    if (preview == kNullEntity || !world.alive(preview)) return;
    if (std::as_const(world).info(preview).active != on) world.unedited([&] { world.set_active(preview, on); });
}

}  // namespace

bool take_from_socket(World& world, Entity thing) {
    for (Entity e : sockets_of(world)) {
        const XRSocket* s = std::as_const(world).get<XRSocket>(e);
        if (s->holds != thing) continue;
        if (s->locked && s->enabled) return false;
        empty_socket(world, e, *world.get<XRSocket>(e));
    }
    return true;
}

void step_sockets(Frame& frame) {
    World& world = frame.ctx.world;
    const World& read = world;
    if (!read.any<XRSocket>()) return;
    const float dt = frame.ctx.dt;
    const std::vector<Entity> sockets = sockets_of(read);
    std::vector<Entity> taken;
    for (Entity e : sockets)
        if (const XRSocket* s = read.get<XRSocket>(e); s->holds != kNullEntity) taken.push_back(s->holds);
    for (Entity socket : sockets) {
        const XRSocket& s = *read.get<XRSocket>(socket);
        const bool usable = s.enabled && read.active_in_hierarchy(socket);
        const Vec3 place = read.world_position(socket);
        if (s.holds != kNullEntity) {
            const Entity thing = s.holds;
            if (!read.alive(thing) || !usable || held_by_any(read, thing)) {
                empty_socket(world, socket, *world.get<XRSocket>(socket));
                continue;
            }
            XRSocket& mine = *world.get<XRSocket>(socket);
            const float next = mine.snapTime > 0.0f ? std::min(mine.progress + dt / mine.snapTime, 1.0f) : 1.0f;
            if (next != mine.progress) mine.progress = next;
            const Vec3 at = lerp(mine.fromPosition, place, next);
            const Quat turn = slerp(Quat::from_euler_deg(mine.fromRotation), world_rotation(read, socket), next);
            set_world_pose(world, thing, at, turn);
            if (const RigidBody3D* rb = read.get<RigidBody3D>(thing); rb && rb->type == BodyType::Dynamic) {
                const Vec3 still = read.settings().gravity3D * (-rb->gravityScale * dt);
                RigidBody3D& moved = *world.get<RigidBody3D>(thing);
                moved.velocity = still;
                moved.angularVelocity = {};
            }
            for (Entity p = socket; p != kNullEntity; p = read.parent(p))
                if (read.get<CharacterController3D>(p)) frame.ignored.emplace_back(p, thing);
            show_preview(world, mine.preview, false);
            continue;
        }
        if (!usable) {
            show_preview(world, s.preview, false);
            continue;
        }
        Entity nearest = kNullEntity;
        float best = s.radius;
        bool hovering = false;
        for (Entity thing : read.entities_with<XRGrabbable>()) {
            const float d = length(read.world_position(thing) - place);
            if (d > s.radius || !fits(read, s, socket, thing)) continue;
            if (held_by_any(read, thing)) {
                hovering = true;
                continue;
            }
            if (std::find(taken.begin(), taken.end(), thing) != taken.end()) continue;
            if (nearest == kNullEntity || d < best || (d == best && thing.bits() < nearest.bits()))
                nearest = thing, best = d;
        }
        show_preview(world, s.preview, hovering && nearest == kNullEntity);
        if (nearest == kNullEntity) continue;
        XRSocket& mine = *world.get<XRSocket>(socket);
        mine.holds = nearest;
        mine.progress = 0.0f;
        mine.fromPosition = read.world_position(nearest);
        mine.fromRotation = world_rotation(read, nearest).to_euler_deg();
        taken.push_back(nearest);
        notify(world, "onSocket", "socket", socket, nearest);
        notify(world, "onSocket", "socket", nearest, socket);
    }
}

}  // namespace fa::xrkit
