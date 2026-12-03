#include <doctest.h>

#include "fa/core/date.h"
#include "fa/core/guarded_clock.h"

using namespace fa;

namespace {
constexpr std::int64_t kSec = 1000;
constexpr std::int64_t kMin = 60 * kSec;
constexpr std::int64_t kHour = 60 * kMin;
constexpr std::int64_t kDay = 24 * kHour;
// 2026-03-14T10:00:00Z
const std::int64_t kT0 = unix_ms_from_calendar_date(parse_calendar_date("2026-03-14T10:00:00").value());

ClockReading reading(std::int64_t wall, std::int64_t mono, const char* boot = "boot-a", int offset = 0) {
    ClockReading r;
    r.wallUtcMs = wall;
    r.monotonicMs = mono;
    r.bootId = boot;
    r.utcOffsetMinutes = offset;
    return r;
}
}  // namespace

TEST_CASE("guarded clock: the first read has nothing to compare with and says unknown; then the clocks agree") {
    ClockAnchor a;
    GuardedTime g = guard_clock(a, reading(kT0, 1000));
    CHECK(g.verdict == ClockVerdict::Unknown);
    CHECK(g.utcMs == kT0);
    g = guard_clock(a, reading(kT0 + 10 * kMin, 1000 + 10 * kMin));
    CHECK(g.verdict == ClockVerdict::Ok);
    CHECK(g.utcMs == kT0 + 10 * kMin);
    CHECK(std::string(clock_verdict_name(g.verdict)) == "ok");
}

TEST_CASE("guarded clock: a clock set back counts from the monotonic clock and never goes back; setting it right again "
          "is ok") {
    ClockAnchor a;
    guard_clock(a, reading(kT0, 0));
    // The player sets the clock back three days one hour later.
    GuardedTime g = guard_clock(a, reading(kT0 - 3 * kDay + kHour, kHour));
    CHECK(g.verdict == ClockVerdict::WentBack);
    CHECK(g.utcMs == kT0 + kHour);
    // Another hour passes with the clock still wrong: the time keeps moving.
    g = guard_clock(a, reading(kT0 - 3 * kDay + 2 * kHour, 2 * kHour));
    CHECK(g.verdict == ClockVerdict::WentBack);
    CHECK(g.utcMs == kT0 + 2 * kHour);
    // The clock is right again.
    g = guard_clock(a, reading(kT0 + 3 * kHour, 3 * kHour));
    CHECK(g.verdict == ClockVerdict::Ok);
    CHECK(g.utcMs == kT0 + 3 * kHour);
}

TEST_CASE("guarded clock: a forward jump does not count until the monotonic clock catches up") {
    ClockAnchor a;
    guard_clock(a, reading(kT0, 0));
    GuardedTime g = guard_clock(a, reading(kT0 + 2 * kDay + kHour, kHour));  // a day-two clock, one hour of real time
    CHECK(g.verdict == ClockVerdict::Jumped);
    CHECK(g.utcMs == kT0 + kHour);  // still today
    // Two real days later the wall clock is still two days ahead: the time is the real two days, not four.
    g = guard_clock(a, reading(kT0 + 4 * kDay, 2 * kDay));
    CHECK(g.verdict == ClockVerdict::Jumped);
    CHECK(g.utcMs == kT0 + 2 * kDay);
    // The player undoes it.
    g = guard_clock(a, reading(kT0 + 2 * kDay + kMin, 2 * kDay + kMin));
    CHECK(g.verdict == ClockVerdict::Ok);
}

