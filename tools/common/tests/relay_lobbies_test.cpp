// The lobbies of a relay (fa/services/lobby.h): players of the real-time transport on the relay's own entrance, on a
// network in memory and the test's own clock.
#include <doctest.h>

#include <memory>
#include <string>
#include <vector>

#include "fa/core/crypto.h"
#include "fa/core/json.h"
#include "fa/platform/net/datagram.h"
#include "fa/platform/net/udp_transport.h"
#include "fa/services/lobby.h"
#include "fa/tooling/relay_server.h"

using namespace fa;
using namespace fa::net;

namespace {

struct LobbyRig {
    MemoryNetwork network;
    Address relayAt = *Address::parse("203.0.113.1:7778");
    std::unique_ptr<RelayServer> relay;
    std::uint64_t now = 1'000'000;
    int homes = 0;

    struct Player {
        std::unique_ptr<UdpTransport> transport;
        std::vector<Json> heard;
        bool connected = false, gone = false;
    };
    std::vector<std::unique_ptr<Player>> players;

    explicit LobbyRig(RelayConfig config) {
        std::vector<std::unique_ptr<DatagramSocket>> entrances;
        entrances.push_back(network.open(relayAt));
        auto made = RelayServer::make(config, std::move(entrances));
        REQUIRE_MESSAGE(made.ok(), made.error().message);
        relay = std::move(*made);
    }
    void step() {
        now += 16'667;
        relay->update(now);
        for (auto& player : players) {
            if (!player->transport) continue;
            player->transport->update(now);
            Event event;
            while (player->transport->poll(event)) {
                if (event.type == Event::Type::Connected) player->connected = true;
                if (event.type == Event::Type::Disconnected) player->gone = true;
                if (event.type == Event::Type::Message)
                    player->heard.push_back(Json::parse(event.data.begin(), event.data.end()));
            }
        }
    }
    Player& add() {
        players.push_back(std::make_unique<Player>());
        Player& player = *players.back();
        UdpConfig config;
        config.gameVersion = lobby::kTransportVersion;
        auto made =
            UdpTransport::connect(network.open(*Address::parse("198.51.100." + std::to_string(++homes) + ":5000")),
                                  relayAt, std::nullopt, config);
        REQUIRE_MESSAGE(made.ok(), made.error().message);
        player.transport = std::move(*made);
        for (int i = 0; i < 600 && !player.connected; ++i) step();
        REQUIRE(player.connected);
        return player;
    }
    Json ask(Player& player, const Json& message) {
        const std::string text = message.dump();
        const std::size_t before = player.heard.size();
        REQUIRE(player.transport->send(player.transport->peers().at(0), crypto::as_bytes(text)).ok());
        for (int i = 0; i < 600; ++i) {
            step();
            for (std::size_t h = before; h < player.heard.size(); ++h) {
                const std::string op = player.heard[h].value("op", "");
                if (op == "ok" || op == "error") return player.heard[h];
            }
        }
        FAIL("no answer to " << text);
        return {};
    }
};

}  // namespace

TEST_CASE("relay lobbies: players meet on the relay's entrance, and whoever goes is out of the lobby") {
    RelayConfig config;
    config.lobbies = true;
    LobbyRig rig(config);
    auto &a = rig.add(), &b = rig.add();
    const Json hello = Json::object({{"op", "hello"}, {"game", "com.example.game"}});
    CHECK(rig.ask(a, hello)["op"] == "ok");
    CHECK(rig.ask(b, hello)["op"] == "ok");
    const Json made = rig.ask(a, Json::object({{"op", "quick"}, {"players", 2}}));
    CHECK(made["created"] == true);
    CHECK(rig.ask(b, Json::object({{"op", "quick"}, {"players", 2}}))["created"] == false);
    CHECK(rig.relay->counts().lobbies == 1);
    CHECK(rig.relay->counts().lobbyPlayers == 2);
    CHECK(rig.relay->counts().rooms == 0);

    b.transport->close("bye");
    for (int i = 0; i < 120; ++i) rig.step();
    CHECK(rig.relay->counts().lobbyPlayers == 1);
    REQUIRE(a.heard.back()["op"] == "lobby");
    CHECK(a.heard.back()["lobby"]["members"].size() == 1);

    // One who stops answering is gone after the transport's timeout, and the lobby with its last member.
    a.transport.reset();
    for (int i = 0; i < 900 && rig.relay->counts().lobbies > 0; ++i) rig.step();
    CHECK(rig.relay->counts().lobbies == 0);
    CHECK(rig.relay->counts().lobbyPlayers == 0);
}

TEST_CASE("relay lobbies: a connection that never says hello is closed, whoever is in a lobby stays") {
    RelayConfig config;
    config.lobbies = true;
    LobbyRig rig(config);
    auto &member = rig.add(), &silent = rig.add();
    REQUIRE(rig.ask(member, Json::object({{"op", "hello"}, {"game", "com.example.game"}}))["op"] == "ok");
    REQUIRE(rig.ask(member, Json::object({{"op", "create"}}))["op"] == "ok");
    for (int i = 0; i < 900 && !silent.gone; ++i) rig.step();  // 15 s
    CHECK(silent.gone);
    CHECK_FALSE(member.gone);
    CHECK(rig.relay->counts().lobbyPlayers == 1);
}

TEST_CASE("relay lobbies: a relay without them answers nobody who asks for one") {
    LobbyRig rig(RelayConfig{});
    UdpConfig config;
    config.gameVersion = lobby::kTransportVersion;
    config.timeoutSeconds = 2;
    auto made = UdpTransport::connect(rig.network.open(*Address::parse("198.51.100.9:5000")), rig.relayAt, std::nullopt,
                                      config);
    REQUIRE(made.ok());
    bool connected = false, failed = false;
    for (int i = 0; i < 400 && !failed; ++i) {
        rig.step();
        (*made)->update(rig.now);
        Event event;
        while ((*made)->poll(event)) {
            connected = connected || event.type == Event::Type::Connected;
            failed = failed || event.type == Event::Type::Disconnected;
        }
    }
    CHECK(failed);
    CHECK_FALSE(connected);
}
