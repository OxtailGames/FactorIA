// Filling a region of a Tilemap from a grid of terrain names (M112, docs/BIG_WORLDS_WORLDMAP.md "A 2D overworld Tilemap"): the code behind
// `tilemap.from_map`. Each cell of the grid names one terrain of `Tilemap.terrains` (autotile rules); the cell gets that
// terrain's tile and the terrains are re-tiled (retile_terrain_grid), so coasts, shores and borders take their transition tiles.
//
// ORIENTATION. Row 0 of the grid is the TOP row of the region, which is the tilemap's row `row` (the tilemap convention: row 0
// of `Tilemap::tiles` is the top). A grid made from a painted map (row 0 = north) lands north-up on the tilemap unchanged.
#pragma once

#include <span>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/types.h"
#include "fa/scene/tilemap.h"
#include "fa/scene/tilemap_edit.h"

namespace fa {

struct TerrainFillResult {
    std::vector<std::pair<std::string, int>>
        perTerrain;                  // cells set per terrain, in the order of Tilemap.terrains; only terrains used
    int filled = 0;                  // cells of the grid that named a terrain and lie inside the map
    int outside = 0;                 // cells of the grid that named a terrain but lie outside the map (skipped)
    int changed = 0;                 // cells whose tile is now different (filled cells and re-tiled neighbours)
    std::vector<TileCell> previous;  // the old value of every changed cell: tilemap_set_cells(previous) puts them back
};

// Sets the cells of the region (`col`, `row`, `w`, `h`; the grid `names` holds w * h entries, row-major) to the terrain each
// names and re-tiles every terrain cell of the map. An EMPTY name leaves the cell untouched (what it held stays, and a retile
// only changes cells that already belong to a terrain). With `apply` false nothing is written: the result is what the call
// would do. Errors, with nothing written: the grid is not w * h cells (or over kMaxTileEditCells), an unknown terrain name (with
// "did you mean" and the first cell that names it), invalid terrain rules, no map.
Result<TerrainFillResult> fill_terrain_region(Tilemap& tm, int col, int row, int w, int h,
                                              std::span<const std::string> names, bool apply = true);

}  // namespace fa
