// Host migration (docs/MULTIPLAYER.md, "Host migration"): a server and its clients of one process over memory pairs
// whose cable the test cuts, on a clock the test moves. The road to whoever takes the server's place is the test's own:
// claiming it makes a player reachable, as listening on a port does.
#include <doctest.h>

#include <algorithm>
#include <filesystem>
#include <fstream>
#include <map>
#include <memory>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/fs.h"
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

struct MigrateProject {
    stdfs::path dir;
    MigrateProject() {
        dir = fs::make_temp_dir("fa_net_migrate").value();
        put("factoria.json", R"({"format": "factoria.project/1", "name": "Relevo", "id": "com.example.migrate",
                                 "mainScene": "scenes/main.scene.json", "input": {"actions": {"right": ["D"]}}})");
        put("scenes/main.scene.json", R"({"format": "factoria.scene/1", "entities": [
              {"id": "rules", "components": {"Script": {"path": "scripts/rules.js"}}},
              {"id": "train", "components": {"Transform": {}, "Script": {"path": "scripts/mover.js"},
                                             "Networked": {"relevance": "always"}}},
              {"id": "car", "components": {"Transform": {}, "Networked": {"relevance": "always"}}},
              {"id": "hand", "components": {"Transform": {}, "Networked": {"relevance": "owner"}}}]})");
        put("scripts/rules.js", R"JS(
import { Behaviour, game, net } from "factoria";
export default class Rules extends Behaviour {
  onStart() {
    globalThis.heard = [];
    globalThis.pings ??= [];  // a client that connects again loads the scene again
    game.on("netHost", ({ peer, wasLocal, previous }) =>
      heard.push("host " + peer + " " + wasLocal + " " + net.isServer + " " + previous));
    net.on("ping", ({ n }) => pings.push(n));
  }
}
)JS");
        put("scripts/mover.js", R"JS(
import { Behaviour } from "factoria";
export default class Mover extends Behaviour {
  static runsOn = "server";
  onFixedUpdate(dt) {
    const t = this.entity.transform;
    t.position.x = Math.min(15, t.position.x + 3 * dt);
  }
}
)JS");
        put("scripts/hero.js", R"JS(
import { Behaviour, input } from "factoria";
export default class Hero extends Behaviour {
  static runsOn = "server";
  onFixedUpdate(dt) { if (input.down("right")) this.entity.transform.position.x += 3 * dt; }
}
)JS");
        put("scripts/tally.js", R"JS(
import { Behaviour } from "factoria";
export default class Tally extends Behaviour {
  static runsOn = "server";
  onStart() {
    this.score = 0;
    this.round = 1;
    globalThis.restored = [];
  }
  onReplicated(fields) { (globalThis.restored ??= []).push(fields.join() + " " + this.score + " " + this.round); }
}
)JS");
        put("prefabs/hero.prefab.json", R"({"format": "factoria.prefab/1", "entity": {"id": "hero", "components": {
              "Transform": {}, "Script": {"path": "scripts/hero.js"}, "Networked": {"relevance": "always"}}}})");
        put("prefabs/banner.prefab.json", R"({"format": "factoria.prefab/1", "entity": {"id": "banner", "components": {
              "Transform": {}, "Networked": {"relevance": "always", "onOwnerLeft": "despawn"}}}})");
        put("prefabs/tally.prefab.json", R"({"format": "factoria.prefab/1", "entity": {"id": "tally", "components": {
              "Transform": {}, "Script": {"path": "scripts/tally.js"},
              "Networked": {"relevance": "always", "fields": ["Script.score", "Script.round"]}}}})");
        put("prefabs/coin.prefab.json", R"({"format": "factoria.prefab/1", "entity": {"id": "coin", "components": {
              "Transform": {}, "Networked": {"relevance": "always"}}}})");
    }
    ~MigrateProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void put(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
};

