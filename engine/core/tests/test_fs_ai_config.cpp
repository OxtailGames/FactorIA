// The files that decide what AI tools may run in a project (`.claude/`, `.codex/`, `.cursor/`, `.gemini/`, `.vscode/` and the
// project's `.mcp.json`) are managed paths: nothing that goes through the write check of fa::fs writes them, in any spelling.
#include <doctest.h>

#include <chrono>
#include <filesystem>
#include <fstream>
#include <string>

#include "fa/core/fs.h"
#include "fa/core/strings.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

struct AiProject {
    stdfs::path base, proj;
    stdfs::path oldRoot, oldUser;
    AiProject() {
        oldUser = fs::user_dir();  // before the root moves: user_dir() fixes its default on the first call
        oldRoot = fs::project_root();
        base = stdfs::temp_directory_path() /
               ("fa_test_aiconfig_" + std::to_string(std::chrono::steady_clock::now().time_since_epoch().count()));
        std::error_code ec;
        stdfs::remove_all(base, ec);
        proj = base / "proj";
        stdfs::create_directories(proj);
        fs::set_project_root(proj);
        fs::set_user_dir(proj / ".factoria" / "save");
        fs::set_export_dir({});
    }
    ~AiProject() {
        fs::set_export_dir({});
        fs::set_user_dir(oldUser);
        fs::set_project_root(oldRoot);
        std::error_code ec;
        stdfs::remove_all(base, ec);
    }
};

const char* const kProtected[] = {".claude",
                                  ".claude/settings.json",
                                  ".claude/settings.local.json",
                                  ".claude/agents/a.md",
                                  ".codex",
                                  ".codex/config.toml",
                                  ".cursor",
                                  ".cursor/mcp.json",
                                  ".gemini",
                                  ".gemini/settings.json",
                                  ".vscode",
                                  ".vscode/mcp.json",
                                  ".vscode/tasks.json",
                                  ".mcp.json"};

const char* const kOtherCase[] = {
    ".CLAUDE/settings.json", ".Claude",   ".Codex/config.toml", ".CURSOR/mcp.json", ".Gemini/settings.json",
    ".VSCode/tasks.json",    ".MCP.JSON", ".Mcp.Json"};

const char* const kOtherSpelling[] = {"./.mcp.json",
                                      "./.claude/settings.json",
                                      "a/../.mcp.json",
                                      "scenes/x/../../.vscode/tasks.json",
                                      "a/.././.codex/config.toml",
                                      ".claude\\settings.json",
                                      ".cursor//mcp.json"};

// Names that only look like the protected ones, and the scratch folder, stay writable.
const char* const kStillWritable[] = {".mcp.json.bak",
                                      "mcp.json",
                                      "data/mcp.json",
                                      "data/.mcp.json",
                                      ".claudex/a.json",
                                      ".claude_old/a.json",
                                      ".vscode-old/tasks.json",
                                      "vscode/tasks.json",
                                      ".gitignore",
                                      "AGENTS.md",
                                      "CLAUDE.md",
                                      ".factoria/tmp/.mcp.json",
                                      ".factoria/tmp/.claude/settings.json"};

}  // namespace

TEST_CASE("fs: the AI tools' configuration files are managed paths") {
    AiProject p;
    for (const char* bad : kProtected) {
        CAPTURE(std::string(bad));
        CHECK(fs::is_managed_path(bad));
        CHECK_FALSE(fs::check_writable(bad).ok());
    }
    for (const char* ok : kStillWritable) {
        CAPTURE(std::string(ok));
        CHECK(fs::check_writable(ok).ok());
    }
}

TEST_CASE("fs: the AI tools' configuration files are refused in any letter case and in any spelling") {
    AiProject p;
    for (const char* bad : kOtherCase) {
        CAPTURE(std::string(bad));
        CHECK(fs::is_managed_path(bad));
        CHECK_FALSE(fs::check_writable(bad).ok());
    }
    for (const char* bad : kOtherSpelling) {
        CAPTURE(std::string(bad));
        CHECK_FALSE(fs::check_writable(bad).ok());
    }
    for (const char* rel : {".mcp.json", ".claude/settings.json", ".VSCode/tasks.json"}) {
        const std::string abs = (p.proj / rel).generic_string();
        CAPTURE(abs);
        CHECK_FALSE(fs::check_writable(abs).ok());
    }
}

