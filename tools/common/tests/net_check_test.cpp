// net.check (fa/tooling/net_check.h): what it finds in a project's files, in the traffic of a session of
// play.auto {clients}, and how its command refuses bad arguments. No GPU, no socket.
#include <doctest.h>

#include <string>
#include <vector>

#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/json.h"
#include "fa/runtime/play_auto.h"
#include "fa/tooling/net_check.h"
#include "fa/tooling/tooling.h"
#include "test_helpers.h"

using namespace fa;
using fa::testing::TempDir;

namespace {

struct Game {
    TempDir dir;
    Game() {
        put("factoria.json", R"({"format":"factoria.project/1","name":"Checked","id":"com.example.checked",
            "mainScene":"scenes/main.scene.json","display":{"width":1280,"height":720}})");
    }
    void put(const std::string& rel, const std::string& text) const {
        REQUIRE(fs::write_text(fs::path_to_utf8(dir.path / fs::path_from_utf8(rel)), text).ok());
    }
    Json check(const std::string& session = {}) const {
        NetCheckOptions options;
        options.session = session;
        auto result = net_check(dir.str(), options);
        REQUIRE_MESSAGE(result.ok(), (result.ok() ? std::string() : result.error().message));
        return result.value();
    }
};

// The findings of one kind.
std::vector<Json> of(const Json& result, const std::string& kind) {
    std::vector<Json> out;
    for (const Json& f : result["findings"])
        if (f["kind"] == kind) out.push_back(f);
    return out;
}

std::string text(const Json& finding, const char* key) { return finding.value(key, std::string()); }

}  // namespace

TEST_CASE("net.check: what the files already say is found, and what is right is left alone") {
    Game game;
    game.put("scenes/main.scene.json", R"({"format":"factoria.scene/1","entities":[
        {"id":"cam","components":{"Camera":{"orthoSize":300}}},
        {"id":"crate","components":{"Transform":{},"Networked":{},"Script":{"path":"scripts/mover.js"}}},
        {"id":"door","components":{"Transform":{},"Networked":{},"Script":{"path":"scripts/door.js"}}},
        {"id":"short","components":{"Transform":{},"Networked":{"distance":200}}},
        {"id":"long","components":{"Transform":{},"Networked":{"distance":2000}}},
        {"id":"shop","components":{"Script":{"path":"scripts/shop.js"}}}]})");
    game.put("scripts/mover.js", R"(import { Behaviour } from "factoria";
export default class Mover extends Behaviour {
  onUpdate(dt) {
    this.entity.position.x += 10 * dt;
  }
}
)");
    game.put("scripts/door.js", R"(import { Behaviour, net } from "factoria";
export default class Door extends Behaviour {
  onFixedUpdate() {
    if (!net.isServer) return;
    this.entity.position.y += 1;
  }
}
)");
    game.put("scripts/shop.js", R"(import { Behaviour, game, net, world } from "factoria";
// this.coins = 0; (a comment writes nothing)
export default class Shop extends Behaviour {
  static runsOn = "server";
  static calls = {
    buy: { from: "any", perSecond: 2 },
    hello: { from: "any" },
    spend: { from: "owner" },
    forgotten: {},
  };
  buy(args) { this.playerCoins += args.amount; }
  hello() { const score = 1; this.greeted = score === 1; }
  spend() { this.coins -= 1; }
  onStart() {
    net.on("taunt", { from: "any" }, (args) => { game.score = args.score; });
    world.spawnPrefab("prefabs/loot.prefab.json");
    this.call("buy", {});
    this.call("hello");
    this.call("spend");
    net.call("taunt", {});
  }
}
)");
    game.put("prefabs/loot.prefab.json",
             R"({"format":"factoria.prefab/1","entity":{"name":"Loot","components":{"Transform":{},"Sprite":{}}}})");

    const Json result = game.check();
    CAPTURE(result.dump(2));

    const auto foreign = of(result, "foreignWrite");
    REQUIRE(foreign.size() == 1);  // the door asks who it is
    CHECK(text(foreign[0], "file") == "scripts/mover.js");
    CHECK(text(foreign[0], "field") == "Transform.position");
    CHECK(foreign[0].value("line", 0) == 4);

    const auto open = of(result, "openCall");
    REQUIRE(open.size() == 2);  // not the greeting, not the owner's
    CHECK(text(open[0], "field") == "buy");
    CHECK(text(open[0], "why").find("playerCoins") != std::string::npos);
    CHECK(text(open[1], "field") == "taunt");

    const auto spawned = of(result, "unseenSpawn");
    REQUIRE(spawned.size() == 1);
    CHECK(text(spawned[0], "field") == "prefabs/loot.prefab.json");

    const auto shorter = of(result, "shortRelevance");
    REQUIRE(shorter.size() == 1);
    CHECK(text(shorter[0], "entity") == "short");
    CHECK(text(shorter[0], "file") == "scenes/main.scene.json");

    const auto unused = of(result, "unusedCall");
    REQUIRE(unused.size() == 1);
    CHECK(text(unused[0], "field") == "forgotten");

    for (const Json& f : result["findings"]) {
        CHECK_FALSE(text(f, "why").empty());
        CHECK_FALSE(text(f, "fix").empty());
    }
    CHECK(result["total"] == result["findings"].size());
    CHECK(result["checked"]["scripts"] == 3);
    CHECK(result.dump() == game.check().dump());  // the same order every time
}

