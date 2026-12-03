// game.today() / game.setDate and the app lifecycle events (suspend, resume, focus, blur, pauseOnSuspend).
#include <doctest.h>

#include "test_host.h"

using namespace fa;
using namespace fa::test;

TEST_CASE("date: game.today() defaults to the fixed date, game.setDate seeds a daily run and resets per test") {
    TestHost h("calendar_date", Json::object());
    h.file("tests/date.test.js", R"(
import { test, expect, game } from "factoria:test";
import { game as g } from "factoria";

function dailySeed(iso) {
  let s = 0;
  for (const c of iso) s = (s * 31 + c.charCodeAt(0)) >>> 0;
  return s;
}

test("fixed default", () => {
  const t = g.today();
  expect(t.iso).toBe("2026-01-01");
  expect(t.year).toBe(2026);
  expect(t.month).toBe(1);
  expect(t.day).toBe(1);
  expect(t.weekday).toBe(4);
  expect(t.utcOffsetMinutes).toBe(0);
  expect(t.hour).toBe(0);
  expect(t.minute).toBe(0);
  expect(t.second).toBe(0);
  expect(t.utc.iso).toBe("2026-01-01");
});

test("the time of day and the UTC date", () => {
  game.setDate("2026-03-14T23:59:30", { utcOffsetMinutes: -300 });
  const t = g.today();
  expect(t.iso).toBe("2026-03-14");
  expect(t.hour).toBe(23);
  expect(t.minute).toBe(59);
  expect(t.second).toBe(30);
  expect(t.utcOffsetMinutes).toBe(-300);
  expect(t.utc.iso).toBe("2026-03-15");  // 04:59:30 UTC
  expect(t.utc.day).toBe(15);
  game.setDate("2026-03-14T00:10", { utcOffsetMinutes: 60 });
  expect(g.today().utc.iso).toBe("2026-03-13");
  expect(() => game.setDate("2026-03-14T24:00")).toThrow("not a real time");
  expect(() => game.setDate("2026-03-14T9:00")).toThrow("HH:MM");
});

test("dayChanged fires once when the clock crosses midnight", () => {
  const seen = [];
  game.setDate("2026-03-14T23:59:50");
  g.on("dayChanged", (t) => seen.push(t.iso));
  game.setDate("2026-03-14T23:59:58");
  expect(seen.length).toBe(0);
  game.setDate("2026-03-14T23:59:59");
  game.setDate("2026-03-15T00:00:01");
  expect(seen.join(",")).toBe("2026-03-15");
  expect(g.today().second).toBe(1);
  game.setDate("2026-03-15T00:00:09");
  expect(seen.length).toBe(1);
  game.setDate("2026-03-15T00:00:10", { utcOffsetMinutes: 120 });  // a time zone change is not a new day
  expect(seen.length).toBe(1);
});

test("setDate drives the daily seed", () => {
  game.setDate("2026-03-14");
  const a = dailySeed(g.today().iso);
  expect(g.today().weekday).toBe(6);
  game.setDate("2026-03-15");
  const b = dailySeed(g.today().iso);
  expect(a === b).toBe(false);
  game.setDate("2026-03-14");
  expect(dailySeed(g.today().iso)).toBe(a);
});

test("date resets between tests", () => {
  expect(g.today().iso).toBe("2026-01-01");
});

test("impossible dates teach", () => {
  expect(() => game.setDate("2026-02-29")).toThrow("not a real date");
  expect(() => game.setDate("tomorrow")).toThrow("YYYY-MM-DD");
  game.setDate("2028-02-29");
  expect(g.today().iso).toBe("2028-02-29");
});
)");
    REQUIRE(h.start());
    TestReport rep = h.scripts.run_tests({"tests/date.test.js"});
    MESSAGE(rep.summary());
    CHECK(rep.ok());
    CHECK(rep.passed == 6);
}

