// The device's side of the link against a computer played by the test over the in-memory WebSocket client: the
// handshake, what the device sends, what it applies to a running engine, and what it refuses.
#include <doctest.h>

#include <chrono>
#include <filesystem>
#include <fstream>
#include <thread>

#include "fa/core/fs.h"
#include "fa/core/fs_overlay.h"
#include "fa/core/hash.h"
#include "fa/core/log.h"
#include "fa/live/device.h"
#include "fa/live/protocol.h"
#include "fa/platform/websocket.h"
#include "fa/runtime/engine.h"
#include "fa/scene/components.h"
#include "fa/scene/world.h"
#include "fa/script/script.h"

using namespace fa;
using namespace fa::live;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"JSON({ "format": "factoria.project/1", "name": "Live", "id": "com.example.live",
  "mainScene": "scenes/main.scene.json", "display": { "width": 320, "height": 180 } })JSON";
const char* kScene = R"JSON({ "format": "factoria.scene/1", "entities": [
  { "id": "cam", "components": { "Camera": {} } },
  { "id": "walker", "components": { "Script": { "path": "scripts/walk.js" } } } ] })JSON";

std::string walk(int step) {
    return "import { Behaviour } from \"factoria\";\n"
           "export default class Walk extends Behaviour {\n"
           "  onFixedUpdate() { this.entity.position = [this.entity.position.x + " +
           std::to_string(step) +
           ", 0, 0]; }\n"
           "}\n";
}

struct Game {
    stdfs::path dir;
    Engine engine;
    std::shared_ptr<MemoryWebSocketClient> net = std::make_shared<MemoryWebSocketClient>();
    Pairing pairing;
    std::unique_ptr<DeviceLink> link;

    // The computer's side of the current connection.
    std::unique_ptr<Handshake> handshake;
    Channel channel;
    std::size_t read = 0;  // messages of the device taken

