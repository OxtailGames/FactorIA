// The Ragdoll component's bodies and the requests a game makes of it (docs/animation/ANIMATION_RAGDOLL.md). The
// system that lets the bodies go, drives their joints, poses the model from them and stands it up is engine/runtime
// (fa/runtime/ragdoll.h).
#pragma once

#include <cstddef>
#include <memory>
#include <optional>
#include <string>
#include <string_view>
#include <utility>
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
    int node = -1;                   // the node of the skeleton it is on
    Mat4 attach = Mat4::identity();  // body = entity * node * attach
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

// The character and bone `e` stands for: `e` itself (bone "") when it has a Ragdoll, or its parent and bone when `e` is
// one of the bodies (what a raycast hits). {e, ""} when it is neither.
std::pair<Entity, std::string> ragdoll_of(const World& world, Entity e);

// A blow: the struck bone and everything below it goes physical and loose, takes the impulse, and gets its muscles and
// the animation back over `duration`.
struct RagdollHit {
    std::string bone;           // "" = the body nearest to `point`
    std::optional<Vec3> point;  // world: where it was struck (adds spin)
    Vec3 impulse{};             // N*s, world axes
    float duration = 0.6f;      // seconds to recover
    float strength = 0.1f;      // the muscles left at the moment of the blow, of their own (0..1)
};
struct RagdollHitResult {
    std::string bone;          // the bone of the body struck
    bool knockedDown = false;  // at least Ragdoll.fallImpulse: the whole character goes limp
    bool ignored = false;      // it is getting up and the blow is under fallImpulse
};
Result<RagdollHitResult> ragdoll_hit(World& world, Entity e, const RagdollHit& hit);

// Holds `bone` with a joint: to a world point, or to another entity (which it follows; a dynamic body without a joint of
// its own is pulled back by it). The bone and below goes physical; held by the pelvis it goes limp.
struct RagdollGrab {
    std::string bone;
    Entity to;  // null: `point`
    Vec3 point{};
    float breakForce = 0.0f;  // newtons; 0 = never lets go by itself
    float strength = 0.0f;    // the muscles of the held part, of their own (0..1)
};
// The entity that carries the Joint3D. Grabbing a bone that is held already moves it to the new `to`.
Result<Entity> ragdoll_grab(World& world, Entity e, const RagdollGrab& grab);
// The hits in flight (and the grabs) one character keeps at most.
inline constexpr std::size_t kRagdollMostHits = 32;
// A scene file may hold anything in Ragdoll.reactions: what is not of the shape the engine writes is dropped and numbers
// are brought into range. So are the records a copy of a character (a duplicate, a prefab) carries about the joints of
// the one it was made from. Call it before reading `reactions`.
void clean_reactions(World& world, Entity e, Ragdoll& r);
// Ends one record of Ragdoll.reactions.grabs: takes away its joint (the entity made for it, or the Joint3D lent) and
// sends ragdoll.released {id, bone, broken}. The record stays for the caller to erase.
void end_grab(World& world, Entity e, const Json& grab);
// Lets go of `bone`, or of everything with "". Returns how many grabs there were.
Result<int> ragdoll_release(World& world, Entity e, std::string_view bone = {});

}  // namespace fa
