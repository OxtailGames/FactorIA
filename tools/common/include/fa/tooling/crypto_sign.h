// Signing with Ed25519: the half of fa/core/crypto.h that games do not have (docs/design/ARCHITECTURE_FILES.md, "Signatures").
//
// A game only VERIFIES (fa::crypto::ed25519_verify, verify_detached); making a key and signing is for the developer tools, so
// the secret-side arithmetic is a separate object file of fa_core (fa/core/detail/ed25519_internal.h) that fa_tooling wraps here
// and a game's binary never links. The commands:
//   crypto.keygen       a new key pair: the private seed to an owner-only file (refuses to overwrite), the public key as text.
//   crypto.sign_file    <file> -> <file>.sig (the 78-byte "FASG" detached signature file), key from a file or an environment variable.
//   crypto.verify_file  file + signature file + public key text: says which key id the file names and why it fails.
// The key text form is the same as the public one: 64 hex characters, in a file (one line) or in an environment variable.
#pragma once

#include <string>
#include <string_view>

#include "fa/core/command.h"
#include "fa/core/crypto.h"
#include "fa/core/types.h"

namespace fa {

// A private seed with its public key. The seed is wiped when the object dies; it cannot be copied, so a copy never outlives
// the wipe.
struct Ed25519KeyPair {
    crypto::Ed25519Seed seed{};
    crypto::Ed25519PublicKey publicKey{};

    Ed25519KeyPair() = default;
    Ed25519KeyPair(const Ed25519KeyPair&) = delete;
    Ed25519KeyPair& operator=(const Ed25519KeyPair&) = delete;
    Ed25519KeyPair(Ed25519KeyPair&& other) noexcept;
    Ed25519KeyPair& operator=(Ed25519KeyPair&& other) noexcept;
    ~Ed25519KeyPair();
};

// The key pair of a seed (RFC 8032, 5.1.5: the public key is [a]B with a = clamp(SHA-512(seed)[0..32])).
Ed25519KeyPair ed25519_keypair_from_seed(const crypto::Ed25519Seed& seed);

// A new key pair from the operating system's random bytes. An error when the system has none to give.
Result<Ed25519KeyPair> ed25519_generate();

// The signature of `message` (RFC 8032, 5.1.6; pure Ed25519). Deterministic: the same key and message give the same bytes.
crypto::Ed25519Signature ed25519_sign(const Ed25519KeyPair& key, crypto::ByteView message);

// A private seed as text: 64 hex characters (upper or lower case), white space around them ignored. The error never repeats
// what it was given (it may be a secret of another kind).
Result<crypto::Ed25519Seed> seed_from_hex(std::string_view text);

// Registers crypto.keygen, crypto.sign_file and crypto.verify_file. Relative paths are inside `projectDir` (the current folder
// when it is empty: a release is signed outside any project); an absolute path, and a key read from an environment variable,
// are for the command-line user only (the capability "writeAnywhere"), so an AI client cannot sign with a key it can name
// outside the project or read a variable of the machine.
void register_crypto_commands(CommandRegistry& registry, const std::string& projectDir);

}  // namespace fa
