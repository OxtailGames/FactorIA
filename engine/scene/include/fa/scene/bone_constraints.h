// Bone constraints: bones that follow other bones of the same skinned model, without a clip (forearm twist bones, eyes, the
// helper bones of sleeves and shoulders). Three kinds (docs/animation/ANIMATION_3D_CONSTRAINTS.md):
//
//   roll       the source's turn since its rest, only the part of it around `axis`, is given to the bone.
//   aim        the bone turns (shortest arc) so that `axis` points at the source.
//   rotation   the source's turn since its rest is given to the bone.
//
// The result is a function of the pose of this step (the clip, IK3D, the eyes of a Face) and of the component alone: nothing is
// carried from one step to the next, so a snapshot or a replay needs nothing from here. The system runs after update_ik3d and
// update_face_eyes and before update_spring_bones, whose chains start from the constrained pose.
#pragma once

#include <cstdint>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/scene/skeleton.h"

namespace fa {

class World;
struct Animator;
struct SpringBones;

enum class BoneConstraintType : std::uint8_t { Roll, Aim, Rotation };

// The most entries of one component that are read.
inline constexpr std::size_t kMaxBoneConstraints = 512;

// One usable entry of BoneConstraints.constraints, with its bones found on the skeleton.
struct BoneConstraint {
    BoneConstraintType type = BoneConstraintType::Rotation;
    int bone = -1;       // the node that is turned
    int source = -1;     // the node it follows
    Vec3 axis{1, 0, 0};  // unit, in the frame the bone has at rest (roll, aim)
    Quat sourceFrame{};  // turns the source's delta into the frame of the bone (roll, rotation)
    float weight = 1.0f;
    std::size_t index = 0;  // its place in `constraints`
};

// A problem of `constraints`: a JSON pointer under the field ("/0/bone"), what is wrong and how to fix it.
struct BoneConstraintIssue {
    std::string pointer, message, hint;
};

// What update_bone_constraints keeps per component between steps. Never serialized.
struct BoneConstraintsRuntime {
    std::shared_ptr<const SkeletonAsset> skeleton;  // the model the layout was made for
    Json source;                                    // the `constraints` it was made from
    std::vector<BoneConstraint> layout;             // the usable entries, in the order they are solved
    bool built = false;
    std::string reported;      // which entries were wrong in the last warning: the same ones are not logged again
    bool started = false;      // the palettes were written with the constraints
    Pose pose;                 // the pose of the step with the constraints applied
    std::uint64_t serial = 0;  // AnimatorRuntime::poseSerial after this system's own write
};

// Reflected under the type name "BoneConstraints", on the entity of the Animator (one per model).
struct BoneConstraints {
    bool enabled = true;               // false: the pose is drawn as the clip and IK3D left it
    Json constraints = Json::array();  // [{"type": "roll", "bone": "forearmTwist_l", "source": "hand_l", "axis": "x"}]
    Json status = Json::array();       // runtime: one object per entry {type, bone, source, used, problem?}
    BoneConstraintsRuntime rt;
};

// Reads `constraints` the way the system does: shape, ranges and, when `skeleton` is given, that the bones exist (with "did you
// mean"), that no bone is constrained twice and that no constraints depend on each other in a circle. The usable entries are
// left in `out` (when given) in the order they are solved; without a skeleton `out` stays empty.
std::vector<BoneConstraintIssue> bone_constraints_check(const Json& constraints, const SkeletonAsset* skeleton,
                                                        std::vector<BoneConstraint>* out = nullptr);

// Turns the bones of `pose` (a whole local pose of `skeleton`) as `layout` says, in its order.
void apply_bone_constraints(const SkeletonAsset& skeleton, const std::vector<BoneConstraint>& layout, Pose& pose);

// The pose of `constraints` when it is what the palettes of `animator` were last built on (by this system, or by the
// SpringBones `springs` of the same entity on top of it), else nullptr.
const Pose* bone_constraints_pose(const BoneConstraints& constraints, const Animator& animator,
                                  const SpringBones* springs);

// Applies every BoneConstraints of the world to the pose of its Animator and rewrites the palettes.
void update_bone_constraints(World& world);

}  // namespace fa
