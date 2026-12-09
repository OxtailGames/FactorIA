// play.best_window (fa/tooling/play_best_window.h): the score, the choice of the window and the command on a generated session.
#include <doctest.h>

#include <filesystem>

#include "asset_test_helpers.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/tooling/play_best_window.h"
#include "fa/tooling/tooling.h"
#include "test_helpers.h"

using namespace fa;
using namespace fa::play_best_window;
using fa::testing::fill_rect;
using fa::testing::make_image;
using fa::testing::Rgba;
using fa::testing::TempDir;
namespace stdfs = std::filesystem;

namespace {

bool contains(const std::string& text, const std::string& part) { return text.find(part) != std::string::npos; }

const char* kProject = R"({
  "format": "factoria.project/1",
  "name": "Best Window",
  "id": "com.example.bestwindow",
  "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" }
})";

const char* kScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "cam", "components": { "Camera": {} } },
    { "id": "play", "components": { "Transform": { "position": [160, 90] }, "Button": { "text": "Play", "size": [100, 30] } } }
  ]
})";

struct BestProject {
    TempDir dir;
    CommandRegistry reg;
    BestProject() {
        write("factoria.json", kProject);
        write("scenes/main.scene.json", kScene);
        register_tooling_commands(reg, dir.str());
    }
    void write(const std::string& rel, const std::string& text) const {
        REQUIRE(fs::write_text((dir.path / rel).generic_string(), text).ok());
    }
    // A session of `frames` frames (60 per second) with a click every `every` frames from `from` to `to`.
    void session(const std::string& name, int frames, int from, int to, int every) const {
        Json f = Json::object();
        for (int n = from; n < to; n += every) {
            f[std::to_string(n)] =
                Json::object({{"mouse", Json::object({{"position", Json::array({10, 10})}, {"left", true}})}});
            f[std::to_string(n + 1)] = Json::object({{"mouse", Json::object({{"left", false}})}});
        }
        write(".factoria/sessions/" + name + "/session.json",
              "{\"scene\":\"scenes/main.scene.json\",\"inputFile\":\"input.json\",\"frames\":" +
                  std::to_string(frames) + ",\"fixedHz\":60}");
        write(".factoria/sessions/" + name + "/input.json", Json::object({{"frames", f}}).dump());
    }
    // Adds a "timing" of `perFrame` fixed steps to a session's input.json and an action `jump` to the project.
    void timing(const std::string& name, int frames, int perFrame) const {
        const std::string path = ".factoria/sessions/" + name + "/input.json";
        auto txt = fs::read_text((dir.path / path).generic_string());
        REQUIRE(txt.ok());
        Json j = Json::parse(txt.value());
        Json t = Json::array();
        for (int i = 0; i < frames; ++i) t.push_back(Json::array({1.0 / 60.0 * perFrame, perFrame}));
        j["timing"] = t;
        write(path, j.dump());
    }
    CommandResult best(Json args) { return reg.call("play.best_window", args); }
    std::string message(const CommandResult& r) const { return r.error.value("message", std::string()); }
};

}  // namespace

TEST_CASE("play.best_window: the score is a fixed weighted sum of whole numbers") {
    Second s;
    CHECK(score_of(s) == 0);
    s.inputs = 2;
    s.moved = 2;
    s.marks = 1;
    s.screenChange = 5000;  // half the screen changed
    CHECK(score_of(s) == 2000 + 1000 + 5000 + 10000);
}

TEST_CASE("play.best_window: the best window is the highest sum, a tie goes to the earliest, a long one is clamped") {
    CHECK(best_window({}, 3).to == 0);
    Window w = best_window({0, 0, 5, 5, 0, 0, 0}, 2);
    CHECK(w.from == 2);
    CHECK(w.to == 4);
    CHECK(w.activity == 10);
    w = best_window({4, 0, 0, 4, 0, 0, 4}, 1);  // three equal peaks
    CHECK(w.from == 0);
    w = best_window({1, 2, 3}, 10);
    CHECK(w.from == 0);
    CHECK(w.to == 3);
    w = best_window({1, 2, 3}, 0);  // below 1 is 1
    CHECK(w.from == 2);
}

