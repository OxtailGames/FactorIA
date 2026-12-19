// Reading a level made of tiles back into a ProgressGraph, and the arguments the two progression commands share.
// See fa/scene/level_progress_grid.h.
#include "fa/scene/level_progress_grid.h"

#include <algorithm>
#include <cmath>
#include <map>
#include <optional>
#include <set>

#include "fa/core/strings.h"

namespace fa::levelgen {

namespace {

std::string str(long long v) { return std::to_string(v); }

std::string join(const std::vector<std::string>& v) {
    std::string out;
    for (const std::string& k : v) out += (out.empty() ? "" : ", ") + k;
    return out;
}

bool whole_number(const Json& v, long long& out) {
    if (v.is_number_integer() || v.is_number_unsigned()) {
        out = v.get<long long>();
        return true;
    }
    if (v.is_number_float()) {
        const double d = v.get<double>();
        if (d == std::floor(d) && std::fabs(d) < 9e15) {
            out = static_cast<long long>(d);
            return true;
        }
    }
    return false;
}

// An object argument: its keys are checked against `known` (a typo is refused with a suggestion) and its numbers are read with the
// JSON pointer of the field in every message. The first problem is kept in `error`; the readers do nothing after it.
class Reader {
public:
    Reader(const Json& o, std::string base, const std::vector<std::string>& known) : base_(std::move(base)) {
        if (!o.is_object()) {
            fail("'" + base_ + "' must be an object, got " + describe_json_value(o),
                 "Example: {} for the defaults, or the fields " + join(known) + ".");
            return;
        }
        for (auto it = o.begin(); it != o.end(); ++it)
            if (std::find(known.begin(), known.end(), it.key()) == known.end()) {
                fail("Unknown field '" + base_ + "/" + it.key() + "'. " + did_you_mean(it.key(), known),
                     "The fields of " + base_ + " are: " + join(known) + ".");
                return;
            }
        obj_ = &o;
    }
    bool has(const char* key) const { return !error && obj_ && obj_->contains(key) && !(*obj_)[key].is_null(); }
    int integer(const char* key, int fallback, const std::string& hint) {
        if (!has(key)) return fallback;
        long long v = 0;
        if (!whole_number((*obj_)[key], v)) {
            fail("'" + base_ + "/" + key + "' must be a whole number, got " + describe_json_value((*obj_)[key]), hint);
            return fallback;
        }
        // clamped before narrowing: validate_movement / validate_abilities then say the real range
        return int(std::clamp<long long>(v, -1'000'000'000, 1'000'000'000));
    }
    double number(const char* key, double fallback, const std::string& hint) {
        if (!has(key)) return fallback;
        const Json& v = (*obj_)[key];
        if (!v.is_number()) {
            fail("'" + base_ + "/" + key + "' must be a number, got " + describe_json_value(v), hint);
            return fallback;
        }
        return v.get<double>();
    }
    bool boolean(const char* key, bool fallback, const std::string& hint) {
        if (!has(key)) return fallback;
        const Json& v = (*obj_)[key];
        if (!v.is_boolean()) {
            fail("'" + base_ + "/" + key + "' must be true or false, got " + describe_json_value(v), hint);
            return fallback;
        }
        return v.get<bool>();
    }
    void fail(std::string message, std::string hint) {
        if (!error) error = Error{std::move(message), std::move(hint)};
    }
    std::optional<Error> error;

private:
    std::string base_;
    const Json* obj_ = nullptr;
};

}  // namespace

Result<MovementModel> parse_movement_json(const Json& movement, const std::string& pointer) {
    MovementModel m;
    if (movement.is_null()) return m;
    Reader mv(movement, pointer, {"tileSize", "gravity", "runSpeed", "jumpSpeed", "airJumps", "dashDistance"});
    if (mv.error) return *mv.error;
    m.tileSize =
        mv.number("tileSize", m.tileSize, "Size of one level cell in the units of the game (16 for 16-pixel tiles).");
    m.gravity = mv.number("gravity", m.gravity, "The player's downward acceleration, units per second squared.");
    m.runSpeed = mv.number("runSpeed", m.runSpeed, "Horizontal speed while jumping, units per second.");
    m.jumpSpeed = mv.number("jumpSpeed", m.jumpSpeed, "Upward speed at the start of a jump, units per second.");
    m.airJumps = mv.integer("airJumps", m.airJumps, "Extra jumps in the air, 0..16 (1 = double jump).");
    m.dashDistance =
        mv.number("dashDistance", m.dashDistance, "Distance of one dash, in the units of the game (0 = none).");
    if (mv.error) return *mv.error;
    return m;
}

Result<std::vector<ProgressAbility>> parse_abilities_json(const Json& abilities, const std::string& pointer) {
    std::vector<ProgressAbility> out;
    if (abilities.is_null()) return out;
    if (!abilities.is_array())
        return Error{"'" + pointer + "' must be an array of {name, ...}, got " + describe_json_value(abilities),
                     "Example: \"abilities\": [{\"name\": \"doubleJump\", \"addAirJumps\": 1}, {\"name\": \"bombs\", "
                     "\"opensLocks\": true}]."};
    if (abilities.size() > std::size_t(kMaxProgressAbilities))
        return Error{"'" + pointer + "' has " + str(static_cast<long long>(abilities.size())) +
                         " entries but at most " + str(kMaxProgressAbilities) + " are allowed",
                     "Merge abilities that open the same things."};
    for (std::size_t i = 0; i < abilities.size(); ++i) {
        const std::string at = pointer + "/" + str(static_cast<long long>(i));
        Reader f(abilities[i], at, {"name", "addAirJumps", "dashDistance", "jumpSpeed", "opensLocks"});
        if (f.error) return *f.error;
        ProgressAbility ab;
        if (!f.has("name") || !abilities[i]["name"].is_string())
            return Error{"'" + at + "/name' must be the name of the ability (a string)",
                         "Name it ('doubleJump', 'dash', 'bombs'): marks and locks refer to it by name."};
        ab.name = abilities[i]["name"].get<std::string>();
        if (f.has("addAirJumps"))
            ab.addAirJumps = f.integer("addAirJumps", 0, "Extra air jumps the ability gives, 0..16.");
        if (f.has("dashDistance"))
            ab.dashDistance = f.number("dashDistance", 0.0, "Distance of the dash it gives, in the units of the game.");
        if (f.has("jumpSpeed"))
            ab.jumpSpeed = f.number("jumpSpeed", 0.0, "Upward speed of the stronger jump it gives.");
        ab.opensLocks =
            f.boolean("opensLocks", false, "true: edges can be locked with this ability's name (bombs, a key card).");
        if (f.error) return *f.error;
        out.push_back(std::move(ab));
    }
    return out;
}

// ==================================================================================================== the grid

namespace {

std::string cell_text(ProgressCell c) { return "(" + str(c.x) + "," + str(c.y) + ")"; }

// "(3,4), (5,6) and 7 more"
std::string cells_text(const std::vector<ProgressCell>& cells, std::size_t shown = 5) {
    std::string out;
    for (std::size_t i = 0; i < cells.size() && i < shown; ++i) out += (i ? ", " : "") + cell_text(cells[i]);
    if (cells.size() > shown) out += " and " + str(static_cast<long long>(cells.size() - shown)) + " more";
    return out;
}

struct Found {
    ProgressCell cell;
    int value = 0;
    ProgressMarkRole role;
};

std::string describe_role(const ProgressMarkRole& r) {
    using K = ProgressMarkRole::Kind;
    switch (r.kind) {
        case K::Start: return "the start";
        case K::Goal: return "the goal";
        case K::KeyItem: return "key " + str(r.key);
        case K::KeyLock: return "the door of key " + str(r.key);
        case K::AbilityItem: return "ability '" + r.ability + "'";
        case K::AbilityGate: return "the gate of ability '" + r.ability + "'";
    }
    return "a mark";
}

struct Region {
    int count = 0;
    int first = 0;  // cell index
    int minX = 0, minY = 0, maxX = 0, maxY = 0;
    bool needed = false;
};

GridProblem make_problem(std::string kind, std::string message, std::string hint,
                         const std::vector<ProgressCell>& cells) {
    GridProblem p;
    p.kind = std::move(kind);
    p.message = std::move(message);
    p.hint = std::move(hint);
    p.cellCount = int(cells.size());
    for (std::size_t i = 0; i < cells.size() && i < std::size_t(kMaxProblemCells); ++i) p.cells.push_back(cells[i]);
    return p;
}

}  // namespace

Result<ExtractedProgression> extract_progress_graph(const ProgressGrid& grid, const ProgressMarks& marks,
                                                    std::span<const ProgressAbility> abilities,
                                                    const ExtractOptions& options) {
    const int W = grid.width, H = grid.height;
    if (W <= 0 || H <= 0)
        return Error{"progress grid: the size " + str(W) + " x " + str(H) + " is empty",
                     "The Tilemap needs a width and a height (tiles)."};
    const std::size_t n = std::size_t(W) * std::size_t(H);
    if (grid.blocked.size() != n || grid.logic.size() != n)
        return Error{
            "progress grid: " + str(W) + " x " + str(H) + " cells need " + str(static_cast<long long>(n)) +
                " entries but blocked has " + str(static_cast<long long>(grid.blocked.size())) + " and logic has " +
                str(static_cast<long long>(grid.logic.size())),
            "The Tilemap has no logic layer, or it is not the size of the tiles: the marks live in it (write "
            "it with level.generate_progression `into`, or set the Tilemap's `logic` with scene.set_component)."};
    auto cell_of = [&](std::size_t i) { return ProgressCell{int(i % std::size_t(W)), int(i / std::size_t(W))}; };

    // ---- the marks, in row-major order
    std::map<int, std::optional<ProgressMarkRole>> roleCache;
    auto role_of = [&](int value) -> const std::optional<ProgressMarkRole>& {
        auto it = roleCache.find(value);
        if (it == roleCache.end()) it = roleCache.emplace(value, progress_mark_role(marks, value)).first;
        return it->second;
    };
    std::vector<Found> starts, goals, items;
    std::vector<std::uint8_t> isGate(n, 0);
    std::map<int, std::vector<ProgressCell>> unknown;  // value -> its cells
    for (std::size_t i = 0; i < n; ++i) {
        const int v = grid.logic[i];
        if (v == 0) continue;
        const std::optional<ProgressMarkRole>& role = role_of(v);
        if (!role) {
            unknown[v].push_back(cell_of(i));
            continue;
        }
        using K = ProgressMarkRole::Kind;
        Found f{cell_of(i), v, *role};
        switch (role->kind) {
            case K::Start: starts.push_back(f); break;
            case K::Goal: goals.push_back(f); break;
            case K::KeyItem:
            case K::AbilityItem: items.push_back(f); break;
            case K::KeyLock:
            case K::AbilityGate: isGate[i] = 1; break;
        }
    }
    auto blocked_at = [&](ProgressCell c) {
        return grid.blocked[std::size_t(c.y) * std::size_t(W) + std::size_t(c.x)] != 0;
    };

    // ---- marks on a wall
    {
        std::vector<std::string> bad;
        for (const std::vector<Found>* list : {&starts, &goals, &items})
            for (const Found& f : *list)
                if (blocked_at(f.cell))
                    bad.push_back(describe_role(f.role) + " (value " + str(f.value) + ") at cell " + cell_text(f.cell));
        if (!bad.empty()) {
            std::string what;
            for (std::size_t i = 0; i < bad.size() && i < 5; ++i) what += (i ? "; " : "") + bad[i];
            if (bad.size() > 5) what += "; and " + str(static_cast<long long>(bad.size() - 5)) + " more";
            return Error{"progress marks on a tile that blocks movement: " + what + ". Nobody can stand there",
                         "Move the mark to a floor cell, or take that tile out of `blocking` (default: the Tilemap's "
                         "solidTiles). Cells are (column,row) from the top-left."};
        }
    }
    // ---- a start and a goal
    auto unknown_hint = [&]() {
        std::string h;
        int shown = 0;
        for (const auto& [v, cells] : unknown) {
            if (++shown > 4) break;
            h += (h.empty() ? "" : ", ") + str(v);
        }
        return h.empty()
                   ? std::string()
                   : " The logic layer holds the values " + h + " that no mark uses: if one is a typo, change it.";
    };
    if (starts.empty())
        return Error{"The level has no start: no cell of the logic layer holds the start mark (value " +
                         str(marks.start) + ")",
                     "Put " + str(marks.start) +
                         " in the logic layer on the floor cell where the player starts, or "
                         "pass `marks.start` with the value you use." +
                         unknown_hint()};
    if (goals.empty())
        return Error{"The level has no goal: no cell of the logic layer holds the goal mark (value " + str(marks.goal) +
                         ")",
                     "Put " + str(marks.goal) +
                         " in the logic layer on the floor cell that ends the level, or pass "
                         "`marks.goal` with the value you use." +
                         unknown_hint()};

    // ---- rooms: the 4-connected walkable cells that are not gates
    std::vector<int> region(n, -1);
    std::vector<Region> regions;
    {
        std::vector<std::size_t> queue;
        const int dx[4] = {1, -1, 0, 0}, dy[4] = {0, 0, 1, -1};
        for (std::size_t s = 0; s < n; ++s) {
            if (region[s] >= 0 || grid.blocked[s] || isGate[s]) continue;
            const int id = int(regions.size());
            Region r;
            r.first = int(s);
            r.minX = r.maxX = int(s % std::size_t(W));
            r.minY = r.maxY = int(s / std::size_t(W));
            queue.clear();
            queue.push_back(s);
            region[s] = id;
            for (std::size_t head = 0; head < queue.size(); ++head) {
                const std::size_t i = queue[head];
                const int x = int(i % std::size_t(W)), y = int(i / std::size_t(W));
                ++r.count;
                r.minX = std::min(r.minX, x);
                r.maxX = std::max(r.maxX, x);
                r.minY = std::min(r.minY, y);
                r.maxY = std::max(r.maxY, y);
                for (int d = 0; d < 4; ++d) {
                    const int nx = x + dx[d], ny = y + dy[d];
                    if (nx < 0 || ny < 0 || nx >= W || ny >= H) continue;
                    const std::size_t j = std::size_t(ny) * std::size_t(W) + std::size_t(nx);
                    if (region[j] >= 0 || grid.blocked[j] || isGate[j]) continue;
                    region[j] = id;
                    queue.push_back(j);
                }
            }
            regions.push_back(r);
        }
    }
    auto region_at = [&](ProgressCell c) { return region[std::size_t(c.y) * std::size_t(W) + std::size_t(c.x)]; };
    auto one_room = [&](const std::vector<Found>& list, const char* what) -> Result<int> {
        const int first = region_at(list.front().cell);
        for (const Found& f : list)
            if (region_at(f.cell) != first) {
                std::vector<ProgressCell> cells;
                for (const Found& g : list) cells.push_back(g.cell);
                return Error{std::string("The level has ") + what + " marks in different rooms: " + cells_text(cells) +
                                 " (a gate or a wall lies between them)",
                             std::string("Keep one ") + what + " mark (value " + str(list.front().value) +
                                 "), or put them in the same room."};
            }
        return first;
    };
    auto startRegion = one_room(starts, "start");
    if (!startRegion.ok()) return startRegion.error();
    auto goalRegion = one_room(goals, "goal");
    if (!goalRegion.ok()) return goalRegion.error();
    regions[std::size_t(*startRegion)].needed = true;
    regions[std::size_t(*goalRegion)].needed = true;
    for (const Found& f : items) regions[std::size_t(region_at(f.cell))].needed = true;

    // ---- gates: runs of 4-connected cells with the same mark, and the rooms next to each
    struct Gate {
        int value = 0;
        std::vector<ProgressCell> cells;
        std::set<int> sides;       // old region ids
        bool touchesGate = false;  // a cell of another gate value lies next to it
        ProgressCell touched;
    };
    std::vector<Gate> gates;
    {
        std::vector<std::uint8_t> seen(n, 0);
        std::vector<std::size_t> queue;
        const int dx[4] = {1, -1, 0, 0}, dy[4] = {0, 0, 1, -1};
        for (std::size_t s = 0; s < n; ++s) {
            if (!isGate[s] || seen[s]) continue;
            Gate g;
            g.value = grid.logic[s];
            queue.clear();
            queue.push_back(s);
            seen[s] = 1;
            std::vector<std::size_t> members;
            for (std::size_t head = 0; head < queue.size(); ++head) {
                const std::size_t i = queue[head];
                members.push_back(i);
                const int x = int(i % std::size_t(W)), y = int(i / std::size_t(W));
                for (int d = 0; d < 4; ++d) {
                    const int nx = x + dx[d], ny = y + dy[d];
                    if (nx < 0 || ny < 0 || nx >= W || ny >= H) continue;
                    const std::size_t j = std::size_t(ny) * std::size_t(W) + std::size_t(nx);
                    if (region[j] >= 0) g.sides.insert(region[j]);
                    if (isGate[j] && grid.logic[j] != g.value && !g.touchesGate) {
                        g.touchesGate = true;
                        g.touched = cell_of(j);
                    }
                    if (isGate[j] && !seen[j] && grid.logic[j] == g.value) {
                        seen[j] = 1;
                        queue.push_back(j);
                    }
                }
            }
            std::sort(members.begin(), members.end());
            for (std::size_t i : members) g.cells.push_back(cell_of(i));
            for (int r : g.sides) regions[std::size_t(r)].needed = true;
            gates.push_back(std::move(g));
        }
    }

    // ---- the rooms that matter, numbered by their first cell
    ExtractedProgression out;
    std::vector<int> newId(regions.size(), -1);
    int dropped = 0;
    for (std::size_t r = 0; r < regions.size(); ++r) {
        if (!regions[r].needed) {
            ++dropped;
            continue;
        }
        newId[r] = int(out.graph.rooms.size());
        ProgressRoom room;
        room.id = newId[r];
        room.x = regions[r].minX;
        room.y = regions[r].minY;
        room.w = regions[r].maxX - regions[r].minX + 1;
        room.h = regions[r].maxY - regions[r].minY + 1;
        out.graph.rooms.push_back(room);
        out.roomCell.push_back(cell_of(std::size_t(regions[r].first)));
        out.roomCells.push_back(regions[r].count);
    }
    if (dropped > 0)
        out.notes.push_back(str(dropped) +
                            " walkable area(s) hold no start, goal, item or gate and touch no gate: they are "
                            "left out of the check.");
    if (out.graph.rooms.size() > std::size_t(kMaxProgressRooms))
        return Error{
            "The level has " + str(static_cast<long long>(out.graph.rooms.size())) +
                " separate areas that hold a mark or touch a gate, but at most " + str(kMaxProgressRooms) +
                " can be checked",
            "Join areas that only walls keep apart, take marks out of side areas, or check the level in parts."};
    if (items.size() > std::size_t(kMaxProgressItems))
        return Error{"The level has " + str(static_cast<long long>(items.size())) +
                         " key and ability marks, but at most " + str(kMaxProgressItems) + " can be checked",
                     "Check the level in parts (one key set at a time), or remove the marks of items nobody needs."};
    out.graph.start = newId[std::size_t(*startRegion)];
    out.graph.goal = newId[std::size_t(*goalRegion)];
    out.startCell = starts.front().cell;
    out.goalCell = goals.front().cell;

    // ---- items
    for (const Found& f : items) {
        ProgressItem it;
        it.room = newId[std::size_t(region_at(f.cell))];
        if (f.role.kind == ProgressMarkRole::Kind::KeyItem) {
            it.kind = ItemKind::Key;
            it.key = f.role.key;
            it.consumable = options.consumableKeys;
        } else {
            it.kind = ItemKind::Ability;
            it.ability = f.role.ability;
        }
        out.graph.items.push_back(it);
        out.itemCells.push_back(f.cell);
        out.itemValue.push_back(f.value);
    }

    // ---- edges
    out.abilities.assign(abilities.begin(), abilities.end());
    if (out.graph.start == out.graph.goal)
        out.problems.push_back(make_problem(
            "goal_not_behind_a_gate",
            "The start at (" + str(out.startCell.x) + "," + str(out.startCell.y) + ") and the goal at (" +
                str(out.goalCell.x) + "," + str(out.goalCell.y) +
                ") are in the same walkable area: the player walks to the goal without opening any door or gate",
            "Close the way between them with a gate (mark every cell across the width of the corridor), or check that "
            "the "
            "start and goal marks are where you meant.",
            {out.startCell, out.goalCell}));
    for (const Gate& g : gates) {
        const ProgressMarkRole& role = *role_of(g.value);
        const bool isKey = role.kind == ProgressMarkRole::Kind::KeyLock;
        const std::string what = describe_role(role);
        const std::string neighbour =
            g.touchesGate
                ? ". It lies next to a gate of another value at (" + str(g.touched.x) + "," + str(g.touched.y) +
                      "): two gates with no floor between them are not read as a passage between each other, so "
                      "this one counts only the floor next to it"
                : std::string();
        if (g.sides.size() < 2) {
            if (g.sides.empty())
                out.problems.push_back(make_problem(
                    "gate_no_side",
                    what + " (value " + str(g.value) + ") at " + cells_text(g.cells) +
                        " touches no walkable cell: it is surrounded by walls and locks nothing" + neighbour,
                    "Put it in a corridor between two rooms, or remove the mark.", g.cells));
            else
                out.problems.push_back(make_problem(
                    "gate_one_side",
                    what + " (value " + str(g.value) + ") at " + cells_text(g.cells) +
                        " touches only one area: either the cells on both sides of it are joined by a path that does "
                        "not "
                        "cross it (a corridor wider than the mark, so the lock can be walked around), or nothing lies "
                        "behind it. It locks nothing" +
                        neighbour,
                    "Mark every cell across the width of the corridor with the same value (cells that touch are one "
                    "gate), "
                    "or close the way around it with walls.",
                    g.cells));
            continue;
        }
        if (g.sides.size() > 2)
            out.problems.push_back(make_problem("gate_many_sides",
                                                what + " (value " + str(g.value) + ") at " + cells_text(g.cells) +
                                                    " touches " + str(static_cast<long long>(g.sides.size())) +
                                                    " areas: it is checked as a door between every pair of them",
                                                "If it should lock one passage, mark one corridor cell per door, with "
                                                "cells that touch only when they are "
                                                "one door.",
                                                g.cells));
        const std::vector<int> sides(g.sides.begin(), g.sides.end());
        for (std::size_t a = 0; a < sides.size(); ++a)
            for (std::size_t b = a + 1; b < sides.size(); ++b) {
                if (out.graph.edges.size() >= std::size_t(kMaxProgressEdges))
                    return Error{"The level has more than " + str(kMaxProgressEdges) + " passages between its areas",
                                 "Check the level in parts, or join areas that only walls keep apart."};
                ProgressEdge e;
                e.roomA = newId[std::size_t(sides[a])];
                e.roomB = newId[std::size_t(sides[b])];
                if (isKey) {
                    e.lock.kind = LockKind::Key;
                    e.lock.key = role.key;
                    e.tag = "door of key " + str(role.key);
                } else {
                    e.lock.kind = LockKind::Ability;
                    e.lock.ability = role.ability;
                    e.tag = "lock of '" + role.ability + "'";
                    for (ProgressAbility& ab : out.abilities)
                        if (ab.name == role.ability) ab.opensLocks = true;
                }
                out.graph.edges.push_back(e);
                out.edgeCells.push_back(g.cells);
                out.edgeValue.push_back(g.value);
            }
    }

    // ---- marks nothing uses
    if (!unknown.empty()) {
        std::vector<std::string> candidates;
        candidates.push_back(str(marks.start));
        candidates.push_back(str(marks.goal));
        for (const auto& [k, v] : marks.keys) candidates.push_back(str(v));
        for (const auto& [k, v] : marks.locks) candidates.push_back(str(v));
        for (const auto& [k, v] : marks.abilityItems) candidates.push_back(str(v));
        for (const auto& [k, v] : marks.abilityGates) candidates.push_back(str(v));
        int shown = 0;
        for (const auto& [v, cells] : unknown) {
            if (++shown > 8) {
                out.notes.push_back(str(static_cast<long long>(unknown.size()) - 8) +
                                    " more logic value(s) that no mark uses are not listed.");
                break;
            }
            out.problems.push_back(
                make_problem("unknown_mark",
                             "The logic value " + str(v) + " at " + cells_text(cells) + " (" +
                                 str(static_cast<long long>(cells.size())) +
                                 " cell(s)) is not a mark: it is ignored. " + did_you_mean(str(v), candidates),
                             "If it is a typo of a mark (start " + str(marks.start) + ", goal " + str(marks.goal) +
                                 ", the others are in `marks` of the result), fix the cell; if a Tilemap.rules layer "
                                 "uses it (ground, "
                                 "water...), ignore this.",
                             cells));
        }
    }
    return out;
}

// ==================================================================================================== the proof

Result<ProgressReport> prove_extracted(const ExtractedProgression& ex, const MovementModel& model,
                                       const ProveOptions& options) {
    if (ex.graph.start != ex.graph.goal) return prove_progression(ex.graph, model, ex.abilities, options);
    ProgressReport r;  // nothing stands between the start and the goal: there is no graph to search
    r.solvable = true;
    r.exhaustive = true;
    r.route = {ex.graph.start};
    r.criticalPath = {ex.graph.start};
    r.statesExplored = 1;
    return r;
}

Result<std::vector<int>> unneeded_extracted(const ExtractedProgression& ex, const MovementModel& model,
                                            const ProveOptions& options) {
    if (ex.graph.start != ex.graph.goal) return unneeded_items(ex.graph, model, ex.abilities, options);
    std::vector<int> all;  // no door between the start and the goal: no item is needed
    for (std::size_t i = 0; i < ex.graph.items.size(); ++i) all.push_back(int(i));
    return all;
}

// ==================================================================================================== the proof as JSON

namespace {

Json ints_json(const std::vector<int>& v) {
    Json a = Json::array();
    for (int i : v) a.push_back(i);
    return a;
}

}  // namespace

Json progress_report_to_json(const ProgressReport& rp) {
    Json pickups = Json::array(), areas = Json::array(), traps = Json::array(), problems = Json::array();
    for (const ProgressPickup& p : rp.pickups)
        pickups.push_back(Json::object({{"item", p.item}, {"room", p.room}, {"step", p.step}}));
    for (const std::vector<int>& area : rp.optionalAreas) areas.push_back(ints_json(area));
    for (const ProgressTrap& t : rp.traps)
        traps.push_back(Json::object({{"room", t.room},
                                      {"fromRoom", t.fromRoom},
                                      {"edge", t.edge},
                                      {"heldItems", ints_json(t.heldItems)},
                                      {"spentDoors", ints_json(t.spentDoors)},
                                      {"trappedRooms", ints_json(t.trappedRooms)},
                                      {"routeToTrap", ints_json(t.routeToTrap)},
                                      {"message", t.message},
                                      {"hint", t.hint}}));
    for (const ProgressProblem& p : rp.problems)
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
    return proof;
}

}  // namespace fa::levelgen
