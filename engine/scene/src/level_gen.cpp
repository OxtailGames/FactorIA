// Classic level generators (fa/scene/level_gen.h): the options, their checks and the stepping engine. The four methods are state
// machines of phases; every advance_*() does one bounded unit of work and returns its cost, so the sequence of units never depends
// on the budget given to step().
#include "fa/scene/level_gen.h"

#include <algorithm>
#include <bit>
#include <cmath>
#include <cstdio>
#include <set>
#include <utility>

#include "fa/core/math.h"
#include "fa/core/strings.h"

namespace fa::levelgen {

namespace {

const char* const kMethodNames[] = {"rooms", "caves", "walk", "maze"};

Error bad_field(const char* method, const char* field, const std::string& value, const std::string& rule,
                const std::string& hint) {
    return Error{std::string("level generator '") + method + "': " + field + " is " + value + " but must be " + rule,
                 hint};
}

std::string num(double v) {
    char buf[32];
    std::snprintf(buf, sizeof buf, "%g", v);
    return buf;
}

bool in_range(double v, double lo, double hi) { return v >= lo && v <= hi; }  // false for NaN

// A fraction in 0..1 as thousandths / millionths for integer comparisons.
int milli(double f) { return int(std::llround(f * 1000.0)); }
int micro(double f) { return int(std::llround(f * 1000000.0)); }

Result<void> check_int(const char* method, const char* field, int v, int lo, int hi, const char* hint) {
    if (v >= lo && v <= hi) return {};
    return bad_field(method, field, std::to_string(v), std::to_string(lo) + " to " + std::to_string(hi), hint);
}

Result<void> check_frac(const char* method, const char* field, double v, double lo, double hi, const char* hint) {
    if (in_range(v, lo, hi)) return {};
    return bad_field(method, field, num(v), num(lo) + " to " + num(hi), hint);
}

}  // namespace

const char* level_method_name(LevelMethod method) { return kMethodNames[int(method)]; }

Result<LevelMethod> parse_level_method(const std::string& name) {
    std::vector<std::string> names(std::begin(kMethodNames), std::end(kMethodNames));
    for (int i = 0; i < 4; ++i)
        if (name == kMethodNames[i]) return LevelMethod(i);
    return Error{"unknown level generator method '" + name + "'" + did_you_mean(name, names),
                 "Use one of: rooms, caves, walk, maze."};
}

const char* cave_connect_name(CaveConnect c) { return c == CaveConnect::Join ? "join" : "largest"; }

Result<CaveConnect> parse_cave_connect(const std::string& name) {
    if (name == "join") return CaveConnect::Join;
    if (name == "largest") return CaveConnect::Largest;
    return Error{"unknown caves connect mode '" + name + "'" +
                     did_you_mean(name, std::vector<std::string>{"join", "largest"}),
                 "'join' carves tunnels so every region is reachable, 'largest' keeps only the largest region."};
}

const char* maze_algorithm_name(MazeAlgorithm a) {
    return a == MazeAlgorithm::Backtracker ? "backtracker" : "growingTree";
}

Result<MazeAlgorithm> parse_maze_algorithm(const std::string& name) {
    if (name == "backtracker") return MazeAlgorithm::Backtracker;
    if (name == "growingTree") return MazeAlgorithm::GrowingTree;
    return Error{"unknown maze algorithm '" + name + "'" +
                     did_you_mean(name, std::vector<std::string>{"backtracker", "growingTree"}),
                 "'backtracker' makes long winding corridors, 'growingTree' shorter and branchier ones."};
}

Result<void> validate_level_options(const LevelOptions& o, int width, int height) {
    const char* m = level_method_name(o.method);
    if (width < kMinLevelSide || width > kMaxLevelSide)
        return bad_field(m, "width", std::to_string(width),
                         std::to_string(kMinLevelSide) + " to " + std::to_string(kMaxLevelSide),
                         "Use a size inside that range.");
    if (height < kMinLevelSide || height > kMaxLevelSide)
        return bad_field(m, "height", std::to_string(height),
                         std::to_string(kMinLevelSide) + " to " + std::to_string(kMaxLevelSide),
                         "Use a size inside that range.");
    if (std::uint64_t(width) * std::uint64_t(height) > kMaxLevelCells)
        return Error{"level generator '" + std::string(m) + "': " + std::to_string(width) + " x " +
                         std::to_string(height) + " cells is more than the limit of " + std::to_string(kMaxLevelCells),
                     "Use a smaller level (at most 2048 x 2048 cells)."};
    Result<void> r;
    switch (o.method) {
        case LevelMethod::Rooms: {
            const RoomsOptions& a = o.rooms;
            if (!(r = check_int(m, "minRoomSize", a.minRoomSize, 2, 64, "Rooms need at least 2 cells per side.")).ok())
                return r;
            if (a.maxRoomSize < a.minRoomSize || a.maxRoomSize > 128)
                return bad_field(m, "maxRoomSize", std::to_string(a.maxRoomSize),
                                 std::to_string(a.minRoomSize) + " to 128 (not below minRoomSize)",
                                 "Raise maxRoomSize or lower minRoomSize.");
            if (!(r = check_int(m, "padding", a.padding, 1, 8,
                                "Padding is the wall kept around a room inside its partition."))
                     .ok())
                return r;
            if (!(r = check_int(m, "corridorWidth", a.corridorWidth, 1, 3, "Corridors are 1 to 3 cells wide.")).ok())
                return r;
            if (!(r = check_frac(m, "loops", a.loops, 0.0, 1.0,
                                 "0 gives a tree of rooms, 1 tries to add an extra link in every partition."))
                     .ok())
                return r;
            int need = a.minRoomSize + 2 * a.padding;
            if (width - 2 < need || height - 2 < need)
                return Error{"level generator 'rooms': a " + std::to_string(width) + " x " + std::to_string(height) +
                                 " level cannot hold a room of minRoomSize " + std::to_string(a.minRoomSize) +
                                 " with padding " + std::to_string(a.padding) + " (the inside needs " +
                                 std::to_string(need) + " cells per side)",
                             "Make the level bigger or lower minRoomSize or padding."};
            break;
        }
        case LevelMethod::Caves: {
            const CavesOptions& a = o.caves;
            if (!(r = check_frac(m, "fill", a.fill, 0.0, 1.0,
                                 "Fill is the fraction of the inside that starts as wall (about 0.45)."))
                     .ok())
                return r;
            if (!(r = check_int(m, "steps", a.steps, 0, 20, "Steps are smoothing passes (about 4).")).ok()) return r;
            if (!(r = check_int(m, "birth", a.birth, 0, 8,
                                "A floor cell becomes wall with this many wall neighbours out of 8."))
                     .ok())
                return r;
            if (!(r = check_int(m, "survive", a.survive, 0, 8,
                                "A wall cell stays wall with this many wall neighbours out of 8."))
                     .ok())
                return r;
            if (a.minRegion < 0 || std::uint64_t(a.minRegion) > std::uint64_t(width) * std::uint64_t(height))
                return bad_field(m, "minRegion", std::to_string(a.minRegion), "0 to the number of cells",
                                 "Regions with fewer cells than this are filled with wall.");
            break;
        }
        case LevelMethod::Walk: {
            const WalkOptions& a = o.walk;
            if (!(r = check_int(m, "walkers", a.walkers, 1, 64,
                                "Several walkers make rounder caves, one makes a tunnel."))
                     .ok())
                return r;
            if (!(r = check_frac(m, "coverage", a.coverage, 0.01, 0.9,
                                 "Coverage is the fraction of the inside that ends as floor."))
                     .ok())
                return r;
            if (!(r = check_frac(m, "turnChance", a.turnChance, 0.0, 1.0, "Chance per step that a walker turns.")).ok())
                return r;
            if (a.maxSteps < 0)
                return bad_field(m, "maxSteps", std::to_string(a.maxSteps), "0 (automatic) or more",
                                 "Use 0 for the default.");
            if (!(r = check_frac(m, "roomChance", a.roomChance, 0.0, 1.0,
                                 "Chance per step to drop a room (0 = none; try 0.01)."))
                     .ok())
                return r;
            if (!(r = check_int(m, "roomMin", a.roomMin, 2, 15, "Dropped rooms are 2 to 15 cells per side.")).ok())
                return r;
            if (a.roomMax < a.roomMin || a.roomMax > 15)
                return bad_field(m, "roomMax", std::to_string(a.roomMax),
                                 std::to_string(a.roomMin) + " to 15 (not below roomMin)",
                                 "Raise roomMax or lower roomMin.");
            break;
        }
        case LevelMethod::Maze: {
            const MazeOptions& a = o.maze;
            if (!(r = check_int(m, "corridorWidth", a.corridorWidth, 1, 3, "Corridors are 1 to 3 cells wide.")).ok())
                return r;
            if (!(r = check_int(m, "wallWidth", a.wallWidth, 1, 3, "Walls are 1 to 3 cells thick.")).ok()) return r;
            if (!(r = check_frac(m, "braid", a.braid, 0.0, 1.0, "0 keeps a perfect maze, 1 opens every dead end."))
                     .ok())
                return r;
            int s = a.corridorWidth + a.wallWidth;
            int cols = (width - a.wallWidth) / s, rows = (height - a.wallWidth) / s;
            if (cols < 2 || rows < 2)
                return Error{"level generator 'maze': a " + std::to_string(width) + " x " + std::to_string(height) +
                                 " level holds only " + std::to_string(cols) + " x " + std::to_string(rows) +
                                 " maze cells with corridorWidth " + std::to_string(a.corridorWidth) +
                                 " and wallWidth " + std::to_string(a.wallWidth) + " (it needs at least 2 x 2)",
                             "Make the level bigger or the corridors and walls thinner."};
            break;
        }
    }
    return {};
}

std::uint64_t level_hash(const LevelLayout& l) {
    std::uint64_t h = 1469598103934665603ull;
    auto mix = [&](std::uint64_t v) {
        h ^= v;
        h *= 1099511628211ull;
    };
    mix(std::uint64_t(l.width));
    mix(std::uint64_t(l.height));
    for (LevelCell c : l.cells) mix(std::uint64_t(c));
    return h;
}

// ------------------------------------------------------------------------------------------------------------ the engine

struct LevelGenerator::Impl {
    LevelOptions opt;
    int W = 0, H = 0;
    Rng rng;
    LevelLayout lay;
    bool finished = false;
    int phase = 0;
    int nPhases = 1;
    std::size_t cursor = 0;  // position inside the phase
    double frac = 0.0;
    double prog = 0.0;
    std::int64_t workDone = 0;

