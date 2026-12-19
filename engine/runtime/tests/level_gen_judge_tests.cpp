// judge_filled_grid (engine/runtime/src/level_gen_common.cpp): the constraints and the reachability check of tilemap.generate, run on a
// grid that something other than the WFC solver filled (the classic methods). The command form is tested in wfc_commands_tests.cpp.
#include <doctest.h>

#include "../src/level_gen_common.h"

using namespace fa;
using namespace fa::level_gen_detail;

namespace {

// Symbols: 0 = '#' (tile 0), 1 = '.' (tile 1), 2 = '@' (tile 2).
struct Judge {
    SampleData sample;
    Constraints cons;
    ReachSpec reach;
    int width = 6, height = 5;
    int symbols = 3;

    Judge() {
        sample.present = true;
        sample.ascii = true;
        sample.glyphs = read_ascii_sample(Json::parse(R"({"rows":["#.@"],"legend":{"#":0,".":1,"@":2}})"));
        sample.width = 3;
        sample.height = 1;
    }
    void rules(const std::string& extra) {
        const Json a = Json::parse("{" + extra + "}");
        const ModelView view = glyph_model_view(sample);
        cons = parse_constraints(a, view, width, height);
        reach = parse_reachability(a, view, sample, nullptr, cons, width, height);
    }
    // A room of floor with a wall border.
    std::vector<int> room() const {
        std::vector<int> c(std::size_t(width * height), 1);
        for (int y = 0; y < height; ++y)
            for (int x = 0; x < width; ++x)
                if (x == 0 || y == 0 || x == width - 1 || y == height - 1) c[std::size_t(y * width + x)] = 0;
        return c;
    }
    GridJudgement judge(std::vector<int>& cells, std::uint64_t seed = 5) {
        const auto& glyphs = sample.glyphs.glyphs;
        return judge_filled_grid(cells, seed, cons, reach, width, height, symbols,
                                 [&](int s) { return glyphs[std::size_t(s)].tile; });
    }
};

bool has(const std::string& s, const std::string& n) { return s.find(n) != std::string::npos; }

}  // namespace

TEST_CASE("judge_filled_grid: a grid with no rules is accepted, a grid of the wrong size is refused") {
    Judge j;
    j.rules("");
    auto cells = j.room();
    auto r = j.judge(cells);
    CHECK(r.accepted);
    CHECK(r.why.empty());
    CHECK(r.reachReport.is_null());
    cells.pop_back();
    r = j.judge(cells);
    CHECK_FALSE(r.accepted);
    CHECK_MESSAGE(has(r.why, "6 x 5"), r.why);
}

TEST_CASE("judge_filled_grid: cell rules, forbidden symbols and counts name what they found") {
    Judge j;
    auto cells = j.room();

    j.rules(R"("constraints":{"fixed":[{"at":[2,2],"tile":"#"}]})");
    auto r = j.judge(cells);
    CHECK_FALSE(r.accepted);
    CHECK_MESSAGE(has(r.why, "(2, 2)"), r.why);
    j.rules(R"("constraints":{"fixed":[{"at":[2,2],"tile":"."}],"border":{"tile":"#"}})");
    CHECK(j.judge(cells).accepted);
    j.rules(R"("constraints":{"border":{"tile":"."}})");
    r = j.judge(cells);
    CHECK_FALSE(r.accepted);

    auto marked = cells;
    marked[std::size_t(2 * 6 + 2)] = 2;
    j.rules(R"("constraints":{"forbidden":["@"]})");
    r = j.judge(marked);
    CHECK_FALSE(r.accepted);
    CHECK_MESSAGE(has(r.why, "forbidden"), r.why);
    CHECK(j.judge(cells).accepted);

    // 4 x 3 = 12 floor cells
    j.rules(R"("constraints":{"counts":[{"tile":".","min":13}]})");
    r = j.judge(cells);
    CHECK_FALSE(r.accepted);
    CHECK_MESSAGE((has(r.why, "only 12") && has(r.why, "at least 13")), r.why);
    j.rules(R"("constraints":{"counts":[{"tile":".","max":11}]})");
    r = j.judge(cells);
    CHECK_FALSE(r.accepted);
    CHECK_MESSAGE((has(r.why, "12 cells") && has(r.why, "at most 11")), r.why);
    j.rules(R"("constraints":{"counts":[{"tile":".","min":12,"max":12}]})");
    CHECK(j.judge(cells).accepted);
    CHECK(j.judge(cells).work > 0);
}

TEST_CASE("judge_filled_grid: place writes markers into the grid with the attempt's seed, and refuses when there is no "
          "room") {
    Judge j;
    j.rules(R"("constraints":{"place":[{"tile":"@","count":2,"where":"random","on":["."]}]})");
    auto a = j.room();
    auto r = j.judge(a, 5);
    CHECK(r.accepted);
    CHECK(std::count(a.begin(), a.end(), 2) == 2);
    CHECK(r.placeReport.size() == 1);
    auto again = j.room();
    j.judge(again, 5);
    CHECK(again == a);  // the same seed puts them in the same cells
    auto other = j.room();
    bool differs = false;
    for (std::uint64_t seed = 6; seed < 30 && !differs; ++seed) {
        other = j.room();
        j.judge(other, seed);
        differs = other != a;
    }
    CHECK(differs);

    j.rules(R"("constraints":{"place":[{"tile":"@","count":14,"where":"random","on":["."]}]})");
    auto full = j.room();
    r = j.judge(full, 5);
    CHECK_FALSE(r.accepted);
    CHECK_FALSE(r.why.empty());
}

TEST_CASE("judge_filled_grid: reachability accepts a connected grid and refuses a split one or a start in a wall") {
    Judge j;
    j.rules(R"("reachability":{"from":[1,1],"allConnected":true,"solidTiles":[0]})");
    auto cells = j.room();
    auto r = j.judge(cells);
    CHECK(r.accepted);
    CHECK(r.reachReport.is_object());

    auto split = cells;
    for (int y = 1; y < 4; ++y) split[std::size_t(y * 6 + 3)] = 0;  // a wall across the room
    r = j.judge(split);
    CHECK_FALSE(r.accepted);
    CHECK_FALSE(r.why.empty());

    j.rules(R"("reachability":{"from":[1,1],"to":[[4,3]],"solidTiles":[0]})");
    CHECK(j.judge(cells).accepted);
    CHECK_FALSE(j.judge(split).accepted);

    j.rules(R"("reachability":{"from":[0,0],"allConnected":true,"solidTiles":[0]})");
    r = j.judge(cells);
    CHECK_FALSE(r.accepted);
    CHECK_FALSE(r.why.empty());
}
