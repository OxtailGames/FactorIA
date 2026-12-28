// The state of the Tilemap tool (tilemap_tool.cpp; Panels > Tilemap tool): the mode, the tile and the brush the user picked, the cell
// under the mouse and the stroke being drawn. This file also declares the pure parts the tool is made of (the cells of a brush, a
// line, a rectangle and a flood fill, the stamp turned and flipped, the picking of a cell in an orthogonal or isometric map and the
// ONE command a finished stroke becomes), which tools/editor/tests/tilemap_tool_tests.cpp tests without a window. Lives inside the
// Editor.
#pragma once

#include <cstddef>
#include <cstdint>
#include <functional>
#include <optional>
#include <string>
#include <unordered_map>
#include <unordered_set>
#include <utility>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/render/renderer.h"
#include "fa/scene/autotile.h"
#include "fa/scene/components.h"
#include "fa/scene/tile_rules.h"
#include "fa/scene/tilemap_edit.h"
#include "fa/scene/world.h"

namespace fa::editor {

enum class TilemapMode { Off, Brush, Line, Rect, Fill, Eraser, Picker, Stamp, Select, Terrain };

// A cell of a map (column, row; row 0 = TOP row).
struct CellPos {
    int col = 0;
    int row = 0;
    bool operator==(const CellPos&) const = default;
};

// Largest brush side the panel offers (a brush is size x size cells).
inline constexpr int kTilemapMaxBrush = 16;
// The most cells one stroke collects (a drag over a 1000 x 1000 map is 1,000,000): the stroke ends there like a release and the
// panel says so. The same number the commands take at most (kMaxTileEditCells): a longer stroke could not be written as one step.
inline constexpr std::size_t kTilemapMaxStrokeCells = kMaxTileEditCells;
// The most cells of a flood fill the viewport previews as ghost tiles (the command itself fills up to kMaxTileEditCells).
inline constexpr std::size_t kTilemapMaxPreviewCells = 200'000;
// The most ghost tiles drawn in a frame (the rest of a big stroke is only the outline).
inline constexpr std::size_t kTilemapMaxGhostCells = 6000;

// What a stroke has collected between the press and the release. The settings are copied at the press: a change of the panel
// mid-stroke does not change it.
struct TilemapStroke {
    bool active = false;
    std::string entity;  // id of the Tilemap entity (the layer) the stroke edits
    TilemapMode mode = TilemapMode::Off;
    bool logic = false;   // the logic layer (values) instead of the tiles
    bool invert = false;  // Ctrl (Cmd on a Mac) at the press: a brush erases, an eraser paints, a terrain brush erases
    int value = 0;        // tile value (index + flip bits) or logic value; -1 / 0 for the eraser
    int size = 1;
    bool round = false;
    bool filled = true;
    bool diagonal = false;
    CellPos start, end;          // the cells of the press and of the mouse now
    std::vector<CellPos> flood;  // fill: the region the press found (the ghost tiles; empty when it was too big)
    std::vector<CellPos>
        cells;  // brush, eraser, terrain: the cells touched, in the order the mouse drew them (each once)
    std::unordered_set<std::uint64_t> seen;
    TileBlock stamp;  // stamp: the block as copied (the transforms below are given to the command)
    int rotate = 0;   // clockwise degrees: 0, 90, 180, 270
    bool flipX = false, flipY = false;
    std::string terrain;
    int mapWidth = 0, mapHeight = 0;  // the size of the map at the press
};

// What the palette knows about the tileset of the target Tilemap besides its picture, read again when the Json fields change
// (the palette compares the sources every frame, which costs no allocation): the animated tiles, the tiles with collision shapes
// and the solid tiles.
struct TilemapPaletteMarks {
    Json animationsSource, shapesSource, solidSource;
    std::vector<TileAnimation> animations;
    std::unordered_set<int> shapes;  // plain tile indices that have collision shapes (Tilemap.tileShapes)
    std::unordered_set<int> solid;   // plain tile indices of Tilemap.solidTiles
    std::unordered_map<int, std::size_t>
        animationOf;  // plain tile index -> its entry in `animations` (the first one: it wins)
    Json terrainsSource;
    std::vector<Terrain>
        terrains;  // Tilemap.terrains parsed (empty when it does not parse): read every frame, parsed once per change
};

struct TilemapUi {
    // ---- what the user picked (the section)
    TilemapMode mode = TilemapMode::Off;
    TilemapMode lastMode = TilemapMode::Brush;  // what the menu entry and the shortcut arm
    int tile = 0;            // the current tile's value: tileset index plus flip bits (kTileFlipX...)
    int logicValue = 1;      // the current logic value 0..65535
    bool editLogic = false;  // paint the logic layer instead of the tiles
    int brushSize = 1;
    bool roundBrush = false;
    bool rectFilled = true;
    bool fillDiagonal = false;  // flood fill: 8-connected
    TileBlock stamp;            // the block to stamp (from the palette tile or a Select drag)
    bool stampIsLogic = false;  // the block holds logic values (copied from the logic layer)
    int stampTurns = 0;         // quarter turns clockwise
    bool stampFlipX = false, stampFlipY = false;
    int terrain = 0;                         // an index into the parsed Tilemap.terrains
    std::unordered_set<std::string> locked;  // ids of the layers the tool refuses to paint (editor-only, not saved)
    std::unordered_set<std::string> hidden;  // ids of the layers the viewport does not draw (editor-only, not saved)
    // ---- the tileset palette (tilemap_palette.cpp)
    float paletteZoom = 2.0f;  // pixels on screen per pixel of the tileset picture
    bool paletteGrid = true;
    int paletteHover = -1;     // the tile under the mouse in the palette this frame (-1 = none)
    int paletteDragFrom = -1;  // the tile the mouse went down on while a drag is on (-1 = none)
    int paletteDragTo = -1;
    int palettePicks = 0;  // tiles and blocks picked in the palette (the autotest reads it)
    TilemapPaletteMarks paletteMarks;
    // ---- the cell under the mouse this frame
    bool hasCell = false;
    CellPos cell;
    bool cellInside = false;
    // ---- the stroke being drawn
    TilemapStroke stroke;
    int strokes = 0;     // strokes sent (the autotest reads it)
    int ghostCells = 0;  // ghost tiles drawn in the last frame (the autotest reads it)
    std::string error;   // the last problem, shown in the panel
    std::string notice;  // the last thing the tool did (a pick, a copy), shown in the panel
    // ---- the rules check of the selected map (tilemap.check_rules), run again only when that entity changes
    std::string rulesCheckId;
    std::uint64_t rulesCheckRevision = 0;
    bool rulesChecked = false;
    std::string rulesWarning;  // empty: the rules are fine (or there are none); otherwise the line the panel shows
};

// ---------------------------------------------------------------------------------------------------------- pure parts --
// The cells of a size x size brush whose middle is (col, row), clipped to a map of width x height cells (0 or less: not clipped).
// `round` keeps the cells inside the ellipse that touches the four sides of the square (size 1 and 2 are always the full square).
std::vector<CellPos> tilemap_brush_cells(int col, int row, int size, bool round, int width, int height);
// The cells of the line from a to b (Bresenham, both ends included), clipped to the map (width x height, 0 = not clipped). The
// number of steps is the longer side of the box, never a time.
std::vector<CellPos> tilemap_line_cells(CellPos a, CellPos b, int width, int height);
// The cells of the rectangle with corners a and b (in any order): all of them (`filled`) or only the border, clipped to the map.
std::vector<CellPos> tilemap_rect_cells(CellPos a, CellPos b, bool filled, int width, int height);
// The region a flood fill of the cell `start` would change: the cells connected to it (by edges, or also by corners with
// `diagonal`) that hold the same value, read through `at(col, row)`. Stops at `maxCells` and sets `truncated`. Empty when `start`
// is outside the map.
std::vector<CellPos> tilemap_flood_cells(int width, int height, const std::function<int(int, int)>& at, CellPos start,
                                         bool diagonal, std::size_t maxCells, bool& truncated);

// The block a stamp writes: `block` turned `turns` quarter turns clockwise, then mirrored (the order tilemap.stamp uses), with each
// tile's own flip bits turned with it (`logic`: the values are logic values, only their places move).
TileBlock tilemap_stamp_preview(const TileBlock& block, int turns, bool flipX, bool flipY, bool logic = false);
// The cell where the top-left corner of a w x h block goes so the block is centred on `at`.
CellPos tilemap_stamp_origin(CellPos at, int w, int h);

// The tile value `value` turned one quarter turn clockwise / mirrored: what R, X and Y do to the current tile.
int tilemap_tile_turned(int value);
int tilemap_tile_flipped_x(int value);
int tilemap_tile_flipped_y(int value);

// The cell of the Tilemap `tm` (whose entity has `worldMatrix`) under a point of the world plane (x, y; `z` is the entity's depth).
// Orthogonal and isometric maps. False when the tile size is not positive or the matrix cannot be inverted. The cell may lie
// outside the map: compare it with tilemap_size().
bool tilemap_cell_at_world(const Tilemap& tm, const Mat4& worldMatrix, Vec2 world, float z, int& col, int& row);
// The four corners of cell (col, row) in the entity's local space, y up: a rectangle for an orthogonal map, the diamond of the
// ground for an isometric one. Order: top-left, top-right, bottom-right, bottom-left (orthogonal); top, right, bottom, left (iso).
void tilemap_cell_corners(const Tilemap& tm, int col, int row, Vec2 out[4]);

// The rectangle with corners a and b (any order) clipped to a map of width x height cells: false when nothing of it is inside.
bool tilemap_rect_clip(CellPos a, CellPos b, int width, int height, int& col, int& row, int& w, int& h);

// What the picker reads at `c`: the tile value (flip bits included, -1 = empty) or the logic value (0 = empty). nullopt when the
// cell is outside the map.
std::optional<int> tilemap_pick_value(const Tilemap& tm, bool logic, CellPos c);

// The texture coordinates of the four corners of a drawn tile (top-left, top-right, bottom-right, bottom-left of the screen quad)
// for tile value `value`: the tile's rectangle uvMin..uvMax of the tileset image, transposed first, then mirrored in x, then in y
// (the order of kTileTranspose / kTileFlipX / kTileFlipY).
void tilemap_tile_quad_uv(int value, Vec2 uvMin, Vec2 uvMax, Vec2 out[4]);

// The entities of the layers of the map that holds `selected`, by draw order (Tilemap.layer, then the order in the hierarchy): the
// selected Tilemap's siblings under the same parent (the parent too when it has a Tilemap), or its own children when it has no
// parent. Only entities with a Tilemap. Empty when `selected` has none.
std::vector<Entity> tilemap_layer_entities(const World& w, Entity selected);

// The entity bits of the layers `hidden` names (for Renderer::set_editor_hidden), and nothing at all when `editing` is false (Play,
// Pause). An id whose entity is gone, or has no Tilemap any more, is dropped from `hidden` on the first Edit frame without it, so a
// layer deleted and brought back by an undo shows again, visible.
std::unordered_set<std::uint64_t> tilemap_hidden_bits(const World& w, std::unordered_set<std::string>& hidden,
                                                      bool editing);

// Sets the hidden layers on the renderer for the scope and empties them again at the end, so a capture drawn outside the scope
// (Screenshot, game.screenshot, render.inspect, a build) never sees a hidden layer. No renderer or an empty set touches nothing.
class TilemapHideScope {
public:
    TilemapHideScope(Renderer* renderer, std::unordered_set<std::uint64_t> bits);
    ~TilemapHideScope();
    TilemapHideScope(const TilemapHideScope&) = delete;
    TilemapHideScope& operator=(const TilemapHideScope&) = delete;

private:
    Renderer* renderer_ = nullptr;  // null: nothing was set
};

// The names of the logic values of `rules` ("values": {"ground": 1}) as (value, name) pairs ordered by value then name: only
// whole numbers 1..65535. A value with no name is not listed.
std::vector<std::pair<int, std::string>> tilemap_logic_names(const Json& rules);
// The name of logic value `value` ("" when there is none).
std::string tilemap_logic_name(const Json& rules, int value);

// ---------------------------------------------------------------------------------------------------- palette (pure parts) --
// How the tileset picture of a Tilemap is cut: tileset_columns() columns, the rows that fit, and the number of tiles.
struct TilesetCut {
    int columns = 0;
    int rows = 0;
    int count = 0;  // columns * rows (tileset_tile_count)
};
// The cut of an image of imageW x imageH pixels by the tileSize, columns, margin and spacing of `tm`. All zero when the image or
// the tile size is empty.
TilesetCut tilemap_tileset_cut(const Tilemap& tm, int imageW, int imageH);
// The top-left pixel of tile `index` (0-based, row by row). False when the index is outside the cut or the tile does not lie fully
// inside the image (a Tilemap.columns wider than the picture).
bool tilemap_tileset_tile_origin(const Tilemap& tm, const TilesetCut& cut, int imageW, int imageH, int index, float& x,
                                 float& y);
// The tile under the pixel (x, y) of the picture: the margin and the gap of the spacing belong to the tile before them. -1 outside
// the cut (and for a tile that does not lie inside the picture).
int tilemap_tileset_index_at(const Tilemap& tm, const TilesetCut& cut, int imageW, int imageH, float x, float y);
// The block of tiles between tiles `a` and `b` (the corners of the rectangle the user dragged, in any order), each with `flags` (the
// flip bits of the current pick) added. Empty block when a or b is outside the cut.
TileBlock tilemap_palette_block(const TilesetCut& cut, int a, int b, int flags);
// The tile an animation of plain index `tile` shows at `ms` (looping); `tile` when it has no animation.
int tilemap_animated_tile(const std::vector<TileAnimation>& animations, int tile, double ms);
// The tile animation `a` shows at `ms` (looping): its own tile when it has no frames or no length.
int tilemap_animation_frame(const TileAnimation& a, double ms);
// Reads the animations, shapes, solid tiles and terrains of `tm` into `marks` when their Json changed since the last call.
void tilemap_palette_marks_update(TilemapPaletteMarks& marks, const Tilemap& tm);

// The colour (IM_COL32 packed ABGR) a logic value is drawn with, in the viewport and in the palette.
std::uint32_t tilemap_logic_colour(int value, int alpha);

// The ONE command a finished stroke becomes (its arguments are what edit_command takes): tilemap.set_tiles for a brush, an eraser,
// a line and an outline rectangle (the cells, in the order they were drawn), tilemap.fill for a filled rectangle and a flood fill,
// tilemap.stamp for a stamp and tilemap.paint_terrain for the terrain brush. nullopt when the stroke has nothing to write (no
// cell inside the map, an empty stamp, no terrain name, a mode that writes nothing).
struct TilemapCall {
    std::string command;
    Json args;
};
std::optional<TilemapCall> tilemap_stroke_call(const TilemapStroke& s);

// Adds the cells a mouse move from `from` to `to` touches to a brush-like stroke (brush, eraser, terrain): the brush footprint at
// every cell of the line between them, each cell once. Returns how many cells were new. Nothing happens once the stroke holds
// kTilemapMaxStrokeCells.
std::size_t tilemap_stroke_extend(TilemapStroke& s, CellPos from, CellPos to);

// True when running `command` (called through the editor in edit mode) may change what the rules of a map read: the editor then
// runs the rule layers once (Engine::update_tile_rules) so the output layers are dressed in the same frame.
bool tilemap_command_runs_rules(const std::string& command, const Json& args = Json());
// The line the panel shows for a tilemap.check_rules result: empty when it has no errors and no warnings, otherwise the counts
// and the first issue's message ("Rules: 1 error, 2 warnings. /rules/rules/0/target: no such layer"). An error result (no
// "errors" number) gives a line that says the check failed.
std::string tilemap_rules_warning(const Json& checkResult);

}  // namespace fa::editor
