// Commands with `device` (docs/LIVE_EDITS.md, "Commands on a device"): the registry of a computer's engine forwards
// them over loopback to a headless development player, whose frames the test runs while the command waits.
#include <doctest.h>

#include <chrono>
#include <future>
#include <set>

#include "fa/core/command.h"
#include "fa/core/image.h"
#include "fa/live/protocol.h"
#include "fa/tooling/tooling.h"
#include "live_test_helpers.h"
#include "test_helpers.h"

using namespace fa;
using namespace fa::live_test;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"JSON({ "format": "factoria.project/1", "name": "Live", "id": "com.example.live",
  "mainScene": "scenes/main.scene.json", "display": { "width": 320, "height": 180 } })JSON";
const char* kScene = R"JSON({ "format": "factoria.scene/1", "entities": [
  { "id": "cam", "components": { "Camera": {} } },
  { "id": "walker", "name": "Walker", "components": { "Transform": { "position": [1, 0, 0] } } } ] })JSON";

// The computer: an engine with the project's commands and the server of this process.
struct Computer {
    Engine engine;

    explicit Computer(const stdfs::path& dir, int startMs = 0) {
        EngineConfig c;
        c.projectDir = fs::path_to_utf8(dir);
        c.headless = true;
        c.graphics = false;
        std::string error;
        REQUIRE_MESSAGE(engine.init(c, nullptr, &error), error);
        register_project_commands(engine, dir.string());
        LiveOptions options = options_for(dir);
        if (startMs > 0) options.commandStartMs = startMs;
        const Result<void> started = live_host().start(options);
        REQUIRE_MESSAGE(started.ok(), (started.ok() ? "" : started.error().to_string()));
    }
    ~Computer() {
        live_host().stop();
        engine.shutdown();
    }
    CommandResult call(const std::string& name, const Json& args) { return engine.commands().call(name, args); }
};

stdfs::path pairing_file() { return fs::path_from_utf8(live_host().status()["pairingFile"].get<std::string>()); }

stdfs::path make_game(const testing::TempDir& tmp) {
    const stdfs::path dir = tmp.path / "proj";
    testing::write_all(dir / "factoria.json", kProject);
    testing::write_all(dir / "scenes" / "main.scene.json", kScene);
    return dir;
}

void link(Device& device, std::size_t count = 1) {
    REQUIRE(wait_for([&] { return live_host().linked().size() == count; }, [&] { device.tick(); }));
}

// Asks from another thread, as the command blocks, and runs the device's frames until the answer is there.
CommandResult ask(Computer& computer, Device& device, const std::string& name, Json args) {
    if (!args.contains("device")) args["device"] = "any";
    std::future<CommandResult> answer = std::async(std::launch::async, [&] { return computer.call(name, args); });
    REQUIRE(wait_for([&] { return answer.wait_for(std::chrono::seconds(0)) == std::future_status::ready; },
                     [&] { device.tick(); }));
    return answer.get();
}

}  // namespace

