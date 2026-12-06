// What the validator's two Google parts share (validator_google.cpp: purchases, validator_play_integrity.cpp: the Play Integrity
// judge): the service account that signs the requests, the OAuth2 access token it gets for a scope (a JWT signed RS256 and
// exchanged at the token endpoint, cached until a minute before it expires), the HTTP call with its timeout, and the helpers
// that read what Google answers.
//
// Thread safety: a GoogleApiClient is used from several worker threads at a time. The cached token is behind two mutexes (one
// for the value, one so that only one thread asks Google for a new token while the others wait for it).
#pragma once

#include <cstdint>
#include <memory>
#include <mutex>
#include <optional>
#include <string>

#include "fa/core/json.h"
#include "fa/core/types.h"
#include "fa/platform/http.h"
#include "fa/tooling/rsa_sign.h"
#include "fa/tooling/validator_checker.h"
#include "fa/tooling/validator_google.h"

namespace fa {

namespace google_detail {

inline constexpr double kRequestTimeoutSec = 10.0;
inline constexpr std::size_t kMaxAnswerBytes = 256 * 1024;

// A text of at most `most` bytes for a message, never cut inside a UTF-8 character.
std::string shorten(const std::string& text, std::size_t most = 80);
std::string url_encode(const std::string& text);
std::optional<std::string> string_of(const Json& object, const char* key);
std::optional<long long> integer_of(const Json& object, const char* key);
// An Android application id: two or more dot separated parts of letters, digits and underscores, each starting with a letter.
bool valid_package_name(const std::string& name);
// The name of an environment variable (letters, digits and _, not starting with a digit).
bool valid_env_name(const std::string& name);

}  // namespace google_detail

// A Google service account read from the JSON key file the operator keeps in an environment variable.
struct GoogleServiceAccount {
    std::string envName, email, keyId;
    RsaPrivateKey key;
};

// Reads the service account's JSON from the variable `name` (through `env`; null: the process environment). `at` is the JSON
// pointer of the setting that named the variable, for the errors (which say what is wrong and how to fix it).
Result<std::shared_ptr<const GoogleServiceAccount>>
read_google_service_account(const std::string& name, const StoreEnvLookup& env, const std::string& at);

// One service account asking Google's APIs for one OAuth2 scope.
class GoogleApiClient {
public:
    // `subject` is what the operator's log calls the user of the client ("Google Play checker", "Play Integrity judge").
    GoogleApiClient(std::shared_ptr<const GoogleServiceAccount> account, std::string scope, GoogleCheckerHooks hooks,
                    std::string subject);

    const GoogleServiceAccount& account() const { return *account_; }
    const GoogleCheckerHooks& hooks() const { return hooks_; }

    // Sends one request (with the 10 s timeout) and waits for the answer. The hooks' transport, or the system's HTTP client.
    HttpResponse send(HttpRequest request) const;

    // Puts a valid access token in `out` and returns nothing, or returns the refusal that says why there is none. `stale`: a
    // token the API just rejected (401), which must not be handed out again.
    std::optional<CheckRefusal> bearer(std::int64_t nowMs, const std::string& stale, std::string& out) const;

    // Google cannot be asked right now. What went wrong (a service account's email, the name of an environment variable, what
    // Google said, a network error) is for the operator: it goes to the log (at most one line per 10 s), and the refusal every
    // player's game sees stays generic and retryable (503 store_unavailable).
    CheckRefusal unavailable(const std::string& detail, const std::string& operatorHint = std::string()) const;

    // What Google said in an error answer, short enough for a message ("" when it said nothing useful).
    static std::string google_says(const HttpResponse& r);

private:
    std::optional<CheckRefusal> request_token(std::int64_t nowMs, std::string& out) const;

    std::shared_ptr<const GoogleServiceAccount> account_;
    std::string scope_, subject_;
    GoogleCheckerHooks hooks_;
    mutable std::mutex tokenMutex_, refreshMutex_;
    mutable std::string token_;
    mutable std::int64_t tokenValidUntilMs_ = 0;
    mutable std::int64_t tokenFailedAtMs_ = 0;
};

}  // namespace fa
