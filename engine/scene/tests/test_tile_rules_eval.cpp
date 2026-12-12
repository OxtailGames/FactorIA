// M102: the rule evaluator and checker (fa/scene/tile_rules.h: apply_tile_rules, check_tile_rules).
#include <doctest.h>

#include <cstdint>
#include <set>
#include <string>
#include <vector>

#include "fa/core/perf.h"
#include "fa/scene/tile_rules.h"

using namespace fa;

namespace {

// A map of w x h cells with the given logic values (row-major) and empty tiles.
Tilemap make_map(int w, int h, const std::vector<int>& logic = {}) {
    Tilemap tm;
    tm.tileSize = {16, 16};
    set_tilemap_grid(tm, w, h, std::vector<int>(std::size_t(w) * std::size_t(h), -1));
    for (std::size_t i = 0; i < logic.size(); ++i)
        if (logic[i] != 0) set_tilemap_logic(tm, int(i % std::size_t(w)), int(i / std::size_t(w)), logic[i]);
    return tm;
}

TileRules parse_rules(const std::string& rulesJson, const std::string& values = R"({"ground":1,"wall":2,"water":3})",
                      const std::string& extra = "") {
    const Json j = Json::parse(R"({"values":)" + values + extra + R"(,"rules":[)" + rulesJson + "]}");
    auto parsed = parse_tile_rules(j);
    if (!parsed.ok()) MESSAGE(parsed.error().message);
    REQUIRE(parsed.ok());
    return parsed.value();
}

int tile(const Tilemap& m, int c, int r) { return tilemap_tile_at(m, tilemap_size(m), c, r); }

std::vector<int> tiles_of(const Tilemap& m) { return tilemap_grid(m).tiles; }

// Evaluates the whole map; the Tilemap itself is the target "" and `others` are named targets.
std::vector<TileRuleOutput> eval(Tilemap& m, const TileRules& rules,
                                 std::vector<std::pair<std::string, Tilemap*>> others = {},
                                 const TileRegion* region = nullptr) {
    std::vector<TileRuleTarget> targets;
    targets.push_back({"", &m, 0});
    for (auto& [name, map] : others) targets.push_back({name, map, 0});
    return apply_tile_rules(m, rules, targets, region ? *region : tile_rules_whole_region(m));
}

std::size_t count_tile(const Tilemap& m, int value) {
    std::size_t n = 0;
    for (int t : tiles_of(m)) n += (t == value) ? 1 : 0;
    return n;
}

const TilemapIssue* find_issue(const std::vector<TilemapIssue>& v, const std::string& pointer,
                               const std::string& needle = "") {
    for (const TilemapIssue& i : v)
        if (i.pointer == pointer && i.message.find(needle) != std::string::npos) return &i;
    return nullptr;
}

std::vector<TileRuleTarget> self_target(Tilemap& m, int tileCount = 0) { return {{"", &m, tileCount}}; }

// A small deterministic generator for the property test (no std distributions: they differ between standard libraries).
struct Lcg {
    std::uint64_t s;
    std::uint32_t next() {
        s = s * 6364136223846793005ull + 1442695040888963407ull;
        return std::uint32_t(s >> 33);
    }
    int below(int n) { return int(next() % std::uint32_t(n)); }
};

}  // namespace

TEST_CASE("tile rules eval: every token of a pattern") {
    // ground=1 wall=2 water=3; the rule is a 1x1 pattern, so each token is tested on its own cell.
    const std::vector<int> logic = {0, 1, 2, 3};
    const auto run = [&](const std::string& token) {
        Tilemap m = make_map(4, 1, logic);
        eval(m, parse_rules(R"({"name":"r","pattern":[")" + token + R"("],"tiles":[7]})"));
        std::string s;
        for (int c = 0; c < 4; ++c) s += tile(m, c, 0) == 7 ? '#' : '.';
        return s;
    };
    CHECK(run("*") == "####");
    CHECK(run(".") == "#...");
    CHECK(run("!.") == ".###");
    CHECK(run("wall") == "..#.");
    CHECK(run("2") == "..#.");
    CHECK(run("!wall") == "##.#");
    CHECK(run("!2") == "##.#");
    CHECK(run("ground") == ".#..");
    CHECK(run("!ground") == "#.##");
}

