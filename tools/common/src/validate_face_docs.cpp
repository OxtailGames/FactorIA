// project.validate for the face documents (`*.visemes.json`, `*.moods.json`; docs/animation/ANIMATION_FACES.md): the game's parsers
// (parse_visemes, parse_moods) have the last word on the form, and what they refuse is an error with the file, the JSON pointer and
// the fix. A visemes track whose `audio` clip is no longer in the project is a warning (the track still plays; the clip is only the
// record of where it came from, and what audio.visemes reads to make it again).
#include <algorithm>
#include <format>

#include "assets_internal.h"
#include "fa/core/strings.h"
#include "fa/scene/moods.h"
#include "fa/scene/viseme.h"
#include "util.h"

namespace fa::assets_detail {

std::vector<std::string> find_files_with_suffix(const std::string& projectDir, const std::string& suffix) {
    std::vector<std::string> out;
    std::error_code ec;
    const stdfs::path root = stdfs::path(projectDir);
    if (!stdfs::is_directory(root, ec)) return out;
    for (stdfs::recursive_directory_iterator it(root, stdfs::directory_options::skip_permission_denied, ec), end;
         !ec && it != end; it.increment(ec)) {
        const std::string name = fs::path_to_utf8(it->path().filename());
        const bool topBuild = it.depth() == 0 && name == "build";
        if (it->is_directory(ec) && (topBuild || name == "node_modules" || starts_with(name, "."))) {
            it.disable_recursion_pending();
            continue;
        }
        if (!it->is_regular_file(ec)) continue;
        const std::string rel = fs::path_to_utf8(stdfs::relative(it->path(), root, ec));
        std::string slashed = rel;
        std::replace(slashed.begin(), slashed.end(), '\\', '/');
        if (ends_with(to_lower(slashed), suffix)) out.push_back(slashed);
    }
    std::sort(out.begin(), out.end());
    return out;
}

namespace {

// The parsers' messages start with "<file>: /pointer ...": the pointer goes in its own field.
ValidationIssue issue_from(const std::string& rel, const Error& e, const char* fallbackHint) {
    std::string message = e.message;
    std::string pointer;
    const std::string prefix = rel + ": ";
    if (starts_with(message, prefix)) {
        std::string rest = message.substr(prefix.size());
        if (!rest.empty() && rest[0] == '/') {
            const auto space = rest.find(' ');
            pointer = rest.substr(0, space);
            message = space == std::string::npos ? std::string() : rest.substr(space + 1);
        } else {
            message = rest;
        }
    }
    return {rel, pointer, message, e.hint.empty() ? fallbackHint : e.hint};
}

void check_documents(const std::string& projectDir, const std::string& suffix, bool visemes,
                     std::vector<ValidationIssue>& errors, std::vector<ValidationIssue>& warnings) {
    for (const std::string& rel : find_files_with_suffix(projectDir, suffix)) {
        auto text = tooling_detail::read_file(project_file(projectDir, rel));
        if (!text) {
            errors.push_back({rel, "", "The file cannot be read.", "Check the file's permissions."});
            continue;
        }
        auto json = parse_json(*text, rel);
        if (!json.ok()) {
            errors.push_back({rel, "", json.error().message,
                              json.error().hint.empty() ? "Fix the JSON syntax." : json.error().hint});
            continue;
        }
        if (visemes) {
            auto track = parse_visemes(*json, rel);
            if (!track.ok()) {
                errors.push_back(issue_from(rel, track.error(),
                                            "Fix the track (docs/animation/ANIMATION_FACES.md, \"The visemes track\"); "
                                            "audio.visemes makes a valid one from a voice clip."));
                continue;
            }
            if (!track->audio.empty()) {
                auto norm = fs::normalize_checked(track->audio);
                std::error_code ec;
                if (!norm.ok() || norm->empty() || !stdfs::exists(project_file(projectDir, *norm), ec))
                    warnings.push_back(
                        {rel, "/audio",
                         std::format("The audio clip '{}' this track was made from is not in the project.",
                                     track->audio),
                         "The track still plays. Put the clip back (or change `audio` to its new path) so "
                         "audio.visemes can make "
                         "the track again after the clip changes."});
            }
        } else {
            auto moods = parse_moods(*json, rel);
            if (!moods.ok())
                errors.push_back(
                    issue_from(rel, moods.error(), "Fix the moods (docs/animation/ANIMATION_FACES.md, \"Moods\")."));
        }
    }
}

}  // namespace

void check_face_documents(const std::string& projectDir, std::vector<ValidationIssue>& errors,
                          std::vector<ValidationIssue>& warnings) {
    check_documents(projectDir, ".visemes.json", true, errors, warnings);
    check_documents(projectDir, ".moods.json", false, errors, warnings);
}

}  // namespace fa::assets_detail
