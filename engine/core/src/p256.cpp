// P-256 private-key operations (fa/core/detail/p256.h).
#include "fa/core/detail/p256.h"

#include <cstring>
#include <string>

#include "fa/core/detail/bignum.h"

namespace fa::crypto::detail {

namespace {

constexpr std::size_t kLimbs = 8;   // 256 bits
constexpr std::size_t kBytes = 32;  // the size of a coordinate, of the order and of a scalar
using Fe = std::array<Limb, kLimbs>;

// P-256 (secp256r1, prime256v1): FIPS 186-4 D.1.2.3. The same numbers as pubkey_ecdsa.cpp.
constexpr const char* kP = "ffffffff00000001000000000000000000000000ffffffffffffffffffffffff";
constexpr const char* kN = "ffffffff00000000ffffffffffffffffbce6faada7179e84f3b9cac2fc632551";
constexpr const char* kB = "5ac635d8aa3a93e7b3ebbd55769886bc651d06b0cc53b0f63bce3c3e27d2604b";
constexpr const char* kGx = "6b17d1f2e12c4247f8bce6e563a440f277037d812deb33a0f4a13945d898c296";
constexpr const char* kGy = "4fe342e2fe1a7f9b8ee7eb4a7c0f9e162bce33576b315ececbb6406837bf51f5";

Error p256_error(std::string message, std::string hint) { return Error{std::move(message), std::move(hint)}; }

void wipe_bytes(Bytes& b) {
    if (!b.empty()) secure_zero(b.data(), b.size());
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

    // k * g for a scalar of `limbs` limbs: every bit is processed, one doubling and one addition each, and the addition's
    // result is kept or dropped under a mask.
    Point multiply(const Point& g, const Limb* k, std::size_t limbs) const {
        Point acc = infinity();
        for (std::size_t bit = limbs * 32; bit-- > 0;) {
            acc = add_points(acc, acc);
            const Point sum = add_points(acc, g);
            acc = select((k[bit / 32] >> (bit % 32)) & 1u, sum, acc);
        }
        return acc;
    }

    // The point of plain coordinates (x, y) when both are below p and y^2 = x^3 - 3x + b; false otherwise. Public data.
    bool point_from_affine(ByteView xBytes, ByteView yBytes, Point& out) const {
        Num x{}, y{}, p{};
        const std::size_t xl = num_from_be(x, xBytes), yl = num_from_be(y, yBytes);
        num_from_be(p, from_hex(kP));
        if (xl == 0 || yl == 0 || xl > kLimbs || yl > kLimbs) return false;
        if (num_cmp_vartime(x.data(), p.data(), kLimbs) >= 0 || num_cmp_vartime(y.data(), p.data(), kLimbs) >= 0)
            return false;
        fp.to_mont(out.x.data(), x.data());
        fp.to_mont(out.y.data(), y.data());
        fp.one(out.z.data());
        const Fe y2 = mul(out.y, out.y);
        const Fe x3 = mul(mul(out.x, out.x), out.x);
        const Fe threeX = add(add(out.x, out.x), out.x);
        const Fe rhs = add(sub(x3, threeX), b);
        return std::memcmp(y2.data(), rhs.data(), sizeof(Fe)) == 0;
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

// k * base with k BLINDED: the point of (k + r n) for a fresh 64-bit r is the same point (n G is the point at infinity), but the bits
// that are processed are not the key's or the nonce's. Writes the affine coordinates, plain.
Result<void> blinded_multiply(const Curve& c, const Point& base, const Num& k, Fe& x, Fe& y) {
    std::uint8_t rnd[8];
    if (auto rr = random_bytes(std::span<std::uint8_t>(rnd, sizeof rnd)); !rr)
        return p256_error("the operating system gave no random bytes for the blinding: " +
                             rr.error().message,
                         rr.error().hint);
    Num r{};
    num_from_be(r, ByteView(rnd, sizeof rnd));
    Num blinded{};
    num_mul_full(blinded.data(), c.order.data(), kLimbs, r.data(), 2);  // 10 limbs
    Num kk{};
    for (std::size_t i = 0; i < kLimbs; ++i) kk[i] = k[i];
    num_add(blinded.data(), blinded.data(), kk.data(), 10);  // below 2^320: no carry out
    const Point p = c.multiply(base, blinded.data(), 10);
    secure_zero(&blinded, sizeof blinded);
    secure_zero(&kk, sizeof kk);
    secure_zero(rnd, sizeof rnd);
    secure_zero(&r, sizeof r);
    if (!c.to_affine(p, x.data(), y.data()))
        return p256_error("internal error: the multiple of the point is the point at infinity", "This should never happen.");
    return {};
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
    DeterministicNonce(const Curve& c, ByteView x, const Digest& h1) : curve_(c) {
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
            k_ = hmac_sha256(k_, data);
            v_ = hmac_sha256(k_, v_);
            wipe_bytes(data);
        }
        secure_zero(&hint, sizeof hint);
        secure_zero(&reduced, sizeof reduced);
        wipe_bytes(h1Octets);
    }
    ~DeterministicNonce() {
        secure_zero(k_);
        secure_zero(v_);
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
                k_ = hmac_sha256(k_, data);
                v_ = hmac_sha256(k_, v_);
                wipe_bytes(data);
            }
            started_ = true;
            v_ = hmac_sha256(k_, v_);
            Num k{};
            const bool usable = num_from_be(k, ByteView(v_.data(), v_.size())) == kLimbs &&
                                !num_is_zero(k.data(), kLimbs) &&
                                num_cmp_vartime(k.data(), curve_.order.data(), kLimbs) < 0;
            if (usable) return k;
            secure_zero(&k, sizeof k);  // a candidate that was refused is still a secret-derived value
        }
    }

private:
    const Curve& curve_;
    Digest k_{}, v_{};
    bool started_ = false;
};

// The curve, set up once (the Montgomery constants cost a few hundred doublings).
const Curve* curve() {
    static const Curve* c = []() -> const Curve* {
        static Curve made;
        return made.init() ? &made : nullptr;
    }();
    return c;
}

Error curve_error() { return p256_error("internal error: the curve could not be set up", "Report this."); }

Error range_error() {
    return p256_error("the EC private key's scalar is not a number from 1 to n-1 of 32 bytes",
                      "A P-256 private key is 32 bytes and below the curve's order: make a new key.");
}

}  // namespace

