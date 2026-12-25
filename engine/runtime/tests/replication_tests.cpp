// Replication between engines in one process (docs/MULTIPLAYER.md): a server and its clients over the memory pair and the
// network simulator, on a clock the test moves. No sleeps and no wall clock: every wait is a frame loop with a cap far
// above what it needs.
#include <doctest.h>

#include <cmath>
#include <filesystem>
#include <fstream>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/platform/net/hub.h"
#include "fa/platform/net/transport.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/replication.h"
#include "fa/scene/components.h"
#include "fa/scene/net_codec.h"
#include "fa/scene/networked.h"
#include "fa/scene/serialize.h"
#include "fa/scene/world.h"

using namespace fa;
using namespace fa::net;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({"format":"factoria.project/1","name":"Net","id":"com.example.net",
  "mainScene":"scenes/arena.scene.json","display":{"width":320,"height":180}})";

const char* kArena = R"({"format":"factoria.scene/1","entities":[
  {"id":"cam","components":{"Camera":{}}},
  {"id":"crate","components":{"Transform":{"position":[1,2,0]},"Networked":{}}},
  {"id":"door","components":{"Transform":{"position":[3,0,0]},"Networked":{"relevance":"always"}}},
  {"id":"hero","components":{"Transform":{},"Sprite":{},"Script":{"path":"scripts/hero.js"},
     "Networked":{"fields":["Transform","Sprite.color","Sprite.texture","Script.score","BoneAttachment.target"],
                  "relevance":"always"}, "BoneAttachment":{}}},
  {"id":"ball","components":{"Transform":{"position":[0,50,0]},"Collider2D":{},"RigidBody2D":{"gravityScale":0},
     "Networked":{"relevance":"always"}}}]})";

const char* kHero = R"JS(
import { Behaviour } from "factoria";
export default class Hero extends Behaviour {
  score = 0;
}
)JS";

// A spawn with two parts side by side, for the numbering of parts.
const char* kGun = R"({"format":"factoria.prefab/1","entity":{"id":"gun","components":{
  "Transform":{},"Networked":{"fields":["Transform"],"relevance":"always"}},
  "children":[{"id":"barrel","components":{"Transform":{"position":[1,0,0]},"Networked":{"fields":["Transform.scale"]}}},
              {"id":"sight","components":{"Transform":{"position":[0,1,0]},"Networked":{"fields":["Transform.scale"]}}}]}})";

const char* kBullet = R"({"format":"factoria.prefab/1","entity":{"id":"bullet","components":{
  "Transform":{},"Sprite":{},"Networked":{"fields":["Transform","Sprite.color"],"relevance":"always"}},
  "children":[{"id":"tip","components":{"Transform":{"position":[1,0,0]},"Networked":{"fields":["Transform.scale"]}}}]}})";

struct Project {
    stdfs::path dir;
    Project() {
        dir = fs::make_temp_dir("fa_net").value();
        write("factoria.json", kProject);
        write("scenes/arena.scene.json", kArena);
        write("scripts/hero.js", kHero);
        write("scenes/cave.scene.json", R"({"format":"factoria.scene/1","entities":[
          {"id":"bat","components":{"Transform":{"position":[2,3,0]},"Networked":{"relevance":"always"}}}]})");
        write("prefabs/bullet.prefab.json", kBullet);
        write("prefabs/gun.prefab.json", kGun);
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
    std::vector<NetEvent> events;

    int count(NetEvent::Type type) const {
        int n = 0;
        for (const NetEvent& e : events) n += e.type == type ? 1 : 0;
        return n;
    }
    World& world() { return engine.world(); }
    Entity find(const std::string& id) { return world().find_by_id(id); }
    Transform& at(const std::string& id) { return *world().get<Transform>(find(id)); }
    // The replica of what the server calls `netId`.
    Entity replica(std::uint32_t netId) {
        Entity out = kNullEntity;
        world().each<Networked>([&](Entity e, Networked& n) {
            if (n.netId == netId) out = e;
        });
        return out;
    }
};

struct Rig {
    Project project;
    std::uint64_t now = 0;  // microseconds; a frame is one step of every engine
    std::unique_ptr<Node> server;
    std::vector<std::unique_ptr<Node>> clients;
    ServerOptions options;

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
        Node* raw = node.get();
        node->net->add_listener([raw](const NetEvent& e) { raw->events.push_back(e); });
        return node;
    }
    Rig() { server = start(); }

    // A new client, connected through a memory pair; `link` makes its end of the network bad.
    Node& connect(const Conditions& link = {}, std::uint64_t seed = 1) {
        auto node = start();
        auto [a, b] = make_memory_pair();
        auto hosted = server->net->host(std::move(a), options);
        REQUIRE(hosted);
        auto joined = node->net->join(std::move(b));
        REQUIRE(joined);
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
    Entity spawn(const Vec3& position) {
        LoadReport report;
        const Entity e = instantiate_prefab(server->world(), "prefabs/bullet.prefab.json", kNullEntity, report);
        REQUIRE_MESSAGE(report.error_count() == 0, report.summary());
        server->world().get<Transform>(e)->position = position;
        return e;
    }
    std::uint32_t id_of(Entity e) { return server->world().get<Networked>(e)->netId; }
    Entity spawn_gun() {
        LoadReport report;
        const Entity e = instantiate_prefab(server->world(), "prefabs/gun.prefab.json", kNullEntity, report);
        REQUIRE_MESSAGE(report.error_count() == 0, report.summary());
        return e;
    }
    // A Networked entity made in code, always relevant.
    Entity make(const std::string& name, Entity parent = kNullEntity) {
        World& world = server->world();
        const Entity e = world.create(name);
        world.add<Transform>(e);
        world.add<Networked>(e).relevance = NetRelevance::Always;
        if (parent != kNullEntity) world.set_parent(e, parent);
        return e;
    }
};

bool near(const Vec3& a, const Vec3& b) {
    return std::abs(a.x - b.x) < 0.01f && std::abs(a.y - b.y) < 0.01f && std::abs(a.z - b.z) < 0.01f;
}

double score(Node& node) {
    Json value;
    auto r = node.engine.commands().call("script.eval", Json::object({{"code", "world.find('hero').behaviour.score"}}));
    INFO(r.error.dump());
    REQUIRE(r.ok);
    return r.result["value"].get<double>();
}

void set_score(Node& node, int value) {
    auto r = node.engine.commands().call(
        "script.eval", Json::object({{"code", "world.find('hero').behaviour.score = " + std::to_string(value)}}));
    INFO(r.error.dump());
    REQUIRE(r.ok);
}