TEST_CASE("tile rules eval: pattern sizes 1 to 7 and the map edges") {
    // A 9x9 map of walls: an N x N pattern of walls fires only where its whole window is inside the map (outside reads empty).
    for (int n : {1, 3, 5, 7}) {
        Tilemap m = make_map(9, 9, std::vector<int>(81, 2));
        std::string row;
        for (int i = 0; i < n; ++i) row += (i ? " wall" : "wall");
        std::string pattern;
        for (int i = 0; i < n; ++i) pattern += (i ? "," : "") + std::string("\"") + row + "\"";
        eval(m, parse_rules(R"({"name":"r","pattern":[)" + pattern + R"(],"tiles":[1]})"));
        const int inside = 9 - (n - 1);
        CHECK(count_tile(m, 1) == std::size_t(inside * inside));
    }
    {  // outside the map is empty: "." above the top row matches there and nowhere else
        Tilemap m = make_map(3, 2, std::vector<int>(6, 2));
        eval(m, parse_rules(R"({"name":"top","pattern":["* . *","* wall *","* * *"],"tiles":[4]})"));
        CHECK(tiles_of(m) == std::vector<int>{4, 4, 4, -1, -1, -1});
    }
    {  // and the corner sees empty on two sides
        Tilemap m = make_map(2, 2, std::vector<int>(4, 2));
        eval(m, parse_rules(R"({"name":"corner","pattern":[". . *",". wall *","* * *"],"tiles":[4]})"));
        CHECK(tiles_of(m) == std::vector<int>{4, -1, -1, -1});
    }
}

TEST_CASE("tile rules eval: chance is deterministic and follows the seeds") {
    const std::string rule = R"({"name":"grass","pattern":["ground"],"tiles":[5],"chance":0.5,"seed":3})";
    const auto run = [&](const std::string& ruleJson, int seed) {
        Tilemap m = make_map(32, 32, std::vector<int>(1024, 1));
        eval(m, parse_rules(ruleJson, R"({"ground":1})", R"(,"seed":)" + std::to_string(seed)));
        return tiles_of(m);
    };
    const std::vector<int> a = run(rule, 1);
    CHECK(a == run(rule, 1));
    CHECK(a != run(rule, 2));
    std::size_t n = 0;
    for (int t : a) n += (t == 5);
    CHECK(n > 400);
    CHECK(n < 624);
    // Exact cells, the same on every machine (integer arithmetic only): pins the hash and the threshold.
    CHECK(n == 504);
    std::uint64_t h = 1469598103934665603ull;
    for (int t : a) h = (h ^ std::uint64_t(t + 1)) * 1099511628211ull;
    CHECK(h == 4622990591460223331ull);
    std::size_t ones = 0, none = 0;
    for (int t : run(R"({"name":"a","pattern":["ground"],"tiles":[5],"chance":1})", 1)) ones += (t == 5);
    for (int t : run(R"({"name":"a","pattern":["ground"],"tiles":[5],"chance":0})", 1)) none += (t == 5);
    CHECK(ones == 1024);
    CHECK(none == 0);
    // A rule's own seed moves the cells without touching another rule's
    CHECK(run(R"({"name":"a","pattern":["ground"],"tiles":[5],"chance":0.5,"seed":1})", 1) !=
          run(R"({"name":"a","pattern":["ground"],"tiles":[5],"chance":0.5,"seed":2})", 1));
}

TEST_CASE("tile rules eval: weights pick the tile") {
    const auto count = [&](const std::string& weights, int tileValue) {
        Tilemap m = make_map(40, 40, std::vector<int>(1600, 1));
        eval(m, parse_rules(R"({"name":"v","pattern":["ground"],"tiles":[10,11],"weights":)" + weights + "}"));
        return count_tile(m, tileValue);
    };
    CHECK(count("[0,1]", 10) == 0);
    CHECK(count("[0,1]", 11) == 1600);
    CHECK(count("[1,0]", 10) == 1600);
    const std::size_t heavy = count("[3,1]", 10);
    CHECK(heavy > 1000);  // 75% of 1600 = 1200
    CHECK(heavy < 1400);
    CHECK(count("[3,1]", 10) + count("[3,1]", 11) == 1600);
    // no weights: equal chances
    Tilemap m = make_map(40, 40, std::vector<int>(1600, 1));
    eval(m, parse_rules(R"({"name":"v","pattern":["ground"],"tiles":[10,11,12,13]})"));
    for (int t = 10; t <= 13; ++t) {
        CHECK(count_tile(m, t) > 300);
        CHECK(count_tile(m, t) < 500);
    }
}

