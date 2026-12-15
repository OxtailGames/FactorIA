// M110 P1b: the SplineFollower system (once, loop, pingPong, orient, startDistance, kinematic bodies, a spline edited or destroyed
// mid-run, replay determinism) and the spline.info / spline.sample / spline.nearest commands, through the whole engine.
#include <doctest.h>

#include <cmath>
#include <filesystem>
#include <fstream>

#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/internal/engine_impl.h"
#include "fa/scene/components.h"
#include "fa/scene/spline.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1", "name": "Spline Test", "id": "com.example.splines", "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" }, "physics": { "fixedHz": 60, "pixelsPerMeter": 100 }
})";

// The rail: 100 m along +X at the origin (the spline entity may be moved with `railTransform`). `rider` is the follower.
std::string
scene_of(const std::string& follower, const std::string& riderExtra = "",
         const std::string& railComponents = R"("Spline": { "points": [{"position":[0,0,0]},{"position":[100,0,0]}] })",
         const std::string& railTransform = R"({})", const std::string& gravity = "[0, 0, 0]",
         const std::string& more = "") {
    return R"({ "format": "factoria.scene/1", "settings": { "gravity3D": )" + gravity + R"( },
  "entities": [
    { "id": "rail", "components": { "Transform": )" +
           railTransform + R"(, )" + railComponents + R"( } },
    { "id": "rider", "components": { "Transform": { "position": [0, 5, 0] }, "SplineFollower": )" +
           follower + R"( )" + riderExtra + R"( } })" + more + R"(
  ] })";
}

