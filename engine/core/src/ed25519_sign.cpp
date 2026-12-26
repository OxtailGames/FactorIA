// The signing half of Ed25519 (RFC 8032, 5.1.5 and 5.1.6). Only fa_tooling and the server of the real-time transport
// reference it (fa/core/detail/ed25519_internal.h), so a binary with neither does not contain it. Constant time in the
// seed; every secret temporary is wiped.
#include <cstring>

#include "ed25519_math.h"
#include "fa/core/detail/ed25519_internal.h"

namespace fa::crypto::detail {

namespace {

// The secret half of the expanded seed: the clamped scalar `a` and the nonce prefix.
struct Expanded {
    std::uint8_t a[32];
    std::uint8_t prefix[32];
    ~Expanded() { secure_zero(this, sizeof *this); }
};

void expand(const Ed25519Seed& seed, Expanded& out) {
    Digest512 h = sha512(ByteView(seed.data(), seed.size()));
    std::memcpy(out.a, h.data(), 32);
    std::memcpy(out.prefix, h.data() + 32, 32);
    secure_zero(h);
    out.a[0] &= 248;
    out.a[31] &= 127;
    out.a[31] |= 64;
}

Ed25519PublicKey public_from_scalar(const std::uint8_t a[32]) {
    ed::Ge A;
    ed::ge_scalarmult(A, a, ed::ge_base());
    Ed25519PublicKey pk;
    ed::ge_encode(pk.data(), A);
    secure_zero(&A, sizeof A);
    return pk;
}

}  // namespace

Ed25519PublicKey ed25519_public_from_seed(const Ed25519Seed& seed) {
    Expanded ex;
    expand(seed, ex);
    return public_from_scalar(ex.a);
}

Ed25519Signature ed25519_sign_with_seed(const Ed25519Seed& seed, ByteView message) {
    Expanded ex;
    expand(seed, ex);
    const Ed25519PublicKey pk = public_from_scalar(ex.a);

    // r = SHA-512(prefix || M) mod L, R = [r]B
    Sha512 hr;
    hr.update(ByteView(ex.prefix, 32));
    hr.update(message);
    Digest512 rDigest = hr.finish();
    std::uint8_t r[32];
    ed::sc_reduce(r, rDigest.data());
    secure_zero(rDigest);

    Ed25519Signature sig;
    ed::Ge R;
    ed::ge_scalarmult(R, r, ed::ge_base());
    ed::ge_encode(sig.data(), R);
    secure_zero(&R, sizeof R);

    // k = SHA-512(R || A || M) mod L, S = (r + k a) mod L
    Sha512 hk;
    hk.update(ByteView(sig.data(), 32));
    hk.update(ByteView(pk.data(), pk.size()));
    hk.update(message);
    const Digest512 kDigest = hk.finish();
    std::uint8_t k[32];
    ed::sc_reduce(k, kDigest.data());
    ed::sc_muladd(sig.data() + 32, k, ex.a, r);
    secure_zero(r, sizeof r);
    secure_zero(k, sizeof k);
    return sig;
}

}  // namespace fa::crypto::detail
