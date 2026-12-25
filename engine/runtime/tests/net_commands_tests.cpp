// net.stats and net.simulate through the engine: the transports of Engine::net_hub(), what is measured, the bad network
// and the errors that teach.
#include <doctest.h>

#include <filesystem>
#include <fstream>

#include "fa/core/fs.h"
#include "fa/platform/net/hub.h"
#include "fa/platform/net/udp_transport.h"
#include "fa/runtime/engine.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

struct NetProject {
    stdfs::path dir;
    NetProject() {
        dir = fs::make_temp_dir("fa_net_test").value();
        put("factoria.json", R"({"format": "factoria.project/1", "name": "Net Test", "id": "com.example.net",
                                 "mainScene": "scenes/main.scene.json"})");
        put("scenes/main.scene.json", R"({"format": "factoria.scene/1", "entities": []})");
    }
    ~NetProject() {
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
        c.headless = true;
        c.graphics = false;
        c.hotReload = false;
        return c;
    }
};

Json call(Engine& e, const char* command, const Json& args) {
    auto r = e.commands().call(command, args);
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    return r.result;
}

std::string refused(Engine& e, const char* command, const Json& args) {
    auto r = e.commands().call(command, args);
    REQUIRE_FALSE(r.ok);
    return r.error.dump();
}

}  // namespace

TEST_CASE("net commands: the connections of the engine, and a bad network on them") {
    NetProject p;
    Engine engine;
    std::string err;
    REQUIRE_MESSAGE(engine.init(p.config(), nullptr, &err), err);
    CHECK(call(engine, "net.stats", Json::object())["transports"].empty());
    CHECK(engine.commands().info("net.stats")->readOnly);
    CHECK_FALSE(engine.commands().info("net.simulate")->readOnly);
    for (const char* name : {"net.stats", "net.simulate"}) {
        const Json schema = engine.commands().info(name)->inputSchema;
        for (auto it = schema["properties"].begin(); it != schema["properties"].end(); ++it)
            CHECK_MESSAGE(it.value().contains("description"), it.key());
    }

    // Conditions set before there is any connection reach the ones opened later.
    Json set = call(engine, "net.simulate", Json{{"delayMs", 20}, {"seed", 3}});
    CHECK(set["transports"].empty());
    CHECK(set["simulated"]["delayMs"] == 20);

    net::MemoryNetwork network;
    const auto identity = net::NetIdentity::generate();
    REQUIRE(identity.ok());
    const net::Address at = *net::Address::parse("10.0.0.1:7000");
    std::vector<std::unique_ptr<net::DatagramSocket>> sockets;
    sockets.push_back(network.open(at));
    auto server = net::UdpTransport::listen(std::move(sockets), *identity, {});
    REQUIRE(server.ok());
    auto client =
        net::UdpTransport::connect(network.open(*net::Address::parse("10.0.0.2:7000")), at, identity->publicKey, {});
    REQUIRE(client.ok());
    auto [left, right] = net::make_memory_pair();
    auto host = engine.net_hub().add("host", std::move(*server));
    auto join = engine.net_hub().add("client", std::move(*client));
    auto local = engine.net_hub().add("local", std::move(left));
    REQUIRE(host.ok());
    REQUIRE(join.ok());
    REQUIRE(local.ok());
    CHECK_FALSE(engine.net_hub().add("local", std::move(right)).ok());
    CHECK((*local)->can_simulate());  // wrapped: a transport in memory has no network of its own
    CHECK(engine.net_hub().conditions("local").delayMs == 20);

    u64 now = 1'000'000;
    for (int i = 0; i < 200; ++i) {
        now += 10'000;
        (*join)->update(now);
        (*host)->update(now);
    }
    Json stats = call(engine, "net.stats", Json::object());
    REQUIRE(stats["transports"].size() == 3);
    CHECK(stats["transports"][0]["name"] == "client");
    CHECK(stats["transports"][1]["name"] == "host");
    CHECK(stats["transports"][2]["kind"] == "memory");
    const Json peer = call(engine, "net.stats", Json{{"transport", "client"}})["transports"][0]["peers"][0];
    CHECK(peer["address"] == "10.0.0.1:7000");
    CHECK(peer["rttMs"].get<double>() >= 40);  // twice the delay of one end, and the other has it too
    CHECK(peer["mtu"].get<int>() > 0);
    CHECK(peer["path"] == stats["transports"][0]["kind"]);  // no data channel between native ends

    // One transport only, then all off.
    call(engine, "net.simulate", Json{{"loss", 0.5}, {"transport", "client"}});
    CHECK(engine.net_hub().conditions("client").loss == 0.5);
    CHECK(engine.net_hub().conditions("host").loss == 0);
    call(engine, "net.simulate", Json::object());
    CHECK_FALSE(engine.net_hub().conditions("client").any());
    CHECK_FALSE(engine.net_hub().conditions("host").any());

    CHECK(refused(engine, "net.stats", Json{{"transport", "hots"}}).find("host") != std::string::npos);
    CHECK(refused(engine, "net.simulate", Json{{"loss", 2}}).find("maximum") != std::string::npos);
    CHECK(refused(engine, "net.simulate", Json{{"delay", 2}}).find("delayMs") != std::string::npos);
    CHECK(refused(engine, "net.simulate", Json{{"delayMs", "fast"}}).find("delayMs") != std::string::npos);
    CHECK(refused(engine, "net.simulate", Json{{"seed", 1.5}}).find("seed") != std::string::npos);
    CHECK_FALSE(engine.net_hub().conditions().any());

    CHECK(engine.net_hub().remove("local"));
    CHECK_FALSE(engine.net_hub().remove("local"));
    engine.shutdown();
    CHECK(engine.net_hub().names().empty());
}
