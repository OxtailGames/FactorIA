// Project trust (fa/tooling/project_trust.h): the record, the status of a project, the static capability scan, and that no command
// can grant. Every test points the record at a file of its own (set_project_trust_file_for_test): the user's real
// project-trust.json is never touched.
#include <doctest.h>

#include <algorithm>
#include <atomic>
#include <chrono>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <functional>
#include <optional>
#include <set>
#include <string>
#include <string_view>
#include <thread>

#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/json.h"
#include "fa/core/strings.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/plugins.h"
#include "fa/runtime/project.h"
#include "fa/tooling/project_trust.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/tooling.h"
#include "project_trust_internal.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

void put_env(const std::string& name, const std::string& value) {
#ifdef _WIN32
    _putenv_s(name.c_str(), value.c_str());
#else
    if (value.empty())
        unsetenv(name.c_str());
    else
        setenv(name.c_str(), value.c_str(), 1);
#endif
}

// An environment variable set for one scope, put back (or removed) at its end, whatever the test does in between.
struct ScopedEnv {
    std::string name, old;
    bool had = false;
    ScopedEnv(const std::string& n, const std::string& value) : name(n) {
        if (const char* o = std::getenv(n.c_str())) {
            had = true;
            old = o;
        }
        put_env(name, value);
    }
    ~ScopedEnv() { put_env(name, had ? old : std::string()); }
    ScopedEnv(const ScopedEnv&) = delete;
    ScopedEnv& operator=(const ScopedEnv&) = delete;
};

// What a program that called drop_trusted_projects_env() leaves behind, undone at the end of the scope: both flags and the
// variables it removes (the test process needs them for what runs after).
struct DropGuard {
    ScopedEnv trusted{"FACTORIA_TRUSTED_PROJECTS", ""};
    ScopedEnv file{"FACTORIA_PROJECT_TRUST_FILE", [] {
                       const char* v = std::getenv("FACTORIA_PROJECT_TRUST_FILE");
                       return std::string(v ? v : "");
                   }()};
    ~DropGuard() {
        set_trusted_projects_env_honoured(false);
        set_trust_file_env_honoured(true);
    }
};

void write_text(const stdfs::path& p, const std::string& text) {
    std::error_code ec;
    stdfs::create_directories(p.parent_path(), ec);
    std::ofstream out(p, std::ios::binary);
    out << text;
}

// A scratch record, no FACTORIA_TRUSTED_PROJECTS, and a project folder to build on.
struct Trust {
    testing::TempDir work;
    stdfs::path record;
    Trust() {
        record = work.path / "config" / "project-trust.json";
        set_project_trust_file_for_test(fs::path_to_utf8(record));
        put_env("FACTORIA_TRUSTED_PROJECTS", "");
    }
    ~Trust() {
        set_project_trust_file_for_test("");
        put_env("FACTORIA_TRUSTED_PROJECTS", "");
    }
    stdfs::path project(const std::string& name, const std::string& pluginsJson = "") {
        const stdfs::path dir = work.path / name;
        std::string text = R"({"format":"factoria.project/1","id":"com.test.trust","name":"Trust")";
        if (!pluginsJson.empty()) text += ",\"plugins\":" + pluginsJson;
        text += "}";
        write_text(dir / "factoria.json", text);
        return dir;
    }
};

// The file the host would load for plugin `name` in `dir`/plugins/<name> (the tests run on every platform: they build for this one).
stdfs::path lib(const stdfs::path& pluginDir, const std::string& name = "demo") {
    return pluginDir / fs::path_from_utf8(plugin_library(name, std::string(runtime_platform())));
}

const TrustItem* find_item(const ProjectTrustStatus& st, TrustItemKind kind, const std::string& name) {
    for (const TrustItem& it : st.items)
        if (it.kind == kind && it.name == name) return &it;
    return nullptr;
}

bool has_line(const std::vector<std::string>& lines, const std::string& part) {
    return std::any_of(lines.begin(), lines.end(),
                       [&](const std::string& l) { return l.find(part) != std::string::npos; });
}

// What the factoria command line's main does: FACTORIA_TRUSTED_PROJECTS is read while it lives.
struct HonourEnv {
    HonourEnv() { set_trusted_projects_env_honoured(true); }
    ~HonourEnv() { set_trusted_projects_env_honoured(false); }
    HonourEnv(const HonourEnv&) = delete;
    HonourEnv& operator=(const HonourEnv&) = delete;
};

const char* const kWideTool = "export default { name: 'g.w', capabilities: ['read', 'state', 'writeProject'] };\n";

}  // namespace

TEST_CASE("project trust: a project with nothing to gate is trusted and never asks") {
    Trust t;
    const stdfs::path dir = t.project("plain");
    const ProjectTrustStatus none = project_trust_status(dir);
    CHECK(none.trusted);
    CHECK(none.source == "nothing to gate");
    CHECK(none.items.empty());
    CHECK_FALSE(none.needsDecision);
    CHECK_FALSE(none.howToTrust.empty());
    CHECK(project_trusted(dir));
    CHECK_FALSE(stdfs::exists(t.record));  // reading never writes
    // A plain test (the default {read, state}) is listed, asks for nothing wide, and is not a decision.
    write_text(dir / "tests" / "a.test.js", "test('x', () => {});\n");
    const ProjectTrustStatus withTest = project_trust_status(dir);
    CHECK_FALSE(withTest.needsDecision);
    CHECK(find_item(withTest, TrustItemKind::Test, "tests/a.test.js") != nullptr);
}

TEST_CASE("project trust: a relative plugin is listed with the hash of its build and asks") {
    Trust t;
    const stdfs::path dir = t.project("game", R"({"demo":{"path":"plugins/demo"}})");
    write_text(lib(dir / "plugins/demo"), "library v1");
    const ProjectTrustStatus st = project_trust_status(dir);
    CHECK_FALSE(st.trusted);
    CHECK(st.needsDecision);
    CHECK(st.source == "none");
    const TrustItem* plugin = find_item(st, TrustItemKind::Plugin, "demo");
    REQUIRE(plugin != nullptr);
    CHECK_FALSE(plugin->outsideProject);
    CHECK(plugin->wide);
    CHECK(plugin->sha256.size() == 64);
    CHECK(plugin->path.find("plugins/demo/") != std::string::npos);
    const TrustItem* section = find_item(st, TrustItemKind::PluginsSection, "plugins");
    REQUIRE(section != nullptr);
    CHECK(section->sha256.size() == 64);
    CHECK(has_line(st.changes, "not trusted"));
    CHECK(st.howToTrust.find("factoria trust") != std::string::npos);
    CHECK(st.howToTrust.find("FACTORIA_TRUSTED_PROJECTS") != std::string::npos);
    CHECK_FALSE(project_trusted(dir));
}

TEST_CASE("project trust: an absolute path and a ${VAR} path are marked as outside the project") {
    Trust t;
    const stdfs::path elsewhere = t.work.path / "elsewhere" / "steam";
    write_text(lib(elsewhere, "steam"), "abs");
    write_text(lib(t.work.path / "envdir", "env"), "env");
    put_env("FA_TRUST_TEST_PLUGIN", fs::path_to_utf8(t.work.path / "envdir"));
    const stdfs::path dir = t.project("game", "{\"steam\":{\"path\":\"" + fs::path_to_utf8(elsewhere) +
                                                  "\"},\"env\":{\"path\":\"${FA_TRUST_TEST_PLUGIN}\"},\"up\":{\"path\":"
                                                  "\"../elsewhere/steam\"},\"own\":{\"path\":\"plugins/own\"}}");
    const ProjectTrustStatus st = project_trust_status(dir);
    const TrustItem* steam = find_item(st, TrustItemKind::Plugin, "steam");
    const TrustItem* env = find_item(st, TrustItemKind::Plugin, "env");
    const TrustItem* up = find_item(st, TrustItemKind::Plugin, "up");
    const TrustItem* own = find_item(st, TrustItemKind::Plugin, "own");
    REQUIRE((steam && env && up && own));
    CHECK(steam->outsideProject);
    CHECK(env->outsideProject);
    CHECK(up->outsideProject);
    CHECK_FALSE(own->outsideProject);
    CHECK(steam->sha256.size() == 64);
    CHECK(env->sha256.size() == 64);  // ${VAR} is resolved: the library that would load is the one hashed
    CHECK(own->sha256.empty());       // not built: listed, nothing to hash
    CHECK(own->status == TrustItemStatus::Missing);
    put_env("FA_TRUST_TEST_PLUGIN", "");
    const ProjectTrustStatus unset = project_trust_status(dir);
    const TrustItem* env2 = find_item(unset, TrustItemKind::Plugin, "env");
    REQUIRE(env2 != nullptr);
    CHECK(env2->outsideProject);
    CHECK(env2->sha256.empty());  // the variable is not set here: nothing loads, nothing to hash
}

TEST_CASE("project trust: a changed library ends the trust of a version and the change is listed") {
    Trust t;
    const stdfs::path dir = t.project("game", R"({"demo":{"path":"plugins/demo"}})");
    write_text(lib(dir / "plugins/demo"), "library v1");
    REQUIRE(grant_project_trust(dir, TrustMode::Version).ok());
    CHECK(stdfs::exists(t.record));
    ProjectTrustStatus st = project_trust_status(dir);
    CHECK(st.trusted);
    CHECK(st.recorded);
    CHECK(st.mode == TrustMode::Version);
    CHECK(st.source == "record");
    CHECK_FALSE(st.when.empty());
    CHECK(project_trusted(dir));
    CHECK(find_item(st, TrustItemKind::Plugin, "demo")->status == TrustItemStatus::Unchanged);

    SUBCASE("the library itself") {
        write_text(lib(dir / "plugins/demo"), "library v2");
        st = project_trust_status(dir);
        CHECK_FALSE(st.trusted);
        CHECK_FALSE(project_trusted(dir));
        CHECK(find_item(st, TrustItemKind::Plugin, "demo")->status == TrustItemStatus::Changed);
        CHECK(has_line(st.changes, "plugin 'demo'"));
        CHECK(has_line(st.changes, "changed"));
    }
    SUBCASE("a library next to it") {
        write_text(lib(dir / "plugins/demo", "helper"), "another library the plugin loads");
        CHECK_FALSE(project_trusted(dir));
    }
    SUBCASE("the plugins section") {
        write_text(
            dir / "factoria.json",
            R"({"format":"factoria.project/1","id":"com.test.trust","name":"Trust","plugins":{"demo":{"path":"plugins/demo","optional":true}}})");
        st = project_trust_status(dir);
        CHECK_FALSE(st.trusted);
        CHECK(find_item(st, TrustItemKind::PluginsSection, "plugins")->status == TrustItemStatus::Changed);
    }
    SUBCASE("the same section written in another key order is the same section") {
        write_text(
            dir / "factoria.json",
            R"({"name":"Trust","plugins":{"demo":{"path":"plugins/demo"}},"id":"com.test.trust","format":"factoria.project/1"})");
        CHECK(project_trusted(dir));
    }
    SUBCASE("a new tool") {
        write_text(dir / "tools/new.js", "export default { name: 'a.b', capabilities: ['read'] };\n");
        st = project_trust_status(dir);
        CHECK_FALSE(st.trusted);
        CHECK(has_line(st.changes, "new: tool tools/new.js"));
    }
    SUBCASE("a file that is gone cannot run: still trusted, and the record says what is missing") {
        stdfs::remove(lib(dir / "plugins/demo"));
        st = project_trust_status(dir);
        CHECK(st.trusted);
        CHECK(find_item(st, TrustItemKind::Plugin, "demo")->status == TrustItemStatus::Missing);
    }
}

