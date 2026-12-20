// level.generate_progression: the arguments, the tiles and marks written into a Tilemap, the result, the errors with their pointers
// and the call from a script. The generator and the proof are tested in engine/scene/tests/test_level_progress.cpp.
#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <iterator>
#include <set>
#include <string>

#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/scene/components.h"
#include "fa/scene/tilemap.h"
#include "fa_test_paths.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1", "name": "Progression Test", "id": "com.example.progression",
  "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" }
})";

const char* kScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "cam", "components": { "Camera": {} } },
    { "id": "level", "components": { "Tilemap": { "tileset": "assets/tiles.png", "tileSize": [8, 8], "width": 2, "height": 2,
        "tiles": [-1,-1,-1,-1], "solidTiles": [0], "logic": [7,7,7,7] } } },
    { "id": "plain", "components": { "Transform": {} } }
  ]
})";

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

struct Session {
    stdfs::path dir;
    Engine engine;
    Session() {
        dir = fs::make_temp_dir("fa_progression_test").value();
        write("factoria.json", kProject);
        write("scenes/main.scene.json", kScene);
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
    CommandResult call(const Json& args) { return engine.commands().call("level.generate_progression", args); }
    Json eval(const std::string& code) {
        CommandResult r = engine.commands().call("script.eval", Json::object({{"code", code}}));
        INFO(code << " -> " << r.error.dump());
        REQUIRE(r.ok);
        return r.result["value"];
    }
    Tilemap* tilemap(const char* id) { return engine.world().get<Tilemap>(engine.world().find(id)); }
};

std::string error_text(const CommandResult& r) {
    if (r.ok) return std::string();
    return r.error.value("code", std::string()) + ": " + r.error.value("message", std::string()) + " | " +
           r.error.value("hint", std::string());
}
bool contains(const std::string& s, const std::string& n) { return s.find(n) != std::string::npos; }

Json args(const char* text) { return Json::parse(text); }

int cell_x(const Json& c) { return c[0].get<int>(); }
int cell_y(const Json& c) { return c[1].get<int>(); }
long long cell_key(const Json& c) { return (long long)cell_y(c) * 100000 + cell_x(c); }

}  // namespace

TEST_CASE("level.generate_progression: runs with its defaults and proves the level") {
    Session s;
    auto r = s.call(Json::object());
    REQUIRE_MESSAGE(r.ok, error_text(r));
    const Json& out = r.result;
    CHECK(out["width"] == 48);
    CHECK(out["height"] == 32);
    CHECK(out["seed"] == 0);
    CHECK(out["proof"]["solvable"] == true);
    CHECK(out["proof"]["exhaustive"] == true);
    CHECK(out["proof"]["statesExplored"].get<long long>() > 0);
    CHECK(out["proof"]["traps"].size() == 0);
    CHECK(out["proof"]["problems"].size() == 0);
    CHECK(out["rows"].size() == 32);
    CHECK(out["markRows"].size() == 32);
    CHECK(out["rows"][0].get<std::string>().size() == 48);
    CHECK(out["items"].size() == 2);  // the two keys
    CHECK(out["locks"].size() == 2);
    CHECK(out["marks"]["start"] == 1);
    CHECK(out["marks"]["goal"] == 2);
    CHECK_FALSE(out.contains("into"));
}

TEST_CASE("level.generate_progression: the same seed gives the same level, another seed another") {
    Session s;
    const char* text = R"({"seed":11,"keys":2,"abilities":[{"name":"dash","dashDistance":120}]})";
    auto a = s.call(args(text));
    auto b = s.call(args(text));
    REQUIRE_MESSAGE(a.ok, error_text(a));
    REQUIRE_MESSAGE(b.ok, error_text(b));
    CHECK(a.result.dump() == b.result.dump());
    auto c = s.call(args(R"({"seed":12,"keys":2,"abilities":[{"name":"dash","dashDistance":120}]})"));
    REQUIRE_MESSAGE(c.ok, error_text(c));
    CHECK(a.result["rows"] != c.result["rows"]);
}

