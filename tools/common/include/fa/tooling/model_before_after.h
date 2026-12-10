// A model before and after an optimisation (M88): what assets.compare_models and the editor's Model compare window share. The view mode
// names and legends (the wording of render.debug_view's legend), the two meshes loaded the way the command loads them, and the numbers
// that tell them apart. One function each, so the command, the window and a test read the same values.
#pragma once

#include <cstdint>
#include <map>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/mesh_store.h"
#include "fa/tooling/model_view.h"

namespace fa {

// "shaded", "normals", "uvDensity" or "overdraw": the names assets.compare_models and model.preview take in `modes`.
const char* model_view_mode_name(ModelViewMode mode);
// What the colours of an analysis mode mean ("" for shaded). The words of the GPU views' legend (docs/rendering/RENDERING_PASSES.md).
std::string model_view_legend_text(ModelViewMode mode);
// The colour scale of a mode that has one (UvDensity: .25 .5 1 2 4; Overdraw: 1 2 4 8+), in the palette the view paints; empty for the others.
struct ModelViewSwatch {
    Color color;
    std::string label;
};
std::vector<ModelViewSwatch> model_view_legend_swatches(ModelViewMode mode);

// The size in pixels of every base colour texture the submeshes of `mesh` name (read from the picture files' headers; a missing or
// unreadable file is left out, so the view paints that submesh grey). At most 64 distinct textures are read.
std::map<std::string, std::pair<int, int>> model_texture_sizes(const std::string& projectDir, const MeshData& mesh);

enum class ModelSideKind { Document, Glb, Gltf };

// One model of a comparison: the mesh as the game would draw it and what the numbers need.
struct ModelCompareSide {
    std::string path;  // project-relative
    ModelSideKind kind = ModelSideKind::Glb;
    MeshData mesh;
    std::uint64_t fileBytes = 0;  // the named file alone (a .gltf's .bin and textures are not counted)
    std::size_t materials = 0;
    Vec3 lo{}, hi{};  // the bounds of the mesh
    std::map<std::string, std::pair<int, int>> textureSizes;
};

struct ModelCompareSides {
    ModelCompareSide before, after;
};

// Loads `before` and `after` (a project-relative .glb, .gltf or .model.json each) exactly as assets.compare_models does: a document is
// evaluated (with its gameReady settings, like model.preview), a .glb/.gltf is read as the game reads it (quantised or compressed
// geometry decoded), and the texture sizes UvDensity needs are read. A side may have up to 2,000,000 triangles. An error carries a
// message and a hint: for a file that is not there or not a model, the JSON pointer of the argument ("/after") and the nearest model
// files; for a side over the cap, the file and the cap only (the command's own error adds advice about its views and modes). Reads
// files: not for the UI thread of a big model.
// A document is evaluated with the VFS on `projectDir` (its fonts and pictures are read through it): the function sets the project root
// for the call and puts it back, which is right on the thread that owns the VFS. `projectRootHeld` true says the VFS is ALREADY on
// `projectDir` and stays so for the whole call (the caller checked it on the UI thread): nothing is set, so a worker thread can call it.
Result<ModelCompareSides> load_compare_sides(const std::string& projectDir, const std::string& before,
                                             const std::string& after, bool projectRootHeld = false);

// {"before": side, "after": side, "differences": {...}} as assets.compare_models returns them: triangles, vertices, materials, fileBytes
// and bounds of each side, and bytesSaved, bytesSavedPercent, triangleRatio, vertexRatio, trianglesRemoved and boundsDelta.
// bytesSaved and bytesSavedPercent are null when a side is a model document (its size is the recipe's, not a mesh file's).
Json model_compare_numbers(const ModelCompareSides& sides);

}  // namespace fa
