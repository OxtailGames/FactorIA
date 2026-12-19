// Checking a level made of tiles (fa/scene/level_progress_grid.h): the cells of hand-written grids read back into a graph and
// proved, the teaching errors, the caps, and the round trip of every level generate_progression makes.
#include <doctest.h>

#include <algorithm>
#include <cstdint>
#include <set>
#include <string>
#include <vector>

#include "fa/scene/level_progress.h"
#include "fa/scene/level_progress_grid.h"

using namespace fa;
using namespace fa::levelgen;

namespace {

// One character per cell: # wall, . floor, < start (1), > goal (2), a key 1 (101), b key 2 (102), A door of key 1 (201),
// B door of key 2 (202), + the item of ability 0 (300), = its gate (400), x a value no mark uses (999), k a key 1 on a wall.
ProgressGrid grid_of(const std::vector<std::string>& rows) {
    ProgressGrid g;
    g.height = int(rows.size());
    g.width = int(rows.front().size());
    for (const std::string& row : rows) {
        REQUIRE(int(row.size()) == g.width);
        for (char c : row) {
            int logic = 0;
            switch (c) {
                case '<': logic = 1; break;
                case '>': logic = 2; break;
                case 'a': logic = 101; break;
                case 'b': logic = 102; break;
                case 'A': logic = 201; break;
                case 'B': logic = 202; break;
                case '+': logic = 300; break;
                case '=': logic = 400; break;
                case 'x': logic = 999; break;
                case 'k': logic = 101; break;
                default: break;
            }
            g.blocked.push_back(c == '#' || c == 'k' ? 1 : 0);
            g.logic.push_back(logic);
        }
    }
    return g;
}

ProgressAbility make_ability(const char* name, int air, bool locks) {
    ProgressAbility a;
    a.name = name;
    if (air) a.addAirJumps = air;
    a.opensLocks = locks;
    return a;
}

struct Checked {
    ExtractedProgression ex;
    ProgressReport report;
    std::vector<int> unneeded;
};

Checked check(const ProgressGrid& grid, const std::vector<ProgressAbility>& abilities = {}, bool consumable = false) {
    auto marks = parse_progress_marks(Json(), abilities);
    REQUIRE(marks.ok());
    ExtractOptions o;
    o.consumableKeys = consumable;
    auto ex = extract_progress_graph(grid, *marks, abilities, o);
    REQUIRE_MESSAGE(ex.ok(), (ex.ok() ? "" : ex.error().message));
    Checked out;
    out.ex = std::move(*ex);
    auto rp = prove_extracted(out.ex, MovementModel{});
    REQUIRE_MESSAGE(rp.ok(), (rp.ok() ? "" : rp.error().message));
    out.report = std::move(*rp);
    auto un = unneeded_extracted(out.ex, MovementModel{});
    REQUIRE(un.ok());
    out.unneeded = std::move(*un);
    return out;
}

Error check_error(const ProgressGrid& grid, const std::vector<ProgressAbility>& abilities = {}) {
    auto marks = parse_progress_marks(Json(), abilities);
    REQUIRE(marks.ok());
    auto ex = extract_progress_graph(grid, *marks, abilities);
    REQUIRE_FALSE(ex.ok());
    return ex.error();
}

bool has(const std::string& s, const std::string& n) { return s.find(n) != std::string::npos; }

const GridProblem* problem(const ExtractedProgression& ex, const char* kind) {
    for (const GridProblem& p : ex.problems)
        if (p.kind == kind) return &p;
    return nullptr;
}

}  // namespace

