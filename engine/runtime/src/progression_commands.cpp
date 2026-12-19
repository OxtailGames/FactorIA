// level.generate_progression: a level of rooms whose doors need keys and abilities, proved solvable, laid out in tiles with the
// start, goal, keys, locks and abilities marked in the Tilemap's `logic` layer. The generator, the proof and the choice of the cells
// live in fa/scene/level_progress.h (pure); this file reads the arguments, writes the tiles and the marks and answers with the level
// and its proof. (level.check_progression, which reads the marks of a hand-made level, is M103.3c.)
#include <algorithm>
#include <cstdint>
#include <set>
#include <string>
#include <vector>

#include "engine_impl.h"
#include "level_gen_classic.h"
#include "level_gen_common.h"
#include "fa/core/strings.h"
#include "fa/scene/level_progress.h"
#include "fa/scene/tilemap.h"
#include "fa/scene/wfc.h"

namespace fa {

using namespace level_gen_detail;

namespace {

constexpr std::uint64_t kProgressionBytesPerCell =
    96;  // the layout, the flood fills and the glyph rows, with spare capacity

Json parse_schema(const char* text) {
    auto r = parse_json(text, "command schema");
    FA_ASSERT(r.ok(), "invalid built-in command schema");
    return r.value();
}

// An object argument: its keys are checked against `known` (a typo is refused with a suggestion) and its numbers are read with the
// JSON pointer of the field in every message. The range of a value is left to the validators of fa::levelgen, which know it.
class Fields {
public:
    Fields(const Json& a, const char* name, std::vector<std::string> known) : base_(std::string("/") + name) {
        if (!a.contains(name) || a[name].is_null()) return;
        read(a[name], known);
    }
    Fields(const Json& o, std::string pointer, std::vector<std::string> known) : base_(std::move(pointer)) {
        read(o, known);
    }
    bool has(const char* key) const { return obj_ && obj_->contains(key) && !(*obj_)[key].is_null(); }
    int integer(const char* key, int fallback, const std::string& hint) const {
        if (!has(key)) return fallback;
        long long v = 0;
        if (!whole_number((*obj_)[key], v))
            bad_arg("'" + base_ + "/" + key + "' must be a whole number, got " + describe_json_value((*obj_)[key]),
                    hint);
        // clamped before narrowing: the validators of fa::levelgen then say the real range
        return int(std::clamp<long long>(v, -1'000'000'000, 1'000'000'000));
    }
    double number(const char* key, double fallback, const std::string& hint) const {
        if (!has(key)) return fallback;
        const Json& v = (*obj_)[key];
        if (!v.is_number())
            bad_arg("'" + base_ + "/" + key + "' must be a number, got " + describe_json_value(v), hint);
        return v.get<double>();
    }
    bool boolean(const char* key, bool fallback, const std::string& hint) const {
        if (!has(key)) return fallback;
        const Json& v = (*obj_)[key];
        if (!v.is_boolean())
            bad_arg("'" + base_ + "/" + key + "' must be true or false, got " + describe_json_value(v), hint);
        return v.get<bool>();
    }

private:
    void read(const Json& o, const std::vector<std::string>& known) {
        if (!o.is_object())
            bad_arg("'" + base_ + "' must be an object, got " + describe_json_value(o),
                    "Example: {} for the defaults, or the fields " + join(known) + ".");
        for (auto it = o.begin(); it != o.end(); ++it)
            if (std::find(known.begin(), known.end(), it.key()) == known.end())
                bad_arg("Unknown field '" + base_ + "/" + it.key() + "'. " + did_you_mean(it.key(), known),
                        "The fields of " + base_ + " are: " + join(known) + ".");
        obj_ = &o;
    }
    static std::string join(const std::vector<std::string>& v) {
        std::string out;
        for (const std::string& k : v) out += (out.empty() ? "" : ", ") + k;
        return out;
    }
    std::string base_;
    const Json* obj_ = nullptr;
};

// The name of the field the validators of fa::levelgen mention, in the argument names of this command: they speak of
// ProgressionOptions ("/minRooms", "/prove/maxStates", "level generator 'rooms': minRoomSize ..."), the arguments are rooms.min,
// maxStates and layout.minRoomSize.
Error argument_error(const Error& e) {
    std::string m = e.message;
    auto swap_head = [&](const std::string& head, const std::string& pointer) {
        if (m.rfind(head, 0) == 0) {
            m = "'" + pointer + "': " + m.substr(head.size());
            return true;
        }
        return false;
    };
    if (swap_head("progression options /minRooms: ", "/rooms/min") ||
        swap_head("progression options /maxRooms: ", "/rooms/max") ||
        swap_head("progression options /prove/maxStates: ", "/maxStates"))
        return Error{m, e.hint};
    const std::string movement = "progression options /movement: movement model: ";
    if (m.rfind(movement, 0) == 0) {
        const std::string rest = m.substr(movement.size());
        const std::string field = rest.substr(0, rest.find(' '));
        return Error{"'/movement/" + field + "': " + rest, e.hint};
    }
    const std::string options = "progression options ";
    if (m.rfind(options, 0) == 0) {  // "/keys: ...", "/abilities/2: ..."
        const std::size_t colon = m.find(": ");
        return Error{"'" + m.substr(options.size(), colon - options.size()) + "': " + m.substr(colon + 2), e.hint};
    }
    const std::string ability = "progression ability ";
    if (m.rfind(ability, 0) == 0) {  // "/abilities/2/name: ..."
        const std::size_t colon = m.find(": ");
        return Error{"'" + m.substr(ability.size(), colon - ability.size()) + "': " + m.substr(colon + 2), e.hint};
    }
    if (m.rfind("progression abilities: ", 0) == 0) return Error{"'/abilities': " + m.substr(23), e.hint};
    const std::string level = "level generator 'rooms': ";
    if (m.rfind(level, 0) == 0) {
        const std::string rest = m.substr(level.size());
        const std::string field = rest.substr(0, rest.find(' '));
        const std::string pointer = field == "width" || field == "height" ? "/" + field : "/layout/" + field;
        return Error{"'" + pointer + "': " + rest, e.hint};
    }
    return e;
}

Json cell_json(int x, int y) { return Json::array({x, y}); }

Json ints_json(const std::vector<int>& v) {
    Json a = Json::array();
    for (int i : v) a.push_back(i);
    return a;
}

// The glyph a mark has in `markRows`.
std::string mark_glyph(const levelgen::ProgressMarkRole& role) {
    using K = levelgen::ProgressMarkRole::Kind;
    switch (role.kind) {
        case K::Start: return "<";
        case K::Goal: return ">";
        case K::KeyItem: return role.key >= 1 && role.key <= 26 ? std::string(1, char('a' + role.key - 1)) : "*";
        case K::KeyLock: return role.key >= 1 && role.key <= 26 ? std::string(1, char('A' + role.key - 1)) : "#";
        case K::AbilityItem: return "+";
        case K::AbilityGate: return "=";
    }
    return "?";
}

Json progression_result(Engine::Impl& I, long long seedValue, const levelgen::GeneratedProgression& gp,
                        const levelgen::ProgressPlacement& placed, const levelgen::ProgressMarks& marks,
                        const SampleData& sample, const int symbolOf[4], bool hasInto, bool wantRows,
                        Entity intoEntity) {
    const levelgen::LevelLayout& L = gp.layout;
    const levelgen::ProgressGraph& g = gp.graph;
    const int width = L.width, height = L.height;

    // ---- the tiles and the glyph rows
    std::vector<int> symbols(L.cells.size());
    std::vector<int> tiles(L.cells.size());
    Json legend = Json::object();
    std::set<int> usedSymbols;
    for (std::size_t i = 0; i < L.cells.size(); ++i) {
        symbols[i] = symbolOf[int(L.cells[i])];
        tiles[i] = sample.glyphs.glyphs[std::size_t(symbols[i])].tile;
        usedSymbols.insert(symbols[i]);
    }
    int prefabCells = 0;
    for (std::size_t i = 0; i < symbols.size(); ++i)
        if (sample.glyphs.glyphs[std::size_t(symbols[i])].hasPrefab) ++prefabCells;
    for (int s : usedSymbols) {
        const AsciiSampleGlyph& sg = sample.glyphs.glyphs[std::size_t(s)];
        if (!sg.legendEntry.is_null()) legend[sg.glyph] = sg.legendEntry;
    }

    // ---- the marks: cell -> logic value
    struct Mark {
        levelgen::ProgressCell cell;
        int value;
    };
    std::vector<Mark> markCells;
    markCells.push_back({placed.start, marks.start});
    markCells.push_back({placed.goal, marks.goal});
    Json items = Json::array(), locks = Json::array();
    for (std::size_t i = 0; i < g.items.size(); ++i) {
        const levelgen::ProgressItem& it = g.items[i];
        const int value =
            it.kind == levelgen::ItemKind::Key ? marks.keys.at(it.key) : marks.abilityItems.at(it.ability);
        markCells.push_back({placed.items[i], value});
        Json j = Json::object({{"id", int(i)}, {"kind", it.kind == levelgen::ItemKind::Key ? "key" : "ability"}});
        if (it.kind == levelgen::ItemKind::Key) {
            j["key"] = it.key;
            j["consumable"] = it.consumable;
        } else {
            j["ability"] = it.ability;
        }
        j["room"] = it.room;
        j["cell"] = cell_json(placed.items[i].x, placed.items[i].y);
        j["value"] = value;
        items.push_back(j);
    }
    for (std::size_t i = 0; i < gp.gates.size(); ++i) {
        const levelgen::ProgressGate& gate = gp.gates[i];
        const levelgen::ProgressEdge& e = g.edges[std::size_t(gate.edge)];
        const levelgen::ProgressItem& it = g.items[std::size_t(gate.item)];
        const int value =
            it.kind == levelgen::ItemKind::Key ? marks.locks.at(it.key) : marks.abilityGates.at(it.ability);
        markCells.push_back({placed.locks[i], value});
        Json j = Json::object({{"order", gate.order}, {"edge", gate.edge}, {"item", gate.item}});
        if (it.kind == levelgen::ItemKind::Key)
            j["key"] = it.key;
        else
            j["ability"] = it.ability;
        j["lock"] = e.lock.kind == levelgen::LockKind::Key       ? "key"
                    : e.lock.kind == levelgen::LockKind::Ability ? "ability"
                    : e.needGap > 0                              ? "gap"
                                                                 : "ledge";
        if (e.needJumpHeight > 0) j["needJumpHeight"] = e.needJumpHeight;
        if (e.needGap > 0) j["needGap"] = e.needGap;
        j["cell"] = cell_json(placed.locks[i].x, placed.locks[i].y);
        j["value"] = value;
        locks.push_back(j);
    }

    Json out = Json::object();
    out["width"] = width;
    out["height"] = height;
    out["seed"] = seedValue;
    out["attempt"] = gp.attempts;
    out["attemptSeed"] = std::to_string(gp.attemptSeed);
    out["legend"] = legend;
    if (wantRows) {
        Json rows = Json::array(), markRows = Json::array();
        std::vector<std::string> markGlyph(L.cells.size(), ".");
        for (const Mark& m : markCells)
            if (auto role = levelgen::progress_mark_role(marks, m.value))
                markGlyph[std::size_t(m.cell.y) * std::size_t(width) + std::size_t(m.cell.x)] = mark_glyph(*role);
        for (int y = 0; y < height; ++y) {
            std::string row, mrow;
            for (int x = 0; x < width; ++x) {
                const std::size_t i = std::size_t(y) * std::size_t(width) + std::size_t(x);
                row += sample.glyphs.glyphs[std::size_t(symbols[i])].glyph;
                mrow += markGlyph[i];
            }
            rows.push_back(row);
            markRows.push_back(mrow);
        }
        out["rows"] = rows;
        out["markRows"] = markRows;
    }
    Json warnings = Json::array();
    if (prefabCells > 0)
        warnings.push_back(std::to_string(prefabCells) + " cell(s) hold glyphs that spawn objects: " +
                           std::string(hasInto ? "`into` wrote only their tiles; " : "") +
                           "call scene.place_ascii with the returned rows and legend to place the objects.");
    if (hasInto) {
        if (!I.world.alive(intoEntity) || !I.world.get<Tilemap>(intoEntity))
            throw CommandError("not_found", "The entity given as `into` is gone or has no Tilemap any more",
                               "Keep the Tilemap entity alive, or leave `into` out and place the rows yourself.");
        Tilemap& tm = *I.world.get<Tilemap>(intoEntity);
        I.world.bump_revision(intoEntity);
        set_tilemap_grid(tm, width, height, tiles);  // keeps the tileset, tileSize and solidTiles
        // The marks of an earlier level are stale: the logic layer starts empty (a whole-array write), then each mark is one counted edit.
        if (!tm.logic.empty()) {
            const std::vector<std::int32_t> zeros(std::size_t(width) * std::size_t(height), 0);
            tm.logic.assign(zeros.data(), zeros.size());
        }
        for (const Mark& m : markCells)
            if (!set_tilemap_logic(tm, m.cell.x, m.cell.y, m.value))
                throw CommandError("failed",
                                   "The mark " + std::to_string(m.value) + " could not be written at cell " +
                                       std::to_string(m.cell.x) + ", " + std::to_string(m.cell.y),
                                   "The Tilemap is " + std::to_string(width) + " x " + std::to_string(height) +
                                       " cells; a logic value is 1 to 65535.");
        out["into"] = I.world.id_of(intoEntity);
    }
    out["marks"] = levelgen::progress_marks_to_json(marks);
    out["start"] =
        Json::object({{"room", g.start}, {"cell", cell_json(placed.start.x, placed.start.y)}, {"value", marks.start}});
    out["goal"] =
        Json::object({{"room", g.goal}, {"cell", cell_json(placed.goal.x, placed.goal.y)}, {"value", marks.goal}});
    out["mainPath"] = ints_json(gp.mainPath);
    out["items"] = items;
    out["locks"] = locks;

    Json rooms = Json::array();
    for (const levelgen::ProgressRoom& r : g.rooms) {
        Json j = Json::object({{"id", r.id}, {"x", r.x}, {"y", r.y}, {"w", r.w}, {"h", r.h}});
        if (r.junction) j["junction"] = true;
        if (r.id == g.start) j["tag"] = "start";
        if (r.id == g.goal) j["tag"] = "goal";
        rooms.push_back(j);
    }
    out["rooms"] = rooms;
    Json edges = Json::array();
    for (std::size_t i = 0; i < g.edges.size(); ++i) {
        const levelgen::ProgressEdge& e = g.edges[i];
        Json j = Json::object({{"id", int(i)}, {"from", e.roomA}, {"to", e.roomB}});
        if (e.oneWay) j["oneWay"] = true;
        if (e.lock.kind == levelgen::LockKind::Key) j["lock"] = Json::object({{"key", e.lock.key}});
        if (e.lock.kind == levelgen::LockKind::Ability) j["lock"] = Json::object({{"ability", e.lock.ability}});
        if (e.needJumpHeight > 0) j["needJumpHeight"] = e.needJumpHeight;
        if (e.needGap > 0) j["needGap"] = e.needGap;
        if (!e.tag.empty()) j["tag"] = e.tag;
        Json cells = Json::array();
        for (int c : gp.edgeCells[i]) cells.push_back(cell_json(c % width, c / width));
        j["cells"] = cells;
        edges.push_back(j);
    }
    out["edges"] = edges;

    // ---- the proof
    const levelgen::ProgressReport& rp = gp.report;
    Json pickups = Json::array(), areas = Json::array(), traps = Json::array(), problems = Json::array();
    for (const levelgen::ProgressPickup& p : rp.pickups)
        pickups.push_back(Json::object({{"item", p.item}, {"room", p.room}, {"step", p.step}}));
    for (const std::vector<int>& area : rp.optionalAreas) areas.push_back(ints_json(area));
    for (const levelgen::ProgressTrap& t : rp.traps)
        traps.push_back(Json::object({{"room", t.room},
                                      {"fromRoom", t.fromRoom},
                                      {"edge", t.edge},
                                      {"heldItems", ints_json(t.heldItems)},
                                      {"spentDoors", ints_json(t.spentDoors)},
                                      {"trappedRooms", ints_json(t.trappedRooms)},
                                      {"routeToTrap", ints_json(t.routeToTrap)},
                                      {"message", t.message},
                                      {"hint", t.hint}}));
    for (const levelgen::ProgressProblem& p : rp.problems)
        problems.push_back(Json::object(
            {{"kind", p.kind}, {"room", p.room}, {"edge", p.edge}, {"message", p.message}, {"hint", p.hint}}));
    Json proof = Json::object({{"solvable", rp.solvable},
                               {"exhaustive", rp.exhaustive},
                               {"statesExplored", rp.statesExplored},
                               {"route", ints_json(rp.route)},
                               {"criticalPath", ints_json(rp.criticalPath)},
                               {"pickups", pickups},
                               {"backtracking", rp.backtracking},
                               {"optionalRooms", ints_json(rp.optionalRooms)},
                               {"optionalAreas", areas},
                               {"optionalItems", ints_json(rp.optionalItems)},
                               {"unreachable", ints_json(rp.unreachable)},
                               {"traps", traps},
                               {"problems", problems}});
    if (!rp.notProven.empty()) proof["notProven"] = rp.notProven;
    out["proof"] = proof;
    out["warnings"] = warnings;
    return out;
}

Json generate_progression_command(Engine::Impl& I, const Json& a) {
    levelgen::ProgressionOptions o;
    // ---- the arguments (every error with its JSON pointer)
    {
        Fields rooms(a, "rooms", {"min", "max"});
        o.minRooms = rooms.integer("min", o.minRooms, "The fewest rooms the level may have (2 or more). Default 8.");
        o.maxRooms = rooms.integer("max", std::max(o.maxRooms, o.minRooms),
                                   "The most rooms the level may have (not below min). Default 14.");
    }
    if (a.contains("width"))
        o.width = int_arg(a, "width", o.width, -1'000'000'000, 1'000'000'000,
                          "The width of the level in cells (5 to 2048). Default 48.");
    if (a.contains("height"))
        o.height = int_arg(a, "height", o.height, -1'000'000'000, 1'000'000'000,
                           "The height of the level in cells (5 to 2048). Default 32.");
    {
        Fields layout(a, "layout", {"minRoomSize", "maxRoomSize", "padding", "corridorWidth", "loops", "doors"});
        o.layout.minRoomSize =
            layout.integer("minRoomSize", o.layout.minRoomSize, "Smallest side of a room, 2..64 (default 6).");
        o.layout.maxRoomSize = layout.integer("maxRoomSize", std::max(o.layout.maxRoomSize, o.layout.minRoomSize),
                                              "Largest side of a room, minRoomSize..128 (default 12).");
        o.layout.padding =
            layout.integer("padding", o.layout.padding, "Wall cells kept around a room, 1..8 (default 1).");
        o.layout.corridorWidth =
            layout.integer("corridorWidth", o.layout.corridorWidth, "Corridor width in cells, 1..3 (default 1).");
        o.layout.loops = layout.number("loops", o.layout.loops,
                                       "0 (a tree of rooms) to 1: extra corridors give routes around a door.");
        o.layout.doors = layout.boolean("doors", o.layout.doors,
                                        "true makes the corridor cell where a corridor enters a room a door cell.");
    }
    o.keys = int_arg(a, "keys", o.keys, -1'000'000'000, 1'000'000'000,
                     "Doors locked by a key (0..32; key ids are 1..keys). Default 2.");
    o.consumableKeys = bool_arg(a, "consumableKeys", false);
    {
        Fields mv(a, "movement", {"tileSize", "gravity", "runSpeed", "jumpSpeed", "airJumps", "dashDistance"});
        levelgen::MovementModel& m = o.movement;
        m.tileSize = mv.number("tileSize", m.tileSize,
                               "Size of one level cell in the units of the game (16 for 16-pixel tiles).");
        m.gravity = mv.number("gravity", m.gravity, "The player's downward acceleration, units per second squared.");
        m.runSpeed = mv.number("runSpeed", m.runSpeed, "Horizontal speed while jumping, units per second.");
        m.jumpSpeed = mv.number("jumpSpeed", m.jumpSpeed, "Upward speed at the start of a jump, units per second.");
        m.airJumps = mv.integer("airJumps", m.airJumps, "Extra jumps in the air, 0..16 (1 = double jump).");
        m.dashDistance =
            mv.number("dashDistance", m.dashDistance, "Distance of one dash, in the units of the game (0 = none).");
    }
    if (a.contains("abilities") && !a["abilities"].is_null()) {
        const Json& list = a["abilities"];
        if (!list.is_array())
            bad_arg("'/abilities' must be an array of {name, ...}, got " + describe_json_value(list),
                    "Example: \"abilities\": [{\"name\": \"doubleJump\", \"addAirJumps\": 1}, {\"name\": \"bombs\", "
                    "\"opensLocks\": true}].");
        if (list.size() > std::size_t(levelgen::kMaxProgressAbilities))
            bad_arg("'/abilities' has " + std::to_string(list.size()) + " entries but at most " +
                        std::to_string(levelgen::kMaxProgressAbilities) + " are allowed",
                    "Merge abilities that open the same things.");
        for (std::size_t i = 0; i < list.size(); ++i) {
            const std::string at = "/abilities/" + std::to_string(i);
            Fields f(list[i], at, {"name", "addAirJumps", "dashDistance", "jumpSpeed", "opensLocks"});
            levelgen::ProgressAbility ab;
            if (!f.has("name") || !list[i]["name"].is_string())
                bad_arg("'" + at + "/name' must be the name of the ability (a string)",
                        "Name it ('doubleJump', 'dash', 'bombs'): marks and locks refer to it by name.");
            ab.name = list[i]["name"].get<std::string>();
            if (f.has("addAirJumps"))
                ab.addAirJumps = f.integer("addAirJumps", 0, "Extra air jumps the ability gives, 0..16.");
            if (f.has("dashDistance"))
                ab.dashDistance =
                    f.number("dashDistance", 0.0, "Distance of the dash it gives, in the units of the game.");
            if (f.has("jumpSpeed"))
                ab.jumpSpeed = f.number("jumpSpeed", 0.0, "Upward speed of the stronger jump it gives.");
            ab.opensLocks = f.boolean("opensLocks", false,
                                      "true: edges can be locked with this ability's name (bombs, a key card).");
            o.abilities.push_back(std::move(ab));
        }
    }
    if (a.contains("sideBranchChance") && !a["sideBranchChance"].is_null()) {
        if (!a["sideBranchChance"].is_number())
            bad_arg("'/sideBranchChance' must be a number from 0 to 1, got " +
                        describe_json_value(a["sideBranchChance"]),
                    "0 puts every item on the main path, 1 in a side room whenever there is one.");
        o.sideBranchChance = a["sideBranchChance"].get<double>();
    }
    o.maxAttempts = int_arg(a, "maxAttempts", o.maxAttempts, -1'000'000'000, 1'000'000'000,
                            "Layouts tried (each with the next derived seed) before giving up, 1..256. Default 32.");
    if (a.contains("maxStates")) {
        long long v = 0;
        if (!whole_number(a["maxStates"], v))
            bad_arg("'/maxStates' must be a whole number, got " + describe_json_value(a["maxStates"]),
                    "The proof of each level stops after this many states (1.." +
                        std::to_string(levelgen::kMaxProveStates) + ", default 200000).");
        o.prove.maxStates = v;
    }
    long long seedValue = 0;
    if (a.contains("seed") && !whole_number(a["seed"], seedValue))
        bad_arg("'/seed' must be a whole number, got " + describe_json_value(a["seed"]), "Example: \"seed\": 12345.");

    if (auto r = levelgen::validate_progression_options(o); !r.ok()) {
        Error e = argument_error(r.error());
        bad_arg(e.message, e.hint);
    }
    // the marks, before anything is generated
    auto marks = levelgen::parse_progress_marks(a.contains("marks") ? a["marks"] : Json(), o.abilities, "/marks");
    if (!marks.ok()) bad_arg(marks.error().message, marks.error().hint);

    const bool hasInto = a.contains("into") && !a["into"].is_null();
    if (hasInto && !a["into"].is_string())
        bad_arg("'/into' must be the id of an entity with a Tilemap, got " + describe_json_value(a["into"]));
    const bool wantRows = bool_arg(a, "rows", !hasInto);
    Entity intoEntity;
    if (hasInto) {
        const std::string id = a["into"].get<std::string>();
        intoEntity = need_entity(I.world, a, "into");
        if (!I.world.get<Tilemap>(intoEntity))
            bad_arg("Entity '" + id + "' has no Tilemap component, so the level cannot be written into it",
                    "Pass the id of the entity that holds the Tilemap (scene.place_ascii names it 'tilemap'), or leave "
                    "`into` out to get the rows back.");
    }
    // the glyphs of the four kinds of cell: the same `legend` as the classic methods of tilemap.generate
    Json glyphArgs = Json::object();
    glyphArgs["legend"] =
        a.contains("legend") && !a["legend"].is_null() ? a["legend"] : Json::object({{"wall", 0}, {"floor", 1}});
    SampleData sample;
    int symbolOf[4] = {0, 0, 0, 0};
    classic_glyphs(I, glyphArgs, sample, symbolOf);

    const std::uint64_t cells = std::uint64_t(o.width) * std::uint64_t(o.height);
    if (cells * kProgressionBytesPerCell > wfc::kWfcMemoryBudget)
        bad_arg("Generating " + std::to_string(o.width) + " x " + std::to_string(o.height) + " cells needs about " +
                    std::to_string(cells * kProgressionBytesPerCell / (1024 * 1024)) + " MB, but the limit is " +
                    std::to_string(wfc::kWfcMemoryBudget / (1024 * 1024)) + " MB",
                "Make the level smaller (width, height).");

    auto gp = levelgen::generate_progression(o, std::uint64_t(seedValue));
    if (!gp.ok()) throw CommandError("generation_failed", gp.error().message, gp.error().hint);
    auto placed = levelgen::place_progress_marks(*gp);
    if (!placed.ok()) throw CommandError("generation_failed", placed.error().message, placed.error().hint);
    return progression_result(I, seedValue, *gp, *placed, *marks, sample, symbolOf, hasInto, wantRows, intoEntity);
}

}  // namespace

void register_progression_commands(Engine&, Engine::Impl& I) {
    const Json schema = parse_schema(R"json({"type":"object","properties":{
        "rooms":{"type":"object","description":"How many rooms the level has: {min, max}. The layout of each attempt must have between min and max rooms or the next derived seed is tried.","properties":{
            "min":{"type":"integer","default":8,"minimum":2,"maximum":256,"description":"The fewest rooms (at least 2: a start and a goal). Default 8."},
            "max":{"type":"integer","default":14,"minimum":2,"maximum":256,"description":"The most rooms (not below min). Default 14."}}},
        "width":{"type":"integer","default":48,"minimum":5,"maximum":2048,"description":"Width of the level in cells. Default 48."},
        "height":{"type":"integer","default":32,"minimum":5,"maximum":2048,"description":"Height of the level in cells. Default 32."},
        "layout":{"type":"object","description":"The rooms layout, as the `rooms` option of tilemap.generate method rooms: minRoomSize (2..64, default 6), maxRoomSize (minRoomSize..128, default 12), padding (1..8, default 1), corridorWidth (1..3, default 1: a wider corridor is not closed by its one lock cell), loops (0..1, default 0: above 0 adds corridors that go around a door, so fewer doors can be locked) and doors (default false: true makes the corridor cell where a corridor enters a room a door cell, and a lock goes there when the edge has one)."},
        "keys":{"type":"integer","default":2,"minimum":0,"maximum":32,"description":"Doors locked by a key; key ids are 1..keys. Each key lies in a room the player reaches before its door. keys + abilities is at most 32."},
        "consumableKeys":{"type":"boolean","default":false,"description":"true: a key opens one door and is used up (the proof then also rejects levels where a key can be spent on the wrong door)."},
        "movement":{"type":"object","description":"The numbers of the game's player, in the units of the game (the engine has no jump component: they are the ones your scripts use). Highest ledge = jumpSpeed^2 / (2 gravity) x (airJumps + 1) cells; widest gap = runSpeed x air time + dashDistance.","properties":{
            "tileSize":{"type":"number","default":16,"description":"Size of one level cell, > 0."},
            "gravity":{"type":"number","default":1500,"description":"The player's downward acceleration, units per second squared, > 0."},
            "runSpeed":{"type":"number","default":300,"description":"Horizontal speed while jumping, >= 0."},
            "jumpSpeed":{"type":"number","default":620,"description":"Upward speed at the start of a jump, >= 0."},
            "airJumps":{"type":"integer","default":0,"minimum":0,"maximum":16,"description":"Extra jumps in the air (1 = double jump)."},
            "dashDistance":{"type":"number","default":0,"description":"Extra horizontal distance of one dash in the air, >= 0 (0 = none)."}}},
        "abilities":{"type":"array","maxItems":32,"description":"Abilities the player finds, each gating one door of the main path: a movement ability (addAirJumps, dashDistance, jumpSpeed) gates a ledge or gap only its reach covers, an ability with opensLocks gates a lock named after it (bombs, a key card). Each needs a name and must change the reach (or have opensLocks).","items":{"type":"object","properties":{
            "name":{"type":"string","description":"Unique name: 'doubleJump', 'dash', 'bombs'. marks.abilityItems and marks.abilityGates use it."},
            "addAirJumps":{"type":"integer","minimum":0,"maximum":16,"description":"Air jumps the ability adds (1 turns a jump into a double jump)."},
            "dashDistance":{"type":"number","minimum":0,"description":"Dash distance it gives, in the units of the game (replaces the model's when larger)."},
            "jumpSpeed":{"type":"number","minimum":0,"description":"Upward speed of the stronger jump it gives (replaces the model's when larger)."},
            "opensLocks":{"type":"boolean","default":false,"description":"true: doors can be locked with this ability's name and holding it opens them."}},"required":["name"]}},
        "sideBranchChance":{"type":"number","default":0.6,"minimum":0,"maximum":1,"description":"Chance that an item is put in a room off the main path (an optional area: the player backtracks). 0: always on the way."},
        "maxAttempts":{"type":"integer","default":32,"minimum":1,"maximum":256,"description":"Layouts tried (each with the next derived seed) until one fits the room count, can be locked, and is proved solvable and trap free."},
        "maxStates":{"type":"integer","default":200000,"minimum":1,"maximum":500000,"description":"The proof of each level stops after this many states (a work count: the result never depends on the machine). A level it cannot finish is not accepted."},
        "seed":{"type":"integer","default":0,"description":"Picks the level (the default is 0, as in tilemap.generate: pass your game's seed). The same arguments and seed give the same level on every machine."},
        "legend":{"type":"object","description":"Which tile each kind of cell becomes, as in the classic methods of tilemap.generate: {wall, floor, corridor?, door?} with a tile number, an entry like {tile, prefab} or the name of another glyph of the legend; corridor and door default to floor. Default {\"wall\":0,\"floor\":1}."},
        "marks":{"type":"object","description":"The Tilemap `logic` values that mark the start, goal, keys, locks and abilities (with `into`; always listed in the result). {start, goal, keys:{\"1\":101}, locks:{\"1\":201}, abilityItems:{\"dash\":300}, abilityGates:{\"dash\":400}}, each value 1..65535 and all different; what is left out keeps its default: start 1, goal 2, key k 100+k, its door 200+k, the ability at index i of `abilities` 300+i, its gate 400+i.","properties":{
            "start":{"type":"integer","minimum":1,"maximum":65535,"description":"Logic value of the start cell. Default 1."},
            "goal":{"type":"integer","minimum":1,"maximum":65535,"description":"Logic value of the goal cell. Default 2."},
            "keys":{"type":"object","description":"Key id -> logic value of the cell that holds the key. Default 100 + id."},
            "locks":{"type":"object","description":"Key id -> logic value of the cell of its door. Default 200 + id."},
            "abilityItems":{"type":"object","description":"Ability name -> logic value of the cell that holds it. Default 300 + its index in `abilities`."},
            "abilityGates":{"type":"object","description":"Ability name -> logic value of the cell of the gate it opens. Default 400 + its index in `abilities`."}}},
        "into":{"type":"string","description":"The id of an entity with a Tilemap: the tiles are written into it (its tileset, tileSize and solidTiles are kept, its size becomes the level's) and the marks into its `logic` layer, which starts empty. Without it the rows come back."},
        "rows":{"type":"boolean","description":"Also return `rows` (the level as glyphs, one string per row) and `markRows` (the marks alone: < start, > goal, a-z the key of that id, A-Z its door, + an ability, = the gate of an ability, . nothing). Default: true without `into`, false with it."}}})json");

    I.commands.add(
        {"level.generate_progression",
         "Generate a level of rooms whose doors need keys and abilities, prove it can be finished, and mark start, "
         "goal, "
         "keys and locks.",
         "Makes a rooms layout, puts the start and goal far apart, locks doors of the main path with keys and "
         "abilities (a "
         "movement ability gates a ledge or gap only its reach covers; opensLocks abilities gate a lock), puts each "
         "item in "
         "a room the player reaches before the door it opens, PROVES the level (an exhaustive search over where the "
         "player "
         "is, what it holds and which consumable keys it spent: solvable, no softlock, no door left that cannot open) "
         "and "
         "tries the next derived seed until it is. Writes the tiles and the marks (start, goal, keys, locks, abilities "
         "as "
         "integers in the Tilemap `logic` layer) into `into`, or returns glyph rows. Synchronous: no _start/_step, it "
         "is "
         "bounded by maxAttempts and maxStates. Scripts call it with fa.call. Same seed, same level. Example: "
         "level.generate_progression "
         "{\"seed\":7,\"keys\":2,\"abilities\":[{\"name\":\"doubleJump\",\"addAirJumps\":1}],"
         "\"legend\":{\"wall\":0,\"floor\":1}}" FA_COMMAND_DETAILS
         "Returns {width, height, seed, attempt (layouts tried, the accepted one included), attemptSeed (a string), "
         "legend, "
         "rows? and markRows? (see `rows`), into?, marks (the logic value of every role, as applied), start {room, "
         "cell "
         "[x,y], value}, goal, mainPath (room ids), rooms [{id, x, y, w, h, tag?, junction?}] (a junction is the "
         "crossing of "
         "corridors, never a place), edges [{id, from, to, lock? {key}|{ability}, needJumpHeight?, needGap?, oneWay?, "
         "tag?, "
         "cells [[x,y]...]}] (cells: the corridor cells that cut the edge), items [{id, kind key|ability, key|ability, "
         "consumable?, room, cell, value}], locks [{order (0 = nearest the start), edge, item, key|ability, lock key|"
         "ability|ledge|gap, needJumpHeight?, needGap?, cell, value}] (one per gate: the cell is a door cell of the "
         "edge, or "
         "a corridor cell when the layout has no doors), proof {solvable, exhaustive, statesExplored, route, "
         "criticalPath "
         "(rooms the player must cross, side rooms for keys included), pickups [{item, room, step}], backtracking, "
         "optionalRooms, optionalAreas, optionalItems, unreachable, traps, problems [{kind, room, edge, message, "
         "hint}]}, "
         "warnings}. Cells are [column, row] from the top-left. Items lie on Floor cells inside their room, never on a "
         "doorway; start, goal, items and locks are all different cells. Errors name the argument with its JSON "
         "pointer (rooms.min above rooms.max, an unknown "
         "ability in marks, two marks with one value). A level that cannot be made (too few rooms, too many gates for "
         "the "
         "doors the layouts have, a proof that never passes) is `generation_failed` and says what to change. `seed` "
         "defaults to 0.",
         schema, false, "scene"},
        [&I](const Json& a) { return generate_progression_command(I, a); });

    declare_command_capabilities(I.commands, {{"level.generate_progression", capability_sets::changes_state()}});
}

}  // namespace fa
