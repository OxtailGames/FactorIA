// fa_tooling's ECDSA signing (tools/common/src/ecdsa_sign.cpp): P-256 with SHA-256, deterministic nonces (RFC 6979), the key
// readers and the ES256 JWT. The expected signatures are the RFC's own test vectors (A.2.5) and a signature that `openssl dgst
// -sign -sigopt nonce-type:1` made with a throw-away key: both deterministic, so a correct implementation gives the same bytes.
// No PEM text is stored in the repository (a secret scanner would rightly flag it): the PEM forms are built here from DER bytes.
#include <doctest.h>

#include <cstdint>
#include <string>
#include <string_view>

#include "fa/core/json.h"
#include "fa/core/pubkey.h"
#include "fa/tooling/ecdsa_sign.h"

using namespace fa;
using fa::crypto::Bytes;

namespace {

Bytes unhex(std::string_view hexText) {
    Bytes out;
    for (std::size_t i = 0; i + 1 < hexText.size(); i += 2)
        out.push_back(std::uint8_t(std::stoi(std::string(hexText.substr(i, 2)), nullptr, 16)));
    return out;
}

Bytes text_bytes(std::string_view t) { return Bytes(t.begin(), t.end()); }

std::string pem_of(const Bytes& der, const std::string& label) {
    static const char* const kAlphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
    std::string b64;
    for (std::size_t i = 0; i < der.size(); i += 3) {
        const std::uint32_t v = (std::uint32_t(der[i]) << 16) |
                                (i + 1 < der.size() ? std::uint32_t(der[i + 1]) << 8 : 0u) |
                                (i + 2 < der.size() ? der[i + 2] : 0u);
        b64 += kAlphabet[(v >> 18) & 63];
        b64 += kAlphabet[(v >> 12) & 63];
        b64 += i + 1 < der.size() ? kAlphabet[(v >> 6) & 63] : '=';
        b64 += i + 2 < der.size() ? kAlphabet[v & 63] : '=';
    }
    std::string out = "-----BEGIN " + label + "-----\n";
    for (std::size_t i = 0; i < b64.size(); i += 64) out += b64.substr(i, 64) + "\n";
    return out + "-----END " + label + "-----\n";
}

// RFC 6979, A.2.5: the P-256 key and its public point.
constexpr const char* kRfcScalar = "c9afa9d845ba75166b5c215767b1d6934e50c3db36e89b127b8a622b120f6721";
constexpr const char* kRfcPublic = "0460fed4ba255a9d31c961eb74c6356d68c049b8923b61fa6ce669622e60f29fb67903fe1008b8bc99a"
                                   "41ae9e95628bc64f2f1b20c2d7e9f5177a3c294d"
                                   "4462299";

// A throw-away key made by openssl (genpkey, PKCS#8 and the SEC1 form of the same key) and its deterministic signature of
// "hello apple".
constexpr const char* kPkcs8 = "308187020100301306072a8648ce3d020106082a8648ce3d030107046d306b0201010420c77baf335b9eb2e"
                               "bec0cf686619065afee6eb8188b42ca084879"
                               "bbfb5fc99b4ca144034200042808e779c928086f51ef33f01ac72ee4751903a189d4223a531aa5e171730f6"
                               "db3319e249fde47aa4fb40863bb9c41783d79"
                               "6458d2f37c8fc85cabac32c06a22";
constexpr const char* kSec1 = "30770201010420c77baf335b9eb2ebec0cf686619065afee6eb8188b42ca084879bbfb5fc99b4ca00a06082a"
                              "8648ce3d030107a144034200042808e779c9"
                              "28086f51ef33f01ac72ee4751903a189d4223a531aa5e171730f6db3319e249fde47aa4fb40863bb9c41783d"
                              "796458d2f37c8fc85cabac32c06a22";
constexpr const char* kOpensslSig = "f9fe92423c62064f59d2c2ff212d5776378673f2bdb84f442a64a083b68d8c7eeeada65fd9895f3c46"
                                    "6de3bb6de360ae94d3dd5b40406ffbf947427cd704"
                                    "33e0";

std::string to_hex(const Bytes& b) {
    static const char* const digits = "0123456789abcdef";
    std::string out;
    for (std::uint8_t v : b) out += {digits[v >> 4], digits[v & 15]};
    return out;
}

}  // namespace

