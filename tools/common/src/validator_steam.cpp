// The Steam store checker of the purchase validator and its start-an-order route (docs/platform/PLATFORM_VALIDATOR_STORES.md,
// "Steam"). Steam microtransactions are an order the PUBLISHER's server drives:
//
//   1. POST /v1/steam/init (this file): the game sends its session ticket and a product id; the validator asks Steam who
//      the ticket belongs to, looks the item and its price up in validator.json's "products" and calls
//      ISteamMicroTxn/InitTxn with a fresh order id. The game gets the order id.
//   2. The player approves the order in the Steam overlay; the game receives MicroTxnAuthorizationResponse_t (the steam plugin).
//   3. POST /v1/purchase with store "steam" and the order id as transactionId: the checker below asks QueryTxn and, for an
//      approved order, FinalizeTxn (Steam charges the player then), and grants only an order that Steam says succeeded.
//
// The checker believes nothing of the request but the order id: the player, the item, the amount and the sandbox switch come
// from Steam and validator.json. The publisher key is read from the environment variable the section names.
#include <algorithm>
#include <cctype>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/crypto.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/tooling/export_settings.h"
#include "fa/tooling/validator_checker.h"
#include "fa/tooling/validator_config.h"
#include "fa/tooling/validator_routes.h"
#include "fa/tooling/validator_steam.h"
#include "validator_steam_api.h"

namespace fa {

namespace {

constexpr long long kMaxQuantity = 100000;

std::string shorten(const std::string& text, std::size_t most = 80) {
    if (text.size() <= most) return text;
    std::size_t cut = most;
    while (cut > 0 && (static_cast<unsigned char>(text[cut]) & 0xC0) == 0x80) --cut;
    return text.substr(0, cut) + "...";
}

bool valid_env_name(const std::string& name) {
    if (name.empty() || name.size() > 128 || std::isdigit(static_cast<unsigned char>(name[0]))) return false;
    for (const char ch : name)
        if (!std::isalnum(static_cast<unsigned char>(ch)) && ch != '_') return false;
    return true;
}

bool digits(const std::string& text, std::size_t most) {
    return !text.empty() && text.size() <= most && text.find_first_not_of("0123456789") == std::string::npos;
}

CheckOutcome refuse(std::string code, std::string message, std::string hint, int status = 403, bool retryable = false) {
    return CheckOutcome::refused(std::move(code), std::move(message), std::move(hint), retryable, status);
}
CheckOutcome refuse(const CheckRefusal& r) {
    return CheckOutcome::refused(r.code, r.message, r.hint, r.retryable, r.httpStatus);
}

// An integer of an answer of Steam that may be a number or a text of digits.
std::optional<long long> integer_of(const Json& object, const char* key) {
    const auto it = object.find(key);
    if (it == object.end()) return std::nullopt;
    if (it->is_number_integer()) return it->get<long long>();
    if (it->is_string() && digits(it->get<std::string>(), 18)) return std::stoll(it->get<std::string>());
    return std::nullopt;
}
std::string text_of(const Json& object, const char* key) {
    const auto it = object.find(key);
    if (it == object.end()) return {};
    if (it->is_string()) return it->get<std::string>();
    if (it->is_number_integer()) return std::to_string(it->get<long long>());
    return {};
}

class SteamChecker final : public StoreChecker, public SteamService {
public:
    SteamChecker() { api_.hooks = steam_hooks(); }

    std::string store() const override { return "steam"; }
    void set_environment(StoreEnvLookup env) override { env_ = std::move(env); }

