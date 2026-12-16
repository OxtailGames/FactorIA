// Buoyancy through the whole engine (docs/WATER_PHYSICS.md): bodies with a Buoyancy float on a Water plane, sink when heavier than the
// water, right themselves, drift with the current, ignore water that is not under them, and do it bit for bit again on a second run.
#include <doctest.h>

#include <cmath>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <numbers>
#include <string>

#include "fa/core/features.h"
#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/physics/physics.h"
#include "fa/runtime/buoyancy.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/internal/engine_impl.h"
#include "fa/scene/gltf_mesh.h"
#include "fa/scene/water.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1", "name": "Float Test", "id": "com.example.float", "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" }, "physics": { "fixedHz": 60, "pixelsPerMeter": 100 }
})";

// A still lake (no waves) of `water` fields at y = 0 and one box 2 x 1 x 2 m (4 m^3) with the given body, Buoyancy and start.
// `collider` is the Collider3D body and `extra` more entities (", { ... }") for the tests that need a second lake.
std::string scene(const std::string& water, const std::string& body, const std::string& buoyancy,
                  const std::string& start, const std::string& collider = R"("shape": "box", "size": [2, 1, 2])",
                  const std::string& extra = "", const std::string& type = "dynamic") {
    return std::string(R"({ "format": "factoria.scene/1", "settings": { "gravity3D": [0, -9.81, 0] }, "entities": [
      { "id": "lake", "components": { "Transform": { "position": [0, 0, 0] }, "Water": { "shape": "plane")") +
           (water.find("waveHeight") == std::string::npos ? R"(, "waveHeight": 0)" : "") +
           (water.empty() ? "" : ", " + water) +
           R"( } } },
      { "id": "box", "components": { "Transform": { )" +
           start + R"( },
          "RigidBody3D": { "type": ")" +
           type + R"(", )" + body + R"( }, "Collider3D": { )" + collider + R"( },
          "Buoyancy": { )" +
           buoyancy + R"( } } } )" + extra + R"( ] })";
}

// Sets the run-time profile for one test and puts the full one back, whatever the test does.
struct ProfileScope {
    explicit ProfileScope(const FeatureSet& fs) { set = set_player_features(fs); }
    ~ProfileScope() { set_player_features(FeatureSet::full()); }
    bool set = false;
};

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

// Mass of a body of `volume` m^3 (a 4 m^3 box by default) at a density.
std::string mass_of(float density, float volume = 4.0f) {
    return "\"mass\": " + std::to_string(volume * density) + ", \"linearDamping\": 0";
}

// Where a half-density body must rest, from Archimedes, whatever the integrator: the submerged share of its height is the density ratio
// (0.5), so its centre is at the surface. A residual of 5 cm is what the 4-point sampling and the drag leave after 12 s (1/20 of the body's
// own 1 m height); it does not depend on the Euler step.
constexpr float kRestTol = 0.05f;

// The warnings of category "physics" about Buoyancy since `afterSeq` that name `what`.
int buoyancy_warnings(std::uint64_t afterSeq, const std::string& what) {
    int n = 0;
    for (const LogEntry& l : recent_logs(4096, LogLevel::Warn, afterSeq))
        if (l.message.find("Buoyancy:") != std::string::npos && l.message.find(what) != std::string::npos) ++n;
    return n;
}

// A cube of 2 x 1 x 2 m as a glTF with embedded data (8 corners, 12 triangles), for a convex collider and its bounds.
const char* kCubeGltf =
    R"({ "asset": { "version": "2.0" }, "scene": 0, "scenes": [ { "nodes": [0] } ], "nodes": [ { "mesh": 0 } ],
      "meshes": [ { "primitives": [ { "attributes": { "POSITION": 0 }, "indices": 1 } ] } ],
      "buffers": [ { "byteLength": 168, "uri": "data:application/octet-stream;base64,AACAvwAAAL8AAIC/AACAPwAAAL8AAIC/AACAPwAAAD8AAIC/AACAvwAAAD8AAIC/AACAvwAAAL8AAIA/AACAPwAAAL8AAIA/AACAPwAAAD8AAIA/AACAvwAAAD8AAIA/AAACAAEAAAADAAIABAAFAAYABAAGAAcAAAAEAAcAAAAHAAMAAQACAAYAAQAGAAUAAwAHAAYAAwAGAAIAAAABAAUAAAAFAAQA" } ],
      "bufferViews": [ { "buffer": 0, "byteOffset": 0, "byteLength": 96 }, { "buffer": 0, "byteOffset": 96, "byteLength": 72 } ],
      "accessors": [ { "bufferView": 0, "componentType": 5126, "count": 8, "type": "VEC3", "min": [-1, -0.5, -1], "max": [1, 0.5, 1] },
                     { "bufferView": 1, "componentType": 5123, "count": 36, "type": "SCALAR" } ] })";

}  // namespace

TEST_CASE("buoyancy: a box of half the water's density floats at half its height, a heavier one sinks") {
    const std::string b = R"("linearDrag": 4, "angularDrag": 2)";
    const BoxPose light = run(scene("", mass_of(500), b, R"("position": [0, 3, 0])"), 60 * 12);
    CHECK(std::fabs(light.pos.y) < kRestTol);  // centre at the surface: half under
    CHECK(std::fabs(light.vel.y) < 0.05f);     // at rest: the drag (4/s) leaves e^-48 of the fall's speed after 12 s
    CHECK(std::fabs(light.pos.x) < 0.01f);
    const BoxPose dense = run(scene("", mass_of(1500), b, R"("position": [0, 3, 0])"), 60 * 4);
    CHECK(dense.pos.y < -2.0f);  // it falls on, slowed by the water (drag) but never held up
    // A body exactly as dense as the water is neutral once it is fully under: it carries its momentum in, the drag stops it and it stays.
    // It enters at v = sqrt(2 g 2.5 m) = 7 m/s and the drag (4/s, linear) stops it within v / 4 = 1.75 m, so it ends below y = -0.5 - 1.75
    // at the deepest: -2.5 is a bound of the physics, not of the integrator.
    const BoxPose same = run(scene("", mass_of(1000), b, R"("position": [0, 3, 0])"), 60 * 14);
    CHECK(same.pos.y < 0.0f);
    CHECK(same.pos.y > -2.5f);
    CHECK(std::fabs(same.vel.y) < 0.1f);
}

TEST_CASE("buoyancy: no lift without a buoyancyScale, and nothing outside the water") {
    const std::string b = R"("linearDrag": 4)";
    // buoyancyScale 0: the body falls through the lake as it would in the air with no drag either. A second of free fall is
    // 0.5 g t^2 = 4.905 m; a first-order integrator at 60 Hz is off by at most g dt t / 2 = 0.08 m, so 0.1 m is the physics' margin.
    const BoxPose off = run(scene("", mass_of(500), b + R"(, "buoyancyScale": 0)", R"("position": [0, 3, 0])"), 60);
    CHECK(std::fabs(off.pos.y - (3.0f - 0.5f * 9.81f)) < 0.1f);
    // A lake of 10 x 10 m: a box 50 m away from it falls freely.
    const BoxPose away = run(scene(R"("size": [10, 10])", mass_of(500), b, R"("position": [50, 3, 0])"), 60);
    CHECK(std::fabs(away.pos.y - (3.0f - 0.5f * 9.81f)) < 0.1f);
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
    // Upright is the only stable pose; the 4-point sampling and the drag leave it within a few degrees (the 25 degrees it started at
    // are 8 times that), and the centre at the height of the upright float (0) within 10 cm.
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

TEST_CASE("buoyancy: Buoyancy.water holds a body up only on that water") {
    const std::string lakeB = R"(, { "id": "far", "components": { "Transform": { "position": [100, 0, 0] },
        "Water": { "shape": "plane", "size": [10, 10], "waveHeight": 0 } } })";
    const std::string b = R"("linearDrag": 4)";
    const std::string start = R"("position": [0, 3, 0])";
    const std::string size = R"("size": [10, 10])";
    const std::string box = R"("shape": "box", "size": [2, 1, 2])";
    // Tied to the lake under it: it floats.
    const BoxPose on = run(scene(size, mass_of(500), b + R"(, "water": "lake")", start, box, lakeB), 60 * 12);
    CHECK(std::fabs(on.pos.y) < kRestTol);
    // Tied to a lake 100 m away: the one under it does not count and it falls like in the air (0.1 m: first-order integrator).
    const BoxPose off = run(scene(size, mass_of(500), b + R"(, "water": "far")", start, box, lakeB), 60);
    CHECK(std::fabs(off.pos.y - (3.0f - 0.5f * 9.81f)) < 0.1f);
}

