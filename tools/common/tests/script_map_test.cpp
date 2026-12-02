// export.scriptDebugInfo and script.symbolicate (fa/tooling/script_map.h): a release export compiles its scripts without file
// names and line tables, writes the map beside the export, and the map reads a stack trace back.
#include <doctest.h>

#include <filesystem>

#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/pack.h"
#include "fa/script/bytecode.h"
#include "fa/tooling/export.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/script_map.h"
#include "fa/tooling/tooling.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

std::string make_project(const testing::TempDir& tmp) {
    std::string dir = tmp.sub("proj");
    ScaffoldOptions so;
    so.name = "Map Test";
    so.id = "com.example.maptest";
    REQUIRE(create_project(dir, "2d-platformer", so).ok());
    return dir;
}

ExportOptions release_options(const testing::TempDir& tmp, const std::string& proj) {
    const std::string player = tmp.sub("fake_player/factoria_player");
    testing::write_all(player, testing::fake_player_script());
    ExportOptions o;
    o.projectDir = proj;
    o.platform = "linux";
    o.outDir = tmp.sub("out");
    o.playerBinary = player;
    o.release = true;
    return o;
}

void set_debug_info(const std::string& proj, bool on) {
    const stdfs::path file = stdfs::path(proj) / "factoria.json";
    auto j = parse_json(testing::read_all(file), "factoria.json");
    REQUIRE(j.ok());
    (*j)["export"]["scriptDebugInfo"] = on;
    testing::write_all(file, j->dump(2));
}

std::string read_pack_file(const std::string& pak, const std::string& name) {
    auto pack = PackReader::open(pak);
    REQUIRE(pack.ok());
    auto data = pack.value()->read(name);
    REQUIRE_MESSAGE(data.ok(), name);
    return std::string(data->begin(), data->end());
}

Json symbolicate(const std::string& proj, const Json& args) {
    CommandRegistry reg;
    register_tooling_commands(reg, proj);
    auto r = reg.call("script.symbolicate", args);
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    return r.result;
}

}  // namespace

TEST_CASE("export --release: scripts are compiled without line tables, and the map is written beside the export") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    auto r = export_project(release_options(tmp, proj));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    const stdfs::path mapFile = tmp.sub("out/map-test-linux.scriptmap.json");
    REQUIRE(stdfs::exists(mapFile));
    CHECK(stdfs::path(r->scriptMap).filename() == "map-test-linux.scriptmap.json");
    CHECK(r->to_json().contains("scriptMap"));
    bool told = false;
    for (const auto& step : r->nextSteps) told = told || step.find("scriptmap.json") != std::string::npos;
    CHECK(told);
    for (const std::string& f : r->files) CHECK(f.find("scriptmap") == std::string::npos);  // not in the bundle
    const std::string pak = tmp.sub("out/map-test-linux/game.pak");

    const std::string code = read_pack_file(pak, "scripts/player.js");
    REQUIRE(is_script_bytecode(code));
    // The source text is not there (the template's script starts with a comment), the function names are (a frame shows them).
    CHECK(code.find("onUpdate") != std::string::npos);
    CHECK(code.find("export default") == std::string::npos);

    auto map = parse_script_map(testing::read_all(mapFile), "map");
    REQUIRE_MESSAGE(map.ok(), (map.ok() ? "" : map.error().to_string()));
    CHECK(map->buildId.size() == 16);
    CHECK(read_pack_file(pak, kScriptBuildFile) == map->buildId);  // the id the game logs
    CHECK(map->game == "Map Test");

    // The pack of a debug-info export is bigger (the line tables) and has no map and no build id.
    set_debug_info(proj, true);
    auto kept = export_project(release_options(tmp, proj));
    REQUIRE(kept.ok());
    CHECK(kept->scriptMap.empty());
    CHECK_FALSE(stdfs::exists(mapFile));  // the map of the earlier export does not stay behind
    CHECK(read_pack_file(pak, "scripts/player.js").size() > code.size());  // the line tables are in it again
}

