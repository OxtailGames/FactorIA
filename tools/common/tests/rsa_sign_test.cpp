// fa_tooling's RSA signing (tools/common/src/rsa_sign.cpp): PKCS#1 v1.5 with SHA-256 and the RS256 JWT built on it.
// The expected signatures come from openssl (engine/core/tests/pubkey_vectors.h): PKCS#1 v1.5 is deterministic, so a correct
// implementation gives the very same bytes. The keys are throw-away test keys; no PEM text is stored in the repository (a
// secret scanner would rightly flag it), the PEM forms are built here from the DER bytes.
#include <doctest.h>

#include <chrono>
#include <cstdint>
#include <string>
#include <string_view>

#include "fa/core/pubkey.h"
#include "fa/tooling/rsa_sign.h"

// The vectors header is a set of constants for several test files; each includes it and uses some.
#if defined(__clang__)
#pragma clang diagnostic ignored "-Wunused-const-variable"
#endif
#include "../../../engine/core/tests/pubkey_vectors.h"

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

// PEM text of DER bytes (standard base64, 64 columns).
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

// Throw-away keys for the refusals (made with openssl genpkey): RSA 1024 bits, EC P-256 and Ed25519, all PKCS#8 DER.
const char* const kRsa1024Pkcs8 =
    "30820277020100300d06092a864886f70d0101010500048202613082025d02010002818100b3e2a39fdb00b201dc45a1"
    "010bce5e9844ea5f916d0e6b400c63b4d871ea6700bb757f088561cf4fcab3de637a9eacccef8b20d09ac1120dcd5ca0"
    "3db8c1dec1aa2fd7d1c1e416a6c9204a87a0d05982ca68cf4d9bc7877b70718d1a84f91a0a6a6889e1a8c73ecab14262"
    "afc64c29d83e8580d3c9bca35b84f2ed9eec057045020301000102818071eac21236dfbedafcc2bf8e690a9ccf333d75"
    "9e2401309c53fc448799c486cc68eaa4b321bcea4baea3afdf31c510cb8b9b81017a2f709e7b02009c75c798a7ddeff1"
    "dc90e9173cebf55f413f2d033b96bc07294a260724edb69f617360a751ca734b34f7155c80ac6ddcfac5af67dee473d7"
    "d7a6cdb22d6ebb124277fd6741024100e735eeb8794f9a14ff3bd8f026cb8425e14438ba1775712d49adf3bbec10769d"
    "85078734643d8fdc365fd7485d8e454f3a90b746687fd761f79ee0577fad4915024100c72bf91ee44fb8e69e7c169b44"
    "76f7c3fe8e2226223e6d5b963225408da8419b5b459387a882adc3fb3955cde576567c38763838360b9fafa6ad3847d2"
    "96f671024100b7e3f145cf563c5a4ed5aea8f272135c7d59e13440cc2b83b58220c469f07e26b253567998f04da6fba8"
    "26756bd367d4a7e3c9a0ba24538d9b804535d25a6431024100b5775418184ea699c06630b6b0cf6ff8ebf2161d067038"
    "750cc88d765e5aa1c3e989dfdbe6e5816aa17760bd22c70a0f4de6305ccea9128a18639476a3e1959102406e497aab8f"
    "5242d9031d9d5906502b082a7edcf2d4ff2ba27e1e868dcc0bdbb2c759fd77e7dbbacc2ea63bc175fd251f96cc9da211"
    "2c1ce7229bf14d2a4ca0f5";
const char* const kEcPkcs8 =
    "308187020100301306072a8648ce3d020106082a8648ce3d030107046d306b020101042037ae8b8b3557391d414ee0db"
    "4543e77f2439e8d1d5db6df5f610aecaf95b8771a14403420004a8a6b201e0bf2c42e94614c6e13fa2caf97b21786d4b"
    "514bb28b2d347543c76b6444c29ade8e54444b84680527560cb86ca118890002673e896900ae857b4adc";
const char* const kEd25519Pkcs8 =
    "302e020100300506032b65700422042032f7f13d6ee15ecc1e88c3907ced76acdb58beaca223c9302f11ca475248cdeb";

struct Case {
    const char* name;
    const char* pkcs8;
    const char* spki;
    const char* expected;
};
const Case kCases[] = {{"2048", kRsa2048Pkcs8, kRsa2048Spki, kRsa2048SigSha256},
                       {"3072", kRsa3072Pkcs8, kRsa3072Spki, kRsa3072SigSha256},
                       {"4096", kRsa4096Pkcs8, kRsa4096Spki, kRsa4096SigSha256}};

