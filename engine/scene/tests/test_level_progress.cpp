// Keys, locks and abilities (fa/scene/level_progress.h): movement reach, the proof on hand-built graphs and the generator.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <set>
#include <string>
#include <vector>

#include "fa/scene/level_progress.h"

using namespace fa;
using namespace fa::levelgen;

namespace {

ProgressGraph make_graph(int rooms, int start, int goal) {
    ProgressGraph g;
    for (int i = 0; i < rooms; ++i) {
        ProgressRoom r;
        r.id = i;
        g.rooms.push_back(r);
    }
    g.start = start;
    g.goal = goal;
    return g;
}

int add_edge(ProgressGraph& g, int a, int b) {
    ProgressEdge e;
    e.roomA = a;
    e.roomB = b;
    g.edges.push_back(e);
    return int(g.edges.size()) - 1;
}

void lock_key(ProgressGraph& g, int edge, int key) {
    g.edges[std::size_t(edge)].lock.kind = LockKind::Key;
    g.edges[std::size_t(edge)].lock.key = key;
}

void add_key(ProgressGraph& g, int room, int key, bool consumable = false) {
    ProgressItem it;
    it.room = room;
    it.kind = ItemKind::Key;
    it.key = key;
    it.consumable = consumable;
    g.items.push_back(it);
}

void add_ability_item(ProgressGraph& g, int room, const std::string& name) {
    ProgressItem it;
    it.room = room;
    it.kind = ItemKind::Ability;
    it.ability = name;
    g.items.push_back(it);
}

// The numbers of the tests: one jump is 5 cells high and 10 cells far.
MovementModel known_model() {
    MovementModel m;
    m.tileSize = 16;
    m.gravity = 1000;
    m.runSpeed = 200;
    m.jumpSpeed = 400;
    return m;
}

ProgressReport prove(const ProgressGraph& g, const std::vector<ProgressAbility>& abilities = {},
                     std::int64_t maxStates = 200000) {
    ProveOptions po;
    po.maxStates = maxStates;
    auto r = prove_progression(g, known_model(), abilities, po);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    return r.value();
}

bool any_problem(const ProgressReport& r, const std::string& kind, const std::string& text) {
    for (const ProgressProblem& p : r.problems)
        if (p.kind == kind && (p.message + " " + p.hint).find(text) != std::string::npos) return true;
    return false;
}

}  // namespace

TEST_CASE("level_progress: movement reach in whole cells from the game's own numbers") {
    MovementModel m = known_model();
    auto r = movement_reach(m);
    REQUIRE(r.ok());
    CHECK(r->jumpHeight == 5);  // 400^2 / 2000 = 80 units = 5 cells
    CHECK(r->gap == 10);        // 200 * 0.8 s = 160 units = 10 cells

    m.dashDistance = 48;
    CHECK(movement_reach(m)->gap == 13);
    m.airJumps = 1;
    CHECK(movement_reach(m)->jumpHeight == 10);
    CHECK(movement_reach(m)->gap == 23);  // 200 * 1.6 s + 48 = 368 units

    // float noise: 47.99999999999999 units is 3 cells
    MovementModel n = known_model();
    n.jumpSpeed = std::sqrt(2.0 * n.gravity * 48.0);
    CHECK(movement_reach(n)->jumpHeight == 3);
}

TEST_CASE("level_progress: abilities change the reach, in any order") {
    ProgressAbility dbl;
    dbl.name = "doubleJump";
    dbl.addAirJumps = 1;
    ProgressAbility dash;
    dash.name = "dash";
    dash.dashDistance = 48;
    ProgressAbility strong;
    strong.name = "boots";
    strong.jumpSpeed = 600;
    std::vector<ProgressAbility> ab1{dbl, dash, strong}, ab2{strong, dash, dbl};
    auto a = apply_abilities(known_model(), ab1);
    auto b = apply_abilities(known_model(), ab2);
    REQUIRE(a.ok());
    REQUIRE(b.ok());
    CHECK(a->airJumps == 1);
    CHECK(a->dashDistance == 48);
    CHECK(a->jumpSpeed == 600);
    CHECK(movement_reach(a.value())->jumpHeight == movement_reach(b.value())->jumpHeight);
    CHECK(movement_reach(a.value())->jumpHeight == 22);  // 600^2 / 2000 = 180 units, twice, 360 / 16
    CHECK(movement_reach(a.value())->gap == 33);         // 200 * 2.4 s + 48 = 528 units
}

TEST_CASE("level_progress: movement and ability errors name the field") {
    MovementModel m = known_model();
    m.gravity = 0;
    auto r = movement_reach(m);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("gravity") != std::string::npos);
    CHECK_FALSE(r.error().hint.empty());
    m = known_model();
    m.gravity = 1e-300;  // would make the reach NaN
    m.runSpeed = 0;
    CHECK_FALSE(movement_reach(m).ok());
    m = known_model();
    m.jumpSpeed = std::nan("");
    CHECK_FALSE(movement_reach(m).ok());
    m = known_model();
    m.airJumps = 99;
    CHECK_FALSE(movement_reach(m).ok());

    ProgressAbility a;
    a.name = "x";
    a.addAirJumps = -1;
    std::vector<ProgressAbility> list{a};
    auto v = validate_abilities(list);
    REQUIRE_FALSE(v.ok());
    CHECK(v.error().message.find("/abilities/0/addAirJumps") != std::string::npos);
    list = {ProgressAbility{"y"}, ProgressAbility{"y"}};
    CHECK_FALSE(validate_abilities(list).ok());
}

