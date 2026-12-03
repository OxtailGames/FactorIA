// What each platform file (secret_store_<os>) provides to secret_store.cpp: the system store of that platform, reduced to
// "read / write / erase one small item". secret_store.cpp does everything else (names, the backend record, the lock between
// processes, key creation, counters, the HMAC, the file and memory backends), so a platform file only talks to its OS.
//
// Items: the key `name` (Item::Key: 32 raw bytes) and the counter `name` (Item::Counter: decimal text, "0" to
// "18446744073709551615"). A platform may store them in another form (Linux keeps a key as hex text) as long as it gives
// back the same bytes. Every call runs under secret_store.cpp's process lock; writes and erases also under the app's lock file.
#pragma once

#include <filesystem>
#include <optional>
#include <string>
#include <string_view>
#include <system_error>

#include "fa/core/types.h"
#include "fa/platform/secret_store.h"

namespace fa::secret_store_detail {

enum class Item { Key, Counter };

// The item's name in a store that has one flat namespace per app: "factoria.key.<name>" / "factoria.counter.<name>".
std::string item_account(Item item, std::string_view name);

struct Call {
    std::string_view appId;
    std::filesystem::path folder;  // <app data>/<app id>/secret-store (exists by the time a write runs)
};

// The system store of this platform: kind, whether it answers now, and why not. Probed once per process (thread safe).
struct SystemStatus {
    SecretStoreKind kind = SecretStoreKind::None;
    bool available = false;
    bool hardwareBacked = false;
    std::string detail;
};
const SystemStatus& system_status();

// The folder under which each app gets <app id>/secret-store; empty where the platform has none (Android, the web).
std::filesystem::path system_app_data_base();

// The item, or nothing when it is not there. On failure `why` says which kind of failure it is.
Result<std::optional<std::string>> system_read(const Call& call, Item item, std::string_view name,
                                               SecretStoreFailure& why);
// Creates or replaces the item.
Result<void> system_write(const Call& call, Item item, std::string_view name, std::string_view bytes,
                          SecretStoreFailure& why);
// Removes the item; one that is not there is not an error.
Result<void> system_erase(const Call& call, Item item, std::string_view name, SecretStoreFailure& why);

// ---- Shared helpers for the platform files (secret_store.cpp) -------------------------------------------------------------

// A small file read whole: nothing when it does not exist; Busy when it exists and cannot be opened (open elsewhere);
// Damaged when it is larger than `maxBytes`.
Result<std::optional<std::string>> read_small_file(const std::filesystem::path& file, std::size_t maxBytes,
                                                   SecretStoreFailure& why);
// An environment variable as a path (the wide form on Windows); empty when unset or empty.
std::filesystem::path env_path(const char* name);
// The text of a file-system error for a message: ec.message() where it is UTF-8; on Windows, where ec.message() is in the
// ANSI code page (not UTF-8: a JSON dump of it can throw), "Windows error <n>".
std::string ec_text(const std::error_code& ec);

}  // namespace fa::secret_store_detail
