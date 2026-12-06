// The grants journal: what the server remembers (docs/platform/PLATFORM_VALIDATOR.md, "What it stores").
//
// <dataDir>/grants.jsonl, append-only, one JSON object per line, one line per transaction that was granted. A line is written
// under the repo's file lock (so two server processes on one folder cannot grant a transaction twice) and flushed to disk
// before the server answers: an answer the game got is a grant the journal has. The key of a grant is the store plus the
// store's transaction id; asking again with the same transaction and the same receipt (its SHA-256 is in the line) answers the
// same entitlement again (duplicate: true) and writes nothing.
//
// A subscription's period ends and the store renews it: the same transaction id, a later expiry. The journal records that as
// a second kind of line, an UPDATE, appended after the grant it belongs to:
//   {"update":"expiresAt","store":"google","transactionId":"...","expiresAt":<UTC ms>,"updatedAt":<UTC ms>,"receiptHash":"..."}
// A load folds the updates into their grants in file order (the expiry only ever rises; the grant's first line stays the
// identity: product, playerId, grantedAt). A journal without update lines loads as before; an older server that meets an update
// line skips it with a warning, which keeps the first expiry.
//
// At start the file is read: a line that is not a valid grant (a torn last line after a crash, or one edited by hand) is skipped
// with a warning that names its number, and the next append starts on a new line, so the damaged one stays apart.
#pragma once

#include <cstdint>
#include <map>
#include <memory>
#include <mutex>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/tooling/validator_checker.h"

namespace fa {

// A grant as written to the journal.
struct GrantRecord {
    std::string store, transactionId;
    std::string productId;       // the catalog id the game asked for
    std::string storeProductId;  // the store's
    PurchaseKind kind = PurchaseKind::Consumable;
    int quantity = 1;
    std::optional<std::int64_t> expiresAtMs;
    std::string environment;
    std::string playerId;        // what the game sent, "" when nothing
    std::string integrityToken;  // what the game sent, "" when nothing (kept as received, not judged); in the file only
    // SHA-256 of integrityToken ("" when there was none). The journal keeps this in memory instead of the token (up to
    // 16 KB each, a million grants would be gigabytes); the token stays in the file.
    std::string integrityTokenHash;
    std::string integrityChallenge;
    // What the integrity judge found about integrityToken (validator_integrity.h, PurchaseIntegrity::record): null when nothing
    // was judged. The file keeps the whole verdict; in memory only its summary (kind, judged, ok, problem, error) stays.
    Json integrityVerdict;
    // SHA-256 (64 hex characters) of the receipt the grant was made for; "" for a line written without one. Never the receipt
    // itself. A transaction asked again answers from this record only when the new receipt has the same hash; otherwise the
    // store's checker looks at the new receipt again (a transaction id alone is not a proof of purchase).
    std::string receiptHash;
    std::int64_t grantedAtMs = 0;

    Json to_json() const;
    static std::optional<GrantRecord> from_json(const Json& j);
};

struct GrantResult {
    GrantRecord record;      // the grant now in the journal (the older one when `duplicate`)
    bool duplicate = false;  // this transaction was granted before: nothing was written
    bool productMismatch =
        false;  // duplicate, but for another product than this request names: the record is the old one
};

class ValidatorJournal {
public:
    // Maximum entries kept (a safety net: a journal that large is a problem to look at, not to keep growing). Each one
    // is a few hundred bytes in memory (the integrity token is not kept, only its hash), and the whole file is read at
    // start.
    static constexpr std::size_t kMaxEntries = 2'000'000;
    static constexpr std::size_t kMaxLineBytes = 64 * 1024;
    // ownership.jsonl stops taking lines at this size (a safety net, like kMaxEntries: archive the file to go on).
    static constexpr std::uint64_t kMaxProofBytes = 256ull * 1024 * 1024;

    // Opens <dataDir>/grants.jsonl (creating the folder and the file) and loads it. `warnings` gets one sentence per skipped
    // line. The error says what could not be opened.
    static Result<std::unique_ptr<ValidatorJournal>> open(const std::string& dataDir,
                                                          std::vector<std::string>* warnings);

    // The grant of `candidate` (its grantedAtMs is the time to write): written and flushed, or the older one. Thread-safe and
    // safe against other processes on the same folder. An Error (the lock could not be taken, the disk is full, the journal is
    // full) grants nothing: the game gets a retryable answer.
    Result<GrantResult> grant(const GrantRecord& candidate);
    // Raises the expiry of an earlier grant (a renewed subscription): writes an update line when `expiresAtMs` is later than the
    // recorded one, and answers with the grant as it is now (`duplicate` is always true). `receiptHash` (may be "") replaces the
    // recorded hash of the receipt, so the renewed receipt answers from the journal like the first one did. An error (lock, disk,
    // no such grant) changes nothing. Thread-safe and safe against other processes, like grant().
    Result<GrantResult> extend(const std::string& store, const std::string& transactionId, std::int64_t expiresAtMs,
                               const std::string& receiptHash, std::int64_t nowMs);
    // Appends one line to <dataDir>/ownership.jsonl, the record of an ownership proof the validator judged (what the game sent
    // as proof is never in it, only its SHA-256), flushed to disk before the server answers. Under the same file lock as
    // grant(). An Error (the lock, the disk, the file is over kMaxProofBytes) records nothing: the game gets a retryable answer.
    Result<void> record_proof(const Json& line);
    std::optional<GrantRecord> find(const std::string& store, const std::string& transactionId) const;
    std::size_t size() const;
    const std::string& path() const { return path_; }
    ~ValidatorJournal();

private:
    ValidatorJournal() = default;
    // Reads what was appended since `offset_` (by this process or another). The file lock and `mutex_` are held by the
    // caller. A file that is shorter than what was read, or whose first or last bytes read earlier are not the same any
    // more (it was replaced), is read from its start again.
    Result<void> catch_up_locked(std::vector<std::string>* warnings);
    // Remembers the first and the last bytes of what was read (a fingerprint of the file) once `offset_` has moved.
    void remember_fingerprint_locked();
    bool apply_update(const Json& line);  // the mutex is held
    std::string path_, dir_;
    mutable std::mutex mutex_;
    std::map<std::string, GrantRecord> grants_;  // key: store + '\n' + transactionId
    std::uint64_t offset_ = 0;                   // bytes of the file already read
    std::uint64_t lineNumber_ = 0;
    bool endsWithNewline_ = true;
    std::string head_, tail_;  // the first and the last (up to 128) bytes of the first `offset_` bytes of the file
};

// The size at which ownership.jsonl stops taking lines (ValidatorJournal::kMaxProofBytes). Only tests write it, to reach the limit
// without writing 256 MiB (restored after).
std::uint64_t& validator_proof_journal_limit();

}  // namespace fa
