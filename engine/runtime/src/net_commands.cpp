// The net.* commands: the replication session (fa/runtime/replication.h; docs/MULTIPLAYER.md), what the engine's
// real-time connections are doing and a bad network on purpose (fa::net::NetHub, fa/platform/net/hub.h;
// docs/NETWORKING_REALTIME.md).
#include <algorithm>
#include <charconv>
#include <chrono>
#include <cmath>
#include <thread>
#if defined(__APPLE__)
#include <TargetConditionals.h>
#endif

#include "engine_impl.h"
#include "fa/core/crypto.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/platform/net/hub.h"
#include "fa/platform/net/relay_protocol.h"
#include "fa/platform/net/udp_transport.h"
#include "fa/runtime/replication.h"
#include "fa/services/network.h"
#include "net_internal.h"
#include "net_lobby.h"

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
                         {"path", s.dataChannel ? std::string("webrtc") : std::string(t.kind())},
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

// net.host's options of a rollback or lockstep match, over what a running session already has.
void match_args(const Json& a, net::MatchOptions& match, bool hosted) {
    const char* command = "net.host";
    const std::vector<std::string> modes = {"replicate", "rollback", "lockstep"};
    const std::string mode =
        text_arg(a, "mode", hosted ? modes[static_cast<std::size_t>(match.mode)] : modes.front(), command);
    const auto found = std::find(modes.begin(), modes.end(), mode);
    if (found == modes.end())
        throw CommandError("invalid_argument",
                           "net.host: mode: \"" + mode + "\" is not a mode. " + did_you_mean(mode, modes),
                           "The modes are: " + join(modes, ", ") + ".");
    match.mode = static_cast<net::SessionMode>(found - modes.begin());
    for (const char* key : {"players", "inputDelay", "maxRollback", "seed", "desync", "spectatorDelay", "dropSeconds"})
        if (match.mode == net::SessionMode::Replicate && a.is_object() && a.contains(key))
            throw CommandError("invalid_argument",
                               std::string("net.host: ") + key + " is for a match, and mode is \"replicate\".",
                               "Add \"mode\": \"rollback\" or \"lockstep\".");
    if (match.mode != net::SessionMode::Rollback && a.is_object() && a.contains("maxRollback"))
        throw CommandError("invalid_argument",
                           "net.host: maxRollback is for \"rollback\": lockstep takes nothing back.", "Leave it out.");
    match.players = whole_arg(a, "players", match.players, 2, kMaxPlayers, command);
    match.inputDelay = whole_arg(a, "inputDelay", match.inputDelay, 0, net::kMaxInputDelay, command);
    match.maxRollback = whole_arg(a, "maxRollback", match.maxRollback, 1, net::kMaxMatchRollback, command);
    match.seed = static_cast<std::uint64_t>(
        whole_arg(a, "seed", static_cast<int>(match.seed & 0x7fffffffu), 0, 0x7fffffff, command));
    const std::string desync = text_arg(a, "desync", match.stopOnDesync ? "stop" : "continue", command);
    if (desync != "stop" && desync != "continue")
        throw CommandError("invalid_argument", "net.host: desync: \"" + desync + "\" is not \"stop\" or \"continue\".",
                           "Leave it out to stop the match when the machines differ.");
    match.stopOnDesync = desync == "stop";
    if (a.is_object() && a.contains("spectatorDelay"))
        match.spectatorDelay = number_arg(a, "spectatorDelay", net::kMaxSpectatorDelayMs / 1000.0, command);
    if (a.is_object() && a.contains("dropSeconds")) match.dropSeconds = number_arg(a, "dropSeconds", 600, command);
}

// net.sync_test's `inputs`: [{"step": 10, "player": 1, "actions": {"jump": true}, "command": "build", "args": {...}}].
std::vector<net::SyncTestOptions::Input> sync_inputs(const Json& a) {
    const auto wrong = [](std::size_t i, const std::string& what) {
        return CommandError(
            "invalid_argument", "net.sync_test: /inputs/" + std::to_string(i) + ": " + what,
            "Each entry is {\"step\": 10, \"player\": 0, \"actions\": {\"jump\": true}}; an action stays "
            "as it was said until an entry says otherwise.");
    };
    std::vector<net::SyncTestOptions::Input> out;
    const auto list = a.find("inputs");
    if (list == a.end()) return out;
    if (!list->is_array() || list->size() > 10000) throw wrong(0, "inputs is an array of at most 10000 entries");
    for (std::size_t i = 0; i < list->size(); ++i) {
        const Json& e = (*list)[i];
        if (!e.is_object()) throw wrong(i, "not an object");
        for (const auto& [key, value] : e.items())
            if (key != "step" && key != "player" && key != "actions" && key != "command" && key != "args")
                throw wrong(i, "unknown key '" + key + "'");
        net::SyncTestOptions::Input in;
        in.step = static_cast<std::uint64_t>(whole_arg(e, "step", 0, 0, 1'000'000, "net.sync_test"));
        in.player = whole_arg(e, "player", 0, 0, kMaxPlayers - 1, "net.sync_test");
        if (const auto actions = e.find("actions"); actions != e.end()) {
            if (!actions->is_object()) throw wrong(i, "actions is an object of action name to true or false");
            for (const auto& [name, down] : actions->items()) {
                if (!down.is_boolean()) throw wrong(i, "actions/" + name + " is true or false");
                in.actions.emplace_back(name, down.get<bool>());
            }
        }
        in.command = text_arg(e, "command", "", "net.sync_test");
        if (in.command.size() > net::kMaxCommandName) throw wrong(i, "command is a name of at most 64 bytes");
        in.args = e.contains("args") ? e["args"].dump(-1, ' ', false, Json::error_handler_t::replace) : "null";
        if (in.args.size() > net::kMaxCommandBytes) throw wrong(i, "args take more than 1024 bytes");
        out.push_back(std::move(in));
    }
    return out;
}