TEST_CASE("tile rules eval: stamps, anchors and the map edge") {
    // 2 wide x 3 high, -1 leaves a cell; the anchor is the cell put on the matched cell.
    const std::string stamp = R"("stamp":{"w":2,"h":3,"tiles":[1,2,3,-1,5,6]})";
    {
        Tilemap m = make_map(5, 5, {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0});
        eval(m, parse_rules(R"({"name":"tree","pattern":["ground"],)" + stamp + R"(,"anchor":[0,2]})"));
        // anchor (0,2) on cell (2,2): the stamp covers columns 2..3, rows 0..2
        CHECK(tile(m, 2, 0) == 1);
        CHECK(tile(m, 3, 0) == 2);
        CHECK(tile(m, 2, 1) == 3);
        CHECK(tile(m, 3, 1) == -1);  // left alone
        CHECK(tile(m, 2, 2) == 5);
        CHECK(tile(m, 3, 2) == 6);
        CHECK(count_tile(m, -1) == 25 - 5);
    }
    {  // the anchor on the stamp's last cell, matched at the map's corner: only what is inside the map is written
        Tilemap m = make_map(3, 3, {1, 0, 0, 0, 0, 0, 0, 0, 0});
        eval(m, parse_rules(R"({"name":"tree","pattern":["ground"],)" + stamp + R"(,"anchor":[1,2]})"));
        CHECK(tile(m, 0, 0) == 6);
        CHECK(count_tile(m, -1) == 8);
    }
    {  // a cell at the bottom-right edge, anchor at the top-left: the stamp is cut by the map
        Tilemap m = make_map(3, 3, {0, 0, 0, 0, 0, 0, 0, 0, 1});
        eval(m, parse_rules(R"({"name":"tree","pattern":["ground"],)" + stamp + R"(,"anchor":[0,0]})"));
        CHECK(tile(m, 2, 2) == 1);
        CHECK(count_tile(m, -1) == 8);
    }
}

TEST_CASE("tile rules eval: mirrors write the flip bit, offset and stamps mirror with them") {
    // "wall with ground to its right"; the mirrored reading is "ground to its left".
    const std::string pattern = R"("pattern":["* * *","* wall ground","* * *"])";
    {
        Tilemap m = make_map(5, 1, {1, 2, 1, 2, 2});
        eval(m, parse_rules(R"({"name":"edge",)" + pattern + R"(,"tiles":[5],"mirrorX":true})"));
        CHECK(tile(m, 1, 0) == 5);  // the plain reading wins when both match
        CHECK(tile(m, 3, 0) == (5 | kTileFlipX));
        CHECK(tile(m, 4, 0) == -1);
        // without the mirror flag the second wall is not dressed
        Tilemap plain = make_map(5, 1, {1, 2, 1, 2, 2});
        eval(plain, parse_rules(R"({"name":"edge",)" + pattern + R"(,"tiles":[5]})"));
        CHECK(tile(plain, 3, 0) == -1);
    }
    {  // vertical: "wall with ground below" / mirrored "above"
        Tilemap m = make_map(3, 3, {0, 1, 0, 0, 2, 0, 0, 2, 0});
        eval(m,
             parse_rules(R"({"name":"edge","pattern":["* * *","* wall *","* ground *"],"tiles":[5],"mirrorY":true})"));
        CHECK(tile(m, 1, 1) == (5 | kTileFlipY));
        CHECK(count_tile(m, -1) == 8);
    }
    {  // both mirrors: a pattern that only matches mirrored in x and y
        Tilemap m = make_map(3, 3, {1, 0, 0, 0, 2, 0, 0, 0, 0});
        eval(
            m,
            parse_rules(
                R"({"name":"d","pattern":["* * *","* wall *","* * ground"],"tiles":[5],"mirrorX":true,"mirrorY":true})"));
        CHECK(tile(m, 1, 1) == (5 | kTileFlipX | kTileFlipY));
    }
    {  // a mirrored match is the whole rule mirrored: the offset too
        Tilemap m = make_map(5, 1, {0, 1, 2, 0, 0});
        eval(m, parse_rules(R"({"name":"o",)" + pattern + R"(,"tiles":[5],"offset":[1,0],"mirrorX":true})"));
        CHECK(tile(m, 1, 0) == (5 | kTileFlipX));  // matched at (2,0) mirrored, written at (2,0) - 1
        CHECK(count_tile(m, -1) == 4);
    }
    {  // and so does a stamp: its columns and its anchor
        Tilemap m = make_map(5, 1, {0, 1, 2, 0, 0});
        eval(m, parse_rules(R"({"name":"s",)" + pattern +
                            R"(,"stamp":{"w":2,"h":1,"tiles":[7,8]},"anchor":[0,0],"mirrorX":true})"));
        CHECK(tile(m, 2, 0) == (7 | kTileFlipX));
        CHECK(tile(m, 1, 0) == (8 | kTileFlipX));
    }
}

TEST_CASE("tile rules eval: offset and every") {
    {
        Tilemap m = make_map(4, 2, {1, 0, 0, 0, 0, 0, 0, 1});
        eval(m, parse_rules(R"({"name":"o","pattern":["ground"],"tiles":[5],"offset":[1,1]})"));
        CHECK(tile(m, 1, 1) == 5);
        CHECK(count_tile(m, 5) == 1);  // (3,1) + (1,1) is outside the map: dropped
    }
    {
        Tilemap m = make_map(6, 4, std::vector<int>(24, 1));
        eval(m, parse_rules(R"({"name":"e","pattern":["ground"],"tiles":[5],"every":[2,3],"everyOffset":[1,1]})"));
        for (int r = 0; r < 4; ++r)
            for (int c = 0; c < 6; ++c) CHECK((tile(m, c, r) == 5) == ((c - 1) % 2 == 0 && (r - 1) % 3 == 0));
        // cells to the left of the offset: (0 - 1) % 2 is -1 in C++, and column 0 is not on the grid of 1, 3, 5
        CHECK(tile(m, 0, 1) == -1);
    }
}

