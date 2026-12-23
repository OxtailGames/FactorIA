// The Ragdoll component's bodies and the two requests a game makes of it (docs/animation/ANIMATION_RAGDOLL.md). The
// system that lets the bodies go, poses the model from them and stands it up is engine/runtime (fa/runtime/ragdoll.h).
#pragma once

#include <memory>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/components.h"
#include "fa/scene/skeleton.h"

namespace fa {

class World;

// One body of a ragdoll: a direct child of the character with a BoneAttachment on it, a RigidBody3D and a Collider3D
// whose noCollideGroup starts with "ragdoll:".
struct RagdollBody {
    Entity body;
    int node = -1;                    // the node of the skeleton it is on
    Mat4 attach = Mat4::identity();   // body = entity * node * attach
};

struct RagdollBodies {
    std::shared_ptr<const SkeletonAsset> skeleton;  // null: the entity has no model to read
    std::vector<RagdollBody> list;                  // one per node, parents before children
    int pelvis = -1;                                // index in `list` of Ragdoll.rootBone, else of the topmost one

    // The body on `bone` (a node name or a rig role), else the one on its nearest ancestor that has one. -1 if none.
    int find(std::string_view bone) const;
};

RagdollBodies ragdoll_bodies(const World& world, Entity e);
// The entity the bodies move: the nearest ancestor-or-self of `e` with a CharacterController3D, else `e`.
Entity ragdoll_character_root(const World& world, Entity e);

// Asks `e` to go physical at the next step, with `impulse` (N*s, world axes) on all of it, or on `bone`.
Result<void> ragdoll_activate(World& world, Entity e, Vec3 impulse = {}, std::string_view bone = {});
// Asks a physical `e` to get up at the next step it has ground under it and room above.
Result<void> ragdoll_recover(World& world, Entity e);

}  // namespace fa
