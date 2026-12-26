// `net` of the scripts (docs/MULTIPLAYER.md): a server and two clients of one process over the memory pair and the
// network simulator, on a clock the test moves. The game is all in the scripts, the same on every machine.
#include <doctest.h>

#include <chrono>
#include <filesystem>
#include <fstream>
#include <memory>
#include <string>
#include <thread>
#include <vector>

#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/platform/net/hub.h"
#include "fa/platform/net/transport.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/replication.h"
#include "fa/scene/networked.h"
#include "net_call.h"
#include "script_arena_env.h"

using namespace fa;
using namespace fa::net;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({"format":"factoria.project/1","name":"NetScripts","id":"com.example.netscripts",
  "mainScene":"scenes/arena.scene.json","display":{"width":320,"height":180}})";

const char* kArena = R"({"format":"factoria.scene/1","entities":[
  {"id":"cam","components":{"Camera":{}}},
  {"id":"rules","components":{"Script":{"path":"scripts/rules.js"}}},
  {"id":"p1","components":{"Transform":{},"Script":{"path":"scripts/player.js"},
     "Networked":{"fields":["Transform","Script.score","Script.tint"],"relevance":"always"}}},
  {"id":"p2","components":{"Transform":{"position":[5,0,0]},"Script":{"path":"scripts/player.js"},
     "Networked":{"fields":["Transform","Script.score","Script.tint"],"relevance":"always"}}},
  {"id":"boss","components":{"Transform":{},"Script":{"path":"scripts/boss.js"},
     "Networked":{"fields":["Script.ticks"],"relevance":"always"}}}]})";

const char* kRules = R"JS(
import { Behaviour, game, net } from "factoria";
export default class Rules extends Behaviour {
  chat = [];
  joins = [];
  onStart() {
    net.on("say", { from: "any", perSecond: 1000 }, (args, { from }) => this.chat.push(from + ":" + args.text));
    net.on("news", (args, { from }) => this.chat.push("news " + args.text + " " + from));
    game.on("netJoined", ({ peer }) => {
      this.joins.push(peer);
      if (net.role === "server") net.setOwner("p" + this.joins.length, peer);
    });
  }
}
)JS";

const char* kPlayer = R"JS(
import { Behaviour, vec2 } from "factoria";
export default class Player extends Behaviour {
  static calls = {
    fire: { from: "owner", perSecond: 1000 },
    cheer: {},
    boom: { from: "any" },
    take: { from: "any" },
    tiny: { from: "owner", maxBytes: 16 },
  };
  score = 0;
  tint = vec2(0, 0);
  starts = 0;
  log = [];
  onStart() { this.starts++; this.log.push("start " + this.score); }
  onSpawnRemote() { this.log.push("spawnRemote"); }
  onOwnerChanged(owner) { this.log.push("owner " + owner + " " + this.isMine); }
  onReplicated(fields) { this.log.push("replicated " + fields.join() + " " + this.score + " " + this.tint.x); }
  fire(args, info) { this.score += args.n; this.log.push("fire " + info.from + " " + (info.entity === this.entity)); }
  cheer(args, info) { this.log.push("cheer " + info.from); }
  boom() { throw new Error("boom in the handler"); }
  tiny() {}
  take(args, info) { this.log.push("take " + info.from); this.entity.destroy(); globalThis.takes = (globalThis.takes ?? 0) + 1; }
}
)JS";

const char* kBoss = R"JS(
import { Behaviour } from "factoria";
export default class Boss extends Behaviour {
  static runsOn = "server";
  ticks = 0;
  started = false;
  onStart() { this.started = true; }
  onFixedUpdate() { if (this.ticks < 40) this.ticks++; }
}
)JS";

