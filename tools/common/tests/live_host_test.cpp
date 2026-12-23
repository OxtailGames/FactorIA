// project.live's server: what it refuses, the token and the port it keeps, and a device (fa::live::DeviceLink on a
// headless engine in this process) that receives edits. Loopback only, ports the system picks, waits on a state.
#include <doctest.h>

#include <chrono>
#include <filesystem>
#include <functional>
#include <future>
#include <mutex>
#include <string>
#include <thread>
#include <vector>

#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/fs_overlay.h"
#include "fa/core/image.h"
#include "fa/core/log.h"
#include "fa/live/device.h"
#include "fa/live/pairing.h"
#include "fa/live/protocol.h"
#include "fa/platform/websocket.h"
#include "fa/runtime/engine.h"
#include "fa/scene/components.h"
#include "fa/scene/world.h"
#include "fa/tooling/live_host.h"
#include "fa/tooling/net.h"
#include "fa/tooling/tooling.h"
#include "live_test_helpers.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;
using namespace fa::live_test;

namespace {

const char* kProject = R"JSON({ "format": "factoria.project/1", "name": "Live", "id": "com.example.live",
  "mainScene": "scenes/main.scene.json", "display": { "width": 320, "height": 180 } })JSON";

std::string scene_with(const std::string& more) {
    return R"JSON({ "format": "factoria.scene/1", "entities": [
  { "id": "cam", "components": { "Camera": {} } },
  { "id": "walker", "components": { "Script": { "path": "scripts/walk.js" } } })JSON" +
           more + " ] }";
}

std::string walk(int step) {
    return "import { Behaviour } from \"factoria\";\n"
           "export default class Walk extends Behaviour {\n"
           "  onFixedUpdate() { this.entity.position = [this.entity.position.x + " +
           std::to_string(step) +
           ", 0, 0]; }\n"
           "}\n";
}

void make_project(const stdfs::path& dir) {
    testing::write_all(dir / "factoria.json", kProject);
    testing::write_all(dir / "scenes" / "main.scene.json", scene_with(""));
    testing::write_all(dir / "scripts" / "walk.js", walk(1));
}

// Every log line while it lives.
struct Lines {
    std::mutex mutex;
    std::string text;
    int sink = 0;
    Lines() {
        sink = add_log_sink([this](const LogEntry& e) {
            std::lock_guard<std::mutex> lock(mutex);
            text += e.category + " " + e.message + "\n";
        });
    }
    ~Lines() { remove_log_sink(sink); }
    bool has(const std::string& part) {
        std::lock_guard<std::mutex> lock(mutex);
        return text.find(part) != std::string::npos;
    }
};

// Sends an HTTP upgrade and returns the status line of the answer ("" when the server only closes).
std::string upgrade(int port, const std::string& path, const std::string& host, const std::string& extra = "") {
    const net::Socket s = net::connect_loopback(static_cast<std::uint16_t>(port));
    if (s == net::kNoSocket) return "no connection";
    net::set_io_timeouts(s, 30000, 30000);
    net::send_all(s, "GET " + path + " HTTP/1.1\r\nHost: " + host +
                         "\r\nUpgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Version: 13\r\n"
                         "Sec-WebSocket-Key: dGhlIHNhbXBsZSBub25jZQ==\r\nSec-WebSocket-Protocol: fa-live.1\r\n" +
                         extra + "\r\n");
    std::string answer;
    char buffer[1024];
    while (answer.find("\r\n") == std::string::npos) {
        const std::ptrdiff_t n = net::recv_some(s, buffer, sizeof buffer);
        if (n <= 0) break;
        answer.append(buffer, static_cast<std::size_t>(n));
    }
    net::close_socket(s);
    return answer.substr(0, answer.find("\r\n"));
}

// A device played by the test: it proves the token, then says and reads what the test wants.
struct Puppet {
    std::unique_ptr<WebSocketClient> client = make_system_websocket_client();
    std::unique_ptr<WebSocket> socket;
    std::optional<live::Handshake> handshake;
    live::Channel channel;
    std::vector<live::Message> inbox;
    std::size_t read = 0;
    int pings = 0;