    // rooms
    struct Node {
        int x, y, w, h;
        int left = -1, right = -1, room = -1;
    };
    std::vector<Node> nodes;
    std::vector<int> stack, leaves, internals;
    std::vector<int> roomOf;  // room id per cell (-1 outside rooms), rooms method only
    std::set<std::pair<int, int>> linkSet;
    std::vector<LevelPoint> path;

    // caves
    std::vector<LevelCell> next;
    std::vector<std::int32_t> label, seen, parent;
    std::vector<std::vector<int>> regionCells;
    struct Region {
        int size = 0, x0 = 0, y0 = 0, x1 = 0, y1 = 0;
    };
    std::vector<Region> regions;
    std::vector<int> order, work_stack, queue, joinList;
    std::vector<char> keep, joined;
    std::size_t head = 0;
    std::uint32_t stamp = 0;
    int pass = 0;
    bool bfsActive = false;

    // walk
    struct Walker {
        int x = 0, y = 0, dir = 0;
        bool started = false;
    };
    std::vector<Walker> walkers;
    std::vector<int> carved;
    std::int64_t steps = 0, maxSteps = 0, floorCount = 0, target = 0;

    // maze
    int cols = 0, rows = 0, cw = 1, ww = 1;
    std::vector<std::uint8_t> open, vis;
    std::size_t visitedCount = 0;  // lattice cells visited so far (the progress of phase 0)
    std::vector<int> list;

