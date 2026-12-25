// The headset in a networked game (docs/XR_INTERACTION.md, "Over the network"): a server and a client in one process over
// the memory pair, each with a simulated headset and its own player's rig.
#include <doctest.h>

#include <cmath>
#include <filesystem>
#include <format>
#include <fstream>
#include <memory>
#include <optional>
#include <span>
#include <string>
#include <vector>

#include "fa/core/features.h"
#include "fa/core/fs.h"
#include "fa/platform/net/transport.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/replication.h"
#include "fa/scene/components.h"
#include "fa/scene/net_codec.h"
#include "fa/scene/networked.h"
#include "fa/scene/world.h"
#include "fa/scene/xr_interaction.h"
#include "fa/scene/xr_origin.h"
#include "fa/script/script.h"
#include "../src/net_internal.h"
#include "../src/net_rig.h"
#include "script_arena_env.h"

namespace fa::net {
struct ReplicationTestAccess {
    static Replication::State& state(Replication& net) { return *net.s_; }
};
}  // namespace fa::net

using namespace fa;
using namespace fa::net;
namespace stdfs = std::filesystem;

namespace {

const Vec3 kAtBall{0.2f, 1.0f, -0.3f};  // where the right hand starts
const Vec3 kAside{0.6f, 1.2f, -0.3f};

// `traced`: with Networked.predict. `shared`: the right hand has a Networked of its own.
std::string rig_of(const std::string& name, bool traced = false, bool shared = false) {
    return std::format(
        R"({{"id":"{0}","components":{{"Transform":{{}},"XROrigin":{{}},"Networked":{{"relevance":"always"{1}}}}},"children":[
      {{"id":"{0}Head","components":{{"Transform":{{}},"Camera":{{"projection":"perspective"}}}}}},
      {{"id":"{0}Right","components":{{"Transform":{{}},"XRTracked":{{"track":"rightHand"}},"XRGrabber":{{}}{2}}}}},
      {{"id":"{0}Left","components":{{"Transform":{{}},"XRTracked":{{"track":"leftHand"}},"XRGrabber":{{}}}}}}]}})",
        name, traced ? R"(,"predict":true)" : "", shared ? R"(,"Networked":{"relevance":"always"})" : "");
}

// A player's rig as a game's server spawns one, and the script that does (docs/XR_INTERACTION.md).
const char* kVrPlayer = R"({"format":"factoria.prefab/1","entity":{"name":"VrPlayer","components":{
  "Transform":{},"XROrigin":{},"XRLocomotion":{"move":"smooth","turn":"none","fade":0},
  "CharacterController3D":{"radius":0.2,"height":1.7,"center":[0,0.85,0]},"Networked":{"relevance":"always"}},
  "children":[
    {"name":"Head","components":{"Transform":{},"Camera":{"projection":"perspective"}}},
    {"name":"Right","components":{"Transform":{},"XRTracked":{"track":"rightHand"},"XRGrabber":{}}},
    {"name":"Left","components":{"Transform":{},"XRTracked":{"track":"leftHand"},"XRGrabber":{}}}]}})";
const char* kRules = R"JS(
import { Behaviour, game, net, world } from "factoria";
export default class Rules extends Behaviour {
  static runsOn = "server";
  seated = new Set();
  onStart() {
    for (const peer of net.peers) this.seat(peer);
    game.on("netJoined", ({ peer }) => this.seat(peer));
    game.on("netLeft", ({ peer }) => this.seated.delete(peer));
  }
  seat(peer) {
    if (peer === 0 || this.seated.has(peer)) return;
    this.seated.add(peer);
    net.setOwner(world.spawnPrefab("vr_player.prefab.json", { position: [3, 0, 0] }), peer);
  }
}
)JS";

// The head's place in the player's room, a number a step.
const char* kTrace = R"JS(
import { Behaviour, world } from "factoria";
export default class Trace extends Behaviour {
  onFixedUpdate() {
    (this.trace ||= []).push(world.find("guestHead").transform.position.x);
  }
}
)JS";

// The hands that let a thing go, as its script on this machine heard.
const char* kFreed = R"JS(
import { Behaviour } from "factoria";
export default class Freed extends Behaviour {
  onRelease(hand) { (this.freed ||= []).push(hand.id); }
}
)JS";

// `noted`: with that script.
std::string thing(const std::string& id, const std::string& position, const std::string& grabbable = "{}",
                  bool noted = false) {
    return std::format(
        R"({{"id":"{}","components":{{"Transform":{{"position":{}}},"Collider3D":{{"size":[0.2,0.2,0.2]}},
      "RigidBody3D":{{"mass":1,"gravityScale":0,"linearDamping":2,"angularDamping":2}},"XRGrabbable":{},{}
      "Networked":{{"fields":["Transform.position","Transform.rotation"],"relevance":"always"}}}}}})",
        id, position, grabbable, noted ? R"("Script":{"path":"freed.js"},)" : "");
}

struct Node {
    Engine engine;
    Replication* net = nullptr;

    World& world() { return engine.world(); }
    Entity find(const std::string& id) {
        const Entity e = world().find_by_id(id);
        REQUIRE(e != kNullEntity);
        return e;
    }
    Vec3 where(const std::string& id) { return world().world_position(find(id)); }
    Entity held(const std::string& hand) { return std::as_const(world()).get<XRGrabber>(find(hand))->held; }
    std::int32_t owner(const std::string& id) { return std::as_const(world()).get<Networked>(find(id))->owner; }
    void call(const char* command, const Json& args) {
        auto r = engine.commands().call(command, args);
        REQUIRE_MESSAGE(r.ok, r.error.dump());
    }
    // Moves a hand there over `steps` steps; its grip as given.
    void move(const std::string& side, Vec3 to, int steps, int grip) {
        const Json hand = Json::object({{"position", Json::array({to.x, to.y, to.z})}, {"grip", grip}});
        call("xr.simulate",
             Json{{"path", Json::array({Json::object({{"step", steps}, {"hands", Json::object({{side, hand}})}})})}});
    }
};

// A project with two rigs and a server and a client of it, not connected yet.
struct Machines {
    stdfs::path dir = fs::make_temp_dir("fa_net_xr").value();
    std::uint64_t now = 0;  // microseconds; a frame is one step of every engine
    std::unique_ptr<Node> server, client, third;

