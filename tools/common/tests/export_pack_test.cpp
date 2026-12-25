// `--release` desktop exports: the whole game in one game.pak (fa/core/pack.h), scripts as bytecode, and the files no game reads
// (README.md...) left out of every export.
#include <doctest.h>

#include <algorithm>
#include <filesystem>
#include <functional>

#include "fa/core/compress.h"
#include "fa/core/fs.h"
#include "fa/core/pack.h"
#include "fa/runtime/replication.h"
#include "fa/scene/state_hash.h"
#include "fa/script/bytecode.h"
#include "fa/tooling/export.h"
#include "fa/tooling/load_order.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/setup.h"
#include "test_helpers.h"

#ifdef _WIN32
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#endif

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

// The Windows build running under Wine (the MinGW CI job), where fs::file_in_use probes with an exclusive open.
bool running_under_wine() {
#ifdef _WIN32
    const HMODULE ntdll = GetModuleHandleW(L"ntdll.dll");
    return ntdll && GetProcAddress(ntdll, "wine_get_version") != nullptr;
#else
    return false;
#endif
}

bool has(const std::vector<std::string>& v, const std::string& s) {
    return std::find(v.begin(), v.end(), s) != v.end();
}

std::string make_fake_player(const testing::TempDir& tmp) {
    std::string p = tmp.sub("fake_player/factoria_player");
    testing::write_all(p, testing::fake_player_script());
    return p;
}

// A project made from `tpl`, with a README.md deeper in the tree (a credits file a game may load).
std::string make_project(const testing::TempDir& tmp, const std::string& tpl = "2d-platformer") {
    std::string dir = tmp.sub("proj");
    ScaffoldOptions so;
    so.name = "Pack Test";
    so.id = "com.example.packtest";
    auto r = create_project(dir, tpl, so);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    testing::write_all(stdfs::path(dir) / "data" / "README.md", "credits the game shows");
    testing::write_all(stdfs::path(dir) / ".factoria" / "cache.bin", "x");
    testing::write_all(stdfs::path(dir) / "ENGINE_FEEDBACK.archive.json",
                       "{}");  // the feedback archive is not shipped either
    return dir;
}

ExportOptions options_for(const testing::TempDir& tmp, const std::string& proj, const char* platform, bool release) {
    ExportOptions o;
    o.projectDir = proj;
    o.platform = platform;
    o.outDir = tmp.sub("out");
    o.playerBinary = make_fake_player(tmp);
    o.release = release;
    return o;
}

// Where a desktop export puts the game's data: <root>/game.pak or <root>/<app>/Contents/Resources/game.pak
std::string pack_dir(const std::string& root, const std::string& platform) {
    return platform == "macos" ? root + "/Pack Test.app/Contents/Resources" : root;
}

std::vector<std::string> files_below(const stdfs::path& root) {
    std::vector<std::string> out;
    for (const auto& e : stdfs::recursive_directory_iterator(root))
        if (e.is_regular_file()) out.push_back(stdfs::relative(e.path(), root).generic_string());
    return out;
}

void set_bytecode_setting(const std::string& proj, bool on) {
    const stdfs::path file = stdfs::path(proj) / "factoria.json";
    auto j = parse_json(testing::read_all(file), "factoria.json");
    REQUIRE(j.ok());
    (*j)["export"]["scriptBytecode"] = on;
    testing::write_all(file, j->dump(2));
}

}  // namespace

