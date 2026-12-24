// Sessions through a relay (docs/NETWORKING_REALTIME.md, "A relay"): two engines and a relay in this process, on a
// network in memory and the test's own clock.
#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/platform/net/relay.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/replication.h"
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

    explicit RelayRig(RelayConfig config = {}) {
        std::vector<std::unique_ptr<DatagramSocket>> entrances;
        entrances.push_back(network.open(relayAt));
        auto made = RelayServer::make(config, std::move(entrances));
        REQUIRE_MESSAGE(made.ok(), made.error().message);
        relay = std::move(*made);
    }
    Engine& add() {
        engines.push_back(std::make_unique<Engine>());
        Engine& engine = *engines.back();
        EngineConfig config;
        config.projectDir = project.dir.generic_string();
        config.headless = true;
        config.graphics = false;
        config.hotReload = false;
        config.jobThreads = "0";
        std::string error;
        REQUIRE_MESSAGE(engine.init(config, nullptr, &error), error);
        Replication& net = Replication::of(engine);
        net.set_clock([this] { return now; });
        // A home of its own for every engine.
        const Address home = *Address::parse("198.51.100." + std::to_string(++homes) + ":5000");
        net.set_relay_dialer(RelayDialer{[this, home](Address& relayAddress, std::string&) {
            relayAddress = relayAt;
            return network.open(home);
        }});
        engine.step(1);
        return engine;
    }
    void step(int frames = 1) {
        for (int i = 0; i < frames; ++i) {
            now += 16'667;
            relay->update(now);
            for (auto& engine : engines) engine->step(1);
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
    CHECK(server.commands().call("net.host", Json{{"relay", "relay.test:7778"}}).error.dump().find(
              "already has a room") != std::string::npos);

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
