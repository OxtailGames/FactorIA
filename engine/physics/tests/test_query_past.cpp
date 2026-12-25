// Physics::set_query_past: queries see a collider where it was, and no body moves.
#include <doctest.h>

#include <algorithm>
#include <vector>

#include "fa/physics/physics.h"
#include "fa/scene/components.h"
#include "fa/scene/world.h"

using namespace fa;

namespace {
bool has(const std::vector<Entity>& list, Entity e) { return std::find(list.begin(), list.end(), e) != list.end(); }
}  // namespace

TEST_CASE("query past: 3D raycasts, casts and overlaps see a collider where and how it was turned") {
    World world;
    Physics physics;
    physics.init(PhysicsSettings{});
    const Entity target = world.create();
    world.get<Transform>(target)->position = {0, 0, 10};
    world.add<Collider3D>(target).size = {4, 1, 1};
    world.get<Transform>(target)->rotation = {0, 90, 0};  // long along z
    const Entity wall = world.create();
    world.get<Transform>(wall)->position = {0, 0, 30};
    world.add<Collider3D>(wall).size = {10, 10, 1};
    physics.sync(world);
    const Mat4 then = world.world_matrix(target);
    world.get<Transform>(target)->position = {20, 0, 10};
    world.get<Transform>(target)->rotation = {0, 0, 0};
    physics.sync(world);

    const PastPose past[] = {{target, then, 3.0f}};
    CastShape ball;
    ball.radius = 0.25f;
    for (int round = 0; round < 2; ++round) {
        physics.set_query_past(past);
        const auto hit = physics.raycast3d(world, {0, 0, 0}, {0, 0, 1}, 100);
        REQUIRE(hit);
        CHECK(hit->entity == target);
        CHECK(hit->distance == doctest::Approx(8.0f).epsilon(0.001));
        CHECK(hit->point.z == doctest::Approx(8.0f).epsilon(0.001));
        CHECK(hit->normal.z == doctest::Approx(-1.0f));
        const auto all = physics.raycast3d_all(world, {0, 0, 0}, {0, 0, 1}, 100);
        REQUIRE(all.size() == 2);
        CHECK(all[0].entity == target);
        CHECK(all[1].entity == wall);
        const auto there = physics.raycast3d(world, {20, 0, 0}, {0, 0, 1}, 100);  // where it is now: not seen
        CHECK((!there || there->entity != target));
        const auto cast = physics.shape_cast3d(world, ball, {0, 0, 0}, {0, 0, 20});
        REQUIRE(cast);
        CHECK(cast->entity == target);
        CHECK(cast->distance == doctest::Approx(7.75f).epsilon(0.01));
        CHECK(has(physics.overlap_sphere3d(world, {0, 0, 11.5f}, 0.1f), target));
        CHECK(!has(physics.overlap_sphere3d(world, {20, 0, 10}, 0.5f), target));
        // Ignoring it still works.
        RaycastOptions ignore;
        ignore.ignore = target;
        const auto past2 = physics.raycast3d(world, {0, 0, 0}, {0, 0, 1}, 100, ignore);
        REQUIRE(past2);
        CHECK(past2->entity == wall);

        physics.clear_query_past();
        const auto now = physics.raycast3d(world, {0, 0, 0}, {0, 0, 1}, 100);
        REQUIRE(now);
        CHECK(now->entity == wall);
        CHECK(has(physics.overlap_sphere3d(world, {20, 0, 10}, 0.5f), target));
    }
}

TEST_CASE("query past: 2D raycasts, casts and overlaps") {
    World world;
    Physics physics;
    physics.init(PhysicsSettings{});
    const Entity target = world.create();
    world.get<Transform>(target)->position = {200, 0, 0};
    world.add<Collider2D>(target).size = {20, 20};
    physics.sync(world);
    const Mat4 then = world.world_matrix(target);
    world.get<Transform>(target)->position = {400, 0, 0};
    physics.sync(world);

    const PastPose past[] = {{target, then, 15.0f}};
    physics.set_query_past(past);
    const auto hit = physics.raycast2d(world, {200, -100}, {200, 100});
    REQUIRE(hit);
    CHECK(hit->entity == target);
    CHECK(hit->point.y == doctest::Approx(-10.0f).epsilon(0.01));
    CHECK(hit->distance == doctest::Approx(90.0f).epsilon(0.01));
    CHECK(!physics.raycast2d(world, {400, -100}, {400, 100}));
    CHECK(physics.raycast2d_all(world, {200, -100}, {200, 100}).size() == 1);
    CHECK(physics.raycast2d_all(world, {400, -100}, {400, 100}).empty());
    CHECK(has(physics.overlap_circle2d(world, {215, 0}, 8), target));
    CHECK(!has(physics.overlap_circle2d(world, {400, 0}, 8), target));
    CHECK(has(physics.overlap_box2d(world, {180, -5, 15, 10}), target));
    CHECK(!has(physics.overlap_box2d(world, {390, -5, 20, 10}), target));
    CastShape ball;
    ball.radius = 5;
    const auto cast = physics.shape_cast2d(world, ball, {100, 0}, {300, 0});
    REQUIRE(cast);
    CHECK(cast->entity == target);
    CHECK(cast->distance == doctest::Approx(85.0f).epsilon(0.02));
    physics.clear_query_past();
    CHECK(!physics.raycast2d(world, {200, -100}, {200, 100}));
    CHECK(physics.raycast2d(world, {400, -100}, {400, 100}));
}
