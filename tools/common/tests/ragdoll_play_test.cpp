// The Ragdoll component (docs/animation/ANIMATION_RAGDOLL.md): going limp and getting up in a running game, on a
// rig.create humanoid with the bodies of ragdoll.create.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/hash.h"
#include "fa/physics/physics.h"
#include "fa/runtime/engine.h"
#include "fa/scene/animation.h"
#include "fa/scene/bone_attachment.h"
#include "fa/scene/bone_constraints.h"
#include "fa/scene/components.h"
#include "fa/scene/ragdoll.h"
#include "fa/scene/skeleton.h"
#include "fa/scene/state_hash.h"
#include "fa/scene/world.h"
#include "ragdoll_test_helpers.h"

using namespace fa;
using namespace fa::testing;

namespace {

Entity named(Rag& r, const std::string& name) {
    const Entity e = r.world().find(name);
    REQUIRE_FALSE(e.is_null());
    return e;
}

void add_floor(Rag& r, float size = 60.0f) {
    r.run(
        "scene.spawn",
        {{"name", "floor"},
         {"components", {{"Transform", {{"position", {0, -5, 0}}}}, {"Collider3D", {{"size", {size, 10.0f, size}}}}}}});
}

// A character with its ragdoll, standing with its feet at `at`.
Entity add_doll(Rag& r, const std::string& name, Vec3 at = {}, float scale = 1.0f) {
    r.run("scene.spawn", {{"name", name},
                          {"components",
                           {{"Transform", {{"position", {at.x, at.y, at.z}}, {"scale", {scale, scale, scale}}}},
                            {"Animator", {{"model", r.glb}}}}}});
    r.run("ragdoll.create", {{"entity", name}});
    return named(r, name);
}

Ragdoll& doll(Rag& r, Entity e) {
    Ragdoll* c = r.world().get<Ragdoll>(e);
    REQUIRE(c != nullptr);
    return *c;
}

// Where every joint of the drawn skin is in the world.
std::vector<Vec3> joints(World& w, Entity e) {
    const Animator& a = *w.get<Animator>(e);
    REQUIRE(a.rt.skeleton != nullptr);
    const Pose* p = animator_final_pose(w, e);
    const auto globals = pose_globals(*a.rt.skeleton, p ? *p : rest_pose(*a.rt.skeleton));
    std::vector<Vec3> out;
    for (int j : a.rt.skeleton->skins.at(0).joints)
        out.push_back(w.world_matrix(e).transform_point(globals[std::size_t(j)].translation()));
    return out;
}

float farthest_step(const std::vector<Vec3>& a, const std::vector<Vec3>& b) {
    REQUIRE(a.size() == b.size());
    float out = 0.0f;
    for (std::size_t i = 0; i < a.size(); ++i) out = std::max(out, length(b[i] - a[i]));
    return out;
}

void bounds(const std::vector<Vec3>& points, float& low, float& high) {
    low = 1e9f;
    high = -1e9f;
    for (const Vec3& p : points) {
        REQUIRE(std::isfinite(p.x + p.y + p.z));
        low = std::min(low, p.y);
        high = std::max(high, p.y);
    }
}

std::vector<Entity> bodies_of(Rag& r, Entity e) {
    std::vector<Entity> out;
    for (const RagdollBody& b : ragdoll_bodies(r.world(), e).list) out.push_back(b.body);
    return out;
}

int held(Rag& r, Entity e) {
    int out = 0;
    for (Entity b : bodies_of(r, e)) out += r.world().get<BoneAttachment>(b)->enabled ? 1 : 0;
    return out;
}

int sleepers(Rag& r, Entity e) {
    int out = 0;
    for (Entity b : bodies_of(r, e)) out += r.engine.physics().sleeping3d(b) ? 1 : 0;
    return out;
}

// Steps until the state of `e` is `state`; the number of steps, or -1.
int step_until(Rag& r, Entity e, RagdollState state, int most) {
    for (int i = 1; i <= most; ++i) {
        r.engine.step(1);
        if (doll(r, e).state == state) return i;
    }
    return -1;
}

// The generated get-up clips on the character's Animator.
void add_get_ups(Rag& r, Entity e) {
    for (const char* kind : {"get_up_front", "get_up_back"}) {
        const std::string out = std::string("assets/anim/") + kind + ".anim.json";
        r.ok("anim3d.generate", {{"rig", "assets/models/c.rig.json"}, {"kind", kind}, {"out", out}});
    }
    r.run("scene.set_component", {{"id", r.world().id_of(e)},
                                  {"component", "Animator"},
                                  {"fields",
                                   {{"clips",
                                     {{"get_up_front", "assets/anim/get_up_front.anim.json"},
                                      {"get_up_back", "assets/anim/get_up_back.anim.json"}}}}}});
}

struct Rise {
    std::string clip;
    float worst = 0.0f;  // the most a joint moved in one step
    int steps = 0;
};

// Asks `e` to get up and steps until it is animated again, then a little more.
Rise get_up(Rag& r, Entity e) {
    Rise out;
    r.run("ragdoll.recover", {{"entity", r.world().id_of(e)}});
    std::vector<Vec3> was = joints(r.world(), e);
    int after = 0;
    for (int i = 0; i < 900 && after < 30; ++i) {
        r.engine.step(1);
        const std::vector<Vec3> now = joints(r.world(), e);
        out.worst = std::max(out.worst, farthest_step(was, now));
        was = now;
        const Ragdoll& c = doll(r, e);
        if (out.clip.empty() && c.progress.contains("clip")) out.clip = c.progress["clip"].get<std::string>();
        if (c.state == RagdollState::Animated)
            ++after;
        else
            ++out.steps;
    }
    CHECK(doll(r, e).state == RagdollState::Animated);
    return out;
}

// Lets `e` fall with a push on `bone` and waits until it has settled.
void knock_down(Rag& r, Entity e, const std::string& bone, Vec3 impulse) {
    r.run("ragdoll.activate",
          {{"entity", r.world().id_of(e)}, {"bone", bone}, {"impulse", {impulse.x, impulse.y, impulse.z}}});
    for (int i = 0; i < 900 && !doll(r, e).settled; ++i) r.engine.step(1);
    CHECK(doll(r, e).settled);
}

}  // namespace

TEST_CASE("a ragdoll goes physical with the pose and the velocity its bones have") {
    Rag r(kPersonModel, "humanoid");
    const Entity hero = add_doll(r, "hero", {0, 5, 0});
    r.world().settings().gravity3D = {0, 0, 0};
    CHECK(held(r, hero) == int(bodies_of(r, hero).size()));
    for (int i = 0; i < 6; ++i) {  // running: 3 m/s along x
        r.world().get<Transform>(hero)->position.x += 0.05f;
        r.engine.step(1);
    }
    const std::vector<Vec3> before = joints(r.world(), hero);
    r.world().get<Transform>(hero)->position.x += 0.05f;
    r.engine.step(1);
    const std::vector<Vec3> last = joints(r.world(), hero);
    r.run("ragdoll.activate", {{"entity", "hero"}});
    r.engine.step(1);
    CHECK(held(r, hero) == 0);
    const std::vector<Vec3> now = joints(r.world(), hero);
    float worst = 0.0f;
    for (std::size_t i = 0; i < now.size(); ++i)
        worst = std::max(worst, length(now[i] - (last[i] + (last[i] - before[i]))));
    CHECK_MESSAGE(worst < 0.001f, "a joint is " << worst * 1000.0f << " mm from where it was going");
    for (Entity b : bodies_of(r, hero)) {
        const Vec3 v = r.world().get<RigidBody3D>(b)->velocity;
        CHECK(std::fabs(v.x - 3.0f) < 0.1f);
        CHECK(std::fabs(v.y) + std::fabs(v.z) < 0.1f);
    }
    // The character goes with its pelvis.
    for (int i = 0; i < 60; ++i) r.engine.step(1);
    const Vec3 pelvis = r.world().world_position(bodies_of(r, hero).front());
    CHECK(pelvis.x > 3.0f);
    CHECK(std::fabs(r.world().world_position(hero).x - pelvis.x) < 0.01f);
}

TEST_CASE("a ragdoll falls 5 m, keeps its hinges in range, comes to rest and stays down") {
    Rag r(kPersonModel, "humanoid");
    add_floor(r);
    const Entity hero = add_doll(r, "hero", {0, 5, 0});
    r.run("ragdoll.activate", {{"entity", "hero"}});
    const std::vector<Entity> bodies = bodies_of(r, hero);
    float worst = 0.0f;
    for (int i = 0; i < 360; ++i) {
        r.engine.step(1);
        for (Entity b : bodies)
            if (const Joint3D* j = r.world().get<Joint3D>(b); j && j->type == JointType3D::Hinge)
                worst = std::max({worst, j->lowerLimit - j->angle, j->angle - j->upperLimit});
    }
    CHECK_MESSAGE(worst < 10.0f, "a hinge went " << worst << " degrees past its limit");
    float low = 0.0f, high = 0.0f;
    bounds(joints(r.world(), hero), low, high);
    CHECK(low > -0.1f);
    CHECK(high < 0.8f);
    CHECK(doll(r, hero).state == RagdollState::Ragdoll);
    CHECK(doll(r, hero).settled);
    CHECK(sleepers(r, hero) == int(bodies.size()));
    // At rest nothing moves, and the character is by its pelvis, not under the floor.
    const std::vector<Vec3> still = joints(r.world(), hero);
    r.engine.step(60);
    CHECK(farthest_step(still, joints(r.world(), hero)) == 0.0f);
    CHECK(r.world().world_position(hero).y > -0.05f);
    CHECK(length(r.world().world_position(hero) - r.world().world_position(bodies.front())) < 1.2f);
}

