// Apple App Attest, the half the validator checks (validator_app_attest.cpp): the attestation object a device makes once per key
// (`DCAppAttestService.attestKey`) and the assertions it makes after that (`generateAssertion`). Pure functions: bytes, a clock and
// the app's identity in, a verdict out; no routes, no storage, no network. The route that stores the key and the counter comes later.
//
// Apple's procedure, "Validating apps that connect to your server": https://developer.apple.com/documentation/devicecheck. Every step
// is one check with its own error code (AppleProofError::code), so the server can say which one failed and the game shows it in its log.
//
// The root is Apple's: the App Attestation Root CA is pinned in validator_app_attest.cpp. Tests pass their own root through
// AppAttestRequest::root or apple_seams().appAttestRoot (never read from validator.json).
#pragma once

#include <cstdint>
#include <optional>
#include <span>
#include <string>

#include "fa/core/pubkey.h"
#include "validator_apple.h"

namespace fa {

// What the key's attestation says about where the app runs: the AAGUID of the authenticator data.
enum class AppAttestEnvironment {
    Development,  // aaguid "appattestdevelop": the app runs with the entitlement `development` (Xcode, TestFlight builds are production)
    Production  // aaguid "appattest" and seven zero bytes
};

// The server's side of one attestation.
struct AppAttestRequest {
    std::string
        keyId;  // what `generateKey` returned: standard base64 of SHA-256 of the key's public point (44 characters)
    crypto::Bytes
        challenge;  // the bytes the server gave this device once (a fresh random value); the client hashed it with SHA-256
    std::string appId;  // "<teamId>.<bundleId>", for example "ABCDE12345.com.example.game" (10-character team id)
    AppAttestEnvironment environment = AppAttestEnvironment::Production;
    std::int64_t now =
        0;  // Unix seconds, UTC: the clock the certificate chain is judged at (the leaf lives only a few days)
    crypto::Bytes
        root;  // DER of the root: empty is apple_seams().appAttestRoot, else Apple's pinned App Attestation Root CA
};

// What the server keeps for the key after a good attestation.
struct AttestedKey {
    crypto::PublicKey publicKey;  // the key the device made (P-256): verifies its assertions
    crypto::Bytes keyId;          // the 32 bytes of the key id
    crypto::Bytes
        receipt;  // Apple's receipt (opaque; send it to Apple's fraud-metric endpoint when the server wants a risk metric)
    std::uint32_t counter = 0;      // the key's counter: 0 right after attestation, the stored value for assertions
    std::int64_t certNotAfter = 0;  // Unix seconds, when the attestation certificate expires (information only)
};

// Verifies an attestation object (CBOR {fmt: "apple-appattest", attStmt: {x5c, receipt}, authData}), in Apple's order:
//   attestation_malformed   the bytes are not that CBOR map (the message says where)
//   attestation_format      fmt is not "apple-appattest"
//   attestation_chain       the x5c chain does not lead to the root at `now`
//   attestation_nonce       the leaf's nonce extension (1.2.840.113635.100.8.2) is not SHA-256(authData || SHA-256(challenge))
//   attestation_key_id      SHA-256 of the leaf's public key is not the key id
//   attestation_app_id      the authData's rpIdHash is not SHA-256(appId)
//   attestation_counter     the counter is not 0
//   attestation_environment the aaguid is not the one of `environment`
//   attestation_credential  the credential id is not the key id
// plus `invalid_key_id`, `invalid_app_id` and `invalid_challenge` (fewer than 16 bytes: a challenge that short can be guessed) for
// the request itself (checked before the object is read).
AppleProof<AttestedKey> verify_app_attestation(std::span<const std::uint8_t> attestationObject,
                                               const AppAttestRequest& request);

// The server's side of one assertion.
struct AppAssertionRequest {
    crypto::PublicKey publicKey;      // AttestedKey::publicKey, as stored
    std::uint32_t storedCounter = 0;  // the counter stored with the key (0 after the attestation)
    crypto::Bytes
        clientData;     // the bytes the client hashed with SHA-256 for `generateAssertion` (the request it signs)
    std::string appId;  // "<teamId>.<bundleId>"
};

// Verifies an assertion (CBOR {signature, authenticatorData}) and returns the NEW counter to store. Codes:
//   assertion_malformed   not that CBOR map, or authenticatorData shorter than its 37 bytes
//   assertion_signature   the ECDSA signature (DER, P-256) is not valid for SHA-256(authenticatorData || SHA-256(clientData))
//   assertion_app_id      the rpIdHash is not SHA-256(appId)
//   assertion_replay      the counter is not greater than storedCounter (a replayed or out-of-order assertion)
// plus `invalid_key` (the stored key is not a P-256 key) and `invalid_app_id`.
AppleProof<std::uint32_t> verify_app_assertion(std::span<const std::uint8_t> assertionObject,
                                               const AppAssertionRequest& request);

// The check of AppAttestRequest::appId alone: nothing when it is "<teamId>.<bundleId>", else the `invalid_app_id` error (the validator
// reads its config with it).
std::optional<AppleProofError> check_app_attest_app_id(const std::string& appId);

// Apple App Attestation Root CA (DER): https://www.apple.com/certificateauthority/Apple_App_Attestation_Root_CA.pem. It is a different
// root from Apple Root CA - G3 (the App Store's).
const crypto::Bytes& apple_app_attest_root_der();

}  // namespace fa
