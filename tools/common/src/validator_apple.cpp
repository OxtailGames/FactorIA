// The `apple` store checker: decides whether a StoreKit 2 `signedTransaction` (the JWS the game's Apple backend sends as the receipt)
// is a real purchase of this app.
//
// Offline, always: the JWS is ES256 with an `x5c` chain; the chain must end at Apple Root CA - G3 (pinned below), the leaf must carry
// Apple's receipt-signing extension (1.2.840.113635.100.6.11.1) and the intermediate Apple's developer-relations marker
// (1.2.840.113635.100.6.2.1), and the signature must verify with the leaf's key. Then the payload must be THIS purchase: the app's
// bundle id, the product and transaction the game named, an environment the section allows, not revoked, not an expired
// subscription, not signed in the future.
//
// Online, when `serverApi` is configured: the App Store Server API ("Get Transaction Info") is asked for the same transaction with a
// short-lived ES256 token made from the developer's .p8 key; its answer is verified exactly like the receipt and must agree with
// it. That is what shows a refund or a revocation that happened after Apple signed the receipt. A store that does not answer is a
// retryable refusal, never a grant.
//
// The chain is judged at the time the receipt was signed (its `signedDate`, never later than now), as Apple's own libraries do: a
// leaf certificate that has expired since still vouches for what it signed while it was valid. A signedDate is an unproven claim
// until the signature verifies, and the only thing it moves is that date: it cannot make a chain valid that was never valid.
#include <algorithm>
#include <cctype>
#include <chrono>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <future>
#include <limits>
#include <memory>
#include <optional>

#include "fa/core/strings.h"
#include "fa/tooling/ecdsa_sign.h"
#include "fa/tooling/export_settings.h"
#include "fa/tooling/validator_checker.h"
#include "validator_apple.h"

