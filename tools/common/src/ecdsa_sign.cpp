#include "fa/tooling/ecdsa_sign.h"

#include <algorithm>
#include <array>
#include <cstring>
#include <span>

#include "fa/core/detail/bignum.h"
#include "fa/core/json.h"

namespace fa {

using crypto::Bytes;
using crypto::ByteView;
using namespace crypto::detail;

namespace {

constexpr std::size_t kLimbs = 8;   // 256 bits
constexpr std::size_t kBytes = 32;  // the size of a coordinate, of the order and of a scalar
using Fe = std::array<Limb, kLimbs>;

// P-256 (secp256r1, prime256v1): FIPS 186-4 D.1.2.3. The same numbers as engine/core/src/pubkey_ecdsa.cpp.
constexpr const char* kP = "ffffffff00000001000000000000000000000000ffffffffffffffffffffffff";
constexpr const char* kN = "ffffffff00000000ffffffffffffffffbce6faada7179e84f3b9cac2fc632551";
constexpr const char* kB = "5ac635d8aa3a93e7b3ebbd55769886bc651d06b0cc53b0f63bce3c3e27d2604b";
constexpr const char* kGx = "6b17d1f2e12c4247f8bce6e563a440f277037d812deb33a0f4a13945d898c296";
constexpr const char* kGy = "4fe342e2fe1a7f9b8ee7eb4a7c0f9e162bce33576b315ececbb6406837bf51f5";

constexpr const char* kOidEcPublicKey = "1.2.840.10045.2.1";
constexpr const char* kOidPrime256v1 = "1.2.840.10045.3.1.7";

Error key_error(std::string message, std::string hint) { return Error{std::move(message), std::move(hint)}; }

void wipe_bytes(Bytes& b) {
    if (!b.empty()) crypto::secure_zero(b.data(), b.size());
    b.clear();
}

Bytes from_hex(const char* text) {
    Bytes out;
    const std::size_t n = std::strlen(text);
    auto nib = [](char c) { return c <= '9' ? c - '0' : c - 'a' + 10; };
    for (std::size_t i = 0; i + 1 < n; i += 2) out.push_back(std::uint8_t(nib(text[i]) * 16 + nib(text[i + 1])));
    return out;
}

// A point in projective coordinates (X : Y : Z), all in Montgomery form modulo p. The point at infinity is (0 : 1 : 0).
struct Point {
    Fe x{}, y{}, z{};
};

struct Curve {
    Mont fp, fn;
    Fe b{}, gx{}, gy{};       // modulo p, Montgomery form
    Fe pMinus2{}, nMinus2{};  // plain
    Num order{};

    bool init() {
        Num p{}, n{}, tmp{};
        if (num_from_be(p, from_hex(kP)) != kLimbs || num_from_be(n, from_hex(kN)) != kLimbs) return false;
        if (!fp.init(p.data(), kLimbs) || !fn.init(n.data(), kLimbs)) return false;
        fp.mark_secret();
        fn.mark_secret();
        num_from_be(tmp, from_hex(kB)), fp.to_mont(b.data(), tmp.data());
        num_from_be(tmp, from_hex(kGx)), fp.to_mont(gx.data(), tmp.data());
        num_from_be(tmp, from_hex(kGy)), fp.to_mont(gy.data(), tmp.data());
        std::memcpy(pMinus2.data(), p.data(), sizeof(Fe));
        num_sub_small(pMinus2.data(), kLimbs, 2);
        std::memcpy(nMinus2.data(), n.data(), sizeof(Fe));
        num_sub_small(nMinus2.data(), kLimbs, 2);
        order = n;
        return true;
    }

    Fe mul(const Fe& a, const Fe& c) const {
        Fe r{};
        fp.mul(r.data(), a.data(), c.data());
        return r;
    }
    Fe add(const Fe& a, const Fe& c) const {
        Fe r{};
        fp.add(r.data(), a.data(), c.data());
        return r;
    }
    Fe sub(const Fe& a, const Fe& c) const {
        Fe r{};
        fp.sub(r.data(), a.data(), c.data());
        return r;
    }

    Point infinity() const {
        Point r;
        fp.one(r.y.data());
        return r;
    }
    Point generator() const {
        Point r;
        r.x = gx;
        r.y = gy;
        fp.one(r.z.data());
        return r;
    }