TEST_CASE("export --release: a desktop game is one game.pak, with no loose scripts and no README.md") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);

    for (const char* platformName : {"linux", "windows", "macos"}) {
        const std::string platform = platformName;
        CAPTURE(platform);
        auto r = export_project(options_for(tmp, proj, platformName, true));
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        const ExportReport& rep = r.value();
        const std::string root = tmp.sub("out/pack-test-" + platform);
        const std::string where = pack_dir(root, platform);

        // On disk: the executable, the notices and game.pak. No game/ folder, no .js, no README.md, nothing of the project.
        const auto onDisk = files_below(root);
        CHECK(stdfs::exists(where + "/game.pak"));
        CHECK_FALSE(stdfs::exists(where + "/game"));
        for (const std::string& f : onDisk) {
            INFO("loose file: ", f);
            CHECK(stdfs::path(f).extension() != ".js");
            CHECK(stdfs::path(f).filename() != "README.md");
            CHECK(f.find("scenes/") == std::string::npos);
        }
        CHECK(has(rep.files, platform == "macos" ? "Pack Test.app/Contents/Resources/game.pak" : "game.pak"));
        CHECK(rep.pack == "game.pak");

        // In the pack: the game, scripts as bytecode, the data file with the README's name (deeper than the top level) included.
        auto pack = PackReader::open(where + "/game.pak");
        REQUIRE_MESSAGE(pack.ok(), (pack.ok() ? "" : pack.error().to_string()));
        const PackReader& p = *pack.value();
        CHECK(p.is_release());  // `--release`: the player runs only this pack (PackFlags)
        CHECK(p.contains("factoria.json"));
        CHECK(p.contains("scenes/main.scene.json"));
        CHECK(p.contains("data/README.md"));
        // The hash a match compares is the project's own, though the pack holds compiled scripts.
        auto hash = p.read(net::kDataHashFile);
        REQUIRE(hash.ok());
        CHECK(std::string(hash->begin(), hash->end()) ==
              state_hash_hex(net::project_folder_data_hash(stdfs::path(proj))));
        CHECK_FALSE(p.contains("README.md"));
        CHECK_FALSE(p.contains("AGENTS.md"));
        CHECK_FALSE(p.contains("ENGINE_FEEDBACK.json"));
        CHECK_FALSE(p.contains("ENGINE_FEEDBACK.archive.json"));
        CHECK(p.list(".factoria", true).empty());
        CHECK(p.list("tests", true).empty());
        CHECK(p.list("tools", true).empty());
        const auto scripts = p.list("scripts", true);
        REQUIRE_FALSE(scripts.empty());
        for (const std::string& s : scripts) {
            INFO("script: ", s);
            auto data = p.read(s);
            REQUIRE(data.ok());
            CHECK(is_script_bytecode(std::string_view(reinterpret_cast<const char*>(data->data()), data->size())));
        }
        CHECK(rep.packed.size() == p.file_count());
        CHECK(has(rep.packed, "scenes/main.scene.json"));

        const Json j = rep.to_json();
        CHECK(j["pack"] == "game.pak");
        CHECK(j["packed"].size() == p.file_count());
        bool mentionsPack = false;
        for (const auto& step : rep.nextSteps)
            mentionsPack = mentionsPack || step.find("game.pak") != std::string::npos;
        CHECK(mentionsPack);
        // The pack stays when the same game is exported again (the folder was written by an export, so it is replaced). The
        // reader lets go of it first: a mapped pack cannot be replaced on Windows (FA_FS_WINDOWS_RULES=1 says so here too).
        pack.value().reset();
        CHECK(export_project(options_for(tmp, proj, platformName, true)).ok());
    }
    // The project itself is untouched.
    CHECK(stdfs::exists(stdfs::path(proj) / "README.md"));
    CHECK(testing::read_all(stdfs::path(proj) / "scripts" / "player.js").find("export default") != std::string::npos);
}

TEST_CASE(
    "export --release: the files a glob import names are packed, and the compiled script reads them from game.pak") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    testing::write_all(stdfs::path(proj) / "data" / "tables" / "one.json", "{\"n\": 1}");
    testing::write_all(stdfs::path(proj) / "data" / "tables" / "two.json", "{\"n\": 2}");
    testing::write_all(stdfs::path(proj) / "scripts" / "tables.js",
                       "import tables from \"../data/tables/*.json\";\nexport const names = Object.keys(tables);\n");
    auto r = export_project(options_for(tmp, proj, "linux", true));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    auto pack = PackReader::open(tmp.sub("out/pack-test-linux/game.pak"));
    REQUIRE(pack.ok());
    const PackReader& p = *pack.value();
    CHECK(p.contains("data/tables/one.json"));
    CHECK(p.contains("data/tables/two.json"));
    CHECK(p.list("data/tables", false).size() == 2);  // what the glob import lists at run time
    auto script = p.read("scripts/tables.js");
    REQUIRE(script.ok());
    CHECK(is_script_bytecode(std::string_view(reinterpret_cast<const char*>(script->data()), script->size())));
}

TEST_CASE("export --release: export.scriptBytecode false packs the scripts as the source they are") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    set_bytecode_setting(proj, false);
    auto r = export_project(options_for(tmp, proj, "linux", true));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    auto pack = PackReader::open(tmp.sub("out/pack-test-linux/game.pak"));
    REQUIRE(pack.ok());
    auto data = pack.value()->read("scripts/player.js");
    REQUIRE(data.ok());
    const std::string text(data->begin(), data->end());
    CHECK_FALSE(is_script_bytecode(text));
    CHECK(text == testing::read_all(stdfs::path(proj) / "scripts" / "player.js"));
    bool mentionsSource = false;
    for (const auto& step : r->nextSteps)
        mentionsSource = mentionsSource || step.find("scripts as source") != std::string::npos;
    CHECK(mentionsSource);
}

TEST_CASE(
    "export --release: a script that does not compile is packed as source, with a warning that names file and line") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    testing::write_all(stdfs::path(proj) / "scripts" / "broken.js", "export const ok = 1;\nconst = ;\n");
    auto r = export_project(options_for(tmp, proj, "windows", true));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    bool warned = false;
    for (const auto& w : r->warnings)
        if (w.find("scripts/broken.js:2") != std::string::npos && w.find("packed as plain source") != std::string::npos)
            warned = true;
    CHECK(warned);
    auto pack = PackReader::open(tmp.sub("out/pack-test-windows/game.pak"));
    REQUIRE(pack.ok());
    auto broken = pack.value()->read("scripts/broken.js");
    REQUIRE(broken.ok());
    CHECK(std::string(broken->begin(), broken->end()) == "export const ok = 1;\nconst = ;\n");
    auto fine = pack.value()->read("scripts/player.js");
    REQUIRE(fine.ok());
    CHECK(is_script_bytecode(std::string_view(reinterpret_cast<const char*>(fine->data()), fine->size())));
}

