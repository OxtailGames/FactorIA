// Every reader of data other people wrote has a fuzz target (tools/fuzz/README.md, "Every reader brings a fuzz target"). The
// readers come from the code where it can list them (the importers of assets.import: asset_importers()) and from the table
// tools/fuzz/readers.txt for the rest; the targets come from tools/fuzz/targets/ and the fa_add_fuzz_target lines of
// tools/fuzz/CMakeLists.txt. The test fails, and says what to add and where, when
//   - an importer extension has no line in the table,
//   - a line names a target with no tools/fuzz/targets/<name>.cpp or no fa_add_fuzz_target line,
//   - a target file or a CMake line is named by no line of the table,
//   - a line is not `<reader> <target>` or has a reader twice, or `none` has no reason.
#include <doctest.h>

#include <algorithm>
#include <filesystem>
#include <fstream>
#include <map>
#include <regex>
#include <set>
#include <sstream>
#include <string>
#include <vector>

#include "fa/tooling/asset_import.h"
#include "fa_test_paths.h"  // FA_REPO_ROOT

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

struct FuzzInputs {
    std::vector<std::string> importerExtensions;           // from asset_importers()
    std::vector<std::string> tableLines;                   // tools/fuzz/readers.txt, one string per line
    std::set<std::string> targetFiles;                     // tools/fuzz/targets/<name>.cpp
    std::set<std::string> cmakeTargets;                    // fa_add_fuzz_target(<name> ...) of tools/fuzz/CMakeLists.txt
};

std::vector<std::string> lines_of(const stdfs::path& path) {
    std::ifstream in(path, std::ios::binary);
    std::stringstream ss;
    ss << in.rdbuf();
    std::vector<std::string> lines;
    std::istringstream text(ss.str());
    std::string line;
    while (std::getline(text, line)) {
        if (!line.empty() && line.back() == '\r') line.pop_back();  // a checkout on Windows has CRLF
        lines.push_back(line);
    }
    return lines;
}

// What is wrong, one teaching message per problem; empty when every reader has a target.
std::vector<std::string> fuzz_coverage_problems(const FuzzInputs& in) {
    std::vector<std::string> problems;
    std::map<std::string, std::string> targetOf;  // reader -> target
    std::set<std::string> namedTargets;
    int lineNo = 0;
    for (const std::string& raw : in.tableLines) {
        ++lineNo;
        std::istringstream words(raw);
        std::string reader, target, reason;
        if (!(words >> reader) || reader[0] == '#') continue;
        const std::string where = "tools/fuzz/readers.txt:" + std::to_string(lineNo) + " (" + reader + ")";
        if (!(words >> target)) {
            problems.push_back(where + " has no fuzz target. Write `<reader>  <target>`, the target being the name of "
                               "tools/fuzz/targets/<name>.cpp.");
            continue;
        }
        std::getline(words, reason);
        if (!targetOf.emplace(reader, target).second) {
            problems.push_back(where + " is listed twice. Keep one line per reader.");
            continue;
        }
        if (target == "none") {
            if (reason.find_first_not_of(" \t") == std::string::npos)
                problems.push_back(where + " says `none` without a reason. After `none` write why no fuzz target "
                                   "applies (which outside program reads the file instead).");
            continue;
        }
        namedTargets.insert(target);
        if (!in.targetFiles.count(target))
            problems.push_back(where + " names the fuzz target '" + target + "', but tools/fuzz/targets/" + target +
                               ".cpp does not exist. Add the target (extern \"C\" int LLVMFuzzerTestOneInput, a seed "
                               "corpus in tools/fuzz/corpus/" + target + "/) or fix the name.");
        else if (!in.cmakeTargets.count(target))
            problems.push_back(where + " names the fuzz target '" + target + "', whose file exists but is not listed. "
                               "Add `fa_add_fuzz_target(" + target + " DEPS <libraries>)` to tools/fuzz/CMakeLists.txt.");
    }
    for (const std::string& ext : in.importerExtensions)
        if (!targetOf.count("import:" + ext))
            problems.push_back("assets.import reads '" + ext + "' files, and tools/fuzz/readers.txt has no line for "
                               "`import:" + ext + "`. Add a fuzz target for the new reader (tools/fuzz/targets/<name>.cpp, "
                               "a corpus, a fa_add_fuzz_target line) and write `import:" + ext + "  <name>` in "
                               "tools/fuzz/readers.txt (`none` and a reason only when an outside program parses the file).");
    for (const std::string& file : in.targetFiles)
        if (!namedTargets.count(file))
            problems.push_back("tools/fuzz/targets/" + file + ".cpp is named by no line of tools/fuzz/readers.txt. Add "
                               "`reader:<the function it fuzzes>  " + file + "` there, so the next reader of the same format "
                               "finds it.");
    for (const std::string& name : in.cmakeTargets)
        if (!in.targetFiles.count(name))
            problems.push_back("tools/fuzz/CMakeLists.txt lists fa_add_fuzz_target(" + name + "), but tools/fuzz/targets/" +
                               name + ".cpp does not exist.");
    return problems;
}

