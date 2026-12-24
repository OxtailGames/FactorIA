// A bad network on purpose: delay, jitter, loss, duplication, reorder and a bandwidth limit, drawn from a seed, so the
// same traffic over the same clock is lost and delayed in the same way every run.
//
// SimulatedSocket works on datagrams, under the UDP transport's protocol (which then resends, measures and slows down as
// it would on a real network). SimulatedTransport (transport.h) works on messages, over any transport.
#pragma once

#include <map>
#include <memory>
#include <vector>

#include "fa/core/math.h"
#include "fa/platform/net/datagram.h"

namespace fa::net {

// All zero = a perfect link. Delays are one way, applied to what an end sends and to what it receives, so a round trip
// grows by twice delayMs.
struct Conditions {
    double delayMs = 0;
    double jitterMs = 0;       // the delay varies uniformly by up to this, so datagrams may arrive out of order
    double loss = 0;           // 0..1, the chance that a datagram is lost
    double duplicate = 0;      // 0..1, the chance that it arrives twice
    double reorder = 0;        // 0..1, the chance that it is held back behind later ones
    double bandwidthKbps = 0;  // kilobits per second in each direction, 0 = unlimited

    bool any() const {
        return delayMs > 0 || jitterMs > 0 || loss > 0 || duplicate > 0 || reorder > 0 || bandwidthKbps > 0;
    }
};

// Decides what happens to each item sent over one direction of a link.
class LinkSimulator {
public:
    LinkSimulator() = default;
    LinkSimulator(const Conditions& link, u64 seed) { reset(link, seed); }
    void reset(const Conditions& link, u64 seed);
    const Conditions& conditions() const { return conditions_; }

    // Appends to `deliverAt` (microseconds) when an item of `bytes` sent now arrives: nothing when it is lost, two times
    // when it is duplicated.
    void plan(u64 nowUs, std::size_t bytes, std::vector<u64>& deliverAt);
    // The pieces of plan() for a link that must deliver (a reliable stream): the time of one delivery, never lost.
    u64 plan_reliable(u64 nowUs, std::size_t bytes);

private:
    u64 one_way(u64 nowUs, std::size_t bytes);

    Conditions conditions_;
    Rng rng_;
    u64 linkFreeAtUs_ = 0;
};

// A socket behind a simulated link. With no conditions set it passes everything through.
class SimulatedSocket final : public DatagramSocket {
public:
    explicit SimulatedSocket(std::unique_ptr<DatagramSocket> inner) : inner_(std::move(inner)) {}
    void set_conditions(const Conditions& conditions, u64 seed);

    Address local_address() const override { return inner_->local_address(); }
    bool send(const Address& to, std::span<const u8> data) override;
    bool receive(Address& from, std::vector<u8>& data) override;
    void flush() override;
    void advance(u64 nowUs) override;
    std::string_view transport_kind() const override { return inner_->transport_kind(); }
    std::string describe(const Address& peer) const override { return inner_->describe(peer); }
    std::string broken() const override { return inner_->broken(); }
    void take_closed(std::vector<Address>& out) override {
        if (incoming_.empty()) inner_->take_closed(out);  // what is held still has to arrive
    }
    std::vector<Address> local_addresses() const override { return inner_->local_addresses(); }
    void claim(const Address& peer) override { inner_->claim(peer); }

private:
    struct Held {
        Address address;
        std::vector<u8> data;
    };
    using Queue = std::multimap<u64, Held>;  // by time of delivery

    void hold(Queue& queue, LinkSimulator& link, const Address& address, std::span<const u8> data);

    std::unique_ptr<DatagramSocket> inner_;
    bool active_ = false;
    LinkSimulator up_, down_;
    Queue outgoing_, incoming_;
    std::vector<u64> times_;
    u64 nowUs_ = 0;
};

}  // namespace fa::net
