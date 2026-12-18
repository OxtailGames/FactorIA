// tilemap.fov(options) and tilemap.lineOfSight(options): the wrappers hand the right arguments to the commands
// (an Entity becomes its id, {col,row} becomes [col,row]) and turn a refusal into a thrown Error with its hint.
// The commands themselves are tested in engine/runtime/tests/sight_commands_tests.cpp.
#include <doctest.h>

#include "test_host.h"

using namespace fa;
using namespace fa::test;

TEST_CASE("tilemap.fov and tilemap.lineOfSight: arguments reach the commands, an error is thrown with its hint") {
    TestHost h("tilemap_sight");
    Json lastFov, lastLos;
    const Json anyObject =
        Json::object({{"type", "object"}, {"properties", Json::object()}, {"additionalProperties", true}});
    h.cmds.add({"tilemap.fov", "builtin", "", anyObject, false, "scene"}, [&](const Json& a) {
        if (a["from"][1].get<int>() <= 100) lastFov = a;
        if (a.contains("from") && a["from"].is_array() && a["from"][1].get<int>() > 100)
            throw CommandError("invalid_argument", "/from is outside the grid", "Pick a cell inside the Tilemap.");
        return Json::object({{"count", 3}});
    });
    h.cmds.add({"tilemap.line_of_sight", "builtin", "", anyObject, true, "scene"}, [&](const Json& a) {
        lastLos = a;
        return Json::object({{"visible", false}, {"blocker", Json::array({3, 1})}});
    });
    REQUIRE(h.cmds.declare_capabilities("tilemap.fov", capability_sets::changes_state()));
    REQUIRE(h.cmds.declare_capabilities("tilemap.line_of_sight", capability_sets::reads()));
    h.file(
        "scenes/main.scene.json",
        R"({"format":"factoria.scene/1","entities":[{"id":"ground","components":{"Transform":{}}},{"id":"fog","components":{"Transform":{}}}]})");
    h.file("tests/s.test.js", R"JS(
import { test, expect } from "factoria:test";
import { world, tilemap } from "factoria";

test("fov and lineOfSight", () => {
  const r = tilemap.fov({ tilemap: world.find("ground"), from: { col: 1, row: 2 }, radius: 4, memory: world.find("fog") });
  expect(r.count).toBe(3);
  const l = tilemap.lineOfSight({ tilemap: "ground", from: [1, 1], to: { col: 5, row: 1 } });
  expect(l.visible).toBe(false);
  expect(l.blocker[0]).toBe(3);
  let msg = "";
  try { tilemap.fov({ tilemap: "ground", from: [1, 500] }); } catch (e) { msg = e.message; }
  expect(msg.includes("/from")).toBe(true);
  expect(msg.includes("Pick a cell")).toBe(true);
  let bad = "";
  try { tilemap.fov(5); } catch (e) { bad = e.message; }
  expect(bad.includes("expects an object")).toBe(true);
});
)JS");
    REQUIRE(h.start());
    CHECK(h.load_scene_now("scenes/main.scene.json").empty());
    TestReport rep = h.scripts.run_tests({"tests/s.test.js"});
    MESSAGE(rep.summary());
    CHECK(rep.ok());
    CHECK(lastLos["to"].dump() == "[5,1]");
    CHECK(lastFov["radius"].get<int>() == 4);
    CHECK(lastFov["memory"].is_string());
}
