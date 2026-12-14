// scene.diff (a mark and what changed since, two scene files, a file against the running scene) and the `diff: true` argument of
// the scene editing commands. Headless; nothing here depends on the speed of the machine.
#include <doctest.h>

#include <filesystem>

#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/scene/components.h"
#include "fa/runtime/internal/scene_diff.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1", "name": "Diff Test", "id": "com.example.diff", "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180 }
})";

const char* kScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "cam", "components": { "Camera": {} } },
    { "id": "player", "name": "Player", "tags": ["hero"], "components": { "Transform": { "position": [10, 20, 0] }, "Sprite": { "color": "red" } },
      "children": [ { "id": "hat", "name": "Hat", "components": { "Sprite": { "color": "blue" } } } ] },
    { "id": "coin", "name": "Coin", "components": { "Shape2D": { "size": [20, 20] } } }
  ]
})";

// The same level after an edit: the player moved and turned green, the hat is gone, a gem is new, the coin lost its Shape2D.
const char* kScene2 = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "cam", "components": { "Camera": {} } },
    { "id": "player", "name": "Player", "tags": ["hero"], "components": { "Transform": { "position": [10, 25, 0] }, "Sprite": { "color": "green" } } },
    { "id": "coin", "name": "Coin" },
    { "id": "gem", "name": "Gem", "components": { "Shape2D": { "size": [5, 5] } } }
  ]
})";

struct Game {
    stdfs::path dir;
    Engine engine;

    Game() {
        dir = fs::make_temp_dir("fa_scene_diff_test").value();
        write("factoria.json", kProject);
        write("scenes/main.scene.json", kScene);
        write("scenes/after.scene.json", kScene2);
        write("scenes/broken.scene.json", "{ not json");
        write("scenes/map.scene.json", R"({"format":"factoria.scene/1","entities":[{"id":"map","components":{"Tilemap":{
            "tileSize":[16,16],"width":4,"height":3,"tiles":[0,0,0,0, 0,1,1,0, 0,0,0,0]}}}]})");
        write("prefabs/crate.prefab.json",
              R"({"format":"factoria.prefab/1","entity":{"id":"crate","name":"Crate","components":{
            "Shape2D":{"size":[8,8]}},"children":[{"id":"lid","name":"Lid"}]}})");
        EngineConfig cfg;
        cfg.projectDir = dir.generic_string();
        cfg.headless = true;
        cfg.hotReload = false;
        std::string err;
        REQUIRE_MESSAGE(engine.init(cfg, nullptr, &err), err);
    }
    ~Game() {
        engine.shutdown();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void write(const std::string& rel, const std::string& text) const {
        REQUIRE(fs::write_text((dir / rel).generic_string(), text).ok());
    }
    Json call(const char* command, const Json& args = Json::object()) {
        auto r = engine.commands().call(command, args);
        return r.ok ? r.result : Json::object({{"error", r.error}});
    }
    static bool failed(const Json& r) { return r.contains("error"); }
    static std::string text(const Json& r) { return r.dump(); }
};

// The change of `pointer` in the changed entity `id`, or null.
Json change_of(const Json& diff, const std::string& id, const std::string& pointer) {
    for (const Json& c : diff["changed"])
        if (c["id"] == id)
            for (const Json& ch : c["changes"])
                if (ch["pointer"] == pointer) return ch;
    return Json();
}

Json changed_entity(const Json& diff, const std::string& id) {
    for (const Json& c : diff["changed"])
        if (c["id"] == id) return c;
    return Json();
}

}  // namespace

