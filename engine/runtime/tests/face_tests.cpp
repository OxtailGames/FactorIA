// Face through the real engine: the eye bones of a skinned model follow a moving entity, a Puppet2D blinks on its own, and a moods
// document read from the project is read again when it changes on disk.
#include <chrono>
#include <cmath>
#include <cstdint>
#include <filesystem>
#include <string>
#include <vector>

#include "doctest.h"
#include "fa/core/features.h"
#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/scene/components.h"
#include "fa/scene/puppet2d.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

// A .glb with only a skeleton: root > head > eye_l, eye_r (the head at 1.6 m, +X is the character's left) and a skin over the four.
std::string skeleton_glb() {
    const std::string json =
        R"({"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0]}],"nodes":[
      {"name":"root","children":[1]},{"name":"head","translation":[0,1.6,0],"children":[2,3]},
      {"name":"eye_l","translation":[0.03,0.05,0.08]},{"name":"eye_r","translation":[-0.03,0.05,0.08]}],
      "skins":[{"joints":[0,1,2,3],"skeleton":0}]})";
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

stdfs::path make_project(const char* name, const std::string& scene) {
    const stdfs::path dir = fs::make_temp_dir(name).value();
    stdfs::create_directories(dir / "assets");
    REQUIRE(
        fs::write_text((dir / "factoria.json").generic_string(),
                       R"({"format":"factoria.project/1","name":"G","id":"com.example.g","mainScene":"main.scene.json",
                               "display":{"width":64,"height":64},"physics":{"fixedHz":60}})")
            .ok());
    REQUIRE(fs::write_text((dir / "main.scene.json").generic_string(), scene).ok());
    return dir;
}

EngineConfig config_for(const stdfs::path& dir) {
    EngineConfig c;
    c.projectDir = dir.generic_string();
    c.headless = true;
    c.hotReload = false;
    c.hotReloadAssets = true;
    c.memoryStorage = true;
    return c;
}

void cleanup(const stdfs::path& dir) {
    std::error_code ec;
    stdfs::remove_all(dir, ec);
}

// Yaw in degrees (positive towards +X, the character's left) of the direction the joint `joint` of the palettes looks along.
float eye_yaw(const Animator& a, std::size_t joint) {
    const Vec3 d = normalize(a.skinPalettes[0][joint].transform_dir({0, 0, 1}));
    return degrees(std::atan2(d.x, d.z));
}

}  // namespace

TEST_CASE("face: the eye bones of a skinned model follow a moving entity within the limits, in the running engine") {
    if (!player_features().has(Feature::Mesh3D)) return;  // a playable tree loads no glTF skeleton
    const stdfs::path dir = make_project("fa_face_eyes", R"({"format":"factoria.scene/1","entities":[
      {"id":"cam","components":{"Camera":{}}},
      {"id":"hero","components":{"Transform":{},"Animator":{"model":"assets/face.glb"},
        "Face":{"blink":false,"lookYawLimit":40,"lookPitchLimit":25}}},
      {"id":"ball","components":{"Transform":{"position":[0,1.65,5]}}}]})");
    const std::string glb = skeleton_glb();
    REQUIRE(fs::write_bytes((dir / "assets/face.glb").generic_string(), glb.data(), glb.size()).ok());
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(config_for(dir), nullptr, &err), err);
    const Entity hero = e.world().find("hero"), ball = e.world().find("ball");
    REQUIRE(!hero.is_null());
    REQUIRE(!ball.is_null());
    e.world().get<Face>(hero)->lookAt = ball;
    e.step(30);
    const Animator* an = e.world().get<Animator>(hero);
    REQUIRE(an != nullptr);
    REQUIRE_MESSAGE(an->skinPalettes.size() == 1, "the model did not load: " << an->rt.skeletonPath);
    REQUIRE(an->skinPalettes[0].size() == 4);
    CHECK(std::abs(eye_yaw(*an, 2)) < 1.0f);  // straight ahead

    e.world().set_world_position(ball, {5.0f, 1.65f, 5.0f});  // 45 degrees to the left: past the 40 degree limit
    e.step(30);
    CHECK(eye_yaw(*an, 2) == doctest::Approx(40.0f).epsilon(0.03));
    CHECK(eye_yaw(*an, 3) == doctest::Approx(40.0f).epsilon(0.03));
    e.world().set_world_position(ball, {-2.0f, 1.65f, 5.0f});  // 21.8 degrees to the right: inside the limit
    e.step(30);
    CHECK(eye_yaw(*an, 2) == doctest::Approx(-21.8f).epsilon(0.05));
    // the target is destroyed: the eyes go back to straight ahead
    e.world().destroy(ball);
    e.step(30);
    CHECK(std::abs(eye_yaw(*an, 2)) < 1.0f);
    e.shutdown();
    cleanup(dir);
}

