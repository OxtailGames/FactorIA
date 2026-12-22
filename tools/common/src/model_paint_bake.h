// What painting on a model is in the project (docs/modeling/MODELING_EDITING.md, "Painting"): one image document per painted
// channel next to the texture's, and the maps the model bake makes from them. The kernel is fa/tooling/model_paint.h.
#pragma once

#include <string>
#include <utility>
#include <vector>

#include "fa/scene/model_doc.h"
#include "fa/scene/mesh_store.h"
#include "fa/tooling/model_bake.h"
#include "fa/tooling/model_paint.h"

namespace fa::model_paint_detail {

inline constexpr const char* kPaintLayer = "paint";  // the layer a model's channel documents start with

// The image document of a channel of the model whose bake writes `output`: the texture's own for the base colour,
// <stem>.<channel>.image.json for the others.
std::string channel_document(const ModelDoc& doc, const std::string& output, PaintChannel channel);
// The channels other than base that have their document in the project, in the order of kPaintChannels.
std::vector<std::pair<PaintChannel, std::string>> painted_channels(const std::string& projectDir, const ModelDoc& doc,
                                                                   const std::string& output);
// The maps a bake may derive from those channels: <stem>.baked_metalrough.png, .baked_normal.png and .baked_emissive.png.
std::vector<std::string> derived_files(const std::string& output);

struct PaintedMaps {
    std::vector<std::string> files;   // the maps written, project-relative
    std::vector<std::string> inputs;  // the channel documents and their pictures
    std::vector<std::string> warnings;
};
// Gives the mesh of a textured model the maps of what was painted on it, after model_texture_detail::apply_texture. A mesh
// with nothing painted is left exactly as it is. `size` and `bleed` are the atlas's; `layoutMoved`: the uvs are not those of
// the last bake. Hold a ProjectRootGuard.
Result<PaintedMaps> apply_paint(const std::string& projectDir, const ModelDoc& doc, MeshData& mesh,
                                const std::string& output, int size, int bleed, bool layoutMoved);

// The document of a channel that has none yet, with no layers. Throws CommandError (assets_detail::fail) when `rel`, or the
// picture it would bake to, is somebody else's file; `doing` starts that message ("Painting the metal channel would
// write") and `otherwise` ends its hint. Hold a ProjectRootGuard.
Json new_channel_document(const std::string& projectDir, const std::string& rel, PaintChannel channel,
                          const std::string& output, int size, const std::string& doing, const std::string& otherwise,
                          const char* painters = "model.paint.*, texturing.wear");

// True when `rel` is the document model.paint made for `channel` (its "paintChannel" says so). A document of that name the
// user had before is theirs: never used, changed or resized. One that no longer parses counts when it names a
// paintChannel, so that a bake says it is broken instead of dropping what was painted.
bool is_paint_document(const std::string& projectDir, const std::string& rel, PaintChannel channel);

// The knob values the last bake of this document recorded, when they still fit it; `doc` and `status` then become those of
// the document read with them. Empty when there are none; `dropped` gets the recorded values that no longer fit. With
// `content`, it also gets the JSON `doc` was then read from. (model_doc_bake.cpp)
ModelKnobValues recorded_knobs(const std::string& projectDir, const std::string& rel, ModelDoc& doc,
                               ModelBakeStatus& status, std::string& dropped, Json* content = nullptr);

}  // namespace fa::model_paint_detail