TEST_CASE("fs: a protected name with invisible characters in it is refused") {
    // a Mac disk of the older format leaves these characters out when it compares names
    AiProject p;
    for (const char* bad : {".mcp.js\xE2\x80\x8Con", "\xEF\xBB\xBF.claude/settings.json",
                            ".vs\xE2\x80\x8D"
                            "code/tasks.json",
                            ".cur\xE2\x81\xAAsor/mcp.json"}) {
        CAPTURE(std::string(bad));
        CHECK_FALSE(fs::check_writable(bad).ok());
        CHECK_FALSE(fs::resolve_for_write(bad, fs::WriteRoot::Project, false).ok());
    }
    for (const char* bad : {".gi\xE2\x80\x8Ct/config", ".facto\xE2\x80\x8Dria/project.json"}) {
        CAPTURE(std::string(bad));
        CHECK_FALSE(fs::resolve_for_write(bad, fs::WriteRoot::Project, false).ok());
    }
    CHECK(fs::check_writable("notes\xE2\x80\x8C.md").ok());
}

TEST_CASE("fs: the refusal of an AI configuration file says why, and that the user edits it") {
    AiProject p;
    for (const char* bad : {".mcp.json", ".claude/settings.json"}) {
        CAPTURE(std::string(bad));
        auto r = fs::check_writable(bad);
        REQUIRE_FALSE(r.ok());
        const std::string text = to_lower(r.error().message + " " + r.error().hint);
        CAPTURE(text);
        const bool namesAi = text.find("ai tool") != std::string::npos || text.find("ai client") != std::string::npos ||
                             text.find("ai agent") != std::string::npos ||
                             text.find("ai assistant") != std::string::npos;
        CHECK(namesAi);
        CHECK(text.find("run") != std::string::npos);
        const bool userEdits = text.find("you") != std::string::npos || text.find("user") != std::string::npos ||
                               text.find("by hand") != std::string::npos;
        CHECK(userEdits);
    }
}

TEST_CASE("resolve_for_write: the AI tools' configuration files are denied, and only the engine's writers opt in") {
    AiProject p;
    auto code_of = [](const Result<stdfs::path>& r) {
        return r.ok() ? std::string("ok") : std::string(fs::path_error_code(r.error()));
    };
    for (const char* bad :
         {".mcp.json", ".claude/settings.json", ".codex/config.toml", ".cursor/mcp.json", ".gemini/settings.json",
          ".vscode/mcp.json", ".Claude/settings.json", ".MCP.json", "./.mcp.json", "a/../.vscode/tasks.json"}) {
        CAPTURE(std::string(bad));
        CHECK(code_of(fs::resolve_for_write(bad, fs::WriteRoot::Project, false)) == "managed_path_denied");
        // A caller that may write anywhere does not get them either.
        CHECK(code_of(fs::resolve_for_write(bad, fs::WriteRoot::Project, true)) == "managed_path_denied");
        CHECK(fs::resolve_for_write(bad, fs::WriteRoot::Project, false, fs::ManagedFolders::Allow).ok());
    }
    for (const char* rel : {".mcp.json", ".claude/settings.json"}) {
        const std::string abs = fs::path_to_utf8(p.proj / rel);
        CAPTURE(abs);
        CHECK(code_of(fs::resolve_for_write(abs, fs::WriteRoot::Project, true)) == "managed_path_denied");
    }
    // Windows drops a trailing dot or space, so these name the same files.
    for (const char* bad : {".mcp.json.", ".claude./settings.json", ".vscode /tasks.json"}) {
        CAPTURE(std::string(bad));
        const std::string code = code_of(fs::resolve_for_write(bad, fs::WriteRoot::Project, false));
        CHECK((code == "managed_path_denied" || code == "invalid_path"));
    }
    for (const char* ok : {".mcp.json.bak", ".claudex/a.json", "data/mcp.json", ".factoria/tmp/.mcp.json"}) {
        CAPTURE(std::string(ok));
        CHECK(fs::resolve_for_write(ok, fs::WriteRoot::Project, false).ok());
    }
}

TEST_CASE("resolve_for_write: a link that leads to an AI configuration file is denied too") {
    AiProject p;
    stdfs::create_directories(p.proj / ".claude");
    std::ofstream(p.proj / ".mcp.json") << "{}";
    std::error_code folderEc, fileEc;
    stdfs::create_directory_symlink(p.proj / ".claude", p.proj / "meta", folderEc);
    stdfs::create_symlink(p.proj / ".mcp.json", p.proj / "servers.json", fileEc);
    if (folderEc || fileEc) {
        MESSAGE("symlinks cannot be created here: the link cases are skipped");
        return;
    }
    for (const char* bad : {"meta/settings.json", "servers.json"}) {
        CAPTURE(std::string(bad));
        auto r = fs::resolve_for_write(bad, fs::WriteRoot::Project, false);
        REQUIRE_FALSE(r.ok());
        CHECK(std::string(fs::path_error_code(r.error())) == "managed_path_denied");
    }
}