// A way in that nobody ever arrives through: what a claim opens here, where players arrive by Rig::plug.
class Door final : public Transport {
public:
    std::string_view kind() const override { return "memory"; }
    void update(u64) override {}
    bool poll(Event&) override { return false; }
    Result<void> send(PeerId, std::span<const u8>, const SendOptions&) override { return {}; }
    void disconnect(PeerId, std::string_view) override {}
    void close(std::string_view) override {}
    std::vector<PeerId> peers() const override { return {}; }
    std::optional<PeerStats> stats(PeerId) const override { return std::nullopt; }
    double pressure(PeerId) const override { return 0; }
};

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
    std::string_view kind() const override { return "memory"; }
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
    std::vector<PeerId> peers() const override { return cable_->cut ? std::vector<PeerId>{} : inner_->peers(); }
    std::optional<PeerStats> stats(PeerId peer) const override {
        return cable_->cut ? std::nullopt : inner_->stats(peer);
    }
    double pressure(PeerId peer) const override { return cable_->cut ? 0 : inner_->pressure(peer); }

private:
    std::unique_ptr<Transport> inner_;
    std::shared_ptr<Cable> cable_;
    bool told_ = false;
};

struct Node {
    Engine engine;
    Replication* net = nullptr;
    std::uint32_t peer = 0;                      // as it joined
    bool dead = false;                           // the process is gone: not stepped, its cables cut
    bool online = true;                          // its own network
    bool listening = false;                      // it took the server's place: others can reach it
    std::vector<std::shared_ptr<Cable>> cables;  // every end that is this machine's or leads to it
    std::vector<std::shared_ptr<Cable>> own;     // the ends it reads from
    std::vector<std::string> events;
    std::string lost;

    Json eval(const std::string& code) {
        auto r = engine.commands().call("script.eval", Json::object({{"code", code}}));
        INFO(code, ": ", r.error.dump());
        REQUIRE(r.ok);
        return r.result["value"];
    }
    std::string heard() { return eval("heard.join(', ')").get<std::string>(); }
    bool server() const { return net->role() == SessionRole::Server; }
    Json info() {
        auto r = net_call(engine, "net.info", Json::object());
        REQUIRE(r.ok);
        return r.result;
    }
    double x(const char* id) {
        const Entity e = engine.world().find_by_id(id);
        REQUIRE(e != kNullEntity);
        return engine.world().get<Transform>(e)->position.x;
    }
    Networked* networked(const char* id) {
        const Entity e = engine.world().find_by_id(id);
        return e == kNullEntity ? nullptr : engine.world().get<Networked>(e);
    }
    // Every replicated entity alive and switched on: its number, its owner and where it is.
    std::map<std::uint32_t, std::pair<int, double>> world() {
        std::map<std::uint32_t, std::pair<int, double>> out;
        engine.world().each<Networked>([&](Entity e, Networked& n) {
            const EntityInfo* info = engine.world().get<EntityInfo>(e);
            const Transform* t = engine.world().get<Transform>(e);
            if (n.netId != 0 && info && info->active && t)
                out[n.netId] = {n.owner, std::round(t->position.x * 100) / 100};
        });
        return out;
    }
};

struct Rig {
    ScriptArenaOn arena;
    MigrateProject project;
    std::uint64_t now = 1;
    ServerOptions options;
    std::vector<std::unique_ptr<Node>> nodes;  // [0] is the first server
    std::vector<Node*> order;                  // by peer number

    Node& start() {
        nodes.push_back(std::make_unique<Node>());
        Node* node = nodes.back().get();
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
        node->net->add_listener([node](const NetEvent& event) {
            const std::string peer = " " + std::to_string(event.peer);
            if (event.type == NetEvent::Type::Host) node->events.push_back("host" + peer);
            if (event.type == NetEvent::Type::Left) node->events.push_back("left" + peer);
            if (event.type == NetEvent::Type::Disconnected) node->lost = event.text;
        });
        node->engine.step(1);
        return *node;
    }
    explicit Rig(int players = 3, Migration mode = Migration::Known, int reconnectSeconds = 20) {
        options.migration = mode;
        options.reconnectSeconds = reconnectSeconds;
        start();
        order.push_back(nodes[0].get());
        for (int i = 0; i < players; ++i) connect();
        settle();
    }

