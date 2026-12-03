// The secret store's portable half (fa/platform/secret_store.h): names, the per-app backend record, the lock between
// processes, the marks, key creation, counters, the HMAC, and the file and memory backends. The system stores are in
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
    const char* prefix = "factoria.key.";
    switch (item) {
        case Item::Key: break;
        case Item::Counter: prefix = "factoria.counter."; break;
        case Item::KeyMark: prefix = "factoria.key-made."; break;
        case Item::CounterMark: prefix = "factoria.counter-made."; break;
    }
    return std::string(prefix) + std::string(name);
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

std::string kind_new_record() { return secret_store_kind_name(system_status().kind); }

std::optional<std::string> kind_record_status(std::string_view recorded) {
    const SystemStatus& sys = system_status();
    if (recorded != secret_store_kind_name(sys.kind)) return std::nullopt;
    return sys.available ? std::string() : sys.detail;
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
    stdfs::path dir;  // secret_store_use_directory
    std::map<std::string, std::string> memory;
    FakeSystem* fake = nullptr;  // use_fake_system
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
            bool openRefused = false;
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
                openRefused = error == ERROR_ACCESS_DENIED;
            }
            if (std::chrono::steady_clock::now() >= deadline) {
                // Still "access denied" after the whole wait: not a moment of somebody else's, the file is refused to us.
                if (openRefused)
                    return fail(SecretStoreFailure::SystemError,
                                "Cannot open the lock file '" + fs::path_to_utf8(file) +
                                    "': access is denied (Windows error 5), and it still was after " +
                                    std::to_string(kLockWait.count()) + " s",
                                "Check that this user may write the folder and the file, and that the lock is a file.");
                return busy(file);
            }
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

// ---- The system store, or a test's fake one (use_fake_system). All under the state lock. -------------------------------------

std::string memory_key(std::string_view appId, Item item, std::string_view name) {
    return std::string(appId) + "\n" + item_account(item, name);
}

const SystemStatus& sys_status() {
    const FakeSystem* f = state().fake;
    return f ? f->status : system_status();
}

stdfs::path sys_base() {
    const FakeSystem* f = state().fake;
    return f ? f->base : system_app_data_base();
}

std::string sys_new_record() {
    if (const FakeSystem* f = state().fake)
        return f->newRecord.empty() ? std::string(secret_store_kind_name(f->status.kind)) : f->newRecord;
    return system_new_record();
}

std::optional<std::string> sys_record_status(std::string_view recorded) {
    if (const FakeSystem* f = state().fake) {
        if (recorded == sys_new_record()) return f->status.available ? std::string() : f->status.detail;
        const auto it = f->recordStatus.find(std::string(recorded));
        if (it != f->recordStatus.end()) return it->second;
        return std::nullopt;
    }
    return system_record_status(recorded);
}

Result<std::optional<std::string>> sys_read(const Call& call, Item item, std::string_view name,
                                            SecretStoreFailure& why) {
    if (FakeSystem* f = state().fake) {
        if (!f->status.available) {
            why = SecretStoreFailure::Unavailable;
            return make_error("The fake system store is not available: " + f->status.detail, "A test set it so.");
        }
        if (!f->locked.empty()) return std::optional<std::string>();  // what libsecret answers for a locked collection
        const auto it = f->items.find(memory_key(call.appId, item, name));
        return it == f->items.end() ? std::optional<std::string>() : std::optional<std::string>(it->second);
    }
    return system_read(call, item, name, why);
}

Result<void> sys_confirm_gone(const Call& call, Item item, std::string_view name, SecretStoreFailure& why) {
    if (const FakeSystem* f = state().fake) {
        if (f->locked.empty()) return {};
        why = SecretStoreFailure::Unavailable;
        return make_error("The fake system store is locked: " + f->locked, "Unlock the keyring and try again.");
    }
#if defined(FA_SECRET_STORE_SYSTEM_CONFIRMS_GONE)
    return system_confirm_gone(call, item, name, why);
#else
    (void)call;
    (void)item;
    (void)name;
    (void)why;
    return {};
#endif
}

Result<void> sys_write(const Call& call, Item item, std::string_view name, std::string_view bytes,
                       SecretStoreFailure& why) {
    if (FakeSystem* f = state().fake) {
        if (!f->status.available) {
            why = SecretStoreFailure::Unavailable;
            return make_error("The fake system store is not available: " + f->status.detail, "A test set it so.");
        }
        f->items[memory_key(call.appId, item, name)] = std::string(bytes);
        return {};
    }
    return system_write(call, item, name, bytes, why);
}

