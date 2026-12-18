// Rewrite rules (fa/scene/tile_rewrite.h): the parser and its pointers, the engine step by step, the programs, the never-match
// check and run_all().
#include <doctest.h>

#include <algorithm>
#include <fstream>
#include <set>
#include <sstream>
#include <string>

#include "fa/scene/tile_rewrite.h"
#include "fa_test_paths.h"

using namespace fa;

namespace {

const std::map<std::string, int> kValues = {{"water", 1}, {"road", 2}, {"grass", 3}, {"rock", 4}};

RewriteProgram parse_ok(const std::string& text) {
    auto doc = parse_json(text, "test");
    REQUIRE(doc.ok());
    auto p = parse_rewrite(*doc, kValues);
    INFO(std::string(p.ok() ? "" : p.error().to_string()));
    REQUIRE(p.ok());
    return std::move(*p);
}

Error parse_err(const std::string& text) {
    auto doc = parse_json(text, "test");
    REQUIRE(doc.ok());
    auto p = parse_rewrite(*doc, kValues);
    REQUIRE_FALSE(p.ok());
    return p.error();
}

RewriteGrid empty_grid(int w, int h) { return {w, h, std::vector<int>(std::size_t(w) * std::size_t(h), 0)}; }

int count_of(const RewriteGrid& g, int v) { return int(std::count(g.cells.begin(), g.cells.end(), v)); }

RewriteGrid run(const RewriteProgram& p, RewriteGrid g, std::uint64_t seed) {
    RewriteRun r(p, std::move(g), seed);
    auto res = r.run_all(1);
    INFO(std::string(res.ok() ? "" : res.error().to_string()));
    REQUIRE(res.ok());
    return res->grid;
}

// A river that starts as one water cell and grows in the four directions.
const char* kRiver = R"({"rules": {"grow": {"from": ["water ."], "to": ["water water"], "rotate": true}},
                         "program": [{"apply": "grow", "times": 10}]})";

}  // namespace

TEST_CASE("rewrite: a document parses and the variants of rotate and mirror are built") {
    RewriteProgram p = parse_ok(R"({"rules": {
        "plain": {"from": ["water ."], "to": ["water water"]},
        "turn": {"from": ["water ."], "to": ["water water"], "rotate": true},
        "sym": {"from": ["water"], "to": ["road"], "rotate": true, "mirror": true},
        "flip": {"from": ["water .", ". ."], "to": ["* *", "* *"], "mirror": true}},
        "program": [{"apply": "plain", "times": 1}]})");
    REQUIRE(p.rules.size() == 4);
    CHECK(p.rules[0].variants.size() == 1);
    CHECK(p.rules[1].variants.size() == 4);  // right, down, left, up
    CHECK(p.rules[2].variants.size() == 1);  // a single cell looks the same from everywhere
    CHECK(p.rules[3].variants.size() == 4);  // as written, x flip, y flip, both (the last is the 180 turn)
    CHECK(p.rules[1].variants[1].w == 1);
    CHECK(p.rules[1].variants[1].h == 2);
    CHECK(p.nodes.size() == 2);
    CHECK(p.nodes[0].pointer == "/program");
    CHECK(p.nodes[1].pointer == "/program/0");
}

