// The script watchdog: a callback stopped for running too long ends only itself.
#include <doctest.h>

#include <chrono>
#include <thread>

#include "fa/script/bytecode.h"
#include "test_host.h"

using namespace fa;
using namespace fa::test;

namespace {

// No clock cap in practice: the test then depends on the CPU time alone, which a loaded machine does not change.
constexpr double kNoWallCap = 1000.0;

Json watchdog_scene(const Json& entities) {
    return Json::object({{"format", "factoria.scene/1"}, {"entities", entities}});
}

Json script_entity(const std::string& id, const std::string& path) {
    return Json::object({{"id", id}, {"components", Json::object({{"Script", Json::object({{"path", path}})}})}});
}

int count_errors(const ScriptSystem& s, const std::string& text) {
    int n = 0;
    for (const ScriptError& e : s.errors())
        if (e.message.find(text) != std::string::npos) ++n;
    return n;
}

}  // namespace

TEST_CASE("watchdog: a timer callback stopped for running too long does not stop every later script") {
    TestHost h("watchdog_timer");
    h.file("scripts/stuck.js", R"(
import { Behaviour } from "factoria";
export default class Stuck extends Behaviour {
  onStart() { this.after(0, () => { while (true) {} }); }
}
)");
    // Real work every frame, far below the limit: tens of thousands of loop iterations (QuickJS polls the watchdog
    // every few thousand).
    h.file("scripts/busy.js", R"(
import { Behaviour } from "factoria";
globalThis.frames = 0;
export default class Busy extends Behaviour {
  onUpdate() {
    let s = 0;
    for (let i = 0; i < 100000; i++) s += i;
    if (s > 0) globalThis.frames++;
  }
}
)");
    h.file("scenes/main.scene.json", watchdog_scene(Json::array({script_entity("stuck", "scripts/stuck.js"),
                                                                 script_entity("busy", "scripts/busy.js")}))
                                         .dump());
    REQUIRE(h.start());
    h.scripts.set_callback_limit(0.2);
    // Only the CPU limit is under test: a loaded machine that gives the spinner less than 1/8 of a core would reach the
    // clock cap first and get another message (so a second error), whatever the limit.
    h.scripts.set_wall_cap_factor(kNoWallCap);
    h.load_scene_now("scenes/main.scene.json");
    h.step_frames(10);
    for (const ScriptError& e : h.scripts.errors()) MESSAGE(e.to_string());
    CHECK(count_errors(h.scripts, "took too long") == 1);
    // The error's stack says where the script was when it was stopped: the line of the loop.
    int located = 0;
    for (const ScriptError& e : h.scripts.errors())
        if (e.message.find("took too long") != std::string::npos &&
            e.stack.find("scripts/stuck.js:4") != std::string::npos)
            ++located;
    CHECK(located == 1);
    auto frames = h.scripts.eval("frames");
    REQUIRE(frames.ok());
    CHECK(frames->get<int>() == 10);
}

