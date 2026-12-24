// Network addresses of the real-time transport (fa/platform/net/transport.h). Numeric only: parsing never looks a name up,
// so it is safe on the game thread.
#pragma once

#include <algorithm>
#include <array>
#include <cstddef>
#include <string>
#include <string_view>

#include "fa/core/types.h"

namespace fa::net {

struct Address {
    enum class Family : u8 { None, IPv4, IPv6 };

    Family family = Family::None;
    std::array<u8, 16> ip{};  // IPv4 uses the first 4 bytes
    u16 port = 0;
    u32 scope = 0;  // the IPv6 zone of a link-local address (an interface index), 0 = none

    bool valid() const { return family != Family::None; }
    bool operator==(const Address& o) const {
        return family == o.family && port == o.port && scope == o.scope && ip == o.ip;
    }
    bool operator!=(const Address& o) const { return !(*this == o); }
    bool operator<(const Address& o) const;
    // How many bytes of `ip` tell one user from another, what a limit per address counts by: all of an IPv4 address,
    // the first 64 bits of an IPv6 one (its holder has every address below them), all 16 of a link-local IPv6 one.
    std::size_t host_bytes() const {
        if (family == Family::IPv4) return 4;
        return ip[0] == 0xfe && (ip[1] & 0xc0) == 0x80 ? 16 : 8;
    }
    // Same family and the same host_bytes() (any port).
    bool same_host(const Address& o) const {
        return family == o.family && scope == o.scope && host_bytes() == o.host_bytes() &&
               std::equal(ip.begin(), ip.begin() + static_cast<std::ptrdiff_t>(host_bytes()), o.ip.begin());
    }
    // 127.0.0.0/8 or ::1.
    bool is_loopback() const {
        if (family == Family::IPv4) return ip[0] == 127;
        return family == Family::IPv6 && ip == loopback(Family::IPv6, 0).ip;
    }

    std::string host() const;       // "127.0.0.1", "::1", "fe80::1%4"
    std::string to_string() const;  // "127.0.0.1:7777", "[::1]:7777"

    static Address loopback(Family of, u16 atPort);
    static Address any(Family of, u16 atPort);  // every interface: 0.0.0.0 or ::

    // "1.2.3.4:5", "[::1]:5", "1.2.3.4", "::1" (the port is then `defaultPort`). A host name is an Error.
    static Result<Address> parse(std::string_view text, u16 defaultPort = 0);
};

struct HostPort {
    std::string host;  // a name or a numeric address, without brackets
    u16 port = 0;
};

// Splits "name:port", "[v6]:port" or a bare host (the port is then `defaultPort`).
Result<HostPort> split_host_port(std::string_view text, u16 defaultPort = 0);

}  // namespace fa::net