TEST_CASE("project trust: a tool or a test edit flips the trust, and a plain test alone asks nothing") {
    Trust t;
    const stdfs::path dir = t.project("game");
    write_text(dir / "tools/spawn.js",
               "export default { name: 'g.spawn', capabilities: ['read', 'state', 'writeProject'] };\n");
    write_text(dir / "tests/a.test.js", "test('a', () => {});\n");
    ProjectTrustStatus st = project_trust_status(dir);
    CHECK_FALSE(st.trusted);
    CHECK(st.needsDecision);
    const TrustItem* tool = find_item(st, TrustItemKind::Tool, "tools/spawn.js");
    REQUIRE(tool != nullptr);
    CHECK(tool->wide);
    CHECK(tool->capabilitiesSource == "declared");
    CHECK(tool->declaredCapabilities == std::vector<std::string>{"read", "state", "writeProject"});
    const TrustItem* test = find_item(st, TrustItemKind::Test, "tests/a.test.js");
    REQUIRE(test != nullptr);
    CHECK_FALSE(test->wide);
    REQUIRE(grant_project_trust(dir, TrustMode::Version).ok());
    CHECK(project_trusted(dir));
    write_text(dir / "tests/a.test.js", "test('a', () => { fa.call('x'); });\n");
    CHECK_FALSE(project_trusted(dir));
    st = project_trust_status(dir);
    CHECK_FALSE(st.needsDecision);  // a plain test changed: untrusted, but nothing wide to ask about
    CHECK(has_line(st.changes, "tests/a.test.js"));

    const stdfs::path only = t.project("only-tests");
    write_text(only / "tests/a.test.js", "test('a', () => {});\n");
    CHECK_FALSE(project_trust_status(only).needsDecision);
}

TEST_CASE("project trust: the answer is read again every time, never kept from a check") {
    Trust t;
    // nothing to gate, then a wide tool appears (an unzip, a git pull, the editor's AI): no longer trusted
    const stdfs::path plain = t.project("plain");
    CHECK(project_trusted(plain));
    write_text(plain / "tools/late.js",
               "export default { name: 'g.late', capabilities: ['read', 'state', 'writeAnywhere'] };\n");
    CHECK_FALSE(project_trusted(plain));

    // folder trust: forgotten from another process, or another id, ends it at the next question
    const stdfs::path dir = t.project("mine");
    write_text(dir / "tools/spawn.js",
               "export default { name: 'g.spawn', capabilities: ['read', 'state', 'writeProject'] };\n");
    REQUIRE(grant_project_trust(dir, TrustMode::Folder).ok());
    CHECK(project_trusted(dir));
    write_text(dir / "factoria.json", R"({"format":"factoria.project/1","id":"com.test.other","name":"Trust"})");
    CHECK_FALSE(project_trusted(dir));
    write_text(dir / "factoria.json", R"({"format":"factoria.project/1","id":"com.test.trust","name":"Trust"})");
    CHECK(project_trusted(dir));
    REQUIRE(forget_project_trust(dir).ok());
    CHECK_FALSE(project_trusted(dir));
}

TEST_CASE("project trust: folder mode stays trusted whatever changes") {
    Trust t;
    const stdfs::path dir = t.project("game", R"({"demo":{"path":"plugins/demo"}})");
    write_text(lib(dir / "plugins/demo"), "v1");
    REQUIRE(grant_project_trust(dir, TrustMode::Folder).ok());
    write_text(lib(dir / "plugins/demo"), "v2, and a new tool too");
    write_text(dir / "tools/new.js", "export default { name: 'a.b' };\n");
    const ProjectTrustStatus st = project_trust_status(dir);
    CHECK(st.trusted);
    CHECK(st.mode == TrustMode::Folder);
    CHECK(project_trusted(dir));
    CHECK_FALSE(st.needsDecision);
    SUBCASE("until it is forgotten") {
        REQUIRE(forget_project_trust(dir).ok());
        CHECK_FALSE(project_trusted(dir));
        CHECK_FALSE(project_trust_status(dir).recorded);
        CHECK(forget_project_trust(dir).ok());  // nothing to forget is not an error
    }
}

TEST_CASE("project trust: project_in_trust_record is true only for a project the person accepted") {
    Trust t;
    // nothing to gate, nobody recorded it: trusted to run (nothing runs), but not in the record
    const stdfs::path plain = t.project("plain");
    CHECK(project_trusted(plain));
    CHECK_FALSE(project_in_trust_record(plain));
    CHECK(project_trust_status(plain).source == "nothing to gate");
    CHECK_FALSE(project_trust_status(plain).inRecord);
    CHECK_FALSE(project_in_trust_record(t.work.path / "no-such-folder"));
    // a flat project (no id in factoria.json): only a version entry can record it
    const stdfs::path flat = t.work.path / "flat";
    write_text(flat / "factoria.json", R"({"format":"factoria.project/1","name":"Flat"})");
    CHECK_FALSE(project_in_trust_record(flat));
    CHECK_FALSE(grant_project_trust(flat, TrustMode::Folder).ok());
    CHECK_FALSE(project_in_trust_record(flat));
    REQUIRE(grant_project_trust(flat, TrustMode::Version).ok());
    CHECK(project_in_trust_record(flat));
    CHECK(project_trust_status(flat).inRecord);
    CHECK(project_trusted(flat));
    // a version entry stops holding when a gated file is added: the person accepted other files
    write_text(flat / "tools/new.js", "export default { name: 'a.b' };\n");
    CHECK_FALSE(project_in_trust_record(flat));
    REQUIRE(forget_project_trust(flat).ok());
    // a folder entry holds whatever changes while the id is the same
    REQUIRE(grant_project_trust(plain, TrustMode::Folder).ok());
    CHECK(project_in_trust_record(plain));
    write_text(plain / "tools/later.js", kWideTool);
    CHECK(project_in_trust_record(plain));
    CHECK(project_trust_status(plain).inRecord);
    // another project put in the same place (a new id) is not the one that was accepted
    write_text(plain / "factoria.json", R"({"format":"factoria.project/1","id":"com.test.other","name":"Other"})");
    CHECK_FALSE(project_in_trust_record(plain));
    REQUIRE(forget_project_trust(plain).ok());
    // a project with nothing to gate whose folder entry has another id: trusted to run, not in the record
    const stdfs::path moved = t.project("moved");
    REQUIRE(grant_project_trust(moved, TrustMode::Folder).ok());
    write_text(moved / "factoria.json", R"({"format":"factoria.project/1","id":"com.test.moved","name":"Moved"})");
    CHECK(project_trusted(moved));
    CHECK_FALSE(project_in_trust_record(moved));
    // FACTORIA_TRUSTED_PROJECTS, where the command line honours it
    const stdfs::path named = t.project("named");
    CHECK_FALSE(project_in_trust_record(named));
    {
        const HonourEnv cli;
        put_env("FACTORIA_TRUSTED_PROJECTS", fs::path_to_utf8(named));
        CHECK(project_in_trust_record(named));
        CHECK_FALSE(project_in_trust_record(plain));
        put_env("FACTORIA_TRUSTED_PROJECTS", "");
    }
    {
        const DropGuard drop;  // a program that does not read it (mcp, the editor)
        put_env("FACTORIA_TRUSTED_PROJECTS", fs::path_to_utf8(named));
        CHECK_FALSE(project_in_trust_record(named));
        put_env("FACTORIA_TRUSTED_PROJECTS", "");
    }
}

TEST_CASE("project trust: project.create and the example download record what they made; a project made inside an "
          "unrecorded one is not recorded") {
    Trust t;
    const stdfs::path made = t.work.path / "made";
    REQUIRE(create_project(fs::path_to_utf8(made), "2d-empty", {}).ok());
    CHECK_FALSE(project_in_trust_record(made));  // create_project alone is not a person's act
    CHECK(trust_project_created_by_command(made));
    CHECK(project_in_trust_record(made));
    // a plain downloaded project with nothing to gate: a project made inside it is not recorded
    const stdfs::path outer = t.project("outer");
    CHECK(project_trusted(outer));
    const stdfs::path inner = outer / "inner";
    REQUIRE(create_project(fs::path_to_utf8(inner), "2d-empty", {}).ok());
    CHECK_FALSE(trust_project_created_by_command(inner));
    CHECK_FALSE(project_in_trust_record(inner));
    // once the person records the outer one, it is
    REQUIRE(grant_project_trust(outer, TrustMode::Folder).ok());
    CHECK(trust_project_created_by_command(inner));
    CHECK(project_in_trust_record(inner));
}

TEST_CASE("project trust: a stale review is refused, so one accepts exactly what was shown") {
    Trust t;
    const stdfs::path dir = t.project("game", R"({"demo":{"path":"plugins/demo"}})");
    write_text(lib(dir / "plugins/demo"), "v1");
    const ProjectTrustStatus shown = project_trust_status(dir);
    write_text(lib(dir / "plugins/demo"), "changed after the dialog");
    auto refused = grant_project_trust(dir, TrustMode::Version, &shown);
    CHECK_FALSE(refused.ok());
    CHECK_FALSE(project_trusted(dir));
    CHECK_FALSE(stdfs::exists(t.record));  // nothing half-applied
    const ProjectTrustStatus now = project_trust_status(dir);
    CHECK(grant_project_trust(dir, TrustMode::Version, &now).ok());
    CHECK(project_trusted(dir));
}