TEST_CASE("a ragdoll gets up from its front and from its back without a jump") {
    for (const bool front : {true, false}) {
        CAPTURE(front);
        Rag r(kPersonModel, "humanoid");
        add_floor(r);
        const Entity hero = add_doll(r, "hero");
        add_get_ups(r, hero);
        r.engine.step(5);
        // The character faces +z: a push forwards on the head lays it on its front. A gentle one folds it at the waist
        // and rolls it over onto its back, so the forward one is hard.
        knock_down(r, hero, "head", {0, 0, front ? 40.0f : -25.0f});
        const float headAhead =
            r.world().world_position(bodies_of(r, hero)[5]).z - r.world().world_position(bodies_of(r, hero).front()).z;
        CHECK((front ? headAhead : -headAhead) > 0.3f);
        float low = 0.0f, high = 0.0f;
        bounds(joints(r.world(), hero), low, high);
        CHECK(high < 0.8f);
        const Rise up = get_up(r, hero);
        CHECK(up.clip == (front ? "get_up_front" : "get_up_back"));
        CHECK(up.steps > 30);
        CHECK_MESSAGE(up.worst < 0.12f, "a joint moved " << up.worst << " m in one step");
        bounds(joints(r.world(), hero), low, high);
        CHECK(std::fabs(low) < 0.08f);
        CHECK(high > 1.5f);
        CHECK(held(r, hero) == int(bodies_of(r, hero).size()));
        CHECK(doll(r, hero).progress.empty());
        CHECK(doll(r, hero).fromPose.size() == 0);
    }
}

TEST_CASE("a ragdoll of another size falls and gets up") {
    for (const float scale : {0.5f, 3.0f}) {
        CAPTURE(scale);
        Rag r(kPersonModel, "humanoid");
        add_floor(r);
        const Entity hero = add_doll(r, "hero", {}, scale);
        r.engine.step(5);
        knock_down(r, hero, "head", {0, 0, 25.0f * scale * scale * scale});
        float low = 0.0f, high = 0.0f;
        bounds(joints(r.world(), hero), low, high);
        CHECK(low > -0.1f * scale);
        CHECK(high < 0.8f * scale);
        // Without get-up clips it blends to what the Animator shows.
        const Rise up = get_up(r, hero);
        CHECK(up.clip.empty());
        CHECK_MESSAGE(up.worst < 0.15f * scale, "a joint moved " << up.worst << " m in one step");
        bounds(joints(r.world(), hero), low, high);
        CHECK(std::fabs(low) < 0.08f * scale);
        CHECK(high > 1.5f * scale);
    }
}

TEST_CASE("two ragdolls from one prefab each move their own bodies, and hit each other") {
    Rag r(kPersonModel, "humanoid");
    add_floor(r);
    const Entity hero = add_doll(r, "hero", {-20, 0, 0});
    r.run("prefab.save", {{"id", "hero"}, {"path", "prefabs/doll.prefab.json"}});
    // The source stays, so both instances find the ids of the prefab file taken.
    r.run("scene.spawn", {{"prefab", "prefabs/doll.prefab.json"}, {"position", {0, 0, 0}}});
    r.run("scene.spawn", {{"prefab", "prefabs/doll.prefab.json"}, {"position", {3, 0, 0}}});
    r.engine.step(2);
    const std::vector<Entity> all = r.world().entities_with<Ragdoll>();
    REQUIRE(all.size() == 3);
    const Entity a = all[1], b = all[2];
    REQUIRE(all[0] == hero);
    CHECK(bodies_of(r, a).size() == bodies_of(r, b).size());
    int joints3d = 0;
    for (const Entity owner : all)
        for (const Entity body : bodies_of(r, owner))
            if (const Joint3D* j = r.world().get<Joint3D>(body); j) {
                CHECK(r.world().parent(j->connected) == owner);
                ++joints3d;
            }
    CHECK(joints3d == 3 * int(bodies_of(r, hero).size() - 1));
    const std::vector<Vec3> standing = joints(r.world(), b);
    r.run("ragdoll.activate", {{"entity", r.world().id_of(a)}});
    r.engine.step(60);
    CHECK(held(r, a) == 0);
    CHECK(held(r, b) == int(bodies_of(r, b).size()));
    CHECK(farthest_step(standing, joints(r.world(), b)) < 0.001f);
    // Both limp in the same place, they push each other apart.
    r.world().get<Transform>(b)->position = r.world().get<Transform>(a)->position;
    r.run("ragdoll.activate", {{"entity", r.world().id_of(b)}});
    r.engine.step(90);
    CHECK(length(r.world().world_position(bodies_of(r, a).front()) -
                 r.world().world_position(bodies_of(r, b).front())) > 0.1f);
}

TEST_CASE("a body or the whole character may be destroyed while the ragdoll is limp or getting up") {
    Rag r(kPersonModel, "humanoid");
    add_floor(r);
    const Entity hero = add_doll(r, "hero");
    const Entity other = add_doll(r, "other", {4, 0, 0});
    r.engine.step(2);
    r.run("ragdoll.activate", {{"entity", "hero"}});
    r.run("ragdoll.activate", {{"entity", "other"}});
    r.engine.step(10);
    const std::size_t all = bodies_of(r, hero).size();
    r.run("scene.destroy", {{"id", r.world().id_of(bodies_of(r, hero).back())}});
    r.engine.step(120);
    CHECK(bodies_of(r, hero).size() == all - 1);
    r.run("scene.destroy", {{"id", "other"}});
    r.engine.step(10);
    CHECK_FALSE(r.world().alive(other));
    const Rise up = get_up(r, hero);
    CHECK(up.steps > 0);
    // The pelvis too: the next body up stands in for it, and with none left it stays animated.
    r.run("ragdoll.activate", {{"entity", "hero"}});
    r.engine.step(5);
    for (Entity b : bodies_of(r, hero)) r.run("scene.destroy", {{"id", r.world().id_of(b)}});
    r.engine.step(5);
    CHECK(doll(r, hero).state == RagdollState::Animated);
    const CommandResult refused = r.engine.commands().call("ragdoll.activate", {{"entity", "hero"}});
    CHECK_FALSE(refused.ok);
    CHECK(refused.error.dump().find("ragdoll.create") != std::string::npos);
}

TEST_CASE("Ragdoll.state can be written back to animated at any time") {
    Rag r(kPersonModel, "humanoid");
    add_floor(r);
    const Entity hero = add_doll(r, "hero");
    r.engine.step(2);
    const std::vector<Vec3> standing = joints(r.world(), hero);
    r.run("ragdoll.activate", {{"entity", "hero"}});
    r.engine.step(60);
    r.run("scene.set_component", {{"id", "hero"}, {"component", "Ragdoll"}, {"fields", {{"state", "animated"}}}});
    r.run("scene.set_component", {{"id", "hero"}, {"component", "Transform"}, {"fields", {{"position", {0, 0, 0}}}}});
    r.engine.step(2);
    CHECK(held(r, hero) == int(bodies_of(r, hero).size()));
    CHECK(farthest_step(standing, joints(r.world(), hero)) < 0.001f);
    CHECK(doll(r, hero).progress.empty());
}

TEST_CASE("a broken ragdoll joint stays broken through getting up and falling again") {
    Rag r(kPersonModel, "humanoid");
    add_floor(r);
    const Entity hero = add_doll(r, "hero");
    r.engine.step(2);
    const Entity last = bodies_of(r, hero).back();
    REQUIRE(r.world().get<Joint3D>(last) != nullptr);
    r.world().get<Joint3D>(last)->broken = true;
    knock_down(r, hero, "", {0, 20, -60});
    CHECK(r.world().get<Joint3D>(last)->broken);
    r.run("ragdoll.recover", {{"entity", "hero"}});
    REQUIRE(step_until(r, hero, RagdollState::Animated, 900) > 0);
    CHECK(held(r, hero) == int(bodies_of(r, hero).size()));
    CHECK(r.world().get<Joint3D>(last)->broken);
    r.run("ragdoll.activate", {{"entity", "hero"}});
    r.engine.step(10);
    CHECK(r.world().get<Joint3D>(last)->broken);
}