TEST_CASE("export: without --release a desktop game is still a game/ folder of loose files") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    auto r = export_project(options_for(tmp, proj, "linux", false));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    const std::string game = tmp.sub("out/pack-test-linux/game");
    CHECK_FALSE(stdfs::exists(tmp.sub("out/pack-test-linux/game.pak")));  // so no pack carries the release mark
    CHECK(stdfs::exists(game + "/scripts/player.js"));
    CHECK(testing::read_all(game + "/scripts/player.js") ==
          testing::read_all(stdfs::path(proj) / "scripts" / "player.js"));
    CHECK(r->pack.empty());
    CHECK_FALSE(r->to_json().contains("pack"));
}

TEST_CASE("export: the project's own README.md is not part of any export, a README.md deeper in the project is") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    testing::write_all(stdfs::path(proj) / "Readme.MD", "other capitalization");
    auto r = export_project(options_for(tmp, proj, "windows", false));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    const std::string game = tmp.sub("out/pack-test-windows/game");
    CHECK_FALSE(stdfs::exists(game + "/README.md"));
    CHECK_FALSE(stdfs::exists(game + "/Readme.MD"));
    CHECK(stdfs::exists(game + "/data/README.md"));
}

TEST_CASE("export: REVIEW.md (the note the AI reviewers read first) is not part of any export") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    testing::write_all(stdfs::path(proj) / "REVIEW.md", "# How to play\n");
    auto r = export_project(options_for(tmp, proj, "windows", false));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    CHECK_FALSE(stdfs::exists(tmp.sub("out/pack-test-windows/game") + "/REVIEW.md"));
}

TEST_CASE("export: DESIGN.md (the look of the game, read by ui.lint) is not part of any export") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    testing::write_all(stdfs::path(proj) / "DESIGN.md", "# Design\n\n## UI\n");
    auto r = export_project(options_for(tmp, proj, "windows", false));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    CHECK_FALSE(stdfs::exists(tmp.sub("out/pack-test-windows/game") + "/DESIGN.md"));
}

TEST_CASE("export: the development files are left out whatever their case (Windows and macOS open them as one file)") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    for (const char* name : {"Design.MD", "readme.md", "Agents.md", "Claude.MD", "Review.md", "JSConfig.json"})
        testing::write_all(stdfs::path(proj) / name, "x\n");
    auto r = export_project(options_for(tmp, proj, "windows", false));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    const std::string game = tmp.sub("out/pack-test-windows/game");
    for (const char* name : {"Design.MD", "readme.md", "Agents.md", "Claude.MD", "Review.md", "JSConfig.json"})
        CHECK_MESSAGE(!stdfs::exists(stdfs::path(game) / name), name);
}

TEST_CASE("export: a shipped script that calls a command of a tool module is warned about, one that does not is not") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    const stdfs::path dir(proj);
    testing::write_all(dir / "tools" / "scatter_gems.js",
                       "export default { name: \"scatter_gems\", summary: \"x\", run() { return {}; } };\n");
    testing::write_all(dir / "tools" / "other_file.js",  // the command is named by `name`, not by the file
                       "export default { name: \"renamed\", summary: \"x\", run() { return {}; } };\n");
    // In a subfolder (the engine loads tools/ recursively), with a `name` before the default export that is not the
    // tool's, and a name the engine cleans ("make-path" registers project.make_path).
    testing::write_all(dir / "tools" / "level" / "paths.js",
                       "const opts = { name: \"helper\" };\n"
                       "export default {\n  name : 'make-path',\n  summary: \"x\",\n  run() { return {}; },\n};\n");
    testing::write_all(dir / "tools" / "no_default.js", "export function f() {}\n");  // registers nothing
    testing::write_all(
        dir / "scripts" / "uses_tool.js",
        "fa.call(\"project.scatter_gems\", {});\nfa.call('project.renamed', {});\n"
        "fa . call ( \"project.make_path\" );\n"
        "fa.call(\"project.scatter_gems\", {});\nfa.call(\"project.info\", {});\nfa.call(\"scene.list_entities\");\n");
    testing::write_all(dir / "scripts" / "no_tool.js", "fa.call(\"scene.list_entities\");\n");
    auto r = export_project(options_for(tmp, proj, "linux", false));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    int scatter = 0, renamed = 0, nested = 0, other = 0;
    for (const std::string& w : r->warnings) {
        if (w.find("scripts/uses_tool.js:1 calls project.scatter_gems, the command of tools/scatter_gems.js") == 0)
            ++scatter;
        if (w.find("scripts/uses_tool.js:2 calls project.renamed, the command of tools/other_file.js") == 0) ++renamed;
        if (w.find("scripts/uses_tool.js:3 calls project.make_path, the command of tools/level/paths.js") == 0)
            ++nested;
        for (const char* never : {"project.info", "no_tool.js", "project.helper", "project.no_default"})
            if (w.find(never) != std::string::npos) ++other;
    }
    CHECK(scatter == 1);  // once per script and command
    CHECK(renamed == 1);
    CHECK(nested == 1);
    CHECK(other == 0);
    for (const std::string& w : r->warnings)
        if (w.find("scatter_gems") != std::string::npos) CHECK(w.find("move what the game needs") != std::string::npos);
}