Result<void> sys_erase(const Call& call, Item item, std::string_view name, SecretStoreFailure& why) {
    if (FakeSystem* f = state().fake) {
        f->items.erase(memory_key(call.appId, item, name));
        return {};
    }
    return system_erase(call, item, name, why);
}

// Before the process lock: the first probe of the system store may take long (secret_store_impl.h, SystemStatus), and a
// call that only waits for the lock must not wait for it too.
void probe_system_store() {
    bool real = false;
    {
        std::lock_guard<std::mutex> guard(state().mutex);
        real = state().mode == Mode::Default && !state().fake;
    }
    if (real) (void)system_status();
}

// ---- Which backend an app uses ------------------------------------------------------------------------------------------------

enum class Backend { System, File, Memory };

struct Resolved {
    Backend backend = Backend::File;
    Call call;
    bool needsRecord = false;         // the backend record is not written yet: written once the first item is stored
    bool marksInStore = false;        // the marks are items of the system store (the web)
    bool derivesItself = false;       // SystemStatus::derivesItself of the system store in use
    bool makesKeysInPrepare = false;  // SystemStatus::makesKeysInPrepare of the system store in use
    SecretStoreInfo info;
    std::optional<Error> error;  // the app cannot use any store now (the failure is in `why`)
    SecretStoreFailure why = SecretStoreFailure::None;
};

std::string file_fallback_warning() {
    return " It does not protect against the player, who can read and edit these files.";
}

// The app's backend record ("" when there is none), trimmed.
Result<std::string> read_record(const stdfs::path& folder, SecretStoreFailure& why) {
    auto record = read_small_file(folder / "backend", 64, why);
    if (!record) return record.error();
    std::string recorded = record->value_or(std::string());
    while (!recorded.empty() && (recorded.back() == '\n' || recorded.back() == '\r' || recorded.back() == ' '))
        recorded.pop_back();
    return recorded;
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
    if (s.mode == Mode::Directory) {
        // The test seam: always files there, no record (nothing to choose between).
        r.backend = Backend::File;
        if (!appId.empty()) r.call.folder = s.dir / fs::path_from_utf8(appId) / "secret-store";
        r.info = {SecretStoreKind::File, true, false,
                  "files in the folder of secret_store_use_directory ('" + fs::path_to_utf8(s.dir) +
                      "'), never the system store." + file_fallback_warning(),
                  r.call.folder};
        return r;
    }

    const SystemStatus& sys = sys_status();
    const stdfs::path base = sys_base();
    const auto use_system = [&](const stdfs::path& folder) {
        r.backend = Backend::System;
        r.marksInStore = sys.marksInStore;
        r.derivesItself = sys.derivesItself && !s.fake;  // a fake store keeps its keys as items
        r.makesKeysInPrepare = sys.makesKeysInPrepare && !s.fake;
        r.info = SecretStoreInfo{sys.kind, sys.available, sys.hardwareBacked, sys.detail, folder};
    };
    const auto file_info = [&](const stdfs::path& folder, const std::string& why) {
        return SecretStoreInfo{SecretStoreKind::File, true, false,
                               "files in '" + fs::path_to_utf8(folder.empty() ? base : folder) + "': " + why + "." +
                                   file_fallback_warning(),
                               folder};
    };
    const auto unavailable = [&](std::string message, std::string hint) {
        r.info.available = false;
        r.why = SecretStoreFailure::Unavailable;
        r.error = make_error(std::move(message), std::move(hint));
    };
    if (base.empty()) {
        // No folder (the web; Android without its activity; HOME or LOCALAPPDATA unset): the system store or nothing. No
        // record, no lock file, no fallback (a key file would have nowhere to go but the current folder).
        use_system({});
        if (!sys.available)
            unavailable("The secret store is not available: " + sys.detail,
                        "Keep what needs it (sealed saves, rollback counters) off until the store answers.");
        return r;
    }
    if (appId.empty()) {
        if (sys.available || !sys.fileFallback)
            use_system({});
        else
            r.info = file_info({}, "the system store is not reachable (" + sys.detail + ")");
        return r;
    }

    const stdfs::path folder = base / fs::path_from_utf8(appId) / "secret-store";
    r.call.folder = folder;
    SecretStoreFailure why = SecretStoreFailure::None;
    auto recorded = read_record(folder, why);
    if (!recorded) {
        r.why = why;
        r.error = recorded.error();
        r.info = {sys.kind, false, false, recorded.error().message, folder};
        return r;
    }
    if (recorded->empty()) {
        r.needsRecord = true;
        if (sys.available) {
            use_system(folder);
        } else if (!sys.fileFallback) {
            use_system(folder);
            unavailable("The secret store is not available: " + sys.detail,
                        "There is no file fallback on this platform (a key made in a file would be lost when the "
                        "system store answers again). Try again once it does.");
        } else {
            r.backend = Backend::File;
            r.info = file_info(folder, "the system store is not reachable (" + sys.detail + ")");
        }
        return r;
    }
    if (*recorded == secret_store_kind_name(SecretStoreKind::File)) {
        r.backend = Backend::File;
        r.info = file_info(folder, "this app's keys were made there when the system store was not reachable");
        return r;
    }
    const std::optional<std::string> status = sys_record_status(*recorded);
    if (status) {
        use_system(folder);
        r.call.record = *recorded;
        if (!status->empty()) {
            unavailable("The '" + *recorded + "' store that holds the keys of '" + std::string(appId) +
                            "' is not reachable now: " + *status,
                        "The keys were made there and are never moved. Start the game where that store runs (a "
                        "desktop session with its keyring, the same signed build), or unlock it, and try again.");
            r.info.detail = *status;
        }
        return r;
    }
    r.info = {sys.kind, false, false,
              "the record '" + fs::path_to_utf8(folder / "backend") + "' names the store '" + *recorded +
                  "', which this system does not have (it has '" + sys_new_record() + "')",
              folder};
    r.why = SecretStoreFailure::Unavailable;
    r.error = make_error(
        "The keys of '" + std::string(appId) + "' are in a store this system does not have: " + r.info.detail,
        "The folder was copied from another system or the record was edited. Put the original back; "
        "or remove the folder to start with new keys (whatever was sealed with the old ones is lost).");
    return r;
}