    // `more`: further entities of the scene, each after a comma.
    explicit Machines(const std::string& grabbable = "{}", bool traced = false, bool noted = false,
                      const std::string& more = "", bool shared = false) {
        put("trace.js", kTrace);
        put("freed.js", kFreed);
        put("vr_player.prefab.json", kVrPlayer);
        put("rules.js", kRules);
        put("factoria.json", R"({"format":"factoria.project/1","name":"Hands","id":"com.example.nethands",
              "mainScene":"main.scene.json","display":{"width":64,"height":64},"physics":{"fixedHz":60}})");
        // Something of the guest's that is predicted, for the server to correct.
        const std::string pawn = traced ? R"(,{"id":"pawn","components":{"Transform":{},"Script":{"path":"trace.js"},
              "Networked":{"relevance":"always","predict":true}}})"
                                        : "";
        put("main.scene.json",
            std::format(R"({{"format":"factoria.scene/1","entities":[{},{},{},{},
              {{"id":"wall","components":{{"Transform":{{"position":[0,1,-2]}},"Networked":{{"relevance":"always"}}}}}}{}]}})",
                        rig_of("host"), rig_of("guest", traced, shared),
                        thing("ball", "[0.2,1,-0.3]", grabbable, noted), thing("rock", "[20,1,0]"), pawn + more));
        server = start();
        client = start();
    }
    ~Machines() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void put(const std::string& rel, const std::string& text) const {
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    std::unique_ptr<Node> start() {
        auto node = std::make_unique<Node>();
        EngineConfig config;
        config.projectDir = dir.generic_string();
        config.headless = true;
        config.graphics = false;
        config.hotReload = false;
        config.jobThreads = "0";
        std::string error;
        REQUIRE_MESSAGE(node->engine.init(config, nullptr, &error), error);
        node->net = &Replication::of(node->engine);
        node->net->set_clock([this] { return now; });
        return node;
    }
    void step(int frames = 1) {
        for (int i = 0; i < frames; ++i) {
            now += 16'667;
            server->engine.step(1);
            if (client) client->engine.step(1);
            if (third) third->engine.step(1);
        }
    }
    template <class Done>
    bool until(Done done, int cap = 600) {
        for (int i = 0; i < cap; ++i) {
            if (done()) return true;
            step();
        }
        return done();
    }
    std::int32_t peer() { return static_cast<std::int32_t>(client->net->local_peer()); }
};

// A replicate session: the client's rig is its own, and both headsets are on with their hands at the ball.
struct Pair : Machines {
    explicit Pair(const std::string& grabbable = "{}", const ServerOptions& options = {}, bool traced = false,
                  bool noted = false, const std::string& more = "", bool shared = false)
        : Machines(grabbable, traced, noted, more, shared) {
        auto [a, b] = make_memory_pair();
        REQUIRE(server->net->host(std::move(a), options));
        REQUIRE(client->net->join(std::move(b)));
        REQUIRE(until([&] { return client->net->joined(); }));
        REQUIRE(server->net->set_owner(server->find("guest"), client->net->local_peer()));
        REQUIRE(until([&] { return client->owner("guest") == peer(); }));
        if (traced) REQUIRE(server->net->set_owner(server->find("pawn"), client->net->local_peer()));
        for (Node* node : {server.get(), client.get()}) put_on_headset(*node);
        step(30);
    }
    static void put_on_headset(Node& node) {
        node.call("xr.simulate", Json::parse(R"({"hands":{"right":{"position":[0.2,1,-0.3]},
                                                          "left":{"position":[-0.2,1,-0.3]}}})"));
    }
};

ServerOptions match_of(SessionMode mode) {
    ServerOptions options;
    options.match.mode = mode;
    options.match.players = 2;
    options.match.seed = 42;
    return options;
}

Json match_info(Node& node) {
    auto r = node.engine.commands().call("net.info", Json::object());
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    return r.result;
}

float apart(const Vec3& a, const Vec3& b) { return length(a - b); }

// A socket of the scene, at where the ball is.
const char* kHolster = R"(,{"id":"holster","components":{"Transform":{"position":[0.2,1,-0.3]},
    "XRSocket":{"radius":0.15,"holds":"ball","snapTime":0}}})";

Entity in_holster(Node& node) { return std::as_const(node.world()).get<XRSocket>(node.find("holster"))->holds; }

// A Msg::Grab as a client's own code would write it, or one that does not keep to it. `at`: a pose with it (kind 1).
void send_grab(Node& node, std::uint8_t kind, std::uint32_t netId, std::uint64_t seq = 0, const Vec3* at = nullptr) {
    Replication::State& s = ReplicationTestAccess::state(*node.net);
    BitWriter out;
    out.u8(static_cast<std::uint8_t>(Msg::Grab));
    out.varuint(s.client->generation);
    out.u8(kind);
    out.varuint(netId);
    if (kind == 1) {
        out.varuint(seq);
        out.flag(true);  // flying
        for (const float v : {at->x, at->y, at->z}) out.f64(v);
        for (const float v : {0.0f, 0.0f, 0.0f, 1.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f, 0.0f}) out.f32(v);
    }
    s.send(s.links.front(), s.client->server, out, Delivery::ReliableOrdered, kWorldChannel);
}

// What a modified client says of its rig: the origin at `at`, and nothing of a head or a hand.
void send_rig(Node& node, std::uint64_t epoch, std::uint64_t seq, std::uint32_t netId, const Vec3& at) {
    Replication::State& s = ReplicationTestAccess::state(*node.net);
    BitWriter out;
    out.u8(static_cast<std::uint8_t>(Msg::Rig));
    out.varuint(s.client->generation);
    out.varuint(epoch);
    out.varuint(seq);
    out.varuint(netId);
    out.flag(true);  // the headset is on
    out.varuint(0);  // from the world
    for (const float v : {at.x, at.y, at.z}) out.f64(v);
    write_rig_rotation(out, Quat{});
    write_rig_parts(out, XrRigPose{});
    REQUIRE(s.send(s.links.front(), s.client->server, out, Delivery::ReliableOrdered, kWorldChannel));
}

// The guest's machine takes its headset off: from here it says of the rig only what is written for it.
std::uint32_t silence_rig(Pair& game) {
    game.client->call("xr.simulate", Json::parse(R"({"state":"quit"})"));
    game.step(120);
    return std::as_const(game.client->world()).get<Networked>(game.client->find("guest"))->netId;
}

// A way in that nobody arrives through: what the next server opens (players reach it by a pair of their own).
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

}  // namespace