TEST_CASE(
    "level.generate_progression: into writes tiles and marks, keeps the tileset and solidTiles, clears old logic") {
    Session s;
    auto r = s.call(args(R"({"seed":3,"keys":1,"into":"level","legend":{"wall":4,"floor":5}})"));
    REQUIRE_MESSAGE(r.ok, error_text(r));
    CHECK(r.result["into"] == "level");
    CHECK_FALSE(r.result.contains("rows"));  // `rows` defaults to false with `into`
    Tilemap* tm = s.tilemap("level");
    REQUIRE(tm);
    CHECK(tm->tileset == "assets/tiles.png");
    CHECK(tm->solidTiles == Json::parse("[0]"));
    CHECK(tm->width == 48);
    CHECK(tm->height == 32);
    const Json& rooms = r.result["rooms"];
    std::set<int> tiles;
    for (std::size_t i = 0; i < tm->tiles.size(); ++i) tiles.insert(tm->tiles[i]);
    CHECK(tiles == std::set<int>{4, 5});
    REQUIRE(tm->logic.size() == std::size_t(48) * 32);
    int marked = 0;
    for (std::size_t i = 0; i < tm->logic.size(); ++i) {
        if (tm->logic[i] == 0) continue;
        ++marked;
        CHECK(tm->logic[i] != 7);  // the old logic is gone
    }
    // start, goal, one key and the cells of one door (one cell, or a run across two corridors side by side)
    int doorCells = 0;
    for (const Json& l : r.result["locks"]) doorCells += l.contains("cells") ? int(l["cells"].size()) : 1;
    CHECK(marked == 3 + doorCells);
    const Json& st = r.result["start"]["cell"];
    CHECK(tm->logic[std::size_t(cell_y(st)) * 48 + std::size_t(cell_x(st))] == 1);
    const Json& goal = r.result["goal"]["cell"];
    CHECK(tm->logic[std::size_t(cell_y(goal)) * 48 + std::size_t(cell_x(goal))] == 2);
    for (const Json& it : r.result["items"]) {
        const Json& c = it["cell"];
        CHECK(tm->logic[std::size_t(cell_y(c)) * 48 + std::size_t(cell_x(c))] == 101);
    }
    for (const Json& l : r.result["locks"]) {
        const Json& c = l["cell"];
        CHECK(tm->logic[std::size_t(cell_y(c)) * 48 + std::size_t(cell_x(c))] == 201);
        if (l.contains("cells"))
            for (const Json& other : l["cells"])
                CHECK(tm->logic[std::size_t(cell_y(other)) * 48 + std::size_t(cell_x(other))] == 201);
    }
    CHECK(rooms.size() >= 8);
    // `rows: true` returns the rows with `into` as well
    auto both = s.call(args(R"({"seed":3,"keys":1,"into":"level","rows":true})"));
    REQUIRE_MESSAGE(both.ok, error_text(both));
    CHECK(both.result["rows"].size() == 32);
}

TEST_CASE("level.generate_progression: the rows form, with the marks as written in the markRows") {
    Session s;
    auto r = s.call(args(R"({"seed":5,"keys":2,"legend":{"wall":0,"floor":1}})"));
    REQUIRE_MESSAGE(r.ok, error_text(r));
    const Json& rows = r.result["rows"];
    const Json& marks = r.result["markRows"];
    REQUIRE(rows.size() == marks.size());
    const Json& st = r.result["start"]["cell"];
    CHECK(marks[std::size_t(cell_y(st))].get<std::string>()[std::size_t(cell_x(st))] == '<');
    const Json& goal = r.result["goal"]["cell"];
    CHECK(marks[std::size_t(cell_y(goal))].get<std::string>()[std::size_t(cell_x(goal))] == '>');
    for (const Json& it : r.result["items"]) {
        const Json& c = it["cell"];
        const char want = char('a' + it["key"].get<int>() - 1);
        CHECK(marks[std::size_t(cell_y(c))].get<std::string>()[std::size_t(cell_x(c))] == want);
    }
    for (const Json& l : r.result["locks"]) {
        const Json& c = l["cell"];
        const char want = char('A' + l["key"].get<int>() - 1);
        CHECK(marks[std::size_t(cell_y(c))].get<std::string>()[std::size_t(cell_x(c))] == want);
    }
    CHECK(r.result["legend"].is_object());
}

