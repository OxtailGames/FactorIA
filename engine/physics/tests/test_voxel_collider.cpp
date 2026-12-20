// M107.3e: the automatic collider of a VoxelVolume with `collision` on (src/voxel_collider.cpp): a body rests on the box cover of the
// cells, a dig takes the ground from under it, and the volume is static ground (a moving body on it is refused with a message).
#include <doctest.h>

#include "fa/physics/physics.h"
#include "fa/scene/voxel_volume.h"
#include "fa/scene/world.h"

using namespace fa;

namespace {

constexpr float kDt = 1.0f / 60.0f;

struct Sim {
    World world;
    Physics physics;
    Sim() { physics.init(PhysicsSettings{}); }
    void run(int steps) {
        for (int i = 0; i < steps; ++i) {
            world.events().clear();
            physics.step(world, kDt);
            world.advance_clock(kDt);
            world.flush();
        }
    }
};

// A slab of 40 x 8 x 40 cells of 0.25 m: 10 m by 2 m by 10 m, its top face at y = 2 and its corner at the entity's origin (a pivot of
// 0). 2 x 1 x 2 chunks.
Entity add_slab(World& w, bool collision = true) {
    Entity e = w.create("ground", "ground");
    VoxelVolume& v = w.add<VoxelVolume>(e);
    v.voxelSize = 0.25f;
    v.collision = collision;
    REQUIRE(voxel_volume_create(v, {40, 8, 40}).ok());
    REQUIRE(voxel_volume_box(v, {0, 0, 0}, {39, 7, 39}, 1).ok());
    return e;
}

Entity add_ball(World& w, Vec3 at, const char* id = "ball") {
    Entity ball = w.create(id, id);
    w.get<Transform>(ball)->position = at;
    Collider3D& c = w.add<Collider3D>(ball);
    c.shape = ColliderShape3D::Sphere;
    c.radius = 0.5f;
    w.add<RigidBody3D>(ball);
    return ball;
}

// The triangles of the first body's first shape in debug_state (-1: none).
int triangles_of(const Physics& physics, const World& world) {
    const Json state = physics.debug_state(world);
    for (std::size_t i = 0; i < state.size(); ++i) {
        const Json& b = state[i];
        if (b.contains("shapes") && b["shapes"].size() > 0) return b["shapes"][0]["triangles"].get<int>();
    }
    return -1;
}

// The first shape's field in debug_state (-1: none).
int shape_field(const Physics& physics, const World& world, const char* field) {
    const Json state = physics.debug_state(world);
    for (std::size_t i = 0; i < state.size(); ++i) {
        const Json& b = state[i];
        if (b.contains("shapes") && b["shapes"].size() > 0 && b["shapes"][0].contains(field))
            return b["shapes"][0][field].get<int>();
    }
    return -1;
}

}  // namespace

TEST_CASE("voxel collider: a ball rests on the cells, and falls through the hole a dig makes under it") {
    Sim s;
    Entity ground = add_slab(s.world);
    Entity ball = add_ball(s.world, {5.0f, 6.0f, 5.0f});
    s.run(240);
    const float rested = s.world.get<Transform>(ball)->position.y;
    CHECK(rested == doctest::Approx(2.5f).epsilon(0.05));  // the top face at 2 m plus the radius
    // the dig: cells 16..23 are metres 4..6 (the ball is at 5 and 0.5 across); all the way through the slab
    VoxelVolume& v = *s.world.get<VoxelVolume>(ground);
    REQUIRE(voxel_volume_box(v, {16, 0, 16}, {23, 7, 23}, 0).value() == 8 * 8 * 8);
    s.run(180);
    CHECK(s.world.get<Transform>(ball)->position.y < -5.0f);
    // refilling does not catch it again (it is below), but a second ball dropped on the filled hole rests again
    REQUIRE(voxel_volume_box(v, {16, 0, 16}, {23, 7, 23}, 1).value() == 8 * 8 * 8);
    Entity second = add_ball(s.world, {5.0f, 6.0f, 5.0f});
    s.run(240);
    CHECK(s.world.get<Transform>(second)->position.y == doctest::Approx(2.5f).epsilon(0.05));
}