bool same_world(Node& server, Node& client) {
    for (const char* id : {"crate", "door", "hero"}) {
        const Entity a = server.find(id), b = client.find(id);
        if ((a == kNullEntity) != (b == kNullEntity)) return false;
        if (a != kNullEntity && !near(server.at(id).position, client.at(id).position)) return false;
    }
    bool same = true;
    server.world().each<Networked>([&](Entity e, Networked& n) {
        const Entity replica = client.replica(n.netId);
        if (replica == kNullEntity) {
            same = false;
            return;
        }
        const Transform* a = server.world().get<Transform>(e);
        const Transform* b = client.world().get<Transform>(replica);
        if (a && b && !near(a->position, b->position)) same = false;
    });
    return same;
}

}  // namespace

TEST_CASE("replication: a client is told the world and follows it over a bad network") {
    for (const double loss : {0.0, 0.05, 0.3}) {
        CAPTURE(loss);
        Rig rig;
        Conditions link;
        link.delayMs = 100;  // each way
        link.jitterMs = 20;
        link.loss = loss;
        link.duplicate = loss > 0 ? 0.05 : 0.0;
        link.reorder = loss > 0 ? 0.1 : 0.0;
        Node& client = rig.connect(link, 7);
        REQUIRE(rig.until([&] { return client.net->joined(); }));
        CHECK(client.net->local_peer() == 1);
        CHECK(client.count(NetEvent::Type::Joined) == 1);
        CHECK(rig.server->count(NetEvent::Type::Joined) == 1);
        CHECK(client.world().get<Networked>(client.find("crate"))->remote);

        for (int i = 0; i < 120; ++i) {
            rig.server->at("crate").position = {static_cast<float>(i) * 0.25f, 2, 0};
            rig.server->at("hero").rotation = {0, 0, static_cast<float>(i * 3)};
            if (i % 30 == 0) set_score(*rig.server, i);
            rig.step();
        }
        rig.server->world().get<Sprite>(rig.server->find("hero"))->color = {1, 0, 0, 1};
        rig.server->world().get<Sprite>(rig.server->find("hero"))->texture = "assets/angry.png";
        CHECK(rig.until([&] {
            return same_world(*rig.server, client) && score(client) == 90 &&
                   client.world().get<Sprite>(client.find("hero"))->texture == "assets/angry.png" &&
                   client.world().get<Sprite>(client.find("hero"))->color.g < 0.01f;
        }));
        CHECK(std::abs(std::remainder(client.at("hero").rotation.z - 357.0f, 360.0f)) < 0.01f);
        CHECK(client.count(NetEvent::Type::Disconnected) == 0);
    }
}

TEST_CASE("replication: spawns, despawns, parts of a prefab and a client that joins late") {
    Rig rig;
    Node& early = rig.connect();
    REQUIRE(rig.until([&] { return early.net->joined(); }));

    // Made and destroyed between two sends: nobody hears of it.
    const Entity brief = rig.spawn({5, 5, 0});
    rig.server->world().destroy(brief);
    rig.step(10);
    CHECK(early.count(NetEvent::Type::Spawned) == 0);
    CHECK(early.count(NetEvent::Type::Despawned) == 0);

    const Entity bullet = rig.spawn({4, 4, 0});
    rig.server->world().get<Sprite>(bullet)->color = {0, 1, 0, 1};
    rig.server->world().destroy(rig.server->find("crate"));
    rig.step(10);
    const std::uint32_t netId = rig.id_of(bullet);
    REQUIRE(early.replica(netId) != kNullEntity);
    CHECK(early.count(NetEvent::Type::Spawned) == 1);
    CHECK(near(early.world().get<Transform>(early.replica(netId))->position, {4, 4, 0}));
    CHECK(early.find("crate") == kNullEntity);
    CHECK(early.count(NetEvent::Type::Despawned) == 1);
    REQUIRE(early.world().children(early.replica(netId)).size() == 1);
    // The child travels as a part of the tree: its own field follows.
    const Entity tip = rig.server->world().children(bullet).front();
    rig.server->world().get<Transform>(tip)->scale = {3, 3, 3};
    rig.step(10);
    CHECK(near(early.world().get<Transform>(early.world().children(early.replica(netId)).front())->scale, {3, 3, 3}));

    Node& late = rig.connect();
    REQUIRE(rig.until([&] { return late.net->joined(); }));
    rig.step(10);
    CHECK(late.find("crate") == kNullEntity);
    REQUIRE(late.replica(netId) != kNullEntity);
    CHECK(near(late.world().get<Transform>(late.replica(netId))->position, {4, 4, 0}));
    CHECK(late.world().get<Sprite>(late.replica(netId))->color.r < 0.01f);
    CHECK(same_world(*rig.server, late));

    rig.server->world().destroy(bullet);
    rig.step(10);
    CHECK(early.replica(netId) == kNullEntity);
    CHECK(late.replica(netId) == kNullEntity);
}

TEST_CASE("replication: parents and active state follow, and entity references wait for their entity") {
    Rig rig;
    Node& client = rig.connect();
    REQUIRE(rig.until([&] { return client.net->joined(); }));
    World& world = rig.server->world();
    const Entity bullet = rig.spawn({1, 1, 0});
    world.get<BoneAttachment>(rig.server->find("hero"))->target = bullet;
    world.set_parent(rig.server->find("door"), bullet, false);
    world.set_active(rig.server->find("crate"), false);
    rig.step(20);
    const Entity replica = client.replica(rig.id_of(bullet));
    REQUIRE(replica != kNullEntity);
    CHECK(client.world().get<BoneAttachment>(client.find("hero"))->target == replica);
    CHECK(client.world().parent(client.find("door")) == replica);
    CHECK_FALSE(client.world().get<EntityInfo>(client.find("crate"))->active);
}

TEST_CASE("replication: a client's physics does not move a replica, nor edit its body") {
    Rig rig;
    Node& client = rig.connect();
    REQUIRE(rig.until([&] { return client.net->joined(); }));
    client.world().get<RigidBody2D>(client.find("ball"))->gravityScale = 1;
    rig.step(60);
    CHECK(near(client.at("ball").position, {0, 50, 0}));
    CHECK(client.world().get<RigidBody2D>(client.find("ball"))->type == BodyType::Dynamic);
    rig.server->at("ball").position = {8, 40, 0};
    rig.step(30);
    CHECK(near(client.at("ball").position, {8, 40, 0}));
    client.net->leave();
    rig.step(30);
    CHECK(client.at("ball").position.y < 39);  // its own again: it falls
}

