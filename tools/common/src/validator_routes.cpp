// The routes P0 ships: GET /v1/health, POST /v1/purchase, POST /v1/time (the registry itself is in validator_core.cpp).
#include "fa/tooling/validator_routes.h"

#include <mutex>
#include <optional>

#include "fa/core/build_info.h"
#include "fa/core/hash.h"
#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/tooling/validator_checker.h"
#include "fa/tooling/validator_config.h"
#include "fa/tooling/validator_integrity.h"
#include "fa/tooling/validator_journal.h"
#include "fa/tooling/validator_wallet.h"

namespace fa {

namespace {

// ---- GET /v1/health: not signed (a load balancer asks it), tells who answers ----
ValidatorResponse health(const ValidatorRequest&, ValidatorContext& ctx) {
    Json j = Json::object();
    j["ok"] = true;
    j["service"] = "factoria-validator";
    j["version"] = engine_version();
    j["protocol"] = kValidatorProtocolVersion;
    j["gameId"] = ctx.signer->game_id();
    j["keyId"] = ctx.signer->key_id_hex();
    j["stores"] = ctx.configuredStores;
    ValidatorResponse r;
    r.body = j.dump();
    return r;
}

// ---- POST /v1/time: the server's UTC clock, signed ----
ValidatorResponse time_route(const ValidatorRequest& req, ValidatorContext& ctx) {
    return ctx.ok(req, "time", Json::object({{"utcMs", ctx.nowMs()}}));
}

// ---- POST /v1/purchase ----

struct Bad {
    std::string pointer, message;
};

// A string field of the request body: absent -> `fallback` (or an error when required), wrong type or too long -> an error.
std::string text_field(const Json& body, const char* key, std::size_t maxBytes, bool required,
                       std::string fallback = {}) {
    const auto it = body.find(key);
    if (it == body.end() || it->is_null()) {
        if (required) throw Bad{std::string("/") + key, "the field is missing"};
        return fallback;
    }
    if (!it->is_string()) throw Bad{std::string("/") + key, "must be a string"};
    const std::string& s = it->get_ref<const std::string&>();
    if (required && s.empty()) throw Bad{std::string("/") + key, "must not be empty"};
    if (s.size() > maxBytes)
        throw Bad{std::string("/") + key,
                  "is " + std::to_string(s.size()) + " bytes; at most " + std::to_string(maxBytes) + " are accepted"};
    return s;
}

// A client's text for a log line: control characters (a newline would forge a second line) become '?', and at most 64 bytes
// are kept, never cut inside a UTF-8 character.
std::string log_safe(const std::string& text) {
    constexpr std::size_t kMax = 64;
    std::string out;
    for (const char ch : text.substr(0, kMax + 3))
        out += (static_cast<unsigned char>(ch) < 0x20 || ch == 0x7F) ? '?' : ch;
    if (out.size() <= kMax) return out;
    std::size_t cut = kMax;
    while (cut > 0 && (static_cast<unsigned char>(out[cut]) & 0xC0) == 0x80) --cut;
    return out.substr(0, cut) + "...";
}

Json entitlement_fields(const GrantRecord& g, bool duplicate) {
    Json f = Json::object();
    f["store"] = g.store;
    f["productId"] = g.productId;
    f["storeProductId"] = g.storeProductId;
    f["transactionId"] = g.transactionId;
    f["type"] = purchase_kind_name(g.kind);
    f["quantity"] = g.quantity;
    if (g.expiresAtMs) f["expiresAt"] = *g.expiresAtMs;
    f["environment"] = g.environment;
    f["duplicate"] = duplicate;
    f["grantedAt"] = g.grantedAtMs;
    if (!g.playerId.empty()) f["playerId"] = g.playerId;
    if (!g.integrityVerdict.is_null()) f["integrity"] = g.integrityVerdict;
    return f;
}

// The entitlement answer; a consumable whose product has a "currency" is credited to the player's wallet first (once per
// transaction), and the answer says what was credited under "wallet".
ValidatorResponse entitlement_answer(const ValidatorRequest& req, ValidatorContext& ctx,
                                     const ValidatorProduct* product, const GrantRecord& g, bool duplicate) {
    Json fields = entitlement_fields(g, duplicate);
    PurchaseCredit credit = credit_purchase(ctx, product, g);
    if (credit.failed)
        return ctx.error(req, credit.httpStatus, credit.code, credit.message, credit.hint, credit.retryable);
    if (!credit.fields.is_null()) fields["wallet"] = std::move(credit.fields);
    return ctx.ok(req, "purchase", std::move(fields));
}

ValidatorResponse transaction_mismatch(const ValidatorRequest& req, ValidatorContext& ctx, const CheckContext& c,
                                       const GrantRecord& earlier) {
    return ctx.error(req, 409, "transaction_mismatch",
                     "The transaction \"" + c.transactionId + "\" was granted for the product \"" + earlier.productId +
                         "\", not \"" + c.productId + "\".",
                     "A transaction belongs to one product: check the catalog ids of the game.");
}

ValidatorResponse purchase(const ValidatorRequest& req, ValidatorContext& ctx) {
    CheckContext c;
    std::string store;
    try {
        store = text_field(req.body, "store", 32, true);
        c.productId = text_field(req.body, "productId", 256, true);
        c.storeProductId = text_field(req.body, "storeProductId", 256, false, c.productId);
        c.transactionId = text_field(req.body, "transactionId", 512, true);
        c.receipt = text_field(req.body, "receipt", 60 * 1024, false);
        c.productType = text_field(req.body, "productType", 32, false);
        c.playerId = text_field(req.body, "playerId", 256, false);
        c.integrityToken = text_field(req.body, "integrityToken", 16 * 1024, false);
    } catch (const Bad& b) {
        return ctx.error(
            req, 400, "bad_request", "The purchase request's " + b.pointer + " " + b.message + ".",
            "POST /v1/purchase takes {v, gameId, nonce, store, productId, transactionId, receipt, "
            "storeProductId?, productType?, playerId?, integrityToken?} (docs/platform/PLATFORM_VALIDATOR.md).");
    }
    std::string challenge;
    try {
        challenge = text_field(req.body, "integrityChallenge", 512, false);
    } catch (const Bad& b) {
        return ctx.error(req, 400, "bad_request", "The purchase request's " + b.pointer + " " + b.message + ".", "");
    }
    // The token is bound to this request: its challenge IS the request's nonce (the engine's purchase gate posts with the challenge
    // it asked the token for as the nonce). Otherwise a client could pick any challenge, and keep a token and a challenge it made
    // once to use them on every purchase.
    if (!c.integrityToken.empty() && !challenge.empty() && challenge != req.nonce)
        return ctx.error(req, 400, "integrity_challenge_mismatch",
                         "The purchase request's /integrityChallenge is not the request's /nonce.",
                         "Send the challenge the integrity token was made for as the request's nonce too (the game's "
                         "purchase gate does it); a token for another challenge is not a proof for this request.");
    c.integrityChallenge = challenge;
    c.gameId = ctx.signer->game_id();
    c.nowMs = ctx.nowMs();

    const StoreChecker* checker = ctx.checkers->find(store);
    if (!checker) {
        const std::vector<std::string> names = ctx.checkers->installed();
        return ctx.error(
            req, 403, "store_not_configured",
            "This validator has no section for the store \"" + store + "\" in its validator.json.",
            names.empty() ? "validator.json has no store section: add one (for tests: {\"fake\": {\"enabled\": true}})."
                          : "Configured stores: " + join(names, ", ") + ".");
    }
    if (!checker->enabled())
        return ctx.error(req, 403, "store_disabled", "The store \"" + store + "\" is switched off on this validator.",
                         checker->describe());

    // The product, its type and the store's id for it come from validator.json's "products", never from the request: a body that
    // names an expensive product with a cheap item's store id and receipt would pass every check below. Without a catalog only
    // the fake store (tests) works, with what the request says.
    const ValidatorProduct* product = nullptr;
    if (ctx.catalog && ctx.catalog->present) {
        product = ctx.catalog->find(c.productId);
        if (!product) {
            validator_warn_unknown_product(c.productId, *ctx.catalog, c.nowMs);
            return ctx.error(req, 403, "unknown_product",
                             "The product \"" + c.productId + "\" is not one this validator sells.",
                             "Check the product id of the game; the validator's log lists the ids it knows.");
        }
        c.storeProductId = product->store_id(store, c.productId);
        c.productType = purchase_kind_name(product->type);
        c.product = product;
    } else if (store != "fake") {
        return ctx.error(req, 403, "no_catalog",
                         "This validator has no product catalog, so it cannot tell what a receipt may buy.",
                         "Add a \"products\" section to the server's validator.json, for example {\"products\": "
                         "{\"<gameProductId>\": {\"type\": \"consumable\", \"" +
                             store + "\": \"<the store's id>\"}}}.");
    }

    // A transaction that was granted answers the same entitlement again, and nothing is granted twice, but only for the receipt
    // it was granted with: transaction ids are easy to guess, so an id alone proves nothing.
    const std::string receiptHash = c.receipt.empty() ? std::string() : sha256_hex(c.receipt);
    const auto earlier = ctx.journal->find(store, c.transactionId);
    if (earlier) {
        // Another product is answered only to the one who holds the receipt this transaction was granted with: to anyone else
        // the answer would say that the id exists. The others reach the store's checker, which judges their receipt.
        const bool sameReceipt = !receiptHash.empty() && receiptHash == earlier->receiptHash;
        if (sameReceipt && earlier->productId != c.productId) return transaction_mismatch(req, ctx, c, *earlier);
        // A subscription whose recorded period has ended is asked again, with the same receipt too: the store may have renewed
        // it (or extended it in a grace period) since, which only its checker knows.
        const bool periodEnded =
            earlier->kind == PurchaseKind::Subscription && earlier->expiresAtMs && *earlier->expiresAtMs <= c.nowMs;
        if (sameReceipt && !periodEnded) return entitlement_answer(req, ctx, product, *earlier, true);
        // Another receipt (or a grant written without a hash): the store's checker decides below.
    }

    const CheckOutcome outcome = checker->check(c);
    if (!outcome.ok())
        return ctx.error(req, outcome.refusal.httpStatus, outcome.refusal.code, outcome.refusal.message,
                         outcome.refusal.hint, outcome.refusal.retryable);
    const CheckedPurchase& p = *outcome.purchase;
    if (earlier && earlier->productId != c.productId)
        return transaction_mismatch(req, ctx, c, *earlier);  // the receipt is valid
    if (earlier && p.transactionId != earlier->transactionId)
        return ctx.error(req, 409, "transaction_mismatch",
                         "The store says this receipt is for the transaction \"" + p.transactionId + "\", not \"" +
                             c.transactionId + "\", which was granted before.",
                         "Send the transaction id the receipt belongs to.");
    if (p.productId != c.storeProductId)
        return ctx.error(req, 403, "product_mismatch",
                         "The store says the purchase is for \"" + p.productId + "\", the game asked for \"" +
                             c.storeProductId + "\".",
                         "The store id of the product in validator.json's products must be the one the store sells.");
    if (product && p.kind != product->type)
        return ctx.error(req, 403, "product_mismatch",
                         std::string("The store says the purchase is a ") + purchase_kind_name(p.kind) +
                             ", the validator's catalog says the product is a " + purchase_kind_name(product->type) +
                             ".",
                         "The type of the product in validator.json's products must be the one set in the store.");

    // The integrity token of the purchase, judged with the judge of the store (validator_integrity.h). A verdict is only recorded
    // and answered, unless the validator's "integrity.require" is true: then a missing token or a bad verdict refuses the
    // purchase. A renewal keeps the verdict of the grant it renews.
    const bool renewal =
        earlier && earlier->kind == PurchaseKind::Subscription && p.kind == PurchaseKind::Subscription && p.expiresAtMs;
    PurchaseIntegrity integrity;
    if (!renewal) {
        // A transaction granted before is asked again with its old token: nothing is granted twice, so the token is not claimed.
        integrity =
            judge_purchase_integrity(ctx.checkers->judges(), store, c.integrityToken, challenge, c.nowMs, !earlier);
        if (integrity.refusal)
            return ctx.error(req, integrity.refusal->httpStatus, integrity.refusal->code, integrity.refusal->message,
                             integrity.refusal->hint, integrity.refusal->retryable);
    }

    if (renewal) {
        // A renewal of a subscription granted before: the same grant with the new end of the period.
        auto renewed = ctx.journal->extend(store, earlier->transactionId, *p.expiresAtMs, receiptHash, ctx.nowMs());
        if (!renewed.ok())
            return ctx.error(req, 503, "journal_unavailable",
                             "The validator could not record the renewal: " + renewed.error().message,
                             "The game keeps the purchase and asks again. " + renewed.error().hint, true);
        return ctx.ok(req, "purchase", entitlement_fields(renewed->record, true));
    }

    GrantRecord g;
    g.store = store;
    g.transactionId = p.transactionId;
    g.productId = c.productId;
    g.storeProductId = p.productId;
    g.kind = p.kind;
    g.quantity = p.quantity;
    g.expiresAtMs = p.expiresAtMs;
    g.environment = p.environment;
    g.playerId = p.playerId.empty() ? c.playerId : p.playerId;  // a store's own word on who bought it wins
    // A Steam session ticket is a credential for the Web API for as long as Steam honours it: the checker used it, the journal
    // (a file on the server's disk, read by operators and backups) never keeps it.
    g.integrityToken = store == "steam" ? std::string() : c.integrityToken;
    g.integrityChallenge = challenge;
    g.integrityVerdict = integrity.record;
    g.receiptHash = receiptHash;
    g.grantedAtMs = ctx.nowMs();
    // A purchase that must credit a wallet and has no player to credit is refused before anything is written: the player
    // would pay and get nothing. The game asks again (with the player's id).
    if (auto blocked = purchase_credit_blocker(ctx, product, store, g.kind, g.playerId))
        return ctx.error(req, blocked->httpStatus, blocked->code, blocked->message, blocked->hint, blocked->retryable);
    auto granted = ctx.journal->grant(g);
    if (!granted.ok())
        return ctx.error(
            req, 503, "journal_unavailable", "The validator could not record the grant: " + granted.error().message,
            "Nothing was granted; the game keeps the purchase unfinished and asks again. " + granted.error().hint,
            true);
    if (granted->productMismatch)
        return ctx.error(req, 409, "transaction_mismatch",
                         "The transaction \"" + p.transactionId + "\" was granted for another product.", "");
    // The journal keeps the summary of the verdict in memory; the answer to the purchase that was just judged carries all of it.
    if (!granted->duplicate) granted->record.integrityVerdict = integrity.record;
    integrity.claim.commit();  // the purchase is answered: this token is used
    return entitlement_answer(req, ctx, product, granted->record, granted->duplicate);
}

}  // namespace

// One warning per 10 s for the products a client asks for that the catalog does not have (a client can send them as fast as
// the rate limit lets it); the others are counted and named in the next line.
void validator_warn_unknown_product(const std::string& productId, const ValidatorCatalog& catalog, std::int64_t nowMs) {
    static std::mutex mutex;
    static std::int64_t lastMs = -1000000;
    static int suppressed = 0;
    int skipped = 0;
    {
        std::lock_guard<std::mutex> lock(mutex);
        if (nowMs - lastMs < 10000 && nowMs >= lastMs) {
            ++suppressed;
            return;
        }
        lastMs = nowMs;
        skipped = suppressed;
        suppressed = 0;
    }
    FA_WARN("validator", "purchase of the product \"{}\" refused: it is not in validator.json's products ({}){}",
            log_safe(productId), catalog.ids(),
            skipped > 0 ? " (" + std::to_string(skipped) + " more refusals of this kind in the last seconds)" : "");
}

void register_health_route(ValidatorRoutes& routes) {
    routes.add({"GET", "/v1/health", health, "who answers: game, key id and stores (not signed)"});
}
void register_purchase_route(ValidatorRoutes& routes) {
    routes.add({"POST", "/v1/purchase", purchase, "checks a store purchase and answers the signed entitlement"});
}
void register_time_route(ValidatorRoutes& routes) {
    routes.add({"POST", "/v1/time", time_route, "the server's UTC clock, signed"});
}

}  // namespace fa
