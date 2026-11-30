// What CI runs and what the Android export ships is pinned by content (docs/design/BUILDING_CI.md, "Pinned actions and
// downloads"): every `uses:` of a workflow names a full commit with its release in a comment, a workflow downloads no
// program without scripts/ci-fetch.sh checking its SHA-256, and the Gradle wrapper matches the hashes Gradle publishes.
// scripts/check-ci-pins.py makes the same checks for the lint job; this test lets ctest catch them too. Nothing here needs
// the network or GitHub.
#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <map>
#include <regex>
#include <sstream>
#include <string>
#include <vector>

#include "fa/core/hash.h"
#include "fa_test_paths.h"  // FA_REPO_ROOT

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

// The lines of a text file; a Windows checkout has CRLF and git may add a BOM-less LF-only file the other way: both read alike.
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
        }
    }
    const std::string script = [] {
        std::string all;
        for (const std::string& l : lines_of(stdfs::path(FA_REPO_ROOT) / "scripts" / "ci-fetch.sh")) all += l + "\n";
        return all;
    }();
    CHECK(script.find("is not the pinned file: expected SHA-256") != std::string::npos);
    CHECK(script.find("mv \"$part\" \"$out\"") !=
          std::string::npos);  // the real name only exists once the hash matched
}

TEST_CASE("ci pins: the Windows ccache and Inno Setup downloads list their hash once per workflow") {
    const std::regex sha(R"(^  ([A-Z0-9_]+)_SHA256: ([0-9a-f]{64})$)");
    for (const char* name : {"ci.yml", "release.yml"}) {
        std::map<std::string, std::string> hashes;
        for (const std::string& line : lines_of(stdfs::path(FA_REPO_ROOT) / ".github" / "workflows" / name)) {
            std::smatch m;
            if (std::regex_match(line, m, sha)) hashes[m[1]] = m[2];
        }
        CHECK_MESSAGE(hashes.count("CCACHE_WINDOWS") == 1, name << ": no top-level CCACHE_WINDOWS_SHA256");
        if (std::string(name) == "release.yml")
            CHECK_MESSAGE(hashes.count("INNOSETUP") == 1, name << ": no INNOSETUP_SHA256");
    }
}

TEST_CASE("gradle wrapper: the properties and the jar match the hashes Gradle publishes") {
    const stdfs::path root(FA_REPO_ROOT);
    const stdfs::path wrapper = root / "platforms" / "android" / "gradle" / "wrapper";

    std::map<std::string, std::pair<std::string, std::string>> pins;  // version -> {bin zip, wrapper jar}
    const std::regex pin(R"(^(\d[\d.]*)\s+([0-9a-f]{64})\s+([0-9a-f]{64})\s*$)");
    for (const std::string& line : lines_of(root / "tools" / "ci" / "gradle-wrapper-pins.txt")) {
        std::smatch m;
        if (std::regex_match(line, m, pin)) pins[m[1]] = {m[2], m[3]};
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
    REQUIRE_MESSAGE(std::regex_search(url, m, std::regex(R"(gradle-(\d[\d.]*)-(?:bin|all)\.zip$)")), url);
    const std::string gradle = m[1];
    REQUIRE_MESSAGE(pins.count(gradle) == 1, "tools/ci/gradle-wrapper-pins.txt has no line for Gradle " << gradle);

    CHECK_MESSAGE(props["distributionSha256Sum"] == pins[gradle].first,
                  "distributionSha256Sum is not the published hash of gradle-" << gradle << "-bin.zip");
    auto jar = sha256_file_hex(wrapper / "gradle-wrapper.jar");
    REQUIRE(jar.ok());
    CHECK_MESSAGE(*jar == pins[gradle].second, "gradle-wrapper.jar is not the wrapper jar Gradle "
                                                   << gradle << " publishes (" << pins[gradle].second << ")");
}
