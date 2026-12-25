// The byte formats of DTLS 1.2 (RFC 6347, RFC 5246) that dtls.h speaks: records, handshake fragments and the handshake
// messages of an ECDHE_ECDSA exchange. Every reader takes untrusted bytes, checks each length against what is there and
// returns views into its input.
#pragma once

#include <array>
#include <cstdint>
#include <optional>
#include <span>
#include <vector>

#include "stun.h"  // ByteView, Bytes

namespace fa::net::rtc {

inline constexpr std::uint8_t kDtlsChangeCipherSpec = 20, kDtlsAlert = 21, kDtlsHandshake = 22, kDtlsData = 23;
inline constexpr std::uint16_t kDtls10 = 0xfeff, kDtls12 = 0xfefd;
inline constexpr std::size_t kDtlsRecordHeader = 13;
inline constexpr std::size_t kDtlsHandshakeHeader = 12;

inline constexpr std::uint8_t kHsClientHello = 1, kHsServerHello = 2, kHsHelloVerifyRequest = 3, kHsCertificate = 11,
                              kHsServerKeyExchange = 12, kHsCertificateRequest = 13, kHsServerHelloDone = 14,
                              kHsCertificateVerify = 15, kHsClientKeyExchange = 16, kHsFinished = 20;

inline constexpr std::uint16_t kCipherAes128Gcm = 0xC02B, kCipherChacha20 = 0xCCA9;
inline constexpr std::uint16_t kGroupX25519 = 29, kGroupP256 = 23;
inline constexpr std::uint16_t kSigEcdsaSha256 = 0x0403;

struct DtlsRecord {
    std::uint8_t type = 0;
    std::uint16_t version = 0;
    std::uint16_t epoch = 0;
    std::uint64_t sequence = 0;  // 48 bits
    ByteView fragment;
};

// The record that starts at `datagram` and how many bytes it takes. std::nullopt when what is left is not a record.
std::optional<DtlsRecord> parse_dtls_record(ByteView datagram, std::size_t& used);
void write_dtls_record(Bytes& out, std::uint8_t type, std::uint16_t epoch, std::uint64_t sequence, ByteView fragment);

struct DtlsFragment {
    std::uint8_t type = 0;
    std::uint32_t length = 0;  // of the whole message
    std::uint16_t sequence = 0;
    std::uint32_t offset = 0;
    ByteView data;
};

std::optional<DtlsFragment> parse_dtls_fragment(ByteView bytes, std::size_t& used);
// A whole message as one fragment (which is also how it enters the transcript).
Bytes dtls_handshake_message(std::uint8_t type, std::uint16_t sequence, ByteView body);

struct ClientHello {
    std::uint16_t version = 0;
    ByteView random, sessionId, cookie, cipherSuites, compression;
    ByteView groups, signatureAlgorithms;  // the lists of the extensions, empty without them
    bool extendedMasterSecret = false;
    bool secureRenegotiation = false;
};
std::optional<ClientHello> parse_client_hello(ByteView body);

struct ServerHello {
    std::uint16_t version = 0;
    ByteView random;
    std::uint16_t cipherSuite = 0;
    std::uint8_t compression = 0;
    bool extendedMasterSecret = false;
};
std::optional<ServerHello> parse_server_hello(ByteView body);

// HelloVerifyRequest: the cookie.
std::optional<ByteView> parse_hello_verify(ByteView body);
// The first certificate of a Certificate message.
std::optional<ByteView> parse_certificate_message(ByteView body);

struct ServerKeyExchange {
    std::uint16_t group = 0;
    ByteView publicKey, params, signature;  // params: the bytes the signature covers after the randoms
    std::uint16_t signatureAlgorithm = 0;
};
std::optional<ServerKeyExchange> parse_server_key_exchange(ByteView body);
// ClientKeyExchange: the public key.
std::optional<ByteView> parse_client_key_exchange(ByteView body);

struct CertificateVerify {
    std::uint16_t signatureAlgorithm = 0;
    ByteView signature;
};
std::optional<CertificateVerify> parse_certificate_verify(ByteView body);

// Whether a list of 16-bit values holds `value`.
bool dtls_list_has(ByteView list, std::uint16_t value);

// Writes big-endian values and vectors with a length in front.
struct DtlsWriter {
    Bytes out;
    void u8_(std::uint32_t v) { out.push_back(static_cast<std::uint8_t>(v)); }
    void u16_(std::uint32_t v) {
        u8_(v >> 8);
        u8_(v);
    }
    void u24_(std::uint32_t v) {
        u8_(v >> 16);
        u16_(v);
    }
    void bytes(ByteView v) { out.insert(out.end(), v.begin(), v.end()); }
    void vector8(ByteView v) {
        u8_(static_cast<std::uint32_t>(v.size()));
        bytes(v);
    }
    void vector16(ByteView v) {
        u16_(static_cast<std::uint32_t>(v.size()));
        bytes(v);
    }
};

}  // namespace fa::net::rtc
