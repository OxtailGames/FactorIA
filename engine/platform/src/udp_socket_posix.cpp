// UDP sockets of Linux, Android, macOS and iOS. Linux and Android move datagrams in batches (recvmmsg, sendmmsg).
#if !defined(_WIN32) && !defined(__EMSCRIPTEN__)

#if defined(__APPLE__) && !defined(__APPLE_USE_RFC_3542)
#define __APPLE_USE_RFC_3542 1  // netinet/in.h then declares IPV6_DONTFRAG
#endif
#include <arpa/inet.h>
#include <fcntl.h>
#include <ifaddrs.h>
#include <net/if.h>
#include <netdb.h>
#include <netinet/in.h>
#include <sys/socket.h>
#include <sys/types.h>
#include <unistd.h>

#include <algorithm>
#include <array>
#include <cerrno>
#include <cstring>

#include "fa/platform/net/datagram.h"

namespace fa::net {
namespace {

#if defined(__linux__)
constexpr int kBatch = 32;
#endif
// A send on a socket the system has shut must be an error, never SIGPIPE, which would end the game.
#if defined(MSG_NOSIGNAL)
constexpr int kSendFlags = MSG_NOSIGNAL;
#else
constexpr int kSendFlags = 0;
#endif

socklen_t to_sockaddr(const Address& a, sockaddr_storage& out) {
    std::memset(&out, 0, sizeof out);
    if (a.family == Address::Family::IPv4) {
        sockaddr_in s{};
        s.sin_family = AF_INET;
        s.sin_port = htons(a.port);
        std::memcpy(&s.sin_addr, a.ip.data(), 4);
        std::memcpy(&out, &s, sizeof s);
        return socklen_t(sizeof s);
    }
    sockaddr_in6 s{};
    s.sin6_family = AF_INET6;
    s.sin6_port = htons(a.port);
    s.sin6_scope_id = a.scope;
    std::memcpy(&s.sin6_addr, a.ip.data(), 16);
    std::memcpy(&out, &s, sizeof s);
    return socklen_t(sizeof s);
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
    return std::string("udp: cannot ") + what + " " + a.to_string() + ": " + std::strerror(errno);
}

class PosixUdpSocket final : public UdpSocket {
public:
    PosixUdpSocket(int fd, const Address& local) : fd_(fd), local_(local) {}
    ~PosixUdpSocket() override { ::close(fd_); }
    PosixUdpSocket(const PosixUdpSocket&) = delete;
    PosixUdpSocket& operator=(const PosixUdpSocket&) = delete;

    Address local_address() const override { return local_; }

#if defined(__linux__)
    bool send(const Address& to, std::span<const u8> data) override {
        if (data.size() > kMaxDatagramBytes) return false;
        Slot& s = out_[std::size_t(outCount_)];
        std::copy(data.begin(), data.end(), s.data.begin());
        s.size = data.size();
        s.addressSize = to_sockaddr(to, s.address);
        if (++outCount_ == kBatch) flush();
        return true;
    }

    void flush() override {
        mmsghdr messages[kBatch] = {};
        iovec vectors[kBatch] = {};
        for (int i = 0; i < outCount_; ++i) {
            Slot& s = out_[std::size_t(i)];
            vectors[i].iov_base = s.data.data();
            vectors[i].iov_len = s.size;
            messages[i].msg_hdr.msg_name = &s.address;
            messages[i].msg_hdr.msg_namelen = s.addressSize;
            messages[i].msg_hdr.msg_iov = &vectors[i];
            messages[i].msg_hdr.msg_iovlen = 1;
        }
        int done = 0;
        while (done < outCount_) {
            const int n = ::sendmmsg(fd_, messages + done, static_cast<unsigned int>(outCount_ - done), kSendFlags);
            if (n > 0) {
                done += n;
            } else if (errno == EINTR) {
                continue;
            } else if (errno == EAGAIN || errno == EWOULDBLOCK || errno == ENOBUFS) {
                break;  // the buffer is full: the rest is lost, as on the wire
            } else {
                ++done;  // this one cannot be sent (unreachable, too large): the others may
            }
        }
        outCount_ = 0;
    }

    bool receive(Address& from, std::vector<u8>& data) override {
        if (inAt_ >= inCount_ && !fill()) return false;
        Slot& s = in_[std::size_t(inAt_++)];
        from = from_sockaddr(s.address);
        data.assign(s.data.begin(), s.data.begin() + std::ptrdiff_t(s.size));
        return true;
    }
#else
    bool send(const Address& to, std::span<const u8> data) override {
        sockaddr_storage address;
        const socklen_t size = to_sockaddr(to, address);
        for (;;) {
            const ssize_t n =
                ::sendto(fd_, data.data(), data.size(), kSendFlags, reinterpret_cast<sockaddr*>(&address), size);
            if (n >= 0) return true;
            if (errno != EINTR) return false;
        }
    }