TEST_CASE("guarded clock: NTP steps of seconds and minutes, drift and time zones are not tampering") {
    ClockAnchor a;
    guard_clock(a, reading(kT0, 0));
    // NTP moves the clock forward 40 seconds.
    GuardedTime g = guard_clock(a, reading(kT0 + kHour + 40 * kSec, kHour));
    CHECK(g.verdict == ClockVerdict::Ok);
    CHECK(g.utcMs == kT0 + kHour + 40 * kSec);
    // The clock is stepped back 2 minutes (and 10 seconds of real time pass): within the tolerance, accepted, but the
    // time does not go back.
    g = guard_clock(a, reading(kT0 + kHour + 40 * kSec - 2 * kMin, kHour + 10 * kSec));
    CHECK(g.verdict == ClockVerdict::Ok);
    CHECK(g.utcMs == kT0 + kHour + 40 * kSec);
    // A crystal that runs 0.05 % off is read once a day for a week (the monotonic clock is the slow one).
    ClockAnchor b;
    guard_clock(b, reading(kT0, 0));
    for (int day = 1; day <= 7; ++day) {
        const std::int64_t mono = day * kDay - day * kDay / 2000;
        g = guard_clock(b, reading(kT0 + day * kDay, mono));
        CHECK(g.verdict == ClockVerdict::Ok);
    }
    // A time zone change or daylight saving moves the local time, not the UTC instant the clock reads.
    ClockAnchor c;
    guard_clock(c, reading(kT0, 0, "boot-a", 60));
    g = guard_clock(c, reading(kT0 + kHour, kHour, "boot-a", 120));
    CHECK(g.verdict == ClockVerdict::Ok);
    const CalendarDate before = calendar_date_from_unix_ms(g.utcMs, 60);
    const CalendarDate after = calendar_date_from_unix_ms(g.utcMs, 120);
    CHECK(before.hour == 12);  // 10:00Z + 1 h = 11:00Z -> 12:00 at +01:00
    CHECK(after.hour == 13);
}

TEST_CASE("guarded clock: a jump of a few times the tolerance is caught however it is split into steps of one read") {
    ClockAnchor a;
    guard_clock(a, reading(kT0, 0));
    // An hour of real time between reads, the clock running twice as fast: after the first read the drift is an hour.
    GuardedTime g = guard_clock(a, reading(kT0 + 2 * kHour, kHour));
    CHECK(g.verdict == ClockVerdict::Jumped);
}

TEST_CASE("guarded clock: a clock pushed a few minutes at every read does not add up to a day") {
    // +4 minutes at every read, one second of real time apart: each step alone is inside the tolerance, the sum is not.
    ClockAnchor a;
    guard_clock(a, reading(kT0, 0));
    int jumpedAt = 0;
    GuardedTime g;
    for (int i = 1; i <= 10; ++i) {
        g = guard_clock(a, reading(kT0 + i * 4 * kMin + i * kSec, i * kSec));
        if (g.verdict == ClockVerdict::Jumped && jumpedAt == 0) jumpedAt = i;
    }
    CHECK(jumpedAt >= 1);
    CHECK(jumpedAt <= 3);
    CHECK(g.verdict == ClockVerdict::Jumped);
    CHECK(g.utcMs ==
          kT0 + 4 * kMin + kSec);  // only the first step, inside the tolerance, counted: a day was not gained
}

TEST_CASE("guarded clock: a clock pushed back at every read is caught and the date keeps moving") {
    ClockAnchor a;
    guard_clock(a, reading(kT0, 0));
    int wentBackAt = 0;
    GuardedTime g;
    GuardedTime previous;
    for (int i = 1; i <= 10; ++i) {
        g = guard_clock(a, reading(kT0 - i * 4 * kMin + i * kSec, i * kSec));
        if (g.verdict == ClockVerdict::WentBack && wentBackAt == 0) wentBackAt = i;
        CHECK(g.utcMs >= previous.utcMs);  // never back
        previous = g;
    }
    CHECK(wentBackAt >= 1);
    CHECK(wentBackAt <= 3);
    CHECK(g.verdict == ClockVerdict::WentBack);
    CHECK(g.utcMs == kT0 + 10 * kSec);  // it did not freeze: it is where the monotonic clock puts it
}

TEST_CASE("guarded clock: a drift of a few seconds an hour over a day is ok at every read") {
    ClockAnchor a;
    guard_clock(a, reading(kT0, 0));
    for (int h = 1; h <= 24; ++h) {
        const GuardedTime g = guard_clock(a, reading(kT0 + h * kHour + h * 5 * kSec, h * kHour));
        CHECK(g.verdict == ClockVerdict::Ok);
    }
}

TEST_CASE("guarded clock: the proportional part of the tolerance stops at 30 minutes") {
    constexpr std::int64_t kUptime = 60 * kDay;
    ClockAnchor a;
    guard_clock(a, reading(kT0, 0));
    // A crystal 50 ppm off for 60 days is 4 minutes and a bit: ok.
    GuardedTime g = guard_clock(a, reading(kT0 + kUptime + kUptime / 20000, kUptime));
    CHECK(g.verdict == ClockVerdict::Ok);
    // The same uptime and a clock pushed two hours forward: with 0.2 % uncapped (2 hours 53 minutes) it would pass.
    ClockAnchor b;
    guard_clock(b, reading(kT0, 0));
    g = guard_clock(b, reading(kT0 + kUptime + 2 * kHour, kUptime));
    CHECK(g.verdict == ClockVerdict::Jumped);
    CHECK(g.utcMs == kT0 + kUptime);
}

