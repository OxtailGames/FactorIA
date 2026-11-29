// fa/core/crypto.h: SHA-512 (NIST vectors), Ed25519 verification and the signing half (RFC 8032, 7.1), the strictness rules,
// key ids and hex text, and the detached signature file format.
#include <doctest.h>

#include <algorithm>
#include <cctype>
#include <cstdint>
#include <string>
#include <vector>

#include "ed25519_vectors.h"
#include "fa/core/crypto.h"
#include "fa/core/detail/ed25519_internal.h"

using namespace fa;
using namespace fa::crypto;

namespace {

Bytes unhex(std::string_view hexText) {
    Bytes out;
    for (std::size_t i = 0; i + 1 < hexText.size(); i += 2)
        out.push_back(std::uint8_t(std::stoi(std::string(hexText.substr(i, 2)), nullptr, 16)));
    return out;
}

template <class A>
A array_of(std::string_view hexText) {
    const Bytes b = unhex(hexText);
    REQUIRE(b.size() == std::tuple_size<A>::value);
    A a;
    std::copy(b.begin(), b.end(), a.begin());
    return a;
}

std::string hex(ByteView b) { return hex_encode(b); }
Bytes text(std::string_view s) { return Bytes(s.begin(), s.end()); }

// A key for the tests that need any key: byte i is first + 7 * i (not an RFC vector; `first` makes other keys).
Ed25519Seed test_seed(std::uint8_t first = 1) {
    Ed25519Seed s;
    for (std::size_t i = 0; i < s.size(); ++i) s[i] = std::uint8_t(first + 7 * i);
    return s;
}

const char* const kSmallOrder[8] = {
    "0000000000000000000000000000000000000000000000000000000000000000",
    "0000000000000000000000000000000000000000000000000000000000000080",
    "0100000000000000000000000000000000000000000000000000000000000000",
    "ecffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff7f",
    "c7176a703d4dd84fba3c0b760d10670f2a2053fa2c39ccc64ec7fd7792ac037a",
    "c7176a703d4dd84fba3c0b760d10670f2a2053fa2c39ccc64ec7fd7792ac03fa",
    "26e8958fc2b227b045c3f489f2ef98f0d5dfac05d3c63339b13802886d53fc05",
    "26e8958fc2b227b045c3f489f2ef98f0d5dfac05d3c63339b13802886d53fc85",
};

}  // namespace

TEST_CASE("sha512: NIST vectors") {
    CHECK(hex(sha512({})) == "cf83e1357eefb8bdf1542850d66d8007d620e4050b5715dc83f4a921d36ce9ce47d0d13c5d85f2b0ff8318d28"
                             "77eec2f63b931bd47417a81a5"
                             "38327af927da3e");
    CHECK(hex(sha512(text("abc"))) == "ddaf35a193617abacc417349ae20413112e6fa4e89a97ea20a9eeee64b55d39a2192992a274fc1a8"
                                      "36ba3c23a3feebbd454d4423643ce80e2a"
                                      "9ac94fa54ca49f");
    CHECK(hex(sha512(text("abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq"))) ==
          "204a8fc6dda82f0a0ced7beb8e08a41657c16ef468b228a8279be331a703c33596fd15c13b1b07f9aa1d3bea57789ca031ad85c7a71d"
          "d70354"
          "ec631238ca3445");
    CHECK(hex(sha512(text("abcdefghbcdefghicdefghijdefghijkefghijklfghijklmghijklmnhijklmnoijklmnopjklmnopqklmnopqrlmno"
                          "pqrsmnopqrstnopqrstu"))) == "8e959b75dae313da8cf4f72814fc143f8f7779c6eb9f7fa17299aeadb688901"
                                                       "8501d289e4900f7e4331b99dec4b5433ac7d329eeb6dd26545e"
                                                       "96e55b874be909");
    CHECK(hex(sha512(Bytes(1000000, 'a'))) == "e718483d0ce769644e2e42c7bc15b4638e1f98b13b2044285632a803afa973ebde0ff244"
                                              "877ea60a4cb0432ce577c31beb009c5c2c49aa2e4e"
                                              "adb217ad8cc09b");
}

