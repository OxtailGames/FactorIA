// Root motion through the running engine (docs/animation/ANIMATION_3D_MOTION.md, "Root motion"): a CharacterController3D walks the distance of
// the clip on flat ground and stops at a wall, a plain entity moves along its own heading and turns, a dynamic body gets the clip's speed.
#include <cmath>
#include <filesystem>
#include <string>
#include <vector>

#include "doctest.h"
#include "fa/core/features.h"
#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/scene/animation.h"
#include "fa/scene/components.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

// A .glb with only a skeleton: hips > head (the head 1.6 m up) and a skin over the two.
// `nested`: an "Armature" node turned 90 degrees about +Y over the hips, so the root bone has a parent (rootChain of two).
std::string skeleton_glb(bool nested = false) {
    const std::string json = nested ? R"({"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0]}],"nodes":[
      {"name":"Armature","rotation":[0,0.7071068,0,0.7071068],"children":[1]},{"name":"hips","children":[2]},
      {"name":"head","translation":[0,1.6,0]}],
      "skins":[{"joints":[1,2],"skeleton":1}]})"
                                    : R"({"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0]}],"nodes":[
      {"name":"hips","children":[1]},{"name":"head","translation":[0,1.6,0]}],
      "skins":[{"joints":[0,1],"skeleton":0}]})";
    std::string chunk = json;
    while (chunk.size() % 4 != 0) chunk.push_back(' ');
    auto u32 = [](std::string& out, std::uint32_t v) {
        for (int i = 0; i < 4; ++i) out.push_back(char((v >> (8 * i)) & 0xFF));
    };
    std::string glb = "glTF";
    u32(glb, 2);
    u32(glb, std::uint32_t(12 + 8 + chunk.size()));
    u32(glb, std::uint32_t(chunk.size()));
    glb += "JSON";
    glb += chunk;
    return glb;
}

// The hips move 2 m forward (+Z) in a second and the loop restarts; "spin" turns them 90 degrees in a second.
const char* kRun =
    R"({"format":"factoria.anim3d/1","duration":1.0,"loop":true,"tracks":[
      {"bone":"hips","channel":"translation","keys":[{"t":0,"value":[0,0,0]},{"t":1,"value":[0,0,2]}]}]})";
const char* kSpin =
    R"({"format":"factoria.anim3d/1","duration":1.0,"loop":true,"tracks":[
      {"bone":"hips","channel":"rotation","keys":[{"t":0,"value":[0,0,0]},{"t":1,"value":[0,90,0]}]}]})";

// Clips of the tests that start facing away: the hips turned 180 degrees about +Y and walking along -Z (2 m in a second, looping), and
// the same turning on to 270 degrees over the second, in place.
const char* kBack =
    R"({"format":"factoria.anim3d/1","duration":1.0,"loop":true,"tracks":[
      {"bone":"hips","channel":"rotation","keys":[{"t":0,"value":[0,180,0]},{"t":1,"value":[0,180,0]}]},
      {"bone":"hips","channel":"translation","keys":[{"t":0,"value":[0,0,0]},{"t":1,"value":[0,0,-2]}]}]})";
// Turning 90 degrees and walking 2 m in the second (starting facing +Z, then facing away): the chord of its path is 2 m along the clip's
// own +Z (-Z when it faces away).
const char* kArc =
    R"({"format":"factoria.anim3d/1","duration":1.0,"loop":true,"tracks":[
      {"bone":"hips","channel":"rotation","keys":[{"t":0,"value":[0,0,0]},{"t":1,"value":[0,90,0]}]},
      {"bone":"hips","channel":"translation","keys":[{"t":0,"value":[0,0,0]},{"t":1,"value":[0,0,2]}]}]})";
const char* kArcBack =
    R"({"format":"factoria.anim3d/1","duration":1.0,"loop":true,"tracks":[
      {"bone":"hips","channel":"rotation","keys":[{"t":0,"value":[0,180,0]},{"t":1,"value":[0,270,0]}]},
      {"bone":"hips","channel":"translation","keys":[{"t":0,"value":[0,0,0]},{"t":1,"value":[0,0,-2]}]}]})";
const char* kBackTurn =
    R"({"format":"factoria.anim3d/1","duration":1.0,"loop":true,"tracks":[
      {"bone":"hips","channel":"rotation","keys":[{"t":0,"value":[0,180,0]},{"t":1,"value":[0,270,0]}]}]})";

