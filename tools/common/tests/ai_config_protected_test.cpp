// No command writes, edits or deletes the files that decide what AI tools may run in a project (`.claude/`, `.codex/`,
// `.cursor/`, `.gemini/`, `.vscode/`, `.mcp.json`); reading and listing them works, and the engine's own writers still do.
#include <doctest.h>

#include <filesystem>
#include <string>

#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/json.h"
#include "fa/core/strings.h"
#include "fa/runtime/engine.h"
#include "fa/tooling/project_fs.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/tooling.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* const kConfigFiles[] = {".mcp.json",        ".claude/settings.json", ".codex/config.toml",
                                    ".cursor/mcp.json", ".gemini/settings.json", ".vscode/tasks.json"};
constexpr const char* kOriginal = "{ \"keep\": \"needle-of-the-user\" }\n";

struct ConfigProject {
    testing::TempDir tmp;
    CommandRegistry reg;
    ConfigProject() {
        testing::write_all(tmp.path / "factoria.json",
                           R"({"format":"factoria.project/1","id":"com.test.aiconfig","name":"AiConfig"})");
        for (const char* rel : kConfigFiles) testing::write_all(tmp.path / rel, kOriginal);
        register_fs_commands(reg, tmp.str());
    }
    bool untouched(const char* rel) const {
        std::error_code ec;
        return stdfs::exists(tmp.path / rel, ec) && testing::read_all(tmp.path / rel) == kOriginal;
    }
};

}  // namespace

TEST_CASE("AI configuration files: the error of a command says they decide what AI tools may run") {
    ConfigProject p;
    auto r = p.reg.call("fs.write", Json::object({{"path", ".mcp.json"}, {"content", "{}"}}));
    REQUIRE_FALSE(r.ok);
    const std::string text = to_lower(r.error.dump());
    CAPTURE(text);
    const bool namesAi = text.find("ai tool") != std::string::npos || text.find("ai client") != std::string::npos ||
                         text.find("ai agent") != std::string::npos || text.find("ai assistant") != std::string::npos;
    CHECK(namesAi);
    CHECK(text.find("run") != std::string::npos);
}

TEST_CASE("AI configuration files: fs.write refuses them, new or existing, in any spelling") {
    ConfigProject p;
    for (const char* rel : kConfigFiles) {
        CAPTURE(std::string(rel));
        auto r = p.reg.call("fs.write", Json::object({{"path", rel}, {"content", "{}"}}));
        CHECK_FALSE(r.ok);
        CHECK(p.untouched(rel));
    }
    for (const char* rel : {".MCP.json", ".Claude/settings.json", "./.mcp.json", "a/../.vscode/tasks.json"}) {
        CAPTURE(std::string(rel));
        CHECK_FALSE(p.reg.call("fs.write", Json::object({{"path", rel}, {"content", "{}"}})).ok);
    }
    for (const char* rel : kConfigFiles) {
        CAPTURE(std::string(rel));
        CHECK(p.untouched(rel));
    }
    // A file that does not exist yet is refused too, and not created.
    for (const char* rel : {".claude/settings.local.json", ".vscode/mcp.json", ".gemini/new.json"}) {
        CAPTURE(std::string(rel));
        CHECK_FALSE(p.reg.call("fs.write", Json::object({{"path", rel}, {"content", "{}"}})).ok);
        std::error_code ec;
        CHECK_FALSE(stdfs::exists(p.tmp.path / rel, ec));
    }
    // What only looks like one of them is written as before.
    for (const char* rel : {"data/mcp.json", ".mcp.json.bak", ".claudex/a.json"}) {
        CAPTURE(std::string(rel));
        CHECK(p.reg.call("fs.write", Json::object({{"path", rel}, {"content", "{}"}})).ok);
    }
}

TEST_CASE("AI configuration files: fs.edit and fs.delete refuse them") {
    ConfigProject p;
    for (const char* rel : kConfigFiles) {
        CAPTURE(std::string(rel));
        CHECK_FALSE(p.reg.call("fs.edit", Json::object({{"path", rel}, {"find", "keep"}, {"replace", "gone"}})).ok);
        CHECK(p.untouched(rel));
    }
    for (const char* rel : kConfigFiles) {
        CAPTURE(std::string(rel));
        CHECK_FALSE(p.reg.call("fs.delete", Json::object({{"path", rel}})).ok);
        std::error_code ec;
        CHECK(stdfs::exists(p.tmp.path / rel, ec));
    }
    for (const char* folder : {".claude", ".codex", ".cursor", ".gemini", ".vscode", ".VSCode"}) {
        CAPTURE(std::string(folder));
        CHECK_FALSE(p.reg.call("fs.delete", Json::object({{"path", folder}, {"recursive", true}})).ok);
    }
    for (const char* rel : kConfigFiles) {
        CAPTURE(std::string(rel));
        std::error_code ec;
        CHECK(stdfs::exists(p.tmp.path / rel, ec));
    }
}

