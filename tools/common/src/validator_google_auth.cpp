// The service account, access tokens and HTTP calls the validator's Google parts share (validator_google_auth.h).
#include "validator_google_auth.h"

#include <algorithm>
#include <cctype>
#include <chrono>
#include <future>
#include <utility>

#include "fa/core/log.h"
#include "fa/core/strings.h"
#include "fa/tooling/export_settings.h"

namespace fa {

namespace {

constexpr const char* kTokenAudience = "https://oauth2.googleapis.com/token";
constexpr std::int64_t kTokenSkewMs = 60 * 1000;      // an access token is replaced this long before it expires
constexpr std::int64_t kTokenFailureMemoryMs = 5000;  // after a failed token request, answer at once for this long
constexpr std::int64_t kTokenFailureSlackMs = 30000;  // a reading this much older than the failure is a clock step back

// Google cannot be asked: the answer every player's game sees stays generic.
CheckRefusal generic_unavailable() {
    return {"store_unavailable", "Google Play cannot be asked right now.",
            "The game keeps the purchase and asks again later; nothing was granted.", true, 503};
}

}  // namespace

namespace google_detail {

std::string shorten(const std::string& text, std::size_t most) {
    if (text.size() <= most) return text;
    std::size_t cut = most;
    while (cut > 0 && (static_cast<unsigned char>(text[cut]) & 0xC0) == 0x80) --cut;  // never inside a UTF-8 character
    return text.substr(0, cut) + "...";
}

std::string url_encode(const std::string& text) {
    static const char* const hex = "0123456789ABCDEF";
    std::string out;
    for (const char ch : text) {
        const unsigned char c = static_cast<unsigned char>(ch);
        if (std::isalnum(c) || c == '-' || c == '.' || c == '_' || c == '~') {
            out += ch;
        } else {
            out += '%';
            out += hex[c >> 4];
            out += hex[c & 15];
        }
    }
    return out;
}

std::optional<std::string> string_of(const Json& object, const char* key) {
    if (!object.is_object()) return std::nullopt;
    const auto it = object.find(key);
    if (it == object.end() || !it->is_string()) return std::nullopt;
    return it->get<std::string>();
}

std::optional<long long> integer_of(const Json& object, const char* key) {
    if (!object.is_object()) return std::nullopt;
    const auto it = object.find(key);
    if (it == object.end() || !it->is_number_integer()) return std::nullopt;
    return it->get<long long>();
}

bool valid_package_name(const std::string& name) {
    if (name.empty() || name.size() > 255) return false;
    int parts = 0;
    bool startOfPart = true;
    for (const char ch : name) {
        const unsigned char c = static_cast<unsigned char>(ch);
        if (ch == '.') {
            if (startOfPart) return false;
            startOfPart = true;
            continue;
        }
        if (startOfPart) {
            if (!std::isalpha(c)) return false;
            ++parts;
            startOfPart = false;
        } else if (!std::isalnum(c) && ch != '_') {
            return false;
        }
    }
    return !startOfPart && parts >= 2;
}

bool valid_env_name(const std::string& name) {
    if (name.empty() || name.size() > 128 || std::isdigit(static_cast<unsigned char>(name[0]))) return false;
    for (const char ch : name)
        if (!std::isalnum(static_cast<unsigned char>(ch)) && ch != '_') return false;
    return true;
}

}  // namespace google_detail

using google_detail::integer_of;
using google_detail::shorten;
using google_detail::string_of;

Result<std::shared_ptr<const GoogleServiceAccount>>
read_google_service_account(const std::string& name, const StoreEnvLookup& env, const std::string& at) {
    const std::string text = env ? env(name) : system_export_env()(name);
    if (text.empty())
        return make_error(at + ": the environment variable " + name + " is not set (or is empty).",
                          "Set " + name +
                              " to the service account's JSON key file (Google Cloud console > IAM > "
                              "Service accounts > Keys; invite it in Play Console > Users and permissions with the "
                              "\"View financial data\" permission) in the validator's environment.");
    const Json doc = parse_json_lenient(text);
    if (doc.is_discarded() || !doc.is_object())
        return make_error(at + ": the environment variable " + name + " does not hold a JSON object.",
                          "It must hold the whole JSON file Google gave for the service account "
                          "({\"type\": \"service_account\", \"client_email\": ..., \"private_key\": ...}).");
    if (const auto type = string_of(doc, "type"); type && *type != "service_account")
        return make_error(at + ": the key in " + name + " is of type \"" + shorten(*type) +
                              "\", not a service account.",
                          "Create a key of a service account (Google Cloud console > IAM > Service accounts > Keys).");
    const auto email = string_of(doc, "client_email");
    const auto pem = string_of(doc, "private_key");
    if (!email || email->empty())
        return make_error(at + ": the JSON in " + name + " has no \"client_email\".",
                          "Use the unchanged key file Google gave for the service account.");
    if (!pem || pem->empty())
        return make_error(at + ": the JSON in " + name + " has no \"private_key\".",
                          "Use the unchanged key file Google gave for the service account.");
    auto key = rsa_private_key_from_pem(*pem);
    if (!key.ok())
        return make_error(at + ": the private key in " + name + " cannot be used: " + key.error().message,
                          key.error().hint);
    auto account = std::make_shared<GoogleServiceAccount>();
    account->envName = name;
    account->email = *email;
    account->keyId = string_of(doc, "private_key_id").value_or(std::string());
    account->key = std::move(*key);
    return std::shared_ptr<const GoogleServiceAccount>(std::move(account));
}

GoogleApiClient::GoogleApiClient(std::shared_ptr<const GoogleServiceAccount> account, std::string scope,
                                 GoogleCheckerHooks hooks, std::string subject)
    : account_(std::move(account)), scope_(std::move(scope)), subject_(std::move(subject)), hooks_(std::move(hooks)),
      tokenFailedAtMs_(-2 * kTokenFailureMemoryMs) {}

HttpResponse GoogleApiClient::send(HttpRequest request) const {
    request.timeoutSec = google_detail::kRequestTimeoutSec;
    request.maxResponseBytes = google_detail::kMaxAnswerBytes;
    if (hooks_.transport) return hooks_.transport(request);
    // The platform client lives as long as the process: a request may still be finishing inside it.
    // The curl client off Windows: the system client of macOS is for the game thread only (validator_apple.cpp does the same).
#if defined(_WIN32)
    static HttpClient* client = make_system_http_client().release();
#else
    static HttpClient* client = make_curl_http_client().release();
#endif
    HttpResponse failure;
    if (!client->available()) {
        failure.error = "this machine cannot send HTTP requests: " + client->unavailable_reason();
        failure.hint = "Install libcurl (Linux) or check the network stack of the system.";
        return failure;
    }
    auto promise = std::make_shared<std::promise<HttpResponse>>();
    std::future<HttpResponse> answer = promise->get_future();
    client->send(std::move(request), [promise](HttpResponse r) { promise->set_value(std::move(r)); });
    if (answer.wait_for(std::chrono::duration<double>(google_detail::kRequestTimeoutSec + 5.0)) !=
        std::future_status::ready) {
        failure.error = "the request did not finish in time";
        failure.hint = "Check the network connection of the validator.";
        failure.timedOut = true;
        return failure;
    }
    return answer.get();
}

std::string GoogleApiClient::google_says(const HttpResponse& r) {
    const Json body = parse_json_lenient(r.body);
    if (!body.is_object()) return {};
    std::string text;
    if (const auto it = body.find("error"); it != body.end()) {
        if (it->is_string()) {
            text = it->get<std::string>();
        } else if (it->is_object()) {
            text = string_of(*it, "message").value_or(std::string());
        }
    }
    if (const auto d = string_of(body, "error_description")) text += (text.empty() ? "" : ": ") + *d;
    return text.empty() ? text : " Google says: " + shorten(text, 200);
}

CheckRefusal GoogleApiClient::unavailable(const std::string& detail, const std::string& operatorHint) const {
    // With Google down, every request would write the same line: one line per interval, and the next one says how many it
    // held back. (A log's rate only; the answers never depend on it.)
    constexpr std::chrono::seconds kInterval(10);
    static std::mutex mutex;
    static std::chrono::steady_clock::time_point lastLogged{};
    static std::uint64_t held = 0;
    std::uint64_t before = 0;
    bool log = true;
    {
        std::lock_guard<std::mutex> lock(mutex);
        const auto now = std::chrono::steady_clock::now();
        if (lastLogged != std::chrono::steady_clock::time_point{} && now - lastLogged < kInterval) {
            ++held;
            log = false;
        } else {
            lastLogged = now;
            before = std::exchange(held, 0);
        }
    }
    if (log)
        FA_WARN("validator", "{}: {}{}{}{}", subject_, detail, operatorHint.empty() ? "" : " ", operatorHint,
                before > 0 ? " (" + std::to_string(before) + " more like it in the last " +
                                 std::to_string(kInterval.count()) + " s were not logged)"
                           : std::string());
    return generic_unavailable();
}

std::optional<CheckRefusal> GoogleApiClient::bearer(std::int64_t nowMs, const std::string& stale,
                                                    std::string& out) const {
    {
        std::lock_guard<std::mutex> lock(tokenMutex_);
        if (!token_.empty() && nowMs < tokenValidUntilMs_ && token_ != stale) {
            out = token_;
            return std::nullopt;
        }
    }
    std::lock_guard<std::mutex> refresh(refreshMutex_);  // one thread asks, the others wait for its answer
    {
        std::lock_guard<std::mutex> lock(tokenMutex_);
        if (!token_.empty() && nowMs < tokenValidUntilMs_ && token_ != stale) {
            out = token_;
            return std::nullopt;
        }
        // The last request for a token failed a moment ago: the threads that waited for it do not each try again
        // (with Google down that is up to the request timeout for every one of them), they answer at once. A
        // request that began a little before the failure (its nowMs is older) waited for it too, so the lower bound
        // is loose: a wall clock that stepped back by more than kTokenFailureSlackMs must not pin store_unavailable
        // until the old time comes round again.
        if (nowMs < tokenFailedAtMs_ + kTokenFailureMemoryMs && nowMs > tokenFailedAtMs_ - kTokenFailureSlackMs)
            return generic_unavailable();
    }
    std::optional<CheckRefusal> failure = request_token(nowMs, out);
    if (failure) {
        std::lock_guard<std::mutex> lock(tokenMutex_);
        // A request that started a little earlier never moves it back; a clock that stepped back far does.
        tokenFailedAtMs_ = nowMs < tokenFailedAtMs_ - kTokenFailureSlackMs ? nowMs : std::max(tokenFailedAtMs_, nowMs);
    }
    return failure;
}

// Asks the token endpoint (the caller holds refreshMutex_).
std::optional<CheckRefusal> GoogleApiClient::request_token(std::int64_t nowMs, std::string& out) const {
    const std::int64_t nowSec = nowMs / 1000;
    const Json claims = Json::object({{"iss", account_->email},
                                      {"scope", scope_},
                                      {"aud", kTokenAudience},
                                      {"iat", nowSec},
                                      {"exp", nowSec + 3600}});
    auto jwt = jwt_sign_rs256(account_->key, claims.dump(), account_->keyId);
    if (!jwt.ok())
        return unavailable("The validator could not sign the request for a Google access token: " + jwt.error().message,
                           jwt.error().hint);
    HttpRequest request;
    request.method = "POST";
    request.url = hooks_.tokenUrl;
    request.headers = {{"Content-Type", "application/x-www-form-urlencoded"}, {"Accept", "application/json"}};
    request.body = "grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Ajwt-bearer&assertion=" + *jwt;
    const HttpResponse r = send(std::move(request));
    if (!r.ok)
        return unavailable("The validator could not reach Google's token server: " + r.error,
                           "The game keeps the purchase and asks again later. " + r.hint);
    if (r.status != 200)
        return unavailable("Google's token server refused the validator's service account (HTTP " +
                               std::to_string(r.status) + ")." + google_says(r),
                           "Check the service account JSON in $" + account_->envName +
                               " (a key that was deleted or disabled is refused) and the validator's clock. The game "
                               "keeps the purchase and asks again later.");
    const Json body = parse_json_lenient(r.body);
    const auto access = string_of(body, "access_token");
    if (!access || access->empty())
        return unavailable("Google's token server answered without an access_token.",
                           "Try again later; if it stays, check the service account.");
    long long lifetimeSec = integer_of(body, "expires_in").value_or(3600);
    lifetimeSec = std::clamp<long long>(lifetimeSec, 1, 24 * 3600);
    const std::int64_t lifetimeMs = lifetimeSec * 1000;
    // Replaced a minute early; a token that lives less than two minutes is replaced at half its life.
    const std::int64_t margin = lifetimeMs > 2 * kTokenSkewMs ? kTokenSkewMs : lifetimeMs / 2;
    {
        std::lock_guard<std::mutex> lock(tokenMutex_);
        token_ = *access;
        tokenValidUntilMs_ = nowMs + lifetimeMs - margin;
    }
    out = *access;
    return std::nullopt;
}

}  // namespace fa
