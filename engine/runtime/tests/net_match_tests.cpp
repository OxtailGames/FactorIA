// Matches that run on every machine (docs/design/NETWORK_MATCH.md): rollback and lockstep, a host and its players in one
// process over the memory pair and the network simulator, on a clock the test moves.
#include <doctest.h>

#include <algorithm>
#include <filesystem>
#include <fstream>
#include <map>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/platform/input.h"
#include "fa/platform/net/hub.h"
#include "fa/platform/net/transport.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/replication.h"
#include "fa/scene/components.h"
#include "fa/scene/state_hash.h"
#include "fa/scene/world.h"
#include "fa/script/script.h"
#include "fa_test_paths.h"
#include "script_arena_env.h"
#include "../src/net_internal.h"
#include "../src/net_match.h"

namespace fa::net {
struct ReplicationTestAccess {
    static Replication::State& state(Replication& net) { return *net.s_; }
};
struct MatchTestAccess {
    // The state hash of every comparison the machine still remembers, by step.
    static std::map<std::uint64_t, std::uint64_t> hashes(const NetMatch& m) {
        std::map<std::uint64_t, std::uint64_t> out;
        for (const auto& c : m.checkpoints_) out.emplace(c.step, c.hash);
        return out;
    }
    // How far the match is settled for a machine that has the others' inputs for ten steps more than `player`'s, and is
    // then told that `player` left five steps after the last input it has of it.
    static std::uint64_t settled_after_early_drop(NetMatch& m, int player) {
        const std::uint64_t have = inputs_of(m, player);
        for (int p = 0; p < m.options_.players; ++p) {
            auto& t = m.tracks_[static_cast<std::size_t>(p)];
            while (p != player && t.have() < have + 10) t.frames.push_back(t.frames.back());
        }
        m.drop_player(player, have + 5);
        return m.confirmed();
    }
    static std::uint64_t inputs_of(const NetMatch& m, int player) {
        return m.tracks_[static_cast<std::size_t>(player)].have();
    }
    // A snapshot every fourth step, as a large game takes them.
    static void sparse_snapshots(NetMatch& m) { m.sparseAbove_ = 0; }
    // Host: the machine of `player` says it has none of the others' inputs, as one that never acknowledges them would.
    static void forget_acks(NetMatch& m, int player) {
        for (auto& [id, remote] : m.remotes_)
            if (remote.player == player) remote.acked.fill(0);
        m.watch_players();
    }
};
}  // namespace fa::net

using namespace fa;
using namespace fa::net;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({"format":"factoria.project/1","name":"Match","id":"com.example.match",
  "mainScene":"scenes/ring.scene.json","display":{"width":320,"height":180},
  "input":{"actions":{"left":["A"],"right":["D"],"fire":["Space"]}}})";

const char* kRing = R"({"format":"factoria.scene/1","entities":[
  {"id":"cam","components":{"Camera":{}}},
  {"id":"rules","components":{"Script":{"path":"scripts/rules.js"}}},
  {"id":"p0","components":{"Transform":{"position":[-100,0,0]},"Script":{"path":"scripts/fighter.js"}}},
  {"id":"p1","components":{"Transform":{"position":[100,0,0]},"Script":{"path":"scripts/fighter.js"}}}]})";

const char* kFighter = R"JS(
import { Behaviour, input, world } from "factoria";
export default class Fighter extends Behaviour {
  shots = 0;
  onFixedUpdate(dt) {
    const pad = input.player(this.entity.id === "p0" ? 0 : 1);
    const t = this.entity.transform;
    t.position.x += pad.axis("left", "right") * 120 * dt;
    if (pad.pressed("fire")) {
      this.shots++;
      world.spawnPrefab("prefabs/spark.prefab.json", { position: [t.position.x, 10 + Math.random(), 0] });
    }
  }
}
)JS";

const char* kSpark = R"({"format":"factoria.prefab/1","entity":{"name":"spark","components":{"Transform":{},
  "Script":{"path":"scripts/spark.js"}}}})";

const char* kSparkScript = R"JS(
import { Behaviour } from "factoria";
export default class Spark extends Behaviour {
  age = 0;
  onFixedUpdate(dt) {
    this.entity.transform.position.y += 30 * dt;
    if (++this.age > 40) this.entity.destroy();
  }
}
)JS";

const char* kRules = R"JS(
import { Behaviour, game, net } from "factoria";
export default class Rules extends Behaviour {
  log = "";
  lags = "";
  roll = 0;
  onStart() {
    game.on("netLagging", ({ player }) => { this.lags += player + ";"; });
    game.on("netStart", () => { this.log += "start;"; });
    game.on("netCommand", ({ player, name, args }) => {
      this.log += player + ":" + name + ":" + args.n + ";";
    });
  }
  onFixedUpdate() { this.roll = (this.roll + Math.floor(Math.random() * 1000)) % 100000; }
}
)JS";

struct Project {
    stdfs::path dir;
    Project() {
        dir = fs::make_temp_dir("fa_net_match").value();
        write("factoria.json", kProject);
        write("scenes/ring.scene.json", kRing);
        write("scripts/rules.js", kRules);
        write("scripts/fighter.js", kFighter);
        write("prefabs/spark.prefab.json", kSpark);
        write("scripts/spark.js", kSparkScript);
    }
    ~Project() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void write(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
};

struct Node {
    Engine engine;
    Replication* net = nullptr;

    World& world() { return engine.world(); }
    float x(const std::string& id) { return world().get<Transform>(world().find_by_id(id))->position.x; }
    Json eval(const std::string& code) {
        auto r = engine.commands().call("script.eval", Json::object({{"code", code}}));
        INFO(code << " -> " << r.error.dump());
        REQUIRE(r.ok);
        return r.result["value"];
    }
    std::string log() { return eval("world.find('rules').behaviour.log").get<std::string>(); }
    void hold(const std::string& action, bool down = true) { engine.input().set_action_override(action, down); }
    Json info() {
        auto r = engine.commands().call("net.info", Json::object());
        INFO(r.error.dump());
        REQUIRE(r.ok);
        const auto it = r.result.find("match");
        return it != r.result.end() ? *it : Json::object();
    }
    int stat(const char* name) { return info().value(name, 0); }
    std::map<std::uint64_t, std::uint64_t> hashes() {
        const auto& s = ReplicationTestAccess::state(*net);
        return s.match ? MatchTestAccess::hashes(*s.match) : std::map<std::uint64_t, std::uint64_t>{};
    }
};

struct Rig {
    ScriptArenaOn arena;  // a rollback copies the scripts' memory: a sanitizer build leaves that off
    Project project;
    std::uint64_t now = 0;  // microseconds; a frame is one step of every engine
    std::unique_ptr<Node> server;
    std::vector<std::unique_ptr<Node>> clients;
    MatchOptions match;
    // The players' machines are not the host's twin: what of their configuration and of their engine differs.
    void (*otherConfig)(EngineConfig&) = nullptr;
    void (*otherMachine)(Node&) = nullptr;

    std::unique_ptr<Node> start() {
        auto node = std::make_unique<Node>();
        EngineConfig config;
        config.projectDir = project.dir.generic_string();
        config.headless = true;
        config.graphics = false;
        config.hotReload = false;
        config.jobThreads = "0";
        if (server && otherConfig) otherConfig(config);
        if (!server && hostConfig) hostConfig(config);
        std::string error;
        REQUIRE_MESSAGE(node->engine.init(config, nullptr, &error), error);
        if (server && otherMachine) otherMachine(*node);
        node->net = &Replication::of(node->engine);
        node->net->set_clock([this] { return now; });
        return node;
    }
    // `setup` changes the project before any machine reads it.
    // What of the host's own configuration differs.
    void (*hostConfig)(EngineConfig&) = nullptr;