TEST_CASE("buoyancy: explicit points replace the ones of the collider") {
    // Two points at the middle of the box's height (local y 0): each is wet by its depth, so the box floats with those points at
    // depth 0.5 (half its density, draft 1 m), which puts its centre at -0.5, where the corners at the bottom would put it at 0.
    const std::string b = R"("linearDrag": 4, "angularDrag": 4, "points": [[-1, 0, 0], [1, 0, 0]])";
    const BoxPose r = run(scene("", mass_of(500), b, R"("position": [0, 1, 0])"), 60 * 12);
    CHECK(std::fabs(r.pos.y - (-0.5f)) < kRestTol);
}

TEST_CASE("buoyancy: a sphere and a capsule of half the water's density rest with their centre at the surface") {
    const float r = 1.0f;
    const float sphereV = 4.0f / 3.0f * std::numbers::pi_v<float> * r * r * r;
    const std::string b = R"("linearDrag": 4, "angularDrag": 4)";
    const BoxPose sphere = run(scene("", mass_of(500, sphereV) + R"(, "rollWithMotion": false)", b,
                                     R"("position": [0, 2, 0])", R"("shape": "sphere", "radius": 1)"),
                               60 * 14);
    CHECK(std::fabs(sphere.pos.y) < kRestTol);
    // Capsule of radius 0.5 and height 2: volume pi r^2 (h - 2r) + 4/3 pi r^3.
    const float capV = std::numbers::pi_v<float> * 0.25f * 1.0f + 4.0f / 3.0f * std::numbers::pi_v<float> * 0.125f;
    const BoxPose cap = run(scene("", mass_of(500, capV), b, R"("position": [0, 2, 0])",
                                  R"("shape": "capsule", "radius": 0.5, "height": 2)"),
                            60 * 14);
    CHECK(std::fabs(cap.pos.y) < 0.1f);  // (a capsule can lean a little on 4 corner points: 10 cm of its 2 m)
    CHECK(std::fabs(cap.rot.x) < 5.0f);
    CHECK(std::fabs(cap.rot.z) < 5.0f);
}

