// Root motion (M115.3, docs/animation/ANIMATION_3D_MOTION.md, "Root motion"): hands the movement the Animator took from the root bone of its clip
// (Animator.rootDelta, rootYawDelta, set by update_animators) to the entity. The engine calls apply_root_motion() once per fixed step, right
// after update_animators(), so the body moves in the same step its pose was built and everything that follows (IK3D foot rays, the camera)
// sees the new place.
//
// What moves the entity, in this order of preference:
//   * a CharacterController3D: Physics::move_character, so walls and slopes stop it, steps are climbed and isGrounded stays right (the
//     controller's own `velocity` still adds to it: leave it at 0 for the horizontal axes that root motion drives);
//   * a dynamic RigidBody3D: its velocity for the next physics step becomes delta / dt (a planar clip keeps the body's own vertical speed);
//   * otherwise the Transform (through the parent: set_world_position).
// The turn adds to the Transform's yaw in every case. The movement is the model-space delta rotated into the entity's yaw and multiplied by
// the entity's world scale. Deterministic: fa::det trigonometry, entities in the order of the world.
#pragma once

#include "fa/physics/physics.h"
#include "fa/scene/world.h"

namespace fa {

// Applies the pending root motion of every Animator (rootMotion != off) and marks it applied. `dt` is the fixed step already multiplied by
// the time scale. Does nothing for an Animator whose last step moved nothing.
void apply_root_motion(World& world, Physics& physics, float dt);

}  // namespace fa
