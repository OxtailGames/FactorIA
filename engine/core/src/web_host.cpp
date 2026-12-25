#include "fa/core/web_host.h"

#include <algorithm>
#include <array>
#include <cstdint>

#include "fa/core/strings.h"

namespace fa {

namespace {

struct HostPort {
    std::string host;  // lower case, no trailing dot, an IPv6 address canonical in its brackets; "" = not a host
    int port = 0;      // 0 = none
};

bool is_digit(char c) { return c >= '0' && c <= '9'; }

bool is_hex(char c) { return is_digit(c) || (c >= 'a' && c <= 'f') || (c >= 'A' && c <= 'F'); }

int hex_value(char c) { return is_digit(c) ? c - '0' : (c | 0x20) - 'a' + 10; }

// Anything but a letter, a digit and . - _ (a host name), '*' (an entry's wildcard), ':' (the port, or the groups of an IPv6
// address) and '[' ']' (its brackets): what a host never holds. A whitelist, so "a@b", "evil.com/@a.example.com" and
// "evil.com%2f.example.com" (a percent-encoded slash) are never taken for the host they end with.
bool has_non_host_byte(std::string_view s) {
    for (char c : s) {
        const bool ok = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || is_digit(c) || c == '.' || c == '-' ||
                        c == '_' || c == '*' || c == ':' || c == '[' || c == ']';
        if (!ok) return true;
    }
    return false;
}

// 1 to 65535 in digits without a leading zero; -1 otherwise.
int parse_port(std::string_view s) {
    if (s.empty() || s.size() > 5 || s[0] == '0') return -1;
    int n = 0;
    for (char c : s) {
        if (!is_digit(c)) return -1;
        n = n * 10 + (c - '0');
    }
    return n <= 65535 ? n : -1;
}

// "host", "host:port", "[v6]" or "[v6]:port" -> its parts; an empty host when `s` is none of these.
HostPort split_host_port(std::string_view s) {
    HostPort out;
    if (s.empty() || has_non_host_byte(s)) return out;
    std::string_view host = s, port;
    if (s[0] == '[') {
        const std::size_t close = s.find(']');
        if (close == std::string_view::npos) return out;
        if (close + 1 < s.size()) {
            if (s[close + 1] != ':') return out;
            port = s.substr(close + 2);
            if (port.empty()) return out;
        }
        const std::optional<std::string> v6 = canonical_ipv6(s.substr(1, close - 1));
        if (!v6) return out;
        if (!port.empty()) {
            out.port = parse_port(port);
            if (out.port < 0) {
                out.port = 0;
                return out;
            }
        }
        out.host = "[" + *v6 + "]";
        return out;
    }
    if (const std::size_t colon = s.find(':'); colon != std::string_view::npos) {
        if (s.find(':', colon + 1) != std::string_view::npos) return out;  // an IPv6 address has to be in brackets
        host = s.substr(0, colon);
        port = s.substr(colon + 1);
        out.port = parse_port(port);
        if (out.port < 0) {
            out.port = 0;
            return out;
        }
    }
    std::string name = to_lower(host);
    if (!name.empty() && name.back() == '.') name.pop_back();
    if (name.empty() || name.back() == '.') return out;
    out.host = std::move(name);
    return out;
}

// True when every label after the last dot is digits: such a name is an IP address to a browser, never a domain.
bool last_label_numeric(std::string_view name) {
    const std::size_t dot = name.rfind('.');
    const std::string_view last = dot == std::string_view::npos ? name : name.substr(dot + 1);
    if (last.empty()) return false;
    for (char c : last)
        if (!is_digit(c)) return false;
    return true;
}

// `entry` is an entry's host ("example.com", "*.example.com"), `host` a host; both from split_host_port.
bool host_matches(const std::string& entry, const std::string& host) {
    if (entry.size() > 2 && entry[0] == '*' && entry[1] == '.') {
        const std::string_view suffix = std::string_view(entry).substr(1);  // ".example.com"
        if (last_label_numeric(suffix.substr(1))) return false;             // "*.1.2.3": an address has no subdomains
        return host.size() > suffix.size() && ends_with(host, suffix) && host[0] != '[';
    }
    return entry == host;
}

int default_port(std::string_view scheme) { return scheme == "https" ? 443 : 80; }

bool parse_v4(std::string_view s, std::array<std::uint16_t, 2>& groups) {
    const std::vector<std::string> octets = split(s, '.', /*skipEmpty=*/false);
    if (octets.size() != 4) return false;
    int value[4];
    for (std::size_t i = 0; i < 4; ++i) {
        const std::string& o = octets[i];
        if (o.empty() || o.size() > 3 || (o.size() > 1 && o[0] == '0')) return false;
        int n = 0;
        for (char c : o) {
            if (!is_digit(c)) return false;
            n = n * 10 + (c - '0');
        }
        if (n > 255) return false;
        value[i] = n;
    }
    groups[0] = static_cast<std::uint16_t>(value[0] << 8 | value[1]);
    groups[1] = static_cast<std::uint16_t>(value[2] << 8 | value[3]);
    return true;
}

// The groups of one side of the "::" (or of the whole address); the last token of the address may be an IPv4 address.
bool parse_groups(std::string_view part, bool mayEndInV4, std::vector<std::uint16_t>& out) {
    if (part.empty()) return true;
    const std::vector<std::string> tokens = split(part, ':', /*skipEmpty=*/false);
    for (std::size_t i = 0; i < tokens.size(); ++i) {
        const std::string& t = tokens[i];
        if (t.empty()) return false;
        if (t.find('.') != std::string::npos) {
            std::array<std::uint16_t, 2> v4{};
            if (!mayEndInV4 || i + 1 != tokens.size() || !parse_v4(t, v4)) return false;
            out.push_back(v4[0]);
            out.push_back(v4[1]);
            continue;
        }
        if (t.size() > 4) return false;
        std::uint16_t g = 0;
        for (char c : t) {
            if (!is_hex(c)) return false;
            g = static_cast<std::uint16_t>(g << 4 | hex_value(c));
        }
        out.push_back(g);
    }
    return true;
}

}  // namespace

std::optional<std::string> canonical_ipv6(std::string_view address) {
    if (address.empty() || address.size() > 45) return std::nullopt;
    for (char c : address)
        if (!is_hex(c) && c != ':' && c != '.') return std::nullopt;
    std::string_view head = address, tail;
    bool compressed = false;
    if (const std::size_t dbl = address.find("::"); dbl != std::string_view::npos) {
        if (address.find("::", dbl + 1) != std::string_view::npos) return std::nullopt;  // ":::" or a second "::"
        head = address.substr(0, dbl);
        tail = address.substr(dbl + 2);
        compressed = true;
    }
    std::vector<std::uint16_t> before, after;
    if (!parse_groups(head, /*mayEndInV4=*/!compressed, before) || !parse_groups(tail, /*mayEndInV4=*/true, after))
        return std::nullopt;
    std::array<std::uint16_t, 8> g{};
    if (compressed) {
        if (before.size() + after.size() > 7) return std::nullopt;
        for (std::size_t i = 0; i < before.size(); ++i) g[i] = before[i];
        for (std::size_t i = 0; i < after.size(); ++i) g[8 - after.size() + i] = after[i];
    } else {
        if (before.size() != 8) return std::nullopt;
        for (std::size_t i = 0; i < 8; ++i) g[i] = before[i];
    }
    // The longest run of zero groups (two or more), the first when tied, becomes "::".
    std::size_t bestAt = 0, bestLen = 0;
    for (std::size_t i = 0; i < 8;) {
        if (g[i] != 0) {
            ++i;
            continue;
        }
        std::size_t j = i;
        while (j < 8 && g[j] == 0) ++j;
        if (j - i > bestLen) {
            bestAt = i;
            bestLen = j - i;
        }
        i = j;
    }
    if (bestLen < 2) bestLen = 0;
    static const char* kDigits = "0123456789abcdef";
    std::string out;
    for (std::size_t i = 0; i < 8; ++i) {
        if (bestLen > 0 && i == bestAt) {
            out += "::";
            i += bestLen - 1;
            continue;
        }
        if (!out.empty() && out.back() != ':') out += ':';
        char buf[4];
        int n = 0;
        for (int shift = 12; shift >= 0; shift -= 4) {
            const int d = (g[i] >> shift) & 0xf;
            if (n > 0 || d != 0 || shift == 0) buf[n++] = kDigits[d];
        }
        out.append(buf, static_cast<std::size_t>(n));
    }
    return out;
}

bool web_host_allowed(std::string_view host, std::span<const std::string> allowed) {
    if (allowed.empty()) return true;
    const HostPort h = split_host_port(host);
    if (h.host.empty()) return false;
    for (const std::string& entry : allowed) {
        const HostPort e = split_host_port(entry);
        if (e.host.empty()) continue;
        if (e.port != 0 && e.port != h.port) continue;
        if (host_matches(e.host, h.host)) return true;
    }
    return false;
}

bool web_origin_allowed(std::string_view origin, std::span<const std::string> allowed) {
    struct Parts {
        std::string scheme;
        HostPort hp;
    };
    const auto parse = [](std::string_view o) {
        Parts p;
        const std::size_t sep = o.find("://");
        if (sep == std::string_view::npos) return p;
        const std::string scheme = to_lower(o.substr(0, sep));
        if (scheme != "http" && scheme != "https") return p;
        std::string_view authority = o.substr(sep + 3);
        if (!authority.empty() && authority.back() == '/') authority.remove_suffix(1);
        p.hp = split_host_port(authority);
        if (p.hp.port == default_port(scheme)) p.hp.port = 0;
        if (!p.hp.host.empty()) p.scheme = scheme;
        return p;
    };
    const Parts o = parse(origin);
    if (o.scheme.empty()) return false;
    for (const std::string& entry : allowed) {
        const Parts e = parse(entry);
        if (e.scheme != o.scheme || e.hp.port != o.hp.port) continue;
        if (host_matches(e.hp.host, o.hp.host)) return true;
    }
    return false;
}

bool web_host_is_loopback(std::string_view host) {
    const HostPort h = split_host_port(host);
    return h.host == "localhost" || h.host == "127.0.0.1" || h.host == "[::1]" || ends_with(h.host, ".localhost");
}

WebHostVerdict web_host_verdict(const WebHostInputs& in, std::span<const std::string> allowedHosts,
                                std::span<const std::string> frameAncestors) {
    WebHostVerdict v;
    if (allowedHosts.empty() && frameAncestors.empty()) return v;
    if (!allowedHosts.empty() && !web_host_is_loopback(in.host) && !web_host_allowed(in.host, allowedHosts)) {
        v.refusal = WebHostRefusal::Host;
        v.reason = "the page runs on '" + in.host + "', which export.web.allowedHosts does not list";
        return v;
    }
    if (!in.framed) return v;
    if (in.ancestors.empty()) {
        v.refusal = WebHostRefusal::FramedUnknown;
        v.reason = "the page is framed and the browser does not say by which page";
        return v;
    }
    const std::string own = to_lower(in.origin);
    for (const std::string& ancestor : in.ancestors) {
        if (!own.empty() && own != "null" && to_lower(ancestor) == own) continue;  // 'self'
        if (web_origin_allowed(ancestor, frameAncestors)) continue;
        v.refusal = WebHostRefusal::Framed;
        v.reason = "the page is framed by '" + ancestor + "', which export.web.frameAncestors does not list";
        return v;
    }
    return v;
}

WebAccessRules web_access_rules(const Json& projectRaw) {
    WebAccessRules rules;
    if (!projectRaw.is_object()) return rules;
    const auto exp = projectRaw.find("export");
    if (exp == projectRaw.end() || !exp->is_object()) return rules;
    const auto web = exp->find("web");
    if (web == exp->end() || !web->is_object()) return rules;
    const auto strings = [&](const char* key, std::vector<std::string>& out) {
        const auto it = web->find(key);
        if (it == web->end() || !it->is_array()) return;
        for (const Json& item : *it)
            if (item.is_string()) out.push_back(item.get<std::string>());
    };
    strings("allowedHosts", rules.allowedHosts);
    strings("frameAncestors", rules.frameAncestors);
    if (const auto it = web->find("fallbackUrl"); it != web->end() && it->is_string())
        rules.fallbackUrl = it->get<std::string>();
    return rules;
}

WebXrRules web_xr_rules(const Json& projectRaw) {
    WebXrRules rules;
    const auto child = [](const Json* object, const char* key) -> const Json* {
        if (!object || !object->is_object()) return nullptr;
        const auto it = object->find(key);
        return it == object->end() ? nullptr : &*it;
    };
    const Json* xr = child(child(child(&projectRaw, "export"), "web"), "xr");
    const auto text = [&](const Json* object, const char* key, std::string& out) {
        const Json* value = child(object, key);
        if (value && value->is_string() && !value->get_ref<const std::string&>().empty())
            out = value->get<std::string>();
    };
    const auto number = [&](const char* key, double lowest, double highest, float& out) {
        const Json* value = child(xr, key);
        if (value && value->is_number()) out = static_cast<float>(std::clamp(value->get<double>(), lowest, highest));
    };
    std::string mode, position;
    text(xr, "mode", mode);
    rules.augmented = mode == "ar";
    const Json* button = child(xr, "button");
    text(button, "text", rules.buttonText);
    text(button, "key", rules.buttonKey);
    text(button, "color", rules.buttonColor);
    text(button, "background", rules.buttonBackground);
    text(button, "position", position);
    rules.buttonCentre = position == "center";
    number("framebufferScale", 0.25, 2.0, rules.framebufferScale);
    number("foveation", 0.0, 1.0, rules.foveation);
    return rules;
}

bool web_fallback_url_usable(std::string_view url) {
    for (char c : url) {
        const unsigned char u = static_cast<unsigned char>(c);
        if (u <= ' ' || u >= 0x7f || c == '\\' || c == '"' || c == '\'' || c == '<' || c == '>') return false;
    }
    const std::size_t sep = url.find("://");
    if (sep == std::string_view::npos) return false;
    const std::string scheme = to_lower(url.substr(0, sep));
    std::string_view authority = url.substr(sep + 3);
    authority = authority.substr(0, authority.find_first_of("/?#"));
    if (authority.empty() || authority.find('@') != std::string_view::npos) return false;
    if (scheme == "https") return true;
    return scheme == "http" && web_host_is_loopback(authority);
}

}  // namespace fa