TEST_CASE("lifecycle: suspend/resume/focus/blur events, a pause menu opened by suspend, pauseOnSuspend") {
    TestHost h("lifecycle", Json::object());
    h.file("tests/life.test.js", R"(
import { test, expect, game } from "factoria:test";
import { game as g, time } from "factoria";

test("events fire and game.focused follows", () => {
  const seen = [];
  g.on("suspend", () => seen.push("suspend"));
  g.on("resume", () => seen.push("resume"));
  g.on("blur", () => seen.push("blur"));
  g.on("focus", () => seen.push("focus"));
  expect(g.focused).toBe(true);
  game.blur();
  expect(g.focused).toBe(false);
  game.focus();
  expect(g.focused).toBe(true);
  game.suspend();
  game.resume();
  expect(seen.join(",")).toBe("blur,focus,suspend,resume");
});

test("suspend freezes the game and resume restores it", () => {
  expect(g.paused).toBe(false);
  game.suspend();
  expect(time.scale).toBe(0);
  game.resume();
  expect(time.scale).toBe(1);
});

test("a handler can open its own pause menu, which outlives resume", () => {
  let menu = false;
  g.on("suspend", () => { menu = true; g.paused = true; });
  game.suspend();
  game.resume();
  expect(menu).toBe(true);
  expect(g.paused).toBe(true);
  g.paused = false;
});

test("unknown event names are rejected with a suggestion", () => {
  expect(() => g.on("suspnd", () => {})).toThrow("did you mean");
});
)");
    REQUIRE(h.start());
    TestReport rep = h.scripts.run_tests({"tests/life.test.js"});
    MESSAGE(rep.summary());
    CHECK(rep.ok());
    CHECK(rep.passed == 4);
}

TEST_CASE("lifecycle: pauseOnSuspend false keeps the game running") {
    TestHost h("lifecycle_off", Json::object({{"pauseOnSuspend", false}}));
    h.file("tests/life.test.js", R"(
import { test, expect, game } from "factoria:test";
import { time } from "factoria";

test("no freeze", () => {
  game.suspend();
  expect(time.scale).toBe(1);
  game.resume();
  expect(time.scale).toBe(1);
});
)");
    REQUIRE(h.start());
    TestReport rep = h.scripts.run_tests({"tests/life.test.js"});
    MESSAGE(rep.summary());
    CHECK(rep.ok());
    CHECK(rep.passed == 1);
}

// ---- game.today({ source }): the guarded and validator clocks (docs/scripting/SCRIPTING_RENDER_SERVICES.md, "The date") ---------------

TEST_CASE("clock sources: without a live clock every source answers the test's date and tests keep their fixed date") {
    TestHost h("clock_fixed", Json::object());
    h.file("tests/clock.test.js", R"JS(
import { test, expect, game } from "factoria:test";
import { game as g } from "factoria";

test("the fixed date, whatever the source", () => {
  for (const source of ["device", "guarded", "validator"]) {
    const t = g.today({ source });
    expect(t.iso).toBe("2026-01-01");
    expect(t.clock.source).toBe(source);
    expect(t.clock.status).toBe(source === "device" ? "unchecked" : "ok");
  }
  expect(g.today().clock.source).toBe("device");
  expect(g.today({}).iso).toBe("2026-01-01");
});

test("setDate moves every source, and the verdict stays ok", () => {
  game.setDate("2026-03-14T23:59:30");
  for (const source of ["device", "guarded", "validator"]) expect(g.today({ source }).iso).toBe("2026-03-14");
  game.setDate("2026-03-10");  // back: nothing watches a fixed date
  expect(g.today({ source: "guarded" }).iso).toBe("2026-03-10");
  expect(g.today({ source: "guarded" }).clock.status).toBe("ok");
});

test("a wrong source teaches", () => {
  expect(() => g.today({ source: "guarded2" })).toThrow('did you mean "guarded"');
  expect(() => g.today({ source: "wall" })).toThrow('"device" (default), "guarded" or "validator"');
  expect(() => g.today("guarded")).toThrow("expects an object");
});

test("the date resets between tests", () => {
  expect(g.today({ source: "guarded" }).iso).toBe("2026-01-01");
});
)JS");
    REQUIRE(h.start());
    TestReport rep = h.scripts.run_tests({"tests/clock.test.js"});
    MESSAGE(rep.summary());
    CHECK(rep.ok());
    CHECK(rep.passed == 4);
}

