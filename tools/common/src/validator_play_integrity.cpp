// The `playIntegrity` judge: decodes a Play Integrity token with Google and judges the verdict (docs/platform/PLATFORM_VALIDATOR.md,
// "Ownership proofs"; docs/platform/PLATFORM_VALIDATOR_STORES.md, "Play Integrity").
//
// The game's Google Play plugin asks Play for a token with a nonce (the classic request: platforms/plugins/googleplay,
// Integrity.java). The token is encrypted for Google: only `POST https://playintegrity.googleapis.com/v1/<package>:decodeIntegrityToken`
// reads it, with the OAuth2 access token of a service account of the cloud project the app is linked to (scope
// https://www.googleapis.com/auth/playintegrity). What Google answers is the verdict:
//
//   requestDetails.requestPackageName   the app the token was made in: must be this package
//   requestDetails.nonce / requestHash  what the token is bound to: must be the nonce of this request (the classic request's
//                                       `nonce`, or the standard request's `requestHash`)
//   requestDetails.timestampMillis      when Google made it: must be within `maxAgeSeconds`
//   appIntegrity.appRecognitionVerdict  PLAY_RECOGNIZED: the binary is the one Play distributes
//   deviceIntegrity.deviceRecognitionVerdict  a list; one of the accepted ones (default MEETS_DEVICE_INTEGRITY)
//   accountDetails.appLicensingVerdict  LICENSED: the account of the player got the app from Play
//
// A token that fails package, nonce or freshness is not a proof for this request at all (`valid` false). A valid one whose app or
// device Google does not vouch for is not `trusted`. The player owns the app (`owned`) when it is trusted and LICENSED.
#include <algorithm>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/tooling/validator_google.h"
#include "fa/tooling/validator_integrity.h"
#include "validator_google_auth.h"

namespace fa {

namespace {

constexpr const char* kScope = "https://www.googleapis.com/auth/playintegrity";
constexpr std::int64_t kFutureSkewMs =
    60 * 1000;                         // a token stamped this far ahead of the validator's clock still counts as fresh
constexpr std::size_t kMaxListed = 8;  // device verdicts kept in the journal

using google_detail::integer_of;
using google_detail::shorten;
using google_detail::string_of;

// A number Google sends as a JSON string ("timestampMillis": "1700000000000") or as a number.
std::optional<std::int64_t> millis_of(const Json& object, const char* key) {
    if (!object.is_object()) return std::nullopt;
    const auto it = object.find(key);
    if (it == object.end()) return std::nullopt;
    if (it->is_number_integer()) return it->get<std::int64_t>();
    if (!it->is_string()) return std::nullopt;
    const std::string& text = it->get_ref<const std::string&>();
    if (text.empty() || text.size() > 18 || text.find_first_not_of("0123456789") != std::string::npos)
        return std::nullopt;
    return std::stoll(text);
}

const Json& child(const Json& object, const char* key) {
    static const Json none;
    if (!object.is_object()) return none;
    const auto it = object.find(key);
    return it == object.end() ? none : *it;
}

// The generic refusal of a Google that cannot be asked, in the words of a proof (the shared one talks about a purchase).
CheckRefusal for_proof(CheckRefusal r) {
    r.message = "Google's Play Integrity service cannot be asked right now.";
    r.hint = "Nothing was judged; the game asks again later.";
    return r;
}

class PlayIntegrityJudge final : public IntegrityJudge {
public:
    std::string kind() const override { return "playIntegrity"; }
    std::string store() const override { return "google"; }

