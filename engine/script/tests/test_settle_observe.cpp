// factoria:test game.settle, game.observe and game.expectSeen, against a stand-in game: the commands ui.state and game.state are fakes
// whose answers move with the frame counter, so what settle waits for is exact (the real commands: engine/runtime/tests/settle_tests.cpp).
#include <doctest.h>

#include <algorithm>
#include <memory>

#include "test_host.h"

using namespace fa;
using namespace fa::test;

namespace {

// What the fake game does now; the test sets it through the command fake.mode (relative to the frame it is called in).
struct FakeGame {
    std::uint64_t origin = 0;
    int uiFrames = 0;           // the UI moves for this many frames after fake.mode, -1 = for ever
    bool scoreMoves = false;    // game.state's `score` counts frames instead of staying 7
    bool incompleteUi = false;  // ui.state says complete: false
    bool growLog = false;       // a widget `log` whose text (160 characters long) grows at its end while the UI moves
    bool capEntities = false;   // game.state says it left entities out (truncated: true) even when asked for them
    int uiCalls = 0, stateCalls = 0;
    std::string lastWithin;
};

void install(TestHost& h, const std::shared_ptr<FakeGame>& f) {
    const Json anyObject =
        Json::object({{"type", "object"}, {"properties", Json::object()}, {"additionalProperties", true}});
    h.cmds.add({"fake.mode", "builtin", "", anyObject, false, "fake"}, [&h, f](const Json& a) {
        f->origin = h.framesRun;
        f->uiFrames = a.value("uiFrames", 0);
        f->scoreMoves = a.value("scoreMoves", false);
        f->incompleteUi = a.value("incompleteUi", false);
        f->capEntities = a.value("capEntities", false);
        f->growLog = a.value("growLog", false);
        return Json::object();
    });
    REQUIRE(h.cmds.declare_capabilities("fake.mode", capability_sets::changes_state()));
    h.cmds.add({"ui.state", "builtin", "", anyObject, true, "ui"}, [&h, f](const Json& a) {
        ++f->uiCalls;
        const auto el = static_cast<std::int64_t>(h.framesRun - f->origin);
        const std::int64_t moved = f->uiFrames < 0 ? el : std::min<std::int64_t>(el, f->uiFrames);
        Json widgets = Json::array();
        if (a.contains("within")) {
            f->lastWithin = a["within"].get<std::string>();
            widgets.push_back(Json::object({{"id", f->lastWithin},
                                            {"kind", "Panel"},
                                            {"rect", Json::array({double(moved) * 10.0, 0, 100, 40})},
                                            {"visible", true},
                                            {"interactable", false}}));
        } else {
            f->lastWithin.clear();
            widgets.push_back(Json::object({{"id", "start"},
                                            {"kind", "Button"},
                                            {"rect", Json::array({double(moved) * 10.0, 0, 100, 40})},
                                            {"text", "Play"},
                                            {"visible", true},
                                            {"interactable", true}}));
            widgets.push_back(Json::object({{"id", "volume"},
                                            {"kind", "Slider"},
                                            {"rect", Json::array({0, 100, 200, 20})},
                                            {"text", "Volume"},
                                            {"value", 0.5},
                                            {"visible", true},
                                            {"interactable", true}}));
            widgets.push_back(Json::object(
                {{"id", "title"}, {"kind", "Text"}, {"rect", Json::array({0, 0, 50, 20})}, {"text", "Menu"}}));
            if (f->growLog)
                widgets.push_back(
                    Json::object({{"id", "log"},
                                  {"kind", "Text"},
                                  {"rect", Json::array({0, 0, 50, 20})},
                                  {"text", std::string(160, 'x') + std::string(std::size_t(moved), 'y')}}));
        }
        Json out = Json::object({{"widgets", widgets}});
        if (f->incompleteUi) {
            out["complete"] = false;
            out["missing"] = 2;
            out["hint"] = "two widgets have no layout yet; step one frame";
        } else {
            out["complete"] = true;
        }
        return out;
    });
    REQUIRE(h.cmds.declare_capabilities("ui.state", capability_sets::reads()));
    h.cmds.add({"game.state", "builtin", "", anyObject, true, "game"}, [&h, f](const Json& a) {
        ++f->stateCalls;
        const auto el = static_cast<std::int64_t>(h.framesRun - f->origin);
        const bool entitiesOff = a.value("maxEntities", 200) == 0;
        Json list = Json::array();  // 60 numbers: the last one counts frames, far past the 120th character of its JSON
        for (int i = 0; i < 59; ++i) list.push_back(100 + i);
        list.push_back(f->scoreMoves ? Json(double(el)) : Json(0));
        Json out = Json::object({{"score", f->scoreMoves ? Json(double(el)) : Json(7)},
                                 {"nested", Json::object({{"a", Json::object({{"b", 3}, {"c", "x"}})}, {"d", 1}})},
                                 {"list", list},
                                 {"entities", entitiesOff ? Json::array() : Json::array({"hero"})}});
        if (entitiesOff || f->capEntities) out["truncated"] = true;
        return out;
    });
    REQUIRE(h.cmds.declare_capabilities("game.state", capability_sets::reads()));
}

TestReport run(TestHost& h, const char* js) {
    h.file("tests/t.test.js", js);
    REQUIRE(h.start());
    TestReport rep = h.scripts.run_tests({"tests/t.test.js"});
    MESSAGE(rep.summary());
    for (const auto& c : rep.cases)
        if (!c.passed) MESSAGE(c.name << ": " << c.message);
    return rep;
}

}  // namespace