TEST_CASE("export.exclude: the files and folders it names are in neither the game folder nor game.pak") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    testing::write_all(stdfs::path(proj) / "store" / "capsule.png", "x");
    testing::write_all(stdfs::path(proj) / "levels" / "draft" / "a.json", "{}");
    testing::write_all(stdfs::path(proj) / "data" / "keep.txt", "keep");
    testing::write_all(stdfs::path(proj) / "data" / "notes.psd", "x");
    const stdfs::path file = stdfs::path(proj) / "factoria.json";
    auto j = parse_json(testing::read_all(file), "factoria.json");
    REQUIRE(j.ok());
    (*j)["export"]["exclude"] = Json::array({"store/**", "levels", "**/*.psd"});
    testing::write_all(file, j->dump(2));

    // The game folder.
    auto folder = export_project(options_for(tmp, proj, "linux", false));
    REQUIRE_MESSAGE(folder.ok(), (folder.ok() ? "" : folder.error().to_string()));
    const std::string root = tmp.sub("out/pack-test-linux");
    CHECK(stdfs::exists(root + "/game/data/keep.txt"));
    CHECK_FALSE(stdfs::exists(root + "/game/store/capsule.png"));
    CHECK_FALSE(stdfs::exists(root + "/game/levels"));
    CHECK_FALSE(stdfs::exists(root + "/game/data/notes.psd"));

    // game.pak.
    auto release = export_project(options_for(tmp, proj, "linux", true));
    REQUIRE_MESSAGE(release.ok(), (release.ok() ? "" : release.error().to_string()));
    auto pack = PackReader::open(root + "/game.pak");
    REQUIRE(pack.ok());
    CHECK(pack.value()->contains("data/keep.txt"));
    CHECK_FALSE(pack.value()->contains("store/capsule.png"));
    CHECK_FALSE(pack.value()->contains("levels/draft/a.json"));
    CHECK_FALSE(pack.value()->contains("data/notes.psd"));
    CHECK(stdfs::exists(stdfs::path(proj) / "store" / "capsule.png"));  // the project itself is untouched
}

TEST_CASE("export --release: game.pak follows the recorded first-use order, main scene first, and the report says so") {
    testing::TempDir tmp;
    testing::ScratchShareHome home;
    const std::string proj = make_project(tmp);
    // Without a recorded order the pack goes by path, and the report says how to record one.
    auto byPath = export_project(options_for(tmp, proj, "linux", true));
    REQUIRE_MESSAGE(byPath.ok(), (byPath.ok() ? "" : byPath.error().to_string()));
    CHECK(byPath->to_json()["packStats"]["order"] == "path");
    CHECK(byPath->to_json()["packStats"]["orderedFiles"] == 0);
    bool explains = false;
    for (const std::string& line : byPath->size_lines())
        explains = explains || line.find("Pack order: by path") != std::string::npos;
    CHECK(explains);

    // A session recorded a menu scene first, then the main scene, and the start-up reads after them (a file the export
    // does not ship is in it too).
    LoadOrder seen;
    seen.push_back(SceneFiles{"scenes/menu.scene.json", {"data/README.md"}});
    seen.push_back(SceneFiles{LoadTrace::kStartupScene, {"factoria.json"}});
    seen.push_back(SceneFiles{"scenes/main.scene.json", {"scripts/player.js", "scenes/main.scene.json", "README.md"}});
    auto rec = record_load_order(stdfs::path(proj), seen);
    REQUIRE_MESSAGE(rec.ok(), (rec.ok() ? "" : rec.error().to_string()));

    auto r = export_project(options_for(tmp, proj, "linux", true));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    const Json stats = r->to_json()["packStats"];
    CHECK(stats["order"] == "firstUse");
    CHECK(stats["orderedFiles"] == 4);
    CHECK(stats["bytes"].get<std::uint64_t>() > 0);
    CHECK(stats["fileBytes"].get<std::uint64_t>() > 0);
    REQUIRE(stats["codecs"].is_array());
    REQUIRE_FALSE(stats["codecs"].empty());
    std::uint64_t codecFiles = 0;
    for (const Json& c : stats["codecs"]) codecFiles += c["files"].get<std::uint64_t>();
    CHECK(codecFiles == r->packed.size());
    bool named = false;
    for (const std::string& line : r->size_lines())
        named = named || (line.find("Pack order: first use in play sessions for 4 of") != std::string::npos);
    CHECK(named);

    auto pack = PackReader::open(tmp.sub("out/pack-test-linux/game.pak"));
    REQUIRE(pack.ok());
    const std::vector<std::string> order = pack.value()->data_order();
    REQUIRE(order.size() >= 4);
    CHECK(order[0] == "factoria.json");           // what the game reads before its first scene
    CHECK(order[1] == "scenes/main.scene.json");  // then the main scene's group, its scene file at the front
    CHECK(order[2] == "scripts/player.js");
    CHECK(order[3] == "data/README.md");         // then the other scene's files
    CHECK(pack.value()->format_version() == 3);  // a release export signs by default (export.protect.sign)
    pack.value().reset();  // a mapped pack cannot be replaced on Windows: the reader lets go before the next export

    // useLoadOrder false: by path again, with the order still recorded.
    const stdfs::path file = stdfs::path(proj) / "factoria.json";
    auto j = parse_json(testing::read_all(file), "factoria.json");
    REQUIRE(j.ok());
    (*j)["export"]["pack"]["useLoadOrder"] = false;
    testing::write_all(file, j->dump(2));
    auto off = export_project(options_for(tmp, proj, "linux", true));
    REQUIRE_MESSAGE(off.ok(), (off.ok() ? "" : off.error().to_string()));
    CHECK(off->to_json()["packStats"]["order"] == "path");
}

