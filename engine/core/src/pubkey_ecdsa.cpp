// ECDSA verification on P-256 and P-384 (FIPS 186-4, SEC 1) over the Montgomery arithmetic of fa/core/detail/bignum.h.
// Jacobian coordinates, Shamir's trick for u1*G + u2*Q. Public data only: variable time.
#include <algorithm>
#include <cstring>

#include "fa/core/detail/bignum.h"
#include "pubkey_internal.h"

namespace fa::crypto {

namespace pk {

Bytes hash_bytes(HashAlg hash, ByteView message) {
    switch (hash) {
        case HashAlg::Sha1: {
            const Digest1 d = sha1(message);
            return Bytes(d.begin(), d.end());
        }
        case HashAlg::Sha256: {
            const Digest d = sha256(message);
            return Bytes(d.begin(), d.end());
        }
        case HashAlg::Sha384: {
            const Digest384 d = sha384(message);
            return Bytes(d.begin(), d.end());
        }
        case HashAlg::Sha512: {
            const Digest512 d = sha512(message);
            return Bytes(d.begin(), d.end());
        }
    }
    return {};
}

}  // namespace pk

namespace {

using namespace detail;

constexpr std::size_t kEcLimbs = 12;  // P-384
using Fe = std::array<Limb, kEcLimbs>;

struct Jac {
    Fe x{}, y{}, z{};  // Montgomery form; z = 0 is the point at infinity
};

struct CurveSpec {
    std::size_t bytes;  // size of a coordinate and of the order
    const char* p;
    const char* n;
    const char* b;
    const char* gx;
    const char* gy;
};

const CurveSpec kP256 = {32,
                         "ffffffff00000001000000000000000000000000ffffffffffffffffffffffff",
                         "ffffffff00000000ffffffffffffffffbce6faada7179e84f3b9cac2fc632551",
                         "5ac635d8aa3a93e7b3ebbd55769886bc651d06b0cc53b0f63bce3c3e27d2604b",
                         "6b17d1f2e12c4247f8bce6e563a440f277037d812deb33a0f4a13945d898c296",
                         "4fe342e2fe1a7f9b8ee7eb4a7c0f9e162bce33576b315ececbb6406837bf51f5"};
const CurveSpec kP384 = {
    48,
    "fffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffeffffffff0000000000000000ffffffff",
    "ffffffffffffffffffffffffffffffffffffffffffffffffc7634d81f4372ddf581a0db248b0a77aecec196accc52973",
    "b3312fa7e23ee7e4988e056be3f82d19181d9c6efe8141120314088f5013875ac656398d8a2ed19d2a85c8edd3ec2aef",
    "aa87ca22be8b05378eb1c71ef320ad746e1d3b628ba79b9859f741e082542a385502f25dbf55296c3a545e3872760ab7",
    "3617de4a96262c6f5d9e98bf9292dc29f8f41dbd289a147ce9da3113b5f0b8c00a60b1ce1d7e819d7a431d7c90ea0e5f"};

Bytes from_hex(const char* hexText) {
    Bytes out;
    const std::size_t n = std::strlen(hexText);
    auto nib = [](char c) { return c <= '9' ? c - '0' : c - 'a' + 10; };
    for (std::size_t i = 0; i + 1 < n; i += 2) out.push_back(std::uint8_t(nib(hexText[i]) * 16 + nib(hexText[i + 1])));
    return out;
}

// The curve with its two fields (modulo p and modulo the order n), built per call (a few microseconds).
struct Curve {
    std::size_t bytes = 0, limbs = 0;
    Mont fp, fn;
    Fe b{}, gx{}, gy{};  // Montgomery form modulo p
    Fe pMinus2{};        // plain
    Fe nMinus2{};

