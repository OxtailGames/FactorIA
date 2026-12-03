// The secret store's portable half (fa/platform/secret_store.h): names, the per-app backend record, the lock between
// processes, key creation, counters, the HMAC, and the file and memory backends. The system stores are in
// secret_store_<os> (secret_store_impl.h).
#include "fa/platform/secret_store.h"

#include <algorithm>
#include <cerrno>
#include <chrono>
#include <cstdlib>
#include <cstdint>
#include <cstring>
#include <limits>
#include <map>
#include <mutex>
#include <optional>
#include <string>
#include <system_error>
#include <thread>
#include <utility>

#include "fa/core/crypto.h"
#include "fa/core/fs.h"
#include "fa/core/private_file.h"
#include "secret_store_impl.h"

#if defined(_WIN32)
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#elif !defined(__EMSCRIPTEN__)
#include <fcntl.h>
#include <sys/file.h>
#include <unistd.h>
#endif

namespace fa {

namespace stdfs = std::filesystem;

// ---- Shared helpers (secret_store_impl.h) ----------------------------------------------------------------------------------

namespace secret_store_detail {

std::string item_account(Item item, std::string_view name) {
    return std::string(item == Item::Key ? "factoria.key." : "factoria.counter.") + std::string(name);
}

Result<std::optional<std::string>> read_small_file(const stdfs::path& file, std::size_t maxBytes,
                                                   SecretStoreFailure& why) {
    std::error_code ec;
    const stdfs::path osFile = fs::os_path(file);
    const bool exists = stdfs::exists(osFile, ec);
    if (ec) {
        why = SecretStoreFailure::SystemError;
        return make_error("Cannot look at '" + fs::path_to_utf8(file) + "': " + ec_text(ec),
                          "Check that the folder can be read by this user.");
    }
    if (!exists) return std::optional<std::string>();
    fs::ReadStream in(osFile, std::ios::binary);
    if (!in) {
        why = SecretStoreFailure::Busy;
        return make_error("Cannot open '" + fs::path_to_utf8(file) +
                              "': another program holds it open or it cannot be read",
                          "Try again in a moment (an antivirus or a backup program may be reading it).");
    }
    std::string bytes(maxBytes + 1, '\0');
    in.read(bytes.data(), static_cast<std::streamsize>(bytes.size()));
    const std::streamsize got = in.gcount();
    if (in.bad()) {
        why = SecretStoreFailure::Busy;
        return make_error("Cannot read '" + fs::path_to_utf8(file) + "'", "Try again in a moment.");
    }
    bytes.resize(static_cast<std::size_t>(got));
    if (bytes.size() > maxBytes) {
        crypto::secure_zero(bytes.data(), bytes.size());
        why = SecretStoreFailure::Damaged;
        return make_error(
            "'" + fs::path_to_utf8(file) + "' is larger than a secret store item can be (" + std::to_string(maxBytes) +
                " bytes): it was replaced by another file",
            "Restore it from a backup. It is never overwritten: data sealed with the old key would be lost.");
    }
    return std::optional<std::string>(std::move(bytes));
}

stdfs::path env_path(const char* name) {
#if defined(_WIN32)
    std::wstring wide;
    for (const char* p = name; *p; ++p) wide.push_back(static_cast<wchar_t>(static_cast<unsigned char>(*p)));
    if (const wchar_t* v = _wgetenv(wide.c_str()); v && *v) return stdfs::path(std::wstring(v));
    return {};
#else
    const char* v = std::getenv(name);
    return v && *v ? stdfs::path(v) : stdfs::path();
#endif
}

std::string ec_text(const std::error_code& ec) {
#if defined(_WIN32)
    if (ec.category() == std::system_category()) return "Windows error " + std::to_string(ec.value());
#endif
    return ec.message();
}

}  // namespace secret_store_detail

using namespace secret_store_detail;

namespace {

constexpr std::size_t kKeyBytes = 32;
constexpr std::size_t kCounterMaxText = 32;          // 20 digits and a line end, with room for a CR and spaces
constexpr auto kLockWait = std::chrono::seconds(5);  // a safety net: the lock is held for milliseconds

thread_local SecretStoreFailure t_last = SecretStoreFailure::None;

enum class Mode { Default, Directory, Memory };

struct State {
    std::mutex mutex;
    Mode mode = Mode::Default;
    bool envChecked = false;
    stdfs::path envDir;  // FA_SECRET_STORE_DIR
    stdfs::path dir;     // secret_store_use_directory
    std::map<std::string, std::string> memory;
};

State& state() {
    static State* s = new State;  // never destroyed: a call from another static's destructor still finds it
    return *s;
}

Error fail(SecretStoreFailure why, std::string message, std::string hint) {
    t_last = why;
    return make_error(std::move(message), std::move(hint));
}

Error fail(SecretStoreFailure why, const Error& error) {
    t_last = why;
    return error;
}

bool id_char(char c, bool upperAllowed) {
    return (c >= 'a' && c <= 'z') || (c >= '0' && c <= '9') || c == '.' || c == '_' || c == '-' ||
           (upperAllowed && c >= 'A' && c <= 'Z');
}

std::string shown_char(char c) {
    const auto u = static_cast<unsigned char>(c);
    if (u < 0x20 || u >= 0x7f) {
        static const char* hex = "0123456789abcdef";
        return std::string("byte 0x") + hex[u >> 4] + hex[u & 15];
    }
    return std::string("'") + c + "'";
}

Result<void> check_app_id(std::string_view appId) {
    const char* hint = "Use the project's id: 1 to 128 characters of A-Z a-z 0-9 . _ -, like com.studio.game.";
    if (appId.empty())
        return fail(SecretStoreFailure::InvalidArgument, "The secret store needs an app id; it is empty", hint);
    if (appId.size() > 128)
        return fail(SecretStoreFailure::InvalidArgument,
                    "The secret store app id is " + std::to_string(appId.size()) + " characters long; 128 is the most",
                    hint);
    for (std::size_t i = 0; i < appId.size(); ++i)
        if (!id_char(appId[i], true))
            return fail(SecretStoreFailure::InvalidArgument,
                        "The secret store app id '" + std::string(appId) + "' has " + shown_char(appId[i]) +
                            " at position " + std::to_string(i) + ", which is not allowed",
                        hint);
    if (appId.front() == '.' || appId.find("..") != std::string_view::npos)
        return fail(SecretStoreFailure::InvalidArgument,
                    "The secret store app id '" + std::string(appId) + "' starts with '.' or contains '..'", hint);
    return {};
}

Result<void> check_name(std::string_view name) {
    const char* hint = "Use 1 to 64 characters of a-z 0-9 . _ - (lower case), like save or save-slot-1.";
    if (name.empty()) return fail(SecretStoreFailure::InvalidArgument, "The secret store item name is empty", hint);
    if (name.size() > 64)
        return fail(SecretStoreFailure::InvalidArgument,
                    "The secret store item name is " + std::to_string(name.size()) + " characters long; 64 is the most",
                    hint);
    for (std::size_t i = 0; i < name.size(); ++i) {
        const char c = name[i];
        if (id_char(c, false)) continue;
        if (c >= 'A' && c <= 'Z') {
            std::string lower(name);
            std::transform(lower.begin(), lower.end(), lower.begin(),
                           [](char ch) { return ch >= 'A' && ch <= 'Z' ? static_cast<char>(ch - 'A' + 'a') : ch; });
            if (std::all_of(lower.begin(), lower.end(), [](char ch) { return id_char(ch, false); }))
                return fail(SecretStoreFailure::InvalidArgument,
                            "The secret store item name '" + std::string(name) +
                                "' has upper-case letters; did you mean '" + lower + "'?",
                            "Names are lower case: Windows and macOS file names ignore case.");
        }
        return fail(SecretStoreFailure::InvalidArgument,
                    "The secret store item name '" + std::string(name) + "' has " + shown_char(c) + " at position " +
                        std::to_string(i) + ", which is not allowed",
                    hint);
    }
    if (name.front() == '.')
        return fail(SecretStoreFailure::InvalidArgument,
                    "The secret store item name '" + std::string(name) + "' starts with '.'", hint);
    return {};
}

// ---- The lock between processes ---------------------------------------------------------------------------------------------
// An OS lock on <folder>/lock (flock / LockFileEx): the system releases it when the holder ends, crash or not, so there is no
// stale lock to take over.
class AppLock {
public:
    AppLock() = default;
    AppLock(const AppLock&) = delete;
    AppLock& operator=(const AppLock&) = delete;
    ~AppLock() { release(); }