TEST_CASE("guarded clock: a process session id stands in for a boot id: checks work within a run, a new run is another "
          "boot") {
    ClockAnchor a;
    guard_clock(a, reading(kT0, 5000, "process-1111"));
    // Within the run: a clock set forward two hours is seen.
    GuardedTime g = guard_clock(a, reading(kT0 + 2 * kHour + kMin, 5000 + kMin, "process-1111"));
    CHECK(g.verdict == ClockVerdict::Jumped);
    // A new run (another id, even with a monotonic clock that kept going): only "not before the last time seen".
    g = guard_clock(a, reading(kT0 + 3 * kHour, 5000 + 2 * kMin, "process-2222"));
    CHECK(g.verdict == ClockVerdict::Unknown);
    // No id at all (the web): every read is another boot, so the verdict is never ok and a forward step passes.
    ClockAnchor w;
    guard_clock(w, reading(kT0, 5000, ""));
    g = guard_clock(w, reading(kT0 + kMin, 5000 + kMin, ""));
    CHECK(g.verdict == ClockVerdict::Unknown);
    g = guard_clock(w, reading(kT0 + 5 * kHour, 5000 + 2 * kMin, ""));
    CHECK(g.verdict == ClockVerdict::Unknown);
    CHECK(g.utcMs == kT0 + 5 * kHour);
    g = guard_clock(w, reading(kT0, 5000 + 3 * kMin, ""));  // set back: still caught by lastSeen
    CHECK(g.verdict == ClockVerdict::WentBack);
    CHECK(g.utcMs == kT0 + 5 * kHour);
}

TEST_CASE("guarded clock: a new boot only checks that the time is not before the last time seen") {
    ClockAnchor a;
    guard_clock(a, reading(kT0, 0, "boot-a"));
    guard_clock(a, reading(kT0 + kHour, kHour, "boot-a"));
    // The device restarted: the monotonic clock starts over, the wall clock moved on.
    GuardedTime g = guard_clock(a, reading(kT0 + kDay, 5 * kSec, "boot-b"));
    CHECK(g.verdict == ClockVerdict::Unknown);
    CHECK(g.utcMs == kT0 + kDay);
    // The next restart finds the clock set back before the last time seen.
    g = guard_clock(a, reading(kT0 - kDay, 5 * kSec, "boot-c"));
    CHECK(g.verdict == ClockVerdict::WentBack);
    CHECK(g.utcMs == kT0 + kDay);  // never back
    // The time then moves on with the monotonic clock from there, while the wall clock stays wrong.
    g = guard_clock(a, reading(kT0 - kDay + kHour, 5 * kSec + kHour, "boot-c"));
    CHECK(g.verdict == ClockVerdict::WentBack);
    CHECK(g.utcMs == kT0 + kDay + kHour);
}

TEST_CASE("guarded clock: no boot id, or a monotonic clock that went back, is another boot every time") {
    ClockAnchor a;
    guard_clock(a, reading(kT0, 0, ""));
    GuardedTime g = guard_clock(a, reading(kT0 + 5 * kDay, kHour, ""));  // would be a jump with a boot id
    CHECK(g.verdict == ClockVerdict::Unknown);
    ClockAnchor b;
    guard_clock(b, reading(kT0, 10 * kHour, "boot-a"));
    g = guard_clock(b, reading(kT0 + kDay, kHour, "boot-a"));  // the same id, but the clock restarted
    CHECK(g.verdict == ClockVerdict::Unknown);
}

TEST_CASE(
    "guarded clock: the anchor survives a restart of the game through its JSON, so the last run's time is checked") {
    ClockAnchor a;
    guard_clock(a, reading(kT0, 100 * kSec));
    const Json saved = clock_anchor_to_json(a);
    ClockAnchor restarted = clock_anchor_from_json(Json::parse(saved.dump()));
    REQUIRE(restarted.valid);
    // Same boot: the clock was set back a day while the game was closed.
    GuardedTime g = guard_clock(restarted, reading(kT0 - kDay + 2 * kHour, 100 * kSec + 2 * kHour));
    CHECK(g.verdict == ClockVerdict::WentBack);
    CHECK(g.utcMs == kT0 + 2 * kHour);
    // A game started again in the same boot with the clock right is ok.
    ClockAnchor again = clock_anchor_from_json(saved);
    g = guard_clock(again, reading(kT0 + 2 * kHour, 100 * kSec + 2 * kHour));
    CHECK(g.verdict == ClockVerdict::Ok);
}