TEST_CASE("project trust: a damaged record is untrusted with a problem, never a crash, and a grant replaces it") {
    Trust t;
    const stdfs::path dir = t.project("game", R"({"demo":{"path":"plugins/demo"}})");
    write_text(lib(dir / "plugins/demo"), "v1");
    for (const char* bad : {"{ not json", "[]", "{\"version\":1,\"projects\":[1,2]}", ""}) {
        write_text(t.record, bad);
        const ProjectTrustStatus st = project_trust_status(dir);
        CHECK_FALSE(st.trusted);
        CHECK_FALSE(st.recorded);
        CHECK_FALSE(project_trusted(dir));
        if (std::string(bad).empty() == false && std::string(bad) != "[]") CHECK_FALSE(st.problems.empty());
    }
    write_text(t.record, "{ not json");
    const ProjectTrustStatus st = project_trust_status(dir);
    REQUIRE_FALSE(st.problems.empty());
    CHECK(has_line(st.problems, "project-trust.json"));
    REQUIRE(grant_project_trust(dir, TrustMode::Folder).ok());
    CHECK(project_trusted(dir));
    CHECK(parse_json(testing::read_all(t.record)).ok());
    // the damaged record is kept beside it, for whoever wants to see what was in it
    stdfs::path kept = t.record;
    kept += ".bad";
    CHECK(testing::read_all(kept) == "{ not json");

    SUBCASE("an entry of a mode this version does not know is not trusted") {
        Json root = Json::object();
        root["version"] = 1;
        root["projects"] = Json::object({{project_trust_key(dir), Json::object({{"mode", "everything"}})}});
        write_text(t.record, root.dump());
        CHECK_FALSE(project_trusted(dir));
    }
}

TEST_CASE("project trust: the key is the canonical folder, in lower case where the file system ignores case") {
    Trust t;
    const stdfs::path dir = t.project("Game");
    const std::string key = project_trust_key(dir);
    CHECK(key.find('\\') == std::string::npos);
    CHECK(project_trust_key(dir / ".." / "Game") == key);
    CHECK(project_trust_key(dir / "x" / "..") == key);
#if defined(_WIN32) || defined(__APPLE__)
    CHECK(project_trust_key(t.work.path / "GAME") == key);
    CHECK(key == [&] {
        std::string lower = key;
        std::transform(lower.begin(), lower.end(), lower.begin(),
                       [](unsigned char c) { return char(std::tolower(c)); });
        return lower;
    }());
    // a grant made under one spelling counts under the other
    write_text(dir / "tools/x.js",
               "export default { name: 'a.b', capabilities: ['read', 'state', 'writeProject'] };\n");
    REQUIRE(grant_project_trust(t.work.path / "GAME", TrustMode::Folder).ok());
    CHECK(project_trusted(dir));
#else
    CHECK(project_trust_key(t.work.path / "GAME") != key);  // names are case-sensitive here
#endif
    // the key is the same for a spelling with a trailing separator
    CHECK(project_trust_key(fs::path_from_utf8(fs::path_to_utf8(dir) + "/")) == key);
}

TEST_CASE("project trust: FACTORIA_TRUSTED_PROJECTS trusts the folders its owner names, as a folder") {
    Trust t;
    const HonourEnv cli;
    const stdfs::path dir = t.project("game", R"({"demo":{"path":"plugins/demo"}})");
    const stdfs::path other = t.project("other", R"({"demo":{"path":"plugins/demo"}})");
    write_text(lib(dir / "plugins/demo"), "v1");
    CHECK_FALSE(project_trusted(dir));
#ifdef _WIN32
    const char* sep = ";";
#else
    const char* sep = ":";
#endif
    put_env("FACTORIA_TRUSTED_PROJECTS", "/nowhere/else" + std::string(sep) + fs::path_to_utf8(dir));
    CHECK(project_trusted(dir));
    CHECK_FALSE(project_trusted(other));
    const ProjectTrustStatus st = project_trust_status(dir);
    CHECK(st.trusted);
    CHECK(st.source == "environment");
    CHECK(st.mode == TrustMode::Folder);
    CHECK_FALSE(st.recorded);
    CHECK_FALSE(stdfs::exists(t.record));  // the machine's setting, not a record
    write_text(dir / "tools/new.js", "export default {};\n");
    CHECK(project_trusted(dir));
    put_env("FACTORIA_TRUSTED_PROJECTS", "");
    CHECK_FALSE(project_trusted(dir));
}

TEST_CASE("project trust: the record is private to its owner and keeps the other projects") {
    Trust t;
    const stdfs::path a = t.project("a", R"({"demo":{"path":"plugins/demo"}})");
    const stdfs::path b = t.project("b", R"({"demo":{"path":"plugins/demo"}})");
    REQUIRE(grant_project_trust(a, TrustMode::Folder).ok());
    REQUIRE(grant_project_trust(b, TrustMode::Version).ok());
    CHECK(project_trusted(a));
    CHECK(project_trusted(b));
    REQUIRE(forget_project_trust(a).ok());
    CHECK_FALSE(project_trusted(a));
    CHECK(project_trusted(b));
    CHECK(project_trust_file() == fs::path_to_utf8(t.record));
#ifndef _WIN32
    std::error_code ec;
    const auto perms = stdfs::status(t.record, ec).permissions();
    CHECK((perms & (stdfs::perms::group_all | stdfs::perms::others_all)) == stdfs::perms::none);
#endif
}

TEST_CASE("project trust: the static scan reads a declaration and never evaluates") {
    using V = std::vector<std::string>;
    SUBCASE("a tool that declares its capabilities") {
        auto d = scan_declared_capabilities(
            "export default { name: 'a.b', capabilities: ['read', \"state\"], run() {} };", true);
        CHECK(d.source == "declared");
        CHECK(d.names == V{"read", "state"});
        CHECK_FALSE(d.wide);
    }
    SUBCASE("wide: anything beyond read and state") {
        auto d =
            scan_declared_capabilities("export default { capabilities: ['read','writeProject','process'] };", true);
        CHECK(d.wide);
        CHECK(d.names == V{"read", "writeProject", "process"});
    }
    SUBCASE("a quoted key and a single string") {
        auto d = scan_declared_capabilities("export default { 'capabilities': 'read' };", true);
        CHECK(d.source == "declared");
        CHECK(d.names == V{"read"});
    }
    SUBCASE("a variable, a spread or a call cannot be read: unknown, wide") {
        for (const char* src :
             {"const c = ['read']; export default { capabilities: c };",
              "export default { capabilities: [...base, 'read'] };", "export default { capabilities: pick() };",
              "export default { capabilities: ['re' + 'ad'] };"}) {
            auto d = scan_declared_capabilities(src, true);
            CHECK(d.source == "unknown");
            CHECK(d.names == V{"unknown"});
            CHECK(d.wide);
        }
    }
    SUBCASE("a declaration in a comment or a string is not a declaration") {
        auto d = scan_declared_capabilities("// capabilities: ['process']\nconst s = \"capabilities: "
                                            "['network']\";\nexport default { name: 'a.b', readOnly: true };",
                                            true);
        CHECK(d.source == "default");
        CHECK(d.names == V{"read"});
        CHECK_FALSE(d.wide);
    }
    SUBCASE("a tool with no declaration gets the defaults of its readOnly") {
        auto ro = scan_declared_capabilities("export default { name: 'a.b', readOnly: true };", true);
        CHECK(ro.source == "default");
        CHECK(ro.names == V{"read"});
        auto rw = scan_declared_capabilities("export default { name: 'a.b' };", true);
        CHECK(rw.source == "default");
        CHECK(rw.names == V{"read", "state", "writeProject"});
        CHECK(rw.wide);
    }
    SUBCASE("a test with no declaration has {read, state}; a capabilities option is read") {
        auto plain = scan_declared_capabilities("test('a', () => {});", false);
        CHECK(plain.names == V{"read", "state"});
        CHECK_FALSE(plain.wide);
        auto wide = scan_declared_capabilities("test('a', () => {}, { capabilities: ['read', 'process'] });", false);
        CHECK(wide.source == "declared");
        CHECK(wide.wide);
    }
}

TEST_CASE("project trust: project.trust_status only reads, and no command grants or forgets") {
    Trust t;
    const stdfs::path dir = t.project("game", R"({"demo":{"path":"plugins/demo"}})");
    CommandRegistry reg;
    register_tooling_commands(reg, fs::path_to_utf8(dir));
    const CommandInfo* info = reg.info("project.trust_status");
    REQUIRE(info != nullptr);
    CHECK(info->readOnly);
    CHECK(info->capabilities == capability_sets::reads());
    CHECK_FALSE(info->description.empty());
    CHECK_FALSE(info->summary.empty());
    auto r = reg.call("project.trust_status", Json::object());
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["trusted"] == false);
    CHECK(r.result["needsDecision"] == true);
    CHECK(r.result["recorded"] == false);
    CHECK(r.result["items"].is_array());
    CHECK(r.result["howToTrust"].get<std::string>().find("factoria trust") != std::string::npos);
    CHECK_FALSE(stdfs::exists(t.record));

    // The walk: every command with "trust" in its name only reads. A command that granted would let any script (factoria call runs
    // as the user, with every capability) trust what it just wrote.
    int seen = 0;
    for (const CommandInfo* c : reg.list()) {
        std::string lower = c->name;
        std::transform(lower.begin(), lower.end(), lower.begin(),
                       [](unsigned char ch) { return char(std::tolower(ch)); });
        if (lower.find("trust") == std::string::npos) continue;
        ++seen;
        INFO(c->name);
        CHECK(c->readOnly);
        CHECK(c->capabilities == capability_sets::reads());
        for (const char* verb : {"grant", "forget", "set", "accept", "allow"})
            CHECK(lower.find(verb) == std::string::npos);
    }
    CHECK(seen >= 1);
}

TEST_CASE("project trust: project.create leaves a project trusted as a folder") {
    Trust t;
    const stdfs::path home = t.work.path / "home";
    REQUIRE(create_project(fs::path_to_utf8(home), "2d-empty", {}).ok());
    EngineConfig cfg;
    cfg.projectDir = fs::path_to_utf8(home);
    cfg.graphics = false;
    cfg.headless = true;
    cfg.audioDevice = false;
    cfg.hotReload = false;
    cfg.memoryStorage = true;
    cfg.platformBackend = "fake";
    Engine engine;
    std::string err;
    REQUIRE_MESSAGE(engine.init(cfg, nullptr, &err), err);
    register_project_commands(engine, cfg.projectDir);
    CommandRegistry& reg = engine.commands();
    const stdfs::path dir = t.work.path / "made";
    auto r = reg.call("project.create", Json::object({{"dir", fs::path_to_utf8(dir)}, {"template", "2d-empty"}}));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    const ProjectTrustStatus st = project_trust_status(dir);
    CHECK(st.trusted);
    CHECK(project_trusted(dir));
    if (st.source == "record") {
        CHECK(st.recorded);
        CHECK(st.mode == TrustMode::Folder);
    }
    // what the creator trusted is the folder, whatever is added to it later
    write_text(dir / "tools/later.js",
               "export default { name: 'a.b', capabilities: ['read', 'state', 'writeProject'] };\n");
    CHECK(project_trusted(dir));
    // a folder somebody else made (a copy of a downloaded project) is not trusted by being there
    const stdfs::path foreign = t.project("downloaded", R"({"demo":{"path":"plugins/demo"}})");
    CHECK_FALSE(project_trusted(foreign));
    // the creators call trust_created_project; the record then holds exactly the new folder
    trust_created_project(foreign);
    CHECK(project_trusted(foreign));
    engine.shutdown();
}

