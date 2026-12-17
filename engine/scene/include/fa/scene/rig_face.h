// Face bones of a rig (docs/RIGGING.md, "Face bones"). A model document with a `face` section (model_face.h) gets three optional bones
// when it is rigged: `jaw` (role jaw, pivot at the jaw landmark), `eye_l` and `eye_r` (role eye, side l / r, at the eye landmarks), all
// children of the `head` bone. A model with no face section gets none of them, and the rest pose, the bone order and the weights of the
// other bones are exactly what they were. The face bones are added AFTER the skin of the template's bones is solved, and the weights
// they take are limited to the vertices inside their landmark's radius.
#pragma once

#include <string>
#include <vector>

#include "fa/scene/mesh_store.h"
#include "fa/scene/model_face.h"
#include "fa/scene/rig_fit.h"
#include "fa/scene/rig_skin.h"

namespace fa {

// Appends the bones the landmarks ask for to `fit` (after every other bone, so no existing index changes). `face` is in the space of the
// fitted model. Adds nothing, and says why in `warnings`, when the rig has no `head` bone or the bones would pass kRigMaxBones. Returns the
// number of bones added.
int rig_add_face_bones(RigFit& fit, const ModelFace& face, std::vector<std::string>& warnings);

// Moves skin weight to the face bones of `fit` (the ones rig_add_face_bones made; `weights` was computed for the bones before them).
//   eye_l, eye_r  a vertex within the landmark's radius follows the eye: fully inside 70% of the radius, fading to nothing at the radius.
//   jaw           a vertex within the radius of the jaw pivot, below the mouth line (the `mouth` landmark's height along `up`, fading over
//                 the mouth's radius; the pivot's height when there is no mouth) and not behind the pivot (fading over a quarter radius)
//                 follows the jaw, with the same fade at the radius.
// A landmark with a `part` takes the vertices of that part within its radius at full weight, and nothing else (the part is the region: no fade,
// no mouth line). The report's boneVertices and idleBones are recomputed. Deterministic.
void rig_apply_face_weights(const RigFit& fit, const ModelFace& face, const MeshData& model, RigSkinResult& skin);

}  // namespace fa