TEST_CASE("a ragdoll saved while it falls or gets up goes on after loading") {
    Rag r(kPersonModel, "humanoid");
    add_floor(r);
    Entity hero = add_doll(r, "hero", {0, 1, 0});
    add_get_ups(r, hero);
    r.engine.step(2);
    r.run("ragdoll.activate", {{"entity", "hero"}, {"impulse", {0, 0, 60}}});
    r.engine.step(20);
    const std::vector<Vec3> mid = joints(r.world(), hero);
    r.engine.step(1);
    const std::vector<Vec3> next = joints(r.world(), hero);
    r.run("scene.save", {{"path", "scenes/mid.scene.json"}});
    r.run("scene.load", {{"path", "scenes/mid.scene.json"}});
    hero = named(r, "hero");
    CHECK(doll(r, hero).state == RagdollState::Ragdoll);
    for (Entity b : bodies_of(r, hero)) CHECK_FALSE(r.world().get<BoneAttachment>(b)->enabled);
    r.engine.step(1);
    // It goes on moving as it did: each joint close to where its last step was taking it.
    const std::vector<Vec3> loaded = joints(r.world(), hero);
    float worst = 0.0f;
    for (std::size_t i = 0; i < loaded.size(); ++i)
        worst = std::max(worst, length(loaded[i] - (next[i] + (next[i] - mid[i]))));
    CHECK_MESSAGE(worst < 0.03f, "a joint is " << worst << " m from where it was going");

    knock_down(r, hero, "head", {});
    r.run("ragdoll.recover", {{"entity", "hero"}});
    r.engine.step(40);
    REQUIRE(doll(r, hero).state == RagdollState::GettingUp);
    const std::vector<Vec3> rising = joints(r.world(), hero);
    r.run("scene.save", {{"path", "scenes/rising.scene.json"}});
    r.run("scene.load", {{"path", "scenes/rising.scene.json"}});
    hero = named(r, "hero");
    CHECK(doll(r, hero).state == RagdollState::GettingUp);
    r.engine.step(1);
    CHECK_MESSAGE(farthest_step(rising, joints(r.world(), hero)) < 0.12f,
                  farthest_step(rising, joints(r.world(), hero)));
    CHECK(step_until(r, hero, RagdollState::Animated, 900) > 0);
    float low = 0.0f, high = 0.0f;
    bounds(joints(r.world(), hero), low, high);
    CHECK(high > 1.5f);
}

TEST_CASE("ragdolls simulate the same with 0, 1 and 8 job threads") {
    std::vector<std::uint64_t> hashes;
    for (const char* threads : {"0", "1", "8"}) {
        Rag r(kPersonModel, "humanoid", threads);
        add_floor(r);
        // Enough of them, in piles of four, for the pairs and the contacts to be shared out among the threads.
        const int dolls = 20;
        for (int i = 0; i < dolls; ++i)
            add_doll(r, "d" + std::to_string(i), {0.2f * float(i % 4) + 3.0f * float(i / 4), 2.0f * float(i % 4), 0});
        for (int i = 0; i < dolls; ++i) r.run("ragdoll.activate", {{"entity", "d" + std::to_string(i)}});
        r.engine.step(90);
        r.run("ragdoll.recover", {{"entity", "d0"}});
        r.engine.step(30);
        hashes.push_back(world_state_hash(r.world()).hash);
    }
    CHECK(hashes[0] == hashes[1]);
    CHECK(hashes[0] == hashes[2]);
}

TEST_CASE("fifty ragdolls go to sleep") {
    Rag r(kPersonModel, "humanoid");
    add_floor(r, 200.0f);
    add_doll(r, "hero", {-20, 0, 0});
    r.run("prefab.save", {{"id", "hero"}, {"path", "prefabs/doll.prefab.json"}});
    for (int i = 1; i < 50; ++i)
        r.run("scene.spawn", {{"prefab", "prefabs/doll.prefab.json"},
                              {"position", {float(i % 10) * 2.5f, 0.0f, float(i / 10) * 2.5f}}});
    r.engine.step(2);
    const std::vector<Entity> all = r.world().entities_with<Ragdoll>();
    REQUIRE(all.size() == 50);
    for (Entity e : all) r.run("ragdoll.activate", {{"entity", r.world().id_of(e)}});
    r.engine.step(900);  // 15 s: the last ones tremble a while before they lie still
    int awake = 0;
    for (Entity e : all) awake += int(bodies_of(r, e).size()) - sleepers(r, e);
    CHECK(awake == 0);
}

TEST_CASE("a ragdoll at rest is not drawn again and again under bone constraints") {
    Rag r(kPersonModel, "humanoid");
    add_floor(r);
    const Entity e = add_doll(r, "hero");
    r.run("scene.set_component",
          {{"id", "hero"},
           {"component", "BoneConstraints"},
           {"fields",
            {{"constraints",
              Json::array({{{"type", "rotation"}, {"bone", "head"}, {"source", "spine_2"}, {"weight", 0.5}}})}}}});
    r.engine.step(2);
    r.run("ragdoll.activate", {{"entity", "hero"}});
    for (int i = 0; i < 1200 && sleepers(r, e) < int(bodies_of(r, e).size()); ++i) r.engine.step(1);
    REQUIRE(sleepers(r, e) == int(bodies_of(r, e).size()));
    r.engine.step(2);
    const std::uint64_t drawn = r.world().get<Animator>(e)->rt.poseSerial;
    REQUIRE(r.world().get<BoneConstraints>(e)->rt.serial == drawn);  // the constraints are what is on screen
    r.engine.step(20);
    CHECK(r.world().get<Animator>(e)->rt.poseSerial == drawn);
}

TEST_CASE("over the budget the oldest ragdolls at rest freeze, and what hits them wakes them") {
    Rag r(kPersonModel, "humanoid");
    add_floor(r);
    r.world().settings().ragdollBudget = 1;
    const Entity first = add_doll(r, "first");
    const Entity second = add_doll(r, "second", {5, 0, 0});
    r.engine.step(2);
    r.run("ragdoll.activate", {{"entity", "first"}});
    r.engine.step(1);
    r.run("ragdoll.activate", {{"entity", "second"}});
    // The first one is frozen as soon as it rests, while the second still simulates: never one that is falling.
    bool frozenFirst = false;
    for (int i = 0; i < 480 && !frozenFirst; ++i) {
        r.engine.step(1);
        frozenFirst = sleepers(r, first) == int(bodies_of(r, first).size()) && sleepers(r, second) == 0;
        if (i < 20) CHECK(sleepers(r, first) == 0);
    }
    CHECK(frozenFirst);
    const std::vector<Vec3> frozen = joints(r.world(), first);
    r.engine.step(30);
    CHECK(farthest_step(frozen, joints(r.world(), first)) == 0.0f);
    const Vec3 pelvis = r.world().world_position(bodies_of(r, first).front());
    r.run("scene.spawn", {{"name", "crate"},
                          {"components",
                           {{"Transform", {{"position", {pelvis.x, pelvis.y + 1.0f, pelvis.z}}}},
                            {"RigidBody3D", {{"mass", 50}}},
                            {"Collider3D", {{"size", {0.4, 0.4, 0.4}}}}}}});
    r.engine.step(30);
    CHECK(sleepers(r, first) == 0);
    CHECK(farthest_step(frozen, joints(r.world(), first)) > 0.01f);
}

TEST_CASE("a CharacterController3D goes with its ragdoll and stands where it gets up") {
    Rag r(kPersonModel, "humanoid");
    add_floor(r);
    r.run("scene.spawn", {{"name", "hero"},
                          {"components",
                           {{"Transform", {{"position", {0, 0, 0}}}},
                            {"CharacterController3D", {{"radius", 0.3}, {"height", 1.8}, {"center", {0, 0.9, 0}}}},
                            {"Animator", {{"model", r.glb}}}}}});
    r.run("ragdoll.create", {{"entity", "hero"}});
    const Entity hero = named(r, "hero");
    r.engine.step(5);
    r.run("ragdoll.activate", {{"entity", "hero"}});
    r.engine.step(1);
    // The capsule does not throw the bodies away from inside it.
    for (Entity b : bodies_of(r, hero)) CHECK(length(r.world().get<RigidBody3D>(b)->velocity) < 1.0f);
    // A controller that goes on asking for its steps gets none, and no refusal.
    const Vec3 before = r.world().world_position(hero);
    const auto step = r.engine.physics().move_character(r.world(), hero, {0.5f, 0, 0});
    REQUIRE(step.has_value());
    CHECK(length(step->moved) == 0.0f);
    CHECK_FALSE(step->isGrounded);
    CHECK(length(r.world().world_position(hero) - before) == 0.0f);
    knock_down(r, hero, "head", {0, 0, 40.0f});
    const Vec3 pelvis = r.world().world_position(bodies_of(r, hero).front());
    CHECK(std::fabs(r.world().world_position(hero).x - pelvis.x) < 0.05f);
    CHECK(std::fabs(r.world().world_position(hero).z - pelvis.z) < 0.05f);
    const Rise up = get_up(r, hero);
    CHECK(up.steps > 0);
    r.engine.step(30);
    CHECK(std::fabs(r.world().world_position(hero).y) < 0.05f);
    CHECK(held(r, hero) == int(bodies_of(r, hero).size()));
}