TEST_CASE("tile rules eval: stop, continue and targets") {
    {
        Tilemap m = make_map(1, 1, {1});
        eval(m, parse_rules(
                    R"({"name":"a","pattern":["ground"],"tiles":[1]},{"name":"b","pattern":["ground"],"tiles":[2]})"));
        CHECK(tile(m, 0, 0) == 1);  // stop is the default: the first rule wins
    }
    {
        Tilemap m = make_map(1, 1, {1});
        eval(
            m,
            parse_rules(
                R"({"name":"a","pattern":["ground"],"tiles":[1],"stop":false},{"name":"b","pattern":["ground"],"tiles":[2]})"));
        CHECK(tile(m, 0, 0) == 2);  // keep looking: the later write wins
    }
    {  // a stop rule of one target does not stop another target
        Tilemap m = make_map(1, 1, {1});
        Tilemap decor = make_map(1, 1);
        auto out = eval(
            m,
            parse_rules(
                R"({"name":"a","pattern":["ground"],"tiles":[1]},{"name":"b","target":"decor","pattern":["ground"],"tiles":[2]},{"name":"c","pattern":["ground"],"tiles":[3]})"),
            {{"decor", &decor}});
        CHECK(tile(m, 0, 0) == 1);
        CHECK(tile(decor, 0, 0) == 2);
        REQUIRE(out.size() == 2);
        CHECK(out[0].target == "");
        CHECK(out[1].target == "decor");
        CHECK(out[1].changes.size() == 1);
        CHECK(out[1].changes[0].before == -1);
        CHECK(out[1].changes[0].after == 2);
    }
    {  // a rule whose target is not given is skipped
        Tilemap m = make_map(1, 1, {1});
        auto out = eval(m, parse_rules(R"({"name":"b","target":"nowhere","pattern":["ground"],"tiles":[2]})"));
        CHECK(out.empty());
        CHECK(tile(m, 0, 0) == -1);
    }
    {  // a rule that does not match does not stop the next one; a chance of 0 is not a match
        Tilemap m = make_map(1, 1, {1});
        eval(
            m,
            parse_rules(
                R"({"name":"a","pattern":["wall"],"tiles":[1]},{"name":"z","pattern":["ground"],"tiles":[3],"chance":0},{"name":"b","pattern":["ground"],"tiles":[2]})"));
        CHECK(tile(m, 0, 0) == 2);
    }
}

TEST_CASE("tile rules eval: the output layer is rewritten in the region and edits are counted") {
    Tilemap m = make_map(4, 1, {1, 0, 1, 0});
    for (int c = 0; c < 4; ++c) set_tilemap_tile(m, c, 0, 9);  // hand-painted tiles on the output layer
    const TileRules rules = parse_rules(R"({"name":"g","pattern":["ground"],"tiles":[5]})");
    // a region of the first two columns: cells no rule writes become empty, the rest is left alone
    const TileRegion left{0, 0, 1, 0};
    auto out = eval(m, rules, {}, &left);
    CHECK(tiles_of(m) == std::vector<int>{5, -1, 9, 9});
    REQUIRE(out.size() == 1);
    REQUIRE(out[0].changes.size() == 2);
    CHECK(out[0].changes[0].col == 0);
    CHECK(out[0].changes[0].before == 9);
    CHECK(out[0].changes[0].after == 5);
    CHECK(out[0].changes[1].after == -1);
    // the whole map: the hand-painted cell in the right half is cleared too
    eval(m, rules);
    CHECK(tiles_of(m) == std::vector<int>{5, -1, 5, -1});
    // a second run changes nothing and writes nothing
    const TilemapStamp stamp = tilemap_stamp(m);
    out = eval(m, rules);
    CHECK(out[0].changes.empty());
    CHECK(tilemap_stamp(m) == stamp);
    // every change went through set_tilemap_tile: the edit log explains it
    Tilemap n = make_map(4, 1, {1, 0, 1, 0});
    const TilemapStamp before = tilemap_stamp(n);
    eval(n, rules);
    std::span<const TileEdit> edits;
    REQUIRE(tilemap_edits_since(n, before, edits));
    CHECK(edits.size() == 2);
    // a region outside the map, and a map without size, do nothing
    const TileRegion outside{10, 10, 12, 12};
    CHECK(eval(n, rules, {}, &outside)[0].changes.empty());
    Tilemap empty;
    CHECK(eval(empty, rules)[0].changes.empty());
}

