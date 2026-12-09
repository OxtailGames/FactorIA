// play.to_test end to end: a menu game, a hand-written recorded session, the test the command writes, and that test run by
// project.test's own runner (run_project_tests, what `factoria test` does). A test written from the game passes on the same game on
// the first run (the C++ observation and the JavaScript game.settle / game.expectSeen see the same widget fields and round alike),
// and fails on a changed game with a message that names the step.
#include <doctest.h>

#include <array>
#include <filesystem>
#include <fstream>
#include <memory>
#include <sstream>
#include <string>

#include "common.h"  // tools/cli/src: Session, run_project_tests
#include "fa/core/fs.h"
#include "fa/core/json.h"

namespace stdfs = std::filesystem;
using fa::Json;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1",
  "name": "To Test End To End",
  "id": "com.example.totestend",
  "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180 },
  "input": { "actions": { "jump": ["Space"] } }
})";

// A menu: two buttons, a slider whose value has many digits (the rounding both sides apply), a button the script changes.
const char* kScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "cam", "components": { "Camera": {}, "Script": { "path": "scripts/menu.js" } } },
    { "id": "menu",
      "components": { "Transform": { "position": [160, 10] },
                      "Panel": { "size": [260, 160], "pivot": [0.5, 1], "layout": "column", "spacing": 6, "padding": [8, 8, 8, 8] } },
      "children": [
        { "id": "play", "components": { "Button": { "text": "Play", "size": [200, 30] } } },
        { "id": "options", "components": { "Button": { "text": "Options", "size": [200, 30] } } },
        { "id": "volume", "components": { "Slider": { "size": [200, 20], "value": 0.3333333 } } }
      ] }
  ]
})";

std::string menu_script(const char* playText) {
    return std::string(R"JS(import { Behaviour, ui, world, tween } from "factoria";
export default class Menu extends Behaviour {
  onStart() {
    this.plays = 0;
    ui.on("click", "play", () => { this.plays++; world.find("play").get("Button").text = ")JS") +
           playText + R"JS(" + this.plays; });
    ui.on("click", "options", () => { world.find("options").get("Button").text = "Options (open)"; });
  }
}
)JS";
}

// Options starts a tween of half a second that ends by changing the text: nothing on screen moves while it runs, so only a settle
// that watches the game's tweens waits for the end.
const char* kTweenScript = R"JS(import { Behaviour, ui, world, tween } from "factoria";
export default class Menu extends Behaviour {
  onStart() {
    ui.on("click", "options", () => {
      world.find("options").get("Button").text = "Options (opening)";
      tween(0, 1, { duration: 0.5, onUpdate: () => {}, onComplete: () => { world.find("options").get("Button").text = "Options (open)"; } });
    });
  }
}
)JS";

struct Game {
    stdfs::path root = fa::fs::make_temp_dir("fa_to_test_e2e").value();
    stdfs::path dir = root / "game";
    Game() {
        stdfs::create_directories(dir);
        write("factoria.json", kProject);
        write("scenes/main.scene.json", kScene);
        write("scripts/menu.js", menu_script("Played "));
    }
    ~Game() {
        std::error_code ec;
        stdfs::remove_all(root, ec);
    }
    void write(const std::string& rel, const std::string& text) const {
        REQUIRE(fa::fs::write_text(fa::fs::path_to_utf8(dir / fa::fs::path_from_utf8(rel)), text).ok());
    }
    std::string read(const std::string& rel) const {
        std::ifstream in(dir / fa::fs::path_from_utf8(rel), std::ios::binary);
        std::ostringstream ss;
        ss << in.rdbuf();
        return ss.str();
    }
};

// The centre of a widget, as ui.state lists it once the menu is laid out.
std::array<double, 2> centre_of(fa::cli::Session& session, const char* id) {
    session.engine().step(2);
    auto ui = session.registry().call("ui.state", Json::object());
    REQUIRE(ui.ok);
    for (const Json& w : ui.result["widgets"])
        if (w["id"] == id)
            return {w["rect"][0].get<double>() + w["rect"][2].get<double>() / 2,
                    w["rect"][1].get<double>() + w["rect"][3].get<double>() / 2};
    FAIL("no widget " << id);
    return {};
}

Json mouse_at(double x, double y, const char* button, bool down) {
    Json m = Json::object({{"position", Json::array({x, y})}});
    if (button) m[button] = down;
    return Json::object({{"mouse", m}});
}

std::unique_ptr<fa::cli::Session> open(const Game& g) {
    fa::cli::SessionOptions so;
    so.gfx = fa::cli::Gfx::None;
    return fa::cli::Session::open(g.dir.string(), so);
}

}  // namespace

