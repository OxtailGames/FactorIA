#include "fa/tooling/ecdsa_sign.h"

#include <algorithm>

#include "fa/core/detail/p256.h"
#include "fa/core/json.h"

namespace fa {

using crypto::Bytes;
using crypto::ByteView;
using namespace crypto::detail;

namespace {

constexpr std::size_t kBytes = 32;  // the size of a coordinate, of the order and of a scalar

constexpr const char* kOidEcPublicKey = "1.2.840.10045.2.1";
constexpr const char* kOidPrime256v1 = "1.2.840.10045.3.1.7";

Error key_error(std::string message, std::string hint) { return Error{std::move(message), std::move(hint)}; }

void wipe_bytes(Bytes& b) {
    if (!b.empty()) crypto::secure_zero(b.data(), b.size());
    b.clear();
}

// Reads the ECPrivateKey (SEC1) SEQUENCE `seq`.
Result<EcPrivateKey> from_sec1(const crypto::DerElement& seq) {
    auto kids = crypto::der_children(seq);
    if (!kids) return key_error("the EC private key is not valid DER: " + kids.error().message, kids.error().hint);
    if (kids->size() < 2 || (*kids)[0].tag != crypto::kDerInteger || (*kids)[1].tag != crypto::kDerOctetString)
        return key_error(
            "the EC private key is not a SEC1 ECPrivateKey (SEQUENCE { INTEGER 1, OCTET STRING key, ... })",
            "Use a PKCS#8 or SEC1 P-256 key, for example Apple's AuthKey_<id>.p8.");
    auto version = crypto::der_unsigned_integer((*kids)[0]);
    if (!version || *version != Bytes{1})
        return key_error("the EC private key has an unknown version", "Only SEC1 version 1 keys are supported.");
    const ByteView scalar = (*kids)[1].content;
    if (scalar.empty() || scalar.size() > kBytes)
        return key_error("the EC private key's scalar has " + std::to_string(scalar.size()) + " bytes",
                         "A P-256 key has a 32-byte scalar: this is not a P-256 key.");
    Bytes padded(kBytes, 0);
    std::copy(scalar.begin(), scalar.end(), padded.end() - std::ptrdiff_t(scalar.size()));
    struct Wipe {
        Bytes& b;
        ~Wipe() { wipe_bytes(b); }
    } wipe{padded};
    ByteView embedded;
    for (std::size_t i = 2; i < kids->size(); ++i) {
        const crypto::DerElement& e = (*kids)[i];
        if (e.tag == 0xA0) {  // parameters: the curve
            auto inner = crypto::der_read_one(e.content);
            if (!inner)
                return key_error("the EC private key's curve is not valid: " + inner.error().message,
                                 inner.error().hint);
            auto oid = crypto::der_oid_text(*inner);
            if (!oid)
                return key_error("the EC private key's curve is not valid: " + oid.error().message, oid.error().hint);
            if (*oid != kOidPrime256v1)
                return key_error("the EC private key is on the curve " + *oid + ", not prime256v1 (" + kOidPrime256v1 +
                                     ")",
                                 "Only P-256 keys are supported (Apple's App Store Connect keys are).");
        } else if (e.tag == 0xA1) {  // the public key: BIT STRING
            auto inner = crypto::der_read_one(e.content);
            if (!inner || inner->tag != crypto::kDerBitString || inner->content.size() < 2 || inner->content[0] != 0)
                return key_error("the EC private key's embedded public key is not valid", "The data is damaged.");
            embedded = inner->content.subspan(1);
        }
    }
    auto key = ec_private_key_from_scalar(padded);
    if (!key) return key;
    if (!embedded.empty() && (embedded.size() != key->publicPoint.size() ||
                              !std::equal(embedded.begin(), embedded.end(), key->publicPoint.begin())))
        return key_error("the EC private key's embedded public key does not belong to its scalar",
                         "The key is damaged.");
    return key;
}

}  // namespace

EcPrivateKey::EcPrivateKey(EcPrivateKey&& other) noexcept
    : d(std::move(other.d)), publicPoint(std::move(other.publicPoint)) {
    other.d.clear();
    other.publicPoint.clear();
}

EcPrivateKey& EcPrivateKey::operator=(EcPrivateKey&& other) noexcept {
    if (this != &other) {
        wipe_bytes(d);
        d = std::move(other.d);
        publicPoint = std::move(other.publicPoint);
        other.d.clear();
        other.publicPoint.clear();
    }
    return *this;
}

EcPrivateKey::~EcPrivateKey() { wipe_bytes(d); }

crypto::PublicKey EcPrivateKey::public_key() const {
    crypto::PublicKey pub;
    pub.kind = crypto::KeyKind::EcP256;
    pub.ecPoint = publicPoint;
    return pub;
}

Result<EcPrivateKey> ec_private_key_from_scalar(ByteView d) {
    auto point = p256_public_key(d);
    if (!point) return point.error();
    EcPrivateKey key;
    key.d.assign(d.begin(), d.end());
    key.publicPoint.assign(point->begin(), point->end());
    return key;
}

Result<EcPrivateKey> ec_private_key_from_der(ByteView der) {
    auto top = crypto::der_read_one(der);
    if (!top) return key_error("the EC private key is not valid DER: " + top.error().message, top.error().hint);
    if (top->tag != crypto::kDerSequence)
        return key_error("the EC private key is not a DER SEQUENCE", "Expected a PKCS#8 or SEC1 private key in DER.");
    auto kids = crypto::der_children(*top);
    if (!kids) return key_error("the EC private key is not valid DER: " + kids.error().message, kids.error().hint);
    // PKCS#8: SEQUENCE { INTEGER 0, SEQUENCE { OID id-ecPublicKey, OID curve }, OCTET STRING { ECPrivateKey } }
    if (kids->size() >= 3 && (*kids)[1].tag == crypto::kDerSequence && (*kids)[2].tag == crypto::kDerOctetString) {
        auto algKids = crypto::der_children((*kids)[1]);
        if (!algKids || algKids->empty())
            return key_error("the private key's algorithm identifier is not valid", "The data is damaged.");
        auto oid = crypto::der_oid_text((*algKids)[0]);
        if (!oid)
            return key_error("the private key's algorithm identifier is not valid: " + oid.error().message,
                             oid.error().hint);
        if (*oid != kOidEcPublicKey)
            return key_error("the private key is for the algorithm " + *oid + ", not an EC key (" + kOidEcPublicKey +
                                 ")",
                             "Only P-256 keys are supported here; Apple's App Store Connect keys (.p8) are.");
        if (algKids->size() < 2)
            return key_error("the EC private key does not name its curve", "Use a P-256 key (prime256v1).");
        auto curve = crypto::der_oid_text((*algKids)[1]);
        if (!curve)
            return key_error("the EC private key's curve is not valid: " + curve.error().message, curve.error().hint);
        if (*curve != kOidPrime256v1)
            return key_error("the EC private key is on the curve " + *curve + ", not prime256v1 (" + kOidPrime256v1 +
                                 ")",
                             "Only P-256 keys are supported (Apple's App Store Connect keys are).");
        auto inner = crypto::der_read_one((*kids)[2].content);
        if (!inner)
            return key_error("the EC private key inside the PKCS#8 wrapper is not valid DER: " + inner.error().message,
                             inner.error().hint);
        if (inner->tag != crypto::kDerSequence)
            return key_error("the EC private key inside the PKCS#8 wrapper is not a SEQUENCE", "The data is damaged.");
        return from_sec1(*inner);
    }
    return from_sec1(*top);
}

Result<EcPrivateKey> ec_private_key_from_pem(std::string_view pem) {
    for (const char* label : {"PRIVATE KEY", "EC PRIVATE KEY"}) {
        if (pem.find(std::string("-----BEGIN ") + label + "-----") == std::string_view::npos) continue;
        auto der = crypto::pem_decode(pem, label);
        if (!der) return key_error("the PEM private key is not valid: " + der.error().message, der.error().hint);
        struct Wipe {
            Bytes& b;
            ~Wipe() { wipe_bytes(b); }
        } wipe{*der};
        return ec_private_key_from_der(*der);
    }
    if (pem.find("-----BEGIN ENCRYPTED PRIVATE KEY-----") != std::string_view::npos)
        return key_error(
            "the PEM private key is encrypted",
            "Decrypt it first: `openssl pkcs8 -in key.pem -out key.plain.pem` (it asks for the password).");
    auto none = crypto::pem_decode(pem, "PRIVATE KEY");  // its error names the blocks that are there
    return key_error("no EC private key found in the PEM text: " + none.error().message,
                     "A key file starts with '-----BEGIN PRIVATE KEY-----'.");
}

Result<Bytes> ecdsa_sign_p256_sha256(const EcPrivateKey& key, ByteView message) {
    if (key.publicPoint.size() != 1 + 2 * kBytes)
        return key_error("the EC private key has no public point", "Make the key with ec_private_key_from_pem.");
    const crypto::Digest digest = crypto::sha256(message);
    auto made = p256_sign_digest(key.d, ByteView(digest.data(), digest.size()));
    if (!made) return made.error();
    Bytes sig(made->begin(), made->end());
    // Check with the public key before anything leaves: a fault that disturbed the computation must not give a signature.
    if (auto v = crypto::ecdsa_verify_digest(key.public_key(), ByteView(digest.data(), digest.size()), sig,
                                             crypto::EcdsaFormat::Raw);
        !v)
        return key_error("the signature did not verify with the key's own public key, so it was discarded",
                         "The computation was disturbed or the key is damaged; use an unmodified key.");
    return sig;
}

Result<std::string> jwt_sign_es256(const EcPrivateKey& key, std::string_view claimsJson, std::string_view kid) {
    auto claims = parse_json(claimsJson, "JWT claims");
    if (!claims) return key_error("the JWT claims are not valid JSON: " + claims.error().message, claims.error().hint);
    if (!claims->is_object())
        return key_error("the JWT claims are not a JSON object",
                         "Give an object such as {\"iss\":\"...\",\"aud\":\"...\",\"iat\":0,\"exp\":0}.");
    Json header = Json::object();
    header["alg"] = "ES256";
    header["typ"] = "JWT";
    if (!kid.empty()) header["kid"] = std::string(kid);
    const std::string headerText = header.dump();  // compact, keys in the order they were added
    const auto asBytes = [](std::string_view s) { return Bytes(s.begin(), s.end()); };
    const std::string signingInput =
        crypto::base64url_encode(asBytes(headerText)) + "." + crypto::base64url_encode(asBytes(claimsJson));
    auto sig = ecdsa_sign_p256_sha256(key, asBytes(signingInput));
    if (!sig) return sig.error();
    return signingInput + "." + crypto::base64url_encode(*sig);
}

}  // namespace fa