TEST_CASE("net xr: each headset drives its own player's rig and no other") {
    Pair game;
    Node& server = *game.server;
    Node& client = *game.client;
    CHECK(server.world().net_peer() == 0);
    CHECK(client.world().net_peer() == game.peer());

    client.move("right", kAtBall, 5, 1);
    game.step(30);
    CHECK(client.held("guestRight") == client.find("ball"));
    CHECK(client.held("hostRight") == kNullEntity);  // the other player's hand, seen here
    CHECK(server.held("guestRight") == kNullEntity);
    CHECK(server.held("hostRight") == kNullEntity);
    CHECK(server.owner("ball") == game.peer());

    // The server's hands are the host's alone.
    const Vec3 before = server.where("guestLeft");
    server.move("left", {-1.0f, 2.0f, 0.0f}, 5, 0);
    game.step(10);
    CHECK(apart(server.where("hostLeft"), {-1.0f, 2.0f, 0.0f}) < 0.01f);
    CHECK(apart(server.where("guestLeft"), before) < 0.01f);
}

TEST_CASE("net xr: what a client holds is where its hand says, and flies on from it") {
    Pair game;
    Node& server = *game.server;
    Node& client = *game.client;
    client.move("right", kAtBall, 5, 1);
    game.step(30);
    REQUIRE(server.owner("ball") == game.peer());

    client.move("right", kAside, 30, 1);
    game.step(60);
    CHECK(apart(client.where("ball"), kAside) < 0.05f);
    CHECK(apart(server.where("ball"), kAside) < 0.05f);

    // Thrown: the server follows the flight with no jump, and has the ball again when it stops.
    client.move("right", {0.6f, 1.2f, -1.5f}, 15, 1);
    game.step(15);
    client.move("right", {0.6f, 1.2f, -1.5f}, 1, 0);
    Vec3 last = server.where("ball");
    float longest = 0, gone = 0;
    for (int i = 0; i < 420; ++i) {
        game.step();
        const Vec3 at = server.where("ball");
        longest = std::max(longest, apart(at, last));
        gone += apart(at, last);
        last = at;
    }
    CHECK(client.held("guestRight") == kNullEntity);
    CHECK(gone > 0.5f);
    CHECK(longest < 0.4f);
    CHECK(server.owner("ball") == 0);
    CHECK(apart(client.where("ball"), server.where("ball")) < 0.05f);
}

TEST_CASE("net xr: what is out of a player's reach, or is not to be taken, stays where it is") {
    Pair game;
    Node& server = *game.server;
    Node& client = *game.client;
    client.move("right", {20.0f, 1.0f, 0.0f}, 2, 0);
    game.step(10);
    client.move("right", {20.0f, 1.0f, 0.0f}, 1, 1);
    game.step(60);
    CHECK(server.owner("rock") == 0);
    CHECK(client.held("guestRight") == kNullEntity);
    CHECK(apart(server.where("rock"), {20.0f, 1.0f, 0.0f}) < 0.01f);

    // A client that asks for what no hand may take: nothing changes, whatever it sends afterwards.
    Replication::State& s = ReplicationTestAccess::state(*client.net);
    const std::uint32_t netId = std::as_const(client.world()).get<Networked>(client.find("wall"))->netId;
    for (const std::uint8_t kind : {std::uint8_t{0}, std::uint8_t{2}}) {
        BitWriter out;
        out.u8(static_cast<std::uint8_t>(Msg::Grab));
        out.varuint(s.client->generation);
        out.u8(kind);
        out.varuint(netId);
        if (kind == 2) out.flag(false);
        REQUIRE(s.send(s.links.front(), s.client->server, out, Delivery::ReliableOrdered, kWorldChannel));
    }
    game.step(20);
    CHECK(server.owner("wall") == 0);
    CHECK(client.net->joined());
}

TEST_CASE("net xr: with no limit of reach, what is far is given too") {
    ServerOptions options;
    options.grabReach = 0;
    Pair game("{}", options);
    Node& client = *game.client;
    client.move("right", {20.0f, 1.0f, 0.0f}, 2, 0);
    game.step(10);
    client.move("right", {20.0f, 1.0f, 0.0f}, 1, 1);
    CHECK(game.until([&] { return game.server->owner("rock") == game.peer(); }, 60));
}

TEST_CASE("net xr: a second player takes a thing out of the first one's hand as the thing says") {
    ScriptArenaOn arena;
    Pair game("{}", {}, false, true);
    Node& server = *game.server;
    Node& client = *game.client;
    // The hands whose release the ball's script has heard of on a machine: that machine's own player's.
    const auto let_go = [](Node& node) {
        auto r = node.engine.commands().call(
            "script.eval", Json::object({{"code", "(world.find('ball').behaviour.freed || []).join()"}}));
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result["value"].get<std::string>();
    };
    server.move("right", kAtBall, 2, 1);
    game.step(30);
    REQUIRE(server.held("hostRight") == server.find("ball"));
    client.move("right", kAtBall, 2, 1);
    game.step(40);
    CHECK(client.held("guestRight") == client.find("ball"));
    CHECK(server.held("hostRight") == kNullEntity);
    CHECK(server.owner("ball") == game.peer());
    CHECK(let_go(server) == "hostRight");
    CHECK(let_go(client) == "");

    // And back: the server takes it, and the client's hand lets go.
    server.move("right", kAtBall, 2, 0);
    game.step(10);
    server.move("right", kAtBall, 2, 1);
    game.step(40);
    CHECK(server.held("hostRight") == server.find("ball"));
    CHECK(client.held("guestRight") == kNullEntity);
    CHECK(server.owner("ball") == 0);
    CHECK(let_go(client) == "guestRight");
}

TEST_CASE("net xr: a thing that no second hand may take stays with the first player") {
    Pair game(R"({"secondHand":"none"})");
    Node& server = *game.server;
    Node& client = *game.client;
    server.move("right", kAtBall, 2, 1);
    game.step(30);
    REQUIRE(server.held("hostRight") == server.find("ball"));
    client.move("right", kAtBall, 2, 1);
    game.step(60);
    CHECK(client.held("guestRight") == kNullEntity);
    CHECK(server.held("hostRight") == server.find("ball"));
    CHECK(server.owner("ball") == 0);
}

TEST_CASE("net xr: a player who leaves lets go, and the thing is the server's again") {
    Pair game;
    Node& server = *game.server;
    Node& client = *game.client;
    client.move("right", kAtBall, 2, 1);
    REQUIRE(game.until([&] { return server.owner("ball") == game.peer(); }, 60));
    client.net->leave("left");
    game.step(30);
    CHECK(server.owner("ball") == 0);
    CHECK(std::as_const(server.world()).get<Networked>(server.find("ball"))->remote == false);
    CHECK(client.world().net_peer() == -1);
    // The client goes on alone with both rigs its own.
    CHECK_FALSE(network_elsewhere(client.world(), client.find("hostRight")));
}

