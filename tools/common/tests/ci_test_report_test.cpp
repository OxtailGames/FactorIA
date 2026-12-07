// What a test executable reports about itself at the end of a run (cmake/doctest_main.cpp): the "[fa-slowest]" lines of a
// slow run and the "[fa-memory]" lines of one that reached the memory threshold, and scripts/ci-perf-warnings.sh, which
// lists both from ctest's LastTest.log in the CI log and job summary (docs/design/BUILDING_CI.md).
#include <doctest.h>

#include <cstdlib>
#include <filesystem>
#include <string>

#include "fa/platform/integrity.h"
#include "fa_test_paths.h"  // FA_REPO_ROOT
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

std::string quoted(const std::string& text) {  // one shell word, a quote inside it included
    std::string q = "'";
    for (char c : text) q += c == '\'' ? std::string("'\\''") : std::string(1, c);
    return q + "'";
}

std::size_t count_of(const std::string& text, const std::string& what) {
    std::size_t n = 0;
    for (std::size_t at = text.find(what); at != std::string::npos; at = text.find(what, at + 1)) ++n;
    return n;
}

}  // namespace

// The case the next one runs in a child process of this same executable.
TEST_CASE("test report: a short case for the report of a child run") { CHECK(1 + 1 == 2); }

TEST_CASE("test report: a run prints its slowest cases and the memory it kept, timed with the steady clock") {
#ifdef _WIN32
    MESSAGE("skipped on Windows: the child runs through a POSIX shell here; the Windows job lists the lines of its own "
            "runs");
#else
    testing::TempDir tmp;
    const stdfs::path out = tmp.path / "child.log";
    const std::string exe = running_executable_path().string();
    REQUIRE_FALSE(exe.empty());
    // Both thresholds at 0: a one-case run prints both reports.
    const std::string cmd = "env FA_TEST_SLOWEST_MIN_S=0 FA_TEST_MEMORY_MIN_MB=0 FA_TEST_MEMORY=3 " + quoted(exe) +
                            " " + quoted("-tc=test report: a short case for the report of a child run") + " > " +
                            quoted(out.string()) + " 2>&1";
    REQUIRE(std::system(cmd.c_str()) == 0);
    const std::string log = testing::read_all(out);
    CAPTURE(log);
    CHECK(log.find("[fa-memory] resident memory: ") != std::string::npos);
    CHECK(log.find("MB at most") != std::string::npos);
    CHECK(count_of(log, "[fa-memory] case ") == 1);
    CHECK(log.find("ci_test_report_test.cpp") != std::string::npos);
    // One case of a few milliseconds: a total in the thousands of seconds is a clock that stepped (doctest's own timer).
    const std::size_t at = log.find("[fa-slowest] ");
    REQUIRE(at != std::string::npos);
    const double seconds = std::atof(log.c_str() + at + std::string("[fa-slowest] ").size());
    CHECK(seconds >= 0.0);
    CHECK(seconds < 60.0);

    // Off: FA_TEST_MEMORY=0 and FA_TEST_SLOWEST=0 print neither.
    const std::string off = "env FA_TEST_SLOWEST_MIN_S=0 FA_TEST_SLOWEST=0 FA_TEST_MEMORY_MIN_MB=0 FA_TEST_MEMORY=0 " +
                            quoted(exe) + " " + quoted("-tc=test report: a short case for the report of a child run") +
                            " > " + quoted(out.string()) + " 2>&1";
    REQUIRE(std::system(off.c_str()) == 0);
    const std::string quiet = testing::read_all(out);
    CAPTURE(quiet);
    CHECK(quiet.find("[fa-memory]") == std::string::npos);
    CHECK(quiet.find("[fa-slowest]") == std::string::npos);
#endif
}

TEST_CASE("test report: ci-perf-warnings.sh lists the slowest and the memory lines of each test, in the summary too") {
#ifdef _WIN32
    MESSAGE("skipped on Windows: the script runs in Git Bash on the runner, which the CI of the Windows job exercises");
#else
    testing::TempDir tmp;
    // A LastTest.log with CRLF line ends (a Windows runner's), two tests, and a tag that only starts like one of ours.
    const std::string lastTest =
        "1/2 Testing: runtime\r\n"
        "[fa-slowest] 600.0 s in 3 test cases; the slowest files and cases\r\n"
        "[fa-memory] resident memory: 66 MB at the start, 3000 MB at the end, 3100 MB at most\r\n"
        "[fa-memory] case     +12 MB (100 MB after)  a_tests.cpp:7  a case\r\n"
        "2/2 Testing: core\r\n"
        "[fa-memoryx] not ours\r\n"
        "text [fa-memory] not at the start of the line\r\n";
    const stdfs::path log = tmp.path / "LastTest.log";
    testing::write_all(log, lastTest);
    const stdfs::path summary = tmp.path / "summary.md";
    const stdfs::path out = tmp.path / "out.txt";
    const std::string script = (stdfs::path(FA_REPO_ROOT) / "scripts" / "ci-perf-warnings.sh").string();
    const std::string cmd = "env GITHUB_STEP_SUMMARY=" + quoted(summary.string()) + " bash " + quoted(script) + " " +
                            quoted(tmp.str()) + " " + quoted(log.string()) + " > " + quoted(out.string()) + " 2>&1";
    REQUIRE(std::system(cmd.c_str()) == 0);
    const std::string text = testing::read_all(out);
    CAPTURE(text);
    CHECK(text.find("  runtime: 600.0 s in 3 test cases") != std::string::npos);
    CHECK(text.find("  runtime: resident memory: 66 MB at the start, 3000 MB at the end, 3100 MB at most\n") !=
          std::string::npos);
    CHECK(text.find("  runtime: case     +12 MB (100 MB after)  a_tests.cpp:7  a case\n") != std::string::npos);
    CHECK(text.find("not ours") == std::string::npos);
    CHECK(text.find("not at the start") == std::string::npos);
    CHECK(text.find('\r') == std::string::npos);
    const std::string md = testing::read_all(summary);
    CAPTURE(md);
    CHECK(md.find("### Slowest test cases") != std::string::npos);
    CHECK(md.find("### Test cases that kept the most memory") != std::string::npos);
    CHECK(count_of(md, "runtime: ") == 3);

    // A log with neither kind of line prints no heading.
    testing::write_all(log, "1/1 Testing: core\n");
    REQUIRE(std::system(cmd.c_str()) == 0);
    const std::string none = testing::read_all(out);
    CHECK(none.find("Slowest") == std::string::npos);
    CHECK(none.find("kept the most memory") == std::string::npos);
#endif
}