TEST_CASE("replication: entities out of interest are switched off and on again, without flapping at the border") {
    Rig rig;
    rig.options.radius = 10;
    Node& client = rig.connect();
    client.net->set_view({0, 0, 0});
    REQUIRE(rig.until([&] { return client.net->joined(); }));
    rig.step(10);
    rig.server->at("crate").position = {9, 0, 0};
    rig.step(20);
    CHECK(client.count(NetEvent::Type::Irrelevant) == 0);
    for (int i = 0; i < 100; ++i) {
        rig.server->at("crate").position = {i % 2 ? 9.9f : 10.5f, 0, 0};
        rig.step(3);
    }
    CHECK(client.count(NetEvent::Type::Irrelevant) == 0);
    rig.server->at("crate").position = {30, 0, 0};
    rig.step(20);
    CHECK(client.count(NetEvent::Type::Irrelevant) == 1);
    REQUIRE(client.find("crate") != kNullEntity);  // a scene entity is not destroyed for being far
    CHECK_FALSE(client.world().get<EntityInfo>(client.find("crate"))->active);
    for (int i = 0; i < 100; ++i) {
        rig.server->at("crate").position = {i % 2 ? 11.0f : 10.1f, 0, 0};
        rig.step(3);
    }
    CHECK(client.count(NetEvent::Type::Spawned) == 0);
    rig.server->at("crate").position = {2, 0, 0};
    rig.step(20);
    CHECK(client.count(NetEvent::Type::Spawned) == 1);
    CHECK(client.world().get<EntityInfo>(client.find("crate"))->active);
    CHECK(near(client.at("crate").position, {2, 0, 0}));
}

TEST_CASE("replication: calls are checked by who receives them, and ownership moves") {
    Rig rig;
    Node& first = rig.connect();
    Node& second = rig.connect();
    REQUIRE(rig.until([&] { return first.net->joined() && second.net->joined(); }));

    std::vector<std::string> heard;
    const auto hear = [&heard](const std::string& who) {
        return [&heard, who](const RemoteCall& c) {
            heard.push_back(who + ":" + c.name + ":" + std::to_string(c.from) + ":" + c.args.dump());
        };
    };
    CallSpec owner;
    owner.permission = CallPermission::Owner;
    CallSpec any;
    any.permission = CallPermission::Any;
    any.perSecond = 2;
    any.maxBytes = 64;
    rig.server->net->register_call("steer", owner, hear("server"));
    rig.server->net->register_call("chat", any, hear("server"));
    rig.server->net->register_call("score", CallSpec{}, hear("server"));
    for (Node* n : {&first, &second}) {
        n->net->register_call("boom", CallSpec{}, hear(n == &first ? "first" : "second"));
        n->net->register_call("steer", owner, {});
        n->net->register_call("chat", any, {});
    }

    const Entity hero = rig.server->find("hero");
    REQUIRE(rig.server->net->set_owner(hero, first.net->local_peer()));
    CHECK_FALSE(rig.server->net->set_owner(hero, 99));
    rig.step(10);
    CHECK(first.world().get<Networked>(first.find("hero"))->owner == 1);
    CHECK(first.count(NetEvent::Type::Owner) == 1);

    REQUIRE(first.net->call("steer", Json::object({{"x", 1}}), CallTarget::Server, 0, first.find("hero")));
    REQUIRE(second.net->call("steer", Json::object({{"x", 2}}), CallTarget::Server, 0, second.find("hero")));
    REQUIRE(second.net->call("score", Json::object(), CallTarget::Server));  // only the server may
    rig.step(5);
    CHECK(heard == std::vector<std::string>{"server:steer:1:{\"x\":1}"});

    heard.clear();
    CHECK_FALSE(second.net->call("chat", Json::object(), CallTarget::All));
    CHECK_FALSE(second.net->call("chat", std::string(100, 'x'), CallTarget::Server));
    for (int i = 0; i < 6; ++i) REQUIRE(second.net->call("chat", i, CallTarget::Server));
    rig.step(5);
    CHECK(heard.size() == 2);  // two a second

    heard.clear();
    REQUIRE(rig.server->net->call("boom", 7, CallTarget::All));
    REQUIRE(rig.server->net->call("boom", 8, CallTarget::Peer, second.net->local_peer()));
    REQUIRE(rig.server->net->call("boom", 9, CallTarget::Owner, 0, hero));
    rig.step(5);
    CHECK(heard == std::vector<std::string>{"first:boom:0:7", "first:boom:0:9", "second:boom:0:7", "second:boom:0:8"});

    // The hero changes hands while the first client's call is still on the way: the server judges by what is true when
    // it arrives.
    heard.clear();
    REQUIRE(first.net->call("steer", 1, CallTarget::Server, 0, first.find("hero")));
    REQUIRE(rig.server->net->set_owner(hero, second.net->local_peer()));
    rig.step(5);
    CHECK(heard.empty());

    first.net->leave();
    second.net->leave();
    rig.step(5);
    CHECK(rig.server->net->peers().empty());
    CHECK(rig.server->count(NetEvent::Type::Left) == 2);
    CHECK(rig.server->world().get<Networked>(hero)->owner == 0);
    CHECK_FALSE(first.world().get<Networked>(first.find("hero"))->remote);
}

TEST_CASE("replication: a hostile client is dropped and harms nobody") {
    Rig rig;
    Node& good = rig.connect();
    REQUIRE(rig.until([&] { return good.net->joined(); }));
    auto [a, b] = make_memory_pair();
    REQUIRE(rig.server->net->host(std::move(a)));
    rig.step(3);
    Event event;
    b->update(rig.now);
    PeerId server = 0;
    while (b->poll(event))
        if (event.type == Event::Type::Connected) server = event.peer;
    const auto send = [&](const std::vector<std::uint8_t>& bytes) {
        (void)b->send(server, bytes, {});
        b->update(rig.now);
        rig.step();
    };
    int calls = 0;
    rig.server->net->register_call("score", CallSpec{}, [&](const RemoteCall&) { ++calls; });
    BitWriter call;
    call.u8(5);
    call.str("score");
    call.str("1");
    call.varuint(0);
    call.str("");
    send(call.data());  // before any hello
    BitWriter giant;
    giant.u8(1);
    giant.bits(0x46414E52, 32);
    giant.varuint(2);  // the protocol: with another one the hello is refused before the count is read
    giant.str("0.1.0");
    giant.varuint(1ull << 40);  // components
    send(giant.data());
    send(std::vector<std::uint8_t>(200 * 1024, 7));
    for (int i = 0; i < 12; ++i) send({static_cast<std::uint8_t>(i), 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff});
    b->update(rig.now);
    bool dropped = false;
    while (b->poll(event)) dropped = dropped || event.type == Event::Type::Disconnected;
    CHECK(dropped);
    CHECK(calls == 0);
    CHECK(rig.server->net->peers() == std::vector<std::uint32_t>{good.net->local_peer()});
    rig.server->at("crate").position = {7, 7, 0};
    CHECK(rig.until([&] { return near(good.at("crate").position, {7, 7, 0}); }, 100));
}

