// factoria:test game.settle, game.observe and game.expectSeen through the whole engine: the real ui.state and game.state, a button that
// starts a tween, a script error. (The stand-in game with exact frame counts is engine/script/tests/test_settle_observe.cpp.)
#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <regex>
#include <set>
#include <string>

#include "fa/core/fs.h"
#include "fa/runtime/engine.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1",
  "name": "Settle Test",
  "id": "com.example.settletest",
  "mainScene": "scenes/main.scene.json",
  "display": { "width": 1280, "height": 720, "scaleMode": "stretch" }
})";

const char* kScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "cam", "components": { "Camera": {} } },
    { "id": "go", "components": { "Button": { "text": "Go", "size": [160, 60], "anchor": [0.2, 0.5], "pivot": [0.5, 0.5] } } },
    { "id": "slider_btn", "components": { "Button": { "text": "Slide", "size": [120, 50], "anchor": [0.5, 0.2], "pivot": [0.5, 0.5] } } },
    { "id": "volume", "components": { "Slider": { "size": [200, 20], "anchor": [0.5, 0.8], "pivot": [0.5, 0.5], "value": 0.25, "min": 0, "max": 1 } } },
    { "id": "hud", "components": { "Text": { "text": "Score 0", "space": "screen", "anchor": [0.1, 0.1] } } }
  ]
})";

const char* kTest = R"JS(
import { test, expect, game } from "factoria:test";
import { ui, world, tween } from "factoria";
import main from "../scenes/main.scene.json";

function message(fn) { try { fn(); } catch (e) { return e.message; } return "did not throw"; }

test("a click starts a tween; settle waits for it and expectSeen checks the result", () => {
  game.loadJson(main);
  game.step(2);
  const before = game.observe();
  expect(before.complete).toBe(true);
  const go = before.widgets.find((w) => w.id === "go");
  expect(go).toEqual({ id: "go", text: "Go", visible: true, interactable: true });
  expect(before.widgets.find((w) => w.id === "volume").value).toBe(0.25);
  expect(before.widgets.find((w) => w.id === "hud").text).toBe("Score 0");
  expect(before.errors).toBe(0);
  ui.on("click", (e) => {
    if (e.id !== "go") return;
    tween(world.find("slider_btn").position, { x: 200 }, { duration: 0.5 });
    world.find("hud").get("Text").text = "Score 1";
  });
  game.click("go");
  // the tween (0.5 s = 30 frames) is running: not still yet
  expect(message(() => game.settle({ timeoutMs: 100, quietMs: 50 }))).toContain("tween on 'slider_btn' Transform.position (x) is still running");
  const r = game.settle({ timeoutMs: 3000, quietMs: 100 });
  expect(r.frames).toBeGreaterThan(5);
  expect(r.frames).toBeLessThan(60);
  game.expectSeen({ widgets: [{ id: "hud", text: "Score 1" }, { id: "go", interactable: true }], errors: 0 }, "1: click go");
  const m = message(() => game.expectSeen({ widgets: [{ id: "hud", text: "Score 2" }] }, "2: wrong"));
  expect(m).toContain("step '2: wrong'");
  expect(m).toContain(`widget 'hud' text: expected "Score 2", seen "Score 1"`);
  expect(m).toContain("screenshot: ");
});

test("state keys come from game.state, a missing one is incomplete", () => {
  game.loadJson(main);
  game.step(1);
  const o = game.observe({ keys: ["paused", "entityCount", "nothing_here"] });
  expect(o.state.paused).toBe(false);
  expect(o.state.entityCount).toBeGreaterThan(3);
  expect(o.complete).toBe(false);
  expect(o.missing[0]).toContain("'nothing_here'");
  expect(message(() => game.expectSeen({ state: { paused: false, nothing_here: 1 } }, "3: keys"))).toContain("incomplete");
  game.expectSeen({ state: { paused: false } });
  expect(() => game.settle({ timeoutMs: 400, quietMs: 100, keys: ["frame"] })).toThrow("game.state key 'frame'");
});

