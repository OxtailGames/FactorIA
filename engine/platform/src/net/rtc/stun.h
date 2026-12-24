// STUN (RFC 8489) as far as ICE needs it: binding requests and responses, XOR-MAPPED-ADDRESS, the ICE attributes of
// RFC 8445, MESSAGE-INTEGRITY with a short-term password and FINGERPRINT. The reader takes untrusted bytes: it checks
// every length against what is there and allocates nothing (what it returns points into the input).
#pragma once

#include <array>
#include <cstdint>
#include <optional>
#include <span>
#include <string_view>
#include <vector>

#include "fa/platform/net/address.h"

namespace fa::net::rtc {

using ByteView = std::span<const std::uint8_t>;
using Bytes = std::vector<std::uint8_t>;
using StunTransaction = std::array<std::uint8_t, 12>;

inline constexpr std::uint16_t kStunBindingRequest = 0x0001;
inline constexpr std::uint16_t kStunBindingSuccess = 0x0101;
inline constexpr std::uint16_t kStunBindingError = 0x0111;
inline constexpr std::size_t kStunHeader = 20;
inline constexpr std::size_t kStunUnknownMax = 8;

struct StunMessage {
    std::uint16_t type = 0;
    StunTransaction transaction{};
    std::string_view username;
    std::optional<Address> mapped;
    std::optional<std::uint32_t> priority;
    bool useCandidate = false;
    bool controlling = false;
    bool controlled = false;
    int error = 0;  // the code of ERROR-CODE, 0 without one
    // Where the MESSAGE-INTEGRITY attribute starts, 0 without one.
    std::size_t integrityAt = 0;
    bool fingerprint = false;
    // The attributes that must be understood and are not (the first kStunUnknownMax of them).
    std::array<std::uint16_t, kStunUnknownMax> unknown{};
    std::size_t unknownCount = 0;
};

// Whether the datagram is a STUN message and not one of our own or DTLS (RFC 7983): the first byte 0 or 1 and the magic
// cookie.
bool is_stun(ByteView datagram);

// std::nullopt for anything malformed, or a FINGERPRINT that does not match. MESSAGE-INTEGRITY is not checked here.
std::optional<StunMessage> parse_stun(ByteView datagram);

// Whether the message's MESSAGE-INTEGRITY is the one of `password`.
bool stun_integrity_ok(ByteView datagram, const StunMessage& message, std::string_view password);

class StunWriter {
public:
    StunWriter(std::uint16_t type, const StunTransaction& transaction);
    void attribute(std::uint16_t type, ByteView value);
    void username(std::string_view value);
    void priority(std::uint32_t value);
    void use_candidate();
    void controlling(std::uint64_t tieBreaker);
    void controlled(std::uint64_t tieBreaker);
    void xor_mapped(const Address& address);
    void error(int code, std::string_view reason);
    void unknown_attributes(std::span<const std::uint16_t> types);
    // Adds MESSAGE-INTEGRITY (when `password` is not empty) and FINGERPRINT and gives the message.
    Bytes finish(std::string_view password);

private:
    void set_length(std::size_t attributeBytes);
    Bytes out_;
};

std::array<std::uint8_t, 20> hmac_sha1(ByteView key, ByteView data);  // RFC 2104
std::uint32_t crc32_ieee(ByteView data);

}  // namespace fa::net::rtc
