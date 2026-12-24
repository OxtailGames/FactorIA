// A room on a relay, for a host and clients that cannot reach each other: both connect out to a relay (`net.serve_relay`,
// `factoria relay`), the host is given a code, clients join with it, and the relay passes their datagrams on. What passes
// is the protocol of udp_transport.h: a client that pins the host's key (serverKey) knows the relay can neither read nor
// change it. Over UDP the two ends then try to reach each other straight (hole punching) and use the relay only while
// that does not work. docs/NETWORKING_REALTIME.md.
#pragma once

#include <functional>
#include <memory>
#include <optional>
#include <string>

#include "fa/platform/net/udp_transport.h"

namespace fa::net {

struct RelayOptions {
    std::string server;            // the relay: "host:port" (UDP), "ws://host:port" or "wss://host"
    std::string token;             // host: the relay's secret, when it asks for one to make a room
    std::string code;              // join: the room's code. host: the code wanted, "" for any
    // UDP: try a straight path too, which shows each end the other's IP address. Off: no data channel either
    // (UdpConfig::webrtc), so the relay is all either end sees.
    bool holePunching = true;
    int maxPeers = 16;             // host: the clients the room takes (the relay has its own limit)
    double reconnectSeconds = 30;  // how long a relay that stopped answering is tried again
};

// How the link to the relay is made, again after it was lost. Empty = the system's sockets for `server`.
struct RelayDialer {
    // A socket to the relay, and in `relayAt` the address its datagrams come from. Null with no `error`: not yet.
    std::function<std::unique_ptr<DatagramSocket>(Address& relayAt, std::string& error)> open;
};

enum class RelayRoute : u8 { Relayed, Direct };

class RelayTransport : public Transport {
public:
    // The room's code, to give to the players; "" until the relay answered.
    virtual std::string room_code() const = 0;
    // How a peer's datagrams go now.
    virtual RelayRoute route(PeerId peer) const = 0;
};

// A server whose clients arrive through a room of the relay. It returns at once; a relay that refuses or never answers
// is a Disconnected event with peer 0 (Failed) whose text says why.
Result<std::unique_ptr<RelayTransport>> host_via_relay(const RelayOptions& options, const NetIdentity& identity,
                                                       const UdpConfig& config, RelayDialer dialer = {});
// A client of the host of room `options.code`. `serverKey` as in UdpTransport::connect.
Result<std::unique_ptr<RelayTransport>> join_via_relay(const RelayOptions& options,
                                                       const std::optional<crypto::Ed25519PublicKey>& serverKey,
                                                       const UdpConfig& config, RelayDialer dialer = {});

}  // namespace fa::net