TEST_CASE("export: over a game that is running from the folder, it deletes nothing and says to close the game") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    // Windows refuses to delete an open file; FA_FS_WINDOWS_RULES gives macOS and Linux the same rule (a no-op on Windows).
    const bool rulesBefore = fs::windows_rules();
    fs::set_windows_rules(true);
    struct Restore {
        bool on;
        ~Restore() { fs::set_windows_rules(on); }
    } restore{rulesBefore};

    REQUIRE(export_project(options_for(tmp, proj, "linux", true)).ok());
    const stdfs::path root = tmp.sub("out/pack-test-linux");
    const std::vector<std::string> before = files_below(root);
    REQUIRE_FALSE(before.empty());
    const std::string pakBefore = testing::read_all(root / "game.pak");

    // The player reads its pack mapped: Windows refuses to delete a mapped file, so the export deletes nothing.
    {
        auto running = PackReader::open(root / "game.pak", PackOpenOptions{true});  // the game is running
        REQUIRE(running.ok());
        CHECK(fs::find_file_in_use(root) == root / "game.pak");
        auto r = export_project(options_for(tmp, proj, "linux", true));
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("is open in another program (the game running from") != std::string::npos);
        CHECK(r.error().message.find("game.pak' is open") != std::string::npos);  // names the file
        CHECK(r.error().message.find("close it and export again") != std::string::npos);
        CHECK(r.error().hint.find("Nothing was deleted") != std::string::npos);
        CHECK(files_below(root) == before);  // the old export is all there
        CHECK(testing::read_all(root / "game.pak") == pakBefore);
        CHECK(running.value()->read("factoria.json").ok());
    }
    // A pack read without mapping shares delete: Windows (MSVC's remove deletes with POSIX semantics) deletes it under
    // the reader, which reads on from the file that has no name any more, and the export writes a new one. Under Wine
    // the probe is an exclusive open, which this handle fails too.
    {
        auto running = PackReader::open(root / "game.pak", PackOpenOptions{false});
        REQUIRE(running.ok());
        if (running_under_wine()) {
            CHECK(fs::find_file_in_use(root) == root / "game.pak");
            CHECK_FALSE(export_project(options_for(tmp, proj, "linux", true)).ok());
            CHECK(files_below(root) == before);
        } else {
            CHECK(fs::find_file_in_use(root).empty());
            auto r = export_project(options_for(tmp, proj, "linux", true));
            REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
            CHECK(stdfs::is_regular_file(root / "game.pak"));
            CHECK(fs::find_file_in_use(root).empty());  // the new pack is not the one the reader holds
        }
        CHECK(running.value()->read("factoria.json").ok());
    }
    // The game quits: the export goes through.
    CHECK(fs::find_file_in_use(root).empty());
    auto again = export_project(options_for(tmp, proj, "linux", true));
    REQUIRE_MESSAGE(again.ok(), (again.ok() ? "" : again.error().to_string()));
}

TEST_CASE("export --release: a damaged load-order.json is a warning and the pack goes by path") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    testing::write_all(load_order_file(stdfs::path(proj)), "{ damaged");
    auto r = export_project(options_for(tmp, proj, "linux", true));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    CHECK(r->to_json()["packStats"]["order"] == "path");
    bool warned = false;
    for (const std::string& w : r->warnings) warned = warned || (w.find("load-order.json") != std::string::npos);
    CHECK(warned);
}

TEST_CASE("export --release: export.pack.codecs picks the codec of an extension, the rest keep their default") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    testing::write_all(stdfs::path(proj) / "data" / "big.json", std::string(200000, 'a'));
    testing::write_all(stdfs::path(proj) / "data" / "big.txt", std::string(200000, 'b'));
    const stdfs::path file = stdfs::path(proj) / "factoria.json";
    auto j = parse_json(testing::read_all(file), "factoria.json");
    REQUIRE(j.ok());
    (*j)["export"]["pack"]["codecs"] = Json::object({{".txt", "store"}});
    testing::write_all(file, j->dump(2));
    auto r = export_project(options_for(tmp, proj, "linux", true));
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    for (const std::string& w : r->warnings) CHECK_MESSAGE(w.find("could not be compressed") == std::string::npos, w);
    auto pack = PackReader::open(tmp.sub("out/pack-test-linux/game.pak"));
    REQUIRE(pack.ok());
    CHECK(pack.value()->codec_of("data/big.json") == Codec::Lz4);   // the default of .json
    CHECK(pack.value()->codec_of("data/big.txt") == Codec::Store);  // overridden (zstd by default)
    auto big = pack.value()->read("data/big.json");
    REQUIRE(big.ok());
    CHECK(big->size() == 200000);
    CHECK(r->packBytes < r->packFileBytes);  // 400 KB of repeated bytes pack small
}

