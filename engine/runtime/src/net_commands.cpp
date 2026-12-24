// The net.* commands: what the engine's real-time connections are doing and a bad network on purpose (fa::net::NetHub,
// fa/platform/net/hub.h; docs/NETWORKING_REALTIME.md).
#include <algorithm>
#include <cmath>

#include "engine_impl.h"
#include "fa/core/strings.h"
#include "fa/platform/net/hub.h"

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
                           std::string(command) + ": " + key + ": " + describe_json_value(v) + " is not a number from 0 to " +
                               std::to_string(static_cast<long long>(max)) + ".",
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

}  // namespace

void register_net_commands(Engine& engine, Engine::Impl& I) {
    (void)engine;
    I.commands.add(
        {"net.stats",
         "The engine's real-time connections: who is connected, round trip, loss, bytes, send queue.",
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
                list.push_back(Json::object({{"name", name},
                                             {"kind", std::string(t.kind())},
                                             {"simulated", conditions_json(I.netHub.conditions(name),
                                                                           I.netHub.seed(name))},
                                             {"peers", std::move(peers)}}));
            }
            return Json::object({{"transports", std::move(list)}});
        });

    I.commands.add(
        {"net.simulate",
         "Makes the engine's real-time network bad on purpose: delay, jitter, loss, duplicates, reorder, bandwidth.",
         "The conditions are replaced by the ones passed (what is left out is 0, so {} ends the simulation). Delays are "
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
            check_args_known(a,
                             {"delayMs", "jitterMs", "loss", "duplicate", "reorder", "bandwidthKbps", "seed",
                              "transport"},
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
            return Json::object(
                {{"simulated", conditions_json(c, static_cast<u64>(seed))}, {"transports", names}});
        });
}

}  // namespace fa
