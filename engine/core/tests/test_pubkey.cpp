// fa/core/pubkey.h: SHA-1 and SHA-384, base64 and PEM, the strict DER reader, ECDSA P-256/P-384, RSA PKCS#1 v1.5 verification,
// X.509 certificates and chains (Apple's real root among them), JWS tokens, and the bignum under them
// (fa/core/detail/bignum.h). The vectors in pubkey_vectors.h come from openssl; see that file's header.
#include <doctest.h>

#include <chrono>
#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/crypto.h"
#include "fa/core/detail/bignum.h"
#include "fa/core/pubkey.h"
#include "pubkey_vectors.h"

using namespace fa;
using namespace fa::crypto;

namespace {

Bytes unhex(std::string_view hexText) {
    Bytes out;
    for (std::size_t i = 0; i + 1 < hexText.size(); i += 2)
        out.push_back(std::uint8_t(std::stoi(std::string(hexText.substr(i, 2)), nullptr, 16)));
    return out;
}

Bytes to_bytes(std::string_view text) { return Bytes(text.begin(), text.end()); }

std::string unhex_text(std::string_view hexText) {
    const Bytes b = unhex(hexText);
    return std::string(b.begin(), b.end());
}

template <class R>
std::string msg(const R& r) {
    return r ? std::string() : r.error().message;
}

bool has(const std::string& text, std::string_view part) { return text.find(part) != std::string::npos; }

PublicKey key_of(std::string_view spkiHex) {
    auto k = public_key_from_spki(unhex(spkiHex));
    REQUIRE_MESSAGE(bool(k), msg(k));
    return *k;
}

const std::int64_t kNow = unix_time_utc(2027, 1, 15, 0, 0, 0);

HashAlg hash_named(std::string_view name) {
    if (name == "sha1") return HashAlg::Sha1;
    if (name == "sha256") return HashAlg::Sha256;
    if (name == "sha384") return HashAlg::Sha384;
    return HashAlg::Sha512;
}

Bytes cert(std::string_view hexText) { return unhex(hexText); }

Result<std::vector<Certificate>> chain_of(std::initializer_list<const char*> certs, const char* root,
                                          std::int64_t now = kNow) {
    std::vector<Bytes> chain;
    for (const char* c : certs) chain.push_back(unhex(c));
    return verify_chain(chain, unhex(root), now);
}

// Replaces the payload of a token and keeps its signature (the signature then covers other bytes).
std::string with_payload(const std::string& token, std::string_view payloadText) {
    const std::size_t a = token.find('.');
    const std::size_t b = token.find('.', a + 1);
    return token.substr(0, a + 1) + base64url_encode(to_bytes(payloadText)) + token.substr(b);
}

std::string token_with_header(std::string_view headerJson) {
    return base64url_encode(to_bytes(headerJson)) + "." + base64url_encode(to_bytes("{}")) + "." +
           base64url_encode(Bytes(64, 1));
}

Bytes nest(int levels) {
    Bytes inner{0x30, 0x00};
    for (int i = 1; i < levels; ++i) {
        Bytes outer{0x30, std::uint8_t(inner.size())};
        outer.insert(outer.end(), inner.begin(), inner.end());
        inner = outer;
    }
    return inner;
}

}  // namespace

TEST_CASE("pubkey: SHA-1 and SHA-384 known answers") {
    CHECK(hex_encode(sha1(to_bytes("abc"))) == "a9993e364706816aba3e25717850c26c9cd0d89d");
    CHECK(hex_encode(sha1({})) == "da39a3ee5e6b4b0d3255bfef95601890afd80709");
    CHECK(hex_encode(sha1(to_bytes("abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq"))) ==
          "84983e441c3bd26ebaae4aa1f95129e5e54670f1");
    CHECK(hex_encode(sha1(Bytes(1000000, 'a'))) == "34aa973cd4c4daa4f61eeb2bdbad27316534016f");
    CHECK(hex_encode(sha384(to_bytes("abc"))) ==
          "cb00753f45a35e8bb5a03d699ac65007272c32ab0eded1631a8b605a43ff5bed8086072ba1e7cc2358baeca134c825a7");
    CHECK(hex_encode(sha384({})) ==
          "38b060a751ac96384cd9327eb1b1e36a21fdb71114be07434c0cc7bf63f6e1da274edebfe76f65fbd51ad2f14898b95b");
    CHECK(hex_encode(sha384(
              to_bytes("abcdefghbcdefghicdefghijdefghijkefghijklfghijklmghijklmnhijklmnoijklmnopjklmnopqklmnopqrlmnopq"
                       "rsmnopqrstnopqrstu"))) ==
          "09330c33f71147e83d192fc782cd1b4753111b173b3b05d22fa08086e3b0f712fcc7c71a557e2db966c3e9fa91746039");
    CHECK(hex_encode(sha384(Bytes(1000000, 'a'))) ==
          "9d0e1809716474cb086e834e310a4a1ced149e9c00f248527972cec5704c2a5b07b8b3dc38ecc4ebae97ddd87f3d8985");
    // the streaming class gives the same SHA-384 as the one-shot function, and SHA-512 is unchanged
    Sha512 s(Sha512::Variant::Sha384);
    s.update(to_bytes("ab"));
    s.update(to_bytes("c"));
    const Digest512 d = s.finish();
    CHECK(hex_encode(ByteView(d.data(), kDigest384Size)) == hex_encode(sha384(to_bytes("abc"))));
    CHECK(hex_encode(sha512(to_bytes("abc"))).substr(0, 32) == "ddaf35a193617abacc417349ae204131");
}

TEST_CASE("pubkey: base64url, strict base64 and PEM") {
    CHECK(base64url_encode(to_bytes("f")) == "Zg");
    CHECK(base64url_encode(to_bytes("fo")) == "Zm8");
    CHECK(base64url_encode(to_bytes("foo")) == "Zm9v");
    CHECK(base64url_encode(to_bytes("foob")) == "Zm9vYg");
    CHECK(base64url_encode(Bytes{0xfb, 0xff, 0xfe}) == "-__-");
    CHECK(base64url_encode({}).empty());
    for (std::size_t n = 0; n < 40; ++n) {
        Bytes data;
        for (std::size_t i = 0; i < n; ++i) data.push_back(std::uint8_t(i * 37 + n));
        auto back = base64url_decode(base64url_encode(data));
        REQUIRE(bool(back));
        CHECK(*back == data);
    }
    CHECK(bool(base64url_decode("")));
    CHECK(!base64url_decode("Zg=="));    // padding is not allowed
    CHECK(!base64url_decode("Zm9v+/"));  // standard alphabet
    CHECK(!base64url_decode("Z"));       // length 1 mod 4
    CHECK(!base64url_decode("Zh"));      // unused bits not zero
    CHECK(!base64url_decode("Zm9v\n"));  // white space
    CHECK(!base64url_decode("Zm 9v"));
    CHECK(!base64url_decode("Zm9\xC3\xA9"));
    // strict standard base64
    auto fo = base64_decode_strict("Zm8=");
    REQUIRE(bool(fo));
    CHECK(*fo == to_bytes("fo"));
    CHECK(bool(base64_decode_strict("Zg==")));
    CHECK(bool(base64_decode_strict("")));
    CHECK(!base64_decode_strict("Zg="));  // not a multiple of 4
    CHECK(!base64_decode_strict("Zg"));
    CHECK(!base64_decode_strict("Zh=="));    // unused bits not zero
    CHECK(!base64_decode_strict("Zm9v\n"));  // white space
    CHECK(!base64_decode_strict("Z==="));    // three '=' signs
    CHECK(!base64_decode_strict("Zg=g"));    // '=' in the middle
    CHECK(!base64_decode_strict("Zm-_"));    // url alphabet
    CHECK(bool(base64_decode_strict("+/+/")));

    const std::string body = "AQIDBAUGBwgJCgsMDQ4PEBESExQVFhcYGRobHB0eHyAhIiMkJSYnKCkqKywtLi8wMTIzNDU2Nzg5Ojs8PT4/QEFC";
    auto raw = base64_decode_strict(body);
    REQUIRE(bool(raw));
    const std::string pem = "garbage\n-----BEGIN PUBLIC KEY-----\r\n" + body.substr(0, 40) + "\r\n" + body.substr(40) +
                            "\r\n-----END PUBLIC KEY-----\ntrailing\n";
    auto p = pem_decode(pem, "PUBLIC KEY");
    REQUIRE(bool(p));
    CHECK(*p == *raw);
    auto wrong = pem_decode(pem, "PRIVATE KEY");
    REQUIRE(!wrong);
    CHECK(has(wrong.error().message, "PRIVATE KEY"));
    CHECK(has(wrong.error().message, "PUBLIC KEY"));  // names what it found
    CHECK(!pem_decode("no pem here", "CERTIFICATE"));
    CHECK(!pem_decode("-----BEGIN CERTIFICATE-----\nAAAA\n", "CERTIFICATE"));
    CHECK(!pem_decode("-----BEGIN CERTIFICATE-----\nAA*A\n-----END CERTIFICATE-----\n", "CERTIFICATE"));
}