TEST_CASE("net xr: a match is refused while a headset is on, and a headset while a match is on") {
    ScriptArenaOn arena;
    for (const SessionMode mode : {SessionMode::Rollback, SessionMode::Lockstep}) {
        CAPTURE(static_cast<int>(mode));
        Machines game;
        Node& server = *game.server;
        Pair::put_on_headset(server);
        {
            auto [a, b] = make_memory_pair();
            const auto refused = server.net->host(std::move(a), match_of(mode));
            REQUIRE_FALSE(refused);
            CHECK(refused.error().message.find("no headset") != std::string::npos);
            CHECK(refused.error().hint.find("xr.stop") != std::string::npos);
        }
        server.call("xr.stop", Json::object());
        game.step(2);
        auto [a, b] = make_memory_pair();
        const auto hosted = server.net->host(std::move(a), match_of(mode));
        REQUIRE_MESSAGE(hosted.ok(), (hosted ? std::string() : hosted.error().message));
        // Still waiting for the second player, and already a match.
        for (const char* command : {"xr.simulate", "xr.start"}) {
            CAPTURE(command);
            const auto r = server.engine.commands().call(command, Json::object());
            REQUIRE_FALSE(r.ok);
            CHECK(r.error.dump().find("no headset") != std::string::npos);
        }
        CHECK(server.engine.input().xr_tracking().state == xr::SessionState::Off);

        // A player who joins with the headset on leaves with the reason.
        Node& client = *game.client;
        Pair::put_on_headset(client);
        REQUIRE(client.net->join(std::move(b)));
        CHECK(game.until([&] { return match_info(client).contains("disconnected"); }));
        CHECK(match_info(client).value("disconnected", std::string()).find("no headset") != std::string::npos);
    }
}

TEST_CASE("net xr: a match of a scene with rigs runs on screens, and a headset's state does not hold it") {
    ScriptArenaOn arena;
    for (const SessionMode mode : {SessionMode::Rollback, SessionMode::Lockstep}) {
        CAPTURE(static_cast<int>(mode));
        Machines game;
        auto [a, b] = make_memory_pair();
        REQUIRE(game.server->net->host(std::move(a), match_of(mode)));
        REQUIRE(game.client->net->join(std::move(b)));
        REQUIRE(game.until([&] { return game.server->net->match_running() && game.client->net->match_running(); }));
        game.step(60);
        // What a headset that is taken off reports: the match's clock is every machine's and goes on.
        xr::Tracking away;
        away.state = xr::SessionState::Visible;
        game.client->engine.input().on_xr_tracking(away);
        game.step();
        CHECK(game.client->engine.scripts().user_time_scale() == 1.0);
        const int before = match_info(*game.client)["match"].value("step", 0);
        game.step(120);
        for (Node* node : {game.server.get(), game.client.get()}) {
            const Json info = match_info(*node);
            INFO(info.dump());
            CHECK_FALSE(info["match"].contains("desync"));
        }
        CHECK(match_info(*game.client)["match"].value("step", 0) >= before + 100);
    }
}

TEST_CASE("net xr: a correction plays each step again with the head it had, and keeps what is held") {
    ScriptArenaOn arena;
    Pair game("{}", {}, true);
    Node& server = *game.server;
    Node& client = *game.client;
    Conditions link;
    link.delayMs = 80;
    client.engine.net_hub().simulate(link, 3);
    client.call("xr.simulate", Json::parse(R"({"position":[0,1.7,0]})"));
    client.move("right", kAtBall, 5, 1);
    game.step(120);
    REQUIRE(client.held("guestRight") == client.find("ball"));
    const auto trace = [&] {
        auto r = client.engine.commands().call("script.eval", Json{{"code", "world.find('pawn').behaviour.trace"}});
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result["value"].get<std::vector<float>>();
    };
    const auto corrections = [&](const char* key) { return match_info(client)["prediction"].value(key, 0); };
    const std::size_t from = trace().size() - 1;
    const int before = corrections("corrections");

    // The head and the hand walk a metre, a centimetre a step, while the server keeps moving the player's pawn.
    client.call("xr.simulate", Json::parse(R"({"path":[{"step":100,"position":[1,1.7,0],
        "hands":{"right":{"position":[1.2,1,-0.3],"grip":1}}}]})"));
    for (int i = 0; i < 180; ++i) {
        if (i % 20 == 10) {
            server.world().get<Transform>(server.find("pawn"))->position.z += 0.3f;
            // The rig is the player's to move: what moves a predicted one a little here is the twin of its own move.
            server.world().get<Transform>(server.find("guest"))->position.z += 0.3f;
        }
        game.step();
        CAPTURE(i);
        REQUIRE(client.held("guestRight") == client.find("ball"));
    }
    CHECK(corrections("corrections") >= before + 3);
    CHECK(corrections("stepsReplayed") > 20);

    // A step played again with today's head would leave a run of steps at one place and a jump before it.
    const std::vector<float> seen = trace();
    REQUIRE(seen.size() > from + 100);
    float longest = 0, back = 0;
    int still = 0, stillest = 0;
    for (std::size_t i = from + 1; i < seen.size(); ++i) {
        const float step = seen[i] - seen[i - 1];
        longest = std::max(longest, step);
        back = std::min(back, step);
        still = step == 0 && seen[i] > 0.001f && seen[i] < 0.999f ? still + 1 : 0;
        stillest = std::max(stillest, still);
    }
    CHECK(longest < 0.04f);
    CHECK(back > -0.001f);
    CHECK(stillest <= 3);
    CHECK(seen.back() == doctest::Approx(1.0f));
    // The head and the hand are where the newest poses say, from where the player's machine has the rig.
    const Vec3 origin = client.where("guest");
    CHECK(length(origin) < 0.01f);
    CHECK(apart(client.where("guestHead"), origin + Vec3{1.0f, 1.7f, 0.0f}) < 0.01f);
    CHECK(apart(client.where("guestRight"), origin + Vec3{1.2f, 1.0f, -0.3f}) < 0.01f);
    game.step(60);
    CHECK(client.held("guestRight") == client.find("ball"));
    CHECK(server.owner("ball") == game.peer());
    CHECK(apart(server.where("ball"), client.where("ball")) < 0.05f);

    // More than a metre in a step is the server putting the player somewhere, predicted or not.
    server.world().get<Transform>(server.find("guest"))->position.x += 5;
    game.step(30);
    CHECK(client.where("guest").x == doctest::Approx(5).epsilon(0.01));
    CHECK(server.where("guest").x == doctest::Approx(5).epsilon(0.01));
}

