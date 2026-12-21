// project.validate for level documents (`*.level.json`, docs/modeling/MODELING_LEVELS.md): every file that does not load is an error
// with its JSON pointer and the fix; a material slot that names a texture or material file that is not in the project is a warning. A
// LevelGeometry that names a document that is not there (or is not a *.level.json) is reported where the scene's asset fields are
// checked (validate.cpp, check_asset_value).
#include <algorithm>
#include <memory>

#include "assets_internal.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/scene/level_doc.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

std::vector<std::string> list_level_documents(const std::string& projectDir) {
    std::vector<std::string> out;
    std::error_code ec;
    const stdfs::path root = fs::path_from_utf8(projectDir);
    if (!stdfs::is_directory(root, ec)) return out;
    // The whole project, as the scene validator walks it: a document may live in any folder.
    for (stdfs::recursive_directory_iterator it(root, stdfs::directory_options::skip_permission_denied, ec), end;
         !ec && it != end; it.increment(ec)) {
        const bool topBuild = it.depth() == 0 && it->path().filename() == "build";
        if (it->is_directory(ec) && (topBuild || it->path().filename() == "node_modules" ||
                                     starts_with(fs::path_to_utf8(it->path().filename()), "."))) {
            it.disable_recursion_pending();
            continue;
        }
        if (!it->is_regular_file(ec)) continue;
        const std::string rel = fs::path_to_utf8(stdfs::relative(it->path(), root, ec));
        if (ends_with(to_lower(rel), ".level.json")) out.push_back(rel);
    }
    std::sort(out.begin(), out.end());
    return out;
}

// parse_level_doc words its errors "<file>: <pointer>: <what>" (the pointer is "/" for the whole document): split the pointer off.
void split_pointer(const std::string& rel, const std::string& message, std::string& pointer, std::string& text) {
    const std::string prefix = rel + ": ";
    text = starts_with(message, prefix) ? message.substr(prefix.size()) : message;
    pointer.clear();
    if (!text.empty() && text[0] == '/') {
        const std::size_t colon = text.find(": ");
        if (colon != std::string::npos) {
            pointer = text.substr(0, colon);
            text = text.substr(colon + 2);
            if (pointer == "/") pointer.clear();
        }
    }
}

// Reads and parses one document; reports what is wrong with it and gives the document (null when it does not load).
std::shared_ptr<const LevelDoc> load_one(const std::string& projectDir, const std::string& rel,
                                         std::vector<ValidationIssue>& errors) {
    auto text = tooling_detail::read_file(project_file(projectDir, rel));
    if (!text) {
        errors.push_back({rel, "", "The level document cannot be read.", "Check the file's permissions."});
        return nullptr;
    }
    auto json = parse_json(*text, rel);
    if (!json.ok()) {
        errors.push_back({rel, "", json.error().message,
                          json.error().hint.empty()
                              ? "Fix the JSON syntax; schemas/level.schema.json describes the format."
                              : json.error().hint});
        return nullptr;
    }
    auto doc = parse_level_doc(*json, rel);
    if (!doc.ok()) {
        std::string pointer, message;
        split_pointer(rel, doc.error().message, pointer, message);
        errors.push_back({rel, pointer, message,
                          doc.error().hint.empty()
                              ? "Fix the document (docs/modeling/MODELING_LEVELS.md) or look at it with level.info."
                              : doc.error().hint});
        return nullptr;
    }
    return std::make_shared<const LevelDoc>(std::move(*doc));
}

// A slot whose texture or material file is not in the project: the level still loads (the slot draws as a flat colour), so a warning.
void check_slot_files(const std::string& projectDir, const std::string& rel, const LevelDoc& doc,
                      std::vector<ValidationIssue>& warnings) {
    for (const LevelMaterial& m : doc.materials) {
        const std::pair<const char*, const std::string*> files[] = {{"texture", &m.texture}, {"material", &m.material}};
        for (const auto& [key, value] : files) {
            if (value->empty()) continue;
            std::error_code ec;
            if (stdfs::exists(project_file(projectDir, *value), ec)) continue;
            warnings.push_back(
                {rel, "/materials/" + m.name + "/" + key,
                 std::string("The slot '") + m.name + "' names the " + key + " '" + *value +
                     "', which is not in the project.",
                 "Import the file or fix the path (project-relative, forward slashes); until then the slot "
                 "draws as its flat colour."});
        }
    }
}

}  // namespace

void check_level_documents(const std::string& projectDir, std::vector<ValidationIssue>& errors,
                           std::vector<ValidationIssue>& warnings) {
    for (const std::string& rel : list_level_documents(projectDir)) {
        const std::shared_ptr<const LevelDoc> doc = load_one(projectDir, rel, errors);
        if (!doc) continue;
        check_slot_files(projectDir, rel, *doc, warnings);
    }
}

}  // namespace fa::assets_detail