namespace fa {

namespace {

// Apple Root CA - G3, DER in hex. SHA-256 of the DER: 63343abfb89a6a03ebb57e9b3f5fa7be7c4f5c756f3017b3a8c488c3653e9179 (the
// fingerprint Apple publishes at https://www.apple.com/certificateauthority/; a test compares the two).
const char* const kAppleRootCaG3Hex =
    "30820243308201c9a00302010202082dc5fc88d2c54b95300a06082a8648ce3d0403033067311b301906035504030c12"
    "4170706c6520526f6f74204341202d20473331263024060355040b0c1d4170706c652043657274696669636174696f6e"
    "20417574686f7269747931133011060355040a0c0a4170706c6520496e632e310b3009060355040613025553301e170d"
    "3134303433303138313930365a170d3339303433303138313930365a3067311b301906035504030c124170706c652052"
    "6f6f74204341202d20473331263024060355040b0c1d4170706c652043657274696669636174696f6e20417574686f72"
    "69747931133011060355040a0c0a4170706c6520496e632e310b30090603550406130255533076301006072a8648ce3d"
    "020106052b810400220362000498e92f3d4072a4ed93227281131cdd1095f1c5a34e71dc1416d90ee5a6052a77647b5f"
    "4e38d3bb1c44b57ff51fb632625dc9e9845b4f304f115a00fd58580ca5f50f2c4d07471375da9797976f315ced2b9d7b"
    "203bd8b954d95e99a43a510a31a3423040301d0603551d0e04160414bbb0dea15833889aa48a99debebdebafdacb24ab"
    "300f0603551d130101ff040530030101ff300e0603551d0f0101ff040403020106300a06082a8648ce3d040303036800"
    "306502310083e9c1c4165e1a5d3418d9edeff46c0e00464bb8dfb24611c50ffde67a8ca1a66bcec203d49cf593c674b8"
    "6adfaa231502306d668a10cad40dd44fcd8d433eb48a63a5336ee36dda17b7641fc85326f9886274390b175bcb51a80c"
    "e81803e7a2b228";

constexpr const char* kOidReceiptSigningLeaf = "1.2.840.113635.100.6.11.1";
constexpr const char* kOidDeveloperRelationsIntermediate = "1.2.840.113635.100.6.2.1";
constexpr std::int64_t kSignedDateSkewMs =
    5LL * 60 * 1000;  // a receipt signed this far ahead of the server's clock is accepted
constexpr const char* kProductionBase = "https://api.storekit.itunes.apple.com";
constexpr const char* kSandboxBase = "https://api.storekit-sandbox.itunes.apple.com";
constexpr double kServerApiTimeoutSec = 10.0;
constexpr std::size_t kServerApiMaxBytes = 256 * 1024;
constexpr int kAppleTransactionNotFound = 4040010;

crypto::Bytes unhex(const char* text) {
    crypto::Bytes out;
    const std::size_t n = std::strlen(text);
    auto nib = [](char c) { return c <= '9' ? c - '0' : c - 'a' + 10; };
    for (std::size_t i = 0; i + 1 < n; i += 2) out.push_back(std::uint8_t(nib(text[i]) * 16 + nib(text[i + 1])));
    return out;
}

CheckRefusal refusal(std::string code, std::string message, std::string hint, bool retryable = false,
                     int httpStatus = 403) {
    CheckRefusal r;
    r.code = std::move(code);
    r.message = std::move(message);
    r.hint = std::move(hint);
    r.retryable = retryable;
    r.httpStatus = httpStatus;
    return r;
}

// What the signed payload of a StoreKit 2 transaction says that this checker reads (JWSTransactionDecodedPayload).
struct Transaction {
    std::string bundleId, productId, transactionId, type, environment;
    std::int64_t signedDateMs = 0;  // 0: absent
    std::optional<std::int64_t> expiresDateMs;
    std::optional<std::int64_t> revocationDateMs;
    std::int64_t revocationReason = -1;
    std::int64_t quantity = 1;
};

// A verified payload, or the refusal that says why not.
struct Verified {
    bool ok = false;
    Json payload;
    CheckRefusal refusal;
};

Verified failed(CheckRefusal r) {
    Verified v;
    v.refusal = std::move(r);
    return v;
}

// A whole number that fits a signed 64-bit integer: a JSON integer above INT64_MAX is held as unsigned and would wrap
// to a negative number through get<std::int64_t>().
bool fits_int64(const Json& value) {
    return value.is_number_integer() &&
           (!value.is_number_unsigned() ||
            value.get<std::uint64_t>() <= static_cast<std::uint64_t>(std::numeric_limits<std::int64_t>::max()));
}

// A whole number in the payload (Apple's dates are milliseconds).
bool read_integer(const Json& payload, const char* key, std::int64_t& out) {
    const auto it = payload.find(key);
    if (it == payload.end() || it->is_null() || !fits_int64(*it)) return false;
    out = it->get<std::int64_t>();
    return true;
}

// What a signed JWS is: a purchase's signedTransaction (the default) or an AppTransaction.
struct AppleDocument {
    const char* signedDateKey = "signedDate";  // the payload field that holds the time Apple signed it
    const char* name = "StoreKit 2 signedTransaction";
    const char* readWith = "`jwsRepresentation` of the transaction";
    const char* payloadHas = "a JSON object with bundleId, productId and transactionId";
};

// Verifies one signed JWS of Apple's (the receipt, or the server API's answer): ES256, the chain to the pinned root at the time of
// signing, Apple's two certificate markers, the signature. `what` names the document in the messages; `document` says what it is.
Verified verify_apple_jws(const crypto::Bytes& root, std::string_view compact, std::int64_t nowMs,
                          const std::string& what, const AppleDocument& document = {}) {
    auto jws = crypto::jws_parse(compact);
    if (!jws)
        return failed(refusal(
            "invalid_receipt", "The " + what + " is not a valid " + document.name + ": " + jws.error().message,
            std::string("Send the ") + document.name +
                " (a JWS of three dot-separated parts): the game reads it from the " + document.readWith + "."));
    if (jws->alg != "ES256")
        return failed(refusal(
            "invalid_receipt", "The " + what + " is signed with " + jws->alg + ", not ES256.",
            "Apple signs StoreKit 2 documents with ES256 only; a token with another algorithm is not Apple's."));
    if (jws->x5c.empty())
        return failed(refusal("invalid_receipt", "The " + what + " carries no certificate chain (x5c).",
                              std::string("A ") + document.name +
                                  " has Apple's certificates in its header; this token is not one."));
    Json payload = parse_json_lenient(std::string(jws->payload.begin(), jws->payload.end()));
    if (payload.is_discarded() || !payload.is_object())
        return failed(refusal("invalid_receipt", "The " + what + "'s payload is not a JSON object.",
                              std::string("The payload of a ") + document.name + " is " + document.payloadHas + "."));
    // The date the chain is judged at: when Apple signed it, never later than now. (Unproven until the signature verifies, and a
    // chain that was never valid is not valid at any date.)
    std::int64_t at = nowMs / 1000;
    if (std::int64_t signedDate = 0; read_integer(payload, document.signedDateKey, signedDate) && signedDate > 0)
        at = std::min(at, signedDate / 1000);
    // the markers are critical extensions Apple's certificates carry: the receipt-signing one on the leaf, the
    // developer-relations one on the intermediate (read below)
    auto chain =
        crypto::verify_chain(jws->x5c, root, at, {{kOidReceiptSigningLeaf}, {kOidDeveloperRelationsIntermediate}});
    if (!chain)
        return failed(refusal(
            "untrusted_certificate_chain",
            "The " + what + "'s certificates do not lead to Apple Root CA - G3: " + chain.error().message,
            "A receipt Apple signed has a chain of three certificates ending at Apple Root CA - G3. This one was "
            "not made by Apple, or the server's clock is wrong (it is " +
                std::to_string(nowMs / 1000) + " in Unix seconds)."));
    if (chain->size() < 3 || !(*chain)[0].find_extension(kOidReceiptSigningLeaf) ||
        !(*chain)[1].find_extension(kOidDeveloperRelationsIntermediate))
        return failed(refusal(
            "not_an_app_store_certificate",
            "The " + what + " is signed by a certificate that Apple did not issue for App Store receipts.",
            std::string("The leaf must carry Apple's receipt-signing extension (") + kOidReceiptSigningLeaf +
                ") and the intermediate Apple's developer-relations marker (" + kOidDeveloperRelationsIntermediate +
                "); another certificate of Apple's (for example one that signs apps) cannot vouch for a purchase."));
    if (auto sig = crypto::jws_verify(*jws, (*chain)[0].key); !sig)
        return failed(refusal(
            "invalid_signature", "The " + what + "'s signature does not verify: " + sig.error().message,
            "The receipt was changed after Apple signed it, or it was not signed by the certificate it carries."));
    Verified ok;
    ok.ok = true;
    ok.payload = std::move(payload);
    return ok;
}

// The fields of a verified payload.
Result<Transaction> read_transaction(const Json& payload) {
    Transaction t;
    auto text = [&](const char* key, std::string& out) -> bool {
        const auto it = payload.find(key);
        if (it == payload.end() || !it->is_string()) return false;
        out = it->get<std::string>();
        return !out.empty();
    };
    const std::pair<const char*, std::string*> required[] = {{"bundleId", &t.bundleId},
                                                             {"productId", &t.productId},
                                                             {"transactionId", &t.transactionId},
                                                             {"type", &t.type},
                                                             {"environment", &t.environment}};
    for (const auto& [key, out] : required)
        if (!text(key, *out))
            return make_error(
                std::string("the transaction has no \"") + key + "\" text",
                "A StoreKit 2 transaction always has bundleId, productId, transactionId, type and environment.");
    read_integer(payload, "signedDate", t.signedDateMs);
    for (const auto& [key, out] :
         {std::pair<const char*, std::optional<std::int64_t>*>{"expiresDate", &t.expiresDateMs},
          {"revocationDate", &t.revocationDateMs}}) {
        const auto it = payload.find(key);
        if (it == payload.end() || it->is_null()) continue;
        if (!fits_int64(*it))
            return make_error(std::string("the transaction's ") + key + " is not a whole number that fits 64 bits",
                              "Apple's dates are whole milliseconds since 1970 (UTC).");
        *out = it->get<std::int64_t>();
    }
    read_integer(payload, "revocationReason", t.revocationReason);
    if (const auto it = payload.find("quantity"); it != payload.end() && !it->is_null()) {
        if (!fits_int64(*it) || it->get<std::int64_t>() < 1 || it->get<std::int64_t>() > 1000000)
            return make_error("the transaction's quantity is not a whole number from 1 to 1000000",
                              "Apple sends the number of units bought; this receipt is damaged.");
        t.quantity = it->get<std::int64_t>();
    }
    return t;
}

std::optional<PurchaseKind> kind_of_apple_type(const std::string& type) {
    if (type == "Consumable") return PurchaseKind::Consumable;
    if (type == "Non-Consumable") return PurchaseKind::NonConsumable;
    if (type == "Auto-Renewable Subscription" || type == "Non-Renewing Subscription") return PurchaseKind::Subscription;
    return std::nullopt;
}

// The text of the environment for the entitlement, or "" when it is not a known one.
std::string environment_name(const std::string& apple) {
    if (apple == "Production") return "production";
    if (apple == "Sandbox") return "sandbox";
    if (apple == "Xcode" || apple == "LocalTesting") return "test";
    return {};
}

// The id when it is only digits (a path segment that needs no escaping), else "".
std::string digits_only(const std::string& id) {
    if (id.empty() || id.size() > 40) return {};
    for (char c : id)
        if (c < '0' || c > '9') return {};
    return id;
}

class AppleChecker final : public StoreChecker {
public:
    AppleChecker() : seams_(apple_seams()) {
        if (seams_.pinnedRoot.empty()) seams_.pinnedRoot = apple_root_ca_g3_der();
        if (seams_.productionBase.empty()) seams_.productionBase = kProductionBase;
        if (seams_.sandboxBase.empty()) seams_.sandboxBase = kSandboxBase;
    }

