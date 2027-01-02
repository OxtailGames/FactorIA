#define DOCTEST_CONFIG_IMPLEMENT
#include <doctest.h>

#include <algorithm>
#include <atomic>
#include <cctype>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <random>
#include <set>
#include <string>
#include <thread>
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
#if __has_include("fa/core/crash.h")
#include "fa/core/crash.h"
#define FA_TEST_HAS_CRASH_STACK 1
#endif
#endif

// Resident memory of the process, for the "[fa-memory]" report below.
#if defined(_WIN32)
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
// windows.h first: psapi.h needs its types.
#include <psapi.h>
#if defined(_MSC_VER)
#pragma comment(lib, "psapi.lib")
#endif
#elif defined(__APPLE__)
#include <mach/mach.h>
#include <sys/resource.h>
#else
#include <sys/resource.h>
#include <unistd.h>
#include <fstream>
#endif
#if defined(__has_feature)
#if __has_feature(address_sanitizer)
#define FA_TEST_ASAN 1
#endif
#endif
#if defined(__SANITIZE_ADDRESS__) && !defined(FA_TEST_ASAN)
#define FA_TEST_ASAN 1
#endif
#if defined(FA_TEST_ASAN) && !defined(_MSC_VER)
// The sanitizer runtimes of Clang and GCC both export these (GCC ships no header that declares them).
extern "C" std::size_t __sanitizer_get_current_allocated_bytes();
extern "C" std::size_t __sanitizer_get_heap_size();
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

// "--fa-part=2/4": 2 and 4. A value that is not a part of a whole stops the program: running every test instead would hide it.
bool part_option(int argc, char** argv, std::size_t& part, std::size_t& parts) {
    const char* prefix = "--fa-part=";
    for (int i = 1; i < argc; ++i) {
        if (std::strncmp(argv[i], prefix, std::strlen(prefix)) != 0) continue;
        unsigned a = 0, b = 0;
        char after = 0;
        if (std::sscanf(argv[i] + std::strlen(prefix), "%u/%u%c", &a, &b, &after) != 2 || a < 1 || a > b) {
            std::fprintf(stderr, "%s: a part is <number>/<how many>, from 1/<how many> on (for example --fa-part=2/4)\n", argv[i]);
            std::exit(2);
        }
        part = a;
        parts = b;
        return true;
    }
    return false;
}

