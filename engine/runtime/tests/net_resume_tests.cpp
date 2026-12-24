// A client that loses its connection and comes back (docs/MULTIPLAYER.md, "When somebody drops"): a server and its
// clients of one process over memory pairs whose cable the test cuts, on a clock the test moves.
#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/platform/net/transport.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/replication.h"
#include "fa/scene/networked.h"

using namespace fa;
using namespace fa::net;
namespace stdfs = std::filesystem;

namespace {

struct ResumeProject {
    stdfs::path dir;
    ResumeProject() {
        dir = fs::make_temp_dir("fa_net_resume").value();
        put("factoria.json", R"({"format": "factoria.project/1", "name": "Vuelta", "id": "com.example.resume",
                                 "mainScene": "scenes/main.scene.json"})");
        put("scenes/main.scene.json", R"({"format": "factoria.scene/1", "entities": [
              {"id": "rules", "components": {"Script": {"path": "scripts/rules.js"}}},
              {"id": "car", "components": {"Transform": {}, "Networked": {"relevance": "always"}}},
              {"id": "kart", "components": {"Transform": {}, "Networked": {"relevance": "always",
                                                                           "onOwnerLeft": "despawn"}}}]})");
        put("scripts/rules.js", R"JS(
import { Behaviour, game, net } from "factoria";
export default class Rules extends Behaviour {
  seen = [];
  onStart() {
    for (const name of ["netJoined", "netLeft", "netReconnecting", "netReconnected"])
      game.on(name, ({ peer }) => this.seen.push(name + " " + peer));
  }
}
)JS");
        put("prefabs/coin.prefab.json", R"({"format": "factoria.prefab/1", "entity": {"id": "coin", "components": {
              "Transform": {}, "Networked": {"relevance": "always"}}}})");
    }
    ~ResumeProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void put(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
};

// A memory transport whose cable can be cut: nothing passes any more, and this end is told its connection timed out,
// as a UDP one that hears nothing is.
struct Cable {
    bool cut = false;
    std::unique_ptr<Transport> kept;  // what a cut end let go of: destroying it would say goodbye
};
class Cuttable final : public Transport {
public:
    Cuttable(std::unique_ptr<Transport> inner, std::shared_ptr<Cable> cable, std::vector<std::vector<u8>>* sent)
        : inner_(std::move(inner)), cable_(std::move(cable)), sent_(sent) {}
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
        if (sent_) sent_->emplace_back(data.begin(), data.end());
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
    std::vector<std::vector<u8>>* sent_;
    bool told_ = false;
};

struct Node {
    Engine engine;
    Replication* net = nullptr;
    std::vector<std::string> events;
    // A client's ways to the server, the newest last: the two ends of each.
    std::vector<std::pair<std::shared_ptr<Cable>, std::shared_ptr<Cable>>> cables;
    std::vector<std::vector<u8>> sent;  // what the client put on them
    bool reachable = true;

    Json eval(const std::string& code) {
        auto r = engine.commands().call("script.eval", Json::object({{"code", code}}));
        INFO(code, ": ", r.error.dump());
        REQUIRE(r.ok);
        return r.result["value"];
    }
    std::string seen() { return eval("world.find('rules').behaviour.seen.join(', ')").get<std::string>(); }
    Networked* networked(const char* id) {
        const Entity e = engine.world().find_by_id(id);
        return e == kNullEntity ? nullptr : engine.world().get<Networked>(e);
    }
    int count(const std::string& event) const {
        return static_cast<int>(std::count(events.begin(), events.end(), event));
    }
};

const char* name_of(NetEvent::Type type) {
    switch (type) {
        case NetEvent::Type::Joined: return "joined";
        case NetEvent::Type::Left: return "left";
        case NetEvent::Type::Reconnecting: return "reconnecting";
        case NetEvent::Type::Reconnected: return "reconnected";
        case NetEvent::Type::Disconnected: return "disconnected";
        default: return nullptr;
    }
}

struct Rig {
    ResumeProject project;
    std::uint64_t now = 1;
    ServerOptions options;
    std::unique_ptr<Node> server;
    std::vector<std::unique_ptr<Node>> clients;
    std::string lost;  // why a client's session ended

