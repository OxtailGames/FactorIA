// Buoyancy through the whole engine (docs/WATER_PHYSICS.md): bodies with a Buoyancy float on a Water plane, sink when heavier than the
// water, right themselves, drift with the current, ignore water that is not under them, and do it bit for bit again on a second run.
#include <doctest.h>

#include <cmath>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <string>

#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/scene/water.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1", "name": "Float Test", "id": "com.example.float", "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" }, "physics": { "fixedHz": 60, "pixelsPerMeter": 100 }
})";

// A still lake (no waves) of `water` fields at y = 0 and one box 2 x 1 x 2 m (4 m^3) with the given body, Buoyancy and start.
std::string scene(const std::string& water, const std::string& body, const std::string& buoyancy,
                  const std::string& start) {
    return std::string(R"({ "format": "factoria.scene/1", "settings": { "gravity3D": [0, -9.81, 0] }, "entities": [
      { "id": "lake", "components": { "Transform": { "position": [0, 0, 0] }, "Water": { "shape": "plane")") +
           (water.find("waveHeight") == std::string::npos ? R"(, "waveHeight": 0)" : "") +
           (water.empty() ? "" : ", " + water) +
           R"( } } },
      { "id": "box", "components": { "Transform": { )" +
           start + R"( },
          "RigidBody3D": { "type": "dynamic", )" +
           body + R"( }, "Collider3D": { "shape": "box", "size": [2, 1, 2] },
          "Buoyancy": { )" +
           buoyancy + R"( } } } ] })";
}

struct TempProject {
    stdfs::path dir;
    explicit TempProject(const std::string& sceneText) {
        dir = fs::make_temp_dir("fa_buoyancy_test").value();
        put("factoria.json", kProject);
        put("scenes/main.scene.json", sceneText);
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

// Runs `sceneText` for `steps` fixed steps and returns the box's {position, rotation, velocity}.
struct BoxPose {
    Vec3 pos, rot, vel;
};
BoxPose run(const std::string& sceneText, int steps) {
    TempProject p(sceneText);
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    e.step(steps);
    World& w = e.world();
    const Entity box = w.find_by_id("box");
    REQUIRE(w.alive(box));
    BoxPose r{w.get<Transform>(box)->position, w.get<Transform>(box)->rotation, w.get<RigidBody3D>(box)->velocity};
    e.shutdown();
    return r;
}

// Mass of a 4 m^3 box at a density.
std::string mass_of(float density) { return "\"mass\": " + std::to_string(4.0f * density) + ", \"linearDamping\": 0"; }

}  // namespace

TEST_CASE("buoyancy: a box of half the water's density floats at half its height, a heavier one sinks") {
    const std::string b = R"("linearDrag": 4, "angularDrag": 2)";
    const BoxPose light = run(scene("", mass_of(500), b, R"("position": [0, 3, 0])"), 60 * 12);
    CHECK(std::fabs(light.pos.y) < 0.06f);  // centre at the surface: half under
    CHECK(std::fabs(light.vel.y) < 0.05f);
    CHECK(std::fabs(light.pos.x) < 0.01f);
    const BoxPose dense = run(scene("", mass_of(1500), b, R"("position": [0, 3, 0])"), 60 * 4);
    CHECK(dense.pos.y < -2.0f);  // it falls on, slowed by the water (drag) but never held up
    // A body exactly as dense as the water is neutral once it is fully under: it carries its momentum in, the drag stops it and it stays.
    const BoxPose same = run(scene("", mass_of(1000), b, R"("position": [0, 3, 0])"), 60 * 14);
    CHECK(same.pos.y < 0.1f);
    CHECK(same.pos.y > -3.0f);
    CHECK(std::fabs(same.vel.y) < 0.1f);
}

TEST_CASE("buoyancy: no lift without a buoyancyScale, and nothing outside the water") {
    const std::string b = R"("linearDrag": 4)";
    // buoyancyScale 0: the body falls through the lake as it would in the air with no drag either.
    const BoxPose off = run(scene("", mass_of(500), b + R"(, "buoyancyScale": 0)", R"("position": [0, 3, 0])"), 60);
    CHECK(off.pos.y == doctest::Approx(3.0f - 0.5f * 9.81f).epsilon(0.02));
    // A lake of 10 x 10 m: a box 50 m away from it falls freely.
    const BoxPose away = run(scene(R"("size": [10, 10])", mass_of(500), b, R"("position": [50, 3, 0])"), 60);
    CHECK(away.pos.y == doctest::Approx(3.0f - 0.5f * 9.81f).epsilon(0.02));
    // The same box over the lake is held.
    const BoxPose over = run(scene(R"("size": [10, 10])", mass_of(500), b, R"("position": [0, 3, 0])"), 60 * 12);
    CHECK(over.pos.y > -0.5f);
}

TEST_CASE("buoyancy: a tilted box rights itself") {
    const std::string b = R"("linearDrag": 4, "angularDrag": 4)";
    const BoxPose tilted = run(scene("", mass_of(500), b, R"("position": [0, 0.2, 0], "rotation": [0, 0, 25])"), 1);
    CHECK(std::fabs(tilted.rot.z) > 15.0f);  // (it starts tilted)
    const BoxPose later =
        run(scene("", mass_of(500), b, R"("position": [0, 0.2, 0], "rotation": [0, 0, 25])"), 60 * 12);
    CHECK(std::fabs(later.rot.z) < 3.0f);
    CHECK(std::fabs(later.rot.x) < 3.0f);
    CHECK(std::fabs(later.pos.y) < 0.1f);
}

TEST_CASE("buoyancy: the current pushes a floating body downstream, flowForce 0 does not") {
    const std::string water = R"("flowSpeed": 2, "waveDirection": 90)";  // towards +z
    const std::string b = R"("linearDrag": 2, "angularDrag": 2)";
    const BoxPose pushed = run(scene(water, mass_of(500), b, R"("position": [0, 0, 0])"), 60 * 10);
    CHECK(pushed.pos.z > 8.0f);
    CHECK(pushed.vel.z == doctest::Approx(2.0f).epsilon(0.1));
    CHECK(std::fabs(pushed.pos.x) < 0.1f);
    const BoxPose held =
        run(scene(water, mass_of(500), b + R"(, "flowForce": 0)", R"("position": [0, 0, 0])"), 60 * 10);
    CHECK(std::fabs(held.pos.z) < 0.1f);
}

TEST_CASE("buoyancy: the same scene twice gives the same bits, with waves and a tilted body") {
    const std::string water = R"("waveHeight": 0.6, "waveLength": 8, "seed": 5, "flowSpeed": 1)";
    const std::string text =
        scene(water, mass_of(400), R"("linearDrag": 1)", R"("position": [1, 1, 0], "rotation": [10, 0, 15])");
    const BoxPose a = run(text, 60 * 6);
    const BoxPose b = run(text, 60 * 6);
    CHECK(std::memcmp(&a, &b, sizeof(BoxPose)) == 0);
    CHECK(a.pos.y > -1.0f);  // and it did float on the waves
    CHECK(a.pos.y < 1.0f);
}

TEST_CASE("buoyancy: water.sample reports the footprint of a Water mesh, read from the model") {
    // A triangle model 20 m wide (x -10..10) and 10 m deep (z -5..5): the default `size` plane would cover 100 x 100.
    TempProject p(R"({ "format": "factoria.scene/1", "entities": [
      { "id": "pond", "components": { "Transform": {}, "Water": { "shape": "mesh", "mesh": "pond.gltf" } } } ] })");
    p.put("pond.gltf",
          R"({ "asset": { "version": "2.0" }, "scene": 0, "scenes": [ { "nodes": [0] } ], "nodes": [ { "mesh": 0 } ],
      "meshes": [ { "primitives": [ { "attributes": { "POSITION": 0 } } ] } ],
      "buffers": [ { "byteLength": 36, "uri": "data:application/octet-stream;base64,AAAgwQAAAAAAAKDAAAAgQQAAAAAAAKDAAAAAAAAAAAAAAKBA" } ],
      "bufferViews": [ { "buffer": 0, "byteLength": 36 } ],
      "accessors": [ { "bufferView": 0, "componentType": 5126, "count": 3, "type": "VEC3", "min": [-10, 0, -5], "max": [10, 0, 5] } ] })");
    EngineConfig cfg = p.config();
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg, nullptr, &err), err);
    auto at = [&](double x, double z) {
        auto r = e.commands().call("water.sample", Json{{"position", Json::array({x, -1.0, z})}});
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result["covered"].get<bool>();
    };
    // The model is read from the project folder: run from there so the relative path resolves.
    const stdfs::path old = stdfs::current_path();
    stdfs::current_path(p.dir);
    CHECK(at(5, 2));
    CHECK_FALSE(at(30, 0));  // inside the 100 x 100 plane, outside the model
    CHECK_FALSE(at(0, 8));
    stdfs::current_path(old);
    e.shutdown();
}