// ---- Items: the system store, files, memory; the marks ------------------------------------------------------------------------

bool is_mark(Item item) { return item == Item::KeyMark || item == Item::CounterMark; }

stdfs::path item_file(const Resolved& r, Item item, std::string_view name) {
    const char* suffix = ".key";
    switch (item) {
        case Item::Key: break;
        case Item::Counter: suffix = ".counter"; break;
        case Item::KeyMark: suffix = ".key-made"; break;
        case Item::CounterMark: suffix = ".counter-made"; break;
    }
    return r.call.folder / fs::path_from_utf8(std::string(name) + suffix);
}

std::size_t item_max_bytes(Item item) {
    switch (item) {
        case Item::Key: return kKeyBytes * 2;
        case Item::Counter: return kCounterMaxText;
        default: return 16;
    }
}

// Where an item is: memory, a file of the app's folder (the file backend's items; every mark of a store with a folder), the
// system store, or nowhere (a mark where there is no folder and the store keeps none).
enum class Place { Memory, File, System, Nowhere };

Place place_of(const Resolved& r, Item item) {
    if (r.backend == Backend::Memory) return Place::Memory;
    if (r.backend == Backend::File) return Place::File;
    if (!is_mark(item)) return Place::System;
    if (r.marksInStore) return Place::System;
    return r.call.folder.empty() ? Place::Nowhere : Place::File;
}

Result<std::optional<std::string>> read_item(const Resolved& r, Item item, std::string_view name) {
    SecretStoreFailure why = SecretStoreFailure::SystemError;
    Result<std::optional<std::string>> got = std::optional<std::string>();
    switch (place_of(r, item)) {
        case Place::Memory: {
            const auto& m = state().memory;
            const auto it = m.find(memory_key(r.call.appId, item, name));
            return it == m.end() ? std::optional<std::string>() : std::optional<std::string>(it->second);
        }
        case Place::File: got = read_small_file(item_file(r, item, name), item_max_bytes(item), why); break;
        case Place::System: got = sys_read(r.call, item, name, why); break;
        case Place::Nowhere: return std::optional<std::string>();
    }
    if (!got) return fail(why, got.error());
    return got;
}

