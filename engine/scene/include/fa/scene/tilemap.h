// Tilemap data helpers shared by the scene loader (load-time checks), project validation and the
// scene.import_ascii command.
//
// Geometry (the renderer in fa_render and the collision in fa_physics use the same convention):
//   the Tilemap entity's position is the map's TOP-LEFT corner, +Y up, row 0 = top row;
//   tile (col, row) covers x in [col*tw, (col+1)*tw] and y in [-(row+1)*th, -row*th] in the entity's local space
//   (tw, th = tileSize); the world matrix of the entity (position, rotation, scale) maps that to the world.
// ISOMETRIC maps (Tilemap::projection) keep row 0 = the top row and col 0 = the left column of the data, but the cells are
//   diamonds: +col runs down-right and +row down-left on screen. The entity's position is the TOP corner of the map (the top
//   vertex of tile (0, 0)); with hw = tw / 2 and hh = groundHeight / 2 (tilemap_ground_height()) the centre of tile
//   (col, row) is ((col - row) * hw, -(col + row + 1) * hh) in local space. The tile image is tw wide and th high with the
//   diamond's top corner groundOffset below its top edge. tilemap_cell_center() and tilemap_cell_at_local() hold both
//   geometries; the renderer, 2D physics, light occluders, tile paths, bounds and scripts all go through them.
#pragma once

#include <cstdint>
#include <span>
#include <string>
#include <vector>

#include "fa/core/math.h"
#include "fa/scene/components.h"