// QuickJS-ng's Array.prototype.find polls the watchdog at the top of each step and, when stopped there, freed the
// previous step's element a second time: the object was freed while the array still held it (a use after free, or the
// GC aborting in gc_decref_child). The engine replaces find, findIndex, findLast and findLastIndex (quickjs_fixes.cpp).
TEST_CASE("watchdog: a script stopped inside Array.prototype.find leaves the array's objects alive") {
    TestHost h("watchdog_find");
    // Each behaviour spins in find() over fresh objects until the watchdog stops it. Where in a step the stop lands
    // depends on how many polls came before, so the behaviours vary the array length and add a call or not before and
    // inside the loop: some of them are stopped on find's own poll after its first step.
    h.file("scripts/finder.js", R"(
import { Behaviour } from "factoria";
globalThis.refs = [];
globalThis.keep = [];
globalThis.started = 0;
function noop() {}
export default class Finder extends Behaviour {
  onUpdate() {
    const v = globalThis.started++;
    const items = [];
    for (let i = 0; i < 16 + v; i++) {
      const o = { i };
      items.push(o);
      refs.push(new WeakRef(o));
    }
    keep.push(items);
    if (v & 1) noop();
    if (v & 2) {
      while (true) {
        items.find((o) => o === null);
        noop();
      }
    }
    while (true) items.find((o) => o === null);
  }
}
)");
    constexpr int kFinders = 12;
    Json entities = Json::array();
    for (int i = 0; i < kFinders; ++i)
        entities.push_back(script_entity("finder" + std::to_string(i), "scripts/finder.js"));
    h.file("scenes/main.scene.json", watchdog_scene(entities).dump());
    REQUIRE(h.start());
    h.scripts.set_callback_limit(0.02);
    // Only the CPU limit is under test: a loaded machine that gives the spinner less than 1/8 of a core would reach the
    // clock cap first and get another message (so a second error), whatever the limit.
    h.scripts.set_wall_cap_factor(kNoWallCap);
    h.load_scene_now("scenes/main.scene.json");
    h.step_frames(2);
    CHECK(count_errors(h.scripts, "took too long") == 1);  // one error per script file; every behaviour was stopped
    auto alive =
        h.scripts.eval("started === 12 && keep.length === 12 && refs.every((r) => typeof r.deref() === 'object')");
    REQUIRE(alive.ok());
    CHECK(alive->get<bool>());
}

TEST_CASE("Array.prototype.find and its variants keep the standard behaviour") {
    TestHost h("array_find");
    REQUIRE(h.start());
    auto r = h.scripts.eval(R"([
  [1, 2, 3].find((x) => x > 1),
  [1, 2, 3].findIndex((x) => x > 5),
  [1, 2, 3].findLast((x) => x < 3),
  [1, 2, 3].findLastIndex((x) => x < 3),
  [1, 2, 3].find((x) => x > 5) === undefined,
  [1, 2, 3].findLast((x) => x > 5) === undefined,
  [1, 2, 3].findLastIndex((x) => x > 5),
  Array.prototype.find.call({ length: 2, 0: "a", 1: "b" }, (x, i) => i === 1),
  [5].find(function () { return this.ok; }, { ok: true }),
  [7].findIndex((x, i, a) => x === 7 && i === 0 && a.length === 1),
  [, 1].findIndex((x) => x === undefined),
  (() => { const a = [1, 2]; return a.find((x, i) => { if (i === 0) a.push(3); return x === 3; }) === undefined; })(),
  (() => { try { [1].find(3); return false; } catch (e) { return e instanceof TypeError; } })(),
  (() => { try { Array.prototype.find.call(null, () => true); return false; } catch (e) { return e instanceof TypeError; } })(),
  Array.prototype.find.length === 1 && Array.prototype.findLastIndex.name === "findLastIndex",
  Object.getOwnPropertyDescriptor(Array.prototype, "findLast").enumerable === false,
])");
    REQUIRE(r.ok());
    CHECK(r->dump() == R"([2,-1,2,1,true,true,-1,"b",5,0,0,true,true,true,true,true])");
}

// The limit counts the CPU time of the script, not the wall clock: a loaded machine, or a native call that waits, does not
// stop a script. A hard cap of 8 times the limit on the clock still stops a script blocked for good.
namespace {
ScriptPlugin napping_plugin() {
    ScriptPlugin p;
    p.name = "nap";
    p.functions.push_back(
        {"ms", "Blocks the calling thread for the given milliseconds (a test of the watchdog).", [](const Json& args) {
             std::this_thread::sleep_for(std::chrono::milliseconds(args.at(0).get<int>()));
             return Json(nullptr);
         }});
    return p;
}

void run_nap_case(TestHost& h, const std::string& body, double limitSeconds = 0.2, double wallCapFactor = kNoWallCap) {
    h.file("scripts/nap.js", "import { Behaviour, plugins } from \"factoria\";\nglobalThis.frames = 0;\n"
                             "export default class Nap extends Behaviour {\n  onUpdate() {\n" +
                                 body + "\n  }\n}\n");
    h.file("scenes/main.scene.json", watchdog_scene(Json::array({script_entity("nap", "scripts/nap.js")})).dump());
    h.scripts.set_plugins({napping_plugin()});
    REQUIRE(h.start());
    h.scripts.set_callback_limit(limitSeconds);
    h.scripts.set_wall_cap_factor(wallCapFactor);
    h.load_scene_now("scenes/main.scene.json");
    h.step_frames(1);
}
}  // namespace

