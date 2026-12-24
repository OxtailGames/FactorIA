// The simulator over any transport. The inner one is perfect or close to it (the pair in memory, a TCP stream): here its
// messages are delayed, and only what may be lost is lost.
#include <algorithm>
#include <map>

#include "fa/platform/net/transport.h"

namespace fa::net {
namespace {

constexpr std::size_t kMaxHeldBytes = 16u << 20;
constexpr std::size_t kMaxHeld = 16384;

class SimulatedTransport final : public Transport {
public:
    explicit SimulatedTransport(std::unique_ptr<Transport> inner) : inner_(std::move(inner)) {}

    std::string_view kind() const override { return inner_->kind(); }

    bool can_simulate() const override { return true; }
    bool simulate(const Conditions& conditions, u64 seed) override {
        active_ = conditions.any();
        up_.reset(conditions, seed);
        down_.reset(conditions, seed ^ 0x9e3779b97f4a7c15ULL);
        return true;
    }

    void update(u64 nowUs) override {
        nowUs_ = nowUs;
        release_outgoing();
        inner_->update(nowUs);
        Event e;
        while (incoming_.size() < kMaxHeld && heldBytes_ < kMaxHeldBytes && inner_->poll(e)) take(std::move(e));
    }

    bool poll(Event& out) override {
        if (incoming_.empty() || incoming_.begin()->first > nowUs_) return false;
        out = std::move(incoming_.begin()->second);
        heldBytes_ -= out.data.size();
        incoming_.erase(incoming_.begin());
        return true;
    }

    Result<void> send(PeerId peer, std::span<const u8> data, const SendOptions& options) override {
        if (!active_ && outgoing_.empty()) return inner_->send(peer, data, options);
        const std::vector<PeerId> connected = inner_->peers();
        if (!std::binary_search(connected.begin(), connected.end(), peer))
            return make_error("net: no connected peer " + std::to_string(peer));
        if (data.size() > kMaxMessageBytes)
            return make_error("net: a message of " + std::to_string(data.size()) + " bytes", "The limit is 1 MiB.");
        if (options.channel >= kChannels || options.priority >= kPriorities)
            return make_error("net: channel is 0..7 and priority 0..3");
        if (outgoing_.size() >= kMaxHeld || outgoingBytes_ + data.size() > kMaxHeldBytes)
            return make_error("net: the send queue is full", "The simulated link is too slow: see pressure().");
        times_.clear();
        if (reliable(options.delivery)) {
            u64 at = up_.plan_reliable(nowUs_, data.size());
            if (options.delivery == Delivery::ReliableOrdered) at = in_order(lastOut_[key(peer, options.channel)], at);
            times_.push_back(at);
        } else {
            up_.plan(nowUs_, data.size(), times_);
        }
        for (const u64 at : times_) {
            outgoing_.emplace(at, Out{peer, options, std::vector<u8>(data.begin(), data.end())});
            outgoingBytes_ += data.size();
        }
        return {};
    }

    void disconnect(PeerId peer, std::string_view text) override {
        flush_outgoing(peer);
        inner_->disconnect(peer, text);
    }
    void close(std::string_view text) override {
        for (const PeerId peer : inner_->peers()) flush_outgoing(peer);
        inner_->close(text);
    }
    std::vector<PeerId> peers() const override { return inner_->peers(); }
    std::optional<PeerStats> stats(PeerId peer) const override {
        auto s = inner_->stats(peer);
        if (s && active_) s->rttMs += 2.0 * up_.conditions().delayMs;
        return s;
    }
    double pressure(PeerId peer) const override {
        return std::max(inner_->pressure(peer), double(outgoingBytes_) / double(kMaxHeldBytes));
    }

private:
    struct Out {
        PeerId peer;
        SendOptions options;
        std::vector<u8> data;
    };

    static bool reliable(Delivery d) { return d == Delivery::ReliableOrdered || d == Delivery::ReliableUnordered; }
    static u64 key(PeerId peer, u8 channel) { return (u64(peer) << 8) | channel; }
    static u64 in_order(u64& last, u64 at) {
        last = std::max(last, at);
        return last;
    }

    void take(Event&& e) {
        const std::size_t bytes = e.data.size();
        times_.clear();
        if (!active_) {
            times_.push_back(nowUs_);
        } else if (e.type != Event::Type::Message) {
            u64 at = down_.plan_reliable(nowUs_, 0);
            // A disconnection comes after every reliable message of its peer.
            if (e.type == Event::Type::Disconnected) at = std::max(at, lastReliableIn_[e.peer]);
            lastReliableIn_[e.peer] = std::max(lastReliableIn_[e.peer], at);
            times_.push_back(at);
        } else if (reliable(e.delivery)) {
            u64 at = down_.plan_reliable(nowUs_, bytes);
            if (e.delivery == Delivery::ReliableOrdered) at = in_order(lastIn_[key(e.peer, e.channel)], at);
            lastReliableIn_[e.peer] = std::max(lastReliableIn_[e.peer], at);
            times_.push_back(at);
        } else {
            down_.plan(nowUs_, bytes, times_);
        }
        for (std::size_t i = 0; i < times_.size(); ++i) {
            heldBytes_ += bytes;
            if (i + 1 < times_.size())
                incoming_.emplace(times_[i], e);
            else
                incoming_.emplace(times_[i], std::move(e));
        }
    }

    void release_outgoing() {
        while (!outgoing_.empty() && outgoing_.begin()->first <= nowUs_) {
            const Out& o = outgoing_.begin()->second;
            (void)inner_->send(o.peer, o.data, o.options);  // a peer that left takes nothing
            outgoingBytes_ -= o.data.size();
            outgoing_.erase(outgoing_.begin());
        }
    }

    // Closing keeps the promise of what was sent as reliable.
    void flush_outgoing(PeerId peer) {
        for (auto it = outgoing_.begin(); it != outgoing_.end();) {
            if (it->second.peer != peer) {
                ++it;
                continue;
            }
            if (reliable(it->second.options.delivery)) (void)inner_->send(peer, it->second.data, it->second.options);
            outgoingBytes_ -= it->second.data.size();
            it = outgoing_.erase(it);
        }
    }

    std::unique_ptr<Transport> inner_;
    bool active_ = false;
    LinkSimulator up_, down_;
    std::multimap<u64, Out> outgoing_;  // by time of delivery; equal times keep their order
    std::multimap<u64, Event> incoming_;
    std::map<u64, u64> lastOut_, lastIn_;
    std::map<PeerId, u64> lastReliableIn_;
    std::vector<u64> times_;
    std::size_t outgoingBytes_ = 0;
    std::size_t heldBytes_ = 0;
    u64 nowUs_ = 0;
};

}  // namespace

std::unique_ptr<Transport> make_simulated_transport(std::unique_ptr<Transport> inner) {
    return std::make_unique<SimulatedTransport>(std::move(inner));
}

}  // namespace fa::net
