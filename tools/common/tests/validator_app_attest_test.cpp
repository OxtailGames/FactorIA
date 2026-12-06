// The validator's Apple proofs that are not purchases (tools/common/src/validator_app_attest.cpp and the AppTransaction part of
// validator_apple.cpp): App Attest attestation objects and assertions, and the AppTransaction JWS. Pure functions, no network.
//
// What is real: Apple's App Attestation Root CA (its bytes, name and SHA-256). What is built here: a test root, intermediate and key
// that stand in for Apple's for every failing check, and a test chain shaped like the App Store's for the AppTransaction (the same
// helpers the Apple checker's tests use, small copies).
#include <doctest.h>

#include <cstdint>
#include <cstdio>
#include <functional>
#include <initializer_list>
#include <limits>
#include <optional>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/cbor.h"
#include "fa/core/crypto.h"
#include "fa/core/json.h"
#include "fa/core/pubkey.h"
#include "fa/tooling/ecdsa_sign.h"
#include "validator_app_attest.h"
#include "validator_apple.h"

using namespace fa;
using fa::crypto::Bytes;

namespace {

// ---- bytes and DER ----------------------------------------------------------------------------------------------------------

Bytes unhex(std::string_view text) {
    Bytes out;
    for (std::size_t i = 0; i + 1 < text.size(); i += 2)
        out.push_back(std::uint8_t(std::stoi(std::string(text.substr(i, 2)), nullptr, 16)));
    return out;
}

std::string base64_standard(const Bytes& data) {
    static const char* const kAlphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
    std::string out;
    for (std::size_t i = 0; i < data.size(); i += 3) {
        const std::uint32_t v = (std::uint32_t(data[i]) << 16) |
                                (i + 1 < data.size() ? std::uint32_t(data[i + 1]) << 8 : 0u) |
                                (i + 2 < data.size() ? data[i + 2] : 0u);
        out += kAlphabet[(v >> 18) & 63];
        out += kAlphabet[(v >> 12) & 63];
        out += i + 1 < data.size() ? kAlphabet[(v >> 6) & 63] : '=';
        out += i + 2 < data.size() ? kAlphabet[v & 63] : '=';
    }
    return out;
}

Bytes bytes_of(const std::string& text) { return Bytes(text.begin(), text.end()); }

Bytes sha256_of(const Bytes& data) {
    const auto d = crypto::sha256(data);
    return Bytes(d.begin(), d.end());
}

Bytes join(std::initializer_list<Bytes> parts) {
    Bytes out;
    for (const Bytes& p : parts) out.insert(out.end(), p.begin(), p.end());
    return out;
}

Bytes tlv(std::uint8_t tag, const Bytes& content) {
    Bytes out{tag};
    if (content.size() < 128) {
        out.push_back(std::uint8_t(content.size()));
    } else if (content.size() < 256) {
        out.push_back(0x81);
        out.push_back(std::uint8_t(content.size()));
    } else {
        out.push_back(0x82);
        out.push_back(std::uint8_t(content.size() >> 8));
        out.push_back(std::uint8_t(content.size() & 255));
    }
    out.insert(out.end(), content.begin(), content.end());
    return out;
}

Bytes sequence(std::initializer_list<Bytes> parts) { return tlv(0x30, join(parts)); }

Bytes integer_of(Bytes big) {
    std::size_t skip = 0;
    while (skip + 1 < big.size() && big[skip] == 0) ++skip;
    big.erase(big.begin(), big.begin() + std::ptrdiff_t(skip));
    if (big[0] & 0x80) big.insert(big.begin(), 0);
    return tlv(0x02, big);
}

Bytes oid_of(const char* hexOid) { return tlv(0x06, unhex(hexOid)); }

Bytes name_of(const std::string& commonName) {
    return sequence({tlv(0x31, sequence({oid_of("550403"), tlv(0x0c, bytes_of(commonName))}))});
}

struct Day {
    int year, month, day;
};

Bytes time_of(Day d) {
    char text[16];
    std::snprintf(text, sizeof text, "%02d%02d%02d000000Z", d.year % 100, d.month, d.day);
    return tlv(0x17, Bytes(text, text + 13));
}

Bytes extension(const char* hexOid, bool critical, const Bytes& valueDer) {
    Bytes body = oid_of(hexOid);
    if (critical) body = join({body, Bytes{0x01, 0x01, 0xff}});
    return sequence({join({body, tlv(0x04, valueDer)})});
}

Bytes ecdsa_sha256_algorithm() { return sequence({oid_of("2a8648ce3d040302")}); }

EcPrivateKey key_of_label(std::uint8_t label) {
    auto key = ec_private_key_from_scalar(Bytes(32, label));
    REQUIRE(key.ok());
    return std::move(*key);
}

// DER of the signature `ecdsa_sign_p256_sha256` makes (r || s) as the SEQUENCE X.509 and App Attest use.
Bytes der_signature(const Bytes& raw) {
    return sequence({integer_of(Bytes(raw.begin(), raw.begin() + 32)), integer_of(Bytes(raw.begin() + 32, raw.end()))});
}

Bytes sign_der(const EcPrivateKey& key, const Bytes& message) {
    auto raw = ecdsa_sign_p256_sha256(key, message);
    REQUIRE(raw.ok());
    return der_signature(*raw);
}

constexpr const char* kOidNonce = "2a864886f763640802";                 // 1.2.840.113635.100.8.2
constexpr const char* kOidLeafMarker = "2a864886f76364060b01";          // 1.2.840.113635.100.6.11.1
constexpr const char* kOidIntermediateMarker = "2a864886f76364060201";  // 1.2.840.113635.100.6.2.1

// A certificate: `extensions` are the full extension elements to put in it (a CA gets basicConstraints and keyUsage from the caller).
Bytes make_certificate(const std::string& subject, const Bytes& subjectPoint, const std::string& issuer,
                       const EcPrivateKey& issuerKey, int serial, Day from, Day to,
                       const std::vector<Bytes>& extensions) {
    Bytes extensionsDer;
    for (const Bytes& e : extensions) extensionsDer.insert(extensionsDer.end(), e.begin(), e.end());
    const Bytes spki = sequence({sequence({oid_of("2a8648ce3d0201"), oid_of("2a8648ce3d030107")}),
                                 tlv(0x03, join({Bytes{0x00}, subjectPoint}))});
    const Bytes tbs = sequence({tlv(0xa0, Bytes{0x02, 0x01, 0x02}), integer_of(Bytes{std::uint8_t(serial)}),
                                ecdsa_sha256_algorithm(), name_of(issuer), sequence({time_of(from), time_of(to)}),
                                name_of(subject), spki, tlv(0xa3, sequence({extensionsDer}))});
    auto raw = ecdsa_sign_p256_sha256(issuerKey, tbs);
    REQUIRE(raw.ok());
    return sequence({tbs, ecdsa_sha256_algorithm(), tlv(0x03, join({Bytes{0x00}, der_signature(*raw)}))});
}

std::vector<Bytes> ca_extensions(const char* markerOid = nullptr) {
    std::vector<Bytes> out = {extension("551d13", true, sequence({Bytes{0x01, 0x01, 0xff}})),
                              extension("551d0f", true, Bytes{0x03, 0x02, 0x02, 0x04})};
    if (markerOid) out.push_back(extension(markerOid, true, Bytes{0x05, 0x00}));
    return out;
}

// ---- a CBOR writer, enough for the objects ------------------------------------------------------------------------------------

Bytes cbor_head(unsigned major, std::uint64_t n) {
    Bytes out;
    const std::uint8_t m = std::uint8_t(major << 5);
    if (n < 24) {
        out.push_back(std::uint8_t(m | n));
    } else if (n < 256) {
        out = {std::uint8_t(m | 24), std::uint8_t(n)};
    } else if (n < 65536) {
        out = {std::uint8_t(m | 25), std::uint8_t(n >> 8), std::uint8_t(n)};
    } else {
        out = {std::uint8_t(m | 26), std::uint8_t(n >> 24), std::uint8_t(n >> 16), std::uint8_t(n >> 8),
               std::uint8_t(n)};
    }
    return out;
}

Bytes cbor_bytes(const Bytes& b) { return join({cbor_head(2, b.size()), b}); }
Bytes cbor_text(const std::string& s) { return join({cbor_head(3, s.size()), bytes_of(s)}); }
Bytes cbor_uint(std::uint64_t n) { return cbor_head(0, n); }
Bytes cbor_array(const std::vector<Bytes>& items) {
    Bytes out = cbor_head(4, items.size());
    for (const Bytes& i : items) out.insert(out.end(), i.begin(), i.end());
    return out;
}
Bytes cbor_map(const std::vector<std::pair<Bytes, Bytes>>& entries) {
    Bytes out = cbor_head(5, entries.size());
    for (const auto& [k, v] : entries) {
        out.insert(out.end(), k.begin(), k.end());
        out.insert(out.end(), v.begin(), v.end());
    }
    return out;
}
std::pair<Bytes, Bytes> field(const std::string& key, const Bytes& value) { return {cbor_text(key), value}; }

// ---- the stand-in for Apple's App Attest PKI and a device -------------------------------------------------------------------------

const std::string kAppId = "ABCDE12345.com.example.game";
const Bytes kChallenge = bytes_of("a challenge the server issued once");
const std::int64_t kNow = crypto::unix_time_utc(2025, 6, 1, 12, 0, 0);

Bytes aaguid_for(bool development) {
    Bytes out(16, 0);
    const std::string text = development ? "appattestdevelop" : "appattest";
    std::copy(text.begin(), text.end(), out.begin());
    return out;
}

Bytes counter_bytes(std::uint32_t n) {
    return {std::uint8_t(n >> 24), std::uint8_t(n >> 16), std::uint8_t(n >> 8), std::uint8_t(n)};
}

struct AttestParts {
    std::string fmt = "apple-appattest";
    std::string appId = kAppId;
    Bytes challenge = kChallenge;
    bool development = false;
    std::uint32_t counter = 0;
    std::optional<Bytes> aaguid;        // replaces the one of `development`
    std::optional<Bytes> credentialId;  // replaces the key id
    std::optional<Bytes> nonce;         // replaces the nonce of the certificate
    bool nonceExtension = true;         // false: the leaf has no nonce extension
    Bytes nonceExtensionValue;          // non-empty: replaces the extension's DER
    bool receipt = true;
    bool x5cItemIsText = false;
    Day leafFrom{2025, 5, 30}, leafTo{2025, 6, 10};
};

struct Device {
    EcPrivateKey rootKey, intermediateKey, appKey;
    Bytes root, intermediate;
    explicit Device(std::uint8_t seed = 0x20)
        : rootKey(key_of_label(seed)), intermediateKey(key_of_label(std::uint8_t(seed + 1))),
          appKey(key_of_label(std::uint8_t(seed + 2))) {
        root = make_certificate("Test App Attestation Root", rootKey.publicPoint, "Test App Attestation Root", rootKey,
                                1, {2000, 1, 1}, {2049, 1, 1}, ca_extensions());
        intermediate =
            make_certificate("Test App Attestation CA 1", intermediateKey.publicPoint, "Test App Attestation Root",
                             rootKey, 2, {2010, 1, 1}, {2045, 1, 1}, ca_extensions());
    }
    Bytes key_id_bytes() const { return sha256_of(appKey.publicPoint); }
    std::string key_id() const { return base64_standard(key_id_bytes()); }

