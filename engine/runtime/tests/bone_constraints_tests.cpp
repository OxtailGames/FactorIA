// BoneConstraints in the running engine: the step applies them to the clip's pose, and what hangs from a bone follows
// (docs/animation/ANIMATION_3D_CONSTRAINTS.md). The maths is in engine/scene/tests/test_bone_constraints.cpp.
#include <doctest.h>

#include <cmath>
#include <filesystem>
#include <fstream>
#include <sstream>
#include <string>

#include "fa/core/features.h"
#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/scene/animation.h"
#include "fa/scene/bone_constraints.h"
#include "fa_test_paths.h"

using namespace fa;
namespace stdfs = std::filesystem;

TEST_CASE("bone constraints engine: the step constrains the clip's pose, the attached entity follows, off gives it back") {
    if (!player_features().has(Feature::Mesh3D)) return;
    // Bones Root (node 1) and Tip (node 2); the clip Bend turns Tip about Z. Here Root copies that turn.
    const stdfs::path dir = fs::make_temp_dir("fa_bone_constraints").value();
    stdfs::create_directories(dir / "assets");
    const auto write = [&](const char* rel, const std::string& text) {
        std::ofstream(dir / rel, std::ios::binary | std::ios::trunc) << text;
    };
    std::ifstream model(stdfs::path(FA_REPO_ROOT) / "engine/render/tests/data/skinned_two_bone.gltf",
                        std::ios::binary);
    std::stringstream bytes;
    bytes << model.rdbuf();
    write("assets/rig.gltf", bytes.str());
    write("factoria.json", R"({"format":"factoria.project/1","name":"G","id":"com.example.g",
        "mainScene":"main.scene.json","display":{"width":64,"height":64},"physics":{"fixedHz":60}})");
    write("main.scene.json", R"({"format":"factoria.scene/1","entities":[
        {"id":"cam","components":{"Transform":{"position":[0,1,5]},"Camera":{}}},
        {"id":"hero","components":{"Transform":{},"MeshRenderer":{"mesh":"assets/rig.gltf"},
            "Animator":{"model":"assets/rig.gltf","clip":"Bend"},
            "BoneConstraints":{"constraints":[{"type":"rotation","bone":"Root","source":"Tip"}]}},
         "children":[{"id":"sword","components":{"Transform":{},"BoneAttachment":{"bone":"Tip"}}}]}]})");

    {
        Engine e;
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        c.memoryStorage = true;
        std::string err;
        REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
        e.step(20);

        const Entity hero = e.world().find("hero");
        const Animator* an = e.world().get<Animator>(hero);
        const BoneConstraints* bc = e.world().get<BoneConstraints>(hero);
        REQUIRE(an != nullptr);
        REQUIRE(bc != nullptr);
        REQUIRE(bc->rt.started);
        REQUIRE(an->rt.pose.rotation.size() == 3);
        const Quat tip = an->rt.pose.rotation[2], root = bc->rt.pose.rotation[1];
        CHECK(std::fabs(tip.z) > 0.05f);  // the clip did turn the source
        CHECK(std::fabs(dot(root, tip)) > 0.9999f);
        CHECK(std::fabs(dot(an->rt.pose.rotation[1], tip)) < 0.999f);  // and the clip's own pose is not written

        // The attached entity is where the drawn bone is: the head of Tip is bone point (0, 1, 0) of its palette.
        const Vec3 held = e.world().world_position(e.world().find("sword"));
        const Vec3 drawn = an->skinPalettes[0][1].transform_point({0, 1, 0});
        CHECK(length(held - drawn) < 1e-4f);
        CHECK(std::fabs(held.x) > 0.05f);  // Root turned, so Tip moved sideways

        e.world().get<BoneConstraints>(hero)->enabled = false;
        e.step(1);
        CHECK(std::fabs(e.world().world_position(e.world().find("sword")).x) < 1e-4f);
        e.shutdown();
    }
    std::error_code ec;
    stdfs::remove_all(dir, ec);
}
