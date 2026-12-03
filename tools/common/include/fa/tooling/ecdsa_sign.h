// ECDSA signing on P-256 with SHA-256 (ES256), and the ES256 JWT built on it: the half of fa/core/pubkey.h that games do not
// have. Its first user is the Apple side of purchase verification, which signs a short-lived JWT with the developer's App Store
// Connect key (a `.p8` file, PKCS#8) to call the App Store Server API.
//
// A game only VERIFIES (fa::crypto::ecdsa_verify, jws_verify); signing is for the developer tools and the validator, so it lives
// here and a game's binary never links it (like rsa_sign.h).
//
// WHAT PROTECTS THE KEY. The nonce k is DETERMINISTIC (RFC 6979, HMAC-SHA256): the same key and message give the same signature, so
// a broken random source can never leak the key through a repeated or biased nonce. The point k*G is computed with the
// complete addition formulas of Renes, Costello and Batina (2015, algorithm 4, curves with a = -3), so no input has a special
// case, over the constant-time Montgomery arithmetic of fa/core/detail/bignum.h, with a fixed number of doublings and
// additions and a MASKED choice of the result of each step (no branch and no table read depends on a secret bit). The scalar is
// BLINDED (k + r * n for a fresh random 64-bit r, which gives the same point), and s is found with Fermat's inverse. The result
// is VERIFIED with the public key before it is returned: a computation a fault disturbed gives an Error and no bytes. The
// buffers this code owns that hold the key, the nonce or the HMAC state are overwritten before the function returns (best
// effort: the standard library's HMAC and SHA-256 keep their own temporaries, which this code cannot reach).
//
// WHAT IT DOES NOT PROTECT: the PEM text or DER bytes the caller holds, and the process's memory against someone who can read it.
// Only the curve P-256 (prime256v1) is supported, which is what Apple's keys use.
#pragma once

#include <string>
#include <string_view>

#include "fa/core/crypto.h"
#include "fa/core/pubkey.h"
#include "fa/core/types.h"

namespace fa {

// A P-256 private key: the 32-byte scalar d and the public point it makes. The scalar is overwritten when the object dies or is
// moved from; the object cannot be copied, so a copy never outlives the wipe.
struct EcPrivateKey {
    crypto::Bytes d;            // 32 bytes, big-endian, 1 <= d < n
    crypto::Bytes publicPoint;  // 0x04 || X || Y (65 bytes)

    EcPrivateKey() = default;
    EcPrivateKey(const EcPrivateKey&) = delete;
    EcPrivateKey& operator=(const EcPrivateKey&) = delete;
    EcPrivateKey(EcPrivateKey&& other) noexcept;
    EcPrivateKey& operator=(EcPrivateKey&& other) noexcept;
    ~EcPrivateKey();

    // The public half, the form fa::crypto::ecdsa_verify and jws_verify take.
    crypto::PublicKey public_key() const;
};

// The key whose scalar is these 32 bytes (a test, or a key that came as raw bytes). Errors: not 32 bytes, zero, or not below the
// curve's order.
Result<EcPrivateKey> ec_private_key_from_scalar(crypto::ByteView d);

// Reads a private key from DER: PKCS#8 (`PrivateKeyInfo` with id-ecPublicKey and prime256v1: what Apple's `.p8` holds) or SEC1
// (`ECPrivateKey`, what `openssl ecparam -genkey` writes). Errors name what is wrong (another algorithm or curve, a scalar out of
// range, an embedded public key that does not belong to the scalar); they never repeat the key's bytes.
Result<EcPrivateKey> ec_private_key_from_der(crypto::ByteView der);

// The key of a PEM `PRIVATE KEY` (PKCS#8) or `EC PRIVATE KEY` (SEC1) block. An `ENCRYPTED PRIVATE KEY` block is an Error that
// says to decrypt it first.
Result<EcPrivateKey> ec_private_key_from_pem(std::string_view pem);

// ECDSA with SHA-256 (FIPS 186-4, RFC 6979) over `message`: the raw form r || s, 64 bytes (what a JWS carries). Checked with the
// public key before it is returned.
Result<crypto::Bytes> ecdsa_sign_p256_sha256(const EcPrivateKey& key, crypto::ByteView message);

// A compact JWT signed with ES256 (RFC 7519, 7515): `header.claims.signature`, each part base64url without padding. The header is
// {"alg":"ES256","typ":"JWT"} with "kid" added when `kid` is not empty. `claimsJson` must be a JSON object (an Error says what is
// wrong otherwise); it is signed exactly as given, byte for byte.
Result<std::string> jwt_sign_es256(const EcPrivateKey& key, std::string_view claimsJson, std::string_view kid = {});

}  // namespace fa
