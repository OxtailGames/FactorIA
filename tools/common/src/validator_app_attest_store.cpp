// The App Attest key store (validator_app_attest_store.h).
#include "validator_app_attest_store.h"

#include <algorithm>
#include <cstdio>
#include <filesystem>
#include <fstream>

#ifdef _WIN32
#include <io.h>
#else
#include <fcntl.h>
#include <unistd.h>
#endif

#include "fa/core/crypto.h"
#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/core/pubkey.h"
#include "fa/core/strings.h"
#include "fa/tooling/feedback_share.h"

namespace fa {

namespace stdfs = std::filesystem;

namespace {

constexpr const char* kStoreFile = "appattest.jsonl";
constexpr const char* kStoreLock = "journal.lock";  // the lock of the grants journal: one lock for the data folder
constexpr std::size_t kMaxLineBytes = 4096;          // a line is about 200 bytes
constexpr std::size_t kTailBytes = 32;               // the bytes read last, to see that the file was replaced
constexpr std::uint32_t kKeepAliveBlocks = 64;

std::FILE* open_for_append(const stdfs::path& p) {
#ifdef _WIN32
    return ::_wfopen(fs::os_path(p).c_str(), L"ab");
#else
    const int fd = ::open(p.c_str(), O_WRONLY | O_CREAT | O_APPEND, 0600);  // owner only: the keys of the players' devices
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

std::string base64_of(const crypto::Bytes& bytes) { return base64_encode(bytes.data(), bytes.size()); }

Error lock_error(const ShareLock& lock) {
    return Error{"Cannot take the data folder's lock: " +
                     (lock.error().empty() ? std::string("the lock file could not be created") : lock.error()),
                 "Another validator process may be stuck on the data folder, or the folder is read-only. Nothing was judged: "
                 "the game asks again."};
}

}  // namespace

AppAttestStoreLimits& app_attest_store_limits() {
    static AppAttestStoreLimits limits;
    return limits;
}

AppAttestKeyStore::~AppAttestKeyStore() = default;

Result<std::unique_ptr<AppAttestKeyStore>> AppAttestKeyStore::open(const std::string& dataDir,
                                                                   std::vector<std::string>* warnings,
                                                                   AppAttestStoreLimits limits) {
    if (dataDir.empty())
        return make_error("The validator has no data folder for the App Attest keys.",
                          "Pass dataDir (the folder where the journal of grants is kept).");
    std::unique_ptr<AppAttestKeyStore> s(new AppAttestKeyStore());
    s->limits_ = limits;
    const stdfs::path dir = fs::path_from_utf8(dataDir);
    std::error_code ec;
    stdfs::create_directories(fs::os_path(dir), ec);
    if (ec || !stdfs::is_directory(fs::os_path(dir)))
        return make_error("Cannot use '" + dataDir + "' as the validator's data folder: " +
                              (ec ? ec.message() : std::string("it is not a folder")) + ".",
                          "Pick a folder the server may write to (dataDir).");
    s->dir_ = dataDir;
    s->path_ = fs::path_to_utf8(dir / kStoreFile);
    {
        std::FILE* f = open_for_append(dir / kStoreFile);
        if (!f)
            return make_error("Cannot open the App Attest key file '" + s->path_ + "' for writing.",
                              "Check that the server may write in " + dataDir + ".");
        std::fclose(f);
    }
#ifndef _WIN32
    {
        // Created owner-only, but a file that already exists keeps its mode: close it to the others.
        std::error_code permissionError;
        const auto status = stdfs::status(fs::os_path(dir / kStoreFile), permissionError);
        const auto others = stdfs::perms::group_all | stdfs::perms::others_all;
        if (!permissionError && (status.permissions() & others) != stdfs::perms::none) {
            stdfs::permissions(fs::os_path(dir / kStoreFile), others, stdfs::perm_options::remove, permissionError);
            const std::string text = permissionError
                                         ? "The App Attest key file " + s->path_ +
                                               " can be read by other users and its permissions could not be changed (" +
                                               permissionError.message() + "): run chmod 600 on it."
                                         : "The App Attest key file " + s->path_ +
                                               " could be read by other users: its permissions are now owner-only.";
            FA_WARN("validator", "{}", text);
            if (warnings) warnings->push_back(text);
        }
    }
#endif
    ShareLock fileLock(share_env(), dir, -1, kStoreLock);
    if (!fileLock.held()) return lock_error(fileLock);
    std::lock_guard<std::mutex> lock(s->mutex_);
    if (auto r = s->catch_up_locked(warnings); !r.ok()) return r.error();
    // Most lines of a busy server are superseded counters: one line per key is enough, and keeps the file well under its limit.
    if (s->offset_ > limits.compactAboveBytes && s->lines_ > 2 * s->keys_.size()) s->compact_locked(warnings);
    return s;
}

Result<void> AppAttestKeyStore::catch_up_locked(std::vector<std::string>* warnings) {
    std::ifstream in(fs::os_path(fs::path_from_utf8(path_)), std::ios::binary);
    if (!in) return make_error("Cannot read the App Attest key file '" + path_ + "'.", "Check the file's permissions.");
    in.seekg(0, std::ios::end);
    const std::uint64_t size = static_cast<std::uint64_t>(in.tellg());
    // A file somebody replaced (another validator process compacted it, or an operator did) is read from the start again: a shorter
    // one is seen by its size, one of the same size or longer by the last bytes read before (an append-only file keeps them).
    bool replaced = size < offset_;
    if (!replaced && offset_ > 0) {
        std::string now(tail_.size(), '\0');
        in.clear();
        in.seekg(static_cast<std::streamoff>(offset_ - tail_.size()));
        in.read(now.data(), static_cast<std::streamsize>(now.size()));
        replaced = static_cast<std::size_t>(in.gcount()) != now.size() || now != tail_;
    }
    if (replaced) {
        FA_WARN("validator", "The App Attest key file {} was replaced while the server was running: reading it again.", path_);
        keys_.clear();
        offset_ = 0;
        lines_ = 0;
        tail_.clear();
        endsWithNewline_ = true;
    }
    in.clear();
    in.seekg(static_cast<std::streamoff>(offset_));
    const auto warn = [&](const std::string& text) {
        FA_WARN("validator", "{}", text);
        if (warnings) warnings->push_back(text);
    };
    const auto take_line = [&](const std::string& line, bool oversize) {
        ++lines_;
        if (line.empty() && !oversize) return;
        const Json j = oversize ? Json() : parse_json_lenient(line);
        const auto keyId = j.is_object() && j.contains("keyId") && j["keyId"].is_string() ? j["keyId"].get<std::string>() : "";
        const bool counterOk = j.is_object() && j.contains("counter") && j["counter"].is_number_unsigned() &&
                               j["counter"].get<std::uint64_t>() <= 0xFFFFFFFFull;
        if (keyId.empty() || !counterOk) {
            warn("App Attest key file " + path_ + ", line " + std::to_string(lines_) +
                 " is not a key or a counter (a write cut short by a crash, or edited by hand): skipped.");
            return;
        }
        const std::uint32_t counter = static_cast<std::uint32_t>(j["counter"].get<std::uint64_t>());
        if (j.contains("publicKey")) {
            auto point = j["publicKey"].is_string() ? crypto::base64_decode_strict(j["publicKey"].get<std::string>())
                                                    : Result<crypto::Bytes>(Error{"not text", ""});
            if (!point || point->size() != 65 || (*point)[0] != 0x04) {
                warn("App Attest key file " + path_ + ", line " + std::to_string(lines_) +
                     " has a public key that is not a P-256 point: skipped.");
                return;
            }
            StoredAppKey key;
            key.publicKey.kind = crypto::KeyKind::EcP256;
            key.publicKey.ecPoint = std::move(*point);
            key.counter = counter;
            keys_[keyId] = std::move(key);
            return;
        }
        const auto it = keys_.find(keyId);
        if (it == keys_.end()) {
            warn("App Attest key file " + path_ + ", line " + std::to_string(lines_) +
                 " is a counter of a key this file does not have: skipped.");
            return;
        }
        it->second.counter = std::max(it->second.counter, counter);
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
        remember_tail(block, static_cast<std::size_t>(n));
        if (++blocks % kKeepAliveBlocks == 0) ShareLock::keep_alive();  // a big file takes seconds: keep the lock fresh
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
    if (consumed > 0) endsWithNewline_ = line.empty() && !oversize;
    if (consumed > 0 && !endsWithNewline_) take_line(line, oversize);
    offset_ += consumed;
    return {};
}

void AppAttestKeyStore::remember_tail(const char* data, std::size_t size) {
    tail_.append(data, size);
    if (tail_.size() > kTailBytes) tail_.erase(0, tail_.size() - kTailBytes);
}

Result<void> AppAttestKeyStore::append_locked(const Json& line) {
    std::string text = line.dump(-1, ' ', false, Json::error_handler_t::replace);
    text.push_back('\n');
    if (!endsWithNewline_) text.insert(text.begin(), '\n');  // the file ended in a torn line
    if (offset_ + text.size() > limits_.maxBytes) {
        // Full: the superseded counters go first.
        std::vector<std::string> ignored;
        compact_locked(&ignored);
        if (offset_ + text.size() > limits_.maxBytes)
            return make_error("The App Attest key file '" + path_ + "' holds " + std::to_string(offset_) +
                                  " bytes for " + std::to_string(keys_.size()) + " keys, its limit.",
                              "Archive appattest.jsonl in the data folder and start a new one: the devices attest their keys "
                              "again (App Attest keys are made once per install, and the attestation is in every token).");
    }
    std::FILE* f = open_for_append(fs::path_from_utf8(path_));
    if (!f)
        return make_error("Cannot open the App Attest key file '" + path_ + "' for writing.",
                          "Check the data folder's permissions.");
    const bool written = std::fwrite(text.data(), 1, text.size(), f) == text.size() && flush_to_disk(f);
    std::fclose(f);
    if (!written)
        return make_error("Cannot write the App Attest key file '" + path_ + "' (disk full?).",
                          "Free space in the data folder.");
    offset_ += text.size();
    ++lines_;
    endsWithNewline_ = true;
    remember_tail(text.data(), text.size());
    return {};
}

void AppAttestKeyStore::compact_locked(std::vector<std::string>* warnings) {
    const auto warn = [&](const std::string& text) {
        FA_WARN("validator", "{}", text);
        if (warnings) warnings->push_back(text);
    };
    std::string text;
    for (const auto& [keyId, key] : keys_) {
        Json line = Json::object({{"keyId", keyId}, {"publicKey", base64_of(key.publicKey.ecPoint)}, {"counter", key.counter}});
        text += line.dump(-1, ' ', false, Json::error_handler_t::replace);
        text.push_back('\n');
    }
    const stdfs::path file = fs::path_from_utf8(path_);
    const stdfs::path temp = fs::path_from_utf8(path_ + ".tmp");
    {
        std::FILE* f = open_for_append(temp);
        std::error_code ec;
        if (f) {  // a leftover of a crashed compaction would be appended to: start from nothing
            std::fclose(f);
            stdfs::resize_file(fs::os_path(temp), 0, ec);
            f = open_for_append(temp);
        }
        const bool written = f && std::fwrite(text.data(), 1, text.size(), f) == text.size() && flush_to_disk(f);
        if (f) std::fclose(f);
        if (!written) {
            stdfs::remove(fs::os_path(temp), ec);
            warn("The App Attest key file " + path_ + " could not be compacted (the temporary file cannot be written).");
            return;
        }
    }
    std::error_code ec;
    fs::replace_file(temp, file, ec);
    if (ec) {
        stdfs::remove(fs::os_path(temp), ec);
        warn("The App Attest key file " + path_ + " could not be compacted (" + ec.message() + ").");
        return;
    }
    offset_ = text.size();
    lines_ = keys_.size();
    endsWithNewline_ = true;
    tail_.clear();
    remember_tail(text.data(), text.size());
}

std::size_t AppAttestKeyStore::size() const {
    std::lock_guard<std::mutex> lock(mutex_);
    return keys_.size();
}

Result<std::unique_ptr<AppAttestKeyStore::Session>> AppAttestKeyStore::begin() {
    std::unique_ptr<Session> session(new Session(*this));
    if (!session->fileLock_->held()) return lock_error(*session->fileLock_);
    if (auto r = catch_up_locked(nullptr); !r.ok()) return r.error();
    return session;
}

AppAttestKeyStore::Session::Session(AppAttestKeyStore& store) : store_(store), mutex_(store.mutex_) {
    // The store's mutex first, then the file lock: the requests of this process queue on the mutex, so only one at a time waits
    // for another process.
    fileLock_ = std::make_unique<ShareLock>(share_env(), fs::path_from_utf8(store.dir_), -1, kStoreLock);
}

AppAttestKeyStore::Session::~Session() = default;

const StoredAppKey* AppAttestKeyStore::Session::find(const std::string& keyId) const {
    const auto it = store_.keys_.find(keyId);
    return it == store_.keys_.end() ? nullptr : &it->second;
}

Result<void> AppAttestKeyStore::Session::add(const std::string& keyId, const StoredAppKey& key, std::int64_t nowMs) {
    if (store_.keys_.size() >= store_.limits_.maxKeys && !store_.keys_.count(keyId))
        return make_error("The validator already knows " + std::to_string(store_.keys_.size()) +
                              " App Attest keys, the most it keeps.",
                          "Archive appattest.jsonl in the data folder and start a new one: the devices attest their keys "
                          "again with their next token.");
    Json line = Json::object({{"keyId", keyId},
                              {"publicKey", base64_of(key.publicKey.ecPoint)},
                              {"counter", key.counter},
                              {"at", nowMs}});
    if (auto r = store_.append_locked(line); !r.ok()) return r;
    store_.keys_[keyId] = key;
    return {};
}

Result<void> AppAttestKeyStore::Session::set_counter(const std::string& keyId, std::uint32_t counter, std::int64_t nowMs) {
    const auto it = store_.keys_.find(keyId);
    if (it == store_.keys_.end())
        return make_error("The App Attest key " + keyId + " is not in the key file.", "Ask again with the key's attestation.");
    Json line = Json::object({{"keyId", keyId}, {"counter", counter}, {"at", nowMs}});
    if (auto r = store_.append_locked(line); !r.ok()) return r;
    it->second.counter = counter;
    return {};
}

}  // namespace fa
