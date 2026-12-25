// The private half of NIST P-256 (secp256r1): key agreement (ECDH) and deterministic ECDSA signing, over the constant-time
// Montgomery arithmetic of fa/core/detail/bignum.h. Verification is fa::crypto::ecdsa_verify_digest (fa/core/pubkey.h).
//
// FOR the real-time transport's WebRTC layer (fa_platform) and for fa_tooling's ES256 signer; NOT AN ENGINE API.
//
// Constant time in the private key: the complete addition formulas of Renes, Costello and Batina (2015, algorithm 4,
// a = -3) have no special cases, every bit of a scalar costs one doubling and one addition whose result is kept or dropped
// under a mask, and the scalar is blinded (k + r n for a fresh 64-bit r: the same point, other bits). Points from a peer
// are checked to be on the curve before anything is computed with them (P-256 has cofactor 1, so that is the whole check).
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>

#include "fa/core/crypto.h"
#include "fa/core/types.h"

namespace fa::crypto::detail {

inline constexpr std::size_t kP256ScalarSize = 32;
inline constexpr std::size_t kP256PointSize = 65;  // 0x04 || X || Y
using P256Scalar = std::array<std::uint8_t, kP256ScalarSize>;
using P256Point = std::array<std::uint8_t, kP256PointSize>;
using P256Shared = std::array<std::uint8_t, 32>;
using P256Signature = std::array<std::uint8_t, 64>;  // r || s, big-endian

// True for 32 bytes holding a number from 1 to n-1.
bool p256_scalar_valid(ByteView d);

// A fresh private key from the system's random source.
Result<P256Scalar> p256_random_scalar();

// d*G. An Error for a scalar out of range.
Result<P256Point> p256_public_key(ByteView d);

// The X coordinate of d*P for the peer's point P (65 bytes, uncompressed). An Error for a point that is not on the curve.
Result<P256Shared> p256_shared_secret(ByteView d, ByteView peerPoint);

// ECDSA over a SHA-256 digest (32 bytes) with the nonce of RFC 6979 (HMAC-SHA256): the same key and digest give the same
// signature. The caller verifies it with the public key before it sends it anywhere (a disturbed computation).
Result<P256Signature> p256_sign_digest(ByteView d, ByteView digest);

}  // namespace fa::crypto::detail