struct Project {
    stdfs::path dir;
    Project() {
        dir = fs::make_temp_dir("fa_net_scripts").value();
        write("factoria.json", kProject);
        write("scenes/arena.scene.json", kArena);
        write("scripts/rules.js", kRules);
        write("scripts/player.js", kPlayer);
        write("scripts/boss.js", kBoss);
        write("prefabs/coin.prefab.json", R"({"format":"factoria.prefab/1","entity":{"id":"coin","components":{
          "Transform":{},"Networked":{"relevance":"always"}}}})");
    }
    explicit Project(const stdfs::path& from) {
        dir = fs::make_temp_dir("fa_net_scripts").value();
        stdfs::copy(from, dir, stdfs::copy_options::recursive);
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

    // What the code answers; a throw fails the test.
    Json eval(const std::string& code) {
        auto r = engine.commands().call("script.eval", Json::object({{"code", code}}));
        INFO(code, ": ", r.error.dump());
        REQUIRE(r.ok);
        return r.result["value"];
    }
    // The message of what the code throws.
    std::string refused(const std::string& code) {
        auto r = engine.commands().call("script.eval", Json::object({{"code", code}}));
        INFO(code);
        CHECK_FALSE(r.ok);
        return r.error.dump();
    }
    int networked() {
        int count = 0;
        engine.world().each<Networked>([&](Entity, Networked&) { ++count; });
        return count;
    }
    int number(const std::string& code) { return static_cast<int>(eval(code).get<double>()); }
    Json log_of(const std::string& id) { return eval("world.find('" + id + "').behaviour.log"); }
    bool logged(const std::string& id, const std::string& line) {
        for (const Json& entry : log_of(id))
            if (entry == line) return true;
        return false;
    }
};

struct Rig {
    Project project;
    std::uint64_t now = 0;  // microseconds; a frame is one step of every engine
    std::unique_ptr<Node> server;
    std::vector<std::unique_ptr<Node>> clients;

    std::unique_ptr<Node> start(bool dedicated = false) {
        auto node = std::make_unique<Node>();
        EngineConfig config;
        config.projectDir = project.dir.generic_string();
        config.headless = true;
        config.graphics = false;
        config.hotReload = false;
        config.jobThreads = "0";
        config.dedicatedServer = dedicated;
        std::string error;
        REQUIRE_MESSAGE(node->engine.init(config, nullptr, &error), error);
        node->net = &Replication::of(node->engine);
        node->net->set_clock([this] { return now; });
        node->engine.step(1);  // the scripts start
        return node;
    }
    Rig() { server = start(); }
    // A project of the repository (the tests run from its root), copied so that nothing is written into it.
    Rig(const stdfs::path& from, bool dedicated) : project(from) { server = start(dedicated); }

    Node& connect(const Conditions& link = {}, std::uint64_t seed = 1) {
        auto node = start();
        auto [a, b] = make_memory_pair();
        REQUIRE(server->net->host(std::move(a)));
        REQUIRE(node->net->join(std::move(b)));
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
    // Two clients that own p1 and p2, in the order they joined.
    void two_players(const Conditions& link = {}) {
        for (int i = 0; i < 2; ++i) {
            Node& c = connect(link, static_cast<std::uint64_t>(i + 1));
            const std::string id = i == 0 ? "p1" : "p2";
            REQUIRE(until([&] { return c.eval("world.find('" + id + "').behaviour.isMine") == true; }));
        }
    }
};

}  // namespace

