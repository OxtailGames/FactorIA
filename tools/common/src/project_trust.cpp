// Project trust (fa/tooling/project_trust.h).
#include "fa/tooling/project_trust.h"

#include <algorithm>
#include <atomic>
#include <cctype>
#include <chrono>
#include <cstdlib>
#include <cstring>
#include <deque>
#include <map>
#include <mutex>
#include <optional>
#include <set>
#include <thread>
#include <unordered_map>

#ifdef __APPLE__
#include <unistd.h>  // pathconf
#endif

#include "fa/core/capability.h"
#include "fa/core/command.h"
#include "fa/core/date.h"
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/log.h"
#include "fa/core/private_file.h"
#include "fa/core/strings.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/plugins.h"
#include "fa/runtime/project.h"
#include "fa/runtime/test_files.h"
#include "fa/script/bytecode.h"
#include "fa/script/module_path.h"
#include "fa/tooling/feedback_share.h"
#include "fa/tooling/user_config.h"
#include "file_stamp.h"
#include "js_scan.h"
#include "project_trust_internal.h"
#include "util.h"

namespace fa {

namespace stdfs = std::filesystem;

namespace {

// Work counts, not time: a project with more files than this cannot be hashed in a bounded time, so it is never trusted by
// version (trust it by folder, or name it in FACTORIA_TRUSTED_PROJECTS). Far above any real project.
constexpr std::size_t kMaxScriptFiles = 20000;
constexpr std::size_t kMaxPluginFiles = 4000;
constexpr std::size_t kMaxPluginEntries =
    100000;                                      // folders and files walked in one plugin build (a link to a huge tree)
constexpr std::size_t kMaxImportEdges = 400000;  // import edges followed from every gated file together
constexpr std::uintmax_t kMaxScanBytes =
    1u << 20;  // a script over 1 MiB is generated code: its capabilities read as unknown
constexpr const char* kRecordFile = "project-trust.json";
constexpr const char* kLockFile = "project-trust.lock";
constexpr const char* kEnvTrusted = "FACTORIA_TRUSTED_PROJECTS";
constexpr const char* kEnvFile = "FACTORIA_PROJECT_TRUST_FILE";
constexpr const char* kEnvAiConfig = "FACTORIA_AI_CONFIG";
constexpr const char* kEveryScript = "(every script)";
constexpr double kLockWaitSeconds = 5.0;   // a loaded CI machine with many test processes: generous, still bounded
constexpr std::size_t kManyGone = 32;      // entries of projects that are gone for which a read rewrites the record
constexpr double kPruneWaitSeconds = 1.0;  // a read does not wait long for a lock to tidy the record
constexpr std::int64_t kSettleNs = 2'000'000'000;  // a file's times this old: a write inside their granularity is over

std::mutex g_mutex;                           // guards g_testFile and the facts cache
std::string g_testFile;                       // set_project_trust_file_for_test
std::atomic<bool> g_envHonoured{false};       // set_trusted_projects_env_honoured: off unless the CLI's main says so
std::atomic<bool> g_fileEnvHonoured{true};    // FACTORIA_PROJECT_TRUST_FILE: read, until mcp, dap or the editor drop it
std::atomic<std::int64_t> g_settleNs{-1};     // set_project_trust_cache_settle_for_test (< 0: kSettleNs)
std::atomic<std::uint64_t> g_filesHashed{0};  // project_trust_files_hashed_for_test
// What project_trusted hashed in the plugin builds, kept for the same-bytes check (plugin_library_unchanged): per project
// key, file key -> SHA-256. t_pins is where the call that runs now collects them.
std::map<std::string, std::map<std::string, std::string>> g_pins;
thread_local std::map<std::string, std::string>* t_pins = nullptr;
thread_local bool t_useCache = false;  // project_trusted only: the status and a grant always read every file
thread_local const std::atomic<bool>* t_cancel = nullptr;  // ProjectTrustOptions::cancel of the call that runs now
thread_local const EnvReader* t_env = nullptr;             // ProjectTrustOptions::env of the call that runs now
thread_local const std::function<void()>* t_afterFile =
    nullptr;  // ProjectTrustOptions::afterFile of the call that runs now

void after_file() {
    if (t_afterFile != nullptr) (*t_afterFile)();
}

bool cancelled() { return t_cancel != nullptr && t_cancel->load(std::memory_order_relaxed); }

// Puts a call's options in force on this thread for its duration.
struct OptionsScope {
    const std::atomic<bool>* cancel;
    const EnvReader* env;
    const std::function<void()>* afterFile;
    explicit OptionsScope(const ProjectTrustOptions& o) : cancel(t_cancel), env(t_env), afterFile(t_afterFile) {
        t_cancel = o.cancel;
        t_env = o.env ? &o.env : nullptr;
        t_afterFile = o.afterFile ? &o.afterFile : nullptr;
    }
    ~OptionsScope() {
        t_cancel = cancel;
        t_env = env;
        t_afterFile = afterFile;
    }
    OptionsScope(const OptionsScope&) = delete;
    OptionsScope& operator=(const OptionsScope&) = delete;
};

struct CacheScope {
    bool was;
    explicit CacheScope(bool on) : was(t_useCache) { t_useCache = on; }
    ~CacheScope() { t_useCache = was; }
    CacheScope(const CacheScope&) = delete;
    CacheScope& operator=(const CacheScope&) = delete;
};

std::string test_file() {
    std::lock_guard<std::mutex> lock(g_mutex);
    return g_testFile;
}

#if defined(_WIN32) || defined(__APPLE__)
std::string lower_ascii(std::string s) {
    for (char& c : s) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
    return s;
}
#endif

// The variable as UTF-8 ("" when unset). Windows reads the wide form: the narrow one is in the ANSI code page.
std::string env_value(const char* name) {
    if (t_env) {  // a caller that gave its own reader (a test): the process environment is not touched
        const std::optional<std::string> v = (*t_env)(name);
        return v ? *v : std::string();
    }
#ifdef _WIN32
    const std::wstring wide(name, name + std::strlen(name));
    const wchar_t* v = _wgetenv(wide.c_str());
    return v ? fs::path_to_utf8(stdfs::path(std::wstring(v))) : std::string();
#else
    const char* v = std::getenv(name);
    return v ? v : "";
#endif
}

std::string canonical_folder(const stdfs::path& dir) {
    std::error_code ec;
    stdfs::path abs = stdfs::absolute(dir, ec);
    if (ec) abs = dir;
    stdfs::path canon = stdfs::weakly_canonical(abs, ec);
    if (ec) canon = abs.lexically_normal();
    std::string key = fs::path_to_utf8(canon);
    std::replace(key.begin(), key.end(), '\\', '/');
    while (key.size() > 1 && key.back() == '/') key.pop_back();
    return key;
}

std::string to_key(const stdfs::path& dir) {
    std::string key = canonical_folder(dir);
#if defined(_WIN32) || defined(__APPLE__)
    // These file systems compare names without regard to case: C:/Games/Pong and c:/games/pong are one project. A
    // case-sensitive APFS volume is folded too (two projects there whose folders differ only in case share an entry): rare,
    // and asking the volume for every key costs more than it saves.
    key = lower_ascii(std::move(key));
#endif
    return key;
}

// `file` (any path) is the folder `dirKey` or inside it; both compared as keys.
bool inside_key(const std::string& dirKey, const stdfs::path& file) {
    const std::string k = to_key(file);
    return k == dirKey ||
           (k.size() > dirKey.size() && k.compare(0, dirKey.size(), dirKey) == 0 && k[dirKey.size()] == '/');
}

// factoria.json's id ("" when there is none or the file cannot be read).
std::string project_id(const stdfs::path& dir) {
    auto text = tooling_detail::read_file(dir / kProjectFileName);
    if (!text) return {};
    const Json j = parse_json_lenient(*text);
    if (!j.is_object()) return {};
    auto it = j.find("id");
    return it != j.end() && it->is_string() ? it->get<std::string>() : std::string();
}

// --- the facts of a file, cached per stamp (size, both times, identity) -------------------------------------------

struct Facts {
    std::string sha256;
    bool scanned = false;   // `imports` and `bytecode` were filled
    bool bytecode = false;  // compiled script (FAQJSBC): what it imports cannot be read
    ImportScan imports;
};

struct CachedFacts {
    tooling_detail::FileStamp stamp;
    Facts facts;
};

std::unordered_map<std::string, CachedFacts>& facts_cache() {
    static std::unordered_map<std::string, CachedFacts> cache;
    return cache;
}

// The SHA-256 of `p` and, when `wantImports`, the modules it names. Only project_trusted (t_useCache) uses the cache: a file
// whose stamp is the one this process saw when it hashed it, when both its times were more than two seconds old, is not
// read again. The change time is in the stamp because a tool can set the modification time back (an archive extract,
// cp -p, rsync -t) but not the change time; the identity because a file replaced by another can have both times. false
// and `problem` when it cannot be read.
bool file_facts(const stdfs::path& p, bool wantImports, Facts& out, std::string& problem) {
    tooling_detail::FileStamp stamp;
    std::string why;
    if (!tooling_detail::file_stamp(p, stamp, why)) {
        problem = "Cannot read " + fs::path_to_utf8(p) + ": " + why;
        return false;
    }
    const std::uintmax_t size = stamp.size;
    const std::string key = fs::path_to_utf8(p);
    if (t_useCache) {
        std::lock_guard<std::mutex> lock(g_mutex);
        auto& cache = facts_cache();
        if (auto it = cache.find(key);
            it != cache.end() && it->second.stamp == stamp && (!wantImports || it->second.facts.scanned)) {
            out = it->second.facts;
            return true;
        }
    }
    Facts f;
    g_filesHashed.fetch_add(1);
    if (wantImports && size <= kMaxScanBytes) {
        auto text = tooling_detail::read_file(p);
        if (!text) {
            problem = "Cannot read " + key;
            return false;
        }
        f.sha256 = sha256_hex(*text);
        f.bytecode = is_script_bytecode(*text);
        if (!f.bytecode) f.imports = scan_imports(*text);
        f.scanned = true;
    } else {
        auto h = sha256_file_hex(p);
        if (!h) {
            problem = h.error().message;
            return false;
        }
        f.sha256 = std::move(*h);
        if (wantImports) {  // generated code too big to scan: what it imports cannot be known
            f.imports.opaque = true;
            f.scanned = true;
        }
    }
    // Kept only when nothing wrote the file while it was read and both its times are old enough that a later write cannot
    // share them (the granularity of a file time is up to 2 s on FAT, 1/64 s on NTFS).
    tooling_detail::FileStamp after;
    const std::int64_t settle = g_settleNs.load() < 0 ? kSettleNs : g_settleNs.load();
    const std::int64_t now = tooling_detail::file_stamp_now_ns();
    if (tooling_detail::file_stamp(p, after, why) && after == stamp && now - stamp.modifiedNs > settle &&
        now - stamp.changedNs > settle) {
        std::lock_guard<std::mutex> lock(g_mutex);
        auto& cache = facts_cache();
        if (cache.size() > 200000) cache.clear();  // bounded: a process that walks many projects starts again
        // What the walk of a script's imports learned (the scan) is not given up for a hash alone: a status reads each script
        // both ways, and project_trusted after it must find the scan, or the editor's UI thread hashes the project again.
        const auto old = cache.find(key);
        if (old == cache.end() || old->second.stamp != stamp || f.scanned || !old->second.facts.scanned)
            cache[key] = CachedFacts{stamp, f};
    }
    out = std::move(f);
    return true;
}

// --- the record --------------------------------------------------------------------------------------------------

struct Entry {
    TrustMode mode = TrustMode::Version;
    std::string when;
    std::string projectId;  // folder: factoria.json's id when it was trusted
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
#ifdef _WIN32
    // Another process replacing the record (write_private renames a new file over it) holds it for a moment: a sharing
    // violation then, not a record that cannot be read. Try again for up to about half a second.
    for (int attempt = 0; !text && attempt < 25 && stdfs::exists(p, ec); ++attempt) {
        std::this_thread::sleep_for(std::chrono::milliseconds(20));
        text = tooling_detail::read_file(p);
    }
#endif
    if (!text) {
        r.problem = file +
                    " cannot be read, so every project counts as not trusted until it can. Check that your account "
                    "may read it, or trust a project again: the file is then kept as " +
                    file + ".bad and written anew.";
        return r;
    }
    Json parsed = parse_json_lenient(*text);
    if (!parsed.is_object() || parsed.value("version", 0) != 1 || !parsed.contains("projects") ||
        !parsed["projects"].is_object()) {
        r.problem = file +
                    " is not a project trust record (damaged, or written by something else), so every project counts "
                    "as not trusted. Trusting a project again keeps it as " +
                    file + ".bad and writes a new one.";
        return r;
    }
    r.projects = std::move(parsed["projects"]);
    return r;
}

std::optional<Entry> entry_of(const Record& rec, const std::string& key) {
    auto it = rec.projects.find(key);
    if (it == rec.projects.end() || !it->is_object()) return std::nullopt;
    Entry e;
    auto str = [&](const char* name) {
        auto f = it->find(name);
        return f != it->end() && f->is_string() ? f->get<std::string>() : std::string();
    };
    const std::string mode = str("mode");
    if (mode == "folder")
        e.mode = TrustMode::Folder;
    else if (mode == "version")
        e.mode = TrustMode::Version;
    else
        return std::nullopt;  // a mode this version does not know: not trusted
    e.when = str("when");
    e.projectId = str("projectId");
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

// --- entries of projects that are gone -----------------------------------------------------------------------------

// Whether the project of the record key `key` is certainly gone. What may only be out of reach is not: a volume that is
// not mounted, a network path, a drive that is not there, a folder that cannot be looked at. Dropping an entry only ever
// means asking again.
bool certainly_gone(const std::string& key) {
    const std::string lower = to_lower(key);
    if (lower.rfind("//", 0) == 0) return false;  // a network share
    for (const char* mounts : {"/volumes/", "/media/", "/mnt/", "/run/", "/net/", "/network/", "/afs/"})
        if (lower.rfind(mounts, 0) == 0) return false;
    const stdfs::path dir = fs::path_from_utf8(key);
    if (!dir.is_absolute()) return false;
    std::error_code ec;
    if (stdfs::status(dir, ec).type() != stdfs::file_type::not_found) return false;  // there, or "cannot tell"
    // The nearest folder above it that is there; none on a drive that is not.
    stdfs::path above = dir.parent_path();
    for (;;) {
        const stdfs::file_type type = stdfs::status(above, ec).type();
        if (type == stdfs::file_type::directory) break;
        if (type != stdfs::file_type::not_found || !above.has_relative_path()) return false;
        above = above.parent_path();
    }
    // An empty folder may be the place a volume is mounted at.
    const stdfs::directory_iterator first(above, ec);
    if (ec || first == stdfs::directory_iterator()) return false;
#if defined(__APPLE__) && defined(_PC_CASE_SENSITIVE)
    // Keys are lower case on macOS: on a volume that tells case apart they name nothing, so nothing is known.
    if (::pathconf(above.c_str(), _PC_CASE_SENSITIVE) == 1) return false;
#endif
    return true;
}

std::vector<std::string> gone_keys(const Json& projects) {
    std::vector<std::string> gone;
    if (!projects.is_object()) return gone;
    for (auto it = projects.begin(); it != projects.end(); ++it)
        if (certainly_gone(it.key())) gone.push_back(it.key());
    return gone;
}

void drop_gone(Json& projects) {
    for (const std::string& key : gone_keys(projects)) projects.erase(key);
}

// A read that finds many entries of projects that are gone drops them; each record is looked through once per process.
// Nothing fails for it: a record that is in use or cannot be written stays as it is.
void prune_on_read(const std::string& file, const Record& rec) {
    if (!rec.problem.empty() || !rec.projects.is_object() || rec.projects.size() < kManyGone) return;
    {
        static std::set<std::string> looked;  // guarded by g_mutex
        std::lock_guard<std::mutex> lock(g_mutex);
        if (!looked.insert(file).second) return;
    }
    if (gone_keys(rec.projects).size() < kManyGone) return;
    const stdfs::path folder = fs::path_from_utf8(file).parent_path();
    ShareWaitCap cap(kPruneWaitSeconds);
    ShareLock lock(share_env(), folder.empty() ? stdfs::path(".") : folder, -1, kLockFile);
    if (!lock.held()) return;
    Record now = read_record(file);  // again, under the lock: another program may have written it
    if (!now.problem.empty() || !now.projects.is_object()) return;
    drop_gone(now.projects);
    (void)write_record(file, now.projects);
}

// --- where the record is, and the environment ----------------------------------------------------------------------

// The key of `file` with every link and junction of the part that exists resolved; nullopt when that cannot be done.
std::optional<std::string> resolved_key(const stdfs::path& file) {
    std::error_code ec;
    const stdfs::path abs = stdfs::absolute(file, ec);
    if (ec) return std::nullopt;
    const stdfs::path canon = stdfs::weakly_canonical(abs, ec);
    if (ec) return std::nullopt;
    return to_key(canon);
}

// Whether the record `file` may serve the project `dirKey`: never one inside the project (it would hold its own trust),
// and never one whose place cannot be resolved (a link that cannot be followed may lead inside). "" when it may, else why
// not.
std::string record_inside_problem(const std::string& dirKey, const stdfs::path& file, const std::string& shown,
                                  const char* what) {
    const std::optional<std::string> k = resolved_key(file);
    if (!k)
        return std::string(what) + " " + shown +
               " cannot be resolved to a real folder (a link that cannot be followed), so it is not used for this "
               "project: it might lead inside it, and a project cannot hold its own trust record. Point it at a "
               "plain folder outside every project.";
    if (*k == dirKey ||
        (k->size() > dirKey.size() && k->compare(0, dirKey.size(), dirKey) == 0 && (*k)[dirKey.size()] == '/'))
        return std::string(what) + " " + shown +
               " is inside this project folder (links and junctions followed), so it is not used for this project: "
               "a project cannot hold its own trust record. Point it at a folder outside the project.";
    return {};
}

// Where the record of `dir` is. `usable` false: the record cannot be used for this project (a problem says why), so it
// is not trusted by the record and a grant is refused.
struct Place {
    std::string file;
    bool usable = true;
    std::string why;  // when not usable
};

Place record_place(const stdfs::path* dir, std::vector<std::string>* problems) {
    if (std::string t = test_file(); !t.empty()) return {t, true};
    auto refuse = [&](std::string file, std::string why) {
        if (problems) problems->push_back(why);
        return Place{std::move(file), false, std::move(why)};
    };
    const std::string dirKey = dir ? to_key(*dir) : std::string();
    std::string e = env_value(kEnvFile);
    if (!e.empty() && !g_fileEnvHonoured.load()) {
        // The MCP server, the debug adapter and the editor: an AI client or a project's own settings may have set it.
        if (problems)
            problems->push_back(
                std::string(kEnvFile) +
                " is set but ignored by this program: only the factoria command line and the tests read "
                "it, since a project's own settings (an `env` block of .mcp.json) can set the "
                "environment of the servers a client starts. The record in your user settings folder is "
                "used.");
        e.clear();
    }
    if (!e.empty()) {
        const stdfs::path p = fs::path_from_utf8(e);
        if (!p.is_absolute())
            return refuse(
                e, std::string(kEnvFile) + " is '" + e +
                       "', not an absolute path, so it is ignored and no project is trusted by a record until it "
                       "is fixed: a relative path would name a file in the folder a program starts in. Set it to "
                       "an absolute path, or unset it to use your user settings folder.");
        if (dir)
            if (std::string why = record_inside_problem(dirKey, p, "(" + e + ")", kEnvFile); !why.empty())
                return refuse(e, std::move(why));
        return {e, true};
    }
    const stdfs::path configDir = fs::path_from_utf8(user_config_dir());
    const std::string file = fs::path_to_utf8(configDir / kRecordFile);
    if (!configDir.is_absolute())
        return refuse(file,
                      "Your user settings folder is the relative path '" + fs::path_to_utf8(configDir) + "' (" +
                          std::string(kEnvAiConfig) +
                          " is relative, or HOME is not set), so no project is trusted by a record: it would be a "
                          "file in the folder a program starts in. Set " +
                          kEnvAiConfig + " to an absolute path, or HOME.");
    if (dir)
        if (std::string why = record_inside_problem(dirKey, fs::path_from_utf8(file), file, "The trust record");
            !why.empty())
            return refuse(file, std::move(why));
    return {file, true};
}

#ifdef _WIN32
constexpr char kListSep = ';';
#else
constexpr char kListSep = ':';
#endif

bool trusted_by_environment(const std::string& key, std::vector<std::string>& problems) {
    const std::string list = env_value(kEnvTrusted);
    if (list.empty()) return false;
    if (!g_envHonoured.load()) {
        problems.push_back(std::string(kEnvTrusted) +
                           " is set but ignored by this program: only the factoria command line reads it (for CI). "
                           "The MCP server, the debug adapter and the editor never do, since an AI client or a "
                           "project's own settings can set the environment of the servers it starts. Trust the "
                           "project in the editor (File > Project Trust...) or with `factoria trust`.");
        return false;
    }
    bool trusted = false;
    for (const std::string& part : split(list, kListSep)) {
        const std::string t(trim(part));
        if (t.empty()) continue;
        const stdfs::path p = fs::path_from_utf8(t);
        if (!p.is_absolute()) {
            problems.push_back(
                std::string(kEnvTrusted) + " names '" + t +
                "', which is not an absolute path, so that entry is ignored: a relative path would name the "
                "folder a program starts in. Write the absolute project folder.");
            continue;
        }
        if (to_key(p) == key) trusted = true;
    }
    return trusted;
}

// --- what is gated -----------------------------------------------------------------------------------------------

struct Pending {
    TrustItem item;
    stdfs::path file;   // what is hashed: a file, or for a plugin the folder of its build
    std::string bound;  // a plugin's build: the key of the folder its links may not leave (the project, or the
                        // plugin's own folder when that is outside the project)
    std::optional<std::string> libraryFolder;  // a plugin build: the folder of its main library inside `file`
    bool tree = false;                         // `file` is a folder
    bool script = false;                       // a tool or a test: its capabilities are scanned
};

std::string record_key(const TrustItem& it) {
    switch (it.kind) {
        case TrustItemKind::PluginsSection: return "plugins";
        case TrustItemKind::Plugin: return "plugin:" + it.name;
        case TrustItemKind::Tool: return "tool:" + it.path;
        case TrustItemKind::Test: return "test:" + it.path;
        case TrustItemKind::Module: return "module:" + it.path;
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

// Files of a plugin build that no loader reads: debug symbols and link-time files (a PDB can be hundreds of MB).
bool skipped_build_file(const std::string& name) {
    static const char* const kSkip[] = {".pdb", ".ilk", ".lib", ".exp", ".obj", ".o", ".idb", ".iobj", ".ipdb", ".map"};
    const std::string ext = fs::extension(name);  // lower case
    return std::any_of(std::begin(kSkip), std::end(kSkip), [&](const char* s) { return ext == s; });
}

// Whether `folder` (a path relative to the plugin's platform folder, forward slashes, "" for the folder itself) is, or is
// inside, a folder a compiler or a build tool makes its output in. The debug and link-time files above are left out of the
// hash only there: next to the library they are hashed like any other file, since a payload could hide under such a name.
bool inside_build_output_folder(std::string folder) {
    std::replace(folder.begin(), folder.end(), '\\', '/');
    static const char* const kBuildFolders[] = {"build", "builds",     "_build",       ".build",       "obj",
                                                "objs",  "cmakefiles", "intermediate", "intermediates"};
    for (const std::string& part : split(folder, '/')) {
        const std::string name = to_lower(part);
        if (name.empty()) continue;
        if (name.compare(0, 12, "cmake-build-") == 0) return true;
        if (std::any_of(std::begin(kBuildFolders), std::end(kBuildFolders), [&](const char* s) { return name == s; }))
            return true;
    }
    return false;
}

std::string parent_of_relative(const std::string& rel) {
    const std::size_t slash = rel.find_last_of("/\\");
    return slash == std::string::npos ? std::string() : rel.substr(0, slash);
}

// The digest of a folder: every regular file under it the loader may read, by relative name and SHA-256, linked folders
// inside `boundKey` followed (each real folder once). false (and `problem`) when it cannot be read completely, or when the
// folder or a folder in it leads out of `boundKey` (a link or a junction): what is out there is not walked.
bool hash_tree(const stdfs::path& dir, const std::string& boundKey, const std::optional<std::string>& libraryFolder,
               std::string& out, std::string& problem) {
    auto leaves = [&](const stdfs::path& p) {
        problem = fs::path_to_utf8(p) + " is a link (or a junction) to a folder outside " + boundKey +
                  ", so it is not walked and this plugin build cannot be listed and hashed: the project can be "
                  "trusted by folder only. Copy what the plugin needs into its build folder instead of linking it.";
        return false;
    };
    if (!boundKey.empty() && !inside_key(boundKey, dir)) return leaves(dir);
    auto is_library_folder = [&](const std::string& folder) {
        return tooling_detail::library_folder_matches(libraryFolder, folder);
    };
    std::vector<std::pair<std::string, stdfs::path>> files;
    std::set<std::string> seen{to_key(dir)};
    std::size_t entries = 0;
    std::error_code ec;
    const auto opts =
        stdfs::directory_options::skip_permission_denied | stdfs::directory_options::follow_directory_symlink;
    for (stdfs::recursive_directory_iterator it(dir, opts, ec), end; !ec && it != end; it.increment(ec)) {
        if (cancelled()) {
            problem = "The check was cancelled.";
            return false;
        }
        if (++entries > kMaxPluginEntries) {
            problem = fs::path_to_utf8(dir) + " holds more than " + std::to_string(kMaxPluginEntries) +
                      " files and folders (counting linked ones), too many to check one by one. Keep a plugin's build "
                      "folder to the library and what it needs.";
            return false;
        }
        std::error_code e2;
        const std::string rel = fs::path_to_utf8(it->path().lexically_relative(dir));
        if (it->is_directory(e2)) {
            if (!boundKey.empty() && !inside_key(boundKey, it->path())) return leaves(it->path());
            // A *.dSYM bundle in a build output folder holds debug symbols only (elsewhere it is hashed); a folder seen
            // before (a link back up) is not walked again.
            if ((ends_with(to_lower(fs::filename(rel)), ".dsym") &&
                 inside_build_output_folder(parent_of_relative(rel)) && !is_library_folder(parent_of_relative(rel))) ||
                !seen.insert(to_key(it->path())).second)
                it.disable_recursion_pending();
            continue;
        }
        if (!it->is_regular_file(e2)) continue;
        // Never in the folder that holds the plugin's main library, whatever that folder is called.
        const std::string folder = parent_of_relative(rel);
        if (skipped_build_file(rel) && inside_build_output_folder(folder) && !is_library_folder(folder)) continue;
        if (files.size() >= kMaxPluginFiles) {
            problem =
                fs::path_to_utf8(dir) + " holds more than " + std::to_string(kMaxPluginFiles) +
                " files, too many to check one by one. Keep a plugin's build folder to the library and what it needs.";
            return false;
        }
        files.emplace_back(rel, it->path());
    }
    if (ec) {
        problem = "Cannot list " + fs::path_to_utf8(dir) + ": " + ec.message();
        return false;
    }
    std::sort(files.begin(), files.end());
    std::string all;
    for (const auto& [rel, path] : files) {
        if (cancelled()) {
            problem = "The check was cancelled.";
            return false;
        }
        Facts f;
        if (!file_facts(path, false, f, problem)) return false;
        if (t_pins) (*t_pins)[to_key(path)] = f.sha256;
        after_file();
        all += rel + "\n" + f.sha256 + "\n";
    }
    out = sha256_hex(all);
    return true;
}

// Fills `sha256` (and the capability scan unless `quick`). false when the content could not be read completely: the project
// can then never be trusted by version (a problem says why).
bool hash_pending(Pending& p, bool quick, std::vector<std::string>& problems) {
    std::error_code ec;
    if (p.item.kind == TrustItemKind::PluginsSection) return true;  // hashed when collected
    if (p.tree) {
        if (!stdfs::is_directory(p.file, ec)) return true;  // not built for this computer: nothing to hash
        std::string problem;
        if (!hash_tree(p.file, p.bound, p.libraryFolder, p.item.sha256, problem)) {
            problems.push_back(problem);
            return false;
        }
        return true;
    }
    if (p.file.empty() || !stdfs::is_regular_file(p.file, ec)) return true;
    Facts f;
    std::string problem;
    if (!file_facts(p.file, false, f, problem)) {
        problems.push_back(problem);
        return false;
    }
    p.item.sha256 = f.sha256;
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

Pending script_item(const stdfs::path& dir, TrustItemKind kind, const std::string& rel) {
    Pending p;
    p.item.kind = kind;
    p.item.name = rel;
    p.item.path = rel;
    p.file = dir / fs::path_from_utf8(rel);
    p.script = kind != TrustItemKind::Module;
    return p;
}

// What is gated in `dir` before its imports, with the hashes not yet taken. `blocked`: something could not be listed or
// read completely.
std::vector<Pending> collect(const stdfs::path& dir, const std::string& platformIn, std::vector<std::string>& problems,
                             bool& blocked) {
    std::vector<Pending> out;
    const std::string platform = platformIn.empty() ? std::string(runtime_platform()) : platformIn;
    const std::string native = fs::path_to_utf8(dir);  // the engine's own APIs take UTF-8
    std::error_code ec;
    auto settings = load_project(native);
    if (!settings) {
        if (stdfs::exists(dir / kProjectFileName, ec)) {
            blocked = true;
            problems.push_back("Cannot read the plugins of " + std::string(kProjectFileName) + ": " +
                               settings.error().to_string());
        }
    } else {
        const Json& raw = settings->raw;
        if (const std::string h = section_hash(raw); !h.empty()) {
            Pending p;
            p.item.kind = TrustItemKind::PluginsSection;
            p.item.name = "plugins";
            p.item.path = kProjectFileName;
            p.item.wide = true;
            p.item.sha256 = h;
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
                p.item.path =
                    ps.path + "/" + library;  // ${VAR} not set on this computer: nothing loads, nothing to hash
            } else {
                p.item.path = *folder + "/" + library;
                if (auto build = plugin_build(native, ps, platform); build && desktop) {
                    p.file = fs::path_from_utf8(*build);
                    const stdfs::path rel = (fs::path_from_utf8(*folder) / fs::path_from_utf8(library))
                                                .lexically_normal()
                                                .lexically_relative(p.file.lexically_normal());
                    if (!rel.empty() && *rel.begin() != "..")
                        p.libraryFolder = parent_of_relative(fs::path_to_utf8(rel));
                }
                const stdfs::path root = fs::path_from_utf8(*folder);
                p.bound = p.item.outsideProject ? to_key(root.is_absolute() ? root : dir / root) : to_key(dir);
            }
            out.push_back(std::move(p));
        }
    }
    // The engine's own listings: what the tool loader loads (tools/**/*.js, the extension in any case) and what the test
    // runner runs (tests/**/*.test.js).
    bool over = false, overTests = false;
    for (const std::string& rel : fs::list_folder(dir, "tools", true, ".js", kMaxScriptFiles, &over, t_cancel))
        out.push_back(script_item(dir, TrustItemKind::Tool, rel));
    for (const std::string& rel : fs::list_folder(dir, "tests", true, ".js", kMaxScriptFiles, &overTests, t_cancel))
        if (is_test_file_name(rel)) out.push_back(script_item(dir, TrustItemKind::Test, rel));
    if (over || overTests) {
        blocked = true;
        problems.push_back(
            "This project has more than " + std::to_string(kMaxScriptFiles) +
            " script files under tools/ or tests/, too many to check one by one. Trust it by folder, or name "
            "it in FACTORIA_TRUSTED_PROJECTS.");
    }
    return out;
}

// --- the modules the gated scripts import ---------------------------------------------------------------------------

// The module `spec` names when `base` imports it, resolved by the script module's own rules (resolve_module_path, the
// function ScriptSystem::normalize_module calls): "./" and "../" from the importer's folder, anything else from the project
// root ("/x" too), an absolute path as it is, ".js" added to a name without an extension when that file exists, "?v=N"
// dropped. Any file that is not JSON runs as a script ("data/p.txt" too). "" for what is not code: the built-in modules,
// a glob of JSON data, a JSON file, and a name the module refuses (it climbs out of the project).
std::string resolve_import(const stdfs::path& dir, const std::string& base, const std::string& spec) {
    auto r = resolve_module_path(base, spec, [&](const std::string& p) {
        std::error_code ec;
        return stdfs::exists(fs::is_absolute(p) ? fs::path_from_utf8(p) : dir / fs::path_from_utf8(p), ec);
    });
    if (!r || r->empty() || *r == "factoria" || *r == "factoria:test") return {};
    const std::string file = module_file_of(*r);
    if (file.find('*') != std::string::npos || fs::extension(file) == ".json") return {};  // JSON data
    return file;
}

struct ModuleGraph {
    std::map<std::string, std::set<std::string>> importedBy;  // module path -> roots
    std::map<std::string, bool> outside;                      // module path -> outside the project
    std::vector<std::string> opaqueFiles;                     // they import a module by a name a scan cannot read
    std::vector<std::string> bytecode;                        // compiled scripts: nothing to scan
    bool opaque = false;
};

// The closure of the imports of every root (a tool or a test). An absolute module inside the project is named by its
// project-relative path; one outside keeps its absolute path.
ModuleGraph import_closure(const stdfs::path& dir, const std::vector<Pending>& roots,
                           std::vector<std::string>& problems, bool& blocked) {
    ModuleGraph g;
    const std::string folder = canonical_folder(dir), folderKey = to_key(dir);
    std::map<std::string, std::vector<std::string>> edges;  // module path -> what it imports
    std::size_t work = 0;
    auto name_of = [&](const std::string& path, bool& outside) {
        outside = false;
        if (!fs::is_absolute(path)) {
            // A project-relative name that a link or a junction takes out of the project is outside too.
            outside = !inside_key(folderKey, dir / fs::path_from_utf8(path));
            return path;
        }
        const std::string key = to_key(fs::path_from_utf8(path));
        if (key.size() > folderKey.size() && key.compare(0, folderKey.size(), folderKey) == 0 &&
            key[folderKey.size()] == '/')
            return canonical_folder(fs::path_from_utf8(path)).substr(folder.size() + 1);
        outside = true;
        return path;
    };
    auto edges_of = [&](const std::string& path) -> const std::vector<std::string>& {
        auto it = edges.find(path);
        if (it != edges.end()) return it->second;
        std::vector<std::string>& out = edges[path];
        const stdfs::path file = fs::is_absolute(path) ? fs::path_from_utf8(path) : dir / fs::path_from_utf8(path);
        std::error_code ec;
        if (!stdfs::is_regular_file(file, ec)) return out;  // not there: nothing runs
        Facts f;
        std::string problem;
        if (!file_facts(file, true, f, problem)) {
            problems.push_back(problem);
            blocked = true;
            return out;
        }
        after_file();
        if (f.bytecode) g.bytecode.push_back(path);
        if (f.imports.opaque) {
            g.opaque = true;
            g.opaqueFiles.push_back(path);
        }
        for (const std::string& spec : f.imports.specifiers) {
            const std::string target = resolve_import(dir, path, spec);
            if (target.empty()) continue;
            bool outside = false;
            const std::string name = name_of(target, outside);
            if (outside) g.outside[name] = true;
            out.push_back(name);
        }
        return out;
    };
    std::set<std::string> rootPaths;
    for (const Pending& r : roots) rootPaths.insert(r.item.path);
    for (const Pending& r : roots) {
        std::set<std::string> seen{r.item.path};
        std::deque<std::string> queue{r.item.path};
        while (!queue.empty()) {
            if (cancelled()) {
                blocked = true;
                return g;
            }
            const std::string cur = queue.front();
            queue.pop_front();
            for (const std::string& next : edges_of(cur)) {
                if (++work > kMaxImportEdges) {
                    blocked = true;
                    problems.push_back("The tools and tests of this project import more than " +
                                       std::to_string(kMaxImportEdges) +
                                       " modules together, too many to check one by one. Trust it by folder.");
                    return g;
                }
                if (!seen.insert(next).second) continue;
                if (!rootPaths.count(next)) g.importedBy[next].insert(r.item.path);
                g.outside.emplace(next, false);
                queue.push_back(next);
            }
        }
    }
    return g;
}

void add_modules(const stdfs::path& dir, std::vector<Pending>& pending, std::vector<std::string>& problems,
                 bool& blocked) {
    std::vector<Pending> roots;
    std::set<std::string> rootPaths;
    for (const Pending& p : pending)
        if (p.item.kind == TrustItemKind::Tool || p.item.kind == TrustItemKind::Test) {
            roots.push_back(p);
            rootPaths.insert(p.item.path);
        }
    if (roots.empty()) return;
    ModuleGraph g = import_closure(dir, roots, problems, blocked);
    // What a hash cannot vouch for makes the status incomplete: such a project can be trusted by folder only.
    auto names = [](const std::vector<std::string>& v) {
        std::string s;
        for (std::size_t i = 0; i < v.size() && i < 3; ++i) s += (i ? ", " : "") + v[i];
        if (v.size() > 3) s += " and " + std::to_string(v.size() - 3) + " more";
        return s;
    };
    if (g.opaque) {
        blocked = true;
        problems.push_back(
            names(g.opaqueFiles) +
            " imports a module by a name only running it would tell (an import(...) of a variable or a template, an "
            "escape in a specifier, eval or Function), so what it runs cannot be listed and hashed: this project can "
            "be trusted by folder only. Write each import as a plain string to trust it by version.");
    }
    if (!g.bytecode.empty()) {
        blocked = true;
        problems.push_back(names(g.bytecode) +
                           " is compiled script bytecode, whose imports cannot be read, so this project can be "
                           "trusted by folder only. Ship the source to trust it by version.");
    }
    std::vector<std::string> outsideModules;
    for (const auto& [path, out] : g.outside)
        if (out && g.importedBy.count(path)) outsideModules.push_back(path);
    if (!outsideModules.empty()) {
        blocked = true;
        problems.push_back(names(outsideModules) +
                           " is a module outside the project folder (an absolute import, or a link that leads out), "
                           "a file the project does not hold, so this project can be trusted by folder only. Keep "
                           "the modules inside the project to trust it by version.");
    }
    if (g.opaque) {
        // A gated file (or a module it imports) names a module in a way a scan cannot read: any script of the project may run.
        bool over = false;
        for (const std::string& rel : fs::list_folder(dir, "", true, ".js", kMaxScriptFiles, &over, t_cancel))
            if (!rootPaths.count(rel)) g.importedBy[rel].insert(kEveryScript);
        if (over) {
            blocked = true;
            problems.push_back(
                "A tool or test of this project imports a module by a name only running it would tell, so every "
                "script of the project counts, and it has more than " +
                std::to_string(kMaxScriptFiles) + " of them: too many to check one by one. Trust it by folder.");
        }
    }
    for (auto& [path, by] : g.importedBy) {
        Pending p;
        p.item.kind = TrustItemKind::Module;
        p.item.name = path;
        p.item.path = path;
        p.item.outsideProject = g.outside.count(path) && g.outside[path];
        p.item.importedBy.assign(by.begin(), by.end());
        p.file = fs::is_absolute(path) ? fs::path_from_utf8(path) : dir / fs::path_from_utf8(path);
        pending.push_back(std::move(p));
    }
}

std::string how_to_trust(const stdfs::path& dir, const std::string& key) {
    const std::string shown = fs::path_to_utf8(dir);
    return "Read what it would run, then trust it: `factoria trust \"" + shown +
           "\"` (a person at a terminal; `--folder` for your own project), or open it in the editor and choose "
           "\"Trust this version\". On a CI machine, whose checkouts are fresh, the owner of the machine names the "
           "absolute folder in the environment variable " +
           std::string(kEnvTrusted) + " in the workflow file (a list separated by '" + std::string(1, kListSep) +
           "'), for example " + std::string(kEnvTrusted) + "=" + key +
           "; only the factoria command line reads it, never the MCP server or the editor.";
}

std::string item_label(const TrustItem& it) {
    switch (it.kind) {
        case TrustItemKind::PluginsSection: return "the plugins section of factoria.json";
        case TrustItemKind::Plugin: return "plugin '" + it.name + "' (its library " + it.path + ")";
        case TrustItemKind::Tool: return "tool " + it.path;
        case TrustItemKind::Test: return "test " + it.path;
        case TrustItemKind::Module: {
            std::string by;
            for (std::size_t i = 0; i < it.importedBy.size() && i < 3; ++i) by += (i ? ", " : "") + it.importedBy[i];
            if (it.importedBy.size() > 3) by += " and " + std::to_string(it.importedBy.size() - 3) + " more";
            return "module " + it.path + (by.empty() ? std::string() : " (imported by " + by + ")");
        }
    }
    return it.path;
}

int kind_rank(TrustItemKind k) {
    switch (k) {
        case TrustItemKind::PluginsSection: return 0;
        case TrustItemKind::Plugin: return 1;
        case TrustItemKind::Tool: return 2;
        case TrustItemKind::Test: return 3;
        case TrustItemKind::Module: return 4;
    }
    return 5;
}

struct Built {
    ProjectTrustStatus status;
    Place place;
    std::string whyIncomplete;  // the first problem that made the status incomplete
};

Built build_status(const stdfs::path& dir, const std::string& platform, bool quick) {
    Built b;
    ProjectTrustStatus& st = b.status;
    st.projectKey = to_key(dir);
    st.howToTrust = how_to_trust(dir, st.projectKey);

    std::vector<std::string> problems;
    const CacheScope cache(
        quick);  // only project_trusted reads hashes from the cache; a status or a grant reads the files
    const bool env = trusted_by_environment(st.projectKey, problems);
    b.place = record_place(&dir, &problems);
    Record rec = b.place.usable ? read_record(b.place.file) : Record{};
    if (!rec.problem.empty()) problems.push_back(rec.problem);
    if (b.place.usable) prune_on_read(b.place.file, rec);
    const std::optional<Entry> entry = entry_of(rec, st.projectKey);
    bool idMismatch = false;
    std::string idNow;
    if (entry) {
        st.recorded = true;
        st.mode = entry->mode;
        st.when = entry->when;
        if (entry->mode == TrustMode::Folder && !env) {
            // A folder entry without a project id never trusts: nothing would tell another project put in its place.
            idNow = project_id(dir);
            idMismatch = entry->projectId.empty() || idNow != entry->projectId;
        }
    }
    const bool folderTrust = env || (entry && entry->mode == TrustMode::Folder && !idMismatch);
    if (env) st.mode = TrustMode::Folder;
    if (quick && folderTrust) {
        st.trusted = true;
        st.inRecord = true;
        st.source = env ? "environment" : "record";
        st.problems = std::move(problems);
        return b;
    }

    bool blocked = false;
    const std::size_t firstBlockProblem = problems.size();  // what follows is pushed only with `blocked`
    std::vector<Pending> pending = collect(dir, platform, problems, blocked);
    add_modules(dir, pending, problems, blocked);
    std::size_t mismatches = 0;
    for (Pending& p : pending) {
        if (cancelled()) {
            blocked = true;
            st.cancelled = true;
            problems.push_back("The check was cancelled before it read everything.");
            break;
        }
        if (!hash_pending(p, quick, problems)) blocked = true;
        TrustItem& it = p.item;
        // Against what was accepted (a folder trust whose project id changed accepted nothing of this project).
        std::optional<std::string> was;
        if (entry && !idMismatch)
            if (auto h = entry->hashes.find(record_key(it)); h != entry->hashes.end()) was = h->second;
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
    st.incomplete = blocked;
    if (blocked && problems.size() > firstBlockProblem) b.whyIncomplete = problems[firstBlockProblem];
    // A record kept something that is no longer there: listed, never a reason to distrust.
    if (!quick && entry && !folderTrust && !idMismatch) {
        std::set<std::string> now;
        for (const Pending& p : pending) now.insert(record_key(p.item));
        for (const auto& [key, hash] : entry->hashes) {
            if (now.count(key) || hash.empty()) continue;
            const std::string kind = key.substr(0, key.find(':'));
            const std::string rest = key.find(':') == std::string::npos ? std::string() : key.substr(key.find(':') + 1);
            if (kind == "plugins")
                st.changes.push_back("the plugins section of factoria.json is gone");
            else if (kind == "plugin")
                st.changes.push_back("plugin '" + rest + "' is gone");
            else if (kind == "module")
                st.changes.push_back("module " + rest + " is no longer imported by a tool or a test");
            else
                st.changes.push_back(kind + " " + rest + " was removed");
        }
    }

    // The verdict.
    // In the record: the person accepted this project (folder trust that still holds, FACTORIA_TRUSTED_PROJECTS, or a version
    // entry whose gated files are as accepted), as opposed to "nothing to gate", which says nothing about the person.
    st.inRecord = folderTrust || (entry && !idMismatch && !blocked && mismatches == 0);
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
        // A module is wide when a wide tool or test imports it ("every script": when any of them is wide).
        std::map<std::string, bool> rootWide;
        bool anyWide = false;
        for (const Pending& p : pending)
            if (p.item.kind == TrustItemKind::Tool || p.item.kind == TrustItemKind::Test) {
                rootWide[p.item.path] = p.item.wide;
                anyWide = anyWide || p.item.wide;
            }
        for (Pending& p : pending) {
            if (p.item.kind != TrustItemKind::Module) continue;
            for (const std::string& by : p.item.importedBy)
                if (by == kEveryScript ? anyWide : rootWide[by]) p.item.wide = true;
        }
        std::sort(pending.begin(), pending.end(), [](const Pending& lhs, const Pending& rhs) {
            if (kind_rank(lhs.item.kind) != kind_rank(rhs.item.kind))
                return kind_rank(lhs.item.kind) < kind_rank(rhs.item.kind);
            return lhs.item.path < rhs.item.path;
        });
        if (idMismatch && !pending.empty() && entry->projectId.empty())
            st.changes.insert(st.changes.begin(),
                              "This folder was trusted while factoria.json had no \"id\", and a folder trust without "
                              "one never applies (nothing would tell another project put in the same place), so it "
                              "asks again. Add an \"id\" to factoria.json and trust the folder again.");
        else if (idMismatch && !pending.empty())
            st.changes.insert(
                st.changes.begin(),
                "factoria.json's id is now '" + idNow + "', not '" + entry->projectId +
                    "' as when you trusted this folder: this may be another project put in the same place, "
                    "so it asks again.");
        else if (!st.trusted && !entry && !pending.empty())
            st.changes.insert(st.changes.begin(), "You have not trusted this project on this computer.");
        if (entry && !idMismatch)
            for (const Pending& p : pending) {
                const TrustItem& it = p.item;
                if (it.status == TrustItemStatus::New)
                    st.changes.push_back("new: " + item_label(it));
                else if (it.status == TrustItemStatus::Changed)
                    st.changes.push_back("changed since you trusted it" +
                                         (st.when.empty() ? "" : " (" + st.when + ")") + ": " + item_label(it));
            }
        for (const Pending& p : pending)
            if (p.item.wide && (p.item.status == TrustItemStatus::New || p.item.status == TrustItemStatus::Changed))
                st.needsDecision = !st.trusted;
        if (idMismatch && !st.trusted && !pending.empty()) st.needsDecision = true;
    }
    for (Pending& p : pending) st.items.push_back(std::move(p.item));
    st.problems = std::move(problems);
    return b;
}

// The hashes a grant records: every item that exists.
Json hashes_of(const ProjectTrustStatus& st) {
    Json h = Json::object();
    for (const TrustItem& it : st.items)
        if (!it.sha256.empty()) h[record_key(it)] = it.sha256;
    return h;
}

Result<void> keep_damaged(const std::string& file) {
    std::error_code ec;
    const stdfs::path p = fs::path_from_utf8(file);
    if (!stdfs::exists(p, ec)) return {};
    const std::string bad = file + ".bad";
    fs::replace_file(fs::os_path(p), fs::os_path(fs::path_from_utf8(bad)), ec);
    if (ec)
        return make_error(
            "Cannot keep the damaged trust record as " + bad + ": " + ec.message() + ", so nothing was changed",
            "Close what holds " + file + " open, or move it away yourself, then trust the project again.");
    FA_WARN("trust", "the damaged trust record was kept as {} and a new one is written", bad);
    return {};
}

}  // namespace

const char* trust_mode_name(TrustMode m) { return m == TrustMode::Folder ? "folder" : "version"; }
const char* trust_kind_name(TrustItemKind k) {
    switch (k) {
        case TrustItemKind::Plugin: return "plugin";
        case TrustItemKind::Tool: return "tool";
        case TrustItemKind::Test: return "test";
        case TrustItemKind::PluginsSection: return "pluginsSection";
        case TrustItemKind::Module: return "module";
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
    Json itemList = Json::array();
    for (const TrustItem& it : this->items) {
        Json caps = Json::array();
        for (const std::string& c : it.declaredCapabilities) caps.push_back(c);
        Json item = Json::object({{"kind", trust_kind_name(it.kind)},
                                  {"name", it.name},
                                  {"path", it.path},
                                  {"outsideProject", it.outsideProject},
                                  {"sha256", it.sha256},
                                  {"declaredCapabilities", caps},
                                  {"capabilitiesSource", it.capabilitiesSource},
                                  {"wide", it.wide},
                                  {"status", trust_status_name(it.status)}});
        if (it.kind == TrustItemKind::Module) item["importedBy"] = Json(it.importedBy);
        itemList.push_back(std::move(item));
    }
    Json out = Json::object({{"trusted", trusted},
                             {"mode", trust_mode_name(mode)},
                             {"recorded", recorded},
                             {"inRecord", inRecord},
                             {"source", source},
                             {"when", when},
                             {"projectKey", projectKey},
                             {"needsDecision", needsDecision},
                             {"incomplete", incomplete},
                             {"items", itemList},
                             {"changes", Json(changes)},
                             {"howToTrust", howToTrust},
                             {"problems", Json(problems)}});
    return out;
}

std::string project_trust_key(const stdfs::path& projectDir) { return to_key(projectDir); }

std::string project_trust_id(const stdfs::path& projectDir) { return project_id(projectDir); }
std::string project_canonical_folder(const stdfs::path& projectDir) { return canonical_folder(projectDir); }

std::string project_trust_file() { return record_place(nullptr, nullptr).file; }

void set_trusted_projects_env_honoured(bool honoured) { g_envHonoured.store(honoured); }
bool trusted_projects_env_honoured() { return g_envHonoured.load(); }
void set_trust_file_env_honoured(bool honoured) { g_fileEnvHonoured.store(honoured); }
bool trust_file_env_honoured() { return g_fileEnvHonoured.load(); }

void drop_trusted_projects_env() {
    g_envHonoured.store(false);
    g_fileEnvHonoured.store(false);
#ifdef _WIN32
    // An empty value removes it, for this process and its children.
    _wputenv_s(L"FACTORIA_TRUSTED_PROJECTS", L"");
    _wputenv_s(L"FACTORIA_PROJECT_TRUST_FILE", L"");
#else
    unsetenv(kEnvTrusted);
    unsetenv(kEnvFile);
#endif
}

void set_project_trust_cache_settle_for_test(double seconds) {
    g_settleNs.store(seconds < 0 ? -1 : static_cast<std::int64_t>(std::min(seconds, 3600.0) * 1e9));
}

std::uint64_t project_trust_files_hashed_for_test() { return g_filesHashed.load(); }

void set_project_trust_file_for_test(const std::string& path) {
    std::lock_guard<std::mutex> lock(g_mutex);
    g_testFile = path;
}

ProjectTrustStatus project_trust_status(const stdfs::path& projectDir, const std::string& platform) {
    return build_status(projectDir, platform, false).status;
}

ProjectTrustStatus project_trust_status(const stdfs::path& projectDir, const std::string& platform,
                                        const ProjectTrustOptions& options) {
    const OptionsScope scope(options);
    ProjectTrustStatus st = build_status(projectDir, platform, false).status;
    if (cancelled()) {  // whatever it read is partial: never shown as a verdict
        st.cancelled = true;
        st.trusted = false;
        st.needsDecision = false;
    }
    return st;
}

bool project_trusted(const stdfs::path& projectDir, const std::string& platform) {
    std::map<std::string, std::string> pins;
    std::map<std::string, std::string>* const before = t_pins;
    t_pins = &pins;
    bool trusted = false;
    try {
        trusted = build_status(projectDir, platform, true).status.trusted;
    } catch (...) {
        t_pins = before;
        throw;
    }
    t_pins = before;
    const std::string key = to_key(projectDir);
    std::lock_guard<std::mutex> lock(g_mutex);
    if (trusted && !pins.empty()) {
        if (g_pins.size() > 64) g_pins.clear();  // bounded: a process that walks many projects starts again
        g_pins[key] = std::move(pins);
    } else {
        g_pins.erase(key);
    }
    return trusted;
}

bool project_in_trust_record(const stdfs::path& projectDir, const std::string& platform) {
    return build_status(projectDir, platform, true).status.inRecord;
}

bool plugin_library_unchanged(const stdfs::path& projectDir, const stdfs::path& file, std::string& why) {
    std::string expected;
    {
        std::lock_guard<std::mutex> lock(g_mutex);
        const auto project = g_pins.find(to_key(projectDir));
        if (project == g_pins.end()) return true;
        const auto it = project->second.find(to_key(file));
        if (it == project->second.end()) return true;
        expected = it->second;
    }
    auto now = sha256_file_hex(file);
    if (!now) {
        why = "the plugin library " + fs::path_to_utf8(file) + " cannot be read to check it against the trust check (" +
              now.error().message + "), so it was not opened";
        return false;
    }
    if (*now != expected) {
        why = "the plugin library " + fs::path_to_utf8(file) +
              " changed after the project was checked for trust (it is not the file whose SHA-256 was accepted), so it "
              "was not opened. Start again: if you did not change it, look at what did; then trust the project again";
        return false;
    }
    return true;
}

void apply_project_trust(EngineConfig& cfg, const std::string& projectDir) {
    cfg.projectTrusted = [projectDir] { return project_trusted(fs::path_from_utf8(projectDir)); };
    cfg.pluginLibraryUnchanged = [projectDir](const std::string& file, std::string& why) {
        return plugin_library_unchanged(fs::path_from_utf8(projectDir), fs::path_from_utf8(file), why);
    };
}

Result<void> grant_project_trust(const stdfs::path& projectDir, TrustMode mode, const ProjectTrustStatus* reviewed) {
    std::error_code ec;
    if (!stdfs::is_directory(projectDir, ec))
        return make_error("Cannot trust '" + fs::path_to_utf8(projectDir) + "': it is not a folder",
                          "Pass the project folder, the one that holds factoria.json.");
    Built built = build_status(projectDir, {}, false);
    const ProjectTrustStatus& now = built.status;
    const std::string file = built.place.file;
    if (!built.place.usable || file.empty())
        return make_error("Cannot keep the trust: " +
                              (built.place.why.empty() ? "no place for the record" : built.place.why),
                          "Fix that, then trust the project again.");
    if (mode == TrustMode::Folder && project_id(projectDir).empty())
        return make_error("Cannot trust the folder '" + fs::path_to_utf8(projectDir) +
                              "': its factoria.json has no \"id\", and a folder trust is kept with the project id so "
                              "that another project put in the same place is asked about again",
                          "Add an \"id\" to factoria.json (a reverse domain name such as \"com.studio.game\"), then "
                          "trust the folder again; or trust this version.");
    if (mode == TrustMode::Version) {
        if (now.incomplete)  // what a scan cannot follow, or a file it cannot read, cannot be accepted by hash
            return make_error("This project cannot be trusted by version: " +
                                  (built.whyIncomplete.empty() ? std::string("it could not be read completely")
                                                               : built.whyIncomplete),
                              "Trust it by folder (`factoria trust --folder`) if it is your own project.");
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
    ShareWaitCap cap(kLockWaitSeconds);
    ShareLock lock(share_env(), folder.empty() ? stdfs::path(".") : folder, -1, kLockFile);
    if (!lock.held())
        return make_error(
            "Cannot keep the trust: " + lock.error(),
            "Try again in a few seconds. A lock left by a program that crashed expires after about 10 s.");
    Record rec = read_record(file);
    if (!rec.problem.empty()) {
        if (auto kept = keep_damaged(file); !kept) return kept;
        rec.projects = Json::object();
    }
    Json entry = Json::object();
    entry["mode"] = trust_mode_name(mode);
    entry["when"] = iso_utc_ms(unix_time_ms_now());
    if (mode == TrustMode::Version) entry["hashes"] = hashes_of(now);
    if (mode == TrustMode::Folder) entry["projectId"] = project_id(projectDir);
    drop_gone(rec.projects);
    rec.projects[now.projectKey] = std::move(entry);
    return write_record(file, rec.projects);
}

Result<void> forget_project_trust(const stdfs::path& projectDir) {
    const Place place = record_place(&projectDir, nullptr);
    const std::string file = place.file;
    std::error_code ec;
    if (!place.usable || file.empty() || !stdfs::exists(fs::path_from_utf8(file), ec)) return {};
    const stdfs::path folder = fs::path_from_utf8(file).parent_path();
    ShareWaitCap cap(kLockWaitSeconds);
    ShareLock lock(share_env(), folder.empty() ? stdfs::path(".") : folder, -1, kLockFile);
    if (!lock.held())
        return make_error(
            "Cannot change the trust: " + lock.error(),
            "Try again in a few seconds. A lock left by a program that crashed expires after about 10 s.");
    Record rec = read_record(file);
    if (!rec.problem.empty() || !rec.projects.is_object() || rec.projects.erase(to_key(projectDir)) == 0) return {};
    drop_gone(rec.projects);
    return write_record(file, rec.projects);
}

void trust_created_project(const stdfs::path& projectDir) {
    if (auto r = grant_project_trust(projectDir, TrustMode::Folder); !r)
        FA_WARN("trust", "the new project {} is not trusted yet: {}", fs::path_to_utf8(projectDir),
                r.error().to_string());
}

bool trust_project_created_by_command(const stdfs::path& projectDir) {
    // A person only: a granted capability (an AI's WriteAnywhere) is not the person who said "trust it". A project's tool
    // run by a person is the User too (and may hold writeAnywhere), so the call must also be the outermost command of
    // this thread: the CLI's `factoria call`, the editor's console, never a command another command or a script calls. A test
    // that `factoria test` or the debug adapter runs calls at depth 1, so script_code_running() (the script system raises it
    // around every command its code calls) refuses that one.
    if (command_caller() != CommandCaller::User || command_call_depth() > 1 || script_code_running()) return false;
    std::error_code ec;
    const stdfs::path abs = stdfs::absolute(projectDir, ec);
    const stdfs::path parent = (ec ? projectDir : abs).parent_path();
    if (const std::string root = find_project_root(fs::path_to_utf8(parent)); !root.empty())
        if (!project_in_trust_record(fs::path_from_utf8(root)))
            return false;  // made inside a project the user never accepted (nothing to gate is not an acceptance)
    trust_created_project(projectDir);
    return true;
}

// --- the static scans -----------------------------------------------------------------------------------------------

namespace {

bool ident_char(char c) {
    return tooling_detail::js_ident_char(c) || c == '$' || c == '\\' || static_cast<unsigned char>(c) >= 0x80;
}

bool ident_before(const std::string& s, std::size_t pos) {
    return pos > 0 && (tooling_detail::js_ident_char(s[pos - 1]) || s[pos - 1] == '$');
}

// The length of the UTF-8 sequence at s[i] that JavaScript treats as white space or a line terminator beyond ASCII: U+00A0,
// U+1680, U+2000-U+200A, U+2028, U+2029, U+202F, U+205F, U+3000 and the byte order mark U+FEFF. 0 when there is none.
std::size_t unicode_blank_len(const std::string& s, std::size_t i) {
    const auto b = [&](std::size_t k) { return i + k < s.size() ? static_cast<unsigned char>(s[i + k]) : 0; };
    switch (b(0)) {
        case 0xC2: return b(1) == 0xA0 ? 2 : 0;
        case 0xE1: return b(1) == 0x9A && b(2) == 0x80 ? 3 : 0;
        case 0xE2:
            if (b(1) == 0x80)
                return (b(2) >= 0x80 && b(2) <= 0x8A) || b(2) == 0xA8 || b(2) == 0xA9 || b(2) == 0xAF ? 3 : 0;
            return b(1) == 0x81 && b(2) == 0x9F ? 3 : 0;
        case 0xE3: return b(1) == 0x80 && b(2) == 0x80 ? 3 : 0;
        case 0xEF: return b(1) == 0xBB && b(2) == 0xBF ? 3 : 0;
        default: return 0;
    }
}

std::size_t skip_blanks(const std::string& s, std::size_t i) {
    while (i < s.size()) {
        if (std::isspace(static_cast<unsigned char>(s[i])))
            ++i;
        else if (const std::size_t u = unicode_blank_len(s, i); u > 0)
            i += u;
        else
            break;
    }
    return i;
}

// The mirror of skip_blanks: the start of the blanks (ASCII or Unicode) that end just before s[b].
std::size_t skip_blanks_back(const std::string& s, std::size_t b) {
    while (b > 0) {
        if (std::isspace(static_cast<unsigned char>(s[b - 1])))
            --b;
        else if (b >= 2 && unicode_blank_len(s, b - 2) == 2)
            b -= 2;
        else if (b >= 3 && unicode_blank_len(s, b - 3) == 3)
            b -= 3;
        else
            break;
    }
    return b;
}

// Where the line that holds s[i] ends: the first line terminator JavaScript knows (\n, \r, U+2028, U+2029) at or after i,
// or the end of the text. A `//` comment stops there, and so does a line whose backslash continues a string.
std::size_t find_line_end(const std::string& s, std::size_t i) {
    for (; i < s.size(); ++i) {
        const unsigned char c = static_cast<unsigned char>(s[i]);
        if (c == '\n' || c == '\r') return i;
        if (c == 0xE2 && i + 2 < s.size() && static_cast<unsigned char>(s[i + 1]) == 0x80 &&
            (static_cast<unsigned char>(s[i + 2]) == 0xA8 || static_cast<unsigned char>(s[i + 2]) == 0xA9))
            return i;
    }
    return s.size();
}

// Blanks and comments (`code` has comments blanked already; the raw source does not).
std::size_t skip_blanks_comments(const std::string& s, std::size_t i) {
    for (;;) {
        i = skip_blanks(s, i);
        if (i + 1 < s.size() && s[i] == '/' && s[i + 1] == '/') {
            i = find_line_end(s, i);
        } else if (i + 1 < s.size() && s[i] == '/' && s[i + 1] == '*') {
            const std::size_t e = s.find("*/", i + 2);
            i = e == std::string::npos ? s.size() : e + 2;
        } else {
            return i;
        }
    }
}

// A string literal at s[i] ('...' or "..."): its text, or nullopt when it is not a plain one (an escape, a line break).
// `templates`: a template literal without a `${...}` (`eval`) is a plain string too.
std::optional<std::string> literal_at(const std::string& s, std::size_t i, std::size_t* end = nullptr,
                                      bool templates = false) {
    if (i >= s.size() || (s[i] != '"' && s[i] != '\'' && !(templates && s[i] == '`'))) return std::nullopt;
    const std::size_t e = s.find(s[i], i + 1);
    if (e == std::string::npos) return std::nullopt;
    std::string text = s.substr(i + 1, e - i - 1);
    if (text.find('\\') != std::string::npos || text.find('\n') != std::string::npos) return std::nullopt;
    if (s[i] == '`' && text.find("${") != std::string::npos) return std::nullopt;
    if (end) *end = e + 1;
    return text;
}

// From s[j], the clause of an import or a re-export up to `from "<spec>"`: names, blanks, comments, braces, commas and `*`.
// The position of the quote, or npos when it is not such a clause.
std::size_t from_clause_quote(const std::string& s, std::size_t j) {
    std::size_t wordStart = std::string::npos, wordEnd = std::string::npos;
    for (std::size_t i = j; i < s.size();) {
        const std::size_t k = skip_blanks_comments(s, i);
        if (k != i) {
            i = k;
            continue;
        }
        const char c = s[i];
        if (c == '"' || c == '\'')
            return wordStart != std::string::npos && wordEnd - wordStart == 4 && s.compare(wordStart, 4, "from") == 0
                       ? i
                       : std::string::npos;
        if (ident_char(c)) {
            if (i == 0 || !ident_char(s[i - 1])) wordStart = i;
            wordEnd = i + 1;
            ++i;
            continue;
        }
        if (c == '{' || c == '}' || c == ',' || c == '*') {
            ++i;
            continue;
        }
        return std::string::npos;
    }
    return std::string::npos;
}

// Every `word` in `s` that stands alone (no name character before or after it).
template <typename F>
void each_word(const std::string& s, std::string_view word, F&& f) {
    for (std::size_t pos = s.find(word); pos != std::string::npos; pos = s.find(word, pos + word.size())) {
        if (ident_before(s, pos)) continue;
        const std::size_t after = pos + word.size();
        if (after < s.size() && tooling_detail::js_ident_char(s[after])) continue;
        f(pos, after);
    }
}

// The source with the comments that are certainly comments blanked (same length, line breaks kept), for the pass over the raw
// source: that pass exists because the masking does not know regular expression literals (`/[/*]/` looks like a comment to
// it), so the masking cannot be trusted to say what is a comment. A comment counts as one only when it starts a line or
// follows code on that line that holds no quote or slash (so no string and no regular expression can be open on it) and the
// line before does not end in a backslash. A line ends at any JavaScript line terminator (\n, \r, U+2028, U+2029). A source
// with a backtick keeps every comment: a quote or a regular expression can hide a template's start from any count of them,
// and a template's text may look like a comment. Any comment that stays in the text is a safe-side flag: a project that
// names `globalThis[k]` there asks for a folder trust.
std::string strip_plain_comments(const std::string& s) {
    if (s.find('`') != std::string::npos) return s;
    std::string out = s;
    bool plainLine = true;  // nothing on this line so far is a quote or a slash
    const std::size_t n = s.size();
    auto blank = [&](std::size_t from, std::size_t to) {
        for (std::size_t k = from; k < to; ++k)
            if (out[k] != '\n' && out[k] != '\r') out[k] = ' ';
    };
    auto break_len = [&](std::size_t i) -> std::size_t {
        if (find_line_end(s, i) != i) return 0;
        return s[i] == '\xE2' ? 3 : 1;
    };
    for (std::size_t i = 0; i < n;) {
        if (const std::size_t len = break_len(i); len > 0) {
            // a `\r\n` pair is one break (judged at its `\n`); a backslash before the break continues a string onto the next line
            // U+2028 and U+2029 end a `//` comment but not a string, so they do not start a plain line
            if (s[i] != '\xE2' && !(s[i] == '\r' && i + 1 < n && s[i + 1] == '\n')) {
                std::size_t back = i;
                if (s[i] == '\n' && back > 0 && s[back - 1] == '\r') --back;
                plainLine = !(back > 0 && s[back - 1] == '\\');
            }
            i += len;
            continue;
        }
        const char c = s[i];
        if (c == '/' && plainLine && i + 1 < n) {
            if (s[i + 1] == '/') {
                const std::size_t e = find_line_end(s, i);
                blank(i, e);
                i = e;
                continue;
            }
            if (s[i + 1] == '*') {
                if (const std::size_t e = s.find("*/", i + 2); e != std::string::npos) {
                    blank(i, e + 2);
                    i = e + 2;
                    continue;
                }
            }
        }
        if (c == '\'' || c == '"' || c == '/') plainLine = false;
        ++i;
    }
    return out;
}

// Whether the file declares `name` itself (const/let/var/function/class name), so that `name[...]` in it is the program's own
// variable, not the browser's or Node's global: `var self = this; self[key] = v`. A declaration whose initializer names the
// global object (`const self = window`) is not one.
bool declares_name(const std::string& s, std::string_view name) {
    bool declared = false;
    each_word(s, name, [&](std::size_t pos, std::size_t after) {
        if (declared) return;
        std::size_t b = pos;
        b = skip_blanks_back(s, b);
        std::size_t w = b;
        while (w > 0 && tooling_detail::js_ident_char(s[w - 1])) --w;
        const std::string_view kw = std::string_view(s).substr(w, b - w);
        if (w == b || (w > 0 && (s[w - 1] == '$' || s[w - 1] == '.'))) return;
        if (kw != "const" && kw != "let" && kw != "var" && kw != "function" && kw != "class") return;
        const std::size_t n = skip_blanks_comments(s, after);
        if (n < s.size() && s[n] == '=' && !(n + 1 < s.size() && s[n + 1] == '=')) {
            std::size_t e = s.find_first_of(";\n", n);
            if (e == std::string::npos) e = s.size();
            const std::string init = s.substr(n + 1, e - n - 1);
            for (const char* g : {"globalThis", "window", "self", "global"}) {
                bool names = false;
                each_word(init, g, [&](std::size_t, std::size_t) { names = true; });
                if (names) return;
            }
        }
        declared = true;
    });
    return declared;
}

// The names the global object can be asked for that build code or reach the global object: a name built at run time whose
// fixed beginning can still spell one of them is flagged; a beginning no such name has (`on` + type) is not.
bool begins_dangerous_name(std::string_view prefix) {
    if (prefix.empty()) return true;
    for (std::string_view name :
         {"eval", "Function", "constructor", "globalThis", "window", "self", "global", "Reflect", "Object", "require",
          "process", "import", "__proto__", "prototype", "AsyncFunction", "GeneratorFunction"})
        if (name.substr(0, prefix.size()) == prefix) return true;
    return false;
}

// `this[<inner>]` where the name is built from a fixed beginning and a variable part (`on${type}`, 'on' + type): not a way
// to the global object when that beginning cannot start such a name. `inner` is trimmed; `at` is where it starts in `s`.
bool built_name_is_harmless(const std::string& s, std::string_view inner, std::size_t at) {
    if (inner.size() < 2) return false;
    // `,` `?` `||` `&&` `??` make the name the value of another expression (this['on' + x, 'ev' + 'al']): its beginning says nothing
    if (inner.find_first_of(",?|&") != std::string_view::npos) return false;
    if (inner.front() == '`') {
        if (inner.back() != '`') return false;
        const std::size_t cut = inner.find("${");
        if (cut == std::string_view::npos || inner.substr(1, cut - 1).find('\\') != std::string_view::npos)
            return false;
        return !begins_dangerous_name(inner.substr(1, cut - 1));
    }
    if (inner.front() == '"' || inner.front() == '\'') {
        std::size_t end = 0;
        const auto lit = literal_at(s, at, &end);
        if (!lit) return false;
        const std::size_t plus = skip_blanks(s, end);
        return plus < s.size() && s[plus] == '+' && !begins_dangerous_name(*lit);
    }
    return false;
}

// Whether `s` reaches the function constructors or the global object in a way that can build code from text, which no scan
// of the source can follow: `.constructor` used as a value or called ("[].constructor.constructor(src)",
// "(async () => {}).constructor", x["constructor"]), and the global object indexed by a name that is not one plain string
// ("globalThis['ev' + 'al']", "globalThis[k]"), or handed around as a value (Reflect.get(globalThis, k)). `this[...]` counts
// when its index is more than a plain name or number (this[k] is a property of an object, never the global one in a module,
// which is strict). Best effort: a first filter, never a guarantee. `code` is false for the raw source (a comment may then
// match: a project that mentions these in a comment asks for a folder trust), which leaves `this[...]` out. `bare` is the
// source with comments, strings and templates blanked (same length): where the file declares `self` or `global` is read there.
bool may_build_code(const std::string& s, bool code, const std::string& bare) {
    auto blanks = [&](std::size_t i) { return skip_blanks_comments(s, i); };
    for (std::size_t pos = s.find("constructor"); pos != std::string::npos; pos = s.find("constructor", pos + 11)) {
        const std::size_t after = pos + 11;
        if (after < s.size() && tooling_detail::js_ident_char(s[after])) continue;
        if (ident_before(s, pos)) continue;
        // a name written as a string: x["constructor"], Reflect.get(x, 'constructor'). A name that is only compared
        // (k === 'constructor') or a key ({'constructor': 1}) is not a way to reach it.
        if (pos > 0 && (s[pos - 1] == '"' || s[pos - 1] == '\'') && after < s.size() && s[after] == s[pos - 1]) {
            std::size_t before = pos - 1;
            before = skip_blanks_back(s, before);
            const std::size_t next = blanks(after + 1);
            const bool opens = before > 0 && std::strchr("[,(", s[before - 1]) != nullptr;
            const bool closes = next < s.size() && std::strchr("]),", s[next]) != nullptr;
            if (opens && closes) return true;
            continue;
        }
        std::size_t b = pos;
        b = skip_blanks_back(s, b);
        if (b == 0 || s[b - 1] != '.' || (b > 2 && s[b - 2] == '.' && s[b - 3] == '.'))
            continue;  // not a member access
        // what it is a member of: a name or an element (x.constructor, a[0].constructor) is read as a value below; a
        // parenthesised expression ((async () => {}).constructor) hands out a function constructor
        std::size_t r = b - 1;
        r = skip_blanks_back(s, r);
        const char receiver = r > 0 ? s[r - 1] : '\0';
        const bool onValue = tooling_detail::js_ident_char(receiver) || receiver == '$' || receiver == ']';
        const std::size_t n = blanks(after);
        if (n >= s.size()) return !onValue;
        const char c = s[n];
        if (c == '(' || c == '`' || c == '[') {
            // called, or indexed: but `new this.constructor(...)` makes another of an object's own kind
            std::size_t w = r;
            while (w > 0 && tooling_detail::js_ident_char(s[w - 1])) --w;
            const bool ownKind = c == '(' && s.compare(w, r - w, "this") == 0 && [&] {
                std::size_t k = w;
                k = skip_blanks_back(s, k);
                return k >= 3 && s.compare(k - 3, 3, "new") == 0 && (k == 3 || !ident_before(s, k - 3));
            }();
            if (!ownKind) return true;
            continue;
        }
        if (c == '?' && blanks(n + 1) < s.size() && s[blanks(n + 1)] == '.') {
            const std::size_t m = blanks(n + 1);
            if (blanks(m + 1) < s.size() && s[blanks(m + 1)] == '(') return true;  // x.constructor?.(src)
            continue;
        }
        if (c == '.') {
            const std::size_t m = blanks(n + 1);
            if (s.compare(m, 11, "constructor") == 0) return true;  // x.constructor.constructor
            for (const char* call : {"call", "apply", "bind"}) {
                const std::size_t len = std::strlen(call);
                if (s.compare(m, len, call) == 0 && blanks(m + len) < s.size() && s[blanks(m + len)] == '(')
                    return true;  // x.constructor.call(null, src)
            }
            continue;
        }
        // kept as a value: `;`, `)`, `,`, `]`, `}`. Of a name that is a read of a property (a.constructor === B); of a
        // parenthesised expression it is a function constructor taken in hand (const F = (async () => {}).constructor)
        if (std::strchr(");,]}", c) != nullptr && !onValue) return true;
    }
    for (const char* w : {"globalThis", "window", "self", "global"}) {
        bool flagged = false;
        // `self` and `global` are ordinary names when the file declares them (`var self = this`)
        if ((std::strcmp(w, "self") == 0 || std::strcmp(w, "global") == 0) && declares_name(bare, w)) continue;
        each_word(s, w, [&](std::size_t pos, std::size_t after) {
            if (flagged) return;
            std::size_t b = pos;
            b = skip_blanks_back(s, b);
            if (b > 0 && s[b - 1] == '.') return;  // a property of something else (obj.self)
            std::size_t n = blanks(after);
            if (n + 1 < s.size() && s[n] == '?' && s[n + 1] == '.') n = blanks(n + 2);
            if (n >= s.size()) return;
            if (s[n] == '[') {
                const std::size_t k = blanks(n + 1);
                std::size_t end = 0;
                if (literal_at(s, k, &end, true)) {
                    const std::size_t e = blanks(end);
                    if (e < s.size() && s[e] == ']') return;  // one plain string: its name is read as a word
                }
                flagged = true;
            }
        });
        if (flagged) return true;
    }
    // the global object handed around as a value: Reflect.get(globalThis, k), const g = globalThis; g[k]
    {
        bool flagged = false;
        each_word(s, "globalThis", [&](std::size_t pos, std::size_t after) {
            const std::size_t b = skip_blanks_back(s, pos);
            if (b > 0 && s[b - 1] == '.') return;
            if (b >= 6 && s.compare(b - 6, 6, "typeof") == 0 && (b == 6 || !ident_before(s, b - 6)))
                return;  // typeof globalThis: a name test, no access
            const std::size_t n = blanks(after);
            if (n >= s.size() || s[n] == '.' || s[n] == '[' || (s[n] == '?' && n + 1 < s.size() && s[n + 1] == '.'))
                return;
            flagged = true;
        });
        if (flagged) return true;
    }
    if (code) {
        bool flagged = false;
        each_word(s, "this", [&](std::size_t, std::size_t after) {
            const std::size_t n = blanks(after);
            if (n >= s.size() || s[n] != '[') return;
            const std::size_t close = s.find(']', n + 1);
            if (close == std::string::npos) {
                flagged = true;
                return;
            }
            // A name or an index (this[i + 1], this.items[this.n - 1]) or one plain string (this['x']) is a property
            // of an object; a name built from text ('ev' + 'al', a template, a call) is what a scan cannot follow.
            const std::string_view inner = trim(std::string_view(s).substr(n + 1, close - n - 1));
            std::size_t end = 0;
            const std::size_t innerAt = static_cast<std::size_t>(inner.data() - s.data());
            const bool oneString = literal_at(s, innerAt, &end, true).has_value() && end == innerAt + inner.size();
            const bool builds = inner.find_first_of("'\"`(") != std::string_view::npos;
            if (inner.empty() || (builds && !oneString && !built_name_is_harmless(s, inner, innerAt))) flagged = true;
        });
        if (flagged) return true;
    }
    return false;
}

}  // namespace

ImportScan scan_imports(const std::string& source) {
    ImportScan out;
    const tooling_detail::Masked m = tooling_detail::mask_source(source);
    auto add = [&](const std::string& spec) {
        if (std::find(out.specifiers.begin(), out.specifiers.end(), spec) == out.specifiers.end())
            out.specifiers.push_back(spec);
    };
    // Twice: over the source with comments blanked (where `bare` tells code from strings), and over the raw source, so a
    // regular expression the masking takes for a comment or a string cannot hide an import. A name found in a comment or a
    // string is only listed (one more file hashed); an import in code that cannot be read makes the scan opaque.
    for (int pass = 0; pass < 2; ++pass) {
        const std::string& s = pass == 0 ? m.code : source;
        each_word(s, "import", [&](std::size_t pos, std::size_t after) {
            const bool code = pass == 0 && m.bare.compare(pos, 6, "import") == 0;  // not inside a string or a template
            std::size_t b = pos;
            b = skip_blanks_back(s, b);
            if (b > 0 && s[b - 1] == '.' && !(b > 2 && s[b - 2] == '.' && s[b - 3] == '.')) return;  // obj.import
            const std::size_t j = pass == 0 ? skip_blanks(s, after) : skip_blanks_comments(s, after);
            if (j >= s.size()) return;
            if (s[j] == '(') {  // import(...)
                std::size_t end = 0;
                const std::size_t k = pass == 0 ? skip_blanks(s, j + 1) : skip_blanks_comments(s, j + 1);
                if (auto lit = literal_at(s, k, &end)) {
                    const std::size_t e = pass == 0 ? skip_blanks(s, end) : skip_blanks_comments(s, end);
                    if (e < s.size() && (s[e] == ')' || s[e] == ',')) {
                        add(*lit);
                        return;
                    }
                }
                out.opaque = true;  // import(variable), import(`template`), import("a" + b)
                return;
            }
            if (s[j] == '.' || s[j] == ':') return;  // import.meta; a key named import
            // A specifier this scan cannot decode ("\x2e/lib.js", a line break) is opaque in either pass, in code or not:
            // the runtime decodes it, so it may name any module.
            if (s[j] == '"' || s[j] == '\'') {  // import "./side-effect.js"
                if (auto lit = literal_at(s, j))
                    add(*lit);
                else
                    out.opaque = true;
                return;
            }
            if (const std::size_t q = from_clause_quote(s, j); q != std::string::npos) {
                if (auto lit = literal_at(s, q))
                    add(*lit);
                else
                    out.opaque = true;
                return;
            }
            if (code) out.opaque = true;  // an import in code this scan cannot read
        });
        each_word(s, "export", [&](std::size_t, std::size_t after) {
            const std::size_t j = pass == 0 ? skip_blanks(s, after) : skip_blanks_comments(s, after);
            if (j >= s.size() || (s[j] != '*' && s[j] != '{')) return;
            if (const std::size_t q = from_clause_quote(s, j); q != std::string::npos) {
                if (auto lit = literal_at(s, q))
                    add(*lit);
                else
                    out.opaque = true;  // export * from "\x2e/lib.js"
            }
        });
        // Code that is compiled at run time can import anything.
        for (const char* w : {"eval", "Function"})
            each_word(s, w, [&](std::size_t, std::size_t) {
                if (pass == 0) out.opaque = true;  // in code or in a string (globalThis["eval"])
            });
    }
    // Function constructors and the global object reached by a name that is built at run time.
    if (may_build_code(m.code, true, m.bare) || may_build_code(strip_plain_comments(source), false, m.bare))
        out.opaque = true;
    // A raw-source eval( or Function( the masking hid (a regular expression read as a comment).
    for (const char* w : {"eval", "Function"})
        each_word(source, w, [&](std::size_t, std::size_t after) {
            const std::size_t j = skip_blanks(source, after);
            if (j < source.size() && (source[j] == '(' || source[j] == ')' || source[j] == ',' || source[j] == ']'))
                out.opaque = true;
        });
    return out;
}

bool tooling_detail::library_folder_matches(const std::optional<std::string>& libraryFolder,
                                            const std::string& folder) {
    if (!libraryFolder) return false;
#if defined(_WIN32) || defined(__APPLE__)
    return to_lower(*libraryFolder) == to_lower(folder);
#else
    return *libraryFolder == folder;
#endif
}

}  // namespace fa