    Impl(const LevelOptions& o, int w, int h, std::uint64_t seed) : opt(o), W(w), H(h), rng(seed) {
        lay.width = w;
        lay.height = h;
        lay.cells.assign(std::size_t(w) * std::size_t(h), LevelCell::Wall);
    }

    std::size_t idx(int x, int y) const { return std::size_t(y) * std::size_t(W) + std::size_t(x); }
    LevelCell& cell(int x, int y) { return lay.cells[idx(x, y)]; }
    bool walkable(int x, int y) const {
        return x >= 0 && y >= 0 && x < W && y < H && is_walkable(lay.cells[idx(x, y)]);
    }

    void enter(int p) {
        phase = p;
        cursor = 0;
        frac = 0.0;
    }
    void set_frac(std::size_t cur, std::size_t total) { frac = total ? double(cur) / double(total) : 1.0; }

    void init() {
        switch (opt.method) {
            case LevelMethod::Rooms: init_rooms(); break;
            case LevelMethod::Caves: nPhases = 7; break;
            case LevelMethod::Walk: init_walk(); break;
            case LevelMethod::Maze: init_maze(); break;
        }
    }

    int advance() {
        switch (opt.method) {
            case LevelMethod::Rooms: return advance_rooms();
            case LevelMethod::Caves: return advance_caves();
            case LevelMethod::Walk: return advance_walk();
            case LevelMethod::Maze: return advance_maze();
        }
        return 1;
    }

    // ---- the last phase of every method: the dead ends, one row per unit ----
    int advance_dead_ends() {
        int y = int(cursor);
        for (int x = 0; x < W; ++x) {
            if (!walkable(x, y)) continue;
            int n =
                int(walkable(x + 1, y)) + int(walkable(x - 1, y)) + int(walkable(x, y + 1)) + int(walkable(x, y - 1));
            if (n == 1) lay.deadEnds.push_back({x, y});
        }
        ++cursor;
        set_frac(cursor, std::size_t(H));
        if (int(cursor) >= H) finished = true;
        return W;
    }

    // ================================================================================================ rooms
    void init_rooms() {
        nPhases = 6;
        nodes.push_back({1, 1, W - 2, H - 2});
        stack.push_back(0);
        roomOf.assign(lay.cells.size(), -1);
    }

    int pick_room(int n) {
        while (nodes[std::size_t(n)].left >= 0) {
            const Node& nd = nodes[std::size_t(n)];
            n = rng.range_int(0, 1) == 0 ? nd.left : nd.right;
        }
        return nodes[std::size_t(n)].room;
    }

    void carve_square(LevelPoint p) {
        int c = opt.rooms.corridorWidth;
        int ox = std::clamp(p.x, 1, W - 1 - c), oy = std::clamp(p.y, 1, H - 1 - c);
        for (int y = oy; y < oy + c; ++y)
            for (int x = ox; x < ox + c; ++x)
                if (cell(x, y) == LevelCell::Wall) cell(x, y) = LevelCell::Corridor;
    }

