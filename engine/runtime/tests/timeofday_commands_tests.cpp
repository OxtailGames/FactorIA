// timeofday.evaluate (engine/runtime/src/timeofday_commands.cpp): the values at noon and midnight are the ones evaluate_time_of_day
// gives, a cycle document changes them, and the errors teach.
#include <doctest.h>

#include <cmath>
#include <filesystem>
#include <fstream>

#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/scene/time_of_day.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1", "name": "Sky Test", "id": "com.example.sky", "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" }, "physics": { "fixedHz": 60, "pixelsPerMeter": 100 }
})";

const char* kScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "sun", "components": { "Transform": {}, "Light": { "type": "directional", "intensity": 2 } } },
    { "id": "sky", "components": { "TimeOfDay": { "sun": "sun", "time": 9, "latitude": 40, "dayOfYear": 172, "cycle": "assets/day.daycycle.json" } } },
    { "id": "plain", "components": { "Transform": {} } }
  ]
})";

const char* kCycle =
    R"({"version":1,"curves":{"sunIntensity":[[0,0],[12,0.5],[24,0]],"fogDensity":[[0,0.3],[24,0.3]]}})";

struct TempProject {
    stdfs::path dir;
    TempProject() {
        dir = fs::make_temp_dir("fa_tod_cmd_test").value();
        put("factoria.json", kProject);
        put("scenes/main.scene.json", kScene);
        put("assets/day.daycycle.json", kCycle);
    }
    ~TempProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
        clear_daycycle_cache();
    }
    void put(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
};

double round3(double v) { return std::round(v * 1000.0) / 1000.0; }

}  // namespace

TEST_CASE("timeofday.evaluate: documented, read only, and its noon and night are evaluate_time_of_day's") {
    TempProject p;
    EngineConfig c;
    c.projectDir = p.dir.generic_string();
    c.headless = true;
    c.hotReload = false;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    const CommandInfo* info = e.commands().info("timeofday.evaluate");
    REQUIRE(info != nullptr);
    CHECK(info->readOnly);
    CHECK(info->description.find("Example") != std::string::npos);
    CHECK(info->inputSchema["additionalProperties"] == false);
    for (auto it = info->inputSchema["properties"].begin(); it != info->inputSchema["properties"].end(); ++it)
        CHECK_MESSAGE(it.value().contains("description"), it.key());

    auto cycle = load_daycycle((p.dir / "assets/day.daycycle.json").generic_string());
    REQUIRE(cycle.ok());
    for (double hour : {12.0, 0.0}) {
        INFO("hour " << hour);
        auto r = e.commands().call("timeofday.evaluate", Json{{"time", hour}});
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        SkyInput in;
        in.hour = hour;
        in.latitude = 40;
        in.dayOfYear = 172;
        OutdoorBase base;
        base.sunIntensity = 2.0f;  // the Light's own intensity is the base
        const TimeOfDayValues v = evaluate_time_of_day(in, cycle->get(), base, false);
        CHECK(r.result["sunIntensity"].get<double>() == doctest::Approx(round3(double(v.sunIntensity))));
        CHECK(r.result["sunElevation"].get<double>() == doctest::Approx(round3(double(v.sky.sunElevation))));
        CHECK(r.result["stars"].get<double>() == doctest::Approx(round3(double(v.skyStars))));
        CHECK(r.result["fogDensity"].get<double>() == doctest::Approx(0.3));
        CHECK(r.result["entity"] == "sky");
    }
    auto noon = e.commands().call("timeofday.evaluate", Json{{"time", 12.0}});
    auto night = e.commands().call("timeofday.evaluate", Json{{"time", 0.0}});
    CHECK(noon.result["sunElevation"].get<double>() > 60.0);
    CHECK(night.result["sunElevation"].get<double>() < 0.0);
    CHECK(night.result["stars"].get<double>() > noon.result["stars"].get<double>());
    // no `time`: the component's own (9)
    auto now = e.commands().call("timeofday.evaluate", Json::object());
    REQUIRE(now.ok);
    CHECK(now.result["time"].get<double>() == doctest::Approx(9.0));
}

TEST_CASE("timeofday.evaluate: errors say what to change") {
    TempProject p;
    EngineConfig c;
    c.projectDir = p.dir.generic_string();
    c.headless = true;
    c.hotReload = false;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    auto r = e.commands().call("timeofday.evaluate", Json{{"time", 25.0}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find("24") != std::string::npos);  // the schema or the command names the range
    r = e.commands().call("timeofday.evaluate", Json{{"entity", "plain"}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find("no TimeOfDay") != std::string::npos);
    p.put("assets/day.daycycle.json", R"({"version":1,"curves":{"sunIntensty":[[0,0]]}})");
    clear_daycycle_cache();
    r = e.commands().call("timeofday.evaluate", Json{{"time", 3.0}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find("sunIntensty") != std::string::npos);
    CHECK(r.error.dump().find("sunIntensity") != std::string::npos);
}

TEST_CASE("timeofday.evaluate: a point or spot Light named as the sun is ignored, as in the game") {
    // No sunIntensity curve: the built-in one scales the sun's base, which is the directional Light's intensity (2) or, when the
    // entity is ignored, the default (1).
    for (const char* type : {"directional", "point", "spot"}) {
        INFO("light type " << type);
        TempProject p;
        p.put("assets/day.daycycle.json", R"({"version":1})");
        p.put("scenes/main.scene.json", std::string(R"({"format": "factoria.scene/1", "entities": [
                { "id": "sun", "components": { "Transform": {}, "Light": { "type": ")") +
                                            type + R"(", "intensity": 2 } } },
                { "id": "sky", "components": { "TimeOfDay": { "sun": "sun", "time": 12, "latitude": 40, "dayOfYear": 172, "cycle": "assets/day.daycycle.json" } } }
              ]})");
        EngineConfig c;
        c.projectDir = p.dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        Engine e;
        std::string err;
        REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
        auto r = e.commands().call("timeofday.evaluate", Json{{"time", 12.0}});
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        CHECK(r.result["sunIntensity"].get<double>() ==
              doctest::Approx(std::string(type) == "directional" ? 2.0 : 1.0).epsilon(0.001));
    }
}