    Bytes auth_data(const AttestParts& p) const {
        const Bytes cose = cbor_map(
            {{cbor_uint(1), cbor_uint(2)},
             {cbor_uint(3), cbor_head(1, 6)},
             {cbor_head(1, 0), cbor_uint(1)},
             {cbor_head(1, 1), cbor_bytes(Bytes(appKey.publicPoint.begin() + 1, appKey.publicPoint.begin() + 33))},
             {cbor_head(1, 2), cbor_bytes(Bytes(appKey.publicPoint.begin() + 33, appKey.publicPoint.end()))}});
        const Bytes credential = p.credentialId ? *p.credentialId : key_id_bytes();
        return join({sha256_of(bytes_of(p.appId)), Bytes{0x40}, counter_bytes(p.counter),
                     p.aaguid ? *p.aaguid : aaguid_for(p.development),
                     Bytes{std::uint8_t(credential.size() >> 8), std::uint8_t(credential.size())}, credential, cose});
    }

    // The attestation object the device would make.
    Bytes attestation(const AttestParts& p = {}) const {
        const Bytes authData = auth_data(p);
        const Bytes nonce = p.nonce ? *p.nonce : sha256_of(join({authData, sha256_of(p.challenge)}));
        std::vector<Bytes> extensions;
        if (p.nonceExtension)
            extensions.push_back(extension(kOidNonce, false,
                                           !p.nonceExtensionValue.empty() ? p.nonceExtensionValue
                                                                          : sequence({tlv(0xa1, tlv(0x04, nonce))})));
        else
            extensions.push_back(
                extension("551d13", false, sequence({})));  // a certificate needs at least one extension
        const Bytes leaf =
            make_certificate("Test Credential Certificate", appKey.publicPoint, "Test App Attestation CA 1",
                             intermediateKey, 3, p.leafFrom, p.leafTo, extensions);
        std::vector<std::pair<Bytes, Bytes>> stmt = {
            field("x5c", cbor_array({p.x5cItemIsText ? cbor_text("not a certificate") : cbor_bytes(leaf),
                                     cbor_bytes(intermediate)}))};
        if (p.receipt) stmt.push_back(field("receipt", cbor_bytes(bytes_of("receipt bytes"))));
        return cbor_map({field("fmt", cbor_text(p.fmt)), field("attStmt", cbor_map(stmt)),
                         field("authData", cbor_bytes(authData))});
    }