TEST_CASE("live device commands: each command of the list runs in the linked game, not in the computer's") {
    testing::TempDir tmp;
    const stdfs::path dir = make_game(tmp);
    Computer computer(dir);
    Device device(dir, pairing_file());
    link(device);
    const int id = live_host().linked().front().id;

    // Every name the computer may forward, with arguments that work (play.auto has its own test).
    const std::vector<std::pair<std::string, Json>> calls = {
        {"audio.log", Json::object()},
        {"game.click", Json::object({{"position", Json::array({10, 10})}})},
        {"game.input", Json::object({{"press", Json::array({"Space"})}})},
        {"game.logs", Json::object()},
        {"game.pause", Json::object()},
        {"game.render_stats", Json::object()},
        {"game.resume", Json::object()},
        {"game.state", Json::object()},
        {"game.state_hash", Json::object()},
        {"game.step", Json::object({{"frames", 2}})},
        {"net.info", Json::object()},
        {"net.stats", Json::object()},
        {"render.frame_graph", Json::object()},
        {"render.output", Json::object()},
        {"render.supports", Json::object()},
        {"scene.get_entity", Json::object({{"id", "walker"}})},
        {"scene.list_entities", Json::object()},
        {"scene.spawn", Json::object({{"id", "crate"}, {"name", "Crate"}})},
        {"scene.set_component", Json::object({{"id", "walker"},
                                              {"component", "Transform"},
                                              {"fields", Json::object({{"position", Json::array({7, 0, 0})}})}})},
        {"scene.set_component",
         Json::object({{"id", "crate"},
                       {"component", "Tilemap"},
                       {"fields", Json::object({{"width", 2}, {"height", 1}, {"tiles", Json::array({0, 0})}})}})},
        {"scene.set_components",
         Json::object({{"component", "Transform"},
                       {"entities",
                        Json::array({Json::object(
                            {{"id", "crate"}, {"fields", Json::object({{"rotation", Json::array({0, 0, 5})}})}})})}})},
        {"scene.set_element",
         Json::object({{"id", "crate"}, {"component", "Tilemap"}, {"field", "tiles"}, {"index", 1}, {"value", 3}})},
        {"scene.destroy", Json::object({{"id", "crate"}})},
        {"script.errors", Json::object()},
        {"script.eval", Json::object({{"code", "1 + 2"}})},
        {"ui.state", Json::object()},
        {"world.stream_status", Json::object()},
    };
    std::set<std::string> asked = {"game.screenshot", "play.auto"};
    for (const auto& [name, args] : calls) {
        CAPTURE(name);
        asked.insert(name);
        const CommandResult r = ask(computer, device, name, args);
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        if (r.result.is_object()) CHECK(r.result["device"] == id);
        // The schema of the computer's registry shows the argument.
        const CommandInfo* info = computer.engine.commands().info(name);
        REQUIRE(info);
        CHECK(info->inputSchema["properties"].contains("device"));
    }
    for (const std::string_view name : live::device_commands()) CHECK(asked.count(std::string(name)) == 1);

    // What changed is on the device: the computer's own scene is as its file says.
    CHECK(device.walker_x() == 7.0f);
    const CommandResult here = computer.call("scene.get_entity", Json::object({{"id", "walker"}}));
    REQUIRE(here.ok);
    CHECK(here.result.dump().find("7.0") == std::string::npos);
    // A project is never written from a device.
    CHECK_FALSE(computer.engine.commands().info("scene.save")->inputSchema["properties"].contains("device"));

    SUBCASE("an error of the device's command reads like a local one") {
        const Json args = Json::object({{"id", "nobody"}});
        const CommandResult local = device.engine.commands().call("scene.get_entity", args);
        const CommandResult remote = ask(computer, device, "scene.get_entity", args);
        REQUIRE_FALSE(local.ok);
        REQUIRE_FALSE(remote.ok);
        CHECK(remote.error == local.error);
    }

    SUBCASE("two callers at once are both answered") {
        std::future<CommandResult> first = std::async(std::launch::async, [&] {
            return computer.call("script.eval", Json::object({{"code", "'first'"}, {"device", id}}));
        });
        std::future<CommandResult> second = std::async(std::launch::async, [&] {
            return computer.call("script.eval", Json::object({{"code", "'second'"}, {"device", std::to_string(id)}}));
        });
        REQUIRE(wait_for(
            [&] {
                return first.wait_for(std::chrono::seconds(0)) == std::future_status::ready &&
                       second.wait_for(std::chrono::seconds(0)) == std::future_status::ready;
            },
            [&] { device.tick(); }));
        const CommandResult a = first.get(), b = second.get();
        REQUIRE_MESSAGE(a.ok, a.error.dump());
        REQUIRE_MESSAGE(b.ok, b.error.dump());
        CHECK(a.result.dump().find("first") != std::string::npos);
        CHECK(b.result.dump().find("second") != std::string::npos);
    }

    SUBCASE("the screenshot is written by the computer, as the local command writes it") {
        const CommandResult r = ask(computer, device, "game.screenshot", Json::object({{"keep", "phone"}}));
        if (!r.ok && r.error["code"] == "unavailable") {
            MESSAGE("no picture can be captured on this machine's graphics: skipped");
            return;
        }
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        CHECK(r.result["kept"] == "phone");
        CHECK(r.result["width"] == 320);
        CHECK(r.result["device"] == id);
        const stdfs::path kept = dir / ".factoria" / "screenshots" / "keep_phone.png";
        CHECK(r.result["$image"]["path"] == r.result["path"]);
        const std::string bytes = testing::read_all(kept);
        CHECK(bytes.substr(1, 3) == "PNG");

        const CommandResult shot = ask(computer, device, "game.screenshot", Json::object({{"path", "shots/a.png"}}));
        REQUIRE_MESSAGE(shot.ok, shot.error.dump());
        CHECK(testing::read_all(dir / "shots" / "a.png").substr(1, 3) == "PNG");
        const CommandResult temporary = ask(computer, device, "game.screenshot", Json::object());
        REQUIRE_MESSAGE(temporary.ok, temporary.error.dump());
        CHECK(temporary.result["temporary"] == true);
        CHECK_FALSE(temporary.result.contains("path"));
        CHECK(stdfs::exists(fs::path_from_utf8(temporary.result["$image"]["path"].get<std::string>())));

        // The computer checks what it would write before anything is sent.
        const CommandResult both =
            computer.call("game.screenshot", Json::object({{"path", "shots/a.png"}, {"keep", "b"}, {"device", "any"}}));
        REQUIRE_FALSE(both.ok);
        CHECK(both.error["code"] == "invalid_argument");
        const CommandResult outside =
            computer.call("game.screenshot", Json::object({{"path", "../out.png"}, {"device", "any"}}));
        CHECK_FALSE(outside.ok);
    }

    SUBCASE("a caller without the capability is refused on the computer") {
        const CommandCapabilityScope reading(CapabilitySet{Capability::Read});
        const CommandResult r = computer.call("game.step", Json::object({{"device", "any"}}));
        REQUIRE_FALSE(r.ok);
        CHECK(r.error["code"] == "capability_denied");
    }

    SUBCASE("a device that is not linked is named, with the ones that are") {
        const CommandResult r = computer.call("game.state", Json::object({{"device", "pixel"}}));
        REQUIRE_FALSE(r.ok);
        CHECK(r.error["code"] == "not_found");
        CHECK(r.error["hint"].get<std::string>().find(std::to_string(id) + " (test device)") != std::string::npos);
        Device second(dir, pairing_file(), false);
        REQUIRE(wait_for([&] { return live_host().linked().size() == 2; }, [&] { second.tick(); }));
        const CommandResult any = computer.call("game.state", Json::object({{"device", "any"}}));
        REQUIRE_FALSE(any.ok);
        CHECK(any.error["code"] == "invalid_argument");
    }

    SUBCASE("cancel: the wait ends and what has not started does not happen") {
        std::atomic<bool> cancelled{false};
        std::future<CommandResult> answer = std::async(std::launch::async, [&] {
            const CommandCancelScope scope(&cancelled);
            return computer.call("scene.spawn", Json::object({{"id", "late"}, {"name", "Late"}, {"device", "any"}}));
        });
        std::this_thread::sleep_for(std::chrono::milliseconds(100));  // the device runs no frames meanwhile
        cancelled = true;
        const CommandResult r = answer.get();
        REQUIRE_FALSE(r.ok);
        CHECK(r.error["code"] == "cancelled");
        std::this_thread::sleep_for(std::chrono::milliseconds(500));  // the server's thread tells the device
        const CommandResult after = ask(computer, device, "scene.list_entities", Json::object());
        REQUIRE(after.ok);
        CHECK(after.result.dump().find("late") == std::string::npos);
    }

    SUBCASE("the link lost before the answer says so") {
        std::future<CommandResult> answer = std::async(
            std::launch::async, [&] { return computer.call("game.state", Json::object({{"device", "any"}})); });
        std::this_thread::sleep_for(std::chrono::milliseconds(200));
        device.link.reset();
        const CommandResult r = answer.get();
        REQUIRE_FALSE(r.ok);
        CHECK(r.error["code"] == "unavailable");
        CHECK(r.error["message"].get<std::string>().find("lost") != std::string::npos);
        device.link = std::make_unique<live::DeviceLink>(live::DeviceOptions{});
    }

    SUBCASE("a device in the background is refused at once") {
        device.link->set_background(true);
        REQUIRE(wait_for([&] { return live_host().linked().front().background; }, [&] { device.tick(); }));
        const CommandResult r = computer.call("game.state", Json::object({{"device", "any"}}));
        REQUIRE_FALSE(r.ok);
        CHECK(r.error["message"].get<std::string>().find("background") != std::string::npos);
        device.link->set_background(false);
        REQUIRE(wait_for([&] { return !live_host().linked().front().background; }, [&] { device.tick(); }));
        CHECK(ask(computer, device, "game.state", Json::object()).ok);
    }
}

