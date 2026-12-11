// dialogue.start, .advance, .choose, .stop, .state, .set, .snapshot and .resume, the DialogueRunner autostart, the game events, the
// translation and voice of a line, and the record of the lines shown (Engine::dialogue_seen). Headless: the dialogue moves only when the
// calls say so, so nothing here depends on the machine's speed. This executable does not link fa_authoring.
#include <doctest.h>

#include <algorithm>
#include <filesystem>
#include <fstream>

#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/play_session.h"
#include "fa/scene/components.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1", "name": "Dialogue Test", "id": "com.example.dialogue", "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180 },
  "localization": { "defaultLanguage": "en", "languages": ["en", "es"] }
})";

const char* kScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "cam", "components": { "Camera": {} } },
    { "id": "elder", "name": "elder", "components": { "DialogueRunner": { "file": "assets/dialogue/elder.dialogue" } } }
  ]
})";

const char* kElder = R"(@start greeting
@var gold = 10
@var name = "traveler"

== greeting
elder: Welcome, {name}. You have {gold} coins. #id:a00001
: A cold wind blows. #id:a00002
* Who are you? #id:c00001
    -> who
* [enable $gold >= 20 else "Not enough gold."] Buy a drink. #id:c00002
    set $gold -= 20
* Leave. #id:c00003
    -> end
call done($gold)

== who
elder: I am the elder. #id:a00003
-> end
)";

const char* kEs =
    R"({ "$name": "Espanol", "dialogue": { "elder": { "a00001": "Bienvenido, {name}. Tienes {gold} monedas." } } })";

struct Game {
    stdfs::path dir;
    Engine engine;

    explicit Game(const std::string& name, const char* scene = kScene) {
        dir = fs::make_temp_dir("fa_dialogue_test_" + name).value();
        write("factoria.json", kProject);
        write("scenes/main.scene.json", scene);
        write("assets/dialogue/elder.dialogue", kElder);
        write("locales/en.json", R"({ "$name": "English" })");
        write("locales/es.json", kEs);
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
    std::vector<std::string> events(const std::string& prefix = "dialogue.") {
        std::vector<std::string> out;
        for (const GameEvent& e : engine.world().events().game)
            if (e.name.rfind(prefix, 0) == 0) out.push_back(e.name);
        return out;
    }
    const GameEvent* last(const std::string& name) {
        const auto& g = engine.world().events().game;
        for (auto it = g.rbegin(); it != g.rend(); ++it)
            if (it->name == name) return &*it;
        return nullptr;
    }
    std::string message(const Json& r) { return r.contains("error") ? r["error"].dump() : std::string(); }
};

}  // namespace

TEST_CASE("dialogue commands: every one is documented, closed and in the player") {
    Game g("docs");
    for (const char* name : {"dialogue.start", "dialogue.advance", "dialogue.choose", "dialogue.stop", "dialogue.state",
                             "dialogue.set", "dialogue.snapshot", "dialogue.resume"}) {
        INFO(name);
        const CommandInfo* info = g.engine.commands().info(name);
        REQUIRE(info != nullptr);
        CHECK(info->description.find("Example") != std::string::npos);
        CHECK(info->category == "game");
        CHECK(info->inputSchema["additionalProperties"] == false);
        for (auto it = info->inputSchema["properties"].begin(); it != info->inputSchema["properties"].end(); ++it)
            CHECK_MESSAGE(it.value().contains("description"), it.key());
    }
    CHECK(g.engine.commands().info("dialogue.snapshot")->readOnly);
    CHECK(g.engine.commands().info("dialogue.state")->readOnly);
    CHECK_FALSE(g.engine.commands().info("dialogue.start")->readOnly);
}