    // The assertion the device would make for `clientData` at `counter`.
    Bytes assertion(const Bytes& clientData, std::uint32_t counter, const std::string& appId = kAppId,
                    const EcPrivateKey* signer = nullptr, bool signatureAsText = false) const {
        const Bytes authenticatorData = join({sha256_of(bytes_of(appId)), Bytes{0x00}, counter_bytes(counter)});
        const Bytes nonce = sha256_of(join({authenticatorData, sha256_of(clientData)}));
        const Bytes signature = sign_der(signer ? *signer : appKey, nonce);
        return cbor_map({field("signature", signatureAsText ? cbor_text("x") : cbor_bytes(signature)),
                         field("authenticatorData", cbor_bytes(authenticatorData))});
    }

    AppAttestRequest request(const AttestParts& p = {}) const {
        AppAttestRequest r;
        r.keyId = key_id();
        r.challenge = kChallenge;
        r.appId = kAppId;
        r.environment = p.development ? AppAttestEnvironment::Development : AppAttestEnvironment::Production;
        r.now = kNow;
        r.root = root;
        return r;
    }
};

crypto::PublicKey public_key_of(const Device& device) {
    crypto::PublicKey key;
    key.kind = crypto::KeyKind::EcP256;
    key.ecPoint = device.appKey.publicPoint;
    return key;
}

Bytes cbor_bytes_field(const CborValue& map, const char* key) {
    const CborValue* v = map.find_text(key);
    REQUIRE(v != nullptr);
    auto bytes = v->as_bytes();
    REQUIRE(bytes.ok());
    return Bytes(bytes->begin(), bytes->end());
}

void expect_error(const AppleProofError& e, const std::string& code) {
    CHECK(e.code == code);
    CHECK_FALSE(e.message.empty());
    CHECK_FALSE(e.hint.empty());
}

template <class T>
void expect_failure(const AppleProof<T>& r, const std::string& code) {
    REQUIRE_MESSAGE(!r.ok(), "expected " << code << ", but the proof was accepted");
    expect_error(r.error(), code);
}

template <class T>
void require_ok(const AppleProof<T>& r) {
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().code + ": " + r.error().message));
}

struct ScopedSeams {
    AppleSeams saved;
    ScopedSeams() : saved(apple_seams()) {}
    ~ScopedSeams() { apple_seams() = saved; }
};

}  // namespace

// ---- the pinned root ---------------------------------------------------------------------------------------------------------

TEST_CASE("app attest: the pinned root is Apple's App Attestation Root CA (the file Apple publishes, its SHA-256 as "
          "computed from it)") {
    const Bytes& der = apple_app_attest_root_der();
    CHECK(crypto::hex_encode(sha256_of(der)) == "1cb9823ba28ba6ad2d33a006941de2ae4f513ef1d4e831b9f7e0fa7b6242c932");
    auto root = crypto::parse_certificate(der);
    REQUIRE_MESSAGE(root.ok(), (root.ok() ? "" : root.error().message));
    CHECK(root->subjectCommonName == "Apple App Attestation Root CA");
    CHECK(root->issuerCommonName == "Apple App Attestation Root CA");
    CHECK(root->isCa);
    CHECK(root->key.kind == crypto::KeyKind::EcP384);
    CHECK(root->notBefore == crypto::unix_time_utc(2020, 3, 18, 18, 32, 53));
    CHECK(root->notAfter == crypto::unix_time_utc(2045, 3, 15, 0, 0, 0));
    // it is not the App Store's root
    CHECK(der != apple_root_ca_g3_der());
}

// ---- a device like a real one: a three-day leaf, judged at the clock the server gives, and a double-hashed assertion --------------------

