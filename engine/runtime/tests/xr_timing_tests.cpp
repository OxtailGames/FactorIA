// What a headset's frames cost (src/xr_timing.h): missed frames counted once, the foveation level of "dynamic" that
// reacts and settles, and factoria.json's settings of them (docs/XR.md).
#include <doctest.h>

#include <algorithm>
#include <filesystem>
#include <fstream>
#include <string>

#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/internal/engine_impl.h"
#include "fa/runtime/project.h"
#include "fa/scene/world.h"
#include "xr_timing.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

constexpr i64 kPeriod = 11'111'111;  // 90 Hz

XrFrameSample shown(i64 refresh) {
    XrFrameSample s;
    s.displayTime = 1'000'000'000 + refresh * kPeriod;
    s.displayPeriod = kPeriod;
    s.drawn = true;
    return s;
}

struct Project {
    stdfs::path dir = fs::make_temp_dir("fa_xr_timing_test").value();
    // `more`: further entities of the scene, each starting with a comma.
    explicit Project(const std::string& xr, const std::string& more = {}) {
        std::ofstream(dir / "factoria.json", std::ios::binary)
            << R"({"format":"factoria.project/1","name":"T","id":"com.example.t","mainScene":"main.scene.json",)"
            << R"("display":{"width":200,"height":200},"xr":)" << xr << "}";
        std::ofstream(dir / "main.scene.json", std::ios::binary)
            << R"({"format":"factoria.scene/1","entities":[{"id":"player","components":{"Transform":{},"XROrigin":{}},)"
            << R"("children":[{"id":"head","components":{"Transform":{"position":[0,1.6,0]},)"
            << R"("Camera":{"projection":"perspective"}}}]})" << more << "]}";
    }
    ~Project() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
};

}  // namespace

TEST_CASE("xr timing: the age of the poses when the frame is seen, or unknown") {
    XrTiming timing;
    CHECK(timing.describe().at("latencyMs") == "unknown");
    XrFrameSample sample;
    sample.displayTime = 1'000'000'000;
    sample.displayPeriod = 11'111'111;
    sample.drawn = true;
    timing.frame(sample);  // a runtime that converts no clock
    CHECK(timing.describe().at("latencyMs") == "unknown");
    sample.posesReadTime = sample.displayTime + 5;  // poses read after the frame was seen: a broken clock
    timing.frame(sample);
    sample.posesReadTime = 1;
    sample.displayTime = 3'000'000'000;  // three seconds: another broken clock
    timing.frame(sample);
    CHECK(timing.describe().at("latencyMs") == "unknown");
    sample.posesReadTime = sample.displayTime - 24'000'000;
    timing.frame(sample);
    CHECK(timing.describe().at("latencyMs") == 24.0);
}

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

TEST_CASE("xr timing: the frame graph's budget is the headset's period, and nothing without a headset") {
    const Project project("{}");
    EngineConfig c;
    c.projectDir = project.dir.generic_string();
    c.headless = true;
    c.hotReload = false;
    c.memoryStorage = true;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    e.frame(1.0 / 60.0);
    CHECK(e.profile_headset_budget_ms() == 0.0);
    REQUIRE(e.commands().call("xr.simulate", {{"size", {200, 200}}, {"refreshRate", 90}}).ok);
    for (int i = 0; i < 3; ++i) e.frame(1.0 / 90.0);
    CHECK(e.profile_headset_budget_ms() == doctest::Approx(1000.0 / 90.0).epsilon(0.001));
}

