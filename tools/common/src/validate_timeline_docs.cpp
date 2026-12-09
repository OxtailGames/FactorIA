// project.validate for timeline documents (`*.timeline.json`, docs/animation/ANIMATION_TIMELINE.md): every problem of a file is an error
// with its JSON pointer and the fix, a sound, music or font file that is not in the project is an error, and the warnings of the parser
// (a fade that does not change anything) are warnings. Entities are not checked here (they need a scene: timeline.check does that).
#include <algorithm>
#include <set>

#include "assets_internal.h"
#include "fa/core/strings.h"
#include "fa/scene/timeline.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

std::vector<std::string> list_timeline_documents(const std::string& projectDir) {
    std::vector<std::string> out;
    std::error_code ec;
    const stdfs::path root = stdfs::path(projectDir);
    if (!stdfs::is_directory(root, ec)) return out;
    // The whole project, as the scene validator walks it: a timeline may live in any folder.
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
        if (ends_with(to_lower(rel), ".timeline.json")) out.push_back(rel);
    }
    std::sort(out.begin(), out.end());
    return out;
}

}  // namespace

void check_timeline_documents(const std::string& projectDir, std::vector<ValidationIssue>& errors,
                              std::vector<ValidationIssue>& warnings) {
    const std::vector<std::string> files = list_timeline_documents(projectDir);
    for (const std::string& rel : files) {
        auto text = tooling_detail::read_file(project_file(projectDir, rel));
        if (!text) {
            errors.push_back({rel, "", "The timeline cannot be read.", "Check the file's permissions."});
            continue;
        }
        auto json = parse_json(*text, rel);
        if (!json.ok()) {
            errors.push_back({rel, "", json.error().message,
                              json.error().hint.empty()
                                  ? "Fix the JSON syntax; schemas/timeline.schema.json describes the format."
                                  : json.error().hint});
            continue;
        }
        std::vector<TimelineIssue> issues;
        auto doc = parse_timeline(*json, rel, &issues);
        if (doc.ok()) {
            const auto missing = timeline_missing_assets(**doc, [&](const std::string& file) {
                std::error_code ec;
                return stdfs::exists(project_file(projectDir, file), ec);
            });
            issues.insert(issues.end(), missing.begin(), missing.end());
        } else if (issues.empty()) {
            issues.push_back({true, "", doc.error().message, doc.error().hint});
        }
        for (const TimelineIssue& i : issues)
            (i.error ? errors : warnings)
                .push_back(
                    {rel, i.pointer, i.message,
                     i.hint.empty()
                         ? "Fix the timeline (docs/animation/ANIMATION_TIMELINE.md, schemas/timeline.schema.json)."
                         : i.hint});
    }
}

}  // namespace fa::assets_detail