    explicit Puppet(const stdfs::path& pairingFile) {
        const Result<live::Pairing> pairing = live::read_pairing_file(pairingFile);
        REQUIRE(pairing.ok());
        handshake.emplace(live::Role::Device, pairing->token, live::Nonce{7});
        WebSocketRequest request;
        request.url = pairing->urls.back();
        request.subprotocols = {std::string(live::kSubprotocol)};
        request.maxMessageBytes = live::kMaxMessageBytes;
        auto connected = client->connect(std::move(request));
        REQUIRE(connected.ok());
        socket = std::move(connected.value());
    }
    void poll() {
        std::vector<WebSocketEvent> events;
        socket->poll(events);
        for (const WebSocketEvent& event : events) {
            if (event.type == WebSocketEvent::Type::Open) REQUIRE(socket->send_text(handshake->hello()).ok());
            if (event.type == WebSocketEvent::Type::Text) {
                const Result<std::string> proof = handshake->receive(event.data);
                REQUIRE(proof.ok());
                REQUIRE(socket->send_text(proof.value()).ok());
                channel = handshake->channel();
            }
            if (event.type == WebSocketEvent::Type::Binary) {
                auto m = channel.open({reinterpret_cast<const std::uint8_t*>(event.data.data()), event.data.size()});
                REQUIRE(m.ok());
                if (m->json["type"] == "ping")
                    ++pings;
                else
                    inbox.push_back(std::move(m.value()));
            }
        }
    }
    void send(const Json& json, const std::string& body = {}) {
        const auto frame = channel.seal(json, {reinterpret_cast<const std::uint8_t*>(body.data()), body.size()});
        REQUIRE(socket->send_binary(frame.data(), frame.size()).ok());
    }
    // The next message that is not a ping.
    live::Message next() {
        REQUIRE(wait_for([&] { return read < inbox.size(); }, [&] { poll(); }));
        return inbox[read++];
    }
};

}  // namespace

TEST_CASE("live host: what it refuses, and the token and port it keeps") {
    testing::TempDir tmp;
    const stdfs::path dir = tmp.path / "proj";
    make_project(dir);
    Lines lines;
    LiveHost host;
    REQUIRE_FALSE(host.running());
    CHECK(host.status()["running"] == false);
    const Result<void> started = host.start(options_for(dir));
    REQUIRE_MESSAGE(started.ok(), (started.ok() ? "" : started.error().to_string()));
    const Json status = host.status();
    const int port = status["port"].get<int>();
    const std::string at = "127.0.0.1:" + std::to_string(port);
    CHECK(status["urls"] == Json::array({"ws://" + at + "/live"}));

    const stdfs::path file = fs::path_from_utf8(status["pairingFile"].get<std::string>());
    const Result<live::Pairing> first = live::read_pairing_file(file);
    REQUIRE(first.ok());
    const std::string token = live::pairing_json(*first)["token"].get<std::string>();
    CHECK(status.dump().find(token) == std::string::npos);

    CHECK(upgrade(port, "/live", at).find("101") != std::string::npos);
    CHECK(upgrade(port, "/live", "localhost:" + std::to_string(port)).find("101") != std::string::npos);
    CHECK(upgrade(port, "/live", at, "Origin: http://" + at + "\r\n").find("403") != std::string::npos);
    CHECK(upgrade(port, "/live", "evil.example:" + std::to_string(port)).find("403") != std::string::npos);
    CHECK(upgrade(port, "/other", at).find("404") != std::string::npos);

    // A device with another token is refused and never listed.
    live::Pairing wrong = *first;
    wrong.token[0] ^= 1;
    const stdfs::path wrongFile = tmp.path / "wrong.json";
    testing::write_all(wrongFile, live::pairing_json(wrong).dump());
    const stdfs::path copy = tmp.path / "device";
    make_project(copy);
    {
        Device device(copy, wrongFile);
        // The computer proves itself first, so it is the device that sees the other token.
        CHECK(wait_for([&] { return lines.has("No link to the computer yet"); }, [&] { device.tick(); }));
        CHECK_FALSE(device.link->linked());
        CHECK(host.status()["devices"].empty());
    }

    host.stop();
    CHECK_FALSE(host.running());
    REQUIRE(host.start(options_for(dir)).ok());
    CHECK(host.status()["port"] == port);
    const Result<live::Pairing> second = live::read_pairing_file(file);
    REQUIRE(second.ok());
    CHECK(second->token == first->token);
    CHECK_FALSE(lines.has(token));
}