TEST_CASE("tile rules eval: the region of edits") {
    const TileRulesReach reach{1, 2, 3};  // total 6
    std::vector<TileEdit> edits(2);
    edits[0].cell = 10 * 20 + 10;  // (10, 10) of a 20 x 20 map
    edits[1].cell = 1 * 20 + 2;    // (2, 1)
    TileRegion r = tile_rules_region_for_edits(edits, reach, 20, 20);
    CHECK(r.col0 == 0);
    CHECK(r.row0 == 0);
    CHECK(r.col1 == 16);
    CHECK(r.row1 == 16);
    edits.resize(1);
    r = tile_rules_region_for_edits(edits, reach, 20, 20);
    CHECK(r.col0 == 4);
    CHECK(r.col1 == 16);
    edits[0].cell = 999;  // outside
    CHECK(tile_rules_region_for_edits(edits, reach, 20, 20).empty());
    CHECK(tile_rules_region_for_edits({}, reach, 20, 20).empty());
    CHECK(tile_rules_region_for_edits(edits, reach, 0, 0).empty());
}

TEST_CASE("tile rules eval: an incremental evaluation equals the whole map (property test)") {
    // Walls with tops, sides, chance and weights, a 2x3 stamp, a 5x5 pattern, offsets, mirrors, every and a second layer.
    const TileRules rules = parse_rules(R"(
      {"name":"top","pattern":["* . *","* wall *","* * *"],"tiles":[10,11],"weights":[2,1],"stop":false},
      {"name":"side","pattern":["* * *","ground wall *","* * *"],"tiles":[12],"mirrorX":true,"offset":[0,1],"stop":false},
      {"name":"floor","pattern":["ground"],"tiles":[1,2,3],"chance":0.7,"seed":5},
      {"name":"water","pattern":["* * * * *","* water water * *","* water water * *","* * * * *","* * * * *"],"tiles":[20],"stop":false},
      {"name":"tree","pattern":[". . .",". ground .",". . ."],"stamp":{"w":2,"h":3,"tiles":[30,31,32,-1,34,35]},"anchor":[1,2],"every":[3,2],"chance":0.5,"stop":false},
      {"name":"shadow","target":"decor","pattern":["* * *","* wall *","* * ground"],"tiles":[40],"offset":[-2,-1],"mirrorY":true,"stop":false},
      {"name":"flower","target":"decor","pattern":["!. * *","* ground *","* * !wall"],"tiles":[41,42],"mirrorX":true,"mirrorY":true}
    )",
                                        R"({"ground":1,"wall":2,"water":3})", R"(,"seed":11)");
    const TileRulesReach reach = tile_rules_reach(rules);
    CHECK(reach.window == 2);
    CHECK(reach.stamp == 2);

    Lcg rng{2024};
    const int w = 24, h = 20;
    std::vector<int> logic(std::size_t(w) * std::size_t(h));
    for (int& v : logic) v = rng.below(4);
    Tilemap m = make_map(w, h, logic);
    Tilemap decor = make_map(w, h);
    eval(m, rules, {{"decor", &decor}});
    CHECK(count_tile(m, -1) < w * h);
    CHECK(count_tile(decor, -1) < w * h);

    std::size_t compared = 0;
    for (int step = 0; step < 250; ++step) {
        const TilemapStamp stamp = tilemap_logic_stamp(m);
        const int edits = step % 5 == 4 ? 3 : 1;
        for (int k = 0; k < edits; ++k) set_tilemap_logic(m, rng.below(w), rng.below(h), rng.below(4));
        std::span<const TileEdit> log;
        REQUIRE(tilemap_logic_edits_since(m, stamp, log));
        const TileRegion region = tile_rules_region_for_edits(log, reach, w, h);
        if (!region.empty()) eval(m, rules, {{"decor", &decor}}, &region);

        Tilemap ref = m;
        Tilemap refDecor = decor;
        eval(ref, rules, {{"decor", &refDecor}});
        if (tiles_of(ref) != tiles_of(m) || tiles_of(refDecor) != tiles_of(decor)) {
            FAIL("step " << step << ": the incremental result differs from the whole map");
        }
        ++compared;
    }
    CHECK(compared == 250);
}

