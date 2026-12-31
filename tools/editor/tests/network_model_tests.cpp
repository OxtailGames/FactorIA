// The numbers of the Profiler's Network tab: rates from two readings of net.info and net.stats.
#include <doctest.h>

#include <filesystem>
#include <fstream>

#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/net_play.h"
#include "network_model.h"

using namespace fa;
using namespace fa::editor;

namespace {

Json server_reading(double tick, double sent, double positionBytes, double healthBytes) {
    Json fields = Json::array({Json::object({{"field", "Transform.position"}, {"bytes", positionBytes}}),
                               Json::object({{"field", "Health.hp"}, {"bytes", healthBytes}})});
    Json boss = Json::object(
        {{"netId", 2}, {"id", "boss"}, {"owner", 0}, {"bytes", positionBytes + healthBytes}, {"fields", fields}});
    Json ant = Json::object({{"netId", 1}, {"id", "ant"}, {"owner", 1}, {"bytes", 10}, {"fields", Json::array()}});
    Json peer =
        Json::object({{"id", 1}, {"stateBytes", sent / 2}, {"ackMs", 40}, {"transport", "net"}, {"connection", 7}});
    return Json::object(
        {{"role", "server"}, {"tick", tick}, {"peers", Json::array({peer})}, {"entities", Json::array({ant, boss})}});
}

Json wire_reading(double sent, double received) {
    Json peer = Json::object({{"id", 7},
                              {"rttMs", 120.5},
                              {"lossPercent", 2.0},
                              {"bytesSent", sent},
                              {"bytesReceived", received},
                              {"path", "udp"}});
    return Json::object(
        {{"transports", Json::array({Json::object({{"name", "net"}, {"peers", Json::array({peer})}})})}});
}

}  // namespace

TEST_CASE("network model: rates are what was added over the last window, per peer, entity and field") {
    NetworkModel model;
    CHECK(model.role().empty());
    model.add(10.0, server_reading(100, 1000, 100, 50), wire_reading(1000, 200));
    // One reading has no rate yet.
    CHECK(model.totals().outPerSecond == 0.0);
    CHECK(model.entities(NetSort::Rate, 10).at(0).perSecond == 0.0);
    model.add(11.0, server_reading(160, 3000, 700, 60), wire_reading(3000, 700));

    CHECK(model.role() == "server");
    CHECK(model.totals().outPerSecond == doctest::Approx(2000.0));
    CHECK(model.totals().inPerSecond == doctest::Approx(500.0));
    CHECK_FALSE(model.totals().corrections);
    CHECK_FALSE(model.totals().rollbacks);

    const auto peers = model.peers();
    REQUIRE(peers.size() == 1);
    CHECK(peers[0].who == "peer 1");
    CHECK(peers[0].connection);
    CHECK(peers[0].path == "udp");
    CHECK(peers[0].rttMs == doctest::Approx(120.5));
    CHECK(peers[0].lossPercent == doctest::Approx(2.0));
    CHECK(peers[0].statePerSecond == doctest::Approx(1000.0));

    const auto byRate = model.entities(NetSort::Rate, 10);
    REQUIRE(byRate.size() == 2);
    CHECK(byRate[0].entity == "boss");
    CHECK(byRate[0].perSecond == doctest::Approx(610.0));
    CHECK(byRate[0].bytes == 760);
    CHECK(byRate[1].perSecond == 0.0);
    CHECK(model.entities(NetSort::Name, 10).at(0).entity == "ant");
    CHECK(model.entities(NetSort::Total, 1).at(0).entity == "boss");
    CHECK(model.entities(NetSort::Total, 1).size() == 1);

    const auto fields = model.fields(NetSort::Rate, 10);
    REQUIRE(fields.size() == 2);
    CHECK(fields[0].field == "Transform.position");
    CHECK(fields[0].perSecond == doctest::Approx(600.0));
    CHECK(fields[1].perSecond == doctest::Approx(10.0));

    // Old readings leave the window: after three still seconds the rates are back to nothing.
    for (int i = 0; i < 6; ++i)
        model.add(11.5 + 0.5 * i, server_reading(170 + i, 3000, 700, 60), wire_reading(3000, 700));
    CHECK(model.totals().outPerSecond == 0.0);
    CHECK(model.entities(NetSort::Rate, 10).at(0).perSecond == 0.0);
}

