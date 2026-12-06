// What the validator remembers of an App Attest key (validator_apple_judges.cpp): the public key its attestation proved and the
// counter of the last assertion it accepted. One file, <dataDir>/appattest.jsonl, append-only like the grants journal: a line when a
// key is first seen ({keyId, publicKey, counter, at}) and a line per accepted assertion ({keyId, counter, at}); the last counter of a
// key wins. Written under the repo's file lock (the journal's) and flushed to disk before the judge answers, so two validator
// processes on one folder, or two requests of one process, cannot both accept the same counter.
//
// The header is private to fa_tooling and its tests.
#pragma once

#include <cstdint>
#include <map>
#include <memory>
#include <mutex>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/pubkey.h"
#include "fa/core/types.h"

namespace fa {

class ShareLock;

struct AppAttestStoreLimits {
    // Keys kept: a safety net (a key is made per install; each takes about 250 bytes of memory). A new key past it is refused with
    // an error that says how to go on.
    std::size_t maxKeys = 500'000;
    // The file stops taking lines at this size (a counter line is about 100 bytes).
    std::uint64_t maxBytes = 256ull * 1024 * 1024;
    // At start, a file larger than this whose lines are mostly superseded counters is rewritten with one line per key.
    std::uint64_t compactAboveBytes = 8ull * 1024 * 1024;
};
// What a new store uses. Only tests write it (set before the validator starts, restored after).
AppAttestStoreLimits& app_attest_store_limits();

struct StoredAppKey {
    crypto::PublicKey publicKey;
    std::uint32_t counter = 0;
};

class AppAttestKeyStore {
public:
    // Opens (creates) <dataDir>/appattest.jsonl and loads it. `warnings` gets one sentence per skipped line.
    static Result<std::unique_ptr<AppAttestKeyStore>> open(const std::string& dataDir,
                                                           std::vector<std::string>* warnings,
                                                           AppAttestStoreLimits limits = app_attest_store_limits());
    ~AppAttestKeyStore();

    // One check-and-update: the store's mutex and the file lock are held for the life of the object, and the file is read up to
    // its end first, so what find() says is what every other request and process has stored.
    class Session {
    public:
        ~Session();
        const StoredAppKey* find(const std::string& keyId) const;
        // Stores a key seen for the first time. An Error (the file, the lock, the key limit) stores nothing.
        Result<void> add(const std::string& keyId, const StoredAppKey& key, std::int64_t nowMs);
        // Stores the counter of an accepted assertion. An Error stores nothing.
        Result<void> set_counter(const std::string& keyId, std::uint32_t counter, std::int64_t nowMs);

    private:
        friend class AppAttestKeyStore;
        explicit Session(AppAttestKeyStore& store);
        AppAttestKeyStore& store_;
        std::unique_lock<std::mutex> mutex_;
        std::unique_ptr<ShareLock> fileLock_;
    };
    // The session, or the Error that says why the store cannot be used (the lock, the file).
    Result<std::unique_ptr<Session>> begin();

    std::size_t size() const;
    const std::string& path() const { return path_; }

private:
    AppAttestKeyStore() = default;
    Result<void> catch_up_locked(std::vector<std::string>* warnings);
    Result<void> append_locked(const Json& line);
    void compact_locked(std::vector<std::string>* warnings);
    void remember_tail(const char* data, std::size_t size);
    std::string path_, dir_;
    AppAttestStoreLimits limits_;
    mutable std::mutex mutex_;
    std::map<std::string, StoredAppKey> keys_;
    std::uint64_t offset_ = 0, lines_ = 0;
    std::string tail_;  // the last bytes read or written, to see that the file was replaced
    bool endsWithNewline_ = true;
};

}  // namespace fa