Result<void> write_item(const Resolved& r, Item item, std::string_view name, std::string_view bytes) {
    SecretStoreFailure why = SecretStoreFailure::SystemError;
    Result<void> done;
    switch (place_of(r, item)) {
        case Place::Memory: state().memory[memory_key(r.call.appId, item, name)] = std::string(bytes); return {};
        case Place::File: {
            const std::string path = fs::path_to_utf8(item_file(r, item, name));
            // A key is only ever created (never replaced: what was sealed with it would be lost), complete or not at all; a
            // counter or a mark is replaced atomically (temporary file + rename, retried while a reader holds the old one on
            // Windows).
            done = item == Item::Key ? fs::write_private_new(path, bytes) : fs::write_private(path, bytes);
            why = SecretStoreFailure::Busy;
            break;
        }
        case Place::System: done = sys_write(r.call, item, name, bytes, why); break;
        case Place::Nowhere: return {};
    }
    if (!done) return fail(why, done.error());
    return {};
}

Result<void> erase_item(const Resolved& r, Item item, std::string_view name) {
    switch (place_of(r, item)) {
        case Place::Memory: state().memory.erase(memory_key(r.call.appId, item, name)); return {};
        case Place::File: {
            const stdfs::path file = item_file(r, item, name);
            std::error_code ec;
            fs::remove_file(fs::os_path(file), ec);
            if (ec && ec != std::errc::no_such_file_or_directory)
                return fail(fs::is_sharing_violation(ec) ? SecretStoreFailure::Busy : SecretStoreFailure::SystemError,
                            "Cannot remove '" + fs::path_to_utf8(file) + "': " + ec_text(ec),
                            "Close any program that has it open and try again.");
            return {};
        }
        case Place::System: {
            SecretStoreFailure why = SecretStoreFailure::SystemError;
            auto done = sys_erase(r.call, item, name, why);
            if (!done) return fail(why, done.error());
            return {};
        }
        case Place::Nowhere: return {};
    }
    return {};
}

Result<bool> has_item(const Resolved& r, Item item, std::string_view name) {
    auto got = read_item(r, item, name);
    if (!got) return got.error();
    const bool there = got->has_value();
    if (there) crypto::secure_zero((*got)->data(), (*got)->size());
    return there;
}

// Makes the mark when it is not there (the mark's bytes say nothing; any non-empty file is a mark).
Result<void> ensure_mark(const Resolved& r, Item mark, std::string_view name) {
    auto there = has_item(r, mark, name);
    if (!there) return there.error();
    if (*there) return {};
    return write_item(r, mark, name, "1\n");
}

// ---- The lock between processes and the record ----------------------------------------------------------------------------------

// Creates the app's folder and takes its lock (nothing to do for memory and where there is no folder). A record another
// process wrote while this one waited is taken: the same store, or a Busy failure that changes nothing.
Result<void> lock_app(Resolved& r, AppLock& lock) {
    if (r.backend == Backend::Memory || r.call.folder.empty()) return {};
    std::error_code ec;
    stdfs::create_directories(fs::os_path(r.call.folder), ec);
    if (ec)
        return fail(SecretStoreFailure::SystemError,
                    "Cannot create the secret store folder '" + fs::path_to_utf8(r.call.folder) + "': " + ec_text(ec),
                    "Check that the user's app data folder is writable.");
    if (auto ok = lock.take(r.call.folder / "lock"); !ok) return ok.error();
    if (!r.needsRecord) return {};
    SecretStoreFailure why = SecretStoreFailure::None;
    auto recorded = read_record(r.call.folder, why);
    if (!recorded) return fail(why, recorded.error());
    if (recorded->empty()) return {};
    r.needsRecord = false;
    const bool same = r.backend == Backend::File
                          ? *recorded == secret_store_kind_name(SecretStoreKind::File)
                          : (*recorded != secret_store_kind_name(SecretStoreKind::File) &&
                             sys_record_status(*recorded) == std::optional<std::string>(std::string()));
    if (!same)
        return fail(SecretStoreFailure::Busy,
                    "Another copy of the game recorded the store of '" + std::string(r.call.appId) + "' ('" +
                        *recorded + "') while this call waited for the lock; nothing was changed",
                    "Try again: the next call uses the recorded store.");
    if (r.backend == Backend::System) r.call.record = *recorded;
    return {};
}

// Under the app's lock, once an item is stored: the record, when the app has none yet (never rewritten).
Result<void> write_record(Resolved& r) {
    if (!r.needsRecord) return {};
    const std::string text =
        r.backend == Backend::File ? std::string(secret_store_kind_name(SecretStoreKind::File)) : sys_new_record();
    auto wrote = fs::write_private(fs::path_to_utf8(r.call.folder / "backend"), text + "\n");
    if (!wrote) return fail(SecretStoreFailure::Busy, wrote.error());  // the item is stored; the next call writes it
    r.needsRecord = false;
    if (r.backend == Backend::System) r.call.record = text;
    return {};
}