TEST_CASE("app attest: a device's attestation and assertion, with a certificate that lives three days") {
    const Device device;
    AttestParts parts;
    parts.development = true;
    parts.leafFrom = {2025, 5, 30};
    parts.leafTo = {2025, 6,
                    2};  // Apple's credential certificates are short-lived: only the clock of the day accepts them
    const Bytes object = device.attestation(parts);
    AppAttestRequest request = device.request(parts);
    request.now = crypto::unix_time_utc(2025, 5, 31, 22, 13, 30);

    auto attested = verify_app_attestation(object, request);
    require_ok(attested);
    CHECK(attested->counter == 0);
    CHECK(attested->publicKey.ecPoint == device.appKey.publicPoint);
    CHECK(attested->keyId.size() == 32);
    CHECK(attested->receipt == bytes_of("receipt bytes"));
    CHECK(attested->certNotAfter == crypto::unix_time_utc(2025, 6, 2, 0, 0, 0));

    SUBCASE("the same object in the production environment is attestation_environment") {
        request.environment = AppAttestEnvironment::Production;
        expect_failure(verify_app_attestation(object, request), "attestation_environment");
    }
    SUBCASE("another challenge is attestation_nonce") {
        request.challenge = bytes_of("another challenge");
        expect_failure(verify_app_attestation(object, request), "attestation_nonce");
    }
    SUBCASE("another app id is attestation_app_id") {
        request.appId = "ZYXWV98765.com.example.other";
        expect_failure(verify_app_attestation(object, request), "attestation_app_id");
    }
    SUBCASE("after the certificate's three days it is attestation_chain, and the hint names the clock") {
        request.now = crypto::unix_time_utc(2025, 6, 9, 0, 0, 0);
        auto r = verify_app_attestation(object, request);
        expect_failure(r, "attestation_chain");
        CHECK(r.error().hint.find("clock") != std::string::npos);
    }
    SUBCASE("before the certificate's first day it is attestation_chain too") {
        request.now = crypto::unix_time_utc(2025, 5, 20, 0, 0, 0);
        expect_failure(verify_app_attestation(object, request), "attestation_chain");
    }
    SUBCASE("a test chain does not pass for Apple's: with no root given, Apple's pinned root judges it") {
        request.root.clear();
        expect_failure(verify_app_attestation(object, request), "attestation_chain");
    }
    SUBCASE("another root in the seam does not accept this chain") {
        ScopedSeams guard;
        apple_seams().appAttestRoot = Device(0x40).root;
        request.root.clear();
        expect_failure(verify_app_attestation(object, request), "attestation_chain");
    }
    SUBCASE("a flipped byte of the object is refused, whichever check it hits") {
        // spread over the whole object; only the receipt (opaque to the checks) may go through
        std::size_t refused = 0;
        for (std::size_t at = 0; at < object.size(); at += 7) {
            Bytes damaged = object;
            damaged[at] ^= 0x01;
            if (!verify_app_attestation(damaged, request).ok()) ++refused;
        }
        CHECK(refused > 40);
        for (std::size_t at : {std::size_t(10), object.size() - 5}) {
            Bytes damaged = object;
            damaged[at] ^= 0x01;
            CHECK_FALSE(verify_app_attestation(damaged, request).ok());
        }
    }

    // the assertion: the key was stored with counter 0, and it asserts counter 1 over a client data
    AppAssertionRequest assertionRequest;
    assertionRequest.publicKey = attested->publicKey;
    assertionRequest.storedCounter = 0;
    assertionRequest.clientData = bytes_of("a request body the server hashes the same way");
    assertionRequest.appId = kAppId;
    const Bytes assertion = device.assertion(assertionRequest.clientData, 1);
    auto counter = verify_app_assertion(assertion, assertionRequest);
    require_ok(counter);
    CHECK(*counter == 1);

    SUBCASE("the same assertion again is assertion_replay") {
        assertionRequest.storedCounter = 1;
        expect_failure(verify_app_assertion(assertion, assertionRequest), "assertion_replay");
    }
    SUBCASE("other client data is assertion_signature") {
        assertionRequest.clientData = bytes_of("another request body");
        expect_failure(verify_app_assertion(assertion, assertionRequest), "assertion_signature");
    }
    SUBCASE("the nonce is hashed again inside the signature: a signature over the nonce's own bytes is not accepted") {
        // ECDSA-SHA256 over nonce = SHA-256(authenticatorData || SHA-256(clientData)): the signing function hashes `nonce`
        // once more. A device that signed authenticatorData || SHA-256(clientData) with one hash only is refused.
        const Bytes authenticatorData = join({sha256_of(bytes_of(kAppId)), Bytes{0x00}, counter_bytes(1)});
        const Bytes preimage = join({authenticatorData, sha256_of(assertionRequest.clientData)});
        const Bytes singleHash = cbor_map({field("signature", cbor_bytes(sign_der(device.appKey, preimage))),
                                           field("authenticatorData", cbor_bytes(authenticatorData))});
        expect_failure(verify_app_assertion(singleHash, assertionRequest), "assertion_signature");
    }
}

// ---- attestation, one case per check -------------------------------------------------------------------------------------------------

TEST_CASE("app attest: an attestation made for this app, challenge and key verifies, in either environment") {
    const Device device;
    auto good = verify_app_attestation(device.attestation(), device.request());
    require_ok(good);
    CHECK(good->counter == 0);
    CHECK(good->keyId == device.key_id_bytes());
    CHECK(good->publicKey.kind == crypto::KeyKind::EcP256);
    CHECK(good->publicKey.ecPoint == device.appKey.publicPoint);
    CHECK(good->receipt == bytes_of("receipt bytes"));
    CHECK(good->certNotAfter == crypto::unix_time_utc(2025, 6, 10, 0, 0, 0));

    AttestParts dev;
    dev.development = true;
    require_ok(verify_app_attestation(device.attestation(dev), device.request(dev)));
}

TEST_CASE("app attest: the root of a request comes from the request, then the seam, then Apple's pin") {
    const Device device;
    AppAttestRequest request = device.request();
    request.root.clear();
    // no root given: Apple's pinned one, which did not sign this chain
    expect_failure(verify_app_attestation(device.attestation(), request), "attestation_chain");
    {
        ScopedSeams guard;
        apple_seams().appAttestRoot = device.root;
        require_ok(verify_app_attestation(device.attestation(), request));
    }
    expect_failure(verify_app_attestation(device.attestation(), request), "attestation_chain");  // the seam is put back
}

TEST_CASE("app attest: a request that is wrong is refused before the object is read") {
    const Device device;
    const Bytes object = device.attestation();
    for (const std::string& bad :
         {std::string(), std::string("not base64!"), std::string("AAAA"), base64_standard(Bytes(31, 1)),
          base64_standard(Bytes(33, 1)), device.key_id().substr(0, 43)}) {
        AppAttestRequest request = device.request();
        request.keyId = bad;
        expect_failure(verify_app_attestation(object, request), "invalid_key_id");
    }
    for (const std::string& bad :
         {std::string(), std::string("com.example.game"), std::string("abcde12345.com.example.game"),
          std::string("ABCDE1234.com.example.game"), std::string("ABCDE12345."), std::string("ABCDE12345.bad id")}) {
        AppAttestRequest request = device.request();
        request.appId = bad;
        expect_failure(verify_app_attestation(object, request), "invalid_app_id");
    }
}

