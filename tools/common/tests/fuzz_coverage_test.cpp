// Every reader of data other people wrote has a fuzz target (tools/fuzz/README.md, "Every reader brings a fuzz target"). The
// readers come from the code where it can list them (the importers of assets.import: asset_importers()) and from the table
// tools/fuzz/readers.txt for the rest; the targets come from tools/fuzz/targets/ and the fa_add_fuzz_target lines of
// tools/fuzz/CMakeLists.txt. The test fails, and says what to add and where, when
//   - an importer extension has no line in the table,
//   - a line names a target with no tools/fuzz/targets/<name>.cpp or no fa_add_fuzz_target line,
//   - a target file or a CMake line is named by no line of the table,
//   - a line is not `<reader> <target>` or has a reader twice, or `none` has no reason,
//   - a `reader:<function>` names a function no source of engine/ or tools/ mentions (a renamed or misspelled reader),
//   - the matrix of .github/workflows/fuzz-weekly.yml and the fa_add_fuzz_target lines do not list the same targets.
#include <doctest.h>

#include <cctype>
#include <cstdint>
#include <cstring>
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
    std::vector<std::string> importerExtensions;  // from asset_importers()
    std::vector<std::string> tableLines;          // tools/fuzz/readers.txt, one string per line
    std::set<std::string> targetFiles;            // tools/fuzz/targets/<name>.cpp
    std::set<std::string> cmakeTargets;           // fa_add_fuzz_target(<name> ...) of tools/fuzz/CMakeLists.txt
    std::set<std::string> matrixTargets;          // `target: [...]` of .github/workflows/fuzz-weekly.yml
    int matrixLine = 0;                           // the line of that list (0 when the test does not check it)
    bool checkSources = false;                    // check that every `reader:<function>` exists in the sources
    std::set<std::string> sourceIdentifiers;      // every identifier of the sources of engine/ and tools/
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
                               "corpus in tools/fuzz/corpus/" +
                               target + "/) or fix the name.");
        else if (!in.cmakeTargets.count(target))
            problems.push_back(where + " names the fuzz target '" + target +
                               "', whose file exists but is not listed. "
                               "Add `fa_add_fuzz_target(" +
                               target + " DEPS <libraries>)` to tools/fuzz/CMakeLists.txt.");
    }
    for (const std::string& ext : in.importerExtensions)
        if (!targetOf.count("import:" + ext))
            problems.push_back(
                "assets.import reads '" + ext +
                "' files, and tools/fuzz/readers.txt has no line for "
                "`import:" +
                ext +
                "`. Add a fuzz target for the new reader (tools/fuzz/targets/<name>.cpp, "
                "a corpus, a fa_add_fuzz_target line) and write `import:" +
                ext +
                "  <name>` in "
                "tools/fuzz/readers.txt (`none` and a reason only when an outside program parses the file).");
    for (const std::string& file : in.targetFiles)
        if (!namedTargets.count(file))
            problems.push_back("tools/fuzz/targets/" + file +
                               ".cpp is named by no line of tools/fuzz/readers.txt. Add "
                               "`reader:<the function it fuzzes>  " +
                               file +
                               "` there, so the next reader of the same format "
                               "finds it.");
    for (const std::string& name : in.cmakeTargets)
        if (!in.targetFiles.count(name))
            problems.push_back("tools/fuzz/CMakeLists.txt lists fa_add_fuzz_target(" + name +
                               "), but tools/fuzz/targets/" + name + ".cpp does not exist.");
    if (in.matrixLine > 0) {
        const std::string where = ".github/workflows/fuzz-weekly.yml:" + std::to_string(in.matrixLine);
        for (const std::string& name : in.cmakeTargets)
            if (!in.matrixTargets.count(name))
                problems.push_back("The weekly fuzz run does not run '" + name + "': add `" + name +
                                   "` to the `target: [...]` list at " + where +
                                   " (a target the matrix lacks is never fuzzed for longer than CI's 60 seconds).");
        for (const std::string& name : in.matrixTargets)
            if (!in.cmakeTargets.count(name))
                problems.push_back(where + " lists '" + name +
                                   "', which has no fa_add_fuzz_target line in "
                                   "tools/fuzz/CMakeLists.txt: remove it from the matrix or add the line.");
    }
    if (in.checkSources) {
        int number = 0;
        for (const std::string& raw : in.tableLines) {
            ++number;
            std::istringstream words(raw);
            std::string reader;
            if (!(words >> reader) || reader.rfind("reader:", 0) != 0) continue;
            // This only proves the identifier still exists in a source (it catches a rename or a typo), not that the
            // function it names is what the target calls.
            std::string name = reader.substr(7);
            if (const auto paren = name.find('('); paren != std::string::npos) name.resize(paren);
            if (const auto colons = name.rfind("::"); colons != std::string::npos) name = name.substr(colons + 2);
            if (name.empty() || !in.sourceIdentifiers.count(name))
                problems.push_back("tools/fuzz/readers.txt:" + std::to_string(number) + " names the reader '" +
                                   reader.substr(7) +
                                   "', and no source of engine/ or tools/ has a function or class '" + name +
                                   "'. Fix the name "
                                   "(it was renamed or misspelled) or remove the line.");
        }
    }
    return problems;
}

