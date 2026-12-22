// No test reads or writes the developer's project trust record (~/.factoria/project-trust.json, %APPDATA%\factoria on
// Windows). The record path is only computed here unless it is known to be in a temporary folder.
#include <doctest.h>

#include <cstdlib>
#include <filesystem>
#include <map>
#include <string>
#include <vector>

#ifdef _WIN32
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
// windows.h first: shlobj.h needs its types.
#include <shlobj.h>
#else
#include <pwd.h>
#include <unistd.h>
#endif

#include "fa/core/fs.h"
#include "fa/core/json.h"
#include "fa/core/process.h"
#include "fa/tooling/project_trust.h"

namespace {
namespace stdfs = std::filesystem;

// The developer's own records, asked of the system and not of the environment (which a test may have changed).
std::vector<stdfs::path> developer_records() {
    std::vector<stdfs::path> files;
#ifdef _WIN32
    wchar_t buffer[MAX_PATH];
    if (SUCCEEDED(SHGetFolderPathW(nullptr, CSIDL_APPDATA, nullptr, SHGFP_TYPE_CURRENT, buffer)))
        files.push_back(stdfs::path(buffer) / L"factoria" / L"project-trust.json");
    if (SUCCEEDED(SHGetFolderPathW(nullptr, CSIDL_PROFILE, nullptr, SHGFP_TYPE_CURRENT, buffer)))
        files.push_back(stdfs::path(buffer) / L".factoria" / L"project-trust.json");
#else
    if (const passwd* who = getpwuid(getuid()); who && who->pw_dir)
        files.push_back(stdfs::path(who->pw_dir) / ".factoria" / "project-trust.json");
#endif
    return files;
}

bool is_developers_record(const std::string& file) {
    const stdfs::path p = fa::fs::path_from_utf8(file).lexically_normal();
    for (const stdfs::path& real : developer_records())
        if (p == real.lexically_normal()) return true;
    return false;
}
}  // namespace

// doctest runs the files in order, so this looks at what the cases of cli_test.cpp left behind.
TEST_CASE("test isolation: after the CLI tests ran in this process, the trust record is not the developer's") {
    REQUIRE_FALSE(developer_records().empty());
    const std::string file = fa::project_trust_file();  // only computes the path
    CHECK_MESSAGE(!is_developers_record(file), "a `factoria new` run by a later test would write ", file);
}

TEST_CASE("test isolation: FACTORIA_AI_CONFIG and FACTORIA_PROJECT_TRUST_FILE move the record the CLI writes") {
    const char* exe = std::getenv("FA_FACTORIA_EXE");
    if (exe == nullptr || *exe == '\0') {
        MESSAGE("FA_FACTORIA_EXE is not set (run this through ctest): the child process cases are skipped");
        return;
    }
    const stdfs::path root = fa::fs::make_temp_dir("fa_cli_isolation").value();
    const std::string home = fa::fs::path_to_utf8(root / "home");
    stdfs::create_directories(root / "home");
    stdfs::create_directories(root / "user");
    auto make = [&](const std::string& name, const std::string& trustFile) {
        fa::ProcessOptions o;
        o.argv = {exe, "new", fa::fs::path_to_utf8(root / name), "--template", "2d-empty"};
        o.env = {{"HOME", home},
                 {"USERPROFILE", home},
                 {"APPDATA", home},
                 {"FACTORIA_AI_CONFIG", fa::fs::path_to_utf8(root / "user" / "ai.json")},
                 {"FACTORIA_PROJECT_TRUST_FILE", trustFile}};
        o.timeoutSeconds = 180;
        auto r = fa::run_process(o);
        REQUIRE(r.ok());
        REQUIRE_MESSAGE(r->exitCode == 0, r->stdoutText, r->stderrText);
    };
    auto projects_in = [](const stdfs::path& record) {
        auto text = fa::fs::read_text(fa::fs::path_to_utf8(record));
        if (!text) return std::size_t{0};
        const fa::Json j = fa::parse_json_lenient(*text);
        return j.is_object() && j.contains("projects") ? j["projects"].size() : std::size_t{0};
    };
    make("by-user-folder", "");
    CHECK(projects_in(root / "user" / "project-trust.json") == 1);
    make("by-trust-file", fa::fs::path_to_utf8(root / "other" / "record.json"));
    CHECK(projects_in(root / "other" / "record.json") == 1);
    CHECK(projects_in(root / "user" / "project-trust.json") == 1);
    std::error_code ec;
    CHECK_FALSE(stdfs::exists(root / "home" / ".factoria" / "project-trust.json", ec));
    CHECK_FALSE(stdfs::exists(root / "home" / "factoria" / "project-trust.json", ec));
    fa::fs::remove_tree(root, ec);
}