struct Project {
    stdfs::path dir;
    explicit Project(const std::string& scene, bool nested = false) {
        dir = fs::make_temp_dir("fa_root_motion").value();
        stdfs::create_directories(dir / "assets");
        REQUIRE(fs::write_text(
                    (dir / "factoria.json").generic_string(),
                    R"({"format":"factoria.project/1","name":"G","id":"com.example.g","mainScene":"main.scene.json",
                               "display":{"width":64,"height":64},"physics":{"fixedHz":60}})")
                    .ok());
        REQUIRE(fs::write_text((dir / "main.scene.json").generic_string(), scene).ok());
        const std::string glb = skeleton_glb(nested);
        REQUIRE(fs::write_bytes((dir / "assets/rig.glb").generic_string(), glb.data(), glb.size()).ok());
        REQUIRE(fs::write_text((dir / "assets/run.anim.json").generic_string(), kRun).ok());
        REQUIRE(fs::write_text((dir / "assets/spin.anim.json").generic_string(), kSpin).ok());
        REQUIRE(fs::write_text((dir / "assets/back.anim.json").generic_string(), kBack).ok());
        REQUIRE(fs::write_text((dir / "assets/backturn.anim.json").generic_string(), kBackTurn).ok());
        REQUIRE(fs::write_text((dir / "assets/arc.anim.json").generic_string(), kArc).ok());
        REQUIRE(fs::write_text((dir / "assets/arcback.anim.json").generic_string(), kArcBack).ok());
    }
    ~Project() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    EngineConfig config() const {
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        c.memoryStorage = true;
        return c;
    }
};

const char* kAnimator =
    R"("Animator":{"model":"assets/rig.glb","clips":{"run":"assets/run.anim.json","spin":"assets/spin.anim.json","back":"assets/back.anim.json",
        "backturn":"assets/backturn.anim.json","arc":"assets/arc.anim.json","arcback":"assets/arcback.anim.json"},"clip":"run",
        "rootMotion":"planar"})";

std::string scene(const std::string& hero, const std::string& extra = "") {
    return std::string(
               R"({"format":"factoria.scene/1","settings":{"gravity3D":[0,0,0]},"entities":[{"id":"cam","components":{"Camera":{}}},)") +
           hero + extra + "]}";
}

}  // namespace

TEST_CASE("root motion: a character controller walks the clip's distance on flat ground and stops at a wall") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree loads no glTF skeleton
    const std::string ground =
        R"(,{"id":"ground","components":{"Transform":{"position":[0,-0.5,0]},"RigidBody3D":{"type":"static"},
            "Collider3D":{"shape":"box","size":[40,1,40]}}})";
    const std::string wall =
        R"(,{"id":"wall","components":{"Transform":{"position":[0,2,3.25]},"RigidBody3D":{"type":"static"},
            "Collider3D":{"shape":"box","size":[10,4,0.5]}}})";
    const std::string hero = std::string(R"({"id":"hero","components":{"Transform":{"position":[0,0.92,0]},
        "CharacterController3D":{},)") +
                             kAnimator + "}}";
    auto run = [&](const std::string& extra, int steps, float* y) {
        Project p(scene(hero, extra));
        Engine e;
        std::string err;
        REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
        const Entity h = e.world().find("hero");
        REQUIRE(!h.is_null());
        e.step(steps);
        const Animator* an = e.world().get<Animator>(h);
        REQUIRE(an != nullptr);
        REQUIRE_MESSAGE(!an->palette.empty(), "the model did not load: " << an->rt.skeletonPath);
        const Vec3 pos = e.world().world_position(h);
        if (y) *y = pos.y;
        CHECK(std::abs(pos.x) < 0.01f);
        e.shutdown();
        return pos.z;
    };
    float y = 0.0f;
    // One second at 2 m/s: two meters, on the same height.
    const float freeZ = run(ground, 60, &y);
    CHECK(freeZ == doctest::Approx(2.0f).epsilon(0.02));
    CHECK(y == doctest::Approx(0.92f).epsilon(0.03));
    // Two seconds would be four meters: the wall's face at z = 3 stops the capsule (radius 0.4) short of it.
    const float stopped = run(ground + wall, 120, &y);
    CHECK(stopped < 2.65f);
    CHECK(stopped > 2.4f);
    // The same run twice gives the same place.
    CHECK(run(ground + wall, 120, nullptr) == stopped);
}

TEST_CASE("root motion: an entity with no body moves along its own heading and turns with the clip") {
    if (!player_features().has(Feature::Mesh3D)) return;
    // Facing +X (yaw 90): the clip's forward is the entity's +X, and the scale of 2 doubles the distance.
    const std::string hero =
        std::string(R"({"id":"hero","components":{"Transform":{"rotation":[0,90,0],"scale":[2,2,2]},)") + kAnimator +
        "}}";
    Project p(scene(hero));
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    const Entity h = e.world().find("hero");
    REQUIRE(!h.is_null());
    e.step(60);
    Vec3 pos = e.world().world_position(h);
    CHECK(pos.x == doctest::Approx(4.0f).epsilon(0.02));
    CHECK(std::abs(pos.z) < 0.02f);
    CHECK(std::abs(pos.y) < 0.01f);
    // A turning clip turns the entity: 90 degrees in a second.
    e.world().get<Animator>(h)->fade = 0.0f;  // a cross-fade would blend the turn in
    e.world().get<Animator>(h)->clip = "spin";
    e.step(60);
    const float yaw = e.world().get<Transform>(h)->rotation.y;
    CHECK(yaw == doctest::Approx(180.0f).epsilon(0.02));
    e.shutdown();
}