TEST_CASE("game.settle returns once nothing moved for quietMs of engine time") {
    TestHost h("settle_still");
    auto f = std::make_shared<FakeGame>();
    install(h, f);
    TestReport rep = run(h, R"JS(
import { test, expect, game } from "factoria:test";
import { fa } from "factoria";

test("a widget that moves for 30 frames", () => {
  fa.call("fake.mode", { uiFrames: 30 });
  const r = game.settle({ timeoutMs: 5000, quietMs: 100 });
  // 30 frames of movement, then 100 ms (6 frames at 60 Hz) of quiet
  expect(r.frames).toBe(36);
  expect(r.ms).toBe(600);
  expect(game.observe().widgets.find((w) => w.id === "start").visible).toBe(true);
});
test("a game that is still returns after quietMs", () => {
  fa.call("fake.mode", {});
  const r = game.settle({ timeoutMs: 1000, quietMs: 200 });
  expect(r.frames).toBe(12);
  expect(r.ms).toBe(200);
  expect(game.settle({ timeoutMs: 1000, quietMs: 0 }).frames).toBe(1);
  expect(game.settle({ timeoutMs: 1000 }).frames).toBe(12);  // quietMs defaults to 200
});
test("state is watched only through the keys given", () => {
  fa.call("fake.mode", { scoreMoves: true });
  expect(game.settle({ timeoutMs: 1000, quietMs: 100 }).frames).toBe(6);  // no keys: the score is not watched
  expect(() => game.settle({ timeoutMs: 500, quietMs: 100, keys: ["score"] })).toThrow("game.state key 'score'");
});
)JS");
    CHECK(rep.ok());
    CHECK(rep.passed == 3);
}

