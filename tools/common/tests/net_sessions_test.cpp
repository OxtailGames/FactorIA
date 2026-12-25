// Sessions through a relay (docs/NETWORKING_REALTIME.md, "A relay"): two engines and a relay in this process, on a
// network in memory and the test's own clock.
#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <memory>
#include <set>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/platform/net/relay.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/replication.h"
#include "fa/services/fake_platform.h"
#include "fa/services/lobby.h"
#include "fa/tooling/relay_server.h"

using namespace fa;
using namespace fa::net;
namespace stdfs = std::filesystem;

namespace {

struct RoomProject {
    stdfs::path dir;
    RoomProject() {
        dir = fs::make_temp_dir("fa_net_room").value();
        put("factoria.json", R"({"format": "factoria.project/1", "name": "Room", "id": "com.example.room",
                                 "mainScene": "scenes/main.scene.json"})");
        put("scenes/main.scene.json", R"({"format": "factoria.scene/1", "entities": [
              {"id": "rules", "components": {"Script": {"path": "scripts/rules.js"}}},
              {"id": "car", "components": {"Transform": {}, "Networked": {"relevance": "always"}}}]})");
        put("scripts/rules.js", R"JS(
import { Behaviour, game } from "factoria";
export default class Rules extends Behaviour {
  onStart() {
    globalThis.heard = [];
    game.on("netRoom", ({ code }) => heard.push("room " + code));
    game.on("netDisconnected", ({ reason }) => heard.push("lost " + reason));
    game.on("netLobby", ({ lobby, you }) => heard.push("lobby " + lobby.members.length + " " + you));
    game.on("netLobbyChat", ({ name, text }) => heard.push("chat " + name + " " + text));
    game.on("netLobbyLeft", ({ reason }) => heard.push("left " + reason));
    game.on("netLobbyStarted", ({ error }) => heard.push("started " + (error ?? "ok")));
    game.on("netInvite", ({ invite }) => heard.push("invite " + invite));
  }
}
)JS");
    }
    ~RoomProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void put(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
};

struct RelayRig {
    MemoryNetwork network;
    Address relayAt = *Address::parse("203.0.113.1:7778");
    std::unique_ptr<RelayServer> relay;
    std::uint64_t now = 1'000'000;
    int homes = 0;
    RoomProject project;
    std::vector<std::unique_ptr<Engine>> engines;
    std::set<Engine*> stalled;  // their processes do not run

    explicit RelayRig(RelayConfig config = {}) {
        std::vector<std::unique_ptr<DatagramSocket>> entrances;
        entrances.push_back(network.open(relayAt));
        auto made = RelayServer::make(config, std::move(entrances));
        REQUIRE_MESSAGE(made.ok(), made.error().message);
        relay = std::move(*made);
    }
    // `invite`: the invitation this game was started with.
    Engine& add(const std::string& invite = {}) {
        engines.push_back(std::make_unique<Engine>());
        Engine& engine = *engines.back();
        EngineConfig config;
        config.projectDir = project.dir.generic_string();
        config.headless = true;
        config.graphics = false;
        config.hotReload = false;
        config.jobThreads = "0";
        config.invite = invite;
        std::string error;
        REQUIRE_MESSAGE(engine.init(config, nullptr, &error), error);
        Replication& net = Replication::of(engine);
        net.set_clock([this] { return now; });
        // A home of its own for every engine.
        const std::string home = "198.51.100." + std::to_string(++homes) + ":";
        net.set_relay_dialer(RelayDialer{[this, home, port = 5000](Address& relayAddress, std::string&) mutable {
            relayAddress = relayAt;
            return network.open(*Address::parse(home + std::to_string(port++)));  // a new socket each time
        }});
        engine.step(1);
        return engine;
    }
    void step(int frames = 1) {
        for (int i = 0; i < frames; ++i) {
            now += 16'667;
            if (relay) relay->update(now);
            for (auto& engine : engines)
                if (!stalled.count(engine.get())) engine->step(1);
        }
    }
    template <class Done>
    bool until(Done done, int cap = 1200) {
        for (int i = 0; i < cap; ++i) {
            if (done()) return true;
            step();
        }
        return done();
    }
};

