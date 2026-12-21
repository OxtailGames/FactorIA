// Checking a level (M113, package 4c; `level.check`, docs/modeling/MODELING_LEVELS.md, "Checking a level"): what a greybox
// level gets wrong before anyone plays it, found by measuring the folded solid. Pure and deterministic (no World, no file, no clock,
// no random numbers; lists in a fixed order), sizes checked before anything is allocated. Each finding says WHERE (a position, bounds,
// the brushes nearest to it), WHAT and HOW TO FIX.
//
// ---- the three groups ----
// leaks     The level is folded (level_role_fold), cut into voxels of `voxelSize` metres and the air is measured: the distance from
//           each air voxel to the nearest solid one (the exact Euclidean distance). A voxel is WIDE when a sphere as wide as the
//           character's radius fits around it; wide voxels that touch are one PIECE of space a body can move through. A piece that
//           touches the border of the grid is the OUTSIDE. A ROOM is another piece with a wide voxel that has a floor below it and
//           a ceiling above it somewhere in its column (a roofed space), or the piece that holds the start. A room LEAKS when air
//           that is too narrow for the body (a crack, a gap between two brushes, a hole smaller than a doorway) joins it to the
//           outside; the leak is found along the WIDEST way out, and its width is the narrowest voxel on that way. A gap a body
//           fits through (a doorway, a window the size of one) joins the room's piece with the outside's: it is the level's own
//           entrance and it is not reported, EXCEPT that the start (the argument, else the first brush tagged spawn or start) in
//           the open air or in a room joined to the outside is a warning ("the start reaches the outside"). Whether a gap passes
//           does not depend on how thick the wall is: it is about 2 x radius + voxelSize wide (a gap between 2 x radius and that
//           depends on where it falls in the grid). Rules and limits to keep in mind: only the widest leak of each room is
//           reported (fix it and run again); a room that has an opening to the outside is one piece with the outside, so a crack
//           in it is not found (close the doorway with a door brush, or check the room with the doorway closed); a gap narrower
//           than `voxelSize` is below the sampling: neither this group nor the slivers one (which sees from `minThickness`) finds a
//           gap between the two, so pass a `voxelSize` no larger than the crack to look for (the grid limits above cap how small);
//           a room needs a floor brush under it to count as roofed.
// slivers   On the folded surface: triangles of no area (kind degenerateFace), solid thinner than `minThickness` between two opposite
//           faces (thinWall: a 1 cm wall), air thinner than `minThickness` between two opposite faces (thinGap: a crack where two
//           walls almost touch). Brush pairs are reported once, with the number of faces, the thinnest value and the bounds.
// reach     From `start` (the argument; else the centre of a brush tagged "spawn" or "start"; else the largest piece of floor that a
//           capsule fits on at the lowest height: a roof is never the default start of the room under it) the walkable floor is flooded: a STANDING PLACE is the top of a solid column whose normal is within the
//           slope limit, with `height` of headroom, and with the floor around it (within `radius`) at most a step apart, with no wall
//           in the way. A place links to the next column when the step up is at most `stepHeight` (any step down), or by a jump: up to
//           `jumpHeight` higher across a gap of at most `reach` metres (between the capsules), over nothing taller than the jump. Floor
//           that fits a capsule but is not reached is an `unreachable` region (roofs and the tops of walls that are wide enough are floor
//           too: read past them). A place the character cannot use but a body half as wide and 60 % as
//           tall can walk through is a `tooTight` finding at the passage that blocks it (a doorway lower than `height`, a
//           corridor narrower than twice `radius`), with the measure and by how much to change it.
//
// The numbers are in the level's frame (the LevelGeometry entity's Transform is applied afterwards). A float in a finding can differ
// in the last digit between machines: callers round it and never compare it exactly.
#pragma once

#include <cstddef>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/level_doc.h"

