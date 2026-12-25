// The ways into a session besides an address (docs/NETWORKING_REALTIME.md): games found on the local network. The
// discovery runs on a network in memory; the game itself uses the loopback, so that nothing leaves this machine.
#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <memory>
#include <string>

#include "fa/core/fs.h"
#include "fa/platform/net/datagram.h"
#include "fa/platform/net/lan.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/replication.h"
#include "net_call.h"

using namespace fa;
using namespace fa::net;
namespace stdfs = std::filesystem;

namespace {

struct LanProject {
    stdfs::path dir;
    LanProject() {
        dir = fs::make_temp_dir("fa_net_lan").value();
        put("factoria.json", R"({"format": "factoria.project/1", "name": "Carreras", "id": "com.example.lan",
                                 "version": "2.0", "mainScene": "scenes/main.scene.json"})");
        put("scenes/main.scene.json", R"({"format": "factoria.scene/1", "entities": [
              {"id": "car", "components": {"Transform": {}, "Networked": {"relevance": "always"}}}]})");
    }
    ~LanProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void put(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
};

// A computer whose only network card is its own loopback, in memory.
lan::System memory_system(MemoryNetwork& network) {
    lan::System system;
    system.cards = [] {
        NetworkInterface card;
        card.address = *Address::parse("127.0.0.1:0");
        card.loopback = true;
        return std::vector<NetworkInterface>{card};
    };
    system.open = [&network](const Address& bind, const UdpSocketOptions&) -> Result<std::unique_ptr<DatagramSocket>> {
        // The network in memory delivers to the exact address: a socket on every address is on the loopback here.
        auto socket = network.open(
            bind == Address::any(bind.family, bind.port) ? Address::loopback(bind.family, bind.port) : bind);
        if (!socket) return make_error("the address is in use");
        return socket;
    };
    system.join = [](DatagramSocket&, const Address&, const Address&) {};
    return system;
}

struct Node {
    Engine engine;
    Node(const LanProject& project, MemoryNetwork& network, std::uint64_t& now) {
        EngineConfig config;
        config.projectDir = project.dir.generic_string();
        config.headless = true;
        config.graphics = false;
        config.hotReload = false;
        config.jobThreads = "0";
        std::string error;
        REQUIRE_MESSAGE(engine.init(config, nullptr, &error), error);
        Replication& net = Replication::of(engine);
        net.set_clock([&now] { return now; });
        net.set_lan_system(memory_system(network));
        engine.step(1);
    }
    Json call(const char* command, const Json& args) {
        auto r = net_call(engine, command, args);
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result;
    }
    std::string refused(const char* command, const Json& args) {
        auto r = net_call(engine, command, args);
        CHECK_FALSE(r.ok);
        return r.error.dump();
    }
    Json eval(const std::string& code) { return call("script.eval", Json::object({{"code", code}}))["value"]; }
};

}  // namespace

TEST_CASE("net sessions: a game of the local network is found and joined at the address found") {
    LanProject project;
    MemoryNetwork network;
    std::uint64_t now = 1'000'000;
    Node server(project, network, now), client(project, network, now);
    const auto step = [&](int frames) {
        for (int i = 0; i < frames; ++i) {
            now += 16'667;
            server.engine.step(1);
            client.engine.step(1);
        }
    };

    const Json hosted = server.call(
        "net.host", Json{{"port", 0}, {"address", "127.0.0.1"}, {"maxPeers", 7}, {"lan", {{"extra", "harbour"}}}});
    CHECK(hosted["role"] == "server");
    REQUIRE(hosted.contains("lan"));
    CHECK(hosted["lan"]["name"] == "Carreras");
    CHECK(hosted["addresses"].size() == 1);
    CHECK(server.call("net.info", Json::object())["lan"]["extra"] == "harbour");

    client.eval("globalThis.found = null; net.discover({ seconds: 0.5 }).then((games) => { found = games; }); 1");
    CHECK(client.engine.commands()
              .call("script.eval", Json{{"code", "net.discover()"}})
              .error.dump()
              .find("already waiting") != std::string::npos);
    for (int i = 0; i < 120 && client.eval("found === null") == true; ++i) step(1);
    REQUIRE(client.eval("found === null") == false);
    REQUIRE(client.eval("found.length") == 1);
    CHECK(client.eval("found[0].name") == "Carreras");
    CHECK(client.eval("found[0].extra") == "harbour");
    CHECK(client.eval("found[0].version") == "2.0");
    CHECK(client.eval("found[0].players") == 1);
    CHECK(client.eval("found[0].maxPlayers") == 8);
    const std::string address = client.eval("found[0].address").get<std::string>();
    CHECK(hosted["addresses"][0] == address);

    client.call("net.join", Json{{"server", address}});
    for (int i = 0; i < 1200 && client.call("net.info", Json::object()).value("joined", false) == false; ++i) step(1);
    REQUIRE(client.call("net.info", Json::object()).value("joined", false));

    // Who asks now is told of both.
    client.eval("found = null; net.discover({ seconds: 0.5 }).then((games) => { found = games; }); 1");
    for (int i = 0; i < 120 && client.eval("found === null") == true; ++i) step(1);
    REQUIRE(client.eval("found.length") == 1);
    CHECK(client.eval("found[0].players") == 2);

    // Leaving ends the answering with the session.
    server.call("net.leave", Json::object());
    client.eval("found = null; net.discover({ seconds: 0.5 }).then((games) => { found = games; }); 1");
    for (int i = 0; i < 120 && client.eval("found === null") == true; ++i) step(1);
    CHECK(client.eval("found.length") == 0);
}

