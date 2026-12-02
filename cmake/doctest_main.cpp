#define DOCTEST_CONFIG_IMPLEMENT
#include <doctest.h>

#include <cctype>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <iostream>
#include <random>
#include <set>
#include <string>
#include <vector>

// The test executables of fa_authoring and of every module above it (tooling, mcp, dap, ai, editor, cli) see the header of
// fa_authoring through their link dependencies and get its commands in every Engine; the runtime's own tests do not link it,
// so they test exactly what the player has (docs/design/ARCHITECTURE.md, "Repository layout").
#if defined(__has_include)
#if __has_include("fa/authoring/authoring.h")
#include "fa/authoring/authoring.h"
#define FA_TEST_HAS_AUTHORING 1
#endif
#endif

#if defined(_MSC_VER) && !defined(_DLL)
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#endif

namespace {

std::string lower_ascii(std::string s) {
    for (char& c : s) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
    return s;
}

// The file names of "--<option>=a.cpp,b.cpp" (lower case) added to `names`; false when the option is not given.
bool names_option(int argc, char** argv, const char* option, std::set<std::string>& names) {
    const std::string prefix = std::string("--") + option + "=";
    bool found = false;
    for (int i = 1; i < argc; ++i) {
        if (std::strncmp(argv[i], prefix.c_str(), prefix.size()) != 0) continue;
        found = true;
        const std::string rest = argv[i] + prefix.size();
        for (std::size_t from = 0; from <= rest.size();) {
            std::size_t comma = rest.find(',', from);
            if (comma == std::string::npos) comma = rest.size();
            if (comma > from) names.insert(lower_ascii(rest.substr(from, comma - from)));
            from = comma + 1;
        }
    }
    return found;
}

// A path as a doctest source-file filter that matches exactly that path: doctest splits a list at ',' and reads
// "\\" as one '\'.
std::string filter_of(const std::string& path) {
    std::string out;
    for (char c : path) {
        if (c == ',' || c == '\\') out += '\\';
        out += c;
    }
    return out;
}

// --fa-files=a.cpp,b.cpp runs only the test cases written in those files (found by file name, whatever the folder, the
// slashes or the case of the path the compiler saw); --fa-files-exclude=a.cpp,b.cpp runs all but those; both can be
// given. A test executable that CMake splits into several ctest entries (tools/common/CMakeLists.txt) uses them:
// doctest's own --source-file filters match the raw __FILE__ with only '*' and '?', so "*export_test.cpp" would also
// match "web_export_test.cpp", and __FILE__ has backslashes under MSBuild and slashes under Ninja. Two files of one
// executable with the same name are both taken.
void add_file_filters(doctest::Context& context, int argc, char** argv) {
    std::set<std::string> only, except;
    const bool hasOnly = names_option(argc, argv, "fa-files", only);
    names_option(argc, argv, "fa-files-exclude", except);
    if (!hasOnly && except.empty()) return;
    bool anyOnly = false;
    std::set<std::string> seen;
    for (const auto& tc : doctest::detail::getRegisteredTests()) {
        const std::string file = tc.m_file.c_str();
        if (!seen.insert(file).second) continue;
        const std::size_t slash = file.find_last_of("/\\");
        const std::string base = lower_ascii(slash == std::string::npos ? file : file.substr(slash + 1));
        if (only.count(base)) {
            context.addFilter("source-file", filter_of(file).c_str());
            anyOnly = true;
        }
        if (except.count(base)) context.addFilter("source-file-exclude", filter_of(file).c_str());
    }
    // --fa-files that names no file with a test case runs nothing (no filter at all would run everything).
    if (hasOnly && !anyOnly) context.addFilter("source-file", "fa:no source file has these names");
}

void set_env(const char* name, const std::filesystem::path& value) {
#ifdef _WIN32
    const std::wstring wname(name, name + std::strlen(name));
    _wputenv_s(wname.c_str(), value.wstring().c_str());
#else
    setenv(name, value.c_str(), 1);
#endif
}

// The project trust record (tools/common/include/fa/tooling/project_trust.h) of this test process: a folder of its own under
// FA_CACHE_DIR (add_test sets it to <build>/test-cache) or the temp folder, removed at the end, so a test never writes the
// user's real record, two test processes never share one, and none grows from run to run. A test process started by
// another one (FA_TEST_TRUST_OWNER is set) shares its parent's, so what the parent trusted counts in the child. A process that
// crashed or was killed leaves its folder behind: each new one removes the folders "p*" not written for a day (no test
// runs that long, so none of them is in use).
struct TrustFile {
    std::filesystem::path folder;
    TrustFile() {
        if (const char* owner = std::getenv("FA_TEST_TRUST_OWNER"); owner && *owner) return;
        std::error_code ec;
        const char* cache = std::getenv("FA_CACHE_DIR");
        std::filesystem::path base = cache && *cache ? std::filesystem::path(cache) : std::filesystem::temp_directory_path(ec);
        base = std::filesystem::absolute(base, ec);
        remove_orphans(base / "trust");
        std::random_device rd;
        folder = base / "trust" / ("p" + std::to_string(rd()) + std::to_string(rd()));
        std::filesystem::create_directories(folder, ec);
        set_env("FACTORIA_PROJECT_TRUST_FILE", folder / "project-trust.json");
        set_env("FA_TEST_TRUST_OWNER", "1");
    }
    static void remove_orphans(const std::filesystem::path& trustDir) {
        std::error_code ec;
        const auto now = std::filesystem::file_time_type::clock::now();
        std::vector<std::filesystem::path> old;
        for (std::filesystem::directory_iterator it(trustDir, ec), end; !ec && it != end; it.increment(ec)) {
            const std::filesystem::path& p = it->path();
            const auto name = p.filename().native();  // never converted: another name in the folder cannot throw
            std::error_code entryEc;
            if (name.size() < 2 || name[0] != 'p' || it->is_symlink(entryEc) || !it->is_directory(entryEc)) continue;
            const auto when = std::filesystem::last_write_time(p, entryEc);
            if (!entryEc && now - when > std::chrono::hours(24)) old.push_back(p);
        }
        for (const auto& p : old) std::filesystem::remove_all(p, ec);
    }
    void remove() {
        std::error_code ec;
        if (!folder.empty()) std::filesystem::remove_all(folder, ec);
    }
};

}  // namespace

