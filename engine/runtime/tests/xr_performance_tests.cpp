// factoria.json "xr": renderScale, refreshRate, cpuLevel and gpuLevel (docs/XR.md).
#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <string>

#include "../src/xr_performance_info.h"
#include "fa/core/fs.h"
#include "fa/runtime/project.h"

using namespace fa;

TEST_CASE("xr performance: the project's settings, and what is wrong in them") {
    const std::filesystem::path dir = fs::make_temp_dir("fa_xr_performance_test").value();
    const auto load = [&](const std::string& xr) {
        std::ofstream(dir / "factoria.json", std::ios::binary)
            << R"({ "format": "factoria.project/1", "name": "G", "id": "com.example.g",
                    "mainScene": "scenes/main.scene.json", "xr": )"
            << xr << "}";
        return load_project(dir.generic_string());
    };
    auto plain = load(R"({"start": "auto"})");
    REQUIRE_MESSAGE(plain.ok(), (plain.ok() ? "" : plain.error().to_string()));
    CHECK(plain->xr.renderScale == 1.0);
    CHECK(plain->xr.refreshRate == 0.0);
    CHECK(plain->xr.cpuLevel.empty());
    CHECK(plain->xr.gpuLevel.empty());

    auto set = load(R"({"renderScale": 0.8, "refreshRate": 90, "cpuLevel": "sustainedHigh", "gpuLevel": "boost"})");
    REQUIRE_MESSAGE(set.ok(), (set.ok() ? "" : set.error().to_string()));
    CHECK(set->xr.renderScale == doctest::Approx(0.8));
    CHECK(set->xr.refreshRate == 90.0);
    CHECK(set->xr.cpuLevel == "sustainedHigh");
    CHECK(set->xr.gpuLevel == "boost");

    const auto refused = [&](const std::string& xr, const std::string& pointer, const std::string& part) {
        auto r = load(xr);
        REQUIRE_FALSE(r.ok());
        const std::string message = r.error().to_string();
        INFO(message);
        CHECK(message.find(pointer) != std::string::npos);
        CHECK(message.find(part) != std::string::npos);
    };
    refused(R"({"renderScale": 0.2})", "/xr/renderScale", "0.5 to 1.5");
    refused(R"({"renderScale": "half"})", "/xr/renderScale", "0.5 to 1.5");
    refused(R"({"refreshRate": 12})", "/xr/refreshRate", "30 to 240");
    refused(R"({"refreshRate": 1e300})", "/xr/refreshRate", "30 to 240");
    refused(R"({"gpuLevel": "sustainedhigh"})", "/xr/gpuLevel", "sustainedHigh");
    refused(R"({"cpuLevel": 3})", "/xr/cpuLevel", "powerSavings");
    refused(R"({"refreshrate": 90})", "/xr/refreshrate", "refreshRate");
    std::error_code ec;
    std::filesystem::remove_all(dir, ec);
}

TEST_CASE("xr performance: the size of an eye's image by the render scale, and what xr.info tells") {
    CHECK(scaled_eye_side(1680, 1.0, 4096) == 1680);
    CHECK(scaled_eye_side(1680, 0.8, 4096) == 1344);
    CHECK(scaled_eye_side(1680, 1.5, 2048) == 2048);  // never above what the headset takes
    CHECK(scaled_eye_side(5000, 1.5, 0) == 7500);
    CHECK(scaled_eye_side(8000, 1.5, 0) == 8192);
    CHECK(scaled_eye_side(1, 0.5, 4096) == 1);

    Json out = Json::object();
    xr::Info info;
    performance_json(info, out);
    CHECK(out.empty());
    info.refreshRate = 90.0f;
    info.refreshRates = {72.0f, 90.0f};
    info.performanceProblem = "no GPU level";
    performance_json(info, out);
    CHECK(out == Json::parse(R"({"refreshRate": 90.0, "refreshRates": [72.0, 90.0],
                                  "performanceProblem": "no GPU level"})"));
}
