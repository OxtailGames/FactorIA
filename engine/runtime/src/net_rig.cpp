#include "net_rig.h"

#include <algorithm>
#include <cmath>
#include <tuple>
#include <utility>

#include "engine_impl.h"
#include "fa/core/log.h"
#include "fa/scene/components.h"
#include "fa/scene/networked.h"
#include "fa/scene/world.h"
#include "fa/scene/xr_origin.h"
#include "net_predict.h"
#include "xr_interaction_common.h"

namespace fa::net {

namespace {

constexpr std::uint64_t kRigKeptSamples = 64;
constexpr float kRigPredictedJump = 1.0f;  // metres a step: less, on a predicted rig, is its twin of the client's move
constexpr double kRigTeleportSeconds = 1.5;  // what may be saved up of rigMaxSpeed, for a teleport
constexpr float kRigRebaseNoise = 1e-3f;     // metres: what a shift of the floating origin may round away
constexpr float kRootTwo = 1.41421356f;
constexpr int kRigTurnSteps = 1023;  // each way of zero, in 11 bits
constexpr double kRigFlood = 3.0;    // times what a rig sends in a second: past it, its messages are dropped
constexpr std::uint32_t kRigPartsMask = (1u << kXrRigRoles) - 1;

// The steps between two messages about a rig: its Networked.rate (20 a second when unset).
std::uint64_t steps_between(int tickRate, float rate) {
    const double steps = std::ceil(tickRate / static_cast<double>(rate > 0 ? rate : 20.0f) - 1e-6);
    return static_cast<std::uint64_t>(std::clamp(steps, 1.0, 600.0));
}

bool same_vec(const Vec3& a, const Vec3& b) { return a.x == b.x && a.y == b.y && a.z == b.z; }

double between(const DVec3& a, const DVec3& b) {
    const double x = a.x - b.x, y = a.y - b.y, z = a.z - b.z;
    return std::sqrt(x * x + y * y + z * z);
}

// What a rig's pose is told in: the nearest ancestor that every machine knows by its net id; null: the world.
Entity space_of(const World& world, Entity rig) {
    for (Entity p = world.parent(rig); p != kNullEntity; p = world.parent(p))
        if (const Networked* n = world.get<Networked>(p); n && n->netId != 0) return p;
    return kNullEntity;
}

std::uint32_t space_id(const World& world, Entity space) {
    return space == kNullEntity ? 0u : world.get<Networked>(space)->netId;
}

// Where `e` is from `space`, in its turn and in metres (its scale does not count); absolute without one.
std::pair<DVec3, Quat> pose_in(const World& world, Entity e, Entity space) {
    const Vec3 at = world.world_position(e);
    const Quat rotation = xrkit::world_rotation(world, e);
    if (space == kNullEntity) return {world.to_absolute(at), rotation};
    const Quat back = xrkit::world_rotation(world, space).conjugate();
    const Vec3 off = back.rotate(at - world.world_position(space));
    return {DVec3{off.x, off.y, off.z}, normalize(back * rotation)};
}

void set_pose_in(World& world, Entity e, Entity space, const DVec3& at, Quat rotation) {
    if (space == kNullEntity) return xrkit::set_world_pose(world, e, world.to_local(at), rotation);
    const Quat frame = xrkit::world_rotation(world, space);
    const Vec3 off{static_cast<float>(at.x), static_cast<float>(at.y), static_cast<float>(at.z)};
    xrkit::set_world_pose(world, e, std::as_const(world).world_position(space) + frame.rotate(off),
                          normalize(frame * rotation));
}

void write_at(BitWriter& out, const DVec3& at) {
    out.f64(at.x);
    out.f64(at.y);
    out.f64(at.z);
}

bool read_at(BitReader& in, DVec3& at) {
    at.x = in.f64();
    at.y = in.f64();
    at.z = in.f64();
    const auto near_enough = [](double v) { return std::fabs(v) <= kMaxNetCoordinate; };
    return in.ok() && near_enough(at.x) && near_enough(at.y) && near_enough(at.z);
}

}  // namespace

// The three smallest of the four numbers: the largest is what makes them a unit.
void write_rig_rotation(BitWriter& out, Quat rotation) {
    const Quat q = normalize(rotation);
    const float v[4] = {q.x, q.y, q.z, q.w};
    int largest = 0;
    for (int i = 1; i < 4; ++i)
        if (std::fabs(v[i]) > std::fabs(v[largest])) largest = i;
    const float sign = v[largest] < 0 ? -1.0f : 1.0f;
    out.bits(static_cast<std::uint64_t>(largest), 2);
    for (int i = 0; i < 4; ++i) {
        if (i == largest) continue;
        const float unit = std::isfinite(v[i]) ? std::clamp(v[i] * sign * kRootTwo, -1.0f, 1.0f) : 0.0f;
        out.bits(static_cast<std::uint64_t>(std::lround(unit * static_cast<float>(kRigTurnSteps)) + kRigTurnSteps), 11);
    }
}

Quat read_rig_rotation(BitReader& in) {
    const int largest = static_cast<int>(in.bits(2));
    float v[4] = {0, 0, 0, 0};
    float rest = 1.0f;
    for (int i = 0; i < 4; ++i) {
        if (i == largest) continue;
        const int step = static_cast<int>(in.bits(11)) - kRigTurnSteps;
        v[i] = std::min(1.0f, static_cast<float>(step) / static_cast<float>(kRigTurnSteps)) / kRootTwo;
        rest -= v[i] * v[i];
    }
    v[largest] = std::sqrt(std::max(0.0f, rest));
    return normalize(Quat{v[0], v[1], v[2], v[3]});
}

void write_rig_parts(BitWriter& out, const XrRigPose& parts) {
    out.bits(parts.present, kXrRigRoles);
    out.bits(parts.known, kXrRigRoles);
    for (int i = 0; i < kXrRigRoles; ++i) {
        if ((parts.known & (1u << i)) == 0) continue;
        const Vec3& p = parts.position[static_cast<std::size_t>(i)];
        for (const float v : {p.x, p.y, p.z}) {  // millimetres
            const float held = std::isfinite(v) ? std::clamp(v * 1000.0f, -32767.0f, 32767.0f) : 0.0f;
            out.bits(static_cast<std::uint64_t>(std::lround(held) + 32768), 16);
        }
        write_rig_rotation(out, parts.rotation[static_cast<std::size_t>(i)]);
    }
}

void read_rig_parts(BitReader& in, XrRigPose& parts) {
    parts = {};
    parts.present = static_cast<std::uint16_t>(in.bits(kXrRigRoles) & kRigPartsMask);
    parts.known = static_cast<std::uint16_t>(in.bits(kXrRigRoles) & kRigPartsMask);
    if ((parts.known & ~parts.present) != 0) in.fail();
    for (int i = 0; i < kXrRigRoles && in.ok(); ++i) {
        if ((parts.known & (1u << i)) == 0) continue;
        float v[3];
        for (float& each : v) each = static_cast<float>(static_cast<int>(in.bits(16)) - 32768) / 1000.0f;
        parts.position[static_cast<std::size_t>(i)] = {v[0], v[1], v[2]};
        parts.rotation[static_cast<std::size_t>(i)] = read_rig_rotation(in);
    }
}

bool NetRig::replaying() const { return s_.prediction && s_.prediction->replaying(); }

double NetRig::cap() const {
    return static_cast<double>(std::max(0.0f, s_.server->options.rigMaxSpeed)) * kRigTeleportSeconds;
}

bool NetRig::rig_of(Entity e, std::uint32_t owner) const {
    const World& world = s_.world();
    if (e == kNullEntity || !world.alive(e) || world.pending_destroy(e) || !world.get<XROrigin>(e)) return false;
    const Networked* n = world.get<Networked>(e);
    return n && world.get<Transform>(e) && n->owner == static_cast<std::int32_t>(owner);
}

void NetRig::rebase(ServerRig& rig) {
    const World& world = s_.world();
    const Entity space = space_of(world, rig.e);
    rig.space = space_id(world, space);
    std::tie(rig.at, rig.rotation) = pose_in(world, rig.e, space);
    rig.written = *world.get<Transform>(rig.e);
    rig.origin = world.origin();
}

void NetRig::place_again(ServerRig& rig) {
    rig.epoch = ++epochs_;
    rig.placeDue = true;
}

void NetRig::refill(ServerRig& rig) {
    rig.budget = cap();
    rig.heard = s_.tick;
}

bool NetRig::on_rig(Peer& peer, BitReader& in) {
    const auto generation = static_cast<std::uint32_t>(in.varuint());
    const std::uint64_t epoch = in.varuint();
    const std::uint64_t seq = in.varuint();
    const auto netId = static_cast<std::uint32_t>(in.count(0xffffffffu));
    const bool on = in.flag();
    DVec3 at;
    Quat rotation;
    XrRigPose parts;
    std::uint32_t space = 0;  // the net id of what the pose is from; 0: the world
    if (on) {
        space = static_cast<std::uint32_t>(in.count(0xffffffffu));
        if (!read_at(in, at)) return false;
        rotation = read_rig_rotation(in);
        read_rig_parts(in, parts);
    }
    if (!in.ok()) return false;
    if (!s_.server || generation != s_.server->generation || !peer.ready) return true;  // about a scene that is gone

    const auto found = s_.server->entities.find(netId);
    const Entity e = found == s_.server->entities.end() ? kNullEntity : found->second.e;
    const bool owned = rig_of(e, peer.id);
    const float rate = owned ? std::as_const(s_.world()).get<Networked>(e)->rate : 0.0f;
    const double sent = s_.tick_rate() / static_cast<double>(steps_between(s_.tick_rate(), rate));
    if (!s_.allow(peer.rigMessages, kRigFlood * std::max(20.0, sent))) {
        ++peer.refusedCalls;
        if (flooded_.insert(peer.id).second)
            FA_WARN("net", "peer {} sends more about its headset than a rig does: what is over is dropped", peer.id);
        return true;
    }
    if (!owned) return true;  // not (any more) a rig of this player's
    const auto [it, made] = rigs_.try_emplace(netId);
    ServerRig& rig = it->second;
    if (made || rig.peer != peer.id || rig.e != e) {
        rig = {};
        rig.e = e;
        rig.peer = peer.id;
        rebase(rig);
        place_again(rig);
        refill(rig);
        rig.placeDue = false;  // it has not asked yet
    }
    if (on && epoch == 0) {  // where am I?
        rig.placeDue = true;
        rig.seq = seq;
        rig.off = false;
        return true;
    }
    if (seq <= rig.seq) return true;  // late
    // Sent before the server placed it: not where the rig is, but its head and hands are still where they are in it.
    const bool stale = epoch != rig.epoch;
    rig.seq = seq;
    if (!on) {
        rig.off = true;
        rig.parts.known = 0;
        rig.fresh = true;
        return true;
    }

    const ServerOptions& options = s_.server->options;
    const char* refused = nullptr;
    if (options.rigMaxReach > 0)
        for (int i = 0; i < kXrRigRoles; ++i)
            if ((parts.known & (1u << i)) != 0 &&
                !(length(parts.position[static_cast<std::size_t>(i)]) <= options.rigMaxReach))
                refused = "the head or a hand is too far from the origin";
    // Nor is a pose from another parent than the server has it under: one of the two has not caught up.
    if (stale || space != rig.space) {
        if (refused) return true;
        rig.parts = parts;
        rig.fresh = true;
        rig.off = false;
        return true;
    }
    const double regained =
        static_cast<double>(options.rigMaxSpeed) * static_cast<double>(s_.tick - rig.heard) / s_.tick_rate();
    const double budget = options.rigMaxSpeed > 0 ? std::min(cap(), rig.budget + regained) : 0;
    const double moved = between(at, rig.at);
    if (!refused && options.rigMaxSpeed > 0 && moved > budget + 0.01) refused = "the origin moved too fast";
    if (refused) {
        place_again(rig);
        if (warned_.insert(peer.id).second)
            FA_WARN("net",
                    "a headset pose of peer {} is refused ({}): its rig goes back to where the server has it. A game "
                    "whose players move faster or reach further hosts with a higher rigMaxSpeed or rigMaxReach (0: no "
                    "limit)",
                    peer.id, refused);
        return true;
    }
    rig.budget = std::max(0.0, budget - moved);
    rig.heard = s_.tick;
    rig.at = at;
    rig.rotation = rotation;
    rig.parts = parts;
    rig.fresh = true;
    rig.off = false;
    return true;
}

void NetRig::before_step() {
    World& world = s_.world();
    const World& read = world;
    for (auto it = rigs_.begin(); it != rigs_.end();) {
        ServerRig& rig = it->second;
        if (!rig_of(rig.e, rig.peer)) {  // given to another, or gone
            if (world.alive(rig.e))
                if (const Networked* n = read.get<Networked>(rig.e); n && n->remote)
                    world.get<Networked>(rig.e)->remote = false;
            it = rigs_.erase(it);
            continue;
        }
        const Transform& now = *read.get<Transform>(rig.e);
        const bool predicted = read.get<Networked>(rig.e)->predict;
        // A shift of the floating origin moves every root: that is not the game moving this one.
        const DVec3 shift = read.origin() - rig.origin;
        const bool shifted = read.parent(rig.e) == kNullEntity && (shift.x != 0 || shift.y != 0 || shift.z != 0);
        Vec3 was = rig.written.position;
        if (shifted) was -= Vec3{static_cast<float>(shift.x), static_cast<float>(shift.y), static_cast<float>(shift.z)};
        // Moved or given another parent by something here since it was last written: a server script places it, and
        // that wins.
        const bool placed =
            space_id(read, space_of(read, rig.e)) != rig.space ||
            (predicted ? length(now.position - was) > kRigPredictedJump
                       : (shifted ? length(now.position - was) > kRigRebaseNoise : !same_vec(now.position, was)) ||
                             !same_vec(now.rotation, rig.written.rotation));
        // With the headset off too: what its player says when it is back on is measured from there.
        if (placed) {
            rebase(rig);
            refill(rig);
            if (!rig.off) place_again(rig);
        }
        if (rig.fresh) {
            rig.fresh = false;
            if (!rig.off) set_pose_in(world, rig.e, space_of(read, rig.e), rig.at, rig.rotation);
            xr_write_rig(world, rig.e, rig.parts);
            rig.news = true;
        }
        rig.written = *read.get<Transform>(rig.e);
        rig.origin = read.origin();
        const bool remote = !rig.off;  // the physics here follows the player
        if (read.get<Networked>(rig.e)->remote != remote) world.get<Networked>(rig.e)->remote = remote;
        ++it;
    }
}

void NetRig::tell(std::uint32_t netId, std::uint32_t owner, const XrRigPose& parts) {
    BitWriter out;
    out.u8(static_cast<std::uint8_t>(Msg::RigPose));
    out.varuint(s_.server->generation);
    out.varuint(s_.tick);
    out.varuint(netId);
    write_rig_parts(out, parts);
    for (auto& [id, peer] : s_.server->peers) {
        if (!peer.ready || peer.stuck || id == owner) continue;
        const auto known = peer.entities.find(netId);
        if (known == peer.entities.end() || !known->second.relevant) continue;
        s_.send(s_.links[peer.link], peer.remote, out, Delivery::Unreliable, kStateChannel);
        peer.stateBytes += out.byte_size();
    }
}

void NetRig::send() {
    World& world = s_.world();
    const World& read = world;
    for (auto& [netId, rig] : rigs_) {
        if (!world.alive(rig.e)) continue;
        if (std::exchange(rig.placeDue, false)) {
            const auto peer = s_.server->peers.find(rig.peer);
            if (peer != s_.server->peers.end() && peer->second.ready && !peer->second.stuck) {
                BitWriter out;
                out.u8(static_cast<std::uint8_t>(Msg::RigPlace));
                out.varuint(s_.server->generation);
                out.varuint(netId);
                out.varuint(rig.epoch);
                const Entity space = space_of(read, rig.e);
                const auto [at, rotation] = pose_in(read, rig.e, space);
                out.varuint(space_id(read, space));
                write_at(out, at);
                write_rig_rotation(out, rotation);
                if (!s_.send(s_.links[peer->second.link], peer->second.remote, out, Delivery::ReliableOrdered,
                             kWorldChannel))
                    peer->second.stuck = true;
            }
        }
        // As its player says them, and once a second to whoever missed it.
        if (rig.parts.present != 0 && (rig.news || s_.tick - rig.told >= static_cast<std::uint64_t>(s_.tick_rate()))) {
            rig.news = false;
            rig.told = s_.tick;
            tell(netId, rig.peer, rig.parts);
        }
    }
    // The server's own player: what the headset here says.
    const Entity origin = xr_active_origin(world);
    const Networked* n = origin != kNullEntity ? read.get<Networked>(origin) : nullptr;
    if (!n || n->netId == 0 || n->owner != static_cast<std::int32_t>(s_.server->self)) return;
    const xr::Tracking& tracking = s_.game.input.xr_tracking();
    const bool on = tracking.state != xr::SessionState::Off;
    if ((!on && !hostShown_) || s_.tick < hostDue_) return;
    hostShown_ = true;
    hostDue_ = s_.tick + steps_between(s_.tick_rate(), n->rate);
    XrRigPose parts = xr_read_rig(world, origin);
    if (!on || !tracking.head.orientationValid) parts.known = static_cast<std::uint16_t>(parts.known & ~1u);
    tell(n->netId, s_.server->self, parts);
}

void NetRig::drop_peer(std::uint32_t peer) {
    World& world = s_.world();
    const World& read = world;
    std::erase_if(rigs_, [&](const auto& entry) {
        const ServerRig& rig = entry.second;
        if (rig.peer != peer) return false;
        if (world.alive(rig.e))
            if (const Networked* n = read.get<Networked>(rig.e); n && n->remote)
                world.get<Networked>(rig.e)->remote = false;
        return true;
    });
    warned_.erase(peer);
    flooded_.erase(peer);
}

Entity NetRig::origin_of(std::uint32_t netId) const {
    const auto it = s_.client->remotes.find(netId);
    if (it == s_.client->remotes.end()) return kNullEntity;
    const Entity e = it->second.e;
    const World& world = s_.world();
    return e != kNullEntity && world.alive(e) && world.get<XROrigin>(e) && world.get<Transform>(e) ? e : kNullEntity;
}

bool NetRig::mine(Entity e) const {
    if (netId_ == 0 || (epoch_ == 0 && !lost_) || !s_.client) return false;
    const Entity origin = origin_of(netId_);
    return origin != kNullEntity && (e == origin || xr_rig_part(s_.world(), origin, e));
}

void NetRig::after_step() {
    if (replaying()) return;  // what was sent then has been sent
    ClientState& c = *s_.client;
    if (!c.ready) return;
    World& world = s_.world();
    const World& read = world;
    std::uint32_t netId = 0;
    Entity origin = kNullEntity;
    float rate = 0;
    const xr::Tracking& tracking = s_.game.input.xr_tracking();
    if (tracking.state != xr::SessionState::Off) {
        origin = xr_active_origin(world);
        const Networked* n = origin != kNullEntity ? read.get<Networked>(origin) : nullptr;
        const auto found = n ? c.remotes.find(n->netId) : c.remotes.end();
        if (found != c.remotes.end() && found->second.owner == static_cast<std::int32_t>(c.localPeer) &&
            origin_of(n->netId) == origin) {
            netId = n->netId;
            rate = n->rate;
        }
    }
    const auto begin = [&](BitWriter& out, std::uint32_t about, bool on) {
        out.u8(static_cast<std::uint8_t>(Msg::Rig));
        out.varuint(c.generation);
        out.varuint(lost_ ? 0 : epoch_);
        out.varuint(++seq_);
        out.varuint(about);
        out.flag(on);
    };
    if (netId != netId_) {
        if (netId_ != 0 && told_ && !s_.links.empty()) {  // the headset is off, or the rig another's
            BitWriter out;
            begin(out, netId_, false);
            s_.send(s_.links.front(), c.server, out, Delivery::ReliableOrdered, kWorldChannel);
        }
        netId_ = netId;
        told_ = lost_ = false;
        epoch_ = 0;
        wait_ = 0;
    }
    if (netId_ == 0 || s_.links.empty()) return;
    if (wait_ > 0) {
        --wait_;
        return;
    }
    wait_ = static_cast<int>(steps_between(s_.tick_rate(), rate)) - 1;
    XrRigPose parts = xr_read_rig(world, origin);
    if (!tracking.head.orientationValid) parts.known = static_cast<std::uint16_t>(parts.known & ~1u);
    BitWriter out;
    begin(out, netId_, true);
    told_ = true;
    const Entity space = space_of(read, origin);
    const auto [at, rotation] = pose_in(read, origin, space);
    out.varuint(space_id(read, space));
    write_at(out, at);
    write_rig_rotation(out, rotation);
    write_rig_parts(out, parts);
    s_.send(s_.links.front(), c.server, out, Delivery::Unreliable, kStateChannel);
}

bool NetRig::on_place(BitReader& in) {
    const auto generation = static_cast<std::uint32_t>(in.varuint());
    const auto netId = static_cast<std::uint32_t>(in.count(0xffffffffu));
    const std::uint64_t epoch = in.varuint();
    const auto space = static_cast<std::uint32_t>(in.count(0xffffffffu));
    DVec3 at;
    if (!read_at(in, at)) return false;
    const Quat rotation = read_rig_rotation(in);
    if (!in.ok()) return false;
    ClientState& c = *s_.client;
    if (!c.ready || generation != c.generation || netId_ == 0 || netId != netId_) return true;
    if (epoch <= epoch_ && !replaying()) return true;  // had already; a step played again had it taken back
    World& world = s_.world();
    const Entity origin = origin_of(netId);
    // Under another parent here than on the server: not taken, and asked for again until the two agree.
    if (origin != kNullEntity && space_id(world, space_of(world, origin)) != space) {
        lost_ = true;
        return true;
    }
    lost_ = false;
    epoch_ = std::max(epoch_, epoch);
    if (origin != kNullEntity) set_pose_in(world, origin, space_of(world, origin), at, rotation);
    return true;
}

bool NetRig::on_pose(BitReader& in) {
    const auto generation = static_cast<std::uint32_t>(in.varuint());
    const std::uint64_t tick = in.varuint();
    const auto netId = static_cast<std::uint32_t>(in.count(0xffffffffu));
    XrRigPose parts;
    read_rig_parts(in, parts);
    if (!in.ok()) return false;
    ClientState& c = *s_.client;
    if (!c.ready || generation != c.generation || !c.remotes.contains(netId) || (netId_ != 0 && netId == netId_))
        return true;
    std::deque<Sample>& samples = others_[netId];
    if (samples.empty() || static_cast<double>(tick) > samples.back().tick)
        samples.push_back({static_cast<double>(tick), parts});
    while (samples.size() > kRigKeptSamples) samples.pop_front();
    return true;
}

void NetRig::apply(double at) {
    World& world = s_.world();
    for (auto it = others_.begin(); it != others_.end();) {
        const auto remote = s_.client->remotes.find(it->first);
        if (remote == s_.client->remotes.end()) {
            it = others_.erase(it);
            continue;
        }
        std::deque<Sample>& samples = it->second;
        const Entity origin = origin_of(it->first);
        ++it;
        if (origin == kNullEntity || !remote->second.relevant || samples.empty() || mine(origin)) continue;
        const bool newest = !std::isfinite(at) || !remote->second.interpolate;
        while (samples.size() > 1 && (newest || samples[1].tick <= at)) samples.pop_front();
        XrRigPose parts = samples.front().parts;
        if (samples.size() > 1 && at > samples.front().tick) {
            const Sample& next = samples[1];
            const float t = static_cast<float>(
                std::clamp((at - samples.front().tick) / (next.tick - samples.front().tick), 0.0, 1.0));
            for (std::size_t i = 0; i < parts.position.size(); ++i) {
                if ((parts.known & next.parts.known & (1u << i)) == 0) continue;
                parts.position[i] = lerp(parts.position[i], next.parts.position[i], t);
                parts.rotation[i] = slerp(parts.rotation[i], next.parts.rotation[i], t);
            }
        }
        xr_write_rig(world, origin, parts);
    }
}

void NetRig::reset() {
    rigs_.clear();
    warned_.clear();
    flooded_.clear();
    hostShown_ = false;
    hostDue_ = 0;
    netId_ = 0;
    epoch_ = 0;
    told_ = lost_ = false;
    wait_ = 0;
    others_.clear();
}

}  // namespace fa::net
