// What a bone of a character can do, by its role (docs/RIGGING.md): how its joint turns, how far, and what share of the
// body's mass it carries. `ragdoll.create` builds its joints from this table. It knows nothing about physics, so anything
// that has to keep a skeleton inside human (or animal) limits can use it. Also the roles the bone NAMES of other programs
// stand for, and where the skinned vertices of a model are. Deterministic.
#pragma once

#include <cstddef>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/import_limits.h"
#include "fa/core/math.h"
#include "fa/core/types.h"

namespace fa {

// The body plan the table is read for.
enum class Creature { Humanoid, Quadruped, Bird, Chain, Generic };

// The plan of a rig template ("humanoid", "quadruped", "bird", "tail", "chain"); Generic for any other name.
Creature creature_of(std::string_view rigTemplate);

// One row of the table. Angles are degrees, in the bone's own frame (see joint_frame): X = the axis the bone flexes
// about, Y = along the bone, Z = the way it flexes to.
struct BoneLimits {
    bool known = false;    // the role is in the table; else this is the fallback for any bone
    bool body = true;      // worth a body of its own; false = a small bone that goes with its parent (collar bone, toe)
    bool hinge = false;    // turns about X only (knees, elbows): flexes from straight (0) to `flexion`, never backwards
    float flexion = 0.0f;  // hinge: how far a straight limb bends
    float swing = 30.0f;   // ball: half angle of the cone about X (flexing and extending)
    float swing2 = 30.0f;  // ball: half angle of the cone about Z (to the sides)
    float twist = 15.0f;   // ball: half range of the turn about Y
    // Where the bone's far end goes when it flexes, in the character's axes (x = its left, y = up, z = forward).
    Vec3 flexTo{0, 0, 1};
    // ball: where the far end points in the middle of its range, for a bone whose rest pose does not say (a person's arm
    // is drawn out, down or in between): x = away from the middle of the body (the bone has a side), y = up the trunk,
    // z = forward. Zero = the rest pose is the middle.
    Vec3 neutral{};
    float massShare = 0.0f;  // of the whole body; for a chain (spine, neck, tail) the share of all its bones together
};

// The row of `role` ("root", "spine", "neck", "head", "clavicle", "arm_upper", "arm_lower", "hand", "thigh", "shin",
// "foot", "toe", "tail", "chain") of a creature. An unknown role gets the fallback: a narrow ball joint, known = false.
// A "chain" bone is the whole body of a Chain creature; on any other it is hair, a cape or a skirt: a small share of the
// mass and body = false.
BoneLimits bone_limits(Creature creature, std::string_view role);

// The frame of a joint: an orthonormal basis in the space the directions are given in, and a hinge's range measured from
// the pose those directions describe (positive = further bent).
struct JointFrame {
    Vec3 x{1, 0, 0}, y{0, 1, 0}, z{0, 0, 1};
    float lower = 0.0f, upper = 0.0f;  // hinge only
};

// `bone` and `parent` are the directions (any length) of this bone and of the segment before it, `flexTo` the row's flexion
// direction turned into the same space, `up` and `side` what it falls back to when flexTo runs along the bone. A hinge
// whose limb is already visibly bent (over 15 degrees) keeps the plane and the direction of that bend: a knee drawn
// backwards (a bird, a reverse-jointed robot) stays a backward knee.
JointFrame joint_frame(const BoneLimits& limits, Vec3 bone, Vec3 parent, Vec3 flexTo, Vec3 up, Vec3 side);

// The role a bone name of another program stands for ("mixamorig:LeftForeArm" -> arm_lower, l; "Bip01 R Calf" -> shin, r;
// "spine_02" -> spine). Empty role = the name says nothing the table knows, or it names a helper (twist, roll, IK,
// finger, face) that is not a bone of its own.
struct NamedBone {
    std::string role;
    std::string side;     // "", "l" or "r"
    bool helper = false;  // a finger, a twist, a face or an IK bone: it goes with its parent
    // The word of a name the table knows ("shoulder", "hip"...): some mean another bone in another skeleton, which only
    // the skeleton can tell ("shoulder" is a collar bone over an "arm", else the upper arm).
    std::string word;
};
NamedBone bone_from_name(std::string_view name);

// The POSITION of every vertex of the skeleton's `skinVertices` (same entries, same order, fa/scene/skeleton.h), in the
// space skin_palette moves: the mesh's own for a skinned node, the model's for a rigid part.
Result<std::vector<std::vector<Vec3>>> load_skin_positions(std::string_view path, const ImportLimits& limits = {});

}  // namespace fa