    int carve_link(const LevelLink& l) {
        const LevelRoom& a = lay.rooms[std::size_t(l.roomA)];
        const LevelRoom& b = lay.rooms[std::size_t(l.roomB)];
        int x = rng.range_int(a.x, a.x + a.w - 1), y = rng.range_int(a.y, a.y + a.h - 1);
        int tx = rng.range_int(b.x, b.x + b.w - 1), ty = rng.range_int(b.y, b.y + b.h - 1);
        bool hFirst = rng.range_int(0, 1) == 0;
        path.clear();
        path.push_back({x, y});
        auto go_x = [&] {
            while (x != tx) {
                x += tx > x ? 1 : -1;
                path.push_back({x, y});
            }
        };
        auto go_y = [&] {
            while (y != ty) {
                y += ty > y ? 1 : -1;
                path.push_back({x, y});
            }
        };
        if (hFirst) {
            go_x();
            go_y();
        } else {
            go_y();
            go_x();
        }
        for (LevelPoint p : path) carve_square(p);
        if (opt.rooms.doors) {
            int c = opt.rooms.corridorWidth;
            for (std::size_t i = 0; i < path.size(); ++i) {
                LevelPoint p = path[i];
                if (cell(p.x, p.y) != LevelCell::Corridor) continue;
                for (int side = 0; side < 2; ++side) {
                    if (side == 0 ? i == 0 : i + 1 >= path.size()) continue;
                    LevelPoint q = path[side == 0 ? i - 1 : i + 1];
                    if (cell(q.x, q.y) != LevelCell::Floor) continue;
                    int dx = q.x - p.x, dy = q.y - p.y;
                    int px = dy != 0 ? 1 : 0, py = dx != 0 ? 1 : 0;  // the band runs along the room's wall
                    for (int k = 0; k < c; ++k) {
                        int bx = p.x + px * k, by = p.y + py * k, fx = bx + dx, fy = by + dy;
                        if (bx >= W || by >= H || fx < 0 || fy < 0 || fx >= W || fy >= H) continue;
                        if (cell(bx, by) != LevelCell::Corridor || cell(fx, fy) != LevelCell::Floor) continue;
                        cell(bx, by) = LevelCell::Door;
                        lay.doors.push_back({bx, by, roomOf[idx(fx, fy)], -1});
                    }
                }
            }
        }
        return int(path.size()) * opt.rooms.corridorWidth * opt.rooms.corridorWidth;
    }

    int advance_rooms() {
        const RoomsOptions& o = opt.rooms;
        switch (phase) {
            case 0: {  // split the partitions
                if (stack.empty()) {
                    enter(1);
                    return 1;
                }
                int ni = stack.back();
                stack.pop_back();
                Node n = nodes[std::size_t(ni)];
                int minLeaf = o.minRoomSize + 2 * o.padding, maxLeaf = o.maxRoomSize + 2 * o.padding;
                bool canV = n.w >= 2 * minLeaf, canH = n.h >= 2 * minLeaf;
                bool must = n.w > maxLeaf || n.h > maxLeaf;
                bool split = (canV || canH) && (must || rng.range_int(0, 3) == 0);
                if (!split) {
                    leaves.push_back(ni);
                } else {
                    bool vertical;
                    if (canV && canH)
                        vertical = n.w * 4 >= n.h * 5 ? true : (n.h * 4 >= n.w * 5 ? false : rng.range_int(0, 1) == 0);
                    else
                        vertical = canV;
                    Node l = n, r = n;
                    if (vertical) {
                        int cut = rng.range_int(minLeaf, n.w - minLeaf);
                        l.w = cut;
                        r.x += cut;
                        r.w -= cut;
                    } else {
                        int cut = rng.range_int(minLeaf, n.h - minLeaf);
                        l.h = cut;
                        r.y += cut;
                        r.h -= cut;
                    }
                    int li = int(nodes.size());
                    nodes.push_back(l);
                    nodes.push_back(r);
                    nodes[std::size_t(ni)].left = li;
                    nodes[std::size_t(ni)].right = li + 1;
                    internals.push_back(ni);
                    stack.push_back(li + 1);
                    stack.push_back(li);
                }
                frac = double(leaves.size()) / double(leaves.size() + stack.size() + 1);
                return 1;
            }
            case 1: {  // one room per leaf
                if (cursor >= leaves.size()) {
                    enter(2);
                    return 1;
                }
                Node& n = nodes[std::size_t(leaves[cursor])];
                int availW = n.w - 2 * o.padding, availH = n.h - 2 * o.padding;
                int rw = rng.range_int(o.minRoomSize, std::min(o.maxRoomSize, availW));
                int rh = rng.range_int(o.minRoomSize, std::min(o.maxRoomSize, availH));
                int rx = n.x + o.padding + rng.range_int(0, availW - rw);
                int ry = n.y + o.padding + rng.range_int(0, availH - rh);
                int id = int(lay.rooms.size());
                lay.rooms.push_back({id, rx, ry, rw, rh, rw * rh});
                n.room = id;
                for (int y = ry; y < ry + rh; ++y)
                    for (int x = rx; x < rx + rw; ++x) {
                        cell(x, y) = LevelCell::Floor;
                        roomOf[idx(x, y)] = id;
                    }
                ++cursor;
                set_frac(cursor, leaves.size());
                return rw * rh;
            }
            case 2: {  // the spanning tree: every partition joins a room of each half
                if (cursor >= internals.size()) {
                    enter(milli(o.loops) > 0 ? 3 : 4);
                    return 1;
                }
                const Node& n = nodes[std::size_t(internals[cursor])];
                int a = pick_room(n.left), b = pick_room(n.right);
                lay.links.push_back({a, b, false});
                linkSet.insert({std::min(a, b), std::max(a, b)});
                ++cursor;
                set_frac(cursor, internals.size());
                return 1;
            }
            case 3: {  // extra links: another pair across the same partition
                if (cursor >= internals.size()) {
                    enter(4);
                    return 1;
                }
                int lm = milli(o.loops);
                const Node& n = nodes[std::size_t(internals[cursor])];
                if (lm >= 1000 || rng.range_int(0, 999) < lm) {
                    for (int tries = 0; tries < 4; ++tries) {
                        int a = pick_room(n.left), b = pick_room(n.right);
                        if (linkSet.insert({std::min(a, b), std::max(a, b)}).second) {
                            lay.links.push_back({a, b, true});
                            break;
                        }
                    }
                }
                ++cursor;
                set_frac(cursor, internals.size());
                return 1;
            }
            case 4: {  // corridors, one link per unit
                if (cursor >= lay.links.size()) {
                    enter(5);
                    return 1;
                }
                int cost = carve_link(lay.links[cursor]);
                ++cursor;
                set_frac(cursor, lay.links.size());
                return cost;
            }
            default: return advance_dead_ends();
        }
    }