TEST_CASE("pubkey: DER reader strictness") {
    const Bytes seq3 = unhex("3003020105");
    auto e = der_read(seq3);
    REQUIRE(bool(e));
    CHECK(e->tag == kDerSequence);
    CHECK(e->content.size() == 3);
    CHECK(e->encoded.size() == 5);
    auto kids = der_children(*e);
    REQUIRE(bool(kids));
    REQUIRE(kids->size() == 1);
    CHECK((*kids)[0].tag == kDerInteger);
    CHECK(bool(der_read_one(unhex("3003020105"))));
    CHECK(!der_read_one(unhex("300302010500")));  // something after the element
    CHECK(!der_read({}));
    CHECK(!der_read(unhex("30")));
    CHECK(!der_read(unhex("3080020105")));      // indefinite length
    CHECK(!der_read(unhex("308103020105")));    // long form of a short length
    CHECK(!der_read(unhex("30820003020105")));  // leading zero in the length
    Bytes long128{0x30, 0x81, 0x80};
    long128.insert(long128.end(), 128, 0);
    CHECK(bool(der_read(long128)));
    CHECK(!der_read(unhex("3004020105")));          // content longer than the data
    CHECK(!der_read(unhex("1f01020105")));          // high tag number
    CHECK(!der_read(unhex("0003020105")));          // the end marker
    CHECK(!der_read(unhex("308500000000050000")));  // a length of 5 bytes
    CHECK(!der_read(unhex("3083100001")));          // larger than the cap
    CHECK(has(msg(der_read(unhex("3083100001"))), "larger"));
    // children: a child that is cut
    const Bytes cutBytes = unhex("3003020501");
    auto cut = der_read(cutBytes);
    REQUIRE(bool(cut));
    CHECK(!der_children(*cut));
    // depth and structure
    CHECK(bool(der_validate(unhex("3003020105"))));
    CHECK(bool(der_validate(nest(16))));
    CHECK(!der_validate(nest(17)));
    CHECK(has(msg(der_validate(nest(17))), "deeper"));
    CHECK(!der_validate({}));
    CHECK(!der_validate(unhex("3005020105")));
    // INTEGER
    auto u = [](std::string_view h) {
        const Bytes bytes = unhex(h);
        auto el = der_read(bytes);
        REQUIRE(bool(el));
        return der_unsigned_integer(*el);  // copies its answer: the views die with `bytes`
    };
    CHECK(*u("020100") == Bytes{0});
    CHECK(*u("02027fff") == (Bytes{0x7f, 0xff}));
    CHECK(*u("02030080ff") == (Bytes{0x80, 0xff}));
    CHECK(!u("02020010"));  // not minimal
    CHECK(!u("020180"));    // negative
    CHECK(!u("0200"));      // empty
    CHECK(!u("0401ff"));    // not an INTEGER
    // OID
    auto o = [](std::string_view h) {
        const Bytes bytes = unhex(h);
        auto el = der_read(bytes);
        REQUIRE(bool(el));
        return der_oid_text(*el);
    };
    CHECK(*o("06092a864886f70d010101") == "1.2.840.113549.1.1.1");
    CHECK(*o("06032b6570") == "1.3.101.112");
    CHECK(*o("0603550403") == "2.5.4.3");
    CHECK(*o("06028837") == "2.999");
    CHECK(!o("06028081"));  // non-minimal arc
    CHECK(!o("06018e"));    // cut short
    CHECK(!o("0600"));
    CHECK(!o("020100"));
}

TEST_CASE("pubkey: unix_time_utc") {
    CHECK(unix_time_utc(1970, 1, 1, 0, 0, 0) == 0);
    CHECK(unix_time_utc(2000, 3, 1, 0, 0, 0) == 951868800);
    CHECK(unix_time_utc(2024, 2, 29, 12, 0, 0) == 1709208000);
    CHECK(unix_time_utc(2038, 1, 19, 3, 14, 8) == 2147483648LL);
    CHECK(unix_time_utc(1969, 12, 31, 23, 59, 59) == -1);
    CHECK(unix_time_utc(2100, 3, 1, 0, 0, 0) - unix_time_utc(2100, 2, 28, 0, 0, 0) ==
          86400);  // 2100 is not a leap year
}

TEST_CASE("pubkey: ECDSA known answers (openssl signatures, both formats)") {
    for (const EcdsaMsgVector& v : kEcdsaMsgVectors) {
        CAPTURE(v.name);
        const PublicKey key = key_of(v.spki);
        CHECK(key.kind == (std::string(v.curve) == "P-256" ? KeyKind::EcP256 : KeyKind::EcP384));
        const Bytes message = unhex(v.message);
        const HashAlg h = hash_named(v.hash);
        const Bytes der = unhex(v.sigDer);
        const Bytes raw = unhex(v.sigRaw);
        auto r1 = ecdsa_verify(key, h, message, der, EcdsaFormat::Der);
        CHECK_MESSAGE(bool(r1), msg(r1));
        auto r2 = ecdsa_verify(key, h, message, raw, EcdsaFormat::Raw);
        CHECK_MESSAGE(bool(r2), msg(r2));
        // the wrong format for the bytes
        CHECK(!ecdsa_verify(key, h, message, der, EcdsaFormat::Raw));
        CHECK(!ecdsa_verify(key, h, message, raw, EcdsaFormat::Der));
        // another message, another hash
        Bytes other = message;
        other.push_back(0);
        auto bad = ecdsa_verify(key, h, other, raw, EcdsaFormat::Raw);
        REQUIRE(!bad);
        CHECK(has(bad.error().message, "does not match"));
        CHECK(!ecdsa_verify(key, h == HashAlg::Sha256 ? HashAlg::Sha384 : HashAlg::Sha256, message, raw,
                            EcdsaFormat::Raw));
        // the digest entry point agrees
        const Digest d256 = sha256(message);
        const Digest384 d384 = sha384(message);
        const Bytes digest = h == HashAlg::Sha256 ? Bytes(d256.begin(), d256.end()) : Bytes(d384.begin(), d384.end());
        CHECK(bool(ecdsa_verify_digest(key, digest, raw, EcdsaFormat::Raw)));
        // a key of the other curve
        CHECK(!ecdsa_verify(key_of(std::string(v.curve) == "P-256" ? kSpkiInterEc : kSpkiLeafEc), h, message, raw,
                            EcdsaFormat::Raw));
    }
}

