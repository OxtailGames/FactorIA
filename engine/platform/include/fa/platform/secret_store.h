// A protected secret store: per-app keys and monotonic counters kept by the operating system, for what a game must not be
// able to forge or roll back from its own files (a save key that mixes in a secret the save folder does not hold, a counter
// that refuses an older save put back). See docs/design/ARCHITECTURE_RUNTIME.md, "Secret store".
//
// KEYS NEVER LEAVE THE STORE. A caller does not get a key: it gets bytes DERIVED from it, HMAC-SHA256(key, info). That fits
// every backend, including the ones whose key cannot be read at all (the browser's non-extractable WebCrypto key, an
// Android Keystore key): they compute the HMAC themselves. A key is made the first time it is asked for (32 random bytes from
// the system's CSPRNG, or a key the system makes) and stays the same for that app and name from then on, so the same `info`
// always gives the same bytes, in this run and the next.
//
// WHERE THINGS ARE KEPT (secret_store_info() says which one runs and why):
//   macOS, iOS  Keychain generic-password items, service = the app id, account "factoria.key.<name>" / "factoria.counter.<name>",
//               this device only (kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly), never synchronized. macOS uses the data
//               protection keychain when the app is signed with a keychain-access-groups entitlement and the login keychain
//               otherwise (an ad hoc or unsigned build).
//   Windows     the key as a DPAPI-protected file (CryptProtectData, the user's scope) in %LOCALAPPDATA%\<app id>\secret-store\,
//               the counter as a generic credential of the Credential Manager ("FactorIA/<app id>/counter/<name>").
//   Linux       the Secret Service (GNOME Keyring, KWallet's or KeePassXC's service) through libsecret, loaded at run time:
//               nothing is linked, so a machine without it runs the game with the file fallback.
//   file        the fallback: a random key file and a counter file, readable by the user only (0600 / a protected DACL),
//               in <app data>/<app id>/secret-store/ (macOS ~/Library/Application Support, Windows %LOCALAPPDATA%, Linux
//               $XDG_DATA_HOME or ~/.local/share). It protects nothing against the player, who can read and edit those
//               files; it keeps the API working where the system has no store (a headless Linux box, Steam Deck's game
//               mode without a keyring).
//   Android, the web: not written yet; secret_store_info() says "unavailable" and every call fails with a message that
//               says so. The Android Keystore and a WebCrypto key in IndexedDB come next, behind this same header.
//
// ONE PLACE PER APP, FOR GOOD. The backend an app's first item went to is recorded in <app data>/<app id>/secret-store/backend.
// Later calls use that one, even when another one is there now: a key never silently changes. When the recorded system store
// is not reachable (the keyring of a Linux desktop session, missing in a game mode session) the call fails with
// SecretStoreFailure::Unavailable and changes nothing; it never makes a new key in a file instead.
//
// THREADS AND COST. Every function is synchronous and thread safe (one lock per process; a lock file per app between
// processes, so two copies of a game never make two keys or lower a counter). A call reads or writes the system store: a few
// milliseconds, more the first time a keyring is opened or when the system asks the player to unlock it. Call it when a game
// loads or saves, never every frame and never on the editor's UI thread. On the web the stores are asynchronous:
// secret_store_prepare() loads what an app will need before the first synchronous call (a no-op on the desktop).
//
// WHAT IT DOES NOT PROTECT: a program running as the same user can ask the same store (that is how the OS stores work);
// a modified game can call it too. It raises the cost of editing or rolling back a save from "copy a file" to "write a
// program", it is not a defence against a determined cheater. The file fallback does not even do that.
#pragma once

#include <array>
#include <cstdint>
#include <filesystem>
#include <functional>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/types.h"

