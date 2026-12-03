// Shared by the files of fa/core/pubkey.h (pubkey_der.cpp, pubkey_ecdsa.cpp, pubkey_rsa.cpp, pubkey_x509.cpp, pubkey_jws.cpp).
// Not part of the API.
#pragma once

#include "fa/core/pubkey.h"

namespace fa::crypto::pk {

// The digest of `message` under `hash`.
Bytes hash_bytes(HashAlg hash, ByteView message);

// An Error unless `point` is an uncompressed point (0x04 || X || Y) of the curve of `kind` (EcP256 or EcP384) with both
// coordinates below the field prime and on the curve.
Result<void> ec_check_point(KeyKind kind, ByteView point);

// Checks an RSA public key's size and exponent (modulus 2048 to 4096 bits and odd, exponent odd from 3 up to 32 bits).
Result<void> rsa_check_key(ByteView modulus, ByteView exponent);

}  // namespace fa::crypto::pk