TEST_CASE("app attest: an attestation that is not Apple's object is attestation_malformed or attestation_format") {
    const Device device;
    const AppAttestRequest request = device.request();
    const Bytes good = device.attestation();

    expect_failure(verify_app_attestation(Bytes{}, request), "attestation_malformed");
    expect_failure(verify_app_attestation(Bytes{0xff, 0x00}, request), "attestation_malformed");
    Bytes trailing = good;
    trailing.push_back(0x00);
    expect_failure(verify_app_attestation(trailing, request),
                   "attestation_malformed");  // a second item cannot hide behind the first
    expect_failure(verify_app_attestation(cbor_array({cbor_uint(1)}), request), "attestation_malformed");
    expect_failure(verify_app_attestation(cbor_map({}), request), "attestation_format");

    AttestParts wrongFormat;
    wrongFormat.fmt = "packed";
    expect_failure(verify_app_attestation(device.attestation(wrongFormat), request), "attestation_format");

    auto without = [&](const char* dropped) {
        // the same object with one field of the top-level map or of attStmt left out
        const Bytes authData = device.auth_data({});
        std::vector<std::pair<Bytes, Bytes>> stmt = {field("x5c", cbor_array({cbor_bytes(device.intermediate)})),
                                                     field("receipt", cbor_bytes(bytes_of("r")))};
        std::vector<std::pair<Bytes, Bytes>> top = {field("fmt", cbor_text("apple-appattest")),
                                                    field("attStmt", cbor_map(stmt)),
                                                    field("authData", cbor_bytes(authData))};
        const std::string key = dropped;
        auto erase_if = [&](std::vector<std::pair<Bytes, Bytes>>& map) {
            for (auto it = map.begin(); it != map.end(); ++it)
                if (it->first == cbor_text(key)) {
                    map.erase(it);
                    break;
                }
        };
        erase_if(stmt);
        top[1] = field("attStmt", cbor_map(stmt));
        erase_if(top);
        return cbor_map(top);
    };
    expect_failure(verify_app_attestation(without("attStmt"), request), "attestation_malformed");
    expect_failure(verify_app_attestation(without("authData"), request), "attestation_malformed");
    expect_failure(verify_app_attestation(without("x5c"), request), "attestation_malformed");
    expect_failure(verify_app_attestation(without("receipt"), request), "attestation_malformed");

    AttestParts text;
    text.x5cItemIsText = true;
    expect_failure(verify_app_attestation(device.attestation(text), request), "attestation_malformed");
    AttestParts noReceipt;
    noReceipt.receipt = false;
    expect_failure(verify_app_attestation(device.attestation(noReceipt), request), "attestation_malformed");

    // authData too short for the credential id length
    const Bytes shortAuth = Bytes(40, 0);
    expect_failure(verify_app_attestation(
                       cbor_map({field("fmt", cbor_text("apple-appattest")),
                                 field("attStmt", cbor_map({field("x5c", cbor_array({cbor_bytes(device.intermediate)})),
                                                            field("receipt", cbor_bytes(Bytes{1}))})),
                                 field("authData", cbor_bytes(shortAuth))}),
                       request),
                   "attestation_malformed");
    // an empty and a too long x5c
    expect_failure(
        verify_app_attestation(cbor_map({field("fmt", cbor_text("apple-appattest")),
                                         field("attStmt", cbor_map({field("x5c", cbor_array({})),
                                                                    field("receipt", cbor_bytes(Bytes{1}))})),
                                         field("authData", cbor_bytes(device.auth_data({})))}),
                               request),
        "attestation_malformed");
    expect_failure(
        verify_app_attestation(
            cbor_map({field("fmt", cbor_text("apple-appattest")),
                      field("attStmt",
                            cbor_map({field("x5c", cbor_array(std::vector<Bytes>(9, cbor_bytes(device.intermediate)))),
                                      field("receipt", cbor_bytes(Bytes{1}))})),
                      field("authData", cbor_bytes(device.auth_data({})))}),
            request),
        "attestation_malformed");
}

TEST_CASE("app attest: the certificate chain must lead to the root, at the clock the server gives") {
    const Device device;
    const Bytes object = device.attestation();

    SUBCASE("another root") {
        AppAttestRequest request = device.request();
        request.root = Device(0x50).root;
        auto r = verify_app_attestation(object, request);
        expect_failure(r, "attestation_chain");
        CHECK(r.error().message.find("Apple App Attestation Root CA") != std::string::npos);
    }
    SUBCASE("a certificate that has expired") {
        AppAttestRequest request = device.request();
        request.now = crypto::unix_time_utc(2025, 6, 11, 0, 0, 0);
        expect_failure(verify_app_attestation(object, request), "attestation_chain");
    }
    SUBCASE("a certificate that is not valid yet") {
        AppAttestRequest request = device.request();
        request.now = crypto::unix_time_utc(2025, 5, 29, 0, 0, 0);
        expect_failure(verify_app_attestation(object, request), "attestation_chain");
    }
    SUBCASE("an intermediate that the root did not sign") {
        // the same names, another key: the object ships the stranger's intermediate, which `device`'s root never signed
        expect_failure(verify_app_attestation(Device(0x50).attestation(), device.request()), "attestation_chain");
    }
    SUBCASE(
        "a leaf that is a CA certificate is still judged by the chain, a critical extension nobody handles fails it") {
        // the leaf carries an unknown critical extension: the chain refuses it
        const EcPrivateKey& k = device.appKey;
        const Bytes authData = device.auth_data({});
        const Bytes nonce = sha256_of(join({authData, sha256_of(kChallenge)}));
        const Bytes leaf = make_certificate("Test Credential Certificate", k.publicPoint, "Test App Attestation CA 1",
                                            device.intermediateKey, 3, {2025, 5, 30}, {2025, 6, 10},
                                            {extension(kOidNonce, false, sequence({tlv(0xa1, tlv(0x04, nonce))})),
                                             extension("2a864886f76364087f", true, Bytes{0x05, 0x00})});
        const Bytes object2 = cbor_map(
            {field("fmt", cbor_text("apple-appattest")),
             field("attStmt", cbor_map({field("x5c", cbor_array({cbor_bytes(leaf), cbor_bytes(device.intermediate)})),
                                        field("receipt", cbor_bytes(Bytes{1}))})),
             field("authData", cbor_bytes(authData))});
        expect_failure(verify_app_attestation(object2, device.request()), "attestation_chain");
    }
}

TEST_CASE("app attest: the nonce is SHA-256(authData || SHA-256(challenge)) and the certificate must carry it") {
    const Device device;
    // another challenge: the device used one the server did not issue for it
    AppAttestRequest request = device.request();
    request.challenge = bytes_of("another challenge");
    expect_failure(verify_app_attestation(device.attestation(), request), "attestation_nonce");

    AttestParts wrongNonce;
    wrongNonce.nonce = Bytes(32, 0x42);
    expect_failure(verify_app_attestation(device.attestation(wrongNonce), device.request()), "attestation_nonce");

    AttestParts noExtension;
    noExtension.nonceExtension = false;
    expect_failure(verify_app_attestation(device.attestation(noExtension), device.request()), "attestation_nonce");

    // the extension is not SEQUENCE { [1] { OCTET STRING(32) } }
    AttestParts flat;
    flat.nonceExtensionValue = tlv(0x04, Bytes(32, 0x42));  // an OCTET STRING, not a SEQUENCE
    expect_failure(verify_app_attestation(device.attestation(flat), device.request()), "attestation_nonce");
    AttestParts noContext;
    noContext.nonceExtensionValue = sequence({tlv(0x04, Bytes(32, 0x42))});  // no [1]
    expect_failure(verify_app_attestation(device.attestation(noContext), device.request()), "attestation_nonce");
    AttestParts shortNonce;
    shortNonce.nonceExtensionValue = sequence({tlv(0xa1, tlv(0x04, Bytes(31, 0x42)))});
    expect_failure(verify_app_attestation(device.attestation(shortNonce), device.request()), "attestation_nonce");
    AttestParts twoElements;
    twoElements.nonceExtensionValue =
        sequence({tlv(0xa1, tlv(0x04, Bytes(32, 0x42))), tlv(0xa2, tlv(0x04, Bytes(32, 0x42)))});
    expect_failure(verify_app_attestation(device.attestation(twoElements), device.request()), "attestation_nonce");
}

