// The Apple store checker of the purchase validator (validator_apple.cpp). The header is private to fa_tooling and its tests: the
// seams below let a test stand in for Apple's root certificate and servers; they are never read from validator.json, and nothing
// outside the tests sets them.
#pragma once

#include <functional>
#include <string>

#include "fa/core/pubkey.h"
#include "fa/platform/http.h"

namespace fa {

// What a test can replace. The checker copies these when it is created (the server builds its checkers from validator.json after the
// test has set them), so a change after that does not reach a checker that already exists. Empty members mean the real thing.
struct AppleSeams {
    crypto::Bytes pinnedRoot;    // DER of the root every chain must end at (Apple Root CA - G3)
    std::string productionBase;  // https://api.storekit.itunes.apple.com
    std::string sandboxBase;     // https://api.storekit-sandbox.itunes.apple.com
    std::function<HttpResponse(const HttpRequest&)> http;     // sends one request and waits for the answer
    std::function<std::string(const std::string& name)> env;  // reads an environment variable (the .p8 key's)
};

// The process-wide seams. Only tests write them (set before the validator starts, restored after).
AppleSeams& apple_seams();

// Apple Root CA - G3 (DER), https://www.apple.com/certificateauthority/AppleRootCA-G3.cer: the root of every StoreKit 2 signature.
const crypto::Bytes& apple_root_ca_g3_der();

}  // namespace fa