    // `hold`: as the development player, which copies the project's files before the game loads them. `silence` and
    // `step` are DeviceOptions::silenceSeconds and silenceStepSeconds; `kept` and `code` its keptBytes and codeBytes.
    explicit Game(bool hold = false, double silence = 60.0, double step = 1.0, std::uint64_t kept = kMaxTotalBytes,
                  std::uint64_t code = kReservedCodeBytes) {
        dir = fs::make_temp_dir("fa_live_device").value();
        put("factoria.json", kProject);
        put("scenes/main.scene.json", kScene);
        put("scripts/walk.js", walk(1));
        EngineConfig c;
        c.projectDir = fs::path_to_utf8(dir);
        c.headless = true;
        c.hotReload = false;
        pairing.project = "Live";
        pairing.urls = {"ws://127.0.0.1:1/live"};
        pairing.token.fill(5);
        DeviceOptions options;
        options.pairing = [this]() -> Result<Pairing> { return pairing; };
        options.name = "test device";
        options.platform = "test";
        options.client = net;
        options.silenceSeconds = silence;
        options.silenceStepSeconds = step;
        options.keptBytes = kept;
        options.codeBytes = code;
        link = std::make_unique<DeviceLink>(std::move(options));
        if (hold) {
            fs::set_project_root(fs::path_from_utf8(c.projectDir));
            link->hold_files();
        }
        std::string error;
        REQUIRE_MESSAGE(engine.init(c, nullptr, &error), error);
    }
    ~Game() {
        link.reset();
        engine.shutdown();
        fs::overlay_clear();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void put(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    void frames(int n) {
        for (int i = 0; i < n; ++i) {
            link->pump(engine);
            engine.frame(1.0 / 60.0);
        }
    }
    MemoryWebSocketClient::Peer& peer() {
        REQUIRE(net->peer_count() > 0);
        return *net->peer(net->peer_count() - 1);
    }
    // Dial, handshake, welcome: leaves the device's "have" as the next message to read.
    void connect(const Token& hostToken) {
        frames(2);
        handshake = std::make_unique<Handshake>(Role::Host, hostToken, Nonce{9});
        read = 0;
        REQUIRE(peer().received.size() == 1);
        const Result<std::string> challenge = handshake->receive(peer().received[read++].data);
        REQUIRE(challenge.ok());
        peer().send_text(challenge.value());
        frames(1);
    }
    void welcome() {
        REQUIRE(peer().received.size() == 2);
        REQUIRE(handshake->receive(peer().received[read++].data).ok());
        channel = handshake->channel();
        send(Json::object({{"type", "welcome"}}));
        frames(1);
    }
    void send(const Json& json, const std::string& body = {}) {
        const auto frame = channel.seal(json, {reinterpret_cast<const std::uint8_t*>(body.data()), body.size()});
        peer().send_binary(std::string(frame.begin(), frame.end()));
    }
    // The next message of `type` from the device; other kinds (log lines) are passed over.
    Message next(const std::string& type) {
        while (read < peer().received.size()) {
            const std::string& data = peer().received[read++].data;
            auto m = channel.open({reinterpret_cast<const std::uint8_t*>(data.data()), data.size()});
            REQUIRE(m.ok());
            if (m->json["type"] == type) return m.value();
        }
        FAIL("the device sent no '" << type << "'");
        return {};
    }
    float walker_x() { return engine.world().get<Transform>(engine.world().find_by_id("walker"))->position.x; }
};

}  // namespace

TEST_CASE("live device: a script and a scene patch reach the running game, which keeps its state") {
    Game g;
    g.connect(g.pairing.token);
    g.welcome();
    CHECK(g.link->linked());

    const Message have = g.next("have");
    CHECK(have.json["scene"] == "scenes/main.scene.json");
    CHECK(have.json["files"]["scripts/walk.js"] == sha256_hex(walk(1)));
    CHECK_FALSE(have.json["files"].contains("factoria.json"));

    g.frames(10);
    const float before = g.walker_x();
    REQUIRE(before > 5);

    g.send(Json::object({{"type", "want"}, {"path", "scripts/walk.js"}}));
    g.frames(1);
    const Message content = g.next("content");
    CHECK(std::string(content.body.begin(), content.body.end()) == walk(1));

    g.send(Json::object({{"type", "file"}, {"path", "scripts/walk.js"}}), walk(100));
    g.frames(1);
    g.next("ack");
    const float held = g.walker_x();
    CHECK(held < before + 3);  // nothing changes until "apply"
    g.send(Json::parse(R"({"type": "apply", "seq": 7, "scenes": [{"path": "scenes/main.scene.json", "mode": "patch",
        "patch": {"spawn": [{"entity": {"id": "crate", "components": {"Sprite": {}}}}]}}]})"));
    g.frames(1);
    const Message result = g.next("result");
    CHECK(result.json["seq"] == 7);
    CHECK(result.json["scene"] == "patched");
    CHECK(result.json["files"] == 1);
    CHECK(g.engine.world().find_by_id("crate") != kNullEntity);
    g.frames(3);
    CHECK(g.walker_x() > held + 150);  // the new script, from where the old one left it
    CHECK(fs::read_text("scripts/walk.js").value() == walk(100));

    // A script that does not compile comes back with its file and line, and the game goes on.
    g.send(
        Json::object({{"type", "file"}, {"path", "scripts/walk.js"}}),
        "import { Behaviour } from \"factoria\";\nexport default class Walk extends Behaviour {\n  onUpdate( {}\n}\n");
    g.send(Json::object({{"type", "apply"}, {"seq", 8}}));
    g.frames(3);
    const Message error = g.next("scriptError");
    CHECK(error.json["file"] == "scripts/walk.js");
    CHECK(error.json["line"] == 4);  // where the parser gives up: the brace after the unclosed list
    CHECK(g.link->linked());

    // A scene load forgets the errors; the one the new load raises is reported too, though there are no more than before.
    g.send(Json::parse(R"({"type": "apply", "seq": 10,
        "scenes": [{"path": "scenes/main.scene.json", "mode": "reload"}]})"));
    g.frames(3);
    CHECK(g.next("scriptError").json["file"] == "scripts/walk.js");

    // A full reload puts the scene back as its file says.
    g.send(Json::object({{"type", "file"}, {"path", "scripts/walk.js"}}), walk(1));
    g.send(Json::parse(R"({"type": "apply", "seq": 9,
        "scenes": [{"path": "scenes/main.scene.json", "mode": "reload"}]})"));
    g.frames(1);
    CHECK(g.walker_x() < 5);
    CHECK(g.engine.world().find_by_id("crate") == kNullEntity);
}

