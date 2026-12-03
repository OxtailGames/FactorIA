// What each platform file (secret_store_<os>) provides to secret_store.cpp: the system store of that platform, reduced to
// "read / write / erase one small item". secret_store.cpp does everything else (names, the backend record, the lock between
// processes, the marks, key creation, counters, the HMAC, the file and memory backends), so a platform file only talks to
// its OS.
//
// Items: the key `name` (Item::Key: 32 raw bytes) and the counter `name` (Item::Counter: decimal text, "0" to
// "18446744073709551615"). A platform may store them in another form (Linux keeps a key as hex text) as long as it gives
// back the same bytes. Every call runs under secret_store.cpp's process lock; writes and erases also under the app's lock file.
// A store that keeps its keys to itself (Android, the web) never gives a key out: its system_read(Item::Key) answers "" when
// the key is there, and it derives (system_derive) and erases keys.
// The marks (Item::KeyMark, Item::CounterMark: "this item was made", so a missing one is KeyLost / CounterLost and never a
// first run) are files in the app's folder, written by secret_store.cpp; a store without a folder that keeps them itself (the
// web: SystemStatus::marksInStore) reads and writes them as items too, with any non-empty bytes.
#pragma once

#include <cstdint>
#include <filesystem>
#include <functional>
#include <map>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <system_error>
#include <vector>

#include "fa/core/types.h"
#include "fa/platform/secret_store.h"

