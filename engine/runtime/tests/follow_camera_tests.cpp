// The FollowCamera component through the whole engine (docs/VEHICLES_CAMERA.md): where it stands, what it does at speed,
// at a teleport and at a wall.
#include <doctest.h>

#include <cmath>
#include <filesystem>
#include <fstream>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/scene/components.h"
#include "fa/scene/follow_camera.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

Json vec(double x, double y, double z) { return Json::array({x, y, z}); }

Json camera_node(const Json& fields = Json::object()) {
    Json follow = Json::object({{"target", "hero"}});
    follow.update(fields);
    return Json::object({{"id", "cam"},
                         {"components", Json::object({{"Transform", Json::object()},
                                                      {"Camera", Json::object({{"projection", "perspective"},
                                                                               {"fov", 60}})},
                                                      {"FollowCamera", follow}})}});
}

Json hero_node(double z = 0.0) {
    return Json::object({{"id", "hero"},
                         {"components", Json::object({{"Transform", Json::object({{"position", vec(0, 0, z)}})}})}});
}

struct Game {
    stdfs::path dir = fs::make_temp_dir("fa_follow_camera").value();
    Engine e;
    explicit Game(const std::vector<Json>& entities) {
        Json list = Json::array();
        for (const Json& node : entities) list.push_back(node);
        put("factoria.json", R"({"format": "factoria.project/1", "name": "Follow Test", "id": "com.example.follow",
  "mainScene": "scenes/main.scene.json", "physics": { "fixedHz": 60 }})");
        put("scenes/main.scene.json", Json::object({{"format", "factoria.scene/1"}, {"entities", list}}).dump());
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.graphics = false;
        c.hotReload = false;
        std::string err;
        REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    }
    ~Game() {
        e.shutdown();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void put(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    Transform& transform(const std::string& id) {
        const Entity x = e.world().find_by_id(id);
        REQUIRE_MESSAGE(e.world().alive(x), id);
        return *e.world().get<Transform>(x);
    }
    Vec3 gap() { return transform("cam").position - transform("hero").position; }
    // Moves the target by `step` and runs one fixed step.
    void move(Vec3 step) {
        transform("hero").position = transform("hero").position + step;
        e.step(1);
    }
};

}  // namespace

TEST_CASE("follow camera: it stands at its offset, keeps the distance at a steady speed and lets the target pull ahead") {
    Game g({hero_node(), camera_node(Json::object({{"lookAhead", 0}, {"speedFov", 20}, {"speedFovAt", 12}}))});
    g.e.step(2);
    CHECK(g.gap().x == doctest::Approx(0.0).epsilon(0.001));
    CHECK(g.gap().y == doctest::Approx(2.2));
    CHECK(g.gap().z == doctest::Approx(6.0));
    CHECK(g.transform("cam").rotation.x < -5.0f);  // looking down at the target

    float farthest = 0.0f;
    for (int i = 0; i < 30; ++i) {
        g.move({0, 0, -0.2f});  // from rest to 12 m/s at once
        farthest = std::max(farthest, g.gap().z);
    }
    CHECK(farthest > 6.3f);
    for (int i = 0; i < 120; ++i) g.move({0, 0, -0.2f});
    float low = 1e9f, high = -1e9f;
    for (int i = 0; i < 60; ++i) {
        g.move({0, 0, -0.2f});
        low = std::min(low, g.gap().z);
        high = std::max(high, g.gap().z);
    }
    CHECK(low == doctest::Approx(6.0).epsilon(0.005));
    CHECK(high - low < 0.005f);  // no jitter
    const Camera& camera = *g.e.world().get<Camera>(g.e.world().find_by_id("cam"));
    CHECK(camera.fov == doctest::Approx(80.0).epsilon(0.02));

    // A teleport: it is there at once, with no swing.
    g.transform("hero").position = {500, 3, 40};
    g.e.step(1);
    CHECK(g.gap().x == doctest::Approx(0.0).epsilon(0.01));
    CHECK(g.gap().y == doctest::Approx(2.2).epsilon(0.02));
    CHECK(g.gap().z == doctest::Approx(6.0).epsilon(0.02));
}

TEST_CASE("follow camera: chase comes round behind, orbit and fixed stay where they are told") {
    Game g({hero_node(), camera_node()});
    g.e.step(2);
    g.transform("hero").rotation.y = 90.0f;  // facing -X
    g.e.step(3);
    CHECK(g.gap().z > 3.0f);  // not at once
    g.e.step(180);
    CHECK(g.gap().x == doctest::Approx(6.0).epsilon(0.02));
    CHECK(std::fabs(g.gap().z) < 0.1f);

    for (const char* mode : {"orbit", "fixed"}) {
        CAPTURE(mode);
        Game other({hero_node(), camera_node(Json::object({{"mode", mode}}))});
        other.e.step(2);
        other.transform("hero").rotation.y = 90.0f;
        other.e.step(60);
        CHECK(other.gap().z == doctest::Approx(6.0));
    }
    Game round({hero_node(), camera_node(Json::object({{"mode", "orbit"}, {"yaw", 90}, {"pitch", 45},
                                                      {"offset", vec(0, 0, 10)}}))});
    round.e.step(2);
    CHECK(round.gap().x == doctest::Approx(7.071).epsilon(0.01));
    CHECK(round.gap().y == doctest::Approx(7.071).epsilon(0.01));
}

TEST_CASE("follow camera: it never goes through a wall, and goes back out once it is past") {
    const Json wall = Json::object(
        {{"id", "wall"},
         {"components", Json::object({{"Transform", Json::object({{"position", vec(0, 2, 0)}})},
                                      {"Collider3D", Json::object({{"shape", "box"}, {"size", vec(20, 8, 0.5)}})}})}});
    Game g({hero_node(-10.0), camera_node(), wall});
    g.e.step(2);
    CHECK(g.gap().z == doctest::Approx(6.0));
    float before = g.transform("cam").position.z, jump = 0.0f;
    for (int i = 0; i < 160; ++i) {
        g.move({0, 0, 0.05f});  // backing towards the wall at 3 m/s
        const float z = g.transform("cam").position.z;
        CHECK(z <= -0.45f);
        jump = std::max(jump, std::fabs(z - before));
        before = z;
    }
    CHECK(jump < 0.3f);  // it comes in, it does not pop
    CHECK(g.gap().z < 2.0f);
    for (int i = 0; i < 240; ++i) g.move({0, 0, -0.05f});
    CHECK(g.gap().z == doctest::Approx(6.0).epsilon(0.02));
}

TEST_CASE("follow camera: it moves the camera alone, and stays put without a target") {
    Game g({hero_node(), camera_node(Json::object({{"target", ""}}))});
    g.e.step(5);
    CHECK(g.transform("cam").position.z == 0.0f);
    CHECK(g.transform("hero").position.z == 0.0f);
}
