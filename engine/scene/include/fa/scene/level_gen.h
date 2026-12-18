// Classic level generators: rooms joined by corridors (binary space partition), caves (cellular automaton), a drunkard's walk
// and a perfect maze. PURE algorithms: nothing here touches a World or a command; `tilemap.generate` (fa_runtime) feeds them a
// size and a seed and turns the LevelLayout into tiles, and a key-and-lock layout can take the rooms and their links.
//
// THE RESULT. A LevelLayout is a grid of LevelCell (row-major, x to the right, y down, row 0 = top: the layout of the rows
// `tilemap.generate` returns) plus what a caller needs to place things: the rooms (or regions), the doors, the links between
// rooms (the room graph) and the dead ends. Guarantees for EVERY method, and the tests check them:
//   * the outermost ring of cells is Wall;
//   * all walkable cells (anything that is not Wall) form ONE region connected through 4-neighbours;
//   * deadEnds lists, in row-major order, the walkable cells that have exactly one walkable 4-neighbour;
//   * every Door cell is listed in `doors`, stands next to a Floor cell of the room it names and is walkable.
//
// DETERMINISM. The layout depends only on (options, width, height, seed), on every platform and standard library: the numbers come
// from fa::Rng (PCG32) seeded with `seed`, every decision is an integer one (fractions are turned into thousandths or millionths
// before they are compared, no <random> distributions, no float arithmetic that picks a branch) and every container that decides
// an order is a vector or an ordered one. A caller that retries (a failed constraint) seeds the next try with
// wfc::derive_attempt_seed(seed, attempt). Floats in `progress()` are for display only.
//
// STEPPING. LevelGenerator does the work in small deterministic units (a cell, a room, a step of a walker...), so step(work)
// can be called every frame for a preview: layout() shows the cells as they are now. The sequence of units never depends on the
// budget, so stepping in chunks of any size ends in the same layout as generate_level(). The work count is deterministic (no
// clock); step() may overshoot its budget by one unit (at most one room or one corridor).
#pragma once

#include <cstdint>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/types.h"

namespace fa::levelgen {

constexpr int kMinLevelSide = 5;     // smallest width and height: a border and a 3x3 inside
constexpr int kMaxLevelSide = 2048;  // the same side limit as tilemap.generate (wfc::kMaxOutputSide)
constexpr std::uint64_t kMaxLevelCells =
    4194304;  // width * height (2048 x 2048), checked in 64 bits before anything is allocated

enum class LevelMethod : std::uint8_t {
    Rooms,  // binary space partition: rooms in the leaves, corridors between them
    Caves,  // cellular automaton on random noise
    Walk,   // drunkard's walk with several walkers
    Maze,   // perfect maze on a lattice
};

// "rooms", "caves", "walk", "maze".
const char* level_method_name(LevelMethod method);
// The method of a name, or an error that lists the names with a "did you mean".
Result<LevelMethod> parse_level_method(const std::string& name);

enum class LevelCell : std::uint8_t {
    Wall,      // solid
    Floor,     // the inside of a room, a cave, a walked tunnel or a maze
    Corridor,  // a corridor cell of the rooms method (outside every room)
    Door,      // a corridor cell where a corridor enters a room (only with RoomsOptions::doors)
};
inline bool is_walkable(LevelCell c) { return c != LevelCell::Wall; }

struct LevelPoint {
    int x = 0;
    int y = 0;
    friend bool operator==(LevelPoint a, LevelPoint b) { return a.x == b.x && a.y == b.y; }
};

// A room. Rooms method: the rectangle. Caves: the bounding box of a region (largest region first, ids by size then first cell) and
// the number of cells it had before the regions were joined. Walk: a room drop (WalkOptions::roomChance), none by default.
// Maze: none.
struct LevelRoom {
    int id = 0;  // index in LevelLayout::rooms
    int x = 0;   // top-left cell of the bounding box
    int y = 0;
    int w = 0;
    int h = 0;
    int cells = 0;  // walkable cells of the room (w * h for a rectangle)
};

// A door: a walkable cell (LevelCell::Door) where a corridor enters room `roomA`; `roomB` is -1 for a door to a corridor.
struct LevelDoor {
    int x = 0;
    int y = 0;
    int roomA = -1;
    int roomB = -1;
};

// Two rooms joined by a corridor (rooms method). The links form a spanning tree of the rooms; `loop` marks the extra ones.
struct LevelLink {
    int roomA = 0;
    int roomB = 0;
    bool loop = false;
};

struct LevelLayout {
    int width = 0;
    int height = 0;
    std::vector<LevelCell> cells;  // width * height, row-major
    std::vector<LevelRoom> rooms;
    std::vector<LevelDoor> doors;
    std::vector<LevelLink> links;
    std::vector<LevelPoint> deadEnds;

