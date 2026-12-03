// Fixed-size big numbers and Montgomery arithmetic for the public-key code (fa/core/pubkey.h: ECDSA P-256/P-384 and RSA
// verification) and for the RSA signing of fa_tooling (tools/common/src/rsa_sign.cpp).
//
// FOR core and fa_tooling ONLY; NOT AN ENGINE API. A number is a little-endian array of 32-bit limbs of at most
// `kMaxLimbs` (4096 bits, enough for RSA-4096 and the two curves), kept in std::array/stack buffers: no heap allocation in
// any operation. The caller passes the number of limbs (`len`) and every operand of one `Mont` has exactly the length of
// its modulus. 32-bit limbs with 64-bit products build the same with MSVC, GCC and Clang, 32-bit targets included.
//
// Constant time: `Mont::mul`, `add`, `sub` and `pow` take the same time and the same memory accesses for every value of
// their operands (the final subtraction of the modulus is a mask, the window of `pow` is picked by reading the whole
// table), so the RSA signing can use them with secret operands. `reduce` is constant time in the modulus and not in the
// value being reduced (it is meant for public inputs such as a padded message). The conversions between bytes and limbs
// and the comparisons named `_vartime` are for public data.
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>

#include "fa/core/crypto.h"

namespace fa::crypto::detail {

using Limb = std::uint32_t;
inline constexpr std::size_t kMaxLimbs = 128;  // 4096 bits
using Num = std::array<Limb, kMaxLimbs>;

// Reads a big-endian byte string into `out` (zero-filled above the value). Leading zero bytes are ignored. Returns the
// number of limbs the value needs (at least 1), or 0 when it does not fit in kMaxLimbs limbs.
std::size_t num_from_be(Num& out, ByteView be);

// Writes the value of `a` (len limbs) as exactly `size` big-endian bytes, left-padded with zeros. False when it does not fit.
bool num_to_be(const Limb* a, std::size_t len, std::uint8_t* out, std::size_t size);

// Number of significant bits (0 for zero). Variable time: for public values and for the public size of a secret.
std::size_t num_bits(const Limb* a, std::size_t len);

// -1, 0, 1 like memcmp, comparing two numbers of `len` limbs. Variable time.
int num_cmp_vartime(const Limb* a, const Limb* b, std::size_t len);

bool num_is_zero(const Limb* a, std::size_t len);

// out (alen + blen limbs) = a * b, schoolbook. `out` must not overlap a or b.
void num_mul_full(Limb* out, const Limb* a, std::size_t alen, const Limb* b, std::size_t blen);

// a (len limbs) -= `sub`, returns the borrow (1 when it went below zero). `a` may be the minuend of a longer expression.
Limb num_sub_small(Limb* a, std::size_t len, Limb sub);

// out = a + b over len limbs, returns the carry. `out` may alias a or b.
Limb num_add(Limb* out, const Limb* a, const Limb* b, std::size_t len);

class Mont {
public:
    // Sets up arithmetic modulo `modulus` (len limbs, len >= 1, odd, greater than 1, top limb non-zero). False when it does
    // not qualify. Costs about 64 * len^2 limb operations (RR is found by doubling), a couple of ms for 4096 bits.
    bool init(const Limb* modulus, std::size_t len);

    std::size_t len() const { return len_; }
    const Limb* modulus() const { return n_.data(); }

    // The Montgomery form of `a` (a < modulus): a * R mod n with R = 2^(32 len). `out` may alias `a`.
    void to_mont(Limb* out, const Limb* a) const;
    // Back from the Montgomery form. `out` may alias `a`.
    void from_mont(Limb* out, const Limb* a) const;
    // R mod n: the number 1 in Montgomery form.
    void one(Limb* out) const;

    // out = a * b / R mod n (a, b < n; both in Montgomery form gives the Montgomery form of the product). `out` may alias.
    void mul(Limb* out, const Limb* a, const Limb* b) const;
    // out = a + b mod n, a - b mod n (a, b < n). `out` may alias.
    void add(Limb* out, const Limb* a, const Limb* b) const;
    void sub(Limb* out, const Limb* a, const Limb* b) const;

    // out = base^exp mod n for `base` and `out` in Montgomery form. `exp` has `expLimbs` limbs and `expBits` bits are
    // processed from the top (so the caller fixes how many, and the time does not depend on the exponent's value): pass the
    // public bit length of the modulus or of the exponent. 4-bit windows, table read with a mask.
    void pow(Limb* out, const Limb* base, const Limb* exp, std::size_t expLimbs, std::size_t expBits) const;

    // Declares that the operands of this object's operations are secret: `mul`, `add` and `sub` then overwrite their scratch
    // buffers before they return (a little slower; the verification code, which has only public data, does not ask for it).
    // Call it before using the object; `init` keeps the setting.
    void mark_secret() { secret_ = true; }

    // Overwrites the modulus and the numbers derived from it (for a secret modulus such as an RSA prime: call it before the
    // object goes away; the object is not usable afterwards until `init` is called again).
    void wipe();

    // out (len limbs) = x mod n for x of `xlen` limbs (any length up to 2 * kMaxLimbs), plain (not Montgomery) numbers.
    void reduce(Limb* out, const Limb* x, std::size_t xlen) const;

private:
    std::array<Limb, kMaxLimbs> n_{};
    std::array<Limb, kMaxLimbs> rr_{};   // R^2 mod n
    std::array<Limb, kMaxLimbs> one_{};  // R mod n
    std::size_t len_ = 0;
    Limb n0inv_ = 0;  // -n^-1 mod 2^32
    bool secret_ = false;
};

}  // namespace fa::crypto::detail