TEST_CASE("tile rules check: static, hidden and never-fires problems") {
    Tilemap m = make_map(4, 1, {1, 2, 1, 2});
    {  // unknown target, with did-you-mean
        TileRules rules = parse_rules(R"({"name":"a","target":"decorr","pattern":["ground"],"tiles":[1]})");
        Tilemap decor = make_map(4, 1);
        std::vector<TileRuleTarget> targets = {{"", &m, 0}, {"decor", &decor, 0}};
        const auto issues = check_tile_rules(m, rules, targets);
        const TilemapIssue* i = find_issue(issues, "/rules/rules/0/target", "decorr");
        REQUIRE(i);
        CHECK(i->error);
        CHECK(i->hint.find("decor") != std::string::npos);
        CHECK(i->message.find("'a'") != std::string::npos);
    }
    {  // a tile outside the tileset, in tiles and in a stamp; the anchor of a hand-built rule
        TileRules rules = parse_rules(R"({"name":"a","pattern":["ground"],"tiles":[3,50,268435456]},
            {"name":"s","pattern":["wall"],"stamp":{"w":1,"h":2,"tiles":[1,60]},"anchor":[0,1]})");
        auto issues = check_tile_rules(m, rules, self_target(m, 16));
        CHECK(find_issue(issues, "/rules/rules/0/tiles/1", "outside the tileset"));
        CHECK(find_issue(issues, "/rules/rules/0/tiles/2") == nullptr);  // flip bits are not the index
        CHECK(find_issue(issues, "/rules/rules/0/tiles/0") == nullptr);
        CHECK(find_issue(issues, "/rules/rules/1/stamp/tiles/1", "outside the tileset"));
        // an unknown tile count checks nothing
        CHECK(find_issue(check_tile_rules(m, rules, self_target(m, 0)), "/rules/rules/0/tiles/1") == nullptr);
        rules.rules[1].anchorX = 4;
        issues = check_tile_rules(m, rules, self_target(m, 0));
        const TilemapIssue* a = find_issue(issues, "/rules/rules/1/anchor");
        REQUIRE(a);
        CHECK(a->error);
    }
    {  // a value no cell holds: a warning that names it
        const TileRules rules = parse_rules(R"({"name":"w","pattern":["* * *","* water *","* * *"],"tiles":[1]})");
        const auto issues = check_tile_rules(m, rules, self_target(m));
        const TilemapIssue* i = find_issue(issues, "/rules/rules/0/pattern/1", "'water' (3)");
        REQUIRE(i);
        CHECK_FALSE(i->error);
        CHECK(issues.size() == 1);  // and no second "never fires" line for the same rule
    }
    {  // hidden by an earlier stop rule
        const TileRules rules = parse_rules(R"(
            {"name":"any wall","pattern":["wall"],"tiles":[1]},
            {"name":"wall again","pattern":["wall"],"tiles":[2]},
            {"name":"not ground","pattern":["!ground"],"tiles":[3]},
            {"name":"wall in ground","pattern":["* * *","ground wall ground","* * *"],"tiles":[4]},
            {"name":"ok","pattern":["ground"],"tiles":[5]})");
        const auto issues = check_tile_rules(m, rules, self_target(m));
        const TilemapIssue* h = find_issue(issues, "/rules/rules/1/pattern", "hidden by the earlier rule 'any wall'");
        REQUIRE(h);
        CHECK_FALSE(h->error);
        CHECK(find_issue(issues, "/rules/rules/2/pattern", "hidden") == nullptr);  // "!ground" is wider than "wall"
        CHECK(find_issue(issues, "/rules/rules/3/pattern", "hidden by the earlier rule 'any wall'"));
        CHECK(find_issue(issues, "/rules/rules/4/pattern", "hidden") == nullptr);
    }
}

TEST_CASE("tile rules check: what does not hide a rule") {
    Tilemap m = make_map(4, 1, {1, 2, 1, 2});
    const auto hidden = [&](const std::string& first, const std::string& second) {
        const TileRules rules = parse_rules(first + "," + second);
        for (const TilemapIssue& i : check_tile_rules(m, rules, self_target(m)))
            if (i.message.find("hidden") != std::string::npos) return true;
        return false;
    };
    const std::string wide = R"({"name":"first","pattern":["* * *","* wall *","* * *"],"tiles":[1]})";
    const std::string narrow = R"({"name":"second","pattern":["* * *","ground wall *","* * *"],"tiles":[2]})";
    CHECK(hidden(wide, narrow));        // wider tokens hide a narrower pattern
    CHECK_FALSE(hidden(narrow, wide));  // the reverse does not
    CHECK_FALSE(hidden(R"({"name":"first","pattern":["wall"],"tiles":[1],"stop":false})", narrow));
    CHECK_FALSE(hidden(R"({"name":"first","pattern":["wall"],"tiles":[1],"chance":0.5})", narrow));
    CHECK_FALSE(hidden(R"({"name":"first","pattern":["wall"],"tiles":[1],"every":[2,1]})", narrow));
    CHECK_FALSE(hidden(R"({"name":"first","target":"decor","pattern":["wall"],"tiles":[1]})", narrow));
    CHECK(hidden(R"({"name":"first","pattern":["!ground"],"tiles":[1]})",
                 R"({"name":"second","pattern":["wall"],"tiles":[2]})"));
    CHECK(hidden(R"({"name":"first","pattern":["!ground"],"tiles":[1]})",
                 R"({"name":"second","pattern":["."],"tiles":[2]})"));
    CHECK(hidden(R"({"name":"first","pattern":["!."],"tiles":[1]})",
                 R"({"name":"second","pattern":["wall"],"tiles":[2]})"));
    CHECK_FALSE(hidden(R"({"name":"first","pattern":["!."],"tiles":[1]})",
                       R"({"name":"second","pattern":["!ground"],"tiles":[2]})"));
    // a mirrored later rule is hidden only when every reading is covered
    const std::string left =
        R"({"name":"second","pattern":["* * *","ground wall *","* * *"],"tiles":[2],"mirrorX":true})";
    CHECK_FALSE(hidden(R"({"name":"first","pattern":["* * *","ground wall *","* * *"],"tiles":[1]})", left));
    CHECK(hidden(R"({"name":"first","pattern":["* * *","ground wall *","* * *"],"tiles":[1],"mirrorX":true})", left));
}