TEST_CASE("live device: nothing is taken from a computer that has not proved itself") {
    const auto lines = [](const Game&) { return fs::overlay_files().size(); };
    {
        Game g;
        Token wrong = g.pairing.token;
        wrong[0] ^= 1;
        g.connect(wrong);
        CHECK_FALSE(g.link->linked());
        CHECK(g.peer().received.size() == 1);  // no proof for the impostor
        CHECK(g.peer().closed);
    }
    {
        // A message instead of the challenge.
        Game g;
        g.frames(2);
        g.peer().send_binary("apply");
        g.frames(1);
        CHECK(g.peer().closed);
        CHECK(lines(g) == 0);
    }
    {
        // After the handshake: a replayed message, and a path that never travels.
        Game g;
        g.connect(g.pairing.token);
        g.welcome();
        const auto frame = g.channel.seal(Json::object({{"type", "apply"}, {"seq", 1}}));
        g.peer().send_binary(std::string(frame.begin(), frame.end()));
        g.peer().send_binary(std::string(frame.begin(), frame.end()));
        g.frames(1);
        CHECK(g.peer().closed);

        // It dials again, after a wait, and the new connection has keys of its own.
        const auto until = std::chrono::steady_clock::now() + std::chrono::seconds(20);
        while (g.net->peer_count() < 2 && std::chrono::steady_clock::now() < until) {
            g.frames(1);
            std::this_thread::sleep_for(std::chrono::milliseconds(5));
        }
        REQUIRE(g.net->peer_count() == 2);
        g.connect(g.pairing.token);
        g.welcome();
        g.send(Json::object({{"type", "file"}, {"path", "../outside.js"}}), "x");
        g.frames(1);
        CHECK(g.peer().closed);
        CHECK(lines(g) == 0);
    }
}

TEST_CASE("live device: it says it has what the game loaded, not what the disk holds when the computer links") {
    Game g(true);
    // The computer's folder is the game's own, and it changed after the game started, before the script was first run.
    g.put("scripts/walk.js", walk(5));
    g.put("scripts/late.js", "export default 1;\n");
    g.frames(10);
    CHECK(g.walker_x() < 15);  // the version the game started with

    g.connect(g.pairing.token);
    g.welcome();
    const Message have = g.next("have");
    CHECK(have.json["files"]["scripts/walk.js"] == sha256_hex(walk(1)));
    CHECK(have.json["files"]["scenes/main.scene.json"] == sha256_hex(std::string(kScene)));
    CHECK_FALSE(have.json["files"].contains("scripts/late.js"));  // not the game's yet: the computer sends it
    g.send(Json::object({{"type", "want"}, {"path", "scripts/walk.js"}}));
    g.frames(1);
    const Message content = g.next("content");
    CHECK(std::string(content.body.begin(), content.body.end()) == walk(1));
}

TEST_CASE("live device: a message still on its way is not silence") {
    Game g(false, 0.2, 0.05);
    g.connect(g.pairing.token);
    g.welcome();
    // Half a second of pumps, each with some bytes and no whole message.
    for (int i = 0; i < 25; ++i) {
        g.peer().trickle(100);
        std::this_thread::sleep_for(std::chrono::milliseconds(20));
        g.frames(1);
    }
    CHECK(g.link->linked());
    CHECK(g.net->peer_count() == 1);
}