TEST_CASE("play.best_window: a session where something happens only between seconds 6 and 8 picks that window") {
    BestProject p;
    p.session("20260101-120000", 600, 370, 470, 10);  // clicks in seconds 6 and 7 only
    CommandResult r = p.best(Json::object({{"session", "20260101-120000"}, {"seconds", 2}, {"frames", 4}}));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["from"] == 6);
    CHECK(r.result["to"] == 8);
    CHECK(r.result["replayedSeconds"] == 10);
    CHECK(r.result["activity"].size() == 10);
    CHECK(r.result["parts"]["inputs"]["inWindow"].get<double>() == doctest::Approx(10.0));
    CHECK(r.result["parts"]["inputs"]["total"].get<double>() == doctest::Approx(10.0));
    CHECK(r.result["parts"]["inputs"]["perSecond"].size() == 10);
    CHECK(r.result["frames"].size() == 4);
    CHECK(r.result["frames"][0]["at"].get<double>() == doctest::Approx(6.0));
    CHECK(r.result["complete"] == true);
    // The picture needs a graphics device: without one it is null and the result says why; with one it is a file.
    if (r.result["picture"].is_string()) {
        CHECK(stdfs::exists(p.dir.path / r.result["picture"].get<std::string>()));
        CHECK(contains(r.result["picture"].get<std::string>(), "best-window-6-8.png"));
        CHECK(r.result["parts"]["screenChange"]["measured"] == true);
    } else {
        CHECK(r.result["parts"]["screenChange"]["measured"] == false);
        CHECK_FALSE(r.result["notes"].empty());
    }
}

TEST_CASE("play.best_window: the same session gives the same answer twice") {
    BestProject p;
    p.session("20260101-120000", 480, 130, 250, 20);
    const Json args = Json::object({{"session", "20260101-120000"}, {"seconds", 3}, {"frames", 6}});
    CommandResult a = p.best(args);
    CommandResult b = p.best(args);
    REQUIRE_MESSAGE(a.ok, a.error.dump());
    REQUIRE_MESSAGE(b.ok, b.error.dump());
    CHECK(a.result["activity"] == b.result["activity"]);
    CHECK(a.result["parts"] == b.result["parts"]);
    CHECK(a.result["from"] == b.result["from"]);
    CHECK(a.result["frames"] == b.result["frames"]);
}

TEST_CASE("play.best_window: seconds longer than the session is the whole session, and says so") {
    BestProject p;
    p.session("20260101-120000", 180, 60, 120, 20);
    CommandResult r = p.best(Json::object({{"session", "20260101-120000"}, {"seconds", 30}}));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["from"] == 0);
    CHECK(r.result["to"] == 3);
    CHECK(r.result["frames"].size() == 12);  // the default
    bool said = false;
    for (const Json& n : r.result["notes"]) said = said || contains(n.get<std::string>(), "whole session");
    CHECK(said);
}

TEST_CASE("play.best_window: an unknown session suggests the sessions there are; bad numbers name their pointer") {
    BestProject p;
    p.session("20260101-120000", 120, 10, 60, 10);
    CommandResult r = p.best(Json::object({{"session", "20260101-12000"}}));
    REQUIRE_FALSE(r.ok);
    CHECK(contains(p.message(r), "/session"));
    CHECK(contains(p.message(r), "20260101-120000"));
    CHECK(contains(p.message(r), "Did you mean"));
    r = p.best(Json::object({{"session", "../x"}}));
    REQUIRE_FALSE(r.ok);
    CHECK(contains(p.message(r), "not a session name"));
    r = p.best(Json::object({{"session", "20260101-120000"}, {"frames", 3}}));
    REQUIRE_FALSE(r.ok);
    CHECK(contains(p.message(r), "/frames"));
    r = p.best(Json::object({{"session", "20260101-120000"}, {"seconds", 0}}));
    REQUIRE_FALSE(r.ok);
    CHECK(contains(p.message(r), "/seconds"));
    r = p.best(Json::object({{"session", "20260101-120000"}, {"seconds", 1e18}}));
    REQUIRE_FALSE(r.ok);
}

TEST_CASE("play.best_window: it is registered with documented fields and the capability of writing into the project") {
    BestProject p;
    const CommandInfo* info = p.reg.info("play.best_window");
    REQUIRE(info != nullptr);
    CHECK(info->capabilitiesDeclared);
    CHECK(info->capabilities == capability_sets::writes_project());
    CHECK_FALSE(info->description.empty());
    for (auto it = info->inputSchema["properties"].begin(); it != info->inputSchema["properties"].end(); ++it)
        CHECK_FALSE(it.value().value("description", std::string()).empty());
}

