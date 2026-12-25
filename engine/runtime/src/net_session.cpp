// A replication session: its links, its events and its remote calls (fa/runtime/replication.h).
#include "net_grab.h"
#include "net_rig.h"
#include "net_internal.h"
#include "net_match.h"
#include "net_predict.h"

namespace fa::net {

void write_ref(BitWriter& out, const NetRef& ref) {
    out.varuint(ref.netId);
    if (ref.netId == 0) out.str(ref.id);
}

NetRef read_ref(BitReader& in) {
    NetRef ref;
    ref.netId = static_cast<std::uint32_t>(in.count(0xffffffffu));
    if (ref.netId == 0) ref.id = in.str(kMaxNetEntityId);
    return ref;
}

void write_call(BitWriter& out, Msg type, const std::string& name, const std::string& args, const NetRef& about) {
    out.u8(static_cast<std::uint8_t>(type));
    out.str(name);
    out.str(args);
    write_ref(out, about);
}

bool read_call(BitReader& in, std::string& name, std::string& args, NetRef& about) {
    name = in.str(kMaxNetName);
    args = in.str(kMaxCallBytes);
    about = read_ref(in);
    return in.ok();
}

void collect_tree(const World& world, Entity e, std::vector<Entity>& out, const std::function<bool(Entity)>& apart) {
    out.push_back(e);
    for (const Entity child : world.children(e)) {
        const EntityInfo& info = world.info(child);
        if (info.streamedCell || info.streamedProxy || (apart && apart(child))) continue;  // not in a spawn's JSON
        collect_tree(world, child, out, apart);
    }
}

void skip_bits(BitReader& in, std::uint64_t n) {
    if (n > in.remaining_bits()) {
        in.fail();
        return;
    }
    while (n > 0) {
        const int take = static_cast<int>(std::min<std::uint64_t>(n, 64));
        in.bits(take);
        n -= static_cast<std::uint64_t>(take);
    }
}

void Replication::State::emit(const NetEvent& event) {
    // A frame played again tells only the scripts, whose listener is the first one (attach_scripts): the game heard it
    // once, and everybody else did too.
    for (std::size_t i = 0; i < listeners.size() && (i == 0 || !game.resimulating); ++i) listeners[i](event);
}

Result<void> Replication::State::add_link(std::unique_ptr<Transport> transport) {
    if (!transport) return Error{"there is no transport to use", "Pass a listening or connecting transport."};
    std::string name = "session";
    for (int i = 2; game.netHub.find(name); ++i) name = "session-" + std::to_string(i);
    auto added = game.netHub.add(name, std::move(transport));
    if (!added) return added.error();
    links.push_back({name, added.value()});
    return {};
}

bool Replication::State::send(const Link& link, PeerId peer, const BitWriter& message, Delivery delivery,
                              std::uint8_t channel) {
    SendOptions options;
    options.delivery = delivery;
    options.channel = channel;
    const auto sent = link.transport->send(peer, message.data(), options);
    if (!sent) FA_WARN("net", "{}", sent.error().to_string());
    return static_cast<bool>(sent);
}

void Replication::State::lost(std::string why) {
    FA_WARN("net", "disconnected: {}", why);
    lastDisconnect = why;
    leaveReason = std::move(why);
    leaving = true;
    emit({NetEvent::Type::Disconnected, 0, kNullEntity, 0, leaveReason});
}

void Replication::State::teardown() {
    // A correction is playing the past again, and what it plays from is this session's: frame_starts ends it after.
    if (prediction && prediction->replaying()) {
        leaving = true;
        return;
    }
    leaving = false;
    if (role == SessionRole::Server) server_goodbye(*this, leaveReason);  // to whoever takes this server's place
    prediction.reset();                                                   // the history it holds is of this session
    match.reset();
    noInput.reset();
    if (role == SessionRole::Client) client_release(*this);
    rig.reset();
    if (grab) {
        grab->reset();
        if (game.xrOwnership == grab.get()) engine.set_xr_ownership(nullptr);  // a game's own stays
        grab.reset();
        world().set_net_peer(-1);
    }
    if (server)
        for (auto& [id, entity] : server->entities)
            if (world().alive(entity.e))
                if (Networked* n = world().get<Networked>(entity.e)) n->netId = 0;
    role = SessionRole::Off;
    for (const Link& link : links) {
        link.transport->close(leaveReason);
        link.transport->update(now());
        game.netHub.remove(link.name);
    }
    links.clear();
    server.reset();
    client.reset();
    again = {};
    road.reset();
    takeover.reset();
    hostDue = endForAll = false;
    lanHost.reset();
    identity.reset();
    listenPort = 0;
    if (game.streamer) game.streamer->set_session({});
    if (lastDisconnect.empty())  // left, not lost: a net.join that still waits is told
        scriptEvents.push_back(Json::object({{"k", "event"}, {"type", "closed"}}));
}

const CallEntry* Replication::State::find_call(std::string_view name, Entity e, CallEntry& scratch) {
    if (const auto it = calls.find(name); it != calls.end()) return &it->second;
    if (script_call(*this, name, e, scratch)) return &scratch;
    return fallback.get();
}

void Replication::State::join_hands() {
    rig = std::make_unique<NetRig>(*this);
    grab = std::make_unique<NetGrab>(*this);
    if (!game.xrOwnership) engine.set_xr_ownership(grab.get());
}

bool Replication::State::allow(Bucket& b, double perSecond) {
    const double capacity = std::max(1.0, perSecond);
    if (!b.used) {
        b = {capacity, tick, true};
    } else {
        b.tokens = std::min(capacity, b.tokens + static_cast<double>(tick - b.tick) * perSecond / tick_rate());
        b.tick = tick;
    }
    if (b.tokens < 1.0) return false;
    b.tokens -= 1.0;
    return true;
}

void Replication::State::run_call(const CallEntry& entry, const std::string& name, const Json& args, std::uint32_t from,
                                  Entity e) {
    if (!entry.handler || (game.resimulating && !entry.replayed)) return;
    const CallHandler handler = entry.handler;  // the handler may register over itself
    handler(RemoteCall{name, args, from, e});
}

Replication::Replication(std::unique_ptr<State> state) : s_(std::move(state)) {}
Replication::~Replication() = default;

Replication& Replication::of(Engine& engine) {
    Engine::Impl& game = engine.runtime_impl();
    if (!game.netSession) {
        game.netSession.reset(new Replication(std::unique_ptr<State>(new State{engine, game})));
        attach_scripts(*static_cast<Replication*>(game.netSession.get())->s_);
    }
    return *static_cast<Replication*>(game.netSession.get());
}

Replication* Replication::find(Engine& engine) {
    return static_cast<Replication*>(engine.runtime_impl().netSession.get());
}

SessionRole Replication::role() const { return s_->role; }

void Replication::set_harness(std::vector<std::unique_ptr<Transport>> ways, int players) {
    s_->harness = std::make_unique<State::Harness>();
    s_->harness->ways = std::move(ways);
    s_->harness->players = players;
}

void Replication::end_harness() { s_->harness.reset(); }

bool Replication::harnessed() const { return s_->harness != nullptr; }

std::vector<std::unique_ptr<Transport>> Replication::take_harness_ways(const Json& asked) {
    if (!s_->harness) return {};
    s_->harness->asked = asked;
    return std::exchange(s_->harness->ways, {});
}

int Replication::harness_players() const { return s_->harness ? s_->harness->players : 0; }

Json Replication::harness_asked() const { return s_->harness ? s_->harness->asked : Json(); }

bool Replication::State::leaving_replay() const { return leaving && prediction && prediction->replaying(); }

namespace {
Error playing() {
    return {"a recorded match is being played on this engine", "Call net.leave first, then host or join."};
}
Error asked_twice() {
    return {"a session is already about to start on this engine", "Call net.leave first, then net.join or net.host."};
}
}  // namespace

std::optional<Error> headset_forbids_match(const Engine::Impl& game) {
    if (!game.xrPlay && game.input.xr_tracking().state == xr::SessionState::Off) return std::nullopt;
    return Error{"a rollback or lockstep match has no headset: every machine runs it from the players' inputs alone, "
                 "and heads and hands are not among them",
                 "Call xr.stop first, or host with mode \"replicate\" (docs/XR.md, \"Multiplayer\")."};
}

namespace {

// What a rollback or lockstep match needs of the options and of the game before it can be hosted.
Result<void> match_possible(const Engine::Impl& game, const MatchOptions& m) {
    if (m.players < 2 || m.players > kMaxPlayers)
        return Error{"a match has 2 to " + std::to_string(kMaxPlayers) + " players, not " + std::to_string(m.players),
                     "Set players to that; spectators join on top of them."};
    if (m.inputDelay < 0 || m.inputDelay > kMaxInputDelay)
        return Error{"inputDelay is 0 to " + std::to_string(kMaxInputDelay) + " steps", "2 suits most games."};
    if (m.maxRollback < 1 || m.maxRollback > kMaxMatchRollback)
        return Error{"maxRollback is 1 to " + std::to_string(kMaxMatchRollback) + " steps", "8 suits most games."};
    if (auto headset = headset_forbids_match(game)) return *headset;
    if (game.sceneFromJson || game.currentScene.empty())
        return Error{"a rollback or lockstep match starts from a scene file, and this world did not come from one",
                     "Load one with scene.load (or set startScene) before net.host."};
    return {};
}

bool same_match(const MatchOptions& a, const MatchOptions& b) {
    return a.mode == b.mode &&
           (a.mode == SessionMode::Replicate ||
            (a.players == b.players && a.inputDelay == b.inputDelay && a.maxRollback == b.maxRollback &&
             a.stopOnDesync == b.stopOnDesync && a.spectatorDelay == b.spectatorDelay &&
             a.dropSeconds == b.dropSeconds && (b.seed == 0 || a.seed == b.seed)));
}

}  // namespace

Result<void> Replication::host(std::unique_ptr<Transport> transport, const ServerOptions& options) {
    State& s = *s_;
    if (s.leaving_replay()) {  // left in a step being played again: hosts once the session is gone
        if (s.afterReplay) return asked_twice();
        auto held = std::make_shared<std::unique_ptr<Transport>>(std::move(transport));
        s.afterReplay = [this, held, options] {
            if (auto ok = host(std::move(*held), options); !ok) FA_WARN("net", "net.host: {}", ok.error().message);
        };
        return {};
    }
    if (s.role == SessionRole::Client)
        return Error{"this engine is a client of a session", "Call net.leave first, then host."};
    if (s.role == SessionRole::Server) {
        const ServerOptions& first = s.server->hosted;
        if (options.radius != first.radius || options.maxPeers != first.maxPeers ||
            options.maxBytesPerSecond != first.maxBytesPerSecond || options.sendRate != first.sendRate ||
            options.reconnectSeconds != first.reconnectSeconds || options.migration != first.migration ||
            !same_match(first.match, options.match))
            return Error{"this session already has other options (radius, maxPeers, bytes or sends a second, "
                         "reconnectSeconds, migration)",
                         "Listen with the same options, or call net.leave first and host again."};
    }
    if (s.role == SessionRole::Off && s.match) return playing();
    if (options.migration != Migration::Off && options.match.mode != SessionMode::Replicate)
        return Error{"a rollback or lockstep match has no host migration: its host runs the match for everyone",
                     "Leave \"migration\" off for this session, or host it with mode \"replicate\"."};
    if (s.role == SessionRole::Off && options.match.mode != SessionMode::Replicate)
        if (auto ok = match_possible(s.game, options.match); !ok) return ok.error();
    if (auto added = s.add_link(std::move(transport)); !added) return added.error();
    if (s.role == SessionRole::Off) {
        s.server = std::make_unique<ServerState>();
        s.server->options = s.server->hosted = options;
        s.server->options.reconnectSeconds = std::clamp(options.reconnectSeconds, 0, kMaxReconnectSeconds);
        s.server->nextNetId = static_cast<std::uint32_t>(s.game.netRoster.ids.size()) + 1;
        s.role = SessionRole::Server;
        s.lastDisconnect.clear();
        if (options.match.mode != SessionMode::Replicate) {
            s.match = std::make_unique<NetMatch>(s, options.match);
        } else {
            s.join_hands();
            s.world().set_net_peer(static_cast<std::int32_t>(s.server->self));
        }
    }
    return {};
}

Result<void> Replication::join(std::unique_ptr<Transport> transport, TransportFactory again, JoinOptions options) {
    State& s = *s_;
    if (s.role == SessionRole::Off && s.match) return playing();
    if (s.leaving_replay()) {
        if (s.afterReplay) return asked_twice();
        auto held = std::make_shared<std::unique_ptr<Transport>>(std::move(transport));
        s.afterReplay = [this, held, again, options] {
            if (auto ok = join(std::move(*held), again, options); !ok)
                FA_WARN("net", "net.join: {}", ok.error().message);
        };
        return {};
    }
    if (s.role != SessionRole::Off)
        return Error{"a session is already running on this engine", "Call net.leave first, then join."};
    if (auto added = s.add_link(std::move(transport)); !added) return added.error();
    // What the last session still has to tell the scripts is no answer to this join (a leave and a join in one frame).
    for (Json& event : s.scriptEvents) event["stale"] = true;
    s.again = std::move(again);
    s.road = options.spectate ? nullptr : std::move(options.road);
    s.client = std::make_unique<ClientState>();
    s.client->spectate = options.spectate;
    s.client->delayMs =
        static_cast<std::uint32_t>(std::clamp(options.delay * 1000.0, 0.0, static_cast<double>(kMaxSpectatorDelayMs)));
    s.role = SessionRole::Client;
    s.lastDisconnect.clear();
    s.join_hands();
    return {};
}

void Replication::leave(std::string_view reason, bool end) {
    State& s = *s_;
    if (s.role == SessionRole::Off && !s.match) return;
    s.leaveReason = std::string(reason);
    s.endForAll = end;
    s.afterReplay = nullptr;  // a join or a host asked for before this leave
    if (s.processing)
        s.leaving = true;  // the links are being read: they go when that ends
    else
        s.teardown();
}

bool Replication::joined() const { return s_->client && s_->client->joined; }

std::uint32_t Replication::local_peer() const {
    if (match_running()) return s_->match->local_peer();
    if (s_->server) return s_->server->self;  // 0 unless this machine took another host's place
    return s_->client ? s_->client->localPeer : 0;
}

std::vector<std::uint32_t> Replication::peers() const {
    if (match_running()) return s_->match->others();  // the same on every machine
    std::vector<std::uint32_t> out;
    if (s_->server)
        for (const auto& [id, peer] : s_->server->peers)
            if (peer.hello && !peer.closing && !peer.watching) out.push_back(id);
    return out;
}

Result<void> Replication::set_owner(Entity e, std::uint32_t peer) {
    State& s = *s_;
    if (s.match) {  // every machine runs this line: it is a value of the game's like any other
        if (Networked* n = s.world().alive(e) ? s.world().get<Networked>(e) : nullptr)
            n->owner = static_cast<std::int32_t>(peer);
        return {};
    }
    if (s.role == SessionRole::Client)
        return Error{"only the server gives entities away", "Ask the server with a remote call."};
    Networked* n = s.world().alive(e) ? s.world().get<Networked>(e) : nullptr;
    if (!n) return Error{"the entity has no Networked component", "Add Networked to it (or to its prefab)."};
    if (peer != 0 &&
        !(s.server && (peer == s.server->self || s.server->peers.count(peer) || s.server->away.count(peer))))
        return Error{"there is no peer " + std::to_string(peer), "Replication::peers() lists them; 0 is the server."};
    if (n->owner == static_cast<std::int32_t>(peer)) return {};
    n->owner = static_cast<std::int32_t>(peer);
    s.emit({NetEvent::Type::Owner, peer, e, n->netId, {}});
    return {};
}

Result<void> Replication::set_team(std::uint32_t peer, std::int32_t team) {
    if (s_->match) return {};
    if (!s_->server) return Error{"only the server puts peers in teams", "Ask the server with a remote call."};
    ServerState& server = *s_->server;
    const auto it = server.peers.find(peer);
    const auto away = server.away.find(peer);
    if (it == server.peers.end() && away == server.away.end())
        return Error{"there is no peer " + std::to_string(peer), "Replication::peers() lists them."};
    (it != server.peers.end() ? it->second : away->second.peer).team = team;
    return {};
}

void Replication::set_radius(float radius) {
    if (s_->server) s_->server->options.radius = radius;
}

void Replication::set_view(const DVec3& absolute) {
    if (!s_->client) return;
    ClientState& c = *s_->client;
    const DVec3 d = absolute - c.view;
    if (c.hasView && std::abs(d.x) + std::abs(d.y) + std::abs(d.z) < 0.5) return;
    c.view = absolute;
    c.hasView = c.viewDue = true;
}

void Replication::register_call(std::string name, const CallSpec& spec, CallHandler handler) {
    s_->calls[std::move(name)] = {spec, std::move(handler)};
}

void Replication::set_call_fallback(const CallSpec& spec, CallHandler handler) {
    s_->fallback = std::make_unique<CallEntry>(CallEntry{spec, std::move(handler)});
}

Result<void> Replication::call(std::string_view name, const Json& args, CallTarget target, std::uint32_t peer,
                               Entity entity, bool reliable) {
    State& s = *s_;
    if (s.role == SessionRole::Off && !match_running())
        return Error{"no session is running", "Call net.host or net.join first."};
    if (name.empty() || name.size() > kMaxNetName)
        return Error{"a call needs a name of 1 to " + std::to_string(kMaxNetName) + " bytes", ""};
    const std::string text = args.dump(-1, ' ', false, Json::error_handler_t::replace);
    CallEntry scratch;
    const CallEntry* entry = s.find_call(name, entity, scratch);
    const std::size_t cap = std::min(entry ? entry->spec.maxBytes : kMaxCallBytes, kMaxCallBytes);
    if (text.size() > cap)
        return Error{"the arguments of '" + std::string(name) + "' take " + std::to_string(text.size()) +
                         " bytes, more than " + std::to_string(cap),
                     "Send less, or raise CallSpec::maxBytes where the call is registered."};
    const Delivery delivery = reliable ? Delivery::ReliableOrdered : Delivery::Unreliable;
    const std::string callName(name);
    if (s.match && s.match->running()) {
        // Every machine runs this line, so the call is run where it is made and nothing travels.
        if (!s.match->in_step())
            return Error{"in a rollback or lockstep match a call runs on every machine by itself, so it is made from "
                         "inside a step",
                         "Tell the others what this player chose with net.command, from game.on('netSample')."};
        if (target != CallTarget::Peer && entry && entry->handler) {
            const CallHandler handler = entry->handler;
            handler(RemoteCall{callName, args, 0, entity});
        }
        return {};
    }
    if (s.game.resimulating) return {};  // a step played again: the call left the first time

    if (s.role == SessionRole::Client) {
        if (target != CallTarget::Server)
            return Error{"a client can only call the server", "Call the server and let it call the others."};
        const ClientState& c = *s.client;
        if (!c.welcomed && c.resume.reconnecting)
            return Error{"the connection was lost and the client is connecting again", "Wait for Reconnected."};
        if (!c.welcomed) return Error{"the client has not reached the server yet", "Wait for the Joined event."};
        NetRef about;
        if (entity != kNullEntity)
            if (const Networked* n = s.world().get<Networked>(entity)) about.netId = n->netId;
        BitWriter out;
        write_call(out, Msg::Call, callName, text, about);
        if (!s.send(s.links.front(), c.server, out, delivery, kWorldChannel) && reliable)
            return Error{"the call '" + callName + "' could not be queued: the server takes nothing",
                         "See net.info; leave and join again if it stays so."};
        return {};
    }

    ServerState& server = *s.server;
    if (target == CallTarget::Server) {
        if (entry) s.run_call(*entry, callName, args, 0, entity);
        return {};
    }
    if (target == CallTarget::Owner) {
        const Networked* n = s.world().alive(entity) ? s.world().get<Networked>(entity) : nullptr;
        if (!n) return Error{"a call to the owner needs an entity with Networked", "Pass the entity."};
        peer = static_cast<std::uint32_t>(n->owner);
        if (peer == 0) peer = server.self;  // the server's own
    }
    // A call to this machine's own peer number (0, or what a host that took over had) runs here.
    if (target == CallTarget::Owner || (target == CallTarget::Peer && peer != 0))
        if (peer == server.self) {
            if (entry) s.run_call(*entry, callName, args, 0, entity);
            return {};
        }
    if (target != CallTarget::All && !server.away.count(peer)) {  // one that is away gets it when it is back
        const auto found = server.peers.find(peer);
        if (found == server.peers.end())
            return Error{"there is no peer " + std::to_string(peer), "Replication::peers() lists them."};
        if (!found->second.ready && !found->second.resume.returning)
            return Error{"peer " + std::to_string(peer) + " has not loaded the scene yet",
                         "Call it after its NetEvent::Joined."};
    }
    PendingCall pending;
    pending.e = entity;
    pending.about = server_ref(s, entity);
    pending.replicated = entity != kNullEntity && s.world().alive(entity) && s.world().get<Networked>(entity);
    pending.netId = pending.about.netId;
    pending.name = callName;
    pending.args = text;
    pending.reliable = reliable;
    pending.tick = s.tick;
    for (auto& [id, p] : server.peers) {
        if (!p.hello || p.closing || (target != CallTarget::All && id != peer)) continue;
        if (p.ready) {
            p.calls.push_back(pending);
            server_flush_calls(s, p, false);  // at once, unless its entity is still on the way
        } else if (p.resume.returning && reliable) {
            server_keep_call(server, p, pending);
        }
    }
    if (!reliable) return {};  // what a client that is away is not sent may be lost, and is
    for (auto& [id, away] : server.away)
        if (target == CallTarget::All || id == peer) server_keep_call(server, away.peer, pending);
    return {};
}

void Replication::add_listener(NetListener listener) { s_->listeners.push_back(std::move(listener)); }

void Replication::set_clock(std::function<std::uint64_t()> nowUs) { s_->clock = std::move(nowUs); }

std::uint64_t Replication::now_us() const { return s_->now(); }

Json Replication::info() const {
    State& s = *s_;
    if (s.role == SessionRole::Server) {
        Json out = server_info(s);
        ways_info(s, out);
        if (s.match) out["match"] = s.match->info();
        return out;
    }
    if (s.role == SessionRole::Client) {
        Json out = client_info(s);
        if (s.match) out["match"] = s.match->info();
        return out;
    }
    Json off = Json::object({{"role", "off"}});
    if (s.match) off["match"] = s.match->info();
    if (!s.lastDisconnect.empty()) off["disconnected"] = s.lastDisconnect;
    return off;
}

void Replication::receive() {
    State& s = *s_;
    ways_update(s);
    if (s.role == SessionRole::Off) return flush_scripts(s);  // what a session that has just ended still has to say
    s.processing = true;
    if (s.role == SessionRole::Client && !s.match) {
        if (!s.prediction) s.prediction = std::make_unique<ClientPrediction>(s);
        if (s.prediction->replaying()) {  // what arrived in this frame the first time, and nothing else
            s.prediction->replay_packets();
            s.processing = false;
            return flush_scripts(s);
        }
        s.prediction->frame_input();
    }
    Event event;
    for (std::size_t i = 0; i < s.links.size() && !s.leaving; ++i) {
        Transport& t = *s.links[i].transport;
        t.update(s.now());
        while (!s.leaving && t.poll(event)) {
            if (s.role == SessionRole::Server) {
                if (event.type == Event::Type::Message)
                    server_message(s, i, event.peer, event.data);
                else if (event.type == Event::Type::Disconnected && event.peer != 0)
                    server_disconnected(s, i, event.peer, event.reason);
                else if (event.type == Event::Type::Disconnected)  // the way in itself, not a client
                    link_failed(s, i, event.text);
            } else {
                if (event.type == Event::Type::Connected) {
                    client_connected(s, event.peer);
                } else if (event.type == Event::Type::Message) {
                    if (s.prediction) s.prediction->packet(event.data);
                    client_message(s, event.data);
                } else if (client_dropped(s, event)) {
                    break;  // nothing more comes this way
                } else {
                    s.lost(!s.client->rejected.empty() ? s.client->rejected
                           : event.text.empty()        ? std::string(reason_name(event.reason))
                                                       : event.text);
                }
            }
        }
    }
    if (s.role == SessionRole::Client && !s.leaving) client_resume_update(s);
    if (s.role == SessionRole::Server && !s.leaving) server_resume_update(s);
    if (s.role == SessionRole::Client && !s.leaving) client_flush(s);
    s.processing = false;
    if (s.leaving) s.teardown();
    flush_scripts(s);
}

void Replication::before_step() {
    if (s_->match && s_->match->running()) return s_->match->before_step();
    if (s_->role == SessionRole::Server) {
        if (s_->rig) s_->rig->before_step();
        if (s_->grab) s_->grab->before_step();
        return server_input_step(*s_);
    }
    if (s_->role != SessionRole::Client) return;
    ++s_->tick;
    s_->processing = true;
    client_apply(*s_);
    if (s_->prediction && (!s_->leaving || s_->prediction->replaying())) s_->prediction->before_step();
    s_->processing = false;
    if (s_->leaving) s_->teardown();
    flush_scripts(*s_);
}

void Replication::after_step() {
    if (s_->match && s_->match->running()) return;
    if (s_->role == SessionRole::Client) {
        if (s_->rig) s_->rig->after_step();
        if (s_->grab) s_->grab->after_step();
        if (s_->prediction) s_->prediction->after_step();
        return;
    }
    if (s_->role != SessionRole::Server) return;
    ++s_->tick;
    s_->processing = true;
    s_->server->hits.record(s_->world(), s_->tick, s_->tick_rate());
    if (std::exchange(s_->hostDue, false))  // the first step as the server, after another one left
        s_->emit({NetEvent::Type::Host, s_->server->self, kNullEntity, 0, {}, {}, s_->leftHost});
    if (s_->grab) s_->grab->after_step();
    server_tick(*s_);
    s_->processing = false;
    if (s_->leaving) s_->teardown();
    flush_scripts(*s_);
}

Input& Replication::input_for(Entity e, Input& local) {
    State& s = *s_;
    if (s.role == SessionRole::Off || (s.match && s.match->running())) return local;
    const Networked* n = networked_of(s.world(), e);
    if (!n || n->owner < 0) return local;
    if (n->owner == 0) {
        // The server's. After a migration nobody's hands are on it: the new server's devices play its own number.
        const bool tookOver = s.role == SessionRole::Server && s.server->self != 0;
        return tookOver ? s.no_input(local) : local;
    }
    if (s.role == SessionRole::Server) {
        if (n->owner == static_cast<std::int32_t>(s.server->self)) return local;
        const auto it = s.server->peers.find(static_cast<std::uint32_t>(n->owner));
        if (it != s.server->peers.end() && it->second.input) {
            it->second.input->devices.view_as(local);  // a fixed step's edges, or the frame's
            return it->second.input->devices;
        }
    } else {
        const ClientState& c = *s.client;
        // While the link is down nobody plays it: moved here, it would jump back when the server says where it is.
        if (!c.ready) return s.no_input(local);
        if (n->owner == static_cast<std::int32_t>(c.localPeer)) {
            // A predicted entity reads the numbers the server gets; the rest this machine's devices, as they are.
            if (n->remote || !c.predicting || !c.input) return local;
            c.input->devices.view_as(local);
            return c.input->devices;
        }
    }
    // Another player's, or one the server has heard nothing from: nothing is held.
    return s.no_input(local);
}

Input& Replication::State::no_input(const Input& local) {
    if (!noInput) {
        noInput = std::make_unique<Input>(local);
        noInput->make_framed(local.action_names());
    }
    return *noInput;
}

void Replication::input_frame_ended() {
    State& s = *s_;
    if (s.match && s.match->running()) return;
    if (s.role == SessionRole::Server)
        for (auto& [id, peer] : s.server->peers)
            if (peer.input) peer.input->devices.end_framed_frame();
    if (s.role == SessionRole::Client && s.client->input) s.client->input->devices.end_framed_frame();
}

bool Replication::replaying() const {
    return (s_->prediction && s_->prediction->replaying()) || (s_->match && s_->match->replaying());
}

bool Replication::match_steps(double /*dt*/, int steps) {
    State& s = *s_;
    if (!s.match || (s.role == SessionRole::Off && !s.match->from_file())) return false;
    const bool nested = std::exchange(s.processing, true);
    const bool ran = s.match->steps(steps);
    // The server's steps do not run in a match, and with them what it does for its connections.
    if (ran && s.role == SessionRole::Server && !s.leaving && s.match->running()) server_match_frame(s, steps);
    s.processing = nested;
    if (s.leaving && !nested) s.teardown();
    flush_scripts(s);
    return ran;
}

bool Replication::match_running() const { return s_->match && s_->match->running(); }

bool Replication::in_match() const { return s_->match != nullptr; }

bool Replication::holds_scene_change() const { return s_->match && s_->match->holds_scene_change(); }

SessionMode Replication::mode() const { return s_->match ? s_->match->options().mode : SessionMode::Replicate; }

Result<Json> Replication::match_replay() const {
    if (!s_->match) return Error{"no rollback or lockstep match is running", "Save it while its session is on."};
    return s_->match->replay();
}

Result<void> Replication::play(const Json& match) {
    State& s = *s_;
    if (s.role != SessionRole::Off || s.match)
        return Error{"a session is already running on this engine", "Call net.leave first, then play the replay."};
    auto playback = std::make_unique<NetMatch>(s, MatchOptions{}, true);
    if (auto ok = playback->load(match); !ok) return ok.error();
    s.match = std::move(playback);
    return {};
}

Result<void> Replication::command(std::string_view name, const Json& args) {
    State& s = *s_;
    if (s.match) return s.match->command(name, args);
    if (s.role != SessionRole::Off)
        return Error{"net.command is for rollback and lockstep matches, and this session replicates",
                     "Call the server with net.call."};
    if (name.empty() || name.size() > kMaxCommandName)
        return Error{"a command needs a name of 1 to " + std::to_string(kMaxCommandName) + " bytes", ""};
    NetEvent event;
    event.type = NetEvent::Type::Command;
    event.text = std::string(name);
    event.data = args.dump(-1, ' ', false, Json::error_handler_t::replace);
    if (event.data.size() > kMaxCommandBytes)
        return Error{"the arguments of '" + event.text + "' take " + std::to_string(event.data.size()) +
                         " bytes, more than " + std::to_string(kMaxCommandBytes),
                     "Send what was chosen (ids and a point), not the state."};
    s.emit(event);  // no session: the game of one machine gives its own commands
    return {};
}

Input* Replication::input_after_await(Input& local) {
    State& s = *s_;
    if (s.role != SessionRole::Server || (s.match && s.match->running())) return nullptr;
    // Only when somebody else plays here: alone, this machine's devices are the only player's.
    bool others = false;
    for (const auto& [id, peer] : s.server->peers) others = others || peer.joined;
    if (!others) return nullptr;
    if (!s.saidAwait) {
        s.saidAwait = true;
        FA_WARN("net",
                "input read after an await in a multiplayer server: nothing says whose entity the code is of, so it "
                "reads no input (never this machine's for another player's character). Read the input before the "
                "await and keep the value, or read it in onFixedUpdate or onUpdate (docs/MULTIPLAYER.md)");
    }
    return &s.no_input(local);
}

bool Replication::routes_input() const { return s_->role != SessionRole::Off && !match_running(); }

void Replication::frame_starts(double dt, int steps) {
    State& s = *s_;
    if (s.role != SessionRole::Client || !s.prediction || !s.client->ready) return;
    s.prediction->frame_starts(dt, steps);
    if (!s.leaving) return;  // else the replay was asked to end the session
    const std::function<void()> then = std::exchange(s.afterReplay, nullptr);
    s.teardown();
    if (then) then();
    flush_scripts(s);
}

int Replication::adjust_steps(int steps) {
    return s_->role == SessionRole::Client && s_->prediction ? s_->prediction->adjust_steps(steps) : steps;
}

void Replication::frame_ran(double dt) {
    if (s_->role == SessionRole::Client && s_->prediction) s_->prediction->drawn(dt);
}

void Replication::spawned(Entity e, Entity by) {
    State& s = *s_;
    if (s.match) return;
    if (s.role == SessionRole::Server)
        server_spawned(s, e, by);
    else if (s.role == SessionRole::Client && s.prediction)
        s.prediction->spawned(e, by);
}

bool Replication::predicts(Entity e) const {
    return s_->role == SessionRole::Client && s_->prediction && s_->prediction->predicts(e);
}

void Replication::scene_loaded() {
    if (s_->match && s_->match->owns_scene()) return s_->match->scene_loaded();
    if (s_->role == SessionRole::Client && s_->prediction) s_->prediction->scene_loaded();
    State& s = *s_;
    if (s.role == SessionRole::Off) return;
    if (s.role == SessionRole::Server) s.server->hits.clear();
    const bool nested = std::exchange(s.processing, true);
    if (s.role == SessionRole::Server)
        server_scene_loaded(s);
    else
        client_scene_loaded(s);
    s.processing = nested;
    if (s.leaving && !nested) s.teardown();
}

std::string rewind_refusal(Engine& engine) {
    const Replication* session = Replication::find(engine);
    if (!session || session->role() == SessionRole::Off) return {};
    return "a network session is running, and the other machines cannot be put back in time with this one. Call "
           "net.leave first.";
}

}  // namespace fa::net
