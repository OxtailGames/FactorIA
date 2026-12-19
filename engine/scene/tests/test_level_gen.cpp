// Classic level generators (fa/scene/level_gen.h): determinism, the guarantees of every method, the options' errors and stepping.
#include <doctest.h>

#include <cmath>
#include <cstdint>
#include <set>
#include <string>
#include <vector>

#include "fa/scene/level_gen.h"

using namespace fa;
using namespace fa::levelgen;

namespace {

LevelLayout make(const LevelOptions& o, int w, int h, std::uint64_t seed) {
    auto r = generate_level(o, w, h, seed);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    return r.value();
}

LevelOptions with(LevelMethod m) {
    LevelOptions o;
    o.method = m;
    return o;
}

int walkable_count(const LevelLayout& l) {
    int n = 0;
    for (LevelCell c : l.cells) n += is_walkable(c) ? 1 : 0;
    return n;
}

bool walk_at(const LevelLayout& l, int x, int y) {
    return x >= 0 && y >= 0 && x < l.width && y < l.height && is_walkable(l.at(x, y));
}

// Number of 4-connected walkable regions.
int region_count(const LevelLayout& l) {
    std::vector<char> seen(l.cells.size(), 0);
    int regions = 0;
    for (int y = 0; y < l.height; ++y)
        for (int x = 0; x < l.width; ++x) {
            if (!walk_at(l, x, y) || seen[std::size_t(y) * std::size_t(l.width) + std::size_t(x)]) continue;
            ++regions;
            std::vector<std::pair<int, int>> st{{x, y}};
            seen[std::size_t(y) * std::size_t(l.width) + std::size_t(x)] = 1;
            while (!st.empty()) {
                auto [cx, cy] = st.back();
                st.pop_back();
                const int d[4][2] = {{1, 0}, {-1, 0}, {0, 1}, {0, -1}};
                for (auto& dd : d) {
                    int nx = cx + dd[0], ny = cy + dd[1];
                    std::size_t i = std::size_t(ny) * std::size_t(l.width) + std::size_t(nx);
                    if (walk_at(l, nx, ny) && !seen[i]) {
                        seen[i] = 1;
                        st.push_back({nx, ny});
                    }
                }
            }
        }
    return regions;
}

// Edges between 4-adjacent walkable cells.
int walkable_edges(const LevelLayout& l) {
    int e = 0;
    for (int y = 0; y < l.height; ++y)
        for (int x = 0; x < l.width; ++x)
            if (walk_at(l, x, y)) e += int(walk_at(l, x + 1, y)) + int(walk_at(l, x, y + 1));
    return e;
}

// The guarantees of every method.
void check_common(const LevelLayout& l) {
    REQUIRE(int(l.cells.size()) == l.width * l.height);
    for (int x = 0; x < l.width; ++x) {
        CHECK(l.at(x, 0) == LevelCell::Wall);
        CHECK(l.at(x, l.height - 1) == LevelCell::Wall);
    }
    for (int y = 0; y < l.height; ++y) {
        CHECK(l.at(0, y) == LevelCell::Wall);
        CHECK(l.at(l.width - 1, y) == LevelCell::Wall);
    }
    CHECK(walkable_count(l) > 0);
    CHECK(region_count(l) == 1);
    std::vector<LevelPoint> dead;
    for (int y = 0; y < l.height; ++y)
        for (int x = 0; x < l.width; ++x)
            if (walk_at(l, x, y) && int(walk_at(l, x + 1, y)) + int(walk_at(l, x - 1, y)) + int(walk_at(l, x, y + 1)) +
                                            int(walk_at(l, x, y - 1)) ==
                                        1)
                dead.push_back({x, y});
    CHECK(dead == l.deadEnds);
    for (std::size_t i = 0; i < l.rooms.size(); ++i) CHECK(l.rooms[i].id == int(i));
    int doorCells = 0;
    for (LevelCell c : l.cells) doorCells += c == LevelCell::Door ? 1 : 0;
    CHECK(doorCells == int(l.doors.size()));
}

LevelOptions rooms_opts() {
    LevelOptions o = with(LevelMethod::Rooms);
    return o;
}

// Rooms connected through the links only (a union-find over the room ids).
int linked_components(const LevelLayout& l) {
    std::vector<int> p(l.rooms.size());
    for (std::size_t i = 0; i < p.size(); ++i) p[i] = int(i);
    auto find = [&](int a) {
        while (p[std::size_t(a)] != a) a = p[std::size_t(a)] = p[std::size_t(p[std::size_t(a)])];
        return a;
    };
    for (const LevelLink& k : l.links) p[std::size_t(find(k.roomA))] = find(k.roomB);
    std::set<int> roots;
    for (std::size_t i = 0; i < p.size(); ++i) roots.insert(find(int(i)));
    return int(roots.size());
}

}  // namespace