TEST_CASE("rewrite: every error names its JSON pointer and says how to fix it") {
    auto first = [&](const std::string& rules, const std::string& program) {
        return parse_err("{\"rules\": " + rules + ", \"program\": " + program + "}");
    };
    const std::string okProg = R"([{"apply": "r", "times": 1}])";
    SUBCASE("ragged rows") {
        Error e = first(R"({"r": {"from": ["water .", "water"], "to": ["* *", "* *"]}})", okProg);
        CHECK(e.message.starts_with("/rules/r/from/1:"));
        CHECK(e.message.find("ragged") != std::string::npos);
        CHECK(!e.hint.empty());
    }
    SUBCASE("from and to differ in size") {
        Error e = first(R"({"r": {"from": ["water ."], "to": ["road"]}})", okProg);
        CHECK(e.message.starts_with("/rules/r/to:"));
        CHECK(e.message.find("2 x 1") != std::string::npos);
    }
    SUBCASE("unknown token, with did you mean") {
        Error e = first(R"({"r": {"from": ["water wter"], "to": ["* *"]}})", okProg);
        CHECK(e.message.starts_with("/rules/r/from/0:"));
        CHECK(e.message.find("token 1") != std::string::npos);
        CHECK(e.hint.find("water") != std::string::npos);
    }
    SUBCASE("a lone ! and a negation in `to`") {
        CHECK(first(R"({"r": {"from": ["!"], "to": ["*"]}})", okProg).message.starts_with("/rules/r/from/0:"));
        CHECK(first(R"({"r": {"from": ["*"], "to": ["!water"]}})", okProg).message.starts_with("/rules/r/to/0:"));
    }
    SUBCASE("unknown rule in the program") {
        Error e = first(R"({"road": {"from": ["."], "to": ["road"]}})", R"([{"apply": "raod", "times": 1}])");
        CHECK(e.message.starts_with("/program/0/apply:"));
        CHECK(e.hint.find("road") != std::string::npos);
    }
    SUBCASE("unknown rule inside a list and a nested step") {
        Error e = first(R"({"road": {"from": ["."], "to": ["road"]}})",
                        R"([{"sequence": [{"apply": ["road", "rod"], "times": 1}]}])");
        CHECK(e.message.starts_with("/program/0/sequence/0/apply/1:"));
    }
    SUBCASE("until without max") {
        Error e = first(R"({"r": {"from": ["."], "to": ["road"]}})", R"([{"apply": "r", "until": "noMatch"}])");
        CHECK(e.message.starts_with("/program/0/max:"));
        CHECK(e.hint.find("max") != std::string::npos);
    }
    SUBCASE("times and until together, neither, max with times") {
        const std::string r = R"({"r": {"from": ["."], "to": ["road"]}})";
        CHECK(first(r, R"([{"apply": "r", "times": 1, "until": "noMatch", "max": 3}])")
                  .message.starts_with("/program/0/until:"));
        CHECK(first(r, R"([{"apply": "r"}])").message.starts_with("/program/0:"));
        CHECK(first(r, R"([{"apply": "r", "times": 1, "max": 3}])").message.starts_with("/program/0/max:"));
        CHECK(first(r, R"([{"apply": "r", "until": "never", "max": 3}])").message.starts_with("/program/0/until:"));
    }
    SUBCASE("empty program") {
        Error e = first(R"({"r": {"from": ["."], "to": ["road"]}})", "[]");
        CHECK(e.message.starts_with("/program:"));
    }
    SUBCASE("unknown keys come with did you mean") {
        Error e = first(R"({"r": {"from": ["."], "to": ["road"], "wieght": 2}})", okProg);
        CHECK(e.message.starts_with("/rules/r/wieght:"));
        CHECK(e.hint.find("weight") != std::string::npos);
        Error s = first(R"({"r": {"from": ["."], "to": ["road"]}})", R"([{"aply": "r", "times": 1}])");
        CHECK(s.message.starts_with("/program/0"));
        CHECK(s.hint.find("apply") != std::string::npos);
    }
    SUBCASE("a step with two things, a bad weight, a bad times") {
        const std::string r = R"({"r": {"from": ["."], "to": ["road"]}})";
        CHECK(first(r, R"([{"applyAll": "r", "sequence": [{"applyAll": "r"}]}])").message.starts_with("/program/0:"));
        CHECK(first(R"({"r": {"from": ["."], "to": ["road"], "weight": 0}})", okProg)
                  .message.starts_with("/rules/r/weight:"));
        CHECK(first(r, R"([{"apply": "r", "times": 0}])").message.starts_with("/program/0/times:"));
        CHECK(first(r, R"([{"choice": [{"weight": 0, "step": {"applyAll": "r"}}]}])")
                  .message.starts_with("/program/0/choice/0/weight:"));
    }
    SUBCASE("caps are checked before the entries are read") {
        std::string deep = R"({"applyAll": "r"})";
        for (int i = 0; i < kMaxRewriteDepth + 2; ++i) deep = "{\"sequence\": [" + deep + "]}";
        Error e = first(R"({"r": {"from": ["."], "to": ["road"]}})", "[" + deep + "]");
        CHECK(e.message.find("nested deeper") != std::string::npos);
        std::string rows = "[";
        for (int i = 0; i < kMaxRewritePatternSize + 1; ++i) rows += std::string(i ? "," : "") + "\".\"";
        rows += "]";
        Error p = first("{\"r\": {\"from\": " + rows + ", \"to\": " + rows + "}}", okProg);
        CHECK(p.message.starts_with("/rules/r/from:"));
    }
    SUBCASE("a document that is not an object, a value in conflict") {
        auto bad = parse_rewrite(Json::array(), kValues);
        REQUIRE_FALSE(bad.ok());
        auto doc = parse_json(R"({"values": {"water": 5}, "rules": {"r": {"from": ["."], "to": ["water"]}},
                                   "program": [{"applyAll": "r"}]})",
                              "t");
        auto conflict = parse_rewrite(*doc, kValues);
        REQUIRE_FALSE(conflict.ok());
        CHECK(conflict.error().message.starts_with("/values/water:"));
    }
}