TEST_CASE("watchdog: a busy loop is stopped by CPU time and the message names the limit and the unit") {
    TestHost h("watchdog_cpu");
    run_nap_case(h, "    while (true) {}");
    REQUIRE(count_errors(h.scripts, "took too long") == 1);
    CHECK(count_errors(h.scripts, "0.2 s of CPU time") == 1);
}

TEST_CASE("watchdog: time spent waiting in a native is not charged to the script") {
    TestHost h("watchdog_wait");
    // 1.5 s on the clock is 1.5 times the CPU limit (1 s), so a limit charged in wall time would cut the script; the script
    // uses almost no CPU, and the clock cap is off so that a loaded machine's stall cannot reach it.
    run_nap_case(h, "    plugins.nap.ms(1500); globalThis.frames++;", 1.0);
    CHECK(count_errors(h.scripts, "took too long") == 0);
    auto frames = h.scripts.eval("frames");
    REQUIRE(frames.ok());
    CHECK(frames->get<int>() == 1);
}

TEST_CASE("watchdog: a script blocked past the wall-clock cap is stopped") {
    TestHost h("watchdog_wall");
    // cap = 8 x 0.2 s = 1.6 s; the nap alone is past it (a loaded machine only sleeps longer), and the CPU limit (0.2 s) is not
    run_nap_case(h, "    plugins.nap.ms(1900); while (true) {}", 0.2, 8.0);
    REQUIRE(count_errors(h.scripts, "took too long") == 1);
    CHECK(count_errors(h.scripts, "1.6 s on the clock") == 1);
}

// M91.3: a cut is never silent. It is counted apart from the script errors (a repeated message or a quiet call can hide
// those), the count and the list name the script and the callback, and a test during which one happened fails.
TEST_CASE("watchdog: a cut is counted and names the script and the callback") {
    TestHost h("watchdog_count");
    h.file("scripts/spin.js", R"(
import { Behaviour } from "factoria";
export default class Spin extends Behaviour {
  onUpdate() { while (true) {} }
}
)");
    h.file("scenes/main.scene.json", watchdog_scene(Json::array({script_entity("spin", "scripts/spin.js")})).dump());
    REQUIRE(h.start());
    h.scripts.set_callback_limit(0.2);
    h.scripts.set_wall_cap_factor(kNoWallCap);  // the message names the CPU limit, whatever the machine's load
    CHECK(h.scripts.watchdog_cut_count() == 0);
    h.load_scene_now("scenes/main.scene.json");
    h.step_frames(1);
    REQUIRE(h.scripts.watchdog_cut_count() == 1);
    REQUIRE(h.scripts.watchdog_cuts().size() == 1);
    const ScriptWatchdogCut& c = h.scripts.watchdog_cuts()[0];
    CHECK(c.script == "scripts/spin.js");
    CHECK(c.callback == "onUpdate");
    CHECK(c.limit == "> 0.2 s of CPU time");
    CHECK(c.to_string() == "the script watchdog stopped 'onUpdate' of scripts/spin.js (> 0.2 s of CPU time)");
}

