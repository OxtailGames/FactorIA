// The arithmetic under Ed25519: GF(2^255 - 19) in ten limbs of radix 2^25.5 (the representation of the "ref10"
// implementation: every product fits in a signed 64-bit integer, so no 128-bit type is needed and the code is the same on
// MSVC, GCC and Clang), the twisted Edwards curve with the unified addition formula, and scalars mod L.
//
// Constant time: nothing that depends on a secret is a branch condition, a table index or a variable shift. The scalar
// multiplication reads all 16 table entries for every window and picks one with masks. The functions marked "variable
// time" in the header are used on public data only. Right shifts of negative numbers are arithmetic (defined in C++20).
#include "ed25519_math.h"

#include <cstring>

#include "fa/core/crypto.h"

namespace fa::crypto::detail::ed {

namespace {

using std::int32_t;
using std::int64_t;
using std::uint32_t;
using std::uint64_t;
using std::uint8_t;

// The bit width of limb i: 26, 25, 26, 25, ... (255 bits in all).
constexpr int width(int i) { return (i & 1) ? 25 : 26; }

// ---- Field -------------------------------------------------------------------------------------------------------------

void fe_0(Fe& h) { std::memset(h.v, 0, sizeof h.v); }
void fe_1(Fe& h) {
    fe_0(h);
    h.v[0] = 1;
}
void fe_copy(Fe& h, const Fe& f) { std::memcpy(h.v, f.v, sizeof h.v); }

// Brings ten 64-bit partial sums (each below 2^62) back to limbs of their nominal size, h = t mod p.
void fe_reduce(Fe& h, int64_t t[10]) {
    for (int i = 0; i < 9; ++i) {
        const int64_t c = (t[i] + (int64_t(1) << (width(i) - 1))) >> width(i);
        t[i + 1] += c;
        t[i] -= c * (int64_t(1) << width(i));
    }
    int64_t c = (t[9] + (int64_t(1) << 24)) >> 25;  // 2^255 = 19 (mod p)
    t[0] += c * 19;
    t[9] -= c * (int64_t(1) << 25);
    c = (t[0] + (int64_t(1) << 25)) >> 26;
    t[1] += c;
    t[0] -= c * (int64_t(1) << 26);
    for (int i = 0; i < 10; ++i) h.v[i] = int32_t(t[i]);
}

void fe_add(Fe& h, const Fe& f, const Fe& g) {
    int64_t t[10];
    for (int i = 0; i < 10; ++i) t[i] = int64_t(f.v[i]) + g.v[i];
    fe_reduce(h, t);
}

void fe_sub(Fe& h, const Fe& f, const Fe& g) {
    int64_t t[10];
    for (int i = 0; i < 10; ++i) t[i] = int64_t(f.v[i]) - g.v[i];
    fe_reduce(h, t);
}

void fe_neg(Fe& h, const Fe& f) {
    for (int i = 0; i < 10; ++i) h.v[i] = -f.v[i];
}

// h = f * g. Inputs with limbs up to about 2^26.2 (what every function here returns); `h` may be `f` or `g`.
void fe_mul(Fe& h, const Fe& f, const Fe& g) {
    const int32_t f0 = f.v[0], f1 = f.v[1], f2 = f.v[2], f3 = f.v[3], f4 = f.v[4];
    const int32_t f5 = f.v[5], f6 = f.v[6], f7 = f.v[7], f8 = f.v[8], f9 = f.v[9];
    const int32_t g0 = g.v[0], g1 = g.v[1], g2 = g.v[2], g3 = g.v[3], g4 = g.v[4];
    const int32_t g5 = g.v[5], g6 = g.v[6], g7 = g.v[7], g8 = g.v[8], g9 = g.v[9];
    // 2^255 = 19 and two odd limbs (25.5 bits each) overlap by half a bit, so their product counts twice.
    const int32_t f1_2 = 2 * f1, f3_2 = 2 * f3, f5_2 = 2 * f5, f7_2 = 2 * f7, f9_2 = 2 * f9;
    const int32_t g1_19 = 19 * g1, g2_19 = 19 * g2, g3_19 = 19 * g3, g4_19 = 19 * g4, g5_19 = 19 * g5;
    const int32_t g6_19 = 19 * g6, g7_19 = 19 * g7, g8_19 = 19 * g8, g9_19 = 19 * g9;
    std::int64_t h0 = (std::int64_t)f0 * g0 + (std::int64_t)f1_2 * g9_19 + (std::int64_t)f2 * g8_19 +
                      (std::int64_t)f3_2 * g7_19 + (std::int64_t)f4 * g6_19 + (std::int64_t)f5_2 * g5_19 +
                      (std::int64_t)f6 * g4_19 + (std::int64_t)f7_2 * g3_19 + (std::int64_t)f8 * g2_19 +
                      (std::int64_t)f9_2 * g1_19;
    std::int64_t h1 = (std::int64_t)f0 * g1 + (std::int64_t)f1 * g0 + (std::int64_t)f2 * g9_19 +
                      (std::int64_t)f3 * g8_19 + (std::int64_t)f4 * g7_19 + (std::int64_t)f5 * g6_19 +
                      (std::int64_t)f6 * g5_19 + (std::int64_t)f7 * g4_19 + (std::int64_t)f8 * g3_19 +
                      (std::int64_t)f9 * g2_19;
    std::int64_t h2 = (std::int64_t)f0 * g2 + (std::int64_t)f1_2 * g1 + (std::int64_t)f2 * g0 +
                      (std::int64_t)f3_2 * g9_19 + (std::int64_t)f4 * g8_19 + (std::int64_t)f5_2 * g7_19 +
                      (std::int64_t)f6 * g6_19 + (std::int64_t)f7_2 * g5_19 + (std::int64_t)f8 * g4_19 +
                      (std::int64_t)f9_2 * g3_19;
    std::int64_t h3 = (std::int64_t)f0 * g3 + (std::int64_t)f1 * g2 + (std::int64_t)f2 * g1 + (std::int64_t)f3 * g0 +
                      (std::int64_t)f4 * g9_19 + (std::int64_t)f5 * g8_19 + (std::int64_t)f6 * g7_19 +
                      (std::int64_t)f7 * g6_19 + (std::int64_t)f8 * g5_19 + (std::int64_t)f9 * g4_19;
    std::int64_t h4 = (std::int64_t)f0 * g4 + (std::int64_t)f1_2 * g3 + (std::int64_t)f2 * g2 +
                      (std::int64_t)f3_2 * g1 + (std::int64_t)f4 * g0 + (std::int64_t)f5_2 * g9_19 +
                      (std::int64_t)f6 * g8_19 + (std::int64_t)f7_2 * g7_19 + (std::int64_t)f8 * g6_19 +
                      (std::int64_t)f9_2 * g5_19;
    std::int64_t h5 = (std::int64_t)f0 * g5 + (std::int64_t)f1 * g4 + (std::int64_t)f2 * g3 + (std::int64_t)f3 * g2 +
                      (std::int64_t)f4 * g1 + (std::int64_t)f5 * g0 + (std::int64_t)f6 * g9_19 +
                      (std::int64_t)f7 * g8_19 + (std::int64_t)f8 * g7_19 + (std::int64_t)f9 * g6_19;
    std::int64_t h6 = (std::int64_t)f0 * g6 + (std::int64_t)f1_2 * g5 + (std::int64_t)f2 * g4 +
                      (std::int64_t)f3_2 * g3 + (std::int64_t)f4 * g2 + (std::int64_t)f5_2 * g1 +
                      (std::int64_t)f6 * g0 + (std::int64_t)f7_2 * g9_19 + (std::int64_t)f8 * g8_19 +
                      (std::int64_t)f9_2 * g7_19;
    std::int64_t h7 = (std::int64_t)f0 * g7 + (std::int64_t)f1 * g6 + (std::int64_t)f2 * g5 + (std::int64_t)f3 * g4 +
                      (std::int64_t)f4 * g3 + (std::int64_t)f5 * g2 + (std::int64_t)f6 * g1 + (std::int64_t)f7 * g0 +
                      (std::int64_t)f8 * g9_19 + (std::int64_t)f9 * g8_19;
    std::int64_t h8 = (std::int64_t)f0 * g8 + (std::int64_t)f1_2 * g7 + (std::int64_t)f2 * g6 +
                      (std::int64_t)f3_2 * g5 + (std::int64_t)f4 * g4 + (std::int64_t)f5_2 * g3 +
                      (std::int64_t)f6 * g2 + (std::int64_t)f7_2 * g1 + (std::int64_t)f8 * g0 +
                      (std::int64_t)f9_2 * g9_19;
    std::int64_t h9 = (std::int64_t)f0 * g9 + (std::int64_t)f1 * g8 + (std::int64_t)f2 * g7 + (std::int64_t)f3 * g6 +
                      (std::int64_t)f4 * g5 + (std::int64_t)f5 * g4 + (std::int64_t)f6 * g3 + (std::int64_t)f7 * g2 +
                      (std::int64_t)f8 * g1 + (std::int64_t)f9 * g0;
    int64_t t[10] = {h0, h1, h2, h3, h4, h5, h6, h7, h8, h9};
    fe_reduce(h, t);
}

void fe_sq(Fe& h, const Fe& f) { fe_mul(h, f, f); }

// h = f^(2^n), n >= 1.
void fe_sqn(Fe& h, const Fe& f, int n) {
    fe_sq(h, f);
    for (int i = 1; i < n; ++i) fe_sq(h, h);
}

// Constant time: h = g when b is 1, h unchanged when 0.
void fe_cmov(Fe& h, const Fe& g, uint32_t b) {
    const int32_t mask = -int32_t(b);
    for (int i = 0; i < 10; ++i) h.v[i] ^= (h.v[i] ^ g.v[i]) & mask;
}

// Packs a fully reduced element (0 <= h < p) into 32 little-endian bytes.
void fe_tobytes(uint8_t s[32], const Fe& f) {
    int32_t h[10];
    for (int i = 0; i < 10; ++i) h[i] = f.v[i];
    // q = floor((h + 19) / 2^255): 0 or 1 (or -1 for a slightly negative h), found by carrying through all the limbs.
    int32_t q = (19 * h[9] + (int32_t(1) << 24)) >> 25;
    for (int i = 0; i < 10; ++i) q = (h[i] + q) >> width(i);
    h[0] += 19 * q;  // h - q * p, up to the bits above 255 that the carries drop
    for (int i = 0; i < 9; ++i) {
        const int32_t c = h[i] >> width(i);
        h[i + 1] += c;
        h[i] -= c * (int32_t(1) << width(i));
    }
    h[9] -= (h[9] >> 25) * (int32_t(1) << 25);
    uint64_t acc = 0;
    int bits = 0, n = 0;
    for (int i = 0; i < 10; ++i) {
        acc |= uint64_t(uint32_t(h[i])) << bits;
        bits += width(i);
        while (bits >= 8) {
            s[n++] = uint8_t(acc);
            acc >>= 8;
            bits -= 8;
        }
    }
    s[n] = uint8_t(acc);  // the 7 bits left: byte 31
}

// Unpacks 32 little-endian bytes; the top bit of byte 31 is ignored. The value is not reduced (it may be p..2^255-1).
void fe_frombytes(Fe& h, const uint8_t s[32]) {
    uint8_t b[32];
    std::memcpy(b, s, 32);
    b[31] &= 0x7f;
    uint64_t acc = 0;
    int bits = 0, n = 0;
    for (int i = 0; i < 10; ++i) {
        while (bits < width(i) && n < 32) {
            acc |= uint64_t(b[n++]) << bits;
            bits += 8;
        }
        h.v[i] = int32_t(acc & ((uint64_t(1) << width(i)) - 1));
        acc >>= width(i);
        bits -= width(i);
    }
}

// 1 when f = 0 (mod p), else 0.
uint32_t fe_iszero(const Fe& f) {
    uint8_t s[32];
    fe_tobytes(s, f);
    uint32_t acc = 0;
    for (int i = 0; i < 32; ++i) acc |= s[i];
    return uint32_t(((acc - 1) >> 8) & 1);  // acc is 0..255: acc - 1 wraps (bit 8 set) only for 0
}

// The low bit of the reduced value.
uint32_t fe_isnegative(const Fe& f) {
    uint8_t s[32];
    fe_tobytes(s, f);
    return s[0] & 1;
}

// z^(2^252 - 3): the exponent of the square root in ge_decode.
void fe_pow22523(Fe& out, const Fe& z) {
    Fe t0, t1, t2;
    fe_sq(t0, z);
    fe_sqn(t1, t0, 2);
    fe_mul(t1, z, t1);
    fe_mul(t0, t0, t1);
    fe_sq(t0, t0);
    fe_mul(t0, t1, t0);  // z^(2^5 - 1)
    fe_sqn(t1, t0, 5);
    fe_mul(t0, t1, t0);  // 2^10 - 1
    fe_sqn(t1, t0, 10);
    fe_mul(t1, t1, t0);  // 2^20 - 1
    fe_sqn(t2, t1, 20);
    fe_mul(t1, t2, t1);  // 2^40 - 1
    fe_sqn(t1, t1, 10);
    fe_mul(t0, t1, t0);  // 2^50 - 1
    fe_sqn(t1, t0, 50);
    fe_mul(t1, t1, t0);  // 2^100 - 1
    fe_sqn(t2, t1, 100);
    fe_mul(t1, t2, t1);  // 2^200 - 1
    fe_sqn(t1, t1, 50);
    fe_mul(t0, t1, t0);  // 2^250 - 1
    fe_sqn(t0, t0, 2);
    fe_mul(out, t0, z);  // 2^252 - 3
}

// z^(p - 2) = 1 / z.
void fe_invert(Fe& out, const Fe& z) {
    Fe t0, t1, t2, t3;
    fe_sq(t0, z);
    fe_sqn(t1, t0, 2);
    fe_mul(t1, z, t1);
    fe_mul(t0, t0, t1);  // z^11
    fe_sq(t2, t0);
    fe_mul(t1, t1, t2);  // 2^5 - 1
    fe_sqn(t2, t1, 5);
    fe_mul(t1, t2, t1);  // 2^10 - 1
    fe_sqn(t2, t1, 10);
    fe_mul(t2, t2, t1);  // 2^20 - 1
    fe_sqn(t3, t2, 20);
    fe_mul(t2, t3, t2);  // 2^40 - 1
    fe_sqn(t2, t2, 10);
    fe_mul(t1, t2, t1);  // 2^50 - 1
    fe_sqn(t2, t1, 50);
    fe_mul(t2, t2, t1);  // 2^100 - 1
    fe_sqn(t3, t2, 100);
    fe_mul(t2, t3, t2);  // 2^200 - 1
    fe_sqn(t2, t2, 50);
    fe_mul(t1, t2, t1);  // 2^250 - 1
    fe_sqn(t1, t1, 5);
    fe_mul(out, t1, t0);  // 2^255 - 21
}

// ---- Constants ---------------------------------------------------------------------------------------------------------

// d = -121665 / 121666 and sqrt(-1) = 2^((p-1)/4), little-endian; B is the encoding of y = 4/5 with x even.
constexpr uint8_t kD[32] = {0xa3, 0x78, 0x59, 0x13, 0xca, 0x4d, 0xeb, 0x75, 0xab, 0xd8, 0x41,
                            0x41, 0x4d, 0x0a, 0x70, 0x00, 0x98, 0xe8, 0x79, 0x77, 0x79, 0x40,
                            0xc7, 0x8c, 0x73, 0xfe, 0x6f, 0x2b, 0xee, 0x6c, 0x03, 0x52};
constexpr uint8_t kSqrtM1[32] = {0xb0, 0xa0, 0x0e, 0x4a, 0x27, 0x1b, 0xee, 0xc4, 0x78, 0xe4, 0x2f,
                                 0xad, 0x06, 0x18, 0x43, 0x2f, 0xa7, 0xd7, 0xfb, 0x3d, 0x99, 0x00,
                                 0x4d, 0x2b, 0x0b, 0xdf, 0xc1, 0x4f, 0x80, 0x24, 0x83, 0x2b};
constexpr uint8_t kBaseEncoding[32] = {0x58, 0x66, 0x66, 0x66, 0x66, 0x66, 0x66, 0x66, 0x66, 0x66, 0x66,
                                       0x66, 0x66, 0x66, 0x66, 0x66, 0x66, 0x66, 0x66, 0x66, 0x66, 0x66,
                                       0x66, 0x66, 0x66, 0x66, 0x66, 0x66, 0x66, 0x66, 0x66, 0x66};

}  // namespace

namespace {

// Built once, thread safely (function-local statics).
struct FieldConstants {
    Fe d, d2, sqrtm1;
    FieldConstants() {
        fe_frombytes(d, kD);
        fe_add(d2, d, d);
        fe_frombytes(sqrtm1, kSqrtM1);
    }
};
const FieldConstants& field_constants() {
    static const FieldConstants c;
    return c;
}
}  // namespace

// ---- Group -------------------------------------------------------------------------------------------------------------

namespace {

void ge_identity(Ge& h) {
    fe_0(h.X);
    fe_1(h.Y);
    fe_1(h.Z);
    fe_0(h.T);
}

void ge_cmov(Ge& h, const Ge& g, uint32_t b) {
    fe_cmov(h.X, g.X, b);
    fe_cmov(h.Y, g.Y, b);
    fe_cmov(h.Z, g.Z, b);
    fe_cmov(h.T, g.T, b);
}

}  // namespace

bool ge_decode(Ge& h, const uint8_t s[32]) {
    const FieldConstants& k = field_constants();
    // y must be below p = 2^255 - 19: bytes ed ff ... ff 7f (little-endian), top bit aside.
    {
        bool allOnes = (s[31] & 0x7f) == 0x7f;
        for (int i = 1; i < 31 && allOnes; ++i) allOnes = s[i] == 0xff;
        if (allOnes && s[0] >= 0xed) return false;
    }
    const uint32_t sign = s[31] >> 7;
    Fe y, u, v, v3, x, vxx, check, one;
    fe_frombytes(y, s);
    fe_1(one);
    fe_sq(u, y);
    fe_mul(v, u, k.d);
    fe_sub(u, u, one);  // u = y^2 - 1
    fe_add(v, v, one);  // v = d y^2 + 1
    fe_sq(v3, v);
    fe_mul(v3, v3, v);  // v^3
    fe_sq(x, v3);
    fe_mul(x, x, v);
    fe_mul(x, x, u);  // u v^7
    fe_pow22523(x, x);
    fe_mul(x, x, v3);
    fe_mul(x, x, u);  // x = u v^3 (u v^7)^((p-5)/8), a candidate for sqrt(u / v)
    fe_sq(vxx, x);
    fe_mul(vxx, vxx, v);
    fe_sub(check, vxx, u);
    if (!fe_iszero(check)) {
        fe_add(check, vxx, u);
        if (!fe_iszero(check)) return false;  // u / v is not a square: no such point
        fe_mul(x, x, k.sqrtm1);
    }
    if (fe_iszero(x) && sign) return false;  // "negative zero"
    if (fe_isnegative(x) != sign) fe_neg(x, x);
    fe_copy(h.X, x);
    fe_copy(h.Y, y);
    fe_1(h.Z);
    fe_mul(h.T, x, y);
    return true;
}

void ge_encode(uint8_t s[32], const Ge& h) {
    Fe zi, x, y;
    fe_invert(zi, h.Z);
    fe_mul(x, h.X, zi);
    fe_mul(y, h.Y, zi);
    fe_tobytes(s, y);
    s[31] ^= uint8_t(fe_isnegative(x) << 7);
}

void ge_add(Ge& r, const Ge& p, const Ge& q) {
    const FieldConstants& k = field_constants();
    Fe a, b, c, d, e, f, g, h, t0, t1;
    fe_sub(t0, p.Y, p.X);
    fe_sub(t1, q.Y, q.X);
    fe_mul(a, t0, t1);
    fe_add(t0, p.Y, p.X);
    fe_add(t1, q.Y, q.X);
    fe_mul(b, t0, t1);
    fe_mul(c, p.T, q.T);
    fe_mul(c, c, k.d2);
    fe_mul(d, p.Z, q.Z);
    fe_add(d, d, d);
    fe_sub(e, b, a);
    fe_sub(f, d, c);
    fe_add(g, d, c);
    fe_add(h, b, a);
    fe_mul(r.X, e, f);
    fe_mul(r.Y, g, h);
    fe_mul(r.T, e, h);
    fe_mul(r.Z, f, g);
}

void ge_neg(Ge& r, const Ge& p) {
    fe_neg(r.X, p.X);
    fe_copy(r.Y, p.Y);
    fe_copy(r.Z, p.Z);
    fe_neg(r.T, p.T);
}

bool ge_is_small_order(const Ge& p) {
    Ge q = p;
    for (int i = 0; i < 3; ++i) ge_add(q, q, q);  // [8]p
    return fe_iszero(q.X) != 0;                   // the identity (0, 1) and (0, -1) are the only points with x = 0
}

const Ge& ge_base() {
    static const Ge base = [] {
        Ge b;
        ge_decode(b, kBaseEncoding);
        return b;
    }();
    return base;
}

void ge_scalarmult(Ge& r, const uint8_t scalar[32], const Ge& p) {
    Ge table[16];
    ge_identity(table[0]);
    table[1] = p;
    for (int i = 2; i < 16; ++i) ge_add(table[i], table[i - 1], p);
    Ge acc, pick;
    ge_identity(acc);
    for (int w = 63; w >= 0; --w) {
        for (int i = 0; i < 4; ++i) ge_add(acc, acc, acc);
        const uint32_t digit = (scalar[w >> 1] >> ((w & 1) * 4)) & 15u;
        ge_identity(pick);
        for (uint32_t e = 0; e < 16; ++e) {
            const uint32_t diff = digit ^ e;                  // 0 only for the wanted entry
            const uint32_t isEqual = ((diff - 1) >> 31) & 1;  // 1 when diff == 0 (diff < 16 here)
            ge_cmov(pick, table[e], isEqual);
        }
        ge_add(acc, acc, pick);
    }
    r = acc;
    fa::crypto::secure_zero(&acc, sizeof acc);
    fa::crypto::secure_zero(&pick, sizeof pick);
}

// ---- Montgomery ladder -----------------------------------------------------------------------------------------------

namespace {

// Constant time: swaps f and g when b is 1.
void fe_cswap(Fe& f, Fe& g, uint32_t b) {
    const int32_t mask = -int32_t(b);
    for (int i = 0; i < 10; ++i) {
        const int32_t x = (f.v[i] ^ g.v[i]) & mask;
        f.v[i] ^= x;
        g.v[i] ^= x;
    }
}

// h = f * n for a small n (the curve constant (486662 - 2) / 4 = 121665).
void fe_mul_small(Fe& h, const Fe& f, int32_t n) {
    int64_t t[10];
    for (int i = 0; i < 10; ++i) t[i] = int64_t(f.v[i]) * n;
    fe_reduce(h, t);
}

}  // namespace

void montgomery_ladder(uint8_t out[32], const uint8_t scalar[32], const uint8_t u[32]) {
    Fe x1, x2, z2, x3, z3, a, aa, b, bb, e, c, d, da, cb, t;
    fe_frombytes(x1, u);
    fe_1(x2);
    fe_0(z2);
    fe_copy(x3, x1);
    fe_1(z3);
    uint32_t swap = 0;
    for (int bit = 254; bit >= 0; --bit) {
        const uint32_t k = (scalar[bit >> 3] >> (bit & 7)) & 1u;
        swap ^= k;
        fe_cswap(x2, x3, swap);
        fe_cswap(z2, z3, swap);
        swap = k;
        fe_add(a, x2, z2);
        fe_sq(aa, a);
        fe_sub(b, x2, z2);
        fe_sq(bb, b);
        fe_sub(e, aa, bb);
        fe_add(c, x3, z3);
        fe_sub(d, x3, z3);
        fe_mul(da, d, a);
        fe_mul(cb, c, b);
        fe_add(t, da, cb);
        fe_sq(x3, t);
        fe_sub(t, da, cb);
        fe_sq(t, t);
        fe_mul(z3, x1, t);
        fe_mul(x2, aa, bb);
        fe_mul_small(t, e, 121665);
        fe_add(t, aa, t);
        fe_mul(z2, e, t);
    }
    fe_cswap(x2, x3, swap);
    fe_cswap(z2, z3, swap);
    fe_invert(t, z2);  // 0 stays 0: a point of small order gives all zeros
    fe_mul(x2, x2, t);
    fe_tobytes(out, x2);
    for (Fe* f : {&x2, &z2, &x3, &z3, &a, &aa, &b, &bb, &e, &c, &d, &da, &cb, &t})
        fa::crypto::secure_zero(f->v, sizeof f->v);
}

// ---- Scalars -----------------------------------------------------------------------------------------------------------

namespace {

// L as eight little-endian 32-bit words.
constexpr uint32_t kL[8] = {0x5cf5d3edu, 0x5812631au, 0xa2f79cd6u, 0x14def9deu, 0, 0, 0, 0x10000000u};

void words_from_bytes(uint32_t* w, const uint8_t* b, int count) {
    for (int i = 0; i < count; ++i)
        w[i] = uint32_t(b[4 * i]) | (uint32_t(b[4 * i + 1]) << 8) | (uint32_t(b[4 * i + 2]) << 16) |
               (uint32_t(b[4 * i + 3]) << 24);
}

void words_to_bytes(uint8_t* b, const uint32_t* w, int count) {
    for (int i = 0; i < count; ++i)
        for (int j = 0; j < 4; ++j) b[4 * i + j] = uint8_t(w[i] >> (8 * j));
}

// r (below L, eight words) = x mod L for 16 little-endian words, one bit at a time: shift r left, add the bit, subtract L
// when r >= L. The subtraction is always computed and kept or dropped with a mask.
void reduce_words(uint32_t out[8], const uint32_t x[16]) {
    uint32_t r[8] = {0, 0, 0, 0, 0, 0, 0, 0};
    for (int bit = 511; bit >= 0; --bit) {
        uint32_t carry = (x[bit >> 5] >> (bit & 31)) & 1u;
        for (int i = 0; i < 8; ++i) {
            const uint32_t next = r[i] >> 31;
            r[i] = (r[i] << 1) | carry;
            carry = next;
        }
        uint32_t d[8];
        uint64_t borrow = 0;
        for (int i = 0; i < 8; ++i) {
            const uint64_t t = uint64_t(r[i]) - kL[i] - borrow;
            d[i] = uint32_t(t);
            borrow = (t >> 63) & 1;  // the subtraction wrapped
        }
        const uint32_t keepR = 0u - uint32_t(borrow);  // all ones when r < L
        for (int i = 0; i < 8; ++i) r[i] = (r[i] & keepR) | (d[i] & ~keepR);
    }
    std::memcpy(out, r, sizeof r);
}

}  // namespace

bool sc_is_canonical(const uint8_t s[32]) {
    uint32_t w[8];
    words_from_bytes(w, s, 8);
    for (int i = 7; i >= 0; --i) {
        if (w[i] < kL[i]) return true;
        if (w[i] > kL[i]) return false;
    }
    return false;  // equal to L
}

void sc_reduce(uint8_t out[32], const uint8_t in[64]) {
    uint32_t x[16], r[8];
    words_from_bytes(x, in, 16);
    reduce_words(r, x);
    words_to_bytes(out, r, 8);
    fa::crypto::secure_zero(x, sizeof x);
    fa::crypto::secure_zero(r, sizeof r);
}

void sc_muladd(uint8_t out[32], const uint8_t a[32], const uint8_t b[32], const uint8_t c[32]) {
    uint32_t aw[8], bw[8], cw[8], prod[16] = {}, r[8];
    words_from_bytes(aw, a, 8);
    words_from_bytes(bw, b, 8);
    words_from_bytes(cw, c, 8);
    for (int i = 0; i < 8; ++i) {
        uint64_t carry = 0;
        for (int j = 0; j < 8; ++j) {
            const uint64_t t = uint64_t(aw[i]) * bw[j] + prod[i + j] + carry;
            prod[i + j] = uint32_t(t);
            carry = t >> 32;
        }
        prod[i + 8] = uint32_t(carry);
    }
    uint64_t carry = 0;
    for (int i = 0; i < 16; ++i) {
        const uint64_t t = uint64_t(prod[i]) + (i < 8 ? cw[i] : 0u) + carry;
        prod[i] = uint32_t(t);
        carry = t >> 32;
    }
    reduce_words(r, prod);  // 512 bits: a * b + c must stay below 2^512 (a < 2^255, b < 2^253 and c < 2^253 do)
    words_to_bytes(out, r, 8);
    fa::crypto::secure_zero(aw, sizeof aw);
    fa::crypto::secure_zero(bw, sizeof bw);
    fa::crypto::secure_zero(cw, sizeof cw);
    fa::crypto::secure_zero(prod, sizeof prod);
    fa::crypto::secure_zero(r, sizeof r);
}

}  // namespace fa::crypto::detail::ed