    Node& host() { return *nodes[0]; }
    Node& player(int peer) { return *order[static_cast<std::size_t>(peer)]; }

    // A cable from `client` to `server`; the client's end of it.
    std::unique_ptr<Transport> plug(Node& server, Node& client) {
        auto [a, b] = make_memory_pair();
        auto serverEnd = std::make_shared<Cable>();
        auto clientEnd = std::make_shared<Cable>();
        server.cables.push_back(serverEnd);
        client.cables.push_back(clientEnd);
        server.own.push_back(serverEnd);
        client.own.push_back(clientEnd);
        client.cables.push_back(serverEnd);  // a dead client's cable is dead at both ends
        server.cables.push_back(clientEnd);
        REQUIRE(server.net->host(std::make_unique<Cuttable>(std::move(a), serverEnd), options));
        return std::make_unique<Cuttable>(std::move(b), clientEnd);
    }
    Result<std::unique_ptr<Transport>> reach(Node& to, Node& from) {
        if (!from.online || to.dead || !to.online || !to.server() || (&to != nodes[0].get() && !to.listening))
            return make_error("nobody there");
        return plug(to, from);
    }
    std::shared_ptr<const MigrationRoad> road(Node& node) {
        auto out = std::make_shared<MigrationRoad>();
        Node* n = &node;
        out->claim = [n](int) -> Result<ClaimedWay> {
            if (!n->online) return make_error("the network is off");
            n->listening = true;
            ClaimedWay way;
            way.transport = std::make_unique<Door>();
            return way;
        };
        out->reach = [this, n](const MigrationHeir& heir, const std::vector<crypto::Ed25519PublicKey>&) {
            return reach(*order[heir.peer], *n);
        };
        return out;
    }
    Node& connect() {
        Node& node = start();
        Node* n = &node;
        const TransportFactory again = [this, n] { return reach(host(), *n); };
        JoinOptions how;
        how.road = road(node);
        REQUIRE(n->net->join(plug(host(), node), again, how));
        REQUIRE(until([n] { return n->net->joined(); }));
        node.peer = node.net->local_peer();
        REQUIRE(node.peer == order.size());
        order.push_back(n);
        return node;
    }
    void step(int frames = 1) {
        for (int i = 0; i < frames; ++i) {
            now += 16'667;
            for (auto& node : nodes)
                if (!node->dead) node->engine.step(1);
        }
    }
    template <class Done>
    bool until(Done done, int cap = 4000) {
        for (int i = 0; i < cap; ++i) {
            if (done()) return true;
            step();
        }
        return done();
    }
    // Long enough for the list of heirs to be made and told.
    void settle() { step(150); }
    void kill(Node& node) {
        node.dead = true;
        for (const auto& cable : node.cables) cable->cut = true;
    }
    // `successor` is the server, the other living players have joined it, and everything has come to rest.
    void migrated(Node& successor, const std::vector<Node*>& others) {
        REQUIRE(until([&] {
            return successor.server() && std::all_of(others.begin(), others.end(), [&](Node* n) {
                       return n->net->joined() && !n->info().value("reconnecting", true);
                   });
        }));
        step(250);
    }
    // Every world of those that are left is the server's.
    void same(Node& successor, const std::vector<Node*>& others) {
        const auto there = successor.world();
        for (Node* n : others) {
            INFO("peer ", n->peer);
            const auto here = n->world();
            for (const auto& [netId, entity] : here) {
                REQUIRE(there.count(netId) == 1);
                CHECK(entity.first == there.at(netId).first);
                CHECK(entity.second == doctest::Approx(there.at(netId).second));
            }
        }
        std::vector<std::uint32_t> peers;
        for (Node* n : others) peers.push_back(n->peer);
        CHECK(successor.net->peers() == peers);  // nobody twice, nobody who is gone
        CHECK_FALSE(successor.info().contains("reconnecting"));
    }
};

Json heirs_of(Node& node) { return node.info()["migration"]["heirs"]; }

