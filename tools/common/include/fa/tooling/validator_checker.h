// Store checkers: one class per store (`fake` here; Apple, Google and Steam in their own files). A checker knows its
// store's name, reads its own section of validator.json, and decides whether a receipt is a real purchase.
//
// Adding a store = one file with a StoreChecker subclass and a `register_x_checker(ValidatorCheckers&)` function, and
// one line in validator_builtin.cpp. Nothing in the server or the purchase route names a store.
//
// check() may take a while (a call to the store's server): it runs on one of the server's worker threads, never on the
// accept thread, and several checks run at the same time, so a checker keeps no unsynchronised state.
#pragma once

#include <cstdint>
#include <functional>
#include <map>
#include <memory>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"

namespace fa {

enum class PurchaseKind { Consumable, NonConsumable, Subscription };
const char* purchase_kind_name(PurchaseKind kind);  // "consumable", "nonConsumable", "subscription"
std::optional<PurchaseKind> purchase_kind_from_name(const std::string& name);

// What the store says was bought.
struct CheckedPurchase {
    std::string store;          // the checker's name
    std::string productId;      // the STORE's product id (what the receipt names)
    std::string transactionId;  // the store's transaction (the journal's key together with the store)
    PurchaseKind kind = PurchaseKind::Consumable;
    int quantity = 1;
    std::optional<std::int64_t> expiresAtMs;  // subscriptions: when the period ends (UTC ms)
    std::string environment;                  // "production", "sandbox", "test"...: what the store said it was
    // Who bought it, when the STORE says so (Steam: the SteamID64 of the order); empty: the checker does not know and
    // the grant keeps the request's optional playerId. A value here wins over the request's.
    std::string playerId;
};

struct ValidatorProduct;  // validator_config.h

// What the game sent about one purchase, all of it from the request (the checker believes none of it except through the
// store).
struct CheckContext {
    std::string gameId;
    std::string productId;       // the catalog id
    std::string storeProductId;  // the id the store sells it under
    std::string productType;     // the catalog's type ("consumable", "nonConsumable", "subscription"), a hint
    std::string transactionId;
    std::string receipt;
    std::string playerId;  // optional, the game's own
    std::string
        integrityToken;  // optional (platform.integrity.token); stored, not judged (Steam: a session ticket, checked)
    std::string integrityChallenge;  // what the game asked the token for (Steam: the identity of the session ticket)
    const ValidatorProduct* product =
        nullptr;  // the catalog's entry for `productId`; null without a catalog (fake only)
    std::int64_t nowMs = 0;
};

// A teaching refusal: the code is a stable lower_snake name the game can switch on.
struct CheckRefusal {
    std::string code, message, hint;
    bool retryable = false;  // the store did not answer: the game keeps the purchase unfinished and asks again later
    int httpStatus = 403;
};

// Either the purchase or the refusal.
struct CheckOutcome {
    std::optional<CheckedPurchase> purchase;
    CheckRefusal refusal;
    bool ok() const { return purchase.has_value(); }
    static CheckOutcome granted(CheckedPurchase p);
    static CheckOutcome refused(std::string code, std::string message, std::string hint, bool retryable = false,
                                int httpStatus = 403);
};

// Reads one environment variable of the validator's process ("" when it is unset): where a checker finds a secret that
// must not be written in validator.json (a service account, a private key). It is the server's `ValidatorOptions::env`.
using StoreEnvLookup = std::function<std::string(const std::string& name)>;

class StoreChecker {
public:
    virtual ~StoreChecker() = default;
    // Called by ValidatorCheckers::create, before configure(): the environment the checker reads its secrets from. A
    // checker that has no secret ignores it.
    virtual void set_environment(StoreEnvLookup env) { (void)env; }
    // The name of the store and of the validator.json section: "fake", "apple", "google", "steam".
    virtual std::string store() const = 0;
    // Reads the checker's section. `pointer` is its JSON pointer in validator.json ("/fake") for the error messages.
    // Every error says the pointer, what is wrong and how to fix it (unknown keys get fa::did_you_mean). Called once,
    // before the server starts; an Error stops the server.
    virtual Result<void> configure(const Json& section, const std::string& pointer) = 0;
    // False when the section says the store is off: the server then answers a request for it with a refusal that says
    // how to turn it on, and does not call check().
    virtual bool enabled() const = 0;
    // One line on what this store is for the log and /v1/health ("fake receipts of the fake backend: for tests only").
    virtual std::string describe() const = 0;
    // Decides whether `context.receipt` is a real purchase. CONTRACT: the transaction id in the outcome is the one the
    // game sent (`context.transactionId`), or the store's own spelling of it only when the store proves it is the same
    // transaction; the journal is keyed by the outcome's id, the duplicate check by the sent one, and the route refuses
    // an outcome whose id differs from the record of a transaction it already granted.
    virtual CheckOutcome check(const CheckContext& context) const = 0;
};

using StoreCheckerFactory = std::function<std::unique_ptr<StoreChecker>()>;

class
    ValidatorJudges;  // validator_integrity.h: the judges of integrity tokens and ownership proofs, kept next to the checkers

// The checkers that exist (by name), so validator.json can be read against them. A checker is created and configured
// when its section is in the file.
class ValidatorCheckers {
public:
    ValidatorCheckers();
    ~ValidatorCheckers();
    ValidatorCheckers(const ValidatorCheckers&) = delete;
    ValidatorCheckers& operator=(const ValidatorCheckers&) = delete;

    void add_factory(const std::string& store, StoreCheckerFactory factory);
    std::vector<std::string> names() const;  // the stores that can be configured, sorted
    bool known(const std::string& store) const;
    // A new checker of this store (null: unknown), with the environment set by set_environment() already given to it.
    std::unique_ptr<StoreChecker> create(const std::string& store) const;
    void set_environment(StoreEnvLookup env) { env_ = std::move(env); }
    const StoreEnvLookup& environment() const { return env_; }

    // The integrity judges (validator_integrity.h): registered and configured like the checkers, from the "integrity" section.
    ValidatorJudges& judges() { return *judges_; }
    const ValidatorJudges& judges() const { return *judges_; }

    // The configured checkers (set by load_validator_config).
    void install(std::unique_ptr<StoreChecker> checker);
    const StoreChecker* find(const std::string& store) const;  // null: no section for it in validator.json
    std::vector<std::string> installed() const;                // the stores with a section, sorted

private:
    std::map<std::string, StoreCheckerFactory> factories_;
    StoreEnvLookup env_;
    std::map<std::string, std::unique_ptr<StoreChecker>> installed_;
    std::unique_ptr<ValidatorJudges> judges_;
};

// The `fake` checker (validator_fake.cpp), the `apple`, `google` and `steam` checkers (their own files) and the one
// place that registers every checker (validator_builtin.cpp).
void register_fake_checker(ValidatorCheckers& checkers);
void register_google_checker(ValidatorCheckers& checkers);  // validator_google.cpp
void register_apple_checker(ValidatorCheckers& checkers);   // validator_apple.cpp
void register_steam_checker(ValidatorCheckers& checkers);   // validator_steam.cpp
void register_builtin_validator_parts(ValidatorCheckers& checkers, class ValidatorRoutes& routes);

}  // namespace fa