// ---- Counters ---------------------------------------------------------------------------------------------------------------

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
                    "start over.");
    return value;
}

// Before an item of the system store is reported lost: a store that may only hide it now (a locked keyring) is Unavailable.
Result<void> confirm_gone(const Resolved& r, Item item, std::string_view name) {
    if (place_of(r, item) != Place::System) return {};
    SecretStoreFailure why = SecretStoreFailure::Unavailable;
    if (auto ok = sys_confirm_gone(r.call, item, name, why); !ok) return fail(why, ok.error());
    return {};
}

Error counter_lost(const Resolved& r, std::string_view name, const char* evidence) {
    if (auto seen = confirm_gone(r, Item::Counter, name); !seen) return seen.error();
    return fail(SecretStoreFailure::CounterLost,
                "The secret store counter '" + std::string(name) + "' of '" + std::string(r.call.appId) +
                    "' was made and is gone now (" + evidence + ", " + secret_store_kind_name(r.info.kind) +
                    "): it is not taken as a first run",
                "It was removed by hand (the OS lists it with its other passwords) or lost with a backup restored "
                "without it. A save that relies on it cannot be checked: decide what to do (tell the player), then "
                "secret_store_erase(name) starts the counter over.");
}

// The counter: nothing when it was never made; CounterLost when it was made and is gone (its mark is there, or the key of the
// same name, which is made together with it).
Result<std::optional<std::uint64_t>> read_counter(const Resolved& r, std::string_view name) {
    auto got = read_item(r, Item::Counter, name);
    if (!got) return got.error();
    if (got->has_value()) {
        auto value = parse_counter(**got, r, name);
        if (!value) return value.error();
        return std::optional<std::uint64_t>(*value);
    }
    auto marked = has_item(r, Item::CounterMark, name);
    if (!marked) return marked.error();
    if (*marked) return counter_lost(r, name, "its mark is there");
    auto key = has_item(r, Item::Key, name);
    if (!key) return key.error();
    if (*key) return counter_lost(r, name, "the key of the same name is there");
    return std::optional<std::uint64_t>();
}

// Under the app's lock, before a new key: the counter of the same name at 0 when it was never made.
Result<void> make_counter_with_key(const Resolved& r, std::string_view name) {
    auto got = read_item(r, Item::Counter, name);
    if (!got) return got.error();
    if (got->has_value()) return ensure_mark(r, Item::CounterMark, name);
    auto marked = has_item(r, Item::CounterMark, name);
    if (!marked) return marked.error();
    if (*marked) return {};  // lost: left for the counter's own calls to report, never made again here
    if (auto wrote = write_item(r, Item::Counter, name, "0\n"); !wrote) return wrote;
    return write_item(r, Item::CounterMark, name, "1\n");
}

// ---- Keys -------------------------------------------------------------------------------------------------------------------

Error key_lost(const Resolved& r, std::string_view name) {
    if (auto seen = confirm_gone(r, Item::Key, name); !seen) return seen.error();
    return fail(SecretStoreFailure::KeyLost,
                "The secret store key '" + std::string(name) + "' of '" + std::string(r.call.appId) +
                    "' was made and is gone now (" + secret_store_kind_name(r.info.kind) +
                    "): no new key is made, since whatever was sealed with the old one would silently stop opening",
                "It was removed by hand (the OS lists it with its other passwords) or lost with a backup restored "
                "without it. Decide what to do with what it sealed (tell the player), then secret_store_erase(name) "
                "and the next derive makes a new key.");
}

Error key_damaged(const Resolved& r, std::string_view name, std::size_t size) {
    return fail(SecretStoreFailure::Damaged,
                "The secret store key '" + std::string(name) + "' of '" + std::string(r.call.appId) + "' has " +
                    std::to_string(size) + " bytes, not 32 (" + secret_store_kind_name(r.info.kind) + ")",
                "It was changed or damaged. It is never replaced by itself (whatever was sealed with it would be "
                "lost): restore it from a backup, or erase it with secret_store_erase to start over.");
}

