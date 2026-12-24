// X25519 (RFC 7748) over the field arithmetic of ed25519_math.cpp.
#include <cstring>

#include "ed25519_math.h"
#include "fa/core/crypto.h"

namespace fa::crypto {

X25519Key x25519(const X25519Key& scalar, const X25519Key& u) {
    std::uint8_t k[32];
    std::memcpy(k, scalar.data(), sizeof k);
    k[0] &= 248;
    k[31] &= 127;
    k[31] |= 64;
    X25519Key out{};
    detail::ed::montgomery_ladder(out.data(), k, u.data());
    secure_zero(k, sizeof k);
    return out;
}

X25519Key x25519_public_key(const X25519Key& privateKey) {
    X25519Key base{};
    base[0] = 9;
    return x25519(privateKey, base);
}

Result<X25519Key> x25519_shared_secret(const X25519Key& privateKey, const X25519Key& peerPublicKey) {
    X25519Key shared = x25519(privateKey, peerPublicKey);
    std::uint8_t acc = 0;
    for (const std::uint8_t byte : shared) acc |= byte;
    if (acc == 0)
        return make_error("x25519: the shared secret is all zeros: the other side's public key is a point of small order",
                          "Drop the connection: a correct peer never sends such a key (it is 32 random bytes times the "
                          "base point).");
    return shared;
}

}  // namespace fa::crypto