namespace fa {

using SecretBytes = std::array<std::uint8_t, 32>;  // HMAC-SHA256 output

// Which kind of store keeps an app's items.
enum class SecretStoreKind {
    None,             // no store: every call fails (Android and the web until their backends land)
    Keychain,         // macOS / iOS Keychain
    DpapiCredman,     // Windows: DPAPI-protected key file + Credential Manager counter
    SecretService,    // Linux: the freedesktop Secret Service through libsecret
    AndroidKeystore,  // reserved for the Android backend
    WebCrypto,        // reserved for the web backend
    File,             // the file fallback (or a test directory: secret_store_use_directory)
    Memory,           // in memory, forgotten when the process ends (tests: secret_store_use_memory)
};

// The stable lower-case name of a kind, for logs and JSON: "none", "keychain", "dpapi+credman", "secret-service",
// "android-keystore", "webcrypto", "file", "memory".
const char* secret_store_kind_name(SecretStoreKind kind);

struct SecretStoreInfo {
    SecretStoreKind kind = SecretStoreKind::None;
    // Calls can succeed now.
    bool available = false;
    // The system says the protecting key lives in hardware (iOS Secure Enclave class keys).
    bool hardwareBacked = false;
    // One sentence: which store and why (why a fallback was taken, why it is unavailable).
    std::string detail;
    // <app data>/<app id>/secret-store when an app id was given (the backend record, the lock, the file fallback's files,
    // Windows' DPAPI key files); empty otherwise.
    std::filesystem::path folder;
};

// Why the last secret store call on this thread failed (None after a success): lets a caller tell "the player rolled the
// save back" from "the keyring is locked" without reading the message.
enum class SecretStoreFailure {
    None,
    InvalidArgument,  // a bad app id, name or counter value: the message says which and how to fix it
    Refused,          // secret_store_raise_counter: the value is lower than the stored one (a rollback)
    Busy,             // another process holds the app's lock or a file is open elsewhere: try again in a moment
    Unavailable,  // the store this app uses is not reachable now (no keyring session, not written for this platform)
    Damaged,      // a stored item is unreadable (wrong size, not a number, DPAPI refuses it): it is never replaced
    SystemError,  // the system store refused the call (its own message is in the error)
};
SecretStoreFailure secret_store_last_failure();

// ---- Names --------------------------------------------------------------------------------------------------------------
// `appId`: the project's id ("com.studio.game"), 1 to 128 characters of A-Z a-z 0-9 . _ -, not starting with '.' and
// without "..". `name`: what the key or counter is for ("save", "save-slot-1"), 1 to 64 characters of a-z 0-9 . _ -, not
// starting with '.' (lower case only: Windows and macOS file names ignore case, so "Save" and "save" would share a file
// there and not in a keychain). Both become file names, keychain services and credential names, so anything else is an
// InvalidArgument error that says which character is wrong. Two app ids that differ only in case share a folder on Windows
// and macOS: give apps ids that differ in more than that. Keys and counters have separate names: a key "save" and a
// counter "save" are two items.

// ---- Keys -----------------------------------------------------------------------------------------------------------------

// HMAC-SHA256(the protected key for (appId, name), info). Creates the key the first time (under the app's lock, so two
// processes agree on one key). The same appId, name and info give the same bytes on every call and every run; a different
// name or info gives unrelated bytes. `info` may be empty.
Result<SecretBytes> secret_store_derive(std::string_view appId, std::string_view name,
                                        std::span<const std::uint8_t> info);
// The same with text as `info`.
Result<SecretBytes> secret_store_derive(std::string_view appId, std::string_view name, std::string_view info);

// Makes the keys and counters `names` of `appId` ready for the synchronous calls, then calls `done` (when given) with the
// outcome. On the web the browser's stores answer later, so `done` runs on a later frame, on the main thread, and a
// synchronous call before it fails with Unavailable. On the desktop nothing needs loading: the names are checked and `done`
// runs before this returns. A caller that awaits `done` checks that what it was preparing for (its scene) is still current.
void secret_store_prepare(std::string_view appId, const std::vector<std::string>& names,
                          std::function<void(Result<void>)> done = {});

// ---- Counters -------------------------------------------------------------------------------------------------------------

// The stored value of the counter (appId, name); 0 when it was never raised.
Result<std::uint64_t> secret_store_counter(std::string_view appId, std::string_view name);
// Raises the counter to `value` and returns the stored value. A value equal to the stored one changes nothing; a LOWER value
// is refused (Refused: "the counter is at N, M is lower", the stored value is untouched): a save that carries an older
// counter value was put back. The read and the write happen under the app's lock.
Result<std::uint64_t> secret_store_raise_counter(std::string_view appId, std::string_view name, std::uint64_t value);

// ---- Housekeeping -----------------------------------------------------------------------------------------------------------

// Removes the key and the counter `name` of `appId` (for a game's "delete all data"). Whatever is derived from the key
// can never be derived again: saves sealed with it become unreadable. Removing what is not there is not an error.
Result<void> secret_store_erase(std::string_view appId, std::string_view name);

// The store the system offers now (`appId` empty), or the one the app `appId` uses (its backend record, or the one its first
// item would go to). Never creates anything; `available` false says why in `detail`.
SecretStoreInfo secret_store_info(std::string_view appId = {});

// ---- Test seam ------------------------------------------------------------------------------------------------------------
// Process-wide; tests and tools set it before the first call. The environment variable FA_SECRET_STORE_DIR (every ctest test
// gets <build>/test-cache/secret-store) has the effect of secret_store_use_directory at the first call, so no test run reads
// or writes the real keychain, credential store or keyring.

// The file backend for every app, under `base`/<app id>/secret-store/ instead of the system store and the app data folder.
void secret_store_use_directory(const std::filesystem::path& base);
// A store in memory for every app, empty at this call (each call starts a new one).
void secret_store_use_memory();
// Back to the default: FA_SECRET_STORE_DIR when set, else the system store.
void secret_store_use_system();

}  // namespace fa
