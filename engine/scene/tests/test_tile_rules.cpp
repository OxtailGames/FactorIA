// M102: the parsers of Tilemap.rules, tileAnimations and tileShapes (fa/scene/tile_rules.h) and the reach helper.
#include <doctest.h>

#include <cmath>
#include <limits>

#include "fa/scene/tile_rules.h"

using namespace fa;

namespace {

const TilemapIssue* find_at(const std::vector<TilemapIssue>& issues, const std::string& pointer,
                            const std::string& needle = "") {
    for (const TilemapIssue& i : issues)
        if (i.pointer == pointer && (i.message.find(needle) != std::string::npos)) return &i;
    return nullptr;
}

std::size_t error_count(const std::vector<TilemapIssue>& issues) {
    std::size_t n = 0;
    for (const TilemapIssue& i : issues) n += i.error ? 1 : 0;
    return n;
}

// A rules object with one rule; `ruleJson` is the rule's JSON.
Json rules_of(const std::string& ruleJson, const std::string& values = R"({"ground":1,"wall":2,"water":3})") {
    return Json::parse(R"({"values":)" + values + R"(,"rules":[)" + ruleJson + "]}");
}

const char* kGoodRule = R"({"name":"wall top","pattern":["* wall *","* wall *","* !wall *"],"tiles":[12,13]})";

}  // namespace

TEST_CASE("tile rules: every key of a rule is read") {
    const Json j = Json::parse(R"({
      "values": {"ground": 1, "wall": 2, "water": 3}, "seed": 7, "auto": false,
      "rules": [
        {"name": "wall top", "target": "decor", "pattern": ["* wall *", "* wall *", "* !wall *"],
         "tiles": [12, 268435469], "weights": [3, 1], "chance": 0.5, "seed": 9,
         "mirrorX": true, "mirrorY": true, "offset": [1, -1], "every": [2, 3], "everyOffset": [1, 2], "stop": false},
        {"name": "tree", "pattern": [". . . . .", ". * * * .", ". * ground * .", ". * * * .", ". . . . ."],
         "stamp": {"w": 2, "h": 3, "tiles": [1, 2, 3, 4, -1, 6]}, "anchor": [1, 2]},
        {"name": "dot", "pattern": ["!."], "tiles": [0]}
      ]})");
    auto parsed = parse_tile_rules(j);
    if (!parsed.ok()) MESSAGE(parsed.error().message);
    REQUIRE(parsed.ok());
    const TileRules& r = parsed.value();
    CHECK(r.values.at("wall") == 2);
    CHECK(r.values.size() == 3);
    CHECK(r.seed == 7);
    CHECK_FALSE(r.autoEvaluate);
    REQUIRE(r.rules.size() == 3);

    const TileRule& a = r.rules[0];
    CHECK(a.name == "wall top");
    CHECK(a.target == "decor");
    CHECK(a.size == 3);
    REQUIRE(a.pattern.size() == 9);
    CHECK(a.pattern[0].kind == PatternTokenKind::Any);
    CHECK(a.pattern[1] == PatternToken{PatternTokenKind::Is, 2});
    CHECK(a.pattern[7] == PatternToken{PatternTokenKind::IsNot, 2});
    CHECK(a.tiles == std::vector<int>{12, 268435469});
    CHECK(a.weights == std::vector<double>{3.0, 1.0});
    CHECK_FALSE(a.hasStamp);
    CHECK(a.chance == 0.5);
    CHECK(a.seed == 9);
    CHECK(a.mirrorX);
    CHECK(a.mirrorY);
    CHECK(a.offsetX == 1);
    CHECK(a.offsetY == -1);
    CHECK(a.everyX == 2);
    CHECK(a.everyY == 3);
    CHECK(a.everyOffsetX == 1);
    CHECK(a.everyOffsetY == 2);
    CHECK_FALSE(a.stop);

    const TileRule& b = r.rules[1];
    CHECK(b.size == 5);
    CHECK(b.pattern[0].kind == PatternTokenKind::Empty);
    CHECK(b.pattern[12] == PatternToken{PatternTokenKind::Is, 1});
    REQUIRE(b.hasStamp);
    CHECK(b.stamp.w == 2);
    CHECK(b.stamp.h == 3);
    CHECK(b.stamp.tiles == std::vector<int>{1, 2, 3, 4, -1, 6});
    CHECK(b.anchorX == 1);
    CHECK(b.anchorY == 2);
    CHECK(b.tiles.empty());
    // Defaults.
    CHECK(b.chance == 1.0);
    CHECK(b.stop);
    CHECK(b.everyX == 1);
    CHECK(b.target.empty());

    const TileRule& c = r.rules[2];
    CHECK(c.size == 1);
    CHECK(c.pattern[0].kind == PatternTokenKind::NotEmpty);
}

TEST_CASE("tile rules: tokens, numbers and zero") {
    auto parsed = parse_tile_rules(rules_of(R"({"name":"t","pattern":["0 !0 5","!. . *","!7 2 wall"],"tiles":[1]})"));
    REQUIRE(parsed.ok());
    const auto& p = parsed.value().rules[0].pattern;
    CHECK(p[0].kind == PatternTokenKind::Empty);
    CHECK(p[1].kind == PatternTokenKind::NotEmpty);
    CHECK(p[2] == PatternToken{PatternTokenKind::Is, 5});
    CHECK(p[3].kind == PatternTokenKind::NotEmpty);
    CHECK(p[4].kind == PatternTokenKind::Empty);
    CHECK(p[6] == PatternToken{PatternTokenKind::IsNot, 7});
    CHECK(p[8] == PatternToken{PatternTokenKind::Is, 2});
}

