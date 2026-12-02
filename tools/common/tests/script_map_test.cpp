// export.scriptDebugInfo and script.symbolicate (fa/tooling/script_map.h): a release export compiles its scripts without file
// names and line tables, writes the map beside the export, and the map reads a stack trace back.
#include <doctest.h>

#include <algorithm>
#include <filesystem>
#include <fstream>

#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/pack.h"
#include "fa/script/bytecode.h"
#include "fa/tooling/export.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/script_map.h"
#include "fa/tooling/tooling.h"
#include "export_internal.h"  // script_map_next_step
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
    // The tests read their own small scripts, never the lines of the template's.
    testing::write_all(stdfs::path(dir) / "scripts" / "fx_a.js",
                       "// fixture a: SOURCE_MARKER_FX_A\nexport function fxAlpha(n) {\n    return n + 1;\n}\n"
                       "export function fxShared() {\n    return 1;\n}\n");
    testing::write_all(stdfs::path(dir) / "scripts" / "fx_b.js", "export function fxShared() {\n    return 2;\n}\n");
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

    const std::string code = read_pack_file(pak, "scripts/fx_a.js");
    REQUIRE(is_script_bytecode(code));
    // The source text is not there (its comment is a marker only the source holds), the function names are (a frame shows
    // them). The next test case proves the marker is found in a pack that does ship source.
    CHECK(code.find("SOURCE_MARKER_FX_A") == std::string::npos);
    CHECK(code.find("fxAlpha") != std::string::npos);

    auto map = parse_script_map(testing::read_all(mapFile), "map");
    REQUIRE_MESSAGE(map.ok(), (map.ok() ? "" : map.error().to_string()));
    CHECK(map->buildId.size() == 16);
    CHECK(read_pack_file(pak, kScriptBuildFile) == map->buildId);  // the id the game logs
    CHECK(std::is_sorted(r->packed.begin(), r->packed.end()));
    CHECK(std::count(r->packed.begin(), r->packed.end(), std::string(kScriptBuildFile)) == 1);
    CHECK(map->game == "Map Test");

    // The pack of a debug-info export is bigger (the line tables) and has no map and no build id.
    set_debug_info(proj, true);
    auto kept = export_project(release_options(tmp, proj));
    REQUIRE(kept.ok());
    CHECK(kept->scriptMap.empty());
    CHECK_FALSE(stdfs::exists(mapFile));  // the map of the earlier export does not stay behind
    CHECK(read_pack_file(pak, "scripts/fx_a.js").size() > code.size());  // the line tables are in it again
}

TEST_CASE("export --release: the source marker of the stripped-pack check is there when the scripts ship as source") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    const stdfs::path file = stdfs::path(proj) / "factoria.json";
    auto j = parse_json(testing::read_all(file), "factoria.json");
    REQUIRE(j.ok());
    (*j)["export"]["scriptBytecode"] = false;
    testing::write_all(file, j->dump(2));
    auto r = export_project(release_options(tmp, proj));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    const std::string source = read_pack_file(tmp.sub("out/map-test-linux/game.pak"), "scripts/fx_a.js");
    CHECK(source.find("SOURCE_MARKER_FX_A") !=
          std::string::npos);     // so its absence above means the source was left out
    CHECK(r->scriptMap.empty());  // nothing was compiled, nothing to map
}

TEST_CASE("export: the next step quotes a map path with an apostrophe or a backslash for the shell") {
    ExportReport report;
    report.scriptMap = "/tmp/it's here/a\\b-linux.scriptmap.json";
    const std::string step = export_detail::script_map_next_step(report);
    CHECK(step.find("'\\''") != std::string::npos);         // the apostrophe closes and reopens the quotes
    CHECK(step.find("a\\\\b-linux") != std::string::npos);  // the JSON doubles the backslash
}

