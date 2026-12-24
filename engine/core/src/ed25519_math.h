// The arithmetic under Ed25519 and X25519 (ed25519_math.cpp): the field GF(2^255 - 19), the curve in extended coordinates,
// the Montgomery ladder and the scalars mod the group order L. Private to fa_core: use fa/core/crypto.h or
// fa/core/detail/ed25519_internal.h.
#pragma once

#include <cstdint>

namespace fa::crypto::detail::ed {

// A field element: ten signed limbs of radix 2^25.5 (26, 25, 26, 25... bits), always kept near their nominal size.
struct Fe {
    std::int32_t v[10];
};

// A point of the curve -x^2 + y^2 = 1 + d x^2 y^2 in extended coordinates (x = X/Z, y = Y/Z, xy = T/Z).
struct Ge {
    Fe X, Y, Z, T;
};

// ---- Group -------------------------------------------------------------------------------------------------------------

// The base point B.
const Ge& ge_base();
// Decodes 32 bytes (RFC 8032, 5.1.3). False when y is not below 2^255 - 19, when x does not exist, or when the sign bit
// is set for x = 0. Variable time: for PUBLIC data only (keys and signatures being verified).
bool ge_decode(Ge& out, const std::uint8_t in[32]);
// The 32-byte encoding of the point (y, with the parity of x in the top bit).
void ge_encode(std::uint8_t out[32], const Ge& p);
// r = p + q. Complete: any two points, equal or not, the identity included. `r` may be `p` or `q`.
void ge_add(Ge& r, const Ge& p, const Ge& q);
// -p.
void ge_neg(Ge& r, const Ge& p);
// [8]p is the identity. Variable time: public points only.
bool ge_is_small_order(const Ge& p);
// r = [scalar] p for a 256-bit little-endian scalar (any value, not only below L). Constant time in `scalar` and in `p`:
// fixed 4-bit windows over all 64 digits with a table lookup that reads every entry. `r` must not be `p`.
void ge_scalarmult(Ge& r, const std::uint8_t scalar[32], const Ge& p);

// ---- Montgomery ladder (X25519) ----------------------------------------------------------------------------------------

// The u coordinate of [scalar] P, for the point P of Curve25519 with u coordinate `u` (RFC 7748, section 5). `scalar` is
// used as it is (the caller clamps it); the top bit of `u` is ignored. Constant time in `scalar`.
void montgomery_ladder(std::uint8_t out[32], const std::uint8_t scalar[32], const std::uint8_t u[32]);

// ---- Scalars mod L = 2^252 + 27742317777372353535851937790883648493 --------------------------------------------------

// True when the 32 little-endian bytes are below L. Variable time (a signature's S is public).
bool sc_is_canonical(const std::uint8_t s[32]);
// out = in mod L, for a 512-bit little-endian `in`. Constant time.
void sc_reduce(std::uint8_t out[32], const std::uint8_t in[64]);
// out = (a * b + c) mod L, all 256-bit little-endian; a * b + c must stay below 2^512 (a value below L times a clamped secret scalar,
// below 2^255, plus a value below L, does; ed25519_sign calls it as (k, a, r)). Constant time.
void sc_muladd(std::uint8_t out[32], const std::uint8_t a[32], const std::uint8_t b[32], const std::uint8_t c[32]);

}  // namespace fa::crypto::detail::ed