namespace fa {

// FLIPPED AND ROTATED TILES. A tile value is the tileset index in its low 28 bits plus three flag bits above them, so one
// integer in `Tilemap.tiles` says which image and how it is turned (the same three operations as Tiled's flip flags):
//   kTileFlipX       268435456 (1 << 28)  mirror left-right
//   kTileFlipY       536870912 (1 << 29)  mirror top-bottom
//   kTileTranspose  1073741824 (1 << 30)  mirror across the top-left to bottom-right diagonal
// The image is transposed FIRST, then mirrored in x, then in y. A 90 degree clockwise turn is transpose + flipX, 180 is
// flipX + flipY, 270 (90 counter-clockwise) is transpose + flipY. Flags never change which tile it is: -1 stays empty,
// `solidTiles` and the tileset range check look at the index only, so a flipped solid tile is still solid. Build values
// with make_tile() (or in scene.import_ascii legends: {"tile": 3, "flipX": true, "rotate": 90}).
constexpr int kTileFlipX = 1 << 28;
constexpr int kTileFlipY = 1 << 29;
constexpr int kTileTranspose = 1 << 30;
constexpr int kTileIndexMask = kTileFlipX - 1;
constexpr int kTileFlagMask = kTileFlipX | kTileFlipY | kTileTranspose;

// The tileset index of a tile value (flags removed); -1 stays -1.
inline int tile_index(int value) { return value < 0 ? -1 : (value & kTileIndexMask); }
// The flag bits of a tile value (0 for -1).
inline int tile_flags(int value) { return value < 0 ? 0 : (value & kTileFlagMask); }
// `index` turned `turns` quarter turns clockwise (any integer, wrapped to 0..3), then mirrored in x and/or y.
int make_tile(int index, int turns = 0, bool flipX = false, bool flipY = false);

// One problem found in the data of a Tilemap component.
struct TilemapIssue {
    bool error = true;    // false = warning
    std::string pointer;  // JSON pointer relative to the component, e.g. "/tiles/12" ("" = the whole component)
    std::string message;
    std::string hint;
};

// The effective grid of a Tilemap: the ONE definition of the map size and tile list. The renderer, 2D physics, the editor
// and tooling all read a Tilemap through tilemap_size() / tilemap_tile_at() / tilemap_grid(), so what is drawn is exactly
// what collides.
// `Tilemap::tiles` is ONE flat array of integers (fa::ArrayI32), row-major, row 0 = TOP row; scene and prefab files may
// also write it as an array of rows, which the loader flattens (flatten_tilemap_rows(): the rows set width and height),
// and it is always saved flat.
//   * width/height come from the fields. A missing width (0) makes the whole list ONE row, or tiles / height columns when
//     only height is set; a missing height (0) is the number of rows needed for the list at that width. Extra entries
//     beyond width*height are ignored, missing ones are -1.
// Negative numbers are -1 (empty). Entries keep their flip/rotate flag bits (see kTileFlipX): tile_index() says which
// tile, tile_flags() how it is turned.
//
// CHANGES AND CACHES. `tiles` counts its writes (tiles.version(), tiles.dirty_since(): fa/core/typed_array.h),
// so a consumer that derives data from a map (physics bodies, render chunks, nav grids) compares a TilemapStamp with the
// one it built from instead of reading every tile. Every function here that only reads uses the const accessors; a
// consumer must too (`std::as_const(tm.tiles)`, a `const Tilemap&`), because a mutable `data()` / `operator[]` counts as a
// write and would make every cache rebuild every frame.
struct TilemapSize {
    int width = 0;   // tiles per row
    int height = 0;  // number of rows
    bool empty() const { return width <= 0 || height <= 0; }
};
// Just the size of the effective grid (cheap: no tile list is built). 0 x 0 when `tiles` is empty.
TilemapSize tilemap_size(const Tilemap& tm);
// width * height of `size` as a 64-bit count (0 when it is empty): never overflows.
std::uint64_t tilemap_cell_count(const TilemapSize& size);
// True when the grid is not empty and its width * height is at most kMaxTypedArrayElements, the most cells a Tilemap array
// can hold. A map whose width and height are far beyond its tiles (a hostile file, a half-loaded component) fails this; every
// loop, allocation or write that sizes itself from width * height checks it first (set_tilemap_tile / set_tilemap_logic,
// the tile rules, the block edits).
bool tilemap_cells_ok(const TilemapSize& size);
inline bool tilemap_cells_ok(const Tilemap& tm) { return tilemap_cells_ok(tilemap_size(tm)); }

// The tile value at (col, row) read in place from `tiles` (no list is built, unlike tilemap_grid()); -1 when empty or
// outside `size` (from tilemap_size()). The renderer draws through this every frame; it never touches tiles.version().
int tilemap_tile_at(const Tilemap& tm, const TilemapSize& size, int col, int row);

// Writes one tile in place: only that element of `tiles` changes (a flat list shorter than the map grows to reach the
// cell). `value` is the tile index plus flag bits, or -1 to empty the cell. A write that changes the cell is counted ONCE
// by the array (tiles.version() goes up by one, the dirty range covers the cell) and recorded as a TileEdit (Tilemap::edits,
// read through tilemap_edits_since) for the consumers that patch instead of rebuilding;
// a cell that already holds `value` changes and records nothing, so version bumps and edits match one to one. Returns false
// (nothing written) when (col, row) is outside the map's size (tilemap_size), `value` is below -1, or the map's width * height
// is over kMaxTypedArrayElements (tilemap_cells_ok).
bool set_tilemap_tile(Tilemap& tm, int col, int row, int value);

// The change counter of the map: tiles.version() plus the number of times width / height changed between two calls of
// this function (the first call only takes the baseline). It only goes up for one map; compare it with an earlier result
// to learn that the map changed (nav.tileVersion in scripts). Cheap: no tile is read.
std::uint32_t tilemap_version(Tilemap& tm);

// What a cache of data derived from a map keeps next to the data: the identity of the tiles array (a component removed
// and added again, or a world restored from a copy, is another array at version 0 again), its version, and the size the
// tiles were read with. The map is unchanged since the stamp was taken exactly when the two stamps are equal (the
// write history, tm.tiles.dirty_since(stamp.version, ...), says WHERE it changed when they are not).
struct TilemapStamp {
    std::uint64_t arrayId = 0;  // tm.tiles.id(); 0 = never taken
    std::uint64_t version = 0;  // tm.tiles.version()
    std::int32_t width = 0;
    std::int32_t height = 0;
    std::size_t count = 0;  // tm.tiles.size()
    bool operator==(const TilemapStamp&) const = default;
};
TilemapStamp tilemap_stamp(const Tilemap& tm);

// What changed in the map since `stamp`, when the recorded edits explain all of it: true and `edits` = the edits to apply,
// oldest first (empty when the stamp is current). It is true only when the stamp is of the same array (id), the same size
// and the same number of tiles, and the list holds exactly one edit for every version step between the stamp and now. A
// write that bypassed set_tilemap_tile, a whole-array write, an assignment from another Tilemap (it carries the other's
// edits, which belong to another array) and an edit dropped from a full list each leave a step with no edit: the answer
// is false and the consumer must look at every tile. `edits` points into tm.edits: valid until the next set_tilemap_tile
// on this map.
bool tilemap_edits_since(const Tilemap& tm, const TilemapStamp& stamp, std::span<const TileEdit>& edits);

// True when `fields` (the JSON of a Tilemap component as written in a file or a command) gives `tiles` as an array of
// rows. Such a value is flattened with flatten_tilemap_rows() before it reaches the component.
bool tilemap_rows_form(const Json& fields);
// What is wrong with a `tiles` that is NOT in the rows form, before it reaches the array (which would only say "expected an
// integer"): a value that is not an array, an element that is not a whole number (a string row from ASCII art points at
// scene.import_ascii). Pointers are relative to the component ("/tiles/3"); at most a handful per kind.
std::vector<TilemapIssue> check_tilemap_tiles_json(const Json& fields);
// Turns a rows-form `tiles` in `fields` into the flat list and sets `width` and `height` to the rows' size. Reports what
// is wrong (a row of another length than the first (or than `width`), a different `height`, a tile that is not an
// integer, a map over kMaxTypedArrayElements) as TilemapIssues whose pointers are relative to the component
// ("/tiles/3", "/tiles/3/7"); then `fields` is left as it was. Nothing happens for a flat or missing `tiles`.
std::vector<TilemapIssue> flatten_tilemap_rows(Json& fields);
// The same for `logic` (M102): true when `fields` gives `logic` as an array of rows. flatten_tilemap_logic_rows() turns it into
// the flat list; the rows must all have `width` entries (the first row's length when width is 0) and there must be `height`
// of them when height is set, so call it AFTER flatten_tilemap_rows() on the same `fields` (a tiles array of rows has set
// width and height by then). Unlike tiles, logic never sets width or height. Pointers ("/logic/3", "/logic/3/7") are relative
// to the component; `fields` is left as it was when something is wrong.
bool tilemap_logic_rows_form(const Json& fields);
std::vector<TilemapIssue> flatten_tilemap_logic_rows(Json& fields);
// Replaces the tiles from JSON for code that builds maps by hand (tests, tools): a flat array keeps width and height as
// they are; an array of rows (shorter rows are padded with -1) sets them. Anything that is not a non-negative number is -1.
void set_tilemap_tiles(Tilemap& tm, const Json& tiles);

// The size plus the flat tile list.
struct TilemapGrid {
    int width = 0;           // tiles per row
    int height = 0;          // number of rows
    std::vector<int> tiles;  // width * height entries, row-major, row 0 = TOP row, -1 = empty