TEST_CASE("replication: a client opens and keeps no path that leaves its project") {
    Rig rig;
    Node& client = rig.connect();
    REQUIRE(rig.until([&] { return client.net->joined(); }));
    World& world = rig.server->world();
    // A replicated field of a scene entity, a spawn of a prefab and a spawn of an entity made by hand.
    world.get<Sprite>(rig.server->find("hero"))->texture = "assets/ok.png";
    const Entity bullet = rig.spawn({1, 1, 0});
    world.get<Sprite>(bullet)->texture = "/elsewhere/secret.png";
    const Entity hand = world.create("hand");
    world.add<Transform>(hand);
    world.add<Networked>(hand).relevance = NetRelevance::Always;
    world.add<Script>(hand).path = "../outside.js";
    rig.step(20);
    CHECK(client.world().get<Sprite>(client.find("hero"))->texture == "assets/ok.png");
    const Entity replica = client.replica(rig.id_of(bullet));
    REQUIRE(replica != kNullEntity);
    CHECK(client.world().get<Sprite>(replica)->texture.empty());
    const Entity made = client.replica(rig.id_of(hand));
    REQUIRE(made != kNullEntity);
    REQUIRE(client.world().get<Script>(made));
    CHECK(client.world().get<Script>(made)->path.empty());

    world.get<Sprite>(rig.server->find("hero"))->texture = "../../secret.png";
    rig.step(20);
    CHECK(client.world().get<Sprite>(client.find("hero"))->texture == "assets/ok.png");
    CHECK(client.net->joined());
}

TEST_CASE("replication: a value larger than a datagram arrives whatever is lost around its spawn") {
    Rig rig;
    Conditions bad;
    bad.delayMs = 30;
    bad.loss = 0.4;
    Node& client = rig.connect(bad);
    REQUIRE(rig.until([&] { return client.net->joined(); }));
    World& world = rig.server->world();
    std::vector<Entity> notes;
    for (int i = 0; i < 24; ++i) {
        const Entity e = world.create("note" + std::to_string(i));
        world.add<Transform>(e);
        world.add<Text>(e).text = "short";
        Networked& n = world.add<Networked>(e);
        n.fields = Json::array({"Text.text"});
        n.relevance = NetRelevance::Always;
        notes.push_back(e);
        // Spawned, and changed before the client can have the spawn.
        rig.step(3);
        world.get<Text>(e)->text = std::string(2000, static_cast<char>('a' + i));
        rig.step(3);
    }
    const auto arrived = [&] {
        for (const Entity e : notes) {
            const Entity replica = client.replica(rig.id_of(e));
            if (replica == kNullEntity || client.world().get<Text>(replica)->text != world.get<Text>(e)->text)
                return false;
        }
        return true;
    };
    CHECK(rig.until(arrived, 1500));
    CHECK(client.net->joined());
}

TEST_CASE("replication: the server's scene change takes the clients along, and a session refuses a rewind") {
    Rig rig;
    CHECK(rewind_refusal(rig.server->engine).empty());
    Node& client = rig.connect();
    REQUIRE(rig.until([&] { return client.net->joined(); }));
    CHECK(rewind_refusal(rig.server->engine).find("net.leave") != std::string::npos);
    CHECK(rewind_refusal(client.engine).find("net.leave") != std::string::npos);
    rig.server->engine.request_scene_change("scenes/cave.scene.json");
    REQUIRE(rig.until([&] { return client.find("bat") != kNullEntity && client.net->joined(); }));
    CHECK(client.find("crate") == kNullEntity);
    rig.server->at("bat").position = {6, 1, 0};
    CHECK(rig.until([&] { return near(client.at("bat").position, {6, 1, 0}); }, 100));
    CHECK(client.count(NetEvent::Type::Disconnected) == 0);
    // A client that goes its own way is out of the session.
    client.engine.request_scene_change("scenes/arena.scene.json");
    rig.step(5);
    CHECK(client.net->role() == SessionRole::Off);
    CHECK(client.count(NetEvent::Type::Disconnected) == 1);
    CHECK(rig.server->net->peers().empty());
}

TEST_CASE("replication: the net commands host and join over UDP on this machine") {
    Rig rig;
    auto call = [](Node& node, const char* name, const Json& args = Json::object()) {
        auto r = node.engine.commands().call(name, args);
        INFO(name << " " << r.error.dump());
        REQUIRE(r.ok);
        return r.result;
    };
    // A UDP transport takes real datagrams: the machine's clock, not the test's.
    rig.server->net->set_clock({});
    auto client = rig.start();
    client->net->set_clock({});
    CHECK(call(*rig.server, "net.info")["role"] == "off");
    CHECK(call(*rig.server, "net.leave")["left"] == false);
    const Json hosted = call(*rig.server, "net.host", Json::object({{"port", 0}}));
    REQUIRE(hosted["addresses"].size() == 1);
    const std::string address = hosted["addresses"][0].get<std::string>();
    CHECK(address.rfind("127.0.0.1:", 0) == 0);
    call(*client, "net.join", Json::object({{"server", address}, {"serverKey", hosted["publicKey"]}}));
    CHECK_FALSE(client->engine.commands().call("net.join", Json::object({{"server", address}})).ok);
    CHECK_FALSE(client->engine.commands().call("net.host", Json::object({{"port", 0}})).ok);
    for (int i = 0; i < 200'000 && !client->net->joined(); ++i) {
        rig.server->engine.step(1);
        client->engine.step(1);
    }
    REQUIRE(client->net->joined());
    const Json info = call(*rig.server, "net.info");
    CHECK(info["role"] == "server");
    CHECK(info["peers"].size() == 1);
    CHECK(info["entities"].size() == 4);
    CHECK(call(*client, "net.info")["entities"].size() == 4);
    CHECK(call(*client, "net.stats")["transports"].size() == 1);
    CHECK(call(*client, "net.leave")["left"] == true);
    CHECK(call(*client, "net.info")["role"] == "off");
}

TEST_CASE("replication: what travels by itself outlives the parent it was moved out of") {
    Rig rig;
    const Entity hand = rig.make("hand");
    const Entity cup = rig.make("cup", hand);
    Node& client = rig.connect();
    REQUIRE(rig.until([&] { return client.net->joined() && rig.id_of(cup) != 0; }));
    const std::uint32_t handId = rig.id_of(hand), cupId = rig.id_of(cup);
    const auto parent_of_cup = [&] { return client.world().parent(client.replica(cupId)); };
    REQUIRE(rig.until([&] { return client.replica(cupId) != kNullEntity && parent_of_cup() != kNullEntity; }));
    const Entity before = client.replica(cupId);

    // Moved out and its old parent destroyed in one step: the client hears of the destroy first.
    rig.server->world().set_parent(cup, kNullEntity);
    rig.server->world().get<Transform>(cup)->position = {4, 0, 0};
    rig.server->world().destroy(hand);
    REQUIRE(rig.until([&] { return client.replica(handId) == kNullEntity; }, 300));
    rig.step(10);
    REQUIRE(client.replica(cupId) == before);
    CHECK(client.world().parent(before) == kNullEntity);
    CHECK(near(client.world().get<Transform>(before)->position, {4, 0, 0}));
}

