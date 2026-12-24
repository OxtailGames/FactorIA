// Lobbies: where players meet before a session (docs/MULTIPLAYER.md, "Lobbies and matchmaking"). `Book` is the server's
// side without sockets: connections, their messages and what to answer. The relay runs one for the network
// (fa/tooling/relay_server.h) and the fake platform one in memory (`Hub`), so both behave alike.
//
// A message is one JSON object. A client sends {"op", "rid", ...} and gets {"op": "ok" | "error", "rid", ...}; what
// happens in its lobby comes as {"op": "lobby" | "chat" | "left" | "started", ...}. The first message is
// {"op": "hello", "game", "version"}: lobbies are only seen by the same game and version. Nothing is written to disk and
// nothing outlives the connections: the names players give are all that is kept of them, while they are there.
#pragma once

#include <array>
#include <map>
#include <mutex>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa::lobby {

// What both ends of a lobby connection over the real-time transport name as their version (UdpConfig::gameVersion).
inline constexpr const char* kTransportVersion = "lobby 1";
inline constexpr std::size_t kMaxMessageBytes = 8192;      // from a client
inline constexpr std::size_t kMaxReplyBytes = 256 * 1024;  // to a client: a full lobby is well below it
inline constexpr int kMaxPlayers = 64;
inline constexpr int kDefaultPlayers = 8;
inline constexpr std::size_t kMaxNameBytes = 64;  // of a lobby and of a player
inline constexpr std::size_t kMaxDataKeys = 32;
inline constexpr std::size_t kMaxKeyBytes = 64;
inline constexpr std::size_t kMaxDataBytes = 2048;  // a lobby's data as JSON text
inline constexpr std::size_t kMaxMemberDataBytes = 512;
inline constexpr std::size_t kMaxChatBytes = 512;
inline constexpr std::size_t kMaxListed = 50;         // lobbies of one list
inline constexpr std::size_t kMaxAddressBytes = 256;  // of the way into a started game
// A lobby's code: the letters of a relay's room codes, none that reads like another.
inline constexpr std::string_view kCodeLetters = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
inline constexpr std::size_t kCodeLength = 6;

struct Config {
    int maxLobbies = 1000;
    std::string token;          // what a player has to know to make a lobby ("" = anyone may)
    double idleSeconds = 3600;  // a lobby nobody sends anything about for this long is closed
};

// "" when `data` is a flat object (strings, numbers, booleans) within the limits; else what is wrong with it.
std::string data_problem(const Json& data, std::size_t maxBytes);
// A code as typed: upper case. "" when it cannot be one.
std::string normal_code(std::string_view code);
// 1 to `maxBytes` bytes without control characters.
bool good_text(std::string_view text, std::size_t maxBytes);
// The JSON object a message is, or null: too long, not JSON, not an object or nested deeper than a message is.
Json parse_message(std::span<const u8> bytes, std::size_t maxBytes);
// "" when `join` says one way into a game: {"address": "host:port"} or {"relay": "...", "room": "ABCDEF"}, each with an
// optional "serverKey" (64 hex digits); else what is wrong with it.
std::string join_problem(const Json& join);
// What a client proves it knows the server's token with, without sending it: `nonce` is the one hello was answered with.
std::string token_proof(std::string_view token, std::string_view nonce);

struct Outgoing {
    u64 connection = 0;
    std::string text;
};

class Book {
public:
    explicit Book(Config config = {});

    // `address`: who it is, for the limits that count per host (guessing codes).
    void connect(u64 connection, std::string_view address, u64 nowUs);
    // Hostile input: anything may be in it.
    void receive(u64 connection, std::span<const u8> bytes, u64 nowUs);
    void disconnect(u64 connection, u64 nowUs);
    void update(u64 nowUs);  // closes idle lobbies
    // What to send, in order.
    std::vector<Outgoing> take();
    std::size_t lobbies() const { return lobbies_.size(); }
    std::size_t connections() const { return peers_.size(); }

private:
    struct Bucket {
        double tokens = 0;
        u64 atUs = 0;
        bool used = false;
        bool take(u64 nowUs, double perSecond, double burst);
    };
    struct Peer {
        std::string address, game, version, nonce;
        u64 lobby = 0;
        u32 member = 0;
        Bucket messages, chat;
    };
    struct Member {
        u64 connection = 0;
        std::string name;
        Json data = Json::object();
        bool ready = false;
    };
    struct Lobby {
        std::string code, game, version, name;
        bool listed = true;
        int maxPlayers = kDefaultPlayers;
        Json data = Json::object();
        u32 owner = 0, nextMember = 1;
        std::map<u32, Member> members;
        u64 heardUs = 0;
        Bucket changes;  // every change is sent to every member: the lobby as a whole has so many
    };
    struct Refusal {
        const char* code;
        std::string message, hint;
    };

    void handle(u64 connection, Peer& peer, const Json& message, const Json& rid, u64 nowUs);
    void say(u64 connection, const Json& message);
    void ok(u64 connection, const Json& rid, Json result = Json::object());
    void deny(u64 connection, const Json& rid, const Refusal& refusal);
    Json snapshot(u64 id, const Lobby& lobby) const;
    void changed(u64 id, const Lobby& lobby, u64 except);
    bool may_try(const Peer& peer, u64 nowUs);
    bool token_given(const Peer& peer, const Json& message) const;
    u64 make(const Peer& peer, std::string name, bool listed, int maxPlayers, Json data, u64 nowUs);
    void enter(u64 id, u64 connection, Peer& peer, std::string name, Json data, u64 nowUs);
    void leave(u64 connection, Peer& peer, u64 nowUs);

    Config config_;
    std::map<u64, Peer> peers_;
    std::map<u64, Lobby> lobbies_;
    std::map<std::string, u64, std::less<>> codes_;
    std::array<Bucket, 256> tries_{};
    u64 nextLobby_ = 1;
    std::vector<Outgoing> out_;
};

// A Book in memory with a queue per connection: the lobbies of the fake platform, and of two engines of one process that
// share it. Safe to use from several threads.
class Hub {
public:
    explicit Hub(Config config = {});
    u64 open();
    void send(u64 connection, const Json& message);
    std::vector<Json> take(u64 connection);
    void close(u64 connection);

private:
    void deliver();

    std::mutex mutex_;
    Book book_;
    std::map<u64, std::vector<Json>> inbox_;
    u64 next_ = 1;
};

}  // namespace fa::lobby
