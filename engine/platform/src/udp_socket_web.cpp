// A browser has no UDP sockets.
#if defined(__EMSCRIPTEN__)

#include "fa/platform/net/datagram.h"

namespace fa::net {

bool UdpSocket::supported() { return false; }

Result<std::unique_ptr<UdpSocket>> UdpSocket::open(const Address&, const UdpSocketOptions&) {
    return make_error("udp: a web build has no UDP sockets", "Connect the web build over WebSocket.");
}

std::vector<NetworkInterface> network_interfaces() { return {}; }

Result<std::vector<Address>> resolve_blocking(const std::string& host, u16) {
    return make_error("cannot resolve the host '" + host + "': a web build has no name lookup",
                      "Connect the web build over WebSocket; the browser resolves the URL.");
}

}  // namespace fa::net

#endif
