// The slim "playable" player (M89): without Physics3D in the profile a Physics has no 3D back-end, and the 2D one is untouched.
// The physics library is built without FA_FEATURES_FIXED, so this tests the run-time decision made when a Physics is made; the
// folding of the same decision in a fixed build is the link of fa_test_physics_fixed (CMakeLists.txt of this module).
#include <doctest.h>

#include "fa/core/features.h"
#include "fa/physics/physics.h"
#include "fa/scene/components.h"

using namespace fa;

namespace {

// Sets the run-time profile for one test and puts the full one back, whatever the test does.
struct ProfileScope {
    explicit ProfileScope(const FeatureSet& fs) { REQUIRE(set_player_features(fs)); }
    ~ProfileScope() { set_player_features(FeatureSet::full()); }
};

constexpr float kDt = 1.0f / 60.0f;

Entity add_ball3d(World& w, const char* id, Vec3 pos) {
    Entity e = w.create(id, id);
    w.get<Transform>(e)->position = pos;
    w.add<RigidBody3D>(e);
    w.add<Collider3D>(e);
    return e;
}

}  // namespace

TEST_CASE("playable physics: no 3D back-end, the 3D queries answer nothing and the 3D navigation says why") {
    ensure_builtin_components();  // under the full profile: the registry of the process is made once
    ProfileScope scope(FeatureSet::playable());
    World world;
    Physics physics;
    physics.init(PhysicsSettings{});
    Entity ball = add_ball3d(world, "ball", {0, 5, 0});
    Entity floor = add_ball3d(world, "floor", {0, 0, 0});
    world.get<RigidBody3D>(floor)->type = BodyType::Static;
    physics.sync(world);
    for (int i = 0; i < 120; ++i) {
        physics.step(world, kDt);
        world.advance_clock(kDt);
        world.flush();
    }
    // Nothing simulates the 3D body: it stays where it was put.
    CHECK(world.world_position(ball).y == doctest::Approx(5.0f));

    CHECK_FALSE(physics.raycast3d(world, {0, 10, 0}, {0, -1, 0}, 100.0f, RaycastOptions{}).has_value());
    CHECK(physics.raycast3d_all(world, {0, 10, 0}, {0, -1, 0}, 100.0f, RaycastOptions{}).empty());
    CHECK(physics.overlap_sphere3d(world, {0, 0, 0}, 10.0f, -1).empty());
    CHECK_FALSE(physics.move_character(world, ball, {1, 0, 0}).has_value());
    CHECK_FALSE(physics.is_touching3d(world, ball, {0, -1, 0}, 0.05f));
    CHECK_FALSE(physics.is_grounded(world, ball, -1.0f));
    CHECK(physics.problems3d().empty());
    CHECK(physics.start_overlaps3d(world).empty());
    CHECK(physics.nav_cells(world, 100).empty());
    physics.apply_impulse(world, ball, {1, 0, 0});  // no body to push: nothing happens, nothing crashes
    CHECK(physics.debug_state(world).empty());

    auto bake = physics.nav_bake(world, "");
    REQUIRE_FALSE(bake.ok());
    CHECK(bake.error().message.find("nav.bake is not in this player") != std::string::npos);
    CHECK(bake.error().message.find("3D physics") != std::string::npos);
    CHECK(bake.error().hint.find("full web player") != std::string::npos);
    CHECK_FALSE(physics.nav_find_path(world, {0, 0, 0}, {5, 0, 5}, NavPathOptions{}).ok());
    CHECK_FALSE(physics.nav_find_paths(world, {}).ok());
    physics.reset();
    physics.shutdown();
}

TEST_CASE("playable physics: a 2D body falls and lands as in the full profile") {
    ensure_builtin_components();  // under the full profile: the registry of the process is made once
    ProfileScope scope(FeatureSet::playable());
    World world;
    Physics physics;
    physics.init(PhysicsSettings{});
    Entity ground = world.create("ground", "ground");
    world.get<Transform>(ground)->position = {0, -200, 0};
    world.add<Collider2D>(ground).size = {2000, 40};
    Entity box = world.create("box", "box");
    world.get<Transform>(box)->position = {0, 100, 0};
    world.add<Collider2D>(box).size = {32, 32};
    world.add<RigidBody2D>(box).type = BodyType::Dynamic;
    for (int i = 0; i < 180; ++i) {
        physics.step(world, kDt);
        world.advance_clock(kDt);
        world.flush();
    }
    CHECK(world.world_position(box).y == doctest::Approx(-180.0f + 16.0f).epsilon(0.02));
    CHECK(physics.is_grounded(world, box, -1.0f));
    CHECK(physics.raycast2d(world, {0, 100}, {0, -300}, -1).has_value());
}

TEST_CASE(
    "playable physics: a Physics made under the full profile keeps its 3D back-end when the profile changes later") {
    World world;
    Physics physics;  // made under the full profile
    physics.init(PhysicsSettings{});
    Entity floor = add_ball3d(world, "floor", {0, 0, 0});
    world.get<RigidBody3D>(floor)->type = BodyType::Static;
    physics.sync(world);
    {
        ProfileScope scope(
            FeatureSet::playable());  // a run-time profile is read when the Physics is made, not on every call
        CHECK(physics.raycast3d(world, {0, 10, 0}, {0, -1, 0}, 100.0f, RaycastOptions{}).has_value());
    }  // and the destructor of `physics` runs under the full profile again: no leak, no crash
}
