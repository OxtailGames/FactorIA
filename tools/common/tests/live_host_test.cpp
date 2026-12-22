// project.live's server: what it refuses, the token and the port it keeps, and a device (fa::live::DeviceLink on a
// headless engine in this process) that receives edits. Loopback only, ports the system picks, waits on a state.
#include <doctest.h>

#include <chrono>
#include <filesystem>
#include <functional>
#include <mutex>
#include <string>
#include <thread>

#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/fs_overlay.h"
#include "fa/core/log.h"
#include "fa/live/device.h"
#include "fa/live/pairing.h"
#include "fa/live/protocol.h"
#include "fa/runtime/engine.h"
#include "fa/scene/components.h"
#include "fa/scene/world.h"
#include "fa/tooling/live_host.h"
#include "fa/tooling/net.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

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

// `step` then `done`, until done. The cap is a safety net far above what a loaded machine takes.
bool wait_for(const std::function<bool()>& done, const std::function<void()>& step = [] {}) {
    const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(120);
    while (!done()) {
        if (std::chrono::steady_clock::now() > deadline) return false;
        step();
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
    }
    return true;
}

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

LiveOptions options_for(const stdfs::path& dir) {
    LiveOptions o;
    o.projectDir = dir.string();
    o.scanMs = 30;
    return o;
}

struct Device {
    Engine engine;
    std::unique_ptr<live::DeviceLink> link;

    Device(const stdfs::path& dir, const stdfs::path& pairingFile) {
        EngineConfig c;
        c.projectDir = fs::path_to_utf8(dir);
        c.headless = true;
        std::string error;
        REQUIRE_MESSAGE(engine.init(c, nullptr, &error), error);
        live::DeviceOptions o;
        o.pairing = [pairingFile] { return live::read_pairing_file(pairingFile); };
        o.name = "test device";
        o.platform = "test";
        link = std::make_unique<live::DeviceLink>(std::move(o));
    }
    ~Device() {
        link.reset();
        engine.shutdown();
        fs::overlay_clear();
    }
    void tick() {
        link->pump(engine);
        engine.frame(1.0 / 60.0);
    }
    float walker_x() {
        World& w = engine.world();
        return w.get<Transform>(w.find_by_id("walker"))->position.x;
    }
};

Json device_of(const LiveHost& host) {
    const Json status = host.status();
    const auto list = status.find("devices");
    return list != status.end() && !list->empty() ? (*list)[0] : Json::object();
}

// The sequence number of the last batch the device applied, when it is up to date.
int applied(const LiveHost& host) {
    const Json d = device_of(host);
    if (d.value("state", std::string()) != "upToDate") return -1;
    const auto r = d.find("lastResult");
    return r != d.end() && r->is_object() ? r->value("seq", 0) : 0;
}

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

    // An asset is reported, not sent.
    testing::write_all(dir / "textures" / "new.png", "not really a picture");
    REQUIRE(wait_for([&] { return !host.status()["notSent"].empty(); }, tick));
    CHECK(host.status()["notSent"] == Json::array({"textures/new.png"}));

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
    set_live_one_shot(false);

    auto started = reg.call("project.live", Json::object());
    REQUIRE_MESSAGE(started.ok, started.error.dump());
    CHECK(started.result["running"] == true);
    CHECK(started.result["pairingFile"].get<std::string>().find(".factoria/live-pairing.json") != std::string::npos);
    auto again = reg.call("project.live", Json::object());
    REQUIRE(again.ok);
    CHECK(again.result["port"] == started.result["port"]);
    auto listed = reg.call("devices.list", Json::object());
    REQUIRE(listed.ok);
    CHECK(listed.result["devices"].empty());
    auto both = reg.call("project.live", Json::object({{"stop", true}, {"lan", true}}));
    CHECK_FALSE(both.ok);
    auto stopped = reg.call("project.live", Json::object({{"stop", true}}));
    REQUIRE(stopped.ok);
    CHECK(stopped.result["stopped"] == true);

    // Without the publish capability (an AI agent of the engine): refused, and nothing starts listening.
    const CommandCapabilityScope scope(capability_sets::agent());
    auto denied = reg.call("project.live", Json::object({{"lan", true}}));
    CHECK_FALSE(denied.ok);
    CHECK(denied.error.dump().find("capability_denied") != std::string::npos);
    CHECK_FALSE(live_host().running());
}
