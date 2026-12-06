// The Google Play store checker of the purchase validator (validator_google.cpp, docs/platform/PLATFORM_VALIDATOR_STORES.md, "Google
// Play") and the Play Integrity judge (validator_play_integrity.cpp). Their settings are the "google" and "integrity" sections of
// validator.json; this header holds only what a test needs: the hooks that move both to a fake server of the tests.
#pragma once

#include <functional>
#include <string>

#include "fa/platform/http.h"

namespace fa {

// Where the checker talks to, and how. The defaults are Google's servers and the system's HTTP client; a test points both at
// a server of its own on 127.0.0.1 (the system client may refuse plain http, and the CI machines differ in what they have).
// A checker copies the hooks when it is created, so changing them later affects only the checkers made afterwards.
struct GoogleCheckerHooks {
    // The OAuth2 token endpoint the JWT is POSTed to. The JWT's `aud` is always Google's address, whatever this says.
    std::string tokenUrl = "https://oauth2.googleapis.com/token";
    // The Google Play Developer API, without a trailing slash.
    std::string apiBaseUrl = "https://androidpublisher.googleapis.com";
    // The Play Integrity API (the judge of integrity tokens, validator_integrity.h), without a trailing slash.
    std::string integrityApiBaseUrl = "https://playintegrity.googleapis.com";
    // Sends one request and waits for the answer (called from the server's worker threads, several at a time). Empty: the
    // system's HTTP client of this platform.
    std::function<HttpResponse(const HttpRequest&)> transport;
};

// The hooks the next Google checker will use (a copy), and a replacement for them; `set_google_checker_hooks({})` restores the
// defaults. Thread-safe. For tests: a real server never changes them.
GoogleCheckerHooks google_checker_hooks();
void set_google_checker_hooks(GoogleCheckerHooks hooks);

}  // namespace fa