TEST_CASE("net scripts: two clients call the server over a bad network, each call once, and hear the result") {
    for (const double loss : {0.0, 0.05, 0.3}) {
        CAPTURE(loss);
        Rig rig;
        Conditions link;
        link.delayMs = 40;  // each way
        link.jitterMs = 10;
        link.loss = loss;
        rig.two_players(link);
        Node& a = *rig.clients[0];
        Node& b = *rig.clients[1];
        CHECK(rig.server->eval("world.find('rules').behaviour.joins.length") == 2);
        CHECK(a.eval("net.role") == "client");
        CHECK(a.eval("net.isServer") == false);
        CHECK(a.number("net.localPeer") > 0);
        CHECK(rig.server->eval("net.role") == "server");
        CHECK(rig.server->number("net.peers.length") == 2);
        CHECK(a.eval("net.owns('p1')") == true);
        CHECK(a.eval("net.owns('p2')") == false);
        CHECK(rig.server->eval("world.find('p1').behaviour.isMine") == false);
        CHECK(a.logged("p1", "owner " + std::to_string(a.number("net.localPeer")) + " true"));

        // Both at once, several times in one step: twenty each, none lost and none twice.
        for (int i = 0; i < 20; ++i) {
            a.eval("world.find('p1').behaviour.call('fire', { n: 1 })");
            b.eval("world.find('p2').behaviour.call('fire', { n: 2 })");
            a.eval("net.call('say', { text: 'a" + std::to_string(i) + "' })");
            b.eval("net.call('say', { text: 'b' })");
            rig.step();
        }
        REQUIRE(rig.until([&] {
            return a.number("world.find('p2').behaviour.score") == 40 &&
                   b.number("world.find('p1').behaviour.score") == 20 &&
                   rig.server->number("world.find('rules').behaviour.chat.length") == 40;
        }));
        rig.step(120);  // whatever might come twice has had time to
        CHECK(rig.server->number("world.find('p1').behaviour.score") == 20);
        CHECK(rig.server->number("world.find('p2').behaviour.score") == 40);
        CHECK(rig.server->number("world.find('rules').behaviour.chat.length") == 40);
        const std::string from = std::to_string(a.number("net.localPeer"));
        CHECK(rig.server->logged("p1", "fire " + from + " true"));
        CHECK(rig.server->eval("world.find('rules').behaviour.chat.includes('" + from + ":a19')") == true);

        // What the server changed was told to the client's behaviour, with the value already there.
        const Json log = b.log_of("p1");
        bool told = false;
        for (const Json& line : log) told = told || line == "replicated score 20 0";
        CHECK_MESSAGE(told, log.dump());
        CHECK(a.number("world.find('p1').behaviour.starts") == 1);
    }
}

TEST_CASE("net scripts: who may not call is told at once, the server calls everyone and a throw ends nothing") {
    Rig rig;
    rig.two_players();
    Node& a = *rig.clients[0];
    Node& server = *rig.server;

    CHECK(a.refused("world.find('p1').behaviour.call('fyre', {})").find("did you mean 'fire'") != std::string::npos);
    CHECK(a.refused("world.find('p1').behaviour.call('cheer', {})").find("only the server may call") !=
          std::string::npos);
    CHECK(a.refused("world.find('p2').behaviour.call('fire', { n: 9 })").find("does not own") != std::string::npos);
    CHECK(a.refused("net.call('news', {})").find("only the server may call") != std::string::npos);
    CHECK(a.refused("world.find('p1').behaviour.call('tiny', { text: 'much more than sixteen bytes' })")
              .find("more than 16") != std::string::npos);
    CHECK(a.refused("world.find('p1').behaviour.call('fire', { n: 1 }, { to: 'all' })").find("only call the server") !=
          std::string::npos);
    CHECK(a.refused("net.on('say', () => {})").find("already has a handler") != std::string::npos);
    CHECK(a.refused("net.on('x', { form: 'any' }, () => {})").find("did you mean 'from'") != std::string::npos);
    CHECK(a.refused("net.setOwner('p1', 2)").find("only the server") != std::string::npos);

    server.eval("world.find('p1').behaviour.call('cheer', {}, { to: 'all' })");
    server.eval("net.call('news', { text: 'go' }, { to: 'all' })");
    CHECK(server.logged("p1", "cheer 0"));  // the server is one of "all"
    REQUIRE(rig.until([&] {
        return a.logged("p1", "cheer 0") && rig.clients[1]->logged("p1", "cheer 0") &&
               a.eval("world.find('rules').behaviour.chat.includes('news go 0')") == true;
    }));
    server.eval("world.find('p2').behaviour.call('cheer', {}, { to: 'owner' })");
    REQUIRE(rig.until([&] { return rig.clients[1]->logged("p2", "cheer 0"); }));
    CHECK_FALSE(a.logged("p2", "cheer 0"));

    // The handler throws: the call after it runs all the same, on the same session.
    a.eval("world.find('p1').behaviour.call('boom', {})");
    a.eval("world.find('p1').behaviour.call('fire', { n: 3 })");
    REQUIRE(rig.until([&] { return server.number("world.find('p1').behaviour.score") == 3; }));
    CHECK(a.eval("net.joined") == true);
}

