// level.check_progression (tools/authoring/src/level_progress_commands.cpp): the keys, doors and abilities of a level made of
// tiles, read from a scene file or the open world and proved. The extractor and the proof are tested in
// engine/scene/tests/test_level_progress_grid.cpp.
#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <iterator>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/scene/tilemap.h"
#include "fa_test_paths.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

// The first ```json block after `heading` in docs/ai-guide/AI_GUIDE_TILEMAPS_GENERATE.md, as written there (a Windows checkout
// has CRLF line ends).
Json guide_example(const std::string& heading) {
    std::ifstream in(fs::path_from_utf8(FA_REPO_ROOT) / "docs/ai-guide/AI_GUIDE_TILEMAPS_GENERATE.md",
                     std::ios::binary);
    std::string text((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    std::erase(text, '\r');
    const std::size_t h = text.find(heading);
    REQUIRE_MESSAGE(h != std::string::npos, "heading not found in the guide: " << heading);
    const std::size_t open = text.find("```json\n", h);
    REQUIRE(open != std::string::npos);
    const std::size_t from = open + 8, close = text.find("```", from);
    REQUIRE(close != std::string::npos);
    return Json::parse(text.substr(from, close - from));
}

const char* kProject = R"({
  "format": "factoria.project/1", "name": "Check Progression Test", "id": "com.example.checkprogression",
  "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" }
})";

// One character per cell: # wall, . floor, < start, > goal, a key 1, A its door, b key 2, B its door, + an ability item, = its gate.
Json tilemap_scene(const std::vector<std::string>& rows, bool withLogic = true, const char* solid = "[0]") {
    Json tiles = Json::array(), logic = Json::array();
    for (const std::string& row : rows)
        for (char c : row) {
            tiles.push_back(c == '#' ? 0 : 1);
            int v = 0;
            switch (c) {
                case '<': v = 1; break;
                case '>': v = 2; break;
                case 'a': v = 101; break;
                case 'A': v = 201; break;
                case 'b': v = 102; break;
                case 'B': v = 202; break;
                case '+': v = 300; break;
                case '=': v = 400; break;
                default: break;
            }
            logic.push_back(v);
        }
    Json tm = Json::object({{"tileset", "assets/tiles.png"},
                            {"tileSize", Json::array({8, 8})},
                            {"width", int(rows.front().size())},
                            {"height", int(rows.size())},
                            {"tiles", tiles},
                            {"solidTiles", Json::parse(solid)}});
    if (withLogic) tm["logic"] = logic;
    Json scene = Json::object({{"format", "factoria.scene/1"}, {"entities", Json::array()}});
    scene["entities"].push_back(
        Json::object({{"id", "cam"}, {"components", Json::object({{"Camera", Json::object()}})}}));
    scene["entities"].push_back(Json::object({{"id", "level"}, {"components", Json::object({{"Tilemap", tm}})}}));
    return scene;
}

const std::vector<std::string> kKeyLevel{"###########",  //
                                         "#<.a.A..>.#",  //
                                         "###########"};

