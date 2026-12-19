// level.check_progression: proves a level made of tiles the way level.generate_progression proves its own levels (M103.3c). The
// Tilemap's tiles say what blocks movement, its `logic` layer holds the progress marks (start, goal, keys, doors, abilities); the
// pure reader of fa/scene/level_progress_grid.h turns them into a ProgressGraph and prove_progression() searches it. It reads: the
// scene is loaded into a scratch world (or the open world is read) and nothing is changed.
#include <algorithm>
#include <cstdint>
#include <optional>
#include <set>
#include <string>
#include <vector>

#include "authoring_internal.h"
#include "fa/core/capability.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/scene/components.h"
#include "fa/scene/level_progress.h"
#include "fa/scene/level_progress_grid.h"
#include "fa/scene/serialize.h"
#include "fa/scene/tilemap.h"
#include "fa/scene/world.h"

namespace fa {

namespace {

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

[[noreturn]] void bad(const std::string& message, const std::string& hint = {}) {
    throw CommandError("invalid_argument", message, hint);
}

// At most 64 cells of a long gate are listed; `cellCount` says how many there are.
constexpr std::size_t kMaxListedCells = 64;

Json cell_json(levelgen::ProgressCell c) { return Json::array({c.x, c.y}); }

Json cells_json(const std::vector<levelgen::ProgressCell>& cells) {
    Json a = Json::array();
    for (std::size_t i = 0; i < cells.size() && i < kMaxListedCells; ++i) a.push_back(cell_json(cells[i]));
    return a;
}

std::string cell_text(levelgen::ProgressCell c) { return "(" + std::to_string(c.x) + "," + std::to_string(c.y) + ")"; }

// The world to read: the open one, or a scratch one loaded from a project scene file (same rules as crowd.budget).
World& read_world(const Json& a, Engine::Impl& I, World& scratch, std::string& source) {
    if (!a.contains("scene") || a["scene"].is_null()) {
        source = "open world";
        return I.world;
    }
    if (!a["scene"].is_string())
        bad("'/scene' must be a project path, got " + describe_json_value(a["scene"]),
            "Use a path such as scenes/level1.scene.json.");
    auto scenePath = fs::normalize_checked(a["scene"].get<std::string>());
    if (!scenePath.ok() || fs::is_absolute(scenePath.value()))
        bad("'/scene' '" + a["scene"].get<std::string>() + "' is not a project-relative path.",
            "Use a path such as scenes/level1.scene.json.");
    auto text = fs::read_text(scenePath.value());
    if (!text.ok())
        throw CommandError("not_found", "Cannot read scene '" + scenePath.value() + "': " + text.error().message,
                           text.error().hint);
    auto parsed = parse_json(text.value(), scenePath.value());
    if (!parsed.ok()) throw CommandError("invalid_argument", parsed.error().message, parsed.error().hint);
    LoadReport report = load_scene(scratch, parsed.value(), scenePath.value());
    if (report.error_count() > 0) {
        std::string detail;
        std::size_t shown = 0;
        for (const LoadMessage& m : report.messages)
            if (m.severity == LoadMessage::Severity::Error && ++shown <= 5) detail += "\n  " + m.to_string();
        throw CommandError("invalid_argument",
                           "Cannot check '" + scenePath.value() + "': it has " + std::to_string(report.error_count()) +
                               " load error(s):" + detail,
                           "Fix the file first (project.validate lists every problem with its JSON pointer).");
    }
    source = scenePath.value();
    return scratch;
}

// The Tilemap to check: `entity` (an id or a name), else the only one of the scene.
Entity pick_tilemap(World& world, const Json& a) {
    std::vector<Entity> all;
    std::string listed;
    world.each<Tilemap>([&](Entity e, Tilemap&) {
        all.push_back(e);
        if (all.size() <= 8) listed += (listed.empty() ? "" : ", ") + world.id_of(e);
    });
    if (all.size() > 8) listed += " and " + std::to_string(all.size() - 8) + " more";
    if (a.contains("entity") && !a["entity"].is_null()) {
        if (!a["entity"].is_string())
            bad("'/entity' must be the id or the name of an entity with a Tilemap, got " +
                    describe_json_value(a["entity"]),
                all.empty() ? "The scene has no Tilemap." : "The Tilemaps of this scene: " + listed + ".");
        const std::string name = a["entity"].get<std::string>();
        const Entity e = world.find(name);
        if (!world.alive(e))
            throw CommandError("not_found", "'/entity': no entity has the id or name '" + name + "'",
                               all.empty() ? "The scene has no Tilemap."
                                           : "The Tilemaps of this scene: " + listed + ".");
        if (!world.get<Tilemap>(e))
            bad("'/entity': '" + name + "' has no Tilemap component",
                all.empty() ? "The scene has no Tilemap." : "The Tilemaps of this scene: " + listed + ".");
        return e;
    }
    if (all.empty())
        bad("The scene has no entity with a Tilemap, so there is no level to check",
            "Give `scene` a project scene file that has one (scene.place_ascii or level.generate_progression `into` "
            "make it).");
    if (all.size() > 1)
        bad("The scene has " + std::to_string(all.size()) + " Tilemaps (" + listed + "): which one is the level?",
            "Pass `entity` with the id or name of the one to check.");
    return all.front();
}

Json progression_json(const Json& a, Engine::Impl& I) {
    // ---- the arguments, each error with its JSON pointer
    levelgen::MovementModel movement;
    {
        auto mv = levelgen::parse_movement_json(a.contains("movement") ? a["movement"] : Json(), "/movement");
        if (!mv.ok()) bad(mv.error().message, mv.error().hint);
        movement = *mv;
        if (auto v = levelgen::validate_movement(movement); !v.ok()) {
            // "movement model: gravity is 0 ..." -> "'/movement/gravity': gravity is 0 ..."
            const std::string head = "movement model: ";
            std::string m = v.error().message;
            if (m.rfind(head, 0) == 0) m = m.substr(head.size());
            bad("'/movement/" + m.substr(0, m.find(' ')) + "': " + m, v.error().hint);
        }
    }
    auto abilities = levelgen::parse_abilities_json(a.contains("abilities") ? a["abilities"] : Json(), "/abilities");
    if (!abilities.ok()) bad(abilities.error().message, abilities.error().hint);
    if (auto v = levelgen::validate_abilities(*abilities); !v.ok()) bad(v.error().message, v.error().hint);

    int keyCount = levelgen::kMaxProgressionGates;
    if (a.contains("keys") && !a["keys"].is_null()) {
        if (!a["keys"].is_number_integer() || a["keys"].get<long long>() < 0 ||
            a["keys"].get<long long>() > levelgen::kMaxProgressionGates)
            bad("'/keys' must be a whole number from 0 to " + std::to_string(levelgen::kMaxProgressionGates) +
                    ", got " + describe_json_value(a["keys"]),
                "It is how many key ids the level has: only their default mark values (100 + k, 200 + k) are reserved. "
                "Lower it when your start or goal value equals the default of a key you do not use.");
        keyCount = int(a["keys"].get<long long>());
    }
    auto marks =
        levelgen::parse_progress_marks(a.contains("marks") ? a["marks"] : Json(), *abilities, "/marks", keyCount);
    if (!marks.ok()) bad(marks.error().message, marks.error().hint);

    levelgen::ExtractOptions extractOptions;
    if (a.contains("consumableKeys") && !a["consumableKeys"].is_null()) {
        if (!a["consumableKeys"].is_boolean())
            bad("'/consumableKeys' must be true or false, got " + describe_json_value(a["consumableKeys"]),
                "true: a key opens one door and is used up.");
        extractOptions.consumableKeys = a["consumableKeys"].get<bool>();
    }
    levelgen::ProveOptions prove;
    if (a.contains("maxStates") && !a["maxStates"].is_null()) {
        if (!a["maxStates"].is_number_integer() || a["maxStates"].get<long long>() < 1 ||
            a["maxStates"].get<long long>() > levelgen::kMaxProveStates)
            bad("'/maxStates' must be a whole number from 1 to " + std::to_string(levelgen::kMaxProveStates) +
                    ", got " + describe_json_value(a["maxStates"]),
                "The proof stops after this many states (a work count, default 200000).");
        prove.maxStates = a["maxStates"].get<long long>();
    }
    std::optional<std::vector<int>> blockingArg;
    if (a.contains("blocking") && !a["blocking"].is_null()) {
        const Json& list = a["blocking"];
        if (!list.is_array())
            bad("'/blocking' must be an array of tile indices, got " + describe_json_value(list),
                "Example: \"blocking\": [0, 3] (-1 is an empty cell). Leave it out for the Tilemap's solidTiles.");
        std::vector<int> v;
        for (std::size_t i = 0; i < list.size(); ++i) {
            if (!list[i].is_number_integer() || list[i].get<long long>() < -1 ||
                list[i].get<long long>() > 1'000'000'000)
                bad("'/blocking/" + std::to_string(i) +
                        "' must be a tile index (a whole number, -1 for an empty cell), got " +
                        describe_json_value(list[i]),
                    "Example: \"blocking\": [0, 3].");
            v.push_back(int(list[i].get<long long>()));
        }
        blockingArg = std::move(v);
    }

    // ---- the Tilemap
    World scratch;
    std::string source;
    World& world = read_world(a, I, scratch, source);
    const Entity entity = pick_tilemap(world, a);
    const Tilemap& tm = *world.get<Tilemap>(entity);
    const std::string entityId = world.id_of(entity);
    const TilemapSize size = tilemap_size(tm);
    if (size.empty() || !tilemap_cells_ok(size))
        throw CommandError("invalid_level",
                           "Tilemap '" + entityId + "' has no tiles (width " + std::to_string(size.width) +
                               ", height " + std::to_string(size.height) + ")",
                           "Make the level first: level.generate_progression `into` writes tiles and marks.");
    if (tm.logic.empty())
        throw CommandError(
            "invalid_level",
            "Tilemap '" + entityId + "' has no logic layer, and the marks (start, goal, keys, doors...) live there",
            "Write them: level.generate_progression `into` the Tilemap does, or set `logic` with "
            "scene.set_component (integers, 0 = nothing; the defaults are start 1, goal 2, key k 100 + k, "
            "its door 200 + k).");
    std::vector<int> blocking;
    if (blockingArg) {
        blocking = *blockingArg;
    } else if (tm.solidTiles.is_array()) {
        for (const Json& t : tm.solidTiles)
            if (t.is_number_integer() && t.get<long long>() >= 0 && t.get<long long>() <= 1'000'000'000)
                blocking.push_back(int(t.get<long long>()));
    }
    std::sort(blocking.begin(), blocking.end());
    blocking.erase(std::unique(blocking.begin(), blocking.end()), blocking.end());
    if (blocking.empty())
        throw CommandError(
            "invalid_level",
            "Nothing blocks movement in Tilemap '" + entityId +
                "': its solidTiles is empty, so the whole "
                "level would be one room",
            "Pass `blocking` with the tile indices of the walls (for a level made by "
            "level.generate_progression with the default legend: [0]), or fill the Tilemap's solidTiles.");

    levelgen::ProgressGrid grid;
    grid.width = size.width;
    grid.height = size.height;
    const std::size_t cells = std::size_t(size.width) * std::size_t(size.height);
    grid.blocked.assign(cells, 0);
    grid.logic.assign(cells, 0);
    for (int y = 0; y < size.height; ++y)
        for (int x = 0; x < size.width; ++x) {
            const std::size_t i = std::size_t(y) * std::size_t(size.width) + std::size_t(x);
            const int tile = tile_index(tilemap_tile_at(tm, size, x, y));
            grid.blocked[i] = std::binary_search(blocking.begin(), blocking.end(), tile) ? 1 : 0;
            grid.logic[i] = tilemap_logic_at(tm, size, x, y);
        }

    // ---- read, prove
    auto extracted = levelgen::extract_progress_graph(grid, *marks, *abilities, extractOptions);
    if (!extracted.ok())
        throw CommandError("invalid_level", "Tilemap '" + entityId + "': " + extracted.error().message,
                           extracted.error().hint);
    const levelgen::ExtractedProgression& ex = *extracted;
    auto report = levelgen::prove_extracted(ex, movement, prove);
    if (!report.ok()) throw CommandError("invalid_level", report.error().message, report.error().hint);
    const levelgen::ProgressReport& rp = *report;
    std::vector<int> unneeded;
    if (rp.solvable) {
        auto spare = levelgen::unneeded_extracted(ex, movement, prove);
        if (!spare.ok()) throw CommandError("invalid_level", spare.error().message, spare.error().hint);
        unneeded = std::move(*spare);
    }

    // ---- the answer
    const levelgen::ProgressGraph& g = ex.graph;
    Json out = Json::object();
    out["source"] = source;
    out["entity"] = entityId;
    out["width"] = size.width;
    out["height"] = size.height;
    out["solvable"] = rp.solvable;
    out["trapFree"] = rp.exhaustive && rp.traps.empty();
    out["marks"] = levelgen::progress_marks_to_json(*marks);
    out["start"] = Json::object({{"room", g.start}, {"cell", cell_json(ex.startCell)}, {"value", marks->start}});
    out["goal"] = Json::object({{"room", g.goal}, {"cell", cell_json(ex.goalCell)}, {"value", marks->goal}});

    Json rooms = Json::array();
    for (const levelgen::ProgressRoom& r : g.rooms) {
        Json j = Json::object({{"id", r.id},
                               {"x", r.x},
                               {"y", r.y},
                               {"w", r.w},
                               {"h", r.h},
                               {"cells", ex.roomCells[std::size_t(r.id)]},
                               {"firstCell", cell_json(ex.roomCell[std::size_t(r.id)])}});
        if (r.id == g.start) j["tag"] = "start";
        if (r.id == g.goal) j["tag"] = j.contains("tag") ? "start and goal" : "goal";
        rooms.push_back(j);
    }
    out["rooms"] = rooms;
    Json edges = Json::array();
    for (std::size_t i = 0; i < g.edges.size(); ++i) {
        const levelgen::ProgressEdge& e = g.edges[i];
        Json j = Json::object({{"id", int(i)}, {"from", e.roomA}, {"to", e.roomB}, {"value", ex.edgeValue[i]}});
        if (e.lock.kind == levelgen::LockKind::Key) j["lock"] = Json::object({{"key", e.lock.key}});
        if (e.lock.kind == levelgen::LockKind::Ability) j["lock"] = Json::object({{"ability", e.lock.ability}});
        j["tag"] = e.tag;
        j["cellCount"] = int(ex.edgeCells[i].size());
        j["cells"] = cells_json(ex.edgeCells[i]);
        edges.push_back(j);
    }
    out["edges"] = edges;
    Json items = Json::array();
    for (std::size_t i = 0; i < g.items.size(); ++i) {
        const levelgen::ProgressItem& it = g.items[i];
        Json j = Json::object({{"id", int(i)}, {"kind", it.kind == levelgen::ItemKind::Key ? "key" : "ability"}});
        if (it.kind == levelgen::ItemKind::Key) {
            j["key"] = it.key;
            j["consumable"] = it.consumable;
        } else {
            j["ability"] = it.ability;
        }
        j["room"] = it.room;
        j["cell"] = cell_json(ex.itemCells[i]);
        j["value"] = ex.itemValue[i];
        items.push_back(j);
    }
    out["items"] = items;

    Json problems = Json::array();
    for (const levelgen::GridProblem& p : ex.problems) {
        Json j = Json::object({{"kind", p.kind}, {"severity", "warning"}, {"message", p.message}, {"hint", p.hint}});
        j["cellCount"] = p.cellCount;
        j["cells"] = cells_json(p.cells);
        problems.push_back(j);
    }
    for (const levelgen::ProgressProblem& p : rp.problems) {
        Json j = Json::object({{"kind", p.kind}, {"severity", "error"}, {"message", p.message}, {"hint", p.hint}});
        std::vector<levelgen::ProgressCell> at;
        if (p.edge >= 0 && std::size_t(p.edge) < ex.edgeCells.size()) {
            j["edge"] = p.edge;
            at = ex.edgeCells[std::size_t(p.edge)];
        } else if (p.room >= 0 && std::size_t(p.room) < ex.roomCell.size()) {
            at.push_back(ex.roomCell[std::size_t(p.room)]);
        }
        if (p.room >= 0) j["room"] = p.room;
        j["cellCount"] = int(at.size());
        j["cells"] = cells_json(at);
        problems.push_back(j);
    }
    out["problems"] = problems;
    out["proof"] = levelgen::progress_report_to_json(rp);

    Json spare = Json::array();
    for (int idx : unneeded) {
        const levelgen::ProgressItem& it = g.items[std::size_t(idx)];
        const std::string what =
            it.kind == levelgen::ItemKind::Key ? "key " + std::to_string(it.key) : "ability '" + it.ability + "'";
        spare.push_back(Json::object(
            {{"item", idx},
             {"cell", cell_json(ex.itemCells[std::size_t(idx)])},
             {"message", "The level can be finished without picking up " + what + " at " +
                             cell_text(ex.itemCells[std::size_t(idx)]) +
                             (rp.exhaustive ? "" : " (or the search was too short to prove it is needed)") +
                             ": the door it is for can be walked around, or something else opens it"},
             {"hint", "Check the gate of that item for a corridor wider than its mark (mark every cell across), or an "
                      "ability that opens the same way."}}));
    }
    out["unneededItems"] = spare;
    Json notes = Json::array();
    for (const std::string& n : ex.notes) notes.push_back(n);
    out["notes"] = notes;
    return out;
}

}  // namespace

void register_level_progress_commands(Engine&, Engine::Impl& I) {
    I.commands.add(
        {"level.check_progression",
         "Prove that a level made of tiles can be finished: keys, doors and abilities read from the Tilemap's marks.",
         "Reads a Tilemap (tiles that block movement + the progress marks in its `logic` layer: start, goal, keys, "
         "doors, "
         "abilities) back into rooms, doors and items and PROVES it the way level.generate_progression proves its own "
         "levels: an exhaustive search over where the player is, what it holds and which consumable keys it spent. Use "
         "it on a "
         "level you drew by hand, or edited after generating it. Reads only: nothing is changed. Example: "
         "level.check_progression {\"scene\":\"scenes/level1.scene.json\",\"entity\":\"level\"}" FA_COMMAND_DETAILS
         "Returns {source, entity, width, height, solvable (some route reaches the goal), trapFree (the search ended "
         "and found "
         "no point of no return: a softlock, a consumable key spent on the wrong door), marks (as applied), start "
         "{room, cell "
         "[column,row], value}, goal, rooms [{id, x, y, w, h, cells, firstCell, tag?}], edges [{id, from, to, value, "
         "lock "
         "{key}|{ability}, tag, cellCount, cells}] (one per door or gate between two rooms), items [{id, kind "
         "key|ability, "
         "key|ability, consumable?, room, cell, value}], problems [{kind, severity, message, hint, cells, cellCount, "
         "room?, "
         "edge?}], proof (the same object level.generate_progression returns: solvable, exhaustive, route, "
         "criticalPath, "
         "pickups, backtracking, optionalRooms, optionalAreas, optionalItems, unreachable, traps, problems, "
         "statesExplored), "
         "unneededItems [{item, cell, message, hint}], notes}. `problems` has the proof's (severity error: "
         "blocked_door, trap, "
         "unreachable_room, not_proven) and the ones found reading the tiles (severity warning: gate_one_side, "
         "gate_no_side, "
         "gate_many_sides, unknown_mark, goal_not_behind_a_gate: the start and goal are in one area), each with the "
         "cells it is about. "
         "HOW THE TILES ARE READ. The walkable cells (not a blocking tile, not a door or gate mark) that touch each "
         "other "
         "are one room; a run of touching cells with the same door mark is one door, an edge between the two rooms "
         "next to "
         "it, locked with that key (marks.locks) or ability (marks.abilityGates). Rooms joined by walkable cells that "
         "no door "
         "crosses are ONE room: a lock in a corridor wider than its mark can be walked around, so it is reported "
         "(gate_one_side) and its key shows in unneededItems. Mark every cell across the width of a corridor. Items "
         "lie in "
         "the room of their cell; the start and goal marks need one room each. A walled-off area with no mark and no "
         "door "
         "is left out (a note says so). "
         "WHAT IT CANNOT SEE. Ledge heights and gap widths are not in the tiles, so an ability gate is passable as "
         "soon as the "
         "ability is held, whatever it does (give the ability opensLocks or not: both open its gate here); one-way "
         "drops are "
         "not marked, every passage is two-way; a door on a solid tile is still a door. The numbers of `movement` "
         "therefore "
         "change nothing in the proof of a tile level, and are accepted so the same arguments as "
         "level.generate_progression "
         "work. A mark value no role uses is ignored and listed as unknown_mark (a Tilemap.rules layer may use it). "
         "Cells are [column, row] from the top-left. Errors name the argument with its JSON pointer; a level that "
         "cannot be "
         "read (no start, no goal, a mark on a wall, more than 256 rooms, 64 items or 1024 doors) is `invalid_level` "
         "and says "
         "which cells and what to change. The search stops after maxStates states (a work count, never a clock): "
         "exhaustive false and trapFree false then say the level was not proven. Docs: "
         "docs/ai-guide/AI_GUIDE_TILEMAPS_GENERATE.md, "
         "\"Keys, locks and abilities\".",
         parse_schema(R"({"type":"object","additionalProperties":false,"properties":{
               "scene":{"type":"string","x-fa-path":"read","description":"Project scene file with the level, e.g. \"scenes/level1.scene.json\". Default: the open world."},
               "entity":{"type":"string","description":"The Tilemap: an entity id or name. Default: the only entity with a Tilemap (an error lists them when there are several)."},
               "marks":{"type":"object","description":"The logic values of the marks, as in level.generate_progression: {start, goal, keys:{\"1\":101}, locks:{\"1\":201}, abilityItems:{\"dash\":300}, abilityGates:{\"dash\":400}}, each 1..65535 and all different. Left out: start 1, goal 2, key k 100 + k, its door 200 + k, the ability at index i of `abilities` 300 + i, its gate 400 + i."},
               "keys":{"type":"integer","minimum":0,"maximum":32,"default":32,"description":"How many key ids the level has: only their default values (100 + k, 200 + k) are reserved. Lower it when your start or goal value equals the default of a key you do not use."},
               "abilities":{"type":"array","maxItems":32,"description":"The abilities of the level, as in level.generate_progression: [{name, addAirJumps?, dashDistance?, jumpSpeed?, opensLocks?}]. An ability whose gate is marked opens it once held. marks.abilityItems / abilityGates use the names.","items":{"type":"object"}},
               "movement":{"type":"object","description":"The game's player numbers, as in level.generate_progression: {tileSize, gravity, runSpeed, jumpSpeed, airJumps, dashDistance}. Read from tiles, a level has no ledge or gap to measure: they are checked for range and do not change the proof."},
               "consumableKeys":{"type":"boolean","default":false,"description":"true: a key opens one door and is used up (the proof then also finds a key spent on the wrong door)."},
               "blocking":{"type":"array","items":{"type":"integer","minimum":-1},"description":"Tile indices that block movement (-1 = an empty cell). Default: the Tilemap's solidTiles."},
               "maxStates":{"type":"integer","default":200000,"minimum":1,"maximum":500000,"description":"The proof stops after this many states (a work count: the result never depends on the machine)."}}})"),
         true, "scene"},
        [&I](const Json& a) { return progression_json(a, I); });

    declare_command_capabilities(I.commands, {{"level.check_progression", capability_sets::reads()}});
}

}  // namespace fa