TEST_CASE("replication: a parent that leaves interest does not take with it a child that stays") {
    Rig rig;
    rig.options.radius = 10;
    const Entity cart = rig.make("cart");
    rig.server->world().get<Networked>(cart)->relevance = NetRelevance::Distance;
    const Entity flag = rig.make("flag", cart);
    rig.server->world().get<Transform>(flag)->position = {0, 2, 0};
    Node& client = rig.connect();
    client.net->set_view({0, 0, 0});
    REQUIRE(rig.until([&] { return client.net->joined() && rig.id_of(flag) != 0; }));
    const std::uint32_t cartId = rig.id_of(cart), flagId = rig.id_of(flag);
    REQUIRE(rig.until([&] { return client.replica(cartId) != kNullEntity && client.replica(flagId) != kNullEntity; }));

    rig.server->world().get<Transform>(cart)->position = {500, 0, 0};
    REQUIRE(rig.until([&] { return client.replica(cartId) == kNullEntity; }, 300));
    rig.step(10);
    const Entity kept = client.replica(flagId);
    REQUIRE(kept != kNullEntity);
    // Its values are local to the cart: without it, it stays where it was.
    CHECK(near(client.world().get<Transform>(kept)->position, {0, 2, 0}));
    CHECK(client.world().parent(kept) == kNullEntity);

    rig.server->world().get<Transform>(cart)->position = {3, 0, 0};
    REQUIRE(rig.until(
        [&] {
            return client.replica(cartId) != kNullEntity &&
                   client.world().parent(client.replica(flagId)) == client.replica(cartId);
        },
        300));
    rig.step(10);
    CHECK(near(client.world().get<Transform>(client.replica(flagId))->position, {0, 2, 0}));
}

TEST_CASE("replication: a child whose parent comes back has the place under it that it had") {
    Rig rig;
    rig.options.radius = 10;
    World& world = rig.server->world();
    const Entity cart = rig.make("cart");
    world.get<Networked>(cart)->relevance = NetRelevance::Distance;
    const Entity flag = rig.make("flag", cart);
    world.get<Networked>(flag)->fields = Json::array({"Transform.scale"});  // its position does not travel
    world.get<Transform>(flag)->position = {0, 2, 0};
    Node& client = rig.connect();
    client.net->set_view({0, 0, 0});
    REQUIRE(rig.until([&] { return client.net->joined() && rig.id_of(flag) != 0; }));
    const std::uint32_t cartId = rig.id_of(cart), flagId = rig.id_of(flag);
    REQUIRE(rig.until([&] { return client.replica(cartId) != kNullEntity && client.replica(flagId) != kNullEntity; }));
    world.get<Transform>(cart)->position = {500, 0, 0};
    REQUIRE(rig.until([&] { return client.replica(cartId) == kNullEntity; }, 300));
    world.get<Transform>(cart)->position = {3, 0, 0};
    world.get<Transform>(cart)->rotation = {0, 0, 90};
    REQUIRE(rig.until(
        [&] {
            return client.replica(cartId) != kNullEntity &&
                   client.world().parent(client.replica(flagId)) == client.replica(cartId);
        },
        300));
    rig.step(10);
    CHECK(near(client.world().get<Transform>(client.replica(flagId))->position, {0, 2, 0}));
    CHECK(near(client.world().get<Transform>(client.replica(flagId))->rotation, {0, 0, 0}));
}

TEST_CASE("replication: parts keep their number whatever else hangs from the tree") {
    Rig rig;
    const Entity gun = rig.spawn_gun();
    World& world = rig.server->world();
    const Entity barrel = world.children(gun)[0], sight = world.children(gun)[1];
    world.get<Transform>(sight)->scale = {3, 3, 3};
    Node& early = rig.connect();
    REQUIRE(rig.until([&] { return early.net->joined(); }));
    const Entity charm = rig.make("charm", barrel);  // before the sight, depth first
    rig.step(5);
    const std::uint32_t sightId = rig.id_of(sight), charmId = rig.id_of(charm);

    Node& late = rig.connect();
    REQUIRE(rig.until([&] { return late.net->joined(); }));
    for (Node* node : {&early, &late}) {
        REQUIRE(rig.until(
            [&] { return node->replica(sightId) != kNullEntity && node->replica(charmId) != kNullEntity; }, 300));
        rig.step(10);
        CHECK(node->net->joined());
        const Entity replica = node->replica(sightId);
        CHECK(near(node->world().get<Transform>(replica)->position, {0, 1, 0}));  // where the prefab has the sight
        CHECK(near(node->world().get<Transform>(replica)->scale, {3, 3, 3}));
        const Entity held = node->world().parent(node->replica(charmId));
        CHECK(near(node->world().get<Transform>(held)->position, {1, 0, 0}));  // the barrel
    }
}

TEST_CASE("replication: a part taken out of its tree stands on its own") {
    Rig rig;
    const Entity gun = rig.spawn_gun();
    World& world = rig.server->world();
    const Entity sight = world.children(gun)[1];
    Node& early = rig.connect();
    REQUIRE(rig.until([&] { return early.net->joined() && rig.id_of(sight) != 0; }));
    const std::uint32_t gunId = rig.id_of(gun), sightId = rig.id_of(sight);
    REQUIRE(rig.until([&] { return early.replica(sightId) != kNullEntity; }));
    const Entity before = early.replica(sightId);

    bool rootDies = false;
    SUBCASE("its root stays") {}
    SUBCASE("its root dies in the same step") { rootDies = true; }
    world.set_parent(sight, kNullEntity);
    world.get<Transform>(sight)->scale = {2, 2, 2};
    if (rootDies) world.destroy(gun);
    rig.step(20);
    CHECK(early.replica(sightId) == before);
    REQUIRE(early.world().alive(before));
    CHECK(early.world().parent(before) == kNullEntity);
    CHECK(near(early.world().get<Transform>(before)->scale, {2, 2, 2}));
    CHECK((early.replica(gunId) == kNullEntity) == rootDies);

    Node& late = rig.connect();
    REQUIRE(rig.until([&] { return late.net->joined(); }));
    REQUIRE(rig.until([&] { return late.replica(sightId) != kNullEntity; }, 300));
    rig.step(10);
    CHECK(late.world().parent(late.replica(sightId)) == kNullEntity);
    CHECK(near(late.world().get<Transform>(late.replica(sightId))->scale, {2, 2, 2}));
}