TEST_CASE("level_progress_grid: a key and its door in a corridor make two rooms, one locked edge and a proven level") {
    Checked c = check(grid_of({"###########",  //
                               "#<.a.A..>.#",  //
                               "###########"}));
    REQUIRE(c.ex.graph.rooms.size() == 2);
    REQUIRE(c.ex.graph.edges.size() == 1);
    REQUIRE(c.ex.graph.items.size() == 1);
    CHECK(c.ex.graph.start == 0);
    CHECK(c.ex.graph.goal == 1);
    CHECK(c.ex.graph.edges[0].lock.kind == LockKind::Key);
    CHECK(c.ex.graph.edges[0].lock.key == 1);
    CHECK(c.ex.graph.items[0].room == 0);
    CHECK(c.ex.edgeCells[0].size() == 1);
    CHECK(c.ex.edgeCells[0][0] == ProgressCell{5, 1});
    CHECK(c.ex.itemCells[0] == ProgressCell{3, 1});
    CHECK(c.ex.startCell == ProgressCell{1, 1});
    CHECK(c.ex.goalCell == ProgressCell{8, 1});
    CHECK(c.ex.problems.empty());
    CHECK(c.report.solvable);
    CHECK(c.report.exhaustive);
    CHECK(c.report.traps.empty());
    CHECK(c.report.criticalPath == std::vector<int>{0, 1});
    CHECK(c.unneeded.empty());
}

TEST_CASE("level_progress_grid: a key behind its own door is a blocked door the proof explains") {
    Checked c = check(grid_of({"###########",  //
                               "#<..A.a.>.#",  //
                               "###########"}));
    CHECK_FALSE(c.report.solvable);
    REQUIRE_FALSE(c.report.problems.empty());
    CHECK(c.report.problems.front().kind == "blocked_door");
}

TEST_CASE("level_progress_grid: a corridor wider than its lock is walked around, and the check says so") {
    // The door is marked on one of two cells across the corridor: the cells on both sides are one room.
    Checked c = check(grid_of({"###########",  //
                               "#<.a.A..>.#",  //
                               "#.........#",  //
                               "###########"}));
    CHECK(c.ex.graph.rooms.size() == 1);
    CHECK(c.ex.graph.edges.empty());
    const GridProblem* p = problem(c.ex, "gate_one_side");
    REQUIRE(p != nullptr);
    CHECK(p->cells == std::vector<ProgressCell>{ProgressCell{5, 1}});
    CHECK(has(p->message, "(5,1)"));
    CHECK(has(p->message, "walked around"));
    CHECK_FALSE(p->hint.empty());
    CHECK(c.report.solvable);
    CHECK(c.unneeded == std::vector<int>{0});  // the key opens nothing

    // Marking every cell across the width closes it: the cells that touch are one door.
    Checked closed = check(grid_of({"###########",  //
                                    "#<.a.A..>.#",  //
                                    "#....A....#",  //
                                    "###########"}));
    CHECK(closed.ex.graph.rooms.size() == 2);
    REQUIRE(closed.ex.graph.edges.size() == 1);
    CHECK(closed.ex.edgeCells[0].size() == 2);
    CHECK(closed.ex.problems.empty());
    CHECK(closed.unneeded.empty());
    CHECK(closed.report.solvable);
}

TEST_CASE("level_progress_grid: a gate with no side, one side or many sides is reported with its cells") {
    // a door with a wall behind it
    Checked one = check(grid_of({"#########",  //
                                 "#<.aA#>.#",  //
                                 "#########"}));
    CHECK(problem(one.ex, "gate_one_side") != nullptr);
    CHECK_FALSE(one.report.solvable);
    // surrounded by walls
    Checked none = check(grid_of({"#########",  //
                                  "#<.a.>#A#",  //
                                  "#########"}));
    const GridProblem* walled = problem(none.ex, "gate_no_side");
    REQUIRE(walled != nullptr);
    CHECK(has(walled->message, "(7,1)"));
    // a door that joins three areas is a door between every pair of them
    Checked many = check(grid_of({"#######",  //
                                  "###>###",  //
                                  "#<.A.a#",  //
                                  "#######"}));
    const GridProblem* three = problem(many.ex, "gate_many_sides");
    REQUIRE(three != nullptr);
    CHECK(many.ex.graph.edges.size() == 3);
    CHECK(three->cellCount == 1);
}