    Result<void> take(const stdfs::path& file) {
        const auto deadline = std::chrono::steady_clock::now() + kLockWait;
#if defined(__EMSCRIPTEN__)
        (void)file;
        (void)deadline;
        return {};  // one page, one thread: nothing to lock against (the web backend has its own rules)
#elif defined(_WIN32)
        const stdfs::path osFile = fs::os_path(file);
        for (;;) {
            DWORD error = 0;
            HANDLE h = CreateFileW(osFile.c_str(), GENERIC_READ | GENERIC_WRITE,
                                   FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE, nullptr, OPEN_ALWAYS,
                                   FILE_ATTRIBUTE_NORMAL, nullptr);
            if (h != INVALID_HANDLE_VALUE) {
                OVERLAPPED ov{};
                if (LockFileEx(h, LOCKFILE_EXCLUSIVE_LOCK | LOCKFILE_FAIL_IMMEDIATELY, 0, 1, 0, &ov)) {
                    handle_ = h;
                    return {};
                }
                error = GetLastError();
                CloseHandle(h);
                if (error != ERROR_LOCK_VIOLATION && error != ERROR_IO_PENDING)
                    return fail(SecretStoreFailure::SystemError,
                                "Cannot lock '" + fs::path_to_utf8(file) + "' (Windows error " + std::to_string(error) +
                                    ")",
                                "Check that the folder is on a local disk and writable.");
            } else {
                error = GetLastError();
                // A lock file that is being deleted or scanned answers "access denied" or "sharing violation" for a moment.
                if (error != ERROR_ACCESS_DENIED && error != ERROR_SHARING_VIOLATION)
                    return fail(SecretStoreFailure::SystemError,
                                "Cannot open the lock file '" + fs::path_to_utf8(file) + "' (Windows error " +
                                    std::to_string(error) + ")",
                                "Check that the folder exists and is writable.");
            }
            if (std::chrono::steady_clock::now() >= deadline) return busy(file);
            std::this_thread::sleep_for(std::chrono::milliseconds(10));
        }
#else
        int fd;
        do {
            fd = ::open(file.c_str(), O_RDWR | O_CREAT | O_CLOEXEC, 0600);
        } while (fd < 0 && errno == EINTR);
        if (fd < 0)
            return fail(SecretStoreFailure::SystemError,
                        "Cannot open the lock file '" + fs::path_to_utf8(file) + "': " + std::strerror(errno),
                        "Check that the folder exists and is writable.");
        for (;;) {
            if (::flock(fd, LOCK_EX | LOCK_NB) == 0) {
                fd_ = fd;
                return {};
            }
            const int e = errno;
            if (e == EINTR) continue;
            if (e != EWOULDBLOCK) {
                ::close(fd);
                return fail(SecretStoreFailure::SystemError,
                            "Cannot lock '" + fs::path_to_utf8(file) + "': " + std::strerror(e),
                            "Check that the folder is on a local disk (some network shares refuse locks).");
            }
            if (std::chrono::steady_clock::now() >= deadline) {
                ::close(fd);
                return busy(file);
            }
            std::this_thread::sleep_for(std::chrono::milliseconds(10));
        }
#endif
    }

private:
    static Error busy(const stdfs::path& file) {
        return fail(SecretStoreFailure::Busy,
                    "Another process has held the secret store lock '" + fs::path_to_utf8(file) + "' for " +
                        std::to_string(kLockWait.count()) + " s",
                    "Another copy of the game is saving at the same time: try again in a moment.");
    }
    void release() {
#if defined(_WIN32)
        if (handle_) {
            OVERLAPPED ov{};
            UnlockFileEx(handle_, 0, 1, 0, &ov);
            CloseHandle(handle_);
            handle_ = nullptr;
        }
#elif !defined(__EMSCRIPTEN__)
        if (fd_ >= 0) {
            ::flock(fd_, LOCK_UN);
            ::close(fd_);
            fd_ = -1;
        }
#endif
    }
#if defined(_WIN32)
    HANDLE handle_ = nullptr;
#elif !defined(__EMSCRIPTEN__)
    int fd_ = -1;
#endif
};

// ---- Which backend an app uses ------------------------------------------------------------------------------------------------

enum class Backend { System, File, Memory };

struct Resolved {
    Backend backend = Backend::File;
    Call call;
    bool needsRecord = false;  // the backend record is not written yet: the first write writes it
    SecretStoreInfo info;
    std::optional<Error> error;  // the app cannot use any store now (the failure is in `why`)
    SecretStoreFailure why = SecretStoreFailure::None;
};

std::string file_fallback_warning() {
    return " It does not protect against the player, who can read and edit these files.";
}

// Under the state lock. `appId` may be empty (secret_store_info() with no app: what a new app would get).
Resolved resolve(std::string_view appId) {
    State& s = state();
    Resolved r;
    r.call.appId = appId;
    if (s.mode == Mode::Memory) {
        r.backend = Backend::Memory;
        r.info = {SecretStoreKind::Memory,
                  true,
                  false,
                  "in memory (secret_store_use_memory): forgotten when the process ends",
                  {}};
        return r;
    }
    if (!s.envChecked) {
        s.envDir = env_path("FA_SECRET_STORE_DIR");
        s.envChecked = true;
    }
    const stdfs::path testBase = s.mode == Mode::Directory ? s.dir : s.envDir;
    if (!testBase.empty()) {
        r.backend = Backend::File;
        if (!appId.empty()) r.call.folder = testBase / fs::path_from_utf8(appId) / "secret-store";
        r.needsRecord = !appId.empty();
        r.info = {SecretStoreKind::File, true, false,
                  std::string("files in ") +
                      (s.mode == Mode::Directory ? "the folder of secret_store_use_directory" : "FA_SECRET_STORE_DIR") +
                      " ('" + fs::path_to_utf8(testBase) + "'), never the system store." + file_fallback_warning(),
                  r.call.folder};
        return r;
    }

    const SystemStatus& sys = system_status();
    const stdfs::path base = system_app_data_base();
    if (base.empty()) {
        r.info = {sys.kind, sys.available, sys.hardwareBacked, sys.detail, {}};
        if (!sys.available) {
            r.why = SecretStoreFailure::Unavailable;
            r.error = make_error("The secret store is not available: " + sys.detail,
                                 "Keep what needs it (sealed saves, rollback counters) off on this platform for now.");
        }
        return r;
    }
    const auto system_info = [&](const stdfs::path& folder) {
        return SecretStoreInfo{sys.kind, true, sys.hardwareBacked, sys.detail, folder};
    };
    const auto file_info = [&](const stdfs::path& folder, const std::string& why) {
        return SecretStoreInfo{SecretStoreKind::File, true, false,
                               "files in '" + fs::path_to_utf8(folder.empty() ? base : folder) + "': " + why + "." +
                                   file_fallback_warning(),
                               folder};
    };
    if (appId.empty()) {
        if (sys.available)
            r.info = system_info({});
        else
            r.info = file_info({}, "the system store is not reachable (" + sys.detail + ")");
        return r;
    }

    r.call.folder = base / fs::path_from_utf8(appId) / "secret-store";
    SecretStoreFailure why = SecretStoreFailure::None;
    auto record = read_small_file(r.call.folder / "backend", 64, why);
    if (!record) {
        r.why = why;
        r.error = record.error();
        r.info = {sys.kind, false, false, record.error().message, r.call.folder};
        return r;
    }
    std::string recorded = record->value_or(std::string());
    while (!recorded.empty() && (recorded.back() == '\n' || recorded.back() == '\r' || recorded.back() == ' '))
        recorded.pop_back();
    if (recorded.empty()) {
        r.needsRecord = true;
        if (sys.available) {
            r.backend = Backend::System;
            r.info = system_info(r.call.folder);
        } else {
            r.backend = Backend::File;
            r.info = file_info(r.call.folder, "the system store is not reachable (" + sys.detail + ")");
        }
        return r;
    }
    if (recorded == secret_store_kind_name(SecretStoreKind::File)) {
        r.backend = Backend::File;
        r.info = file_info(r.call.folder, "this app's keys were made there when the system store was not reachable");
        return r;
    }
    if (recorded == secret_store_kind_name(sys.kind)) {
        r.backend = Backend::System;
        r.info = system_info(r.call.folder);
        if (!sys.available) {
            r.info.available = false;
            r.why = SecretStoreFailure::Unavailable;
            r.error = make_error("The " + recorded + " store that holds the keys of '" + std::string(appId) +
                                     "' is not reachable now: " + sys.detail,
                                 "The keys were made there and are never moved to a file. Start the game where that "
                                 "store runs (a desktop session with its keyring), or unlock it, and try again.");
        }
        return r;
    }
    r.info = {sys.kind, false, false,
              "the record '" + fs::path_to_utf8(r.call.folder / "backend") + "' names the store '" + recorded +
                  "', which this system does not have (it has '" + secret_store_kind_name(sys.kind) + "')",
              r.call.folder};
    r.why = SecretStoreFailure::Unavailable;
    r.error = make_error(
        "The keys of '" + std::string(appId) + "' are in a store this system does not have: " + r.info.detail,
        "The folder was copied from another system or the record was edited. Put the original back; "
        "or remove the folder to start with new keys (whatever was sealed with the old ones is lost).");
    return r;
}

// Creates the app's folder and, before the first item, the backend record (so an item never exists without the record that
// says where it is).
Result<void> prepare_folder(Resolved& r) {
    if (r.backend == Backend::Memory) return {};
    std::error_code ec;
    stdfs::create_directories(fs::os_path(r.call.folder), ec);
    if (ec)
        return fail(SecretStoreFailure::SystemError,
                    "Cannot create the secret store folder '" + fs::path_to_utf8(r.call.folder) + "': " + ec_text(ec),
                    "Check that the user's app data folder is writable.");
    if (!r.needsRecord) return {};
    const char* kind = r.backend == Backend::File ? secret_store_kind_name(SecretStoreKind::File)
                                                  : secret_store_kind_name(system_status().kind);
    auto wrote = fs::write_private(fs::path_to_utf8(r.call.folder / "backend"), std::string(kind) + "\n");
    if (!wrote) return fail(SecretStoreFailure::Busy, wrote.error());
    r.needsRecord = false;
    return {};
}

std::string memory_key(std::string_view appId, Item item, std::string_view name) {
    return std::string(appId) + "\n" + item_account(item, name);
}

stdfs::path item_file(const Resolved& r, Item item, std::string_view name) {
    return r.call.folder / fs::path_from_utf8(std::string(name) + (item == Item::Key ? ".key" : ".counter"));
}

Result<std::optional<std::string>> read_item(const Resolved& r, Item item, std::string_view name) {
    SecretStoreFailure why = SecretStoreFailure::SystemError;
    Result<std::optional<std::string>> got = std::optional<std::string>();
    switch (r.backend) {
        case Backend::Memory: {
            const auto& m = state().memory;
            const auto it = m.find(memory_key(r.call.appId, item, name));
            return it == m.end() ? std::optional<std::string>() : std::optional<std::string>(it->second);
        }
        case Backend::File:
            got = read_small_file(item_file(r, item, name), item == Item::Key ? kKeyBytes * 2 : kCounterMaxText, why);
            break;
        case Backend::System: got = system_read(r.call, item, name, why); break;
    }
    if (!got) return fail(why, got.error());
    return got;
}

Result<void> write_item(const Resolved& r, Item item, std::string_view name, std::string_view bytes) {
    SecretStoreFailure why = SecretStoreFailure::SystemError;
    Result<void> done;
    switch (r.backend) {
        case Backend::Memory: state().memory[memory_key(r.call.appId, item, name)] = std::string(bytes); return {};
        case Backend::File: {
            const std::string path = fs::path_to_utf8(item_file(r, item, name));
            // A key is only ever created (never replaced: what was sealed with it would be lost); a counter is replaced
            // atomically (temporary file + rename, retried while a reader holds the old one on Windows).
            done = item == Item::Key ? fs::write_private_new(path, bytes) : fs::write_private(path, bytes);
            why = SecretStoreFailure::Busy;
            break;
        }
        case Backend::System: done = system_write(r.call, item, name, bytes, why); break;
    }
    if (!done) return fail(why, done.error());
    return {};
}

Result<void> erase_item(const Resolved& r, Item item, std::string_view name) {
    switch (r.backend) {
        case Backend::Memory: state().memory.erase(memory_key(r.call.appId, item, name)); return {};
        case Backend::File: {
            const stdfs::path file = item_file(r, item, name);
            std::error_code ec;
            fs::remove_file(fs::os_path(file), ec);
            if (ec && ec != std::errc::no_such_file_or_directory)
                return fail(fs::is_sharing_violation(ec) ? SecretStoreFailure::Busy : SecretStoreFailure::SystemError,
                            "Cannot remove '" + fs::path_to_utf8(file) + "': " + ec_text(ec),
                            "Close any program that has it open and try again.");
            return {};
        }
        case Backend::System: {
            SecretStoreFailure why = SecretStoreFailure::SystemError;
            auto done = system_erase(r.call, item, name, why);
            if (!done) return fail(why, done.error());
            return {};
        }
    }
    return {};
}

Result<std::uint64_t> parse_counter(std::string text, const Resolved& r, std::string_view name) {
    while (!text.empty() && (text.back() == '\n' || text.back() == '\r' || text.back() == ' ')) text.pop_back();
    std::uint64_t value = 0;
    bool ok = !text.empty() && text.size() <= 20;
    for (char c : text) {
        if (!ok) break;
        if (c < '0' || c > '9') {
            ok = false;
            break;
        }
        const auto digit = static_cast<std::uint64_t>(c - '0');
        if (value > (std::numeric_limits<std::uint64_t>::max() - digit) / 10) {
            ok = false;
            break;
        }
        value = value * 10 + digit;
    }
    if (!ok)
        return fail(SecretStoreFailure::Damaged,
                    "The secret store counter '" + std::string(name) + "' of '" + std::string(r.call.appId) +
                        "' does not hold a number (" + secret_store_kind_name(r.info.kind) + ")",
                    "It was edited or damaged. It is never replaced by itself: erase it with secret_store_erase to "
                    "start over at 0.");
    return value;
}

Result<std::uint64_t> read_counter(const Resolved& r, std::string_view name) {
    auto got = read_item(r, Item::Counter, name);
    if (!got) return got.error();
    if (!got->has_value()) return std::uint64_t(0);
    return parse_counter(**got, r, name);
}

template <class T>
Result<T> resolved_error(const Resolved& r) {
    t_last = r.why;
    return *r.error;
}

}  // namespace

// ---- Public API ---------------------------------------------------------------------------------------------------------------

const char* secret_store_kind_name(SecretStoreKind kind) {
    switch (kind) {
        case SecretStoreKind::None: return "none";
        case SecretStoreKind::Keychain: return "keychain";
        case SecretStoreKind::DpapiCredman: return "dpapi+credman";
        case SecretStoreKind::SecretService: return "secret-service";
        case SecretStoreKind::AndroidKeystore: return "android-keystore";
        case SecretStoreKind::WebCrypto: return "webcrypto";
        case SecretStoreKind::File: return "file";
        case SecretStoreKind::Memory: return "memory";
    }
    return "none";
}

SecretStoreFailure secret_store_last_failure() { return t_last; }

Result<SecretBytes> secret_store_derive(std::string_view appId, std::string_view name,
                                        std::span<const std::uint8_t> info) {
    t_last = SecretStoreFailure::None;
    if (auto ok = check_app_id(appId); !ok) return ok.error();
    if (auto ok = check_name(name); !ok) return ok.error();
    std::lock_guard<std::mutex> guard(state().mutex);
    Resolved r = resolve(appId);
    if (r.error) return resolved_error<SecretBytes>(r);

    auto got = read_item(r, Item::Key, name);
    if (!got) return got.error();
    std::string key = got->value_or(std::string());
    if (!got->has_value()) {
        if (auto ok = prepare_folder(r); !ok) return ok.error();
        AppLock lock;
        if (r.backend != Backend::Memory) {
            if (auto ok = lock.take(r.call.folder / "lock"); !ok) return ok.error();
        }
        // Another process may have made it while this one waited for the lock: read again before making one.
        auto again = read_item(r, Item::Key, name);
        if (!again) return again.error();
        if (again->has_value()) {
            key = **again;
        } else {
            key.assign(kKeyBytes, '\0');
            auto random =
                crypto::random_bytes(std::span<std::uint8_t>(reinterpret_cast<std::uint8_t*>(key.data()), kKeyBytes));
            if (!random) return fail(SecretStoreFailure::SystemError, random.error());
            if (auto wrote = write_item(r, Item::Key, name, key); !wrote) {
                crypto::secure_zero(key.data(), key.size());
                return wrote.error();
            }
        }
        if (again->has_value()) crypto::secure_zero((*again)->data(), (*again)->size());
    }
    if (got->has_value()) crypto::secure_zero((*got)->data(), (*got)->size());
    if (key.size() != kKeyBytes) {
        const std::size_t size = key.size();
        crypto::secure_zero(key.data(), key.size());
        return fail(SecretStoreFailure::Damaged,
                    "The secret store key '" + std::string(name) + "' of '" + std::string(appId) + "' has " +
                        std::to_string(size) + " bytes, not 32 (" + secret_store_kind_name(r.info.kind) + ")",
                    "It was changed or damaged. It is never replaced by itself (whatever was sealed with it would be "
                    "lost): restore it from a backup, or erase it with secret_store_erase to start over.");
    }
    const crypto::Digest out =
        crypto::hmac_sha256(crypto::ByteView(reinterpret_cast<const std::uint8_t*>(key.data()), key.size()), info);
    crypto::secure_zero(key.data(), key.size());
    SecretBytes bytes;
    std::copy(out.begin(), out.end(), bytes.begin());
    return bytes;
}

Result<SecretBytes> secret_store_derive(std::string_view appId, std::string_view name, std::string_view info) {
    return secret_store_derive(appId, name, crypto::as_bytes(info));
}

void secret_store_prepare(std::string_view appId, const std::vector<std::string>& names,
                          std::function<void(Result<void>)> done) {
    t_last = SecretStoreFailure::None;
    Result<void> outcome = check_app_id(appId);
    for (const std::string& name : names) {
        if (!outcome) break;
        outcome = check_name(name);
    }
    // Nothing to load on this platform: the system stores answer synchronously (the web's backend loads here).
    if (done) done(std::move(outcome));
}

Result<std::uint64_t> secret_store_counter(std::string_view appId, std::string_view name) {
    t_last = SecretStoreFailure::None;
    if (auto ok = check_app_id(appId); !ok) return ok.error();
    if (auto ok = check_name(name); !ok) return ok.error();
    std::lock_guard<std::mutex> guard(state().mutex);
    const Resolved r = resolve(appId);
    if (r.error) return resolved_error<std::uint64_t>(r);
    return read_counter(r, name);
}

Result<std::uint64_t> secret_store_raise_counter(std::string_view appId, std::string_view name, std::uint64_t value) {
    t_last = SecretStoreFailure::None;
    if (auto ok = check_app_id(appId); !ok) return ok.error();
    if (auto ok = check_name(name); !ok) return ok.error();
    std::lock_guard<std::mutex> guard(state().mutex);
    Resolved r = resolve(appId);
    if (r.error) return resolved_error<std::uint64_t>(r);
    if (auto ok = prepare_folder(r); !ok) return ok.error();
    AppLock lock;
    if (r.backend != Backend::Memory) {
        if (auto ok = lock.take(r.call.folder / "lock"); !ok) return ok.error();
    }
    auto current = read_counter(r, name);
    if (!current) return current.error();
    if (value < *current)
        return fail(
            SecretStoreFailure::Refused,
            "The secret store counter '" + std::string(name) + "' of '" + std::string(appId) + "' is at " +
                std::to_string(*current) + "; " + std::to_string(value) + " is lower and was refused",
            "A counter only goes up. Data that carries a lower value is older than the last one written: it was "
            "put back from a copy.");
    if (value == *current) return value;
    if (auto wrote = write_item(r, Item::Counter, name, std::to_string(value) + "\n"); !wrote) return wrote.error();
    return value;
}

Result<void> secret_store_erase(std::string_view appId, std::string_view name) {
    t_last = SecretStoreFailure::None;
    if (auto ok = check_app_id(appId); !ok) return ok.error();
    if (auto ok = check_name(name); !ok) return ok.error();
    std::lock_guard<std::mutex> guard(state().mutex);
    Resolved r = resolve(appId);
    if (r.error) return resolved_error<void>(r);
    AppLock lock;
    if (r.backend != Backend::Memory) {
        std::error_code ec;
        if (!stdfs::exists(fs::os_path(r.call.folder), ec) && r.backend == Backend::File)
            return {};  // nothing was made
        if (stdfs::exists(fs::os_path(r.call.folder), ec)) {
            if (auto ok = lock.take(r.call.folder / "lock"); !ok) return ok.error();
        }
    }
    if (auto ok = erase_item(r, Item::Key, name); !ok) return ok;
    return erase_item(r, Item::Counter, name);
}

SecretStoreInfo secret_store_info(std::string_view appId) {
    t_last = SecretStoreFailure::None;
    if (!appId.empty()) {
        if (auto ok = check_app_id(appId); !ok) {
            t_last = SecretStoreFailure::None;
            return {SecretStoreKind::None, false, false, ok.error().message, {}};
        }
    }
    std::lock_guard<std::mutex> guard(state().mutex);
    return resolve(appId).info;
}

void secret_store_use_directory(const stdfs::path& base) {
    std::lock_guard<std::mutex> guard(state().mutex);
    state().mode = Mode::Directory;
    state().dir = base;
}

void secret_store_use_memory() {
    std::lock_guard<std::mutex> guard(state().mutex);
    State& s = state();
    for (auto& [key, value] : s.memory) crypto::secure_zero(value.data(), value.size());
    s.memory.clear();
    s.mode = Mode::Memory;
}

void secret_store_use_system() {
    std::lock_guard<std::mutex> guard(state().mutex);
    State& s = state();
    s.mode = Mode::Default;
    s.envChecked = false;
}

}  // namespace fa
