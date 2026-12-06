// The Apple judges of POST /v1/ownership and of the purchase route's `integrityToken` (docs/platform/PLATFORM_VALIDATOR.md,
// "Ownership proofs"; docs/platform/PLATFORM_VALIDATOR_STORES.md, "App Attest and AppTransaction").
//
//   appTransaction  the AppTransaction JWS (`AppTransaction.shared`): Apple signed that this bundle was installed from the App Store.
//                   Checked against Apple Root CA - G3 by validator_apple.cpp. A BEARER token: nothing in it is bound to the request, so
//                   it proves "this install belongs to a player who got the app", not "this device made the request" (that is App
//                   Attest's job, on the purchase route). One valid token answers every time it is asked.
//   appAttest       the token of the Apple plugin's `integrity.token {challenge}`: the key's attestation (once per key, checked against
//                   Apple's App Attestation Root CA) and an assertion over the request's nonce with a counter that only rises. The
//                   keys and counters are kept in <dataDir>/appattest.jsonl (validator_app_attest_store.h). It says "the genuine app on
//                   a genuine Apple device made this request"; it says nothing about the player owning the app (owned stays false).
//
// The attestation of a token is bound to the challenge of the FIRST call (the plugin keeps it with the key), so it proves the key is
// genuine; the binding to THIS request is the assertion's signature over the nonce and its counter.
#include <algorithm>
#include <memory>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/log.h"
#include "fa/core/pubkey.h"
#include "fa/core/strings.h"
#include "fa/tooling/validator_integrity.h"
#include "validator_app_attest.h"
#include "validator_app_attest_store.h"
#include "validator_apple.h"

namespace fa {

namespace {

constexpr std::size_t kMaxTokenBytes = 64 * 1024;  // a token is about 10 KB: the attestation (~5 KB) travels in each

std::string clip(const std::string& text, std::size_t most) {
    return text.size() <= most ? text : text.substr(0, most) + "...";
}

const std::vector<std::string> kEnvironments = {"production", "development"};

CheckRefusal refusal_of(const AppleProofError& e) { return CheckRefusal{e.code, e.message, e.hint, false, 403}; }

CheckRefusal bad_token(std::string message, std::string hint) {
    return CheckRefusal{"invalid_proof", std::move(message), std::move(hint), false, 400};
}

// ---- appTransaction ----

class AppTransactionJudge final : public IntegrityJudge {
public:
    std::string kind() const override { return "appTransaction"; }
    // Not a purchase's integrity token (a purchase carries a StoreKit transaction already): ownership proofs only.
    bool single_use() const override {
        return false;
    }  // Apple signs one for the install; the same text is valid every time

    Result<void> configure(const Json& section, const std::string& pointer,
                           const IntegrityConfigContext& context) override {
        if (!section.is_object() || !section.empty())
            return make_error(
                pointer + ": the appTransaction judge takes no settings, got " + clip(section.dump(), 40) + ".",
                "Write \"appTransaction\": {}. It judges against the bundleId and allowSandbox of the \"apple\" "
                "section, so the bundle id is written once.");
        const Json& apple = context.appleSection;
        const Json bundle = apple.is_object() && apple.contains("bundleId") ? apple["bundleId"] : Json();
        if (!bundle.is_string() || bundle.get<std::string>().empty())
            return make_error(
                pointer + ": the appTransaction judge needs the \"apple\" section's bundleId, and there is none.",
                "Add \"apple\": {\"bundleId\": \"com.example.game\"} to validator.json (the bundle id of the app "
                "whose installs count as owning it).");
        bundleId_ = bundle.get<std::string>();
        if (const auto it = apple.find("allowSandbox"); it != apple.end() && it->is_boolean())
            allowSandbox_ = it->get<bool>();
        return {};
    }

    std::string describe() const override {
        return "AppTransactions of " + bundleId_ +
               " are checked against Apple Root CA - G3 (a bearer token: bound to the install, not to " +
               "the request)" + (allowSandbox_ ? "; sandbox, TestFlight and Xcode installs are accepted" : "");
    }