TEST_CASE("play.best_window: a recorded timing of two steps per frame doubles the engine time of the session") {
    BestProject p;
    p.session("20260101-120000", 120, 10, 60, 10);  // 120 frames
    CommandResult one = p.best(Json::object({{"session", "20260101-120000"}, {"seconds", 30}}));
    REQUIRE_MESSAGE(one.ok, one.error.dump());
    CHECK(one.result["replayedSeconds"] == 2);
    p.timing("20260101-120000", 120, 2);
    CommandResult two = p.best(Json::object({{"session", "20260101-120000"}, {"seconds", 30}}));
    REQUIRE_MESSAGE(two.ok, two.error.dump());
    CHECK(two.result["replayedSeconds"] == 4);
    CHECK(two.result["to"] == 4);
}

TEST_CASE("play.best_window: an action of the project in a press list counts as an input") {
    BestProject p;
    p.write("factoria.json", std::string(kProject).replace(std::string(kProject).rfind('}'), 1,
                                                           ", \"input\": {\"actions\": {\"jump\": [\"Space\"]}}}"));
    Json f = Json::object();
    f["30"] = Json::object({{"press", Json::array({"jump"})}});
    f["40"] = Json::object({{"release", Json::array({"jump"})}});
    p.write(".factoria/sessions/20260101-120000/session.json",
            R"({"scene":"scenes/main.scene.json","inputFile":"input.json","frames":120,"fixedHz":60})");
    p.write(".factoria/sessions/20260101-120000/input.json", Json::object({{"frames", f}}).dump());
    CommandResult r = p.best(Json::object({{"session", "20260101-120000"}, {"seconds", 1}}));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["parts"]["inputs"]["total"].get<double>() == doctest::Approx(1.0));
    CHECK(r.result["from"] == 0);
}

TEST_CASE("play.best_window: screen_difference is the mean channel difference in 1/10000 of full scale") {
    const Image black = make_image(8, 4, Rgba{0, 0, 0, 255});
    const Image white = make_image(8, 4, Rgba{255, 255, 255, 255});
    const Image grey = make_image(8, 4, Rgba{51, 51, 51, 0});  // 20% of full scale; alpha is not a colour channel
    CHECK(screen_difference(black, black) == 0);
    CHECK(screen_difference(black, white) == 10000);
    CHECK(screen_difference(white, black) == 10000);
    CHECK(screen_difference(black, grey) == 2000);
    Image half = black;  // the left half of the picture turned white: half the pixels differ completely
    for (int y = 0; y < 4; ++y) fill_rect(half, 0, y, 4, 1, Rgba{255, 255, 255, 255});
    CHECK(screen_difference(black, half) == 5000);
    // Pictures that cannot be compared are -1, never "no difference".
    CHECK(screen_difference(black, make_image(4, 4, Rgba{0, 0, 0, 255})) == -1);
    CHECK(screen_difference(Image{}, black) == -1);
}

TEST_CASE("play.best_window: a second counts at most kMaxPerSecond of each part") {
    Second s;
    s.spawned = 500;
    CHECK(score_of(s) == kMaxPerSecond * kWeightSpawned);
    s = Second{};
    s.screenChange = 40000;  // four full-screen changes in one second
    CHECK(score_of(s) == kMaxScreenChangePerSecond * kWeightScreenChange);
}

namespace {

// A project whose scene has a script: it spawns three entities at its frame 70, moves one at 130 and loads another scene at 190.
const char* kDirector = R"(import { Behaviour, world, scene, vec2 } from "factoria";
export default class Director extends Behaviour {
  onStart() { this.n = 0; world.spawn({ id: "early", components: { Transform: {} } }); }
  onUpdate(dt) {
    this.n++;
    if (this.n === 70) for (const id of ["s1", "s2", "s3"]) world.spawn({ id, components: { Transform: {} } });
    if (this.n === 130) world.find("mover").position = vec2(60, 10);
    if (this.n === 190) scene.load("scenes/b.scene.json");
  }
})";
const char* kSceneWithScript = R"({"format":"factoria.scene/1","entities":[
  {"id":"cam","components":{"Camera":{}}},
  {"id":"mover","components":{"Transform":{"position":[10,10]}}},
  {"id":"play","components":{"Transform":{"position":[160,90]},"Button":{"text":"Play","size":[100,30]}}},
  {"id":"director","components":{"Script":{"path":"scripts/director.js"}}}]})";