TEST_CASE("tile rules: empty input is no rules") {
    for (const char* text : {"null", "{}", "[]", R"({"values":{"a":1}})", R"({"rules":[]})"}) {
        auto parsed = parse_tile_rules(Json::parse(text));
        CHECK_MESSAGE(parsed.ok(), text);
        CHECK(parsed.value().empty());
    }
    CHECK(tile_rules_issues(Json::object()).empty());
    CHECK(tile_rules_issues(rules_of(kGoodRule)).empty());
}

TEST_CASE("tile rules: errors carry the JSON pointer and teach") {
    SUBCASE("the rules value is not an object") {
        auto issues = tile_rules_issues(Json(5));
        REQUIRE(issues.size() == 1);
        CHECK(issues[0].pointer == "/rules");
        CHECK(issues[0].error);
        CHECK_FALSE(issues[0].hint.empty());
        auto parsed = parse_tile_rules(Json(5));
        REQUIRE_FALSE(parsed.ok());
        CHECK(parsed.error().message.rfind("/rules:", 0) == 0);
    }
    SUBCASE("unknown keys get did-you-mean") {
        auto issues = tile_rules_issues(Json::parse(
            R"({"valeus":{}, "rules":[{"name":"a","pattern":["*"],"tiles":[1],"chanse":1,"mirrorx":true}]})"));
        const TilemapIssue* top = find_at(issues, "/rules/valeus");
        REQUIRE(top);
        CHECK(top->hint.find("values") != std::string::npos);
        const TilemapIssue* c = find_at(issues, "/rules/rules/0/chanse");
        REQUIRE(c);
        CHECK(c->hint.find("chance") != std::string::npos);
        const TilemapIssue* m = find_at(issues, "/rules/rules/0/mirrorx");
        REQUIRE(m);
        CHECK(m->hint.find("mirrorX") != std::string::npos);
    }
    SUBCASE("unknown value name in a pattern") {
        auto issues = tile_rules_issues(rules_of(R"({"name":"a","pattern":["* wal *","* * *","* * *"],"tiles":[1]})"));
        const TilemapIssue* i = find_at(issues, "/rules/rules/0/pattern/0", "wal");
        REQUIRE(i);
        CHECK(i->message.find("token 1") != std::string::npos);
        CHECK(i->hint.find("wall") != std::string::npos);
    }
    SUBCASE("a name used without values says where to name them") {
        auto issues = tile_rules_issues(rules_of(R"({"name":"a","pattern":["wall"],"tiles":[1]})", "{}"));
        const TilemapIssue* i = find_at(issues, "/rules/rules/0/pattern/0");
        REQUIRE(i);
        CHECK(i->hint.find("rules.values") != std::string::npos);
    }
    SUBCASE("a logic value above 65535") {
        CHECK(find_at(tile_rules_issues(rules_of(R"({"name":"a","pattern":["70000"],"tiles":[1]})")),
                      "/rules/rules/0/pattern/0", "65535"));
        CHECK(find_at(tile_rules_issues(rules_of(R"({"name":"a","pattern":["!"],"tiles":[1]})")),
                      "/rules/rules/0/pattern/0"));
    }
    SUBCASE("pattern shape") {
        auto bad = [&](const char* pattern, const char* pointer) {
            auto issues =
                tile_rules_issues(rules_of(std::string(R"({"name":"a","tiles":[1],"pattern":)") + pattern + "}"));
            CHECK_MESSAGE(find_at(issues, pointer), pattern);
        };
        bad(R"(["* *","* *"])", "/rules/rules/0/pattern");                          // 2 rows: even
        bad(R"([])", "/rules/rules/0/pattern");                                     // none
        bad(R"(["*","*","*","*","*","*","*","*","*"])", "/rules/rules/0/pattern");  // 9 rows
        bad(R"("* * *")", "/rules/rules/0/pattern");                                // not an array
        bad(R"(["* * *","* *","* * *"])", "/rules/rules/0/pattern/1");              // row of 2 tokens
        bad(R"(["* * *",5,"* * *"])", "/rules/rules/0/pattern/1");                  // not a string
    }
    SUBCASE("name") {
        CHECK(find_at(tile_rules_issues(rules_of(R"({"pattern":["*"],"tiles":[1]})")), "/rules/rules/0/name"));
        CHECK(
            find_at(tile_rules_issues(rules_of(R"({"name":"","pattern":["*"],"tiles":[1]})")), "/rules/rules/0/name"));
        const std::string two = R"({"name":"a","pattern":["*"],"tiles":[1]})";
        auto issues = tile_rules_issues(rules_of(two + "," + two));
        const TilemapIssue* dup = find_at(issues, "/rules/rules/1/name", "two rules");
        REQUIRE(dup);
        CHECK(dup->hint.find("unique") != std::string::npos);
    }
    SUBCASE("tiles and stamp") {
        CHECK(find_at(tile_rules_issues(rules_of(R"({"name":"a","pattern":["*"]})")), "/rules/rules/0",
                      "writes nothing"));
        CHECK(find_at(tile_rules_issues(
                          rules_of(R"({"name":"a","pattern":["*"],"tiles":[1],"stamp":{"w":1,"h":1,"tiles":[1]}})")),
                      "/rules/rules/0/stamp", "both"));
        CHECK(
            find_at(tile_rules_issues(rules_of(R"({"name":"a","pattern":["*"],"tiles":[]})")), "/rules/rules/0/tiles"));
        CHECK(find_at(tile_rules_issues(rules_of(R"({"name":"a","pattern":["*"],"tiles":[1,-1]})")),
                      "/rules/rules/0/tiles/1"));
        CHECK(find_at(tile_rules_issues(rules_of(R"({"name":"a","pattern":["*"],"tiles":[1.5]})")),
                      "/rules/rules/0/tiles/0"));
        CHECK(find_at(tile_rules_issues(rules_of(R"({"name":"a","pattern":["*"],"tiles":["x"]})")),
                      "/rules/rules/0/tiles/0"));
        // stamp: size, count, values, unknown key
        CHECK(find_at(
            tile_rules_issues(rules_of(R"({"name":"a","pattern":["*"],"stamp":{"w":2,"h":2,"tiles":[1,2,3]}})")),
            "/rules/rules/0/stamp/tiles", "3 entries"));
        CHECK(find_at(tile_rules_issues(rules_of(R"({"name":"a","pattern":["*"],"stamp":{"w":0,"h":2,"tiles":[]}})")),
                      "/rules/rules/0/stamp/w"));
        CHECK(find_at(tile_rules_issues(rules_of(R"({"name":"a","pattern":["*"],"stamp":{"w":65,"h":1,"tiles":[]}})")),
                      "/rules/rules/0/stamp/w"));
        CHECK(find_at(tile_rules_issues(rules_of(R"({"name":"a","pattern":["*"],"stamp":{"w":1,"h":1,"tiles":[-2]}})")),
                      "/rules/rules/0/stamp/tiles/0"));
        CHECK(find_at(
            tile_rules_issues(rules_of(R"({"name":"a","pattern":["*"],"stamp":{"w":1,"h":1,"tiles":[1],"hight":2}})")),
            "/rules/rules/0/stamp/hight"));
        CHECK(
            find_at(tile_rules_issues(rules_of(R"({"name":"a","pattern":["*"],"stamp":5})")), "/rules/rules/0/stamp"));
        // anchor outside the stamp
        CHECK(find_at(tile_rules_issues(rules_of(
                          R"({"name":"a","pattern":["*"],"stamp":{"w":2,"h":1,"tiles":[1,2]},"anchor":[2,0]})")),
                      "/rules/rules/0/anchor", "outside"));
        // a null stamp next to tiles is fine
        CHECK(tile_rules_issues(rules_of(R"({"name":"a","pattern":["*"],"tiles":[1],"stamp":null})")).empty());
    }
    SUBCASE("weights") {
        CHECK(find_at(tile_rules_issues(rules_of(R"({"name":"a","pattern":["*"],"tiles":[1,2],"weights":[1]})")),
                      "/rules/rules/0/weights", "entries"));
        CHECK(find_at(tile_rules_issues(rules_of(R"({"name":"a","pattern":["*"],"tiles":[1,2],"weights":[0,0]})")),
                      "/rules/rules/0/weights", "0"));
        CHECK(find_at(tile_rules_issues(rules_of(R"({"name":"a","pattern":["*"],"tiles":[1,2],"weights":[-1,2]})")),
                      "/rules/rules/0/weights/0"));
        CHECK(find_at(tile_rules_issues(rules_of(R"({"name":"a","pattern":["*"],"tiles":[1],"weights":"x"})")),
                      "/rules/rules/0/weights"));
        CHECK(find_at(tile_rules_issues(
                          rules_of(R"({"name":"a","pattern":["*"],"stamp":{"w":1,"h":1,"tiles":[1]},"weights":[1]})")),
                      "/rules/rules/0/weights", "stamp"));
    }
    SUBCASE("numbers of a rule") {
        auto bad = [&](const char* extra, const char* pointer) {
            auto issues =
                tile_rules_issues(rules_of(std::string(R"({"name":"a","pattern":["*"],"tiles":[1],)") + extra + "}"));
            CHECK_MESSAGE(find_at(issues, pointer), extra);
        };
        bad(R"("chance":1.5)", "/rules/rules/0/chance");
        bad(R"("chance":-0.1)", "/rules/rules/0/chance");
        bad(R"("chance":"half")", "/rules/rules/0/chance");
        bad(R"("seed":1.5)", "/rules/rules/0/seed");
        bad(R"("seed":"x")", "/rules/rules/0/seed");
        bad(R"("mirrorX":1)", "/rules/rules/0/mirrorX");
        bad(R"("stop":"yes")", "/rules/rules/0/stop");
        bad(R"("offset":[1])", "/rules/rules/0/offset");
        bad(R"("offset":[1,999])", "/rules/rules/0/offset");
        bad(R"("offset":[1.5,0])", "/rules/rules/0/offset");
        bad(R"("every":[0,1])", "/rules/rules/0/every");
        bad(R"("every":[1,70000])", "/rules/rules/0/every");
        bad(R"("everyOffset":[0,"a"])", "/rules/rules/0/everyOffset");
        bad(R"("target":5)", "/rules/rules/0/target");
        bad(R"("anchor":"x")", "/rules/rules/0/anchor");
    }
    SUBCASE("anchor without a stamp is a warning") {
        auto issues = tile_rules_issues(rules_of(R"({"name":"a","pattern":["*"],"tiles":[1],"anchor":[1,0]})"));
        const TilemapIssue* w = find_at(issues, "/rules/rules/0/anchor");
        REQUIRE(w);
        CHECK_FALSE(w->error);
        CHECK(parse_tile_rules(rules_of(R"({"name":"a","pattern":["*"],"tiles":[1],"anchor":[1,0]})")).ok());
    }
    SUBCASE("values") {
        CHECK(find_at(tile_rules_issues(Json::parse(R"({"values":{"a b":1}})")), "/rules/values/a b"));
        CHECK(find_at(tile_rules_issues(Json::parse(R"({"values":{"!a":1}})")), "/rules/values/!a"));
        CHECK(find_at(tile_rules_issues(Json::parse(R"({"values":{"12":1}})")), "/rules/values/12"));
        CHECK(find_at(tile_rules_issues(Json::parse(R"({"values":{"a":0}})")), "/rules/values/a", "1 to 65535"));
        CHECK(find_at(tile_rules_issues(Json::parse(R"({"values":{"a":65536}})")), "/rules/values/a"));
        CHECK(find_at(tile_rules_issues(Json::parse(R"({"values":{"a":"x"}})")), "/rules/values/a"));
        CHECK(find_at(tile_rules_issues(Json::parse(R"({"values":[1]})")), "/rules/values"));
        CHECK(find_at(tile_rules_issues(Json::parse(R"({"seed":"x"})")), "/rules/seed"));
        CHECK(find_at(tile_rules_issues(Json::parse(R"({"auto":1})")), "/rules/auto"));
        CHECK(find_at(tile_rules_issues(Json::parse(R"({"rules":{}})")), "/rules/rules"));
        CHECK(find_at(tile_rules_issues(Json::parse(R"({"rules":[5]})")), "/rules/rules/0"));
        // a pointer escapes "/" in a key
        CHECK(find_at(tile_rules_issues(Json::parse(R"({"values":{"a/b":0}})")), "/rules/values/a~1b"));
    }
    SUBCASE("parse_tile_rules reports the first problem and counts the rest") {
        auto parsed = parse_tile_rules(rules_of(R"({"pattern":["*"],"tiles":[1],"chance":9,"stop":3})"));
        REQUIRE_FALSE(parsed.ok());
        CHECK(parsed.error().message.rfind("/rules/rules/0/", 0) == 0);
        CHECK(parsed.error().message.find("more problem") != std::string::npos);
    }
}

