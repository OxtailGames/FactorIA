#include "script_inbox.h"

#include <algorithm>

namespace fa {

namespace {
// What a value takes, near enough for a cap.
std::size_t cost_of(const Json& v) {
    std::size_t n = 32;
    if (v.is_string())
        n += v.get_ref<const std::string&>().size();
    else if (v.is_binary())
        n += v.get_binary().size();
    else if (v.is_array())
        for (const Json& item : v) n += cost_of(item);
    else if (v.is_object())
        for (auto it = v.begin(); it != v.end(); ++it) n += it.key().size() + cost_of(it.value());
    return n;
}
std::size_t cost_of(const InboxDelivery& d) {
    std::size_t n = 64 + cost_of(d.data);
    for (const auto& [id, e] : d.socket)
        n += sizeof(WebSocketEvent) + e.data.size() + e.subprotocol.size() + e.error.size() + e.hint.size() +
             e.reason.size();
    return n;
}
constexpr std::size_t kCallCost = 96;
}  // namespace

void ScriptInbox::clear() {
    const std::size_t maxBytes = maxBytes_, maxEntries = maxEntries_;
    *this = ScriptInbox();
    set_limits(maxBytes, maxEntries);
}

void ScriptInbox::set_limits(std::size_t bytes, std::size_t entries) {
    maxBytes_ = bytes;
    maxEntries_ = entries;
    enforce_limits();
}

std::vector<std::uint64_t> ScriptInbox::begin_step() {
    ++step_;
    ordinal_ = 0;
    std::vector<std::uint64_t> abandoned;
    if (step_ > present_) {
        present_ = step_;
        if (replaying_) {
            replaying_ = false;
            for (const Call& c : calls_)
                if (c.request && c.used != pass_ && !before_mark(c)) abandoned.push_back(c.request);
        }
    }
    return abandoned;
}

void ScriptInbox::push(InboxDelivery delivery) {
    const std::size_t cost = cost_of(delivery);
    deliveries_.push_back({present_, cost, std::move(delivery)});
    bytes_ += cost;
    enforce_limits();
}

bool ScriptInbox::take_due(InboxDelivery& out) {
    const std::uint64_t end = firstDelivery_ + deliveries_.size();
    if (cursor_ >= end) return false;
    const Delivery& d = deliveries_[static_cast<std::size_t>(cursor_ - firstDelivery_)];
    if (d.step > step_) return false;
    out = d.what;
    ++cursor_;
    return true;
}

const std::string* ScriptInbox::replayed_call(std::uint64_t key) {
    if (!replaying_) return nullptr;
    const auto found = byKey_.find(key);
    if (found == byKey_.end()) return nullptr;
    for (const std::uint64_t seq : found->second) {
        Call& c = calls_[static_cast<std::size_t>(seq - firstCall_)];
        if (c.used == pass_ || c.step != step_ || before_mark(c)) continue;
        c.used = pass_;
        c.ordinal = ordinal_++;
        return &c.result;
    }
    return nullptr;
}

void ScriptInbox::record_call(std::uint64_t key, std::string result, std::uint64_t request) {
    const std::uint64_t seq = firstCall_ + calls_.size();
    bytes_ += kCallCost + result.size();
    calls_.push_back({step_, ordinal_++, key, request, pass_, std::move(result)});
    byKey_[key].push_back(seq);
    if (request) byRequest_[request] = seq;
    enforce_limits();
}

void ScriptInbox::observe(std::uint64_t key, std::string result) {
    // Whatever was seen from here on belongs to a time that was left.
    while (!observations_.empty() &&
           (observations_.back().step > step_ ||
            (observations_.back().step == step_ && observations_.back().ordinal >= ordinal_))) {
        observedBytes_ -= observations_.back().result.size();
        observations_.pop_back();
    }
    observedBytes_ += result.size();
    observations_.push_back({step_, ordinal_++, key, std::move(result)});
    while (observations_.size() > kMaxObserved || observedBytes_ > kMaxObservedBytes) {
        observedBytes_ -= observations_.front().result.size();
        observations_.pop_front();
    }
}

const std::string* ScriptInbox::observed(std::uint64_t key) {
    auto at = std::lower_bound(observations_.begin(), observations_.end(), std::pair{step_, ordinal_},
                               [](const Observation& o, const std::pair<std::uint64_t, std::uint64_t>& from) {
                                   return o.step < from.first || (o.step == from.first && o.ordinal < from.second);
                               });
    for (; at != observations_.end() && at->step == step_; ++at) {
        if (at->key != key) continue;
        ordinal_ = at->ordinal + 1;
        return &at->result;
    }
    ++ordinal_;
    return nullptr;
}

bool ScriptInbox::abandoned_request(std::uint64_t request) const {
    if (pass_ == 0) return false;
    const auto found = byRequest_.find(request);
    if (found == byRequest_.end()) return false;
    const Call& c = calls_[static_cast<std::size_t>(found->second - firstCall_)];
    return c.used != pass_ && !before_mark(c);
}

bool ScriptInbox::can_rewind(const Mark& mark) const {
    if (mark.delivery < lostDelivery_) return false;
    return !lostCalls_ || lostStep_ < mark.step || (lostStep_ == mark.step && lostOrdinal_ < mark.ordinal);
}

void ScriptInbox::rewind(const Mark& mark) {
    present_ = std::max(present_, step_);
    step_ = mark.step;
    ordinal_ = mark.ordinal;
    cursor_ = mark.delivery;
    mark_ = mark;
    ++pass_;
    replaying_ = true;
}

void ScriptInbox::drop_delivery() {
    bytes_ -= deliveries_.front().cost;
    deliveries_.pop_front();
    lostDelivery_ = ++firstDelivery_;
}

void ScriptInbox::drop_call() {
    const Call& c = calls_.front();
    bytes_ -= kCallCost + c.result.size();
    if (!lostCalls_ || c.step > lostStep_ || (c.step == lostStep_ && c.ordinal > lostOrdinal_)) {
        lostStep_ = c.step;
        lostOrdinal_ = c.ordinal;
        lostCalls_ = true;
    }
    if (auto found = byKey_.find(c.key); found != byKey_.end()) {
        found->second.pop_front();
        if (found->second.empty()) byKey_.erase(found);
    }
    if (auto found = byRequest_.find(c.request); found != byRequest_.end() && found->second == firstCall_)
        byRequest_.erase(found);
    calls_.pop_front();
    ++firstCall_;
}

// Drops the oldest first. A delivery still to be handed over stays: without it a promise would never settle.
void ScriptInbox::enforce_limits() {
    while (bytes_ > maxBytes_ || deliveries_.size() > maxEntries_ || calls_.size() > maxEntries_) {
        const bool delivery = !deliveries_.empty() && firstDelivery_ < cursor_;
        const bool call = !calls_.empty();
        if (delivery && (!call || deliveries_.size() > maxEntries_ || deliveries_.front().step <= calls_.front().step))
            drop_delivery();
        else if (call)
            drop_call();
        else
            return;
    }
}

void ScriptInbox::forget_before(const Mark& mark) {
    while (!observations_.empty()) {
        const Observation& o = observations_.front();
        if (!(o.step < mark.step || (o.step == mark.step && o.ordinal < mark.ordinal))) break;
        observedBytes_ -= o.result.size();
        observations_.pop_front();
    }
    while (!deliveries_.empty() && firstDelivery_ < std::min(mark.delivery, cursor_)) drop_delivery();
    while (!calls_.empty()) {
        const Call& c = calls_.front();
        if (!(c.step < mark.step || (c.step == mark.step && c.ordinal < mark.ordinal))) break;
        drop_call();
    }
}

}  // namespace fa