TEST_CASE("pubkey: ECDSA rejects every changed byte of a signature") {
    for (const EcdsaMsgVector& v : kEcdsaMsgVectors) {
        const std::string name = v.name;
        if (name.back() != '2') continue;
        CAPTURE(v.name);
        const PublicKey key = key_of(v.spki);
        const Bytes message = unhex(v.message);
        const HashAlg h = hash_named(v.hash);
        Bytes raw = unhex(v.sigRaw);
        for (std::size_t i = 0; i < raw.size(); ++i) {
            raw[i] ^= 0x01;
            CHECK(!ecdsa_verify(key, h, message, raw, EcdsaFormat::Raw));
            raw[i] ^= 0x01;
        }
        Bytes der = unhex(v.sigDer);
        for (std::size_t i = 0; i < der.size(); ++i) {
            der[i] ^= 0x01;
            CHECK(!ecdsa_verify(key, h, message, der, EcdsaFormat::Der));
            der[i] ^= 0x01;
        }
        // lengths
        CHECK(!ecdsa_verify(key, h, message, Bytes(raw.begin(), raw.end() - 1), EcdsaFormat::Raw));
        Bytes longer = raw;
        longer.push_back(0);
        CHECK(!ecdsa_verify(key, h, message, longer, EcdsaFormat::Raw));
        CHECK(!ecdsa_verify(key, h, message, {}, EcdsaFormat::Raw));
        CHECK(!ecdsa_verify(key, h, message, {}, EcdsaFormat::Der));
        Bytes trailing = der;
        trailing.push_back(0);
        CHECK(!ecdsa_verify(key, h, message, trailing, EcdsaFormat::Der));
        for (std::size_t n = 0; n < der.size(); ++n)
            CHECK(!ecdsa_verify(key, h, message, ByteView(der.data(), n), EcdsaFormat::Der));
    }
}

TEST_CASE("pubkey: ECDSA range checks, DER forms and the arithmetic's corners") {
    // P-256: r or s zero, equal to n, above n
    const PublicKey k256 = key_of(kEcdsaMsgVectors[2].spki);  // p256-sha256-2
    REQUIRE(std::string(kEcdsaMsgVectors[2].name) == "p256-sha256-2");
    const Bytes message = unhex(kEcdsaMsgVectors[2].message);
    const Bytes good = unhex(kEcdsaMsgVectors[2].sigRaw);
    const Bytes order = unhex("ffffffff00000000ffffffffffffffffbce6faada7179e84f3b9cac2fc632551");
    const Bytes zero(32, 0);
    auto mk = [](const Bytes& r, const Bytes& s) {
        Bytes out = r;
        out.insert(out.end(), s.begin(), s.end());
        return out;
    };
    const Bytes rGood(good.begin(), good.begin() + 32), sGood(good.begin() + 32, good.end());
    CHECK(bool(ecdsa_verify(k256, HashAlg::Sha256, message, mk(rGood, sGood), EcdsaFormat::Raw)));
    auto zr = ecdsa_verify(k256, HashAlg::Sha256, message, mk(zero, sGood), EcdsaFormat::Raw);
    REQUIRE(!zr);
    CHECK(has(zr.error().message, "r = 0 or s = 0"));
    CHECK(has(msg(ecdsa_verify(k256, HashAlg::Sha256, message, mk(rGood, zero), EcdsaFormat::Raw)), "r = 0 or s = 0"));
    CHECK(has(msg(ecdsa_verify(k256, HashAlg::Sha256, message, mk(order, sGood), EcdsaFormat::Raw)), "not below"));
    CHECK(has(msg(ecdsa_verify(k256, HashAlg::Sha256, message, mk(rGood, order), EcdsaFormat::Raw)), "not below"));
    CHECK(!ecdsa_verify(k256, HashAlg::Sha256, message, mk(Bytes(32, 0xff), sGood), EcdsaFormat::Raw));
    CHECK(!ecdsa_verify(k256, HashAlg::Sha256, message, mk(rGood, Bytes(32, 0xff)), EcdsaFormat::Raw));
    // r + n would verify as r mod n in a careless implementation: add n when it still fits in 32 bytes (it does not for most r)
    // DER forms: build the signature by hand from r and s
    auto der_int = [](Bytes v) {
        while (v.size() > 1 && v[0] == 0) v.erase(v.begin());
        if (v[0] & 0x80) v.insert(v.begin(), 0);
        Bytes out{0x02, std::uint8_t(v.size())};
        out.insert(out.end(), v.begin(), v.end());
        return out;
    };
    auto seq = [](const Bytes& a, const Bytes& b, const Bytes& c = {}) {
        Bytes out{0x30, std::uint8_t(a.size() + b.size() + c.size())};
        out.insert(out.end(), a.begin(), a.end());
        out.insert(out.end(), b.begin(), b.end());
        out.insert(out.end(), c.begin(), c.end());
        return out;
    };
    const Bytes ri = der_int(rGood), si = der_int(sGood);
    CHECK(bool(ecdsa_verify(k256, HashAlg::Sha256, message, seq(ri, si), EcdsaFormat::Der)));
    CHECK(!ecdsa_verify(k256, HashAlg::Sha256, message, seq(ri, si, Bytes{0x02, 0x01, 0x01}),
                        EcdsaFormat::Der));  // three INTEGERs
    CHECK(!ecdsa_verify(k256, HashAlg::Sha256, message, seq(ri, Bytes{0x04, 0x01, 0x01}),
                        EcdsaFormat::Der));  // not an INTEGER
    Bytes padded = ri;                       // a needless leading zero
    padded[1] = std::uint8_t(padded[1] + 1);
    padded.insert(padded.begin() + 2, 0);
    CHECK(!ecdsa_verify(k256, HashAlg::Sha256, message, seq(padded, si), EcdsaFormat::Der));
    Bytes negative = {0x02, 0x20};  // r without the 0x00 that a high bit needs
    negative.insert(negative.end(), rGood.begin(), rGood.end());
    if (rGood[0] & 0x80) CHECK(!ecdsa_verify(k256, HashAlg::Sha256, message, seq(negative, si), EcdsaFormat::Der));
    CHECK(!ecdsa_verify(k256, HashAlg::Sha256, message, Bytes{0x30, 0x80, 0x00, 0x00}, EcdsaFormat::Der));
    // an RSA key and a key that is not there
    CHECK(has(msg(ecdsa_verify(key_of(kRsa2048Spki), HashAlg::Sha256, message, good, EcdsaFormat::Raw)), "RSA"));

    // The arithmetic's corners: digests of zero, all ones, n, n + 1; nonces 1, 2, n-1, n-2 (valid signatures, openssl-checked)
    for (const EcdsaDigestVector& v : kEcdsaDigestVectors) {
        CAPTURE(v.name);
        const PublicKey key = key_of(v.spki);
        const Bytes digest = unhex(v.digest);
        const Bytes sig = unhex(v.sigRaw);
        auto r = ecdsa_verify_digest(key, digest, sig, EcdsaFormat::Raw);
        CHECK_MESSAGE(bool(r), msg(r));
        Bytes wrong = digest;
        wrong.back() ^= 1;
        CHECK(!ecdsa_verify_digest(key, wrong, sig, EcdsaFormat::Raw));
    }
}

