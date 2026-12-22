// The models the process evaluated last, so that a command that works on the same model again (a brush stroke, the bake after
// it) does not evaluate it again: with `uv.method` "unwrap" the evaluation unwraps the mesh, which is most of such a command.
#pragma once

#include <cstddef>
#include <memory>
#include <string>

#include "fa/scene/model_doc.h"

namespace fa::model_eval_cache {

// a model and each source of its morphs is an entry; kMaxBytes is what limits it in practice
inline constexpr std::size_t kEntries = 128;
inline constexpr std::size_t kMaxBytes = std::size_t(256) << 20;  // of the meshes held

// evaluate_model(doc, model_project_eval_options(projectDir)), remembered. `rel` and `json` are the file `doc` was read from
// and its content, `knobs` the values it was read with, `uvSplit` ModelEvalOptions::uvSplit (the source of a morph is not
// the same build as its document alone). An entry is used only when all of that, the evaluation options and
// the content of every file the evaluation read are the same. Not remembered: an error, a build that read a .gltf or a .glb
// with external buffers (the files behind it are not known) and one whose files changed just before or during the evaluation.
// Thread-safe; the answer is the caller's own copy. Hold a ProjectRootGuard on `projectDir`.
Result<ModelBuild> evaluate(const std::string& projectDir, const std::string& rel, const Json& json,
                            const ModelKnobValues& knobs, const ModelDoc& doc,
                            std::shared_ptr<const ModelUvSplit> uvSplit = nullptr);

struct Stats {
    std::size_t hits = 0, misses = 0;  // since the process started
    std::size_t entries = 0;           // held now
};
Stats stats();
void clear();  // forgets every entry (tests)

}  // namespace fa::model_eval_cache