TEST_CASE("net xr: a host that leaves while a player holds a thing does not leave it that player's for good") {
    Machines game;
    Node& server = *game.server;
    Node& holder = *game.client;
    const std::unique_ptr<Node> next = game.start();  // joins first: the one that takes the server's place
    ServerOptions options;
    options.migration = Migration::Known;
    options.reconnectSeconds = 20;
    // A pair of `to`'s own for one more player: the player's end of it.
    const auto plug = [&options](Node& to) -> Result<std::unique_ptr<Transport>> {
        auto [a, b] = make_memory_pair();
        if (auto hosted = to.net->host(std::move(a), options); !hosted) return hosted.error();
        return std::unique_ptr<Transport>(std::move(b));
    };
    const auto join = [&](Node& node) {
        Node* n = &node;
        auto road = std::make_shared<MigrationRoad>();
        road->claim = [](int) -> Result<ClaimedWay> {
            ClaimedWay way;
            way.transport = std::make_unique<Door>();
            return way;
        };
        road->reach = [&plug,
                       &next](const MigrationHeir&,
                              const std::vector<crypto::Ed25519PublicKey>&) -> Result<std::unique_ptr<Transport>> {
            if (next->net->role() != SessionRole::Server) return make_error("nobody there");
            return plug(*next);
        };
        JoinOptions how;
        how.road = road;
        auto way = plug(server);
        REQUIRE(way);
        REQUIRE(n->net->join(
            std::move(way.value()), [] { return Result<std::unique_ptr<Transport>>(make_error("gone")); }, how));
    };
    const auto step = [&](int frames) {
        for (int i = 0; i < frames; ++i) {
            game.step();
            next->engine.step(1);
        }
    };
    join(*next);
    step(30);
    join(holder);
    step(30);
    REQUIRE(next->net->local_peer() == 1);
    REQUIRE(holder.net->local_peer() == 2);
    REQUIRE(server.net->set_owner(server.find("guest"), 2));
    step(30);
    Pair::put_on_headset(holder);
    bool at_once = false;
    SUBCASE("long after the grab") {}
    SUBCASE("as soon as the server has lent it") { at_once = true; }
    holder.move("right", kAtBall, 5, at_once ? 0 : 1);
    step(at_once ? 20 : 90);
    if (at_once) {
        holder.move("right", kAtBall, 1, 1);
        for (int i = 0; i < 30 && server.owner("ball") != 2; ++i) step(1);
        step(2);
    }
    REQUIRE(holder.held("guestRight") == holder.find("ball"));
    REQUIRE(server.owner("ball") == 2);

    server.net->leave();
    step(300);
    REQUIRE(next->net->role() == SessionRole::Server);
    REQUIRE(holder.net->joined());
    REQUIRE_FALSE(holder.net->info().value("reconnecting", false));

    holder.move("right", kAtBall, 1, 0);
    step(420);
    CHECK(holder.held("guestRight") == kNullEntity);
    CHECK(next->owner("ball") == 0);
    CHECK(holder.owner("ball") == 0);
    // And the new server hears where the player's hand is.
    holder.move("right", {0.5f, 1.4f, -0.4f}, 5, 0);
    step(60);
    CHECK(apart(next->where("guestRight"), holder.where("guestRight")) < 0.02f);
    CHECK(apart(next->where("guestRight"), {0.5f, 1.4f, -0.4f}) < 0.02f);
}

TEST_CASE("net xr: a holster forgets what another player draws from it, and follows the server meanwhile") {
    Pair game("{}", {}, false, false, kHolster);
    Node& server = *game.server;
    Node& client = *game.client;
    REQUIRE(in_holster(client) == client.find("ball"));
    server.move("right", kAtBall, 2, 1);
    REQUIRE(game.until([&] { return server.held("hostRight") == server.find("ball"); }, 60));
    server.move("right", {2.0f, 1.2f, -0.3f}, 30, 1);
    game.step(120);
    CHECK(in_holster(server) == kNullEntity);
    CHECK(in_holster(client) == kNullEntity);
    CHECK(apart(client.where("ball"), server.where("ball")) < 0.05f);
}

TEST_CASE("net xr: what a client puts in a socket is taken out of it by another player") {
    Pair game("{}", {}, false, false,
              R"(,{"id":"holster","components":{"Transform":{"position":[0.6,1.2,-0.3]},"XRSocket":{"radius":0.15}}})");
    Node& server = *game.server;
    Node& client = *game.client;
    client.move("right", kAtBall, 2, 1);
    REQUIRE(game.until([&] { return server.owner("ball") == game.peer(); }, 60));
    client.move("right", kAside, 30, 1);
    game.step(60);
    client.move("right", kAside, 1, 0);
    REQUIRE(game.until([&] { return in_holster(server) == server.find("ball") && server.owner("ball") == 0; }, 120));
    client.move("right", {0.2f, 1.0f, -0.3f}, 5, 0);
    game.step(30);
    CHECK(in_holster(client) == client.find("ball"));

    server.move("right", kAside, 30, 0);
    game.step(30);
    server.move("right", kAside, 1, 1);
    REQUIRE(game.until([&] { return server.held("hostRight") == server.find("ball"); }, 60));
    server.move("right", {2.0f, 1.2f, -0.3f}, 30, 1);
    game.step(120);
    CHECK(in_holster(client) == kNullEntity);
    CHECK(apart(client.where("ball"), server.where("ball")) < 0.05f);
}

TEST_CASE("net xr: a client that asks and moves by turns flies a thing no further than its hand and a throw") {
    Pair game;
    Node& server = *game.server;
    Node& client = *game.client;
    const std::uint32_t ball = std::as_const(client.world()).get<Networked>(client.find("ball"))->netId;
    const Vec3 start = server.where("ball");
    // From here the client's engine stands still: it says only what is written here.
    const auto frame = [&](int frames) {
        for (int f = 0; f < frames; ++f) {
            game.now += 16'667;
            server.engine.step(1);
        }
    };

    // Catches itself again, throws 4 m on from there, and again.
    send_grab(client, 0, ball);
    frame(2);
    REQUIRE(server.owner("ball") == game.peer());
    float furthest = 0;
    for (std::uint64_t i = 1; i <= 60; ++i) {
        const Vec3 to = server.where("ball") + Vec3{4, 0, 0};
        send_grab(client, 1, ball, i, &to);
        frame(4);
        send_grab(client, 0, ball);  // caught, it says, wherever it is
        frame(4);
        furthest = std::max(furthest, apart(server.where("ball"), start));
    }
    CHECK(furthest < 15.0f);  // the reach (6 m) and one throw's slack: not 4 m more each time
    CHECK(furthest > 3.0f);   // and it did fly

    // Many poses in one tick, each a little further: the flight is measured from where it was let go, once.
    frame(200);  // the server takes it back
    REQUIRE(server.owner("ball") == 0);
    const Vec3 rock = server.where("ball");
    server.world().set_world_position(server.find("guest"), rock);
    send_grab(client, 0, ball);
    frame(2);
    REQUIRE(server.owner("ball") == game.peer());
    for (std::uint64_t i = 1; i <= 40; ++i) {
        const Vec3 to = rock + Vec3{static_cast<float>(i), 0, 0};
        send_grab(client, 1, ball, i, &to);
    }
    frame(1);
    CHECK(apart(server.where("ball"), rock) < 7.0f);
}

