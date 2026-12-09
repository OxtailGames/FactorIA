// SpringBones2D through the real engine: the fixed step runs it after IK2D (docs/animation/ANIMATION_2D.md, "Spring bones").
#include <filesystem>
#include <string>

#include "doctest.h"
#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/scene/bones2d.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {
std::string scene_json(bool springs) {
    return std::string(R"({"format":"factoria.scene/1","entities":[
      {"id":"cam","components":{"Camera":{}}},
      {"id":"hero","components":{"Transform":{}},
       "children":[{"id":"b0","components":{"Transform":{},"Bone2D":{"length":20})") +
           (springs ? R"(,"SpringBones2D":{"stiffness":0.1})" : "") +
           R"(},
        "children":[{"id":"b1","components":{"Transform":{"position":[20,0,0]},"Bone2D":{"length":20}}}]}]}]})";
}
}  // namespace

TEST_CASE("spring bones 2d: the engine's fixed step swings the chain after IK2D") {
    float tipY[2] = {0, 0};
    for (int springs = 0; springs < 2; ++springs) {
        const stdfs::path dir = fs::make_temp_dir("fa_spring2d").value();
        REQUIRE(fs::write_text(
                    (dir / "factoria.json").generic_string(),
                    R"({"format":"factoria.project/1","name":"G","id":"com.example.g","mainScene":"main.scene.json",
                                   "display":{"width":64,"height":64},"physics":{"fixedHz":60}})")
                    .ok());
        REQUIRE(fs::write_text((dir / "main.scene.json").generic_string(), scene_json(springs != 0)).ok());
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        c.memoryStorage = true;
        Engine e;
        std::string err;
        REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
        for (int i = 0; i < 90; ++i) e.frame(1.0 / 60.0 + 1e-5);
        const Entity b1 = e.world().find("b1");
        REQUIRE(!b1.is_null());
        tipY[springs] = bone_world_segment(e.world(), b1).tip.y;
        e.shutdown();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    CHECK(tipY[0] == doctest::Approx(0.0f).epsilon(1e-3));
    CHECK(tipY[1] < -15.0f);  // the unsprung chain stays on the +X axis, the loose one hangs
}
