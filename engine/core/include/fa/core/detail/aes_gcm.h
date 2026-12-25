// AES-128-GCM (NIST SP 800-38D), the cipher every WebRTC end must have (DTLS 1.2, RFC 8827).
//
// FOR the real-time transport's WebRTC layer (fa_platform); NOT AN ENGINE API: files and saves use ChaCha20-Poly1305
// (fa/core/crypto.h).
//
// Constant time in the key and the data: the AES instructions of the CPU where it has them (x86 AES-NI, ARMv8), else a
// bitsliced AES whose S-box is computed (the inverse in GF(2^8) over 64 bytes at once), so no table is read at a secret
// place. GHASH walks the 128 powers H x^i and keeps each one under a mask.
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>

#include "fa/core/crypto.h"

namespace fa::crypto::detail {

inline constexpr std::size_t kAesGcmNonceSize = 12;
inline constexpr std::size_t kAesGcmTagSize = 16;

class Aes128Gcm {
public:
    // `key` is 16 bytes (a shorter one is padded with zeros). `portable` keeps to the bitsliced code (tests).
    explicit Aes128Gcm(ByteView key, bool portable = false);
    ~Aes128Gcm();
    Aes128Gcm(const Aes128Gcm&) = delete;
    Aes128Gcm& operator=(const Aes128Gcm&) = delete;

    // Writes the ciphertext (plain.size() bytes) and then the 16-byte tag to `out`. Never use a nonce twice with a key.
    void seal(const std::array<std::uint8_t, kAesGcmNonceSize>& nonce, ByteView aad, ByteView plain,
              std::uint8_t* out) const;
    // `sealed` is ciphertext and tag. Checks the tag first; writes sealed.size() - 16 bytes and returns true when it holds.
    bool open(const std::array<std::uint8_t, kAesGcmNonceSize>& nonce, ByteView aad, ByteView sealed,
              std::uint8_t* out) const;

    // Whether this CPU has AES instructions that are used.
    static bool hardware();

private:
    void encrypt4(const std::uint8_t in[64], std::uint8_t out[64]) const;  // four blocks
    void counter_mode(const std::array<std::uint8_t, kAesGcmNonceSize>& nonce, ByteView in, std::uint8_t* out) const;
    void tag_of(const std::array<std::uint8_t, kAesGcmNonceSize>& nonce, ByteView aad, ByteView cipher,
                std::uint8_t tag[16]) const;
    void ghash(std::uint64_t y[2], ByteView data) const;
    void ghash_block(std::uint64_t y[2], const std::uint8_t block[16]) const;

    std::array<std::uint8_t, 176> roundKeys_{};               // 11 round keys
    std::array<std::array<std::uint64_t, 2>, 128> powers_{};  // H x^i
    bool hardware_ = false;
};

}  // namespace fa::crypto::detail
