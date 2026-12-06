#include "fa/tooling/validator_config.h"

#include <algorithm>
#include <cctype>
#include <optional>

#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/tooling/validator_integrity.h"
#include "util.h"

namespace fa {

bool parse_ipv4(const std::string& text, std::uint32_t& out) {
    std::uint32_t value = 0;
    int parts = 0;
    std::size_t at = 0;
    while (at <= text.size()) {
        std::size_t end = text.find('.', at);
        if (end == std::string::npos) end = text.size();
        const std::string part = text.substr(at, end - at);
        if (part.empty() || part.size() > 3 || part.find_first_not_of("0123456789") != std::string::npos) return false;
        const int n = std::stoi(part);
        if (n > 255) return false;
        value = (value << 8) | static_cast<std::uint32_t>(n);
        ++parts;
        if (end == text.size()) break;
        at = end + 1;
    }
    if (parts != 4) return false;
    out = value;
    return true;
}

bool ValidatorServerSettings::is_trusted(const std::string& ipv4) const {
    std::uint32_t ip = 0;
    if (!parse_ipv4(ipv4, ip)) return false;
    for (const Range& r : trustedProxies)
        if ((ip & r.mask) == r.network) return true;
    return false;
}

namespace {

Result<void> read_server_section(const Json& section, const std::string& source, ValidatorServerSettings& out) {
    const std::string pointer = "/server";
    if (!section.is_object())
        return make_error(source + " " + pointer + ": the server section must be an object.",
                          "Write \"server\": {\"trustedProxies\": [\"127.0.0.1\"], \"globalRateLimit\": 6000}.");
    static const std::vector<std::string> keys = {"trustedProxies", "globalRateLimit"};
    for (auto it = section.begin(); it != section.end(); ++it) {
        if (it.key() == "trustedProxies") {
            if (!it.value().is_array())
                return make_error(
                    source + " " + pointer + "/trustedProxies: must be a list of IPv4 addresses or ranges.",
                    "Write [\"127.0.0.1\"] for a terminator on this machine, or [\"10.0.0.0/8\"] for a network.");
            if (it.value().size() > 64)
                return make_error(source + " " + pointer + "/trustedProxies: at most 64 entries.",
                                  "Use ranges (a.b.c.d/n).");
            out.trustedProxies.clear();
            for (std::size_t i = 0; i < it.value().size(); ++i) {
                const Json& e = it.value()[i];
                const std::string where = source + " " + pointer + "/trustedProxies/" + std::to_string(i);
                std::string text = e.is_string() ? e.get<std::string>() : std::string();
                int bits = 32;
                if (const std::size_t slash = text.find('/'); slash != std::string::npos) {
                    const std::string len = text.substr(slash + 1);
                    if (len.empty() || len.size() > 2 || len.find_first_not_of("0123456789") != std::string::npos ||
                        std::stoi(len) > 32)
                        return make_error(where + ": \"" + text + "\" has no valid prefix length.",
                                          "Use a.b.c.d/n with n from 0 to 32.");
                    bits = std::stoi(len);
                    text = text.substr(0, slash);
                }
                std::uint32_t ip = 0;
                if (!e.is_string() || !parse_ipv4(text, ip))
                    return make_error(where + ": " + e.dump() + " is not an IPv4 address or range.",
                                      "Write \"127.0.0.1\" or \"10.0.0.0/8\" (IPv6 peers are never trusted).");
                const std::uint32_t mask = bits == 0 ? 0u : (0xFFFFFFFFu << (32 - bits));
                out.trustedProxies.push_back({ip & mask, mask});
            }
        } else if (it.key() == "globalRateLimit") {
            if (!it.value().is_number_integer() || it.value().get<long long>() < 1 ||
                it.value().get<long long>() > 100000000)
                return make_error(source + " " + pointer +
                                      "/globalRateLimit: must be a whole number from 1 to 100000000, got " +
                                      it.value().dump() + ".",
                                  "It is the most POST requests per window the server answers for all addresses "
                                  "together (default 6000).");
            out.globalRateLimit = static_cast<int>(it.value().get<long long>());
        } else {
            return make_error(source + " " + pointer + "/" + it.key() + ": unknown key of the server section.",
                              did_you_mean(it.key(), keys));
        }
    }
    return {};
}

// A JSON Pointer token (RFC 6901): "~" is written ~0 and "/" is written ~1, so a product id with a slash is one token.
std::string pointer_token(const std::string& key) {
    std::string out;
    for (const char ch : key) {
        if (ch == '~')
            out += "~0";
        else if (ch == '/')
            out += "~1";
        else
            out += ch;
    }
    return out;
}

}  // namespace

bool valid_currency_name(const std::string& name) {
    return !name.empty() && name.size() <= 32 && std::all_of(name.begin(), name.end(), [](unsigned char c) {
        return std::isalnum(c) || c == '_' || c == '-';
    });
}

namespace {

// A client or file value for a message: at most 40 bytes.
std::string shorten(const std::string& text) { return text.size() <= 40 ? text : text.substr(0, 37) + "..."; }

bool all_digits(const std::string& text, std::size_t most) {
    return !text.empty() && text.size() <= most && text.find_first_not_of("0123456789") == std::string::npos;
}

// The "steam" key of a product: the item id as text, or the object with the price.
Result<void> read_steam_entry(const Json& value, const std::string& where, const std::string& gameId,
                              ValidatorProduct& product) {
    const char* example =
        "Write \"steam\": \"1001\" (the item id) or {\"itemId\": \"1001\", \"amount\": 99, \"description\": "
        "\"100 gems\"}.";
    if (value.is_string()) {
        product.storeIds["steam"] = value.get<std::string>();
    } else if (value.is_object()) {
        static const std::vector<std::string> keys = {"itemId", "amount", "currency", "description", "category"};
        ValidatorSteamItem item;
        std::string itemId = gameId;
        for (auto f = value.begin(); f != value.end(); ++f) {
            const std::string at = where + "/" + pointer_token(f.key());
            if (f.key() == "itemId") {
                if (!f.value().is_string() && !f.value().is_number_unsigned())
                    return make_error(at + ": must be the Steam item id, a whole number (as text or a number).",
                                      example);
                itemId = f.value().is_string() ? f.value().get<std::string>()
                                               : std::to_string(f.value().get<unsigned long long>());
            } else if (f.key() == "amount") {
                if (!f.value().is_number_integer() || f.value().get<long long>() < 1 ||
                    f.value().get<long long>() > 1000000000LL)
                    return make_error(at + ": must be a whole number from 1 to 1000000000, got " + f.value().dump() +
                                          ".",
                                      "It is the price in the smallest unit of the currency (cents): 99 is 0.99.");
                item.amount = f.value().get<long long>();
            } else if (f.key() == "currency") {
                const std::string c = f.value().is_string() ? f.value().get<std::string>() : std::string();
                if (c.size() != 3 || !std::all_of(c.begin(), c.end(), [](char ch) { return ch >= 'A' && ch <= 'Z'; }))
                    return make_error(at + ": must be an ISO 4217 code of three capital letters, got " +
                                          f.value().dump() + ".",
                                      "Write \"USD\" or \"EUR\".");
                item.currency = c;
            } else if (f.key() == "description" || f.key() == "category") {
                const std::string t = f.value().is_string() ? f.value().get<std::string>() : std::string();
                if (t.empty() || t.size() > 128)
                    return make_error(at + ": must be a text of 1 to 128 characters.",
                                      f.key() == "description" ? "It is the line the player reads in the Steam overlay."
                                                               : "Leave it out when the item has no category.");
                (f.key() == "description" ? item.description : item.category) = t;
            } else {
                return make_error(at + ": unknown key of a Steam item.", did_you_mean(f.key(), keys));
            }
        }
        if (item.amount > 0 && item.description.empty())
            return make_error(where + "/description: missing.",
                              "Steam shows the description in the overlay: add \"description\": \"100 gems\".");
        if (item.amount == 0 && !item.description.empty())
            return make_error(where + "/amount: missing.",
                              "Add \"amount\" (the price in cents), or write \"steam\": \"" + itemId +
                                  "\" when the item has no price here.");
        product.storeIds["steam"] = itemId;
        if (item.amount > 0) product.steam = std::move(item);
    } else {
        return make_error(where + ": must be a string (the item id) or an object.", example);
    }
    const std::string& id = product.storeIds["steam"];
    if (!all_digits(id, 10) || id.size() > 10 || std::stoull(id) > 4294967295ULL)
        return make_error(
            where + ": the Steam item id \"" + id + "\" is not a whole number of at most 4294967295.",
            "Steam item ids are numbers you choose (the \"itemid\" of InitTxn): write \"steam\": \"1001\".");
    if (product.type == PurchaseKind::Subscription)
        return make_error(
            where + ": Steam microtransactions sell items, not subscriptions.",
            "Set the product's \"type\" to \"consumable\" or \"nonConsumable\", or remove its \"steam\" key.");
    return {};
}

// Two products sold under one id by the same store: the receipt of the cheap one would grant the expensive one.
Result<void> check_distinct_store_ids(const std::string& source, const std::vector<std::string>& stores,
                                      const ValidatorCatalog& catalog) {
    for (const std::string& store : stores) {
        std::map<std::string, std::string> seen;  // the store's id -> the JSON pointer that gave it
        for (const auto& p : catalog.products) {
            const bool explicitId = p.second.storeIds.count(store) != 0;
            const std::string id = p.second.store_id(store, p.first);
            const std::string at = "/products/" + pointer_token(p.first) + (explicitId ? "/" + store : std::string());
            const auto [it, fresh] = seen.emplace(id, at);
            if (!fresh)
                return make_error(source + " " + it->second + " and " + at + ": two products are sold under the " +
                                      store + " id \"" + id + "\".",
                                  "Give each product its own " + store +
                                      " id (a product without the key is sold under its own game id): the validator "
                                      "tells products apart by it.");
        }
    }
    return {};
}

// The "currency" key of a product: {"gems": 100}, what one unit of the purchase credits.
Result<void> read_currency_entry(const Json& value, const std::string& where, ValidatorProduct& product) {
    const char* example = "Write \"currency\": {\"gems\": 100} (a currency name and how much one purchase gives).";
    constexpr std::size_t kMaxCurrencies = 8;
    if (product.type != PurchaseKind::Consumable)
        return make_error(where + ": only a consumable credits currency, this product is a " +
                              purchase_kind_name(product.type) + ".",
                          "Set the product's \"type\" to \"consumable\" (a non-consumable would credit again on every "
                          "restore), or remove \"currency\".");
    if (!value.is_object() || value.empty())
        return make_error(where + ": must be an object with at least one currency.", example);
    if (value.size() > kMaxCurrencies)
        return make_error(where + ": " + std::to_string(value.size()) + " currencies; at most " +
                              std::to_string(kMaxCurrencies) + " are accepted.",
                          "Keep the currencies a product gives to the few the game really has.");
    for (auto f = value.begin(); f != value.end(); ++f) {
        const std::string at = where + "/" + pointer_token(f.key());
        if (!valid_currency_name(f.key()))
            return make_error(
                at + ": \"" + f.key() + "\" is not a currency name.",
                "Use 1 to 32 letters, digits, '_' or '-' (\"gems\", \"gold_coins\"): the game's own name for it.");
        if (!f.value().is_number_integer() || f.value().get<long long>() < 1 ||
            f.value().get<long long>() > kWalletMaxAmount)
            return make_error(
                at + ": must be a whole number from 1 to " + std::to_string(kWalletMaxAmount) + ", got " +
                    shorten(f.value().dump()) + ".",
                "It is how much of this currency ONE unit of the purchase credits (a purchase of quantity 3 "
                "credits three times it).");
        product.currency[f.key()] = f.value().get<long long>();
    }
    return {};
}

// The "wallet" section: the settings of the server-kept balance.
Result<void> read_wallet_section(const Json& section, const std::string& source, ValidatorWalletSettings& out) {
    const std::string pointer = "/wallet";
    if (!section.is_object())
        return make_error(source + " " + pointer + ": the wallet section must be an object.",
                          "Write \"wallet\": {} or {\"unverifiedPlayers\": false, \"maxBalance\": 1000000000}.");
    static const std::vector<std::string> keys = {"unverifiedPlayers", "maxBalance"};
    for (auto it = section.begin(); it != section.end(); ++it) {
        if (it.key() == "unverifiedPlayers") {
            if (!it.value().is_boolean())
                return make_error(
                    source + " " + pointer + "/unverifiedPlayers: must be true or false.",
                    "false (the default) keeps a balance only for players a store vouches for (a Steam "
                    "session ticket); true also accepts the playerId the game sends, which nothing proves.");
            out.unverifiedPlayers = it.value().get<bool>();
        } else if (it.key() == "maxBalance") {
            if (!it.value().is_number_integer() || it.value().get<long long>() < 1 ||
                it.value().get<long long>() > kWalletMaxBalanceLimit)
                return make_error(source + " " + pointer + "/maxBalance: must be a whole number from 1 to " +
                                      std::to_string(kWalletMaxBalanceLimit) + ", got " + shorten(it.value().dump()) +
                                      ".",
                                  "It is the most one currency of one player may hold (default " +
                                      std::to_string(kWalletMaxAmount) + ").");
            out.maxBalance = it.value().get<long long>();
        } else {
            return make_error(source + " " + pointer + "/" + pointer_token(it.key()) +
                                  ": unknown key of the wallet section.",
                              did_you_mean(it.key(), keys));
        }
    }
    return {};
}

Result<void> read_products_section(const Json& section, const std::string& source,
                                   const std::vector<std::string>& stores, ValidatorCatalog& out) {
    const std::string pointer = "/products";
    constexpr std::size_t kMaxProducts = 10000;
    const char* example =
        "Write \"products\": {\"gems_100\": {\"type\": \"consumable\", \"apple\": \"com.example.gems100\"}}.";
    if (!section.is_object())
        return make_error(source + " " + pointer + ": the products section must be an object keyed by product id.",
                          example);
    if (section.size() > kMaxProducts)
        return make_error(source + " " + pointer + ": " + std::to_string(section.size()) + " products; at most " +
                              std::to_string(kMaxProducts) + " are accepted.",
                          "Remove the products this game does not sell.");
    const std::string kinds = "\"consumable\", \"nonConsumable\" or \"subscription\"";
    ValidatorCatalog catalog;
    catalog.present = true;
    for (auto it = section.begin(); it != section.end(); ++it) {
        const std::string where = source + " " + pointer + "/" + pointer_token(it.key());
        if (it.key().empty() || it.key().size() > 256)
            return make_error(source + " " + pointer + ": a product id must have 1 to 256 characters.", example);
        if (!it.value().is_object())
            return make_error(where + ": a product must be an object with \"type\" and optional store ids.", example);
        ValidatorProduct product;
        std::optional<Json> steamSeen;     // read after "type": the entry depends on it
        std::optional<Json> currencySeen;  // the same: only a consumable credits
        bool hasType = false;
        for (auto f = it.value().begin(); f != it.value().end(); ++f) {
            if (f.key() == "type") {
                const auto kind =
                    f.value().is_string() ? purchase_kind_from_name(f.value().get<std::string>()) : std::nullopt;
                if (!kind)
                    return make_error(where + "/type: " + f.value().dump() + " is not a product type.",
                                      "Use " + kinds + ".");
                product.type = *kind;
                hasType = true;
            } else if (f.key() == "steam") {
                steamSeen = f.value();
            } else if (f.key() == "currency") {
                currencySeen = f.value();
            } else if (std::find(stores.begin(), stores.end(), f.key()) != stores.end()) {
                if (!f.value().is_string() || f.value().get<std::string>().empty() ||
                    f.value().get<std::string>().size() > 256)
                    return make_error(where + "/" + f.key() +
                                          ": must be the store's product id, a string of 1 to 256 "
                                          "characters.",
                                      "Leave it out when the store sells the product under the game's id (\"" +
                                          it.key() + "\").");
                product.storeIds[f.key()] = f.value().get<std::string>();
            } else {
                std::vector<std::string> keys = stores;
                keys.push_back("type");
                keys.push_back("currency");
                return make_error(where + "/" + pointer_token(f.key()) + ": unknown key of a product.",
                                  did_you_mean(f.key(), keys) + " Keys: \"type\", \"currency\" and the stores (" +
                                      join(stores, ", ") + ").");
            }
        }
        if (!hasType)
            return make_error(where + "/type: the product has no type.",
                              "Add \"type\": " + kinds + ": the validator checks the store's receipt against it.");
        if (steamSeen)
            if (auto r = read_steam_entry(*steamSeen, where + "/steam", it.key(), product); !r.ok()) return r.error();
        if (currencySeen)
            if (auto r = read_currency_entry(*currencySeen, where + "/currency", product); !r.ok()) return r.error();
        catalog.products[it.key()] = std::move(product);
    }
    if (auto r = check_distinct_store_ids(source, stores, catalog); !r.ok()) return r.error();
    out = std::move(catalog);
    return {};
}

}  // namespace

std::string ValidatorProduct::store_id(const std::string& store, const std::string& gameId) const {
    const auto it = storeIds.find(store);
    return it == storeIds.end() ? gameId : it->second;
}

const ValidatorProduct* ValidatorCatalog::find(const std::string& gameId) const {
    const auto it = products.find(gameId);
    return it == products.end() ? nullptr : &it->second;
}

std::string ValidatorCatalog::ids() const {
    if (products.empty()) return "none";
    std::string out;
    int n = 0;
    for (const auto& p : products) {
        if (n++ == 20) return out + ", ...";
        if (!out.empty()) out += ", ";
        out += p.first;
    }
    return out;
}

Result<void> parse_validator_config(const std::string& text, const std::string& source, ValidatorCheckers& checkers,
                                    ValidatorServerSettings* settings) {
    Json doc = parse_json_lenient(text);
    if (doc.is_discarded() || !doc.is_object()) {
        auto parsed = parse_json(text, source);
        if (!parsed.ok()) return parsed.error();
        return make_error(source + ": the top level of validator.json must be an object whose keys are store names.",
                          "Write {\"fake\": {\"enabled\": true}} for the fake backend, or the section of your store (" +
                              join(checkers.names(), ", ") + ").");
    }
    const std::vector<std::string> names = checkers.names();
    for (auto it = doc.begin(); it != doc.end(); ++it) {
        const std::string pointer = "/" + pointer_token(it.key());
        if (it.key() == "server") {
            ValidatorServerSettings local;
            if (auto r = read_server_section(it.value(), source, settings ? *settings : local); !r.ok())
                return r.error();
            continue;
        }
        if (it.key() ==
            "scores") {  // read by ValidatorScores (validator_scores.h): it needs the game and the file's folder
            if (settings) settings->scores = it.value();
            continue;
        }
        if (it.key() == "products") {
            ValidatorServerSettings local;
            // A store key is any store this validator can check, or "steam", which has its section in a later checker.
            std::vector<std::string> stores = names;
            if (std::find(stores.begin(), stores.end(), "steam") == stores.end()) stores.push_back("steam");
            std::sort(stores.begin(), stores.end());
            if (auto r = read_products_section(it.value(), source, stores, (settings ? *settings : local).catalog);
                !r.ok())
                return r.error();
            continue;
        }
        if (it.key() == "integrity") continue;  // read below: it may default to what the "google" section says
        if (it.key() == "wallet") {
            ValidatorServerSettings local;
            ValidatorServerSettings& target = settings ? *settings : local;
            if (auto r = read_wallet_section(it.value(), source, target.wallet); !r.ok()) return r.error();
            target.wallet.enabled = true;
            continue;
        }
        if (!checkers.known(it.key())) {
            std::vector<std::string> sections = names;
            sections.push_back("wallet");  // the stores and the sections that are not stores
            sections.push_back("products");
            sections.push_back("server");
            sections.push_back("scores");
            sections.push_back("integrity");
            return make_error(source + " " + pointer + ": \"" + it.key() + "\" is not a section this validator knows.",
                              "The sections of validator.json are store names, \"server\", \"products\", "
                              "\"wallet\", \"integrity\" and \"scores\". " +
                                  did_you_mean(it.key(), sections));
        }
        std::unique_ptr<StoreChecker> checker = checkers.create(it.key());
        if (auto r = checker->configure(it.value(), pointer); !r.ok())
            return make_error(source + " " + r.error().message, r.error().hint);
        checkers.install(std::move(checker));
    }
    if (const auto it = doc.find("integrity"); it != doc.end()) {
        const auto google = doc.find("google");
        const auto apple = doc.find("apple");
        if (auto r = read_integrity_section(*it, source, checkers, google == doc.end() ? Json() : *google,
                                            apple == doc.end() ? Json() : *apple);
            !r.ok())
            return r.error();
    }
    if (settings)
        for (const auto& p : settings->catalog.products)
            if (!p.second.currency.empty()) settings->wallet.enabled = true;
    return {};
}

Result<void> load_validator_config(const std::string& path, ValidatorCheckers& checkers,
                                   ValidatorServerSettings* settings) {
    const auto text = tooling_detail::read_file(fs::path_from_utf8(path));
    if (!text)
        return make_error(
            "Cannot read the validator configuration '" + path + "'.",
            "Create it (for example {\"fake\": {\"enabled\": true}}) or fix --config / the config argument.");
    return parse_validator_config(*text, path, checkers, settings);
}

}  // namespace fa
