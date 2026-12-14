// Puppet2D (puppet2d.cpp): parameters blend keyed deformations of Bone2D transforms on top of the animated pose.
#include <doctest.h>

#include <cmath>
#include <cstdint>
#include <cstring>
#include <string>

#include "fa/scene/components.h"
#include "fa/scene/puppet2d.h"
#include "fa/scene/serialize.h"
#include "fa/scene/world.h"

using namespace fa;

namespace {

std::uint32_t bits_of(float f) {
    std::uint32_t u;
    std::memcpy(&u, &f, sizeof u);
    return u;
}

// root (Puppet2D) > body > head, plus a brow bone under head.
struct Puppet {
    World w;
    Entity root, body, head, brow;
    Puppet() {
        ensure_builtin_components();
        root = w.create("root", "root");
        body = bone("body", root);
        head = bone("head", body);
        brow = bone("brow", head);
        w.add<Puppet2D>(root);
    }
    Entity bone(const std::string& name, Entity parent) {
        const Entity b = w.create(name, name);
        w.add<Bone2D>(b).length = 10;
        w.set_parent(b, parent);
        return b;
    }
    Puppet2D& pd() { return *w.get<Puppet2D>(root); }
    Transform& t(Entity e) { return *w.get<Transform>(e); }
    void run(int n = 1) {
        for (int i = 0; i < n; ++i) update_puppets2d(w, 1.0f / 60.0f);
    }
};

Json turn_table() {
    return Json::parse(R"([{"param":"headTurn","bone":"head","at":[
      {"value":-1,"position":[-4,0],"rotation":-10},
      {"value":0},
      {"value":1,"position":[4,2],"rotation":10,"scale":[0.5,1]}]}])");
}

}  // namespace

TEST_CASE("puppet2d: the parameters have their documented defaults") {
    Puppet2D p;
    CHECK(p.eyeOpen == 1.0f);
    CHECK(p.headTurn == 0.0f);
    CHECK(p.mouthOpen == 0.0f);
    CHECK(puppet2d_param_names().size() == 8);
    CHECK(puppet2d_param(p, 2) == 1.0f);
}

TEST_CASE("puppet2d: offsets blend linearly between keys and hold at the end keys") {
    Puppet p;
    p.pd().deformations = turn_table();
    p.pd().headTurn = 0.5f;
    p.run();
    CHECK(p.t(p.head).position.x == doctest::Approx(2.0f));
    CHECK(p.t(p.head).position.y == doctest::Approx(1.0f));
    CHECK(p.t(p.head).rotation.z == doctest::Approx(5.0f));
    CHECK(p.t(p.head).scale.x == doctest::Approx(0.75f));
    p.pd().headTurn = -0.5f;
    p.run();
    CHECK(p.t(p.head).position.x == doctest::Approx(-2.0f));
    CHECK(p.t(p.head).scale.x == doctest::Approx(1.0f));
    p.pd().headTurn = 7.0f;  // clamped to the last key
    p.run();
    CHECK(p.t(p.head).position.x == doctest::Approx(4.0f));
    CHECK(p.t(p.head).rotation.z == doctest::Approx(10.0f));
    p.pd().headTurn = -3.0f;
    p.run();
    CHECK(p.t(p.head).rotation.z == doctest::Approx(-10.0f));
}

TEST_CASE("puppet2d: several entries on one bone add their offsets and multiply their scales") {
    Puppet p;
    p.pd().deformations = Json::parse(R"([
      {"param":"headTurn","bone":"head","at":[{"value":0},{"value":1,"position":[3,0],"rotation":4,"scale":[2,1]}]},
      {"param":"lean","bone":"head","at":[{"value":0},{"value":1,"position":[1,5],"rotation":6,"scale":[3,2]}]}])");
    p.pd().headTurn = 1;
    p.pd().lean = 1;
    p.t(p.head).position = {10, 0, 0};
    p.run();
    CHECK(p.t(p.head).position.x == doctest::Approx(14.0f));
    CHECK(p.t(p.head).position.y == doctest::Approx(5.0f));
    CHECK(p.t(p.head).rotation.z == doctest::Approx(10.0f));
    CHECK(p.t(p.head).scale.x == doctest::Approx(6.0f));
    CHECK(p.t(p.head).scale.y == doctest::Approx(2.0f));
}

