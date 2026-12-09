// play.best_window (fa/tooling/play_best_window.h): the score, the choice of the window and the command on a generated session.
#include <doctest.h>

#include <filesystem>

#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/tooling/play_best_window.h"
#include "fa/tooling/tooling.h"
#include "test_helpers.h"

using namespace fa;
using namespace fa::play_best_window;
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
