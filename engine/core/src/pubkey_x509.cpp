// SubjectPublicKeyInfo, X.509 v3 certificates and chain verification of fa/core/pubkey.h.
#include <cstdio>
#include <cstring>

#include "pubkey_internal.h"

namespace fa::crypto {

namespace {

constexpr const char* kOidEcPublicKey = "1.2.840.10045.2.1";
constexpr const char* kOidP256 = "1.2.840.10045.3.1.7";
constexpr const char* kOidP384 = "1.3.132.0.34";
constexpr const char* kOidRsaEncryption = "1.2.840.113549.1.1.1";
constexpr const char* kOidCommonName = "2.5.4.3";
constexpr const char* kOidBasicConstraints = "2.5.29.19";
constexpr const char* kOidKeyUsage = "2.5.29.15";

Error damaged(const std::string& what) {
    return make_error(
        what, "The certificate or key is damaged or is not what it claims to be; get it again from its source.");
}

std::string hex_of(std::uint8_t b) { return hex_encode(ByteView(&b, 1)); }

// An AlgorithmIdentifier: SEQUENCE { OID, optional parameters }.
struct AlgId {
    std::string oid;
    bool hasParams = false;
    DerElement params;
};

Result<AlgId> read_alg_id(const DerElement& e) {
    if (e.tag != kDerSequence) return damaged("an AlgorithmIdentifier is not a SEQUENCE");
    auto kids = der_children(e);
    if (!kids) return kids.error();
    if (kids->empty() || kids->size() > 2)
        return damaged("an AlgorithmIdentifier has " + std::to_string(kids->size()) + " elements");
    auto oid = der_oid_text((*kids)[0]);
    if (!oid) return oid.error();
    AlgId a;
    a.oid = *oid;
    if (kids->size() == 2) a.hasParams = true, a.params = (*kids)[1];
    return a;
}

// The BIT STRING's bytes (unused bits must be 0).
Result<ByteView> bit_string_bytes(const DerElement& e) {
    if (e.tag != kDerBitString) return damaged("expected a BIT STRING (tag 0x03) but found tag 0x" + hex_of(e.tag));
    if (e.content.empty()) return damaged("a BIT STRING has no unused-bits byte");
    if (e.content[0] != 0) return damaged("a BIT STRING with unused bits where whole bytes are expected");
    return e.content.subspan(1);
}

// ---- time -----------------------------------------------------------------------------------------------------------

std::int64_t days_from_civil(std::int64_t y, unsigned m, unsigned d) {
    y -= m <= 2;
    const std::int64_t era = (y >= 0 ? y : y - 399) / 400;
    const unsigned yoe = unsigned(y - era * 400);
    const unsigned doy = (153 * (m > 2 ? m - 3 : m + 9) + 2) / 5 + d - 1;
    const unsigned doe = yoe * 365 + yoe / 4 - yoe / 100 + doy;
    return era * 146097 + std::int64_t(doe) - 719468;
}

void civil_from_days(std::int64_t z, int& y, int& m, int& d) {
    z += 719468;
    const std::int64_t era = (z >= 0 ? z : z - 146096) / 146097;
    const unsigned doe = unsigned(z - era * 146097);
    const unsigned yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365;
    const std::int64_t yy = std::int64_t(yoe) + era * 400;
    const unsigned doy = doe - (365 * yoe + yoe / 4 - yoe / 100);
    const unsigned mp = (5 * doy + 2) / 153;
    d = int(doy - (153 * mp + 2) / 5 + 1);
    m = int(mp < 10 ? mp + 3 : mp - 9);
    y = int(yy + (m <= 2));
}

std::string iso_time(std::int64_t t) {
    std::int64_t days = t / 86400, rem = t % 86400;
    if (rem < 0) rem += 86400, --days;
    int y, m, d;
    civil_from_days(days, y, m, d);
    char buf[48];
    std::snprintf(buf, sizeof buf, "%04d-%02d-%02d %02d:%02d:%02dZ", y, m, d, int(rem / 3600), int(rem % 3600 / 60),
                  int(rem % 60));
    return buf;
}

bool is_leap(int y) { return (y % 4 == 0 && y % 100 != 0) || y % 400 == 0; }

Result<std::int64_t> parse_time(const DerElement& e) {
    const std::string_view t(reinterpret_cast<const char*>(e.content.data()), e.content.size());
    std::size_t yearDigits;
    if (e.tag == kDerUtcTime)
        yearDigits = 2;
    else if (e.tag == kDerGeneralizedTime)
        yearDigits = 4;
    else
        return damaged("a certificate time is neither UTCTime nor GeneralizedTime (tag 0x" + hex_of(e.tag) + ")");
    if (t.size() != yearDigits + 11 || t.back() != 'Z')
        return damaged("a certificate time is not in the form YYMMDDHHMMSSZ (or YYYYMMDDHHMMSSZ)");
    for (std::size_t i = 0; i + 1 < t.size(); ++i)
        if (t[i] < '0' || t[i] > '9') return damaged("a certificate time has a character that is not a digit");
    auto num = [&](std::size_t at, std::size_t n) {
        int v = 0;
        for (std::size_t i = 0; i < n; ++i) v = v * 10 + (t[at + i] - '0');
        return v;
    };
    int year = num(0, yearDigits);
    if (yearDigits == 2) year += year >= 50 ? 1900 : 2000;
    const std::size_t o = yearDigits;
    const int month = num(o, 2), day = num(o + 2, 2), hour = num(o + 4, 2), minute = num(o + 6, 2),
              second = num(o + 8, 2);
    static const int kDays[12] = {31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31};
    if (month < 1 || month > 12 || day < 1 || day > kDays[month - 1] + (month == 2 && is_leap(year) ? 1 : 0) ||
        hour > 23 || minute > 59 || second > 59)
        return damaged("a certificate time is not a real date and time");
    return unix_time_utc(year, month, day, hour, minute, second);
}

// ---- names ----------------------------------------------------------------------------------------------------------

Result<std::string> common_name_of(const DerElement& name) {
    if (name.tag != kDerSequence) return damaged("a certificate Name is not a SEQUENCE");
    auto rdns = der_children(name);
    if (!rdns) return rdns.error();
    std::string cn;
    for (const DerElement& rdn : *rdns) {
        if (rdn.tag != kDerSet) return damaged("a Name's relative distinguished name is not a SET");
        auto atvs = der_children(rdn);
        if (!atvs) return atvs.error();
        if (atvs->empty()) return damaged("a Name has an empty SET");
        for (const DerElement& atv : *atvs) {
            if (atv.tag != kDerSequence) return damaged("a Name's attribute is not a SEQUENCE");
            auto kids = der_children(atv);
            if (!kids) return kids.error();
            if (kids->size() != 2) return damaged("a Name's attribute does not have a type and a value");
            auto oid = der_oid_text((*kids)[0]);
            if (!oid) return oid.error();
            if (*oid == kOidCommonName) {
                const DerElement& v = (*kids)[1];
                if (v.tag == kDerUtf8String || v.tag == kDerPrintableString || v.tag == kDerIa5String ||
                    v.tag == kDerTeletexString)
                    cn.assign(reinterpret_cast<const char*>(v.content.data()), v.content.size());
            }
        }
    }
    return cn;
}

// ---- public keys ----------------------------------------------------------------------------------------------------

Result<PublicKey> read_spki(const DerElement& spki) {
    if (spki.tag != kDerSequence) return damaged("a SubjectPublicKeyInfo is not a SEQUENCE");
    auto kids = der_children(spki);
    if (!kids) return kids.error();
    if (kids->size() != 2) return damaged("a SubjectPublicKeyInfo does not have exactly an algorithm and a key");
    auto alg = read_alg_id((*kids)[0]);
    if (!alg) return alg.error();
    auto keyBytes = bit_string_bytes((*kids)[1]);
    if (!keyBytes) return keyBytes.error();
    PublicKey key;
    if (alg->oid == kOidEcPublicKey) {
        if (!alg->hasParams || alg->params.tag != kDerOid)
            return damaged("an EC public key does not name its curve (the parameters must be a curve OID)");
        auto curve = der_oid_text(alg->params);
        if (!curve) return curve.error();
        if (*curve == kOidP256)
            key.kind = KeyKind::EcP256;
        else if (*curve == kOidP384)
            key.kind = KeyKind::EcP384;
        else
            return make_error(
                "the EC public key uses the curve " + *curve + ", which is not supported",
                "Only P-256 (1.2.840.10045.3.1.7, prime256v1) and P-384 (1.3.132.0.34, secp384r1) are supported.");
        key.ecPoint.assign(keyBytes->begin(), keyBytes->end());
        if (auto r = pk::ec_check_point(key.kind, key.ecPoint); !r) return r.error();
        return key;
    }
    if (alg->oid == kOidRsaEncryption) {
        if (alg->hasParams && alg->params.tag != kDerNull)
            return damaged("an RSA public key has parameters that are not NULL");
        auto seq = der_read_one(*keyBytes);
        if (!seq) return seq.error();
        if (seq->tag != kDerSequence) return damaged("an RSA public key is not a SEQUENCE { modulus, exponent }");
        auto parts = der_children(*seq);
        if (!parts) return parts.error();
        if (parts->size() != 2) return damaged("an RSA public key does not have exactly a modulus and an exponent");
        auto n = der_unsigned_integer((*parts)[0]);
        if (!n) return n.error();
        auto e = der_unsigned_integer((*parts)[1]);
        if (!e) return e.error();
        key.kind = KeyKind::Rsa;
        key.rsaModulus = std::move(*n);
        key.rsaExponent = std::move(*e);
        if (auto r = pk::rsa_check_key(key.rsaModulus, key.rsaExponent); !r) return r.error();
        return key;
    }
    return make_error(
        "the public key algorithm " + alg->oid + " is not supported",
        "Only EC keys (1.2.840.10045.2.1, P-256 and P-384) and RSA keys (1.2.840.113549.1.1.1) are supported.");
}

SignatureAlgorithm signature_algorithm_of(const std::string& oid, bool& wantsNullParams) {
    wantsNullParams = false;
    if (oid == "1.2.840.10045.4.3.2") return SignatureAlgorithm::EcdsaSha256;
    if (oid == "1.2.840.10045.4.3.3") return SignatureAlgorithm::EcdsaSha384;
    if (oid == "1.2.840.10045.4.3.4") return SignatureAlgorithm::EcdsaSha512;
    wantsNullParams = true;
    if (oid == "1.2.840.113549.1.1.5") return SignatureAlgorithm::RsaSha1;
    if (oid == "1.2.840.113549.1.1.11") return SignatureAlgorithm::RsaSha256;
    if (oid == "1.2.840.113549.1.1.12") return SignatureAlgorithm::RsaSha384;
    if (oid == "1.2.840.113549.1.1.13") return SignatureAlgorithm::RsaSha512;
    return SignatureAlgorithm::Unknown;
}

Result<void> parse_extensions(const DerElement& wrapper, Certificate& cert) {
    // [3] EXPLICIT SEQUENCE OF Extension
    auto outer = der_children(wrapper);
    if (!outer) return outer.error();
    if (outer->size() != 1 || (*outer)[0].tag != kDerSequence)
        return damaged("the extensions of a certificate are not one SEQUENCE");
    auto list = der_children((*outer)[0]);
    if (!list) return list.error();
    if (list->empty()) return damaged("the extensions SEQUENCE of a certificate is empty");
    for (const DerElement& ext : *list) {
        if (ext.tag != kDerSequence) return damaged("an extension is not a SEQUENCE");
        auto kids = der_children(ext);
        if (!kids) return kids.error();
        if (kids->size() < 2 || kids->size() > 3)
            return damaged("an extension does not have an OID, an optional critical flag and a value");
        CertificateExtension x;
        auto oid = der_oid_text((*kids)[0]);
        if (!oid) return oid.error();
        x.oid = *oid;
        std::size_t valueAt = 1;
        if (kids->size() == 3) {
            const DerElement& flag = (*kids)[1];
            if (flag.tag != kDerBoolean || flag.content.size() != 1 ||
                (flag.content[0] != 0x00 && flag.content[0] != 0xFF))
                return damaged("the critical flag of an extension " + x.oid + " is not a BOOLEAN");
            x.critical = flag.content[0] == 0xFF;
            valueAt = 2;
        }
        const DerElement& value = (*kids)[valueAt];
        if (value.tag != kDerOctetString)
            return damaged("the value of the extension " + x.oid + " is not an OCTET STRING");
        x.value.assign(value.content.begin(), value.content.end());
        for (const CertificateExtension& other : cert.extensions)
            if (other.oid == x.oid) return damaged("the extension " + x.oid + " appears twice");
        cert.extensions.push_back(std::move(x));
    }
    for (const CertificateExtension& x : cert.extensions) {
        if (x.oid == kOidBasicConstraints) {
            auto seq = der_read_one(x.value);
            if (!seq) return seq.error();
            if (seq->tag != kDerSequence) return damaged("basicConstraints is not a SEQUENCE");
            auto kids = der_children(*seq);
            if (!kids) return kids.error();
            std::size_t i = 0;
            cert.hasBasicConstraints = true;
            if (i < kids->size() && (*kids)[i].tag == kDerBoolean) {
                const DerElement& b = (*kids)[i++];
                if (b.content.size() != 1 || (b.content[0] != 0x00 && b.content[0] != 0xFF))
                    return damaged("basicConstraints cA is not a BOOLEAN");
                cert.isCa = b.content[0] == 0xFF;
            }
            if (i < kids->size() && (*kids)[i].tag == kDerInteger) {
                auto len = der_unsigned_integer((*kids)[i++]);
                if (!len) return len.error();
                if (len->size() > 2) return damaged("basicConstraints pathLenConstraint is too large");
                int v = 0;
                for (std::uint8_t b : *len) v = v * 256 + b;
                cert.pathLenConstraint = v;
            }
            if (i != kids->size()) return damaged("basicConstraints has elements it should not have");
        } else if (x.oid == kOidKeyUsage) {
            auto bits = der_read_one(x.value);
            if (!bits) return bits.error();
            if (bits->tag != kDerBitString || bits->content.size() < 2 || bits->content.size() > 3 ||
                bits->content[0] > 7)
                return damaged("keyUsage is not a BIT STRING of one or two bytes");
            cert.hasKeyUsage = true;
            cert.keyUsage = 0;
            const ByteView data = bits->content.subspan(1);
            for (std::size_t bit = 0; bit < data.size() * 8 && bit < 16; ++bit)
                if ((data[bit / 8] >> (7 - bit % 8)) & 1) cert.keyUsage |= 1u << bit;
        }
    }
    return {};
}

}  // namespace

std::int64_t unix_time_utc(int year, int month, int day, int hour, int minute, int second) {
    return days_from_civil(year, unsigned(month), unsigned(day)) * 86400 + std::int64_t(hour) * 3600 +
           std::int64_t(minute) * 60 + second;
}

Result<PublicKey> public_key_from_spki(ByteView spkiDer) {
    auto e = der_read_one(spkiDer);
    if (!e) return e.error();
    return read_spki(*e);
}

Result<PublicKey> public_key_from_pem(std::string_view pem) {
    auto der = pem_decode(pem, "PUBLIC KEY");
    if (!der) return der.error();
    return public_key_from_spki(*der);
}

const CertificateExtension* Certificate::find_extension(std::string_view oid) const {
    for (const CertificateExtension& e : extensions)
        if (e.oid == oid) return &e;
    return nullptr;
}

Result<Certificate> parse_certificate(ByteView der) {
    auto top = der_read_one(der);
    if (!top) return make_error("the certificate is not valid DER: " + top.error().message, top.error().hint);
    if (top->tag != kDerSequence) return damaged("a certificate is not a SEQUENCE");
    auto parts = der_children(*top);
    if (!parts) return parts.error();
    if (parts->size() != 3)
        return damaged("a certificate does not have exactly a tbsCertificate, an algorithm and a signature");
    const DerElement& tbs = (*parts)[0];
    if (tbs.tag != kDerSequence) return damaged("the tbsCertificate is not a SEQUENCE");

    Certificate cert;
    cert.der.assign(der.begin(), der.end());
    cert.tbs.assign(tbs.encoded.begin(), tbs.encoded.end());

    // The outer algorithm and signature.
    auto outerAlg = read_alg_id((*parts)[1]);
    if (!outerAlg) return outerAlg.error();
    auto sig = bit_string_bytes((*parts)[2]);
    if (!sig) return sig.error();
    cert.signature.assign(sig->begin(), sig->end());
    cert.signatureOid = outerAlg->oid;
    bool wantsNull = false;
    cert.signatureAlgorithm = signature_algorithm_of(outerAlg->oid, wantsNull);
    if (cert.signatureAlgorithm == SignatureAlgorithm::Unknown)
        return make_error("the certificate is signed with the algorithm " + outerAlg->oid + ", which is not supported",
                          "Supported: ECDSA with SHA-256/384/512 (1.2.840.10045.4.3.2 to .4) and RSA PKCS#1 v1.5 with "
                          "SHA-1/256/384/512 "
                          "(1.2.840.113549.1.1.5, .11, .12, .13).");
    if (wantsNull ? (outerAlg->hasParams && outerAlg->params.tag != kDerNull) : outerAlg->hasParams)
        return damaged("the signature algorithm " + outerAlg->oid + " has parameters it must not have");

    auto fields = der_children(tbs);
    if (!fields) return fields.error();
    std::size_t i = 0;
    auto need = [&](const char* what) -> Result<DerElement> {
        if (i >= fields->size()) return damaged(std::string("the tbsCertificate has no ") + what);
        return (*fields)[i++];
    };
    // version [0] EXPLICIT INTEGER, required to be v3 (2)
    if (i >= fields->size() || (*fields)[i].tag != 0xA0)
        return make_error("the certificate is not an X.509 v3 certificate (it has no version field)",
                          "Only v3 certificates are supported; version 1 certificates have no CA flag.");
    {
        auto verKids = der_children((*fields)[i++]);
        if (!verKids) return verKids.error();
        if (verKids->size() != 1) return damaged("the certificate version field is not one INTEGER");
        auto v = der_unsigned_integer((*verKids)[0]);
        if (!v) return v.error();
        if (v->size() != 1 || (*v)[0] != 2)
            return make_error("the certificate is not an X.509 v3 certificate", "Only v3 certificates are supported.");
    }
    auto serial = need("serial number");
    if (!serial) return serial.error();
    if (serial->tag != kDerInteger || serial->content.empty() || serial->content.size() > 21)
        return damaged("the certificate serial number is not an INTEGER of 1 to 21 bytes");
    cert.serial.assign(serial->content.begin(), serial->content.end());
    auto innerAlg = need("signature algorithm");
    if (!innerAlg) return innerAlg.error();
    if (innerAlg->encoded.size() != (*parts)[1].encoded.size() ||
        std::memcmp(innerAlg->encoded.data(), (*parts)[1].encoded.data(), innerAlg->encoded.size()) != 0)
        return damaged("the signature algorithm inside the certificate differs from the one outside it");
    auto issuer = need("issuer");
    if (!issuer) return issuer.error();
    auto issuerCn = common_name_of(*issuer);
    if (!issuerCn) return issuerCn.error();
    cert.issuer.assign(issuer->encoded.begin(), issuer->encoded.end());
    cert.issuerCommonName = *issuerCn;
    auto validity = need("validity");
    if (!validity) return validity.error();
    if (validity->tag != kDerSequence) return damaged("the validity is not a SEQUENCE");
    {
        auto times = der_children(*validity);
        if (!times) return times.error();
        if (times->size() != 2) return damaged("the validity does not have exactly two times");
        auto nb = parse_time((*times)[0]);
        if (!nb) return nb.error();
        auto na = parse_time((*times)[1]);
        if (!na) return na.error();
        cert.notBefore = *nb, cert.notAfter = *na;
        if (cert.notAfter < cert.notBefore) return damaged("the certificate ends before it begins");
    }
    auto subject = need("subject");
    if (!subject) return subject.error();
    auto subjectCn = common_name_of(*subject);
    if (!subjectCn) return subjectCn.error();
    cert.subject.assign(subject->encoded.begin(), subject->encoded.end());
    cert.subjectCommonName = *subjectCn;
    auto spki = need("public key");
    if (!spki) return spki.error();
    auto key = read_spki(*spki);
    if (!key) return key.error();
    cert.key = std::move(*key);
    // optional unique IDs, then the extensions.
    while (i < fields->size() && ((*fields)[i].tag == 0x81 || (*fields)[i].tag == 0x82)) ++i;
    if (i < fields->size()) {
        if ((*fields)[i].tag != 0xA3)
            return damaged("the tbsCertificate has an unknown field (tag 0x" + hex_of((*fields)[i].tag) + ")");
        if (auto r = parse_extensions((*fields)[i++], cert); !r) return r.error();
    }
    if (i != fields->size()) return damaged("the tbsCertificate has fields after its extensions");
    return cert;
}

Result<void> verify_certificate_signature(const Certificate& cert, const PublicKey& issuerKey) {
    HashAlg hash = HashAlg::Sha256;
    bool ec = true;
    switch (cert.signatureAlgorithm) {
        case SignatureAlgorithm::EcdsaSha256: hash = HashAlg::Sha256, ec = true; break;
        case SignatureAlgorithm::EcdsaSha384: hash = HashAlg::Sha384, ec = true; break;
        case SignatureAlgorithm::EcdsaSha512: hash = HashAlg::Sha512, ec = true; break;
        case SignatureAlgorithm::RsaSha256: hash = HashAlg::Sha256, ec = false; break;
        case SignatureAlgorithm::RsaSha384: hash = HashAlg::Sha384, ec = false; break;
        case SignatureAlgorithm::RsaSha512: hash = HashAlg::Sha512, ec = false; break;
        case SignatureAlgorithm::RsaSha1:
            return make_error("the certificate '" + cert.subjectCommonName + "' is signed with SHA-1 (" +
                                  cert.signatureOid + "), which is refused",
                              "SHA-1 signatures can be forged; ask for a certificate signed with SHA-256 or better.");
        default:
            return make_error("the certificate's signature algorithm is not supported",
                              "Use ECDSA or RSA with SHA-256 or better.");
    }
    if (ec != (issuerKey.kind != KeyKind::Rsa))
        return make_error("the certificate '" + cert.subjectCommonName + "' is signed with " + (ec ? "ECDSA" : "RSA") +
                              " but the issuer's key is " + (ec ? "an RSA key" : "an EC key"),
                          "The issuer in the chain is not the one that signed this certificate.");
    Result<void> r = ec ? ecdsa_verify(issuerKey, hash, cert.tbs, cert.signature, EcdsaFormat::Der)
                        : rsa_pkcs1_verify(issuerKey, hash, cert.tbs, cert.signature);
    if (!r)
        return make_error("the signature of the certificate '" + cert.subjectCommonName + "' (issuer '" +
                              cert.issuerCommonName + "') does not verify: " + r.error().message,
                          "The certificate was changed or was not issued by the next certificate of the chain.");
    return {};
}

Result<std::vector<Certificate>> verify_chain(std::span<const Bytes> chain, ByteView pinnedRootDer, std::int64_t now,
                                              const std::vector<std::vector<std::string>>& handledCriticalOids) {
    if (chain.empty())
        return make_error("the certificate chain is empty",
                          "Give the leaf certificate, then the intermediates (an x5c array).");
    if (chain.size() > 8)
        return make_error("the certificate chain has " + std::to_string(chain.size()) +
                              " certificates, more than the 8 accepted",
                          "A purchase's chain has three: the leaf, an intermediate and the root.");
    auto root = parse_certificate(pinnedRootDer);
    if (!root)
        return make_error("the pinned root certificate is not valid: " + root.error().message, root.error().hint);
    std::vector<Certificate> certs;
    for (std::size_t i = 0; i < chain.size(); ++i) {
        auto c = parse_certificate(chain[i]);
        if (!c)
            return make_error("certificate " + std::to_string(i) + " of the chain is not valid: " + c.error().message,
                              c.error().hint);
        certs.push_back(std::move(*c));
    }
    if (certs.front().der == root->der)
        return make_error("the leaf certificate of the chain is the pinned root itself",
                          "At least one certificate must stand below the root: a chain of [leaf, intermediate] or of "
                          "[leaf, intermediate, root] is accepted, the root alone is not.");
    const bool endsWithRoot = certs.back().der == root->der;
    std::vector<const Certificate*> all;
    for (const Certificate& c : certs) all.push_back(&c);
    if (!endsWithRoot) all.push_back(&*root);

    static const char* const kProcessed[] = {kOidBasicConstraints, kOidKeyUsage, "2.5.29.14", "2.5.29.35",
                                             "2.5.29.37",          "2.5.29.17",  "2.5.29.32"};
    for (std::size_t i = 0; i < all.size(); ++i) {
        const Certificate& c = *all[i];
        const std::string who = "certificate " + std::to_string(i) + " ('" + c.subjectCommonName + "')";
        if (now < c.notBefore)
            return make_error(who + " is not valid yet: it starts " + iso_time(c.notBefore) + " and the time is " +
                                  iso_time(now),
                              "Check the device's clock.");
        if (now > c.notAfter)
            return make_error(who + " has expired: it ended " + iso_time(c.notAfter) + " and the time is " +
                                  iso_time(now),
                              "Check the device's clock, or the certificate must be renewed.");
        for (const CertificateExtension& x : c.extensions) {
            if (!x.critical) continue;
            bool known = false;
            for (const char* p : kProcessed) known = known || x.oid == p;
            // the OIDs the caller named for this position of `chain` (never for the pinned root)
            const bool isRoot = i >= certs.size() || (endsWithRoot && i + 1 == certs.size());
            if (!isRoot && i < handledCriticalOids.size())
                for (const std::string& handled : handledCriticalOids[i]) known = known || x.oid == handled;
            if (!known)
                return make_error(who + " has the critical extension " + x.oid + ", which this code does not process",
                                  "A critical extension must be understood; the chain is refused.");
        }
        if (i + 1 >= all.size()) break;
        const Certificate& issuer = *all[i + 1];
        const std::string issuerWho = "certificate " + std::to_string(i + 1) + " ('" + issuer.subjectCommonName + "')";
        if (c.issuer != issuer.subject)
            return make_error(who + " names the issuer '" + c.issuerCommonName + "' but the next certificate is '" +
                                  issuer.subjectCommonName + "'",
                              "The chain must run leaf first, each certificate followed by the one that issued it.");
        if (!issuer.hasBasicConstraints || !issuer.isCa)
            return make_error(
                issuerWho +
                    " signs a certificate but is not a certificate authority (no basicConstraints with cA = true)",
                "Only a CA certificate may issue others; the chain is refused.");
        if (issuer.hasKeyUsage && !(issuer.keyUsage & kKeyUsageKeyCertSign))
            return make_error(issuerWho + " signs a certificate but its keyUsage does not allow keyCertSign",
                              "The chain is refused.");
        if (issuer.pathLenConstraint >= 0 && std::size_t(issuer.pathLenConstraint) < i)
            return make_error(issuerWho + " allows at most " + std::to_string(issuer.pathLenConstraint) +
                                  " certificate(s) below it but the chain has " + std::to_string(i),
                              "The chain is refused.");
        if (auto r = verify_certificate_signature(c, issuer.key); !r) return r.error();
    }
    std::vector<Certificate> out = std::move(certs);
    if (!endsWithRoot) out.push_back(std::move(*root));
    return out;
}

}  // namespace fa::crypto