TEST_CASE("net.check: the traffic of a session, the differences and the desync") {
    Game game;
    game.put("scenes/main.scene.json", R"({"format":"factoria.scene/1","entities":[
        {"id":"crate","components":{"Transform":{},"Networked":{}}}]})");
    game.put(".factoria/sessions/s1/session.json", R"({"format":"factoria.playsession/1","auto":{"net":{
        "server":{"desync":"tick 40: the machines computed different states"},
        "differences":[{"client":1,"entity":"crate","field":"Script.open"}],
        "traffic":{"seconds":10,"clients":2,"unseen":[{"name":"Loot","count":3}],"entities":[
          {"entity":"crate","fields":[
            {"field":"Transform.position","bytes":90000,"samples":600,"changes":599,"range":400,"step":0.002},
            {"field":"Transform.rotation","bytes":10,"samples":600,"changes":599,"range":0.001,"step":0.0055},
            {"field":"Script.far","bytes":0,"samples":600,"changes":5,"range":1,"step":0},
            {"field":"Script.fixed","bytes":3,"samples":600,"changes":0,"range":0,"step":0},
            {"field":"Script.slot","bytes":3,"samples":600,"changes":0,"range":0,"step":0}]},
          {"entity":"e7","name":"Loot","fields":[
            {"field":"Script.slot","bytes":9,"samples":600,"changes":2,"range":3,"step":0},
            {"field":"Script.fixed","bytes":3,"samples":600,"changes":0,"range":0,"step":0}]}]}}}})");

    const Json result = game.check("s1");
    CAPTURE(result.dump(2));
    CHECK(result["checked"]["session"] == "s1");
    REQUIRE(result["findings"].size() == 7);
    // What breaks the game first, what only costs after it.
    const char* kinds[] = {"desync",     "foreignWrite", "unseenSpawn", "overBudget",
                           "noisyField", "idleField",    "unsentField"};
    for (std::size_t i = 0; i < 7; ++i) CHECK(result["findings"][i]["kind"] == kinds[i]);
    CHECK(text(result["findings"][1], "field") == "Script.open");
    CHECK(text(result["findings"][3], "entity") == "crate");
    CHECK(text(result["findings"][3], "field") == "Transform.position");
    CHECK(text(result["findings"][4], "field") == "Transform.rotation");
    // Script.slot moved on one of the two, so only the field that moved nowhere is idle, once.
    CHECK(text(result["findings"][5], "field") == "Script.fixed");
    CHECK(result["findings"][5]["severity"] == "info");
    CHECK(text(result["findings"][5], "why").find("crate, e7") != std::string::npos);

    NetCheckOptions options;
    options.session = "s1";
    options.budgetBytesPerSecond = 1e6;
    options.maxFindings = 2;
    const auto limited = net_check(game.dir.str(), options);
    REQUIRE(limited.ok());
    CHECK(limited.value()["findings"].size() == 2);
    CHECK(limited.value()["total"] == 6);  // nothing is over that budget
}

TEST_CASE("net.check: a session file of the wrong shape and a name that is a path are refused or ignored") {
    Game game;
    game.put(".factoria/sessions/odd/session.json",
             R"({"auto":{"net":{"server":7,"differences":[1,{"field":3}],"traffic":{"seconds":"x","clients":-4,
                "unseen":{},"entities":[null,{"entity":5,"fields":{}},{"fields":[7,{"bytes":"many"}]}]}}}})");
    CHECK(game.check("odd")["findings"].is_array());

    game.put(".factoria/sessions/alone/session.json", R"({"auto":{}})");
    for (const char* name : {"alone", "missing", "../odd", "..", "a\\b"}) {
        NetCheckOptions options;
        options.session = name;
        const auto refused = net_check(game.dir.str(), options);
        CAPTURE(name);
        REQUIRE_FALSE(refused.ok());
        CHECK(refused.error().message.find("/session") != std::string::npos);
        CHECK_FALSE(refused.error().hint.empty());
    }

    CommandRegistry registry;
    register_tooling_commands(registry, game.dir.str());
    CHECK(registry.call("net.check", Json::object()).ok);
    for (const char* args : {R"({"budget":0})", R"({"limit":5000})", R"({"session":4})", R"({"sesion":"x"})"}) {
        CAPTURE(args);
        CHECK_FALSE(registry.call("net.check", *parse_json(args)).ok);
    }
}