TEST_CASE("game.settle past timeoutMs names what kept moving and how to fix it") {
    TestHost h("settle_timeout");
    auto f = std::make_shared<FakeGame>();
    install(h, f);
    TestReport rep = run(h, R"JS(
import { test, expect, game } from "factoria:test";
import { fa, tween } from "factoria";

function message(fn) { try { fn(); } catch (e) { return e.message; } return "did not throw"; }

test("a widget field", () => {
  fa.call("fake.mode", { uiFrames: -1 });
  const m = message(() => game.settle({ timeoutMs: 400, quietMs: 100 }));
  expect(m).toContain("not still after 400 ms (24 frames)");
  expect(m).toContain("widget 'start' rect: [230,0,100,40] -> [240,0,100,40]");
  expect(m).toContain("raise timeoutMs");
  expect(m).toContain("within");
  expect(m).toContain("keys");
});
test("a key shows its last two values", () => {
  fa.call("fake.mode", { scoreMoves: true });
  const m = message(() => game.settle({ timeoutMs: 400, quietMs: 100, keys: ["score"] }));
  expect(m).toContain("game.state key 'score': 23 -> 24");
});
test("a finite tween that still runs holds settle back, an endless one is named", () => {
  fa.call("fake.mode", {});
  const o = { x: 0 };
  tween(o, { x: 1 }, { duration: 1 });
  expect(message(() => game.settle({ timeoutMs: 300, quietMs: 100 }))).toContain("tween on a plain object (x) is still running");
  expect(game.settle({ timeoutMs: 3000, quietMs: 100 }).frames).toBeGreaterThan(40);  // the rest of the second, then quiet
  expect(o.x).toBe(1);
  const idle = { y: 0 };
  tween(idle, { y: 1 }, { duration: 0.5, repeat: Infinity });
  expect(game.settle({ timeoutMs: 1000, quietMs: 100 }).frames).toBe(6);  // idle motion that changes nothing watched is still
  fa.call("fake.mode", { uiFrames: -1 });
  const m = message(() => game.settle({ timeoutMs: 300, quietMs: 100 }));
  expect(m).toContain("tween on a plain object (y) repeats forever (repeat: Infinity)");
  expect(m).toContain("widget 'start' rect");
});
test("a finite tween under a game pause does not hold settle back: nothing is going to move it", () => {
  fa.call("fake.mode", {});
  const o = { x: 0 };
  tween(o, { x: 1 }, { duration: 1 });
  game.paused = true;
  expect(game.settle({ timeoutMs: 1000, quietMs: 100 }).frames).toBe(6);
  expect(o.x).toBe(0);
  game.paused = false;
});
test("the tween tool sees the same tweens as settle, and none of them blocks under a game pause", () => {
  fa.call("fake.mode", {});
  expect(Object.keys(fa).includes("$tweenActivity")).toBe(false);  // internal: not listed with the API a game uses
  const o = { x: 0 };
  const t = tween(o, { x: 1 }, { duration: 1 });
  expect(fa.$tweenActivity().blocking).toBe(1);
  game.paused = true;
  expect(fa.$tweenActivity().blocking).toBe(0);  // nothing is going to move it
  expect(Object.values(fa.$tweenActivity().counts)).toEqual([1]);
  game.paused = false;
  expect(fa.$tweenActivity().blocking).toBe(1);
  t.cancel();
});
test("within reaches ui.state", () => {
  fa.call("fake.mode", { uiFrames: -1 });
  expect(message(() => game.settle({ timeoutMs: 200, quietMs: 100, within: "menu_panel" }))).toContain("widget 'menu_panel' rect");
});
test("a text that grows at its end, past the 120th character, keeps the game moving", () => {
  fa.call("fake.mode", { uiFrames: 20, growLog: true });
  const r = game.settle({ timeoutMs: 2000, quietMs: 100 });
  expect(r.frames).toBe(26);  // 20 frames of growth, then 6 still ones
  fa.call("fake.mode", { uiFrames: -1, growLog: true });
  const m = message(() => game.settle({ timeoutMs: 400, quietMs: 100 }));
  expect(m).toContain("widget 'log' text");
  expect(m).toContain("yyyyyyyyyyyyyyyyyyyyyyy");  // the end of the text is shown, where the two differ
});
test("a key with a long list that changes after the 120th character keeps the game moving", () => {
  fa.call("fake.mode", { scoreMoves: true });
  expect(message(() => game.settle({ timeoutMs: 400, quietMs: 100, keys: ["list"] }))).toContain("game.state key 'list'");
});
test("bad arguments teach", () => {
  expect(() => game.settle()).toThrow("needs timeoutMs");
  expect(() => game.settle({ quietMs: 100 })).toThrow("game.settle({ timeoutMs: 3000 })");
  expect(() => game.settle({ timeoutMs: 0 })).toThrow("timeoutMs must be a number of milliseconds above 0");
  expect(() => game.settle({ timeoutMs: 100, quietMs: 500 })).toThrow("timeoutMs (100) leaves 6 frame(s)");
  expect(() => game.settle({ timeoutMs: 500, quiteMs: 100 })).toThrow("did you mean 'quietMs'");
  expect(() => game.settle({ timeoutMs: 500, keys: "score" })).toThrow("keys must be a list");
  expect(() => game.settle({ timeoutMs: 500, within: 3 })).toThrow("within must be the id of a widget");
});
)JS");
    CHECK(rep.ok());
    CHECK(rep.passed == 9);
}

