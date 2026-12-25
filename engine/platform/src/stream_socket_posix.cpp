// TCP streams of Linux, Android, macOS and iOS.
#if !defined(_WIN32) && !defined(__EMSCRIPTEN__)

#include <arpa/inet.h>
#include <fcntl.h>
#include <netinet/in.h>
#include <netinet/tcp.h>
#include <sys/socket.h>
#include <unistd.h>

#include <algorithm>
#include <array>
#include <cerrno>
#include <cstring>

#include "fa/platform/net/stream.h"

namespace fa::net {
namespace {

// A write on a connection the other side closed must be an error, never SIGPIPE, which would end the program.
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

bool set_up(int fd) {
    const int flags = fcntl(fd, F_GETFL, 0);
    if (flags < 0 || fcntl(fd, F_SETFL, flags | O_NONBLOCK) != 0) return false;
    (void)fcntl(fd, F_SETFD, FD_CLOEXEC);
#if defined(SO_NOSIGPIPE)
    const int on = 1;
    (void)setsockopt(fd, SOL_SOCKET, SO_NOSIGPIPE, &on, sizeof on);
#endif
    return true;
}

class PosixStream final : public StreamSocket {
public:
    PosixStream(int fd, const Address& remote) : fd_(fd), remote_(remote) {}
    ~PosixStream() override { ::close(fd_); }
    PosixStream(const PosixStream&) = delete;
    PosixStream& operator=(const PosixStream&) = delete;

    Address remote_address() const override { return remote_; }

    std::ptrdiff_t write(std::span<const u8> data) override {
        const auto n = ::send(fd_, data.data(), data.size(), kSendFlags);
        if (n >= 0) return std::ptrdiff_t(n);
        // ENOBUFS: no buffer space: later, not never.
        return errno == EWOULDBLOCK || errno == EAGAIN || errno == EINTR || errno == ENOBUFS ? 0 : -1;
    }

    bool read(std::vector<u8>& data, std::size_t maxBytes) override {
        std::array<u8, 4096> buffer;
        while (maxBytes > 0) {
            const auto n = ::recv(fd_, buffer.data(), std::min(buffer.size(), maxBytes), 0);
            if (n == 0) return false;
            if (n < 0) return errno == EWOULDBLOCK || errno == EAGAIN || errno == EINTR;
            data.insert(data.end(), buffer.begin(), buffer.begin() + std::ptrdiff_t(n));
            maxBytes -= std::size_t(n);
        }
        return true;
    }

private:
    int fd_;
    Address remote_;
};

class PosixListener final : public StreamListener {
public:
    PosixListener(int fd, const Address& local) : fd_(fd), local_(local) {}
    ~PosixListener() override { ::close(fd_); }
    PosixListener(const PosixListener&) = delete;
    PosixListener& operator=(const PosixListener&) = delete;

    Address local_address() const override { return local_; }

    std::unique_ptr<StreamSocket> accept() override {
        sockaddr_storage from{};
        socklen_t size = sizeof from;
        const int fd = ::accept(fd_, reinterpret_cast<sockaddr*>(&from), &size);
        if (fd < 0) return nullptr;
        const int on = 1;
        (void)setsockopt(fd, IPPROTO_TCP, TCP_NODELAY, &on, sizeof on);
        if (!set_up(fd)) {
            ::close(fd);
            return nullptr;
        }
        return std::make_unique<PosixStream>(fd, from_sockaddr(from));
    }

private:
    int fd_;
    Address local_;
};

std::string os_error(const char* what, const Address& a) {
    return std::string("net: cannot ") + what + " " + a.to_string() + ": " + std::strerror(errno);
}

}  // namespace

Result<std::unique_ptr<StreamListener>> listen_tcp(const Address& bind) {
    if (!bind.valid()) return make_error("net: no address to listen on", "Use Address::any or Address::loopback.");
    const bool v4 = bind.family == Address::Family::IPv4;
    const int fd = ::socket(v4 ? AF_INET : AF_INET6, SOCK_STREAM, IPPROTO_TCP);
    if (fd < 0) return make_error(os_error("open a socket for", bind));
    const int on = 1;
    (void)setsockopt(fd, SOL_SOCKET, SO_REUSEADDR, &on, sizeof on);  // a restart need not wait for old connections
    if (!v4) (void)setsockopt(fd, IPPROTO_IPV6, IPV6_V6ONLY, &on, sizeof on);
    sockaddr_storage address;
    const socklen_t size = to_sockaddr(bind, address);
    sockaddr_storage bound{};
    socklen_t boundSize = sizeof bound;
    if (::bind(fd, reinterpret_cast<const sockaddr*>(&address), size) != 0 || ::listen(fd, 64) != 0 ||
        ::getsockname(fd, reinterpret_cast<sockaddr*>(&bound), &boundSize) != 0 || !set_up(fd)) {
        const std::string message = os_error("listen on", bind);
        ::close(fd);
        return make_error(message, "Another program may use the port; port 0 takes a free one.");
    }
    return std::unique_ptr<StreamListener>(std::make_unique<PosixListener>(fd, from_sockaddr(bound)));
}

}  // namespace fa::net

#endif
