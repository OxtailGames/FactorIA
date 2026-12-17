// The `morphs` section of a model document (docs/MODELING.md, "Morph targets"): the blend shapes the baked .glb carries, each one a name and
// the SOURCE of its shape: the same document with other knob values, another model document, a glTF file, a list of model operations applied
// to this document's tree, or a generator (model.morph.face). This file reads and writes the section; tools/common evaluates the sources
// (fa/tooling/model_morph.h) because a source may read project files. GPU-free and deterministic.
#pragma once

#include <cstddef>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/json.h"

namespace fa {

struct ModelIssue;

// The most bytes of deltas one model's morphs may hold (targets x vertices x 36 bytes: positions, normals, tangents), checked before any
// of them is allocated.
inline constexpr std::size_t kModelMorphMaxBytes = std::size_t(256) << 20;
// The most operations of one `ops` source.
inline constexpr std::size_t kModelMorphMaxOps = 16;

struct ModelMorph {
    std::string name;            // unique in the document, 1..64 characters
    std::string kind;            // "knobs", "doc", "mesh", "ops" or "generator"
    Json from;                   // the source as the document wrote it (checked: one kind, valid paths)
    float defaultWeight = 0.0f;  // 0..1: the weight the model shows with no MorphWeights component
};

// "knobs", "doc", "mesh", "ops", "generator".
const std::vector<std::string>& model_morph_source_kinds();
// Reads the section (the JSON under "morphs"). Every problem goes to `issues` with its pointer under "/morphs", what is wrong and the fix;
// none is returned when there were any.
std::optional<std::vector<ModelMorph>> parse_model_morphs(const Json& json, std::vector<ModelIssue>& issues);
// One entry as the document writes it ({name, from, defaultWeight?}).
Json model_morph_to_json(const ModelMorph& morph);
// The JSON schema of the section, which model_doc_schema() embeds.
Json model_morphs_schema();

}  // namespace fa
