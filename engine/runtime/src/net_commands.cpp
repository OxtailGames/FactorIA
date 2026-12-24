// The net.* commands: the replication session (fa/runtime/replication.h; docs/MULTIPLAYER.md), what the engine's
// real-time connections are doing and a bad network on purpose (fa::net::NetHub, fa/platform/net/hub.h;
// docs/NETWORKING_REALTIME.md).
#include <algorithm>
#include <cmath>

#include "engine_impl.h"
#include "fa/core/crypto.h"
#include "fa/core/strings.h"
#include "fa/platform/net/hub.h"
#include "fa/platform/net/udp_transport.h"
#include "fa/runtime/replication.h"
#include "net_internal.h"

namespace fa {

namespace {

constexpr double kMaxDelayMs = 10'000;
constexpr double kMaxBandwidthKbps = 10'000'000;
constexpr double kMaxSeed = 9007199254740991.0;  // 2^53 - 1: every whole number a JSON number keeps

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

void check_args_known(const Json& a, const std::vector<std::string>& known, const char* command) {
    if (!a.is_object()) return;
    for (auto it = a.begin(); it != a.end(); ++it)
        if (std::find(known.begin(), known.end(), it.key()) == known.end())
            throw CommandError("invalid_argument",
                               std::string(command) + ": unknown argument '" + it.key() + "'. " +
                                   did_you_mean(it.key(), known),
                               "The arguments are: " + join(known, ", ") + ".");
}

// The "transport" argument: empty when absent; `not_found` when the engine has no transport of that name.
std::string transport_arg(const Json& a, const net::NetHub& hub, const char* command) {
    if (!a.is_object() || !a.contains("transport")) return {};
    const Json& v = a["transport"];
    if (!v.is_string() || v.get<std::string>().empty())
        throw CommandError("invalid_argument",
                           std::string(command) + ": transport: " + describe_json_value(v) + " is not a name.",
                           "Pass \"transport\" as one of the names net.stats lists, or leave it out for all of them.");
    const std::string name = v.get<std::string>();
    if (hub.find(name)) return name;
    const std::vector<std::string> names = hub.names();
    throw CommandError("not_found",
                       std::string(command) + ": there is no transport named '" + name + "'. " +
                           did_you_mean(name, names),
                       names.empty() ? std::string("The engine has no open connection now.")
                                     : "The transports are: " + join(names, ", ") + ".");
}

// A number argument in [0, max], 0 when absent. The schema already refuses what is out of range; this also refuses a
// NaN, which compares false with both ends and only code (not JSON text) can pass.
double number_arg(const Json& a, const char* key, double max, const char* command) {
    if (!a.is_object() || !a.contains(key)) return 0;
    const Json& v = a[key];
    const double d = v.is_number() ? v.get<double>() : 0;
    if (!v.is_number() || !(d >= 0 && d <= max))
        throw CommandError("invalid_argument",
                           std::string(command) + ": " + key + ": " + describe_json_value(v) +
                               " is not a number from 0 to " + std::to_string(static_cast<long long>(max)) + ".",
                           std::string("Pass \"") + key + "\" as a number in that range.");
    return d;
}

double rounded(double value, double steps) { return std::round(value * steps) / steps; }

Json conditions_json(const net::Conditions& c, u64 seed) {
    return Json::object({{"delayMs", c.delayMs},
                         {"jitterMs", c.jitterMs},
                         {"loss", c.loss},
                         {"duplicate", c.duplicate},
                         {"reorder", c.reorder},
                         {"bandwidthKbps", c.bandwidthKbps},
                         {"seed", seed}});
}

Json peer_json(const net::Transport& t, net::PeerId id, const net::PeerStats& s) {
    return Json::object({{"id", id},
                         {"address", s.address},
                         {"rttMs", rounded(s.rttMs, 10)},
                         {"jitterMs", rounded(s.jitterMs, 10)},
                         {"lossPercent", rounded(s.lossPercent, 10)},
                         {"bytesSent", s.bytesSent},
                         {"bytesReceived", s.bytesReceived},
                         {"packetsSent", s.packetsSent},
                         {"packetsReceived", s.packetsReceived},
                         {"packetsLost", s.packetsLost},
                         {"queuedBytes", s.queuedBytes},
                         {"inFlightBytes", s.inFlightBytes},
                         {"congestionWindowBytes", s.congestionWindowBytes},
                         {"mtu", s.mtu},
                         {"pressure", rounded(t.pressure(id), 1000)},
                         {"connectedSeconds", rounded(s.connectedSeconds, 10)}});
}

constexpr int kDefaultPort = 7777;

std::string text_arg(const Json& a, const char* key, const std::string& fallback, const char* command) {
    if (!a.is_object() || !a.contains(key)) return fallback;
    const Json& v = a[key];
    if (!v.is_string() || v.get<std::string>().empty())
        throw CommandError("invalid_argument",
                           std::string(command) + ": " + key + ": " + describe_json_value(v) + " is not a text.",
                           std::string("Pass \"") + key + "\" as a non-empty string, or leave it out.");
    return v.get<std::string>();
}

int whole_arg(const Json& a, const char* key, int fallback, int min, int max, const char* command) {
    if (!a.is_object() || !a.contains(key)) return fallback;
    const double d = number_arg(a, key, max, command);
    if (d < min || d != std::floor(d))
        throw CommandError("invalid_argument",
                           std::string(command) + ": " + key + ": " + describe_json_value(a[key]) +
                               " is not a whole number from " + std::to_string(min) + " to " + std::to_string(max) +
                               ".",
                           std::string("Pass \"") + key + "\" in that range.");
    return static_cast<int>(d);
}

net::UdpConfig udp_config(const Engine::Impl& I) {
    net::UdpConfig config;
    config.gameVersion = I.project.version.substr(0, 32);
    return config;
}

[[noreturn]] void failed(const char* command, const Error& error) {
    throw CommandError("failed", std::string(command) + ": " + error.message, error.hint);
}

// Where net.join goes. A relay room or a LAN entry (docs/NETWORKING_REALTIME.md) gets its branch here.
std::string join_target(const Json& a) {
    if (a.is_object() && a.contains("server") && a["server"].is_object())
        throw CommandError("invalid_argument",
                           "net.join: server: this version joins a server by its address, not by a relay room or a LAN "
                           "entry.",
                           "Pass the server as \"host:port\".");
    const std::string server = text_arg(a, "server", "", "net.join");
    if (server.empty())
        throw CommandError("invalid_argument", "net.join: server is missing.", "Pass \"server\" as \"host:port\".");
    return server;
}

}  // namespace

Json net::host_session(Engine& engine, const Json& a) {
    Engine::Impl& I = engine.runtime_impl();
    check_args_known(a, {"port", "address", "radius", "maxPeers", "kilobytesPerSecond", "sendRate"}, "net.host");
    const u16 port = static_cast<u16>(whole_arg(a, "port", kDefaultPort, 0, 65535, "net.host"));
    const std::string where = text_arg(a, "address", "127.0.0.1", "net.host");
    std::vector<net::Address> addresses;
    if (where == "*") {
        addresses = {net::Address::any(net::Address::Family::IPv4, port),
                     net::Address::any(net::Address::Family::IPv6, port)};
    } else {
        auto parsed = net::Address::parse(where, port);
        if (!parsed)
            throw CommandError("invalid_argument", "net.host: address: " + parsed.error().message,
                               "Pass an address of this machine, \"127.0.0.1\" or \"*\".");
        addresses = {parsed.value()};
        addresses.front().port = port;
    }
    net::ServerOptions options;
    options.radius = static_cast<float>(number_arg(a, "radius", 1'000'000, "net.host"));
    options.maxPeers = whole_arg(a, "maxPeers", options.maxPeers, 1, 256, "net.host");
    options.maxBytesPerSecond =
        static_cast<std::size_t>(whole_arg(a, "kilobytesPerSecond", 64, 1, 100'000, "net.host")) * 1024u;
    options.sendRate = whole_arg(a, "sendRate", options.sendRate, 1, 120, "net.host");
    auto identity = net::NetIdentity::generate();
    if (!identity) failed("net.host", identity.error());
    net::UdpConfig config = udp_config(I);
    config.maxConnections = options.maxPeers;
    auto transport = net::listen_udp(addresses, identity.value(), config);
    if (!transport) failed("net.host", transport.error());
    Json listening = Json::array();
    for (const net::Address& address : transport.value()->local_addresses()) listening.push_back(address.to_string());
    const auto started = net::Replication::of(engine).host(std::move(transport.value()), options);
    if (!started) failed("net.host", started.error());
    return Json::object({{"role", "server"},
                         {"addresses", std::move(listening)},
                         {"publicKey", crypto::hex_encode(identity.value().publicKey)}});
}

Json net::join_session(Engine& engine, const Json& a) {
    Engine::Impl& I = engine.runtime_impl();
    check_args_known(a, {"server", "serverKey"}, "net.join");
    const std::string server = join_target(a);
    std::optional<crypto::Ed25519PublicKey> key;
    if (const std::string hex = text_arg(a, "serverKey", "", "net.join"); !hex.empty()) {
        auto parsed = crypto::public_key_from_hex(hex);
        if (!parsed)
            throw CommandError("invalid_argument", "net.join: serverKey: " + parsed.error().message,
                               parsed.error().hint);
        key = parsed.value();
    }
    auto transport = net::connect_udp(server, key, udp_config(I));
    if (!transport) failed("net.join", transport.error());
    const auto started = net::Replication::of(engine).join(std::move(transport.value()));
    if (!started) failed("net.join", started.error());
    return Json::object({{"role", "client"}, {"server", server}});
}

namespace {

void register_session_commands(Engine& engine, Engine::Impl& I) {
    I.commands.add(
        {"net.host", "Makes this engine the server of a multiplayer session: its world is replicated to who joins.",
         "Listens on UDP. Only entities with a Networked component travel. Without `address` only this machine can "
         "connect (127.0.0.1); \"*\" listens on every address of the machine. Returns {role, addresses, publicKey}: a "
         "client given the public key accepts no other server. Example: net.host "
         "{\"port\":7777,\"address\":\"*\"}" FA_COMMAND_DETAILS
         "The server is the engine that runs the game: it simulates, and the clients are told. A new key is made each "
         "time. See docs/MULTIPLAYER.md.",
         parse_schema(R"({"type":"object","properties":{
               "port":{"type":"integer","minimum":0,"maximum":65535,"description":"UDP port; default 7777, 0 takes a free one."},
               "address":{"type":"string","description":"Address to listen on; default 127.0.0.1 (this machine only), \"*\" every address."},
               "radius":{"type":"number","minimum":0,"maximum":1000000,"description":"How far from a client's entities an entity with relevance distance still travels; 0 (default) is no limit, or the camera load radius of a streamed world."},
               "maxPeers":{"type":"integer","minimum":1,"maximum":256,"description":"Clients at once; default 32."},
               "kilobytesPerSecond":{"type":"integer","minimum":1,"maximum":100000,"description":"State sent to each client at most; default 64."},
               "sendRate":{"type":"integer","minimum":1,"maximum":120,"description":"State packets per second at most; default 30."}}})"),
         false, "net"},
        [&engine](const Json& a) { return net::host_session(engine, a); });

    I.commands.add(
        {"net.join", "Joins a multiplayer session: loads the server's scene and follows its world.",
         "Returns {role, server} at once: the connection is made while the game steps, and net.info says when this "
         "client has `joined`. Example: net.join {\"server\":\"192.168.1.20:7777\"}" FA_COMMAND_DETAILS
         "Both ends need the same game version, scene and components, or the server refuses and says what differs. "
         "See docs/MULTIPLAYER.md.",
         parse_schema(R"({"type":"object","required":["server"],"properties":{
               "server":{"type":"string","description":"\"host:port\", \"1.2.3.4:port\" or \"[::1]:port\"."},
               "serverKey":{"type":"string","description":"The publicKey net.host returned (64 hex digits): accept only that server."}}})"),
         false, "net"},
        [&engine](const Json& a) { return net::join_session(engine, a); });

