// The data channels of one end of the UDP transport (rtc/path.h): the sockets they share and, per connection, what moves
// its datagrams and signals between the channel and the ordinary way.
#pragma once

#include <memory>
#include <vector>

#include "connection.h"
#include "fa/platform/net/udp_transport.h"
#include "rtc/path.h"

namespace fa::net {

// The UDP sockets the channels of a native end send from: the transport's own UDP sockets, or ones opened for them when
// the connection runs on something else. On the web the browser has its own.
class PathSockets {
public:
    explicit PathSockets(const UdpConfig& config) : config_(config) {}
    // A UDP socket of the transport, which reads it itself and passes STUN and DTLS on.
    void share(DatagramSocket& socket) { shared_.push_back(&socket); }
    // Opens sockets when there is none yet.
    void open();
    std::vector<Address> candidates() const;
    void send(const Address& to, std::span<const u8> datagram);
    // The next datagram of the sockets opened here.
    bool receive(Address& from, std::vector<u8>& datagram);
    void advance(u64 nowUs);
    void flush();
    // The names of the STUN servers, looked up once for all the channels of the transport.
    rtc::StunLookups& lookups() { return lookups_; }

private:
    const UdpConfig& config_;
    rtc::StunLookups lookups_;
    std::vector<DatagramSocket*> shared_;
    std::vector<std::unique_ptr<DatagramSocket>> own_;
    std::size_t next_ = 0;
    bool opened_ = false;
};

// The channel of one connection.
class PathLink {
public:
    // What this end says in its handshake (wire::kFeature...).
    static u8 features(const UdpConfig& config);
    // nullptr when the two ends do not call for a channel or it cannot be made. `server` is the game's host.
    static std::unique_ptr<PathLink> make(const UdpConfig& config, u8 theirs, bool server, PathSockets& sockets);

    // Signals and timers. Call before the connection's own update.
    void update(Connection& connection, u64 nowUs);
    // False: the datagram goes the ordinary way (no channel, or it is one that goes both ways).
    bool send(std::span<const u8> datagram, u64 nowUs);
    rtc::UdpInput input_udp(const Address& from, std::span<const u8> datagram, u64 nowUs) {
        return path_->input_udp(from, datagram, nowUs);
    }
    bool likely_udp(std::span<const u8> datagram) const { return path_->likely_udp(datagram); }
    bool receive(std::vector<u8>& datagram) { return path_->receive(datagram); }
    // Datagrams go by the channel now.
    bool carrying(u64 nowUs) const { return nowUs >= asideUntilUs_ && path_->usable(nowUs); }
    bool failed() const { return path_->failed(); }

private:
    explicit PathLink(std::unique_ptr<rtc::PeerPath> path) : path_(std::move(path)) {}

    std::unique_ptr<rtc::PeerPath> path_;
    u64 bothUs_ = 0;        // the last datagram that went both ways
    u64 asideUntilUs_ = 0;  // what went by the channel was not acknowledged: the socket carries until then
};

// Whether a datagram of a shared UDP socket is for a channel (STUN or DTLS, RFC 7983), never one of our protocol.
bool is_channel_datagram(std::span<const u8> datagram);

}  // namespace fa::net