Json call(Engine& engine, const char* command, const Json& args = Json::object()) {
    auto r = engine.commands().call(command, args);
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    return r.result;
}
Json eval(Engine& engine, const std::string& code) {
    return call(engine, "script.eval", Json::object({{"code", code}}))["value"];
}
bool joined(Engine& engine) { return call(engine, "net.info").value("joined", false); }
std::string room_of(Engine& engine) {
    const Json info = call(engine, "net.info");
    return info.contains("relay") ? info["relay"].value("room", std::string()) : std::string();
}

}  // namespace

TEST_CASE("net sessions: a room on a relay, its code told by an event, joined by relay and code") {
    RelayRig rig;
    Engine& server = rig.add();
    Engine& client = rig.add();

    const Json hosted = call(server, "net.host", Json{{"relay", "relay.test:7778"}});
    CHECK(hosted["addresses"].empty());  // the room is the only way in
    CHECK(hosted["relay"]["server"] == "relay.test:7778");
    CHECK(hosted["relay"]["room"] == "");
    REQUIRE(rig.until([&] { return !room_of(server).empty(); }));
    const std::string code = room_of(server);
    CHECK(code.size() == 6);
    CHECK(eval(server, "heard.join()") == "room " + code);
    CHECK(server.commands()
              .call("net.host", Json{{"relay", "relay.test:7778"}})
              .error.dump()
              .find("already has a room") != std::string::npos);

    // In lower case, as a player types it.
    std::string typed = code;
    for (char& c : typed)
        if (c >= 'A' && c <= 'Z') c = static_cast<char>(c - 'A' + 'a');
    call(client, "net.join", Json{{"server", {{"relay", "relay.test:7778"}, {"room", typed}}}});
    REQUIRE(rig.until([&] { return joined(client); }));
    CHECK(call(server, "net.info")["peers"].size() == 1);
}

TEST_CASE("net sessions: a relay that refuses the room ends a session nobody else can reach, and says why") {
    RelayConfig config;
    config.token = "secret";
    RelayRig rig(config);
    Engine& server = rig.add();
    call(server, "net.host", Json{{"relay", "relay.test:7778"}, {"token", "wrong"}});
    REQUIRE(rig.until([&] { return call(server, "net.info")["role"] == "off"; }));
    const Json info = call(server, "net.info");
    CHECK_FALSE(info.value("disconnected", std::string()).empty());
    CHECK(eval(server, "heard.length === 1 && heard[0].startsWith('lost ')") == true);

    // With the token the room opens.
    call(server, "net.host", Json{{"relay", "relay.test:7778"}, {"token", "secret"}, {"code", "abc234"}});
    REQUIRE(rig.until([&] { return room_of(server) == "ABC234"; }));
}

namespace {

RelayConfig with_lobbies() {
    RelayConfig config;
    config.lobbies = true;
    return config;
}

// Runs `code` (a promise) and returns what it resolved to, or {"error": message}.
Json answered(RelayRig& rig, Engine& engine, const std::string& code) {
    eval(engine,
         "globalThis.answer = null; (async () => " + code +
             ")().then((r) => { globalThis.answer = r; }, (e) => { globalThis.answer = { error: e.message }; })");
    REQUIRE(rig.until([&] { return !eval(engine, "globalThis.answer").is_null(); }));
    return eval(engine, "globalThis.answer");
}
bool heard(Engine& engine, const std::string& line) {
    for (const Json& entry : eval(engine, "heard"))
        if (entry == line) return true;
    return false;
}
std::string error_of(const Json& answer) { return answer.value("error", std::string()); }

const char* kAt = "server: 'relay.test:7778'";

}  // namespace