TEST_CASE("level_progress: a key chain is solvable, with its critical path, pickups, backtracking and optional rooms") {
    // 0 start - 1 -(key 1)- 2 - 3 goal;  4 hangs off 1 and holds the key;  5 hangs off 0 and holds nothing
    ProgressGraph g = make_graph(6, 0, 3);
    add_edge(g, 0, 1);
    int door = add_edge(g, 1, 2);
    add_edge(g, 2, 3);
    add_edge(g, 1, 4);
    add_edge(g, 0, 5);
    lock_key(g, door, 1);
    add_key(g, 4, 1);
    ProgressReport r = prove(g);
    CHECK(r.solvable);
    CHECK(r.exhaustive);
    CHECK(r.notProven.empty());
    CHECK(r.route == std::vector<int>{0, 1, 4, 1, 2, 3});
    CHECK(r.criticalPath == std::vector<int>{0, 1, 4, 2, 3});
    CHECK(r.backtracking == 1);  // back into room 1
    REQUIRE(r.pickups.size() == 1);
    CHECK(r.pickups[0].room == 4);
    CHECK(r.pickups[0].step == 2);
    CHECK(r.optionalRooms == std::vector<int>{5});
    CHECK(r.optionalAreas == std::vector<std::vector<int>>{{5}});
    CHECK(r.unreachable.empty());
    CHECK(r.traps.empty());
    CHECK(r.problems.empty());

    // a straight line has no backtracking and no optional rooms
    ProgressGraph line = make_graph(4, 0, 3);
    add_edge(line, 0, 1);
    add_edge(line, 1, 2);
    add_edge(line, 2, 3);
    ProgressReport l = prove(line);
    CHECK(l.solvable);
    CHECK(l.backtracking == 0);
    CHECK(l.criticalPath == std::vector<int>{0, 1, 2, 3});
    CHECK(l.optionalRooms.empty());
}

TEST_CASE("level_progress: a key behind its own door, or no key at all, is unsolvable and says why") {
    ProgressGraph g = make_graph(3, 0, 2);
    add_edge(g, 0, 1);
    int door = add_edge(g, 1, 2);
    lock_key(g, door, 1);
    add_key(g, 2, 1);  // in the goal room, beyond the door
    ProgressReport r = prove(g);
    CHECK_FALSE(r.solvable);
    CHECK(r.exhaustive);
    REQUIRE_FALSE(r.problems.empty());
    CHECK(any_problem(r, "blocked_door", "key 1"));
    CHECK(any_problem(r, "blocked_door", "cannot be fetched"));
    CHECK(r.unreachable == std::vector<int>{2});

    g.items.clear();
    ProgressReport none = prove(g);
    CHECK_FALSE(none.solvable);
    CHECK(any_problem(none, "blocked_door", "no room holds that key"));
}

TEST_CASE("level_progress: a one-way drop into a dead room is a trap") {
    // 0 - 1 - 2 goal;  1 -> 3 one way (3 is a dead end)
    ProgressGraph g = make_graph(4, 0, 2);
    add_edge(g, 0, 1);
    add_edge(g, 1, 2);
    int drop = add_edge(g, 1, 3);
    g.edges[std::size_t(drop)].oneWay = true;
    ProgressReport r = prove(g);
    CHECK(r.solvable);
    REQUIRE(r.traps.size() == 1);
    CHECK(r.traps[0].room == 3);
    CHECK(r.traps[0].fromRoom == 1);
    CHECK(r.traps[0].edge == drop);
    CHECK(r.traps[0].trappedRooms == std::vector<int>{3});
    CHECK(r.traps[0].routeToTrap == std::vector<int>{0, 1, 3});
    CHECK(r.traps[0].message.find("one-way") != std::string::npos);
    CHECK_FALSE(r.traps[0].hint.empty());
    CHECK(r.optionalRooms == std::vector<int>{3});

    // a way back makes it safe
    add_edge(g, 3, 1);
    CHECK(prove(g).traps.empty());
}

TEST_CASE("level_progress: a consumable key spent on the wrong door is a softlock") {
    // 0 holds ONE consumable key 1; doors 0-1 (a dead end) and 0-2 (the goal) both need key 1
    ProgressGraph g = make_graph(3, 0, 2);
    int wrong = add_edge(g, 0, 1);
    int right = add_edge(g, 0, 2);
    lock_key(g, wrong, 1);
    lock_key(g, right, 1);
    add_key(g, 0, 1, true);
    ProgressReport r = prove(g);
    CHECK(r.solvable);
    REQUIRE(r.traps.size() >= 1);
    CHECK(r.traps[0].edge == wrong);
    CHECK(r.traps[0].spentDoors == std::vector<int>{wrong});
    CHECK(r.traps[0].message.find("uses up key 1") != std::string::npos);
    CHECK(r.traps[0].hint.find("2 doors") != std::string::npos);
    CHECK(std::find(r.traps[0].trappedRooms.begin(), r.traps[0].trappedRooms.end(), 1) !=
          r.traps[0].trappedRooms.end());

    // a second key makes both doors safe; a key that is not consumable too
    ProgressGraph two = g;
    add_key(two, 0, 1, true);
    CHECK(prove(two).traps.empty());
    ProgressGraph free = g;
    free.items[0].consumable = false;
    CHECK(prove(free).traps.empty());

    // two keys for three doors: unsolvable paths are not hidden
    ProgressGraph chain = make_graph(4, 0, 3);
    for (int i = 0; i < 3; ++i) lock_key(chain, add_edge(chain, i, i + 1), 1);
    add_key(chain, 0, 1, true);
    add_key(chain, 0, 1, true);
    ProgressReport c = prove(chain);
    CHECK_FALSE(c.solvable);
    CHECK(any_problem(c, "blocked_door", "used up"));
}