    // ================================================================================================ caves
    int advance_caves() {
        const CavesOptions& o = opt.caves;
        switch (phase) {
            case 0: {  // noise, one row per unit
                int y = int(cursor) + 1;
                int fm = milli(o.fill);
                for (int x = 1; x < W - 1; ++x)
                    cell(x, y) = rng.range_int(0, 999) < fm ? LevelCell::Wall : LevelCell::Floor;
                ++cursor;
                set_frac(cursor, std::size_t(H - 2));
                if (int(cursor) >= H - 2) {
                    if (o.steps > 0) next = lay.cells;
                    pass = 0;
                    enter(o.steps > 0 ? 1 : 2);
                }
                return W;
            }
            case 1: {  // smoothing: a pass is computed into `next` a row at a time and swapped in at its end
                int y = int(cursor) + 1;
                for (int x = 1; x < W - 1; ++x) {
                    int walls = 0;
                    for (int dy = -1; dy <= 1; ++dy)
                        for (int dx = -1; dx <= 1; ++dx)
                            if ((dx || dy) && !is_walkable(lay.cells[idx(x + dx, y + dy)])) ++walls;
                    bool wall = !is_walkable(lay.cells[idx(x, y)]);
                    bool nw = wall ? walls >= o.survive : walls >= o.birth;
                    next[idx(x, y)] = nw ? LevelCell::Wall : LevelCell::Floor;
                }
                ++cursor;
                if (int(cursor) >= H - 2) {
                    lay.cells.swap(next);
                    ++pass;
                    if (pass >= o.steps) {
                        enter(2);
                        label.assign(lay.cells.size(), -1);
                    } else {
                        cursor = 0;
                    }
                }
                frac = (double(pass) + double(cursor) / double(H - 2)) / double(o.steps);
                return W * 8;
            }
            case 2: return caves_label();
            case 3: return caves_prepare();
            case 4: {  // fill what is not kept, one row per unit
                int y = int(cursor);
                for (int x = 0; x < W; ++x) {
                    std::int32_t& lb = label[idx(x, y)];
                    if (lb >= 0 && !keep[std::size_t(lb)]) {
                        cell(x, y) = LevelCell::Wall;
                        lb = -1;
                    }
                }
                ++cursor;
                set_frac(cursor, std::size_t(H));
                if (int(cursor) >= H) enter(joinList.empty() ? 6 : 5);
                return W;
            }
            case 5: return caves_join();
            default: return advance_dead_ends();
        }
    }