TEST_CASE("export: a map is not left behind when the pack cannot be written") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    ExportOptions o = release_options(tmp, proj);
    // The pack's place is taken by a folder: the pack write fails after the map was written.
    stdfs::create_directories(stdfs::path(tmp.sub("out/map-test-linux/game.pak")) / "in-the-way");
    auto r = export_project(o);
    CHECK_FALSE(r.ok());
    CHECK_FALSE(stdfs::exists(tmp.sub("out/map-test-linux.scriptmap.json")));
}

TEST_CASE(
    "script.symbolicate: a stripped frame resolves to the function's definition line, a build mismatch is refused") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    REQUIRE(export_project(release_options(tmp, proj)).ok());
    const std::string mapFile = tmp.sub("out/map-test-linux.scriptmap.json");
    auto map = parse_script_map(testing::read_all(mapFile), "map");
    REQUIRE(map.ok());

    // scripts/fx_a.js: `export function fxAlpha(n) {` on line 2, and no other module has a function of that name.
    const std::string log = "[script build " + map->buildId +
                            "]\nTypeError: x is undefined\n    at fxAlpha (<null>)\n"
                            "    at <anonymous> (native)\nsome other line\n";
    Json out = symbolicate(proj, Json::object({{"map", mapFile}, {"trace", log}}));
    CHECK(out["build"]["checked"] == true);
    REQUIRE(out["frames"].size() == 1);
    const Json& f = out["frames"][0];
    CHECK(f["name"] == "fxAlpha");
    CHECK(f["status"] == "resolved");
    CHECK(f["file"] == "scripts/fx_a.js");
    CHECK(f["line"] == 2);
    CHECK(f["traceLine"] == 3);
    const std::string text = out["trace"].get<std::string>();
    CHECK(text.find("at fxAlpha (scripts/fx_a.js:2") != std::string::npos);
    CHECK(text.find("(<null>)") == std::string::npos);
    CHECK(text.find("some other line") != std::string::npos);  // the rest of the log is as it was

    // A trace that does not name its build is read, with a note.
    Json plain = symbolicate(proj, Json::object({{"map", mapFile}, {"trace", "    at fxShared (<null>:0:1)"}}));
    CHECK(plain["build"]["checked"] == false);
    CHECK(plain["notes"].size() == 1);
    CHECK(plain["ambiguous"] == 1);  // fx_a.js and fx_b.js each have an fxShared
    CHECK(plain["frames"][0]["candidates"].size() == 2);
    CHECK_FALSE(plain["frames"][0]["note"].get<std::string>().empty());

    // A function that is not in the map is "unknown"; a frame with a file already is left alone.
    Json other = symbolicate(
        proj,
        Json::object({{"map", mapFile}, {"trace", "    at nothingLikeIt (<null>)\n    at f (scripts/x.js:3:4)\n"}}));
    CHECK(other["unknown"] == 1);
    CHECK(other["trace"].get<std::string>().find("at f (scripts/x.js:3:4)") != std::string::npos);

    // A map of another build is refused, saying which build the trace is from.
    CommandRegistry reg;
    register_tooling_commands(reg, proj);
    auto refused =
        reg.call("script.symbolicate",
                 Json::object({{"map", mapFile}, {"trace", "script build 0123456789abcdef\n    at fxAlpha (<null>)"}}));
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