std::string error_text(const Result<Bytes>& r) { return r ? std::string() : r.error().message; }

}  // namespace

TEST_CASE("rsa_sign: the signature is the one openssl makes, and it verifies") {
    const Bytes message = text_bytes(kRsaSignMessage);
    for (const Case& c : kCases) {
        CAPTURE(c.name);
        auto key = rsa_private_key_from_der(unhex(c.pkcs8));
        REQUIRE_MESSAGE(bool(key), (key ? std::string() : key.error().message));
        auto sig = rsa_sign_pkcs1_sha256(*key, message);
        REQUIRE_MESSAGE(bool(sig), (sig ? std::string() : sig.error().message));
        CHECK(*sig == unhex(c.expected));
        // The public half of the key is the SPKI of the vectors, and the core verifier accepts the signature.
        auto spki = crypto::public_key_from_spki(unhex(c.spki));
        REQUIRE(bool(spki));
        CHECK(key->public_key().rsaModulus == spki->rsaModulus);
        CHECK(key->public_key().rsaExponent == spki->rsaExponent);
        CHECK(bool(crypto::rsa_pkcs1_verify(key->public_key(), crypto::HashAlg::Sha256, message, *sig)));
        // Another message does not verify with this signature.
        CHECK(
            !crypto::rsa_pkcs1_verify(key->public_key(), crypto::HashAlg::Sha256, text_bytes("another message"), *sig));
    }
}

TEST_CASE("rsa_sign: blinding does not change the signature, and the empty message signs") {
    auto key = rsa_private_key_from_der(unhex(kRsa2048Pkcs8));
    REQUIRE(bool(key));
    const Bytes message = text_bytes(kRsaSignMessage);
    auto first = rsa_sign_pkcs1_sha256(*key, message);
    REQUIRE(bool(first));
    for (int i = 0; i < 4; ++i) {
        auto again = rsa_sign_pkcs1_sha256(*key, message);
        REQUIRE(bool(again));
        CHECK(*again == *first);
    }
    auto empty = rsa_sign_pkcs1_sha256(*key, Bytes{});
    REQUIRE(bool(empty));
    CHECK(empty->size() == 256);
    CHECK(bool(crypto::rsa_pkcs1_verify(key->public_key(), crypto::HashAlg::Sha256, Bytes{}, *empty)));
}

TEST_CASE("rsa_sign: the key reads from PEM (PKCS#8 and PKCS#1) and from PKCS#1 DER") {
    const Bytes message = text_bytes(kRsaSignMessage);
    auto fromPkcs8 = rsa_private_key_from_pem(pem_of(unhex(kRsa2048Pkcs8), "PRIVATE KEY"));
    REQUIRE_MESSAGE(bool(fromPkcs8), (fromPkcs8 ? std::string() : fromPkcs8.error().message));
    CHECK(*rsa_sign_pkcs1_sha256(*fromPkcs8, message) == unhex(kRsa2048SigSha256));

    auto fromPkcs1 = rsa_private_key_from_pem(pem_of(unhex(kRsa2048Pkcs1), "RSA PRIVATE KEY"));
    REQUIRE_MESSAGE(bool(fromPkcs1), (fromPkcs1 ? std::string() : fromPkcs1.error().message));
    CHECK(*rsa_sign_pkcs1_sha256(*fromPkcs1, message) == unhex(kRsa2048SigSha256));

    auto fromDer = rsa_private_key_from_der(unhex(kRsa2048Pkcs1));
    REQUIRE(bool(fromDer));
    CHECK(fromDer->modulus == fromPkcs8->modulus);

    // Text before and after the block (a service-account file's other lines, a trailing newline) is ignored.
    auto padded = rsa_private_key_from_pem("# a comment\n" + pem_of(unhex(kRsa2048Pkcs8), "PRIVATE KEY") + "\n\n");
    CHECK(bool(padded));
}