TEST_CASE("net xr: what a leaving player only had in hand is the server's again, whatever its onOwnerLeft") {
    Pair game;
    Node& server = *game.server;
    Node& client = *game.client;
    server.world().get<Networked>(server.find("ball"))->onOwnerLeft = NetOwnerLeft::Despawn;
    client.move("right", kAtBall, 2, 1);
    REQUIRE(game.until([&] { return server.owner("ball") == game.peer(); }, 60));
    client.net->leave("left");
    game.step(30);
    REQUIRE(server.world().find_by_id("ball") != kNullEntity);
    CHECK(server.owner("ball") == 0);
}

namespace {

// A third player, who joins now.
void join_third(Machines& game, const ServerOptions& options = {}) {
    game.third = game.start();
    auto [a, b] = make_memory_pair();
    REQUIRE(game.server->net->host(std::move(a), options));
    REQUIRE(game.third->net->join(std::move(b)));
    REQUIRE(game.until([&] { return game.third->net->joined(); }));
    game.step(30);
}

// The guest's machine walks where its left stick says.
void give_legs(Node& node) {
    XRLocomotion& legs = node.world().add<XRLocomotion>(node.find("guest"));
    legs.move = XrMove::Smooth;
    legs.turn = XrTurn::None;
    legs.fade = 0;
}

void stick(Node& node, float forward) {
    node.call("xr.simulate",
              Json{{"hands", Json::object({{"left", Json::object({{"stick", Json::array({0, forward})}})}})}});
}

// How far apart what two machines have of one entity is.
float differ(Node& a, Node& b, const std::string& id) { return apart(a.where(id), b.where(id)); }
// And two entities of one machine.
float differ_of(Node& node, const std::string& a, const std::string& b) { return apart(node.where(a), node.where(b)); }

}  // namespace

TEST_CASE("net xr: a client with a headset walks and teleports, and the others see its rig, head and hands") {
    Pair game;
    Node& server = *game.server;
    Node& client = *game.client;
    give_legs(client);
    stick(client, 1);
    float last = 0;
    for (int i = 0; i < 60; ++i) {  // nothing of the server's takes it back on the way
        game.step();
        const float now = client.where("guest").z;
        CHECK(now <= last);
        last = now;
    }
    stick(client, 0);
    client.call("xr.simulate",
                Json::parse(R"({"position":[0.3,1.7,0],"hands":{"right":{"position":[0.4,1.3,-0.2]}}})"));
    game.step(30);
    REQUIRE(client.where("guest").z < -1.0f);
    CHECK(differ(client, server, "guest") < 0.02f);
    CHECK(differ(client, server, "guestHead") < 0.02f);
    CHECK(differ(client, server, "guestRight") < 0.02f);
    CHECK(differ(client, server, "guestLeft") < 0.02f);

    join_third(game);  // late: everything is where it is now
    Node& third = *game.third;
    for (const char* id : {"guest", "guestHead", "guestRight", "guestLeft"}) CHECK(differ(client, third, id) < 0.02f);

    XRLocomotion& legs = *client.world().get<XRLocomotion>(client.find("guest"));
    legs.teleportRequest = true;
    legs.teleportTo = {6, 0, -5};
    game.step(60);
    const Vec3 head = client.where("guestHead");
    CHECK(head.x == doctest::Approx(6).epsilon(0.01));
    CHECK(head.z == doctest::Approx(-5).epsilon(0.01));
    for (const char* id : {"guest", "guestHead", "guestRight"}) {
        CHECK(differ(client, server, id) < 0.02f);
        CHECK(differ(client, third, id) < 0.02f);
    }

    // And the server's own player, as the clients see it.
    server.move("right", {0.5f, 1.4f, -0.4f}, 5, 0);
    game.step(30);
    CHECK(differ(server, client, "hostRight") < 0.02f);
    CHECK(differ(server, third, "hostRight") < 0.02f);
    CHECK(differ(server, client, "hostHead") < 0.02f);
}

TEST_CASE("net xr: where the server puts a rig wins over what its player said before") {
    Pair game;
    Node& server = *game.server;
    Node& client = *game.client;
    server.world().get<Transform>(server.find("guest"))->position = {40, 0, 12};
    game.step(30);
    CHECK(apart(client.where("guest"), {40, 0, 12}) < 0.02f);
    CHECK(apart(server.where("guest"), {40, 0, 12}) < 0.02f);
    CHECK(differ(client, server, "guestRight") < 0.02f);

    give_legs(client);  // and it goes on from there
    stick(client, 1);
    game.step(30);
    stick(client, 0);
    game.step(30);
    CHECK(client.where("guest").x == doctest::Approx(40).epsilon(0.01));
    CHECK(client.where("guest").z < 11.5f);
    CHECK(differ(client, server, "guest") < 0.02f);

    // Carried by the server, a little every step: what the player said is always about where it was, but its hands go
    // on being heard.
    client.move("right", {0.5f, 1.4f, -0.4f}, 30, 0);
    for (int i = 0; i < 60; ++i) {
        server.world().get<Transform>(server.find("guest"))->position.x += 0.01f;
        game.step();
    }
    const Vec3 hand = server.where("guestRight") - server.where("guest");
    CHECK(apart(hand, {0.5f, 1.4f, -0.4f}) < 0.02f);
    game.step(30);
    CHECK(client.where("guest").x == doctest::Approx(40.6).epsilon(0.01));
    CHECK(differ(client, server, "guestRight") < 0.02f);
}