namespace fa::secret_store_detail {

enum class Item { Key, Counter, KeyMark, CounterMark };

// The item's name in a store that has one flat namespace per app: "factoria.key.<name>", "factoria.counter.<name>",
// "factoria.key-made.<name>", "factoria.counter-made.<name>".
std::string item_account(Item item, std::string_view name);

struct Call {
    std::string_view appId;
    std::filesystem::path folder;  // <app data>/<app id>/secret-store (exists by the time a write runs); may be empty
    // The app's backend record (system_new_record's text) when it has one; empty for a new app. Lets a platform with more
    // than one place (macOS: two keychains) look only in the one the record names.
    std::string record;
};

// The system store of this platform: kind, whether it answers now, and why not. Probed once per process (thread safe;
// Android probes again until a probe succeeds, since its first call may come before the activity runs); the
// public functions of secret_store.cpp ask for it BEFORE they take their process lock, so a slow probe (a Secret Service that
// D-Bus has to start) holds up the callers that need it and never one that only waits for the lock.
struct SystemStatus {
    SecretStoreKind kind = SecretStoreKind::None;
    bool available = false;
    bool hardwareBacked = false;
    std::string detail;
    // The system computes the HMAC itself and never hands a key out (the Android Keystore, WebCrypto): secret_store.cpp
    // calls system_derive instead of reading the key.
    bool derivesItself = false;
    // Keys are only made by secret_store_prepare_derive (the web): a derive of a key that is not there fails with
    // Unavailable instead of making one.
    bool makesKeysInPrepare = false;
    // The store keeps the marks itself (the web, which has no folder).
    bool marksInStore = false;
    // A new app may use the file fallback when the system store does not answer. False where a key made in a file now
    // would be lost when the system store answers later (Android, the web): the call fails with Unavailable instead.
    bool fileFallback = true;
};
// Android sets hardwareBacked once a key told it where it lives; that happens under secret_store.cpp's process lock, which
// every reader of the field holds.
const SystemStatus& system_status();

// The folder under which each app gets <app id>/secret-store (the backend record, the lock, the marks, files of the
// backend); empty where the platform has none (the web; Android without its activity).
std::filesystem::path system_app_data_base();

// The text of the backend record for an app whose first item this process just put in the system store: the kind's name
// (secret_store_kind_name), or on macOS "keychain-dp" / "keychain-login" (the keychain the item went to).
std::string system_new_record();
// Whether this system can use an app whose record says `recorded`: nothing when it is not a record of this system's store,
// "" when it can now, else why not (one sentence).
std::optional<std::string> system_record_status(std::string_view recorded);

#if defined(__ANDROID__) || defined(__EMSCRIPTEN__)
#define FA_SECRET_STORE_SYSTEM_DERIVES 1
// HMAC-SHA256(the key `name`, info), computed by the system store (SystemStatus::derivesItself). With `create` (under the
// app's lock, the key is not there) the key is made first. Nothing when the key is not there and `create` is false.
Result<std::optional<SecretBytes>> system_derive(const Call& call, std::string_view name,
                                                 std::span<const std::uint8_t> info, bool create,
                                                 SecretStoreFailure& why);
#endif

#if defined(__EMSCRIPTEN__)
#define FA_SECRET_STORE_SYSTEM_PREPARES 1
// Loads the items of `names` (the keys made when `makeKeys`, the counters and marks read) and computes `derivations` (their
// names are in `names`), then calls `done` on a later frame with the outcome and the failure kind. Called without
// secret_store.cpp's lock; the names are checked already.
void system_prepare(std::string appId, std::vector<std::string> names, bool makeKeys,
                    std::vector<SecretDerivation> derivations,
                    std::function<void(Result<void>, SecretStoreFailure)> done);
#endif

// The item, or nothing when it is not there. On failure `why` says which kind of failure it is.
Result<std::optional<std::string>> system_read(const Call& call, Item item, std::string_view name,
                                               SecretStoreFailure& why);
// Creates or replaces the item (a key is only ever created).
Result<void> system_write(const Call& call, Item item, std::string_view name, std::string_view bytes,
                          SecretStoreFailure& why);
// Removes the item; one that is not there is not an error.
Result<void> system_erase(const Call& call, Item item, std::string_view name, SecretStoreFailure& why);

#if defined(__linux__) && !defined(__ANDROID__)
#define FA_SECRET_STORE_SYSTEM_CONFIRMS_GONE 1
// Asked when system_read did not find an item whose mark says it was made, before secret_store.cpp reports it lost
// (KeyLost / CounterLost): fails (Unavailable, with what to do) when the store may only hide it now. libsecret answers "not
// found" both for a missing item and for one in a locked collection whose unlock prompt the player dismissed, so Linux
// checks whether the default collection is locked. Other stores answer such a read with an error and need no check.
Result<void> system_confirm_gone(const Call& call, Item item, std::string_view name, SecretStoreFailure& why);
#endif

// ---- Test seam: a system store in memory (engine/platform/tests/secret_store_tests.cpp) ------------------------------------
// While set, the default mode (secret_store_use_system) uses this instead of the platform's store: its status, its base
// folder (the record, the lock and the marks are real files there) and its items. Not for derivesItself stores.
struct FakeSystem {
    SystemStatus status;
    std::filesystem::path base;
    std::string newRecord;                            // system_new_record; empty: the kind's name
    std::map<std::string, std::string> recordStatus;  // more records it answers for ("" usable, else why not)
    std::map<std::string, std::string> items;         // "<app id>\n<item_account>" -> bytes
    // Not empty: the store is locked (a keyring whose unlock prompt was dismissed). Items read as not found, as libsecret's
    // do, and a marked item is then Unavailable with this reason, not lost (system_confirm_gone).
    std::string locked;
};
// nullptr: the platform's store again. Takes effect at the next call; the caller keeps `fake` alive while it is set.
void use_fake_system(FakeSystem* fake);

// ---- Shared helpers for the platform files (secret_store.cpp) -------------------------------------------------------------

// A small file read whole: nothing when it does not exist; Busy when it exists and cannot be opened (open elsewhere);
// Damaged when it is larger than `maxBytes`.
Result<std::optional<std::string>> read_small_file(const std::filesystem::path& file, std::size_t maxBytes,
                                                   SecretStoreFailure& why);
// The record functions of a platform with one store per kind: system_new_record() is the kind's name, and a record of that
// name is usable when the store is available.
std::string kind_new_record();
std::optional<std::string> kind_record_status(std::string_view recorded);
// An environment variable as a path (the wide form on Windows); empty when unset or empty.
std::filesystem::path env_path(const char* name);
// The text of a file-system error for a message: ec.message() where it is UTF-8; on Windows, where ec.message() is in the
// ANSI code page (not UTF-8: a JSON dump of it can throw), "Windows error <n>".
std::string ec_text(const std::error_code& ec);

}  // namespace fa::secret_store_detail
