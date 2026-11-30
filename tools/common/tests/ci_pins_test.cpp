// What CI runs and what the Android export ships is pinned by content (docs/design/BUILDING_CI.md, "Pinned actions and
// downloads"): every `uses:` of a workflow names a full commit with its release in a comment, a workflow downloads no
// program without scripts/ci-fetch.sh checking its SHA-256, and the Gradle wrapper matches the hashes Gradle publishes.
// scripts/check-ci-pins.py makes the same checks for the lint job; this test lets ctest catch them too. Nothing here needs
// the network or GitHub.
#include <doctest.h>

#include <cctype>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <map>
#include <regex>
#include <sstream>
#include <string>
#include <vector>

#include "fa/core/hash.h"
#include "fa/tooling/setup_pins.h"
#include "fa_test_paths.h"  // FA_REPO_ROOT
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

// The lines of a text file without their line ends: a checkout on Windows has CRLF, one on Linux or macOS has LF, and both
// read the same.
std::vector<std::string> lines_of(const stdfs::path& path) {
    std::ifstream in(path, std::ios::binary);
    std::stringstream ss;
    ss << in.rdbuf();
    std::vector<std::string> lines;
    std::string line;
    std::istringstream text(ss.str());
    while (std::getline(text, line)) {
        if (!line.empty() && line.back() == '\r') line.pop_back();
        lines.push_back(line);
    }
    return lines;
}

std::vector<stdfs::path> workflows() {
    std::vector<stdfs::path> files;
    for (const auto& e : stdfs::directory_iterator(stdfs::path(FA_REPO_ROOT) / ".github" / "workflows")) {
        const std::string ext = e.path().extension().string();
        if (e.is_regular_file() && (ext == ".yml" || ext == ".yaml")) files.push_back(e.path());
    }
    return files;
}

bool is_comment(const std::string& line) {
    const std::size_t first = line.find_first_not_of(" \t");
    return first != std::string::npos && line[first] == '#';
}

}  // namespace

TEST_CASE("ci pins: every action of every workflow is pinned by its commit, with the release in a comment") {
    const std::regex uses(R"(^\s*(?:-\s+)?uses:\s*(\S+)(.*)$)");
    const std::regex pinned(R"(^[A-Za-z0-9_.-]+/[A-Za-z0-9_./-]+@[0-9a-f]{40}$)");
    const std::regex version(R"(^\s+#\s*v\d+(\.\d+)*\s*$)");
    const auto files = workflows();
    REQUIRE(files.size() >= 3);  // ci.yml, release.yml, fuzz-weekly.yml
    int count = 0;
    for (const stdfs::path& file : files) {
        int number = 0;
        for (const std::string& line : lines_of(file)) {
            ++number;
            std::smatch m;
            if (is_comment(line) || !std::regex_match(line, m, uses)) continue;
            std::string ref = m[1];
            if (ref.size() >= 2 && (ref.front() == '\'' || ref.front() == '"')) ref = ref.substr(1, ref.size() - 2);
            if (ref.rfind("./", 0) == 0 || ref.rfind("docker://", 0) == 0) continue;
            ++count;
            const std::string where = file.filename().string() + ":" + std::to_string(number);
            CHECK_MESSAGE(std::regex_match(ref, pinned),
                          where << ": `uses: " << ref
                                << "` is not `<action>@<40-hex commit>`: resolve the tag with `gh api "
                                   "repos/<owner>/<repo>/git/ref/tags/<tag>` (an annotated tag: git/tags/<sha>)");
            CHECK_MESSAGE(std::regex_match(std::string(m[2]), version),
                          where << ": `uses: " << ref << "` has no `  # v<release>` comment after the commit");
        }
    }
    CHECK(count > 100);  // the scan found the steps at all (113 when this was written)
}

