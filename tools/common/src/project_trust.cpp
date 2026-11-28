// Project trust (fa/tooling/project_trust.h).
#include "fa/tooling/project_trust.h"

#include <algorithm>
#include <cctype>
#include <cstdlib>
#include <map>
#include <optional>
#include <set>

#include "fa/core/date.h"
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/log.h"
#include "fa/core/private_file.h"
#include "fa/core/strings.h"
#include "fa/runtime/plugins.h"
#include "fa/runtime/project.h"
#include "fa/tooling/feedback_share.h"
#include "fa/tooling/user_config.h"
#include "js_scan.h"
#include "util.h"

namespace fa {

namespace stdfs = std::filesystem;

namespace {

// Work counts, not time: a project with more files than this cannot be hashed in a bounded time, so it is never trusted by
// version (trust it by folder, or name it in FACTORIA_TRUSTED_PROJECTS). Far above any real project.
constexpr std::size_t kMaxScriptFiles = 20000;
constexpr std::size_t kMaxPluginFiles = 4000;
constexpr std::uintmax_t kMaxScanBytes = 1u << 20;  // a script over 1 MiB is generated code: its capabilities read as unknown
constexpr const char* kRecordFile = "project-trust.json";
constexpr const char* kLockFile = "project-trust.lock";
constexpr const char* kEnvTrusted = "FACTORIA_TRUSTED_PROJECTS";
constexpr const char* kEnvFile = "FACTORIA_PROJECT_TRUST_FILE";

std::string g_testFile;  // set_project_trust_file_for_test

[[maybe_unused]] std::string lower_ascii(std::string s) {
    for (char& c : s) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
    return s;
}

std::string env_value(const char* name) {
    const char* v = std::getenv(name);
    return v ? v : "";
}

std::string to_key(const stdfs::path& dir) {
    std::error_code ec;
    stdfs::path abs = stdfs::absolute(dir, ec);
    if (ec) abs = dir;
    stdfs::path canon = stdfs::weakly_canonical(abs, ec);
    if (ec) canon = abs.lexically_normal();
    std::string key = fs::path_to_utf8(canon);
    std::replace(key.begin(), key.end(), '\\', '/');
    while (key.size() > 1 && key.back() == '/') key.pop_back();
#if defined(_WIN32) || defined(__APPLE__)
    // These file systems compare names without regard to case: C:/Games/Pong and c:/games/pong are one project.
    key = lower_ascii(std::move(key));
#endif
    return key;
}

// --- the record --------------------------------------------------------------------------------------------------

struct Entry {
    TrustMode mode = TrustMode::Version;
    std::string when;
    std::map<std::string, std::string> hashes;
};

struct Record {
    Json projects = Json::object();
    std::string problem;  // the file exists but cannot be used (teaching text)
};

Record read_record(const std::string& file) {
    Record r;
    std::error_code ec;
    const stdfs::path p = fs::path_from_utf8(file);
    if (file.empty() || !stdfs::exists(p, ec)) return r;
    auto text = tooling_detail::read_file(p);
    if (!text) {
        r.problem = file + " cannot be read, so every project counts as not trusted until it can. Check that your account "
                           "may read it, or delete it and trust your projects again (`factoria trust`).";
        return r;
    }
    Json parsed = parse_json_lenient(*text);
    if (!parsed.is_object() || parsed.value("version", 0) != 1 || !parsed.contains("projects") ||
        !parsed["projects"].is_object()) {
        r.problem = file + " is not a project trust record (damaged, or written by something else), so every project counts "
                           "as not trusted. Trusting a project again rewrites it; or delete the file.";
        return r;
    }
    r.projects = std::move(parsed["projects"]);
    return r;
}

std::optional<Entry> entry_of(const Record& rec, const std::string& key) {
    auto it = rec.projects.find(key);
    if (it == rec.projects.end() || !it->is_object()) return std::nullopt;
    Entry e;
    const std::string mode = it->value("mode", std::string());
    if (mode == "folder")
        e.mode = TrustMode::Folder;
    else if (mode == "version")
        e.mode = TrustMode::Version;
    else
        return std::nullopt;  // a mode this version does not know: not trusted
    e.when = it->value("when", std::string());
    if (auto h = it->find("hashes"); h != it->end() && h->is_object())
        for (auto kv = h->begin(); kv != h->end(); ++kv)
            if (kv.value().is_string()) e.hashes[kv.key()] = kv.value().get<std::string>();
    return e;
}

Result<void> write_record(const std::string& file, const Json& projects) {
    Json root = Json::object();
    root["version"] = 1;
    root["projects"] = projects;
    return fs::write_private(file, dump_json(root));
}

// --- what is gated -----------------------------------------------------------------------------------------------

struct Pending {
    TrustItem item;
    stdfs::path file;       // what is hashed: a file, or for a plugin the folder of its build
    bool tree = false;      // `file` is a folder
    bool script = false;    // a tool or a test: its source is scanned
    std::string recordKey;  // its key in "hashes"
};

std::string record_key(const TrustItem& it) {
    switch (it.kind) {
        case TrustItemKind::PluginsSection: return "plugins";
        case TrustItemKind::Plugin: return "plugin:" + it.name;
        case TrustItemKind::Tool: return "tool:" + it.path;
        case TrustItemKind::Test: return "test:" + it.path;
    }
    return it.path;
}

// The JSON with every object's keys sorted: the same hash whatever order the file writes them in.
Json sorted_json(const Json& j) {
    if (j.is_object()) {
        std::vector<std::string> keys;
        for (auto it = j.begin(); it != j.end(); ++it) keys.push_back(it.key());
        std::sort(keys.begin(), keys.end());
        Json out = Json::object();
        for (const std::string& k : keys) out[k] = sorted_json(j.at(k));
        return out;
    }
    if (j.is_array()) {
        Json out = Json::array();
        for (const Json& e : j) out.push_back(sorted_json(e));
        return out;
    }
    return j;
}

bool is_outside(const std::string& written) {
    if (written.empty()) return false;
    if (written.find("${") != std::string::npos) return true;
    const stdfs::path p = fs::path_from_utf8(written);
    if (p.is_absolute() || p.has_root_name() || p.has_root_directory()) return true;
    const stdfs::path norm = p.lexically_normal();
    return !norm.empty() && *norm.begin() == "..";
}

// The script files under `folder` (relative names, sorted) whose name ends in `suffix`. `over` says there were too many.
std::vector<std::string> script_files(const stdfs::path& root, const char* folder, std::string_view suffix, bool& over) {
    std::vector<std::string> out;
    std::error_code ec;
    const stdfs::path base = root / folder;
    if (!stdfs::is_directory(base, ec)) return out;
    for (stdfs::recursive_directory_iterator it(base, stdfs::directory_options::skip_permission_denied, ec), end;
         !ec && it != end; it.increment(ec)) {
        std::error_code e2;
        if (!it->is_regular_file(e2)) continue;
        std::string name = fs::path_to_utf8(it->path().lexically_relative(root));
        if (name.size() < suffix.size() || name.compare(name.size() - suffix.size(), suffix.size(), suffix) != 0) continue;
        if (out.size() >= kMaxScriptFiles) {
            over = true;
            break;
        }
        out.push_back(std::move(name));
    }
    std::sort(out.begin(), out.end());
    return out;
}

// The digest of a folder: every regular file under it, by relative name and SHA-256. false (and `problem`) when it cannot be read
// completely.
bool hash_tree(const stdfs::path& dir, std::string& out, std::string& problem) {
    std::vector<std::pair<std::string, stdfs::path>> files;
    std::error_code ec;
    for (stdfs::recursive_directory_iterator it(dir, stdfs::directory_options::skip_permission_denied, ec), end;
         !ec && it != end; it.increment(ec)) {
        std::error_code e2;
        if (!it->is_regular_file(e2)) continue;
        if (files.size() >= kMaxPluginFiles) {
            problem = fs::path_to_utf8(dir) + " holds more than " + std::to_string(kMaxPluginFiles) +
                      " files, too many to check one by one. Keep a plugin's build folder to the library and what it needs.";
            return false;
        }
        files.emplace_back(fs::path_to_utf8(it->path().lexically_relative(dir)), it->path());
    }
    if (ec) {
        problem = "Cannot list " + fs::path_to_utf8(dir) + ": " + ec.message();
        return false;
    }
    std::sort(files.begin(), files.end());
    std::string all;
    for (const auto& [rel, path] : files) {
        auto h = sha256_file_hex(path);
        if (!h) {
            problem = h.error().message;
            return false;
        }
        all += rel + "\n" + *h + "\n";
    }
    out = sha256_hex(all);
    return true;
}

// Fills `sha256` (and the capability scan unless `quick`). false when the content could not be read completely: the project
// can then never be trusted by version (a problem says why).
bool hash_pending(Pending& p, bool quick, std::vector<std::string>& problems) {
    std::error_code ec;
    if (p.tree) {
        if (!stdfs::is_directory(p.file, ec)) return true;  // not built for this computer: nothing to hash
        std::string problem;
        if (!hash_tree(p.file, p.item.sha256, problem)) {
            problems.push_back(problem);
            return false;
        }
        return true;
    }
    if (!stdfs::is_regular_file(p.file, ec)) return true;
    auto h = sha256_file_hex(p.file);
    if (!h) {
        problems.push_back(h.error().message);
        return false;
    }
    p.item.sha256 = *h;
    if (p.script && !quick) {
        std::string source;
        const auto size = stdfs::file_size(p.file, ec);
        if (!ec && size <= kMaxScanBytes)
            if (auto text = tooling_detail::read_file(p.file)) source = std::move(*text);
        DeclaredCapabilities d = (ec || size > kMaxScanBytes)
                                     ? DeclaredCapabilities{{"unknown"}, "unknown", true}
                                     : scan_declared_capabilities(source, p.item.kind == TrustItemKind::Tool);
        p.item.declaredCapabilities = std::move(d.names);
        p.item.capabilitiesSource = std::move(d.source);
        p.item.wide = d.wide;
    }
    return true;
}

std::string section_hash(const Json& raw) {
    auto it = raw.find("plugins");
    if (it == raw.end() || it->is_null() || (it->is_object() && it->empty())) return {};
    return sha256_hex(sorted_json(*it).dump());
}

// What is gated in `dir`, with the hashes not yet taken. `blocked`: something could not be listed completely.
std::vector<Pending> collect(const stdfs::path& dir, const std::string& platformIn, std::vector<std::string>& problems,
                             bool& blocked) {
    std::vector<Pending> out;
    const std::string platform = platformIn.empty() ? std::string(runtime_platform()) : platformIn;
    const std::string native = dir.string();  // the engine's own APIs take the native narrow string
    auto settings = load_project(native);
    if (!settings) {
        if (stdfs::exists(dir / kProjectFileName))
            problems.push_back("Cannot read the plugins of " + std::string(kProjectFileName) + ": " +
                               settings.error().to_string());
    } else {
        const Json& raw = settings->raw;
        if (!section_hash(raw).empty()) {
            Pending p;
            p.item.kind = TrustItemKind::PluginsSection;
            p.item.name = "plugins";
            p.item.path = kProjectFileName;
            p.item.wide = true;
            p.item.sha256 = section_hash(raw);
            p.recordKey = "plugins";
            out.push_back(std::move(p));
        }
        for (const PluginSettings& ps : settings->plugins) {
            const auto platforms = settings->plugin_platforms(ps);
            if (std::find(platforms.begin(), platforms.end(), platform) == platforms.end()) continue;
            Pending p;
            p.item.kind = TrustItemKind::Plugin;
            p.item.name = ps.name;
            p.item.outsideProject = is_outside(ps.path);
            p.item.wide = true;
            p.tree = true;
            const bool desktop = platform == "windows" || platform == "macos" || platform == "linux";
            // The folder install_plugins would load from: plugin_build, which also says whether the build is complete.
            auto folder = plugin_folder(native, ps);
            const std::string library = plugin_library(ps.name, platform);
            if (!folder) {
                p.item.path = ps.path + "/" + library;  // ${VAR} not set on this computer: nothing loads, nothing to hash
            } else {
                p.item.path = *folder + "/" + library;
                if (auto build = plugin_build(native, ps, platform); build && desktop)
                    p.file = fs::path_from_utf8(*build);
            }
            p.recordKey = "plugin:" + ps.name;
            out.push_back(std::move(p));
        }
    }
    bool over = false;
    for (const std::string& rel : script_files(dir, "tools", ".js", over)) {
        Pending p;
        p.item.kind = TrustItemKind::Tool;
        p.item.name = rel;
        p.item.path = rel;
        p.file = dir / fs::path_from_utf8(rel);
        p.script = true;
        p.recordKey = "tool:" + rel;
        out.push_back(std::move(p));
    }
    for (const std::string& rel : script_files(dir, "tests", ".test.js", over)) {
        Pending p;
        p.item.kind = TrustItemKind::Test;
        p.item.name = rel;
        p.item.path = rel;
        p.file = dir / fs::path_from_utf8(rel);
        p.script = true;
        p.recordKey = "test:" + rel;
        out.push_back(std::move(p));
    }
    if (over) {
        blocked = true;
        problems.push_back("This project has more than " + std::to_string(kMaxScriptFiles) +
                           " script files under tools/ or tests/, too many to check one by one. Trust it by folder, or name "
                           "it in FACTORIA_TRUSTED_PROJECTS.");
    }
    return out;
}

bool trusted_by_environment(const std::string& key) {
    const std::string list = env_value(kEnvTrusted);
    if (list.empty()) return false;
#ifdef _WIN32
    const char sep = ';';
#else
    const char sep = ':';
#endif
    for (const std::string& part : split(list, sep)) {
        const std::string t(trim(part));
        if (!t.empty() && to_key(fs::path_from_utf8(t)) == key) return true;
    }
    return false;
}

std::string how_to_trust(const stdfs::path& dir, const std::string& key) {
    const std::string shown = fs::path_to_utf8(dir);
    return "Read what it would run, then trust it: `factoria trust \"" + shown +
           "\"` (a person at a terminal; `--folder` for your own project), or open it in the editor and choose \"Trust this "
           "version\". On a CI machine, whose checkouts are fresh, the owner of the machine names the folder in the "
           "environment variable " +
           std::string(kEnvTrusted) + " in the workflow file (a list separated by '" +
#ifdef _WIN32
           ";"
#else
           ":"
#endif
           "'), for example " + std::string(kEnvTrusted) + "=" + key + ".";
}

std::string item_label(const TrustItem& it) {
    switch (it.kind) {
        case TrustItemKind::PluginsSection: return "the plugins section of factoria.json";
        case TrustItemKind::Plugin: return "plugin '" + it.name + "' (its library " + it.path + ")";
        case TrustItemKind::Tool: return "tool " + it.path;
        case TrustItemKind::Test: return "test " + it.path;
    }
    return it.path;
}

ProjectTrustStatus build_status(const stdfs::path& dir, const std::string& platform, bool quick) {
    ProjectTrustStatus st;
    st.projectKey = to_key(dir);
    st.howToTrust = how_to_trust(dir, st.projectKey);

    std::vector<std::string> problems;
    const bool env = trusted_by_environment(st.projectKey);
    Record rec = read_record(project_trust_file());
    if (!rec.problem.empty()) problems.push_back(rec.problem);
    const std::optional<Entry> entry = entry_of(rec, st.projectKey);
    if (entry) {
        st.recorded = true;
        st.mode = entry->mode;
        st.when = entry->when;
    }
    const bool folderTrust = env || (entry && entry->mode == TrustMode::Folder);
    if (env) st.mode = TrustMode::Folder;
    if (quick && folderTrust) {
        st.trusted = true;
        st.source = env ? "environment" : "record";
        return st;
    }

    bool blocked = false;
    std::vector<Pending> pending = collect(dir, platform, problems, blocked);
    std::size_t mismatches = 0;
    for (Pending& p : pending) {
        if (!hash_pending(p, quick, problems)) blocked = true;
        TrustItem& it = p.item;
        // Against what was accepted.
        const std::string key = record_key(it);
        std::optional<std::string> was;
        if (entry)
            if (auto h = entry->hashes.find(key); h != entry->hashes.end()) was = h->second;
        if (folderTrust) {
            it.status = TrustItemStatus::Unchanged;
        } else if (!was) {
            it.status = it.sha256.empty() ? TrustItemStatus::Missing : TrustItemStatus::New;
        } else if (it.sha256.empty()) {
            it.status = was->empty() ? TrustItemStatus::Unchanged : TrustItemStatus::Missing;
        } else {
            it.status = *was == it.sha256 ? TrustItemStatus::Unchanged : TrustItemStatus::Changed;
        }
        if (it.status == TrustItemStatus::New || it.status == TrustItemStatus::Changed) ++mismatches;
        if (quick && mismatches > 0 && !folderTrust) break;
    }
    // A record kept something that is no longer there: listed, never a reason to distrust.
    if (!quick && entry && !folderTrust) {
        std::set<std::string> now;
        for (const Pending& p : pending) now.insert(record_key(p.item));
        for (const auto& [key, hash] : entry->hashes) {
            if (now.count(key) || hash.empty()) continue;
            st.changes.push_back(key.substr(0, key.find(':')) == "plugins"
                                     ? "the plugins section of factoria.json is gone"
                                     : (key.rfind("plugin:", 0) == 0 ? "plugin '" + key.substr(7) + "' is gone"
                                                                      : key.substr(0, key.find(':')) + " " +
                                                                            key.substr(key.find(':') + 1) + " was removed"));
        }
    }

    // The verdict.
    if (folderTrust) {
        st.trusted = true;
        st.source = env ? "environment" : "record";
    } else if (pending.empty() && !blocked) {
        st.trusted = true;
        st.source = "nothing to gate";
    } else if (blocked) {
        st.trusted = false;
        st.source = entry ? "record" : "none";
    } else if (entry) {
        st.trusted = mismatches == 0;
        st.source = "record";
    } else {
        st.trusted = false;
        st.source = "none";
    }

    if (!quick) {
        std::sort(pending.begin(), pending.end(), [](const Pending& a, const Pending& b) {
            auto rank = [](TrustItemKind k) { return k == TrustItemKind::PluginsSection ? 0 : k == TrustItemKind::Plugin ? 1 : k == TrustItemKind::Tool ? 2 : 3; };
            if (rank(a.item.kind) != rank(b.item.kind)) return rank(a.item.kind) < rank(b.item.kind);
            return a.item.path < b.item.path;
        });
        if (!st.trusted && !entry && !pending.empty())
            st.changes.insert(st.changes.begin(), "You have not trusted this project on this computer.");
        for (const Pending& p : pending) {
            const TrustItem& it = p.item;
            if (!entry) break;  // one line says it all
            if (it.status == TrustItemStatus::New)
                st.changes.push_back("new: " + item_label(it));
            else if (it.status == TrustItemStatus::Changed)
                st.changes.push_back("changed since you trusted it" + (st.when.empty() ? "" : " (" + st.when + ")") + ": " +
                                     item_label(it));
        }
        for (const Pending& p : pending) {
            if (p.item.wide && (p.item.status == TrustItemStatus::New || p.item.status == TrustItemStatus::Changed))
                st.needsDecision = !st.trusted;
        }
    }
    for (Pending& p : pending) st.items.push_back(std::move(p.item));
    st.problems = std::move(problems);
    return st;
}

// The hashes a grant records: every item that exists.
Json hashes_of(const ProjectTrustStatus& st) {
    Json h = Json::object();
    for (const TrustItem& it : st.items)
        if (!it.sha256.empty()) h[record_key(it)] = it.sha256;
    return h;
}

}  // namespace

const char* trust_mode_name(TrustMode m) { return m == TrustMode::Folder ? "folder" : "version"; }
const char* trust_kind_name(TrustItemKind k) {
    switch (k) {
        case TrustItemKind::Plugin: return "plugin";
        case TrustItemKind::Tool: return "tool";
        case TrustItemKind::Test: return "test";
        case TrustItemKind::PluginsSection: return "pluginsSection";
    }
    return "tool";
}
const char* trust_status_name(TrustItemStatus s) {
    switch (s) {
        case TrustItemStatus::Unchanged: return "unchanged";
        case TrustItemStatus::New: return "new";
        case TrustItemStatus::Changed: return "changed";
        case TrustItemStatus::Missing: return "missing";
    }
    return "new";
}

Json ProjectTrustStatus::to_json() const {
    Json items = Json::array();
    for (const TrustItem& it : this->items) {
        Json caps = Json::array();
        for (const std::string& c : it.declaredCapabilities) caps.push_back(c);
        items.push_back(Json::object({{"kind", trust_kind_name(it.kind)},
                                      {"name", it.name},
                                      {"path", it.path},
                                      {"outsideProject", it.outsideProject},
                                      {"sha256", it.sha256},
                                      {"declaredCapabilities", caps},
                                      {"capabilitiesSource", it.capabilitiesSource},
                                      {"wide", it.wide},
                                      {"status", trust_status_name(it.status)}}));
    }
    Json out = Json::object({{"trusted", trusted},
                             {"mode", trust_mode_name(mode)},
                             {"recorded", recorded},
                             {"source", source},
                             {"when", when},
                             {"projectKey", projectKey},
                             {"needsDecision", needsDecision},
                             {"items", items},
                             {"changes", Json(changes)},
                             {"howToTrust", howToTrust},
                             {"problems", Json(problems)}});
    return out;
}

std::string project_trust_key(const stdfs::path& projectDir) { return to_key(projectDir); }

std::string project_trust_file() {
    if (!g_testFile.empty()) return g_testFile;
    if (const std::string e = env_value(kEnvFile); !e.empty()) return e;
    return fs::path_to_utf8(fs::path_from_utf8(user_config_dir()) / kRecordFile);
}

void set_project_trust_file_for_test(const std::string& path) { g_testFile = path; }

ProjectTrustStatus project_trust_status(const stdfs::path& projectDir, const std::string& platform) {
    return build_status(projectDir, platform, false);
}

bool project_trusted(const stdfs::path& projectDir, const std::string& platform) {
    return build_status(projectDir, platform, true).trusted;
}

Result<void> grant_project_trust(const stdfs::path& projectDir, TrustMode mode, const ProjectTrustStatus* reviewed) {
    std::error_code ec;
    if (!stdfs::is_directory(projectDir, ec))
        return make_error("Cannot trust '" + fs::path_to_utf8(projectDir) + "': it is not a folder",
                          "Pass the project folder, the one that holds factoria.json.");
    const std::string file = project_trust_file();
    if (file.empty())
        return make_error("Cannot keep the trust: no place for it",
                          "Set FACTORIA_AI_CONFIG or HOME so FactorIA knows where your user settings live.");
    ProjectTrustStatus now = build_status(projectDir, {}, false);
    if (mode == TrustMode::Version) {
        if (!now.problems.empty() && !now.items.empty()) {
            // A file that could not be read completely cannot be accepted by hash.
            bool unreadable = false;
            for (const std::string& p : now.problems)
                if (p.find("too many") != std::string::npos || p.find("Cannot ") == 0) unreadable = true;
            if (unreadable)
                return make_error("This project cannot be trusted by version: " + now.problems.front(),
                                  "Trust it by folder (`factoria trust --folder`) if it is your own project.");
        }
        if (reviewed) {
            std::map<std::string, std::string> a, b;
            for (const TrustItem& it : reviewed->items) a[record_key(it)] = it.sha256;
            for (const TrustItem& it : now.items) b[record_key(it)] = it.sha256;
            if (a != b)
                return make_error("The project changed on disk since you looked at it, so nothing was trusted",
                                  "Look at what it would run again, then trust it.");
        }
    }
    const stdfs::path folder = fs::path_from_utf8(file).parent_path();
    ShareWaitCap cap(1.0);
    ShareLock lock(share_env(), folder.empty() ? stdfs::path(".") : folder, -1, kLockFile);
    if (!lock.held())
        return make_error("Cannot keep the trust: " + lock.error(),
                          "Try again in a few seconds. A lock left by a program that crashed expires after about 10 s.");
    Record rec = read_record(file);  // a damaged record is replaced
    Json entry = Json::object();
    entry["mode"] = trust_mode_name(mode);
    entry["when"] = iso_utc_ms(unix_time_ms_now());
    if (mode == TrustMode::Version) entry["hashes"] = hashes_of(now);
    rec.projects[now.projectKey] = std::move(entry);
    return write_record(file, rec.projects);
}

Result<void> forget_project_trust(const stdfs::path& projectDir) {
    const std::string file = project_trust_file();
    std::error_code ec;
    if (file.empty() || !stdfs::exists(fs::path_from_utf8(file), ec)) return {};
    const stdfs::path folder = fs::path_from_utf8(file).parent_path();
    ShareWaitCap cap(1.0);
    ShareLock lock(share_env(), folder.empty() ? stdfs::path(".") : folder, -1, kLockFile);
    if (!lock.held())
        return make_error("Cannot change the trust: " + lock.error(),
                          "Try again in a few seconds. A lock left by a program that crashed expires after about 10 s.");
    Record rec = read_record(file);
    if (!rec.projects.is_object() || rec.projects.erase(to_key(projectDir)) == 0) return {};
    return write_record(file, rec.projects);
}

void trust_created_project(const stdfs::path& projectDir) {
    if (auto r = grant_project_trust(projectDir, TrustMode::Folder); !r)
        FA_WARN("trust", "the new project {} is not trusted yet: {}", fs::path_to_utf8(projectDir), r.error().to_string());
}

// --- the static scan -----------------------------------------------------------------------------------------------

namespace {

bool ident_before(const std::string& s, std::size_t pos) {
    return pos > 0 && (tooling_detail::js_ident_char(s[pos - 1]) || s[pos - 1] == '$');
}

std::size_t skip_blanks(const std::string& s, std::size_t i) {
    while (i < s.size() && std::isspace(static_cast<unsigned char>(s[i]))) ++i;
    return i;
}

// A list of string literals starting at s[i] == '[' ; false when anything else is in it.
bool read_string_list(const std::string& s, std::size_t i, std::vector<std::string>& out) {
    if (i >= s.size() || s[i] != '[') return false;
    ++i;
    for (;;) {
        i = skip_blanks(s, i);
        if (i >= s.size()) return false;
        if (s[i] == ']') return true;
        if (s[i] != '"' && s[i] != '\'') return false;
        const char q = s[i];
        const std::size_t end = s.find(q, i + 1);
        if (end == std::string::npos) return false;
        const std::string name = s.substr(i + 1, end - i - 1);
        if (name.find('\\') != std::string::npos || name.find('\n') != std::string::npos) return false;
        out.push_back(name);
        i = skip_blanks(s, end + 1);
        if (i < s.size() && s[i] == ',') ++i;
        else if (i < s.size() && s[i] == ']') return true;
        else return false;
    }
}

bool narrow_name(const std::string& n) { return n == "read" || n == "state"; }

}  // namespace

DeclaredCapabilities scan_declared_capabilities(const std::string& source, bool isTool) {
    DeclaredCapabilities out;
    const tooling_detail::Masked m = tooling_detail::mask_source(source);
    const std::string key = "capabilities";
    bool unknown = false, found = false;
    std::vector<std::string> names;
    auto add = [&](const std::string& n) {
        if (std::find(names.begin(), names.end(), n) == names.end()) names.push_back(n);
    };
    for (std::size_t pos = m.code.find(key); pos != std::string::npos; pos = m.code.find(key, pos + key.size())) {
        const std::size_t after = pos + key.size();
        if (ident_before(m.code, pos)) continue;
        const bool bareKey = m.bare.compare(pos, key.size(), key) == 0;  // code, not inside a string
        const bool quotedKey = pos > 0 && after < m.code.size() && (m.code[pos - 1] == '"' || m.code[pos - 1] == '\'') &&
                               m.code[after] == m.code[pos - 1] && m.bare[pos - 1] == m.code[pos - 1];
        if (!bareKey && !quotedKey) continue;
        if (bareKey && after < m.code.size() && tooling_detail::js_ident_char(m.code[after])) continue;  // capabilitiesX
        found = true;
        std::size_t i = skip_blanks(m.code, quotedKey ? after + 1 : after);
        if (i >= m.code.size() || m.code[i] != ':') {  // {capabilities}, options.capabilities, a spread...
            unknown = true;
            continue;
        }
        i = skip_blanks(m.code, i + 1);
        std::vector<std::string> list;
        if (read_string_list(m.code, i, list)) {
            for (const std::string& n : list) add(n);
        } else if (i < m.code.size() && (m.code[i] == '"' || m.code[i] == '\'')) {
            const std::size_t end = m.code.find(m.code[i], i + 1);
            if (end == std::string::npos) unknown = true;
            else add(m.code.substr(i + 1, end - i - 1));
        } else {
            unknown = true;
        }
    }
    if (unknown) {
        out.names = {"unknown"};
        out.source = "unknown";
        out.wide = true;
        return out;
    }
    if (found) {
        out.names = names;
        out.source = "declared";
        for (const std::string& n : names)
            if (!narrow_name(n)) out.wide = true;
        return out;
    }
    // Nothing declared.
    out.source = "default";
    if (!isTool) {
        out.names = {"read", "state"};
        return out;
    }
    // A tool follows readOnly: ["read"] when it is true, else the wide default.
    bool readOnlyTrue = false;
    const std::string ro = "readOnly";
    for (std::size_t pos = m.bare.find(ro); pos != std::string::npos; pos = m.bare.find(ro, pos + ro.size())) {
        if (ident_before(m.bare, pos)) continue;
        std::size_t i = skip_blanks(m.bare, pos + ro.size());
        if (i >= m.bare.size() || m.bare[i] != ':') continue;
        i = skip_blanks(m.bare, i + 1);
        if (m.bare.compare(i, 4, "true") == 0 && (i + 4 >= m.bare.size() || !tooling_detail::js_ident_char(m.bare[i + 4])))
            readOnlyTrue = true;
    }
    if (readOnlyTrue) {
        out.names = {"read"};
    } else {
        out.names = {"read", "state", "writeProject"};
        out.wide = true;
    }
    return out;
}

}  // namespace fa