    void set_environment(StoreEnvLookup env) override { env_ = std::move(env); }
    std::string store() const override { return "apple"; }

    Result<void> configure(const Json& section, const std::string& pointer) override {
        if (!section.is_object())
            return make_error(pointer + ": the section of the Apple checker must be an object.",
                              "Write \"apple\": {\"bundleId\": \"com.example.game\"} "
                              "(docs/platform/PLATFORM_VALIDATOR_STORES.md, \"Apple\").");
        static const std::vector<std::string> keys = {"enabled", "bundleId", "allowSandbox", "serverApi"};
        for (auto it = section.begin(); it != section.end(); ++it) {
            if (std::find(keys.begin(), keys.end(), it.key()) != keys.end()) continue;
            return make_error(pointer + "/" + it.key() + ": unknown key of the Apple checker.",
                              did_you_mean(it.key(), keys) + " The Apple checker has: " + join(keys, ", ") + ".");
        }
        if (const auto it = section.find("enabled"); it != section.end()) {
            if (!it->is_boolean())
                return make_error(
                    pointer + "/enabled: must be true or false, got " + it->dump() + ".",
                    "Write \"enabled\": false to switch the Apple store off without deleting its settings.");
            enabled_ = it->get<bool>();
        }
        if (const auto it = section.find("allowSandbox"); it != section.end()) {
            if (!it->is_boolean())
                return make_error(
                    pointer + "/allowSandbox: must be true or false, got " + it->dump() + ".",
                    "Write \"allowSandbox\": true on a validator used for TestFlight and sandbox testers; leave it off "
                    "for the one that serves the released app.");
            allowSandbox_ = it->get<bool>();
        }
        const auto bundle = section.find("bundleId");
        if (bundle == section.end()) {
            if (enabled_)
                return make_error(
                    pointer + "/bundleId: missing.",
                    "Write the app's bundle id (the \"bundleId\" of its StoreKit transactions), for example "
                    "\"bundleId\": \"com.example.game\". A receipt for another app is never accepted.");
        } else {
            const std::string text = bundle->is_string() ? bundle->get<std::string>() : std::string();
            const bool good =
                !text.empty() && text.size() <= 155 && std::all_of(text.begin(), text.end(), [](unsigned char c) {
                    return std::isalnum(c) || c == '.' || c == '-' || c == '_';
                });
            if (!good)
                return make_error(
                    pointer + "/bundleId: " + bundle->dump() + " is not a bundle id.",
                    "A bundle id is letters, digits, dots and hyphens, like \"com.example.game\" (App Store Connect, "
                    "App Information).");
            bundleId_ = text;
        }
        if (const auto it = section.find("serverApi"); it != section.end()) {
            if (auto r = configure_server_api(*it, pointer + "/serverApi"); !r.ok()) return r;
        }
        return {};
    }

