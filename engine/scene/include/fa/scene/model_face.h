// The `face` section of a model document (docs/MODELING.md, "Face regions"): where the eyes, the mouth, the jaw hinge, the brows and the
// nose of a character are, as points of the model's space with a radius, so that the tools that make expressions (rig face bones, morph
// targets, look-at) know the regions without guessing them again. A model document has no other region tags: the section is the one
// place that says "this is the left eye".
//
// CONVENTIONS are the rig's (rig3d.h): +Y is up, the character looks towards +Z and character-left is +X, so `eyeL` has the larger x.
// GPU-free and deterministic.
#pragma once

#include <optional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"

namespace fa {

struct ModelIssue;

// One landmark: a point, how far its region reaches, and optionally the model part that is the region (an eyeball part).
struct ModelFaceLandmark {
    std::string name;                 // one of model_face_landmark_names()
    Vec3 at{0, 0, 0};                 // model space, metres
    float radius = 0;                 // > 0, metres: the region is the sphere of this radius around `at`
    std::optional<std::string> part;  // a part of the model that is this region; none = the region is the sphere
};

struct ModelFace {
    std::vector<ModelFaceLandmark> landmarks;  // in the canonical order of model_face_landmark_names()
    Vec3 forward{0, 0, 1};                     // unit: where the face looks
    Vec3 up{0, 1, 0};                          // unit: the top of the head
    const ModelFaceLandmark* find(std::string_view name) const;  // nullptr when the section has none
};

// "eyeL", "eyeR", "mouth", "jaw", "browL", "browR", "nose", in this order.
const std::vector<std::string>& model_face_landmark_names();
// Reads the section (the JSON under "face"). Every problem goes to `issues` with its pointer under "/face", what is wrong and the fix;
// none is returned when there were any.
std::optional<ModelFace> parse_model_face(const Json& json, std::vector<ModelIssue>& issues);
// The JSON form, ready to write back (numbers rounded to 6 decimals; forward and up always written).
Json model_face_to_json(const ModelFace& face);
// The JSON schema of the section, which model_doc_schema() embeds.
Json model_face_schema();
// The same face moved by `offset` (the origin shift a model's .glb has).
ModelFace model_face_translated(const ModelFace& face, Vec3 offset);

}  // namespace fa
