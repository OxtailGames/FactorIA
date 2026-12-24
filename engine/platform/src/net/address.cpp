#include "fa/platform/net/address.h"

#include <cstdio>
#include <vector>

namespace fa::net {
namespace {

bool parse_u32(std::string_view s, u32 maxValue, u32& out) {
    if (s.empty() || s.size() > 10) return false;
    u64 v = 0;
    for (const char c : s) {
        if (c < '0' || c > '9') return false;
        v = v * 10 + u64(c - '0');
    }
    if (v > maxValue) return false;
    out = u32(v);
    return true;
}

bool parse_ipv4(std::string_view s, u8 out[4]) {
    for (int i = 0; i < 4; ++i) {
        const std::size_t dot = s.find('.');
        if ((dot == std::string_view::npos) != (i == 3)) return false;
        const std::string_view part = s.substr(0, dot);
        u32 v = 0;
        if (part.size() > 3 || (part.size() > 1 && part[0] == '0') || !parse_u32(part, 255, v)) return false;
        out[i] = u8(v);
        if (i < 3) s.remove_prefix(dot + 1);
    }
    return true;
}

int hex_digit(char c) {
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    if (c >= 'A' && c <= 'F') return c - 'A' + 10;
    return -1;
}

// The groups on one side of "::". An IPv4 address may be the last one (it counts as two).
bool parse_groups(std::string_view s, bool allowIpv4, std::vector<u16>& out) {
    if (s.empty()) return true;
    for (;;) {
        const std::size_t colon = s.find(':');
        const std::string_view part = s.substr(0, colon);
        if (colon == std::string_view::npos && allowIpv4 && part.find('.') != std::string_view::npos) {
            u8 v4[4];
            if (!parse_ipv4(part, v4)) return false;
            out.push_back(u16((v4[0] << 8) | v4[1]));
            out.push_back(u16((v4[2] << 8) | v4[3]));
            return out.size() <= 8;
        }
        if (part.empty() || part.size() > 4) return false;
        u32 v = 0;
        for (const char c : part) {
            const int d = hex_digit(c);
            if (d < 0) return false;
            v = v * 16 + u32(d);
        }
        out.push_back(u16(v));
        if (out.size() > 8) return false;
        if (colon == std::string_view::npos) return true;
        s.remove_prefix(colon + 1);
    }
}

bool parse_ipv6(std::string_view s, u8 out[16], u32& scope) {
    scope = 0;
    const std::size_t percent = s.find('%');
    if (percent != std::string_view::npos) {
        if (!parse_u32(s.substr(percent + 1), 0xffffffffu, scope)) return false;
        s = s.substr(0, percent);
    }
    std::vector<u16> head, tail;
    const std::size_t gap = s.find("::");
    if (gap == std::string_view::npos) {
        if (!parse_groups(s, true, head) || head.size() != 8) return false;
    } else {
        if (!parse_groups(s.substr(0, gap), false, head)) return false;
        if (!parse_groups(s.substr(gap + 2), true, tail)) return false;
        if (head.size() + tail.size() > 7) return false;
    }
    u16 groups[8] = {};
    for (std::size_t i = 0; i < head.size(); ++i) groups[i] = head[i];
    for (std::size_t i = 0; i < tail.size(); ++i) groups[8 - tail.size() + i] = tail[i];
    for (int i = 0; i < 8; ++i) {
        out[2 * i] = u8(groups[i] >> 8);
        out[2 * i + 1] = u8(groups[i] & 0xff);
    }
    return true;
}

Error bad_address(std::string_view text, const char* why) {
    return Error{"not a network address: '" + std::string(text) + "' (" + why + ")",
                 "Write it as \"127.0.0.1:7777\" or \"[::1]:7777\"."};
}

}  // namespace

bool Address::operator<(const Address& o) const {
    if (family != o.family) return family < o.family;
    if (ip != o.ip) return ip < o.ip;
    if (port != o.port) return port < o.port;
    return scope < o.scope;
}

std::string Address::host() const {
    char buf[64];
    if (family == Family::IPv4) {
        std::snprintf(buf, sizeof buf, "%u.%u.%u.%u", unsigned(ip[0]), unsigned(ip[1]), unsigned(ip[2]),
                      unsigned(ip[3]));
        return buf;
    }
    if (family != Family::IPv6) return {};
    u16 g[8];
    for (int i = 0; i < 8; ++i) g[i] = u16((ip[std::size_t(2 * i)] << 8) | ip[std::size_t(2 * i + 1)]);
    // RFC 5952: "::" replaces the longest run of two or more zero groups.
    int bestAt = -1, bestLen = 1;
    for (int i = 0; i < 8; ++i) {
        int n = 0;
        while (i + n < 8 && g[i + n] == 0) ++n;
        if (n > bestLen) {
            bestAt = i;
            bestLen = n;
        }
    }
    std::string s;
    for (int i = 0; i < 8; ++i) {
        if (i == bestAt) {
            s += "::";
            i += bestLen - 1;
            continue;
        }
        if (!s.empty() && s.back() != ':') s += ':';
        std::snprintf(buf, sizeof buf, "%x", unsigned(g[i]));
        s += buf;
    }
    if (scope != 0) s += "%" + std::to_string(scope);
    return s;
}

std::string Address::to_string() const {
    if (!valid()) return "(no address)";
    const std::string h = host();
    return (family == Family::IPv6 ? "[" + h + "]" : h) + ":" + std::to_string(port);
}

Address Address::loopback(Family family, u16 port) {
    Address a;
    a.family = family;
    a.port = port;
    if (family == Family::IPv4) {
        a.ip[0] = 127;
        a.ip[3] = 1;
    } else {
        a.ip[15] = 1;
    }
    return a;
}

Address Address::any(Family family, u16 port) {
    Address a;
    a.family = family;
    a.port = port;
    return a;
}

Result<HostPort> split_host_port(std::string_view text, u16 defaultPort) {
    HostPort out;
    out.port = defaultPort;
    std::string_view port;
    bool hasPort = false;
    if (!text.empty() && text.front() == '[') {
        const std::size_t close = text.find(']');
        if (close == std::string_view::npos) return bad_address(text, "'[' without ']'");
        out.host = std::string(text.substr(1, close - 1));
        const std::string_view rest = text.substr(close + 1);
        if (!rest.empty()) {
            if (rest.front() != ':') return bad_address(text, "after ']' comes ':port'");
            port = rest.substr(1);
            hasPort = true;
        }
    } else {
        const std::size_t colon = text.find(':');
        if (colon != std::string_view::npos && text.find(':', colon + 1) == std::string_view::npos) {
            out.host = std::string(text.substr(0, colon));
            port = text.substr(colon + 1);
            hasPort = true;
        } else {
            out.host = std::string(text);  // a bare name, IPv4 address or IPv6 address
        }
    }
    if (out.host.empty()) return bad_address(text, "no host");
    if (hasPort) {
        u32 v = 0;
        if (!parse_u32(port, 65535, v)) return bad_address(text, "the port is a number from 0 to 65535");
        out.port = u16(v);
    }
    return out;
}

Result<Address> Address::parse(std::string_view text, u16 defaultPort) {
    auto hp = split_host_port(text, defaultPort);
    if (!hp.ok()) return hp.error();
    Address a;
    a.port = hp->port;
    if (hp->host.find(':') != std::string::npos) {
        if (!parse_ipv6(hp->host, a.ip.data(), a.scope)) return bad_address(text, "bad IPv6 address");
        a.family = Family::IPv6;
    } else {
        if (!parse_ipv4(hp->host, a.ip.data()))
            return bad_address(text, "not a numeric address; host names are resolved by connect_udp, not here");
        a.family = Family::IPv4;
    }
    return a;
}

}  // namespace fa::net
