// resolve_test_files (fa/runtime/test_files.h).
#include "fa/runtime/test_files.h"

#include <algorithm>
#include <set>

#include "fa/core/fs.h"
#include "fa/core/strings.h"

namespace fa {

namespace {

std::vector<std::string> all_test_files() {
    std::vector<std::string> out;
    for (const std::string& f : fs::list("tests", true, ".js"))
        if (is_test_file_name(f)) out.push_back(f);
    std::sort(out.begin(), out.end());
    return out;
}

// `path` starts with `prefix` ("tests/..."): on Windows and macOS file names ignore case, so "Tests/ui" is the folder
// tests/ui there (the listing names it "tests/ui"); on Linux it is another folder.
bool starts_with_path(std::string_view path, std::string_view prefix) {
#if defined(_WIN32) || defined(__APPLE__)
    return path.size() >= prefix.size() &&
           to_lower(std::string(path.substr(0, prefix.size()))) == to_lower(std::string(prefix));
#else
    return starts_with(path, prefix);
#endif
}

bool same_path(std::string_view a, std::string_view b) { return a.size() == b.size() && starts_with_path(a, b); }

}  // namespace

bool is_test_file_name(std::string_view path) { return starts_with(path, "tests/") && ends_with(path, ".test.js"); }

Result<std::vector<std::string>> resolve_test_files(const std::vector<std::string>& args) {
    const std::vector<std::string> known = all_test_files();
    if (args.empty()) return known;
    const std::set<std::string> knownSet(known.begin(), known.end());
    const std::string list =
        known.empty() ? "This project has no tests/**/*.test.js yet." : "Test files: " + join(known, ", ") + ".";
    // Only the files of tests/ run: the project trust hashes exactly those (fa/tooling/project_trust.h).
    auto outside = [&](const std::string& shown) {
        return Error{shown +
                         " is not in the project's tests/ folder (or is in a folder linked into it), and only the test "
                         "files under tests/ run.",
                     "Move it into tests/ (for example tests/" + fs::filename(shown.substr(1, shown.size() - 2)) +
                         "): the project's trust covers exactly the tests there. " + list};
    };
    std::set<std::string> out;
    for (const std::string& raw : args) {
        std::string arg = raw;
        std::replace(arg.begin(), arg.end(), '\\', '/');
        while (arg.rfind("./", 0) == 0) arg.erase(0, 2);
        const std::string shown = "'" + raw + "'";
        if (arg.empty())
            return Error{"An empty test file name was given.",
                         "Pass test files such as tests/saves.test.js, a folder or a glob like \"tests/ui*.test.js\"."};
        if (arg.find_first_of("*?") != std::string::npos) {
            const std::size_t before = out.size();
            for (const std::string& f : known)
                if (glob_match(arg, f)) out.insert(f);
            if (out.size() == before)
                return Error{"The pattern " + shown + " matches no test file.",
                             list + " A pattern is project-relative; * stays inside a folder, ** crosses folders."};
            continue;
        }
        auto norm = fs::normalize_checked(arg);
        if (!norm) return Error{"The test path " + shown + " is outside the project.", norm.error().to_string()};
        arg = *norm;
        if (fs::is_directory(arg)) {
            if (!same_path(arg, "tests") && !starts_with_path(arg, "tests/")) return outside(shown);
            const std::size_t before = out.size();
            const std::string prefix = same_path(arg, "tests") ? "tests/" : arg + "/";
            for (const std::string& f : known)
                if (starts_with_path(f, prefix)) out.insert(f);
            if (out.size() == before)
                return Error{"The folder " + shown + " has no *.test.js file.",
                             "Test files end in .test.js, for example tests/saves.test.js. A folder linked into tests/ "
                             "is not looked into: put the files themselves there."};
            continue;
        }
        if (!ends_with(arg, ".test.js"))
            return Error{
                shown + " is not a test file: test files end in .test.js.",
                "Pass a test file such as tests/saves.test.js, a folder or a glob like \"tests/ui*.test.js\". " + list};
        if (!fs::exists(arg)) {
            const std::string near = did_you_mean(arg, known);
            return Error{"Test file " + shown + " does not exist.", (near.empty() ? std::string() : near + " ") + list};
        }
        if (!knownSet.count(arg)) {
            // The same file in another case (Windows and macOS names ignore it): the name the listing gives.
            auto same = std::find_if(known.begin(), known.end(),
                                     [&](const std::string& f) { return to_lower(f) == to_lower(arg); });
            if (same == known.end()) return outside(shown);
            arg = *same;
        }
        out.insert(arg);
    }
    return std::vector<std::string>(out.begin(), out.end());
}

}  // namespace fa