TEST_CASE("level_progress: a cap hit says not proven and never claims a proof") {
    ProgressGraph g = make_graph(6, 0, 3);
    add_edge(g, 0, 1);
    int door = add_edge(g, 1, 2);
    add_edge(g, 2, 3);
    add_edge(g, 1, 4);
    add_edge(g, 0, 5);
    lock_key(g, door, 1);
    add_key(g, 4, 1);
    add_key(g, 5, 2);
    ProgressReport capped = prove(g, {}, 3);
    CHECK_FALSE(capped.exhaustive);
    CHECK(capped.notProven == "/maxStates");
    CHECK_FALSE(capped.solvable);  // not found within the cap
    CHECK(capped.traps.empty());
    CHECK(capped.unreachable.empty());
    CHECK(any_problem(capped, "not_proven", "NOT proven"));
    CHECK(any_problem(capped, "not_proven", "3 states (limit /maxStates)"));
    CHECK(capped.optionalRooms.empty());
    CHECK(prove(g).exhaustive);

    // a cap hit AFTER a route was found: solvable, but the lists that need the whole search stay empty
    ProgressGraph line = make_graph(6, 0, 1);
    add_edge(line, 0, 1);
    add_edge(line, 0, 2);
    add_edge(line, 2, 3);
    add_edge(line, 3, 4);
    add_edge(line, 4, 5);
    ProgressReport found = prove(line, {}, 2);
    CHECK(found.solvable);
    CHECK_FALSE(found.exhaustive);
    CHECK(found.notProven == "/maxStates");
    CHECK(found.traps.empty());
    CHECK(found.unreachable.empty());
    CHECK(found.optionalRooms.empty());
    CHECK(found.optionalAreas.empty());
    CHECK(found.optionalItems.empty());
    CHECK(any_problem(found, "not_proven", "optional rooms are not listed"));
    CHECK(prove(line).optionalRooms.size() == 4);
    // an unsolvable level lists no optional rooms either (the rooms it visits are not "optional")
    ProgressGraph shut = make_graph(3, 0, 2);
    add_edge(shut, 0, 1);
    CHECK_FALSE(prove(shut).solvable);
    CHECK(prove(shut).optionalRooms.empty());

    ProveOptions bad;
    bad.maxStates = 0;
    auto r = prove_progression(g, known_model(), {}, bad);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/maxStates") != std::string::npos);
}

TEST_CASE("level_progress: abilities open ledges, gaps and named locks") {
    ProgressAbility dbl;
    dbl.name = "doubleJump";
    dbl.addAirJumps = 1;
    ProgressAbility bombs;
    bombs.name = "bombs";
    bombs.opensLocks = true;
    // 0 - 1 (a ledge of 8 cells; one jump gives 5, two give 10) - 2 goal;  3 hangs off 0 and holds the double jump
    ProgressGraph g = make_graph(4, 0, 2);
    add_edge(g, 0, 1);
    int ledge = add_edge(g, 1, 2);
    add_edge(g, 0, 3);
    g.edges[std::size_t(ledge)].needJumpHeight = 8;
    g.edges[std::size_t(ledge)].needJumpHeightBack = 8;
    add_ability_item(g, 3, "doubleJump");
    ProgressReport r = prove(g, {dbl});
    CHECK(r.solvable);
    CHECK(r.criticalPath == std::vector<int>{0, 3, 1, 2});
    CHECK(r.pickups.size() == 1);

    g.items.clear();  // nobody gives it
    ProgressReport blocked = prove(g, {dbl});
    CHECK_FALSE(blocked.solvable);
    CHECK(any_problem(blocked, "blocked_door", "climbs 8 cells"));

    // a gap of 12 cells: more than one jump (10), less than a double jump (23)
    ProgressGraph gap = make_graph(3, 0, 2);
    add_edge(gap, 0, 1);
    int hole = add_edge(gap, 1, 2);
    gap.edges[std::size_t(hole)].needGap = 12;
    add_ability_item(gap, 0, "doubleJump");
    CHECK(prove(gap, {dbl}).solvable);

    // a lock named after an ability needs it held, and only an opensLocks ability can be named
    ProgressGraph lk = make_graph(3, 0, 2);
    add_edge(lk, 0, 1);
    int wall = add_edge(lk, 1, 2);
    lk.edges[std::size_t(wall)].lock.kind = LockKind::Ability;
    lk.edges[std::size_t(wall)].lock.ability = "bombs";
    CHECK_FALSE(prove(lk, {bombs}).solvable);
    add_ability_item(lk, 0, "bombs");
    CHECK(prove(lk, {bombs}).solvable);
    auto bad = prove_progression(lk, known_model(), std::vector<ProgressAbility>{dbl, ProgressAbility{"bombs"}});
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("/edges/1/lock/ability") != std::string::npos);
    CHECK(bad.error().hint.find("opensLocks") != std::string::npos);
}

