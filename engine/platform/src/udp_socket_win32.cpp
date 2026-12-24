// UDP sockets of Windows (Winsock 2).
#ifdef _WIN32

#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <winsock2.h>
#include <ws2tcpip.h>
#include <iphlpapi.h>
#include <windows.h>

#include <algorithm>
#include <cstring>

#include "fa/platform/net/datagram.h"

namespace fa::net {
namespace {

// Winsock counts WSAStartup calls; one for the life of the process is enough.
bool winsock_ready() {
    static const bool ok = [] {
        WSADATA data{};
        return WSAStartup(MAKEWORD(2, 2), &data) == 0;
    }();
    return ok;
}

int to_sockaddr(const Address& a, sockaddr_storage& out) {
    std::memset(&out, 0, sizeof out);
    if (a.family == Address::Family::IPv4) {
        sockaddr_in s{};
        s.sin_family = AF_INET;
        s.sin_port = htons(a.port);
        std::memcpy(&s.sin_addr, a.ip.data(), 4);
        std::memcpy(&out, &s, sizeof s);
        return int(sizeof s);
    }
    sockaddr_in6 s{};
    s.sin6_family = AF_INET6;
    s.sin6_port = htons(a.port);
    s.sin6_scope_id = a.scope;
    std::memcpy(&s.sin6_addr, a.ip.data(), 16);
    std::memcpy(&out, &s, sizeof s);
    return int(sizeof s);
}

Address from_sockaddr(const sockaddr_storage& in) {
    Address a;
    if (in.ss_family == AF_INET) {
        sockaddr_in s{};
        std::memcpy(&s, &in, sizeof s);
        a.family = Address::Family::IPv4;
        a.port = ntohs(s.sin_port);
        std::memcpy(a.ip.data(), &s.sin_addr, 4);
    } else if (in.ss_family == AF_INET6) {
        sockaddr_in6 s{};
        std::memcpy(&s, &in, sizeof s);
        a.family = Address::Family::IPv6;
        a.port = ntohs(s.sin6_port);
        a.scope = s.sin6_scope_id;
        std::memcpy(a.ip.data(), &s.sin6_addr, 16);
    }
    return a;
}

std::string os_error(const char* what, const Address& a) {
    return std::string("udp: cannot ") + what + " " + a.to_string() + ": Winsock error " +
           std::to_string(WSAGetLastError());
}

class Win32UdpSocket final : public UdpSocket {
public:
    Win32UdpSocket(SOCKET socket, const Address& local) : socket_(socket), local_(local) {}
    ~Win32UdpSocket() override { closesocket(socket_); }
    Win32UdpSocket(const Win32UdpSocket&) = delete;
    Win32UdpSocket& operator=(const Win32UdpSocket&) = delete;

    Address local_address() const override { return local_; }

    bool send(const Address& to, std::span<const u8> data) override {
        if (data.size() > kMaxDatagramBytes) return false;
        sockaddr_storage address;
        const int size = to_sockaddr(to, address);
        return ::sendto(socket_, reinterpret_cast<const char*>(data.data()), int(data.size()), 0,
                        reinterpret_cast<const sockaddr*>(&address), size) != SOCKET_ERROR;
    }

    bool receive(Address& from, std::vector<u8>& data) override {
        // A few errors belong to one datagram or one unreachable peer: read on. The count bounds a socket gone bad.
        for (int errors = 0; errors < 16;) {
            sockaddr_storage address{};
            int size = int(sizeof address);
            char buffer[kMaxDatagramBytes + 1];
            const int n =
                ::recvfrom(socket_, buffer, int(sizeof buffer), 0, reinterpret_cast<sockaddr*>(&address), &size);
            if (n == SOCKET_ERROR) {
                if (WSAGetLastError() == WSAEWOULDBLOCK) return false;
                ++errors;
                continue;
            }
            if (std::size_t(n) > kMaxDatagramBytes) {
                ++errors;
                continue;
            }
            from = from_sockaddr(address);
            const u8* bytes = reinterpret_cast<const u8*>(buffer);
            data.assign(bytes, bytes + n);
            return true;
        }
        return false;
    }