TEST_CASE("voxel collider: a volume with collision off is no ground, and the collider follows the switch") {
    Sim s;
    Entity ground = add_slab(s.world, false);
    Entity ball = add_ball(s.world, {5.0f, 6.0f, 5.0f});
    s.run(120);
    CHECK(s.world.get<Transform>(ball)->position.y < -2.0f);  // fell through
    // collision turned on: a ball put above the slab rests
    s.world.get<VoxelVolume>(ground)->collision = true;
    s.world.get<Transform>(ball)->position = {5.0f, 6.0f, 5.0f};
    s.world.get<RigidBody3D>(ball)->velocity = {};
    s.run(240);
    CHECK(s.world.get<Transform>(ball)->position.y == doctest::Approx(2.5f).epsilon(0.05));
}

TEST_CASE("voxel collider: the shape is the cover of the chunks, and an edit changes only that") {
    Sim s;
    Entity ground = add_slab(s.world);
    s.run(2);
    const int trianglesBefore = triangles_of(s.physics, s.world);
    // 4 chunks of one box each (a full slab): the 4 faces of a box that show (the faces between two chunks are inside the ground)
    // are 2 triangles each
    CHECK(trianglesBefore == 4 * 4 * 2);
    VoxelVolume& v = *s.world.get<VoxelVolume>(ground);
    REQUIRE(voxel_volume_set(v, {10, 4, 10}, 0).value() ==
            1);  // a hole in the middle of one chunk: its cover is several boxes
    s.run(2);
    const int trianglesAfter = triangles_of(s.physics, s.world);
    CHECK(trianglesAfter > trianglesBefore);
}

TEST_CASE(
    "voxel collider: a moving body on a volume with collision is refused with a message, and no volume is a no-op") {
    Sim s;
    Entity ground = add_slab(s.world);
    s.world.add<RigidBody3D>(ground);  // dynamic by default
    s.run(2);
    const auto problems = s.physics.problems3d();
    REQUIRE(problems.size() == 1);
    CHECK(problems[0].find("VoxelVolume") != std::string::npos);
    CHECK(problems[0].find("static") != std::string::npos);
    // an empty volume (no cells) with collision on: nothing to collide with, no crash
    Entity empty = s.world.create("empty", "empty");
    s.world.add<VoxelVolume>(empty).collision = true;
    s.run(2);
}

TEST_CASE(
    "voxel collider: a dig makes the collider of the chunks it touched again, and wakes only the bodies near them") {
    Sim s;
    Entity ground = s.world.create("ground", "ground");
    VoxelVolume& v = s.world.add<VoxelVolume>(ground);
    v.voxelSize = 0.25f;
    v.collision = true;
    REQUIRE(voxel_volume_create(v, {100, 8, 100}).ok());  // 4 x 1 x 4 chunks, 25 m by 2 m by 25 m
    REQUIRE(voxel_volume_box(v, {0, 0, 0}, {99, 7, 99}, 1).ok());
    Entity nearBall = add_ball(s.world, {3.0f, 6.0f, 3.0f}, "near");
    Entity farBall = add_ball(s.world, {20.0f, 6.0f, 20.0f}, "far");
    (void)nearBall;
    (void)farBall;
    s.run(480);
    auto awake = [&](const char* id) {
        const Json state = s.physics.debug_state(s.world);
        for (const Json& b : state)
            if (b["entity"] == id) return b["awake"].get<bool>();
        return true;
    };
    REQUIRE_FALSE(awake("near"));  // both rest on the slab and fell asleep
    REQUIRE_FALSE(awake("far"));
    CHECK(shape_field(s.physics, s.world, "parts") == 16);
    const int built = shape_field(s.physics, s.world, "partBuilds");
    CHECK(built == 16);  // the first build: every chunk once
    // a dig inside one chunk: that chunk's collider only, and the sleeping ball beyond the chunk stays asleep
    REQUIRE(voxel_volume_set(v, {11, 7, 11}, 0).value() == 1);
    s.run(1);
    CHECK(shape_field(s.physics, s.world, "partBuilds") == built + 1);
    CHECK(awake("near"));
    CHECK_FALSE(awake("far"));
    // a dig on the border of two chunks: both chunks (each reads the cell next to it)
    s.run(300);
    const int before = shape_field(s.physics, s.world, "partBuilds");
    REQUIRE(voxel_volume_set(v, {31, 7, 50}, 0).value() == 1);
    s.run(1);
    CHECK(shape_field(s.physics, s.world, "partBuilds") == before + 2);
    // a frame with no edit makes nothing again
    s.run(5);
    CHECK(shape_field(s.physics, s.world, "partBuilds") == before + 2);
    CHECK(shape_field(s.physics, s.world, "parts") == 16);
}