TEST_CASE("a limp ragdoll ignores what moves its character, and the floating origin moves all of it") {
    Rag r(kPersonModel, "humanoid");
    add_floor(r);
    r.run("scene.spawn", {{"name", "cart"}, {"components", {{"Transform", Json::object()}}}});
    r.run("scene.spawn",
          {{"name", "hero"},
           {"parent", "cart"},
           {"components", {{"Transform", {{"position", {0, 1, 0}}}}, {"Animator", {{"model", r.glb}}}}}});
    r.run("ragdoll.create", {{"entity", "hero"}});
    const Entity hero = named(r, "hero");
    r.engine.step(2);
    knock_down(r, hero, "head", {0, 0, 30.0f});
    // A settled pelvis may still have a limb on its way down: what moves then is not the character's doing.
    for (int i = 0; i < 600 && sleepers(r, hero) < int(bodies_of(r, hero).size()); ++i) r.engine.step(1);
    REQUIRE(sleepers(r, hero) == int(bodies_of(r, hero).size()));
    const std::vector<Vec3> lying = joints(r.world(), hero);
    const Vec3 place = r.world().world_position(hero);
    for (int i = 0; i < 20; ++i) {
        r.world().get<Transform>(named(r, "cart"))->position.x += 0.1f;
        r.engine.step(1);
    }
    CHECK(farthest_step(lying, joints(r.world(), hero)) < 0.01f);
    CHECK(length(r.world().world_position(hero) - place) < 0.01f);  // back at the pelvis, though every body sleeps
    CHECK(sleepers(r, hero) == int(bodies_of(r, hero).size()));
    const Vec3 shift{1024, 0, 0};
    r.world().rebase(shift);
    r.engine.physics().origin_shifted(r.world(), shift);
    r.engine.step(2);
    const std::vector<Vec3> after = joints(r.world(), hero);
    for (std::size_t i = 0; i < after.size(); ++i) CHECK(length(after[i] - (lying[i] - shift)) < 0.01f);
}

TEST_CASE("a ragdoll with a roof over it waits to get up") {
    Rag r(kPersonModel, "humanoid");
    add_floor(r);
    const Entity hero = add_doll(r, "hero");
    r.engine.step(2);
    knock_down(r, hero, "head", {0, 0, 25.0f});
    const Vec3 pelvis = r.world().world_position(bodies_of(r, hero).front());
    r.run("scene.spawn",
          {{"name", "roof"},
           {"components",
            {{"Transform", {{"position", {pelvis.x, 0.9, pelvis.z}}}}, {"Collider3D", {{"size", {4, 0.2, 4}}}}}}});
    r.run("ragdoll.recover", {{"entity", "hero"}});
    r.engine.step(180);
    CHECK(doll(r, hero).state == RagdollState::Ragdoll);
    CHECK(doll(r, hero).progress.value("waiting", false));
    r.run("scene.destroy", {{"id", "roof"}});
    CHECK(step_until(r, hero, RagdollState::GettingUp, 180) > 0);
    CHECK(step_until(r, hero, RagdollState::Animated, 900) > 0);
}

TEST_CASE("ragdoll.activate and ragdoll.recover teach, and scripts call them") {
    Rag r(kPersonModel, "humanoid");
    add_floor(r);
    add_doll(r, "hero");
    r.engine.step(2);
    auto refusal = [&](const char* command, const Json& args) {
        const CommandResult got = r.engine.commands().call(command, args);
        REQUIRE_FALSE(got.ok);
        return got.error.dump();
    };
    CHECK(refusal("ragdoll.activate", {{"entity", "floor"}}).find("ragdoll.create") != std::string::npos);
    CHECK(refusal("ragdoll.activate", {{"entity", "hero"}, {"bone", "haed"}}).find("head") != std::string::npos);
    CHECK(refusal("ragdoll.recover", {{"entity", "hero"}}).find("animated") != std::string::npos);
    CHECK(refusal("ragdoll.activate", {{"entity", "nobody"}}).find("nobody") != std::string::npos);

    const Json on = r.run("script.eval", {{"code", "ragdoll.activate('hero', { impulse: [0, 0, 20], bone: 'head' })"}});
    CHECK(on.dump().find("\"ragdoll\"") != std::string::npos);
    r.engine.step(10);
    CHECK(held(r, named(r, "hero")) == 0);
    const Json up = r.run("script.eval", {{"code", "ragdoll.recover(world.find('hero'))"}});
    CHECK(up.dump().find("gettingUp") != std::string::npos);
}

namespace {

// Where the clip has every joint of the skin, whatever the bodies do.
std::vector<Vec3> clip_joints(World& w, Entity e) {
    const Animator& a = *w.get<Animator>(e);
    const Pose& p = a.rt.pose.translation.empty() ? rest_pose(*a.rt.skeleton) : a.rt.pose;
    const auto globals = pose_globals(*a.rt.skeleton, p);
    std::vector<Vec3> out;
    for (int j : a.rt.skeleton->skins.at(0).joints)
        out.push_back(w.world_matrix(e).transform_point(globals[std::size_t(j)].translation()));
    return out;
}

// Where the drawn skin has one bone.
Vec3 bone_at(World& w, Entity e, const std::string& bone) {
    const Animator& a = *w.get<Animator>(e);
    const int n = find_bone_node(*a.rt.skeleton, bone);
    REQUIRE_MESSAGE(n >= 0, bone);
    const Pose* p = animator_final_pose(w, e);
    const auto globals = pose_globals(*a.rt.skeleton, p ? *p : rest_pose(*a.rt.skeleton));
    return w.world_matrix(e).transform_point(globals[std::size_t(n)].translation());
}

Entity body_on(Rag& r, Entity e, const std::string& bone) {
    const RagdollBodies bodies = ragdoll_bodies(r.world(), e);
    const int i = bodies.find(bone);
    REQUIRE_MESSAGE(i >= 0, bone);
    return bodies.list[std::size_t(i)].body;
}

// Where the clip has one bone, whatever the bodies do.
Vec3 clip_bone_at(World& w, Entity e, const std::string& bone) {
    const Animator& a = *w.get<Animator>(e);
    const int n = find_bone_node(*a.rt.skeleton, bone);
    REQUIRE_MESSAGE(n >= 0, bone);
    const Pose& p = a.rt.pose.translation.empty() ? rest_pose(*a.rt.skeleton) : a.rt.pose;
    return w.world_matrix(e).transform_point(pose_globals(*a.rt.skeleton, p)[std::size_t(n)].translation());
}

void set_ragdoll(Rag& r, Entity e, const Json& fields) {
    r.run("scene.set_component", {{"id", r.world().id_of(e)}, {"component", "Ragdoll"}, {"fields", fields}});
}

void add_walk(Rag& r, Entity e) {
    r.ok("anim3d.generate",
         {{"rig", "assets/models/c.rig.json"}, {"kind", "walk"}, {"out", "assets/anim/walk.anim.json"}});
    r.run("scene.set_component", {{"id", r.world().id_of(e)},
                                  {"component", "Animator"},
                                  {"fields", {{"clips", {{"walk", "assets/anim/walk.anim.json"}}}, {"clip", "walk"}}}});
}

// The farthest a drawn joint gets from where the clip has it, over `steps`.
float follow_error(Rag& r, Entity e, int steps) {
    float worst = 0.0f;
    for (int i = 0; i < steps; ++i) {
        r.engine.step(1);
        worst = std::max(worst, farthest_step(clip_joints(r.world(), e), joints(r.world(), e)));
    }
    return worst;
}

int grab_entities(Rag& r) {
    int out = 0;
    for (Entity e : r.world().entities_with<Joint3D>())
        out += r.world().get<EntityInfo>(e)->name.starts_with("grab ") ? 1 : 0;
    return out;
}

void hit(Rag& r, Entity e, const std::string& bone, Vec3 impulse) {
    r.run("ragdoll.hit",
          {{"entity", r.world().id_of(e)}, {"bone", bone}, {"impulse", {impulse.x, impulse.y, impulse.z}}});
}

// Held by its bones again, nothing kept from the reaction and every joint as ragdoll.create left it.
void check_recovered(Rag& r, Entity e) {
    CHECK(held(r, e) == int(bodies_of(r, e).size()));
    CHECK_MESSAGE(doll(r, e).reactions.empty(), doll(r, e).reactions.dump());
    CHECK(doll(r, e).anchor.size() == 0);
    for (Entity b : bodies_of(r, e))
        if (const Joint3D* j = r.world().get<Joint3D>(b)) CHECK(j->motorHertz == 0.0f);
}

}  // namespace

TEST_CASE("a powered ragdoll follows its walk, and without power it hangs") {
    Rag r(kPersonModel, "humanoid");
    add_floor(r);
    const Entity hero = add_doll(r, "hero");
    add_walk(r, hero);
    r.engine.step(2);
    set_ragdoll(r, hero, {{"physicalFrom", {"spine_1"}}, {"power", 1.0}});
    r.engine.step(60);
    CHECK(held(r, hero) < int(bodies_of(r, hero).size()));
    const float powered = follow_error(r, hero, 120);
    CHECK_MESSAGE(powered < 0.12f, "a joint is " << powered << " m from the walk");
    set_ragdoll(r, hero, {{"power", 0.0}});
    r.engine.step(90);
    const float loose = follow_error(r, hero, 30);
    CHECK_MESSAGE(loose > 0.3f, "without power a joint is only " << loose << " m from the walk");
    set_ragdoll(r, hero, {{"physicalFrom", Json::array()}});
    r.engine.step(40);
    check_recovered(r, hero);
}

TEST_CASE("a powered ragdoll physical from the pelvis is balanced on its walk") {
    Rag r(kPersonModel, "humanoid");
    add_floor(r);
    const Entity hero = add_doll(r, "hero");
    add_walk(r, hero);
    r.engine.step(2);
    set_ragdoll(r, hero, {{"physicalFrom", {"root"}}, {"power", 1.0}, {"balance", 1.0}});
    r.engine.step(60);
    CHECK(held(r, hero) == 0);
    const float worst = follow_error(r, hero, 180);
    CHECK_MESSAGE(worst < 0.5f, "a joint is " << worst << " m from the walk");
    // It is the balance that keeps it up.
    set_ragdoll(r, hero, {{"balance", 0.0}});
    r.engine.step(120);
    CHECK(follow_error(r, hero, 30) > 0.8f);
}