TEST_CASE("live device commands: a game that runs no frames, and no server at all") {
    testing::TempDir tmp;
    const stdfs::path dir = make_game(tmp);
    Computer computer(dir, 300);
    const CommandResult nobody = computer.call("game.state", Json::object({{"device", "any"}}));
    REQUIRE_FALSE(nobody.ok);
    CHECK(nobody.error["message"] == "No device is linked.");
    {
        Device device(dir, pairing_file());
        link(device);
        const CommandResult r = computer.call("game.state", Json::object({{"device", "any"}}));
        REQUIRE_FALSE(r.ok);
        CHECK(r.error["message"].get<std::string>().find("runs no frames") != std::string::npos);
    }
    live_host().stop();
    const CommandResult off = computer.call("game.state", Json::object({{"device", "any"}}));
    REQUIRE_FALSE(off.ok);
    CHECK(off.error["hint"].get<std::string>().find("project.live") != std::string::npos);
    CHECK(computer.call("game.state", Json::object()).ok);  // without `device`, here as ever
    set_live_one_shot(true);
    const CommandResult once = computer.call("game.state", Json::object({{"device", "any"}}));
    set_live_one_shot(false);
    REQUIRE_FALSE(once.ok);
    CHECK(once.error["hint"].get<std::string>().find("factoria session") != std::string::npos);
}