TEST_CASE("buoyancy: a convex collider floats by the bounds of its model") {
    TempProject p(scene("", mass_of(500), R"("linearDrag": 4, "angularDrag": 4)", R"("position": [0, 2, 0])",
                        R"("shape": "convex", "mesh": "cube.gltf")"));
    p.put("cube.gltf", kCubeGltf);
    // The path is relative to the project: the scene names it with the project's folder in front, so no working directory matters.
    const std::string abs = (p.dir / "cube.gltf").generic_string();
    p.put("scenes/main.scene.json",
          scene("", mass_of(500), R"("linearDrag": 4, "angularDrag": 4)", R"("position": [0, 2, 0])",
                R"("shape": "convex", "mesh": ")" + abs + R"(")"));
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    e.step(60 * 12);
    const Entity box = e.world().find_by_id("box");
    REQUIRE(e.world().alive(box));
    CHECK(std::fabs(e.world().get<Transform>(box)->position.y) <
          0.1f);  // the model is the 2 x 1 x 2 cube: the same float as a box
    e.shutdown();
}

TEST_CASE("buoyancy: the lift of a tiny body in a dense sea is capped at kBuoyancyMaxLift times its weight") {
    // A sea of 20000 kg/m^3 (the most the field takes) lifts a 100 kg/m^3 box with 200 weights; capped at 50 it gains (50 - 1) g dt per step.
    const std::string b = R"("linearDrag": 0, "angularDrag": 0, "waterDensity": 20000)";
    const BoxPose r = run(scene("", mass_of(100), b, R"("position": [0, -1, 0])"), 3);
    const float step = (kBuoyancyMaxLift - 1.0f) * 9.81f / 60.0f;  // m/s gained per step
    CHECK(r.vel.y > 1.5f * step);  // at least a step and a half of it in three (the first step creates the body)
    CHECK(r.vel.y < 3.0f * step * 1.1f);
}

