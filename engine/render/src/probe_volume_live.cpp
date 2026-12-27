#include "probe_volume_live.h"

#include <algorithm>
#include <cmath>
#include <tuple>

namespace fa::render {

int probe_settle_captures(float hysteresis) {
    if (!(hysteresis > 0.0f)) return 1;
    const float h = std::min(hysteresis, 0.99f);
    // ln(1/64); the small amount keeps an exact quotient from rounding up.
    const double n = std::ceil(-4.1588830833596715 / std::log(double(h)) - 1.0e-6);
    return int(std::clamp(n, 1.0, 200.0));
}

void PvCaptureQueue::reset(int pool) {
    slots_.assign(std::size_t(std::max(pool, 0)), Slot{});
    serial_ = 0;
    pending_ = 0;
}

void PvCaptureQueue::put(int slot, Vec3 at, int settle) {
    if (slot < 0 || std::size_t(slot) >= slots_.size()) return;
    Slot& s = slots_[std::size_t(slot)];
    if (s.used && s.left > 0) --pending_;
    s = Slot{};
    s.used = true;
    s.at = at;
    s.settle = std::int16_t(std::clamp(settle, 1, 200));
    s.left = s.settle;
    ++pending_;
}

void PvCaptureQueue::drop(int slot) {
    if (slot < 0 || std::size_t(slot) >= slots_.size()) return;
    Slot& s = slots_[std::size_t(slot)];
    if (s.used && s.left > 0) --pending_;
    s = Slot{};
}

void PvCaptureQueue::again(Slot& s) {
    if (s.left <= 0) ++pending_;
    s.left = s.settle;
}

void PvCaptureQueue::changed(Vec3 lo, Vec3 hi) {
    for (Slot& s : slots_) {
        if (!s.used) continue;
        again(s);
        s.near = s.near || (s.at.x >= lo.x && s.at.x <= hi.x && s.at.y >= lo.y && s.at.y <= hi.y && s.at.z >= lo.z &&
                            s.at.z <= hi.z);
    }
}

void PvCaptureQueue::changed_everywhere() {
    for (Slot& s : slots_)
        if (s.used) again(s);
}

void PvCaptureQueue::pick(const std::vector<PvEye>& eyes, const std::vector<int>& urgent, int budget,
                          std::vector<PvPick>& out) {
    out.clear();
    if (pending_ <= 0 || budget <= 0) return;
    std::vector<std::uint8_t> first(urgent.empty() ? 0 : slots_.size(), 0);
    for (int s : urgent)
        if (s >= 0 && std::size_t(s) < first.size()) first[std::size_t(s)] = 1;
    std::vector<std::tuple<int, std::uint64_t, float, int>> order;  // (tier, serial, distance, slot)
    order.reserve(std::size_t(pending_));
    for (std::size_t i = 0; i < slots_.size(); ++i) {
        const Slot& s = slots_[i];
        if (!s.used || s.left <= 0) continue;
        float distance = 1.0e30f;
        bool seen = false;
        for (const PvEye& e : eyes) {
            const Vec3 to = s.at - e.at;
            const float d = length(to);
            distance = std::min(distance, d);
            seen = seen || d <= kBeside || (d <= kNear && dot(to, e.forward) > 0.0f);
        }
        const int tier = s.serial == 0 ? (!first.empty() && first[i] ? 0 : 1) : seen ? 2 : s.near ? 3 : 4;
        order.emplace_back(tier, s.serial, distance, int(i));
    }
    const std::size_t n = std::min(order.size(), std::size_t(budget));
    std::partial_sort(order.begin(), order.begin() + std::ptrdiff_t(n), order.end());
    out.reserve(n);
    for (std::size_t i = 0; i < n; ++i)
        out.push_back(PvPick{std::get<3>(order[i]), std::get<1>(order[i]) == 0});
}

void PvCaptureQueue::done(int slot) {
    if (slot < 0 || std::size_t(slot) >= slots_.size()) return;
    Slot& s = slots_[std::size_t(slot)];
    if (!s.used) return;
    s.serial = ++serial_;
    if (s.left > 0 && --s.left == 0) {
        --pending_;
        s.near = false;
    }
}

void PvCauses::update(const std::map<std::string, PvCause>& now, PvChanges& out) {
    if (started_) {
        auto add = [&](const PvCause& c) {
            if (c.global)
                out.everywhere = true;
            else
                out.boxes.emplace_back(c.lo, c.hi);
        };
        for (const auto& [id, c] : now) {
            const auto was = last_.find(id);
            if (was == last_.end()) {
                add(c);
            } else if (was->second.hash != c.hash) {
                add(was->second);
                add(c);
            }
        }
        for (const auto& [id, c] : last_)
            if (now.find(id) == now.end()) add(c);
    }
    last_ = now;
    started_ = true;
}

void PvCauses::clear() {
    last_.clear();
    started_ = false;
}

}  // namespace fa::render
