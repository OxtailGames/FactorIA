// A transport moves messages between this process and its peers: a server has many, a client has one (the server). The
// UDP transport (udp_transport.h), the pair in memory below and the simulator over either implement it, and code that
// replicates a game must not care which one it has.
//
// Use it from one thread (the game thread). Nothing blocks: call update() once a frame with a monotonic clock, then poll()
// until it says false.
#pragma once

#include <memory>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

#include "fa/core/types.h"
#include "fa/platform/net/simulator.h"

namespace fa::net {

// A peer of one transport. 0 is no peer; a number is never used twice by the same transport.
using PeerId = u32;

enum class Delivery : u8 {
    ReliableOrdered,      // every message arrives, once, in the order of its channel
    ReliableUnordered,    // every message arrives, once, as soon as it can
    Unreliable,           // may be lost; never arrives twice
    UnreliableSequenced,  // may be lost; one older than the last delivered of its channel is dropped
};

inline constexpr int kChannels = 8;    // order and sequence are per delivery and channel
inline constexpr int kPriorities = 4;  // 0..3, a higher one is sent first
inline constexpr std::size_t kMaxMessageBytes = 1u << 20;

struct SendOptions {
    Delivery delivery = Delivery::ReliableOrdered;
    u8 channel = 0;
    u8 priority = 1;
};

enum class DisconnectReason : u8 {
    Local,            // this end called disconnect() or close()
    Remote,           // the peer closed; the event's text is its reason
    Timeout,          // nothing was heard for too long (also: no answer while connecting)
    VersionMismatch,  // the protocol or the game version differs; the text says which side is older
    BadServer,        // the server is not the one whose key was given
    ServerFull,       // the server takes no more connections (or no more from this address)
    ProtocolError,    // the peer broke the protocol or one of its limits
    Failed,           // the connection could not be started (no such host, no socket)
};

const char* reason_name(DisconnectReason reason);  // "local", "remote", "timeout"...

struct Event {
    enum class Type : u8 { Connected, Message, Disconnected };
    Type type = Type::Message;
    PeerId peer = 0;
    Delivery delivery = Delivery::ReliableOrdered;  // of a message
    u8 channel = 0;
    std::vector<u8> data;
    DisconnectReason reason = DisconnectReason::Local;  // of a disconnection
    std::string text;
};

// Numbers of one connection. A transport that does not measure something leaves it 0.
struct PeerStats {
    std::string address;
    double rttMs = 0;
    double jitterMs = 0;
    double lossPercent = 0;  // of the datagrams sent, the share taken for lost
    u64 bytesSent = 0;       // on the wire, headers of the transport included
    u64 bytesReceived = 0;
    u64 packetsSent = 0;
    u64 packetsReceived = 0;
    u64 packetsLost = 0;
    u64 queuedBytes = 0;  // waiting to be sent or acknowledged
    u64 inFlightBytes = 0;
    u64 congestionWindowBytes = 0;
    u32 mtu = 0;  // the largest datagram payload found to pass
    double connectedSeconds = 0;
    bool dataChannel = false;  // datagrams to this peer go by a WebRTC data channel now
};

class Transport {
public:
    virtual ~Transport() = default;

    virtual std::string_view kind() const = 0;  // "udp", "memory"...
    // Receives, resends and sends. `nowUs` is a monotonic clock in microseconds that never goes back (clock_us(), or a
    // test's own).
    virtual void update(u64 nowUs) = 0;
    virtual bool poll(Event& out) = 0;
    // Queues a message. An Error when the peer is not connected, the message or the options are out of range, or the
    // peer's send queue is full (see pressure()).
    virtual Result<void> send(PeerId peer, std::span<const u8> data, const SendOptions& options = {}) = 0;
    // Ends one connection: what is queued as reliable is still sent (for up to 2 s), then the peer gets `text`. A
    // Disconnected event (Local) follows.
    virtual void disconnect(PeerId peer, std::string_view text) = 0;
    // Ends every connection and takes no more.
    virtual void close(std::string_view text) = 0;
    // A server: the game let this peer in. Until then a transport may keep from it what only a player should learn
    // (UdpConfig::webrtcOnAdmission); others ignore it.
    virtual void admit(PeerId) {}
    virtual std::vector<PeerId> peers() const = 0;  // the connected ones, ascending
    virtual std::optional<PeerStats> stats(PeerId peer) const = 0;
    // How full the peer's send queue is, 0..1: stop sending what can wait well before 1.
    virtual double pressure(PeerId peer) const = 0;
    // Whether simulate() does something; false means: wrap it with make_simulated_transport().
    virtual bool can_simulate() const { return false; }
    // Applies a simulated bad network (all zero: none). False when the transport cannot do it itself.
    virtual bool simulate(const Conditions& conditions, u64 seed) {
        (void)conditions;
        (void)seed;
        return false;
    }
};

// Microseconds of the system's monotonic clock: what a game passes to update(). The network is not part of the
// deterministic simulation.
u64 clock_us();

// Two transports joined in memory, each the other's only peer (id 1): what one sends the other receives at its next
// update(). Both are Connected from the start.
std::pair<std::unique_ptr<Transport>, std::unique_ptr<Transport>> make_memory_pair();

// The conditions of a simulated network over any transport, message by message, keeping each delivery's promise: a lost
// reliable message arrives late, not never. Events keep their order with the reliable messages.
std::unique_ptr<Transport> make_simulated_transport(std::unique_ptr<Transport> inner);

}  // namespace fa::net
