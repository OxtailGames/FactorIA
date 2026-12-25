// The transport of our own over UDP: encrypted, with a server that proves who it is, reliable and unreliable channels and
// limits against a hostile peer. The wire format is docs/design/NETWORK_PROTOCOL.md; how to use it,
// docs/NETWORKING_REALTIME.md.
#pragma once

#include <functional>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/crypto.h"
#include "fa/platform/net/datagram.h"
#include "fa/platform/net/transport.h"

namespace fa::net {

// A server's own Ed25519 key: clients that know the public key cannot be talked into another server. It is not a release
// key: keep the seed with the server, ship only the public key.
struct NetIdentity {
    crypto::Ed25519Seed seed{};
    crypto::Ed25519PublicKey publicKey{};

    static Result<NetIdentity> generate();
    static NetIdentity from_seed(const crypto::Ed25519Seed& secretSeed);
};

struct UdpConfig {
    std::string gameVersion;                // up to 32 bytes; both ends must run the same one
    double timeoutSeconds = 10;             // silence that ends a connection, and the longest a client waits to get one
    double keepAliveSeconds = 1;            // something is sent at least this often
    std::size_t maxQueuedBytes = 8u << 20;  // per peer: send() fails beyond it
    u32 rekeyAfterPackets = 1u << 24;       // new keys after this many datagrams
    // The limits of a server.
    int maxConnections = 64;
    int maxConnectionsPerAddress = 4;  // per IPv4 address, or per /64 of IPv6 (a link-local address counts alone)
    int maxPacketsPerSecond = 4000;    // from one peer; more are dropped
    int maxHandshakesPerSecond = 100;  // connections started per second, all addresses together
    // A WebRTC data channel beside a connection with an end in a browser (docs/NETWORKING_REALTIME.md): datagrams go by
    // it while it works, else by the socket as before. Both ends must allow it.
    bool webrtc = true;
    std::vector<std::string> iceServers;  // STUN servers, "stun:host:port"; none by default
    // A client given a server's key accepts these too: the hosts that server named to take its place.
    std::vector<crypto::Ed25519PublicKey> acceptKeys;
    // A server offers a peer the channel, and with it this machine's addresses, only once admit() let the peer in (the
    // engine's sessions do). Off: as soon as the peer is connected.
    bool webrtcOnAdmission = false;
    // For tests: the sockets a native end opens for the channel (default: real UDP on a port of its own), and the
    // channel also between two native ends.
    std::function<std::vector<std::unique_ptr<DatagramSocket>>()> webrtcSockets;
    bool webrtcBetweenNatives = false;
};

class UdpTransport : public Transport {
public:
    // A server on `sockets` (one per address family, or several ports).
    static Result<std::unique_ptr<UdpTransport>> listen(std::vector<std::unique_ptr<DatagramSocket>> sockets,
                                                        const NetIdentity& identity, const UdpConfig& config);
    // A client of the server at `server`. With `serverKey` only the holder of that key is accepted; without it any
    // server is (someone on the path can then put itself in the middle).
    static Result<std::unique_ptr<UdpTransport>> connect(std::unique_ptr<DatagramSocket> socket, const Address& server,
                                                         const std::optional<crypto::Ed25519PublicKey>& serverKey,
                                                         const UdpConfig& config);

    virtual std::vector<Address> local_addresses() const = 0;
    // The address a peer's datagrams come from (no family: no such peer).
    virtual Address peer_address(PeerId peer) const = 0;
    // Server: handshakes answered whose client has not spoken yet.
    virtual std::size_t pending_count() const = 0;
};

// A server on real UDP sockets, one per address: Address::any(IPv4, port) and Address::any(IPv6, port) for both families.
Result<std::unique_ptr<UdpTransport>> listen_udp(const std::vector<Address>& addresses, const NetIdentity& identity,
                                                 const UdpConfig& config);
// A client on a real UDP socket. `server` is "host:port", "1.2.3.4:port" or "[::1]:port"; a name is resolved on a thread
// of its own, so this returns at once and a name that does not resolve is a Disconnected event (Failed). The socket of
// a client of a loopback address binds to loopback. iOS can take the socket of an app in the background away, which
// is not noticed: create the transport again when the app comes back.
Result<std::unique_ptr<UdpTransport>>
connect_udp(std::string_view server, const std::optional<crypto::Ed25519PublicKey>& serverKey, const UdpConfig& config);

// < 0, 0 or > 0 as version `a` is older than, equal to or newer than `b` (numbers compare as numbers: 1.9 < 1.10).
int compare_versions(std::string_view a, std::string_view b);

}  // namespace fa::net
