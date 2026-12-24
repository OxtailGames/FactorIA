// The bytes of the real-time protocol (docs/design/NETWORK_PROTOCOL.md). Everything here reads hostile input: sizes are
// checked before anything is read, and nothing allocates. Integers are little-endian.
#pragma once

#include <array>
#include <cstring>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/crypto.h"
#include "fa/core/types.h"

namespace fa::net::wire {

inline constexpr u32 kMagic = 0x31554146;  // "FAU1"
inline constexpr u16 kProtocolVersion = 1;

// The first byte of a datagram.
inline constexpr u8 kHello = 1;
inline constexpr u8 kChallenge = 2;
inline constexpr u8 kConnect = 3;
inline constexpr u8 kAccept = 4;
inline constexpr u8 kReject = 5;
inline constexpr u8 kData = 6;
inline constexpr u8 kKeyPhase = 0x80;  // set on kData in the odd key epochs

// HELLO and CONNECT are padded to this: the server never answers with more bytes than it received.
inline constexpr std::size_t kPaddedHandshake = 512;
inline constexpr std::size_t kMaxVersionBytes = 32;

inline constexpr std::size_t kDataHeader = 9;  // type, counter
inline constexpr std::size_t kDataOverhead = kDataHeader + crypto::kTagSize;
inline constexpr std::size_t kBaseMtu = 1200;  // passes on any IPv4 or IPv6 path
inline constexpr std::size_t kFragmentBytes = 1100;
inline constexpr std::size_t kMaxFragments = ((1u << 20) + kFragmentBytes - 1) / kFragmentBytes;

// Frames inside a DATA datagram.
inline constexpr u8 kPadding = 0x00;  // the rest of the datagram is padding
inline constexpr u8 kAck = 0x01;
inline constexpr u8 kPing = 0x02;
inline constexpr u8 kClose = 0x03;
inline constexpr u8 kSignal = 0x04;    // signalling of a data channel; only to a peer whose handshake said it takes it
inline constexpr u8 kMessage = 0x10;   // + delivery (0..3)
inline constexpr u8 kFragment = 0x14;  // + delivery (0..3)

inline constexpr std::size_t kMaxAckBytes = 32;
inline constexpr std::size_t kMaxCloseText = 200;
inline constexpr std::size_t kMaxSignal = 1024;

// What an end says of itself in its handshake (Handshake::features). Not signed: all it can change is whether a data
// channel is tried.
inline constexpr u8 kFeatureDataChannel = 0x01;  // takes kSignal frames and can open a WebRTC data channel
inline constexpr u8 kFeatureBrowser = 0x02;      // runs in a browser

using Nonce16 = std::array<u8, 16>;

struct Writer {
    std::vector<u8>& out;
    void u8_(u8 v) { out.push_back(v); }
    void le(u64 v, int width) {
        for (int i = 0; i < width; ++i) out.push_back(u8(v >> (8 * i)));
    }
    void u16_(u16 v) { le(v, 2); }
    void u32_(u32 v) { le(v, 4); }
    void u64_(u64 v) { le(v, 8); }
    void bytes(std::span<const u8> v) { out.insert(out.end(), v.begin(), v.end()); }
    void text(std::string_view v) {  // one length byte; the caller has checked the size
        u8_(u8(v.size()));
        bytes(std::span<const u8>(reinterpret_cast<const u8*>(v.data()), v.size()));
    }
};

// Reads that fail leave `ok` false and give zeros.
struct Reader {
    std::span<const u8> in;
    std::size_t at = 0;
    bool ok = true;

    std::size_t left() const { return in.size() - at; }
    std::span<const u8> take(std::size_t n) {
        if (!ok || n > left()) {
            ok = false;
            return {};
        }
        const std::span<const u8> s = in.subspan(at, n);
        at += n;
        return s;
    }
    u64 le(int width) {
        const std::span<const u8> s = take(std::size_t(width));
        u64 v = 0;
        for (std::size_t i = 0; i < s.size(); ++i) v |= u64(s[i]) << (8 * i);
        return v;
    }
    u8 u8_() { return u8(le(1)); }
    u16 u16_() { return u16(le(2)); }
    u32 u32_() { return u32(le(4)); }
    u64 u64_() { return le(8); }
    template <std::size_t N>
    void into(std::array<u8, N>& out) {
        const std::span<const u8> s = take(N);
        if (s.size() == N) std::memcpy(out.data(), s.data(), N);
    }
    std::string_view text(std::size_t maxBytes) {
        const std::size_t n = u8_();
        if (n > maxBytes) ok = false;
        const std::span<const u8> s = take(n);
        return std::string_view(reinterpret_cast<const char*>(s.data()), s.size());
    }
};

// Every handshake message: which fields are there depends on `type`.
struct Handshake {
    u8 type = 0;
    u16 protocol = 0;
    Nonce16 clientNonce{};
    std::string_view gameVersion;          // HELLO, CONNECT, REJECT (points into the datagram)
    u32 slot = 0;                          // CHALLENGE, CONNECT
    Nonce16 cookie{};                      // CHALLENGE, CONNECT
    crypto::X25519Key ephemeral{};         // HELLO and CONNECT (the client's), ACCEPT (the server's)
    crypto::Ed25519PublicKey identity{};   // ACCEPT
    crypto::Ed25519Signature signature{};  // ACCEPT
    u8 code = 0;                           // REJECT
    u8 features = 0;                       // HELLO, CONNECT, ACCEPT: kFeature..., 0 from an end that predates them
};

// False when the datagram is not a whole handshake message of this magic. HELLO and CONNECT shorter than
// kPaddedHandshake are refused. A HELLO or CONNECT of another protocol version is read up to gameVersion only.
bool decode_handshake(std::span<const u8> datagram, Handshake& out);
void encode_handshake(const Handshake& message, std::vector<u8>& out);

struct Frame {
    u8 type = 0;  // kAck, kPing, kClose, kSignal, kMessage or kFragment (the delivery is apart)
    u8 delivery = 0;
    u8 channel = 0;
    u32 seq = 0;
    u16 index = 0, count = 1;
    std::span<const u8> data;  // a message or fragment, a signal, or the text of a close
    u64 largest = 0;           // ACK
    u32 ackDelayUs = 0;        // ACK
    std::span<const u8> bits;  // ACK
    u8 code = 0;               // CLOSE
};

enum class Parsed : u8 { Frame, End, Bad };

// The next frame of a datagram's plaintext. Fragment numbers, channels and lengths are checked.
Parsed parse_frame(Reader& in, Frame& out);

// A text of the peer, safe to show and to put in JSON: invalid UTF-8 becomes U+FFFD and control characters go.
std::string printable_text(std::string_view text);

}  // namespace fa::net::wire