net::UdpConfig udp_config(const Engine::Impl& I) {
    net::UdpConfig config;
    config.gameVersion = I.project.version.substr(0, 32);
    const Json& raw = I.project.raw;
    const Json section = raw.is_object() && raw.contains(kNetworkKey) ? raw[kNetworkKey] : Json();
    const auto policy = load_network(section);
    if (policy.ok()) {
        config.webrtc = policy.value().webrtc;
        config.iceServers = policy.value().iceServers;
    }
    // Keeps addresses to itself, so it holds even when another mistake of the section leaves the rest at its defaults.
    if (section.is_object() && section.contains("webrtc") && section.at("webrtc") == "off") config.webrtc = false;
    config.webrtcOnAdmission = true;
    return config;
}

[[noreturn]] void failed(const char* command, const Error& error) {
    throw CommandError("failed", std::string(command) + ": " + error.message, error.hint);
}

// Where net.join goes: a server's address, or a room of a relay (docs/NETWORKING_REALTIME.md).
struct JoinTarget {
    std::string server;  // "host:port"; empty with a room
    std::string relay;
    std::string room;
};

JoinTarget join_target(const Json& a) {
    const char* const how =
        "Pass \"server\" as \"host:port\" (net.discover lists those of the local network), or as {\"relay\": "
        "\"wss://...\", \"room\": \"ABC234\"}.";
    if (!a.is_object() || !a.contains("server") || !a["server"].is_object()) {
        const std::string server = text_arg(a, "server", "", "net.join");
        if (server.empty()) throw CommandError("invalid_argument", "net.join: server is missing.", how);
        return {server, {}, {}};
    }
    const Json& v = a["server"];
    check_args_known(v, {"relay", "room"}, "net.join: server");
    JoinTarget out;
    out.relay = text_arg(v, "relay", "", "net.join: server");
    const std::string room = text_arg(v, "room", "", "net.join: server");
    if (out.relay.empty() || room.empty())
        throw CommandError("invalid_argument",
                           std::string("net.join: server: ") + (out.relay.empty() ? "relay" : "room") + " is missing.",
                           how);
    out.room = net::relay::normal_code(room);
    if (out.room.empty())
        throw CommandError("invalid_argument", "net.join: server/room: \"" + room + "\" is not a room code.",
                           "A code is 6 letters and digits, without 0, 1, I and O; the host reads it in net.info.");
    return out;
}

// Phones hide the local network from a game that did not declare it.
void check_lan_allowed(const Engine::Impl& I, const char* command) {
#if defined(__ANDROID__) || (defined(__APPLE__) && TARGET_OS_IPHONE)
    const Json& raw = I.project.raw;
    const auto policy = load_network(raw.is_object() && raw.contains(kNetworkKey) ? raw[kNetworkKey] : Json());
    if (!policy.ok() || !policy.value().lan)
        throw CommandError("failed",
                           std::string(command) + ": this phone hides the local network from the game, for "
                                                  "factoria.json does not declare it.",
                           "Set \"network\": {\"lan\": true} in factoria.json and export the game again.");
#else
    static_cast<void>(I);
    static_cast<void>(command);
#endif
}

std::string cut_utf8(std::string text, std::size_t bytes) {
    if (text.size() <= bytes) return text;
    while (bytes > 0 && (static_cast<unsigned char>(text[bytes]) & 0xC0) == 0x80) --bytes;
    text.resize(bytes);
    return text;
}

constexpr double kDefaultSearchSeconds = 1.5;
constexpr double kMaxSearchSeconds = 10;

double search_seconds(const Json& a) {
    check_args_known(a, {"seconds"}, "net.discover");
    if (!a.is_object() || !a.contains("seconds")) return kDefaultSearchSeconds;
    return number_arg(a, "seconds", kMaxSearchSeconds, "net.discover");
}

// The project's network policy; defaults when it cannot be read (the project's own load says why).
NetworkPolicy network_policy(const Engine::Impl& I) {
    const Json& raw = I.project.raw;
    const auto policy = load_network(raw.is_object() && raw.contains(kNetworkKey) ? raw[kNetworkKey] : Json());
    return policy.ok() ? policy.value() : NetworkPolicy{};
}

net::Migration migration_mode(const std::string& name) {
    return name == "full" ? net::Migration::Full : name == "known" ? net::Migration::Known : net::Migration::Off;
}

