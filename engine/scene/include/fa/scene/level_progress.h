// Keys, locks and abilities: the graph of a level whose doors need keys or abilities, a PROOF that it can be finished, and a
// generator that lays such a level out as rooms. PURE: nothing here touches a World or a command; `level.generate_progression`
// and `level.check_progression` (M103.3b) feed it and turn the answer into a level or a message.
//
// THE GRAPH (ProgressGraph). Rooms, edges between rooms (doors, ledges, gaps, drops), items (a key or an ability, lying in a
// room) and two rooms: start and goal. An edge can be one-way (a drop), locked (by a key or by an ability named like the lock)
// and can need movement: a ledge to climb (needJumpHeight, in cells) or a gap to cross (needGap, in cells). The graph can be
// built by hand (a hand-made scene turned into a graph) or by generate_progression().
//
// THE GAME'S OWN NUMBERS. The engine has no jump or dash component: a game keeps them in scripts. So the proof takes a
// MovementModel (tile size, gravity, run speed, jump speed, air jumps, dash distance, in the units of the game) and turns it
// into MovementReach: the highest ledge and the widest gap, in whole cells. An ability (ProgressAbility) may change the model
// (one more air jump, a dash, a stronger jump) or open the edges locked with its name (bombs). Every decision uses whole cells:
// floats are rounded to 1e-6 before the floor, so arm64 and x86 agree.
//
// THE PROOF (prove_progression). An exhaustive, deterministic search over the states a player can be in: (room, items picked up,
// consumable keys spent). Items are picked up on entering a room (the start room's too). A state is a SOFTLOCK when the goal can
// no longer be reached from it. The search answers:
//   solvable   : some route reaches the goal.
//   route      : the shortest such route in room-to-room traversals (every room it enters, with the ones it comes back to).
//   criticalPath: the distinct rooms of that route in order of first visit: the rooms a player MUST cross, including the side
//                rooms it has to visit to fetch a key or ability. (It is the shortest complete route, so when two keys could
//                open the same door it names the nearer one.)
//   pickups    : the items the route picks up, in order.
//   backtracking: the traversals of the route that enter a room the route already visited (route.size() - criticalPath.size()):
//                0 when the level is a straight line, 2 for a side room fetched and returned from.
//   optionalRooms / optionalAreas / optionalItems: rooms some player can visit that the route does not need (connected groups
//                of them), and the items lying there. They are filled only when the search ended (exhaustive) AND found a
//                route; otherwise they are empty (a partial list would look like a proof).
//   unreachable: rooms no player can ever enter. Reaching the goal ends the level, so a room that can only be entered
//                through the goal room is unreachable. Filled only when the search ended (exhaustive).
//   traps      : the points of no return. A player who takes edge E from room P into room Q, holding items H and having spent
//                the doors S, can never reach the goal again (a one-way drop into a dead end, or a consumable key spent on a
//                door that was not the one the goal needs). Each trap says where it starts, which rooms it traps and how to fix it.
//   problems   : a teaching message for everything that is wrong (blocked doors with the reason, traps, unreachable rooms).
// Keys: a key opens every door locked with its id, forever (a CONSUMABLE key opens one door and is used up; several consumable
// keys of one id are interchangeable). A one-way edge only lets a player go from roomA to roomB.
//
// CAPS. Rooms, edges, items, abilities and doors that need a consumable key are bounded (kMax* below) and checked before
// anything is allocated. The search stops after ProveOptions::maxStates states (a work count, never a clock): the report then
// says exhaustive = false and `notProven` carries the JSON pointer of the cap ("/maxStates"; the not_proven problem says whether
// the states or the transitions, 8 x maxStates, ran out first); `traps` and `unreachable` are
// NOT proven then, and `solvable` is true only when a route was found before the cap. A cap hit is never reported as a proof.
//
// THE GENERATOR (generate_progression). Makes a rooms layout (fa::levelgen), builds the graph from the CELLS of the layout
// (layout_room_graph: a corridor can touch a third room or another corridor, so the `links` list is not the real connectivity),
// puts the start and the goal far apart, locks edges of the main path with keys and abilities, puts each item in a room the player
// can reach before the lock it opens, proves the result and tries the next derived seed until it is solvable and trap free.
// Everything is deterministic: only fa::Rng seeded from `seed`, integer decisions.
//
// PROGRESS MARKS (ProgressMarks, place_progress_marks). A level made of tiles says where its start, goal, keys, locks and
// abilities are with integers in the Tilemap's `logic` layer (0 = nothing). ProgressMarks is the scheme that maps those integers to
// roles; generate_progression's command writes it, and the check of a hand-made level reads the same one.
#pragma once

