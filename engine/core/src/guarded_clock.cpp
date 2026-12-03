#include "fa/core/guarded_clock.h"

#include <algorithm>

namespace fa {

namespace {
constexpr std::int64_t kMaxMs = 4'000'000'000'000'000LL;  // ~126000 years: a bound that keeps every sum below in range

std::int64_t abs64(std::int64_t v) { return v < 0 ? -v : v; }
}  // namespace

const char* clock_verdict_name(ClockVerdict v) {
    switch (v) {
        case ClockVerdict::Ok: return "ok";
        case ClockVerdict::Unknown: return "unknown";
        case ClockVerdict::WentBack: return "wentBack";
        case ClockVerdict::Jumped: return "jumped";
    }
    return "unknown";
}

GuardedTime guard_clock(ClockAnchor& a, const ClockReading& now, std::int64_t toleranceMs) {
    const std::int64_t wall = std::clamp<std::int64_t>(now.wallUtcMs, -kMaxMs, kMaxMs);
    const std::int64_t mono = std::clamp<std::int64_t>(now.monotonicMs, 0, kMaxMs);
    auto reanchor = [&](std::int64_t utcMs) {
        a.valid = true;
        a.bootId = now.bootId;
        a.monotonicMs = mono;
        a.utcMs = utcMs;
        a.lastSeenUtcMs = std::max(a.lastSeenUtcMs, utcMs);
    };
    if (!a.valid) {
        a = ClockAnchor{};
        reanchor(wall);
        return {wall, ClockVerdict::Unknown};
    }
    const bool sameBoot = !now.bootId.empty() && now.bootId == a.bootId && mono >= a.monotonicMs;
    if (sameBoot) {
        const std::int64_t elapsed = mono - a.monotonicMs;
        const std::int64_t expected = a.utcMs + elapsed;
        const std::int64_t drift = wall - expected;
        const std::int64_t tolerance =
            toleranceMs + std::min(elapsed / 500, kClockProportionalCapMs);  // + 0.2 %, at most 30 minutes
        if (abs64(drift) <= tolerance) {
            // The anchor stays where the boot (or the last Unknown read) put it: the tolerance is for the whole time
            // since the anchor, not for each read, so a clock moved a few minutes at every read cannot add up to a
            // day.
            const std::int64_t t = std::max(wall, a.lastSeenUtcMs);
            a.lastSeenUtcMs = t;
            return {t, ClockVerdict::Ok};
        }
        const std::int64_t t = std::max(expected, a.lastSeenUtcMs);
        a.lastSeenUtcMs = t;
        return {t, drift < 0 ? ClockVerdict::WentBack : ClockVerdict::Jumped};
    }
    if (wall >= a.lastSeenUtcMs) {
        a = ClockAnchor{};
        reanchor(wall);
        return {wall, ClockVerdict::Unknown};
    }
    const std::int64_t t = a.lastSeenUtcMs;
    reanchor(t);
    return {t, ClockVerdict::WentBack};
}

Json clock_anchor_to_json(const ClockAnchor& a) {
    return Json::object({{"v", 1},
                         {"bootId", a.bootId},
                         {"monotonicMs", a.monotonicMs},
                         {"utcMs", a.utcMs},
                         {"lastSeenUtcMs", a.lastSeenUtcMs}});
}

ClockAnchor clock_anchor_from_json(const Json& j) {
    ClockAnchor a;
    if (!j.is_object()) return a;
    // The file is the player's to edit: every field is found and type-checked, never read with an accessor that throws.
    auto version = j.find("v");
    if (version == j.end() || !version->is_number_integer() || version->get<std::int64_t>() != 1) return a;
    auto number = [&](const char* key, std::int64_t lo, std::int64_t& out) {
        auto it = j.find(key);
        if (it == j.end() || !it->is_number_integer()) return false;
        if (it->is_number_unsigned() && it->get<std::uint64_t>() > std::uint64_t(kMaxMs)) return false;
        const std::int64_t v = it->get<std::int64_t>();
        if (v < lo || v > kMaxMs) return false;
        out = v;
        return true;
    };
    ClockAnchor b;
    auto id = j.find("bootId");
    if (id == j.end() || !id->is_string()) return a;
    b.bootId = id->get<std::string>();
    if (b.bootId.size() > 128) return a;
    if (!number("monotonicMs", 0, b.monotonicMs) || !number("utcMs", -kMaxMs, b.utcMs) ||
        !number("lastSeenUtcMs", -kMaxMs, b.lastSeenUtcMs))
        return a;
    b.valid = true;
    return b;
}

}  // namespace fa
