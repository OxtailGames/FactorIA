// The multiplayer session as scripts see it (`net`, docs/MULTIPLAYER.md): what they ask of it, the calls they declare
// and what they are told. The other half is engine/script/src/script_net.cpp and the `net` object of the prelude.
#include <cmath>

#include "fa/runtime/net_play.h"
#include "net_internal.h"
#include "net_lobby.h"

namespace fa::net {

namespace {

void queue_call(Replication::State& s, const RemoteCall& call) {
    s.scriptEvents.push_back(
        Json::object({{"k", "call"},
                      {"name", call.name},
                      {"args", call.args},
                      {"from", call.from},
                      {"entity", call.entity == kNullEntity ? Json(nullptr) : Json(call.entity.bits())}}));
}

std::string_view event_name(NetEvent::Type type) {
    switch (type) {
        case NetEvent::Type::Joined: return "joined";
        case NetEvent::Type::Left: return "left";
        case NetEvent::Type::Reconnecting: return "reconnecting";
        case NetEvent::Type::Reconnected: return "reconnected";
        case NetEvent::Type::Host: return "host";
        case NetEvent::Type::Spawned: return "spawned";
        case NetEvent::Type::Despawned: return "despawned";
        case NetEvent::Type::Irrelevant: return "irrelevant";
        case NetEvent::Type::Owner: return "owner";
        case NetEvent::Type::Disconnected: return "disconnected";
        case NetEvent::Type::Room: return "room";
        case NetEvent::Type::Start: return "start";
        case NetEvent::Type::Command: return "command";
        case NetEvent::Type::Desync: return "desync";
        case NetEvent::Type::Lagging: return "lagging";
    }
    return "";
}

}  // namespace

void attach_scripts(Replication::State& s) {
    s.listeners.emplace_back([&s](const NetEvent& event) {
        const bool here = event.entity != kNullEntity && s.world().alive(event.entity);
        s.scriptEvents.push_back(
            Json::object({{"k", "event"},
                          {"type", std::string(event_name(event.type))},
                          {"peer", event.peer},
                          {"entity", event.entity == kNullEntity ? Json(nullptr) : Json(event.entity.bits())},
                          {"id", here ? s.world().id_of(event.entity) : std::string()},
                          {"text", event.text},
                          {"data", event.data}}));
        if (event.type == NetEvent::Type::Host) {
            s.scriptEvents.back()["local"] = s.role == SessionRole::Server;  // whether the server is this machine now
            s.scriptEvents.back()["previous"] = event.previous;
        }
    });
}

bool script_call(Replication::State& s, std::string_view name, Entity e, CallEntry& out) {
    const Json spec = s.game.scripts.net_call_spec(name, e);
    if (!spec.is_object()) return false;
    const std::string from = spec.value("from", std::string("server"));
    out.spec.permission = from == "any"     ? CallPermission::Any
                          : from == "owner" ? CallPermission::Owner
                                            : CallPermission::Server;
    out.spec.perSecond = spec.value("perSecond", 20.0);
    out.spec.maxBytes = static_cast<std::size_t>(spec.value("maxBytes", 8192.0));
    out.handler = [&s](const RemoteCall& call) { queue_call(s, call); };
    out.replayed = true;
    return true;
}

CallEntry script_sink(Replication::State& s) {
    CallSpec spec;
    spec.maxBytes = kMaxCallBytes;
    return {spec, [&s](const RemoteCall& call) { queue_call(s, call); }, true};
}

void flush_scripts(Replication::State& s) {
    if (s.scriptEvents.empty() && s.scriptChanged.empty()) return;
    Json list = std::exchange(s.scriptEvents, Json::array());
    for (auto& [entity, fields] : s.scriptChanged)
        list.push_back(Json::object({{"k", "replicated"}, {"entity", entity}, {"fields", fields}}));
    s.scriptChanged.clear();
    s.game.scripts.deliver_net(std::move(list));
}

}  // namespace fa::net