TEST_CASE("level.generate_progression: one gate per key, locks on the cells of their edge, items on floor cells of "
          "their room") {
    Session s;
    for (int seed : {1, 2, 3, 4}) {
        auto r = s.call(Json::object({{"seed", seed},
                                      {"keys", 3},
                                      {"layout", Json::object({{"doors", true}})},
                                      {"abilities", Json::parse(R"([{"name":"doubleJump","addAirJumps":1}])")}}));
        REQUIRE_MESSAGE(r.ok, error_text(r));
        const Json& out = r.result;
        INFO("seed " << seed);
        // one lock per key and one for the ability
        int keyLocks = 0, abilityLocks = 0;
        std::set<int> keyIds;
        for (const Json& l : out["locks"]) {
            if (l.contains("key")) {
                ++keyLocks;
                keyIds.insert(l["key"].get<int>());
            } else {
                ++abilityLocks;
            }
        }
        CHECK(keyLocks == 3);
        CHECK(keyIds == std::set<int>{1, 2, 3});
        CHECK(abilityLocks == 1);
        // every lock cell is a cell of its edge
        std::set<long long> all;
        for (const Json& l : out["locks"]) {
            const Json& edge = out["edges"][std::size_t(l["edge"].get<int>())];
            bool found = false;
            for (const Json& c : edge["cells"]) found = found || cell_key(c) == cell_key(l["cell"]);
            CHECK(found);
            CHECK(all.insert(cell_key(l["cell"])).second);
            if (l.contains("cells"))
                for (const Json& c : l["cells"])
                    if (cell_key(c) != cell_key(l["cell"])) CHECK(all.insert(cell_key(c)).second);
        }
        // every item cell is a floor cell inside its room
        const std::string wall = out["rows"][0].get<std::string>().substr(0, 1);
        for (const Json& it : out["items"]) {
            const Json& room = out["rooms"][std::size_t(it["room"].get<int>())];
            const Json& c = it["cell"];
            CHECK(cell_x(c) >= room["x"].get<int>());
            CHECK(cell_x(c) < room["x"].get<int>() + room["w"].get<int>());
            CHECK(cell_y(c) >= room["y"].get<int>());
            CHECK(cell_y(c) < room["y"].get<int>() + room["h"].get<int>());
            CHECK(out["rows"][std::size_t(cell_y(c))].get<std::string>().substr(std::size_t(cell_x(c)), 1) != wall);
            CHECK(all.insert(cell_key(c)).second);
        }
        CHECK(all.insert(cell_key(out["start"]["cell"])).second);
        CHECK(all.insert(cell_key(out["goal"]["cell"])).second);
        CHECK(out["proof"]["solvable"] == true);
    }
}

TEST_CASE("level.generate_progression: marks and errors name the field with its JSON pointer") {
    Session s;
    // custom marks are applied
    auto ok = s.call(args(R"({"seed":2,"keys":1,"marks":{"start":10,"goal":11,"keys":{"1":150},"locks":{"1":250}}})"));
    REQUIRE_MESSAGE(ok.ok, error_text(ok));
    CHECK(ok.result["marks"]["start"] == 10);
    CHECK(ok.result["start"]["value"] == 10);
    CHECK(ok.result["locks"][0]["value"] == 250);

    struct Bad {
        const char* args;
        const char* pointer;
    };
    const Bad bad[] = {
        {R"({"rooms":{"min":10,"max":5}})", "/rooms"},
        {R"({"rooms":{"minn":3}})", "/rooms/minn"},
        {R"({"marks":{"abilityItems":{"dash":300}}})", "/marks/abilityItems/dash"},
        {R"({"marks":{"start":5,"goal":5}})", "/marks"},
        {R"({"abilities":[{"name":"x"}]})", "/abilities/0"},
        {R"({"keys":-1})", "/keys"},
        {R"({"keys":33})", "/keys"},
        {R"({"width":3})", "/width"},
        {R"({"movement":{"gravity":0}})", "/movement/gravity"},
        {R"({"layout":{"minRoomSize":1}})", "/layout/minRoomSize"},
        {R"({"maxStates":0})", "/maxStates"},
        {R"({"seed":"x"})", "/seed"},
    };
    for (const Bad& b : bad) {
        auto r = s.call(args(b.args));
        INFO(b.args);
        REQUIRE_FALSE(r.ok);
        CHECK_MESSAGE(contains(error_text(r), b.pointer), error_text(r));
    }
    auto noMap = s.call(args(R"({"into":"plain"})"));
    REQUIRE_FALSE(noMap.ok);
    CHECK(contains(error_text(noMap), "Tilemap"));
    auto missing = s.call(args(R"({"into":"nothing"})"));
    REQUIRE_FALSE(missing.ok);
    // a level too small for the rooms it must have is `generation_failed`, never a hang
    auto tiny = s.call(args(R"({"width":12,"height":12,"rooms":{"min":12,"max":14},"maxAttempts":3})"));
    REQUIRE_FALSE(tiny.ok);
    CHECK(tiny.result.is_null());
    // a proof that runs out of states did not show the level unsolvable: the error says so and names maxStates
    auto capped = s.call(args(R"({"maxStates":1,"maxAttempts":2})"));
    REQUIRE_FALSE(capped.ok);
    CHECK_MESSAGE(contains(error_text(capped), "maxStates"), error_text(capped));
    CHECK_MESSAGE(!contains(error_text(capped), "were not solvable"), error_text(capped));
}