TEST_CASE("pubkey: public keys from SPKI and PEM") {
    // a point off the curve, with a coordinate too big, compressed, at the origin, the wrong key type
    const std::string good = kEcdsaMsgVectors[0].spki;  // P-256
    CHECK(bool(public_key_from_spki(unhex(good))));
    std::string offCurve = good;
    offCurve.back() = offCurve.back() == '0' ? '1' : '0';
    auto r = public_key_from_spki(unhex(offCurve));
    REQUIRE(!r);
    CHECK(has(r.error().message, "EC public key is not valid"));
    std::string compressed = good;
    compressed.replace(52, 2, "02");  // the 0x04 of the point
    CHECK(!public_key_from_spki(unhex(compressed)));
    std::string origin = good.substr(0, 54) + std::string(128, '0');
    CHECK(!public_key_from_spki(unhex(origin)));
    std::string big = good.substr(0, 54) + std::string(64, 'f') + good.substr(54 + 64);
    CHECK(!public_key_from_spki(unhex(big)));
    // Ed25519 and a truncated key
    auto ed = public_key_from_spki(unhex("302a300506032b6570032100" + std::string(64, '1')));
    REQUIRE(!ed);
    CHECK(has(ed.error().message, "1.3.101.112"));
    CHECK(!public_key_from_spki(unhex(good.substr(0, good.size() - 2))));
    CHECK(!public_key_from_spki({}));
    CHECK(!public_key_from_spki(unhex(good + "00")));
    // PEM
    const std::string pem = "-----BEGIN PUBLIC KEY-----\n" + std::string() + "-----END PUBLIC KEY-----\n";
    CHECK(!public_key_from_pem(pem));
    std::string b64;
    {
        const Bytes spki = unhex(good);
        // standard base64 of the DER, built from the url alphabet
        std::string u = base64url_encode(spki);
        for (char& c : u) c = c == '-' ? '+' : c == '_' ? '/' : c;
        while (u.size() % 4) u += '=';
        b64 = u;
    }
    auto p = public_key_from_pem("-----BEGIN PUBLIC KEY-----\n" + b64.substr(0, 64) + "\n" + b64.substr(64) +
                                 "\n-----END PUBLIC KEY-----\n");
    REQUIRE(bool(p));
    CHECK(p->ecPoint == key_of(good).ecPoint);
    // RSA keys: size limits
    const PublicKey rsa = key_of(kRsa2048Spki);
    CHECK(rsa.kind == KeyKind::Rsa);
    CHECK(rsa.rsaModulus.size() == 256);
    CHECK(rsa.rsaExponent == (Bytes{0x01, 0x00, 0x01}));
    CHECK(key_of(kRsa4096Spki).rsaModulus.size() == 512);
}

TEST_CASE("pubkey: RSA PKCS#1 v1.5 known answers and forgeries") {
    for (const RsaVector& v : kRsaVectors) {
        CAPTURE(v.name);
        const std::string name = v.name;
        auto key = public_key_from_spki(unhex(v.spki));
        if (name == "rsa1024-too-small") {
            REQUIRE(!key);
            CHECK(has(key.error().message, "1024"));
            continue;
        }
        REQUIRE_MESSAGE(bool(key), msg(key));
        const Bytes message = unhex(v.message);
        const Bytes sig = unhex(v.signature);
        const HashAlg h = hash_named(v.hash);
        auto r = rsa_pkcs1_verify(*key, h, message, sig);
        if (v.valid) {
            CHECK_MESSAGE(bool(r), msg(r));
            // a different hash, a different message, a changed byte
            for (HashAlg other : {HashAlg::Sha1, HashAlg::Sha256, HashAlg::Sha384, HashAlg::Sha512})
                if (other != h) CHECK(!rsa_pkcs1_verify(*key, other, message, sig));
            Bytes changed = message;
            changed.push_back('!');
            CHECK(!rsa_pkcs1_verify(*key, h, changed, sig));
            Bytes bad = sig;
            bad[bad.size() / 2] ^= 0x10;
            CHECK(!rsa_pkcs1_verify(*key, h, message, bad));
            // one byte more or less, or as many bytes as the modulus but not below it
            Bytes longer = sig;
            longer.insert(longer.begin(), 0);
            CHECK(!rsa_pkcs1_verify(*key, h, message, longer));
            CHECK(!rsa_pkcs1_verify(*key, h, message, Bytes(sig.begin() + 1, sig.end())));
            CHECK(!rsa_pkcs1_verify(*key, h, message, key->rsaModulus));
            Bytes max(sig.size(), 0xff);
            CHECK(!rsa_pkcs1_verify(*key, h, message, max));
            CHECK(!rsa_pkcs1_verify(*key, h, message, Bytes(sig.size(), 0)));
            CHECK(!rsa_pkcs1_verify(*key, h, message, {}));
        } else {
            REQUIRE(!r);
            CHECK(has(r.error().message, "does not match"));
        }
    }
    // an EC key is not an RSA key
    CHECK(has(msg(rsa_pkcs1_verify(key_of(kSpkiLeafEc), HashAlg::Sha256, to_bytes("x"), Bytes(256, 1))), "EC key"));
}

TEST_CASE("pubkey: X.509 parsing of the test PKI") {
    auto root = parse_certificate(cert(kCert_rootEc));
    REQUIRE_MESSAGE(bool(root), msg(root));
    CHECK(root->subjectCommonName == "FA Test Root EC");
    CHECK(root->issuerCommonName == "FA Test Root EC");
    CHECK(root->subject == root->issuer);
    CHECK(root->key.kind == KeyKind::EcP384);
    CHECK(root->isCa);
    CHECK(root->hasBasicConstraints);
    CHECK(root->pathLenConstraint == 1);
    CHECK(root->hasKeyUsage);
    CHECK(root->keyUsage == (kKeyUsageKeyCertSign | kKeyUsageCrlSign));
    CHECK(root->notBefore == unix_time_utc(2026, 11, 1, 0, 0, 0));
    CHECK(root->notAfter == unix_time_utc(2046, 11, 1, 0, 0, 0));
    CHECK(root->signatureAlgorithm == SignatureAlgorithm::EcdsaSha384);
    CHECK(root->signatureOid == "1.2.840.10045.4.3.3");
    CHECK(root->serial == Bytes{1});
    CHECK(root->der == cert(kCert_rootEc));
    CHECK(!root->tbs.empty());
    CHECK(!root->signature.empty());
    CHECK(bool(verify_certificate_signature(*root, root->key)));
    CHECK(root->find_extension("2.5.29.19") != nullptr);
    CHECK(root->find_extension("1.2.3") == nullptr);

    auto leaf = parse_certificate(cert(kCert_leafEc));
    REQUIRE(bool(leaf));
    CHECK(leaf->key.kind == KeyKind::EcP256);
    CHECK(!leaf->isCa);
    CHECK(leaf->hasBasicConstraints);
    CHECK(leaf->keyUsage == kKeyUsageDigitalSignature);
    CHECK(leaf->issuerCommonName == "FA Test Intermediate EC");
    const CertificateExtension* apple = leaf->find_extension("1.2.840.113635.100.6.11.1");
    REQUIRE(apple != nullptr);
    CHECK(!apple->critical);
    CHECK(apple->value == (Bytes{0x05, 0x00}));
    CHECK(bool(verify_certificate_signature(*leaf, key_of(kSpkiInterEc))));
    CHECK(!verify_certificate_signature(*leaf, key_of(kSpkiLeafEc)));  // another key
    CHECK(!verify_certificate_signature(*leaf, root->key));            // the root did not sign it

    auto rsaLeaf = parse_certificate(cert(kCert_leafRsa));
    REQUIRE(bool(rsaLeaf));
    CHECK(rsaLeaf->key.kind == KeyKind::Rsa);
    CHECK(rsaLeaf->signatureAlgorithm == SignatureAlgorithm::RsaSha256);
    CHECK(rsaLeaf->key.rsaModulus == key_of(kSpkiLeafRsa).rsaModulus);

    auto uni = parse_certificate(cert(kCert_leafUnicode));
    REQUIRE(bool(uni));
    CHECK(uni->subjectCommonName == "Caf\xC3\xA9 \xC3\x9C"
                                    "n\xC3\xAF"
                                    "code \xE2\x9C\x93");

    auto sha1Cert = parse_certificate(cert(kCert_leafSha1));
    REQUIRE(bool(sha1Cert));
    CHECK(sha1Cert->signatureAlgorithm == SignatureAlgorithm::RsaSha1);
    auto refused = verify_certificate_signature(*sha1Cert, parse_certificate(cert(kCert_interRsa))->key);
    REQUIRE(!refused);
    CHECK(has(refused.error().message, "SHA-1"));

    // v1 certificate, junk, truncation
    auto v1 = parse_certificate(cert(kCert_certV1));
    REQUIRE(!v1);
    CHECK(has(v1.error().message, "v3"));
    CHECK(!parse_certificate({}));
    CHECK(!parse_certificate(unhex("3000")));
    CHECK(!parse_certificate(to_bytes("-----BEGIN CERTIFICATE-----")));
    const Bytes der = cert(kCert_leafEc);
    for (std::size_t n = 0; n < der.size(); ++n) CHECK(!parse_certificate(ByteView(der.data(), n)));
    Bytes trailing = der;
    trailing.push_back(0);
    CHECK(!parse_certificate(trailing));
}

