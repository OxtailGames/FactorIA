// Apple App Attest: the attestation object and the assertions (validator_app_attest.h). Apple's procedure, step by step, over
// fa/core/cbor.h (the objects), fa/core/pubkey.h (the certificates and ECDSA) and SHA-256. Nothing here talks to Apple.
//
// Layout of the authenticator data of an attestation (WebAuthn, 6.1 and 6.5.1): rpIdHash (32), flags (1), counter (4, big endian),
// aaguid (16), credentialIdLength (2, big endian), credentialId, then the credential's public key as a COSE_Key. The COSE key is not
// read: the key the server keeps is the one in the leaf certificate, and the key id is the hash of exactly that key.
#include <algorithm>
#include <cctype>
#include <cstring>
#include <optional>
#include <string>
#include <vector>
#include <string_view>
#include <utility>

#include "fa/core/cbor.h"
#include "fa/core/crypto.h"
#include "validator_app_attest.h"

namespace fa {

namespace {

// Apple App Attestation Root CA, DER in hex (a P-384 root, valid 2020-03-18 to 2045-03-15, subject = issuer). SHA-256 of the DER:
// 1cb9823ba28ba6ad2d33a006941de2ae4f513ef1d4e831b9f7e0fa7b6242c932. Apple's page
// https://www.apple.com/certificateauthority/private/ links the PEM but publishes no fingerprint for it, so the fingerprint above is
// the one computed from the file downloaded from https://www.apple.com/certificateauthority/Apple_App_Attestation_Root_CA.pem
// (a test compares it and checks the name, the validity and that the root is a CA).
const char* const kAppAttestRootHex =
    "30820221308201a7a00302010202100bf3be0ef1cdd2e0fb8c6e721f621798300a06082a8648ce3d0403033052312630"
    "2406035504030c1d4170706c6520417070204174746573746174696f6e20526f6f7420434131133011060355040a0c0a"
    "4170706c6520496e632e3113301106035504080c0a43616c69666f726e6961301e170d3230303331383138333235335a"
    "170d3435303331353030303030305a30523126302406035504030c1d4170706c6520417070204174746573746174696f"
    "6e20526f6f7420434131133011060355040a0c0a4170706c6520496e632e3113301106035504080c0a43616c69666f72"
    "6e69613076301006072a8648ce3d020106052b81040022036200044531e198b5b4ec04da1502045704ed4f877272d761"
    "35b26116cfc88b615d0a000719ba69858dfe77caa3b839e020ddd656141404702831e43f70b88fd6c394b608ea2bd6ae"
    "61e9f598c12f46af52937266e57f14eb61fec530f7144f53812e35a3423040300f0603551d130101ff040530030101ff"
    "301d0603551d0e04160414ac91105333bdbe6841ffa70ca9e5faeae5e58aa1300e0603551d0f0101ff04040302010630"
    "0a06082a8648ce3d040303036800306502304201469c1cafb2255ba532b04a06b490fd1ef047834b8fac4264ef6fbbe7"
    "e773b9f8545781e2e1a49d3acac0b93eb3b2023100a79538c43804825945ec49f755c13789ec5966d29e627a6ab628d5"
    "a3216b696548c9dfdd81a9e6addb82d5b993046c03";

// The extension of the leaf certificate that holds the nonce: SEQUENCE { [1] { OCTET STRING (32 bytes) } }.
constexpr const char* kOidNonce = "1.2.840.113635.100.8.2";

// What a real object needs is a few KB, 5 levels and about 15 items; these are caps far above that and the same on every machine.
constexpr std::uint64_t kMaxObjectBytes = 64 * 1024;
constexpr std::size_t kMaxChainCerts = 8;

constexpr std::size_t kAuthDataFixed = 37;           // rpIdHash (32) + flags (1) + counter (4)
constexpr std::size_t kAttestedFixed = 37 + 16 + 2;  // ... + aaguid (16) + credentialIdLength (2)

AppleProofError fail(std::string code, std::string message, std::string hint) {
    return AppleProofError{std::move(code), std::move(message), std::move(hint)};
}

crypto::Bytes unhex_text(const char* text) {
    crypto::Bytes out;
    const std::size_t n = std::strlen(text);
    auto nib = [](char c) { return c <= '9' ? c - '0' : c - 'a' + 10; };
    for (std::size_t i = 0; i + 1 < n; i += 2) out.push_back(std::uint8_t(nib(text[i]) * 16 + nib(text[i + 1])));
    return out;
}

CborLimits object_limits() {
    CborLimits limits;
    limits.maxInputBytes = kMaxObjectBytes;
    limits.maxDepth = 8;
    limits.maxItems = 256;
    limits.maxStringBytes = 16 * 1024;
    return limits;
}

crypto::Bytes sha256_bytes(crypto::ByteView data) {
    const crypto::Digest d = crypto::sha256(data);
    return crypto::Bytes(d.begin(), d.end());
}

crypto::Bytes concat(crypto::ByteView a, crypto::ByteView b) {
    crypto::Bytes out(a.begin(), a.end());
    out.insert(out.end(), b.begin(), b.end());
    return out;
}

constexpr std::size_t kMinChallengeBytes = 16;

// "ABCDE12345.com.example.game": a 10-character team id, a dot and a bundle id.
std::optional<AppleProofError> check_app_id(const std::string& appId) {
    const std::size_t dot = appId.find('.');
    bool good = dot == 10 && appId.size() > 11 && appId.size() <= 200;
    for (std::size_t i = 0; good && i < appId.size(); ++i) {
        const unsigned char c = static_cast<unsigned char>(appId[i]);
        good = i < 10 ? (std::isupper(c) || std::isdigit(c)) : (std::isalnum(c) || c == '.' || c == '-' || c == '_');
    }
    if (good) return std::nullopt;
    return fail("invalid_app_id", "The app id \"" + appId + "\" is not \"<teamId>.<bundleId>\".",
                "Write the 10-character Team ID, a dot and the bundle id, for example \"ABCDE12345.com.example.game\" "
                "(Team ID: "
                "developer.apple.com, Membership details).");
}

crypto::Bytes aaguid_of(AppAttestEnvironment environment) {
    const std::string_view text = environment == AppAttestEnvironment::Development ? "appattestdevelop" : "appattest";
    crypto::Bytes out(16, 0);
    std::copy(text.begin(), text.end(), out.begin());
    return out;
}

std::uint32_t read_be32(const std::uint8_t* p) {
    return (std::uint32_t(p[0]) << 24) | (std::uint32_t(p[1]) << 16) | (std::uint32_t(p[2]) << 8) | std::uint32_t(p[3]);
}

std::string type_of(const CborValue* v) { return v ? v->type_name() : "missing"; }

// The bytes of `map[key]`, or the error that names the key and what was found.
AppleProof<crypto::Bytes> bytes_field(const CborValue& map, const char* key, const char* where, const char* code) {
    const CborValue* v = map.find_text(key);
    if (!v || v->type() != CborType::Bytes)
        return fail(code,
                    std::string("The ") + where + " has no byte string \"" + key + "\" (found: " + type_of(v) + ").",
                    "Send the object exactly as the device made it (the CBOR bytes `attestKey` or `generateAssertion` "
                    "returned).");
    auto bytes = v->as_bytes();
    return crypto::Bytes(bytes->begin(), bytes->end());
}

// The nonce the leaf certificate carries: SEQUENCE { [1] { OCTET STRING } }.
AppleProof<crypto::Bytes> read_nonce_extension(const crypto::Certificate& leaf) {
    const crypto::CertificateExtension* ext = leaf.find_extension(kOidNonce);
    if (!ext)
        return fail(
            "attestation_nonce", std::string("The attestation certificate has no nonce extension (") + kOidNonce + ").",
            "A real attestation's leaf certificate carries Apple's nonce; this one was not made by `attestKey`.");
    auto outer = crypto::der_read_one(ext->value);
    if (!outer || outer->tag != crypto::kDerSequence)
        return fail("attestation_nonce", "The nonce extension is not a SEQUENCE.",
                    "The certificate is damaged or not Apple's.");
    auto children = crypto::der_children(*outer);
    if (!children || children->size() != 1 || (*children)[0].tag != 0xA1)
        return fail("attestation_nonce", "The nonce extension does not hold one [1] element.",
                    "The certificate is damaged or not Apple's.");
    auto inner = crypto::der_children((*children)[0]);
    if (!inner || inner->size() != 1 || (*inner)[0].tag != crypto::kDerOctetString || (*inner)[0].content.size() != 32)
        return fail("attestation_nonce", "The nonce extension does not hold one 32-byte OCTET STRING.",
                    "The certificate is damaged or not Apple's.");
    return crypto::Bytes((*inner)[0].content.begin(), (*inner)[0].content.end());
}

}  // namespace

const crypto::Bytes& apple_app_attest_root_der() {
    static const crypto::Bytes der = unhex_text(kAppAttestRootHex);
    return der;
}

std::optional<AppleProofError> check_app_attest_app_id(const std::string& appId) { return check_app_id(appId); }

AppleProof<AttestedKey> verify_app_attestation(std::span<const std::uint8_t> attestationObject,
                                               const AppAttestRequest& request) {
    // the request itself, before the object is read
    auto keyId = crypto::base64_decode_strict(request.keyId);
    if (!keyId || keyId->size() != crypto::kDigestSize)
        return fail(
            "invalid_key_id",
            "The key id \"" + request.keyId + "\" is not the base64 of a 32-byte SHA-256 " +
                (keyId ? "(it decodes to " + std::to_string(keyId->size()) + " bytes)."
                       : "(" + keyId.error().message + ")."),
            "Send the string `DCAppAttestService.generateKey` returned (standard base64, 44 characters), unchanged.");
    if (auto bad = check_app_id(request.appId)) return *bad;
    if (request.challenge.size() < kMinChallengeBytes)
        return fail("invalid_challenge",
                    "The challenge the attestation was made for is " + std::to_string(request.challenge.size()) +
                        " bytes; at least " + std::to_string(kMinChallengeBytes) + " are needed.",
                    "A challenge is a fresh random value from the server (16 bytes at least; 16 to 500 characters of "
                    "URL-safe Base64 "
                    "when the game sends it as text): a short one can be guessed, and an attestation made for it "
                    "proves nothing.");

    auto object = cbor_decode(attestationObject, object_limits());
    if (!object)
        return fail("attestation_malformed", "The attestation object is not CBOR: " + object.error().message,
                    "Send the bytes `attestKey` returned, unchanged and not encoded twice.");
    if (object->type() != CborType::Map)
        return fail("attestation_malformed",
                    std::string("The attestation object is a ") + object->type_name() + ", not a map.",
                    "Send the bytes `attestKey` returned, unchanged.");
    const CborValue* fmt = object->find_text("fmt");
    if (!fmt || fmt->type() != CborType::Text || *fmt->as_text() != "apple-appattest")
        return fail(
            "attestation_format",
            "The attestation format is " +
                (fmt && fmt->type() == CborType::Text ? "\"" + std::string(*fmt->as_text()) + "\"" : type_of(fmt)) +
                ", not \"apple-appattest\".",
            "App Attest objects say fmt \"apple-appattest\"; a WebAuthn or Android attestation is not accepted here.");
    const CborValue* stmt = object->find_text("attStmt");
    if (!stmt || stmt->type() != CborType::Map)
        return fail("attestation_malformed",
                    "The attestation object has no \"attStmt\" map (found: " + type_of(stmt) + ").",
                    "Send the bytes `attestKey` returned, unchanged.");
    const CborValue* x5c = stmt->find_text("x5c");
    if (!x5c || !x5c->array() || x5c->array()->empty() || x5c->array()->size() > kMaxChainCerts)
        return fail("attestation_malformed",
                    "The attestation has no \"x5c\" array of 1 to " + std::to_string(kMaxChainCerts) +
                        " certificates (found: " + type_of(x5c) +
                        (x5c && x5c->array() ? ", " + std::to_string(x5c->array()->size()) + " items" : std::string()) +
                        ").",
                    "A real attestation carries the key's certificate and Apple's intermediate.");
    std::vector<crypto::Bytes> chainDer;
    for (const CborValue& item : *x5c->array()) {
        if (item.type() != CborType::Bytes)
            return fail("attestation_malformed",
                        std::string("An item of \"x5c\" is a ") + item.type_name() + ", not a byte string.",
                        "Each x5c item is one DER certificate.");
        auto bytes = item.as_bytes();
        chainDer.emplace_back(bytes->begin(), bytes->end());
    }
    auto receipt = bytes_field(*stmt, "receipt", "attestation statement", "attestation_malformed");
    if (!receipt) return receipt.error();
    auto authData = bytes_field(*object, "authData", "attestation object", "attestation_malformed");
    if (!authData) return authData.error();
    if (authData->size() < kAttestedFixed)
        return fail("attestation_malformed",
                    "The authenticator data is " + std::to_string(authData->size()) + " bytes, shorter than the " +
                        std::to_string(kAttestedFixed) +
                        " an attestation needs (rpIdHash, flags, counter, aaguid, credential id length).",
                    "Send the bytes `attestKey` returned, unchanged.");

    // 1. the chain: the key's certificate, Apple's intermediate, the pinned root
    const crypto::Bytes& root = !request.root.empty()                  ? request.root
                                : !apple_seams().appAttestRoot.empty() ? apple_seams().appAttestRoot
                                                                       : apple_app_attest_root_der();
    // the nonce extension is not critical in Apple's certificates; naming it says that this code reads it (below)
    const std::vector<std::vector<std::string>> handledCritical = {{std::string(kOidNonce)}, {}};
    auto chain = crypto::verify_chain(chainDer, root, request.now, handledCritical);
    if (!chain)
        return fail("attestation_chain",
                    "The attestation's certificates do not lead to the Apple App Attestation Root CA: " +
                        chain.error().message,
                    "A real attestation is verified within a few days of `attestKey` (its certificate is short-lived) "
                    "against a server clock "
                    "that is right (it is " +
                        std::to_string(request.now) + " in Unix seconds); this one was not made by Apple.");
    const crypto::Certificate& leaf = (*chain)[0];
    if (leaf.key.kind != crypto::KeyKind::EcP256)
        return fail("attestation_chain", "The attestation certificate's key is not a P-256 key.",
                    "App Attest keys are P-256; this certificate is not an App Attest one.");

    // 2-3. the nonce: SHA-256(authData || SHA-256(challenge))
    const crypto::Bytes expectedNonce = sha256_bytes(concat(*authData, sha256_bytes(request.challenge)));
    auto nonce = read_nonce_extension(leaf);
    if (!nonce) return nonce.error();
    if (!crypto::constant_time_equal(*nonce, expectedNonce))
        return fail("attestation_nonce",
                    "The nonce in the attestation certificate is not the one built from this challenge.",
                    "The challenge the device used is not the one the server issued for it (an old or another device's "
                    "challenge, or "
                    "a challenge used twice): issue a fresh one, send it, and verify the attestation made with it.");

    // 4. the key id is the hash of the key
    if (!crypto::constant_time_equal(sha256_bytes(leaf.key.ecPoint), *keyId))
        return fail("attestation_key_id", "SHA-256 of the attestation certificate's public key is not the key id.",
                    "The attestation belongs to another key than the one named; send the key id `generateKey` returned "
                    "for it.");

    // 5. the app
    if (!crypto::constant_time_equal(crypto::ByteView(authData->data(), 32),
                                     sha256_bytes(crypto::as_bytes(request.appId))))
        return fail(
            "attestation_app_id", "The attestation is for another app than \"" + request.appId + "\".",
            "The attestation's relying party hash is not SHA-256 of the app id: check the Team ID and the bundle id.");

    // 6. the counter of a new key is 0
    const std::uint32_t counter = read_be32(authData->data() + 33);
    if (counter != 0)
        return fail("attestation_counter", "The attestation's counter is " + std::to_string(counter) + ", not 0.",
                    "An attestation is made once per key, before any assertion; this key has been used.");

    // 7. the environment
    const crypto::Bytes aaguid = aaguid_of(request.environment);
    if (!std::equal(aaguid.begin(), aaguid.end(), authData->begin() + 37))
        return fail("attestation_environment",
                    std::string("The attestation is not from the ") +
                        (request.environment == AppAttestEnvironment::Development ? "development" : "production") +
                        " environment.",
                    "The app's entitlement com.apple.developer.devicecheck.appattest-environment (development or "
                    "production) must match "
                    "what the server expects: a TestFlight or App Store build is production, a build run from Xcode is "
                    "development.");

    // 8. the credential id is the key id
    const std::size_t credentialLength = (std::size_t(authData->at(53)) << 8) | authData->at(54);
    if (authData->size() < kAttestedFixed + credentialLength ||
        !crypto::constant_time_equal(crypto::ByteView(authData->data() + kAttestedFixed, credentialLength), *keyId))
        return fail("attestation_credential", "The credential id in the authenticator data is not the key id.",
                    "The attestation belongs to another key than the one named; send the key id `generateKey` returned "
                    "for it.");

    AttestedKey out;
    out.publicKey = leaf.key;
    out.keyId = std::move(*keyId);
    out.receipt = std::move(*receipt);
    out.counter = counter;
    out.certNotAfter = leaf.notAfter;
    return out;
}

AppleProof<std::uint32_t> verify_app_assertion(std::span<const std::uint8_t> assertionObject,
                                               const AppAssertionRequest& request) {
    if (request.publicKey.kind != crypto::KeyKind::EcP256)
        return fail("invalid_key", "The stored key is not a P-256 key.",
                    "Store AttestedKey::publicKey exactly as verify_app_attestation returned it.");
    if (auto bad = check_app_id(request.appId)) return *bad;

    auto object = cbor_decode(assertionObject, object_limits());
    if (!object)
        return fail("assertion_malformed", "The assertion is not CBOR: " + object.error().message,
                    "Send the bytes `generateAssertion` returned, unchanged and not encoded twice.");
    if (object->type() != CborType::Map)
        return fail("assertion_malformed", std::string("The assertion is a ") + object->type_name() + ", not a map.",
                    "Send the bytes `generateAssertion` returned, unchanged.");
    auto signature = bytes_field(*object, "signature", "assertion", "assertion_malformed");
    if (!signature) return signature.error();
    auto authData = bytes_field(*object, "authenticatorData", "assertion", "assertion_malformed");
    if (!authData) return authData.error();
    if (authData->size() < kAuthDataFixed)
        return fail("assertion_malformed",
                    "The authenticator data is " + std::to_string(authData->size()) +
                        " bytes, shorter than the 37 an assertion has "
                        "(rpIdHash, flags, counter).",
                    "Send the bytes `generateAssertion` returned, unchanged.");

    // 1-3. the signature is over the nonce, which is SHA-256(authenticatorData || SHA-256(clientData)); ECDSA hashes it once more
    const crypto::Bytes nonce = sha256_bytes(concat(*authData, sha256_bytes(request.clientData)));
    if (auto ok = crypto::ecdsa_verify(request.publicKey, crypto::HashAlg::Sha256, nonce, *signature,
                                       crypto::EcdsaFormat::Der);
        !ok)
        return fail("assertion_signature", "The assertion's signature does not verify: " + ok.error().message,
                    "The assertion was made by another key, for other client data than the server holds, or was "
                    "changed on the way: "
                    "hash exactly the bytes the device hashed.");

    // 4. the app
    if (!crypto::constant_time_equal(crypto::ByteView(authData->data(), 32),
                                     sha256_bytes(crypto::as_bytes(request.appId))))
        return fail(
            "assertion_app_id", "The assertion is for another app than \"" + request.appId + "\".",
            "The assertion's relying party hash is not SHA-256 of the app id: check the Team ID and the bundle id.");

    // 5. the counter only grows
    const std::uint32_t counter = read_be32(authData->data() + 33);
    if (counter <= request.storedCounter)
        return fail("assertion_replay",
                    "The assertion's counter is " + std::to_string(counter) + ", not greater than the stored " +
                        std::to_string(request.storedCounter) + ".",
                    "A counter that does not grow is a replayed assertion (or one delivered out of order): refuse the "
                    "request. Store the "
                    "new counter only after a verified assertion.");
    return counter;
}

}  // namespace fa