TEST_CASE("tile rules: hostile input stays bounded") {
    SUBCASE("a million rules is refused without reading them") {
        Json list = Json::array();
        for (int i = 0; i < 1000000; ++i) list.push_back(Json(i));  // not even objects
        Json j = Json::object();
        j["rules"] = std::move(list);
        const auto issues = tile_rules_issues(j);
        REQUIRE(issues.size() == 1);
        CHECK(issues[0].pointer == "/rules/rules");
        CHECK(issues[0].message.find("1000000") != std::string::npos);
    }
    SUBCASE("a few hundred rules are fine") {
        Json list = Json::array();
        for (int i = 0; i < 400; ++i)
            list.push_back(Json::parse(R"({"name":"r)" + std::to_string(i) + R"(","pattern":["*"],"tiles":[1]})"));
        Json j = Json::object();
        j["rules"] = std::move(list);
        auto parsed = parse_tile_rules(j);
        REQUIRE(parsed.ok());
        CHECK(parsed.value().rules.size() == 400);
    }
    SUBCASE("the number of issues is capped and the rest counted") {
        Json list = Json::array();
        for (int i = 0; i < 400; ++i) list.push_back(Json(i));
        Json j = Json::object();
        j["rules"] = std::move(list);
        const auto issues = tile_rules_issues(j);
        CHECK(issues.size() == std::size_t(kMaxTileRulesIssues) + 1);
        CHECK(issues.back().message.find("more problems") != std::string::npos);
        auto parsed = parse_tile_rules(j);
        REQUIRE_FALSE(parsed.ok());
        CHECK(parsed.error().message.find("399 more problems") != std::string::npos);
    }
    SUBCASE("huge N and long rows") {
        std::string rows = "[";
        for (int i = 0; i < 99; ++i) rows += (i ? ",\"*\"" : "\"*\"");
        rows += "]";
        CHECK(find_at(tile_rules_issues(rules_of(R"({"name":"a","tiles":[1],"pattern":)" + rows + "}")),
                      "/rules/rules/0/pattern", "99 rows"));
        Json j = rules_of(kGoodRule);
        j["rules"][0]["pattern"][1] = std::string(100000, 'x');
        CHECK(find_at(tile_rules_issues(j), "/rules/rules/0/pattern/1", "100000"));
        // one row with a million tokens is refused before it is split
        j["rules"][0]["pattern"][1] = [] {
            std::string s;
            for (int i = 0; i < 200000; ++i) s += "* ";
            return s;
        }();
        CHECK(find_at(tile_rules_issues(j), "/rules/rules/0/pattern/1"));
    }
    SUBCASE("tiles and stamp sizes") {
        Json tiles = Json::array();
        for (int i = 0; i < 100000; ++i) tiles.push_back(1);
        Json j = rules_of(kGoodRule);
        j["rules"][0]["tiles"] = tiles;
        CHECK(find_at(tile_rules_issues(j), "/rules/rules/0/tiles", "100000"));
        j = rules_of(kGoodRule);
        j["rules"][0].erase("tiles");
        j["rules"][0]["stamp"] = Json::object({{"w", 1000000}, {"h", 1000000}, {"tiles", tiles}});
        CHECK(find_at(tile_rules_issues(j), "/rules/rules/0/stamp/w"));
        CHECK(find_at(tile_rules_issues(j), "/rules/rules/0/stamp/h"));
    }
    SUBCASE("NaN, infinity and negative sizes") {
        Json j = rules_of(kGoodRule);
        j["rules"][0]["chance"] = std::numeric_limits<double>::quiet_NaN();
        CHECK(find_at(tile_rules_issues(j), "/rules/rules/0/chance"));
        j["rules"][0]["chance"] = std::numeric_limits<double>::infinity();
        CHECK(find_at(tile_rules_issues(j), "/rules/rules/0/chance"));
        j = rules_of(kGoodRule);
        j["rules"][0]["weights"] = Json::array({std::numeric_limits<double>::quiet_NaN(), 1.0});
        CHECK(find_at(tile_rules_issues(j), "/rules/rules/0/weights/0"));
        j = rules_of(kGoodRule);
        j["rules"][0]["offset"] = Json::array({-1000000, 0});
        CHECK(find_at(tile_rules_issues(j), "/rules/rules/0/offset"));
        j["rules"][0]["offset"] = Json::array({std::numeric_limits<double>::infinity(), 0});
        CHECK(find_at(tile_rules_issues(j), "/rules/rules/0/offset"));
        j = rules_of(kGoodRule);
        j["rules"][0]["seed"] = 1.0e30;
        CHECK(find_at(tile_rules_issues(j), "/rules/rules/0/seed"));
        j["rules"][0]["seed"] = std::numeric_limits<std::uint64_t>::max();
        CHECK(find_at(tile_rules_issues(j), "/rules/rules/0/seed"));
        j["rules"][0]["seed"] = std::numeric_limits<std::int64_t>::min();
        CHECK_FALSE(find_at(tile_rules_issues(j), "/rules/rules/0/seed"));
        j = rules_of(kGoodRule);
        j["rules"][0]["every"] = Json::array({-3, 1});
        CHECK(find_at(tile_rules_issues(j), "/rules/rules/0/every"));
    }
    SUBCASE("deeply nested JSON in every place") {
        Json deep = Json::array();
        for (int i = 0; i < 2000; ++i) deep = Json::array({deep});
        const std::vector<const char*> keys = {"name",   "target", "pattern", "tiles",  "weights", "stamp",
                                               "anchor", "chance", "seed",    "offset", "every",   "stop"};
        for (const char* key : keys) {
            Json j = rules_of(kGoodRule);
            j["rules"][0][key] = deep;
            const auto issues = tile_rules_issues(j);  // must not crash or recurse
            CHECK_MESSAGE(error_count(issues) > 0, key);
            for (const TilemapIssue& i : issues) CHECK(i.message.size() < 400);
        }
        Json j = Json::object();
        j["values"] = deep;
        CHECK(find_at(tile_rules_issues(j), "/rules/values"));
        j = Json::object();
        j["rules"] = Json::array({deep});
        CHECK(find_at(tile_rules_issues(j), "/rules/rules/0"));
    }
    SUBCASE("the output order is the same every time") {
        const Json j = rules_of(R"({"pattern":["* wal *"],"tiles":[1],"chance":9,"stop":3,"zzz":1,"aaa":2})");
        const auto a = tile_rules_issues(j);
        const auto b = tile_rules_issues(j);
        REQUIRE(a.size() == b.size());
        for (std::size_t i = 0; i < a.size(); ++i) CHECK(a[i].pointer == b[i].pointer);
    }
}

