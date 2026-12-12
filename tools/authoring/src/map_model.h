// The in-memory form of a tile map read from a Tiled (.tmx/.tmj + .tsx/.tsj/.tx) or an LDtk (.ldtk, .ldtkl) file (M102).
//
// The readers (map_read_tiled.cpp, map_read_ldtk.cpp) only READ: they build a MapModel and open no file but the ones the map
// names (tilesets, templates, external levels), under the path rules below. scene.import_map turns a model into a scene.
//
// Tile values. Every layer cell holds a GLOBAL tile id: 0 = empty, otherwise
//     (tileset.firstGid + tile index inside the tileset) | flip bits,
// where the flip bits are the engine's (fa/scene/tilemap.h: kTileFlipX 1<<28, kTileFlipY 1<<29, kTileTranspose 1<<30), the
// same meaning as Tiled's horizontal / vertical / diagonal flags. An LDtk project has no gids: the reader gives its tilesets
// consecutive firstGids (1, then 1 + the previous tile count, ...), so one layer cell reads the same way in both formats.
//
// Paths. A path inside a file is untrusted. It is resolved against the folder of the file that holds it and normalised
// (forward slashes, no "." or ".."). An absolute path, or one that leaves `rootDir` (default: the folder of the map), is
// never opened: the reader leaves it out (the field stays empty) and adds a warning, and the command decides what to do.
// Every path stored here is in the same form as the path the map was read from (relative stays relative).
#pragma once

#include <cstdint>
#include <functional>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/import_limits.h"
#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa::maps {

// ---- Common ---------------------------------------------------------------------------------------------------

enum class Orientation { Orthogonal, Isometric, Staggered, Hexagonal };
// "orthogonal", "isometric", "staggered", "hexagonal". The engine draws the first two; the command refuses the others.
const char* orientation_name(Orientation o);

enum class PropertyType { String, Int, Float, Bool, Color, File, Object, Enum, Array, Class };
const char* property_type_name(PropertyType t);

// A custom property. `value` is a Json string / integer / number / bool / array / object by type. A color is "#rrggbb" or
// "#rrggbbaa" (Tiled's #aarrggbb is converted). An Object property holds the referenced object's id (Tiled) or entity iid
// (LDtk). An Enum holds the value name and `typeName` the enum. A Class holds an object of members.
struct MapProperty {
    std::string name;
    PropertyType type = PropertyType::String;
    Json value;
    std::string typeName;  // enum or class name, "" when none
};
using MapProperties = std::vector<MapProperty>;

// A problem in a file that did not stop the read. `line`/`column` (XML) or `pointer` (JSON) say where; both may be empty.
struct MapWarning {
    std::string file;
    int line = 0;
    int column = 0;
    std::string
        pointer;  // JSON pointer into the file ("/layers/2/data"), "" when the file is XML or the place is the file
    std::string message;
    std::string hint;
    std::string to_string() const;
};

struct MapPoint {
    float x = 0, y = 0;
};

enum class ShapeKind { Rectangle, Ellipse, Point, Polygon, Polyline };

// A collision shape of a tile, in tile pixels, origin top-left of the tile. Rotation is already applied to rectangles
// (a turned one becomes a Polygon) and to polygons / polylines (absolute points); an Ellipse keeps `rotation` (degrees,
// clockwise) around (x, y).
struct MapShape {
    ShapeKind kind = ShapeKind::Rectangle;
    float x = 0, y = 0, width = 0, height = 0, rotation = 0;
    std::vector<MapPoint> points;
    std::string name, type;
    MapProperties properties;
};

// ---- Tilesets -------------------------------------------------------------------------------------------------

struct MapAnimationFrame {
    int tile = 0;  // tile index inside the same tileset
    int ms = 100;
};

struct MapTile {
    int id = 0;  // index inside the tileset
    std::string type;
    float probability = 1.0f;
    std::vector<MapShape> collision;
    std::vector<MapAnimationFrame> animation;
    MapProperties properties;
    std::vector<std::string> tags;  // LDtk enum tags
    // Tilesets that are a collection of pictures (Tiled): the picture of this tile.
    std::string imagePath;
    int imageWidth = 0, imageHeight = 0;
};

