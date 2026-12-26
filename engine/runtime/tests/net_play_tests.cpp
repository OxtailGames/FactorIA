// play.auto {clients} (fa/runtime/net_play.h): a server and its clients in one process over links in memory, each with a
// bot and a timeline, and what differs between their worlds. No GPU, no socket, a few game seconds each.
#include <filesystem>
#include <fstream>
#include <string>

#include "doctest.h"
#include "fa/core/fs.h"
#include "fa/core/json.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/net_play.h"
#include "fa/runtime/play_auto.h"
#include "fa/runtime/play_run.h"
#include "fa/script/script.h"
#include "script_arena_env.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

// A block the server moves, and rules of the test's own.
struct SharedProject {
    stdfs::path dir = fs::make_temp_dir("fa_net_play").value();
    explicit SharedProject(const std::string& rules) {
        put("factoria.json", R"({"format":"factoria.project/1","name":"Shared","id":"com.example.shared",
            "mainScene":"scenes/main.scene.json","display":{"width":128,"height":128},
            "input":{"actions":{"move_right":["D"],"jump":["Space"]}}})");
        put("scenes/main.scene.json", R"({"format":"factoria.scene/1","entities":[
            {"id":"cam","components":{"Camera":{}}},
            {"id":"block","components":{"Transform":{"position":[0,0,0]},"Networked":{"relevance":"always"},
              "Script":{"path":"scripts/rules.js"}}}]})");
        put("scripts/rules.js", rules);
    }
    ~SharedProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void put(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    EngineConfig config() const {
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.graphics = false;
        return c;
    }
    Json session_file(const Json& result, const std::string& rel) const {
        auto j = load_json_file(
            (dir / ".factoria" / "sessions" / result["session"].get<std::string>() / rel).generic_string());
        REQUIRE(j.ok());
        return j.value();
    }
};

PlayAutoOptions players(int clients, double seconds = 3) {
    PlayAutoOptions o;
    o.seconds = seconds;
    o.stuckSeconds = seconds;
    o.screenshots = false;
    o.sessionName = "together";
    o.net.clients = clients;
    return o;
}

Json run(const SharedProject& project, const PlayAutoOptions& options) {
    auto result = play_auto(project.config(), options);
    REQUIRE_MESSAGE(result.ok(), (result.ok() ? std::string() : result.error().message));
    return result.value();
}

constexpr const char* kMoving = R"(
import { Behaviour, net } from "factoria";
export default class Block extends Behaviour {
  onFixedUpdate() { if (net.role !== "client") this.entity.position.x += 1; }
}
)";

}  // namespace

TEST_CASE("net play: two clients join a game that never hosts, play on a bad network and end with the server's world") {
    SharedProject project(kMoving);
    project.put("scripts/autoplay.js", R"(
import { game } from "factoria";
game.autoplay((bot) => ({ score: bot.client, actions: bot.rng.chance(0.5) ? ["jump"] : [] }));
)");
    PlayAutoOptions options = players(2);
    options.net.delayMs = 40;
    options.net.jitterMs = 10;
    options.net.loss = 0.02;
    const Json result = run(project, options);
    CAPTURE(result.dump(2));
    CHECK(result["net"]["mode"] == "replicate");
    CHECK(result["net"]["hostedBy"] == "harness");
    CHECK(result["netProblems"].empty());
    CHECK(result["differences"].empty());
    REQUIRE(result["clients"].size() == 2);
    for (int i = 0; i < 2; ++i) {
        const Json& client = result["clients"][static_cast<std::size_t>(i)];
        CHECK(client["client"] == i + 1);
        CHECK(client["joined"] == true);
        CHECK(client["score"] == i + 1);             // bot.client
        CHECK(client["rttMs"].get<double>() >= 60);  // of the bad network, not of the quiet end
        CHECK(client["scriptErrors"].empty());
        const Json mine = project.session_file(result, "client-" + std::to_string(i + 1) + "/session.json");
        CHECK(mine["source"] == "auto");
        CHECK(mine["score"] == i + 1);
    }
    CHECK(result["score"] == 0);
    const Json net = project.session_file(result, "session.json")["auto"]["net"];
    CHECK(net["clients"] == 2);
    // What each replicated field cost and did: what net.check reads.
    CHECK(net["traffic"]["clients"] == 2);
    REQUIRE(net["traffic"]["entities"].size() == 1);
    CHECK(net["traffic"]["entities"][0]["entity"] == "block");
    const Json moved = net["traffic"]["entities"][0]["fields"][0];
    CHECK(moved["field"] == "Transform.position");
    CHECK(moved["bytes"].get<int>() > 0);
    CHECK(moved["changes"].get<int>() > 100);
}