#include <cstdint>
#include <functional>
#include <map>
#include <optional>
#include <span>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/level_gen.h"

namespace fa::levelgen {

constexpr int kMaxProgressRooms = 256;  // rooms (and corridor junctions) of a graph
constexpr int kMaxProgressEdges = 1024;
constexpr int kMaxProgressItems = 64;
constexpr int kMaxProgressAbilities = 32;
constexpr int kMaxSpendableDoors = 64;  // doors locked by a consumable key
constexpr int kMaxAirJumps = 16;
constexpr std::int64_t kMaxProveStates = 500000;  // the largest ProveOptions::maxStates
constexpr int kMaxProgressionGates = 32;          // keys + abilities of generate_progression

// ---- movement ----

// The numbers of a game's player, in the units of the game (pixels or metres, but the same for all).
struct MovementModel {
    double tileSize = 16.0;    // > 0: size of one cell (a level cell is one tile)
    double gravity = 1500.0;   // > 0: downward acceleration of the player, units per second squared
    double runSpeed = 300.0;   // >= 0: horizontal speed while jumping
    double jumpSpeed = 620.0;  // >= 0: upward speed at the start of a jump
    int airJumps = 0;  // 0..16: extra jumps in the air (1 = double jump). Each one adds a full jump height and air time
    double dashDistance = 0.0;  // >= 0: extra horizontal distance of one dash in the air
};

// Whole cells. Height of one jump: v^2 / (2 g); air time of one jump: 2 v / g; each air jump counts as one more of both
// (a jump taken at the apex); a gap is run speed x air time + dash distance.
struct MovementReach {
    int jumpHeight = 0;  // highest ledge that can be climbed, in cells
    int gap = 0;         // widest gap that can be crossed, in cells
};

// A named ability. Its effects: `addAirJumps` is added to the air jumps, `dashDistance` and `jumpSpeed` replace the model's when
// larger (so the order in which abilities are held never matters). `opensLocks`: edges can be locked with this ability's name
// (bombs, a key card...) and holding it opens them; an ability without it only changes the movement.
struct ProgressAbility {
    std::string name;
    std::optional<int> addAirJumps;
    std::optional<double> dashDistance;
    std::optional<double> jumpSpeed;
    bool opensLocks = false;
};

// Finite numbers in range; the error names the field and teaches.
Result<void> validate_movement(const MovementModel& model);
// Names not empty and unique, effects in range, at most kMaxProgressAbilities.
Result<void> validate_abilities(std::span<const ProgressAbility> abilities);
// The model with `held` applied (airJumps capped at kMaxAirJumps).
Result<MovementModel> apply_abilities(const MovementModel& model, std::span<const ProgressAbility> held);
// The reach of a model, in whole cells.
Result<MovementReach> movement_reach(const MovementModel& model);

// ---- the graph ----

// A node of the graph. `id` must equal the index in ProgressGraph::rooms. x, y, w, h: the bounds in cells (w == 0: unknown), only
// for display. `junction`: not a place but the crossing of corridors (layout_room_graph makes them); a generator never puts the
// start, the goal or an item there.
struct ProgressRoom {
    int id = 0;
    std::string tag;
    int x = 0;
    int y = 0;
    int w = 0;
    int h = 0;
    bool junction = false;
};

enum class LockKind : std::uint8_t {
    None,
    Key,      // needs a key of id `key`
    Ability,  // needs the ability named `ability` (which must have opensLocks)
};

struct ProgressLock {
    LockKind kind = LockKind::None;
    int key = 0;          // Key: the key id
    std::string ability;  // Ability: the ability name
};

// A passage between roomA and roomB: both ways unless `oneWay` (then only roomA -> roomB). The lock applies both ways. The needs
// are met when the reach of what the player holds covers them: needJumpHeight is the ledge climbed going roomA -> roomB (roomA
// is the lower side; roomB -> roomA is a drop and needs nothing), needJumpHeightBack the one climbed going roomB -> roomA, and
// needGap a gap in both directions. 0 = no need.
struct ProgressEdge {
    int roomA = 0;
    int roomB = 0;
    bool oneWay = false;
    ProgressLock lock;
    int needJumpHeight = 0;
    int needJumpHeightBack = 0;
    int needGap = 0;
    std::string tag;  // a name for messages (optional)
};

enum class ItemKind : std::uint8_t {
    Key,
    Ability,
};

// Something lying in a room, picked up on entering it. A key is `consumable` when it opens one door and is used up (every item
// of one key id must agree).
struct ProgressItem {
    int room = 0;
    ItemKind kind = ItemKind::Key;
    int key = 0;          // Key: the key id
    std::string ability;  // Ability: the ability name (one of the abilities given to the proof)
    bool consumable = false;
};

struct ProgressGraph {
    std::vector<ProgressRoom> rooms;
    std::vector<ProgressEdge> edges;
    std::vector<ProgressItem> items;
    int start = 0;
    int goal = 0;
};

// Checks the graph against the caps and itself, with a JSON pointer in every message ("progression graph /edges/3/roomB: ...").
Result<void> validate_progress_graph(const ProgressGraph& graph, std::span<const ProgressAbility> abilities);

// ---- the proof ----

struct ProveOptions {
    // 1..kMaxProveStates: the search stops after this many states (a work count), or after 8 x this many transitions. A level
    // with n items that are not on the main path can need up to rooms * 2^n states. The search keeps about 300 bytes per state
    // (the state, its index entry and its transitions), so the largest value needs about 150 MB.
    std::int64_t maxStates = 200000;
};

// An item picked up along the route: `item` indexes ProgressGraph::items, `step` the position in `route` where it is picked up.
struct ProgressPickup {
    int item = 0;
    int room = 0;
    int step = 0;
};

// A problem found by the proof. `kind`: "blocked_door", "trap", "unreachable_room", "not_proven".
struct ProgressProblem {
    std::string kind;
    int room = -1;  // the room it is about (-1: none)
    int edge = -1;  // the edge it is about (-1: none)
    std::string message;
    std::string hint;
};

// A point of no return: taking `edge` from `fromRoom` into `room` with `heldItems` picked up and `spentDoors` opened with
// consumable keys leaves a player who can never reach the goal. `trappedRooms`: every room such a player can still be in.
struct ProgressTrap {
    int room = 0;
    int fromRoom = 0;
    int edge = 0;
    std::vector<int> heldItems;
    std::vector<int> spentDoors;  // edges opened with a consumable key
    std::vector<int> trappedRooms;
    std::vector<int> routeToTrap;  // rooms of a shortest way to `room` (start first)
    std::string message;
    std::string hint;
};

struct ProgressReport {
    bool solvable = false;
    bool exhaustive = false;  // the search ended before the cap: traps and unreachable are proven
    std::string notProven;    // "/maxStates" when the cap was hit, else empty
    std::int64_t statesExplored = 0;
    std::vector<int> route;
    std::vector<int> criticalPath;
    std::vector<ProgressPickup> pickups;
    int backtracking = 0;
    std::vector<int> optionalRooms;
    std::vector<std::vector<int>> optionalAreas;
    std::vector<int> optionalItems;
    std::vector<int> unreachable;
    std::vector<ProgressTrap> traps;
    std::vector<ProgressProblem> problems;
};

// validate_progress_graph() + validate_movement() + validate_abilities() + the search. An Error only for a bad input.
Result<ProgressReport> prove_progression(const ProgressGraph& graph, const MovementModel& model,
                                         std::span<const ProgressAbility> abilities, const ProveOptions& options = {});

// The items the level does not need: for each item in turn, the level is proved again without it, and the item is listed (by index
// in ProgressGraph::items, ascending) when the goal can still be reached. In a generated level every item belongs to a gate, so a
// listed item means its gate can be passed without it: a movement ability that out-reaches an earlier gate (a need is the reach of
// the EARLIER abilities + 1) and lies before that gate opens it too. A search that hits the cap proves nothing, so an item whose
// search was not exhaustive is listed as well (it is not proven needed). An Error only for a bad input.
Result<std::vector<int>> unneeded_items(const ProgressGraph& graph, const MovementModel& model,
                                        std::span<const ProgressAbility> abilities, const ProveOptions& options = {});

// ---- the graph of a layout ----

// The room graph of a ROOMS layout, read from its cells (not from `links`): every connected group of corridor cells (Corridor and
// Door cells outside every room) that touches exactly two rooms is an edge between them; one that touches more (a corridor that
// crosses a third room's wall or another corridor) becomes a junction node (ProgressRoom::junction) with an edge to each room it
// touches. Rooms keep their layout ids; junctions follow. `edgeCells[i]` are the cell indices (y * width + x) that cut edge i: the
// whole corridor for a two-room edge, the corridor cells next to the room for a junction edge. Blocking them in a flood fill of
// the cells separates exactly what the graph says it does.
struct LayoutGraph {
    ProgressGraph graph;  // start = 0, goal = last room: the caller chooses
    std::vector<std::vector<int>> edgeCells;
};
// Precondition (checked, an Error teaches what to change): the layout has width * height cells, rooms[i].id == i and every room
// is a rectangle inside the layout (the rooms method; caves, walk and maze layouts have no rooms to join).
Result<LayoutGraph> layout_room_graph(const LevelLayout& layout);

// ---- the generator ----

// Rooms of 6 to 12 cells: about 10 to 15 rooms in the default 48 x 32 level.
inline RoomsOptions default_progression_layout() {
    RoomsOptions r;
    r.minRoomSize = 6;
    r.maxRoomSize = 12;
    return r;
}

struct ProgressionOptions {
    int minRooms = 8;  // 2..kMaxProgressRooms: the layout must have this many rooms ...
    int maxRooms =
        14;  // minRooms..kMaxProgressRooms: ... and at most this many (the layouts of derived seeds are tried until one fits)
    int width = 48;  // the layout size (levelgen::kMinLevelSide..kMaxLevelSide)
    int height = 32;
    RoomsOptions layout =
        default_progression_layout();  // the rooms layout (loops > 0 gives alternative routes; a lock only goes on an edge with no bypass)
    int keys = 2;                      // 0..kMaxProgressionGates: doors locked by a key (key ids 1..keys)
    bool consumableKeys = false;  // the keys are used up by the door they open
    MovementModel movement;       // the game's numbers
    std::vector<ProgressAbility>
        abilities;  // each one gates one edge of the main path: a ledge or gap only its reach covers, or (opensLocks) a lock named after it
    double sideBranchChance =
        0.6;  // 0..1: chance that an item is put in a room off the main path (an optional area, backtracking)
    int maxAttempts = 32;  // 1..256: layouts tried (derived seeds) before giving up
    ProveOptions prove;
};

// Checks the options with a JSON pointer in each message ("/minRooms: ...").
Result<void> validate_progression_options(const ProgressionOptions& options);

// A gate: `edge` of the graph is locked or needs movement, `item` (index in graph.items) opens it; `order` is the position of
// the gate along the main path (0 = nearest the start).
struct ProgressGate {
    int edge = 0;
    int item = 0;
    int order = 0;
};

struct GeneratedProgression {
    LevelLayout layout;
    ProgressGraph graph;
    std::vector<std::vector<int>> edgeCells;  // per graph edge: the cells that cut it (see layout_room_graph)
    std::vector<ProgressGate> gates;          // in order along the main path
    std::vector<int> mainPath;                // rooms (graph ids) from start to goal along the shortest path
    ProgressReport report;                    // solvable, exhaustive and trap free
    int attempts = 0;                         // layouts tried, the accepted one included
    std::uint64_t attemptSeed = 0;            // the derived seed of the accepted attempt
};

// Same (options, seed): same result on every platform.
// Cost: an attempt that reaches the proof runs one proof of the whole level, and an accepted attempt then one more per gate
// (every gate must need its item), so N gates cost N+1 proofs (each bounded by ProveOptions::maxStates), per attempt that gets
// that far. A failed attempt stops at its first failing step.
Result<GeneratedProgression> generate_progression(const ProgressionOptions& options, std::uint64_t seed);

// ---- gates on any graph ----

// What place_gates() puts on a graph that has a start and a goal: the same rules generate_progression() uses on a layout.
struct GateOptions {
    int keys = 0;                 // 0..kMaxProgressionGates: doors locked by a key (key ids 1..keys)
    bool consumableKeys = false;  // the keys are used up by the door they open
    MovementModel movement;       // the game's numbers
    std::vector<ProgressAbility>
        abilities;                  // each one gates one edge of the main path (see ProgressionOptions::abilities)
    double sideBranchChance = 0.6;  // 0..1: chance that an item is put in a room off the main path
    ProveOptions prove;
};

// Checks the options with a JSON pointer in each message ("gate options /keys: ...").
Result<void> validate_gate_options(const GateOptions& options);

enum class GateOutcome : std::uint8_t {
    Placed,          // every gate is on the graph and the proof says solvable, trap free and with no unneeded item
    NotConnected,    // the goal cannot be reached from the start
    NotEnoughDoors,  // fewer edges of the main path without a bypass than gates (`doorsAvailable`)
    NoRaise,         // a movement ability gave no new reach in its place in the order
    Declined,        // the `accept` callback said no
    Rejected,        // the proof: not solvable, a trap, or not exhaustive (`firstRejection`, `report`)
    Bypassed,        // a gate could be passed without its item (unneeded_items was not empty)
};

struct GatePlacement {
    GateOutcome outcome = GateOutcome::Placed;
    std::vector<ProgressGate> gates;  // Placed only: in order along the main path
    std::vector<int> mainPath;        // Placed only: rooms from start to goal along the shortest path
    ProgressReport report;            // Placed: the proof. Rejected and Bypassed: the proof of the discarded try
    int doorsAvailable = 0;           // the edges of the main path that no other route goes around
    std::string firstRejection;       // Rejected: the first problem the proof reported
};

// Called with the graph and the gates once they are placed, before the proof: false discards the try (Declined).
using GateAccept = std::function<bool(const ProgressGraph&, const std::vector<ProgressGate>&)>;

// Locks edges of the main path (the shortest path from graph.start to graph.goal) that no other route goes around with keys and
// abilities, puts each item in a room the player reaches before the lock it opens, then proves the result and checks that every
// gate needs its own item (unneeded_items). `graph` needs a start, a goal and edges (items are added; ProgressRoom::junction rooms
// never hold an item). `rng` makes every decision (integer ones), so the same (graph, options, rng state) gives the same gates.
// On Placed the graph carries the locks, needs and items; on any other outcome, and on an Error, it is exactly as given.
// An Error only for a bad input (options or graph, or a proof that refuses the graph), never for an outcome that another seed
// may fix. generate_progression() uses this function.
Result<GatePlacement> place_gates(ProgressGraph& graph, const GateOptions& options, Rng& rng,
                                  const GateAccept& accept = {});
// ---- progress marks ----

constexpr int kMaxMarkValue = 65535;  // the largest value of the Tilemap `logic` layer

// The logic value of each role. Every value is 1..65535 and no two roles share one (parse_progress_marks checks it).
// Defaults (default_progress_marks): start 1, goal 2, the cell that holds key k 100 + k, the cell of its door 200 + k (k = 1..32),
// the cell that holds the ability at index i of the abilities list 300 + i, the cell of the gate that ability opens 400 + i.
// A "gate" is the corridor cell of the edge an ability opens (a locked door, a ledge or a gap).
struct ProgressMarks {
    int start = 1;
    int goal = 2;
    std::map<int, int> keys;                  // key id -> value of the cell that holds the key
    std::map<int, int> locks;                 // key id -> value of the cell of the door it opens
    std::map<std::string, int> abilityItems;  // ability name -> value of the cell that holds it
    std::map<std::string, int> abilityGates;  // ability name -> value of the cell of the gate it opens
};

// The defaults above: keys and locks for ids 1..keyCount (at most kMaxProgressionGates: only the ids a level has reserve their
// values, so a start or goal value that equals the default of a key above `keys` is free), an item and a gate for each ability in order.
ProgressMarks default_progress_marks(std::span<const ProgressAbility> abilities, int keyCount = kMaxProgressionGates);

// Reads `marks` (null or missing = the defaults): {"start":1,"goal":2,"keys":{"1":101},"locks":{"1":201},"abilityItems":{"dash":301},
// "abilityGates":{"dash":401}}; each entry replaces its default. An Error whose message starts with the JSON pointer of the field
// (`pointer` is the pointer of `marks` itself, e.g. "/marks"): an unknown field or ability (with "did you mean"), a value outside
// 1..65535, a key id outside 1..kMaxProgressionGates, and two roles with the same value. `keyCount`: how many key ids the level has
// (default_progress_marks); an entry of `marks.keys` or `marks.locks` for another id up to kMaxProgressionGates is still read.
Result<ProgressMarks> parse_progress_marks(const Json& marks, std::span<const ProgressAbility> abilities,
                                           const std::string& pointer = "/marks", int keyCount = kMaxProgressionGates);
// The marks as JSON, in the form parse_progress_marks reads.
Json progress_marks_to_json(const ProgressMarks& marks);

// What a logic value means.
struct ProgressMarkRole {
    enum class Kind : std::uint8_t { Start, Goal, KeyItem, KeyLock, AbilityItem, AbilityGate };
    Kind kind = Kind::Start;
    int key = 0;          // KeyItem, KeyLock: the key id
    std::string ability;  // AbilityItem, AbilityGate: the ability name
};
// The role of `value` in `marks`, or nothing (0 and values no role uses).
std::optional<ProgressMarkRole> progress_mark_role(const ProgressMarks& marks, int value);

// ---- the cells of a generated level ----

struct ProgressCell {
    int x = 0;
    int y = 0;
    friend bool operator==(ProgressCell a, ProgressCell b) { return a.x == b.x && a.y == b.y; }
};

// Where the marks of a generated level go.
struct ProgressPlacement {
    ProgressCell start;
    ProgressCell goal;
    std::vector<ProgressCell> items;  // per ProgressGraph::items entry
    std::vector<ProgressCell>
        locks;  // per GeneratedProgression::gates entry: the first cell of the gate (see lockCells)
    // per gate: every cell of the gate, all of them marked. One cell when it closes its passage; two corridors side by side (one
    // edge of the graph) need a run across both, and when no run does, every cell of the edge. With the cells of a gate (and of
    // the gates before it) blocked, the cells around it fall into separate areas.
    std::vector<std::vector<ProgressCell>> lockCells;
};

// Chooses a cell for the start, the goal and each item inside its room, and the cells of each gate on its edge. Rooms: Floor cells of
// the layout inside the room's rectangle that are not next to a corridor or door cell (the doorways), and only when the room has
// none left, any free Floor cell; lock cells: the Door cells of the edge, else its corridor cells, as few as close the passage. All distinct. Deterministic: fa::Rng
// seeded from `generated.attemptSeed`, integer decisions, so the same level always gets the same cells. An Error only when a room
// has no free floor cell for what it must hold.
Result<ProgressPlacement> place_progress_marks(const GeneratedProgression& generated);

}  // namespace fa::levelgen