TEST_CASE("clock sources: a test sets the clock back and the guarded clock notices; a reboot only checks the last time "
          "seen") {
    TestHost h("clock_test_device", Json::object());
    h.file("tests/clock.test.js", R"JS(
import { test, expect, game } from "factoria:test";
import { game as g } from "factoria";

const guarded = () => g.today({ source: "guarded" });

test("time that passes is ok", () => {
  game.setDate("2026-03-14T10:00:00");
  game.advanceClock(3600);  // the invented device starts here: its clocks agree at 10:00
  expect(g.today().hour).toBe(11);
  expect(guarded().clock.status).toBe("ok");
  expect(guarded().hour).toBe(11);
});

test("a clock set back counts on from the monotonic clock", () => {
  game.setDate("2026-03-14T10:00:00");
  game.advanceClock(3600);
  game.setDate("2026-03-10T11:00:00");  // the player sets the clock four days back
  expect(g.today().iso).toBe("2026-03-10");
  const t = guarded();
  expect(t.clock.status).toBe("wentBack");
  expect(t.iso).toBe("2026-03-14");
  expect(t.hour).toBe(11);
  game.advanceClock(3600);
  expect(guarded().hour).toBe(12);
  expect(guarded().clock.status).toBe("wentBack");
  expect(g.today({ source: "validator" }).iso).toBe("2026-03-14");  // the validator's time is the device's real one
  game.setDate("2026-03-14T12:00:00");  // set right again
  expect(guarded().clock.status).toBe("ok");
});

test("a clock set forward does not count", () => {
  game.setDate("2026-03-14T10:00:00");
  game.advanceClock(60);
  game.setDate("2026-03-20T10:01:00");
  const t = guarded();
  expect(t.clock.status).toBe("jumped");
  expect(t.iso).toBe("2026-03-14");
});

test("a time zone change and a step of a few minutes are not tampering", () => {
  game.setDate("2026-03-14T10:00:00", { utcOffsetMinutes: 60 });
  game.advanceClock(1800);
  game.setDate("2026-03-14T13:30:50", { utcOffsetMinutes: 240 });  // the same instant plus 50 s, seen from another zone
  const t = guarded();
  expect(t.clock.status).toBe("ok");
  expect(t.utcOffsetMinutes).toBe(240);
});

test("a reboot starts a new boot", () => {
  game.setDate("2026-03-14T10:00:00");
  game.advanceClock(7200);
  game.rebootClock();  // the wall clock moved on while the device was off: only "not before the last time seen" is checked
  expect(guarded().clock.status).toBe("unknown");
  game.rebootClock();
  game.setDate("2026-03-13T10:00:00");
  const t = guarded();
  expect(t.clock.status).toBe("wentBack");
  expect(t.iso).toBe("2026-03-14");
});

test("advanceClock takes seconds from 0", () => {
  expect(() => game.advanceClock(-5)).toThrow("game.setDate()");
  expect(() => game.advanceClock("1h")).toThrow("number of seconds");
});

test("a new test starts without an invented device", () => {
  expect(guarded().iso).toBe("2026-01-01");
  expect(guarded().clock.status).toBe("ok");
});
)JS");
    REQUIRE(h.start());
    TestReport rep = h.scripts.run_tests({"tests/clock.test.js"});
    MESSAGE(rep.summary());
    CHECK(rep.ok());
    CHECK(rep.passed == 7);
}

namespace {
// The device the live clock reads: the test moves its fields between reads.
struct FakeDevice {
    ClockReading now;
    std::function<ClockReading()> reader() {
        return [this] { return now; };
    }
};
const std::int64_t kT0 = unix_ms_from_calendar_date(parse_calendar_date("2026-03-14T10:00:00").value());
}  // namespace

TEST_CASE(
    "clock sources: a live clock pushed a few minutes at every read is caught, and a damaged file field never throws") {
    TestHost h("clock_push", Json::object());
    REQUIRE(h.start());
    FakeDevice dev;
    dev.now.wallUtcMs = kT0;
    dev.now.monotonicMs = 500000;
    dev.now.bootId = "boot-1";
    h.scripts.set_live_clock(dev.reader());
    CHECK(h.scripts.today(ClockSource::Guarded).status == "unknown");
    std::string last;
    for (int i = 1; i <= 10; ++i) {  // +4 minutes at every read, a second of real time apart
        dev.now.wallUtcMs += 4 * 60000 + 1000;
        dev.now.monotonicMs += 1000;
        last = h.scripts.today(ClockSource::Guarded).status;
    }
    CHECK(last == "jumped");
    CHECK(h.scripts.today(ClockSource::Guarded).date.iso_datetime() == "2026-03-14T10:04:01");

    // A file whose fields have other types than the engine wrote (the player edited it) is a first run, never an exception.
    const std::filesystem::path file = h.root / "save" / "clock.json";
    std::ofstream(file, std::ios::binary)
        << R"({"v":"1","bootId":null,"monotonicMs":[],"utcMs":{},"lastSeenUtcMs":"x"})";
    h.scripts.set_live_clock(dev.reader());
    TodayReading r;
    CHECK_NOTHROW(r = h.scripts.today(ClockSource::Guarded));
    CHECK(r.status == "unknown");

    // Text that is not JSON at all is a first run too.
    std::ofstream(file, std::ios::binary | std::ios::trunc) << "not json {{{ \x01\x02";
    h.scripts.set_live_clock(dev.reader());
    CHECK_NOTHROW(r = h.scripts.today(ClockSource::Guarded));
    CHECK(r.status == "unknown");
}