TEST_CASE("rsa_sign: keys it cannot use are refused with a message that says why") {
    auto ec = rsa_private_key_from_der(unhex(kEcPkcs8));
    REQUIRE(!ec);
    CHECK(ec.error().message.find("not RSA") != std::string::npos);
    auto ed = rsa_private_key_from_der(unhex(kEd25519Pkcs8));
    REQUIRE(!ed);
    CHECK(ed.error().message.find("1.3.101.112") != std::string::npos);
    auto small = rsa_private_key_from_der(unhex(kRsa1024Pkcs8));
    REQUIRE(!small);
    CHECK(small.error().message.find("1024 bits") != std::string::npos);

    auto encrypted =
        rsa_private_key_from_pem("-----BEGIN ENCRYPTED PRIVATE KEY-----\nAAAA\n-----END ENCRYPTED PRIVATE KEY-----\n");
    REQUIRE(!encrypted);
    CHECK(encrypted.error().message.find("encrypted") != std::string::npos);
    auto certificate = rsa_private_key_from_pem(pem_of(unhex(kCert_rootRsa), "CERTIFICATE"));
    REQUIRE(!certificate);
    CHECK(certificate.error().message.find("CERTIFICATE") != std::string::npos);  // it names the block that is there
    CHECK(!rsa_private_key_from_pem(""));
    CHECK(!rsa_private_key_from_der(Bytes{}));
    CHECK(!rsa_private_key_from_der(unhex("3003020100")));
    // Truncated, and with a byte after the key.
    Bytes der = unhex(kRsa2048Pkcs8);
    Bytes cut(der.begin(), der.end() - 10);
    CHECK(!rsa_private_key_from_der(cut));
    der.push_back(0);
    CHECK(!rsa_private_key_from_der(der));
    // None of the messages repeats the key.
    for (const auto* r : {&ec, &ed, &small}) CHECK(r->error().message.find(kRsa2048Pkcs8) == std::string::npos);
}

TEST_CASE("rsa_sign: a key whose numbers do not fit gives an error and never a signature") {
    const Bytes message = text_bytes(kRsaSignMessage);
    auto key = rsa_private_key_from_der(unhex(kRsa2048Pkcs8));
    REQUIRE(bool(key));
    // A fault-like change of dp: the CRT result is wrong, the check with the public exponent catches it.
    {
        auto bad = rsa_private_key_from_der(unhex(kRsa2048Pkcs8));
        REQUIRE(bool(bad));
        bad->dp.back() ^= 0x02;
        auto sig = rsa_sign_pkcs1_sha256(*bad, message);
        CHECK(!sig);
        CHECK_FALSE(error_text(sig).empty());
    }
    // qinv changed.
    {
        auto bad = rsa_private_key_from_der(unhex(kRsa2048Pkcs8));
        REQUIRE(bool(bad));
        bad->qinv.back() ^= 0x01;
        CHECK(!rsa_sign_pkcs1_sha256(*bad, message));
    }
    // A modulus that is not p * q.
    {
        auto bad = rsa_private_key_from_der(unhex(kRsa2048Pkcs8));
        REQUIRE(bool(bad));
        bad->modulus.back() ^= 0x02;
        auto sig = rsa_sign_pkcs1_sha256(*bad, message);
        CHECK(!sig);
        CHECK(error_text(sig).find("product") != std::string::npos);
    }
    // An even prime, and a missing prime.
    {
        auto bad = rsa_private_key_from_der(unhex(kRsa2048Pkcs8));
        REQUIRE(bool(bad));
        bad->p.back() ^= 0x01;
        CHECK(!rsa_sign_pkcs1_sha256(*bad, message));
        bad->p.clear();
        CHECK(!rsa_sign_pkcs1_sha256(*bad, message));
    }
    // The untouched key still signs (the failures above did not change shared state).
    CHECK(bool(rsa_sign_pkcs1_sha256(*key, message)));
}

TEST_CASE("rsa_sign: a moved-from key is wiped and cannot sign") {
    auto key = rsa_private_key_from_der(unhex(kRsa2048Pkcs8));
    REQUIRE(bool(key));
    RsaPrivateKey moved = std::move(*key);
    CHECK(!moved.p.empty());
    CHECK(key->p.empty());
    CHECK(key->dp.empty());
    CHECK(!rsa_sign_pkcs1_sha256(*key, text_bytes("x")));
    CHECK(bool(rsa_sign_pkcs1_sha256(moved, text_bytes("x"))));
}

