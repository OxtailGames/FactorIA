// tilemap.rewrite: the command (rules inline or from a file, a grid of ASCII rows or a Tilemap's logic layer, `into`, `frames`,
// `maxWork`) and the script function of the same name with the game's random generator.
#include <doctest.h>

#include <algorithm>
#include <filesystem>
#include <fstream>

#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/scene/tilemap.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1", "name": "Rewrite Test", "id": "com.example.rewrite",
  "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" }
})";

const char* kScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "cam", "components": { "Camera": {} } },
    { "id": "map", "components": { "Tilemap": { "tileSize": [16, 16], "width": 6, "height": 4,
        "tiles": [0,0,0,0,0,0, 0,0,0,0,0,0, 0,0,0,0,0,0, 0,0,0,0,0,0],
        "rules": { "values": { "water": 1, "rock": 2 } } } } },
    { "id": "small", "components": { "Tilemap": { "tileSize": [16, 16], "width": 2, "height": 2, "tiles": [0,0,0,0] } } }
  ]
})";

// A river that grows from a water cell in the four directions.
const char* kRiver =
    R"({"values": {"water": 1}, "rules": {"grow": {"from": ["water ."], "to": ["water water"], "rotate": true}},
  "program": [{"apply": "grow", "times": 8}]})";