TEST_CASE("net scripts: one client's calls are bounded in total, however many names they go under") {
    Rig rig;
    Node& client = rig.connect();
    REQUIRE(rig.until([&] { return client.eval("net.joined") == true; }));
    const std::string declare = "globalThis.got = 0; for (let i = 0; i < 6; i++) "
                                "net.on('n' + i, { from: 'any', perSecond: 1000 }, () => { globalThis.got++; })";
    rig.server->eval(declare);
    client.eval(declare);
    // 3600 calls in under a second: within each name's own limit, over the client's.
    for (int i = 0; i < 40; ++i) {
        client.eval("for (let i = 0; i < 90; i++) net.call('n' + (i % 6), {})");
        rig.step();
    }
    rig.step(10);
    const int got = rig.server->number("globalThis.got");
    CHECK(got >= 1000);
    CHECK(got <= 4000);
    CHECK(got < 3600);
    CHECK(client.eval("net.joined") == true);
    CHECK_FALSE(rig.server->net->set_team(77, 1).ok());  // no such peer
    CHECK(rig.server->net->set_team(static_cast<std::uint32_t>(client.number("net.localPeer")), 1).ok());
}

TEST_CASE("net scripts: a call on this machine runs on an entity on its way out") {
    Rig rig;
    rig.server->eval("const p = world.find('p2'); const b = p.behaviour; p.destroy(); b.call('cheer', {}); "
                     "globalThis.cheers = b.log.filter((l) => l.startsWith('cheer')).length");
    CHECK(rig.server->number("globalThis.cheers") == 1);
}

TEST_CASE("net scripts: what an earlier call of a step changed holds for the next one") {
    Rig rig;
    rig.two_players();
    Node& a = *rig.clients[0];
    Node& b = *rig.clients[1];
    Node& server = *rig.server;
    CHECK(a.refused("const o = {}; o.o = o; world.find('p1').behaviour.call('fire', o)").find("plain JSON") !=
          std::string::npos);

    // Two of one client's calls travel together: the first moves the ownership away, so the second is not run.
    server.eval("net.on('give', { from: 'any' }, () => { net.setOwner('p1', 0); })");
    a.eval("net.on('give', { from: 'any' }, () => {})");
    a.eval("net.call('give', {}); world.find('p1').behaviour.call('fire', { n: 5 })");
    REQUIRE(rig.until([&] { return a.eval("world.find('p1').behaviour.isMine") == false; }));
    rig.step(30);
    CHECK(server.number("world.find('p1').behaviour.score") == 0);

    // Both take the same thing in the same step: one gets it.
    a.eval("world.find('p2').behaviour.call('take', {})");
    a.eval("world.find('p2').behaviour.call('take', {})");
    b.eval("world.find('p2').behaviour.call('take', {})");
    REQUIRE(rig.until([&] { return a.eval("world.find('p2') === null") == true; }));
    rig.step(30);
    CHECK(server.number("globalThis.takes") == 1);

    // Leaving in a handler: what else came in that batch is not run on a machine that has no session any more.
    b.eval("globalThis.heard = 0; net.on('bye', () => { globalThis.heard++; net.leave(); })");
    a.eval("net.on('bye', () => {})");
    server.eval("net.on('bye', () => {}); net.call('bye', {}, { to: 'all' }); net.call('bye', {}, { to: 'all' })");
    REQUIRE(rig.until([&] { return b.number("globalThis.heard") > 0; }));
    rig.step(10);
    CHECK(b.number("globalThis.heard") == 1);
}