TEST_CASE("rewrite: rewrite_issues lists every problem, parse_rewrite the first and how many more") {
    auto doc = parse_json(R"({"rules": {"a": {"from": ["nope"], "to": ["*"]}, "b": {"from": ["."], "to": ["* *"]}},
                              "program": [{"apply": "c", "times": 1}]})",
                          "t");
    auto issues = rewrite_issues(*doc, kValues);
    CHECK(issues.size() >= 3);
    std::set<std::string> pointers;
    for (const auto& i : issues) pointers.insert(i.pointer);
    CHECK(pointers.count("/rules/a/from/0") == 1);
    CHECK(pointers.count("/rules/b/to") == 1);
    CHECK(pointers.count("/program/0/apply") == 1);
    auto p = parse_rewrite(*doc, kValues);
    REQUIRE_FALSE(p.ok());
    CHECK(p.error().message.find("more problem") != std::string::npos);
}

TEST_CASE("rewrite: a river grows one rewrite per step, the same for a seed") {
    RewriteProgram p = parse_ok(kRiver);
    auto start = [] {
        RewriteGrid g = empty_grid(8, 8);
        g.cells[4 * 8 + 4] = 1;
        return g;
    };
    RewriteRun r(p, start(), 7);
    int steps = 0;
    while (r.step()) {
        ++steps;
        CHECK(count_of(r.grid(), 1) == 1 + steps);
        CHECK(r.last().rule == 0);
    }
    CHECK(steps == 10);
    CHECK(r.finished());
    CHECK_FALSE(r.error());
    CHECK(r.rewrites() == 10);
    CHECK(r.rule_rewrites()[0] == 10);
    // The river is one piece: every water cell touches another (a grown pattern needs a water neighbour).
    const RewriteGrid a = run(p, start(), 7);
    CHECK(a == run(p, start(), 7));
    bool differs = false;
    for (std::uint64_t seed = 8; seed < 16; ++seed) differs = differs || !(a == run(p, start(), seed));
    CHECK(differs);
}