TEST_CASE("xr timing: a simulated headset's dynamic foveation follows the GPU times it is given") {
    const Project project(R"({"foveation":"dynamic"})");
    EngineConfig c;
    c.projectDir = project.dir.generic_string();
    c.headless = true;
    c.hotReload = false;
    c.memoryStorage = true;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    REQUIRE(e.commands().call("xr.simulate", {{"size", {200, 200}}, {"refreshRate", 90}}).ok);
    const auto run = [&](int frames) {
        for (int i = 0; i < frames; ++i) e.frame(1.0 / 90.0);
        return e.runtime_impl().xr_foveation_level();
    };
    CHECK(run(60) == 1);  // nothing says the load
    e.set_dynamic_resolution_gpu_ms(10.5);
    CHECK(run(120) == XrTiming::kMostLevel);
    e.set_dynamic_resolution_gpu_ms(3.0);
    CHECK(run(900) == 0);
    // A display that gives no times has no frames to count or to miss.
    XrTiming blind;
    XrFrameSample untimed = shown(0);
    untimed.displayTime = 0;
    for (int i = 0; i < 100; ++i) blind.frame(untimed);
    CHECK(blind.dynamic_level() == 1);
    CHECK(blind.frames() == 0);
    CHECK(blind.missed() == 0);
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

TEST_CASE("xr: what moves at a constant speed is drawn at a constant speed on a 72, 90 or 120 Hz headset") {
    // 60 units a second on a 60 Hz simulation: one unit a step.
    const std::string mover =
        R"(,{"id":"mover","components":{"Transform":{},"RigidBody2D":{"gravityScale":0,"velocity":[60,0]},)"
        R"("Collider2D":{"shape":"circle","radius":4}}})";
    for (const int rate : {72, 90, 120}) {
        for (const bool headset : {true, false}) {
            CAPTURE(rate);
            CAPTURE(headset);
            const Project project("{}", mover);
            EngineConfig c;
            c.projectDir = project.dir.generic_string();
            c.headless = true;
            c.hotReload = false;
            c.memoryStorage = true;
            c.graphics = false;
            Engine e;
            std::string err;
            REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
            if (headset) REQUIRE(e.commands().call("xr.simulate", {{"refreshRate", rate}}).ok);
            World& w = e.world();
            const Entity body = w.find("mover");
            REQUIRE(body != kNullEntity);
            for (int i = 0; i < 10; ++i) e.frame(1.0 / rate);
            float before = w.drawn_matrix(body).translation().x;
            float least = 1000.0f, most = -1000.0f;
            for (int i = 0; i < 60; ++i) {
                e.frame(1.0 / rate);
                const float now = w.drawn_matrix(body).translation().x;
                least = std::min(least, now - before);
                most = std::max(most, now - before);
                before = now;
            }
            if (headset) {
                CHECK(least == doctest::Approx(60.0 / rate).epsilon(0.02));
                CHECK(most == doctest::Approx(60.0 / rate).epsilon(0.02));
            } else {
                // Without one (and without render.interpolation) a frame shows a step or the one before: it stutters.
                CHECK(most - least > 0.5f);
            }
        }
    }
}

TEST_CASE("xr: the dynamic resolution of a headset's eyes holds the headset's budget, and settles") {
    const Project project("{}");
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
    call("xr.simulate", {{"size", {200, 200}}, {"refreshRate", 90}});
    call("render.dynamic_resolution", {{"enabled", true}, {"minScale", 0.5}});
    const auto run = [&](int frames) {
        for (int i = 0; i < frames; ++i) e.step(1);
        return call("render.dynamic_resolution");
    };
    // 10.5 ms of GPU fits a 60 Hz display, not the 90 Hz of this headset (11.1 ms, of which the game has 85%).
    e.set_dynamic_resolution_gpu_ms(10.5);
    const Json heavy = run(60 * 12);
    INFO(heavy.dump());
    CHECK(heavy["effectiveTargetMs"].get<double>() == doctest::Approx(9.4));
    CHECK(heavy["scale"].get<double>() < 1.0);
    // A light scene comes back to the full size and stays there.
    e.set_dynamic_resolution_gpu_ms(4.0);
    CHECK(run(60 * 20)["scale"].get<double>() == doctest::Approx(1.0));
    CHECK(run(60 * 5)["scale"].get<double>() == doctest::Approx(1.0));
}
