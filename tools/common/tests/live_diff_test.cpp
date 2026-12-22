// What the live link's computer sends for an edited scene: a patch that names only what changed, or why the scene has
// to be loaded again. The patches are applied to a world whose game has moved on.
#include <doctest.h>

#include "fa/core/fs.h"
#include "fa/core/json.h"
#include "fa/live/scene_patch.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/world.h"
#include "fa/tooling/live_diff.h"
#include "test_helpers.h"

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

TEST_CASE("live diff: the top-level entities keep the order of the file, or the scene loads again") {
    const Json before = scene(R"([{"id": "a"}, {"id": "b"}, {"id": "group", "children": [{"id": "inside"}]}])");
    for (const char* entities :
         {R"([{"id": "b"}, {"id": "a"}, {"id": "group", "children": [{"id": "inside"}]}])",
          R"([{"id": "a"}, {"id": "new"}, {"id": "b"}, {"id": "group", "children": [{"id": "inside"}]}])",
          R"([{"id": "a"}, {"id": "inside"}, {"id": "b"}, {"id": "group"}])"}) {
        CAPTURE(entities);
        const SceneDiff diff = diff_scenes(before, scene(entities), "test.scene.json");
        CHECK(diff.reload);
        CHECK(diff.reason.find("order of the top-level entities") != std::string::npos);
    }
    // At the end, after what was removed, is where the game puts a new one.
    const SceneDiff diff = diff_scenes(before, scene(R"([{"id": "b"}, {"id": "new"}])"), "test.scene.json");
    REQUIRE_FALSE(diff.reload);
    World running;
    REQUIRE(load_scene(running, before, "test.scene.json").ok());
    CHECK(live::apply_scene_patch(running, diff.patch).notes.empty());
    std::vector<std::string> roots;
    for (Entity e : running.roots()) roots.push_back(running.id_of(e));
    CHECK(roots == std::vector<std::string>{"b", "new"});
}

TEST_CASE("live diff: a child moved to the top level is a patch when the game has it where the file does") {
    const Json before = scene(R"([{"id": "a"}, {"id": "group", "children": [{"id": "inside"}]}, {"id": "b"}])");
    const SceneDiff diff = diff_scenes(
        before, scene(R"([{"id": "a"}, {"id": "group"}, {"id": "inside"}, {"id": "b"}])"), "test.scene.json");
    REQUIRE_MESSAGE(!diff.reload, diff.reason);
    World running;
    REQUIRE(load_scene(running, before, "test.scene.json").ok());
    CHECK(live::apply_scene_patch(running, diff.patch).notes.empty());
    std::vector<std::string> roots;
    for (Entity e : running.roots()) roots.push_back(running.id_of(e));
    CHECK(roots == std::vector<std::string>{"a", "group", "inside", "b"});

    // At the end of the file, though the game would keep it where it was created: before "b".
    const SceneDiff last = diff_scenes(
        before, scene(R"([{"id": "a"}, {"id": "group"}, {"id": "b"}, {"id": "inside"}])"), "test.scene.json");
    CHECK(last.reload);
    CHECK(last.reason.find("order of the top-level entities") != std::string::npos);
}

TEST_CASE("live diff: an entity added before one without an id says that the numbering is the cause") {
    const SceneDiff diff = diff_scenes(scene(R"([{"id": "a"}, {"name": "anon"}])"),
                                       scene(R"([{"id": "a"}, {"id": "new"}, {"name": "anon"}])"), "test.scene.json");
    CHECK(diff.reload);
    CHECK(diff.reason.find("numbered") != std::string::npos);
    CHECK(diff.reason.find("'anon'") != std::string::npos);
}

TEST_CASE("live diff: a prefab instance added, overridden and removed is a patch") {
    testing::TempDir tmp;
    testing::write_all(tmp.path / "prefabs" / "gem.prefab.json",
                       R"({"format": "factoria.prefab/1", "entity": {"name": "Gem", "components": {"Sprite": {}},
                           "children": [{"id": "shine", "components": {"Sprite": {}}}]}})");
    const std::filesystem::path root = fs::project_root();
    fs::set_project_root(tmp.path);
    struct Restore {
        std::filesystem::path root;
        ~Restore() { fs::set_project_root(root); }
    } restore{root};

    const Json none = scene(R"([{"id": "a"}])");
    const Json plain = scene(R"([{"id": "a"}, {"id": "gem", "prefab": "prefabs/gem.prefab.json"}])");
    const Json moved = scene(R"([{"id": "a"}, {"id": "gem", "prefab": "prefabs/gem.prefab.json",
                                  "components": {"Transform": {"position": [9, 0, 0]}}}])");
    World running;
    REQUIRE(load_scene(running, none, "test.scene.json").ok());
    auto apply = [&](const Json& before, const Json& after) {
        const SceneDiff diff = diff_scenes(before, after, "test.scene.json");
        REQUIRE_MESSAGE(!diff.reload, diff.reason);
        const live::PatchOutcome o = live::apply_scene_patch(running, diff.patch);
        CHECK_MESSAGE(o.notes.empty(), (o.notes.empty() ? "" : o.notes[0]));
    };
    apply(none, plain);
    const Entity gem = running.find_by_id("gem");
    REQUIRE(gem != kNullEntity);
    CHECK(running.info(gem).prefab == "prefabs/gem.prefab.json");
    CHECK(running.get<Sprite>(gem) != nullptr);
    CHECK(running.children(gem).size() == 1);
    CHECK(running.parent(running.find_by_id("shine")) == gem);

    apply(plain, moved);
    CHECK(running.find_by_id("gem") == gem);
    CHECK(x_of(running, "gem") == doctest::Approx(9));

    apply(moved, none);
    CHECK(running.find_by_id("gem") == kNullEntity);
    CHECK(running.find_by_id("shine") == kNullEntity);
}