std::string joined(const std::vector<std::string>& v) {
    std::string out;
    for (const std::string& s : v) out += "\n  - " + s;
    return out;
}

FuzzInputs real_inputs() {
    const stdfs::path fuzz = stdfs::path(FA_REPO_ROOT) / "tools" / "fuzz";
    FuzzInputs in;
    for (const AssetImporterInfo& i : asset_importers()) in.importerExtensions.push_back(i.extension);
    in.tableLines = lines_of(fuzz / "readers.txt");
    for (const auto& e : stdfs::directory_iterator(fuzz / "targets"))
        if (e.path().extension() == ".cpp") in.targetFiles.insert(e.path().stem().string());
    const std::regex add(R"(^\s*fa_add_fuzz_target\(\s*(\w+))");
    for (const std::string& line : lines_of(fuzz / "CMakeLists.txt")) {
        std::smatch m;
        if (std::regex_search(line, m, add)) in.cmakeTargets.insert(m[1]);
    }
    return in;
}

}  // namespace

TEST_CASE("fuzz coverage: every reader of the engine has a fuzz target") {
    const FuzzInputs in = real_inputs();
    REQUIRE_FALSE(in.importerExtensions.empty());
    REQUIRE_FALSE(in.cmakeTargets.empty());
    const auto problems = fuzz_coverage_problems(in);
    INFO("readers without a fuzz target (tools/fuzz/README.md):" << joined(problems));
    CHECK(problems.empty());
}

TEST_CASE("fuzz coverage: the check says which reader, which target file and where to list it") {
    FuzzInputs in;
    in.importerExtensions = {".psd", ".vox"};
    in.targetFiles = {"psd", "orphan", "unlisted"};
    in.cmakeTargets = {"psd", "orphan", "ghost"};
    in.tableLines = {"# comment",
                     "import:.psd psd",
                     "reader:a  missing_file",
                     "reader:b  unlisted",
                     "reader:c  none",
                     "reader:c  psd",
                     "reader:d"};
    const std::string all = joined(fuzz_coverage_problems(in));
    CHECK(all.find("`import:.vox`") != std::string::npos);                     // a reader with no line
    CHECK(all.find("tools/fuzz/targets/missing_file.cpp does not exist") != std::string::npos);
    CHECK(all.find("fa_add_fuzz_target(unlisted DEPS") != std::string::npos);  // a file with no CMake line
    CHECK(all.find("(reader:c)") != std::string::npos);                          // `none` with no reason, then a duplicate
    CHECK(all.find("has no fuzz target") != std::string::npos);
    CHECK(all.find("targets/orphan.cpp is named by no line") != std::string::npos);
    CHECK(all.find("fa_add_fuzz_target(ghost)") != std::string::npos);
    // A complete table has no problem.
    in.importerExtensions = {".psd"};
    in.targetFiles = {"psd"};
    in.cmakeTargets = {"psd"};
    in.tableLines = {"import:.psd psd", "import:.fbx none an outside program converts it"};
    CHECK(fuzz_coverage_problems(in).empty());
}