TEST_CASE(
    "export --release: export.pack.codec and directStorage choose gdeflate, files stored by default stay stored") {
    // {codec, directStorage, platform, the codec of data/big.json, of data/big.txt, of data/raw.bin}
    struct Case {
        const char* codec;
        bool directStorage;
        const char* platform;
        Codec json, txt;
    };
    const Case cases[] = {
        {"auto", false, "windows", Codec::Lz4, Codec::Zstd},  // today's choice
        {"auto", true, "linux", Codec::Lz4, Codec::Zstd},     // the option only matters on Windows
        {"auto", true, "windows", Codec::GDeflate, Codec::GDeflate},
        {"gdeflate", false, "linux", Codec::GDeflate, Codec::GDeflate},
        {"zstd", false, "linux", Codec::Zstd, Codec::Zstd},
        {"lz4", false, "windows", Codec::Lz4, Codec::Lz4},
    };
    for (const Case& c : cases) {
        CAPTURE(c.codec);
        CAPTURE(c.directStorage);
        CAPTURE(c.platform);
        testing::TempDir tmp;
        const std::string proj = make_project(tmp);
        testing::write_all(stdfs::path(proj) / "data" / "big.json", std::string(200000, 'a'));
        testing::write_all(stdfs::path(proj) / "data" / "big.txt", std::string(200000, 'b'));
        testing::write_all(stdfs::path(proj) / "data" / "keep.dat", std::string(200000, 'c'));
        testing::write_all(stdfs::path(proj) / "data" / "pic.png", std::string(200000, 'd'));  // stored by default
        const stdfs::path file = stdfs::path(proj) / "factoria.json";
        auto j = parse_json(testing::read_all(file), "factoria.json");
        REQUIRE(j.ok());
        (*j)["export"]["pack"]["codec"] = c.codec;
        (*j)["export"]["pack"]["directStorage"] = c.directStorage;
        (*j)["export"]["pack"]["codecs"] = Json::object({{".dat", "store"}});
        testing::write_all(file, j->dump(2));
        SetupContext setup;  // no DirectStorage DLLs installed: the case after this one covers them
        setup.home = tmp.sub("fhome");
        ExportOptions o = options_for(tmp, proj, c.platform, true);
        o.setup = &setup;
        auto r = export_project(o);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        const std::string dir = std::string(c.platform) == "windows" ? "pack-test-windows" : "pack-test-linux";
        auto pack = PackReader::open(tmp.sub("out/" + dir + "/game.pak"));
        REQUIRE(pack.ok());
        CHECK(pack.value()->codec_of("data/big.json") == c.json);
        CHECK(pack.value()->codec_of("data/big.txt") == c.txt);
        CHECK(pack.value()->codec_of("data/keep.dat") == Codec::Store);  // an extension named in codecs wins
        CHECK(pack.value()->codec_of("data/pic.png") == Codec::Store);   // stored by default
        auto big = pack.value()->read("data/big.txt");
        REQUIRE(big.ok());
        CHECK(big->size() == 200000);
        CHECK(r->packBytes < r->packFileBytes);
    }
}

TEST_CASE(
    "export --release for Windows with export.pack.directStorage ships the DirectStorage DLLs, or says how to get "
    "them") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    const stdfs::path file = stdfs::path(proj) / "factoria.json";
    auto j = parse_json(testing::read_all(file), "factoria.json");
    REQUIRE(j.ok());
    (*j)["export"]["pack"]["directStorage"] = true;
    testing::write_all(file, j->dump(2));
    SetupContext setup;
    setup.home = tmp.sub("fhome");
    const stdfs::path out = tmp.path / "out" / "pack-test-windows";
    auto has_warning = [](const ExportReport& r) {
        return std::any_of(r.warnings.begin(), r.warnings.end(), [](const std::string& w) {
            return w.find("factoria setup directstorage") != std::string::npos;
        });
    };

    // Not installed: the export succeeds without them and the warning names the command that installs them.
    ExportOptions o = options_for(tmp, proj, "windows", true);
    o.setup = &setup;
    auto missing = export_project(o);
    REQUIRE_MESSAGE(missing.ok(), (missing.ok() ? "" : missing.error().to_string()));
    CHECK(has_warning(missing.value()));
    CHECK_FALSE(stdfs::exists(out / "dstorage.dll"));
    CHECK(stdfs::exists(out / "game.pak"));

    // Installed (fake DLLs where `setup directstorage` puts them): both are copied next to the executable.
    const stdfs::path installed = fs::path_from_utf8(directstorage_install_dir(setup));
    testing::write_all(installed / "dstorage.dll", "fake dstorage");
    testing::write_all(installed / "dstoragecore.dll", "fake dstoragecore");
    REQUIRE(installed_directstorage_dir(setup) == fs::path_to_utf8(installed));
    auto shipped = export_project(o);
    REQUIRE_MESSAGE(shipped.ok(), (shipped.ok() ? "" : shipped.error().to_string()));
    CHECK_FALSE(has_warning(shipped.value()));
    CHECK(testing::read_all(out / "dstorage.dll") == "fake dstorage");
    CHECK(testing::read_all(out / "dstoragecore.dll") == "fake dstoragecore");

    // Only a Windows release export with the option on: not a folder export, not another platform.
    ExportOptions debug = options_for(tmp, proj, "windows", false);
    debug.outDir = tmp.sub("out-debug");
    debug.setup = &setup;
    REQUIRE(export_project(debug).ok());
    CHECK_FALSE(stdfs::exists(tmp.path / "out-debug" / "pack-test-windows" / "dstorage.dll"));
    CHECK(stdfs::exists(tmp.path / "out-debug" / "pack-test-windows"));
    ExportOptions forLinux = options_for(tmp, proj, "linux", true);
    forLinux.setup = &setup;
    REQUIRE(export_project(forLinux).ok());
    CHECK_FALSE(stdfs::exists(tmp.path / "out" / "pack-test-linux" / "dstorage.dll"));
}

