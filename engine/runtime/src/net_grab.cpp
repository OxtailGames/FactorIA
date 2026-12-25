#include "net_grab.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <string>
#include <utility>
#include <vector>

#include "engine_impl.h"
#include "fa/core/log.h"
#include "fa/scene/components.h"
#include "fa/scene/networked.h"
#include "fa/scene/world.h"
#include "fa/scene/xr_interaction.h"
#include "net_predict.h"
#include "xr_interaction_common.h"

namespace fa::net {
namespace {

constexpr std::uint8_t kAsk = 0, kMove = 1, kDrop = 2;
constexpr int kMaxGrips = 8;             // things one client may have at a time, flying ones included
constexpr double kAsksPerSecond = 20;    // of one client
constexpr float kMaxSpeed = 50.0f;       // m/s of a pose a client says (the kit throws no harder)
constexpr float kMaxSpin = 2300.0f;      // deg/s, the same
constexpr float kThrowSlack = 5.0f;      // metres a flight may be ahead of its time: one for the whole flight
constexpr float kAtRest = 0.05f;         // m/s below which a thrown thing has stopped
constexpr float kAtRestSpin = 5.0f;      // deg/s
constexpr double kAskPatience = 10.0;    // seconds a client waits for an answer
constexpr double kSilentHold = 2.0;      // seconds without a pose after which the server takes a thing back
constexpr double kLongestFlight = 10.0;  // seconds, on the server; the client gives it up after half of it
constexpr double kRefusedFor = 0.5;      // seconds a refusal stands before the hand may ask again

// What a session hands from one player to another: a grabbable that is carried, not climbed, and replicated.
bool shared(const World& world, Entity e) {
    const XRGrabbable* g = world.alive(e) ? world.get<XRGrabbable>(e) : nullptr;
    return g && g->enabled && g->mode != XrGrabMode::Climb && world.get<Networked>(e) && world.active_in_hierarchy(e);
}

// Whether a hand of this machine has `thing`; `asked`: or waits for it.
bool in_hand(const World& world, Entity thing, bool asked) {
    for (const Entity e : world.entities_with<XRGrabber>()) {
        const XRGrabber& g = *world.get<XRGrabber>(e);
        if (g.held == thing && !network_elsewhere(world, e) && (asked || xrkit::holds(g, thing))) return true;
    }
    return false;
}

// The things in the hands of this machine that a session hands over.
std::vector<Entity> holds_here(const World& world) {
    std::vector<Entity> out;
    for (const Entity e : world.entities_with<XRGrabber>()) {
        const XRGrabber& g = *world.get<XRGrabber>(e);
        if (!network_elsewhere(world, e) && xrkit::holds(g, g.held) && shared(world, g.held)) out.push_back(g.held);
    }
    return out;
}

Vec3 at_most(const Vec3& v, float most) {
    const float size = length(v);
    return size > most ? v * (most / size) : v;
}

void write_vec(BitWriter& out, const Vec3& v) {
    out.f32(v.x);
    out.f32(v.y);
    out.f32(v.z);
}

Vec3 read_vec(BitReader& in) {
    const float x = in.f32();
    const float y = in.f32();
    const float z = in.f32();
    return {x, y, z};
}

}  // namespace

bool NetGrab::replaying() const { return s_.game.resimulating || (s_.prediction && s_.prediction->replaying()); }

std::int32_t NetGrab::self() const {
    if (s_.server) return static_cast<std::int32_t>(s_.server->self);
    return s_.client ? static_cast<std::int32_t>(s_.client->localPeer) : 0;
}

std::uint64_t NetGrab::seconds(double s) const { return static_cast<std::uint64_t>(std::lround(s * s_.tick_rate())); }

XrOwnership::Answer NetGrab::request(World& world, Entity thing) {
    if (s_.match || !shared(world, thing)) return Answer::Mine;
    if (s_.role == SessionRole::Server) return server_request(world, thing);
    if (s_.role == SessionRole::Client) return client_request(world, thing);
    return Answer::Mine;
}

bool NetGrab::lost(World& world, Entity thing) {
    if (s_.match || !shared(world, thing)) return false;
    const Networked& n = *std::as_const(world).get<Networked>(thing);
    if (s_.role == SessionRole::Server) {
        const auto grip = grips_.find(thing.bits());
        if (grip != grips_.end() && grip->second.peer != static_cast<std::uint32_t>(self())) return true;
        return n.owner > 0 && n.owner != self();
    }
    // A step played again holds what the step held when it was first played.
    if (s_.role != SessionRole::Client || replaying() || n.netId == 0) return false;
    if (refused(n.netId)) return true;
    const std::int32_t owner = owner_of(n.netId);
    if (owner == self()) return false;
    const auto claim = claims_.find(n.netId);
    if (claim == claims_.end()) return owner > 0;  // the server's own: asked for after this step
    return claim->second.phase != Claim::Phase::Asked;
}

// ----------------------------------------------------------------------------------------------- the server

void NetGrab::give(Entity e, std::uint32_t peer) {
    Networked* n = s_.world().get<Networked>(e);
    if (!n || n->owner == static_cast<std::int32_t>(peer)) return;
    n->owner = static_cast<std::int32_t>(peer);
    s_.emit({NetEvent::Type::Owner, peer, e, n->netId, {}});
}

void NetGrab::end_grip(std::map<std::uint64_t, Grip>::iterator it, bool give_back) {
    const Grip grip = it->second;
    grips_.erase(it);
    World& world = s_.world();
    Networked* n = world.alive(grip.e) ? world.get<Networked>(grip.e) : nullptr;
    if (!n || static_cast<std::int32_t>(grip.peer) == self()) {
        if (n && give_back && n->owner == static_cast<std::int32_t>(grip.peer))
            give(grip.e, static_cast<std::uint32_t>(grip.before));
        return;
    }
    n->remote = false;
    if (give_back && n->owner == static_cast<std::int32_t>(grip.peer))
        give(grip.e, static_cast<std::uint32_t>(grip.before));
}

XrOwnership::Answer NetGrab::server_request(World& world, Entity thing) {
    const std::uint32_t mine = static_cast<std::uint32_t>(self());
    const std::int32_t owner = std::as_const(world).get<Networked>(thing)->owner;
    std::int32_t before = owner;
    if (const auto it = grips_.find(thing.bits()); it != grips_.end()) {
        if (it->second.peer == mine) return Answer::Mine;
        // Out of another player's hand only as the grabbable says; out of the air freely.
        if (!it->second.flying && std::as_const(world).get<XRGrabbable>(thing)->secondHand != XrSecondHand::HandOver)
            return Answer::Refused;
        before = it->second.before;
        end_grip(it, false);
    } else if (owner > 0 && owner != self()) {
        return Answer::Refused;
    }
    Grip grip;
    grip.e = thing;
    grip.peer = mine;
    grip.before = before;
    grips_[thing.bits()] = grip;
    give(thing, mine);
    s_.server->heirsDue = true;  // a new host must know it is lent
    return Answer::Mine;
}

bool NetGrab::within_reach(std::uint32_t peer, const Vec3& point, Entity thing, bool from_surface) const {
    const float reach = s_.server->options.grabReach;
    if (reach <= 0) return true;
    const World& world = s_.world();
    const float size = from_surface ? 0.0f : xrkit::radius_of(world, thing);
    for (const Entity e : world.entities_with<Networked>()) {
        // What it has in hand does not stretch its arm: a chain of held things would reach anywhere.
        if (world.get<Networked>(e)->owner != static_cast<std::int32_t>(peer) || grips_.count(e.bits()) != 0 ||
            !world.active_in_hierarchy(e))
            continue;
        const Vec3 at = world.world_position(e);
        if (from_surface ? xrkit::distance_to(world, thing, at) <= reach : length(at - point) <= reach + size)
            return true;
    }
    return false;
}

void NetGrab::refuse(Peer& peer, std::uint32_t netId) {
    BitWriter out;
    out.u8(static_cast<std::uint8_t>(Msg::GrabRefused));
    out.varuint(s_.server->generation);
    out.varuint(netId);
    if (!peer.stuck && !s_.send(s_.links[peer.link], peer.remote, out, Delivery::ReliableOrdered, kWorldChannel))
        peer.stuck = true;
}

void NetGrab::server_ask(Peer& peer, std::uint32_t netId, Entity e) {
    World& world = s_.world();
    if (!peer.ready || peer.watching || !shared(world, e) || xrkit::kept_by_socket(world, e))
        return refuse(peer, netId);
    auto it = grips_.find(e.bits());
    if (it != grips_.end() && it->second.peer == peer.id) {              // caught again, its own throw
        if (it->second.flying && !within_reach(peer.id, {}, e, true)) {  // a hand reaches no further in the air
            end_grip(it, true);
            return refuse(peer, netId);
        }
        it->second.flying = false;
        it->second.heard = s_.tick;
        return;
    }
    const std::int32_t owner = std::as_const(world).get<Networked>(e)->owner;
    const bool gripped = it != grips_.end();
    const bool held = (gripped && !it->second.flying) || xrkit::holder_of(world, e) != kNullEntity;
    if (held && std::as_const(world).get<XRGrabbable>(e)->secondHand != XrSecondHand::HandOver)
        return refuse(peer, netId);
    if (!held && !gripped && owner != 0 && owner != static_cast<std::int32_t>(peer.id)) return refuse(peer, netId);
    if (!within_reach(peer.id, {}, e, true)) {
        if (!std::exchange(peer.warnedGrab, true))
            FA_WARN("net",
                    "peer {} may not take '{}': nothing it owns is within {} m of it. Give each player's entity to its "
                    "peer (Replication::set_owner, net.setOwner), or host with a longer grabReach (0: no limit)",
                    peer.id, world.id_of(e), s_.server->options.grabReach);
        return refuse(peer, netId);
    }
    const auto taken =
        std::count_if(grips_.begin(), grips_.end(), [&](const auto& g) { return g.second.peer == peer.id; });
    if (taken >= kMaxGrips || (!gripped && !xrkit::take_from_socket(world, e))) return refuse(peer, netId);
    Grip grip;
    grip.e = e;
    grip.peer = peer.id;
    grip.before = gripped ? it->second.before : owner;
    grip.heard = s_.tick;
    if (gripped) end_grip(it, false);
    grips_[e.bits()] = grip;
    give(e, peer.id);
    s_.server->heirsDue = true;  // a new host must know it is lent
}

bool NetGrab::on_grab(Peer& peer, BitReader& in) {
    const std::uint64_t generation = in.count(0xffffffffu);
    const std::uint8_t kind = in.u8();
    const auto netId = static_cast<std::uint32_t>(in.count(0x7fffffff));
    if (!in.ok() || kind > kDrop) return false;
    std::uint64_t seq = 0;
    bool flying = false, posed = false;
    Pose pose;
    if (kind == kMove) {
        seq = in.varuint();
        flying = in.flag();
        posed = true;
    } else if (kind == kDrop) {
        posed = in.flag();
    }
    if (posed) {
        const double x = in.f64(), y = in.f64(), z = in.f64();
        const float qx = in.f32(), qy = in.f32(), qz = in.f32(), qw = in.f32();
        const Vec3 velocity = read_vec(in);
        const Vec3 angular = read_vec(in);
        const auto near_enough = [](double v) { return std::fabs(v) <= kMaxNetCoordinate; };
        const float size = std::max({std::fabs(qx), std::fabs(qy), std::fabs(qz), std::fabs(qw)});
        if (!in.ok() || !near_enough(x) || !near_enough(y) || !near_enough(z) || size < 0.1f || size > 10.0f)
            return false;
        pose.position = DVec3{x, y, z};
        pose.rotation = normalize(Quat{qx, qy, qz, qw});
        pose.velocity = at_most(velocity, kMaxSpeed);
        pose.angular = at_most(angular, kMaxSpin);
    }
    if (!in.ok()) return false;
    if (!s_.server || generation != s_.server->generation) return true;  // about a scene that is gone

    World& world = s_.world();
    const auto found = s_.server->entities.find(netId);
    const Entity e = found == s_.server->entities.end() ? kNullEntity : found->second.e;
    const bool alive = e != kNullEntity && world.alive(e);
    if (kind == kAsk) {
        if (!s_.allow(peer.grabAsks, kAsksPerSecond)) return true;  // the client gives up on its own
        if (!alive)
            refuse(peer, netId);
        else
            server_ask(peer, netId, e);
        return true;
    }
    const auto it = alive ? grips_.find(e.bits()) : grips_.end();
    if (it == grips_.end() || it->second.peer != peer.id) return true;  // late, or never granted
    Grip& grip = it->second;
    bool good = posed && (kind == kDrop ||
                          (s_.allow(peer.grabMoves, s_.tick_rate() * kMaxGrips) && (!grip.posed || seq > grip.seq)));
    if (good) {
        const Vec3 local = world.to_local(pose.position);
        const bool caught = kind == kMove && grip.flying && !flying;
        if (caught || (!flying && !grip.flying)) {
            good = within_reach(peer.id, local, e, false);
        } else {  // no further from where it was let go than a throw goes in that time
            const DVec3 from = grip.flying ? grip.from : world.to_absolute(world.world_position(e));
            const std::uint64_t ticks = grip.flying ? s_.tick - grip.thrown : 0;
            const float far_as =
                kMaxSpeed * static_cast<float>(static_cast<double>(ticks) / s_.tick_rate()) + kThrowSlack;
            good = length(local - world.to_local(from)) <= far_as;
        }
    }
    if (kind == kDrop) {
        if (good) apply_pose(e, pose);
        end_grip(it, true);
        return true;
    }
    if (!good) return true;
    if (flying && !grip.flying) {
        grip.thrown = s_.tick;
        grip.from = world.to_absolute(world.world_position(e));
    }
    grip.flying = flying;
    grip.heard = s_.tick;
    grip.seq = seq;
    grip.posed = true;
    grip.position = pose.position;
    grip.rotation = pose.rotation;
    grip.velocity = pose.velocity;
    grip.angular = pose.angular;
    return true;
}

void NetGrab::apply_pose(Entity e, const Pose& pose) {
    World& world = s_.world();
    xrkit::set_world_pose(world, e, world.to_local(pose.position), pose.rotation);
    const RigidBody3D* body = std::as_const(world).get<RigidBody3D>(e);
    if (!body || (body->velocity == pose.velocity && body->angularVelocity == pose.angular)) return;
    RigidBody3D* written = world.get<RigidBody3D>(e);
    written->velocity = pose.velocity;
    written->angularVelocity = pose.angular;
}

void NetGrab::before_step() {
    if (s_.role != SessionRole::Server || s_.match) return;
    World& world = s_.world();
    for (auto it = grips_.begin(); it != grips_.end();) {
        const Grip& grip = it->second;
        Networked* n = world.alive(grip.e) ? world.get<Networked>(grip.e) : nullptr;
        const auto next = std::next(it);
        if (!n || n->owner != static_cast<std::int32_t>(grip.peer)) {  // gone, or the game gave it to someone
            end_grip(it, false);
        } else if (static_cast<std::int32_t>(grip.peer) != self()) {
            n->remote = true;  // the physics here follows the client's hand
            if (grip.posed) apply_pose(grip.e, {grip.position, grip.rotation, grip.velocity, grip.angular});
        }
        it = next;
    }
}

void NetGrab::server_after_step() {
    World& world = s_.world();
    // Held without having been asked for: from before the session, or by the player who has just become the server.
    for (const Entity e : holds_here(world)) {
        if (grips_.count(e.bits()) != 0) continue;
        const std::int32_t owner = std::as_const(world).get<Networked>(e)->owner;
        if (owner == 0 || owner == self()) server_request(world, e);
    }
    for (auto it = grips_.begin(); it != grips_.end();) {
        const Grip& grip = it->second;
        const auto next = std::next(it);
        bool over = !world.alive(grip.e);
        if (!over && static_cast<std::int32_t>(grip.peer) == self())
            over = !in_hand(world, grip.e, true);
        else if (!over)
            over = s_.tick - grip.heard > seconds(kSilentHold) ||
                   (grip.flying && s_.tick - grip.thrown > seconds(kLongestFlight));
        if (over) end_grip(it, true);
        it = next;
    }
}

void NetGrab::drop_peer(std::uint32_t peer, bool leaves) {
    World& world = s_.world();
    const auto gone = static_cast<std::int32_t>(peer);
    for (auto it = grips_.begin(); it != grips_.end();) {
        Grip& grip = it->second;
        const auto next = std::next(it);
        if (grip.peer == peer) {
            end_grip(it, !leaves || grip.before != gone);  // the server's (0) is given back to it too
        } else if (leaves && grip.before == gone) {        // it was the leaver's, and another player has it
            grip.before = 0;
            const Networked* n = world.alive(grip.e) ? std::as_const(world).get<Networked>(grip.e) : nullptr;
            if (n && n->onOwnerLeft == NetOwnerLeft::Despawn) {
                const Entity e = grip.e;
                grips_.erase(it);
                world.destroy(e);
            }
        }
        it = next;
    }
}

// ----------------------------------------------------------------------------------------------- a client

std::int32_t NetGrab::owner_of(std::uint32_t netId) const {
    const auto it = s_.client->remotes.find(netId);
    return it == s_.client->remotes.end() ? 0 : it->second.owner;
}

bool NetGrab::refused(std::uint32_t netId) const {
    const auto it = refused_.find(netId);
    return it != refused_.end() && now_ < it->second;
}

bool NetGrab::mine(std::uint32_t netId) const {
    const auto it = claims_.find(netId);
    return it != claims_.end() && it->second.phase != Claim::Phase::Asked;
}

void NetGrab::send_grab(std::uint8_t kind, std::uint32_t netId, const Claim* claim) {
    if (s_.links.empty()) return;  // between two connections
    BitWriter out;
    out.u8(static_cast<std::uint8_t>(Msg::Grab));
    out.varuint(s_.client->generation);
    out.u8(kind);
    out.varuint(netId);
    bool posed = claim != nullptr;
    if (kind == kMove) {
        out.varuint(claim->seq);
        out.flag(claim->phase == Claim::Phase::Flying);
    } else if (kind == kDrop) {
        out.flag(posed);
    }
    if (posed) {
        const World& world = s_.world();
        const DVec3 at = world.to_absolute(world.world_position(claim->e));
        const Quat turn = xrkit::world_rotation(world, claim->e);
        const RigidBody3D* body = world.get<RigidBody3D>(claim->e);
        out.f64(at.x);
        out.f64(at.y);
        out.f64(at.z);
        for (const float v : {turn.x, turn.y, turn.z, turn.w}) out.f32(v);
        write_vec(out, body ? body->velocity : Vec3{});
        write_vec(out, body ? body->angularVelocity : Vec3{});
    }
    const bool loose = kind == kMove;  // the next one says it all again
    s_.send(s_.links.front(), s_.client->server, out, loose ? Delivery::Unreliable : Delivery::ReliableOrdered,
            loose ? kStateChannel : kWorldChannel);
}

XrOwnership::Answer NetGrab::client_request(World& world, Entity thing) {
    const std::uint32_t netId = std::as_const(world).get<Networked>(thing)->netId;
    if (netId == 0) return Answer::Mine;  // only this machine has it
    auto it = claims_.find(netId);
    if (replaying()) {
        if (it == claims_.end()) return refused(netId) ? Answer::Refused : Answer::Mine;
        return it->second.phase == Claim::Phase::Asked ? Answer::Asked : Answer::Mine;
    }
    if (!s_.client->ready || s_.links.empty() || refused(netId)) return Answer::Refused;
    const bool ours = owner_of(netId) == self();
    if (it == claims_.end()) {
        Claim claim;
        claim.e = thing;
        claim.since = now_;
        it = claims_.emplace(netId, claim).first;
        send_grab(kAsk, netId, nullptr);
    } else if (it->second.phase == Claim::Phase::Flying) {
        it->second.phase = Claim::Phase::Held;
        send_grab(kAsk, netId, nullptr);
        return Answer::Mine;
    }
    if (it->second.phase == Claim::Phase::Asked && ours) it->second.phase = Claim::Phase::Held;
    return it->second.phase == Claim::Phase::Asked ? Answer::Asked : Answer::Mine;
}

bool NetGrab::on_refused(BitReader& in) {
    const std::uint64_t generation = in.count(0xffffffffu);
    const auto netId = static_cast<std::uint32_t>(in.count(0x7fffffff));
    if (!in.ok()) return false;
    if (!s_.client || generation != s_.client->generation || claims_.erase(netId) == 0) return true;
    refused_[netId] = now_ + seconds(kRefusedFor);
    return true;
}

void NetGrab::client_after_step() {
    ++now_;
    std::erase_if(refused_, [&](const auto& r) { return now_ >= r.second; });
    if (!s_.client->ready || s_.links.empty()) return;
    const World& world = s_.world();
    // Held without having been asked for: taken before the world said it is shared, or kept across a new server.
    for (const Entity e : holds_here(world)) {
        const std::uint32_t netId = world.get<Networked>(e)->netId;
        if (netId == 0 || claims_.count(netId) != 0 || refused(netId)) continue;
        if (const std::int32_t owner = owner_of(netId); owner == 0 || owner == self()) client_request(s_.world(), e);
    }
    for (auto it = claims_.begin(); it != claims_.end();) {
        const std::uint32_t netId = it->first;
        Claim& claim = it->second;
        const auto remote = s_.client->remotes.find(netId);
        if (remote == s_.client->remotes.end() || remote->second.e != claim.e || !world.alive(claim.e)) {
            it = claims_.erase(it);
            continue;
        }
        const bool owned = remote->second.owner == self();
        const bool wanted = in_hand(world, claim.e, true);
        bool over = false;
        if (claim.phase == Claim::Phase::Asked) {
            if (owned) {
                claim.phase = Claim::Phase::Held;
            } else if (!wanted) {
                send_grab(kDrop, netId, nullptr);  // let go before the answer came
                over = true;
            } else if (now_ - claim.since > seconds(kAskPatience)) {
                refused_[netId] = now_ + seconds(kRefusedFor);
                over = true;
            }
        } else if (!owned) {
            over = true;  // another player has it, or the server took it back
        }
        if (!over && claim.phase != Claim::Phase::Asked) {
            if (claim.phase == Claim::Phase::Held && !wanted) {
                claim.phase = Claim::Phase::Flying;
                claim.since = now_;
                claim.still = 0;
            } else if (claim.phase == Claim::Phase::Flying && wanted) {
                claim.phase = Claim::Phase::Held;
            }
            if (claim.phase == Claim::Phase::Flying) {
                const RigidBody3D* body = world.get<RigidBody3D>(claim.e);
                const bool moves = body && body->type == BodyType::Dynamic;
                const bool still =
                    moves && length(body->velocity) < kAtRest && length(body->angularVelocity) < kAtRestSpin;
                claim.still = still ? claim.still + 1 : 0;
                over = !moves || claim.still >= static_cast<int>(seconds(0.5)) ||
                       now_ - claim.since >= seconds(kLongestFlight / 2);
                if (over) send_grab(kDrop, netId, &claim);
            }
            // Half the steps: a client's hold is as smooth as what the server sends the others.
            if (!over && now_ % 2 == 0) {
                ++claim.seq;
                send_grab(kMove, netId, &claim);
            }
        }
        // What the server said while the thing was in the hand is old news: only the newest may be written now.
        if (over)
            while (remote->second.samples.size() > 1) remote->second.samples.pop_front();
        it = over ? claims_.erase(it) : std::next(it);
    }
}

void NetGrab::after_step() {
    if (s_.match) return;
    if (s_.role == SessionRole::Server) server_after_step();
    if (s_.role == SessionRole::Client && !replaying()) client_after_step();
}

std::vector<Loan> NetGrab::loans() const {
    const World& world = s_.world();
    std::vector<Loan> out;
    for (const auto& [bits, grip] : grips_) {
        const Networked* n = world.alive(grip.e) ? world.get<Networked>(grip.e) : nullptr;
        if (n && n->netId != 0 && grip.before != static_cast<std::int32_t>(grip.peer))
            out.push_back({n->netId, grip.before});
    }
    return out;
}

void NetGrab::reset() {
    World& world = s_.world();
    for (const auto& [bits, grip] : grips_)
        if (Networked* n = world.alive(grip.e) ? world.get<Networked>(grip.e) : nullptr)
            if (static_cast<std::int32_t>(grip.peer) != self()) n->remote = false;
    grips_.clear();
    claims_.clear();
    refused_.clear();
}

}  // namespace fa::net