struct MapTileset {
    std::string name;
    std::string className;
    std::string source;  // the .tsx/.tsj file this tileset was read from, "" when embedded in the map
    int uid = -1;        // LDtk tileset uid, -1 for Tiled
    int firstGid = 1;
    int tileWidth = 0, tileHeight = 0;
    int tileCount = 0;
    int columns = 0;
    int margin = 0, spacing = 0;
    int tileOffsetX = 0, tileOffsetY = 0;
    std::string imagePath;  // "" for a collection of pictures, or when the path was refused (see warnings)
    int imageWidth = 0, imageHeight = 0;
    std::string transparentColor;
    MapProperties properties;
    std::vector<MapTile> tiles;  // only tiles that carry something (shapes, animation, properties, picture), by id
    const MapTile* find_tile(int id) const;
};

// ---- Layers ---------------------------------------------------------------------------------------------------

struct MapObject {
    enum class Kind { Rectangle, Point, Ellipse, Polygon, Polyline, Tile, Text };
    int id = 0;
    std::string iid;  // LDtk entity instance id
    std::string name;
    std::string type;  // Tiled class/type, LDtk entity identifier
    Kind kind = Kind::Rectangle;
    // Position and size in pixels as the format gives them: Tiled: top-left, except Tile objects which are bottom-left;
    // LDtk: the entity's pivot point (px) and its size.
    float x = 0, y = 0, width = 0, height = 0;
    float pivotX = 0, pivotY = 0;  // LDtk
    float rotation = 0;            // degrees, clockwise (Tiled)
    bool visible = true;
    std::int32_t tile = 0;         // Tile objects: global tile id with the engine's flip bits, 0 = none
    std::vector<MapPoint> points;  // Polygon / Polyline, relative to (x, y)
    std::string text;              // Text objects
    std::string templatePath;      // the .tx file, when the object came from a template
    std::string color;             // LDtk smart color
    // LDtk entity picture: a rectangle of tileset `tilesetUid`.
    int tileTilesetUid = -1, tileRectX = 0, tileRectY = 0, tileRectW = 0, tileRectH = 0;
    std::vector<std::string> tags;
    MapProperties properties;
};

struct MapIntGridValue {
    int value = 0;
    std::string name;
    std::string color;
};

// One auto-layer rule of LDtk, everything LDtk gives. `pattern` is size x size values (row-major, row 0 on top):
// 0 = no condition, v > 0 = the cell holds v, v < 0 = the cell does not hold -v, kAutoRuleAnything = any non-empty value,
// -kAutoRuleAnything = empty.
constexpr int kAutoRuleAnything = 1000000;
struct MapAutoRule {
    int uid = 0;
    bool active = true;
    int size = 1;
    std::vector<int> pattern;
    // One entry per candidate tile: 1 id for a single tile, several for a stamp (tileMode "Stamp"; ids in row-major order of
    // the stamp's rectangle).
    std::vector<std::vector<int>> tileRects;
    std::string tileMode = "Single";
    double chance = 1.0;
    bool flipX = false, flipY = false;
    bool breakOnMatch = true;
    int xModulo = 1, yModulo = 1, xOffset = 0, yOffset = 0;
    int tileXOffset = 0, tileYOffset = 0;
    int tileRandomXMin = 0, tileRandomXMax = 0, tileRandomYMin = 0, tileRandomYMax = 0;
    double pivotX = 0, pivotY = 0;
    std::string checker = "None";  // None | Horizontal | Vertical
    bool hasOutOfBoundsValue = false;
    int outOfBoundsValue = 0;
    bool perlinActive = false;
    double perlinSeed = 0, perlinScale = 0.2;
    int perlinOctaves = 2;
};

struct MapAutoRuleGroup {
    int uid = 0;
    std::string name;
    bool active = true;
    bool isOptional = false;
    std::vector<MapAutoRule> rules;
};

enum class LayerKind { Tiles, IntGrid, Objects, Image };

// A layer, listed bottom to top (draw order). Tiled group layers are flattened: a child carries the group's offset,
// opacity, visibility and parallax already combined, and `groupPath` ("Group/Sub") names where it came from.
struct MapLayer {
    LayerKind kind = LayerKind::Tiles;
    int id = 0;
    std::string name;
    std::string className;
    std::string groupPath;
    bool visible = true;
    bool locked = false;
    float opacity = 1.0f;
    float offsetX = 0, offsetY = 0;  // pixels
    float parallaxX = 1, parallaxY = 1;
    std::string tint;
    MapProperties properties;