TEST_CASE("a hit moves the arm, and the arm is back within its time") {
    Rag r(kPersonModel, "humanoid");
    add_floor(r);
    const Entity hero = add_doll(r, "hero");
    r.engine.step(5);
    const std::vector<Vec3> standing = joints(r.world(), hero);
    const Vec3 hand = bone_at(r.world(), hero, "hand_l"), foot = bone_at(r.world(), hero, "foot_l");
    hit(r, hero, "arm_upper_l", {0, 0, -12});
    float moved = 0.0f;
    for (int i = 0; i < 20; ++i) {
        r.engine.step(1);
        moved = std::max(moved, length(bone_at(r.world(), hero, "hand_l") - hand));
        CHECK(length(bone_at(r.world(), hero, "foot_l") - foot) < 1e-5f);
        CHECK(r.world().get<BoneAttachment>(body_on(r, hero, "thigh_l"))->enabled);
    }
    CHECK_MESSAGE(moved > 0.1f, "the hand moved " << moved << " m");
    CHECK(held(r, hero) < int(bodies_of(r, hero).size()));
    // 0.6 s of recovery and 0.25 s of blend.
    r.engine.step(34);
    check_recovered(r, hero);
    CHECK(farthest_step(standing, joints(r.world(), hero)) < 0.005f);
}

TEST_CASE("hits overlap, and the character is itself again after the last") {
    Rag r(kPersonModel, "humanoid");
    add_floor(r);
    const Entity hero = add_doll(r, "hero");
    r.engine.step(5);
    const std::vector<Vec3> standing = joints(r.world(), hero);
    hit(r, hero, "arm_lower_l", {0, 0, -10});
    r.engine.step(10);
    hit(r, hero, "arm_lower_r", {0, 0, -10});
    hit(r, hero, "head", {0, 0, -15});
    r.engine.step(20);
    hit(r, hero, "arm_lower_l", {0, 8, 0});
    CHECK(doll(r, hero).reactions.at("hits").size() == 4);
    float worst = 0.0f;
    std::vector<Vec3> was = joints(r.world(), hero);
    for (int i = 0; i < 90; ++i) {
        r.engine.step(1);
        const std::vector<Vec3> now = joints(r.world(), hero);
        worst = std::max(worst, farthest_step(was, now));
        was = now;
    }
    CHECK_MESSAGE(worst < 0.3f, "a joint moved " << worst << " m in one step");
    check_recovered(r, hero);
    CHECK(farthest_step(standing, joints(r.world(), hero)) < 0.005f);
    // A burst keeps the newest only.
    for (int i = 0; i < 100; ++i) hit(r, hero, "head", {0, 0, -0.1f});
    CHECK(doll(r, hero).reactions.at("hits").size() == kRagdollMostHits);
}

TEST_CASE("partial physics on the arms never moves the legs") {
    Rag r(kPersonModel, "humanoid");
    add_floor(r);
    const Entity hero = add_doll(r, "hero");
    r.engine.step(5);
    const float hands = bone_at(r.world(), hero, "hand_l").y;
    set_ragdoll(r, hero, {{"physicalFrom", {"arm_upper_l", "arm_upper_r"}}});
    for (int i = 0; i < 120; ++i) {
        r.world().get<Transform>(hero)->position.x += i < 60 ? 0.02f : 0.0f;
        r.engine.step(1);
        const std::vector<Vec3> drawn = joints(r.world(), hero), clip = clip_joints(r.world(), hero);
        for (const char* bone : {"foot_l", "foot_r", "head"}) {
            const Vec3 at = bone_at(r.world(), hero, bone);
            float nearest = 1e9f;
            for (const Vec3& p : clip) nearest = std::min(nearest, length(p - at));
            CHECK(nearest < 1e-4f);
        }
    }
    CHECK(r.world().get<BoneAttachment>(body_on(r, hero, "thigh_l"))->enabled);
    CHECK_FALSE(r.world().get<BoneAttachment>(body_on(r, hero, "arm_upper_l"))->enabled);
    CHECK(hands - bone_at(r.world(), hero, "hand_l").y > 0.2f);  // limp arms hang as far as the shoulder lets them
    // The arms came along with the character.
    CHECK(std::fabs(bone_at(r.world(), hero, "hand_l").x - r.world().world_position(hero).x) < 0.7f);
    set_ragdoll(r, hero, {{"physicalFrom", Json::array()}});
    r.engine.step(30);
    check_recovered(r, hero);
    CHECK(std::fabs(hands - bone_at(r.world(), hero, "hand_l").y) < 0.005f);
}

TEST_CASE("power 0 is the plain ragdoll, whatever strengths and balance say") {
    std::vector<std::vector<Vec3>> ends;
    for (const bool dressed : {false, true}) {
        Rag r(kPersonModel, "humanoid");
        add_floor(r);
        const Entity hero = add_doll(r, "hero");
        if (dressed) set_ragdoll(r, hero, {{"strengths", {{"head", 2.0}}}, {"balance", 1.0}});
        r.engine.step(2);
        knock_down(r, hero, "head", {0, 0, 30});
        ends.push_back(joints(r.world(), hero));
        for (Entity b : bodies_of(r, hero))
            if (const Joint3D* j = r.world().get<Joint3D>(b)) CHECK(j->motorHertz == 0.0f);
    }
    CHECK(farthest_step(ends[0], ends[1]) == 0.0f);
}

TEST_CASE("a limp ragdoll with power holds its pose, and gives its joints back to get up") {
    Rag r(kPersonModel, "humanoid");
    add_floor(r);
    const Entity hero = add_doll(r, "hero", {0, 2, 0});
    set_ragdoll(r, hero, {{"power", 1.0}});
    r.engine.step(2);
    const float tall = bone_at(r.world(), hero, "head").y - bone_at(r.world(), hero, "foot_l").y;
    r.run("ragdoll.activate", {{"entity", "hero"}, {"impulse", {0, 0, 40}}});
    r.engine.step(240);
    // Down, but still straight: head to foot as far apart as standing.
    CHECK(bone_at(r.world(), hero, "head").y < 0.8f);
    const float now = length(bone_at(r.world(), hero, "head") - bone_at(r.world(), hero, "foot_l"));
    CHECK_MESSAGE(now > 0.85f * tall, "head to foot " << now << " of " << tall);
    r.run("ragdoll.recover", {{"entity", "hero"}});
    REQUIRE(step_until(r, hero, RagdollState::Animated, 900) > 0);
    r.engine.step(2);
    check_recovered(r, hero);
}

TEST_CASE("a grabbed hand drags the ragdoll 5 m, and release lets it go") {
    Rag r(kPersonModel, "humanoid");
    add_floor(r);
    const Entity hero = add_doll(r, "hero");
    r.engine.step(2);
    knock_down(r, hero, "head", {0, 0, 30});
    const Vec3 start = bone_at(r.world(), hero, "hand_r");
    const float pelvis = r.world().world_position(body_on(r, hero, "root")).x;
    Vec3 target = start;
    for (int i = 0; i < 150; ++i) {
        target.x = start.x + 5.0f * float(i + 1) / 150.0f;
        target.y = start.y + 1.0f * std::min(1.0f, float(i) / 30.0f);
        r.run("ragdoll.grab", {{"entity", "hero"}, {"bone", "hand_r"}, {"to", {target.x, target.y, target.z}}});
        r.engine.step(1);
    }
    r.engine.step(60);
    CHECK(grab_entities(r) == 1);
    CHECK_MESSAGE(length(bone_at(r.world(), hero, "hand_r") - target) < 0.15f,
                  length(bone_at(r.world(), hero, "hand_r") - target));
    CHECK(r.world().world_position(body_on(r, hero, "root")).x - pelvis > 3.5f);
    CHECK(doll(r, hero).state == RagdollState::Ragdoll);
    const Json released = r.run("ragdoll.release", {{"entity", "hero"}});
    CHECK(released.at("released") == 1);
    r.engine.step(90);
    CHECK(grab_entities(r) == 0);
    CHECK(bone_at(r.world(), hero, "hand_r").y < 0.5f);
}

TEST_CASE("a grab breaks over its breakForce and says so") {
    for (const float force : {150.0f, 50000.0f}) {
        CAPTURE(force);
        Rag r(kPersonModel, "humanoid");
        add_floor(r);
        const Entity hero = add_doll(r, "hero");
        r.engine.step(2);
        knock_down(r, hero, "head", {0, 0, 30});
        r.run("script.eval", {{"code", "globalThis.freed = []; world.on('ragdoll.released', e => freed.push(e))"}});
        const Vec3 at = r.world().world_position(body_on(r, hero, "root"));
        r.run("ragdoll.grab",
              {{"entity", "hero"}, {"bone", "root"}, {"to", {at.x, at.y + 1.5f, at.z}}, {"breakForce", force}});
        r.engine.step(180);
        const bool holds = force > 1000.0f;
        CHECK(grab_entities(r) == (holds ? 1 : 0));
        CHECK(doll(r, hero).reactions.contains("grabs") == holds);
        CHECK((r.world().world_position(body_on(r, hero, "root")).y > 1.0f) == holds);
        const std::string said = r.run("script.eval", {{"code", "JSON.stringify(freed)"}}).dump();
        CHECK((said.find("broken") != std::string::npos) == !holds);
    }
}

