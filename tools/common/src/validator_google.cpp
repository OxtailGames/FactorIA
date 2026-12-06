// The `google` store checker of the purchase validator: decides whether a Google Play purchase is real.
//
// TWO CHECKS, either or both (the "google" section of validator.json, docs/platform/PLATFORM_VALIDATOR_STORES.md, "Google Play"):
//
//   Offline  the receipt the game's Google Play plugin sends is {"signedData": "<the purchase JSON>", "signature": "<base64>"};
//            the signature (SHA1withRSA) is verified with the app's licence key (Play Console > Monetize with Play >
//            Monetization setup), and the JSON must name this package, this product and this purchase token. It proves the
//            receipt is Google's, unchanged. It cannot know what happened after: a refund, a cancelled or expired subscription,
//            a token that was already consumed.
//   Online   the validator asks Google's Developer API (purchases.products.get or purchases.subscriptionsv2.get) about the
//            purchase token, with an OAuth2 access token it gets for a service account (a JWT signed RS256, exchanged at the
//            token endpoint; the service account's JSON comes from an environment variable, never from validator.json). It
//            says the state NOW: purchased, pending, cancelled or refunded, consumed, a subscription's expiry.
//
// With both, the offline check runs first (a forged receipt costs no call) and the online answer decides.
//
// THE TRANSACTION ID is the purchase token: that is what the game's plugin sends as `transactionId` (it is unique per purchase and
// is the key of the Developer API). The order id is not used: a subscription's renewals get new order ids but keep the token. The
// checker returns the id the game sent, as the CONTRACT of validator_checker.h asks, after checking that the signed receipt names it.
//
// Thread safety: checks run on several worker threads. The settings never change after configure(); the cached access token is
// in the shared GoogleApiClient (validator_google_auth.h), which keeps it behind its own mutexes.
#include <algorithm>
#include <cctype>
#include <cstdint>
#include <map>
#include <memory>
#include <mutex>
#include <optional>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/crypto.h"
#include "fa/core/log.h"
#include "fa/core/pubkey.h"
#include "fa/core/strings.h"
#include "fa/tooling/export_settings.h"
#include "fa/tooling/rsa_sign.h"
#include "fa/tooling/validator_checker.h"
#include "fa/tooling/validator_google.h"
#include "validator_google_auth.h"