const char* kSceneB = R"({"format":"factoria.scene/1","entities":[
  {"id":"cam","components":{"Camera":{}}},
  {"id":"b1","components":{"Transform":{}}},{"id":"b2","components":{"Transform":{}}},
  {"id":"b3","components":{"Transform":{}}},{"id":"b4","components":{"Transform":{}}}]})";

}  // namespace

TEST_CASE("play.best_window: loading, spawns, a move and a scene change are told apart (no graphics device)") {
    ScopedNoGraphics noGpu;  // the same on every machine
    BestProject p;
    p.write("scripts/director.js", kDirector);
    p.write("scenes/main.scene.json", kSceneWithScript);
    p.write("scenes/b.scene.json", kSceneB);
    p.session("20260101-120000", 300, 0, 0, 1);  // five seconds, no input
    CommandResult r = p.best(Json::object({{"session", "20260101-120000"}, {"seconds", 1}, {"frames", 4}}));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    const Json& parts = r.result["parts"];
    CHECK(r.result["replayedSeconds"] == 5);
    // The entity the script spawns in its first frame is the baseline, the three it spawns at its frame 70 are the spawns.
    CHECK(parts["spawned"]["total"].get<double>() == doctest::Approx(3.0));
    CHECK(parts["spawned"]["perSecond"][0].get<double>() == doctest::Approx(0.0));
    CHECK(parts["moved"]["total"].get<double>() == doctest::Approx(1.0));
    // The scene change is one state change; the old scene's entities are not "destroyed" nor the new one's "spawned".
    CHECK(parts["destroyed"]["total"].get<double>() == doctest::Approx(0.0));
    CHECK(parts["stateChanges"]["total"].get<double>() >= 1.0);
    CHECK(parts["uiChanges"]["total"].get<double>() >= 1.0);  // the Play button went away with the scene
    // No graphics device: no picture, no screen change, and the result says so.
    CHECK(r.result["picture"].is_null());
    CHECK(parts["screenChange"]["measured"] == false);
    CHECK(r.result["from"] == 3);  // the scene change second: a state change and a widget gone
    bool said = false;
    for (const Json& n : r.result["notes"])
        said = said || contains(n.get<std::string>(), "screen change was not measured");
    CHECK(said);
}

TEST_CASE("play.best_window: a recording that starts with a frame of no step takes the baseline after the first step") {
    ScopedNoGraphics noGpu;
    BestProject p;
    p.write("scripts/director.js", kDirector);
    p.write("scenes/main.scene.json", kSceneWithScript);
    p.write("scenes/b.scene.json", kSceneB);
    p.session("20260101-120000", 300, 0, 0, 1);
    // The same session, but frame 0 runs no fixed step: the script spawns in onStart at frame 1, which must still be the baseline.
    const std::string path = ".factoria/sessions/20260101-120000/input.json";
    Json j = Json::parse(fs::read_text((p.dir.path / path).generic_string()).value());
    Json t = Json::array();
    for (int i = 0; i < 300; ++i) t.push_back(Json::array({i == 0 ? 0.0 : 1.0 / 60.0, i == 0 ? 0 : 1}));
    j["timing"] = t;
    p.write(path, j.dump());
    CommandResult r = p.best(Json::object({{"session", "20260101-120000"}, {"seconds", 1}, {"frames", 4}}));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    const Json& parts = r.result["parts"];
    CHECK(parts["spawned"]["total"].get<double>() == doctest::Approx(3.0));
    CHECK(parts["spawned"]["perSecond"][0].get<double>() == doctest::Approx(0.0));
}

TEST_CASE("play.best_window: the marks of session.json count in the second they fall in") {
    ScopedNoGraphics noGpu;
    BestProject p;
    p.session("20260101-120000", 300, 0, 0, 1);
    p.write(".factoria/sessions/20260101-120000/session.json",
            R"({"scene":"scenes/main.scene.json","inputFile":"input.json","frames":300,"fixedHz":60,
                "marks":[{"time":2.5,"name":"a"},{"time":2.75,"name":"b"}],"phases":[{"time":4.1,"name":"end"}]})");
    CommandResult r = p.best(Json::object({{"session", "20260101-120000"}, {"seconds", 1}}));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["parts"]["marks"]["total"].get<double>() == doctest::Approx(3.0));
    CHECK(r.result["parts"]["marks"]["perSecond"][2].get<double>() == doctest::Approx(2.0));
    CHECK(r.result["from"] == 2);
}

