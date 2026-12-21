// Baking level documents (`*.level.json`, fa/scene/level_doc.h) into one .glb per column with a lightmap unwrap: the project side of the
// rules in fa/scene/level_bake.h (file layout, manifest, freshness). Shared by the level.bake command, project.validate (a scene whose
// LevelGeometry names a bake that is stale or missing) and `factoria export` (which bakes again the levels that were baked before).
// Same shape as voxel_bake.h.
//
// The bake writes the columns whose hash changed (a column that is fresh is not built again), then assets.json (the provenance of each
// file, the recipe on the manifest), then the manifest LAST, and removes the files of the columns the old manifest listed and the
// document no longer has. The bytes depend only on the document: the same document always gives the same files.
#pragma once

#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/scene/level_bake.h"

namespace fa {

inline constexpr const char* kLevelDocSuffix = ".level.json";

enum class LevelBakeState {
    Fresh,    // the manifest and every column file are there and match the document
    Missing,  // no manifest (never baked), or a file of it is gone
    Stale,    // the document changed since the bake (or the bake is of another version)
    Broken    // the document does not load
};
const char* level_bake_state_name(LevelBakeState state);

struct LevelBakeStatus {
    LevelBakeState state = LevelBakeState::Missing;
    std::string folder;                                  // project-relative
    std::string manifest;                                // project-relative
    std::string reason;                                  // one sentence for a person
    std::string hint;                                    // how to fix it
    bool recorded = false;                               // the manifest exists (the level was baked before)
    int fresh = 0, stale = 0, missing = 0, removed = 0;  // columns by state
};

// Whether the bake in `folder` ("" = the default folder of the document) is current.
LevelBakeStatus level_bake_status(const std::string& projectDir, const std::string& docPath,
                                  const std::string& folder = {});

struct LevelBakeOptions {
    std::string out;         // the folder; "" = assets/levels/<document name>
    bool overwrite = false;  // replace a column file that no bake of this level made
    bool dryRun = false;     // build everything, write nothing
};

struct LevelBakeCellResult {
    std::int32_t x = 0, z = 0;
    std::string file;   // project-relative; "" for a column with nothing in it
    std::string state;  // written, unchanged (fresh: not built again), empty
    std::size_t vertices = 0, triangles = 0, bytes = 0;
    Vec3 bmin{}, bmax{};
};

struct LevelBakeResult {
    std::string document;  // project-relative
    std::string folder;
    std::string manifest;
    bool written = false;  // false: a dry run
    bool dryRun = false;
    std::vector<LevelBakeCellResult> cells;
    int cellsBuilt = 0;                    // columns that were stale or missing and were built
    int cellsWritten = 0;                  // of them, files whose bytes changed
    std::vector<std::string> removed;      // files of columns the document lost
    std::size_t triangles = 0, bytes = 0;  // of all the columns
    Json meshRenderers;  // [{x, z, mesh}] of what to put in a MeshRenderer (the files LevelGeometry.baked draws)
    std::vector<std::string> warnings;
};

Result<LevelBakeResult> bake_level_document(const std::string& projectDir, const std::string& rel,
                                            const LevelBakeOptions& options = {});

// Every *.level.json of the project (project-relative, sorted; hidden folders, node_modules and a top-level build/ skipped).
std::vector<std::string> find_level_documents(const std::string& projectDir);
// Bakes again the levels that were baked before (a *.levelbake.json in the project names them) and are stale or have lost a file,
// into the folder of their manifest (what `factoria export` does first). A level never baked is skipped, and so is a manifest
// outside assets/ (level.bake writes only there): with `warnings` set it adds one line about it, and the export goes on.
Result<std::vector<LevelBakeResult>> bake_level_documents_if_needed(const std::string& projectDir,
                                                                    std::vector<std::string>* warnings = nullptr);

}  // namespace fa