TEST_CASE("level.generate_progression: the documented example runs as written") {
    Session s;
    auto r = s.call(guide_example("#### Keys, locks and abilities (level.generate_progression)"));
    REQUIRE_MESSAGE(r.ok, error_text(r));
    CHECK(r.result["proof"]["solvable"] == true);
    CHECK(r.result["width"] == 48);
    CHECK(r.result["height"] == 32);
    CHECK(r.result["into"] == "level");
    Tilemap* tm = s.tilemap("level");
    REQUIRE(tm);
    CHECK(tm->width == 48);
    CHECK(tm->logic.size() == std::size_t(48) * 32);
    // the default marks of the documentation: the ability is index 0, so its item is 300 and its gate 400
    int found300 = 0, found400 = 0;
    for (std::size_t i = 0; i < tm->logic.size(); ++i) {
        found300 += tm->logic[i] == 300;
        found400 += tm->logic[i] == 400;
    }
    CHECK(found300 == 1);
    CHECK(found400 >= 1);  // one cell, or a run across two corridors side by side
}

TEST_CASE(
    "level.generate_progression: a start or goal value that is the default of a key the level does not have is free") {
    Session s;
    // keys 1..2 exist: 105 is the default of key 5, which does not
    auto ok = s.call(args(R"({"seed":2,"keys":2,"marks":{"start":105,"goal":207}})"));
    REQUIRE_MESSAGE(ok.ok, error_text(ok));
    CHECK(ok.result["marks"]["start"] == 105);
    CHECK(ok.result["start"]["value"] == 105);
    // 102 is the default of key 2, which does exist
    auto clash = s.call(args(R"({"seed":2,"keys":2,"marks":{"start":102}})"));
    REQUIRE_FALSE(clash.ok);
    CHECK(contains(error_text(clash), "/marks"));
}

TEST_CASE("level.generate_progression (script): fa.call with the game's seed gives the level of the command") {
    Session s;
    auto ref = s.call(args(R"({"seed":21,"keys":2})"));
    REQUIRE_MESSAGE(ref.ok, error_text(ref));
    CHECK(s.eval("fa.call('level.generate_progression', { seed: 21, keys: 2 }).attemptSeed") ==
          ref.result["attemptSeed"]);
    CHECK(s.eval("fa.call('level.generate_progression', { seed: 21, keys: 2 }).proof.solvable") == true);
    CHECK(s.eval("fa.call('level.generate_progression', { seed: 21, keys: 2 }).rows.join('|')") == [&] {
        std::string joined;
        for (std::size_t i = 0; i < ref.result["rows"].size(); ++i)
            joined += (i ? "|" : "") + ref.result["rows"][i].get<std::string>();
        return joined;
    }());
    // a refused argument throws in the script with the pointer
    CHECK(s.eval("(() => { try { fa.call('level.generate_progression', { rooms: { min: 9, max: 3 } }); return ''; } "
                 "catch (e) { return e.message; } })()")
              .get<std::string>()
              .find("/rooms") != std::string::npos);
}

namespace {
char mark_at(const Json& markRows, const Json& cell) {
    return markRows[std::size_t(cell_y(cell))].get<std::string>()[std::size_t(cell_x(cell))];
}
}  // namespace

