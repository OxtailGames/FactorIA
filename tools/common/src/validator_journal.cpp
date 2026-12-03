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
#include "fa/core/log.h"
#include "fa/tooling/feedback_share.h"

namespace fa {

namespace stdfs = std::filesystem;

namespace {

constexpr const char* kJournalFile = "grants.jsonl";
constexpr const char* kJournalLock = "journal.lock";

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
    std::lock_guard<std::mutex> lock(j->mutex_);
    if (auto r = j->catch_up_locked(warnings); !r.ok()) return r.error();
    return j;
}

Result<void> ValidatorJournal::catch_up_locked(std::vector<std::string>* warnings) {
    std::ifstream in(fs::os_path(fs::path_from_utf8(path_)), std::ios::binary);
    if (!in) return make_error("Cannot read the journal '" + path_ + "'.", "Check the file's permissions.");
    in.seekg(0, std::ios::end);
    const std::uint64_t size = static_cast<std::uint64_t>(in.tellg());
    if (size < offset_) {  // somebody replaced the file with a shorter one: read it from the start again
        grants_.clear();
        offset_ = 0;
        lineNumber_ = 0;
    }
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
        grants_.emplace(key_of(rec->store, rec->transactionId), std::move(*rec));
    };
    std::string line;
    bool oversize = false;
    char block[16 * 1024];
    std::uint64_t consumed = 0;
    while (in) {
        in.read(block, sizeof block);
        const std::streamsize n = in.gcount();
        if (n <= 0) break;
        consumed += static_cast<std::uint64_t>(n);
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
    return {};
}

Result<GrantResult> ValidatorJournal::grant(const GrantRecord& candidate) {
    std::lock_guard<std::mutex> lock(mutex_);
    const std::string key = key_of(candidate.store, candidate.transactionId);
    const auto existing = [&]() -> std::optional<GrantResult> {
        const auto it = grants_.find(key);
        if (it == grants_.end()) return std::nullopt;
        GrantResult r;
        r.record = it->second;
        r.duplicate = true;
        r.productMismatch = it->second.productId != candidate.productId;
        return r;
    };
    if (auto r = existing()) return *r;
    if (grants_.size() >= kMaxEntries)
        return make_error(
            "The journal holds " + std::to_string(grants_.size()) + " grants, its limit.",
            "Archive grants.jsonl in the data folder and start a new one (docs/platform/PLATFORM_VALIDATOR.md).");
    ShareLock fileLock(share_env(), fs::path_from_utf8(dir_), -1, kJournalLock);
    if (!fileLock.held())
        return make_error("Cannot take the journal's lock: " + (fileLock.error().empty()
                                                                    ? std::string("the lock file could not be created")
                                                                    : fileLock.error()),
                          "Another validator process may hold it; try again in a few seconds.");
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
    grants_.emplace(key, candidate);
    GrantResult r;
    r.record = candidate;
    return r;
}

Result<GrantResult> ValidatorJournal::extend(const std::string& store, const std::string& transactionId,
                                             std::int64_t expiresAtMs, const std::string& receiptHash,
                                             std::int64_t nowMs) {
    std::lock_guard<std::mutex> lock(mutex_);
    const std::string key = key_of(store, transactionId);
    const auto answer = [&]() -> Result<GrantResult> {
        const auto it = grants_.find(key);
        if (it == grants_.end())
            return make_error("The journal has no grant of the transaction \"" + transactionId + "\" to extend.", "");
        GrantResult r;
        r.record = it->second;
        r.duplicate = true;
        return r;
    };
    const auto current = answer();
    if (!current.ok()) return current;
    if (current->record.expiresAtMs && *current->record.expiresAtMs >= expiresAtMs) return current;  // nothing to raise
    ShareLock fileLock(share_env(), fs::path_from_utf8(dir_), -1, kJournalLock);
    if (!fileLock.held())
        return make_error("Cannot take the journal's lock: " + (fileLock.error().empty()
                                                                    ? std::string("the lock file could not be created")
                                                                    : fileLock.error()),
                          "Another validator process may hold it; try again in a few seconds.");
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
    if (text.size() > kMaxLineBytes) return make_error("The update is over the journal's line limit.", "");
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