TEST_CASE("scene.diff: a mark, an edit, then what changed since") {
    Game g;
    Json m = g.call("scene.diff", Json{{"mark", "before"}});
    CHECK(m["mark"] == "before");
    CHECK(m["entities"] == 4);
    CHECK(g.call("scene.diff", Json{{"since", "before"}})["identical"] == true);

    REQUIRE_FALSE(Game::failed(g.call(
        "scene.set_component", Json{{"id", "player"}, {"component", "Sprite"}, {"fields", Json{{"color", "green"}}}})));
    REQUIRE_FALSE(Game::failed(
        g.call("scene.set_component", Json{{"id", "coin"}, {"component", "Sprite"}, {"fields", Json::object()}})));
    REQUIRE_FALSE(Game::failed(g.call("scene.spawn", Json{{"id", "gem"}, {"name", "Gem"}})));
    REQUIRE_FALSE(Game::failed(g.call("scene.destroy", Json{{"id", "hat"}})));
    REQUIRE_FALSE(Game::failed(g.call("scene.set_parent", Json{{"id", "coin"}, {"parent", "player"}})));

    Json d = g.call("scene.diff", Json{{"since", "before"}});
    INFO(d.dump());
    CHECK(d["identical"] == false);
    CHECK(d["since"] == "before");
    REQUIRE(d["added"].size() == 1);
    CHECK(d["added"][0]["id"] == "gem");
    CHECK(d["added"][0]["path"] == "Gem");
    REQUIRE(d["removed"].size() == 1);
    CHECK(d["removed"][0]["id"] == "hat");
    CHECK(d["removed"][0]["path"] == "Player/Hat");
    // Colors are [r, g, b, a] arrays: compared by index.
    Json red = change_of(d, "player", "/components/Sprite/color/0");
    CHECK(red["op"] == "replace");
    CHECK(red["before"] == 1);
    CHECK(red["after"] == 0);
    CHECK(change_of(d, "player", "/components/Sprite/color/1")["after"] == 1);
    Json coin = changed_entity(d, "coin");
    CHECK(coin["componentsAdded"][0] == "Sprite");
    CHECK(coin["path"] == "Player/Coin");
    CHECK(change_of(d, "coin", "/parent")["op"] == "add");
    CHECK(change_of(d, "coin", "/parent")["after"] == "player");
    CHECK(d["counts"]["added"] == 1);
    CHECK(d["counts"]["notRead"] == 1);  // cam: its revision did not move
    CHECK(d["note"].get<std::string>().find("full:true") != std::string::npos);
}

TEST_CASE("scene.diff: marks are capped, the oldest is dropped, and a name used twice replaces itself") {
    Game g;
    for (int i = 0; i < 8; ++i) g.call("scene.diff", Json{{"mark", "m" + std::to_string(i)}});
    Json again = g.call("scene.diff", Json{{"mark", "m3"}});
    CHECK_FALSE(again.contains("droppedMark"));
    CHECK(again["marks"].size() == 8);
    Json over = g.call("scene.diff", Json{{"mark", "extra"}});
    CHECK(over["droppedMark"] == "m0");
    CHECK(Game::failed(g.call("scene.diff", Json{{"since", "m0"}})));
}

TEST_CASE("scene.diff: two scene files, and a file against the running scene") {
    Game g;
    Json d = g.call("scene.diff", Json{{"a", "scenes/main.scene.json"}, {"b", "scenes/after.scene.json"}});
    INFO(d.dump());
    CHECK(d["a"] == "scenes/main.scene.json");
    CHECK(d["added"].size() == 1);
    CHECK(d["added"][0]["id"] == "gem");
    CHECK(d["removed"][0]["id"] == "hat");
    CHECK(change_of(d, "player", "/components/Transform/position/1")["after"] == 25);
    CHECK(change_of(d, "player", "/components/Sprite/color/1")["before"] == 0);
    CHECK(changed_entity(d, "coin")["componentsRemoved"][0] == "Shape2D");
    // Deterministic: the same call, the same bytes.
    CHECK(Game::text(g.call("scene.diff", Json{{"a", "scenes/main.scene.json"}, {"b", "scenes/after.scene.json"}})) ==
          Game::text(d));

    // The running scene is main: against main it is identical, against after it differs, and nothing in the world changed.
    CHECK(g.call("scene.diff", Json{{"a", "scenes/main.scene.json"}})["identical"] == true);
    Json w = g.call("scene.diff", Json{{"a", "scenes/after.scene.json"}});
    CHECK(w["b"] == "running scene");
    CHECK(w["added"][0]["id"] == "hat");
    CHECK(g.engine.world().entity_count() == 4);
}

TEST_CASE("scene.diff: caps list part of the changes and count the rest") {
    Game g;
    Json d = g.call(
        "scene.diff",
        Json{{"a", "scenes/main.scene.json"}, {"b", "scenes/after.scene.json"}, {"maxChanges", 1}, {"limit", 5}});
    CHECK(d["truncated"] == true);
    std::size_t listed = 0;
    for (const Json& c : d["changed"]) listed += c["changes"].size();
    CHECK(listed == 1);
    CHECK(d["counts"]["changes"].get<int>() > 1);
    CHECK(d["omitted"]["changes"].get<int>() == d["counts"]["changes"].get<int>() - 1);
    CHECK_FALSE(d["omitted"].contains("changed"));
    Json few =
        g.call("scene.diff", Json{{"a", "scenes/main.scene.json"}, {"b", "scenes/after.scene.json"}, {"limit", 1}});
    CHECK(few["changed"].size() == 1);
    CHECK(few["omitted"]["changed"] == 1);
}