    // Labels the regions (4-connected floor), up to 4096 cells per unit.
    int caves_label() {
        if (label.empty()) label.assign(lay.cells.size(), -1);
        int cost = 0;
        if (work_stack.empty()) {
            while (cursor < lay.cells.size() && cost < 4096) {
                std::size_t i = cursor++;
                ++cost;
                if (is_walkable(lay.cells[i]) && label[i] < 0) {
                    int id = int(regions.size());
                    Region r;
                    r.x0 = r.x1 = int(i % std::size_t(W));
                    r.y0 = r.y1 = int(i / std::size_t(W));
                    regions.push_back(r);
                    regionCells.emplace_back();
                    label[i] = id;
                    work_stack.push_back(int(i));
                    break;
                }
            }
        }
        for (int n = 0; n < 4096 && !work_stack.empty(); ++n, ++cost) {
            int i = work_stack.back();
            work_stack.pop_back();
            int id = label[std::size_t(i)];
            Region& r = regions[std::size_t(id)];
            int x = i % W, y = i / W;
            ++r.size;
            r.x0 = std::min(r.x0, x);
            r.x1 = std::max(r.x1, x);
            r.y0 = std::min(r.y0, y);
            r.y1 = std::max(r.y1, y);
            regionCells[std::size_t(id)].push_back(i);
            static const int dx[4] = {0, 1, 0, -1}, dy[4] = {-1, 0, 1, 0};
            for (int d = 0; d < 4; ++d) {
                int nx = x + dx[d], ny = y + dy[d];
                if (nx < 0 || ny < 0 || nx >= W || ny >= H) continue;
                std::size_t ni = idx(nx, ny);
                if (is_walkable(lay.cells[ni]) && label[ni] < 0) {
                    label[ni] = id;
                    work_stack.push_back(int(ni));
                }
            }
        }
        set_frac(cursor, lay.cells.size());
        if (cursor >= lay.cells.size() && work_stack.empty()) enter(3);
        return std::max(cost, 1);
    }

    // Orders the regions (largest first), decides which are kept and writes the rooms.
    int caves_prepare() {
        const CavesOptions& o = opt.caves;
        if (regions.empty()) {  // the automaton ate everything: leave one floor cell in the middle
            int cx = W / 2, cy = H / 2;
            cell(cx, cy) = LevelCell::Floor;
            Region r;
            r.size = 1;
            r.x0 = r.x1 = cx;
            r.y0 = r.y1 = cy;
            regions.push_back(r);
            regionCells.push_back({int(idx(cx, cy))});
            label[idx(cx, cy)] = 0;
        }
        order.resize(regions.size());
        for (std::size_t i = 0; i < order.size(); ++i) order[i] = int(i);
        std::stable_sort(order.begin(), order.end(),
                         [&](int a, int b) { return regions[std::size_t(a)].size > regions[std::size_t(b)].size; });
        keep.assign(regions.size(), 0);
        joined.assign(regions.size(), 0);
        for (std::size_t rank = 0; rank < order.size(); ++rank) {
            int id = order[rank];
            const Region& r = regions[std::size_t(id)];
            bool k = rank == 0 || (o.connect == CaveConnect::Join && r.size >= o.minRegion);
            if (!k) continue;
            keep[std::size_t(id)] = 1;
            int rid = int(lay.rooms.size());
            lay.rooms.push_back({rid, r.x0, r.y0, r.x1 - r.x0 + 1, r.y1 - r.y0 + 1, r.size});
            if (rank > 0) joinList.push_back(id);
        }
        joined[std::size_t(order[0])] = 1;
        enter(4);
        return int(regions.size()) + 1;
    }

    // Joins every kept region to the joined ones: a breadth-first search from the region through anything that is not outside the
    // border ends at the nearest joined cell and carves the path. Up to 1024 expansions per unit.
    int caves_join() {
        if (cursor >= joinList.size()) {
            enter(6);
            return 1;
        }
        int r = joinList[cursor];
        int cost = 0;
        if (!bfsActive) {
            if (seen.empty()) {
                seen.assign(lay.cells.size(), 0);
                parent.assign(lay.cells.size(), -1);
            }
            ++stamp;
            queue.clear();
            head = 0;
            for (int c : regionCells[std::size_t(r)]) {
                seen[std::size_t(c)] = std::int32_t(stamp);
                parent[std::size_t(c)] = -1;
                queue.push_back(c);
            }
            bfsActive = true;
            cost += int(queue.size());
        }
        static const int dx[4] = {0, 1, 0, -1}, dy[4] = {-1, 0, 1, 0};
        for (int n = 0; n < 1024 && head < queue.size(); ++n, ++cost) {
            int cur = queue[head++];
            int x = cur % W, y = cur / W;
            for (int d = 0; d < 4; ++d) {
                int nx = x + dx[d], ny = y + dy[d];
                if (nx < 1 || ny < 1 || nx > W - 2 || ny > H - 2) continue;
                std::size_t ni = idx(nx, ny);
                if (seen[ni] == std::int32_t(stamp)) continue;
                seen[ni] = std::int32_t(stamp);
                parent[ni] = cur;
                std::int32_t lb = label[ni];
                if (lb >= 0 && joined[std::size_t(lb)]) {
                    for (int c = cur; c != -1; c = parent[std::size_t(c)]) {
                        if (lay.cells[std::size_t(c)] == LevelCell::Wall) {
                            lay.cells[std::size_t(c)] = LevelCell::Corridor;
                            label[std::size_t(c)] = r;
                        }
                        ++cost;
                    }
                    joined[std::size_t(r)] = 1;
                    bfsActive = false;
                    ++cursor;
                    set_frac(cursor, joinList.size());
                    return std::max(cost, 1);
                }
                queue.push_back(int(ni));
            }
        }
        return std::max(cost, 1);
    }