    bool empty() const { return width <= 0 || height <= 0; }
    // Tile at (col, row); -1 when outside the map.
    int at(int col, int row) const {
        if (col < 0 || row < 0 || col >= width || row >= height) return -1;
        return tiles[std::size_t(row) * std::size_t(width) + std::size_t(col)];
    }
};
TilemapGrid tilemap_grid(const Tilemap& tm);

// Number of tile columns of the tileset image for this tilemap: `columns` when it is set (> 0), otherwise derived from
// the image: whole tiles that fit in imageWidth after `margin` and `spacing` (at least 1). 0 when it cannot be known
// (columns not set and no usable image width or tileSize).
int tileset_columns(const Tilemap& tm, int imageWidth);

// Checks the DATA of a Tilemap as loaded from a scene or prefab: `tiles` holds integers (>= -1), its size matches
// width*height, solidTiles is a list of integers, tileSize is positive. Reports at most a handful of
// problems per kind so a broken 1000-tile map does not flood the output. Called by the scene loader (so scene.load,
// factoria validate and the engine report it with file + JSON pointer).
std::vector<TilemapIssue> check_tilemap(const Tilemap& tm);

// ---- the logic layer (M102): Tilemap::logic, integers 0..65535 with the size and row order of `tiles` (empty = none).
// Counted like the tiles: set_tilemap_logic() is the only write that keeps the edit log, and a whole-array write (load,
// set_component, a script assigning the array) is a version step with no edit, which tilemap_logic_edits_since() answers
// with false ("everything changed", look at every cell).

// The logic value at (col, row), read in place; 0 when there is no logic layer, when `size` (tilemap_size()) is empty or the
// cell lies outside it.
int tilemap_logic_at(const Tilemap& tm, const TilemapSize& size, int col, int row);

// Writes one logic value. `value` is 0..65535, else false (nothing written); false too when (col, row) is outside the map's
// size or the map's width * height is over kMaxTypedArrayElements. A write that changes the cell is counted ONCE (logic.version() + 1) and recorded in Tilemap::logicEdits (TileEdit
// with the old and new logic VALUES, not tile indices); a cell that already holds `value` records nothing. Writing a
// non-zero value to a map with no logic layer creates it (width*height zeros first, a whole-array change); writing 0 to a map
// with none does nothing and returns true.
bool set_tilemap_logic(Tilemap& tm, int col, int row, int value);

// The change counter of the logic layer: logic.version() (a size change of the map shows in tilemap_logic_stamp()).
std::uint32_t tilemap_logic_version(const Tilemap& tm);

// What a cache derived from the logic layer keeps: like TilemapStamp, of the `logic` array (arrayId = logic.id()).
TilemapStamp tilemap_logic_stamp(const Tilemap& tm);

// What changed in the logic layer since `stamp`: the same contract as tilemap_edits_since() on the logic edit log. false =
// look at every cell (a whole-array write, another array, a different size, an edit dropped from a full list).
bool tilemap_logic_edits_since(const Tilemap& tm, const TilemapStamp& stamp, std::span<const TileEdit>& edits);

// Replaces the grid: width, height and `tiles` as a flat row-major array (row 0 = TOP row, -1 = empty).
// tiles.size() must be width*height. A non-empty `logic` layer is resized to the same width x height: the cells that exist in
// both keep their value (by column and row), new cells are 0 (an edit log is not kept: that is a whole-array change).
void set_tilemap_grid(Tilemap& tm, int width, int height, const std::vector<int>& tiles);

// True when the map is drawn and collides as diamonds (Tilemap::projection == Isometric).
inline bool tilemap_isometric(const Tilemap& tm) { return tm.projection == TilemapProjection::Isometric; }

// Height of one grid row's footprint: tileSize.y for an orthogonal map; for an isometric one groundHeight, or tileSize.y when
// groundHeight is 0. The rows of an isometric map are half of it apart.
float tilemap_ground_height(const Tilemap& tm);

// Centre of tile (col, row) in the tilemap entity's LOCAL space. Orthogonal: ((col + 0.5) * tw, -(row + 0.5) * th).
// Isometric: ((col - row) * tw / 2, -(col + row + 1) * groundHeight / 2), the middle of the diamond.
Vec2 tilemap_cell_center(const Tilemap& tm, int col, int row);

// The cell that contains a point of the tilemap's local space (y up), whether or not it lies inside the map: the caller
// compares it with tilemap_size(). Orthogonal: the square; isometric: the diamond (its edges belong to the cell on their
// right and below). False when the tile size is not positive.
bool tilemap_cell_at_local(const Tilemap& tm, Vec2 local, int& col, int& row);

// The linear map from the tilemap's local space to CELL space, where cell (col, row) is the unit square
// [col, col+1) x [row, row+1): cx = m[0] * x + m[1] * y, cy = m[2] * x + m[3] * y. Orthogonal: (x / tw, -y / th). Isometric:
// the same for a diamond grid, so a walk through cells works on both. All zero when the tile size is not positive.
void tilemap_local_to_cell(const Tilemap& tm, float m[4]);

// The box (min x, min y, max x, max y, local space, y up) the drawn tiles of an isometric or orthogonal map of `size` cover,
// tall tile images (groundOffset, a taller tileSize) included.
Rect tilemap_local_bounds(const Tilemap& tm, const TilemapSize& size);

// Number of tiles a tileset image of imageWidth x imageHeight pixels holds for this tilemap: tileset_columns() times the
// number of whole tile rows. 0 when it cannot be known.
int tileset_tile_count(const Tilemap& tm, int imageWidth, int imageHeight);

}  // namespace fa