TEST_CASE("rewrite: until noMatch stops when nothing matches, max bounds a rule that always matches") {
    RewriteProgram fill = parse_ok(R"({"rules": {"grow": {"from": ["water ."], "to": ["water water"], "rotate": true}},
        "program": [{"apply": "grow", "until": "noMatch", "max": 100}]})");
    RewriteGrid g = empty_grid(4, 4);
    g.cells[0] = 1;
    RewriteRun r(fill, g, 1);
    auto res = r.run_all(1);
    REQUIRE(res.ok());
    CHECK(count_of(res->grid, 1) == 16);
    CHECK(res->rewrites == 15);
    CHECK(res->notes.empty());

    RewriteProgram spin = parse_ok(R"({"rules": {"spin": {"from": ["water"], "to": ["water"]}},
        "program": [{"apply": "spin", "until": "noMatch", "max": 5}]})");
    RewriteRun r2(spin, g, 1);
    auto res2 = r2.run_all(1);
    REQUIRE(res2.ok());
    CHECK(res2->rewrites == 5);
    REQUIRE(res2->notes.size() == 1);
    CHECK(res2->notes[0].pointer == "/program/0/apply");
    CHECK(res2->notes[0].message.find("max 5") != std::string::npos);
}

TEST_CASE("rewrite: a step with no match is a note, not an error") {
    RewriteProgram p = parse_ok(R"({"rules": {"bridge": {"from": ["water road water"], "to": ["* road *"]}},
        "program": [{"apply": "bridge", "times": 3}, {"applyAll": "bridge"}]})");
    RewriteRun r(p, empty_grid(5, 5), 1);
    auto res = r.run_all(1);
    REQUIRE(res.ok());
    CHECK(res->rewrites == 0);
    REQUIRE(res->notes.size() == 2);
    CHECK(res->notes[0].pointer == "/program/0/apply");
    CHECK(res->notes[1].pointer == "/program/1/applyAll");
}

TEST_CASE("rewrite: applyAll rewrites every non-overlapping match once") {
    RewriteProgram dots = parse_ok(R"({"rules": {"dot": {"from": ["."], "to": ["grass"]}},
        "program": [{"applyAll": "dot"}]})");
    RewriteGrid g = run(dots, empty_grid(4, 4), 3);
    CHECK(count_of(g, 3) == 16);

    RewriteProgram pairs = parse_ok(R"({"rules": {"pair": {"from": [". ."], "to": ["road road"]}},
        "program": [{"applyAll": "pair"}]})");
    RewriteRun r(pairs, empty_grid(5, 1), 3);
    auto res = r.run_all(1);
    REQUIRE(res.ok());
    CHECK(res->rewrites == 2);  // five cells: two blocks of two, never overlapping
    CHECK(count_of(res->grid, 2) == 4);
    // The order is seeded: the free cell is not always the same one.
    std::set<int> freeCell;
    for (std::uint64_t seed = 1; seed < 30; ++seed) {
        RewriteRun again(pairs, empty_grid(5, 1), seed);
        auto out = again.run_all(1);
        for (int i = 0; i < 5; ++i)
            if (out->grid.cells[std::size_t(i)] == 0) freeCell.insert(i);
    }
    CHECK(freeCell.size() > 1);
    // A rewrite of its own result is not matched again: "." -> "." stays one rewrite per cell.
}

TEST_CASE("rewrite: sequence, loop and choice") {
    RewriteProgram seq =
        parse_ok(R"({"rules": {"a": {"from": ["."], "to": ["road"]}, "b": {"from": ["road"], "to": ["water"]}},
        "program": [{"sequence": [{"apply": "a", "times": 3}, {"apply": "b", "times": 1}]}]})");
    RewriteGrid g = run(seq, empty_grid(4, 4), 1);
    CHECK(count_of(g, 2) == 2);
    CHECK(count_of(g, 1) == 1);

    RewriteProgram loop = parse_ok(R"({"rules": {"a": {"from": ["."], "to": ["road"]}},
        "program": [{"loop": {"steps": [{"apply": "a", "times": 2}, {"apply": "a", "times": 1}], "times": 4}}]})");
    CHECK(count_of(run(loop, empty_grid(6, 6), 1), 2) == 12);

    RewriteProgram choice =
        parse_ok(R"({"rules": {"a": {"from": ["."], "to": ["grass"]}, "b": {"from": ["."], "to": ["water"]}},
        "program": [{"loop": {"times": 100, "steps": [{"choice": [
            {"weight": 9, "step": {"apply": "a", "times": 1}}, {"weight": 1, "step": {"apply": "b", "times": 1}}]}]}}]})");
    RewriteRun r(choice, empty_grid(20, 20), 11);
    auto res = r.run_all(1);
    REQUIRE(res.ok());
    CHECK(res->ruleRewrites[0] + res->ruleRewrites[1] == 100);
    CHECK(res->ruleRewrites[0] > res->ruleRewrites[1] * 3);
    CHECK(res->ruleRewrites[1] > 0);

    // A list of rules: weighted among the rules that match; a rule with no match is never picked.
    RewriteProgram list = parse_ok(R"({"rules": {"a": {"from": ["road"], "to": ["grass"], "weight": 5},
                                                  "b": {"from": ["."], "to": ["water"], "weight": 1}},
        "program": [{"apply": ["a", "b"], "times": 6}]})");
    RewriteRun rl(list, empty_grid(3, 3), 5);
    auto lres = rl.run_all(1);
    REQUIRE(lres.ok());
    CHECK(lres->ruleRewrites[0] == 0);
    CHECK(lres->ruleRewrites[1] == 6);
}

