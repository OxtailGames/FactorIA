// `net.serve_relay`: the relay of relay_server.h on a thread of this process (`factoria relay` keeps it in the
// foreground). docs/NETWORKING_REALTIME.md.
#include <algorithm>
#include <atomic>
#include <chrono>
#include <cstdlib>
#include <mutex>
#include <thread>

#include "fa/core/capability.h"
#include "fa/core/command.h"
#include "fa/core/crypto.h"
#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/platform/net/udp_transport.h"
#include "fa/platform/net/websocket_transport.h"
#include "fa/tooling/relay_server.h"
#include "util.h"

namespace fa {

namespace {

constexpr std::size_t kShortToken = 16;
constexpr std::size_t kMaxTokenBytes = 1024;

struct Service {
    std::mutex lifecycle;  // start and stop
    std::mutex mutex;      // counts
    std::thread thread;
    std::atomic<bool> stopping{false};
    Json status = Json::object({{"running", false}});
    RelayCounts counts;

    void stop() {
        const std::lock_guard<std::mutex> lock(lifecycle);
        stop_locked();
    }
    void stop_locked() {
        stopping = true;
        if (thread.joinable()) thread.join();
        const std::lock_guard<std::mutex> lock(mutex);
        status = Json::object({{"running", false}});
    }
    Json report() {
        const std::lock_guard<std::mutex> lock(mutex);
        Json out = status;
        if (out.value("running", false)) {
            out["rooms"] = counts.rooms;
            out["peers"] = counts.peers;
            out["forwardedBytes"] = counts.forwardedBytes;
            out["droppedOverLimit"] = counts.droppedOverLimit;
            out["refused"] = counts.refused;
            if (out.value("lobbies", false)) {
                out["lobbyCount"] = counts.lobbies;
                out["lobbyPlayers"] = counts.lobbyPlayers;
            }
        }
        return out;
    }
};

Service& service() {
    static Service* s = new Service();  // never destroyed: its thread must not outlive static destruction
    return *s;
}

std::string read_token(const Json& args) {
    const std::string env = tooling_detail::arg_string(args, "tokenEnv", false);
    const std::string file = tooling_detail::arg_string(args, "tokenFile", false);
    if (!env.empty() && !file.empty())
        throw CommandError("invalid_argument", "/tokenEnv and /tokenFile both given: the relay has one token.",
                           "pass one of them");
    std::string token;
    if (!env.empty()) {
        const char* value = std::getenv(env.c_str());
        token = value ? value : "";
        if (token.empty())
            throw CommandError("invalid_argument", "/tokenEnv: the environment variable " + env + " is not set.",
                               "set it to the relay's secret, or leave tokenEnv out to let anyone make rooms");
    } else if (!file.empty()) {
        auto text = fs::read_text(file);
        if (!text.ok())
            throw CommandError("invalid_argument", "/tokenFile: " + text.error().message, "give a file with the token");
        token = text->substr(0, text->find_first_of("\r\n"));
        if (token.empty())
            throw CommandError("invalid_argument", "/tokenFile: " + file + " has no token on its first line.",
                               "write the secret on the first line");
    }
    if (token.size() > kMaxTokenBytes)
        throw CommandError("invalid_argument", "The relay's token is longer than 1024 bytes.", "use a shorter secret");
    return token;
}

int whole(const Json& args, const char* key, int def, int low, int high) {
    return int(std::clamp<long>(tooling_detail::arg_int(args, key, def), low, high));
}

std::vector<std::string> strings_of(const Json& args, const char* key) {
    std::vector<std::string> out;
    if (const auto it = args.find(key); it != args.end() && it->is_array())
        for (const Json& v : *it)
            if (v.is_string()) out.push_back(v.get<std::string>());
    return out;
}

Json start(const Json& args) {
    std::string host = tooling_detail::arg_string(args, "host", false, "127.0.0.1");
    if (host.empty() || host == "localhost") host = "127.0.0.1";
    std::vector<net::Address> binds;
    if (host == "*") {
        binds = {net::Address::any(net::Address::Family::IPv4, 0), net::Address::any(net::Address::Family::IPv6, 0)};
    } else {
        const bool v6 = host.find(':') != std::string::npos && host.front() != '[';
        auto parsed = net::Address::parse(v6 ? "[" + host + "]" : host);
        if (!parsed.ok())
            throw CommandError("invalid_argument", "/host: '" + host + "' is not an IP address.",
                               "use 127.0.0.1, ::1, 0.0.0.0, ::, an address of this computer, or * for all of them");
        binds = {*parsed};
        binds.front().port = 0;
    }
    const bool local = std::all_of(binds.begin(), binds.end(), [](const net::Address& a) { return a.is_loopback(); });
    if (!local)
        require_capability(Capability::Publish, "net.serve_relay",
                           "`host` \"" + host + "\" (serving the relay to the network)");

    RelayConfig config;
    config.maxRooms = whole(args, "maxRooms", config.maxRooms, 1, 100000);
    config.maxPeersPerRoom = whole(args, "maxPeersPerRoom", config.maxPeersPerRoom, 1, 32);
    config.maxConnectionsPerAddress =
        whole(args, "maxConnectionsPerAddress", config.maxConnectionsPerAddress, 1, 10000);
    config.maxBytesPerSecondPerRoom = u64(whole(args, "maxKilobytesPerSecondPerRoom", 1024, 1, 1 << 20)) * 1024u;
    config.idleSeconds = whole(args, "idleSeconds", 30, 5, 3600);
    config.lobbies = tooling_detail::arg_bool(args, "lobbies", false);
    config.maxLobbies = whole(args, "maxLobbies", config.maxLobbies, 1, 100000);
    config.token = read_token(args);
    std::vector<std::string> warnings;
    const bool tokenRequired = !config.token.empty();
    if (tokenRequired && config.token.size() < kShortToken)
        warnings.push_back("The token is shorter than 16 characters: someone who records a room being made can guess "
                           "it. Use a long random one.");
    if (!local && !tokenRequired)
        warnings.push_back("No token: anyone who reaches this relay can make rooms and use its bandwidth "
                           "(tokenEnv or tokenFile).");

    net::WebSocketServerOptions web;
    web.origins = strings_of(args, "origins");
    web.maxConnectionsPerAddress = std::size_t(config.maxConnectionsPerAddress);
    web.maxConnections =
        std::size_t(std::min(config.maxRooms * (config.maxPeersPerRoom + 1) + (config.lobbies ? 1024 : 0), 4096));
    web.unclaimedSeconds = 15;  // a web page that is in no room does not hold one of those
    for (const std::string& text : strings_of(args, "trustedProxies")) {
        auto proxy = net::Address::parse(text.find(':') != std::string::npos ? "[" + text + "]" : text);
        if (!proxy.ok())
            throw CommandError("invalid_argument", "/trustedProxies: '" + text + "' is not an IP address.",
                               "give the address the TLS terminator connects from");
        web.trustedProxies.push_back(*proxy);
    }
    // A relay only this computer reaches is one behind a TLS terminator here: the client is the one it forwards.
    if (local && !args.contains("trustedProxies"))
        web.trustedProxies = {net::Address::loopback(net::Address::Family::IPv4, 0),
                              net::Address::loopback(net::Address::Family::IPv6, 0)};
    const bool withWeb = tooling_detail::arg_bool(args, "web", true);
    if (withWeb && !local && web.origins.empty())
        warnings.push_back("No origins: web pages of other sites are refused. Pass origins with the address your web "
                           "build is served from.");

    Service& s = service();
    const std::lock_guard<std::mutex> lock(s.lifecycle);
    s.stop_locked();
    std::vector<std::unique_ptr<net::DatagramSocket>> entrances;
    u16 port = u16(whole(args, "port", 0, 0, 65535));
    u16 webPort = u16(whole(args, "webPort", 0, 0, 65535));
    std::vector<std::unique_ptr<net::StreamListener>> listeners;
    for (net::Address a : binds) {
        a.port = port;
        auto udp = net::UdpSocket::open(a);
        if (!udp.ok()) throw CommandError("failed", udp.error().message, udp.error().hint);
        port = (*udp)->local_address().port;
        entrances.push_back(std::move(*udp));
        if (!withWeb) continue;
        a.port = webPort;
        auto listener = net::listen_tcp(a);
        if (!listener.ok()) throw CommandError("failed", listener.error().message, listener.error().hint);
        webPort = (*listener)->local_address().port;
        listeners.push_back(std::move(*listener));
    }
    if (withWeb) {
        auto socket = net::websocket_server_socket(std::move(listeners), web);
        if (!socket.ok()) throw CommandError("failed", socket.error().message, socket.error().hint);
        entrances.push_back(std::move(*socket));
    }
    auto made = RelayServer::make(config, std::move(entrances));
    crypto::secure_zero(config.token.data(), config.token.size());
    if (!made.ok()) throw CommandError("failed", made.error().message, made.error().hint);

    Json status = Json::object({{"running", true}, {"host", host}, {"port", port}});
    if (withWeb) status["webPort"] = webPort;
    status["lobbies"] = config.lobbies;
    status["tokenRequired"] = tokenRequired;
    status["warnings"] = warnings;
    {
        const std::lock_guard<std::mutex> inside(s.mutex);
        s.status = status;
        s.counts = {};
    }
    s.stopping = false;
    s.thread = std::thread([&s, relay = std::move(*made)] {
        while (!s.stopping) {
            const std::size_t arrived = relay->update(net::clock_us());
            const RelayCounts counts = relay->counts();
            {
                const std::lock_guard<std::mutex> inside(s.mutex);
                s.counts = counts;
            }
            // Short while somebody is there: a sleeping relay is latency in every room.
            if (arrived == 0) std::this_thread::sleep_for(std::chrono::milliseconds(counts.rooms == 0 ? 10 : 1));
        }
    });
    FA_INFO("relay", "relaying on {} port {}{}", host, port,
            withWeb ? ", WebSocket port " + std::to_string(webPort) : std::string());
    for (const std::string& w : warnings) FA_WARN("relay", "{}", w);
    return s.report();
}

}  // namespace

Json relay_status() { return service().report(); }

void relay_shutdown() { service().stop(); }

void register_relay_commands(CommandRegistry& registry) {
    CommandInfo info;
    info.name = "net.serve_relay";
    info.category = "net";
    info.readOnly = false;
    info.summary = "Run a relay: rooms by code for games whose host and players cannot reach each other.";
    info.description =
        "Starts the relay of docs/NETWORKING_REALTIME.md (\"A relay\") in this process. A host makes a room and is "
        "given a code; clients join with it; the relay passes on their datagrams, which are sealed between host and "
        "client: when the client pins the host's key (serverKey), the relay cannot read or change them. Two entrances "
        "share the rooms: UDP (desktop and mobile games, which "
        "also try a straight path to each other: hole punching) and WebSocket (web games, and networks without UDP). "
        "The WebSocket one is plain ws: put a TLS terminator in front of it for wss. Returns {running, host, port, "
        "webPort, lobbies, tokenRequired, warnings, rooms, peers, forwardedBytes, droppedOverLimit, refused} (and "
        "lobbyCount, lobbyPlayers with lobbies). {stop:true} stops it. " FA_COMMAND_DETAILS
        "The relay lives in the process that runs it: `factoria relay` runs it in the foreground until Ctrl+C; a "
        "one-shot `factoria call` ends it when the call returns. A host other than 127.0.0.1 or ::1 needs the publish "
        "capability. With a token (tokenEnv or tokenFile) only a host that knows it can make a room; joining needs the "
        "room's code. A game that lets players host has to carry the token, so it keeps nobody out who takes the game "
        "apart. Each address may hold maxConnectionsPerAddress places and try to make or join 30 rooms a minute; a "
        "peer silent for idleSeconds leaves, and a room closes with its host. "
        "Calling it again starts over: every room is lost, and the hosts make theirs again with the same "
        "code.";
    info.inputSchema = Json::parse(R"({
      "type":"object",
      "additionalProperties":false,
      "properties":{
        "host":{"type":"string","description":"IP address to listen on. 127.0.0.1 (the default) accepts only this computer; 0.0.0.0 every IPv4 interface; * every interface, IPv4 and IPv6. Anything but a loopback address needs the publish capability.","default":"127.0.0.1"},
        "port":{"type":"integer","minimum":0,"maximum":65535,"description":"UDP port. 0 (the default) picks a free one: the result says which.","default":0},
        "webPort":{"type":"integer","minimum":0,"maximum":65535,"description":"TCP port of the WebSocket entrance. 0 (the default) picks a free one.","default":0},
        "web":{"type":"boolean","description":"false: no WebSocket entrance (web games cannot use this relay).","default":true},
        "tokenEnv":{"type":"string","description":"Name of the environment variable with the secret a host needs to make a room. It is never printed."},
        "tokenFile":{"type":"string","description":"File whose first line is that secret (instead of tokenEnv)."},
        "origins":{"type":"array","items":{"type":"string"},"description":"Web origins whose pages may use the WebSocket entrance (\"https://game.example\"; \"*\" for any). Empty: only pages of this computer. Programs that are not web pages are always accepted."},
        "trustedProxies":{"type":"array","items":{"type":"string"},"description":"Addresses of TLS terminators in front of the WebSocket entrance: from them the client's address is the one in X-Forwarded-For. Default: the loopback addresses when host is one, else none."},
        "maxRooms":{"type":"integer","minimum":1,"maximum":100000,"description":"Rooms at a time.","default":100},
        "maxPeersPerRoom":{"type":"integer","minimum":1,"maximum":32,"description":"Clients of one room.","default":16},
        "maxConnectionsPerAddress":{"type":"integer","minimum":1,"maximum":10000,"description":"Hosts and clients of one IPv4 address or IPv6 /64.","default":8},
        "maxKilobytesPerSecondPerRoom":{"type":"integer","minimum":1,"maximum":1048576,"description":"What the relay passes on for one room; the rest is dropped.","default":1024},
        "idleSeconds":{"type":"integer","minimum":5,"maximum":3600,"description":"A peer not heard from for this long leaves its room.","default":30},
        "lobbies":{"type":"boolean","description":"true: also serve lobbies on the same ports (net.lobby.*, net.quickMatch of games with \"network\": {\"lobbies\": \"relay\"}). In memory only; with a token, only who knows it makes a lobby.","default":false},
        "maxLobbies":{"type":"integer","minimum":1,"maximum":100000,"description":"Lobbies at a time.","default":1000},
        "stop":{"type":"boolean","description":"Stop the relay (instead of starting it). Cannot be combined with the other arguments.","default":false}
      }})");
    registry.add(info, [properties = info.inputSchema["properties"]](const Json& args) {
        if (tooling_detail::arg_bool(args, "stop", false)) {
            // The registry fills in the defaults: only what differs from them was asked for.
            for (const auto& [key, value] : args.items()) {
                const auto known = properties.find(key);
                if (key != "stop" &&
                    (known == properties.end() || !known->contains("default") || (*known)["default"] != value))
                    throw CommandError("invalid_argument", "/stop cannot be combined with /" + key + ".",
                                       "call net.serve_relay {\"stop\":true} alone");
            }
            const bool was = service().report().value("running", false);
            service().stop();
            return Json::object({{"running", false}, {"stopped", was}});
        }
        return start(args);
    });
    declare_command_capabilities(registry, {{"net.serve_relay", CapabilitySet{Capability::Read, Capability::Network}}});
}

}  // namespace fa
