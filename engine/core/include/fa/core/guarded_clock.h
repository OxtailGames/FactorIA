// The guarded clock: the device's wall clock checked against the device's monotonic clock, so a game can notice that the player
// set the clock back or forward (`game.today({ source: "guarded" })`, docs/scripting/SCRIPTING_RENDER_SERVICES.md "The date").
//
// Nothing here reads a clock: the caller passes a ClockReading (fa/platform/boot_clock.h makes the real one), so every rule can be
// tested with invented clocks. The rule, in one place:
//
//   anchor    The time the clock was last trusted from scratch: the boot it happened in, the monotonic clock then and the trusted time
//             (UTC ms) then, plus `lastSeenUtcMs`, the latest time ever handed out. A game keeps it in its save folder, so it survives
//             restarts and the comparison also covers the time between two runs of the same boot. The anchor is set only by a first
//             run, a new boot (Unknown) and a clock found before the last time seen at a new boot (WentBack): never by a read that
//             agrees with it.
//   same boot (the boot id is known and equal, the monotonic clock did not go back)
//             elapsed = monotonic now - anchor monotonic; expected = anchor time + elapsed; drift = wall - expected, the TOTAL
//             deviation since the anchor, not since the last read.
//             |drift| <= tolerance:  Ok. The time is the wall clock (never before lastSeen). A step of an NTP correction, a few
//                                    minutes of drift, a time zone change and daylight saving (the wall clock is read in UTC) land
//                                    here. The anchor does not move: a clock pushed a few minutes at every read adds up and leaves
//                                    the tolerance by its second or third step.
//             drift < -tolerance:    WentBack. The time is `expected` (never before lastSeen): it keeps moving with the monotonic
//                                    clock from the anchor.
//             drift >  tolerance:    Jumped. The same: the date does not follow the jump. It stays behind the wall
//                                    clock by the jump (expected and wall advance together) until the wall clock is
//                                    corrected or the device restarts.
//             The anchor stays in both, so the verdict stays until the wall clock agrees with `expected` again (or the
//             device restarts).
//   another boot (or no boot id, or the monotonic clock went back): only "not before the last time seen" can be checked.
//             wall >= lastSeen:      Unknown. The time is the wall clock and it becomes the anchor.
//             wall <  lastSeen:      WentBack. The time is lastSeen (it never goes back) and it becomes the anchor, so
//                                    the time moves on with the monotonic clock from there.
//   no anchor (first run, deleted save): Unknown, the wall clock.
//
// tolerance = kClockToleranceMs + min(0.2 % of `elapsed`, kClockProportionalCapMs): two clocks that both run fine
// disagree by a little more the longer they run apart (a crystal without network time is off by tens of ppm: minutes
// in two months), and a game that reads the clock once a day must not call that a jump; the proportional part stops
// at 30 minutes so that a long uptime does not let hours through. The anchor is saved, so a game that starts again in
// the same boot (same boot id) meets the same verdict.
//
// What it cannot do: tell a player who sets the clock forward and then restarts the device (nothing shows the jump on
// the next boot; that needs a time the device does not own: the validator source), see a clock that was wrong when the
// boot began and was later corrected (the correction is a Jumped or WentBack until the next boot), or see anything
// after the save folder's clock.json is edited or deleted (no more than a reboot with the clock set forward).
#pragma once

#include <cstdint>
#include <string>

#include "fa/core/json.h"

namespace fa {

// What the device's clocks said at one moment.
struct ClockReading {
    std::int64_t wallUtcMs = 0;  // the wall clock: milliseconds since 1970-01-01 UTC (what the player can set)
    std::int64_t monotonicMs =
        0;               // the time since the device started, counting the time it slept; never set by the player
    std::string bootId;  // names this start of the device ("" = the platform cannot tell: another boot every time)
    int utcOffsetMinutes = 0;  // the time zone, to show the time as a local date; not used by the check
};

enum class ClockVerdict {
    Ok,  // the wall clock agrees with the monotonic clock since the last check
    Unknown,  // a new boot or a first run: there is nothing to compare with, only "not before the last time seen" was checked
    WentBack,  // the wall clock moved back (against the monotonic clock, or before the last time seen)
    Jumped     // the wall clock moved forward by much more than the monotonic clock
};
const char* clock_verdict_name(ClockVerdict v);  // "ok", "unknown", "wentBack", "jumped"

struct ClockAnchor {
    bool valid = false;
    std::string bootId;
    std::int64_t monotonicMs = 0;
    std::int64_t utcMs = 0;  // the trusted time at monotonicMs
    std::int64_t lastSeenUtcMs = 0;
};

// The fixed part of the tolerance: 5 minutes, plus 0.2 % of the time since the anchor (that part at most 30 minutes).
inline constexpr std::int64_t kClockToleranceMs = 5 * 60 * 1000;
inline constexpr std::int64_t kClockProportionalCapMs = 30 * 60 * 1000;

struct GuardedTime {
    std::int64_t utcMs = 0;  // the time to use, never before an earlier answer
    ClockVerdict verdict = ClockVerdict::Unknown;
};

// The rule above. Updates `anchor` (the caller decides when to save it). `toleranceMs` is the fixed part of the tolerance.
GuardedTime guard_clock(ClockAnchor& anchor, const ClockReading& now, std::int64_t toleranceMs = kClockToleranceMs);

// The anchor as the save folder keeps it: {"v":1,"bootId","monotonicMs","utcMs","lastSeenUtcMs"}. from_json accepts only what to_json
// wrote (an object whose numbers are whole and in range); anything else leaves `anchor` invalid, so a damaged file is a first run.
Json clock_anchor_to_json(const ClockAnchor& anchor);
ClockAnchor clock_anchor_from_json(const Json& j);

}  // namespace fa
