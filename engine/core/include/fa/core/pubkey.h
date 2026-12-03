// Public-key verification for purchases and other signed documents a game receives: base64 and PEM, a strict DER reader,
// X.509 v3 certificates, ECDSA (P-256, P-384) and RSA PKCS#1 v1.5 signature checks, certificate chains up to a pinned root,
// and JWS compact tokens (ES256, ES384, RS256, with a given key or an `x5c` chain). Our own code, no library behind it.
//
// THE ENGINE ONLY VERIFIES. Everything here handles public data (certificates, public keys, signatures, messages), so it
// takes variable time; what it must never do is crash, loop for long or read out of bounds on bytes an attacker chose, and
// the fuzz targets `der_x509` and `jws` check exactly that. The only RSA signing the project has is in fa_tooling
// (`fa/tooling/rsa_sign.h`), which uses the constant-time half of `fa/core/detail/bignum.h`.
//
// STRICTNESS: DER is read as DER (shortest lengths, no indefinite length, no high tag numbers, INTEGERs in their
// shortest form, BIT STRINGs with the unused bits zero); an ECDSA signature in DER must be exactly
// `SEQUENCE { INTEGER r, INTEGER s }`; an RSA signature must be exactly as long as the modulus and its padding must be
// exactly the one PKCS#1 v1.5 defines (the expected block is built and compared, so no padding variant or trailing
// garbage passes); r and s must be in [1, n-1]; a public point must be on its curve; certificate times are UTC with
// seconds. A JWS whose `alg` is `none`, an HMAC, or anything but the three accepted names is refused, and the key
// decides what the algorithm may be (an ES256 token needs a P-256 key), never the token.
//
// WHAT IT DOES NOT DO: no revocation (the chain is as good as the pinned root and the clock), no name or policy checks
// (a caller reads `Certificate::extensions` and `subject`), no name constraints (a critical extension the code does not
// process fails the chain), no RSASSA-PSS, no Ed25519 certificates, no curves but P-256 and P-384, no RSA below 2048
// bits or above 4096. `now` is always a parameter (Unix seconds, UTC), so a test or a caller with a trusted clock
// decides.
#pragma once

#include <cstddef>
#include <cstdint>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/crypto.h"
#include "fa/core/types.h"

