// A glTF animation of a skinned model as a 3D bone clip (docs/animation/ANIMATION_3D.md, "Cleaning an imported clip"). The skeleton
// loader (skeleton.h) keeps every animation of a .glb/.gltf as an AnimClip of node channels; `anim3d_from_gltf` turns one of them into
// an Anim3DClip of the rig's bones, so the clip tools (anim3d.clean, anim3d.retarget, anim3d.preview) can work on it.
//
// HOW IT MAPS. The animation belongs to a SOURCE skeleton (the .glb it is in) and is carried onto the bones of a TARGET rig (the same
// skeleton, or another one): a channel is kept when a bone of the target has the name of its node (a rig.bake model names its nodes by
// canonical bone name), so the track is named by that bone. glTF stores absolute local transforms; a clip stores them from the rest
// pose, and the rest used is the SOURCE node's (what the animation was authored against): a rotation becomes `rest^-1 * q`, a
// translation `t - rest` (not scaled: retarget with anim3d.retarget when the proportions differ), a scale `s / rest`; the Animator then
// applies the delta on the target's own rest. Target bones the animation does not touch stay at rest. Rotations are kept as quaternions (`quat`), flipped to the same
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

// Converts the animation called `animation` of rig.skeleton (the source and the target are the same file). An Error names the animations that exist (with a did-you-mean) when
// `animation` is not one of them, and says what to do when no channel drives a bone of the rig.
Result<GltfClipResult> anim3d_from_gltf(const Rig3D& rig, std::string_view animation);
// Same for an animation of `source` (the .glb that holds it) carried onto the bones of `target` by node name; nodes of the animation
// that the target has no bone for are listed in `skippedNodes`.
Result<GltfClipResult> anim3d_from_gltf(const SkeletonAsset& source, const Rig3D& target, std::string_view animation);

}  // namespace fa