TEST_CASE("buoyancy: a kinematic body is left alone and a locked rotation is not turned") {
    const std::string b = R"("linearDrag": 4, "angularDrag": 4)";
    const std::string box = R"("shape": "box", "size": [2, 1, 2])";
    const BoxPose kin = run(scene("", mass_of(500), b, R"("position": [0, -0.2, 0])", box, "", "kinematic"), 60 * 3);
    CHECK(kin.pos == Vec3{0, -0.2f, 0});
    CHECK(kin.vel == Vec3{});
    // lockRotation: the torque has nothing to turn, so the tilt it started with stays; the body still floats. With the four bottom
    // corners all wet the mean depth is half the draft, so the centre rests at 0.5 - 0.5 cos 25 = 0.047 m.
    const BoxPose locked = run(
        scene("", mass_of(500) + R"(, "lockRotation": true)", b, R"("position": [0, 0.2, 0], "rotation": [0, 0, 25])"),
        60 * 12);
    CHECK(std::fabs(locked.rot.z - 25.0f) < 0.5f);
    CHECK(std::fabs(locked.pos.y - 0.047f) < 0.1f);
}

TEST_CASE("buoyancy: clear() forgets what it counted and read") {
    World world;
    Physics physics;
    ensure_builtin_components();
    physics.init(PhysicsSettings{});
    const Entity lake = world.create("lake", "lake");
    world.add<Water>(lake).waveHeight = 0.0f;
    const Entity box = world.create("box", "box");
    world.get<Transform>(box)->position = {0, -0.2f, 0};
    world.add<Collider3D>(box).size = {2, 1, 2};
    world.add<RigidBody3D>(box).mass = 2000.0f;
    world.add<Buoyancy>(box);
    physics.sync(world);
    BuoyancySystem sys;
    sys.update(world, physics, 1.0 / 60.0);
    CHECK(sys.floating() == 1);
    sys.clear();
    CHECK(sys.floating() == 0);  // a new scene starts from nothing, even before its first step
}

TEST_CASE("buoyancy: an unreadable model warns once per path and is read again when the file changes") {
    // Water of shape mesh whose model is missing: the plane `size` covers (100 x 100), and the model is looked at again later.
    TempProject p(R"({ "format": "factoria.scene/1", "entities": [
      { "id": "pond", "components": { "Transform": {}, "Water": { "shape": "mesh", "mesh": "pond.gltf" } } } ] })");
    p.put("scenes/main.scene.json", R"({ "format": "factoria.scene/1", "entities": [
      { "id": "pond", "components": { "Transform": {}, "Water": { "shape": "mesh", "mesh": ")" +
                                        (p.dir / "pond.gltf").generic_string() + R"(" } } } ] })");
    Engine e;
    std::string err;
    const std::uint64_t seq = log_last_seq();
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    auto at = [&](double x, double z) {
        auto r = e.commands().call("water.sample", Json{{"position", Json::array({x, -1.0, z})}});
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result["covered"].get<bool>();
    };
    CHECK(at(30, 0));  // no model: the whole plane
    CHECK(at(30, 0));  // (asking again does not warn again)
    e.step(60 * 5);
    CHECK(at(30, 0));
    CHECK(buoyancy_warnings(seq, "pond.gltf") == 1);
    // The file appears (20 x 10 m): the next look, within 60 updates, reads it and the footprint shrinks. The file time must differ
    // from the one of a missing file (-1, what fs::modified_time answers), which any real time does.
    p.put("pond.gltf",
          R"({ "asset": { "version": "2.0" }, "scene": 0, "scenes": [ { "nodes": [0] } ], "nodes": [ { "mesh": 0 } ],
      "meshes": [ { "primitives": [ { "attributes": { "POSITION": 0 } } ] } ],
      "buffers": [ { "byteLength": 36, "uri": "data:application/octet-stream;base64,AAAgwQAAAAAAAKDAAAAgQQAAAAAAAKDAAAAAAAAAAAAAAKBA" } ],
      "bufferViews": [ { "buffer": 0, "byteLength": 36 } ],
      "accessors": [ { "bufferView": 0, "componentType": 5126, "count": 3, "type": "VEC3", "min": [-10, 0, -5], "max": [10, 0, 5] } ] })");
    e.step(60 * 2);
    CHECK(at(5, 2));
    CHECK_FALSE(at(30, 0));  // inside the 100 x 100 plane, outside the model
    CHECK_FALSE(at(0, 8));
    CHECK(buoyancy_warnings(seq, "pond.gltf") == 1);
    e.shutdown();
}