TEST_CASE("game.observe: the scene, the widgets, the chosen keys, the errors and what could not be seen") {
    TestHost h("observe");
    auto f = std::make_shared<FakeGame>();
    install(h, f);
    h.file("scenes/main.scene.json", R"({ "format": "factoria.scene/1", "entities": [] })");
    TestReport rep = run(h, R"JS(
import { test, expect, game } from "factoria:test";
import { fa } from "factoria";

test("shape", () => {
  game.load("scenes/main.scene.json");
  fa.call("fake.mode", {});
  const o = game.observe({ keys: ["score", "nested.a.b"] });
  expect(o.scene).toBe("scenes/main.scene.json");
  expect(o.state).toEqual({ score: 7, "nested.a.b": 3 });
  expect(o.errors).toBe(0);
  expect(o.complete).toBe(true);
  expect(o.missing).toBeUndefined();
  expect(o.widgets).toEqual([
    { id: "start", text: "Play", visible: true, interactable: true },
    { id: "volume", text: "Volume", value: 0.5, visible: true, interactable: true },
    { id: "title", text: "Menu", visible: true, interactable: false },
  ]);
  expect(game.observe().state).toEqual({});
});
test("a key that is not there is listed and the observation is incomplete", () => {
  const o = game.observe({ keys: ["score", "scor", "nested.a.zzz"] });
  expect(o.complete).toBe(false);
  expect(o.missing.length).toBe(2);
  expect(o.missing[0]).toContain("'scor'");
  expect(o.missing[1]).toContain("'nested.a.zzz'");
  expect(o.state).toEqual({ score: 7 });
});
test("a UI that could not be listed is incomplete, entities that were cut too", () => {
  fa.call("fake.mode", { incompleteUi: true, capEntities: true });
  const o = game.observe({ keys: ["entities"] });
  expect(o.complete).toBe(false);
  expect(o.missing.join("|")).toContain("ui: 2 widget(s) could not be listed (two widgets have no layout yet");
  expect(o.missing.join("|")).toContain("cuts the list of entities");
});
test("within asks ui.state for that branch only", () => {
  fa.call("fake.mode", {});
  const o = game.observe({ within: "options_panel" });
  expect(o.widgets.map((w) => w.id)).toEqual(["options_panel"]);
  expect(() => game.observe({ key: ["score"] })).toThrow("did you mean 'keys'");
});
)JS");
    CHECK(rep.ok());
    CHECK(rep.passed == 4);
    CHECK(f->lastWithin == "options_panel");
}