TEST_CASE("a crate without a joint of its own holds the hand and is pulled by it") {
    Rag r(kPersonModel, "humanoid");
    add_floor(r);
    const Entity hero = add_doll(r, "hero");
    r.engine.step(2);
    const Vec3 hand = bone_at(r.world(), hero, "hand_r");
    r.run("scene.spawn", {{"name", "crate"},
                          {"components",
                           {{"Transform", {{"position", {hand.x, hand.y, hand.z}}}},
                            {"RigidBody3D", {{"mass", 40}}},
                            {"Collider3D", {{"size", {0.3, 0.3, 0.3}}}}}}});
    const Entity crate = named(r, "crate");
    r.run("ragdoll.grab", {{"entity", "hero"}, {"bone", "hand_r"}, {"to", "crate"}});
    REQUIRE(r.world().get<Joint3D>(crate) != nullptr);
    r.engine.step(90);
    CHECK(grab_entities(r) == 0);
    // The arm cannot hold 40 kg against gravity: the crate hangs from it, over the floor.
    CHECK(length(r.world().world_position(crate) - bone_at(r.world(), hero, "hand_r")) < 0.3f);
    CHECK(r.world().world_position(crate).y > 0.3f);
    r.run("ragdoll.release", {{"entity", "hero"}});
    CHECK(r.world().get<Joint3D>(crate) == nullptr);
    r.engine.step(60);
    CHECK(r.world().world_position(crate).y < 0.3f);
    check_recovered(r, hero);
}

TEST_CASE("powered ragdolls of another size recover from hits and follow") {
    for (const float scale : {0.5f, 3.0f}) {
        CAPTURE(scale);
        Rag r(kPersonModel, "humanoid");
        add_floor(r);
        const Entity hero = add_doll(r, "hero", {}, scale);
        add_walk(r, hero);
        r.engine.step(2);
        set_ragdoll(r, hero, {{"physicalFrom", {"spine_1"}}, {"power", 1.0}});
        r.engine.step(60);
        const float worst = follow_error(r, hero, 90);
        CHECK_MESSAGE(worst < 0.2f * scale, "a joint is " << worst << " m from the walk");
        set_ragdoll(r, hero, {{"physicalFrom", Json::array()}});
        r.engine.step(30);
        const float mass = scale * scale * scale;
        auto off = [&] { return length(bone_at(r.world(), hero, "hand_l") - clip_bone_at(r.world(), hero, "hand_l")); };
        CHECK(off() < 0.005f * scale);
        hit(r, hero, "arm_upper_l", {0, 0, -12.0f * mass * scale});
        float moved = 0.0f;
        for (int i = 0; i < 20; ++i) {
            r.engine.step(1);
            moved = std::max(moved, off());
        }
        CHECK_MESSAGE(moved > 0.05f * scale, "the hit moved the hand " << moved << " m from the walk");
        r.engine.step(40);
        check_recovered(r, hero);
    }
}

TEST_CASE("full power on light bodies does not shake at rest") {
    Rag r(kPersonModel, "humanoid");
    add_floor(r);
    const Entity hero = add_doll(r, "hero");
    r.engine.step(2);
    for (Entity b : bodies_of(r, hero)) r.world().get<RigidBody3D>(b)->mass = 1.0f;
    set_ragdoll(r, hero, {{"physicalFrom", {"root"}}, {"power", 1.0}, {"balance", 1.0}});
    r.engine.step(240);
    float spin = 0.0f;
    for (int i = 0; i < 60; ++i) {
        r.engine.step(1);
        for (Entity b : bodies_of(r, hero))
            spin = std::max(spin, length(r.world().get<RigidBody3D>(b)->angularVelocity));
    }
    CHECK_MESSAGE(spin < 15.0f, "a body turns at " << spin << " deg/s at rest");
}

TEST_CASE("a powered ragdoll at rest sleeps, and a new pose wakes it") {
    Rag r(kPersonModel, "humanoid");
    add_floor(r);
    const Entity hero = add_doll(r, "hero");
    r.engine.step(2);
    set_ragdoll(r, hero, {{"physicalFrom", {"spine_1"}}, {"power", 1.0}});
    r.engine.step(360);
    const int free = int(bodies_of(r, hero).size()) - held(r, hero);
    REQUIRE(free > 3);
    int asleep = 0;
    for (Entity b : bodies_of(r, hero))
        asleep += !r.world().get<BoneAttachment>(b)->enabled && r.engine.physics().sleeping3d(b) ? 1 : 0;
    CHECK(asleep == free);
    add_walk(r, hero);
    r.engine.step(10);
    CHECK(sleepers(r, hero) < free);
    r.engine.step(60);  // from arms held out to arms down is a long way
    CHECK(follow_error(r, hero, 60) < 0.2f);
}

TEST_CASE("a ragdoll saved in the middle of a hit and a grab goes on after loading") {
    Rag r(kPersonModel, "humanoid");
    add_floor(r);
    Entity hero = add_doll(r, "hero");
    r.engine.step(5);
    const std::vector<Vec3> standing = joints(r.world(), hero);
    hit(r, hero, "arm_lower_l", {0, 0, -12});
    const Vec3 hand = bone_at(r.world(), hero, "hand_r");
    r.run("ragdoll.grab", {{"entity", "hero"}, {"bone", "hand_r"}, {"to", {hand.x, hand.y + 0.3f, hand.z}}});
    r.engine.step(10);
    const std::vector<Vec3> mid = joints(r.world(), hero);
    r.run("scene.save", {{"path", "scenes/mid.scene.json"}});
    r.run("scene.load", {{"path", "scenes/mid.scene.json"}});
    hero = named(r, "hero");
    CHECK(doll(r, hero).reactions.at("hits").size() == 1);
    CHECK(doll(r, hero).reactions.at("grabs").size() == 1);
    r.engine.step(1);
    CHECK(farthest_step(mid, joints(r.world(), hero)) < 0.12f);
    r.engine.step(60);
    CHECK_FALSE(doll(r, hero).reactions.contains("hits"));
    CHECK(grab_entities(r) == 1);
    r.run("ragdoll.release", {{"entity", "hero"}});
    r.engine.step(30);
    check_recovered(r, hero);
    CHECK(farthest_step(standing, joints(r.world(), hero)) < 0.005f);
}

// One hash on every platform, like the physics replay of engine/physics/tests/test_determinism.cpp: what a powered
// ragdoll's bodies do while it is pushed over, bit for bit. A change of the simulation that moves every platform alike
// updates the value; a platform that alone differs is not deterministic (rig.create, ragdoll.create or the simulation:
// `made` is the pose and the speeds before the first step).
TEST_CASE("ragdoll replay hash: a powered ragdoll falling gives the committed value on every platform") {
    Rag r(kPersonModel, "humanoid");
    add_floor(r);
    const Entity hero = add_doll(r, "hero", {0, 0.5f, 0});
    set_ragdoll(r, hero, {{"power", 0.5}});
    const std::vector<Entity> bodies = bodies_of(r, hero);
    auto feed = [&](Sha256& h) {
        for (Entity b : bodies) {
            const Mat4 at = r.world().world_matrix(b);
            h.update(at.m, sizeof at.m);
            const RigidBody3D& rb = *r.world().get<RigidBody3D>(b);
            h.update(&rb.velocity, sizeof rb.velocity);
            h.update(&rb.angularVelocity, sizeof rb.angularVelocity);
        }
    };
    Sha256 made, fall;
    feed(made);
    r.run("ragdoll.activate", {{"entity", "hero"}, {"impulse", {0, 0, -40}}, {"bone", "head"}});
    for (int i = 0; i < 12; ++i) {
        r.engine.step(10);
        feed(fall);
    }
    CHECK(r.world().world_position(body_on(r, hero, "root")).y < 0.5f);  // it did fall
    const std::string got = fall.finish_hex().substr(0, 16);
    const std::string first = made.finish_hex().substr(0, 16);
    // In the log of every platform, so that a difference says whether the character was already made otherwise.
    MESSAGE("ragdoll replay on ", FA_PLATFORM_NAME, ": ", got, " (made ", first, ")");
    CHECK(got == "1fc4d981c81742df");
}

TEST_CASE("powered and hit ragdolls simulate the same with 0, 1 and 8 job threads") {
    std::vector<std::uint64_t> hashes;
    for (const char* threads : {"0", "1", "8"}) {
        Rag r(kPersonModel, "humanoid", threads);
        add_floor(r);
        const int dolls = 20;
        for (int i = 0; i < dolls; ++i) {
            const std::string name = "d" + std::to_string(i);
            const Entity e = add_doll(r, name, {0.5f * float(i % 4) + 3.0f * float(i / 4), 0, 0.0f});
            set_ragdoll(r, e, {{"physicalFrom", {i % 2 ? "root" : "spine_1"}}, {"power", 0.6}, {"balance", 0.8}});
        }
        r.engine.step(10);
        for (int i = 0; i < dolls; ++i) hit(r, named(r, "d" + std::to_string(i)), "head", {0, 0, -float(5 + i)});
        r.engine.step(20);
        r.run("ragdoll.activate", {{"entity", "d0"}});
        r.run("ragdoll.grab", {{"entity", "d1"}, {"bone", "hand_r"}, {"to", {0, 2, 1}}});
        r.engine.step(60);
        hashes.push_back(world_state_hash(r.world()).hash);
    }
    CHECK(hashes[0] == hashes[1]);
    CHECK(hashes[0] == hashes[2]);
}