bool p256_scalar_valid(ByteView d) {
    const Curve* c = curve();
    Num scalar{};
    const bool ok = c != nullptr && scalar_in_range(*c, d, scalar);
    secure_zero(&scalar, sizeof scalar);
    return ok;
}

Result<P256Scalar> p256_random_scalar() {
    P256Scalar out{};
    for (int attempt = 0; attempt < 32; ++attempt) {
        if (auto r = random_bytes(out); !r) return r.error();
        if (p256_scalar_valid(out)) return out;
    }
    return p256_error("the system's random source gave no usable P-256 key", "This should never happen.");
}

Result<P256Point> p256_public_key(ByteView d) {
    const Curve* c = curve();
    if (!c) return curve_error();
    Num scalar{};
    if (!scalar_in_range(*c, d, scalar)) {
        secure_zero(&scalar, sizeof scalar);
        return range_error();
    }
    Fe x{}, y{};
    auto m = blinded_multiply(*c, c->generator(), scalar, x, y);
    secure_zero(&scalar, sizeof scalar);
    if (!m) return m.error();
    P256Point out{};
    out[0] = 0x04;
    num_to_be(x.data(), kLimbs, out.data() + 1, kBytes);
    num_to_be(y.data(), kLimbs, out.data() + 1 + kBytes, kBytes);
    return out;
}