TEST_CASE("level_gen: the same seed gives the same layout, other seeds differ, and a golden hash holds") {
    struct Case {
        LevelMethod m;
        std::uint64_t golden;
    };
    // Golden hashes: they must be the same on every platform. A change here is a change of every saved level of a seed.
    const Case cases[] = {{LevelMethod::Rooms, 7294652260481103422ull},
                          {LevelMethod::Caves, 6549175321703718338ull},
                          {LevelMethod::Walk, 5047189089973799833ull},
                          {LevelMethod::Maze, 13121936656607349142ull}};
    for (const Case& c : cases) {
        INFO(level_method_name(c.m));
        LevelOptions o = with(c.m);
        LevelLayout a = make(o, 48, 32, 1234), b = make(o, 48, 32, 1234), d = make(o, 48, 32, 1235);
        CHECK(level_hash(a) == level_hash(b));
        CHECK(a.cells == b.cells);
        CHECK(level_hash(a) != level_hash(d));
        check_common(a);
        check_common(d);
        CHECK(level_hash(a) == c.golden);
    }
}

TEST_CASE("level_gen: golden hashes of the non-default options hold") {
    struct Case {
        const char* name;
        LevelOptions options;
        int w, h;
        std::uint64_t golden;
    };
    std::vector<Case> cases;
    auto add = [&](const char* name, LevelOptions o, int w, int h, std::uint64_t golden) {
        cases.push_back({name, o, w, h, golden});
    };
    LevelOptions o = with(LevelMethod::Rooms);
    o.rooms.doors = true;
    o.rooms.loops = 0.6;
    add("rooms doors + loops", o, 56, 36, 4469949345220203325ull);
    o = with(LevelMethod::Rooms);
    o.rooms.corridorWidth = 3;
    o.rooms.padding = 2;
    o.rooms.minRoomSize = 5;
    add("rooms wide corridors", o, 64, 44, 7923964952235610162ull);
    o = with(LevelMethod::Caves);
    o.caves.connect = CaveConnect::Largest;
    o.caves.fill = 0.5;
    add("caves largest", o, 60, 40, 17370364534731577273ull);
    o = with(LevelMethod::Walk);
    o.walk.roomChance = 0.02;
    o.walk.walkers = 5;
    add("walk with rooms", o, 60, 40, 15000939167020317496ull);
    o = with(LevelMethod::Maze);
    o.maze.algorithm = MazeAlgorithm::GrowingTree;
    o.maze.braid = 0.5;
    add("maze growing tree + braid", o, 51, 35, 5764810411087929185ull);
    o = with(LevelMethod::Maze);
    o.maze.corridorWidth = 2;
    o.maze.wallWidth = 2;
    add("maze wide, size not a multiple", o, 47, 33, 1766344445831184253ull);
    for (const Case& c : cases) {
        INFO(c.name);
        LevelLayout a = make(c.options, c.w, c.h, 4321), b = make(c.options, c.w, c.h, 4321);
        CHECK(a.cells == b.cells);
        check_common(a);
        INFO("hash " << level_hash(a));
        CHECK(level_hash(a) == c.golden);
    }
}