TEST_CASE("replication: a part taken out of its tree and put back is there once") {
    Rig rig;
    const Entity gun = rig.spawn_gun();
    World& world = rig.server->world();
    const Entity barrel = world.children(gun)[0], sight = world.children(gun)[1];
    Node& early = rig.connect();
    REQUIRE(rig.until([&] { return early.net->joined() && rig.id_of(sight) != 0; }));
    const std::uint32_t gunId = rig.id_of(gun), barrelId = rig.id_of(barrel), sightId = rig.id_of(sight);
    REQUIRE(rig.until([&] { return early.replica(sightId) != kNullEntity; }));
    world.set_parent(barrel, kNullEntity);
    rig.step(10);
    world.set_parent(barrel, gun);
    world.get<Transform>(barrel)->scale = {2, 2, 2};
    world.get<Transform>(sight)->scale = {3, 3, 3};
    rig.step(10);

    Node& late = rig.connect();
    REQUIRE(rig.until([&] { return late.net->joined(); }));
    for (Node* node : {&early, &late}) {
        REQUIRE(rig.until(
            [&] { return node->replica(barrelId) != kNullEntity && node->replica(sightId) != kNullEntity; }, 300));
        rig.step(20);
        const Entity replica = node->replica(gunId);
        CHECK(node->world().children(replica).size() == 2);
        CHECK(node->world().parent(node->replica(barrelId)) == replica);
        CHECK(near(node->world().get<Transform>(node->replica(barrelId))->scale, {2, 2, 2}));
        CHECK(near(node->world().get<Transform>(node->replica(barrelId))->position, {1, 0, 0}));
        CHECK(near(node->world().get<Transform>(node->replica(sightId))->scale, {3, 3, 3}));
        CHECK(near(node->world().get<Transform>(node->replica(sightId))->position, {0, 1, 0}));
    }
}

TEST_CASE("replication: a part that leaves its tree before the client heard of it is there once") {
    Rig rig;
    Node& client = rig.connect();
    REQUIRE(rig.until([&] { return client.net->joined(); }));
    World& world = rig.server->world();
    const Entity gun = rig.spawn_gun();
    const Entity sight = world.children(gun)[1];
    world.add<Text>(gun).text = std::string(40'000, 'x');  // fills the message: the parts wait for the next one
    REQUIRE(rig.until([&] { return rig.id_of(gun) != 0 && client.replica(rig.id_of(gun)) != kNullEntity; }, 300));
    const Entity replica = client.replica(rig.id_of(gun));
    const std::uint32_t sightId = rig.id_of(sight);
    REQUIRE(client.replica(sightId) == kNullEntity);  // the case this is about
    REQUIRE(client.world().children(replica).size() == 2);
    world.set_parent(sight, kNullEntity);
    rig.step(20);
    REQUIRE(client.replica(sightId) != kNullEntity);
    CHECK(client.world().parent(client.replica(sightId)) == kNullEntity);
    CHECK(client.world().children(replica).size() == 1);
}

TEST_CASE("replication: a client whose prefab has fewer parts leaves and says why") {
    Rig rig;
    rig.spawn_gun();
    Node& good = rig.connect();
    REQUIRE(rig.until([&] { return good.net->joined(); }));
    rig.project.write("prefabs/gun.prefab.json", R"({"format":"factoria.prefab/1","entity":{"id":"gun","components":{
      "Transform":{},"Networked":{"fields":["Transform"],"relevance":"always"}}}})");
    Node& odd = rig.connect();
    REQUIRE(rig.until([&] { return odd.net->role() == SessionRole::Off; }, 600));
    CHECK(odd.net->info()["disconnected"].get<std::string>().find("prefabs differ") != std::string::npos);
    CHECK(good.net->joined());
}

TEST_CASE("replication: a refused client keeps the reason where net.info shows it") {
    Rig rig;
    std::string expected;
    const auto reason = [](Node& node) {
        const Json info = node.net->info();
        return info.contains("disconnected") ? info.at("disconnected").get<std::string>() : std::string();
    };
    SUBCASE("another version") {
        expected = "game versions differ";
        std::string other = kProject;
        other.insert(other.size() - 1, R"(,"version":"9.9.9")");
        rig.project.write("factoria.json", other);
    }
    SUBCASE("another scene") {
        expected = "differs between";
        std::string other = kArena;
        other.replace(other.find("\"crate\""), 7, "\"crate2\"");
        rig.project.write("scenes/arena.scene.json", other);
    }
    if (!expected.empty()) {
        Node& client = rig.connect();
        REQUIRE(rig.until([&] { return client.net->role() == SessionRole::Off; }, 600));
        INFO(reason(client));
        CHECK(reason(client).find(expected) != std::string::npos);
        CHECK(client.count(NetEvent::Type::Disconnected) == 1);
        return;
    }
    // Other components cannot be had inside one process: a server speaking the protocol by hand.
    auto client = rig.start();
    auto [server, b] = make_memory_pair();
    REQUIRE(client->net->join(std::move(b)));
    PeerId peer = 0;
    Event event;
    const auto frame = [&] {
        rig.now += 16'667;
        client->engine.step(1);
        server->update(rig.now);
    };
    for (int i = 0; i < 100 && peer == 0; ++i) {
        frame();
        while (server->poll(event))
            if (event.type == Event::Type::Message) peer = event.peer;
    }
    REQUIRE(peer != 0);
    BitWriter reject;
    reject.u8(3);
    reject.str("the builds have different components (1 differ)");
    reject.varuint(1);
    reject.str("OnlyThere");
    reject.str("x");
    SendOptions options;
    options.delivery = Delivery::ReliableOrdered;
    REQUIRE(server->send(peer, reject.data(), options));
    for (int i = 0; i < 100 && client->net->role() != SessionRole::Off; ++i) frame();
    CHECK(reason(*client) == "the builds have different components (1 differ); OnlyThere: only the server has it");
    client->net->leave();
    CHECK_FALSE(reason(*client).empty());
}

TEST_CASE("replication: a round trip longer than the first guess is measured, not resent for ever") {
    Rig rig;
    Conditions link;
    link.delayMs = 1500;  // each way
    Node& client = rig.connect(link, 3);
    REQUIRE(rig.until([&] { return client.net->joined(); }));
    const auto peer = [&] { return rig.server->net->info()["peers"][0]; };
    const auto run = [&](int frames) {
        for (int i = 0; i < frames; ++i) {
            rig.server->at("crate").position = {static_cast<float>(i) * 0.01f, 2, 0};
            rig.step();
        }
    };
    run(1500);
    const std::uint64_t settled = peer()["resentFields"].get<std::uint64_t>();
    run(300);
    CHECK(peer()["resentFields"].get<std::uint64_t>() == settled);
    CHECK(peer()["ackMs"].get<double>() > 2500);
}