TEST_CASE("dialogue commands: a conversation from start to the end, with its events") {
    Game g("play");
    Json r = g.call("dialogue.start", Json{{"entity", "elder"}});
    REQUIRE_MESSAGE(!r.contains("error"), g.message(r));
    CHECK(r["state"] == "line");
    CHECK(r["line"]["text"] == "Welcome, traveler. You have 10 coins.");
    CHECK(r["line"]["key"] == "dialogue.elder.a00001");
    CHECK(g.events() == std::vector<std::string>{"dialogue.started", "dialogue.node", "dialogue.line"});
    CHECK(g.last("dialogue.line")->data["entity"] == "elder");

    r = g.call("dialogue.advance");  // the only runner, no entity needed
    REQUIRE_MESSAGE(!r.contains("error"), g.message(r));
    r = g.call("dialogue.advance");
    CHECK(r["state"] == "choices");
    REQUIRE(r["choices"].size() == 3);
    CHECK(r["choices"][1]["enabled"] == false);
    CHECK(r["choices"][1]["reason"] == "Not enough gold.");

    CHECK(g.call("dialogue.set", Json{{"name", "gold"}, {"value", 25}})["choices"][1]["enabled"] == true);
    r = g.call("dialogue.choose", Json{{"index", 1}});
    REQUIRE_MESSAGE(!r.contains("error"), g.message(r));
    CHECK(r["variables"]["gold"] == 5);
    CHECK(r["state"] == "ended");  // "call done" then the end of the node
    CHECK(g.last("dialogue.call")->data["name"] == "done");
    CHECK(g.last("dialogue.call")->data["args"] == Json::parse("[5]"));
    CHECK(g.last("dialogue.ended")->data["reason"] == "end");

    r = g.call("dialogue.start", Json{{"node", "who"}, {"variables", Json{{"name", "Ana"}}}});
    CHECK(r["node"] == "who");
    CHECK(r["variables"]["name"] == "Ana");
    r = g.call("dialogue.stop");
    CHECK(r["state"] == "ended");
    CHECK(g.last("dialogue.ended")->data["reason"] == "stopped");
}

TEST_CASE("dialogue commands: errors name the cause and the fix") {
    Game g("errors");
    Json r = g.call("dialogue.advance");
    CHECK(g.message(r).find("not running") != std::string::npos);
    CHECK(g.message(r).find("dialogue.start") != std::string::npos);
    r = g.call("dialogue.start", Json{{"entity", "ghost"}});
    CHECK(r.contains("error"));
    r = g.call("dialogue.start", Json{{"entity", "cam"}});
    CHECK(g.message(r).find("no DialogueRunner") != std::string::npos);
    CHECK(g.message(g.call("dialogue.start", Json{{"node", "wh0"}})).find("who") != std::string::npos);
    g.call("dialogue.start");
    g.call("dialogue.advance");
    g.call("dialogue.advance");
    r = g.call("dialogue.choose", Json{{"index", 7}});
    CHECK(g.message(r).find("0..2") != std::string::npos);
    r = g.call("dialogue.choose", Json{{"index", 1}});
    CHECK(g.message(r).find("Not enough gold.") != std::string::npos);
    r = g.call("dialogue.choose", Json::object());
    CHECK(g.message(r).find("`index` or `id`") != std::string::npos);
    r = g.call("dialogue.choose", Json{{"index", 0}, {"id", "c00001"}});
    CHECK(g.message(r).find("not both") != std::string::npos);
    r = g.call("dialogue.choose", Json{{"index", -1}});
    CHECK(r.contains("error"));
    r = g.call("dialogue.set", Json{{"name", "glod"}, {"value", 1}});
    CHECK(g.message(r).find("gold") != std::string::npos);
    r = g.call("dialogue.choose", Json{{"id", "c00001"}});
    CHECK(!r.contains("error"));
}

TEST_CASE("dialogue commands: a file with an error is reported with file, line and column, and changes nothing") {
    Game g("broken");
    g.write("assets/dialogue/bad.dialogue", "== a\nx: hi #id:l00001\n  ???\n");
    Json r = g.call("dialogue.start", Json{{"path", "assets/dialogue/bad.dialogue"}});
    REQUIRE(r.contains("error"));
    const std::string m = g.message(r);
    CHECK(m.find("assets/dialogue/bad.dialogue:") != std::string::npos);
    // The runner of the scene keeps its file; the one made for the bad call is gone.
    CHECK(g.engine.world().get<DialogueRunner>(g.engine.world().find_by_id("elder"))->file ==
          "assets/dialogue/elder.dialogue");
    CHECK(g.call("dialogue.state")["file"] == "assets/dialogue/elder.dialogue");
}