    IntegrityOutcome judge(const IntegrityRequest& request) const override {
        if (request.token.empty())
            return IntegrityOutcome::refused(bad_token(
                "The proof has no token.", "Send the AppTransaction's `jwsRepresentation` (the Apple plugin's "
                                           "platform.ownership() sends it)."));
        const AppleProof<AppTransactionInfo> info = verify_app_transaction(request.token, request.nowMs);
        if (!info.ok()) return IntegrityOutcome::refused(refusal_of(info.error()));
        const std::optional<AppleProofError> refused = app_transaction_ownership(*info, bundleId_, allowSandbox_);
        IntegrityVerdict v;
        v.kind = kind();
        const bool bundleOk = info->bundleId == bundleId_;
        const bool environmentOk = !refused || refused->code != "environment_not_allowed";
        v.valid = bundleOk;  // a proof of an install of THIS app
        v.trusted = v.valid && environmentOk;
        v.owned = v.trusted;
        v.ownershipKind = v.owned ? "purchased" : "unknown";  // Apple does not say a free download from a paid one
        if (refused) v.problem = refused->code;
        Json f = Json::object();
        f["bundleId"] = clip(info->bundleId, 255);
        f["environment"] = info->environment;
        f["appleEnvironment"] = clip(info->appleEnvironment, 32);
        if (info->appAppleId) f["appAppleId"] = *info->appAppleId;
        if (!info->originalApplicationVersion.empty())
            f["originalApplicationVersion"] = clip(info->originalApplicationVersion, 64);
        if (info->originalPurchaseDateMs) f["originalPurchaseDateMs"] = *info->originalPurchaseDateMs;
        if (info->preorderDateMs) f["preorderDateMs"] = *info->preorderDateMs;
        f["receiptCreationDateMs"] = info->receiptCreationDateMs;
        f["bearer"] = true;
        f["checks"] = Json::object({{"signature", true}, {"bundle", bundleOk}, {"environment", environmentOk}});
        v.fields = std::move(f);
        return IntegrityOutcome::judged(std::move(v));
    }

private:
    std::string bundleId_;
    bool allowSandbox_ = false;
};

// ---- appAttest ----

struct ParsedToken {
    std::string keyId, attestationChallenge;
    crypto::Bytes attestation, assertion;
};

// How a string member of the token reads.
enum class Member { Missing, WrongType, Text };

Member text_of(const Json& doc, const char* key, std::string& out) {
    const auto it = doc.find(key);
    if (it == doc.end() || it->is_null()) return Member::Missing;
    if (!it->is_string()) return Member::WrongType;
    out = it->get<std::string>();
    return Member::Text;
}

// The token of the Apple plugin (platforms/plugins/apple/src/Integrity.swift): base64url of
// {"v":1,"kind":"appAttest","keyId","attestation"(base64),"attestationChallenge","assertion"(base64)}. Nothing: it was read.
std::optional<CheckRefusal> parse_token(const std::string& token, ParsedToken& out) {
    const std::string hint =
        "Send the token the Apple plugin's integrity.token returned (base64url of a JSON document), unchanged.";
    if (token.size() > kMaxTokenBytes)
        return bad_token("The token is " + std::to_string(token.size()) + " bytes; at most " +
                             std::to_string(kMaxTokenBytes) + " are read.",
                         hint);
    const auto bytes = crypto::base64url_decode(token);
    if (!bytes) return bad_token("The token is not unpadded base64url: " + bytes.error().message, hint);
    const Json doc = parse_json_lenient(std::string(bytes->begin(), bytes->end()));
    if (!doc.is_object()) return bad_token("The token decodes to text that is not a JSON object.", hint);
    const auto wrong = [&](const std::string& pointer, const std::string& what) {
        return bad_token("The token's " + pointer + " " + what + ".", hint);
    };
    if (const auto v = doc.find("v"); v == doc.end() || !v->is_number_integer() || v->get<long long>() != 1)
        return wrong("/v", "must be the number 1 (the only version of the token this validator reads)");
    std::string kind, assertion, attestation, challenge;
    if (text_of(doc, "kind", kind) != Member::Text || kind != "appAttest")
        return wrong("/kind", "must be \"appAttest\"");
    if (text_of(doc, "keyId", out.keyId) != Member::Text || out.keyId.empty() || out.keyId.size() > 64)
        return wrong("/keyId", "must be the key id text `generateKey` returned (44 characters of base64)");
    if (text_of(doc, "assertion", assertion) != Member::Text || assertion.empty())
        return wrong("/assertion", "must be the base64 of the assertion `generateAssertion` returned");
    auto assertionBytes = crypto::base64_decode_strict(assertion);
    if (!assertionBytes) return wrong("/assertion", "is not standard base64 (" + assertionBytes.error().message + ")");
    out.assertion = std::move(*assertionBytes);
    const Member attested = text_of(doc, "attestation", attestation);
    if (attested == Member::WrongType) return wrong("/attestation", "must be a base64 string");
    if (attested == Member::Text && !attestation.empty()) {
        auto b = crypto::base64_decode_strict(attestation);
        if (!b) return wrong("/attestation", "is not standard base64 (" + b.error().message + ")");
        out.attestation = std::move(*b);
        if (text_of(doc, "attestationChallenge", challenge) != Member::Text || challenge.empty() ||
            challenge.size() > 500)
            return wrong("/attestationChallenge",
                         "must be the challenge text the attestation was made for (the plugin keeps it with the key)");
        out.attestationChallenge = challenge;
    }
    return std::nullopt;
}

CheckRefusal store_unavailable(const std::string& what) {
    return CheckRefusal{
        "integrity_store_unavailable", "The validator cannot use its App Attest key file: " + what,
        "Nothing was judged; the game asks again. If it keeps failing, the data folder needs attention.", true, 503};
}

// The answer says what happened to the game; what to do about it (the store's own hint: archive appattest.jsonl) is for the
// operator, so it goes to the log, with the store's message.
CheckRefusal store_unavailable(const Error& e) {
    FA_WARN("validator", "App Attest key file: {} {}", e.message, e.hint);
    return store_unavailable(e.message);
}

class AppAttestJudge final : public IntegrityJudge {
public:
    std::string kind() const override { return "appAttest"; }
    std::string store() const override { return "apple"; }

