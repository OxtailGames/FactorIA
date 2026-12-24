#include <algorithm>

#include "fa/platform/net/simulator.h"

namespace fa::net {
namespace {

// A router's queue: what would wait longer than this for the bandwidth is dropped.
constexpr u64 kMaxQueueUs = 1'000'000;
// What a simulator holds at most, whatever is sent through it.
constexpr std::size_t kMaxHeld = 16384;

u64 us(double ms) { return u64(std::min(std::max(ms, 0.0), 60'000.0) * 1000.0); }

}  // namespace

void LinkSimulator::reset(const Conditions& conditions, u64 seed) {
    conditions_ = conditions;
    rng_.reseed(seed);
    linkFreeAtUs_ = 0;
}

u64 LinkSimulator::one_way(u64 nowUs, std::size_t bytes) {
    u64 start = nowUs;
    if (conditions_.bandwidthKbps > 0) {
        const double seconds = double(bytes) * 8.0 / (std::max(conditions_.bandwidthKbps, 1.0) * 1000.0);
        linkFreeAtUs_ = std::max(linkFreeAtUs_, nowUs) + us(seconds * 1000.0);
        start = linkFreeAtUs_;
    }
    const double jitter = conditions_.jitterMs * (2.0 * double(rng_.next_float()) - 1.0);
    double delay = conditions_.delayMs + jitter;
    if (rng_.next_float() < float(conditions_.reorder))
        delay += 1.0 + double(rng_.next_float()) * std::max(2.0 * conditions_.jitterMs, 30.0);
    return start + us(delay);
}

void LinkSimulator::plan(u64 nowUs, std::size_t bytes, std::vector<u64>& deliverAt) {
    if (rng_.next_float() < float(conditions_.loss)) return;
    if (conditions_.bandwidthKbps > 0 && linkFreeAtUs_ > nowUs + kMaxQueueUs) return;
    deliverAt.push_back(one_way(nowUs, bytes));
    if (rng_.next_float() < float(conditions_.duplicate)) deliverAt.push_back(one_way(nowUs, bytes));
}

u64 LinkSimulator::plan_reliable(u64 nowUs, std::size_t bytes) {
    // Every loss costs one resend: a round trip and a little more.
    u64 penalty = 0;
    for (int i = 0; i < 16 && rng_.next_float() < float(conditions_.loss); ++i)
        penalty += us(2.0 * conditions_.delayMs + conditions_.jitterMs + 50.0);
    return one_way(nowUs, bytes) + penalty;
}

void SimulatedSocket::set_conditions(const Conditions& conditions, u64 seed) {
    active_ = conditions.any();
    up_.reset(conditions, seed);
    down_.reset(conditions, seed ^ 0x9e3779b97f4a7c15ULL);
}

void SimulatedSocket::hold(Queue& queue, LinkSimulator& link, const Address& address, std::span<const u8> data) {
    times_.clear();
    link.plan(nowUs_, data.size(), times_);
    for (const u64 at : times_)
        if (queue.size() < kMaxHeld) queue.emplace(at, Held{address, std::vector<u8>(data.begin(), data.end())});
}

bool SimulatedSocket::send(const Address& to, std::span<const u8> data) {
    if (!active_ && outgoing_.empty()) return inner_->send(to, data);
    hold(outgoing_, up_, to, data);
    return true;
}

void SimulatedSocket::advance(u64 nowUs) {
    nowUs_ = nowUs;
    inner_->advance(nowUs);
    while (!outgoing_.empty() && outgoing_.begin()->first <= nowUs_) {
        inner_->send(outgoing_.begin()->second.address, outgoing_.begin()->second.data);
        outgoing_.erase(outgoing_.begin());
    }
}

void SimulatedSocket::flush() {
    advance(nowUs_);  // what was held for no time at all
    inner_->flush();
}

bool SimulatedSocket::receive(Address& from, std::vector<u8>& data) {
    if (!active_ && incoming_.empty()) return inner_->receive(from, data);
    Address a;
    std::vector<u8> bytes;
    for (int i = 0; i < 4096 && inner_->receive(a, bytes); ++i) hold(incoming_, down_, a, bytes);
    if (incoming_.empty() || incoming_.begin()->first > nowUs_) return false;
    from = incoming_.begin()->second.address;
    data = std::move(incoming_.begin()->second.data);
    incoming_.erase(incoming_.begin());
    return true;
}

}  // namespace fa::net
