// The face morph generator (docs/MODELING.md, "Face morph targets"): the blend shapes of a face made from the `face` landmarks of an
// engine-made model: blinks, brows, jaw, smile, mouth, look and the 14 visemes, each a morph target with the model's own topology. A
// shape is a region move with a smooth falloff, along the face frame (`forward`, `up` and their cross product, the character's left).
// model.morph.face writes the `morphs` entries; the generator `face` (registered with register_model_morph_generator) computes one
// target from `from: {generator: "face", shape, strength?, falloff?}`. Deterministic: no randomness, deltas rounded to 1e-5 m.
#pragma once

#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/model_doc.h"
#include "fa/scene/viseme.h"
#include "fa/tooling/model_morph.h"

namespace fa {

// One shape the generator makes.
struct FaceMorphShape {
    std::string name;   // the morph target's name: "blinkL", "jawOpen", "lookLeft", "viseme_aa"...
    std::string group;  // "eyes" (blinks, squints, looks), "expressions" (brows, jaw, mouth, nose, cheeks) or "visemes"
    bool isViseme = false;
    FaceChannel channel = FaceChannel::Count;  // the channel a non-viseme, non-look shape is
    Viseme viseme = Viseme::sil;               // the viseme of a viseme shape
    int look = 0;                              // 1 lookLeft, 2 lookRight, 3 lookUp, 4 lookDown (0 = not a look)
    std::vector<std::string> landmarks;        // the `face` landmarks it needs
    std::string how;                           // one sentence: what the shape moves
};

// Every shape in a fixed order: the eyes, the expressions, the 14 visemes (not `sil`: the closed mouth is the rest shape).
const std::vector<FaceMorphShape>& face_morph_shapes();
const FaceMorphShape* face_morph_shape(const std::string& name);  // nullptr for an unknown name
std::vector<std::string> face_morph_shape_names();

// What a shape lacks in `doc`: the landmarks it needs that the face section does not have (or the whole section: "face"), and for the
// look shapes the eyes that are not separate parts ("eyeL.part", "eyeR.part"). Empty when it can be made.
std::vector<std::string> face_morph_missing(const FaceMorphShape& shape, const ModelDoc& doc, const ModelBuild& base);

// The shape as a target, from `from` (shape, strength 0..4, falloff smooth | linear | narrow). A teaching error names the missing
// landmark and `model.face {detect: true}`. Used by the generator and by tests.
Result<MeshMorphTarget> face_morph_make(const ModelMorphGeneratorInput& in);

// Registers the generator `face`. Idempotent; evaluate_model_morphs and the model.* commands call it.
void register_face_morph_generator();

// The targets a face shows at once, and whether each graphics preset keeps them: `names` are the names of every morph target of the
// model. LipSync keeps at most 3 visemes active (coarticulation), a mood sets the brow, squint, mouth and nose channels, the blinks
// are 2 and the eyes look along 2 axes: the estimate counts the distinct targets of `names` that drive a channel (plus at most 3 for
// the visemes and 2 for the looks), found with resolve_face_morphs.
struct FaceMorphBudget {
    std::size_t targets = 0;                // all the model's morph targets
    int visemeTargets = 0;                  // the targets that drive a viseme
    int channelTargets = 0;                 // the targets that drive a channel
    int activeEstimate = 0;                 // min(3, visemes) + channels (looks at most 2)
    std::vector<ModelMorphBudget> presets;  // `fits`: activeEstimate <= maxActiveMorphTargets
    std::string note;                       // "" when every preset fits; else what to do
};
FaceMorphBudget face_morph_budget(const std::vector<std::string>& names);
Json face_morph_budget_json(const FaceMorphBudget& b);

}  // namespace fa