// What a client needs to go on when the host leaves (host migration): how to take its room or its port, and how to
// reach whoever does. `key` is the one the client pinned, `member` what it is at the relay.
std::shared_ptr<const net::MigrationRoad> migration_road(net::Replication& session, const JoinTarget& target,
                                                         const std::optional<crypto::Ed25519PublicKey>& key,
                                                         const std::array<u8, 16>& member,
                                                         const net::UdpConfig& config) {
    auto road = std::make_shared<net::MigrationRoad>();
    road->relayed = !target.relay.empty();
    if (road->relayed) {
        net::RelayOptions through;
        through.server = target.relay;
        through.code = target.room;
        through.member = member;
        road->claim = [&session, through, config,
                       dialer = session.relay_dialer()](int maxPeers) -> Result<net::ClaimedWay> {
            const auto identity = session.identity();
            if (!identity) return identity.error();
            net::RelayOptions room = through;
            room.maxPeers = maxPeers;
            net::UdpConfig serving = config;
            serving.maxConnections = maxPeers;
            auto made = net::host_via_relay(room, identity.value(), serving, dialer);
            if (!made) return made.error();
            net::ClaimedWay way;
            way.relay = made.value().get();
            way.relayServer = room.server;
            way.transport = std::move(made.value());
            return way;
        };
        road->reach =
            [through, config, key, dialer = session.relay_dialer()](
                const net::MigrationHeir&,
                const std::vector<crypto::Ed25519PublicKey>& heirKeys) -> Result<std::unique_ptr<net::Transport>> {
            net::UdpConfig heard = config;
            if (key) heard.acceptKeys = heirKeys;  // a pinned key: that host, or one it named
            auto made = net::join_via_relay(through, key, heard, dialer);
            if (!made) return made.error();
            return std::unique_ptr<net::Transport>(std::move(made.value()));
        };
        return road;
    }
#if defined(__EMSCRIPTEN__)
    return nullptr;  // a page cannot listen: only a room can change hands
#else
    if (target.server.find("://") != std::string::npos) return nullptr;
    // The next host listens on the port this one had.
    u16 port = kDefaultPort;
    bool loopback = target.server.starts_with("localhost");
    if (const auto parsed = net::Address::parse(target.server, kDefaultPort)) {
        port = parsed->port;
        loopback = parsed->is_loopback();
    } else if (const std::size_t colon = target.server.rfind(':'); colon != std::string::npos) {
        std::from_chars(target.server.data() + colon + 1, target.server.data() + target.server.size(), port);
    }
    road->claim = [&session, config, port, loopback](int maxPeers) -> Result<net::ClaimedWay> {
        const auto identity = session.identity();
        if (!identity) return identity.error();
        std::vector<net::Address> addresses;
        if (loopback) {
            auto here = net::Address::parse("127.0.0.1", port);
            if (!here) return here.error();
            addresses = {here.value()};
        } else {
            addresses = {net::Address::any(net::Address::Family::IPv4, port),
                         net::Address::any(net::Address::Family::IPv6, port)};
        }
        net::UdpConfig serving = config;
        serving.maxConnections = maxPeers;
        auto made = net::listen_udp(addresses, identity.value(), serving);
        if (!made) return made.error();
        net::ClaimedWay way;
        way.transport = std::move(made.value());
        way.port = port;
        return way;
    };
    road->reach = [config,
                   port](const net::MigrationHeir& heir,
                         const std::vector<crypto::Ed25519PublicKey>&) -> Result<std::unique_ptr<net::Transport>> {
        auto address = net::Address::parse(heir.address, port);
        if (!address) return address.error();
        if (!heir.key) return Error{"the next host has no key to be known by", ""};
        address->port = port;
        auto made = net::connect_udp(address->to_string(), heir.key, config);
        if (!made) return made.error();
        return std::unique_ptr<net::Transport>(std::move(made.value()));
    };
    return road;
#endif
}

std::unique_ptr<net::lan::Browser> open_browser(Engine& engine) {
    if (net::Replication::of(engine).harnessed())
        failed("net.discover", {"the test session connects its players itself: there is nothing to search for",
                                "Search only while net.role is \"off\"."});
    const Engine::Impl& I = engine.runtime_impl();
    check_lan_allowed(I, "net.discover");
    auto browser =
        net::lan::Browser::open(I.project.id, net::lan::kDefaultPort, net::Replication::of(engine).lan_system());
    if (!browser) failed("net.discover", browser.error());
    return std::move(browser.value());
}

}  // namespace