TEST_CASE("tile rules: reach of a rule set") {
    CHECK(tile_rules_reach(TileRules{}).total() == 0);
    auto parsed = parse_tile_rules(Json::parse(R"({"rules":[
        {"name":"a","pattern":["* * *","* * *","* * *"],"tiles":[1]},
        {"name":"b","pattern":["*"],"tiles":[1],"offset":[-4,2]},
        {"name":"c","pattern":["*"],"stamp":{"w":3,"h":2,"tiles":[1,1,1,1,1,1]},"anchor":[1,1],"mirrorX":true,"every":[4,4]}]})"));
    REQUIRE(parsed.ok());
    const TileRulesReach reach = tile_rules_reach(parsed.value());
    CHECK(reach.window == 1);
    CHECK(reach.offset == 4);
    CHECK(reach.stamp == 1);  // anchor (1,1) of 3 x 2: 1 left, 1 right, 1 up, 0 down
    CHECK(reach.total() == 6);
    CHECK(reach.source_margin() == 5);

    auto seven = parse_tile_rules(Json::parse(
        R"({"rules":[{"name":"a","pattern":["* * * * * * *","* * * * * * *","* * * * * * *","* * * * * * *","* * * * * * *","* * * * * * *","* * * * * * *"],"tiles":[1]}]})"));
    REQUIRE(seven.ok());
    CHECK(tile_rules_reach(seven.value()).window == 3);
    auto corner = parse_tile_rules(Json::parse(
        R"({"rules":[{"name":"a","pattern":["*"],"stamp":{"w":4,"h":1,"tiles":[1,1,1,1]},"anchor":[0,0]}]})"));
    REQUIRE(corner.ok());
    CHECK(tile_rules_reach(corner.value()).stamp == 3);
}