TEST_CASE("level_progress: a ledge you can drop from but not climb is a trap") {
    // 0 - 1 goal side;  2 is a pit 6 cells below 1: going 1 -> 2 is a drop, 2 -> 1 climbs 6 cells (one jump gives 5)
    ProgressGraph g = make_graph(3, 0, 1);
    add_edge(g, 0, 1);
    int pit = add_edge(g, 2, 1);  // roomA = 2 is the lower side
    g.edges[std::size_t(pit)].needJumpHeight = 6;
    add_edge(g, 0, 2);             // a plain way into the pit from the start: the player can also drop...
    g.edges.back().oneWay = true;  // ...but never climb back out
    ProgressReport r = prove(g);
    CHECK(r.solvable);
    REQUIRE_FALSE(r.traps.empty());
    CHECK(r.traps[0].room == 2);
}

TEST_CASE("level_progress: going down a ledge you cannot climb back (two-way edge) is a trap") {
    // 0 - 1 (goal);  0 - 2: 2 lies 6 cells below 0. Dropping 0 -> 2 needs nothing, climbing 2 -> 0 needs 6 (one jump gives 5).
    ProgressGraph g = make_graph(3, 0, 1);
    add_edge(g, 0, 1);
    int ledge = add_edge(g, 0, 2);
    g.edges[std::size_t(ledge)].needJumpHeightBack = 6;  // B -> A climbs; A -> B is a free drop
    ProgressReport r = prove(g);
    CHECK(r.solvable);
    REQUIRE_FALSE(r.traps.empty());
    CHECK(r.traps[0].room == 2);
    CHECK(r.traps[0].fromRoom == 0);
    CHECK(r.traps[0].edge == ledge);
    CHECK(any_problem(r, "trap", "cannot be undone"));
    // with the jump the climb needs, it is no trap
    g.edges[std::size_t(ledge)].needJumpHeightBack = 5;
    CHECK(prove(g).traps.empty());
}

TEST_CASE("level_progress: an ability that out-reaches an earlier gate and lies before it opens that gate too") {
    ProgressAbility dash;
    dash.name = "dash";
    dash.dashDistance = 48;  // gap 13
    ProgressAbility dbl;
    dbl.name = "doubleJump";
    dbl.addAirJumps = 1;  // gap 23
    std::vector<ProgressAbility> abilities{dash, dbl};
    // 0 -gap 11- 1 -gap 14- 2 (goal). Gate 0 is for the dash (13 >= 11 > 10), gate 1 for the double jump (23 >= 14 > 13).
    auto build = [&](int roomOfDoubleJump) {
        ProgressGraph g = make_graph(3, 0, 2);
        int g0 = add_edge(g, 0, 1);
        int g1 = add_edge(g, 1, 2);
        g.edges[std::size_t(g0)].needGap = 11;
        g.edges[std::size_t(g1)].needGap = 14;
        add_ability_item(g, 0, "dash");
        add_ability_item(g, roomOfDoubleJump, "doubleJump");
        return g;
    };
    // the double jump lies before gate 0: it crosses gate 0 without the dash
    ProgressGraph bad = build(0);
    CHECK(prove(bad, abilities).solvable);
    auto spare = unneeded_items(bad, known_model(), abilities);
    REQUIRE(spare.ok());
    CHECK(*spare == std::vector<int>{0});  // the dash is not needed
    // the double jump lies behind gate 0: both items are needed
    ProgressGraph good = build(1);
    auto none = unneeded_items(good, known_model(), abilities);
    REQUIRE(none.ok());
    CHECK(none->empty());
    CHECK(prove(good, abilities).solvable);
    // a bad graph is an Error
    bad.edges[0].roomA = 9;
    CHECK_FALSE(unneeded_items(bad, known_model(), abilities).ok());
}

TEST_CASE("level_progress: graph errors carry a JSON pointer and a hint") {
    ProgressGraph g = make_graph(3, 0, 2);
    add_edge(g, 0, 1);
    g.edges[0].roomB = 9;
    auto r = validate_progress_graph(g, {});
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/edges/0/roomB") != std::string::npos);
    CHECK_FALSE(r.error().hint.empty());

    g = make_graph(3, 0, 0);
    r = validate_progress_graph(g, {});
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/goal") != std::string::npos);

    g = make_graph(3, 0, 2);
    add_key(g, 0, 1, true);
    add_key(g, 1, 1, false);
    r = validate_progress_graph(g, {});
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/items/1/consumable") != std::string::npos);

    g = make_graph(3, 0, 2);
    add_ability_item(g, 0, "dahs");
    ProgressAbility dash;
    dash.name = "dash";
    r = validate_progress_graph(g, std::vector<ProgressAbility>{dash});
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("Did you mean") != std::string::npos);
}