TEST_CASE("face: a Puppet2D blinks on its own, at the same moments for the same seed") {
    const std::string scene = R"({"format":"factoria.scene/1","entities":[
      {"id":"cam","components":{"Camera":{}}},
      {"id":"hero","components":{"Transform":{},"Puppet2D":{},"Face":{"blinkInterval":[0.3,0.6],"blinkDuration":0.2}}}]})";
    auto run = [&]() {
        const stdfs::path dir = make_project("fa_face_blink", scene);
        Engine e;
        std::string err;
        REQUIRE_MESSAGE(e.init(config_for(dir), nullptr, &err), err);
        const Entity hero = e.world().find("hero");
        const Puppet2D* pd = e.world().get<Puppet2D>(hero);
        REQUIRE(pd != nullptr);
        std::vector<int> closed;  // the steps at which the eyes are shut (below 0.1)
        float lowest = 1.0f;
        for (int i = 0; i < 180; ++i) {
            e.step(1);
            lowest = std::min(lowest, pd->eyeOpen);
            if (pd->eyeOpen < 0.1f) closed.push_back(i);
        }
        CHECK(lowest < 0.02f);
        CHECK(pd->eyeOpen >= 0.0f);
        CHECK(pd->eyeOpen <= 1.0f);
        CHECK(closed.size() > 6);
        e.shutdown();
        cleanup(dir);
        return closed;
    };
    const std::vector<int> a = run();
    CHECK(run() == a);
}

TEST_CASE("face: a moods document of the project drives the mouth of a Puppet2D, and a changed file is read again") {
    const stdfs::path dir = make_project("fa_face_moods", R"({"format":"factoria.scene/1","entities":[
      {"id":"cam","components":{"Camera":{}}},
      {"id":"hero","components":{"Transform":{},"Puppet2D":{},
        "Face":{"blink":false,"moods":"assets/mine.moods.json","mood":"smug","moodBlend":0}}}]})");
    auto doc = [](double smile) {
        return std::string(R"({"format":"factoria.moods/1","moods":{"smug":{"channels":{"smile":)") +
               std::to_string(smile) + "}}}}";
    };
    const stdfs::path file = dir / "assets/mine.moods.json";
    REQUIRE(fs::write_text(file.generic_string(), doc(0.4)).ok());
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(config_for(dir), nullptr, &err), err);
    const Entity hero = e.world().find("hero");
    const Puppet2D* pd = e.world().get<Puppet2D>(hero);
    REQUIRE(pd != nullptr);
    e.step(10);
    CHECK(pd->mouthSmile == doctest::Approx(0.4f).epsilon(0.02));

    REQUIRE(fs::write_text(file.generic_string(), doc(0.7)).ok());
    stdfs::last_write_time(file, stdfs::file_time_type::clock::now() + std::chrono::seconds(30));
    e.step(60);
    CHECK(pd->mouthSmile == doctest::Approx(0.7f).epsilon(0.02));
    e.shutdown();
    cleanup(dir);
}