struct Rig {
    stdfs::path dir;
    Engine e;
    explicit Rig(const std::string& scene) {
        dir = fs::make_temp_dir("fa_spline_test").value();
        put("factoria.json", kProject);
        put("scenes/main.scene.json", scene);
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.graphics = false;  // pure logic: no GPU (two headless GL engines alive at once on one thread fail on Mesa)
        c.hotReload = false;
        std::string err;
        REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    }
    ~Rig() {
        e.shutdown();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void put(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    Entity rider() { return e.world().find_by_id("rider"); }
    const SplineFollower& follower() { return *e.world().get<SplineFollower>(rider()); }
    Vec3 pos() { return e.world().world_matrix(rider()).translation(); }
    Vec3 dir_of(Vec3 local) { return normalize(e.world().world_matrix(rider()).transform_dir(local)); }
    Json call(const char* name, Json args) {
        auto r = e.commands().call(name, std::move(args));
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result;
    }
    Json fail(const char* name, Json args) {
        auto r = e.commands().call(name, std::move(args));
        REQUIRE_FALSE(r.ok);
        return r.error;
    }
    std::string hash() { return call("game.state_hash", Json::object())["hash"].get<std::string>(); }
};

}  // namespace

TEST_CASE("spline follower: once moves speed*dt per step, takes startDistance on the first step and stops at the end") {
    Rig r(scene_of(R"({ "spline": "rail", "speed": 6, "mode": "once", "startDistance": 30 })"));
    r.e.step(1);  // the first step puts the follower at startDistance
    CHECK(r.follower().distance == doctest::Approx(30.0f));
    CHECK(r.pos().x == doctest::Approx(30.0f).epsilon(1e-4));
    CHECK(r.pos().y == doctest::Approx(0.0f).epsilon(1e-4));  // the Transform's own y is replaced by the spline's
    r.e.step(60);                                             // one second at 6 m/s
    CHECK(r.follower().distance == doctest::Approx(36.0f).epsilon(1e-4));
    CHECK(r.pos().x == doctest::Approx(36.0f).epsilon(1e-4));
    r.e.step(1200);  // far past the end: stops there and is not playing
    CHECK(r.follower().distance == doctest::Approx(100.0f));
    CHECK_FALSE(r.follower().playing);
    CHECK(r.pos().x == doctest::Approx(100.0f).epsilon(1e-4));
}

TEST_CASE("spline follower: loop wraps on an open spline and on a closed one") {
    Rig r(scene_of(R"({ "spline": "rail", "speed": 600, "mode": "loop" })"));  // 10 m per step
    r.e.step(1);
    for (int i = 1; i <= 25; ++i) {
        r.e.step(1);
        CHECK(r.follower().distance == doctest::Approx(float(std::fmod(10.0 * i, 100.0))).epsilon(1e-3).scale(1.0f));
    }
    Rig c(scene_of(
        R"({ "spline": "rail", "speed": 12, "mode": "loop" })", "",
        R"("Spline": { "closed": true, "points": [{"position":[0,0,0],"mode":"corner"},{"position":[10,0,0],"mode":"corner"},{"position":[10,0,10],"mode":"corner"},{"position":[0,0,10],"mode":"corner"}] })"));
    c.e.step(1);
    c.e.step(300);  // 60 m on a loop of 40 m
    CHECK(c.follower().distance == doctest::Approx(20.0f).epsilon(1e-3));
}

TEST_CASE("spline follower: pingPong reflects the overshoot and reverses direction") {
    Rig r(scene_of(R"({ "spline": "rail", "speed": 600, "mode": "pingPong", "startDistance": 5 })"));
    r.e.step(1);
    r.e.step(10);  // 5 + 100 = 105 -> 95 coming back
    CHECK(r.follower().distance == doctest::Approx(95.0f).epsilon(1e-3));
    CHECK(r.follower().direction == -1);
    r.e.step(10);  // 95 - 100 = -5 -> 5, forwards again
    CHECK(r.follower().distance == doctest::Approx(5.0f).epsilon(1e-3));
    CHECK(r.follower().direction == 1);
    CHECK(r.pos().x == doctest::Approx(5.0f).epsilon(1e-3));
}

TEST_CASE("spline follower: a negative speed goes backwards, and playing false stands still") {
    Rig r(scene_of(R"({ "spline": "rail", "speed": -60, "mode": "once", "startDistance": 50 })"));
    r.e.step(1);
    r.e.step(30);  // half a second at -60 m/s
    CHECK(r.follower().distance == doctest::Approx(20.0f).epsilon(1e-3));
    r.e.world().get<SplineFollower>(r.rider())->playing = false;
    r.e.step(10);
    CHECK(r.follower().distance == doctest::Approx(20.0f).epsilon(1e-3));
    CHECK(r.pos().x == doctest::Approx(20.0f).epsilon(1e-3));
}

TEST_CASE("spline follower: orient none keeps the rotation, tangent faces the curve, tangentAndRoll banks it") {
    const std::string rolled =
        R"("Spline": { "points": [{"position":[0,0,0],"roll":90},{"position":[100,0,0],"roll":90}] })";
    {
        Rig r(scene_of(R"({ "spline": "rail", "speed": 1, "orient": "none" })", "", rolled));
        r.e.world().get<Transform>(r.rider())->rotation = {0, 33, 0};
        r.e.step(5);
        CHECK(r.e.world().get<Transform>(r.rider())->rotation.y == doctest::Approx(33.0f));
    }
    {
        Rig r(scene_of(R"({ "spline": "rail", "speed": 1, "orient": "tangent" })", "", rolled));
        r.e.step(5);
        const Vec3 fwd = r.dir_of({0, 0, -1}), up = r.dir_of({0, 1, 0});
        CHECK(fwd.x == doctest::Approx(1.0f).epsilon(1e-3));
        CHECK(up.y == doctest::Approx(1.0f).epsilon(1e-3));  // the roll is left out
    }
    {
        Rig r(scene_of(R"({ "spline": "rail", "speed": 1, "orient": "tangentAndRoll" })", "", rolled));
        r.e.step(5);
        const Vec3 fwd = r.dir_of({0, 0, -1}), up = r.dir_of({0, 1, 0});
        CHECK(fwd.x == doctest::Approx(1.0f).epsilon(1e-3));
        CHECK(up.z == doctest::Approx(1.0f).epsilon(1e-3));  // positive roll turns up towards right (+Z when going +X)
    }
}

TEST_CASE("spline follower: the offset is in the frame of the curve; the spline's own Transform carries the path") {
    Rig r(scene_of(R"({ "spline": "rail", "speed": 0, "offset": [2, 3, 4], "startDistance": 10 })", "",
                   R"("Spline": { "points": [{"position":[0,0,0]},{"position":[100,0,0]}] })",
                   R"({ "position": [0, 0, 100] })"));
    r.e.step(2);
    // along +X: right = +Z, up = +Y, along = +X
    CHECK(r.pos().x == doctest::Approx(14.0f).epsilon(1e-4));
    CHECK(r.pos().y == doctest::Approx(3.0f).epsilon(1e-4));
    CHECK(r.pos().z == doctest::Approx(102.0f).epsilon(1e-4));
}

TEST_CASE("spline follower: a 2D spline turns the rotation about Z only and keeps the layer") {
    Rig r(scene_of(R"({ "spline": "rail", "speed": 1, "orient": "tangent" })", "",
                   R"("Spline": { "space": "2d", "points": [{"position":[0,0]},{"position":[0,50]}] })"));
    r.e.world().get<Transform>(r.rider())->position = {0, 0, 7};
    r.e.step(5);
    CHECK(r.e.world().get<Transform>(r.rider())->rotation.z == doctest::Approx(90.0f).epsilon(1e-3));
    CHECK(r.pos().z == doctest::Approx(7.0f));
    CHECK(r.pos().y > 0.0f);
}

TEST_CASE("spline follower: a kinematic body is driven by velocity (not teleported) and carries what stands on it") {
    const std::string body =
        R"(, "RigidBody3D": { "type": "kinematic" }, "Collider3D": { "shape": "box", "size": [4, 0.5, 4] })";
    const std::string crate =
        R"(,{ "id": "crate", "components": { "Transform": { "position": [0, 0.8, 0] }, "RigidBody3D": { "type": "dynamic" },
                                             "Collider3D": { "shape": "box", "size": [1, 1, 1] } } })";
    Rig r(scene_of(R"({ "spline": "rail", "speed": 6 })", body,
                   R"("Spline": { "points": [{"position":[0,0,0]},{"position":[100,0,0]}] })", "{}", "[0, -9.8, 0]",
                   crate));
    r.e.step(2);  // the first step teleports to the start, the next ones drive
    const RigidBody3D& rb = *r.e.world().get<RigidBody3D>(r.rider());
    CHECK(rb.velocity.x == doctest::Approx(6.0f).epsilon(0.02));
    CHECK(std::fabs(rb.velocity.y) < 0.05f);
    const float x0 = r.pos().x;
    r.e.step(60);
    CHECK(r.pos().x - x0 == doctest::Approx(6.0f).epsilon(0.05));
    const Entity crateEntity = r.e.world().find_by_id("crate");
    CHECK(r.e.world().world_matrix(crateEntity).translation().x > 3.0f);  // carried along (it started at x = 0)
}