TEST_CASE("buoyancy: a model with quantized (normalized short) positions is measured by reading the whole mesh") {
    // A triangle whose POSITION accessor is a normalized SHORT (KHR_mesh_quantization), under a node scaled by 10: the accessor's min/max
    // are stored integers, not metres, so read_gltf_bounds refuses it and bounds_of reads the mesh, which decodes it: 20 x 10 m.
    const std::string model =
        R"({ "asset": { "version": "2.0" }, "extensionsUsed": ["KHR_mesh_quantization"], "extensionsRequired": ["KHR_mesh_quantization"],
      "scene": 0, "scenes": [ { "nodes": [0] } ], "nodes": [ { "mesh": 0, "scale": [10, 10, 10] } ],
      "meshes": [ { "primitives": [ { "attributes": { "POSITION": 0 } } ] } ],
      "buffers": [ { "byteLength": 24, "uri": "data:application/octet-stream;base64,AYAAAADAAAD/fwAAAMAAAAAAAAAAQAAA" } ],
      "bufferViews": [ { "buffer": 0, "byteLength": 24, "byteStride": 8 } ],
      "accessors": [ { "bufferView": 0, "componentType": 5122, "normalized": true, "count": 3, "type": "VEC3",
                       "min": [-32767, 0, -16384], "max": [32767, 0, 16384] } ] })";
    TempProject p(R"({ "format": "factoria.scene/1", "entities": [] })");
    p.put("pond.gltf", model);
    const std::string path = (p.dir / "pond.gltf").generic_string();
    p.put("scenes/main.scene.json", R"({ "format": "factoria.scene/1", "entities": [
      { "id": "pond", "components": { "Transform": {}, "Water": { "shape": "mesh", "mesh": ")" +
                                        path + R"(" } } } ] })");
    // The fast path says why it cannot read the file, and the full read does decode it.
    auto fast = read_gltf_bounds(path);
    REQUIRE_FALSE(fast.ok());
    CHECK(fast.error().message.find("not float32") != std::string::npos);
    auto full = read_gltf_mesh(path);
    REQUIRE_MESSAGE(full.ok(), full.error().message);
    CHECK(full.value().data.bmax.x == doctest::Approx(10.0f).epsilon(0.01));
    CHECK(full.value().data.bmax.z == doctest::Approx(5.0f).epsilon(0.01));

    Engine e;
    std::string err;
    const std::uint64_t seq = log_last_seq();
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    auto at = [&](double x, double z) {
        auto r = e.commands().call("water.sample", Json{{"position", Json::array({x, -1.0, z})}});
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result["covered"].get<bool>();
    };
    CHECK(at(5, 2));
    CHECK_FALSE(at(30, 0));  // inside the 100 x 100 plane of `size`, outside the model: the bounds were read
    CHECK_FALSE(at(0, 8));
    CHECK(buoyancy_warnings(seq, "pond.gltf") == 0);
    e.shutdown();
}

TEST_CASE("playable profile: the spline meshes are never looked at") {
    if (kFeaturesFixed) return;  // a tree built with a fixed profile cannot switch it
    const std::string sceneText = R"({ "format": "factoria.scene/1", "entities": [
      { "id": "thing", "components": { "Transform": {} } } ] })";
    {
        TempProject p(sceneText);
        Engine e;
        std::string err;
        REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
        e.step(30);
        CHECK(e.runtime_impl().splineMeshes.calls() >
              0);  // the full player looks every step: the check below means something
        e.shutdown();
    }
    ProfileScope scope(FeatureSet::playable());
    REQUIRE(scope.set);
    {
        TempProject p(sceneText);
        Engine e;
        std::string err;
        REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
        e.step(30);
        CHECK(e.runtime_impl().splineMeshes.calls() == 0);  // Mesh3D is not in the small player
        e.shutdown();
    }
}