namespace {

// Puts every file of vendor SDK `id` where `setup <id>` would, with fake content (the DLLs and the license texts).
void fake_install_vendor_sdk(const SetupContext& setup, const std::string& id) {
    const VendorSdk* sdk = find_vendor_sdk(id);
    REQUIRE(sdk != nullptr);
    const stdfs::path dir = fs::path_from_utf8(vendor_sdk_install_dir(setup, *sdk));
    for (int i = 0; i < sdk->fileCount; ++i) {
        const std::string name = vendor_sdk_file_name(sdk->files[i]);
        testing::write_all(dir / fs::path_from_utf8(name), "fake " + name);
    }
    REQUIRE_FALSE(installed_vendor_sdk_dir(setup, *sdk).empty());
}

void set_factoria_json(const std::string& proj, const std::function<void(Json&)>& edit) {
    const stdfs::path file = stdfs::path(proj) / "factoria.json";
    auto j = parse_json(testing::read_all(file), "factoria.json");
    REQUIRE(j.ok());
    edit(*j);
    testing::write_all(file, j->dump(2));
}

bool mentions(const std::vector<std::string>& lines, const std::string& text) {
    return std::any_of(lines.begin(), lines.end(),
                       [&](const std::string& l) { return l.find(text) != std::string::npos; });
}

}  // namespace

TEST_CASE(
    "export for Windows with export.pack.vendorSdks: auto ships the installed SDKs the project uses, with licenses") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    set_factoria_json(proj, [](Json& j) { j["render"]["upscaler"]["mode"] = "dlss"; });
    SetupContext setup;
    setup.home = tmp.sub("fhome");
    setup.verifyVendorSdkFiles = false;  // the DLLs here are fake: their hashes are not the pinned ones (tested below)
    const stdfs::path out = tmp.path / "out" / "pack-test-windows";
    ExportOptions o = options_for(tmp, proj, "windows", true);
    o.setup = &setup;

    // The project asks for DLSS and nothing is installed: the export works, says which SDK it left out and how to get it.
    auto missing = export_project(o);
    REQUIRE_MESSAGE(missing.ok(), (missing.ok() ? "" : missing.error().to_string()));
    CHECK_FALSE(stdfs::exists(out / "sl.interposer.dll"));
    CHECK_FALSE(stdfs::exists(out / "licenses"));
    CHECK(mentions(missing->nextSteps, "factoria setup streamline"));
    CHECK_FALSE(mentions(missing->warnings, "streamline"));  // an info line, not a warning

    // Installed: the DLLs sit next to the executable, the license texts in licenses/streamline/, NVIDIA's obligations are
    // in the next steps. XeSS is installed too, but the project does not use it: not shipped.
    fake_install_vendor_sdk(setup, "streamline");
    fake_install_vendor_sdk(setup, "xess");
    auto shipped = export_project(o);
    REQUIRE_MESSAGE(shipped.ok(), (shipped.ok() ? "" : shipped.error().to_string()));
    CHECK(testing::read_all(out / "sl.interposer.dll") == "fake sl.interposer.dll");
    CHECK(testing::read_all(out / "nvngx_dlss.dll") == "fake nvngx_dlss.dll");
    CHECK(stdfs::exists(out / "licenses" / "streamline" / "sl.license.txt"));
    CHECK_FALSE(stdfs::exists(out / "sl.license.txt"));  // licenses stay out of the executable's folder
    CHECK_FALSE(stdfs::exists(out / "sl_nvperf.dll"));
    CHECK_FALSE(stdfs::exists(out / "libxess.dll"));
    CHECK_FALSE(stdfs::exists(out / "licenses" / "xess"));
    CHECK(mentions(shipped->nextSteps, "notify NVIDIA"));
    CHECK(mentions(shipped->nextSteps, "licenses/streamline"));
    CHECK_FALSE(mentions(shipped->nextSteps, "Not shipped"));
    CHECK(has(shipped->files, "licenses/streamline/sl.license.txt"));
    CHECK(has(shipped->files, "sl.interposer.dll"));

    // A folder export (no --release) ships them too: they are the game's libraries, not part of the pack.
    ExportOptions folder = options_for(tmp, proj, "windows", false);
    folder.outDir = tmp.sub("out-folder");
    folder.setup = &setup;
    REQUIRE(export_project(folder).ok());
    CHECK(stdfs::exists(tmp.path / "out-folder" / "pack-test-windows" / "sl.interposer.dll"));

    // Another platform ships nothing, whatever the project asks for.
    ExportOptions forLinux = options_for(tmp, proj, "linux", true);
    forLinux.setup = &setup;
    auto linux = export_project(forLinux);
    REQUIRE(linux.ok());
    CHECK_FALSE(stdfs::exists(tmp.path / "out" / "pack-test-linux" / "sl.interposer.dll"));
    CHECK_FALSE(stdfs::exists(tmp.path / "out" / "pack-test-linux" / "licenses"));
    CHECK_FALSE(mentions(linux->nextSteps, "NVIDIA"));

    // A project that asks for nothing ships nothing: no render settings, or "off".
    set_factoria_json(proj, [](Json& j) { j.erase("render"); });
    ExportOptions plain = options_for(tmp, proj, "windows", true);
    plain.outDir = tmp.sub("out-plain");
    plain.setup = &setup;
    REQUIRE(export_project(plain).ok());
    CHECK_FALSE(stdfs::exists(tmp.path / "out-plain" / "pack-test-windows" / "sl.interposer.dll"));
}