TEST_CASE("live device: a computer that stops talking is dropped and dialled again; a long stall is not silence") {
    Game g(false, 0.2, 0.05);
    g.connect(g.pairing.token);
    g.welcome();
    // Half a second between two pumps (a load, a debugger stop) counts as one step.
    std::this_thread::sleep_for(std::chrono::milliseconds(500));
    g.frames(1);
    CHECK(g.link->linked());
    for (int i = 0; i < 20; ++i) {
        g.send(Json::object({{"type", "ping"}}));
        std::this_thread::sleep_for(std::chrono::milliseconds(20));
        g.frames(1);
    }
    CHECK(g.link->linked());

    const auto until = std::chrono::steady_clock::now() + std::chrono::seconds(30);
    while (g.net->peer_count() < 2 && std::chrono::steady_clock::now() < until) {
        g.frames(1);
        std::this_thread::sleep_for(std::chrono::milliseconds(20));
    }
    CHECK(g.net->peer(0)->closed);
    CHECK(g.net->peer_count() == 2);
    CHECK_FALSE(g.link->linked());
}

TEST_CASE("live device: it runs only the commands of its own list, whatever the computer asks") {
    Game g;
    g.connect(g.pairing.token);
    g.welcome();
    int id = 0;
    const auto refused = [&](const std::string& name, const Json& args) {
        g.send(Json::object({{"type", "command"}, {"id", ++id}, {"name", name}, {"args", args}}));
        g.frames(1);
        const Message r = g.next("commandResult");
        CHECK(r.json["id"] == id);
        CHECK(r.json["ok"] == false);
        return r.json["error"].value("code", std::string());
    };
    CHECK(refused("fs.write", Json::object({{"path", "scripts/walk.js"}, {"content", ""}})) == "not_allowed");
    CHECK(refused("project.live", Json::object()) == "not_allowed");
    CHECK(refused("scene.save", Json::object()) == "not_allowed");
    CHECK(refused("game.screenshot", Json::object({{"path", "a.png"}})) == "not_allowed");
    CHECK(refused("game.screenshot", Json::object({{"keep", "a"}})) == "not_allowed");
    CHECK(refused("game.state", Json::array()) == "not_allowed");
    CHECK(fs::read_text("scripts/walk.js").value() == walk(1));

    g.send(Json::object(
        {{"type", "command"}, {"id", 99}, {"name", "script.eval"}, {"args", Json::object({{"code", "40 + 2"}})}}));
    g.frames(1);
    CHECK(g.next("commandStarted").json["id"] == 99);
    const Message answer = g.next("commandResult");
    CHECK(answer.json["ok"] == true);
    CHECK(answer.json.dump().find("42") != std::string::npos);
}

TEST_CASE("live device: assets leave room for scripts, a replaced file counts once and one too many is only refused") {
    Game g(false, 60.0, 1.0, 64u << 10, 16u << 10);  // assets may take 48 KB of the 64
    g.connect(g.pairing.token);
    g.welcome();
    g.next("have");
    int seq = 0;
    const auto apply = [&g, &seq](const std::vector<std::pair<std::string, std::string>>& files) {
        for (const auto& [path, body] : files) g.send(Json::object({{"type", "file"}, {"path", path}}), body);
        g.send(Json::object({{"type", "apply"}, {"seq", ++seq}, {"scenes", Json::array()}}));
        g.frames(2);
        return g.next("result").json;
    };

    Json result = apply({{"assets/a.bin", std::string(40u << 10, 'a')}, {"assets/b.bin", std::string(10u << 10, 'b')}});
    REQUIRE(result["errors"].size() == 1);
    CHECK(result["errors"][0]["path"] == "assets/b.bin");
    CHECK(result["files"] == 1);

    // The new copy takes the old one's place (40 + 46 KB would not fit), and the script has the reserved room.
    result = apply({{"assets/a.bin", std::string(46u << 10, 'c')}, {"scripts/walk.js", walk(2)}});
    CHECK(result["errors"].empty());
    CHECK(result["files"] == 2);

    // A script that does not fit keeps the one the device had; the rest of the batch and the link go on.
    result = apply({{"scripts/big.js", "//" + std::string(30u << 10, 'x')}, {"scripts/walk.js", walk(3)}});
    REQUIRE(result["errors"].size() == 1);
    CHECK(result["errors"][0]["path"] == "scripts/big.js");
    CHECK(result["files"] == 1);
    CHECK(g.link->linked());
    CHECK(fs::read_text("scripts/walk.js").value_or("") == walk(3));
    CHECK_FALSE(fs::exists("scripts/big.js"));
}