struct Session {
    stdfs::path dir;
    Engine engine;
    Session() {
        dir = fs::make_temp_dir("fa_rewrite_cmd_test").value();
        write("factoria.json", kProject);
        write("scenes/main.scene.json", kScene);
        write("rules/river.rewrite.json", kRiver);
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        std::string err;
        REQUIRE_MESSAGE(engine.init(c, nullptr, &err), err);
        engine.step(1);
    }
    ~Session() {
        engine.shutdown();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void write(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    CommandResult call(const Json& args) { return engine.commands().call("tilemap.rewrite", args); }
    Json eval(const std::string& code) {
        CommandResult r = engine.commands().call("script.eval", Json::object({{"code", code}}));
        INFO(code << " -> " << r.error.dump());
        REQUIRE(r.ok);
        return r.result["value"];
    }
};

std::string error_text(const CommandResult& r) {
    if (r.ok) return std::string();
    return r.error.value("code", std::string()) + ": " + r.error.value("message", std::string()) + " | " +
           r.error.value("hint", std::string());
}
bool contains(const std::string& s, const std::string& n) { return s.find(n) != std::string::npos; }

Json river_args(int seed) {
    Json a = Json::object();
    a["rules"] = Json::parse(kRiver);
    a["grid"] = Json::parse(R"(["......", "..~...", "......", "......"])");
    a["legend"] = Json::parse(R"({"~": "water"})");
    a["seed"] = seed;
    return a;
}

int count_char(const Json& rows, char c) {
    int n = 0;
    for (const Json& r : rows) {
        const std::string row = r.get<std::string>();
        n += int(std::count(row.begin(), row.end(), c));
    }
    return n;
}

}  // namespace

TEST_CASE("tilemap.rewrite: inline rules over ASCII rows, the same seed gives the same rows") {
    Session s;
    CommandResult r = s.call(river_args(7));
    INFO(error_text(r));
    REQUIRE(r.ok);
    CHECK(r.result["rewrites"] == 8);
    CHECK(r.result["ruleRewrites"]["grow"] == 8);
    CHECK(r.result["finished"] == true);
    CHECK(r.result["width"] == 6);
    CHECK(r.result["height"] == 4);
    REQUIRE(r.result["rows"].size() == 4);
    CHECK(count_char(r.result["rows"], '~') == 9);  // the start cell plus eight
    CHECK(r.result["legend"]["~"] == 1);
    CHECK(r.result["legend"]["."] == 0);
    CHECK(r.result["counts"]["~"] == 9);
    CHECK(r.result["values"]["water"] == 1);
    CHECK(r.result["work"].get<long long>() > 0);
    CHECK_FALSE(r.result.contains("frames"));
    CHECK_FALSE(r.result.contains("warnings"));

    CommandResult again = s.call(river_args(7));
    REQUIRE(again.ok);
    CHECK(again.result["rows"] == r.result["rows"]);
    bool differs = false;
    for (int seed = 8; seed < 20 && !differs; ++seed) {
        CommandResult other = s.call(river_args(seed));
        REQUIRE(other.ok);
        differs = other.result["rows"] != r.result["rows"];
    }
    CHECK(differs);
}

TEST_CASE("tilemap.rewrite: a file, a string grid, and a glyph the legend lacks") {
    Session s;
    Json a = Json::object();
    a["file"] = "rules/river.rewrite.json";
    a["grid"] = "......\n..~...\n......\n......";
    a["legend"] = Json::parse(R"({"~": 1})");
    a["seed"] = 3;
    CommandResult r = s.call(a);
    INFO(error_text(r));
    REQUIRE(r.ok);
    CHECK(r.result["rewrites"] == 8);

    a["file"] = "rules/rivr.rewrite.json";
    r = s.call(a);
    REQUIRE_FALSE(r.ok);
    CHECK(r.error["code"] == "not_found");
    CHECK(contains(error_text(r), "river.rewrite.json"));  // did you mean

    a["file"] = "rules/river.rewrite.json";
    a["grid"] = Json::parse(R"(["......", "..X...", "......", "......"])");
    r = s.call(a);
    REQUIRE_FALSE(r.ok);
    CHECK(contains(error_text(r), "/grid/1 column 2"));
    CHECK(contains(error_text(r), "legend"));

    a["grid"] = Json::parse(R"(["......", "..~..", "......", "......"])");
    r = s.call(a);
    REQUIRE_FALSE(r.ok);
    CHECK(contains(error_text(r), "/grid/1 has 5 characters"));
}

TEST_CASE("tilemap.rewrite: errors name the pointer into the arguments and teach") {
    Session s;
    Json a = river_args(1);
    a["rules"]["rules"]["grow"]["wieght"] = 2;
    CommandResult r = s.call(a);
    REQUIRE_FALSE(r.ok);
    CHECK(r.error["code"] == "invalid_argument");
    CHECK(error_text(r).find("/rules/rules/grow/wieght") != std::string::npos);
    CHECK(contains(error_text(r), "weight"));

    a = river_args(1);
    a["rules"]["program"][0]["max"] = 3;  // times with max
    r = s.call(a);
    REQUIRE_FALSE(r.ok);
    CHECK(contains(error_text(r), "/rules/program/0/max"));

    a = river_args(1);
    a.erase("seed");
    r = s.call(a);
    REQUIRE_FALSE(r.ok);
    CHECK(contains(error_text(r), "seed"));

    a = river_args(1);
    a["file"] = "rules/river.rewrite.json";
    r = s.call(a);
    REQUIRE_FALSE(r.ok);
    CHECK(contains(error_text(r), "`rules` OR `file`"));

    a = river_args(1);
    a.erase("rules");
    r = s.call(a);
    REQUIRE_FALSE(r.ok);
    CHECK(contains(error_text(r), "rewrite rules"));

    a = river_args(1);
    a["legend"] = Json::parse(R"({"~": "watr"})");
    r = s.call(a);
    REQUIRE_FALSE(r.ok);
    CHECK(contains(error_text(r), "/legend/~"));
    CHECK(contains(error_text(r), "water"));

    a = river_args(1);
    a["frames"] = 1;
    CHECK_FALSE(s.call(a).ok);
    a["frames"] = 65;
    CHECK_FALSE(s.call(a).ok);
    a = river_args(1);
    a["maxWork"] = 0;
    CHECK_FALSE(s.call(a).ok);
    a = river_args(1);
    a["grid"] = "x";
    a["from"] = "map";
    CHECK(contains(error_text(s.call(a)), "`grid` OR `from`"));
}

TEST_CASE("tilemap.rewrite: from and into use the logic layer of a Tilemap, rules.values name the values") {
    Session s;
    Json a = Json::object();
    a["rules"] = Json::parse(R"({"rules": {"grow": {"from": ["water ."], "to": ["water water"], "rotate": true}},
        "program": [{"apply": "grow", "times": 5}]})");  // no `values`: the Tilemap's rules.values give "water"
    a["grid"] = Json::parse(R"(["......", "..~...", "......", "......"])");
    a["legend"] = Json::parse(R"({"~": 1})");
    a["seed"] = 11;
    a["into"] = "map";
    CommandResult r = s.call(a);
    INFO(error_text(r));
    REQUIRE(r.ok);
    CHECK(r.result["into"] == "map");
    CHECK_FALSE(r.result.contains("rows"));  // `into` without `rows`
    CHECK(r.result["cellsChanged"] == 6);    // the start cell and five more
    const Tilemap* tm = s.engine.world().get<Tilemap>(s.engine.world().find("map"));
    REQUIRE(tm != nullptr);
    const TilemapSize size = tilemap_size(*tm);
    int water = 0;
    for (int y = 0; y < size.height; ++y)
        for (int x = 0; x < size.width; ++x) water += tilemap_logic_at(*tm, size, x, y) == 1;
    CHECK(water == 6);

