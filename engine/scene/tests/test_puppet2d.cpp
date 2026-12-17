// Puppet2D (puppet2d.cpp): parameters blend keyed deformations of Bone2D transforms on top of the animated pose.
#include <doctest.h>

#include <cmath>
#include <cstdint>
#include <cstring>
#include <string>

#include "fa/scene/bones2d.h"
#include "fa/scene/components.h"
#include "fa/scene/puppet2d.h"
#include "fa/scene/serialize.h"
#include "fa/scene/spring_bones.h"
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
    CHECK(puppet2d_param_names().size() == 11);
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
    p.pd().deformations =
        Json::parse(R"([{"param":"breath","bone":"body/head/brow","at":[{"value":1,"rotation":3}]}])");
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

TEST_CASE("puppet2d: a deactivated puppet and a removed component give the bones their pose back") {
    Puppet p;
    p.pd().deformations = turn_table();
    p.pd().headTurn = 1.0f;
    p.t(p.head).position = {10, 0, 0};
    p.run(3);
    CHECK(p.t(p.head).position.x == doctest::Approx(14.0f));
    p.w.set_active(p.root, false);
    p.run();
    CHECK(p.t(p.head).position.x == doctest::Approx(10.0f));
    CHECK(p.t(p.head).rotation.z == doctest::Approx(0.0f));
    CHECK(p.t(p.head).scale.x == doctest::Approx(1.0f));
    p.w.set_active(p.root, true);
    p.run(3);
    CHECK(p.t(p.head).position.x == doctest::Approx(14.0f));
    p.w.remove<Puppet2D>(p.root);
    p.run();
    CHECK(p.t(p.head).position.x == doctest::Approx(10.0f));
    CHECK(p.t(p.head).rotation.z == doctest::Approx(0.0f));
    p.run(5);
    CHECK(p.t(p.head).position.x == doctest::Approx(10.0f));
}

TEST_CASE("puppet2d: a bone of an IK2D chain is a problem and the pose is the one without the puppet") {
    float rot[2];
    for (int with = 0; with < 2; ++with) {
        Puppet p;
        const Entity target = p.w.create("target", "target");
        p.w.get<Transform>(target)->position = {8, 8, 0};
        IK2D& ik = p.w.add<IK2D>(p.head);
        ik.target = target;
        ik.solver = IKSolver::Ccd;
        ik.chainLength = 2;
        if (with) {
            p.pd().deformations = turn_table();
            p.pd().headTurn = 1.0f;
            const std::vector<std::string> problems = puppet2d_problems(p.w, p.root);
            REQUIRE(problems.size() == 1);
            CHECK(problems[0].find("IK2D") != std::string::npos);
            CHECK(problems[0].find("/deformations/0/bone") != std::string::npos);
        }
        for (int i = 0; i < 200; ++i) {
            update_puppets2d(p.w, 1.0f / 60.0f);
            update_ik2d(p.w);
        }
        rot[with] = p.t(p.head).rotation.z;
    }
    CHECK(bits_of(rot[0]) == bits_of(rot[1]));
}

TEST_CASE("puppet2d: a bone of a SpringBones2D chain is a problem and does not pile up") {
    float rot[2];
    for (int with = 0; with < 2; ++with) {
        Puppet p;
        p.w.add<SpringBones2D>(p.body);
        if (with) {
            p.pd().deformations = turn_table();
            p.pd().headTurn = 1.0f;
            const std::vector<std::string> problems = puppet2d_problems(p.w, p.root);
            REQUIRE(problems.size() == 1);
            CHECK(problems[0].find("SpringBones2D") != std::string::npos);
        }
        for (int i = 0; i < 200; ++i) {
            update_puppets2d(p.w, 1.0f / 60.0f);
            update_spring_bones2d(p.w, 1.0f / 60.0f);
        }
        rot[with] = p.t(p.head).rotation.z;
        CHECK(std::isfinite(rot[with]));
    }
    CHECK(bits_of(rot[0]) == bits_of(rot[1]));
}

TEST_CASE("puppet2d: a bone already deformed by another Puppet2D is a problem") {
    Puppet p;
    p.pd().deformations = turn_table();
    p.pd().headTurn = 1.0f;
    p.w.add<Puppet2D>(p.body).deformations = turn_table();
    p.w.get<Puppet2D>(p.body)->headTurn = 1.0f;
    p.run(100);
    CHECK(p.t(p.head).position.x == doctest::Approx(4.0f));  // one application, not two or a growing sum
    CHECK(puppet2d_problems(p.w, p.body).size() == 1);
    CHECK(puppet2d_problems(p.w, p.body)[0].find("Puppet2D") != std::string::npos);
}