    Result<void> configure(const Json& section, const std::string& pointer) override {
        if (!section.is_object())
            return make_error(pointer + ": the section of the Steam checker must be an object.",
                              "Write \"steam\": {\"appId\": \"480\", \"publisherKeyEnv\": \"STEAM_PUBLISHER_KEY\"}.");
        static const std::vector<std::string> keys = {"enabled", "appId",    "publisherKeyEnv",
                                                      "sandbox", "currency", "language"};
        for (auto it = section.begin(); it != section.end(); ++it) {
            if (std::find(keys.begin(), keys.end(), it.key()) != keys.end()) continue;
            return make_error(pointer + "/" + it.key() + ": unknown key of the Steam checker.",
                              did_you_mean(it.key(), keys) +
                                  " The settings are enabled, appId, publisherKeyEnv, "
                                  "sandbox, currency and language "
                                  "(docs/platform/PLATFORM_VALIDATOR_STORES.md, \"Steam\").");
        }
        if (const auto it = section.find("enabled"); it != section.end()) {
            if (!it->is_boolean())
                return make_error(pointer + "/enabled: must be true or false, got " + shorten(it->dump()) + ".",
                                  "Write \"enabled\": false to keep the section but refuse Steam purchases.");
            enabled_ = it->get<bool>();
        }
        if (const auto it = section.find("sandbox"); it != section.end()) {
            if (!it->is_boolean())
                return make_error(
                    pointer + "/sandbox: must be true or false, got " + shorten(it->dump()) + ".",
                    "true uses ISteamMicroTxnSandbox: orders charge nothing (for testing before release).");
            api_.sandbox = it->get<bool>();
        }
        if (const auto it = section.find("appId"); it != section.end()) {
            const std::string id = it->is_string()            ? it->get<std::string>()
                                   : it->is_number_unsigned() ? std::to_string(it->get<unsigned long long>())
                                                              : std::string();
            if (!digits(id, 10) || std::stoull(id) == 0 || std::stoull(id) > 4294967295ULL)
                return make_error(pointer + "/appId: must be the game's Steam app id (a whole number), got " +
                                      shorten(it->dump()) + ".",
                                  "Write the number of the store page URL (store.steampowered.com/app/<id>), as text "
                                  "or as a number.");
            api_.appId = id;
        }
        if (const auto it = section.find("currency"); it != section.end()) {
            const std::string c = it->is_string() ? it->get<std::string>() : std::string();
            if (c.size() != 3 || !std::all_of(c.begin(), c.end(), [](char ch) { return ch >= 'A' && ch <= 'Z'; }))
                return make_error(
                    pointer + "/currency: must be an ISO 4217 code of three capital letters, got " +
                        shorten(it->dump()) + ".",
                    "It is the currency of the \"amount\" of the products' steam items (default \"USD\").");
            currency_ = c;
        }
        if (const auto it = section.find("language"); it != section.end()) {
            const std::string l = it->is_string() ? it->get<std::string>() : std::string();
            if (l.empty() || l.size() > 16 || !std::all_of(l.begin(), l.end(), [](char ch) {
                    return std::isalnum(static_cast<unsigned char>(ch)) || ch == '-';
                }))
                return make_error(pointer + "/language: must be a language code such as \"en\", got " +
                                      shorten(it->dump()) + ".",
                                  "It is the language of the order text in the overlay (default \"en\").");
            language_ = l;
        }
        if (const auto it = section.find("publisherKeyEnv"); it != section.end()) {
            if (!it->is_string() || !valid_env_name(it->get<std::string>()))
                return make_error(
                    pointer + "/publisherKeyEnv: must be the NAME of an environment variable (letters, digits and _), "
                              "not its value.",
                    "Write the name, such as \"STEAM_PUBLISHER_KEY\": the key goes in that variable.");
            keyEnv_ = it->get<std::string>();
        }
        if (!enabled_) return {};
        if (api_.appId.empty())
            return make_error(pointer + "/appId: missing.",
                              "Write the game's Steam app id: orders and tickets of another app are refused.");
        if (keyEnv_.empty())
            return make_error(pointer + "/publisherKeyEnv: missing.",
                              "Write the NAME of the environment variable that holds the publisher Web API key "
                              "(Steamworks > Users & Permissions > Manage Groups > Create WebAPI Key).");
        const std::string value = env_ ? env_(keyEnv_) : system_export_env()(keyEnv_);
        if (value.empty())
            return make_error(pointer + "/publisherKeyEnv: the environment variable " + keyEnv_ +
                                  " is not set (or is empty).",
                              "Set " + keyEnv_ +
                                  " to the publisher Web API key (Steamworks > Users & Permissions > Manage Groups > "
                                  "Create WebAPI Key) in the validator's environment: never in validator.json.");
        api_.key = value;
        return {};
    }

    bool enabled() const override { return enabled_; }

    std::string describe() const override {
        return "Steam microtransactions of app " + (api_.appId.empty() ? std::string("?") : api_.appId) +
               (api_.sandbox ? " (SANDBOX: orders charge nothing)" : "") +
               ": orders are asked from Steam's ISteamMicroTxn and finalised here";
    }

    SteamTicketResult resolve_ticket(const std::string& ticket, const std::string& identity) const override {
        return api_.authenticate_ticket(ticket, identity);
    }