namespace fa {

namespace {

constexpr const char* kScope = "https://www.googleapis.com/auth/androidpublisher";
constexpr std::int64_t kGraceGrantMs = 24LL * 3600 * 1000;
constexpr long long kMaxQuantity = 100000;
constexpr std::int64_t kExpiredMemoryMs = 5000;     // an expired subscription's refusal is answered again for this long
constexpr std::size_t kExpiredMemoryEntries = 256;  // ... for at most this many purchase tokens

std::mutex& hooks_mutex() {
    static std::mutex m;
    return m;
}
GoogleCheckerHooks& hooks_storage() {
    static GoogleCheckerHooks h;
    return h;
}

using google_detail::integer_of;
using google_detail::shorten;
using google_detail::string_of;
using google_detail::url_encode;
using google_detail::valid_env_name;
using google_detail::valid_package_name;

int clamp_quantity(long long q) { return static_cast<int>(std::clamp<long long>(q, 1, kMaxQuantity)); }

// "2026-01-31T23:59:59.123Z" (or with a +hh:mm offset) as UTC milliseconds.
std::optional<std::int64_t> parse_rfc3339_ms(const std::string& t) {
    if (t.size() < 20) return std::nullopt;
    auto number = [&](std::size_t at, std::size_t count) {
        int v = 0;
        for (std::size_t i = at; i < at + count; ++i) {
            if (i >= t.size() || t[i] < '0' || t[i] > '9') return -1;
            v = v * 10 + (t[i] - '0');
        }
        return v;
    };
    if (t[4] != '-' || t[7] != '-' || (t[10] != 'T' && t[10] != 't' && t[10] != ' ') || t[13] != ':' || t[16] != ':')
        return std::nullopt;
    const int year = number(0, 4), month = number(5, 2), day = number(8, 2), hour = number(11, 2),
              minute = number(14, 2), second = number(17, 2);
    static const int daysIn[] = {31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31};
    const bool leap = (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;
    if (year < 1970 || month < 1 || month > 12 || day < 1 || day > daysIn[month - 1] + (month == 2 && leap ? 1 : 0) ||
        hour < 0 || hour > 23 || minute < 0 || minute > 59 || second < 0 || second > 60)
        return std::nullopt;
    std::size_t i = 19;
    std::int64_t millis = 0;
    if (t[i] == '.') {
        ++i;
        int digits = 0;
        while (i < t.size() && t[i] >= '0' && t[i] <= '9') {
            if (digits < 3) millis = millis * 10 + (t[i] - '0');
            ++digits;
            ++i;
        }
        if (digits == 0) return std::nullopt;
        for (int d = digits; d < 3; ++d) millis *= 10;
    }
    std::int64_t offsetSec = 0;
    bool zone = false;  // a time with no Z and no offset is not an instant
    if (i < t.size() && (t[i] == 'Z' || t[i] == 'z')) {
        zone = true;
        ++i;
    } else if (i + 6 == t.size() && (t[i] == '+' || t[i] == '-') && t[i + 3] == ':') {
        const int oh = number(i + 1, 2), om = number(i + 4, 2);
        if (oh < 0 || om < 0 || oh > 23 || om > 59) return std::nullopt;
        offsetSec = (t[i] == '+' ? 1 : -1) * (oh * 3600 + om * 60);
        zone = true;
        i = t.size();
    }
    if (!zone || i != t.size()) return std::nullopt;
    return (crypto::unix_time_utc(year, month, day, hour, minute, second) - offsetSec) * 1000 + millis;
}

CheckOutcome refuse(std::string code, std::string message, std::string hint, bool retryable = false,
                    int httpStatus = 403) {
    return CheckOutcome::refused(std::move(code), std::move(message), std::move(hint), retryable, httpStatus);
}

class GoogleChecker final : public StoreChecker {
public:
    GoogleChecker() : hooks_(google_checker_hooks()) {}

    std::string store() const override { return "google"; }
    void set_environment(StoreEnvLookup env) override { env_ = std::move(env); }

    Result<void> configure(const Json& section, const std::string& pointer) override {
        if (!section.is_object())
            return make_error(
                pointer + ": the section of the Google Play checker must be an object.",
                "Write \"google\": {\"packageName\": \"com.example.game\", \"licenseKey\": \"<base64>\"}.");
        static const std::vector<std::string> keys = {"enabled", "packageName", "licenseKey", "developerApi"};
        for (auto it = section.begin(); it != section.end(); ++it) {
            if (std::find(keys.begin(), keys.end(), it.key()) != keys.end()) continue;
            return make_error(pointer + "/" + it.key() + ": unknown key of the Google Play checker.",
                              did_you_mean(it.key(), keys) +
                                  " The settings are enabled, packageName, licenseKey and "
                                  "developerApi (docs/platform/PLATFORM_VALIDATOR_STORES.md, \"Google Play\").");
        }
        if (const auto it = section.find("enabled"); it != section.end()) {
            if (!it->is_boolean())
                return make_error(pointer + "/enabled: must be true or false, got " + shorten(it->dump()) + ".",
                                  "Write \"enabled\": false to keep the section but refuse Google Play purchases.");
            enabled_ = it->get<bool>();
        }
        if (const auto it = section.find("packageName"); it != section.end()) {
            if (!it->is_string() || !valid_package_name(it->get<std::string>()))
                return make_error(pointer + "/packageName: must be the app's package name, got " + shorten(it->dump()) +
                                      ".",
                                  "Write the application id of the Android build, such as \"com.example.game\" "
                                  "(Play Console > the app's page).");
            package_ = it->get<std::string>();
        }
        if (const auto it = section.find("licenseKey"); it != section.end()) {
            if (!it->is_string())
                return make_error(pointer + "/licenseKey: must be the licence key as text, got " + shorten(it->dump()) +
                                      ".",
                                  "Copy the \"Base64-encoded RSA public key\" of Play Console > Monetize with Play > "
                                  "Monetization setup.");
            auto key = read_licence_key(it->get<std::string>(), pointer + "/licenseKey");
            if (!key.ok()) return key.error();
            licence_ = std::move(*key);
        }
        if (const auto it = section.find("developerApi"); it != section.end()) {
            if (auto r = read_developer_api(*it, pointer + "/developerApi"); !r.ok()) return r.error();
        }
        if (!enabled_) return {};
        if (package_.empty())
            return make_error(
                pointer + "/packageName: missing.",
                "Write the app's package name (\"com.example.game\"): purchases of another app are refused.");
        if (!licence_ && !account_)
            return make_error(
                pointer + ": neither \"licenseKey\" nor \"developerApi\" is set, so nothing could check a purchase.",
                "Add \"licenseKey\" (checks Google's signature of the receipt), \"developerApi\" (asks Google about "
                "the "
                "purchase) or both (docs/platform/PLATFORM_VALIDATOR_STORES.md, \"Google Play\").");
        return {};
    }

    bool enabled() const override { return enabled_; }

    std::string describe() const override {
        if (!enabled_) return "Google Play purchases are refused (the section says \"enabled\": false)";
        std::string how;
        if (licence_ && account_)
            how = "the receipt's signature (licence key) and the Developer API, which decides";
        else if (account_)
            how = "the Developer API (service account in $" + account_->envName + ")";
        else
            how = "the receipt's signature with the licence key only (no refunds, cancellations or expiry)";
        return "Google Play purchases of " + package_ + " are checked with " + how;
    }

    CheckOutcome check(const CheckContext& c) const override {
        if (!enabled_)
            return refuse("store_disabled", "Google Play is switched off on this validator.",
                          "Set \"enabled\": true in the \"google\" section of validator.json.");
        // What the game says the product is (c.productType) is a hint a patched client can change, so nothing depends on it:
        // a signed receipt that has "autoRenewing" is a subscription's, and online Google's own answer says what the
        // purchase is (the hint only picks which question to ask first).
        PurchaseKind kind = purchase_kind_from_name(c.productType).value_or(PurchaseKind::Consumable);
        const std::string& productId = c.storeProductId.empty() ? c.productId : c.storeProductId;

        // Offline first (when there is a licence key): a forged or altered receipt never costs a call to Google.
        std::optional<CheckOutcome> offline;
        bool receiptSaysSubscription = false;
        if (licence_) {
            offline = check_receipt(c, productId, kind, receiptSaysSubscription);
            if (!offline->ok()) return *offline;
            if (receiptSaysSubscription) kind = PurchaseKind::Subscription;
        }
        if (account_) return check_online(c, productId, kind, receiptSaysSubscription);
        if (kind == PurchaseKind::Subscription)
            return refuse("developer_api_required",
                          "A subscription cannot be checked from its receipt alone: the signed receipt says nothing "
                          "about renewals, cancellations or when the period ends.",
                          "Add \"developerApi\": {\"serviceAccountEnv\": \"<variable>\"} to the \"google\" section of "
                          "validator.json (docs/platform/PLATFORM_VALIDATOR_STORES.md, \"Google Play\").");
        return *offline;  // configure() guarantees a licence key when there is no service account
    }

private:
    CheckOutcome unavailable(const std::string& detail, const std::string& operatorHint = std::string()) const {
        const CheckRefusal r = api_->unavailable(detail, operatorHint);
        return CheckOutcome::refused(r.code, r.message, r.hint, r.retryable, r.httpStatus);
    }
    static CheckOutcome outcome_of(CheckRefusal r) {
        return CheckOutcome::refused(std::move(r.code), std::move(r.message), std::move(r.hint), r.retryable,
                                     r.httpStatus);
    }

    // ---- configuration -------------------------------------------------------------------------------------------------

    static Result<crypto::PublicKey> read_licence_key(const std::string& text, const std::string& where) {
        std::string compact;
        for (const char c : text)
            if (c != ' ' && c != '\n' && c != '\r' && c != '\t') compact += c;
        if (compact.empty() || compact.size() > 4096)
            return make_error(where + ": " + (compact.empty() ? "is empty." : "is too long to be a licence key."),
                              "Copy the \"Base64-encoded RSA public key\" of Play Console > Monetize with Play > "
                              "Monetization setup.");
        Result<crypto::PublicKey> key = make_error("unset");
        if (compact.rfind("-----BEGIN", 0) == 0) {
            key = crypto::public_key_from_pem(text);
        } else {
            auto der = crypto::base64_decode_strict(compact);
            if (!der.ok())
                return make_error(
                    where + ": is not base64 text: " + der.error().message,
                    "Paste the licence key exactly as Play Console shows it (letters, digits, + / and =).");
            key = crypto::public_key_from_spki(*der);
        }
        if (!key.ok())
            return make_error(
                where + ": is not a usable public key: " + key.error().message,
                "Use the licence key of the app (Play Console > Monetize with Play > Monetization setup), "
                "not an upload key or a service account key.");
        if (key->kind != crypto::KeyKind::Rsa)
            return make_error(
                where + ": is not an RSA key; Google Play signs purchases with RSA.",
                "Use the licence key of the app (Play Console > Monetize with Play > Monetization setup).");
        return key;
    }

    Result<void> read_developer_api(const Json& api, const std::string& where) {
        if (!api.is_object())
            return make_error(where + ": must be an object.",
                              "Write \"developerApi\": {\"serviceAccountEnv\": \"GOOGLE_PLAY_SERVICE_ACCOUNT\"}.");
        static const std::vector<std::string> keys = {"serviceAccountEnv"};
        for (auto it = api.begin(); it != api.end(); ++it)
            if (it.key() != "serviceAccountEnv")
                return make_error(where + "/" + it.key() + ": unknown key of developerApi.",
                                  did_you_mean(it.key(), keys) + " It has one setting: \"serviceAccountEnv\".");
        const auto nameIt = api.find("serviceAccountEnv");
        if (nameIt == api.end())
            return make_error(
                where + "/serviceAccountEnv: missing.",
                "Name the environment variable that holds the service account's JSON key (never put the key "
                "in validator.json).");
        if (!nameIt->is_string() || !valid_env_name(nameIt->get<std::string>()))
            return make_error(
                where + "/serviceAccountEnv: must be the NAME of an environment variable (letters, digits "
                        "and _), not its value.",
                "Write the name, such as \"GOOGLE_PLAY_SERVICE_ACCOUNT\", not the key itself: the key goes "
                "in that variable.");
        if (!enabled_) return {};  // a switched-off section needs no secret
        auto account = read_google_service_account(nameIt->get<std::string>(), env_, where + "/serviceAccountEnv");
        if (!account.ok()) return account.error();
        account_ = *account;
        api_ = std::make_unique<GoogleApiClient>(account_, kScope, hooks_, "Google Play checker");
        return {};
    }

    // ---- the receipt: offline ------------------------------------------------------------------------------------------

    CheckOutcome check_receipt(const CheckContext& c, const std::string& productId, PurchaseKind kind,
                               bool& isSubscription) const {
        if (c.receipt.empty())
            return refuse(
                "invalid_receipt", "The purchase came without a receipt.",
                "Send the receipt the Google Play plugin returned: {\"signedData\": ..., \"signature\": ...}.");
        const Json receipt = parse_json_lenient(c.receipt);
        const auto signedData = string_of(receipt, "signedData");
        const auto signature = string_of(receipt, "signature");
        if (!signedData || !signature || signedData->empty() || signature->empty())
            return refuse("invalid_receipt",
                          "The receipt is not {\"signedData\": \"<purchase JSON>\", \"signature\": \"<base64>\"}.",
                          "Send the receipt of the Google Play plugin (purchases.buy / restore) unchanged.");
        auto sig = crypto::base64_decode_strict(*signature);
        if (!sig.ok())
            return refuse("invalid_receipt", "The receipt's signature is not base64 text.",
                          "Send the receipt of the Google Play plugin unchanged.");
        const crypto::ByteView message(reinterpret_cast<const std::uint8_t*>(signedData->data()), signedData->size());
        if (auto verified = crypto::rsa_pkcs1_verify(*licence_, crypto::HashAlg::Sha1, message, *sig); !verified.ok())
            return refuse("invalid_signature", "The receipt's signature does not match the app's licence key.",
                          "The receipt was altered, or it is not from this app: check \"licenseKey\" in validator.json "
                          "against Play Console > Monetize with Play > Monetization setup.");

        const Json purchase = parse_json_lenient(*signedData);
        if (!purchase.is_object())
            return refuse("invalid_receipt", "The signed purchase is not a JSON object.",
                          "Send the receipt of the Google Play plugin unchanged.");
        const auto package = string_of(purchase, "packageName");
        if (!package || *package != package_)
            return refuse("package_mismatch",
                          "The receipt is for the app \"" + shorten(package.value_or("")) +
                              "\", this validator checks \"" + package_ + "\".",
                          "A purchase of another app is never granted; check \"packageName\" in validator.json.");
        std::vector<std::string> products;
        if (const auto one = string_of(purchase, "productId")) products.push_back(*one);
        if (const auto it = purchase.find("productIds"); it != purchase.end() && it->is_array())
            for (const Json& p : *it)
                if (p.is_string() && products.size() < 64) products.push_back(p.get<std::string>());
        if (std::find(products.begin(), products.end(), productId) == products.end())
            return refuse("product_mismatch",
                          "The receipt is for " +
                              (products.empty() ? std::string("no product") : "\"" + shorten(products[0]) + "\"") +
                              ", the game asked for \"" + shorten(productId) + "\".",
                          "Check the storeIds (\"google\") of the product in factoria.json platform.products.");
        const auto token = string_of(purchase, "purchaseToken");
        if (!token || *token != c.transactionId)
            return refuse("transaction_mismatch",
                          "The receipt is for another purchase token than the transaction the game sent.",
                          "The transaction id is the purchase token of the receipt: send them together, as the Google "
                          "Play plugin returns them.",
                          false, 409);
        // purchaseState: 0 purchased, 4 pending (what Billing Library reports), 1 cancelled, 2 refunded; absent = purchased
        // (the library's own default).
        const long long state = integer_of(purchase, "purchaseState").value_or(0);
        if (state == 4)
            return refuse("pending", "Google says this purchase is pending (a payment that is not complete yet).",
                          "Grant nothing yet: the store delivers the purchase again when the payment completes.", true,
                          409);
        if (state != 0)
            return refuse("purchase_canceled", "The receipt says the purchase was cancelled or refunded.",
                          "Nothing is granted for a purchase that is not in the purchased state.");
        CheckedPurchase p;
        p.store = "google";
        p.productId = productId;
        p.transactionId = c.transactionId;
        // Only a subscription's purchase JSON has "autoRenewing". Source: Google's reference of the purchase data (the
        // Play Billing Library's Purchase JSON / INAPP_PURCHASE_DATA of the older billing API) lists "autoRenewing" as
        // the field that says whether a SUBSCRIPTION renews, and a one-time product's purchase has none
        // (Purchase.isAutoRenewing() reads it from there). The receipt is signed, so a player cannot add the field; a
        // store that wrote it for a one-time product would make this checker read it as a subscription (a refusal
        // later, when its type does not match the catalog).
        isSubscription = purchase.contains("autoRenewing");
        p.kind = isSubscription ? PurchaseKind::Subscription : kind;
        p.quantity = clamp_quantity(integer_of(purchase, "quantity").value_or(1));
        p.environment = "unknown";  // a signed receipt does not say whether it is a test purchase
        return CheckOutcome::granted(std::move(p));
    }

    // ---- the Developer API: online -------------------------------------------------------------------------------------

    // What one call to the Developer API came to: a refusal (no token, no answer), or the answer.
    struct Fetched {
        std::optional<CheckOutcome> failure;
        HttpResponse http;
    };

    Fetched fetch(const CheckContext& c, const std::string& productId, bool subscription) const {
        Fetched out;
        const std::string base =
            hooks_.apiBaseUrl + "/androidpublisher/v3/applications/" + url_encode(package_) + "/purchases/";
        const std::string url =
            subscription ? base + "subscriptionsv2/tokens/" + url_encode(c.transactionId)
                         : base + "products/" + url_encode(productId) + "/tokens/" + url_encode(c.transactionId);
        std::string stale;
        for (int attempt = 0; attempt < 2; ++attempt) {
            std::string access;
            if (std::optional<CheckRefusal> refusal = api_->bearer(c.nowMs, stale, access)) {
                out.failure = outcome_of(std::move(*refusal));
                return out;
            }
            HttpRequest request;
            request.method = "GET";
            request.url = url;
            request.headers = {{"Authorization", "Bearer " + access}, {"Accept", "application/json"}};
            out.http = api_->send(std::move(request));
            if (!out.http.ok) {
                out.failure = unavailable("could not reach Google Play: " + out.http.error, out.http.hint);
                return out;
            }
            if (out.http.status == 401 &&
                attempt == 0) {  // the token was revoked or expired early: ask for a new one, once
                stale = access;
                continue;
            }
            return out;
        }
        out.failure =
            unavailable("Google Play kept refusing the validator's access token.", "Check the service account.");
        return out;
    }

    static bool token_unknown(const HttpResponse& r) { return r.status == 400 || r.status == 404 || r.status == 410; }

    // `kind` is the game's hint, or the receipt's word (`kindFixed`, a signed receipt of a subscription). The hint picks the
    // endpoint to ask first; when Google does not know the token there, the other endpoint is asked too (a client that
    // lies about the type must not decide what is checked), and what is granted is what Google answered for.
    CheckOutcome check_online(const CheckContext& c, const std::string& productId, PurchaseKind kind,
                              bool kindFixed) const {
        if (std::optional<CheckOutcome> recent = recent_expiry_refusal(c, productId)) return *recent;
        bool subscription = kind == PurchaseKind::Subscription;
        Fetched first = fetch(c, productId, subscription);
        if (first.failure) return *first.failure;
        if (token_unknown(first.http) && !kindFixed) {
            Fetched other = fetch(c, productId, !subscription);
            if (other.failure) return *other.failure;
            if (!token_unknown(other.http)) {
                subscription = !subscription;
                first = std::move(other);
            }
        }
        return answer_of(c, productId, subscription, kind, first.http);
    }

    // A game that resends an expired subscription's receipt (every start of the app, say) asks Google each time for the
    // same answer: the refusal is kept a few seconds per purchase token and product, and answered from here. Only the
    // refusal of an ended period is kept (an answer Google may change within the seconds, such as a renewal, is asked
    // again after them).
    std::optional<CheckOutcome> recent_expiry_refusal(const CheckContext& c, const std::string& productId) const {
        std::lock_guard<std::mutex> lock(expiredMutex_);
        const auto it = expired_.find(c.transactionId + "\n" + productId);
        if (it == expired_.end()) return std::nullopt;
        const std::int64_t age = c.nowMs - it->second.first;
        if (age < 0 || age >= kExpiredMemoryMs) return std::nullopt;
        return it->second.second;
    }
    void remember_expiry_refusal(const CheckContext& c, const std::string& productId,
                                 const CheckOutcome& refusal) const {
        std::lock_guard<std::mutex> lock(expiredMutex_);
        if (expired_.size() >=
            kExpiredMemoryEntries) {  // the ones that ended go first; a table that is still full waits
            for (auto it = expired_.begin(); it != expired_.end();)
                it = c.nowMs - it->second.first >= kExpiredMemoryMs || c.nowMs < it->second.first ? expired_.erase(it)
                                                                                                  : std::next(it);
            if (expired_.size() >= kExpiredMemoryEntries) return;
        }
        expired_[c.transactionId + "\n" + productId] = {c.nowMs, refusal};
    }

    CheckOutcome answer_of(const CheckContext& c, const std::string& productId, bool subscription, PurchaseKind hint,
                           const HttpResponse& r) const {
        if (token_unknown(r)) {
            const std::string says = GoogleApiClient::google_says(r);
            if (!says.empty())
                FA_INFO("validator", "Google Play checker: HTTP {} for a purchase token.{}", r.status, says);
            return refuse("purchase_not_found",
                          "Google Play does not know this purchase (HTTP " + std::to_string(r.status) + ").",
                          "The purchase token is not valid for this app and product, or the purchase is too old to be "
                          "asked about. A receipt made up by a player ends here.");
        }
        if (r.status == 401 || r.status == 403)
            return unavailable(
                "Google Play did not let the validator ask about purchases (HTTP " + std::to_string(r.status) + ")." +
                    GoogleApiClient::google_says(r),
                "In Play Console > Users and permissions, give the service account " + account_->email +
                    " access to this app with the \"View financial data\" permission (it can take a while to "
                    "apply), and turn on the Google Play Android Developer API in its Google Cloud project.");
        if (r.status != 200)
            return unavailable("Google Play answered HTTP " + std::to_string(r.status) + "." +
                               GoogleApiClient::google_says(r));
        const Json body = parse_json_lenient(r.body);
        if (!body.is_object()) return unavailable("Google Play's answer is not a JSON object.");
        if (subscription) return subscription_outcome(c, productId, body);
        // A one-time product: the game's word consumable or nonConsumable stays (Google does not tell them apart), but a
        // product that is not a subscription is never granted as one.
        return product_outcome(c, productId, hint == PurchaseKind::Subscription ? PurchaseKind::Consumable : hint,
                               body);
    }

    // purchases.products.get: purchaseState 0 purchased, 1 cancelled (refunded), 2 pending; consumptionState 1 consumed.
    CheckOutcome product_outcome(const CheckContext& c, const std::string& productId, PurchaseKind kind,
                                 const Json& body) const {
        const auto state = integer_of(body, "purchaseState");
        if (!state) return unavailable("Google Play's answer has no purchaseState.", "Try again later.");
        if (const auto token = string_of(body, "purchaseToken"); token && *token != c.transactionId)
            return refuse("transaction_mismatch", "Google Play answered for another purchase token.",
                          "Send the purchase token of the purchase as the transaction id.", false, 409);
        const auto product = string_of(body, "productId");
        // Google may leave the product out of its answer ("May not be present"). Then only a verified receipt vouches for it;
        // without one, nothing says which product this token is for and it is refused.
        if (!product && !licence_)
            return refuse("product_mismatch", "Google Play's answer does not say which product the purchase is for.",
                          "Add \"licenseKey\" to the \"google\" section: the signed receipt then names the product.");
        if (product && *product != productId)
            return refuse("product_mismatch",
                          "Google Play says the purchase is for \"" + shorten(*product) + "\", the game asked for \"" +
                              shorten(productId) + "\".",
                          "Check the storeIds (\"google\") of the product in factoria.json platform.products.", false);
        if (*state == 2)
            return refuse("pending", "Google says this purchase is pending (a payment that is not complete yet).",
                          "Grant nothing yet: the store delivers the purchase again when the payment completes.", true,
                          409);
        const auto refundable = integer_of(body, "refundableQuantity");
        if (*state != 0 || (refundable && *refundable <= 0))
            return refuse(
                "purchase_voided", "Google says this purchase was cancelled or refunded.",
                "A refunded purchase grants nothing; take back what the player got if the game already gave it.");
        if (integer_of(body, "consumptionState").value_or(0) == 1)  // whatever the game says the product is
            return refuse("already_consumed", "Google says this purchase was already consumed.",
                          "The game finishes (consumes) a purchase only after the validator granted it: this token was "
                          "used up before, so granting it again would pay twice.");
        CheckedPurchase p;
        p.store = "google";
        p.productId = productId;
        p.transactionId = c.transactionId;
        p.kind = kind;
        p.quantity = clamp_quantity(integer_of(body, "quantity").value_or(1));
        p.environment = integer_of(body, "purchaseType").value_or(-1) == 0 ? "sandbox" : "production";
        return CheckOutcome::granted(std::move(p));
    }

    // purchases.subscriptionsv2.get: subscriptionState and the line items (product and expiry).
    CheckOutcome subscription_outcome(const CheckContext& c, const std::string& productId, const Json& body) const {
        const auto stateName = string_of(body, "subscriptionState");
        if (!stateName) return unavailable("Google Play's answer has no subscriptionState.", "Try again later.");
        const Json* line = nullptr;
        if (const auto it = body.find("lineItems"); it != body.end() && it->is_array())
            for (const Json& item : *it)
                if (string_of(item, "productId") == productId) {
                    line = &item;
                    break;
                }
        if (!line)
            return refuse("product_mismatch",
                          "Google Play says this subscription is not for \"" + shorten(productId) + "\".",
                          "Check the storeIds (\"google\") of the product in factoria.json platform.products.");
        const std::string& s = *stateName;
        if (s == "SUBSCRIPTION_STATE_PENDING")
            return refuse("pending", "Google says this subscription is pending (a payment that is not complete yet).",
                          "Grant nothing yet: the store delivers the purchase again when the payment completes.", true,
                          409);
        if (s == "SUBSCRIPTION_STATE_PENDING_PURCHASE_CANCELED")
            return refuse("purchase_voided", "Google says the pending purchase of this subscription was cancelled.",
                          "Nothing is granted for it.");
        if (s == "SUBSCRIPTION_STATE_EXPIRED")
            return refuse("subscription_expired", "Google says this subscription has expired.",
                          "Ask the player to subscribe again.");
        if (s == "SUBSCRIPTION_STATE_ON_HOLD" || s == "SUBSCRIPTION_STATE_PAUSED")
            return refuse(
                "subscription_on_hold",
                "Google says this subscription is " +
                    std::string(s == "SUBSCRIPTION_STATE_PAUSED" ? "paused" : "on hold (the renewal payment failed)") +
                    ".",
                "Access is not granted until the player resumes it or fixes the payment.");
        const bool grace = s == "SUBSCRIPTION_STATE_IN_GRACE_PERIOD";
        if (!grace && s != "SUBSCRIPTION_STATE_ACTIVE" && s != "SUBSCRIPTION_STATE_CANCELED")
            return refuse("invalid_receipt",
                          "Google Play reports the unknown subscription state \"" + shorten(s) + "\".",
                          "Update the engine: Google may have added a state.");
        const auto expiry = string_of(*line, "expiryTime");
        const std::optional<std::int64_t> expiresAt = expiry ? parse_rfc3339_ms(*expiry) : std::nullopt;
        if (!expiresAt) return unavailable("Google Play's answer has no readable expiryTime.", "Try again later.");
        std::int64_t until = *expiresAt;
        if (until <= c.nowMs) {
            // A subscription that is still ACTIVE or CANCELED past its expiry is a clock that disagrees, or an answer that
            // is catching up: refuse. In its grace period Google keeps the access on although the period ended: granted for
            // a day at a time, then the game asks again.
            if (!grace) {
                CheckOutcome refusal =
                    refuse("subscription_expired", "Google says this subscription ended at " + shorten(*expiry) + ".",
                           "Ask the player to subscribe again.");
                remember_expiry_refusal(c, productId, refusal);
                return refusal;
            }
            until = c.nowMs + kGraceGrantMs;
        }
        CheckedPurchase p;
        p.store = "google";
        p.productId = productId;
        p.transactionId = c.transactionId;
        p.kind = PurchaseKind::Subscription;
        p.quantity = 1;
        p.expiresAtMs = until;
        p.environment = body.contains("testPurchase") ? "sandbox" : "production";
        return CheckOutcome::granted(std::move(p));
    }

    bool enabled_ = true;
    std::string package_;
    std::optional<crypto::PublicKey> licence_;
    std::shared_ptr<const GoogleServiceAccount> account_;
    std::unique_ptr<GoogleApiClient> api_;
    GoogleCheckerHooks hooks_;
    StoreEnvLookup env_;
    mutable std::mutex expiredMutex_;
    mutable std::map<std::string, std::pair<std::int64_t, CheckOutcome>>
        expired_;  // purchase token + product -> when, refusal
};

}  // namespace

GoogleCheckerHooks google_checker_hooks() {
    std::lock_guard<std::mutex> lock(hooks_mutex());
    return hooks_storage();
}

void set_google_checker_hooks(GoogleCheckerHooks hooks) {
    std::lock_guard<std::mutex> lock(hooks_mutex());
    hooks_storage() = std::move(hooks);
}

void register_google_checker(ValidatorCheckers& checkers) {
    checkers.add_factory("google", [] { return std::make_unique<GoogleChecker>(); });
}

}  // namespace fa