TEST_CASE("network model: corrections and rollbacks, a new session starts over, and any answer is safe") {
    NetworkModel model;
    const auto client = [](double tick, double corrections, double rollbacks, double stalls) {
        return Json::object({{"role", "client"},
                             {"tick", tick},
                             {"prediction", Json::object({{"corrections", corrections}})},
                             {"match", Json::object({{"rollbacks", rollbacks}, {"stalls", stalls}})},
                             {"entities", Json::array({Json::object({{"netId", 3}, {"id", "me"}, {"bytes", 40}})})}});
    };
    model.add(1.0, client(10, 2, 0, 0), wire_reading(100, 100));
    model.add(3.0, client(130, 8, 4, 1), wire_reading(100, 4100));
    CHECK(model.totals().corrections);
    CHECK(model.totals().rollbacks);
    CHECK(model.totals().correctionsPerSecond == doctest::Approx(3.0));
    CHECK(model.totals().rollbacksPerSecond == doctest::Approx(2.0));
    CHECK(model.totals().stallsPerSecond == doctest::Approx(0.5));
    CHECK(model.peers().at(0).who == "server");
    CHECK(model.peers().at(0).inPerSecond == doctest::Approx(2000.0));

    // The tick went back: another session, so nothing of the last one counts.
    model.add(3.5, client(1, 0, 0, 0), wire_reading(10, 10));
    CHECK(model.totals().inPerSecond == 0.0);

    model.add(4.0, Json::object({{"role", "off"}, {"disconnected", "the server closed"}}), Json::object());
    CHECK(model.role() == "off");
    CHECK(model.disconnected() == "the server closed");
    CHECK(model.peers().empty());
    CHECK(model.entities(NetSort::Rate, 10).empty());

    // A device's words: wrong types everywhere.
    const Json odd = Json::parse(R"({"role":"server","tick":"soon","peers":[5,{"id":"x","stateBytes":[],
        "connection":{}}],"entities":[null,{"netId":-4,"id":7,"bytes":"many","fields":{"a":1}}],
        "prediction":3,"match":"no"})");
    const Json wire = Json::parse(R"({"transports":[1,{"name":2,"peers":"none"},{"peers":[{"bytesSent":1e300}]}]})");
    model.add(5.0, odd, wire);
    model.add(6.0, odd, wire);
    CHECK(model.entities(NetSort::Total, 10).size() == 1);
    CHECK(model.peers().size() == 1);  // the one object, matched to the one connection
    model.add(7.0, Json(3), Json("x"));
    model.clear();
    CHECK(model.role().empty());
}

TEST_CASE("network feed: asks now and then, waits for a slow game without blocking and says why it failed") {
    NetworkModel model;
    NetworkFeed feed;
    std::vector<std::shared_ptr<DeviceCall>> calls;
    const auto ask = [&calls](const std::string& command) {
        auto call = std::make_shared<DeviceCall>();
        call->result = command == "net.info" ? Json::object({{"role", "off"}}) : Json::object();
        calls.push_back(call);
        return call;
    };
    const auto answer = [&calls](bool ok) {
        for (std::size_t i = calls.size() - 2; i < calls.size(); ++i) {
            calls[i]->done = true;
            calls[i]->ok = ok;
            calls[i]->error = Json::object({{"message", "nobody there"}});
        }
    };
    feed.tick(0.0, ask, model);
    feed.tick(0.1, ask, model);
    CHECK(calls.size() == 2);  // still waited for
    CHECK(model.role().empty());
    CHECK(feed.until_next(0.1) == doctest::Approx(NetworkFeed::kAnswerPoll));  // the panel asks for this frame
    answer(true);
    feed.tick(0.2, ask, model);
    CHECK(model.role() == "off");
    CHECK(feed.until_next(0.2) == doctest::Approx(0.3));  // the next question
    CHECK(feed.until_next(9.0) == doctest::Approx(0.0));
    feed.tick(0.3, ask, model);
    CHECK(calls.size() == 2);  // not before kEvery
    feed.tick(0.6, ask, model);
    CHECK(calls.size() == 4);
    answer(false);
    feed.tick(0.7, ask, model);
    CHECK(feed.error() == "nobody there");

    feed.tick(2.0, ask, model);
    feed.tick(2.0 + NetworkFeed::kTimeout, ask, model);
    CHECK(feed.error() == "The game did not answer.");
    CHECK(calls[4]->cancelled.load());

    feed.tick(40.0, ask, model);
    feed.reset();
    CHECK(feed.error().empty());
    CHECK(calls[6]->cancelled.load());

    // Without the traffic (another tab is open) only net.info is asked; the first tick that wants it asks at once.
    calls.clear();
    feed.tick(50.0, ask, model, false);
    REQUIRE(calls.size() == 1);
    calls[0]->done = calls[0]->ok = true;
    feed.tick(50.1, ask, model, false);
    CHECK(feed.error().empty());
    CHECK(model.role() == "off");
    feed.tick(50.2, ask, model, false);
    CHECK(calls.size() == 1);  // not before kEvery
    feed.tick(50.2, ask, model, true);
    CHECK(calls.size() == 3);
}

