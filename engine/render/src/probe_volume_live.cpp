#include "probe_volume_live.h"

#include <algorithm>
#include <cmath>
#include <cstddef>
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
    pending_ = fresh_ = 0;
    turn_ = 0;
}

void PvCaptureQueue::put(int slot, Vec3 at, int settle) {
    if (slot < 0 || std::size_t(slot) >= slots_.size()) return;
    Slot& s = slots_[std::size_t(slot)];
    if (s.used && s.left > 0) --pending_;
    if (s.used && s.serial == 0) --fresh_;
    ++fresh_;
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
    if (s.used && s.serial == 0) --fresh_;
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
        s.nearChange = s.nearChange || (s.at.x >= lo.x && s.at.x <= hi.x && s.at.y >= lo.y && s.at.y <= hi.y &&
                                        s.at.z >= lo.z && s.at.z <= hi.z);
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
        const int tier = s.serial == 0 ? (!first.empty() && first[i] ? 0 : 1) : seen ? 2 : s.nearChange ? 3 : 4;
        order.emplace_back(tier, s.serial, distance, int(i));
    }
    const std::size_t n = std::min(order.size(), std::size_t(budget));
    const int share = budget >= 4 ? budget / 4 : ++turn_ % 4u == 0 ? 1 : 0;
    std::ptrdiff_t oldest = 0;  // the picks at the front that went to whoever has waited longest
    if (order.size() > n) {
        oldest = share;
        std::partial_sort(order.begin(), order.begin() + oldest, order.end(), [](const auto& a, const auto& b) {
            return std::tie(std::get<1>(a), std::get<3>(a)) < std::tie(std::get<1>(b), std::get<3>(b));
        });
    }
    std::partial_sort(order.begin() + oldest, order.begin() + std::ptrdiff_t(n), order.end());
    out.reserve(n);
    for (std::size_t i = 0; i < n; ++i) {
        const int slot = std::get<3>(order[i]);
        out.push_back(PvPick{slot, std::get<1>(order[i]) == 0 || slots_[std::size_t(slot)].left == 1});
    }
}

void PvCaptureQueue::done(int slot) {
    if (slot < 0 || std::size_t(slot) >= slots_.size()) return;
    Slot& s = slots_[std::size_t(slot)];
    if (!s.used) return;
    if (s.serial == 0) --fresh_;
    s.serial = ++serial_;
    if (s.left > 0 && --s.left == 0) {
        --pending_;
        s.nearChange = false;
    }
}

void PvCauses::update(List& now, PvChanges& out) {
    std::sort(now.begin(), now.end(), [](const auto& a, const auto& b) { return a.first < b.first; });
    if (started_) {
        auto add = [&](const PvCause& c) {
            if (c.global)
                out.everywhere = true;
            else
                out.boxes.emplace_back(c.lo, c.hi);
        };
        std::size_t i = 0, j = 0;
        while (i < now.size() || j < last_.size()) {
            if (j == last_.size() || (i < now.size() && now[i].first < last_[j].first)) {
                add(now[i++].second);
            } else if (i == now.size() || last_[j].first < now[i].first) {
                add(last_[j++].second);
            } else {
                if (now[i].second.hash != last_[j].second.hash) {
                    add(last_[j].second);
                    add(now[i].second);
                }
                ++i;
                ++j;
            }
        }
    }
    last_.swap(now);
    started_ = true;
}

void PvCauses::clear() {
    last_.clear();
    started_ = false;
}

}  // namespace fa::render