TEST_CASE("tile rules: the region around an edit is clipped to the map") {
    TileRegion r = tile_rules_region(2, 5, 5, 20, 10);
    CHECK(r.col0 == 3);
    CHECK(r.col1 == 7);
    CHECK(r.row0 == 3);
    CHECK(r.row1 == 7);
    r = tile_rules_region(3, 0, 9, 4, 10);
    CHECK(r.col0 == 0);
    CHECK(r.col1 == 3);
    CHECK(r.row0 == 6);
    CHECK(r.row1 == 9);
    CHECK(tile_rules_region(2, 4, 0, 4, 10).empty());  // outside
    CHECK(tile_rules_region(2, -1, 0, 4, 10).empty());
    CHECK(tile_rules_region(2, 0, 0, 0, 10).empty());
    CHECK_FALSE(tile_rules_region(-5, 1, 1, 4, 4).empty());  // a negative margin is 0: the cell itself
    CHECK(tile_rules_region(-5, 1, 1, 4, 4).col0 == 1);
    r = tile_rules_region(2147483647, 5, 5, 2147483647, 2147483647);  // no overflow
    CHECK(r.col0 == 0);
    CHECK(r.col1 == 2147483646);
}

TEST_CASE("tile animations: parse and errors") {
    auto parsed = parse_tile_animations(Json::parse(R"([
        {"tile": 5, "frames": [{"tile": 5, "ms": 100}, {"tile": 6, "ms": 150.5}]},
        {"tile": 9, "frames": [{"tile": 9, "ms": 1}]}])"));
    REQUIRE(parsed.ok());
    REQUIRE(parsed.value().size() == 2);
    CHECK(parsed.value()[0].tile == 5);
    REQUIRE(parsed.value()[0].frames.size() == 2);
    CHECK(parsed.value()[0].frames[1].tile == 6);
    CHECK(parsed.value()[0].frames[1].ms == 150.5);
    CHECK(parsed.value()[0].totalMs == 250.5);
    CHECK(parse_tile_animations(Json::array()).value().empty());
    CHECK(parse_tile_animations(Json()).value().empty());

    auto bad = [&](const char* text, const char* pointer, const char* needle = "") {
        const auto issues = tile_animations_issues(Json::parse(text));
        CHECK_MESSAGE(find_at(issues, pointer, needle), text);
    };
    bad(R"({"tile":1})", "/tileAnimations");
    bad(R"([5])", "/tileAnimations/0");
    bad(R"([{"frames":[{"tile":1,"ms":1}]}])", "/tileAnimations/0/tile");
    bad(R"([{"tile":-1,"frames":[{"tile":1,"ms":1}]}])", "/tileAnimations/0/tile");
    bad(R"([{"tile":268435456,"frames":[{"tile":1,"ms":1}]}])",
        "/tileAnimations/0/tile");  // flip bits are not an index
    bad(R"([{"tile":1}])", "/tileAnimations/0/frames");
    bad(R"([{"tile":1,"frames":[]}])", "/tileAnimations/0/frames");
    bad(R"([{"tile":1,"frames":{}}])", "/tileAnimations/0/frames");
    bad(R"([{"tile":1,"frames":[3]}])", "/tileAnimations/0/frames/0");
    bad(R"([{"tile":1,"frames":[{"ms":1}]}])", "/tileAnimations/0/frames/0/tile");
    bad(R"([{"tile":1,"frames":[{"tile":1}]}])", "/tileAnimations/0/frames/0/ms");
    bad(R"([{"tile":1,"frames":[{"tile":1,"ms":0}]}])", "/tileAnimations/0/frames/0/ms");
    bad(R"([{"tile":1,"frames":[{"tile":1,"ms":-5}]}])", "/tileAnimations/0/frames/0/ms");
    bad(R"([{"tile":1,"frames":[{"tile":1,"ms":"a"}]}])", "/tileAnimations/0/frames/0/ms");
    bad(R"([{"tile":1,"frames":[{"tile":1,"ms":99999999999}]}])", "/tileAnimations/0/frames/0/ms");
    bad(R"([{"tile":1,"frames":[{"tile":1,"ms":1}]},{"tile":1,"frames":[{"tile":2,"ms":1}]}])",
        "/tileAnimations/1/tile", "two animations");
    bad(R"([{"tile":1,"frames":[{"tile":1,"ms":1}],"frmes":1}])", "/tileAnimations/0/frmes");
    bad(R"([{"tile":1,"frames":[{"tile":1,"mss":1,"ms":1}]}])", "/tileAnimations/0/frames/0/mss");
    const auto unknown = tile_animations_issues(Json::parse(R"([{"tile":1,"frames":[{"tile":1,"ms":1}],"frmes":1}])"));
    REQUIRE(find_at(unknown, "/tileAnimations/0/frmes"));
    CHECK(find_at(unknown, "/tileAnimations/0/frmes")->hint.find("frames") != std::string::npos);

    auto first = parse_tile_animations(Json::parse(R"([{"tile":1}])"));
    REQUIRE_FALSE(first.ok());
    CHECK(first.error().message.rfind("/tileAnimations/0/frames:", 0) == 0);

    // the renderer's reader keeps the good entries and skips the others
    const auto lenient = parse_tile_animations_lenient(Json::parse(
        R"([{"tile":1,"frames":[{"tile":2,"ms":50}]},{"tile":3,"frames":[]},"x",{"tile":4,"frames":[{"tile":5,"ms":10}]}])"));
    REQUIRE(lenient.size() == 2);
    CHECK(lenient[0].tile == 1);
    CHECK(lenient[1].tile == 4);
    CHECK(parse_tile_animations_lenient(Json(5)).empty());

    // hostile: too many frames, too many entries, deep values
    Json frames = Json::array();
    for (int i = 0; i < 5000; ++i) frames.push_back(Json::parse(R"({"tile":1,"ms":1})"));
    Json many = Json::array({Json::object({{"tile", 1}, {"frames", frames}})});
    CHECK(find_at(tile_animations_issues(many), "/tileAnimations/0/frames"));
    Json entries = Json::array();
    for (int i = 0; i < 70000; ++i) entries.push_back(i);
    const auto capped = tile_animations_issues(entries);
    REQUIRE(capped.size() == 1);
    CHECK(capped[0].pointer == "/tileAnimations");
    Json deep = Json::array();
    for (int i = 0; i < 2000; ++i) deep = Json::array({deep});
    CHECK_FALSE(tile_animations_issues(Json::array({Json::object({{"tile", deep}, {"frames", deep}})})).empty());
}

