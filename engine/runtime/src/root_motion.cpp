#include "fa/runtime/root_motion.h"

#include <cmath>
#include <vector>

#include "fa/core/det_math.h"
#include "fa/scene/components.h"

namespace fa {

namespace {

// Wraps a yaw in degrees to (-180, 180] so a long run does not grow it without bound.
float wrap_degrees(float d) {
    while (d > 180.0f) d -= 360.0f;
    while (d <= -180.0f) d += 360.0f;
    return d;
}

void apply_one(World& world, Physics& physics, Entity e, Animator& a, float dt) {
    const Vec3 d = a.rootDelta;
    const float yawDeg = a.rootYawDelta;
    if (d.x == 0.0f && d.y == 0.0f && d.z == 0.0f && yawDeg == 0.0f) return;
    // The entity's own frame: its heading (yaw of its forward axis) and its world scale.
    const Mat4 wm = world.world_matrix(e);
    const Vec3 forward = wm.transform_dir({0, 0, 1});
    const float yaw = forward.x * forward.x + forward.z * forward.z > 1e-10f ? det::atan2(forward.x, forward.z) : 0.0f;
    const Vec3 scale{length(wm.transform_dir({1, 0, 0})), length(wm.transform_dir({0, 1, 0})),
                     length(wm.transform_dir({0, 0, 1}))};
    const Vec3 scaled{d.x * scale.x, d.y * scale.y, d.z * scale.z};
    const float c = det::cos(yaw), s = det::sin(yaw);
    const Vec3 move{c * scaled.x + s * scaled.z, scaled.y, -s * scaled.x + c * scaled.z};

    bool done = false;
    if (world.get<CharacterController3D>(e)) {
        done = physics.move_character(world, e, move).has_value();
    } else if (const RigidBody3D* body = world.get<RigidBody3D>(e); body && body->type == BodyType::Dynamic && dt > 0.0f) {
        Vec3 v = move / dt;
        if (a.rootMotion == RootMotionMode::Planar) v.y = body->velocity.y;
        physics.set_velocity(world, e, v);
        done = true;
    }
    if (!done) world.set_world_position(e, world.world_position(e) + move);
    if (yawDeg != 0.0f)
        if (Transform* t = world.get<Transform>(e)) t->rotation.y = wrap_degrees(t->rotation.y + yawDeg);
}

}  // namespace

void apply_root_motion(World& world, Physics& physics, float dt) {
    std::vector<Entity> pending;
    world.each<Animator>([&](Entity e, Animator& a) {
        if (a.rt.rootPending && a.rootMotion != RootMotionMode::Off) pending.push_back(e);
    });
    for (Entity e : pending) {
        Animator* a = world.get<Animator>(e);
        if (!a || !world.alive(e)) continue;
        a->rt.rootPending = false;
        apply_one(world, physics, e, *a, dt);
    }
}

}  // namespace fa