TEST_CASE("level_gen: rooms, doors, links and dead ends agree with the cells") {
    LevelOptions o = rooms_opts();
    o.rooms.doors = true;
    o.rooms.loops = 0.5;
    for (std::uint64_t seed : {1u, 2u, 3u, 4u}) {
        LevelLayout l = make(o, 64, 40, seed);
        check_common(l);
        CHECK(l.rooms.size() >= 2);
        for (const LevelRoom& r : l.rooms) {
            CHECK(r.w >= o.rooms.minRoomSize);
            CHECK(r.w <= o.rooms.maxRoomSize);
            CHECK(r.h >= o.rooms.minRoomSize);
            CHECK(r.h <= o.rooms.maxRoomSize);
            CHECK(r.cells == r.w * r.h);
            for (int y = r.y; y < r.y + r.h; ++y)
                for (int x = r.x; x < r.x + r.w; ++x) CHECK(l.at(x, y) == LevelCell::Floor);
        }
        CHECK(!l.doors.empty());
        for (const LevelDoor& d : l.doors) {
            CHECK(l.at(d.x, d.y) == LevelCell::Door);
            REQUIRE(d.roomA >= 0);
            REQUIRE(d.roomA < int(l.rooms.size()));
            CHECK(d.roomB == -1);
            const LevelRoom& r = l.rooms[std::size_t(d.roomA)];
            bool next = false;
            const int dd[4][2] = {{1, 0}, {-1, 0}, {0, 1}, {0, -1}};
            for (auto& v : dd) {
                int nx = d.x + v[0], ny = d.y + v[1];
                if (nx >= r.x && nx < r.x + r.w && ny >= r.y && ny < r.y + r.h) next = true;
            }
            CHECK(next);
        }
    }
    // Without doors there are none.
    o.rooms.doors = false;
    LevelLayout l = make(o, 64, 40, 1);
    CHECK(l.doors.empty());
    for (LevelCell c : l.cells) CHECK(c != LevelCell::Door);
}

TEST_CASE("level_gen: rooms loops=0 is a tree of rooms and loops>0 adds links") {
    LevelOptions o = rooms_opts();
    o.rooms.corridorWidth = 2;
    for (std::uint64_t seed : {5u, 6u, 7u}) {
        o.rooms.loops = 0.0;
        LevelLayout tree = make(o, 80, 50, seed);
        REQUIRE(tree.rooms.size() >= 4);
        CHECK(tree.links.size() == tree.rooms.size() - 1);
        CHECK(linked_components(tree) == 1);
        for (const LevelLink& k : tree.links) CHECK(!k.loop);
        check_common(tree);

        o.rooms.loops = 1.0;
        LevelLayout loopy = make(o, 80, 50, seed);
        CHECK(loopy.links.size() > loopy.rooms.size() - 1);
        CHECK(linked_components(loopy) == 1);
        int extra = 0;
        for (const LevelLink& k : loopy.links) extra += k.loop ? 1 : 0;
        CHECK(extra == int(loopy.links.size() - (loopy.rooms.size() - 1)));
        check_common(loopy);
    }
}

TEST_CASE("level_gen: caves minRegion fills small regions and connect decides what is left") {
    LevelOptions o = with(LevelMethod::Caves);
    o.caves.fill = 0.5;
    o.caves.steps = 2;
    o.caves.minRegion = 0;
    o.caves.connect = CaveConnect::Join;
    LevelLayout joined = make(o, 64, 40, 9);
    check_common(joined);
    CHECK(joined.rooms.size() > 1);  // several regions were joined by tunnels
    bool tunnel = false;
    for (LevelCell c : joined.cells) tunnel = tunnel || c == LevelCell::Corridor;
    CHECK(tunnel);

    o.caves.minRegion = 40;
    LevelLayout filled = make(o, 64, 40, 9);
    check_common(filled);
    CHECK(filled.rooms.size() <= joined.rooms.size());
    for (std::size_t i = 1; i < filled.rooms.size(); ++i) CHECK(filled.rooms[i].cells >= 40);

    o.caves.connect = CaveConnect::Largest;
    o.caves.minRegion = 0;
    LevelLayout largest = make(o, 64, 40, 9);
    check_common(largest);
    CHECK(largest.rooms.size() == 1);
    CHECK(largest.rooms[0].cells == walkable_count(largest));
    for (LevelCell c : largest.cells) CHECK(c != LevelCell::Corridor);

    // A solid fill leaves one floor cell rather than an empty level.
    o.caves.fill = 1.0;
    LevelLayout solid = make(o, 20, 20, 1);
    CHECK(walkable_count(solid) == 1);
    check_common(solid);
}