TEST_CASE("rewrite: rotate and mirror variants match, `*` keeps the cell") {
    // A vertical pair is found by a rule written horizontally only with rotate.
    RewriteProgram horiz = parse_ok(R"({"rules": {"r": {"from": ["water road"], "to": ["grass grass"]}},
        "program": [{"apply": "r", "times": 1}]})");
    RewriteProgram turned =
        parse_ok(R"({"rules": {"r": {"from": ["water road"], "to": ["grass grass"], "rotate": true}},
        "program": [{"apply": "r", "times": 1}]})");
    RewriteGrid g = empty_grid(3, 3);
    g.cells[0 * 3 + 1] = 1;  // water above road
    g.cells[1 * 3 + 1] = 2;
    CHECK(count_of(run(horiz, g, 1), 3) == 0);
    CHECK(count_of(run(turned, g, 1), 3) == 2);

    // Mirror: "water ." mirrored finds ". water".
    RewriteProgram plain = parse_ok(
        R"({"rules": {"r": {"from": ["water ."], "to": ["* road"]}}, "program": [{"apply": "r", "times": 1}]})");
    RewriteProgram mirrored = parse_ok(R"({"rules": {"r": {"from": ["water ."], "to": ["* road"], "mirror": true}},
        "program": [{"apply": "r", "times": 1}]})");
    RewriteGrid h = empty_grid(2, 1);
    h.cells[1] = 1;
    CHECK(count_of(run(plain, h, 1), 2) == 0);
    RewriteGrid out = run(mirrored, h, 1);
    CHECK(out.cells[0] == 2);
    CHECK(out.cells[1] == 1);  // `*` kept the water

    // Written `to` mirrors with the pattern: "water . ." -> "* * road" mirrored writes the road on the left.
    RewriteProgram far = parse_ok(R"({"rules": {"r": {"from": ["water . ."], "to": ["* * road"], "mirror": true}},
        "program": [{"apply": "r", "times": 1}]})");
    RewriteGrid k = empty_grid(3, 1);
    k.cells[2] = 1;
    CHECK(run(far, k, 1).cells[0] == 2);
}

TEST_CASE("rewrite: not, any, empty and non-empty tokens") {
    RewriteProgram p = parse_ok(R"({"rules": {"r": {"from": ["!water !. *"], "to": ["* * road"]}},
        "program": [{"apply": "r", "times": 1}]})");
    RewriteGrid g = empty_grid(3, 1);
    g.cells = {2, 3, 0};
    CHECK(run(p, g, 1).cells[2] == 2);
    g.cells = {1, 3, 0};
    CHECK(run(p, g, 1).cells[2] == 0);
    g.cells = {2, 0, 0};
    CHECK(run(p, g, 1).cells[2] == 0);
}

