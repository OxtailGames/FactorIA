// The Ragdoll component (docs/animation/ANIMATION_RAGDOLL.md): going limp and getting up in a running game, on a
// rig.create humanoid with the bodies of ragdoll.create.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <memory>
#include <string>
#include <vector>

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
