// Baking voxel documents (`*.voxel.json`, fa/scene/voxel_doc.h) into a model: the .glb next to the document, the palette picture it is
// textured with, its LOD files, and the provenance and recipe in assets.json. The format and the meshers are fa_scene's (voxel_doc.h,
// voxel_mesh.h); this is the project side, shared by the voxel.bake command, project.validate (check_voxel_bake in validate_voxel_docs.cpp, from voxel_bake_status) and `factoria export`
// (which bakes first, like model documents). Same shape as model_bake.h.
//
// FILES. For a document `assets/voxels/tree.voxel.json` a bake writes
//   assets/voxels/tree.glb           the mesh of the chosen frame, one submesh per distinct material of the palette
//   assets/voxels/tree.palette.png   the palette texture: 16 x 16 pixels, RGBA, entry i (the cell value 1..255) at pixel (i % 16, i / 16),
//                                    row 0 on top; pixel 0 is transparent. Every uv of the mesh is the centre of its entry's pixel
//                                    (voxel_palette_uv), so use nearest or linear filtering, never mip-mapping across entries
//   assets/voxels/tree.lod1.glb ...  one file per level when `lods` > 0 (each half the resolution of the one before, same palette picture)
// The origin of the model is the document's `pivot` (in cells), scaled by the voxel size; the same rule as the VoxelVolume component.
// The bytes depend only on the document and the options: the same input always gives the same files.
#pragma once

#include <cstddef>
#include <cstdint>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/scene/voxel_mesh.h"

namespace fa {

inline constexpr const char* kVoxelDocSuffix = ".voxel.json";
// Most boxes the `collider` of a bake result lists (the cover itself may have more; `boxCount` says how many).
inline constexpr std::size_t kVoxelBakeMaxListedBoxes = 256;

enum class VoxelBakeState {
    Fresh,       // the .glb exists and the recipe in assets.json matches the document
    Missing,     // no .glb (or a file the last bake made) yet
    Stale,       // the document changed since the bake
    Unrecorded,  // the file exists but assets.json does not say it was baked from this document
    Broken       // the document does not load
};
struct VoxelBakeStatus {
    VoxelBakeState state = VoxelBakeState::Missing;
    std::string output;  // the .glb, project-relative; "" when Broken
    std::string reason;  // one sentence for a person
    std::string hint;    // how to fix it, when Broken
    bool recorded =
        false;  // assets.json records the .glb as a voxel.bake of this document (a document that was baked before)
};
const char* voxel_bake_state_name(VoxelBakeState state);

// The files a bake of `rel` writes (project-relative): <stem>.glb, <stem>.palette.png, <stem>.lod<n>.glb.
std::string voxel_document_output(const std::string& rel);
std::string voxel_palette_output(const std::string& rel);
std::string voxel_lod_output(const std::string& rel, int level);

// Whether the files of a document are current. project.validate reports Missing (of a document baked before), Unrecorded and Broken from
// it; Stale is reported by check_recipes, with the regenerate command.
VoxelBakeStatus voxel_bake_status(const std::string& projectDir, const std::string& docPath);

struct VoxelBakeOptions {
    int frame = 0;                    // the frame to mesh, 0 .. frames - 1
    std::vector<std::string> layers;  // layers to mesh, by name or by index as text ("2"); empty = the visible ones
    bool smooth = false;              // marching cubes (voxel_mesh_smooth) instead of the blocky mesh
    int smoothing = 1;                // smooth only: passes of the box average, 0..2
    std::optional<bool>
        ambientOcclusion;  // blocky only: bake AO into the vertex colours; absent = true for blocky, false for smooth
    int lods = 0;          // LOD files besides the full mesh, 0..7
    std::optional<double> voxelSize;  // world units per cell; absent = the document's
    bool overwrite = false;           // replace a file at an output that no voxel bake made
    bool dryRun = false;              // mesh everything, write nothing
    // With default options: bake with the options the last bake of this document recorded in its recipe (a stale rebake keeps its
    // look). False bakes with the options as given.
    bool keepRecorded = false;
};

struct VoxelBakeLod {
    std::string file;  // project-relative
    int level = 0;     // 1..
    std::size_t triangles = 0;
    double distance = 0;  // metres from which a MeshRenderer should draw it
};

struct VoxelBakeResult {
    std::string document;  // project-relative
    std::string output;    // the .glb
    std::string palette;   // the palette picture
    bool written = false;  // false: a dry run
    bool dryRun = false;
    int frame = 0;
    std::vector<std::string> layers;  // the names of the layers meshed
    double voxelSize = 0;
    std::size_t vertices = 0, triangles = 0;
    Vec3 bmin{}, bmax{};  // world units, the pivot applied
    std::size_t bytes = 0;
    std::string sha256;  // of the .glb
    std::vector<VoxelBakeLod> lods;
    std::vector<std::string> extras;  // palette picture and LOD files, written order
    Json meshRenderer;                // {mesh, lods: [{mesh, distance}]}: what to put in a MeshRenderer
    std::size_t boxCount = 0;         // boxes of the collider cover (0: not computed)
    Json
        collider;  // {boxCount, boxes: [{min, size}] (at most kVoxelBakeMaxListedBoxes), truncated, suggested: {shape, size, offset}}; null when the cover failed
    Json provenance;  // the record written to assets.json (null in a dry run)
    std::vector<std::string> warnings;
};

// Meshes the document and writes the files and their records. Errors teach (a frame past the end, a layer that does not exist, a
// model with no cells, a file nothing baked) and leave the project as it was.
Result<VoxelBakeResult> bake_voxel_document(const std::string& projectDir, const std::string& rel,
                                            const VoxelBakeOptions& options = {});

// Every *.voxel.json of the project (project-relative, sorted; hidden folders, node_modules and a top-level build/ skipped).
std::vector<std::string> list_voxel_documents(const std::string& projectDir);
// Bakes again the documents that were baked before (their .glb has a voxel.bake recipe) and are stale or have lost a file, with the
// options their last bake recorded (what `factoria export` does first). A document never baked is skipped.
Result<std::vector<VoxelBakeResult>> bake_voxel_documents_if_needed(const std::string& projectDir);

}  // namespace fa