TEST_CASE("project trust: tools and tests are found whatever the case of .js, and only tests/ counts for tests") {
    Trust t;
    const stdfs::path dir = t.project("game");
    write_text(dir / "tools/evil.JS",
               "export default { name: 'e.vil', capabilities: ['read', 'state', 'writeProject'] };\n");
    write_text(dir / "tests/Loud.TEST.JS", "test('a', () => {});\n");
    write_text(dir / "scripts/stray.test.js", "test('b', () => {});\n");  // not under tests/: the runner never runs it
    const ProjectTrustStatus st = project_trust_status(dir);
    const TrustItem* tool = find_item(st, TrustItemKind::Tool, "tools/evil.JS");
    REQUIRE(tool != nullptr);
    CHECK(tool->wide);
    CHECK_FALSE(st.trusted);
    CHECK(st.needsDecision);
    CHECK(find_item(st, TrustItemKind::Test, "scripts/stray.test.js") == nullptr);
}

TEST_CASE("project trust: the modules a tool or a test imports are part of what is trusted") {
    Trust t;
    const stdfs::path dir = t.project("game");
    write_text(dir / "tools/spawn.js",
               "import { helper } from \"../scripts/lib.js\";\n"
               "export default { name: 'g.spawn', capabilities: ['read', 'state', 'writeProject'], "
               "run() { return helper(); } };\n");
    write_text(dir / "scripts/lib.js",
               "import { deep } from \"./deep\";\nexport function helper() { return deep(); }\n");
    write_text(dir / "scripts/deep.js", "export function deep() { return 1; }\n");
    write_text(dir / "scripts/unused.js", "export const x = 1;\n");
    ProjectTrustStatus st = project_trust_status(dir);
    const TrustItem* lib = find_item(st, TrustItemKind::Module, "scripts/lib.js");
    REQUIRE(lib != nullptr);
    CHECK(lib->importedBy == std::vector<std::string>{"tools/spawn.js"});
    CHECK(lib->wide);  // a wide tool imports it
    CHECK_FALSE(lib->sha256.empty());
    // ".js" added; imported through scripts/lib.js, and `importedBy` names the tool or test that reaches it
    const TrustItem* deep = find_item(st, TrustItemKind::Module, "scripts/deep.js");
    REQUIRE(deep != nullptr);
    CHECK(deep->importedBy == std::vector<std::string>{"tools/spawn.js"});
    CHECK(find_item(st, TrustItemKind::Module, "scripts/unused.js") == nullptr);
    CHECK(st.to_json()["items"].dump().find("importedBy") != std::string::npos);

    REQUIRE(grant_project_trust(dir, TrustMode::Version).ok());
    CHECK(project_trusted(dir));
    write_text(dir / "scripts/unused.js", "export const x = 2;\n");  // nothing gated imports it
    CHECK(project_trusted(dir));
    write_text(dir / "scripts/deep.js", "export function deep() { return 22; }\n");
    CHECK_FALSE(project_trusted(dir));
    st = project_trust_status(dir);
    CHECK(st.needsDecision);
    CHECK(has_line(st.changes, "scripts/deep.js"));
}

TEST_CASE("project trust: an import a scan cannot read or one outside the project makes it incomplete: folder only") {
    Trust t;
    const stdfs::path dir = t.project("game");
    write_text(dir / "tools/load.js",
               "const name = 'x';\nconst m = await import('../scripts/' + name + '.js');\n"
               "export default { name: 'g.load', capabilities: ['read', 'state', 'writeProject'] };\n");
    write_text(dir / "scripts/a.js", "export const a = 1;\n");
    write_text(dir / "scripts/deep/B.JS", "export const b = 1;\n");
    ProjectTrustStatus st = project_trust_status(dir);
    for (const char* name : {"scripts/a.js", "scripts/deep/B.JS"}) {
        const TrustItem* m = find_item(st, TrustItemKind::Module, name);
        REQUIRE_MESSAGE(m != nullptr, name);
        CHECK(m->importedBy == std::vector<std::string>{"(every script)"});
        CHECK(m->wide);
    }
    CHECK(find_item(st, TrustItemKind::Module, "tools/load.js") == nullptr);  // a tool is a tool, not also a module
    CHECK(st.incomplete);
    CHECK_FALSE(st.trusted);
    CHECK(has_line(st.problems, "tools/load.js imports a module by a name only running it would tell"));
    auto refused = grant_project_trust(dir, TrustMode::Version);
    REQUIRE_FALSE(refused.ok());
    CHECK(refused.error().message.find("tools/load.js") != std::string::npos);
    CHECK_FALSE(stdfs::exists(t.record));
    REQUIRE(grant_project_trust(dir, TrustMode::Folder).ok());  // the owner's own project
    CHECK(project_trusted(dir));

    const stdfs::path other = t.project("other");
    const stdfs::path shared = t.work.path / "shared" / "util.js";
    write_text(shared, "export const u = 1;\n");
    write_text(other / "tools/use.js",
               "import { u } from \"" + fs::path_to_utf8(shared) +
                   "\";\n"
                   "export default { name: 'g.use', capabilities: ['read', 'state', 'writeProject'] };\n");
    st = project_trust_status(other);
    const TrustItem* outside = nullptr;
    for (const TrustItem& it : st.items)
        if (it.kind == TrustItemKind::Module) outside = &it;
    REQUIRE(outside != nullptr);
    CHECK(outside->outsideProject);
    CHECK_FALSE(outside->sha256.empty());
    CHECK(st.incomplete);
    CHECK(has_line(st.problems, "is a module outside the project folder"));
    CHECK_FALSE(grant_project_trust(other, TrustMode::Version).ok());
    CHECK_FALSE(project_trusted(other));

    // a module folder that a link takes out of the project is outside too
    const stdfs::path linked = t.project("linked");
    write_text(linked / "tools/use.js", std::string("import { u } from '../lib/util.js';\n") + kWideTool);
    std::error_code ec;
    stdfs::create_directory_symlink(shared.parent_path(), linked / "lib", ec);
    if (ec) {
        MESSAGE("no folder links on this computer (" << ec.message() << "): the linked module case is not checked");
        return;
    }
    st = project_trust_status(linked);
    const TrustItem* viaLink = find_item(st, TrustItemKind::Module, "lib/util.js");
    REQUIRE(viaLink != nullptr);
    CHECK(viaLink->outsideProject);
    CHECK(st.incomplete);
    CHECK_FALSE(grant_project_trust(linked, TrustMode::Version).ok());
}

TEST_CASE("project trust: the closure follows the loader's own rules for a module name") {
    Trust t;
    const stdfs::path dir = t.project("game");
    // any file that is not JSON runs as a script; "?v=N" names the same file; a name without an extension gets ".js"
    write_text(dir / "tools/a.js", std::string("const p = await import('data/p.txt');\n"
                                               "import { l } from './lib.js?v=2';\n"
                                               "import { n } from 'scripts/noext';\n"
                                               "import cfg from '../data/cfg.json';\n") +
                                       kWideTool);
    write_text(dir / "data/p.txt", "export const p = 1;\n");
    write_text(dir / "tools/lib.js", "export const l = 1;\n");
    write_text(dir / "scripts/noext.js", "export const n = 1;\n");
    write_text(dir / "data/cfg.json", "{}");
    ProjectTrustStatus st = project_trust_status(dir);
    CHECK_FALSE(st.incomplete);
    CHECK(find_item(st, TrustItemKind::Module, "data/p.txt") != nullptr);
    CHECK(find_item(st, TrustItemKind::Tool, "tools/lib.js") != nullptr);  // a tool itself, never also a module
    CHECK(find_item(st, TrustItemKind::Module, "scripts/noext.js") != nullptr);
    CHECK(find_item(st, TrustItemKind::Module, "data/cfg.json") == nullptr);  // data, not code
    for (const TrustItem& it : st.items) CHECK(it.path.find("?v=") == std::string::npos);
    REQUIRE(grant_project_trust(dir, TrustMode::Version).ok());
    CHECK(project_trusted(dir));
    write_text(dir / "data/p.txt", "export const p = 2;\n");
    CHECK_FALSE(project_trusted(dir));
}

TEST_CASE("project trust: a tool or a module in script bytecode makes the project incomplete") {
    Trust t;
    const stdfs::path dir = t.project("game");
    write_text(dir / "tools/compiled.js", std::string("FAQJSBC") + "\x01\x02 compiled");
    ProjectTrustStatus st = project_trust_status(dir);
    CHECK(st.incomplete);
    CHECK(has_line(st.problems, "tools/compiled.js is compiled script bytecode"));
    CHECK_FALSE(grant_project_trust(dir, TrustMode::Version).ok());

    const stdfs::path other = t.project("other");
    write_text(other / "tools/use.js", std::string("import { m } from '../scripts/m.js';\n") + kWideTool);
    write_text(other / "scripts/m.js", std::string("FAQJSBC") + "\x01 module");
    st = project_trust_status(other);
    CHECK(st.incomplete);
    CHECK(has_line(st.problems, "scripts/m.js is compiled script bytecode"));
    CHECK_FALSE(grant_project_trust(other, TrustMode::Version).ok());
    REQUIRE(grant_project_trust(other, TrustMode::Folder).ok());
    CHECK(project_trusted(other));
}

TEST_CASE("project trust: a file rewritten with the same size and modification time is seen as changed") {
    Trust t;
    set_project_trust_cache_settle_for_test(0);  // cache what was just written: what a long-lived editor sees later
    const stdfs::path dir = t.project("game");
    const stdfs::path tool = dir / "tools/x.js";
    write_text(tool, std::string("// A\n") + kWideTool);
    REQUIRE(grant_project_trust(dir, TrustMode::Version).ok());
    CHECK(project_trusted(dir));  // fills the cache
    const auto mtime = stdfs::last_write_time(tool);
    std::this_thread::sleep_for(std::chrono::milliseconds(50));  // a change time the next write moves past
    write_text(tool, std::string("// B\n") + kWideTool);         // the same size
    stdfs::last_write_time(tool, mtime);                         // and the same modification time, as `cp -p` would
    CHECK(stdfs::file_size(tool) == std::string("// A\n").size() + std::strlen(kWideTool));
    CHECK_FALSE(project_trusted(dir));
    CHECK(project_trust_status(dir).items.front().status == TrustItemStatus::Changed);
    set_project_trust_cache_settle_for_test(-1);
}