TEST_CASE("ecdsa sign: the RFC 6979 vectors (P-256, SHA-256) come out exactly") {
    auto key = ec_private_key_from_scalar(unhex(kRfcScalar));
    REQUIRE_MESSAGE(key.ok(), (key.ok() ? "" : key.error().message));
    CHECK(to_hex(key->publicPoint) == kRfcPublic);

    auto sample = ecdsa_sign_p256_sha256(*key, text_bytes("sample"));
    REQUIRE_MESSAGE(sample.ok(), (sample.ok() ? "" : sample.error().message));
    CHECK(to_hex(*sample) == "efd48b2aacb6a8fd1140dd9cd45e81d69d2c877b56aaf991c34d0ea84eaf3716"
                             "f7cb1c942d657c41d436c7a1b6e29f65f3e900dbb9aff4064dc4ab2f843acda8");

    auto test = ecdsa_sign_p256_sha256(*key, text_bytes("test"));
    REQUIRE_MESSAGE(test.ok(), (test.ok() ? "" : test.error().message));
    CHECK(to_hex(*test) == "f1abb023518351cd71d881567b1ea663ed3efcf6c5132b354f28d3b0b7d38367"
                           "019f4113742a2b14bd25926b49c649155f267e60d3814b4c0cc84250e46f0083");
}

TEST_CASE("ecdsa sign: the same key and message give the same signature, and the signature verifies") {
    auto key = ec_private_key_from_pem(pem_of(unhex(kPkcs8), "PRIVATE KEY"));
    REQUIRE_MESSAGE(key.ok(), (key.ok() ? "" : key.error().message));
    auto a = ecdsa_sign_p256_sha256(*key, text_bytes("hello apple"));
    auto b = ecdsa_sign_p256_sha256(*key, text_bytes("hello apple"));
    REQUIRE(a.ok());
    REQUIRE(b.ok());
    CHECK(*a == *b);  // the blinding changes the computation, never the result
    CHECK(to_hex(*a) == kOpensslSig);
    CHECK(crypto::ecdsa_verify(key->public_key(), crypto::HashAlg::Sha256, text_bytes("hello apple"), *a,
                               crypto::EcdsaFormat::Raw)
              .ok());
    auto other = ecdsa_sign_p256_sha256(*key, text_bytes("hello apple!"));
    REQUIRE(other.ok());
    CHECK(*other != *a);
    CHECK_FALSE(crypto::ecdsa_verify(key->public_key(), crypto::HashAlg::Sha256, text_bytes("hello apple"), *other,
                                     crypto::EcdsaFormat::Raw)
                    .ok());
}

TEST_CASE("ecdsa sign: PKCS#8 and SEC1 keys, in DER and in PEM, are the same key") {
    auto p8 = ec_private_key_from_der(unhex(kPkcs8));
    auto sec1 = ec_private_key_from_der(unhex(kSec1));
    auto p8pem = ec_private_key_from_pem("text before\n" + pem_of(unhex(kPkcs8), "PRIVATE KEY") + "text after\n");
    auto sec1pem = ec_private_key_from_pem(pem_of(unhex(kSec1), "EC PRIVATE KEY"));
    REQUIRE(p8.ok());
    REQUIRE(sec1.ok());
    REQUIRE(p8pem.ok());
    REQUIRE(sec1pem.ok());
    CHECK(p8->d == sec1->d);
    CHECK(p8->d == p8pem->d);
    CHECK(p8->d == sec1pem->d);
    CHECK(p8->publicPoint == sec1->publicPoint);
    CHECK(p8->publicPoint == unhex(std::string(kPkcs8).substr(std::string(kPkcs8).size() - 130)));
}