TEST_CASE(
    "script.symbolicate: a stripped frame resolves to the function's definition line, a build mismatch is refused") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    REQUIRE(export_project(release_options(tmp, proj)).ok());
    const std::string mapFile = tmp.sub("out/map-test-linux.scriptmap.json");
    auto map = parse_script_map(testing::read_all(mapFile), "map");
    REQUIRE(map.ok());

    // scripts/player.js of the template: `onUpdate(dt) {` on line 16, and nothing else called onTriggerEnter in the project.
    const std::string log = "[script build " + map->buildId +
                            "]\nTypeError: x is undefined\n    at onUpdate (<null>)\n"
                            "    at <anonymous> (native)\nsome other line\n";
    Json out = symbolicate(proj, Json::object({{"map", mapFile}, {"trace", log}}));
    CHECK(out["build"]["checked"] == true);
    REQUIRE(out["frames"].size() == 1);
    const Json& f = out["frames"][0];
    CHECK(f["name"] == "onUpdate");
    CHECK(f["status"] == "resolved");
    CHECK(f["file"] == "scripts/player.js");
    CHECK(f["line"] == 16);
    CHECK(f["traceLine"] == 3);
    const std::string text = out["trace"].get<std::string>();
    CHECK(text.find("at onUpdate (scripts/player.js:16") != std::string::npos);
    CHECK(text.find("(<null>)") == std::string::npos);
    CHECK(text.find("some other line") != std::string::npos);  // the rest of the log is as it was

    // A trace that does not name its build is read, with a note.
    Json plain = symbolicate(proj, Json::object({{"map", mapFile}, {"trace", "    at onStart (<null>:0:1)"}}));
    CHECK(plain["build"]["checked"] == false);
    CHECK(plain["notes"].size() == 1);
    CHECK(plain["ambiguous"] == 1);  // follow_camera.js, hud.js and player.js each have an onStart
    CHECK(plain["frames"][0]["candidates"].size() == 3);

    // A function that is not in the map is "unknown"; a frame with a file already is left alone.
    Json other = symbolicate(
        proj,
        Json::object({{"map", mapFile}, {"trace", "    at nothingLikeIt (<null>)\n    at f (scripts/x.js:3:4)\n"}}));
    CHECK(other["unknown"] == 1);
    CHECK(other["trace"].get<std::string>().find("at f (scripts/x.js:3:4)") != std::string::npos);

    // A map of another build is refused, saying which build the trace is from.
    CommandRegistry reg;
    register_tooling_commands(reg, proj);
    auto refused = reg.call(
        "script.symbolicate",
        Json::object({{"map", mapFile}, {"trace", "script build 0123456789abcdef\n    at onUpdate (<null>)"}}));
    CHECK_FALSE(refused.ok);
    CHECK(refused.error["message"].get<std::string>().find("0123456789abcdef") != std::string::npos);
    CHECK(refused.error["message"].get<std::string>().find(map->buildId) != std::string::npos);
    CHECK_FALSE(refused.error["hint"].get<std::string>().empty());
    auto missing = reg.call("script.symbolicate", Json::object({{"map", tmp.sub("nope.json")}, {"trace", "x"}}));
    CHECK_FALSE(missing.ok);
    testing::write_all(tmp.sub("bad.json"), "{\"format\": \"other\"}");
    auto bad = reg.call("script.symbolicate", Json::object({{"map", tmp.sub("bad.json")}, {"trace", "x"}}));
    CHECK_FALSE(bad.ok);
    CHECK(bad.error["message"].get<std::string>().find("not a script map") != std::string::npos);
}

TEST_CASE("script.symbolicate: same-named functions are narrowed by the frame that called them") {
    ScriptMap map;
    map.buildId = "0123456789abcdef";
    ScriptMapModule a, b, lib;
    a.file = "scripts/a.js";
    a.imports = {"lib/util.js"};
    a.functions = {{"update", "A.update", 5, 3, 9}, {"run", "run", 12, 1, 14}};
    b.file = "scripts/b.js";
    b.functions = {{"update", "B.update", 7, 3, 9}};
    lib.file = "lib/util.js";
    lib.functions = {{"update", "update", 2, 1, 4}};
    map.modules = {a, b, lib};
    // run (scripts/a.js) called update: only a.js and the module it imports can be the callee, b.js cannot.
    auto r = symbolicate_trace(map, "    at update (<null>)\n    at run (<null>)\n");
    REQUIRE(r.ok());
    CHECK((*r)["ambiguous"] == 1);
    CHECK((*r)["resolved"] == 1);  // run is only in a.js
    CHECK((*r)["frames"][0]["candidates"].size() == 2);
    // Alone, the name is ambiguous among all three.
    auto alone = symbolicate_trace(map, "    at update (<null>)\n");
    REQUIRE(alone.ok());
    CHECK((*alone)["frames"][0]["candidates"].size() == 3);
}

TEST_CASE("script map: a module that uses import() or import.meta keeps its debug info, and the export says so") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    testing::write_all(stdfs::path(proj) / "scripts" / "lazy.js",
                       "export async function load() { return (await import('./player.js')).default; }\n");
    auto r = export_project(release_options(tmp, proj));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    bool warned = false;
    for (const auto& w : r->warnings)
        warned = warned || (w.find("scripts/lazy.js") != std::string::npos && w.find("import()") != std::string::npos);
    CHECK(warned);
    const std::string lazy = read_pack_file(tmp.sub("out/map-test-linux/game.pak"), "scripts/lazy.js");
    CHECK(is_script_bytecode(lazy));
    auto map = parse_script_map(testing::read_all(tmp.sub("out/map-test-linux.scriptmap.json")), "map");
    REQUIRE(map.ok());
    CHECK(map->keptDebugInfo == std::vector<std::string>{"scripts/lazy.js"});
    for (const auto& m : map->modules) CHECK(m.file != "scripts/lazy.js");
}