TEST_CASE("live host: scripts, scenes and script errors, and the running game keeps what it moved") {
    testing::TempDir tmp;
    const stdfs::path dir = tmp.path / "proj", copy = tmp.path / "device";
    make_project(dir);
    make_project(copy);
    Lines lines;
    LiveHost host;
    REQUIRE(host.start(options_for(dir)).ok());
    Device device(copy, fs::path_from_utf8(host.status()["pairingFile"].get<std::string>()));
    auto tick = [&] { device.tick(); };
    REQUIRE(wait_for([&] { return applied(host) == 0 && device.walker_x() > 5; }, tick));
    CHECK(device_of(host)["name"] == "test device");
    CHECK(device_of(host)["scene"] == "scenes/main.scene.json");

    // A script: the behaviour is made again, the entity stays where it was.
    const float before = device.walker_x();
    testing::write_all(dir / "scripts" / "walk.js", walk(1000));
    REQUIRE(wait_for([&] { return applied(host) == 1; }, tick));
    const float after = device.walker_x();
    CHECK(after >= before);
    device.tick();
    device.tick();
    CHECK(device.walker_x() >= after + 1000);

    // A scene: the new entity arrives, the walker is not put back at the start.
    const float walked = device.walker_x();
    testing::write_all(dir / "scenes" / "main.scene.json",
                       scene_with(R"(, {"id": "flag", "components": {"Transform": {"position": [3, 4, 0]}}})"));
    REQUIRE(wait_for([&] { return applied(host) == 2; }, tick));
    CHECK(device_of(host)["lastResult"]["scene"] == "patched");
    CHECK(device_of(host)["lastResult"]["entities"]["spawned"] == 1);
    CHECK(device.walker_x() >= walked);
    CHECK(device.engine.world().find_by_id("flag") != kNullEntity);

    // What a patch cannot say: loaded again, and the result says why.
    testing::write_all(dir / "scenes" / "main.scene.json", scene_with(R"(, {"name": "nameless", "components": {}})"));
    REQUIRE(wait_for([&] { return applied(host) == 3; }, tick));
    CHECK(device_of(host)["lastResult"]["scene"] == "reloaded");
    CHECK(device_of(host)["lastResult"]["reason"].get<std::string>().find("\"id\"") != std::string::npos);

    // A scene that does not load is not sent.
    testing::write_all(dir / "scenes" / "main.scene.json", "{ broken");
    REQUIRE(wait_for([&] { return !host.status()["problems"].empty(); }, tick));
    CHECK(host.status()["problems"][0].get<std::string>().find("scenes/main.scene.json") != std::string::npos);

    // An asset the device cannot read is not taken, and the problem names it.
    testing::write_all(dir / "textures" / "new.png", "not really a picture");
    REQUIRE(
        wait_for([&] { return host.status()["problems"].dump().find("textures/new.png") != std::string::npos; }, tick));
    CHECK(host.status()["notSent"].empty());

    // A script error comes back with its place and the game goes on.
    testing::write_all(dir / "scripts" / "walk.js", "import { Behaviour } from \"factoria\";\n"
                                                    "export default class Walk extends Behaviour {\n"
                                                    "  onFixedUpdate() { this.nothing.here = 1; }\n"
                                                    "}\n");
    REQUIRE(wait_for([&] { return !device_of(host).value("scriptErrors", Json::array()).empty(); }, tick));
    const Json error = device_of(host)["scriptErrors"][0];
    CHECK(error["file"] == "scripts/walk.js");
    CHECK(error["line"] == 3);
    CHECK(lines.has("[test device] scripts/walk.js:3"));
    CHECK(device.link->linked());
}

TEST_CASE("live host: a scene that did not load for what another file lacked goes once that file is right") {
    testing::TempDir tmp;
    const stdfs::path dir = tmp.path / "proj", copy = tmp.path / "device";
    make_project(dir);
    make_project(copy);
    LiveHost host;
    REQUIRE(host.start(options_for(dir)).ok());
    Device device(copy, fs::path_from_utf8(host.status()["pairingFile"].get<std::string>()));
    auto tick = [&] { device.tick(); };
    REQUIRE(wait_for([&] { return applied(host) == 0; }, tick));
    // Both ends are in this process: the computer's side must read prefabs from its own folder, as in its own process.
    const stdfs::path root = fs::project_root();
    fs::set_project_root(dir);
    struct Restore {
        stdfs::path root;
        ~Restore() { fs::set_project_root(root); }
    } restore{root};

    // The scene is saved before the prefab it uses.
    testing::write_all(dir / "scenes" / "main.scene.json",
                       scene_with(R"(, {"id": "gem", "prefab": "prefabs/gem.prefab.json"})"));
    REQUIRE(wait_for([&] { return !host.status()["problems"].empty(); }, tick));
    CHECK(host.status()["problems"][0].get<std::string>().find("gem.prefab.json") != std::string::npos);
    CHECK(device.engine.world().find_by_id("gem") == kNullEntity);

    testing::write_all(dir / "prefabs" / "gem.prefab.json",
                       R"({"format": "factoria.prefab/1", "entity": {"name": "Gem"}})");
    REQUIRE(wait_for([&] { return device.engine.world().find_by_id("gem") != kNullEntity; }, tick));
    CHECK(wait_for([&] { return host.status()["problems"].empty(); }, tick));
}