    // ================================================================================================ walk
    void init_walk() {
        nPhases = 2;
        const WalkOptions& o = opt.walk;
        std::int64_t inside = std::int64_t(W - 2) * std::int64_t(H - 2);
        maxSteps = o.maxSteps > 0 ? o.maxSteps : 20 * inside;
        target = std::max<std::int64_t>(1, inside * micro(o.coverage) / 1000000);
        walkers.assign(std::size_t(o.walkers), Walker{});
        int cx = W / 2, cy = H / 2;
        cell(cx, cy) = LevelCell::Floor;
        carved.push_back(int(idx(cx, cy)));
        floorCount = 1;
    }

    void carve_walk_room(int cx, int cy) {
        const WalkOptions& o = opt.walk;
        int rw = std::min(rng.range_int(o.roomMin, o.roomMax), W - 2),
            rh = std::min(rng.range_int(o.roomMin, o.roomMax), H - 2);
        int rx = std::clamp(cx - rw / 2, 1, W - 1 - rw), ry = std::clamp(cy - rh / 2, 1, H - 1 - rh);
        int id = int(lay.rooms.size());
        lay.rooms.push_back({id, rx, ry, rw, rh, rw * rh});
        for (int y = ry; y < ry + rh; ++y)
            for (int x = rx; x < rx + rw; ++x)
                if (cell(x, y) == LevelCell::Wall) {
                    cell(x, y) = LevelCell::Floor;
                    carved.push_back(int(idx(x, y)));
                    ++floorCount;
                }
    }

    int advance_walk() {
        if (phase == 1) return advance_dead_ends();
        const WalkOptions& o = opt.walk;
        static const int dx[4] = {0, 1, 0, -1}, dy[4] = {-1, 0, 1, 0};
        int tm = milli(o.turnChance), rm = micro(o.roomChance);
        int done = 0;
        while (done < 256) {
            if (floorCount >= target || steps >= maxSteps) {
                enter(1);
                break;
            }
            Walker& w = walkers[std::size_t(steps % std::int64_t(walkers.size()))];
            if (!w.started) {
                int c = carved[std::size_t(rng.range_int(0, int(carved.size()) - 1))];
                w.x = c % W;
                w.y = c / W;
                w.dir = rng.range_int(0, 3);
                w.started = true;
            }
            if (tm > 0 && (tm >= 1000 || rng.range_int(0, 999) < tm)) w.dir = rng.range_int(0, 3);
            int nx = w.x + dx[w.dir], ny = w.y + dy[w.dir];
            if (nx < 1 || ny < 1 || nx > W - 2 || ny > H - 2) {
                w.dir = rng.range_int(0, 3);
            } else {
                w.x = nx;
                w.y = ny;
                if (cell(nx, ny) == LevelCell::Wall) {
                    cell(nx, ny) = LevelCell::Floor;
                    carved.push_back(int(idx(nx, ny)));
                    ++floorCount;
                }
            }
            if (rm > 0 && rng.range_int(0, 999999) < rm) carve_walk_room(w.x, w.y);
            ++steps;
            ++done;
        }
        frac = std::min(1.0, std::max(double(floorCount) / double(target), double(steps) / double(maxSteps)));
        return std::max(done, 1);
    }

    // ================================================================================================ maze
    void init_maze() {
        nPhases = 3;
        const MazeOptions& o = opt.maze;
        cw = o.corridorWidth;
        ww = o.wallWidth;
        cols = (W - ww) / (cw + ww);
        rows = (H - ww) / (cw + ww);
        open.assign(std::size_t(cols) * std::size_t(rows), 0);
        vis.assign(open.size(), 0);
        int start = rng.range_int(0, cols * rows - 1);
        visit(start);
        list.push_back(start);
    }

    static constexpr int kDx[4] = {0, 1, 0, -1};
    static constexpr int kDy[4] = {-1, 0, 1, 0};

    void carve_rect(int x0, int y0, int w, int h) {
        for (int y = y0; y < y0 + h; ++y)
            for (int x = x0; x < x0 + w; ++x) cell(x, y) = LevelCell::Floor;
    }
    void visit(int c) {
        vis[std::size_t(c)] = 1;
        ++visitedCount;
        carve_rect(ww + (c % cols) * (cw + ww), ww + (c / cols) * (cw + ww), cw, cw);
    }
    void open_passage(int c, int d) {
        int nc = c + kDx[d] + kDy[d] * cols;
        open[std::size_t(c)] |= std::uint8_t(1 << d);
        open[std::size_t(nc)] |= std::uint8_t(1 << ((d + 2) % 4));
        int s = cw + ww;
        int lo = d == 1 || d == 2 ? c : nc;  // the cell to the left of / above the passage
        int x0 = ww + (lo % cols) * s, y0 = ww + (lo / cols) * s;
        if (d % 2 == 1)
            carve_rect(x0 + cw, y0, ww, cw);
        else
            carve_rect(x0, y0 + cw, cw, ww);
    }
    bool has_neighbour(int c, int d) const {
        int x = c % cols + kDx[d], y = c / cols + kDy[d];
        return x >= 0 && y >= 0 && x < cols && y < rows;
    }
    int degree(int c) const { return std::popcount(unsigned(open[std::size_t(c)])); }

