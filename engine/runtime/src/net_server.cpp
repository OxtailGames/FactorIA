// The server of a replication session: what it tracks, what each client is told and when (fa/runtime/replication.h).
#include <unordered_set>

#include "fa/core/build_info.h"
#include "fa/core/strings.h"
#include "fa/scene/components_world.h"
#include "fa/scene/components.h"
#include "net_grab.h"
#include "net_rig.h"
#include "net_internal.h"
#include "net_match.h"
#include "net_predict.h"

namespace fa::net {

namespace {

using State = Replication::State;

constexpr double kLeaveAt = 1.2;  // an entity leaves interest this much farther than it entered it
constexpr std::uint64_t kRefusedGraceTicks = 120;
constexpr std::uint64_t kTooLargeRetryTicks = 600;
constexpr std::uint64_t kCallWaitTicks = 600;  // how long a call waits for the client to have its entity
constexpr std::size_t kMaxPendingCalls = 1024;

void warn_once(ServerState& server, const std::string& message) {
    if (server.warned.size() < 256 && server.warned.insert(message).second) FA_WARN("net", "{}", message);
}

void send_to(State& s, Peer& peer, const BitWriter& message, Delivery delivery, std::uint8_t channel) {
    if (peer.stuck) return;
    if (!s.send(s.links[peer.link], peer.remote, message, delivery, channel) && delivery != Delivery::Unreliable)
        peer.stuck = true;  // what was not queued is noted as sent: nothing would ever send it again
}

void send_welcome(State& s, Peer& peer) {
    ServerState& server = *s.server;
    peer.generation = server.generation;
    peer.ready = peer.joined = false;
    peer.entities.clear();
    peer.layouts.clear();
    peer.gone.clear();
    peer.toldGone = false;
    peer.inflight.clear();
    peer.givenUp.clear();
    if (peer.input) peer.input->release();  // what it held was of the scene it had
    BitWriter out;
    out.u8(static_cast<std::uint8_t>(Msg::Welcome));
    out.varuint(peer.id);
    out.varuint(peer.generation);
    // A spectator of a running match starts where the match started.
    const bool replayed = peer.watching && s.match && s.match->owns_scene();
    out.str(replayed ? s.match->start_scene() : s.game.currentScene);
    out.bits(replayed ? s.match->start_roster() : s.game.netRoster.hash, 64);
    out.f64(s.game.fixedDt);
    out.flag(s.game.sceneFromJson);
    server_write_secret(peer, out);
    out.u8(static_cast<std::uint8_t>(s.match ? s.match->options().mode : SessionMode::Replicate));
    if (s.match) {  // what every machine of a match has to have the same
        const MatchOptions& m = s.match->options();
        out.u8(static_cast<std::uint8_t>(m.players));
        out.u8(static_cast<std::uint8_t>(m.inputDelay));
        out.u8(static_cast<std::uint8_t>(m.maxRollback));
        out.flag(m.stopOnDesync);
        out.str(engine_version());
        out.bits(s.match->data_hash(), 64);
    }
    out.varuint(server.self);  // who the server is now (host migration)
    send_to(s, peer, out, Delivery::ReliableOrdered, kWorldChannel);
    peer.heirsSent.clear();
    s.links[peer.link].transport->admit(peer.remote);  // a player now: a web one is offered its data channel
}

void refuse(State& s, Peer& peer, const std::string& why,
            const std::vector<std::pair<std::string, std::string>>& signatures = {}) {
    FA_WARN("net", "refused peer {}: {}", peer.id, why);
    BitWriter out;
    out.u8(static_cast<std::uint8_t>(Msg::Reject));
    out.str(why);
    out.varuint(signatures.size());
    for (const auto& [name, signature] : signatures) {
        out.str(name);
        out.str(signature);
    }
    send_to(s, peer, out, Delivery::ReliableOrdered, kWorldChannel);
    peer.closing = true;
    peer.hello = false;
    peer.since = s.tick;
}

}  // namespace

void release_ownership(State& s, std::uint32_t id) {
    if (s.rig && id != 0) s.rig->drop_peer(id);
    if (s.grab && id != 0) s.grab->drop_peer(id, true);
    std::vector<Entity> owned;
    s.world().each<Networked>([&](Entity e, Networked& n) {
        if (n.owner == static_cast<std::int32_t>(id)) owned.push_back(e);
    });
    for (const Entity e : owned) {
        Networked* n = s.world().pending_destroy(e) ? nullptr : s.world().get<Networked>(e);
        if (!n) continue;  // destroyed with one above it
        n->owner = 0;
        if (n->onOwnerLeft == NetOwnerLeft::Despawn)
            s.world().destroy(e);
        else if (id != 0)  // 0: the host that was peer 0 left, and the entity stays the server's
            s.emit({NetEvent::Type::Owner, 0, e, n->netId, {}});
    }
}

namespace {

void remove_peer(State& s, std::uint32_t id) {
    ServerState& server = *s.server;
    const auto it = server.peers.find(id);
    if (it == server.peers.end()) return;
    const bool was = it->second.hello && !it->second.watching;
    const bool watched = it->second.watching;
    server.peers.erase(it);
    if (s.match && s.match->owns_scene()) return s.match->player_left(id);  // the match says it at a step of its own
    if (watched) return;  // it owned nothing, and no script heard it come
    release_ownership(s, id);
    if (was) s.emit({NetEvent::Type::Left, id, kNullEntity, 0, {}});
}

void violation(State& s, Peer& peer, const char* what) {
    ++peer.violations;
    FA_WARN("net", "peer {} broke the protocol ({})", peer.id, what);
    if (peer.violations < kMaxViolations) return;
    s.links[peer.link].transport->disconnect(peer.remote, "protocol violation");
    remove_peer(s, peer.id);
}

void on_hello(State& s, Peer& peer, BitReader& in) {
    const std::uint32_t magic = static_cast<std::uint32_t>(in.bits(32));
    const std::uint64_t protocol = in.varuint();
    if (!in.ok() || magic != kNetMagic) return violation(s, peer, "not a hello");
    if (protocol != kNetProtocol) return refuse(s, peer, "the two builds speak different replication protocols");
    const std::string version = in.str(kMaxNetName);
    Schema theirs;
    const std::uint64_t count = in.count(1024);
    for (std::uint64_t i = 0; i < count && in.ok(); ++i) {
        SchemaComponent c;
        c.name = in.str(kMaxNetName);
        c.hash = in.bits(64);
        theirs.components.push_back(std::move(c));
    }
    const bool resuming = in.flag();
    const std::uint32_t former = resuming ? static_cast<std::uint32_t>(in.count(0x7fffffff)) : 0;
    const ResumeToken secret = resuming ? read_token(in) : ResumeToken{};
    const std::uint32_t seen = resuming ? static_cast<std::uint32_t>(in.count(0xffffffffu)) : 0;
    const bool watching = in.flag();
    const std::uint32_t delayMs = watching ? static_cast<std::uint32_t>(in.count(kMaxSpectatorDelayMs)) : 0;
    read_heir_hello(peer, in);
    if (!in.ok()) return violation(s, peer, "a hello cut short");
    std::sort(theirs.components.begin(), theirs.components.end(),
              [](const SchemaComponent& a, const SchemaComponent& b) { return a.name < b.name; });
    const std::string mine = s.game.project.version.substr(0, kMaxNetName);
    if (version != mine)
        return refuse(s, peer, "the game versions differ: the server runs " + mine + " and the client " + version);
    const Schema schema = build_schema();
    const std::vector<std::string> differences = schema_differences(schema, theirs);
    if (!differences.empty()) {
        std::vector<std::pair<std::string, std::string>> signatures;
        for (std::size_t i = 0; i < differences.size() && i < 8; ++i) {
            const SchemaComponent* c = schema.find(differences[i]);
            signatures.push_back({differences[i], c ? c->signature : std::string()});
        }
        return refuse(s, peer,
                      "the builds have different components (" + std::to_string(differences.size()) + " differ)",
                      signatures);
    }
    if (resuming) {
        const bool canHost = peer.canHost;
        const auto key = peer.key;
        Peer* back = server_resume(s, peer.id, former, secret, seen);  // `peer` is gone when it is taken
        if (!back) return refuse(s, peer, "the server does not keep a place for this client any more");
        back->canHost = canHost;
        back->key = key;
        return send_welcome(s, *back);
    }
    int connected = static_cast<int>(s.server->away.size());
    std::size_t spectators = 0;
    for (const auto& [id, p] : s.server->peers) {
        connected += p.hello && !p.watching ? 1 : 0;
        spectators += p.hello && p.watching ? 1u : 0u;
    }
    if (watching) {
        if (!s.match)
            return refuse(s, peer,
                          "this session sends the world from the server, so there are no inputs to watch: join it "
                          "as a player");
        if (s.match->log_full()) return refuse(s, peer, "the match is too long to be watched from its start");
        if (spectators >= kMaxSpectators) return refuse(s, peer, "there is no room for another spectator");
        peer.watching = true;
        peer.watchDelayMs = delayMs;
        peer.hello = true;
        server_new_secret(s, peer);
        return send_welcome(s, peer);
    }
    if (connected >= s.server->options.maxPeers) return refuse(s, peer, "the server is full");
    if (s.match && s.match->owns_scene()) return refuse(s, peer, "the match has already started");
    if (s.match && connected >= s.match->options().players - 1) return refuse(s, peer, "the match is full");
    peer.hello = true;
    server_new_secret(s, peer);
    send_welcome(s, peer);
}

void on_ready(State& s, Peer& peer, BitReader& in) {
    const std::uint64_t generation = in.varuint();
    const std::uint64_t hash = in.bits(64);
    if (!in.ok()) return violation(s, peer, "a ready cut short");
    if (generation != peer.generation || peer.ready) return;  // about a scene that is gone
    peer.resume.previous.reset();                             // it has the newest secret
    const bool replayed = peer.watching && s.match && s.match->owns_scene();
    // A player that lost its connection has its game as it left it, whatever scene the match is in by now.
    const bool rejoining = peer.resume.returning && s.match && s.match->can_return(peer.id);
    if (rejoining) s.match->player_back(peer.id);
    if (!rejoining && hash != (replayed ? s.match->start_roster() : s.game.netRoster.hash))
        return refuse(s, peer, "the scene '" + s.game.currentScene + "' differs between the server and the client");
    peer.ready = true;
    peer.log.full = false;  // what waits for it goes out now: the next time it is away starts with room
}

void on_ack(State& s, Peer& peer, BitReader& in) {
    const std::uint64_t latest = in.varuint();
    const std::uint64_t mask = in.bits(64);
    if (!in.ok() || latest >= peer.nextSeq) return violation(s, peer, "an acknowledgement of nothing");
    const auto measure = [&](std::uint64_t sentAt) {
        const double sample = static_cast<double>(s.tick - sentAt);
        peer.rttVar += (std::abs(sample - peer.rtt) - peer.rttVar) / 4;
        peer.rtt += (sample - peer.rtt) / 8;
        peer.rttFloor.add(sample, s.tick, 2 * static_cast<std::uint64_t>(std::max(1, s.tick_rate())));
    };
    // A packet taken for lost and acknowledged after all: the round trip is longer than was thought.
    for (auto it = peer.givenUp.begin(); it != peer.givenUp.end(); ++it)
        if (it->first == latest) {
            measure(it->second);
            peer.givenUp.erase(it);
            break;
        }
    for (auto it = peer.inflight.begin(); it != peer.inflight.end();) {
        const std::uint64_t seq = it->seq;
        const bool acked =
            seq == latest || (seq < latest && latest - seq <= 64 && ((mask >> (latest - seq - 1)) & 1u) != 0);
        if (!acked) {
            ++it;
            continue;
        }
        if (seq == latest) measure(it->tick);
        it = peer.inflight.erase(it);
    }
}

void on_call(State& s, Peer& peer, BitReader& in) {
    std::string name, text;
    NetRef about;
    if (!read_call(in, name, text, about)) return violation(s, peer, "a call cut short");
    if (!s.allow(peer.allCalls, kMaxCallsPerSecond)) {
        if (peer.refusedCalls++ == 0)
            FA_WARN("net", "refused calls of peer {}: over {} a second", peer.id, static_cast<int>(kMaxCallsPerSecond));
        return;
    }
    Entity entity = kNullEntity;
    std::int32_t owner = 0;
    if (about.netId != 0)
        if (const auto it = s.server->entities.find(about.netId); it != s.server->entities.end())
            if (s.world().alive(it->second.e)) {
                entity = it->second.e;
                if (const Networked* n = s.world().get<Networked>(entity)) owner = n->owner;
            }
    CallEntry scratch;
    const CallEntry* entry = s.find_call(name, entity, scratch);
    const bool allowed =
        entry && text.size() <= std::min(entry->spec.maxBytes, kMaxCallBytes) &&
        (entry->spec.permission == CallPermission::Any ||
         (entry->spec.permission == CallPermission::Owner && owner == static_cast<std::int32_t>(peer.id)));
    // Only names that something declares get a bucket, so made-up ones cost no memory.
    if (!allowed || !s.allow(peer.buckets[name], entry->spec.perSecond)) {
        if (peer.refusedCalls++ == 0)
            FA_WARN("net", "refused the call '{}' of peer {} (not registered, not allowed, too big or too often)", name,
                    peer.id);
        return;
    }
    const Json args = parse_json_lenient(text);
    if (args.is_discarded()) return violation(s, peer, "arguments that are not JSON");
    s.run_call(*entry, name, args, peer.id, entity);
}

// ------------------------------------------------------------------------------------------------------------- tracking

// The id of the layout of `fields`, 0 when there are as many as a client accepts already. The empty one is always 1.
std::uint32_t intern_layout(ServerState& server, const std::vector<NetField>& fields) {
    if (server.layouts.empty()) {
        BitWriter none;
        encode_layout(none, {});
        server.layouts.push_back(none.data());
    }
    BitWriter w;
    encode_layout(w, fields);
    for (std::size_t i = 0; i < server.layouts.size(); ++i)
        if (server.layouts[i] == w.data()) return static_cast<std::uint32_t>(i + 1);
    if (server.layouts.size() >= kMaxLayouts) return 0;
    server.layouts.push_back(w.data());
    return static_cast<std::uint32_t>(server.layouts.size());
}

ServerEntity& track(ServerState& server, std::uint32_t netId, Entity e) {
    ServerEntity& ent = server.entities[netId];
    ent.netId = netId;
    ent.e = e;
    server.byEntity[e.bits()] = netId;
    return ent;
}

// The roster's net id of a scene entity, 0 when it is not in the roster.
std::uint32_t roster_id(const NetRoster& roster, const std::string& id) {
    const auto it = std::lower_bound(roster.ids.begin(), roster.ids.end(), id);
    return it != roster.ids.end() && *it == id ? static_cast<std::uint32_t>(it - roster.ids.begin()) + 1 : 0;
}

bool from_scene(const NetRoster& roster, Entity e) {
    return std::binary_search(roster.sceneEntities.begin(), roster.sceneEntities.end(), e.bits());
}

void track_new(State& s) {
    ServerState& server = *s.server;
    World& world = s.world();
    std::vector<std::pair<std::string, Entity>> fresh;
    world.each<Networked>([&](Entity e, Networked&) {
        if (!server.byEntity.count(e.bits()) && !world.pending_destroy(e)) fresh.push_back({world.id_of(e), e});
    });
    std::sort(fresh.begin(), fresh.end(), [](const auto& a, const auto& b) { return a.first < b.first; });
    for (const auto& [id, e] : fresh) {
        if (server.byEntity.count(e.bits())) continue;  // tracked as the root of an earlier one
        const EntityInfo* info = world.get<EntityInfo>(e);
        if (!info || info->streamedProxy) continue;
        const Entity cell = s.game.streamer ? s.game.streamer->cell_of(e) : kNullEntity;
        if (info->streamedCell || cell != kNullEntity || from_scene(s.game.netRoster, e)) {
            const std::uint32_t listed = roster_id(s.game.netRoster, id);
            const bool inRoster = from_scene(s.game.netRoster, e) && listed != 0 && !server.entities.count(listed);
            std::uint32_t netId = inRoster ? listed : 0;
            if (!inRoster && cell != kNullEntity) {
                // The same number as before its cell was unloaded: the clients that know it keep one entity.
                const auto before = server.cellIds.find(id);
                if (before != server.cellIds.end() && !server.entities.count(before->second)) netId = before->second;
            }
            if (netId == 0) netId = server.nextNetId++;
            ServerEntity& ent = track(server, netId, e);
            ent.kind = inRoster ? SpawnKind::Roster : SpawnKind::ById;
            ent.sceneId = id.substr(0, kMaxNetEntityId);
            if (!inRoster && cell != kNullEntity) {
                ent.cell = world.id_of(cell);
                server.cellIds[id] = netId;
                if (server.goneCells.erase(ent.sceneId)) server.cellNews.emplace_back(ent.sceneId, false);
            }
            continue;
        }
        // Spawned: a part of a prefab instance goes with the instance's root.
        Entity root = prefab_instance_root(world, e);
        if (root == kNullEntity || from_scene(s.game.netRoster, root)) root = e;
        std::uint32_t rootId = 0;
        if (const auto it = server.byEntity.find(root.bits()); it != server.byEntity.end()) {
            rootId = it->second;
        } else {
            rootId = server.nextNetId++;
            track(server, rootId, root).kind = SpawnKind::Full;
        }
        if (root != e) {
            ServerEntity& part = track(server, server.nextNetId++, e);
            part.kind = SpawnKind::Part;
            part.root = rootId;
        }
    }
}

// Whether `e` is replicated on its own: it is spawned by itself, not inside the tree above it.
bool tracked_alone(const ServerState& server, Entity e) {
    const auto found = server.byEntity.find(e.bits());
    if (found == server.byEntity.end()) return false;
    const auto ent = server.entities.find(found->second);
    return ent != server.entities.end() && ent->second.root == 0;
}

// Whether `e` is still inside the tree of `root`, with nothing that travels by itself in between.
bool in_tree(const World& world, const ServerState& server, Entity e, Entity root) {
    for (Entity x = world.parent(e); x != kNullEntity; x = world.parent(x)) {
        if (x == root) return true;
        if (tracked_alone(server, x)) return false;
    }
    return false;
}

// A part that stopped being one, and the net id of the tree it was in.
struct Detached {
    std::uint32_t netId = 0;
    std::uint32_t root = 0;
};

// Drops what is gone and tells the clients; then takes in what is new and reads every entity's settings. A part that
// left its tree, or whose root is not replicated any more, goes to `detached` and stands on its own from here on.
void scan(State& s, std::vector<std::uint32_t>& destroyed, std::vector<std::uint32_t>& unloaded,
          std::vector<Detached>& detached) {
    ServerState& server = *s.server;
    World& world = s.world();
    for (auto it = server.entities.begin(); it != server.entities.end();) {
        ServerEntity& ent = it->second;
        const bool dead = !world.alive(ent.e) || world.pending_destroy(ent.e);
        const bool stopped = !dead && ent.hasNetworked && !world.get<Networked>(ent.e);
        if (!dead && !stopped) {
            ++it;
            continue;
        }
        // A scene entity that only lost its Networked stays where it is on the clients. Added again it has the same net
        // id and counts its versions from the start: what the peers remember of it goes.
        bool cellWent = false;
        if (dead && !ent.cell.empty()) {
            const Entity cell = world.find_by_id(ent.cell);
            cellWent = cell == kNullEntity || world.pending_destroy(cell);
            if (!cellWent && server.goneCells.size() >= kMaxGoneCells && !server.goneCells.count(ent.sceneId)) {
                if (!std::exchange(server.warnedGoneCells, true))
                    FA_WARN(
                        "net",
                        "over {} entities of streamed cells were destroyed: a client that reads the cell of the later "
                        "ones from its own files sees them again. Spawn from prefabs what the match destroys in "
                        "such numbers.",
                        kMaxGoneCells);
            } else if (!cellWent && server.goneCells.insert(ent.sceneId).second) {
                server.cellNews.emplace_back(ent.sceneId, true);
            }
        }
        if (cellWent)
            unloaded.push_back(ent.netId);  // out of everyone's interest, not destroyed by the game
        else if (dead || ent.kind != SpawnKind::Roster)
            destroyed.push_back(ent.netId);
        else
            for (auto& [id, peer] : server.peers) peer.entities.erase(ent.netId);
        server.byEntity.erase(ent.e.bits());
        it = server.entities.erase(it);
    }
    track_new(s);
    for (auto& [netId, ent] : server.entities) {
        if (ent.root == 0) continue;
        const auto root = server.entities.find(ent.root);
        if (root != server.entities.end() && in_tree(world, server, ent.e, root->second.e)) continue;
        detached.push_back({netId, ent.root});
        ent.root = 0;
        ent.kind = SpawnKind::Full;
        ent.spawnTick = ~0ull;
    }
    server.predicted = 0;
    for (auto& [netId, ent] : server.entities) {
        Networked* n = world.get<Networked>(ent.e);
        const EntityInfo* info = world.get<EntityInfo>(ent.e);
        ent.active = info && info->active;
        ent.position = world.absolute_position(ent.e);
        ent.parent = server_ref(s, world.parent(ent.e));
        if (n) {
            if (!ent.hasNetworked || ent.layout == 0 || n->fields != ent.fieldNames || n->precision != ent.precision) {
                ent.hasNetworked = true;
                ent.fieldNames = n->fields;
                ent.precision = n->precision;
                ent.fields = resolve_net_fields(n->fields, n->precision);
                std::uint32_t layout = intern_layout(server, ent.fields);
                if (layout == 0) {
                    warn_once(server, world.id_of(ent.e) + ": its fields do not travel: there are " +
                                          std::to_string(kMaxLayouts) +
                                          " different lists of fields and precisions already; give entities that "
                                          "replicate the same the same ones");
                    ent.fields.clear();
                    layout = 1;
                }
                if (layout != ent.layout) {
                    ent.layout = layout;
                    ent.values.assign(ent.fields.size(), {});
                    ent.encodedTick = ~0ull;
                }
            }
            n->netId = netId;
            ent.rate = n->rate;
            ent.priority = n->priority;
            ent.distance = n->distance;
            ent.relevance = n->relevance;
            ent.owner = n->owner;
            ent.team = n->team;
            ent.interpolate = n->interpolate;
            ent.predict = n->predict;
            server.predicted += ent.predict ? 1 : 0;
        } else if (ent.layout == 0) {
            ent.layout = intern_layout(server, {});
        }
    }
}

void encode(State& s, ServerEntity& ent) {
    if (ent.encodedTick == s.tick) return;
    ent.encodedTick = s.tick;
    World& world = s.world();
    const EntityToRef refs = [&s](Entity e) { return server_ref(s, e); };
    // Absolute for a root, so that two floating origins agree; a child's position is local to its parent.
    const DVec3 origin = world.parent(ent.e) == kNullEntity ? world.origin() : DVec3{};
    for (std::size_t i = 0; i < ent.fields.size(); ++i) {
        const NetField& field = ent.fields[i];
        BitWriter w;
        std::string why;
        bool ok = false;
        if (field.script()) {
            Json value;
            if (s.game.scripts.instance_field(ent.e, field.name, value))
                ok = encode_script_value(w, value, field.step, &why);
        } else if (const void* component = world.get(ent.e, *field.type)) {
            ok = encode_field(w, field, component, refs, origin, &why);
        }
        if (!ok) {
            if (!why.empty()) warn_once(*s.server, world.id_of(ent.e) + "." + field.key() + " does not travel: " + why);
            continue;
        }
        EncodedValue& v = ent.values[i];
        if (v.version != 0 && v.bits == w.bit_size() && v.bytes == w.data()) continue;
        v.bytes = w.data();
        v.bits = w.bit_size();
        ++v.version;
    }
}

// The mask of the fields, then the values the mask names. `all`: every field that has a value.
BitWriter values_body(const ServerEntity& ent, const PeerEntity& pe, bool all, std::uint64_t& mask) {
    mask = 0;
    BitWriter body;
    for (std::size_t i = 0; i < ent.values.size(); ++i) {
        const bool send = ent.values[i].version != 0 && (all || pe.sentVersion[i] != ent.values[i].version);
        if (send) mask |= 1ull << i;
        body.flag(send);
    }
    for (std::size_t i = 0; i < ent.values.size(); ++i)
        if ((mask >> i) & 1u) body.raw(ent.values[i].bytes, ent.values[i].bits);
    return body;
}

void mark_sent(ServerEntity& ent, PeerEntity& pe, std::uint64_t mask, std::uint32_t seq) {
    for (std::size_t i = 0; i < ent.values.size(); ++i) {
        if (!((mask >> i) & 1u)) continue;
        pe.sentVersion[i] = ent.values[i].version;
        pe.sentSeq[i] = seq;
        ent.values[i].sentBits += ent.values[i].bits;
    }
}

// Removes from the "children" of a spawn the entities that are tracked on their own: they are spawned by themselves.
void prune_children(Json& node, const std::unordered_set<std::string>& ids) {
    if (!node.is_object()) return;
    const auto it = node.find("children");
    if (it == node.end() || !it->is_array()) return;
    Json kept = Json::array();
    for (Json& child : *it) {
        if (child.is_object() && child.contains("id") && child["id"].is_string() &&
            ids.count(child["id"].get<std::string>()))
            continue;
        prune_children(child, ids);
        kept.push_back(std::move(child));
    }
    *it = std::move(kept);
}

// A number that changes when something of the tree of `e` is edited, added or removed.
std::uint64_t tree_revision(const World& world, Entity e) {
    std::vector<Entity> tree;
    collect_tree(world, e, tree);
    std::uint64_t sum = tree.size();
    for (const Entity x : tree) sum += world.entity_revision(x);
    return sum;
}

// Whether something the prefab of an instance made is spawned by itself and yet hangs from the instance again: the
// differences from the prefab cannot say so, and a client that made the prefab would have it twice.
bool holds_detached_part(const World& world, const ServerState& server, Entity root) {
    std::vector<Entity> tree;
    collect_tree(world, root, tree);
    for (const Entity e : tree) {
        const EntityInfo* info = e == root ? nullptr : world.get<EntityInfo>(e);
        if (info && info->fromPrefab && tracked_alone(server, e)) return true;
    }
    return false;
}

bool make_spawn(State& s, ServerEntity& ent) {
    if (ent.spawnTick == s.tick) return !ent.spawnJson.empty();
    if (ent.tooLargeRevision != 0 && s.tick - ent.tooLargeTick < kTooLargeRetryTicks &&
        ent.tooLargeRevision == tree_revision(s.world(), ent.e))
        return false;
    ent.spawnTick = s.tick;
    ServerState& server = *s.server;
    World& world = s.world();
    if (server.apartTick != s.tick) {  // once a tick: a client that joins spawns many
        server.apartTick = s.tick;
        server.apart.clear();
        for (const auto& [netId, other] : server.entities)
            if (other.root == 0) server.apart.insert(world.id_of(other.e));
    }
    ent.spawnPrefab.clear();
    Json json;
    const EntityInfo* info = world.get<EntityInfo>(ent.e);
    if (info && !info->prefab.empty() && !holds_detached_part(world, server, ent.e)) {
        PrefabDiffOptions options;
        options.useMarks = true;
        options.cache = &server.prefabs;
        PrefabDiff diff = diff_entity_with_prefab(world, ent.e, info->prefab, options);
        if (diff.expressible) {
            ent.spawnPrefab = info->prefab;
            json = std::move(diff.entry);
            json.erase("prefab");
            json.erase("id");
        }
    }
    if (ent.spawnPrefab.empty()) json = entity_to_json(world, ent.e);
    prune_children(json, server.apart);  // only what is below the root
    ent.spawnJson = json.dump(-1, ' ', false, Json::error_handler_t::replace);
    if (ent.spawnJson.size() > kMaxSpawnJson) {
        warn_once(server, world.id_of(ent.e) + " is not replicated: spawning it takes more than " +
                              std::to_string(kMaxSpawnJson) + " bytes");
        ent.spawnJson.clear();
        ent.tooLargeRevision = tree_revision(world, ent.e);
        ent.tooLargeTick = s.tick;
    } else {
        ent.tooLargeRevision = 0;
    }
    return !ent.spawnJson.empty();
}

// -------------------------------------------------------------------------------------------------------------- sending

struct View {
    std::vector<DVec3> focus;
    float radius = 0;