TEST_CASE(
    "dialogue commands: a refused start leaves the running conversation alone; a start over it ends it as stopped") {
    Game g("restart");
    g.write("assets/dialogue/bad.dialogue", "== a\nx: hi #id:l00001\n  ???\n");
    REQUIRE(g.call("dialogue.start")["state"] == "line");
    const Json before = g.call("dialogue.state");
    auto ended_count = [&g] {
        long n = 0;
        for (const std::string& e : g.events())
            if (e == "dialogue.ended") ++n;
        return n;
    };
    const long endedBefore = ended_count();
    CHECK(g.call("dialogue.start", Json{{"entity", "elder"}, {"path", "assets/dialogue/bad.dialogue"}})
              .contains("error"));
    CHECK(g.call("dialogue.start", Json{{"entity", "elder"}, {"variables", Json{{"nope", 1}}}}).contains("error"));
    CHECK(g.call("dialogue.state") == before);
    CHECK(ended_count() == endedBefore);

    REQUIRE(g.call("dialogue.start", Json{{"entity", "elder"}})["state"] == "line");
    REQUIRE(g.last("dialogue.ended") != nullptr);
    CHECK(g.last("dialogue.ended")->data["reason"] == "stopped");
}

// The DialogueRunner entities that are not about to be destroyed.
static long count_runners(Game& g) {
    long n = 0;
    for (Entity e : g.engine.world().entities_with(&World::type_of<DialogueRunner>()))
        if (g.engine.world().alive(e) && !g.engine.world().pending_destroy(e)) ++n;
    return n;
}

TEST_CASE(
    "dialogue commands: a start that fails while it runs keeps the runner ended and says why; a refused one leaves "
    "nothing behind") {
    Game g("startfail");
    g.write("assets/dialogue/loop.dialogue", "== a\n-> b\n\n== b\n-> a\n");
    g.write("assets/dialogue/bad.dialogue", "== a\nx: hi #id:l00001\n  ???\n");
    const long runners = count_runners(g);

    // Refused before any change: a runner made for the call is gone again.
    CHECK(g.call("dialogue.start", Json{{"path", "assets/dialogue/bad.dialogue"}}).contains("error"));
    CHECK(count_runners(g) == runners);

    // Started and failed while it ran, over a running conversation and on a runner the call made.
    REQUIRE(g.call("dialogue.start", Json{{"entity", "elder"}})["state"] == "line");
    g.engine.world().events().game.clear();
    Json r = g.call("dialogue.start", Json{{"path", "assets/dialogue/loop.dialogue"}});
    REQUIRE(r.contains("error"));
    CHECK(r["state"] == "ended");
    CHECK(r["file"] == "assets/dialogue/loop.dialogue");
    CHECK(r["error"].get<std::string>().find("loop.dialogue") != std::string::npos);
    CHECK(count_runners(g) == runners + 1);
    REQUIRE(g.last("dialogue.ended") != nullptr);
    CHECK(g.last("dialogue.ended")->data["reason"] == "error");
    CHECK(g.call("dialogue.state", Json{{"entity", "elder"}})["state"] ==
          "line");  // the elder's own conversation is untouched

    // Over a running conversation on the same runner: stopped first, then the error; file and node are of the new run.
    REQUIRE(g.call("dialogue.start", Json{{"entity", "elder"}})["state"] == "line");
    g.engine.world().events().game.clear();
    Json r2 = g.call("dialogue.start", Json{{"entity", "elder"}, {"path", "assets/dialogue/loop.dialogue"}});
    REQUIRE(r2.contains("error"));
    CHECK(r2["state"] == "ended");
    CHECK(r2["file"] == "assets/dialogue/loop.dialogue");
    Json st = g.call("dialogue.state", Json{{"entity", "elder"}});
    CHECK(st["state"] == "ended");
    CHECK(st["file"] == "assets/dialogue/loop.dialogue");
    std::vector<std::string> reasons;
    for (const GameEvent& e : g.engine.world().events().game)
        if (e.name == "dialogue.ended") reasons.push_back(e.data["reason"].get<std::string>());
    REQUIRE(reasons.size() == 2);
    CHECK(reasons[0] == "stopped");
    CHECK(reasons[1] == "error");
}

