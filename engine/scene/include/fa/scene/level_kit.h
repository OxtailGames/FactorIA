// Fitting a modular kit to a greybox level (M113, package 4b): which piece goes where when the walls, corners, doorways and
// floors the brushes make are rebuilt from a kit's pieces, and what does not fit. Pure and deterministic like level_roles.h: no
// World, no files, no clock, no random numbers; lists in a fixed order, work counts capped.
//
// THE KIT. A list of KitPiece: the prefab's measured box in ROOT space (piece_bounds_local) and its kind. The kind comes from the
// prefab's LevelPiece tags (wall, floor, corner, door, window, stair; "inner"/"outer" in a corner's tag restricts it to that kind
// of corner), else from the SHAPE of the box (kindSource "shape": thin and tall = wall, flat = floor), else it is `Other` and is
// not used. The result says which source each kind came from. No new kit file format: a kit is a folder of prefabs.
//
// THE CONVENTIONS (the pieces are authored upright, y up, like level_assemble.h's 3D pieces; the transform of a placement is
// T * R * S with R = Mat4::rotate_y_deg(yaw), so a point p of the prefab goes to position + R(scale * p)):
//  - A WALL piece runs along its longer horizontal axis (x, or z: then it is turned 90 degrees more). Its FRONT, the face that
//    looks into the room, is the +z face of an x-long piece (the -x face of a z-long one) and sits on the wall's surface plane;
//    the thickness goes behind it into the brush. Its bottom stands on the lowest point of the span.
//  - A span is placed with yaw = atan2(-along.z, along.x): a multiple of 90 degrees for walls on the grid, any angle otherwise
//    (yaw is rounded to 0.01 degree and the result says `turned` when it is not a multiple of 90).
//  - A CORNER piece is placed in the frame of the wall A that ENDS at the corner (the one whose right end, seen from the front, is the
//    corner; B is the wall that starts there). It covers `size.x` of A and `size.z` of B, so those wall runs get that much shorter.
//    The convention depends on the corner's kind. INNER (a corner of a room, the default case): the piece stands on the room side,
//    its back face (min z) on the plane of A's surface and its right face (max x) on the plane of B's surface, so its (max x, min z)
//    corner is on the level's corner. OUTER (a pillar, the outside of a block; needs `exterior`): the piece stands in the solid, its
//    front-right corner (max x, max z) on the level's corner. A corner that is not at the end of both spans (a T junction) is a
//    finding.
//  - A DOOR or WINDOW piece fills an opening of a wall: its width (along the wall) and height must match the opening within
//    `tolerance`; it is centred on the opening, its bottom at the opening's bottom and its front on the wall plane. The wall above
//    and below an opening is not filled (a note says so).
//  - A FLOOR piece is a tile: the footprint (size.x by size.z) is repeated on a grid from the region's lowest corner, its top face
//    on the floor, yaw 0. Only rectangular, level floor regions are tiled.
//
// THE FIT. Walls: a run of wall between the joints (the span's ends less the corners' arms, openings left out) is covered by the
// combination of the kit's wall pieces (of the right height) whose lengths add up closest to the run (fewest pieces, then the
// shorter total on a tie); an exact sum within `tolerance` fits, anything else is a finding with the gap, the closest piece and the
// fix. With `scale` the pieces of a run are stretched along their length to close an error up to `tolerance` exactly (without it
// they are placed back to back from the left end and the error stays as a gap or an overlap). A wall that is the wrong height, a
// door or window with no piece of its size, a corner without a piece, a floor that the tile does not divide: every one is a
// finding, never a silent skip.
#pragma once

#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/level_doc.h"
#include "fa/scene/level_roles.h"