TEST_CASE("game.expectSeen compares a subset of a fresh observation and fails with what was seen") {
    TestHost h("expect_seen");
    auto f = std::make_shared<FakeGame>();
    install(h, f);
    TestReport rep = run(h, R"JS(
import { test, expect, game } from "factoria:test";
import { fa } from "factoria";

function message(fn) { try { fn(); } catch (e) { return e.message; } return "did not throw"; }

test("it passes on what is shown, comparing only the fields given", () => {
  fa.call("fake.mode", {});
  game.expectSeen({ widgets: [{ id: "start", text: "Play" }, { id: "volume", value: 0.5, interactable: true }], state: { score: 7 }, errors: 0 }, "1: start");
  game.expectSeen({ widgets: [] });
  game.expectSeen({});
});
test("it fails naming the step, each expected and seen value and the screenshot", () => {
  fa.call("fake.mode", {});
  const m = message(() => game.expectSeen({ widgets: [{ id: "start", text: "Start", visible: true }, { id: "volume", value: 0.9 }], state: { score: 8 } }, "3: click start"));
  expect(m).toContain("step '3: click start'");
  expect(m).toContain(`widget 'start' text: expected "Start", seen "Play"`);
  expect(m).toContain("widget 'volume' value: expected 0.9, seen 0.5");
  expect(m).toContain("state 'score': expected 8, seen 7");
  expect(m).not.toContain("visible");  // it matched
  expect(m).toContain("screenshot: none (");  // the test host has no renderer; a renderer says .factoria/test-failures/t-<hash>/0-<test>-3.png
});
test("an object expected under a key is a subset: the fields given are checked, the others are not", () => {
  game.expectSeen({ state: { nested: { a: { b: 3 } } } });
  game.expectSeen({ state: { nested: { a: { c: "x" }, d: 1 } } });
  const m = message(() => game.expectSeen({ state: { nested: { a: { b: 4 } } } }, "7: nested"));
  expect(m).toContain("state 'nested': expected");
  expect(message(() => game.expectSeen({ state: { nested: { e: 1 } } }, "8: absent"))).toContain("state 'nested'");
  expect(message(() => game.expectSeen({ state: { list: [1, 2] } }, "9: list"))).toContain("state 'list'");  // a list is compared whole
});
test("a widget that is not on screen is not there, with a suggestion", () => {
  const m = message(() => game.expectSeen({ widgets: [{ id: "strat" }] }, "4: look"));
  expect(m).toContain("widget 'strat': expected on screen, not seen (did you mean 'start'?)");
});
test("an incomplete observation fails as incomplete, never as not there", () => {
  fa.call("fake.mode", { incompleteUi: true });
  const m = message(() => game.expectSeen({ widgets: [{ id: "start", text: "Play" }] }, "5: wait"));
  expect(m).toContain("step '5: wait' could not be checked");
  expect(m).toContain("incomplete");
  expect(m).toContain("2 widget(s) could not be listed");
  expect(m).not.toContain("not seen");
  const k = message(() => game.expectSeen({ state: { nope: 1 } }, "6: key"));
  expect(k).toContain("game.state has no key 'nope'");
  expect(k).toContain("incomplete");
  game.expectSeen({ state: { score: 7 } });  // a state-only expectation does not look at the UI
});
test("it observes fresh every time", () => {
  fa.call("fake.mode", { scoreMoves: true });
  game.step(3);
  game.expectSeen({ state: { score: 3 } });
  game.step(2);
  expect(message(() => game.expectSeen({ state: { score: 3 } }, "7: later"))).toContain("state 'score': expected 3, seen 5");
  game.expectSeen({ state: { score: 5 } });
});
test("mistakes in expected teach", () => {
  expect(() => game.expectSeen()).toThrow("expects what the game shows");
  expect(() => game.expectSeen({ widget: [] })).toThrow("did you mean 'widgets'");
  expect(() => game.expectSeen({ widgets: [{ text: "x" }] })).toThrow("needs the widget's id");
  expect(() => game.expectSeen({ widgets: [{ id: "a", txt: "x" }] })).toThrow("did you mean 'text'");
  expect(() => game.expectSeen({ errors: "none" })).toThrow("whole number of errors");
  expect(() => game.expectSeen({ state: [1] })).toThrow("expected.state must be an object");
});
test("within narrows what a widget is looked for in", () => {
  fa.call("fake.mode", {});
  game.expectSeen({ widgets: [{ id: "options_panel", visible: true }] }, "8: panel", { within: "options_panel" });
  expect(message(() => game.expectSeen({ widgets: [{ id: "start" }] }, "9: other", { within: "options_panel" }))).toContain("within 'options_panel'");
});
)JS");
    CHECK(rep.ok());
    CHECK(rep.passed == 8);
}
