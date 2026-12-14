// SpringBones2D (spring_bones.cpp) and the shared step_spring_chain limits (spring_bones_3d.cpp).
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <string>
#include <vector>

#include "fa/scene/bones2d.h"
#include "fa/scene/components.h"
#include "fa/scene/spring_bones.h"
#include "fa/scene/world.h"

using namespace fa;

namespace {

std::uint32_t bits_of(float f) {
    std::uint32_t u;
    std::memcpy(&u, &f, sizeof u);
    return u;
}

// A tail of `count` bones of 20 units along +X, each the child of the one before, the first on the entity "hero".
struct Tail {
    World w;
    Entity hero;
    std::vector<Entity> bones;
    explicit Tail(int count = 3) {
        hero = w.create("hero", "hero");
        Entity parent = hero;
        for (int i = 0; i < count; ++i) {
            const Entity b = w.create("b" + std::to_string(i), "b" + std::to_string(i));
            w.add<Bone2D>(b).length = 20;
            w.set_parent(b, parent);
            if (i > 0) w.get<Transform>(b)->position = {20, 0, 0};
            bones.push_back(b);
            parent = b;
        }
        w.add<SpringBones2D>(bones[0]);
    }
    SpringBones2D& sb() { return *w.get<SpringBones2D>(bones[0]); }
    Vec2 tip() const { return bone_world_segment(w, bones.back()).tip; }
    void run(int steps) {
        for (int i = 0; i < steps; ++i) update_spring_bones2d(w, 1.0f / 60.0f);
    }
};

}  // namespace

TEST_CASE("spring bones 2d: a loose tail hangs under gravity and keeps its bone lengths") {
    Tail t;
    t.sb().stiffness = 0.1f;
    t.run(240);
    CHECK(t.tip().y < -20.0f);  // the animated pose points straight along +X (y = 0)
    for (Entity b : t.bones) {
        const BoneSegment s = bone_world_segment(t.w, b);
        CHECK(length(s.tip - s.origin) == doctest::Approx(20.0f).epsilon(1e-3));
    }
    CHECK(t.sb().status["bones"].get<int>() == 3);
}

TEST_CASE("spring bones 2d: no gravity and a still root leave the animated pose alone") {
    Tail t;
    t.sb().gravity = {0, 0};
    t.run(60);
    CHECK(t.tip().x == doctest::Approx(60.0f).epsilon(1e-3));
    CHECK(std::fabs(t.tip().y) < 1e-3f);
    CHECK_FALSE(t.sb().status["active"].get<bool>());
}

TEST_CASE("spring bones 2d: the scene wind pushes the tail, a calm scene or sceneWind 0 leaves it as it was") {
    Tail calm;
    calm.sb().gravity = {0, 0};
    calm.sb().stiffness = 0.2f;
    calm.run(240);
    Tail off;
    off.sb().gravity = {0, 0};
    off.sb().stiffness = 0.2f;
    off.w.settings().wind = {0.0f, -10.0f, 0.0f};
    off.sb().sceneWind = 0.0f;
    off.run(240);
    CHECK(off.tip().x == calm.tip().x);
    CHECK(off.tip().y == calm.tip().y);

    Tail windy;
    windy.sb().gravity = {0, 0};
    windy.sb().stiffness = 0.2f;
    windy.w.settings().wind = {0.0f, -10.0f, 0.0f};  // blows down (the 2D scene reads x and y)
    windy.run(240);
    CHECK(windy.tip().y < calm.tip().y - 2.0f);
    for (Entity b : windy.bones) {
        const BoneSegment seg = bone_world_segment(windy.w, b);
        CHECK(length(seg.tip - seg.origin) == doctest::Approx(20.0f).epsilon(1e-3));
    }
}

