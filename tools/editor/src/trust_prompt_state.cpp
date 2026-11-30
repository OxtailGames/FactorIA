#include "trust_prompt_state.h"

#include <filesystem>

#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/json.h"
#include "fa/tooling/project_trust.h"

namespace fa::editor {

namespace stdfs = std::filesystem;

std::string trust_prompt_folder_for(const std::string& recordFile, const std::string& projectDir) {
    if (recordFile.empty()) return {};
    const stdfs::path parent = fs::path_from_utf8(recordFile).parent_path();
    if (!parent.is_absolute()) return {};  // never relative to the working directory, which may be inside a project
    if (!projectDir.empty()) {
        // Both as trust keys (links resolved, case folded where the file system ignores case).
        const std::string project = project_trust_key(fs::path_from_utf8(projectDir));
        const std::string here = project_trust_key(parent);
        if (!project.empty() &&
            (here == project || (here.size() > project.size() && here.compare(0, project.size(), project) == 0 &&
                                 here[project.size()] == '/')))
            return {};
    }
    return fs::path_to_utf8(parent / "editor-trust-asked");
}

std::string trust_prompt_marker_file(const std::string& folder, const std::string& projectKey) {
    if (folder.empty() || projectKey.empty()) return {};
    return fs::path_to_utf8(fs::path_from_utf8(folder) /
                            fs::path_from_utf8(sha256_hex(projectKey).substr(0, 32) + ".json"));
}

bool trust_prompt_dismissed(const std::string& folder, const std::string& projectKey, const std::string& projectId) {
    const std::string file = trust_prompt_marker_file(folder, projectKey);
    if (file.empty()) return false;
    std::error_code ec;
    if (!stdfs::exists(fs::path_from_utf8(file), ec)) return false;
    auto j = load_json_file(file);
    if (!j || !j->is_object()) return false;
    auto it = j->find("project");
    if (it == j->end() || !it->is_string() || it->get<std::string>() != projectKey)
        return false;  // a hash clash answers no
    // Another project downloaded later to the same folder does not inherit the answer: its id is another one. A marker
    // with no id (written before there was one, or for a project without) answers for a project without an id only.
    auto id = j->find("id");
    const std::string kept = id != j->end() && id->is_string() ? id->get<std::string>() : std::string();
    return kept == projectId;
}

Result<void> trust_prompt_set_dismissed(const std::string& folder, const std::string& projectKey,
                                        const std::string& projectId, bool dismissed) {
    const std::string file = trust_prompt_marker_file(folder, projectKey);
    if (file.empty())
        return Error{"The editor has no folder of its own to remember this answer in.",
                     "Check that the user settings folder can be found (HOME, or APPDATA on Windows) and that "
                     "FACTORIA_AI_CONFIG, when set, is an absolute path to a file in a folder you can write to, "
                     "outside the open project."};
    const stdfs::path path = fs::path_from_utf8(file);
    std::error_code ec;
    if (!dismissed) {
        stdfs::remove(path, ec);
        if (ec)
            return Error{"Could not remove " + file + ": " + ec.message(),
                         "Check the permissions of that file and its folder, and that no other program has it open."};
        return {};
    }
    stdfs::create_directories(path.parent_path(), ec);
    if (ec)
        return Error{"Could not create " + fs::path_to_utf8(path.parent_path()) + ": " + ec.message(),
                     "Check that the folder's parent exists and that you may write there (its permissions, the path)."};
    return save_json_file(file, Json::object({{"project", projectKey}, {"id", projectId}, {"answer", "not now"}}));
}

}  // namespace fa::editor