    Result<void> configure(const Json& section, const std::string& pointer,
                           const IntegrityConfigContext& context) override {
        if (!section.is_object())
            return make_error(
                pointer + ": the Play Integrity section must be an object.",
                "Write \"playIntegrity\": {} to use the package and service account of the \"google\" section, or "
                "{\"packageName\": \"com.example.game\", \"serviceAccountEnv\": \"VAR\"}.");
        static const std::vector<std::string> keys = {"packageName", "serviceAccountEnv", "deviceVerdicts",
                                                      "requireRecognizedApp"};
        for (auto it = section.begin(); it != section.end(); ++it)
            if (std::find(keys.begin(), keys.end(), it.key()) == keys.end())
                return make_error(pointer + "/" + it.key() + ": unknown key of the Play Integrity judge.",
                                  did_you_mean(it.key(), keys) +
                                      " The keys are packageName, serviceAccountEnv, deviceVerdicts "
                                      "and requireRecognizedApp.");
        maxAgeMs_ = context.common.maxAgeMs;
        std::string defaultPackage, defaultAccountEnv;
        if (context.googleSection.is_object()) {
            defaultPackage = string_of(context.googleSection, "packageName").value_or(std::string());
            if (const auto api = context.googleSection.find("developerApi"); api != context.googleSection.end())
                defaultAccountEnv = string_of(*api, "serviceAccountEnv").value_or(std::string());
        }
        std::string package = defaultPackage, accountEnv = defaultAccountEnv;
        if (const auto it = section.find("packageName"); it != section.end()) {
            if (!it->is_string() || !google_detail::valid_package_name(it->get<std::string>()))
                return make_error(pointer + "/packageName: must be the app's package name, got " + shorten(it->dump()) +
                                      ".",
                                  "Write the application id of the Android build, such as \"com.example.game\".");
            package = it->get<std::string>();
        }
        if (package.empty())
            return make_error(
                pointer + "/packageName: missing.",
                "Write the app's package name (\"com.example.game\") here or in the \"google\" section: a token "
                "made in another app is refused.");
        if (const auto it = section.find("serviceAccountEnv"); it != section.end()) {
            if (!it->is_string() || !google_detail::valid_env_name(it->get<std::string>()))
                return make_error(
                    pointer +
                        "/serviceAccountEnv: must be the NAME of an environment variable (letters, digits and _), "
                        "not its value.",
                    "Write the name, such as \"GOOGLE_PLAY_SERVICE_ACCOUNT\": the key goes in that variable.");
            accountEnv = it->get<std::string>();
        }
        if (accountEnv.empty())
            return make_error(
                pointer + "/serviceAccountEnv: missing.",
                "Name the environment variable that holds the service account's JSON key (here or in the \"google\" "
                "section's developerApi); never put the key in validator.json.");
        deviceVerdicts_ = {"MEETS_DEVICE_INTEGRITY"};
        if (const auto it = section.find("deviceVerdicts"); it != section.end()) {
            if (!it->is_array() || it->size() > 8)
                return make_error(
                    pointer + "/deviceVerdicts: must be a list of at most 8 device verdicts.",
                    "Write [\"MEETS_DEVICE_INTEGRITY\"] (the default), [\"MEETS_STRONG_INTEGRITY\"] to accept only "
                    "hardware-backed devices, or [] to not look at the device.");
            deviceVerdicts_.clear();
            for (std::size_t i = 0; i < it->size(); ++i) {
                const Json& e = (*it)[i];
                if (!e.is_string() || e.get<std::string>().empty() || e.get<std::string>().size() > 64)
                    return make_error(
                        pointer + "/deviceVerdicts/" + std::to_string(i) +
                            ": must be a verdict name such as \"MEETS_DEVICE_INTEGRITY\".",
                        "Google's names: MEETS_BASIC_INTEGRITY, MEETS_DEVICE_INTEGRITY, MEETS_STRONG_INTEGRITY.");
                deviceVerdicts_.push_back(e.get<std::string>());
            }
        }
        if (const auto it = section.find("requireRecognizedApp"); it != section.end()) {
            if (!it->is_boolean())
                return make_error(pointer + "/requireRecognizedApp: must be true or false.",
                                  "true (the default) accepts only the binary Play distributes (PLAY_RECOGNIZED).");
            requireRecognized_ = it->get<bool>();
        }
        auto account = read_google_service_account(accountEnv, context.env, pointer + "/serviceAccountEnv");
        if (!account.ok()) return account.error();
        package_ = package;
        api_ = std::make_unique<GoogleApiClient>(*account, kScope, google_checker_hooks(), "Play Integrity judge");
        return {};
    }

    std::string describe() const override {
        return "Play Integrity tokens of " + package_ + " are decoded by Google (service account in $" +
               api_->account().envName + "), fresh within " + std::to_string(maxAgeMs_ / 1000) + " s, app " +
               (requireRecognized_ ? "recognised by Play" : "any") + ", device " +
               (deviceVerdicts_.empty() ? std::string("any") : join(deviceVerdicts_, " or "));
    }

    IntegrityOutcome judge(const IntegrityRequest& request) const override {
        if (request.token.empty())
            return IntegrityOutcome::refused({"invalid_proof", "The proof has no token.",
                                              "Send the token the Google Play plugin's integrity.token returned.",
                                              false, 400});
        const std::string url =
            api_->hooks().integrityApiBaseUrl + "/v1/" + google_detail::url_encode(package_) + ":decodeIntegrityToken";
        const std::string body = Json::object({{"integrity_token", request.token}}).dump();
        std::string stale;
        HttpResponse answer;
        for (int attempt = 0; attempt < 2; ++attempt) {
            std::string access;
            if (std::optional<CheckRefusal> refusal = api_->bearer(request.nowMs, stale, access))
                return IntegrityOutcome::refused(for_proof(std::move(*refusal)));
            HttpRequest http;
            http.method = "POST";
            http.url = url;
            http.headers = {{"Authorization", "Bearer " + access},
                            {"Content-Type", "application/json"},
                            {"Accept", "application/json"}};
            http.body = body;
            answer = api_->send(std::move(http));
            if (!answer.ok)
                return IntegrityOutcome::refused(for_proof(
                    api_->unavailable("could not reach the Play Integrity API: " + answer.error, answer.hint)));
            if (answer.status == 401 &&
                attempt == 0) {  // the access token was revoked or expired early: ask for a new one, once
                stale = access;
                continue;
            }
            break;
        }
        return read_answer(request, answer);
    }

private:
    IntegrityOutcome read_answer(const IntegrityRequest& request, const HttpResponse& r) const {
        if (r.status == 400) {
            const std::string says = GoogleApiClient::google_says(r);
            if (!says.empty()) FA_INFO("validator", "Play Integrity judge: HTTP 400 for a token.{}", says);
            return IntegrityOutcome::refused(
                {"invalid_proof", "Google could not decode this integrity token.",
                 "A token is decoded once it is made by the app of this package for this project; one "
                 "that was altered, made for another app or cloud project, or expired is refused.",
                 false, 403});
        }
        if (r.status == 401 || r.status == 403)
            return IntegrityOutcome::refused(for_proof(api_->unavailable(
                "the Play Integrity API did not let the validator decode tokens (HTTP " + std::to_string(r.status) +
                    ")." + GoogleApiClient::google_says(r),
                "Turn on the Play Integrity API in the Google Cloud project linked to the app (Play Console > App "
                "integrity), and give "
                "the service account " +
                    api_->account().email + " the \"Service Usage Consumer\" role in that project.")));
        if (r.status != 200)
            return IntegrityOutcome::refused(
                for_proof(api_->unavailable("the Play Integrity API answered HTTP " + std::to_string(r.status) + "." +
                                            GoogleApiClient::google_says(r))));
        const Json body = parse_json_lenient(r.body);
        const Json& payload = child(body, "tokenPayloadExternal");
        if (!payload.is_object())
            return IntegrityOutcome::refused(
                for_proof(api_->unavailable("the Play Integrity API's answer has no tokenPayloadExternal.")));
        return IntegrityOutcome::judged(judge_payload(request, payload));
    }