TEST_CASE("level_gen: walk reaches its coverage and may drop rooms") {
    LevelOptions o = with(LevelMethod::Walk);
    o.walk.coverage = 0.3;
    LevelLayout l = make(o, 50, 30, 3);
    check_common(l);
    int inside = 48 * 28;
    CHECK(walkable_count(l) >= inside * 3 / 10);
    CHECK(l.rooms.empty());

    o.walk.roomChance = 0.02;
    LevelLayout r = make(o, 50, 30, 3);
    check_common(r);
    CHECK(!r.rooms.empty());
    for (const LevelRoom& room : r.rooms) {
        CHECK(room.w >= o.walk.roomMin);
        CHECK(room.w <= o.walk.roomMax);
        for (int y = room.y; y < room.y + room.h; ++y)
            for (int x = room.x; x < room.x + room.w; ++x) CHECK(l.width > x);
    }

    // maxSteps ends a walk that is below its coverage.
    LevelOptions few = with(LevelMethod::Walk);
    few.walk.coverage = 0.9;
    few.walk.maxSteps = 30;
    few.walk.walkers = 1;
    LevelLayout f = make(few, 50, 30, 3);
    check_common(f);
    CHECK(walkable_count(f) <= 31);
}

TEST_CASE("level_gen: a perfect maze is a tree, braid 1 leaves no dead end") {
    LevelOptions o = with(LevelMethod::Maze);
    for (MazeAlgorithm alg : {MazeAlgorithm::Backtracker, MazeAlgorithm::GrowingTree}) {
        o.maze.algorithm = alg;
        o.maze.braid = 0.0;
        LevelLayout tree = make(o, 41, 31, 11);
        check_common(tree);
        CHECK(walkable_edges(tree) == walkable_count(tree) - 1);
        CHECK(!tree.deadEnds.empty());

        o.maze.braid = 1.0;
        LevelLayout braided = make(o, 41, 31, 11);
        check_common(braided);
        CHECK(braided.deadEnds.empty());
        CHECK(walkable_edges(braided) >= walkable_count(braided));
    }
    // Wider corridors and walls.
    o.maze.corridorWidth = 2;
    o.maze.wallWidth = 2;
    o.maze.braid = 0.5;
    LevelLayout wide = make(o, 50, 34, 2);
    check_common(wide);
    CHECK(wide.rooms.empty());
}