    std::unique_ptr<Node> start() {
        auto node = std::make_unique<Node>();
        EngineConfig config;
        config.projectDir = project.dir.generic_string();
        config.headless = true;
        config.graphics = false;
        config.hotReload = false;
        config.jobThreads = "0";
        std::string error;
        REQUIRE_MESSAGE(node->engine.init(config, nullptr, &error), error);
        node->net = &Replication::of(node->engine);
        node->net->set_clock([this] { return now; });
        node->net->add_listener([this, n = node.get()](const NetEvent& event) {
            if (const char* name = name_of(event.type)) n->events.push_back(name + std::string(" ") +
                                                                           std::to_string(event.peer));
            if (event.type == NetEvent::Type::Disconnected) lost = event.text;
        });
        node->engine.step(1);
        return node;
    }
    explicit Rig(ServerOptions o = {}) : options(o), server(start()) {}

    // One more cable to the server; the client's end of it.
    std::unique_ptr<Transport> plug(Node& client) {
        auto [a, b] = make_memory_pair();
        auto serverEnd = std::make_shared<Cable>();
        auto clientEnd = std::make_shared<Cable>();
        client.cables.emplace_back(serverEnd, clientEnd);
        REQUIRE(server->net->host(std::make_unique<Cuttable>(std::move(a), serverEnd, nullptr), options));
        return std::make_unique<Cuttable>(std::move(b), clientEnd, &client.sent);
    }
    Node& connect() {
        auto node = start();
        Node* n = node.get();
        const TransportFactory again = [this, n]() -> Result<std::unique_ptr<Transport>> {
            if (!n->reachable) return make_error("the network is off");
            return plug(*n);
        };
        REQUIRE(n->net->join(plug(*n), again));
        clients.push_back(std::move(node));
        REQUIRE(until([n] { return n->net->joined(); }));
        step(5);
        return *clients.back();
    }
    void cut(Node& client, bool serverToo = true) {
        client.cables.back().second->cut = true;
        if (serverToo) client.cables.back().first->cut = true;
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
};

}  // namespace

TEST_CASE("net resume: a client that drops comes back by itself with its number and its entities") {
    Rig rig;
    Node& client = rig.connect();
    const std::uint32_t peer = client.net->local_peer();
    REQUIRE(peer != 0);
    REQUIRE(rig.server->net->set_owner(rig.server->engine.world().find_by_id("car"), peer));
    const std::string gold =
        rig.server->eval("world.spawnPrefab('prefabs/coin.prefab.json').id").get<std::string>();
    REQUIRE(rig.until([&] { return client.networked(gold.c_str()) != nullptr; }));

    rig.cut(client);
    rig.step(2);
    CHECK_FALSE(client.net->joined());
    CHECK(client.net->role() == SessionRole::Client);
    CHECK(client.count("reconnecting " + std::to_string(peer)) == 1);
    CHECK(client.networked(gold.c_str()) != nullptr);  // the world stays until the server answers
    REQUIRE(rig.until([&] { return client.net->joined(); }));
    rig.step(10);

    CHECK(client.net->local_peer() == peer);
    CHECK(client.count("reconnected " + std::to_string(peer)) == 1);
    CHECK(client.count("joined " + std::to_string(peer)) == 1);
    CHECK(rig.server->count("reconnecting " + std::to_string(peer)) == 1);
    CHECK(rig.server->count("reconnected " + std::to_string(peer)) == 1);
    CHECK(rig.server->count("joined " + std::to_string(peer)) == 1);
    CHECK(rig.server->count("left " + std::to_string(peer)) == 0);
    CHECK(rig.server->net->peers() == std::vector<std::uint32_t>{peer});
    REQUIRE(client.networked("car"));
    CHECK(client.networked("car")->owner == static_cast<std::int32_t>(peer));
    // Once, not the old one and a new one.
    int coins = 0;
    client.engine.world().each<Networked>([&](Entity, Networked&) { ++coins; });
    CHECK(coins == 3);
    CHECK(client.networked(gold.c_str()) != nullptr);
    CHECK(rig.server->seen() == "netJoined 1, netReconnecting 1, netReconnected 1");
    CHECK(client.seen() == "netReconnected 1");  // the scene was loaded again
}