TEST_CASE("net lobby sessions: players meet in the relay's lobby and the owner starts a game they all join") {
    RelayRig rig(with_lobbies());
    Engine& ana = rig.add();
    Engine& bo = rig.add();
    const std::string at = kAt;

    const Json made = answered(rig, ana, "net.lobby.create({" + at + ", maxPlayers: 2, player: 'Ana'})");
    REQUIRE_MESSAGE(made.contains("lobby"), made.dump());
    CHECK(made["you"] == 1);
    const std::string code = made["lobby"].value("code", std::string());
    CHECK(code.size() == 6);
    const Json listed = answered(rig, bo, "net.lobby.list({" + at + "})");
    REQUIRE_MESSAGE(listed.contains("lobbies"), listed.dump());
    REQUIRE(listed["lobbies"].size() == 1);
    CHECK(listed["lobbies"][0]["code"] == code);

    const Json entered = answered(rig, bo, "net.lobby.join('" + code + "', {" + at + ", player: 'Bo'})");
    REQUIRE_MESSAGE(entered.contains("lobby"), entered.dump());
    CHECK(entered["lobby"]["members"].size() == 2);
    REQUIRE(rig.until([&] { return heard(ana, "lobby 2 1"); }));
    CHECK(error_of(answered(rig, bo, "net.lobby.start()")).find("only the lobby's owner") != std::string::npos);
    CHECK(error_of(answered(rig, bo, "net.lobby.kick(1)")).find("owner") != std::string::npos);
    CHECK_FALSE(answered(rig, bo, "net.lobby.setReady()").contains("error"));
    CHECK_FALSE(answered(rig, bo, "net.lobby.chat('hi')").contains("error"));
    REQUIRE(rig.until([&] { return heard(ana, "chat Bo hi"); }));
    CHECK(eval(ana, "net.lobby.info().lobby.members[1].ready") == true);

    const Json started = answered(rig, ana, "net.lobby.start()");
    CHECK_MESSAGE(!started.contains("error"), started.dump());
    CHECK(eval(ana, "net.lobby.info().lobby").is_null());
    CHECK(call(ana, "net.info").value("role", std::string()) == "server");
    REQUIRE(rig.until([&] { return joined(bo); }));
    CHECK(eval(bo, "net.lobby.info().lobby").is_null());
    CHECK(call(bo, "net.info").value("role", std::string()) == "client");
}

TEST_CASE("net lobby sessions: quick match meets, and what is wrong is said") {
    RelayRig rig(with_lobbies());
    Engine& a = rig.add();
    Engine& b = rig.add();
    const std::string at = kAt;

    CHECK(a.commands().call("script.eval", Json{{"code", "net.lobby.chat('x')"}}).error.dump().find("no lobby") !=
          std::string::npos);
    CHECK(a.commands()
              .call("script.eval", Json{{"code", "net.quickMatch({player: 'a', nope: 1})"}})
              .error.dump()
              .find("nope") != std::string::npos);
    CHECK(a.commands()
              .call("script.eval", Json{{"code", "net.lobby.create({data: {a: {}}})"}})
              .error.dump()
              .find("data") != std::string::npos);

    eval(a, "globalThis.one = null; net.quickMatch({" + at + ", players: 2}).then((r) => { globalThis.one = r; })");
    eval(b, "globalThis.one = null; net.quickMatch({" + at + ", players: 2}).then((r) => { globalThis.one = r; })");
    REQUIRE(rig.until([&] { return !eval(a, "globalThis.one").is_null() && !eval(b, "globalThis.one").is_null(); }));
    const Json first = eval(a, "globalThis.one"), second = eval(b, "globalThis.one");
    CHECK(first["lobby"]["code"] == second["lobby"]["code"]);
    CHECK(first.value("created", false) != second.value("created", false));

    CHECK(error_of(answered(rig, a, "net.lobby.join('AAAAAA', {" + at + "})")).find("net.lobby.join") !=
          std::string::npos);
    CHECK_FALSE(answered(rig, b, "net.lobby.leave()").contains("error"));
    REQUIRE(rig.until([&] { return eval(a, "net.lobby.info().lobby.members.length") == 1; }));
}

TEST_CASE("net lobby sessions: a relay without lobbies answers nobody, and the request says so") {
    RelayRig rig;
    Engine& a = rig.add();
    const Json refused = answered(rig, a, std::string("net.lobby.create({") + kAt + "})");
    CHECK(error_of(refused).find("answer") != std::string::npos);
}