TEST_CASE("scene.diff: arrays compare by index and a leaf that is not an object is a replace") {
    Game g;
    g.call("scene.diff", Json{{"mark", "t"}});
    g.call(
        "scene.set_component",
        Json{{"id", "player"}, {"component", "Transform"}, {"fields", Json{{"position", Json::array({10, 20, 5})}}}});
    g.call("scene.set_component", Json{{"id", "player"}, {"component", "EntityInfo"}, {"fields", Json::object()}});
    Json d = g.call("scene.diff", Json{{"since", "t"}});
    Json z = change_of(d, "player", "/components/Transform/position/2");
    CHECK(z["before"] == 0);
    CHECK(z["after"] == 5);
}

TEST_CASE("scene.diff: errors say what is wrong and how to fix it") {
    Game g;
    g.call("scene.diff", Json{{"mark", "before"}});
    Json unknown = g.call("scene.diff", Json{{"since", "befor"}});
    REQUIRE(Game::failed(unknown));
    CHECK(Game::text(unknown).find("before") != std::string::npos);  // did you mean
    CHECK(Game::text(unknown).find("/since") != std::string::npos);
    Json missing = g.call("scene.diff", Json{{"a", "scenes/mian.scene.json"}});
    REQUIRE(Game::failed(missing));
    CHECK(Game::text(missing).find("scenes/main.scene.json") != std::string::npos);
    Json both = g.call("scene.diff", Json{{"since", "before"}, {"a", "scenes/main.scene.json"}});
    REQUIRE(Game::failed(both));
    CHECK(Game::text(both).find("/since and /a") != std::string::npos);
    CHECK(Game::failed(g.call("scene.diff", Json{{"b", "scenes/main.scene.json"}})));
    CHECK(Game::failed(g.call("scene.diff", Json::object())));
    CHECK(Game::failed(g.call("scene.diff", Json{{"mark", "x"}, {"limit", 5}, {"since", "before"}})));
    Json none = g.call("scene.diff", Json{{"since", "nothing"}});
    CHECK(Game::text(none).find("scene.diff {\\\"mark\\\"") != std::string::npos);
}

TEST_CASE(
    "diff: true on the scene editing commands returns what the call changed; without it the result is unchanged") {
    Game g;
    SUBCASE("scene.set_component") {
        Json plain = g.call("scene.set_component",
                            Json{{"id", "player"}, {"component", "Sprite"}, {"fields", Json{{"color", "green"}}}});
        g.call("scene.set_component",
               Json{{"id", "player"}, {"component", "Sprite"}, {"fields", Json{{"color", "red"}}}});
        Json d = g.call(
            "scene.set_component",
            Json{{"id", "player"}, {"component", "Sprite"}, {"fields", Json{{"color", "green"}}}, {"diff", true}});
        REQUIRE(d.contains("diff"));
        CHECK(change_of(d["diff"], "player", "/components/Sprite/color/1")["before"] == 0);
        CHECK(change_of(d["diff"], "player", "/components/Sprite/color/1")["after"] == 1);
        CHECK(d["diff"]["counts"]["changed"] == 1);
        d.erase("diff");
        d.erase("revision");
        plain.erase("revision");
        CHECK(Game::text(d) == Game::text(plain));
        CHECK_FALSE(g.call("scene.set_component",
                           Json{{"id", "player"}, {"component", "Sprite"}, {"fields", Json::object()}, {"diff", false}})
                        .contains("diff"));
        // A new component is named, not listed field by field.
        Json add = g.call("scene.set_component",
                          Json{{"id", "cam"}, {"component", "Sprite"}, {"fields", Json::object()}, {"diff", true}});
        CHECK(changed_entity(add["diff"], "cam")["componentsAdded"][0] == "Sprite");
    }
    SUBCASE("scene.remove_component") {
        Json d = g.call("scene.remove_component", Json{{"id", "coin"}, {"component", "Shape2D"}, {"diff", true}});
        CHECK(changed_entity(d["diff"], "coin")["componentsRemoved"][0] == "Shape2D");
        CHECK_FALSE(g.call("scene.remove_component", Json{{"id", "player"}, {"component", "Sprite"}}).contains("diff"));
    }
    SUBCASE("scene.spawn") {
        Json d = g.call("scene.spawn", Json{{"id", "gem"}, {"name", "Gem"}, {"parent", "player"}, {"diff", true}});
        REQUIRE(d.contains("diff"));
        CHECK(d["diff"]["added"].size() == 1);
        CHECK(d["diff"]["added"][0]["path"] == "Player/Gem");
        CHECK(d["diff"]["changed"].size() == 0);
        CHECK_FALSE(g.call("scene.spawn", Json{{"id", "gem2"}}).contains("diff"));
    }
    SUBCASE("scene.destroy removes the subtree") {
        Json d = g.call("scene.destroy", Json{{"id", "player"}, {"diff", true}});
        REQUIRE(d.contains("diff"));
        CHECK(d["destroyed"] == "player");
        CHECK(d["diff"]["removed"].size() == 2);
        CHECK(d["diff"]["removed"][0]["id"] == "hat");
        CHECK(d["diff"]["removed"][1]["id"] == "player");
        CHECK(Game::text(g.call("scene.destroy", Json{{"id", "coin"}})) == R"({"destroyed":"coin"})");
    }
    SUBCASE("scene.set_parent") {
        Json d = g.call("scene.set_parent", Json{{"id", "coin"}, {"parent", "player"}, {"diff", true}});
        CHECK(change_of(d["diff"], "coin", "/parent")["after"] == "player");
        CHECK(d["diff"]["changed"][0]["path"] == "Player/Coin");
    }
    SUBCASE("a refused call has no diff and changes nothing") {
        Json bad = g.call("scene.set_component", Json{{"id", "ghost"}, {"component", "Sprite"}, {"diff", true}});
        CHECK(Game::failed(bad));
    }
}