TEST_CASE("spline follower: the same scene gives the same state hash, and the follower state is part of it") {
    const std::string scene =
        scene_of(R"({ "spline": "rail", "speed": 7.3, "mode": "pingPong", "orient": "tangentAndRoll" })");
    Rig a(scene), b(scene);
    a.e.step(200);
    b.e.step(200);
    CHECK(a.hash() == b.hash());
    const std::string before = a.hash();
    a.e.world().get<SplineFollower>(a.rider())->distance += 1.0f;  // the runtime field alone changes the hash
    CHECK(a.hash() != before);
}

TEST_CASE("spline follower: a spline edited mid-run is followed again, a destroyed one stops the follower") {
    Rig r(scene_of(R"({ "spline": "rail", "speed": 60, "mode": "loop" })"));
    r.e.step(10);
    CHECK(r.pos().x > 5.0f);
    CHECK(r.call("spline.info", Json{{"entity", "rail"}})["length"].get<double>() == doctest::Approx(100.0));
    r.call("scene.set_component",
           Json{{"id", "rail"},
                {"component", "Spline"},
                {"fields", Json{{"points", Json::parse(R"([{"position":[0,0,0]},{"position":[0,0,40]}])")}}}});
    CHECK(r.call("spline.info", Json{{"entity", "rail"}})["length"].get<double>() == doctest::Approx(40.0));
    r.e.step(5);
    CHECK(r.pos().x == doctest::Approx(0.0f).epsilon(1e-3));  // the new curve runs along +Z
    CHECK(r.pos().z > 0.0f);
    const Vec3 stopped = [&] {
        r.e.world().destroy(r.e.world().find_by_id("rail"));
        r.e.step(2);
        return r.pos();
    }();
    r.e.step(30);
    CHECK(r.pos() == stopped);
}

TEST_CASE(
    "spline follower: a follower whose spline is missing does nothing, and a scene load starts it from startDistance") {
    Rig r(scene_of(R"({ "spline": "nobody", "speed": 6 })"));
    r.e.step(5);
    CHECK(r.pos().y == doctest::Approx(5.0f));
    CHECK(r.follower().distance == 0.0f);
}

