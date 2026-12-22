// fa-live/1: the link between a computer (the host, in the developer tools) and a development build of the player (the
// device) over a WebSocket the DEVICE dials. docs/LIVE_EDITS.md, "Security".
//
// Handshake, three text messages: the device's hello {type, protocol, role, nonce}, the host's challenge {..., nonce,
// proof}, the device's proof {type, proof}. A proof is HMAC-SHA256 with the shared token over the protocol, the role of
// the one proving and both nonces, so the token never travels, a proof of one side or one connection is worth nothing
// for another, and the host proves itself first. After it every message is a binary frame
//     counter (8 bytes BE) | JSON length (4 bytes BE) | JSON | body | HMAC-SHA256 of all before it
// under a key of this connection and direction (HKDF of the token and both nonces); the counter starts at 0 and goes up
// by one, so a repeated, reordered, dropped or altered frame ends the link. Nothing is encrypted.
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/crypto.h"
#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa::live {

inline constexpr std::string_view kProtocol = "fa-live/1";
inline constexpr std::string_view kSubprotocol = "fa-live.1";  // the WebSocket subprotocol
inline constexpr std::string_view kUrlPath = "/live";

// ---- limits -------------------------------------------------------------------------------------------------------------
inline constexpr std::size_t kMaxFileBytes = 16u << 20;  // one file
inline constexpr std::size_t kMaxJsonBytes = 8u << 20;   // the JSON of one message
inline constexpr std::size_t kMaxMessageBytes = kMaxFileBytes + kMaxJsonBytes + 64;
inline constexpr std::size_t kMaxHandshakeBytes = 1024;      // one handshake message
inline constexpr std::size_t kMaxFiles = 10000;              // files the device's overlay holds
inline constexpr std::uint64_t kMaxTotalBytes = 256u << 20;  // and their bytes
// Of those bytes, what assets leave to scripts, scenes and data, so that edits keep arriving when assets are many.
inline constexpr std::uint64_t kReservedCodeBytes = 64u << 20;
inline constexpr std::size_t kMaxAssets = 10000;             // assets the two sides compare
inline constexpr std::size_t kChunkBytes = 4u << 20;         // an asset larger than this travels in pieces of this size
inline constexpr std::uint64_t kMaxAssetBytes = 128u << 20;  // one asset
inline constexpr std::size_t kMaxMessagesPerWindow = 20000;  // messages a peer may send in ...
inline constexpr double kRateWindowSeconds = 10.0;           // ... this long, before the link is closed
// Commands the computer runs on the device ("command", answered by "commandData" pieces and one "commandResult").
inline constexpr std::size_t kMaxReplyBytes = 4u << 20;         // the JSON of one answer
inline constexpr std::uint64_t kMaxReplyFileBytes = 64u << 20;  // the files (pictures) that come with it
inline constexpr std::size_t kMaxCalls = 16;                    // commands one device has not answered yet

using Token = std::array<std::uint8_t, 32>;
using Nonce = std::array<std::uint8_t, 32>;

struct Message {
    Json json;
    std::vector<std::uint8_t> body;
};

// The sealed messages of one connection, after the handshake.
class Channel {
public:
    Channel() = default;
    Channel(const crypto::Digest& sendKey, const crypto::Digest& receiveKey) : send_(sendKey), receive_(receiveKey) {}

    std::vector<std::uint8_t> seal(const Json& json, std::span<const std::uint8_t> body = {});
    // The next frame of the peer. An error means the link must be closed.
    Result<Message> open(std::span<const std::uint8_t> frame);

private:
    crypto::Digest send_{}, receive_{};
    std::uint64_t sent_ = 0, received_ = 0;
};

enum class Role { Host, Device };

// The two-way challenge of one connection. `nonce` is this side's: 32 fresh random bytes (crypto::random_bytes).
class Handshake {
public:
    Handshake(Role role, const Token& token, const Nonce& nonce) : role_(role), token_(token), nonce_(nonce) {}

    // The device's first message.
    std::string hello() const;
    // One text message of the peer: the reply to send ("" = none). An error means the link must be closed; its text
    // never holds the token.
    Result<std::string> receive(std::string_view text);
    // The peer has proved it holds the token.
    bool done() const { return done_; }
    // The sealed channel; only once done().
    Channel channel() const;

private:
    std::string proof(Role who) const;  // hex HMAC over the transcript, for that role

    Role role_;
    Token token_;
    Nonce nonce_;
    std::string deviceNonce_, hostNonce_;  // hex
    bool challenged_ = false;              // host: hello answered
    bool done_ = false;
};

// The string at `key` of an object, "" when it is missing or not a string (a peer's JSON is never trusted).
std::string string_field(const Json& object, const char* key);
// `bytes` from exactly 2 * size hex digits.
bool hex_decode(std::string_view hex, std::uint8_t* bytes, std::size_t size);
// Compact JSON text that never throws (invalid UTF-8 is replaced).
std::string json_text(const Json& j);

// The commands the computer may run on a linked device: they read the running game or change what is running, and none
// writes a project file. The computer forwards only these, and the device runs only these, whatever it is asked.
std::span<const std::string_view> device_commands();
bool is_device_command(std::string_view name);

}  // namespace fa::live