TEST_CASE("ragdoll.hit, grab and release teach, take a body for the entity, and scripts call them") {
    Rag r(kPersonModel, "humanoid");
    add_floor(r);
    const Entity hero = add_doll(r, "hero");
    r.engine.step(2);
    auto refusal = [&](const char* command, const Json& args) {
        const CommandResult got = r.engine.commands().call(command, args);
        REQUIRE_FALSE(got.ok);
        return got.error.dump();
    };
    const Json push = {0, 0, -5};
    CHECK(refusal("ragdoll.hit", {{"entity", "hero"}, {"impulse", push}}).find("point") != std::string::npos);
    CHECK(refusal("ragdoll.hit", {{"entity", "hero"}, {"bone", "haed"}, {"impulse", push}}).find("head") !=
          std::string::npos);
    CHECK(refusal("ragdoll.hit", {{"entity", "floor"}, {"impulse", push}}).find("ragdoll.create") != std::string::npos);
    CHECK(refusal("ragdoll.grab", {{"entity", "hero"}, {"to", {0, 1, 0}}}).find("bone") != std::string::npos);
    CHECK(refusal("ragdoll.grab", {{"entity", "hero"}, {"bone", "head"}, {"to", "nobody"}}).find("nobody") !=
          std::string::npos);
    CHECK(refusal("ragdoll.grab", {{"entity", "hero"}, {"bone", "head"}, {"to", "hero"}}).find("itself") !=
          std::string::npos);
    CHECK(r.run("ragdoll.release", {{"entity", "hero"}}).at("released") == 0);

    // What a raycast hits is a body: it stands for its character and bone.
    const std::string head = r.world().id_of(body_on(r, hero, "head"));
    const Vec3 at = r.world().world_position(body_on(r, hero, "head"));
    const Json struck =
        r.run("ragdoll.hit", {{"entity", head}, {"point", {at.x, at.y, at.z + 0.1f}}, {"impulse", push}});
    CHECK(struck.at("entity") == r.world().id_of(hero));
    CHECK(struck.at("bone").get<std::string>() == "head");
    const Json near = r.run("ragdoll.hit", {{"entity", "hero"}, {"point", {at.x, at.y, at.z}}, {"impulse", push}});
    CHECK(near.at("bone").get<std::string>() == "head");
    r.engine.step(70);
    check_recovered(r, hero);

    r.run("script.eval", {{"code", "ragdoll.hit(world.find('hero'), { bone: 'head', impulse: [0, 0, -5] });"
                                   "ragdoll.grab('hero', { bone: 'hand_r', to: [1, 2, 0] })"}});
    r.engine.step(5);
    CHECK(doll(r, hero).reactions.at("hits").size() == 1);
    CHECK(grab_entities(r) == 1);
    const Json freed = r.run("script.eval", {{"code", "ragdoll.release('hero')"}});
    CHECK(freed.at("value") == 1);
    r.engine.step(1);
    CHECK(grab_entities(r) == 0);

    // Strong enough, a hit knocks it down.
    set_ragdoll(r, hero, {{"fallImpulse", 50.0}});
    CHECK(r.run("ragdoll.hit", {{"entity", "hero"}, {"bone", "head"}, {"impulse", {0, 0, -30}}}).at("knockedDown") ==
          false);
    CHECK(r.run("ragdoll.hit", {{"entity", "hero"}, {"bone", "head"}, {"impulse", {0, 0, -60}}}).at("knockedDown") ==
          true);
    r.engine.step(2);
    CHECK(doll(r, hero).state == RagdollState::Ragdoll);
    CHECK(held(r, hero) == 0);

    r.run("scene.spawn", {{"name", "wide"},
                          {"components", {{"Transform", {{"scale", {2, 1, 1}}}}, {"Animator", {{"model", r.glb}}}}}});
    CHECK(r.refusal({{"entity", "wide"}}).find("every axis") != std::string::npos);
}

namespace {

void add_crate(Rag& r, Entity e, const std::string& bone) {
    const Vec3 at = bone_at(r.world(), e, bone);
    r.run("scene.spawn", {{"name", "crate"},
                          {"components",
                           {{"Transform", {{"position", {at.x, at.y, at.z}}}},
                            {"RigidBody3D", {{"mass", 2}}},
                            {"Collider3D", {{"size", {0.2, 0.2, 0.2}}}}}}});
}

void listen_released(Rag& r) {
    r.run("script.eval", {{"code", "globalThis.freed = []; world.on('ragdoll.released', e => freed.push(e))"}});
}

int released(Rag& r) { return r.run("script.eval", {{"code", "freed.length"}}).at("value").get<int>(); }

// A powered character holding a crate that had no joint in one hand, and a point in the other.
Entity add_holder(Rag& r) {
    add_floor(r);
    const Entity hero = add_doll(r, "hero");
    r.engine.step(2);
    set_ragdoll(r, hero, {{"physicalFrom", {"spine_1"}}, {"power", 1.0}});
    add_crate(r, hero, "hand_r");
    r.run("ragdoll.grab", {{"entity", "hero"}, {"bone", "hand_r"}, {"to", "crate"}});
    const Vec3 hand = bone_at(r.world(), hero, "hand_l");
    r.run("ragdoll.grab", {{"entity", "hero"}, {"bone", "hand_l"}, {"to", {hand.x, hand.y + 0.2f, hand.z}}});
    r.engine.step(20);
    return hero;
}

void check_as_created(Rag& r, const std::vector<Entity>& bodies) {
    for (Entity b : bodies) {
        CHECK(r.world().get<BoneAttachment>(b)->enabled);
        CHECK(r.world().get<RigidBody3D>(b)->gravityScale == 1.0f);
        if (const Joint3D* j = r.world().get<Joint3D>(b)) CHECK(j->motorHertz == 0.0f);
    }
}

}  // namespace

TEST_CASE("only a hit that covers the pelvis pulls it to the animation") {
    Rag r(kPersonModel, "humanoid");
    add_floor(r);
    const Entity hero = add_doll(r, "hero");
    r.engine.step(2);
    set_ragdoll(r, hero, {{"physicalFrom", {"root"}}, {"power", 0.0}, {"balance", 0.0}});
    r.engine.step(180);
    const Entity pelvis = body_on(r, hero, "root");
    REQUIRE(r.world().world_position(pelvis).y < 0.5f);
    hit(r, hero, "arm_lower_l", {0, 0, -3});
    float highest = 0.0f;
    for (int i = 0; i < 30; ++i) {
        r.engine.step(1);
        CHECK_FALSE(doll(r, hero).reactions.contains("aim"));
        highest = std::max(highest, r.world().world_position(pelvis).y);
    }
    CHECK(highest < 0.5f);
    hit(r, hero, "root", {0, 0, -1});
    r.engine.step(5);
    CHECK(doll(r, hero).reactions.contains("aim"));
}

TEST_CASE("past a broken joint a part falls, whatever the power") {
    Rag r(kPersonModel, "humanoid");
    add_floor(r);
    const Entity hero = add_doll(r, "hero");
    r.engine.step(2);
    set_ragdoll(r, hero, {{"physicalFrom", {"spine_1"}}, {"power", 1.0}});
    r.engine.step(60);
    const Entity forearm = body_on(r, hero, "arm_lower_l");
    const Entity hand = body_on(r, hero, "hand_l");
    REQUIRE(r.world().world_position(forearm).y > 1.0f);
    r.world().get<Joint3D>(forearm)->broken = true;
    r.engine.step(120);
    CHECK(r.world().world_position(forearm).y < 0.3f);
    CHECK(r.world().world_position(hand).y < 0.3f);
    CHECK(r.world().get<RigidBody3D>(forearm)->gravityScale == 1.0f);
    CHECK(r.world().get<Joint3D>(forearm)->motorHertz == 0.0f);
    CHECK(r.world().world_position(body_on(r, hero, "arm_upper_l")).y > 1.0f);
}

TEST_CASE("asked to get up a ragdoll lets go at once, and held again it does not try") {
    Rag r(kPersonModel, "humanoid");
    add_floor(r);
    const Entity hero = add_doll(r, "hero");
    r.engine.step(2);
    knock_down(r, hero, "head", {0, 0, 25.0f});
    const Vec3 pelvis = r.world().world_position(body_on(r, hero, "root"));
    r.run("scene.spawn",
          {{"name", "roof"},
           {"components",
            {{"Transform", {{"position", {pelvis.x, 0.9, pelvis.z}}}}, {"Collider3D", {{"size", {4, 0.2, 4}}}}}}});
    auto grab_hand = [&] {
        const Vec3 hand = r.world().world_position(body_on(r, hero, "hand_r"));
        r.run("ragdoll.grab", {{"entity", "hero"}, {"bone", "hand_r"}, {"to", {hand.x, hand.y, hand.z}}});
    };
    listen_released(r);
    grab_hand();
    r.engine.step(5);
    r.run("ragdoll.recover", {{"entity", "hero"}});
    r.engine.step(5);
    CHECK(grab_entities(r) == 0);
    CHECK(released(r) == 1);
    REQUIRE(doll(r, hero).state == RagdollState::Ragdoll);
    REQUIRE(doll(r, hero).progress.value("waiting", false));

    grab_hand();
    r.engine.step(2);
    const int retry = doll(r, hero).progress.value("retry", -1);
    r.run("scene.destroy", {{"id", "roof"}});
    r.engine.step(180);
    CHECK(doll(r, hero).state == RagdollState::Ragdoll);
    CHECK(doll(r, hero).progress.value("retry", -1) == retry);
    CHECK(grab_entities(r) == 1);
    r.run("ragdoll.release", {{"entity", "hero"}});
    r.engine.step(2);
    CHECK(released(r) == 2);
    CHECK(step_until(r, hero, RagdollState::GettingUp, 180) > 0);
    CHECK(step_until(r, hero, RagdollState::Animated, 900) > 0);
}