TEST_CASE("sha512: streaming gives the same digest for every way of cutting the input") {
    Bytes data(1000);
    for (std::size_t i = 0; i < data.size(); ++i) data[i] = std::uint8_t(i * 31 + 7);
    const Digest512 whole = sha512(data);
    for (const std::size_t chunk : {1u, 3u, 63u, 64u, 111u, 112u, 127u, 128u, 129u, 500u}) {
        Sha512 h;
        for (std::size_t at = 0; at < data.size(); at += chunk)
            h.update(ByteView(data.data() + at, std::min(chunk, data.size() - at)));
        h.update({});
        CHECK(h.finish() == whole);
    }
    // The lengths around the padding boundaries (111, 112 and 128 bytes) against a second way of computing them.
    for (std::size_t n = 0; n < 300; ++n) {
        Sha512 h;
        h.update(ByteView(data.data(), n / 2));
        h.update(ByteView(data.data() + n / 2, n - n / 2));
        CHECK(h.finish() == sha512(ByteView(data.data(), n)));
    }
}

TEST_CASE("ed25519: the RFC 8032 section 7.1 vectors, signing and verifying") {
    for (const Ed25519Vector& v : kEd25519Vectors) {
        CAPTURE(v.name);
        const auto seed = array_of<Ed25519Seed>(v.seed);
        const auto publicKey = array_of<Ed25519PublicKey>(v.publicKey);
        const auto signature = array_of<Ed25519Signature>(v.signature);
        const Bytes message = unhex(v.message);
        CHECK(crypto::detail::ed25519_public_from_seed(seed) == publicKey);
        CHECK(crypto::detail::ed25519_sign_with_seed(seed, message) == signature);
        CHECK(ed25519_check(publicKey, message, signature) == VerifyStatus::Ok);
        CHECK(ed25519_verify(publicKey, message, signature));
    }
}

TEST_CASE("ed25519: sign and verify round trip over message sizes, other keys and other messages fail") {
    const Ed25519Seed seed = test_seed();
    const Ed25519PublicKey pk = crypto::detail::ed25519_public_from_seed(seed);
    const Ed25519PublicKey otherPk = crypto::detail::ed25519_public_from_seed(test_seed(2));
    Bytes data(701);  // one byte past the longest message, for the n + 1 case
    for (std::size_t i = 0; i < data.size(); ++i) data[i] = std::uint8_t(i * 13 + 5);
    for (const std::size_t n : {0u, 1u, 2u, 63u, 64u, 65u, 127u, 128u, 129u, 300u, 700u}) {
        const ByteView message(data.data(), n);
        const Ed25519Signature sig = crypto::detail::ed25519_sign_with_seed(seed, message);
        CHECK(sig == crypto::detail::ed25519_sign_with_seed(seed, message));  // deterministic
        CHECK(ed25519_verify(pk, message, sig));
        CHECK_FALSE(ed25519_verify(otherPk, message, sig));
        CHECK(ed25519_check(otherPk, message, sig) == VerifyStatus::Mismatch);
        if (n > 0) CHECK_FALSE(ed25519_verify(pk, ByteView(data.data(), n - 1), sig));
        CHECK_FALSE(ed25519_verify(pk, ByteView(data.data(), n + 1), sig));
    }
}