// An entity spawned by the server's script, given to `owner`; its net id.
std::uint32_t spawn(Rig& rig, Node& server, const char* prefab, std::uint32_t owner) {
    const std::string id =
        server.eval(std::string("world.spawnPrefab('prefabs/") + prefab + ".prefab.json').id").get<std::string>();
    const Entity e = server.engine.world().find_by_id(id);
    REQUIRE(e != kNullEntity);
    REQUIRE(server.net->set_owner(e, owner));
    rig.step(5);
    const std::uint32_t netId = server.engine.world().get<Networked>(e)->netId;
    REQUIRE(netId != 0);
    return netId;
}

}  // namespace

TEST_CASE("net migration: a host that leaves hands the session to the first heir, and the others follow") {
    Rig rig;
    Node& server = rig.host();
    CHECK(heirs_of(server) == Json::array({1, 2, 3}));
    CHECK(heirs_of(rig.player(2)) == Json::array({1, 2, 3}));
    CHECK(server.info()["migration"]["mode"] == "known");
    server.eval("world.spawnPrefab('prefabs/coin.prefab.json', { position: [4, 0, 0] })");
    server.eval("world.find('car').transform.position.x = 7");
    REQUIRE(server.net->set_owner(server.engine.world().find_by_id("car"), 2));
    rig.step(60);
    // What the server replicates, and what a player sees of it: the hand is its owner's alone.
    const std::size_t entities = server.world().size();
    const std::size_t seen = rig.player(3).world().size();
    CHECK(entities == 4);
    CHECK(seen == 3);
    const double train = server.x("train");
    CHECK(train > 0);
    CHECK(train < 15);

    server.net->leave();
    rig.step();
    Node& successor = rig.player(1);
    const std::vector<Node*> others = {&rig.player(2), &rig.player(3)};
    rig.migrated(successor, others);
    CHECK(successor.net->local_peer() == 1);
    CHECK(successor.heard() == "host 1 true true 0");
    CHECK(successor.events == std::vector<std::string>{"host 1"});
    for (Node* n : others) {
        CHECK(n->net->local_peer() == n->peer);
        CHECK(n->events == std::vector<std::string>{"host 1"});
        CHECK(n->world().size() == seen);
    }
    CHECK(successor.world().size() == entities);
    // The server-only behaviour runs on the new server, from where the old one left it.
    CHECK(successor.x("train") == doctest::Approx(15));  // it went on from where it was, to the end of its way
    CHECK(successor.x("car") == doctest::Approx(7));
    CHECK(successor.networked("car")->owner == 2);
    rig.same(successor, others);
    CHECK(heirs_of(successor) == Json::array({2, 3}));
    CHECK(successor.info()["migration"]["host"] == 1);

    // The new server gives ownership, spawns and calls itself as the first did.
    REQUIRE(successor.net->set_owner(successor.engine.world().find_by_id("car"), 1));
    successor.eval("world.spawnPrefab('prefabs/coin.prefab.json', { position: [5, 0, 0] })");
    rig.step(60);
    for (Node* n : others) CHECK(n->world().size() == seen + 1);
    rig.same(successor, others);
}

TEST_CASE("net migration: a host that dies, and then the one that took its place") {
    Rig rig;
    Node& server = rig.host();
    rig.step(30);
    rig.kill(server);
    Node& first = rig.player(1);
    rig.migrated(first, {&rig.player(2), &rig.player(3)});
    rig.same(first, {&rig.player(2), &rig.player(3)});

    rig.kill(first);
    Node& second = rig.player(2);
    rig.migrated(second, {&rig.player(3)});
    CHECK(second.net->local_peer() == 2);
    CHECK(rig.player(3).events == std::vector<std::string>{"host 1", "host 2"});
    CHECK(second.x("train") > 0);
    rig.same(second, {&rig.player(3)});
}