TEST_CASE("spring bones 2d: the chain lags behind a moving root and swings on") {
    Tail t;
    t.sb().gravity = {0, 0};
    t.sb().stiffness = 0.3f;
    t.sb().damping = 0.05f;
    float lowest = 0;
    for (int i = 0; i < 20; ++i) {
        t.w.get<Transform>(t.hero)->position.y += 4.0f;  // the root rises
        t.run(1);
        lowest = std::min(lowest, t.tip().y - t.w.get<Transform>(t.hero)->position.y);
    }
    CHECK(lowest < -2.0f);  // the tip trails below the animated place
    t.run(600);
    CHECK(std::fabs(t.tip().y - t.w.get<Transform>(t.hero)->position.y) < 0.05f);
}

TEST_CASE("spring bones 2d: the rotations stay inside the Bone2D limits") {
    Tail t;
    for (Entity b : t.bones) {
        t.w.get<Bone2D>(b)->minAngle = -15;
        t.w.get<Bone2D>(b)->maxAngle = 15;
    }
    t.sb().stiffness = 0.0f;
    t.run(300);
    for (Entity b : t.bones) {
        const float z = t.w.get<Transform>(b)->rotation.z;
        CHECK(z >= -15.0f - 1e-3f);
        CHECK(z <= 15.0f + 1e-3f);
    }
    CHECK(t.w.get<Transform>(t.bones[0])->rotation.z == doctest::Approx(-15.0f).epsilon(1e-3));
}

TEST_CASE("spring bones 2d: a clip or IK that moves a bone is followed; disabling gives the animated pose back") {
    Tail t;
    t.sb().stiffness = 1.0f;
    for (int i = 0; i < 5; ++i) {
        t.w.get<Transform>(t.bones[0])->rotation.z = 30.0f;  // the pose a clip gives it every frame
        t.run(1);
    }
    CHECK(t.w.get<Transform>(t.bones[0])->rotation.z == doctest::Approx(30.0f).epsilon(1e-3));
    t.sb().stiffness = 0.0f;
    t.run(30);  // nobody animates the bone now: it sags away from 30 but the animated angle stays 30
    CHECK(t.w.get<Transform>(t.bones[0])->rotation.z != doctest::Approx(30.0f).epsilon(1e-3));
    t.sb().enabled = false;
    t.run(1);
    CHECK(t.w.get<Transform>(t.bones[0])->rotation.z == doctest::Approx(30.0f).epsilon(1e-3));
}

TEST_CASE("spring bones 2d: a circle collider keeps the chain out") {
    Tail t;
    t.sb().gravity = {0, 0};
    t.sb().stiffness = 0.2f;
    const Entity head = t.w.create("head", "head");
    t.w.get<Transform>(head)->position = {40, 0, 0};
    t.sb().colliders = Json::array({Json::object({{"entity", "head"}, {"radius", 15}})});
    t.run(200);
    // The tip would be at (60, 0), inside the circle of radius 15 around (40, 0) for the last two bones: it is pushed out.
    for (Entity b : {t.bones[1], t.bones[2]}) {
        const Vec2 tip = bone_world_segment(t.w, b).tip;
        CHECK(length(tip - Vec2{40, 0}) >= 14.9f);
    }
}

TEST_CASE("spring bones 2d: the same steps give the same bits") {
    std::vector<std::uint32_t> a, b;
    for (std::vector<std::uint32_t>* out : {&a, &b}) {
        Tail t;
        t.sb().stiffness = 0.3f;
        for (int i = 0; i < 90; ++i) {
            t.w.get<Transform>(t.hero)->position.x = float(i) * 1.7f;
            t.run(1);
            out->push_back(bits_of(t.tip().x));
            out->push_back(bits_of(t.tip().y));
        }
    }
    CHECK(a == b);
}

TEST_CASE("spring bones 2d: a root that is not a bone warns once and changes nothing") {
    Tail t;
    t.sb().root = "nobody";
    t.run(5);
    CHECK(t.sb().status["bones"].get<int>() == 0);
    CHECK(t.tip().x == doctest::Approx(60.0f).epsilon(1e-3));
    CHECK(t.sb().rt.warned);
}