struct TempProject {
    stdfs::path dir;
    Engine engine;
    explicit TempProject(const Json& mainScene = tilemap_scene(kKeyLevel)) {
        dir = fs::make_temp_dir("fa_checkprogression_test").value();
        put("factoria.json", kProject);
        put("scenes/main.scene.json", mainScene.dump());
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.graphics = false;  // the proof needs no renderer
        c.hotReload = false;
        std::string err;
        REQUIRE_MESSAGE(engine.init(c, nullptr, &err), err);
        engine.step(1);
    }
    ~TempProject() {
        engine.shutdown();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void put(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    CommandResult check(const Json& args) { return engine.commands().call("level.check_progression", args); }
};

std::string error_text(const CommandResult& r) {
    if (r.ok) return std::string();
    return r.error.value("code", std::string()) + ": " + r.error.value("message", std::string()) + " | " +
           r.error.value("hint", std::string());
}
bool contains(const std::string& s, const std::string& n) { return s.find(n) != std::string::npos; }

const Json* problem_of(const Json& result, const char* kind) {
    for (const Json& p : result["problems"])
        if (p["kind"] == kind) return &p;
    return nullptr;
}

}  // namespace

TEST_CASE("level.check_progression: a key and its door in the open world are one locked edge and a proven level") {
    TempProject p;
    auto r = p.check(Json::object());
    REQUIRE_MESSAGE(r.ok, error_text(r));
    const Json& out = r.result;
    CHECK(out["source"] == "open world");
    CHECK(out["entity"] == "level");
    CHECK(out["width"] == 11);
    CHECK(out["height"] == 3);
    CHECK(out["solvable"] == true);
    CHECK(out["trapFree"] == true);
    CHECK(out["rooms"].size() == 2);
    REQUIRE(out["edges"].size() == 1);
    CHECK(out["edges"][0]["lock"]["key"] == 1);
    CHECK(out["edges"][0]["cells"] == Json::parse("[[5,1]]"));
    REQUIRE(out["items"].size() == 1);
    CHECK(out["items"][0]["cell"] == Json::parse("[3,1]"));
    CHECK(out["items"][0]["value"] == 101);
    CHECK(out["start"]["cell"] == Json::parse("[1,1]"));
    CHECK(out["goal"]["cell"] == Json::parse("[8,1]"));
    CHECK(out["problems"].empty());
    CHECK(out["unneededItems"].empty());
    CHECK(out["proof"]["solvable"] == true);
    CHECK(out["proof"]["exhaustive"] == true);
    CHECK(out["marks"]["start"] == 1);
    // the command only reads
    CHECK(p.engine.world().get<Tilemap>(p.engine.world().find("level"))->logic.size() == 33);
}

TEST_CASE("level.check_progression: a scene file is read without opening it, and `entity` picks the Tilemap") {
    TempProject p(tilemap_scene({"#####", "#<>.#", "#####"}));
    // a project scene file with two Tilemaps
    Json two = tilemap_scene(kKeyLevel);
    Json other = tilemap_scene({"#####", "#<>.#", "#####"});
    Json second = other["entities"][1];
    second["id"] = "second";
    two["entities"].push_back(second);
    p.put("scenes/two.scene.json", two.dump());
    p.put("scenes/key.scene.json", tilemap_scene(kKeyLevel).dump());

    auto r = p.check(Json::parse(R"({"scene":"scenes/key.scene.json"})"));
    REQUIRE_MESSAGE(r.ok, error_text(r));
    CHECK(r.result["source"] == "scenes/key.scene.json");
    CHECK(r.result["solvable"] == true);
    CHECK(r.result["rooms"].size() == 2);
    // the open world (a level with the start and goal in one area) was not touched
    auto open = p.check(Json::object());
    REQUIRE_MESSAGE(open.ok, error_text(open));
    CHECK(open.result["rooms"].size() == 1);
    CHECK(problem_of(open.result, "goal_not_behind_a_gate") != nullptr);

    auto ambiguous = p.check(Json::parse(R"({"scene":"scenes/two.scene.json"})"));
    REQUIRE_FALSE(ambiguous.ok);
    CHECK(contains(error_text(ambiguous), "2 Tilemaps"));
    CHECK(contains(error_text(ambiguous), "level, second"));
    auto picked = p.check(Json::parse(R"({"scene":"scenes/two.scene.json","entity":"level"})"));
    REQUIRE_MESSAGE(picked.ok, error_text(picked));
    CHECK(picked.result["rooms"].size() == 2);
    CHECK(picked.result["entity"] == "level");
}

TEST_CASE(
    "level.check_progression: a corridor wider than its door is reported with the cells, and the key is unneeded") {
    TempProject p(tilemap_scene({"###########",  //
                                 "#<.a.A..>.#",  //
                                 "#.........#",  //
                                 "###########"}));
    auto r = p.check(Json::object());
    REQUIRE_MESSAGE(r.ok, error_text(r));
    CHECK(r.result["solvable"] == true);
    const Json* one = problem_of(r.result, "gate_one_side");
    REQUIRE(one != nullptr);
    CHECK((*one)["severity"] == "warning");
    CHECK((*one)["cells"] == Json::parse("[[5,1]]"));
    CHECK(contains((*one)["message"].get<std::string>(), "(5,1)"));
    REQUIRE(r.result["unneededItems"].size() == 1);
    CHECK(r.result["unneededItems"][0]["cell"] == Json::parse("[3,1]"));
}

TEST_CASE("level.check_progression: a door the key cannot reach is a blocked_door with its cells, a consumable key can "
          "be a trap") {
    TempProject p(tilemap_scene({"###########", "#<..A.a.>.#", "###########"}));
    auto r = p.check(Json::object());
    REQUIRE_MESSAGE(r.ok, error_text(r));
    CHECK(r.result["solvable"] == false);
    const Json* blocked = problem_of(r.result, "blocked_door");
    REQUIRE(blocked != nullptr);
    CHECK((*blocked)["severity"] == "error");
    CHECK((*blocked)["cells"] == Json::parse("[[4,1]]"));

    TempProject t(tilemap_scene({"############", "#..A.<a.A.>#", "############"}));
    auto reusable = t.check(Json::object());
    REQUIRE_MESSAGE(reusable.ok, error_text(reusable));
    CHECK(reusable.result["trapFree"] == true);
    auto used = t.check(Json::parse(R"({"consumableKeys":true})"));
    REQUIRE_MESSAGE(used.ok, error_text(used));
    CHECK(used.result["solvable"] == true);
    CHECK(used.result["trapFree"] == false);
    CHECK(problem_of(used.result, "trap") != nullptr);
}

TEST_CASE("level.check_progression: an ability gate, with its abilities and custom marks") {
    TempProject p(tilemap_scene({"###########", "#<.+.=..>.#", "###########"}));
    auto none = p.check(Json::object());  // no abilities: the mark 300 is not a mark
    REQUIRE_MESSAGE(none.ok, error_text(none));
    CHECK(problem_of(none.result, "unknown_mark") != nullptr);
    auto r = p.check(Json::parse(R"({"abilities":[{"name":"dash","dashDistance":160}]})"));
    REQUIRE_MESSAGE(r.ok, error_text(r));
    CHECK(r.result["solvable"] == true);
    CHECK(r.result["edges"][0]["lock"]["ability"] == "dash");
    CHECK(r.result["items"][0]["ability"] == "dash");
    CHECK(r.result["problems"].empty());

    // custom marks: the level with start 10 and goal 11 written by hand
    TempProject q;
    auto moved = q.check(Json::parse(R"({"marks":{"start":10}})"));
    REQUIRE_FALSE(moved.ok);
    CHECK(contains(error_text(moved), "no start"));
    CHECK(contains(error_text(moved), "marks.start"));
}

TEST_CASE("level.check_progression: errors name the argument with its JSON pointer, and a bad level teaches") {
    TempProject p;
    // the schema refuses a wrong type or range first (invalid_arguments); the command checks the rest (invalid_argument)
    struct Bad {
        const char* args;
        const char* code;
        const char* pointer;
    };
    const Bad bad[] = {
        {R"({"keys":99})", "invalid_arguments", "/keys"},
        {R"({"maxStates":0})", "invalid_arguments", "/maxStates"},
        {R"({"blocking":[0,"x"]})", "invalid_arguments", "/blocking/1"},
        {R"({"blocking":"0"})", "invalid_arguments", "/blocking"},
        {R"({"movement":{"gravity":0}})", "invalid_argument", "/movement/gravity"},
        {R"({"movement":{"tileSise":8}})", "invalid_argument", "/movement/tileSise"},
        {R"({"abilities":[{"addAirJumps":1}]})", "invalid_argument", "/abilities/0/name"},
        {R"({"marks":{"start":5,"goal":5}})", "invalid_argument", "/marks"},
        {R"({"consumableKeys":"yes"})", "invalid_arguments", "/consumableKeys"},
        {R"({"entity":"nothing"})", "not_found", "/entity"},
        {R"({"entity":"cam"})", "invalid_argument", "/entity"},
        {R"({"scene":"scenes/none.scene.json"})", "not_found", "none.scene.json"},
        {R"({"scene":"/etc/passwd"})", "invalid_argument", "/scene"},
        {R"({"scene":5})", "invalid_arguments", "/scene"},
    };
    for (const Bad& b : bad) {
        INFO(b.args);
        auto r = p.check(Json::parse(b.args));
        REQUIRE_FALSE(r.ok);
        CHECK_MESSAGE(r.error.value("code", std::string()) == b.code, error_text(r));
        CHECK_MESSAGE(contains(error_text(r), b.pointer), error_text(r));
        CHECK_MESSAGE(!r.error.value("hint", std::string()).empty(), error_text(r));
    }
    // levels that cannot be read
    TempProject noLogic(tilemap_scene(kKeyLevel, false));
    auto r = noLogic.check(Json::object());
    REQUIRE_FALSE(r.ok);
    CHECK(contains(error_text(r), "no logic layer"));
    TempProject noSolid(tilemap_scene(kKeyLevel, true, "[]"));
    r = noSolid.check(Json::object());
    REQUIRE_FALSE(r.ok);
    CHECK(contains(error_text(r), "solidTiles"));
    auto viaBlocking = noSolid.check(Json::parse(R"({"blocking":[0]})"));
    REQUIRE_MESSAGE(viaBlocking.ok, error_text(viaBlocking));
    CHECK(viaBlocking.result["solvable"] == true);
    TempProject noGoal(tilemap_scene({"#######", "#<.a.A#", "#######"}));
    r = noGoal.check(Json::object());
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.value("code", std::string()) == "invalid_level");
    CHECK(contains(error_text(r), "no goal"));
}