TEST_CASE("net migration: two go at once, and a successor that dies half-way") {
    for (const bool halfWay : {false, true}) {
        INFO("half-way ", halfWay);
        Rig rig;
        rig.step(30);
        const std::size_t seen = rig.player(3).world().size();
        rig.kill(rig.host());
        if (halfWay) REQUIRE(rig.until([&] { return rig.player(1).server(); }));
        rig.kill(rig.player(1));
        Node& successor = rig.player(2);
        rig.migrated(successor, {&rig.player(3)});
        CHECK(successor.net->local_peer() == 2);
        CHECK(rig.player(3).net->local_peer() == 3);
        // The hand, which nobody but its owner was told of, is as the scene has it on the new server.
        CHECK(successor.world().size() == seen + 1);
        CHECK(rig.player(3).world().size() == seen);
    }
}

TEST_CASE("net migration: a player that was connecting again when the host died follows the others") {
    Rig rig;
    Node& server = rig.host();
    Node& away = rig.player(3);
    away.online = false;
    for (const auto& cable : away.cables) cable->cut = true;
    rig.step(30);
    CHECK(away.info()["reconnecting"] == true);
    rig.kill(server);
    rig.step(120);
    away.online = true;
    Node& successor = rig.player(1);
    rig.migrated(successor, {&rig.player(2), &away});
    CHECK(away.net->local_peer() == 3);
    rig.same(successor, {&rig.player(2), &away});
}

TEST_CASE("net migration: what the old host still sends after it was given up reaches nobody") {
    Rig rig;
    Node& server = rig.host();
    rig.step(30);
    // The clients stop hearing it and cannot reach it again; it goes on as it was.
    server.online = false;
    for (int peer = 1; peer <= 3; ++peer)
        for (const auto& cable : rig.player(peer).own) cable->cut = true;
    const std::vector<Node*> others = {&rig.player(2), &rig.player(3)};
    Node& successor = rig.player(1);
    rig.migrated(successor, others);
    server.eval("world.find('car').transform.position.x = 99");
    rig.step(120);
    CHECK(successor.x("car") == doctest::Approx(0));
    for (Node* n : others) CHECK(n->x("car") == doctest::Approx(0));
    CHECK(server.server());
    rig.same(successor, others);
}

TEST_CASE("net migration: full keeps the first heir told of everything, known only of what it may see") {
    for (const Migration mode : {Migration::Known, Migration::Full}) {
        INFO("full ", mode == Migration::Full);
        Rig rig(2, mode);
        Node& server = rig.host();
        const Entity hand = server.engine.world().find_by_id("hand");
        REQUIRE(server.net->set_owner(hand, 2));
        server.eval("world.find('hand').transform.position.x = 5");
        rig.step(90);
        CHECK(rig.player(2).x("hand") == doctest::Approx(5));
        const bool full = mode == Migration::Full;
        CHECK(rig.player(1).x("hand") == doctest::Approx(full ? 5 : 0));
        rig.kill(server);
        Node& successor = rig.player(1);
        rig.migrated(successor, {&rig.player(2)});
        CHECK(successor.x("hand") == doctest::Approx(full ? 5 : 0));
        if (full) CHECK(successor.networked("hand")->owner == 2);
    }
}

TEST_CASE("net migration: off, or ended for everyone, the session ends with the host") {
    {
        Rig rig(2, Migration::Off);
        CHECK_FALSE(rig.host().info().contains("migration"));
        CHECK_FALSE(rig.player(1).info().contains("migration"));
        rig.host().net->leave();
        REQUIRE(rig.until([&] { return rig.player(1).net->role() == SessionRole::Off; }));
        CHECK(rig.player(2).net->role() == SessionRole::Off);
    }
    Rig rig(2);
    rig.host().net->leave("the host ended the match", true);
    REQUIRE(rig.until([&] { return rig.player(1).net->role() == SessionRole::Off; }));
    rig.step(30);
    CHECK(rig.player(1).lost == "the host ended the match");
    CHECK(rig.player(2).net->role() == SessionRole::Off);
    CHECK_FALSE(rig.player(1).listening);
}

