// A game in a browser's headset, with a page made here (engine/platform/tests/webxr_tests.cpp tries the backend alone):
// the button, the session driving the game's camera and events, the player leaving and the button coming back.
#include <doctest.h>

#include <algorithm>
#include <filesystem>
#include <fstream>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/platform/webxr.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/internal/engine_impl.h"
#include "fa/script/script.h"

using namespace fa;
namespace stdfs = std::filesystem;
namespace web = fa::xr::web;

namespace {

constexpr double kDt = 1.0 / 60.0;

struct Page final : web::Page {
    Json said;
    std::vector<double> numbers = std::vector<double>(web::kFrameSize, 0.0);
    std::vector<Json> asked;
    std::vector<std::string> labels;
    int ended = 0;

    Page() {
        std::ifstream file("platforms/web/webxr_frame.fixture.json");
        REQUIRE_MESSAGE(file.good(), "run the test from the repository's root");
        const Json fixture = Json::parse(file);
        said = fixture.at("status");
        said["phase"] = "idle";
        for (const Json& entry : fixture.at("frame"))
            numbers.at(entry.at(0).get<std::size_t>()) = entry.at(1).get<double>();
    }
    void request(const std::string& json) override {
        asked.push_back(Json::parse(json));
        said["id"] = asked.back()["id"];
        said["phase"] = "armed";
        said["closedByBrowser"] = false;
    }
    void end() override {
        ++ended;
        said["phase"] = "idle";
    }
    std::string status() override { return said.dump(); }
    std::size_t frame(double* out, std::size_t capacity) override {
        if (capacity < numbers.size() || said["phase"] != "running") return 0;
        std::copy(numbers.begin(), numbers.end(), out);
        return numbers.size();
    }
    void haptic(int, double, double) override {}
    void relabel(const std::string& text) override { labels.push_back(text); }
};

struct Installed {
    std::shared_ptr<Page> page = std::make_shared<Page>();
    Installed() { web::set_page(page); }
    ~Installed() { web::set_page(nullptr); }
};

struct Project {
    stdfs::path dir;
    explicit Project(const std::string& start = "auto") {
        dir = fs::make_temp_dir("fa_xr_web_test").value();
        put("factoria.json", R"({"format": "factoria.project/1", "name": "Web XR", "id": "com.example.webxr",
            "mainScene": "scenes/main.scene.json", "xr": {"start": ")" +
                                 start + R"("},
            "export": {"web": {"xr": {"mode": "vr", "framebufferScale": 0.5,
                                      "button": {"text": "Play in VR", "position": "center"}}}}})");
        put("scenes/main.scene.json", R"({"format": "factoria.scene/1", "entities": [
            {"id": "player", "components": {"Transform": {}, "XROrigin": {}}, "children": [
                {"id": "head", "components": {"Transform": {}, "Camera": {"projection": "perspective"}}}]},
            {"id": "listener", "components": {"Transform": {}, "Script": {"path": "listener.js"}}}]})");
        put("listener.js", R"JS(
import { Behaviour, game } from "factoria";
export default class Listener extends Behaviour {
    onStart() {
        globalThis.heard = [];
        game.on("xrState", (s) => globalThis.heard.push(s.state + (s.closed ? "!" : "")));
    }
}
)JS");
    }
    ~Project() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void put(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
};

Json call(Engine& e, const char* command) {
    auto r = e.commands().call(command, Json::object());
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    return r.result;
}

void frames(Engine& e, int count) {
    for (int i = 0; i < count; ++i) e.frame(kDt);
}

std::string heard(Engine& e) {
    const auto r = e.scripts().eval("globalThis.heard.splice(0).join(' ')");
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? std::string() : r.error().to_string()));
    return r.value().get<std::string>();
}

double head_height(Engine& e) {
    const Entity head = e.world().find("head");
    REQUIRE(head != kNullEntity);
    return std::as_const(e.world()).get<Transform>(head)->position.y;
}

}  // namespace