TEST_CASE("pubkey: every changed byte of a certificate breaks it") {
    const Bytes der = cert(kCert_leafEc);
    const PublicKey issuer = key_of(kSpkiInterEc);
    Bytes work = der;
    int parsed = 0;
    for (std::size_t i = 0; i < work.size(); ++i) {
        work[i] ^= 0x01;
        auto c = parse_certificate(work);
        if (c) {
            ++parsed;
            CHECK(!verify_certificate_signature(*c, issuer));
        }
        work[i] ^= 0x01;
    }
    CHECK(parsed > 50);  // most flips still parse (a flipped digit of a name, say) and are caught by the signature
}

TEST_CASE("pubkey: certificate chains of the test PKI") {
    auto ok = chain_of({kCert_leafEc, kCert_interEc}, kCert_rootEc);
    REQUIRE_MESSAGE(bool(ok), msg(ok));
    REQUIRE(ok->size() == 3);
    CHECK((*ok)[0].subjectCommonName == "FA Test Leaf EC");
    CHECK((*ok)[1].subjectCommonName == "FA Test Intermediate EC");
    CHECK((*ok)[2].subjectCommonName == "FA Test Root EC");
    // an x5c that already ends with the root
    auto withRoot = chain_of({kCert_leafEc, kCert_interEc, kCert_rootEc}, kCert_rootEc);
    REQUIRE_MESSAGE(bool(withRoot), msg(withRoot));
    CHECK(withRoot->size() == 3);
    // the other PKI (RSA, SHA-256), an RSA leaf under an EC intermediate, an EC leaf under an RSA one
    CHECK(bool(chain_of({kCert_leafRsa, kCert_interRsa}, kCert_rootRsa)));
    CHECK(bool(chain_of({kCert_leafRsaUnderEc, kCert_interEc}, kCert_rootEc)));
    CHECK(bool(chain_of({kCert_leafEc2, kCert_interRsa}, kCert_rootRsa)));
    CHECK(bool(chain_of({kCert_interEc}, kCert_rootEc)));
    // the pinned root alone is no chain: no signature below it would be checked
    auto rootOnly = chain_of({kCert_rootEc}, kCert_rootEc);
    REQUIRE(!rootOnly);
    CHECK(has(rootOnly.error().message, "pinned root itself"));
    CHECK(bool(chain_of({kCert_leafLong, kCert_interEc}, kCert_rootEc)));

    // the leaf alone: its issuer is not the root
    auto alone = chain_of({kCert_leafEc}, kCert_rootEc);
    REQUIRE(!alone);
    CHECK(has(alone.error().message, "names the issuer"));
    // wrong order, a stranger, the wrong root (same name, another key), the other PKI's root
    CHECK(!chain_of({kCert_interEc, kCert_leafEc}, kCert_rootEc));
    CHECK(!chain_of({kCert_leafEc, kCert_interRsa}, kCert_rootEc));
    auto wrongKey = chain_of({kCert_leafEc, kCert_interEc}, kCert_rootOther);
    REQUIRE(!wrongKey);
    CHECK(has(wrongKey.error().message, "signature"));
    CHECK(!chain_of({kCert_leafEc, kCert_interEc}, kCert_rootRsa));
    CHECK(!chain_of({kCert_leafEc, kCert_interEc}, kAppleRootCaG3));
    CHECK(!chain_of({kCert_leafEc, kCert_interEc}, "00"));
    // an empty chain, a long one
    CHECK(has(msg(verify_chain({}, unhex(kCert_rootEc), kNow)), "empty"));
    std::vector<Bytes> nine(9, unhex(kCert_leafEc));
    CHECK(has(msg(verify_chain(nine, unhex(kCert_rootEc), kNow)), "more than the 8"));
    // a CA below its path length, a leaf that signs, keyUsage without keyCertSign, no basicConstraints
    auto deep = chain_of({kCert_leafDeep, kCert_interEc2, kCert_interEc}, kCert_rootEc);
    REQUIRE(!deep);
    CHECK(has(deep.error().message, "at most 0"));
    auto child = chain_of({kCert_child, kCert_leafEc, kCert_interEc}, kCert_rootEc);
    REQUIRE(!child);
    CHECK(has(child.error().message, "not a certificate authority"));
    auto badKu = chain_of({kCert_leafUnderBadKu}, kCert_rootBadKu);
    REQUIRE(!badKu);
    CHECK(has(badKu.error().message, "keyCertSign"));
    auto noBc = chain_of({kCert_leafUnderNoBc}, kCert_rootNoBc);
    REQUIRE(!noBc);
    CHECK(has(noBc.error().message, "not a certificate authority"));
    // SHA-1 signature, a critical extension nobody knows
    auto sha1Chain = chain_of({kCert_leafSha1, kCert_interRsa}, kCert_rootRsa);
    REQUIRE(!sha1Chain);
    CHECK(has(sha1Chain.error().message, "SHA-1"));
    auto crit = chain_of({kCert_leafCrit, kCert_interEc}, kCert_rootEc);
    REQUIRE(!crit);
    CHECK(has(crit.error().message, "critical extension 1.2.3.4.5"));
    // ... unless the caller says it reads that extension itself (the default, and any other OID, change nothing)
    {
        const std::vector<Bytes> critChain{unhex(kCert_leafCrit), unhex(kCert_interEc)};
        auto handled = verify_chain(critChain, unhex(kCert_rootEc), kNow, {{"1.2.3.4.5"}});  // entry 0: the leaf
        REQUIRE_MESSAGE(handled, (handled ? "" : handled.error().message));
        CHECK(handled->front().find_extension("1.2.3.4.5") != nullptr);
        auto other = verify_chain(critChain, unhex(kCert_rootEc), kNow, {{"1.2.3.4.6"}});
        REQUIRE(!other);
        CHECK(has(other.error().message, "critical extension 1.2.3.4.5"));
        // the OIDs are per position: named for the intermediate (entry 1) they do not excuse the leaf
        auto wrongPosition = verify_chain(critChain, unhex(kCert_rootEc), kNow, {{}, {"1.2.3.4.5"}});
        REQUIRE(!wrongPosition);
        CHECK(has(wrongPosition.error().message, "critical extension 1.2.3.4.5"));
    }
    // a v1 certificate in the chain, a damaged one
    auto v1 =
        chain_of({kCert_certV1}, kCert_rootEc);  // under another root: it fails on its version, not on leaf == root
    REQUIRE(!v1);
    CHECK(has(v1.error().message, "v3"));
    Bytes damaged = unhex(kCert_leafEc);
    damaged[damaged.size() / 3] ^= 1;
    CHECK(!verify_chain(std::vector<Bytes>{damaged, unhex(kCert_interEc)}, unhex(kCert_rootEc), kNow));
}