TEST_CASE("net migration: a match of inputs refuses it, and says what to do") {
    Rig rig(0);
    Node& node = rig.start();
    ServerOptions match;
    match.match.mode = SessionMode::Rollback;
    match.migration = Migration::Known;
    const auto refused = node.net->host(std::make_unique<Door>(), match);
    REQUIRE_FALSE(refused);
    CHECK(refused.error().message.find("no host migration") != std::string::npos);
    CHECK(refused.error().hint.find("replicate") != std::string::npos);
}

// The real road of a direct session: sockets on this machine's own loopback.
TEST_CASE("net migration: over UDP the next host listens where the one that left did") {
    MigrateProject project;
    ScriptArenaOn arena;
    std::vector<std::unique_ptr<Engine>> engines;
    std::uint64_t now = 1;
    for (int i = 0; i < 3; ++i) {
        engines.push_back(std::make_unique<Engine>());
        EngineConfig config;
        config.projectDir = project.dir.generic_string();
        config.headless = true;
        config.graphics = false;
        config.hotReload = false;
        config.jobThreads = "0";
        std::string error;
        REQUIRE_MESSAGE(engines.back()->init(config, nullptr, &error), error);
        Replication::of(*engines.back()).set_clock([&now] { return now; });
        engines.back()->step(1);
    }
    const auto call = [](Engine& engine, const char* command, const Json& args) {
        auto r = net_call(engine, command, args);
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result;
    };
    const auto until = [&](const auto& done) {
        for (int i = 0; i < 2000 && !done(); ++i) {
            now += 16'667;
            for (auto& engine : engines) engine->step(1);
        }
        return done();
    };
    const Json hosted =
        call(*engines[0], "net.host", Json{{"port", 0}, {"address", "127.0.0.1"}, {"migration", "known"}});
    const std::string where = hosted["addresses"][0].get<std::string>();
    for (std::size_t i = 1; i < 3; ++i) {
        call(*engines[i], "net.join", Json{{"server", where}, {"serverKey", hosted["publicKey"]}});
        REQUIRE(until([&] { return call(*engines[i], "net.info", Json::object()).value("joined", false); }));
    }
    REQUIRE(until([&] {
        const Json info = call(*engines[2], "net.info", Json::object());
        return info.contains("migration") && info["migration"]["heirs"] == Json::array({1, 2});
    }));

    call(*engines[0], "net.leave", Json::object());
    REQUIRE(until([&] {
        const Json first = call(*engines[1], "net.info", Json::object());
        const Json second = call(*engines[2], "net.info", Json::object());
        return first.value("role", "") == "server" && first["peers"].size() == 1 && second.value("joined", false) &&
               !second.value("reconnecting", true);
    }));
    CHECK(call(*engines[2], "net.info", Json::object()).value("peer", 0) == 2);
}

TEST_CASE("net migration: the host that left takes its characters along, and nobody's hands are on what stays") {
    Rig rig;
    Node& server = rig.host();
    const std::uint32_t captain = spawn(rig, server, "hero", 0);  // the host's own character
    const std::uint32_t flag = spawn(rig, server, "banner", 0);
    const std::uint32_t mate = spawn(rig, server, "hero", 1);
    const std::uint32_t other = spawn(rig, server, "hero", 2);
    rig.step(30);
    rig.kill(server);
    Node& successor = rig.player(1);
    rig.migrated(successor, {&rig.player(2), &rig.player(3)});
    CHECK(successor.heard() == "host 1 true true 0");
    CHECK(rig.player(2).heard() == "host 1 false false 0");

    successor.engine.input().set_action_override("right", true);
    rig.step(60);
    successor.engine.input().set_action_override("right", false);
    rig.step(30);
    for (Node* n : {&successor, &rig.player(2)}) {
        INFO("peer ", n->peer);
        const auto world = n->world();
        CHECK(world.count(flag) == 0);  // onOwnerLeft "despawn"
        REQUIRE(world.count(captain) == 1);
        CHECK(world.at(captain).first == 0);  // "keep": the server's now
        CHECK(world.at(captain).second == doctest::Approx(0));
        CHECK(world.at(mate).second > 1);
        CHECK(world.at(other).second == doctest::Approx(0));
    }

    // A later host has a number of its own: the same rule for what is of that number, not for the server's.
    const std::uint32_t mine = spawn(rig, successor, "banner", 1);
    const std::uint32_t theirs = spawn(rig, successor, "banner", 0);
    rig.step(30);
    rig.kill(successor);
    Node& second = rig.player(2);
    rig.migrated(second, {&rig.player(3)});
    CHECK(second.heard() == "host 1 false false 0, host 2 true true 1");
    const double held = second.world().at(mate).second;
    second.engine.input().set_action_override("right", true);
    rig.step(60);
    for (Node* n : {&second, &rig.player(3)}) {
        INFO("peer ", n->peer);
        const auto world = n->world();
        CHECK(world.count(mine) == 0);
        CHECK(world.count(theirs) == 1);
        CHECK(world.at(mate).first == 0);
        CHECK(world.at(mate).second == doctest::Approx(held));
        CHECK(world.at(captain).second == doctest::Approx(0));
        CHECK(world.at(other).second > 1);
    }
}