    explicit Rig(SessionMode mode, int players = 2, void (*setup)(const Project&) = nullptr,
                 void (*host)(EngineConfig&) = nullptr)
        : hostConfig(host) {
        match.mode = mode;
        match.players = players;
        match.seed = 42;
        if (setup) setup(project);
        server = start();
    }

    Node& connect(const Conditions& link = {}, std::uint64_t seed = 1) {
        auto node = start();
        auto [a, b] = make_memory_pair();
        ServerOptions options;
        options.match = match;
        auto hosted = server->net->host(std::move(a), options);
        REQUIRE_MESSAGE(hosted.ok(), (hosted ? std::string() : hosted.error().message));
        REQUIRE(node->net->join(std::move(b)));
        node->engine.net_hub().simulate(link, seed);
        clients.push_back(std::move(node));
        return *clients.back();
    }
    // A third machine that watches. The spectator joins a match that may have run for a while.
    Node& spectate(double delay = 0, const Conditions& link = {}, std::uint64_t seed = 9) {
        auto node = start();
        auto [a, b] = make_memory_pair();
        ServerOptions options;
        options.match = match;
        REQUIRE(server->net->host(std::move(a), options));
        REQUIRE(node->net->join(std::move(b), {}, JoinOptions{true, delay}));
        node->engine.net_hub().simulate(link, seed);
        clients.push_back(std::move(node));
        return *clients.back();
    }
    void step(int frames = 1) {
        for (int i = 0; i < frames; ++i) {
            now += 16'667;
            server->engine.step(1);
            for (auto& client : clients) client->engine.step(1);
        }
    }
    template <class Done>
    bool until(Done done, int cap = 3000) {
        for (int i = 0; i < cap; ++i) {
            if (done()) return true;
            step();
        }
        return done();
    }
    bool running() {
        return server->info().value("running", false) &&
               std::all_of(clients.begin(), clients.end(), [](auto& c) { return c->info().value("running", false); });
    }
    // Both machines still compare the same steps and agree on every one of them.
    void check_same(Node& a, Node& b) {
        const auto theirs = b.hashes();
        int common = 0;
        for (const auto& [step, hash] : a.hashes()) {
            const auto it = theirs.find(step);
            if (it == theirs.end()) continue;
            ++common;
            INFO("step " << step);
            CHECK(it->second == hash);
        }
        CHECK(common > 0);
        CHECK(a.info().value("desync", "") == "");
        CHECK(b.info().value("desync", "") == "");
    }
};

Conditions link_of(int delayMs, double loss) {
    Conditions c;
    c.delayMs = delayMs;
    c.jitterMs = delayMs / 5;
    c.loss = loss;
    return c;
}

// Both fighters walk and shoot, each on its own machine, changing their minds often.
void play(Rig& rig, Node& other, int frames) {
    for (int f = 0; f < frames; ++f) {
        rig.server->hold("right", (f / 23) % 2 == 0);
        rig.server->hold("fire", f % 31 < 3);
        other.hold("left", (f / 17) % 3 != 0);
        other.hold("fire", f % 41 < 3);
        rig.step();
    }
    for (Node* n : {rig.server.get(), &other})
        for (const char* a : {"left", "right", "fire"}) n->hold(a, false);
}

}  // namespace

TEST_CASE("net match: two machines play the same game, over a good and a bad link") {
    for (const SessionMode mode : {SessionMode::Rollback, SessionMode::Lockstep}) {
        for (const auto& [delay, loss] : {std::pair{0, 0.0}, std::pair{60, 0.05}, std::pair{100, 0.2}}) {
            CAPTURE(static_cast<int>(mode));
            CAPTURE(delay);
            CAPTURE(loss);
            Rig rig(mode);
            Node& client = rig.connect(link_of(delay, loss), 11);
            REQUIRE(rig.until([&] { return rig.running(); }));
            play(rig, client, 600);
            rig.step(180);
            rig.check_same(*rig.server, client);
            CHECK(rig.server->stat("step") > 400);
            CHECK(client.stat("step") > 400);
            CHECK(rig.server->x("p0") == doctest::Approx(client.x("p0")));
            CHECK(rig.server->x("p1") == doctest::Approx(client.x("p1")));
            CHECK(rig.server->x("p0") != doctest::Approx(-100.0f));
            CHECK(rig.server->x("p1") != doctest::Approx(100.0f));
            CHECK(rig.server->eval("world.find('p1').behaviour.shots").get<int>() > 5);
            CHECK(client.eval("world.find('p1').behaviour.shots") ==
                  rig.server->eval("world.find('p1').behaviour.shots"));
            INFO(rig.server->info().dump() << client.info().dump());
            if (mode == SessionMode::Rollback && delay > 0) CHECK(rig.server->stat("rollbacks") > 0);
        }
    }
}

TEST_CASE("net match: a player's input moves its own machine after the input delay, and commands reach every machine") {
    Rig rig(SessionMode::Rollback);
    Node& client = rig.connect(link_of(80, 0.0), 2);
    REQUIRE(rig.until([&] { return rig.running(); }));
    rig.step(60);
    const float start = client.x("p1");
    client.hold("left");
    rig.step(rig.match.inputDelay + 2);
    CHECK(client.x("p1") < start);
    client.hold("left", false);
    client.eval("net.command('build', { n: 7 })");
    rig.server->eval("net.command('build', { n: 3 })");
    rig.step(120);
    const std::string log = rig.server->log();
    CHECK(log == client.log());
    CHECK(log.find("start;") == 0);
    CHECK(log.find("0:build:3;") != std::string::npos);
    CHECK(log.find("1:build:7;") != std::string::npos);
}

TEST_CASE("net match: a state that differs is named by entity, component and field") {
    Rig rig(SessionMode::Rollback);
    Node& client = rig.connect(link_of(20, 0.0), 5);
    REQUIRE(rig.until([&] { return rig.running(); }));
    rig.step(45);
    client.world().get<Transform>(client.world().find_by_id("p0"))->position.y += 0.25f;
    std::string text;
    REQUIRE(rig.until(
        [&] {
            if (text.empty()) text = rig.server->info().value("desync", "");
            return !text.empty();
        },
        600));
    INFO(text);
    CHECK(text.find("p0") != std::string::npos);
    CHECK(text.find("Transform") != std::string::npos);
    CHECK(text.find("position") != std::string::npos);
    // The session ends on both, with the reason.
    REQUIRE(rig.until(
        [&] { return rig.server->net->role() == SessionRole::Off && client.net->role() == SessionRole::Off; }));
}

TEST_CASE("net match: a machine with other scripts is refused with the reason") {
    Rig rig(SessionMode::Lockstep);
    auto node = rig.start();
    auto [a, b] = make_memory_pair();
    ServerOptions options;
    options.match = rig.match;
    REQUIRE(rig.server->net->host(std::move(a), options));
    // The host has read the project; this player reads it with one line more.
    rig.project.write("scripts/fighter.js", std::string(kFighter) + "// changed\n");
    REQUIRE(node->net->join(std::move(b)));
    for (int i = 0; i < 120 && node->net->role() != SessionRole::Off; ++i) {
        rig.now += 16'667;
        rig.server->engine.step(1);
        node->engine.step(1);
    }
    CHECK(node->net->role() == SessionRole::Off);
    auto r = node->engine.commands().call("net.info", Json::object());
    REQUIRE(r.ok);
    CHECK(r.result.value("disconnected", "").find("scripts") != std::string::npos);
}