TEST_CASE("watchdog: a test that ran while a callback was cut fails") {
    TestHost h("watchdog_test_fails");
    h.file("scripts/spin.js", R"(
import { Behaviour } from "factoria";
export default class Spin extends Behaviour {
  onUpdate() { while (true) {} }
}
)");
    h.file("scenes/main.scene.json", watchdog_scene(Json::array({script_entity("spin", "scripts/spin.js")})).dump());
    h.file("tests/spin.test.js", R"(
import { test, expect, game } from "factoria:test";

test("steps a frame while a behaviour spins", () => {
  game.step(1);
  expect(1 + 1).toBe(2);  // passes on its own
});

test("a test that does not touch the spinning behaviour", () => {
  expect(2 + 2).toBe(4);
});
)");
    REQUIRE(h.start());
    h.scripts.set_callback_limit(0.2);
    h.load_scene_now("scenes/main.scene.json");
    TestReport rep = h.scripts.run_tests({"tests/spin.test.js"});
    MESSAGE(rep.summary());
    CHECK_FALSE(rep.ok());
    REQUIRE(rep.cases.size() == 2);
    CHECK_FALSE(rep.cases[0].passed);
    CHECK(rep.cases[0].message.find("the script watchdog stopped 'onUpdate' of scripts/spin.js") != std::string::npos);
    CHECK(rep.cases[0].message.find("cannot be trusted") != std::string::npos);
    CHECK(h.scripts.watchdog_cut_count() >= 1);
}

// M91.P: the list keeps the latest 100 cuts, but `since` of the test harness counts cuts from the start. A test after more
// than 100 cuts must still be failed, and its message must name the script (the old list kept the first 100 and its index was
// the global count, so the cuts after the 100th were never shown and `since` pointed past the end).
TEST_CASE("watchdog: more cuts than the list holds still fail the test that ran them and name the script") {
    TestHost h("watchdog_many_cuts");
    h.file("scripts/spin.js", R"(
import { Behaviour } from "factoria";
export default class Spin extends Behaviour {
  onUpdate() { while (true) {} }
}
)");
    constexpr int kSpinners = 105;  // more than the 100 the list keeps
    Json entities = Json::array();
    for (int i = 0; i < kSpinners; ++i)
        entities.push_back(script_entity("spin" + std::to_string(i), "scripts/spin.js"));
    h.file("scenes/main.scene.json", watchdog_scene(entities).dump());
    h.file("tests/spin.test.js", R"(
import { test, expect, game } from "factoria:test";

test("a test that does not step", () => {
  expect(2 + 2).toBe(4);
});

test("a test that steps a frame while 105 behaviours spin", () => {
  game.step(1);
});
)");
    REQUIRE(h.start());
    // 20 ms like the test above: CPU time counts in ticks of 15.6 ms on Windows and a loaded VM may not run a spinner for
    // a few ms at a time. Every spinner loops forever, so each one is cut whatever the limit: 105 cuts a frame.
    h.scripts.set_callback_limit(0.02);
    h.load_scene_now("scenes/main.scene.json");
    h.step_frames(1);  // the first cuts happen outside any test
    const std::uint64_t before = h.scripts.watchdog_cut_count();
    CHECK(before >= 101);
    CHECK(h.scripts.watchdog_cuts().size() == 100);
    TestReport rep = h.scripts.run_tests({"tests/spin.test.js"});
    MESSAGE(rep.summary());
    REQUIRE(rep.cases.size() == 2);
    CHECK(rep.cases[0].passed);  // no cut happened during it
    CHECK_FALSE(rep.cases[1].passed);
    CHECK(rep.cases[1].message.find("the script watchdog stopped 'onUpdate' of scripts/spin.js") != std::string::npos);
    // The message lists a few cuts and counts the rest instead of printing 105 of them.
    CHECK(rep.cases[1].message.find(" ... and ") != std::string::npos);
    CHECK(rep.cases[1].message.size() < 3000);
    CHECK(h.scripts.watchdog_cut_count() > before);
    CHECK(h.scripts.watchdog_cuts().size() == 100);
}

