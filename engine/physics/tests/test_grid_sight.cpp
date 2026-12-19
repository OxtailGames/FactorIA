// Sight on a tile grid: symmetric shadowcasting field of view, line of sight and lines (fa/physics/grid_sight.h).
#include <doctest.h>

#include <algorithm>
#include <string>
#include <vector>

#include "fa/core/math.h"
#include "fa/physics/grid_sight.h"

using namespace fa;

namespace {

// A map from rows of text: '#' blocks, anything else is open.
struct Map {
    int w = 0, h = 0;
    std::vector<std::string> rows;
    explicit Map(std::vector<std::string> r) : w(int(r[0].size())), h(int(r.size())), rows(std::move(r)) {}
    Map(int width, int height) : w(width), h(height), rows(std::size_t(height), std::string(std::size_t(width), '.')) {}
    bool wall(int c, int r) const { return rows[std::size_t(r)][std::size_t(c)] == '#'; }
    SightBlocks blocks() const {
        return [this](int c, int r) { return wall(c, r); };
    }
    SightField fov(int c, int r, const SightOptions& o = {}) const { return sight_fov(w, h, blocks(), c, r, o); }
    bool los(int c0, int r0, int c1, int r1, const SightOptions& o = {}) const {
        return sight_los(w, h, blocks(), {c0, r0}, {c1, r1}, o);
    }
};

}  // namespace

TEST_CASE("sight_fov: an open room is seen whole, per metric the radius cuts a disc, a square, a diamond") {
    Map m(21, 21);
    CHECK(m.fov(10, 10).count == 441);
    SightOptions o;
    o.radius = 5;
    o.metric = SightMetric::Chebyshev;
    CHECK(m.fov(10, 10, o).count == 121);
    o.metric = SightMetric::Manhattan;
    CHECK(m.fov(10, 10, o).count == 61);
    o.metric = SightMetric::Euclidean;
    SightField f = m.fov(10, 10, o);
    CHECK(f.count == 81);  // the cells with dx * dx + dy * dy <= 25
    CHECK(f.visible(15, 10));
    CHECK_FALSE(f.visible(15, 11));  // 25 + 1 > 25
    CHECK(f.visible(13, 14));        // 9 + 16
    CHECK_FALSE(f.visible(14, 14));  // 32
    o.radius = 0;
    CHECK(m.fov(10, 10, o).count == 1);
    // the window is clipped to the grid, so a corner viewer costs a quarter
    o.radius = 5;
    f = m.fov(0, 0, o);
    CHECK(f.col0 == 0);
    CHECK(f.row0 == 0);
    CHECK(f.width == 6);
    CHECK(f.height == 6);
    CHECK(f.visible(0, 5));
    CHECK_FALSE(f.visible(-1, 0));
    CHECK_FALSE(f.visible(6, 0));
}

TEST_CASE("sight_fov: a pillar casts a clean shadow, walls are seen, no gaps on the diagonals") {
    Map m({"...........", "...........", "...........", "...........", "...........", ".....#.....", "...........",
           "...........", "...........", "...........", "..........."});
    SightField f = m.fov(5, 8);
    CHECK(f.visible(5, 5));        // the pillar itself
    CHECK_FALSE(f.visible(5, 4));  // straight behind it
    CHECK_FALSE(f.visible(5, 0));
    CHECK(f.visible(3, 4));  // well to the side
    CHECK(f.visible(7, 4));
    CHECK(f.visible(5, 6));
    // a diagonal pillar: the shadow reaches along the diagonal, nothing leaks through the corner
    Map d({"...........", "...........", "...........", "...........", "...........", ".....@.....", "......#....",
           "...........", "...........", "...........", "..........."});
    d.rows[5][5] = '.';
    SightField g = d.fov(5, 5);
    CHECK(g.visible(6, 6));
    CHECK_FALSE(g.visible(7, 7));
    CHECK_FALSE(g.visible(9, 9));
    CHECK(g.visible(7, 6));
    CHECK(g.visible(6, 7));
    // two walls that touch at a corner stay shut
    Map k({".......", ".......", ".......", "...#...", "..#....", ".......", "......."});
    CHECK_FALSE(k.fov(1, 5).visible(5, 1));
    CHECK_FALSE(k.los(1, 5, 5, 1));
}