    // Read it back and rewrite it again in place: 3 more cells.
    Json b = Json::object();
    b["rules"] = a["rules"];
    b["rules"]["program"][0]["times"] = 3;
    b["from"] = "map";
    b["into"] = "map";
    b["rows"] = true;
    b["legend"] = Json::parse(R"({"~": "water"})");
    b["seed"] = 12;
    r = s.call(b);
    INFO(error_text(r));
    REQUIRE(r.ok);
    CHECK(count_char(r.result["rows"], '~') == 9);
    CHECK(r.result["cellsChanged"] == 3);

    // A different size is refused, and says how to fix it.
    b["into"] = "small";
    r = s.call(b);
    REQUIRE_FALSE(r.ok);
    CHECK(contains(error_text(r), "6 x 4"));
    CHECK(contains(error_text(r), "sizes must match"));

    b["into"] = "cam";
    CHECK(contains(error_text(s.call(b)), "no Tilemap"));
    b["into"] = "nothing";
    CHECK(s.call(b).error["code"] == "not_found");
}

TEST_CASE("tilemap.rewrite: frames are a filmstrip and the work cap is a budget_exceeded error") {
    Session s;
    Json a = river_args(5);
    a["frames"] = 5;
    CommandResult r = s.call(a);
    INFO(error_text(r));
    REQUIRE(r.ok);
    REQUIRE(r.result["frames"].size() <= 5);
    REQUIRE(r.result["frames"].size() >= 2);
    CHECK(r.result["frames"][0]["rewrite"] == 0);
    CHECK(count_char(r.result["frames"][0]["rows"], '~') == 1);
    CHECK(r.result["frames"].back()["rows"] == r.result["rows"]);

    a = river_args(5);
    a["maxWork"] = 100;
    r = s.call(a);
    REQUIRE_FALSE(r.ok);
    CHECK(r.error["code"] == "budget_exceeded");
    CHECK(contains(error_text(r), "/rules/program/0/apply"));
    CHECK(contains(error_text(r), "rule 'grow'"));
    CHECK(contains(error_text(r), "100"));
}