TEST_CASE("root motion: a dynamic body gets the clip's speed and keeps its own fall") {
    if (!player_features().has(Feature::Mesh3D)) return;
    const std::string hero = std::string(R"({"id":"hero","components":{"Transform":{"position":[0,5,0]},
        "RigidBody3D":{"type":"dynamic"},"Collider3D":{"shape":"box","size":[1,1,1]},)") +
                             kAnimator + "}}";
    Project p(scene(hero));
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    const Entity h = e.world().find("hero");
    REQUIRE(!h.is_null());
    e.step(30);
    const RigidBody3D* rb = e.world().get<RigidBody3D>(h);
    REQUIRE(rb != nullptr);
    CHECK(rb->velocity.z == doctest::Approx(2.0f).epsilon(0.03));
    CHECK(e.world().world_position(h).z == doctest::Approx(1.0f).epsilon(0.1));
    // The clip stops moving the root (paused): the body stops too, it does not keep sliding at the last speed.
    e.world().get<Animator>(h)->playing = false;
    e.step(3);
    CHECK(std::abs(rb->velocity.z) < 0.01f);
    CHECK(std::abs(rb->velocity.x) < 0.01f);
    e.shutdown();
}

TEST_CASE("root motion: a looping clip that starts facing away walks the entity along its own forward, and turns it "
          "the right way") {
    if (!player_features().has(Feature::Mesh3D)) return;
    const std::string hero = std::string(R"({"id":"hero","components":{"Transform":{},)") + kAnimator + "}}";
    Project p(scene(hero));
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    const Entity h = e.world().find("hero");
    REQUIRE(!h.is_null());
    Animator* a = e.world().get<Animator>(h);
    a->fade = 0.0f;
    a->clip = "back";
    // The pose faces -Z and walks along -Z: 2 m a cycle along the entity's own -Z, two cycles and a half (the clip wraps twice).
    e.step(150);
    Vec3 pos = e.world().world_position(h);
    CHECK(pos.z == doctest::Approx(-5.0f).epsilon(0.02));
    CHECK(std::abs(pos.x) < 0.02f);
    CHECK(std::abs(e.world().get<Transform>(h)->rotation.y) < 0.5f);
    // Turning on while facing away: +90 degrees a cycle, the same way across every wrap, with no step larger than the clip's own.
    e.world().get<Transform>(h)->position = {0, 0, 0};
    a = e.world().get<Animator>(h);
    a->clip = "backturn";
    float last = e.world().get<Transform>(h)->rotation.y, biggest = 0.0f;
    for (int i = 0; i < 90; ++i) {  // a cycle and a half
        e.step(1);
        float y = e.world().get<Transform>(h)->rotation.y;
        float d = y - last;
        if (d > 180.0f) d -= 360.0f;
        if (d < -180.0f) d += 360.0f;
        biggest = std::max(biggest, std::abs(d));
        last = y;
    }
    CHECK(last == doctest::Approx(135.0f).epsilon(0.03));
    CHECK(biggest < 2.5f);
    e.shutdown();
}