TEST_CASE("live device commands: an exported game, without the bot, is sent it and what it imports") {
    testing::TempDir tmp;
    const stdfs::path dir = make_game(tmp);
    testing::write_all(dir / "scripts" / "autoplay.js",
                       "import { game } from 'factoria';\nimport { steps } from '../tests/steps.js';\n"
                       "game.autoplay((bot) => steps(bot));\n");
    testing::write_all(dir / "tests" / "steps.js",
                       "export function steps(bot) { return bot.time >= 0.2 ? { end: 'won', score: 9 } : []; }\n");
    // The device's game is what an export holds: no bot, no tests/.
    const stdfs::path app = tmp.path / "app";
    for (const char* file : {"factoria.json", "scenes/main.scene.json"})
        testing::write_all(app / file, testing::read_all(dir / file));
    Computer computer(dir);
    Device device(app, pairing_file());
    link(device);
    REQUIRE(wait_for([&] { return fs::exists("scripts/autoplay.js") && fs::exists("tests/steps.js"); },
                     [&] { device.tick(); }));
    CHECK_FALSE(stdfs::exists(app / "scripts" / "autoplay.js"));

    const CommandResult r =
        ask(computer, device, "play.auto", Json::object({{"seconds", 5}, {"bot", "hook"}, {"screenshots", false}}));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["bot"] == "hook");
    CHECK(r.result["ended"] == "won");
    CHECK(r.result["score"] == 9.0);
}