namespace {

ProgressionOptions standard_options() {
    ProgressionOptions o;
    o.minRooms = 6;
    o.maxRooms = 20;
    o.keys = 2;
    return o;
}

ProgressAbility ability(const char* name, int air, double dash, bool locks) {
    ProgressAbility a;
    a.name = name;
    if (air) a.addAirJumps = air;
    if (dash > 0) a.dashDistance = dash;
    a.opensLocks = locks;
    return a;
}

// Every lock separates what the graph says, in the CELLS: with the cells of the gate blocked (and every later gate) the start
// room cannot reach the goal room, and the item that opens it can still be reached.
void check_gates_in_cells(const GeneratedProgression& gp) {
    const LevelLayout& L = gp.layout;
    auto cell_of = [&](int room) {
        return std::size_t(L.rooms[std::size_t(room)].y) * std::size_t(L.width) +
               std::size_t(L.rooms[std::size_t(room)].x);
    };
    auto flood = [&](const std::vector<char>& blocked, int from) {
        std::vector<char> seen(L.cells.size(), 0);
        std::vector<std::size_t> stack{cell_of(from)};
        seen[stack[0]] = 1;
        while (!stack.empty()) {
            std::size_t c = stack.back();
            stack.pop_back();
            int x = int(c % std::size_t(L.width)), y = int(c / std::size_t(L.width));
            const int dx[4] = {1, -1, 0, 0}, dy[4] = {0, 0, 1, -1};
            for (int d = 0; d < 4; ++d) {
                int nx = x + dx[d], ny = y + dy[d];
                if (nx < 0 || ny < 0 || nx >= L.width || ny >= L.height) continue;
                std::size_t n = std::size_t(ny) * std::size_t(L.width) + std::size_t(nx);
                if (!seen[n] && !blocked[n] && is_walkable(L.cells[n])) {
                    seen[n] = 1;
                    stack.push_back(n);
                }
            }
        }
        return seen;
    };
    // blocking ONE gate alone separates the start from the goal
    for (const ProgressGate& gate : gp.gates) {
        std::vector<char> blocked(L.cells.size(), 0);
        for (int c : gp.edgeCells[std::size_t(gate.edge)]) blocked[std::size_t(c)] = 1;
        CHECK_FALSE(flood(blocked, gp.graph.start)[cell_of(gp.graph.goal)]);
    }
    // the item of gate i lies on the side of the start when gates i.. are closed
    for (std::size_t i = 0; i < gp.gates.size(); ++i) {
        std::vector<char> blocked(L.cells.size(), 0);
        for (std::size_t j = i; j < gp.gates.size(); ++j)
            for (int c : gp.edgeCells[std::size_t(gp.gates[j].edge)]) blocked[std::size_t(c)] = 1;
        int room = gp.graph.items[std::size_t(gp.gates[i].item)].room;
        CHECK(flood(blocked, gp.graph.start)[cell_of(room)]);
    }
}

}  // namespace

TEST_CASE(
    "level_progress: generate_progression is deterministic, solvable and trap free for several seeds and option sets") {
    std::vector<ProgressionOptions> sets;
    sets.push_back(standard_options());
    {
        ProgressionOptions o = standard_options();
        o.keys = 1;
        o.abilities = {ability("doubleJump", 1, 0, false), ability("dash", 0, 80, false), ability("bombs", 0, 0, true)};
        sets.push_back(o);
    }
    {
        ProgressionOptions o = standard_options();
        o.keys = 3;
        o.consumableKeys = true;
        o.sideBranchChance = 1.0;
        sets.push_back(o);
    }
    {
        ProgressionOptions o = standard_options();
        o.keys = 2;
        o.layout.loops = 0.3;
        o.abilities = {ability("doubleJump", 1, 0, false)};
        o.width = 80;
        o.height = 48;
        o.minRooms = 20;
        o.maxRooms = 80;
        sets.push_back(o);
    }
    for (std::size_t si = 0; si < sets.size(); ++si) {
        for (std::uint64_t seed : {1ull, 2ull, 3ull, 77ull, 12345ull}) {
            INFO("option set " << si << " seed " << seed);
            auto a = generate_progression(sets[si], seed);
            REQUIRE_MESSAGE(a.ok(), (a.ok() ? "" : a.error().to_string()));
            auto b = generate_progression(sets[si], seed);
            REQUIRE(b.ok());
            const GeneratedProgression& gp = a.value();
            CHECK(level_hash(gp.layout) == level_hash(b->layout));
            CHECK(gp.report.route == b->report.route);
            CHECK(gp.graph.items.size() == b->graph.items.size());
            CHECK(gp.attemptSeed == b->attemptSeed);

            CHECK(gp.report.solvable);
            CHECK(gp.report.exhaustive);
            CHECK(gp.report.traps.empty());
            CHECK(gp.report.unreachable.empty());
            CHECK(int(gp.layout.rooms.size()) >= sets[si].minRooms);
            CHECK(int(gp.layout.rooms.size()) <= sets[si].maxRooms);
            CHECK(gp.gates.size() == std::size_t(sets[si].keys) + sets[si].abilities.size());
            CHECK(gp.graph.items.size() == gp.gates.size());
            CHECK(gp.mainPath.front() == gp.graph.start);
            CHECK(gp.mainPath.back() == gp.graph.goal);
            CHECK_FALSE(gp.graph.rooms[std::size_t(gp.graph.start)].junction);
            CHECK_FALSE(gp.graph.rooms[std::size_t(gp.graph.goal)].junction);
            check_gates_in_cells(gp);

            // an independent proof of the same graph agrees
            auto again = prove_progression(gp.graph, sets[si].movement, sets[si].abilities);
            REQUIRE(again.ok());
            CHECK(again->solvable);
            CHECK(again->traps.empty());
            // every gate really closes something: without its item the level is unsolvable (the generator checks it)
            auto spare = unneeded_items(gp.graph, sets[si].movement, sets[si].abilities);
            REQUIRE(spare.ok());
            CHECK(spare->empty());
            for (const ProgressGate& gate : gp.gates) {
                ProgressGraph cut = gp.graph;
                cut.items.erase(cut.items.begin() + gate.item);
                auto without = prove_progression(cut, sets[si].movement, sets[si].abilities);
                REQUIRE(without.ok());
                CHECK_FALSE(without->solvable);
            }
        }
    }
    // other seeds give other levels
    auto x = generate_progression(sets[0], 1);
    auto y = generate_progression(sets[0], 2);
    REQUIRE(x.ok());
    REQUIRE(y.ok());
    CHECK(level_hash(x->layout) != level_hash(y->layout));
}