test("within lists one widget; an id that is no widget is an error that names it", () => {
  game.loadJson(main);
  game.step(1);
  const o = game.observe({ within: "go" });
  expect(o.widgets.map((w) => w.id)).toEqual(["go"]);
  expect(o.complete).toBe(true);
  game.expectSeen({ widgets: [{ id: "go", text: "Go" }] }, "5: within", { within: "go" });
  expect(message(() => game.expectSeen({ widgets: [{ id: "volume", value: 0.25 }] }, "6: outside", { within: "go" }))).toContain("volume");
  expect(message(() => game.observe({ within: "nope" }))).toContain("nope");
  game.settle({ timeoutMs: 500, quietMs: 100, within: "go" });
});

test("errors counts what the game logged since the test began", () => {
  game.expectErrors(/boom/);
  game.loadJson({ format: "factoria.scene/1", entities: [{ id: "cam", components: { Camera: {} } },
    { id: "bomb", components: { Script: { path: "scripts/bomb.js" } } }] });
  game.step(2);
  expect(game.observe().errors).toBeGreaterThan(0);
  expect(message(() => game.expectSeen({ errors: 0 }, "4: errors"))).toContain("errors: expected 0, seen");
});
)JS";

struct TempProject {
    stdfs::path dir;
    explicit TempProject(const std::string& name) {
        dir = fs::make_temp_dir("fa_settle_test_" + name).value();
        write("factoria.json", kProject);
        write("scenes/main.scene.json", kScene);
    }
    ~TempProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void write(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    EngineConfig config() const {
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        return c;
    }
};

}  // namespace

TEST_CASE("settle, observe and expectSeen run against the real ui.state and game.state") {
    TempProject p("real");
    p.write("scripts/bomb.js", R"JS(
import { Behaviour } from "factoria";
export default class Bomb extends Behaviour { onStart() { throw new Error("boom"); } }
)JS");
    p.write("tests/settle.test.js", kTest);
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    auto t = e.commands().call("project.test", Json::object());
    REQUIRE_MESSAGE(t.ok, t.error.dump());
    CHECK_MESSAGE(t.result["ok"].get<bool>(), t.result.dump(2));
    CHECK(t.result["failed"].get<int>() == 0);
    CHECK(t.result["passed"].get<int>() == 4);
    e.shutdown();
}

TEST_CASE("expectSeen saves failure pictures that two tests, two files of one name or two steps never share") {
    TempProject p("shots");
    const char* body = R"JS(
import { test, game } from "factoria:test";
import main from "../../scenes/main.scene.json";
test("first test", () => { game.loadJson(main); game.step(1); game.expectSeen({ widgets: [{ id: "hud", text: "nope" }] }, "1: same label"); });
test("second test", () => { game.loadJson(main); game.step(1); game.expectSeen({ widgets: [{ id: "hud", text: "nope" }] }, "1: same label"); });
test("second test", () => { game.loadJson(main); game.step(1); game.expectSeen({ widgets: [{ id: "hud", text: "nope" }] }, "2: other step"); });
)JS";
    p.write("tests/a/menu.test.js", body);
    p.write("tests/b/menu.test.js", body);
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    if (!e.renderer()) {
        MESSAGE("no GPU here (no EGL / Mesa): no failure picture can be saved");
        e.shutdown();
        return;
    }
    auto t = e.commands().call("project.test", Json::object());
    REQUIRE_MESSAGE(t.ok, t.error.dump());
    REQUIRE(t.result["cases"].size() == 6);
    std::set<std::string> paths;
    for (const Json& c : t.result["cases"]) {
        const std::string m = c["message"].get<std::string>();
        const auto at = m.find(".factoria/test-failures/");
        REQUIRE_MESSAGE(at != std::string::npos, m);
        const std::string path = m.substr(at, m.find(".png", at) + 4 - at);
        CHECK_MESSAGE(
            std::regex_match(path, std::regex(R"(\.factoria/test-failures/menu-[0-9a-f]{8}/\d+-[A-Za-z_]+-\d\.png)")),
            path);
        paths.insert(path);
    }
    CHECK_MESSAGE(paths.size() == 6, "two failures wrote the same picture");
    e.shutdown();
}