Json net::host_session(Engine& engine, const Json& a) {
    Engine::Impl& I = engine.runtime_impl();
    check_args_known(a,
                     {"port",
                      "address",
                      "radius",
                      "grabReach",
                      "rigMaxSpeed",
                      "rigMaxReach",
                      "maxPeers",
                      "kilobytesPerSecond",
                      "sendRate",
                      "relay",
                      "token",
                      "code",
                      "lan",
                      "reconnectSeconds",
                      "mode",
                      "players",
                      "inputDelay",
                      "maxRollback",
                      "seed",
                      "desync",
                      "spectatorDelay",
                      "dropSeconds",
                      "migration"},
                     "net.host");
    const bool object = a.is_object();
    const std::string relay = text_arg(a, "relay", "", "net.host");
    const std::string token = text_arg(a, "token", "", "net.host");
    std::string code = text_arg(a, "code", "", "net.host");
    for (const char* key : {"token", "code"})
        if (relay.empty() && object && a.contains(key))
            throw CommandError("invalid_argument",
                               std::string("net.host: ") + key + " is for a room on a relay, and no relay was given.",
                               "Add \"relay\": \"host:port\" or \"wss://...\".");
    if (!code.empty()) {
        const std::string normal = net::relay::normal_code(code);
        if (normal.empty())
            throw CommandError("invalid_argument", "net.host: code: \"" + code + "\" cannot be a room code.",
                               "A code is 6 letters and digits, without 0, 1, I and O; leave it out for any.");
        code = normal;
    }
    const bool lan = object && a.contains("lan");
    net::lan::Advert advert;
    if (lan) {
        const Json& v = a["lan"];
        if (!v.is_object())
            throw CommandError("invalid_argument", "net.host: lan: " + describe_json_value(v) + " is not an object.",
                               "Pass {\"lan\": {}}, or {\"lan\": {\"name\": \"Ana's game\", \"extra\": \"ctf\"}}.");
        check_args_known(v, {"name", "extra"}, "net.host: lan");
        advert.name = text_arg(v, "name", cut_utf8(I.project.name, net::lan::kMaxNameBytes), "net.host: lan");
        advert.extra =
            v.contains("extra") && v["extra"] == "" ? std::string() : text_arg(v, "extra", "", "net.host: lan");
        advert.version = cut_utf8(I.project.version, net::lan::kMaxVersionBytes);
        check_lan_allowed(I, "net.host");
    }

    net::Replication& session = net::Replication::of(engine);
    if (session.role() == net::SessionRole::Client)
        failed("net.host", {"this engine is a client of a session", "Call net.leave first, then host."});
    if (!relay.empty() && session.has_room())
        failed("net.host", {"this session already has a room on a relay", "Call net.leave first to make another one."});
    // A way in added to a running server takes its options.
    net::ServerOptions options;
    if (const net::ServerOptions* first = session.hosted_options()) options = *first;
    options.radius = object && a.contains("radius") ? static_cast<float>(number_arg(a, "radius", 1'000'000, "net.host"))
                                                    : options.radius;
    if (object && a.contains("grabReach"))
        options.grabReach = static_cast<float>(number_arg(a, "grabReach", 1'000'000, "net.host"));
    if (object && a.contains("rigMaxSpeed"))
        options.rigMaxSpeed = static_cast<float>(number_arg(a, "rigMaxSpeed", 1'000'000, "net.host"));
    if (object && a.contains("rigMaxReach"))
        options.rigMaxReach = static_cast<float>(number_arg(a, "rigMaxReach", 1'000'000, "net.host"));
    options.maxPeers = whole_arg(a, "maxPeers", options.maxPeers, 1, 256, "net.host");
    options.maxBytesPerSecond =
        static_cast<std::size_t>(whole_arg(a, "kilobytesPerSecond", static_cast<int>(options.maxBytesPerSecond / 1024u),
                                           1, 100'000, "net.host")) *
        1024u;
    options.sendRate = whole_arg(a, "sendRate", options.sendRate, 1, 120, "net.host");
    options.reconnectSeconds = whole_arg(a, "reconnectSeconds", options.reconnectSeconds, 0, 600, "net.host");
    match_args(a, options.match, session.hosted_options() != nullptr);
    if (options.match.mode != net::SessionMode::Replicate && options.maxPeers < options.match.players - 1)
        throw CommandError("invalid_argument",
                           "net.host: maxPeers " + std::to_string(options.maxPeers) + " does not let in the " +
                               std::to_string(options.match.players - 1) + " other players of the match.",
                           "Raise maxPeers or lower players.");
    if (const std::string wanted = text_arg(a, "migration", "", "net.host"); !wanted.empty()) {
        if (wanted != "off" && wanted != "known" && wanted != "full")
            throw CommandError("invalid_argument", "net.host: migration: \"" + wanted + "\" is not a way to migrate.",
                               "Pass \"off\", \"known\" or \"full\".");
        options.migration = migration_mode(wanted);
    } else if (!session.hosted_options()) {
        // The project's choice; a dedicated server's place is not for a player unless it says so.
        const bool offered = options.match.mode == net::SessionMode::Replicate && !I.cfg.dedicatedServer;
        options.migration = offered ? migration_mode(network_policy(I).migration) : net::Migration::Off;
    }

    if (session.harnessed()) {
        // play.auto {clients} and net.testSession connect the players themselves: the game's options and mode count, but
        // no socket, room or announcement is opened.
        const bool replicate = options.match.mode == net::SessionMode::Replicate;
        const int players = session.harness_players();
        const Json asked = Json::object({{"mode", object && a.contains("mode") ? a["mode"] : Json("replicate")},
                                         {"players", object && a.contains("players") ? a["players"] : Json(nullptr)}});
        const bool first = session.role() == net::SessionRole::Off;
        std::vector<std::unique_ptr<net::Transport>> ways = session.take_harness_ways(asked);
        if (!replicate && players > kMaxPlayers)
            failed("net.host", {"a rollback or lockstep match has at most " + std::to_string(kMaxPlayers) +
                                    " players, and this run has " + std::to_string(players),
                                "Run it with " + std::to_string(kMaxPlayers - 1) + " clients at most."});
        if (first && ways.empty())
            failed("net.host", {"the links of this test session were closed with the session it had",
                                "Start another play.auto run or test session."});
        if (!replicate) options.match.players = players;
        options.maxPeers = std::max(options.maxPeers, players - 1);
        for (auto& way : ways)
            if (const auto added = session.host(std::move(way), options); !added) failed("net.host", added.error());
        return Json::object(
            {{"role", "server"}, {"addresses", Json::array({"play.auto"})}, {"publicKey", std::string()}});
    }

    // An address is listened on unless only a room was asked for, or a running server only starts to announce itself.
    const bool listens =
        (object && (a.contains("port") || a.contains("address"))) || (lan ? session.listen_port() == 0 : relay.empty());
    const u16 port = static_cast<u16>(whole_arg(a, "port", kDefaultPort, 0, 65535, "net.host"));
    // Who searches the local network has to be able to arrive.
    const std::string where = text_arg(a, "address", lan ? "*" : "127.0.0.1", "net.host");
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

    // Everything is opened before anything is added to the session: a way in that fails leaves it as it was.
    const auto identity = session.identity();
    if (!identity) failed("net.host", identity.error());
    net::UdpConfig config = udp_config(I);
    // Spectators of a match come on top of its players.
    config.maxConnections =
        options.maxPeers +
        (options.match.mode != net::SessionMode::Replicate ? static_cast<int>(net::kMaxSpectators) : 0);
    std::unique_ptr<net::UdpTransport> udp;
    Json listening = Json::array();
    u16 listenPort = session.listen_port();
    if (listens) {
        auto made = net::listen_udp(addresses, identity.value(), config);
        if (!made) failed("net.host", made.error());
        udp = std::move(made.value());
        for (const net::Address& address : udp->local_addresses()) {
            listening.push_back(address.to_string());
            listenPort = address.port;
        }
    }
    std::unique_ptr<net::RelayTransport> room;
    if (!relay.empty()) {
        net::RelayOptions through;
        through.server = relay;
        through.token = token;
        through.code = code;
        through.maxPeers = options.maxPeers;
        auto made = net::host_via_relay(through, identity.value(), config, session.relay_dialer());
        if (!made) failed("net.host", made.error());
        room = std::move(made.value());
    }
    std::unique_ptr<net::lan::Host> announced;
    if (lan) {
        const int self = I.cfg.dedicatedServer ? 0 : 1;
        advert.port = listenPort;
        advert.players = self + static_cast<int>(session.peers().size());
        advert.maxPlayers = options.maxPeers + self;
        auto made = net::lan::Host::open(I.project.id, advert, net::lan::kDefaultPort, session.lan_system());
        if (!made) failed("net.host", made.error());
        announced = std::move(made.value());
    }

    if (udp) {
        if (const auto added = session.host(std::move(udp), options); !added) failed("net.host", added.error());
        session.set_listen_port(listenPort);
    }
    if (room) {
        if (const auto added = session.host_room(std::move(room), relay, options); !added)
            failed("net.host", added.error());
    }
    if (announced) {
        if (const auto added = session.announce(std::move(announced), advert); !added)
            failed("net.host", added.error());
    }
    Json out = Json::object({{"role", "server"},
                             {"addresses", std::move(listening)},
                             {"publicKey", crypto::hex_encode(identity.value().publicKey)}});
    const Json info = session.info();
    for (const char* key : {"relay", "lan"})
        if (info.contains(key)) out[key] = info[key];
    return out;
}

Json net::discover_session(Engine& engine, const Json& a) {
    const double seconds = search_seconds(a);
    const auto started = net::Replication::of(engine).discover(open_browser(engine), seconds);
    if (!started) failed("net.discover", started.error());
    return Json(nullptr);
}

Json net::join_session(Engine& engine, const Json& a) {
    Engine::Impl& I = engine.runtime_impl();
    check_args_known(a, {"server", "serverKey", "spectate", "delay"}, "net.join");
    net::JoinOptions how;
    if (const auto it = a.find("spectate"); it != a.end()) {
        if (!it->is_boolean())
            throw CommandError("invalid_argument", "net.join: spectate: true or false.", "Leave it out to play.");
        how.spectate = it->get<bool>();
    }
    if (a.contains("delay")) {
        if (!how.spectate)
            throw CommandError("invalid_argument", "net.join: delay is for a spectator.", "Add \"spectate\": true.");
        how.delay = number_arg(a, "delay", net::kMaxSpectatorDelayMs / 1000.0, "net.join");
    }
    const JoinTarget target = join_target(a);
    std::optional<crypto::Ed25519PublicKey> key;
    if (const std::string hex = text_arg(a, "serverKey", "", "net.join"); !hex.empty()) {
        auto parsed = crypto::public_key_from_hex(hex);
        if (!parsed)
            throw CommandError("invalid_argument", "net.join: serverKey: " + parsed.error().message,
                               parsed.error().hint);
        key = parsed.value();
    }
    net::Replication& session = net::Replication::of(engine);
    if (session.harnessed()) {  // the harness joins its clients itself, before their first step
        if (session.role() != net::SessionRole::Off)
            failed("net.join", {"a session is already running on this engine", "Call net.leave first, then join."});
        failed("net.join", {"the test session connects its players itself, and this one left it",
                            "Start another play.auto run or test session."});
    }
    // What this player is at a relay, the same on every connection: a host that leaves names its heirs by it.
    std::array<u8, 16> member{};
    if (!target.relay.empty())
        if (const auto made = crypto::random_bytes(std::span<u8>(member)); !made) failed("net.join", made.error());
    if (!how.spectate) how.road = migration_road(session, target, key, member, udp_config(I));
    // Kept by the session: a client whose connection is lost connects the same way again.
    const net::TransportFactory connect = [target, key, member, config = udp_config(I),
                                           dialer =
                                               session.relay_dialer()]() -> Result<std::unique_ptr<net::Transport>> {
        if (target.relay.empty()) {
            auto made = net::connect_udp(target.server, key, config);
            if (!made) return made.error();
            return std::unique_ptr<net::Transport>(std::move(made.value()));
        }
        net::RelayOptions through;
        through.server = target.relay;
        through.code = target.room;
        through.member = member;
        auto made = net::join_via_relay(through, key, config, dialer);
        if (!made) return made.error();
        return std::unique_ptr<net::Transport>(std::move(made.value()));
    };
    auto transport = connect();
    if (!transport) failed("net.join", transport.error());
    // A spectator that loses its connection does not come back by itself: it joins again and watches from the start.
    const auto started =
        session.join(std::move(transport.value()), how.spectate ? net::TransportFactory{} : connect, how);
    if (!started) failed("net.join", started.error());
    if (target.relay.empty()) return Json::object({{"role", "client"}, {"server", target.server}});
    return Json::object(
        {{"role", "client"}, {"server", Json::object({{"relay", target.relay}, {"room", target.room}})}});
}

namespace {

void register_session_commands(Engine& engine, Engine::Impl& I) {
    I.commands.add(
        {"net.command", "Gives a command of the game's to every machine of a rollback or lockstep match.",
         "Every machine hears it in the same step, in the same order: game.on('netCommand', ({player, name, args}) => "
         "...). "
         "Without a session it is heard at once, as player 0. Returns {sent: true}. Example: net.command "
         "{\"name\":\"move\",\"args\":{\"units\":[\"u1\"],\"to\":[4,2]}}" FA_COMMAND_DETAILS
         "A command is what a player chose, not the state: a name of 1 to 64 bytes and at most 1024 bytes of JSON. "
         "See docs/MULTIPLAYER.md.",
         parse_schema(R"({"type":"object","required":["name"],"properties":{
               "name":{"type":"string","description":"What the command is."},
               "args":{"description":"What goes with it, any JSON of at most 1024 bytes."}}})"),
         false, "net"},
        [&engine](const Json& a) {
            check_args_known(a, {"name", "args"}, "net.command");
            const std::string name = text_arg(a, "name", "", "net.command");
            const auto done = net::Replication::of(engine).command(name, a.contains("args") ? a["args"] : Json());
            if (!done) failed("net.command", done.error());
            return Json::object({{"sent", true}});
        });

    I.commands.add(
        {"net.sync_test",
         "Runs a scene the way a rollback or lockstep match does and reports what would make two machines disagree.",
         "Each step is taken back and run again (what a rollback does), and then the whole run is made a second time: "
         "the first step, entity, component and field that differ are named, with the likely reasons. Returns {ok, "
         "rollback: {checked, ok, step, difference}, twoRuns: {ok, step, difference}, scriptErrors, finalHash, ms}. "
         "Example: net.sync_test {\"steps\": 600, \"seed\": 7}" FA_COMMAND_DETAILS
         "The scene that was loaded is loaded again afterwards. Without inputs the players press the game's actions at "
         "random. finalHash is the same on every machine and platform for the same project, scene, seed and inputs. "
         "The player's saves are neither read nor written: the first run starts with an empty storage kept in memory, "
         "the second with what the first one saved, and what was only in memory before is gone. ok is false too when a "
         "script threw. "
         "See docs/MULTIPLAYER.md.",
         parse_schema(R"({"type":"object","properties":{
               "scene":{"type":"string","description":"The scene file to run; default the current one."},
               "steps":{"type":"integer","minimum":1,"maximum":36000,"description":"Fixed steps to run (default 600)."},
               "seed":{"type":"integer","minimum":0,"maximum":2147483647,"description":"Of the random numbers and of the random input (default 1)."},
               "players":{"type":"integer","minimum":1,"maximum":4,"description":"How many players press (default 2)."},
               "rollback":{"type":"boolean","description":"Also take every step back and run it again (default true)."},
               "random":{"type":"boolean","description":"Without inputs: the players press at random (default true)."},
               "inputs":{"type":"array","description":"What is pressed, instead of random input.","items":{"type":"object","properties":{
                   "step":{"type":"integer","description":"From which step on."},
                   "player":{"type":"integer","description":"0 to players - 1."},
                   "actions":{"type":"object","description":"Action name to true (held) or false (let go)."},
                   "command":{"type":"string","description":"A net.command given at this step."},
                   "args":{"description":"The command's arguments."}}}}}})"),
         false, "net"},
        [&engine](const Json& a) {
            check_args_known(a, {"scene", "steps", "seed", "players", "rollback", "random", "inputs"}, "net.sync_test");
            net::SyncTestOptions options;
            options.scene = text_arg(a, "scene", "", "net.sync_test");
            options.steps = whole_arg(a, "steps", options.steps, 1, 36000, "net.sync_test");
            options.seed = static_cast<std::uint64_t>(whole_arg(a, "seed", 1, 0, 0x7fffffff, "net.sync_test"));
            options.players = whole_arg(a, "players", options.players, 1, kMaxPlayers, "net.sync_test");
            const auto flag = [&a](const char* key, bool fallback) {
                const auto it = a.is_object() ? a.find(key) : a.end();
                if (it == a.end()) return fallback;
                if (!it->is_boolean())
                    throw CommandError("invalid_argument", std::string("net.sync_test: ") + key + " is true or false.",
                                       "");
                return it->get<bool>();
            };
            options.rollback = flag("rollback", true);
            options.random = flag("random", true);
            options.inputs = sync_inputs(a);
            if (!options.inputs.empty() && a.contains("random") && options.random)
                throw CommandError("invalid_argument", "net.sync_test: /random: inputs are given, so none are random.",
                                   "Leave out random or inputs.");
            auto done = net::Replication::of(engine).sync_test(options);
            if (!done) failed("net.sync_test", done.error());
            return std::move(done.value());
        });

    I.commands.add(
        {"net.host", "Makes this engine the server of a multiplayer session: its world is replicated to who joins.",
         "Listens on UDP, opens a room on a relay (`relay`) or both; `lan` answers who searches the local network. "
         "Only entities with a Networked component travel. Without `address` only this machine can connect "
         "(127.0.0.1); \"*\" listens on every address of the machine. Returns {role, addresses, publicKey, relay?, "
         "lan?}: a client given the public key accepts no other server. Examples: net.host "
         "{\"port\":7777,\"address\":\"*\"}, net.host {\"relay\":\"wss://relay.example.com\"}" FA_COMMAND_DETAILS
         "The server is the engine that runs the game: it simulates, and the clients are told. The key is new for "
         "each session. The room's code arrives when the relay answers: net.info gives it (relay.room) and the "
         "scripts get netRoom; a relay that refuses ends the session with the reason when nothing else lets players "
         "in. Calling net.host again on a running server adds a way in. See docs/MULTIPLAYER.md.",
         parse_schema(R"({"type":"object","properties":{
               "port":{"type":"integer","minimum":0,"maximum":65535,"description":"UDP port; default 7777, 0 takes a free one."},
               "address":{"type":"string","description":"Address to listen on; default 127.0.0.1 (this machine only), \"*\" every address."},
               "radius":{"type":"number","minimum":0,"maximum":1000000,"description":"How far from a client's entities an entity with relevance distance still travels; 0 (default) is no limit, or the camera load radius of a streamed world."},
               "grabReach":{"type":"number","minimum":0,"maximum":1000000,"description":"Replicate mode: how far (m) a grabbable may be from something a client owns for it to take it in an XR hand; 0 is no limit, default 6."},
               "rigMaxSpeed":{"type":"number","minimum":0,"maximum":1000000,"description":"Replicate mode: the speed (m/s) a client may move its XROrigin at, with 1.5 seconds of it saved up for a teleport; 0 is no limit, default 20."},
               "rigMaxReach":{"type":"number","minimum":0,"maximum":1000000,"description":"Replicate mode: how far (m) from its XROrigin a client may say its head and hands are; 0 is no limit, default 5."},
               "maxPeers":{"type":"integer","minimum":1,"maximum":256,"description":"Clients at once; default 32."},
               "kilobytesPerSecond":{"type":"integer","minimum":1,"maximum":100000,"description":"State sent to each client at most; default 64."},
               "sendRate":{"type":"integer","minimum":1,"maximum":120,"description":"State packets per second at most; default 30."},
               "migration":{"type":"string","enum":["off","known","full"],"description":"Whether a player takes the server's place when it leaves or dies (mode replicate): with what that player was told (known), or with everything, the first in line being told of it all (full). Default: network.migration of factoria.json; off on a dedicated server."},
               "reconnectSeconds":{"type":"integer","minimum":0,"maximum":600,"description":"How long the place of a client whose connection was lost is kept, with its peer number and its entities; it connects again by itself. Default 20; 0 = not at all."},
               "relay":{"type":"string","description":"A relay to open a room on (net.serve_relay): \"host:port\" (UDP), \"ws://host:port\" or \"wss://host\". Without port or address the room is the only way in."},
               "token":{"type":"string","description":"The relay's secret, when it asks for one to make a room."},
               "code":{"type":"string","description":"The room code wanted (6 letters and digits without 0, 1, I, O); default any."},
               "mode":{"type":"string","enum":["replicate","rollback","lockstep"],"description":"replicate (default): the server simulates and tells. rollback and lockstep: every machine runs the whole game and only inputs travel, for a deterministic game; rollback guesses the others' input and corrects, lockstep waits for it."},
               "players":{"type":"integer","minimum":2,"maximum":4,"description":"Rollback and lockstep: players of the match, the host included; it starts when all are in. Default 2."},
               "inputDelay":{"type":"integer","minimum":0,"maximum":8,"description":"Rollback: steps between an input and the step it reaches. Lockstep: the least of them, raised with the trip. Default 2."},
               "maxRollback":{"type":"integer","minimum":1,"maximum":16,"description":"Rollback: steps that may be taken back before the game waits for the others. Default 8."},
               "seed":{"type":"integer","minimum":0,"maximum":2147483647,"description":"Rollback and lockstep: seed of the match's random numbers; 0 (default) takes any."},
               "desync":{"type":"string","enum":["stop","continue"],"description":"Rollback and lockstep: what happens when two machines' states differ; default stop."},
               "spectatorDelay":{"type":"number","minimum":0,"maximum":600,"description":"Rollback and lockstep: seconds a spectator sees the match late, at least, so that nobody playing learns from one what the others do. Default 0."},
               "dropSeconds":{"type":"number","minimum":0,"maximum":600,"description":"Rollback and lockstep: seconds the match waits for a player it hears nothing from before it goes on without it; 0 waits for ever. Default 10."},
               "lan":{"type":"object","description":"Answer who searches the local network (net.discover). Listens on every address unless `address` says otherwise.","properties":{
                   "name":{"type":"string","description":"Shown to players, at most 64 bytes; default the project's name."},
                   "extra":{"type":"string","description":"Anything else players should see (a map, a mode), at most 256 bytes."}}}}})"),
         false, "net"},
        [&engine](const Json& a) { return net::host_session(engine, a); });

    I.commands.add(
        {"net.replay_save", "Saves the rollback or lockstep match being played or watched as an input replay.",
         "The replay holds every player's input and commands since the match started, and is what `factoria run "
         "--headless --input <file>` plays: the same project and engine give the same game, and the states they are "
         "compared by every 30 steps are checked. Returns {steps, replay, path?}. Example: net.replay_save "
         "{\"path\":\"replays/final.json\"}",
         parse_schema(R"({"type":"object","properties":{
               "path":{"type":"string","x-fa-path":"write","description":"Also write the replay to this project-relative file (e.g. replays/final.json; absolute paths need writeAnywhere)."}}})"),
         false, "net"},
        [&engine](const Json& a) {
            check_args_known(a, {"path"}, "net.replay_save");
            std::string path;
            const bool writes = a.contains("path") && a["path"].is_string();
            if (writes) path = resolve_caller_project_path(a["path"].get<std::string>(), "net.replay_save");
            const net::Replication* session = net::Replication::find(engine);
            if (!session)
                throw CommandError("unavailable", "net.replay_save: no rollback or lockstep match is running.",
                                   "net.host {\"mode\": \"rollback\"} or \"lockstep\" starts one.");
            auto replay = session->match_replay();
            if (!replay) failed("net.replay_save", replay.error());
            Json out = Json::object({{"steps", replay.value()["match"]["steps"]}});
            if (writes) {
                if (auto ok = fs::write_text(path, replay.value().dump()); !ok) failed("net.replay_save", ok.error());
                out["path"] = path;
            }
            out["replay"] = std::move(replay.value());
            return out;
        });

    I.commands.add(
        {"net.join", "Joins a multiplayer session: loads the server's scene and follows its world.",
         "Returns {role, server} at once: the connection is made while the game steps, and net.info says when this "
         "client has `joined`. Example: net.join {\"server\":\"192.168.1.20:7777\"}" FA_COMMAND_DETAILS
         "Both ends need the same game version, scene and components, or the server refuses and says what differs. "
         "See docs/MULTIPLAYER.md.",
         parse_schema(R"({"type":"object","required":["server"],"properties":{
               "server":{"type":["string","object"],"description":"\"host:port\", \"1.2.3.4:port\" or \"[::1]:port\"; or a room of a relay, {\"relay\": \"wss://host\", \"room\": \"ABC234\"}.","properties":{
                   "relay":{"type":"string","description":"The relay the host opened its room on."},
                   "room":{"type":"string","description":"The room's code."}}},
               "serverKey":{"type":"string","description":"The publicKey net.host returned (64 hex digits): accept only that server."},
               "spectate":{"type":"boolean","description":"A rollback or lockstep match: watch instead of play. The inputs since the start are sent and the game is run here, fast until it has caught up."},
               "delay":{"type":"number","minimum":0,"maximum":600,"description":"spectate: seconds behind the match, at least."}}})"),
         false, "net"},
        [&engine](const Json& a) { return net::join_session(engine, a); });

    I.commands.add(
        {"net.discover", "Looks for games of this project on the local network and lists those that answered.",
         "Waits `seconds`, then returns {games: [{name, players, maxPlayers, version, extra, address}]}; `address` "
         "joins with net.join. A host answers when it was started with `lan`. Example: net.discover "
         "{}" FA_COMMAND_DETAILS
         "Scripts have net.discover, which does not stop the game. A web build cannot search; phones need "
         "network.lan in factoria.json. See docs/NETWORKING_REALTIME.md.",
         parse_schema(R"({"type":"object","properties":{
               "seconds":{"type":"number","minimum":0,"maximum":10,"description":"How long to listen; default 1.5."}}})"),
         false, "net"},
        [&engine](const Json& a) {
            const double seconds = search_seconds(a);
            const auto browser = open_browser(engine);
            const u64 start = net::clock_us();
            const u64 lasts = static_cast<u64>(seconds * 1e6);
            for (;;) {
                const u64 now = net::clock_us();
                browser->update(now);
                // An open session is served meanwhile: its peers would take a silent engine for a lost one.
                if (engine.runtime_impl().netSession) engine.runtime_impl().netSession->receive();
                if (now - start >= lasts) break;
                std::this_thread::sleep_for(std::chrono::milliseconds(20));
            }
            return Json::object({{"games", net::found_games(browser->hosts())}});
        });

    I.commands.add({"net.leave", "Ends the multiplayer session of this engine, as server or client.",
                    "Returns {left}: false when no session was running. A server's clients are disconnected, or go on "
                    "with one of them as server when it was hosted with migration. Example: net.leave {}",
                    parse_schema(R"({"type":"object","properties":{
                        "end":{"type":"boolean","description":"A server with host migration: end the session for everyone instead of handing it over. Default false."}}})"),
                    false, "net"},
                   [&engine](const Json& a) {
                       check_args_known(a, {"end"}, "net.leave");
                       const auto end = a.is_object() ? a.find("end") : a.end();
                       if (a.is_object() && end != a.end() && !end->is_boolean())
                           throw CommandError("invalid_argument", "net.leave: end: true or false.",
                                              "Leave it out to hand the session over.");
                       const bool forAll = a.is_object() && end != a.end() && end->get<bool>();
                       net::Replication* session = net::Replication::find(engine);
                       const bool running = session && session->role() != net::SessionRole::Off;
                       if (running) session->leave(forAll ? "the host ended the match" : "left", forAll);
                       return Json::object({{"left", running}});
                   });

    I.commands.add(
        {"net.info", "The multiplayer session: peers, replicated entities and the bytes each one and each field costs.",
         "Returns {role: \"off\"} without a session, with `disconnected` (why) when the last one ended "
         "without net.leave: refused, or the connection lost. A server: {role, tick, peer (its own number: 0, or "
         "the one it had when it took a host's place), peers: [{id, joined, team, "
         "entities, "
         "stateBytes, worldBytes, resentFields, refusedCalls, violations, ackMs, path, transport, connection}], "
         "entities: [{netId, id, "
         "owner, bytes, "
         "fields: [{field, bytes}]}]}. A client: {role, tick, joined, peer, stateBytes, worldBytes, bufferedBytes, "
         "rttMs, path, "
         "delayTicks, entities: [{netId, id, owner, relevant, bytes}]}. With host migration, both have migration: "
         "{mode, heirs, host}. Example: net.info {}" FA_COMMAND_DETAILS
         "Bytes are the bits of values sent since the session started, rounded up. rttMs and ackMs are measurements, "
         "not part of the deterministic simulation. bufferedBytes is about the memory of the values received and not "
         "shown yet. path is how that connection's datagrams travel now, as in net.stats: \"webrtc\" once a web "
         "player's data channel carries it. transport and connection name that peer's row of net.stats (the transport "
         "and the id of the connection in it). See docs/MULTIPLAYER.md.",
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
    register_lobby_commands(engine, I);
    I.commands.add(
        {"net.stats", "The engine's real-time connections: who is connected, round trip, loss, bytes, send queue.",
         "Returns {transports: [{name, kind, simulated, peers: [{id, address, rttMs, jitterMs, lossPercent, "
         "bytesSent, bytesReceived, packetsSent, packetsReceived, packetsLost, queuedBytes, inFlightBytes, "
         "congestionWindowBytes, mtu, path, pressure, connectedSeconds}]}]}. `pressure` is how full a send queue is, "
         "0..1. `path` is how this connection's datagrams travel now: \"webrtc\" for a data channel, else the "
         "transport's kind (\"udp\", \"websocket\", \"relay\", \"memory\"). "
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