TEST_CASE("level.generate_progression: the markRows show + and = for abilities, custom ability marks and opensLocks "
          "work with into") {
    Session s;
    auto r = s.call(args(R"({"seed":4,"keys":1,"into":"level","rows":true,
        "abilities":[{"name":"doubleJump","addAirJumps":1},{"name":"bombs","opensLocks":true}],
        "marks":{"abilityItems":{"doubleJump":777,"bombs":778},"abilityGates":{"doubleJump":888,"bombs":889}}})"));
    REQUIRE_MESSAGE(r.ok, error_text(r));
    CHECK(r.result["marks"]["abilityItems"]["doubleJump"] == 777);
    CHECK(r.result["marks"]["abilityGates"]["bombs"] == 889);
    CHECK(r.result["proof"]["solvable"] == true);
    Tilemap* tm = s.tilemap("level");
    REQUIRE(tm);
    int items = 0, gates = 0, bombsLock = 0;
    for (const Json& it : r.result["items"]) {
        if (!it.contains("ability")) continue;
        ++items;
        const Json& c = it["cell"];
        CHECK(mark_at(r.result["markRows"], c) == '+');
        const int want = it["ability"] == "doubleJump" ? 777 : 778;
        CHECK(tm->logic[std::size_t(cell_y(c)) * 48 + std::size_t(cell_x(c))] == want);
    }
    for (const Json& l : r.result["locks"]) {
        if (!l.contains("ability")) continue;
        ++gates;
        CHECK(mark_at(r.result["markRows"], l["cell"]) == '=');
        if (l["ability"] == "bombs") {
            ++bombsLock;
            CHECK(l["lock"] == "ability");
            CHECK(l["value"] == 889);
        }
    }
    CHECK(items == 2);
    CHECK(gates == 2);
    CHECK(bombsLock == 1);
}

TEST_CASE("level.generate_progression: a key id must be written plainly, and a duplicate names its key") {
    Session s;
    auto lead = s.call(args(R"({"keys":2,"marks":{"keys":{"01":150}}})"));
    REQUIRE_FALSE(lead.ok);
    CHECK(contains(error_text(lead), "/marks/keys/01"));
    CHECK(contains(error_text(lead), "leading zeros"));
    auto twice = s.call(args(R"({"keys":2,"marks":{"keys":{"1":150},"locks":{"001":250}}})"));
    REQUIRE_FALSE(twice.ok);
    CHECK(contains(error_text(twice), "/marks/locks/001"));
}

TEST_CASE("level.generate_progression: more than 26 keys get glyphs that no other mark or wall uses") {
    Session s;
    Json found;
    std::string lastError;
    for (int seed = 1; seed <= 6 && found.is_null(); ++seed) {
        auto r = s.call(Json::object({{"seed", seed},
                                      {"keys", 27},
                                      {"width", 480},
                                      {"height", 12},
                                      {"rooms", Json::object({{"min", 40}, {"max", 200}})},
                                      {"layout", Json::object({{"minRoomSize", 3}, {"maxRoomSize", 5}})},
                                      {"maxAttempts", 40}}));
        if (r.ok)
            found = r.result;
        else
            lastError = error_text(r);
    }
    REQUIRE_MESSAGE(!found.is_null(), "no seed gave 27 keys in a 480 x 12 level: " << lastError);
    std::set<char> seen;
    for (const Json& it : found["items"]) {
        const char g = mark_at(found["markRows"], it["cell"]);
        CHECK(g != '#');
        CHECK(g != '*');
        CHECK(seen.insert(g).second);
        const int k = it["key"].get<int>();
        if (k > 26) CHECK(g == char('1' + k - 27));
    }
    for (const Json& l : found["locks"]) {
        const char g = mark_at(found["markRows"], l["cell"]);
        CHECK(g != '#');
        CHECK(g != '*');
        if (l["key"].get<int>() > 26) CHECK(g == "!@$%^&"[l["key"].get<int>() - 27]);
    }
    CHECK(seen.size() == 27);
}

TEST_CASE("level.generate_progression: glyphs that spawn objects are reported in the warnings") {
    Session s;
    s.write("prefabs/torch.prefab.json",
            R"({"format":"factoria.prefab/1","entity":{"id":"torch","components":{"Transform":{}}}})");
    auto r = s.call(args(R"({"seed":3,"keys":1,"into":"level",
        "legend":{"wall":0,"floor":{"tile":1,"prefab":"prefabs/torch.prefab.json"}}})"));
    REQUIRE_MESSAGE(r.ok, error_text(r));
    REQUIRE(r.result["warnings"].size() == 1);
    const std::string w = r.result["warnings"][0].get<std::string>();
    CHECK(contains(w, "spawn objects"));
    CHECK(contains(w, "scene.place_ascii"));
    CHECK(contains(w, "`into` wrote only their tiles"));
    auto plain = s.call(args(R"({"seed":3,"keys":1})"));
    REQUIRE(plain.ok);
    CHECK(plain.result["warnings"].size() == 0);
}