TEST_CASE("pubkey: certificate validity is checked against the given time") {
    const std::int64_t nb = unix_time_utc(2026, 11, 1, 0, 0, 0);
    CHECK(bool(chain_of({kCert_leafEc, kCert_interEc}, kCert_rootEc, nb)));
    auto early = chain_of({kCert_leafEc, kCert_interEc}, kCert_rootEc, nb - 1);
    REQUIRE(!early);
    CHECK(has(early.error().message, "not valid yet"));
    const std::int64_t na = unix_time_utc(2046, 11, 1, 0, 0, 0);
    CHECK(bool(chain_of({kCert_leafEc, kCert_interEc}, kCert_rootEc, na)));
    auto late = chain_of({kCert_leafEc, kCert_interEc}, kCert_rootEc, na + 1);
    REQUIRE(!late);
    CHECK(has(late.error().message, "has expired"));
    CHECK(has(msg(chain_of({kCert_leafExpired, kCert_interEc}, kCert_rootEc)), "has expired"));
    CHECK(has(msg(chain_of({kCert_leafFuture, kCert_interEc}, kCert_rootEc)), "not valid yet"));
    CHECK(!chain_of({kCert_leafExpired, kCert_interEc}, kCert_rootEc,
                    unix_time_utc(2019, 6, 1, 0, 0, 0)));  // the CA is not yet valid then
    // the same chain on a far later day fails on the leaf
    CHECK(!chain_of({kCert_leafLong, kCert_interEc}, kCert_rootEc, unix_time_utc(2062, 1, 1, 0, 0, 0)));
}

TEST_CASE("pubkey: Apple Root CA - G3 and its Worldwide Developer Relations G6 certificate") {
    const std::int64_t now = unix_time_utc(2026, 12, 1, 0, 0, 0);
    auto root = parse_certificate(unhex(kAppleRootCaG3));
    REQUIRE_MESSAGE(bool(root), msg(root));
    CHECK(root->subjectCommonName == "Apple Root CA - G3");
    CHECK(root->key.kind == KeyKind::EcP384);
    CHECK(root->isCa);
    CHECK((root->keyUsage & kKeyUsageKeyCertSign) != 0);
    CHECK(root->signatureAlgorithm == SignatureAlgorithm::EcdsaSha384);
    CHECK(root->notBefore == unix_time_utc(2014, 4, 30, 18, 19, 6));
    CHECK(root->notAfter == unix_time_utc(2039, 4, 30, 18, 19, 6));
    // the self-signature of Apple's real root verifies (ECDSA P-384 with SHA-384, over DER)
    auto self = verify_certificate_signature(*root, root->key);
    CHECK_MESSAGE(bool(self), msg(self));

    auto wwdr = parse_certificate(unhex(kAppleWwdrG6));
    REQUIRE_MESSAGE(bool(wwdr), msg(wwdr));
    CHECK(wwdr->issuerCommonName == "Apple Root CA - G3");
    CHECK(wwdr->issuer == root->subject);
    CHECK(wwdr->isCa);
    CHECK(wwdr->pathLenConstraint == 0);
    auto sig = verify_certificate_signature(*wwdr, root->key);
    CHECK_MESSAGE(bool(sig), msg(sig));
    CHECK(!verify_certificate_signature(*wwdr, wwdr->key));  // it did not sign itself

    auto chain = chain_of({kAppleWwdrG6}, kAppleRootCaG3, now);
    REQUIRE_MESSAGE(bool(chain), msg(chain));
    CHECK(chain->size() == 2);
    CHECK(bool(chain_of({kAppleWwdrG6, kAppleRootCaG3}, kAppleRootCaG3, now)));
    CHECK(!chain_of({kAppleRootCaG3}, kAppleRootCaG3, now));  // the root alone is no chain
    CHECK(!chain_of({kAppleWwdrG6}, kIsrgRootX1, now));
    CHECK(!chain_of({kAppleWwdrG6}, kCert_rootEc, now));
    auto expired = chain_of({kAppleWwdrG6}, kAppleRootCaG3, unix_time_utc(2040, 1, 1, 0, 0, 0));
    REQUIRE(!expired);
    CHECK(has(expired.error().message, "has expired"));
    CHECK(!chain_of({kAppleWwdrG6}, kAppleRootCaG3, unix_time_utc(2020, 1, 1, 0, 0, 0)));
    // a chain of ours under Apple's root does not verify
    CHECK(!chain_of({kCert_leafEc, kCert_interEc}, kAppleRootCaG3, now));
}

TEST_CASE("pubkey: public RSA roots (RSA-4096 and RSA-2048, SHA-256 self-signatures)") {
    const std::int64_t now = unix_time_utc(2026, 12, 1, 0, 0, 0);
    auto isrg = parse_certificate(unhex(kIsrgRootX1));
    REQUIRE_MESSAGE(bool(isrg), msg(isrg));
    CHECK(isrg->key.kind == KeyKind::Rsa);
    CHECK(isrg->key.rsaModulus.size() == 512);
    CHECK(isrg->signatureAlgorithm == SignatureAlgorithm::RsaSha256);
    auto self = verify_certificate_signature(*isrg, isrg->key);
    CHECK_MESSAGE(bool(self), msg(self));
    CHECK(!chain_of({kIsrgRootX1}, kIsrgRootX1, now));  // the root alone is no chain (its self-signature checked above)
    auto dc = parse_certificate(unhex(kDigiCertGlobalRootG2));
    REQUIRE_MESSAGE(bool(dc), msg(dc));
    CHECK(dc->key.rsaModulus.size() == 256);
    auto self2 = verify_certificate_signature(*dc, dc->key);
    CHECK_MESSAGE(bool(self2), msg(self2));
    CHECK(!verify_certificate_signature(*dc, isrg->key));
    // a changed byte of the signature
    Certificate broken = *dc;
    broken.signature[broken.signature.size() / 2] ^= 1;
    CHECK(!verify_certificate_signature(broken, dc->key));
}

