// Keys, locks and abilities: movement reach, the proof of a progression graph and the generator (fa/scene/level_progress.h).
#include "fa/scene/level_progress.h"

#include <algorithm>
#include <bit>
#include <cmath>
#include <cstdio>
#include <map>
#include <set>
#include <unordered_map>
#include <utility>

#include "fa/core/math.h"
#include "fa/core/strings.h"
#include "fa/scene/wfc.h"

namespace fa::levelgen {

namespace {

constexpr double kMaxMovementValue = 1.0e9;
constexpr double kMinGravity = 1.0e-6;
constexpr int kMaxNeed = 1000000;
constexpr std::size_t kMaxReportedTraps = 64;

std::string num(double v) {
    char buf[32];
    std::snprintf(buf, sizeof buf, "%g", v);
    return buf;
}

std::string str(int v) { return std::to_string(v); }

bool finite_in(double v, double lo, double hi) { return v >= lo && v <= hi; }  // false for NaN and infinities

Error bad_move(const std::string& field, const std::string& value, const std::string& rule, const std::string& hint) {
    return Error{"movement model: " + field + " is " + value + " but must be " + rule, hint};
}

// floor of a value in cells, rounded to 1e-6 first so a value like 2.9999999 (float noise) counts as 3.
int floor_cells(double v) {
    if (std::isnan(v)) return 0;
    double c = std::clamp(v, 0.0, 1.0e6);  // clamped before narrowing
    return int(std::floor(std::round(c * 1.0e6) / 1.0e6));
}

Error bad_graph(const std::string& pointer, const std::string& what, const std::string& hint) {
    return Error{"progression graph " + pointer + ": " + what, hint};
}

std::string room_name(const ProgressGraph& g, int r) {
    if (r < 0 || r >= int(g.rooms.size())) return "room " + str(r);
    const ProgressRoom& room = g.rooms[std::size_t(r)];
    if (room.junction) return "corridor junction " + str(r);
    return room.tag.empty() ? "room " + str(r) : "room " + str(r) + " ('" + room.tag + "')";
}

std::string item_name(const ProgressItem& it) {
    return it.kind == ItemKind::Key ? "key " + str(it.key) : "ability '" + it.ability + "'";
}

std::string door_name(const ProgressGraph& g, int e) {
    const ProgressEdge& ed = g.edges[std::size_t(e)];
    std::string what = ed.tag.empty() ? "the passage" : "'" + ed.tag + "'";
    return what + " between " + room_name(g, ed.roomA) + " and " + room_name(g, ed.roomB);
}

std::string join_rooms(const ProgressGraph& g, const std::vector<int>& rooms) {
    std::string s;
    for (std::size_t i = 0; i < rooms.size(); ++i) {
        if (i) s += " -> ";
        s += room_name(g, rooms[i]);
    }
    return s;
}

std::vector<int> bits_of(std::uint64_t mask) {
    std::vector<int> out;
    for (int i = 0; i < 64; ++i)
        if ((mask >> i) & 1u) out.push_back(i);
    return out;
}

}  // namespace

// ==================================================================================================== movement

Result<void> validate_movement(const MovementModel& m) {
    if (!(m.tileSize > 0.0 && m.tileSize <= kMaxMovementValue))
        return bad_move("tileSize", num(m.tileSize), "a positive number",
                        "Use the size of one level cell in the units of the game (16 for 16-pixel tiles).");
    if (!(m.gravity >= kMinGravity && m.gravity <= kMaxMovementValue))
        return bad_move("gravity", num(m.gravity), "at least 0.000001",
                        "Use the downward acceleration your player script applies, in units per second squared (the "
                        "scene's gravity2D).");
    if (!finite_in(m.runSpeed, 0.0, kMaxMovementValue))
        return bad_move("runSpeed", num(m.runSpeed), "0 or more",
                        "Use the horizontal speed of the player while it jumps, in units per second.");
    if (!finite_in(m.jumpSpeed, 0.0, kMaxMovementValue))
        return bad_move("jumpSpeed", num(m.jumpSpeed), "0 or more",
                        "Use the upward speed at the start of a jump, in units per second.");
    if (m.airJumps < 0 || m.airJumps > kMaxAirJumps)
        return bad_move("airJumps", str(m.airJumps), "0 to " + str(kMaxAirJumps), "1 is a double jump.");
    if (!finite_in(m.dashDistance, 0.0, kMaxMovementValue))
        return bad_move("dashDistance", num(m.dashDistance), "0 or more",
                        "Use the distance one dash covers, in the units of the game; 0 means no dash.");
    return {};
}

Result<void> validate_abilities(std::span<const ProgressAbility> abilities) {
    if (abilities.size() > std::size_t(kMaxProgressAbilities))
        return Error{"progression abilities: " + std::to_string(abilities.size()) + " abilities but at most " +
                         str(kMaxProgressAbilities) + " are allowed",
                     "Merge abilities that open the same things."};
    std::set<std::string> seen;
    for (std::size_t i = 0; i < abilities.size(); ++i) {
        const ProgressAbility& a = abilities[i];
        std::string p = "/abilities/" + std::to_string(i);
        if (a.name.empty())
            return Error{"progression ability " + p + "/name: the name is empty",
                         "Name the ability ('doubleJump', 'dash', 'bombs')."};
        if (!seen.insert(a.name).second)
            return Error{"progression ability " + p + "/name: '" + a.name + "' is used twice",
                         "Ability names are unique."};
        if (a.addAirJumps && (*a.addAirJumps < 0 || *a.addAirJumps > kMaxAirJumps))
            return Error{"progression ability " + p + "/addAirJumps: " + str(*a.addAirJumps) + " is not in 0 to " +
                             str(kMaxAirJumps),
                         "1 turns a jump into a double jump."};
        if (a.dashDistance && !finite_in(*a.dashDistance, 0.0, kMaxMovementValue))
            return Error{"progression ability " + p + "/dashDistance: " + num(*a.dashDistance) +
                             " is not a number of 0 or more",
                         "Use the distance of one dash in the units of the game."};
        if (a.jumpSpeed && !finite_in(*a.jumpSpeed, 0.0, kMaxMovementValue))
            return Error{"progression ability " + p + "/jumpSpeed: " + num(*a.jumpSpeed) +
                             " is not a number of 0 or more",
                         "Use the upward speed of the stronger jump."};
    }
    return {};
}

Result<MovementModel> apply_abilities(const MovementModel& model, std::span<const ProgressAbility> held) {
    if (auto r = validate_movement(model); !r.ok()) return r.error();
    if (auto r = validate_abilities(held); !r.ok()) return r.error();
    MovementModel m = model;
    for (const ProgressAbility& a : held) {
        if (a.addAirJumps) m.airJumps = std::min(kMaxAirJumps, m.airJumps + *a.addAirJumps);
        if (a.dashDistance) m.dashDistance = std::max(m.dashDistance, *a.dashDistance);
        if (a.jumpSpeed) m.jumpSpeed = std::max(m.jumpSpeed, *a.jumpSpeed);
    }
    return m;
}

Result<MovementReach> movement_reach(const MovementModel& m) {
    if (auto r = validate_movement(m); !r.ok()) return r.error();
    double jumps = double(m.airJumps) + 1.0;
    double height = m.jumpSpeed * m.jumpSpeed / (2.0 * m.gravity) * jumps;
    double airtime = 2.0 * m.jumpSpeed / m.gravity * jumps;
    MovementReach r;
    r.jumpHeight = floor_cells(height / m.tileSize);
    r.gap = floor_cells((m.runSpeed * airtime + m.dashDistance) / m.tileSize);
    return r;
}

// ==================================================================================================== the graph

Result<void> validate_progress_graph(const ProgressGraph& g, std::span<const ProgressAbility> abilities) {
    if (auto r = validate_abilities(abilities); !r.ok()) return r;
    std::vector<std::string> names;
    for (const ProgressAbility& a : abilities) names.push_back(a.name);
    auto find_ability = [&](const std::string& n) -> const ProgressAbility* {
        for (const ProgressAbility& a : abilities)
            if (a.name == n) return &a;
        return nullptr;
    };
    if (g.rooms.size() < 2 || g.rooms.size() > std::size_t(kMaxProgressRooms))
        return bad_graph("/rooms",
                         std::to_string(g.rooms.size()) + " rooms but a graph has 2 to " + str(kMaxProgressRooms),
                         "Split a bigger level into areas and prove each one.");
    if (g.edges.size() > std::size_t(kMaxProgressEdges))
        return bad_graph(
            "/edges", std::to_string(g.edges.size()) + " edges but at most " + str(kMaxProgressEdges) + " are allowed",
            "Merge doors that join the same rooms.");
    if (g.items.size() > std::size_t(kMaxProgressItems))
        return bad_graph(
            "/items", std::to_string(g.items.size()) + " items but at most " + str(kMaxProgressItems) + " are allowed",
            "Prove the level in areas.");
    int n = int(g.rooms.size());
    for (int i = 0; i < n; ++i)
        if (g.rooms[std::size_t(i)].id != i)
            return bad_graph("/rooms/" + str(i) + "/id",
                             "is " + str(g.rooms[std::size_t(i)].id) + " but must equal the index " + str(i),
                             "Number the rooms 0, 1, 2... in order.");
    if (g.start < 0 || g.start >= n)
        return bad_graph("/start", str(g.start) + " is not a room (0 to " + str(n - 1) + ")",
                         "Name the room where the player starts.");
    if (g.goal < 0 || g.goal >= n)
        return bad_graph("/goal", str(g.goal) + " is not a room (0 to " + str(n - 1) + ")",
                         "Name the room the player must reach.");
    if (g.start == g.goal)
        return bad_graph("/goal", "is the start room " + str(g.start), "Start and goal must be different rooms.");

    std::map<int, bool> keyConsumable;
    for (std::size_t i = 0; i < g.items.size(); ++i) {
        const ProgressItem& it = g.items[i];
        std::string p = "/items/" + std::to_string(i);
        if (it.room < 0 || it.room >= n)
            return bad_graph(p + "/room", str(it.room) + " is not a room (0 to " + str(n - 1) + ")",
                             "Put the item in a room of the graph.");
        if (it.kind == ItemKind::Ability) {
            if (!find_ability(it.ability))
                return bad_graph(p + "/ability",
                                 "'" + it.ability + "' is not one of the abilities" + did_you_mean(it.ability, names),
                                 "Pass the ability in the abilities list of the proof.");
            if (it.consumable)
                return bad_graph(p + "/consumable", "an ability cannot be consumable", "Only keys are used up.");
        } else {
            auto f = keyConsumable.find(it.key);
            if (f == keyConsumable.end())
                keyConsumable[it.key] = it.consumable;
            else if (f->second != it.consumable)
                return bad_graph(
                    p + "/consumable", "key " + str(it.key) + " is consumable in one item and not in another",
                    "All items of one key id must agree: a key opens every door of its id or is used up by one.");
        }
    }
    int spendable = 0;
    for (std::size_t i = 0; i < g.edges.size(); ++i) {
        const ProgressEdge& e = g.edges[std::size_t(i)];
        std::string p = "/edges/" + std::to_string(i);
        if (e.roomA < 0 || e.roomA >= n)
            return bad_graph(p + "/roomA", str(e.roomA) + " is not a room (0 to " + str(n - 1) + ")",
                             "Join two rooms of the graph.");
        if (e.roomB < 0 || e.roomB >= n)
            return bad_graph(p + "/roomB", str(e.roomB) + " is not a room (0 to " + str(n - 1) + ")",
                             "Join two rooms of the graph.");
        if (e.roomA == e.roomB)
            return bad_graph(p, "joins room " + str(e.roomA) + " to itself", "An edge joins two different rooms.");
        const std::pair<const char*, int> needs[3] = {
            {"needJumpHeight", e.needJumpHeight}, {"needJumpHeightBack", e.needJumpHeightBack}, {"needGap", e.needGap}};
        for (const auto& [field, v] : needs)
            if (v < 0 || v > kMaxNeed)
                return bad_graph(p + "/" + field, str(v) + " is not in 0 to " + str(kMaxNeed),
                                 "Use whole cells; 0 means no need.");
        if (e.lock.kind == LockKind::Ability) {
            const ProgressAbility* a = find_ability(e.lock.ability);
            if (!a)
                return bad_graph(p + "/lock/ability",
                                 "'" + e.lock.ability + "' is not one of the abilities" +
                                     did_you_mean(e.lock.ability, names),
                                 "Pass the ability in the abilities list of the proof.");
            if (!a->opensLocks)
                return bad_graph(p + "/lock/ability",
                                 "ability '" + e.lock.ability + "' only changes the movement and cannot open a lock",
                                 "Set opensLocks on the ability (bombs, a key card), or use needJumpHeight / needGap "
                                 "on the edge for a movement ability.");
        } else if (e.lock.kind == LockKind::Key) {
            auto f = keyConsumable.find(e.lock.key);
            if (f != keyConsumable.end() && f->second) ++spendable;
        }
    }
    if (spendable > kMaxSpendableDoors)
        return bad_graph("/edges",
                         str(spendable) + " doors need a consumable key but at most " + str(kMaxSpendableDoors) +
                             " are allowed",
                         "Prove the level in areas.");
    return {};
}

// ==================================================================================================== the proof

namespace {

struct Arc {
    int edge = 0;
    int to = 0;
    bool forward = true;
};

struct KeyInfo {
    int id = 0;
    bool consumable = false;
    std::uint64_t itemMask = 0;
    std::uint64_t spendMask = 0;
    int doors = 0;  // edges locked with this key
};

struct St {
    int pos = 0;
    std::uint64_t items = 0;
    std::uint64_t opened = 0;
    std::uint32_t abil = 0;
    int parent = -1;
    int via = -1;  // edge * 2 + (forward ? 0 : 1)
};

struct StKey {
    int pos;
    std::uint64_t items;
    std::uint64_t opened;
    bool operator==(const StKey& o) const { return pos == o.pos && items == o.items && opened == o.opened; }
};
struct StKeyHash {
    std::size_t operator()(const StKey& k) const {
        std::uint64_t h = std::uint64_t(k.pos) * 0x9E3779B97F4A7C15ULL;
        h ^= k.items + 0x7F4A7C159E3779B9ULL + (h << 6) + (h >> 2);
        h ^= k.opened * 0xC2B2AE3D27D4EB4FULL + (h << 6) + (h >> 2);
        return std::size_t(h);
    }
};

struct Prepared {
    const ProgressGraph* g = nullptr;
    MovementModel base;
    std::vector<ProgressAbility> abilities;
    std::vector<int> itemAbility;             // per item: ability index or -1
    std::vector<std::uint64_t> roomItems;     // per room: mask of the items lying there
    std::vector<std::uint64_t> abilityItems;  // per ability: mask of the items that give it
    std::vector<KeyInfo> keys;
    std::vector<int> edgeKey;      // per edge: index in keys or -1
    std::vector<int> edgeAbility;  // per edge: ability index or -1
    std::vector<int> edgeSpend;    // per edge: bit in `opened` or -1
    std::vector<std::vector<Arc>> adj;
    std::map<std::uint32_t, MovementReach> reachCache;

