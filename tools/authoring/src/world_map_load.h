// Shared by the commands that read a painted map (terrain.from_map, tilemap.from_map, M112; the World Map section of the editor reuses
// the sculpt helper): read a gray PNG as a WorldGrid, resample a grid, load a biomes file or the default set, read the arguments that
// name project paths, and add the hand-sculpt layer to a heightfield. Nothing here touches a World or a terrain.
#pragma once

#include <string>

#include "fa/core/image.h"
#include "fa/core/import_limits.h"
#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/core/world_map.h"
#include "fa/scene/world_map_doc.h"

namespace fa {

// A project-relative path the caller names in `a[key]` (a read only path, so a dry run needs no write rules): a non-empty string
// that is not absolute and does not leave the project. Throws CommandError (invalid_argument) at "/<key>" with the fix; `extension`
// is only used in the hint (".png", ".worldmap.json").
std::string world_map_read_path(const Json& a, const char* key, const char* extension);

// An optional whole number `a[key]` in lo..hi, `fallback` when the key is missing or null. Throws CommandError at "/<key>".
int world_map_whole_arg(const Json& a, const char* key, int lo, int hi, int fallback);

// A gray PNG (8 or 16 bit; a colour picture is read as its luminance) as a grid of 0..1 values, cellSize 1, row 0 = the top of the
// picture (world_grid_from_u16). Errors name the file.
Result<WorldGrid> load_painted_grid(const std::string& path, const ImportLimits& limits);

// `src` resampled to w x h samples with the WorldGrid::sample convention (the first and last sample sit on the edges), cellSize as given.
WorldGrid resample_grid(const WorldGrid& src, int w, int h, float cellSize);

// The biomes of `path` (a *.biomes.json), or default_biomes() when `path` is empty.
Result<BiomesDoc> load_biomes_or_default(const std::string& path);

// The hand-sculpt layer. Reads the 16-bit gray PNG `path` (any size: it is sampled bilinearly over the whole heightfield, first and last
// pixel on the edges; 32768 = no change, one unit = `heightScale` / 65535 metres, as sculpt_delta_metres), adds its metres to `heights`
// (metres, any size) and then CLAMPS EVERY HEIGHT AT 0 OR MORE: the terrain commands store heights from 0 (Terrain.heightOffset 0), so a
// sculpt that digs below the lowest point of the painted map cuts the ground at 0. Errors (the file, a picture the limits refuse) change
// nothing.
Result<void> add_sculpt_layer(const std::string& path, const ImportLimits& limits, float heightScale,
                              WorldGrid& heights);

}  // namespace fa