    I.commands.add({"net.leave", "Ends the multiplayer session of this engine, as server or client.",
                    "Returns {left}: false when no session was running. A server's clients are disconnected. Example: "
                    "net.leave {}",
                    parse_schema(R"({"type":"object","properties":{}})"), false, "net"},
                   [&engine](const Json& a) {
                       check_args_known(a, {}, "net.leave");
                       net::Replication* session = net::Replication::find(engine);
                       const bool running = session && session->role() != net::SessionRole::Off;
                       if (running) session->leave();
                       return Json::object({{"left", running}});
                   });

    I.commands.add(
        {"net.info", "The multiplayer session: peers, replicated entities and the bytes each one and each field costs.",
         "Returns {role: \"off\"} without a session, with `disconnected` (why) when the last one ended "
         "without net.leave: refused, or the connection lost. A server: {role, tick, peers: [{id, joined, team, "
         "entities, "
         "stateBytes, worldBytes, resentFields, refusedCalls, violations, ackMs}], entities: [{netId, id, owner, "
         "bytes, "
         "fields: [{field, bytes}]}]}. A client: {role, tick, joined, peer, stateBytes, worldBytes, bufferedBytes, "
         "rttMs, "
         "delayTicks, entities: [{netId, id, owner, relevant, bytes}]}. Example: net.info {}" FA_COMMAND_DETAILS
         "Bytes are the bits of values sent since the session started, rounded up. rttMs and ackMs are measurements, "
         "not part of the deterministic simulation. bufferedBytes is about the memory of the values received and not "
         "shown yet. See docs/MULTIPLAYER.md.",
         parse_schema(R"({"type":"object","properties":{}})"), true, "net"},
        [&engine](const Json& a) {
            check_args_known(a, {}, "net.info");
            const net::Replication* session = net::Replication::find(engine);
            Json info = session ? session->info() : Json::object({{"role", "off"}});
            if (Json narrowed = engine.runtime_impl().scripts.net_narrowed(); !narrowed.empty())
                info["narrowed"] = std::move(narrowed);
            return info;
        });