TEST_CASE("sight_fov: corridors, rooms behind walls and doors") {
    Map m({"###########", "#.........#", "#####.#####", "    #.#    ", "    #.#    ", "    #.#    "});
    SightField f = m.fov(1, 1);
    CHECK(f.visible(9, 1));
    CHECK_FALSE(f.visible(5, 2));      // the opening below is hidden by the wall in front of it (a shallow angle)
    CHECK(f.visible(4, 2));            // the wall itself is seen
    CHECK(m.fov(4, 1).visible(5, 2));  // from beside it, the opening is seen
    CHECK_FALSE(f.visible(5, 4));
    SightField g = m.fov(5, 5);
    CHECK(g.visible(5, 1));  // straight up the shaft
    CHECK(g.visible(4, 3));  // the wall beside it
    CHECK_FALSE(g.visible(1, 1));
    CHECK_FALSE(g.visible(9, 1));
    // a viewer standing in a wall sees out of it, and a blocked viewer cell does not hide the neighbours
    Map n({"#####", "#.#.#", "#####"});
    CHECK(n.fov(1, 1).visible(2, 1));
    CHECK_FALSE(n.fov(1, 1).visible(3, 1));
    Map p({".#."});
    CHECK(p.fov(1, 0).visible(0, 0));
}

TEST_CASE("sight_fov: edges of the grid, a 1x1 grid, off-grid viewers") {
    Map one({"."});
    CHECK(one.fov(0, 0).count == 1);
    CHECK(one.los(0, 0, 0, 0));
    CHECK_FALSE(one.los(0, 0, 1, 0));
    Map wall({"#"});
    CHECK(wall.fov(0, 0).count == 1);
    CHECK(one.fov(1, 0).count == 0);
    CHECK(one.fov(-1, 0).count == 0);
    CHECK(sight_fov(0, 0, SightBlocks{}, 0, 0).count == 0);
    Map m(7, 1);
    CHECK(m.fov(0, 0).count == 7);
    CHECK(m.fov(6, 0).count == 7);
    Map col(1, 5);
    CHECK(col.fov(0, 2).count == 5);
    Map room(9, 9);
    CHECK(room.fov(0, 8).count == 81);
    CHECK(room.fov(8, 0).count == 81);
    // negative radius = no limit; a huge radius does not overflow
    SightOptions o;
    o.radius = 2000000000;
    CHECK(room.fov(4, 4, o).count == 81);
    CHECK(room.los(0, 0, 8, 8, o));
}

TEST_CASE("sight: symmetric on random maps, and line of sight is the field of view") {
    Rng rng(20260);
    const SightMetric metrics[3] = {SightMetric::Euclidean, SightMetric::Chebyshev, SightMetric::Manhattan};
    for (int round = 0; round < 6; ++round) {
        const int w = 14 + rng.range_int(0, 10), h = 12 + rng.range_int(0, 10);
        Map m(w, h);
        const float density = 0.12f + 0.07f * float(round);
        for (int r = 0; r < h; ++r)
            for (int c = 0; c < w; ++c)
                if (rng.chance(density)) m.rows[std::size_t(r)][std::size_t(c)] = '#';
        for (SightMetric metric : metrics) {
            SightOptions o;
            o.radius = round % 2 ? 7 : -1;
            o.metric = metric;
            std::vector<SightField> fields;
            for (int r = 0; r < h; ++r)
                for (int c = 0; c < w; ++c) fields.push_back(m.fov(c, r, o));
            int pairs = 0;
            for (int a = 0; a < w * h; ++a) {
                if (m.wall(a % w, a / w)) continue;
                for (int b = 0; b < w * h; ++b) {
                    if (m.wall(b % w, b / w)) continue;
                    const bool ab = fields[std::size_t(a)].visible(b % w, b / w);
                    const bool ba = fields[std::size_t(b)].visible(a % w, a / w);
                    if (ab != ba) FAIL("asymmetric: " << a % w << "," << a / w << " <-> " << b % w << "," << b / w);
                    ++pairs;
                }
            }
            CHECK(pairs > 100);
            // los agrees with the field, for open cells and walls alike
            for (int a = 0; a < w * h; a += 5)
                for (int b = 0; b < w * h; ++b) {
                    const bool inField = fields[std::size_t(a)].visible(b % w, b / w);
                    if (m.los(a % w, a / w, b % w, b / w, o) != inField)
                        FAIL("los differs from fov: " << a % w << "," << a / w << " -> " << b % w << "," << b / w);
                }
        }
    }
}