TEST_CASE("step_spring_chain: long steps stay finite and bounded") {
    for (float dt : {0.1f, 0.25f, 1.0f}) {
        SpringChainState st;
        SpringChainInput in;
        in.root = {0, 0, 0};
        in.rest = {{1, 0, 0}, {2, 0, 0}, {3, 0, 0}};
        in.length = {1, 1, 1};
        in.stiffness = 1.0f - 1e-3f;  // the largest spring term
        in.damping = 0.0f;
        in.gravity = {0, -9.8f, 0};
        float firstMotion = 0.0f, lastMotion = 0.0f;  // the largest move of a particle in a step, early and late
        for (int i = 0; i < 400; ++i) {
            step_spring_chain(st, in, dt);
            float motion = 0.0f;
            for (std::size_t k = 0; k < st.position.size(); ++k) {
                const Vec3& p = st.position[k];
                REQUIRE(std::isfinite(p.x + p.y + p.z));
                CHECK(length(p) <= 3.0f + 1e-3f);  // the bone lengths hold the chain near its root
                motion = std::max(motion, length(p - st.previous[k]));
            }
            if (i >= 1 && i < 100) firstMotion = std::max(firstMotion, motion);
            if (i >= 300) lastMotion = std::max(lastMotion, motion);
        }
        CHECK(lastMotion <= firstMotion + 1e-3f);  // the motion does not grow: a long step does not feed the swing
    }
}

TEST_CASE("spring_chain_settled: the tolerance follows the size of the coordinates") {
    SpringChainState st;
    st.started = true;
    st.position = {{5000.0f, 0, 0}};
    st.previous = {{5000.0f + 4.0e-4f, 0, 0}};  // about 3 ULP of a float at 5000: still
    CHECK(spring_chain_settled(st));
    st.previous = {{5000.0f + 0.5f, 0, 0}};
    CHECK_FALSE(spring_chain_settled(st));
    SpringChainState small;
    small.started = true;
    small.position = {{0.5f, 0, 0}};
    small.previous = {{0.5f + 1e-3f, 0, 0}};  // near the origin the old tolerance holds
    CHECK_FALSE(spring_chain_settled(small));
}

TEST_CASE("spring bones 2d: deactivating the entity gives the animated angles back while the bones stay active") {
    Tail t;
    // The component sits on a separate entity and names the first bone through `root`.
    const Entity holder = t.w.create("holder", "holder");
    t.w.remove<SpringBones2D>(t.bones[0]);
    SpringBones2D& sb = t.w.add<SpringBones2D>(holder);
    sb.root = "b0";
    sb.stiffness = 0.0f;
    for (int i = 0; i < 120; ++i) update_spring_bones2d(t.w, 1.0f / 60.0f);
    CHECK(t.w.get<Transform>(t.bones[0])->rotation.z < -5.0f);  // sagged
    t.w.set_active(holder, false);
    update_spring_bones2d(t.w, 1.0f / 60.0f);
    CHECK(t.w.get<Transform>(t.bones[0])->rotation.z == doctest::Approx(0.0f).epsilon(1e-3));
    CHECK(t.w.get<Transform>(t.bones[1])->rotation.z == doctest::Approx(0.0f).epsilon(1e-3));
}

TEST_CASE("spring bones 2d: a collider entity spawned after the first step is picked up") {
    Tail t;
    t.sb().gravity = {0, 0};
    t.sb().stiffness = 0.2f;
    t.sb().colliders = Json::array({Json::object({{"entity", "head"}, {"radius", 15}})});
    t.run(10);  // no "head" yet
    const Entity head = t.w.create("head", "head");
    t.w.get<Transform>(head)->position = {40, 0, 0};
    t.run(200);
    for (Entity b : {t.bones[1], t.bones[2]}) CHECK(length(bone_world_segment(t.w, b).tip - Vec2{40, 0}) >= 14.9f);
}