TEST_CASE("level_progress: generate_progression with the default options (what a caller that sets nothing gets)") {
    for (std::uint64_t seed : {1ull, 2ull, 3ull, 4ull}) {
        INFO("seed " << seed);
        auto r = generate_progression(ProgressionOptions{}, seed);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        CHECK(r->report.solvable);
        CHECK(r->report.exhaustive);
        CHECK(r->report.traps.empty());
        CHECK(r->gates.size() == 2);  // two keys, no abilities
        check_gates_in_cells(r.value());
    }
}

TEST_CASE("level_progress: layout_room_graph says what a layout must be") {
    LevelOptions lo;
    auto lay = generate_level(lo, 48, 32, 5);
    REQUIRE(lay.ok());
    LevelLayout broken = lay.value();
    broken.cells.pop_back();
    auto r = layout_room_graph(broken);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("cells") != std::string::npos);
    CHECK_FALSE(r.error().hint.empty());
    broken = lay.value();
    if (broken.rooms.size() > 1) {
        broken.rooms[1].id = 7;
        auto r2 = layout_room_graph(broken);
        REQUIRE_FALSE(r2.ok());
        CHECK(r2.error().message.find("/rooms/1/id") != std::string::npos);
    }
}

TEST_CASE(
    "level_progress: the graph is read from the cells, because a corridor can cross a third room or another corridor") {
    RoomsOptions ro;
    ro.loops = 0.0;
    int differing = 0, junctions = 0;
    for (std::uint64_t seed = 1; seed <= 60; ++seed) {
        LevelOptions lo;
        lo.rooms = ro;
        auto lay = generate_level(lo, 64, 40, seed);
        REQUIRE(lay.ok());
        auto lgr = layout_room_graph(lay.value());
        REQUIRE_MESSAGE(lgr.ok(), (lgr.ok() ? "" : lgr.error().to_string()));
        LayoutGraph lg = std::move(lgr.value());
        CHECK(lg.graph.edges.size() == lg.edgeCells.size());
        // the cells are connected, so the graph is connected too
        std::vector<int> seen(lg.graph.rooms.size(), 0);
        std::vector<int> stack{0};
        seen[0] = 1;
        while (!stack.empty()) {
            int c = stack.back();
            stack.pop_back();
            for (const ProgressEdge& e : lg.graph.edges) {
                int o = e.roomA == c ? e.roomB : (e.roomB == c ? e.roomA : -1);
                if (o >= 0 && !seen[std::size_t(o)]) {
                    seen[std::size_t(o)] = 1;
                    stack.push_back(o);
                }
            }
        }
        CHECK(std::count(seen.begin(), seen.end(), 1) == std::ptrdiff_t(seen.size()));
        std::set<std::pair<int, int>> fromLinks, fromCells;
        for (const LevelLink& l : lay->links)
            fromLinks.insert({std::min(l.roomA, l.roomB), std::max(l.roomA, l.roomB)});
        bool junction = false;
        for (const ProgressRoom& r : lg.graph.rooms) junction = junction || r.junction;
        for (const ProgressEdge& e : lg.graph.edges)
            if (!lg.graph.rooms[std::size_t(e.roomA)].junction && !lg.graph.rooms[std::size_t(e.roomB)].junction)
                fromCells.insert({std::min(e.roomA, e.roomB), std::max(e.roomA, e.roomB)});
        if (junction) ++junctions;
        if (junction || fromLinks != fromCells) ++differing;
    }
    // the layouts of the rooms method do have corridors that touch a third room or another corridor
    CHECK(differing > 0);
    CHECK(junctions > 0);  // crossings of corridors become junction nodes
}

TEST_CASE("level_progress: generate_progression teaches when the options cannot work") {
    ProgressionOptions o = standard_options();
    o.minRooms = 10;
    o.maxRooms = 5;
    auto r = generate_progression(o, 1);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/maxRooms") != std::string::npos);

    o = standard_options();
    o.keys = -1;
    r = generate_progression(o, 1);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/keys") != std::string::npos);

    // an ability that raises nothing
    o = standard_options();
    o.abilities = {ability("dash", 0, 2, false)};  // 2 units is less than a tile
    r = generate_progression(o, 1);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/abilities/0") != std::string::npos);
    CHECK(r.error().hint.find("opensLocks") != std::string::npos);

    // sizes the layout cannot satisfy
    o = standard_options();
    o.minRooms = 100;
    o.maxRooms = 120;
    o.maxAttempts = 4;
    r = generate_progression(o, 1);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("rooms") != std::string::npos);
    CHECK_FALSE(r.error().hint.empty());

    // more gates than doors
    o = standard_options();
    o.minRooms = 2;
    o.maxRooms = 4;
    o.width = 24;
    o.height = 16;
    o.keys = 20;
    o.maxAttempts = 4;
    r = generate_progression(o, 1);
    REQUIRE_FALSE(r.ok());
    CHECK_FALSE(r.error().hint.empty());

    o = standard_options();
    o.width = 3;
    CHECK_FALSE(generate_progression(o, 1).ok());
}

