// Project trust (fa/tooling/project_trust.h): the record, the status of a project, the static capability scan, and that no command
// can grant. Every test points the record at a file of its own (set_project_trust_file_for_test): the user's real
// project-trust.json is never touched.
#include <doctest.h>

#include <algorithm>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <string>

#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/json.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/plugins.h"
#include "fa/runtime/project.h"
#include "fa/tooling/project_trust.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/tooling.h"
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
    return std::any_of(lines.begin(), lines.end(), [&](const std::string& l) { return l.find(part) != std::string::npos; });
}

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
    const stdfs::path dir = t.project(
        "game", "{\"steam\":{\"path\":\"" + fs::path_to_utf8(elsewhere) +
                    "\"},\"env\":{\"path\":\"${FA_TRUST_TEST_PLUGIN}\"},\"up\":{\"path\":\"../elsewhere/steam\"},\"own\":{\"path\":\"plugins/own\"}}");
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
        write_text(dir / "factoria.json",
                   R"({"format":"factoria.project/1","id":"com.test.trust","name":"Trust","plugins":{"demo":{"path":"plugins/demo","optional":true}}})");
        st = project_trust_status(dir);
        CHECK_FALSE(st.trusted);
        CHECK(find_item(st, TrustItemKind::PluginsSection, "plugins")->status == TrustItemStatus::Changed);
    }
    SUBCASE("the same section written in another key order is the same section") {
        write_text(dir / "factoria.json",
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
    write_text(dir / "tools/spawn.js", "export default { name: 'g.spawn', capabilities: ['read', 'state', 'writeProject'] };\n");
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
        std::transform(lower.begin(), lower.end(), lower.begin(), [](unsigned char c) { return char(std::tolower(c)); });
        return lower;
    }());
    // a grant made under one spelling counts under the other
    write_text(dir / "tools/x.js", "export default { name: 'a.b', capabilities: ['read', 'state', 'writeProject'] };\n");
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
        auto d = scan_declared_capabilities("export default { name: 'a.b', capabilities: ['read', \"state\"], run() {} };", true);
        CHECK(d.source == "declared");
        CHECK(d.names == V{"read", "state"});
        CHECK_FALSE(d.wide);
    }
    SUBCASE("wide: anything beyond read and state") {
        auto d = scan_declared_capabilities("export default { capabilities: ['read','writeProject','process'] };", true);
        CHECK(d.wide);
        CHECK(d.names == V{"read", "writeProject", "process"});
    }
    SUBCASE("a quoted key and a single string") {
        auto d = scan_declared_capabilities("export default { 'capabilities': 'read' };", true);
        CHECK(d.source == "declared");
        CHECK(d.names == V{"read"});
    }
    SUBCASE("a variable, a spread or a call cannot be read: unknown, wide") {
        for (const char* src : {"const c = ['read']; export default { capabilities: c };",
                                "export default { capabilities: [...base, 'read'] };",
                                "export default { capabilities: pick() };",
                                "export default { capabilities: ['re' + 'ad'] };"}) {
            auto d = scan_declared_capabilities(src, true);
            CHECK(d.source == "unknown");
            CHECK(d.names == V{"unknown"});
            CHECK(d.wide);
        }
    }
    SUBCASE("a declaration in a comment or a string is not a declaration") {
        auto d = scan_declared_capabilities(
            "// capabilities: ['process']\nconst s = \"capabilities: ['network']\";\nexport default { name: 'a.b', readOnly: true };", true);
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
        std::transform(lower.begin(), lower.end(), lower.begin(), [](unsigned char ch) { return char(std::tolower(ch)); });
        if (lower.find("trust") == std::string::npos) continue;
        ++seen;
        INFO(c->name);
        CHECK(c->readOnly);
        CHECK(c->capabilities == capability_sets::reads());
        for (const char* verb : {"grant", "forget", "set", "accept", "allow"}) CHECK(lower.find(verb) == std::string::npos);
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
    write_text(dir / "tools/later.js", "export default { name: 'a.b', capabilities: ['read', 'state', 'writeProject'] };\n");
    CHECK(project_trusted(dir));
    // a folder somebody else made (a copy of a downloaded project) is not trusted by being there
    const stdfs::path foreign = t.project("downloaded", R"({"demo":{"path":"plugins/demo"}})");
    CHECK_FALSE(project_trusted(foreign));
    // the creators call trust_created_project; the record then holds exactly the new folder
    trust_created_project(foreign);
    CHECK(project_trusted(foreign));
    engine.shutdown();
}