TEST_CASE("ci pins: a workflow downloads no program without scripts/ci-fetch.sh checking its SHA-256") {
    const std::regex webRequest(R"((^|[^A-Za-z0-9_-])(Invoke-WebRequest|iwr|Invoke-RestMethod|irm)([^A-Za-z0-9_-]|$))");
    bool warpExempt = false;
    for (const stdfs::path& file : workflows()) {
        int number = 0;
        for (const std::string& line : lines_of(file)) {
            ++number;
            if (is_comment(line)) continue;
            const std::string where = file.filename().string() + ":" + std::to_string(number);
            // curl and wget are only inside scripts/ci-fetch.sh; a Windows package manager would install an unchecked file.
            const bool noFetcher = line.find("curl ") == std::string::npos && line.find("wget ") == std::string::npos;
            CHECK_MESSAGE(
                noFetcher,
                where << ": download with `bash scripts/ci-fetch.sh <url> <sha256> <file>`, which checks the hash");
            CHECK_MESSAGE(
                line.find("choco install") == std::string::npos,
                where << ": a package manager installs a file nobody checked: download the pinned installer with "
                         "scripts/ci-fetch.sh");
            if (!std::regex_search(line, webRequest)) continue;
            // The one exception: the WARP package of ci.yml, written to warp.nupkg.part and renamed only once its own
            // WARP_SHA256 check (a few lines below it) passed.
            const bool warp =
                file.filename() == "ci.yml" && line.find("Invoke-WebRequest $url -OutFile $part") != std::string::npos;
            CHECK_MESSAGE(
                warp,
                where << ": download with `bash scripts/ci-fetch.sh <url> <sha256> <file>`, which checks the hash");
            warpExempt = warpExempt || warp;
        }
    }
    CHECK(warpExempt);  // the exception still exists: when the WARP step changes, this test says so
    int warpChecks = 0;
    for (const std::string& line : lines_of(stdfs::path(FA_REPO_ROOT) / ".github" / "workflows" / "ci.yml"))
        if (!is_comment(line) && line.find("$hash -ne $env:WARP_SHA256") != std::string::npos) ++warpChecks;
    CHECK(warpChecks == 1);
}

// scripts/ci-fetch.sh run for real on a file:// URL (bash and curl are on every host that runs this suite except a Windows one
// without Git Bash on the PATH of the test: there the workflows themselves are the test).
TEST_CASE("ci pins: ci-fetch.sh keeps a file only when its SHA-256 matches") {
#ifdef _WIN32
    MESSAGE("skipped on Windows: the script runs in Git Bash on the runner, which the CI of the Windows job exercises");
#else
    testing::TempDir tmp;
    // A folder with a space and names with a backslash and a quote: `sha256sum <name>` prints a leading backslash before the
    // hash when the name holds a backslash (a Windows runner's temp folder does).
    const stdfs::path dir = stdfs::path(tmp.str()) / "dir with space";
    const stdfs::path source = dir / "source.bin";
    const std::string payload = "pinned bytes\n";
    testing::write_all(source, payload);
    const std::string good = sha256_hex(payload);
    const std::string script = (stdfs::path(FA_REPO_ROOT) / "scripts" / "ci-fetch.sh").string();
    std::string url = "file://" + source.string();
    for (std::size_t at = url.find(' '); at != std::string::npos; at = url.find(' ', at)) url.replace(at, 1, "%20");
    const stdfs::path out = dir / "out\\dir" / "it's a file.zip";
    const stdfs::path part = stdfs::path(out.string() + ".part");
    stdfs::create_directories(out.parent_path());

    auto quoted = [](const std::string& text) {  // one shell word, a quote inside it included
        std::string q = "'";
        for (char c : text) q += c == '\'' ? std::string("'\\''") : std::string(1, c);
        return q + "'";
    };
    auto run = [&](const std::string& hash) {
        const std::string cmd = "bash " + quoted(script) + " " + quoted(url) + " " + quoted(hash) + " " +
                                quoted(out.string()) + " > /dev/null 2>&1";
        return std::system(cmd.c_str());
    };

    CHECK(run(good) == 0);
    REQUIRE(stdfs::exists(out));
    CHECK(testing::read_all(out) == payload);
    CHECK_FALSE(stdfs::exists(part));

    // The hash may be written in capitals.
    stdfs::remove(out);
    std::string upper = good;
    for (char& c : upper) c = static_cast<char>(std::toupper(static_cast<unsigned char>(c)));
    CHECK(run(upper) == 0);
    CHECK(stdfs::exists(out));

    // A wrong hash: the job fails, the real name is not left behind (not even an older file) and neither is the .part.
    CHECK(run(std::string(64, '0')) != 0);
    CHECK_FALSE(stdfs::exists(out));
    CHECK_FALSE(stdfs::exists(part));

    // Something that is not a hash is refused before anything is downloaded.
    CHECK(run("abc") != 0);
    CHECK_FALSE(stdfs::exists(out));
#endif
}

TEST_CASE("ci pins: the Windows ccache and Inno Setup downloads list their hash once per workflow") {
    const std::regex sha(R"(^  ([A-Z0-9_]+)_SHA256: ([0-9a-f]{64})$)");
    for (const char* name : {"ci.yml", "release.yml"}) {
        std::map<std::string, std::string> hashes;
        for (const std::string& line : lines_of(stdfs::path(FA_REPO_ROOT) / ".github" / "workflows" / name)) {
            std::smatch m;
            if (std::regex_match(line, m, sha)) hashes[m[1]] = m[2];
        }
        CHECK_MESSAGE(hashes.count("WIN_CCACHE") == 1, name << ": no top-level WIN_CCACHE_SHA256");
        if (std::string(name) == "release.yml")
            CHECK_MESSAGE(hashes.count("INNOSETUP") == 1, name << ": no INNOSETUP_SHA256");
    }
}