TEST_CASE("level_progress_grid: a missing start or goal, and a mark on a wall, are errors that name the cell") {
    Error noGoal = check_error(grid_of({"#######", "#<.a.A#", "#######"}));
    CHECK(has(noGoal.message, "no goal"));
    CHECK(has(noGoal.message, "value 2"));
    CHECK_FALSE(noGoal.hint.empty());
    Error noStart = check_error(grid_of({"#######", "#..>..#", "#######"}));
    CHECK(has(noStart.message, "no start"));
    CHECK(has(noStart.hint, "marks.start"));
    // the typo is named
    Error typo = check_error(grid_of({"#######", "#x.>..#", "#######"}));
    CHECK(has(typo.message, "no start"));
    CHECK(has(typo.hint, "999"));
    Error wall = check_error(grid_of({"#######", "#<.>.k#", "#######"}));
    CHECK(has(wall.message, "key 1"));
    CHECK(has(wall.message, "(5,1)"));
    CHECK(has(wall.message, "blocks movement"));
    CHECK_FALSE(wall.hint.empty());
    // two starts in different rooms
    Error two = check_error(grid_of({"#########", "#<.A.<.>#", "#########"}));
    CHECK(has(two.message, "start"));
    CHECK(has(two.message, "(1,1)"));
    CHECK(has(two.message, "(5,1)"));
    // wrong sizes
    ProgressGrid broken = grid_of({"###", "#<>", "###"});
    broken.logic.pop_back();
    CHECK(has(check_error(broken).message, "entries"));
}

TEST_CASE("level_progress_grid: a value no mark uses is listed and ignored, areas with nothing in them are left out") {
    Checked c = check(grid_of({"#########",  //
                               "#<.x.>#.#",  //
                               "#########"}));
    CHECK(c.report.solvable);
    const GridProblem* p = problem(c.ex, "unknown_mark");
    REQUIRE(p != nullptr);
    CHECK(has(p->message, "999"));
    CHECK(has(p->message, "(3,1)"));
    REQUIRE(c.ex.notes.size() == 1);
    CHECK(has(c.ex.notes[0], "1 walkable area"));
    CHECK(c.ex.graph.rooms.size() == 1);
}

TEST_CASE("level_progress_grid: a consumable key spent on the wrong door is a trap, an ordinary key is not") {
    const ProgressGrid g = grid_of({"############",  //
                                    "#..A.<a.A.>#",  //
                                    "############"});
    Checked reusable = check(g);
    CHECK(reusable.report.solvable);
    CHECK(reusable.report.traps.empty());
    Checked used = check(g, {}, true);
    CHECK(used.report.solvable);
    CHECK_FALSE(used.report.traps.empty());
    REQUIRE(used.ex.graph.items.size() == 1);
    CHECK(used.ex.graph.items[0].consumable);
}

TEST_CASE("level_progress_grid: an ability gate is passable once the ability is held, movement ability or lock") {
    const ProgressGrid g = grid_of({"###########",  //
                                    "#<.+.=..>.#",  //
                                    "###########"});
    for (bool locks : {true, false}) {
        INFO("opensLocks " << locks);
        Checked c = check(g, {make_ability("dash", locks ? 0 : 1, locks)});
        REQUIRE(c.ex.graph.edges.size() == 1);
        CHECK(c.ex.graph.edges[0].lock.kind == LockKind::Ability);
        CHECK(c.ex.graph.edges[0].lock.ability == "dash");
        REQUIRE(c.ex.abilities.size() == 1);
        CHECK(c.ex.abilities[0].opensLocks);  // the proof needs it to open the lock
        CHECK(c.report.solvable);
        CHECK(c.unneeded.empty());
    }
    // the ability behind its own gate is unreachable
    Checked behind = check(grid_of({"###########", "#<..=.+.>.#", "###########"}), {make_ability("dash", 1, false)});
    CHECK_FALSE(behind.report.solvable);
}