TEST_CASE("net scripts: a narrowed behaviour runs on the server, and the server alone spawns and changes scenes") {
    Rig rig;
    rig.two_players();
    Node& a = *rig.clients[0];
    REQUIRE(rig.until([&] { return a.number("world.find('boss').behaviour.ticks") == 40; }));
    CHECK(rig.server->eval("world.find('boss').behaviour.started") == true);
    CHECK(a.eval("world.find('boss').behaviour.started") == false);

    auto info = net_call(a.engine, "net.info", Json::object());
    REQUIRE(info.ok);
    REQUIRE(info.result.contains("narrowed"));
    CHECK(info.result["narrowed"][0]["script"] == "scripts/boss.js");
    CHECK(info.result["narrowed"][0]["runsOn"] == "server");

    CHECK(a.refused("world.spawnPrefab('prefabs/coin.prefab.json')").find("cannot spawn a Networked") !=
          std::string::npos);
    CHECK(a.refused("world.spawn({ name: 'mine', components: { Networked: {} } })").find("cannot spawn") !=
          std::string::npos);
    CHECK(a.eval("world.spawn({ name: 'spark', components: { Transform: {} } }).name") == "spark");  // its own
    CHECK(a.refused("scene.load('scenes/arena.scene.json')").find("server's to do") != std::string::npos);
    CHECK(a.refused("scene.reload()").find("server's to do") != std::string::npos);
    CHECK(a.eval("world.find('coin')") == nullptr);

    // A write of this machine to a replicated field does not last: the server's value comes back.
    a.eval("world.find('p1').behaviour.score = 77");
    REQUIRE(rig.until([&] { return a.number("world.find('p1').behaviour.score") == 0; }));

    // An entity the server destroys is a dead handle where a script kept it.
    rig.server->eval("world.spawnPrefab('prefabs/coin.prefab.json')");
    REQUIRE(rig.until([&] { return a.eval("world.find('coin') !== null") == true; }));
    a.eval("session.coin = world.find('coin')");
    // The coin replicates the default pair: writing one of them is told once, writing what stays here is not.
    const std::uint64_t before = log_last_seq();
    a.eval("session.coin.transform.position.x = 3");
    a.eval("session.coin.transform.position.x = 4");
    a.eval("session.coin.transform.position = { x: 5, y: 0, z: 0 }");
    a.eval("session.coin.set('Transform', { position: [6, 0, 0] })");
    a.eval("session.coin.transform.scale.x = 2");
    rig.server->eval("world.find('coin').transform.position.x = 1");
    std::vector<std::string> told;
    for (const LogEntry& entry : recent_logs(1000, LogLevel::Warn, before))
        if (entry.message.find("which is replicated") != std::string::npos) told.push_back(entry.message);
    REQUIRE(told.size() == 1);
    CHECK(told[0].find("'Transform.position' of 'coin'") != std::string::npos);
    rig.server->eval("world.find('coin').destroy()");
    REQUIRE(rig.until([&] { return a.eval("session.coin.alive") == false; }));
}