    bool receive(Address& from, std::vector<u8>& data) override {
        // A few errors belong to one datagram or one unreachable peer: read on. The count bounds a socket gone bad.
        for (int errors = 0; errors < 16;) {
            sockaddr_storage address{};
            socklen_t size = sizeof address;
            u8 buffer[kMaxDatagramBytes + 1];
            const ssize_t n = ::recvfrom(fd_, buffer, sizeof buffer, 0, reinterpret_cast<sockaddr*>(&address), &size);
            if (n < 0) {
                if (errno == EAGAIN || errno == EWOULDBLOCK) return false;
                ++errors;
                continue;
            }
            if (std::size_t(n) > kMaxDatagramBytes) {
                ++errors;
                continue;
            }
            from = from_sockaddr(address);
            data.assign(buffer, buffer + n);
            return true;
        }
        return false;
    }
#endif

    Result<void> join_multicast(const Address& group, const Address& via) override {
        int rc = -1;
        if (group.family != local_.family) return make_error("udp: the group is not of the socket's address family");
        if (group.family == Address::Family::IPv4) {
            ip_mreq m{};
            std::memcpy(&m.imr_multiaddr, group.ip.data(), 4);
            if (via.family == Address::Family::IPv4) std::memcpy(&m.imr_interface, via.ip.data(), 4);
            rc = ::setsockopt(fd_, IPPROTO_IP, IP_ADD_MEMBERSHIP, &m, sizeof m);
        } else {
            ipv6_mreq m{};
            std::memcpy(&m.ipv6mr_multiaddr, group.ip.data(), 16);
            m.ipv6mr_interface = group.scope;
            rc = ::setsockopt(fd_, IPPROTO_IPV6, IPV6_JOIN_GROUP, &m, sizeof m);
        }
        if (rc != 0) return make_error(os_error("join the multicast group", group));
        return {};
    }

private:
#if defined(__linux__)
    struct Slot {
        std::array<u8, kMaxDatagramBytes + 1> data;
        std::size_t size = 0;
        sockaddr_storage address{};
        socklen_t addressSize = 0;
    };

    bool fill() {
        inAt_ = inCount_ = 0;
        mmsghdr messages[kBatch] = {};
        iovec vectors[kBatch] = {};
        for (int i = 0; i < kBatch; ++i) {
            Slot& s = in_[std::size_t(i)];
            vectors[i].iov_base = s.data.data();
            vectors[i].iov_len = s.data.size();
            messages[i].msg_hdr.msg_name = &s.address;
            messages[i].msg_hdr.msg_namelen = sizeof s.address;
            messages[i].msg_hdr.msg_iov = &vectors[i];
            messages[i].msg_hdr.msg_iovlen = 1;
        }
        for (int errors = 0; errors < 16; ++errors) {
            const int n = ::recvmmsg(fd_, messages, kBatch, MSG_DONTWAIT, nullptr);
            if (n > 0) {
                for (int i = 0; i < n; ++i) {
                    const std::size_t len = messages[i].msg_len;
                    in_[std::size_t(i)].size = len > kMaxDatagramBytes ? 0 : len;  // too large: an empty one, ignored
                }
                inCount_ = n;
                return true;
            }
            if (errno == EAGAIN || errno == EWOULDBLOCK) break;
        }
        return false;
    }

    std::vector<Slot> in_ = std::vector<Slot>(kBatch);
    std::vector<Slot> out_ = std::vector<Slot>(kBatch);
    int inAt_ = 0, inCount_ = 0, outCount_ = 0;
#endif

