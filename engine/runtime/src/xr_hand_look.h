// How an XRHand looks (docs/XR.md, "Bare hands"): the hand of capsules the engine makes when the entity brings no model,
// and the pose it gives the bones of a skinned one. Both come from the step's tracking alone, so a replay gets them.
#pragma once

#include <array>
#include <string>
#include <vector>

#include "fa/core/reflect.h"
#include "fa/core/types.h"
#include "fa/platform/xr_types.h"

namespace fa {

struct SkeletonAsset;
struct XRHand;
class World;

// The joints `hand` shows now, in tracking space: the ones the runtime sees, or a hand around the controller held in
// it (XRHand.controllers). False: nothing to show.
bool xr_hand_joints(const xr::Tracking& tracking, const XRHand& hand, xr::HandJoints& out);

// Gives the entity of a XRHand with no Animator the mesh of its capsule hand (its MeshRenderer.mesh, added if it has
// none). The entity stands at the wrist. The mesh is built again only when a joint moved.
void xr_shape_hand(World& world, Entity entity, const xr::HandJoints& joints);

// Frees the capsule mesh of the XRHand of `entity`, which is about to be destroyed or to lose its XRHand, and gives its
// MeshRenderer back the mesh it had.
void xr_release_hand(World& world, Entity entity);

// Poses the models of the XRHands that have an Animator. After the step's animators, which it writes over.
void xr_pose_hands(World& world, const xr::Tracking& tracking);

// The node of `skeleton` that follows each joint, -1 where none does: what `overrides` (XRHand.bones) names, else what
// the node names say for that side (0 left, 1 right). An override that names no joint or no bone changes nothing and is
// said in `problems`.
std::array<int, xr::kHandJoints> xr_hand_bones(const SkeletonAsset& skeleton, const Json& overrides, int side,
                                               std::vector<std::string>* problems = nullptr);

}  // namespace fa