    Result<void> configure(const Json& section, const std::string& pointer,
                           const IntegrityConfigContext& context) override {
        static const std::vector<std::string> keys = {"appId", "environment"};
        if (!section.is_object())
            return make_error(
                pointer + ": the appAttest section must be an object.",
                "Write \"appAttest\": {\"appId\": \"ABCDE12345.com.example.game\"}: the Team ID, a dot and the "
                "bundle id (docs/platform/PLATFORM_VALIDATOR_STORES.md, \"App Attest and AppTransaction\").");
        for (auto it = section.begin(); it != section.end(); ++it)
            if (std::find(keys.begin(), keys.end(), it.key()) == keys.end())
                return make_error(pointer + "/" + it.key() + ": unknown key of the appAttest judge.",
                                  did_you_mean(it.key(), keys) + " The keys are appId and environment.");
        const auto id = section.find("appId");
        if (id == section.end() || !id->is_string())
            return make_error(
                pointer + "/appId: " +
                    (id == section.end() ? "missing" : "must be a string, got " + clip(id->dump(), 40)) + ".",
                "Write the Team ID and the bundle id joined by a dot, for example \"ABCDE12345.com.example.game\" "
                "(Team ID: developer.apple.com, Membership details). App Attest binds every key to it.");
        if (auto bad = check_app_attest_app_id(id->get<std::string>()))
            return make_error(pointer + "/appId: " + bad->message, bad->hint);
        appId_ = id->get<std::string>();
        if (context.appleSection.is_object()) {
            const auto bundle = context.appleSection.find("bundleId");
            if (bundle != context.appleSection.end() && bundle->is_string() &&
                appId_.substr(11) != bundle->get<std::string>())
                return make_error(pointer + "/appId: the bundle id of \"" + appId_ + "\" is \"" + appId_.substr(11) +
                                      "\", and the \"apple\" section's bundleId is \"" + bundle->get<std::string>() +
                                      "\".",
                                  "Both must name the same app: write the bundleId of the apple section after the Team "
                                  "ID and a dot.");
        }
        if (const auto it = section.find("environment"); it != section.end()) {
            const std::string text = it->is_string() ? it->get<std::string>() : std::string();
            if (text == "production")
                environment_ = AppAttestEnvironment::Production;
            else if (text == "development")
                environment_ = AppAttestEnvironment::Development;
            else
                return make_error(
                    pointer + "/environment: must be \"production\" or \"development\", got " + clip(it->dump(), 40) +
                        ".",
                    did_you_mean(text, kEnvironments) +
                        " \"production\" is what the App Store and TestFlight builds attest with; \"development\" "
                        "is a build run from Xcode (the entitlement com.apple.developer.devicecheck."
                        "appattest-environment is development).");
        }
        return {};
    }

    std::string describe() const override {
        return "App Attest of " + appId_ + " (" +
               (environment_ == AppAttestEnvironment::Production ? "production" : "development") +
               " keys): each key is attested once against Apple's App Attestation Root CA, then every assertion must "
               "carry a counter "
               "above the last (keys in appattest.jsonl)";
    }

    Result<void> start(const IntegrityStartContext& context) override {
        auto opened = AppAttestKeyStore::open(context.dataDir, context.warnings);
        if (!opened.ok()) return opened.error();
        store_ = std::move(*opened);
        return {};
    }