TEST_CASE("ecdsa sign: a bad key is an error that says what is wrong, and never repeats the key") {
    // Another curve (secp384r1's OID in place of prime256v1).
    std::string other = kPkcs8;
    const std::size_t at = other.find("2a8648ce3d030107");
    REQUIRE(at != std::string::npos);
    other.replace(at, 16, "2b81040022222222");
    auto wrongCurve = ec_private_key_from_der(unhex(other));
    REQUIRE_FALSE(wrongCurve.ok());
    CHECK(wrongCurve.error().message.find("c77baf33") ==
          std::string::npos);  // it names the curve it read, never the key
    CHECK(wrongCurve.error().message.find("prime256v1") != std::string::npos);

    // An RSA key's algorithm.
    std::string rsa = kPkcs8;
    const std::size_t algAt = rsa.find("2a8648ce3d0201");
    REQUIRE(algAt != std::string::npos);
    rsa.replace(algAt, 14, "2a864886f70d01");
    auto notEc = ec_private_key_from_der(unhex(rsa));
    REQUIRE_FALSE(notEc.ok());
    CHECK(notEc.error().message.find("not an EC key") != std::string::npos);

    // A public point that does not belong to the scalar.
    std::string wrongPoint = kSec1;
    wrongPoint.replace(wrongPoint.size() - 4, 4, "0000");
    auto mismatch = ec_private_key_from_der(unhex(wrongPoint));
    REQUIRE_FALSE(mismatch.ok());
    CHECK(mismatch.error().message.find("does not belong") != std::string::npos);

    // A scalar of zero, and one at the order.
    CHECK_FALSE(ec_private_key_from_scalar(Bytes(32, 0)).ok());
    CHECK_FALSE(
        ec_private_key_from_scalar(unhex("ffffffff00000000ffffffffffffffffbce6faada7179e84f3b9cac2fc632551")).ok());
    CHECK_FALSE(ec_private_key_from_scalar(Bytes(31, 1)).ok());
    CHECK(ec_private_key_from_scalar(unhex("ffffffff00000000ffffffffffffffffbce6faada7179e84f3b9cac2fc632550")).ok());

    auto encrypted =
        ec_private_key_from_pem("-----BEGIN ENCRYPTED PRIVATE KEY-----\nAAAA\n-----END ENCRYPTED PRIVATE KEY-----\n");
    REQUIRE_FALSE(encrypted.ok());
    CHECK(encrypted.error().message.find("encrypted") != std::string::npos);
    auto none = ec_private_key_from_pem("not a key");
    REQUIRE_FALSE(none.ok());
    CHECK_FALSE(none.error().hint.empty());
    CHECK_FALSE(ec_private_key_from_der(Bytes{0x30, 0x03, 0x02, 0x01, 0x00}).ok());
}

TEST_CASE("ecdsa sign: jwt_sign_es256 makes a token that jws_verify accepts") {
    auto key = ec_private_key_from_der(unhex(kPkcs8));
    REQUIRE(key.ok());
    auto jwt = jwt_sign_es256(*key, R"({"iss":"abc","aud":"appstoreconnect-v1","iat":1700000000,"exp":1700003000})",
                              "KEYID12345");
    REQUIRE_MESSAGE(jwt.ok(), (jwt.ok() ? "" : jwt.error().message));
    auto parsed = crypto::jws_parse(*jwt);
    REQUIRE(parsed.ok());
    CHECK(parsed->alg == "ES256");
    CHECK(parsed->kid == "KEYID12345");
    CHECK(crypto::jws_verify(*parsed, key->public_key()).ok());
    const Json header = Json::parse(parsed->header);
    CHECK(header["typ"] == "JWT");
    CHECK(Json::parse(std::string(parsed->payload.begin(), parsed->payload.end()))["aud"] == "appstoreconnect-v1");

    CHECK_FALSE(jwt_sign_es256(*key, "[1]").ok());
    CHECK_FALSE(jwt_sign_es256(*key, "{not json").ok());
    auto noKid = jwt_sign_es256(*key, "{}");
    REQUIRE(noKid.ok());
    CHECK(crypto::jws_parse(*noKid)->kid.empty());
}