    // Complete addition (Renes, Costello, Batina 2015, algorithm 4; a = -3): correct for every pair of points, including P + P,
    // P + (-P) and the point at infinity, so doubling is the same call and nothing branches on the operands.
    Point add_points(const Point& p, const Point& q) const {
        Fe t0 = mul(p.x, q.x), t1 = mul(p.y, q.y), t2 = mul(p.z, q.z);
        Fe t3 = add(p.x, p.y), t4 = add(q.x, q.y);
        t3 = mul(t3, t4);
        t4 = add(t0, t1);
        t3 = sub(t3, t4);
        t4 = add(p.y, p.z);
        Fe x3 = add(q.y, q.z);
        t4 = mul(t4, x3);
        x3 = add(t1, t2);
        t4 = sub(t4, x3);
        x3 = add(p.x, p.z);
        Fe y3 = add(q.x, q.z);
        x3 = mul(x3, y3);
        y3 = add(t0, t2);
        y3 = sub(x3, y3);
        Fe z3 = mul(b, t2);
        x3 = sub(y3, z3);
        z3 = add(x3, x3);
        x3 = add(x3, z3);
        z3 = sub(t1, x3);
        x3 = add(t1, x3);
        y3 = mul(b, y3);
        t1 = add(t2, t2);
        t2 = add(t1, t2);
        y3 = sub(y3, t2);
        y3 = sub(y3, t0);
        t1 = add(y3, y3);
        y3 = add(t1, y3);
        t1 = add(t0, t0);
        t0 = add(t1, t0);
        t0 = sub(t0, t2);
        t1 = mul(t4, y3);
        t2 = mul(t0, y3);
        y3 = mul(x3, z3);
        y3 = add(y3, t2);
        x3 = mul(t3, x3);
        x3 = sub(x3, t1);
        z3 = mul(t4, z3);
        t1 = mul(t3, t0);
        z3 = add(z3, t1);
        Point r;
        r.x = x3, r.y = y3, r.z = z3;
        return r;
    }

    // `bit` ? a : b, under a mask.
    static Point select(Limb bit, const Point& a, const Point& c) {
        const Limb mask = Limb(0) - (bit & 1u);
        Point r;
        for (std::size_t i = 0; i < kLimbs; ++i) {
            r.x[i] = (a.x[i] & mask) | (c.x[i] & ~mask);
            r.y[i] = (a.y[i] & mask) | (c.y[i] & ~mask);
            r.z[i] = (a.z[i] & mask) | (c.z[i] & ~mask);
        }
        return r;
    }

    // k * G for a scalar of `limbs` limbs: every bit is processed, one doubling and one addition each, and the addition's result is
    // kept or dropped under a mask.
    Point multiply_generator(const Limb* k, std::size_t limbs) const {
        const Point g = generator();
        Point acc = infinity();
        for (std::size_t bit = limbs * 32; bit-- > 0;) {
            acc = add_points(acc, acc);
            const Point sum = add_points(acc, g);
            acc = select((k[bit / 32] >> (bit % 32)) & 1u, sum, acc);
        }
        return acc;
    }