namespace {

Json sync_test(Node& node, const Json& args) {
    auto r = node.engine.commands().call("net.sync_test", args);
    INFO(r.error.dump());
    REQUIRE(r.ok);
    INFO(r.result.dump());
    return r.result;
}

// A script for p0 that does `body` every step.
std::string planted(const std::string& body) {
    return "import { Behaviour, storage } from \"factoria\";\n"
           "export default class Planted extends Behaviour {\n  onFixedUpdate() { " +
           body + " }\n}\n";
}

}  // namespace

TEST_CASE("net sync test: a game that keeps the rules gives the same hash every time, and the scene comes back") {
    Rig rig(SessionMode::Rollback);
    Node& node = *rig.server;
    node.engine.step(3);
    const Json first = sync_test(node, {{"steps", 150}, {"seed", 7}});
    INFO(first.dump());
    CHECK(first["ok"].get<bool>());
    CHECK(first["rollback"]["checked"].get<bool>());
    CHECK(first["rollback"]["ok"].get<bool>());
    CHECK(first["twoRuns"]["ok"].get<bool>());
    CHECK(first["scriptErrors"].empty());
    const Json again = sync_test(node, {{"steps", 150}, {"seed", 7}});
    CHECK(again["finalHash"] == first["finalHash"]);
    CHECK(sync_test(node, {{"steps", 150}, {"seed", 8}})["finalHash"] != first["finalHash"]);
    // What is pressed can be given: nobody pressing and player 1 walking end elsewhere.
    const Json still = sync_test(node, {{"steps", 60}, {"random", false}});
    const Json walking = sync_test(
        node, {{"steps", 60}, {"inputs", Json::array({{{"step", 0}, {"player", 1}, {"actions", {{"right", true}}}}})}});
    CHECK(still["finalHash"] != walking["finalHash"]);
    CHECK(walking["inputs"] == "given");
    // The game that was loaded is loaded again, and can go on.
    node.engine.step(3);
    CHECK(node.x("p1") == doctest::Approx(100.0f));
}

TEST_CASE("net sync test: a state kept outside the game is found and named") {
    Rig rig(SessionMode::Rollback);
    // storage is kept from one run to the next. A step taken back reads what it read the first time, so only the second
    // run finds it.
    rig.project.write("scripts/fighter.js", planted("const n = storage.get(\"n\", 0) + 1; storage.set(\"n\", n);"
                                                    " this.entity.transform.position.y = n;"));
    Node& node = *rig.server;
    const Json out = sync_test(node, {{"steps", 40}});
    INFO(out.dump());
    CHECK_FALSE(out["ok"].get<bool>());
    CHECK(out["rollback"]["ok"].get<bool>());
    REQUIRE_FALSE(out["twoRuns"]["ok"].get<bool>());
    const std::string what = out["twoRuns"]["difference"];
    CHECK(what.find("p0") != std::string::npos);
    CHECK(what.find("component Transform field position") != std::string::npos);
    CHECK(out["likelyReasons"].size() >= 1);
    // The player's own saves were not written.
    CHECK(node.eval("storage.get(\"n\", 0)") == 0);
}

TEST_CASE("net sync test: a run that ends in another scene does not move the start of the next one") {
    Rig rig(SessionMode::Rollback);
    rig.project.write("scenes/after.scene.json", R"({"format":"factoria.scene/1","entities":[]})");
    rig.project.write(
        "scripts/fighter.js",
        "import { Behaviour, scene } from \"factoria\";\n"
        "export default class Leaver extends Behaviour {\n"
        "  onFixedUpdate() { if ((this.n = (this.n || 0) + 1) === 10) scene.load(\"scenes/after.scene.json\"); }\n"
        "}\n");
    Node& node = *rig.server;
    const Json out = sync_test(node, {{"steps", 40}});
    INFO(out.dump());
    CHECK(out["rollback"]["ok"].get<bool>());
    CHECK(out["twoRuns"]["ok"].get<bool>());
    CHECK(node.world().find_by_id("p1") != kNullEntity);
}

TEST_CASE("net sync test: the pointer in the world is the same when a step is run again after the camera moved") {
    Rig rig(SessionMode::Rollback);
    rig.project.write("scripts/fighter.js",
                      "import { Behaviour, camera } from \"factoria\";\n"
                      "export default class Aim extends Behaviour {\n"
                      "  onFixedUpdate() {\n"
                      "    this.entity.transform.position.y = camera.screenToWorld([0, 0])[0];\n"
                      "    if (this.entity.id === \"p0\") camera.main.transform.position.x += 3;\n"
                      "  }\n"
                      "}\n");
    const Json out = sync_test(*rig.server, {{"steps", 30}});
    INFO(out.dump());
    CHECK(out["ok"].get<bool>());
}

TEST_CASE("net sync test: reading the machine's clock inside a step is an error that says what to use") {
    Rig rig(SessionMode::Rollback);
    rig.project.write("scripts/fighter.js", planted("this.entity.transform.position.y = Date.now() % 7;"));
    Node& node = *rig.server;
    const Json out = sync_test(node, {{"steps", 20}});
    INFO(out.dump());
    CHECK_FALSE(out["ok"].get<bool>());
    REQUIRE(out["scriptErrors"].size() >= 1);
    CHECK(out["scriptErrors"][0]["message"].get<std::string>().find("time.elapsed") != std::string::npos);
    // Outside a match the clock is there as always.
    CHECK(node.eval("Date.now() > 1000000 && new Date().getFullYear() > 2000 && performance.now() >= 0").get<bool>());
    CHECK(node.eval("new Date().constructor === Date").get<bool>());
    // The same error a second time: logged once, and still a failed test. So is the calendar.
    CHECK_FALSE(sync_test(node, {{"steps", 20}})["ok"].get<bool>());
    rig.project.write("scripts/fighter.js", "import { Behaviour, game } from \"factoria\";\n"
                                            "export default class Day extends Behaviour {\n"
                                            "  onFixedUpdate() { game.today(); }\n}\n");
    node.engine.scripts().refresh_modules(true);
    const Json day = sync_test(node, {{"steps", 20}});
    REQUIRE(day["scriptErrors"].size() >= 1);
    CHECK(day["scriptErrors"][0]["message"].get<std::string>().find("game.today()") != std::string::npos);
}

TEST_CASE("net sync test: a world with changes its file lacks is refused, and the time scale is given back") {
    Rig rig(SessionMode::Rollback);
    Node& node = *rig.server;
    node.eval("time.scale = 0.5; input.rebind('fire', ['F'])");
    const Json out = sync_test(node, {{"steps", 40}});
    CHECK(out["ok"].get<bool>());
    CHECK(node.eval("time.scale").get<double>() == doctest::Approx(0.5));
    CHECK(node.eval("input.bindings('fire')") == Json::array({"F"}));
    node.eval("world.spawn({ id: 'mine' })");
    auto r = node.engine.commands().call("net.sync_test", Json::object({{"steps", 10}}));
    CHECK_FALSE(r.ok);
    CHECK(r.error.dump().find("scene.save") != std::string::npos);
    CHECK(node.world().find_by_id("mine") != kNullEntity);
    // Saved, the file holds it: the test runs and leaves it there.
    REQUIRE(node.engine.commands().call("scene.save", Json::object({{"includeSpawned", true}})).ok);
    CHECK(sync_test(node, {{"steps", 10}})["ok"].get<bool>());
    CHECK(node.world().find_by_id("mine") != kNullEntity);
}