TEST_CASE("puppet2d: the offsets never pile up, and a bone posed again starts from its new pose") {
    Puppet p;
    p.pd().deformations = turn_table();
    p.pd().headTurn = 1.0f;
    p.t(p.head).position = {10, 0, 0};
    p.run(50);
    CHECK(p.t(p.head).position.x == doctest::Approx(14.0f));
    CHECK(p.t(p.head).rotation.z == doctest::Approx(10.0f));
    // a clip writes the pose again
    p.t(p.head).position = {20, 0, 0};
    p.run(5);
    CHECK(p.t(p.head).position.x == doctest::Approx(24.0f));
    CHECK(p.t(p.head).rotation.z == doctest::Approx(10.0f));
    // back to neutral: the animated pose comes back
    p.pd().headTurn = 0.0f;
    p.run();
    CHECK(p.t(p.head).position.x == doctest::Approx(20.0f));
    CHECK(p.t(p.head).rotation.z == doctest::Approx(0.0f));
    // changing the table gives the bone its pose back before the new entries apply
    p.pd().headTurn = 1.0f;
    p.run();
    p.pd().deformations = Json::array();
    p.run();
    CHECK(p.t(p.head).position.x == doctest::Approx(20.0f));
    CHECK(p.t(p.head).scale.x == doctest::Approx(1.0f));
}

TEST_CASE("puppet2d: a problem in the table names the pointer, teaches and leaves the entry out") {
    Puppet p;
    p.pd().deformations = Json::parse(R"([
      {"param":"headTurm","bone":"head","at":[{"value":1,"position":[1,0]}]},
      {"param":"headTurn","bone":"hed","at":[{"value":1,"position":[1,0]}]},
      {"param":"lean","bone":"head","at":[{"value":"x"}]},
      {"param":"lean","bone":"head","at":[{"value":1,"position":[7,0]}]}])");
    const std::vector<std::string> problems = puppet2d_problems(p.w, p.root);
    REQUIRE(problems.size() == 3);
    CHECK(problems[0].find("/deformations/0/param") != std::string::npos);
    CHECK(problems[0].find("headTurn") != std::string::npos);  // did you mean
    CHECK(problems[1].find("/deformations/1/bone") != std::string::npos);
    CHECK(problems[1].find("head") != std::string::npos);
    CHECK(problems[2].find("/deformations/2/at/0") != std::string::npos);
    p.pd().lean = 1;
    p.pd().headTurn = 1;
    p.run();  // the valid entry still works
    CHECK(p.t(p.head).position.x == doctest::Approx(7.0f));
    // a path and an id name a bone too
    p.pd().deformations = Json::parse(R"([{"param":"breath","bone":"body/head/brow","at":[{"value":1,"rotation":3}]}])");
    CHECK(puppet2d_problems(p.w, p.root).empty());
}

TEST_CASE("puppet2d: the same scene gives the same bits") {
    float out[2][3];
    for (int run = 0; run < 2; ++run) {
        Puppet p;
        p.pd().deformations = turn_table();
        for (int i = 0; i < 120; ++i) {
            p.pd().headTurn = float(std::sin(double(i) * 0.1));
            p.run();
        }
        out[run][0] = p.t(p.head).position.x;
        out[run][1] = p.t(p.head).rotation.z;
        out[run][2] = p.t(p.head).scale.x;
    }
    for (int k = 0; k < 3; ++k) CHECK(bits_of(out[0][k]) == bits_of(out[1][k]));
}

TEST_CASE("puppet2d: the component survives a save and a load") {
    Puppet p;
    p.pd().deformations = turn_table();
    p.pd().headTurn = 0.25f;
    p.pd().eyeOpen = 0.5f;
    const Json scene = save_scene(p.w);
    World w2;
    CHECK(load_scene(w2, scene, "test").ok());
    const Puppet2D* q = w2.get<Puppet2D>(w2.find_by_id("root"));
    REQUIRE(q != nullptr);
    CHECK(q->headTurn == 0.25f);
    CHECK(q->eyeOpen == 0.5f);
    CHECK(q->mouthOpen == 0.0f);
    CHECK(q->deformations == turn_table());
    CHECK(puppet2d_problems(w2, w2.find_by_id("root")).empty());
}
