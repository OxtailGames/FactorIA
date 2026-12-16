// water.ripple through the whole engine (fa/scene/water.h, "ripple requests"; docs/rendering/RENDERING_3D_WATER.md, "Ripples"): the command only
// fills the World's WaterRippleQueue, the water renderer takes it. These cases run headless, so they look at the queue (and at the `visible` of the result, which depends on whether the engine made a renderer).
#include <doctest.h>

#include <cmath>
#include <filesystem>
#include <fstream>

#include "fa/core/features.h"
#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/scene/water.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1", "name": "Ripple Test", "id": "com.example.ripple", "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" }, "physics": { "fixedHz": 60, "pixelsPerMeter": 100 }
})";

// A pond (a plane of 20 x 20 m at y = 2), a second one over it (y = 5, 10 x 10 m), a pond with ripples off and an entity that is not a Water.
const char* kScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "pond", "components": { "Transform": { "position": [0, 2, 0] }, "Water": { "size": [20, 20], "waveHeight": 0 } } },
    { "id": "roof", "components": { "Transform": { "position": [0, 5, 0] }, "Water": { "size": [10, 10], "waveHeight": 0 } } },
    { "id": "still", "components": { "Transform": { "position": [100, 0, 0] }, "Water": { "size": [20, 20], "waveHeight": 0, "ripples": false } } },
    { "id": "rock", "components": { "Transform": { "position": [0, 0, 50] } } }
  ]
})";

struct TempProject {
    stdfs::path dir;
    TempProject() {
        dir = fs::make_temp_dir("fa_water_ripple_test").value();
        put("factoria.json", kProject);
        put("scenes/main.scene.json", kScene);
    }
    ~TempProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void put(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    EngineConfig config() const {
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        return c;
    }
};

CommandResult ripple(Engine& e, const char* json) { return e.commands().call("water.ripple", Json::parse(json)); }

}  // namespace

TEST_CASE("water.ripple: a request reaches the queue of the World, with its place in absolute metres") {
    if (!player_features().has(Feature::Mesh3D)) return;
    TempProject p;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    const CommandInfo* info = e.commands().info("water.ripple");
    REQUIRE(info != nullptr);
    CHECK(info->description.size() < 1536);
    CHECK_FALSE(info->readOnly);

    // [x, y, z] under the roof: the lowest surface above the point wins ("roof"); below the pond: the pond
    auto r = ripple(e, R"({"position":[1,3,2],"radius":0.8,"strength":0.4})");
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["queued"] == true);
    CHECK(r.result["water"] == "roof");
    CHECK(r.result["position"][0].get<double>() == doctest::Approx(1.0));
    CHECK(r.result["position"][1].get<double>() == doctest::Approx(2.0));
    // `visible` says whether this run can draw it (an engine with no renderer cannot), and `reason` says why not
    REQUIRE(r.result["visible"].is_boolean());
    CHECK(r.result.contains("reason") == !r.result["visible"].get<bool>());
    // [x, z]: the highest Water that covers it
    r = ripple(e, R"({"position":[8,-8]})");
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["water"] == "pond");  // (8, -8) is outside the roof
    r = ripple(e, R"({"position":[1,2]})");
    CHECK(r.result["water"] == "roof");
    CHECK(r.result["radius"].get<double>() == doctest::Approx(0.5));
    CHECK(r.result["strength"].get<double>() == doctest::Approx(0.3));
    // `entity` picks the Water
    r = ripple(e, R"({"position":[1,2],"entity":"pond"})");
    CHECK(r.result["water"] == "pond");

    std::vector<WaterRippleRequest> q = water_ripple_queue(e.world()).take();
    REQUIRE(q.size() == 4);
    CHECK(q[0].x == doctest::Approx(1.0));
    CHECK(q[0].z == doctest::Approx(2.0));
    CHECK(q[0].radius == doctest::Approx(0.8f));
    CHECK(q[0].strength == doctest::Approx(0.4f));
    CHECK(e.world().id_of(q[0].water) == "roof");
    CHECK(q[1].time == q[0].time);  // the engine clock, not the wall clock
    CHECK(water_ripple_queue(e.world()).size() == 0);
    // a floating origin: the position is kept in absolute metres
    e.world().set_origin(DVec3{1000.0, 0.0, -500.0});
    REQUIRE(ripple(e, R"({"position":[1,3,2]})").ok);
    q = water_ripple_queue(e.world()).take();
    REQUIRE(q.size() == 1);
    CHECK(q[0].x == doctest::Approx(1001.0));
    CHECK(q[0].z == doctest::Approx(-498.0));
}