TEST_CASE("net match: time.scale starts at 1, and what a machine changes outside a step stays its own") {
    Rig rig(SessionMode::Rollback);
    rig.project.write("scripts/rules.js", std::string(kRules) + R"JS(
import { input, world } from "factoria";
const started = Rules.prototype.onStart;
Rules.prototype.onStart = function () {
  started.call(this);
  input.onBack(() => { world.spawn({ id: "menu" }); return true; });
};
)JS");
    rig.otherMachine = [](Node& node) { node.eval("time.scale = 0.25"); };
    Node& client = rig.connect(link_of(20, 0.0), 7);
    REQUIRE(rig.until([&] { return rig.running(); }));
    rig.step(30);
    CHECK(client.eval("time.scale").get<double>() == doctest::Approx(1.0));
    // A rebind made outside the steps (a settings menu of this machine) is not undone by the next one.
    client.eval("input.rebind('fire', ['F'])");
    rig.step(10);
    CHECK(client.eval("input.bindings('fire')") == Json::array({"F"}));
    CHECK(rig.server->eval("input.bindings('fire')") == Json::array({"Space"}));
    // A handler that runs on one machine and changes the world is told about.
    const std::uint64_t before = log_last_seq();
    client.engine.input().on_back();
    rig.step(2);
    int warnings = 0;
    for (const LogEntry& e : recent_logs(4096, LogLevel::Warn, before))
        if (e.message.find("outside the steps") != std::string::npos) ++warnings;
    CHECK(warnings == 1);
    // Leaving gives the machine its own time scale back.
    REQUIRE(client.engine.commands().call("net.leave", Json::object()).ok);
    client.engine.step(2);
    CHECK(client.eval("time.scale").get<double>() == doctest::Approx(0.25));
}

TEST_CASE("net sync test: what it cannot run is refused") {
    Rig rig(SessionMode::Rollback);
    Node& node = *rig.server;
    const auto error = [&](const Json& args) {
        auto r = node.engine.commands().call("net.sync_test", args);
        CHECK_FALSE(r.ok);
        return r.error.dump();
    };
    CHECK(error({{"steps", 0}}).find("steps") != std::string::npos);
    CHECK(error({{"inputs", Json::array({{{"actions", {{"rigth", true}}}}})}}).find("right") != std::string::npos);
    CHECK(error({{"inputs", Json::array({{{"player", 3}}})}}).find("player") != std::string::npos);
    CHECK(error({{"scene", "scenes/none.scene.json"}}).find("none") != std::string::npos);
    // ...and a refused one leaves the game that was there.
    node.engine.step(2);
    CHECK(node.x("p1") == doctest::Approx(100.0f));
}

TEST_CASE("net match: a script has the options of the commands") {
    Rig rig(SessionMode::Rollback);
    const auto why = [node = rig.start()](const std::string& call) {
        return node->eval("(() => { try { " + call + "; return ''; } catch (e) { return String(e.message); } })()")
            .get<std::string>();
    };
    // The command's own refusal, so the script passed the option on.
    CHECK(why("net.host({ spectatorDelay: 1 })").find("spectatorDelay is for a match") != std::string::npos);
    CHECK(why("net.join('127.0.0.1:1', { delay: 1 })").find("delay is for a spectator") != std::string::npos);
    CHECK(why("net.host({ dropSeconds: 3 })").find("dropSeconds is for a match") != std::string::npos);
}

// What the tools write into a project folder while the game is worked on leaves it the same game.
TEST_CASE("net match: a replay saved inside the project plays back, whatever else the tools wrote there") {
    Rig rig(SessionMode::Lockstep);
    Node& client = rig.connect();
    REQUIRE(rig.until([&] { return rig.running(); }));
    play(rig, client, 120);
    const std::uint64_t before = project_folder_data_hash(rig.project.dir);
    for (const char* path : {"replays/final.json", "match.json"}) {
        const auto saved = rig.server->engine.commands().call("net.replay_save", Json::object({{"path", path}}));
        INFO(saved.error.dump());
        REQUIRE(saved.ok);
    }
    rig.project.write("ENGINE_FEEDBACK.json", R"({"entries":[]})");
    rig.project.write("perf.json", "{}");
    rig.project.write("recordings/walk.json", R"({"frames":{},"timing":{}})");
    CHECK(project_folder_data_hash(rig.project.dir) == before);
    const auto saved = rig.server->engine.commands().call("net.replay_save", Json::object());
    REQUIRE(saved.ok);
    auto again = rig.start();
    const auto played = again->net->play(saved.result["replay"]["match"]);
    CHECK_MESSAGE(played.ok(), (played ? std::string() : played.error().message));
    // An atlas with frames is data of the game, and so is a change to a scene.
    rig.project.write("assets/atlas.json", R"({"frames":[],"meta":{}})");
    CHECK(project_folder_data_hash(rig.project.dir) != before);
}

TEST_CASE("net match: a spectator that comes late runs the same match, and the saved replay plays to it") {
    for (const SessionMode mode : {SessionMode::Rollback, SessionMode::Lockstep}) {
        CAPTURE(static_cast<int>(mode));
        Rig rig(mode);
        Node& client = rig.connect(link_of(60, 0.05), 11);
        REQUIRE(rig.until([&] { return rig.running(); }));
        play(rig, client, 250);
        client.eval("net.command('build', { n: 7 })");
        rig.step(30);
        Node& watcher = rig.spectate(0, link_of(40, 0.1));
        int joined = 0;  // what the promise of a script's net.join waits for
        watcher.net->add_listener([&](const NetEvent& e) { joined += e.type == NetEvent::Type::Joined ? 1 : 0; });
        REQUIRE(rig.until([&] { return watcher.info().value("running", false); }));
        CHECK(joined == 1);
        INFO(watcher.engine.commands().call("net.info", Json::object()).result.dump());
        play(rig, client, 250);
        REQUIRE(rig.until([&] { return watcher.stat("step") + 20 >= rig.server->stat("step"); }, 600));
        rig.step(60);
        INFO(watcher.info().dump() << rig.server->info().dump());
        CHECK(watcher.info().value("spectating", false));
        CHECK(watcher.stat("player") == 2);
        CHECK(rig.server->stat("spectators") == 1);
        rig.check_same(*rig.server, watcher);
        CHECK(watcher.log() == rig.server->log());
        CHECK(watcher.eval("world.find('p1').behaviour.shots") == rig.server->eval("world.find('p1').behaviour.shots"));
        const auto command =
            watcher.engine.commands().call("script.eval", Json::object({{"code", "net.command('build', { n: 1 })"}}));
        CHECK_FALSE(command.ok);

        // The replay: every step that was settled, played by a machine with no session.
        const auto saved = rig.server->engine.commands().call("net.replay_save", Json::object());
        INFO(saved.error.dump());
        REQUIRE(saved.ok);
        const Json match = saved.result["replay"]["match"];
        const int steps = match["steps"].get<int>();
        CHECK(steps > 500);
        auto again = rig.start();
        const auto played = again->net->play(match);
        REQUIRE_MESSAGE(played.ok(), (played ? std::string() : played.error().message));
        for (int i = 0; i < steps + 5; ++i) again->engine.step(1);
        INFO(again->info().dump());
        CHECK(again->stat("step") == steps);
        CHECK(again->info().value("desync", "") == "");
        CHECK(again->log() == rig.server->log());
        // The same numbers as the match had at the steps both still remember.
        const auto live = rig.server->hashes();
        int common = 0;
        for (const auto& [step, hash] : again->hashes()) {
            const auto it = live.find(step);
            if (it == live.end()) continue;
            ++common;
            CHECK(it->second == hash);
        }
        CHECK(common > 0);

        // The same inputs on a match that was not this one: the difference is named at its step.
        Json other = match;
        other["seed"] = "7";
        auto wrong = rig.start();
        REQUIRE(wrong->net->play(other));
        for (int i = 0; i < 100; ++i) wrong->engine.step(1);
        CHECK(wrong->info().value("desync", "").find("before step") != std::string::npos);

        other = match;
        other["steps"] = steps + 1;
        auto refused = rig.start();
        CHECK_FALSE(refused->net->play(other));
        other = match;
        other["records"] = match["records"].get<std::string>().substr(0, 400);
        CHECK_FALSE(refused->net->play(other));
        other = match;
        other["data"] = "0000000000000000";
        CHECK_FALSE(refused->net->play(other));
        CHECK(refused->net->play(match));
    }
}