std::string joined(const std::vector<std::string>& v) {
    std::string out;
    for (const std::string& s : v) out += "\n  - " + s;
    return out;
}

// Every identifier of the C and C++ sources under `dir`. About 96 of the 131 MB under engine/ and tools/ are generated byte
// arrays (the compiled shaders, engine/render/src/shaders/*.glsl.h and the ray-tracing rt/*.rt.h): no reader is named
// there, and reading them character by character is what a 4-vCPU MSVC Debug run cannot afford within the test's CPU limit.
// So the `shaders` folders, the `.glsl.h` and `.rt.h` files and any file over 1 MB are skipped, and each file is read once.
void collect_identifiers(const stdfs::path& dir, std::set<std::string>& out) {
    constexpr std::uintmax_t kMaxSourceBytes = 1024 * 1024;
    const auto ends_with = [](const std::string& s, const char* suffix) {
        const std::size_t n = std::strlen(suffix);
        return s.size() >= n && s.compare(s.size() - n, n, suffix) == 0;
    };
    std::error_code ec;
    for (stdfs::recursive_directory_iterator it(dir, ec), end; !ec && it != end; it.increment(ec)) {
        const stdfs::path& p = it->path();
        if (it->is_directory(ec)) {
            const std::string name = p.filename().string();
            if (name == "tests" || name == "fuzz" || name == "build" || name == ".git" || name == "shaders")
                it.disable_recursion_pending();
            continue;
        }
        const std::string ext = p.extension().string();
        if (ext != ".h" && ext != ".cpp" && ext != ".mm" && ext != ".m") continue;
        const std::string fileName = p.filename().string();
        if (ends_with(fileName, ".glsl.h") || ends_with(fileName, ".rt.h")) continue;
        std::error_code sizeEc;
        const std::uintmax_t size = stdfs::file_size(p, sizeEc);
        if (sizeEc || size > kMaxSourceBytes) continue;
        std::ifstream file(p, std::ios::binary);
        std::string text(static_cast<std::size_t>(size), '\0');  // one read, no stream-to-string copy
        if (!file.read(text.data(), static_cast<std::streamsize>(size))) continue;
        for (std::size_t i = 0; i < text.size();) {
            const auto c = static_cast<unsigned char>(text[i]);
            if (std::isalpha(c) || c == '_') {
                std::size_t j = i + 1;
                while (j < text.size() && (std::isalnum(static_cast<unsigned char>(text[j])) || text[j] == '_')) ++j;
                out.insert(text.substr(i, j - i));
                i = j;
            } else {
                ++i;
            }
        }
    }
}

FuzzInputs real_inputs() {
    const stdfs::path root(FA_REPO_ROOT);
    const stdfs::path fuzz = root / "tools" / "fuzz";
    // The files the test reads must be where the test looks: say where, and why, instead of passing over an empty table.
    REQUIRE_MESSAGE(stdfs::is_regular_file(fuzz / "readers.txt"),
                    "tools/fuzz/readers.txt is missing under "
                        << FA_REPO_ROOT
                        << ": it maps every reader of the engine to its fuzz target, "
                           "and without it this test would pass over a repository with no fuzz coverage. Restore the "
                           "file (or fix FA_REPO_ROOT).");
    REQUIRE_MESSAGE(stdfs::is_directory(fuzz / "targets"),
                    "tools/fuzz/targets/ is missing under "
                        << FA_REPO_ROOT
                        << ": it holds the fuzz targets, one <name>.cpp each, which the "
                           "table tools/fuzz/readers.txt names. Restore the folder (or fix FA_REPO_ROOT).");
    REQUIRE_MESSAGE(stdfs::is_regular_file(root / ".github" / "workflows" / "fuzz-weekly.yml"),
                    ".github/workflows/fuzz-weekly.yml is missing under "
                        << FA_REPO_ROOT
                        << ": its matrix runs every fuzz target for "
                           "longer than CI does, and this test compares it with tools/fuzz/CMakeLists.txt.");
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
    const std::regex matrix(R"(^\s*target:\s*\[([^\]]*)\])");
    int number = 0;
    for (const std::string& line : lines_of(root / ".github" / "workflows" / "fuzz-weekly.yml")) {
        ++number;
        std::smatch m;
        if (!std::regex_search(line, m, matrix)) continue;
        in.matrixLine = number;
        std::istringstream names(m[1].str());
        std::string name;
        while (std::getline(names, name, ',')) {
            const auto b = name.find_first_not_of(" \t");
            const auto e = name.find_last_not_of(" \t");
            if (b != std::string::npos) in.matrixTargets.insert(name.substr(b, e - b + 1));
        }
        break;
    }
    in.checkSources = true;
    collect_identifiers(root / "engine", in.sourceIdentifiers);
    collect_identifiers(root / "tools", in.sourceIdentifiers);
    return in;
}

}  // namespace

