// AES-128-GCM (fa/core/detail/aes_gcm.h).
#include "fa/core/detail/aes_gcm.h"

#include <algorithm>
#include <cstring>

#if defined(__x86_64__) || defined(__i386__) || defined(_M_X64) || defined(_M_IX86)
#define FA_AES_X86 1
#include <wmmintrin.h>
#if defined(_MSC_VER)
#include <intrin.h>
#endif
#elif defined(__aarch64__)
#define FA_AES_ARM 1
#include <arm_neon.h>
#if defined(__linux__)
#include <sys/auxv.h>
#endif
#endif

#if defined(FA_AES_X86) && (defined(__GNUC__) || defined(__clang__))
#define FA_AES_TARGET __attribute__((target("aes,sse2")))
#elif defined(FA_AES_ARM) && defined(__clang__)
#define FA_AES_TARGET __attribute__((target("aes")))
#elif defined(FA_AES_ARM)
#define FA_AES_TARGET __attribute__((target("+crypto")))
#else
#define FA_AES_TARGET
#endif

namespace fa::crypto::detail {

namespace {

// ---- The S-box, computed over 64 bytes at once ----------------------------------------------------------------------
//
// Bit b of byte i is bit i of word b. A byte of the field is a polynomial over GF(2) modulo x^8 + x^4 + x^3 + x + 1.

using Slices = std::array<std::uint64_t, 8>;

Slices reduce(std::array<std::uint64_t, 15>& c) {
    for (int k = 14; k >= 8; --k) {  // x^8 = x^4 + x^3 + x + 1
        const std::size_t at = static_cast<std::size_t>(k - 8);
        c[at + 4] ^= c[static_cast<std::size_t>(k)];
        c[at + 3] ^= c[static_cast<std::size_t>(k)];
        c[at + 1] ^= c[static_cast<std::size_t>(k)];
        c[at] ^= c[static_cast<std::size_t>(k)];
    }
    Slices out{};
    std::copy(c.begin(), c.begin() + 8, out.begin());
    return out;
}

Slices multiply(const Slices& a, const Slices& b) {
    std::array<std::uint64_t, 15> c{};
    for (std::size_t i = 0; i < 8; ++i)
        for (std::size_t j = 0; j < 8; ++j) c[i + j] ^= a[i] & b[j];
    return reduce(c);
}

Slices square(const Slices& a) {
    std::array<std::uint64_t, 15> c{};
    for (std::size_t i = 0; i < 8; ++i) c[2 * i] = a[i];
    return reduce(c);
}

// The bits of each byte of a word swapped with its bytes: byte b of the result has bit b of the eight bytes of `x`.
std::uint64_t transpose8(std::uint64_t x) {
    std::uint64_t t = (x ^ (x >> 7)) & 0x00AA00AA00AA00AAull;
    x ^= t ^ (t << 7);
    t = (x ^ (x >> 14)) & 0x0000CCCC0000CCCCull;
    x ^= t ^ (t << 14);
    t = (x ^ (x >> 28)) & 0x00000000F0F0F0F0ull;
    x ^= t ^ (t << 28);
    return x;
}

void sub_bytes(std::uint8_t* bytes, std::size_t count) {  // count <= 64, a multiple of 8 or padded by the caller
    Slices x{};
    const std::size_t groups = (count + 7) / 8;
    for (std::size_t g = 0; g < groups; ++g) {
        std::uint64_t w = 0;
        for (std::size_t j = 0; j < 8 && g * 8 + j < count; ++j)
            w |= std::uint64_t(bytes[g * 8 + j]) << (8 * j);
        w = transpose8(w);
        for (std::size_t b = 0; b < 8; ++b) x[b] |= ((w >> (8 * b)) & 0xFF) << (8 * g);
    }
    // x^254 is the inverse (and 0 stays 0).
    const Slices x2 = square(x);
    const Slices x3 = multiply(x2, x);
    const Slices x12 = square(square(x3));
    const Slices x15 = multiply(x12, x3);
    const Slices x240 = square(square(square(square(x15))));
    const Slices inverse = multiply(multiply(x240, x12), x2);
    Slices s{};
    for (std::size_t i = 0; i < 8; ++i) {
        s[i] = inverse[i] ^ inverse[(i + 4) % 8] ^ inverse[(i + 5) % 8] ^ inverse[(i + 6) % 8] ^ inverse[(i + 7) % 8];
        if ((0x63u >> i) & 1u) s[i] = ~s[i];
    }
    for (std::size_t g = 0; g < groups; ++g) {
        std::uint64_t w = 0;
        for (std::size_t b = 0; b < 8; ++b) w |= ((s[b] >> (8 * g)) & 0xFF) << (8 * b);
        w = transpose8(w);
        for (std::size_t j = 0; j < 8 && g * 8 + j < count; ++j)
            bytes[g * 8 + j] = static_cast<std::uint8_t>(w >> (8 * j));
    }
}

std::uint8_t xtime(std::uint8_t a) { return static_cast<std::uint8_t>((a << 1) ^ ((a >> 7) * 0x1B)); }

void shift_rows_and_mix(std::uint8_t* s, bool mix) {
    std::uint8_t t[16];
    for (int c = 0; c < 4; ++c)
        for (int r = 0; r < 4; ++r) t[4 * c + r] = s[4 * ((c + r) % 4) + r];
    if (!mix) {
        std::memcpy(s, t, 16);
        return;
    }
    for (int c = 0; c < 4; ++c) {
        const std::uint8_t* a = t + 4 * c;
        const std::uint8_t all = static_cast<std::uint8_t>(a[0] ^ a[1] ^ a[2] ^ a[3]);
        for (int r = 0; r < 4; ++r)
            s[4 * c + r] =
                static_cast<std::uint8_t>(a[r] ^ all ^ xtime(static_cast<std::uint8_t>(a[r] ^ a[(r + 1) % 4])));
    }
}

#if defined(FA_AES_X86)
bool cpu_has_aes() {
#if defined(_MSC_VER) && !defined(__clang__)
    int info[4] = {};
    __cpuid(info, 1);
    return (info[2] & (1 << 25)) != 0;
#else
    return __builtin_cpu_supports("aes") != 0;
#endif
}

FA_AES_TARGET void hardware_encrypt4(const std::uint8_t* keys, const std::uint8_t* in, std::uint8_t* out) {
    __m128i s[4];
    const __m128i first = _mm_loadu_si128(reinterpret_cast<const __m128i*>(keys));
    for (int i = 0; i < 4; ++i)
        s[i] = _mm_xor_si128(_mm_loadu_si128(reinterpret_cast<const __m128i*>(in + 16 * i)), first);
    for (int round = 1; round < 10; ++round) {
        const __m128i k = _mm_loadu_si128(reinterpret_cast<const __m128i*>(keys + 16 * round));
        for (int i = 0; i < 4; ++i) s[i] = _mm_aesenc_si128(s[i], k);
    }
    const __m128i last = _mm_loadu_si128(reinterpret_cast<const __m128i*>(keys + 160));
    for (int i = 0; i < 4; ++i)
        _mm_storeu_si128(reinterpret_cast<__m128i*>(out + 16 * i), _mm_aesenclast_si128(s[i], last));
}
#elif defined(FA_AES_ARM)
bool cpu_has_aes() {
#if defined(__APPLE__)
    return true;
#elif defined(__linux__)
    return (getauxval(AT_HWCAP) & (1ul << 3)) != 0;  // HWCAP_AES
#else
    return false;
#endif
}

FA_AES_TARGET void hardware_encrypt4(const std::uint8_t* keys, const std::uint8_t* in, std::uint8_t* out) {
    for (int i = 0; i < 4; ++i) {
        uint8x16_t s = vld1q_u8(in + 16 * i);
        for (int round = 0; round < 9; ++round) s = vaesmcq_u8(vaeseq_u8(s, vld1q_u8(keys + 16 * round)));
        s = veorq_u8(vaeseq_u8(s, vld1q_u8(keys + 144)), vld1q_u8(keys + 160));
        vst1q_u8(out + 16 * i, s);
    }
}
#else
bool cpu_has_aes() { return false; }
void hardware_encrypt4(const std::uint8_t*, const std::uint8_t*, std::uint8_t*) {}
#endif

std::uint64_t load_be64(const std::uint8_t* p) {
    std::uint64_t v = 0;
    for (int i = 0; i < 8; ++i) v = (v << 8) | p[i];
    return v;
}

void store_be64(std::uint64_t v, std::uint8_t* p) {
    for (int i = 0; i < 8; ++i) p[i] = static_cast<std::uint8_t>(v >> (56 - 8 * i));
}

}  // namespace

bool Aes128Gcm::hardware() {
    static const bool has = cpu_has_aes();
    return has;
}

Aes128Gcm::Aes128Gcm(ByteView key, bool portable) : hardware_(!portable && hardware()) {
    // Key expansion (FIPS 197, 5.2).
    std::copy_n(key.begin(), std::min<std::size_t>(key.size(), 16), roundKeys_.begin());
    std::uint8_t rcon = 1;
    for (std::size_t at = 16; at < roundKeys_.size(); at += 4) {
        std::uint8_t word[4] = {roundKeys_[at - 4], roundKeys_[at - 3], roundKeys_[at - 2], roundKeys_[at - 1]};
        if (at % 16 == 0) {
            const std::uint8_t head = word[0];
            word[0] = word[1];
            word[1] = word[2];
            word[2] = word[3];
            word[3] = head;
            sub_bytes(word, 4);
            word[0] = static_cast<std::uint8_t>(word[0] ^ rcon);
            rcon = xtime(rcon);
        }
        for (std::size_t i = 0; i < 4; ++i)
            roundKeys_[at + i] = static_cast<std::uint8_t>(roundKeys_[at - 16 + i] ^ word[i]);
    }
    const std::uint8_t zero[64] = {};
    std::uint8_t h[64];
    encrypt4(zero, h);
    std::uint64_t hi = load_be64(h), lo = load_be64(h + 8);
    for (auto& power : powers_) {  // in GCM's bit order, times x is a shift to the right
        power = {hi, lo};
        const std::uint64_t carry = 0 - (lo & 1);
        lo = (lo >> 1) | (hi << 63);
        hi = (hi >> 1) ^ (carry & 0xE100000000000000ull);
    }
    secure_zero(h, sizeof h);
}

Aes128Gcm::~Aes128Gcm() {
    secure_zero(roundKeys_);
    secure_zero(powers_.data(), sizeof powers_);
}

void Aes128Gcm::encrypt4(const std::uint8_t in[64], std::uint8_t out[64]) const {
    if (hardware_) {
        hardware_encrypt4(roundKeys_.data(), in, out);
        return;
    }
    std::uint8_t s[64];
    for (std::size_t i = 0; i < 64; ++i) s[i] = static_cast<std::uint8_t>(in[i] ^ roundKeys_[i % 16]);
    for (std::size_t round = 1; round <= 10; ++round) {
        sub_bytes(s, 64);
        for (std::size_t block = 0; block < 4; ++block) shift_rows_and_mix(s + 16 * block, round < 10);
        for (std::size_t i = 0; i < 64; ++i) s[i] = static_cast<std::uint8_t>(s[i] ^ roundKeys_[16 * round + i % 16]);
    }
    std::memcpy(out, s, 64);
}

void Aes128Gcm::counter_mode(const std::array<std::uint8_t, kAesGcmNonceSize>& nonce, ByteView in,
                             std::uint8_t* out) const {
    std::uint8_t blocks[64], stream[64];
    std::uint32_t counter = 2;  // 1 is the tag's
    for (std::size_t at = 0; at < in.size(); at += 64) {
        for (std::size_t b = 0; b < 4; ++b, ++counter) {
            std::memcpy(blocks + 16 * b, nonce.data(), kAesGcmNonceSize);
            for (std::size_t i = 0; i < 4; ++i)
                blocks[16 * b + 12 + i] = static_cast<std::uint8_t>(counter >> (24 - 8 * i));
        }
        encrypt4(blocks, stream);
        const std::size_t n = std::min<std::size_t>(64, in.size() - at);
        for (std::size_t i = 0; i < n; ++i) out[at + i] = static_cast<std::uint8_t>(in[at + i] ^ stream[i]);
    }
    secure_zero(stream, sizeof stream);
}

void Aes128Gcm::ghash_block(std::uint64_t y[2], const std::uint8_t block[16]) const {
    const std::uint64_t x[2] = {y[0] ^ load_be64(block), y[1] ^ load_be64(block + 8)};
    std::uint64_t hi = 0, lo = 0;
    for (std::size_t i = 0; i < 128; ++i) {
        const std::uint64_t mask = 0 - ((x[i / 64] >> (63 - i % 64)) & 1);
        hi ^= powers_[i][0] & mask;
        lo ^= powers_[i][1] & mask;
    }
    y[0] = hi;
    y[1] = lo;
}

void Aes128Gcm::ghash(std::uint64_t y[2], ByteView data) const {
    std::size_t at = 0;
    for (; data.size() - at >= 16; at += 16) ghash_block(y, data.data() + at);
    if (at < data.size()) {
        std::uint8_t last[16] = {};
        std::memcpy(last, data.data() + at, data.size() - at);
        ghash_block(y, last);
    }
}

void Aes128Gcm::tag_of(const std::array<std::uint8_t, kAesGcmNonceSize>& nonce, ByteView aad, ByteView cipher,
                       std::uint8_t tag[16]) const {
    std::uint64_t y[2] = {0, 0};
    ghash(y, aad);
    ghash(y, cipher);
    std::uint8_t lengths[16];
    store_be64(std::uint64_t(aad.size()) * 8, lengths);
    store_be64(std::uint64_t(cipher.size()) * 8, lengths + 8);
    ghash_block(y, lengths);
    std::uint8_t first[64] = {}, stream[64];
    std::memcpy(first, nonce.data(), kAesGcmNonceSize);
    first[15] = 1;
    encrypt4(first, stream);
    std::uint8_t s[16];
    store_be64(y[0], s);
    store_be64(y[1], s + 8);
    for (std::size_t i = 0; i < 16; ++i) tag[i] = static_cast<std::uint8_t>(s[i] ^ stream[i]);
}

void Aes128Gcm::seal(const std::array<std::uint8_t, kAesGcmNonceSize>& nonce, ByteView aad, ByteView plain,
                     std::uint8_t* out) const {
    counter_mode(nonce, plain, out);
    tag_of(nonce, aad, ByteView(out, plain.size()), out + plain.size());
}

bool Aes128Gcm::open(const std::array<std::uint8_t, kAesGcmNonceSize>& nonce, ByteView aad, ByteView sealed,
                     std::uint8_t* out) const {
    if (sealed.size() < kAesGcmTagSize) return false;
    const ByteView cipher = sealed.first(sealed.size() - kAesGcmTagSize);
    std::uint8_t tag[16];
    tag_of(nonce, aad, cipher, tag);
    if (!constant_time_equal(ByteView(tag, 16), sealed.last(kAesGcmTagSize))) return false;
    counter_mode(nonce, cipher, out);
    return true;
}

}  // namespace fa::crypto::detail
