#include "trust_prompt_state.h"

#include <filesystem>

#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/json.h"

namespace fa::editor {

namespace stdfs = std::filesystem;

std::string trust_prompt_marker_file(const std::string& folder, const std::string& projectKey) {
    if (folder.empty() || projectKey.empty()) return {};
    return fs::path_to_utf8(fs::path_from_utf8(folder) /
                            fs::path_from_utf8(sha256_hex(projectKey).substr(0, 32) + ".json"));
}

bool trust_prompt_dismissed(const std::string& folder, const std::string& projectKey) {
    const std::string file = trust_prompt_marker_file(folder, projectKey);
    if (file.empty()) return false;
    std::error_code ec;
    if (!stdfs::exists(fs::path_from_utf8(file), ec)) return false;
    auto j = load_json_file(file);
    if (!j || !j->is_object()) return false;
    auto it = j->find("project");
    return it != j->end() && it->is_string() && it->get<std::string>() == projectKey;  // a hash clash answers no
}

Result<void> trust_prompt_set_dismissed(const std::string& folder, const std::string& projectKey, bool dismissed) {
    const std::string file = trust_prompt_marker_file(folder, projectKey);
    if (file.empty()) return Error{"The editor has no folder of its own to remember this answer in."};
    const stdfs::path path = fs::path_from_utf8(file);
    std::error_code ec;
    if (!dismissed) {
        stdfs::remove(path, ec);
        if (ec) return Error{"Could not remove " + file + ": " + ec.message()};
        return {};
    }
    stdfs::create_directories(path.parent_path(), ec);
    if (ec) return Error{"Could not create " + fs::path_to_utf8(path.parent_path()) + ": " + ec.message()};
    return save_json_file(file, Json::object({{"project", projectKey}, {"answer", "not now"}}));
}

}  // namespace fa::editor