    I.commands.add(
        {"net.call", "Calls another machine of the session as a script's net.call does.",
         "Runs the call `name`, declared by `static calls` of the entity's behaviour or by net.on, with the checks a "
         "script gets: an unknown name, or one this machine may not call, fails. With no session, or for a call to the "
         "server made on the server, the handler runs at once. Returns {sent: true}; what the handler does is its own. "
         "Example: net.call {\"name\":\"fire\",\"entity\":\"player\",\"args\":{\"power\":3}}" FA_COMMAND_DETAILS
         "See docs/MULTIPLAYER.md.",
         parse_schema(R"({"type":"object","required":["name"],"properties":{
               "name":{"type":"string","description":"The call's name."},
               "args":{"description":"What the handler gets, any JSON."},
               "to":{"description":"\"server\" (default), \"owner\" (whoever owns the entity), \"all\" or the number of a peer."},
               "entity":{"type":"string","description":"The entity the call is about (id or name)."},
               "reliable":{"type":"boolean","description":"Arrives once and in order (default as the call declares)."}}})"),
         false, "net"},
        [&engine](const Json& a) {
            check_args_known(a, {"name", "args", "to", "entity", "reliable"}, "net.call");
            const auto done = engine.runtime_impl().scripts.net_command_call(a);
            if (!done) failed("net.call", done.error());
            return Json::object({{"sent", true}});
        });

    I.commands.add(
        {"net.set_owner", "Gives a replicated entity to a peer of the session (server only).",
         "The entity needs a Networked component. 0 gives it back to the server. Returns {entity, owner}. Example: "
         "net.set_owner {\"entity\":\"player-2\",\"peer\":2}",
         parse_schema(R"({"type":"object","required":["entity","peer"],"properties":{
               "entity":{"type":"string","description":"The entity (id or name)."},
               "peer":{"type":"integer","minimum":0,"description":"A peer of net.info, or 0 for the server."}}})"),
         false, "net"},
        [&engine, &I](const Json& a) {
            check_args_known(a, {"entity", "peer"}, "net.set_owner");
            const std::string name = text_arg(a, "entity", "", "net.set_owner");
            const Entity e = I.world.find(name);
            if (e == kNullEntity)
                throw CommandError("not_found", "net.set_owner: there is no entity '" + name + "'.",
                                   "Use scene.list_entities to see valid ids.");
            const int peer = whole_arg(a, "peer", 0, 0, 1'000'000, "net.set_owner");
            const auto done = engine.net_request("set_owner", Json::object({{"peer", peer}}), e);
            if (!done) failed("net.set_owner", done.error());
            return Json::object({{"entity", I.world.id_of(e)}, {"owner", peer}});
        });
}

}  // namespace

