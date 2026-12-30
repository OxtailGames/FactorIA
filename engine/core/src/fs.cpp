#include "fa/core/fs.h"

#include <algorithm>
#include <atomic>
#include <cctype>
#include <cerrno>
#include <chrono>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <exception>
#include <fstream>
#include <iterator>
#include <map>
#include <mutex>
#include <optional>
#include <random>
#include <string>
#include <system_error>
#include <thread>
#include <type_traits>
#include <unordered_map>
#include <vector>
#include <utility>

#ifdef _WIN32
#include <process.h>
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#else
#include <fcntl.h>
#include <sys/stat.h>
#include <unistd.h>
#endif
#ifdef __APPLE__
#include <TargetConditionals.h>
#endif

#include "fa/core/load_trace.h"
#include "fa/core/pack.h"
#include "fa/core/strings.h"
#include "fa/core/utf8.h"
#include "fs_internal.h"

namespace stdfs = std::filesystem;

namespace fa::fs {

std::atomic<detail::Overlay*> detail::g_overlay{nullptr};

namespace {

// What the memory overlay says about `normalized`: Kind::None without one, for the price of one atomic load.
detail::Overlay::Hit overlay_find(const std::string& normalized) {
    const detail::Overlay* o = detail::g_overlay.load(std::memory_order_acquire);
    if (!o || is_absolute(normalized)) return {};
    return o->find(normalized);
}
using OverlayKind = detail::Overlay::Kind;

// The overlay answers for this path: what was read ahead of the files below it no longer counts.
bool overlaid(const std::string& normalized) {
    const OverlayKind kind = overlay_find(normalized).kind;
    return kind == OverlayKind::File || kind == OverlayKind::Deleted;
}

struct FsState {
    std::mutex mutex;
    stdfs::path root;
    stdfs::path userDir;
    bool rootSet = false;
    bool userDirSet = false;
    stdfs::path cacheDir;
    bool cacheDirSet = false;
    stdfs::path exportDir;
    bool exportDirSet = false;
    std::shared_ptr<const PackReader> pack;           // mount_pack
    std::function<void(const Error&)> tamperHandler;  // set_pack_tamper_handler
    struct Warm {
        std::shared_ptr<const std::vector<std::uint8_t>> bytes;  // shared with the FileViews read_view gave out
        std::int64_t modified = 0;
    };
    std::map<std::string, Warm> warm;  // warm(): files read ahead of time, keyed by normalized path
    std::uint64_t diskReads = 0;
};

FsState& state() {
    static FsState s;
    return s;
}

// The mounted pack when `normalized` (already normalized) is a project-relative path it answers for, else null.
std::shared_ptr<const PackReader> pack_for(const std::string& normalized) {
    if (is_absolute(normalized)) return nullptr;
    std::lock_guard<std::mutex> lock(state().mutex);
    return state().pack;
}

// A read of the mounted pack that failed because a block was changed: tells the handler (set_pack_tamper_handler), which
// may end the process, and hands the result back. Called with no lock held.
template <class T>
Result<T> report_tamper(Result<T> r) {
    if (r.ok() || pack_error_kind(r.error()) != PackErrorKind::Tampered) return r;
    std::function<void(const Error&)> handler;
    {
        std::lock_guard<std::mutex> lock(state().mutex);
        handler = state().tamperHandler;
    }
    if (handler) handler(r.error());
    return r;
}

// ---- Windows file rules (docs: fs.h, "Windows file rules") ----------------------------------------------------------
// -1: not decided yet (read the environment on first use), 0: off, 1: on. Windows is always "on" and emulates nothing.
std::atomic<int> g_emulate{-1};

// Unused on Windows, which never emulates the rules (GCC/MinGW -Wunused-function).
[[maybe_unused]] bool env_flag(const char* name, bool& value) {
    const char* v = std::getenv(name);
    if (!v || !*v) return false;
    std::string s = to_lower(v);
    value = !(s == "0" || s == "false" || s == "off" || s == "no");
    return true;
}

// True when this process emulates the Windows rules (never on Windows itself). One relaxed atomic load once decided.
inline bool emulating() {
#ifdef _WIN32
    return false;
#else
    int v = g_emulate.load(std::memory_order_relaxed);
    if (v >= 0) return v == 1;
    bool on = false;
    if (!env_flag("FA_FS_WINDOWS_RULES", on)) env_flag("FA_FS_WINDOWS_RULES_DEFAULT", on);
    int expected = -1;
    g_emulate.compare_exchange_strong(expected, on ? 1 : 0);  // a set_windows_rules that raced us wins
    return g_emulate.load(std::memory_order_relaxed) == 1;
#endif
}

// The files open for reading through ReadStream or a fa::PackReader, by registry key. Only used while emulating.
struct Holders {
    int all = 0;  // every open handle: a replace (MoveFileExW onto the file) fails while there is one
    int noDelete =
        0;  // the handles that do not let others delete the file (a std::ifstream, a mapped pack): a delete fails
    std::uint64_t generation = 0;  // which file at that path the handles are open on (forget_deleted)
};
struct OpenFiles {
    std::mutex mutex;
    std::unordered_map<std::string, Holders> counts;
    std::uint64_t lastGeneration = 0;
};
OpenFiles& open_files() {
    static OpenFiles o;
    return o;
}

// Windows paths are case-insensitive: so is the key. Symlinks and relative forms are resolved so that two spellings of
// one file meet.
std::string registry_key(const stdfs::path& p) {
    std::error_code ec;
    stdfs::path abs = stdfs::absolute(p, ec);
    if (ec) abs = p;
    stdfs::path canon = stdfs::weakly_canonical(abs, ec);
    std::string key = (ec ? abs.lexically_normal() : canon).generic_string();
    for (char& c : key) c = char(std::tolower(static_cast<unsigned char>(c)));
    return key;
}

class RulesCategory : public std::error_category {
public:
    const char* name() const noexcept override { return "windows-file-rules"; }
    std::string message(int) const override {
        return "The process cannot access the file because it is being used by another process (Windows file rules)";
    }
};
const RulesCategory& rules_category() {
    static const RulesCategory c;
    return c;
}
constexpr int kErrorSharingViolation = 32;  // ERROR_SHARING_VIOLATION

enum class Change { Delete, Replace };
// The error a Windows delete or replace of `p` gives while the process holds it open, or of a folder with such a file
// inside it; empty when nothing holds it or the rules are not emulated. A delete fails only for a handle that did not
// share delete (a std::ifstream, a mapped pack); MSVC's remove deletes a file open with FILE_SHARE_DELETE (an unmapped
// pack) at once, with POSIX semantics. A replace (MoveFileExW onto the file) fails for any open handle.
std::error_code open_conflict(const stdfs::path& p, Change change) {
    if (!emulating()) return {};
    OpenFiles& o = open_files();
    std::lock_guard<std::mutex> lock(o.mutex);
    if (o.counts.empty()) return {};
    auto blocks = [change](const Holders& h) { return change == Change::Replace ? h.all > 0 : h.noDelete > 0; };
    const std::string key = registry_key(p);
    if (auto it = o.counts.find(key); it != o.counts.end() && blocks(it->second))
        return {kErrorSharingViolation, rules_category()};
    const std::string below = key + "/";
    for (const auto& [openKey, h] : o.counts)
        if (openKey.compare(0, below.size(), below) == 0 && blocks(h))
            return {kErrorSharingViolation, rules_category()};
    return {};
}

// A delete that went through with handles open on the file (all of them shared delete: an unmapped pack) leaves those
// handles on a file that has no name any more, as MSVC's remove does with POSIX semantics: the path is free for a new
// file, which they do not hold. Forget them; their unregister finds another generation (or none) and does nothing.
void forget_deleted(const stdfs::path& p) {
    if (!emulating()) return;
    OpenFiles& o = open_files();
    std::lock_guard<std::mutex> lock(o.mutex);
    if (o.counts.empty()) return;
    const std::string key = registry_key(p);
    const std::string below = key + "/";
    for (auto it = o.counts.begin(); it != o.counts.end();) {
        const bool under = it->first == key || it->first.compare(0, below.size(), below) == 0;
        it = under && it->second.noDelete <= 0 ? o.counts.erase(it) : std::next(it);
    }
}

// The registration of one more handle on `key` (the lock held): the token register_open_file returns.
std::string add_holder(OpenFiles& o, const std::string& key, bool sharesDelete) {
    Holders& h = o.counts[key];
    if (h.all <= 0) h.generation = ++o.lastGeneration;
    ++h.all;
    if (!sharesDelete) ++h.noDelete;
    return key + '\n' + std::to_string(h.generation);
}

std::atomic<std::uint64_t> gSharingRetries{0};

void retry_pause(int attempt) {
    gSharingRetries.fetch_add(1, std::memory_order_relaxed);
    std::this_thread::sleep_for(std::chrono::milliseconds(attempt < 10 ? 1 : 10));
}

bool use_assets(const std::string& normalized) {
#ifdef __ANDROID__
    return !is_absolute(normalized);
#else
    (void)normalized;
    return false;
#endif
}

std::string to_generic(const stdfs::path& p) { return p.generic_string(); }

Error not_found_error(std::string_view requested, const stdfs::path& resolved) {
    std::string hint = is_absolute(requested)
                           ? "No file exists at that absolute path."
                           : "Paths are relative to the project root (" + to_generic(project_root()) + ").";
    // Suggest a similarly named file from the same directory.
    std::error_code ec;
    stdfs::path dir = resolved.parent_path();
    if (stdfs::is_directory(dir, ec)) {
        std::vector<std::string> names;
        for (auto& entry : stdfs::directory_iterator(dir, ec)) names.push_back(entry.path().filename().string());
        std::sort(names.begin(), names.end());
        std::string match = closest_match(resolved.filename().string(), names);
        if (!match.empty())
            hint = "Did you mean '" + to_generic(stdfs::path(std::string(parent(requested))) / match) + "'? " + hint;
    } else {
        hint += " The directory '" + to_generic(dir) + "' does not exist.";
    }
    return make_error("File not found: '" + std::string(requested) + "'", hint);
}

}  // namespace

Result<void> mount_pack(const stdfs::path& packFile) { return mount_pack(packFile, PackOpenOptions{}); }

Result<void> mount_pack(const stdfs::path& packFile, const PackOpenOptions& options) {
    auto opened = PackReader::open(packFile, options);
    if (!opened.ok()) return opened.error();
    std::lock_guard<std::mutex> lock(state().mutex);
    state().pack = std::move(opened.value());
    return {};
}

Result<void> mount_pack(std::shared_ptr<const PackReader> pack) {
    if (!pack) return make_error("mount_pack: no pack to mount", "Open it with PackReader::open first.");
    std::lock_guard<std::mutex> lock(state().mutex);
    state().pack = std::move(pack);
    return {};
}

void set_pack_tamper_handler(std::function<void(const Error&)> handler) {
    std::lock_guard<std::mutex> lock(state().mutex);
    state().tamperHandler = std::move(handler);
}

void unmount_pack() {
    std::lock_guard<std::mutex> lock(state().mutex);
    state().pack.reset();
}

bool pack_mounted() {
    std::lock_guard<std::mutex> lock(state().mutex);
    return state().pack != nullptr;
}

std::shared_ptr<const PackReader> mounted_pack() {
    std::lock_guard<std::mutex> lock(state().mutex);
    return state().pack;
}

void set_project_root(const stdfs::path& root) {
    std::error_code ec;
    stdfs::path abs = stdfs::absolute(root, ec).lexically_normal();
    std::lock_guard<std::mutex> lock(state().mutex);
    // The same root again writes nothing: a thread that reads project_root() meanwhile (a background model load)
    // never sees the path being rewritten under it.
    if (state().rootSet && state().root == abs) return;
    state().root = abs;
    state().rootSet = true;
}

const stdfs::path& project_root() {
    FsState& s = state();
    std::lock_guard<std::mutex> lock(s.mutex);
    if (!s.rootSet) {
        std::error_code ec;
        s.root = stdfs::current_path(ec);
        s.rootSet = true;
    }
    return s.root;
}

#if !defined(__EMSCRIPTEN__)
void user_dir_changed() {}  // the web build has its own (fs_web.cpp)
void flush_user_dir() {}
#endif

void set_user_dir(const stdfs::path& dir) {
    std::lock_guard<std::mutex> lock(state().mutex);
    state().userDir = dir;
    state().userDirSet = true;
}

void set_cache_dir(const stdfs::path& dir) {
    std::lock_guard<std::mutex> lock(state().mutex);
    state().cacheDir = dir;
    state().cacheDirSet = true;
}

namespace {
// The environment variable `name` as a path ("" when unset or empty). Windows reads the wide form: the narrow one is the ANSI code page.
stdfs::path env_path(const char* name, [[maybe_unused]] const wchar_t* wideName) {
#ifdef _WIN32
    if (const wchar_t* v = _wgetenv(wideName); v && *v) return stdfs::path(std::wstring(v));
    return {};
#else
    const char* v = std::getenv(name);
    return v && *v ? stdfs::path(v) : stdfs::path();
#endif
}
}  // namespace

void reset_cache_dir() {
    std::lock_guard<std::mutex> lock(state().mutex);
    state().cacheDir.clear();
    state().cacheDirSet = false;
}

void set_export_dir(const stdfs::path& dir) {
    std::lock_guard<std::mutex> lock(state().mutex);
    state().exportDir = dir;
    state().exportDirSet = !dir.empty();
}

bool export_dir_is_set() {
    std::lock_guard<std::mutex> lock(state().mutex);
    return state().exportDirSet;
}

stdfs::path export_dir() {
    stdfs::path configured;
    {
        std::lock_guard<std::mutex> lock(state().mutex);
        if (state().exportDirSet) configured = state().exportDir;
    }
    if (!configured.empty()) return configured;
    return project_root() / "build" / "export";  // project_root() takes the lock itself
}

stdfs::path cache_dir() {
    FsState& s = state();
    std::lock_guard<std::mutex> lock(s.mutex);
    if (!s.cacheDirSet) {
        s.cacheDirSet = true;
        stdfs::path dir = env_path("FA_CACHE_DIR", L"FA_CACHE_DIR");
#if defined(_WIN32)
        if (dir.empty()) {
            const stdfs::path base = env_path("LOCALAPPDATA", L"LOCALAPPDATA");
            if (!base.empty()) dir = base / "FactorIA" / "Cache";
        }
#elif defined(__EMSCRIPTEN__) || defined(__ANDROID__) || (defined(__APPLE__) && TARGET_OS_IPHONE)
        // The web has no disk; a phone's player names its cache folder (set_cache_dir) once it knows the app's storage.
#elif defined(__APPLE__)
        if (dir.empty()) {
            const stdfs::path home = env_path("HOME", L"HOME");
            if (!home.empty()) dir = home / "Library" / "Caches" / "FactorIA";
        }
#else
        if (dir.empty()) {
            const stdfs::path xdg = env_path("XDG_CACHE_HOME", L"XDG_CACHE_HOME");
            const stdfs::path home = env_path("HOME", L"HOME");
            if (!xdg.empty())
                dir = xdg / "factoria";
            else if (!home.empty())
                dir = home / ".cache" / "factoria";
        }
#endif
        s.cacheDir = dir;
    }
    return s.cacheDir;
}

namespace {
Error temp_error(const stdfs::path& base, const std::string& why) {
    return Error{
        "Cannot make a private scratch folder in the temporary folder '" + path_to_utf8(base) + "': " + why,
        "Check that the temporary folder (TMPDIR on Linux and macOS, TMP or TEMP on Windows) exists, is a folder, is "
        "writable, has free space and is an absolute path. On Linux and macOS it must also be on a file system that "
        "keeps file modes: vfat, a WSL drive (/mnt/c) or an SMB share does not, so point TMPDIR at a normal folder, "
        "for example `export TMPDIR=$HOME/tmp`."};
}
}  // namespace

Result<stdfs::path> temp_base() {
    stdfs::path base;
    std::error_code ec;
#ifdef _WIN32
    const std::wstring named = detail::windows_temp_path();  // fs_win32.cpp
    if (named.empty()) return temp_error(base, "Windows does not name a temporary folder (set TEMP to one)");
    base = stdfs::path(named);
#else
    for (const char* name : {"TMPDIR", "TMP", "TEMP", "TEMPDIR"}) {
        const char* v = std::getenv(name);
        if (v && *v) {
            base = stdfs::path(v);
            break;
        }
    }
    if (base.empty()) {
        base = stdfs::temp_directory_path(ec);
        if (ec) return temp_error(base, ec.message());
    }
    if (base.empty()) return temp_error(base, "no temporary folder is known (set TMPDIR to one)");
#endif
    // A relative one would mean a different folder after every chdir, and scratch files would land in the working
    // directory: refused, not guessed.
    if (!base.is_absolute()) return temp_error(base, "it is a relative path, which would follow the working directory");
    return base;
}

Result<stdfs::path> make_temp_dir(std::string_view prefix) {
    static std::atomic<unsigned> counter{0};
#ifdef _WIN32
    const long long pid = _getpid();
#else
    const long long pid = static_cast<long long>(::getpid());
#endif
    std::error_code ec;
    auto resolved = temp_base();
    if (!resolved.ok()) return resolved.error();
    const stdfs::path base = *resolved;
    auto fail = [&](const std::string& why) { return temp_error(base, why); };
    if (!stdfs::is_directory(base, ec)) {
        ec.clear();
        stdfs::create_directories(base, ec);  // a temporary folder that does not exist yet is made
        if (ec) return fail(ec.message());
        if (!stdfs::is_directory(base, ec)) return fail("it exists and is not a folder");
    }
    const std::string stem = std::string(prefix) + "_" + std::to_string(pid) + "_" + std::to_string(counter++);
    // The folder is created by the call that tests for it (never reused): in a temp folder shared with other users
    // (/tmp), a predictable name could be pre-created by someone else, who would then own what is written inside.
    // A name that exists (a folder or a file) gets a random suffix.
    std::random_device rd;
    for (int attempt = 0; attempt < 64; ++attempt) {
        stdfs::path dir = base / (attempt == 0 ? stem : stem + "_" + std::to_string(rd()));
#ifdef _WIN32
        ec.clear();
        if (stdfs::create_directory(dir, ec) && !ec) return dir;
        // Taken: by a folder (false, no error) or by a file (an error on both STLs): either way try another name.
        std::error_code sec;
        if (stdfs::symlink_status(dir, sec).type() != stdfs::file_type::not_found) continue;
        return fail(ec ? ec.message() : "the folder could not be made");
#else
        if (::mkdir(dir.c_str(), 0700) == 0) {
            struct stat st{};
            if (::lstat(dir.c_str(), &st) == 0 && S_ISDIR(st.st_mode) && st.st_uid == ::geteuid() &&
                (st.st_mode & 0777) == 0700)
                return dir;
            ::rmdir(dir.c_str());  // not what was asked for (a file system that ignores modes): do not use it
            return fail("the folder made there is not owner-only (mode 0700, owned by you), so it is not private");
        }
        if (errno != EEXIST) return fail(std::strerror(errno));
#endif
    }
    return fail("every name tried was taken");
}

Result<stdfs::path> make_temp_dir_until_exit(std::string_view prefix) {
    // Removed in the destructor of this static, at the end of the process (failures are ignored: a file still open on
    // Windows cannot be deleted, and a destructor never throws).
    struct Registry {
        std::mutex mutex;
        std::vector<stdfs::path> dirs;
        ~Registry() {
            for (auto it = dirs.rbegin(); it != dirs.rend(); ++it) {
                std::error_code ec;
                stdfs::remove_all(*it, ec);
            }
        }
    };
    static Registry registry;
    auto made = make_temp_dir(prefix);
    if (!made.ok()) return made;
    std::lock_guard<std::mutex> lock(registry.mutex);
    registry.dirs.push_back(*made);
    return made;
}

const stdfs::path& user_dir() {
    const stdfs::path& root = project_root();
    FsState& s = state();
    std::lock_guard<std::mutex> lock(s.mutex);
    if (!s.userDirSet) {
        s.userDir = root / ".factoria" / "save";
        s.userDirSet = true;
    }
    return s.userDir;
}

bool is_absolute(std::string_view path) {
    if (path.empty()) return false;
    if (path[0] == '/' || path[0] == '\\') return true;
    return path.size() >= 2 && std::isalpha(static_cast<unsigned char>(path[0])) && path[1] == ':';
}

Result<std::string> normalize_checked(std::string_view path) {
    std::string p = replace_all(std::string(path), "\\", "/");
    bool absolute = is_absolute(p);
    std::string prefix;
    if (absolute) {
        // Keep "C:" or the leading "/" (or "//" of UNC paths) out of the segment walk.
        if (p.size() >= 2 && p[1] == ':') {
            prefix = p.substr(0, 2) + "/";
            p = p.substr(2);
        } else
            prefix = "/";
    }
    std::vector<std::string> out;
    for (const std::string& seg : split(p, '/')) {
        if (seg == ".") continue;
        if (seg == "..") {
            if (!out.empty() && out.back() != "..") {
                out.pop_back();
                continue;
            }
            if (absolute) continue;  // ".." at the filesystem root stays at the root
            return make_error("Path '" + std::string(path) + "' escapes the project root",
                              "Project-relative paths must stay inside the project (e.g. 'assets/player.png'). "
                              "Use an absolute path if you really mean a file outside the project.");
        }
        out.push_back(seg);
    }
    return prefix + fa::join(out, "/");
}

std::string normalize(std::string_view path) {
    auto r = normalize_checked(path);
    return r ? r.value() : std::string();
}

std::filesystem::path path_from_utf8(std::string_view text) {
#ifdef _WIN32
    // Text that is not UTF-8 came from path::string() or generic_string(), which give the ANSI code page: read it the same
    // way. MSVC's path(u8string) throws on it ("No mapping for the Unicode character..."), and many callers still pass that
    // form. An ANSI name that is also valid UTF-8 needs two or more accented letters in a row that spell a UTF-8 sequence
    // ("Ã©"): such a folder name is read as UTF-8.
    if (!fa::is_valid_utf8(text)) return stdfs::path(std::string(text));
#endif
    return stdfs::path(std::u8string(reinterpret_cast<const char8_t*>(text.data()), text.size()));
}

stdfs::path resolve(std::string_view path) {
    auto n = normalize_checked(path);
    if (!n) return {};
    // The text is UTF-8 (path_to_utf8 made it): stdfs::path(std::string) would read it in the ANSI code page on Windows and
    // put a file of a folder with an accent somewhere else ("juego-AdriÃ ").
    if (is_absolute(n.value())) return path_from_utf8(n.value());
    return project_root() / path_from_utf8(n.value());
}

std::string path_to_utf8(const stdfs::path& p) {
#ifdef _WIN32
    // A Windows name may hold a lone surrogate, which is not text: generic_u8string throws for it. This function answers
    // from Result-returning code, so it never throws; a lone surrogate becomes U+FFFD.
    try {
        const std::u8string u = p.generic_u8string();
        return std::string(reinterpret_cast<const char*>(u.data()), u.size());
    } catch (const std::exception&) {
        const std::wstring w = p.generic_wstring();
        std::string out;
        for (std::size_t i = 0; i < w.size(); ++i) {
            char32_t c = static_cast<char32_t>(w[i]);
            if (c >= 0xD800 && c <= 0xDBFF && i + 1 < w.size() && w[i + 1] >= 0xDC00 && w[i + 1] <= 0xDFFF) {
                c = 0x10000 + ((c - 0xD800) << 10) + (static_cast<char32_t>(w[i + 1]) - 0xDC00);
                ++i;
            } else if (c >= 0xD800 && c <= 0xDFFF) {
                c = 0xFFFD;
            }
            utf8_append(out, c);
        }
        return out;
    }
#else
    const std::u8string u = p.generic_u8string();
    return std::string(reinterpret_cast<const char*>(u.data()), u.size());
#endif
}

#ifdef _WIN32
namespace {
// The \\?\ form of an absolute, normalized path (\\?\UNC\ for \\server\share\...).
stdfs::path extended_path(const stdfs::path& abs) {
    const std::wstring& a = abs.native();
    if (a.rfind(LR"(\\?\)", 0) == 0) return abs;
    if (a.rfind(LR"(\\)", 0) == 0) return stdfs::path(LR"(\\?\UNC\)" + a.substr(2));
    return stdfs::path(LR"(\\?\)" + a);
}
}  // namespace
#endif

// Windows: the \\?\ prefix turns off the path parsing of the Win32 API (MAX_PATH, "/", "." and ".."): the text is used as written, so
// the path is made absolute and lexically normal BEFORE the prefix is added, and a path that already has it is returned as it is
// (adding it twice breaks the path). Under kLimit characters nothing changes, so short paths keep the plain spelling that
// users, error messages and plain_path() expect. Other systems have no such limit: the path comes back as given.
stdfs::path os_path(const stdfs::path& p) {
#ifdef _WIN32
    // CreateDirectoryW refuses 248 characters or more and the other calls MAX_PATH (260) unless long paths are enabled
    // both in the registry and in the program's manifest; the \\?\ prefix (absolute, backslashes, no . or ..) works always.
    constexpr std::size_t kLimit = 248;
    const std::wstring& given = p.native();
    if (given.rfind(LR"(\\?\)", 0) == 0 || (!p.is_relative() && given.size() < kLimit)) return p;
    std::error_code ec;
    const stdfs::path abs = stdfs::absolute(p, ec).lexically_normal();
    if (ec || abs.native().size() < kLimit) return p;
    return extended_path(abs);
#else
    return p;
#endif
}

namespace {
// The overlay's name of a file or folder on disk: project-relative, "" when there is no overlay or it is not below the
// project.
std::string overlay_name(const stdfs::path& onDisk) {
    if (!detail::g_overlay.load(std::memory_order_acquire)) return {};
    const std::string rel = path_to_utf8(onDisk.lexically_relative(project_root()));
    if (rel.empty() || rel == "." || rel == ".." || rel.starts_with("../")) return {};
    return rel;
}

std::uintmax_t remove_tree_on_disk(const stdfs::path& dir, std::error_code& ec);
thread_local const WriteWatch::Before* t_writeWatch = nullptr;
void about_to_change(const stdfs::path& file) {
    if (t_writeWatch && *t_writeWatch) (*t_writeWatch)(file);
}
}  // namespace

std::uintmax_t remove_tree(const stdfs::path& dir, std::error_code& ec) {
    about_to_change(dir);
    const std::uintmax_t removed = remove_tree_on_disk(dir, ec);
    if (removed) note_write(dir);
    if (const std::string name = ec ? std::string() : overlay_name(dir); !name.empty())
        if (detail::Overlay* o = detail::g_overlay.load(std::memory_order_acquire)) o->removed_below(name);
    return removed;
}

namespace {
std::uintmax_t remove_tree_on_disk(const stdfs::path& dir, std::error_code& ec) {
    if (dir.empty()) {  // never the working directory (an empty path made by a caller that did not check)
        ec = std::make_error_code(std::errc::invalid_argument);
        return 0;
    }
    if (emulating() && open_conflict(dir, Change::Delete)) {
        // Windows deletes what it can and leaves the open files (and the folders around them), then reports the failure.
        std::error_code lec;
        std::vector<stdfs::path> files, dirs;
        for (auto it = stdfs::recursive_directory_iterator(dir, lec);
             !lec && it != stdfs::recursive_directory_iterator(); it.increment(lec))
            (it->is_directory(lec) && !it->is_symlink(lec) ? dirs : files).push_back(it->path());
        std::uintmax_t removed = 0;
        for (const stdfs::path& f : files) {
            std::error_code rec;
            if (!open_conflict(f, Change::Delete) && stdfs::remove(f, rec)) {
                ++removed;
                forget_deleted(f);
            }
        }
        for (auto it = dirs.rbegin(); it != dirs.rend(); ++it) {
            std::error_code rec;
            if (!open_conflict(*it, Change::Delete) && stdfs::remove(*it, rec)) ++removed;
        }
        ec = open_conflict(dir, Change::Delete);
        return removed;
    }
#ifdef _WIN32
    std::error_code aec;
    stdfs::path abs = stdfs::absolute(dir, aec).lexically_normal();
    if (!aec && !abs.has_filename() && abs.has_relative_path()) abs = abs.parent_path();  // a trailing separator
    if (!aec) {
        const stdfs::path target = extended_path(abs);
        std::uintmax_t removed = stdfs::remove_all(target, ec);
        if (ec == std::errc::permission_denied) {
            // A read-only file (copy_file keeps the attribute: a previous export of a read-only player) refuses a
            // delete with ERROR_ACCESS_DENIED: drop the attribute of what is left and try once more.
            std::error_code wec;
            for (auto it = stdfs::recursive_directory_iterator(target, wec);
                 !wec && it != stdfs::recursive_directory_iterator(); it.increment(wec)) {
                std::error_code pec;
                if (!it->is_symlink(pec) && it->is_regular_file(pec))
                    stdfs::permissions(it->path(), stdfs::perms::owner_write, stdfs::perm_options::add, pec);
            }
            ec.clear();
            removed = stdfs::remove_all(target, ec);  // the first call's count is -1 on an error, like this one's
        }
        return removed;
    }
#endif
    const std::uintmax_t removed = stdfs::remove_all(dir, ec);
    if (!ec) forget_deleted(dir);  // the emulation: what was open with delete shared went with it
    return removed;
}
}  // namespace

bool file_in_use(const stdfs::path& file, bool* markLost) {
    if (markLost) *markLost = false;
    if (open_conflict(file, Change::Delete)) return true;  // the emulation
#ifdef _WIN32
    // A scanner or indexer that opened the file a moment ago lets go within milliseconds (as replace_file waits for):
    // only a file still held after about a second is in use. A running game holds its files for as long as it runs.
    for (int i = 0; i < 100; ++i) {
        const detail::Held held = detail::held_open(file);
        if (held == detail::Held::MarkLost) {
            if (markLost) *markLost = true;
            return true;
        }
        if (held == detail::Held::No) return false;
        retry_pause(i);
    }
    return true;
#else
    return false;  // POSIX deletes and replaces open files
#endif
}

stdfs::path find_file_in_use(const stdfs::path& dir, const std::function<bool(const stdfs::path&, bool)>& which,
                             std::size_t maxFiles, bool* markLost) {
    if (markLost) *markLost = false;
#ifndef _WIN32
    if (!emulating()) return {};  // POSIX deletes and replaces open files
#endif
    std::error_code ec;
    const stdfs::path root = os_path(dir);
    const auto status = stdfs::symlink_status(root, ec);
    if (ec || !stdfs::exists(status)) return {};
    if (!stdfs::is_directory(status)) return file_in_use(dir, markLost) ? dir : stdfs::path();
    std::size_t looked = 0;
    for (auto it = stdfs::recursive_directory_iterator(root, stdfs::directory_options::skip_permission_denied, ec);
         !ec && it != stdfs::recursive_directory_iterator() && looked < maxFiles; it.increment(ec)) {
        std::error_code tec;
        if (it->is_symlink(tec)) continue;
        const bool folder = it->is_directory(tec);
        const stdfs::path rel = it->path().lexically_relative(root);
        if (which && !which(rel, folder)) {
            if (folder) it.disable_recursion_pending();
            continue;
        }
        if (folder) continue;
        ++looked;
        if (file_in_use(it->path(), markLost)) return dir / rel;
    }
    return {};
}

// ---- Windows file rules: public part -----------------------------------------------------------------------------
std::uint64_t sharing_retries() { return gSharingRetries.load(std::memory_order_relaxed); }

bool windows_rules() {
#ifdef _WIN32
    return true;
#else
    return emulating();
#endif
}

void set_windows_rules(bool on) {
#ifndef _WIN32
    g_emulate.store(on ? 1 : 0);
#else
    (void)on;
#endif
}

bool is_sharing_violation(const std::error_code& ec) {
    if (!ec) return false;
    if (ec.category() == rules_category()) return true;
#ifdef _WIN32
    const int code =
        ec.value();  // ERROR_ACCESS_DENIED, ERROR_SHARING_VIOLATION, ERROR_LOCK_VIOLATION, ERROR_USER_MAPPED_FILE
    return code == 5 || code == 32 || code == 33 || code == 1224;
#else
    return false;
#endif
}

namespace detail {
std::string register_open_file(const stdfs::path& file, bool sharesDelete) {
    if (!emulating()) return {};
    const std::string key = registry_key(file);
    OpenFiles& o = open_files();
    std::lock_guard<std::mutex> lock(o.mutex);
    return add_holder(o, key, sharesDelete);
}

void unregister_open_file(const std::string& token, bool sharesDelete) {
    if (token.empty()) return;
    const std::size_t cut = token.rfind('\n');
    if (cut == std::string::npos) return;
    const std::string key = token.substr(0, cut);
    const std::string generation = token.substr(cut + 1);
    OpenFiles& o = open_files();
    std::lock_guard<std::mutex> lock(o.mutex);
    auto it = o.counts.find(key);
    // Gone or another generation: the file was deleted under the handle (forget_deleted), which held nothing since.
    if (it == o.counts.end() || std::to_string(it->second.generation) != generation) return;
    --it->second.all;
    if (!sharesDelete) --it->second.noDelete;
    if (it->second.all <= 0) o.counts.erase(it);
}
}  // namespace detail

ReadStream::ReadStream(const stdfs::path& file, std::ios_base::openmode mode) { open(file, mode); }

ReadStream::~ReadStream() {
    std::ifstream::close();  // let go of the file before the registry says so
    unregister();
}

void ReadStream::open(const stdfs::path& file, std::ios_base::openmode mode) {
    close();
    // Registered before the open, so the file is never open and unknown to the registry at once.
    if (emulating()) {
        const std::string key = registry_key(file);
        OpenFiles& o = open_files();
        std::lock_guard<std::mutex> lock(o.mutex);
        // A std::ifstream does not share delete (MSVC opens it with _SH_DENYNO: read and write only).
        registered_ = add_holder(o, key, /*sharesDelete=*/false);
    }
    std::ifstream::open(file, mode);
    if (!std::ifstream::is_open()) unregister();
}

void ReadStream::close() {
    std::ifstream::close();
    unregister();
}

void ReadStream::unregister() {
    if (registered_.empty()) return;
    detail::unregister_open_file(registered_, /*sharesDelete=*/false);
    registered_.clear();
}

namespace {
thread_local std::vector<stdfs::path>* t_writeLog = nullptr;
}  // namespace

WriteWatch::WriteWatch(Before before) : before_(std::move(before)), previous_(std::exchange(t_writeWatch, &before_)) {}
WriteWatch::~WriteWatch() { t_writeWatch = previous_; }

WriteLog::WriteLog(std::vector<stdfs::path>& into) : previous_(std::exchange(t_writeLog, &into)) {}
WriteLog::~WriteLog() { t_writeLog = previous_; }
void note_write(const stdfs::path& file) {
    if (t_writeLog) t_writeLog->push_back(file);
}

void replace_file(const stdfs::path& from, const stdfs::path& to, std::error_code& ec) {
    auto attempt = [&] {
        ec = open_conflict(from, Change::Replace);
        if (!ec) ec = open_conflict(to, Change::Replace);
        if (!ec) stdfs::rename(from, to, ec);
    };
    std::error_code ignored;
    const bool toIsDir = stdfs::is_directory(to, ignored);  // renaming onto a folder never works: do not wait for it
    about_to_change(from);                                  // it goes from where it is (a rename of a project file)
    about_to_change(to);
    attempt();
    // Windows refuses to replace a file that is open somewhere else (a reader without FILE_SHARE_DELETE, as every
    // std::ifstream is: another thread polling the file, an antivirus scan). Such readers let go within milliseconds:
    // try again for up to about a second before giving up, or a write racing a read is lost.
    for (int i = 0; ec && !toIsDir && is_sharing_violation(ec) && i < 100; ++i) {
        retry_pause(i);
        attempt();
    }
    if (!ec) note_write(to);
}

bool remove_file(const stdfs::path& file, std::error_code& ec) {
    bool removed = false;
    auto attempt = [&] {
        ec = open_conflict(file, Change::Delete);
        removed = ec ? false : stdfs::remove(file, ec);
        if (removed) forget_deleted(file);
    };
    about_to_change(file);
    attempt();
    for (int i = 0; ec && is_sharing_violation(ec) && i < 100; ++i) {
        retry_pause(i);
        attempt();
    }
    // Also when the disk has no such file: one the overlay alone holds is deleted there.
    if (const std::string name = ec ? std::string() : overlay_name(file); !name.empty())
        if (detail::Overlay* o = detail::g_overlay.load(std::memory_order_acquire); o && o->removed(name))
            removed = true;
    if (removed) note_write(file);
    return removed;
}

namespace {
bool is_same_or_below(std::string_view path, std::string_view folder) {
    return path == folder ||
           (path.size() > folder.size() && path.substr(0, folder.size()) == folder && path[folder.size()] == '/');
}
}  // namespace

namespace {
std::u32string name_key(const std::string& utf8);  // defined with resolve_for_write, below

// name_key for the names no command may write: without the invisible characters a Mac disk of the older format (HFS+) leaves out
// when it compares names, so ".mcp.js" + U+200C + "on" opens .mcp.json there.
std::u32string guarded_key(const std::string& utf8) {
    std::u32string key = name_key(utf8);
    std::erase_if(key, [](char32_t c) {
        return (c >= 0x200C && c <= 0x200F) || (c >= 0x202A && c <= 0x202E) || (c >= 0x206A && c <= 0x206F) ||
               c == 0xFEFF;
    });
    return key;
}
}  // namespace

bool is_scratch_path(std::string_view relativePath) { return is_same_or_below(relativePath, kScratchDir); }

bool is_ai_config_path(std::string_view relativePath) {
    // The full case fold, not to_lower: a disk that ignores case also opens ".mcp.json" for a long s (U+017F).
    const std::u32string first = guarded_key(std::string(relativePath.substr(0, relativePath.find('/'))));
    for (const std::u32string_view name : {U".claude", U".codex", U".cursor", U".gemini", U".vscode", U".mcp.json"})
        if (first == name) return true;
    return false;
}

bool same_name_ignoring_case(std::string_view a, std::string_view b) {
    return name_key(std::string(a)) == name_key(std::string(b));
}

std::u32string ignore_case_key(std::string_view utf8) { return name_key(std::string(utf8)); }

bool is_managed_path(std::string_view relativePath) {
    if (is_scratch_path(relativePath)) return false;
    return is_same_or_below(relativePath, ".factoria") || is_same_or_below(relativePath, ".git") ||
           is_ai_config_path(relativePath);
}

Result<void> check_writable(std::string_view path) {
    auto n = normalize_checked(path);
    if (!n) return n.error();
    std::string rel = n.value();
    if (is_absolute(rel)) {
        // Only an absolute path that lands inside the project can be judged by its project-relative form.
        stdfs::path r = stdfs::path(rel).lexically_relative(project_root());
        std::string g = r.generic_string();
        if (r.empty() || g == ".." || g.rfind("../", 0) == 0) return {};
        rel = g;
    }
    if (!is_managed_path(rel)) return {};
    if (is_ai_config_path(rel))
        return make_error("'" + std::string(path) +
                              "' is the configuration of an AI tool: what is in .claude/, .codex/, .cursor/, .gemini/, "
                              ".vscode/ and .mcp.json decides what AI tools may run on this computer, so no command "
                              "changes it",
                          "Edit the file yourself in a text editor (an agent asks the user to). Reading and listing "
                          "it is allowed.");
    return make_error("'" + std::string(path) + "' is inside " +
                          (is_same_or_below(rel, ".factoria") ? ".factoria/" : "the version-control folder") +
                          ", which is managed by the engine and its tools",
                      std::string("Write scratch files to '") + kScratchDir +
                          "/' (commands may create and delete files there), "
                          "or to a normal project folder such as scenes/ or assets/.");
}

// ---- resolve_for_write: the one place where a path a caller gives to a command that writes is confined ------------------
namespace {

#if defined(_WIN32) || (defined(__APPLE__) && !TARGET_OS_IPHONE)
constexpr bool kCaseInsensitiveVolumes = true;  // the default volumes of Windows and macOS ignore case
#else
constexpr bool kCaseInsensitiveVolumes = false;
#endif

// A simple case fold: ASCII, Latin-1, Latin Extended-A, Greek and Cyrillic, which covers the names of game folders. The long
// s and the Kelvin sign fold to ASCII letters, as they do on a disk that ignores case.
char32_t fold_code_point(char32_t c) {
    if (c >= 'A' && c <= 'Z') return c + 32;
    if (c < 0xC0) return c;
    if (c <= 0xDE) return c == 0xD7 ? c : c + 32;
    if (c >= 0x100 && c <= 0x17F) {
        if (c == 0x130 || c == 0x131 || c == 0x138 || c == 0x149 || c == 0x178) return c;
        if (c == 0x17F) return 's';
        const bool evenUpper = (c >= 0x100 && c <= 0x137) || (c >= 0x14A && c <= 0x177);
        const bool oddUpper = (c >= 0x139 && c <= 0x148) || (c >= 0x179 && c <= 0x17E);
        if (evenUpper && (c & 1) == 0) return c + 1;
        if (oddUpper && (c & 1) == 1) return c + 1;
        return c;
    }
    if (c >= 0x391 && c <= 0x3A9 && c != 0x3A2) return c + 32;
    if (c >= 0x410 && c <= 0x42F) return c + 32;
    if (c >= 0x400 && c <= 0x40F) return c + 80;
    if (c == 0x212A) return 'k';
    return c;
}

// UTF-8 text, decoded and case-folded (the comparison of names on Windows and macOS).
std::u32string name_key(const std::string& utf8) {
    std::u32string out = utf8_decode(utf8);
    for (char32_t& c : out) c = fold_code_point(c);
    return out;
}

// What a path element is compared by. Where volumes ignore case: its text, decoded and folded. Where they do not (Linux): its
// bytes as they are, one code each, because a name need not be UTF-8 and decoding would turn every invalid byte into the
// same U+FFFD (so two different folders would compare equal).
std::u32string element_key(const stdfs::path& part) {
    if constexpr (kCaseInsensitiveVolumes) {
        return name_key(path_to_utf8(part));
    } else {
        std::u32string out;
        for (const auto ch : part.native())
            out.push_back(static_cast<char32_t>(static_cast<std::make_unsigned_t<std::decay_t<decltype(ch)>>>(ch)));
        return out;
    }
}

std::vector<std::u32string> element_keys(const stdfs::path& p) {
    std::vector<std::u32string> keys;
    for (const stdfs::path& part : p) {
        std::u32string key = element_key(part);
        if (!key.empty()) keys.push_back(std::move(key));
    }
    return keys;
}

// A symbolic link, or on MSVC a junction (a directory link that is_symlink does not report).
bool is_link_status(const stdfs::file_status& st) {
#ifdef _MSC_VER
    if (st.type() == stdfs::file_type::junction) return true;
#endif
    return stdfs::is_symlink(st);
}

// True when `p` is `root` or below it, element by element (so "/a/bc" is not under "/a/b"). `rootElements` receives how many
// elements of `p` the root takes.
bool is_under_root(const stdfs::path& root, const stdfs::path& p, std::size_t* rootElements = nullptr) {
    const auto r = element_keys(root);
    const auto q = element_keys(p);
    if (rootElements) *rootElements = r.size();
    if (q.size() < r.size()) return false;
    return std::equal(r.begin(), r.end(), q.begin());
}

// The elements of `p` after the first `rootCount` (as is_under_root counts them; empty elements, such as the root name of a
// path or a trailing separator, are not elements).
std::vector<stdfs::path> elements_after_root(const stdfs::path& p, std::size_t rootCount) {
    std::vector<stdfs::path> below;
    std::size_t index = 0;
    for (const stdfs::path& part : p) {
        if (part.empty() || index++ < rootCount) continue;
        below.push_back(part);
    }
    return below;
}

// The same, as one UTF-8 string with forward slashes: the spelling of `p` relative to its root ("" for the root itself).
std::string relative_below_root(const stdfs::path& p, std::size_t rootCount) {
    std::string rel;
    for (const stdfs::path& part : elements_after_root(p, rootCount))
        rel += (rel.empty() ? "" : "/") + path_to_utf8(part);
    return rel;
}

// The path without the \\?\ (or \\?\UNC\) prefix that weakly_canonical and os_path may give a long Windows path.
stdfs::path plain_path(const stdfs::path& p) {
#ifdef _WIN32
    const std::wstring& n = p.native();
    if (n.rfind(LR"(\\?\UNC\)", 0) == 0) return stdfs::path(L"\\\\" + n.substr(8));
    if (n.rfind(LR"(\\?\)", 0) == 0 && n.size() > 6 && n[5] == L':') return stdfs::path(n.substr(4));
#endif
    return p;
}

// Absolute and canonical (symlinks of the existing part resolved), without the \\?\ prefix. `ec` is set when it cannot be done.
stdfs::path canonical_of(const stdfs::path& p, std::error_code& ec) {
    stdfs::path abs = stdfs::absolute(os_path(p), ec);
    if (ec) return {};
    return plain_path(stdfs::weakly_canonical(os_path(abs), ec));
}

enum class PathForm { Relative, Rooted, Drive, DriveRelative, Unc, LongPath, DevicePath, Home };

// `g` has forward slashes only.
PathForm classify_path(const std::string& g) {
    if (g.empty()) return PathForm::Relative;
    if (g[0] == '~') return PathForm::Home;
    if (g.compare(0, 4, "//?/") == 0) return PathForm::LongPath;
    if (g.compare(0, 4, "//./") == 0) return PathForm::DevicePath;
#ifdef _WIN32
    if (g.compare(0, 4, "/?\?/") == 0)
        return PathForm::DevicePath;  // \??\C:\x, the NT object path: not a file location either
#endif
    if (g.compare(0, 2, "//") == 0) return PathForm::Unc;
    if (g[0] == '/') return PathForm::Rooted;
    if (g.size() >= 2 && g[1] == ':') return g.size() >= 3 && g[2] == '/' ? PathForm::Drive : PathForm::DriveRelative;
    return PathForm::Relative;
}

const char* form_name(PathForm f) {
    switch (f) {
        case PathForm::Relative: return "a relative path";
        case PathForm::Rooted: return "an absolute path";
        case PathForm::Drive: return "an absolute Windows path with a drive letter";
        case PathForm::DriveRelative: return "a drive-relative Windows path (C:name)";
        case PathForm::Unc: return "a network (UNC) path";
        case PathForm::LongPath: return "a Windows long path (\\\\?\\)";
        case PathForm::DevicePath: return "a Windows device or NT object path (\\\\.\\ or \\??\\)";
        case PathForm::Home: return "a path starting with ~";
    }
    return "a path";
}

const char* root_label(WriteRoot r) {
    switch (r) {
        case WriteRoot::Project: return "project folder";
        case WriteRoot::Save: return "save folder";
        case WriteRoot::Export: return "export folder";
    }
    return "folder";
}

Error write_error(const char* code, const std::string& message, const std::string& hint) {
    return Error{message + " (code: " + code + ")", hint};
}

stdfs::path write_root_dir(WriteRoot r) {
    switch (r) {
        case WriteRoot::Project: return project_root();
        case WriteRoot::Save: return user_dir();
        case WriteRoot::Export: return export_dir();
    }
    return project_root();
}

// The error for a path inside a managed folder of the project (the version-control folder, `.factoria/` except its scratch
// folder), or nullopt. `p` is judged by its elements below `projectCanon`; it is the canonical path or the normalized spelling
// the caller gave, and a caller's path is refused when EITHER form is managed (a link `meta -> .factoria` and a link
// `.factoria -> data` are both caught). A path that is not below the project is not judged. Windows strips a trailing dot or
// space from every name, so ".git." and ".git " are the version-control folder too. With AllowExceptAiConfig only the AI
// tools' configuration is refused.
std::optional<Error> managed_denial(const stdfs::path& projectCanon, const stdfs::path& p, ManagedFolders managed) {
    std::size_t projectCount = 0;
    if (!is_under_root(projectCanon, p, &projectCount)) return std::nullopt;
    std::string rel;
    for (const stdfs::path& part : elements_after_root(p, projectCount)) {
        std::string t = path_to_utf8(part);
        while (t.size() > 1 && (t.back() == '.' || t.back() == ' ')) t.pop_back();
        rel += (rel.empty() ? "" : "/") + t;
    }
    if (rel.empty()) return std::nullopt;
    // Judged with case folded on every platform: a Linux folder can sit on a volume that ignores case (WSL's /mnt/c, ext4
    // casefold, SMB), where ".GIT" is the version-control folder too.
    std::string folded;
    for (char32_t c : guarded_key(rel)) utf8_append(folded, c);
    if (managed == ManagedFolders::AllowExceptAiConfig && !is_ai_config_path(folded)) return std::nullopt;
    if (auto w = check_writable(folded); !w.ok())
        return write_error("managed_path_denied",
                           replace_all(w.error().message, "'" + folded + "'", "'" + rel + "'") +
                               " (the project folder is " + path_to_utf8(projectCanon) + ")",
                           w.error().hint);
    return std::nullopt;
}

// Why a name cannot be part of a path that is written into a project, or empty. A project must stay portable: Windows cannot
// create a file named like a device (CON, NUL, COM1... with or without an extension) or ending in a dot or a space, and strips
// that dot or space, so the file would land under another name. Refused on every platform.
std::string unportable_name(const std::string& seg) {
    if (seg.empty()) return {};
    if (seg.back() == '.' || seg.back() == ' ') return "ends in a '" + std::string(1, seg.back()) + "'";
    std::string stem = to_lower(seg.substr(0, seg.find('.')));
    while (!stem.empty() && stem.back() == ' ') stem.pop_back();
    static const char* const devices[] = {"con", "prn", "aux", "nul"};
    for (const char* d : devices)
        if (stem == d) return "is the name of a Windows device";
    if (stem == "conin$" || stem == "conout$") return "is the name of a Windows device";
    if (stem.size() == 4 && (stem.compare(0, 3, "com") == 0 || stem.compare(0, 3, "lpt") == 0) && stem[3] >= '1' &&
        stem[3] <= '9')
        return "is the name of a Windows device";
    // COM1-3 and LPT1-3 also exist with a superscript digit (U+00B9, U+00B2, U+00B3: UTF-8 C2 B9, C2 B2, C2 B3).
    if (stem.size() == 5 && (stem.compare(0, 3, "com") == 0 || stem.compare(0, 3, "lpt") == 0) &&
        static_cast<unsigned char>(stem[3]) == 0xC2 &&
        (static_cast<unsigned char>(stem[4]) == 0xB9 || static_cast<unsigned char>(stem[4]) == 0xB2 ||
         static_cast<unsigned char>(stem[4]) == 0xB3))
        return "is the name of a Windows device";
    return {};
}

}  // namespace

std::string_view path_error_code(const Error& error) {
    const std::string& m = error.message;
    constexpr std::string_view tag = " (code: ";
    const std::size_t at = m.rfind(tag);
    if (at == std::string::npos || m.back() != ')') return {};
    return std::string_view(m).substr(at + tag.size(), m.size() - at - tag.size() - 1);
}

Result<stdfs::path> resolve_for_write_in(const stdfs::path& rootDir, WriteRoot root, std::string_view path,
                                         bool allowAnywhere, ManagedFolders managed) {
    const std::string given(path);
    if (given.find('\0') != std::string::npos)
        return write_error("invalid_path",
                           "The path '" + replace_all(given, std::string(1, '\0'), "\\0") +
                               "' contains a NUL character",
                           "A path is text without NUL characters; check where the path was built.");
    const std::string label = root_label(root);
    std::string g = replace_all(given, "\\", "/");
    if (g.empty()) g = ".";

    std::error_code ec;
    const stdfs::path rootCanon = canonical_of(rootDir, ec);
    if (ec) {
        return write_error("path_unresolvable",
                           "Cannot resolve the " + label + " '" + path_to_utf8(rootDir) + "': " + ec.message(),
                           "Check that the folder is reachable.");
    }
    const std::string rootText = path_to_utf8(rootCanon);
    const std::string where = " (" + label + ": " + rootText + ")";

    PathForm form = classify_path(g);
    if (form != PathForm::Relative && !allowAnywhere) {
        std::string hint =
            "Give a path relative to the " + label + " (" + rootText + "), such as \"" +
            (root == WriteRoot::Project ? "assets/out.png" : "out.png") +
            "\". An absolute path is only accepted from a caller that may write anywhere, such as the command line.";
        // An absolute path that points into the folder: say its relative spelling.
#ifdef _WIN32
        if (form == PathForm::Rooted || form == PathForm::Drive) {
#else
        if (form == PathForm::Rooted) {
#endif
            std::error_code aec;
            const stdfs::path abs = canonical_of(path_from_utf8(g), aec);
            std::size_t n = 0;
            if (!aec && is_under_root(rootCanon, abs, &n) && n < element_keys(abs).size()) {
                const std::string rel = relative_below_root(abs, n);
                hint = "This path is inside the " + label + "; write it relative to it: \"" + rel + "\".";
            }
        }
        return write_error(
            "absolute_path_denied",
            "Path '" + given + "' is " + form_name(form) + ", which this command does not accept" + where, hint);
    }

    // ---- relative: confined to the root -------------------------------------------------------------------------------
    if (form == PathForm::Relative) {
        std::vector<std::string> out;
        for (const std::string& seg : split(g, '/')) {
            if (seg == ".") continue;
            if (seg == "..") {
                if (!out.empty()) {
                    out.pop_back();
                    continue;
                }
                return write_error("path_outside_root",
                                   "Path '" + given + "' is " + form_name(form) + " that escapes the " + label + where,
                                   "Remove the leading \"..\" segments: the path must stay inside the " + label +
                                       " (\"a/../b\" is fine, \"../b\" is not).");
            }
            out.push_back(seg);
        }
        // What is left of "a/../C:/x" must not name a drive, and on Windows no segment may hold a ':' (a drive, or an
        // alternate data stream "name:stream"): the path would leave the root or write somewhere that is not a file.
        for (std::size_t i = 0; i < out.size(); ++i) {
            const std::string& seg = out[i];
            const bool drive =
                i == 0 && seg.size() >= 2 && seg[1] == ':' && std::isalpha(static_cast<unsigned char>(seg[0]));
            bool colon = false;
#ifdef _WIN32
            colon = seg.find(':') != std::string::npos;
#endif
            if (drive || colon)
                return write_error("invalid_path",
                                   "Path '" + given + "' has the segment '" + seg +
                                       "', which names a drive or a stream" + where,
                                   "Remove the ':' from the name: a relative path is a list of folder and file names.");
        }
        stdfs::path full = rootCanon;
        if (!out.empty()) full /= path_from_utf8(fa::join(out, "/"));
        // The managed folders of the project, judged on the spelling the caller gave (a link `.factoria -> data` would hide it
        // from the canonical form) and below on the canonical path (a link `meta -> .factoria` would hide it from this one).
        if (root == WriteRoot::Project && managed != ManagedFolders::Allow) {
            if (auto denied = managed_denial(rootCanon, full, managed)) return *denied;
        }
        // A name that Windows cannot create is refused when this call would CREATE it, never when it is already there: a
        // project that holds such a file (made on Linux) can still read it and delete it. "Already there" means a regular file,
        // a folder or a link that was statted without error; anything else (not found, an error, a FIFO, a device) does not
        // count. On Windows the exemption does not exist: such a file cannot be there (NUL, CON, COM1... "exist" in every
        // folder, with or without an extension, and a trailing dot or space is stripped, so `scenes.` would be `scenes`).
        {
            stdfs::path walkName = rootCanon;
            for (const std::string& seg : out) {
                walkName /= path_from_utf8(seg);
#ifndef _WIN32
                std::error_code nec;
                const stdfs::file_type kind = stdfs::symlink_status(os_path(walkName), nec).type();
                if (!nec && (kind == stdfs::file_type::regular || kind == stdfs::file_type::directory ||
                             kind == stdfs::file_type::symlink))
                    continue;
#endif
                if (std::string why = unportable_name(seg); !why.empty())
                    return write_error("invalid_path",
                                       "Path '" + given + "' has the name '" + seg + "', which " + why + where,
                                       "Rename it: the project has to work on Windows too (no CON, PRN, AUX, NUL, "
                                       "COM1-9, LPT1-9, and no name ending in a dot or a space).");
            }
        }
        stdfs::path canon = canonical_of(full, ec);
        if (ec)
            return write_error("path_unresolvable", "Cannot resolve path '" + given + "': " + ec.message(),
                               "Check the path for invalid characters.");
        std::size_t rootCount = 0;
        if (!is_under_root(rootCanon, canon, &rootCount)) {
            return write_error(
                "path_outside_root",
                "Path '" + given + "' resolves outside the " + label + " (a symbolic link leads out of it?)" + where,
                "Only files physically inside the " + label + " can be written; remove or replace the link.");
        }
        // The managed folders of the project, judged on the canonical path (so a link into them counts).
        if (root == WriteRoot::Project && managed != ManagedFolders::Allow) {
            if (auto denied = managed_denial(rootCanon, canon, managed)) return *denied;
        }
        // A symbolic link that points nowhere is not resolved by weakly_canonical, but writing through it would create the
        // file at its target: refuse every link left in the part below the root.
        stdfs::path walk = rootCanon;
        for (const stdfs::path& part : elements_after_root(canon, rootCount)) {
            walk /= part;
            std::error_code sec;
            if (is_link_status(stdfs::symlink_status(os_path(walk), sec)))
                return write_error("path_outside_root",
                                   "Path '" + given + "' goes through a symbolic link that points nowhere" + where,
                                   "Delete the broken link '" + path_to_utf8(walk) + "' or write to another path.");
        }
        return canon;
    }

    // ---- absolute, from a caller that may write anywhere ----------------------------------------------------------------
    if (form == PathForm::Home) {
#ifdef _WIN32
        const stdfs::path home = env_path("USERPROFILE", L"USERPROFILE");
#else
        const stdfs::path home = env_path("HOME", L"HOME");
#endif
        if (!(g.size() == 1 || g[1] == '/'))
            return write_error("invalid_path", "Path '" + given + "' uses the ~user form, which is not supported",
                               "Write ~/name for your own home folder, or the full path.");
        if (home.empty())
            return write_error("path_unresolvable",
                               "Path '" + given + "' starts with ~ but this process has no home folder",
                               "Write the full absolute path.");
        g = path_to_utf8(home) + g.substr(1);
        form = classify_path(g);
        if (form == PathForm::Relative || form == PathForm::Home)
            return write_error("path_unresolvable", "The home folder of this process is not an absolute path",
                               "Write the full absolute path.");
    }
    if (form == PathForm::DriveRelative)
        return write_error("invalid_path",
                           "Path '" + given + "' is " + form_name(form) +
                               ", which depends on the current folder of that drive",
                           "Write the drive's full path, such as C:\\folder\\name.");
    if (form == PathForm::DevicePath)
        return write_error("invalid_path",
                           "Path '" + given + "' is " + form_name(form) + ", which is not a file location",
                           "Write a normal path to a folder, such as C:\\folder\\name.");
    std::size_t keep =
        0;  // path segments that belong to the root and no ".." may remove (server and share of a UNC path)
    std::string prefix;
    std::string body;
    if (form == PathForm::LongPath) {
        const std::string rest = g.substr(4);
        if (rest.compare(0, 4, "UNC/") == 0) {
            g = "//" + rest.substr(4);
            form = PathForm::Unc;
        } else if (rest.size() >= 3 && rest[1] == ':' && rest[2] == '/') {
            g = rest;
            form = PathForm::Drive;
        } else
            return write_error("invalid_path",
                               "Path '" + given + "' is a Windows long path that names no drive or share",
                               "Write \\\\?\\C:\\folder\\name or an ordinary path.");
    }
#ifdef _WIN32
    if (form == PathForm::Unc) {
        // \\server\share needs both names: without a share it is not a place a file can be written to.
        const std::vector<std::string> names = split(g.substr(2), '/');
        if (names.size() < 2 || names[0].empty() || names[1].empty() || names[0] == "." || names[0] == ".." ||
            names[1] == "." || names[1] == "..")
            return write_error("invalid_path", "Path '" + given + "' is a network (UNC) path without a share",
                               "Write \\\\server\\share\\folder\\name.");
        prefix = "//";
        body = g.substr(2);
        keep = 2;
    } else if (form == PathForm::Drive) {
        prefix = g.substr(0, 2) + "/";
        body = g.substr(2);
    } else {
        prefix = "/";
        body = g;
    }
#else
    if (form == PathForm::Drive || form == PathForm::Unc)
        return write_error("invalid_path",
                           "Path '" + given + "' is " + form_name(form) + ", which this system does not have",
                           "Write a path that starts with /.");
    prefix = "/";
    body = g;
#endif
    std::vector<std::string> out;
    for (const std::string& seg : split(body, '/')) {
        if (seg == ".") continue;
        if (seg == "..") {
            if (out.size() > keep) out.pop_back();  // ".." at the top stays there
            continue;
        }
        out.push_back(seg);
    }
#ifdef _WIN32
    // A ':' in any segment after the drive (already in `prefix`) is an alternate data stream ("a.png:x"), not a file.
    for (const std::string& seg : out) {
        if (seg.find(':') != std::string::npos)
            return write_error("invalid_path",
                               "Path '" + given + "' has the segment '" + seg + "', which names a stream",
                               "Remove the ':' from the name: only the drive letter has one (C:\\folder\\name).");
    }
#endif
    const stdfs::path canon = canonical_of(path_from_utf8(prefix + fa::join(out, "/")), ec);
    if (ec)
        return write_error("path_unresolvable", "Cannot resolve path '" + given + "': " + ec.message(),
                           "Check the path for invalid characters.");

    // The managed folders of the project (the version-control folder and `.factoria/` except its scratch folder) stay closed
    // even to this caller. The save and export folders are exempt when they are inside them: they are what this call is for.
    if (managed != ManagedFolders::Allow) {
        const stdfs::path projectCanon = root == WriteRoot::Project ? rootCanon : canonical_of(project_root(), ec);
        if (!ec && (root == WriteRoot::Project || !is_under_root(rootCanon, canon))) {
            if (auto denied = managed_denial(projectCanon, canon, managed)) return *denied;
            // The spelling too (normalized, links not resolved): a link `.factoria -> data` is still `.factoria`. It is judged
            // against the project folder as the canonical form spells it and as the caller may have (a project below a link).
            const stdfs::path spelled = path_from_utf8(prefix + fa::join(out, "/"));
            if (auto denied = managed_denial(projectCanon, spelled, managed)) return *denied;
            if (auto denied = managed_denial(root == WriteRoot::Project ? rootDir : project_root(), spelled, managed))
                return *denied;
        }
    }
    return canon;
}

Result<stdfs::path> resolve_for_write(std::string_view path, WriteRoot root, bool allowAnywhere,
                                      ManagedFolders managed) {
    return resolve_for_write_in(write_root_dir(root), root, path, allowAnywhere, managed);
}

std::string project_spelling(const stdfs::path& resolved) {
    std::error_code ec;
    const stdfs::path rootCanon = canonical_of(project_root(), ec);
    std::size_t n = 0;
    if (ec || !is_under_root(rootCanon, resolved, &n)) return path_to_utf8(resolved);
    return relative_below_root(resolved, n);
}

namespace {
Result<std::vector<std::uint8_t>> read_bytes_source(std::string_view path);
}

Result<std::vector<std::uint8_t>> read_bytes(std::string_view path) {
    auto n = normalize_checked(path);
    if (!n) return n.error();
    if (!overlaid(n.value())) {
        std::unique_lock<std::mutex> lock(state().mutex);
        auto it = state().warm.find(n.value());
        if (it != state().warm.end()) {
            const std::int64_t warmModified = it->second.modified;
            std::vector<std::uint8_t> copy = *it->second.bytes;
            lock.unlock();
            // A file that changed on disk since it was read ahead is read again (hot reload, a tool that rewrote it).
            if (modified_time(n.value()) == warmModified) {
                if (!is_absolute(n.value()))
                    LoadTrace::file_used(n.value());  // read ahead, used now (fa/core/load_trace.h)
                return copy;
            }
            lock.lock();
            state().warm.erase(n.value());
        }
    }
    {
        std::lock_guard<std::mutex> lock(state().mutex);
        state().diskReads++;
    }
    return read_bytes_source(path);
}

namespace {
std::string text_of(const std::vector<std::uint8_t>& b) {
    std::size_t skip = (b.size() >= 3 && b[0] == 0xEF && b[1] == 0xBB && b[2] == 0xBF) ? 3 : 0;  // UTF-8 BOM
    return std::string(reinterpret_cast<const char*>(b.data()) + skip, b.size() - skip);
}
}  // namespace

Result<void> warm(std::string_view path, std::string* text, std::uint64_t* size) {
    auto n = normalize_checked(path);
    if (!n) return n.error();
    // modified_time takes the fs mutex itself (pack_for): never call it while holding the lock.
    const std::int64_t modified = modified_time(n.value());
    {
        std::lock_guard<std::mutex> lock(state().mutex);
        auto it = state().warm.find(n.value());
        if (it != state().warm.end() && it->second.modified == modified) {
            if (text) *text = text_of(*it->second.bytes);
            if (size) *size = it->second.bytes->size();
            return {};
        }
    }
    {
        std::lock_guard<std::mutex> lock(state().mutex);
        state().diskReads++;
    }
    auto bytes = read_bytes_source(path);
    if (!bytes) return bytes.error();
    if (text) *text = text_of(bytes.value());
    if (size) *size = bytes.value().size();
    std::lock_guard<std::mutex> lock(state().mutex);
    state().warm[n.value()] =
        FsState::Warm{std::make_shared<const std::vector<std::uint8_t>>(std::move(bytes.value())), modified};
    return {};
}

bool is_warm(std::string_view path) {
    auto n = normalize_checked(path);
    if (!n) return false;
    std::lock_guard<std::mutex> lock(state().mutex);
    return state().warm.count(n.value()) > 0;
}

void unwarm(std::string_view path) {
    auto n = normalize_checked(path);
    if (!n) return;
    std::lock_guard<std::mutex> lock(state().mutex);
    state().warm.erase(n.value());
}

void unwarm_all() {
    std::lock_guard<std::mutex> lock(state().mutex);
    state().warm.clear();
}

std::uint64_t warm_bytes() {
    std::lock_guard<std::mutex> lock(state().mutex);
    std::uint64_t total = 0;
    for (const auto& [path, w] : state().warm) total += w.bytes->size();
    return total;
}

std::uint64_t disk_reads() {
    std::lock_guard<std::mutex> lock(state().mutex);
    return state().diskReads;
}

namespace {
Result<std::vector<std::uint8_t>> read_bytes_untraced(std::string_view path);

// A project-relative file read for the load trace (fa/core/load_trace.h); absolute paths are tools' files, not the game's.
void trace_read(const std::string& normalized, std::uint64_t bytes, std::int64_t startNs) {
    if (is_absolute(normalized)) return;
    std::uint64_t stored = bytes;
    bool fromPack = false;
    if (auto pack = pack_for(normalized)) {
        fromPack = true;
        const std::int64_t s = pack->stored_size_of(normalized);
        stored = s >= 0 ? std::uint64_t(s) : bytes;
    }
    LoadTrace::file_read(normalized, bytes, stored, fromPack, LoadTrace::now_ns() - startNs);
}

Result<std::vector<std::uint8_t>> read_bytes_source(std::string_view path) {
    if (!LoadTrace::any()) return read_bytes_untraced(path);
    const std::int64_t start = LoadTrace::now_ns();
    auto r = read_bytes_untraced(path);
    if (r.ok()) trace_read(normalize(path), r.value().size(), start);
    return r;
}

Error overlay_deleted(std::string_view path) {
    return make_error("File not found: '" + std::string(path) + "' was deleted by the live link",
                      "It was removed on the computer; restore it there.");
}

Result<std::vector<std::uint8_t>> read_bytes_untraced(std::string_view path) {
    auto n = normalize_checked(path);
    if (!n) return n.error();
    if (const auto hit = overlay_find(n.value()); hit.kind == OverlayKind::File)
        return *hit.bytes;
    else if (hit.kind == OverlayKind::Deleted)
        return overlay_deleted(path);
    if (auto pack = pack_for(n.value())) {
        if (!pack->contains(n.value()) && !pack->is_directory(n.value())) return pack->not_found(path, n.value());
        return report_tamper(pack->read(n.value()));  // a directory gets its own error from the pack
    }
    if (use_assets(n.value())) {
#ifdef __ANDROID__
        std::vector<std::uint8_t> data;
        if (detail::android_read(n.value(), data)) return data;
        return make_error("Asset not found in the APK: '" + n.value() + "'",
                          "Assets are packaged from the project folder at export time; re-export after adding files.");
#endif
    }
    stdfs::path full = resolve(path);
    const stdfs::path osFull = os_path(full);
    std::error_code ec;
    if (!stdfs::is_regular_file(osFull, ec)) {
        if (stdfs::is_directory(osFull, ec))
            return make_error("'" + std::string(path) + "' is a directory, not a file",
                              "Use fs.list to see its contents.");
        return not_found_error(path, full);
    }
    ReadStream in(osFull, std::ios::binary);
    if (!in) return make_error("Cannot open '" + to_generic(full) + "' for reading", "Check file permissions.");
    in.seekg(0, std::ios::end);
    std::streamoff size = in.tellg();
    in.seekg(0, std::ios::beg);
    std::vector<std::uint8_t> data(size > 0 ? std::size_t(size) : 0);
    if (!data.empty()) in.read(reinterpret_cast<char*>(data.data()), size);
    if (!in && !data.empty()) return make_error("Failed while reading '" + to_generic(full) + "'");
    return data;
}
}  // namespace

FileView::FileView(std::vector<std::uint8_t> bytes) {
    auto owned = std::make_shared<const std::vector<std::uint8_t>>(std::move(bytes));
    data_ = owned->data();
    size_ = owned->size();
    owner_ = std::move(owned);
}

FileView::FileView(std::shared_ptr<const void> owner, const std::uint8_t* data, std::size_t size, bool mapped)
    : owner_(std::move(owner)), data_(data), size_(size), mapped_(mapped) {}

std::string_view FileView::text() const {
    const std::size_t skip =
        (size_ >= 3 && data_[0] == 0xEF && data_[1] == 0xBB && data_[2] == 0xBF) ? 3 : 0;  // UTF-8 BOM
    return size_ == 0 ? std::string_view()
                      : std::string_view(reinterpret_cast<const char*>(data_) + skip, size_ - skip);
}

Result<FileView> read_view(std::string_view path) {
    auto n = normalize_checked(path);
    if (!n) return n.error();
    const auto hit = overlay_find(n.value());
    if (hit.kind == OverlayKind::Deleted) return overlay_deleted(path);
    if (hit.kind == OverlayKind::File) {  // shared, not copied
        LoadTrace::file_used(n.value());
        return FileView(hit.bytes, hit.bytes->data(), hit.bytes->size(), true);
    }
    {
        std::unique_lock<std::mutex> lock(state().mutex);
        auto it = state().warm.find(n.value());
        if (it != state().warm.end()) {
            const std::int64_t warmModified = it->second.modified;
            std::shared_ptr<const std::vector<std::uint8_t>> shared = it->second.bytes;
            lock.unlock();
            if (modified_time(n.value()) == warmModified) {
                if (!is_absolute(n.value()))
                    LoadTrace::file_used(n.value());  // read ahead, used now (fa/core/load_trace.h)
                return FileView(shared, shared->data(), shared->size(), true);
            }
            lock.lock();
            state().warm.erase(n.value());
        }
    }
    {
        std::lock_guard<std::mutex> lock(state().mutex);
        state().diskReads++;
    }
    const bool tracing = LoadTrace::any();
    const std::int64_t start = tracing ? LoadTrace::now_ns() : 0;
    if (auto pack = pack_for(n.value())) {
        if (!pack->contains(n.value()) && !pack->is_directory(n.value())) return pack->not_found(path, n.value());
        auto v = report_tamper(pack->view(n.value()));
        if (tracing && v.ok()) trace_read(n.value(), v.value().size(), start);
        return v;
    }
#ifdef __ANDROID__
    if (use_assets(n.value())) {
        std::shared_ptr<const void> owner;
        const std::uint8_t* data = nullptr;
        std::size_t size = 0;
        if (detail::android_view(n.value(), owner, data, size)) {
            if (tracing) trace_read(n.value(), size, start);
            return FileView(std::move(owner), data, size, true);
        }
    }
#endif
    auto bytes = read_bytes_source(path);  // traces itself
    if (!bytes) return bytes.error();
    return FileView(std::move(bytes.value()));
}

Result<std::vector<std::uint8_t>> read_range(std::string_view path, std::uint64_t offset, std::uint64_t size) {
    auto n = normalize_checked(path);
    if (!n) return n.error();
    const auto pack = pack_for(n.value());
    if (pack || use_assets(n.value())) {
        if (pack) {
            if (!pack->contains(n.value()) && !pack->is_directory(n.value())) return pack->not_found(path, n.value());
            {
                std::lock_guard<std::mutex> lock(state().mutex);
                state().diskReads++;
            }
            return report_tamper(pack->read_range(n.value(), offset, size));
        }
#ifdef __ANDROID__
        // An APK asset: only the range is read (the Android template stores .fageo uncompressed, so seeking costs nothing).
        if (std::vector<std::uint8_t> range; detail::android_read_range(n.value(), offset, size, range)) {
            std::lock_guard<std::mutex> lock(state().mutex);
            state().diskReads++;
            return range;
        }
#endif
        auto view = read_view(path);
        if (!view) return view.error();
        const std::uint64_t total = view.value().size();
        if (offset >= total) return std::vector<std::uint8_t>();
        const std::uint8_t* begin = view.value().data() + offset;
        return std::vector<std::uint8_t>(begin, begin + std::min<std::uint64_t>(size, total - offset));
    }
    {
        std::lock_guard<std::mutex> lock(state().mutex);
        state().diskReads++;
    }
    const stdfs::path full = resolve(path);
    const stdfs::path osFull = os_path(full);
    std::error_code ec;
    if (!stdfs::is_regular_file(osFull, ec)) {
        if (stdfs::is_directory(osFull, ec))
            return make_error("'" + std::string(path) + "' is a directory, not a file",
                              "Use fs.list to see its contents.");
        return not_found_error(path, full);
    }
    ReadStream in(osFull, std::ios::binary);
    if (!in) return make_error("Cannot open '" + to_generic(full) + "' for reading", "Check file permissions.");
    in.seekg(0, std::ios::end);
    const std::streamoff end = in.tellg();
    const std::uint64_t total = end > 0 ? std::uint64_t(end) : 0;
    if (offset >= total) return std::vector<std::uint8_t>();
    std::vector<std::uint8_t> data(std::size_t(std::min<std::uint64_t>(size, total - offset)));
    in.seekg(std::streamoff(offset), std::ios::beg);
    if (!data.empty()) in.read(reinterpret_cast<char*>(data.data()), std::streamsize(data.size()));
    if (!in && !data.empty()) return make_error("Failed while reading '" + to_generic(full) + "'");
    return data;
}

Result<std::string> read_text(std::string_view path) {
    auto bytes = read_bytes(path);
    if (!bytes) return bytes.error();
    return text_of(bytes.value());
}

namespace {
// write_bytes flushes the temporary file before it takes the target's name: after a power cut the file is the old one or
// the new one, never an empty one. "" unless the disk itself says the bytes are lost; a file system that cannot flush, or
// a file another program holds for a moment, does not fail the write.
#ifdef _WIN32
std::string flush_file(const stdfs::path& file) {
    HANDLE h = INVALID_HANDLE_VALUE;
    for (int attempt = 0; attempt < 5; ++attempt) {  // an antivirus may hold the new file for a moment
        if (attempt > 0) Sleep(10);
        h = CreateFileW(file.c_str(), GENERIC_WRITE, FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE, nullptr,
                        OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, nullptr);
        if (h != INVALID_HANDLE_VALUE || GetLastError() != ERROR_SHARING_VIOLATION) break;
    }
    if (h == INVALID_HANDLE_VALUE) return {};
    const DWORD error = FlushFileBuffers(h) ? DWORD(ERROR_SUCCESS) : GetLastError();
    CloseHandle(h);
    if (error == ERROR_DISK_FULL || error == ERROR_HANDLE_DISK_FULL || error == ERROR_WRITE_FAULT ||
        error == ERROR_IO_DEVICE)
        return std::system_category().message(static_cast<int>(error));
    return {};
}
void flush_folder(const stdfs::path&) {}  // NTFS journals the rename itself
#elif defined(__EMSCRIPTEN__)
// The browser's files are in memory until flush_user_dir stores them; fsync would only start an early store.
std::string flush_file(const stdfs::path&) { return {}; }
void flush_folder(const stdfs::path&) {}
#else
int open_to_flush(const stdfs::path& path) {
    int fd;
    do {
        fd = ::open(path.c_str(), O_RDONLY | O_CLOEXEC);
    } while (fd < 0 && errno == EINTR);
    return fd;
}

std::string flush_file(const stdfs::path& file) {
    const int fd = open_to_flush(file);
    if (fd < 0) return {};
    int result = -1;
#if defined(__APPLE__) && defined(F_BARRIERFSYNC)
    // Apple's fsync only hands the bytes to the drive, which may store the rename first. F_BARRIERFSYNC keeps that order
    // for about 1 ms a file; F_FULLFSYNC, which also empties the drive's cache, takes about 7 ms.
    result = ::fcntl(fd, F_BARRIERFSYNC);
#endif
    if (result != 0) {
        do {
            result = ::fsync(fd);
        } while (result != 0 && errno == EINTR);
    }
    const int error = result == 0 ? 0 : errno;
    ::close(fd);
    if (error == EIO || error == ENOSPC || error == EDQUOT) return std::strerror(error);
    return {};
}

// The new name reaches the disk too (best effort: some file systems refuse it, and the file is already replaced).
void flush_folder(const stdfs::path& folder) {
    const int fd = open_to_flush(folder);
    if (fd < 0) return;
    (void)::fsync(fd);
    ::close(fd);
}
#endif

thread_local int unflushedWrites = 0;
}  // namespace

UnflushedWrites::UnflushedWrites() { ++unflushedWrites; }
UnflushedWrites::~UnflushedWrites() { --unflushedWrites; }
bool UnflushedWrites::active() { return unflushedWrites > 0; }

Result<void> write_bytes(std::string_view path, const void* data, std::size_t size) {
    return write_pieces(path, [data, size](const Append& append) { return append(data, size); });
}

Result<void> write_pieces(std::string_view path, const std::function<Result<void>(const Append&)>& fill) {
    auto n = normalize_checked(path);
    if (!n) return n.error();
    stdfs::path full = resolve(path);
    const std::string held = overlay_name(full);  // before a link is followed
    std::error_code ec;
    if (full.has_parent_path()) stdfs::create_directories(os_path(full.parent_path()), ec);
    if (ec) {
        return make_error("Cannot create directory '" + to_generic(full.parent_path()) + "': " + ec.message(),
                          "Check permissions; on mobile the project folder is read-only (write to fs::user_dir()).");
    }
    // Atomic: the bytes go to a temporary file next to the target, which then replaces it (rename replaces an existing
    // file on Windows and POSIX). A crash, a full disk or a reader never sees a half-written file, and on any failure the
    // original stays as it was. The ".fa-tmp" suffix matches no extension anything watches or lists.
    if (stdfs::is_symlink(os_path(full), ec)) {  // write through the link, as an in-place write would
        stdfs::path target = stdfs::canonical(os_path(full), ec);
        if (!ec) full = target;
    }
    static std::atomic<unsigned> counter{0};
#ifdef _WIN32
    const long long pid = _getpid();
#else
    const long long pid = static_cast<long long>(::getpid());
#endif
    stdfs::path tmp = full;
    tmp += ".fa-tmp" + std::to_string(pid) + "_" + std::to_string(counter++);
    const stdfs::path osFull = os_path(full), osTmp = os_path(tmp);
    std::vector<std::uint8_t> copy;
    {
        std::ofstream out(osTmp, std::ios::binary | std::ios::trunc);
        if (!out) {
            return make_error(
                "Cannot open '" + to_generic(tmp) + "' for writing",
                "Check permissions; on mobile the project folder is read-only (write to fs::user_dir()).");
        }
        const Result<void> filled = fill([&](const void* data, std::size_t size) -> Result<void> {
            if (size) out.write(static_cast<const char*>(data), std::streamsize(size));
            if (!out) return make_error("Failed while writing '" + to_generic(full) + "'", "Is the disk full?");
            if (!held.empty()) {  // an overlay keeps what was written
                const auto* bytes = static_cast<const std::uint8_t*>(data);
                copy.insert(copy.end(), bytes, bytes + size);
            }
            return {};
        });
        out.close();
        if (!filled || !out) {
            stdfs::remove(osTmp, ec);
            if (!filled) return filled;
            return make_error("Failed while writing '" + to_generic(full) + "'", "Is the disk full?");
        }
    }
    // Before the permissions below: a read-only file cannot be opened to be flushed on Windows.
    const bool flush = !UnflushedWrites::active();
    if (const std::string lost = flush ? flush_file(osTmp) : std::string(); !lost.empty()) {
        stdfs::remove(osTmp, ec);
        return make_error("Failed while writing '" + to_generic(full) + "': " + lost,
                          "Is the disk full or failing? The original file was left untouched.");
    }
    auto existing = stdfs::status(osFull, ec);  // keep the mode (executable bit, read-only) of the file being replaced
    if (stdfs::is_regular_file(existing)) stdfs::permissions(osTmp, existing.permissions(), ec);
    replace_file(osTmp, osFull, ec);  // waits for readers of the target (Windows rules)
    if (ec) {
        std::error_code ignored;
        stdfs::remove(osTmp, ignored);
        return make_error(
            "Cannot replace '" + to_generic(full) + "': " + ec.message(),
            "Is it a folder, read-only, or open in another program? The original file was left untouched.");
    }
    if (flush) flush_folder(osFull.has_parent_path() ? osFull.parent_path() : stdfs::path("."));
    if (!held.empty())
        if (detail::Overlay* o = detail::g_overlay.load(std::memory_order_acquire))
            o->wrote(held, copy.data(), copy.size());
    return {};
}

Result<void> write_text(std::string_view path, std::string_view text) {
    return write_bytes(path, text.data(), text.size());
}

bool exists(std::string_view path) {
    auto n = normalize_checked(path);
    if (!n) return false;
    if (const OverlayKind kind = overlay_find(n.value()).kind; kind != OverlayKind::None)
        return kind != OverlayKind::Deleted;
    if (auto pack = pack_for(n.value())) return pack->contains(n.value()) || pack->is_directory(n.value());
    if (use_assets(n.value())) {
#ifdef __ANDROID__
        return detail::android_exists(n.value());
#endif
    }
    std::error_code ec;
    return stdfs::exists(os_path(resolve(path)), ec);
}

bool is_directory(std::string_view path) {
    auto n = normalize_checked(path);
    if (!n) return false;
    if (const OverlayKind kind = overlay_find(n.value()).kind; kind != OverlayKind::None)
        return kind == OverlayKind::Folder;
    if (auto pack = pack_for(n.value())) return pack->is_directory(n.value());
    if (use_assets(n.value())) {
#ifdef __ANDROID__
        return detail::android_is_directory(n.value());
#endif
    }
    std::error_code ec;
    return stdfs::is_directory(os_path(resolve(path)), ec);
}

std::int64_t file_size(std::string_view path) {
    auto n = normalize_checked(path);
    if (!n) return -1;
    if (const auto hit = overlay_find(n.value()); hit.kind == OverlayKind::File)
        return std::int64_t(hit.bytes->size());
    else if (hit.kind == OverlayKind::Deleted)
        return -1;
    if (auto pack = pack_for(n.value())) return pack->size_of(n.value());
    if (use_assets(n.value())) {
#ifdef __ANDROID__
        std::vector<std::uint8_t> data;  // an APK asset has no cheaper size query here
        return detail::android_read(n.value(), data) ? std::int64_t(data.size()) : -1;
#endif
    }
    std::error_code ec;
    const stdfs::path full = os_path(resolve(path));
    if (!stdfs::is_regular_file(full, ec)) return -1;
    const auto size = stdfs::file_size(full, ec);
    return ec ? -1 : std::int64_t(size);
}

std::int64_t file_time_ns(stdfs::file_time_type time) {
    using namespace std::chrono;
    using Clock = stdfs::file_time_type::clock;
#if defined(_MSC_VER)
    return duration_cast<nanoseconds>(time.time_since_epoch() - seconds(11644473600))
        .count();  // FILETIME counts from 1601
#else
    if constexpr (requires { Clock::to_sys(time); })
        return duration_cast<nanoseconds>(Clock::to_sys(time).time_since_epoch()).count();
    else
        return duration_cast<nanoseconds>(time.time_since_epoch()).count();
#endif
}

std::int64_t host_modified_time(const stdfs::path& file) {
    std::error_code ec;
    const auto t = stdfs::last_write_time(os_path(file), ec);
    if (ec) return -1;
    std::int64_t ns = file_time_ns(t);
    // Windows rule: a file's time moves in steps of 1/64 s (fs.h).
    if (emulating()) ns -= ((ns % kWindowsTimeStepNs) + kWindowsTimeStepNs) % kWindowsTimeStepNs;
    return ns;
}

namespace {
// modified_time without the overlay.
std::int64_t modified_below(std::string_view path, const std::string& normalized) {
    if (auto pack = pack_for(normalized))
        return pack->contains(normalized) || pack->is_directory(normalized) ? pack->modified_time() : -1;
    if (use_assets(normalized)) return -1;
    return host_modified_time(resolve(path));
}
}  // namespace

std::int64_t modified_time(std::string_view path) {
    auto n = normalize_checked(path);
    if (!n) return -1;
    const auto hit = overlay_find(n.value());
    if (hit.kind == OverlayKind::File) return hit.modified;
    if (hit.kind == OverlayKind::Deleted) return -1;
    const std::int64_t below = modified_below(path, n.value());
    return hit.kind == OverlayKind::Folder ? std::max(below, hit.modified) : below;
}

namespace {

#ifdef _WIN32
// `p` as an extended-length path (\\?\ prefix), so a name over MAX_PATH (260) can be asked about too.
std::wstring extended_length_path(const stdfs::path& p) {
    std::error_code ec;
    stdfs::path full = stdfs::absolute(p, ec).lexically_normal();
    full.make_preferred();
    std::wstring w = full.wstring();
    if (w.compare(0, 4, L"\\\\?\\") == 0 || w.compare(0, 4, L"\\\\.\\") == 0) return w;
    if (w.compare(0, 2, L"\\\\") == 0) return L"\\\\?\\UNC\\" + w.substr(2);
    return L"\\\\?\\" + w;
}
#endif

// A folder that is a link to somewhere else: a symbolic link or, on Windows, a junction or any other reparse point that is a
// name surrogate (IO_REPARSE_TAG_SYMLINK, IO_REPARSE_TAG_MOUNT_POINT). The entries are filtered by that tag, not by what the
// standard library reports. The reparse points that are not links (OneDrive and other cloud placeholders, ProjFS, WCI layers)
// are real folders of this project and are walked. A folder like that is not walked by list().
bool is_link_or_reparse_point(const stdfs::directory_entry& entry) {
    std::error_code ec;
    if (entry.is_symlink(ec)) return true;
#ifdef _WIN32
    constexpr DWORD kNameSurrogate = 0x20000000;  // IsReparseTagNameSurrogate: bit 29 of the tag
    WIN32_FIND_DATAW data{};
    HANDLE h = FindFirstFileW(extended_length_path(entry.path()).c_str(), &data);
    if (h == INVALID_HANDLE_VALUE) return false;
    FindClose(h);
    return (data.dwFileAttributes & FILE_ATTRIBUTE_REPARSE_POINT) != 0 && (data.dwReserved0 & kNameSurrogate) != 0;
#else
    return false;
#endif
}

// The disk part of list() and list_folder(): the regular files under `base`, named `prefix` + "/" + their name relative to
// `base` (UTF-8, forward slashes), sorted; `wantExt` is lower case ("" = all). Linked folders (symbolic links and, on
// Windows, junctions and the other reparse points that are links) are not followed. `cancel` true ends the walk.
std::vector<std::string> list_disk(const stdfs::path& base, const std::string& prefix, bool recursive,
                                   const std::string& wantExt, std::size_t maxFiles, bool* over,
                                   const std::atomic<bool>* cancel = nullptr) {
    std::vector<std::string> out;
    std::error_code ec;
    if (!stdfs::is_directory(base, ec)) return out;
    bool stop = false;
    auto add = [&](const stdfs::directory_entry& entry) {
        if (cancel && cancel->load(std::memory_order_relaxed)) {
            stop = true;
            return;
        }
        std::error_code e2;
        if (!entry.is_regular_file(e2)) return;
        std::string rel = path_to_utf8(entry.path().lexically_relative(base));
        std::string full = prefix.empty() ? rel : (prefix.back() == '/' ? prefix + rel : prefix + "/" + rel);
        if (!wantExt.empty() && extension(full) != wantExt) return;
        if (out.size() >= maxFiles) {
            if (over) *over = true;
            stop = true;
            return;
        }
        out.push_back(std::move(full));
    };
    if (recursive) {
        for (auto it = stdfs::recursive_directory_iterator(base, stdfs::directory_options::skip_permission_denied, ec);
             !stop && it != stdfs::recursive_directory_iterator(); it.increment(ec)) {
            if (ec) break;
            if (cancel && cancel->load(std::memory_order_relaxed)) break;
            std::error_code dec;
            if (it->is_directory(dec) && is_link_or_reparse_point(*it)) it.disable_recursion_pending();
            add(*it);
        }
    } else {
        for (auto it = stdfs::directory_iterator(base, ec); !stop && it != stdfs::directory_iterator();
             it.increment(ec)) {
            if (ec) break;
            add(*it);
        }
    }
    std::sort(out.begin(), out.end());
    return out;
}

}  // namespace

std::vector<std::string> list(std::string_view dir, bool recursive, std::string_view ext) {
    std::vector<std::string> out;
    auto n = normalize_checked(dir);
    if (!n) return out;
    std::string prefix = n.value();
    std::string wantExt = to_lower(ext);
    if (!wantExt.empty() && wantExt[0] != '.') wantExt.insert(0, ".");
    auto accept = [&](const std::string& p) { return wantExt.empty() || extension(p) == wantExt; };

    bool listed = false;
    if (auto pack = pack_for(prefix)) {
        for (std::string& p : pack->list(prefix, recursive))
            if (accept(p)) out.push_back(std::move(p));
        listed = true;  // the pack's index is already sorted
    }
    if (!listed && use_assets(prefix)) {
#ifdef __ANDROID__
        for (std::string& p : detail::android_list(prefix, recursive))
            if (accept(p)) out.push_back(std::move(p));
        std::sort(out.begin(), out.end());
        listed = true;
#endif
    }
    if (!listed) out = list_disk(resolve(dir), prefix, recursive, wantExt, SIZE_MAX, nullptr);
    if (const detail::Overlay* o = detail::g_overlay.load(std::memory_order_acquire); o && !is_absolute(prefix))
        o->merge_list(prefix, recursive, wantExt, out);
    return out;
}

std::vector<std::string> list_folder(const stdfs::path& root, std::string_view dir, bool recursive,
                                     std::string_view ext, std::size_t maxFiles, bool* over,
                                     const std::atomic<bool>* cancel) {
    if (over) *over = false;
    auto n = normalize_checked(dir);
    if (!n || is_absolute(n.value())) return {};
    std::string wantExt = to_lower(ext);
    if (!wantExt.empty() && wantExt[0] != '.') wantExt.insert(0, ".");
    const stdfs::path base = n.value().empty() ? root : root / path_from_utf8(n.value());
    return list_disk(base, n.value(), recursive, wantExt, maxFiles, over, cancel);
}

std::string filename(std::string_view path) {
    std::size_t slash = path.find_last_of("/\\");
    return std::string(slash == std::string_view::npos ? path : path.substr(slash + 1));
}

std::string extension(std::string_view path) {
    std::string name = filename(path);
    std::size_t dot = name.find_last_of('.');
    if (dot == std::string::npos || dot == 0) return {};
    return to_lower(name.substr(dot));
}

std::string stem(std::string_view path) {
    std::string name = filename(path);
    std::size_t dot = name.find_last_of('.');
    if (dot == std::string::npos || dot == 0) return name;
    return name.substr(0, dot);
}

std::string parent(std::string_view path) {
    std::size_t slash = path.find_last_of("/\\");
    if (slash == std::string_view::npos) return {};
    if (slash == 0) return "/";
    return std::string(path.substr(0, slash));
}

std::string join(std::string_view a, std::string_view b) {
    if (a.empty()) return std::string(b);
    if (b.empty()) return std::string(a);
    if (is_absolute(b)) return std::string(b);
    while (!b.empty() && b.front() == '/') b.remove_prefix(1);
    if (a.back() == '/') return std::string(a) + std::string(b);
    return std::string(a) + "/" + std::string(b);
}

// ---------------------------------------------------------------- Watcher
int Watcher::watch(std::string path, Callback onChange) {
    std::int64_t mtime = modified_time(path);
    int id = nextId_++;
    entries_.push_back(Entry{id, std::move(path), mtime, std::move(onChange)});
    return id;
}

void Watcher::unwatch(int id) {
    entries_.erase(std::remove_if(entries_.begin(), entries_.end(), [&](const Entry& e) { return e.id == id; }),
                   entries_.end());
}

void Watcher::poll() {
    // Collect first: callbacks may watch/unwatch and invalidate iterators.
    std::vector<int> changed;
    for (Entry& e : entries_) {
        std::int64_t t = modified_time(e.path);
        if (t != e.mtime) {
            e.mtime = t;
            changed.push_back(e.id);
        }
    }
    for (int id : changed) {
        auto it = std::find_if(entries_.begin(), entries_.end(), [&](const Entry& e) { return e.id == id; });
        if (it == entries_.end()) continue;
        std::string path = it->path;
        Callback cb = it->cb;
        if (cb) cb(path);
    }
}

#ifndef __ANDROID__
void set_android_asset_manager(void*) {}
#endif

}  // namespace fa::fs