    const SteamApi& api() const { return api_; }
    const std::string& currency() const { return currency_; }
    const std::string& language() const { return language_; }

    CheckOutcome check(const CheckContext& c) const override {
        if (!digits(c.transactionId, 19) || std::stoull(c.transactionId) > 0x7FFFFFFFFFFFFFFFULL)
            return refuse("invalid_order_id", "The Steam order id must be the number POST /v1/steam/init answered.",
                          "Send the orderId of the steamInit answer as the transactionId of the purchase.", 400);
        if (c.productType == "subscription")
            return refuse("product_not_on_steam", "Steam microtransactions sell items, not subscriptions.",
                          "Set the product's type to consumable or nonConsumable in validator.json's products.");
        if (!digits(c.storeProductId, 10))
            return refuse("product_not_on_steam",
                          "The product \"" + shorten(c.productId) +
                              "\" has no Steam item id in validator.json's products.",
                          "Add \"steam\": \"<item id>\" (a whole number) to the product.");
        // Who the ticket belongs to, when the game sent one: it must be the player of the order.
        std::string ticketOwner;
        if (!c.integrityToken.empty()) {
            const SteamTicketResult who = api_.authenticate_ticket(c.integrityToken, c.integrityChallenge);
            if (!who.ok()) return refuse(who.refusal);
            ticketOwner = who.steamId;
        }

        Json order;
        if (std::optional<CheckOutcome> failure = query(c.transactionId, order)) return std::move(*failure);
        // Who the order belongs to is checked before anything is finalised: a ticket of another player charges nobody.
        const std::string orderPlayer = text_of(order, "steamid");
        if (orderPlayer.empty()) return refuse(steam_unavailable("QueryTxn answered an order without a steamid"));
        if (!ticketOwner.empty() && ticketOwner != orderPlayer)
            return refuse("order_not_yours", "This Steam order belongs to another player.",
                          "Send the session ticket of the player who approved the order.");
        std::string status = text_of(order, "status");
        if (status == "Approved") {
            // The player approved it: finalising is what charges them. A failed finalise may be a second request that got
            // there first (two requests for one order), so the order is read again before it is judged.
            const SteamReply done = api_.post(api_.micro_interface(), "FinalizeTxn", 2,
                                              {{"appid", api_.appId}, {"orderid", c.transactionId}});
            if (!done.reachable) return refuse(steam_unavailable(done.failure));
            if (done.status != 200 || !done.usable()) {
                FA_WARN("validator", "Steam checker: FinalizeTxn of order {} failed ({}, error {}: {})",
                        c.transactionId, done.failure, done.error_code(), done.error_desc());
            }
            if (std::optional<CheckOutcome> failure = query(c.transactionId, order)) return std::move(*failure);
            status = text_of(order, "status");
        }

        if (status == "Init")
            return refuse("purchase_pending", "The player has not approved this Steam order yet.",
                          "The game asks again after Steam's authorization answer (MicroTxnAuthorizationResponse_t).",
                          409, true);
        if (status == "Failed")
            return refuse("purchase_failed", "Steam says this order failed: the player was not charged.",
                          "Start a new order with POST /v1/steam/init.");
        if (status == "Refunded" || status == "PartialRefund" || status == "Chargeback" ||
            status == "RefundedSuspected" || status == "PartialRefundSuspected" || status == "RefundedFraudulent")
            return refuse("purchase_voided", "Steam says this order was refunded or charged back.",
                          "Nothing is granted for it.");
        if (status != "Succeeded") {
            FA_WARN("validator", "Steam checker: order {} has the unknown status \"{}\"", c.transactionId,
                    shorten(status, 40));
            return refuse(steam_unavailable("an order status this checker does not know"));
        }

        const auto items = order.find("items");
        if (items == order.end() || !items->is_array() || items->size() != 1 || !(*items)[0].is_object())
            return refuse("unsupported_order", "This Steam order does not hold exactly one item.",
                          "The validator starts orders with one item (POST /v1/steam/init); orders of another shape "
                          "are not granted.");
        const Json& item = (*items)[0];
        const std::string itemId = text_of(item, "itemid");
        long long qty = integer_of(item, "qty").value_or(1);
        qty = std::clamp<long long>(qty, 1, kMaxQuantity);
        const long long amount = integer_of(item, "amount").value_or(-1);
        // The catalog's price, when it has one: an order started elsewhere with a lower price does not buy this product.
        // Steam's amount is the line's total, so only a single unit is compared.
        if (c.product && c.product->steam && qty == 1 && amount != c.product->steam->amount) {
            FA_WARN("validator", "Steam checker: order {} paid {} for the product \"{}\", the catalog says {}",
                    c.transactionId, amount, shorten(c.productId), c.product->steam->amount);
            return refuse("amount_mismatch", "The order's amount is not the product's price in validator.json.",
                          "Start orders with POST /v1/steam/init, which takes the price from the catalog.");
        }

        CheckedPurchase p;
        p.store = "steam";
        p.productId = itemId;
        p.transactionId = c.transactionId;
        p.kind = purchase_kind_from_name(c.productType).value_or(PurchaseKind::Consumable);
        p.quantity = static_cast<int>(qty);
        p.environment = api_.sandbox ? "sandbox" : "production";
        p.playerId = orderPlayer;
        return CheckOutcome::granted(std::move(p));
    }

private:
    // QueryTxn of one order: fills `order` with Steam's params, or answers the refusal.
    std::optional<CheckOutcome> query(const std::string& orderId, Json& order) const {
        const SteamReply r =
            api_.get(api_.micro_interface(), "QueryTxn", 3, {{"appid", api_.appId}, {"orderid", orderId}});
        if (!r.reachable) return refuse(steam_unavailable(r.failure));
        if (r.status >= 500 || r.status == 429 || r.status == 401 || r.status == 403 || !r.json.is_object())
            return refuse(steam_unavailable(r.failure + " for QueryTxn" +
                                            (r.status == 401 || r.status == 403 ? " (check the publisher key)" : "")));
        if (r.has_error()) {
            const std::string desc = r.error_desc();
            std::string lower = desc;
            std::transform(lower.begin(), lower.end(), lower.begin(),
                           [](unsigned char ch) { return static_cast<char>(std::tolower(ch)); });
            FA_WARN("validator", "Steam checker: QueryTxn of order {} failed (error {}: {})", orderId, r.error_code(),
                    desc);
            // An order Steam does not know is the game's mistake; any other failure may pass and is asked again.
            if (lower.find("not found") != std::string::npos || lower.find("invalid") != std::string::npos ||
                lower.find("no such") != std::string::npos)
                return refuse("transaction_not_found", "Steam does not know this order.",
                              "Send the orderId that POST /v1/steam/init answered, for this app (sandbox orders and "
                              "real orders are different).",
                              404);
            return refuse(steam_unavailable("QueryTxn failed"));
        }
        const auto params = r.json.find("params");
        if (params == r.json.end() || !params->is_object())
            return refuse(steam_unavailable("QueryTxn answered without params"));
        order = *params;
        return std::nullopt;
    }

