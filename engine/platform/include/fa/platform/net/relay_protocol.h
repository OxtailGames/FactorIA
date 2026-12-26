// The bytes between a relay and the two ends of a room (docs/design/NETWORK_PROTOCOL.md, "Relay"): what the peers' link
// (relay.h) and the relay server of the tools share. What the peers say to each other is inside Data, sealed by the
// transport: a relay cannot read it when the clients pin the host's key (serverKey). Everything here reads hostile input.
#pragma once

#include <array>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/types.h"
#include "fa/platform/net/address.h"

namespace fa::net::relay {

using Id = std::array<u8, 16>;

inline constexpr std::size_t kPaddedHello = 512;  // the relay never answers a stranger with more than it received
inline constexpr std::size_t kMaxCodeBytes = 8;
inline constexpr std::size_t kMaxRoomPeers = 32;  // clients of one room
inline constexpr std::size_t kMaxHeirs = 8;       // who may take a room over from its host
// The host's list of them goes in parts, each a datagram that no path has to fragment.
inline constexpr std::size_t kPeersPerPart = 16;
inline constexpr std::size_t kMaxPeerParts = (kMaxRoomPeers + kPeersPerPart - 1) / kPeersPerPart;
inline constexpr std::size_t kDataOverhead = 14;  // what Data adds to the datagram inside
// The letters a room's code is made of: none that reads like another.
inline constexpr std::string_view kCodeLetters = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
inline constexpr std::size_t kCodeLength = 6;

enum class Type : u8 {
    Hello = 1,  // peer -> relay: nonce
    Challenge,  // relay -> peer: nonce, slot, cookie
    Create,     // host -> relay: nonce, slot, cookie, proof, punch, code wanted ("" = any), member, maxPeers
    Join,       // client -> relay: nonce, slot, cookie, punch, code, member
    Welcome,    // relay -> peer: nonce, session, code, seen as, punch token and the host's address
    Denied,     // relay -> peer: nonce, reason
    Data,       // both ways: session, peer slot, payload
    Ping,       // peer -> relay: session, direct
    Pong,       // relay -> client: session
    Peers,      // relay -> host: session, list, part, parts, some of the clients of the room
    Leave,      // peer -> relay: session
    Punch,      // peer -> peer, straight: token, nonce
    PunchAck,   // the answer to Punch: token and the same nonce, which proves the asker receives at its address
    Heirs,      // host -> relay: session, list, the members that may take the room over, in order
};

enum class Denial : u8 {
    BadToken = 1,  // the relay does not let this host make a room
    NoRoom,        // no room has the code
    RoomFull,
    Busy,  // too many rooms, or too many connections from this address
    CodeTaken,
    TooManyTries,  // codes are being guessed from this address
};

struct PeerEntry {
    u16 slot = 0;
    Id member{};
    Address punch;  // where the client is seen from; no family = no punching
    Id token{};
};

struct Message {
    Type type = Type::Hello;
    Id nonce{};
    u32 cookieSlot = 0;
    Id cookie{};
    std::array<u8, 32> proof{};
    bool punch = false;  // Create, Join: this peer takes part in hole punching
    std::string code;
    Id member{};  // Create, Join: who asks, so that it can come back to its place
    u16 maxPeers = 0;
    u64 session = 0;
    u16 slot = 0;         // Data: which client, as the host counts them
    u8 reason = 0;        // Denied
    bool direct = false;  // Ping: this client talks straight to the host now
    Address seen;         // Welcome: the peer's address as the relay sees it
    Address other;        // Welcome (to a client): where to punch; no family = no punching
    Id token{};           // Welcome, Punch, PunchAck
    u32 list = 0;         // Peers: which list this is a part of; a later one has a higher number
    u8 part = 0, parts = 1;
    std::vector<PeerEntry> peers;  // Peers: at most kPeersPerPart
    std::vector<Id> heirs;         // Heirs: at most kMaxHeirs; `list` is the number of the list
    std::span<const u8> payload;   // Data: points into the decoded bytes
};

// Replaces `out`.
void encode(const Message& message, std::vector<u8>& out);
// False when the bytes are not one whole message.
bool decode(std::span<const u8> bytes, Message& message);
// Data alone, without building a Message.
void encode_data(u64 session, u16 slot, std::span<const u8> payload, std::vector<u8>& out);

// What a host proves it knows the relay's token with, without sending it.
std::array<u8, 32> create_proof(std::string_view token, const Id& cookie, const Id& nonce);
// The code as the relay keeps it: upper case. "" when it cannot be one (length, letters).
std::string normal_code(std::string_view code);
const char* denial_text(Denial reason);

}  // namespace fa::net::relay