TEST_CASE("net xr: a pose the server cannot take is put back, unless the host sets no limit") {
    for (const bool limited : {true, false}) {
        CAPTURE(limited);
        ServerOptions options;
        if (!limited) options.rigMaxSpeed = options.rigMaxReach = 0;
        Pair game("{}", options);
        Node& server = *game.server;
        Node& client = *game.client;
        const Vec3 before = server.where("guestRight");
        // A hand thirty metres from its own origin.
        client.call("xr.simulate", Json::parse(R"({"hands":{"right":{"position":[0.2,1,-30]}}})"));
        game.step(30);
        CHECK(apart(server.where("guestRight"), before) ==
              (limited ? doctest::Approx(0).epsilon(0.01) : doctest::Approx(29.7).epsilon(0.01)));
        client.call("xr.simulate", Json::parse(R"({"hands":{"right":{"position":[0.2,1,-0.3]}}})"));
        game.step(30);
        CHECK(differ(client, server, "guestRight") < 0.02f);
        // A step of half a kilometre.
        client.world().get<Transform>(client.find("guest"))->position = {500, 0, 0};
        game.step(30);
        const Vec3 expected = limited ? Vec3{0, 0, 0} : Vec3{500, 0, 0};
        CHECK(apart(server.where("guest"), expected) < 0.02f);
        CHECK(apart(client.where("guest"), expected) < 0.02f);
    }
}

TEST_CASE("net xr: a rig a server spawns for each player, as the docs set it up") {
    Machines game(R"({})", false, false, R"(,{"id":"rules","components":{"Script":{"path":"rules.js"}}},
        {"id":"floor","components":{"Transform":{"position":[0,-0.5,0]},"Collider3D":{"size":[60,1,60]}}})");
    Node& server = *game.server;
    Node& client = *game.client;
    auto [a, b] = make_memory_pair();
    REQUIRE(server.net->host(std::move(a), {}));
    REQUIRE(client.net->join(std::move(b)));
    const auto spawned = [](Node& node) {
        for (const Entity e : node.world().entities_with<XROrigin>()) {
            const std::string id = node.world().id_of(e);
            if (id != "host" && id != "guest") return e;
        }
        return kNullEntity;
    };
    REQUIRE(game.until([&] { return spawned(client) != kNullEntity && client.net->joined(); }));
    client.call("xr.simulate", Json::parse(R"({"hands":{"right":{"position":[0.3,1.2,-0.4]}}})"));
    stick(client, 1);
    game.step(60);
    stick(client, 0);
    game.step(30);
    const auto hand = [&](Node& node) {
        const Entity origin = spawned(node);
        for (const Entity child : node.world().children(origin))
            if (const XRTracked* t = node.world().get<XRTracked>(child); t && t->track == XrTrack::RightHand)
                return node.world().world_position(child) - node.world().world_position(origin);
        return Vec3{};
    };
    const Vec3 origin = client.world().world_position(spawned(client));
    CHECK(origin.x == doctest::Approx(3).epsilon(0.01));
    const Vec3 there = server.world().world_position(spawned(server));
    CHECK(origin.z < -0.5f);
    CHECK(apart(there, origin) < 0.02f);
    CHECK(apart(hand(server), {0.3f, 1.2f, -0.4f}) < 0.02f);
}

TEST_CASE("net xr: a hand with a Networked of its own stays with its rig's player") {
    Pair game("{}", {}, false, false, "", true);
    Node& server = *game.server;
    Node& client = *game.client;
    client.move("right", {0.6f, 1.5f, -0.5f}, 5, 0);
    game.step(30);
    CHECK(apart(client.where("guestRight"), {0.6f, 1.5f, -0.5f}) < 0.02f);
    CHECK(differ(client, server, "guestRight") < 0.02f);
    client.move("right", kAtBall, 5, 1);  // and it takes things
    game.step(30);
    CHECK(client.held("guestRight") == client.find("ball"));
    CHECK(server.owner("ball") == game.peer());
}

TEST_CASE("net xr: a headset taken off is seen by the others, and can be put on again") {
    Pair game("{}", {}, false, false, "", false);
    Node& server = *game.server;
    Node& client = *game.client;
    client.call("xr.simulate", Json::parse(R"({"state":"quit"})"));
    game.step(30);
    CHECK_FALSE(std::as_const(server.world()).get<XRTracked>(server.find("guestRight"))->placed);
    server.world().get<Transform>(server.find("guest"))->position = {3, 0, 0};  // the server's to move meanwhile
    game.step(30);
    CHECK(apart(client.where("guest"), {3, 0, 0}) < 0.02f);
    Pair::put_on_headset(client);
    game.step(30);
    CHECK(std::as_const(server.world()).get<XRTracked>(server.find("guestRight"))->placed);
    CHECK(apart(client.where("guest"), {3, 0, 0}) < 0.02f);
    CHECK(differ(client, server, "guestRight") < 0.02f);
}

TEST_CASE("net xr: asking where its rig is, or being refused, gives a client no more metres") {
    Pair game;
    Node& server = *game.server;
    Node& client = *game.client;
    const std::uint32_t netId = silence_rig(game);
    std::uint64_t epoch = 1, seq = 100'000;
    float walked = 0;
    for (int round = 0; round < 80; ++round) {
        const Vec3 before = server.where("guest");
        send_rig(client, 0, ++seq, netId, before);  // "where am I?"
        send_rig(client, epoch, ++seq, netId, before + Vec3{29, 0, 0});
        game.step(4);
        const float moved = apart(server.where("guest"), before);
        walked += moved;
        if (moved == 0) ++epoch;  // refused, and placed again: the next number
    }
    // 80 rounds are 5.3 seconds: what was saved up (30 m) and 20 m/s since.
    CHECK(walked > 25);
    CHECK(walked < 30 + 20 * 5.5f);
}