TEST_CASE("replication: leaving puts back what interest switched off and removes what was spawned") {
    Rig rig;
    rig.options.radius = 10;
    Node& client = rig.connect();
    client.net->set_view({0, 0, 0});
    REQUIRE(rig.until([&] { return client.net->joined(); }));
    const Entity bullet = rig.spawn({1, 1, 0});
    rig.server->at("crate").position = {30, 0, 0};
    rig.step(20);
    const Entity replica = client.replica(rig.id_of(bullet));
    REQUIRE(replica != kNullEntity);
    REQUIRE_FALSE(client.world().get<EntityInfo>(client.find("crate"))->active);
    client.net->leave();
    client.engine.step(3);
    CHECK(client.world().get<EntityInfo>(client.find("crate"))->active);
    CHECK_FALSE(client.world().alive(replica));
}

TEST_CASE("replication: a call about an entity on its way waits for it, and the order is kept") {
    Rig rig;
    rig.options.radius = 10;
    Node& client = rig.connect();
    client.net->set_view({0, 0, 0});
    REQUIRE(rig.until([&] { return client.net->joined(); }));
    std::vector<std::string> heard;
    client.net->register_call("mark", CallSpec{}, [&](const RemoteCall& c) {
        const Networked* n = c.entity != kNullEntity ? client.world().get<Networked>(c.entity) : nullptr;
        heard.push_back(c.args.dump() + (n ? "@" + std::to_string(n->netId) : std::string()));
    });
    const Entity bullet = rig.spawn({1, 1, 0});
    const Entity far = rig.make("far");
    rig.server->world().get<Transform>(far)->position = {500, 0, 0};
    rig.server->world().get<Networked>(far)->relevance = NetRelevance::Distance;
    REQUIRE(rig.server->net->call("mark", 1, CallTarget::All, 0, bullet));
    REQUIRE(rig.server->net->call("mark", 2, CallTarget::All));
    REQUIRE(rig.server->net->call("mark", 3, CallTarget::All, 0, far));  // the client is never told of it
    REQUIRE(rig.server->net->call("mark", 4, CallTarget::All));
    rig.step(20);
    CHECK(heard == std::vector<std::string>{"1@" + std::to_string(rig.id_of(bullet)), "2", "4"});
}

TEST_CASE("replication: a waiting call whose entity goes with the scene is not run without it") {
    Rig rig;
    Node& client = rig.connect();
    REQUIRE(rig.until([&] { return client.net->joined(); }));
    std::vector<std::string> heard;
    client.net->register_call("mark", CallSpec{}, [&](const RemoteCall& c) { heard.push_back(c.args.dump()); });
    const Entity bullet = rig.spawn({1, 1, 0});
    REQUIRE(rig.server->net->call("mark", 1, CallTarget::All, 0, bullet));  // waits for the spawn
    REQUIRE(rig.server->net->call("mark", 2, CallTarget::All));             // and waits behind it
    std::string error;
    REQUIRE_MESSAGE(rig.server->engine.load_scene("scenes/cave.scene.json", &error), error);
    rig.step(20);
    CHECK(heard == std::vector<std::string>{"2"});
}

TEST_CASE("replication: a call about an entity the client never gets is not run without it") {
    Rig rig;
    Node& client = rig.connect();
    REQUIRE(rig.until([&] { return client.net->joined(); }));
    std::vector<std::string> heard;
    client.net->register_call("mark", CallSpec{}, [&](const RemoteCall& c) { heard.push_back(c.args.dump()); });
    const Entity alone = rig.server->world().create("not_networked");
    REQUIRE(rig.server->net->call("mark", 1, CallTarget::All, 0, alone));
    REQUIRE(rig.server->net->call("mark", 2, CallTarget::All));
    REQUIRE(rig.server->net->call("mark", 3, CallTarget::All, 0, rig.server->find("cam")));  // every side has it
    rig.step(20);
    CHECK(heard == std::vector<std::string>{"2", "3"});
}

TEST_CASE("replication: what the project's own prefab says is used, whatever it looks like") {
    Rig rig;
    rig.project.write("prefabs/chat.prefab.json", R"({"format":"factoria.prefab/1","entity":{"id":"chat","components":{
      "Transform":{},"Script":{"path":"scripts/hero.js","props":{"folder":"/var/log/x.txt","command":"/help"}},
      "Networked":{"fields":["Transform"],"relevance":"always"}}}})");
    Node& client = rig.connect();
    REQUIRE(rig.until([&] { return client.net->joined(); }));
    LoadReport report;
    const Entity own = instantiate_prefab(rig.server->world(), "prefabs/chat.prefab.json", kNullEntity, report);
    const Entity changed = instantiate_prefab(rig.server->world(), "prefabs/chat.prefab.json", kNullEntity, report);
    REQUIRE_MESSAGE(report.error_count() == 0, report.summary());
    rig.server->world().get<Script>(changed)->props = Json{{"folder", "/etc/other.txt"}};
    rig.step(20);
    const Entity a = client.replica(rig.id_of(own)), b = client.replica(rig.id_of(changed));
    REQUIRE(a != kNullEntity);
    REQUIRE(b != kNullEntity);
    CHECK(client.world().get<Script>(a)->props.value("folder", "") == "/var/log/x.txt");
    CHECK(client.world().get<Script>(a)->props.value("command", "") == "/help");
    CHECK(client.world().get<Script>(b)->props.value("folder", "") != "/etc/other.txt");
}

TEST_CASE("replication: a child's position is local, whatever the floating origin of each side") {
    Rig rig;
    const Entity rack = rig.make("rack");
    const Entity shelf = rig.make("shelf", rack);
    rig.server->world().get<Transform>(shelf)->position = {1, 0, 0};
    rig.server->world().set_origin({500, 0, 0});
    Node& client = rig.connect();
    REQUIRE(rig.until([&] { return client.net->joined(); }));
    rig.step(10);
    client.world().set_origin({-200, 0, 0});
    rig.server->world().get<Transform>(shelf)->position = {2, 0, 0};
    const Entity late = rig.make("late", rack);
    rig.server->world().get<Transform>(late)->position = {0, 3, 0};
    rig.server->world().get<Transform>(rack)->position = {4, 0, 0};
    rig.step(20);
    const auto local = [&](Entity e) { return client.world().get<Transform>(client.replica(rig.id_of(e)))->position; };
    CHECK(near(local(rack), {704, 0, 0}));
    CHECK(near(local(shelf), {2, 0, 0}));
    CHECK(near(local(late), {0, 3, 0}));
}