TEST_CASE("net match: a spectator is kept as far behind as was asked, and a replicated session has none") {
    Rig rig(SessionMode::Lockstep);
    Node& client = rig.connect();
    REQUIRE(rig.until([&] { return rig.running(); }));
    Node& watcher = rig.spectate(2.0);
    play(rig, client, 400);
    INFO(watcher.info().dump() << rig.server->info().dump());
    CHECK(watcher.stat("step") > 150);
    CHECK(rig.server->stat("step") - watcher.stat("step") >= 120);
    CHECK(watcher.info().value("desync", "") == "");

    Rig replicated(SessionMode::Replicate);
    Node& viewer = replicated.spectate();
    REQUIRE(replicated.until([&] { return viewer.net->role() == SessionRole::Off; }, 300));
    const auto info = viewer.engine.commands().call("net.info", Json::object());
    CHECK(info.result.value("disconnected", "").find("join it as a player") != std::string::npos);
}

// A strategy game's worth of units, ordered about by commands: the scene and the rules of the two tests below.
const char* kArmy = R"JS(
import { Behaviour, game, world } from "factoria";
export default class Army extends Behaviour {
  targets = [];
  orders = 0;
  onStart() {
    game.on("netCommand", ({ name, args }) => {
      if (name !== "move") return;
      this.orders++;
      for (let i = args.from; i < args.from + args.count; i++) this.targets[i] = [args.x, args.y];
    });
  }
  onFixedUpdate(dt) {
    for (let i = 0; i < 200; i++) {
      const to = this.targets[i];
      if (!to) continue;
      const t = world.find("u" + i).transform;
      const dx = to[0] - t.position.x, dy = to[1] + (i % 10) - t.position.y;
      const far = Math.sqrt(dx * dx + dy * dy);
      if (far > 1) {
        t.position.x += dx / far * 60 * dt;
        t.position.y += dy / far * 60 * dt;
      }
    }
  }
}
)JS";

void army(const Project& project) {
    std::string scene = R"({"format":"factoria.scene/1","entities":[{"id":"cam","components":{"Camera":{}}},
      {"id":"rules","components":{"Script":{"path":"scripts/army.js"}}})";
    for (int i = 0; i < 200; ++i)
        scene += R"(,{"id":"u)" + std::to_string(i) + R"(","components":{"Transform":{"position":[)" +
                 std::to_string((i % 20) * 8 - 80) + "," + std::to_string((i / 20) * 8 - 40) + ",0]}}}";
    project.write("scenes/ring.scene.json", scene + "]}");
    project.write("scripts/army.js", kArmy);
}

TEST_CASE("net match: two hundred units move by a few commands, the same on three machines over a bad link") {
    Rig rig(SessionMode::Lockstep, 3, army);
    Node& second = rig.connect(link_of(80, 0.05), 3);
    Node& third = rig.connect(link_of(150, 0.1), 4);
    REQUIRE(rig.until([&] { return rig.running(); }));
    int sent = 0;
    for (int f = 0; f < 600; ++f) {
        if (f % 60 == 5) {
            Node& who = f % 180 == 5 ? *rig.server : f % 180 == 65 ? second : third;
            who.eval("net.command('move', { from: " + std::to_string((f / 60) * 17) + ", count: 40, x: " +
                     std::to_string(f % 7 * 20 - 60) + ", y: " + std::to_string(f % 5 * 20 - 40) + " })");
            ++sent;
        }
        rig.step();
    }
    rig.step(240);
    for (Node* other : {&second, &third}) {
        rig.check_same(*rig.server, *other);
        CHECK(other->eval("world.find('rules').behaviour.orders").get<int>() == sent);
        for (const char* unit : {"u0", "u57", "u170"}) CHECK(other->x(unit) == doctest::Approx(rig.server->x(unit)));
    }
    CHECK(rig.server->x("u0") != doctest::Approx(-80.0f));
    CHECK(rig.server->stat("step") > 400);
}

TEST_CASE("net match: a player that stops answering is named to the others, then dropped and the match goes on") {
    Rig rig(SessionMode::Lockstep, 3);
    rig.match.dropSeconds = 3;
    Node& second = rig.connect(link_of(20, 0.0), 3);
    rig.connect(link_of(20, 0.0), 4);
    REQUIRE(rig.until([&] { return rig.running(); }));
    rig.step(60);
    std::unique_ptr<Node> frozen = std::move(rig.clients.back());  // nothing steps it any more
    rig.clients.pop_back();
    const int who = frozen->stat("player");
    const std::string lagged = std::to_string(who) + ";";
    rig.step(120);
    CHECK(rig.server->eval("world.find('rules').behaviour.lags").get<std::string>() == lagged);
    CHECK(second.eval("world.find('rules').behaviour.lags").get<std::string>() == lagged);
    const int stalled = rig.server->stat("step");
    rig.step(300);
    INFO(rig.server->info().dump() << second.info().dump());
    CHECK(rig.server->info().value("dropped", Json::array()) == Json::array({who}));
    CHECK(second.info().value("dropped", Json::array()) == Json::array({who}));
    CHECK(rig.server->stat("step") > stalled + 100);
    CHECK(rig.server->net->peers().size() == 1);  // the dropped one has left the session, not only the match
    rig.check_same(*rig.server, second);
}

TEST_CASE("net match: without an input delay both modes run") {
    for (const SessionMode mode : {SessionMode::Rollback, SessionMode::Lockstep}) {
        CAPTURE(static_cast<int>(mode));
        Rig rig(mode);
        rig.match.inputDelay = 0;
        Node& client = rig.connect(link_of(20, 0.0), 2);
        REQUIRE(rig.until([&] { return rig.running(); }));
        play(rig, client, 200);
        rig.step(30);
        CHECK(rig.server->stat("step") > 100);
        CHECK(client.stat("step") > 100);
        rig.check_same(*rig.server, client);
    }
}

// The host has to keep every input a player has not acknowledged, so one that never does cannot stay.
TEST_CASE("net match: a player that takes none of the others' inputs is dropped") {
    Rig rig(SessionMode::Rollback);
    Node& client = rig.connect();
    REQUIRE(rig.until([&] { return rig.running(); }));
    rig.step(1300);
    CHECK(rig.server->info().value("dropped", Json::array()).empty());
    MatchTestAccess::forget_acks(*ReplicationTestAccess::state(*rig.server->net).match, 1);
    CHECK(rig.server->info().value("dropped", Json::array()) == Json::array({1}));
    rig.step(10);  // up to the step it left at: the same on every machine
    CHECK(rig.server->net->peers().empty());
    CHECK(rig.until([&] { return client.net->role() == SessionRole::Off; }, 600));
}

// A call that only a changed client would send: it would run on the host and on nobody else.
TEST_CASE("net match: a call sent by a client during a match runs nowhere") {
    Rig rig(SessionMode::Lockstep);
    Node& client = rig.connect();
    REQUIRE(rig.until([&] { return rig.running(); }));
    int calls = 0;
    rig.server->net->register_call("score", CallSpec{}, [&](const RemoteCall&) { ++calls; });
    auto& state = ReplicationTestAccess::state(*client.net);
    BitWriter call;
    write_call(call, Msg::Call, "score", "1", NetRef{});
    REQUIRE(state.send(state.links.front(), state.client->server, call, Delivery::ReliableOrdered, kWorldChannel));
    rig.step(30);
    CHECK(calls == 0);
    CHECK(rig.server->net->peers().size() == 1);
}