TEST_CASE("puppet2d: a bone destroyed while deformed, and a bone created after the puppet") {
    Puppet p;
    p.pd().deformations = turn_table();
    p.pd().headTurn = 1.0f;
    p.run(3);
    p.w.destroy_immediate(p.head);
    p.run(3);  // no crash; the entry has no bone now
    CHECK(!puppet2d_problems(p.w, p.root).empty());
    const Entity again = p.bone("head", p.body);
    p.run(40);  // the lookup is repeated when the scene gained an entity, at most every 30 steps
    CHECK(puppet2d_problems(p.w, p.root).empty());
    CHECK(p.t(again).position.x == doctest::Approx(4.0f));
    p.run(100);
    CHECK(p.t(again).position.x == doctest::Approx(4.0f));
}

TEST_CASE("puppet2d: World::clear() empties the state the world keeps for the puppets") {
    Puppet p;
    p.pd().deformations = turn_table();
    p.pd().headTurn = 1.0f;
    p.run(3);
    CHECK(puppet2d_state_count(p.w) == 1);
    p.w.clear();
    CHECK(puppet2d_state_count(p.w) == 0);
    // a new scene in the same world starts clean
    Entity root = p.w.create("root", "root");
    p.w.add<Puppet2D>(root);
    update_puppets2d(p.w, 1.0f / 60.0f);
    CHECK(puppet2d_state_count(p.w) == 1);
}

TEST_CASE("puppet2d: a puppet that is off does not keep another one from deforming the bone") {
    Puppet p;
    p.w.remove<Puppet2D>(p.root);
    const Entity a = p.w.create("a", "a");  // processed first: it holds the head while it is on
    p.w.set_parent(a, p.root);
    p.w.add<Puppet2D>(a).deformations = turn_table();
    p.w.get<Puppet2D>(a)->headTurn = 1.0f;
    p.w.add<Puppet2D>(p.root).deformations = turn_table();
    p.pd().headTurn = 1.0f;
    p.run(3);
    CHECK(p.t(p.head).position.x == doctest::Approx(4.0f));  // one application, from `a`
    CHECK(puppet2d_problems(p.w, p.root).size() == 1);
    p.w.set_active(a, false);
    p.run(3);
    CHECK(p.t(p.head).position.x == doctest::Approx(4.0f));  // now from the root's puppet, once
    CHECK(puppet2d_problems(p.w, p.root).empty());
    p.w.set_active(a, true);
    p.run(5);
    CHECK(p.t(p.head).position.x == doctest::Approx(4.0f));  // never twice
}

TEST_CASE(
    "puppet2d: an IK2D added after the puppet took its bone leaves that entry out, and removing it brings it back") {
    Puppet p;
    p.pd().deformations = turn_table();
    p.pd().headTurn = 1.0f;
    p.run(3);
    CHECK(p.t(p.head).position.x == doctest::Approx(4.0f));
    p.w.add<IK2D>(p.head).chainLength = 1;
    p.run();
    CHECK(p.t(p.head).position.x == doctest::Approx(0.0f));
    CHECK(p.t(p.head).rotation.z == doctest::Approx(0.0f));
    p.w.remove<IK2D>(p.head);
    p.run();
    CHECK(p.t(p.head).position.x == doctest::Approx(4.0f));
    // a SpringBones2D on the body takes the head too
    p.w.add<SpringBones2D>(p.body);
    p.run();
    CHECK(p.t(p.head).position.x == doctest::Approx(0.0f));
}

TEST_CASE("puppet2d: a position of a key that is not a pair says it is in world units") {
    Puppet p;
    p.pd().deformations = Json::parse(R"([{"param":"headTurn","bone":"head","at":[{"value":0,"position":"left"}]}])");
    const std::vector<std::string> problems = puppet2d_problems(p.w, p.root);
    REQUIRE(problems.size() == 1);
    CHECK(problems[0].find("world units") != std::string::npos);
    CHECK(problems[0].find("pixels") == std::string::npos);
}

TEST_CASE("puppet2d: the rooted update leaves the other puppets alone") {
    Puppet p;
    p.pd().deformations = turn_table();
    p.pd().headTurn = 1.0f;
    const Entity other = p.w.create("other", "other");
    const Entity ohead = p.w.create("ohead", "ohead");
    p.w.add<Bone2D>(ohead).length = 10;
    p.w.set_parent(ohead, other);
    p.w.add<Puppet2D>(other).deformations =
        Json::parse(R"([{"param":"headTurn","bone":"ohead","at":[{"value":0},{"value":1,"position":[7,0]}]}])");
    p.w.get<Puppet2D>(other)->headTurn = 1.0f;
    for (int i = 0; i < 3; ++i) update_puppets2d(p.w, 1.0f / 60.0f, p.root);
    CHECK(p.t(p.head).position.x == doctest::Approx(4.0f));
    CHECK(p.t(ohead).position.x == doctest::Approx(0.0f));
    const std::vector<Entity> bones = puppet2d_bones(p.w, p.root);
    REQUIRE(bones.size() == 1);
    CHECK(bones[0] == p.head);
    CHECK(puppet2d_bones(p.w, kNullEntity).empty());
}
