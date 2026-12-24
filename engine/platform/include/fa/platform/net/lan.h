// Finding games on the local network: a host answers who asks, a browser asks and lists the hosts that answered. Nothing
// is announced on its own. Queries go to a multicast group and, on IPv4, to each network card's broadcast address; only
// games with the same id answer, only to addresses of a private network or this computer, at a limited rate and never
// with more bytes than the question. What comes back is text of a stranger: it is checked (length, valid UTF-8, no control
// characters) but not vouched for. Join a found host with connect_udp and, to know it is yours, its public key.
// A web build cannot do it. iOS and Android need permissions that the export writes when factoria.json says network.lan.
// docs/NETWORKING_REALTIME.md, "On the local network".
#pragma once

#include <memory>
#include <string>
#include <string_view>
#include <vector>

#include "fa/platform/net/datagram.h"

namespace fa::net::lan {

inline constexpr u16 kDefaultPort = 47777;  // of the discovery, not of the game
inline constexpr std::size_t kMaxGameIdBytes = 128;
inline constexpr std::size_t kMaxNameBytes = 64;
inline constexpr std::size_t kMaxVersionBytes = 32;
inline constexpr std::size_t kMaxExtraBytes = 256;
inline constexpr std::size_t kQueryBytes = 512;  // every query has this size; no answer is larger
inline constexpr std::size_t kMaxFoundHosts = 64;

// What a host says of itself.
struct Advert {
    std::string name;     // shown to players
    std::string version;  // of the game
    std::string extra;    // anything else (a map, a mode), as text
    int players = 0;
    int maxPlayers = 0;
    u16 port = 0;  // where its game server listens
};

struct FoundHost {
    Advert advert;
    Address address;        // the game server: what connect_udp takes (address.to_string())
    u64 id = 0;             // tells one host from another while it runs, whatever address it answered from
    double ageSeconds = 0;  // since it last answered
};

// 239.255.70.65 and ff02::4641 (this organisation, this link).
Address multicast_group(Address::Family family, u16 port);
// Whether discovery talks to this address: private, link-local or loopback.
bool local_network(const Address& address);

class Host {
public:
    virtual ~Host() = default;
    // Answers on every network card of this computer.
    static Result<std::unique_ptr<Host>> open(std::string_view gameId, const Advert& advert, u16 port = kDefaultPort);
    // Answers what arrives on `sockets` (tests).
    static Result<std::unique_ptr<Host>> make(std::string_view gameId, const Advert& advert,
                                              std::vector<std::unique_ptr<DatagramSocket>> sockets);
    // What it says from now on (players, name). An Error, and nothing changes, when a text is too long or not clean.
    virtual Result<void> set(const Advert& advert) = 0;
    virtual void update(u64 nowUs) = 0;  // answers the queries that arrived
};

// A socket of a browser and where its queries go.
struct Link {
    std::unique_ptr<DatagramSocket> socket;
    std::vector<Address> targets;
};

class Browser {
public:
    virtual ~Browser() = default;
    // Asks through every network card. Make it when the list of games opens and drop it when it closes: the cards are
    // those of that moment.
    static Result<std::unique_ptr<Browser>> open(std::string_view gameId, u16 port = kDefaultPort);
    static Result<std::unique_ptr<Browser>> make(std::string_view gameId, std::vector<Link> links);
    // Asks once a second, reads the answers and forgets the hosts silent for 5 s.
    virtual void update(u64 nowUs) = 0;
    virtual std::vector<FoundHost> hosts() const = 0;  // by name, then address
};

}  // namespace fa::net::lan
