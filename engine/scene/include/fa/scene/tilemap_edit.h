// Editing blocks of a Tilemap (M102): the code behind the commands tilemap.set_tiles, tilemap.fill, tilemap.stamp and
// tilemap.copy and the script calls entity.tilemap.setTiles / fill / stamp / copy. Everything writes through set_tilemap_tile /
// set_tilemap_logic, so 2D physics, navigation and the tile rules see the edits like any other.
//
// LAYERS. Every function works on the tiles (`Tilemap::tiles`, value = tile index + flip bits, -1 = empty) or on the logic
// layer (`Tilemap::logic`, 0..65535, 0 = empty), chosen by `TileLayer`. Ortho and iso maps share the grid (row 0 = TOP row);
// only the cell picking differs (tilemap_cell_at_local).
//
// PREVIOUS. A writing function returns `previous`: the old value of every cell it changed, each cell once, in the order the
// cells were first written. Giving that list to tilemap_set_cells() (the same layer) puts the cells back exactly.
//
// LIMITS. Every list or block is capped at kMaxTileEditCells cells, checked before anything is allocated.
#pragma once

#include <cstddef>
#include <span>
#include <vector>

#include "fa/core/types.h"
#include "fa/scene/tilemap.h"

namespace fa {

enum class TileLayer { Tiles, Logic };

// Most cells one edit, one block or one list may hold.
constexpr std::size_t kMaxTileEditCells = 4'000'000;

struct TileCell {
    int col = 0;
    int row = 0;
    int value = 0;  // tile value (index + flip bits, -1 = empty) or logic value
};

// A w x h block of values, row-major, row 0 = top. In a block for the tiles layer -1 means "leave the cell" when it is stamped.
struct TileBlock {
    int w = 0;
    int h = 0;
    std::vector<int> tiles;
};

struct TileEditOutcome {
    std::vector<TileCell> previous;  // the old values of the cells that changed (see the header comment)
    int changed = 0;                 // cells whose value is now different: previous.size()
    int outside = 0;                 // cells that were to be written but lie outside the map (skipped)
};

// Why `value` is not valid for `layer`, or "" when it is: tiles need >= -1 and, when `tileCount` > 0, an index below it;
// logic needs 0..65535.
std::string tile_edit_value_problem(TileLayer layer, int value, int tileCount);

// `value` turned by `rotate` degrees clockwise (0, 90, 180 or 270) and then mirrored in x and/or y, as the picture of a tile
// drawn in a block that is rotated and mirrored the same way: it combines with the tile's own flip bits (kTileFlipX...).
// -1 stays -1.
int transform_tile_value(int value, bool flipX, bool flipY, int rotate);

// `block` rotated clockwise by `rotate` (0, 90, 180, 270), then mirrored in x and/or y. For TileLayer::Tiles every tile value is
// transformed too (transform_tile_value); logic values are only moved. A 90 or 270 turn swaps w and h.
TileBlock transform_tile_block(const TileBlock& block, TileLayer layer, bool flipX, bool flipY, int rotate);

// Writes a list of cells (one brush stroke). Every value is checked first: one bad value writes nothing. Cells outside the map are
// skipped and counted. A cell listed twice is written in order; `previous` holds its value from before the call.
Result<TileEditOutcome> tilemap_set_cells(Tilemap& tm, TileLayer layer, std::span<const TileCell> cells, int tileCount);

// Fills the rectangle (col, row, w, h) with `value`, clipped to the map (the cells outside are counted).
Result<TileEditOutcome> tilemap_fill_rect(Tilemap& tm, TileLayer layer, int col, int row, int w, int h, int value,
                                          int tileCount);

// Fills the region around (col, row) that holds the same value as that cell, 4-connected or (diagonal) 8-connected, with `value`.
// An error when the cell is outside the map or the region is over kMaxTileEditCells cells (nothing is written then).
Result<TileEditOutcome> tilemap_fill_flood(Tilemap& tm, TileLayer layer, int col, int row, int value, bool diagonal,
                                           int tileCount);

// Writes `block` (transformed as transform_tile_block) with its top-left corner at (col, row); -1 in a tiles block leaves the cell.
// `block.tiles.size()` must be w * h. Cells outside the map are clipped and counted.
Result<TileEditOutcome> tilemap_stamp_block(Tilemap& tm, TileLayer layer, int col, int row, const TileBlock& block,
                                            bool flipX, bool flipY, int rotate, int tileCount);

// Reads the block (col, row, w, h); cells outside the map are -1 (tiles) or 0 (logic). The result is what tilemap_stamp_block takes.
Result<TileBlock> tilemap_copy_block(const Tilemap& tm, TileLayer layer, int col, int row, int w, int h);

}  // namespace fa