TEST_CASE("gradle wrapper: the properties and the jar match the hashes Gradle publishes") {
    const stdfs::path root(FA_REPO_ROOT);
    const stdfs::path wrapper = root / "platforms" / "android" / "gradle" / "wrapper";

    std::map<std::string, std::pair<std::string, std::string>> pins;  // "<version>-<type>" -> {zip, wrapper jar}
    const std::regex pin(R"(^(\d[\d.]*)\s+(bin|all)\s+([0-9a-f]{64})\s+([0-9a-f]{64})\s*$)");
    for (const std::string& line : lines_of(root / "tools" / "ci" / "gradle-wrapper-pins.txt")) {
        std::smatch m;
        if (std::regex_match(line, m, pin)) pins[std::string(m[1]) + "-" + std::string(m[2])] = {m[3], m[4]};
    }
    REQUIRE_FALSE(pins.empty());

    std::map<std::string, std::string> props;
    for (const std::string& line : lines_of(wrapper / "gradle-wrapper.properties")) {
        const std::size_t eq = line.find('=');
        if (eq == std::string::npos || is_comment(line)) continue;
        std::string value = line.substr(eq + 1);
        for (std::size_t at = value.find("\\:"); at != std::string::npos; at = value.find("\\:", at))
            value.erase(at, 1);
        props[line.substr(0, eq)] = value;
    }
    std::smatch m;
    const std::string url = props["distributionUrl"];
    REQUIRE_MESSAGE(std::regex_search(url, m, std::regex(R"(gradle-(\d[\d.]*)-(bin|all)\.zip$)")), url);
    const std::string gradle = std::string(m[1]) + "-" + std::string(m[2]);  // as the zip is named: 8.14.3-bin
    REQUIRE_MESSAGE(pins.count(gradle) == 1,
                    "tools/ci/gradle-wrapper-pins.txt has no line for gradle-" << gradle << ".zip");

    CHECK_MESSAGE(props["distributionSha256Sum"] == pins[gradle].first,
                  "distributionSha256Sum is not the published hash of gradle-" << gradle << ".zip");
    auto jar = sha256_file_hex(wrapper / "gradle-wrapper.jar");
    REQUIRE(jar.ok());
    CHECK_MESSAGE(*jar == pins[gradle].second, "gradle-wrapper.jar is not the wrapper jar Gradle "
                                                   << gradle << " publishes (" << pins[gradle].second << ")");
}

// The Emscripten SDK installer is a git repository: a plain clone is whatever the tip of emsdk is that day. A workflow
// that gets it (clone or fetch) names the commit of the emsdk tag in `EMSDK_COMMIT` and fetches or checks out only that, and that commit is the one
// `factoria setup webplayer` downloads (tools/common/src/setup_pins.cpp).
TEST_CASE("ci pins: a workflow that gets emsdk fetches the pinned commit of its tag") {
    const SetupPin* pin = find_setup_pin("emsdk");
    INFO("the emsdk pin of tools/common/src/setup_pins.cpp was not found for any host/arch");
    REQUIRE(pin != nullptr);
    const std::string prefix = "https://github.com/emscripten-core/emsdk/archive/";
    REQUIRE(pin->url.rfind(prefix, 0) == 0);
    const std::string expected = pin->url.substr(prefix.size(), 40);
    const std::regex commitLine(R"(^\s+EMSDK_COMMIT:\s*([0-9a-f]{40})\s*(#.*)?$)");
    const std::regex checkout(R"(\b(fetch|checkout)\b.*\$\{?EMSDK_COMMIT\b)");
    const std::regex getsEmsdk(R"(\bgit\b.*\b(clone|fetch|pull)\b)");
    int clones = 0;
    for (const stdfs::path& file : workflows()) {
        bool clone = false, hasCommit = false, hasCheckout = false;
        for (const std::string& line : lines_of(file)) {
            if (is_comment(line)) continue;
            std::smatch m;
            if (std::regex_search(line, getsEmsdk) && line.find("emscripten-core/emsdk") != std::string::npos)
                clone = true;
            if (std::regex_match(line, m, commitLine)) {
                hasCommit = true;
                CHECK_MESSAGE(m[1] == expected, file.filename().string()
                                                    << ": EMSDK_COMMIT is not the commit of the emsdk pin "
                                                       "in setup_pins.cpp ("
                                                    << expected << ")");
            }
            if (std::regex_search(line, checkout)) hasCheckout = true;
        }
        if (!clone) continue;
        ++clones;
        CHECK_MESSAGE(hasCommit, file.filename().string()
                                     << ": it gets emsdk but names no `EMSDK_COMMIT: <40-hex commit>`");
        CHECK_MESSAGE(hasCheckout, file.filename().string()
                                       << ": it gets emsdk but never fetches or checks out $EMSDK_COMMIT");
    }
    CHECK(clones == 2);  // ci.yml (web) and release.yml (web player)
}