    bool enabled() const override { return enabled_; }

    std::string describe() const override {
        if (!enabled_) return "Apple receipts are refused (the apple section says \"enabled\": false)";
        std::string text =
            "Apple App Store, bundle " + bundleId_ + ": StoreKit 2 receipts checked against Apple Root CA - G3";
        text += serverApi_ ? ", and each transaction asked of the App Store Server API (refunds and revocations)"
                           : "; no serverApi, so a refund after the purchase is not seen";
        if (allowSandbox_) text += "; sandbox purchases are accepted (not for a released app)";
        return text;
    }

    CheckOutcome check(const CheckContext& c) const override {
        if (!enabled_)
            return CheckOutcome::refused("store_disabled", "The Apple store is switched off on this validator.",
                                         "Set \"enabled\": true in the \"apple\" section of validator.json.");
        if (c.receipt.empty())
            return CheckOutcome::refused("invalid_receipt", "The purchase request has no receipt.",
                                         "Send the StoreKit 2 signedTransaction (`jwsRepresentation`) as the receipt.");
        Verified offline = verify_apple_jws(seams_.pinnedRoot, c.receipt, c.nowMs, "receipt");
        if (!offline.ok) return refused_from(offline.refusal);
        auto transaction = read_transaction(offline.payload);
        if (!transaction)
            return CheckOutcome::refused("invalid_receipt",
                                         "The receipt is damaged: " + transaction.error().message + ".",
                                         transaction.error().hint);
        if (auto why = judge(*transaction, c, "receipt")) return refused_from(*why);

        if (!serverApi_) return granted_from(*transaction, c);

        // The online check: the same transaction, from Apple's server.
        const std::string id = digits_only(c.transactionId);
        if (id.empty())
            return CheckOutcome::refused(
                "invalid_receipt", "The transaction id \"" + c.transactionId + "\" is not a number.",
                "An App Store transaction id is a number of up to 40 digits (`String(transaction.id)`).");
        Verified online = fetch_transaction(id, c);
        if (!online.ok) return refused_from(online.refusal);
        auto answer = read_transaction(online.payload);
        if (!answer)
            return CheckOutcome::refused(
                "store_bad_answer", "The App Store Server API's answer is damaged: " + answer.error().message + ".",
                "Try again later; if it stays, report it with the transaction id.", true, 503);
        if (answer->transactionId != transaction->transactionId || answer->productId != transaction->productId ||
            answer->bundleId != transaction->bundleId)
            return CheckOutcome::refused(
                "store_bad_answer",
                "The App Store Server API answered about another transaction than the receipt names.",
                "Try again later; if it stays, the receipt and Apple's records disagree and the purchase "
                "is not granted.",
                true, 503);
        if (auto why = judge(*answer, c, "App Store Server API answer")) return refused_from(*why);
        return granted_from(*answer, c);
    }

private:
    static CheckOutcome refused_from(const CheckRefusal& r) {
        return CheckOutcome::refused(r.code, r.message, r.hint, r.retryable, r.httpStatus);
    }