    int advance_maze() {
        const MazeOptions& o = opt.maze;
        switch (phase) {
            case 0: {  // grow the maze, up to 64 iterations per unit
                int cost = 0;
                for (int it = 0; it < 64 && !list.empty(); ++it, ++cost) {
                    std::size_t li = list.size() - 1;
                    if (o.algorithm == MazeAlgorithm::GrowingTree && rng.range_int(0, 1) == 1)
                        li = std::size_t(rng.range_int(0, int(list.size()) - 1));
                    int c = list[li];
                    int cand[4], n = 0;
                    for (int d = 0; d < 4; ++d)
                        if (has_neighbour(c, d) && !vis[std::size_t(c + kDx[d] + kDy[d] * cols)]) cand[n++] = d;
                    if (n == 0) {
                        if (o.algorithm == MazeAlgorithm::Backtracker) {
                            list.pop_back();
                        } else {
                            list[li] = list.back();
                            list.pop_back();
                        }
                        continue;
                    }
                    int d = cand[rng.range_int(0, n - 1)];
                    int nc = c + kDx[d] + kDy[d] * cols;
                    visit(nc);
                    open_passage(c, d);
                    list.push_back(nc);
                    cost += cw * cw + cw * ww;
                }
                set_frac(visitedCount, vis.size());
                if (list.empty()) enter(milli(o.braid) > 0 ? 1 : 2);
                return std::max(cost, 1);
            }
            case 1: {  // braid: open dead ends, up to 256 lattice cells per unit
                int bm = milli(o.braid), cost = 0;
                for (int n = 0; n < 256 && cursor < open.size(); ++n, ++cursor, ++cost) {
                    int c = int(cursor);
                    if (degree(c) != 1) continue;
                    if (!(bm >= 1000 || rng.range_int(0, 999) < bm)) continue;
                    int cand[4], n1 = 0, pref[4], n2 = 0;
                    for (int d = 0; d < 4; ++d) {
                        if (!has_neighbour(c, d) || (open[std::size_t(c)] >> d & 1)) continue;
                        cand[n1++] = d;
                        if (degree(c + kDx[d] + kDy[d] * cols) == 1) pref[n2++] = d;
                    }
                    if (n1 == 0) continue;
                    int d = n2 > 0 ? pref[rng.range_int(0, n2 - 1)] : cand[rng.range_int(0, n1 - 1)];
                    open_passage(c, d);
                    cost += cw * ww;
                }
                set_frac(cursor, open.size());
                if (cursor >= open.size()) enter(2);
                return std::max(cost, 1);
            }
            default: return advance_dead_ends();
        }
    }
};

LevelGenerator::LevelGenerator(std::unique_ptr<Impl> impl) : impl_(std::move(impl)) {}
LevelGenerator::~LevelGenerator() = default;

Result<std::unique_ptr<LevelGenerator>> LevelGenerator::create(const LevelOptions& options, int width, int height,
                                                               std::uint64_t seed) {
    Result<void> ok = validate_level_options(options, width, height);
    if (!ok.ok()) return ok.error();
    auto impl = std::make_unique<Impl>(options, width, height, seed);
    impl->init();
    return std::unique_ptr<LevelGenerator>(new LevelGenerator(std::move(impl)));
}

bool LevelGenerator::step(std::int64_t work) {
    Impl& s = *impl_;
    if (s.finished) return true;
    std::int64_t left = std::max<std::int64_t>(work, 1);
    while (left > 0 && !s.finished) {
        int cost = std::max(1, s.advance());
        left -= cost;
        s.workDone += cost;
    }
    double p = (double(s.phase) + s.frac) / double(s.nPhases);
    s.prog = std::max(s.prog, std::min(p, 0.999));
    return s.finished;
}

bool LevelGenerator::done() const { return impl_->finished; }
const LevelLayout& LevelGenerator::layout() const { return impl_->lay; }
double LevelGenerator::progress() const { return impl_->finished ? 1.0 : impl_->prog; }
std::int64_t LevelGenerator::work() const { return impl_->workDone; }

Result<LevelLayout> generate_level(const LevelOptions& options, int width, int height, std::uint64_t seed) {
    auto g = LevelGenerator::create(options, width, height, seed);
    if (!g.ok()) return g.error();
    while (!(*g)->step(1 << 20)) {
    }
    return (*g)->layout();
}

}  // namespace fa::levelgen