TEST_CASE("ed25519: every single bit flipped in the signature, the message or the key makes it fail") {
    const Ed25519Seed seed = test_seed(9);
    const Ed25519PublicKey pk = crypto::detail::ed25519_public_from_seed(seed);
    const Bytes message = text("the release notes of version 1.2.3");
    const Ed25519Signature sig = crypto::detail::ed25519_sign_with_seed(seed, message);
    REQUIRE(ed25519_verify(pk, message, sig));
    for (std::size_t bit = 0; bit < sig.size() * 8; ++bit) {
        Ed25519Signature bad = sig;
        bad[bit / 8] ^= std::uint8_t(1u << (bit % 8));
        CAPTURE(bit);
        CHECK_FALSE(ed25519_verify(pk, message, bad));
    }
    for (std::size_t bit = 0; bit < message.size() * 8; ++bit) {
        Bytes bad = message;
        bad[bit / 8] ^= std::uint8_t(1u << (bit % 8));
        CAPTURE(bit);
        CHECK_FALSE(ed25519_verify(pk, bad, sig));
    }
    for (std::size_t bit = 0; bit < pk.size() * 8; ++bit) {
        Ed25519PublicKey bad = pk;
        bad[bit / 8] ^= std::uint8_t(1u << (bit % 8));
        CAPTURE(bit);
        CHECK_FALSE(ed25519_verify(bad, message, sig));
    }
}

TEST_CASE("ed25519: S not below the group order is refused (no malleable signatures)") {
    const auto& v = kEd25519Vectors[1];
    const auto pk = array_of<Ed25519PublicKey>(v.publicKey);
    auto sig = array_of<Ed25519Signature>(v.signature);
    const Bytes message = unhex(v.message);
    REQUIRE(ed25519_verify(pk, message, sig));
    // S + L is the same signature mathematically; a strict verifier must not accept the second spelling.
    static const std::uint8_t kL[32] = {0xed, 0xd3, 0xf5, 0x5c, 0x1a, 0x63, 0x12, 0x58, 0xd6, 0x9c, 0xf7,
                                        0xa2, 0xde, 0xf9, 0xde, 0x14, 0,    0,    0,    0,    0,    0,
                                        0,    0,    0,    0,    0,    0,    0,    0,    0,    0x10};
    Ed25519Signature malleated = sig;
    unsigned carry = 0;
    for (int i = 0; i < 32; ++i) {
        const unsigned t = unsigned(sig[32 + i]) + kL[i] + carry;
        malleated[32 + i] = std::uint8_t(t);
        carry = t >> 8;
    }
    REQUIRE(carry == 0);  // S < L < 2^253, so S + L fits in 32 bytes
    CHECK(ed25519_check(pk, message, malleated) == VerifyStatus::SignatureScalarTooBig);
    // S = L exactly, and the largest value
    Ed25519Signature equalL = sig;
    std::copy(std::begin(kL), std::end(kL), equalL.begin() + 32);
    CHECK(ed25519_check(pk, message, equalL) == VerifyStatus::SignatureScalarTooBig);
    Ed25519Signature allOnes = sig;
    std::fill(allOnes.begin() + 32, allOnes.end(), 0xff);
    CHECK(ed25519_check(pk, message, allOnes) == VerifyStatus::SignatureScalarTooBig);
}

TEST_CASE("ed25519: non-canonical and invalid encodings of the key and of R are refused") {
    const auto& v = kEd25519Vectors[1];
    const auto pk = array_of<Ed25519PublicKey>(v.publicKey);
    const auto sig = array_of<Ed25519Signature>(v.signature);
    const Bytes message = unhex(v.message);
    const char* const bad[] = {
        "eeffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff7f",  // y = p + 1: the identity, spelled long
        "edffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff7f",  // y = p
        "ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff",  // y = 2^255 - 1, sign bit set
        "0100000000000000000000000000000000000000000000000000000000000080",  // x = 0 with the sign bit set
        "0200000000000000000000000000000000000000000000000000000000000000",  // y = 2: no x on the curve
    };
    for (const char* hexText : bad) {
        CAPTURE(hexText);
        const auto weird = array_of<Ed25519PublicKey>(hexText);
        CHECK(ed25519_check(weird, message, sig) == VerifyStatus::PublicKeyInvalid);
        Ed25519Signature badR = sig;
        std::copy(weird.begin(), weird.end(), badR.begin());
        CHECK(ed25519_check(pk, message, badR) == VerifyStatus::SignatureRInvalid);
    }
}