TEST_CASE("spring bones 2d: a bone pushed against its limit leaves it promptly when the push reverses") {
    Tail t;
    for (Entity b : t.bones) {
        t.w.get<Bone2D>(b)->minAngle = -15;
        t.w.get<Bone2D>(b)->maxAngle = 15;
    }
    t.sb().stiffness = 0.0f;
    t.run(300);  // hangs down against the lower limits
    CHECK(t.w.get<Transform>(t.bones[0])->rotation.z == doctest::Approx(-15.0f).epsilon(1e-3));
    t.sb().gravity = {0, 980};
    t.run(40);
    CHECK(t.w.get<Transform>(t.bones[0])->rotation.z > -5.0f);
    // The particles sit at the tips the bones really have.
    for (std::size_t k = 0; k < t.bones.size(); ++k)
        CHECK(length(Vec2{t.sb().rt.chain.position[k].x, t.sb().rt.chain.position[k].y} -
                     bone_world_segment(t.w, t.bones[k]).tip) < 1.0f);
}

TEST_CASE("spring bones 2d: a teleport of the root moves the chain with it, nothing explodes") {
    Tail t;
    t.run(60);
    t.w.get<Transform>(t.hero)->position = {5000, -3000, 0};
    t.run(1);
    // The chain restarts on the new pose: every bone is where its animated pose puts it, not stretched back across the jump.
    for (Entity b : t.bones) {
        const BoneSegment s = bone_world_segment(t.w, b);
        CHECK(std::isfinite(s.tip.x));
        CHECK(std::isfinite(s.tip.y));
        CHECK(length(s.tip - s.origin) == doctest::Approx(20.0f).epsilon(1e-3));
        CHECK(length(s.origin - Vec2{5000, -3000}) < 100.0f);
    }
    t.run(120);
    CHECK(length(t.tip() - Vec2{5000, -3000}) < 100.0f);
}

TEST_CASE("spring bones 2d: a mirrored (negative scale) chain hangs down and keeps its bone lengths") {
    Tail t;
    t.w.get<Transform>(t.hero)->scale = {-1, 1, 1};
    t.sb().stiffness = 0.1f;
    t.run(240);
    CHECK(t.tip().y < -20.0f);
    for (Entity b : t.bones) {
        const BoneSegment s = bone_world_segment(t.w, b);
        CHECK(std::isfinite(s.tip.x));
        CHECK(length(s.tip - s.origin) == doctest::Approx(20.0f).epsilon(1e-3));
    }
}

TEST_CASE(
    "spring bones 2d: the status is the same Json while it does not change, and a settled chain writes no angle") {
    Tail t;
    t.sb().gravity = {0, 0};
    t.run(5);
    const Json first = t.sb().status;
    CHECK(first["bones"].get<int>() == 3);
    const std::uint64_t version = t.w.hierarchy_version();
    t.run(30);
    CHECK(t.sb().status == first);
    // Nothing moved: no step dropped a cached world matrix.
    CHECK(t.w.hierarchy_version() == version);
}

TEST_CASE("spring bones 2d: a missing collider is looked up again once the scene gained an entity, or after a second") {
    Tail t;
    t.sb().gravity = {0, 0};
    t.sb().colliders = Json::array({Json::object({{"entity", "ghost"}, {"radius", 15}})});
    t.run(3);
    // An entity renamed to the collider's name does not change the entity count: it is found within a second.
    const Entity other = t.w.create("other", "other");
    t.w.get<Transform>(other)->position = {40, 0, 0};
    t.run(1);
    t.w.get<EntityInfo>(other)->name = "ghost";
    t.sb().stiffness = 0.2f;
    t.run(120);
    for (Entity b : {t.bones[1], t.bones[2]}) CHECK(length(bone_world_segment(t.w, b).tip - Vec2{40, 0}) >= 14.9f);
}