    // The refusals about what the (verified) payload says, in order: the first that applies.
    std::optional<CheckRefusal> judge(const Transaction& t, const CheckContext& c, const std::string& what) const {
        if (t.bundleId != bundleId_)
            return refusal(
                "bundle_mismatch",
                "The " + what + " is for the app \"" + t.bundleId + "\", this validator serves \"" + bundleId_ + "\".",
                "A purchase of another app cannot be granted here. Check the \"bundleId\" of the apple section against "
                "the app's bundle id.");
        if (t.transactionId != c.transactionId)
            return refusal(
                "transaction_mismatch",
                "The " + what + " is for the transaction \"" + t.transactionId + "\", not \"" + c.transactionId + "\".",
                "Send the receipt (`jwsRepresentation`) of the transaction you name: the game's transactionId is "
                "`String(transaction.id)`.",
                false, 409);
        if (t.productId != c.storeProductId)
            return refusal(
                "product_mismatch",
                "The " + what + " is for the product \"" + t.productId + "\", the game asked for \"" +
                    c.storeProductId + "\".",
                "Check the storeIds of the product in factoria.json platform.products against the product id in App "
                "Store Connect.");
        const std::string environment = environment_name(t.environment);
        if (environment.empty())
            return refusal("environment_not_allowed",
                           "The " + what + " names the environment \"" + t.environment +
                               "\", which this validator does not know.",
                           "StoreKit 2 environments are Production, Sandbox and Xcode.");
        if (environment != "production" && !allowSandbox_)
            return refusal(
                "environment_not_allowed",
                "The " + what + " is from the " + t.environment +
                    " environment, and this validator accepts production purchases only.",
                "A sandbox or TestFlight purchase costs nothing. To accept it on a validator used for testing, set "
                "\"allowSandbox\": true in the apple section (never on the one that serves the released app).");
        if (t.revocationDateMs)
            return refusal(
                "purchase_revoked",
                "Apple revoked this purchase (a refund or a family-sharing change" +
                    (t.revocationReason >= 0 ? ", reason " + std::to_string(t.revocationReason) : std::string()) + ").",
                "A revoked purchase is not granted again. If the player was refunded, take the item back.");
        if (!kind_of_apple_type(t.type))
            return refusal(
                "unsupported_product_type",
                "The " + what + " is of the type \"" + t.type + "\", which this validator does not know.",
                "Supported types: Consumable, Non-Consumable, Auto-Renewable Subscription, Non-Renewing Subscription.");
        if (t.signedDateMs > c.nowMs + kSignedDateSkewMs)
            return refusal("receipt_from_future",
                           "The " + what + " was signed in the future (signedDate " + std::to_string(t.signedDateMs) +
                               ", the server's clock says " + std::to_string(c.nowMs) + ").",
                           "The validator's clock is behind (check NTP on the server) or the receipt is forged.");
        if (kind_of_apple_type(t.type) == PurchaseKind::Subscription) {
            if (!t.expiresDateMs)
                return refusal("invalid_receipt", "The " + what + " is a subscription with no expiresDate.",
                               "The receipt is damaged.");
            if (*t.expiresDateMs <= c.nowMs)
                return refusal(
                    "subscription_expired",
                    "The subscription ended at " + std::to_string(*t.expiresDateMs) + " (UTC ms), before now.",
                    "Ask the player to renew; a renewed subscription is a new transaction with a new receipt.");
        }
        return std::nullopt;
    }

    CheckOutcome granted_from(const Transaction& t, const CheckContext& c) const {
        CheckedPurchase p;
        p.store = "apple";
        p.productId = t.productId;
        p.transactionId =
            c.transactionId;  // the CONTRACT of validator_checker.h: the id the game sent, equal to the receipt's
        p.kind = *kind_of_apple_type(t.type);
        p.quantity = static_cast<int>(std::min<std::int64_t>(t.quantity, 1000000));
        if (p.kind == PurchaseKind::Subscription) p.expiresAtMs = t.expiresDateMs;
        p.environment = environment_name(t.environment);
        return CheckOutcome::granted(std::move(p));
    }