TEST_CASE("net.check: reads what a real play.auto with a client wrote") {
    Game game;
    game.put("scenes/main.scene.json", R"({"format":"factoria.scene/1","entities":[
        {"id":"cam","components":{"Camera":{}}},
        {"id":"block","components":{"Transform":{},"Script":{"path":"scripts/block.js"},
          "Networked":{"relevance":"always","fields":["Transform.position","Script.still"]}}}]})");
    game.put("scripts/block.js", R"(import { Behaviour, net } from "factoria";
export default class Block extends Behaviour {
  still = 3;
  onFixedUpdate() { if (net.isServer) this.entity.position.x += 1; }
}
)");
    EngineConfig config;
    config.projectDir = game.dir.str();
    config.graphics = false;
    PlayAutoOptions options;
    options.seconds = 3;
    options.stuckSeconds = 3;
    options.screenshots = false;
    options.sessionName = "together";
    options.net.clients = 1;
    const auto played = play_auto(config, options);
    REQUIRE_MESSAGE(played.ok(), (played.ok() ? std::string() : played.error().message));

    const Json result = game.check(played.value()["session"].get<std::string>());
    CAPTURE(result.dump(2));
    CHECK(result["notes"].empty());
    CHECK(of(result, "foreignWrite").empty());
    const auto idle = of(result, "idleField");
    REQUIRE(idle.size() == 1);
    CHECK(text(idle[0], "field") == "Script.still");
    CHECK(text(idle[0], "entity") == "block");
    CHECK(text(idle[0], "file") == "scenes/main.scene.json");
}

TEST_CASE("net.check: a file it cannot read is named with why, and not counted as checked") {
    Game game;
    game.put("scenes/main.scene.json", R"({"format":"factoria.scene/1","entities":[]})");
    game.put("scripts/huge.js", "//" + std::string(1100000, 'x'));
    Json result = game.check();
    CHECK(result["checked"]["scenes"] == 1);
    CHECK(result["checked"]["scripts"] == 0);
    REQUIRE(result["notes"].size() == 3);  // nothing about multiplayer, the unread one, only the files
    CHECK(result["notes"][1].get<std::string>().find("scripts/huge.js: over the 1 MB") != std::string::npos);

    for (int i = 10; i < 20; ++i) game.put("scenes/broken" + std::to_string(i) + ".scene.json", "{\"entities\": [");
    game.put("prefabs/bad.prefab.json", "nope");
    result = game.check();
    CHECK(result["checked"]["scenes"] == 1);
    CHECK(result["checked"]["prefabs"] == 0);
    REQUIRE(result["notes"].size() == 3);
    const std::string note = result["notes"][1].get<std::string>();
    CAPTURE(note);
    CHECK(note.find("prefabs/bad.prefab.json:1:") != std::string::npos);
    CHECK(note.find("scenes/broken10.scene.json:1:") != std::string::npos);
    CHECK(note.find("invalid JSON") != std::string::npos);
    CHECK(note.find("and 4 more") != std::string::npos);  // 12 files, 8 named
    CHECK(note.find(game.dir.str()) == std::string::npos);
}

TEST_CASE("net.check: instances share their prefab, and what one overrides is its own") {
    Game game;
    game.put("prefabs/marker.prefab.json", R"({"format":"factoria.prefab/1","entity":{"name":"Marker",
        "components":{"Networked":{"distance":200,"priority":2}},
        "children":[{"id":"flag","components":{"Networked":{"distance":150}}}]}})");
    game.put("scenes/main.scene.json", R"({"format":"factoria.scene/1","entities":[
        {"id":"cam","components":{"Camera":{"orthoSize":300}}},
        {"id":"near","prefab":"prefabs/marker.prefab.json"},
        {"id":"far","prefab":"prefabs/marker.prefab.json","components":{"Networked":{"distance":2000}}}]})");
    std::vector<std::string> shortOnes;
    for (const Json& f : of(game.check(), "shortRelevance"))
        if (text(f, "file") == "scenes/main.scene.json") shortOnes.push_back(text(f, "entity"));
    CHECK(shortOnes == std::vector<std::string>{"flag", "near"});  // one finding for an id
}

TEST_CASE("net.check: an entity only one side has at the end of a session is a finding") {
    Game game;
    game.put("scenes/main.scene.json", R"({"format":"factoria.scene/1","entities":[
        {"id":"crate","components":{"Networked":{}}}]})");
    game.put(".factoria/sessions/s1/session.json", R"({"auto":{"net":{"differences":[
        {"client":1,"entity":"crate","missing":true},{"client":2,"entity":"crate","missing":true},
        {"client":2,"entity":"ghost","extra":true}]}}})");
    const Json result = game.check("s1");
    CAPTURE(result.dump(2));
    const auto found = of(result, "entityMismatch");
    REQUIRE(found.size() == 2);
    CHECK(text(found[0], "entity") == "ghost");  // no file sorts first
    CHECK(text(found[0], "why").find("client 2 ended with this replicated entity") == 0);
    CHECK_FALSE(text(found[0], "fix").empty());
    CHECK(text(found[1], "entity") == "crate");
    CHECK(text(found[1], "file") == "scenes/main.scene.json");
    CHECK(text(found[1], "why").find("clients 1, 2 ended without this entity") == 0);
    CHECK(text(found[1], "fix").find("server only") != std::string::npos);
}
