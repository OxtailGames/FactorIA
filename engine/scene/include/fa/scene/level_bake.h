// The record of a baked level (M113.1d, docs/modeling/MODELING_LEVELS.md, "Baking a level"): what `level.bake` writes next to the
// per-column .glb files, and the rules both the bake (tools) and the runtime (LevelGeometry.baked) use to tell whether the files still
// belong to the document. The meshing is level_build.h's and the unwrap lightmap_uv.h's; this file builds no mesh and writes no file.
//
// FILES. For `assets/levels/town.level.json` a bake writes, in the folder `assets/levels/town/` (LevelGeometry.baked names it):
//   cell_<x>_<z>.glb      one file per column that has geometry (x, z the column's coordinates, negative ones with a minus sign:
//                         cell_-1_0.glb); POSITION, NORMAL, TEXCOORD_0 (the level's own uvs), TEXCOORD_1 (the lightmap unwrap,
//                         every vertex inside 0..1) and one primitive per material slot, with that slot's colour and texture
//   town.levelbake.json   the manifest ("factoria.levelbake/1"): the document, the versions of the meshing and the unwrap, and for
//                         each column its file, size, SHA-256, bounds and the hash of the document's part that made it
// A column is FRESH when the manifest lists it with the hash the document gives now and its file has the size the manifest says;
// STALE when the hash differs (or the file's size does), MISSING when the document has the column and the manifest or the file does not.
// The hash covers only what changes the column's mesh (its brushes, the material table, the cell size and the versions), not names,
// tags, groups or a brush's lock, so an edit rewrites only the columns it touches.
#pragma once

#include <cstdint>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/level_build.h"
#include "fa/scene/level_doc.h"

namespace fa {

inline constexpr const char* kLevelBakeFormat = "factoria.levelbake/1";
inline constexpr const char* kLevelBakeManifestSuffix = ".levelbake.json";
// Bumped when a bake of the same document would write other bytes (the meshing, the file layout): older bakes become stale.
inline constexpr int kLevelBakeVersion = 1;
inline constexpr std::size_t kLevelBakeMaxCells =
    kLevelMaxCells;  // a manifest lists at most as many columns as a level has

struct LevelBakeCell {
    std::int32_t x = 0, z = 0;
    std::string
        file;  // the file's name inside the folder: cell_<x>_<z>.glb; "" = every brush of the column is cut away (nothing to draw)
    std::string inputHash;  // SHA-256 (hex) of the part of the document this column is made from
    std::uint64_t bytes = 0;
    std::string sha256;   // of the file
    Vec3 bmin{}, bmax{};  // the mesh's bounds, in the level's space
    std::uint64_t vertices = 0, triangles = 0;
};

struct LevelBakeManifest {
    std::string document;  // project path of the *.level.json this was baked from
    float cellSize = kLevelDefaultCellSize;
    int bakeVersion = kLevelBakeVersion;
    int lightmapUvVersion = 0;
    std::string docHash;  // SHA-256 of the whole document's canonical JSON (for people; freshness is judged per column)
    std::vector<LevelBakeCell> cells;  // sorted row by row (z, then x)
    // The material slots that name a *.material.json: a MeshRenderer draws a mesh with one material, so these draw with the slot's
    // colour and texture in the baked files (listed so a tool can say so).
    std::vector<std::string> slotsWithMaterialFile;
    const LevelBakeCell* find(std::int32_t x, std::int32_t z) const;
};

// "cell_<x>_<z>.glb".
std::string level_bake_cell_file(LevelCellCoord coord);
// The name of a document without its folder and its ".level.json": "assets/levels/town.level.json" -> "town".
std::string level_bake_doc_name(std::string_view documentPath);
// The folder a bake writes by default: "assets/levels/<name>".
std::string level_bake_default_folder(std::string_view documentPath);
// "<folder>/<name>.levelbake.json".
std::string level_bake_manifest_path(std::string_view folder, std::string_view documentPath);
// "<folder>/<file>" (a trailing slash on the folder is not doubled).
std::string level_bake_file_path(std::string_view folder, std::string_view file);

// The hash of the part of `doc` that column `cell` is made from (hex SHA-256): the column's brushes in order with their names, tags,
// group and lock left out, the material table, the cell size and the versions. `cell` comes from level_cells_of(doc).
std::string level_bake_cell_hash(const LevelDoc& doc, const LevelCell& cell);
std::string level_bake_doc_hash(const LevelDoc& doc);

Json level_bake_manifest_to_json(const LevelBakeManifest& m);
// Errors say what is wrong with the file, at which JSON pointer, and how to fix it (bake the level again).
Result<LevelBakeManifest> parse_level_bake_manifest(const Json& json, std::string_view file);
// Reads and parses `path` through fa::fs. A missing file is an error whose message starts with the path.
Result<LevelBakeManifest> load_level_bake_manifest(std::string_view path);

enum class LevelBakeCellState { Fresh, Stale, Missing, Removed };
const char* level_bake_cell_state_name(LevelBakeCellState s);
struct LevelBakeCellStatus {
    LevelCellCoord coord;
    LevelBakeCellState state = LevelBakeCellState::Missing;
    std::string reason;  // one sentence for a person
};
struct LevelBakeCheck {
    bool manifestFound = false;
    bool fresh = false;  // a manifest, every column fresh, none left over, versions and cell size the current ones
    std::string reason;  // why it is not fresh ("" when it is); the first problem
    std::vector<LevelBakeCellStatus>
        cells;  // the document's columns in order, then the manifest's columns the document no longer has (Removed)
    int count(LevelBakeCellState s) const;
};
// Compares `manifest` (null: none was found) with the document and its columns. The files are looked at with fa::fs::file_size
// (size only; a file edited by hand to the same size is not noticed, which is what a running game accepts: it must not read every
// baked file at each poll), `folder` being where the manifest was read from. With `verifyHash` each file is also read and its SHA-256
// compared with the manifest's (the tools do, through level_bake_status() of fa/tooling/level_bake.h: level.bake and validate), so a file swapped for an old one of
// the same size is Stale.
LevelBakeCheck level_bake_check(const LevelDoc& doc, const std::vector<LevelCell>& cells,
                                const LevelBakeManifest* manifest, std::string_view folder, bool verifyHash = false);

}  // namespace fa