    // The affine coordinates, plain (not Montgomery). False for the point at infinity.
    bool to_affine(const Point& p, Limb* xOut, Limb* yOut) const {
        if (num_is_zero(p.z.data(), kLimbs)) return false;
        Fe zinv{}, xm{}, ym{};
        fp.pow(zinv.data(), p.z.data(), pMinus2.data(), kLimbs, 256);
        xm = mul(p.x, zinv);
        ym = mul(p.y, zinv);
        fp.from_mont(xOut, xm.data());
        fp.from_mont(yOut, ym.data());
        return true;
    }
};

// k * G with k BLINDED: the point of (k + r n) for a fresh 64-bit r is the same point (n G is the point at infinity), but the bits
// that are processed are not the key's or the nonce's. Writes the affine coordinates, plain.
Result<void> blinded_multiply(const Curve& c, const Num& k, Fe& x, Fe& y) {
    std::uint8_t rnd[8];
    if (auto rr = crypto::random_bytes(std::span<std::uint8_t>(rnd, sizeof rnd)); !rr)
        return key_error("the operating system gave no random bytes for the signature's blinding: " +
                             rr.error().message,
                         rr.error().hint);
    Num r{};
    num_from_be(r, ByteView(rnd, sizeof rnd));
    Num blinded{};
    num_mul_full(blinded.data(), c.order.data(), kLimbs, r.data(), 2);  // 10 limbs
    Num kk{};
    for (std::size_t i = 0; i < kLimbs; ++i) kk[i] = k[i];
    num_add(blinded.data(), blinded.data(), kk.data(), 10);  // below 2^320: no carry out
    const Point p = c.multiply_generator(blinded.data(), 10);
    crypto::secure_zero(&blinded, sizeof blinded);
    crypto::secure_zero(&kk, sizeof kk);
    crypto::secure_zero(rnd, sizeof rnd);
    crypto::secure_zero(&r, sizeof r);
    if (!c.to_affine(p, x.data(), y.data()))
        return key_error("internal error: the point k*G is the point at infinity", "This should never happen.");
    return {};
}

Bytes point_bytes(const Fe& x, const Fe& y) {
    Bytes out(1 + 2 * kBytes);
    out[0] = 0x04;
    num_to_be(x.data(), kLimbs, out.data() + 1, kBytes);
    num_to_be(y.data(), kLimbs, out.data() + 1 + kBytes, kBytes);
    return out;
}

// The scalar of `d` (32 bytes), checked to be in [1, n-1].
bool scalar_in_range(const Curve& c, ByteView d, Num& out) {
    if (d.size() != kBytes) return false;
    if (num_from_be(out, d) != kLimbs) return false;
    return !num_is_zero(out.data(), kLimbs) && num_cmp_vartime(out.data(), c.order.data(), kLimbs) < 0;
}

// RFC 6979, section 3.2, for P-256 and SHA-256 (the order and the hash both have 256 bits, so bits2int is the identity).
class DeterministicNonce {
public:
    DeterministicNonce(const Curve& c, ByteView x, const crypto::Digest& h1) : curve_(c) {
        Num hint{}, reduced{};
        const std::size_t hl = num_from_be(hint, ByteView(h1.data(), h1.size()));
        c.fn.reduce(reduced.data(), hint.data(), hl);
        Bytes h1Octets(kBytes);
        num_to_be(reduced.data(), kLimbs, h1Octets.data(), kBytes);
        v_.fill(0x01);
        k_.fill(0x00);
        for (std::uint8_t tag : {std::uint8_t(0x00), std::uint8_t(0x01)}) {
            Bytes data;
            data.reserve(v_.size() + 1 + x.size() +
                         h1Octets.size());  // no reallocation: no stray copy of x is left behind
            data.insert(data.end(), v_.begin(), v_.end());
            data.push_back(tag);
            data.insert(data.end(), x.begin(), x.end());
            data.insert(data.end(), h1Octets.begin(), h1Octets.end());
            k_ = crypto::hmac_sha256(k_, data);
            v_ = crypto::hmac_sha256(k_, v_);
            wipe_bytes(data);
        }
        crypto::secure_zero(&hint, sizeof hint);
        crypto::secure_zero(&reduced, sizeof reduced);
        wipe_bytes(h1Octets);
    }
    ~DeterministicNonce() {
        crypto::secure_zero(k_);
        crypto::secure_zero(v_);
    }
    DeterministicNonce(const DeterministicNonce&) = delete;
    DeterministicNonce& operator=(const DeterministicNonce&) = delete;