TEST_CASE("ed25519: the eight small-order points are refused as key and as R") {
    const auto& v = kEd25519Vectors[2];
    const auto pk = array_of<Ed25519PublicKey>(v.publicKey);
    const auto sig = array_of<Ed25519Signature>(v.signature);
    const Bytes message = unhex(v.message);
    for (const char* hexText : kSmallOrder) {
        CAPTURE(hexText);
        const auto weak = array_of<Ed25519PublicKey>(hexText);
        // As the key, with the signature "R = identity, S = 0" that a lax verifier accepts for ANY message.
        Ed25519Signature forged{};
        forged[0] = 1;
        CHECK(ed25519_check(weak, message, forged) == VerifyStatus::PublicKeySmallOrder);
        CHECK(ed25519_check(weak, message, sig) == VerifyStatus::PublicKeySmallOrder);
        // As R of a signature under a real key.
        Ed25519Signature weakR = sig;
        std::copy(weak.begin(), weak.end(), weakR.begin());
        CHECK(ed25519_check(pk, message, weakR) == VerifyStatus::SignatureRSmallOrder);
    }
}

TEST_CASE("ed25519: the signing half is constant for a seed and the public key matches key_id_of") {
    const Ed25519Seed seed = test_seed(40);
    const Ed25519PublicKey pk = crypto::detail::ed25519_public_from_seed(seed);
    CHECK(pk == crypto::detail::ed25519_public_from_seed(seed));
    const Digest d = sha256(ByteView(pk.data(), pk.size()));
    const KeyId id = key_id_of(pk);
    CHECK(std::equal(id.begin(), id.end(), d.begin()));
}

TEST_CASE("crypto: public key and key id text") {
    const Ed25519PublicKey pk = crypto::detail::ed25519_public_from_seed(test_seed());
    const std::string text = hex_encode(ByteView(pk.data(), pk.size()));
    REQUIRE(text.size() == 64);
    auto back = public_key_from_hex(text);
    REQUIRE(back.ok());
    CHECK(*back == pk);
    std::string upper = "  " + text + "\n";
    for (char& c : upper) c = char(std::toupper(static_cast<unsigned char>(c)));
    auto fromUpper = public_key_from_hex(upper);  // upper case and white space around are fine
    REQUIRE(fromUpper.ok());
    CHECK(*fromUpper == pk);

    auto tooShort = public_key_from_hex(text.substr(0, 62));
    REQUIRE_FALSE(tooShort.ok());
    CHECK(tooShort.error().message.find("64 hexadecimal characters") != std::string::npos);
    CHECK(tooShort.error().message.find("got 62") != std::string::npos);
    auto notHex = public_key_from_hex(text.substr(0, 10) + "zz" + text.substr(12));
    REQUIRE_FALSE(notHex.ok());
    CHECK(notHex.error().message.find("position 10") != std::string::npos);
    CHECK_FALSE(public_key_from_hex("").ok());

    const KeyId id = key_id_of(pk);
    auto idBack = key_id_from_hex(hex_encode(ByteView(id.data(), id.size())));
    REQUIRE(idBack.ok());
    CHECK(*idBack == id);
    CHECK_FALSE(key_id_from_hex("00").ok());
}