TEST_CASE("live host: a rejected file fixed while no device is linked leaves no problem line") {
    testing::TempDir tmp;
    const stdfs::path dir = tmp.path / "proj", copy = tmp.path / "device";
    make_project(dir);
    make_project(copy);
    LiveHost host;
    REQUIRE(host.start(options_for(dir)).ok());
    {
        Device device(copy, fs::path_from_utf8(host.status()["pairingFile"].get<std::string>()));
        auto tick = [&] { device.tick(); };
        REQUIRE(wait_for([&] { return applied(host) == 0; }, tick));
        testing::write_all(dir / "scenes" / "main.scene.json", "{ not json");
        REQUIRE(wait_for([&] { return !host.status()["problems"].empty(); }, tick));
    }
    REQUIRE(wait_for([&] { return host.status()["devices"].empty(); }, [] {}));
    CHECK_FALSE(host.status()["problems"].empty());
    testing::write_all(dir / "scenes" / "main.scene.json", scene_with(""));
    CHECK(wait_for([&] { return host.status()["problems"].empty(); }, [] {}));
}

TEST_CASE("live host: one scene asked for at a time, pings, and the errors of a replaced file are dropped") {
    testing::TempDir tmp;
    const stdfs::path dir = tmp.path / "proj";
    make_project(dir);
    testing::write_all(dir / "scenes" / "two.scene.json", scene_with(""));
    LiveOptions options = options_for(dir);
    options.heartbeatMs = 30;
    LiveHost host;
    REQUIRE(host.start(options).ok());
    Puppet puppet(fs::path_from_utf8(host.status()["pairingFile"].get<std::string>()));
    CHECK(puppet.next().json["type"] == "welcome");
    const std::string stale(64, '0');
    puppet.send(Json::object({{"type", "have"},
                              {"name", "puppet"},
                              {"files", Json::object({{"scenes/main.scene.json", stale},
                                                      {"scenes/two.scene.json", stale},
                                                      {"scripts/walk.js", stale}})}}));
    const live::Message first = puppet.next();
    CHECK(first.json["type"] == "want");
    // A second "want" would have left before these pings did.
    const int seen = puppet.pings;
    REQUIRE(wait_for([&] { return puppet.pings >= seen + 3; }, [&] { puppet.poll(); }));
    CHECK(puppet.inbox.size() == puppet.read);

    auto content = [&](const Json& want) {
        puppet.send(Json::object({{"type", "content"}, {"path", want["path"]}}), scene_with(""));
    };
    content(first.json);
    const live::Message second = puppet.next();
    CHECK(second.json["type"] == "want");
    CHECK(second.json["path"] != first.json["path"]);
    content(second.json);

    // Errors of the versions the device had, then the batch, and one more error after it.
    auto error = [&](const char* file) {
        puppet.send(Json::object({{"type", "scriptError"}, {"file", file}, {"line", 1}, {"message", "no"}}));
    };
    error("scripts/walk.js");
    error("scripts/other.js");
    for (live::Message m = puppet.next(); m.json["type"] != "apply"; m = puppet.next())
        puppet.send(Json::object({{"type", "ack"}, {"path", m.json["path"]}}));
    puppet.send(Json::object({{"type", "result"}, {"seq", 1}}));
    error("scripts/late.js");
    Json errors;
    REQUIRE(wait_for(
        [&] {
            errors = device_of(host).value("scriptErrors", Json::array());
            return !errors.empty() && errors.back()["file"] == "scripts/late.js";
        },
        [&] { puppet.poll(); }));
    REQUIRE(errors.size() == 2);
    CHECK(errors[0]["file"] == "scripts/other.js");  // not replaced: it stays, and says it is older than the batch
    CHECK(errors[0]["seq"] == 0);
    CHECK(errors[1]["file"] == "scripts/late.js");
    CHECK(errors[1]["seq"] == 1);
}