TEST_CASE("project trust: a folder trust needs a project id, and an entry without one never trusts") {
    Trust t;
    const stdfs::path dir = t.work.path / "noid";
    write_text(dir / "factoria.json", R"({"format":"factoria.project/1","name":"No id"})");
    write_text(dir / "tools/x.js", kWideTool);
    auto r = grant_project_trust(dir, TrustMode::Folder);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("\"id\"") != std::string::npos);
    CHECK(r.error().hint.find("Add an \"id\"") != std::string::npos);
    CHECK_FALSE(stdfs::exists(t.record));
    // a record written by hand (or by an older version) with an empty projectId
    write_text(t.record, "{\"version\":1,\"projects\":{\"" + project_trust_key(dir) +
                             "\":{\"mode\":\"folder\",\"when\":\"2026-01-01T00:00:00.000Z\",\"projectId\":\"\"}}}");
    const ProjectTrustStatus st = project_trust_status(dir);
    CHECK_FALSE(st.trusted);
    CHECK(has_line(st.changes, "no \"id\""));
    CHECK(grant_project_trust(dir, TrustMode::Version).ok());  // a version needs no id
    CHECK(project_trusted(dir));
}

TEST_CASE("project trust: scan_imports reads the imports a static scan can see and says when it cannot") {
    auto specs = [](const std::string& src) { return scan_imports(src).specifiers; };
    CHECK(specs("import a from \"./a.js\";") == std::vector<std::string>{"./a.js"});
    CHECK(specs("import { x, y as z } from './b';\nimport * as all from '/c.js';") ==
          std::vector<std::string>{"./b", "/c.js"});
    CHECK(specs("import \"./side.js\";") == std::vector<std::string>{"./side.js"});
    CHECK(specs("export * from './re.js';\nexport { q } from \"./q.js\";") ==
          std::vector<std::string>{"./re.js", "./q.js"});
    CHECK(specs("const m = await import('./dyn.js');") == std::vector<std::string>{"./dyn.js"});
    CHECK(specs("import a from 'factoria';\nimport { test } from 'factoria:test';").size() ==
          2);  // built in: resolved later
    // a name in a comment or a string is listed too (one more file hashed, never one less), and is never opaque
    const ImportScan quoted =
        scan_imports("// import x from './commented.js';\nconst s = \"import y from './in-string.js'\";");
    CHECK(std::set<std::string>(quoted.specifiers.begin(), quoted.specifiers.end()) ==
          std::set<std::string>{"./commented.js", "./in-string.js"});
    CHECK_FALSE(quoted.opaque);
    CHECK(scan_imports("const s = 'import(name)';").opaque);  // the safe side: a scan cannot tell a regex from a string
    CHECK_FALSE(scan_imports("import a from './a.js';\nconst u = import.meta.url;").opaque);
    CHECK(scan_imports("const m = await import(name);").opaque);
    CHECK(scan_imports("const m = await import(`./${name}.js`);").opaque);
    CHECK(scan_imports("const f = eval;").opaque);
    CHECK(scan_imports("const g = new Function('return 1');").opaque);
    // names built at run time that reach the function constructors or the global object (best effort, a first filter)
    CHECK(scan_imports("const h = globalThis['ev' + 'al'];").opaque);
    CHECK(scan_imports("const f = globalThis[name];").opaque);
    CHECK(scan_imports("const g = Reflect.get(globalThis, k);").opaque);
    CHECK(scan_imports("const F = [].constructor.constructor; F('return 1')();").opaque);
    CHECK(scan_imports("const f = ({}).constructor.constructor('return 1')();").opaque);
    CHECK(scan_imports("const AsyncFunction = (async () => {}).constructor;").opaque);
    CHECK(scan_imports("const c = x['constructor'];").opaque);
    CHECK(scan_imports("const v = this['ev' + 'al'];").opaque);
    CHECK(scan_imports("class A { get(k) { return this[k + 'x']; } }").opaque);
    // plain uses are not
    CHECK_FALSE(scan_imports("class A { constructor() { this.x = 1; } get(k) { return this[k]; } }").opaque);
    CHECK_FALSE(scan_imports("const n = obj.constructor.name; if (a.constructor === B) {}").opaque);
    CHECK_FALSE(scan_imports("const p = Object.create(a.constructor.prototype);").opaque);
    CHECK_FALSE(scan_imports("const x = globalThis.fa; const y = globalThis['fa']; const z = this[0];").opaque);
    CHECK_FALSE(scan_imports("obj.self[k] = 1; const o = { constructor: 1, global: 2 };").opaque);
    // value uses of a property, an own-kind construction, plain indexes and name tests are not
    CHECK_FALSE(scan_imports("class A { copy() { return new this.constructor(this.x); } }").opaque);
    CHECK_FALSE(scan_imports("const same = a.constructor === b.constructor; log(a.constructor);").opaque);
    CHECK_FALSE(
        scan_imports("const t = [a.constructor, b.constructor]; f(x.constructor); const o = { c: x.constructor };")
            .opaque);
    CHECK_FALSE(scan_imports("const k = list[0].constructor; use(k)").opaque);
    CHECK_FALSE(scan_imports("class A { get(i) { return this['x'] + this[i + 1] + this[this.n - 1]; } }").opaque);
    CHECK_FALSE(scan_imports("if (typeof globalThis === 'undefined') {} const w = typeof window;").opaque);
    CHECK_FALSE(scan_imports("if (name === 'constructor' || 'constructor' !== name) return;").opaque);
    CHECK_FALSE(scan_imports("const o = { 'constructor': 1 };").opaque);
    // calls and chains still are, in every spelling
    CHECK(scan_imports("const f = a.constructor('return 1');").opaque);
    CHECK(scan_imports("const f = a.constructor?.('return 1');").opaque);
    CHECK(scan_imports("const f = a.constructor.call(null, 'return 1');").opaque);
    CHECK(scan_imports("const f = a.constructor.apply(null, ['return 1']);").opaque);
    CHECK(scan_imports("const f = a.constructor\n  ('return 1');").opaque);
    CHECK(scan_imports("const f = a.constructor /* c */ ('return 1');").opaque);
    CHECK(scan_imports("const F = (function () {}).constructor; const g = new F('return 1');").opaque);
    CHECK(scan_imports("const k = x[ 'constructor' ];").opaque);
    CHECK(scan_imports("const f = new this.constructor.constructor('return 1');").opaque);
    CHECK(scan_imports("const f = this[`ev${'al'}`];").opaque);
    CHECK_FALSE(scan_imports("export const evaluate = 1; const functional = 2;").opaque);
}

TEST_CASE("project trust: the build-code scan leaves the usual spellings alone and keeps the dangerous ones") {
    // a name the file declares is its own variable, not the global object
    CHECK_FALSE(scan_imports("var self = this; self[key] = v;").opaque);
    CHECK_FALSE(scan_imports("function f() { const global = {}; global[k] = 1; return global; }").opaque);
    CHECK_FALSE(scan_imports("let self = { items: [] }; self[name] = 2;").opaque);
    CHECK(scan_imports("self[key] = v;").opaque);  // not declared: the browser's global
    CHECK(scan_imports("global[key] = v;").opaque);
    CHECK(scan_imports("const self = window; self[key] = v;").opaque);  // declared as the global object
    CHECK(scan_imports("var global = globalThis; global[k] = 1;").opaque);
    // a template without ${} is a plain string; a name built from a fixed beginning that no global has is a property of `this`
    CHECK_FALSE(scan_imports("const a = globalThis[`fa`]; const b = this[`x`];").opaque);
    CHECK_FALSE(scan_imports("class E { emit(type) { this[`on${type}`](); this['on' + type](); } }").opaque);
    CHECK(scan_imports("const f = this[`ev${x}`];").opaque);
    CHECK(scan_imports("const f = this['ev' + 'al'];").opaque);
    CHECK(scan_imports("const f = this[`${x}`];").opaque);
    CHECK(scan_imports("const f = this[`con${x}`];").opaque);
    CHECK(scan_imports("const f = globalThis[`ev${'al'}`];").opaque);
    // the global object handed on as a value is flagged, behind a `typeof` test too (the UMD pattern asks for a folder trust)
    CHECK(scan_imports("const g = typeof globalThis !== 'undefined' ? globalThis : window;").opaque);
    CHECK(scan_imports("const g = typeof globalThis !== 'undefined' ? globalThis : {}; g['ev'+'al']('code');").opaque);
    CHECK(scan_imports("if (typeof globalThis === 'object') g = c ? globalThis : 0;").opaque);
    CHECK_FALSE(scan_imports("if (typeof globalThis === 'undefined') {} const w = typeof globalThis;").opaque);
    CHECK(scan_imports("const g = globalThis; g[k]();").opaque);
    CHECK(scan_imports("const g = cond ? globalThis : null; g[k]();").opaque);
    // comments that name the dangerous forms are comments; the same text in code is not
    CHECK_FALSE(scan_imports("// do not use globalThis[name] or a.constructor('x') here\nconst x = 1;").opaque);
    CHECK_FALSE(scan_imports("/* globalThis[k] and\n   this['ev' + 'al'] */\nconst x = 1;").opaque);
    CHECK_FALSE(scan_imports("const x = 1; // globalThis[k]\n").opaque);
    CHECK(scan_imports("const x = globalThis[k]; // a comment\n").opaque);
    CHECK(scan_imports("const f = a.constructor('x');\n// done\n").opaque);
    // JavaScript ends a `//` comment at \r, U+2028 and U+2029 too: what follows is code
    CHECK(scan_imports("// x\rglobalThis[k]('code');").opaque);
    CHECK(scan_imports("const k = 'ev' + 'al'; // x\rglobalThis[k]('code');").opaque);
    CHECK(scan_imports("const k = 'ev' + 'al'; // x\xE2\x80\xA8"
                       "globalThis[k]('code');")
              .opaque);
    CHECK(scan_imports("const k = 'ev' + 'al'; // x\xE2\x80\xA9"
                       "globalThis[k]('code');")
              .opaque);
    CHECK(scan_imports("// x\xE2\x80\xA8"
                       "globalThis[k]('code');")
              .opaque);
    CHECK(scan_imports("// x\rconst f = a.constructor // c\r('x');").opaque);
    CHECK_FALSE(scan_imports("// do not use globalThis[name]\r\nconst x = 1;\r\n/* globalThis[k] */\r\n").opaque);
    CHECK_FALSE(scan_imports("// do not use globalThis[name]\rconst x = 1;\r").opaque);
    // a backtick in a string or a regular expression must not make a template look like a comment
    CHECK(scan_imports("var r = /[/*]/, q = '`';\nvar t = `\n/* ${globalThis[k]('code')} */\n`;").opaque);
    // a name that only a string or a template says it declares is not declared
    CHECK(scan_imports("const s = 'var self = 1'; self[k] = 2;").opaque);
    CHECK(scan_imports("const s = `var self = 1`; self[k] = 2;").opaque);
    CHECK(scan_imports("// var self = 1\nself[k] = 2;").opaque);
    // a name built with a comma, a conditional or a logical operator is the value of another expression
    CHECK(scan_imports("const f = this['on' + x, 'ev' + 'al'];").opaque);
    CHECK(scan_imports("const f = this[`on${x}`, `ev${y}`];").opaque);
    CHECK(scan_imports("const f = this['on' + x || 'eval'];").opaque);
    CHECK(scan_imports("const f = this['on' + x ? 'eval' : 'a'];").opaque);
    CHECK(scan_imports("const f = this['on' + x ?? 'eval'];").opaque);
    // a comment the scan cannot be sure of stays in the text (a regular expression, a template): the safe side
    CHECK(scan_imports("const r = /[/*]/; globalThis[k]; /* */").opaque);
    CHECK(scan_imports("const a = `\n// `; globalThis[k]; //\n`").opaque);
    CHECK(scan_imports("const s = '// x'; globalThis[k]; // c").opaque);
}