TEST_CASE("script.symbolicate: a frame is narrowed only by a caller whose module is known, else it stays ambiguous") {
    ScriptMap map;
    map.buildId = "0123456789abcdef";
    ScriptMapModule a, b, c, other;
    a.file = "scripts/a.js";
    a.functions = {{"update", "A.update", 5, 3, 9}, {"callerTwice", "callerTwice", 12, 1, 14}};
    b.file = "scripts/b.js";
    b.functions = {{"update", "B.update", 7, 3, 9}, {"callerTwice", "callerTwice", 20, 1, 22}};
    c.file = "scripts/c.js";
    c.imports = {"scripts/unrelated.js"};
    c.functions = {{"run", "run", 1, 1, 3}};
    other.file = "scripts/unrelated.js";
    other.functions = {{"helper", "helper", 1, 1, 2}};
    map.modules = {a, b, c, other};

    // The caller is in two modules (callerTwice): it does not narrow, and the frame says why.
    auto twice = symbolicate_trace(map, "    at update (<null>)\n    at callerTwice (<null>)\n");
    REQUIRE(twice.ok());
    CHECK((*twice)["frames"][0]["status"] == "ambiguous");
    CHECK((*twice)["frames"][0]["candidates"].size() == 2);
    CHECK((*twice)["frames"][0]["note"].get<std::string>().find("several modules") != std::string::npos);

    // The caller's module (c.js) holds none of the candidates and imports none: no narrowing, and the note says so.
    auto none = symbolicate_trace(map, "    at update (<null>)\n    at run (<null>)\n");
    REQUIRE(none.ok());
    CHECK((*none)["frames"][0]["status"] == "ambiguous");
    CHECK((*none)["frames"][0]["note"].get<std::string>().find("scripts/c.js") != std::string::npos);

    // A caller in a module that holds a candidate narrows to it, and the frame says it was chosen among two.
    map.modules[2].imports = {"scripts/a.js"};
    auto narrowed = symbolicate_trace(map, "    at update (<null>)\n    at run (<null>)\n");
    REQUIRE(narrowed.ok());
    CHECK((*narrowed)["frames"][0]["status"] == "resolved");
    CHECK((*narrowed)["frames"][0]["file"] == "scripts/a.js");
    CHECK((*narrowed)["frames"][0]["narrowedFrom"] == 2);
}

TEST_CASE("script.symbolicate: the build id of a log is 16 hex digits, and several distinct ids are reported") {
    ScriptMap map;
    map.buildId = "0123456789abcdef";
    ScriptMapModule a;
    a.file = "scripts/a.js";
    a.functions = {{"go", "go", 1, 1, 2}};
    map.modules = {a};
    const std::string frame = "    at go (<null>)\n";
    // 15 and 17 digits are not ids: nothing to check, with the usual note.
    for (const char* id : {"0123456789abcde", "0123456789abcdef0", "ffffffffffffffff0"}) {
        auto r = symbolicate_trace(map, std::string("script build ") + id + "\n" + frame);
        REQUIRE_MESSAGE(r.ok(), id);
        CHECK((*r)["build"]["checked"] == false);
    }
    // A marker needs a word boundary on both sides: 16 digits glued to a letter or digit after them (17+ hex digits,
    // or a letter that is not hex) or a word before "script build" are text, not a build id.
    for (const char* line : {"script build ffffffffffffffff0123456789", "script build ffffffffffffffffz",
                             "script build ffffffffffffffff_x", "xscript build ffffffffffffffff"}) {
        auto r = symbolicate_trace(map, std::string(line) + "\n" + frame);
        REQUIRE_MESSAGE(r.ok(), line);
        CHECK_MESSAGE((*r)["build"]["checked"] == false, line);
    }
    auto other = symbolicate_trace(map, "script build ffffffffffffffff\n" + frame);
    CHECK_FALSE(other.ok());
    // Two runs in one log: the map is of one of them, so it is read, with a note that names both ids.
    auto two = symbolicate_trace(map, "script build ffffffffffffffff\nscript build 0123456789ABCDEF\n" + frame);
    REQUIRE(two.ok());
    CHECK((*two)["build"]["traceBuilds"].size() == 2);
    CHECK((*two)["build"]["checked"] == true);
    CHECK((*two)["notes"].size() == 1);
    CHECK((*two)["notes"][0].get<std::string>().find("ffffffffffffffff") != std::string::npos);
    // Two runs, none of them the map's: refused.
    CHECK_FALSE(symbolicate_trace(map, "script build ffffffffffffffff\nscript build eeeeeeeeeeeeeeee\n" + frame).ok());
}