namespace fa::crypto {

// ---- base64 and PEM -------------------------------------------------------------------------------------------------

// Base64url (RFC 4648, 5) without padding: what JWS uses.
std::string base64url_encode(ByteView data);
// Strict decode of unpadded base64url: only the 64 characters of the alphabet (no `=`, no `+` or `/`, no white space), a
// length that is not 1 mod 4, and the unused bits of the last character zero (so one byte string has one text).
Result<Bytes> base64url_decode(std::string_view text);
// Strict decode of standard base64 with padding (the `x5c` of a JWS and the key text of Google Play): the alphabet
// `A-Za-z0-9+/`, a length that is a multiple of 4, `=` only as the last one or two characters, unused bits zero. White space
// is NOT accepted (`pem_decode` strips it itself).
Result<Bytes> base64_decode_strict(std::string_view text);
// The bytes of the first PEM block `-----BEGIN <label>----- ... -----END <label>-----` in `pem` (label such as
// "PRIVATE KEY", "CERTIFICATE" or "PUBLIC KEY"). Line breaks (LF or CRLF) and spaces inside the body are accepted, anything
// else is not; text before and after the block is ignored. An error names the label it looked for and the ones it found.
Result<Bytes> pem_decode(std::string_view pem, std::string_view label);

// ---- DER ------------------------------------------------------------------------------------------------------------

inline constexpr std::uint8_t kDerBoolean = 0x01, kDerInteger = 0x02, kDerBitString = 0x03, kDerOctetString = 0x04,
                              kDerNull = 0x05, kDerOid = 0x06, kDerUtf8String = 0x0C, kDerPrintableString = 0x13,
                              kDerTeletexString = 0x14, kDerIa5String = 0x16, kDerUtcTime = 0x17,
                              kDerGeneralizedTime = 0x18, kDerSequence = 0x30, kDerSet = 0x31;
// Context-specific tags are `0x80 | number` (primitive) or `0xA0 | number` (constructed): [0] explicit is 0xA0.

// The largest DER document, in bytes, that any function of this header reads, and how deep SEQUENCEs may nest in one.
inline constexpr std::size_t kDerMaxSize = 1u << 20;
inline constexpr int kDerMaxDepth = 16;

// One element: `tag` is the identifier octet, `content` the value bytes, `encoded` the whole TLV (tag, length, content).
// Both views point into the bytes that were parsed.
struct DerElement {
    std::uint8_t tag = 0;
    ByteView content;
    ByteView encoded;
};

// Reads the element at the front of `data`; the rest is `data.subspan(element.encoded.size())`. Errors: empty or
// truncated input, a long-form length that is not the shortest, indefinite length, a length above 2^24 or past the data, a
// tag number of 31 or more, a document larger than kDerMaxSize.
Result<DerElement> der_read(ByteView data);

// Reads a whole document of one element: `der_read` and nothing after it.
Result<DerElement> der_read_one(ByteView data);

// The children of a constructed element (SEQUENCE, SET, [n]): every element of `content`, in order, none left over. At
// most 4096 children (a count cap, not a time cap).
Result<std::vector<DerElement>> der_children(const DerElement& parent);

// Checks the whole structure under `data`: every constructed element (tags 0x30, 0x31 and the constructed context
// tags) is read down to its leaves, nesting at most kDerMaxDepth deep, at most 100000 elements. Primitive contents are not
// interpreted. For tests and for inputs that are only to be checked.
Result<void> der_validate(ByteView data);

// The INTEGER of `element` as a big-endian magnitude without leading zero bytes (`{0}` for zero). Errors: not an INTEGER,
// empty, not minimal (a leading 0x00 not needed, a leading 0xFF), or negative.
Result<Bytes> der_unsigned_integer(const DerElement& element);

// The dotted text of an OBJECT IDENTIFIER ("1.2.840.10045.4.3.3"). Errors: not an OID, empty, a non-minimal arc.
Result<std::string> der_oid_text(const DerElement& element);

// ---- Public keys -------------------------------------------------------------------------------------------------------

enum class KeyKind { EcP256, EcP384, Rsa };

struct PublicKey {
    KeyKind kind = KeyKind::EcP256;
    Bytes ecPoint;      // EC: the uncompressed point 0x04 || X || Y (65 bytes for P-256, 97 for P-384)
    Bytes rsaModulus;   // RSA: n, big-endian without leading zero (256 to 512 bytes)
    Bytes rsaExponent;  // RSA: e, big-endian without leading zero (an odd number from 3 up to 32 bits)
};

// Reads a SubjectPublicKeyInfo (DER): `id-ecPublicKey` with the curve prime256v1 or secp384r1 and an uncompressed point
// that is on the curve, or `rsaEncryption` with a modulus of 2048 to 4096 bits. Anything else is an Error that names the
// algorithm or curve OID it found. The Google Play licence key is exactly this DER after base64.
Result<PublicKey> public_key_from_spki(ByteView spkiDer);

// The key of a PEM `PUBLIC KEY` block.
Result<PublicKey> public_key_from_pem(std::string_view pem);

// ---- Signatures -------------------------------------------------------------------------------------------------------

enum class HashAlg { Sha1, Sha256, Sha384, Sha512 };

enum class EcdsaFormat {
    Raw,  // r || s, each as wide as the curve's order (JWS, 64 bytes for P-256, 96 for P-384)
    Der   // SEQUENCE { INTEGER r, INTEGER s } (X.509, TLS)
};

// Verifies an ECDSA signature (FIPS 186-4, SEC 1) of `message` hashed with `hash` by an EC `key`. An Error says why: the
// key is not an EC key, the signature has the wrong size or is malformed DER, r or s is 0 or not below the curve order, the
// public point is not on the curve, or the signature simply does not match ("the signature does not match this key and
// this message"). The digest is cut to the bit length of the order (leftmost bits), as the standard says.
Result<void> ecdsa_verify(const PublicKey& key, HashAlg hash, ByteView message, ByteView signature, EcdsaFormat format);
// The same over a digest that the caller computed (its length is the hash's length or any length; leftmost bits are used).
Result<void> ecdsa_verify_digest(const PublicKey& key, ByteView digest, ByteView signature, EcdsaFormat format);

// Verifies an RSASSA-PKCS1-v1_5 signature (RFC 8017, 8.2) of `message` hashed with `hash` by an RSA `key`. The signature
// must be as many bytes as the modulus and numerically below it. SHA-1 is accepted here (Google Play signs purchases with
// SHA1withRSA); `verify_chain` and `jws_verify` never use it.
Result<void> rsa_pkcs1_verify(const PublicKey& key, HashAlg hash, ByteView message, ByteView signature);

// ---- X.509 certificates -----------------------------------------------------------------------------------------------

enum class SignatureAlgorithm {
    Unknown,
    EcdsaSha256,
    EcdsaSha384,
    EcdsaSha512,
    RsaSha1,
    RsaSha256,
    RsaSha384,
    RsaSha512
};

// X.509 KeyUsage bits (the bit number in the BIT STRING: digitalSignature is 0).
inline constexpr unsigned kKeyUsageDigitalSignature = 1u << 0;
inline constexpr unsigned kKeyUsageKeyCertSign = 1u << 5;
inline constexpr unsigned kKeyUsageCrlSign = 1u << 6;

struct CertificateExtension {
    std::string oid;  // dotted, e.g. "2.5.29.19" (basicConstraints) or Apple's "1.2.840.113635.100.6.11.1"
    bool critical = false;
    Bytes value;  // the contents of the extension's OCTET STRING (DER of the extension value)
};

// A parsed certificate. It owns copies of its bytes, so it can be copied and moved freely.
struct Certificate {
    Bytes der;                 // the whole certificate
    Bytes tbs;                 // the signed part (tbsCertificate, with its header): what `signature` covers
    Bytes signature;           // the signature bytes (the BIT STRING's content, without the unused-bits byte)
    std::string signatureOid;  // the outer signature algorithm, dotted
    SignatureAlgorithm signatureAlgorithm = SignatureAlgorithm::Unknown;
    Bytes serial;                  // big-endian, as encoded
    Bytes issuer;                  // the issuer Name, whole DER (compared byte by byte with a subject)
    Bytes subject;                 // the subject Name, whole DER
    std::string issuerCommonName;  // the last commonName of the issuer, UTF-8 ("" when it has none)
    std::string subjectCommonName;
    std::int64_t notBefore = 0;  // Unix seconds, UTC
    std::int64_t notAfter = 0;
    PublicKey key;
    bool hasBasicConstraints = false;
    bool isCa = false;
    int pathLenConstraint = -1;  // -1: none
    bool hasKeyUsage = false;
    unsigned keyUsage = 0;  // kKeyUsage* bits
    std::vector<CertificateExtension> extensions;