TEST_CASE("export for Windows with export.pack.vendorSdks: none ships nothing, a list ships exactly those and checks "
          "them first") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    SetupContext setup;
    setup.home = tmp.sub("fhome");
    setup.verifyVendorSdkFiles = false;  // fake DLLs
    fake_install_vendor_sdk(setup, "streamline");
    fake_install_vendor_sdk(setup, "xess");
    set_factoria_json(proj, [](Json& j) {
        j["render"]["upscaler"]["mode"] = "auto";
        j["export"]["pack"]["vendorSdks"] = "none";
    });
    ExportOptions o = options_for(tmp, proj, "windows", true);
    o.setup = &setup;
    const stdfs::path out = tmp.path / "out" / "pack-test-windows";

    auto none = export_project(o);
    REQUIRE_MESSAGE(none.ok(), (none.ok() ? "" : none.error().to_string()));
    CHECK_FALSE(stdfs::exists(out / "sl.interposer.dll"));
    CHECK_FALSE(stdfs::exists(out / "libxess.dll"));
    CHECK_FALSE(stdfs::exists(out / "licenses"));
    CHECK_FALSE(mentions(none->nextSteps, "factoria setup"));  // not even a hint about the SDKs left out

    // A list: exactly the ids, even when the project's render settings do not ask for them.
    set_factoria_json(proj, [](Json& j) {
        j.erase("render");
        j["export"]["pack"]["vendorSdks"] = Json::array({"xess"});
    });
    auto listed = export_project(o);
    REQUIRE_MESSAGE(listed.ok(), (listed.ok() ? "" : listed.error().to_string()));
    CHECK(stdfs::exists(out / "libxess.dll"));
    CHECK(stdfs::exists(out / "licenses" / "xess" / "LICENSE.txt"));
    CHECK_FALSE(stdfs::exists(out / "sl.interposer.dll"));
    CHECK_FALSE(mentions(listed->nextSteps, "notify NVIDIA"));

    // An id that is not installed is an error that names the command, before anything is written.
    set_factoria_json(proj, [](Json& j) { j["export"]["pack"]["vendorSdks"] = Json::array({"xess", "fidelityfx"}); });
    ExportOptions fresh = options_for(tmp, proj, "windows", true);
    fresh.outDir = tmp.sub("out-missing");
    fresh.setup = &setup;
    auto failed = export_project(fresh);
    REQUIRE_FALSE(failed.ok());
    CHECK(failed.error().message.find("fidelityfx") != std::string::npos);
    CHECK(failed.error().message.find("vendorSdks") != std::string::npos);
    CHECK(failed.error().hint.find("factoria setup fidelityfx") != std::string::npos);
    CHECK_FALSE(stdfs::exists(tmp.path / "out-missing" / "pack-test-windows"));

    // The same project exported for Linux: the list means nothing there, no error.
    ExportOptions forLinux = options_for(tmp, proj, "linux", true);
    forLinux.outDir = tmp.sub("out-linux");
    forLinux.setup = &setup;
    REQUIRE_MESSAGE(export_project(forLinux).ok(), "a Windows-only setting must not fail another platform");
    CHECK_FALSE(stdfs::exists(tmp.path / "out-linux" / "pack-test-linux" / "libxess.dll"));
}

TEST_CASE(
    "export for Windows: an installed vendor SDK whose files are not the pinned ones fails before any work, naming "
    "the fix") {
    testing::TempDir tmp;
    const std::string proj = make_project(tmp);
    SetupContext setup;  // verifyVendorSdkFiles stays true: the fake DLLs do not hash to what FactorIA pinned
    setup.home = tmp.sub("fhome");
    fake_install_vendor_sdk(setup, "streamline");
    for (const char* mode : {"dlss", "list"}) {
        CAPTURE(mode);
        set_factoria_json(proj, [&](Json& j) {
            if (std::string(mode) == "dlss")
                j["render"]["upscaler"]["mode"] = "dlss";
            else
                j["export"]["pack"]["vendorSdks"] = Json::array({"streamline"});
        });
        ExportOptions o = options_for(tmp, proj, "windows", true);
        o.outDir = tmp.sub(std::string("out-damaged-") + mode);
        o.setup = &setup;
        auto r = export_project(o);
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("streamline") != std::string::npos);
        CHECK(r.error().message.find("sl.") != std::string::npos);  // names the file
        CHECK(r.error().message.find("pinned") != std::string::npos);
        CHECK(r.error().hint.find("factoria setup streamline --force") != std::string::npos);
        CHECK(r.error().hint.find("--accept-licenses") != std::string::npos);  // --force asks for the license again
        CHECK_FALSE(
            stdfs::exists(tmp.path / ("out-damaged-" + std::string(mode)) / "pack-test-windows"));  // nothing exported
        set_factoria_json(proj, [](Json& j) {
            j.erase("render");
            if (j.contains("export")) j["export"].erase("pack");
        });
    }
}
