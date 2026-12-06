// game.secure(): numbers masked in memory with a check value, "tampered" events, game.integrity().tamper and its speed field.
#include <doctest.h>

#include "test_host.h"

using namespace fa;
using namespace fa::test;

TEST_CASE("secure: arithmetic, masking, tamper event once, serialisation and integrity.tamper") {
    TestHost h("secure_values", Json::object());
    h.file("tests/secure.test.js", R"(
import { test, expect, game } from "factoria:test";
import { game as g } from "factoria";

test("reads, writes and adds like a number", () => {
  const coins = g.secure(100, "coins");
  expect(coins.value).toBe(100);
  coins.value += 5;
  expect(coins.value).toBe(105);
  expect(coins.add(-10)).toBe(95);
  expect(coins + 1).toBe(96);
  expect(`${coins}`).toBe("95");
  const f = g.secure(-0.125);
  expect(f.value).toBe(-0.125);
  f.add(0.5);
  expect(f.value).toBe(0.375);
  expect(coins.name).toBe("coins");
  expect(coins.tampered).toBe(false);
});

test("the stored words are not the number and change on every write and read", () => {
  const s = g.secure(1234, "gold");
  const seen = new Set();
  for (let i = 0; i < 20; i++) {
    const bits = game.secureBits(s).join(",");
    expect(seen.has(bits)).toBe(false);
    seen.add(bits);
    if (i % 2) s.value = 1234; else expect(s.value).toBe(1234);
  }
  const w = game.secureBits(s);
  expect(w.includes(1234)).toBe(false);
  expect(w.includes(0x40934800 | 0)).toBe(false);  // the high word of 1234 as a double
});

test("a damaged copy raises tampered once and the last good value comes back", () => {
  const seen = [];
  g.on("tampered", (e) => seen.push(e.kind + ":" + e.detail));
  const s = g.secure(42, "lives");
  const before = g.integrity().tamper.secure;
  game.tamperSecure(s);
  expect(s.value).toBe(42);
  expect(s.tampered).toBe(true);
  game.step(1);
  expect(seen.join("|")).toBe("secure:lives");
  game.tamperSecure(s);
  expect(s.value).toBe(42);
  game.step(1);
  expect(seen.length).toBe(1);  // once per value
  expect(g.integrity().tamper.secure).toBe(before + 1);
});

test("serialisation sees the plain number", () => {
  const s = g.secure(7, "n");
  expect(JSON.stringify({ n: s })).toBe('{"n":7}');
});

test("wrong values teach", () => {
  expect(() => g.secure("5")).toThrow("finite number");
  expect(() => g.secure(NaN, "x")).toThrow("finite number");
  expect(() => g.secure(1, 2)).toThrow("optional string");
  const s = g.secure(1);
  expect(() => { s.value = Infinity; }).toThrow("finite number");
  expect(() => s.add("a")).toThrow("finite number");
});

test("integrity().tamper.speed follows the speed check and raises tampered", () => {
  const seen = [];
  g.on("tampered", (e) => seen.push(e.kind));
  const t0 = g.integrity().tamper;
  expect(t0.speed.suspected).toBe(false);
  expect(t0.speed.at).toBe(null);
  game.speedVerdict(true, 1.8);
  game.step(1);
  const t = g.integrity().tamper;
  expect(t.speed.suspected).toBe(true);
  expect(t.speed.ratio).toBe(1.8);
  expect(typeof t.speed.at.frame).toBe("number");
  expect(Object.isFrozen(t.speed)).toBe(true);
  expect(seen.join(",")).toBe("speed");
  game.speedVerdict(true, 1.9);  // no change of verdict, no second event
  game.step(1);
  expect(seen.length).toBe(1);
  game.speedVerdict(false, 1);
  expect(g.integrity().tamper.speed.suspected).toBe(false);
});

test("the speed event's detail names the clock the wall clock sided with, when it sided with one", () => {
  const seen = [];
  g.on("tampered", (e) => seen.push(e.detail));
  game.speedVerdict(true, 1.8, "platform");
  game.step(1);
  game.speedVerdict(false, 1);
  game.speedVerdict(true, 1.5, "none");
  game.step(1);
  expect(seen[0]).toBe("the clocks differ: steady/platform ratio 1.80, the wall clock sides with the platform clock");
  expect(seen[1]).toBe("the clocks differ: steady/platform ratio 1.50");
  expect(seen.length).toBe(2);
});

test("a secure value is an object: === 5 is false, .value === 5 and == 5 are true", () => {
  const coins = g.secure(5);
  expect(typeof coins).toBe("object");
  expect(coins === 5).toBe(false);
  expect(coins.value === 5).toBe(true);
  expect(coins == 5).toBe(true);
});
)");
    REQUIRE(h.start());
    TestReport rep = h.scripts.run_tests({"tests/secure.test.js"});
    MESSAGE(rep.summary());
    CHECK(rep.ok());
    CHECK(rep.passed == 8);
}

TEST_CASE("the player's signature check raises tampered with kind \"signature\" (ScriptSystem::report_tamper)") {
    TestHost h("tamper_signature", Json::object());
    REQUIRE(h.start());
    auto listen = h.scripts.eval(R"(
        import("factoria").then(m => { globalThis.seen = []; m.game.on("tampered", e => seen.push(e.kind + "|" + e.detail)); }); 0)");
    // The import resolves on a later turn of the job queue: pump it with a frame.
    REQUIRE(listen.ok());
    h.step_frames(1);
    h.scripts.report_tamper("signature", "the app is signed with someone else's certificate");
    h.step_frames(1);
    auto seen = h.scripts.eval("JSON.stringify(globalThis.seen)");
    REQUIRE_MESSAGE(seen.ok(), (seen.ok() ? "" : seen.error().to_string()));
    CHECK(seen.value().dump().find("signature|the app is signed with someone else's certificate") != std::string::npos);
    // A signature mismatch is not a damaged game.secure() value: tamper.secure stays 0.
    auto count =
        h.scripts.eval("import('factoria').then(m => { globalThis.n = m.game.integrity().tamper.secure; }); 0");
    REQUIRE(count.ok());
    h.step_frames(1);
    auto n = h.scripts.eval("globalThis.n");
    REQUIRE(n.ok());
    CHECK(n.value() == 0);
}