TEST_CASE("clock sources: a save folder that cannot be written is tried again a minute of trusted time later, not at "
          "every read") {
    TestHost h("clock_unwritable", Json::object());
    REQUIRE(h.start());
    FakeDevice dev;
    dev.now.wallUtcMs = kT0;
    dev.now.monotonicMs = 500000;
    dev.now.bootId = "boot-1";
    const std::filesystem::path file = h.root / "save" / "clock.json";
    std::filesystem::create_directories(file);  // a folder where the file goes: the write fails
    h.scripts.set_live_clock(dev.reader());
    CHECK(h.scripts.today(ClockSource::Guarded).status == "unknown");  // it still answers
    std::filesystem::remove(file);                                     // the folder can be written now...
    for (int i = 0; i < 5; ++i) {                                      // ...but a read every second does not retry yet
        dev.now.wallUtcMs += 1000;
        dev.now.monotonicMs += 1000;
        CHECK(h.scripts.today(ClockSource::Guarded).status == "ok");
    }
    CHECK_FALSE(std::filesystem::exists(file));
    dev.now.wallUtcMs += 61000;
    dev.now.monotonicMs += 61000;
    CHECK(h.scripts.today(ClockSource::Guarded).status == "ok");
    CHECK(std::filesystem::exists(file));
}

TEST_CASE("clock sources: a live clock keeps its anchor in the save folder, so a restart compares with the last run") {
    TestHost h("clock_live", Json::object());
    REQUIRE(h.start());
    FakeDevice dev;
    dev.now.wallUtcMs = kT0;
    dev.now.monotonicMs = 500000;
    dev.now.bootId = "boot-1";
    dev.now.utcOffsetMinutes = 120;
    h.scripts.set_live_clock(dev.reader());

    TodayReading r = h.scripts.today(ClockSource::Guarded);
    CHECK(r.status == "unknown");
    CHECK(r.date.iso_datetime() == "2026-03-14T12:00:00");  // UTC+2
    CHECK(h.scripts.today(ClockSource::Device).status == "unchecked");
    const std::filesystem::path file = h.root / "save" / "clock.json";
    CHECK(std::filesystem::exists(file));

    dev.now.wallUtcMs += 30 * 60000;
    dev.now.monotonicMs += 30 * 60000;
    CHECK(h.scripts.today(ClockSource::Guarded).status == "ok");

    // The game is closed, the player sets the clock back a day and starts it again (the same boot of the device).
    dev.now.wallUtcMs = kT0 - 24 * 3600000LL + 3600000;
    dev.now.monotonicMs += 3600000;
    h.scripts.set_live_clock(dev.reader());  // a new run: the anchor is read from the file again
    r = h.scripts.today(ClockSource::Guarded);
    CHECK(r.status == "wentBack");
    CHECK(r.date.iso_datetime() == "2026-03-14T13:30:00");  // 10:00Z + 30 min + 1 h, at +2

    // A damaged file is a first run, not a crash.
    {
        std::ofstream(file, std::ios::binary | std::ios::trunc) << "{not json";
    }
    h.scripts.set_live_clock(dev.reader());
    CHECK(h.scripts.today(ClockSource::Guarded).status == "unknown");
}

TEST_CASE("clock sources: the validator source is pending, then signed, advances on its own and never goes back") {
    TestHost h("clock_validator", Json::object());
    REQUIRE(h.start());
    FakeDevice dev;
    dev.now.wallUtcMs = kT0;
    dev.now.monotonicMs = 1000;
    dev.now.bootId = "boot-1";
    h.scripts.set_live_clock(dev.reader());

    // No validator configured: unavailable, with the guarded date meanwhile.
    TodayReading r = h.scripts.today(ClockSource::Validator);
    CHECK(r.status == "unavailable");
    CHECK(r.date.iso_datetime() == "2026-03-14T10:00:00");

    ValidatorTimeReading answer;
    h.scripts.set_validator_time([&] { return answer; });
    CHECK(h.scripts.today(ClockSource::Validator).status == "pending");
    answer.state = ValidatorTimeReading::State::Ok;
    answer.utcMs = kT0 + 5 * 24 * 3600000LL;  // the validator says it is five days later than the device does
    r = h.scripts.today(ClockSource::Validator);
    CHECK(r.status == "ok");
    CHECK(r.date.iso() == "2026-03-19");
    CHECK(h.scripts.today(ClockSource::Guarded).date.iso() == "2026-03-14");  // the guarded one does not use it
    answer.utcMs -= 1000;  // a refresh that is a second behind does not move the time back
    CHECK(h.scripts.today(ClockSource::Validator).date.iso_datetime() == "2026-03-19T10:00:00");
    answer.state = ValidatorTimeReading::State::Unavailable;
    answer.message = "down";
    CHECK(h.scripts.today(ClockSource::Validator).status == "unavailable");
}