TEST_CASE("app attest: the key id is the hash of the key the certificate holds, and the credential id is the key id") {
    const Device device;
    const Device other(0x60);
    // the object of `device` for the key id of another key
    AppAttestRequest request = device.request();
    request.keyId = other.key_id();
    expect_failure(verify_app_attestation(device.attestation(), request), "attestation_key_id");

    // the object names another credential than the key
    AttestParts credential;
    credential.credentialId = other.key_id_bytes();
    expect_failure(verify_app_attestation(device.attestation(credential), device.request()), "attestation_credential");
    AttestParts shorter;
    shorter.credentialId = Bytes(8, 1);
    expect_failure(verify_app_attestation(device.attestation(shorter), device.request()), "attestation_credential");
}

TEST_CASE("app attest: the app id, the counter and the environment of the object") {
    const Device device;
    AppAttestRequest request = device.request();
    request.appId = "ABCDE12345.com.example.other";
    expect_failure(verify_app_attestation(device.attestation(), request), "attestation_app_id");
    request.appId = "ZZZZZ12345.com.example.game";  // the right bundle id of another team
    expect_failure(verify_app_attestation(device.attestation(), request), "attestation_app_id");

    AttestParts used;
    used.counter = 1;
    expect_failure(verify_app_attestation(device.attestation(used), device.request()), "attestation_counter");
    used.counter = std::numeric_limits<std::uint32_t>::max();
    expect_failure(verify_app_attestation(device.attestation(used), device.request()), "attestation_counter");

    // a production object judged as development and the other way round
    AppAttestRequest asDevelopment = device.request();
    asDevelopment.environment = AppAttestEnvironment::Development;
    expect_failure(verify_app_attestation(device.attestation(), asDevelopment), "attestation_environment");
    AttestParts dev;
    dev.development = true;
    expect_failure(verify_app_attestation(device.attestation(dev), device.request()), "attestation_environment");
    AttestParts unknown;
    unknown.aaguid = Bytes(16, 0x07);
    expect_failure(verify_app_attestation(device.attestation(unknown), device.request(unknown)),
                   "attestation_environment");
}

TEST_CASE("app attest: an object that claims more than a real one is refused by the reader's caps, never followed") {
    const Device device;
    const AppAttestRequest request = device.request();
    // deeply nested arrays
    Bytes deep(200, 0x81);
    deep.push_back(0x00);
    expect_failure(verify_app_attestation(deep, request), "attestation_malformed");
    // a byte string that claims more than the input has
    expect_failure(verify_app_attestation(Bytes{0xa1, 0x63, 'f', 'm', 't', 0x5a, 0xff, 0xff, 0xff, 0xff}, request),
                   "attestation_malformed");
    // input above the cap (64 KB; a real object is about 5 KB)
    Bytes big = cbor_head(2, 70000);
    big.resize(big.size() + 70000, 0x61);
    expect_failure(verify_app_attestation(big, request), "attestation_malformed");
}

// ---- assertions -----------------------------------------------------------------------------------------------------------------------

TEST_CASE("app attest assertion: a good assertion returns the new counter, and the counter only grows") {
    const Device device;
    AppAssertionRequest request;
    request.publicKey = public_key_of(device);
    request.clientData = bytes_of("POST /v1/score {\"points\":10}");
    request.appId = kAppId;

    request.storedCounter = 0;
    auto first = verify_app_assertion(device.assertion(request.clientData, 1), request);
    require_ok(first);
    CHECK(*first == 1);

    request.storedCounter = *first;
    auto second =
        verify_app_assertion(device.assertion(request.clientData, 5), request);  // gaps are fine: only growth counts
    require_ok(second);
    CHECK(*second == 5);

    // the replay of the first one, and the one with the same counter
    expect_failure(verify_app_assertion(device.assertion(request.clientData, 1), request), "assertion_replay");
    request.storedCounter = 5;
    expect_failure(verify_app_assertion(device.assertion(request.clientData, 5), request), "assertion_replay");
    expect_failure(verify_app_assertion(device.assertion(request.clientData, 4), request), "assertion_replay");

    // the largest counter is accepted once, and nothing is greater after it
    request.storedCounter = std::numeric_limits<std::uint32_t>::max() - 1;
    auto last =
        verify_app_assertion(device.assertion(request.clientData, std::numeric_limits<std::uint32_t>::max()), request);
    require_ok(last);
    CHECK(*last == std::numeric_limits<std::uint32_t>::max());
    request.storedCounter = *last;
    expect_failure(
        verify_app_assertion(device.assertion(request.clientData, std::numeric_limits<std::uint32_t>::max()), request),
        "assertion_replay");
}

TEST_CASE("app attest assertion: the signature must be the stored key's over this client data, the app id this app's") {
    const Device device;
    const Device stranger(0x70);
    AppAssertionRequest request;
    request.publicKey = public_key_of(device);
    request.clientData = bytes_of("the request body");
    request.appId = kAppId;

    SUBCASE("other client data") {
        AppAssertionRequest changed = request;
        changed.clientData = bytes_of("the request body, changed");
        expect_failure(verify_app_assertion(device.assertion(request.clientData, 1), changed), "assertion_signature");
    }
    SUBCASE("another key signed it") {
        expect_failure(verify_app_assertion(device.assertion(request.clientData, 1, kAppId, &stranger.appKey), request),
                       "assertion_signature");
    }
    SUBCASE("the stored key is another key") {
        AppAssertionRequest changed = request;
        changed.publicKey.ecPoint = stranger.appKey.publicPoint;
        expect_failure(verify_app_assertion(device.assertion(request.clientData, 1), changed), "assertion_signature");
    }
    SUBCASE("the authenticator data was changed after the signature") {
        Bytes object = device.assertion(request.clientData, 1);
        auto decoded = cbor_decode(object);
        REQUIRE(decoded.ok());
        Bytes authData = cbor_bytes_field(*decoded, "authenticatorData");
        authData[36] ^= 0x01;  // counter 1 -> 0 (the signature covers it)
        const Bytes changed = cbor_map({field("signature", cbor_bytes(cbor_bytes_field(*decoded, "signature"))),
                                        field("authenticatorData", cbor_bytes(authData))});
        expect_failure(verify_app_assertion(changed, request), "assertion_signature");
    }
    SUBCASE("another app id") {
        // signed right, for another app
        expect_failure(
            verify_app_assertion(device.assertion(request.clientData, 1, "ABCDE12345.com.example.other"), request),
            "assertion_app_id");
    }
    SUBCASE("a signature that is not DER") {
        const Bytes authenticatorData = join({sha256_of(bytes_of(kAppId)), Bytes{0x00}, counter_bytes(1)});
        expect_failure(verify_app_assertion(cbor_map({field("signature", cbor_bytes(Bytes(64, 0x01))),
                                                      field("authenticatorData", cbor_bytes(authenticatorData))}),
                                            request),
                       "assertion_signature");
    }
}