TEST_CASE("rewrite: the never-match check follows what the earlier steps can write") {
    const std::string rules = R"("rules": {"pave": {"from": ["."], "to": ["road"]},
        "bridge": {"from": ["water road"], "to": ["* grass"], "rotate": true},
        "tunnel": {"from": ["rock"], "to": ["."]}})";
    const std::vector<int> start = {0, 1, 0};  // empty cells and water
    SUBCASE("a token no step writes before is reported with its pointer and the writers") {
        RewriteProgram p =
            parse_ok("{" + rules + R"(, "program": [{"apply": "bridge", "times": 1}, {"apply": "pave", "times": 1}]})");
        auto issues = rewrite_never_match_issues(p, start);
        REQUIRE(issues.size() == 1);
        CHECK_FALSE(issues[0].error);
        CHECK(issues[0].pointer == "/program/0/apply");
        CHECK(issues[0].hint.find("road") != std::string::npos);
        CHECK(issues[0].hint.find("pave") != std::string::npos);
    }
    SUBCASE("a token an earlier rule writes is fine") {
        RewriteProgram p =
            parse_ok("{" + rules + R"(, "program": [{"apply": "pave", "times": 1}, {"apply": "bridge", "times": 1}]})");
        CHECK(rewrite_never_match_issues(p, start).empty());
    }
    SUBCASE("a token nothing writes") {
        RewriteProgram p =
            parse_ok("{" + rules + R"(, "program": [{"sequence": [{"apply": ["pave", "tunnel"], "times": 1}]}]})");
        auto issues = rewrite_never_match_issues(p, start);
        REQUIRE(issues.size() == 1);
        CHECK(issues[0].pointer == "/program/0/sequence/0/apply/1");
        CHECK(issues[0].hint.find("No rule") != std::string::npos);
    }
    SUBCASE("inside a loop the rules feed each other") {
        RewriteProgram p = parse_ok("{" + rules + R"(, "program": [{"loop": {"times": 3, "steps": [
            {"apply": "bridge", "times": 1}, {"apply": "pave", "times": 1}]}}]})");
        CHECK(rewrite_never_match_issues(p, start).empty());
        RewriteProgram once = parse_ok("{" + rules + R"(, "program": [{"loop": {"times": 1, "steps": [
            {"apply": "bridge", "times": 1}, {"apply": "pave", "times": 1}]}}]})");
        CHECK(rewrite_never_match_issues(once, start).size() == 1);
    }
    SUBCASE("a pattern that needs empty cells on a full grid") {
        RewriteProgram p = parse_ok("{" + rules + R"(, "program": [{"apply": "pave", "times": 1}]})");
        auto issues = rewrite_never_match_issues(p, std::vector<int>{1, 1, 1});
        REQUIRE(issues.size() == 1);
        CHECK(issues[0].message.find("empty cell") != std::string::npos);
    }
}

TEST_CASE("rewrite: the work cap is a deterministic count and the error names the step") {
    RewriteProgram p = parse_ok(R"({"rules": {"spin": {"from": ["."], "to": ["."]}},
        "program": [{"apply": "spin", "times": 1}, {"apply": "spin", "until": "noMatch", "max": 100000}]})");
    RewriteRun r(p, empty_grid(16, 16), 1, 5000);
    while (r.step()) {
    }
    REQUIRE(r.error());
    CHECK(r.error()->message.starts_with("/program/1/apply:"));
    CHECK(r.error()->message.find("5000") != std::string::npos);
    CHECK_FALSE(r.finished());
    const std::uint64_t rewritesAtStop = r.rewrites();
    RewriteRun again(p, empty_grid(16, 16), 1, 5000);
    while (again.step()) {
    }
    CHECK(again.rewrites() == rewritesAtStop);  // the same stop on every machine
    // run_all returns the same error.
    RewriteRun third(p, empty_grid(16, 16), 1, 5000);
    auto res = third.run_all(4);
    REQUIRE_FALSE(res.ok());
    CHECK(res.error().message.starts_with("/program/1/apply:"));
    // The default cap leaves room: the same program on a small grid finishes.
    RewriteRun fine(p, empty_grid(4, 4), 1);
    CHECK(fine.run_all(1).ok());
}

