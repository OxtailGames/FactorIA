#include "relay_lobbies.h"

#include <string>

namespace fa {

namespace {

constexpr std::size_t kMaxWaiting = 4096;  // datagrams of one entrance between two updates
constexpr int kMaxConnections = 1024;

}  // namespace

bool RelayLobbies::Side::receive(net::Address& from, std::vector<u8>& data) {
    if (arriving.empty()) return false;
    from = arriving.front().first;
    data = std::move(arriving.front().second);
    arriving.pop_front();
    return true;
}

void RelayLobbies::Side::take_closed(std::vector<net::Address>& out) {
    if (!arriving.empty()) return;  // once all their datagrams were received
    out.insert(out.end(), gone.begin(), gone.end());
    gone.clear();
}

Result<std::unique_ptr<RelayLobbies>> RelayLobbies::make(const lobby::Config& config,
                                                         const std::vector<net::DatagramSocket*>& entrances,
                                                         int maxConnectionsPerAddress) {
    std::unique_ptr<RelayLobbies> made(new RelayLobbies(config));
    made->entrances_ = entrances;
    std::vector<std::unique_ptr<net::DatagramSocket>> sides;
    for (net::DatagramSocket* entrance : entrances) {
        auto side = std::make_unique<Side>(*entrance);
        made->sides_.push_back(side.get());
        sides.push_back(std::move(side));
    }
    auto identity = net::NetIdentity::generate();
    if (!identity) return identity.error();
    net::UdpConfig transport;
    transport.gameVersion = lobby::kTransportVersion;
    transport.webrtc = false;
    transport.maxConnections = kMaxConnections;
    transport.maxConnectionsPerAddress = maxConnectionsPerAddress;
    transport.maxPacketsPerSecond = 500;
    transport.maxQueuedBytes = 1u << 20;
    auto listening = net::UdpTransport::listen(std::move(sides), identity.value(), transport);
    if (!listening) return listening.error();
    made->transport_ = std::move(listening.value());
    return made;
}

void RelayLobbies::feed(std::size_t entrance, const net::Address& from, std::span<const u8> datagram) {
    Side& side = *sides_[entrance];
    if (side.arriving.size() < kMaxWaiting)
        side.arriving.emplace_back(from, std::vector<u8>(datagram.begin(), datagram.end()));
}

void RelayLobbies::closed(std::size_t entrance, const std::vector<net::Address>& addresses) {
    Side& side = *sides_[entrance];
    side.gone.insert(side.gone.end(), addresses.begin(), addresses.end());
}

void RelayLobbies::update(u64 nowUs) {
    transport_->update(nowUs);
    net::Event event;
    while (transport_->poll(event)) {
        if (event.type == net::Event::Type::Connected) {
            const net::Address at = transport_->peer_address(event.peer);
            book_.connect(event.peer, std::string(reinterpret_cast<const char*>(at.ip.data()), at.host_bytes()), nowUs);
        } else if (event.type == net::Event::Type::Disconnected) {
            book_.disconnect(event.peer, nowUs);
        } else if (event.type == net::Event::Type::Message) {
            book_.receive(static_cast<u64>(event.peer), event.data, nowUs);
        }
    }
    book_.update(nowUs);
    // A place is kept for who uses the lobbies, not for any connection that answers its pings.
    for (const u64 connection : book_.overdue(nowUs)) {
        transport_->disconnect(static_cast<net::PeerId>(connection), "in no lobby for too long");
        book_.disconnect(connection, nowUs);
    }
    for (const lobby::Outgoing& o : book_.take())
        // A player who does not read what it is sent fills its own queue and is told nothing more.
        (void)transport_->send(static_cast<net::PeerId>(o.connection),
                               {reinterpret_cast<const u8*>(o.text.data()), o.text.size()});
    // Somebody in the lobbies is somebody to the entrance: a WebSocket server closes connections nobody claims.
    if (nowUs - claimedUs_ >= 1'000'000) {
        claimedUs_ = nowUs;
        for (const net::PeerId peer : transport_->peers())
            for (net::DatagramSocket* entrance : entrances_) entrance->claim(transport_->peer_address(peer));
    }
    transport_->update(nowUs);
}

}  // namespace fa