TEST_CASE(
    "app attest assertion: objects that are not assertions are assertion_malformed, a request that is wrong is named") {
    const Device device;
    AppAssertionRequest request;
    request.publicKey = public_key_of(device);
    request.clientData = bytes_of("x");
    request.appId = kAppId;

    expect_failure(verify_app_assertion(Bytes{}, request), "assertion_malformed");
    expect_failure(verify_app_assertion(Bytes{0x01}, request), "assertion_malformed");  // an integer, not a map
    expect_failure(verify_app_assertion(cbor_map({}), request), "assertion_malformed");
    expect_failure(verify_app_assertion(device.assertion(request.clientData, 1, kAppId, nullptr, true), request),
                   "assertion_malformed");
    expect_failure(verify_app_assertion(cbor_map({field("signature", cbor_bytes(Bytes(70, 1)))}), request),
                   "assertion_malformed");
    // authenticatorData is 36 bytes, one short
    expect_failure(verify_app_assertion(cbor_map({field("signature", cbor_bytes(Bytes(70, 1))),
                                                  field("authenticatorData", cbor_bytes(Bytes(36, 1)))}),
                                        request),
                   "assertion_malformed");
    Bytes trailing = device.assertion(request.clientData, 1);
    trailing.push_back(0x00);
    expect_failure(verify_app_assertion(trailing, request), "assertion_malformed");

    AppAssertionRequest badApp = request;
    badApp.appId = "com.example.game";
    expect_failure(verify_app_assertion(device.assertion(request.clientData, 1), badApp), "invalid_app_id");
    AppAssertionRequest rsa = request;
    rsa.publicKey.kind = crypto::KeyKind::Rsa;
    expect_failure(verify_app_assertion(device.assertion(request.clientData, 1), rsa), "invalid_key");
}

// ---- AppTransaction ----------------------------------------------------------------------------------------------------------------

namespace {

const std::int64_t kNowMs = kNow * 1000;
constexpr const char* kBundle = "com.example.game";

// A test PKI shaped like the App Store's: a root, an intermediate with Apple's developer-relations marker, a leaf with the
// receipt-signing marker (both critical, as Apple's are).
struct StorePki {
    EcPrivateKey rootKey, intermediateKey, leafKey;
    Bytes root, intermediate, leaf;
    explicit StorePki(std::uint8_t seed = 0x10, const char* leafMarker = kOidLeafMarker, Day leafTo = {2035, 1, 1})
        : rootKey(key_of_label(seed)), intermediateKey(key_of_label(std::uint8_t(seed + 1))),
          leafKey(key_of_label(std::uint8_t(seed + 2))) {
        root = make_certificate("Test Apple Root", rootKey.publicPoint, "Test Apple Root", rootKey, 1, {2000, 1, 1},
                                {2049, 1, 1}, ca_extensions());
        intermediate = make_certificate("Test WWDR", intermediateKey.publicPoint, "Test Apple Root", rootKey, 2,
                                        {2010, 1, 1}, {2045, 1, 1}, ca_extensions(kOidIntermediateMarker));
        std::vector<Bytes> leafExtensions;
        if (leafMarker)
            leafExtensions.push_back(extension(leafMarker, true, Bytes{0x05, 0x00}));
        else
            leafExtensions.push_back(extension("551d13", false, sequence({})));
        leaf = make_certificate("Test Receipt Signer", leafKey.publicPoint, "Test WWDR", intermediateKey, 3,
                                {2024, 1, 1}, leafTo, leafExtensions);
    }
    std::string jws(const Json& payload, bool withRoot = false) const {
        Json x5c = Json::array();
        x5c.push_back(base64_standard(leaf));
        x5c.push_back(base64_standard(intermediate));
        if (withRoot) x5c.push_back(base64_standard(root));
        const std::string header = Json::object({{"alg", "ES256"}, {"x5c", x5c}}).dump();
        const std::string body = payload.dump();
        const std::string signingInput =
            crypto::base64url_encode(bytes_of(header)) + "." + crypto::base64url_encode(bytes_of(body));
        auto signature = ecdsa_sign_p256_sha256(leafKey, bytes_of(signingInput));
        REQUIRE(signature.ok());
        return signingInput + "." + crypto::base64url_encode(*signature);
    }
};

Json app_transaction(const std::string& environment = "Production", std::int64_t createdMs = kNowMs - 1000) {
    return Json::object({{"bundleId", kBundle},
                         {"appAppleId", 1234567890},
                         {"receiptType", environment},
                         {"applicationVersion", "1.4"},
                         {"originalApplicationVersion", "1.0"},
                         {"originalPurchaseDate", createdMs - 86400000LL * 400},
                         {"receiptCreationDate", createdMs}});
}

}  // namespace

TEST_CASE(
    "app transaction: a signed AppTransaction of the store's chain is read, with the fields the validator needs") {
    const StorePki pki;
    auto info = verify_app_transaction(pki.jws(app_transaction()), kNowMs, pki.root);
    require_ok(info);
    CHECK(info->bundleId == kBundle);
    CHECK(info->appAppleId == std::optional<std::int64_t>(1234567890));
    CHECK(info->appleEnvironment == "Production");
    CHECK(info->environment == "production");
    CHECK(info->originalApplicationVersion == "1.0");
    CHECK(info->originalPurchaseDateMs == std::optional<std::int64_t>(kNowMs - 1000 - 86400000LL * 400));
    CHECK_FALSE(info->preorderDateMs.has_value());
    CHECK(info->receiptCreationDateMs == kNowMs - 1000);

    SUBCASE("with the root in x5c, and a preorder date") {
        Json payload = app_transaction();
        payload["preorderDate"] = kNowMs - 86400000LL * 500;
        auto withRoot = verify_app_transaction(pki.jws(payload, true), kNowMs, pki.root);
        require_ok(withRoot);
        CHECK(withRoot->preorderDateMs == std::optional<std::int64_t>(kNowMs - 86400000LL * 500));
    }
    SUBCASE("the sandbox says no app id, and the older `environment` key is read too") {
        Json payload = app_transaction("Sandbox");
        payload.erase("appAppleId");
        auto sandbox = verify_app_transaction(pki.jws(payload), kNowMs, pki.root);
        require_ok(sandbox);
        CHECK_FALSE(sandbox->appAppleId.has_value());
        CHECK(sandbox->environment == "sandbox");
        Json older = app_transaction();
        older.erase("receiptType");
        older["environment"] = "Xcode";
        auto old = verify_app_transaction(pki.jws(older), kNowMs, pki.root);
        require_ok(old);
        CHECK(old->environment == "test");
    }
    SUBCASE("the root comes from the seam when the argument is empty") {
        ScopedSeams guard;
        apple_seams().pinnedRoot = pki.root;
        require_ok(verify_app_transaction(pki.jws(app_transaction()), kNowMs));
    }
}