TEST_CASE("AI configuration files: fs.write through a link into .claude is refused") {
    ConfigProject p;
    std::error_code ec;
    stdfs::create_directory_symlink(p.tmp.path / ".claude", p.tmp.path / "meta", ec);
    if (ec) {
        MESSAGE("no folder links on this computer (" << ec.message() << "): the link case is not checked");
        return;
    }
    CHECK_FALSE(p.reg.call("fs.write", Json::object({{"path", "meta/settings.json"}, {"content", "{}"}})).ok);
    CHECK(p.untouched(".claude/settings.json"));
}

TEST_CASE("AI configuration files: a command's output path (resolve_write_path) cannot name them") {
    ConfigProject p;
    const std::string dir = p.tmp.str();
    for (const char* rel : kConfigFiles) {
        CAPTURE(std::string(rel));
        auto r = resolve_write_path(dir, rel);
        CHECK_FALSE(r.ok());
        if (!r.ok()) CHECK(fs::path_error_code(r.error()) == "managed_path_denied");
        // The command-line user may name an absolute path, but not one of these files of the project.
        CHECK_FALSE(resolve_write_path(dir, fs::path_to_utf8(p.tmp.path / rel)).ok());
    }
}

TEST_CASE("AI configuration files: scene.save cannot write one") {
    testing::TempDir tmp;
    const stdfs::path dir = tmp.path / "game";
    REQUIRE(create_project(fs::path_to_utf8(dir), "2d-empty", {}).ok());
    const std::string mcp = testing::read_all(dir / ".mcp.json");
    EngineConfig cfg;
    cfg.projectDir = fs::path_to_utf8(dir);
    cfg.graphics = false;
    cfg.headless = true;
    cfg.audioDevice = false;
    cfg.hotReload = false;
    cfg.memoryStorage = true;
    cfg.platformBackend = "fake";
    const stdfs::path oldRoot = fs::project_root();
    {
        Engine engine;
        std::string err;
        REQUIRE_MESSAGE(engine.init(cfg, nullptr, &err), err);
        for (const char* rel : {".mcp.json", ".vscode/x.scene.json", ".claude/x.scene.json"}) {
            CAPTURE(std::string(rel));
            CHECK_FALSE(engine.commands().call("scene.save", Json::object({{"path", rel}})).ok);
        }
        engine.shutdown();
    }
    fs::set_project_root(oldRoot);
    CHECK(testing::read_all(dir / ".mcp.json") == mcp);
    std::error_code ec;
    CHECK_FALSE(stdfs::exists(dir / ".vscode/x.scene.json", ec));
    CHECK_FALSE(stdfs::exists(dir / ".claude/x.scene.json", ec));
}

TEST_CASE("AI configuration files: reading and listing them stays allowed") {
    ConfigProject p;
    for (const char* rel : kConfigFiles) {
        CAPTURE(std::string(rel));
        auto r = p.reg.call("fs.read", Json::object({{"path", rel}}));
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        CHECK(r.result["content"].get<std::string>().find("needle-of-the-user") != std::string::npos);
    }
    auto list = p.reg.call("fs.list", Json::object({{"recursive", true}}));
    REQUIRE_MESSAGE(list.ok, list.error.dump());
    const std::string listed = list.result.dump();
    for (const char* rel : kConfigFiles) CHECK_MESSAGE(listed.find(rel) != std::string::npos, std::string(rel));
}

TEST_CASE("AI configuration files: a new project still gets its .mcp.json") {
    testing::TempDir tmp;
    const stdfs::path dir = tmp.path / "game";
    REQUIRE(create_project(fs::path_to_utf8(dir), "2d-empty", {}).ok());
    const Json mcp = parse_json_lenient(testing::read_all(dir / ".mcp.json"));
    REQUIRE(mcp.is_object());
    CHECK(mcp.contains("mcpServers"));
}