TEST_CASE("replication: a part the client owns brings its whole tree into interest") {
    Rig rig;
    Node& client = rig.connect();
    REQUIRE(rig.until([&] { return client.net->joined(); }));
    const Entity bullet = rig.spawn({1, 1, 0});
    const Entity tip = rig.server->world().children(bullet).front();
    rig.server->world().get<Networked>(bullet)->relevance = NetRelevance::Owner;
    rig.server->world().get<Networked>(tip)->owner = static_cast<std::int32_t>(client.net->local_peer());
    rig.step(20);
    CHECK(client.replica(rig.id_of(bullet)) != kNullEntity);
    CHECK(client.replica(rig.id_of(tip)) != kNullEntity);
}

TEST_CASE("replication: a spawn that takes a destroyed scene entity's id does not leave a late client with both") {
    Rig rig;
    rig.server->world().destroy(rig.server->find("crate"));
    rig.server->engine.step(2);
    REQUIRE(rig.server->find("crate") == kNullEntity);
    World& world = rig.server->world();
    const Entity again = world.create("crate", "crate");
    world.add<Transform>(again).position = {9, 9, 0};
    world.add<Networked>(again).relevance = NetRelevance::Always;
    Node& late = rig.connect();
    REQUIRE(rig.until([&] { return late.net->joined(); }));
    rig.step(10);
    int old = 0, fresh = 0;
    late.world().each<Transform>([&](Entity, Transform& t) {
        old += near(t.position, {1, 2, 0}) ? 1 : 0;
        fresh += near(t.position, {9, 9, 0}) ? 1 : 0;
    });
    CHECK(old == 0);
    CHECK(fresh == 1);
}

TEST_CASE("replication: a world the server loaded from JSON is refused for what it is") {
    Rig rig;
    Node& client = rig.connect();
    REQUIRE(rig.until([&] { return client.net->joined(); }));
    std::string error;
    const Json scene = Json::parse(R"({"format":"factoria.scene/1","entities":[
        {"id":"made-up","components":{"Transform":{},"Networked":{}}}]})");
    REQUIRE_MESSAGE(rig.server->engine.load_scene_json(scene, "preview", &error), error);
    REQUIRE(rig.until([&] { return client.net->role() == SessionRole::Off; }));
    const std::string why = client.net->info()["disconnected"].get<std::string>();
    INFO(why);
    CHECK(why.find("loaded from JSON") != std::string::npos);
}

TEST_CASE("replication: spawns and despawns arrive over a network that loses much") {
    Rig rig;
    Conditions link;
    link.delayMs = 60;
    link.loss = 0.3;
    link.reorder = 0.2;
    Node& client = rig.connect(link, 11);
    REQUIRE(rig.until([&] { return client.net->joined(); }));
    std::vector<Entity> kept;
    for (int i = 0; i < 40; ++i) {
        const Entity e = rig.spawn({static_cast<float>(i), 1, 0});
        rig.step(5);
        if (i % 2)
            rig.server->world().destroy(e);
        else
            kept.push_back(e);
        rig.step(3);
    }
    CHECK(rig.until([&] {
        return same_world(*rig.server, client) &&
               client.count(NetEvent::Type::Spawned) - client.count(NetEvent::Type::Despawned) == 20;
    }));
    for (const Entity e : kept) CHECK(client.replica(rig.id_of(e)) != kNullEntity);
}

TEST_CASE("replication: with a tiny budget every entity still gets its turn") {
    Rig rig;
    rig.options.maxBytesPerSecond = 2048;
    std::vector<Entity> many;
    for (int i = 0; i < 40; ++i) many.push_back(rig.make("m" + std::to_string(i)));
    Node& client = rig.connect();
    REQUIRE(rig.until([&] { return client.net->joined(); }));
    for (int i = 0; i < 900; ++i) {
        for (std::size_t m = 0; m < many.size(); ++m)
            rig.server->world().get<Transform>(many[m])->position = {static_cast<float>(i) * 0.01f,
                                                                     static_cast<float>(m), 0};
        rig.step();
    }
    int behind = 0;
    for (const Entity e : many) {
        const Entity replica = client.replica(rig.id_of(e));
        REQUIRE(replica != kNullEntity);
        behind += client.world().get<Transform>(replica)->position.x < 6.0f ? 1 : 0;
    }
    CHECK(behind == 0);
}

TEST_CASE("replication: Networked taken away and given back starts over on every peer") {
    Rig rig;
    Node& client = rig.connect();
    REQUIRE(rig.until([&] { return client.net->joined(); }));
    rig.step(10);  // the client has version 1 of everything, which is what a new tracking starts from
    World& world = rig.server->world();
    const Entity crate = rig.server->find("crate");
    world.remove<Networked>(crate);
    rig.step(10);
    rig.server->at("crate").position = {7, 7, 0};
    world.add<Networked>(crate);
    CHECK(rig.until([&] { return near(client.at("crate").position, {7, 7, 0}); }, 200));
}

TEST_CASE("replication: a client that takes nothing is dropped, not left behind") {
    Rig rig;
    Node& client = rig.connect();
    REQUIRE(rig.until([&] { return client.net->joined(); }));
    CallSpec big;
    big.maxBytes = kMaxCallBytes;
    rig.server->net->register_call("blob", big, {});
    const std::string payload(60000, 'x');
    for (int i = 0; i < 200; ++i) REQUIRE(rig.server->net->call("blob", payload, CallTarget::All));
    rig.server->engine.step(3);
    CHECK(rig.server->net->peers().empty());
    CHECK(rig.server->count(NetEvent::Type::Left) == 1);
}

TEST_CASE("replication: values waiting to be shown are held once, however many samples share them") {
    Rig rig;
    Conditions link;
    link.delayMs = 80;
    link.jitterMs = 60;
    Node& client = rig.connect(link, 5);
    REQUIRE(rig.until([&] { return client.net->joined(); }));
    auto r = rig.server->engine.commands().call(
        "script.eval", Json::object({{"code", "world.find('hero').behaviour.score = 'x'.repeat(4000)"}}));
    REQUIRE(r.ok);
    std::uint64_t most = 0;
    for (int i = 0; i < 300; ++i) {
        rig.server->at("hero").position = {static_cast<float>(i) * 0.1f, 0, 0};
        rig.step();
        most = std::max(most, client.net->info()["bufferedBytes"].get<std::uint64_t>());
    }
    CHECK(most > 4000);
    CHECK(most < 16000);  // a copy of the text in every sample would be many times this
}

TEST_CASE("replication: hosting again with other options is refused") {
    Rig rig;
    (void)rig.connect();
    ServerOptions other = rig.options;
    other.maxPeers = 2;
    auto [a, b] = make_memory_pair();
    const auto again = rig.server->net->host(std::move(a), other);
    REQUIRE_FALSE(again);
    CHECK(again.error().message.find("options") != std::string::npos);
}