TEST_CASE("signature file: encode, parse and the errors") {
    const Ed25519Seed seed = test_seed();
    const Ed25519PublicKey pk = crypto::detail::ed25519_public_from_seed(seed);
    const Bytes message = text("SHA256SUMS contents");
    const Ed25519Signature sig = crypto::detail::ed25519_sign_with_seed(seed, message);
    const Bytes file = encode_signature_file(key_id_of(pk), sig);
    REQUIRE(file.size() == kSignatureFileSize);
    CHECK(file[0] == 'F');
    CHECK(file[1] == 'A');
    CHECK(file[2] == 'S');
    CHECK(file[3] == 'G');
    CHECK(file[4] == 1);
    CHECK(file[5] == 1);
    CHECK(is_signature_file(file));
    auto parsed = parse_signature_file(file);
    REQUIRE(parsed.ok());
    CHECK(parsed->version == 1);
    CHECK(parsed->algorithm == 1);
    CHECK(parsed->keyId == key_id_of(pk));
    CHECK(parsed->signature == sig);

    auto errorOf = [](const Bytes& bytes) {
        auto r = parse_signature_file(bytes);
        REQUIRE_FALSE(r.ok());
        return r.error().message;
    };
    Bytes wrongMagic = file;
    wrongMagic[0] = 'X';
    CHECK_FALSE(is_signature_file(wrongMagic));
    CHECK(errorOf(wrongMagic).find("magic") != std::string::npos);
    CHECK(errorOf({}).find("magic") != std::string::npos);
    Bytes wrongVersion = file;
    wrongVersion[4] = 2;
    CHECK(errorOf(wrongVersion).find("version 2") != std::string::npos);
    Bytes wrongAlgorithm = file;
    wrongAlgorithm[5] = 7;
    CHECK(errorOf(wrongAlgorithm).find("algorithm 7") != std::string::npos);
    for (const std::size_t n : {4u, 5u, 6u, 14u, 77u})
        CHECK(errorOf(Bytes(file.begin(), file.begin() + long(n))).find("truncated") != std::string::npos);
    Bytes trailing = file;
    trailing.push_back(0);
    CHECK(errorOf(trailing).find("1 bytes after its end") != std::string::npos);
}

TEST_CASE("signature file: verify_detached picks the key by id and says what is wrong") {
    const Ed25519Seed seedA = test_seed(1), seedB = test_seed(2), seedC = test_seed(3);
    const Ed25519PublicKey a = crypto::detail::ed25519_public_from_seed(seedA),
                           b = crypto::detail::ed25519_public_from_seed(seedB),
                           c = crypto::detail::ed25519_public_from_seed(seedC);
    const std::vector<Ed25519PublicKey> keys = {a, b};
    const Bytes message = text("the signed release list");
    auto signedBy = [&](const Ed25519Seed& seed, const Ed25519PublicKey& pk) {
        return encode_signature_file(key_id_of(pk), crypto::detail::ed25519_sign_with_seed(seed, message));
    };
    auto byA = verify_detached(keys, message, signedBy(seedA, a));
    REQUIRE(byA.ok());
    CHECK(*byA == 0);
    auto byB = verify_detached(keys, message, signedBy(seedB, b));  // the "next" key
    REQUIRE(byB.ok());
    CHECK(*byB == 1);

    auto unknown = verify_detached(keys, message, signedBy(seedC, c));
    REQUIRE_FALSE(unknown.ok());
    CHECK(unknown.error().message.find(hex_encode(ByteView(key_id_of(c).data(), kKeyIdSize))) != std::string::npos);
    CHECK(unknown.error().message.find("none of the 2 trusted keys") != std::string::npos);

    auto changed = verify_detached(keys, text("the signed release lisT"), signedBy(seedA, a));
    REQUIRE_FALSE(changed.ok());
    CHECK(changed.error().message.find("does not verify") != std::string::npos);
    CHECK(changed.error().message.find("changed after it was signed") != std::string::npos);

    // The id says key A but the signature is B's: the id is only a label, the signature decides.
    const Bytes lying = encode_signature_file(key_id_of(a), crypto::detail::ed25519_sign_with_seed(seedB, message));
    CHECK_FALSE(verify_detached(keys, message, lying).ok());

    CHECK_FALSE(verify_detached(keys, message, Bytes(10, 0)).ok());
    CHECK_FALSE(verify_detached({}, message, signedBy(seedA, a)).ok());
    // A bit flipped anywhere in a good file: the signature or the id changes, so it never verifies.
    const Bytes good = signedBy(seedA, a);
    for (std::size_t i = 0; i < good.size(); ++i) {
        Bytes bad = good;
        bad[i] ^= 0x10;
        CHECK_FALSE(verify_detached(keys, message, bad).ok());
    }
}