TEST_CASE(
    "spline follower: a once follower that stands (speed 0) keeps playing, and starts when a script raises the speed") {
    Rig r(scene_of(R"({ "spline": "rail", "speed": 0 })"));
    r.e.step(10);
    CHECK(r.follower().playing);
    CHECK(r.follower().distance == 0.0f);
    r.e.world().get<SplineFollower>(r.rider())->speed = 6.0f;
    r.e.step(60);
    CHECK(r.follower().distance == doctest::Approx(6.0f).epsilon(0.02));
    CHECK(r.follower().playing);
    // at the end it stops only when it moves into it
    Rig end(scene_of(R"({ "spline": "rail", "speed": 0, "startDistance": 100 })"));
    end.e.step(5);
    CHECK(end.follower().playing);
    end.e.world().get<SplineFollower>(end.rider())->speed = 5.0f;
    end.e.step(2);
    CHECK_FALSE(end.follower().playing);
}

TEST_CASE("spline follower: a scene reload starts a follower mid-path again from startDistance") {
    Rig r(scene_of(R"({ "spline": "rail", "speed": 6, "startDistance": 10 })"));
    r.e.step(31);
    CHECK(r.follower().distance > 12.0f);
    r.e.reload_scene();
    r.e.step(1);
    CHECK(r.follower().distance == doctest::Approx(10.0f).epsilon(1e-3));  // the first step: startDistance, no movement
    CHECK(r.pos().x == doctest::Approx(10.0f).epsilon(1e-3));
    r.e.step(10);
    CHECK(r.follower().distance == doctest::Approx(11.0f).epsilon(0.02));
    // the curve cache of the old world is gone with it
    CHECK(r.e.world().get<SplineFollower>(r.rider())->direction == 1);
}

TEST_CASE("spline follower: more splines in use than the cache keeps are all kept, never built again and again") {
    std::string more;  // 70 rails and, on other entities, a follower for each (a follower writes its own Transform)
    for (int i = 0; i < 70; ++i) {
        const std::string n = std::to_string(i);
        more +=
            R"(,{ "id": "r)" + n +
            R"(", "components": { "Transform": {}, "Spline": { "points": [{"position":[0,0,0]},{"position":[10,0,)" +
            n + R"(]}] } } },{ "id": "f)" + n +
            R"(", "components": { "Transform": {}, "SplineFollower": { "spline": "r)" + n + R"(", "speed": 1 } } })";
    }
    Rig r(scene_of(R"({ "spline": "rail", "speed": 1 })", "",
                   R"("Spline": { "points": [{"position":[0,0,0]},{"position":[100,0,0]}] })", "{}", "[0, 0, 0]",
                   more));
    r.e.step(3);
    const std::uint64_t built = r.e.runtime_impl().splines.builds();
    CHECK(r.e.runtime_impl().splines.cached_curves() >= 70);
    r.e.step(30);
    CHECK(r.e.runtime_impl().splines.builds() == built);
}

TEST_CASE("spline commands: info, sample by distance, list and step, in local and world space") {
    Rig r(scene_of(R"({ "spline": "rail", "speed": 0 })", "",
                   R"("Spline": { "points": [{"position":[0,0,0],"width":6},{"position":[100,0,0]}] })",
                   R"({ "position": [10, 0, 0], "rotation": [0, 90, 0] })"));
    Json info = r.call("spline.info", Json{{"entity", "rail"}});
    CHECK(info["length"].get<double>() == doctest::Approx(100.0));
    CHECK(info["closed"] == false);
    CHECK(info["space"] == "3d");
    CHECK(info["points"] == 2);
    CHECK(info["bounds"]["max"][0].get<double>() == doctest::Approx(100.0));
    Json wb = r.call("spline.info", Json{{"entity", "rail"}, {"space", "world"}});
    CHECK(wb["bounds"]["max"][0].get<double>() == doctest::Approx(10.0));  // turned 90 degrees about Y: along -Z
    CHECK(wb["bounds"]["min"][2].get<double>() == doctest::Approx(-100.0));

    Json s = r.call("spline.sample", Json{{"entity", "rail"}, {"distance", 25}});
    REQUIRE(s["samples"].size() == 1);
    CHECK(s["samples"][0]["position"][0].get<double>() == doctest::Approx(25.0));
    CHECK(s["samples"][0]["tangent"][0].get<double>() == doctest::Approx(1.0));
    CHECK(s["samples"][0]["width"].get<double>() ==
          doctest::Approx(5.5));  // 6 -> 4 over the curve, a quarter of the way
    Json w = r.call("spline.sample", Json{{"entity", "rail"}, {"distance", 25}, {"space", "world"}});
    CHECK(w["samples"][0]["position"][0].get<double>() == doctest::Approx(10.0));
    CHECK(w["samples"][0]["position"][2].get<double>() == doctest::Approx(-25.0));
    CHECK(w["samples"][0]["tangent"][2].get<double>() == doctest::Approx(-1.0));
    CHECK(w["samples"][0]["distance"].get<double>() == doctest::Approx(25.0));

    Json list = r.call("spline.sample", Json{{"entity", "rail"}, {"distances", Json::parse("[0, 50, 500, -3]")}});
    REQUIRE(list["samples"].size() == 4);
    CHECK(list["samples"][2]["distance"].get<double>() == doctest::Approx(100.0));  // clamped
    CHECK(list["samples"][3]["distance"].get<double>() == doctest::Approx(0.0));
    Json st = r.call("spline.sample", Json{{"entity", "rail"}, {"step", 30}});
    REQUIRE(st["samples"].size() == 5);  // 0, 30, 60, 90 and the end
    CHECK(st["samples"][4]["distance"].get<double>() == doctest::Approx(100.0));
}

