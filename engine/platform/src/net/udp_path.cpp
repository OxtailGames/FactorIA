// The data channels of the UDP transport (udp_path.h).
#include "udp_path.h"

#include "rtc/stun.h"
#include "wire.h"

namespace fa::net {

namespace {

// The connection keeps using its socket this often: a relay or a proxy lets go of one that says nothing.
constexpr u64 kSocketUs = 5'000'000;
constexpr std::size_t kCandidates = 8;

#if defined(__EMSCRIPTEN__) && defined(FA_FEATURES_FIXED)
// The small player of playable ads says it has no channel: its size is budgeted and an ad opens no connection, so the
// compiler drops all that is below the test of this value, the browser's side included.
constexpr u8 kOwnFeatures = 0;
#elif defined(__EMSCRIPTEN__)
constexpr u8 kOwnFeatures = wire::kFeatureDataChannel | wire::kFeatureBrowser;
#else
constexpr u8 kOwnFeatures = wire::kFeatureDataChannel;
#endif

}  // namespace

bool is_channel_datagram(std::span<const u8> datagram) {
    return !datagram.empty() && (rtc::is_stun(datagram) || (datagram[0] >= 20 && datagram[0] <= 63));
}

void PathSockets::open() {
    if (opened_ || !shared_.empty()) return;
    opened_ = true;
    if (config_.webrtcSockets) {
        own_ = config_.webrtcSockets();
        return;
    }
    for (const Address::Family family : {Address::Family::IPv4, Address::Family::IPv6}) {
        auto socket = UdpSocket::open(Address::any(family, 0));
        if (socket.ok()) own_.push_back(std::move(*socket));
    }
}

std::vector<Address> PathSockets::candidates() const {
    std::vector<Address> out, loopback;
    const auto add = [&](const DatagramSocket& socket) {
        for (const Address& bound : socket.local_addresses()) {
            const std::size_t bytes = bound.host_bytes();
            bool any = true;
            for (std::size_t i = 0; i < bytes; ++i) any = any && bound.ip[i] == 0;
            if (!any) {
                out.push_back(bound);
                continue;
            }
            for (const NetworkInterface& card : network_interfaces()) {
                // A link-local address means nothing without the card it is on, which the peer cannot name.
                if (card.address.family != bound.family || card.loopback || card.address.scope != 0) continue;
                Address a = card.address;
                a.port = bound.port;
                out.push_back(a);
            }
            loopback.push_back(Address::loopback(bound.family, bound.port));
        }
    };
    for (const DatagramSocket* s : shared_) add(*s);
    for (const auto& s : own_) add(*s);
    // Loopback last: it only helps a browser of the same computer.
    if (out.size() + loopback.size() > kCandidates) out.resize(kCandidates - std::min(loopback.size(), kCandidates));
    out.insert(out.end(), loopback.begin(), loopback.end());
    return out;
}

void PathSockets::send(const Address& to, std::span<const u8> datagram) {
    for (DatagramSocket* s : shared_)
        if (s->local_address().family == to.family) {
            s->send(to, datagram);
            return;
        }
    for (const auto& s : own_)
        if (s->local_address().family == to.family) {
            s->send(to, datagram);
            return;
        }
}

bool PathSockets::receive(Address& from, std::vector<u8>& datagram) {
    for (std::size_t tried = 0; tried < own_.size(); ++tried) {
        if (own_[next_ % own_.size()]->receive(from, datagram)) return true;
        ++next_;
    }
    return false;
}

void PathSockets::advance(u64 nowUs) {
    for (const auto& s : own_) s->advance(nowUs);
}

void PathSockets::flush() {
    for (const auto& s : own_) s->flush();
}

u8 PathLink::features(const UdpConfig& config) { return config.webrtc ? kOwnFeatures : u8(0); }

std::unique_ptr<PathLink> PathLink::make(const UdpConfig& config, u8 theirs, bool server, PathSockets& sockets) {
    const u8 ours = features(config);
    if ((ours & theirs & wire::kFeatureDataChannel) == 0) return nullptr;
    const bool browser = (ours & wire::kFeatureBrowser) != 0, theirBrowser = (theirs & wire::kFeatureBrowser) != 0;
    // Two native ends already speak UDP to each other.
    if (!browser && !theirBrowser && !config.webrtcBetweenNatives) return nullptr;

    rtc::PathOptions options;
    // A browser makes the offer; between two of a kind, the client.
    options.offerer = server ? browser && !theirBrowser : browser || !theirBrowser;
    options.server = server;
    options.iceServers = config.iceServers;
    if (!browser) {
        sockets.open();
        options.hostCandidates = sockets.candidates();
        options.sendUdp = [&sockets](const Address& to, std::span<const u8> datagram) { sockets.send(to, datagram); };
    }
    auto path = rtc::make_peer_path(std::move(options));
    if (!path) return nullptr;
    return std::unique_ptr<PathLink>(new PathLink(std::move(path)));
}

void PathLink::update(Connection& connection, u64 nowUs) {
    std::vector<u8> signal;
    while (connection.take_signal(signal)) path_->signal(signal, nowUs);
    path_->update(nowUs);
    while (path_->next_signal(signal)) connection.send_signal(std::move(signal));
    connection.limit_datagram(path_->open() ? u16(rtc::kPathDatagram) : u16(0));
}

bool PathLink::send(std::span<const u8> datagram, u64 nowUs) {
    if (nowUs - socketUs_ >= kSocketUs) {
        socketUs_ = nowUs;
        return false;
    }
    if (path_->send(datagram, nowUs)) return true;
    socketUs_ = nowUs;
    return false;
}

}  // namespace fa::net