TEST_CASE("water.ripple: no Water, ripples off and a full queue are answers, not errors") {
    if (!player_features().has(Feature::Mesh3D)) return;
    TempProject p;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    auto r = ripple(e, R"({"position":[500,0,500]})");
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["queued"] == false);
    CHECK(r.result["water"].is_null());
    CHECK(r.result["reason"].get<std::string>().find("covers") != std::string::npos);
    r = ripple(e, R"({"position":[100,0,0]})");
    REQUIRE(r.ok);
    CHECK(r.result["queued"] == false);
    CHECK(r.result["water"] == "still");
    CHECK(r.result["reason"].get<std::string>().find("ripples") != std::string::npos);
    CHECK(water_ripple_queue(e.world()).size() == 0);

    for (int i = 0; i < kWaterRippleQueueMax; ++i)
        REQUIRE(ripple(e, R"({"position":[8,-8]})").result["queued"] == true);
    r = ripple(e, R"({"position":[8,-8]})");
    REQUIRE(r.ok);
    CHECK(r.result["queued"] == false);
    CHECK(r.result["reason"].get<std::string>().find("wait") != std::string::npos);
    CHECK(water_ripple_queue(e.world()).size() == std::size_t(kWaterRippleQueueMax));
    CHECK(water_ripple_queue(e.world()).dropped() == 1);

    // No renderer empties this queue: once the clock is past kWaterRippleMaxAge the old requests go and a new one is taken.
    WaterRippleRequest later;
    later.time = e.world().time() + kWaterRippleMaxAge + 0.25;
    CHECK(water_ripple_queue(e.world()).push(later));
    CHECK(water_ripple_queue(e.world()).size() == 1);
    CHECK(water_ripple_queue(e.world()).dropped() == 1);
}

TEST_CASE("water.ripple: wrong arguments are refused with the pointer and the range") {
    if (!player_features().has(Feature::Mesh3D)) return;
    TempProject p;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    auto refused = [&](const char* json) {
        const auto r = ripple(e, json);
        CHECK_MESSAGE(!r.ok, json);
        return r.error.value("message", std::string()) + " " + r.error.value("hint", std::string());
    };
    for (const char* bad : {R"({})", R"({"position":[1]})", R"({"position":[1,2,3,4]})", R"({"position":[1,"a"]})",
                            R"({"position":[1,1e300]})", R"({"position":"here"})"})
        refused(bad);
    // out of range: the schema of the command refuses it with the pointer and the bound
    const std::string radius = refused(R"({"position":[0,0],"radius":9})");
    CHECK(radius.find("/radius") != std::string::npos);
    CHECK(radius.find("maximum 6") != std::string::npos);
    const std::string small = refused(R"({"position":[0,0],"radius":0.01})");
    CHECK(small.find("minimum 0.1") != std::string::npos);
    refused(R"({"position":[0,0],"radius":"big"})");
    const std::string strength = refused(R"({"position":[0,0],"strength":1.5})");
    CHECK(strength.find("/strength") != std::string::npos);
    CHECK(strength.find("maximum 1") != std::string::npos);
    refused(R"({"position":[0,0],"strength":-0.1})");
    CHECK(refused(R"({"position":[0,0],"entity":"pnd"})").find("pond") != std::string::npos);  // did you mean
    CHECK(refused(R"({"position":[0,0],"entity":"rock"})").find("no Water") != std::string::npos);
    CHECK(refused(R"({"position":[0,0],"entity":7})").find("/entity") != std::string::npos);
    CHECK(water_ripple_queue(e.world()).size() == 0);  // a refused call queues nothing
}