TEST_CASE("pubkey: JWS parse") {
    auto t = jws_parse(unhex_text(kJwsEs256X5c));
    REQUIRE_MESSAGE(bool(t), msg(t));
    CHECK(t->alg == "ES256");
    CHECK(t->x5c.size() == 2);
    CHECK(t->x5c[0] == unhex(kCert_leafEc));
    CHECK(t->x5c[1] == unhex(kCert_interEc));
    CHECK(t->payload == unhex(kJwsPayload));
    CHECK(t->signature.size() == 64);
    CHECK(t->signingInput == unhex_text(kJwsEs256X5c).substr(0, unhex_text(kJwsEs256X5c).rfind('.')));
    auto kid = jws_parse(unhex_text(kJwsEs256Kid));
    REQUIRE(bool(kid));
    CHECK(kid->kid == "key-1");
    CHECK(kid->x5c.empty());
    auto es384 = jws_parse(unhex_text(kJwsEs384));
    REQUIRE(bool(es384));
    CHECK(es384->alg == "ES384");
    CHECK(es384->signature.size() == 96);
    CHECK(jws_parse(unhex_text(kJwsRs256))->alg == "RS256");

    // refused on purpose
    auto none = jws_parse(unhex_text(kJwsNone));
    REQUIRE(!none);
    CHECK(has(none.error().message, "none"));
    auto hs = jws_parse(unhex_text(kJwsHs256));
    REQUIRE(!hs);
    CHECK(has(hs.error().message, "HS256"));
    auto crit = jws_parse(unhex_text(kJwsEs256Crit));
    REQUIRE(!crit);
    CHECK(has(crit.error().message, "crit"));
    CHECK(!jws_parse(token_with_header("{\"alg\":\"es256\"}")));
    CHECK(!jws_parse(token_with_header("{\"alg\":\"PS256\"}")));
    CHECK(!jws_parse(token_with_header("{\"alg\":\"ES512\"}")));
    CHECK(!jws_parse(token_with_header("{\"alg\":\"None\"}")));
    CHECK(!jws_parse(token_with_header("{\"alg\":5}")));
    CHECK(!jws_parse(token_with_header("{}")));
    CHECK(!jws_parse(token_with_header("[]")));
    CHECK(!jws_parse(token_with_header("\"ES256\"")));
    CHECK(!jws_parse(token_with_header("{\"alg\":")));
    CHECK(bool(jws_parse(token_with_header("{\"alg\":\"ES256\"}"))));
    CHECK(!jws_parse(token_with_header("{\"alg\":\"ES256\",\"x5c\":\"abc\"}")));
    CHECK(!jws_parse(token_with_header("{\"alg\":\"ES256\",\"x5c\":[5]}")));
    CHECK(!jws_parse(token_with_header("{\"alg\":\"ES256\",\"x5c\":[]}")));
    CHECK(!jws_parse(token_with_header("{\"alg\":\"ES256\",\"x5c\":[\"AA\"]}")));
    std::string nineCerts = "{\"alg\":\"ES256\",\"x5c\":[";
    for (int i = 0; i < 9; ++i) nineCerts += std::string(i ? "," : "") + "\"AAAA\"";
    CHECK(!jws_parse(token_with_header(nineCerts + "]}")));
    // shape
    const std::string good = unhex_text(kJwsEs256Kid);
    CHECK(!jws_parse(""));
    CHECK(!jws_parse("a.b"));
    CHECK(!jws_parse(good + ".AAAA"));
    CHECK(!jws_parse(good + "="));
    CHECK(!jws_parse(" " + good));
    CHECK(!jws_parse(good + "\n"));
    std::string padded = good;
    padded.insert(padded.find('.'), "=");
    CHECK(!jws_parse(padded));
    CHECK(!jws_parse(std::string(1u << 20, 'A') + ".AAAA.AAAA"));
}

TEST_CASE("pubkey: JWS verify with a key") {
    const PublicKey leaf = key_of(kSpkiLeafEc);
    auto kid = jws_parse(unhex_text(kJwsEs256Kid));
    REQUIRE(bool(kid));
    auto r = jws_verify(*kid, leaf);
    CHECK_MESSAGE(bool(r), msg(r));
    CHECK(!jws_verify(*kid, key_of(kSpkiInterEc)));  // a P-384 key cannot verify an ES256 token
    CHECK(!jws_verify(*kid, key_of(kSpkiLeafRsa)));
    auto es384 = jws_parse(unhex_text(kJwsEs384));
    REQUIRE(bool(es384));
    CHECK(bool(jws_verify(*es384, key_of(kSpkiInterEc))));
    CHECK(!jws_verify(*es384, leaf));
    auto rs = jws_parse(unhex_text(kJwsRs256));
    REQUIRE(bool(rs));
    CHECK(bool(jws_verify(*rs, key_of(kSpkiLeafRsa))));
    CHECK(!jws_verify(*rs, leaf));
    CHECK(!jws_verify(*rs, key_of(kRsa2048Spki)));  // another RSA key
    // a changed payload, a changed header, a changed signature
    auto changed = jws_parse(with_payload(unhex_text(kJwsEs256Kid), "{\"transactionId\":\"1\"}"));
    REQUIRE(bool(changed));
    auto bad = jws_verify(*changed, leaf);
    REQUIRE(!bad);
    CHECK(has(bad.error().message, "does not match"));
    Jws sigChanged = *kid;
    sigChanged.signature[10] ^= 1;
    CHECK(!jws_verify(sigChanged, leaf));
    sigChanged = *kid;
    sigChanged.signature.pop_back();
    CHECK(!jws_verify(sigChanged, leaf));
    sigChanged = *kid;
    sigChanged.signature.push_back(0);
    CHECK(!jws_verify(sigChanged, leaf));
    Jws algChanged = *kid;
    algChanged.alg = "ES384";  // the signing input is what was signed; the key decides
    CHECK(!jws_verify(algChanged, leaf));
    Jws other = *kid;
    other.alg = "none";
    CHECK(!jws_verify(other, leaf));
    other.alg = "HS256";
    CHECK(!jws_verify(other, leaf));
}

TEST_CASE("pubkey: JWS with an x5c chain up to a pinned root") {
    auto t = jws_parse(unhex_text(kJwsEs256X5c));
    REQUIRE(bool(t));
    auto ok = jws_verify_x5c(*t, unhex(kCert_rootEc), kNow);
    REQUIRE_MESSAGE(bool(ok), msg(ok));
    REQUIRE(ok->size() == 3);
    CHECK((*ok)[0].subjectCommonName == "FA Test Leaf EC");
    auto withRoot = jws_parse(unhex_text(kJwsEs256X5cWithRoot));
    REQUIRE(bool(withRoot));
    CHECK(bool(jws_verify_x5c(*withRoot, unhex(kCert_rootEc), kNow)));
    auto rsa = jws_parse(unhex_text(kJwsRs256X5c));
    REQUIRE(bool(rsa));
    CHECK(bool(jws_verify_x5c(*rsa, unhex(kCert_rootRsa), kNow)));
    CHECK(!jws_verify_x5c(*rsa, unhex(kCert_rootEc), kNow));
    // another root, a root of the same name and another key, Apple's root
    CHECK(!jws_verify_x5c(*t, unhex(kCert_rootOther), kNow));
    CHECK(!jws_verify_x5c(*t, unhex(kAppleRootCaG3), kNow));
    CHECK(!jws_verify_x5c(*withRoot, unhex(kCert_rootOther), kNow));
    // the clock
    CHECK(has(msg(jws_verify_x5c(*t, unhex(kCert_rootEc), unix_time_utc(2026, 10, 1, 0, 0, 0))), "not valid yet"));
    CHECK(has(msg(jws_verify_x5c(*t, unhex(kCert_rootEc), unix_time_utc(2050, 1, 1, 0, 0, 0))), "has expired"));
    auto expired = jws_parse(unhex_text(kJwsEs256X5cExpired));
    REQUIRE(bool(expired));
    CHECK(has(msg(jws_verify_x5c(*expired, unhex(kCert_rootEc), kNow)), "has expired"));
    // no x5c, a changed payload, a signature by another key than the leaf's
    auto kid = jws_parse(unhex_text(kJwsEs256Kid));
    REQUIRE(bool(kid));
    CHECK(has(msg(jws_verify_x5c(*kid, unhex(kCert_rootEc), kNow)), "x5c"));
    auto changed = jws_parse(with_payload(unhex_text(kJwsEs256X5c), "{\"transactionId\":\"2\"}"));
    REQUIRE(bool(changed));
    CHECK(!jws_verify_x5c(*changed, unhex(kCert_rootEc), kNow));
    Jws swapped = *t;  // header chain of one token, signature of the key of another certificate
    swapped.x5c = {unhex(kCert_interEc), unhex(kCert_interEc)};
    CHECK(!jws_verify_x5c(swapped, unhex(kCert_rootEc), kNow));
}