TEST_CASE("level_progress_grid: the same grid gives the same graph and proof, in every run") {
    const ProgressGrid g = grid_of({"#############",  //
                                    "#<.a.A..B.>.#",  //
                                    "#..x.A..B...#",  //
                                    "#############"});
    Checked a = check(g), b = check(g);
    CHECK(progress_report_to_json(a.report) == progress_report_to_json(b.report));
    CHECK(a.ex.edgeCells == b.ex.edgeCells);
    CHECK(a.ex.roomCell == b.ex.roomCell);
    CHECK(a.ex.graph.rooms.size() == b.ex.graph.rooms.size());
    CHECK(a.ex.graph.edges.size() == b.ex.graph.edges.size());
    // rooms are numbered by their first cell, row-major
    for (std::size_t i = 1; i < a.ex.roomCell.size(); ++i) {
        const ProgressCell p = a.ex.roomCell[i - 1], q = a.ex.roomCell[i];
        CHECK((p.y < q.y || (p.y == q.y && p.x < q.x)));
    }
}

TEST_CASE("level_progress_grid: more rooms, items or doors than the caps is an error that says how many") {
    // 300 rooms in a row, each pair divided by a door
    std::string row = "<";
    for (int i = 0; i < 299; ++i) row += "A.";
    row.back() = '>';
    ProgressGrid many = grid_of({row});
    Error e = check_error(many);
    CHECK(has(e.message, std::to_string(300)));
    CHECK(has(e.message, std::to_string(kMaxProgressRooms)));
    CHECK_FALSE(e.hint.empty());

    std::string keys = "<>";
    for (int i = 0; i < kMaxProgressItems + 1; ++i) keys += "a";
    Error items = check_error(grid_of({keys}));
    CHECK(has(items.message, std::to_string(kMaxProgressItems + 1)));
    CHECK(has(items.message, std::to_string(kMaxProgressItems)));
}

TEST_CASE("level_progress_grid: movement and abilities are read with the pointer of every mistake") {
    auto mv = parse_movement_json(Json::parse(R"({"tileSize":16,"airJumps":1})"));
    REQUIRE(mv.ok());
    CHECK(mv->airJumps == 1);
    CHECK(mv->tileSize == 16.0);
    auto none = parse_movement_json(Json());
    REQUIRE(none.ok());
    CHECK(none->gravity == MovementModel{}.gravity);
    auto typo = parse_movement_json(Json::parse(R"({"tileSise":16})"), "/movement");
    REQUIRE_FALSE(typo.ok());
    CHECK(has(typo.error().message, "'/movement/tileSise'"));
    CHECK(has(typo.error().message, "tileSize"));
    auto text = parse_movement_json(Json::parse(R"({"gravity":"strong"})"));
    REQUIRE_FALSE(text.ok());
    CHECK(has(text.error().message, "'/movement/gravity' must be a number"));
    auto notObject = parse_movement_json(Json::parse("5"));
    REQUIRE_FALSE(notObject.ok());
    CHECK(has(notObject.error().message, "'/movement' must be an object"));

    auto ab =
        parse_abilities_json(Json::parse(R"([{"name":"dash","dashDistance":120},{"name":"bombs","opensLocks":true}])"));
    REQUIRE(ab.ok());
    REQUIRE(ab->size() == 2);
    CHECK((*ab)[0].dashDistance == 120.0);
    CHECK((*ab)[1].opensLocks);
    auto noName = parse_abilities_json(Json::parse(R"([{"addAirJumps":1}])"));
    REQUIRE_FALSE(noName.ok());
    CHECK(has(noName.error().message, "'/abilities/0/name'"));
    auto bad = parse_abilities_json(Json::parse(R"([{"name":"a","addAirJumps":"two"}])"));
    REQUIRE_FALSE(bad.ok());
    CHECK(has(bad.error().message, "'/abilities/0/addAirJumps' must be a whole number"));
    CHECK_FALSE(parse_abilities_json(Json::parse("{}")).ok());
}

