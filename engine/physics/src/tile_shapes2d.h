// Per-tile collision shapes of a Tilemap (Tilemap.tileShapes, M102), cut into the convex pieces Box2D can hold.
#pragma once

#include <span>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"

namespace fa::detail {

// Box2D polygons hold at most 8 vertices; a piece never has more.
constexpr int kMaxPiecePoints = 8;
// Pieces one Tilemap collider may hold (every listed tile's pieces counted once) and shapes it may create in all: a map of
// a million shaped cells must not make a hundred million Box2D shapes. Both are work counts, never time.
constexpr std::size_t kMaxShapedPieces = 65536;
constexpr std::size_t kMaxTileColliderShapes = 100000;

// One tile that collides with shapes instead of its whole cell: convex pieces (3..8 points) in tile pixels, origin at the
// top-left corner of the tile, +y down, as written in tileShapes.
struct ShapedTile {
    int tile = 0;  // plain tileset index
    std::vector<std::vector<Vec2>> pieces;
};

// Cuts a simple polygon into convex pieces of at most kMaxPiecePoints points (a convex polygon with up to 8 points stays
// one piece; a concave or longer one is split by ear clipping and the triangles are merged again as far as they stay
// convex). A polygon with no area, one that doubles back on itself or whose edges cross or touch is refused: returns false
// and `why` says what is wrong. Never returns a non-convex or degenerate piece.
bool convex_pieces(std::span<const Vec2> polygon, std::vector<std::vector<Vec2>>& out, std::string& why);

// Parses `tileShapes` (parse_tile_shapes) and cuts every shape into convex pieces, sorted by tile. One line is added to
// `notes` for everything that is left out (an invalid tileShapes as a whole, a polygon that cannot be a collider, the
// kMaxShapedPieces cap). `tileSize` is the Tilemap's.
std::vector<ShapedTile> make_shaped_tiles(const Json& tileShapes, Vec2 tileSize, std::vector<std::string>& notes);

// The entry of `tile` (a plain index, flags removed) in a list sorted by tile, or null.
const ShapedTile* find_shaped_tile(const std::vector<ShapedTile>& list, int tile);

}  // namespace fa::detail
