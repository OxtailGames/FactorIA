// water.sample through the whole engine (fa/scene/water.h, docs/OUTDOORS.md, "Water"): the surface of the Water components at a world point,
// read from the engine clock.
#include <doctest.h>

#include <cmath>
#include <filesystem>
#include <fstream>

#include "fa/core/features.h"
#include "fa/core/fs.h"
#include "fa/runtime/engine.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1", "name": "Water Test", "id": "com.example.water", "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" }, "physics": { "fixedHz": 60, "pixelsPerMeter": 100 }
})";

// A still pond (20 x 10 m at y = 2, turned 90 degrees about Y, so it covers x in [-5, 5] and z in [-10, 10]), a river along a 30 m spline
// (flowing at 1.5 m/s) away from it and a wavy lake.
const char* kScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "pond", "components": { "Transform": { "position": [0, 2, 0], "rotation": [0, 90, 0] },
                                    "Water": { "size": [20, 10], "waveHeight": 0 } } },
    { "id": "curve", "components": { "Transform": { "position": [100, 0, 0] },
                                     "Spline": { "width": 4, "points": [ { "position": [0, 1, 0] }, { "position": [30, 1, 0] } ] } } },
    { "id": "river", "components": { "Water": { "shape": "spline", "spline": "curve", "flowSpeed": 1.5, "waveHeight": 0 } } },
    { "id": "lake", "components": { "Transform": { "position": [300, 0, 0] },
                                    "Water": { "size": [100, 100], "waveHeight": 1.5, "waveLength": 8, "seed": 5 } } }
  ]
})";

struct TempProject {
    stdfs::path dir;
    TempProject() {
        dir = fs::make_temp_dir("fa_water_test").value();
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

Json sample(Engine& e, double x, double y, double z) {
    auto r = e.commands().call("water.sample", Json{{"position", Json::array({x, y, z})}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    return r.result;
}

}  // namespace

TEST_CASE("water.sample: height, depth, normal, flow and the entity of the surface at a point") {
    if (!player_features().has(Feature::Mesh3D)) return;  // the command is part of the 3D profile
    TempProject p;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);

    // the pond: its long side (20 m) runs along world z after the 90 degree turn
    const Json in = sample(e, 3.0, 0.5, 8.0);
    CHECK(in["covered"] == true);
    CHECK(in["height"].get<double>() == doctest::Approx(2.0));
    CHECK(in["depth"].get<double>() == doctest::Approx(1.5));  // the point is 1.5 m under the surface
    CHECK(in["water"] == "pond");
    REQUIRE(in["normal"].size() == 3);
    CHECK(in["normal"][1].get<double>() == doctest::Approx(1.0));
    REQUIRE(in["flow"].size() == 2);
    CHECK(in["flow"][0].get<double>() == doctest::Approx(0.0));
    // above the surface the depth is negative
    CHECK(sample(e, 3.0, 5.0, 8.0)["depth"].get<double>() == doctest::Approx(-3.0));
    // outside: not covered, and every other field is null
    const Json out = sample(e, 8.0, 0.5, 0.0);
    CHECK(out["covered"] == false);
    for (const char* key : {"height", "depth", "normal", "flow", "water"}) CHECK_MESSAGE(out[key].is_null(), key);

    // the river: its strip, its current along the curve
    const Json river = sample(e, 115.0, 0.0, 1.5);
    CHECK(river["covered"] == true);
    CHECK(river["water"] == "river");
    CHECK(river["height"].get<double>() == doctest::Approx(1.0));
    CHECK(river["flow"][0].get<double>() == doctest::Approx(1.5));
    CHECK(river["flow"][1].get<double>() == doctest::Approx(0.0));
    CHECK(sample(e, 115.0, 0.0, 2.5)["covered"] == false);  // half the width is 2 m

    // waves follow the engine clock: the surface of the lake is not the same a little later, and is the same at the same time
    const Json before = sample(e, 305.0, 0.0, 2.0);
    CHECK(before["water"] == "lake");
    CHECK(sample(e, 305.0, 0.0, 2.0) == before);  // the same time, the same answer
    auto stepped = e.commands().call("game.step", Json::object({{"frames", 30}}));
    REQUIRE_MESSAGE(stepped.ok, stepped.error.dump());
    const Json after = sample(e, 305.0, 0.0, 2.0);
    CHECK(after["covered"] == true);
    CHECK(after["height"] != before["height"]);
    CHECK(std::fabs(after["height"].get<double>()) < 1.5);
}

TEST_CASE("water.sample: a wrong position is refused with a hint") {
    if (!player_features().has(Feature::Mesh3D)) return;
    TempProject p;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    for (const char* bad : {R"({})", R"({"position":[1,2]})", R"({"position":[1,"a",3]})", R"({"position":[1,2,1e300]})",
                            R"({"position":"here"})"}) {
        const auto r = e.commands().call("water.sample", Json::parse(bad));
        CHECK_MESSAGE(!r.ok, bad);
    }
    // it is a read: declared so, and listed with a description under the budget of the MCP tool list
    const CommandInfo* info = e.commands().info("water.sample");
    REQUIRE(info != nullptr);
    CHECK(info->description.size() < 1536);
}
