// RSA signing with PKCS#1 v1.5 and SHA-256, and the RS256 JWT built on it: the half of fa/core/pubkey.h that games do not have.
//
// A game only VERIFIES (fa::crypto::rsa_pkcs1_verify, jws_verify); signing is for the developer tools and the tests, so it lives
// here and a game's binary never links it. Its first user is the Google Play side of purchase verification, which signs a
// service-account JWT (RS256) to ask Google for an access token.
//
// WHAT PROTECTS THE KEY. The private numbers are used only through the constant-time half of fa/core/detail/bignum.h (the same
// memory accesses and the same number of operations for every value of a secret: no early exit, no table read that depends on
// a secret, the final subtraction of a Montgomery product is a mask). The signature is computed with the Chinese remainder
// theorem (one half-size exponentiation per prime, joined with Garner's formula), the message is BLINDED (the number raised to
// the private exponents is `m * r^e` for a fresh random `r`, and the result is multiplied by `r^-1`, so a timing or power trace
// cannot be matched to the message), and the result is VERIFIED with the public exponent before it is returned: a key whose
// CRT numbers are inconsistent, or a computation a fault disturbed, gives an Error and no bytes, never a signature that would
// let someone factor the modulus. Every secret buffer the code owns is overwritten before the function returns.
//
// WHAT IT DOES NOT PROTECT: the PEM text or DER bytes the caller holds, and the process's memory against someone who can read
// it. PKCS#1 v1.5 padding is deterministic: the same key and message give the same signature.
#pragma once

#include <string>
#include <string_view>

#include "fa/core/crypto.h"
#include "fa/core/pubkey.h"
#include "fa/core/types.h"

namespace fa {

// An RSA private key (2048 to 4096 bits, two primes). The numbers are big-endian without leading zeros. The primes and the
// CRT numbers are overwritten when the object dies or is moved from; it cannot be copied, so a copy never outlives the wipe.
struct RsaPrivateKey {
    crypto::Bytes modulus;   // n
    crypto::Bytes exponent;  // e (public)
    crypto::Bytes p, q;      // the primes
    crypto::Bytes dp, dq;    // d mod (p - 1), d mod (q - 1)
    crypto::Bytes qinv;      // q^-1 mod p

    RsaPrivateKey() = default;
    RsaPrivateKey(const RsaPrivateKey&) = delete;
    RsaPrivateKey& operator=(const RsaPrivateKey&) = delete;
    RsaPrivateKey(RsaPrivateKey&& other) noexcept;
    RsaPrivateKey& operator=(RsaPrivateKey&& other) noexcept;
    ~RsaPrivateKey();

    // The public half, the form fa::crypto::rsa_pkcs1_verify and jws_verify take.
    crypto::PublicKey public_key() const;
};

// Reads a private key from DER: PKCS#8 (`PrivateKeyInfo` with rsaEncryption, what a Google service-account file and
// `openssl genpkey` hold) or PKCS#1 (`RSAPrivateKey`). Errors name what is wrong: another algorithm, a multi-prime key, a key
// outside 2048 to 4096 bits, primes of different sizes, numbers that do not fit together (p * q is not n). They never repeat
// the key's bytes.
Result<RsaPrivateKey> rsa_private_key_from_der(crypto::ByteView der);

// The key of a PEM `PRIVATE KEY` (PKCS#8) or `RSA PRIVATE KEY` (PKCS#1) block. An `ENCRYPTED PRIVATE KEY` block is an Error that
// says to decrypt it first.
Result<RsaPrivateKey> rsa_private_key_from_pem(std::string_view pem);

// RSASSA-PKCS1-v1_5 with SHA-256 (RFC 8017, 8.2.1) over `message`: as many bytes as the modulus. Checked with the public key
// before it is returned; an Error (and no signature) when the check fails.
Result<crypto::Bytes> rsa_sign_pkcs1_sha256(const RsaPrivateKey& key, crypto::ByteView message);

// RSASSA-PKCS1-v1_5 with SHA-1 over `message`, the signature Google Play puts on a purchase (SHA1withRSA). SHA-1 is broken for
// collisions: this exists so the tests of the purchase validator can sign what Google's Billing library signs, and nothing
// that is new should be signed with it. Same protections and the same check with the public key as the SHA-256 one.
Result<crypto::Bytes> rsa_sign_pkcs1_sha1(const RsaPrivateKey& key, crypto::ByteView message);

// A compact JWT signed with RS256 (RFC 7519, 7515): `header.claims.signature`, each part base64url without padding. The header is
// {"alg":"RS256","typ":"JWT"} with "kid" added when `kid` is not empty. `claimsJson` must be a JSON object (an Error says what
// is wrong otherwise); it is signed exactly as given, byte for byte.
Result<std::string> jwt_sign_rs256(const RsaPrivateKey& key, std::string_view claimsJson, std::string_view kid = {});

}  // namespace fa