    Result<void> configure_server_api(const Json& section, const std::string& pointer) {
        if (!section.is_object())
            return make_error(
                pointer + ": must be an object.",
                "Write \"serverApi\": {\"issuerId\": \"<UUID>\", \"keyId\": \"<10 characters>\", \"privateKeyEnv\": "
                "\"APPLE_IAP_KEY\"} (App Store Connect, Users and Access, Integrations, In-App Purchase).");
        static const std::vector<std::string> keys = {"issuerId", "keyId", "privateKeyEnv"};
        for (auto it = section.begin(); it != section.end(); ++it) {
            if (std::find(keys.begin(), keys.end(), it.key()) != keys.end()) continue;
            return make_error(pointer + "/" + it.key() + ": unknown key of serverApi.",
                              did_you_mean(it.key(), keys) + " serverApi has: " + join(keys, ", ") + ".");
        }
        auto text = [&](const char* key, std::string& out) -> Result<void> {
            const auto it = section.find(key);
            if (it == section.end() || !it->is_string() || it->get<std::string>().empty())
                return make_error(pointer + "/" + key + ": missing or not a text.",
                                  std::string("Write \"") + key +
                                      "\" as in App Store Connect (Users and Access, Integrations, "
                                      "In-App Purchase): the issuer id is a UUID, the key id has 10 characters.");
            out = it->get<std::string>();
            return {};
        };
        if (auto r = text("issuerId", issuerId_); !r.ok()) return r;
        if (auto r = text("keyId", keyId_); !r.ok()) return r;
        if (auto r = text("privateKeyEnv", privateKeyEnv_); !r.ok()) return r;
        if (!std::all_of(issuerId_.begin(), issuerId_.end(),
                         [](unsigned char c) { return std::isxdigit(c) || c == '-'; }) ||
            issuerId_.size() > 64)
            return make_error(
                pointer + "/issuerId: \"" + issuerId_ + "\" is not an issuer id.",
                "It is the UUID shown above the keys in App Store Connect, like 57246542-96fe-1a63-e053-0824d011072a.");
        if (!std::all_of(keyId_.begin(), keyId_.end(), [](unsigned char c) { return std::isalnum(c); }) ||
            keyId_.size() > 32)
            return make_error(pointer + "/keyId: \"" + keyId_ + "\" is not a key id.",
                              "It is the 10 letters and digits in the key's row in App Store Connect (the file is "
                              "AuthKey_<keyId>.p8).");
        if (privateKeyEnv_.rfind("-----", 0) == 0 || privateKeyEnv_.find(' ') != std::string::npos ||
            !std::all_of(privateKeyEnv_.begin(), privateKeyEnv_.end(),
                         [](unsigned char c) { return std::isalnum(c) || c == '_'; }))
            return make_error(
                pointer + "/privateKeyEnv: is the NAME of an environment variable, not the key.",
                "Put the .p8 file's text in the server's environment (for example APPLE_IAP_KEY) and write "
                "\"privateKeyEnv\": \"APPLE_IAP_KEY\". The key never goes into validator.json.");
        if (!enabled_) return {};  // switched off: the key is not needed (nor read)
        std::string pem = read_environment(privateKeyEnv_);
        struct Wipe {
            std::string& s;
            ~Wipe() { crypto::secure_zero(s.data(), s.size()); }
        } wipe{pem};
        if (pem.empty())
            return make_error(pointer + "/privateKeyEnv: the environment variable " + privateKeyEnv_ + " is not set.",
                              "Set " + privateKeyEnv_ + " to the text of AuthKey_" + keyId_ +
                                  ".p8 (the lines between BEGIN PRIVATE KEY "
                                  "and END PRIVATE KEY) in the validator's environment, or remove \"serverApi\" to "
                                  "check receipts offline only.");
        // An EnvironmentFile, a .env file or a hosting panel keeps a multi-line value on ONE line, with a literal backslash and n
        // between the lines: put the line breaks back.
        if (pem.find('\n') == std::string::npos && pem.find("\\n") != std::string::npos) {
            std::string fixed;
            fixed.reserve(pem.size());
            for (std::size_t i = 0; i < pem.size(); ++i) {
                if (pem[i] == '\\' && i + 1 < pem.size() && pem[i + 1] == 'n') {
                    fixed += '\n';
                    ++i;
                } else {
                    fixed += pem[i];
                }
            }
            crypto::secure_zero(pem.data(), pem.size());
            pem = std::move(fixed);
        }
        // A .env file or a hosting panel often keeps the value in quotes: "-----BEGIN ...-----\n...". Take one pair
        // off.
        if (pem.size() >= 2 && (pem.front() == '"' || pem.front() == '\'') && pem.back() == pem.front()) {
            std::string unquoted = pem.substr(1, pem.size() - 2);
            crypto::secure_zero(pem.data(), pem.size());
            pem = std::move(unquoted);
        }
        auto key = ec_private_key_from_pem(pem);
        if (!key)
            return make_error(pointer + "/privateKeyEnv: the key in " + privateKeyEnv_ +
                                  " cannot be used: " + key.error().message,
                              key.error().hint + " It must be the .p8 file of an App Store Connect In-App Purchase "
                                                 "key, as text (a value written on one "
                                                 "line with \\n between the lines, or inside one pair of quotes, "
                                                 "is accepted too).");
        serverApi_ = std::make_shared<EcPrivateKey>(std::move(*key));
        return {};
    }

    std::string read_environment(const std::string& name) const {
        return env_ ? env_(name) : system_export_env()(name);
    }

    // Sends one request and waits for the answer (the answer comes on another thread; the wait is a safety net far
    // above a normal request).
    HttpResponse send(HttpRequest request) const {
        if (seams_.http) return seams_.http(request);
#if defined(_WIN32)
        std::unique_ptr<HttpClient> client = make_system_http_client();
#else
        std::unique_ptr<HttpClient> client =
            make_curl_http_client();  // thread safe; NSURLSession on macOS is for the game thread
#endif
        HttpResponse out;
        if (!client->available()) {
            out.error = "the validator cannot send HTTPS requests: " + client->unavailable_reason();
            out.hint = "Install libcurl (libcurl4 on Debian and Ubuntu) on the validator's machine.";
            return out;
        }
        const double wait = request.timeoutSec + 10.0;
        auto promise = std::make_shared<std::promise<HttpResponse>>();
        std::future<HttpResponse> answer = promise->get_future();
        client->send(std::move(request), [promise](HttpResponse r) { promise->set_value(std::move(r)); });
        if (answer.wait_for(std::chrono::milliseconds(static_cast<long long>(wait * 1000))) !=
            std::future_status::ready) {
            out.error = "no answer from the App Store Server API";
            out.timedOut = true;
            return out;
        }
        return answer.get();
    }