TEST_CASE("live device commands: play.auto plays the game on the device and the computer keeps the session") {
    testing::TempDir tmp;
    const stdfs::path dir = make_game(tmp);
    // The bot wins after half a game second; until then it holds "jump".
    testing::write_all(dir / "factoria.json", R"JSON({ "format": "factoria.project/1", "name": "Live",
      "id": "com.example.live", "mainScene": "scenes/main.scene.json", "display": { "width": 320, "height": 180 },
      "input": { "actions": { "jump": ["Space"] } } })JSON");
    testing::write_all(dir / "scripts" / "autoplay.js",
                       "import { game } from 'factoria';\n"
                       "game.autoplay((bot) => bot.time >= 0.5 ? { end: 'won', score: 7 } : ['jump']);\n");
    Computer computer(dir);
    Device device(dir, pairing_file());
    link(device);

    // Twice: the second run finds the same bot.
    for (int run = 0; run < 2; ++run) {
        CAPTURE(run);
        const CommandResult r =
            ask(computer, device, "play.auto", Json::object({{"seconds", 5}, {"seed", 3}, {"restart", run == 1}}));
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        CHECK(r.result["ended"] == "won");
        CHECK(r.result["score"] == 7.0);
        CHECK(r.result["bot"] == "hook");
        CHECK(r.result["steps"].get<int>() >= 30);
        CHECK(r.result["replay"] == "");
        CHECK(r.result["device"] == live_host().linked().front().id);
        CHECK_FALSE(r.result.contains("files"));
        const stdfs::path session = fs::path_from_utf8(r.result["dir"].get<std::string>());
        CHECK(session.parent_path() == dir / ".factoria" / "sessions");
        const Json kept = Json::parse(testing::read_all(session / "session.json"));
        CHECK(kept["name"] == r.result["session"]);
        CHECK(kept["ended"] == "won");
        CHECK(testing::read_all(session / "input.json").find("jump") != std::string::npos);
        if (!r.result["endScreenshot"].get<std::string>().empty())
            CHECK(testing::read_all(session / "end.png").substr(1, 3) == "PNG");
        else
            MESSAGE("no picture: " << r.result["notes"].dump());
        // The bot gave the input back, and the computer's own game did not run.
        CHECK_FALSE(device.engine.input().action_down("jump"));
        const CommandResult report = computer.call("play.report", Json::object({{"session", r.result["session"]}}));
        REQUIRE_MESSAGE(report.ok, report.error.dump());
        CHECK(report.result["replayHow"].get<std::string>().find("device") != std::string::npos);
        CHECK(kept["auto"]["device"] == true);
        CHECK_FALSE(kept["auto"].contains("replay"));
    }
    CHECK(computer.engine.frame_index() == 0);

    SUBCASE("cancel stops the bot and writes nothing") {
        testing::write_all(dir / "scripts" / "autoplay.js",
                           "import { game } from 'factoria';\ngame.autoplay(() => ['jump']);\n");
        std::atomic<bool> cancelled{false};
        std::future<CommandResult> answer = std::async(std::launch::async, [&] {
            const CommandCancelScope scope(&cancelled);
            return computer.call("play.auto", Json::object({{"seconds", 60}, {"restart", true}, {"device", "any"}}));
        });
        REQUIRE(wait_for([&] { return device.engine.input().action_down("jump"); }, [&] { device.tick(); }));
        // One run at a time.
        const CommandResult second = ask(computer, device, "play.auto", Json::object({{"seconds", 1}}));
        REQUIRE_FALSE(second.ok);
        CHECK(second.error["code"] == "busy");
        const auto sessions = [&] {
            return std::distance(stdfs::directory_iterator(dir / ".factoria" / "sessions"), {});
        };
        const auto before = sessions();
        cancelled = true;
        const CommandResult r = answer.get();
        REQUIRE_FALSE(r.ok);
        CHECK(r.error["code"] == "cancelled");
        REQUIRE(wait_for([&] { return !device.engine.input().action_down("jump"); }, [&] { device.tick(); }));
        CHECK(sessions() == before);
    }

    SUBCASE("a lost link stops the bot on the device") {
        testing::write_all(dir / "scripts" / "autoplay.js",
                           "import { game } from 'factoria';\ngame.autoplay(() => ['jump']);\n");
        std::future<CommandResult> answer = std::async(std::launch::async, [&] {
            return computer.call("play.auto", Json::object({{"seconds", 60}, {"restart", true}, {"device", "any"}}));
        });
        REQUIRE(wait_for([&] { return device.engine.input().action_down("jump"); }, [&] { device.tick(); }));
        live_host().stop();
        const CommandResult r = answer.get();
        REQUIRE_FALSE(r.ok);
        REQUIRE(wait_for([&] { return !device.engine.input().action_down("jump"); }, [&] { device.tick(); }));
    }

    SUBCASE("what a device cannot do is refused on the computer") {
        const auto refused = [&](Json args, const char* code, const char* pointer) {
            args["device"] = "any";
            const CommandResult r = computer.call("play.auto", args);
            REQUIRE_FALSE(r.ok);
            CHECK(r.error["code"] == code);
            CHECK(r.error.dump().find(pointer) != std::string::npos);
        };
        refused(Json::object({{"speed", 4}}), "invalid_argument", "/speed");
        refused(Json::object({{"scene", "../x.scene.json"}}), "invalid_argument", "/scene");
        refused(Json::object({{"restart", "yes"}}), "invalid_arguments", "restart");  // the schema's check
        refused(Json::object({{"seconds", 0}}), "invalid_arguments", "seconds");
        const CommandResult here = computer.call("play.auto", Json::object({{"restart", true}}));
        REQUIRE_FALSE(here.ok);
        CHECK(here.error["message"].get<std::string>().find("/restart") != std::string::npos);
        // Without `device` the run is the local one, with `restart` at its default (false, filled in by the schema).
        const CommandResult local = computer.call("play.auto", Json::object({{"seconds", 1}, {"screenshots", false}}));
        CHECK_MESSAGE(local.ok, local.error.dump());
    }
}
