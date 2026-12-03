// RSASSA-PKCS1-v1_5 verification (RFC 8017, 8.2) over the Montgomery arithmetic of fa/core/detail/bignum.h. Public data
// only. The expected encoded message is built and compared whole, so no padding variant and no trailing byte passes.
#include <cstring>

#include "fa/core/detail/bignum.h"
#include "pubkey_internal.h"

namespace fa::crypto {

namespace {

using namespace detail;

// DigestInfo prefixes (RFC 8017, 9.2, note 1): the DER up to the digest itself.
struct Prefix {
    const std::uint8_t* bytes;
    std::size_t size;
};
const std::uint8_t kSha1Prefix[] = {0x30, 0x21, 0x30, 0x09, 0x06, 0x05, 0x2b, 0x0e,
                                    0x03, 0x02, 0x1a, 0x05, 0x00, 0x04, 0x14};
const std::uint8_t kSha256Prefix[] = {0x30, 0x31, 0x30, 0x0d, 0x06, 0x09, 0x60, 0x86, 0x48, 0x01,
                                      0x65, 0x03, 0x04, 0x02, 0x01, 0x05, 0x00, 0x04, 0x20};
const std::uint8_t kSha384Prefix[] = {0x30, 0x41, 0x30, 0x0d, 0x06, 0x09, 0x60, 0x86, 0x48, 0x01,
                                      0x65, 0x03, 0x04, 0x02, 0x02, 0x05, 0x00, 0x04, 0x30};
const std::uint8_t kSha512Prefix[] = {0x30, 0x51, 0x30, 0x0d, 0x06, 0x09, 0x60, 0x86, 0x48, 0x01,
                                      0x65, 0x03, 0x04, 0x02, 0x03, 0x05, 0x00, 0x04, 0x40};

Prefix prefix_of(HashAlg hash) {
    switch (hash) {
        case HashAlg::Sha1: return {kSha1Prefix, sizeof kSha1Prefix};
        case HashAlg::Sha256: return {kSha256Prefix, sizeof kSha256Prefix};
        case HashAlg::Sha384: return {kSha384Prefix, sizeof kSha384Prefix};
        case HashAlg::Sha512: return {kSha512Prefix, sizeof kSha512Prefix};
    }
    return {nullptr, 0};
}

}  // namespace

namespace pk {

Result<void> rsa_check_key(ByteView modulus, ByteView exponent) {
    Num n, e;
    const std::size_t nl = num_from_be(n, modulus);
    const std::size_t el = num_from_be(e, exponent);
    if (nl == 0)
        return make_error("the RSA modulus is larger than 4096 bits",
                          "This code verifies RSA keys of 2048 to 4096 bits.");
    const std::size_t bits = num_bits(n.data(), nl);
    if (bits < 2048 || bits > 4096)
        return make_error("the RSA modulus has " + std::to_string(bits) + " bits",
                          "This code verifies RSA keys of 2048 to 4096 bits; a shorter key is not safe.");
    if ((n[0] & 1) == 0)
        return make_error("the RSA modulus is even",
                          "A real RSA modulus is a product of two odd primes; the key is damaged.");
    if (el == 0 || el > 1 || (e[0] & 1) == 0 || e[0] < 3)
        return make_error("the RSA public exponent is not an odd number from 3 up to 32 bits",
                          "Real keys use 65537; the key is damaged or unusual.");
    return {};
}

}  // namespace pk

Result<void> rsa_pkcs1_verify(const PublicKey& key, HashAlg hash, ByteView message, ByteView signature) {
    if (key.kind != KeyKind::Rsa)
        return make_error("an RSA signature cannot be checked with an EC key",
                          "Use ecdsa_verify for an EC key, or give an RSA key.");
    if (auto r = pk::rsa_check_key(key.rsaModulus, key.rsaExponent); !r) return r;
    Num n, e, s;
    const std::size_t nl = num_from_be(n, key.rsaModulus);
    const std::size_t el = num_from_be(e, key.rsaExponent);
    const std::size_t k = (num_bits(n.data(), nl) + 7) / 8;
    if (signature.size() != k)
        return make_error("the RSA signature has " + std::to_string(signature.size()) +
                              " bytes but the key's modulus has " + std::to_string(k),
                          "An RSA signature is exactly as long as the modulus; check the key and that the signature "
                          "was not cut or padded.");
    const std::size_t sl = num_from_be(s, signature);
    if (sl == 0 || sl > nl || num_cmp_vartime(s.data(), n.data(), nl) >= 0)
        return make_error("the RSA signature is not smaller than the modulus", "The signature is forged or damaged.");
    Mont mont;
    if (!mont.init(n.data(), nl)) return make_error("the RSA modulus cannot be used", "The key is damaged.");
    Limb sm[kMaxLimbs], pm[kMaxLimbs], plain[kMaxLimbs];
    for (std::size_t i = 0; i < nl; ++i) plain[i] = i < sl ? s[i] : 0;
    mont.to_mont(sm, plain);
    mont.pow(pm, sm, e.data(), el, num_bits(e.data(), el));
    mont.from_mont(plain, pm);
    Bytes em(k);
    if (!num_to_be(plain, nl, em.data(), k))
        return make_error("the RSA signature does not match this key and this message",
                          "The message was changed, or it was signed with another key.");

    const Prefix prefix = prefix_of(hash);
    const Bytes digest = pk::hash_bytes(hash, message);
    const std::size_t tLen = prefix.size + digest.size();
    Bytes expected(k, 0xFF);
    expected[0] = 0x00;
    expected[1] = 0x01;
    expected[k - tLen - 1] = 0x00;
    std::memcpy(expected.data() + (k - tLen), prefix.bytes, prefix.size);
    std::memcpy(expected.data() + (k - digest.size()), digest.data(), digest.size());
    if (!constant_time_equal(em, expected))
        return make_error(
            "the RSA signature does not match this key and this message",
            "The message was changed, it was signed with another key, or the padding is not PKCS#1 v1.5.");
    return {};
}

}  // namespace fa::crypto