TEST_CASE("net sessions: what the options of a way in get wrong is said before anything opens") {
    LanProject project;
    MemoryNetwork network;
    std::uint64_t now = 1'000'000;
    Node node(project, network, now);
    const auto says = [&](const char* command, const Json& args, const char* text) {
        const std::string why = node.refused(command, args);
        CHECK_MESSAGE(why.find(text) != std::string::npos, why);
    };
    says("net.host", Json{{"code", "ABC234"}}, "no relay was given");
    says("net.host", Json{{"token", "x"}}, "no relay was given");
    says("net.host", Json{{"relay", "127.0.0.1:7778"}, {"code", "AB"}}, "cannot be a room code");
    says("net.host", Json{{"lan", "yes"}}, "expected object");
    says("net.host", Json{{"lan", {{"nmae", "x"}}}}, "Did you mean 'name'");
    says("net.host", Json{{"lan", {{"name", std::string(65, 'a')}}}, {"port", 0}}, "net.host");
    says("net.join", Json{{"server", {{"relay", "127.0.0.1:7778"}}}}, "room is missing");
    says("net.join", Json{{"server", {{"relay", "127.0.0.1:7778"}, {"room", "ABC10I"}}}}, "is not a room code");
    says("net.join", Json{{"server", {{"relay", "a"}, {"rom", "b"}}}}, "Did you mean 'room'");
    // A script's options reach the engine without the command's schema.
    says("script.eval", Json{{"code", "net.host({ lan: 'yes' })"}}, "not an object");
    says("script.eval", Json{{"code", "net.host({ lan: { nmae: 'x' } })"}}, "Did you mean 'name'");
    says("net.discover", Json{{"seconds", 60}}, "seconds");
    CHECK(node.call("net.info", Json::object())["role"] == "off");
    CHECK(node.call("net.discover", Json{{"seconds", 0.05}})["games"].empty());
}

TEST_CASE("net sessions: a search by command keeps the open session served") {
    LanProject project;
    MemoryNetwork network;
    std::uint64_t now = 1'000'000;
    Node server(project, network, now);
    Node client(project, network, now);
    const Json hosted = server.call("net.host", Json{{"port", 0}, {"address", "127.0.0.1"}});
    client.call("net.join", Json{{"server", hosted["addresses"][0]}});
    const auto step = [&] {
        now += 16'667;
        server.engine.step(1);
        client.engine.step(1);
    };
    for (int i = 0; i < 300 && !client.call("net.info", Json::object()).value("joined", false); ++i) step();
    REQUIRE(client.call("net.info", Json::object()).value("joined", false));
    CHECK(client.call("net.info", Json::object()).value("path", "") == "udp");  // no data channel between native ends

    // The goodbye waits in the server's socket: no frame of the server's runs before the command.
    client.call("net.leave", Json::object());
    REQUIRE(server.call("net.info", Json::object())["peers"].size() == 1);
    CHECK(server.call("net.info", Json::object())["peers"][0].value("path", "") == "udp");
    server.call("net.discover", Json{{"seconds", 0.05}});
    CHECK(server.call("net.info", Json::object())["peers"].empty());
}
