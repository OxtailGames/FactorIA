// The Apple store checker of the purchase validator (validator_apple.cpp). The header is private to fa_tooling and its tests: the
// seams below let a test stand in for Apple's root certificate and servers; they are never read from validator.json, and nothing
// outside the tests sets them.
#pragma once

#include <cstdint>
#include <functional>
#include <optional>
#include <string>
#include <string_view>
#include <utility>

#include "fa/core/pubkey.h"
#include "fa/platform/http.h"

namespace fa {

// What a test can replace. The checker copies these when it is created (the server builds its checkers from validator.json after the
// test has set them), so a change after that does not reach a checker that already exists. Empty members mean the real thing.
struct AppleSeams {
    crypto::Bytes pinnedRoot;     // DER of the root every chain must end at (Apple Root CA - G3)
    crypto::Bytes appAttestRoot;  // DER of the root an App Attest chain must end at (Apple App Attestation Root CA)
    std::string productionBase;   // https://api.storekit.itunes.apple.com
    std::string sandboxBase;      // https://api.storekit-sandbox.itunes.apple.com
    std::function<HttpResponse(const HttpRequest&)> http;  // sends one request and waits for the answer
};

// The process-wide seams. Only tests write them (set before the validator starts, restored after).
AppleSeams& apple_seams();

// Apple Root CA - G3 (DER), https://www.apple.com/certificateauthority/AppleRootCA-G3.cer: the root of every StoreKit 2 signature.
const crypto::Bytes& apple_root_ca_g3_der();

// ---- the proofs that are not purchases: App Attest (validator_app_attest.h) and AppTransaction (below) ---------------------------------
// Pure functions: bytes and a clock in, a verdict out, no network, no routes, no state. A failed check is an AppleProofError whose `code`
// names the check ("attestation_nonce", "assertion_replay", "bundle_mismatch"...): the server that calls them answers with it and the
// game shows it in its log.

struct AppleProofError {
    std::string code;     // the check that failed, snake_case
    std::string message;  // what is wrong
    std::string hint;     // how to fix it
};

template <class T>
class AppleProof {
public:
    AppleProof(T value) : value_(std::move(value)) {}
    AppleProof(AppleProofError error) : error_(std::move(error)) {}
    bool ok() const { return value_.has_value(); }
    explicit operator bool() const { return ok(); }
    const T& value() const { return value_.value(); }
    const T& operator*() const { return value_.value(); }
    const T* operator->() const { return &value_.value(); }
    const AppleProofError& error() const { return error_; }

private:
    std::optional<T> value_;
    AppleProofError error_;
};

// What the App Store's AppTransaction (JWSAppTransactionDecodedPayload) says about the install, once its signature verified.
struct AppTransactionInfo {
    std::string bundleId;
    std::optional<std::int64_t> appAppleId;  // absent in the sandbox and in Xcode
    std::string
        appleEnvironment;     // Apple's text (the payload's `receiptType`): Production, Sandbox, Xcode, LocalTesting
    std::string environment;  // "production", "sandbox" or "test" (Xcode, LocalTesting)
    std::string originalApplicationVersion;  // "" when the payload has none
    std::optional<std::int64_t> originalPurchaseDateMs;
    std::optional<std::int64_t> preorderDateMs;
    std::int64_t receiptCreationDateMs = 0;  // when Apple signed it (0: the payload has none)
};

// Verifies the AppTransaction JWS a game reads with `AppTransaction.shared` (`jwsRepresentation`): the same ES256 `x5c` chain as a
// transaction (Apple Root CA - G3, the receipt-signing leaf and the developer-relations intermediate), judged at the time Apple
// signed it (`receiptCreationDate`, never later than `nowMs`), and the payload read. It does NOT decide ownership: see
// `app_transaction_ownership`. `root` empty: the seam of apple_seams(), else Apple Root CA - G3.
AppleProof<AppTransactionInfo> verify_app_transaction(std::string_view signedAppTransaction, std::int64_t nowMs,
                                                      const crypto::Bytes& root = {});

// A signed AppTransaction is a BEARER token: Apple signs it for the install, with no nonce and nothing of the request in it, so whoever
// holds the text can present it (`deviceVerification` is not checked). It says "this bundle was installed from the App Store (or
// TestFlight, or Xcode)", never "this device is the one that installed it": that binding comes from App Attest. The ownership rule of
// the purchase checker: the bundle id is the project's, and the environment is one the validator accepts
// (`Production` always; `Sandbox`, `Xcode` and `LocalTesting` only when `allowSandbox`, the rule of the purchase checker). Returns the refusal, or
// nothing when the install is this app's.
std::optional<AppleProofError> app_transaction_ownership(const AppTransactionInfo& info, const std::string& bundleId,
                                                         bool allowSandbox);

}  // namespace fa