TEST_CASE("tile rules check: a rule that matches nothing on the current map") {
    Tilemap m = make_map(3, 1, {1, 2, 1});
    const TileRules rules = parse_rules(R"(
        {"name":"fires","pattern":["wall"],"tiles":[1],"stop":false},
        {"name":"needs two walls","pattern":["* * *","wall wall *","* * *"],"tiles":[2]},
        {"name":"every other","pattern":["wall"],"tiles":[3],"every":[2,1],"stop":false},
        {"name":"mirrored fires","pattern":["* * *","* wall ground","* * *"],"tiles":[4],"mirrorX":true})");
    const auto issues = check_tile_rules(m, rules, self_target(m));
    CHECK(find_issue(issues, "/rules/rules/0/pattern") == nullptr);
    const TilemapIssue* i = find_issue(issues, "/rules/rules/1/pattern", "matches no cell on the current map");
    REQUIRE(i);
    CHECK_FALSE(i->error);
    CHECK(i->hint.find("not an error") != std::string::npos);
    CHECK(find_issue(issues, "/rules/rules/2/pattern", "no cell"));  // the only wall is in column 1: 1 % 2 != 0
    CHECK(find_issue(issues, "/rules/rules/3/pattern") == nullptr);
    // the same rules on a map with a second wall: the hint goes away
    Tilemap n = make_map(3, 1, {2, 2, 1});
    CHECK(find_issue(check_tile_rules(n, rules, self_target(n)), "/rules/rules/1/pattern") == nullptr);
    // a map without logic: every value is unused
    Tilemap bare = make_map(3, 1);
    CHECK_FALSE(check_tile_rules(bare, rules, self_target(bare)).empty());
    // issues come in rule order and the same twice
    const auto again = check_tile_rules(m, rules, self_target(m));
    REQUIRE(again.size() == issues.size());
    for (std::size_t k = 0; k < issues.size(); ++k) CHECK(again[k].pointer == issues[k].pointer);
    for (std::size_t k = 1; k < issues.size(); ++k) CHECK(issues[k - 1].pointer <= issues[k].pointer);
}

TEST_CASE("tile rules check: a long list ends with a count") {
    std::string rules;
    for (int i = 0; i < 150; ++i)
        rules +=
            std::string(i ? "," : "") + R"({"name":"r)" + std::to_string(i) + R"(","pattern":["wall"],"tiles":[1]})";
    Tilemap m = make_map(2, 1, {1, 1});
    const auto issues = check_tile_rules(m, parse_rules(rules), self_target(m));
    REQUIRE(issues.size() == std::size_t(kMaxTileRulesCheckIssues) + 1);
    CHECK(issues.back().message.find("more problems") != std::string::npos);
}

TEST_CASE("tile rules eval: a 256x256 map with 50 rules of 5x5 stays inside the time budget") {
    Lcg rng{99};
    std::vector<int> logic(256 * 256);
    for (int& v : logic) v = rng.below(4);
    Tilemap m = make_map(256, 256, logic);
    std::string rules;
    for (int i = 0; i < 50; ++i) {
        std::string rows;
        for (int r = 0; r < 5; ++r) {
            std::string row;
            for (int c = 0; c < 5; ++c) {
                std::string t = "*";
                if (r == 2 && c == 2)
                    t = std::to_string(1 + i % 3);
                else if ((r + c + i) % 6 == 0)
                    t = std::to_string((r * 5 + c + i) % 4);
                else if ((r + c + i) % 6 == 1)
                    t = "!" + std::to_string((r + i) % 4);
                row += (c ? " " : "") + t;
            }
            rows += (r ? "," : "") + std::string("\"") + row + "\"";
        }
        rules += std::string(i ? "," : "") + R"({"name":"r)" + std::to_string(i) + R"(","pattern":[)" + rows +
                 R"(],"tiles":[)" + std::to_string(i) + R"(],"stop":false,"mirrorX":true})";
    }
    const TileRules parsed = parse_rules(rules, R"({})");
    const TileRulesReach reach = tile_rules_reach(parsed);

    const double t0 = thread_cpu_seconds();
    const auto out = eval(m, parsed);
    const double whole = thread_cpu_seconds() - t0;
    CHECK(out[0].changes.size() > 100);
    // 50 ms is the target of an optimized or -O1 build; the test allows ten times that (a loaded CI VM, MSVC Debug).
    CHECK(whole < 0.5 * test_speed_budget_scale());

    // around one edit the work follows the reach, not the map (absolute budget only: a CPU-time ratio is flaky on CI)
    const double t1 = thread_cpu_seconds();
    for (int k = 0; k < 200; ++k) {
        const TilemapStamp stamp = tilemap_logic_stamp(m);
        set_tilemap_logic(m, rng.below(256), rng.below(256), rng.below(4));
        std::span<const TileEdit> edits;
        REQUIRE(tilemap_logic_edits_since(m, stamp, edits));
        const TileRegion region = tile_rules_region_for_edits(edits, reach, 256, 256);
        eval(m, parsed, {}, &region);
    }
    const double edits = thread_cpu_seconds() - t1;
    CHECK(edits < 0.5 * test_speed_budget_scale());
    MESSAGE("whole map ", whole * 1000, " ms, 200 edits ", edits * 1000, " ms");
}