    int width = 0, height = 0;          // cells (Tiles, IntGrid)
    int cellWidth = 0, cellHeight = 0;  // pixels (LDtk layers have their own grid size)
    // Tiles, or the output LDtk's own auto rules computed for an IntGrid layer: width*height global tile ids with flip
    // bits (see the top of this file), row 0 on top; empty when the layer has no tiles.
    std::vector<std::int32_t> tiles;
    int tilesetUid = -1;  // LDtk: the tileset `tiles` come from
    // IntGrid: width*height values, 0 = empty. Empty when the file stored none (every cell is 0).
    std::vector<std::int32_t> intGrid;
    std::vector<MapIntGridValue> intGridValues;
    // LDtk auto layers: the IntGrid layer the rules read (a layer's own name for an IntGrid layer with rules), and the rule
    // groups in order. `tiles` already holds what LDtk computed from them.
    std::string autoSource;
    std::vector<MapAutoRuleGroup> ruleGroups;
    int seed = 0;  // LDtk layer instance seed (random choices of the rules)

    std::vector<MapObject> objects;  // Objects
    std::string drawOrder;           // Tiled objectgroup: "topdown" | "index"

    std::string imagePath;  // Image
    bool repeatX = false, repeatY = false;
};

struct MapEnum {
    std::string name;
    std::vector<std::string> values;
};

// ---- The map ---------------------------------------------------------------------------------------------------

struct MapModel {
    std::string file;    // the file this model was read from
    std::string format;  // "tmx" | "tmj" | "ldtk"
    std::string name;    // Tiled: the file name without extension; LDtk: the level's identifier
    std::string className;
    Orientation orientation = Orientation::Orthogonal;
    std::string renderOrder;                // Tiled "right-down", ...
    std::string staggerAxis, staggerIndex;  // Tiled staggered / hexagonal
    int hexSideLength = 0;
    bool infinite = false;
    // Size in cells and the size of one cell in pixels. An infinite Tiled map is folded to the bounding box of its
    // non-empty cells: (originCol, originRow) is the cell (in the file's own coordinates) that is cell (0, 0) here.
    int width = 0, height = 0;
    int tileWidth = 0, tileHeight = 0;
    int originCol = 0, originRow = 0;
    int pixelWidth = 0, pixelHeight = 0;  // LDtk level size in pixels
    std::string backgroundColor;
    std::vector<MapTileset> tilesets;  // sorted by firstGid, ranges never overlap
    std::vector<MapLayer> layers;      // draw order, bottom first
    std::vector<MapEnum> enums;        // LDtk
    MapProperties properties;
    // LDtk level
    std::string levelIid;
    int levelUid = -1;
    int worldX = 0, worldY = 0;
    std::vector<MapWarning> warnings;

    // The tileset that owns a global tile id (flip bits ignored), or nullptr.
    const MapTileset* tileset_of(std::int32_t tile) const;
    const MapLayer* find_layer(std::string_view name) const;
};

// ---- Reading --------------------------------------------------------------------------------------------------

struct MapReadLimits {
    int maxSide = 16384;                       // cells per side of a map or a layer
    std::uint64_t maxLayerCells = 1ull << 24;  // width * height of one layer (16 M cells, 64 MiB of tile ids)
    std::uint64_t maxTotalCells = 1ull << 26;  // all layers of a map together
    int maxTilesets = 1024;
    int maxTileCount = 1 << 24;  // tiles of one tileset
    int maxGroupDepth = 32;
    int maxPropertyDepth = 16;
    std::uint64_t maxProperties = 100000;  // per map
    std::uint64_t maxObjects = 200000;     // per map
    std::uint64_t maxPoints = 100000;      // vertices of one shape
    std::uint64_t maxTilesetCopies =
        1ull << 21;                 // LDtk: tilesets and tile entries copied into the levels, all levels together
    std::uint64_t maxFiles = 4096;  // tilesets, templates and levels one map opens
};

struct MapReadOptions {
    ImportLimits limits;  // maxFileBytes, maxDecompressedBytes, maxLayers, maxNodes
    MapReadLimits mapLimits;
    // Files the map names may be anywhere below this folder ("" = the folder of the map file).
    std::string rootDir;
    // LDtk: only these levels (identifier or iid); empty = all of them.
    std::vector<std::string> levels;
    // Reads a file as text. Default: fa::fs::read_text after a size check against limits.maxFileBytes. Tests replace it.
    std::function<Result<std::string>(std::string_view path)> readFile;
};

// By extension: .tmx .tmj .json -> one model; .ldtk -> one model per level.
Result<std::vector<MapModel>> read_map_file(std::string_view path, const MapReadOptions& options = {});
Result<MapModel> read_tiled_map(std::string_view path, const MapReadOptions& options = {});
Result<std::vector<MapModel>> read_ldtk_project(std::string_view path, const MapReadOptions& options = {});

}  // namespace fa::maps