TEST_CASE("xr web: the button, the session in the game's loop, and the player leaving") {
    Installed here;
    Page& page = *here.page;
    Project project;
    EngineConfig config;
    config.projectDir = project.dir.generic_string();
    config.headless = true;
    config.graphics = false;
    config.hotReload = false;
    config.xrWithoutWindow = true;
    Engine engine;
    std::string err;
    REQUIRE_MESSAGE(engine.init(config, nullptr, &err), err);

    // It waits for the click: the game has heard of no headset.
    frames(engine, 3);
    REQUIRE(page.asked.size() == 1);
    CHECK(page.asked[0]["mode"] == "immersive-vr");
    CHECK(page.asked[0]["scale"] == 0.5);
    CHECK(page.asked[0]["button"]["text"] == "Play in VR");
    CHECK(page.asked[0]["button"]["centre"] == true);
    CHECK(page.asked[0]["wait"] == false);
    const Json waiting = call(engine, "xr.info");
    CHECK(waiting.value("state", "") == "off");
    REQUIRE(waiting.contains("problem"));
    CHECK(waiting.at("problem").value("message", "").find("Play in VR") != std::string::npos);
    CHECK(heard(engine) == "");

    // The session runs: its head is the camera's.
    page.said["phase"] = "running";
    frames(engine, 3);
    CHECK(heard(engine) == "waiting focused");
    CHECK(head_height(engine) == doctest::Approx(1.6));
    const Json info = call(engine, "xr.info");
    CHECK(info.value("state", "") == "focused");
    CHECK(info.value("source", "") == "browser");
    CHECK(info.value("tested", "") == "only with a fake browser: not yet verified on a headset");

    // The headset's menu over the game: the time stops, as with any headset.
    page.said["visibility"] = "visible-blurred";
    frames(engine, 3);
    CHECK(heard(engine) == "visible");
    CHECK(engine.scripts().time_scale() == 0.0);
    page.said["visibility"] = "visible";
    frames(engine, 3);
    CHECK(engine.scripts().time_scale() == 1.0);
    heard(engine);

    // The player leaves from the headset: a game that starts there by itself shows the button again, and only the click
    // enters (a gesture still running from leaving must not).
    page.said["phase"] = "ended";
    page.said["closedByBrowser"] = true;
    frames(engine, 4);
    CHECK(heard(engine) == "off!");
    REQUIRE(page.asked.size() == 2);
    CHECK(page.asked[1]["wait"] == true);

    // The game's own button (a click of the player's) asks again and may enter at once; xr.stop takes the button away.
    call(engine, "xr.start");
    REQUIRE(page.asked.size() == 3);
    CHECK(page.asked[2]["wait"] == false);
    // While the browser asks the player, a second press must not throw away the session about to be allowed.
    page.said["phase"] = "requesting";
    const int before = page.ended;
    call(engine, "xr.start");
    CHECK(page.asked.size() == 3);
    CHECK(page.ended == before);
    page.said["phase"] = "armed";
    const int ended = page.ended;
    call(engine, "xr.stop");
    frames(engine, 3);
    CHECK(page.ended > ended);
    CHECK(page.asked.size() == 3);  // and it stays away
    CHECK(heard(engine) == "");
    CHECK(call(engine, "xr.info").value("state", "") == "off");
}

TEST_CASE("xr web: a game that needs a headset ends only when it starts without one") {
    Installed here;
    Page& page = *here.page;
    Project project("required");
    EngineConfig config;
    config.projectDir = project.dir.generic_string();
    config.headless = true;
    config.graphics = false;
    config.hotReload = false;
    config.xrWithoutWindow = true;
    {
        Engine engine;
        std::string err;
        REQUIRE_MESSAGE(engine.init(config, nullptr, &err), err);
        frames(engine, 2);
        page.said["phase"] = "running";
        frames(engine, 3);
        // The player leaves and the headset is unplugged: there is no button to show, and the game goes on.
        page.said["phase"] = "ended";
        page.said["closedByBrowser"] = true;
        page.said["vr"] = "no";
        frames(engine, 4);
        CHECK(page.asked.size() == 1);
        CHECK_FALSE(engine.quit_requested());
        CHECK(engine.runtime_impl().xrRequiredFailure.empty());
    }
    Engine engine;
    std::string err;
    REQUIRE_MESSAGE(engine.init(config, nullptr, &err), err);
    frames(engine, 2);
    CHECK(engine.quit_requested());
    CHECK(engine.runtime_impl().xrRequiredFailure.find("needs a headset") != std::string::npos);
}