namespace fa {

// Limits (a deterministic work count, never a clock; each is far above a normal level).
inline constexpr std::size_t kLevelCheckMaxColumns = std::size_t(1) << 20;  // columns of the grid (XZ)
inline constexpr std::size_t kLevelCheckMaxVoxels = std::size_t(1) << 22;  // voxels of the grid, when leaks are checked
inline constexpr std::size_t kLevelCheckMaxHits = std::size_t(8)
                                                  << 20;  // crossings of columns with the surface (12 bytes each)
inline constexpr std::size_t kLevelCheckMaxSearchOps = std::size_t(300) << 20;  // neighbour tests of the jump search
inline constexpr std::size_t kLevelCheckMaxTriangleRefs = std::size_t(8)
                                                          << 20;  // (triangle, cell) pairs of the thickness grid
inline constexpr std::size_t kLevelCheckMaxFindings = 5000;
inline constexpr double kLevelCheckMinRegionArea = 1.0;  // m2: a smaller unreachable region is not reported
inline constexpr const char* kLevelSpawnTag = "spawn";   // a brush with this tag (or "start") gives the start point
inline constexpr const char* kLevelStartTag = "start";

enum class LevelCheckKind : std::int32_t {
    Leak,
    DegenerateFace,
    ThinWall,
    ThinGap,
    Unreachable,
    TooTight,
    StartNotOnFloor,
    Skipped
};
const char* level_check_kind_name(
    LevelCheckKind
        kind);  // "leak", "degenerateFace", "thinWall", "thinGap", "unreachable", "tooTight", "startNotOnFloor", "skipped"
std::vector<std::string> level_check_kind_names();
// The groups `level.check` runs, by the names of its `kinds` argument: "leaks", "slivers", "reach".
std::vector<std::string> level_check_group_names();

struct LevelCheckOptions {
    float height = kLevelDefaultCharacterHeight;          // 0.01..100
    float radius = kLevelDefaultCharacterRadius;          // 0.01..50
    float stepHeight = kLevelDefaultCharacterStepHeight;  // 0.01..50
    float slopeLimit = kLevelDefaultCharacterSlopeLimit;  // degrees, 0.1..89
    float jumpHeight = 1.2f;                              // 0..20
    float reach = 4.0f;                                   // 0..100
    float voxelSize = 0;         // 0 = radius / 2 (raised when the grid would be too big); else 0.01..4
    float minThickness = 0.05f;  // slivers: 0.001..0.5 metres
    std::optional<Vec3> start;   // level space; empty = the spawn brush, then the largest floor at the lowest height
    bool leaks = true, slivers = true, reach_ = true;  // the groups to run
};

struct LevelFinding {
    LevelCheckKind kind = LevelCheckKind::Leak;
    std::string severity;              // "error" (fix it), "warning" (probably wrong), "info" (worth knowing)
    std::string message;               // what is wrong and where
    std::string hint;                  // how to fix it
    std::vector<std::string> brushes;  // ids of the brushes at or nearest to it (at most 3, nearest first)
    Vec3 bmin{}, bmax{};               // bounds of what the finding is about
    Vec3 position{};                   // the spot to look at
    double measure = 0;     // the number the message names: a width, a thickness, a headroom, an area (square metres)
    std::size_t count = 0;  // faces, cells or triangles it covers
};

struct LevelCheckReport {
    std::vector<LevelFinding>
        findings;         // errors, then warnings, then info; inside each group by kind then in the order found
    float voxelSize = 0;  // the one used (the argument, or what the size rules chose)
    std::size_t columns = 0, voxels = 0, triangles = 0;
    std::size_t standingPlaces = 0,
                reachablePlaces = 0;  // reach: places a capsule fits on, and the ones reached from `start`
    std::optional<Vec3> start;        // the start the reach pass used (level space)
    std::size_t errors = 0, warnings = 0, infos = 0;
    bool ok() const { return errors == 0; }
};

// Checks the level. Errors (not findings): an option out of its range, a level that does not fold (level_fold's, naming the brush), a
// grid that cannot be made small enough (the message says which size to use). Everything else, an empty level included, is a finding or
// a report with none.
Result<LevelCheckReport> level_check(const LevelDoc& doc, const LevelCheckOptions& options = {});

}  // namespace fa