TEST_CASE("net scripts: with no session this machine is the server, so one code base plays alone") {
    Rig rig;
    Node& only = *rig.server;
    CHECK(only.eval("net.role") == "off");
    CHECK(only.eval("net.isServer") == true);
    CHECK(only.eval("net.joined") == false);
    CHECK(only.eval("world.find('p1').behaviour.isMine") == true);
    only.eval("world.find('p1').behaviour.call('fire', { n: 4 })");  // runs at once
    CHECK(only.number("world.find('p1').behaviour.score") == 4);
    only.eval("net.call('say', { text: 'alone' })");
    CHECK(only.eval("world.find('rules').behaviour.chat[0]") == "0:alone");
    rig.step(10);
    CHECK(only.number("world.find('boss').behaviour.ticks") > 0);

    auto sent = only.engine.commands().call(
        "net.call", Json::object({{"name", "fire"}, {"entity", "p1"}, {"args", Json::object({{"n", 1}})}}));
    INFO(sent.error.dump());
    REQUIRE(sent.ok);
    CHECK(only.number("world.find('p1').behaviour.score") == 5);
    auto unknown = only.engine.commands().call("net.call", Json::object({{"name", "sai"}}));
    CHECK_FALSE(unknown.ok);
    CHECK(unknown.error.dump().find("did you mean 'say'") != std::string::npos);
}

TEST_CASE("net scripts: net.host takes reconnectSeconds, as its typings say") {
    Rig rig;
    Node& only = *rig.server;
    CHECK(only.eval("net.host({ port: 0, address: '127.0.0.1', reconnectSeconds: 0 }).role") == "server");
    // The number reaches the session: another port with other options is refused.
    CHECK(only.refused("net.host({ port: 0, address: '127.0.0.1', reconnectSeconds: 5 })").find("other options") !=
          std::string::npos);
    only.eval("net.leave()");
}

namespace {

// A world of cells 10 m wide along x, each with one entity that moves only where the server says so.
void write_cells(const Project& project) {
    std::string cells;
    for (int i = 0; i < 12; ++i) {
        const std::string n = std::to_string(i);
        if (i > 0) cells += ",";
        cells += R"({"coord":[)" + n + R"(,0],"scene":"worlds/c)" + n + R"(.scene.json","bounds":{"min":[)" +
                 std::to_string(i * 10) + R"(,0,0],"max":[)" + std::to_string(i * 10 + 10) + R"(,5,10]}})";
        project.write("worlds/c" + n + ".scene.json", R"({"format":"factoria.scene/1","entities":[{"id":"coin)" + n +
                                                          R"(","components":{"Transform":{"position":[)" +
                                                          std::to_string(i * 10 + 5) +
                                                          R"(,0,5]},"Networked":{"fields":["Transform"]}}}]})");
    }
    project.write("worlds/row.world.json",
                  R"({"format":"factoria.world/1","version":1,"dimension":"3d","cellSize":10,"cells":[)" + cells +
                      "]}");
    const std::string player =
        R"({"Transform":{"position":[%X,0,5]},"StreamingAnchor":{"loadRadius":6,"unloadRadius":8},
        "Networked":{"fields":["Transform"],"relevance":"always"}})";
    const auto at = [&player](int x) {
        std::string text = player;
        return text.replace(text.find("%X"), 2, std::to_string(x));
    };
    project.write("scenes/arena.scene.json",
                  R"({"format":"factoria.scene/1","entities":[{"id":"cam","components":{"Camera":{}}},
        {"id":"world","components":{"StreamedWorld":{"world":"worlds/row.world.json","maxAppliesPerFrame":8}}},
        {"id":"p1","components":)" +
                      at(5) + R"(},{"id":"p2","components":)" + at(105) + "}]}");
    project.write("scripts/rules.js", "");
}

// The entity is there and switched on.
bool has(Node& n, const std::string& id) { return n.eval("world.find('" + id + "')?.active === true") == true; }

}  // namespace