TEST_CASE("tile rules: a map whose width x height does not match its tiles is refused quickly") {
    Tilemap hostile;
    hostile.tileSize = {16, 16};
    hostile.width = 100000;
    hostile.height = 100000;
    set_tilemap_tiles(hostile, Json::parse("[0, 1]"));  // two tiles, 10^10 cells claimed
    const TileRules rules = parse_rules(R"({"name":"a","pattern":["*"],"tiles":[1]})");
    CHECK_FALSE(set_tilemap_tile(hostile, 99999, 99999, 3));
    CHECK_FALSE(set_tilemap_logic(hostile, 99999, 99999, 3));
    CHECK(hostile.tiles.size() == 2);
    CHECK(hostile.logic.empty());
    const double t0 = thread_cpu_seconds();
    const auto out = eval(hostile, rules);
    REQUIRE(out.size() == 1);
    CHECK(out[0].changes.empty());
    const std::vector<TileRuleTarget> targets = {{"", &hostile, 0}};
    const auto issues = check_tile_rules(hostile, rules, targets);
    REQUIRE(issues.size() == 1);
    CHECK(issues[0].error);
    CHECK(issues[0].message.find("more than the") != std::string::npos);
    CHECK(thread_cpu_seconds() - t0 < 2.0 * test_speed_budget_scale());
}

TEST_CASE("tile rules: weights beyond the tiles never pick an index past them") {
    Tilemap m = make_map(8, 8);
    TileRules rules = parse_rules(R"({"name":"a","pattern":["*"],"tiles":[5,6]})");
    rules.rules[0].weights = {1, 1, 1, 1, 1, 1, 1, 1, 1, 1};  // hand-built: more weights than tiles
    eval(m, rules);
    for (int t : tiles_of(m)) CHECK((t == 5 || t == 6));
}

TEST_CASE("tile rules: the check skips the 'matches no cell' hint on too much work and names a rule with no target") {
    Tilemap big;
    big.tileSize = {16, 16};
    big.width = 4096;
    big.height = 4096;  // 16.7 M cells, the most a Tilemap holds
    set_tilemap_tiles(big, Json::parse("[0]"));
    std::string list;
    for (int i = 0; i < 20; ++i)
        list +=
            std::string(i ? "," : "") + R"({"name":"r)" + std::to_string(i) + R"(","pattern":["ground"],"tiles":[1]})";
    const TileRules many = parse_rules(list);
    const std::vector<TileRuleTarget> targets = {{"", &big, 0}};
    const auto issues = check_tile_rules(big, many, targets);
    const TilemapIssue* skipped = find_issue(issues, "/rules/rules", "skipped");
    REQUIRE(skipped);
    CHECK_FALSE(skipped->error);

    // 1024 x 1024 cells x 40 rules is 41.9 M tests, over kMaxNeverFiresWork (33.5 M): skipped with one warning, also on a map
    // far from the cell limit
    Tilemap mid = big;
    mid.width = 1024;
    mid.height = 1024;
    std::string forty;
    for (int i = 0; i < 40; ++i)
        forty +=
            std::string(i ? "," : "") + R"({"name":"r)" + std::to_string(i) + R"(","pattern":["ground"],"tiles":[1]})";
    const std::vector<TileRuleTarget> midTargets = {{"", &mid, 0}};
    CHECK(find_issue(check_tile_rules(mid, parse_rules(forty), midTargets), "/rules/rules", "skipped"));

    Tilemap small = make_map(4, 4);
    const TileRules one = parse_rules(R"({"name":"a","pattern":["*"],"tiles":[1]})");
    const auto noTarget = check_tile_rules(small, one, {});
    const TilemapIssue* issue = find_issue(noTarget, "/rules/rules/0/target");
    REQUIRE(issue);
    CHECK(issue->error);
}