struct SecretText {  // a key's bytes, wiped when it goes or is replaced
    // Like std::optional<std::string>, but a string and a flag: GCC 14 reports -Wmaybe-uninitialized for the optional's
    // destructor once derive_locked is inlined.
    struct Bytes {
        std::string text;
        bool present = false;
        explicit operator bool() const { return present; }
        std::string& operator*() { return text; }
        const std::string& operator*() const { return text; }
        std::string* operator->() { return &text; }
        const std::string* operator->() const { return &text; }
        void reset() {
            crypto::secure_zero(text.data(), text.size());
            text.clear();
            present = false;
        }
        Bytes& operator=(std::optional<std::string>&& value) {
            reset();
            if (value) *this = std::move(*value);
            return *this;
        }
        Bytes& operator=(std::string&& value) {
            reset();
            text = std::move(value);
            present = true;
            return *this;
        }
    } bytes;
    SecretText() = default;
    SecretText(const SecretText&) = delete;
    SecretText& operator=(const SecretText&) = delete;
    ~SecretText() { wipe(); }
    void wipe() { bytes.reset(); }
};

SecretBytes hmac_of(const std::string& key, std::span<const std::uint8_t> info) {
    const crypto::Digest out =
        crypto::hmac_sha256(crypto::ByteView(reinterpret_cast<const std::uint8_t*>(key.data()), key.size()), info);
    SecretBytes bytes;
    std::copy(out.begin(), out.end(), bytes.begin());
    return bytes;
}

// HMAC of `info` under a key that is there (derivesItself stores compute it themselves).
Result<SecretBytes> derive_with(const Resolved& r, std::string_view name, std::span<const std::uint8_t> info,
                                const SecretText& key) {
#if defined(FA_SECRET_STORE_SYSTEM_DERIVES)
    if (r.backend == Backend::System && r.derivesItself && !state().fake) {
        SecretStoreFailure why = SecretStoreFailure::SystemError;
        auto got = system_derive(r.call, name, info, false, why);
        if (!got) return fail(why, got.error());
        if (!got->has_value()) return key_lost(r, name);  // removed between the check and the HMAC
        return **got;
    }
#endif
    (void)r;
    (void)name;
    return hmac_of(*key.bytes, info);
}

// Under the state lock.
Result<SecretBytes> derive_locked(Resolved& r, std::string_view name, std::span<const std::uint8_t> info) {
    SecretText key;
    {
        auto got = read_item(r, Item::Key, name);
        if (!got) return got.error();
        key.bytes = std::move(*got);
    }
    const bool ownBytes = !(r.backend == Backend::System && r.derivesItself);
    if (key.bytes) {
        bool fix = r.needsRecord;
        if (!fix) {
            auto marked = has_item(r, Item::KeyMark, name);
            if (!marked) return marked.error();
            fix = !*marked;
        }
        const bool wrongSize = ownBytes && key.bytes->size() != kKeyBytes;
        if (fix || wrongSize) {
            AppLock lock;
            if (auto ok = lock_app(r, lock); !ok) return ok.error();
            if (wrongSize) {
                // Read again under the lock: another process may have been creating it (a file appears complete, but a
                // system store may answer half-way through another's write).
                key.wipe();
                auto again = read_item(r, Item::Key, name);
                if (!again) return again.error();
                key.bytes = std::move(*again);
                if (!key.bytes) return key_lost(r, name);
                if (key.bytes->size() != kKeyBytes) return key_damaged(r, name, key.bytes->size());
            }
            // A key made before its mark (a crash between the two, or a record that was removed): the mark and the record.
            if (auto ok = ensure_mark(r, Item::KeyMark, name); !ok) return ok.error();
            if (auto ok = write_record(r); !ok) return ok.error();
        }
        return derive_with(r, name, info, key);
    }

    auto marked = has_item(r, Item::KeyMark, name);
    if (!marked) return marked.error();
    if (*marked) return key_lost(r, name);
    if (r.makesKeysInPrepare)
        return fail(SecretStoreFailure::Unavailable,
                    "The secret store key '" + std::string(name) + "' of '" + std::string(r.call.appId) +
                        "' is not made yet: on this platform keys are made by secret_store_prepare_derive",
                    "Call secret_store_prepare_derive(appId, {secret_derivation(name, info)}, done) and derive after "
                    "`done` reported success.");
    AppLock lock;
    if (auto ok = lock_app(r, lock); !ok) return ok.error();
    // Another process may have made it while this one waited for the lock: read again before making one.
    {
        auto again = read_item(r, Item::Key, name);
        if (!again) return again.error();
        key.bytes = std::move(*again);
    }
    if (key.bytes) {
        if (ownBytes && key.bytes->size() != kKeyBytes) return key_damaged(r, name, key.bytes->size());
        if (auto ok = write_record(r); !ok) return ok.error();
        return derive_with(r, name, info, key);
    }
    auto markedNow = has_item(r, Item::KeyMark, name);
    if (!markedNow) return markedNow.error();
    if (*markedNow) return key_lost(r, name);
    // The counter first: a crash between the two leaves a counter without a key, which the next derive completes; the other
    // order would leave a key without its counter (CounterLost).
    if (auto ok = make_counter_with_key(r, name); !ok) return ok.error();
    SecretBytes out{};
#if defined(FA_SECRET_STORE_SYSTEM_DERIVES)
    if (!ownBytes) {
        SecretStoreFailure why = SecretStoreFailure::SystemError;
        auto made = system_derive(r.call, name, info, true, why);
        if (!made) return fail(why, made.error());
        if (!made->has_value())
            return fail(SecretStoreFailure::SystemError,
                        "The system store did not make the key '" + std::string(name) + "' of '" +
                            std::string(r.call.appId) + "'",
                        "Try again; if it keeps failing, the store refuses new keys.");
        out = **made;
    }
#endif
    if (ownBytes) {
        key.bytes = std::string(kKeyBytes, '\0');
        auto random = crypto::random_bytes(
            std::span<std::uint8_t>(reinterpret_cast<std::uint8_t*>(key.bytes->data()), kKeyBytes));
        if (!random) return fail(SecretStoreFailure::SystemError, random.error());
        if (auto wrote = write_item(r, Item::Key, name, *key.bytes); !wrote) return wrote.error();
        out = hmac_of(*key.bytes, info);
    }
    if (auto ok = write_item(r, Item::KeyMark, name, "1\n"); !ok) return ok.error();
    if (auto ok = write_record(r); !ok) return ok.error();
    return out;
}