TEST_CASE("rubbish in Ragdoll.reactions is dropped, not obeyed") {
    Rag r(kPersonModel, "humanoid");
    add_floor(r);
    const Entity hero = add_doll(r, "hero");
    r.engine.step(2);
    set_ragdoll(r, hero, {{"physicalFrom", {"root"}}, {"power", 1.0}, {"balance", 1.0}});
    r.engine.step(2);
    const std::string rubbish[] = {
        R"({"free":3,"hits":"x","grabs":4,"muscles":5,"at":6,"aim":7,"calm":"y","other":true})",
        R"({"free":[1,"head",null],"hits":[1,{"bone":5},{"bone":"head","t":"x","time":1e300,"fade":-5,)"
        R"("strength":1e99,"impulse":["a",1,2],"point":[1]}]})",
        R"({"hits":[{"bone":"head","t":0,"time":1,"fade":1,"strength":1,"impulse":[1e300,0,0]}]})",
        R"({"grabs":[null,{"bone":3},{"bone":"head","joint":5,"to":7,"own":"x","point":"no","strength":1e99}]})",
        R"({"muscles":{"head":[1,2],"spine_1":["a",0,0,0,0,0,1],"arm_lower_l":[1e300,0,0,0,0,0,1e300],"x":7}})",
        R"({"at":[1,"x",2,5],"aim":["a",1,2],"calm":1e300})",
        R"({"at":[1e300,0,0,"x"],"aim":[1e300,0,0],"calm":-1e300})",
        R"({"at":[1,2,3],"aim":[1]})",
    };
    for (const std::string& bad : rubbish) {
        CAPTURE(bad);
        set_ragdoll(r, hero, {{"reactions", parse_json(bad, "reactions").value()}});
        REQUIRE_NOTHROW(r.engine.step(3));
        for (Entity b : bodies_of(r, hero)) CHECK(length(r.world().world_position(b)) < 100.0f);
        set_ragdoll(r, hero, {{"reactions", parse_json(bad, "reactions").value()}});
        r.run("ragdoll.release", {{"entity", "hero"}});
        set_ragdoll(r, hero, {{"reactions", parse_json(bad, "reactions").value()}});
        r.run("ragdoll.hit", {{"entity", "hero"}, {"bone", "head"}, {"impulse", {0, 0, -1}}});
        REQUIRE_NOTHROW(r.engine.step(3));
    }
}

TEST_CASE("a character that goes away lets go of what it holds first") {
    for (const std::string way : {"destroyed", "without its Ragdoll", "inactive"}) {
        for (const bool loaded : {false, true}) {
            CAPTURE(way);
            CAPTURE(loaded);
            Rag r(kPersonModel, "humanoid");
            Entity hero = add_holder(r);
            if (loaded) {
                r.run("scene.save", {{"path", "scenes/held.scene.json"}});
                r.run("scene.load", {{"path", "scenes/held.scene.json"}});
                hero = named(r, "hero");
            }
            const Entity crate = named(r, "crate");
            REQUIRE(r.world().get<Joint3D>(crate) != nullptr);
            REQUIRE(grab_entities(r) == 1);
            const std::vector<Entity> bodies = bodies_of(r, hero);
            listen_released(r);
            if (way == "destroyed")
                r.run("scene.destroy", {{"id", "hero"}});
            else if (way == "inactive")
                r.world().set_active(hero, false);
            else
                r.run("scene.remove_component", {{"id", "hero"}, {"component", "Ragdoll"}});
            r.engine.step(3);
            CHECK(r.world().get<Joint3D>(crate) == nullptr);
            CHECK(grab_entities(r) == 0);
            CHECK(released(r) == 2);
            if (way != "destroyed") check_as_created(r, bodies);
        }
    }
}

TEST_CASE("a copy of a character that holds something takes none of its holds") {
    for (const bool prefab : {false, true}) {
        CAPTURE(prefab);
        Rag r(kPersonModel, "humanoid");
        const Entity hero = add_holder(r);
        const Entity crate = named(r, "crate");
        const Entity hand = body_on(r, hero, "hand_r");
        if (prefab) {
            r.run("prefab.save", {{"id", "hero"}, {"path", "prefabs/holder.prefab.json"}});
            r.run("scene.spawn", {{"prefab", "prefabs/holder.prefab.json"}, {"name", "hero copy"}});
        } else {
            const Json copied = r.run("scene.copy_entities", {{"ids", {r.world().id_of(hero)}}});
            r.run("scene.paste_entities",
                  {{"text", copied.at("text")}, {"keepParents", true}, {"nameSuffix", " copy"}});
        }
        const Entity twin = named(r, "hero copy");
        r.run("scene.set_component",
              {{"id", r.world().id_of(twin)}, {"component", "Transform"}, {"fields", {{"position", {4, 0, 0}}}}});
        r.engine.step(5);
        CHECK_FALSE(doll(r, twin).reactions.contains("grabs"));
        CHECK(grab_entities(r) == 1);
        REQUIRE(r.world().get<Joint3D>(crate) != nullptr);
        CHECK(r.world().get<Joint3D>(crate)->connected == hand);
        CHECK(r.run("ragdoll.release", {{"entity", r.world().id_of(twin)}}).at("released") == 0);
        set_ragdoll(r, twin, {{"physicalFrom", Json::array()}});
        r.engine.step(40);
        check_recovered(r, twin);
        check_as_created(r, bodies_of(r, twin));
        r.run("scene.destroy", {{"id", r.world().id_of(twin)}});
        r.engine.step(3);
        CHECK(r.world().get<Joint3D>(crate) != nullptr);
        CHECK(grab_entities(r) == 1);
        CHECK(doll(r, hero).reactions.at("grabs").size() == 2);
    }
}

TEST_CASE("a body taken off the character while it is held is released as the others are") {
    Rag r(kPersonModel, "humanoid");
    const Entity hero = add_holder(r);
    const Entity crate = named(r, "crate");
    const Entity hand = body_on(r, hero, "hand_r");
    REQUIRE(r.world().get<Joint3D>(crate)->connected == hand);
    listen_released(r);
    r.world().set_parent(hand, Entity{}, true);
    r.engine.step(5);
    CHECK(doll(r, hero).reactions.at("grabs").size() == 2);
    CHECK(released(r) == 0);
    CHECK(r.run("ragdoll.release", {{"entity", "hero"}}).at("released") == 2);
    r.engine.step(2);
    CHECK(released(r) == 2);
    CHECK(r.world().get<Joint3D>(crate) == nullptr);
    CHECK(grab_entities(r) == 0);
}

TEST_CASE("a copy made where the original is not sends nothing and leaves a joint of the game's own") {
    for (const std::string there : {"a joint of the game's", "no joint", "nothing"}) {
        CAPTURE(there);
        Rag r(kPersonModel, "humanoid");
        const Entity hero = add_holder(r);
        r.run("prefab.save", {{"id", "hero"}, {"path", "prefabs/holder.prefab.json"}});
        r.run("scene.destroy", {{"id", r.world().id_of(hero)}});
        r.engine.step(2);
        const Entity crate = named(r, "crate");  // the name and the id the copy's record names
        const std::string crate_id = r.world().id_of(crate);
        REQUIRE(r.world().get<Joint3D>(crate) == nullptr);
        if (there == "a joint of the game's")
            r.run("scene.set_component",
                  {{"id", crate_id}, {"component", "Joint3D"}, {"fields", {{"type", "distance"}}}});
        else if (there == "nothing")
            r.run("scene.destroy", {{"id", crate_id}});
        listen_released(r);
        r.run("scene.spawn", {{"prefab", "prefabs/holder.prefab.json"}, {"name", "hero copy"}});
        const Entity twin = named(r, "hero copy");
        r.engine.step(5);
        CHECK_FALSE(doll(r, twin).reactions.contains("grabs"));
        CHECK(grab_entities(r) == 0);
        CHECK(r.run("ragdoll.release", {{"entity", r.world().id_of(twin)}}).at("released") == 0);
        r.run("scene.destroy", {{"id", r.world().id_of(twin)}});
        r.engine.step(3);
        CHECK(released(r) == 0);
        if (there == "a joint of the game's") {
            REQUIRE(r.world().get<Joint3D>(crate) != nullptr);
            CHECK(r.world().get<Joint3D>(crate)->type == JointType3D::Distance);
        }
    }
}