TEST_CASE("script.symbolicate: an oversized trace or map is refused with what to do") {
    testing::TempDir tmp;
    const std::string proj = tmp.sub("proj");
    stdfs::create_directories(proj);
    CommandRegistry reg;
    register_tooling_commands(reg, proj);
    ScriptMap map;
    map.buildId = "0123456789abcdef";
    const std::string mapFile = tmp.sub("a.scriptmap.json");
    testing::write_all(mapFile, map.to_json().dump());
    auto big = reg.call("script.symbolicate",
                        Json::object({{"map", mapFile}, {"trace", std::string(8 * 1024 * 1024 + 1, 'x')}}));
    CHECK_FALSE(big.ok);
    const std::string msg = big.error["message"].get<std::string>();
    CHECK(msg.find("/trace") != std::string::npos);
    CHECK(msg.find("8.0 MB") != std::string::npos);
    CHECK_FALSE(big.error["hint"].get<std::string>().empty());
    auto fine =
        reg.call("script.symbolicate", Json::object({{"map", mapFile}, {"trace", std::string(1024 * 1024, 'x')}}));
    CHECK(fine.ok);
    // A map file over 64 MB (a sparse file) is refused before it is read.
    const std::string hugeFile = tmp.sub("huge.scriptmap.json");
    testing::write_all(hugeFile, "");
    stdfs::resize_file(
        stdfs::path(hugeFile),
        65ull * 1024 *
            1024);  // the system may or may not reserve the blocks (sparse on ext4 and APFS, written out on NTFS)
    auto huge = reg.call("script.symbolicate", Json::object({{"map", hugeFile}, {"trace", "x"}}));
    CHECK_FALSE(huge.ok);
    CHECK(huge.error["message"].get<std::string>().find("/map") != std::string::npos);
    CHECK(huge.error["message"].get<std::string>().find("65.0 MB") != std::string::npos);
    CHECK_FALSE(huge.error["hint"].get<std::string>().empty());
}

TEST_CASE("script map: QuickJS names of symbol, private, static and accessor methods") {
    const std::string source = "export class Seq {\n"
                               "    *[Symbol.iterator]() { yield 1; }\n"
                               "    #secret() { return 1; }\n"
                               "    static make() { return new Seq(); }\n"
                               "    get size() { return 3; }\n"
                               "    set size(v) {}\n"
                               "    plain() { return this.#secret(); }\n"
                               "}\n";
    std::string warning;
    ScriptMapModule m = make_script_map_module("scripts/seq.js", source, {}, warning);
    CHECK(warning.empty());
    std::vector<std::string> names;
    for (const ScriptMapFunction& f : m.functions) names.push_back(f.name);
    auto has = [&](const std::string& n) { return std::find(names.begin(), names.end(), n) != names.end(); };
    INFO(Json(names).dump());
    CHECK(has("[computed]"));  // the parser cannot know a computed key; a frame "[Symbol.iterator]" matches it
    CHECK(has("#secret"));
    CHECK(has("make"));
    CHECK(has("size"));
    CHECK(has("plain"));
    // A frame of such a method resolves; the getter's frame is "get size".
    ScriptMap map;
    map.buildId = "0123456789abcdef";
    map.modules = {m};
    auto r = symbolicate_trace(
        map, "    at [Symbol.iterator] (<null>:0:1)\n    at get size (<null>:0:1)\n    at #secret (<null>:0:1)\n");
    REQUIRE(r.ok());
    CHECK((*r)["unknown"] == 0);
}