TEST_CASE("rsa_sign: jwt_sign_rs256 builds a token that jws_parse and jws_verify accept") {
    auto key = rsa_private_key_from_der(unhex(kRsa2048Pkcs8));
    REQUIRE(bool(key));
    const std::string claims =
        R"({"iss":"service@example.iam.gserviceaccount.com","scope":"https://www.googleapis.com/auth/androidpublisher","aud":"https://oauth2.googleapis.com/token","iat":1700000000,"exp":1700003600})";

    auto token = jwt_sign_rs256(*key, claims, "key-id-1");
    REQUIRE_MESSAGE(bool(token), (token ? std::string() : token.error().message));
    auto parsed = crypto::jws_parse(*token);
    REQUIRE_MESSAGE(bool(parsed), (parsed ? std::string() : parsed.error().message));
    CHECK(parsed->alg == "RS256");
    CHECK(parsed->kid == "key-id-1");
    CHECK(std::string(parsed->payload.begin(), parsed->payload.end()) == claims);
    CHECK(parsed->header == R"({"alg":"RS256","typ":"JWT","kid":"key-id-1"})");
    CHECK(bool(crypto::jws_verify(*parsed, key->public_key())));
    // The token is three base64url parts without padding.
    CHECK(token->find('=') == std::string::npos);
    CHECK(token->find('+') == std::string::npos);
    CHECK(token->find('/') == std::string::npos);
    CHECK(token->find(' ') == std::string::npos);
    // The signature is the plain RS256 signature of "header.payload".
    auto direct = rsa_sign_pkcs1_sha256(*key, text_bytes(parsed->signingInput));
    REQUIRE(bool(direct));
    CHECK(*direct == parsed->signature);

    // A different key does not verify it.
    auto other = rsa_private_key_from_der(unhex(kRsa3072Pkcs8));
    REQUIRE(bool(other));
    CHECK(!crypto::jws_verify(*parsed, other->public_key()));

    // Without a kid there is no "kid" in the header.
    auto plain = jwt_sign_rs256(*key, claims);
    REQUIRE(bool(plain));
    auto plainParsed = crypto::jws_parse(*plain);
    REQUIRE(bool(plainParsed));
    CHECK(plainParsed->kid.empty());
    CHECK(plainParsed->header == R"({"alg":"RS256","typ":"JWT"})");
    CHECK(bool(crypto::jws_verify(*plainParsed, key->public_key())));

    // A change of one character of the claims breaks the signature.
    std::string tampered = *token;
    const std::size_t dot = tampered.find('.');
    tampered[dot + 3] = tampered[dot + 3] == 'A' ? 'B' : 'A';
    auto tamperedParsed = crypto::jws_parse(tampered);
    REQUIRE(bool(tamperedParsed));
    CHECK(!crypto::jws_verify(*tamperedParsed, key->public_key()));
}

TEST_CASE("rsa_sign: jwt_sign_rs256 refuses a key id that is not UTF-8 instead of throwing") {
    auto key = rsa_private_key_from_der(unhex(kRsa2048Pkcs8));
    REQUIRE(bool(key));
    const std::string claims = R"({"iss":"a"})";
    const std::string badKids[] = {std::string("ab\xff"
                                               "cd"),
                                   std::string("\xc3"), std::string("\xed\xa0\x80")};
    for (const std::string& kid : badKids) {
        auto token = jwt_sign_rs256(*key, claims, kid);
        REQUIRE(!token);
        CHECK(token.error().message.find("UTF-8") != std::string::npos);
    }
    // an accented kid in UTF-8 is fine
    auto accented = jwt_sign_rs256(*key, claims, "cl\xc3\xa9-1");
    REQUIRE_MESSAGE(bool(accented), (accented ? std::string() : accented.error().message));
    auto parsed = crypto::jws_parse(*accented);
    REQUIRE(bool(parsed));
    CHECK(parsed->kid == "cl\xc3\xa9-1");
}

TEST_CASE("rsa_sign: jwt_sign_rs256 refuses claims that are not a JSON object") {
    auto key = rsa_private_key_from_der(unhex(kRsa2048Pkcs8));
    REQUIRE(bool(key));
    auto broken = jwt_sign_rs256(*key, "{\"iss\":");
    REQUIRE(!broken);
    CHECK(broken.error().message.find("JSON") != std::string::npos);
    auto array = jwt_sign_rs256(*key, "[1,2]");
    REQUIRE(!array);
    CHECK(array.error().message.find("object") != std::string::npos);
    CHECK(!jwt_sign_rs256(*key, ""));
    CHECK(!jwt_sign_rs256(*key, "\"text\""));
}

TEST_CASE("rsa_sign: timing of one RSA-2048 signature" * doctest::skip()) {
    auto key = rsa_private_key_from_der(unhex(kRsa2048Pkcs8));
    REQUIRE(bool(key));
    const Bytes message = text_bytes(kRsaSignMessage);
    const int rounds = 20;
    const auto start = std::chrono::steady_clock::now();
    for (int i = 0; i < rounds; ++i) REQUIRE(bool(rsa_sign_pkcs1_sha256(*key, message)));
    const double ms =
        std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - start).count() / rounds;
    MESSAGE("RSA-2048 sign: " << ms << " ms");
}