    double distance(const DVec3& p) const {
        double best = focus.empty() ? 0.0 : 1e300;
        for (const DVec3& f : focus) {
            const DVec3 d = p - f;
            best = std::min(best, std::sqrt(d.x * d.x + d.y * d.y + d.z * d.z));
        }
        return best;
    }
};

bool relevant(const View& view, const Peer& peer, const ServerEntity& ent, bool was) {
    // The first heir of a "full" migration is told of everything, to have it all if it takes the server's place.
    if (peer.everything || ent.owner == static_cast<std::int32_t>(peer.id)) return true;
    switch (ent.relevance) {
        case NetRelevance::Always: return true;
        case NetRelevance::Owner: return false;
        case NetRelevance::Team: return ent.team == peer.team;
        case NetRelevance::Distance: break;
    }
    const double radius = ent.distance > 0 ? ent.distance : view.radius;
    if (radius <= 0 || view.focus.empty()) return true;
    return view.distance(ent.position) <= (was ? radius * kLeaveAt : radius);
}

// The spawned trees with a part that is the peer's own: the whole of each goes to it.
std::unordered_set<std::uint32_t> owned_trees(const ServerState& server, const Peer& peer) {
    std::unordered_set<std::uint32_t> out;
    for (const auto& [netId, ent] : server.entities)
        if (ent.root != 0 && ent.owner == static_cast<std::int32_t>(peer.id)) out.insert(ent.root);
    return out;
}

// The structural messages of one send to one peer.
class WorldWriter {
public:
    WorldWriter(State& s, Peer& peer) : s_(s), peer_(peer) {}

