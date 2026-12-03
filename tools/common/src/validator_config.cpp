#include "fa/tooling/validator_config.h"

#include <algorithm>
#include <optional>

#include "fa/core/fs.h"
#include "fa/core/strings.h"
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
        const std::string where = source + " " + pointer + "/" + it.key();
        if (it.key().empty() || it.key().size() > 256)
            return make_error(source + " " + pointer + ": a product id must have 1 to 256 characters.", example);
        if (!it.value().is_object())
            return make_error(where + ": a product must be an object with \"type\" and optional store ids.", example);
        ValidatorProduct product;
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
                return make_error(where + "/" + f.key() + ": unknown key of a product.",
                                  did_you_mean(f.key(), keys) + " Keys: \"type\" and the stores (" +
                                      join(stores, ", ") + ").");
            }
        }
        if (!hasType)
            return make_error(where + "/type: the product has no type.",
                              "Add \"type\": " + kinds + ": the validator checks the store's receipt against it.");
        catalog.products[it.key()] = std::move(product);
    }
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
        const std::string pointer = "/" + it.key();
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
        if (!checkers.known(it.key()))
            return make_error(
                source + " " + pointer + ": \"" + it.key() + "\" is not a store this validator knows.",
                "The sections of validator.json are store names, \"server\", \"products\" and \"scores\". " +
                    did_you_mean(it.key(), names));
        std::unique_ptr<StoreChecker> checker = checkers.create(it.key());
        if (auto r = checker->configure(it.value(), pointer); !r.ok())
            return make_error(source + " " + r.error().message, r.error().hint);
        checkers.install(std::move(checker));
    }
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