TEST_CASE("level_progress_grid: only the key ids a level has reserve their default values") {
    // start 105 is the default of key 5: with 2 keys it is free, with all 32 it collides
    const Json marks = Json::parse(R"({"start":105})");
    auto all = parse_progress_marks(marks, {}, "/marks");
    REQUIRE_FALSE(all.ok());
    CHECK(has(all.error().message, "/marks/start"));
    auto two = parse_progress_marks(marks, {}, "/marks", 2);
    REQUIRE(two.ok());
    CHECK(two->start == 105);
    CHECK(two->keys.size() == 2);
    CHECK(two->locks.size() == 2);
    CHECK(progress_mark_role(*two, 105)->kind == ProgressMarkRole::Kind::Start);
    // and with a key that does exist the collision is still found
    auto clash = parse_progress_marks(Json::parse(R"({"goal":102})"), {}, "/marks", 2);
    REQUIRE_FALSE(clash.ok());
    // no keys: nothing is reserved
    auto zero = parse_progress_marks(Json::parse(R"({"start":101,"goal":201})"), {}, "/marks", 0);
    REQUIRE(zero.ok());
    CHECK(zero->keys.empty());
}

namespace {

// The cells of a generated level read back like level.generate_progression writes them: walls block, the marks go to `logic`.
ProgressGrid grid_of_generated(const GeneratedProgression& gp, const ProgressPlacement& placed,
                               const ProgressMarks& marks) {
    ProgressGrid g;
    g.width = gp.layout.width;
    g.height = gp.layout.height;
    for (LevelCell c : gp.layout.cells) g.blocked.push_back(c == LevelCell::Wall ? 1 : 0);
    g.logic.assign(gp.layout.cells.size(), 0);
    auto put = [&](ProgressCell c, int value) {
        g.logic[std::size_t(c.y) * std::size_t(g.width) + std::size_t(c.x)] = value;
    };
    put(placed.start, marks.start);
    put(placed.goal, marks.goal);
    for (std::size_t i = 0; i < gp.graph.items.size(); ++i) {
        const ProgressItem& it = gp.graph.items[i];
        put(placed.items[i], it.kind == ItemKind::Key ? marks.keys.at(it.key) : marks.abilityItems.at(it.ability));
    }
    for (std::size_t i = 0; i < gp.gates.size(); ++i) {
        const ProgressItem& it = gp.graph.items[std::size_t(gp.gates[i].item)];
        for (ProgressCell c : placed.lockCells[i])
            put(c, it.kind == ItemKind::Key ? marks.locks.at(it.key) : marks.abilityGates.at(it.ability));
    }
    return g;
}

}  // namespace

TEST_CASE(
    "level_progress_grid: every level generate_progression makes checks as solvable and trap free with no problem") {
    for (int set = 0; set < 4; ++set) {
        ProgressionOptions o;
        o.keys = 2;
        if (set == 1) {
            o.keys = 1;
            o.abilities = {make_ability("doubleJump", 1, false), make_ability("bombs", 0, true)};
        }
        if (set == 2) {
            o.keys = 3;
            o.consumableKeys = true;
            o.layout.doors = true;
        }
        if (set == 3) {
            o.keys = 1;
            o.abilities = {make_ability("bombs", 0, true)};
            o.layout.doors = true;
            o.sideBranchChance = 1.0;
        }
        for (std::uint64_t seed : {1ull, 2ull, 3ull}) {
            INFO("set " << set << " seed " << seed);
            auto gp = generate_progression(o, seed);
            REQUIRE_MESSAGE(gp.ok(), (gp.ok() ? "" : gp.error().to_string()));
            auto placed = place_progress_marks(*gp);
            REQUIRE(placed.ok());
            auto marks = parse_progress_marks(Json(), o.abilities, "/marks", o.keys);
            REQUIRE(marks.ok());
            const ProgressGrid grid = grid_of_generated(*gp, *placed, *marks);
            ExtractOptions eo;
            eo.consumableKeys = o.consumableKeys;
            auto ex = extract_progress_graph(grid, *marks, o.abilities, eo);
            REQUIRE_MESSAGE(ex.ok(), (ex.ok() ? "" : ex.error().message));
            for (const GridProblem& p : ex->problems) MESSAGE(p.kind << ": " << p.message);
            CHECK(ex->problems.empty());
            CHECK(ex->notes.empty());
            CHECK(ex->graph.items.size() == gp->graph.items.size());
            auto rp = prove_extracted(*ex, o.movement, o.prove);
            REQUIRE(rp.ok());
            CHECK(rp->solvable);
            CHECK(rp->exhaustive);
            CHECK(rp->traps.empty());
            CHECK(rp->problems.empty());
            auto spare = unneeded_extracted(*ex, o.movement, o.prove);
            REQUIRE(spare.ok());
            CHECK(spare->empty());
        }
    }
}