TEST_CASE("tile shapes: parse and errors") {
    auto parsed = parse_tile_shapes(Json::parse(R"([
        {"tile": 7, "shapes": [{"rect": [0, 8, 16, 8]}, {"polygon": [[0, 0], [16, 0], [0, 16]]}]},
        {"tile": 8, "shapes": [{"rect": [1.5, 2, 3, 4]}]}])"),
                                    {16, 16});
    REQUIRE(parsed.ok());
    REQUIRE(parsed.value().size() == 2);
    const TileShape& a = parsed.value()[0];
    CHECK(a.tile == 7);
    REQUIRE(a.shapes.size() == 2);
    CHECK_FALSE(a.shapes[0].polygon);
    CHECK(a.shapes[0].x == 0);
    CHECK(a.shapes[0].y == 8);
    CHECK(a.shapes[0].w == 16);
    CHECK(a.shapes[0].h == 8);
    CHECK(a.shapes[1].polygon);
    REQUIRE(a.shapes[1].points.size() == 3);
    CHECK(a.shapes[1].points[2].y == 16);
    CHECK(parsed.value()[1].shapes[0].x == 1.5f);
    CHECK(tile_shapes_issues(Json::array()).empty());
    CHECK(parse_tile_shapes(Json()).value().empty());

    auto bad = [&](const char* text, const char* pointer, const char* needle = "") {
        const auto issues = tile_shapes_issues(Json::parse(text));
        CHECK_MESSAGE(find_at(issues, pointer, needle), text);
    };
    bad(R"({})", "/tileShapes");
    bad(R"([1])", "/tileShapes/0");
    bad(R"([{"shapes":[{"rect":[0,0,1,1]}]}])", "/tileShapes/0/tile");
    bad(R"([{"tile":-2,"shapes":[{"rect":[0,0,1,1]}]}])", "/tileShapes/0/tile");
    bad(R"([{"tile":1}])", "/tileShapes/0/shapes");
    bad(R"([{"tile":1,"shapes":[]}])", "/tileShapes/0/shapes");
    bad(R"([{"tile":1,"shapes":[4]}])", "/tileShapes/0/shapes/0");
    bad(R"([{"tile":1,"shapes":[{}]}])", "/tileShapes/0/shapes/0", "needs");
    bad(R"([{"tile":1,"shapes":[{"rect":[0,0,1,1],"polygon":[[0,0],[1,0],[0,1]]}]}])", "/tileShapes/0/shapes/0",
        "both");
    bad(R"([{"tile":1,"shapes":[{"rect":[0,0,1]}]}])", "/tileShapes/0/shapes/0/rect");
    bad(R"([{"tile":1,"shapes":[{"rect":[0,0,0,1]}]}])", "/tileShapes/0/shapes/0/rect");
    bad(R"([{"tile":1,"shapes":[{"rect":[0,0,1,-1]}]}])", "/tileShapes/0/shapes/0/rect");
    bad(R"([{"tile":1,"shapes":[{"rect":[0,0,"a",1]}]}])", "/tileShapes/0/shapes/0/rect");
    bad(R"([{"tile":1,"shapes":[{"rect":[0,0,1e30,1]}]}])", "/tileShapes/0/shapes/0/rect");
    bad(R"([{"tile":1,"shapes":[{"polygon":[[0,0],[1,0]]}]}])", "/tileShapes/0/shapes/0/polygon");
    bad(R"([{"tile":1,"shapes":[{"polygon":[[0,0],[1,0],[0]]}]}])", "/tileShapes/0/shapes/0/polygon/2");
    bad(R"([{"tile":1,"shapes":[{"polygon":[[0,0],[1,0],["a",1]]}]}])", "/tileShapes/0/shapes/0/polygon/2");
    bad(R"([{"tile":1,"shapes":[{"rect":[0,0,1,1]}]},{"tile":1,"shapes":[{"rect":[0,0,1,1]}]}])", "/tileShapes/1/tile",
        "two entries");
    const auto unknown = tile_shapes_issues(Json::parse(R"([{"tile":1,"shapes":[{"rec":[0,0,1,1]}]}])"));
    const TilemapIssue* u = find_at(unknown, "/tileShapes/0/shapes/0/rec");
    REQUIRE(u);
    CHECK(u->hint.find("rect") != std::string::npos);

    // a shape outside the tile is a warning, and only when the tile size is given
    const char* outside = R"([{"tile":1,"shapes":[{"rect":[8,8,16,16]}]}])";
    CHECK(tile_shapes_issues(Json::parse(outside)).empty());
    const auto warned = tile_shapes_issues(Json::parse(outside), {16, 16});
    REQUIRE(warned.size() == 1);
    CHECK_FALSE(warned[0].error);
    CHECK(warned[0].pointer == "/tileShapes/0/shapes/0");
    CHECK(parse_tile_shapes(Json::parse(outside), {16, 16}).ok());

    // hostile
    Json points = Json::array();
    for (int i = 0; i < 10000; ++i) points.push_back(Json::array({i, i}));
    CHECK(find_at(tile_shapes_issues(Json::array(
                      {Json::object({{"tile", 1}, {"shapes", Json::array({Json::object({{"polygon", points}})})}})})),
                  "/tileShapes/0/shapes/0/polygon"));
    Json shapes = Json::array();
    for (int i = 0; i < 1000; ++i) shapes.push_back(Json::parse(R"({"rect":[0,0,1,1]})"));
    CHECK(find_at(tile_shapes_issues(Json::array({Json::object({{"tile", 1}, {"shapes", shapes}})})),
                  "/tileShapes/0/shapes"));
    Json deep = Json::array();
    for (int i = 0; i < 2000; ++i) deep = Json::array({deep});
    CHECK_FALSE(tile_shapes_issues(Json::array({Json::object(
                                       {{"tile", 1}, {"shapes", Json::array({Json::object({{"rect", deep}})})}})}))
                    .empty());
    Json big = Json::array();
    for (int i = 0; i < 70000; ++i) big.push_back(i);
    CHECK(tile_shapes_issues(big).size() == 1);
}