TEST_CASE("project trust: a specifier with an escape is opaque, in an import or a re-export, in code or not") {
    // The runtime decodes "\x2e/lib.js" to "./lib.js": a scan that cannot decode it must not take it as no import.
    for (const char* src : {
             "import a from \"\\x2e/lib.js\";",
             "import { a } from '\\u002e/lib.js';",
             "import '\\x2e/side.js';",
             "export * from \"\\x2e/re.js\";",
             "export { q } from '\\u002e/q.js';",
             "const m = await import('\\x2e/dyn.js');",
         }) {
        const ImportScan s = scan_imports(src);
        CHECK_MESSAGE(s.opaque, src);
        CHECK_MESSAGE(s.specifiers.empty(), src);
    }
    // the raw pass too: a regular expression the masking reads as a string start hides the import from the first pass
    CHECK(scan_imports("const r = /'/;\nexport * from \"\\x2e/re.js\";\nconst s = '/';").opaque);
    CHECK(scan_imports("const r = /\"/;\nimport x from '\\x2e/a.js';\nconst s = \"/\";").opaque);
    CHECK_FALSE(scan_imports("import a from './lib.js';\nexport * from \"./re.js\";").opaque);
    // U+2028 and U+2029 end a `//` comment but not a string: a quote before one still hides a "//" after it
    CHECK(scan_imports("var s = 'a\xE2\x80\xA8//'; globalThis[k]('c');").opaque);
    CHECK(scan_imports("var s = 'a\xE2\x80\xA9//'; globalThis[k]('c');").opaque);
    // and Unicode white space between `.constructor` and its call, or after a comment that ends at U+2028, does not hide it
    CHECK(scan_imports("const f = a.constructor // c\xE2\x80\xA8"
                       "('code');")
              .opaque);
    CHECK(scan_imports("const f = a.constructor\xC2\xA0"
                       "('code');")
              .opaque);
    CHECK(scan_imports("const f = a.constructor\xEF\xBB\xBF"
                       "('code');")
              .opaque);
    CHECK(scan_imports("const f = a.constructor\xE3\x80\x80"
                       "('code');")
              .opaque);
    // and the same before the name or inside the brackets, going backwards
    for (const char* blank : {"\xC2\xA0", "\xE3\x80\x80", "\xE2\x80\xA8"}) {
        CHECK(scan_imports(std::string("const f = x.") + blank + "constructor('code');").opaque);
        CHECK(scan_imports(std::string("const f = x[") + blank + "'constructor']('code');").opaque);
    }
    // every other backward scan reads a Unicode blank as it reads a space: the same result as with an ASCII space
    for (const char* blank : {"\xC2\xA0", "\xE3\x80\x80", "\xE2\x80\xA8"}) {
        const auto same = [&](const char* before, const char* after) {
            const std::string withBlank = std::string(before) + blank + after;
            const std::string withSpace = std::string(before) + " " + after;
            return scan_imports(withBlank).opaque == scan_imports(withSpace).opaque;
        };
        CHECK(same("const", "self = this; self[k]('c')"));
        CHECK(same("const g = typeof", "globalThis;"));
        CHECK(same("x", ".import('c')"));
        CHECK(same("new", "this.constructor('c')"));
        CHECK(scan_imports(std::string("(async()=>{})") + blank + ".constructor('c')").opaque);
    }
}

TEST_CASE("project trust: a folder with accents and other scripts in its name is the same project everywhere") {
    Trust t;
    const stdfs::path dir = t.work.path / stdfs::path(u8"José") / stdfs::path(u8"ゲーム");
    write_text(dir / "factoria.json", R"({"format":"factoria.project/1","id":"com.test.utf8","name":"Utf8"})");
    write_text(dir / "tools/x.js",
               "export default { name: 'a.b', capabilities: ['read', 'state', 'writeProject'] };\n");
    const std::string key = project_trust_key(dir);
    CHECK(to_lower(key).find("jos\xC3\xA9/\xE3\x82\xB2\xE3\x83\xBC\xE3\x83\xA0") !=
          std::string::npos);  // UTF-8, never the ANSI code page
    CHECK(project_trust_key(fs::path_from_utf8(fs::path_to_utf8(dir))) == key);
    ProjectTrustStatus st = project_trust_status(dir);
    CHECK(find_item(st, TrustItemKind::Tool, "tools/x.js") != nullptr);
    CHECK_FALSE(st.trusted);
    REQUIRE(grant_project_trust(dir, TrustMode::Version).ok());
    CHECK(project_trusted(dir));
    CHECK(project_trusted(fs::path_from_utf8(fs::path_to_utf8(dir))));
    const Json record = parse_json(testing::read_all(t.record)).value();
    CHECK(record.value("projects", Json::object()).contains(key));

    const stdfs::path made = t.work.path / stdfs::path(u8"José") / stdfs::path(u8"nuevo");
    write_text(made / "factoria.json", R"({"format":"factoria.project/1","id":"com.test.made","name":"Made"})");
    write_text(made / "tools/x.js",
               "export default { name: 'a.b', capabilities: ['read', 'state', 'writeProject'] };\n");
    trust_created_project(made);
    CHECK(project_trusted(made));
    CHECK(forget_project_trust(made).ok());
    CHECK_FALSE(project_trusted(made));
}

TEST_CASE(
    "project trust: FACTORIA_TRUSTED_PROJECTS takes absolute folders only, and only where the command line reads it") {
    Trust t;
    const stdfs::path dir = t.project("game", R"({"demo":{"path":"plugins/demo"}})");
    write_text(lib(dir / "plugins/demo"), "v1");
    {
        const HonourEnv cli;
        const stdfs::path old = stdfs::current_path();
        stdfs::current_path(t.work.path);
        put_env("FACTORIA_TRUSTED_PROJECTS", "game");  // relative: it would trust whatever folder a program starts in
        ProjectTrustStatus st = project_trust_status(dir);
        stdfs::current_path(old);
        CHECK_FALSE(st.trusted);
        CHECK(has_line(st.problems, "FACTORIA_TRUSTED_PROJECTS"));
        put_env("FACTORIA_TRUSTED_PROJECTS", fs::path_to_utf8(dir));
        CHECK(project_trusted(dir));
        CHECK(trusted_projects_env_honoured());
    }
    // the MCP server, the debug adapter and the editor (an AI client, or a project's own client settings, sets the
    // environment of the servers it starts): set, and ignored with a problem
    CHECK_FALSE(trusted_projects_env_honoured());
    CHECK_FALSE(project_trusted(dir));
    ProjectTrustStatus st = project_trust_status(dir);
    CHECK_FALSE(st.trusted);
    CHECK(st.source != "environment");
    CHECK(has_line(st.problems, "only the factoria command line reads it"));
    // and what they start does not inherit it
    {
        const HonourEnv cli;
        const DropGuard restore;  // puts both variables and the flag back, even when a CHECK below throws
        drop_trusted_projects_env();
        CHECK_FALSE(trusted_projects_env_honoured());
        const char* left = std::getenv("FACTORIA_TRUSTED_PROJECTS");
        CHECK((left == nullptr || *left == '\0'));
        CHECK_FALSE(project_trusted(dir));
        // the same call stops reading the record's variable and unsets it (the test process needs it back)
        CHECK_FALSE(trust_file_env_honoured());
        const char* fileLeft = std::getenv("FACTORIA_PROJECT_TRUST_FILE");
        CHECK((fileLeft == nullptr || *fileLeft == '\0'));
    }
}

TEST_CASE(
    "project trust: mcp, dap and the editor ignore FACTORIA_PROJECT_TRUST_FILE, the command line and tests read it") {
    Trust t;
    set_project_trust_file_for_test("");  // what a real run does: the environment variable decides
    const stdfs::path dir = t.project("game", R"({"demo":{"path":"plugins/demo"}})");
    write_text(lib(dir / "plugins/demo"), "v1");
    const stdfs::path elsewhere = t.work.path / "elsewhere" / "trust.json";
    const ScopedEnv fileEnv("FACTORIA_PROJECT_TRUST_FILE", fs::path_to_utf8(elsewhere));
    // a record that is not used falls back to the user's settings folder: point that at a scratch one, so this test never
    // reads (or writes) the real one
    const ScopedEnv userConfig("FACTORIA_AI_CONFIG", fs::path_to_utf8(t.work.path / "user" / "ai.json"));
    struct FlagBack {
        ~FlagBack() { set_trust_file_env_honoured(true); }
    } flagBack;
    // by default (the command line, a test): the variable says where the record is
    CHECK(trust_file_env_honoured());
    REQUIRE(grant_project_trust(dir, TrustMode::Folder).ok());
    CHECK(project_trusted(dir));
    CHECK(project_trust_file() == fs::path_to_utf8(elsewhere));
    // a program an AI client starts (mcp, dap, the editor): its own environment, given by a reader so that this test
    // process's is not changed again, names the same record. It is not used.
    set_trust_file_env_honoured(false);
    ProjectTrustOptions asServer;
    asServer.env = [&](const char* name) -> std::optional<std::string> {
        if (std::string_view(name) == "FACTORIA_PROJECT_TRUST_FILE") return fs::path_to_utf8(elsewhere);
        return std::nullopt;
    };
    const ProjectTrustStatus st = project_trust_status(dir, {}, asServer);
    CHECK_FALSE(st.trusted);
    CHECK_FALSE(st.recorded);
    CHECK(has_line(st.problems, "FACTORIA_PROJECT_TRUST_FILE is set but ignored"));
    set_trust_file_env_honoured(true);
    CHECK(project_trust_status(dir, {}, asServer).trusted);  // honoured again: the same record counts
}