namespace fa {

namespace {

// The session, when one is running.
net::Replication* running(const Engine& engine) {
    net::Replication* session = net::Replication::find(const_cast<Engine&>(engine));
    // A recorded match that is played has no session, and its scripts ask the same things.
    return session && (session->role() != net::SessionRole::Off || session->match_running()) ? session : nullptr;
}

// A peer or team number of a script's argument.
Result<std::int32_t> number_of(const Json& args, const char* key) {
    const auto it = args.find(key);
    const double d = it != args.end() && it->is_number() ? it->get<double>() : -1.0;
    if (!(d >= 0 && d <= 0x7fffffff && d == std::floor(d)))
        return Error{std::string(key) + " is a whole number of 0 or more", "See net.peers for the peers."};
    return static_cast<std::int32_t>(d);
}

Result<DVec3> point_of(const Json& point) {
    double v[3] = {0, 0, 0};
    const bool list = point.is_array() && (point.size() == 2 || point.size() == 3);
    const bool object = point.is_object() && point.contains("x") && point.contains("y");
    if (list || object) {
        const char* const keys[3] = {"x", "y", "z"};
        bool ok = true;
        for (std::size_t i = 0; i < 3; ++i) {
            if (list ? i >= point.size() : !point.contains(keys[i])) continue;
            const Json& n = list ? point[i] : point[keys[i]];
            ok = ok && n.is_number();
            if (ok) v[i] = n.get<double>();
        }
        if (ok) return DVec3{v[0], v[1], v[2]};
    }
    return Error{"the point is [x, y], [x, y, z] or {x, y, z}", "Pass a position of the world."};
}

Result<void> call_from(Engine& engine, const Json& args, Entity e) {
    net::Replication* session = running(engine);
    if (!session) return Error{"no session is running", "Call net.host or net.join first."};
    const std::string name = args.value("name", std::string());
    const Json to = args.contains("to") ? args["to"] : Json("server");
    net::CallTarget target = net::CallTarget::Server;
    std::uint32_t peer = 0;
    if (to.is_number()) {
        const auto n = number_of(args, "to");
        if (!n) return n.error();
        target = net::CallTarget::Peer;
        peer = static_cast<std::uint32_t>(n.value());
    } else if (to == "owner") {
        target = net::CallTarget::Owner;
    } else if (to == "all") {
        target = net::CallTarget::All;
    }
    if (session->role() == net::SessionRole::Client && e != kNullEntity && !engine.world().has<Networked>(e))
        return Error{"the entity has no Networked component, so the server cannot tell which one is meant",
                     "Add Networked to it, or pass what says which one in the arguments."};
    const auto data = args.find("args");
    return session->call(name, data != args.end() ? *data : Json(nullptr), target, peer, e,
                         args.value("reliable", true));
}

}  // namespace

ScriptNetRole Engine::net_role() const {
    const net::Replication* session = running(*this);
    if (!session) return ScriptNetRole::Off;
    // In a rollback or lockstep match every machine runs the game, as a server does.
    if (session->match_running()) return ScriptNetRole::Server;
    return session->role() == net::SessionRole::Client ? ScriptNetRole::Client : ScriptNetRole::Server;
}

bool Engine::routes_input() const { return impl_->netSession && impl_->netSession->routes_input(); }

Input* Engine::input_after_await() {
    return routes_input() ? impl_->netSession->input_after_await(impl_->input) : nullptr;
}

Input& Engine::input_for(Entity e) {
    return routes_input() ? impl_->netSession->input_for(e, impl_->input) : impl_->input;
}

bool Engine::net_predicts(Entity e) const {
    const net::Replication* session = running(*this);
    return session && session->predicts(e);
}

void Engine::query_begin(Entity by) {
    if (impl_->netSession) impl_->netSession->past_begin(by);
}

void Engine::query_end() {
    if (impl_->netSession) impl_->netSession->past_end();
}

void Engine::script_spawned(Entity e, Entity by) {
    if (impl_->netSession) impl_->netSession->spawned(e, by);
}

bool Engine::net_owns(Entity e) const {
    const net::Replication* session = running(*this);
    if (!session || session->match_running()) return true;
    const World& w = const_cast<Engine&>(*this).world();
    const Networked* n = w.alive(e) ? w.get<Networked>(e) : nullptr;
    if (!n) return true;
    // A server that took another host's place also has what it owned as a client.
    if (session->role() == net::SessionRole::Server)
        return n->owner == 0 || n->owner == static_cast<std::int32_t>(session->local_peer());
    return session->local_peer() != 0 && n->owner == static_cast<std::int32_t>(session->local_peer());
}

bool Engine::net_replaces(Entity e, std::string_view component, std::string_view field) const {
    if (net_role() != ScriptNetRole::Client) return false;
    const World& w = const_cast<Engine&>(*this).world();
    const Networked* n = w.alive(e) ? w.get<Networked>(e) : nullptr;
    if (!n || !n->remote) return false;  // a predicted entity is this machine's until the server disagrees
    if (!n->fields.is_array() || n->fields.empty())
        return component == "Transform" && (field == "position" || field == "rotation");
    for (const Json& entry : n->fields) {
        if (!entry.is_string()) continue;
        std::string_view name = entry.get_ref<const std::string&>();
        if (name == component) return true;
        if (!name.starts_with(component) || name.size() <= component.size() || name[component.size()] != '.') continue;
        name.remove_prefix(component.size() + 1);
        if (name == "*" || name == field) return true;
    }
    return false;
}

Json Engine::net_status() const {
    const net::Replication* session = running(*this);
    Json status = ScriptHost::net_status();
    status["dedicated"] = impl_->cfg.dedicatedServer;
    if (!session) return status;
    const bool server = session->role() == net::SessionRole::Server || session->match_running();
    status["localPeer"] = session->local_peer();
    status["peers"] = session->peers();
    status["joined"] = server || session->joined();
    return status;
}

Result<Json> Engine::net_request(std::string_view op, const Json& args, Entity e) {
    try {
        if (op == "host") return net::host_session(*this, args);
        if (op == "join") return net::join_session(*this, args);
        if (op == "discover") return net::discover_session(*this, args);
        if (op == "test") return net::net_play_test(*this, args);
        if (op == "lobby") {
            // {method, id?, args}: the answer comes later as the reply `id`; "info" answers now.
            const std::string method = args.value("method", std::string());
            net::LobbyClient& lobby = net::LobbyClient::of(*this);
            if (method == "info") return lobby.info();
            const auto sent = lobby.request_for_script(method, args.contains("args") ? args["args"] : Json(nullptr),
                                                       args.value("id", std::uint64_t{0}));
            if (!sent) return sent.error();
            return Json(nullptr);
        }
    } catch (const CommandError& error) {
        return Error{error.what(), error.hint};
    }
    net::Replication* session = running(*this);
    const auto ok = [](const Result<void>& r) -> Result<Json> {
        if (!r) return r.error();
        return Json(nullptr);
    };
    if (op == "leave") {
        const bool forAll = args.is_object() && args.contains("end") && args["end"] == true;
        if (session) session->leave(forAll ? "the host ended the match" : "left", forAll);
        return Json::object({{"left", session != nullptr}});
    }
    if (op == "info") {
        const net::Replication* any = net::Replication::find(*this);
        return any ? any->info() : Json::object({{"role", "off"}});
    }
    if (op == "call") return ok(call_from(*this, args, e));
    if (op == "command") {
        const bool named = args.contains("name") && args["name"].is_string();
        return ok(net::Replication::of(*this).command(named ? args["name"].get<std::string>() : std::string(),
                                                      args.contains("args") ? args["args"] : Json(nullptr)));
    }
    if (op == "set_owner") {
        const auto peer = number_of(args, "peer");
        if (!peer) return peer.error();
        if (session) return ok(session->set_owner(e, static_cast<std::uint32_t>(peer.value())));
        if (peer.value() != 0) return Error{"there is no session, so there is no peer", "Call net.host first."};
        return Json(nullptr);  // the server's own, which it is
    }
    if (op == "set_team") {
        const auto peer = number_of(args, "peer");
        const auto team = number_of(args, "team");
        if (!peer) return peer.error();
        if (!team) return team.error();
        if (session) return ok(session->set_team(static_cast<std::uint32_t>(peer.value()), team.value()));
        return Json(nullptr);
    }
    if (op == "set_view") {
        const auto point = point_of(args.contains("point") ? args["point"] : Json(nullptr));
        if (!point) return point.error();
        if (session) session->set_view(point.value());
        return Json(nullptr);
    }
    return Error{"there is no network request '" + std::string(op) + "'", ""};
}

}  // namespace fa
