// A replication session: its links, its events and its remote calls (fa/runtime/replication.h).
#include "net_internal.h"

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
    for (std::size_t i = 0; i < listeners.size(); ++i) listeners[i](event);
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
    leaving = false;
    if (role == SessionRole::Client) client_release(*this);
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
    if (!entry.handler) return;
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

Result<void> Replication::host(std::unique_ptr<Transport> transport, const ServerOptions& options) {
    State& s = *s_;
    if (s.role == SessionRole::Client)
        return Error{"this engine is a client of a session", "Call net.leave first, then host."};
    if (s.role == SessionRole::Server) {
        const ServerOptions& first = s.server->hosted;
        if (options.radius != first.radius || options.maxPeers != first.maxPeers ||
            options.maxBytesPerSecond != first.maxBytesPerSecond || options.sendRate != first.sendRate ||
            options.reconnectSeconds != first.reconnectSeconds)
            return Error{"this session already has other options (radius, maxPeers, bytes or sends a second, "
                         "reconnectSeconds)",
                         "Listen with the same options, or call net.leave first and host again."};
    }
    if (auto added = s.add_link(std::move(transport)); !added) return added.error();
    if (s.role == SessionRole::Off) {
        s.server = std::make_unique<ServerState>();
        s.server->options = s.server->hosted = options;
        s.server->options.reconnectSeconds = std::clamp(options.reconnectSeconds, 0, kMaxReconnectSeconds);
        s.server->nextNetId = static_cast<std::uint32_t>(s.game.netRoster.ids.size()) + 1;
        s.role = SessionRole::Server;
        s.lastDisconnect.clear();
    }
    return {};
}

Result<void> Replication::join(std::unique_ptr<Transport> transport, TransportFactory again) {
    State& s = *s_;
    if (s.role != SessionRole::Off)
        return Error{"a session is already running on this engine", "Call net.leave first, then join."};
    if (auto added = s.add_link(std::move(transport)); !added) return added.error();
    // What the last session still has to tell the scripts is no answer to this join (a leave and a join in one frame).
    for (Json& event : s.scriptEvents) event["stale"] = true;
    s.again = std::move(again);
    s.client = std::make_unique<ClientState>();
    s.role = SessionRole::Client;
    s.lastDisconnect.clear();
    return {};
}

void Replication::leave(std::string_view reason) {
    State& s = *s_;
    if (s.role == SessionRole::Off) return;
    s.leaveReason = std::string(reason);
    if (s.processing)
        s.leaving = true;  // the links are being read: they go when that ends
    else
        s.teardown();
}

bool Replication::joined() const { return s_->client && s_->client->joined; }

std::uint32_t Replication::local_peer() const { return s_->client ? s_->client->localPeer : 0; }

std::vector<std::uint32_t> Replication::peers() const {
    std::vector<std::uint32_t> out;
    if (s_->server)
        for (const auto& [id, peer] : s_->server->peers)
            if (peer.hello && !peer.closing) out.push_back(id);
    return out;
}

Result<void> Replication::set_owner(Entity e, std::uint32_t peer) {
    State& s = *s_;
    if (s.role == SessionRole::Client)
        return Error{"only the server gives entities away", "Ask the server with a remote call."};
    Networked* n = s.world().alive(e) ? s.world().get<Networked>(e) : nullptr;
    if (!n) return Error{"the entity has no Networked component", "Add Networked to it (or to its prefab)."};
    if (peer != 0 && !(s.server && (s.server->peers.count(peer) || s.server->away.count(peer))))
        return Error{"there is no peer " + std::to_string(peer), "Replication::peers() lists them; 0 is the server."};
    if (n->owner == static_cast<std::int32_t>(peer)) return {};
    n->owner = static_cast<std::int32_t>(peer);
    s.emit({NetEvent::Type::Owner, peer, e, n->netId, {}});
    return {};
}

Result<void> Replication::set_team(std::uint32_t peer, std::int32_t team) {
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
    if (s.role == SessionRole::Off) return Error{"no session is running", "Call net.host or net.join first."};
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
        if (n->owner == 0) {
            if (entry) s.run_call(*entry, callName, args, 0, entity);
            return {};
        }
        peer = static_cast<std::uint32_t>(n->owner);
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
        return out;
    }
    if (s.role == SessionRole::Client) return client_info(s);
    Json off = Json::object({{"role", "off"}});
    if (!s.lastDisconnect.empty()) off["disconnected"] = s.lastDisconnect;
    return off;
}

void Replication::receive() {
    State& s = *s_;
    ways_update(s);
    if (s.role == SessionRole::Off) return flush_scripts(s);  // what a session that has just ended still has to say
    s.processing = true;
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
    if (s_->role != SessionRole::Client) return;
    ++s_->tick;
    s_->processing = true;
    client_apply(*s_);
    s_->processing = false;
    if (s_->leaving) s_->teardown();
    flush_scripts(*s_);
}

void Replication::after_step() {
    if (s_->role != SessionRole::Server) return;
    ++s_->tick;
    s_->processing = true;
    server_tick(*s_);
    s_->processing = false;
    if (s_->leaving) s_->teardown();
    flush_scripts(*s_);
}

void Replication::scene_loaded() {
    State& s = *s_;
    if (s.role == SessionRole::Off) return;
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
