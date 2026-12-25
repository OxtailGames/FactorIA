// Host migration (docs/MULTIPLAYER.md, "Host migration"; docs/design/NETWORK_REPLICATION.md). The server tells every
// client who takes its place if it goes, in order, and tells those players what they need for it. Nobody votes: when
// the server is gone, the list each client holds says who turns its world into the server's and whom the others follow.
// A relay room only goes to a player the server named to the relay; over direct connections the players take turns by
// the clock. What the next server is given of the others is the hash of their secrets, never the secrets: a hostile
// player in that place can do what a hostile host can, and nothing more.
#include <algorithm>
#include <cstring>
#include <utility>

#include "fa/core/crypto.h"
#include "fa/platform/net/address.h"
#include "fa/runtime/internal/world_streamer.h"
#include "net_grab.h"
#include "net_internal.h"
#include "net_match.h"
#include "net_predict.h"

namespace fa::net {

namespace {

using State = Replication::State;

constexpr std::uint64_t kClaimStepUs = 4'000'000;  // a relay lets each next heir in this much later
constexpr std::uint32_t kNetIdBlock = 1024;        // nextNetId is told rounded up to this
constexpr std::size_t kMaxHeirAddress = 128;
constexpr std::size_t kMaxPlaces = 1024;
constexpr std::size_t kMaxLoans = 1024;

template <std::size_t N>
void write_bytes(BitWriter& out, const std::array<std::uint8_t, N>& bytes) {
    for (const std::uint8_t byte : bytes) out.u8(byte);
}

template <std::size_t N>
void read_bytes(BitReader& in, std::array<std::uint8_t, N>& bytes) {
    for (std::uint8_t& byte : bytes) byte = in.u8();
}

std::vector<crypto::Ed25519PublicKey> keys_of(const std::vector<MigrationHeir>& heirs) {
    std::vector<crypto::Ed25519PublicKey> out;
    for (const MigrationHeir& heir : heirs)
        if (heir.key) out.push_back(*heir.key);
    return out;
}

// The way to `heir` from now on, for the reconnections of this client.
TransportFactory reach_factory(const std::shared_ptr<const MigrationRoad>& road, MigrationHeir heir,
                               std::vector<crypto::Ed25519PublicKey> keys) {
    return [road, to = std::move(heir), may = std::move(keys)] { return road->reach(to, may); };
}

bool same_heirs(const std::vector<MigrationHeir>& a, const std::vector<MigrationHeir>& b) {
    return a.size() == b.size() && std::equal(a.begin(), a.end(), b.begin(), [](const auto& x, const auto& y) {
               return x.peer == y.peer && x.address == y.address && x.key == y.key;
           });
}

struct Candidate {
    std::uint64_t delay = 0;  // round trip, in steps of 6 ticks: a small change does not reorder
    MigrationHeir heir;
    std::array<std::uint8_t, 16> member{};  // at the relay
    bool local = false;                     // seen at a loopback address
};

// The players who could take the server's place now, best first: lowest delay, then peer number.
std::vector<Candidate> candidates(const State& s) {
    const ServerState& server = *s.server;
    const Link* room = nullptr;
    for (const Link& link : s.links)
        if (link.relay) room = &link;
    std::vector<Candidate> out;
    for (const auto& [id, p] : server.peers) {
        if (!p.hello || !p.ready || !p.joined || p.closing || p.watching || !p.canHost || p.resume.seconds == 0)
            continue;
        const Link& link = s.links[p.link];
        Candidate c;
        c.delay = static_cast<std::uint64_t>(std::max(p.rtt, 0.0) / 6.0);
        c.heir.peer = id;
        c.heir.key = p.key;
        if (room) {  // with a room, its players: the others could not follow them there
            if (link.relay != room->relay) continue;
            c.member = link.relay->member(p.remote);
            if (c.member == std::array<std::uint8_t, 16>{}) continue;
        } else {
            const auto stats = link.transport->stats(p.remote);
            if (!stats || !p.key || stats->address.size() > kMaxHeirAddress) continue;
            c.heir.address = stats->address;
            const auto parsed = Address::parse(c.heir.address);
            c.local = parsed.ok() && parsed->is_loopback();
        }
        out.push_back(std::move(c));
    }
    // A player on the server's own machine is of no use to those elsewhere.
    if (std::any_of(out.begin(), out.end(), [](const Candidate& c) { return !c.local; }))
        std::erase_if(out, [](const Candidate& c) { return c.local; });
    std::sort(out.begin(), out.end(), [](const Candidate& a, const Candidate& b) {
        return a.delay != b.delay ? a.delay < b.delay : a.heir.peer < b.heir.peer;
    });
    if (out.size() > kMaxHeirs) out.resize(kMaxHeirs);
    return out;
}

Estate estate_of(const State& s) {
    const ServerState& server = *s.server;
    Estate estate;
    estate.nextPeer = server.nextPeer;
    estate.nextNetId = (server.nextNetId / kNetIdBlock + 1) * kNetIdBlock;
    estate.options = server.options;
    const auto add = [&estate](const Peer& p) {
        if (!p.hello || p.closing || p.watching || !p.resume.joinedOnce || p.resume.seconds == 0) return;
        Place place{p.id, p.team, p.resume.token, {}};
        if (!p.resume.hashed) place.hash = token_hash(p.resume.token);
        if (p.resume.previous) place.previous = p.resume.hashed ? *p.resume.previous : token_hash(*p.resume.previous);
        estate.places.push_back(place);
    };
    for (const auto& [id, p] : server.peers) add(p);
    for (const auto& [id, away] : server.away) add(away.peer);
    if (estate.places.size() > kMaxPlaces) estate.places.resize(kMaxPlaces);
    if (s.grab) estate.loans = s.grab->loans();
    if (estate.loans.size() > kMaxLoans) estate.loans.resize(kMaxLoans);
    return estate;
}

void write_list(BitWriter& out, const ServerState& server, const Estate* estate) {
    out.u8(static_cast<std::uint8_t>(Msg::Heirs));
    out.varuint(server.heirList);
    out.u8(static_cast<std::uint8_t>(server.options.migration));
    out.u8(static_cast<std::uint8_t>(server.heirs.size()));
    for (const MigrationHeir& heir : server.heirs) {
        out.varuint(heir.peer);
        out.str(heir.address);
        out.flag(heir.key.has_value());
        if (heir.key) write_bytes(out, *heir.key);
    }
    out.flag(estate != nullptr);
    if (!estate) return;
    out.varuint(estate->nextPeer);
    out.varuint(estate->nextNetId);
    out.f32(estate->options.radius);
    out.f32(estate->options.grabReach);
    out.f32(estate->options.rigMaxSpeed);
    out.f32(estate->options.rigMaxReach);
    out.varuint(estate->options.maxBytesPerSecond);
    out.varuint(static_cast<std::uint64_t>(std::max(estate->options.maxPeers, 0)));
    out.varuint(static_cast<std::uint64_t>(std::max(estate->options.sendRate, 0)));
    out.varuint(static_cast<std::uint64_t>(std::max(estate->options.reconnectSeconds, 0)));
    out.varuint(estate->places.size());
    for (const Place& place : estate->places) {
        out.varuint(place.peer);
        out.varint(place.team);
        write_bytes(out, place.hash);
        out.flag(place.previous.has_value());
        if (place.previous) write_bytes(out, *place.previous);
    }
    out.varuint(estate->loans.size());
    for (const Loan& loan : estate->loans) {
        out.varuint(loan.netId);
        out.varint(loan.before);
    }
}

// The index of this machine in the list, or -1.
int my_turn(const ClientState& c) {
    for (std::size_t i = 0; i < c.heirs.heirs.size(); ++i)
        if (c.heirs.heirs[i].peer == c.localPeer) return static_cast<int>(i);
    return -1;
}

bool may_take_over(const ClientState& c) { return c.heirs.estate && c.hasWorld && my_turn(c) >= 0; }

// This machine's world becomes the server's: it takes what the server owned, keeps every network id, layout number and
// peer number, and waits for the others to come back by the road of a reconnection.
void take_over(State& s, ClaimedWay way) {
    ClientState& c = *s.client;
    World& world = s.world();
    const Estate estate = std::move(*c.heirs.estate);
    client_apply_newest(s);
    s.leftHost = c.host;

    auto server = std::make_unique<ServerState>();
    server->options = estate.options;
    server->options.migration = c.heirs.mode;
    server->hosted = server->options;
    server->self = c.localPeer;
    server->generation = c.generation;
    server->heirList = c.heirs.version;  // the next one is newer for the relay
    server->nextPeer = std::max(estate.nextPeer, c.localPeer + 1);
    server->nextNetId = std::max(estate.nextNetId, static_cast<std::uint32_t>(s.game.netRoster.ids.size()) + 1);

    // Layout numbers as the clients know them; one this machine was never told of stays unused.
    BitWriter none;
    encode_layout(none, {});
    server->layouts.push_back(none.data());
    for (const auto& [id, fields] : c.layouts) {
        if (id < 2 || id > kMaxLayouts) continue;
        if (server->layouts.size() < id) server->layouts.resize(id);
        BitWriter w;
        encode_layout(w, fields);
        server->layouts[id - 1] = w.data();
    }

    for (auto& [netId, r] : c.remotes) {
        if (!world.alive(r.e) || world.pending_destroy(r.e)) continue;
        // Switched off here for being far: on the server it lives.
        if (r.hidden) world.set_active(r.e, r.active);
        ServerEntity& ent = server->entities[netId];
        ent.netId = netId;
        ent.e = r.e;
        ent.kind = r.kind == SpawnKind::Prefab ? SpawnKind::Full : r.kind;
        ent.sceneId = r.sceneId;
        if (r.kind == SpawnKind::Part) {
            ent.root = r.root;
            ent.part = r.part;
        }
        if (s.game.streamer && (r.kind == SpawnKind::Roster || r.kind == SpawnKind::ById))
            if (const Entity cell = s.game.streamer->cell_of(r.e); cell != kNullEntity) {
                ent.cell = world.id_of(cell);
                server->cellIds[world.id_of(r.e)] = netId;
            }
        server->byEntity[r.e.bits()] = netId;
        server->nextNetId = std::max(server->nextNetId, netId + 1);
    }
    // A part whose tree is gone stands alone.
    for (auto& [netId, ent] : server->entities)
        if (ent.kind == SpawnKind::Part && !server->entities.count(ent.root)) {
            ent.kind = SpawnKind::Full;
            ent.root = 0;
            ent.part = 0;
        }
    std::vector<Entity> destroyed;
    for (const auto& [id, hidden] : c.goneIds) {
        server->goneCells.insert(id);
        if (const Entity e = hidden ? world.find_by_id(id) : kNullEntity; e != kNullEntity) destroyed.push_back(e);
    }
    for (const Entity e : destroyed)
        if (world.alive(e)) world.destroy(e);

    world.each<Networked>([&](Entity e, Networked& n) {
        const auto found = server->byEntity.find(e.bits());
        n.netId = found == server->byEntity.end() ? 0 : found->second;
        n.remote = false;
    });

    // The behaviours that start now that this is the server must not wipe what the old one said.
    for (const auto& [netId, r] : c.remotes) {
        if (r.scriptsOf != r.e || r.scriptValues.empty()) continue;
        Json fields = Json::object();
        for (const auto& [name, value] : r.scriptValues) fields[name] = value.sent;
        s.game.scripts.restore_after_start(r.e, std::move(fields));
    }

    // The others' places, kept for them to come back to.
    const std::uint32_t seconds =
        static_cast<std::uint32_t>(std::max(estate.options.reconnectSeconds, kHeirPlaceSeconds));
    std::set<std::uint32_t> known = {0, server->self};
    for (const Place& place : estate.places) {
        server->nextPeer = std::max(server->nextPeer, place.peer + 1);
        if (place.peer == 0 || place.peer == server->self) continue;
        known.insert(place.peer);
        Away away;
        away.peer.id = place.peer;
        away.peer.team = place.team;
        away.peer.hello = true;
        away.peer.generation = server->generation;
        away.peer.resume.seconds = seconds;
        away.peer.resume.token = place.hash;
        away.peer.resume.previous = place.previous;
        away.peer.resume.hashed = true;
        away.peer.resume.joinedOnce = true;
        away.peer.resume.joinedGeneration = server->generation;
        away.leftUs = std::uint64_t{seconds} * 1'000'000u;
        server->away.emplace(place.peer, std::move(away));
    }
    server->awayClockUs = s.now();

    client_drop_link(s);
    s.takeover.reset();
    s.prediction.reset();
    s.client.reset();
    s.again = {};
    s.road.reset();
    s.server = std::move(server);
    s.role = SessionRole::Server;
    s.lastDisconnect.clear();
    s.listenPort = way.port;
    // Its claims were a client's. What is in a hand here is asked for again, as the server, after the next step.
    if (s.grab) s.grab->reset();
    s.world().set_net_peer(static_cast<std::int32_t>(s.server->self));
    if (s.game.streamer) s.game.streamer->set_session({});
    RelayTransport* const relay = way.relay;
    if (auto added = s.add_link(std::move(way.transport)); !added) return s.lost(added.error().message);
    if (relay) {
        s.links.back().relay = relay;
        s.links.back().relayServer = std::move(way.relayServer);
        s.links.back().room = relay->room_code();
    }
    // A change of server ends every loan: what was on loan is its owner's again, and a hand that still has it asks
    // for it once more.
    for (const Loan& loan : estate.loans) {
        const auto found = s.server->entities.find(loan.netId);
        const Entity e = found == s.server->entities.end() ? kNullEntity : found->second.e;
        Networked* n = e != kNullEntity && world.alive(e) ? world.get<Networked>(e) : nullptr;
        if (!n || n->owner == loan.before) continue;
        n->owner = loan.before;
        s.emit({NetEvent::Type::Owner, static_cast<std::uint32_t>(loan.before), e, loan.netId, {}});
    }
    // What was of the host that left (0 too), and of players the new server knows nothing of: as if each had left.
    std::set<std::uint32_t> gone = {s.leftHost};
    world.each<Networked>([&](Entity, Networked& n) {
        if (n.owner > 0 && !known.count(static_cast<std::uint32_t>(n.owner)))
            gone.insert(static_cast<std::uint32_t>(n.owner));
    });
    for (const std::uint32_t peer : gone) release_ownership(s, peer);
    s.hostDue = true;
    FA_INFO("net", "the host is gone: this machine is the server now, as peer {}", s.server->self);
}

}  // namespace

TokenHash token_hash(const ResumeToken& token) {
    const crypto::Digest digest = crypto::sha256(crypto::ByteView(token.data(), token.size()));
    TokenHash out{};
    std::memcpy(out.data(), digest.data(), out.size());
    return out;
}

void server_heirs(State& s) {
    ServerState& server = *s.server;
    if (server.options.migration == Migration::Off || s.match) return;
    const std::uint64_t every = static_cast<std::uint64_t>(std::max(s.tick_rate() / 4, 1));
    if (!std::exchange(server.heirsDue, false) && s.tick % every != 0) return;
    const std::vector<Candidate> found = candidates(s);
    std::vector<MigrationHeir> heirs;
    heirs.reserve(found.size());
    for (const Candidate& c : found) heirs.push_back(c.heir);
    // A new order waits a second; a player who can no longer be in the list leaves it at once.
    const bool lacking = std::any_of(server.heirs.begin(), server.heirs.end(), [&](const MigrationHeir& old) {
        return std::none_of(heirs.begin(), heirs.end(), [&](const MigrationHeir& now) { return now.peer == old.peer; });
    });
    if (!same_heirs(heirs, server.heirs) &&
        (lacking || heirs.size() != server.heirs.size() || s.tick - server.heirUs >= every * 4)) {
        server.heirs = std::move(heirs);
        server.heirUs = s.tick;
        ++server.heirList;
        std::vector<std::array<std::uint8_t, 16>> members;
        for (const MigrationHeir& heir : server.heirs)
            for (const Candidate& c : found)
                if (c.heir.peer == heir.peer) members.push_back(c.member);
        for (const Link& link : s.links)
            if (link.relay) link.relay->set_heirs(server.heirList, members);
    }
    for (auto& [id, peer] : server.peers)
        peer.everything =
            server.options.migration == Migration::Full && !server.heirs.empty() && server.heirs.front().peer == id;
    if (server.heirList == 0) return;
    const Estate estate = estate_of(s);
    for (auto& [id, peer] : server.peers) {
        if (!peer.hello || !peer.joined || peer.closing || peer.watching) continue;
        const bool heir = std::any_of(server.heirs.begin(), server.heirs.end(),
                                      [&](const MigrationHeir& h) { return h.peer == peer.id; });
        BitWriter out;
        write_list(out, server, heir ? &estate : nullptr);
        if (out.data() == peer.heirsSent) continue;
        if (s.send(s.links[peer.link], peer.remote, out, Delivery::ReliableOrdered, kWorldChannel))
            peer.heirsSent = out.data();
    }
}

void server_goodbye(State& s, std::string& reason) {
    if (!s.server || s.match || s.server->heirs.empty()) return;
    if (!s.endForAll) {
        reason = kHandoverText;
        return;
    }
    ++s.server->heirList;  // the room is nobody's after this
    for (const Link& link : s.links)
        if (link.relay) link.relay->set_heirs(s.server->heirList, {});
}

void client_heirs(State& s, BitReader& in, bool& ok) {
    HeirList list;
    list.version = static_cast<std::uint32_t>(in.varuint());
    const std::uint8_t mode = in.u8();
    const std::size_t count = in.u8();
    ok = mode <= static_cast<std::uint8_t>(Migration::Full) && count <= kMaxHeirs;
    for (std::size_t i = 0; ok && i < count && in.ok(); ++i) {
        MigrationHeir heir;
        heir.peer = static_cast<std::uint32_t>(in.varuint());
        heir.address = in.str(kMaxHeirAddress);
        if (in.flag()) read_bytes(in, heir.key.emplace());
        list.heirs.push_back(std::move(heir));
    }
    if (ok && in.ok() && in.flag()) {
        Estate& estate = list.estate.emplace();
        const auto bounded = [&in](std::uint64_t max) { return std::min(in.varuint(), max); };
        estate.nextPeer = static_cast<std::uint32_t>(bounded(0x3fffffffu));
        estate.nextNetId = static_cast<std::uint32_t>(bounded(0x3fffffffu));
        estate.options.radius = std::clamp(in.f32(), 0.0f, 1.0e6f);
        estate.options.grabReach = std::clamp(in.f32(), 0.0f, 1.0e6f);
        estate.options.rigMaxSpeed = std::clamp(in.f32(), 0.0f, 1.0e6f);
        estate.options.rigMaxReach = std::clamp(in.f32(), 0.0f, 1.0e6f);
        estate.options.maxBytesPerSecond = static_cast<std::size_t>(std::max<std::uint64_t>(bounded(1u << 30), 1024u));
        estate.options.maxPeers = static_cast<int>(std::max<std::uint64_t>(bounded(256), 1));
        estate.options.sendRate = static_cast<int>(std::max<std::uint64_t>(bounded(120), 1));
        estate.options.reconnectSeconds = static_cast<int>(bounded(kMaxReconnectSeconds));
        const std::size_t places = static_cast<std::size_t>(in.count(kMaxPlaces));
        for (std::size_t i = 0; i < places && in.ok(); ++i) {
            Place place;
            place.peer = static_cast<std::uint32_t>(bounded(0x3fffffffu));
            place.team = static_cast<std::int32_t>(std::clamp<std::int64_t>(in.varint(), INT32_MIN, INT32_MAX));
            read_bytes(in, place.hash);
            if (in.flag()) read_bytes(in, place.previous.emplace());
            estate.places.push_back(place);
        }
        const std::size_t loans = static_cast<std::size_t>(in.count(kMaxLoans));
        for (std::size_t i = 0; i < loans && in.ok(); ++i) {
            Loan loan;
            loan.netId = static_cast<std::uint32_t>(bounded(0x7fffffffu));
            loan.before = static_cast<std::int32_t>(std::clamp<std::int64_t>(in.varint(), 0, 0x3fffffff));
            estate.loans.push_back(loan);
        }
    }
    ok = ok && in.ok();
    if (!ok) return;
    list.mode = static_cast<Migration>(mode);
    s.client->heirs = std::move(list);
}

bool host_gone(const State& s, const Event& event) {
    const ClientState& c = *s.client;
    if (c.heirs.heirs.empty() || !s.road || !c.resume.joinedOnce) return false;
    if (event.reason == DisconnectReason::Timeout) return true;
    // A server that closed without ending the session for everybody: it said so, or its process ended.
    return event.reason == DisconnectReason::Remote &&
           (event.text == kHandoverText || event.text == "the server closed" || event.text == "closed");
}

void client_host_lost(State& s, bool polite) {
    ClientState& c = *s.client;
    ClientResume& r = c.resume;
    s.takeover = std::make_unique<Takeover>();
    s.takeover->polite = polite;
    const std::uint64_t all = (c.heirs.heirs.size() + 2) * kHeirWindowUs;
    r.leftUs = std::max(r.leftUs, all);
    r.waitUs = 0;
    if (s.road->relayed) {
        // The relay lets the heirs in one after another, so each asks when its turn has come.
        const int turn = my_turn(c);
        if (turn >= 0) s.takeover->claimAtUs = static_cast<std::uint64_t>(turn) * kClaimStepUs;
        s.again = reach_factory(s.road, {}, keys_of(c.heirs.heirs));
    }
}

void client_migrate_update(State& s, std::uint64_t stepUs) {
    ClientState& c = *s.client;
    Takeover& t = *s.takeover;
    t.elapsedUs += stepUs;
    const std::shared_ptr<const MigrationRoad> road = s.road;
    const int maxPeers = c.heirs.estate ? c.heirs.estate->options.maxPeers : 0;
    if (road->relayed) {
        if (!may_take_over(c)) return;
        if (!t.claiming) {
            if (t.elapsedUs < t.claimAtUs) return;
            t.claimAtUs = t.elapsedUs + kClaimStepUs;
            auto way = road->claim(maxPeers);
            if (!way) {
                c.resume.why = way.error().message;
                return;
            }
            t.claiming = std::move(way.value());
        }
        Transport& transport = *t.claiming->transport;
        transport.update(s.now());
        if (!t.claiming->relay || !t.claiming->relay->room_code().empty()) {
            ClaimedWay way = std::move(*t.claiming);
            return take_over(s, std::move(way));
        }
        Event event;
        bool failed = false;
        while (!failed && transport.poll(event)) {
            failed = event.type == Event::Type::Disconnected && event.peer == 0;
            if (failed) c.resume.why = event.text;
        }
        if (failed) t.claiming.reset();
        return;
    }
    // Direct connections: the old server has the first turn, unless it said goodbye; then each heir has one.
    const std::size_t heirs = c.heirs.heirs.size();
    const int window =
        static_cast<int>(std::min<std::uint64_t>(t.elapsedUs / kHeirWindowUs, 1'000'000)) + (t.polite ? 1 : 0);
    if (window == t.window || heirs == 0) return;
    t.window = window;
    if (window == 0) return;
    const std::size_t turn = static_cast<std::size_t>(window - 1) % heirs;
    const MigrationHeir heir = c.heirs.heirs[turn];
    if (heir.peer == c.localPeer) {
        // Once: a player who found nobody does not take the place from whoever took it since.
        if (static_cast<std::size_t>(window - 1) >= heirs || !may_take_over(c)) return;
        auto way = road->claim(maxPeers);
        if (!way) {
            c.resume.why = way.error().message;
            return;
        }
        return take_over(s, std::move(way.value()));
    }
    client_drop_link(s);
    s.again = reach_factory(road, heir, keys_of(c.heirs.heirs));
    c.resume.waitUs = 0;
}

void client_host_answered(State& s, std::uint32_t host) {
    ClientState& c = *s.client;
    s.takeover.reset();
    if (c.resume.joinedOnce && host != c.host) {
        if (!c.hostChanged) s.leftHost = c.host;  // the one the scripts knew of
        c.hostChanged = true;
        // The new server numbers its calls from the start: the count of the old one's would hide them.
        c.resume.callsSeen = 0;
        c.resume.callsSeenDue = false;
        std::erase_if(c.heirs.heirs, [host](const MigrationHeir& h) { return h.peer == host; });
        if (c.heirs.estate) std::erase_if(c.heirs.estate->places, [host](const Place& p) { return p.peer == host; });
    }
    c.host = host;
}

void write_heir_hello(State& s, BitWriter& out) {
    const bool wanted = s.road && !s.client->spectate;
    if (wanted && !s.identity)  // the key of the server this machine would be
        if (auto made = NetIdentity::generate()) s.identity = made.value();
    const bool can = wanted && s.identity;
    out.flag(can);
    if (can) write_bytes(out, s.identity->publicKey);
}

void read_heir_hello(Peer& peer, BitReader& in) {
    peer.canHost = in.flag();
    peer.key.reset();
    if (peer.canHost) read_bytes(in, peer.key.emplace());
}

Json migration_info(Migration mode, const std::vector<MigrationHeir>& heirs, std::uint32_t host) {
    const char* const names[] = {"off", "known", "full"};
    Json list = Json::array();
    for (const MigrationHeir& heir : heirs) list.push_back(heir.peer);
    return Json::object({{"mode", names[static_cast<int>(mode)]}, {"heirs", std::move(list)}, {"host", host}});
}

}  // namespace fa::net
