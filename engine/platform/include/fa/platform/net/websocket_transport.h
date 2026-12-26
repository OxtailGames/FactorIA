// The real-time transport over WebSocket: what reaches a server from a web build, and from a network that lets no UDP
// through. It is the protocol of udp_transport.h with one datagram in each binary message: the same handshake, encryption,
// server key, channels and messages. docs/NETWORKING_REALTIME.md says how to use it.
//
// What TCP changes. Everything that is written arrives, in order: an unreliable or sequenced message can no longer be lost
// on the way, only delayed behind older bytes. So the old ones are dropped from OUR queue before they are written: while
// the stream takes no more, datagrams are refused as a lossy network would, the connection slows down, and an unsent
// unreliable message expires as it does over UDP.
#pragma once

#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/platform/net/stream.h"
#include "fa/platform/net/udp_transport.h"
#include "fa/platform/websocket.h"

namespace fa::net {

// The subprotocol both ends name in the WebSocket handshake.
inline constexpr std::string_view kWebSocketSubprotocol = "factoria.net.v1";

// The limits of a WebSocket server. A browser cannot lie about its Origin header; anything that is not a browser can.
struct WebSocketServerOptions {
    // The web pages that may connect, as the browser names them ("https://example.com"); "*" allows any. With none, only
    // pages served from this computer (localhost, 127.0.0.1, [::1]). A client that sends no Origin (every native one) is
    // accepted: the server's key and the game's own login are what protect it.
    std::vector<std::string> origins;
    std::size_t maxConnections = 256;  // TCP connections, those still in their handshake included
    std::size_t maxConnectionsPerAddress = 8;
    // Addresses of the TLS terminator in front (the port is ignored). From these, the client's address is the last one of
    // X-Forwarded-For, which is what the limits per address count.
    std::vector<Address> trustedProxies;
    double handshakeTimeoutSeconds = 10;
    double firstMessageSeconds = 10;  // an open connection that has sent no datagram by then is closed
    // Above 0: one the owner has not claimed (DatagramSocket::claim) for this long is closed too (a relay: in no room).
    double unclaimedSeconds = 0;
    double pingSeconds = 10;
    double silenceSeconds = 30;               // nothing heard for this long: the connection is closed
    std::size_t softQueueBytes = 256u << 10;  // unwritten bytes beyond which datagrams are dropped
    std::size_t hardQueueBytes = 1u << 20;    // and beyond which a client that does not read is disconnected
};

// The server's side as datagrams: each connection has an address of its own (its client's IP and a number that no other
// open connection has). udp_transport.h and the relay are built on it.
Result<std::unique_ptr<DatagramSocket>> websocket_server_socket(std::vector<std::unique_ptr<StreamListener>> listeners,
                                                                const WebSocketServerOptions& options = {});

struct WebSocketClientOptions {
    double connectTimeoutSeconds = 10;
    std::size_t maxQueuedBytes = 256u << 10;  // unsent bytes beyond which datagrams are dropped
};

// The address every datagram of a client socket comes from, whatever it is sent to.
Address websocket_server_address();

// A connection to a WebSocket server as datagrams. `client` is used now and need not outlive the socket. It connects in the
// background: a failure shows as broken().
Result<std::unique_ptr<DatagramSocket>> websocket_client_socket(WebSocketClient& client, const std::string& url,
                                                                const WebSocketClientOptions& options = {});

// A server over WebSocket, one TCP listener per address. It speaks plain ws://: put a TLS terminator in front for wss://,
// which a page served over https needs. Not on the web.
Result<std::unique_ptr<UdpTransport>> listen_websocket(const std::vector<Address>& addresses,
                                                       const WebSocketServerOptions& options,
                                                       const NetIdentity& identity, const UdpConfig& config);

// A client of the server at `url` (ws:// or wss://), with this platform's WebSocket (the browser's on the web) or `client`.
// `serverKey` as in UdpTransport::connect. It returns at once.
Result<std::unique_ptr<UdpTransport>> connect_websocket(const std::string& url,
                                                        const std::optional<crypto::Ed25519PublicKey>& serverKey,
                                                        const UdpConfig& config, WebSocketClient* client = nullptr);

}  // namespace fa::net
