// Evaluating the `morphs` section of a model document (docs/MODELING.md, "Morph targets"): each source (knobs, a document, a glTF file,
// operations, a generator) becomes a MeshData with the base's topology, and compute_morph_delta turns the pair into a morph target. The
// bakes (model.bake, rig.bake) pass the result to mesh_to_glb / rig_to_glb. The section itself is fa_scene's (fa/scene/model_morph.h).
#pragma once

#include <functional>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/model_doc.h"

namespace fa {

// What one evaluated morph did, rounded for reports.
struct ModelMorphInfo {
    std::string name;
    std::string kind;               // "knobs", "doc", "mesh", "ops" or "generator"
    std::size_t movedVertices = 0;  // vertices whose position delta is not zero
    double maxDisplacement = 0;     // metres, the longest position delta (rounded to 4 decimals)
    float defaultWeight = 0;
    bool movesNormals = false;
};

struct ModelMorphEvaluation {
    MeshMorphs morphs;  // one target per entry of the document's `morphs`, in order; empty when it has none
    std::vector<ModelMorphInfo> info;  // the same order
    std::vector<std::string>
        inputs;  // project files the sources read (documents, glTF files and what they read), sorted, unique
};

// Evaluates `doc.morphs` against `base` (the evaluated model with `knobs` applied: ModelBuild::data, before the gameReady settings).
// `rel` is the document's project-relative path (a `doc` source naming it is a cycle). `docJson` is the document's JSON when the caller
// holds a version not yet written (model.morph.add); null reads it from the project. The deltas of a multi-part model are computed on
// the evaluated MeshData, never on a re-read .glb. When `base` was unwrapped (ModelBuild::uvSplit), the sources that are
// evaluated (knobs, doc, ops) take its cut and its uvs instead of unwrapping on their own, and their vertex count is checked
// before it. Fails, with the morph's JSON pointer, when a source cannot be evaluated or does not
// keep the base's topology, and before allocating anything when the deltas would pass kModelMorphMaxBytes. Needs the VFS project root
// to be the project (it sets it itself unless the thread holds it).
Result<ModelMorphEvaluation> evaluate_model_morphs(const std::string& projectDir, const std::string& rel,
                                                   const ModelDoc& doc, const ModelBuild& base,
                                                   const ModelKnobValues& knobs = {}, const Json* docJson = nullptr);

// Generators: a `generator` source names a function that makes the target from the model (model.morph.face registers its own). Empty
// until one registers.
struct ModelMorphGeneratorInput {
    const std::string& projectDir;
    const ModelDoc& doc;
    const ModelBuild& base;
    const Json& from;         // the whole `from` object: {generator: "<name>", ...its arguments}
    const std::string& name;  // the morph's name
};
using ModelMorphGenerator = std::function<Result<MeshMorphTarget>(const ModelMorphGeneratorInput&)>;
void register_model_morph_generator(const std::string& name, ModelMorphGenerator generator);
std::vector<std::string> model_morph_generator_names();  // sorted

// Whether `targets` morph targets can all be active at once under each graphics preset (QualityLimits::maxActiveMorphTargets of low, medium,
// high and ultra); with more active targets than the preset keeps, the renderer drops the ones with the smallest weights.
struct ModelMorphBudget {
    std::string preset;
    int maxActiveMorphTargets = 0;
    bool fits = true;  // targets <= maxActiveMorphTargets: all of them can be at full weight at once
};
std::vector<ModelMorphBudget> model_morph_budgets(std::size_t targets);

}  // namespace fa