TEST_CASE("net play: the gem scrum example, its own bot on a server and two clients") {
    const stdfs::path copy = fs::make_temp_dir("fa_net_scrum").value();
    std::error_code ec;
    stdfs::copy("examples/gem-scrum", copy, stdfs::copy_options::recursive, ec);
    REQUIRE_FALSE(ec);
    EngineConfig config;
    config.projectDir = fs::path_to_utf8(copy);
    config.graphics = false;
    PlayAutoOptions options = players(2, 10);
    options.net.delayMs = 60;
    options.net.jitterMs = 10;
    options.net.loss = 0.02;
    const auto played = play_auto(config, options);
    REQUIRE_MESSAGE(played.ok(), (played.ok() ? std::string() : played.error().message));
    const Json& result = played.value();
    CAPTURE(result.dump(2));
    CHECK(result["netProblems"].empty());
    CHECK(result["differences"].empty());
    double gems = result["score"].get<double>();
    REQUIRE(result["clients"].size() == 2);
    for (const Json& client : result["clients"]) {
        CHECK(client["joined"] == true);
        CHECK(client["scriptErrors"].empty());
        gems += client["score"].get<double>();
    }
    CHECK(gems >= 1);
    stdfs::remove_all(copy, ec);
}

TEST_CASE("net play: a client whose world is not the server's is told apart, entity and field") {
    SharedProject project(R"(
import { Behaviour, net } from "factoria";
export default class Block extends Behaviour {
  onFixedUpdate() { if (net.role === "client") this.entity.position.y = 500; }
}
)");
    const Json result = run(project, players(1, 1));
    CAPTURE(result.dump(2));
    REQUIRE(result["differences"].size() == 1);
    const Json& d = result["differences"][0];
    CHECK(d["client"] == 1);
    CHECK(d["entity"] == "block");
    CHECK(d["field"] == "Transform.position");
    CHECK(d["clientValue"][1] == 500.0);
    CHECK(d["serverValue"][1] == 0.0);
    REQUIRE(result["netProblems"].size() == 1);
    CHECK(result["netProblems"][0].get<std::string>().find("client 1 differs") == 0);
}

TEST_CASE("net play: the game's own net.host picks the mode, and nothing is opened") {
    ScriptArenaOn arena;
    SharedProject project(R"(
import { Behaviour, net } from "factoria";
export default class Block extends Behaviour {
  onStart() { if (net.role === "off") net.host({ mode: "lockstep", address: "*", players: 4 }); }
  onFixedUpdate() { this.entity.position.x += 1; }
}
)");
    PlayAutoOptions options = players(1, 2);
    options.net.mode = "replicate";
    options.net.delayMs = 20;
    const Json result = run(project, options);
    CAPTURE(result.dump(2));
    CHECK(result["net"]["mode"] == "lockstep");
    CHECK(result["net"]["hostedBy"] == "game");
    CHECK(result["netProblems"].empty());
    const std::string notes = result["net"]["notes"].dump();
    CHECK(notes.find("mode replicate was not used") != std::string::npos);
    CHECK(notes.find("2 players") != std::string::npos);
    CHECK(result["clients"][0]["joined"] == true);
    CHECK(result["clients"][0]["step"].get<int>() > 60);
}

TEST_CASE("net play: a simulation that reads which machine it is on is reported as a desync") {
    ScriptArenaOn arena;
    SharedProject project(R"(
import { Behaviour, net } from "factoria";
export default class Block extends Behaviour {
  onFixedUpdate() { this.entity.position.x += 1 + net.localPeer; }
}
)");
    PlayAutoOptions options = players(1, 4);
    options.net.mode = "rollback";
    const Json result = run(project, options);
    CAPTURE(result.dump(2));
    CHECK(result["net"]["mode"] == "rollback");
    CHECK(result["netProblems"].dump().find("desync") != std::string::npos);
}

TEST_CASE("net play: options that cannot be right are refused before anything starts") {
    const auto message = [](PlayAutoOptions o) {
        const auto wrong = play_auto_options_error(o);
        return wrong.ok() ? std::string() : wrong.error().message;
    };
    CHECK(message(players(9)).find("/clients") == 0);
    CHECK(message(players(-1)).find("/clients") == 0);
    PlayAutoOptions match = players(4);
    match.net.mode = "rollback";
    CHECK(message(match).find("/clients") == 0);
    PlayAutoOptions lossy = players(1);
    lossy.net.loss = 1.0;
    CHECK(message(lossy).find("/net/loss") == 0);
    PlayAutoOptions alone = players(0);
    alone.net.delayMs = 30;
    CHECK(message(alone).find("/clients") == 0);
    CHECK(message(players(0)).empty());
    CHECK(message(players(3)).empty());
}

