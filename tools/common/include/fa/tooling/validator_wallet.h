// Currency kept on the validator (docs/platform/PLATFORM_VALIDATOR.md, "Currency kept on the server"): a balance per (game, player)
// that only the server changes, so the number a player sees is the server's, not a value in a save file.
//
// The server holds one game (its signing key), so a balance is per player. A player is a KEY that says how the validator knows
// them: "steam:<SteamID64>" (a session ticket Steam vouched for: the only identity a store proves today) or "game:<playerId>" (the
// id the game sent, which nothing proves: only when validator.json says "wallet": {"unverifiedPlayers": true}).
//
// <dataDir>/wallet.jsonl, append-only, one JSON object per line, written under the repo's file lock and flushed to disk before the
// server answers, like grants.jsonl (validator_journal.h). Two kinds of line:
//   {"op":"credit","player":"steam:7656...","ref":"purchase:steam:<transactionId>","amounts":{"gems":100},"store":"steam",
//    "transactionId":"...","productId":"gems_100","at":<UTC ms>}
//   {"op":"spend","player":"steam:7656...","key":"<idempotency key>","currency":"gems","amount":30,"reason":"...","at":<UTC ms>}
// A credit is idempotent by its `ref` (a purchase credits once however many times the game asks); a spend by (player, key): the same
// key with the same currency and amount answers the first spend again and takes nothing more, the same key with another amount is
// refused. A balance never goes below zero. A load folds the lines in file order; a line that does not parse (a torn last line) is
// skipped with a warning and the next append starts on a new line.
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
#include "fa/tooling/validator_config.h"
#include "fa/tooling/validator_core.h"
#include "fa/tooling/validator_journal.h"

namespace fa {

class ValidatorRoutes;

using WalletBalances = std::map<std::string, long long>;  // currency -> amount (only the ones above zero ever held)

class ValidatorWallet {
public:
    // Lines kept at most (a safety net: a wallet journal that large is a problem to look at, not to keep growing).
    // Every line is kept in memory (a credit holds its strings: a few hundred bytes), and the whole file is read at
    // start, so a million lines is about half a gigabyte and a few seconds of start-up.
    static constexpr std::size_t kMaxEntries = 1'000'000;
    static constexpr std::size_t kMaxLineBytes = 64 * 1024;

    // Opens <dataDir>/wallet.jsonl (creating it) and loads it. `warnings` gets one sentence per skipped line.
    static Result<std::unique_ptr<ValidatorWallet>>
    open(const std::string& dataDir, const ValidatorWalletSettings& settings, std::vector<std::string>* warnings);
    ~ValidatorWallet();

    struct Credit {
        std::string player;  // the key of the player
        std::string ref;     // what the credit is for: the same ref credits once
        WalletBalances amounts;
        std::string store, transactionId, productId;  // where it came from (for the audit)
        std::int64_t atMs = 0;
    };
    struct CreditResult {
        WalletBalances balances;  // the player's balances after the credit
        bool duplicate = false;  // the ref was credited before: nothing was written (`credited` says what it gave then)
        bool full = false;       // nothing was written: a currency would pass maxBalance
        std::string fullCurrency;
        Credit credited;  // what the journal holds for the ref
    };
    // Adds `credit.amounts` to the player's balances, once per ref. Thread-safe and safe against other processes on the folder. An
    // Error (the lock could not be taken, the disk is full, the journal is full) changes nothing.
    Result<CreditResult> credit(const Credit& credit);

    enum class SpendOutcome { Spent, Duplicate, Insufficient, KeyConflict };
    struct SpendResult {
        SpendOutcome outcome = SpendOutcome::Spent;
        WalletBalances balances;     // after the spend (or as they are now when nothing was taken)
        long long balanceAfter = 0;  // the balance of the currency right after the spend the key names
        long long spentAmount = 0;   // Duplicate / KeyConflict: what the first spend with this key took
        std::string spentCurrency;
    };
    // Takes `amount` of `currency` from the player under the idempotency `key`. Insufficient: the balance is lower than `amount`,
    // nothing was written. Error: as credit().
    Result<SpendResult> spend(const std::string& player, const std::string& currency, long long amount,
                              const std::string& key, const std::string& reason, std::int64_t atMs);

    // The balances of a player now (empty for one the journal never saw). Reads what other processes appended too.
    Result<WalletBalances> balances(const std::string& player);
    std::size_t entries() const;
    const std::string& path() const { return path_; }
    const ValidatorWalletSettings& settings() const { return settings_; }

private:
    ValidatorWallet() = default;
    Result<void>
    catch_up_locked(std::vector<std::string>* warnings);  // the mutex is held; so is the file lock when appending
    bool apply_line(const Json& line);                    // the mutex is held
    Result<void> append_locked(const Json& line);         // the mutex and the file lock are held
    // The player's balances, or an empty set for one the journal has no line of (never inserts).
    const WalletBalances& balances_of_locked(const std::string& player) const;

    struct SpendRecord {
        std::string currency;
        long long amount = 0, balanceAfter = 0;
    };
    std::string path_, dir_;
    ValidatorWalletSettings settings_;
    mutable std::mutex mutex_;
    std::map<std::string, WalletBalances> players_;  // key of the player
    std::map<std::string, Credit> credits_;          // by player + '\n' + ref
    std::map<std::string, SpendRecord> spends_;      // by player + '\n' + key
    std::uint64_t offset_ = 0, lineNumber_ = 0;
    std::size_t entries_ = 0;
    bool endsWithNewline_ = true;
};

// POST /v1/wallet/balance and POST /v1/wallet/spend (validator_wallet.cpp).
void register_wallet_routes(ValidatorRoutes& routes);

// Whose balance a purchase credits, or "" when the validator cannot say (no credit then: the answer says why). `playerId` is the
// grant's player: for Steam the SteamID64 the order proved, for the other stores the id the game sent.
std::string wallet_player_for_purchase(const ValidatorWalletSettings& settings, const std::string& store,
                                       const std::string& playerId);

// What the purchase route does after it granted (or answered again) a consumable whose catalog product has a "currency": credits the
// wallet once per transaction. `fields` is the "wallet" object of the entitlement; `failed` (the lock or the disk) or `full` make
// the route answer the error instead, and nothing is half done: the grant stays and the game asks again.
struct PurchaseCredit {
    bool failed = false;
    int httpStatus = 503;
    std::string code, message, hint;
    bool retryable = true;
    Json fields;  // null: the product credits nothing
};
PurchaseCredit credit_purchase(ValidatorContext& ctx, const ValidatorProduct* product, const GrantRecord& grant);

// Asked BEFORE a purchase is granted: a consumable whose product has a "currency" but whose player the validator cannot name (see
// wallet_player_for_purchase) would be granted and never credited, so the route refuses it with this answer (`failed`, retryable:
// nothing is written, the game asks again with the player's id). Nothing when the purchase credits nothing or has a player.
std::optional<PurchaseCredit> purchase_credit_blocker(const ValidatorContext& ctx, const ValidatorProduct* product,
                                                      const std::string& store, PurchaseKind kind,
                                                      const std::string& playerId);

// At start: a validator whose enabled stores (other than Steam) cannot name the player, with products that credit a currency and
// without "wallet": {"unverifiedPlayers": true}, would take the players' money and credit nothing. An error that names the
// products, the stores and the three ways out.
Result<void> check_wallet_credit_setup(const ValidatorServerSettings& settings, const ValidatorCheckers& checkers);

}  // namespace fa