    // The next candidate nonce in [1, n-1] (the first call gives the standard's k; a later one is what the standard says to try
    // when r or s came out as 0).
    Num next() {
        for (;;) {
            if (started_) {
                Bytes data;
                data.reserve(v_.size() + 1);
                data.insert(data.end(), v_.begin(), v_.end());
                data.push_back(0x00);
                k_ = crypto::hmac_sha256(k_, data);
                v_ = crypto::hmac_sha256(k_, v_);
                wipe_bytes(data);
            }
            started_ = true;
            v_ = crypto::hmac_sha256(k_, v_);
            Num k{};
            const bool usable = num_from_be(k, ByteView(v_.data(), v_.size())) == kLimbs &&
                                !num_is_zero(k.data(), kLimbs) &&
                                num_cmp_vartime(k.data(), curve_.order.data(), kLimbs) < 0;
            if (usable) return k;
            crypto::secure_zero(&k, sizeof k);  // a candidate that was refused is still a secret-derived value
        }
    }

private:
    const Curve& curve_;
    crypto::Digest k_{}, v_{};
    bool started_ = false;
};

Result<Bytes> sign_digest(const Curve& c, const EcPrivateKey& key, const crypto::Digest& digest) {
    Num d{};
    if (!scalar_in_range(c, key.d, d))
        return key_error("the EC private key is not valid", "Use an unmodified P-256 key.");
    Num zRaw{}, z{};
    const std::size_t zl = num_from_be(zRaw, ByteView(digest.data(), digest.size()));
    c.fn.reduce(z.data(), zRaw.data(), zl);
    Fe dm{}, zm{};
    c.fn.to_mont(dm.data(), d.data());
    c.fn.to_mont(zm.data(), z.data());

    DeterministicNonce nonce(c, key.d, digest);
    Bytes out(2 * kBytes);
    bool found = false;
    for (int attempt = 0; attempt < 16 && !found; ++attempt) {  // r = 0 or s = 0 has a chance of 2^-256
        Num k = nonce.next();
        Fe rx{}, ry{};
        if (auto m = blinded_multiply(c, k, rx, ry); !m) {
            crypto::secure_zero(&k, sizeof k);
            crypto::secure_zero(&d, sizeof d);
            crypto::secure_zero(&dm, sizeof dm);
            return m.error();
        }
        Num r{};
        c.fn.reduce(r.data(), rx.data(), kLimbs);
        if (num_is_zero(r.data(), kLimbs)) {
            crypto::secure_zero(&k, sizeof k);
            continue;
        }
        // s = k^-1 (z + r d) mod n
        Fe km{}, kinv{}, rm{}, t{}, sm{}, s{};
        c.fn.to_mont(km.data(), k.data());
        c.fn.pow(kinv.data(), km.data(), c.nMinus2.data(), kLimbs, 256);
        c.fn.to_mont(rm.data(), r.data());
        c.fn.mul(t.data(), rm.data(), dm.data());
        c.fn.add(t.data(), t.data(), zm.data());
        c.fn.mul(sm.data(), kinv.data(), t.data());
        c.fn.from_mont(s.data(), sm.data());
        crypto::secure_zero(&k, sizeof k);
        crypto::secure_zero(&km, sizeof km);
        crypto::secure_zero(&kinv, sizeof kinv);
        crypto::secure_zero(&t, sizeof t);
        crypto::secure_zero(&sm, sizeof sm);
        if (num_is_zero(s.data(), kLimbs)) continue;
        num_to_be(r.data(), kLimbs, out.data(), kBytes);
        num_to_be(s.data(), kLimbs, out.data() + kBytes, kBytes);
        found = true;
    }
    crypto::secure_zero(&d, sizeof d);
    crypto::secure_zero(&dm, sizeof dm);
    if (!found) return key_error("no usable nonce was found", "This should never happen; the key may be damaged.");
    return out;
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
    Curve c;
    if (!c.init()) return key_error("internal error: the curve could not be set up", "Report this.");
    Num scalar{};
    if (!scalar_in_range(c, d, scalar)) {
        crypto::secure_zero(&scalar, sizeof scalar);
        return key_error("the EC private key's scalar is not a number from 1 to n-1 of 32 bytes",
                         "A P-256 private key is 32 bytes and below the curve's order: make a new key.");
    }
    Fe x{}, y{};
    auto m = blinded_multiply(c, scalar, x, y);
    crypto::secure_zero(&scalar, sizeof scalar);
    if (!m) return m.error();
    EcPrivateKey key;
    key.d.assign(d.begin(), d.end());
    key.publicPoint = point_bytes(x, y);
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
    Curve c;
    if (!c.init()) return key_error("internal error: the curve could not be set up", "Report this.");
    if (key.publicPoint.size() != 1 + 2 * kBytes)
        return key_error("the EC private key has no public point", "Make the key with ec_private_key_from_pem.");
    const crypto::Digest digest = crypto::sha256(message);
    auto sig = sign_digest(c, key, digest);
    if (!sig) return sig;
    // Check with the public key before anything leaves: a fault that disturbed the computation must not give a signature.
    if (auto v = crypto::ecdsa_verify_digest(key.public_key(), ByteView(digest.data(), digest.size()), *sig,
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
