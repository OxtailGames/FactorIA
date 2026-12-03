// The files behind `storage.*`: one JSON file per key in <user dir>/storage/, and the writer that setAsync uses.
// Private to the script module.
#pragma once

#include <condition_variable>
#include <cstdint>
#include <deque>
#include <filesystem>
#include <memory>
#include <mutex>
#include <set>
#include <string>
#include <thread>
#include <vector>

#include "fa/core/crypto.h"
#include "fa/core/json.h"
#include "fa/platform/secret_store.h"

namespace fa::storage_files {

// <user dir>/storage
std::filesystem::path dir();
// The file name of a key: lowercase letters, digits, '_' and '-' are kept, every other byte is written as %XX (so two keys
// never share a file, even on a case-insensitive disk), then ".json". A very long key keeps its first characters and ends
// in a hash of the whole key; a name Windows reserves (con, nul, com1...) has its first letter escaped.
std::string file_name(const std::string& key);

// Why a protected save could not be written or opened, as scripts see it (the `reason` of an Error from storage.set /
// setAsync, and of an entry of storage.problems): see docs/scripting/SCRIPTING_UI_SCENES.md, "Encrypted saves".
enum class Reason {
    None,         // not a secret store problem (a damaged file, a bad argument)
    KeyLost,      // keyLost: the store lost this game's save key
    CounterLost,  // counterLost: the store lost a rollback counter that was made
    RolledBack,   // rolledBack: an older copy of the save was put back
    Unavailable,  // unavailable: the store does not answer (a locked keyring, no store on this host, storage denied)
    Busy,         // busy: another process holds the store: try again in a moment
    NotSignedIn,  // notSignedIn: the save is bound to the platform account (keyVersion 3) and nobody is signed in
    OtherAccount,  // otherAccount: a v3 save does not open with the account that is signed in (another account's save, or edited)
};
// The script-visible name: "keyLost", "counterLost", "rolledBack", "unavailable", "busy", "notSignedIn", "otherAccount"; "" for None.
const char* reason_name(Reason reason);

// What the secret store is asked, per game: one key "save" (the store's name) whose bytes are derived with this fixed info.
// Per saved key the counters are named counter_name(key). The names are part of the file format: never change them.
inline constexpr const char* kStoreKeyName = "save";
inline constexpr const char* kStoreKeyInfo = "factoria.storage.v2";
// The store's counter that says "this device has moved to v2 keys": raised to 1 once every v1 file of the folder was sealed again
// with the store's key. From then on a v1 file (the project's secret alone, which ships in the game) is refused.
inline constexpr const char* kMigratedCounter = "sv-migrated";
// The store's counter that says "a rollback counter may exist on this device": raised to 1 before the first counter of any key is
// made. While it reads nothing, no key has a counter, so a load does not read one per file (a Keychain or D-Bus call each).
inline constexpr const char* kRollbackCounter = "sv-rollback";
// A file in the save folder (not a .json: the loader ignores it) that notes "this device moved to v2 keys": written once the
// migration marker is read set or raised, so a start whose store does not answer still knows that a v1 file would be refused.
// Only a hint for the game's own writes: the store's marker is what refuses files.
inline constexpr const char* kMigratedHint = ".migrated";
// The store's counter name of a storage key: "sv-" and 32 hex characters of the key's SHA-256 (a storage key may hold any
// characters and be long; a store name may not).
std::string counter_name(const std::string& key);
// The platform cloud's key for storage key `key` (cloud keys are 1-64 letters, digits, '_', '.', '-'): "save." + the key when that
// fits, else "save-" + 32 hex digits of the key's SHA-256. The names are part of the format: never change them.
std::string cloud_name(const std::string& key);

// A secret store problem: the typed reason and a message that says what to do.
struct Problem {
    Reason reason = Reason::None;
    std::string message;
};

// What the secret store gave this run, kept so a game with many sealed keys asks the store once, not once per file. Zeroed
// by clear() and the destructor. One per script system; not thread safe (main thread only).
struct StoreCache {
    std::optional<SecretBytes> secret;
    // While `cacheFailures` (one load of the save folder): the first failure of the store is kept and answers every later
    // file, so a keyring that hangs is asked once, not once per file; and a counter read that failed stops the counter reads.
    bool cacheFailures = false;
    std::optional<Problem> failure;
    bool counterDown = false;
    // The two markers, read once per load (cleared with `failure` at its end): whether this device moved to v2 keys, and whether
    // any rollback counter may exist (see kRollbackCounter).
    std::optional<bool> migrated, rollbackCounters;
    StoreCache() = default;
    StoreCache(const StoreCache&) = delete;
    StoreCache& operator=(const StoreCache&) = delete;
    ~StoreCache() { clear(); }
    void clear() {
        if (secret) crypto::secure_zero(secret->data(), secret->size());
        secret.reset();
        failure.reset();
        counterDown = false;
        migrated.reset();
        rollbackCounters.reset();
    }
};

// What the encryption key of a value is made of: the project's secret (factoria.json "storage"."encryptionSecret", empty
// when the project has none) and the game id that salts it, and where the secret store is: `appId` is the id the store
// keeps this game's items under ("" = this host has no store: every key is a v1 key and a v2 file cannot be opened).
struct KeyMaterial {
    std::string secret;
    std::string gameId;
    std::string appId;
    // Who is signed in to the platform: "<backend>:<player id>", "" when nobody is. A keyVersion 3 save is sealed with it.
    std::string accountId;
    StoreCache* cache = nullptr;  // optional: the store's answer kept between calls
    // Keys whose v1 file the game chose to accept after the move to v2 (storage.resetProtection(key)); optional.
    const std::set<std::string>* acceptV1 = nullptr;
    // Read what a file holds without the rollback checks of this device's secret store (the counters of another device's copy).
    bool ignoreCounter = false;
};
// An Error that teaches when the project has no secret (or one that is too short to be a random value); empty otherwise.
std::optional<Error> check_secret(const KeyMaterial& material);
// The v1 key that seals the value of storage key `key`: HKDF-SHA256 over the secret, salted with the game id, with
// "factoria.storage.v1:" + key as the context, so a file copied under another key (or into another game) does not open.
// An Error that teaches when the project has no secret (or one that is too short to be a random value).
Result<crypto::Key> derive_key(const KeyMaterial& material, const std::string& key);

// The bytes the secret store derives for this game (kStoreKeyName, kStoreKeyInfo), from `material.cache` when it has them.
// False with `problem` set when the store cannot give them (KeyLost, Busy, Unavailable).
bool store_secret(const KeyMaterial& material, SecretBytes& out, Problem& problem);
// The v2 key of storage key `key`: HKDF-SHA256 over (the project's secret, then the store's bytes), salted with the game id,
// with "factoria.storage.v2:" + key as the context. A file sealed with it only opens on a machine whose store holds the same
// key, so a save copied to another machine does not open.
Result<crypto::Key> derive_key_v2(const KeyMaterial& material, const std::string& key, const SecretBytes& storeBytes);
// The v3 key of storage key `key`: HKDF-SHA256 over (the project's secret, a 0 byte, "account:" and the account id), salted with the
// game id, with "factoria.storage.v3:" + key as the context. No store bytes: the save travels between devices of one account (the
// cloud), so a save sealed with it opens wherever the same account is signed in with the same project secret. The account id is not a
// secret: this binds the save to an account, it does not hide it from the account's owner. NotSignedIn (as `reason` of the caller)
// when `material.accountId` is empty.
Result<crypto::Key> derive_key_v3(const KeyMaterial& material, const std::string& key);
// A problem from the last failed secret store call of this thread (secret_store_last_failure), with its teaching message.
Problem problem_from_store(const Error& error, const std::string& what);

// What a key's file holds. Plain:      {"key": "slot1", "value": <the value>}
//                       Compressed: {"key": "slot1", "z": "zlib", "n": <size of the value's JSON text>, "data": "<base64>"}
//                       Encrypted:  {"key": "slot1", "enc": "chacha20poly1305", "z"?: "zlib", "n"?: ..., "data": "<base64 of a
//                                    crypto.h sealed blob of the value's JSON text (zlib-compressed when "z")>"}
//                       Encrypted with the secret store (v2): the same plus "keyVersion": 2 and, for a key written with
//                                    rollback protection, "counter": <n>, the save's number (1, 2, 3...).
//                       Encrypted with the platform account (v3, `cloud: true`): the same with "keyVersion": 3.
// `sealKey` non-null seals the value (a fresh random salt and nonce each time); the blob's associated data is "zlib" or
// "json", so the unauthenticated "z" flag cannot be flipped without the file failing to open. A v2 blob's associated data is
// "factoria.save.v<version>;<zlib|json>;counter=<n|none>": a file without "keyVersion" is v1, and changing, adding or removing
// "keyVersion" or "counter" makes it fail to open (another key, another associated data). An Error only when the operating
// system's random source fails.
Result<std::string> encode(const std::string& key, const std::string& valueText, bool compress,
                           const crypto::Key* sealKey = nullptr);
// What seals a v2 value: its key and the save number (0: no rollback protection, no "counter" in the file).
struct Seal {
    const crypto::Key* key = nullptr;
    int version = 1;  // 1, 2 or 3
    std::uint64_t counter = 0;
};
Result<std::string> encode_sealed(const std::string& key, const std::string& valueText, bool compress,
                                  const Seal& seal);
// "" when a value whose JSON text is `valueText` can be saved under `key`: the file wraps it in one more object, and a file
// nested deeper than kMaxJsonDepth does not read back. Otherwise a message that teaches (the key, how deep, the limit, the fix).
std::string too_deep_problem(const std::string& key, const std::string& valueText);
// The same message for a value nested `howDeep` levels ("300", "more than 255"): storage.set's script side, which stops
// converting a value at the first level past the limit, says it this way.
std::string too_deep_message(const std::string& key, const std::string& howDeep);
struct Decoded {
    std::string key;
    Json value;
    bool compressed = false;
    bool encrypted = false;
    int keyVersion = 1;         // 2: sealed with the secret store's bytes too; 3: sealed with the platform account
    std::uint64_t counter = 0;  // the save number of a rollback-protected file, 0 when it has none
    std::uint64_t raiseTo =
        0;  // nonzero: the store's counter is behind this file's (a crash between the file and the counter, or a
            // counter made again after storage.resetProtection): the caller raises it, decode never writes
    Reason reason =
        Reason::None;  // on a failure: not None when the file is intact and the secret store is why it did not open
};
// Reads a key file's text. On failure `problem` says what is wrong. An encrypted file needs `material` (null = a reader that
// cannot decrypt, like a listing of damaged files that does not care); a file that fails authentication is "damaged"
// (reason None). A v2 file also asks the secret store: when it cannot answer, or the file is an older copy than the
// store's counter, decode fails with the typed `reason` and the file is NOT damaged: it stays where it is.
bool decode(const std::string& text, Decoded& out, std::string& problem, const KeyMaterial* material = nullptr);

// A key that is zeroed when it is released, and that a Job can move around without copying the bytes.
struct KeyDeleter {
    void operator()(crypto::Key* k) const {
        crypto::secure_zero(*k);
        delete k;
    }
};
using KeyBox = std::unique_ptr<crypto::Key, KeyDeleter>;

// How a write is sealed, decided on the main thread (the store is asked there) and carried out by whoever writes the file.
struct SealPlan {
    KeyBox key;  // set (a heap copy that is zeroed on release)
    int version = 1;
    std::uint64_t counter = 0;  // the save number to write, 0: none
    std::string appId, counterName;
    std::string
        fallbackNote;  // not empty: the secret store could not be used and the key is the v1 one: say it in the log
};
// Chooses the key for sealing storage key `key`: the v2 key, from the store's bytes. With `rollback` the save number is the
// larger of the store's counter and `plannedBefore` (the last number this run gave the key, for writes still on their way to the
// store), plus 1. Fails with `reason` set when the store is the cause (KeyLost, CounterLost, Busy, Unavailable); an Error without
// a reason is the project's missing or short secret. It never falls back to the v1 key: that is plan_seal_v1, which the caller
// may use for a key that has no v2 save to protect.
// With `account` the key is the v3 one (the platform account, no store bytes: the store is asked only for the rollback counter),
// and a missing account is `reason` NotSignedIn.
Result<SealPlan> plan_seal(const KeyMaterial& material, const std::string& key, bool rollback,
                           std::uint64_t plannedBefore, Reason& reason, bool account = false);
// The v1 key (the project's secret alone) for a key written while the store does not answer; `note` (why) goes in the plan's
// fallbackNote for the log.
Result<SealPlan> plan_seal_v1(const KeyMaterial& material, const std::string& key, const std::string& note);
// Raises the store's counter `counterName` to `value` once the file that carries that number is written. "" on success;
// otherwise the message (the file is written and stays valid: a number above the store's is accepted at the next load) and `reason`.
// It first raises kRollbackCounter (the cache, when given, learns it); the writer thread passes none.
std::string raise_counter(const std::string& appId, const std::string& counterName, std::uint64_t value,
                          const std::string& key, Reason& reason, StoreCache* cache = nullptr);
// What a sealed write needs once its file is on disk: raises the store's counter to `seal.counter`. When another copy of the game
// took that number in between (the store refuses it: `reason` RolledBack), the file is written again, once, with the number after
// the store's (the same key seals it: a number is not part of the key) and the counter is raised to that; `seal.counter` and
// `text` then hold what the file says. "" on success; otherwise the message (the file stays as it was written last).
std::string finish_sealed_write(const std::filesystem::path& file, const std::string& key, const std::string& valueText,
                                bool compress, Seal& seal, const std::string& appId, const std::string& counterName,
                                std::string& text, Reason& reason);
// The migration marker (kMigratedCounter): "" when it is set, or was just raised; otherwise why it could not be (the store does
// not answer): the migration stays pending and the next load tries again.
std::string ensure_migration_marker(const KeyMaterial& material);
// Whether the migration marker reads set (once per load with a cache). `answered` false: the store did not say.
bool migration_marker_set(const KeyMaterial& material, bool& answered);
// Whether the folder's hint file says this device moved to v2 keys (see kMigratedHint), and writes it. Best effort.
bool migrated_hint_exists();
void write_migrated_hint();

// One write that setAsync asked for.
struct Job {
    int id = 0;
    std::string key;
    std::string valueText;  // the value as compact JSON, made on the main thread
    bool compress = false;
    bool encrypt = false;
    KeyBox
        sealKey;  // when `encrypt`: chosen on the main thread (plan_seal); one heap copy that moves with the job and is zeroed once it has run
    int keyVersion = 1;  // 2: sealKey is a v2 key, 3: a v3 (account) key
    std::uint64_t counter =
        0;  // the save number written into the file; once the file is written the store's counter is raised to it
    std::string counterApp, counterName;
    bool persist = false;  // false: nothing goes to disk (memory storage); the job only measures its size
    std::filesystem::path file;
    // result
    bool ok = true;
    std::string error;
    Reason reason = Reason::None;  // when !ok: the secret store's part in it
    std::size_t bytes = 0;         // size of the key's file
};

// Runs jobs one after another, in the order they were submitted. With a worker thread (desktop and mobile, persistent
// storage) they run beside the game; without one (the web has no threads, and memory storage has nothing to wait for)
// they run in pump(), which the engine calls between frames.
class Writer {
public:
    Writer() = default;
    ~Writer();
    Writer(const Writer&) = delete;
    Writer& operator=(const Writer&) = delete;

    void submit(Job job, bool threaded);
    // Runs the jobs that wait and no worker owns (no-op when the worker has them).
    void pump();
    // Returns once every submitted job has run.
    void drain();
    // Jobs that finished since the last call, in submit order.
    std::vector<Job> take_done();
    bool idle();

private:
    void run(Job& job);
    void worker_main();

    std::mutex mutex_;
    std::condition_variable wake_, idleCv_;
    std::deque<Job> queue_;
    std::vector<Job> done_;
    std::thread worker_;
    bool stop_ = false;
    bool busy_ = false;
    bool workerMode_ = false;
};

}  // namespace fa::storage_files