    LevelCell at(int x, int y) const { return cells[std::size_t(y) * std::size_t(width) + std::size_t(x)]; }
};

// ---- options (each method reads only its own struct) ----

struct RoomsOptions {
    int minRoomSize = 4;   // 2..64: smallest side of a room, in cells
    int maxRoomSize = 10;  // minRoomSize..128: largest side of a room
    int padding =
        1;  // 1..8: wall cells kept between a room and the edge of its partition (rooms are at least 2 * padding apart)
    int corridorWidth = 1;  // 1..3
    double loops =
        0.0;  // 0..1: per-partition chance of an extra link beyond the spanning tree (up to 4 tries per partition, so it is
              // not an exact fraction of rooms - 1, and 1 does not link every pair of neighbouring rooms)
    bool doors = false;  // turn the corridor cell where a corridor enters a room into a Door
};

enum class CaveConnect : std::uint8_t {
    Join,     // carve a shortest tunnel from every region to the ones already joined
    Largest,  // keep only the largest region
};
const char* cave_connect_name(CaveConnect c);
Result<CaveConnect> parse_cave_connect(const std::string& name);

struct CavesOptions {
    double fill = 0.45;  // 0..1: fraction of the inside that starts as Wall
    int steps = 4;       // 0..20: smoothing passes
    int birth =
        5;  // 0..8: a Floor cell becomes Wall when at least this many of its 8 neighbours are Wall (the border counts)
    int survive = 4;     // 0..8: a Wall cell stays Wall when at least this many of its 8 neighbours are Wall
    int minRegion = 16;  // 0..cells: regions with fewer cells are filled with Wall (the largest region is always kept)
    CaveConnect connect = CaveConnect::Join;
};

struct WalkOptions {
    int walkers = 3;  // 1..64: walkers take turns, one step each; each starts on a random cell that is already floor
    double coverage = 0.4;     // 0.01..0.9: stop when this fraction of the inside is floor
    double turnChance = 0.25;  // 0..1: chance per step to pick a new random direction
    std::int64_t maxSteps =
        0;  // 0 = 20 x the cells inside, else 1..: the walk ends after this many steps even below `coverage`
    double roomChance = 0.0;  // 0..1: chance per step to drop a room (a filled rectangle) where the walker stands
    int roomMin = 3;          // 2..15: smallest side of a dropped room
    int roomMax = 5;          // roomMin..15
};

enum class MazeAlgorithm : std::uint8_t {
    Backtracker,  // recursive backtracker: long winding corridors
    GrowingTree,  // growing tree, newest cell half of the time, a random cell otherwise: shorter, branchier
};
const char* maze_algorithm_name(MazeAlgorithm a);
Result<MazeAlgorithm> parse_maze_algorithm(const std::string& name);

struct MazeOptions {
    MazeAlgorithm algorithm = MazeAlgorithm::Backtracker;
    int corridorWidth = 1;  // 1..3: cells per lattice cell side
    int wallWidth =
        1;  // 1..3: thickness of the walls between lattice cells and of the border (when the size is not a multiple of
            // corridorWidth + wallWidth the right and bottom walls are thicker by the remainder)
    double braid = 0.0;  // 0..1: chance that a dead end is opened into a loop (1 = no dead end is left)
};

struct LevelOptions {
    LevelMethod method = LevelMethod::Rooms;
    RoomsOptions rooms;
    CavesOptions caves;
    WalkOptions walk;
    MazeOptions maze;
};

// Checks the size (kMinLevelSide..kMaxLevelSide, kMaxLevelCells, before anything is allocated) and the options of
// `options.method`. The error names the field, the range and what to do.
Result<void> validate_level_options(const LevelOptions& options, int width, int height);

class LevelGenerator {
public:
    ~LevelGenerator();
    LevelGenerator(const LevelGenerator&) = delete;
    LevelGenerator& operator=(const LevelGenerator&) = delete;

    // validate_level_options(), then the first cells of the run.
    static Result<std::unique_ptr<LevelGenerator>> create(const LevelOptions& options, int width, int height,
                                                          std::uint64_t seed);

    // Does about `work` units of work (a cell, a path cell, a walker step...; at least one unit per call when not done) and returns
    // true when the layout is finished. May overshoot by one unit.
    bool step(std::int64_t work);
    bool done() const;
    // The cells now. Before done() the doors, links, dead ends and (for some methods) rooms are incomplete: only the cells are a preview.
    const LevelLayout& layout() const;
    // 0..1, never goes down, 1 only when done. Display only.
    double progress() const;
    // Units of work done so far: deterministic.
    std::int64_t work() const;

private:
    struct Impl;
    explicit LevelGenerator(std::unique_ptr<Impl> impl);
    std::unique_ptr<Impl> impl_;
};

// create() and step() to the end.
Result<LevelLayout> generate_level(const LevelOptions& options, int width, int height, std::uint64_t seed);

// FNV-1a of width, height and the cells: a short value to compare layouts (golden tests, "same seed, same level").
std::uint64_t level_hash(const LevelLayout& layout);

}  // namespace fa::levelgen