    // GET /inApps/v1/transactions/{id}: production first, then the sandbox when Apple says it does not know the transaction and the
    // section allows sandbox purchases. The answer's signedTransactionInfo is verified like the receipt.
    Verified fetch_transaction(const std::string& id, const CheckContext& c) const {
        std::vector<std::string> bases = {seams_.productionBase};
        if (allowSandbox_) bases.push_back(seams_.sandboxBase);
        for (std::size_t i = 0; i < bases.size(); ++i) {
            const std::int64_t iat = c.nowMs / 1000;
            Json claims = Json::object({{"iss", issuerId_},
                                        {"iat", iat},
                                        {"exp", iat + 20 * 60},
                                        {"aud", "appstoreconnect-v1"},
                                        {"bid", bundleId_}});
            auto token = jwt_sign_es256(*serverApi_, claims.dump(), keyId_);
            if (!token)
                return failed(refusal(
                    "store_unavailable",
                    "The validator could not sign its App Store Server API token: " + token.error().message,
                    "Check the key in " + privateKeyEnv_ + " (an In-App Purchase key, .p8) and the keyId.", true, 503));
            HttpRequest request;
            request.method = "GET";
            request.url = bases[i] + "/inApps/v1/transactions/" + id;
            request.headers = {{"Authorization", "Bearer " + *token}, {"Accept", "application/json"}};
            request.timeoutSec = kServerApiTimeoutSec;
            request.maxResponseBytes = kServerApiMaxBytes;
            const HttpResponse response = send(std::move(request));
            if (!response.ok)
                return failed(
                    refusal("store_unreachable", "The App Store Server API did not answer: " + response.error + ".",
                            "Try again later; the game keeps the purchase unfinished. " + response.hint, true, 503));
            Json body = parse_json_lenient(response.body);
            if (response.status == 200) {
                const auto signedInfo = body.is_object() ? body.find("signedTransactionInfo") : body.end();
                if (!body.is_object() || signedInfo == body.end() || !signedInfo->is_string())
                    return failed(refusal("store_bad_answer",
                                          "The App Store Server API's answer has no signedTransactionInfo.",
                                          "Try again later; if it stays, report it.", true, 503));
                return verify_apple_jws(seams_.pinnedRoot, signedInfo->get<std::string>(), c.nowMs,
                                        "App Store Server API answer");
            }
            std::int64_t errorCode = 0;
            if (body.is_object()) read_integer(body, "errorCode", errorCode);
            std::string errorMessage;
            if (body.is_object())
                if (const auto m = body.find("errorMessage"); m != body.end() && m->is_string())
                    errorMessage = m->get<std::string>();
            if (response.status == 404 && errorCode == kAppleTransactionNotFound) {
                if (i + 1 < bases.size()) continue;  // not in production: the sandbox is next
                return failed(refusal(
                    "transaction_not_found",
                    "Apple has no transaction " + id + " for this app" +
                        (allowSandbox_ ? " in production or in the sandbox" : " in production") + " (error 4040010).",
                    allowSandbox_
                        ? "The receipt is signed by Apple but the server API does not know it: the serverApi "
                          "key may belong to another team than the app, or the purchase is too recent or too old."
                        : "If this is a sandbox or TestFlight purchase, set \"allowSandbox\": true in the "
                          "apple section of a validator used for testing."));
            }
            if (response.status == 401)
                return failed(refusal(
                    "store_unauthorized", "Apple rejected the validator's App Store Server API key (HTTP 401).",
                    "Check issuerId, keyId and the .p8 in " + privateKeyEnv_ +
                        " (an In-App Purchase key of the app's team) and that the server's clock is right. The game "
                        "keeps the purchase unfinished until this is fixed.",
                    true, 503));
            if (response.status == 429 || response.status >= 500)
                return failed(
                    refusal("store_unavailable",
                            "The App Store Server API is busy or down (HTTP " + std::to_string(response.status) + ").",
                            "Try again later; the game keeps the purchase unfinished.", true, 503));
            return failed(
                refusal("store_rejected",
                        "The App Store Server API refused the request (HTTP " + std::to_string(response.status) +
                            (errorCode ? ", error " + std::to_string(errorCode) : std::string()) +
                            (errorMessage.empty() ? std::string() : ": " + errorMessage) + ").",
                        "See https://developer.apple.com/documentation/appstoreserverapi/error_codes for the code."));
        }
        return failed(refusal("transaction_not_found", "Apple has no transaction " + id + ".", ""));
    }