// The host settles that a player left as soon as it leaves; a machine on a bad link may hear it before the last inputs.
TEST_CASE("net match: the steps before a dropped player left are not settled until its inputs for them are in") {
    for (const std::uint64_t seed : {3u, 41u}) {
        CAPTURE(seed);
        Rig rig(SessionMode::Rollback, 3);
        rig.connect(link_of(10, 0.0), seed + 1);  // player 1 moves p1, and leaves
        Node& watching = rig.connect(link_of(100, 0.4), seed);
        REQUIRE(rig.until([&] { return rig.running(); }));
        for (int f = 0; f < 90 + static_cast<int>(seed % 7); ++f) {
            rig.clients.front()->hold("left", f % 3 == 0);
            rig.clients.front()->hold("fire", f % 7 < 2);
            rig.step();
        }
        rig.clients.front()->net->leave("done");
        rig.step();
        rig.clients.erase(rig.clients.begin());
        rig.step(400);
        INFO(rig.server->info().dump() << watching.info().dump());
        CHECK(watching.info().value("dropped", Json::array()) == Json::array({1}));
        rig.check_same(*rig.server, watching);
    }
    // The order itself, without the luck of a link: told of the drop, a machine still waits for the inputs before it.
    Rig rig(SessionMode::Rollback, 3);
    rig.connect();
    Node& client = rig.connect();
    REQUIRE(rig.until([&] { return rig.running(); }));
    rig.step(30);
    NetMatch& match = *ReplicationTestAccess::state(*client.net).match;
    const std::uint64_t have = MatchTestAccess::inputs_of(match, 1);
    CHECK(MatchTestAccess::settled_after_early_drop(match, 1) == have);
}

TEST_CASE("net match: a game too large for a snapshot at every step goes back the same way") {
    for (const std::uint64_t seed : {11u, 23u, 31u}) {
        CAPTURE(seed);
        Rig rig(SessionMode::Rollback);
        Node& client = rig.connect(link_of(90, 0.1), seed);
        REQUIRE(rig.until([&] { return rig.running(); }));
        for (Node* n : {rig.server.get(), &client})
            MatchTestAccess::sparse_snapshots(*ReplicationTestAccess::state(*n->net).match);
        play(rig, client, 600);
        rig.step(180);
        rig.check_same(*rig.server, client);
        CHECK(client.stat("rollbacks") > 0);
        CHECK(rig.server->x("p0") == doctest::Approx(client.x("p0")));
        CHECK(rig.server->x("p1") == doctest::Approx(client.x("p1")));
    }
}

namespace {

// A memory transport whose cable can be cut: nothing passes any more, and this end is told its connection timed out,
// as a UDP one that hears nothing is.
struct Cable {
    bool cut = false;
    std::unique_ptr<Transport> kept;  // what a cut end let go of: destroying it would say goodbye
};
class Cuttable final : public Transport {
public:
    Cuttable(std::unique_ptr<Transport> inner, std::shared_ptr<Cable> cable)
        : inner_(std::move(inner)), cable_(std::move(cable)) {}
    ~Cuttable() override {
        if (cable_->cut) cable_->kept = std::move(inner_);
    }
    std::string_view kind() const override { return inner_->kind(); }
    void update(u64 nowUs) override {
        if (!cable_->cut) inner_->update(nowUs);
    }
    bool poll(Event& out) override {
        if (!cable_->cut) return inner_->poll(out);
        if (told_) return false;
        told_ = true;
        out = {};
        out.type = Event::Type::Disconnected;
        out.peer = 1;
        out.reason = DisconnectReason::Timeout;
        out.text = "nothing heard from the peer";
        return true;
    }
    Result<void> send(PeerId peer, std::span<const u8> data, const SendOptions& options) override {
        if (cable_->cut) return {};
        return inner_->send(peer, data, options);
    }
    void disconnect(PeerId peer, std::string_view text) override {
        if (!cable_->cut) inner_->disconnect(peer, text);
    }
    void close(std::string_view text) override {
        if (!cable_->cut) inner_->close(text);
    }
    std::vector<PeerId> peers() const override { return inner_->peers(); }
    std::optional<PeerStats> stats(PeerId peer) const override { return inner_->stats(peer); }
    double pressure(PeerId peer) const override { return inner_->pressure(peer); }

private:
    std::unique_ptr<Transport> inner_;
    std::shared_ptr<Cable> cable_;
    bool told_ = false;
};

// A client that connects again by itself, over cables the test cuts.
struct Wired {
    Rig& rig;
    Node* node = nullptr;
    bool reachable = true;
    std::vector<std::pair<std::shared_ptr<Cable>, std::shared_ptr<Cable>>> cables;

    std::unique_ptr<Transport> plug() {
        auto [a, b] = make_memory_pair();
        cables.emplace_back(std::make_shared<Cable>(), std::make_shared<Cable>());
        ServerOptions options;
        options.match = rig.match;
        REQUIRE(rig.server->net->host(std::make_unique<Cuttable>(std::move(a), cables.back().first), options));
        return std::make_unique<Cuttable>(std::move(b), cables.back().second);
    }
    Node& connect() {
        rig.clients.push_back(rig.start());
        node = rig.clients.back().get();
        const TransportFactory again = [this]() -> Result<std::unique_ptr<Transport>> {
            if (!reachable) return make_error("the network is off");
            return plug();
        };
        REQUIRE(node->net->join(plug(), again));
        return *node;
    }
    void cut() {
        cables.back().first->cut = true;
        cables.back().second->cut = true;
    }
};

}  // namespace

TEST_CASE("net match: a player whose connection drops comes back and takes the match up where it was") {
    for (const SessionMode mode : {SessionMode::Rollback, SessionMode::Lockstep}) {
        CAPTURE(static_cast<int>(mode));
        Rig rig(mode);
        Wired wire{rig};
        Node& client = wire.connect();
        std::map<NetEvent::Type, int> atServer, atClient;
        rig.server->net->add_listener([&](const NetEvent& e) { ++atServer[e.type]; });
        client.net->add_listener([&](const NetEvent& e) { ++atClient[e.type]; });
        REQUIRE(rig.until([&] { return rig.running(); }));
        play(rig, client, 200);
        wire.reachable = false;
        wire.cut();
        const int before = rig.server->stat("step");
        play(rig, client, 120);  // two seconds: both wait
        CHECK(rig.server->stat("step") < before + 40);
        CHECK(rig.server->info().value("dropped", Json::array()).empty());
        wire.reachable = true;
        play(rig, client, 300);
        rig.step(120);
        INFO(rig.server->info().dump() << client.info().dump());
        CHECK(client.net->role() == SessionRole::Client);
        CHECK(rig.server->info().value("dropped", Json::array()).empty());
        CHECK(rig.server->stat("step") > before + 200);
        CHECK(client.stat("step") > before + 200);
        rig.check_same(*rig.server, client);
        CHECK(rig.server->x("p1") == doctest::Approx(client.x("p1")));
        // The session knows the player is back, not only the match.
        CHECK(atServer[NetEvent::Type::Reconnected] == 1);
        CHECK(atClient[NetEvent::Type::Reconnected] == 1);
        CHECK(client.net->joined());
        wire.cut();
        play(rig, client, 200);
        CHECK(atClient[NetEvent::Type::Reconnecting] == 2);
        CHECK(atClient[NetEvent::Type::Reconnected] == 2);
        CHECK(atServer[NetEvent::Type::Reconnected] == 2);
    }
}