TEST_CASE("play.best_window: a session where nothing happens says so and shows the first seconds") {
    ScopedNoGraphics noGpu;
    BestProject p;
    p.session("20260101-120000", 300, 0, 0, 1);
    CommandResult r = p.best(Json::object({{"session", "20260101-120000"}, {"seconds", 2}}));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["from"] == 0);
    CHECK(r.result["activityOfWindow"].get<double>() == doctest::Approx(0.0));
    bool said = false;
    for (const Json& n : r.result["notes"]) said = said || contains(n.get<std::string>(), "Nothing measurable");
    CHECK(said);
}

TEST_CASE("play.best_window: a frame that ran no fixed step and a timing shorter than the frames") {
    ScopedNoGraphics noGpu;
    BestProject p;
    p.session("20260101-120000", 120, 0, 0, 1);
    // Timing for 30 frames only, the first of them with no step at all: 29 frames x 2 steps, then 90 frames x 1 step = 148 steps.
    const std::string path = ".factoria/sessions/20260101-120000/input.json";
    Json j = Json::parse(fs::read_text((p.dir.path / path).generic_string()).value());
    Json t = Json::array();
    for (int i = 0; i < 30; ++i) t.push_back(Json::array({1.0 / 60.0 * (i == 0 ? 0 : 2), i == 0 ? 0 : 2}));
    j["timing"] = t;
    p.write(path, j.dump());
    CommandResult r = p.best(Json::object({{"session", "20260101-120000"}, {"seconds", 30}}));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["replayedSeconds"] == 3);  // ceil(148 / 60)
    CHECK_FALSE(
        contains(r.result.value("incomplete", std::string()), "maxSeconds"));  // only "no picture" without a device
}

TEST_CASE("play.best_window: maxSeconds cuts the replay at exactly that many fixed steps and the result says so") {
    ScopedNoGraphics noGpu;
    BestProject p;
    p.session("20260101-120000", 120, 0, 0, 1);
    p.timing("20260101-120000", 120, 7);  // 7 steps a frame: 26 frames are 182 steps, 2 over three seconds
    CommandResult r = p.best(Json::object({{"session", "20260101-120000"}, {"seconds", 30}, {"maxSeconds", 3}}));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["replayedSeconds"] == 3);  // 180 steps; an overshoot of two steps would be a fourth second
    CHECK(r.result["complete"] == false);
    CHECK(contains(r.result["incomplete"].get<std::string>(), "maxSeconds"));
    CHECK(
        contains(p.message(p.best(Json::object({{"session", "20260101-120000"}, {"maxSeconds", 0}}))), "/maxSeconds"));
    CHECK(contains(p.message(p.best(Json::object({{"session", "20260101-120000"}, {"maxSeconds", 100000}}))),
                   "/maxSeconds"));
}

TEST_CASE("play.best_window: it reports its progress") {
    ScopedNoGraphics noGpu;
    BestProject p;
    p.session("20260101-120000", 1500, 0, 0, 1);  // 25 seconds: two progress marks of ten seconds
    std::vector<std::string> messages;
    {
        CommandProgressScope scope([&messages](std::string_view m) {
            messages.emplace_back(m);
            return true;
        });
        CommandResult r = p.best(Json::object({{"session", "20260101-120000"}}));
        REQUIRE_MESSAGE(r.ok, r.error.dump());
    }
    REQUIRE(messages.size() >= 3);
    CHECK(contains(messages.front(), "play.best_window"));
    CHECK(contains(messages.back(), "second 20"));
}

TEST_CASE("play.best_window: a session folder that cannot take the picture is found before the second replay") {
    BestProject p;
    p.session("20260101-120000", 120, 10, 60, 10);
    // A folder where the probe's file would go: the write fails, as a read-only or locked folder would.
    stdfs::create_directories(p.dir.path / ".factoria/sessions/20260101-120000/.best-window-probe");
    CommandResult r = p.best(Json::object({{"session", "20260101-120000"}, {"seconds", 1}}));
    if (r.ok) {  // no graphics device on this machine: no second replay, no picture, nothing to write
        CHECK(r.result["picture"].is_null());
    } else {
        CHECK(r.error.value("code", std::string()) == "write_failed");
        CHECK(contains(p.message(r), "20260101-120000"));
    }
}
