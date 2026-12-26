// What two ends tell each other to set a WebRTC data channel up. It travels inside their encrypted connection (the
// kSignal frame of wire.h) and is our own compact form, not SDP: each side builds the SDP its own browser wants from it.
// Integers are big-endian.
//
//   u8 version (1), u8 kind (1 offer, 2 answer, 3 candidates)
//   offer and answer: u8 setup (1 active, 2 passive, 3 actpass), ufrag, password (each u8 length + text), 32 bytes of
//                     certificate fingerprint (SHA-256)
//   u8 count, then per candidate: u8 type (0 host, 1 server reflexive, 2 relayed), host (u8 length + text), u16 port
//
// The reader takes what a peer sent: every length is checked, the texts have the few characters they need (so none can
// add a line to an SDP built from them) and nothing is allocated.
#pragma once

#include <array>
#include <cstdint>
#include <optional>
#include <string_view>

#include "stun.h"  // ByteView, Bytes

namespace fa::net::rtc {

inline constexpr std::size_t kSignalMaxBytes = 1024;
inline constexpr std::size_t kSignalCandidates = 8;
inline constexpr std::size_t kSignalUfrag = 64, kSignalPassword = 128, kSignalHost = 64;

enum class SignalKind : std::uint8_t { Offer = 1, Answer = 2, Candidates = 3 };
enum class Setup : std::uint8_t { None = 0, Active = 1, Passive = 2, ActPass = 3 };

struct SignalCandidate {
    std::uint8_t type = 0;
    std::string_view host;  // an address, or a ".local" name a browser hides it behind
    std::uint16_t port = 0;
};

struct Signal {
    SignalKind kind = SignalKind::Candidates;
    Setup setup = Setup::None;
    std::string_view ufrag, password;
    std::array<std::uint8_t, 32> fingerprint{};
    std::array<SignalCandidate, kSignalCandidates> candidates{};
    std::size_t count = 0;
};

// The views of the result point into `bytes`.
std::optional<Signal> parse_signal(ByteView bytes);
// Candidates beyond kSignalCandidates and texts beyond their lengths are left out.
Bytes encode_signal(const Signal& signal);

}  // namespace fa::net::rtc
