// Fixed-size big numbers and Montgomery arithmetic (fa/core/detail/bignum.h). 32-bit limbs, 64-bit products.
#include "fa/core/detail/bignum.h"

#include <cstring>

namespace fa::crypto::detail {

using Wide = std::uint64_t;

std::size_t num_from_be(Num& out, ByteView be) {
    out.fill(0);
    std::size_t skip = 0;
    while (skip < be.size() && be[skip] == 0) ++skip;
    const std::size_t nb = be.size() - skip;
    if (nb > kMaxLimbs * 4) return 0;
    for (std::size_t k = 0; k < nb; ++k) {
        const std::uint8_t byte = be[be.size() - 1 - k];
        out[k / 4] |= Limb(byte) << (8 * (k % 4));
    }
    const std::size_t limbs = (nb + 3) / 4;
    return limbs == 0 ? 1 : limbs;
}

bool num_to_be(const Limb* a, std::size_t len, std::uint8_t* out, std::size_t size) {
    for (std::size_t k = 0; k < len * 4; ++k) {
        const std::uint8_t byte = std::uint8_t(a[k / 4] >> (8 * (k % 4)));
        if (k < size)
            out[size - 1 - k] = byte;
        else if (byte != 0)
            return false;
    }
    for (std::size_t k = len * 4; k < size; ++k) out[size - 1 - k] = 0;
    return true;
}

std::size_t num_bits(const Limb* a, std::size_t len) {
    while (len > 0 && a[len - 1] == 0) --len;
    if (len == 0) return 0;
    std::size_t bits = len * 32;
    for (Limb top = a[len - 1]; (top & 0x80000000u) == 0; top <<= 1) --bits;
    return bits;
}

int num_cmp_vartime(const Limb* a, const Limb* b, std::size_t len) {
    for (std::size_t i = len; i-- > 0;) {
        if (a[i] != b[i]) return a[i] < b[i] ? -1 : 1;
    }
    return 0;
}

bool num_is_zero(const Limb* a, std::size_t len) {
    Limb acc = 0;
    for (std::size_t i = 0; i < len; ++i) acc |= a[i];
    return acc == 0;
}

void num_mul_full(Limb* out, const Limb* a, std::size_t alen, const Limb* b, std::size_t blen) {
    std::memset(out, 0, (alen + blen) * sizeof(Limb));
    for (std::size_t i = 0; i < alen; ++i) {
        Wide carry = 0;
        for (std::size_t j = 0; j < blen; ++j) {
            const Wide v = Wide(a[i]) * b[j] + out[i + j] + carry;
            out[i + j] = Limb(v);
            carry = v >> 32;
        }
        out[i + blen] = Limb(carry);
    }
}

Limb num_sub_small(Limb* a, std::size_t len, Limb sub) {
    Wide borrow = sub;
    for (std::size_t i = 0; i < len && borrow != 0; ++i) {
        const Wide v = Wide(a[i]) - borrow;
        a[i] = Limb(v);
        borrow = (v >> 32) & 1;
    }
    return Limb(borrow);
}

Limb num_add(Limb* out, const Limb* a, const Limb* b, std::size_t len) {
    Wide carry = 0;
    for (std::size_t i = 0; i < len; ++i) {
        const Wide v = Wide(a[i]) + b[i] + carry;
        out[i] = Limb(v);
        carry = v >> 32;
    }
    return Limb(carry);
}

// ---- Mont -----------------------------------------------------------------------------------------------------------

bool Mont::init(const Limb* modulus, std::size_t len) {
    if (len == 0 || len > kMaxLimbs || (modulus[0] & 1) == 0 || modulus[len - 1] == 0) return false;
    if (len == 1 && modulus[0] == 1) return false;
    len_ = len;
    n_.fill(0);
    std::memcpy(n_.data(), modulus, len * sizeof(Limb));
    // -n^-1 mod 2^32 by Newton's iteration (each step doubles the correct bits; n0 is its own inverse mod 8).
    Limb inv = modulus[0];
    for (int i = 0; i < 5; ++i) inv *= 2 - modulus[0] * inv;
    n0inv_ = Limb(0) - inv;
    // R mod n and R^2 mod n by doubling 1 (mod n) 32 len times, then another 32 len times.
    one_.fill(0);
    one_[0] = 1;
    for (std::size_t i = 0; i < 32 * len; ++i) add(one_.data(), one_.data(), one_.data());
    rr_ = one_;
    for (std::size_t i = 0; i < 32 * len; ++i) add(rr_.data(), rr_.data(), rr_.data());
    return true;
}

void Mont::to_mont(Limb* out, const Limb* a) const { mul(out, a, rr_.data()); }

void Mont::from_mont(Limb* out, const Limb* a) const {
    Limb plainOne[kMaxLimbs] = {1};
    mul(out, a, plainOne);
}

void Mont::one(Limb* out) const { std::memcpy(out, one_.data(), len_ * sizeof(Limb)); }

void Mont::mul(Limb* out, const Limb* a, const Limb* b) const {
    const std::size_t len = len_;
    Limb t[kMaxLimbs + 2] = {};
    for (std::size_t i = 0; i < len; ++i) {
        Wide carry = 0;
        for (std::size_t j = 0; j < len; ++j) {
            const Wide v = Wide(t[j]) + Wide(a[j]) * b[i] + carry;
            t[j] = Limb(v);
            carry = v >> 32;
        }
        Wide v = Wide(t[len]) + carry;
        t[len] = Limb(v);
        t[len + 1] = Limb(v >> 32);
        const Limb m = t[0] * n0inv_;
        v = Wide(t[0]) + Wide(m) * n_[0];
        carry = v >> 32;
        for (std::size_t j = 1; j < len; ++j) {
            v = Wide(t[j]) + Wide(m) * n_[j] + carry;
            t[j - 1] = Limb(v);
            carry = v >> 32;
        }
        v = Wide(t[len]) + carry;
        t[len - 1] = Limb(v);
        t[len] = t[len + 1] + Limb(v >> 32);
    }
    // t < 2n: subtract n once, under a mask.
    Limb d[kMaxLimbs];
    Wide borrow = 0;
    for (std::size_t i = 0; i < len; ++i) {
        const Wide v = Wide(t[i]) - n_[i] - borrow;
        d[i] = Limb(v);
        borrow = (v >> 32) & 1;
    }
    const Limb useD = Limb((t[len] != 0) | (borrow ^ 1));
    const Limb mask = Limb(0) - useD;
    for (std::size_t i = 0; i < len; ++i) out[i] = (d[i] & mask) | (t[i] & ~mask);
    if (secret_) {  // the scratch held values derived from secrets: leave nothing on the stack
        secure_zero(t, (len + 2) * sizeof(Limb));
        secure_zero(d, len * sizeof(Limb));
    }
}

void Mont::add(Limb* out, const Limb* a, const Limb* b) const {
    const std::size_t len = len_;
    Limb s[kMaxLimbs], d[kMaxLimbs];
    Wide carry = 0;
    for (std::size_t i = 0; i < len; ++i) {
        const Wide v = Wide(a[i]) + b[i] + carry;
        s[i] = Limb(v);
        carry = v >> 32;
    }
    Wide borrow = 0;
    for (std::size_t i = 0; i < len; ++i) {
        const Wide v = Wide(s[i]) - n_[i] - borrow;
        d[i] = Limb(v);
        borrow = (v >> 32) & 1;
    }
    const Limb useD = Limb(carry | (borrow ^ 1));
    const Limb mask = Limb(0) - useD;
    for (std::size_t i = 0; i < len; ++i) out[i] = (d[i] & mask) | (s[i] & ~mask);
    if (secret_) {
        secure_zero(s, len * sizeof(Limb));
        secure_zero(d, len * sizeof(Limb));
    }
}

void Mont::sub(Limb* out, const Limb* a, const Limb* b) const {
    const std::size_t len = len_;
    Limb d[kMaxLimbs], s[kMaxLimbs];
    Wide borrow = 0;
    for (std::size_t i = 0; i < len; ++i) {
        const Wide v = Wide(a[i]) - b[i] - borrow;
        d[i] = Limb(v);
        borrow = (v >> 32) & 1;
    }
    Wide carry = 0;
    for (std::size_t i = 0; i < len; ++i) {
        const Wide v = Wide(d[i]) + n_[i] + carry;
        s[i] = Limb(v);
        carry = v >> 32;
    }
    const Limb mask = Limb(0) - Limb(borrow);
    for (std::size_t i = 0; i < len; ++i) out[i] = (s[i] & mask) | (d[i] & ~mask);
    if (secret_) {
        secure_zero(s, len * sizeof(Limb));
        secure_zero(d, len * sizeof(Limb));
    }
}

void Mont::pow(Limb* out, const Limb* base, const Limb* exp, std::size_t expLimbs, std::size_t expBits) const {
    const std::size_t len = len_;
    Limb table[16][kMaxLimbs];
    one(table[0]);
    std::memcpy(table[1], base, len * sizeof(Limb));
    for (std::size_t i = 2; i < 16; ++i) mul(table[i], table[i - 1], base);
    Limb acc[kMaxLimbs], pick[kMaxLimbs];
    one(acc);
    const std::size_t windows = (expBits + 3) / 4;
    for (std::size_t w = windows; w-- > 0;) {
        for (int k = 0; k < 4; ++k) mul(acc, acc, acc);
        const std::size_t bit = 4 * w;
        const std::size_t limb = bit / 32;
        const Limb digit = limb < expLimbs ? (exp[limb] >> (bit % 32)) & 15 : 0;
        std::memset(pick, 0, len * sizeof(Limb));
        for (Limb i = 0; i < 16; ++i) {
            const Limb x = i ^ digit;  // 0 only for the entry we want
            const Limb mask = Limb(0) - Limb(((x | (Limb(0) - x)) >> 31) ^ 1);
            for (std::size_t j = 0; j < len; ++j) pick[j] |= table[i][j] & mask;
        }
        mul(acc, acc, pick);
    }
    std::memcpy(out, acc, len * sizeof(Limb));
    secure_zero(table, sizeof table);
    secure_zero(acc, sizeof acc);
    secure_zero(pick, sizeof pick);
}

void Mont::wipe() {
    secure_zero(n_.data(), sizeof(Limb) * n_.size());
    secure_zero(rr_.data(), sizeof(Limb) * rr_.size());
    secure_zero(one_.data(), sizeof(Limb) * one_.size());
    len_ = 0;
    n0inv_ = 0;
    secret_ = false;
}

void Mont::reduce(Limb* out, const Limb* x, std::size_t xlen) const {
    Limb r[kMaxLimbs] = {};
    Limb plainOne[kMaxLimbs] = {1};
    const std::size_t bits = num_bits(x, xlen);
    for (std::size_t i = bits; i-- > 0;) {
        add(r, r, r);
        if ((x[i / 32] >> (i % 32)) & 1) add(r, r, plainOne);
    }
    std::memcpy(out, r, len_ * sizeof(Limb));
    if (secret_) secure_zero(r, sizeof r);  // the value being reduced may be secret (an RSA blinding number's residues)
}

}  // namespace fa::crypto::detail