TEST_CASE("level_gen: stepping in small chunks ends in the layout of generate_level") {
    for (LevelMethod m : {LevelMethod::Rooms, LevelMethod::Caves, LevelMethod::Walk, LevelMethod::Maze}) {
        INFO(level_method_name(m));
        LevelOptions o = with(m);
        o.rooms.doors = true;
        o.rooms.loops = 0.3;
        o.walk.roomChance = 0.01;
        o.maze.braid = 0.4;
        LevelLayout whole = make(o, 40, 28, 77);
        for (std::int64_t chunk : {1, 7, 100, 5000}) {
            auto g = LevelGenerator::create(o, 40, 28, 77);
            REQUIRE(g.ok());
            double last = 0.0;
            std::int64_t calls = 0;
            while (!(*g)->step(chunk)) {
                CHECK((*g)->progress() >= last);
                CHECK((*g)->progress() < 1.0);
                last = (*g)->progress();
                CHECK((*g)->layout().cells.size() == whole.cells.size());
                ++calls;
            }
            CHECK((*g)->progress() == 1.0);
            CHECK((*g)->done());
            CHECK((*g)->layout().cells == whole.cells);
            CHECK((*g)->layout().rooms.size() == whole.rooms.size());
            for (std::size_t i = 0; i < whole.rooms.size() && i < (*g)->layout().rooms.size(); ++i) {
                const LevelRoom& r = (*g)->layout().rooms[i];
                CHECK((r.id == whole.rooms[i].id && r.x == whole.rooms[i].x && r.y == whole.rooms[i].y &&
                       r.w == whole.rooms[i].w && r.h == whole.rooms[i].h && r.cells == whole.rooms[i].cells));
            }
            REQUIRE((*g)->layout().doors.size() == whole.doors.size());
            for (std::size_t i = 0; i < whole.doors.size(); ++i) {
                const LevelDoor& d = (*g)->layout().doors[i];
                CHECK((d.x == whole.doors[i].x && d.y == whole.doors[i].y && d.roomA == whole.doors[i].roomA &&
                       d.roomB == whole.doors[i].roomB));
            }
            REQUIRE((*g)->layout().links.size() == whole.links.size());
            for (std::size_t i = 0; i < whole.links.size(); ++i) {
                const LevelLink& k = (*g)->layout().links[i];
                CHECK((k.roomA == whole.links[i].roomA && k.roomB == whole.links[i].roomB &&
                       k.loop == whole.links[i].loop));
            }
            CHECK((*g)->layout().deadEnds == whole.deadEnds);
            if (chunk == 1) CHECK(calls > 0);
        }
        // The work count does not depend on the chunk size's granularity of calls beyond the units themselves.
        auto a = LevelGenerator::create(o, 40, 28, 77);
        auto b = LevelGenerator::create(o, 40, 28, 77);
        while (!(*a)->step(1)) {
        }
        while (!(*b)->step(1000)) {
        }
        CHECK((*a)->work() == (*b)->work());
    }
}

TEST_CASE("level_gen: option errors name the field and teach") {
    auto expect = [](LevelOptions o, int w, int h, const char* field) {
        INFO(field);
        auto r = LevelGenerator::create(o, w, h, 1);
        REQUIRE_FALSE(r.ok());
        INFO(r.error().to_string());
        CHECK(r.error().message.find(field) != std::string::npos);
        CHECK(!r.error().hint.empty());
    };
    LevelOptions o = with(LevelMethod::Rooms);
    o.rooms.corridorWidth = 4;
    expect(o, 40, 30, "corridorWidth");
    o = with(LevelMethod::Rooms);
    o.rooms.maxRoomSize = 2;
    expect(o, 40, 30, "maxRoomSize");
    o = with(LevelMethod::Rooms);
    o.rooms.loops = 1.5;
    expect(o, 40, 30, "loops");
    o = with(LevelMethod::Rooms);
    expect(o, 7, 30, "minRoomSize");  // too small for a room
    o = with(LevelMethod::Caves);
    o.caves.fill = 2.0;
    expect(o, 40, 30, "fill");
    o = with(LevelMethod::Caves);
    o.caves.birth = 9;
    expect(o, 40, 30, "birth");
    o = with(LevelMethod::Walk);
    o.walk.walkers = 0;
    expect(o, 40, 30, "walkers");
    o = with(LevelMethod::Walk);
    o.walk.coverage = 0.0;
    expect(o, 40, 30, "coverage");
    o = with(LevelMethod::Maze);
    o.maze.wallWidth = 0;
    expect(o, 40, 30, "wallWidth");
    o = with(LevelMethod::Maze);
    expect(o, 4, 30, "width");
    o = with(LevelMethod::Maze);
    o.maze.corridorWidth = 3;
    o.maze.wallWidth = 3;
    expect(o, 12, 30, "maze cells");
    // NaN is refused, not compared.
    o = with(LevelMethod::Maze);
    o.maze.braid = std::nan("");
    expect(o, 40, 30, "braid");
    // The size limits are checked before anything is allocated.
    o = with(LevelMethod::Caves);
    expect(o, 100000, 100000, "width");
    expect(o, 2048, 2049, "height");

    CHECK(parse_level_method("rooms").value() == LevelMethod::Rooms);
    auto bad = parse_level_method("room");
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("rooms") != std::string::npos);
    CHECK_FALSE(parse_cave_connect("joinn").ok());
    CHECK_FALSE(parse_maze_algorithm("prim").ok());
    CHECK(parse_maze_algorithm("growingTree").value() == MazeAlgorithm::GrowingTree);
}