TEST_CASE("net migration: calls made by the new server arrive once, also across a lost connection") {
    Rig rig(2);
    Node& server = rig.host();
    for (int n = 0; n < 5; ++n)  // the old server's numbering goes well past what the new one will have sent
        server.eval("net.call('ping', { n: " + std::to_string(n) + " }, { to: 2 })");
    rig.step(30);
    rig.kill(server);
    Node& successor = rig.player(1);
    Node& other = rig.player(2);
    rig.migrated(successor, {&other});
    successor.eval("net.call('ping', { n: 8 }, { to: 2 })");
    rig.step(30);
    // The client's connection goes: what is sent now is lost on the way, and the client has to get it on coming back.
    other.online = false;
    for (const auto& cable : other.own) cable->cut = true;
    successor.eval("net.call('ping', { n: 9 }, { to: 2 })");
    rig.step(60);
    other.online = true;
    rig.migrated(successor, {&other});
    CHECK(other.eval("pings.join()").get<std::string>() == "0,1,2,3,4,8,9");
}

TEST_CASE("net migration: with reconnectSeconds 0 the heirs have their secrets and a player who drops leaves at once") {
    Rig rig(3, Migration::Known, 0);
    Node& server = rig.host();
    CHECK(heirs_of(server) == Json::array({1, 2, 3}));
    rig.kill(rig.player(3));
    rig.step(2);
    CHECK(server.net->peers() == std::vector<std::uint32_t>{1, 2});
    CHECK_FALSE(server.info().contains("reconnecting"));
    CHECK(server.events == std::vector<std::string>{"left 3"});

    rig.step(60);
    rig.kill(server);
    Node& successor = rig.player(1);
    rig.migrated(successor, {&rig.player(2)});
    rig.same(successor, {&rig.player(2)});
    // The new server holds no places either.
    rig.kill(rig.player(2));
    rig.step(2);
    CHECK(successor.net->peers().empty());
    CHECK_FALSE(successor.info().contains("reconnecting"));
}

TEST_CASE("net migration: what onStart sets on the new server does not wipe the replicated fields") {
    Rig rig(2);
    Node& server = rig.host();
    const std::string id = server.eval("world.spawnPrefab('prefabs/tally.prefab.json').id").get<std::string>();
    rig.step(5);
    server.eval("world.find('" + id + "').behaviour.score = 7");
    rig.step(60);
    rig.kill(server);
    Node& successor = rig.player(1);
    rig.migrated(successor, {&rig.player(2)});
    // round is what onStart sets too, and was not changed.
    CHECK(successor.eval("restored.join('; ')").get<std::string>() == "score 7 1");
    CHECK(successor.eval("world.find('" + id + "').behaviour.score").get<int>() == 7);
    rig.step(30);
    CHECK(rig.player(2).eval("world.find('" + id + "').behaviour.score").get<int>() == 7);
}