    bool init(KeyKind kind) {
        const CurveSpec& spec = kind == KeyKind::EcP256 ? kP256 : kP384;
        bytes = spec.bytes;
        limbs = bytes / 4;
        Num p, n, tmp;
        if (num_from_be(p, from_hex(spec.p)) != limbs || num_from_be(n, from_hex(spec.n)) != limbs) return false;
        if (!fp.init(p.data(), limbs) || !fn.init(n.data(), limbs)) return false;
        num_from_be(tmp, from_hex(spec.b)), fp.to_mont(b.data(), tmp.data());
        num_from_be(tmp, from_hex(spec.gx)), fp.to_mont(gx.data(), tmp.data());
        num_from_be(tmp, from_hex(spec.gy)), fp.to_mont(gy.data(), tmp.data());
        std::memcpy(pMinus2.data(), p.data(), limbs * sizeof(Limb));
        num_sub_small(pMinus2.data(), limbs, 2);
        std::memcpy(nMinus2.data(), n.data(), limbs * sizeof(Limb));
        num_sub_small(nMinus2.data(), limbs, 2);
        return true;
    }

    bool is_zero(const Fe& a) const { return num_is_zero(a.data(), limbs); }
    bool equal(const Fe& a, const Fe& c) const { return std::memcmp(a.data(), c.data(), limbs * sizeof(Limb)) == 0; }
    Fe mul(const Fe& a, const Fe& c) const {
        Fe r{};
        fp.mul(r.data(), a.data(), c.data());
        return r;
    }
    Fe sqr(const Fe& a) const { return mul(a, a); }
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

    Jac infinity() const { return Jac{}; }
    Jac from_affine(const Fe& x, const Fe& y) const {
        Jac r;
        r.x = x, r.y = y;
        fp.one(r.z.data());
        return r;
    }

    Jac dbl(const Jac& a) const {
        if (is_zero(a.z)) return a;
        const Fe delta = sqr(a.z), gamma = sqr(a.y), beta = mul(a.x, gamma);
        const Fe alpha = mul(sub(a.x, delta), add(a.x, delta));
        const Fe alpha3 = add(add(alpha, alpha), alpha);
        const Fe beta2 = add(beta, beta), beta4 = add(beta2, beta2), beta8 = add(beta4, beta4);
        Jac r;
        r.x = sub(sqr(alpha3), beta8);
        r.z = sub(sub(sqr(add(a.y, a.z)), gamma), delta);
        const Fe gamma2 = sqr(gamma);
        const Fe g2 = add(gamma2, gamma2), g4 = add(g2, g2), g8 = add(g4, g4);
        r.y = sub(mul(alpha3, sub(beta4, r.x)), g8);
        return r;
    }

    Jac add_points(const Jac& a, const Jac& c) const {
        if (is_zero(a.z)) return c;
        if (is_zero(c.z)) return a;
        const Fe z1z1 = sqr(a.z), z2z2 = sqr(c.z);
        const Fe u1 = mul(a.x, z2z2), u2 = mul(c.x, z1z1);
        const Fe s1 = mul(mul(a.y, c.z), z2z2), s2 = mul(mul(c.y, a.z), z1z1);
        const Fe h = sub(u2, u1), rr = sub(s2, s1);
        if (is_zero(h)) return is_zero(rr) ? dbl(a) : infinity();
        const Fe h2 = add(h, h), i = sqr(h2), j = mul(h, i);
        const Fe r2 = add(rr, rr), v = mul(u1, i);
        Jac r;
        r.x = sub(sub(sqr(r2), j), add(v, v));
        const Fe s1j = mul(s1, j);
        r.y = sub(mul(r2, sub(v, r.x)), add(s1j, s1j));
        r.z = mul(sub(sub(sqr(add(a.z, c.z)), z1z1), z2z2), h);
        return r;
    }