    BitWriter& op(Op kind) {
        if (out_.byte_size() > kWorldMessageBytes) flush();
        if (out_.byte_size() == 0) {
            seq_ = peer_.nextSeq++;
            out_.u8(static_cast<std::uint8_t>(Msg::World));
            out_.varuint(seq_);
            out_.varuint(s_.tick);
        }
        out_.flag(true);
        out_.u8(static_cast<std::uint8_t>(kind));
        return out_;
    }
    void flush() {
        if (out_.byte_size() == 0) return;
        out_.flag(false);
        send_to(s_, peer_, out_, Delivery::ReliableOrdered, kWorldChannel);
        peer_.worldBytes += out_.byte_size();
        total_ += out_.byte_size();
        out_ = BitWriter();
    }
    std::size_t bytes() const { return total_ + out_.byte_size(); }

private:
    State& s_;
    Peer& peer_;
    BitWriter out_;
    std::uint32_t seq_ = 0;
    std::size_t total_ = 0;
};

void tell_layout(ServerState& server, Peer& peer, WorldWriter& world, std::uint32_t layout) {
    if (!peer.layouts.insert(layout).second) return;
    BitWriter& out = world.op(Op::Layout);
    out.varuint(layout);
    const std::vector<std::uint8_t>& bytes = server.layouts[layout - 1];
    out.raw(bytes, bytes.size() * 8);
}

// The state part of a Spawn or an Update.
void write_state(BitWriter& out, ServerEntity& ent, PeerEntity& pe, bool allValues) {
    if (pe.layout != ent.layout) {
        pe.sentVersion.assign(ent.fields.size(), 0);
        pe.sentSeq.assign(ent.fields.size(), 0);
        allValues = true;
    }
    pe.layout = ent.layout;
    pe.owner = ent.owner;
    pe.active = ent.active;
    pe.interpolate = ent.interpolate;
    pe.parent = ent.parent;
    out.varuint(ent.layout);
    out.varuint(static_cast<std::uint64_t>(std::max(0, ent.owner)));
    out.flag(ent.active);
    out.flag(ent.interpolate);
    write_ref(out, ent.parent);
    std::uint64_t mask = 0;
    BitWriter body;
    if (allValues) {
        body = values_body(ent, pe, true, mask);
    } else {
        for (std::size_t i = 0; i < ent.values.size(); ++i) body.flag(false);
    }
    out.varuint(body.bit_size());
    out.raw(body.data(), body.bit_size());
    mark_sent(ent, pe, mask, 0);
}

// `detachedFrom`: the tree `ent` was a part of until now, for a peer that has the tree and was not told of the part.
bool write_spawn(State& s, Peer& peer, WorldWriter& world, ServerEntity& ent, PeerEntity& pe,
                 std::uint32_t detachedFrom = 0) {
    ServerState& server = *s.server;
    std::uint64_t part = 0;
    const std::uint32_t rootId = detachedFrom != 0 ? detachedFrom : ent.root;
    SpawnKind kind = detachedFrom != 0 ? SpawnKind::Part : ent.kind;
    if (kind == SpawnKind::Part) {
        // A part is numbered in the tree the client was given, so the client has to have the root first.
        const auto root = peer.entities.find(rootId);
        if (root == peer.entities.end() || !root->second.known) return false;
        const std::vector<Entity>& tree = root->second.tree;
        const auto at = std::find(tree.begin(), tree.end(), ent.e);
        if (at == tree.end() && detachedFrom != 0) return false;
        if (at == tree.end())
            kind = SpawnKind::Full;  // it was not there when the client got the tree: it gets one of its own
        else
            part = static_cast<std::uint64_t>(at - tree.begin());
    }
    if (kind == SpawnKind::Full && !make_spawn(s, ent)) return false;
    encode(s, ent);
    tell_layout(server, peer, world, ent.layout);
    if (kind == SpawnKind::Full && !ent.spawnPrefab.empty()) kind = SpawnKind::Prefab;
    BitWriter& out = world.op(Op::Spawn);
    out.varuint(ent.netId);
    out.u8(static_cast<std::uint8_t>(kind));
    switch (kind) {
        case SpawnKind::Roster: break;
        case SpawnKind::ById: out.str(ent.sceneId); break;
        case SpawnKind::Part:
            out.varuint(rootId);
            out.varuint(part);
            break;
        case SpawnKind::Prefab: out.str(ent.spawnPrefab); [[fallthrough]];
        case SpawnKind::Full: {
            out.str(ent.spawnJson);
            DVec3 at = ent.position;  // absolute for a root, local to its parent for a child
            if (!ent.parent.null())
                if (const Transform* t = s.world().get<Transform>(ent.e))
                    at = {t->position.x, t->position.y, t->position.z};
            out.f64(at.x);
            out.f64(at.y);
            out.f64(at.z);
            break;
        }
    }
    pe.layout = 0;  // everything of it is new to the client
    write_state(out, ent, pe, true);
    pe.tree.clear();
    if (kind == SpawnKind::Prefab || kind == SpawnKind::Full)
        collect_tree(s.world(), ent.e, pe.tree, [&server](Entity e) { return tracked_alone(server, e); });
    pe.known = pe.relevant = true;
    pe.lastSent = s.tick;
    return true;
}

void write_despawn(WorldWriter& world, std::uint32_t netId, bool irrelevant) {
    BitWriter& out = world.op(Op::Despawn);
    out.varuint(netId);
    out.flag(irrelevant);
}

View view_of(State& s, const Peer& peer, float fallbackRadius) {
    View view;
    view.radius = fallbackRadius;
    for (const auto& [netId, ent] : s.server->entities)
        if (ent.owner == static_cast<std::int32_t>(peer.id)) view.focus.push_back(ent.position);
    if (peer.hasView) view.focus.push_back(peer.view);
    return view;
}

// Spawns, despawns and what else changes the shape of the world. True when some spawns wait for the next send.
bool send_structure(State& s, Peer& peer, const View& view, const std::vector<std::uint32_t>& destroyed,
                    const std::vector<std::uint32_t>& unloaded, const std::vector<Detached>& detached) {
    ServerState& server = *s.server;
    WorldWriter world(s, peer);
    const auto gone = [&world](const std::string& id, bool destroyedThere) {
        BitWriter& out = world.op(Op::Gone);
        out.str(id);
        out.flag(destroyedThere);
    };
    if (!peer.toldGone) {
        for (const std::string& id : server.goneCells) gone(id, true);
        peer.toldGone = true;
    } else {
        for (const auto& [id, destroyedThere] : server.cellNews) gone(id, destroyedThere);
    }
    for (const std::uint32_t netId : unloaded) {
        const auto it = peer.entities.find(netId);
        if (it == peer.entities.end()) continue;
        if (it->second.known) write_despawn(world, netId, true);
        peer.entities.erase(it);
    }
    // Before any despawn: a client must not destroy with its old root what has left the tree.
    for (const Detached& part : detached) {
        const auto it = peer.entities.find(part.netId);
        if (it == peer.entities.end() || !it->second.known) {
            // The client may have made it with the tree and not know its number yet: without that it would keep a second
            // one, that nobody moves.
            const auto ent = server.entities.find(part.netId);
            if (ent == server.entities.end()) continue;
            PeerEntity pe;
            if (!write_spawn(s, peer, world, ent->second, pe, part.root)) continue;
            peer.entities[part.netId] = std::move(pe);
        }
        world.op(Op::Detach).varuint(part.netId);
    }
    for (const std::uint32_t netId : destroyed) {
        const auto it = peer.entities.find(netId);
        const bool listed = netId <= s.game.netRoster.ids.size();
        if ((it != peer.entities.end() && it->second.known) || (listed && !peer.gone.count(netId)))
            write_despawn(world, netId, false);
        if (it != peer.entities.end()) peer.entities.erase(it);
        if (listed) peer.gone.insert(netId);
    }
    // Scene entities that were destroyed before anyone tracked them.
    for (std::size_t i = 0; i < s.game.netRoster.ids.size(); ++i) {
        const std::uint32_t netId = static_cast<std::uint32_t>(i + 1);
        if (server.entities.count(netId) || peer.gone.count(netId)) continue;
        // A spawn that took the id of a destroyed scene entity is not that entity.
        const Entity found = s.world().find_by_id(s.game.netRoster.ids[i]);
        if (found != kNullEntity && from_scene(s.game.netRoster, found)) continue;
        write_despawn(world, netId, false);
        peer.gone.insert(netId);
    }
    const double pressure = s.links[peer.link].transport->pressure(peer.remote);
    bool waiting = false;
    const std::unordered_set<std::uint32_t> mine = owned_trees(server, peer);
    for (auto& [netId, ent] : server.entities) {
        const ServerEntity* rule = &ent;
        if (ent.root != 0)
            if (const auto it = server.entities.find(ent.root); it != server.entities.end()) rule = &it->second;
        auto found = peer.entities.find(netId);
        const bool was = found != peer.entities.end() && found->second.relevant;
        if (!mine.count(ent.root != 0 ? ent.root : netId) && !relevant(view, peer, *rule, was)) {
            const bool listed = ent.kind == SpawnKind::Roster;
            if (found == peer.entities.end()) {
                if (!listed) continue;
                found = peer.entities.emplace(netId, PeerEntity{}).first;
            }
            PeerEntity& pe = found->second;
            // A scene entity the client has of its own is switched off there; a spawned one is removed.
            if (pe.relevant || (listed && !pe.known)) write_despawn(world, netId, true);
            if (listed)
                pe = PeerEntity{.known = true};
            else
                peer.entities.erase(found);
            continue;
        }
        if (!was) {
            if (pressure > 0.5 || world.bytes() > kWorldMessageBytes) {
                waiting = true;
                continue;
            }
            PeerEntity& pe = peer.entities[netId];
            if (!write_spawn(s, peer, world, ent, pe)) peer.entities.erase(netId);
            continue;
        }
        PeerEntity& pe = found->second;
        if (pe.layout != ent.layout || pe.owner != ent.owner || pe.active != ent.active ||
            pe.interpolate != ent.interpolate || !(pe.parent == ent.parent)) {
            encode(s, ent);
            tell_layout(server, peer, world, ent.layout);
            BitWriter& out = world.op(Op::Update);
            out.varuint(netId);
            write_state(out, ent, pe, false);
        }
    }
    world.flush();
    return waiting;
}

void take_losses(State& s, Peer& peer, int sendEvery) {
    const double timeout = std::max(12.0, peer.rtt + 4 * peer.rttVar + 2 * sendEvery + 4);
    while (!peer.inflight.empty() && (static_cast<double>(s.tick - peer.inflight.front().tick) > timeout ||
                                      peer.inflight.size() > kMaxInflight)) {
        const Inflight& lost = peer.inflight.front();
        for (const SentRecord& record : lost.records) {
            const auto it = peer.entities.find(record.netId);
            if (it == peer.entities.end()) continue;
            PeerEntity& pe = it->second;
            for (std::size_t i = 0; i < pe.sentSeq.size(); ++i) {
                if (!((record.fields >> i) & 1u) || pe.sentSeq[i] != lost.seq) continue;
                pe.sentVersion[i] = 0;  // the newest send of this field did not arrive
                ++peer.resentFields;
            }
        }
        peer.givenUp.push_back({lost.seq, lost.tick});
        if (peer.givenUp.size() > 256) peer.givenUp.pop_front();
        peer.inflight.pop_front();
    }
}

void send_state(State& s, Peer& peer, const View& view, int sendEvery) {
    ServerState& server = *s.server;
    struct Candidate {
        double score;
        std::uint32_t netId;
        ServerEntity* ent;
        PeerEntity* pe;
    };
    std::vector<Candidate> candidates;
    const int rate = s.tick_rate();
    for (auto& [netId, pe] : peer.entities) {
        if (!pe.relevant) continue;
        const auto it = server.entities.find(netId);
        if (it == server.entities.end()) continue;
        ServerEntity& ent = it->second;
        if (pe.layout != ent.layout) continue;
        const std::uint64_t interval = static_cast<std::uint64_t>(std::max(1.0, std::ceil(rate / ent.rate - 0.001)));
        const std::uint64_t since = s.tick - pe.lastSent;
        if (since < interval) continue;
        encode(s, ent);
        bool dirty = false;
        for (std::size_t i = 0; i < ent.values.size() && !dirty; ++i)
            dirty = pe.sentVersion[i] != ent.values[i].version;
        if (!dirty) continue;
        const double closeness = view.focus.empty() ? 1.0 : 1.0 / (1.0 + view.distance(ent.position) / 50.0);
        const double score = static_cast<double>(ent.priority) * static_cast<double>(since) * closeness;
        candidates.push_back({score, netId, &ent, &pe});
    }
    std::sort(candidates.begin(), candidates.end(), [](const Candidate& a, const Candidate& b) {
        return a.score != b.score ? a.score > b.score : a.netId < b.netId;
    });

    Transport& transport = *s.links[peer.link].transport;
    std::size_t budget =
        server.options.maxBytesPerSecond * static_cast<std::size_t>(sendEvery) / static_cast<std::size_t>(rate);
    const double pressure = transport.pressure(peer.remote);
    if (pressure > 0.5) budget /= 4;
    const auto stats = transport.stats(peer.remote);
    if (pressure > 0.9 ||
        (stats && stats->congestionWindowBytes > 0 && stats->queuedBytes > stats->congestionWindowBytes))
        return;

    BitWriter packet;
    Inflight flight;
    std::size_t spent = 0;
    const auto open = [&](BitWriter& out, std::uint32_t seq) {
        out.u8(static_cast<std::uint8_t>(Msg::State));
        out.varuint(seq);
        out.varuint(s.tick);
    };
    const auto close = [&] {
        if (packet.byte_size() == 0) return;
        packet.flag(false);
        send_to(s, peer, packet, Delivery::Unreliable, kStateChannel);
        peer.stateBytes += packet.byte_size();
        peer.lastStateTick = s.tick;
        if (!flight.records.empty()) peer.inflight.push_back(std::move(flight));
        flight = {};
        packet = BitWriter();
    };
    for (const Candidate& c : candidates) {
        std::uint64_t mask = 0;
        const BitWriter body = values_body(*c.ent, *c.pe, false, mask);
        BitWriter record;
        record.flag(true);
        record.varuint(c.netId);
        record.varuint(c.ent->layout);
        record.varuint(body.bit_size());
        record.raw(body.data(), body.bit_size());
        if (spent > 0 && spent + record.byte_size() > budget) break;
        if (budget == 0) break;
        spent += record.byte_size();
        c.pe->lastSent = s.tick;
        if (record.byte_size() + 16 > kStatePacketBytes) {
            // Too big for one datagram: it goes by itself, reliably, so that it is not lost in pieces, and in order behind
            // the Spawn and Layout it speaks of: ahead of them the client would skip it, and nothing would send it again.
            const std::uint32_t seq = peer.nextSeq++;
            BitWriter big;
            open(big, seq);
            big.raw(record.data(), record.bit_size());
            big.flag(false);
            send_to(s, peer, big, Delivery::ReliableOrdered, kWorldChannel);
            peer.stateBytes += big.byte_size();
            mark_sent(*c.ent, *c.pe, mask, 0);
            continue;
        }
        if (packet.byte_size() > 0 && packet.byte_size() + record.byte_size() + 1 > kStatePacketBytes) close();
        if (packet.byte_size() == 0) {
            flight.seq = peer.nextSeq++;
            flight.tick = s.tick;
            open(packet, flight.seq);
        }
        packet.raw(record.data(), record.bit_size());
        flight.records.push_back({c.netId, mask});
        mark_sent(*c.ent, *c.pe, mask, flight.seq);
    }
    close();
    if (s.tick - peer.lastStateTick >= 30) {  // nothing to say: the client's idea of the server's time stays fresh
        open(packet, peer.nextSeq++);
        close();
    }
}

}  // namespace

NetRef server_ref(State& s, Entity e) {
    NetRef ref;
    if (e == kNullEntity || !s.world().alive(e)) return ref;
    if (const auto it = s.server->byEntity.find(e.bits()); it != s.server->byEntity.end())
        ref.netId = it->second;
    else
        ref.id = s.world().id_of(e).substr(0, kMaxNetEntityId);
    return ref;
}

void server_message(State& s, std::size_t link, PeerId from, std::span<const std::uint8_t> data) {
    ServerState& server = *s.server;
    Peer* peer = nullptr;
    for (auto& [id, p] : server.peers)
        if (p.link == link && p.remote == from) peer = &p;
    if (!peer) {
        if (server.peers.size() >= static_cast<std::size_t>(std::max(0, server.options.maxPeers)) + 32) {
            s.links[link].transport->disconnect(from, "the server is full");
            return;
        }
        const std::uint32_t id = server.nextPeer++;
        peer = &server.peers[id];
        peer->id = id;
        peer->link = link;
        peer->remote = from;
        peer->since = s.tick;
    }
    if (peer->closing) return;
    if (data.empty() || data.size() > kMaxClientMessage) return violation(s, *peer, "a message of an impossible size");
    BitReader in(data);
    const Msg type = static_cast<Msg>(in.u8());
    if (type == Msg::Hello) {
        if (peer->hello) return violation(s, *peer, "a second hello");
        return on_hello(s, *peer, in);
    }
    if (!peer->hello) {
        // A match's inputs travel beside the hello, on a channel of their own: they may arrive before it does.
        if (type == Msg::Match && s.match) return;
        return violation(s, *peer, "a message before the hello");
    }
    // In a match only inputs travel: a call, a view or an input of the other kind would run on this machine alone.
    if (s.match && s.match->owns_scene() &&
        (type == Msg::Call || type == Msg::View || type == Msg::Input || type == Msg::Grab || type == Msg::Rig))
        return;
    switch (type) {
        case Msg::Ready: return on_ready(s, *peer, in);
        case Msg::Ack: return on_ack(s, *peer, in);
        case Msg::View: {
            const double x = in.f64(), y = in.f64(), z = in.f64();
            if (!in.ok()) return violation(s, *peer, "a view point that is not a number");
            const auto bounded = [](double v) { return std::clamp(v, -kMaxNetCoordinate, kMaxNetCoordinate); };
            peer->view = DVec3{bounded(x), bounded(y), bounded(z)};
            peer->hasView = true;
            return;
        }
        case Msg::Call: return on_call(s, *peer, in);
        case Msg::Grab:
            if (s.grab && !s.grab->on_grab(*peer, in)) violation(s, *peer, "a grab that cannot be read");
            return;
        case Msg::Rig:
            if (s.rig && !s.rig->on_rig(*peer, in)) violation(s, *peer, "a headset pose that cannot be read");
            return;
        case Msg::Input:
            if (!server_input(s, *peer, in)) violation(s, *peer, "input that cannot be read");
            return;
        case Msg::CallsSeen: {
            const std::uint32_t seen = static_cast<std::uint32_t>(in.count(0xffffffffu));
            if (!in.ok()) return violation(s, *peer, "a count of calls cut short");
            server_calls_seen(*peer, seen);
            return;
        }
        case Msg::Match:
            if (s.match) s.match->message(peer->id, in);
            return;
        default: return violation(s, *peer, "a message a client does not send");
    }
}

void server_disconnected(State& s, std::size_t link, PeerId from, DisconnectReason reason) {
    for (const auto& [id, p] : s.server->peers) {
        if (p.link != link || p.remote != from) continue;
        // A connection that went silent, not one the client closed: it may be back.
        const bool match = s.match && s.match->owns_scene();
        if (reason == DisconnectReason::Timeout && (!match || s.match->can_return(id)) && server_hold(s, id)) return;
        return remove_peer(s, id);
    }
}

void server_left(State& s, std::uint32_t id) {
    if (s.match && s.match->owns_scene()) return s.match->player_left(id);  // the match says it at a step of its own
    release_ownership(s, id);
    s.emit({NetEvent::Type::Left, id, kNullEntity, 0, {}});
}

namespace {

// The radius of interest of an entity that gives none.
float fallback_radius(State& s) {
    float radius = s.server->options.radius;
    if (radius <= 0) s.world().each<StreamedWorld>([&](Entity, StreamedWorld& w) { radius = w.cameraLoadRadius; });
    return radius;
}

enum class CallState { Send, Wait, Never };

// Whether the client can be told of the entity of `call` now, and how to name it.
CallState resolve_call(State& s, const Peer& peer, const PendingCall& call, NetRef& about) {
    ServerState& server = *s.server;
    World& world = s.world();
    about = call.about;
    if (call.e == kNullEntity) return CallState::Send;
    std::uint32_t netId = call.netId;
    if (netId == 0)
        if (const auto it = server.byEntity.find(call.e.bits()); it != server.byEntity.end()) netId = it->second;
    if (netId == 0) {
        if (!call.replicated) return CallState::Send;
        return world.alive(call.e) && !world.pending_destroy(call.e) ? CallState::Wait : CallState::Never;
    }
    about = {};
    about.netId = netId;
    if (netId <= s.game.netRoster.ids.size())  // a scene entity: the client has its own
        return peer.gone.count(netId) ? CallState::Never : CallState::Send;
    const auto known = peer.entities.find(netId);
    if (known != peer.entities.end() && known->second.known && known->second.relevant) return CallState::Send;
    const auto it = server.entities.find(netId);
    if (it == server.entities.end()) return CallState::Never;
    const std::uint32_t root = it->second.root;
    const auto rule = root != 0 ? server.entities.find(root) : it;
    if (rule == server.entities.end()) return CallState::Never;
    if (owned_trees(server, peer).count(root != 0 ? root : netId)) return CallState::Wait;
    return relevant(view_of(s, peer, fallback_radius(s)), peer, rule->second, false) ? CallState::Wait
                                                                                     : CallState::Never;
}

// A reliable call is numbered and kept until the client says it has it.
void send_call(State& s, Peer& peer, const PendingCall& call, const NetRef& about, Delivery delivery) {
    const std::uint32_t seq = call.reliable ? ++peer.log.seq : 0;
    if (call.reliable) server_record_call(peer, seq, call);
    BitWriter out;
    write_call(out, Msg::ServerCall, call.name, call.args, about);
    out.varuint(seq);
    send_to(s, peer, out, delivery, kWorldChannel);
}

}  // namespace

// Sends the calls that can go, reliable ones in the order they were made. `final`: the send's spawns are out, so what
// still has no entity is waiting for a later one, or is not going to have it.
void server_flush_calls(State& s, Peer& peer, bool final) {
    std::deque<PendingCall> left;
    bool blocked = false;
    for (PendingCall& call : peer.calls) {
        if (blocked && call.reliable) {
            left.push_back(std::move(call));
            continue;
        }
        NetRef about;
        CallState state = resolve_call(s, peer, call, about);
        if (state == CallState::Never && !final) state = CallState::Wait;  // the next scan may still take it in
        if (state == CallState::Wait) {
            const bool expired = s.tick - call.tick > kCallWaitTicks || peer.calls.size() > kMaxPendingCalls;
            if (call.reliable && !expired) {
                blocked = true;
                left.push_back(std::move(call));
                continue;
            }
            if (!call.reliable && !final) {
                left.push_back(std::move(call));
                continue;
            }
        }
        if (state != CallState::Send) {
            if (call.reliable)
                warn_once(*s.server, "the call '" + call.name + "' was not sent to peer " + std::to_string(peer.id) +
                                         ": the client does not have the entity it is about (destroyed, out of its "
                                         "interest or not spawned in time)");
            continue;
        }
        send_call(s, peer, call, about, call.reliable ? Delivery::ReliableOrdered : Delivery::Unreliable);
    }
    peer.calls = std::move(left);
}

namespace {

void drop_stuck(State& s) {
    std::vector<std::uint32_t> stuck;
    for (const auto& [id, peer] : s.server->peers)
        if (peer.stuck) stuck.push_back(id);
    for (const std::uint32_t id : stuck) {
        const Peer& peer = s.server->peers[id];
        const std::string why = "the server could not queue a reliable message for this client: its connection takes "
                                "nothing";
        FA_WARN("net", "dropped peer {}: {}", id, why);
        s.links[peer.link].transport->disconnect(peer.remote, why);
        remove_peer(s, id);
    }
}

void drop_refused(State& s) {
    std::vector<std::uint32_t> drop;
    for (const auto& [id, peer] : s.server->peers)
        if (peer.closing && s.tick - peer.since > kRefusedGraceTicks) drop.push_back(id);
    for (const std::uint32_t id : drop) {
        const Peer& peer = s.server->peers[id];
        s.links[peer.link].transport->disconnect(peer.remote, "refused");
        remove_peer(s, id);
    }
}

void join_match(State& s) {
    std::vector<std::pair<std::uint32_t, NetEvent::Type>> in;
    for (auto& [id, peer] : s.server->peers) {
        if (!peer.ready || peer.joined || peer.watching) continue;
        peer.joined = true;
        BitWriter out;
        out.u8(static_cast<std::uint8_t>(Msg::Joined));
        send_to(s, peer, out, Delivery::ReliableOrdered, kWorldChannel);
        server_joined(peer, in);
    }
    for (const Link& link : s.links) link.transport->update(s.now());
    for (const auto& [id, type] : in) s.emit({type, id, kNullEntity, 0, {}});
}

}  // namespace

void server_remove(State& s, std::uint32_t id) { remove_peer(s, id); }

void server_match_frame(State& s, int steps) {
    s.tick += static_cast<std::uint64_t>(std::max(0, steps));
    drop_stuck(s);
    drop_refused(s);
    join_match(s);  // one that lost its connection and is back
}

void server_tick(State& s) {
    drop_stuck(s);
    ServerState& server = *s.server;
    const int sendRate = std::max(1, server.options.sendRate);
    const int sendEvery = std::max(1, (s.tick_rate() + sendRate - 1) / sendRate);  // never more often than asked
    if (s.game.streamer) {
        // The cells every client needs, around what it owns and looks at, are streamed here too.
        WorldStreamer::Session session;
        session.radius = fallback_radius(s);
        for (const auto& [id, peer] : server.peers)
            if (peer.hello && !peer.closing)
                for (const DVec3& point : view_of(s, peer, 0).focus) session.points.push_back(point);
        for (auto& [id, away] : server.away)  // what a client that will be back owns keeps its ground
            for (const DVec3& point : view_of(s, away.peer, 0).focus) session.points.push_back(point);
        s.game.streamer->set_session(std::move(session));
    }
    server_heirs(s);
    if (s.tick % static_cast<std::uint64_t>(sendEvery) != 0) return;
    drop_refused(s);
    if (s.match) return join_match(s);  // no world is sent: a client that has the scene is in

    std::vector<std::uint32_t> destroyed;
    std::vector<std::uint32_t> unloaded;
    std::vector<Detached> detached;
    scan(s, destroyed, unloaded, detached);  // with nobody connected too: what is destroyed meanwhile is remembered
    const float radius = fallback_radius(s);
    std::vector<std::pair<std::uint32_t, NetEvent::Type>> joinedNow;
    for (auto& [id, peer] : server.peers) {
        if (!peer.ready) continue;
        take_losses(s, peer, sendEvery);
        const View view = view_of(s, peer, radius);
        server_spawn_keys(s, peer);  // ahead of the spawns, on the same ordered channel
        const bool waiting = send_structure(s, peer, view, destroyed, unloaded, detached);
        server_flush_calls(s, peer, true);
        send_state(s, peer, view, sendEvery);
        server_input_ack(s, peer);
        if (!peer.joined && !waiting) {
            peer.joined = true;
            BitWriter out;
            out.u8(static_cast<std::uint8_t>(Msg::Joined));
            send_to(s, peer, out, Delivery::ReliableOrdered, kWorldChannel);
            server_joined(peer, joinedNow);
        }
    }
    if (s.rig) s.rig->send();
    server.cellNews.clear();  // a peer that was not ready gets the whole list when it is
    for (const Link& link : s.links) link.transport->update(s.now());  // out now, not at the next frame
    for (const auto& [id, type] : joinedNow) s.emit({type, id, kNullEntity, 0, {}});
}

void server_scene_loaded(State& s) {
    ServerState& server = *s.server;
    if (s.grab) s.grab->reset();
    if (s.rig) s.rig->reset();
    ++server.generation;
    server.entities.clear();
    server.byEntity.clear();
    server.layouts.clear();
    server.warned.clear();
    server.cellIds.clear();
    server.goneCells.clear();
    server.cellNews.clear();
    server.nextNetId = static_cast<std::uint32_t>(s.game.netRoster.ids.size()) + 1;
    for (auto& [id, away] : server.away) server_drop_entity_calls(away.peer, true);
    for (auto& [id, peer] : server.peers) {
        if (!peer.hello) continue;
        peer.spawnKeys.clear();
        peer.predictedSpawns.clear();
        // One that is coming back and has no world keeps what waits for it. To the others, calls made before the change
        // go first: their entities are of the scene the client still has.
        const bool returning = peer.resume.returning && !peer.ready;
        if (!returning) {
            for (const PendingCall& call : peer.calls) {
                if (call.replicated && call.netId == 0) continue;  // its entity never reached the client, and is gone
                NetRef about = call.about;
                if (call.netId != 0) about = {call.netId, {}};
                send_call(s, peer, call, about, Delivery::ReliableOrdered);
            }
            peer.calls.clear();
        }
        server_drop_entity_calls(peer, returning);
        send_welcome(s, peer);
    }
}

void write_predicted(State& s, Peer& peer, BitWriter& out) {
    ServerState& server = *s.server;
    World& world = s.world();
    std::vector<ServerEntity*> list;
    if (server.predicted > 0)
        for (auto& [netId, ent] : server.entities)
            if (ent.predict && ent.owner == static_cast<std::int32_t>(peer.id) && world.alive(ent.e) &&
                list.size() < kMaxAckEntities)
                list.push_back(&ent);
    std::erase_if(peer.predictedSpawns, [&](std::uint32_t netId) {
        const auto it = server.entities.find(netId);
        if (it == server.entities.end() || !world.alive(it->second.e)) return true;
        if (it->second.owner != static_cast<std::int32_t>(peer.id) && list.size() < kMaxAckEntities)
            list.push_back(&it->second);
        return false;
    });
    out.varuint(list.size());
    const PeerEntity none;
    for (ServerEntity* ent : list) {
        encode(s, *ent);
        std::uint64_t mask = 0;
        const BitWriter body = values_body(*ent, none, true, mask);
        out.varuint(ent->netId);
        out.varuint(ent->layout);
        out.varuint(body.bit_size());
        out.raw(body.data(), body.bit_size());
        const RigidBody2D* flat = world.get<RigidBody2D>(ent->e);
        const RigidBody3D* solid = flat ? nullptr : world.get<RigidBody3D>(ent->e);
        out.bits(flat ? 2u : solid ? 3u : 0u, 2);
        if (flat)
            for (const float v : {flat->velocity.x, flat->velocity.y, flat->angularVelocity}) out.f32(v);
        if (solid)
            for (const float v : {solid->velocity.x, solid->velocity.y, solid->velocity.z, solid->angularVelocity.x,
                                  solid->angularVelocity.y, solid->angularVelocity.z})
                out.f32(v);
    }
}

Json server_info(State& s) {
    ServerState& server = *s.server;
    World& world = s.world();
    Json peers = Json::array();
    for (const auto& [id, p] : server.peers) {
        if (!p.hello) continue;
        std::size_t live = 0;
        for (const auto& [netId, pe] : p.entities) live += pe.relevant ? 1u : 0u;
        std::string path, transport;  // how this peer's datagrams travel, and by which of net.stats' transports
        if (p.link < s.links.size()) {
            const Transport& t = *s.links[p.link].transport;
            const auto stats = t.stats(p.remote);
            path = stats && stats->dataChannel ? std::string("webrtc") : std::string(t.kind());
            transport = s.links[p.link].name;
        }
        if (p.watching) {
            peers.push_back(
                Json::object({{"id", id}, {"spectator", true}, {"transport", transport}, {"connection", p.remote}}));
            continue;
        }
        peers.push_back(Json::object({{"id", id},
                                      {"joined", p.joined},
                                      {"team", p.team},
                                      {"entities", live},
                                      {"stateBytes", p.stateBytes},
                                      {"worldBytes", p.worldBytes},
                                      {"resentFields", p.resentFields},
                                      {"refusedCalls", p.refusedCalls},
                                      {"inputUnderruns", p.input ? p.input->underruns : 0},
                                      {"inputLate", p.input ? p.input->late : 0},
                                      {"inputSkipped", p.input ? p.input->skipped : 0},
                                      {"violations", p.violations},
                                      {"ackMs", std::round(p.rtt * 1000.0 / s.tick_rate())},
                                      {"path", path},
                                      {"transport", transport},
                                      {"connection", p.remote}}));
    }
    Json entities = Json::array();
    for (const auto& [netId, ent] : server.entities) {
        if (!world.alive(ent.e)) continue;
        Json fields = Json::array();
        std::uint64_t total = 0;
        for (std::size_t i = 0; i < ent.fields.size(); ++i) {
            const std::uint64_t bytes = (ent.values[i].sentBits + 7) / 8;
            total += bytes;
            fields.push_back(Json::object({{"field", ent.fields[i].key()}, {"bytes", bytes}}));
        }
        entities.push_back(Json::object({{"netId", netId},
                                         {"id", world.id_of(ent.e)},
                                         {"owner", ent.owner},
                                         {"bytes", total},
                                         {"fields", std::move(fields)}}));
    }
    Json out = Json::object({{"role", "server"},
                             {"tick", s.tick},
                             {"peer", server.self},
                             {"peers", std::move(peers)},
                             {"entities", std::move(entities)}});
    if (server.options.migration != Migration::Off)
        out["migration"] = migration_info(server.options.migration, server.heirs, server.self);
    if (!server.away.empty()) {  // whose place is kept
        Json waiting = Json::array();
        for (const auto& [id, away] : server.away) waiting.push_back(id);
        out["reconnecting"] = std::move(waiting);
    }
    return out;
}

}  // namespace fa::net