    SteamApi api_;
    StoreEnvLookup env_;
    bool enabled_ = true;
    std::string keyEnv_;
    std::string currency_ = "USD";
    std::string language_ = "en";
};

// ---- POST /v1/steam/init ----

ValidatorResponse steam_init(const ValidatorRequest& req, ValidatorContext& ctx) {
    auto text = [&](const char* key, std::size_t most, bool required) {
        const auto it = req.body.find(key);
        if (it == req.body.end() || it->is_null()) {
            if (required) throw std::string(std::string("/") + key + " is missing");
            return std::string();
        }
        if (!it->is_string()) throw std::string(std::string("/") + key + " must be a string");
        if (it->get_ref<const std::string&>().size() > most)
            throw std::string(std::string("/") + key + " is longer than " + std::to_string(most) + " bytes");
        if (required && it->get_ref<const std::string&>().empty())
            throw std::string(std::string("/") + key + " must not be empty");
        return it->get<std::string>();
    };
    std::string productId, ticket, identity, language;
    try {
        productId = text("productId", 256, true);
        ticket = text("ticket", 16 * 1024, true);
        identity = text("identity", 512, false);
        language = text("language", 16, false);
    } catch (const std::string& what) {
        return ctx.error(req, 400, "bad_request", "The Steam init request's " + what + ".",
                         "POST /v1/steam/init takes {v, gameId, nonce, productId, ticket, identity?, language?} "
                         "(docs/platform/PLATFORM_VALIDATOR_STORES.md, \"Steam\").");
    }
    const StoreChecker* checker = ctx.checkers->find("steam");
    if (!checker)
        return ctx.error(req, 403, "store_not_configured",
                         "This validator has no \"steam\" section in its validator.json.",
                         "Add {\"steam\": {\"appId\": \"480\", \"publisherKeyEnv\": \"STEAM_PUBLISHER_KEY\"}}.");
    if (!checker->enabled())
        return ctx.error(req, 403, "store_disabled", "The store \"steam\" is switched off on this validator.",
                         checker->describe());
    const auto* steam = dynamic_cast<const SteamChecker*>(checker);
    if (!steam) return ctx.error(req, 500, "internal_error", "The Steam checker is not the built-in one.", "");

    if (!ctx.catalog || !ctx.catalog->present)
        return ctx.error(
            req, 403, "no_catalog", "This validator has no product catalog, so it cannot tell what an order may buy.",
            "Add a \"products\" section to the server's validator.json with a \"steam\" item for the product.");
    const ValidatorProduct* product = ctx.catalog->find(productId);
    if (!product)
        return ctx.error(req, 403, "unknown_product", "The product is not one this validator sells.",
                         "Check the product id of the game; the validator's log lists the ids it knows.");
    if (!product->steam) {
        return ctx.error(
            req, 403, "product_not_on_steam", "The product has no Steam price in validator.json's products.",
            "Write \"steam\": {\"itemId\": \"1001\", \"amount\": 99, \"description\": \"100 gems\"} for it.");
    }
    const std::string itemId = product->store_id("steam", productId);

    const SteamTicketResult who = steam->resolve_ticket(ticket, identity);
    if (!who.ok())
        return ctx.error(req, who.refusal.httpStatus, who.refusal.code, who.refusal.message, who.refusal.hint,
                         who.refusal.retryable);

    std::uint8_t raw[8] = {};
    if (auto r = crypto::random_bytes(raw); !r.ok())
        return ctx.error(req, 503, "store_unavailable", "The validator could not make an order id.", "Ask again later.",
                         true);
    std::uint64_t order = 0;
    for (const std::uint8_t b : raw) order = (order << 8) | b;
    order &= 0x7FFFFFFFFFFFFFFFULL;
    if (order == 0) order = 1;
    const std::string orderId = std::to_string(order);

    const std::string currency = product->steam->currency.empty() ? steam->currency() : product->steam->currency;
    SteamParams params = {{"orderid", orderId},
                          {"steamid", who.steamId},
                          {"appid", steam->api().appId},
                          {"itemcount", "1"},
                          {"language", language.empty() ? steam->language() : language},
                          {"currency", currency},
                          {"usersession", "client"},
                          {"itemid[0]", itemId},
                          {"qty[0]", "1"},
                          {"amount[0]", std::to_string(product->steam->amount)},
                          {"description[0]", product->steam->description}};
    if (!product->steam->category.empty()) params.emplace_back("category[0]", product->steam->category);
    const SteamReply reply = steam->api().post(steam->api().micro_interface(), "InitTxn", 3, std::move(params));
    if (!reply.reachable || reply.status >= 500 || reply.status == 429 || reply.status == 401 || reply.status == 403) {
        const CheckRefusal r = steam_unavailable(reply.failure + " for InitTxn");
        return ctx.error(req, r.httpStatus, r.code, r.message, r.hint, r.retryable);
    }
    if (!reply.usable()) {
        FA_WARN("validator", "Steam checker: InitTxn of order {} was refused (error {}: {})", orderId,
                reply.error_code(), reply.error_desc());
        return ctx.error(
            req, 403, "steam_order_refused", "Steam refused to start the order.",
            "Steam says: " + (reply.error_desc().empty() ? std::string("no reason given") : reply.error_desc()) +
                " (error " + std::to_string(reply.error_code()) + ").");
    }
    Json fields = Json::object();
    fields["orderId"] = orderId;
    fields["productId"] = productId;
    fields["itemId"] = itemId;
    fields["amount"] = product->steam->amount;
    fields["currency"] = currency;
    fields["steamId"] = who.steamId;
    fields["sandbox"] = steam->api().sandbox;
    return ctx.ok(req, "steamInit", std::move(fields));
}

}  // namespace

void register_steam_checker(ValidatorCheckers& checkers) {
    checkers.add_factory("steam", [] { return std::make_unique<SteamChecker>(); });
}

void register_steam_routes(ValidatorRoutes& routes) {
    routes.add(
        {"POST", "/v1/steam/init", steam_init,
         "starts a Steam microtransaction order (InitTxn) for a catalog product and answers the signed order id"});
}

}  // namespace fa