TEST_CASE("tilemap.rewrite: a filmstrip too big is refused on `frames`; a seed from 2^63 up is echoed as given") {
    Session s;
    Json a = river_args(5);
    Json rows = Json::array();
    const std::string row(1024, '.');
    for (int i = 0; i < 1024; ++i) rows.push_back(row);
    a["grid"] = rows;
    a["frames"] = 64;
    CommandResult r = s.call(a);
    REQUIRE_FALSE(r.ok);
    const std::string text = error_text(r);
    CHECK(r.error["code"] == "invalid_argument");
    CHECK(contains(text, "'frames' 64"));
    CHECK(contains(text, "at most 15 frames"));
    CHECK(contains(text, "omit `frames`"));
    CHECK_FALSE(contains(text, "maxFrames"));
    CHECK_FALSE(contains(text, "/rules"));

    a = river_args(5);
    a["seed"] = Json::parse("18446744073709551615");
    r = s.call(a);
    INFO(error_text(r));
    REQUIRE(r.ok);
    CHECK(r.result["seed"].is_number_unsigned());
    CHECK(r.result["seed"].get<std::uint64_t>() == 18446744073709551615ULL);
    a["seed"] = -3;
    r = s.call(a);
    REQUIRE(r.ok);
    CHECK(r.result["seed"] == -3);
}

TEST_CASE("tilemap.rewrite: a rule that can never match the start grid is a warning with its pointer") {
    Session s;
    Json a = river_args(1);
    a["grid"] = Json::parse(R"(["......", "......"])");  // no water: `grow` needs one
    CommandResult r = s.call(a);
    INFO(error_text(r));
    REQUIRE(r.ok);
    REQUIRE(r.result.contains("warnings"));
    CHECK(r.result["warnings"][0]["pointer"].get<std::string>().starts_with("/rules/program/0"));
    CHECK(r.result["rewrites"] == 0);
    CHECK(r.result["notes"].size() >= 1);
}

TEST_CASE("tilemap.rewrite (script): the game's rng picks the seed, the same seed gives the same rows") {
    Session s;
    s.write("scripts/rewrite.js", R"JS(
import { Behaviour, tilemap, rng } from "factoria";
export default class Run extends Behaviour {
  onStart() {
    const rules = { values: { water: 1 }, rules: { grow: { from: ["water ."], to: ["water water"], rotate: true } },
                    program: [{ apply: "grow", times: 8 }] };
    const seed = rng.create(2024).int(0, 2147483647);
    const opts = { rules, grid: ["......", "..~...", "......", "......"], legend: { "~": "water" }, seed };
    const a = tilemap.rewrite(opts);
    const b = tilemap.rewrite(opts);
    globalThis.same = JSON.stringify(a.rows) === JSON.stringify(b.rows);
    globalThis.rows = a.rows;
    globalThis.rewrites = a.rewrites;
    try { tilemap.rewrite({ ...opts, seed: undefined, rules: { rules: {}, program: [] } }); } catch (e) { globalThis.err = e.message; }
    try { tilemap.rewrite("nope"); } catch (e) { globalThis.err2 = e.message; }
  }
}
)JS");
    s.write("scenes/rw.scene.json",
            R"({"format":"factoria.scene/1","entities":[{"id":"cam","components":{"Camera":{}}},
        {"id":"run","components":{"Transform":{},"Script":{"path":"scripts/rewrite.js"}}}]})");
    std::string err;
    REQUIRE_MESSAGE(s.engine.load_scene("scenes/rw.scene.json", &err), err);
    s.engine.step(2);
    CHECK(s.eval("globalThis.same") == true);
    CHECK(s.eval("globalThis.rewrites") == 8);
    CHECK(s.eval("globalThis.rows.length") == 4);
    CHECK(s.eval("typeof globalThis.err").get<std::string>() == "string");
    CHECK(contains(s.eval("globalThis.err").get<std::string>(), "tilemap.rewrite failed"));
    CHECK(contains(s.eval("globalThis.err2").get<std::string>(), "expects an object"));
    // The command with the seed the script drew gives the same rows.
    Json a = river_args(0);
    a["seed"] = s.eval("rng.create(2024).int(0, 2147483647)");
    CommandResult r = s.call(a);
    REQUIRE(r.ok);
    CHECK(s.eval("globalThis.rows") == r.result["rows"]);
}