void register_net_commands(Engine& engine, Engine::Impl& I) {
    register_session_commands(engine, I);
    I.commands.add(
        {"net.stats", "The engine's real-time connections: who is connected, round trip, loss, bytes, send queue.",
         "Returns {transports: [{name, kind, simulated, peers: [{id, address, rttMs, jitterMs, lossPercent, "
         "bytesSent, bytesReceived, packetsSent, packetsReceived, packetsLost, queuedBytes, inFlightBytes, "
         "congestionWindowBytes, mtu, pressure, connectedSeconds}]}]}. `pressure` is how full a send queue is, 0..1. "
         "A number a transport does not measure is 0. `simulated` is what net.simulate set. An empty list means the "
         "game has no connection open. Example: net.stats {}" FA_COMMAND_DETAILS
         "The numbers are measurements of the machine's clock: they are not part of the deterministic simulation, "
         "game.state or replays. See docs/NETWORKING_REALTIME.md.",
         parse_schema(R"({"type":"object","properties":{
               "transport":{"type":"string","description":"Only this transport (its name); without it, all."}}})"),
         true, "net"},
        [&I](const Json& a) {
            check_args_known(a, {"transport"}, "net.stats");
            const std::string only = transport_arg(a, I.netHub, "net.stats");
            Json list = Json::array();
            for (const std::string& name : I.netHub.names()) {
                if (!only.empty() && name != only) continue;
                const net::Transport& t = *I.netHub.find(name);
                Json peers = Json::array();
                for (const net::PeerId id : t.peers())
                    if (const auto s = t.stats(id)) peers.push_back(peer_json(t, id, *s));
                list.push_back(
                    Json::object({{"name", name},
                                  {"kind", std::string(t.kind())},
                                  {"simulated", conditions_json(I.netHub.conditions(name), I.netHub.seed(name))},
                                  {"peers", std::move(peers)}}));
            }
            return Json::object({{"transports", std::move(list)}});
        });

    I.commands.add(
        {"net.simulate",
         "Makes the engine's real-time network bad on purpose: delay, jitter, loss, duplicates, reorder, bandwidth.",
         "The conditions are replaced by the ones passed (what is left out is 0, so {} ends the simulation). Delays "
         "are "
         "one way and apply to what this engine sends and receives, so the round trip grows by twice delayMs; loss, "
         "duplicate and reorder are chances from 0 to 1, drawn from `seed`. Without `transport` it applies to every "
         "connection, those opened later too. Returns {simulated, transports: [names]}. Example: net.simulate "
         "{\"delayMs\":60,\"jitterMs\":15,\"loss\":0.05}" FA_COMMAND_DETAILS
         "Over UDP the datagrams are lost and delayed under the protocol, which resends, measures and slows down as it "
         "would on a real network. Over a transport in memory, whole messages are: a lost reliable message arrives "
         "late. Simulate one end: both ends of a connection add up. See docs/NETWORKING_REALTIME.md.",
         parse_schema(R"({"type":"object","properties":{
               "delayMs":{"type":"number","minimum":0,"maximum":10000,"description":"One-way delay in milliseconds."},
               "jitterMs":{"type":"number","minimum":0,"maximum":10000,"description":"The delay varies by up to this many milliseconds either way."},
               "loss":{"type":"number","minimum":0,"maximum":1,"description":"Chance that a datagram is lost, 0..1."},
               "duplicate":{"type":"number","minimum":0,"maximum":1,"description":"Chance that it arrives twice, 0..1."},
               "reorder":{"type":"number","minimum":0,"maximum":1,"description":"Chance that it is held back behind later ones, 0..1."},
               "bandwidthKbps":{"type":"number","minimum":0,"maximum":10000000,"description":"Kilobits per second in each direction; 0 is unlimited."},
               "seed":{"type":"integer","minimum":0,"description":"The same seed loses and delays the same way. Default 0."},
               "transport":{"type":"string","description":"Only this transport (its name in net.stats); without it, all and later ones."}}})"),
         false, "net"},
        [&I](const Json& a) {
            check_args_known(
                a, {"delayMs", "jitterMs", "loss", "duplicate", "reorder", "bandwidthKbps", "seed", "transport"},
                "net.simulate");
            net::Conditions c;
            c.delayMs = number_arg(a, "delayMs", kMaxDelayMs, "net.simulate");
            c.jitterMs = number_arg(a, "jitterMs", kMaxDelayMs, "net.simulate");
            c.loss = number_arg(a, "loss", 1, "net.simulate");
            c.duplicate = number_arg(a, "duplicate", 1, "net.simulate");
            c.reorder = number_arg(a, "reorder", 1, "net.simulate");
            c.bandwidthKbps = number_arg(a, "bandwidthKbps", kMaxBandwidthKbps, "net.simulate");
            const double seed = number_arg(a, "seed", kMaxSeed, "net.simulate");
            if (seed != std::floor(seed))
                throw CommandError("invalid_argument",
                                   "net.simulate: seed: " + describe_json_value(a["seed"]) + " is not a whole number.",
                                   "Pass \"seed\" as a whole number, 0 or more.");
            const std::string only = transport_arg(a, I.netHub, "net.simulate");
            I.netHub.simulate(c, static_cast<u64>(seed), only);
            const std::vector<std::string> names = only.empty() ? I.netHub.names() : std::vector<std::string>{only};
            return Json::object({{"simulated", conditions_json(c, static_cast<u64>(seed))}, {"transports", names}});
        });
}

}  // namespace fa