TEST_CASE(
    "app transaction: the chain is Apple's, judged when Apple signed it, and the two Apple markers are required") {
    const StorePki pki;
    const std::string token = pki.jws(app_transaction());

    // without a root of the test, the pinned Apple Root CA - G3 did not sign this chain
    expect_failure(verify_app_transaction(token, kNowMs), "untrusted_certificate_chain");
    // another PKI's root
    expect_failure(verify_app_transaction(token, kNowMs, StorePki(0x40).root), "untrusted_certificate_chain");
    // a leaf with another marker than the receipt-signing one is refused whatever it signs
    const StorePki noMarker(0x10, nullptr);
    expect_failure(verify_app_transaction(noMarker.jws(app_transaction()), kNowMs, noMarker.root),
                   "not_an_app_store_certificate");
    // a leaf with a critical extension of another kind (1.2.840.113635.100.6.12.1) fails the chain: nobody reads that one
    const StorePki otherMarker(0x10, "2a864886f76364060c01");
    expect_failure(verify_app_transaction(otherMarker.jws(app_transaction()), kNowMs, otherMarker.root),
                   "untrusted_certificate_chain");

    // a leaf that expired since is still good for what it signed while it was valid (receiptCreationDate)
    const StorePki shortLived(0x10, kOidLeafMarker, {2025, 3, 1});
    require_ok(verify_app_transaction(
        shortLived.jws(app_transaction("Production", crypto::unix_time_utc(2025, 2, 1, 0, 0, 0) * 1000)), kNowMs,
        shortLived.root));
    // ... but not when it was signed after the leaf expired
    expect_failure(
        verify_app_transaction(shortLived.jws(app_transaction("Production", kNowMs - 1000)), kNowMs, shortLived.root),
        "untrusted_certificate_chain");
}

TEST_CASE("app transaction: tokens that are not the store's, or were changed, or are not an AppTransaction") {
    const StorePki pki;
    auto refused = [&](const std::string& token, const std::string& code) {
        auto r = verify_app_transaction(token, kNowMs, pki.root);
        REQUIRE_MESSAGE(!r.ok(), "expected " << code);
        expect_error(r.error(), code);
        return r.error();
    };
    refused("", "invalid_receipt");
    refused("not a token", "invalid_receipt");
    refused("a.b.c", "invalid_receipt");
    auto error = refused("a.b", "invalid_receipt");
    CHECK(error.message.find("signed AppTransaction") !=
          std::string::npos);  // it says what was expected, not "transaction"

    // the payload was changed after the signature
    std::string token = pki.jws(app_transaction());
    const std::size_t firstDot = token.find('.'), secondDot = token.find('.', firstDot + 1);
    Json changed = app_transaction();
    changed["bundleId"] = "com.example.other";
    const std::string tampered =
        token.substr(0, firstDot + 1) + crypto::base64url_encode(bytes_of(changed.dump())) + token.substr(secondDot);
    refused(tampered, "invalid_signature");

    // not signed with ES256 / no chain
    const std::string header = Json::object({{"alg", "ES256"}}).dump();
    const std::string input =
        crypto::base64url_encode(bytes_of(header)) + "." + crypto::base64url_encode(bytes_of(app_transaction().dump()));
    refused(input + "." + crypto::base64url_encode(Bytes(64, 1)), "invalid_receipt");

    // payload fields
    Json noBundle = app_transaction();
    noBundle.erase("bundleId");
    refused(pki.jws(noBundle), "invalid_receipt");
    Json noEnvironment = app_transaction();
    noEnvironment.erase("receiptType");
    refused(pki.jws(noEnvironment), "invalid_receipt");
    refused(pki.jws(app_transaction("Staging")), "environment_not_allowed");
    Json badId = app_transaction();
    badId["appAppleId"] = "123";
    refused(pki.jws(badId), "invalid_receipt");
    Json hugeDate = app_transaction();
    hugeDate["originalPurchaseDate"] = std::numeric_limits<std::uint64_t>::max();
    refused(pki.jws(hugeDate), "invalid_receipt");
    Json badVersion = app_transaction();
    badVersion["originalApplicationVersion"] = 1;
    refused(pki.jws(badVersion), "invalid_receipt");
    // signed in the future
    refused(pki.jws(app_transaction("Production", kNowMs + 3600 * 1000)), "receipt_from_future");
}

TEST_CASE("app transaction: it is this app's when the bundle id matches and the environment is accepted") {
    const StorePki pki;
    auto info = [&](const std::string& environment) {
        auto r = verify_app_transaction(pki.jws(app_transaction(environment)), kNowMs, pki.root);
        REQUIRE(r.ok());
        return *r;
    };

    CHECK_FALSE(app_transaction_ownership(info("Production"), kBundle, false).has_value());
    CHECK_FALSE(app_transaction_ownership(info("Production"), kBundle, true).has_value());

    auto mismatch = app_transaction_ownership(info("Production"), "com.example.other", true);
    REQUIRE(mismatch.has_value());
    expect_error(*mismatch, "bundle_mismatch");
    CHECK(mismatch->message.find("com.example.game") != std::string::npos);

    // sandbox only when the config allows it, the rule the purchase checker uses
    for (const char* environment : {"Sandbox", "Xcode", "LocalTesting"}) {
        auto refused = app_transaction_ownership(info(environment), kBundle, false);
        REQUIRE_MESSAGE(refused.has_value(), environment);
        expect_error(*refused, "environment_not_allowed");
        CHECK(refused->hint.find("allowSandbox") != std::string::npos);
        CHECK_FALSE(app_transaction_ownership(info(environment), kBundle, true).has_value());
    }
    // the bundle id is judged first
    auto both = app_transaction_ownership(info("Sandbox"), "com.example.other", false);
    REQUIRE(both.has_value());
    CHECK(both->code == "bundle_mismatch");
}