TEST_CASE("net resume: a client that notices first takes over its own connection, and a used secret is refused") {
    Rig rig;
    Node& client = rig.connect();
    const std::uint32_t peer = client.net->local_peer();
    client.sent.clear();
    rig.cut(client, false);  // the server still hears nothing wrong
    REQUIRE(rig.until([&] { return rig.server->count("reconnected " + std::to_string(peer)) == 1; }));
    REQUIRE(rig.until([&] { return client.net->joined(); }));
    CHECK(rig.server->count("reconnecting " + std::to_string(peer)) == 1);
    CHECK(rig.server->net->peers() == std::vector<std::uint32_t>{peer});

    // The first thing sent on the new cable is the hello that shows the secret.
    REQUIRE_FALSE(client.sent.empty());
    const std::vector<u8> hello = client.sent.front();
    REQUIRE(hello.size() > 20);
    std::vector<u8> wrong = hello;
    wrong[wrong.size() - 3] ^= 0x10;
    // What the server answers a hello put on a cable of its own; true when it takes it.
    const auto answered = [&](const std::vector<u8>& bytes) {
        auto [a, b] = make_memory_pair();
        REQUIRE(rig.server->net->host(std::move(a), rig.options));
        REQUIRE(b->send(1, bytes, {}));
        std::string answer;
        for (int i = 0; i < 20 && answer.empty(); ++i) {
            rig.step();
            b->update(rig.now);
            Event event;
            while (b->poll(event))
                if (event.type == Event::Type::Message && !event.data.empty())
                    answer.assign(event.data.begin(), event.data.end());
        }
        REQUIRE_FALSE(answer.empty());
        const bool welcome = answer.front() == 16;
        CHECK((welcome || answer.find("does not keep a place") != std::string::npos));
        b->close("done");
        rig.step(3);
        return welcome;
    };
    CHECK_FALSE(answered(hello));  // used: the client has shown it has the new one
    CHECK_FALSE(answered(wrong));
    CHECK(rig.server->net->peers() == std::vector<std::uint32_t>{peer});
    CHECK(client.net->joined());
}

TEST_CASE("net resume: a place is kept for reconnectSeconds, then the client is gone and its entities go their way") {
    ServerOptions options;
    options.reconnectSeconds = 3;
    options.maxPeers = 1;
    Rig rig(options);
    Node& client = rig.connect();
    const std::uint32_t peer = client.net->local_peer();
    World& world = rig.server->engine.world();
    REQUIRE(rig.server->net->set_owner(world.find_by_id("car"), peer));
    REQUIRE(rig.server->net->set_owner(world.find_by_id("kart"), peer));

    client.reachable = false;
    rig.cut(client);
    rig.step(60);  // one second
    CHECK(rig.server->net->peers().empty());
    CHECK(rig.server->count("left " + std::to_string(peer)) == 0);
    CHECK(rig.server->networked("car")->owner == static_cast<std::int32_t>(peer));
    CHECK(rig.server->net->info()["reconnecting"] == Json::array({peer}));
    // Its place counts: the server has no room for another.
    auto other = rig.start();
    REQUIRE(other->net->join(rig.plug(*other)));
    rig.clients.push_back(std::move(other));
    rig.step(10);
    CHECK(rig.lost == "the server is full");

    rig.step(180);
    CHECK(rig.server->count("left " + std::to_string(peer)) == 1);
    CHECK(rig.server->networked("car")->owner == 0);            // "keep", the default
    CHECK(world.find_by_id("kart") == kNullEntity);             // "despawn"
    CHECK(client.net->role() == SessionRole::Off);
    CHECK(rig.lost.find("could not connect again in 3 s: the network is off") == 0);
    CHECK(client.count("disconnected 0") == 1);
}

TEST_CASE("net resume: whoever leaves on purpose is not waited for, and reconnectSeconds 0 waits for nobody") {
    {
        Rig rig;
        Node& client = rig.connect();
        const std::uint32_t peer = client.net->local_peer();
        client.net->leave();
        rig.step(5);
        CHECK(rig.server->count("left " + std::to_string(peer)) == 1);
        CHECK(rig.server->count("reconnecting " + std::to_string(peer)) == 0);
    }
    ServerOptions options;
    options.reconnectSeconds = 0;
    Rig rig(options);
    Node& client = rig.connect();
    const std::uint32_t peer = client.net->local_peer();
    rig.cut(client);
    rig.step(5);
    CHECK(rig.server->count("left " + std::to_string(peer)) == 1);
    CHECK(client.net->role() == SessionRole::Off);
    CHECK(rig.lost == "nothing heard from the peer");
}

TEST_CASE("net resume: a server that closes is not connected to again") {
    Rig rig;
    Node& client = rig.connect();
    rig.server->net->leave("the match is over");
    rig.step(5);
    CHECK(client.net->role() == SessionRole::Off);
    CHECK(client.count("reconnecting " + std::to_string(1)) == 0);
}
