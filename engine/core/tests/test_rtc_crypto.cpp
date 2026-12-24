// AES-128-GCM and P-256 against published vectors.
#include <doctest.h>

#include <algorithm>
#include <string_view>

#include "fa/core/crypto.h"
#include "fa/core/detail/aes_gcm.h"
#include "fa/core/detail/p256.h"
#include "fa/core/pubkey.h"

using namespace fa;
using crypto::Bytes;
using crypto::ByteView;
namespace ec = fa::crypto::detail;

namespace {

Bytes unhex(std::string_view text) {
    Bytes out;
    const auto nibble = [](char c) { return c <= '9' ? c - '0' : (c | 32) - 'a' + 10; };
    for (std::size_t i = 0; i + 1 < text.size(); i += 2)
        out.push_back(static_cast<std::uint8_t>(nibble(text[i]) * 16 + nibble(text[i + 1])));
    return out;
}

struct GcmCase {
    const char* key;
    const char* nonce;
    const char* aad;
    const char* plain;
    const char* cipher;
    const char* tag;
};

// The AES-128 test cases 1 to 4 of McGrew and Viega, "The Galois/Counter Mode of Operation", appendix B.
constexpr GcmCase kGcm[] = {
    {"00000000000000000000000000000000", "000000000000000000000000", "", "", "", "58e2fccefa7e3061367f1d57a4e7455a"},
    {"00000000000000000000000000000000", "000000000000000000000000", "", "00000000000000000000000000000000",
     "0388dace60b6a392f328c2b971b2fe78", "ab6e47d42cec13bdf53a67b21257bddf"},
    {"feffe9928665731c6d6a8f9467308308", "cafebabefacedbaddecaf888", "",
     "d9313225f88406e5a55909c5aff5269a86a7a9531534f7da2e4c303d8a318a721c3c0c95956809532fcf0e2449a6b525"
     "b16aedf5aa0de657ba637b391aafd255",
     "42831ec2217774244b7221b784d0d49ce3aa212f2c02a4e035c17e2329aca12e21d514b25466931c7d8f6a5aac84aa05"
     "1ba30b396a0aac973d58e091473f5985",
     "4d5c2af327cd64a62cf35abd2ba6fab4"},
    {"feffe9928665731c6d6a8f9467308308", "cafebabefacedbaddecaf888", "feedfacedeadbeeffeedfacedeadbeefabaddad2",
     "d9313225f88406e5a55909c5aff5269a86a7a9531534f7da2e4c303d8a318a721c3c0c95956809532fcf0e2449a6b525"
     "b16aedf5aa0de657ba637b39",
     "42831ec2217774244b7221b784d0d49ce3aa212f2c02a4e035c17e2329aca12e21d514b25466931c7d8f6a5aac84aa05"
     "1ba30b396a0aac973d58e091",
     "5bc94fbc3221a5db94fae95ae7121a47"},
};

}  // namespace

TEST_CASE("AES-128-GCM: the published cases, with the CPU's instructions and without them") {
    for (const bool portable : {false, true}) {
        for (const GcmCase& c : kGcm) {
            const ec::Aes128Gcm gcm(unhex(c.key), portable);
            std::array<std::uint8_t, 12> nonce{};
            const Bytes n = unhex(c.nonce);
            std::copy(n.begin(), n.end(), nonce.begin());
            const Bytes aad = unhex(c.aad), plain = unhex(c.plain);
            Bytes expected = unhex(c.cipher);
            const Bytes tag = unhex(c.tag);
            expected.insert(expected.end(), tag.begin(), tag.end());
            Bytes sealed(plain.size() + 16);
            gcm.seal(nonce, aad, plain, sealed.data());
            CHECK(sealed == expected);
            Bytes opened(plain.size());
            CHECK(gcm.open(nonce, aad, sealed, opened.data()));
            CHECK(opened == plain);
            sealed[sealed.size() / 2] ^= 1;
            CHECK_FALSE(gcm.open(nonce, aad, sealed, opened.data()));
        }
    }
}

TEST_CASE("AES-128-GCM: the portable code and the instructions agree on every length") {
    const Bytes key = unhex("000102030405060708090a0b0c0d0e0f");
    const ec::Aes128Gcm fast(key), slow(key, true);
    std::array<std::uint8_t, 12> nonce{};
    Bytes plain;
    for (std::size_t length = 0; length <= 200; ++length) {
        nonce[11] = static_cast<std::uint8_t>(length);
        Bytes a(length + 16), b(length + 16);
        fast.seal(nonce, ByteView(plain).first(length % 30 < length ? length % 30 : 0), plain, a.data());
        slow.seal(nonce, ByteView(plain).first(length % 30 < length ? length % 30 : 0), plain, b.data());
        CHECK(a == b);
        plain.push_back(static_cast<std::uint8_t>(length * 7));
    }
}

TEST_CASE("P-256: RFC 6979's signature, public key and verification") {
    // RFC 6979, A.2.5, message "sample" with SHA-256.
    const Bytes d = unhex("c9afa9d845ba75166b5c215767b1d6934e50c3db36e89b127b8a622b120f6721");
    const auto pub = ec::p256_public_key(d);
    REQUIRE(pub);
    CHECK(Bytes(pub->begin(), pub->end()) == unhex("0460fed4ba255a9d31c961eb74c6356d68c049b8923b61fa6ce669622e60f29fb6"
                                                   "7903fe1008b8bc99a41ae9e95628bc64f2f1b20c2d7e9f5177a3c294d4462299"));
    const crypto::Digest digest = crypto::sha256(crypto::as_bytes("sample"));
    const auto sig = ec::p256_sign_digest(d, digest);
    REQUIRE(sig);
    CHECK(Bytes(sig->begin(), sig->end()) == unhex("efd48b2aacb6a8fd1140dd9cd45e81d69d2c877b56aaf991c34d0ea84eaf3716"
                                                   "f7cb1c942d657c41d436c7a1b6e29f65f3e900dbb9aff4064dc4ab2f843acda8"));
    crypto::PublicKey key;
    key.kind = crypto::KeyKind::EcP256;
    key.ecPoint.assign(pub->begin(), pub->end());
    CHECK(crypto::ecdsa_verify_digest(key, digest, *sig, crypto::EcdsaFormat::Raw));
}

TEST_CASE("P-256: both sides of a key agreement get the same secret, and a bad point is refused") {
    const auto a = ec::p256_random_scalar(), b = ec::p256_random_scalar();
    REQUIRE(a);
    REQUIRE(b);
    const auto pa = ec::p256_public_key(*a), pb = ec::p256_public_key(*b);
    REQUIRE(pa);
    REQUIRE(pb);
    const auto s1 = ec::p256_shared_secret(*a, *pb), s2 = ec::p256_shared_secret(*b, *pa);
    REQUIRE(s1);
    REQUIRE(s2);
    CHECK(*s1 == *s2);
    ec::P256Point off = *pb;
    off[64] ^= 1;
    CHECK_FALSE(ec::p256_shared_secret(*a, off));
    off.fill(0);
    off[0] = 4;
    CHECK_FALSE(ec::p256_shared_secret(*a, off));
    CHECK_FALSE(ec::p256_shared_secret(*a, ByteView(pb->data(), 33)));
    CHECK_FALSE(ec::p256_public_key(Bytes(32, 0)));
    CHECK_FALSE(ec::p256_public_key(Bytes(32, 0xFF)));
}