TEST_CASE("level.check_progression: every level level.generate_progression writes into a Tilemap checks as solvable "
          "with no problem") {
    struct Set {
        const char* generate;
        const char* check;
    };
    const Set sets[] = {
        {R"({"keys":2,"into":"level","legend":{"wall":0,"floor":1}})", R"({})"},
        {R"({"keys":1,"abilities":[{"name":"doubleJump","addAirJumps":1},{"name":"bombs","opensLocks":true}],"layout":{"doors":true},"into":"level","legend":{"wall":0,"floor":1}})",
         R"({"keys":1,"abilities":[{"name":"doubleJump","addAirJumps":1},{"name":"bombs","opensLocks":true}]})"},
        {R"({"keys":3,"consumableKeys":true,"into":"level","legend":{"wall":0,"floor":1},"marks":{"start":20,"goal":21}})",
         R"({"keys":3,"consumableKeys":true,"marks":{"start":20,"goal":21}})"},
    };
    TempProject p;
    for (const Set& s : sets)
        for (int seed : {1, 2, 3}) {
            INFO(s.generate << " seed " << seed);
            Json g = Json::parse(s.generate);
            g["seed"] = seed;
            auto made = p.engine.commands().call("level.generate_progression", g);
            REQUIRE_MESSAGE(made.ok, error_text(made));
            Json c = Json::parse(s.check);
            c["entity"] = "level";
            auto r = p.check(c);
            REQUIRE_MESSAGE(r.ok, error_text(r));
            CHECK(r.result["solvable"] == true);
            CHECK(r.result["trapFree"] == true);
            CHECK(r.result["problems"].empty());
            CHECK(r.result["unneededItems"].empty());
            CHECK(r.result["items"].size() == made.result["items"].size());
            CHECK(r.result["proof"]["solvable"] == true);
        }
}

// The two examples of docs/ai-guide/AI_GUIDE_TILEMAPS_GENERATE.md, "Keys, locks and abilities", as written there: generate, then check.
TEST_CASE("level.check_progression: the documented example checks the level the documented generate example makes") {
    TempProject p;
    auto made = p.engine.commands().call("level.generate_progression",
                                         guide_example("#### Keys, locks and abilities (level.generate_progression)"));
    REQUIRE_MESSAGE(made.ok, error_text(made));
    auto r = p.check(guide_example("**Check a level you made by hand (level.check_progression).**"));
    REQUIRE_MESSAGE(r.ok, error_text(r));
    CHECK(r.result["solvable"] == true);
    CHECK(r.result["trapFree"] == true);
    CHECK(r.result["problems"].empty());
    CHECK(r.result["items"].size() == 3);  // two keys and the ability
}