TEST_CASE("net.testSession: a test steps a server and two clients, plays one of them and compares their worlds") {
    SharedProject project(R"(
import { Behaviour, input, net } from "factoria";
export default class Block extends Behaviour {
  onFixedUpdate() {
    if (net.role !== "client") this.entity.position.x += 1;
  }
}
)");
    project.put("tests/together.test.js", R"(
import { net } from "factoria";
import { test, expect } from "factoria:test";
test("two clients", () => {
  const session = net.testSession({ clients: 2, delayMs: 30 });
  session.step(60);
  expect(session.server.joined).toBe(true);
  expect(session.client(1).status.joined).toBe(true);
  expect(session.client(2).get("block")).not.toBe(null);
  expect(session.client(1).get("nothing")).toBe(null);
  session.client(1).press("jump");
  session.step(10);
  session.client(1).release("jump");
  session.step(30);
  expect(session.client(1).get("block").components.Transform.position[0]).toBeGreaterThan(20);
  expect(session.differences()).toEqual([]);
  expect(() => session.client(3).status).toThrow("client 3 is not in this session");
  expect(() => session.client(1).press("fly")).toThrow("unknown input action");
});
test("the session of the test before is closed", () => {
  expect(net.role).toBe("off");
  const session = net.testSession();
  session.step(5);
  session.close();
  expect(net.role).toBe("off");
  expect(() => session.step(1)).toThrow("closed");
});
test("options that cannot be right", () => {
  expect(() => net.testSession({ clients: 9 })).toThrow("/clients");
  expect(() => net.testSession({ lag: 5 })).toThrow("not an option");
  expect(() => net.testSession({ loss: 2 })).toThrow("/net/loss");
  expect(net.role).toBe("off");
});
)");
    Engine engine;
    std::string error;
    REQUIRE_MESSAGE(engine.init(project.config(), nullptr, &error), error);
    const TestReport report = engine.scripts().run_tests({"tests/together.test.js"});
    CAPTURE(report.to_json().dump(2));
    CHECK(report.passed == 3);
    CHECK(report.failed == 0);
}

TEST_CASE(
    "net.testSession: the clients get the scene's props, and a client's script error fails the test with its name") {
    SharedProject project(R"(
import { Behaviour, game, net } from "factoria";
export default class Block extends Behaviour {
  onFixedUpdate() {
    if (net.role !== "client") this.entity.position.x += 1;
    else if (game.sceneProps().speed === 7) throw new Error("boom with props");
  }
}
)");
    project.put("tests/broken.test.js", R"(
import { net, scene } from "factoria";
import { test, game } from "factoria:test";
test("a client that throws", () => {
  scene.load("scenes/main.scene.json", { speed: 7 });
  game.step(2);
  const session = net.testSession({ clients: 2 });
  session.step(60);
});
)");
    Engine engine;
    std::string error;
    REQUIRE_MESSAGE(engine.init(project.config(), nullptr, &error), error);
    const TestReport report = engine.scripts().run_tests({"tests/broken.test.js"});
    CAPTURE(report.to_json().dump(2));
    REQUIRE(report.cases.size() == 1);
    CHECK_FALSE(report.cases[0].passed);
    CHECK(report.cases[0].message.find("client 1: scripts/rules.js") != std::string::npos);
    CHECK(report.cases[0].message.find("boom with props") != std::string::npos);
}

TEST_CASE("net play: the replay command carries what was asked for") {
    SharedProject project(kMoving);
    PlayAutoOptions options = players(1, 2);
    options.seed = 7;
    options.speed = 2;
    options.stuckSeconds = 1;
    options.useHook = false;
    options.net.delayMs = 40;
    options.net.jitterMs = 5;
    options.net.loss = 0.1;
    EngineConfig config = project.config();
    config.scene = "scenes/main.scene.json";
    const auto result = play_auto(config, options);
    REQUIRE_MESSAGE(result.ok(), (result.ok() ? std::string() : result.error().message));
    const std::string replay = result.value()["replay"].get<std::string>();
    const std::string head = "factoria call play.auto '";
    REQUIRE(replay.starts_with(head));
    REQUIRE(replay.ends_with("'"));
    const auto args = parse_json(replay.substr(head.size(), replay.size() - head.size() - 1));
    REQUIRE(args.ok());
    CHECK(args.value() ==
          *parse_json(R"({"clients":1,"seed":7,"seconds":2,"stuckSeconds":1,"scene":"scenes/main.scene.json",
        "speed":2,"bot":"explorer","screenshots":false,"net":{"delayMs":40,"jitterMs":5,"loss":0.1}})"));
}

TEST_CASE("net play: a test session goes to no lobby and searches no network") {
    SharedProject project(kMoving);
    Engine engine;
    std::string error;
    REQUIRE_MESSAGE(engine.init(project.config(), nullptr, &error), error);
    const auto started = net::net_play_test(engine, Json{{"op", "start"}, {"clients", 1}});
    REQUIRE_MESSAGE(started.ok(), (started.ok() ? std::string() : started.error().message));
    const std::pair<const char*, const char*> calls[] = {
        {"net.lobby.list", "{}"}, {"net.lobby.join", R"({"code":"ABCDEF"})"}, {"net.discover", "{}"}};
    for (const auto& [name, args] : calls) {
        CAPTURE(name);
        const CommandResult refused = engine.commands().call(name, *parse_json(args));
        CHECK_FALSE(refused.ok);
        CHECK(refused.error.dump().find("the test session connects its players itself") != std::string::npos);
    }
    CHECK(net::net_play_test(engine, Json{{"op", "close"}}).ok());
}