    MovementReach reach_for(std::uint32_t abil) {
        auto f = reachCache.find(abil);
        if (f != reachCache.end()) return f->second;
        std::vector<ProgressAbility> held;
        for (std::size_t i = 0; i < abilities.size(); ++i)
            if ((abil >> i) & 1u) held.push_back(abilities[i]);
        MovementReach r;
        auto m = apply_abilities(base, held);
        if (m.ok()) {
            auto rr = movement_reach(m.value());
            if (rr.ok()) r = rr.value();
        }
        reachCache[abil] = r;
        return r;
    }

    std::uint32_t abil_of(std::uint64_t items) const {
        std::uint32_t a = 0;
        for (std::size_t i = 0; i < abilityItems.size(); ++i)
            if (items & abilityItems[i]) a |= 1u << i;
        return a;
    }
};

Result<Prepared> prepare(const ProgressGraph& g, const MovementModel& model,
                         std::span<const ProgressAbility> abilities) {
    if (auto r = validate_movement(model); !r.ok()) return r.error();
    if (auto r = validate_progress_graph(g, abilities); !r.ok()) return r.error();
    Prepared P;
    P.g = &g;
    P.base = model;
    P.abilities.assign(abilities.begin(), abilities.end());
    auto ability_index = [&](const std::string& n) {
        for (std::size_t i = 0; i < P.abilities.size(); ++i)
            if (P.abilities[i].name == n) return int(i);
        return -1;
    };
    std::map<int, int> keyIndex;
    for (const ProgressItem& it : g.items)
        if (it.kind == ItemKind::Key && !keyIndex.count(it.key)) {
            keyIndex[it.key] = int(P.keys.size());
            KeyInfo k;
            k.id = it.key;
            k.consumable = it.consumable;
            P.keys.push_back(k);
        }
    // keys locked on edges but with no item: still need an entry (they can never be opened)
    for (const ProgressEdge& e : g.edges)
        if (e.lock.kind == LockKind::Key && !keyIndex.count(e.lock.key)) {
            keyIndex[e.lock.key] = int(P.keys.size());
            KeyInfo k;
            k.id = e.lock.key;
            P.keys.push_back(k);
        }
    P.roomItems.assign(g.rooms.size(), 0);
    P.abilityItems.assign(P.abilities.size(), 0);
    P.itemAbility.assign(g.items.size(), -1);
    for (std::size_t i = 0; i < g.items.size(); ++i) {
        const ProgressItem& it = g.items[i];
        std::uint64_t bit = std::uint64_t(1) << i;
        P.roomItems[std::size_t(it.room)] |= bit;
        if (it.kind == ItemKind::Ability) {
            int a = ability_index(it.ability);
            P.itemAbility[i] = a;
            P.abilityItems[std::size_t(a)] |= bit;
        } else {
            P.keys[std::size_t(keyIndex[it.key])].itemMask |= bit;
        }
    }
    P.edgeKey.assign(g.edges.size(), -1);
    P.edgeAbility.assign(g.edges.size(), -1);
    P.edgeSpend.assign(g.edges.size(), -1);
    P.adj.assign(g.rooms.size(), {});
    int spendBit = 0;
    for (std::size_t i = 0; i < g.edges.size(); ++i) {
        const ProgressEdge& e = g.edges[i];
        if (e.lock.kind == LockKind::Key) {
            int ki = keyIndex[e.lock.key];
            P.edgeKey[i] = ki;
            ++P.keys[std::size_t(ki)].doors;
            if (P.keys[std::size_t(ki)].consumable) {
                P.edgeSpend[i] = spendBit;
                P.keys[std::size_t(ki)].spendMask |= std::uint64_t(1) << spendBit;
                ++spendBit;
            }
        } else if (e.lock.kind == LockKind::Ability) {
            P.edgeAbility[i] = ability_index(e.lock.ability);
        }
        P.adj[std::size_t(e.roomA)].push_back({int(i), e.roomB, true});
        if (!e.oneWay) P.adj[std::size_t(e.roomB)].push_back({int(i), e.roomA, false});
    }
    return P;
}

// The state after taking `a` from `s`, or false when the movement or the lock stops the player.
bool take_arc(Prepared& P, const St& s, const Arc& a, St& out) {
    const ProgressEdge& e = P.g->edges[std::size_t(a.edge)];
    MovementReach r = P.reach_for(s.abil);
    int needH = a.forward ? e.needJumpHeight : e.needJumpHeightBack;
    if (needH > r.jumpHeight || e.needGap > r.gap) return false;
    out = s;
    out.pos = a.to;
    out.parent = -1;
    out.via = a.edge * 2 + (a.forward ? 0 : 1);
    if (e.lock.kind == LockKind::Ability) {
        if (!((s.abil >> P.edgeAbility[std::size_t(a.edge)]) & 1u)) return false;
    } else if (e.lock.kind == LockKind::Key) {
        const KeyInfo& k = P.keys[std::size_t(P.edgeKey[std::size_t(a.edge)])];
        if (!k.consumable) {
            if (!(s.items & k.itemMask)) return false;
        } else {
            int bit = P.edgeSpend[std::size_t(a.edge)];
            if (!((s.opened >> bit) & 1u)) {
                int avail = std::popcount(s.items & k.itemMask) - std::popcount(s.opened & k.spendMask);
                if (avail <= 0) return false;
                out.opened |= std::uint64_t(1) << bit;
            }
        }
    }
    std::uint64_t add = P.roomItems[std::size_t(a.to)] & ~out.items;
    if (add) {
        out.items |= add;
        out.abil = P.abil_of(out.items);
    }
    return true;
}

// Why can't a player in `from` take edge `e` towards `to` with everything lying in the rooms the search visited?
// Returns the text and a hint, or an empty text when no single requirement explains it.
std::pair<std::string, std::string> explain_block(Prepared& P, int e, bool forward, const std::vector<char>& visited,
                                                  std::uint64_t anyItems, std::uint32_t anyAbil) {
    const ProgressGraph& g = *P.g;
    const ProgressEdge& ed = g.edges[std::size_t(e)];
    MovementReach r = P.reach_for(anyAbil);
    int needH = forward ? ed.needJumpHeight : ed.needJumpHeightBack;
    int from = forward ? ed.roomA : ed.roomB;
    if (needH > r.jumpHeight)
        return {"it climbs " + str(needH) + " cells but the best jump reachable before it is " + str(r.jumpHeight) +
                    " cells",
                "Put an ability that raises the jump (a double jump) in a room the player reaches before " +
                    room_name(g, from) + ", or lower the ledge to " + str(r.jumpHeight) + " cells or less."};
    if (ed.needGap > r.gap)
        return {"it crosses a gap of " + str(ed.needGap) + " cells but the widest gap reachable before it is " +
                    str(r.gap) + " cells",
                "Put an ability that lengthens the jump (a dash) in a room the player reaches before it, or narrow the "
                "gap to " +
                    str(r.gap) + " cells or less."};
    auto where = [&](const std::vector<int>& items) {
        std::string s;
        for (std::size_t i = 0; i < items.size(); ++i) {
            if (i) s += ", ";
            s += room_name(g, g.items[std::size_t(items[i])].room);
        }
        return s;
    };
    if (ed.lock.kind == LockKind::Key) {
        const KeyInfo& k = P.keys[std::size_t(P.edgeKey[std::size_t(e)])];
        std::vector<int> items = bits_of(k.itemMask);
        if (items.empty())
            return {"it needs key " + str(k.id) + " and no room holds that key",
                    "Add an item of key " + str(k.id) + " in a room the player reaches before this door."};
        bool inVisited = false;
        for (int i : items) inVisited = inVisited || visited[std::size_t(g.items[std::size_t(i)].room)];
        if (inVisited && k.consumable)
            return {"it needs key " + str(k.id) + ", which is used up: " + str(k.doors) + " doors need it and " +
                        str(int(items.size())) + " key(s) exist",
                    "Add keys of id " + str(k.id) +
                        ", give the doors different key ids, or make the key not consumable."};
        return {"it needs key " + str(k.id) + ", which lies in " + where(items) +
                    ", a place the player cannot reach without passing a locked door first",
                "Move key " + str(k.id) +
                    " to a room the player reaches before this door (a key behind its own door cannot be fetched)."};
    }
    if (ed.lock.kind == LockKind::Ability) {
        int ai = P.edgeAbility[std::size_t(e)];
        std::vector<int> items = bits_of(P.abilityItems[std::size_t(ai)]);
        if (items.empty())
            return {"it needs the ability '" + ed.lock.ability + "' and no room holds it",
                    "Put the ability '" + ed.lock.ability + "' in a room the player reaches before this door."};
        (void)anyItems;
        return {"it needs the ability '" + ed.lock.ability + "', which lies in " + where(items) +
                    ", a place the player cannot reach without passing this or another blocked door",
                "Move the ability '" + ed.lock.ability + "' to a room the player reaches before this door."};
    }
    return {};
}

}  // namespace

Result<ProgressReport> prove_progression(const ProgressGraph& g, const MovementModel& model,
                                         std::span<const ProgressAbility> abilities, const ProveOptions& options) {
    if (options.maxStates < 1 || options.maxStates > kMaxProveStates)
        return Error{"prove options /maxStates: " + std::to_string(options.maxStates) + " is not in 1 to " +
                         std::to_string(kMaxProveStates),
                     "The search keeps about 300 bytes per state (the state, its index entry and its transitions): "
                     "raise it only for a big level, or prove the level in areas."};
    auto prep = prepare(g, model, abilities);
    if (!prep.ok()) return prep.error();
    Prepared& P = prep.value();

    ProgressReport rep;
    std::vector<St> states;
    std::unordered_map<StKey, int, StKeyHash> index;
    std::vector<std::pair<int, int>> trans;
    const std::int64_t maxTrans = options.maxStates * 8;
    bool capHit = false;
    std::string capWhat;  // which limit stopped the search
    states.reserve(std::size_t(std::min<std::int64_t>(options.maxStates, 4096)));

    St s0;
    s0.pos = g.start;
    s0.items = P.roomItems[std::size_t(g.start)];
    s0.abil = P.abil_of(s0.items);
    states.push_back(s0);
    index[{s0.pos, s0.items, s0.opened}] = 0;
    int firstGoal = g.start == g.goal ? 0 : -1;

    for (std::size_t i = 0; i < states.size() && !capHit; ++i) {
        if (states[i].pos == g.goal) continue;  // reaching the goal ends the level
        for (const Arc& a : P.adj[std::size_t(states[i].pos)]) {
            St next;
            if (!take_arc(P, states[i], a, next)) continue;
            StKey key{next.pos, next.items, next.opened};
            auto f = index.find(key);
            int ni;
            if (f != index.end()) {
                ni = f->second;
            } else {
                if (std::int64_t(states.size()) >= options.maxStates) {
                    capHit = true;
                    capWhat = std::to_string(options.maxStates) + " states (limit /maxStates)";
                    break;
                }
                next.parent = int(i);
                ni = int(states.size());
                states.push_back(next);
                index.emplace(key, ni);
                if (next.pos == g.goal && firstGoal < 0) firstGoal = ni;
            }
            if (std::int64_t(trans.size()) >= maxTrans) {
                capHit = true;
                capWhat = std::to_string(maxTrans) + " transitions (8 x /maxStates, after " +
                          std::to_string(states.size()) + " states)";
                break;
            }
            trans.emplace_back(int(i), ni);
        }
    }
    rep.statesExplored = std::int64_t(states.size());
    rep.exhaustive = !capHit;
    if (capHit) rep.notProven = "/maxStates";

    const int nStates = int(states.size());
    std::vector<char> visited(g.rooms.size(), 0);
    std::uint64_t anyItems = 0;
    std::uint32_t anyAbil = 0;
    for (const St& s : states) {
        visited[std::size_t(s.pos)] = 1;
        anyItems |= s.items;
        anyAbil |= s.abil;
    }

    auto chain = [&](int si) {
        std::vector<int> out;
        for (int c = si; c >= 0; c = states[std::size_t(c)].parent) out.push_back(c);
        std::reverse(out.begin(), out.end());
        return out;
    };

    // the route
    std::set<int> onRoute;
    if (firstGoal >= 0) {
        rep.solvable = true;
        std::vector<int> ch = chain(firstGoal);
        std::uint64_t prevItems = 0;
        std::set<int> seen;
        for (std::size_t k = 0; k < ch.size(); ++k) {
            const St& s = states[std::size_t(ch[k])];
            rep.route.push_back(s.pos);
            if (seen.insert(s.pos).second) rep.criticalPath.push_back(s.pos);
            for (int item : bits_of(s.items & ~prevItems)) rep.pickups.push_back({item, s.pos, int(k)});
            prevItems = s.items;
        }
        onRoute = seen;
        rep.backtracking = int(rep.route.size()) - int(rep.criticalPath.size());
    }

    // optional rooms and areas (only when the search ended and found a route), unreachable rooms (only when it ended)
    const bool listOptional = rep.solvable && rep.exhaustive;
    for (int r = 0; r < int(g.rooms.size()); ++r) {
        if (g.rooms[std::size_t(r)].junction) continue;
        if (listOptional && visited[std::size_t(r)] && !onRoute.count(r)) rep.optionalRooms.push_back(r);
        if (!visited[std::size_t(r)] && rep.exhaustive) rep.unreachable.push_back(r);
    }
    if (listOptional) {
        std::set<int> opt(rep.optionalRooms.begin(), rep.optionalRooms.end());
        std::set<int> done;
        for (int r : rep.optionalRooms) {
            if (done.count(r)) continue;
            std::vector<int> area, stack{r};
            done.insert(r);
            while (!stack.empty()) {
                int c = stack.back();
                stack.pop_back();
                area.push_back(c);
                for (const ProgressEdge& e : g.edges) {
                    int o = e.roomA == c ? e.roomB : (e.roomB == c ? e.roomA : -1);
                    if (o >= 0 && opt.count(o) && done.insert(o).second) stack.push_back(o);
                }
            }
            std::sort(area.begin(), area.end());
            rep.optionalAreas.push_back(area);
        }
        for (std::size_t i = 0; i < g.items.size(); ++i)
            if (opt.count(g.items[i].room)) rep.optionalItems.push_back(int(i));
    }

    if (capHit) {
        ProgressProblem p;
        p.kind = "not_proven";
        p.message =
            "the search stopped at " + capWhat + ", pointer " + rep.notProven + ": " +
            std::string(rep.solvable ? "a route to the goal was found, but softlocks and unreachable rooms are NOT "
                                       "proven absent, and the optional rooms are not listed"
                                     : "no route to the goal was found yet, so the level is NOT proven solvable");
        p.hint = "Raise maxStates (at most " + std::to_string(kMaxProveStates) +
                 "), or reduce the optional items and one-way passages, or prove the level in areas.";
        rep.problems.push_back(p);
    }

    // the goal cannot be reached: say what blocks it
    if (!rep.solvable && rep.exhaustive) {
        for (int e = 0; e < int(g.edges.size()); ++e) {
            const ProgressEdge& ed = g.edges[std::size_t(e)];
            for (int dir = 0; dir < 2; ++dir) {
                bool forward = dir == 0;
                if (!forward && ed.oneWay) continue;
                int from = forward ? ed.roomA : ed.roomB, to = forward ? ed.roomB : ed.roomA;
                if (!visited[std::size_t(from)] || visited[std::size_t(to)]) continue;
                auto why = explain_block(P, e, forward, visited, anyItems, anyAbil);
                if (why.first.empty()) continue;
                ProgressProblem p;
                p.kind = "blocked_door";
                p.room = to;
                p.edge = e;
                p.message = "the goal cannot be reached: " + door_name(g, e) + " is the way from " +
                            room_name(g, from) + " to " + room_name(g, to) + " and " + why.first;
                p.hint = why.second;
                rep.problems.push_back(p);
            }
        }
        if (rep.problems.empty()) {
            ProgressProblem p;
            p.kind = "blocked_door";
            p.room = g.goal;
            p.message = "the goal " + room_name(g, g.goal) + " cannot be reached from " + room_name(g, g.start);
            p.hint = "Join the goal to the rest of the level with an edge that leads towards it (check the direction "
                     "of one-way edges).";
            rep.problems.push_back(p);
        }
    }

    // traps: states from which the goal cannot be reached
    if (rep.solvable && rep.exhaustive) {
        std::vector<std::vector<int>> fwd(std::size_t(nStates), std::vector<int>{}),
            rev(std::size_t(nStates), std::vector<int>{});
        for (auto [a, b] : trans) {
            fwd[std::size_t(a)].push_back(b);
            rev[std::size_t(b)].push_back(a);
        }
        std::vector<char> good(std::size_t(nStates), 0);
        std::vector<int> queue;
        for (int i = 0; i < nStates; ++i)
            if (states[std::size_t(i)].pos == g.goal) {
                good[std::size_t(i)] = 1;
                queue.push_back(i);
            }
        for (std::size_t q = 0; q < queue.size(); ++q)
            for (int p : rev[std::size_t(queue[q])])
                if (!good[std::size_t(p)]) {
                    good[std::size_t(p)] = 1;
                    queue.push_back(p);
                }
        std::size_t trapCount = 0;
        for (int i = 1; i < nStates; ++i) {
            const St& b = states[std::size_t(i)];
            if (good[std::size_t(i)] || !good[std::size_t(b.parent)]) continue;  // only the first bad state of a route
            ++trapCount;
            if (rep.traps.size() >= kMaxReportedTraps) continue;
            const St& pa = states[std::size_t(b.parent)];
            ProgressTrap t;
            t.room = b.pos;
            t.fromRoom = pa.pos;
            t.edge = b.via / 2;
            t.heldItems = bits_of(b.items);
            for (std::size_t e = 0; e < g.edges.size(); ++e)
                if (P.edgeSpend[e] >= 0 && ((b.opened >> P.edgeSpend[e]) & 1u)) t.spentDoors.push_back(int(e));
            std::set<int> bad{i};
            std::vector<int> stack{i};
            std::set<int> trapped;
            while (!stack.empty()) {
                int c = stack.back();
                stack.pop_back();
                trapped.insert(states[std::size_t(c)].pos);
                for (int nx : fwd[std::size_t(c)])
                    if (bad.insert(nx).second) stack.push_back(nx);
            }
            t.trappedRooms.assign(trapped.begin(), trapped.end());
            for (int c : chain(i)) t.routeToTrap.push_back(states[std::size_t(c)].pos);
            const ProgressEdge& ed = g.edges[std::size_t(t.edge)];
            bool forward = (b.via % 2) == 0;
            std::string held = t.heldItems.empty() ? "nothing" : "";
            for (std::size_t k = 0; k < t.heldItems.size(); ++k)
                held += (k ? ", " : "") + item_name(g.items[std::size_t(t.heldItems[k])]);
            std::string where = "after " + join_rooms(g, t.routeToTrap) + " holding " + held + ", ";
            if (b.opened != pa.opened) {
                int key = g.edges[std::size_t(t.edge)].lock.key;
                const KeyInfo& k = P.keys[std::size_t(P.edgeKey[std::size_t(t.edge)])];
                t.message = "softlock: " + where + "opening " + door_name(g, t.edge) + " uses up key " + str(key) +
                            " and the goal can never be reached again";
                t.hint = "Key " + str(key) + " opens one door and is used up, but " + str(k.doors) +
                         " doors need it and " + str(std::popcount(k.itemMask)) + " key(s) exist. Add keys of id " +
                         str(key) + ", give each door its own key id, or make the key not consumable.";
            } else if (ed.oneWay) {
                t.message = "softlock: " + where + "the one-way passage " + door_name(g, t.edge) + " drops into " +
                            room_name(g, t.room) + " and nothing there leads back to the goal";
                t.hint = "Make the passage two-way, or add an edge from " + room_name(g, t.room) +
                         " (or the rooms it leads to) back to a room that reaches the goal.";
            } else if ((forward ? ed.needJumpHeightBack : ed.needJumpHeight) > 0) {
                t.message = "softlock: " + where + "going down " + door_name(g, t.edge) + " into " +
                            room_name(g, t.room) + " cannot be undone: climbing back needs a jump of " +
                            str(forward ? ed.needJumpHeightBack : ed.needJumpHeight) +
                            " cells and the goal is out of reach from there";
                t.hint = "Put the ability that raises the jump in a room the player reaches before the drop, or give " +
                         room_name(g, t.room) + " another way out.";
            } else {
                t.message = "softlock: " + where + "entering " + room_name(g, t.room) + " through " +
                            door_name(g, t.edge) + " leaves no way to the goal with what the player holds there";
                t.hint = "Add a way out of " + room_name(g, t.room) +
                         " or put what it needs in a room reachable from there.";
            }
            ProgressProblem p;
            p.kind = "trap";
            p.room = t.room;
            p.edge = t.edge;
            p.message = t.message;
            p.hint = t.hint;
            rep.problems.push_back(p);
            rep.traps.push_back(std::move(t));
        }
        if (trapCount > rep.traps.size()) {
            ProgressProblem p;
            p.kind = "trap";
            p.message = std::to_string(trapCount - rep.traps.size()) +
                        " more points of no return are not listed (the first " + std::to_string(kMaxReportedTraps) +
                        " are)";
            p.hint = "Fix the ones listed and prove again.";
            rep.problems.push_back(p);
        }
    }

    for (int r : rep.unreachable) {
        ProgressProblem p;
        p.kind = "unreachable_room";
        p.room = r;
        p.message = room_name(g, r) + " can never be entered";
        p.hint = "Join it to a room the player can reach with an edge that leads into it (a one-way edge only goes "
                 "from roomA to roomB), or remove it. Reaching the goal ends the level, so a room that can only be "
                 "entered through the goal room counts as unreachable.";
        rep.problems.push_back(p);
    }
    return rep;
}

namespace {
// The items whose removal leaves the level solvable (`spare`) and those whose removal could not be decided because the proof
// hit maxStates (`unproven`).
Result<void> classify_items(const ProgressGraph& graph, const MovementModel& model,
                            std::span<const ProgressAbility> abilities, const ProveOptions& options,
                            std::vector<int>& spare, std::vector<int>& unproven) {
    if (auto v = validate_progress_graph(graph, abilities); !v.ok()) return v.error();
    for (std::size_t i = 0; i < graph.items.size(); ++i) {
        ProgressGraph cut = graph;
        cut.items.erase(cut.items.begin() + std::ptrdiff_t(i));
        auto r = prove_progression(cut, model, abilities, options);
        if (!r.ok()) return r.error();
        if (r->solvable)
            spare.push_back(int(i));
        else if (!r->exhaustive)
            unproven.push_back(int(i));
    }
    return {};
}
}  // namespace

Result<std::vector<int>> unneeded_items(const ProgressGraph& graph, const MovementModel& model,
                                        std::span<const ProgressAbility> abilities, const ProveOptions& options) {
    std::vector<int> spare, unproven;
    if (auto r = classify_items(graph, model, abilities, options, spare, unproven); !r.ok()) return r.error();
    // an item whose removal could not be decided counts as unneeded (the safe answer), in item order
    spare.insert(spare.end(), unproven.begin(), unproven.end());
    std::sort(spare.begin(), spare.end());
    return spare;
}

// ==================================================================================================== the graph of a layout

Result<LayoutGraph> layout_room_graph(const LevelLayout& L) {
    if (L.width < 1 || L.height < 1 || L.cells.size() != std::size_t(L.width) * std::size_t(L.height))
        return Error{"layout room graph: the layout has " + std::to_string(L.cells.size()) + " cells but width " +
                         str(L.width) + " x height " + str(L.height) + " needs " +
                         std::to_string(std::int64_t(L.width) * std::int64_t(L.height)),
                     "Pass a layout made by generate_level (or fill `cells` with width * height cells)."};
    for (std::size_t i = 0; i < L.rooms.size(); ++i) {
        const LevelRoom& r = L.rooms[i];
        if (r.id != int(i))
            return Error{"layout room graph: /rooms/" + std::to_string(i) + "/id is " + str(r.id) +
                             " but must equal the index",
                         "Number the rooms 0, 1, 2... in order, as generate_level does."};
        if (r.w < 1 || r.h < 1 || r.x < 0 || r.y < 0 || r.x + r.w > L.width || r.y + r.h > L.height)
            return Error{"layout room graph: /rooms/" + std::to_string(i) + " (" + str(r.x) + "," + str(r.y) + " " +
                             str(r.w) + "x" + str(r.h) + ") is not a rectangle inside the " + str(L.width) + " x " +
                             str(L.height) + " layout",
                         "Only layouts of the rooms method (rectangular rooms) have a room graph; caves, walk and maze "
                         "layouts do not."};
    }
    LayoutGraph out;
    ProgressGraph& g = out.graph;
    const std::size_t total = std::size_t(L.width) * std::size_t(L.height);
    std::vector<int> roomOf(total, -1);
    for (const LevelRoom& r : L.rooms) {
        g.rooms.push_back({r.id, "", r.x, r.y, r.w, r.h, false});
        for (int y = std::max(0, r.y); y < std::min(L.height, r.y + r.h); ++y)
            for (int x = std::max(0, r.x); x < std::min(L.width, r.x + r.w); ++x)
                roomOf[std::size_t(y) * std::size_t(L.width) + std::size_t(x)] = r.id;
    }
    std::vector<int> comp(total, -1);
    auto idx = [&](int x, int y) { return std::size_t(y) * std::size_t(L.width) + std::size_t(x); };
    for (int y = 0; y < L.height; ++y)
        for (int x = 0; x < L.width; ++x) {
            std::size_t start = idx(x, y);
            if (!is_walkable(L.cells[start]) || roomOf[start] >= 0 || comp[start] >= 0) continue;
            std::map<int, std::vector<int>> touching;  // room -> cells of this corridor next to it
            std::vector<std::size_t> stack{start};
            std::vector<std::size_t> cells;
            comp[start] = 1;
            while (!stack.empty()) {
                std::size_t c = stack.back();
                stack.pop_back();
                cells.push_back(c);
                int cx = int(c % std::size_t(L.width)), cy = int(c / std::size_t(L.width));
                static const int dx[4] = {1, -1, 0, 0}, dy[4] = {0, 0, 1, -1};
                for (int d = 0; d < 4; ++d) {
                    int nx = cx + dx[d], ny = cy + dy[d];
                    if (nx < 0 || ny < 0 || nx >= L.width || ny >= L.height) continue;
                    std::size_t n = idx(nx, ny);
                    if (!is_walkable(L.cells[n])) continue;
                    if (roomOf[n] >= 0) {
                        auto& v = touching[roomOf[n]];
                        if (v.empty() || v.back() != int(c)) v.push_back(int(c));
                    } else if (comp[n] < 0) {
                        comp[n] = 1;
                        stack.push_back(n);
                    }
                }
            }
            if (touching.size() < 2) continue;  // a stub: it joins nothing
            if (touching.size() == 2) {
                auto it = touching.begin();
                ProgressEdge e;
                e.roomA = it->first;
                e.roomB = std::next(it)->first;
                g.edges.push_back(e);
                std::vector<int> cut;
                std::sort(cells.begin(), cells.end());
                for (std::size_t c : cells) cut.push_back(int(c));
                out.edgeCells.push_back(std::move(cut));
            } else {
                int jn = int(g.rooms.size());
                ProgressRoom j;
                j.id = jn;
                j.junction = true;
                j.x = int(cells.front() % std::size_t(L.width));
                j.y = int(cells.front() / std::size_t(L.width));
                g.rooms.push_back(j);
                for (auto& [room, cutCells] : touching) {
                    ProgressEdge e;
                    e.roomA = room;
                    e.roomB = jn;
                    g.edges.push_back(e);
                    std::sort(cutCells.begin(), cutCells.end());
                    cutCells.erase(std::unique(cutCells.begin(), cutCells.end()), cutCells.end());
                    out.edgeCells.push_back(cutCells);
                }
            }
        }
    g.start = 0;
    g.goal = g.rooms.empty() ? 0 : int(g.rooms.size()) - 1;
    return out;
}

// ==================================================================================================== the generator

Result<void> validate_progression_options(const ProgressionOptions& o) {
    auto bad = [](const std::string& ptr, const std::string& what, const std::string& hint) -> Result<void> {
        return Error{"progression options " + ptr + ": " + what, hint};
    };
    if (o.minRooms < 2 || o.minRooms > kMaxProgressRooms)
        return bad("/minRooms", str(o.minRooms) + " is not in 2 to " + str(kMaxProgressRooms),
                   "A level needs at least a start room and a goal room.");
    if (o.maxRooms < o.minRooms || o.maxRooms > kMaxProgressRooms)
        return bad("/maxRooms",
                   str(o.maxRooms) + " is not in minRooms (" + str(o.minRooms) + ") to " + str(kMaxProgressRooms),
                   "Use the same number as minRooms for an exact count.");
    if (o.keys < 0 || o.keys > kMaxProgressionGates)
        return bad("/keys", str(o.keys) + " is not in 0 to " + str(kMaxProgressionGates),
                   "Each key locks one door of the main path.");
    if (std::size_t(o.keys) + o.abilities.size() > std::size_t(kMaxProgressionGates))
        return bad("/abilities",
                   "keys + abilities is " + std::to_string(std::size_t(o.keys) + o.abilities.size()) + " but at most " +
                       str(kMaxProgressionGates) + " gates are allowed",
                   "Use fewer gates.");
    if (!(o.sideBranchChance >= 0.0 && o.sideBranchChance <= 1.0))
        return bad("/sideBranchChance", num(o.sideBranchChance) + " is not in 0 to 1",
                   "0 puts every item on the main path, 1 puts it in a side room whenever there is one.");
    if (o.maxAttempts < 1 || o.maxAttempts > 256)
        return bad("/maxAttempts", str(o.maxAttempts) + " is not in 1 to 256",
                   "Each attempt generates a layout and proves it.");
    if (auto r = validate_movement(o.movement); !r.ok())
        return Error{"progression options /movement: " + r.error().message, r.error().hint};
    if (auto r = validate_abilities(o.abilities); !r.ok()) return r;
    if (o.prove.maxStates < 1 || o.prove.maxStates > kMaxProveStates)
        return bad("/prove/maxStates",
                   std::to_string(o.prove.maxStates) + " is not in 1 to " + std::to_string(kMaxProveStates),
                   "Use the default unless a proof reports it hit the cap.");
    // an ability that changes nothing alone cannot gate anything
    MovementReach base = movement_reach(o.movement).value();
    for (std::size_t i = 0; i < o.abilities.size(); ++i) {
        const ProgressAbility& a = o.abilities[i];
        if (a.opensLocks) continue;
        auto m = apply_abilities(o.movement, std::span<const ProgressAbility>(&a, 1));
        MovementReach r = movement_reach(m.value()).value();
        if (r.jumpHeight <= base.jumpHeight && r.gap <= base.gap)
            return bad("/abilities/" + std::to_string(i),
                       "'" + a.name + "' does not raise the reach: with it the player still jumps " +
                           str(r.jumpHeight) + " cells high and " + str(r.gap) + " cells far (without it " +
                           str(base.jumpHeight) + " and " + str(base.gap) + ")",
                       "Give it addAirJumps, a dashDistance of at least one tile or a stronger jumpSpeed, or set "
                       "opensLocks to use it as a lock like bombs.");
    }
    return validate_level_options(LevelOptions{LevelMethod::Rooms, o.layout, {}, {}, {}}, o.width, o.height);
}

namespace {

using Adj = std::vector<std::vector<std::pair<int, int>>>;  // per room: (other room, edge)

// BFS from `from`, never crossing the edges marked in `skip`; dist -1 = not reached, parent edge per room.
void bfs(const Adj& adj, int from, const std::vector<char>& skip, std::vector<int>& dist,
         std::vector<int>* parentEdge = nullptr) {
    dist.assign(adj.size(), -1);
    if (parentEdge) parentEdge->assign(adj.size(), -1);
    std::vector<int> q{from};
    dist[std::size_t(from)] = 0;
    for (std::size_t i = 0; i < q.size(); ++i)
        for (auto [to, e] : adj[std::size_t(q[i])]) {
            if (skip[std::size_t(e)] || dist[std::size_t(to)] >= 0) continue;
            dist[std::size_t(to)] = dist[std::size_t(q[i])] + 1;
            if (parentEdge) (*parentEdge)[std::size_t(to)] = e;
            q.push_back(to);
        }
}

void shuffle(std::vector<int>& v, Rng& rng) {
    for (int i = int(v.size()) - 1; i > 0; --i) std::swap(v[std::size_t(i)], v[std::size_t(rng.range_int(0, i))]);
}

// Flood fill of the layout's walkable cells from `from`, never entering the cells in `blocked`.
std::vector<char> flood_cells(const LevelLayout& L, std::size_t from, const std::vector<char>& blocked) {
    std::vector<char> seen(L.cells.size(), 0);
    std::vector<std::size_t> stack{from};
    seen[from] = 1;
    while (!stack.empty()) {
        std::size_t c = stack.back();
        stack.pop_back();
        int cx = int(c % std::size_t(L.width)), cy = int(c / std::size_t(L.width));
        static const int dx[4] = {1, -1, 0, 0}, dy[4] = {0, 0, 1, -1};
        for (int d = 0; d < 4; ++d) {
            int nx = cx + dx[d], ny = cy + dy[d];
            if (nx < 0 || ny < 0 || nx >= L.width || ny >= L.height) continue;
            std::size_t n = std::size_t(ny) * std::size_t(L.width) + std::size_t(nx);
            if (seen[n] || blocked[n] || !is_walkable(L.cells[n])) continue;
            seen[n] = 1;
            stack.push_back(n);
        }
    }
    return seen;
}

std::size_t room_cell(const LevelLayout& L, int room) {
    const LevelRoom& r = L.rooms[std::size_t(room)];
    return std::size_t(r.y) * std::size_t(L.width) + std::size_t(r.x);
}

// ---- the cells of the locks
//
// A lock must close its passage in the cells: with its cells blocked (and those of the locks before it) the open cells around
// it fall into exactly two separate areas, the two sides of its edge. Candidates, in this order: one cell of the edge; a run of
// the edge's cells across the corridor (two corridors side by side are one edge of the graph); every cell of the edge. A cell
// where corridors cross (three areas) or that a path goes around closes nothing and is never chosen. choose_lock_cells() is
// used both by generate_progression (an attempt whose gates cannot be closed is dropped, like one the proof rejects) and by
// place_progress_marks (which writes them), so the two always agree: the same attempt seed gives the same cells.

// How many separate areas the cells in `around` fall into with the cells of `lockCell` blocked: 1 when a path joins them all.
// Searches from every cell of `around` at once, one step each, and stops when the areas that are still growing are one: the work
// is about the size of the smaller sides, not of the level.
int areas_around(const LevelLayout& L, const std::vector<std::uint8_t>& lockCell, const std::vector<int>& around,
                 std::vector<std::uint32_t>& stamp, std::vector<int>& owner, std::uint32_t& generation) {
    const int k = int(around.size());
    if (k < 2) return k;
    ++generation;
    std::vector<int> parent(static_cast<std::size_t>(k));
    for (int i = 0; i < k; ++i) parent[std::size_t(i)] = i;
    auto find = [&](int a) {
        while (parent[std::size_t(a)] != a) a = parent[std::size_t(a)] = parent[std::size_t(parent[std::size_t(a)])];
        return a;
    };
    std::vector<std::vector<int>> queue(static_cast<std::size_t>(k));
    std::vector<std::size_t> head(static_cast<std::size_t>(k), 0);
    std::vector<char> active(static_cast<std::size_t>(k), 1);
    for (int i = 0; i < k; ++i) {
        const std::size_t c = std::size_t(around[std::size_t(i)]);
        stamp[c] = generation;
        owner[c] = i;
        queue[std::size_t(i)].push_back(int(c));
    }
    int areas = k;
    static const int dx[4] = {1, -1, 0, 0}, dy[4] = {0, 0, 1, -1};
    while (areas > 1) {
        // one step of every frontier that is not finished; stop when one area is left growing
        int growing = -1;
        bool several = false;
        for (int i = 0; i < k; ++i) {
            const std::size_t si = std::size_t(i);
            if (!active[si]) continue;
            if (head[si] == queue[si].size()) {
                active[si] = 0;
                continue;
            }
            const int cell = queue[si][head[si]++];
            const int cx = cell % L.width, cy = cell / L.width;
            for (int d = 0; d < 4; ++d) {
                const int nx = cx + dx[d], ny = cy + dy[d];
                if (nx < 0 || ny < 0 || nx >= L.width || ny >= L.height) continue;
                const std::size_t n = std::size_t(ny) * std::size_t(L.width) + std::size_t(nx);
                if (lockCell[n] || L.cells[n] == LevelCell::Wall) continue;
                if (stamp[n] == generation) {
                    const int a = find(i), b = find(owner[n]);
                    if (a != b) {
                        parent[std::size_t(a)] = b;
                        --areas;
                    }
                    continue;
                }
                stamp[n] = generation;
                owner[n] = i;
                queue[si].push_back(int(n));
            }
        }
        for (int i = 0; i < k; ++i) {
            if (!active[std::size_t(i)]) continue;
            const int r = find(i);
            if (growing < 0)
                growing = r;
            else if (r != growing)
                several = true;
        }
        if (!several) break;  // every other area ran out of cells: it is closed
    }
    return areas;
}

// The cells (indices y * width + x) of the lock of each gate (`gateEdges[i]` is an index into `edgeCells`), or false and the index
// of the first gate that no cell, run or whole edge closes. Deterministic from `attemptSeed`.
bool choose_lock_cells(const LevelLayout& L, const std::vector<std::vector<int>>& edgeCells,
                       const std::vector<int>& gateEdges, std::uint64_t attemptSeed, std::vector<std::vector<int>>& out,
                       int& failed) {
    out.clear();
    failed = -1;
    Rng rng(wfc::derive_attempt_seed(attemptSeed, 0x4C4B));
    const std::size_t cellCount = L.cells.size();
    std::vector<std::uint8_t> lockCell(cellCount, 0);
    std::vector<std::uint32_t> stamp(cellCount, 0);
    std::vector<int> owner(cellCount, 0);
    std::uint32_t generation = 0;
    static const int dx4[4] = {1, -1, 0, 0}, dy4[4] = {0, 0, 1, -1};
    // `set` is blocked in lockCell. A checker reads every group of touching cells of a gate as a gate of its own, so each group
    // must have exactly two areas next to it.
    auto groups_close = [&](const std::vector<int>& set) {
        std::vector<int> sorted = set;
        std::sort(sorted.begin(), sorted.end());
        std::vector<char> done(sorted.size(), 0);
        for (std::size_t s0 = 0; s0 < sorted.size(); ++s0) {
            if (done[s0]) continue;
            std::vector<int> group{sorted[s0]};
            done[s0] = 1;
            for (std::size_t i = 0; i < group.size(); ++i)
                for (int d = 0; d < 4; ++d) {
                    const int nx = group[i] % L.width + dx4[d], ny = group[i] / L.width + dy4[d];
                    if (nx < 0 || ny < 0 || nx >= L.width || ny >= L.height) continue;
                    const auto it = std::lower_bound(sorted.begin(), sorted.end(), ny * L.width + nx);
                    if (it == sorted.end() || *it != ny * L.width + nx) continue;
                    const std::size_t at = std::size_t(it - sorted.begin());
                    if (!done[at]) {
                        done[at] = 1;
                        group.push_back(*it);
                    }
                }
            std::vector<int> around;
            for (int c : group)
                for (int d = 0; d < 4; ++d) {
                    const int nx = c % L.width + dx4[d], ny = c / L.width + dy4[d];
                    if (nx < 0 || ny < 0 || nx >= L.width || ny >= L.height) continue;
                    const std::size_t n = std::size_t(ny) * std::size_t(L.width) + std::size_t(nx);
                    if (!lockCell[n] && L.cells[n] != LevelCell::Wall) around.push_back(int(n));
                }
            std::sort(around.begin(), around.end());
            around.erase(std::unique(around.begin(), around.end()), around.end());
            if (areas_around(L, lockCell, around, stamp, owner, generation) != 2) return false;
        }
        return true;
    };
    auto closes = [&](const std::vector<int>& set) {
        for (int c : set) lockCell[std::size_t(c)] = 1;
        const bool ok = groups_close(set);
        for (int c : set) lockCell[std::size_t(c)] = 0;
        return ok;
    };
    for (std::size_t g = 0; g < gateEdges.size(); ++g) {
        const int edge = gateEdges[g];
        std::vector<int> doors, corridor, free;
        if (edge >= 0 && std::size_t(edge) < edgeCells.size())
            for (int c : edgeCells[std::size_t(edge)]) {
                if (lockCell[std::size_t(c)]) continue;
                free.push_back(c);
                (L.cells[std::size_t(c)] == LevelCell::Door ? doors : corridor).push_back(c);
            }
        const std::vector<int>& from = doors.empty() ? corridor : doors;
        std::vector<int> chosen;
        if (!from.empty()) {
            std::sort(free.begin(), free.end());
            const int first = rng.range_int(0, int(from.size()) - 1);
            for (std::size_t k = 0; k < from.size() && chosen.empty(); ++k) {
                const int c = from[(std::size_t(first) + k) % from.size()];
                if (closes({c})) chosen = {c};
            }
            // a run of the edge's cells across the corridor, along a row or a column
            for (std::size_t k = 0; k < from.size() && chosen.empty(); ++k) {
                const int c = from[(std::size_t(first) + k) % from.size()];
                for (int axis = 0; axis < 2 && chosen.empty(); ++axis) {
                    std::vector<int> run{c};
                    for (int dir = 0; dir < 2; ++dir) {
                        const int sx = axis == 0 ? (dir == 0 ? 1 : -1) : 0, sy = axis == 1 ? (dir == 0 ? 1 : -1) : 0;
                        int x = c % L.width + sx, y = c / L.width + sy;
                        while (x >= 0 && y >= 0 && x < L.width && y < L.height &&
                               std::binary_search(free.begin(), free.end(), y * L.width + x)) {
                            run.push_back(y * L.width + x);
                            x += sx;
                            y += sy;
                        }
                    }
                    std::sort(run.begin(), run.end());
                    if (run.size() > 1 && closes(run)) chosen = run;
                }
            }
            if (chosen.empty() && free.size() > 1 && closes(free)) chosen = free;
        }
        if (chosen.empty()) {
            failed = int(g);
            return false;
        }
        for (int c : chosen) lockCell[std::size_t(c)] = 1;
        out.push_back(std::move(chosen));
    }
    // With every lock in place, each one must still have exactly two areas next to it: a later lock can take away the only floor
    // one side of an earlier lock touched (two gates with no floor between them), and a checker then reads it as one-sided.
    for (std::size_t g = 0; g < out.size(); ++g)
        if (!groups_close(out[g])) {
            failed = int(g);
            return false;
        }
    return true;
}

struct AttemptStats {
    int layoutsTooFew = 0;
    int layoutsTooMany = 0;
    int minSeen = 1 << 30;
    int maxSeen = 0;
    int notEnoughDoors = 0;
    int bestDoors = 0;
    int rejected = 0;  // proof: not solvable, a trap, or not exhaustive
    int bypassed = 0;  // a gate opened without its item
    int noRaise = 0;   // a movement ability that raised nothing in its place in the order
    int disconnected = 0;
    int tooManyNodes = 0;
    int biggestRooms = 0;
    int biggestEdges = 0;
    int cellMismatch = 0;
    std::string firstRejection;
};

}  // namespace

Result<void> validate_gate_options(const GateOptions& o) {
    auto bad = [](const std::string& ptr, const std::string& what, const std::string& hint) -> Result<void> {
        return Error{"gate options " + ptr + ": " + what, hint};
    };
    if (o.keys < 0 || o.keys > kMaxProgressionGates)
        return bad("/keys", str(o.keys) + " is not in 0 to " + str(kMaxProgressionGates),
                   "Each key locks one door of the main path.");
    if (std::size_t(o.keys) + o.abilities.size() > std::size_t(kMaxProgressionGates))
        return bad("/abilities",
                   "keys + abilities is " + std::to_string(std::size_t(o.keys) + o.abilities.size()) + " but at most " +
                       str(kMaxProgressionGates) + " gates are allowed",
                   "Use fewer gates.");
    if (!(o.sideBranchChance >= 0.0 && o.sideBranchChance <= 1.0))
        return bad("/sideBranchChance", num(o.sideBranchChance) + " is not in 0 to 1",
                   "0 puts every item on the main path, 1 puts it in a side room whenever there is one.");
    if (auto r = validate_movement(o.movement); !r.ok())
        return Error{"gate options /movement: " + r.error().message, r.error().hint};
    if (auto r = validate_abilities(o.abilities); !r.ok()) return r;
    if (o.prove.maxStates < 1 || o.prove.maxStates > kMaxProveStates)
        return bad("/prove/maxStates",
                   std::to_string(o.prove.maxStates) + " is not in 1 to " + std::to_string(kMaxProveStates),
                   "Use the default unless a proof reports it hit the cap.");
    MovementReach base = movement_reach(o.movement).value();
    for (std::size_t i = 0; i < o.abilities.size(); ++i) {
        const ProgressAbility& a = o.abilities[i];
        if (a.opensLocks) continue;
        auto m = apply_abilities(o.movement, std::span<const ProgressAbility>(&a, 1));
        MovementReach r = movement_reach(m.value()).value();
        if (r.jumpHeight <= base.jumpHeight && r.gap <= base.gap)
            return bad("/abilities/" + std::to_string(i),
                       "'" + a.name + "' does not raise the reach: with it the player still jumps " +
                           str(r.jumpHeight) + " cells high and " + str(r.gap) + " cells far (without it " +
                           str(base.jumpHeight) + " and " + str(base.gap) + ")",
                       "Give it addAirJumps, a dashDistance of at least one tile or a stronger jumpSpeed, or set "
                       "opensLocks to use it as a lock like bombs.");
    }
    return {};
}

Result<GatePlacement> place_gates(ProgressGraph& graph, const GateOptions& o, Rng& rng, const GateAccept& accept) {
    if (auto r = validate_gate_options(o); !r.ok()) return r.error();
    if (auto r = validate_progress_graph(graph, o.abilities); !r.ok()) return r.error();
    const int gates = o.keys + int(o.abilities.size());
    const int nNodes = int(graph.rooms.size());
    GatePlacement out;
    const ProgressGraph original = graph;  // a failed placement leaves the graph as it was given
    auto fail = [&](GateOutcome outcome) -> Result<GatePlacement> {
        graph = original;
        out.outcome = outcome;
        out.gates.clear();
        out.mainPath.clear();
        return std::move(out);
    };

    Adj adj(std::size_t(nNodes), std::vector<std::pair<int, int>>{});
    for (std::size_t e = 0; e < graph.edges.size(); ++e) {
        adj[std::size_t(graph.edges[e].roomA)].push_back({graph.edges[e].roomB, int(e)});
        adj[std::size_t(graph.edges[e].roomB)].push_back({graph.edges[e].roomA, int(e)});
    }
    std::vector<char> none(graph.edges.size(), 0);
    std::vector<int> dist;

    // the main path
    std::vector<int> parentEdge;
    bfs(adj, graph.start, none, dist, &parentEdge);
    if (dist[std::size_t(graph.goal)] < 0) return fail(GateOutcome::NotConnected);
    std::vector<int> pathEdges, mainPath{graph.goal};
    for (int c = graph.goal; c != graph.start;) {
        int e = parentEdge[std::size_t(c)];
        pathEdges.push_back(e);
        c = graph.edges[std::size_t(e)].roomA == c ? graph.edges[std::size_t(e)].roomB
                                                   : graph.edges[std::size_t(e)].roomA;
        mainPath.push_back(c);
    }
    std::reverse(pathEdges.begin(), pathEdges.end());
    std::reverse(mainPath.begin(), mainPath.end());
    std::vector<char> onPath(std::size_t(nNodes), 0);
    for (int r : mainPath) onPath[std::size_t(r)] = 1;

    // the edges of the path that no other route goes around (a lock on them really separates the start from the goal)
    std::vector<int> candidates;
    for (std::size_t k = 0; k < pathEdges.size(); ++k) {
        std::vector<char> skip(graph.edges.size(), 0);
        skip[std::size_t(pathEdges[k])] = 1;
        std::vector<int> d2;
        bfs(adj, graph.start, skip, d2);
        if (d2[std::size_t(graph.goal)] < 0) candidates.push_back(int(k));
    }
    out.doorsAvailable = int(candidates.size());
    if (int(candidates.size()) < gates) return fail(GateOutcome::NotEnoughDoors);
    shuffle(candidates, rng);
    candidates.resize(std::size_t(gates));
    std::sort(candidates.begin(), candidates.end());

    // what each gate is: a key or an ability, in random order
    std::vector<int> kinds;  // -1 = key, else the ability index
    for (int k = 0; k < o.keys; ++k) kinds.push_back(-1);
    for (std::size_t a = 0; a < o.abilities.size(); ++a) kinds.push_back(int(a));
    shuffle(kinds, rng);

    std::vector<char> skip(graph.edges.size(), 0);
    std::vector<int> gateEdge;
    for (int k : candidates) {
        gateEdge.push_back(pathEdges[std::size_t(k)]);
        skip[std::size_t(pathEdges[std::size_t(k)])] = 1;
    }
    std::vector<ProgressAbility> earlier;
    std::vector<ProgressGate> gateList;
    int nextKey = 1;
    for (int i = 0; i < gates; ++i) {
        std::vector<int> d;
        bfs(adj, graph.start, skip, d);
        std::vector<int> offPath, anyRoom;
        for (int r = 0; r < nNodes; ++r) {
            if (d[std::size_t(r)] < 0 || graph.rooms[std::size_t(r)].junction) continue;
            if (r != graph.start) {
                anyRoom.push_back(r);
                if (!onPath[std::size_t(r)]) offPath.push_back(r);
            }
        }
        if (anyRoom.empty()) anyRoom.push_back(graph.start);
        // A movement ability out-reaches the need of every gate before it (a need is the reach of the EARLIER
        // abilities + 1), so it must not lie before the gate i-1: it would open that gate without its own item.
        // Prefer the rooms the player only reaches through gate i-1 (the proof below rejects what slips through).
        const int abilityIdx = kinds[std::size_t(i)];
        if (i > 0 && abilityIdx >= 0 && !o.abilities[std::size_t(abilityIdx)].opensLocks) {
            std::vector<char> prevSkip = skip;
            prevSkip[std::size_t(gateEdge[std::size_t(i - 1)])] = 1;
            std::vector<int> dPrev;
            bfs(adj, graph.start, prevSkip, dPrev);
            auto behind = [&](std::vector<int>& v) {
                std::vector<int> kept;
                for (int r : v)
                    if (dPrev[std::size_t(r)] < 0) kept.push_back(r);
                if (!kept.empty()) v = std::move(kept);
            };
            behind(offPath);
            behind(anyRoom);
        }
        bool side = !offPath.empty() && int(rng.next_u32() % 1000u) < int(std::llround(o.sideBranchChance * 1000.0));
        const std::vector<int>& pick = side ? offPath : anyRoom;
        int room = pick[std::size_t(rng.range_int(0, int(pick.size()) - 1))];
        ProgressEdge& edge = graph.edges[std::size_t(gateEdge[std::size_t(i)])];
        ProgressItem item;
        item.room = room;
        if (kinds[std::size_t(i)] < 0) {
            item.kind = ItemKind::Key;
            item.key = nextKey++;
            item.consumable = o.consumableKeys;
            edge.lock.kind = LockKind::Key;
            edge.lock.key = item.key;
            edge.tag = "door of key " + str(item.key);
        } else {
            const ProgressAbility& ab = o.abilities[std::size_t(kinds[std::size_t(i)])];
            item.kind = ItemKind::Ability;
            item.ability = ab.name;
            if (ab.opensLocks) {
                edge.lock.kind = LockKind::Ability;
                edge.lock.ability = ab.name;
                edge.tag = "lock of '" + ab.name + "'";
            } else {
                MovementReach before = movement_reach(apply_abilities(o.movement, earlier).value()).value();
                std::vector<ProgressAbility> with = earlier;
                with.push_back(ab);
                MovementReach after = movement_reach(apply_abilities(o.movement, with).value()).value();
                bool raisesH = after.jumpHeight > before.jumpHeight, raisesG = after.gap > before.gap;
                if (!raisesH && !raisesG)  // an earlier ability already gives all of it: another order will do
                    return fail(GateOutcome::NoRaise);
                bool useHeight = raisesH && (!raisesG || (rng.next_u32() & 1u));
                if (useHeight) {
                    edge.needJumpHeight = edge.needJumpHeightBack = before.jumpHeight + 1;
                    edge.tag = "ledge of " + str(before.jumpHeight + 1) + " cells";
                } else {
                    edge.needGap = before.gap + 1;
                    edge.tag = "gap of " + str(before.gap + 1) + " cells";
                }
            }
            earlier.push_back(ab);
        }
        ProgressGate gate;
        gate.edge = gateEdge[std::size_t(i)];
        gate.item = int(graph.items.size());
        gate.order = i;
        graph.items.push_back(item);
        gateList.push_back(gate);
        skip[std::size_t(gateEdge[std::size_t(i)])] = 0;
    }

    if (accept && !accept(graph, gateList)) return fail(GateOutcome::Declined);

    auto report = prove_progression(graph, o.movement, o.abilities, o.prove);
    if (!report.ok()) {
        graph = original;  // an Error leaves the graph as given too
        return report.error();
    }
    out.report = std::move(report.value());
    if (!out.report.solvable || !out.report.traps.empty() || !out.report.exhaustive) {
        if (!out.report.problems.empty())
            out.firstRejection = out.report.problems.front().message;
        else if (!out.report.exhaustive)
            out.firstRejection =
                "the proof hit maxStates (" + std::to_string(o.prove.maxStates) + ") before it could tell";
        ProgressReport kept = std::move(out.report);
        auto r = fail(GateOutcome::Rejected);
        r.value().report = std::move(kept);
        return r;
    }
    // Every gate must need ITS item: a movement ability placed before an earlier gate, or one that out-reaches an
    // earlier gate's need, would open that gate without its own item.
    {
        std::vector<int> spare, unproven;
        if (auto cls = classify_items(graph, o.movement, o.abilities, o.prove, spare, unproven); !cls.ok()) {
            graph = original;
            return cls.error();
        }
        if (spare.empty() && !unproven.empty()) {
            // not a bypass: the proof ran out of states before it could tell
            out.firstRejection = "the proof hit maxStates (" + std::to_string(o.prove.maxStates) +
                                 ") while checking that every gate needs its item";
            ProgressReport kept = std::move(out.report);
            auto r = fail(GateOutcome::Rejected);
            r.value().report = std::move(kept);
            return r;
        }
        if (!spare.empty()) {
            ProgressReport kept = std::move(out.report);
            auto r = fail(GateOutcome::Bypassed);
            r.value().report = std::move(kept);
            return r;
        }
    }
    out.outcome = GateOutcome::Placed;
    out.gates = std::move(gateList);
    out.mainPath = std::move(mainPath);
    return out;
}

Result<GeneratedProgression> generate_progression(const ProgressionOptions& o, std::uint64_t seed) {
    if (auto r = validate_progression_options(o); !r.ok()) return r.error();
    const int gates = o.keys + int(o.abilities.size());
    AttemptStats st;
    LevelOptions lo;
    lo.method = LevelMethod::Rooms;
    lo.rooms = o.layout;

    for (int attempt = 0; attempt < o.maxAttempts; ++attempt) {
        std::uint64_t aseed = wfc::derive_attempt_seed(seed, attempt);
        auto lay = generate_level(lo, o.width, o.height, aseed);
        if (!lay.ok()) return lay.error();
        LevelLayout layout = std::move(lay.value());
        int nRooms = int(layout.rooms.size());
        st.minSeen = std::min(st.minSeen, nRooms);
        st.maxSeen = std::max(st.maxSeen, nRooms);
        if (nRooms < o.minRooms) {
            ++st.layoutsTooFew;
            continue;
        }
        if (nRooms > o.maxRooms) {
            ++st.layoutsTooMany;
            continue;
        }

        auto lgr = layout_room_graph(layout);
        if (!lgr.ok()) return lgr.error();
        LayoutGraph lg = std::move(lgr.value());
        ProgressGraph& graph = lg.graph;
        if (graph.rooms.size() > std::size_t(kMaxProgressRooms) ||
            graph.edges.size() > std::size_t(kMaxProgressEdges)) {
            ++st.tooManyNodes;
            st.biggestRooms = std::max(st.biggestRooms, int(graph.rooms.size()));
            st.biggestEdges = std::max(st.biggestEdges, int(graph.edges.size()));
            continue;
        }
        const int nNodes = int(graph.rooms.size());
        Adj adj(std::size_t(nNodes), std::vector<std::pair<int, int>>{});
        for (std::size_t e = 0; e < graph.edges.size(); ++e) {
            adj[std::size_t(graph.edges[e].roomA)].push_back({graph.edges[e].roomB, int(e)});
            adj[std::size_t(graph.edges[e].roomB)].push_back({graph.edges[e].roomA, int(e)});
        }
        Rng rng(wfc::derive_attempt_seed(aseed, 0x6B31));
        std::vector<char> none(graph.edges.size(), 0);
        std::vector<int> dist;
        bfs(adj, 0, none, dist);
        bool connected = true;
        for (int r = 0; r < nRooms; ++r) connected = connected && dist[std::size_t(r)] >= 0;
        if (!connected) {
            ++st.disconnected;
            continue;
        }
        auto farthest = [&](const std::vector<int>& d) {
            int best = 0;
            for (int r = 0; r < nRooms; ++r)
                if (d[std::size_t(r)] > d[std::size_t(best)]) best = r;
            return best;
        };
        int u = farthest(dist);
        bfs(adj, u, none, dist);
        int v = farthest(dist);
        if (rng.next_u32() & 1u) std::swap(u, v);
        graph.start = u;
        graph.goal = v;

        // the cells say the same: every lock can be closed (choose_lock_cells), each one alone cuts the start room from the goal
        // room, and with the locks i.. blocked the item's room is still reachable
        auto cellsAgree = [&](const ProgressGraph& g, const std::vector<ProgressGate>& gateList) {
            std::vector<int> gateEdges;
            for (const ProgressGate& gt : gateList) gateEdges.push_back(gt.edge);
            std::vector<std::vector<int>> locks;
            int failed = -1;
            if (!choose_lock_cells(layout, lg.edgeCells, gateEdges, aseed, locks, failed)) return false;
            const std::size_t startCell = room_cell(layout, g.start), goalCell = room_cell(layout, g.goal);
            std::vector<char> blocked(layout.cells.size(), 0);
            for (const std::vector<int>& cells : locks)
                for (int c : cells) blocked[std::size_t(c)] = 1;
            for (std::size_t i = 0; i < locks.size(); ++i) {
                // gate i alone
                std::vector<char> alone(layout.cells.size(), 0);
                for (int c : locks[i]) alone[std::size_t(c)] = 1;
                if (flood_cells(layout, startCell, alone)[goalCell]) return false;
                // gates i.. blocked: the item that opens gate i is on this side
                std::vector<char> seen = flood_cells(layout, startCell, blocked);
                if (seen[goalCell] || !seen[room_cell(layout, g.items[std::size_t(gateList[i].item)].room)])
                    return false;
                for (int c : locks[i]) blocked[std::size_t(c)] = 0;
            }
            return true;
        };

        GateOptions go;
        go.keys = o.keys;
        go.consumableKeys = o.consumableKeys;
        go.movement = o.movement;
        go.abilities = o.abilities;
        go.sideBranchChance = o.sideBranchChance;
        go.prove = o.prove;
        auto placed = place_gates(graph, go, rng, cellsAgree);
        if (!placed.ok()) return placed.error();
        GatePlacement& gp = placed.value();
        switch (gp.outcome) {
            case GateOutcome::Placed: break;
            case GateOutcome::NotConnected: ++st.disconnected; break;
            case GateOutcome::NotEnoughDoors:
                ++st.notEnoughDoors;
                st.bestDoors = std::max(st.bestDoors, gp.doorsAvailable);
                break;
            case GateOutcome::NoRaise: ++st.noRaise; break;
            case GateOutcome::Rejected:
                ++st.rejected;
                if (st.firstRejection.empty()) st.firstRejection = gp.firstRejection;
                break;
            case GateOutcome::Bypassed: ++st.bypassed; break;
            case GateOutcome::Declined: ++st.cellMismatch; break;
        }
        if (gp.outcome != GateOutcome::Placed) continue;

        GeneratedProgression out;
        out.layout = std::move(layout);
        out.graph = std::move(graph);
        out.edgeCells = std::move(lg.edgeCells);
        out.gates = std::move(gp.gates);
        out.mainPath = std::move(gp.mainPath);
        out.report = std::move(gp.report);
        out.attempts = attempt + 1;
        out.attemptSeed = aseed;
        return out;
    }

    std::string msg = "progression generator: no level in " + str(o.maxAttempts) + " attempts";
    std::string hint;
    if (st.layoutsTooFew + st.layoutsTooMany == o.maxAttempts) {
        msg += ": the layouts had " + str(st.minSeen) + " to " + str(st.maxSeen) + " rooms, never " + str(o.minRooms) +
               " to " + str(o.maxRooms);
        hint = "Change the size (" + str(o.width) + " x " + str(o.height) +
               ") or the room sizes of the layout, or change minRooms / maxRooms to what the layout gives.";
    } else if (st.bypassed > 0 && st.rejected == 0 && st.notEnoughDoors == 0) {
        msg += ": in " + str(st.bypassed) +
               " attempts a gate could be passed without its item (an ability that reaches further than an earlier "
               "gate needs opens that gate too)";
        hint = "Use abilities whose reach grows step by step (a double jump, then a dash), fewer gates, or raise "
               "maxAttempts.";
    } else if (st.noRaise > 0 && st.rejected == 0 && st.notEnoughDoors == 0) {
        msg += ": a movement ability gave no new reach in its place in the order in " + str(st.noRaise) + " attempts";
        hint = "Give each movement ability its own reach (addAirJumps, dashDistance or jumpSpeed more than the "
               "movement model and the other abilities already give).";
    } else if (st.disconnected + st.tooManyNodes + st.cellMismatch > 0 && st.rejected == 0 && st.notEnoughDoors == 0) {
        msg += ": the layouts were unusable (" + str(st.disconnected) + " not connected, " + str(st.tooManyNodes) +
               " with more than " + str(kMaxProgressRooms) + " rooms or " + str(kMaxProgressEdges) +
               " edges including junctions, the biggest had " + str(st.biggestRooms) + " rooms and " +
               str(st.biggestEdges) + " edges, " + str(st.cellMismatch) + " whose cells disagree with the graph)";
        hint = "Use a smaller layout (width, height) or fewer rooms.";
    } else if (st.notEnoughDoors > 0 && st.rejected == 0) {
        msg += ": " + str(gates) + " gates need " + str(gates) +
               " doors on the main path that no other route goes around, but the layouts had at most " +
               str(st.bestDoors);
        hint = "Use fewer keys or abilities, more rooms, or loops = 0 in the layout (loops give routes around a door).";
    } else {
        const bool capped = st.firstRejection.find("maxStates") != std::string::npos;
        msg += capped ? ": no level was proved solvable and trap free" : ": the levels were not solvable and trap free";
        msg += st.firstRejection.empty() ? std::string() : " (first reason: " + st.firstRejection + ")";
        hint = capped ? "Raise maxStates (the proof ran out of states before it could tell), use fewer gates or a "
                        "smaller level."
                      : "Raise maxAttempts, use fewer gates or check the movement numbers.";
    }
    return Error{msg, hint};
}

// ==================================================================================================== progress marks

ProgressMarks default_progress_marks(std::span<const ProgressAbility> abilities, int keyCount) {
    ProgressMarks m;
    for (int k = 1; k <= std::min(keyCount, kMaxProgressionGates); ++k) {
        m.keys[k] = 100 + k;
        m.locks[k] = 200 + k;
    }
    for (std::size_t i = 0; i < abilities.size(); ++i) {
        m.abilityItems[abilities[i].name] = 300 + int(i);
        m.abilityGates[abilities[i].name] = 400 + int(i);
    }
    return m;
}

namespace {

Error bad_marks(const std::string& pointer, const std::string& what, const std::string& hint) {
    return Error{"progress marks " + pointer + ": " + what, hint};
}

// A logic value: a whole number 1..65535.
Result<int> mark_value(const Json& v, const std::string& pointer) {
    const std::string hint = "Use a whole number from 1 to " + str(kMaxMarkValue) +
                             " (the Tilemap's logic layer holds integers 0 to 65535; 0 means no mark).";
    if (!v.is_number_integer())
        return bad_marks(pointer, "must be a whole number, got " + describe_json_value(v), hint);
    long long n = v.get<long long>();
    if (n < 1 || n > kMaxMarkValue)
        return bad_marks(pointer, std::to_string(n) + " is not in 1 to " + str(kMaxMarkValue), hint);
    return int(n);
}

}  // namespace

Result<ProgressMarks> parse_progress_marks(const Json& marks, std::span<const ProgressAbility> abilities,
                                           const std::string& pointer, int keyCount) {
    ProgressMarks out = default_progress_marks(abilities, keyCount);
    // which roles the caller set (their pointers, for the duplicate message)
    std::map<std::string, std::string> explicitAt;  // role label -> pointer
    std::vector<std::string> names;
    for (const ProgressAbility& a : abilities) names.push_back(a.name);
    if (!marks.is_null()) {
        if (!marks.is_object())
            return bad_marks(
                pointer, "must be an object, got " + describe_json_value(marks),
                "Example: {\"start\": 1, \"goal\": 2, \"keys\": {\"1\": 101}, \"locks\": {\"1\": 201}}. Leave it out "
                "for the defaults (start 1, goal 2, key k 100 + k, its door 200 + k, ability i 300 + i, its gate 400 + "
                "i).");
        const std::vector<std::string> known{"start", "goal", "keys", "locks", "abilityItems", "abilityGates"};
        for (auto it = marks.begin(); it != marks.end(); ++it) {
            const std::string key = it.key();
            const std::string at = pointer + "/" + key;
            if (std::find(known.begin(), known.end(), key) == known.end())
                return bad_marks(at, "unknown field '" + key + "'. " + did_you_mean(key, known),
                                 "The fields are start, goal, keys, locks, abilityItems and abilityGates.");
            if (key == "start" || key == "goal") {
                auto v = mark_value(it.value(), at);
                if (!v.ok()) return v.error();
                (key == "start" ? out.start : out.goal) = *v;
                explicitAt[key] = at;
                continue;
            }
            if (!it.value().is_object())
                return bad_marks(at, "must be an object, got " + describe_json_value(it.value()),
                                 key == "keys" || key == "locks"
                                     ? "Map a key id to its value: {\"1\": 101, \"2\": 102}."
                                     : "Map an ability name to its value: {\"dash\": 301}.");
            for (auto e = it.value().begin(); e != it.value().end(); ++e) {
                const std::string at2 = at + "/" + e.key();
                auto v = mark_value(e.value(), at2);
                if (!v.ok()) return v.error();
                if (key == "keys" || key == "locks") {
                    int id = 0;
                    const std::string& t = e.key();
                    bool digits = !t.empty() && t.size() <= 4 &&
                                  std::all_of(t.begin(), t.end(), [](char c) { return c >= '0' && c <= '9'; });
                    if (digits) id = std::stoi(t);
                    if (!digits || id < 1 || id > kMaxProgressionGates || t != std::to_string(id))
                        return bad_marks(at2, "'" + t + "' is not a key id from 1 to " + str(kMaxProgressionGates),
                                         "Key ids are the numbers 1.. of the keys the generator makes, written "
                                         "without leading zeros (\"1\", not \"01\").");
                    (key == "keys" ? out.keys : out.locks)[id] = *v;
                    explicitAt[(key == "keys" ? "key " : "lock of key ") + t] = at2;
                } else {
                    if (std::find(names.begin(), names.end(), e.key()) == names.end())
                        return bad_marks(at2, "unknown ability '" + e.key() + "'. " + did_you_mean(e.key(), names),
                                         names.empty() ? "The level has no abilities: give them in `abilities` first."
                                                       : "Use the names given in `abilities`.");
                    (key == "abilityItems" ? out.abilityItems : out.abilityGates)[e.key()] = *v;
                    explicitAt[std::string(key == "abilityItems" ? "ability '" : "gate of ability '") + e.key() + "'"] =
                        at2;
                }
            }
        }
    }
    // no two roles share a value
    struct Entry {
        int value;
        std::string label;
    };
    std::vector<Entry> all;
    all.push_back({out.start, "start"});
    all.push_back({out.goal, "goal"});
    for (auto& [k, v] : out.keys) all.push_back({v, "key " + str(k)});
    for (auto& [k, v] : out.locks) all.push_back({v, "lock of key " + str(k)});
    for (auto& [n, v] : out.abilityItems) all.push_back({v, "ability '" + n + "'"});
    for (auto& [n, v] : out.abilityGates) all.push_back({v, "gate of ability '" + n + "'"});
    std::map<int, std::size_t> seen;
    for (std::size_t i = 0; i < all.size(); ++i) {
        auto [it, fresh] = seen.emplace(all[i].value, i);
        if (fresh) continue;
        const Entry& a = all[it->second];
        const Entry& b = all[i];
        auto ex = explicitAt.find(b.label);
        const bool bSet = ex != explicitAt.end();
        auto ea = explicitAt.find(a.label);
        const std::string where = bSet ? ex->second : (ea != explicitAt.end() ? ea->second : pointer);
        const Entry& mine = bSet ? b : a;
        const Entry& other = bSet ? a : b;
        return bad_marks(
            where, "the value " + str(mine.value) + " of " + mine.label + " is also the value of " + other.label,
            "Every role needs its own value, or a cell would mean two things. Change one of them, or set both "
            "(the defaults are start 1, goal 2, key k 100 + k, its door 200 + k, ability i 300 + i, its gate 400 + "
            "i).");
    }
    return out;
}

Json progress_marks_to_json(const ProgressMarks& m) {
    Json keys = Json::object(), locks = Json::object(), items = Json::object(), gates = Json::object();
    for (auto& [k, v] : m.keys) keys[str(k)] = v;
    for (auto& [k, v] : m.locks) locks[str(k)] = v;
    for (auto& [n, v] : m.abilityItems) items[n] = v;
    for (auto& [n, v] : m.abilityGates) gates[n] = v;
    return Json::object({{"start", m.start},
                         {"goal", m.goal},
                         {"keys", keys},
                         {"locks", locks},
                         {"abilityItems", items},
                         {"abilityGates", gates}});
}

std::optional<ProgressMarkRole> progress_mark_role(const ProgressMarks& m, int value) {
    ProgressMarkRole r;
    if (value < 1) return std::nullopt;
    if (value == m.start) {
        r.kind = ProgressMarkRole::Kind::Start;
        return r;
    }
    if (value == m.goal) {
        r.kind = ProgressMarkRole::Kind::Goal;
        return r;
    }
    for (auto& [k, v] : m.keys)
        if (v == value) {
            r.kind = ProgressMarkRole::Kind::KeyItem;
            r.key = k;
            return r;
        }
    for (auto& [k, v] : m.locks)
        if (v == value) {
            r.kind = ProgressMarkRole::Kind::KeyLock;
            r.key = k;
            return r;
        }
    for (auto& [n, v] : m.abilityItems)
        if (v == value) {
            r.kind = ProgressMarkRole::Kind::AbilityItem;
            r.ability = n;
            return r;
        }
    for (auto& [n, v] : m.abilityGates)
        if (v == value) {
            r.kind = ProgressMarkRole::Kind::AbilityGate;
            r.ability = n;
            return r;
        }
    return std::nullopt;
}

// ==================================================================================================== the cells of the marks

Result<ProgressPlacement> place_progress_marks(const GeneratedProgression& g) {
    const LevelLayout& L = g.layout;
    if (L.cells.size() != std::size_t(L.width) * std::size_t(L.height))
        return Error{"place progress marks: the layout has " + std::to_string(L.cells.size()) +
                         " cells, not width * height",
                     "Pass the result of generate_progression."};
    auto at = [&](int x, int y) { return L.cells[std::size_t(y) * std::size_t(L.width) + std::size_t(x)]; };
    // a Floor cell with a Corridor or Door cell next to it is a doorway of its room
    auto doorway = [&](int x, int y) {
        static const int dx[4] = {1, -1, 0, 0}, dy[4] = {0, 0, 1, -1};
        for (int d = 0; d < 4; ++d) {
            int nx = x + dx[d], ny = y + dy[d];
            if (nx < 0 || ny < 0 || nx >= L.width || ny >= L.height) continue;
            LevelCell c = at(nx, ny);
            if (c == LevelCell::Corridor || c == LevelCell::Door) return true;
        }
        return false;
    };
    Rng rng(wfc::derive_attempt_seed(g.attemptSeed, 0x6D4B));
    std::set<std::pair<int, int>> used;
    auto pick_in_room = [&](int room, const std::string& what) -> Result<ProgressCell> {
        if (room < 0 || room >= int(L.rooms.size()))
            return Error{"place progress marks: " + what + " is in room " + str(room) +
                             ", which is not a room of the layout",
                         "Pass the result of generate_progression."};
        const LevelRoom& r = L.rooms[std::size_t(room)];
        std::vector<ProgressCell> inner, any;
        for (int y = r.y; y < r.y + r.h; ++y)
            for (int x = r.x; x < r.x + r.w; ++x) {
                if (at(x, y) != LevelCell::Floor || used.count({x, y})) continue;
                (doorway(x, y) ? any : inner).push_back({x, y});
            }
        if (inner.empty()) inner = any;
        if (inner.empty())
            return Error{"place progress marks: room " + str(room) + " (" + str(r.w) + " x " + str(r.h) +
                             " cells) has no free floor cell for " + what,
                         "Use bigger rooms (layout.minRoomSize) or fewer keys and abilities."};
        ProgressCell c = inner[std::size_t(rng.range_int(0, int(inner.size()) - 1))];
        used.insert({c.x, c.y});
        return c;
    };
    ProgressPlacement out;
    {
        auto c = pick_in_room(g.graph.start, "the start");
        if (!c.ok()) return c.error();
        out.start = *c;
        c = pick_in_room(g.graph.goal, "the goal");
        if (!c.ok()) return c.error();
        out.goal = *c;
    }
    for (std::size_t i = 0; i < g.graph.items.size(); ++i) {
        auto c = pick_in_room(g.graph.items[i].room, "item " + str(int(i)) + " (" + item_name(g.graph.items[i]) + ")");
        if (!c.ok()) return c.error();
        out.items.push_back(*c);
    }
    std::vector<int> gateEdges;
    for (const ProgressGate& gate : g.gates) {
        if (gate.edge < 0 || std::size_t(gate.edge) >= g.edgeCells.size() ||
            g.edgeCells[std::size_t(gate.edge)].empty())
            return Error{"place progress marks: gate edge " + str(gate.edge) + " has no cells",
                         "Pass the result of generate_progression."};
        gateEdges.push_back(gate.edge);
    }
    std::vector<std::vector<int>> lockCells;
    int failed = -1;
    if (!choose_lock_cells(L, g.edgeCells, gateEdges, g.attemptSeed, lockCells, failed))
        return Error{"place progress marks: no cell or run of cells closes the passage of gate " + str(failed) +
                         " (edge " + str(gateEdges[std::size_t(failed)]) + ")",
                     "Pass the result of generate_progression: it only returns levels whose gates can be closed."};
    for (const std::vector<int>& chosen : lockCells) {
        std::vector<ProgressCell> cells;
        for (int c : chosen) {
            used.insert({c % L.width, c / L.width});
            cells.push_back({c % L.width, c / L.width});
        }
        out.locks.push_back(cells.front());
        out.lockCells.push_back(std::move(cells));
    }
    return out;
}

}  // namespace fa::levelgen
