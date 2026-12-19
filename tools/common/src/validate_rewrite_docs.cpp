// project.validate for rewrite documents (`*.rewrite.json`, docs/ai-guide/AI_GUIDE_TILEMAPS_GENERATE.md, "Rewrite rules"): every problem of
// a file is an error with its JSON pointer and the fix; the parser's warnings and the rules that can never match are warnings. The
// grid a document runs on is not known here, so a rule counts as able to match when its `from` needs only the empty cell, a named
// value or a value that an earlier rule writes (tilemap.rewrite reports the same check against the real start grid). The names of the
// rules.values of the project's Tilemaps (scenes and prefabs) are known names, as they are when the command runs on that Tilemap; a
// value a script gives a Tilemap at run time is not seen, so write it as a number or name it in the document's "values".
#include <algorithm>
#include <map>
#include <set>

#include "assets_internal.h"
#include "fa/core/strings.h"
#include "fa/scene/tile_rewrite.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

std::vector<std::string> list_rewrite_documents(const std::string& projectDir) {
    std::vector<std::string> out;
    std::error_code ec;
    const stdfs::path root = stdfs::path(projectDir);
    if (!stdfs::is_directory(root, ec)) return out;
    // The whole project, as the timeline validator walks it: a rewrite document may live in any folder.
    for (stdfs::recursive_directory_iterator it(root, stdfs::directory_options::skip_permission_denied, ec), end;
         !ec && it != end; it.increment(ec)) {
        const bool topBuild = it.depth() == 0 && it->path().filename() == "build";
        if (it->is_directory(ec) &&
            (topBuild || it->path().filename() == "node_modules" || starts_with(it->path().filename().string(), "."))) {
            it.disable_recursion_pending();
            continue;
        }
        if (!it->is_regular_file(ec)) continue;
        const std::string rel = stdfs::relative(it->path(), projectDir, ec).generic_string();
        if (ends_with(to_lower(rel), ".rewrite.json")) out.push_back(rel);
    }
    std::sort(out.begin(), out.end());
    return out;
}

}  // namespace

void check_rewrite_documents(const std::string& projectDir, std::vector<ValidationIssue>& errors,
                             std::vector<ValidationIssue>& warnings, const std::map<std::string, int>& projectValues,
                             const std::set<int>& projectNumbers) {
    const std::vector<std::string> files = list_rewrite_documents(projectDir);
    for (const std::string& rel : files) {
        auto text = tooling_detail::read_file(project_file(projectDir, rel));
        if (!text) {
            errors.push_back({rel, "", "The rewrite document cannot be read.", "Check the file's permissions."});
            continue;
        }
        auto json = parse_json(*text, rel);
        if (!json.ok()) {
            errors.push_back({rel, "", json.error().message,
                              json.error().hint.empty()
                                  ? "Fix the JSON syntax; schemas/rewrite.schema.json describes the format."
                                  : json.error().hint});
            continue;
        }
        const std::string fallback = "Fix the rewrite document (docs/ai-guide/AI_GUIDE_TILEMAPS_GENERATE.md, \"Rewrite "
                                     "rules\", schemas/rewrite.schema.json).";
        // A name the document defines in its own "values" keeps the document's number: the document may run on a grid whose Tilemap
        // numbers it differently, so the project's number for that name is not offered (it would be a false conflict).
        std::map<std::string, int> names = projectValues;
        if (json->is_object() && json->contains("values") && (*json)["values"].is_object())
            for (auto it = (*json)["values"].begin(); it != (*json)["values"].end(); ++it) names.erase(it.key());
        std::vector<TilemapIssue> issues = rewrite_issues(*json, names);
        const bool failed = std::any_of(issues.begin(), issues.end(), [](const TilemapIssue& i) { return i.error; });
        if (!failed) {
            auto program = parse_rewrite(*json, names);
            if (program.ok()) {
                std::set<int> start{0};
                for (const auto& kv : program->values) start.insert(kv.second);
                start.insert(projectNumbers.begin(), projectNumbers.end());
                const std::vector<int> cells(start.begin(), start.end());
                for (TilemapIssue& i : rewrite_never_match_issues(*program, cells)) {
                    i.message += " (checked against a grid that holds only 0, the document's values and the values of "
                                 "the project's "
                                 "Tilemaps; a grid with other values may match)";
                    issues.push_back(std::move(i));
                }
            }
        }
        for (const TilemapIssue& i : issues)
            (i.error ? errors : warnings).push_back({rel, i.pointer, i.message, i.hint.empty() ? fallback : i.hint});
    }
}

}  // namespace fa::assets_detail
