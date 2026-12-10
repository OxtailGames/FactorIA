// A build that fixes its profile without Physics3D (M89): this executable compiles the physics facade (physics.cpp), the 2D
// back-end and the 2D tile navigation with FA_FEATURES_FIXED=0 and does NOT link physics3d*.cpp, nav3d.cpp, shape3d.cpp, the
// broadphase, the heightfield or the inertia code. That it links at all is the first check: every call of the facade into the 3D
// back-end sits behind a constant condition the compiler folds, so no reference to detail::Physics3D is left. The cases below
// check what the facade answers instead.
#include <doctest.h>

#include "fa/core/features.h"
#include "fa/physics/physics.h"

using namespace fa;

static_assert(kFeaturesFixed);
static_assert(!player_features().has(Feature::Physics3D));

TEST_CASE("physics, fixed profile without Physics3D: 2D works, 3D answers nothing or the teaching error") {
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
        physics.step(world, 1.0f / 60.0f);
        world.advance_clock(1.0f / 60.0f);
        world.flush();
    }
    CHECK(world.world_position(box).y == doctest::Approx(-180.0f + 16.0f).epsilon(0.02));
    CHECK(physics.raycast2d(world, {0, 100}, {0, -300}, -1).has_value());

    CHECK_FALSE(physics.raycast3d(world, {0, 10, 0}, {0, -1, 0}, 100.0f, RaycastOptions{}).has_value());
    CHECK(physics.overlap_sphere3d(world, {0, 0, 0}, 10.0f, -1).empty());
    auto bake = physics.nav_bake(world, "");
    REQUIRE_FALSE(bake.ok());
    CHECK(bake.error().message.find("is not in this player") != std::string::npos);
}
