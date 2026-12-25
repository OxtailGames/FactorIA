// What the two halves of the Ragdoll system share: ragdoll.cpp (going limp and getting up) and ragdoll_muscles.cpp
// (muscles, partial physics, hits and grabs).
#pragma once

#include <string>
#include <vector>

#include "fa/core/math.h"
#include "fa/scene/animation.h"
#include "fa/scene/components.h"
#include "fa/scene/ragdoll.h"
#include "fa/scene/world.h"

namespace fa {

class Physics;

namespace ragdoll_detail {

Vec3 column(const Mat4& m, int c);
// The rotation of a matrix whose axes are scaled by `scale` (a negative component mirrors that axis).
Quat rotation_of(const Mat4& m, Vec3 scale);
Quat rotation_of(const Mat4& m);
void set_local(World& world, Entity e, const Mat4& m);
bool whole(const Pose& p, std::size_t nodes);
// The pose the Animator composed from its clips, or the rest pose before its first.
Pose animated_pose(const Animator& a);
// `base` with the bones of the bodies taken towards where their bodies are: all the way without `weights` (one per
// body, 0 = left as `base` has it).
Pose pose_of_bodies(const World& world, Entity e, const Pose& base, const RagdollBodies& bodies,
                    const std::vector<float>* weights = nullptr);
void show(Animator& a, const Pose& pose);
// Ragdoll.anchor and where it was taken: the character's id and the floating origin.
void write_anchor(World& world, Entity e, Ragdoll& r, DVec3& origin, std::string& id);
bool moved_from_anchor(World& world, Entity e, const Ragdoll& r, const DVec3& origin, const std::string& id, Mat4& was);
// The bodies of `bodies` leave their bones (release) or go back to them (hold).
void release(World& world, Entity e, const RagdollBodies& bodies);
void hold(World& world, const RagdollBodies& bodies);
// The entities that carry the joint of a grab and hang from the character: what moves it must not move them.
std::vector<Entity> grab_helpers(const World& world, Entity e);

// Whether the muscles system has anything to do for this character, `physical` being what its bodies are now.
bool muscles_wanted(const Ragdoll& r, RagdollState physical);
// Before physics.step: the bodies hits, grabs and `physicalFrom` let go, the impulses, and the grabs' targets.
// `found` in both: the character's ragdoll_bodies when the caller has them already, so they are collected once per pass.
void muscles_apply(World& world, Entity e, Ragdoll& r, Animator& a, RagdollState physical, float dt,
                   const RagdollBodies* found = nullptr);
// After the animation: the joints' targets and strength, the balance of the pelvis, the timers and, while animated,
// the pose of the physical bones.
void muscles_update(World& world, Physics& physics, Entity e, Ragdoll& r, Animator& a, RagdollState physical, float dt,
                    const RagdollBodies* found = nullptr);
// Gives the joints back, lets go of the grabs and forgets the hits (the state snaps, or it gets up).
void muscles_stop(World& world, Entity e, Ragdoll& r, Animator* a);
bool held_by_grab(const Ragdoll& r);

}  // namespace ragdoll_detail
}  // namespace fa