    Result<void> join_multicast(const Address& group, const Address& via) override {
        int rc = SOCKET_ERROR;
        if (group.family != local_.family) return make_error("udp: the group is not of the socket's address family");
        if (group.family == Address::Family::IPv4) {
            ip_mreq m{};
            std::memcpy(&m.imr_multiaddr, group.ip.data(), 4);
            if (via.family == Address::Family::IPv4) std::memcpy(&m.imr_interface, via.ip.data(), 4);
            rc = setsockopt(socket_, IPPROTO_IP, IP_ADD_MEMBERSHIP, reinterpret_cast<const char*>(&m), int(sizeof m));
        } else {
            ipv6_mreq m{};
            std::memcpy(&m.ipv6mr_multiaddr, group.ip.data(), 16);
            m.ipv6mr_interface = group.scope;
            rc = setsockopt(socket_, IPPROTO_IPV6, IPV6_ADD_MEMBERSHIP, reinterpret_cast<const char*>(&m),
                            int(sizeof m));
        }
        if (rc != 0) return make_error(os_error("join the multicast group", group));
        return {};
    }

private:
    SOCKET socket_;
    Address local_;
};

void set_int(SOCKET s, int level, int name, int value) {
    (void)setsockopt(s, level, name, reinterpret_cast<const char*>(&value), int(sizeof value));
}

}  // namespace

bool UdpSocket::supported() { return true; }

Result<std::unique_ptr<UdpSocket>> UdpSocket::open(const Address& bind, const UdpSocketOptions& options) {
    if (!bind.valid()) return make_error("udp: no address to bind", "Use Address::any or Address::loopback.");
    if (!winsock_ready()) return make_error("udp: Winsock does not start");
    const bool v4 = bind.family == Address::Family::IPv4;
    const SOCKET s = ::socket(v4 ? AF_INET : AF_INET6, SOCK_DGRAM, IPPROTO_UDP);
    if (s == INVALID_SOCKET) return make_error(os_error("open a socket for", bind));
    // A child process the engine starts (with inherited handles) must not keep the port taken.
    (void)SetHandleInformation(reinterpret_cast<HANDLE>(s), HANDLE_FLAG_INHERIT, 0);
    u_long nonBlocking = 1;
    if (ioctlsocket(s, static_cast<long>(FIONBIO), &nonBlocking) != 0) {
        const std::string message = os_error("set up the socket for", bind);
        closesocket(s);
        return make_error(message);
    }
    // Without this an ICMP "port unreachable" of one peer makes the next recvfrom fail with WSAECONNRESET.
    BOOL report = FALSE;
    DWORD returned = 0;
    const DWORD udpConnReset = 0x9800000Cu;  // SIO_UDP_CONNRESET: not in every SDK header
    (void)WSAIoctl(s, udpConnReset, &report, DWORD(sizeof report), nullptr, 0, &returned, nullptr, nullptr);
    if (!v4) set_int(s, IPPROTO_IPV6, IPV6_V6ONLY, 1);
    set_int(s, SOL_SOCKET, SO_SNDBUF, options.sendBufferBytes);
    set_int(s, SOL_SOCKET, SO_RCVBUF, options.receiveBufferBytes);
    if (options.broadcast) set_int(s, SOL_SOCKET, SO_BROADCAST, 1);
    // On Windows this alone lets several sockets bind one port.
    if (options.sharePort) set_int(s, SOL_SOCKET, SO_REUSEADDR, 1);
    if (options.multicastInterface.valid()) {
        if (v4) {
            in_addr via{};
            std::memcpy(&via, options.multicastInterface.ip.data(), 4);
            (void)setsockopt(s, IPPROTO_IP, IP_MULTICAST_IF, reinterpret_cast<const char*>(&via), int(sizeof via));
        } else {
            set_int(s, IPPROTO_IPV6, IPV6_MULTICAST_IF, int(options.multicastInterface.scope));
        }
    }
    if (options.dontFragment) {
#ifdef IP_DONTFRAGMENT
        if (v4) set_int(s, IPPROTO_IP, IP_DONTFRAGMENT, 1);
#endif
#ifdef IPV6_DONTFRAG
        if (!v4) set_int(s, IPPROTO_IPV6, IPV6_DONTFRAG, 1);
#endif
    }
    sockaddr_storage address;
    const int size = to_sockaddr(bind, address);
    sockaddr_storage bound{};
    int boundSize = int(sizeof bound);
    if (::bind(s, reinterpret_cast<const sockaddr*>(&address), size) != 0 ||
        ::getsockname(s, reinterpret_cast<sockaddr*>(&bound), &boundSize) != 0) {
        const std::string message = os_error("bind", bind);
        closesocket(s);
        return make_error(message, "Another program may use the port; port 0 takes a free one.");
    }
    return std::unique_ptr<UdpSocket>(std::make_unique<Win32UdpSocket>(s, from_sockaddr(bound)));
}

std::vector<NetworkInterface> network_interfaces() {
    std::vector<NetworkInterface> out;
    constexpr ULONG flags = GAA_FLAG_SKIP_ANYCAST | GAA_FLAG_SKIP_MULTICAST | GAA_FLAG_SKIP_DNS_SERVER;
    std::vector<unsigned long long> buffer;  // aligned for the records
    ULONG size = 15000;
    ULONG rc = ERROR_BUFFER_OVERFLOW;
    for (int attempt = 0; attempt < 3 && rc == ERROR_BUFFER_OVERFLOW; ++attempt) {
        buffer.assign((size + 7) / 8, 0);
        size = ULONG(buffer.size() * 8);
        rc = GetAdaptersAddresses(AF_UNSPEC, flags, nullptr, reinterpret_cast<IP_ADAPTER_ADDRESSES*>(buffer.data()),
                                  &size);
    }
    if (rc != NO_ERROR) return out;
    for (auto* a = reinterpret_cast<const IP_ADAPTER_ADDRESSES*>(buffer.data()); a; a = a->Next) {
        if (a->OperStatus != IfOperStatusUp) continue;
        for (auto* u = a->FirstUnicastAddress; u; u = u->Next) {
            if (!u->Address.lpSockaddr) continue;
            const int family = u->Address.lpSockaddr->sa_family;
            if (family != AF_INET && family != AF_INET6) continue;
            sockaddr_storage copy{};
            std::memcpy(&copy, u->Address.lpSockaddr, std::min(sizeof copy, std::size_t(u->Address.iSockaddrLength)));
            NetworkInterface n;
            n.address = from_sockaddr(copy);
            n.loopback = a->IfType == IF_TYPE_SOFTWARE_LOOPBACK;
            if (family == AF_INET6) {
                if (!(n.address.ip[0] == 0xfe && (n.address.ip[1] & 0xc0) == 0x80)) continue;
                n.index = a->Ipv6IfIndex;
                n.address.scope = n.index;
            } else {
                n.index = a->IfIndex;
                const unsigned bits = u->OnLinkPrefixLength;
                if (!n.loopback && bits > 0 && bits < 31) {
                    n.broadcast = n.address;
                    for (unsigned bit = bits; bit < 32; ++bit) n.broadcast.ip[bit / 8] |= u8(0x80u >> (bit % 8));
                }
            }
            out.push_back(n);
        }
    }
    return out;
}

Result<std::vector<Address>> resolve_blocking(const std::string& host, u16 port) {
    if (!winsock_ready()) return make_error("udp: Winsock does not start");
    addrinfo hints{};
    hints.ai_family = AF_UNSPEC;
    hints.ai_socktype = SOCK_DGRAM;
    addrinfo* list = nullptr;
    const int rc = ::getaddrinfo(host.c_str(), nullptr, &hints, &list);
    if (rc != 0)
        return make_error("cannot resolve the host '" + host + "': Winsock error " + std::to_string(rc),
                          "Check the name and that this machine has a network.");
    std::vector<Address> out;
    for (const addrinfo* p = list; p != nullptr; p = p->ai_next) {
        if (p->ai_family != AF_INET && p->ai_family != AF_INET6) continue;
        sockaddr_storage s{};
        std::memcpy(&s, p->ai_addr, std::min(sizeof s, std::size_t(p->ai_addrlen)));
        Address a = from_sockaddr(s);
        a.port = port;
        if (a.valid()) out.push_back(a);
    }
    ::freeaddrinfo(list);
    if (out.empty()) return make_error("the host '" + host + "' has no IPv4 or IPv6 address");
    return out;
}

}  // namespace fa::net

#endif
