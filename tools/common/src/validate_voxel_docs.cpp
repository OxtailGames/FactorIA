// project.validate for voxel documents (`*.voxel.json`, docs/modeling/MODELING_VOXELS.md): every file that does not load is an error
// with its JSON pointer and the fix. A VoxelVolume that names a document that is not there (or is not a *.voxel.json) is reported where
// the scene's asset fields are checked (validate.cpp, check_asset_value).
#include <algorithm>
#include <memory>

#include "assets_internal.h"
#include "fa/core/strings.h"
#include "fa/scene/voxel_doc.h"
#include "util.h"

namespace fa::assets_detail {

namespace {

std::vector<std::string> list_voxel_documents(const std::string& projectDir) {
    std::vector<std::string> out;
    std::error_code ec;
    const stdfs::path root = stdfs::path(projectDir);
    if (!stdfs::is_directory(root, ec)) return out;
    // The whole project, as the scene validator walks it: a document may live in any folder.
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
        if (ends_with(to_lower(rel), ".voxel.json")) out.push_back(rel);
    }
    std::sort(out.begin(), out.end());
    return out;
}

// parse_voxel_doc words its errors "<file>: <pointer>: <what>" (the pointer is "/" for the whole document): split the pointer off.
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
std::shared_ptr<const VoxelDoc> load_one(const std::string& projectDir, const std::string& rel,
                                         std::vector<ValidationIssue>& errors) {
    auto text = tooling_detail::read_file(project_file(projectDir, rel));
    if (!text) {
        errors.push_back({rel, "", "The voxel document cannot be read.", "Check the file's permissions."});
        return nullptr;
    }
    auto json = parse_json(*text, rel);
    if (!json.ok()) {
        errors.push_back({rel, "", json.error().message,
                          json.error().hint.empty()
                              ? "Fix the JSON syntax; schemas/voxel.schema.json describes the format."
                              : json.error().hint});
        return nullptr;
    }
    auto doc = parse_voxel_doc(*json, rel);
    if (!doc.ok()) {
        std::string pointer, message;
        split_pointer(rel, doc.error().message, pointer, message);
        errors.push_back({rel, pointer, message,
                          doc.error().hint.empty()
                              ? "Fix the document (docs/modeling/MODELING_VOXELS.md, schemas/voxel.schema.json) or run "
                                "voxel.check on it."
                              : doc.error().hint});
        return nullptr;
    }
    return std::make_shared<const VoxelDoc>(std::move(*doc));
}

}  // namespace

void check_voxel_documents(const std::string& projectDir, std::vector<ValidationIssue>& errors,
                           std::vector<ValidationIssue>& warnings) {
    (void)warnings;  // the checks that need a loaded document (a bake that is out of date) add their warnings in the loop below
    for (const std::string& rel : list_voxel_documents(projectDir)) {
        const std::shared_ptr<const VoxelDoc> doc = load_one(projectDir, rel, errors);
        if (!doc) continue;
        // Checks of a document that loaded go here, one call each, with `rel` and `doc`.
    }
}

}  // namespace fa::assets_detail