    // The extension with this dotted OID, or nullptr.
    const CertificateExtension* find_extension(std::string_view oid) const;
};

// Parses a DER X.509 v3 certificate. Errors say which part is wrong. Required: version v3, a signature algorithm this
// header can check (ECDSA with SHA-256/384/512, RSA PKCS#1 v1.5 with SHA-1/256/384/512; the inner and outer algorithm
// identifiers must be identical), a key it can use (see `public_key_from_spki`), UTC times, well-formed extensions (each OID
// once). Does not check the signature, the dates against a clock or the extensions' meaning, except basicConstraints and
// keyUsage, which it decodes.
Result<Certificate> parse_certificate(ByteView der);

// Seconds since 1970-01-01 00:00:00 UTC of a civil date and time (proleptic Gregorian). For tests and callers.
std::int64_t unix_time_utc(int year, int month, int day, int hour, int minute, int second);

// Verifies that `cert` was signed by `issuerKey` (no other check). SHA-1 signatures are refused here.
Result<void> verify_certificate_signature(const Certificate& cert, const PublicKey& issuerKey);

// Checks a chain `chain[0]` (the leaf), `chain[1]`... (each issued by the next) against ONE pinned root certificate (DER):
//  - every certificate parses and its validity period contains `now` (notBefore <= now <= notAfter), the root's too;
//  - each certificate's issuer name is byte-identical to the next one's subject, and the signature verifies with the
//    next one's key; the last certificate of `chain` must be issued by the pinned root (and verified with its key), or be
//    the pinned root itself (identical DER);
//  - every issuer (the chain from index 1 on, and the root) has basicConstraints with cA = true, and keyUsage, when present,
//    has keyCertSign; a pathLenConstraint is respected (counting the certificates below it);
//  - no certificate has a critical extension this code does not know (it knows basicConstraints and keyUsage, which it checks,
//    and subject and authority key identifiers, extended key usage, subject alternative name and certificate policies, which
//    it ACCEPTS AND IGNORES: it does not check an EKU, a SAN or a policy, the caller reads them from `Certificate::extensions`);
//  - SHA-1 signatures are refused; at most 8 certificates;
//  - the leaf is not the pinned root itself: at least one certificate must stand below the root (a token that only carries
//    the root would otherwise pass without a single signature being checked). An `x5c` of [leaf, intermediate, root] and of
//    [leaf, intermediate] are both fine.
//  - `handledCriticalOids` (default none) lists, PER POSITION, the critical extensions the CALLER reads itself after the call
//    (Apple marks its receipt certificates with extensions of its own): entry i holds the dotted OIDs accepted on `chain[i]`
//    (entry 0 the leaf, entry 1 the next certificate...); a position without an entry accepts none. The pinned root, whether
//    `chain` ends with it or it is added, is never covered by an entry. Naming an OID is a promise that the caller checks it
//    (`Certificate::find_extension`); every other critical extension still fails the chain.
// Returns the parsed certificates, the leaf first, then the rest of `chain`, then the root (a caller reads their
// `extensions`, `subject` and `key`). It does not look at the leaf's key usage or its names.
Result<std::vector<Certificate>> verify_chain(std::span<const Bytes> chain, ByteView pinnedRootDer, std::int64_t now,
                                              const std::vector<std::vector<std::string>>& handledCriticalOids = {});

// ---- JWS compact serialization (RFC 7515) ------------------------------------------------------------------------------

// A parsed `header.payload.signature` token. Parsing does not verify anything.
struct Jws {
    std::string header;        // the decoded protected header (JSON text)
    std::string alg;           // "ES256", "ES384" or "RS256" (nothing else parses)
    std::string kid;           // the header's `kid` ("" when absent)
    std::vector<Bytes> x5c;    // the header's `x5c` certificates, DER, leaf first (empty when absent)
    Bytes payload;             // the decoded payload (often JSON; the caller parses it)
    Bytes signature;           // the decoded signature (raw r||s for ES256/ES384)
    std::string signingInput;  // `header.payload` exactly as received: what the signature covers
};

// Parses a compact JWS. Errors: not three base64url parts, over 1 MiB, a header that is not a JSON object, `alg` missing or not
// one of the three names (the message says that `none` and HMAC algorithms are refused on purpose), `crit` present (this
// code understands no extensions), an `x5c` that is not an array of at most 8 base64 strings.
Result<Jws> jws_parse(std::string_view compact);

// Verifies the token's signature with `key`: ES256 needs a P-256 key and a 64-byte signature, ES384 a P-384 key and 96
// bytes, RS256 an RSA key. The token's `alg` never overrides the key's kind.
Result<void> jws_verify(const Jws& jws, const PublicKey& key);

// Verifies a token that carries its own certificates: `x5c` must be present, `verify_chain` accepts it up to the pinned
// root at time `now` (an `x5c` that already ends with the root is fine; one that is only the root is refused), and the
// signature verifies with the leaf's key. Returns the parsed chain of `verify_chain` (the leaf first).
Result<std::vector<Certificate>> jws_verify_x5c(const Jws& jws, ByteView pinnedRootDer, std::int64_t now);

}  // namespace fa::crypto
