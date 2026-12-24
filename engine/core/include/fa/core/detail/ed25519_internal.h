// The SIGNING half of Ed25519 (RFC 8032, 5.1): turning a private seed into a public key and signing with it.
//
// FOR fa_tooling, the server side of the real-time transport (engine/platform/src/net: it proves the server's identity
// to each client with a server key of its own) and core's own tests and fuzz targets ONLY; NOT AN ENGINE API.
// fa/core/crypto.h has verification and nothing else, and this header is the one door through which those reach the
// secret-side arithmetic. It lives in a separate object file of fa_core (ed25519_sign.cpp), so the linker leaves it out
// of a binary that references none of them. Do not include it from other engine code; tools use
// fa/tooling/crypto_sign.h.
//
// Everything here is constant time in the seed (no branch or table index depends on a secret byte) and wipes every
// temporary that held secret material before it returns.
#pragma once

#include "fa/core/crypto.h"

namespace fa::crypto::detail {

// The public key of `seed`: A = [a]B with a = clamp(SHA-512(seed)[0..32]).
Ed25519PublicKey ed25519_public_from_seed(const Ed25519Seed& seed);

// The signature of `message` by `seed` (RFC 8032, 5.1.6). Deterministic: the same seed and message give the same bytes.
Ed25519Signature ed25519_sign_with_seed(const Ed25519Seed& seed, ByteView message);

}  // namespace fa::crypto::detail