    IntegrityOutcome judge(const IntegrityRequest& request) const override {
        if (!store_)
            return IntegrityOutcome::refused(
                store_unavailable("it was not opened (the validator did not start the judge)."));
        ParsedToken token;
        if (std::optional<CheckRefusal> bad = parse_token(request.token, token)) return IntegrityOutcome::refused(*bad);
        IntegrityVerdict v;
        v.kind = kind();
        v.ownershipKind = "unknown";  // App Attest says nothing about the player owning the app
        if (request.expectedNonce.empty()) {
            // No challenge to bind the assertion to: nothing is checked and no key is stored.
            v.problem = "nonce_missing";
            v.fields = Json::object({{"checks", Json::object({{"nonce", false}})}});
            return IntegrityOutcome::judged(std::move(v));
        }
        const std::int64_t nowSeconds = request.nowMs / 1000;
        auto session = store_->begin();
        if (!session.ok()) return IntegrityOutcome::refused(store_unavailable(session.error()));
        StoredAppKey key;
        bool firstSeen = false;
        if (const StoredAppKey* known = (*session)->find(token.keyId)) {
            key = *known;
        } else {
            if (token.attestation.empty())
                return IntegrityOutcome::refused(CheckRefusal{"unknown_key",
                                                              "This validator has not seen the App Attest key " +
                                                                  clip(token.keyId, 64) +
                                                                  ", and the token has no attestation.",
                                                              "A key is attested once: the token of its first use must "
                                                              "carry `attestation` and `attestationChallenge`. The "
                                                              "Apple plugin sends both in every token, so a token made "
                                                              "by an older plugin needs updating (platform.add_backend "
                                                              "{\"backend\": \"apple\"}).",
                                                              false, 403});
            session.value().reset();  // the attestation's chain is checked without the key file's lock held
            AppAttestRequest attest;
            attest.keyId = token.keyId;
            attest.challenge.assign(token.attestationChallenge.begin(), token.attestationChallenge.end());
            attest.appId = appId_;
            attest.environment = environment_;
            attest.now = nowSeconds;
            const AppleProof<AttestedKey> attested = verify_app_attestation(token.attestation, attest);
            if (!attested.ok()) return IntegrityOutcome::refused(refusal_of(attested.error()));
            session = store_->begin();
            if (!session.ok()) return IntegrityOutcome::refused(store_unavailable(session.error()));
            if (const StoredAppKey* now = (*session)->find(token.keyId)) {
                key = *now;  // another request attested the same key meanwhile
            } else {
                key.publicKey = attested->publicKey;
                key.counter = 0;
                firstSeen = true;
            }
        }
        AppAssertionRequest assertion;
        assertion.publicKey = key.publicKey;
        assertion.storedCounter = key.counter;
        assertion.clientData.assign(request.expectedNonce.begin(), request.expectedNonce.end());
        assertion.appId = appId_;
        const AppleProof<std::uint32_t> verified = verify_app_assertion(token.assertion, assertion);
        if (!verified.ok()) return IntegrityOutcome::refused(refusal_of(verified.error()));
        key.counter = *verified;
        const Result<void> stored = firstSeen ? (*session)->add(token.keyId, key, request.nowMs)
                                              : (*session)->set_counter(token.keyId, key.counter, request.nowMs);
        if (!stored.ok()) return IntegrityOutcome::refused(store_unavailable(stored.error()));
        v.valid = true;
        v.trusted = true;
        Json f = Json::object();
        f["keyId"] = clip(token.keyId, 64);
        f["counter"] = key.counter;
        f["firstSeen"] = firstSeen;
        f["appId"] = appId_;
        f["environment"] = environment_ == AppAttestEnvironment::Production ? "production" : "development";
        f["checks"] = Json::object({{"nonce", true}, {"attestation", true}, {"assertion", true}, {"counter", true}});
        v.fields = std::move(f);
        return IntegrityOutcome::judged(std::move(v));
    }

private:
    std::string appId_;
    AppAttestEnvironment environment_ = AppAttestEnvironment::Production;
    std::unique_ptr<AppAttestKeyStore> store_;
};

}  // namespace

void register_apple_judges(ValidatorJudges& judges) {
    judges.add_factory("appTransaction", [] { return std::make_unique<AppTransactionJudge>(); });
    judges.add_factory("appAttest", [] { return std::make_unique<AppAttestJudge>(); });
}

}  // namespace fa
