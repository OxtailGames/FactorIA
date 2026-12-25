// TCP streams of Windows (Winsock 2).
#ifdef _WIN32

#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <winsock2.h>
#include <ws2tcpip.h>
#include <windows.h>

#include <algorithm>
#include <array>
#include <cstring>

#include "fa/platform/net/stream.h"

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

bool set_up(SOCKET s) {
    // A child process the engine starts (with inherited handles) must not keep the port taken.
    (void)SetHandleInformation(reinterpret_cast<HANDLE>(s), HANDLE_FLAG_INHERIT, 0);
    u_long nonBlocking = 1;
    return ioctlsocket(s, static_cast<long>(FIONBIO), &nonBlocking) == 0;
}

class Win32Stream final : public StreamSocket {
public:
    Win32Stream(SOCKET fd, const Address& remote) : fd_(fd), remote_(remote) {}
    ~Win32Stream() override { closesocket(fd_); }
    Win32Stream(const Win32Stream&) = delete;
    Win32Stream& operator=(const Win32Stream&) = delete;

    Address remote_address() const override { return remote_; }

    std::ptrdiff_t write(std::span<const u8> data) override {
        const int size = int(std::min<std::size_t>(data.size(), 1u << 20));
        const int n = ::send(fd_, reinterpret_cast<const char*>(data.data()), size, 0);
        if (n != SOCKET_ERROR) return std::ptrdiff_t(n);
        const int error = WSAGetLastError();
        return error == WSAEWOULDBLOCK || error == WSAENOBUFS ? 0 : -1;  // no buffer space: later, not never
    }

    bool read(std::vector<u8>& data, std::size_t maxBytes) override {
        std::array<u8, 4096> buffer;
        while (maxBytes > 0) {
            const int want = int(std::min(buffer.size(), maxBytes));
            const int n = ::recv(fd_, reinterpret_cast<char*>(buffer.data()), want, 0);
            if (n == 0) return false;
            if (n == SOCKET_ERROR) return WSAGetLastError() == WSAEWOULDBLOCK;
            data.insert(data.end(), buffer.begin(), buffer.begin() + std::ptrdiff_t(n));
            maxBytes -= std::size_t(n);
        }
        return true;
    }

private:
    SOCKET fd_;
    Address remote_;
};

class Win32Listener final : public StreamListener {
public:
    Win32Listener(SOCKET fd, const Address& local) : fd_(fd), local_(local) {}
    ~Win32Listener() override { closesocket(fd_); }
    Win32Listener(const Win32Listener&) = delete;
    Win32Listener& operator=(const Win32Listener&) = delete;

    Address local_address() const override { return local_; }

    std::unique_ptr<StreamSocket> accept() override {
        sockaddr_storage from{};
        int size = int(sizeof from);
        const SOCKET fd = ::accept(fd_, reinterpret_cast<sockaddr*>(&from), &size);
        if (fd == INVALID_SOCKET) return nullptr;
        const BOOL on = TRUE;
        (void)setsockopt(fd, IPPROTO_TCP, TCP_NODELAY, reinterpret_cast<const char*>(&on), int(sizeof on));
        if (!set_up(fd)) {
            closesocket(fd);
            return nullptr;
        }
        return std::make_unique<Win32Stream>(fd, from_sockaddr(from));
    }

private:
    SOCKET fd_;
    Address local_;
};

std::string os_error(const char* what, const Address& a) {
    return std::string("net: cannot ") + what + " " + a.to_string() + ": Winsock error " +
           std::to_string(WSAGetLastError());
}

}  // namespace

Result<std::unique_ptr<StreamListener>> listen_tcp(const Address& bind) {
    if (!bind.valid()) return make_error("net: no address to listen on", "Use Address::any or Address::loopback.");
    if (!winsock_ready()) return make_error("net: Winsock does not start");
    const bool v4 = bind.family == Address::Family::IPv4;
    const SOCKET fd = ::socket(v4 ? AF_INET : AF_INET6, SOCK_STREAM, IPPROTO_TCP);
    if (fd == INVALID_SOCKET) return make_error(os_error("open a socket for", bind));
    // Without this another program can bind the same port and take the connections.
    const BOOL on = TRUE;
    (void)setsockopt(fd, SOL_SOCKET, SO_EXCLUSIVEADDRUSE, reinterpret_cast<const char*>(&on), int(sizeof on));
    if (!v4) (void)setsockopt(fd, IPPROTO_IPV6, IPV6_V6ONLY, reinterpret_cast<const char*>(&on), int(sizeof on));
    sockaddr_storage address;
    const int size = to_sockaddr(bind, address);
    sockaddr_storage bound{};
    int boundSize = int(sizeof bound);
    if (::bind(fd, reinterpret_cast<const sockaddr*>(&address), size) != 0 || ::listen(fd, 64) != 0 ||
        ::getsockname(fd, reinterpret_cast<sockaddr*>(&bound), &boundSize) != 0 || !set_up(fd)) {
        const std::string message = os_error("listen on", bind);
        closesocket(fd);
        return make_error(message, "Another program may use the port; port 0 takes a free one.");
    }
    return std::unique_ptr<StreamListener>(std::make_unique<Win32Listener>(fd, from_sockaddr(bound)));
}

}  // namespace fa::net

#endif
