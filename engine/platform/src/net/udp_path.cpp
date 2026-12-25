// The data channels of the UDP transport (udp_path.h).
#include "udp_path.h"

#include "rtc/stun.h"
#include "wire.h"

namespace fa::net {

namespace {

// A datagram goes both ways this often while the channel carries, and while it is quiet.
constexpr u64 kBothUs = 5'000'000;
constexpr u64 kBothQuietUs = 1'000'000;
// A channel can be heard and not deliver. Nothing acknowledged for this long while datagrams go by it: the socket
// carries for a while, longer than the other end, which then hears nothing, takes to give the channel up.
constexpr u64 kUnansweredUs = 2'000'000;
constexpr u64 kAsideUs = rtc::kPathSilentUs + 2'000'000;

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
    // In the order they are worth offering, for when not all fit: the cards' IPv4, their IPv6, and loopback last, which
    // only helps a browser of the same computer.
    std::vector<Address> v4, v6, loopback;
    const auto keep = [&](const Address& a) { (a.family == Address::Family::IPv4 ? v4 : v6).push_back(a); };
    const auto add = [&](const DatagramSocket& socket) {
        for (const Address& bound : socket.local_addresses()) {
            const std::size_t bytes = bound.host_bytes();
            bool any = true;
            for (std::size_t i = 0; i < bytes; ++i) any = any && bound.ip[i] == 0;
            if (!any) {
                keep(bound);
                continue;
            }
            for (const NetworkInterface& card : network_interfaces()) {
                // A link-local address means nothing without the card it is on, which the peer cannot name.
                if (card.address.family != bound.family || card.loopback || card.address.scope != 0) continue;
                Address a = card.address;
                a.port = bound.port;
                keep(a);
            }
            loopback.push_back(Address::loopback(bound.family, bound.port));
        }
    };
    for (const DatagramSocket* s : shared_) add(*s);
    for (const auto& s : own_) add(*s);
    v4.insert(v4.end(), v6.begin(), v6.end());
    v4.insert(v4.end(), loopback.begin(), loopback.end());
    return v4;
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
        options.lookups = &sockets.lookups();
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
    if (carrying(nowUs) && connection.unanswered_for(nowUs) >= kUnansweredUs) asideUntilUs_ = nowUs + kAsideUs;
    while (path_->next_signal(signal)) connection.send_signal(std::move(signal));
    connection.limit_datagram(path_->open() ? u16(rtc::kPathDatagram) : u16(0));
}

bool PathLink::send(std::span<const u8> datagram, u64 nowUs) {
    // Now and then a datagram goes both ways, and the replay window drops the copy that comes second. By the socket, so
    // that a relay or a proxy keeps the link: sent only that way it would arrive after later ones of a faster channel,
    // and be taken for lost. By the channel, so that the other end goes on hearing it, also after it went quiet: neither
    // end sends on a channel it hears nothing from, and these copies are what brings it back.
    // One too large for the channel goes by the socket alone and does not count.
    const bool carries = carrying(nowUs);
    const u64 every = carries ? kBothUs : kBothQuietUs;
    if (datagram.size() <= rtc::kPathDatagram && nowUs - bothUs_ >= every) {
        bothUs_ = nowUs;
        path_->probe(datagram, nowUs);
        return false;
    }
    return carries && path_->send(datagram, nowUs);
}

}  // namespace fa::net
