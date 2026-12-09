// Named poses for a baked rig (a T-pose, a crouch, a salute...), as keys a clip can use. Declared here so the generators and the
// pose commands share one catalog; the poses are made with + - * / and fa::det trigonometry only, so the same call gives the same
// keys on every machine.
#pragma once

#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/scene/anim3d.h"
#include "fa/scene/rig3d.h"

namespace fa {

// One key of a named pose: the value of one channel of one bone (rotation as Euler degrees, translation in model units).
struct NamedPoseKey {
    std::string bone;
    Anim3DChannel channel = Anim3DChannel::Rotation;
    float value[3] = {0.0f, 0.0f, 0.0f};
};

// How a named pose is made for a rig.
struct PoseOptions {
    // 0 = the rest pose, 1 = the pose in full, up to 1.5 for an exaggerated one. The arm and wing poses (arm_up, arms_up, arm_forward,
    // reach_forward's arms, wings_open, wings_folded) point a bone at a direction: they are in full at 1 and stay there above.
    float strength = 1.0f;
    bool mirror = false;    // one-sided poses (arm_up, arm_forward) are made on the right side instead of the left
};

// Every pose: [{name, doc, templates (the rig templates it is made for; empty = any rig with the bones it moves), sided}].
Json named_pose_catalog();
// The keys that put the rig in pose `pose` (bones with no key stay at rest). An Error names the pose or the bones that are
// missing, with did-you-mean.
Result<std::vector<NamedPoseKey>> named_pose_keys(const Rig3D& rig, std::string_view pose, const PoseOptions& options);

}  // namespace fa