TEST_CASE("level_progress_grid: two gates of different values with no floor between them say so in the message") {
    // the door of key 1 touches only the door of key 2 on its right: it reads one area (the left) and names the neighbour
    Checked c = check(grid_of({"###########",  //
                               "#<.aAB.>..#",  //
                               "###########"}));
    const GridProblem* one = problem(c.ex, "gate_one_side");
    REQUIRE(one != nullptr);
    CHECK(one->cells == std::vector<ProgressCell>{ProgressCell{4, 1}});
    CHECK(has(one->message, "next to a gate of another value at (5,1)"));
}

// Every level generate_progression makes, with corridors of one to three cells and with loops, reads back as the level it
// proved: the locks close their passages in the cells (a lock cell where corridors cross, or one a path goes around, would be a
// door that is walked around, a gate that touches three areas or an item that nothing needs).
TEST_CASE(
    "level_progress_grid: a sweep of seeds, corridor widths and loops: every generated level checks with no problem") {
    int made = 0, tried = 0, wider = 0;
    for (int corridorWidth : {1, 2, 3})
        for (double loops : {0.0, 0.5})
            for (std::uint64_t seed = 1; seed <= 25; ++seed) {
                ProgressionOptions o;
                o.keys = 3;
                o.layout.corridorWidth = corridorWidth;
                o.layout.loops = loops;
                o.layout.doors = (seed % 2) == 0;
                o.maxAttempts = 16;
                INFO("corridorWidth " << corridorWidth << " loops " << loops << " seed " << seed);
                ++tried;
                auto gp = generate_progression(o, seed);
                if (!gp.ok())
                    continue;  // a level the options cannot make is reported by the generator, not by the check
                ++made;
                auto placed = place_progress_marks(*gp);
                REQUIRE_MESSAGE(placed.ok(), (placed.ok() ? "" : placed.error().message));
                for (const auto& cells : placed->lockCells) wider += cells.size() > 1;
                auto marks = parse_progress_marks(Json(), {}, "/marks", o.keys);
                REQUIRE(marks.ok());
                const ProgressGrid grid = grid_of_generated(*gp, *placed, *marks);
                auto ex = extract_progress_graph(grid, *marks, {}, {});
                REQUIRE_MESSAGE(ex.ok(), (ex.ok() ? "" : ex.error().message));
                for (const GridProblem& p : ex->problems) MESSAGE(p.kind << ": " << p.message);
                CHECK(ex->problems.empty());
                auto rp = prove_extracted(*ex, o.movement, o.prove);
                REQUIRE(rp.ok());
                CHECK(rp->solvable);
                CHECK(rp->exhaustive);
                CHECK(rp->traps.empty());
                CHECK(rp->problems.empty());
                auto spare = unneeded_extracted(*ex, o.movement, o.prove);
                REQUIRE(spare.ok());
                CHECK(spare->empty());
            }
    MESSAGE("sweep: " << made << " of " << tried << " levels made, " << wider << " gates of several cells");
    CHECK(made >= tried / 2);
}
