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
//               readable after the first unlock (kSecAttrAccessibleAfterFirstUnlock), never synchronized to iCloud: they
//               travel with an encrypted backup (and Migration Assistant) together with the app's files, so restored saves
//               still open; an unencrypted backup leaves them behind (KeyLost, see below). macOS uses the data protection
//               keychain when the app is signed with a keychain-access-groups entitlement and the login keychain otherwise
//               (an ad hoc or unsigned build); the record says which one holds the app's items ("keychain-dp",
//               "keychain-login": where its first item was found or made), and a build that cannot open the recorded
//               one gets Unavailable, never a new key in the other.
//   Windows     the key as a DPAPI-protected file (CryptProtectData, the user's scope) in %LOCALAPPDATA%\<app id>\secret-store\,
//               the counter as a generic credential of the Credential Manager ("FactorIA/<app id>/counter/<name>").
//   Linux       the Secret Service (GNOME Keyring, KWallet's or KeePassXC's service) through libsecret, loaded at run time:
//               nothing is linked, so a machine without it runs the game with the file fallback. A marked item the keyring
//               does not find while its default collection is locked (an unlock prompt dismissed) is Unavailable, not lost.
//   file        the fallback: a random key file and a counter file, readable by the user only (0600 / a protected DACL),
//               in <app data>/<app id>/secret-store/ (macOS ~/Library/Application Support, Windows %LOCALAPPDATA%, Linux
//               $XDG_DATA_HOME or ~/.local/share). It protects nothing against the player, who can read and edit those
//               files; it keeps the API working where the system has no store (a headless Linux box, Steam Deck's game
//               mode without a keyring).
//   Android     each key is an HMAC-SHA256 key of the Android Keystore (alias "factoria/<app id>/key/<name>"), in StrongBox
//               when the device has it, else in the TEE; the Keystore computes the HMAC and never hands the key out. A
//               counter is a file in the app's no-backup folder (getNoBackupFilesDir()/<app id>/secret-store/<name>.counter,
//               never in Android's auto-backup) signed with another Keystore key ("factoria/<app id>/counter-mac"): an
//               edited file is Damaged. Restoring the whole app data folder (root, or a device backup that holds it) brings
//               back an older counter with a valid signature: that rollback is not detected. Keys and the no-backup folder
//               never travel to another device: a device-to-device transfer of the app's files makes the new device look
//               like a new install (a new key; saves sealed on the old device do not open there). No file fallback.
//   web         each key is a non-extractable WebCrypto HMAC key kept in IndexedDB (database "factoria-secret-store"), the
//               counter a decimal string next to it. The browser answers asynchronously, so the synchronous calls use what
//               secret_store_prepare() and secret_store_prepare_derive() loaded into memory, and fail with Unavailable (a
//               message that names the function to call) for anything not loaded. No file fallback.
//
// ONE PLACE PER APP, FOR GOOD. The backend an app's first item went to is recorded in <app data>/<app id>/secret-store/backend
// (written under the app's lock once that item is stored). Later calls use that one, even when another one is there now: a
// key never silently changes. When the recorded system store is not reachable (the keyring of a Linux desktop session,
// missing in a game mode session) the call fails with SecretStoreFailure::Unavailable and changes nothing; it never makes a
// new key in a file instead. On Android <app data> is the no-backup folder. The web has one store and no record.
//
// MADE ONCE, MISSED WHEN GONE. Every store shows its items to the player: Keychain Access, the Credential Manager, Seahorse
// and KWallet list the key and the counter with a Remove button, and the file fallback's files are plain files. So making an
// item also leaves a mark next to the record (<name>.key-made, <name>.counter-made; IndexedDB entries on the web), and a
// marked item that is gone is a typed failure, never a fresh start: secret_store_derive fails with KeyLost instead of making
// a new key (that would silently turn every sealed save unreadable), secret_store_counter and secret_store_raise_counter fail
// with CounterLost instead of starting over at 0 (that would accept a save put back). A key's first derive also makes the
// counter of the same name at 0, so "key there, counter gone" is CounterLost too. The game decides what to do (tell the
// player, start fresh): secret_store_erase(name) clears the item and its marks, and the next call makes a new one. A
// player who deletes the items AND the app's whole data folder looks like a new install; nothing here tells the two apart.
//
// THREADS AND COST. Every function is synchronous and thread safe (one lock per process; a lock file per app between
// processes, so two copies of a game never make two keys or lower a counter). A call reads or writes the system store: a few
// milliseconds, more the first time a keyring is opened or when the system asks the player to unlock it. Call it when a game
// loads or saves, never every frame and never on the editor's UI thread. The first call of a process probes the system store
// (Linux: up to the D-Bus timeout of about 25 s when a Secret Service has to be started and hangs). On the web the stores are asynchronous:
// secret_store_prepare() and secret_store_prepare_derive() load what an app will need before the first synchronous call
// (they only check the names elsewhere).
//
// WHAT IT DOES NOT PROTECT: a program running as the same user can ask the same store (that is how the OS stores work);
// a modified game can call it too. It raises the cost of editing or rolling back a save from "copy a file" to "write a
// program", it is not a defence against a determined cheater. The file fallback does not even do that.
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <filesystem>
#include <functional>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/types.h"

