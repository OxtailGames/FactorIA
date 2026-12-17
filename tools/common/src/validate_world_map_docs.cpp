// project.validate for the documents of "Worlds from a painted map" (`*.worldmap.json` and `*.biomes.json`, docs/BIG_WORLDS_WORLDMAP.md): the
// game's own parsers (parse_worldmap, parse_biomes) have the last word on the form, and their teaching messages carry the JSON pointer,
// which is moved into the issue's pointer here (a biome `layer` above 7 is one of those). What this file adds is what a parser cannot
// know: the files a world map names must be in the project (the pointer names the field), and an elevation or rainfall picture that is
// a colour PNG is a warning (the engine reads its luminance, which is rarely what a painter of heights meant).
#include <algorithm>
#include <cstring>
#include <format>

#include "assets_internal.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/scene/world_map_doc.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

std::vector<std::string> list_documents(const std::string& projectDir, const char* suffix) {
    std::vector<std::string> out;
    std::error_code ec;
    const stdfs::path root = fs::os_path(fs::path_from_utf8(projectDir));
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
        std::string rel = fs::path_to_utf8(it->path().lexically_relative(root));
        std::replace(rel.begin(), rel.end(), '\\', '/');
        if (ends_with(to_lower(rel), suffix)) out.push_back(rel);
    }
    std::sort(out.begin(), out.end());
    return out;
}

// A parser error is "<file>: <pointer>: <message>"; the pointer goes to its own field of the issue.
ValidationIssue from_parse_error(const std::string& rel, const Error& e, const char* fallbackHint) {
    std::string message = e.message, pointer;
    const std::string prefix = rel + ": ";
    if (starts_with(message, prefix)) {
        const std::string rest = message.substr(prefix.size());
        const auto colon = rest.find(": ");
        if (colon != std::string::npos && !rest.empty() && rest[0] == '/') {
            pointer = rest.substr(0, colon);
            message = rest.substr(colon + 2);
            if (pointer == "/") pointer.clear();
        }
    }
    return {rel, pointer, message, e.hint.empty() ? fallbackHint : e.hint};
}

// The colour type byte of a PNG's IHDR (0 gray, 2 RGB, 3 palette, 4 gray + alpha, 6 RGBA), or -1 when `bytes` is not a PNG.
int png_colour_type(const std::string& bytes) {
    static const unsigned char sig[8] = {0x89, 'P', 'N', 'G', 0x0D, 0x0A, 0x1A, 0x0A};
    if (bytes.size() < 26 || std::memcmp(bytes.data(), sig, 8) != 0) return -1;
    return static_cast<unsigned char>(bytes[25]);
}

// A path component equal to "..", or an absolute path, leaves the project.
bool leaves_project(const std::string& path) {
    if (starts_with(path, "/") || starts_with(path, "\\") || path.find(':') != std::string::npos) return true;
    std::string part;
    for (std::size_t i = 0; i <= path.size(); ++i) {
        if (i == path.size() || path[i] == '/' || path[i] == '\\') {
            if (part == "..") return true;
            part.clear();
        } else {
            part += path[i];
        }
    }
    return false;
}

// `missingHint` fits the field; a missing file is a warning when `missingIsWarning` (the sculpt picture: the panel writes it on the first
// stroke). `wantGray`: an elevation or rainfall picture that is not grayscale is a warning.
void check_picture(const std::string& projectDir, const std::string& rel, const std::string& pointer,
                   const std::string& path, const char* what, bool wantGray, const char* missingHint,
                   bool missingIsWarning, std::vector<ValidationIssue>& errors,
                   std::vector<ValidationIssue>& warnings) {
    if (path.empty()) return;
    if (leaves_project(path)) {
        errors.push_back({rel, pointer, std::format("The {} '{}' is not a path inside the project.", what, path),
                          "Write a project-relative path such as assets/maps/island.png."});
        return;
    }
    const stdfs::path file = fs::os_path(fs::path_from_utf8(projectDir) / fs::path_from_utf8(path));
    std::error_code ec;
    if (!stdfs::is_regular_file(file, ec)) {
        (missingIsWarning ? warnings : errors)
            .push_back({rel, pointer, std::format("The {} '{}' is not in the project.", what, path), missingHint});
        return;
    }
    if (!wantGray) return;
    auto bytes = tooling_detail::read_file(file);
    if (!bytes) return;
    const int type = png_colour_type(*bytes);
    if (type > 0 && type != 4)
        warnings.push_back({rel, pointer,
                            std::format("The {} '{}' is not a grayscale PNG (colour type {}).", what, path, type),
                            "The engine reads its luminance. Save a 16-bit grayscale PNG to keep every height."});
}

}  // namespace

void check_world_map_documents(const std::string& projectDir, std::vector<ValidationIssue>& errors,
                               std::vector<ValidationIssue>& warnings) {
    for (const std::string& rel : list_documents(projectDir, ".biomes.json")) {
        auto text = tooling_detail::read_file(project_file(projectDir, rel));
        if (!text) {
            errors.push_back({rel, "", "The biomes document cannot be read.", "Check the file's permissions."});
            continue;
        }
        auto json = parse_json(*text, rel);
        if (!json.ok()) {
            errors.push_back({rel, "", json.error().message,
                              json.error().hint.empty() ? "Fix the JSON syntax." : json.error().hint});
            continue;
        }
        auto doc = parse_biomes(*json, rel);
        if (!doc.ok())
            errors.push_back(from_parse_error(rel, doc.error(), "Fix the biomes (docs/BIG_WORLDS_WORLDMAP.md)."));
    }
    for (const std::string& rel : list_documents(projectDir, ".worldmap.json")) {
        auto text = tooling_detail::read_file(project_file(projectDir, rel));
        if (!text) {
            errors.push_back({rel, "", "The world map document cannot be read.", "Check the file's permissions."});
            continue;
        }
        auto json = parse_json(*text, rel);
        if (!json.ok()) {
            errors.push_back({rel, "", json.error().message,
                              json.error().hint.empty() ? "Fix the JSON syntax." : json.error().hint});
            continue;
        }
        auto doc = parse_worldmap(*json, rel);
        if (!doc.ok()) {
            errors.push_back(from_parse_error(rel, doc.error(), "Fix the world map (docs/BIG_WORLDS_WORLDMAP.md)."));
            continue;
        }
        check_picture(projectDir, rel, "/elevation", doc->elevation, "elevation picture", true,
                      "Paint it and save it there, or fix the path (worldmap.create makes a blank elevation picture).",
                      false, errors, warnings);
        check_picture(projectDir, rel, "/rainfall", doc->rainfall, "rainfall picture", true,
                      "Paint it and save it there, fix the path, or remove \"rainfall\" for a uniform moisture.", false,
                      errors, warnings);
        check_picture(projectDir, rel, "/sculpt", doc->sculpt, "sculpt picture", false,
                      "Nothing to fix if you have not sculpted yet: the World Map panel writes it on the first stroke.",
                      true, errors, warnings);
        check_picture(projectDir, rel, "/biomes", doc->biomes, "biomes document", false,
                      "Create it with biomes.create, fix the path, or remove \"biomes\" for the built-in default set.",
                      false, errors, warnings);
    }
}

}  // namespace fa::assets_detail
