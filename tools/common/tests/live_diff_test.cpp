// What the live link's computer sends for an edited scene: a patch that names only what changed, or why the scene has
// to be loaded again. The patches are applied to a world whose game has moved on.
#include <doctest.h>

#include "fa/core/json.h"
#include "fa/live/scene_patch.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/world.h"
#include "fa/tooling/live_diff.h"

using namespace fa;

namespace {

Json scene(const char* entities, const char* more = "") {
    const std::string text =
        std::string(R"({"format": "factoria.scene/1", )") + more + "\"entities\": " + entities + "}";
    return parse_json(text, "test.scene.json").value();
}

const char* kBase = R"([
  {"id": "a", "components": {"Transform": {"position": [1, 0, 0]}}},
  {"id": "b", "components": {"Transform": {"position": [2, 0, 0]}}},
  {"id": "group", "components": {}, "children": [{"id": "inside", "components": {}}]}
])";

float x_of(World& w, const char* id) { return w.get<Transform>(w.find_by_id(id))->position.x; }

}  // namespace

TEST_CASE("live diff: an edit reaches the running world and what only the game moved keeps its value") {
    const Json before = scene(kBase);
    const Json after = scene(R"([
      {"id": "a", "components": {"Transform": {"position": [1, 0, 0], "scale": [3, 3, 1]}}},
      {"id": "b", "components": {"Transform": {"position": [2, 0, 0]}}},
      {"id": "fresh", "components": {"Transform": {"position": [7, 0, 0]}}}
    ])");
    const SceneDiff diff = diff_scenes(before, after, "test.scene.json");
    REQUIRE_FALSE(diff.reload);
    CHECK(diff.errors.empty());
    REQUIRE(diff.patch.contains("change"));
    CHECK(diff.patch["change"].size() == 1);
    CHECK(diff.patch["change"][0]["id"] == "a");
    CHECK(diff.patch["change"][0]["set"]["Transform"].contains("scale"));
    CHECK_FALSE(diff.patch["change"][0]["set"]["Transform"].contains("position"));
    CHECK(diff.patch["destroy"] == Json::array({"group"}));  // its child goes with it
    CHECK(diff.patch["spawn"].size() == 1);

    World running;
    REQUIRE(load_scene(running, before, "test.scene.json").ok());
    running.get<Transform>(running.find_by_id("a"))->position.x = 50;  // the game moved it
    running.get<Transform>(running.find_by_id("b"))->position.x = 60;
    const live::PatchOutcome o = live::apply_scene_patch(running, diff.patch);
    CHECK(o.notes.empty());
    CHECK(x_of(running, "a") == doctest::Approx(50));
    CHECK(running.get<Transform>(running.find_by_id("a"))->scale.x == doctest::Approx(3));
    CHECK(x_of(running, "b") == doctest::Approx(60));
    CHECK(x_of(running, "fresh") == doctest::Approx(7));
    CHECK(running.find_by_id("group") == kNullEntity);
    CHECK(running.find_by_id("inside") == kNullEntity);
}

TEST_CASE("live diff: nothing that loads differs, no patch") {
    const SceneDiff diff =
        diff_scenes(scene(kBase), scene(kBase, R"("_comment": "only a comment", )"), "test.scene.json");
    CHECK_FALSE(diff.reload);
    CHECK(diff.patch.is_null());
}

TEST_CASE("live diff: settings, names, parents and components") {
    const SceneDiff diff = diff_scenes(
        scene(R"([{"id": "p", "components": {}}, {"id": "c", "name": "one", "components": {"Sprite": {}}}])"),
        scene(
            R"([{"id": "p", "components": {}, "children": [{"id": "c", "name": "two", "components": {"Camera": {}}}]}])",
            R"("settings": {"gravity2D": [0, -5]}, )"),
        "test.scene.json");
    REQUIRE_FALSE(diff.reload);
    CHECK(diff.errors.empty());
    REQUIRE(diff.patch.contains("settings"));
    CHECK(diff.patch["settings"].contains("gravity2D"));
    REQUIRE(diff.patch["change"].size() == 1);
    const Json& c = diff.patch["change"][0];
    REQUIRE((c.contains("name") && c.contains("parent") && c.contains("set") && c.contains("remove")));
    CHECK(c["name"] == "two");
    CHECK(c["parent"] == "p");
    CHECK(c["set"].contains("Camera"));
    CHECK(c["remove"] == Json::array({"Sprite"}));
}

TEST_CASE("live diff: what a patch cannot say loads the scene again, with the reason") {
    auto why = [](const Json& before, const Json& after) {
        const SceneDiff diff = diff_scenes(before, after, "test.scene.json");
        CHECK(diff.reload);
        CHECK(diff.patch.is_null());
        return diff.reason;
    };
    const Json before = scene(kBase);
    CHECK(why(before, scene(R"([{"name": "nameless", "components": {}}])")).find("\"id\"") != std::string::npos);
    CHECK(why(scene(R"([{"name": "x", "components": {}}, {"name": "y", "components": {}}])"),
              scene(R"([{"name": "y", "components": {}}, {"name": "x", "components": {}}])"))
              .find("\"id\"") != std::string::npos);
    CHECK(why(before, scene(kBase, R"("origin": [10, 0, 0], )")).find("origin") != std::string::npos);
    CHECK(why(before, scene(R"([{"id": "a", "components": {}}, {"id": "a", "components": {}}])")).find("'a'") !=
          std::string::npos);
}

TEST_CASE("live diff: a scene that does not load says where") {
    const SceneDiff diff =
        diff_scenes(scene(kBase), scene(R"([{"id": "a", "components": {"Sprit": {}}}])"), "test.scene.json");
    REQUIRE_FALSE(diff.errors.empty());
    CHECK(diff.errors.front().find("test.scene.json") != std::string::npos);
    CHECK(diff.errors.front().find("Sprite") != std::string::npos);
}
