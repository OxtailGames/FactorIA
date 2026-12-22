// Baking model documents (`*.model.json`, docs/MODELING.md): the .glb next to the document, its provenance and recipe in assets.json, and
// whether that file is current. The format and the evaluator are fa_scene's (fa/scene/model_doc.h); this is the project side, shared by the
// model.* commands, project.validate and `factoria export` (which bakes first, like image and audio documents).
#pragma once

#include <cstdint>
#include <functional>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/scene/model_doc.h"

namespace fa {

// How a `text` node gets its glyph outlines: fa_render's outline_text (the engine's own fonts, or a project .ttf/.otf read through the VFS
// project root, so hold a ProjectRootGuard / set_project_root while evaluating), and the texel density of the project's style guide
// (assets.json style.texelsPerUnit) as the default of a document's `uv` section.
ModelEvalOptions model_project_eval_options(const std::string& projectDir);

// The project-relative .glb a document at `rel` bakes to: `output.path`, else `rel` with ".model.json" replaced by ".glb".
std::string model_document_output(const ModelDoc& doc, const std::string& rel);

enum class ModelBakeState {
    Fresh,       // the .glb exists and the recipe in assets.json matches the document and every file it read
    Missing,     // no .glb yet
    Stale,       // the document or a file it reads changed since the bake
    Unrecorded,  // the file exists but assets.json does not say it was baked from this document
    Broken       // the document does not load or evaluate
};
struct ModelBakeStatus {
    ModelBakeState state = ModelBakeState::Missing;
    std::string output;  // project-relative; "" when Broken
    std::string reason;  // one sentence for a person
    std::string hint;    // how to fix it, when Broken
};

ModelBakeStatus model_bake_status(const std::string& projectDir, const std::string& rel);
// Every project file a bake of the document may create, rewrite or remove, project-relative, the .glb first: the .glb, the extras
// the gameReady settings are sure to make, the ones the last bake recorded, and with `texturing` the layer pictures, the image document,
// its picture and the paint layer. A caller that must put a bake back (review.pick) keeps these files' bytes before it bakes. The files
// of a collider decomposition that were not recorded yet are not in it. `knobs` are the values the bake would use. Fails like the bake
// does when the document cannot be read.
Result<std::vector<std::string>> model_bake_footprint(const std::string& projectDir, const std::string& rel,
                                                      const ModelKnobValues& knobs = {});
const char* model_bake_state_name(ModelBakeState state);

struct ModelBakeOptions {
    bool onlyIfNeeded = false;  // do nothing when the status is Fresh
    bool overwrite = false;     // replace a file at the output that this document did not make
    ModelKnobValues knobs =
        {};  // knob values that replace the document's defaults (model.bake `knobs`); recorded in the recipe
    // With no `knobs`: bake with the values the last bake recorded in the recipe (a stale rebake, an edit of the document), so a
    // member of a kit stays that member. False bakes the defaults (`model.bake {path, knobs: {}}`). It only applies to the recipe of
    // this same document (recipe args.path).
    bool keepRecordedKnobs = true;
    // The document already evaluated with `knobs`, for a caller that had to evaluate it first (model.paint.*); else null.
    const ModelBuild* build = nullptr;
    // With `texturing`: keep the layer pictures and maps as the last bake drew them and only compose the image documents and the
    // painted maps again. Only for a model that was Fresh but for what was painted on it.
    bool keepTextureLayers = false;
    // Called once, right before the .glb and the files of the gameReady settings are written, with their project-relative paths:
    // for a caller that puts a failed bake back (which of those files there are is only known after the evaluation).
    std::function<void(const std::vector<std::string>& files)> beforeWrite = {};
};
struct ModelBakeResult {
    std::string document;  // project-relative
    std::string output;    // the .glb, project-relative
    ModelKnobValues
        knobs;             // the knob values this bake used (the given ones, or the recorded ones); empty: the defaults
    bool written = false;  // false: it was Fresh and onlyIfNeeded was set
    std::size_t bytes = 0;
    ModelBuild build;    // what was evaluated (empty when not written)
    std::string sha256;  // of the file's bytes
    std::vector<std::string> inputs;
    Json provenance;  // the record written to assets.json
    std::vector<std::string>
        extras;  // the files the document's gameReady settings added (LOD .glbs, collider .glbs, the prefab), project-relative, in the order written
    Json
        texture;  // the texturing report (the image document, the picture the .glb uses, the layer pictures written, the measurements); null without a `texturing` section
    std::vector<std::string>
        warnings;  // problems the bake worked around (a texture whose uv layout changed under painted layers)
    Json
        gameReady;  // the game-ready report (model_game_ready.h: LODs and collider against the platform budgets); null when the document has no gameReady settings
};

// What the "gameReady" settings of a document turn into besides the .glb (docs/MODELING.md "Game-ready models"). Derived from the evaluated
// model every bake, so a change to the tree or to the settings changes them all.
struct ModelGameReadyFiles {
    MeshData mesh;  // what the main .glb holds: the model after origin and merge
    std::vector<std::pair<std::string, std::vector<std::uint8_t>>>
        glbs;                            // LOD and collider hull .glbs: project path, bytes
    std::string prefabPath, prefabText;  // "" when the settings have no LOD and no collider
    Json report;                         // game_ready_report_json, null without settings
    std::vector<std::string> warnings;
};
Result<ModelGameReadyFiles> model_game_ready_files(const ModelDoc& doc, const ModelBuild& build,
                                                   const std::string& output);
// The extra files the settings are sure to make (LODs, a single convex hull, the prefab); a decomposition's pieces are only known after a bake.
std::vector<std::string> model_expected_extras(const ModelDoc& doc, const std::string& output);
// Every extra file the settings could make: model_expected_extras plus the levels of a lodChain and the pieces of a decomposed collider,
// whose number is only known once they are made.
std::vector<std::string> model_possible_extras(const ModelDoc& doc, const std::string& output);
// Evaluates the document and writes the .glb through the mesh.save path (deterministic bytes), then records provenance + recipe {command
// "model.bake", args {path}, inputs: the document and every file it read} in assets.json. Keeps the license and author a person recorded.
Result<ModelBakeResult> bake_model_document(const std::string& projectDir, const std::string& rel,
                                            const ModelBakeOptions& options = {});

// Every *.model.json of the project (project-relative, sorted; hidden folders, node_modules and a top-level build/ skipped).
std::vector<std::string> list_model_documents(const std::string& projectDir);
// Bakes the documents whose .glb is missing or stale (what `factoria export` does first). A document that does not load is an error
// naming it. Returns the baked documents.
Result<std::vector<ModelBakeResult>> bake_model_documents_if_needed(const std::string& projectDir);

}  // namespace fa