    // y^2 == x^3 - 3x + b for plain (not Montgomery) coordinates already known to be below p.
    bool on_curve(const Fe& xm, const Fe& ym) const {
        const Fe lhs = sqr(ym);
        const Fe x3 = mul(sqr(xm), xm);
        const Fe threeX = add(add(xm, xm), xm);
        const Fe rhs = add(sub(x3, threeX), b);
        return equal(lhs, rhs);
    }
};

Error bad_point(const char* what) {
    return make_error(std::string("the EC public key is not valid: ") + what,
                      "The key must be an uncompressed point on the curve (prime256v1 or secp384r1); it was damaged or "
                      "is for another curve.");
}

// Reads X and Y of an uncompressed point into Montgomery form; checks size, range and the curve equation.
Result<void> load_point(const Curve& c, ByteView point, Fe& xm, Fe& ym) {
    if (point.size() != 1 + 2 * c.bytes || point[0] != 0x04)
        return bad_point("it is not an uncompressed point (0x04, X, Y) of the size the curve needs");
    Num x, y;
    if (num_from_be(x, point.subspan(1, c.bytes)) == 0 || num_from_be(y, point.subspan(1 + c.bytes, c.bytes)) == 0)
        return bad_point("a coordinate is too large");
    if (num_cmp_vartime(x.data(), c.fp.modulus(), c.limbs) >= 0 ||
        num_cmp_vartime(y.data(), c.fp.modulus(), c.limbs) >= 0)
        return bad_point("a coordinate is not below the field prime");
    c.fp.to_mont(xm.data(), x.data());
    c.fp.to_mont(ym.data(), y.data());
    if (!c.on_curve(xm, ym)) return bad_point("the point is not on the curve");
    return {};
}

}  // namespace

namespace pk {

Result<void> ec_check_point(KeyKind kind, ByteView point) {
    if (kind == KeyKind::Rsa) return make_error("not an EC key", "Use an EC key here.");
    Curve c;
    if (!c.init(kind)) return make_error("internal error: the curve could not be set up");
    Fe x{}, y{};
    return load_point(c, point, x, y);
}

}  // namespace pk

Result<void> ecdsa_verify_digest(const PublicKey& key, ByteView digest, ByteView signature, EcdsaFormat format) {
    if (key.kind == KeyKind::Rsa)
        return make_error("an ECDSA signature cannot be checked with an RSA key",
                          "Use rsa_pkcs1_verify for an RSA key, or give an EC key.");
    Curve c;
    if (!c.init(key.kind)) return make_error("internal error: the curve could not be set up");
    Fe qx{}, qy{};
    if (auto r = load_point(c, key.ecPoint, qx, qy); !r) return r;

    // r and s
    Bytes rBytes, sBytes;
    if (format == EcdsaFormat::Raw) {
        if (signature.size() != 2 * c.bytes)
            return make_error(
                "the ECDSA signature has " + std::to_string(signature.size()) + " bytes where " +
                    std::to_string(2 * c.bytes) + " (r and s, " + std::to_string(c.bytes) + " each) are needed",
                "A P-" + std::to_string(c.bytes * 8) + " signature in raw form is r followed by s, each padded to " +
                    std::to_string(c.bytes) + " bytes; a DER signature needs EcdsaFormat::Der.");
        rBytes.assign(signature.begin(), signature.begin() + std::ptrdiff_t(c.bytes));
        sBytes.assign(signature.begin() + std::ptrdiff_t(c.bytes), signature.end());
    } else {
        auto seq = der_read_one(signature);
        if (!seq) return make_error("the ECDSA signature is not valid DER: " + seq.error().message, seq.error().hint);
        if (seq->tag != kDerSequence)
            return make_error("the ECDSA signature is not a DER SEQUENCE",
                              "Expected SEQUENCE { INTEGER r, INTEGER s }.");
        auto kids = der_children(*seq);
        if (!kids) return kids.error();
        if (kids->size() != 2)
            return make_error("the ECDSA signature SEQUENCE has " + std::to_string(kids->size()) +
                                  " elements instead of 2",
                              "Expected SEQUENCE { INTEGER r, INTEGER s }.");
        auto ri = der_unsigned_integer((*kids)[0]);
        if (!ri) return make_error("the ECDSA signature's r is not valid: " + ri.error().message, ri.error().hint);
        auto si = der_unsigned_integer((*kids)[1]);
        if (!si) return make_error("the ECDSA signature's s is not valid: " + si.error().message, si.error().hint);
        rBytes = *ri, sBytes = *si;
    }
    Num r, s;
    const std::size_t rl = num_from_be(r, rBytes), sl = num_from_be(s, sBytes);
    if (rl == 0 || sl == 0 || rl > c.limbs || sl > c.limbs)
        return make_error("the ECDSA signature's r or s is larger than the curve's order",
                          "r and s must both be in 1 .. n-1.");
    const Limb* nMod = c.fn.modulus();
    if (num_is_zero(r.data(), c.limbs) || num_is_zero(s.data(), c.limbs))
        return make_error("the ECDSA signature has r = 0 or s = 0",
                          "r and s must both be in 1 .. n-1; the signature is forged or damaged.");
    if (num_cmp_vartime(r.data(), nMod, c.limbs) >= 0 || num_cmp_vartime(s.data(), nMod, c.limbs) >= 0)
        return make_error("the ECDSA signature's r or s is not below the curve's order",
                          "r and s must both be in 1 .. n-1; the signature is forged or damaged.");

    // z: the leftmost bits of the digest (the order has exactly 8 * bytes bits), reduced mod n.
    Num zRaw, z;
    const std::size_t zl = num_from_be(zRaw, digest.subspan(0, std::min(digest.size(), c.bytes)));
    c.fn.reduce(z.data(), zRaw.data(), zl);

    // w = s^-1; u1 = z w, u2 = r w (mod n)
    Fe sm{}, rm{}, zm{}, wm{}, u1m{}, u2m{}, u1{}, u2{};
    c.fn.to_mont(sm.data(), s.data());
    c.fn.to_mont(rm.data(), r.data());
    c.fn.to_mont(zm.data(), z.data());
    c.fn.pow(wm.data(), sm.data(), c.nMinus2.data(), c.limbs, c.bytes * 8);
    c.fn.mul(u1m.data(), zm.data(), wm.data());
    c.fn.mul(u2m.data(), rm.data(), wm.data());
    c.fn.from_mont(u1.data(), u1m.data());
    c.fn.from_mont(u2.data(), u2m.data());

    // R = u1 G + u2 Q (Shamir's trick)
    const Jac g = c.from_affine(c.gx, c.gy), q = c.from_affine(qx, qy);
    const Jac table[4] = {c.infinity(), g, q, c.add_points(g, q)};
    Jac acc = c.infinity();
    for (std::size_t bit = c.bytes * 8; bit-- > 0;) {
        acc = c.dbl(acc);
        const unsigned sel = ((u1[bit / 32] >> (bit % 32)) & 1u) | (((u2[bit / 32] >> (bit % 32)) & 1u) << 1);
        if (sel != 0) acc = c.add_points(acc, table[sel]);
    }
    if (c.is_zero(acc.z))
        return make_error("the signature does not match this key and this message",
                          "The message was changed, or it was signed with another key.");
    // x of R, mod n, against r.
    Fe zinv{}, zinv2{}, xm{}, xAff{};
    c.fp.pow(zinv.data(), acc.z.data(), c.pMinus2.data(), c.limbs, c.bytes * 8);
    zinv2 = c.sqr(zinv);
    xm = c.mul(acc.x, zinv2);
    c.fp.from_mont(xAff.data(), xm.data());
    if (num_cmp_vartime(xAff.data(), nMod, c.limbs) >= 0) {
        Limb borrow = 0;
        for (std::size_t i = 0; i < c.limbs; ++i) {
            const std::uint64_t v = std::uint64_t(xAff[i]) - nMod[i] - borrow;
            xAff[i] = Limb(v);
            borrow = Limb((v >> 32) & 1);
        }
    }
    if (std::memcmp(xAff.data(), r.data(), c.limbs * sizeof(Limb)) != 0)
        return make_error("the signature does not match this key and this message",
                          "The message was changed, or it was signed with another key.");
    return {};
}

Result<void> ecdsa_verify(const PublicKey& key, HashAlg hash, ByteView message, ByteView signature,
                          EcdsaFormat format) {
    const Bytes digest = pk::hash_bytes(hash, message);
    return ecdsa_verify_digest(key, digest, signature, format);
}

}  // namespace fa::crypto