// The hello of a player that comes back can be lost or late: nothing of the match may get to the host ahead of it.
TEST_CASE("net match: a player comes back over a slow and lossy link") {
    for (const std::uint64_t seed : {5u, 13u, 21u, 34u}) {
        CAPTURE(seed);
        Rig rig(SessionMode::Rollback);
        Wired wire{rig};
        Node& client = wire.connect();
        REQUIRE(rig.until([&] { return rig.running(); }));
        client.engine.net_hub().simulate(link_of(100, 0.3), seed);
        play(rig, client, 120);
        wire.cut();
        play(rig, client, 400);
        rig.step(120);
        INFO(rig.server->info().dump() << client.info().dump());
        CHECK(client.net->role() == SessionRole::Client);
        CHECK(client.net->joined());
        CHECK(rig.server->info().value("dropped", Json::array()).empty());
        CHECK(rig.server->net->peers().size() == 1);
        rig.check_same(*rig.server, client);
    }
}

TEST_CASE("net match: a player away longer than the match waits is out, and told so when it comes back") {
    Rig rig(SessionMode::Lockstep);
    rig.match.dropSeconds = 2;
    Wired wire{rig};
    Node& client = wire.connect();
    REQUIRE(rig.until([&] { return rig.running(); }));
    rig.step(60);
    wire.reachable = false;
    wire.cut();
    rig.step(240);
    CHECK(rig.server->info().value("dropped", Json::array()) == Json::array({1}));
    const int alone = rig.server->stat("step");
    wire.reachable = true;
    REQUIRE(rig.until([&] { return client.net->role() == SessionRole::Off; }, 600));
    const auto info = client.engine.commands().call("net.info", Json::object());
    CHECK(info.result.value("disconnected", "").find("does not keep a place") != std::string::npos);
    CHECK(rig.server->stat("step") > alone);
}

namespace {

// The rules of the ring, plus a write to the player's storage inside a step.
void stores(const Project& project) {
    std::string rules = kRules;
    const std::string at = "  onFixedUpdate() {";
    rules.replace(rules.find(at), at.size(),
                  "  steps = 0;\n  onFixedUpdate() { if (++this.steps === 30) storage.set('seen', 1);");
    const std::string from = "game, net }";
    rules.replace(rules.find(from), from.size(), "game, net, storage }");
    project.write("scripts/rules.js", rules);
}

}  // namespace

TEST_CASE("net match: a machine that only watches writes nothing of the player's") {
    Rig rig(SessionMode::Lockstep, 2, stores);
    const auto seen = [&] { return rig.start()->eval("storage.get('seen', 0)").get<int>(); };
    const auto forget = [&] { rig.start()->eval("storage.remove('seen') ?? null"); };
    forget();
    Node& client = rig.connect();
    REQUIRE(rig.until([&] { return rig.running(); }));
    play(rig, client, 90);
    CHECK(seen() == 1);  // a player's machine does write
    const auto saved = rig.server->engine.commands().call("net.replay_save", Json::object());
    REQUIRE(saved.ok);
    const Json match = saved.result["replay"]["match"];
    forget();
    {
        Node& watcher = rig.spectate();
        REQUIRE(rig.until([&] { return watcher.info().value("running", false); }));
        rig.step(120);
        CHECK(watcher.stat("step") > 60);
        CHECK(seen() == 0);
        rig.clients.pop_back();
    }
    {
        auto again = rig.start();
        REQUIRE(again->net->play(match));
        for (int i = 0; i < 90; ++i) again->engine.step(1);
        CHECK(again->stat("step") > 60);
    }
    CHECK(seen() == 0);
}

namespace {

// examples/push-duel as the rig's project: the game of two at one keyboard, not one script of it changed.
void push_duel(const Project& project) {
    const stdfs::path example = stdfs::path(FA_REPO_ROOT) / "examples" / "push-duel";
    std::error_code ec;
    stdfs::remove_all(project.dir, ec);
    stdfs::create_directories(project.dir);
    for (const char* part : {"factoria.json", "scenes", "scripts"})
        stdfs::copy(example / part, project.dir / part, stdfs::copy_options::recursive);
}

// What each player presses, by the step its machine is at: the same match whatever the link does.
void duel_input(Node& node, int player) {
    const int step = node.stat("step");
    const int turn = step % 200;
    node.hold("move_right", player == 0 ? turn < 70 || (turn > 100 && turn < 130) : turn > 180);
    node.hold("move_left", player == 1 ? turn < 50 : turn > 150 && turn < 160);
    node.hold("shove", player == 0 ? step % 45 < 4 : step % 70 < 4);
}

void duel_frames(Rig& rig, Node& client, int frames) {
    for (int i = 0; i < frames; ++i) {
        duel_input(*rig.server, 0);
        duel_input(client, 1);
        rig.step();
    }
}

}  // namespace

TEST_CASE("net match: the push duel example plays over a slow and lossy link with no change in its scripts") {
    struct Link {
        int delayMs;
        double loss;
    };
    for (const SessionMode mode : {SessionMode::Rollback, SessionMode::Lockstep}) {
        for (const Link link : {Link{0, 0}, Link{60, 0.05}, Link{200, 0.2}}) {
            CAPTURE(static_cast<int>(mode));
            CAPTURE(link.delayMs);
            Rig rig(mode, 2, push_duel);
            Node& client = rig.connect(link_of(link.delayMs, link.loss), 5);
            REQUIRE(rig.until([&] { return rig.running(); }));
            for (int part = 0; part < 6; ++part) {
                duel_frames(rig, client, 150);
                rig.check_same(*rig.server, client);
            }
            CHECK(rig.server->stat("step") > 300);
            CHECK(rig.server->eval("world.find('score').get('Text').text") != "0 : 0");
        }
    }
}

// The same short match has to reach the same state on every system the tests run on (CI: Linux, macOS and Windows, on
// x86-64 and arm64): a difference here is a desync between two of them. It changes when the example or the simulation
// does, on every system at once.
TEST_CASE("net match: a short match has the committed state hash on every platform") {
    Rig rig(SessionMode::Rollback, 2, push_duel);
    Node& client = rig.connect();
    REQUIRE(rig.until([&] { return rig.running(); }));
    std::uint64_t at600 = 0;
    for (int i = 0; i < 900 && at600 == 0; ++i) {
        duel_frames(rig, client, 1);
        const auto hashes = rig.server->hashes();
        const auto found = hashes.find(600);
        if (found != hashes.end()) at600 = found->second;
    }
    CHECK(state_hash_hex(at600) == "482d0ca35cfe1231");
}

namespace {

// Another window, text size, safe area, language and quality preset, a game paused before the match and a world that
// has made and destroyed entities the host's has not.
void other_window(EngineConfig& config) {
    config.width = 200;
    config.height = 400;
}

void other_machine(Node& node) {
    node.engine.set_text_scale(1.5f);
    node.world().set_safe_insets({10.0f, 24.0f, 0.0f, 30.0f});
    for (const auto& [command, args] : {std::pair{"i18n.set_language", Json::object({{"language", "es"}})},
                                        std::pair{"graphics.preset", Json::object({{"name", "low"}})}}) {
        auto r = node.engine.commands().call(command, args);
        INFO(command << ": " << r.error.dump());
        REQUIRE(r.ok);
    }
    node.eval("for (let i = 0; i < 9; ++i) { const e = world.spawn({ id: 'old' + i }); if (i % 2) e.destroy(); } "
              "time.scale = 0");
}

const char* kDifferRules = R"JS(
import { Behaviour, game, i18n, screen, time, ui, world } from "factoria";
export default class Rules extends Behaviour {
  clicks = 0;
  steps = 0;
  onStart() { ui.on("click", (e) => { if (e.id === "add") this.clicks++; }); }
  onFixedUpdate() {
    // A song that is not playing (here: none at all) leaves the stinger out and the step goes on.
    world.find("song").music.playStinger({ clip: "sfx/none.wav" });
    this.steps++;
    // What a step reads of the screen and the system, written where the state hash sees it.
    const a = game.accessibility;
    const size = screen.size;
    world.find("seen").transform.position = [size.x, size.y, ui.textScale];
    world.find("system").transform.position =
      [a.textScale + (a.reduceMotion ? 8 : 0), i18n.language === "en" ? 1 : 2, game.device.memoryGB];
    world.find("said").transform.position = [this.clicks, this.steps, time.scale];
  }
}
)JS";