template <class T>
Result<T> resolved_error(const Resolved& r) {
    t_last = r.why;
    return *r.error;
}

// The checks every prepare shares; the derivations' names join `names`.
Result<void> check_prepare(std::string_view appId, const std::vector<std::string>& names) {
    if (auto ok = check_app_id(appId); !ok) return ok;
    for (const std::string& name : names)
        if (auto ok = check_name(name); !ok) return ok;
    return {};
}

void prepare_common(std::string_view appId, std::vector<std::string> names, bool makeKeys,
                    std::vector<SecretDerivation> derivations, std::function<void(Result<void>)> done) {
    t_last = SecretStoreFailure::None;
    const auto finish = [&](Result<void> outcome) {
        if (done) done(std::move(outcome));
    };
    if (derivations.size() > kSecretStoreMaxPreparedDerivations)
        return finish(fail(SecretStoreFailure::InvalidArgument,
                           "secret_store_prepare_derive got " + std::to_string(derivations.size()) + " derivations; " +
                               std::to_string(kSecretStoreMaxPreparedDerivations) + " is the most",
                           "Prepare what the next loads and saves need, not every slot at once."));
    for (const SecretDerivation& d : derivations)
        if (std::find(names.begin(), names.end(), d.name) == names.end()) names.push_back(d.name);
    if (auto ok = check_prepare(appId, names); !ok) return finish(ok);
    probe_system_store();
    std::unique_lock<std::mutex> guard(state().mutex);
    const Resolved r = resolve(appId);
    if (r.error) {
        guard.unlock();
        return finish(resolved_error<void>(r));
    }
#if defined(FA_SECRET_STORE_SYSTEM_PREPARES)
    if (r.backend == Backend::System && !state().fake) {
        guard.unlock();
        system_prepare(std::string(appId), std::move(names), makeKeys, std::move(derivations),
                       [done = std::move(done)](Result<void> outcome, SecretStoreFailure why) {
                           t_last = outcome ? SecretStoreFailure::None : why;
                           if (done) done(std::move(outcome));
                       });
        return;
    }
#endif
    (void)makeKeys;
    // Nothing to load: the system stores of this platform answer synchronously.
    guard.unlock();
    finish(Result<void>());
}

}  // namespace

// ---- Test seam (secret_store_impl.h) -------------------------------------------------------------------------------------------

void secret_store_detail::use_fake_system(FakeSystem* fake) {
    std::lock_guard<std::mutex> guard(state().mutex);
    state().fake = fake;
    state().mode = Mode::Default;
}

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
    probe_system_store();
    std::lock_guard<std::mutex> guard(state().mutex);
    Resolved r = resolve(appId);
    if (r.error) return resolved_error<SecretBytes>(r);
    return derive_locked(r, name, info);
}