TEST_CASE(
    "play.to_test end to end: the test it writes passes on the game as it is, and fails by step on a changed game") {
    const stdfs::path oldRoot = fa::fs::project_root();
    Game g;
    {
        auto session = open(g);
        REQUIRE(session->registry().has("play.to_test"));
        const auto play = centre_of(*session, "play");
        const auto options = centre_of(*session, "options");
        Json frames = Json::object();
        frames["4"] = mouse_at(play[0] + 2, play[1] - 1, "left", true);
        frames["5"] = mouse_at(play[0] + 2, play[1] - 1, "left", false);
        frames["12"] = mouse_at(2, 2, "left", true);  // nothing there: by position
        frames["13"] = mouse_at(2, 2, "left", false);
        frames["20"] = Json::object({{"keys", Json::object({{"Space", true}})}});
        frames["21"] = Json::object({{"keys", Json::object({{"Space", false}})}});
        frames["30"] = mouse_at(options[0], options[1], "left", true);
        frames["31"] = mouse_at(options[0], options[1], "left", false);
        g.write(".factoria/sessions/e2e/session.json",
                R"({"scene":"scenes/main.scene.json","inputFile":"input.json","inputFrames":40})");
        g.write(".factoria/sessions/e2e/input.json", Json::object({{"frames", frames}}).dump());

        auto made = session->registry().call("play.to_test", Json::object({{"session", "e2e"}}));
        REQUIRE_MESSAGE(made.ok, made.error.dump());
        CHECK(made.result["path"] == "tests/e2e.test.js");
        CHECK(made.result["steps"] == 4);
        CHECK(made.result["byId"] == 2);
        CHECK(made.result["byPosition"] == 1);
        CHECK(made.result["incomplete"] == 0);
    }
    const std::string js = g.read("tests/e2e.test.js");
    CAPTURE(js);
    CHECK(js.find("game.click(\"play\");") != std::string::npos);
    CHECK(js.find("game.click({ x: 2, y: 2 });") != std::string::npos);
    CHECK(js.find("game.tapKey(\"Space\");") != std::string::npos);
    CHECK(js.find("game.click(\"options\");") != std::string::npos);
    CHECK(js.find("\"text\":\"Played 1\"") != std::string::npos);
    CHECK(js.find("\"value\":0.3333,") !=
          std::string::npos);  // the slider, as ui.state rounds it: the same number both sides

    {  // The same game: the test passes the first time it runs.
        auto session = open(g);
        fa::TestReport rep = fa::cli::run_project_tests(session->engine(), "");
        std::string why = rep.summary();
        for (const auto& c : rep.cases) why += "\n" + c.name + ": " + c.message;
        CHECK_MESSAGE(rep.ok(), why);
        CHECK(rep.passed == 1);
        CHECK(rep.loadErrors.empty());
    }
    {  // A changed game: step 1 shows another text, and the failure names the step and what differed.
        g.write("scripts/menu.js", menu_script("Started "));
        auto session = open(g);
        fa::TestReport rep = fa::cli::run_project_tests(session->engine(), "");
        REQUIRE(rep.failed == 1);
        REQUIRE(rep.cases.size() == 1);
        CHECK_MESSAGE(rep.cases[0].message.find("1: click \"play\"") != std::string::npos, rep.cases[0].message);
        CHECK_MESSAGE(rep.cases[0].message.find("widget 'play' text: expected \"Played 1\", seen \"Started 1\"") !=
                          std::string::npos,
                      rep.cases[0].message);
    }
    fa::fs::set_project_root(oldRoot);
}

TEST_CASE("play.to_test end to end: a step the game could not show completely stops the test with a message that says "
          "what to do") {
    const stdfs::path oldRoot = fa::fs::project_root();
    Game g;
    {
        auto session = open(g);
        const auto play = centre_of(*session, "play");
        g.write(".factoria/sessions/inc/session.json",
                R"({"scene":"scenes/main.scene.json","inputFile":"input.json"})");
        g.write(".factoria/sessions/inc/input.json",
                Json::object({{"frames", Json::object({{"4", mouse_at(play[0], play[1], "left", true)},
                                                       {"5", mouse_at(play[0], play[1], "left", false)}})}})
                    .dump());
        auto made = session->registry().call("play.to_test",
                                             Json::object({{"session", "inc"}, {"keys", Json::array({"noSuchKey"})}}));
        REQUIRE_MESSAGE(made.ok, made.error.dump());
        CHECK(made.result["incomplete"] == 1);  // the load; the run stops there
    }
    auto session = open(g);
    fa::TestReport rep = fa::cli::run_project_tests(session->engine(), "");
    REQUIRE(rep.failed == 1);
    const std::string& m = rep.cases[0].message;
    CHECK_MESSAGE(m.find("step '0: load (incomplete)' was recorded incomplete") != std::string::npos, m);
    CHECK_MESSAGE(m.find("game.state has no key 'noSuchKey'") != std::string::npos, m);
    CHECK_MESSAGE(m.find("write the test again with play.to_test and overwrite") != std::string::npos, m);
    fa::fs::set_project_root(oldRoot);
}

TEST_CASE("play.to_test end to end: a tween that ends by changing the screen is waited for by the test and by the "
          "generator") {
    const stdfs::path oldRoot = fa::fs::project_root();
    Game g;
    g.write("scripts/menu.js", kTweenScript);
    {
        auto session = open(g);
        const auto options = centre_of(*session, "options");
        g.write(".factoria/sessions/tw/session.json", R"({"scene":"scenes/main.scene.json","inputFile":"input.json"})");
        g.write(".factoria/sessions/tw/input.json",
                Json::object({{"frames", Json::object({{"4", mouse_at(options[0], options[1], "left", true)},
                                                       {"5", mouse_at(options[0], options[1], "left", false)}})}})
                    .dump());
        auto made = session->registry().call("play.to_test", Json::object({{"session", "tw"}}));
        REQUIRE_MESSAGE(made.ok, made.error.dump());
    }
    const std::string js = g.read("tests/tw.test.js");
    CAPTURE(js);
    CHECK(js.find("\"text\":\"Options (open)\"") !=
          std::string::npos);  // the end of the tween, not the text while it ran
    auto session = open(g);
    fa::TestReport rep = fa::cli::run_project_tests(session->engine(), "");
    std::string why = rep.summary();
    for (const auto& c : rep.cases) why += "\n" + c.name + ": " + c.message;
    CHECK_MESSAGE(rep.ok(), why);
    fa::fs::set_project_root(oldRoot);
}