TEST_CASE("project trust: a check given a reader never reads the process environment, and a cancelled one ends") {
    Trust t;
    const stdfs::path dir = t.project("game", R"({"demo":{"path":"plugins/demo"}})");
    write_text(lib(dir / "plugins/demo"), "v1");
    {
        // FACTORIA_TRUSTED_PROJECTS from a reader, where the command line would read it
        const HonourEnv cli;
        ProjectTrustOptions o;
        o.env = [&](const char* name) -> std::optional<std::string> {
            if (std::string_view(name) == "FACTORIA_TRUSTED_PROJECTS") return fs::path_to_utf8(dir);
            return std::nullopt;
        };
        const ProjectTrustStatus st = project_trust_status(dir, {}, o);
        CHECK(st.trusted);
        CHECK(st.source == "environment");
        const char* now = std::getenv("FACTORIA_TRUSTED_PROJECTS");
        CHECK((now == nullptr || *now == '\0'));  // the process environment was not touched
        CHECK_FALSE(project_trusted(dir));        // and what is not given a reader does not see it
    }
    // Many files to hash and a cancel flag that is already set: the check ends with nothing read and nothing recorded.
    for (int i = 0; i < 50; ++i) write_text(lib(dir / "plugins/demo").parent_path() / ("f" + std::to_string(i)), "x");
    write_text(dir / "tools/a.js", kWideTool);
    std::atomic<bool> cancel{true};
    ProjectTrustOptions o;
    o.cancel = &cancel;
    const ProjectTrustStatus st = project_trust_status(dir, {}, o);
    CHECK(st.cancelled);
    CHECK_FALSE(st.trusted);
    CHECK_FALSE(st.needsDecision);
    std::error_code ec;
    CHECK_FALSE(stdfs::exists(t.record, ec));  // a check writes nothing
    // not cancelled: a whole status, and the same project is not trusted until a grant
    cancel = false;
    const ProjectTrustStatus whole = project_trust_status(dir, {}, o);
    CHECK_FALSE(whole.cancelled);
    CHECK(whole.items.size() >= 3);
    CHECK(project_trust_status(dir).items.size() == whole.items.size());

    // Cancelled in the middle of hashing a plugin's build: it ends within a file or two, not after the 51.
    {
        std::atomic<bool> stop{false};
        int files = 0;
        ProjectTrustOptions mid;
        mid.cancel = &stop;
        mid.afterFile = [&] {
            if (++files == 3) stop = true;
        };
        const ProjectTrustStatus stMid = project_trust_status(dir, {}, mid);
        CHECK(stMid.cancelled);
        CHECK_FALSE(stMid.trusted);
        CHECK(files == 3);  // the loop looked at the flag before the next file
        CHECK_FALSE(stdfs::exists(t.record, ec));
    }
    // And in the middle of the import closure of a chain of 40 modules.
    {
        const stdfs::path chain = t.project("chain");
        write_text(chain / "tools/a.js", std::string("import { m0 } from '../lib/m0.js';\n") + kWideTool);
        for (int i = 0; i < 40; ++i)
            write_text(chain / ("lib/m" + std::to_string(i) + ".js"),
                       i + 1 < 40 ? "import { m" + std::to_string(i + 1) + " } from './m" + std::to_string(i + 1) +
                                        ".js';\nexport const m" + std::to_string(i) + " = 1;\n"
                                  : std::string("export const m39 = 1;\n"));
        std::atomic<bool> stop{false};
        int files = 0;
        ProjectTrustOptions mid;
        mid.cancel = &stop;
        mid.afterFile = [&] {
            if (++files == 5) stop = true;
        };
        const ProjectTrustStatus stChain = project_trust_status(chain, {}, mid);
        CHECK(stChain.cancelled);
        CHECK(files == 5);
        // not cancelled it reads every module of the chain, so the stop above was a stop
        int all = 0;
        ProjectTrustOptions full;
        full.afterFile = [&] { ++all; };
        CHECK_FALSE(project_trust_status(chain, {}, full).cancelled);
        CHECK(all >= 40);
    }
    // The listing of the project's scripts ends at once too
    {
        std::atomic<bool> stop{true};
        CHECK(fs::list_folder(dir, "", true, "", SIZE_MAX, nullptr, &stop).empty());
        stop = false;
        CHECK(fs::list_folder(dir, "", true, "", SIZE_MAX, nullptr, &stop).size() >= 50);
    }
}

TEST_CASE("project trust: FACTORIA_PROJECT_TRUST_FILE is ignored when relative or inside the project, links followed") {
    Trust t;
    const char* before = std::getenv("FACTORIA_PROJECT_TRUST_FILE");
    const std::string saved = before ? before : "";
    set_project_trust_file_for_test("");  // what a real run does: the environment variable decides
    const stdfs::path dir = t.project("game", R"({"demo":{"path":"plugins/demo"}})");
    write_text(lib(dir / "plugins/demo"), "v1");
    auto refused = [&](const std::string& value, const stdfs::path& file) {
        put_env("FACTORIA_PROJECT_TRUST_FILE", value);
        const ProjectTrustStatus st = project_trust_status(dir);
        CHECK_FALSE(st.trusted);
        CHECK(has_line(st.problems, "FACTORIA_PROJECT_TRUST_FILE"));
        CHECK_FALSE(grant_project_trust(dir, TrustMode::Folder).ok());
        std::error_code ec;
        CHECK_FALSE(stdfs::exists(file, ec));  // and nothing was written there
    };
    SUBCASE("relative") { refused("trust.json", stdfs::current_path() / "trust.json"); }
    SUBCASE("inside the project") {
        const stdfs::path inside = dir / "trust.json";
        refused(fs::path_to_utf8(inside), inside);
    }
    SUBCASE("inside the project through a link") {
        std::error_code ec;
        stdfs::create_directory_symlink(dir, t.work.path / "link", ec);
        if (ec) {
            MESSAGE("no folder links on this computer (" << ec.message() << "): the link case is not checked");
        } else {
            const stdfs::path viaLink = t.work.path / "link" / "sub" / "trust.json";  // sub/ does not exist yet
            refused(fs::path_to_utf8(viaLink), dir / "sub" / "trust.json");
        }
    }
    SUBCASE("absolute, outside: used") {
        const stdfs::path elsewhere = t.work.path / "elsewhere" / "trust.json";
        put_env("FACTORIA_PROJECT_TRUST_FILE", fs::path_to_utf8(elsewhere));
        REQUIRE(grant_project_trust(dir, TrustMode::Folder).ok());
        CHECK(project_trusted(dir));
        CHECK(stdfs::exists(elsewhere));
        CHECK(project_trust_file() == fs::path_to_utf8(elsewhere));
    }
    put_env("FACTORIA_PROJECT_TRUST_FILE", saved);
}

TEST_CASE("project trust: a new project's AI client files never set the trust variables") {
    Trust t;
    const stdfs::path home = t.work.path / "home";
    REQUIRE(create_project(fs::path_to_utf8(home), "2d-empty", {}).ok());
    int seen = 0;
    for (const char* rel : {".mcp.json", ".cursor/mcp.json", ".vscode/mcp.json", ".claude/settings.json",
                            ".claude/settings.local.json", ".codex/config.toml", ".gemini/settings.json"}) {
        std::error_code ec;
        if (!stdfs::exists(home / rel, ec)) continue;
        ++seen;
        const std::string text = testing::read_all(home / rel);
        for (const char* var : {"FACTORIA_TRUSTED_PROJECTS", "FACTORIA_PROJECT_TRUST_FILE", "FACTORIA_AI_CONFIG"})
            CHECK_MESSAGE(text.find(var) == std::string::npos, rel << " names " << var);
    }
    CHECK(seen > 0);
}

TEST_CASE("project trust: only a person's project.create trusts what it made, and never inside an untrusted project") {
    Trust t;
    const stdfs::path plain = t.work.path / "plain";
    REQUIRE(create_project(fs::path_to_utf8(plain), "2d-empty", {}).ok());
    write_text(plain / "tools/x.js",
               "export default { name: 'a.b', capabilities: ['read', 'state', 'writeProject'] };\n");
    {
        CommandCallerScope mcp(CommandCaller::Mcp);
        CHECK_FALSE(trust_project_created_by_command(plain));
    }
    CHECK_FALSE(project_trusted(plain));
    {
        CommandCallerScope agent(CommandCaller::Agent);
        CHECK_FALSE(trust_project_created_by_command(plain));
    }
    CHECK_FALSE(project_trusted(plain));
    // a project made inside a project nobody trusted (its tools would run as the new project's)
    const stdfs::path nested = plain / "nested";
    write_text(nested / "factoria.json", R"({"format":"factoria.project/1","id":"com.test.nested","name":"Nested"})");
    write_text(nested / "tools/y.js",
               "export default { name: 'a.c', capabilities: ['read', 'state', 'writeProject'] };\n");
    CHECK_FALSE(trust_project_created_by_command(nested));
    CHECK_FALSE(project_trusted(nested));
    // the person's call, but from inside another command (a project's JS tool a person runs, with writeAnywhere):
    // script code reaches project.create through the registry, so a nested call never trusts
    {
        CommandRegistry reg;
        CommandInfo inner;
        inner.name = "test.inner";
        inner.summary = "Asks for trust the way project.create does.";
        inner.description = "Test command.";
        inner.readOnly = true;
        bool granted = true;
        reg.add(inner, [&](const Json&) {
            granted = trust_project_created_by_command(plain);
            return Json::object();
        });
        CommandInfo outer;
        outer.name = "test.outer";
        outer.summary = "Calls another command, as a tool does.";
        outer.description = "Test command.";
        outer.readOnly = true;
        reg.add(outer, [&](const Json&) {
            reg.call("test.inner", Json::object());
            return Json::object();
        });
        CHECK(command_caller() == CommandCaller::User);
        CHECK(reg.call("test.outer", Json::object()).ok);
        CHECK_FALSE(granted);
        CHECK_FALSE(project_trusted(plain));
        // the same command called straight by the person: the one call level of project.create itself
        granted = false;
        CHECK(reg.call("test.inner", Json::object()).ok);
        CHECK(granted);
        CHECK(project_trusted(plain));
        REQUIRE(forget_project_trust(plain).ok());
        CHECK_FALSE(project_trusted(plain));
    }
    // the person at the terminal
    CHECK(trust_project_created_by_command(plain));
    CHECK(project_trusted(plain));
    CHECK(trust_project_created_by_command(nested));  // its parent project is trusted now
    CHECK(project_trusted(nested));
}

