// Additive 3D bone clips (docs/animation/ANIMATION_3D_LAYERS.md): making one out of an ordinary clip and a reference pose,
// putting one over a pose the way an additive layer does, and the poses of an aim offset. An additive clip is marked with
// the `additive` key (Anim3DClip::additive); its keys are differences:
//
//     rotation = reference * key    translation = reference + key    scale = reference + rest * (key - 1)
//     a morph weight = reference + key
//
// so the clip alone, over the rest pose, shows the differences and nothing else. Pure and deterministic (fa::det).
#pragma once

#include <string>
#include <utility>
#include <vector>

#include "fa/core/types.h"
#include "fa/scene/anim3d.h"
#include "fa/scene/rig3d.h"

namespace fa {

// Adds onto `pose` what `sampled` (an additive clip sampled onto `rest`) changes from `rest`, as an additive layer of
// local space does at weight 1.
void add_pose_difference(const Pose& rest, const Pose& sampled, Pose& pose);

// The inverse: the pose over `rest` (what an additive clip keys) that add_pose_difference puts onto `reference` to give
// `shown`.
Pose pose_difference(const Pose& rest, const Pose& reference, const Pose& shown);

struct AdditiveOptions {
    float fps = 60.0f;        // frames per second of the work grid; also the finest key spacing of the result
    float tolerance = 0.25f;  // degrees a rotation may differ from the frames after key reduction (0 = every frame)
    float translationTolerance = 0.001f;  // model units, the same for translations and scales
};

struct AdditiveResult {
    Anim3DClip clip;  // without `additive`, `rig` or `doc` of its own: the caller says where it came from
    int bones = 0;    // bones the result keys
    int keys = 0;
    // The largest difference between the reference with the result added and the source, over the source's key times and a
    // grid four times as fine as `fps`: degrees, model units, scale factor and morph weight.
    float maxRotationError = 0.0f, maxTranslationError = 0.0f, maxScaleError = 0.0f, maxWeightError = 0.0f;
    std::vector<std::string> notes;
};

// The additive clip that gives `clip` when it is added onto `reference` (a pose of `rig`'s skeleton).
Result<AdditiveResult> make_additive_anim3d(const Anim3DClip& clip, const Rig3D& rig, const Pose& reference,
                                            const AdditiveOptions& options);

struct AimOffsetOptions {
    float yawMin = -90.0f, yawMax = 90.0f;      // degrees, positive to the character's left (+X)
    float pitchMin = -60.0f, pitchMax = 60.0f;  // degrees, positive up
    int columns = 5, rows = 3;                  // poses across the yaw and the pitch range
    // Bone names or roles that turn. Every chain of them (spine, neck and head; spine and arm) adds up to the whole angle.
    std::vector<std::string> bones = {"spine", "neck", "head", "arm_upper"};
};

struct AimPose {
    float yaw = 0.0f, pitch = 0.0f;
    Anim3DClip clip;  // an additive pose (reference "rest")
};

struct AimOffsetResult {
    std::vector<AimPose> poses;                         // by row (pitch ascending), then column (yaw ascending)
    std::vector<std::pair<std::string, float>> shares;  // each bone and the part of the angle it turns
    std::vector<std::string> notes;
};

// The poses of an aim offset for `rig` (a rig.bake skeleton).
Result<AimOffsetResult> make_aim_offset(const Rig3D& rig, const AimOffsetOptions& options);

// The yaw and pitch (degrees) of `direction` in a model's frame: 0, 0 is +Z (forward), yaw positive to +X (the
// character's left), pitch positive up.
void aim_angles(Vec3 direction, float& yaw, float& pitch);

}  // namespace fa