namespace fa {

inline constexpr std::size_t kLevelKitMaxPieces = 256;        // pieces of the kit
inline constexpr std::size_t kLevelKitMaxPlacements = 20000;  // placements of one fit (an error above it)
inline constexpr std::size_t kLevelKitMaxFindings = 5000;     // findings kept (the count always covers everything)
inline constexpr float kLevelKitDefaultTolerance = 0.05f;     // metres

enum class KitPieceKind : std::int32_t { Wall, Floor, Corner, Door, Window, Stair, Other };
const char* kit_piece_kind_name(KitPieceKind kind);  // "wall", "floor", "corner", "door", "window", "stair", "other"
std::vector<std::string> kit_piece_kind_names();

// The kind a set of LevelPiece tags says (case-insensitive, whole words split at - _ space and /: "wall", "wall_2m", "Door-Frame"),
// or nullopt when no tag names one. `inner` / `outer` report an "inner" or "outer" word of a corner tag.
struct KitTagKind {
    KitPieceKind kind = KitPieceKind::Other;
    bool inner = false, outer = false;
};
bool kit_kind_from_tags(const std::vector<std::string>& tags, KitTagKind& out);
// The kind a box suggests: thin and tall = Wall, flat = Floor, else Other.
KitPieceKind kit_kind_from_shape(Vec3 bmin, Vec3 bmax);

struct KitPiece {
    std::string name;  // what the placements call it: the prefab path
    KitPieceKind kind = KitPieceKind::Other;
    std::string kindSource;  // "tag" or "shape"
    Vec3 bmin{}, bmax{};     // root space
    std::vector<std::string> tags;
    bool inner = false, outer = false;  // corner pieces: only for that kind of corner (both false = either)
    Vec3 size() const { return {bmax.x - bmin.x, bmax.y - bmin.y, bmax.z - bmin.z}; }
};

// Builds a KitPiece from a measured box and the prefab's tags.
KitPiece make_kit_piece(const std::string& name, Vec3 bmin, Vec3 bmax, const std::vector<std::string>& tags);

struct LevelKitOptions {
    float tolerance = kLevelKitDefaultTolerance;  // metres, 0..1: the error a fit may have
    bool scale = false;     // stretch a run's pieces along their length to close an error up to tolerance
    bool exterior = false;  // also fit spans that do not stand on a floor or that face the ground outside
};

// One piece to instantiate: `prefab` is KitPiece::name.
struct KitPlacement {
    std::size_t piece = 0;  // index into the kit given
    std::string prefab;
    std::string role;  // "wall", "corner", "door", "window", "floor"
    Vec3 position{};   // the root's position: where the prefab's origin goes
    double yaw = 0;    // degrees about y, [0, 360), rounded to 0.01
    Vec3 scale{1, 1, 1};
    bool turned = false;               // the yaw is not a multiple of 90 degrees
    std::vector<std::string> brushes;  // ids of the brushes the surface came from, in document order
    int span = -1;                     // index into LevelRoles::spans (walls, corners, openings)
    int region = -1;                   // index into LevelRoles::regions (floors)
};

// A place that does not fit.
struct KitFinding {
    std::string
        kind;  // wall_gap, wall_height, no_wall_piece, corner_missing, corner_position, opening_unfit, floor_gap, floor_shape, floor_missing
    std::string where;  // "wall span 2 (brush wall1), 1.5 m to 4 m along the wall"
    std::string message;
    std::string hint;   // how to fix it: adjust the brush, add a piece of size X
    Vec3 from{}, to{};  // the gap in the level, ground plan (a point when it has no extent)
    double needWidth = 0,
           needHeight = 0;  // metres that were needed (length or width; height 0 when it does not matter)
    std::string closest;    // the closest piece, empty when the kit has none of the kind
    double misses = 0;      // by how much the best fit misses, metres (positive: too short, a gap)
    std::vector<std::string> brushes;
    int span = -1, region = -1;
};

struct LevelKitResult {
    std::vector<KitPlacement> placements;  // fixed order: walls and openings by span, corners, floors by region
    std::vector<KitFinding> findings;      // at most kLevelKitMaxFindings
    std::size_t findingCount = 0;
    std::vector<std::string> notes;  // what the fit could not do or skipped (never an error)
    std::size_t wallRuns = 0, wallRunsFit = 0, spansSkipped = 0;
};

// Fits the kit. Errors (a teaching sentence): options out of range, no wall piece in the kit, more than kLevelKitMaxPieces pieces,
// more than kLevelKitMaxPlacements placements.
Result<LevelKitResult> level_kit_fit(const LevelDoc& doc, const LevelRoles& roles, const std::vector<KitPiece>& kit,
                                     const LevelKitOptions& options = {});

}  // namespace fa