TEST_CASE("dialogue commands: snapshot and resume keep a conversation, the scene file keeps it too") {
    Game g("snap");
    g.call("dialogue.start");
    g.call("dialogue.advance");
    g.call("dialogue.advance");
    Json snap = g.call("dialogue.snapshot");
    REQUIRE(snap.contains("state"));
    CHECK(snap["state"]["state"] == "choices");
    g.call("dialogue.stop");
    CHECK(g.call("dialogue.state")["state"] == "ended");
    g.engine.world().events().game.clear();
    Json r = g.call("dialogue.resume", Json{{"state", snap["state"]}});
    REQUIRE_MESSAGE(!r.contains("error"), g.message(r));
    CHECK(r["state"] == "choices");
    CHECK(g.last("dialogue.choices")->data["resumed"] == true);
    CHECK(g.call("dialogue.snapshot")["state"] == snap["state"]);
    Json bad = snap["state"];
    bad["cursor"] = Json::parse("[40]");
    CHECK(g.message(g.call("dialogue.resume", Json{{"state", bad}})).find("saved position") != std::string::npos);
    CHECK(g.call("dialogue.state")["state"] == "choices");  // the failed resume changed nothing

    // scene.save and scene.load keep the conversation (the state is in the component's reflected fields).
    const std::string path = (g.dir / "scenes/saved.scene.json").generic_string();
    Json saved = g.call("scene.save", Json{{"path", "scenes/saved.scene.json"}});
    REQUIRE_MESSAGE(!saved.contains("error"), g.message(saved));
    Json loaded = g.call("scene.load", Json{{"path", "scenes/saved.scene.json"}});
    REQUIRE_MESSAGE(!loaded.contains("error"), g.message(loaded));
    g.engine.step(1);
    CHECK(g.call("dialogue.state")["state"] ==
          "choices");  // the loaded scene is where it was saved (the re-shown event is in the scene tests)
    CHECK(g.call("dialogue.state")["choices"].size() == 3);
}

TEST_CASE("dialogue commands: autostart begins when the scene runs, once") {
    Game g("autostart", R"({"format":"factoria.scene/1","entities":[
        {"id":"cam","components":{"Camera":{}}},
        {"id":"elder","components":{"DialogueRunner":{"file":"assets/dialogue/elder.dialogue","autostart":true}}}]})");
    g.engine.step(2);
    CHECK(g.call("dialogue.state")["state"] == "line");
    CHECK(g.call("dialogue.state")["node"] == "greeting");
}

TEST_CASE("dialogue commands: the text and the voice follow the language; dialogueSeen records what was shown") {
    Game g("lang");
    g.write("assets/voice/es/elder/a00001.ogg", "x");
    g.write("assets/voice/en/elder/a00002.wav", "x");
    g.engine.dialogue_seen(true);
    Json r = g.call("dialogue.start");
    CHECK(r["line"]["voice"] == "");  // no clip for English a00001
    REQUIRE(!g.call("i18n.set_language", Json{{"language", "es"}}).contains("error"));
    r = g.call("dialogue.state");
    CHECK(r["line"]["text"] == "Bienvenido, traveler. Tienes 10 monedas.");
    CHECK(r["line"]["voice"] == "assets/voice/es/elder/a00001.ogg");
    r = g.call("dialogue.advance");
    CHECK(r["line"]["voice"] == "assets/voice/en/elder/a00002.wav");  // falls back to the default language
    g.call("dialogue.advance");                                       // the choices
    const Json seen = g.engine.dialogue_seen(true);
    REQUIRE(seen.size() == 1);
    CHECK(seen["assets/dialogue/elder.dialogue"] ==
          Json::parse(R"(["a00001","a00002","c00001","c00002","c00002_why","c00003"])"));
    CHECK(g.engine.dialogue_seen(false).empty());  // cleared
}

TEST_CASE("dialogue commands: a play session writes dialogueSeen only when there is something") {
    PlaySession s;
    s.name = "20260101-000000";
    CHECK_FALSE(play_session_json(s).contains("dialogueSeen"));
    s.dialogueSeen = Json::parse(R"({"assets/dialogue/a.dialogue":["x"]})");
    CHECK(play_session_json(s)["dialogueSeen"] == s.dialogueSeen);
}
