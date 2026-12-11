#include "recent_projects.h"

#include <algorithm>
#include <chrono>
#include <filesystem>

#include "fa/core/fs.h"
#include "fa/core/json.h"

namespace fa::editor {

namespace stdfs = std::filesystem;

std::string normalize_project_path(const std::string& path) {
    if (path.empty()) return {};
    std::error_code ec;
    stdfs::path p = stdfs::absolute(fs::path_from_utf8(path), ec);
    if (ec) p = fs::path_from_utf8(path);
    p = p.lexically_normal();
    std::string s = fs::path_to_utf8(p);
    while (s.size() > 1 && s.back() == '/' && !(s.size() == 3 && s[1] == ':')) s.pop_back();
    return s;
}

namespace {

void push_unique(std::vector<std::string>& out, const std::string& raw) {
    const std::string n = normalize_project_path(raw);
    if (n.empty() || std::find(out.begin(), out.end(), n) != out.end()) return;
    out.push_back(n);
}

void write_list(const std::string& file, const std::vector<std::string>& list) {
    Json j = Json::array();
    for (const auto& r : list) j.push_back(r);
    std::error_code ec;
    stdfs::create_directories(fs::path_from_utf8(file).parent_path(), ec);
    (void)save_json_file(file, j);
}

void write_times(const std::string& recentFile, const std::map<std::string, std::int64_t>& times) {
    Json j = Json::object();
    for (const auto& [dir, t] : times) j[dir] = t;
    (void)save_json_file(recent_times_file(recentFile), j);
}

}  // namespace

std::string recent_times_file(const std::string& recentFile) {
    if (recentFile.empty()) return {};
    return fs::path_to_utf8(fs::path_from_utf8(recentFile).parent_path() / "editor_recent_times.json");
}

std::map<std::string, std::int64_t> read_recent_times(const std::string& recentFile) {
    std::map<std::string, std::int64_t> out;
    const std::string file = recent_times_file(recentFile);
    std::error_code ec;
    if (file.empty() || !stdfs::exists(fs::path_from_utf8(file), ec)) return out;
    auto j = load_json_file(file);
    if (!j || !j->is_object()) return out;
    for (auto it = j->begin(); it != j->end(); ++it) {
        if (!it.value().is_number_integer()) continue;
        const std::int64_t t = it.value().get<std::int64_t>();
        if (t > 0) out[normalize_project_path(it.key())] = t;
    }
    return out;
}

std::vector<std::string> read_recent_projects(const std::string& file) {
    std::vector<std::string> out;
    std::error_code ec;
    if (file.empty() || !stdfs::exists(fs::path_from_utf8(file), ec)) return out;
    auto j = load_json_file(file);
    if (!j || !j->is_array()) return out;
    for (const auto& v : *j)
        if (v.is_string()) push_unique(out, v.get<std::string>());
    if (out.size() > kRecentProjectsMax) out.resize(kRecentProjectsMax);
    return out;
}

std::vector<std::string> existing_recent_projects(const std::vector<std::string>& list) {
    std::vector<std::string> out;
    std::error_code ec;
    for (const auto& r : list)
        if (stdfs::exists(fs::path_from_utf8(r) / "factoria.json", ec)) out.push_back(r);
    return out;
}

std::vector<std::string> remember_recent_project(const std::string& file, const std::string& project,
                                                 std::int64_t now) {
    std::vector<std::string> out;
    push_unique(out, project);
    for (const auto& r : read_recent_projects(file)) push_unique(out, r);
    // Over the cap, missing folders go first (oldest first), so deleted worktrees never push out real projects.
    std::error_code ec;
    for (std::size_t i = out.size(); out.size() > kRecentProjectsMax && i-- > 1;)
        if (!stdfs::exists(fs::path_from_utf8(out[i]) / "factoria.json", ec))
            out.erase(out.begin() + std::ptrdiff_t(i));
    if (out.size() > kRecentProjectsMax) out.resize(kRecentProjectsMax);
    write_list(file, out);
    // When it was opened; the times of folders that are no longer in the list go.
    if (now < 0)
        now = std::chrono::duration_cast<std::chrono::seconds>(std::chrono::system_clock::now().time_since_epoch())
                  .count();
    std::map<std::string, std::int64_t> times = read_recent_times(file);
    times[normalize_project_path(project)] = now;
    for (auto it = times.begin(); it != times.end();)
        it = std::find(out.begin(), out.end(), it->first) == out.end() ? times.erase(it) : std::next(it);
    write_times(file, times);
    return out;
}

std::vector<std::string> forget_recent_project(const std::string& file, const std::string& project) {
    std::vector<std::string> list = read_recent_projects(file);
    const std::string n = normalize_project_path(project);
    std::erase(list, n);
    write_list(file, list);
    std::map<std::string, std::int64_t> times = read_recent_times(file);
    if (times.erase(n) > 0) write_times(file, times);
    return list;
}

}  // namespace fa::editor