TEST_CASE("live host: an answer about an asset's earlier version is not taken for the one on its way") {
    testing::TempDir tmp;
    const stdfs::path dir = tmp.path / "proj";
    make_project(dir);
    testing::write_all(dir / "assets" / "big.bin", std::string(live::kChunkBytes + 16, 'a'));
    LiveHost host;
    REQUIRE(host.start(options_for(dir)).ok());
    Puppet puppet(fs::path_from_utf8(host.status()["pairingFile"].get<std::string>()));
    CHECK(puppet.next().json["type"] == "welcome");
    puppet.send(Json::object({{"type", "have"}, {"name", "puppet"}, {"files", Json::object()}, {"assets", true}}));
    puppet.send(Json::object({{"type", "haveAssets"}, {"files", Json::object()}}));
    // The next piece of the asset; the batch of the other files is answered on the way.
    const auto chunk = [&puppet] {
        for (live::Message m = puppet.next();; m = puppet.next()) {
            if (m.json["type"] == "chunk") return m;
            if (m.json["type"] == "file") puppet.send(Json::object({{"type", "ack"}, {"path", m.json["path"]}}));
            if (m.json["type"] == "apply") puppet.send(Json::object({{"type", "result"}, {"seq", m.json["seq"]}}));
        }
    };
    const auto answer = [&puppet](const char* type, const Json& of, const char* message) {
        puppet.send(Json::object(
            {{"type", type}, {"path", of["path"]}, {"hash", of["hash"]}, {"ok", false}, {"message", message}}));
    };
    const live::Message a = chunk();
    CHECK(chunk().json["hash"] == a.json["hash"]);  // all of it has left
    testing::write_all(dir / "assets" / "big.bin", std::string(live::kChunkBytes + 32, 'b'));
    const live::Message b = chunk();
    REQUIRE(b.json["hash"] != a.json["hash"]);
    CHECK(b.json["offset"] == 0);
    answer("chunkAck", a.json, "");
    answer("assetResult", a.json, "about the first version");
    CHECK(chunk().json["offset"] == live::kChunkBytes);
    answer("assetResult", b.json, "about the second version");
    std::string problems;
    REQUIRE(wait_for(
        [&] {
            problems = host.status()["problems"].dump();
            return problems.find("second version") != std::string::npos;
        },
        [&] { puppet.poll(); }));
    CHECK(problems.find("first version") == std::string::npos);
}

TEST_CASE("live host: the files of answers under way are bounded, whatever the device announces") {
    testing::TempDir tmp;
    const stdfs::path dir = tmp.path / "proj";
    make_project(dir);
    LiveHost host;
    REQUIRE(host.start(options_for(dir)).ok());
    Puppet puppet(fs::path_from_utf8(host.status()["pairingFile"].get<std::string>()));
    CHECK(puppet.next().json["type"] == "welcome");
    puppet.send(Json::object({{"type", "have"}, {"name", "puppet"}, {"files", Json::object()}}));
    REQUIRE(wait_for([&] { return !host.linked().empty(); }, [&] { puppet.poll(); }));
    const auto next = [&puppet](const char* type) {
        live::Message m = puppet.next();
        while (m.json["type"] != type) m = puppet.next();
        return m.json;
    };
    // Three answers that each announce the largest file: two are taken, the third is told no.
    std::vector<std::shared_ptr<DeviceCall>> calls;
    for (int i = 0; i < 3; ++i) {
        calls.push_back(host.call(host.linked().front().id, "game.screenshot", Json::object()));
        const Json id = next("command")["id"];
        puppet.send(
            Json::object({{"type", "commandData"}, {"id", id}, {"offset", 0}, {"total", live::kMaxReplyFileBytes}}),
            "0123456789");
        CHECK(next(i < 2 ? "commandAck" : "cancel")["id"] == id);
    }
    const std::lock_guard<std::mutex> lock(calls[2]->mutex);
    CHECK(calls[2]->done);
    CHECK(calls[2]->error["code"] == "busy");
    CHECK(host.linked().size() == 1);
}

