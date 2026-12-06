// validator.json: the server's own configuration, on the server (never in the game project, never shipped: it holds the
// secrets of the stores). Its top-level keys are the checkers' names; each value is that checker's section:
//
//   { "fake": { "enabled": true } }
//   { "google": { "packageName": "com.example.game", "licenseKey": "<base64 SPKI>",
//                 "developerApi": { "serviceAccountEnv": "VAR" } } }
//   { "server": { "trustedProxies": ["127.0.0.1", "10.0.0.0/8"], "globalRateLimit": 6000 } }
//
// "server" is the one section that is not a store: the settings of the HTTP side. `trustedProxies` lists the peers
// (IPv4 addresses or a.b.c.d/n ranges) whose X-Forwarded-For / X-Real-IP the rate limit believes (default: 127.0.0.0/8,
// so a terminator on the same machine works); `globalRateLimit` is the ceiling of POST requests per window for every
// address together.
//
// "products" is the second section that is not a store: the catalog the purchase route believes instead of the client:
//
//   { "products": { "gems_100": { "type": "consumable", "apple": "com.example.gems100", "google": "gems_100_gp" },
//                   "vip":      { "type": "subscription" } } }
//
// The key is the game's product id; "type" is "consumable", "nonConsumable" or "subscription" (required); each store
// key ("apple", "google", "steam", ...) is the id that store sells it under and defaults to the game's id. The route
// takes the product, its type and its store id from here, never from the request. Two products may not share a store id
// for one store (the default, the game's id, counts), or a cheap item's receipt would grant an expensive product.
//
// "steam" is a string (the item id, a whole number) or an object that also holds what Steam's InitTxn needs:
//
//   "steam": { "itemId": "1001", "amount": 99, "currency": "USD", "description": "100 gems", "category": "gems" }
//
// `itemId` defaults to the game's id (which must then be a whole number); `amount` is the price in the smallest unit of
// the currency (cents), `description` the line the player sees in the overlay (both needed to START an order with
// POST /v1/steam/init); `currency` (ISO 4217) defaults to the steam section's `currency`; `category` is optional.
//
// "currency" (consumables only) is what a validated purchase credits to the player's server-kept balance
// (docs/platform/PLATFORM_VALIDATOR.md, "Currency kept on the server"): "currency": {"gems": 100}. The "wallet"
// section holds the settings of that balance: {"wallet": {"unverifiedPlayers": false, "maxBalance": 1000000000}}.
//
// "integrity" is the third section that is not a store: the judges of the stores' proofs that the app is the real one on a real
// device and that the player has it (docs/platform/PLATFORM_VALIDATOR.md, "Ownership proofs"; validator_integrity.h):
//
//   { "integrity": { "require": false, "maxAgeSeconds": 300,
//                    "playIntegrity": { "deviceVerdicts": ["MEETS_DEVICE_INTEGRITY"], "requireRecognizedApp": true },
//                    "appAttest": { "appId": "ABCDE12345.com.example.game", "environment": "production" },
//                    "appTransaction": {}, "steamTicket": {"dlcAppIds": ["1234560"]} } }
//
// `require` (default false) refuses a purchase of a store that has a judge when its integrity token is missing or judged bad;
// `maxAgeSeconds` is how old a token may be (default 300); each other key configures the judge of that proof kind (its
// packageName and serviceAccountEnv default to the "google" section's; appAttest and appTransaction judge against the
// "apple" section's bundleId and allowSandbox; steamTicket asks the "steam" section's checker). Without the section no proof is judged.
//
// An unknown section is an error with "did you mean". A missing file is not an error for `fake`-less tests, but the
// server says that no store is configured, and every purchase request is then a signed refusal that names the sections
// that exist.
#pragma once

#include <cstdint>
#include <map>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/tooling/validator_checker.h"

namespace fa {

// What Steam's InitTxn needs for one product: the object form of a product's "steam" key.
struct ValidatorSteamItem {
    long long amount =
        0;  // price in the smallest unit of the currency; 0: the entry has no price (cannot start an order)
    std::string currency;  // "": the steam section's default
    std::string description;
    std::string category;
};

// One entry of the "products" section.
struct ValidatorProduct {
    PurchaseKind type = PurchaseKind::Consumable;
    // store name -> the store's id; a store that is absent uses the game's id
    std::map<std::string, std::string> storeIds;
    std::optional<ValidatorSteamItem> steam;  // the object form of "steam"; its itemId is in storeIds["steam"]
    // What one unit of the purchase credits: currency name -> amount (1..kWalletMaxAmount each; consumables only).
    // Empty: none.
    std::map<std::string, long long> currency;
    // The id `store` sells this product under.
    std::string store_id(const std::string& store, const std::string& gameId) const;
};

// The "products" section of validator.json: what the validator sells. `present` is false when the file has no such
// section.
struct ValidatorCatalog {
    bool present = false;
    std::map<std::string, ValidatorProduct> products;  // by the game's product id
    const ValidatorProduct* find(const std::string& gameId) const;
    std::string ids() const;  // "a, b, c" (at most 20, then "..."; "none" when empty), for the server log
};

// Limits of the server-kept currency (validator_wallet.h).
inline constexpr long long kWalletMaxAmount = 1000000000LL;           // one credit or spend of one currency
inline constexpr long long kWalletMaxBalanceLimit = 1000000000000LL;  // the highest "maxBalance" the file may set

// The "wallet" section of validator.json.
struct ValidatorWalletSettings {
    // False: a balance belongs only to a player the STORE vouches for (a Steam session ticket); true: also to the
    // `playerId` the game sends, which nothing proves (a Steam-less game: anyone who knows an id can read and spend
    // that balance).
    bool unverifiedPlayers = false;
    long long maxBalance = kWalletMaxAmount;  // the most one currency of one player may hold
    // The section is in the file or a product has a "currency": the wallet routes work and wallet.jsonl is kept.
    bool enabled = false;
};

// A currency's name: 1 to 32 letters, digits, '_' or '-'.
bool valid_currency_name(const std::string& name);

// The "server" section of validator.json.
struct ValidatorServerSettings {
    // Trusted peers as IPv4 ranges: {network, mask}, host byte order. Loopback unless validator.json says otherwise.
    struct Range {
        std::uint32_t network = 0, mask = 0;
    };
    std::vector<Range> trustedProxies = {{0x7F000000u, 0xFF000000u}};
    int globalRateLimit = -1;  // -1: not set in the file (the options' value applies)
    // The "scores" section as written (validator_scores.h reads it when the app starts: it needs the game id and the
    // folder of the file); null when the file has none.
    Json scores;
    ValidatorCatalog catalog;  // the "products" section
    ValidatorWalletSettings wallet;

    bool is_trusted(const std::string& ipv4) const;
};
// "a.b.c.d" as a number; false when it is not an IPv4 address.
bool parse_ipv4(const std::string& text, std::uint32_t& out);

// Reads `text` (the content of a validator.json; `source` names it in errors) and installs a configured checker in
// `checkers` for each section. The error says the file, the JSON pointer, what is wrong and how to fix it. `settings`
// (optional) receives the "server" and "products" sections; without it they are read and checked but dropped.
Result<void> parse_validator_config(const std::string& text, const std::string& source, ValidatorCheckers& checkers,
                                    ValidatorServerSettings* settings = nullptr);
// The same from a file (UTF-8 path). A file that does not exist is an error naming the path.
Result<void> load_validator_config(const std::string& path, ValidatorCheckers& checkers,
                                   ValidatorServerSettings* settings = nullptr);

}  // namespace fa