// A --release export signs game.pak with the project's key (export.protect). Tests that export without asking for it must not
// write a key store into the home folder of whoever runs them, so the test process gets fixed test keys in the environment
// (FACTORIA_PACK_KEY, FACTORIA_PACK_SIGNING_SEED: the environment wins over the key store, tooling/project_keys.h). A test that
// is about the keys sets or clears them itself; a variable that is already set is left alone.
static void use_test_release_keys() {
    const struct {
        const char* name;
        const char* value;
    } keys[] = {{"FACTORIA_PACK_KEY", "1111111111111111111111111111111111111111111111111111111111111111"},
                {"FACTORIA_PACK_SIGNING_SEED", "2222222222222222222222222222222222222222222222222222222222222222"}};
    for (const auto& k : keys) {
        if (std::getenv(k.name)) continue;
#if defined(_WIN32)
        _putenv_s(k.name, k.value);
#else
        setenv(k.name, k.value, 1);
#endif
    }
}

int main(int argc, char** argv) {
#ifdef FA_TEST_HAS_AUTHORING
    fa::authoring::install();
#endif
    use_test_release_keys();
    TrustFile trustFile;
    doctest::Context context(argc, argv);
    add_file_filters(context, argc, argv);
    int result = context.run();
    trustFile.remove();
#if defined(_MSC_VER) && !defined(_DLL)
    // Static MSVC runtime: returning from main tears the CRT down (heap locks, locale) while other threads still run,
    // and a thread that starts in that window (XInput starts some) runs doctest's thread_local std::ostringstream
    // constructors on the dead CRT and crashes. ExitProcess ends the other threads first and leaves the CRT intact.
    // The shipping exes have no thread_local with a constructor, so they do not need this.
    std::cout.flush();
    std::cerr.flush();
    std::fflush(nullptr);
    ExitProcess(static_cast<UINT>(result));
#else
    return result;
#endif
}
