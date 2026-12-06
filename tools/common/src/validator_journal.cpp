// The grants journal (fa/tooling/validator_journal.h).
#include "fa/tooling/validator_journal.h"

#include <cstdio>
#include <filesystem>
#include <fstream>

#ifdef _WIN32
#include <io.h>
#else
#include <fcntl.h>
#include <unistd.h>
#endif

#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/core/log.h"
#include "fa/tooling/feedback_share.h"
#include "fa/tooling/validator_integrity.h"

namespace fa {

namespace stdfs = std::filesystem;

namespace {

constexpr const char* kJournalFile = "grants.jsonl";
constexpr const char* kProofFile = "ownership.jsonl";
constexpr const char* kJournalLock = "journal.lock";
constexpr std::uint32_t kKeepAliveBlocks = 64;  // 64 blocks of 16 KiB = 1 MiB read between two refreshes

std::string key_of(const std::string& store, const std::string& transactionId) { return store + "\n" + transactionId; }

std::FILE* open_append(const stdfs::path& p) {
#ifdef _WIN32
    return ::_wfopen(fs::os_path(p).c_str(), L"ab");
#else
    // Created readable by its owner only: the journal holds player ids and integrity tokens.
    const int fd = ::open(p.c_str(), O_WRONLY | O_CREAT | O_APPEND, 0600);
    if (fd < 0) return nullptr;
    std::FILE* f = ::fdopen(fd, "ab");
    if (!f) ::close(fd);
    return f;
#endif
}

bool flush_to_disk(std::FILE* f) {
    if (std::fflush(f) != 0) return false;
#ifdef _WIN32
    return ::_commit(::_fileno(f)) == 0;
#else
    return ::fsync(::fileno(f)) == 0;
#endif
}

// What the journal keeps in memory of a grant: everything, but the integrity token (up to 16 KB) is reduced to its
// hash and the verdict to its summary. The file keeps both as received.
void compact(GrantRecord& r) {
    if (!r.integrityVerdict.is_null()) r.integrityVerdict = integrity_summary(r.integrityVerdict);
    if (!r.integrityToken.empty()) r.integrityTokenHash = sha256_hex(r.integrityToken);
    r.integrityToken.clear();
    r.integrityToken.shrink_to_fit();
}

// The lock of the journal as an error to answer with, when it is not held.
Error lock_error(const ShareLock& lock) {
    return Error{"Cannot take the journal's lock: " +
                     (lock.error().empty() ? std::string("the lock file could not be created") : lock.error()),
                 "Another validator process may hold it; try again in a few seconds."};
}

constexpr std::size_t kFingerprintBytes = 128;

}  // namespace

Json GrantRecord::to_json() const {
    Json j = Json::object();
    j["store"] = store;
    j["transactionId"] = transactionId;
    j["productId"] = productId;
    j["storeProductId"] = storeProductId;
    j["type"] = purchase_kind_name(kind);
    j["quantity"] = quantity;
    if (expiresAtMs) j["expiresAt"] = *expiresAtMs;
    j["environment"] = environment;
    if (!playerId.empty()) j["playerId"] = playerId;
    if (!integrityToken.empty()) j["integrityToken"] = integrityToken;
    if (!integrityChallenge.empty()) j["integrityChallenge"] = integrityChallenge;
    if (!integrityVerdict.is_null()) j["integrityVerdict"] = integrityVerdict;
    if (!receiptHash.empty()) j["receiptHash"] = receiptHash;
    j["grantedAt"] = grantedAtMs;
    return j;
}

std::optional<GrantRecord> GrantRecord::from_json(const Json& j) {
    if (!j.is_object()) return std::nullopt;
    const auto text = [&](const char* key, std::string& out, bool required) {
        const auto it = j.find(key);
        if (it == j.end()) return !required;
        if (!it->is_string()) return false;
        out = it->get<std::string>();
        return !required || !out.empty();
    };
    GrantRecord r;
    if (!text("store", r.store, true) || !text("transactionId", r.transactionId, true) ||
        !text("productId", r.productId, true) || !text("storeProductId", r.storeProductId, false) ||
        !text("environment", r.environment, false) || !text("playerId", r.playerId, false) ||
        !text("integrityToken", r.integrityToken, false) || !text("integrityChallenge", r.integrityChallenge, false) ||
        !text("receiptHash", r.receiptHash, false))
        return std::nullopt;
    std::string type;
    if (!text("type", type, true)) return std::nullopt;
    const auto kind = purchase_kind_from_name(type);
    if (!kind) return std::nullopt;
    r.kind = *kind;
    if (const auto v = j.find("integrityVerdict"); v != j.end() && v->is_object()) r.integrityVerdict = *v;
    const auto q = j.find("quantity");
    if (q != j.end()) {
        if (!q->is_number_integer() || q->get<long long>() < 1 || q->get<long long>() > 1000000) return std::nullopt;
        r.quantity = static_cast<int>(q->get<long long>());
    }
    if (const auto e = j.find("expiresAt"); e != j.end()) {
        if (!e->is_number_integer()) return std::nullopt;
        r.expiresAtMs = e->get<long long>();
    }
    const auto g = j.find("grantedAt");
    if (g == j.end() || !g->is_number_integer()) return std::nullopt;
    r.grantedAtMs = g->get<long long>();
    return r;
}

ValidatorJournal::~ValidatorJournal() = default;

// {"update":"expiresAt", store, transactionId, expiresAt, receiptHash?}: false when its grant is not (yet) in the map or the line
// is malformed; the expiry never goes down.
bool ValidatorJournal::apply_update(const Json& line) {
    const auto text = [&](const char* key) {
        const auto it = line.find(key);
        return it != line.end() && it->is_string() ? it->get<std::string>() : std::string();
    };
    const auto expires = line.find("expiresAt");
    if (line.value("update", "") != "expiresAt" || expires == line.end() || !expires->is_number_integer()) return false;
    const auto it = grants_.find(key_of(text("store"), text("transactionId")));
    if (it == grants_.end()) return false;
    const long long value = expires->get<long long>();
    if (!it->second.expiresAtMs || value > *it->second.expiresAtMs) it->second.expiresAtMs = value;
    if (const std::string hash = text("receiptHash"); !hash.empty()) it->second.receiptHash = hash;
    return true;
}

Result<std::unique_ptr<ValidatorJournal>> ValidatorJournal::open(const std::string& dataDir,
                                                                 std::vector<std::string>* warnings) {
    if (dataDir.empty())
        return make_error("The validator has no data folder.",
                          "Pass dataDir (a folder on the server where the journal of grants is kept).");
    std::unique_ptr<ValidatorJournal> j(new ValidatorJournal());
    const stdfs::path dir = fs::path_from_utf8(dataDir);
    std::error_code ec;
    stdfs::create_directories(fs::os_path(dir), ec);
    if (ec || !stdfs::is_directory(fs::os_path(dir)))
        return make_error("Cannot use '" + dataDir + "' as the validator's data folder: " +
                              (ec ? ec.message() : std::string("it is not a folder")) + ".",
                          "Pick a folder the server may write to (dataDir).");
    j->dir_ = dataDir;
    j->path_ = fs::path_to_utf8(dir / kJournalFile);
    {
        // Make sure the file exists, then load it.
        std::FILE* f = open_append(dir / kJournalFile);
        if (!f)
            return make_error("Cannot open the journal '" + j->path_ + "' for writing.",
                              "Check that the server may write in " + dataDir + ".");
        std::fclose(f);
    }
#ifndef _WIN32
    // The files are created readable by their owner only, but one that already exists keeps the mode it has (grants.jsonl holds
    // player ids and integrity tokens, ownership.jsonl the nonces and verdicts of proofs): close it to the others and say so.
    for (const char* name : {kJournalFile, kProofFile}) {
        std::error_code permissionError;
        const std::string file = fs::path_to_utf8(dir / name);
        if (!stdfs::is_regular_file(fs::os_path(dir / name), permissionError)) continue;
        const auto status = stdfs::status(fs::os_path(dir / name), permissionError);
        const auto others = stdfs::perms::group_all | stdfs::perms::others_all;
        if (!permissionError && (status.permissions() & others) != stdfs::perms::none) {
            stdfs::permissions(fs::os_path(dir / name), others, stdfs::perm_options::remove, permissionError);
            const std::string text = permissionError ? "The journal " + file +
                                                           " can be read by other users and its permissions could "
                                                           "not be changed (" +
                                                           permissionError.message() +
                                                           "): it holds player ids; run chmod 600 on it."
                                                     : "The journal " + file +
                                                           " could be read by other users: its permissions are now "
                                                           "owner-only (it holds player ids and integrity tokens).";
            FA_WARN("validator", "{}", text);
            if (warnings) warnings->push_back(text);
        }
    }
#endif
    // Read under the file lock like every later catch-up: another validator process may be appending to the file right
    // now.
    ShareLock fileLock(share_env(), dir, -1, kJournalLock);
    if (!fileLock.held()) return lock_error(fileLock);
    std::lock_guard<std::mutex> lock(j->mutex_);
    if (auto r = j->catch_up_locked(warnings); !r.ok()) return r.error();
    return j;
}

void ValidatorJournal::remember_fingerprint_locked() {
    head_.clear();
    tail_.clear();
    if (offset_ == 0) return;
    std::ifstream in(fs::os_path(fs::path_from_utf8(path_)), std::ios::binary);
    if (!in) return;
    const std::size_t n = static_cast<std::size_t>(std::min<std::uint64_t>(offset_, kFingerprintBytes));
    const auto read_at = [&](std::uint64_t at, std::string& out) {
        out.assign(n, '\0');
        in.clear();
        in.seekg(static_cast<std::streamoff>(at));
        in.read(out.data(), static_cast<std::streamsize>(n));
        out.resize(static_cast<std::size_t>(std::max<std::streamsize>(0, in.gcount())));
    };
    read_at(0, head_);
    read_at(offset_ - n, tail_);
}

Result<void> ValidatorJournal::catch_up_locked(std::vector<std::string>* warnings) {
    std::ifstream in(fs::os_path(fs::path_from_utf8(path_)), std::ios::binary);
    if (!in) return make_error("Cannot read the journal '" + path_ + "'.", "Check the file's permissions.");
    in.seekg(0, std::ios::end);
    const std::uint64_t size = static_cast<std::uint64_t>(in.tellg());
    // A file somebody replaced is read from the start again: a shorter one is seen by its size; one of the same size or
    // longer by the first and the last bytes read before (an append-only file never changes those).
    bool replaced = size < offset_;
    if (!replaced && offset_ > 0) {
        const auto matches = [&](std::uint64_t at, const std::string& expected) {
            std::string now(expected.size(), '\0');
            in.clear();
            in.seekg(static_cast<std::streamoff>(at));
            in.read(now.data(), static_cast<std::streamsize>(now.size()));
            return static_cast<std::size_t>(in.gcount()) == now.size() && now == expected;
        };
        replaced = !matches(0, head_) || !matches(offset_ - tail_.size(), tail_);
    }
    if (replaced) {
        FA_WARN("validator",
                "The journal {} was replaced while the server was running: reading it again from the start.", path_);
        grants_.clear();
        offset_ = 0;
        lineNumber_ = 0;
        endsWithNewline_ = true;
        head_.clear();
        tail_.clear();
    }
    in.clear();
    in.seekg(static_cast<std::streamoff>(offset_));
    const auto warn = [&](const std::string& text) {
        FA_WARN("validator", "{}", text);
        if (warnings) warnings->push_back(text);
    };
    const auto take_line = [&](const std::string& line, bool oversize) {
        ++lineNumber_;
        if (line.empty() && !oversize) return;
        std::optional<GrantRecord> rec;
        Json parsed;
        if (!oversize) {
            parsed = parse_json_lenient(line);
            if (parsed.is_object() && parsed.contains("update")) {  // an update of a grant above: fold it in
                if (!apply_update(parsed))
                    warn("journal " + path_ + ", line " + std::to_string(lineNumber_) +
                         " is an update of a grant this journal does not have: skipped.");
                return;
            }
            rec = GrantRecord::from_json(parsed);
        }
        if (!rec) {
            warn("journal " + path_ + ", line " + std::to_string(lineNumber_) +
                 " is not a valid grant (a write cut short by a crash, or edited by hand): skipped.");
            return;
        }
        compact(*rec);
        grants_.emplace(key_of(rec->store, rec->transactionId), std::move(*rec));
    };
    std::string line;
    bool oversize = false;
    char block[16 * 1024];
    std::uint64_t consumed = 0;
    std::uint32_t blocks = 0;
    while (in) {
        in.read(block, sizeof block);
        const std::streamsize n = in.gcount();
        if (n <= 0) break;
        consumed += static_cast<std::uint64_t>(n);
        // A huge file takes seconds to read: refresh the file lock's time every kKeepAliveBlocks blocks (1 MiB, a few
        // ms of work; the call is one stat) so another process never takes the lock over from a live reader.
        if (++blocks % kKeepAliveBlocks == 0) ShareLock::keep_alive();
        for (std::streamsize i = 0; i < n; ++i) {
            if (block[i] == '\n') {
                take_line(line, oversize);
                line.clear();
                oversize = false;
            } else if (!oversize) {
                line.push_back(block[i]);
                if (line.size() > kMaxLineBytes) {
                    oversize = true;
                    line.clear();
                }
            }
        }
    }
    if (consumed > 0)
        endsWithNewline_ = line.empty() && !oversize;  // nothing new: what the last read found still holds
    if (consumed > 0 && !endsWithNewline_)
        take_line(line, oversize);  // the last line has no end of line: a torn write, or complete but cut before "\n"
    offset_ += consumed;
    if (consumed > 0 || head_.empty()) remember_fingerprint_locked();
    return {};
}

Result<GrantResult> ValidatorJournal::grant(const GrantRecord& candidate) {
    const std::string key = key_of(candidate.store, candidate.transactionId);
    const auto existing = [&]() -> std::optional<GrantResult> {  // mutex_ held
        const auto it = grants_.find(key);
        if (it == grants_.end()) return std::nullopt;
        GrantResult r;
        r.record = it->second;
        r.duplicate = true;
        r.productMismatch = it->second.productId != candidate.productId;
        return r;
    };
    {
        std::lock_guard<std::mutex> lock(mutex_);
        if (auto r = existing()) return *r;
        if (grants_.size() >= kMaxEntries)
            return make_error(
                "The journal holds " + std::to_string(grants_.size()) + " grants, its limit.",
                "Archive grants.jsonl in the data folder and start a new one (docs/platform/PLATFORM_VALIDATOR.md).");
    }
    // The file lock is taken with mutex_ free: a wait for another process (up to the lock's wait) stops this request
    // only, not find() and the other workers. The order is always the file lock, then mutex_.
    ShareLock fileLock(share_env(), fs::path_from_utf8(dir_), -1, kJournalLock);
    if (!fileLock.held()) return lock_error(fileLock);
    std::lock_guard<std::mutex> lock(mutex_);
    if (auto r = catch_up_locked(nullptr); !r.ok()) return r.error();
    if (auto r = existing()) return *r;
    std::string text = candidate.to_json().dump(-1, ' ', false, Json::error_handler_t::replace);
    text.push_back('\n');
    if (text.size() > kMaxLineBytes)
        return make_error("The grant is " + std::to_string(text.size()) + " bytes, over the journal's line limit.",
                          "The integrity token or player id the game sent is too large.");
    std::FILE* f = open_append(fs::path_from_utf8(path_));
    if (!f)
        return make_error("Cannot open the journal '" + path_ + "' for writing.",
                          "Check the data folder's permissions.");
    const std::string prefix = endsWithNewline_ ? std::string() : std::string("\n");
    const std::string all = prefix + text;
    const bool written = std::fwrite(all.data(), 1, all.size(), f) == all.size() && flush_to_disk(f);
    std::fclose(f);
    if (!written)
        return make_error("Cannot write the journal '" + path_ + "' (disk full?).",
                          "Free space in the data folder; nothing was granted.");
    offset_ += all.size();
    ++lineNumber_;
    endsWithNewline_ = true;
    remember_fingerprint_locked();
    GrantRecord kept = candidate;
    compact(kept);
    grants_.emplace(key, kept);
    GrantResult r;
    r.record = std::move(kept);
    return r;
}

std::uint64_t& validator_proof_journal_limit() {
    static std::uint64_t limit = ValidatorJournal::kMaxProofBytes;
    return limit;
}

Result<void> ValidatorJournal::record_proof(const Json& line) {
    std::string text = line.dump(-1, ' ', false, Json::error_handler_t::replace);
    text.push_back('\n');
    if (text.size() > kMaxLineBytes)
        return make_error("The ownership record is " + std::to_string(text.size()) +
                              " bytes, over the journal's line limit.",
                          "The proof kind or the nonce the game sent is too large.");
    const stdfs::path file = fs::path_from_utf8(dir_) / kProofFile;
    ShareLock fileLock(share_env(), fs::path_from_utf8(dir_), -1, kJournalLock);
    if (!fileLock.held()) return lock_error(fileLock);
    std::error_code ec;
    const std::uintmax_t size = stdfs::file_size(file, ec);
    if (!ec && size >= validator_proof_journal_limit())
        return make_error(
            "The ownership journal '" + fs::path_to_utf8(file) + "' holds " + std::to_string(size) +
                " bytes, its limit.",
            "Archive ownership.jsonl in the data folder and start a new one (docs/platform/PLATFORM_VALIDATOR.md).");
    std::FILE* f = open_append(file);
    if (!f)
        return make_error("Cannot open the ownership journal '" + fs::path_to_utf8(file) + "' for writing.",
                          "Check the data folder's permissions.");
    const bool written = std::fwrite(text.data(), 1, text.size(), f) == text.size() && flush_to_disk(f);
    std::fclose(f);
    if (!written)
        return make_error("Cannot write the ownership journal '" + fs::path_to_utf8(file) + "' (disk full?).",
                          "Free space in the data folder.");
    return {};
}

Result<GrantResult> ValidatorJournal::extend(const std::string& store, const std::string& transactionId,
                                             std::int64_t expiresAtMs, const std::string& receiptHash,
                                             std::int64_t nowMs) {
    const std::string key = key_of(store, transactionId);
    const auto answer = [&]() -> Result<GrantResult> {  // mutex_ held
        const auto it = grants_.find(key);
        if (it == grants_.end())
            return make_error(
                "The journal has no grant of the transaction \"" + transactionId + "\" to extend.",
                "Only a transaction this validator granted can be renewed; the grants.jsonl in the data folder "
                "may have been replaced.");
        GrantResult r;
        r.record = it->second;
        r.duplicate = true;
        return r;
    };
    {
        std::lock_guard<std::mutex> lock(mutex_);
        const auto current = answer();
        if (!current.ok()) return current;
        if (current->record.expiresAtMs && *current->record.expiresAtMs >= expiresAtMs)
            return current;  // nothing to raise
    }
    // The file lock first, with mutex_ free (see grant()).
    ShareLock fileLock(share_env(), fs::path_from_utf8(dir_), -1, kJournalLock);
    if (!fileLock.held()) return lock_error(fileLock);
    std::lock_guard<std::mutex> lock(mutex_);
    if (auto r = catch_up_locked(nullptr); !r.ok()) return r.error();
    const auto after = answer();  // another process may have renewed it already
    if (!after.ok()) return after;
    if (after->record.expiresAtMs && *after->record.expiresAtMs >= expiresAtMs) return after;
    Json line = Json::object();
    line["update"] = "expiresAt";
    line["store"] = store;
    line["transactionId"] = transactionId;
    line["expiresAt"] = expiresAtMs;
    line["updatedAt"] = nowMs;
    if (!receiptHash.empty()) line["receiptHash"] = receiptHash;
    std::string text = line.dump(-1, ' ', false, Json::error_handler_t::replace);
    text.push_back('\n');
    if (text.size() > kMaxLineBytes)
        return make_error("The update is over the journal's line limit.",
                          "The transaction id or the receipt hash the game sent is too large.");
    std::FILE* f = open_append(fs::path_from_utf8(path_));
    if (!f)
        return make_error("Cannot open the journal '" + path_ + "' for writing.",
                          "Check the data folder's permissions.");
    const std::string all = (endsWithNewline_ ? std::string() : std::string("\n")) + text;
    const bool written = std::fwrite(all.data(), 1, all.size(), f) == all.size() && flush_to_disk(f);
    std::fclose(f);
    if (!written)
        return make_error("Cannot write the journal '" + path_ + "' (disk full?).",
                          "Free space in the data folder; nothing was renewed.");
    offset_ += all.size();
    ++lineNumber_;
    endsWithNewline_ = true;
    remember_fingerprint_locked();
    Json parsed = line;
    apply_update(parsed);
    return answer();
}

std::optional<GrantRecord> ValidatorJournal::find(const std::string& store, const std::string& transactionId) const {
    std::lock_guard<std::mutex> lock(mutex_);
    const auto it = grants_.find(key_of(store, transactionId));
    if (it == grants_.end()) return std::nullopt;
    return it->second;
}

std::size_t ValidatorJournal::size() const {
    std::lock_guard<std::mutex> lock(mutex_);
    return grants_.size();
}

}  // namespace fa