TEST_CASE("net lobby sessions: the platform's lobbies by command, and a platform without them") {
    RelayRig rig;
    Engine& a = rig.add();
    Engine& b = rig.add();
    auto hub = std::make_shared<lobby::Hub>();
    REQUIRE(a.platform_services()->fake());
    REQUIRE(b.platform_services()->fake());
    a.platform_services()->fake()->set_lobbies(hub);
    b.platform_services()->fake()->set_lobbies(hub);

    const Json made = call(a, "net.lobby.create", Json{{"name", "Ana's"}, {"data", {{"mode", "duel"}}}});
    const std::string code = made["lobby"].value("code", std::string());
    CHECK(call(b, "net.lobby.list", Json{{"filter", {{"mode", "duel"}}}})["lobbies"].size() == 1);
    CHECK(call(b, "net.lobby.join", Json{{"code", code}})["lobby"]["members"].size() == 2);
    CHECK(call(b, "net.lobby.info")["provider"] == "platform");
    call(b, "net.lobby.set_member", Json{{"name", "Bo"}, {"ready", true}});
    call(a, "net.lobby.set_data", Json{{"data", {{"mode", "race"}}}});
    call(a, "net.lobby.chat", Json{{"text", "go"}});
    rig.step(2);
    CHECK(heard(b, "chat Player go"));
    CHECK(call(b, "net.lobby.info")["lobby"]["data"]["mode"] == "race");
    CHECK(b.commands().call("net.lobby.kick", Json{{"member", 1}}).error.dump().find("owner") != std::string::npos);
    call(a, "net.lobby.kick", Json{{"member", 2}});
    rig.step(2);
    CHECK(heard(b, "left kicked"));
    CHECK(call(b, "net.lobby.info")["lobby"].is_null());

    // Whoever was put out does not come back to that lobby.
    CHECK(b.commands().call("net.lobby.join", Json{{"code", code}}).error.dump().find("put out") != std::string::npos);
    // The game starts on a relay, told through the platform's lobby.
    call(a, "net.lobby.leave");
    const Json next = call(a, "net.lobby.create")["lobby"];
    call(b, "net.lobby.join", Json{{"code", next.value("code", std::string())}});
    const Json started = answered(rig, a, "net.lobby.start({relay: 'relay.test:7778'})");
    CHECK_MESSAGE(!started.contains("error"), started.dump());
    REQUIRE(rig.until([&] { return joined(b); }));
    CHECK(call(b, "net.info").value("role", std::string()) == "client");
}

TEST_CASE("net lobby sessions: an invitation is made, heard by a game started with it, and joined") {
    RelayRig rig;
    Engine& a = rig.add();
    auto hub = std::make_shared<lobby::Hub>();
    a.platform_services()->fake()->set_lobbies(hub);
    CHECK_FALSE(a.commands().call("net.lobby.invite").ok);  // in no lobby
    const Json made = call(a, "net.lobby.create");
    const std::string invite = call(a, "net.lobby.invite").value("invite", std::string());
    CHECK(invite == "lobby:" + made["lobby"].value("code", std::string()));

    Engine& b = rig.add(invite);
    b.platform_services()->fake()->set_lobbies(hub);
    rig.step(2);
    CHECK(heard(b, "invite " + invite));
    CHECK(call(b, "net.lobby.info")["invite"]["invite"] == invite);
    CHECK_FALSE(b.commands().call("net.lobby.join", Json{{"invite", "my place"}}).ok);
    CHECK_FALSE(b.commands().call("net.lobby.join", Json{{"invite", invite}, {"code", "ABC234"}}).ok);
    CHECK(call(b, "net.lobby.join", Json{{"invite", invite}})["lobby"]["members"].size() == 2);
    CHECK_FALSE(call(b, "net.lobby.info").contains("invite"));  // used
    // What a script writes: the event's object, or its string.
    call(b, "net.lobby.leave");
    eval(b, "globalThis.joined = null; net.lobby.join({invite: '" + invite + "'}).then((r) => { joined = r; }); 0");
    REQUIRE(rig.until([&] { return !eval(b, "globalThis.joined").is_null(); }));

    // A game that ends leaves the platform's lobby: the others are not left waiting for it.
    rig.engines.pop_back();
    rig.step(2);
    CHECK(call(a, "net.lobby.info")["lobby"]["members"].size() == 1);
}

TEST_CASE("net lobby sessions: a relay that goes while a game is being started answers the start, and leaves") {
    RelayRig rig(with_lobbies());
    Engine& a = rig.add();
    CHECK_FALSE(answered(rig, a, std::string("net.lobby.create({") + kAt + "})").contains("error"));
    eval(a, "globalThis.answer = null; net.lobby.start({relay: 'relay.test:7778'})"
            ".then(() => { answer = {}; }, (e) => { answer = { error: e.message }; })");
    rig.relay.reset();  // before the room of the game
    REQUIRE(rig.until([&] { return !eval(a, "globalThis.answer").is_null(); }, 1800));
    CHECK(error_of(eval(a, "globalThis.answer")).find("gone") != std::string::npos);
    CHECK(call(a, "net.info")["role"] == "off");
    // The next request is not told that a game is still being started.
    const Json again = answered(rig, a, std::string("net.lobby.create({") + kAt + "})");
    CHECK(error_of(again).find("being started") == std::string::npos);
}