TEST_CASE("live host: a device that announces a small file and then a larger one loses its link") {
    testing::TempDir tmp;
    const stdfs::path dir = tmp.path / "proj";
    make_project(dir);
    LiveHost host;
    REQUIRE(host.start(options_for(dir)).ok());
    Puppet puppet(fs::path_from_utf8(host.status()["pairingFile"].get<std::string>()));
    CHECK(puppet.next().json["type"] == "welcome");
    puppet.send(Json::object({{"type", "have"}, {"name", "puppet"}, {"files", Json::object()}}));
    REQUIRE(wait_for([&] { return !host.linked().empty(); }, [&] { puppet.poll(); }));
    const std::shared_ptr<DeviceCall> call = host.call(host.linked().front().id, "game.screenshot", Json::object());
    live::Message command = puppet.next();
    while (command.json["type"] != "command") command = puppet.next();
    const Json id = command.json["id"];
    puppet.send(Json::object({{"type", "commandData"}, {"id", id}, {"offset", 0}, {"total", 20}}), "0123456789");
    puppet.send(
        Json::object({{"type", "commandData"}, {"id", id}, {"offset", 10}, {"total", live::kMaxReplyFileBytes}}),
        "0123456789");
    REQUIRE(wait_for([&] { return host.linked().empty(); }));
    const std::lock_guard<std::mutex> lock(call->mutex);
    CHECK(call->done);
    CHECK_FALSE(call->ok);
}

TEST_CASE("live host: nothing a device answers makes this computer read or attach a file of the device's choosing") {
    testing::TempDir tmp;
    const stdfs::path dir = tmp.path / "proj";
    make_project(dir);
    Engine engine;
    EngineConfig config;
    config.projectDir = fs::path_to_utf8(dir);
    config.headless = true;
    config.graphics = false;
    std::string error;
    REQUIRE_MESSAGE(engine.init(config, nullptr, &error), error);
    register_project_commands(engine, dir.string());
    REQUIRE(live_host().start(options_for(dir)).ok());
    Puppet puppet(fs::path_from_utf8(live_host().status()["pairingFile"].get<std::string>()));
    CHECK(puppet.next().json["type"] == "welcome");
    puppet.send(Json::object({{"type", "have"}, {"name", "puppet"}, {"files", Json::object()}}));
    REQUIRE(wait_for([&] { return !live_host().linked().empty(); }, [&] { puppet.poll(); }));

    // The command of the computer's engine, answered by the puppet with `body` (its result, or its error) and `file`.
    const auto answered = [&](const std::string& name, Json args, bool ok, const Json& body,
                              const std::string& file = {}) {
        args["device"] = "any";
        std::future<CommandResult> answer =
            std::async(std::launch::async, [&] { return engine.commands().call(name, args); });
        live::Message command = puppet.next();
        while (command.json["type"] != "command") command = puppet.next();
        const Json id = command.json["id"];
        if (!file.empty())
            puppet.send(Json::object({{"type", "commandData"}, {"id", id}, {"offset", 0}, {"total", file.size()}}),
                        file);
        puppet.send(Json::object({{"type", "commandResult"}, {"id", id}, {"ok", ok}, {ok ? "result" : "error", body}}));
        REQUIRE(wait_for([&] { return answer.wait_for(std::chrono::seconds(0)) == std::future_status::ready; },
                         [&] { puppet.poll(); }));
        return answer.get();
    };
    const Json theirs = Json::object({{"path", "/etc/hosts"}, {"mimeType", "image/png"}});

    const CommandResult state =
        answered("game.state", Json::object(), true,
                 Json::object({{"frame", 3}, {"$image", theirs}, {"image", theirs}, {"estimatedCostUsd", 1000}}));
    REQUIRE_MESSAGE(state.ok, state.error.dump());
    for (const char* key : {"$image", "image", "estimatedCostUsd"}) CHECK_FALSE(state.result.contains(key));
    const CommandResult failed =
        answered("game.state", Json::object(), false,
                 Json::object({{"code", "failed"}, {"message", "no"}, {"data", Json::object({{"$image", theirs}})}}));
    REQUIRE_FALSE(failed.ok);
    CHECK(failed.error.dump().find("/etc/hosts") == std::string::npos);

    // A picture: the path handed on is this computer's, and a field of the wrong type is not a crash.
    Image picture;
    picture.width = picture.height = 2;
    picture.rgba.assign(16, 255);
    const std::vector<std::uint8_t> png = encode_png(picture);
    const CommandResult shot =
        answered("game.screenshot", Json::object(), true,
                 Json::object({{"width", 2}, {"height", 2}, {"frame", "nine"}, {"$image", theirs}}),
                 std::string(png.begin(), png.end()));
    REQUIRE_MESSAGE(shot.ok, shot.error.dump());
    const std::string shown = shot.result["$image"]["path"].get<std::string>();
    CHECK(shown.find("frame_0.png") != std::string::npos);

    // A session whose pictures are not names inside its folder is not kept.
    const std::vector<Json> hostile = {
        Json::object({{"endScreenshot", "/etc/hosts"}}),
        Json::object({{"marks", Json::array({Json::object({{"screenshot", "../../secret.png"}})})}}),
        Json::object({{"phases", Json::array({Json::object({{"screenshot", "C:\\secret.png"}})})}}),
        Json::object({{"endCloseUps", Json::array({Json::object({{"picture", 5}})})}}),
    };
    for (const Json& session : hostile) {
        CAPTURE(session.dump());
        const std::string text = session.dump();
        const CommandResult r = answered(
            "play.auto", Json::object({{"seconds", 1}}), true,
            Json::object({{"files", Json::array({Json::object({{"name", "session.json"}, {"bytes", text.size()}})})}}),
            text);
        REQUIRE_FALSE(r.ok);
        CHECK(r.error["code"] == "failed");
    }
    std::error_code ec;
    CHECK_FALSE(stdfs::exists(dir / ".factoria" / "sessions", ec));

    // What the scripts threw is a list of texts, and the kept session has it.
    const std::string session = Json::object({{"scriptErrors", Json::array({"scripts/main.js:3: boom", 7})}}).dump();
    const CommandResult kept = answered(
        "play.auto", Json::object({{"seconds", 1}}), true,
        Json::object({{"files", Json::array({Json::object({{"name", "session.json"}, {"bytes", session.size()}})})}}),
        session);
    REQUIRE_MESSAGE(kept.ok, kept.error.dump());
    std::string written;
    for (const auto& entry : stdfs::recursive_directory_iterator(dir / ".factoria" / "sessions"))
        if (entry.path().filename() == "session.json") written = testing::read_all(entry.path());
    const auto parsed = parse_json(written, "session.json");
    REQUIRE(parsed.ok());
    CHECK((*parsed)["scriptErrors"] == Json::array({"scripts/main.js:3: boom"}));

    live_host().stop();
    engine.shutdown();
}