// The shape of the real answers: a server and a client of this process.
TEST_CASE("network model: reads what a session's net.info and net.stats answer") {
    namespace stdfs = std::filesystem;
    const stdfs::path dir = fs::make_temp_dir("fa_net_model").value();
    const auto put = [&dir](const char* name, const char* text) {
        stdfs::create_directories((dir / name).parent_path());
        std::ofstream(dir / name, std::ios::binary) << text;
    };
    put("factoria.json", R"({"format":"factoria.project/1","name":"Seen","id":"com.example.seen",
        "mainScene":"scenes/main.scene.json","display":{"width":128,"height":128}})");
    put("scenes/main.scene.json", R"({"format":"factoria.scene/1","entities":[
        {"id":"cam","components":{"Camera":{}}},
        {"id":"block","components":{"Transform":{"position":[0,0,0]},"Networked":{"relevance":"always"},
          "Script":{"path":"scripts/move.js"}}}]})");
    put("scripts/move.js", R"(
import { Behaviour, net } from "factoria";
export default class Move extends Behaviour {
  onFixedUpdate() { if (net.role !== "client") this.entity.position.x += 1; }
}
)");
    {
        EngineConfig config;
        config.projectDir = fs::path_to_utf8(dir);
        config.graphics = false;
        Engine server;
        std::string error;
        REQUIRE_MESSAGE(server.init(config, nullptr, &error), error);
        net::NetPlayOptions options;
        options.clients = 1;
        auto session = net::NetPlaySession::start(server, options);
        REQUIRE_MESSAGE(session.ok(), (session.ok() ? std::string() : session.error().message));
        net::NetPlaySession& play = *session.value();
        const auto step = [&] {
            play.run_as(0, [&] { server.step(1); });
            play.run_as(1, [&] { play.client(1).step(1); });
            play.advance(1.0 / 60.0);
        };
        REQUIRE(play.connect([&] { server.step(1); }).ok());
        for (int i = 0; i < 60; ++i) step();

        NetworkModel onServer, onClient;
        const auto read = [](Engine& engine, NetworkModel& model, double seconds) {
            const CommandResult info = engine.commands().call("net.info", Json::object());
            const CommandResult stats = engine.commands().call("net.stats", Json::object());
            REQUIRE(info.ok);
            REQUIRE(stats.ok);
            model.add(seconds, info.result, stats.result);
        };
        read(server, onServer, 0.0);
        read(play.client(1), onClient, 0.0);
        for (int i = 0; i < 60; ++i) step();
        read(server, onServer, 1.0);
        read(play.client(1), onClient, 1.0);

        CHECK(onServer.role() == "server");
        CHECK(onClient.role() == "client");
        REQUIRE(onServer.peers().size() == 1);
        CHECK(onServer.peers()[0].connection);  // net.info's peer found in net.stats
        CHECK(onServer.peers()[0].outPerSecond > 0.0);
        CHECK(onServer.peers()[0].statePerSecond > 0.0);
        CHECK(onServer.entities(NetSort::Rate, 10).at(0).entity == "block");
        CHECK(onServer.entities(NetSort::Rate, 10).at(0).perSecond > 0.0);
        CHECK(onServer.fields(NetSort::Rate, 10).at(0).perSecond > 0.0);
        REQUIRE(onClient.peers().size() == 1);
        CHECK(onClient.peers()[0].who == "server");
        CHECK(onClient.peers()[0].inPerSecond > 0.0);
        CHECK(onClient.entities(NetSort::Rate, 10).at(0).perSecond > 0.0);
    }
    std::error_code ignored;
    stdfs::remove_all(dir, ignored);
}