TEST_CASE("spline commands: nearest in local and world space, with a window") {
    Rig r(scene_of(R"({ "spline": "rail", "speed": 0 })", "",
                   R"("Spline": { "points": [{"position":[0,0,0]},{"position":[100,0,0]}] })",
                   R"({ "position": [0, 0, 50] })"));
    Json n = r.call("spline.nearest", Json{{"entity", "rail"}, {"point", Json::parse("[30, 4, 3]")}});
    CHECK(n["distance"].get<double>() == doctest::Approx(30.0));
    CHECK(n["squaredDistance"].get<double>() == doctest::Approx(25.0));
    CHECK(n["position"][0].get<double>() == doctest::Approx(30.0));
    Json w =
        r.call("spline.nearest", Json{{"entity", "rail"}, {"point", Json::parse("[30, 4, 53]")}, {"space", "world"}});
    CHECK(w["distance"].get<double>() == doctest::Approx(30.0));
    CHECK(w["squaredDistance"].get<double>() == doctest::Approx(25.0));
    CHECK(w["position"][2].get<double>() == doctest::Approx(50.0));
    Json win = r.call("spline.nearest",
                      Json{{"entity", "rail"}, {"point", Json::parse("[30, 0, 0]")}, {"from", 60}, {"to", 80}});
    CHECK(win["distance"].get<double>() == doctest::Approx(60.0));
}

TEST_CASE("spline commands: errors say what is wrong and how to fix it") {
    Rig r(scene_of(R"({ "spline": "rail", "speed": 0 })"));
    Json noSpline = r.fail("spline.info", Json{{"entity", "rider"}});
    CHECK(noSpline.dump().find("no Spline component") != std::string::npos);
    CHECK(noSpline.dump().find("rail") != std::string::npos);  // did you mean
    Json missing = r.fail("spline.info", Json{{"entity", "ral"}});
    CHECK(missing.dump().find("rail") != std::string::npos);
    CHECK(r.fail("spline.sample", Json{{"entity", "rail"}}).dump().find("one of") != std::string::npos);
    CHECK(r.fail("spline.sample", Json{{"entity", "rail"}, {"distance", 1}, {"step", 1}}).dump().find("alternatives") !=
          std::string::npos);
    CHECK(r.fail("spline.sample", Json{{"entity", "rail"}, {"step", 0.001}}).dump().find("samples") !=
          std::string::npos);
    CHECK(
        r.fail("spline.sample", Json{{"entity", "rail"}, {"distance", 1}, {"space", "global"}}).dump().find("local") !=
        std::string::npos);
    CHECK(r.fail("spline.nearest", Json{{"entity", "rail"}, {"point", Json::parse("[1]")}}).dump().find("point") !=
          std::string::npos);
    CHECK(r.fail("spline.sample", Json{{"entity", "rail"}, {"distances", Json::parse("[1, \"x\"]")}})
              .dump()
              .find("/distances/1") != std::string::npos);
    for (const char* name : {"spline.info", "spline.sample", "spline.nearest"}) {
        const CommandInfo* info = r.e.commands().info(name);
        REQUIRE(info != nullptr);
        CHECK(info->readOnly);
        CHECK(info->description.find("Example") != std::string::npos);
    }
}
