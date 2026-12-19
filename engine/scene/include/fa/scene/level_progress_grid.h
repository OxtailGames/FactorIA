// Checking a level made of tiles (M103.3c): the cells of a Tilemap (what blocks movement, the progress marks of its `logic` layer)
// are read back into the ProgressGraph that prove_progression() searches, so a level drawn by hand (or edited after
// level.generate_progression made it) is proved the way a generated one is. PURE: nothing here touches a World or a command;
// `level.check_progression` (tools/authoring) feeds it and turns the answer into JSON.
//
// WHAT A CELL MEANS (ProgressMarks, level_progress.h). A cell that holds the mark of a start, goal, key or ability is an item or a
// place; a cell that holds the mark of a key's door or of an ability's gate is a GATE. Everything else is floor (walkable) unless the
// tile blocks movement (`blocked`: a wall).
//
// ROOMS. The walkable cells (not blocked, not a gate cell) split into 4-connected regions: a region is a ROOM. Only the rooms that
// matter are kept: the ones that hold the start, the goal or an item, or touch a gate (a walled-off pocket with nothing in it is left
// out and a note says how many). Rooms are numbered by their first cell in row-major order.
//
// EDGES. A run of 4-connected gate cells with the same mark is ONE gate. The rooms next to it are its sides:
//   two sides   an edge between them, locked with the key of that door (lock {key}) or with the ability of that gate (lock {ability}).
//               An ability gate means "passable once the ability is held": the tiles carry no ledge height or gap width, so a ledge
//               or gap cannot be read back; the lock names the ability, whatever that ability does (the abilities handed to the proof
//               get opensLocks for it).
//   one side    a problem "gate_one_side": the cells on both sides of the gate are joined by a path that does not cross it (a corridor
//               wider than the mark: the lock is bypassable) or nothing lies behind it. The gate changes nothing.
//   no side     a problem "gate_no_side": surrounded by walls.
//   3 or more   a problem "gate_many_sides": treated as a door between EVERY pair of its sides (a door that joins three corridors).
// Two rooms joined by walkable cells that no gate crosses are ONE room, so a lock in a corridor wider than its mark opens nothing: the
// level is checked as if it had no such door, and `unneeded_items` of the proof finds the key that is no longer needed.
//
// WHAT IT CANNOT SEE. Ledge heights and gap widths are not in the tiles, one-way drops are not marked (every edge is two-way), and
// a gate on a solid tile counts as a gate whatever the tile is.
//
// CAPS. kMaxProgressRooms, kMaxProgressEdges and kMaxProgressItems apply: a level over one is an Error that says how many it has and
// how to reduce them. The scan is row-major and uses no unordered container: the same grid gives the same graph on every platform.
#pragma once

#include <cstdint>
#include <span>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/scene/level_progress.h"

namespace fa::levelgen {

// ---- the arguments both commands share (pure; the messages carry the JSON pointer and a hint) ----

// `movement` of level.generate_progression and level.check_progression: {tileSize, gravity, runSpeed, jumpSpeed, airJumps,
// dashDistance}; null = the defaults. An unknown field or a value of the wrong type is an Error whose message starts with its
// pointer ("'/movement/tileSize' must be a number, got ..."); the ranges are validate_movement's.
Result<MovementModel> parse_movement_json(const Json& movement, const std::string& pointer = "/movement");

// `abilities`: an array of {name, addAirJumps?, dashDistance?, jumpSpeed?, opensLocks?}; null = none. The same pointers.
// (validate_abilities checks the values.)
Result<std::vector<ProgressAbility>> parse_abilities_json(const Json& abilities,
                                                          const std::string& pointer = "/abilities");

// ---- the grid ----

// The cells of a level, row-major, row 0 on top, width * height entries each.
struct ProgressGrid {
    int width = 0;
    int height = 0;
    std::vector<std::uint8_t> blocked;  // 1 = the cell blocks movement (a wall)
    std::vector<std::int32_t> logic;    // the logic layer: 0 = nothing, 1..65535 a mark
};

struct ExtractOptions {
    bool consumableKeys = false;  // every key of the level is used up by the door it opens
};

// Something wrong or doubtful in the level itself, found while reading the tiles. `kind`: "gate_one_side", "gate_no_side",
// "gate_many_sides", "unknown_mark", "goal_not_behind_a_gate" (the start and goal are in one area). `cells` are the cells it is about (at most kMaxProblemCells; `cellCount` is the full count).
constexpr int kMaxProblemCells = 12;
struct GridProblem {
    std::string kind;
    std::string message;
    std::string hint;
    std::vector<ProgressCell> cells;
    int cellCount = 0;
};

struct ExtractedProgression {
    ProgressGraph graph;
    std::vector<ProgressAbility> abilities;  // the abilities given, with opensLocks set on those a gate is locked with
    std::vector<ProgressCell> roomCell;      // per room: its first cell (row-major)
    std::vector<int> roomCells;              // per room: how many cells it has
    std::vector<std::vector<ProgressCell>> edgeCells;  // per edge: the cells of its gate
    std::vector<int> edgeValue;                        // per edge: the logic value of its gate
    std::vector<ProgressCell> itemCells;               // per graph item: its cell
    std::vector<int> itemValue;                        // per graph item: its logic value
    ProgressCell startCell;                            // the first start cell
    ProgressCell goalCell;
    std::vector<GridProblem> problems;
    std::vector<std::string> notes;
};

// Reads the grid and the marks into a graph. An Error (message with the cell as (column,row), and a hint) for: a grid whose arrays
// do not match its size, an item, start or goal on a blocked tile, no start or no goal, a start or goal in two different rooms, and a
// level over a cap. `abilities` are the names `marks` was parsed against.
Result<ExtractedProgression> extract_progress_graph(const ProgressGrid& grid, const ProgressMarks& marks,
                                                    std::span<const ProgressAbility> abilities,
                                                    const ExtractOptions& options = {});

// ---- the proof as JSON ----

// {solvable, exhaustive, statesExplored, route, criticalPath, pickups, backtracking, optionalRooms, optionalAreas, optionalItems,
// unreachable, traps, problems, notProven?}: the `proof` of level.generate_progression and of level.check_progression.
// prove_progression / unneeded_items on the extracted graph. A level whose start and goal are in the same area (the problem
// "goal_not_behind_a_gate") has no graph to search: it is solvable with no door, and every item is unneeded.
Result<ProgressReport> prove_extracted(const ExtractedProgression& ex, const MovementModel& model,
                                       const ProveOptions& options = {});
Result<std::vector<int>> unneeded_extracted(const ExtractedProgression& ex, const MovementModel& model,
                                            const ProveOptions& options = {});

Json progress_report_to_json(const ProgressReport& report);

}  // namespace fa::levelgen