TEST_CASE("net scripts: a script cannot take the game back while a session runs, and can again after leaving") {
    ScriptArenaOn arena;  // a sanitizer build leaves the heap that can be copied off
    Rig rig;
    rig.server->eval("game.snapshot('before')");  // asked inside the game: carried out at the end of the frame
    rig.step();
    Node& a = rig.connect();
    REQUIRE(rig.until([&] { return a.eval("net.joined") == true; }));
    CHECK(rig.server->refused("game.restore('before')").find("a network session is running") != std::string::npos);
    CHECK(rig.server->refused("game.snapshot('during')").find("a network session is running") != std::string::npos);
    CHECK(a.refused("game.snapshot()").find("a network session is running") != std::string::npos);
    rig.server->eval("net.leave()");
    a.eval("net.leave()");
    rig.step(2);
    rig.server->eval("world.find('p1').behaviour.score = 7");
    rig.server->eval("game.restore('before')");
    rig.step();
    CHECK(rig.server->number("world.find('p1').behaviour.score") == 0);
}

TEST_CASE("net scripts: with a streamed world the server keeps the cells of every player and each client its own") {
    Rig rig;
    write_cells(rig.project);
    rig.server = rig.start();
    Node& server = *rig.server;
    Node& a = rig.connect();
    Node& b = rig.connect({}, 2);
    REQUIRE(rig.until([&] {
        return server.number("net.peers.length") == 2 && a.eval("net.joined") == true && b.eval("net.joined") == true;
    }));
    server.eval("net.setOwner('p1', net.peers[0]); net.setOwner('p2', net.peers[1])");
    REQUIRE(rig.until(
        [&] { return has(server, "coin0") && has(server, "coin10") && has(a, "coin0") && has(b, "coin10"); }));
    rig.step(60);
    CHECK_FALSE(has(server, "coin5"));
    CHECK_FALSE(has(a, "coin10"));
    CHECK_FALSE(has(b, "coin0"));

    // The server moves a coin: the client that has the cell sees it, once.
    server.eval("world.find('coin0').transform.position.y = 3");
    REQUIRE(rig.until([&] { return a.eval("world.find('coin0').transform.position.y") == 3.0; }));
    CHECK(a.networked() == 4);  // the two players and the coins of the two cells: none of them twice

    // One taken while the other player is far: it is not there when its cell is loaded.
    server.eval("world.find('coin0').destroy()");
    REQUIRE(rig.until([&] { return !has(a, "coin0"); }));
    server.eval("world.find('p2').transform.position.x = 8");
    REQUIRE(rig.until([&] { return b.eval("world.find('cell_0_0') !== null") == true && !has(b, "coin0"); }));
    rig.step(60);
    CHECK_FALSE(has(b, "coin0"));

    // Both leave and come back: the cell is read from its file again, everywhere, with one of each.
    server.eval("world.find('p1').transform.position.x = 105; world.find('p2').transform.position.x = 105");
    REQUIRE(rig.until([&] { return !has(server, "coin1") && !has(a, "coin1") && !has(b, "coin1"); }));
    rig.step(30);
    server.eval("world.find('p1').transform.position.x = 8; world.find('p2').transform.position.x = 8");
    REQUIRE(rig.until([&] { return has(server, "coin0") && has(a, "coin0") && has(b, "coin0"); }));
    rig.step(60);
    for (Node* n : {&a, &b}) {
        CHECK(has(*n, "coin0"));
        CHECK(n->networked() == 4);
    }
}

