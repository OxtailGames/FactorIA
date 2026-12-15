// The cover map of the precipitation through the whole engine: a static box over part of the ground keeps the rain off the cells under
// it (weather.covered says so), a body that moves is not a roof, and the drops under the box die (fa/scene/precipitation.h,
// fa/runtime/weather_cover.h).
#include <doctest.h>

#include <cmath>
#include <filesystem>
#include <fstream>

#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/scene/particle_store.h"
#include "fa/scene/precipitation.h"
#include "fa/scene/weather.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1", "name": "Cover Test", "id": "com.example.cover", "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" }, "physics": { "fixedHz": 60, "pixelsPerMeter": 100 }
})";

// A camera at (0, 2, 0); a static roof, 6 x 0.5 x 6 m, over x and z in [1, 7] with its underside at y = 5.75; a crate that is not
// static over x in [-7, -5] at y = 4; a trigger volume over x in [-7, -5], z in [9, 11].
const char* kScene = R"({
  "format": "factoria.scene/1",
  "settings": { "gravity3D": [0, 0, 0] },
  "entities": [
    { "id": "cam", "components": { "Transform": { "position": [0, 2, 0] }, "Camera": { "projection": "perspective" } } },
    { "id": "sky", "components": { "Weather": { "state": "rain", "transition": 0 } } },
    { "id": "roof", "components": { "Transform": { "position": [4, 6, 4] }, "RigidBody3D": { "type": "static" },
                                    "Collider3D": { "shape": "box", "size": [6, 0.5, 6] } } },
    { "id": "crate", "components": { "Transform": { "position": [-6, 4, 0] }, "RigidBody3D": { "type": "dynamic", "gravityScale": 0 },
                                     "Collider3D": { "shape": "box", "size": [2, 1, 2] } } },
    { "id": "zone", "components": { "Transform": { "position": [-6, 4, 10] }, "RigidBody3D": { "type": "static" },
                                    "Collider3D": { "shape": "box", "size": [2, 1, 2], "isTrigger": true } } }
  ]
})";

struct TempProject {
    stdfs::path dir;
    explicit TempProject(const char* scene = kScene) {
        dir = fs::make_temp_dir("fa_cover_test").value();
        put("factoria.json", kProject);
        put("scenes/main.scene.json", scene);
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

Json covered(Engine& e, double x, double y, double z) {
    auto r = e.commands().call("weather.covered", Json{{"x", x}, {"y", y}, {"z", z}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    return r.result;
}

}  // namespace

TEST_CASE("weather cover: a static roof covers the cells under it and the open and moving things do not") {
    TempProject p;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);

    const CommandInfo* info = e.commands().info("weather.covered");
    REQUIRE(info != nullptr);
    CHECK(info->readOnly);
    CHECK(info->description.find("Example") != std::string::npos);
    for (auto it = info->inputSchema["properties"].begin(); it != info->inputSchema["properties"].end(); ++it)
        CHECK_MESSAGE(it.value().contains("description"), it.key());

    // Before the first steps the map has measured nothing.
    CHECK(covered(e, 4, 1, 4)["known"] == false);

    e.step(60);  // a full pass of the 1024 cells is 16 steps of 64 rays
    Json under = covered(e, 4.0, 1.0, 4.0);
    CHECK(under["known"] == true);
    CHECK(under["covered"] == true);
    CHECK(under["roofY"].get<double>() == doctest::Approx(5.75).epsilon(0.01));
    CHECK(covered(e, 4.0, 5.9, 4.0)["covered"] == false);  // above the underside of the roof
    CHECK(covered(e, 7.5, 1.0, 4.0)["covered"] == false);  // a cell beside the roof
    Json open = covered(e, 12.0, 1.0, -9.0);
    CHECK(open["known"] == true);
    CHECK(open["covered"] == false);
    CHECK(open["roofY"].is_null());
    CHECK(covered(e, -6.0, 1.0, 0.0)["covered"] == false);   // a crate that can move is not a roof
    CHECK(covered(e, -6.0, 1.0, 10.0)["covered"] == false);  // nor is a trigger volume
    CHECK(covered(e, 100.0, 1.0, 0.0)["known"] == false);    // far from the camera: not in the map

    // The drops under the roof die on it; in the open they fall past its height.
    World& w = e.world();
    const Entity em = w.find_by_id("weatherPrecipitation");
    REQUIRE(w.alive(em));
    const ParticleEmitterState* st = w.particles().find(em);
    REQUIRE(st != nullptr);
    int under_roof = 0, outside = 0;
    for (int i = 0; i < 90; ++i) {
        e.step(1);
        st = w.particles().find(em);
        for (const Particle& d : st->sim.particles) {
            if (d.pos.x > 1.2f && d.pos.x < 6.8f && d.pos.z > 1.2f && d.pos.z < 6.8f) {
                ++under_roof;
                CHECK(d.pos.y >= 5.75f);
            } else if (d.pos.y < 5.0f) {
                ++outside;
            }
        }
    }
    CHECK(under_roof > 50);  // drops did fall over the roof (they were checked above it)
    CHECK(outside > 50);     // and the ones beside it fell down to the camera's height and below
    e.shutdown();
}

TEST_CASE("weather cover: the errors teach, and a scene with no Weather has no map and no emitter") {
    TempProject p(R"({ "format": "factoria.scene/1", "entities": [
        { "id": "cam", "components": { "Transform": {}, "Camera": { "projection": "perspective" } } },
        { "id": "roof", "components": { "Transform": { "position": [0, 4, 0] }, "RigidBody3D": { "type": "static" },
                                        "Collider3D": { "shape": "box", "size": [6, 0.5, 6] } } } ] })");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    e.step(60);
    const Json r = covered(e, 0, 1, 0);
    CHECK(r["known"] == false);
    CHECK(r["covered"] == false);
    CHECK_FALSE(e.world().alive(e.world().find_by_id("weatherPrecipitation")));
    CHECK_FALSE(weather_store(e.world()).precip.cover.active());
    auto bad = e.commands().call("weather.covered", Json{{"x", 1}, {"y", 2}});
    CHECK_FALSE(bad.ok);
    e.shutdown();
}