TEST_CASE("pubkey: bignum and Montgomery arithmetic") {
    using namespace fa::crypto::detail;
    auto load = [](Num& n, std::string_view hexText) {
        std::string h(hexText);
        if (h.size() % 2) h = "0" + h;
        return num_from_be(n, unhex(h));
    };
    auto text = [](const Num& n, std::size_t len) {
        Bytes b(len * 4);
        REQUIRE(num_to_be(n.data(), len, b.data(), b.size()));
        std::string h = hex_encode(b);
        const std::size_t nz = h.find_first_not_of('0');
        return nz == std::string::npos ? std::string("0") : h.substr(nz);
    };

    SUBCASE("conversion") {
        Num n;
        CHECK(num_from_be(n, unhex("00000000000000ff")) == 1);
        CHECK(n[0] == 0xff);
        CHECK(num_from_be(n, unhex("0102030405060708090a")) == 3);
        CHECK(n[0] == 0x0708090au);
        CHECK(n[1] == 0x03040506u);
        CHECK(n[2] == 0x0102u);
        CHECK(num_from_be(n, {}) == 1);
        CHECK(num_bits(n.data(), 1) == 0);
        CHECK(num_from_be(n, Bytes(512, 0xff)) == 128);
        CHECK(num_bits(n.data(), 128) == 4096);
        CHECK(num_from_be(n, Bytes(513, 0xff)) == 0);  // too large
        CHECK(num_from_be(n, Bytes(600, 0)) == 1);     // leading zeros are free
        Num a;
        load(a, "0100000000");
        Bytes out(4);
        CHECK(!num_to_be(a.data(), 2, out.data(), out.size()));  // does not fit in 4 bytes
        Bytes out5(5);
        CHECK(num_to_be(a.data(), 2, out5.data(), out5.size()));
        CHECK(hex_encode(out5) == "0100000000");
        CHECK(num_bits(a.data(), 2) == 33);
    }
    SUBCASE("one limb modulus") {
        Num m, x, base, out, e;
        const std::size_t len = load(m, "fffffffb");
        Mont mont;
        REQUIRE(mont.init(m.data(), len));
        load(x, "10000000000000005");
        mont.reduce(out.data(), x.data(), 3);
        CHECK(text(out, 1) == "1e");
        load(base, "07");
        mont.to_mont(base.data(), base.data());
        load(e, "3039");
        for (std::size_t bits : {14u, 16u, 32u}) {
            mont.pow(out.data(), base.data(), e.data(), 1, bits);
            mont.from_mont(out.data(), out.data());
            CHECK(text(out, 1) == "22d9b986");
        }
        Num zero{};
        Num bad;
        CHECK(!mont.init(zero.data(), 1));  // 0
        load(bad, "fffffffc");
        CHECK(!mont.init(bad.data(), 1));  // even
        load(bad, "01");
        CHECK(!mont.init(bad.data(), 1));  // 1
    }
    SUBCASE("a 192-bit modulus: add, sub, mul, pow") {
        Num m, a, b, out, e;
        const std::size_t len = load(m, "ffffffffffffffffffffffffffffffffffffffffffffff13");
        REQUIRE(len == 6);
        Mont mont;
        REQUIRE(mont.init(m.data(), len));
        load(a, "fd73d97e447606d3fc9a3cbcedd90f1c0e95877eca2de324");
        load(b, "1234567890abcdef1234567890abcdef1234567890abcdef");
        mont.add(out.data(), a.data(), b.data());
        CHECK(text(out, len) == "fa82ff6d521d4c30ece93357e84dd0b20c9ddf75ad9b200");
        mont.sub(out.data(), a.data(), b.data());
        CHECK(text(out, len) == "eb3f8305b3ca38e4ea65e6445d2d412cfc61310639821535");
        mont.sub(out.data(), b.data(), a.data());  // wraps below zero
        mont.add(out.data(), out.data(), a.data());
        CHECK(text(out, len) == text(b, len));
        Num am, bm;
        mont.to_mont(am.data(), a.data());
        mont.to_mont(bm.data(), b.data());
        mont.mul(out.data(), am.data(), bm.data());
        mont.from_mont(out.data(), out.data());
        CHECK(text(out, len) == "15f2672365da44481e8b90fd0d019b059e23d8844c74bf18");
        load(e, "4d");
        mont.pow(out.data(), am.data(), e.data(), 1, 7);
        mont.from_mont(out.data(), out.data());
        CHECK(text(out, len) == "f81e6617657b640e4f8227a7ab4de9344ee15ffcd56d0688");
        // 1 in Montgomery form
        mont.one(out.data());
        mont.from_mont(out.data(), out.data());
        CHECK(text(out, len) == "1");
    }
    SUBCASE("Fermat on Mersenne primes of 127, 607 and 3217 bits") {
        for (int exponent : {127, 607, 3217}) {
            CAPTURE(exponent);
            const std::size_t len = (std::size_t(exponent) + 31) / 32;
            Num m;
            m.fill(0);
            for (int bit = 0; bit < exponent; ++bit) m[std::size_t(bit) / 32] |= Limb(1) << (bit % 32);
            Mont mont;
            REQUIRE(mont.init(m.data(), len));
            Num e = m;
            e[0] -= 1;  // p - 1
            Num base;
            base.fill(0);
            base[0] = 3;
            mont.to_mont(base.data(), base.data());
            Num out;
            mont.pow(out.data(), base.data(), e.data(), len, std::size_t(exponent));
            mont.from_mont(out.data(), out.data());
            CHECK(text(out, len) == "1");
            // and a^p = a
            mont.pow(out.data(), base.data(), m.data(), len, std::size_t(exponent));
            mont.from_mont(out.data(), out.data());
            CHECK(text(out, len) == "3");
        }
    }
    SUBCASE("reduce a long number") {
        Num m, x, out;
        const std::size_t len = load(m, "7fffffffffffffffffffffffffffffff");
        REQUIRE(len == 4);
        Mont mont;
        REQUIRE(mont.init(m.data(), len));
        // 0xdeadbeef * 2^300 + 12345 needs 11 limbs
        x.fill(0);
        x[0] = 12345;
        x[9] = Limb(0xdeadbeef) << 12;
        x[10] = Limb(0xdeadbeef) >> 20;
        mont.reduce(out.data(), x.data(), 11);
        CHECK(text(out, len) == "37ab6fbbc00000003039");
        // a number already below the modulus stays, the modulus itself gives 0
        Num p, big, r;
        const std::size_t plen = load(p, "7fffffffffffffffffffffffffffffffffffffff");
        Mont mp;
        REQUIRE(mp.init(p.data(), plen));
        load(big, "7ffffffffffffffffffffffffffffffffffffffe");  // p - 1 reduces to itself
        mp.reduce(r.data(), big.data(), plen);
        CHECK(text(r, plen) == "7ffffffffffffffffffffffffffffffffffffffe");
        mp.reduce(r.data(), p.data(), plen);
        CHECK(text(r, plen) == "0");
    }
}

TEST_CASE("pubkey: timings of one P-384 verify and one RSA-2048 verify" * doctest::skip()) {
    // Not part of the suite (run with `--no-skip -tc="*timings*"`): prints what one operation costs on this machine.
    const EcdsaMsgVector* v384 = nullptr;
    for (const EcdsaMsgVector& v : kEcdsaMsgVectors)
        if (std::string(v.name) == "p384-sha384-2") v384 = &v;
    REQUIRE(v384 != nullptr);
    const PublicKey ec = key_of(v384->spki);
    const Bytes message = unhex(v384->message);
    const Bytes raw = unhex(v384->sigRaw);
    const int rounds = 50;
    auto t0 = std::chrono::steady_clock::now();
    for (int i = 0; i < rounds; ++i) REQUIRE(bool(ecdsa_verify(ec, HashAlg::Sha384, message, raw, EcdsaFormat::Raw)));
    const double ecMs =
        std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t0).count() / rounds;
    const PublicKey rsa = key_of(kRsa2048Spki);
    const Bytes sig = unhex(kRsa2048SigSha256);
    const Bytes text = to_bytes(kRsaSignMessage);
    t0 = std::chrono::steady_clock::now();
    for (int i = 0; i < rounds; ++i) REQUIRE(bool(rsa_pkcs1_verify(rsa, HashAlg::Sha256, text, sig)));
    const double rsaMs =
        std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t0).count() / rounds;
    MESSAGE("P-384 verify: " << ecMs << " ms, RSA-2048 verify: " << rsaMs << " ms");
}