TEST_CASE("sight_line: Bresenham, symmetric, both ends included") {
    auto l = sight_line({0, 0}, {5, 2});
    REQUIRE(l.size() == 6);
    CHECK(l.front() == std::make_pair(0, 0));
    CHECK(l.back() == std::make_pair(5, 2));
    auto r = sight_line({5, 2}, {0, 0});
    std::reverse(r.begin(), r.end());
    CHECK(r == l);
    CHECK(sight_line({3, 3}, {3, 3}).size() == 1);
    CHECK(sight_line({0, 0}, {0, 4}).size() == 5);
    CHECK(sight_line({4, 4}, {0, 0}).size() == 5);
    CHECK(sight_line({0, 0}, {100, 3}, 10).size() == 10);
    Rng rng(5);
    for (int i = 0; i < 200; ++i) {
        std::pair<int, int> a{rng.range_int(-20, 20), rng.range_int(-20, 20)},
            b{rng.range_int(-20, 20), rng.range_int(-20, 20)};
        auto f = sight_line(a, b), g = sight_line(b, a);
        std::reverse(g.begin(), g.end());
        CHECK(f == g);
        CHECK(f.front() == a);
        CHECK(f.back() == b);
    }
}

TEST_CASE("sight_line_scan: the cut line and the first blocker are those of the whole line, in both directions") {
    Rng rng(11);
    for (int i = 0; i < 300; ++i) {
        std::pair<int, int> a{rng.range_int(-15, 15), rng.range_int(-15, 15)},
            b{rng.range_int(-15, 15), rng.range_int(-15, 15)};
        const std::size_t cap = std::size_t(rng.range_int(0, 12));
        const int salt = rng.range_int(0, 5);
        const SightBlocks blocks = [salt](int c, int r) { return ((c * 7 + r * 13 + salt) % 6) == 0; };
        const auto whole = sight_line(a, b);
        const SightLine s = sight_line_scan(a, b, cap, &blocks);
        std::vector<std::pair<int, int>> want = whole;
        if (cap > 0 && want.size() > cap) want.resize(cap);
        CHECK(s.cells == want);
        CHECK(s.cells == sight_line(a, b, cap));
        CHECK(s.truncated == (cap > 0 && whole.size() > cap));
        bool found = false;
        for (std::size_t k = 1; k < whole.size() && !found; ++k)
            if (blocks(whole[k].first, whole[k].second)) {
                found = true;
                CHECK(s.blocker == whole[k]);
            }
        CHECK(s.hasBlocker == found);
    }
    // a very long line costs memory for the cap only
    const SightLine big = sight_line_scan({16000000, 0}, {0, 0}, 4097, nullptr);
    CHECK(big.cells.size() == 4097);
    CHECK(big.truncated);
    CHECK(big.cells.front() == std::make_pair(16000000, 0));
}

TEST_CASE("sight_fov: a big grid and a long line of sight finish") {
    Map m(1024, 1024);
    Rng rng(9);
    for (int i = 0; i < 20000; ++i)
        m.rows[std::size_t(rng.range_int(0, 1023))][std::size_t(rng.range_int(0, 1023))] = '#';
    SightOptions o;
    o.radius = 60;
    SightField f = m.fov(512, 512, o);
    CHECK(f.count > 1000);
    CHECK(f.width == 121);
    // the whole map at once: a count only, no tight time budget
    SightField all = m.fov(512, 512);
    CHECK(all.count > 10000);
    Map open(1024, 1024);
    CHECK(open.los(0, 0, 1023, 1023));
    CHECK(open.los(1023, 5, 0, 900));
}