TEST_CASE("net lobby sessions: a start the server refuses leaves the session it opened, not one that was there") {
    RelayRig rig(with_lobbies());
    Engine& a = rig.add();
    CHECK_FALSE(answered(rig, a, std::string("net.lobby.create({") + kAt + "})").contains("error"));
    // A way in longer than the server takes.
    const std::string refused = "net.lobby.start({port: 0, address: '127.0.0.1', advertise: 'x'.repeat(300) + ':1'})";
    CHECK(error_of(answered(rig, a, refused)).find("address") != std::string::npos);
    CHECK(call(a, "net.info")["role"] == "off");

    call(a, "net.host", Json{{"relay", "relay.test:7778"}});
    REQUIRE(rig.until([&] { return !room_of(a).empty(); }));
    CHECK(error_of(answered(rig, a, refused)).find("address") != std::string::npos);
    CHECK(call(a, "net.info")["role"] == "server");
}

TEST_CASE("net lobby sessions: a platform that forgot the game is greeted again") {
    RelayRig rig;
    Engine& a = rig.add();
    auto hub = std::make_shared<lobby::Hub>();
    a.platform_services()->fake()->set_lobbies(hub);
    call(a, "net.lobby.create");
    a.platform_services()->fake()->reset();
    a.platform_services()->fake()->set_lobbies(hub);
    CHECK_FALSE(a.commands().call("net.lobby.chat", Json{{"text", "hi"}}).ok);
    CHECK(call(a, "net.lobby.info")["lobby"].is_null());
    CHECK(call(a, "net.lobby.create")["lobby"]["members"].size() == 1);
}

TEST_CASE("net lobby sessions: a command that waits for the lobby keeps the open session served") {
    RelayRig rig;
    Engine& server = rig.add();
    Engine& client = rig.add();
    server.platform_services()->fake()->set_lobbies(std::make_shared<lobby::Hub>());
    call(server, "net.host", Json{{"relay", "relay.test:7778"}});
    REQUIRE(rig.until([&] { return !room_of(server).empty(); }));
    call(client, "net.join", Json{{"server", {{"relay", "relay.test:7778"}, {"room", room_of(server)}}}});
    REQUIRE(rig.until([&] { return joined(client); }));

    // The goodbye reaches the server's socket, and no frame of the server's runs before the command.
    call(client, "net.leave");
    for (int i = 0; i < 5; ++i) {
        rig.now += 16'667;
        rig.relay->update(rig.now);
    }
    REQUIRE(call(server, "net.info")["peers"].size() == 1);
    call(server, "net.lobby.list");
    CHECK(call(server, "net.info")["peers"].empty());
}

TEST_CASE("net lobby sessions: without {server} the open server stays, and an address of everywhere is no way in") {
    RelayRig rig(with_lobbies());
    rig.project.put("factoria.json", R"({"format": "factoria.project/1", "name": "Room", "id": "com.example.room",
                                         "mainScene": "scenes/main.scene.json", "network": {"lobbies": "relay"}})");
    Engine& a = rig.add();
    CHECK_FALSE(answered(rig, a, std::string("net.lobby.create({") + kAt + "})").contains("error"));
    CHECK_FALSE(answered(rig, a, "net.lobby.list()").contains("error"));
    for (const char* everywhere : {"0.0.0.0", "::", "*"}) {
        const Json refused = answered(rig, a, std::string("net.lobby.start({port: 0, address: '") + everywhere + "'})");
        CHECK(error_of(refused).find("need the address") != std::string::npos);
    }
    CHECK(call(a, "net.info")["role"] == "off");
}