    AppleSeams seams_;
    StoreEnvLookup
        env_;  // where the .p8 key is read from (the server's ValidatorOptions::env); empty: the process environment
    bool enabled_ = true;
    bool allowSandbox_ = false;
    std::string bundleId_;
    std::string issuerId_, keyId_, privateKeyEnv_;
    std::shared_ptr<const EcPrivateKey> serverApi_;  // null: offline checks only
};

// The AppTransaction's own fields (JWSAppTransactionDecodedPayload). A field that is present with the wrong type is an error: the
// payload is signed, so a wrong type is a document the validator does not understand, never a guess.
const AppleDocument kAppTransactionDocument = {
    "receiptCreationDate", "signed AppTransaction",
    "`jwsRepresentation` of the verified result that `AppTransaction.shared` returns",
    "a JSON object with bundleId and receiptType"};

AppleProofError proof_error(std::string code, std::string message, std::string hint) {
    return AppleProofError{std::move(code), std::move(message), std::move(hint)};
}

AppleProofError proof_error_of(const CheckRefusal& r) { return proof_error(r.code, r.message, r.hint); }

}  // namespace

AppleProof<AppTransactionInfo> verify_app_transaction(std::string_view signedAppTransaction, std::int64_t nowMs,
                                                      const crypto::Bytes& root) {
    const crypto::Bytes& pinned =
        !root.empty() ? root : (!apple_seams().pinnedRoot.empty() ? apple_seams().pinnedRoot : apple_root_ca_g3_der());
    Verified verified = verify_apple_jws(pinned, signedAppTransaction, nowMs, "token", kAppTransactionDocument);
    if (!verified.ok) return proof_error_of(verified.refusal);
    const Json& payload = verified.payload;

    AppTransactionInfo info;
    // A text field: left empty when the payload has none, an error when it is not text.
    auto text = [&](const char* key, std::string& out) -> std::optional<AppleProofError> {
        const auto it = payload.find(key);
        if (it == payload.end() || it->is_null()) return std::nullopt;
        if (!it->is_string())
            return proof_error("invalid_receipt", std::string("The AppTransaction's ") + key + " is not text.",
                               "Send the AppTransaction JWS the App Store gave the game, unchanged.");
        out = it->get<std::string>();
        return std::nullopt;
    };
    // A whole-number field: left empty when the payload has none, an error when it is not a whole number.
    auto whole = [&](const char* key, std::optional<std::int64_t>& out) -> std::optional<AppleProofError> {
        const auto it = payload.find(key);
        if (it == payload.end() || it->is_null()) return std::nullopt;
        if (!fits_int64(*it))
            return proof_error("invalid_receipt",
                               std::string("The AppTransaction's ") + key + " is not a whole number that fits 64 bits.",
                               "Apple's dates are whole milliseconds since 1970 (UTC) and its ids are whole numbers.");
        out = it->get<std::int64_t>();
        return std::nullopt;
    };
    if (auto e = text("bundleId", info.bundleId)) return *e;
    if (info.bundleId.empty())
        return proof_error("invalid_receipt", "The AppTransaction has no \"bundleId\".",
                           "A signed AppTransaction always names the app it is for; this token is not one.");
    // The environment is `receiptType` in the JWS (the Swift API calls it `environment`); an older payload may say `environment`.
    if (auto e = text("receiptType", info.appleEnvironment)) return *e;
    if (info.appleEnvironment.empty())
        if (auto e = text("environment", info.appleEnvironment)) return *e;
    if (info.appleEnvironment.empty())
        return proof_error(
            "invalid_receipt", "The AppTransaction names no environment (\"receiptType\").",
            "A signed AppTransaction says Production, Sandbox, Xcode or LocalTesting; this token is not one.");
    info.environment = environment_name(info.appleEnvironment);
    if (info.environment.empty())
        return proof_error("environment_not_allowed",
                           "The AppTransaction names the environment \"" + info.appleEnvironment +
                               "\", which this validator does not know.",
                           "StoreKit 2 environments are Production, Sandbox, Xcode and LocalTesting.");
    if (auto e = text("originalApplicationVersion", info.originalApplicationVersion)) return *e;
    if (auto e = whole("appAppleId", info.appAppleId)) return *e;
    if (auto e = whole("originalPurchaseDate", info.originalPurchaseDateMs)) return *e;
    if (auto e = whole("preorderDate", info.preorderDateMs)) return *e;
    std::optional<std::int64_t> created;
    if (auto e = whole("receiptCreationDate", created)) return *e;
    if (created) info.receiptCreationDateMs = *created;
    if (info.receiptCreationDateMs > nowMs + kSignedDateSkewMs)
        return proof_error("receipt_from_future",
                           "The AppTransaction was signed in the future (receiptCreationDate " +
                               std::to_string(info.receiptCreationDateMs) + ", the server's clock says " +
                               std::to_string(nowMs) + ").",
                           "The validator's clock is behind (check NTP on the server) or the token is forged.");
    return info;
}

std::optional<AppleProofError> app_transaction_ownership(const AppTransactionInfo& info, const std::string& bundleId,
                                                         bool allowSandbox) {
    if (info.bundleId != bundleId)
        return proof_error("bundle_mismatch",
                           "The AppTransaction is for the app \"" + info.bundleId + "\", this validator serves \"" +
                               bundleId + "\".",
                           "An install of another app does not own this one. Check the \"bundleId\" of the apple "
                           "section against the app's "
                           "bundle id.");
    if (info.environment != "production" && !allowSandbox)
        return proof_error(
            "environment_not_allowed",
            "The AppTransaction is from the " + info.appleEnvironment +
                " environment, and this validator accepts production installs only.",
            "A TestFlight, sandbox or Xcode install costs nothing. To accept it on a validator used for testing, set "
            "\"allowSandbox\": true in the apple section (never on the one that serves the released app).");
    return std::nullopt;
}

AppleSeams& apple_seams() {
    static AppleSeams seams;
    return seams;
}

const crypto::Bytes& apple_root_ca_g3_der() {
    static const crypto::Bytes der = unhex(kAppleRootCaG3Hex);
    return der;
}

void register_apple_checker(ValidatorCheckers& checkers) {
    checkers.add_factory("apple", [] { return std::make_unique<AppleChecker>(); });
}

}  // namespace fa
