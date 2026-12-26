// XRSocket: takes a thing that fits, moves it into place and keeps it until a hand does.
#include <algorithm>

#include "fa/scene/networked.h"
#include "fa/scene/xr_origin.h"
#include "xr_interaction_common.h"

namespace fa::xrkit {
namespace {

// Of a thing another machine places (a session): how far beyond the radius, and for how long, it is shown before the
// socket forgets it. What it is shown at trails what the socket is on by the round trip: on the rig of this machine's
// player (below) that much more is let pass, up to a trip of kTrailSeconds.
constexpr float kAwayReach = 1.0f;  // metres
constexpr float kAwaySeconds = 0.5f;
constexpr float kTrailSeconds = 1.0f;

// A holster, a belt: it goes where this machine's player goes, before anything another machine says of it.
bool on_own_rig(const World& world, Entity socket) {
    if (network_elsewhere(world, socket)) return false;
    int budget = 32;
    for (Entity p = socket; p != kNullEntity && budget > 0; --budget, p = world.parent(p))
        if (world.get<XROrigin>(p)) return true;
    return false;
}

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
    if (s.tags.is_null() || (s.tags.is_array() && s.tags.empty())) return true;
    if (!s.tags.is_array()) return false;  // factoria validate says so
    for (const Json& tag : s.tags)
        if (tag.is_string() && world.has_tag(thing, tag.get<std::string>())) return true;
    return false;
}

bool held_by_any(const World& world, Entity thing) {
    for (Entity e : world.entities_with<XRGrabber>())
        if (holds(*world.get<XRGrabber>(e), thing)) return true;
    return false;
}

void empty_socket(World& world, Entity socket, XRSocket& s) {
    const Entity thing = s.holds;
    s.holds = kNullEntity;
    s.captured = kNullEntity;
    s.progress = 0.0f;
    if (!world.alive(thing)) return;
    s.released = thing;  // step_sockets keeps it apart from the carriers until it is out of them
    notify(world, "onUnsocket", "unsocket", socket, thing);
    notify(world, "onUnsocket", "unsocket", thing, socket);
}

void show_preview(World& world, Entity preview, bool on) {
    if (preview == kNullEntity || !world.alive(preview)) return;
    if (std::as_const(world).info(preview).active != on) world.unedited([&] { world.set_active(preview, on); });
}

// What is in a socket passes through whatever carries the socket (a gun's magazine and the gun, a belt's knife and
// the player) and through who holds that: they would push each other apart for ever.
std::vector<Entity> carriers_of(const World& world, Entity socket, Entity thing) {
    std::vector<Entity> out;
    int budget = 32;
    for (Entity p = socket; p != kNullEntity && budget > 0; --budget) {
        const Collider3D* shape = world.get<Collider3D>(p);  // a trigger pushes nothing and has to go on noticing it
        if (p != thing && ((shape && !shape->isTrigger) || world.get<CharacterController3D>(p))) out.push_back(p);
        for (Entity g : world.entities_with<XRGrabber>())
            if (holds(*world.get<XRGrabber>(g), p)) out.push_back(body_of(world, g));
        Entity next = world.parent(p);
        for (Entity other : world.entities_with<XRSocket>())  // p may itself sit in a socket (a gun in a holster)
            if (other != socket && world.get<XRSocket>(other)->holds == p) next = other;
        p = next;
    }
    return out;
}

}  // namespace

bool kept_by_socket(const World& world, Entity thing) {
    for (Entity e : world.entities_with<XRSocket>()) {
        const XRSocket& s = *world.get<XRSocket>(e);
        if (thing != kNullEntity && s.holds == thing && s.locked && s.enabled) return true;
    }
    return false;
}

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
        if (s.holds == kNullEntity && s.captured != kNullEntity) world.get<XRSocket>(socket)->captured = kNullEntity;
        if (s.holds != kNullEntity) {
            const Entity thing = s.holds;
            if (!read.alive(thing) || !usable || held_by_any(read, thing)) {
                empty_socket(world, socket, *world.get<XRSocket>(socket));
                continue;
            }
            XRSocket& mine = *world.get<XRSocket>(socket);
            // Another machine says where it is (a session): it is not moved from here, and this socket forgets it
            // once another player has it or it is shown somewhere else. On this player's own rig it is placed all the
            // same until then: a belt does not trail its player.
            const Networked* placer = read.get<Networked>(thing);
            const bool theirs = placer && placer->remote && placer->owner > 0 && placer->owner != read.net_peer();
            if (placer && placer->remote) {
                const bool own = !theirs && on_own_rig(read, socket);
                if (!own || mine.captured != thing) mine.went = 0.0f, mine.wasAt = place;
                mine.went = mine.went * std::max(0.0f, 1.0f - dt / kTrailSeconds) + length(place - mine.wasAt);
                mine.wasAt = place;
                const float reach = mine.radius + kAwayReach + mine.went;
                mine.away = length(read.world_position(thing) - place) > reach ? mine.away + dt : 0;
                const bool gone = theirs || mine.away >= kAwaySeconds;
                if (gone || !own) {
                    mine.captured = kNullEntity;  // should it be this machine's again, it comes from where it is then
                    if (gone) {
                        empty_socket(world, socket, mine);
                    } else {
                        for (Entity carrier : carriers_of(read, socket, thing))
                            frame.ignored.emplace_back(carrier, thing);
                        show_preview(world, mine.preview, false);
                    }
                    continue;
                }
            } else {
                mine.away = 0;
                mine.went = 0.0f;
                mine.wasAt = place;
            }
            if (mine.captured != thing) {  // `holds` was written: it comes from where it is now
                mine.captured = thing;
                mine.progress = 0.0f;
                mine.fromPosition = read.world_position(thing);
                mine.fromRotation = world_rotation(read, thing).to_euler_deg();
            }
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
            for (Entity carrier : carriers_of(read, socket, thing)) frame.ignored.emplace_back(carrier, thing);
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
            // Another machine says where it is (a session): that one's sockets take it.
            if (const Networked* n = read.get<Networked>(thing); n && n->remote) continue;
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
        mine.captured = nearest;
        mine.wasAt = place;
        mine.went = 0.0f;
        mine.progress = 0.0f;
        mine.fromPosition = read.world_position(nearest);
        mine.fromRotation = world_rotation(read, nearest).to_euler_deg();
        taken.push_back(nearest);
        notify(world, "onSocket", "socket", socket, nearest);
        notify(world, "onSocket", "socket", nearest, socket);
    }
    // Taken out while still inside the carrier: the two would push each other away at once.
    for (Entity socket : sockets) {
        const XRSocket* s = read.get<XRSocket>(socket);
        if (!s || s->released == kNullEntity) continue;
        const Entity thing = s->released;
        bool inside = false;
        if (thing != s->holds && read.alive(thing)) {
            const std::vector<Entity> carriers = carriers_of(read, socket, thing);
            for (Entity carrier : carriers) inside = inside || overlaps(read, carrier, thing);
            for (std::size_t i = 0; inside && i < carriers.size(); ++i) frame.ignored.emplace_back(carriers[i], thing);
        }
        if (!inside) world.get<XRSocket>(socket)->released = kNullEntity;
    }
}

}  // namespace fa::xrkit