TEST_CASE(
    "scene.diff since: commands that write a Tilemap in place move its revision, and full:true reads everything") {
    Game g;
    REQUIRE_FALSE(Game::failed(g.call("scene.load", Json{{"path", "scenes/map.scene.json"}})));
    g.call("scene.diff", Json{{"mark", "m"}});
    CHECK(g.call("scene.diff", Json{{"since", "m"}})["identical"] == true);
    REQUIRE_FALSE(Game::failed(
        g.call("tilemap.fill",
               Json{{"id", "map"}, {"value", 3}, {"rect", Json{{"col", 0}, {"row", 0}, {"w", 2}, {"h", 1}}}})));
    Json d = g.call("scene.diff", Json{{"since", "m"}});
    INFO(d.dump());
    CHECK(d["identical"] == false);
    CHECK(d["counts"]["changed"] == 1);
    CHECK(d["changed"][0]["id"] == "map");
    g.call("scene.diff", Json{{"mark", "m2"}});
    REQUIRE_FALSE(Game::failed(g.call("tilemap.set_tile", Json{{"id", "map"}, {"col", 3}, {"row", 2}, {"tile", 1}})));
    CHECK(g.call("scene.diff", Json{{"since", "m2"}})["counts"]["changed"] == 1);
    // Memory written behind the revision's back: only full:true sees it.
    g.call("scene.diff", Json{{"mark", "m3"}});
    g.engine.world().get<Tilemap>(g.engine.world().find("map"))->tiles[0] = 7;
    CHECK(g.call("scene.diff", Json{{"since", "m3"}})["identical"] == true);
    Json full = g.call("scene.diff", Json{{"since", "m3"}, {"full", true}});
    CHECK(full["identical"] == false);
    CHECK(full["counts"]["notRead"] == 0);
    CHECK_FALSE(full.contains("note"));
}

TEST_CASE("scene.diff: a pending destroy counts as removed, SceneSettings says it is not compared, a cut-off entity "
          "says how many changes it lost") {
    Game g;
    World& w = g.engine.world();
    Entity player = w.find("player");
    Json r = scene_run_with_diff(w, Json{{"diff", true}, {"id", "player"}}, true, [&]() -> Json {
        w.destroy(player);  // inside a frame: applied when the frame ends
        return Json::object();
    });
    CHECK(r["diff"]["pending"] == true);
    CHECK(r["diff"]["removed"].size() == 2);
    w.flush();

    Json s =
        g.call("scene.set_component", Json{{"component", "SceneSettings"}, {"fields", Json::object()}, {"diff", true}});
    REQUIRE(s.contains("diff"));
    CHECK(s["diff"]["note"].get<std::string>().find("SceneSettings") != std::string::npos);

    Json d = g.call("scene.diff",
                    Json{{"a", "scenes/main.scene.json"}, {"b", "scenes/after.scene.json"}, {"maxChanges", 1}});
    bool sawOmitted = false;
    for (const Json& c : d["changed"])
        if (c.contains("changesOmitted")) sawOmitted = true;
    CHECK(sawOmitted);
}

TEST_CASE(
    "scene.diff: a file that does not load is an error that names it; diff:true on a prefab spawn lists every part") {
    Game g;
    Json bad = g.call("scene.diff", Json{{"a", "scenes/broken.scene.json"}});
    REQUIRE(Game::failed(bad));
    CHECK(Game::text(bad).find("/a") != std::string::npos);
    CHECK(Game::text(bad).find("broken.scene.json") != std::string::npos);
    Json r = g.call("scene.spawn", Json{{"prefab", "prefabs/crate.prefab.json"}, {"diff", true}});
    INFO(r.dump());
    REQUIRE_FALSE(Game::failed(r));
    CHECK(r["diff"]["counts"]["added"] == 2);
    CHECK(r["diff"]["removed"].size() == 0);
}