// ==================================================================================================== progress marks

TEST_CASE("level_progress: the default marks do not collide and name every role") {
    std::vector<ProgressAbility> abilities{ability("doubleJump", 1, 0, false), ability("bombs", 0, 0, true)};
    ProgressMarks m = default_progress_marks(abilities);
    CHECK(m.start == 1);
    CHECK(m.goal == 2);
    CHECK(m.keys.at(1) == 101);
    CHECK(m.locks.at(1) == 201);
    CHECK(m.keys.at(kMaxProgressionGates) == 100 + kMaxProgressionGates);
    CHECK(m.abilityItems.at("doubleJump") == 300);
    CHECK(m.abilityGates.at("bombs") == 401);
    std::set<int> values{m.start, m.goal};
    std::size_t count = 2;
    for (auto& [k, v] : m.keys) values.insert(v), ++count;
    for (auto& [k, v] : m.locks) values.insert(v), ++count;
    for (auto& [k, v] : m.abilityItems) values.insert(v), ++count;
    for (auto& [k, v] : m.abilityGates) values.insert(v), ++count;
    CHECK(values.size() == count);
    // parsing nothing gives the same
    auto p = parse_progress_marks(Json(), abilities);
    REQUIRE(p.ok());
    CHECK(progress_marks_to_json(*p) == progress_marks_to_json(m));
}

TEST_CASE("level_progress: parse_progress_marks overrides one role and finds each role of a value") {
    std::vector<ProgressAbility> abilities{ability("dash", 0, 80, false)};
    auto p = parse_progress_marks(Json::parse(R"({"start":10,"keys":{"2":502},"abilityGates":{"dash":900}})"),
                                  abilities, "/marks");
    REQUIRE_MESSAGE(p.ok(), (p.ok() ? "" : p.error().to_string()));
    CHECK(p->start == 10);
    CHECK(p->keys.at(2) == 502);
    CHECK(p->keys.at(1) == 101);
    auto role = progress_mark_role(*p, 502);
    REQUIRE(role.has_value());
    CHECK(role->kind == ProgressMarkRole::Kind::KeyItem);
    CHECK(role->key == 2);
    role = progress_mark_role(*p, 900);
    REQUIRE(role.has_value());
    CHECK(role->kind == ProgressMarkRole::Kind::AbilityGate);
    CHECK(role->ability == "dash");
    role = progress_mark_role(*p, 2);
    REQUIRE(role.has_value());
    CHECK(role->kind == ProgressMarkRole::Kind::Goal);
    CHECK_FALSE(progress_mark_role(*p, 0).has_value());
    CHECK_FALSE(progress_mark_role(*p, 7).has_value());
    // the JSON form reads back as itself
    auto again = parse_progress_marks(progress_marks_to_json(*p), abilities);
    REQUIRE(again.ok());
    CHECK(progress_marks_to_json(*again) == progress_marks_to_json(*p));
}

TEST_CASE("level_progress: parse_progress_marks teaches, with the JSON pointer of the field") {
    std::vector<ProgressAbility> abilities{ability("doubleJump", 1, 0, false)};
    auto fails = [&](const char* json, const char* pointer, const char* word) {
        auto r = parse_progress_marks(Json::parse(json), abilities, "/marks");
        INFO(json);
        REQUIRE_FALSE(r.ok());
        CHECK_MESSAGE(r.error().message.find(pointer) != std::string::npos, r.error().message);
        CHECK_MESSAGE(r.error().message.find(word) != std::string::npos, r.error().message);
        CHECK_FALSE(r.error().hint.empty());
    };
    fails(R"({"start":0})", "/marks/start", "1 to 65535");
    fails(R"({"goal":65536})", "/marks/goal", "65536");
    fails(R"({"start":"a"})", "/marks/start", "whole number");
    fails(R"({"keys":{"1":2}})", "/marks/keys/1", "goal");  // the goal's default value
    fails(R"({"start":101})", "/marks/start", "key 1");
    fails(R"({"keys":{"1":7},"locks":{"1":7}})", "/marks/locks/1", "key 1");
    fails(R"({"keys":{"33":7}})", "/marks/keys/33", "key id");
    fails(R"({"keys":{"x":7}})", "/marks/keys/x", "key id");
    fails(R"({"abilityItems":{"doublejump":7}})", "/marks/abilityItems/doublejump", "doubleJump");  // did you mean
    fails(R"({"strt":7})", "/marks/strt", "start");
    fails(R"({"keys":5})", "/marks/keys", "object");
    auto notObject = parse_progress_marks(Json::parse("5"), abilities, "/marks");
    REQUIRE_FALSE(notObject.ok());
    CHECK(notObject.error().message.find("/marks") != std::string::npos);
}