Result<SecretBytes> secret_store_derive(std::string_view appId, std::string_view name, std::string_view info) {
    return secret_store_derive(appId, name, crypto::as_bytes(info));
}

SecretDerivation secret_derivation(std::string_view name, std::string_view info) {
    SecretDerivation d;
    d.name = std::string(name);
    d.info.assign(reinterpret_cast<const std::uint8_t*>(info.data()),
                  reinterpret_cast<const std::uint8_t*>(info.data()) + info.size());
    return d;
}

void secret_store_prepare(std::string_view appId, const std::vector<std::string>& names,
                          std::function<void(Result<void>)> done) {
    prepare_common(appId, names, false, {}, std::move(done));
}

void secret_store_prepare_derive(std::string_view appId, std::vector<SecretDerivation> derivations,
                                 std::function<void(Result<void>)> done) {
    prepare_common(appId, {}, true, std::move(derivations), std::move(done));
}

Result<std::optional<std::uint64_t>> secret_store_counter(std::string_view appId, std::string_view name) {
    t_last = SecretStoreFailure::None;
    if (auto ok = check_app_id(appId); !ok) return ok.error();
    if (auto ok = check_name(name); !ok) return ok.error();
    probe_system_store();
    std::lock_guard<std::mutex> guard(state().mutex);
    const Resolved r = resolve(appId);
    if (r.error) return resolved_error<std::optional<std::uint64_t>>(r);
    return read_counter(r, name);
}

Result<std::uint64_t> secret_store_raise_counter(std::string_view appId, std::string_view name, std::uint64_t value) {
    t_last = SecretStoreFailure::None;
    if (auto ok = check_app_id(appId); !ok) return ok.error();
    if (auto ok = check_name(name); !ok) return ok.error();
    probe_system_store();
    std::lock_guard<std::mutex> guard(state().mutex);
    Resolved r = resolve(appId);
    if (r.error) return resolved_error<std::uint64_t>(r);
    AppLock lock;
    if (auto ok = lock_app(r, lock); !ok) return ok.error();
    auto current = read_counter(r, name);
    if (!current) return current.error();
    if (*current && value < **current)
        return fail(
            SecretStoreFailure::Refused,
            "The secret store counter '" + std::string(name) + "' of '" + std::string(appId) + "' is at " +
                std::to_string(**current) + "; " + std::to_string(value) + " is lower and was refused",
            "A counter only goes up. Data that carries a lower value is older than the last one written: it was "
            "put back from a copy.");
    if (!*current || value != **current) {
        if (auto wrote = write_item(r, Item::Counter, name, std::to_string(value) + "\n"); !wrote) return wrote.error();
    }
    if (auto ok = ensure_mark(r, Item::CounterMark, name); !ok) return ok.error();
    if (auto ok = write_record(r); !ok) return ok.error();
    return value;
}

Result<void> secret_store_erase(std::string_view appId, std::string_view name) {
    t_last = SecretStoreFailure::None;
    if (auto ok = check_app_id(appId); !ok) return ok.error();
    if (auto ok = check_name(name); !ok) return ok.error();
    probe_system_store();
    std::lock_guard<std::mutex> guard(state().mutex);
    Resolved r = resolve(appId);
    if (r.error) return resolved_error<void>(r);
    AppLock lock;
    if (r.backend != Backend::Memory && !r.call.folder.empty()) {
        std::error_code ec;
        const bool folder = stdfs::exists(fs::os_path(r.call.folder), ec);
        if (!folder && r.backend == Backend::File) return {};  // nothing was made
        if (folder) {
            if (auto ok = lock.take(r.call.folder / "lock"); !ok) return ok.error();
        }
    }
    // The marks first: a failure half-way leaves items without marks (made again as they are) rather than marks without
    // items (lost).
    for (Item item : {Item::KeyMark, Item::CounterMark, Item::Key, Item::Counter})
        if (auto ok = erase_item(r, item, name); !ok) return ok;
    return {};
}

SecretStoreInfo secret_store_info(std::string_view appId) {
    t_last = SecretStoreFailure::None;
    if (!appId.empty()) {
        if (auto ok = check_app_id(appId); !ok) {
            t_last = SecretStoreFailure::None;
            return {SecretStoreKind::None, false, false, ok.error().message, {}};
        }
    }
    probe_system_store();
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
    s.fake = nullptr;
}

}  // namespace fa