TEST_CASE("script map: a malformed map names the JSON pointer of the fault") {
    auto bad = [](const std::string& text) { return parse_script_map(text, "m.json"); };
    auto r = bad(
        R"({"format":"factoria.scriptmap/1","buildId":"0123456789abcdef","modules":[{"file":"a.js","functions":[{"name":"x"},{"line":3}]}]})");
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("/modules/0/functions/1") != std::string::npos);
    auto notString = bad(R"({"format":"factoria.scriptmap/1","buildId":5,"modules":[]})");
    REQUIRE_FALSE(notString.ok());
    CHECK(notString.error().message.find("/buildId") != std::string::npos);
    // A wrong type where a number goes does not throw.
    auto typed = bad(
        R"({"format":"factoria.scriptmap/1","buildId":"0123456789abcdef","modules":[{"file":"a.js","functions":[{"name":"x","line":"3","column":1e30}]}]})");
    REQUIRE(typed.ok());
    CHECK(typed->modules[0].functions[0].line == 0);
}

TEST_CASE("script.symbolicate: a log of several builds resolves only the frames of the map's build") {
    ScriptMap map;
    map.buildId = "0123456789abcdef";
    ScriptMapModule a;
    a.file = "scripts/a.js";
    a.functions = {{"go", "go", 1, 1, 2}};
    map.modules = {a};
    const std::string frame = "    at go (<null>:0:1)\n";
    auto r =
        symbolicate_trace(map, "script build ffffffffffffffff\n" + frame + "script build 0123456789abcdef\n" + frame);
    REQUIRE(r.ok());
    REQUIRE((*r)["frames"].size() == 2);
    CHECK((*r)["frames"][0]["status"] == "otherBuild");
    CHECK((*r)["frames"][0].contains("note"));
    CHECK_FALSE((*r)["frames"][0].contains("file"));
    CHECK((*r)["frames"][1]["status"] == "resolved");
    CHECK((*r)["otherBuild"] == 1);
    CHECK((*r)["resolved"] == 1);
}

TEST_CASE("script.symbolicate: a single candidate is only probable when the map does not list every function") {
    ScriptMap map;
    map.buildId = "0123456789abcdef";
    ScriptMapModule a, b;
    a.file = "scripts/a.js";
    a.functions = {{"go", "go", 1, 1, 2}};
    b.file = "scripts/b.js";
    map.modules = {a, b};
    auto sure = symbolicate_trace(map, "    at go (<null>:0:1)\n");
    REQUIRE(sure.ok());
    CHECK((*sure)["frames"][0]["status"] == "resolved");
    map.modules[1].analysed = false;
    auto probable = symbolicate_trace(map, "    at go (<null>:0:1)\n");
    REQUIRE(probable.ok());
    CHECK((*probable)["frames"][0]["status"] == "probable");
    CHECK((*probable)["frames"][0].contains("note"));
    CHECK((*probable)["probable"] == 1);
    CHECK((*probable)["resolved"] == 0);
    map.modules[1].analysed = true;
    map.keptDebugInfo = {"scripts/lazy.js"};
    auto kept = symbolicate_trace(map, "    at go (<null>:0:1)\n");
    REQUIRE(kept.ok());
    CHECK((*kept)["frames"][0]["status"] == "probable");
}

namespace {
ScriptMap two_build_map() {
    ScriptMap map;
    map.buildId = "0123456789abcdef";
    ScriptMapModule a;
    a.file = "scripts/a.js";
    a.functions = {{"go", "go", 1, 1, 2}};
    map.modules = {a};
    return map;
}
}  // namespace

TEST_CASE("script.symbolicate: a trace that alternates builds A, B, A resolves the frames of A only") {
    const ScriptMap map = two_build_map();
    const std::string frame = "    at go (<null>:0:1)\n";
    const std::string a = "script build 0123456789abcdef\n", b = "script build ffffffffffffffff\n";
    auto r = symbolicate_trace(map, a + frame + b + frame + a + frame);
    REQUIRE(r.ok());
    REQUIRE((*r)["frames"].size() == 3);
    CHECK((*r)["frames"][0]["status"] == "resolved");
    CHECK((*r)["frames"][1]["status"] == "otherBuild");
    CHECK((*r)["frames"][2]["status"] == "resolved");
    CHECK((*r)["resolved"] == 2);
    CHECK((*r)["otherBuild"] == 1);
    CHECK((*r)["build"]["traceBuilds"].size() == 2);
    // The note names the map to use for the frame of the other build.
    CHECK((*r)["frames"][1]["note"].get<std::string>().find("ffffffffffffffff") != std::string::npos);
}