// The file name of a path the compiler saw, in lower case.
std::string base_name_of(const std::string& path) {
    const std::size_t slash = path.find_last_of("/\\");
    return lower_ascii(slash == std::string::npos ? path : path.substr(slash + 1));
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
// --fa-part=2/4 keeps, of the files the other two leave, every fourth one in the order of their names, from the second
// on: four entries with --fa-part=1/4 to 4/4 run them all, each file in one of them, and a new file needs no edit.
void add_file_filters(doctest::Context& context, int argc, char** argv) {
    std::set<std::string> only, except;
    const bool hasOnly = names_option(argc, argv, "fa-files", only);
    names_option(argc, argv, "fa-files-exclude", except);
    std::size_t part = 0, parts = 0;
    const bool hasPart = part_option(argc, argv, part, parts);
    if (!hasOnly && except.empty() && !hasPart) return;
    bool anyOnly = false;
    std::set<std::string> seen;
    if (hasPart) {
        std::set<std::string> left;
        for (const auto& tc : doctest::detail::getRegisteredTests()) {
            const std::string base = base_name_of(tc.m_file.c_str());
            if ((!hasOnly || only.count(base)) && !except.count(base)) left.insert(base);
        }
        std::size_t i = 0;
        for (const std::string& base : left)
            if (i++ % parts != part - 1) except.insert(base);
    }
    for (const auto& tc : doctest::detail::getRegisteredTests()) {
        const std::string file = tc.m_file.c_str();
        if (!seen.insert(file).second) continue;
        const std::string base = base_name_of(file);
        if (only.count(base)) {
            context.addFilter("source-file", filter_of(file).c_str());
            anyOnly = true;
        }
        if (except.count(base)) context.addFilter("source-file-exclude", filter_of(file).c_str());
    }
    // --fa-files that names no file with a test case runs nothing (no filter at all would run everything).
    if (hasOnly && !anyOnly) context.addFilter("source-file", "fa:no source file has these names");
}

#ifdef FA_FEATURES_FIXED
// A tree built with FA_PLAYER_PROFILE=playable (the slim player of a playable ad) registers no 3D, ray tracing, 3D physics and
// the rest of the features it leaves out, so a test case that builds those components cannot run in it (World::add stops
// with a message, or the case dereferences a type that is not there). cmake/playable_skip.txt, next to this file, lists
// those test files ("file: name.cpp") and cases ("case: exact test name") with the reason, and the playable tree skips them
// (docs/design/BUILDING_TESTS.md, "The playable tree"). A line "# ..." is a comment. A tree with every feature skips nothing.
bool add_playable_skips(doctest::Context& context) {
    // The tests run with the repository root as the working directory (add_test); __FILE__ is relative to the build directory
    // under some generators, so it is only the fallback for a program started by hand from another folder.
    std::ifstream in("cmake/playable_skip.txt");
    std::string path = "cmake/playable_skip.txt";
    if (!in) {
        path = __FILE__;
        const std::size_t slash = path.find_last_of("/\\");
        path = (slash == std::string::npos ? std::string() : path.substr(0, slash + 1)) + "playable_skip.txt";
        in.open(path);
    }
    if (!in) {
        // A tree that skipped nothing would run every case the profile cannot, and its failures would look like engine bugs.
        std::fprintf(stderr,
                     "fa: error: cmake/playable_skip.txt cannot be read (run the test from the repository root); a playable "
                     "tree needs it to leave out the cases the small player cannot run\n");
        return false;
    }
    struct Entry {
        bool isFile;
        std::string value;
        std::string dir;  // the test folder of the section the line is in ("engine/scene/tests"), empty before the first one
    };
    std::vector<Entry> entries;
    std::set<std::string> files;
    std::string cases, line, dir;
    while (std::getline(in, line)) {
        while (!line.empty() && (line.back() == '\r' || line.back() == ' ')) line.pop_back();
        if (line.empty()) continue;
        if (line[0] == '#') {
            // "# ---- engine scene (engine/scene/tests)": the folder after it is where the entries below are written.
            const std::size_t open = line.rfind('('), close = line.rfind(')');
            if (line.compare(0, 6, "# ----") == 0 && open != std::string::npos && close != std::string::npos && open < close)
                dir = line.substr(open + 1, close - open - 1);
            continue;
        }
        const std::size_t colon = line.find(": ");
        if (colon == std::string::npos) continue;
        const std::string kind = line.substr(0, colon), value = line.substr(colon + 2);
        if (kind == "file") {
            files.insert(lower_ascii(value));
            entries.push_back({true, lower_ascii(value), dir});
        } else if (kind == "case") {
            if (!cases.empty()) cases += ',';
            for (char c : value) {
                if (c == ',' || c == '\\') cases += '\\';
                cases += c;
            }
            entries.push_back({false, value, dir});
        }
    }
    if (!cases.empty()) context.addFilter("test-case-exclude", cases.c_str());
    std::set<std::string> seen, matchedFiles, matchedCases, ownedDirs;
    for (const auto& tc : doctest::detail::getRegisteredTests()) {
        const std::string file = tc.m_file.c_str();
        matchedCases.insert(tc.m_name);
        std::string slashes = file;
        for (char& c : slashes)
            if (c == '\\') c = '/';
        const std::size_t sl = slashes.find_last_of('/');
        const std::string base = lower_ascii(sl == std::string::npos ? slashes : slashes.substr(sl + 1));
        // A binary owns a section's folder when one of its cases is written directly in it (a program under tests/programs/ is
        // another binary of the same module and does not).
        for (const Entry& e : entries) {
            if (e.dir.empty()) continue;
            const std::size_t at = slashes.rfind("/" + e.dir + "/");
            if (at != std::string::npos && at + e.dir.size() + 2 == sl + 1) ownedDirs.insert(e.dir);
        }
        if (files.count(base)) matchedFiles.insert(base);
        if (!seen.insert(file).second) continue;
        if (files.count(base))
            context.addFilter("source-file-exclude", filter_of(file).c_str());
    }
    // A line of a folder this binary has cases in that matches none of them is stale (the case was renamed, removed, or now
    // passes in the small player): said once, so the list does not outlive the test it was written for.
    std::string stale;
    for (const Entry& e : entries) {
        if (e.dir.empty() || !ownedDirs.count(e.dir)) continue;
        if (e.isFile ? matchedFiles.count(e.value) == 0 : matchedCases.count(e.value) == 0)
            stale += std::string("  ") + (e.isFile ? "file: " : "case: ") + e.value + "\n";
    }
    if (!stale.empty())
        std::fprintf(stderr,
                     "fa: cmake/playable_skip.txt has lines that match no test of this program (remove them, or fix the name):\n%s",
                     stale.c_str());
    return true;
}
#endif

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
// user's real record, two test processes never share one, and none grows from run to run. FACTORIA_AI_CONFIG points there
// too: a process that stops reading FACTORIA_PROJECT_TRUST_FILE (drop_trusted_projects_env) falls back to the user
// settings folder, which is then this one and not the developer's ~/.factoria. A test process started by
// another one (FA_TEST_TRUST_OWNER is set) shares its parent's, so what the parent trusted counts in the child. A process that
// crashed or was killed leaves its folder behind: each new one removes the folders "p*" not written for a day (no test
// runs that long, so none of them is in use).
struct TrustFile {
    std::filesystem::path folder;
    TrustFile() {
        if (const char* owner = std::getenv("FA_TEST_TRUST_OWNER"); owner && *owner) return;
        std::error_code ec;
        const char* cache = std::getenv("FA_CACHE_DIR");
        std::filesystem::path base =
            cache && *cache ? std::filesystem::path(cache) : std::filesystem::temp_directory_path(ec);
        base = std::filesystem::absolute(base, ec);
        remove_orphans(base / "trust");
        std::random_device rd;
        folder = base / "trust" / ("p" + std::to_string(rd()) + std::to_string(rd()));
        std::filesystem::create_directories(folder, ec);
        set_env("FACTORIA_PROJECT_TRUST_FILE", folder / "project-trust.json");
        set_env("FACTORIA_AI_CONFIG", folder / "ai.json");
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
    // doctest times a case with the wall clock, which can step back (a machine that slept, a clock sync) and then gives
    // a case 10^13 s: the listener times the cases itself with the steady clock.
    std::chrono::steady_clock::time_point started;

    explicit SlowestCases(const doctest::ContextOptions&) {}

    static std::string base_name(const char* path) {
        const std::string s = path;
        const std::size_t slash = s.find_last_of("/\\");
        return slash == std::string::npos ? s : s.substr(slash + 1);
    }
    void test_case_start(const doctest::TestCaseData& tc) override {
        current = &tc;
        started = std::chrono::steady_clock::now();
    }
    void test_case_end(const doctest::CurrentTestCaseStats&) override {
        const double seconds = std::chrono::duration<double>(std::chrono::steady_clock::now() - started).count();
        if (current)
            cases.push_back(
                {seconds, current->m_name, base_name(current->m_file.c_str()), static_cast<int>(current->m_line)});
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
        std::sort(byFile.begin(), byFile.end(),
                  [](const auto& a, const auto& b) { return a.second.first > b.second.first; });
        std::printf(
            "[fa-slowest] %.1f s in %zu test cases; the slowest files and cases (FA_TEST_SLOWEST=0 hides this):\n",
            total, cases.size());
        for (std::size_t i = 0; i < byFile.size() && i < static_cast<std::size_t>(count); ++i)
            std::printf("[fa-slowest] file %8.2f s %5d cases  %s\n", byFile[i].second.first, byFile[i].second.second,
                        byFile[i].first.c_str());
        for (std::size_t i = 0; i < byCase.size() && i < static_cast<std::size_t>(count); ++i)
            std::printf("[fa-slowest] case %8.2f s  %s:%d  %s\n", byCase[i].seconds, byCase[i].file.c_str(),
                        byCase[i].line, byCase[i].name.c_str());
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

// Resident memory of this process now, and the most it has had since it started, in MB (0 where the system does not say).
struct ResidentMb {
    double now = 0, peak = 0;
};
ResidentMb resident_mb() {
    constexpr double kMb = 1024.0 * 1024.0;
    ResidentMb r;
#if defined(_WIN32)
    PROCESS_MEMORY_COUNTERS pmc{};
    if (GetProcessMemoryInfo(GetCurrentProcess(), &pmc, sizeof(pmc))) {
        r.now = static_cast<double>(pmc.WorkingSetSize) / kMb;
        r.peak = static_cast<double>(pmc.PeakWorkingSetSize) / kMb;
    }
#elif defined(__APPLE__)
    mach_task_basic_info_data_t info{};
    mach_msg_type_number_t count = MACH_TASK_BASIC_INFO_COUNT;
    if (task_info(mach_task_self(), MACH_TASK_BASIC_INFO, reinterpret_cast<task_info_t>(&info), &count) == KERN_SUCCESS)
        r.now = static_cast<double>(info.resident_size) / kMb;
    rusage usage{};
    if (getrusage(RUSAGE_SELF, &usage) == 0) r.peak = static_cast<double>(usage.ru_maxrss) / kMb;  // bytes on macOS
#else
    long pages = 0, residentPages = 0;
    std::ifstream statm("/proc/self/statm");
    if (statm >> pages >> residentPages)
        r.now = static_cast<double>(residentPages) * static_cast<double>(sysconf(_SC_PAGESIZE)) / kMb;
    rusage usage{};
    if (getrusage(RUSAGE_SELF, &usage) == 0) r.peak = static_cast<double>(usage.ru_maxrss) / 1024.0;  // KB on Linux
#endif
    if (r.peak < r.now) r.peak = r.now;
    return r;
}

// Under AddressSanitizer, the blocks the program holds and the heap the sanitizer keeps for them, in MB: a resident memory far
// above the live blocks is the sanitizer's quarantine and free lists, not memory the tests keep.
double sanitizer_live_mb() {
#if defined(FA_TEST_ASAN) && !defined(_MSC_VER)
    return static_cast<double>(__sanitizer_get_current_allocated_bytes()) / (1024.0 * 1024.0);
#else
    return -1;
#endif
}
std::string sanitizer_heap() {
#if defined(FA_TEST_ASAN) && !defined(_MSC_VER)
    constexpr double kMb = 1024.0 * 1024.0;
    char buf[160];
    std::snprintf(buf, sizeof(buf), "; AddressSanitizer: %.0f MB in live blocks, a %.0f MB heap",
                  static_cast<double>(__sanitizer_get_current_allocated_bytes()) / kMb,
                  static_cast<double>(__sanitizer_get_heap_size()) / kMb);
    return buf;
#else
    return {};
#endif
}

// A run whose resident memory reached kMemoryMinMb ends by listing the source files and test cases after which the process
// held the most new resident memory, one "[fa-memory] ..." line each, on stdout. Like "[fa-slowest]", ctest keeps them in
// LastTest.log and scripts/ci-perf-warnings.sh shows them in the CI job's log and summary, so a suite that fills a CI machine
// (a software GPU keeps every texture in the process, a sanitizer holds freed blocks) says which cases keep what they
// allocate. The growth of a case is the resident memory after it minus before it: a case that frees what it took counts 0,
// so a list of small growths that add up to the peak is memory nothing gives back. FA_TEST_MEMORY=<n> lists n of each
// (default 10; 0 turns the list off), FA_TEST_MEMORY_MIN_MB=<MB> changes the 1024 MB threshold (0 lists them after any run).
constexpr double kMemoryMinMb = 1024.0;

struct MemoryGrowth : doctest::IReporter {
    struct Case {
        double growthMb, afterMb, liveMb;
        std::string name, file;
        int line;
    };
    std::vector<Case> cases;
    const doctest::TestCaseData* current = nullptr;
    double startMb = 0, beforeMb = 0;

    explicit MemoryGrowth(const doctest::ContextOptions&) {}

    void test_run_start() override { startMb = resident_mb().now; }
    void test_case_start(const doctest::TestCaseData& tc) override {
        current = &tc;
        beforeMb = resident_mb().now;
    }
    void test_case_end(const doctest::CurrentTestCaseStats&) override {
        if (!current) return;
        const double after = resident_mb().now;
        cases.push_back({after - beforeMb, after, sanitizer_live_mb(), current->m_name,
                         SlowestCases::base_name(current->m_file.c_str()), static_cast<int>(current->m_line)});
    }
    void test_run_end(const doctest::TestRunStats&) override {
        int count = 10;
        if (const char* v = std::getenv("FA_TEST_MEMORY"); v && *v) count = std::atoi(v);
        double minMb = kMemoryMinMb;
        if (const char* v = std::getenv("FA_TEST_MEMORY_MIN_MB"); v && *v) minMb = std::atof(v);
        const ResidentMb end = resident_mb();
        if (count <= 0 || cases.empty() || end.peak < minMb) return;
        std::vector<Case> byCase = cases;
        std::sort(byCase.begin(), byCase.end(), [](const Case& a, const Case& b) { return a.growthMb > b.growthMb; });
        std::vector<std::pair<std::string, std::pair<double, int>>> byFile;
        for (const Case& c : cases) {
            auto it = std::find_if(byFile.begin(), byFile.end(), [&](const auto& f) { return f.first == c.file; });
            if (it == byFile.end()) it = byFile.insert(byFile.end(), {c.file, {0.0, 0}});
            if (c.growthMb > 0) it->second.first += c.growthMb;
            it->second.second += 1;
        }
        std::sort(byFile.begin(), byFile.end(),
                  [](const auto& a, const auto& b) { return a.second.first > b.second.first; });
        std::printf("[fa-memory] resident memory: %.0f MB at the start, %.0f MB at the end, %.0f MB at most%s; the "
                    "files and cases after which the process held the most new memory (FA_TEST_MEMORY=0 hides this):\n",
                    startMb, end.now, end.peak, sanitizer_heap().c_str());
        for (std::size_t i = 0; i < byFile.size() && i < static_cast<std::size_t>(count); ++i)
            std::printf("[fa-memory] file %+8.0f MB %5d cases  %s\n", byFile[i].second.first, byFile[i].second.second,
                        byFile[i].first.c_str());
        for (std::size_t i = 0; i < byCase.size() && i < static_cast<std::size_t>(count); ++i)
            std::printf("[fa-memory] case %+8.0f MB (%.0f MB after%s)  %s:%d  %s\n", byCase[i].growthMb,
                        byCase[i].afterMb,
                        byCase[i].liveMb < 0
                            ? ""
                            : (", " + std::to_string(static_cast<long>(byCase[i].liveMb)) + " MB live").c_str(),
                        byCase[i].file.c_str(), byCase[i].line, byCase[i].name.c_str());
        std::fflush(stdout);
    }
    void report_query(const doctest::QueryData&) override {}
    void test_case_reenter(const doctest::TestCaseData&) override {}
    void test_case_exception(const doctest::TestCaseException&) override {}
    void subcase_start(const doctest::SubcaseSignature&) override {}
    void subcase_end() override {}
    void log_assert(const doctest::AssertData&) override {}
    void log_message(const doctest::MessageData&) override {}
    void test_case_skipped(const doctest::TestCaseData&) override {}
};

// FA_TEST_CASE_LIMIT_S=<seconds>: a test case that runs longer is taken for hung. A thread of its own prints its name and
// where the test's thread is, twice five seconds apart (the same stack is a wait, another one a loop), and ends the
// process with code 3. Without it a case that never returns holds a CI job until the job's own limit, and ctest then
// shows nothing of it. The thread counts its own one-second sleeps, so a machine that slept does not end the run.
std::atomic<const doctest::TestCaseData*> g_runningCase{nullptr};
std::atomic<unsigned> g_caseSerial{0};

struct HungCase : doctest::IReporter {
    explicit HungCase(const doctest::ContextOptions&) {}
    void test_case_start(const doctest::TestCaseData& tc) override {
        ++g_caseSerial;
        g_runningCase = &tc;
    }
    void test_case_end(const doctest::CurrentTestCaseStats&) override { g_runningCase = nullptr; }
    void report_query(const doctest::QueryData&) override {}
    void test_run_start() override {}
    void test_run_end(const doctest::TestRunStats&) override {}
    void test_case_reenter(const doctest::TestCaseData&) override {}
    void test_case_exception(const doctest::TestCaseException&) override {}
    void subcase_start(const doctest::SubcaseSignature&) override {}
    void subcase_end() override {}
    void log_assert(const doctest::AssertData&) override {}
    void log_message(const doctest::MessageData&) override {}
    void test_case_skipped(const doctest::TestCaseData&) override {}
};

std::string stack_of_the_tests() {
#ifdef FA_TEST_HAS_CRASH_STACK
    return fa::watched_thread_stack();
#else
    return "no stack: this test executable does not link fa_core\n";
#endif
}

[[noreturn]] void end_hung_run(const doctest::TestCaseData& tc, int seconds) {
    std::fprintf(stderr, "\n[fa-hung] still running after %d s (FA_TEST_CASE_LIMIT_S): %s:%u  %s\n%s", seconds,
                 tc.m_file.c_str(), tc.m_line, tc.m_name, stack_of_the_tests().c_str());
    std::fflush(stderr);
    std::this_thread::sleep_for(std::chrono::seconds(5));
    std::fprintf(stderr, "[fa-hung] five seconds later:\n%s", stack_of_the_tests().c_str());
    std::fflush(stderr);
    std::fflush(stdout);  // what the cases before this one printed
#if defined(_WIN32)
    TerminateProcess(GetCurrentProcess(), 3);  // not ExitProcess: it waits for the loader lock a hung thread may hold
#endif
    std::_Exit(3);
}

// Called on the thread that runs the tests.
void watch_for_hung_cases() {
    const char* text = std::getenv("FA_TEST_CASE_LIMIT_S");
    const int limit = text ? std::atoi(text) : 0;
    if (limit <= 0) return;
#ifdef FA_TEST_HAS_CRASH_STACK
    fa::watch_thread_stack();
#endif
    std::thread([limit] {
        unsigned serial = 0;
        int seconds = 0;
        for (;;) {
            std::this_thread::sleep_for(std::chrono::seconds(1));
            const doctest::TestCaseData* running = g_runningCase;
            const unsigned now = g_caseSerial;
            seconds = running && now == serial ? seconds + 1 : 0;
            serial = now;
            if (seconds >= limit) end_hung_run(*running, seconds);
        }
    }).detach();
}

}  // namespace

DOCTEST_REGISTER_LISTENER("fa_hung", 0, HungCase);
DOCTEST_REGISTER_LISTENER("fa_slowest", 1, SlowestCases);
DOCTEST_REGISTER_LISTENER("fa_memory", 2, MemoryGrowth);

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

#if defined(_WIN32) && defined(FA_TEST_HAS_CRASH_STACK)
// doctest reports an access violation as "SIGSEGV" under the test case's name and no more. This one sees the exception
// first and says where: the module and offset of the instruction, the address it touched, and the stack.
LONG CALLBACK print_access_violation(EXCEPTION_POINTERS* info) {
    static LONG printed = 0;
    const EXCEPTION_RECORD& record = *info->ExceptionRecord;
    if (record.ExceptionCode != EXCEPTION_ACCESS_VIOLATION || InterlockedExchange(&printed, 1) != 0)
        return EXCEPTION_CONTINUE_SEARCH;
    HMODULE module = nullptr;
    char name[MAX_PATH] = "unknown module";
    if (GetModuleHandleExA(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT,
                           static_cast<const char*>(record.ExceptionAddress), &module))
        GetModuleFileNameA(module, name, MAX_PATH);
    const ULONG_PTR touched = record.NumberParameters > 1 ? record.ExceptionInformation[1] : 0;
    const bool write = record.NumberParameters > 0 && record.ExceptionInformation[0] == 1;
    std::fprintf(stderr, "access violation at %s+0x%llx, %s address 0x%llx\n%s", name,
                 static_cast<unsigned long long>(static_cast<const char*>(record.ExceptionAddress) -
                                                 reinterpret_cast<const char*>(module)),
                 write ? "writing" : "reading", static_cast<unsigned long long>(touched),
                 fa::current_thread_stack().c_str());
    std::fflush(stderr);
    return EXCEPTION_CONTINUE_SEARCH;
}
#endif

int main(int argc, char** argv) {
#if defined(_WIN32) && defined(FA_TEST_HAS_CRASH_STACK)
    AddVectoredExceptionHandler(1, print_access_violation);
#endif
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
#ifdef FA_FEATURES_FIXED
    if (!add_playable_skips(context)) return 2;
#endif
    watch_for_hung_cases();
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