namespace fa {

using SecretBytes = std::array<std::uint8_t, 32>;  // HMAC-SHA256 output

// Which kind of store keeps an app's items.
enum class SecretStoreKind {
    None,             // no store: every call fails
    Keychain,         // macOS / iOS Keychain
    DpapiCredman,     // Windows: DPAPI-protected key file + Credential Manager counter
    SecretService,    // Linux: the freedesktop Secret Service through libsecret
    AndroidKeystore,  // Android: Keystore HMAC keys + counter files signed by a Keystore key
    WebCrypto,        // the web: non-extractable WebCrypto keys and counters in IndexedDB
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
    // The system says the protecting key lives in hardware (iOS Secure Enclave class keys; an Android Keystore key in
    // StrongBox or the TEE, known once the app has a key).
    bool hardwareBacked = false;
    // One sentence: which store and why (why a fallback was taken, why it is unavailable).
    std::string detail;
    // <app data>/<app id>/secret-store when an app id was given (the backend record, the lock, the file fallback's files,
    // Windows' DPAPI key files, Android's counter files); empty otherwise and on the web.
    std::filesystem::path folder;
};

// Why the last secret store call on this thread failed (None after a success): lets a caller tell "the player rolled the
// save back" from "the keyring is locked" without reading the message.
enum class SecretStoreFailure {
    None,
    InvalidArgument,  // a bad app id, name or counter value: the message says which and how to fix it
    Refused,          // secret_store_raise_counter: the value is lower than the stored one (a rollback)
    Busy,             // another process holds the app's lock or a file is open elsewhere: try again in a moment
    Unavailable,  // the store this app uses is not reachable now (no keyring session, storage denied to a web page, an item
                  // the web did not prepare)
    Damaged,      // a stored item is unreadable (wrong size, not a number, DPAPI refuses it): it is never replaced
    SystemError,  // the system store refused the call (its own message is in the error)
    KeyLost,  // the key was made once and is gone now (removed by hand, an unencrypted backup restored): no new key is made
    CounterLost,  // the counter was made once and is gone now: it is not taken as 0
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
// processes agree on one key), together with the counter `name` at 0 when that counter was never made. The same appId,
// name and info give the same bytes on every call and every run; a different name or info gives unrelated bytes. `info` may
// be empty. A key that was made and is gone now fails with KeyLost (see "MADE ONCE" above).
Result<SecretBytes> secret_store_derive(std::string_view appId, std::string_view name,
                                        std::span<const std::uint8_t> info);
// The same with text as `info`.
Result<SecretBytes> secret_store_derive(std::string_view appId, std::string_view name, std::string_view info);

// Makes the keys and counters `names` of `appId` ready for the synchronous calls, then calls `done` (when given) with the
// outcome; secret_store_last_failure() inside `done` says why it failed. On the web the browser's stores answer later, so
// `done` runs on a later frame, on the main thread, and a synchronous call before it fails with Unavailable; there it makes
// the keys that do not exist yet and loads the counters into memory. Everywhere else nothing needs loading: the names are
// checked and `done` runs before this returns. A bad app id or name fails at once, everywhere. A caller that awaits `done`
// checks that what it was preparing for (its scene) is still current.
void secret_store_prepare(std::string_view appId, const std::vector<std::string>& names,
                          std::function<void(Result<void>)> done = {});

// One call secret_store_derive will get: the key's name and the `info`.
struct SecretDerivation {
    std::string name;                // the key's name, as secret_store_derive's `name`
    std::vector<std::uint8_t> info;  // the bytes secret_store_derive's `info` will hold
};
// A SecretDerivation with text as `info`.
SecretDerivation secret_derivation(std::string_view name, std::string_view info);

// The most derivations the web keeps computed in memory per page (a deterministic count; a prepare that would go past it
// fails with InvalidArgument and loads nothing).
constexpr std::size_t kSecretStoreMaxPreparedDerivations = 4096;

// Computes ahead the bytes secret_store_derive(appId, d.name, d.info) will return, for each `d`, then calls `done` as
// secret_store_prepare does. The web needs it: its keys cannot be read and WebCrypto's HMAC answers asynchronously, so
// secret_store_derive there returns the bytes computed here (kept in memory for the page's life) and fails with
// Unavailable, naming this function, for a (name, info) that was not prepared. It makes the keys that do not exist yet.
// Everywhere else secret_store_derive computes the bytes itself: this checks the names and calls `done` before it returns.
void secret_store_prepare_derive(std::string_view appId, std::vector<SecretDerivation> derivations,
                                 std::function<void(Result<void>)> done = {});

// ---- Counters -------------------------------------------------------------------------------------------------------------

// The stored value of the counter (appId, name); nothing when it was never made (a first run, or after secret_store_erase).
// A counter that was made and is gone now fails with CounterLost, never reads as nothing. The value is visible to the player
// in the OS's own UI (see "MADE ONCE" above): it is a check against putting an old save back, not a secret.
Result<std::optional<std::uint64_t>> secret_store_counter(std::string_view appId, std::string_view name);
// Raises the counter to `value` (making it when it was never made) and returns the stored value. A value equal to the stored
// one changes nothing; a LOWER value is refused (Refused: "the counter is at N, M is lower", the stored value is untouched):
// a save that carries an older counter value was put back. A lost counter fails with CounterLost and is not made again. The
// read and the write happen under the app's lock. On the web the new value is in memory
// when this returns and reaches IndexedDB a moment later: a tab closed in between leaves the older value stored, so the next
// page reads the older one (and accepts the newer value again). Two tabs of one game merge: IndexedDB keeps the highest
// value either wrote, and each tab refuses what is lower than the value it has seen.
Result<std::uint64_t> secret_store_raise_counter(std::string_view appId, std::string_view name, std::uint64_t value);

// ---- Housekeeping -----------------------------------------------------------------------------------------------------------

// Removes the key and the counter `name` of `appId` and their marks (for a game's "delete all data", or to start over after
// KeyLost / CounterLost). Whatever is derived from the key can never be derived again: saves sealed with it become
// unreadable. Removing what is not there is not an error. Afterwards the counter reads nothing and the next derive makes a
// new key. On the web both leave memory at once (a derive then needs a new secret_store_prepare_derive, which makes the new
// key) and IndexedDB a moment later.
Result<void> secret_store_erase(std::string_view appId, std::string_view name);

// The store the system offers now (`appId` empty), or the one the app `appId` uses (its backend record, or the one its first
// item would go to). Never creates anything; `available` false says why in `detail`.
SecretStoreInfo secret_store_info(std::string_view appId = {});

// ---- Test seam ------------------------------------------------------------------------------------------------------------
// Process-wide; tests and tools set it before the first call. The library never reads the environment: a game always uses
// the system store. The hosts of tests and tools do: the doctest main of every test executable and the `factoria` binary
// (its commands, the editor, MCP) call secret_store_use_directory with FA_SECRET_STORE_DIR when it is set (ctest gives each
// test its own <build>/test-cache/secret-store/<test>; a test executable run by hand uses a folder of its own), so no test
// run reads or writes the real keychain, credential store or keyring. An exported player ignores the variable.

// The file backend for every app, under `base`/<app id>/secret-store/ instead of the system store and the app data folder.
void secret_store_use_directory(const std::filesystem::path& base);
// A store in memory for every app, empty at this call (each call starts a new one).
void secret_store_use_memory();
// Back to the default: the system store.
void secret_store_use_system();

}  // namespace fa