TEST_CASE("net xr: what a client says of its rig beyond a few times its rate is dropped and counted") {
    Pair game;
    Node& server = *game.server;
    Node& client = *game.client;
    const std::uint32_t netId = silence_rig(game);
    const auto refused = [&] { return match_info(server)["peers"][0].value("refusedCalls", 0); };
    CHECK(refused() == 0);
    const Vec3 rig = server.where("guest");
    for (std::uint64_t i = 1; i <= 1000; ++i) send_rig(client, 0, 100'000 + i, netId, rig);
    game.step(2);
    const int dropped = refused();
    CHECK(dropped >= 900);
    CHECK(dropped < 1000);  // a second's worth passes
    game.step(120);
    Pair::put_on_headset(client);
    client.move("right", {0.3f, 1.2f, -0.4f}, 1, 0);
    game.step(30);
    CHECK(differ(client, server, "guestRight") < 0.02f);
    CHECK(refused() == dropped);
}

TEST_CASE("net xr: a rig the game moves while its headset is off is heard from there when it is back on") {
    Pair game;
    Node& server = *game.server;
    Node& client = *game.client;
    silence_rig(game);
    server.world().get<Transform>(server.find("guest"))->position = {100, 0, 0};
    game.step(30);
    Pair::put_on_headset(client);
    game.step(30);
    CHECK(apart(client.where("guest"), {100, 0, 0}) < 0.02f);
    // Its own game moves it from there, and its hand.
    client.world().get<Transform>(client.find("guest"))->position.x += 2;
    client.move("right", {0.3f, 1.2f, -0.4f}, 1, 0);
    game.step(30);
    CHECK(apart(server.where("guest"), {102, 0, 0}) < 0.02f);
    CHECK(apart(client.where("guest"), {102, 0, 0}) < 0.02f);
    CHECK(differ(client, server, "guestRight") < 0.02f);
}

TEST_CASE("net xr: what a client puts on its own belt goes with it, without waiting for the server") {
    Pair game;
    Node& server = *game.server;
    Node& client = *game.client;
    const auto belt_of = [](Node& node) {
        World& world = node.world();
        const Entity belt = world.create("belt", "belt");
        world.set_parent(belt, node.find("guest"));
        world.get<Transform>(belt)->position = {0.2f, 1.0f, 0.3f};
        XRSocket& socket = world.add<XRSocket>(belt);
        socket.radius = 0.15f;
        socket.snapTime = 0;
    };
    belt_of(server);
    belt_of(client);
    const auto worn = [](Node& node) { return std::as_const(node.world()).get<XRSocket>(node.find("belt"))->holds; };

    client.move("right", kAtBall, 2, 1);
    REQUIRE(game.until([&] { return server.owner("ball") == game.peer(); }, 60));
    client.move("right", {0.2f, 1.0f, 0.3f}, 20, 1);
    game.step(30);
    client.move("right", {0.2f, 1.0f, 0.3f}, 1, 0);
    game.step(5);
    client.move("right", kAside, 10, 0);
    REQUIRE(game.until([&] { return server.owner("ball") == 0; }, 300));  // lying still: the server's again
    game.step(30);
    REQUIRE(worn(client) == client.find("ball"));
    CHECK(worn(server) == server.find("ball"));

    // The player walks: the belt on its own machine never trails, whatever the server's copy says of the thing.
    give_legs(client);
    stick(client, 1);
    for (int i = 0; i < 90; ++i) {
        game.step();
        CAPTURE(i);
        REQUIRE(worn(client) == client.find("ball"));
        REQUIRE(differ_of(client, "ball", "belt") < 0.001f);
    }
    stick(client, 0);
    game.step(60);
    CHECK(client.where("guest").z != doctest::Approx(0));
    CHECK(differ(client, server, "ball") < 0.05f);

    // The server's game takes it off and puts it elsewhere: the player's own belt does not keep it from being seen there.
    server.world().get<XRSocket>(server.find("belt"))->enabled = false;
    server.world().get<Transform>(server.find("ball"))->position = {8, 1, 0};
    game.step(90);
    CHECK(worn(client) == kNullEntity);
    CHECK(apart(client.where("ball"), {8, 1, 0}) < 0.1f);
}

TEST_CASE("net xr: a rig on something that moves is told from there, and nothing of the ride counts against it") {
    // The rig sits under a part of the lift that has no Networked of its own.
    Pair game("{}", {}, false, false,
              R"(,{"id":"lift","components":{"Transform":{},
                  "Networked":{"fields":["Transform.position"],"relevance":"always"}},
                  "children":[{"id":"seat","components":{"Transform":{"position":[0,1,0]}}}]})");
    Node& server = *game.server;
    Node& client = *game.client;
    server.world().set_parent(server.find("guest"), server.find("seat"), true);
    game.step(30);
    REQUIRE(client.world().parent(client.find("guest")) == client.find("seat"));
    const auto on_it = [](Node& node) {
        return std::as_const(node.world()).get<Transform>(node.find("guest"))->position;
    };
    CHECK(apart(on_it(client), {0, -1, 0}) < 0.02f);
    // 30 m/s: more than rigMaxSpeed, and the client is shown it a while late.
    const auto ride = [&](int frames) {
        for (int i = 0; i < frames; ++i) {
            server.world().get<Transform>(server.find("lift"))->position.x += 0.5f;
            game.step();
        }
    };
    give_legs(client);
    ride(120);
    stick(client, 1);
    ride(60);
    stick(client, 0);
    ride(120);
    CHECK(apart(on_it(client), {0, -1, 0}) > 0.5f);  // it walked
    CHECK(apart(on_it(server), on_it(client)) < 0.02f);

    // Put under nothing by its own game only: what it says is not taken until the two agree again.
    const Vec3 kept = on_it(server);
    client.world().set_parent(client.find("guest"), kNullEntity, true);
    client.world().get<Transform>(client.find("guest"))->position.z += 2;
    ride(30);
    CHECK(apart(on_it(server), kept) < 0.02f);
    // Nor does it take where the server puts it on the seat for a place in the world.
    server.world().get<Transform>(server.find("guest"))->position.y = 5;
    const Vec3 stays = client.where("guest");
    ride(30);
    CHECK(apart(client.where("guest"), stays) < 0.02f);
    server.world().get<Transform>(server.find("guest"))->position = kept;
    // The headset comes off meanwhile: the server hears of it all the same.
    REQUIRE(std::as_const(server.world()).get<XRTracked>(server.find("guestRight"))->placed);
    client.call("xr.simulate", Json::parse(R"({"state":"quit"})"));
    ride(30);
    CHECK_FALSE(std::as_const(server.world()).get<XRTracked>(server.find("guestRight"))->placed);
    Pair::put_on_headset(client);
    client.world().set_parent(client.find("guest"), client.find("seat"), false);
    ride(30);
    CHECK(apart(on_it(client), kept) < 0.02f);
    client.world().get<Transform>(client.find("guest"))->position = kept + Vec3{1, 0, 0};
    ride(30);
    CHECK(apart(on_it(server), kept + Vec3{1, 0, 0}) < 0.02f);
}

TEST_CASE("net xr: a shift of the server's floating origin does not put a rig back") {
    Pair game;
    Node& server = *game.server;
    Node& client = *game.client;
    // The player has gone two metres that the server has not heard of when its world is shifted.
    client.world().get<Transform>(client.find("guest"))->position.x += 2;
    server.world().rebase({512, 0, 0});
    game.step(30);
    CHECK(client.where("guest").x == doctest::Approx(2).epsilon(0.01));
    CHECK(server.world().absolute_position(server.find("guest")).x == doctest::Approx(2).epsilon(0.01));
    // And what the server's game moves after it is still a placement.
    server.world().get<Transform>(server.find("guest"))->position.z += 3;
    game.step(30);
    CHECK(client.where("guest").z == doctest::Approx(3).epsilon(0.01));
}