TEST_CASE(
    "root motion: a turn written by the clip keeps a dynamic body falling and a character controller where it stands") {
    if (!player_features().has(Feature::Mesh3D)) return;
    SUBCASE("dynamic body") {
        const std::string hero = std::string(R"({"id":"hero","components":{"Transform":{"position":[0,50,0]},
            "RigidBody3D":{"type":"dynamic"},"Collider3D":{"shape":"box","size":[1,1,1]},)") +
                                 kAnimator + "}}";
        Project p(std::string(R"({"format":"factoria.scene/1","settings":{"gravity3D":[0,-9.81,0]},"entities":[
          {"id":"cam","components":{"Camera":{}}},)") +
                  hero + "]}");
        Engine e;
        std::string err;
        REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
        const Entity h = e.world().find("hero");
        REQUIRE(!h.is_null());
        Animator* a = e.world().get<Animator>(h);
        a->fade = 0.0f;
        a->clip = "spin";
        float last = 0.0f, biggest = 0.0f, lastVy = 0.0f;
        bool fell = true;
        for (int i = 0; i < 60; ++i) {  // 90 degrees in a second
            e.step(1);
            const float y = e.world().get<Transform>(h)->rotation.y;
            biggest = std::max(biggest, std::abs(y - last));
            last = y;
            const float vy = e.world().get<RigidBody3D>(h)->velocity.y;
            fell = fell && vy <= lastVy + 1e-3f;  // a fall that is not reset by a teleport
            lastVy = vy;
        }
        CHECK(last == doctest::Approx(90.0f).epsilon(0.03));  // not written over by the body's own rotation
        CHECK(biggest < 2.5f);
        CHECK(fell);
        CHECK(lastVy == doctest::Approx(-9.81f).epsilon(0.05));  // one second of fall kept
        e.shutdown();
    }
    SUBCASE("character controller") {
        const std::string ground =
            R"(,{"id":"ground","components":{"Transform":{"position":[0,-0.5,0]},"RigidBody3D":{"type":"static"},
            "Collider3D":{"shape":"box","size":[40,1,40]}}})";
        const std::string hero = std::string(R"({"id":"hero","components":{"Transform":{"position":[0,0.92,0]},
            "CharacterController3D":{},)") +
                                 kAnimator + "}}";
        Project p(scene(hero, ground));
        Engine e;
        std::string err;
        REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
        const Entity h = e.world().find("hero");
        REQUIRE(!h.is_null());
        Animator* a = e.world().get<Animator>(h);
        a->fade = 0.0f;
        a->clip = "spin";
        e.step(60);
        CHECK(e.world().get<Transform>(h)->rotation.y == doctest::Approx(90.0f).epsilon(0.03));
        const Vec3 pos = e.world().world_position(h);
        CHECK(std::abs(pos.x) < 0.02f);
        CHECK(std::abs(pos.z) < 0.02f);
        CHECK(pos.y == doctest::Approx(0.92f).epsilon(0.03));
        e.shutdown();
    }
}

TEST_CASE("root motion: with the root bone under a turned parent the entity travels and the visible pose keeps the "
          "root's start") {
    if (!player_features().has(Feature::Mesh3D)) return;
    const std::string hero = std::string(R"({"id":"hero","components":{"Transform":{},)") + kAnimator + "}}";
    Project p(scene(hero), true);
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    const Entity h = e.world().find("hero");
    REQUIRE(!h.is_null());
    const Animator* a = e.world().get<Animator>(h);
    e.step(30);
    REQUIRE(a->rt.rootChain.size() == 2);  // Armature, hips
    // The clip moves the hips 2 m along their own +Z, which the armature turns to the model's +X: 1 m in half a second.
    const Vec3 pos = e.world().world_position(h);
    CHECK(pos.x == doctest::Approx(1.0f).epsilon(0.03));
    CHECK(std::abs(pos.z) < 0.02f);
    CHECK(std::abs(e.world().get<Transform>(h)->rotation.y) < 0.5f);
    // The visible pose keeps the hips where the clip starts: the model does not travel on its own.
    const std::vector<Mat4> globals = pose_globals(*a->rt.skeleton, a->rt.pose);
    const Vec3 hips = globals[std::size_t(a->rt.rootNode)].translation();
    CHECK(std::abs(hips.x) < 0.01f);
    CHECK(std::abs(hips.z) < 0.01f);
    e.step(120);  // across the loop's wrap
    CHECK(e.world().world_position(h).x == doctest::Approx(5.0f).epsilon(0.02));
    const Vec3 later = pose_globals(*a->rt.skeleton, a->rt.pose)[std::size_t(a->rt.rootNode)].translation();
    CHECK(std::abs(later.x) < 0.01f);
    CHECK(std::abs(later.z) < 0.01f);
    e.shutdown();
}

TEST_CASE("root motion: a looping clip that turns while it walks covers the chord of its path in a cycle, facing any "
          "way at its start") {
    if (!player_features().has(Feature::Mesh3D)) return;
    const std::string hero = std::string(R"({"id":"hero","components":{"Transform":{},)") + kAnimator + "}}";
    for (const char* clip : {"arc", "arcback"}) {
        const float sign = std::string(clip) == "arc" ? 1.0f : -1.0f;
        Project p(scene(hero));
        Engine e;
        std::string err;
        REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
        const Entity h = e.world().find("hero");
        REQUIRE(!h.is_null());
        Animator* a = e.world().get<Animator>(h);
        a->fade = 0.0f;
        a->clip = clip;
        e.step(60);  // one cycle
        const Vec3 at = e.world().world_position(h);
        MESSAGE(clip << ": after one cycle " << at.x << " " << at.z << ", yaw "
                     << e.world().get<Transform>(h)->rotation.y);
        CHECK(at.z == doctest::Approx(2.0f * sign).epsilon(0.04));
        CHECK(std::abs(at.x) < 0.1f);
        CHECK(e.world().get<Transform>(h)->rotation.y == doctest::Approx(90.0f).epsilon(0.03));
        e.shutdown();
    }
}
