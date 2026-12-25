// What a headset's frames cost (src/xr_timing.h): missed frames counted once, the foveation level of "dynamic" that
// reacts and settles, and factoria.json's settings of them (docs/XR.md).
#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <string>

#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/project.h"
#include "xr_timing.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

constexpr i64 kPeriod = 11'111'111;  // 90 Hz

XrFrameSample shown(i64 refresh, int perFrame = 1) {
    XrFrameSample s;
    s.displayTime = 1'000'000'000 + refresh * kPeriod;
    s.displayPeriod = kPeriod;
    s.drawn = true;
    s.refreshesPerFrame = perFrame;
    return s;
}

struct Project {
    stdfs::path dir = fs::make_temp_dir("fa_xr_timing_test").value();
    explicit Project(const std::string& xr) {
        std::ofstream(dir / "factoria.json", std::ios::binary)
            << R"({"format":"factoria.project/1","name":"T","id":"com.example.t","mainScene":"main.scene.json",)"
            << R"("display":{"width":200,"height":200},"xr":)" << xr << "}";
        std::ofstream(dir / "main.scene.json", std::ios::binary)
            << R"({"format":"factoria.scene/1","entities":[{"id":"player","components":{"Transform":{},"XROrigin":{}},)"
            << R"("children":[{"id":"head","components":{"Transform":{"position":[0,1.6,0]},)"
            << R"("Camera":{"projection":"perspective"}}}]}]})";
    }
    ~Project() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
};

}  // namespace

TEST_CASE("xr timing: each refresh without a new frame is counted once") {
    XrTiming t;
    for (int i = 0; i < 10; ++i) t.frame(shown(i));
    CHECK(t.frames() == 10);
    CHECK(t.missed() == 0);
    CHECK(t.budget_ms() == doctest::Approx(11.111111));
    t.frame(shown(11));  // refresh 10 had no frame
    CHECK(t.missed() == 1);
    t.frame(shown(12));
    CHECK(t.missed() == 1);
    t.frame(shown(16));  // 13, 14 and 15
    CHECK(t.missed() == 4);
    // A headset taken off draws nothing: the gap until it draws again is nobody's miss.
    XrFrameSample hidden = shown(17);
    hidden.drawn = false;
    t.frame(hidden);
    t.frame(shown(400));
    CHECK(t.missed() == 4);
    // Half rate: a frame every other refresh is what is asked for.
    t.frame(shown(402, 2));
    t.frame(shown(404, 2));
    CHECK(t.missed() == 4);
    CHECK(t.budget_ms() == doctest::Approx(22.222222));
    t.frame(shown(408, 2));
    CHECK(t.missed() == 5);
}

TEST_CASE("xr timing: the dynamic foveation level follows the GPU's load and settles") {
    XrTiming t;
    i64 refresh = 0;
    const auto run = [&](int frames, double gpuMs) {
        for (int i = 0; i < frames; ++i) {
            t.gpu(gpuMs);
            t.frame(shown(refresh++));
        }
    };
    CHECK(t.dynamic_level() == 1);
    run(200, 11.0);  // over 85% of the 11.1 ms budget
    CHECK(t.dynamic_level() == XrTiming::kMostLevel);
    run(300, 8.0);  // between the two marks: it stays
    CHECK(t.dynamic_level() == XrTiming::kMostLevel);
    run(2000, 3.0);
    CHECK(t.dynamic_level() == 0);
    run(300, 8.0);
    CHECK(t.dynamic_level() == 0);
    // Without GPU times a missed frame is the load.
    XrTiming blind;
    for (int i = 0; i < 100; ++i) blind.frame(shown(i));
    CHECK(blind.dynamic_level() == 1);
    blind.frame(shown(101));
    CHECK(blind.dynamic_level() == 2);
    for (int i = 0; i < 200; ++i) blind.frame(shown(102 + i));
    CHECK(blind.dynamic_level() == 1);
}

TEST_CASE("xr settings: foveation and a refresh rate of auto, and what is wrong with them") {
    const Project good(R"({"foveation":"dynamic","refreshRate":"auto"})");
    Result<ProjectSettings> loaded = load_project(good.dir.generic_string());
    REQUIRE(loaded);
    CHECK(loaded->xr.foveation == "dynamic");
    CHECK(loaded->xr.refreshRate == 0.0);

    const Project typo(R"({"foveation":"hihg"})");
    const Result<ProjectSettings> bad = load_project(typo.dir.generic_string());
    REQUIRE_FALSE(bad);
    CHECK(bad.error().message.find("/xr/foveation") != std::string::npos);
    CHECK(bad.error().hint.find("high") != std::string::npos);
}

TEST_CASE("xr info: foveation says how it is done, or why it is not") {
    const Project project(R"({"foveation":"high"})");
    EngineConfig c;
    c.projectDir = project.dir.generic_string();
    c.headless = true;
    c.hotReload = false;
    c.memoryStorage = true;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    auto call = [&](const char* command, const Json& args = Json::object()) {
        auto r = e.commands().call(command, args);
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result;
    };
    call("xr.simulate", {{"size", {200, 200}}});
    e.frame(1.0 / 60.0);
    e.frame(1.0 / 60.0);
    Image window;
    REQUIRE_MESSAGE(e.capture_scaled(window, 1.0, &err), err);
    const Json foveation = call("xr.info")["foveation"];
    INFO(foveation.dump());
    CHECK(foveation["setting"] == "high");
    CHECK(foveation["eyeTracked"] == false);
    if (foveation["method"] == "shadingRate") {
        CHECK(foveation["level"] == 3);
    } else {
        CHECK(foveation["level"] == 0);
        CHECK(foveation["why"].get<std::string>().find("XR_FB_foveation") != std::string::npos);
    }
}