TEST_CASE("net example: gem scrum, a host that plays and two players who collect, shove and leave") {
    Rig rig("examples/gem-scrum", false);
    Conditions link;
    link.delayMs = 30;
    link.loss = 0.05f;
    Node& a = rig.connect(link, 1);
    Node& b = rig.connect(link, 2);
    const std::string players = "world.findByTag('player').length";
    REQUIRE(rig.until(
        [&] { return rig.server->number(players) == 3 && a.number(players) == 3 && b.number(players) == 3; }));
    const std::string mine = "world.findByTag('player').find((p) => p.behaviour.isMine)";
    const int slotA = a.number(mine + ".behaviour.slot");
    const int slotB = b.number(mine + ".behaviour.slot");
    CHECK(slotA != slotB);
    CHECK(slotA > 0);  // the host has the first seat
    CHECK(slotB > 0);
    const auto of = [](int slot) {
        return "world.findByTag('player').find((p) => p.behaviour.slot === " + std::to_string(slot) + ")";
    };
    REQUIRE(rig.until([&] { return a.number("world.findByTag('gem').length") == 5; }));

    // One client holds a key: its own machine moves it at once, the server moves it from the same input and everybody
    // sees it there.
    rig.server->eval(of(slotA) + ".transform.position = { x: 0, y: 0, z: 0 }");
    rig.step(30);
    a.engine.input().set_action_override("move_right", true);
    rig.step();
    CHECK(a.eval(mine + ".transform.position.x > 0") == true);
    CHECK(rig.server->eval(of(slotA) + ".transform.position.x") == 0.0);
    REQUIRE(rig.until([&] { return b.eval(of(slotA) + ".transform.position.x > 100") == true; }));
    a.engine.input().set_action_override("move_right", false);
    rig.step(30);

    // A shove is the server's to judge, and whoever is shoved sees it.
    rig.server->eval(of(slotA) + ".transform.position = { x: 0, y: 0, z: 0 }");
    rig.server->eval(of(slotB) + ".transform.position = { x: 30, y: 0, z: 0 }");
    rig.step(30);
    a.engine.input().set_action_override("shove", true);
    rig.step(3);
    a.engine.input().set_action_override("shove", false);
    REQUIRE(rig.until([&] { return b.eval(mine + ".transform.position.x > 60") == true; }));

    // A gem scores on every screen, and the round's end reaches the rules of a client, which do not run there.
    rig.server->eval(of(slotB) + ".behaviour.score = 9");
    rig.server->eval("world.findByTag('gem')[0].transform.position = " + of(slotB) + ".transform.position");
    REQUIRE(
        rig.until([&] { return a.eval("world.find('rules').behaviour.banner.includes('takes round 1')") == true; }));
    CHECK(a.number(of(slotB) + ".behaviour.score") == 0);

    // Who leaves goes on as a game of one; the others stop seeing its player.
    a.eval("net.leave()");
    REQUIRE(rig.until([&] { return rig.server->number(players) == 2 && b.number(players) == 2; }));
    REQUIRE(rig.until([&] { return a.number(players) == 1 && a.number("world.findByTag('gem').length") == 5; }));
}

TEST_CASE("net example: gem scrum on a dedicated server seats nobody of its own") {
    Rig rig("examples/gem-scrum", true);
    CHECK(rig.server->number("world.findByTag('player').length") == 0);
    Node& a = rig.connect();
    // The client began as a game of one; joined, it has the one player the server made for it.
    REQUIRE(rig.until([&] { return a.eval("world.findByTag('player').some((p) => p.behaviour.isMine)") == true; }));
    CHECK(a.number("world.findByTag('player').length") == 1);
    CHECK(rig.server->number("world.findByTag('player').length") == 1);
    CHECK(a.number("world.findByTag('player')[0].behaviour.slot") == 0);
}

TEST_CASE("net scripts: leaving and joining again in one frame waits for the new server's answer") {
    Rig rig;
    Node& a = rig.connect();
    REQUIRE(rig.until([&] { return a.eval("net.joined") == true; }));
    // net.join takes an address, so the second session goes over the loopback.
    const std::string address =
        rig.server->eval("net.host({ port: 0, address: '127.0.0.1' }).addresses[0]").get<std::string>();
    a.eval("session.peer = 0; session.why = ''; net.leave(); net.join('" + address +
           "').then((r) => { session.peer = r.peer; }, (e) => { session.why = e.message; })");
    REQUIRE(rig.until([&] {
        std::this_thread::sleep_for(std::chrono::milliseconds(1));  // real packets
        return a.eval("session.peer !== 0 || session.why !== ''") == true;
    }));
    CHECK(a.eval("session.why") == "");
    CHECK(a.number("session.peer") > 0);
}