Result<P256Shared> p256_shared_secret(ByteView d, ByteView peerPoint) {
    const Curve* c = curve();
    if (!c) return curve_error();
    Point peer;
    if (peerPoint.size() != kP256PointSize || peerPoint[0] != 0x04 ||
        !c->point_from_affine(peerPoint.subspan(1, kBytes), peerPoint.subspan(1 + kBytes, kBytes), peer))
        return p256_error("the peer's P-256 key is not a point on the curve", "The other end is faulty or hostile.");
    Num scalar{};
    if (!scalar_in_range(*c, d, scalar)) {
        secure_zero(&scalar, sizeof scalar);
        return range_error();
    }
    Fe x{}, y{};
    auto m = blinded_multiply(*c, peer, scalar, x, y);
    secure_zero(&scalar, sizeof scalar);
    if (!m) return m.error();
    P256Shared out{};
    num_to_be(x.data(), kLimbs, out.data(), kBytes);
    secure_zero(&x, sizeof x);
    secure_zero(&y, sizeof y);
    return out;
}

Result<P256Signature> p256_sign_digest(ByteView d, ByteView digestBytes) {
    const Curve* c = curve();
    if (!c) return curve_error();
    if (digestBytes.size() != kBytes)
        return p256_error("a P-256 signature is made over a digest of 32 bytes", "Hash the message with SHA-256.");
    Digest digest{};
    std::memcpy(digest.data(), digestBytes.data(), kBytes);
    Num dn{};
    if (!scalar_in_range(*c, d, dn)) {
        secure_zero(&dn, sizeof dn);
        return range_error();
    }
    Num zRaw{}, z{};
    const std::size_t zl = num_from_be(zRaw, ByteView(digest.data(), digest.size()));
    c->fn.reduce(z.data(), zRaw.data(), zl);
    Fe dm{}, zm{};
    c->fn.to_mont(dm.data(), dn.data());
    c->fn.to_mont(zm.data(), z.data());

    DeterministicNonce nonce(*c, d, digest);
    P256Signature out{};
    bool found = false;
    for (int attempt = 0; attempt < 16 && !found; ++attempt) {  // r = 0 or s = 0 has a chance of 2^-256
        Num k = nonce.next();
        Fe rx{}, ry{};
        if (auto m = blinded_multiply(*c, c->generator(), k, rx, ry); !m) {
            secure_zero(&k, sizeof k);
            secure_zero(&dn, sizeof dn);
            secure_zero(&dm, sizeof dm);
            return m.error();
        }
        Num r{};
        c->fn.reduce(r.data(), rx.data(), kLimbs);
        if (num_is_zero(r.data(), kLimbs)) {
            secure_zero(&k, sizeof k);
            continue;
        }
        // s = k^-1 (z + r d) mod n
        Fe km{}, kinv{}, rm{}, t{}, sm{}, s{};
        c->fn.to_mont(km.data(), k.data());
        c->fn.pow(kinv.data(), km.data(), c->nMinus2.data(), kLimbs, 256);
        c->fn.to_mont(rm.data(), r.data());
        c->fn.mul(t.data(), rm.data(), dm.data());
        c->fn.add(t.data(), t.data(), zm.data());
        c->fn.mul(sm.data(), kinv.data(), t.data());
        c->fn.from_mont(s.data(), sm.data());
        secure_zero(&k, sizeof k);
        secure_zero(&km, sizeof km);
        secure_zero(&kinv, sizeof kinv);
        secure_zero(&t, sizeof t);
        secure_zero(&sm, sizeof sm);
        if (num_is_zero(s.data(), kLimbs)) continue;
        num_to_be(r.data(), kLimbs, out.data(), kBytes);
        num_to_be(s.data(), kLimbs, out.data() + kBytes, kBytes);
        found = true;
    }
    secure_zero(&dn, sizeof dn);
    secure_zero(&dm, sizeof dm);
    if (!found) return p256_error("no usable nonce was found", "This should never happen; the key may be damaged.");
    return out;
}

}  // namespace fa::crypto::detail