TEST_CASE("watchdog: the frame the engine draws for a script (a screenshot, render.captureTexture) is not the script's "
          "time") {
    TestHost h("watchdog_engine_draw", Json::object());
    // Longer than the listener's 2 s limit: an engine drawing a scene's first frame on a software renderer can take that.
    h.screenshotCpuSeconds = 2.3;
    h.file("tests/draw.test.js", R"(
import { test, expect, game } from "factoria:test";
import { world } from "factoria";
test("a listener that takes a screenshot and then works a little is not cut", () => {
  globalThis.after = 0;
  world.on("shot", () => {
    try { game.screenshot(".factoria/shot.png"); } catch (e) {}
    for (let i = 0; i < 200000; i++) globalThis.after++;
  });
  world.emit("shot", {});
  game.step(1);  // events reach their listeners at the end of the frame
  expect(globalThis.after).toBe(200000);
});
)");
    REQUIRE(h.start());
    TestReport rep = h.scripts.run_tests({"tests/draw.test.js"});
    MESSAGE(rep.summary());
    for (const ScriptError& e : h.scripts.errors()) MESSAGE(e.to_string());
    CHECK(rep.ok());
    CHECK(count_errors(h.scripts, "took too long") == 0);
}

// A software renderer draws on threads of its own while the script's thread waits: that wait does not count for the cap on
// the clock either, up to a limit that still stops a script capturing for ever.
TEST_CASE("watchdog: waiting for the frame the engine draws does not use up the cap on the clock, up to a limit") {
    const auto cuts = [](double maxEngineSeconds) {
        TestHost h("watchdog_engine_wait", Json::object());
        h.screenshotWaitSeconds = 2.6;  // over the listener's 2 s, which is also the cap with a factor of 1
        h.file("tests/draw.test.js", R"(
import { test, game } from "factoria:test";
import { world } from "factoria";
test("a listener that waits for a screenshot", () => {
  world.on("shot", () => {
    try { game.screenshot(".factoria/shot.png"); } catch (e) {}
    for (let i = 0; i < 200000; i++) globalThis.after = i;
  });
  world.emit("shot", {});
  game.step(1);
});
)");
        REQUIRE(h.start());
        h.scripts.set_wall_cap_factor(1.0, maxEngineSeconds);
        (void)h.scripts.run_tests({"tests/draw.test.js"});
        return count_errors(h.scripts, "took too long");
    };
    CHECK(cuts(60.0) == 0);
    CHECK(cuts(0.1) == 1);
}

// A build exported without debug info has no file and no line in a stack: two cuts of the same callback must still be one
// error, not one per frame (the key of a "took too long" error carries no frame).
TEST_CASE("watchdog: the report of a cut is deduplicated on stripped bytecode (no line table)") {
    TestHost h("watchdog_stripped_dedup");
    ScriptBytecodeOptions stripped;
    stripped.debugInfo = false;
    auto bytes = compile_script_bytecode("import { Behaviour } from 'factoria';\n"
                                         "function spin() { while (true) {} }\n"
                                         "export default class Spin extends Behaviour {\n  onUpdate() { spin(); }\n}\n",
                                         "scripts/spin.js", stripped);
    REQUIRE(bytes.ok());
    h.file("scripts/spin.js", std::string(bytes->begin(), bytes->end()));
    h.file("scenes/main.scene.json", watchdog_scene(Json::array({script_entity("spin", "scripts/spin.js"),
                                                                 script_entity("spin2", "scripts/spin.js")}))
                                         .dump());
    REQUIRE(h.start());
    h.scripts.set_callback_limit(0.1);
    h.scripts.set_wall_cap_factor(kNoWallCap);
    h.load_scene_now("scenes/main.scene.json");
    h.step_frames(1);
    CHECK(h.scripts.watchdog_cut_count() >= 2);            // two entities hung at the same place...
    CHECK(count_errors(h.scripts, "took too long") == 1);  // ...and the error is reported once
    for (const ScriptError& e : h.scripts.errors()) CHECK(e.line == 0);
}