TEST_CASE("fuzz coverage: every reader of the engine has a fuzz target") {
    const FuzzInputs in = real_inputs();
    REQUIRE_FALSE(in.importerExtensions.empty());
    REQUIRE_FALSE(in.cmakeTargets.empty());
    REQUIRE_MESSAGE(in.matrixLine > 0,
                    ".github/workflows/fuzz-weekly.yml has no `target: [...]` matrix line: this test reads it.");
    REQUIRE_FALSE(in.sourceIdentifiers.empty());
    const auto problems = fuzz_coverage_problems(in);
    INFO("readers without a fuzz target (tools/fuzz/README.md):" << joined(problems));
    CHECK(problems.empty());
}

TEST_CASE("fuzz coverage: the check says which reader, which target file and where to list it") {
    FuzzInputs in;
    in.importerExtensions = {".psd", ".vox"};
    in.targetFiles = {"psd", "orphan", "unlisted"};
    in.cmakeTargets = {"psd", "orphan", "ghost"};
    in.tableLines = {
        "# comment",     "import:.psd psd", "reader:a  missing_file", "reader:b  unlisted", "reader:c  none",
        "reader:c  psd", "reader:d"};
    const std::string all = joined(fuzz_coverage_problems(in));
    CHECK(all.find("`import:.vox`") != std::string::npos);  // a reader with no line
    CHECK(all.find("tools/fuzz/targets/missing_file.cpp does not exist") != std::string::npos);
    CHECK(all.find("fa_add_fuzz_target(unlisted DEPS") != std::string::npos);  // a file with no CMake line
    CHECK(all.find("(reader:c)") != std::string::npos);  // `none` with no reason, then a duplicate
    CHECK(all.find("has no fuzz target") != std::string::npos);
    CHECK(all.find("targets/orphan.cpp is named by no line") != std::string::npos);
    CHECK(all.find("fa_add_fuzz_target(ghost)") != std::string::npos);
    // The matrix and the sources.
    in.matrixLine = 7;
    in.matrixTargets = {"psd", "stale"};
    in.checkSources = true;
    in.sourceIdentifiers = {"decode_x", "open_memory"};
    in.tableLines = {"reader:decode_x psd", "reader:Gone::vanished psd", "reader:PackReader::open_memory psd",
                     "reader:decompress(Codec::GDeflate) psd"};
    const std::string more = joined(fuzz_coverage_problems(in));
    CHECK(more.find("add `orphan` to the `target: [...]` list at .github/workflows/fuzz-weekly.yml:7") !=
          std::string::npos);
    CHECK(more.find("fuzz-weekly.yml:7 lists 'stale'") != std::string::npos);
    CHECK(more.find("readers.txt:2 names the reader 'Gone::vanished'") != std::string::npos);
    CHECK(more.find("readers.txt:3") == std::string::npos);  // a `Class::` prefix is stripped
    CHECK(more.find("readers.txt:4 names the reader 'decompress(Codec::GDeflate)'") != std::string::npos);
    CHECK(more.find("readers.txt:1") == std::string::npos);
    // A complete table has no problem.
    in.matrixLine = 0;
    in.checkSources = false;
    in.importerExtensions = {".psd"};
    in.targetFiles = {"psd"};
    in.cmakeTargets = {"psd"};
    in.tableLines = {"import:.psd psd", "import:.fbx none an outside program converts it"};
    CHECK(fuzz_coverage_problems(in).empty());
}