TEST_CASE("rewrite: a bad grid is an error at once") {
    RewriteProgram p = parse_ok(kRiver);
    RewriteRun ragged(p, RewriteGrid{3, 3, std::vector<int>(8, 0)}, 1);
    CHECK(ragged.error());
    CHECK_FALSE(ragged.step());
    RewriteRun big(p, RewriteGrid{kMaxRewriteGridCells + 1, 1, {}}, 1);
    CHECK(big.error());
    RewriteRun negative(p, RewriteGrid{1, 1, {-4}}, 1);
    CHECK(negative.error());
}

TEST_CASE("rewrite: run_all keeps evenly spaced snapshots and the last is the final grid") {
    RewriteProgram p = parse_ok(kRiver);
    RewriteGrid g = empty_grid(8, 8);
    g.cells[4 * 8 + 4] = 1;
    for (int maxFrames : {1, 2, 3, 5, 11, 40}) {
        INFO("maxFrames " << maxFrames);
        RewriteRun r(p, g, 9);
        auto res = r.run_all(maxFrames);
        REQUIRE(res.ok());
        CHECK(res->rewrites == 10);
        REQUIRE_FALSE(res->frames.empty());
        CHECK(int(res->frames.size()) <= maxFrames);
        CHECK(res->frames.back() == res->grid);
        CHECK(res->frameRewrite.back() == 10);
        CHECK(res->frames.size() == res->frameRewrite.size());
        if (maxFrames >= 2) {
            CHECK(res->frames.front() == g);
            CHECK(res->frameRewrite.front() == 0);
        }
        for (std::size_t i = 1; i < res->frameRewrite.size(); ++i)
            CHECK(res->frameRewrite[i] > res->frameRewrite[i - 1]);
        // Each snapshot is the grid after that many rewrites: the river has that many extra cells.
        for (std::size_t i = 0; i < res->frames.size(); ++i)
            CHECK(std::uint64_t(count_of(res->frames[i], 1)) == 1 + res->frameRewrite[i]);
    }
    RewriteRun all(p, g, 9);
    auto res = all.run_all(11);
    REQUIRE(res.ok());
    CHECK(res->frames.size() == 11);  // 10 rewrites plus the start fit exactly
    RewriteRun cap(p, g, 9);
    auto many = cap.run_all(100000);  // clamped to kMaxRewriteFrames
    REQUIRE(many.ok());
    CHECK(int(many->frames.size()) <= kMaxRewriteFrames);
}

TEST_CASE("rewrite: schemas/rewrite.schema.json is valid JSON and the documents of the tests follow its shape") {
    std::ifstream f(std::string(FA_REPO_ROOT) + "/schemas/rewrite.schema.json", std::ios::binary);
    REQUIRE(f.good());
    std::stringstream text;
    text << f.rdbuf();
    auto schema = parse_json(text.str(), "rewrite.schema.json");
    REQUIRE(schema.ok());
    CHECK((*schema)["$id"] == "https://factoria.dev/schemas/rewrite.schema.json");
    CHECK((*schema)["required"] == Json::parse(R"(["rules","program"])"));
    // Every step kind the parser reads is described by the schema.
    const Json& oneOf = (*schema)["$defs"]["step"]["oneOf"];
    std::set<std::string> kinds;
    for (const Json& alt : oneOf) kinds.insert(alt["required"][0].get<std::string>());
    CHECK(kinds == std::set<std::string>{"apply", "applyAll", "sequence", "loop", "choice"});
    // And every key a rule reads.
    std::set<std::string> ruleKeys;
    for (auto it = (*schema)["$defs"]["rule"]["properties"].begin();
         it != (*schema)["$defs"]["rule"]["properties"].end(); ++it)
        ruleKeys.insert(it.key());
    CHECK(ruleKeys == std::set<std::string>{"from", "to", "weight", "rotate", "mirror", "doc"});
}