    int fd_;
    Address local_;
};

void set_int(int fd, int level, int name, int value) { (void)::setsockopt(fd, level, name, &value, sizeof value); }

}  // namespace

bool UdpSocket::supported() { return true; }

Result<std::unique_ptr<UdpSocket>> UdpSocket::open(const Address& bind, const UdpSocketOptions& options) {
    if (!bind.valid()) return make_error("udp: no address to bind", "Use Address::any or Address::loopback.");
    const bool v4 = bind.family == Address::Family::IPv4;
    const int fd = ::socket(v4 ? AF_INET : AF_INET6, SOCK_DGRAM, IPPROTO_UDP);
    if (fd < 0) {
#if defined(__ANDROID__)
        return make_error(os_error("open a socket for", bind),
                          "Android needs <uses-permission android:name=\"android.permission.INTERNET\"/>.");
#else
        return make_error(os_error("open a socket for", bind));
#endif
    }
    const int flags = ::fcntl(fd, F_GETFL, 0);
    if (flags < 0 || ::fcntl(fd, F_SETFL, flags | O_NONBLOCK) != 0 || ::fcntl(fd, F_SETFD, FD_CLOEXEC) != 0) {
        const std::string message = os_error("set up the socket for", bind);
        ::close(fd);
        return make_error(message);
    }
    if (!v4) set_int(fd, IPPROTO_IPV6, IPV6_V6ONLY, 1);
    // A system that refuses the size keeps its own: smaller buffers only lose more under load.
    set_int(fd, SOL_SOCKET, SO_SNDBUF, options.sendBufferBytes);
    set_int(fd, SOL_SOCKET, SO_RCVBUF, options.receiveBufferBytes);
    if (options.broadcast) set_int(fd, SOL_SOCKET, SO_BROADCAST, 1);
#if defined(SO_NOSIGPIPE)
    set_int(fd, SOL_SOCKET, SO_NOSIGPIPE, 1);
#endif
    if (options.dontFragment) {
#if defined(__linux__)
        if (v4)
            set_int(fd, IPPROTO_IP, IP_MTU_DISCOVER, IP_PMTUDISC_PROBE);
        else
            set_int(fd, IPPROTO_IPV6, IPV6_MTU_DISCOVER, IPV6_PMTUDISC_PROBE);
#else
#if defined(IP_DONTFRAG)
        if (v4) set_int(fd, IPPROTO_IP, IP_DONTFRAG, 1);
#endif
#if defined(IPV6_DONTFRAG)
        if (!v4) set_int(fd, IPPROTO_IPV6, IPV6_DONTFRAG, 1);
#endif
#endif
    }
    if (options.sharePort) {
        set_int(fd, SOL_SOCKET, SO_REUSEADDR, 1);
#if defined(SO_REUSEPORT)
        set_int(fd, SOL_SOCKET, SO_REUSEPORT, 1);
#endif
    }
    if (options.multicastInterface.valid()) {
        if (v4) {
            in_addr via{};
            std::memcpy(&via, options.multicastInterface.ip.data(), 4);
            (void)::setsockopt(fd, IPPROTO_IP, IP_MULTICAST_IF, &via, sizeof via);
        } else {
            set_int(fd, IPPROTO_IPV6, IPV6_MULTICAST_IF, int(options.multicastInterface.scope));
        }
    }
    sockaddr_storage address;
    const socklen_t size = to_sockaddr(bind, address);
    sockaddr_storage bound{};
    socklen_t boundSize = sizeof bound;
    if (::bind(fd, reinterpret_cast<sockaddr*>(&address), size) != 0 ||
        ::getsockname(fd, reinterpret_cast<sockaddr*>(&bound), &boundSize) != 0) {
        const std::string message = os_error("bind", bind);
        ::close(fd);
        return make_error(message, "Another program may use the port; port 0 takes a free one.");
    }
    return std::unique_ptr<UdpSocket>(std::make_unique<PosixUdpSocket>(fd, from_sockaddr(bound)));
}

std::vector<NetworkInterface> network_interfaces() {
    std::vector<NetworkInterface> out;
    ifaddrs* list = nullptr;
    if (::getifaddrs(&list) != 0) return out;
    for (const ifaddrs* a = list; a; a = a->ifa_next) {
        if (!a->ifa_addr || !(a->ifa_flags & IFF_UP)) continue;
        NetworkInterface n;
        n.loopback = (a->ifa_flags & IFF_LOOPBACK) != 0;
        n.index = a->ifa_name ? ::if_nametoindex(a->ifa_name) : 0;
        const int family = a->ifa_addr->sa_family;
        if (family == AF_INET) {
            sockaddr_storage copy{};
            std::memcpy(&copy, a->ifa_addr, sizeof(sockaddr_in));
            n.address = from_sockaddr(copy);
            if ((a->ifa_flags & IFF_BROADCAST) && a->ifa_broadaddr) {
                std::memcpy(&copy, a->ifa_broadaddr, sizeof(sockaddr_in));
                copy.ss_family = AF_INET;  // some systems leave it unset
                n.broadcast = from_sockaddr(copy);
            }
        } else if (family == AF_INET6) {
            sockaddr_storage copy{};
            std::memcpy(&copy, a->ifa_addr, sizeof(sockaddr_in6));
            n.address = from_sockaddr(copy);
            if (!(n.address.ip[0] == 0xfe && (n.address.ip[1] & 0xc0) == 0x80)) continue;
            // BSD keeps the index inside the address too: it belongs in the scope only.
            n.address.ip[2] = n.address.ip[3] = 0;
            n.address.scope = n.index;
        } else {
            continue;
        }
        out.push_back(n);
    }
    ::freeifaddrs(list);
    return out;
}

Result<std::vector<Address>> resolve_blocking(const std::string& host, u16 port) {
    addrinfo hints{};
    hints.ai_family = AF_UNSPEC;
    hints.ai_socktype = SOCK_DGRAM;
    addrinfo* list = nullptr;
    const int rc = ::getaddrinfo(host.c_str(), nullptr, &hints, &list);
    if (rc != 0)
        return make_error("cannot resolve the host '" + host + "': " + ::gai_strerror(rc),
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
