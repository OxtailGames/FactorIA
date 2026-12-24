// Datagrams: the interface the real-time transport speaks over, its UDP implementation and a virtual network in memory
// (for tests and for a host and a client in one process).
//
// Threads: a socket is used from one thread (the one that calls Transport::update). Nothing here blocks.
#pragma once

#include <functional>
#include <memory>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/types.h"
#include "fa/platform/net/address.h"

namespace fa::net {

// Datagrams larger than this are dropped on receipt.
inline constexpr std::size_t kMaxDatagramBytes = 2048;

class DatagramSocket {
public:
    virtual ~DatagramSocket() = default;

    virtual Address local_address() const = 0;
    // Sends or queues until flush(). False when the datagram was dropped (full buffer, unreachable network): UDP may lose
    // any datagram, so this is never fatal.
    virtual bool send(const Address& to, std::span<const u8> data) = 0;
    // The next datagram that arrived. False when there is none now.
    virtual bool receive(Address& from, std::vector<u8>& data) = 0;
    // Hands the queued datagrams to the system.
    virtual void flush() {}
    // The time of the current update, for layers that hold datagrams (the simulator) or work on their own (streams).
    virtual void advance(u64 nowUs) { (void)nowUs; }

    // What a socket that is not plain UDP says of itself (WebSocket, relay). A wrapper forwards all of it.
    // What carries the datagrams: the transport's kind() ("udp", "websocket", "relay").
    virtual std::string_view transport_kind() const { return "udp"; }
    // A peer's address as stats and messages show it.
    virtual std::string describe(const Address& peer) const { return peer.to_string(); }
    // Why nothing more can be carried; "" while it can. A client's transport ends with it.
    virtual std::string broken() const { return {}; }
    // Appends the peers whose link ended (a closed stream) once all their datagrams were received.
    virtual void take_closed(std::vector<Address>& out) { (void)out; }
    // Every address the socket listens on.
    virtual std::vector<Address> local_addresses() const { return {local_address()}; }
    // The owner says this peer is somebody to it: see WebSocketServerOptions::unclaimedSeconds.
    virtual void claim(const Address& peer) { (void)peer; }
};

struct UdpSocketOptions {
    int sendBufferBytes = 1 << 20;     // the system may give less
    int receiveBufferBytes = 4 << 20;  // holds what arrives between two updates
    bool dontFragment = true;          // MTU probing needs it
    bool broadcast = false;            // allows sending to a broadcast address (LAN discovery)
    bool sharePort = false;            // other sockets may bind the same port (multicast listeners)
    // The network card what is sent to a multicast group leaves by: its IPv4 address, or any IPv6 address whose `scope`
    // is its index. No family: the system's choice.
    Address multicastInterface;
};

// A network card of this computer that is up, once per address it can be reached at on its own network.
struct NetworkInterface {
    Address address;    // IPv4, or IPv6 link-local (its `scope` is the card's index)
    Address broadcast;  // IPv4: where a broadcast on that subnet goes (no family: none)
    u32 index = 0;
    bool loopback = false;
};
// Empty on the web.
std::vector<NetworkInterface> network_interfaces();

// One non-blocking UDP socket of one address family (an IPv6 socket is IPv6 only: a server that wants both opens two).
// An unreachable peer (ECONNREFUSED, WSAECONNRESET) is never an error of the socket. On the web there is no UDP: open()
// returns an Error that says what to use instead. Android needs the INTERNET permission; iOS asks the player for the
// local network permission when the peer is on the same network.
class UdpSocket : public DatagramSocket {
public:
    static bool supported();
    // Port 0 takes a free port (local_address() says which).
    static Result<std::unique_ptr<UdpSocket>> open(const Address& bind, const UdpSocketOptions& options = {});
    // Receives the datagrams of a multicast group (the port is the socket's) from one network card: `via` is its IPv4
    // address; an IPv6 group names the card in its `scope`. Without them the system chooses the card.
    virtual Result<void> join_multicast(const Address& group, const Address& via = {}) = 0;
};

// The addresses of a host name. BLOCKS for as long as the system resolver takes: never call it on the game thread
// (connect_udp runs it on a thread of its own). An Error on the web.
Result<std::vector<Address>> resolve_blocking(const std::string& host, u16 port);

// A network in memory: nothing leaves the process and nothing is lost unless `intercept` says so. Sockets keep the
// network's queues alive, so they may outlive it.
class MemoryNetwork {
public:
    // Sees every datagram before it is queued; it may change the bytes; false drops it.
    using Intercept = std::function<bool(const Address& from, const Address& to, std::vector<u8>& data)>;

    MemoryNetwork();
    // A socket bound to `bind`; port 0 takes the next free one. Null when the address is in use.
    std::unique_ptr<DatagramSocket> open(const Address& bind);
    // Queues a datagram with any sender address (what an attacker who forges addresses can do).
    void inject(const Address& from, const Address& to, std::span<const u8> data);
    void set_intercept(Intercept intercept);

    struct State;

private:
    std::shared_ptr<State> state_;
};

}  // namespace fa::net