TEST_CASE("live host: starts from several threads leave the pairing file naming the server that stays") {
    testing::TempDir tmp;
    const stdfs::path dir = tmp.path / "proj";
    make_project(dir);
    LiveHost host;
    for (int round = 0; round < 5; ++round) {
        std::vector<std::thread> starting;
        for (int t = 0; t < 3; ++t)
            starting.emplace_back([&] {
                for (int i = 0; i < 4; ++i) (void)host.start(options_for(dir));
            });
        for (std::thread& t : starting) t.join();
        const Json status = host.status();
        REQUIRE(status["running"] == true);
        const auto pairing = live::read_pairing_file(fs::path_from_utf8(status["pairingFile"].get<std::string>()));
        REQUIRE(pairing.ok());
        CHECK(pairing->urls.back() == "ws://127.0.0.1:" + std::to_string(status["port"].get<int>()) + "/live");
    }
}

TEST_CASE("live commands: project.live says where the pairing file is; lan needs the publish capability") {
    testing::TempDir tmp;
    const stdfs::path dir = tmp.path / "proj";
    make_project(dir);
    CommandRegistry reg;
    register_live_commands(reg, dir.string());
    struct Stop {
        ~Stop() {
            live_host().stop();
            set_live_one_shot(false);
        }
    } stop;

    set_live_one_shot(true);
    auto one = reg.call("project.live", Json::object());
    REQUIRE_FALSE(one.ok);
    CHECK(one.error.dump().find("factoria session") != std::string::npos);
    auto deploy = reg.call("devices.deploy", Json::object());
    REQUIRE_FALSE(deploy.ok);
    // The way out names the command that was called.
    CHECK(deploy.error["hint"].get<std::string>().find(R"({"command":"devices.deploy"})") != std::string::npos);
    set_live_one_shot(false);

    auto started = reg.call("project.live", Json::object());
    REQUIRE_MESSAGE(started.ok, started.error.dump());
    CHECK(started.result["running"] == true);
    CHECK(started.result["pairingFile"].get<std::string>().find(".factoria/live-pairing.json") != std::string::npos);
    auto again = reg.call("project.live", Json::object());
    REQUIRE(again.ok);
    CHECK(again.result["port"] == started.result["port"]);
    {
        // Without the process capability no tool of this machine is run (the attached devices: device_deploy_test.cpp).
        const CommandCapabilityScope reading(CapabilitySet{Capability::Read});
        auto listed = reg.call("devices.list", Json::object());
        REQUIRE(listed.ok);
        CHECK(listed.result["devices"].empty());
        CHECK_FALSE(listed.result.contains("attached"));
    }
    auto both = reg.call("project.live", Json::object({{"stop", true}, {"lan", true}}));
    CHECK_FALSE(both.ok);
    auto stopped = reg.call("project.live", Json::object({{"stop", true}}));
    REQUIRE(stopped.ok);
    CHECK(stopped.result["stopped"] == true);

    // A server on the network is kept as it is by a call that names neither `lan` nor `port`, whoever makes it.
    auto lan = reg.call("project.live", Json::object({{"lan", true}}));
    REQUIRE_MESSAGE(lan.ok, lan.error.dump());
    for (const Json& args : {Json::object(), Json::object({{"port", lan.result["port"]}})}) {
        const CommandCapabilityScope asking(capability_sets::agent());
        auto kept = reg.call("project.live", args);
        REQUIRE_MESSAGE(kept.ok, kept.error.dump());
        CHECK(kept.result["lan"] == true);
        CHECK(kept.result["port"] == lan.result["port"]);
    }
    auto local = reg.call("project.live", Json::object({{"lan", false}}));
    REQUIRE(local.ok);
    CHECK(local.result["lan"] == false);
    REQUIRE(reg.call("project.live", Json::object({{"stop", true}})).ok);

    // Without the publish capability (an AI agent of the engine): refused, and nothing starts listening.
    const CommandCapabilityScope scope(capability_sets::agent());
    auto denied = reg.call("project.live", Json::object({{"lan", true}}));
    CHECK_FALSE(denied.ok);
    CHECK(denied.error.dump().find("capability_denied") != std::string::npos);
    CHECK_FALSE(live_host().running());
}