TEST_CASE("script.symbolicate: frames before the first build line are read with the map") {
    const ScriptMap map = two_build_map();
    const std::string frame = "    at go (<null>:0:1)\n";
    auto r = symbolicate_trace(map, frame + "script build ffffffffffffffff\n" + frame +
                                        "script build 0123456789abcdef\n" + frame);
    REQUIRE(r.ok());
    REQUIRE((*r)["frames"].size() == 3);
    CHECK((*r)["frames"][0]["status"] == "resolved");
    CHECK((*r)["frames"][1]["status"] == "otherBuild");
    CHECK((*r)["frames"][2]["status"] == "resolved");
}

TEST_CASE("script.symbolicate: a trace of a build that is not the map's is refused with the map to pass") {
    const ScriptMap map = two_build_map();
    auto r = symbolicate_trace(map, "script build ffffffffffffffff\n    at go (<null>:0:1)\n");
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("no map for this build") != std::string::npos);
    CHECK(r.error().message.find("ffffffffffffffff") != std::string::npos);
    CHECK(r.error().hint.find("ffffffffffffffff") != std::string::npos);
    CHECK(r.error().hint.find("scriptMap") != std::string::npos);
    // A log of several builds, none the map's: every build's frames are other runs, and the map still refuses.
    auto many = symbolicate_trace(
        map, "script build ffffffffffffffff\n    at go (<null>:0:1)\nscript build eeeeeeeeeeeeeeee\n");
    REQUIRE_FALSE(many.ok());
}

TEST_CASE("script.symbolicate: a line names one build, the first valid marker, in the list and in the segments") {
    const ScriptMap map = two_build_map();
    const std::string frame = "    at go (<null>:0:1)\n";
    // Two markers on one line: only the first counts, for the list of builds and for the frames that follow.
    auto r = symbolicate_trace(map, "script build ffffffffffffffff script build 0123456789abcdef\n" + frame +
                                        "script build 0123456789abcdef\n" + frame);
    REQUIRE(r.ok());
    CHECK((*r)["build"]["traceBuilds"].size() == 2);  // ffff... and 0123...: the second marker of line 1 adds nothing
    CHECK((*r)["frames"][0]["status"] == "otherBuild");
    CHECK((*r)["frames"][1]["status"] == "resolved");
    // A marker of the wrong length is skipped and the next valid one on the line counts, in both places.
    auto s = symbolicate_trace(map, "script build 12 script build ffffffffffffffff\n" + frame +
                                        "script build 0123456789abcdef\n" + frame);
    REQUIRE(s.ok());
    CHECK((*s)["build"]["traceBuilds"].size() == 2);
    CHECK((*s)["frames"][0]["status"] == "otherBuild");
}

TEST_CASE("script.symbolicate: the probable note names the modules the map does not list") {
    ScriptMap map = two_build_map();
    ScriptMapModule b;
    b.file = "scripts/unread.js";
    b.analysed = false;
    map.modules.push_back(b);
    map.keptDebugInfo = {"scripts/lazy.js"};
    auto r = symbolicate_trace(map, "    at go (<null>:0:1)\n");
    REQUIRE(r.ok());
    const std::string note = (*r)["frames"][0]["note"].get<std::string>();
    CHECK(note.find("scripts/unread.js") != std::string::npos);
    CHECK(note.find("scripts/lazy.js") != std::string::npos);
    CHECK(note.find("scripts/a.js") == std::string::npos);
}
