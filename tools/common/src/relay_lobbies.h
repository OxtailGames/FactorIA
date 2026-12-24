// The lobbies of a relay (fa/services/lobby.h), for the players of the games that have no store lobbies. They share the
// relay's entrances: what arrives there and is not the relay's protocol (which starts "FR") is a datagram of the
// real-time transport, whose connections are encrypted, reliable and limited per address.
#pragma once

#include <deque>
#include <memory>
#include <span>
#include <utility>
#include <vector>

#include "fa/core/types.h"
#include "fa/platform/net/udp_transport.h"
#include "fa/services/lobby.h"

namespace fa {

class RelayLobbies {
public:
    // `entrances` are the relay's sockets: they outlive this.
    static Result<std::unique_ptr<RelayLobbies>> make(const lobby::Config& config,
                                                      const std::vector<net::DatagramSocket*>& entrances,
                                                      int maxConnectionsPerAddress);

    void feed(std::size_t entrance, const net::Address& from, std::span<const u8> datagram);
    void closed(std::size_t entrance, const std::vector<net::Address>& addresses);
    void update(u64 nowUs);
    std::size_t lobbies() const { return book_.lobbies(); }
    std::size_t players() const { return book_.connections(); }

private:
    // What the transport reads of one entrance, and writes back through it.
    class Side final : public net::DatagramSocket {
    public:
        explicit Side(net::DatagramSocket& under) : under_(under) {}
        net::Address local_address() const override { return under_.local_address(); }
        bool send(const net::Address& to, std::span<const u8> data) override { return under_.send(to, data); }
        bool receive(net::Address& from, std::vector<u8>& data) override;
        std::string_view transport_kind() const override { return under_.transport_kind(); }
        std::string describe(const net::Address& peer) const override { return under_.describe(peer); }
        void take_closed(std::vector<net::Address>& out) override;

        std::deque<std::pair<net::Address, std::vector<u8>>> arriving;
        std::vector<net::Address> gone;

    private:
        net::DatagramSocket& under_;
    };

    explicit RelayLobbies(const lobby::Config& config) : book_(config) {}

    lobby::Book book_;
    std::vector<net::DatagramSocket*> entrances_;
    std::vector<Side*> sides_;  // owned by the transport
    std::unique_ptr<net::UdpTransport> transport_;
    u64 claimedUs_ = 0;
};

}  // namespace fa