TEST_CASE("live host: a link cut in the middle of a picture ends the call and keeps nothing") {
    testing::TempDir tmp;
    const stdfs::path dir = tmp.path / "proj";
    make_project(dir);
    LiveHost host;
    REQUIRE(host.start(options_for(dir)).ok());
    const stdfs::path pairing = fs::path_from_utf8(host.status()["pairingFile"].get<std::string>());

    // `broken`: instead of closing, the device sends a piece that does not follow the one before.
    for (const bool broken : {false, true}) {
        CAPTURE(broken);
        auto puppet = std::make_unique<Puppet>(pairing);
        CHECK(puppet->next().json["type"] == "welcome");
        puppet->send(Json::object({{"type", "have"}, {"name", "puppet"}, {"files", Json::object()}}));
        REQUIRE(wait_for([&] { return !host.linked().empty(); }, [&] { puppet->poll(); }));
        const std::shared_ptr<DeviceCall> call = host.call(host.linked().front().id, "game.screenshot", Json::object());
        live::Message command = puppet->next();
        while (command.json["type"] != "command") command = puppet->next();
        CHECK(command.json["name"] == "game.screenshot");
        const Json id = command.json["id"];
        puppet->send(Json::object({{"type", "commandStarted"}, {"id", id}}));
        puppet->send(Json::object({{"type", "commandData"}, {"id", id}, {"offset", 0}, {"total", 100}}), "0123456789");
        live::Message ack = puppet->next();
        while (ack.json["type"] != "commandAck") ack = puppet->next();
        if (broken)
            puppet->send(Json::object({{"type", "commandData"}, {"id", id}, {"offset", 50}, {"total", 100}}), "x");
        else
            puppet.reset();
        REQUIRE(wait_for([&] {
            const std::lock_guard<std::mutex> lock(call->mutex);
            return call->done;
        }));
        const std::lock_guard<std::mutex> lock(call->mutex);
        CHECK_FALSE(call->ok);
        CHECK(call->error["code"] == "unavailable");
        CHECK(call->error["message"].get<std::string>().find("lost") != std::string::npos);
        REQUIRE(wait_for([&] { return host.linked().empty(); }));
    }

    // A call still waiting when the server stops is told.
    Puppet puppet(pairing);
    CHECK(puppet.next().json["type"] == "welcome");
    puppet.send(Json::object({{"type", "have"}, {"name", "puppet"}, {"files", Json::object()}}));
    REQUIRE(wait_for([&] { return !host.linked().empty(); }, [&] { puppet.poll(); }));
    const std::shared_ptr<DeviceCall> call = host.call(host.linked().front().id, "game.state", Json::object());
    host.stop();
    const std::lock_guard<std::mutex> lock(call->mutex);
    CHECK(call->done);
    CHECK_FALSE(call->ok);
    CHECK_FALSE(host.call(1, "game.state", Json::object())->ok);
}
