#include "util.h"

#include <algorithm>
#include <cctype>
#include <chrono>
#include <ctime>
#include <fstream>
#include <sstream>

#include "fa/core/fs.h"
#include "fa/tooling/bundle.h"

namespace fa::tooling_detail {

bool export_excluded(const std::vector<std::string>& globs, std::string_view rel) {
    for (const std::string& g : globs) {
        for (std::size_t end = rel.find('/');; end = rel.find('/', end + 1)) {
            if (glob_match(g, rel.substr(0, end))) return true;
            if (end == std::string_view::npos) break;
        }
    }
    return false;
}

bool dev_only_path(std::string_view rel) {
    const std::string lower = to_lower(std::string(rel));
    const std::string first = lower.substr(0, lower.find('/'));
    return first == "tools" || first == "tests" || lower == "scripts/autoplay.js";
}

std::string_view temp_write_target(std::string_view name) {
    constexpr std::string_view kMark = ".fa-tmp";
    const std::size_t at = name.rfind(kMark);
    if (at == std::string_view::npos || at == 0) return {};
    const std::string_view tail = name.substr(at + kMark.size());
    const std::size_t underscore = tail.find('_');
    if (underscore == std::string_view::npos) return {};
    const auto digits = [](std::string_view s) {
        return !s.empty() && std::all_of(s.begin(), s.end(), [](char c) { return c >= '0' && c <= '9'; });
    };
    if (!digits(tail.substr(0, underscore)) || !digits(tail.substr(underscore + 1))) return {};
    return name.substr(0, at);
}

std::string today_utc() {
    std::time_t t = std::chrono::system_clock::to_time_t(std::chrono::system_clock::now());
    std::tm tm{};
#if defined(_WIN32)
    gmtime_s(&tm, &t);
#else
    gmtime_r(&t, &tm);
#endif
    char buf[16];
    std::strftime(buf, sizeof buf, "%Y-%m-%d", &tm);
    return buf;
}

std::optional<std::string> read_file(const std::filesystem::path& p) {
    fa::fs::ReadStream in(fs::os_path(p), std::ios::binary);
    if (!in) return std::nullopt;
    std::ostringstream ss;
    ss << in.rdbuf();
    return ss.str();
}

std::optional<std::string> read_prefix(const std::filesystem::path& p, std::size_t limit) {
    fa::fs::ReadStream in(fs::os_path(p), std::ios::binary);
    if (!in) return std::nullopt;
    std::string out(limit, '\0');
    in.read(out.data(), std::streamsize(limit));
    out.resize(std::size_t(std::max<std::streamsize>(0, in.gcount())));
    return out;
}

bool write_file(const std::filesystem::path& p, std::string_view data, std::string* err) {
    // `p` is a host path (relative to the current directory, not to the project root): make it absolute for the VFS.
    // fs::write_bytes replaces the file atomically and creates the folders.
    std::error_code ec;
    const std::filesystem::path abs = std::filesystem::absolute(p, ec);
    auto r = fs::write_bytes(fs::path_to_utf8(ec ? p : abs), data.data(), data.size());
    if (!r.ok() && err) *err = r.error().to_string();
    return r.ok();
}

std::string expand_home(const std::string& path, const ExportEnvLookup& env) {
    if (path != "~" && path.rfind("~/", 0) != 0 && path.rfind("~\\", 0) != 0) return path;
    std::string home = env("HOME");
    if (home.empty()) home = env("USERPROFILE");
    return home.empty() ? path : home + path.substr(1);
}

std::string slugify(std::string_view s, char sep) {
    std::string out;
    bool pendingSep = false;
    for (char c : s) {
        unsigned char u = static_cast<unsigned char>(c);
        if (std::isalnum(u)) {
            if (pendingSep && !out.empty()) out += sep;
            pendingSep = false;
            out += static_cast<char>(std::tolower(u));
        } else {
            pendingSep = true;
        }
    }
    return out;
}

Json load_schema(std::string_view bundledPath) {
    auto text = bundled_read(bundledPath);
    if (!text) return Json();
    auto j = parse_json(*text, bundledPath);
    return j.ok() ? j.value() : Json();
}

std::string arg_string(const Json& args, const char* key, bool required, std::string def) {
    auto it = args.find(key);
    if (it == args.end() || it->is_null()) {
        if (required) throw CommandError("invalid_argument", std::string("missing required argument '") + key + "'");
        return def;
    }
    if (!it->is_string())
        throw CommandError("invalid_argument", std::string("argument '") + key + "' must be a string");
    return it->get<std::string>();
}

bool arg_bool(const Json& args, const char* key, bool def) {
    auto it = args.find(key);
    return (it != args.end() && it->is_boolean()) ? it->get<bool>() : def;
}

long arg_int(const Json& args, const char* key, long def) {
    auto it = args.find(key);
    return (it != args.end() && it->is_number()) ? it->get<long>() : def;
}

}  // namespace fa::tooling_detail
