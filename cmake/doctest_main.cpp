#define DOCTEST_CONFIG_IMPLEMENT
#include <doctest.h>

#include <algorithm>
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
#include <utility>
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

// The test executables that link fa_platform keep the secret store off the user's keychain (SecretStoreDir below).
#if defined(__has_include)
#if __has_include("fa/platform/secret_store.h")
#include "fa/platform/secret_store.h"
#define FA_TEST_HAS_SECRET_STORE 1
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

#ifdef FA_TEST_HAS_SECRET_STORE
// The secret store of this test process (fa/platform/secret_store.h, "Test seam"): files under FA_SECRET_STORE_DIR (add_test
// gives each test its own <build>/test-cache/secret-store/<test>), never the real keychain, Credential Manager or keyring.
// Run by hand without the variable, a folder of its own in the temp folder, removed at the end; the variable is set to it so
// a `factoria` the test starts uses the same folder (base_child_env passes it on). The library never reads the variable: the
// hosts do (this main and the `factoria` binary's).
struct SecretStoreDir {
    std::filesystem::path own;
    SecretStoreDir() {
        std::filesystem::path dir;
#ifdef _WIN32
        if (const wchar_t* v = _wgetenv(L"FA_SECRET_STORE_DIR"); v && *v) dir = std::filesystem::path(v);
#else
        if (const char* v = std::getenv("FA_SECRET_STORE_DIR"); v && *v) dir = std::filesystem::path(v);
#endif
        if (dir.empty()) {
            std::error_code ec;
            std::random_device rd;
            own = std::filesystem::temp_directory_path(ec) /
                  ("fa-secret-store-p" + std::to_string(rd()) + std::to_string(rd()));
            dir = own;
            set_env("FA_SECRET_STORE_DIR", dir);
        }
        fa::secret_store_use_directory(dir);
    }
    void remove() {
        std::error_code ec;
        if (!own.empty()) std::filesystem::remove_all(own, ec);
    }
};
#endif

// A run whose test cases took at least kSlowestMinSeconds in all ends by listing its slowest cases and source files, one
// "[fa-slowest] ..." line each, on stdout. ctest hides the output of a passing test but keeps it in LastTest.log, where
// scripts/ci-perf-warnings.sh finds these lines and shows them in the CI job's log and summary, so a suite that got slow on
// a CI machine (a software GPU, a slow disk) says which cases to look at. FA_TEST_SLOWEST=<n> lists n of each (default
// 10; 0 turns the list off), FA_TEST_SLOWEST_MIN_S=<seconds> changes the 60 s threshold (0 lists them after any run).
constexpr double kSlowestMinSeconds = 60.0;

struct SlowestCases : doctest::IReporter {
    struct Case {
        double seconds;
        std::string name, file;
        int line;
    };
    std::vector<Case> cases;
    const doctest::TestCaseData* current = nullptr;

    explicit SlowestCases(const doctest::ContextOptions&) {}

    static std::string base_name(const char* path) {
        const std::string s = path;
        const std::size_t slash = s.find_last_of("/\\");
        return slash == std::string::npos ? s : s.substr(slash + 1);
    }
    void test_case_start(const doctest::TestCaseData& tc) override { current = &tc; }
    void test_case_end(const doctest::CurrentTestCaseStats& st) override {
        if (current)
            cases.push_back({st.seconds, current->m_name, base_name(current->m_file.c_str()), static_cast<int>(current->m_line)});
    }
    void test_run_end(const doctest::TestRunStats&) override {
        int count = 10;
        if (const char* v = std::getenv("FA_TEST_SLOWEST"); v && *v) count = std::atoi(v);
        double total = 0;
        for (const Case& c : cases) total += c.seconds;
        double minSeconds = kSlowestMinSeconds;
        if (const char* v = std::getenv("FA_TEST_SLOWEST_MIN_S"); v && *v) minSeconds = std::atof(v);
        if (count <= 0 || cases.empty() || total < minSeconds) return;
        std::vector<Case> byCase = cases;
        std::sort(byCase.begin(), byCase.end(), [](const Case& a, const Case& b) { return a.seconds > b.seconds; });
        std::vector<std::pair<std::string, std::pair<double, int>>> byFile;
        for (const Case& c : cases) {
            auto it = std::find_if(byFile.begin(), byFile.end(), [&](const auto& f) { return f.first == c.file; });
            if (it == byFile.end()) it = byFile.insert(byFile.end(), {c.file, {0.0, 0}});
            it->second.first += c.seconds;
            it->second.second += 1;
        }
        std::sort(byFile.begin(), byFile.end(), [](const auto& a, const auto& b) { return a.second.first > b.second.first; });
        std::printf("[fa-slowest] %.1f s in %zu test cases; the slowest files and cases (FA_TEST_SLOWEST=0 hides this):\n", total,
                    cases.size());
        for (std::size_t i = 0; i < byFile.size() && i < static_cast<std::size_t>(count); ++i)
            std::printf("[fa-slowest] file %8.2f s %5d cases  %s\n", byFile[i].second.first, byFile[i].second.second,
                        byFile[i].first.c_str());
        for (std::size_t i = 0; i < byCase.size() && i < static_cast<std::size_t>(count); ++i)
            std::printf("[fa-slowest] case %8.2f s  %s:%d  %s\n", byCase[i].seconds, byCase[i].file.c_str(), byCase[i].line,
                        byCase[i].name.c_str());
        std::fflush(stdout);
    }
    void report_query(const doctest::QueryData&) override {}
    void test_run_start() override {}
    void test_case_reenter(const doctest::TestCaseData&) override {}
    void test_case_exception(const doctest::TestCaseException&) override {}
    void subcase_start(const doctest::SubcaseSignature&) override {}
    void subcase_end() override {}
    void log_assert(const doctest::AssertData&) override {}
    void log_message(const doctest::MessageData&) override {}
    void test_case_skipped(const doctest::TestCaseData&) override {}
};

}  // namespace

DOCTEST_REGISTER_LISTENER("fa_slowest", 1, SlowestCases);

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
#ifdef FA_TEST_HAS_SECRET_STORE
    SecretStoreDir secretStoreDir;
#endif
    doctest::Context context(argc, argv);
    add_file_filters(context, argc, argv);
    int result = context.run();
    trustFile.remove();
#ifdef FA_TEST_HAS_SECRET_STORE
    secretStoreDir.remove();
#endif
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