TEST_CASE("net lobby sessions: a platform's invitation does not change where the project's lobbies are") {
    RelayRig rig(with_lobbies());
    rig.project.put("factoria.json", R"({"format": "factoria.project/1", "name": "Room", "id": "com.example.room",
                                         "mainScene": "scenes/main.scene.json",
                                         "network": {"lobbies": "relay", "relay": "relay.test:7778"}})");
    Engine& a = rig.add();
    a.platform_services()->fake()->set_lobbies(std::make_shared<lobby::Hub>());
    // An invitation of Steam's is of the platform's lobbies; this one leads nowhere.
    CHECK(answered(rig, a, "net.lobby.join({invite: '+connect_lobby 123'})").contains("error"));
    CHECK_FALSE(answered(rig, a, "net.lobby.create()").contains("error"));
    CHECK(call(a, "net.lobby.info")["provider"] == "relay");
}

namespace {

// A room that hands itself over (net.host {migration}): a server and two players on a relay, the list of heirs told.
struct HandedRoom {
    RelayRig rig;
    Engine& server = rig.add();
    Engine& first = rig.add();
    Engine& second = rig.add();
    std::string code;

    HandedRoom() {
        call(server, "net.host", Json{{"relay", "relay.test:7778"}, {"migration", "known"}});
        REQUIRE(rig.until([&] { return !room_of(server).empty(); }));
        code = room_of(server);
        join(first);
        join(second);
        REQUIRE(rig.until([&] { return heirs(second) == Json::array({1, 2}); }));
        rig.step(30);
    }
    void join(Engine& player) {
        call(player, "net.join", Json{{"server", {{"relay", "relay.test:7778"}, {"room", code}}}});
        REQUIRE(rig.until([&] { return joined(player); }));
    }
    static Json heirs(Engine& player) {
        const Json info = call(player, "net.info");
        return info.contains("migration") ? info["migration"]["heirs"] : Json();
    }
    static bool settled(Engine& player) {
        return joined(player) && !call(player, "net.info").value("reconnecting", true);
    }
    static double car(Engine& player) { return eval(player, "world.find('car').transform.position.x").get<double>(); }
    void move_car(Engine& host, int x) {
        eval(host, "world.find('car').transform.position.x = " + std::to_string(x));
        rig.step(40);
    }
    // The first heir holds the room of the same code, the other is in it again, and a new player finds it there.
    void handed_over() {
        REQUIRE(rig.until(
            [&] {
                return call(first, "net.info").value("role", "") == "server" && settled(second) &&
                       call(first, "net.info")["peers"].size() == 1;
            },
            2400));
        CHECK(room_of(first) == code);
        CHECK(call(first, "net.info").value("peer", 0) == 1);  // the number it joined with
        CHECK(rig.relay->counts().rooms == 1);
        CHECK(rig.relay->counts().peers == 1);
        CHECK(call(second, "net.info").value("peer", 0) == 2);
        CHECK(car(second) == doctest::Approx(3));
        move_car(first, 6);
        CHECK(car(second) == doctest::Approx(6));
        Engine& late = rig.add();
        join(late);
        CHECK(call(late, "net.info").value("peer", 0) >= 3);
        CHECK(car(late) == doctest::Approx(6));
    }
};

}  // namespace

TEST_CASE("net sessions: a room goes to the first heir when its host leaves it") {
    HandedRoom room;
    room.move_car(room.server, 3);
    CHECK(HandedRoom::car(room.second) == doctest::Approx(3));
    call(room.server, "net.leave");
    room.handed_over();
}

TEST_CASE("net sessions: a room goes to the first heir when its host dies, and the host that wakes up finds it taken") {
    HandedRoom room;
    room.move_car(room.server, 3);
    room.rig.stalled.insert(&room.server);
    room.handed_over();
    room.rig.stalled.clear();
    REQUIRE(room.rig.until([&] { return call(room.server, "net.info").value("role", "") == "off"; }, 2400));
    CHECK(
        eval(room.server, "heard.join(', ')").get<std::string>().find("another player of this room is its host now") !=
        std::string::npos);
    CHECK(room.rig.relay->counts().rooms == 1);
    CHECK(HandedRoom::settled(room.second));
}

TEST_CASE("net sessions: a room ended for everyone is nobody's to take") {
    HandedRoom room;
    call(room.server, "net.leave", Json{{"end", true}});
    REQUIRE(room.rig.until([&] { return call(room.first, "net.info").value("role", "") == "off"; }, 2400));
    REQUIRE(room.rig.until([&] { return call(room.second, "net.info").value("role", "") == "off"; }, 2400));
    REQUIRE(room.rig.until([&] { return room.rig.relay->counts().rooms == 0; }, 2400));
}