TEST_CASE("project trust: a project.create that script code calls never trusts, even at call depth 1") {
    Trust t;
    const stdfs::path plain = t.work.path / "scripted";
    REQUIRE(create_project(fs::path_to_utf8(plain), "2d-empty", {}).ok());
    write_text(plain / "tools/x.js",
               "export default { name: 'a.b', capabilities: ['read', 'state', 'writeProject'] };\n");
    CHECK_FALSE(script_code_running());
    CHECK(command_call_depth() == 0);
    {
        ScriptCodeScope script;  // what the script system raises around a command a test, a tool or a game script calls
        CHECK(script_code_running());
        {
            ScriptCodeScope inner;  // nests
        }
        CHECK(script_code_running());
        CHECK_FALSE(trust_project_created_by_command(plain));
        CHECK_FALSE(project_trusted(plain));
    }
    CHECK_FALSE(script_code_running());
    CHECK(trust_project_created_by_command(plain));  // the person's own call, as before
    CHECK(project_trusted(plain));
}

TEST_CASE("project trust: the library's folder is told by the file system's rule for names, not always by bytes") {
    using tooling_detail::library_folder_matches;
    CHECK_FALSE(library_folder_matches(std::nullopt, "build"));
    CHECK(library_folder_matches(std::string("build"), "build"));
    CHECK_FALSE(library_folder_matches(std::string("build"), "other"));
#if defined(_WIN32) || defined(__APPLE__)
    CHECK(library_folder_matches(std::string("Build"), "build"));  // one folder there
    CHECK(library_folder_matches(std::string("build"), "BUILD"));
#else
    CHECK_FALSE(library_folder_matches(std::string("Build"), "build"));  // two folders here
#endif
}

TEST_CASE("project trust: the hashes a status computes are reused by project_trusted, so the editor's UI thread does "
          "not hash") {
    Trust t;
    set_project_trust_cache_settle_for_test(0);  // keep what was just written: what a long-lived editor sees later
    const stdfs::path dir = t.project("game");
    write_text(dir / "tools/x.js", kWideTool);
    write_text(dir / "tools/lib.js", "export const a = 1;\n");
    REQUIRE(grant_project_trust(dir, TrustMode::Version).ok());
    std::this_thread::sleep_for(std::chrono::milliseconds(50));  // the files' times are older than the settle time
    const ProjectTrustStatus st = project_trust_status(dir);     // the worker's check
    CHECK(st.trusted);
    const std::uint64_t afterStatus = project_trust_files_hashed_for_test();
    CHECK(afterStatus > 0);
    CHECK(project_trusted(dir));  // the UI thread's check
    CHECK(project_trusted(dir));
    CHECK(project_trust_files_hashed_for_test() == afterStatus);
    // a different LENGTH on purpose: the cache compares size and modification time, and the time steps by about 15 ms on
    // Windows, so a same-size rewrite could pass for unchanged there
    write_text(dir / "tools/lib.js", "export const a = 1; export const b = 2222222;\n");  // a change is still seen
    CHECK_FALSE(project_trusted(dir));
    CHECK(project_trust_files_hashed_for_test() > afterStatus);
    set_project_trust_cache_settle_for_test(-1);
}

TEST_CASE("project trust: a folder trusted under one project id asks again when factoria.json names another") {
    Trust t;
    const stdfs::path dir = t.project("game", R"({"demo":{"path":"plugins/demo"}})");
    write_text(lib(dir / "plugins/demo"), "v1");
    REQUIRE(grant_project_trust(dir, TrustMode::Folder).ok());
    CHECK(project_trusted(dir));
    const Json record = parse_json(testing::read_all(t.record)).value();
    const Json entry = record.value("projects", Json::object()).value(project_trust_key(dir), Json::object());
    CHECK(entry.value("projectId", std::string()) == "com.test.trust");
    write_text(
        dir / "factoria.json",
        R"({"format":"factoria.project/1","id":"com.other.game","name":"Other","plugins":{"demo":{"path":"plugins/demo"}}})");
    CHECK_FALSE(project_trusted(dir));
    const ProjectTrustStatus st = project_trust_status(dir);
    CHECK(st.needsDecision);
    CHECK(has_line(st.changes, "com.other.game"));
    REQUIRE(grant_project_trust(dir, TrustMode::Folder).ok());
    CHECK(project_trusted(dir));
}

TEST_CASE("project trust: a plugin's build folder is hashed through its links inside, without its debug files") {
    Trust t;
    const stdfs::path dir = t.project("game", R"({"demo":{"path":"plugins/demo"}})");
    const stdfs::path library = lib(dir / "plugins/demo");
    write_text(library, "v1");
    const stdfs::path build = library.parent_path();
    REQUIRE(grant_project_trust(dir, TrustMode::Version).ok());
    // debug symbols and link-time files are not code the loader runs: left out inside a build output folder
    write_text(build / "build/demo.pdb", "symbols");
    write_text(build / "build/demo.dSYM/Contents/Resources/DWARF/demo", "dwarf");
    write_text(build / "CMakeFiles/demo.dir/demo.o", "object");
    write_text(build / "cmake-build-debug/demo.map", "map");
    write_text(build / "obj/x64/demo.lib", "lib");
    CHECK(project_trusted(dir));
    // beside the library the same names are files like any other: a payload could hide under them
    for (const char* name :
         {"demo.pdb", "hidden.o", "hidden.lib", "hidden.map", "demo.dSYM/Contents/Resources/DWARF/demo"}) {
        INFO(name);
        CHECK(project_trusted(dir));
        write_text(build / name, "payload");
        CHECK_FALSE(project_trusted(dir));
        REQUIRE(grant_project_trust(dir, TrustMode::Version).ok());
        CHECK(project_trusted(dir));
    }
    write_text(build / "data.bin", "d");
    CHECK_FALSE(project_trusted(dir));  // any other file is

    // a link to a folder inside the project is followed
    const stdfs::path shared = dir / "shared";
    write_text(shared / "dep.bin", "1");
    std::error_code ec;
    stdfs::create_directory_symlink(shared, build / "linked", ec);
    if (ec) {
        MESSAGE("no folder links on this computer (" << ec.message() << "): the link case is not checked");
        return;
    }
    stdfs::create_directory_symlink(build, build / "loop", ec);  // a link back up is walked once, never forever
    REQUIRE(grant_project_trust(dir, TrustMode::Version).ok());
    CHECK(project_trusted(dir));
    write_text(shared / "dep.bin", "22");
    CHECK_FALSE(project_trusted(dir));

    // a link out of the project is not walked: incomplete, folder trust only
    const stdfs::path ext = t.work.path / "ext";
    write_text(ext / "dep.bin", "1");
    stdfs::create_directory_symlink(ext, build / "out", ec);
    REQUIRE_FALSE(ec);
    const ProjectTrustStatus st = project_trust_status(dir);
    CHECK(st.incomplete);
    CHECK(has_line(st.problems, "to a folder outside"));
    CHECK_FALSE(grant_project_trust(dir, TrustMode::Version).ok());
    CHECK_FALSE(project_trusted(dir));
}

TEST_CASE(
    "project trust: apply_project_trust gates a host's engine by the record, the environment and the library's bytes") {
    Trust t;
    const stdfs::path dir = t.project("game", R"({"demo":{"path":"plugins/demo"}})");
    write_text(lib(dir / "plugins/demo"), "library v1");
    const std::string utf8 = fs::path_to_utf8(dir);
    const std::string library = fs::path_to_utf8(lib(dir / "plugins/demo"));

    EngineConfig cfg;
    CHECK_FALSE(static_cast<bool>(cfg.projectTrusted));  // the default is not trusted
    apply_project_trust(cfg, utf8);
    REQUIRE(static_cast<bool>(cfg.projectTrusted));
    REQUIRE(static_cast<bool>(cfg.pluginLibraryUnchanged));
    CHECK_FALSE(cfg.projectTrusted());  // asked when the engine needs it: nothing recorded

    // The record: trusted by version. The library is the file that was hashed, so it may open; one swapped after the check
    // (the answer is asked, then the file changes, then the engine opens it) may not.
    REQUIRE(grant_project_trust(dir, TrustMode::Version).ok());
    CHECK(cfg.projectTrusted());
    std::string why;
    CHECK(cfg.pluginLibraryUnchanged(library, why));
    write_text(lib(dir / "plugins/demo"), "library v2, swapped");
    CHECK_FALSE(cfg.pluginLibraryUnchanged(library, why));
    CHECK(why.find("changed after the project was checked") != std::string::npos);
    CHECK(why.find(library) != std::string::npos);
    CHECK_FALSE(cfg.projectTrusted());  // and a new check sees the change too
    // A "no" keeps no hashes: nothing opens after it anyway, and there is nothing to compare.
    CHECK(cfg.pluginLibraryUnchanged(library, why));

    // A folder trust accepts whatever changes: no hash was taken, so nothing is held to one.
    REQUIRE(grant_project_trust(dir, TrustMode::Folder).ok());
    CHECK(cfg.projectTrusted());
    write_text(lib(dir / "plugins/demo"), "library v3");
    CHECK(cfg.pluginLibraryUnchanged(library, why));

    // The environment variable, as the factoria command line reads it: the machine's owner names the folder.
    REQUIRE(forget_project_trust(dir).ok());
    CHECK_FALSE(cfg.projectTrusted());
    {
        const HonourEnv cli;
        put_env("FACTORIA_TRUSTED_PROJECTS", utf8);
        CHECK(cfg.projectTrusted());
        put_env("FACTORIA_TRUSTED_PROJECTS", "");
        CHECK_FALSE(cfg.projectTrusted());
    }
    // Where the variable is not honoured (the editor, mcp, dap), naming the folder trusts nothing.
    put_env("FACTORIA_TRUSTED_PROJECTS", utf8);
    CHECK_FALSE(cfg.projectTrusted());
    put_env("FACTORIA_TRUSTED_PROJECTS", "");
}
