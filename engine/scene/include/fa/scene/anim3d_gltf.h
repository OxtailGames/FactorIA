// A glTF animation of a skinned model as a 3D bone clip (docs/animation/ANIMATION_3D.md, "Cleaning an imported clip"). The skeleton
// loader (skeleton.h) keeps every animation of a .glb/.gltf as an AnimClip of node channels; `anim3d_from_gltf` turns one of them into
// an Anim3DClip of the rig's bones, so the clip tools (anim3d.clean, anim3d.retarget, anim3d.preview) can work on it.
//
// HOW IT MAPS. A channel is kept when its node is a bone of the rig's skin; the track is named by the node's name (a rig.bake model names
// its nodes by canonical bone name). glTF stores absolute local transforms; a clip stores them from the rest pose, so a rotation becomes
// `rest^-1 * q`, a translation `t - rest`, a scale `s / rest`. Rotations are kept as quaternions (`quat`), flipped to the same
// hemisphere as the key before. CUBICSPLINE channels keep their key values with linear interpolation (the tangents are dropped, said in
// `notes`). Channels on nodes that are not bones of the skin (the armature root, mesh nodes) are listed in `skippedNodes`.
// Deterministic: no clock, no random.
#pragma once

#include <string>
#include <string_view>
#include <vector>

#include "fa/core/types.h"
#include "fa/scene/anim3d.h"
#include "fa/scene/rig3d.h"

namespace fa {

struct GltfClipResult {
    Anim3DClip clip;
    std::vector<std::string>
        skippedNodes;  // distinct names of animated nodes that are not bones of the rig, in channel order
    std::vector<std::string> notes;
};

// The animation names of the skeleton, for messages.
std::vector<std::string> gltf_animation_names(const SkeletonAsset& skeleton);

// Converts the animation called `animation` of rig.skeleton. An Error names the animations that exist (with a did-you-mean) when
// `animation` is not one of them, and says what to do when no channel drives a bone of the rig.
Result<GltfClipResult> anim3d_from_gltf(const Rig3D& rig, std::string_view animation);

}  // namespace fa
