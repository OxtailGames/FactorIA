// The "network" section of factoria.json and the URL policy of http.fetch (fa/services/network.h).
#include "fa/services/network.h"

#include <algorithm>
#include <cctype>
#include <set>

#include "fa/core/strings.h"

namespace fa {

namespace {

constexpr std::size_t kMaxHosts = 64;
constexpr std::size_t kMaxUrlBytes = 2048;

std::string in_quotes(const std::string& s) { return Json(s).dump(); }

std::string lower(std::string s) {
    for (char& c : s) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
    return s;
}

bool ends_with(const std::string& s, const std::string& suffix) {
    return s.size() >= suffix.size() && s.compare(s.size() - suffix.size(), suffix.size(), suffix) == 0;
}

bool is_ipv6_literal(const std::string& s) {
    return s.find(':') != std::string::npos &&
           std::all_of(s.begin(), s.end(), [](unsigned char c) { return std::isxdigit(c) || c == ':' || c == '.'; });
}

// A DNS name or an IPv4 address: labels of letters, digits and '-', not starting or ending with '-'.
bool valid_domain(const std::string& s) {
    if (s.empty() || s.size() > 253) return false;
    std::size_t start = 0;
    while (start <= s.size()) {
        std::size_t end = s.find('.', start);
        if (end == std::string::npos) end = s.size();
        const std::size_t length = end - start;
        if (length == 0 || length > 63 || s[start] == '-' || s[end - 1] == '-') return false;
        for (std::size_t i = start; i < end; ++i)
            if (!std::isalnum(static_cast<unsigned char>(s[i])) && s[i] != '-') return false;
        start = end + 1;
    }
    return true;
}

struct Parser {
    NetworkParse out;
    void issue(std::string pointer, std::string message, std::string hint, bool warning = false) {
        out.issues.push_back({std::move(pointer), std::move(message), std::move(hint), warning});
    }
};

const char* kHostsExample = "\"network\": {\"hosts\": [\"api.example.com\"]}";

constexpr std::size_t kMaxIceServers = 2;

// What is wrong with the "host" or "host:port" after "stun:", or "".
std::string stun_target_problem(const std::string& target) {
    std::string host = target, port;
    bool hasPort = false;
    if (!target.empty() && target.front() == '[') {
        const std::size_t end = target.find(']');
        if (end == std::string::npos) return "the \"[\" of its IPv6 address is not closed";
        if (!is_ipv6_literal(target.substr(1, end - 1))) return "there is no IPv6 address between the brackets";
        if (end + 1 == target.size()) return {};
        if (target[end + 1] != ':') return "only \":port\" may follow the \"]\"";
        hasPort = true;
        port = target.substr(end + 2);
    } else {
        const std::size_t colon = target.find(':');
        if (colon != target.rfind(':')) return "an IPv6 address goes in brackets, \"stun:[2001:db8::1]:3478\"";
        if (colon != std::string::npos) {
            host = target.substr(0, colon);
            hasPort = true;
            port = target.substr(colon + 1);
        }
        if (!valid_domain(host)) return in_quotes(host) + " is not a host name or an address";
    }
    if (!hasPort) return {};
    const bool number = !port.empty() && port.size() <= 5 &&
                        std::all_of(port.begin(), port.end(), [](char c) { return c >= '0' && c <= '9'; });
    if (!number || std::stoi(port) < 1 || std::stoi(port) > 65535)
        return in_quotes(port) + " is not a port, a number from 1 to 65535";
    return {};
}

void parse_ice_servers(Parser& p, const Json& list) {
    const char* const example = "\"iceServers\": [\"stun:stun.example.com:3478\"] (docs/NETWORKING_REALTIME.md).";
    if (!list.is_array() || list.size() > kMaxIceServers) {
        p.issue("/network/iceServers",
                "must be a list of at most " + std::to_string(kMaxIceServers) + " STUN servers, got " +
                    (list.is_array() ? std::to_string(list.size()) + " entries" : describe_json_value(list)),
                example);
        return;
    }
    for (std::size_t i = 0; i < list.size(); ++i) {
        const Json& e = list[i];
        const std::string url = e.is_string() ? e.get<std::string>() : std::string();
        const bool odd = std::any_of(url.begin(), url.end(), [](char c) {
            return static_cast<unsigned char>(c) <= ' ' || c == '/' || c == '@' || c == '?';
        });
        if (url.rfind("stun:", 0) != 0 || url.size() <= 5 || url.size() > 256 || odd)
            p.issue("/network/iceServers/" + std::to_string(i),
                    "must be \"stun:host\" or \"stun:host:port\", got " +
                        (e.is_string() ? in_quotes(url.substr(0, 80)) : describe_json_value(e)),
                    url.rfind("turn", 0) == 0 ? std::string("TURN is not used: the relay (network.relay) carries the "
                                                            "traffic of players no direct path reaches.")
                                              : std::string("Example: ") + example);
        else if (const std::string problem = stun_target_problem(url.substr(5)); !problem.empty())
            p.issue("/network/iceServers/" + std::to_string(i), in_quotes(url) + ": " + problem,
                    std::string("Example: ") + example);
        else
            p.out.policy.iceServers.push_back(url);
    }
}

// Why the entry is not a host, or "".
std::string host_problem(const std::string& entry, std::string& hint) {
    if (entry.empty()) {
        hint = std::string("Write the host name of the server, e.g. ") + kHostsExample + ".";
        return "an empty host";
    }
    if (entry.find("://") != std::string::npos || entry.find('/') != std::string::npos ||
        entry.find('?') != std::string::npos) {
        hint = "Write only the host name, without https:// and without a path: \"api.example.com\". http.fetch URLs "
               "may then use any path on it.";
        return in_quotes(entry) + " is a URL, not a host";
    }
    if (entry.find_first_of(" \t\r\n") != std::string::npos) {
        hint = "A host name has no spaces: \"api.example.com\".";
        return in_quotes(entry) + " has a space";
    }
    if (entry.find('@') != std::string::npos) {
        hint = "Write only the host name; user names and passwords never go in a URL.";
        return in_quotes(entry) + " has a user name or password";
    }
    if (is_ipv6_literal(entry)) return {};
    if (entry.find(':') != std::string::npos) {
        hint = "Hosts are declared without a port: \"api.example.com\" covers every port of that host.";
        return in_quotes(entry) + " has a port";
    }
    if (entry.rfind("*.", 0) == 0) {
        const std::string rest = entry.substr(2);
        if (!valid_domain(rest) || rest.find('.') == std::string::npos) {
            hint = "A wildcard covers the subdomains of a domain you own: \"*.example.com\". \"*.com\" and the like "
                   "are too broad.";
            return in_quotes(entry) + " is not a valid wildcard host";
        }
        return {};
    }
    if (entry.find('*') != std::string::npos) {
        hint = "A \"*\" is only allowed at the start, as \"*.example.com\".";
        return in_quotes(entry) + " has a \"*\" in the wrong place";
    }
    if (!valid_domain(entry)) {
        hint = "A host name has letters, digits, \"-\" and dots, e.g. \"api.example.com\".";
        return in_quotes(entry) + " is not a valid host name";
    }
    return {};
}

}  // namespace

bool NetworkPolicy::is_loopback(const std::string& host) {
    if (host == "localhost" || host == "::1") return true;
    return host.rfind("127.", 0) == 0 &&
           std::all_of(host.begin(), host.end(), [](unsigned char c) { return std::isdigit(c) || c == '.'; });
}

bool NetworkPolicy::allows(const std::string& host) const {
    for (const std::string& entry : hosts) {
        if (entry == host) return true;
        if (entry.rfind("*.", 0) == 0 && host.size() > entry.size() - 1 && ends_with(host, entry.substr(1)))
            return true;
    }
    return false;
}

Error NetworkIssue::to_error() const { return make_error("factoria.json#" + pointer + ": " + message, hint); }

bool NetworkParse::ok() const {
    return std::none_of(issues.begin(), issues.end(), [](const NetworkIssue& i) { return !i.warning; });
}

NetworkParse parse_network(const Json& section) {
    Parser p;
    if (section.is_null()) return p.out;
    if (!section.is_object()) {
        p.issue("/network",
                "expected an object like {\"hosts\": [\"api.example.com\"]}, got " + describe_json_value(section),
                "List the hosts http.fetch may call (docs/NETWORKING.md).");
        return std::move(p.out);
    }
    const std::vector<std::string> known = {"hosts",      "purpose",         "lan",
                                            "lanPurpose", "lanIosMulticast", "lobbies",
                                            "relay",      "prediction",      "predictionHistoryMB",
                                            "webrtc",     "iceServers",      "migration"};
    for (auto it = section.begin(); it != section.end(); ++it) {
        if (std::find(known.begin(), known.end(), it.key()) != known.end()) continue;
        p.issue("/network/" + it.key(),
                "unknown key " + in_quotes(it.key()) +
                    "; the keys here are \"hosts\", \"purpose\", \"lan\", \"lanPurpose\", \"lanIosMulticast\", "
                    "\"lobbies\", \"relay\", \"prediction\", \"predictionHistoryMB\", \"webrtc\", \"iceServers\" and "
                    "\"migration\"",
                did_you_mean(it.key(), known), true);
    }
    if (auto it = section.find("purpose"); it != section.end()) {
        if (!it->is_string())
            p.issue("/network/purpose", "must be a string, got " + describe_json_value(*it),
                    "One sentence for the privacy notice: \"Daily challenge and online leaderboard.\"");
        else
            p.out.policy.purpose = it->get<std::string>();
    }
    if (auto it = section.find("lanPurpose"); it != section.end()) {
        if (!it->is_string())
            p.issue("/network/lanPurpose", "must be a string, got " + describe_json_value(*it),
                    "One sentence the player reads: \"Finds your friends' games on this Wi-Fi.\"");
        else
            p.out.policy.lanPurpose = it->get<std::string>();
    }
    for (const char* key : {"lan", "lanIosMulticast"}) {
        const auto it = section.find(key);
        if (it == section.end()) continue;
        if (!it->is_boolean())
            p.issue(std::string("/network/") + key, "must be true or false, got " + describe_json_value(*it),
                    "true: the export writes what finding players on the local network needs "
                    "(docs/NETWORKING_REALTIME.md).");
        else if (std::string_view(key) == "lan")
            p.out.policy.lan = it->get<bool>();
        else
            p.out.policy.lanIosMulticast = it->get<bool>();
    }
    if (auto it = section.find("prediction"); it != section.end()) {
        if (!it->is_boolean())
            p.issue("/network/prediction", "must be true or false, got " + describe_json_value(*it),
                    "true: Networked.predict works on every platform; false: on none (docs/MULTIPLAYER.md).");
        else
            p.out.policy.prediction = it->get<bool>();
    }
    if (auto it = section.find("predictionHistoryMB"); it != section.end()) {
        const double mb = it->is_number() ? it->get<double>() : 0.0;
        if (!(mb >= 1 && mb <= 1024))
            p.issue("/network/predictionHistoryMB", "must be a number from 1 to 1024, got " + describe_json_value(*it),
                    "The megabytes client prediction may keep of past steps; leave it out for 128 (48 on phones and "
                    "the web).");
        else
            p.out.policy.predictionHistoryMB = static_cast<int>(mb);
    }
    if (auto it = section.find("lobbies"); it != section.end()) {
        const std::string value = it->is_string() ? it->get<std::string>() : std::string();
        if (value != "platform" && value != "relay")
            p.issue("/network/lobbies",
                    "must be \"platform\" or \"relay\", got " +
                        (it->is_string() ? in_quotes(value) : describe_json_value(*it)),
                    "\"platform\": the store's lobbies; \"relay\": your own server (\"relay\": \"host:port\"). " +
                        did_you_mean(value, std::vector<std::string>{"platform", "relay"}));
        else
            p.out.policy.lobbies = value;
    }
    if (auto it = section.find("relay"); it != section.end()) {
        const std::string value = it->is_string() ? it->get<std::string>() : std::string();
        const bool spaces =
            std::any_of(value.begin(), value.end(), [](char c) { return static_cast<unsigned char>(c) <= ' '; });
        if (value.empty() || value.size() > 256 || spaces)
            p.issue("/network/relay",
                    "must be the address of your relay, got " +
                        (it->is_string() ? std::string("an empty, long or spaced string") : describe_json_value(*it)),
                    "\"host:port\", \"ws://host/path\" or \"wss://host/path\" (docs/NETWORKING_REALTIME.md).");
        else
            p.out.policy.relay = value;
    }
    if (auto it = section.find("webrtc"); it != section.end()) {
        const std::string value = it->is_string() ? it->get<std::string>() : std::string();
        if (value != "auto" && value != "off")
            p.issue("/network/webrtc",
                    "must be \"auto\" or \"off\", got " +
                        (it->is_string() ? in_quotes(value) : describe_json_value(*it)),
                    "\"auto\" (the default): web players take a WebRTC data channel when one opens; \"off\": they stay "
                    "on WebSocket. " +
                        did_you_mean(value, std::vector<std::string>{"auto", "off"}));
        else
            p.out.policy.webrtc = value == "auto";
    }
    if (auto it = section.find("iceServers"); it != section.end()) parse_ice_servers(p, *it);
    if (auto it = section.find("migration"); it != section.end()) {
        const std::string value = it->is_string() ? it->get<std::string>() : std::string();
        if (value != "off" && value != "known" && value != "full")
            p.issue("/network/migration",
                    "must be \"off\", \"known\" or \"full\", got " +
                        (it->is_string() ? in_quotes(value) : describe_json_value(*it)),
                    "\"known\": when the host goes, another player goes on with what it knows of the match; \"full\": "
                    "that player is told of everything all along; \"off\" (the default): the match ends. " +
                        did_you_mean(value, std::vector<std::string>{"off", "known", "full"}));
        else
            p.out.policy.migration = value;
    }
    auto hosts = section.find("hosts");
    if (hosts == section.end()) {
        // A game whose network is its players needs no list of web hosts.
        if (p.out.policy.lan || section.contains("lobbies") || section.contains("relay") ||
            section.contains("webrtc") || section.contains("iceServers") || section.contains("migration"))
            return std::move(p.out);
        // Only settings of prediction, or a game whose players meet through a platform: no host of its own.
        if ((section.contains("prediction") || section.contains("predictionHistoryMB")) && !section.contains("purpose"))
            return std::move(p.out);
        p.issue("/network/hosts", "missing: the section must list the hosts http.fetch may call",
                std::string("Add e.g. ") + kHostsExample +
                    ", or remove the \"network\" section if the game does not use the network.");
        return std::move(p.out);
    }
    if (!hosts->is_array()) {
        p.issue("/network/hosts", "must be a list of host names, got " + describe_json_value(*hosts),
                std::string("Example: ") + kHostsExample + ".");
        return std::move(p.out);
    }
    if (hosts->empty())
        p.issue("/network/hosts", "is empty",
                "List at least one host, or remove the \"network\" section if the game does not use the network.");
    if (hosts->size() > kMaxHosts)
        p.issue("/network/hosts",
                "has " + std::to_string(hosts->size()) + " entries; the most is " + std::to_string(kMaxHosts),
                "A game talks to a few servers. Use \"*.example.com\" for many subdomains of one domain.");
    std::set<std::string> seen;
    for (std::size_t i = 0; i < hosts->size() && i < kMaxHosts; ++i) {
        const std::string ptr = "/network/hosts/" + std::to_string(i);
        const Json& e = (*hosts)[i];
        if (!e.is_string()) {
            p.issue(ptr, "must be a host name string, got " + describe_json_value(e), "Example: \"api.example.com\".");
            continue;
        }
        const std::string entry = lower(e.get<std::string>());
        std::string hint;
        if (const std::string problem = host_problem(entry, hint); !problem.empty()) {
            p.issue(ptr, problem, hint);
            continue;
        }
        if (!seen.insert(entry).second) {
            p.issue(ptr, in_quotes(entry) + " is listed twice", "Remove the duplicate.", true);
            continue;
        }
        p.out.policy.hosts.push_back(entry);
    }
    if (!p.out.policy.hosts.empty() && p.out.policy.purpose.empty() && !section.contains("purpose"))
        p.issue("/network/purpose", "missing: say what the game sends over the network",
                "Add one sentence for the privacy notice, e.g. \"purpose\": \"Online leaderboard and the daily "
                "challenge.\" (docs/NETWORKING.md).",
                true);
    return std::move(p.out);
}

Result<NetworkPolicy> load_network(const Json& section) {
    NetworkParse parsed = parse_network(section);
    for (const NetworkIssue& i : parsed.issues)
        if (!i.warning) return i.to_error();
    return std::move(parsed.policy);
}

// ----------------------------------------------------------------------------------------- analytics, remote config ---
namespace {

// A key of the section that holds a number in [lo, hi] (integer when `whole`); reports and returns false when it does not.
bool number_field(Parser& p, const Json& section, const char* key, const std::string& section_ptr, double lo, double hi,
                  bool whole, double& out, const char* example) {
    auto it = section.find(key);
    if (it == section.end()) return true;
    const std::string ptr = section_ptr + "/" + key;
    if (!it->is_number() || (whole && !it->is_number_integer())) {
        p.issue(ptr,
                "must be " + std::string(whole ? "a whole number" : "a number") + ", got " + describe_json_value(*it),
                example);
        return false;
    }
    const double v = it->get<double>();
    if (v < lo || v > hi) {
        p.issue(ptr,
                "is " + describe_json_value(*it) + ", but it must be from " + Json(lo).dump() + " to " +
                    Json(hi).dump(),
                example);
        return false;
    }
    out = v;
    return true;
}

void unknown_keys(Parser& p, const Json& section, const std::string& section_ptr,
                  const std::vector<std::string>& known) {
    for (auto it = section.begin(); it != section.end(); ++it) {
        if (std::find(known.begin(), known.end(), it.key()) != known.end()) continue;
        std::string list;
        for (const std::string& k : known) list += (list.empty() ? "" : ", ") + in_quotes(k);
        p.issue(section_ptr + "/" + it.key(), "unknown key " + in_quotes(it.key()) + "; the keys here are " + list,
                did_you_mean(it.key(), known));
    }
}

// The URL field `key` of a section: https, host declared in "network". Returns the URL or "" after reporting.
std::string url_field(Parser& p, const Json& section, const char* key, const std::string& section_ptr,
                      const NetworkPolicy& network, const char* example) {
    const std::string ptr = section_ptr + "/" + key;
    auto it = section.find(key);
    if (it == section.end()) {
        p.issue(ptr,
                "missing: the section must say where to " +
                    std::string(key == std::string("endpoint") ? "send the events" : "read the values"),
                example);
        return {};
    }
    if (!it->is_string()) {
        p.issue(ptr, "must be an https:// URL string, got " + describe_json_value(*it), example);
        return {};
    }
    Result<HttpUrl> u = check_http_url(it->get<std::string>(), network);
    if (!u.ok()) {
        p.issue(ptr, u.error().message, u.error().hint);
        return {};
    }
    return u.value().url;
}

}  // namespace

bool AnalyticsParse::ok() const {
    return std::none_of(issues.begin(), issues.end(), [](const NetworkIssue& i) { return !i.warning; });
}

bool RemoteConfigParse::ok() const {
    return std::none_of(issues.begin(), issues.end(), [](const NetworkIssue& i) { return !i.warning; });
}

AnalyticsParse parse_analytics(const Json& section, const NetworkPolicy& network) {
    Parser p;
    AnalyticsParse out;
    const char* example = "Example: \"analytics\": {\"endpoint\": \"https://stats.example.com/events\", \"batch\": 20, "
                          "\"flushSeconds\": 30} "
                          "and \"network\": {\"hosts\": [\"stats.example.com\"]} (docs/ANALYTICS.md).";
    if (section.is_null()) return out;
    if (!section.is_object()) {
        p.issue("/analytics",
                "expected an object like {\"endpoint\": \"https://stats.example.com/events\"}, got " +
                    describe_json_value(section),
                example);
        out.issues = std::move(p.out.issues);
        return out;
    }
    unknown_keys(p, section, "/analytics", {"endpoint", "batch", "flushSeconds", "timeoutSeconds", "consentFromAds"});
    AnalyticsSettings s;
    s.endpoint = url_field(p, section, "endpoint", "/analytics", network, example);
    double v = 0;
    v = s.batch;
    if (number_field(p, section, "batch", "/analytics", 1, 100, true, v,
                     "Events that make a batch go out at once: 1 to 100 (default 20)."))
        s.batch = static_cast<int>(v);
    v = s.flushSeconds;
    if (number_field(p, section, "flushSeconds", "/analytics", 1, 3600, false, v,
                     "The longest an event waits before it is sent: 1 to 3600 seconds (default 30)."))
        s.flushSeconds = v;
    v = s.timeoutSeconds;
    if (number_field(p, section, "timeoutSeconds", "/analytics", 0.5, 120, false, v,
                     "Seconds one request may take: 0.5 to 120 (default 10)."))
        s.timeoutSeconds = v;
    if (auto it = section.find("consentFromAds"); it != section.end()) {
        if (!it->is_boolean())
            p.issue(
                "/analytics/consentFromAds", "must be true or false, got " + describe_json_value(*it),
                "true: until the player answers the analytics question, the ads consent decides (docs/ANALYTICS.md).");
        else
            s.consentFromAds = it->get<bool>();
    }
    s.configured = !s.endpoint.empty();
    out.issues = std::move(p.out.issues);
    out.settings = std::move(s);
    return out;
}

RemoteConfigParse parse_remote_config(const Json& section, const NetworkPolicy& network) {
    Parser p;
    RemoteConfigParse out;
    const char* example = "Example: \"remoteConfig\": {\"url\": \"https://cdn.example.com/config.json\"} and "
                          "\"network\": {\"hosts\": [\"cdn.example.com\"]} (docs/ANALYTICS.md).";
    if (section.is_null()) return out;
    if (!section.is_object()) {
        p.issue("/remoteConfig",
                "expected an object like {\"url\": \"https://cdn.example.com/config.json\"}, got " +
                    describe_json_value(section),
                example);
        out.issues = std::move(p.out.issues);
        return out;
    }
    unknown_keys(p, section, "/remoteConfig", {"url", "timeoutSeconds"});
    RemoteConfigSettings s;
    s.url = url_field(p, section, "url", "/remoteConfig", network, example);
    double v = s.timeoutSeconds;
    if (number_field(p, section, "timeoutSeconds", "/remoteConfig", 0.5, 30, false, v,
                     "Seconds the fetch may take: 0.5 to 30 (default 5)."))
        s.timeoutSeconds = v;
    s.configured = !s.url.empty();
    out.issues = std::move(p.out.issues);
    out.settings = std::move(s);
    return out;
}

// ---------------------------------------------------------------------------------------------------------- URLs ---
namespace {

// What differs between the addresses of http.fetch and those of websocket.connect: the two schemes and the name in messages.
struct UrlKind {
    const char* plain;   // "http" | "ws"
    const char* secure;  // "https" | "wss"
    const char* api;     // "http.fetch" | "websocket.connect"
};

Result<HttpUrl> parse_url_shape(const std::string& url, const UrlKind& kind) {
    const std::string plainScheme = kind.plain, secureScheme = kind.secure;
    const std::string shown = url.size() > 80 ? url.substr(0, 77) + "..." : url;
    if (url.empty())
        return make_error("the URL is empty",
                          "Pass an absolute address: \"" + secureScheme + "://api.example.com/path\".");
    if (url.size() > kMaxUrlBytes)
        return make_error("the URL is " + std::to_string(url.size()) + " bytes long; the most is " +
                              std::to_string(kMaxUrlBytes),
                          "Send long data in the body of a POST request, not in the address.");
    for (unsigned char c : url)
        if (c <= 0x20 || c == 0x7f)
            return make_error("the URL " + in_quotes(shown) + " has a space or control character",
                              "Write spaces as %20 (or encode the pieces with encodeURIComponent).");
    const std::size_t schemeEnd = url.find("://");
    if (schemeEnd == std::string::npos)
        return make_error("the URL " + in_quotes(shown) + " is not absolute", "Start it with " + secureScheme +
                                                                                  "://, e.g. \"" + secureScheme +
                                                                                  "://api.example.com/path\".");
    HttpUrl out;
    out.scheme = lower(url.substr(0, schemeEnd));
    if (out.scheme != secureScheme && out.scheme != plainScheme)
        return make_error("the URL " + in_quotes(shown) + " uses " + in_quotes(out.scheme) + ": " + kind.api +
                              " only speaks " + secureScheme,
                          "Use a " + secureScheme + ":// address.");
    const std::size_t authorityStart = schemeEnd + 3;
    const std::size_t authorityEnd = url.find_first_of("/?#", authorityStart);
    std::string authority = url.substr(
        authorityStart, authorityEnd == std::string::npos ? std::string::npos : authorityEnd - authorityStart);
    std::string rest = authorityEnd == std::string::npos ? std::string() : url.substr(authorityEnd);
    if (const std::size_t hash = rest.find('#'); hash != std::string::npos)
        rest.erase(hash);  // a fragment is never sent
    if (authority.find('@') != std::string::npos)
        return make_error(
            "the URL " + in_quotes(shown) + " has a user name or password",
            "Send credentials in a header (headers: { Authorization: \"Bearer ...\" }), never in the address.");
    std::string host = authority, port;
    if (!authority.empty() && authority[0] == '[') {
        const std::size_t close = authority.find(']');
        if (close == std::string::npos)
            return make_error("the URL " + in_quotes(shown) + " has an unclosed [ in the host",
                              "Write an IPv6 address as " + plainScheme + "://[::1]:8080/.");
        host = authority.substr(1, close - 1);
        const std::string after = authority.substr(close + 1);
        if (!after.empty()) {
            if (after[0] != ':')
                return make_error("the URL " + in_quotes(shown) + " has text after the IPv6 address",
                                  "Write [::1]:8080.");
            port = after.substr(1);
        }
    } else if (const std::size_t colon = authority.rfind(':'); colon != std::string::npos) {
        host = authority.substr(0, colon);
        port = authority.substr(colon + 1);
    }
    host = lower(host);
    if (host.empty())
        return make_error("the URL " + in_quotes(shown) + " has no host",
                          "Write it as " + secureScheme + "://host/path.");
    if (!(authority[0] == '[' ? is_ipv6_literal(host) : valid_domain(host)))
        return make_error("the URL " + in_quotes(shown) + " has an invalid host " + in_quotes(host),
                          "A host name has letters, digits, \"-\" and dots.");
    if (!port.empty()) {
        const bool digits =
            port.size() <= 5 && std::all_of(port.begin(), port.end(), [](unsigned char c) { return std::isdigit(c); });
        const int n = digits ? std::stoi(port) : 0;
        if (n < 1 || n > 65535)
            return make_error("the URL " + in_quotes(shown) + " has the port " + in_quotes(port) +
                                  ", which is not 1 to 65535",
                              "Write the port as a number after the host: " + secureScheme + "://host:8443/.");
        out.port = n;
    }
    out.host = host;
    out.url = out.scheme + "://" + (host.find(':') != std::string::npos ? "[" + host + "]" : host) +
              (port.empty() ? "" : ":" + std::to_string(out.port)) +
              (rest.empty() ? std::string("/") : (rest[0] == '/' ? rest : "/" + rest));
    return out;
}

// The host of an address against the game's declared hosts; the same errors for http.fetch and websocket.connect.
Result<void> check_declared_host(const std::string& host, const NetworkPolicy& policy, const char* api) {
    if (!policy.declared())
        return make_error(
            std::string("this game declares no network hosts, so ") + api + " cannot call " + in_quotes(host),
            "Declare the host in factoria.json: \"network\": {\"hosts\": [" + in_quotes(host) +
                "]}. The same list gives the Android export its INTERNET permission (docs/NETWORKING.md).");
    if (!policy.allows(host)) {
        std::string hint = did_you_mean(host, policy.hosts);
        if (!hint.empty()) hint += " ";
        hint += "Declared: " + [&] {
            std::string list;
            for (const std::string& h : policy.hosts) list += (list.empty() ? "" : ", ") + in_quotes(h);
            return list;
        }() + ". Add the host to factoria.json \"network\".\"hosts\" if the game should call it.";
        return make_error("the host " + in_quotes(host) + " is not declared in factoria.json \"network\".\"hosts\"",
                          hint);
    }
    return {};
}

}  // namespace

Result<HttpUrl> parse_http_url(const std::string& url) { return parse_url_shape(url, {"http", "https", "http.fetch"}); }

Result<HttpUrl> check_http_url(const std::string& url, const NetworkPolicy& policy) {
    Result<HttpUrl> parsed = parse_http_url(url);
    if (!parsed.ok()) return parsed;
    const HttpUrl& u = parsed.value();
    if (u.scheme == "http" && !NetworkPolicy::is_loopback(u.host))
        return make_error("http.fetch refuses the plain http:// address " + in_quotes(url),
                          "Use https://" + u.host +
                              "/... : only https is allowed (http:// works for localhost, 127.0.0.1 and ::1 while "
                              "developing). docs/NETWORKING.md, \"Which URLs\".");
    if (auto host = check_declared_host(u.host, policy, "http.fetch"); !host.ok()) return host.error();
    return parsed;
}

Result<WsUrl> parse_ws_url(const std::string& url) {
    Result<HttpUrl> shape = parse_url_shape(url, {"ws", "wss", "websocket.connect"});
    if (!shape.ok()) return shape.error();
    WsUrl out;
    out.scheme = shape->scheme;
    out.host = shape->host;
    out.port = shape->port;
    out.url = shape->url;
    return out;
}

Result<WsUrl> check_ws_url(const std::string& url, const NetworkPolicy& policy) {
    Result<WsUrl> parsed = parse_ws_url(url);
    if (!parsed.ok()) return parsed;
    const WsUrl& u = parsed.value();
    if (u.scheme == "ws" && !NetworkPolicy::is_loopback(u.host))
        return make_error("websocket.connect refuses the plain ws:// address " + in_quotes(url),
                          "Use wss://" + u.host +
                              "/... : only wss is allowed (ws:// works for localhost, 127.0.0.1 and ::1 while "
                              "developing). docs/NETWORKING.md, \"WebSocket\".");
    if (auto host = check_declared_host(u.host, policy, "websocket.connect"); !host.ok()) return host.error();
    return parsed;
}

}  // namespace fa