void differing_scene(const Project& project) {
    project.write("factoria.json", R"({"format":"factoria.project/1","name":"Differ","id":"com.example.differ",
      "mainScene":"scenes/ring.scene.json","display":{"width":320,"height":180,"scaleMode":"expand"},
      "localization":{"defaultLanguage":"en","languages":["en","es"]}})");
    std::string tiles = "0";
    for (int i = 1; i < 40; ++i) tiles += i < 20 ? ",-1" : ",0";
    project.write("scenes/ring.scene.json", R"({"format":"factoria.scene/1","entities":[
      {"id":"cam","components":{"Camera":{}}},
      {"id":"add","components":{"Button":{"text":"Add","size":[80,30],"anchor":[1,1],"pivot":[1,0]}}},
      {"id":"rules","components":{"Script":{"path":"scripts/rules.js"}}},
      {"id":"song","components":{"MusicPlayer":{}}},
      {"id":"seen","components":{"Transform":{}}},
      {"id":"system","components":{"Transform":{}}},
      {"id":"said","components":{"Transform":{}}},
      {"id":"floor","components":{"Transform":{"position":[-160,-90,0]},
        "Tilemap":{"tileSize":[16,16],"width":20,"height":2,"solidTiles":[0],"tiles":[)" +
                                                tiles + R"(]}}},
      {"id":"box","components":{"Transform":{"position":[3,40,0],"rotation":[0,0,20]},"RigidBody2D":{},
        "Collider2D":{"size":[14,14]}}},
      {"id":"crowd","components":{"Transform":{},"Crowd":{"count":800,
        "spawnArea":{"min":[-20,0,-20],"max":[20,0,20]},"bounds":{"min":[-40,-5,-40],"max":[40,5,40]},"goals":[[10,0,10]],"seed":2}}}]})");
    project.write("scripts/rules.js", kDifferRules);
    project.write("locales/en.json", R"({"add":"Add"})");
    project.write("locales/es.json", R"({"add":"Sumar"})");
}

// A press and a release on the button where `node` draws it.
void click(Rig& rig, Node& node) {
    auto r = node.engine.commands().call("ui.state", Json::object());
    REQUIRE(r.ok);
    Vec2 at{-1, -1};
    for (const Json& w : r.result["widgets"])
        if (w.value("id", "") == "add")
            at = {w["rect"][0].get<float>() + w["rect"][2].get<float>() * 0.5f,
                  w["rect"][1].get<float>() + w["rect"][3].get<float>() * 0.5f};
    REQUIRE(at.x >= 0);
    node.engine.input().on_mouse_move(at);
    node.engine.input().on_mouse_button(MouseButton::Left, true);
    rig.step(4);
    node.engine.input().on_mouse_button(MouseButton::Left, false);
    rig.step(30);
}

}  // namespace

TEST_CASE("net match: machines that differ in all that is theirs run the same match") {
    for (const SessionMode mode : {SessionMode::Rollback, SessionMode::Lockstep})
        for (const bool hostDiffers : {false, true}) {
            CAPTURE(static_cast<int>(mode));
            CAPTURE(hostDiffers);
            Rig rig(mode, 2, differing_scene, hostDiffers ? other_window : nullptr);
            if (hostDiffers) {
                other_machine(*rig.server);
            } else {
                rig.otherConfig = other_window;
                rig.otherMachine = other_machine;
            }
            Node& client = rig.connect(link_of(40, 0.0), 3);
            REQUIRE(rig.until([&] { return rig.running(); }));
            rig.step(90);
            const auto clicks = [](Node& node) { return node.eval("world.find('rules').behaviour.clicks").get<int>(); };
            // The widgets answer to the host's pointer, where the host's own screen has them.
            click(rig, client);
            CHECK(clicks(*rig.server) == 0);
            click(rig, *rig.server);
            rig.step(90);
            rig.check_same(*rig.server, client);
            for (Node* n : {rig.server.get(), &client}) {
                CHECK(clicks(*n) == 1);
                CHECK(n->eval("world.find('rules').behaviour.steps").get<int>() > 200);
                CHECK(n->eval("world.find('crowd').get('Crowd').count").get<int>() == 800);
                CHECK(n->x("seen") == doctest::Approx(320.0f));
            }
            const auto box = [](Node& node) {
                return node.world().get<Transform>(node.world().find_by_id("box"))->position.y;
            };
            CHECK(box(client) == doctest::Approx(box(*rig.server)));
        }
}

// What a script chooses for the machine inside a step, or as the match loads its scene, is still chosen after it.
TEST_CASE("net match: what a step asks of the machine is done on every machine and stays") {
    Rig rig(SessionMode::Rollback, 2, [](const Project& project) {
        differing_scene(project);
        project.write("factoria.json", R"({"format":"factoria.project/1","name":"Differ","id":"com.example.differ",
          "mainScene":"scenes/ring.scene.json","display":{"width":320,"height":180},
          "network":{"hosts":["stats.example.com"],"purpose":"Stats."},
          "analytics":{"endpoint":"https://stats.example.com/events","batch":2,"flushSeconds":5},
          "localization":{"defaultLanguage":"en","languages":["en","es"]}})");
        project.write("scripts/rules.js", R"JS(
import { analytics, Behaviour, game, i18n, input } from "factoria";
export default class Rules extends Behaviour {
  steps = 0;
  sent = "";
  onStart() { input.mouse.visible = false; }
  onFixedUpdate() {
    if (++this.steps === 20) i18n.setLanguage("en");
    if (this.steps !== 30) return;
    try {
      analytics.setConsent(true);
      this.sent = [analytics.event("a"), analytics.event("b"), analytics.event("c")].join();
    } catch (e) { this.sent = String(e.message); }
  }
}
)JS");
    });
    rig.otherMachine = other_machine;
    Node& client = rig.connect(link_of(40, 0.0), 3);
    CHECK(client.engine.i18n()->language() == "es");
    REQUIRE(rig.until([&] { return rig.running(); }));
    rig.step(10);
    CHECK_FALSE(client.engine.input().mouse_visible());
    CHECK(client.engine.i18n()->language() == "es");  // its own, until the game chooses another
    rig.step(120);
    for (Node* n : {rig.server.get(), &client}) {
        CHECK_FALSE(n->engine.input().mouse_visible());
        CHECK(n->engine.i18n()->language() == "en");
        CHECK(n->eval("world.find('rules').behaviour.sent") == "true,true,true");
    }
    rig.check_same(*rig.server, client);
}

TEST_CASE("net match: the push duel plays the same on two machines that differ") {
    for (const SessionMode mode : {SessionMode::Rollback, SessionMode::Lockstep}) {
        CAPTURE(static_cast<int>(mode));
        Rig rig(mode, 2, push_duel);
        rig.otherConfig = other_window;
        rig.otherMachine = [](Node& node) {
            node.engine.set_text_scale(1.5f);
            node.eval(
                "for (let i = 0; i < 9; ++i) { const e = world.spawn({ id: 'old' + i }); if (i % 2) e.destroy(); } "
                "time.scale = 0");
        };
        Node& client = rig.connect(link_of(60, 0.05), 5);
        REQUIRE(rig.until([&] { return rig.running(); }));
        for (int part = 0; part < 4; ++part) {
            duel_frames(rig, client, 150);
            rig.check_same(*rig.server, client);
        }
        CHECK(rig.server->stat("step") > 300);
    }
}
