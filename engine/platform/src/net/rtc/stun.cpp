// STUN (stun.h).
#include "stun.h"

#include <algorithm>
#include <cstring>

#include "fa/core/crypto.h"

namespace fa::net::rtc {

namespace {

constexpr std::uint8_t kCookie[4] = {0x21, 0x12, 0xA4, 0x42};
constexpr std::uint32_t kFingerprintXor = 0x5354554e;

constexpr std::uint16_t kMappedAddress = 0x0001, kUsername = 0x0006, kMessageIntegrity = 0x0008, kErrorCode = 0x0009,
                        kUnknownAttributes = 0x000A, kRealm = 0x0014, kNonce = 0x0015, kXorMapped = 0x0020,
                        kPriority = 0x0024, kUseCandidate = 0x0025, kFingerprint = 0x8028, kControlled = 0x8029,
                        kControlling = 0x802A;

std::uint16_t get16(const std::uint8_t* p) { return static_cast<std::uint16_t>((p[0] << 8) | p[1]); }
std::uint32_t get32(const std::uint8_t* p) {
    return (std::uint32_t(p[0]) << 24) | (std::uint32_t(p[1]) << 16) | (std::uint32_t(p[2]) << 8) | p[3];
}
void put16(Bytes& out, std::uint32_t v) {
    out.push_back(static_cast<std::uint8_t>(v >> 8));
    out.push_back(static_cast<std::uint8_t>(v));
}
void put32(Bytes& out, std::uint32_t v) {
    put16(out, v >> 16);
    put16(out, v & 0xFFFF);
}

std::optional<Address> xor_address(ByteView value, const std::uint8_t* header) {
    if (value.size() < 8) return std::nullopt;
    Address a;
    const std::size_t ipBytes = value[1] == 1 ? 4 : value[1] == 2 ? 16 : 0;
    if (ipBytes == 0 || value.size() != 4 + ipBytes) return std::nullopt;
    a.family = ipBytes == 4 ? Address::Family::IPv4 : Address::Family::IPv6;
    a.port = static_cast<std::uint16_t>(get16(value.data() + 2) ^ 0x2112);
    for (std::size_t i = 0; i < ipBytes; ++i)
        a.ip[i] = static_cast<std::uint8_t>(value[4 + i] ^ header[4 + i]);  // cookie, then the transaction id
    return a;
}

}  // namespace

std::array<std::uint8_t, 20> hmac_sha1(ByteView key, ByteView data) {
    std::array<std::uint8_t, 64> block{};
    if (key.size() > block.size()) {
        const auto digest = crypto::sha1(key);
        std::copy(digest.begin(), digest.end(), block.begin());
    } else {
        std::copy(key.begin(), key.end(), block.begin());
    }
    Bytes inner;
    inner.reserve(block.size() + data.size());
    for (const std::uint8_t b : block) inner.push_back(static_cast<std::uint8_t>(b ^ 0x36));
    inner.insert(inner.end(), data.begin(), data.end());
    const auto first = crypto::sha1(inner);
    std::array<std::uint8_t, 84> outer{};
    for (std::size_t i = 0; i < 64; ++i) outer[i] = static_cast<std::uint8_t>(block[i] ^ 0x5c);
    std::copy(first.begin(), first.end(), outer.begin() + 64);
    crypto::secure_zero(block);
    return crypto::sha1(outer);
}

std::uint32_t crc32_ieee(ByteView data) {
    std::uint32_t crc = 0xFFFFFFFFu;
    for (const std::uint8_t b : data) {
        crc ^= b;
        for (int i = 0; i < 8; ++i) crc = (crc >> 1) ^ (0xEDB88320u & (0u - (crc & 1u)));
    }
    return ~crc;
}

bool is_stun(ByteView datagram) {
    return datagram.size() >= kStunHeader && datagram[0] < 2 && std::memcmp(datagram.data() + 4, kCookie, 4) == 0;
}

std::optional<StunMessage> parse_stun(ByteView d) {
    if (!is_stun(d) || d.size() % 4 != 0 || get16(d.data() + 2) != d.size() - kStunHeader) return std::nullopt;
    StunMessage m;
    m.type = get16(d.data());
    std::copy_n(d.begin() + 8, 12, m.transaction.begin());
    std::size_t at = kStunHeader;
    while (at < d.size()) {
        if (d.size() - at < 4 || m.fingerprint) return std::nullopt;  // nothing comes after FINGERPRINT
        const std::uint16_t type = get16(d.data() + at);
        const std::size_t length = get16(d.data() + at + 2);
        const std::size_t padded = (length + 3) & ~std::size_t(3);
        if (padded > d.size() - at - 4) return std::nullopt;
        const ByteView value = d.subspan(at + 4, length);
        if (type == kFingerprint) {
            if (length != 4 || get32(value.data()) != (crc32_ieee(d.first(at)) ^ kFingerprintXor)) return std::nullopt;
            m.fingerprint = true;
        } else if (m.integrityAt == 0) {  // what follows MESSAGE-INTEGRITY is not protected by it and is ignored
            switch (type) {
                case kMessageIntegrity:
                    if (length != 20) return std::nullopt;
                    m.integrityAt = at;
                    break;
                case kUsername:
                    if (length > 512) return std::nullopt;
                    m.username = std::string_view(reinterpret_cast<const char*>(value.data()), value.size());
                    break;
                case kXorMapped: m.mapped = xor_address(value, d.data()); break;
                case kPriority:
                    if (length != 4) return std::nullopt;
                    m.priority = get32(value.data());
                    break;
                case kUseCandidate: m.useCandidate = true; break;
                case kControlled: m.controlled = true; break;
                case kControlling: m.controlling = true; break;
                case kErrorCode:
                    if (length < 4) return std::nullopt;
                    m.error = (value[2] & 7) * 100 + value[3];
                    break;
                case kMappedAddress:
                case kUnknownAttributes:
                case kRealm:
                case kNonce: break;
                default:
                    if (type < 0x8000 && m.unknownCount < m.unknown.size()) m.unknown[m.unknownCount++] = type;
                    break;
            }
        }
        at += 4 + padded;
    }
    return m;
}

bool stun_integrity_ok(ByteView datagram, const StunMessage& message, std::string_view password) {
    const std::size_t at = message.integrityAt;
    if (at < kStunHeader || datagram.size() < at + 24) return false;
    // The length in the header is taken as ending with MESSAGE-INTEGRITY.
    Bytes covered(datagram.begin(), datagram.begin() + static_cast<std::ptrdiff_t>(at));
    const std::size_t length = at - kStunHeader + 24;
    covered[2] = static_cast<std::uint8_t>(length >> 8);
    covered[3] = static_cast<std::uint8_t>(length);
    const auto mac = hmac_sha1(crypto::as_bytes(password), covered);
    return crypto::constant_time_equal(mac, datagram.subspan(at + 4, 20));
}

StunWriter::StunWriter(std::uint16_t type, const StunTransaction& transaction) {
    out_.reserve(128);
    put16(out_, type);
    put16(out_, 0);
    out_.resize(8);
    std::copy_n(kCookie, 4, out_.begin() + 4);
    out_.resize(kStunHeader);
    std::copy(transaction.begin(), transaction.end(), out_.begin() + 8);
}

void StunWriter::attribute(std::uint16_t type, ByteView value) {
    put16(out_, type);
    put16(out_, static_cast<std::uint32_t>(value.size()));
    out_.insert(out_.end(), value.begin(), value.end());
    while (out_.size() % 4 != 0) out_.push_back(0);
    set_length(out_.size() - kStunHeader);
}

void StunWriter::set_length(std::size_t attributeBytes) {
    out_[2] = static_cast<std::uint8_t>(attributeBytes >> 8);
    out_[3] = static_cast<std::uint8_t>(attributeBytes);
}

void StunWriter::username(std::string_view value) { attribute(kUsername, crypto::as_bytes(value)); }

void StunWriter::priority(std::uint32_t value) {
    Bytes v;
    put32(v, value);
    attribute(kPriority, v);
}

void StunWriter::use_candidate() { attribute(kUseCandidate, {}); }

void StunWriter::controlling(std::uint64_t tieBreaker) {
    Bytes v;
    put32(v, static_cast<std::uint32_t>(tieBreaker >> 32));
    put32(v, static_cast<std::uint32_t>(tieBreaker));
    attribute(kControlling, v);
}

void StunWriter::controlled(std::uint64_t tieBreaker) {
    Bytes v;
    put32(v, static_cast<std::uint32_t>(tieBreaker >> 32));
    put32(v, static_cast<std::uint32_t>(tieBreaker));
    attribute(kControlled, v);
}

void StunWriter::xor_mapped(const Address& address) {
    const std::size_t ipBytes = address.family == Address::Family::IPv6 ? 16 : 4;
    Bytes v;
    v.push_back(0);
    v.push_back(ipBytes == 16 ? 2 : 1);
    put16(v, static_cast<std::uint32_t>(address.port ^ 0x2112));
    for (std::size_t i = 0; i < ipBytes; ++i)
        v.push_back(static_cast<std::uint8_t>(address.ip[i] ^ out_[4 + i]));
    attribute(kXorMapped, v);
}

void StunWriter::error(int code, std::string_view reason) {
    Bytes v(4);
    v[2] = static_cast<std::uint8_t>(code / 100);
    v[3] = static_cast<std::uint8_t>(code % 100);
    v.insert(v.end(), reason.begin(), reason.end());
    attribute(kErrorCode, v);
}

void StunWriter::unknown_attributes(std::span<const std::uint16_t> types) {
    Bytes v;
    for (const std::uint16_t t : types) put16(v, t);
    attribute(kUnknownAttributes, v);
}

Bytes StunWriter::finish(std::string_view password) {
    if (!password.empty()) {
        set_length(out_.size() - kStunHeader + 24);
        const auto mac = hmac_sha1(crypto::as_bytes(password), out_);
        attribute(kMessageIntegrity, mac);
    }
    set_length(out_.size() - kStunHeader + 8);
    Bytes v;
    put32(v, crc32_ieee(out_) ^ kFingerprintXor);
    attribute(kFingerprint, v);
    return std::move(out_);
}

}  // namespace fa::net::rtc
