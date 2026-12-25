#include "fa/runtime/root_motion.h"

#include <cmath>
#include <vector>

#include "fa/core/det_math.h"
#include "fa/core/log.h"
#include "fa/scene/components.h"

namespace fa {

namespace {

// Wraps a yaw in degrees to [-180, 180] so a long run does not grow it without bound; a value that is not finite stays as it is.
float wrap_degrees(float d) { return std::isfinite(d) ? std::remainder(d, 360.0f) : d; }

// Gives `a`'s movement of the last step (a.rootDelta, a.rootYawDelta) to the entity. `pending` is false for an Animator that took nothing
// this step: a dynamic body still gets its velocity (a clip that ended or paused must stop the body, not leave it sliding).
void apply_one(World& world, Physics& physics, Entity e, Animator& a, bool pending, float dt) {
    const Vec3 d = pending ? a.rootDelta : Vec3{0, 0, 0};
    const float yawDeg = pending ? a.rootYawDelta : 0.0f;
    const RigidBody3D* body = world.get<RigidBody3D>(e);
    const bool dynamic = body && body->type == BodyType::Dynamic && dt > 0.0f;
    if (!dynamic && d.x == 0.0f && d.y == 0.0f && d.z == 0.0f && yawDeg == 0.0f) return;
    // The entity's own frame: its heading (yaw of its forward axis) and its world scale.
    const Mat4 wm = world.world_matrix(e);
    const Vec3 forward = wm.transform_dir({0, 0, 1});
    const float yaw = forward.x * forward.x + forward.z * forward.z > 1e-10f ? det::atan2(forward.x, forward.z) : 0.0f;
    const Vec3 scale{length(wm.transform_dir({1, 0, 0})), length(wm.transform_dir({0, 1, 0})),
                     length(wm.transform_dir({0, 0, 1}))};
    const Vec3 scaled{d.x * scale.x, d.y * scale.y, d.z * scale.z};
    const float c = det::cos(yaw), s = det::sin(yaw);
    const Vec3 move{c * scaled.x + s * scaled.z, scaled.y, -s * scaled.x + c * scaled.z};

    if (world.get<CharacterController3D>(e)) {
        // No Transform fallback: a body the physics does not hold would walk through walls.
        if (!physics.move_character(world, e, move) && !a.rt.rootWarned && pending) {
            a.rt.rootWarned = true;
            FA_WARN("animation",
                    "entity '{}': Animator.rootMotion could not move its CharacterController3D (the controller is "
                    "disabled or has no "
                    "body yet), so the clip's movement is dropped. Enable the controller or turn rootMotion off.",
                    world.id_of(e));
        }
    } else if (dynamic) {
        Vec3 v = move / dt;
        if (a.rootMotion == RootMotionMode::Planar) v.y = body->velocity.y;
        physics.set_velocity(world, e, v);
    } else if (pending) {
        world.set_world_position(e, world.world_position(e) + move);
    }
    if (yawDeg != 0.0f)
        if (Transform* t = world.get<Transform>(e)) t->rotation.y = wrap_degrees(t->rotation.y + yawDeg);
}

}  // namespace

void apply_root_motion(World& world, Physics& physics, float dt) {
    std::vector<Entity> todo;
    world.each<Animator>([&](Entity e, Animator& a) {
        if (a.rootMotion == RootMotionMode::Off || !world.active_in_hierarchy(e)) return;
        const RigidBody3D* body = world.get<RigidBody3D>(e);
        // An Animator that took something, and a dynamic body (whose velocity is set every step, zero or not).
        if (a.rt.rootPending || (body && body->type == BodyType::Dynamic)) todo.push_back(e);
    });
    for (Entity e : todo) {
        Animator* a = world.get<Animator>(e);
        if (!a || !world.alive(e)) continue;
        const bool pending = a->rt.rootPending;
        a->rt.rootPending = false;
        if (a->rt.ragdollPose) continue;  // a Ragdoll places the entity: what the clip moved is dropped
        apply_one(world, physics, e, *a, pending, dt);
    }
}

}  // namespace fa
