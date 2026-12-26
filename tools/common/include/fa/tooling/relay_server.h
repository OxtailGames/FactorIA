// A relay for the real-time transport: rooms by code, where a host and clients that cannot reach each other meet. It
// passes on what they send, sealed between them (it cannot read it when the clients pin the host's key), and tells each
// end where the other is seen from, so that they can try a straight path (hole punching). The wire format is fa/platform/net/relay_protocol.h; `net.serve_relay`
// and `factoria relay` run it, and no player contains it. docs/NETWORKING_REALTIME.md says how to host one.
#pragma once

#include <array>
#include <map>
#include <memory>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/json.h"
#include "fa/platform/net/datagram.h"
#include "fa/platform/net/relay_protocol.h"

namespace fa {

struct RelayConfig {
    std::string token;  // what a host has to know to make a room ("" = anyone may)
    int maxRooms = 100;
    int maxPeersPerRoom = 16;                 // clients of one room, at most net::relay::kMaxRoomPeers
    int maxConnectionsPerAddress = 8;         // per IPv4 address or IPv6 /64, hosts and clients together
    u64 maxBytesPerSecondPerRoom = 1u << 20;  // of what is passed on; more is dropped, and one client gets half of it
                                              // while the others send
    int maxPacketsPerSecond = 4000;           // from one peer
    int maxTriesPerMinute = 30;               // rooms made or joined, or tried, per address
    double idleSeconds = 30;                  // a peer not heard from for this long leaves; a room goes with its host
    bool lobbies = false;                     // lobbies on the same entrances (fa/services/lobby.h), behind `token` too
    int maxLobbies = 1000;
};

struct RelayCounts {
    std::size_t rooms = 0;
    std::size_t peers = 0;  // clients; hosts are one per room
    u64 forwardedBytes = 0;
    u64 droppedOverLimit = 0;  // datagrams beyond a room's or a peer's rate
    u64 refused = 0;           // Denied answers
    std::size_t lobbies = 0;
    std::size_t lobbyPlayers = 0;  // connections to the lobbies
};

class RelayLobbies;

class RelayServer {
public:
    // `entrances`: where peers arrive (UDP sockets and WebSocket servers), at least one.
    static Result<std::unique_ptr<RelayServer>> make(const RelayConfig& config,
                                                     std::vector<std::unique_ptr<net::DatagramSocket>> entrances);
    ~RelayServer();  // tells every peer and flushes
    RelayServer(const RelayServer&) = delete;
    RelayServer& operator=(const RelayServer&) = delete;

    // Reads, answers, forwards and forgets. Returns how many datagrams arrived (0: the caller may sleep a little).
    std::size_t update(u64 nowUs);
    RelayCounts counts() const;

private:
    struct Bucket {
        double tokens = 0;
        u64 atUs = 0;
        bool used = false;
        bool take(u64 nowUs, double perSecond, double burst, double amount = 1);
    };
    struct Session {
        std::size_t entrance = 0;
        net::Address address;
        std::string code;
        net::relay::Id member{}, nonce{}, token{};
        u64 heardUs = 0;
        u16 slot = 0;
        bool host = false, punch = false, direct = false;
        u64 sentUs = 0;  // its last Data
        Bucket packets, bytes;
        Bucket returns;  // comings back to its place
    };
    struct Room {
        u64 host = 0;              // session
        std::vector<u64> clients;  // sessions
        int maxPeers = 0;
        u16 nextSlot = 1;
        u32 lists = 0;  // how many lists of clients its host was sent
        Bucket bytes;
        // Who may take the room over (relay::Type::Heirs). A room outlives its host when one of them is in it: `host` is 0
        // until one of them asks for it, and the room is closed when none does. Meanwhile it counts as a connection of
        // the address that made it (`maker`).
        std::vector<net::relay::Id> heirs;
        u32 heirList = 0;  // the highest number of a list the host sent
        net::relay::Id hostMember{};
        u64 vacantSinceUs = 0;
        net::Address maker;
    };

    RelayServer(const RelayConfig& config, std::vector<std::unique_ptr<net::DatagramSocket>> entrances,
                const std::array<u8, 32>& secret);

    void handle(std::size_t entrance, const net::Address& from);
    void ask(std::size_t entrance, const net::Address& from);
    Session* session_of(std::size_t entrance, const net::Address& from, u64 id);
    void reply(std::size_t entrance, const net::Address& to, const net::relay::Message& message);
    void deny(std::size_t entrance, const net::Address& to, const net::relay::Id& nonce, net::relay::Denial reason);
    void welcome(u64 id);
    void tell_host(Room& room);
    void claim(const Session& session);
    bool may_try(const net::Address& from);
    bool others_send(const Room& room, const Session& but) const;
    void remove(u64 id);
    bool may_claim(const Room& room, const net::relay::Id& member) const;
    void close_room(const std::string& code);
    bool punching(const Session& host, const Session& client) const;
    net::relay::Id cookie(std::size_t entrance, const net::Address& from, const net::relay::Id& nonce, u32 slot) const;

    RelayConfig config_;
    std::vector<std::unique_ptr<net::DatagramSocket>> entrances_;
    std::array<u8, 32> secret_;
    std::map<u64, Session> sessions_;
    std::map<std::pair<std::size_t, net::Address>, u64> byAddress_;
    std::map<std::string, Room> rooms_;
    std::array<Bucket, 256> tries_{};
    RelayCounts counts_;
    std::unique_ptr<RelayLobbies> lobbies_;  // none unless RelayConfig::lobbies
    u64 now_ = 0, sweptUs_ = 0;
    net::relay::Message in_;
    std::vector<u8> raw_, out_;
};

class CommandRegistry;
// `net.serve_relay`: one relay per process, on a thread of its own.
void register_relay_commands(CommandRegistry& registry);
// What the running relay listens on and has done; {"running":false} when none.
Json relay_status();
void relay_shutdown();

}  // namespace fa