TEST_CASE("tile rules: polish (an error is never hidden by warnings, a rect that is 0 as a float, a frame budget)") {
    SUBCASE("25 warnings before the first error do not hide it") {
        Json list = Json::array();
        for (int i = 0; i < 25; ++i)
            list.push_back(
                Json::parse(R"({"tile": )" + std::to_string(i) + R"(, "shapes": [{"rect": [100, 0, 4, 4]}]})"));
        list.push_back(Json::parse(R"({"shapes": [{"rect": [0, 0, 4, 4]}]})"));  // no "tile"
        const std::vector<TilemapIssue> issues = tile_shapes_issues(list, Vec2{16, 16});
        CHECK(error_count(issues) >= 1);
        CHECK(find_at(issues, "/tileShapes/25/tile", "needs a"));
        auto parsed = parse_tile_shapes(list, Vec2{16, 16});
        REQUIRE_FALSE(parsed.ok());
        CHECK(parsed.error().message.find("/tileShapes/25/tile") != std::string::npos);
    }
    SUBCASE("a rect of 1e-50 is above 0 as a double but 0 as a float: refused") {
        const Json j = Json::parse(R"([{"tile": 1, "shapes": [{"rect": [0, 0, 1e-50, 4]}]}])");
        auto parsed = parse_tile_shapes(j, Vec2{16, 16});
        REQUIRE_FALSE(parsed.ok());
        CHECK(parsed.error().message.find("/tileShapes/0/shapes/0/rect") != std::string::npos);
    }
    SUBCASE("the frames of all the animations together are capped, with a pointer") {
        const int perEntry = kMaxAnimationFrames;
        const int entries = kMaxTileAnimationFramesTotal / perEntry + 3;  // over the budget
        Json frames = Json::array();
        for (int f = 0; f < perEntry; ++f) frames.push_back(Json::parse(R"({"tile": 1, "ms": 100})"));
        Json list = Json::array();
        for (int i = 0; i < entries; ++i) list.push_back(Json::object({{"tile", i}, {"frames", frames}}));
        const auto issues = tile_animations_issues(list);
        const std::string at = "/tileAnimations/" + std::to_string(kMaxTileAnimationFramesTotal / perEntry) + "/frames";
        CHECK(find_at(issues, at, "frames in all"));
        CHECK_FALSE(parse_tile_animations(list).ok());
        // the lenient parser keeps the animations inside the budget and skips the rest
        CHECK(parse_tile_animations_lenient(list).size() == std::size_t(kMaxTileAnimationFramesTotal / perEntry));
    }
}