TEST_CASE("guarded clock: an anchor file that is not what to_json wrote is a first run") {
    CHECK_FALSE(clock_anchor_from_json(Json::parse("[]")).valid);
    CHECK_FALSE(clock_anchor_from_json(Json::parse("{}")).valid);
    CHECK_FALSE(
        clock_anchor_from_json(Json::parse(R"({"v":2,"bootId":"a","monotonicMs":1,"utcMs":1,"lastSeenUtcMs":1})"))
            .valid);
    CHECK_FALSE(
        clock_anchor_from_json(Json::parse(R"({"v":1,"bootId":"a","monotonicMs":-1,"utcMs":1,"lastSeenUtcMs":1})"))
            .valid);
    CHECK_FALSE(
        clock_anchor_from_json(Json::parse(R"({"v":1,"bootId":"a","monotonicMs":1.5,"utcMs":1,"lastSeenUtcMs":1})"))
            .valid);
    CHECK_FALSE(
        clock_anchor_from_json(Json::parse(R"({"v":1,"bootId":"a","monotonicMs":1,"utcMs":9e30,"lastSeenUtcMs":1})"))
            .valid);
    CHECK_FALSE(
        clock_anchor_from_json(Json::parse(R"({"v":1,"bootId":7,"monotonicMs":1,"utcMs":1,"lastSeenUtcMs":1})")).valid);
    CHECK(clock_anchor_from_json(Json::parse(R"({"v":1,"bootId":"a","monotonicMs":1,"utcMs":1,"lastSeenUtcMs":1})"))
              .valid);
}

TEST_CASE("guarded clock: a damaged anchor file never throws, whatever the type of a field") {
    const char* bad[] = {R"({"v":"1","bootId":"a","monotonicMs":1,"utcMs":1,"lastSeenUtcMs":1})",
                         R"({"v":null,"bootId":"a","monotonicMs":1,"utcMs":1,"lastSeenUtcMs":1})",
                         R"({"v":[1],"bootId":"a","monotonicMs":1,"utcMs":1,"lastSeenUtcMs":1})",
                         R"({"v":1.0,"bootId":"a","monotonicMs":1,"utcMs":1,"lastSeenUtcMs":1})",
                         R"({"v":{},"bootId":"a","monotonicMs":1,"utcMs":1,"lastSeenUtcMs":1})",
                         R"({"bootId":"a","monotonicMs":1,"utcMs":1,"lastSeenUtcMs":1})",
                         R"({"v":1,"bootId":null,"monotonicMs":1,"utcMs":1,"lastSeenUtcMs":1})",
                         R"({"v":1,"bootId":"a","monotonicMs":"1","utcMs":1,"lastSeenUtcMs":1})",
                         R"({"v":1,"bootId":"a","monotonicMs":1,"utcMs":null,"lastSeenUtcMs":1})",
                         R"({"v":1,"bootId":"a","monotonicMs":1,"utcMs":1,"lastSeenUtcMs":[]})",
                         R"({"v":1,"bootId":"a","monotonicMs":1,"utcMs":1,"lastSeenUtcMs":18446744073709551615})",
                         R"("text")",
                         R"(null)",
                         R"(7)"};
    for (const char* text : bad) {
        const Json j = Json::parse(text);
        CHECK_NOTHROW(clock_anchor_from_json(j));
        CHECK_FALSE(clock_anchor_from_json(j).valid);
    }
}

TEST_CASE("date: instants and local dates convert both ways, also before 1970 and across the date line") {
    const CalendarDate d = calendar_date_from_unix_ms(kT0, -300);  // 10:00Z at UTC-05:00
    CHECK(d.iso_datetime() == "2026-03-14T05:00:00");
    CHECK(d.utcOffsetMinutes == -300);
    CHECK(unix_ms_from_calendar_date(d) == kT0);
    const CalendarDate e = calendar_date_from_unix_ms(-1, 0);  // 1969-12-31T23:59:59.999
    CHECK(e.iso_datetime() == "1969-12-31T23:59:59");
    const CalendarDate f = calendar_date_from_unix_ms(kT0 + 15 * kHour, 840);  // UTC+14: the next day
    CHECK(f.iso() == "2026-03-15");
    CHECK(unix_ms_from_calendar_date(f) == kT0 + 15 * kHour);
}