TEST_CASE(
    "level_progress: place_progress_marks puts every mark on a floor or door cell of its room or edge, all distinct") {
    for (int setIndex = 0; setIndex < 2; ++setIndex) {
        ProgressionOptions o = standard_options();
        if (setIndex == 1) {
            o.keys = 1;
            o.abilities = {ability("doubleJump", 1, 0, false), ability("bombs", 0, 0, true)};
            o.layout.doors = true;
        }
        for (std::uint64_t seed : {1ull, 2ull, 3ull, 9ull}) {
            INFO("set " << setIndex << " seed " << seed);
            auto gp = generate_progression(o, seed);
            REQUIRE_MESSAGE(gp.ok(), (gp.ok() ? "" : gp.error().to_string()));
            auto pl = place_progress_marks(*gp);
            REQUIRE_MESSAGE(pl.ok(), (pl.ok() ? "" : pl.error().to_string()));
            const LevelLayout& L = gp->layout;
            CHECK(pl->items.size() == gp->graph.items.size());
            CHECK(pl->locks.size() == gp->gates.size());
            std::set<std::pair<int, int>> seen;
            auto in_room = [&](ProgressCell c, int room) {
                const LevelRoom& r = L.rooms[std::size_t(room)];
                return c.x >= r.x && c.x < r.x + r.w && c.y >= r.y && c.y < r.y + r.h;
            };
            auto note = [&](ProgressCell c) { CHECK(seen.insert({c.x, c.y}).second); };
            CHECK(in_room(pl->start, gp->graph.start));
            CHECK(L.at(pl->start.x, pl->start.y) == LevelCell::Floor);
            note(pl->start);
            CHECK(in_room(pl->goal, gp->graph.goal));
            CHECK(L.at(pl->goal.x, pl->goal.y) == LevelCell::Floor);
            note(pl->goal);
            for (std::size_t i = 0; i < pl->items.size(); ++i) {
                CHECK(in_room(pl->items[i], gp->graph.items[i].room));
                CHECK(L.at(pl->items[i].x, pl->items[i].y) == LevelCell::Floor);
                note(pl->items[i]);
            }
            for (std::size_t i = 0; i < pl->locks.size(); ++i) {
                REQUIRE(i < pl->lockCells.size());
                REQUIRE_FALSE(pl->lockCells[i].empty());
                CHECK(pl->lockCells[i].front() == pl->locks[i]);
                const auto& cells = gp->edgeCells[std::size_t(gp->gates[i].edge)];
                for (const ProgressCell c : pl->lockCells[i]) {
                    CHECK(std::find(cells.begin(), cells.end(), c.y * L.width + c.x) != cells.end());
                    CHECK(is_walkable(L.at(c.x, c.y)));
                    CHECK(L.at(c.x, c.y) != LevelCell::Floor);
                    note(c);
                }
            }
            // the same level gets the same cells
            auto again = place_progress_marks(*gp);
            REQUIRE(again.ok());
            CHECK(again->start == pl->start);
            CHECK(again->goal == pl->goal);
            CHECK(again->items == pl->items);
            CHECK(again->locks == pl->locks);
            CHECK(again->lockCells == pl->lockCells);
        }
    }
}

TEST_CASE("level_progress: fixed hashes of generate_progression for two seeds (cross-platform determinism)") {
    // Computed once with this code; CI checks that every platform builds the same graphs.
    auto hash_of = [](const GeneratedProgression& gp) {
        std::uint64_t h = 1469598103934665603ull;
        auto add = [&](std::int64_t v) {
            for (int i = 0; i < 8; ++i) {
                h ^= std::uint64_t(v >> (8 * i)) & 0xffu;
                h *= 1099511628211ull;
            }
        };
        auto add_text = [&](const std::string& s) {
            for (unsigned char c : s) {
                h ^= c;
                h *= 1099511628211ull;
            }
            add(std::int64_t(s.size()));
        };
        for (const ProgressRoom& r : gp.graph.rooms) {
            add(r.x);
            add(r.y);
            add(r.w);
            add(r.h);
            add(r.junction ? 1 : 0);
        }
        for (const ProgressEdge& e : gp.graph.edges) {
            add(e.roomA);
            add(e.roomB);
            add(e.oneWay ? 1 : 0);
            add(int(e.lock.kind));
            add(e.lock.key);
            add_text(e.lock.ability);
            add(e.needJumpHeight);
            add(e.needGap);
        }
        for (const ProgressItem& it : gp.graph.items) {
            add(it.room);
            add(int(it.kind));
            add(it.key);
            add_text(it.ability);
            add(it.consumable ? 1 : 0);
        }
        for (const ProgressGate& g : gp.gates) {
            add(g.edge);
            add(g.item);
            add(g.order);
        }
        for (int r : gp.mainPath) add(r);
        for (int r : gp.report.route) add(r);
        add(gp.graph.start);
        add(gp.graph.goal);
        add(std::int64_t(gp.attemptSeed));
        return h;
    };
    ProgressionOptions o = standard_options();
    o.abilities = {ability("doubleJump", 1, 0, false)};
    auto a = generate_progression(o, 1);
    auto b = generate_progression(o, 2);
    REQUIRE(a.ok());
    REQUIRE(b.ok());
    CHECK(hash_of(*a) == 0x756d8f5758825df2ull);
    CHECK(hash_of(*b) == 0xb725bb7e3f0e5b26ull);
}
