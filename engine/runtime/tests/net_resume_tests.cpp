// A client that loses its connection and comes back (docs/MULTIPLAYER.md, "When somebody drops"): a server and its
// clients of one process over memory pairs whose cable the test cuts, on a clock the test moves.
#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <memory>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/platform/input.h"
#include "fa/platform/net/transport.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/replication.h"
#include "fa/scene/components.h"
#include "fa/scene/networked.h"
#include "fa/scene/world.h"
#include "net_call.h"
#include "script_arena_env.h"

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
        put("scenes/other.scene.json", R"({"format": "factoria.scene/1", "entities": [
              {"id": "rules", "components": {"Script": {"path": "scripts/rules.js"}}}]})");
        put("prefabs/coin.prefab.json", R"({"format": "factoria.prefab/1", "entity": {"id": "coin", "components": {
              "Transform": {}, "Networked": {"relevance": "always"}}}})");
    }
    // A character its player's machine predicts, and that anything but its own machine moving it would give away.
    void predict() const {
        put("factoria.json", R"({"format": "factoria.project/1", "name": "Vuelta", "id": "com.example.resume",
                                 "mainScene": "scenes/main.scene.json", "input": {"actions": {"right": ["D"], "fire": ["Space"]}}})");
        put("scenes/main.scene.json", R"({"format": "factoria.scene/1", "entities": [
              {"id": "walker", "components": {"Transform": {}, "Script": {"path": "scripts/walker.js"},
               "Networked": {"fields": ["Transform.position"], "relevance": "always", "predict": true}}}]})");
        put("prefabs/shot.prefab.json", R"({"format": "factoria.prefab/1", "entity": {"id": "shot", "components": {
              "Transform": {}, "Networked": {"relevance": "always", "predict": true}}}})");
        put("scripts/walker.js", R"JS(
import { Behaviour, input, world } from "factoria";
export default class Walker extends Behaviour {
  onFixedUpdate(dt) {
    if (input.down("right")) this.entity.transform.position.x += 3 * dt;
    if (input.pressed("fire")) world.spawnPrefab("prefabs/shot.prefab.json");
  }
}
)JS");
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
    bool cutAfterWelcome = false;     // cut once the next Welcome (type 16) has been read
    bool failWay = false;             // this end says once that nobody can arrive through it any more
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
        if (cable_->failWay) {
            cable_->failWay = false;
            out = {};
            out.type = Event::Type::Disconnected;
            out.text = "the relay went away";
            return true;
        }
        if (!cable_->cut) {
            if (!inner_->poll(out)) return false;
            if (cable_->cutAfterWelcome && out.type == Event::Type::Message && !out.data.empty() &&
                out.data.front() == 16) {
                cable_->cutAfterWelcome = false;
                cable_->cut = true;
            }
            return true;
        }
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
    bool cutNextWelcome = false;  // of the next cable
    std::vector<int> news;        // what the server's "news" calls carried, in the order they came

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
    ScriptArenaOn arena;  // prediction copies the scripts' memory: a sanitizer build leaves that off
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
            if (const char* name = name_of(event.type))
                n->events.push_back(name + std::string(" ") + std::to_string(event.peer));
            if (event.type == NetEvent::Type::Disconnected) lost = event.text;
        });
        node->engine.step(1);
        return node;
    }
    explicit Rig(ServerOptions o = {}, bool predict = false) : options(o) {
        if (predict) project.predict();
        server = start();
    }

    // One more cable to the server; the client's end of it.
    std::unique_ptr<Transport> plug(Node& client) {
        auto [a, b] = make_memory_pair();
        auto serverEnd = std::make_shared<Cable>();
        auto clientEnd = std::make_shared<Cable>();
        clientEnd->cutAfterWelcome = std::exchange(client.cutNextWelcome, false);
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
    const std::string gold = rig.server->eval("world.spawnPrefab('prefabs/coin.prefab.json').id").get<std::string>();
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

TEST_CASE("net resume: a predicted character stands still while the link is down and is predicted again after it") {
    Rig rig({}, true);
    Node& client = rig.connect();
    const auto x = [](Node& node) {
        World& world = node.engine.world();
        return world.get<Transform>(world.find_by_id("walker"))->position.x;
    };
    const auto shots = [](Node& node) {
        int n = -1;  // but the walker
        node.engine.world().each<Networked>([&](Entity, Networked&) { ++n; });
        return n;
    };
    const auto predicted = [&] {
        const auto info = net_call(client.engine, "net.info", Json::object());
        const auto it = info.result.find("prediction");
        return it != info.result.end() ? it->value("entities", 0) : 0;
    };
    REQUIRE(rig.server->net->set_owner(rig.server->engine.world().find_by_id("walker"), client.net->local_peer()));
    REQUIRE(rig.until([&] { return predicted() == 1; }));
    rig.step(60);
    client.engine.input().set_action_override("right", true);
    rig.step(60);
    REQUIRE(x(client) > 2.0f);

    // Cut with the key held and a shot of its own in the air, which the server never hears of.
    client.reachable = false;
    client.engine.input().set_action_override("fire", true);
    rig.step();
    CHECK(shots(client) == 1);
    rig.cut(client);
    rig.step(3);
    CHECK_FALSE(client.net->joined());
    CHECK(shots(client) == 0);
    const float there = x(client), here = x(*rig.server);
    rig.step(120);
    CHECK(x(client) == doctest::Approx(there));
    CHECK(x(*rig.server) == doctest::Approx(here).epsilon(0.05));
    CHECK(predicted() == 0);

    client.engine.input().set_action_override("right", false);
    client.engine.input().set_action_override("fire", false);
    client.reachable = true;
    REQUIRE(rig.until([&] { return client.net->joined() && predicted() == 1; }));
    rig.step(120);
    CHECK(x(client) == doctest::Approx(x(*rig.server)).epsilon(0.001));
    const float back = x(client);
    client.engine.input().set_action_override("right", true);
    rig.step(2);
    CHECK(x(client) > back + 0.04f);  // at once, not after a round trip
    client.engine.input().set_action_override("fire", true);
    rig.step(60);
    CHECK(shots(*rig.server) == 1);
    CHECK(shots(client) == 1);
    client.engine.input().set_action_override("right", false);
    rig.step(120);
    CHECK(x(client) == doctest::Approx(x(*rig.server)).epsilon(0.001));
    CHECK(rig.lost.empty());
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
    CHECK(rig.server->networked("car")->owner == 0);  // "keep", the default
    CHECK(world.find_by_id("kart") == kNullEntity);   // "despawn"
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

TEST_CASE("net resume: one that was away while the scene changed joins the new scene again") {
    Rig rig;
    Node& client = rig.connect();
    const std::string peer = std::to_string(client.net->local_peer());
    client.reachable = false;
    rig.cut(client);
    rig.step(5);
    rig.server->engine.request_scene_change("scenes/other.scene.json");
    rig.step(5);
    client.reachable = true;
    REQUIRE(rig.until([&] { return rig.server->count("reconnected " + peer) == 1; }));
    rig.step(10);
    CHECK(rig.server->count("joined " + peer) == 2);
    // The new scene's script did not find it among the peers: netJoined is how it hears of it.
    CHECK(rig.server->seen() == "netJoined " + peer + ", netReconnected " + peer);
    CHECK(client.count("joined " + peer) == 1);  // a client does not hear it again
    CHECK(client.count("reconnected " + peer) == 1);
}

TEST_CASE("net resume: a link that drops while the scene loads, or again before it is back, is one reconnection") {
    Rig rig;
    Node& client = rig.connect();
    const std::string peer = std::to_string(client.net->local_peer());

    SUBCASE("while the new scene loads") {
        client.cables.back().second->cutAfterWelcome = true;  // the Welcome of the scene change
        rig.server->engine.request_scene_change("scenes/other.scene.json");
        REQUIRE(rig.until([&] { return client.count("reconnecting " + peer) == 1; }));
        REQUIRE(rig.until([&] { return client.net->joined(); }));
        rig.step(10);
        CHECK(client.engine.world().find_by_id("car") == kNullEntity);  // the new scene, not the old one
        CHECK(rig.server->count("reconnected " + peer) == 1);
        CHECK(rig.server->count("joined " + peer) == 2);
        CHECK(client.count("reconnected " + peer) == 1);
    }
    SUBCASE("again, after the server took it back") {
        client.cutNextWelcome = true;
        rig.cut(client, false);
        REQUIRE(rig.until([&] { return client.cables.size() == 3 && client.net->joined(); }));
        rig.step(10);
        CHECK(client.count("reconnecting " + peer) == 1);
        CHECK(client.count("reconnected " + peer) == 1);
        CHECK(rig.server->count("reconnecting " + peer) == 1);
        CHECK(rig.server->count("reconnected " + peer) == 1);
        CHECK(rig.server->count("left " + peer) == 0);
    }
}

TEST_CASE("net resume: reliable calls made while a client is away reach it in order when it is back") {
    Rig rig;
    Node& client = rig.connect();
    const std::uint32_t peer = client.net->local_peer();
    client.net->register_call("news", {},
                              [&client](const RemoteCall& call) { client.news.push_back(call.args.value("n", -1)); });
    int next = 0;
    const auto tell = [&](CallTarget to, bool reliable = true) {
        const auto sent = rig.server->net->call("news", Json{{"n", ++next}}, to, peer, kNullEntity, reliable);
        INFO((sent.ok() ? std::string() : sent.error().to_string()));
        CHECK(sent.ok());
    };
    tell(CallTarget::All);  // 1: arrives before the link is lost
    rig.step(3);
    tell(CallTarget::All);  // 2: on its way when both ends stop hearing
    tell(CallTarget::Peer);
    client.reachable = false;
    rig.cut(client);
    rig.step(5);
    REQUIRE(rig.server->net->peers().empty());
    tell(CallTarget::All);          // 4
    tell(CallTarget::Peer);         // 5
    tell(CallTarget::All, false);   // 6: unreliable, lost
    tell(CallTarget::Peer, false);  // 7: the same
    rig.server->engine.request_scene_change("scenes/other.scene.json");
    rig.step(5);
    tell(CallTarget::All);  // 8: after the scene changed
    client.reachable = true;
    REQUIRE(rig.until([&] { return rig.server->net->peers().size() == 1; }));
    tell(CallTarget::All);  // 9: back, and without the world yet
    REQUIRE(rig.until([&] { return client.net->joined(); }));
    tell(CallTarget::Peer);  // 10
    rig.step(30);
    CHECK(client.news == std::vector<int>{1, 2, 3, 4, 5, 8, 9, 10});

    // Once it has said it has them, another lost link sends none of them twice.
    client.news.clear();
    rig.cut(client, false);
    REQUIRE(rig.until([&] { return client.cables.size() >= 3 && client.net->joined(); }));
    rig.step(30);
    CHECK(client.news.empty());
}

TEST_CASE("net resume: what waits for a client that is away is bounded, and the log says it once") {
    Rig rig;
    Node& client = rig.connect();
    client.net->register_call("news", {},
                              [&client](const RemoteCall& call) { client.news.push_back(call.args.value("n", -1)); });
    client.reachable = false;
    rig.cut(client);
    rig.step(5);
    const std::uint64_t before = log_last_seq();
    for (int i = 1; i <= 300; ++i)
        REQUIRE(static_cast<bool>(rig.server->net->call("news", Json{{"n", i}}, CallTarget::All)));
    int told = 0;
    for (const LogEntry& entry : recent_logs(1000, LogLevel::Warn, before))
        if (entry.message.find("'news'") != std::string::npos) ++told;
    CHECK(told == 1);
    client.reachable = true;
    REQUIRE(rig.until([&] { return client.net->joined(); }));
    rig.step(30);
    REQUIRE(client.news.size() == 256);
    CHECK(client.news.front() == 1);
    CHECK(client.news.back() == 256);

    // Too many again between the link coming back and the world being there: the next absence starts with room.
    client.news.clear();
    client.reachable = false;
    rig.cut(client);
    rig.step(5);
    client.reachable = true;
    REQUIRE(rig.until([&] { return rig.server->net->peers().size() == 1; }));
    REQUIRE_FALSE(client.net->joined());
    for (int i = 1; i <= 300; ++i)
        REQUIRE(static_cast<bool>(rig.server->net->call("news", Json{{"n", i}}, CallTarget::All)));
    REQUIRE(rig.until([&] { return client.net->joined(); }));
    rig.step(60);
    client.news.clear();
    client.reachable = false;
    rig.cut(client);
    rig.step(5);
    REQUIRE(static_cast<bool>(rig.server->net->call("news", Json{{"n", 7}}, CallTarget::All)));
    client.reachable = true;
    REQUIRE(rig.until([&] { return client.net->joined(); }));
    rig.step(30);
    CHECK(client.news == std::vector<int>{7});
}

TEST_CASE("net resume: once the last way in has failed, the session ends when the last client leaves") {
    Rig rig;
    Node& client = rig.connect();
    client.cables.back().first->failWay = true;
    rig.step(5);
    CHECK(rig.server->net->role() == SessionRole::Server);  // the client is still there
    client.net->leave();
    rig.step(5);
    CHECK(rig.server->net->role() == SessionRole::Off);
    CHECK(rig.server->count("disconnected 0") == 1);
}