    IntegrityVerdict judge_payload(const IntegrityRequest& request, const Json& payload) const {
        const Json& details = child(payload, "requestDetails");
        const std::string requestPackage = string_of(details, "requestPackageName").value_or(std::string());
        const std::string nonce = string_of(details, "nonce").value_or(std::string());
        const std::string requestHash = string_of(details, "requestHash").value_or(std::string());
        const std::optional<std::int64_t> stamped = millis_of(details, "timestampMillis");
        const std::string appVerdict =
            string_of(child(payload, "appIntegrity"), "appRecognitionVerdict").value_or(std::string());
        const std::string licensing =
            string_of(child(payload, "accountDetails"), "appLicensingVerdict").value_or(std::string());
        std::vector<std::string> devices;
        if (const Json& list = child(child(payload, "deviceIntegrity"), "deviceRecognitionVerdict"); list.is_array())
            for (const Json& d : list)
                if (d.is_string() && devices.size() < kMaxListed) devices.push_back(shorten(d.get<std::string>(), 64));

        IntegrityVerdict v;
        v.kind = kind();
        const bool packageOk = requestPackage == package_;
        const bool nonceGiven = !request.expectedNonce.empty();
        const bool nonceOk = nonceGiven && ((!nonce.empty() && nonce == request.expectedNonce) ||
                                            (!requestHash.empty() && requestHash == request.expectedNonce));
        const bool freshOk =
            stamped && request.nowMs - *stamped <= maxAgeMs_ && *stamped - request.nowMs <= kFutureSkewMs;
        const bool appOk = !requireRecognized_ || appVerdict == "PLAY_RECOGNIZED";
        bool deviceOk = deviceVerdicts_.empty();
        for (const std::string& accepted : deviceVerdicts_)
            if (std::find(devices.begin(), devices.end(), accepted) != devices.end()) deviceOk = true;
        const bool licensed = licensing == "LICENSED";

        v.valid = packageOk && nonceOk && freshOk;
        v.trusted = v.valid && appOk && deviceOk;
        v.owned = v.trusted && licensed;
        v.ownershipKind = v.owned ? "purchased" : "unknown";
        if (!packageOk)
            v.problem = "package_mismatch";
        else if (!nonceGiven)
            v.problem = "nonce_missing";
        else if (!nonceOk)
            v.problem = "nonce_mismatch";
        else if (!freshOk)
            v.problem = "stale_token";
        else if (!appOk)
            v.problem = "app_not_recognized";
        else if (!deviceOk)
            v.problem = "device_not_trusted";

        Json f = Json::object();
        f["requestPackageName"] = shorten(requestPackage, 255);
        if (stamped) f["timestampMillis"] = *stamped;
        f["appRecognitionVerdict"] = shorten(appVerdict, 64);
        Json list = Json::array();
        for (const std::string& d : devices) list.push_back(d);
        f["deviceRecognitionVerdict"] = std::move(list);
        f["appLicensingVerdict"] = shorten(licensing, 64);
        f["checks"] = Json::object({{"package", packageOk},
                                    {"nonce", nonceOk},
                                    {"fresh", freshOk},
                                    {"app", appOk},
                                    {"device", deviceOk},
                                    {"licensed", licensed}});
        v.fields = std::move(f);
        return v;
    }

    std::string package_;
    std::unique_ptr<GoogleApiClient> api_;
    std::vector<std::string> deviceVerdicts_;
    bool requireRecognized_ = true;
    std::int64_t maxAgeMs_ = 300 * 1000;
};

}  // namespace

void register_play_integrity_judge(ValidatorJudges& judges) {
    judges.add_factory("playIntegrity", [] { return std::make_unique<PlayIntegrityJudge>(); });
}

}  // namespace fa
