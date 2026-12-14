// Puppet2D through the real engine: a clip animating Puppet2D.headTurn moves the head bone on the fixed step.
#include <filesystem>
#include <string>

#include "doctest.h"
#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/scene/puppet2d.h"

using namespace fa;
namespace stdfs = std::filesystem;

TEST_CASE("puppet2d: a clip that animates headTurn moves the head bone in the running engine") {
    const stdfs::path dir = fs::make_temp_dir("fa_puppet2d").value();
    REQUIRE(
        fs::write_text((dir / "factoria.json").generic_string(),
                       R"({"format":"factoria.project/1","name":"G","id":"com.example.g","mainScene":"main.scene.json",
                               "display":{"width":64,"height":64},"physics":{"fixedHz":60}})")
            .ok());
    REQUIRE(fs::write_text((dir / "turn.anim.json").generic_string(),
                           R"({"format":"factoria.anim/1","duration":1,"loop":false,"tracks":[
      {"path":"","component":"Puppet2D","field":"headTurn","keys":[{"t":0,"value":0},{"t":1,"value":1}]}]})")
                .ok());
    REQUIRE(fs::write_text((dir / "main.scene.json").generic_string(),
                           R"({"format":"factoria.scene/1","entities":[
      {"id":"cam","components":{"Camera":{}}},
      {"id":"hero","components":{"Transform":{},"Animator":{"clips":{"turn":"turn.anim.json"},"clip":"turn","playing":true},
        "Puppet2D":{"deformations":[{"param":"headTurn","bone":"head","at":[{"value":0},{"value":1,"position":[10,0]}]}]}},
       "children":[{"id":"head","components":{"Transform":{"position":[0,5,0]},"Bone2D":{"length":10}}}]}]})")
                .ok());
    EngineConfig c;
    c.projectDir = dir.generic_string();
    c.headless = true;
    c.hotReload = false;
    c.memoryStorage = true;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    for (int i = 0; i < 30; ++i) e.frame(1.0 / 60.0 + 1e-5);
    const Entity head = e.world().find("head");
    REQUIRE(!head.is_null());
    const Puppet2D* pd = e.world().get<Puppet2D>(e.world().find("hero"));
    REQUIRE(pd != nullptr);
    CHECK(pd->headTurn > 0.3f);
    CHECK(pd->headTurn < 0.7f);
    const Transform* t = e.world().get<Transform>(head);
    CHECK(t->position.x == doctest::Approx(10.0f * pd->headTurn).epsilon(0.05));
    CHECK(t->position.y == doctest::Approx(5.0f));
    e.shutdown();
    std::error_code ec;
    stdfs::remove_all(dir, ec);
}

TEST_CASE("puppet2d: clip pose plus offset on the head bone at several frames, with no drift over 300 steps") {
    const stdfs::path dir = fs::make_temp_dir("fa_puppet2d_clip").value();
    REQUIRE(
        fs::write_text((dir / "factoria.json").generic_string(),
                       R"({"format":"factoria.project/1","name":"G","id":"com.example.g","mainScene":"main.scene.json",
                               "display":{"width":64,"height":64},"physics":{"fixedHz":60}})")
            .ok());
    REQUIRE(fs::write_text((dir / "move.anim.json").generic_string(),
                           R"({"format":"factoria.anim/1","duration":1,"loop":true,"tracks":[
      {"path":"head","component":"Transform","field":"rotation.z","keys":[{"t":0,"value":0},{"t":1,"value":30}]},
      {"path":"head","component":"Transform","field":"position","keys":[{"t":0,"value":[0,5,0]},{"t":1,"value":[10,5,0]}]}]})")
                .ok());
    REQUIRE(fs::write_text((dir / "main.scene.json").generic_string(),
                           R"({"format":"factoria.scene/1","entities":[
      {"id":"cam","components":{"Camera":{}}},
      {"id":"hero","name":"hero","components":{"Transform":{},"Animator":{"clips":{"move":"move.anim.json"},"clip":"move","playing":true},
        "Puppet2D":{"headTurn":1,"deformations":[{"param":"headTurn","bone":"head","at":[{"value":0},{"value":1,"position":[3,2],"rotation":7}]}]}},
       "children":[{"id":"head","name":"head","components":{"Transform":{"position":[0,5,0]},"Bone2D":{"length":10}}}]}]})")
                .ok());
    EngineConfig c;
    c.projectDir = dir.generic_string();
    c.headless = true;
    c.hotReload = false;
    c.memoryStorage = true;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    const Entity head = e.world().find("head");
    REQUIRE(!head.is_null());
    float lastT = -1;
    int checked = 0;
    for (int i = 0; i < 300; ++i) {
        e.frame(1.0 / 60.0 + 1e-5);
        const Transform* t = e.world().get<Transform>(head);
        const Animator* a = e.world().get<Animator>(e.world().find("hero"));
        const float time = a->time;      // the clip time of this step
        if (time < lastT) lastT = time;  // looped
        if (i % 37 == 5 && time > 0.05f && time < 0.95f) {
            CHECK(t->rotation.z == doctest::Approx(30.0f * time + 7.0f).epsilon(0.02));
            CHECK(t->position.x == doctest::Approx(10.0f * time + 3.0f).epsilon(0.02));
            CHECK(t->position.y == doctest::Approx(7.0f).epsilon(0.001));
            ++checked;
        }
        lastT = time;
    }
    CHECK(checked >= 3);
    e.shutdown();
    std::error_code ec;
    stdfs::remove_all(dir, ec);
}
