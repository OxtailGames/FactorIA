// The server-kept currency (fa/tooling/validator_wallet.h): the journal of balances and the routes
// POST /v1/wallet/balance and POST /v1/wallet/spend.
#include "fa/tooling/validator_wallet.h"

#include <algorithm>
#include <cctype>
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
#include "fa/core/strings.h"
#include "fa/tooling/feedback_share.h"
#include "fa/tooling/validator_checker.h"
#include "fa/tooling/validator_routes.h"
#include "fa/tooling/validator_steam.h"

namespace fa {

namespace stdfs = std::filesystem;

namespace {

constexpr const char* kWalletFile = "wallet.jsonl";
constexpr const char* kWalletLock = "wallet.lock";
constexpr std::uint32_t kKeepAliveBlocks = 64;  // 64 blocks of 16 KiB = 1 MiB read between two refreshes

std::string key_of(const std::string& player, const std::string& what) { return player + "\n" + what; }

std::FILE* open_append(const stdfs::path& p) {
#ifdef _WIN32
    return ::_wfopen(fs::os_path(p).c_str(), L"ab");
#else
    // Readable by its owner only: the file holds player ids.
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

std::string text_of(const Json& j, const char* key) {
    const auto it = j.find(key);
    return it != j.end() && it->is_string() ? it->get<std::string>() : std::string();
}

// The balances above zero (a currency spent down to nothing is not "held": the balance and the spend answer the same).
Json balances_json(const WalletBalances& b) {
    Json j = Json::object();
    for (const auto& [currency, amount] : b)
        if (amount > 0) j[currency] = amount;
    return j;
}

// What the answer says when the journal's text may not be written: a failed fsync leaves the line in the file (and in
// the next catch-up), so asking again with the same key or ref finds it.
const char* const kWrittenMaybe = "The line may or may not have reached the disk: ask again with the same key (a "
                                  "spend) or the same purchase (a credit), "
                                  "which finds it if it did and writes it if not.";

}  // namespace

ValidatorWallet::~ValidatorWallet() = default;

Result<std::unique_ptr<ValidatorWallet>> ValidatorWallet::open(const std::string& dataDir,
                                                               const ValidatorWalletSettings& settings,
                                                               std::vector<std::string>* warnings) {
    if (dataDir.empty())
        return make_error("The validator has no data folder.", "Pass dataDir (the folder where the wallet is kept).");
    std::unique_ptr<ValidatorWallet> w(new ValidatorWallet());
    w->settings_ = settings;
    const stdfs::path dir = fs::path_from_utf8(dataDir);
    std::error_code ec;
    stdfs::create_directories(fs::os_path(dir), ec);
    if (ec || !stdfs::is_directory(fs::os_path(dir)))
        return make_error("Cannot use '" + dataDir + "' as the validator's data folder: " +
                              (ec ? ec.message() : std::string("it is not a folder")) + ".",
                          "Pick a folder the server may write to (dataDir).");
    w->dir_ = dataDir;
    w->path_ = fs::path_to_utf8(dir / kWalletFile);
    {
        std::FILE* f = open_append(dir / kWalletFile);
        if (!f)
            return make_error("Cannot open the wallet journal '" + w->path_ + "' for writing.",
                              "Check that the server may write in " + dataDir + ".");
        std::fclose(f);
    }
#ifndef _WIN32
    {
        // The file is created readable by its owner only, but one that already exists keeps the mode it has (it holds
        // player ids): close it to the others and say so, like the grants journal.
        std::error_code permissionError;
        const auto status = stdfs::status(fs::os_path(dir / kWalletFile), permissionError);
        const auto others = stdfs::perms::group_all | stdfs::perms::others_all;
        if (!permissionError && (status.permissions() & others) != stdfs::perms::none) {
            stdfs::permissions(fs::os_path(dir / kWalletFile), others, stdfs::perm_options::remove, permissionError);
            const std::string text = permissionError ? "The wallet journal " + w->path_ +
                                                           " can be read by other users and its permissions could "
                                                           "not be changed (" +
                                                           permissionError.message() +
                                                           "): it holds player ids; run chmod 600 on it."
                                                     : "The wallet journal " + w->path_ +
                                                           " could be read by other users: its permissions are now "
                                                           "owner-only (it holds player ids).";
            FA_WARN("validator", "{}", text);
            if (warnings) warnings->push_back(text);
        }
    }
#endif
    // Read under the file lock like every later catch-up: another validator process may be appending right now.
    ShareLock fileLock(share_env(), dir, -1, kWalletLock);
    if (!fileLock.held())
        return make_error("Cannot take the wallet's lock: " + (fileLock.error().empty()
                                                                   ? std::string("the lock file could not be created")
                                                                   : fileLock.error()),
                          "Another validator process may hold it; try again in a few seconds.");
    std::lock_guard<std::mutex> lock(w->mutex_);
    if (auto r = w->catch_up_locked(warnings); !r.ok()) return r.error();
    return w;
}

const WalletBalances& ValidatorWallet::balances_of_locked(const std::string& player) const {
    static const WalletBalances none;
    const auto it = players_.find(player);
    return it == players_.end() ? none : it->second;
}

bool ValidatorWallet::apply_line(const Json& line) {
    if (!line.is_object()) return false;
    const std::string op = text_of(line, "op");
    const std::string player = text_of(line, "player");
    if (player.empty()) return false;
    if (op == "credit") {
        const std::string ref = text_of(line, "ref");
        const auto amounts = line.find("amounts");
        if (ref.empty() || amounts == line.end() || !amounts->is_object() || amounts->empty()) return false;
        Credit c;
        c.player = player;
        c.ref = ref;
        for (auto it = amounts->begin(); it != amounts->end(); ++it) {
            if (!valid_currency_name(it.key()) || !it.value().is_number_integer() || it.value().get<long long>() < 1 ||
                it.value().get<long long>() > kWalletMaxBalanceLimit)
                return false;
            c.amounts[it.key()] = it.value().get<long long>();
        }
        c.store = text_of(line, "store");
        c.transactionId = text_of(line, "transactionId");
        c.productId = text_of(line, "productId");
        if (const auto at = line.find("at"); at != line.end() && at->is_number_integer()) c.atMs = at->get<long long>();
        const std::string key = key_of(player, ref);
        if (credits_.count(key)) return true;  // a ref credits once, whatever the file says
        WalletBalances& b = players_[player];
        for (const auto& [currency, amount] : c.amounts) b[currency] += amount;
        credits_.emplace(key, std::move(c));
        ++entries_;
        return true;
    }
    if (op == "spend") {
        const std::string key = text_of(line, "key"), currency = text_of(line, "currency");
        const auto amount = line.find("amount");
        if (key.empty() || !valid_currency_name(currency) || amount == line.end() || !amount->is_number_integer() ||
            amount->get<long long>() < 1 || amount->get<long long>() > kWalletMaxAmount)
            return false;
        const std::string k = key_of(player, key);
        if (spends_.count(k)) return true;
        long long& balance = players_[player][currency];
        balance = std::max(0LL, balance - amount->get<long long>());  // a hand-edited file cannot make it negative
        spends_[k] = {currency, amount->get<long long>(), balance};
        ++entries_;
        return true;
    }
    return false;
}

Result<void> ValidatorWallet::catch_up_locked(std::vector<std::string>* warnings) {
    std::ifstream in(fs::os_path(fs::path_from_utf8(path_)), std::ios::binary);
    if (!in) return make_error("Cannot read the wallet journal '" + path_ + "'.", "Check the file's permissions.");
    in.seekg(0, std::ios::end);
    const std::uint64_t size = static_cast<std::uint64_t>(in.tellg());
    if (size < offset_) {  // somebody replaced the file with a shorter one: read it from the start again
        players_.clear();
        credits_.clear();
        spends_.clear();
        entries_ = 0;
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
        if (!oversize && apply_line(parse_json_lenient(line))) return;
        warn("wallet journal " + path_ + ", line " + std::to_string(lineNumber_) +
             " is not a valid credit or spend (a write cut short by a crash, or edited by hand): skipped.");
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
    if (consumed > 0) endsWithNewline_ = line.empty() && !oversize;
    if (consumed > 0 && !endsWithNewline_) take_line(line, oversize);
    offset_ += consumed;
    return {};
}

Result<void> ValidatorWallet::append_locked(const Json& line) {
    if (entries_ >= kMaxEntries)
        return make_error("The wallet journal holds " + std::to_string(entries_) + " entries, its limit.",
                          "Archive wallet.jsonl in the data folder only with the server stopped, after copying the "
                          "balances you keep (docs/platform/PLATFORM_VALIDATOR.md).");
    std::string text = line.dump(-1, ' ', false, Json::error_handler_t::replace);
    text.push_back('\n');
    if (text.size() > kMaxLineBytes)
        return make_error("The wallet entry is " + std::to_string(text.size()) +
                              " bytes, over the journal's line limit.",
                          "The player id or the idempotency key is too long.");
    std::FILE* f = open_append(fs::path_from_utf8(path_));
    if (!f)
        return make_error("Cannot open the wallet journal '" + path_ + "' for writing.",
                          "Check the data folder's permissions.");
    const std::string all = (endsWithNewline_ ? std::string() : std::string("\n")) + text;
    const bool written = std::fwrite(all.data(), 1, all.size(), f) == all.size() && flush_to_disk(f);
    std::fclose(f);
    if (!written) {
        // A failed write may have left a complete line in the file (a failed flush after it): the next catch-up reads
        // it, so the state in memory is not changed here, and a request asked again is answered from the line when it
        // is there.
        return make_error("Cannot write the wallet journal '" + path_ + "' (disk full?).",
                          std::string("Free space in the data folder. ") + kWrittenMaybe);
    }
    offset_ += all.size();
    ++lineNumber_;
    endsWithNewline_ = true;
    return {};
}

Result<ValidatorWallet::CreditResult> ValidatorWallet::credit(const Credit& credit) {
    std::lock_guard<std::mutex> lock(mutex_);
    const std::string key = key_of(credit.player, credit.ref);
    const auto existing = [&]() -> std::optional<CreditResult> {
        const auto it = credits_.find(key);
        if (it == credits_.end()) return std::nullopt;
        CreditResult r;
        r.duplicate = true;
        r.credited = it->second;
        r.balances = balances_of_locked(credit.player);
        return r;
    };
    if (auto r = existing()) return *r;
    ShareLock fileLock(share_env(), fs::path_from_utf8(dir_), -1, kWalletLock);
    if (!fileLock.held())
        return make_error("Cannot take the wallet's lock: " + (fileLock.error().empty()
                                                                   ? std::string("the lock file could not be created")
                                                                   : fileLock.error()),
                          "Another validator process may hold it; try again in a few seconds.");
    if (auto r = catch_up_locked(nullptr); !r.ok()) return r.error();
    if (auto r = existing()) return *r;
    const WalletBalances& current = balances_of_locked(credit.player);
    for (const auto& [currency, amount] : credit.amounts) {
        const auto have = current.find(currency);
        const long long now = have == current.end() ? 0 : have->second;
        if (amount > settings_.maxBalance || now > settings_.maxBalance - amount) {
            CreditResult r;
            r.full = true;
            r.fullCurrency = currency;
            r.balances = current;
            return r;
        }
    }
    Json line = Json::object();
    line["op"] = "credit";
    line["player"] = credit.player;
    line["ref"] = credit.ref;
    line["amounts"] = balances_json(credit.amounts);
    if (!credit.store.empty()) line["store"] = credit.store;
    if (!credit.transactionId.empty()) line["transactionId"] = credit.transactionId;
    if (!credit.productId.empty()) line["productId"] = credit.productId;
    line["at"] = credit.atMs;
    if (auto r = append_locked(line); !r.ok()) return r.error();
    apply_line(line);
    CreditResult r;
    r.credited = credits_.at(key);
    r.balances = balances_of_locked(credit.player);
    return r;
}

Result<ValidatorWallet::SpendResult> ValidatorWallet::spend(const std::string& player, const std::string& currency,
                                                            long long amount, const std::string& key,
                                                            const std::string& reason, std::int64_t atMs) {
    std::lock_guard<std::mutex> lock(mutex_);
    const std::string k = key_of(player, key);
    const auto earlier = [&]() -> std::optional<SpendResult> {
        const auto it = spends_.find(k);
        if (it == spends_.end()) return std::nullopt;
        SpendResult r;
        r.outcome = it->second.currency == currency && it->second.amount == amount ? SpendOutcome::Duplicate
                                                                                   : SpendOutcome::KeyConflict;
        r.balances = balances_of_locked(player);
        r.balanceAfter = it->second.balanceAfter;
        r.spentAmount = it->second.amount;
        r.spentCurrency = it->second.currency;
        return r;
    };
    if (auto r = earlier()) return *r;
    ShareLock fileLock(share_env(), fs::path_from_utf8(dir_), -1, kWalletLock);
    if (!fileLock.held())
        return make_error("Cannot take the wallet's lock: " + (fileLock.error().empty()
                                                                   ? std::string("the lock file could not be created")
                                                                   : fileLock.error()),
                          "Another validator process may hold it; try again in a few seconds.");
    if (auto r = catch_up_locked(nullptr); !r.ok()) return r.error();
    if (auto r = earlier()) return *r;
    const WalletBalances& current = balances_of_locked(player);
    const auto have = current.find(currency);
    const long long balance = have == current.end() ? 0 : have->second;
    if (balance < amount) {
        SpendResult r;
        r.outcome = SpendOutcome::Insufficient;
        r.balances = current;
        r.balanceAfter = balance;
        return r;
    }
    Json line = Json::object();
    line["op"] = "spend";
    line["player"] = player;
    line["key"] = key;
    line["currency"] = currency;
    line["amount"] = amount;
    if (!reason.empty()) line["reason"] = reason;
    line["at"] = atMs;
    if (auto r = append_locked(line); !r.ok()) return r.error();
    apply_line(line);
    SpendResult r;
    r.balances = balances_of_locked(player);
    r.balanceAfter = spends_.at(k).balanceAfter;
    r.spentAmount = amount;
    r.spentCurrency = currency;
    return r;
}

Result<WalletBalances> ValidatorWallet::balances(const std::string& player) {
    std::lock_guard<std::mutex> lock(mutex_);
    ShareLock fileLock(share_env(), fs::path_from_utf8(dir_), -1, kWalletLock);
    if (!fileLock.held())
        return make_error("Cannot take the wallet's lock: " + (fileLock.error().empty()
                                                                   ? std::string("the lock file could not be created")
                                                                   : fileLock.error()),
                          "Another validator process may hold it; try again in a few seconds.");
    if (auto r = catch_up_locked(nullptr); !r.ok()) return r.error();
    const auto it = players_.find(player);
    WalletBalances out;
    if (it != players_.end())
        for (const auto& [currency, amount] : it->second)
            if (amount > 0) out[currency] = amount;
    return out;
}

std::size_t ValidatorWallet::entries() const {
    std::lock_guard<std::mutex> lock(mutex_);
    return entries_;
}

// ---------------------------------------------------------------------------------------------- who a balance belongs to

namespace {

bool steam_id64(const std::string& s) {
    return s.size() == 17 && std::all_of(s.begin(), s.end(), [](unsigned char c) { return c >= '0' && c <= '9'; });
}

bool plausible_game_player(const std::string& s) {
    return !s.empty() && s.size() <= 200 &&
           std::none_of(s.begin(), s.end(), [](unsigned char c) { return c < 0x20 || c == 0x7F; });
}

}  // namespace

std::string wallet_player_for_purchase(const ValidatorWalletSettings& settings, const std::string& store,
                                       const std::string& playerId) {
    if (store == "steam") return steam_id64(playerId) ? "steam:" + playerId : std::string();
    if (settings.unverifiedPlayers && plausible_game_player(playerId)) return "game:" + playerId;
    return {};
}

std::optional<PurchaseCredit> purchase_credit_blocker(const ValidatorContext& ctx, const ValidatorProduct* product,
                                                      const std::string& store, PurchaseKind kind,
                                                      const std::string& playerId) {
    if (!product || product->currency.empty() || kind != PurchaseKind::Consumable || !ctx.wallet) return std::nullopt;
    if (!wallet_player_for_purchase(ctx.wallet->settings(), store, playerId).empty()) return std::nullopt;
    PurchaseCredit out;
    out.failed = true;
    out.httpStatus = 403;
    out.retryable = true;
    out.code = "player_not_verified";
    out.message = "The purchase would credit \"" + product->currency.begin()->first +
                  "\" to the player's balance, but the validator cannot tell whose balance this is: " +
                  (store == "steam"                           ? std::string("Steam did not say who the player is.")
                   : ctx.wallet->settings().unverifiedPlayers ? std::string("the request has no usable playerId.")
                                                              : std::string("only a Steam player is known to it."));
    out.hint =
        "Nothing was granted and the store has not been asked to finish the purchase: the game keeps it unfinished and "
        "asks again. " +
        std::string(ctx.wallet->settings().unverifiedPlayers
                        ? "Send the player's id as \"playerId\" (platform.player.id, 1 to 200 characters without "
                          "control characters)."
                        : "Only a Steam player can be credited: set validator.json \"wallet\": "
                          "{\"unverifiedPlayers\": true} to keep a balance for the playerId the game sends (nothing "
                          "proves who sends it), or remove \"currency\" from the product.");
    return out;
}

Result<void> check_wallet_credit_setup(const ValidatorServerSettings& settings, const ValidatorCheckers& checkers) {
    if (settings.wallet.unverifiedPlayers) return {};
    std::vector<std::string> unprovable;  // enabled stores that never say who the player is
    for (const std::string& name : checkers.installed()) {
        const StoreChecker* checker = checkers.find(name);
        if (name != "steam" && checker && checker->enabled()) unprovable.push_back(name);
    }
    if (unprovable.empty()) return {};
    std::vector<std::string> products;  // the consumables that credit a currency
    for (const auto& [id, product] : settings.catalog.products)
        if (!product.currency.empty() && product.type == PurchaseKind::Consumable) products.push_back(id);
    if (products.empty()) return {};
    return make_error(
        "validator.json: the products " + join(products, ", ") + " have a \"currency\" (/products/" + products.front() +
            "/currency) and are sold through " + join(unprovable, ", ") +
            ", which cannot tell the validator whose balance to credit: only a Steam session ticket proves who the "
            "player is. A purchase would be granted and never credited (the player pays and gets nothing).",
        "Either set \"wallet\": {\"unverifiedPlayers\": true}, which keeps a balance for the playerId the game sends "
        "(nothing proves it: anyone who knows an id can read and spend that balance, so use it only when the currency "
        "is worth nothing outside the game), or remove the \"currency\" of those products, or disable the stores that "
        "cannot prove the player (\"enabled\": false). docs/platform/PLATFORM_VALIDATOR.md, \"Currency kept on the "
        "server\".");
}

PurchaseCredit credit_purchase(ValidatorContext& ctx, const ValidatorProduct* product, const GrantRecord& grant) {
    PurchaseCredit out;
    if (!product || product->currency.empty() || grant.kind != PurchaseKind::Consumable) return out;
    out.fields = Json::object();
    if (!ctx.wallet) {  // cannot happen: a product with a currency switches the wallet on
        out.fields["credited"] = false;
        out.fields["reason"] = "the validator has no wallet";
        return out;
    }
    const std::string player = wallet_player_for_purchase(ctx.wallet->settings(), grant.store, grant.playerId);
    if (player.empty()) {
        out.fields["credited"] = false;
        out.fields["reason"] =
            grant.store == "steam"
                ? "Steam did not say who the player is"
                : "the validator cannot tell whose balance this is: " +
                      std::string(
                          ctx.wallet->settings().unverifiedPlayers
                              ? "the request has no playerId"
                              : "only a Steam player is known to it (validator.json \"wallet\": "
                                "{\"unverifiedPlayers\": true} keeps a balance for the playerId the game sends)");
        FA_WARN("validator", "purchase {} of \"{}\" granted but not credited to a wallet: {}", grant.transactionId,
                grant.productId, out.fields["reason"].get<std::string>());
        return out;
    }
    ValidatorWallet::Credit credit;
    credit.player = player;
    credit.ref = "purchase:" + grant.store + ":" + grant.transactionId;
    for (const auto& [currency, amount] : product->currency)
        credit.amounts[currency] = amount * static_cast<long long>(std::max(1, grant.quantity));
    credit.store = grant.store;
    credit.transactionId = grant.transactionId;
    credit.productId = grant.productId;
    credit.atMs = grant.grantedAtMs;
    auto result = ctx.wallet->credit(credit);
    if (!result.ok()) {
        out.failed = true;
        out.code = "wallet_unavailable";
        out.message = "The validator could not credit the purchase to the wallet: " + result.error().message;
        out.hint = "The purchase is granted and recorded; the game keeps it unfinished and asks again, which credits "
                   "it once. " +
                   result.error().hint;
        return out;
    }
    if (result->full) {
        out.failed = true;
        out.httpStatus = 409;
        out.retryable = true;  // the grant is stored and the player paid: the credit is asked again until it fits
        out.code = "wallet_full";
        out.message = "The player's balance of \"" + result->fullCurrency + "\" would pass the limit of " +
                      std::to_string(ctx.wallet->settings().maxBalance) + ".";
        out.hint =
            "The purchase is granted and recorded, and the currency is not credited yet: the game keeps it "
            "unfinished and asks again, which credits it once the balance has room (let the player spend first, or "
            "raise validator.json \"wallet\".\"maxBalance\").";
        return out;
    }
    out.fields["credited"] = true;
    out.fields["player"] = player;
    out.fields["duplicate"] = result->duplicate;
    out.fields["amounts"] = balances_json(result->credited.amounts);
    out.fields["balances"] = balances_json(result->balances);
    return out;
}

// -------------------------------------------------------------------------------------------------------------- routes

namespace {

struct Bad {
    std::string pointer, message;
};

std::string text_field(const Json& body, const char* key, std::size_t maxBytes, bool required) {
    const auto it = body.find(key);
    if (it == body.end() || it->is_null()) {
        if (required) throw Bad{std::string("/") + key, "is missing"};
        return {};
    }
    if (!it->is_string()) throw Bad{std::string("/") + key, "must be a string"};
    const std::string& s = it->get_ref<const std::string&>();
    if (required && s.empty()) throw Bad{std::string("/") + key, "must not be empty"};
    if (s.size() > maxBytes)
        throw Bad{std::string("/") + key,
                  "is " + std::to_string(s.size()) + " bytes; at most " + std::to_string(maxBytes) + " are accepted"};
    return s;
}

constexpr const char* kWalletBodies =
    "POST /v1/wallet/balance takes {v, gameId, nonce, ticket?, identity?, playerId?}; POST /v1/wallet/spend takes "
    "{v, gameId, nonce, currency, amount, key, reason?, ticket?, identity?, playerId?} "
    "(docs/platform/PLATFORM_VALIDATOR.md, \"Currency kept on the server\").";

// Whose balance this request is about. A Steam ticket is asked of Steam (never the body's id); without a ticket only a validator
// that says "unverifiedPlayers" takes the game's own playerId.
struct Player {
    std::string key;
    bool verified = false;
};
std::optional<ValidatorResponse> resolve_player(const ValidatorRequest& req, ValidatorContext& ctx, Player& out) {
    std::string ticket, identity, playerId;
    try {
        ticket = text_field(req.body, "ticket", 16 * 1024, false);
        identity = text_field(req.body, "identity", 512, false);
        playerId = text_field(req.body, "playerId", 256, false);
    } catch (const Bad& b) {
        return ctx.error(req, 400, "bad_request", "The wallet request's " + b.pointer + " " + b.message + ".",
                         kWalletBodies);
    }
    if (!ticket.empty()) {
        const SteamTicketResult who = steam_resolve_ticket(*ctx.checkers, ticket, identity);
        if (!who.ok())
            return ctx.error(req, who.refusal.httpStatus, who.refusal.code, who.refusal.message, who.refusal.hint,
                             who.refusal.retryable);
        out.key = "steam:" + who.steamId;
        out.verified = true;
        return std::nullopt;
    }
    if (ctx.wallet->settings().unverifiedPlayers) {
        if (!plausible_game_player(playerId))
            return ctx.error(req, 400, "bad_request",
                             "The wallet request has no usable playerId (1 to 200 characters, no control characters).",
                             "Send the player's id as \"playerId\", or a Steam session ticket as \"ticket\".");
        out.key = "game:" + playerId;
        out.verified = false;
        return std::nullopt;
    }
    return ctx.error(
        req, 403, "player_not_verified",
        "The validator cannot tell whose balance this is: the request has no store-verified player.",
        "Send the player's Steam session ticket (\"ticket\", from platform.integrity.token). A game without "
        "Steam sets validator.json \"wallet\": {\"unverifiedPlayers\": true}, which keeps a balance for the "
        "playerId the game sends and proves nothing about who sends it.");
}

std::optional<ValidatorResponse> need_wallet(const ValidatorRequest& req, ValidatorContext& ctx) {
    if (ctx.wallet) return std::nullopt;
    return ctx.error(
        req, 403, "wallet_not_configured", "This validator keeps no currency.",
        "Add a \"wallet\" section to the server's validator.json ({\"wallet\": {}}), or a \"currency\" to a "
        "consumable of its \"products\" ({\"currency\": {\"gems\": 100}}).");
}

ValidatorResponse wallet_unavailable(const ValidatorRequest& req, ValidatorContext& ctx, const Error& e) {
    return ctx.error(
        req, 503, "wallet_unavailable", "The validator could not read or write the wallet: " + e.message,
        "Ask again: a spend with the same key and a credit of the same purchase take effect once. " + e.hint, true);
}

ValidatorResponse balance_route(const ValidatorRequest& req, ValidatorContext& ctx) {
    if (auto r = need_wallet(req, ctx)) return *r;
    Player who;
    if (auto r = resolve_player(req, ctx, who)) return *r;
    auto b = ctx.wallet->balances(who.key);
    if (!b.ok()) return wallet_unavailable(req, ctx, b.error());
    Json f = Json::object();
    f["player"] = who.key;
    f["verified"] = who.verified;
    f["balances"] = balances_json(*b);
    return ctx.ok(req, "walletBalance", std::move(f));
}

bool valid_spend_key(const std::string& key) {
    return !key.empty() && key.size() <= 128 && std::all_of(key.begin(), key.end(), [](unsigned char c) {
        return std::isalnum(c) || c == '.' || c == '_' || c == ':' || c == '-';
    });
}

ValidatorResponse spend_route(const ValidatorRequest& req, ValidatorContext& ctx) {
    if (auto r = need_wallet(req, ctx)) return *r;
    std::string currency, key, reason;
    long long amount = 0;
    try {
        currency = text_field(req.body, "currency", 64, true);
        key = text_field(req.body, "key", 128, true);
        reason = text_field(req.body, "reason", 128, false);
        const auto a = req.body.find("amount");
        if (a == req.body.end() || !a->is_number_integer()) throw Bad{"/amount", "must be a whole number"};
        amount = a->get<long long>();
    } catch (const Bad& b) {
        return ctx.error(req, 400, "bad_request", "The wallet request's " + b.pointer + " " + b.message + ".",
                         kWalletBodies);
    }
    if (!valid_currency_name(currency))
        return ctx.error(
            req, 400, "bad_request", "The wallet request's /currency \"" + currency + "\" is not a currency name.",
            "Use 1 to 32 letters, digits, '_' or '-': the name of the product's \"currency\" in validator.json.");
    if (amount < 1 || amount > kWalletMaxAmount)
        return ctx.error(req, 400, "bad_request",
                         "The wallet request's /amount " + std::to_string(amount) + " is out of range.",
                         "A spend takes a whole number from 1 to " + std::to_string(kWalletMaxAmount) + ".");
    if (!valid_spend_key(key))
        return ctx.error(
            req, 400, "bad_request", "The wallet request's /key is not an idempotency key.",
            "Use 1 to 128 letters, digits, '.', '_', ':' or '-': the same key asked again takes nothing more "
            "(a purchase of the game in the shop: \"shop-<n>\").");
    Player who;
    if (auto r = resolve_player(req, ctx, who)) return *r;
    auto spent = ctx.wallet->spend(who.key, currency, amount, key, reason, ctx.nowMs());
    if (!spent.ok()) return wallet_unavailable(req, ctx, spent.error());
    using Outcome = ValidatorWallet::SpendOutcome;
    if (spent->outcome == Outcome::Insufficient)
        return ctx.error(req, 409, "insufficient_funds",
                         "The player has " + std::to_string(spent->balanceAfter) + " " + currency + ", not " +
                             std::to_string(amount) + ".",
                         "Nothing was taken. Ask for the balance (platform.wallet.balance) and offer to buy more.");
    if (spent->outcome == Outcome::KeyConflict)
        return ctx.error(req, 409, "idempotency_conflict",
                         "The key \"" + key + "\" was used for a spend of " + std::to_string(spent->spentAmount) + " " +
                             spent->spentCurrency + ", not " + std::to_string(amount) + " " + currency + ".",
                         "A key names ONE spend: use a new key for another one, and the same key only to ask the same "
                         "spend again.");
    Json f = Json::object();
    f["player"] = who.key;
    f["verified"] = who.verified;
    f["currency"] = currency;
    f["amount"] = amount;
    f["key"] = key;
    f["duplicate"] = spent->outcome == Outcome::Duplicate;
    f["balance"] = spent->balanceAfter;
    f["balances"] = balances_json(spent->balances);
    return ctx.ok(req, "walletSpend", std::move(f));
}

}  // namespace

void register_wallet_routes(ValidatorRoutes& routes) {
    routes.add({"POST", "/v1/wallet/balance", balance_route,
                "the player's balances kept on the server, signed (a Steam ticket proves the player)"});
    routes.add({"POST", "/v1/wallet/spend", spend_route,
                "takes currency from the player's balance once per idempotency key, signed"});
}

}  // namespace fa
