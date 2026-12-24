// Authenticated encryption for files the player should not edit by hand (save slots): SHA-256 digests, HMAC-SHA256,
// HKDF-SHA256 (RFC 5869), ChaCha20-Poly1305 (RFC 8439), a constant-time compare, secure zeroing, random bytes from the
// operating system, and a sealed-blob file format built on them. Also SHA-512 and the VERIFYING half of Ed25519
// signatures (RFC 8032) with a detached signature file format, for checking that a release, a pack, a patch or a mod
// was signed by the key whose public half is compiled in (see "Signatures" below). Our own code, no library behind it.
//
// WHAT IT PROTECTS: a sealed file cannot be read as text and cannot be changed (one flipped bit, a truncated or
// swapped file) without `open_blob` / `aead_open` failing, so a player cannot edit gold or an unlocked level with a text
// editor or a hex editor, and a half-written or damaged file is reported instead of loaded as garbage.
//
// WHAT IT DOES NOT PROTECT: the key. A key that ships inside the game (in the binary, a script or a pack) can be
// extracted by anyone who wants to, and then the file can be read and forged again. This is tamper-evidence and
// protection against casual reading, not DRM and not a defence against a determined cheater; real secrecy needs a key
// that never leaves the player's device or a server that holds it. It does not hide the size of the data (the blob
// is 50 bytes larger than the data), and it does not stop a player from restoring an older sealed file (a rollback):
// put a counter or a timestamp inside the data and check it if that matters.
//
// Randomness is NOT the simulation's `world.rng()`: nonces and salts come from the operating system's CSPRNG
// (arc4random_buf on Apple, getrandom on Linux, /dev/urandom on Android, BCryptGenRandom on Windows, getentropy, which is
// crypto.getRandomValues, on the web). That is fine, because sealing is I/O and never takes part in the simulation.
//
// Errors are `fa::Result` values that say what is wrong and what to do; a failed open never returns partial plaintext.
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <span>
#include <string>
#include <string_view>
#include <type_traits>
#include <vector>

#include "fa/core/types.h"

namespace fa::crypto {

using ByteView = std::span<const std::uint8_t>;
using Bytes = std::vector<std::uint8_t>;

inline constexpr std::size_t kDigestSize = 32;  // SHA-256 and HMAC-SHA256 output
inline constexpr std::size_t kKeySize = 32;     // ChaCha20-Poly1305 key
inline constexpr std::size_t kNonceSize = 12;   // ChaCha20-Poly1305 nonce (never reuse one with the same key)
inline constexpr std::size_t kTagSize = 16;     // Poly1305 tag appended to the ciphertext

using Digest = std::array<std::uint8_t, kDigestSize>;
using Key = std::array<std::uint8_t, kKeySize>;
using Nonce = std::array<std::uint8_t, kNonceSize>;

// A std::string or string_view of bytes as ByteView (no copy).
inline ByteView as_bytes(std::string_view s) {
    return ByteView(reinterpret_cast<const std::uint8_t*>(s.data()), s.size());
}

// ---- Hashes and key derivation --------------------------------------------------------------------------------------

// SHA-256 of `data` (the same function as fa::Sha256 in hash.h, as raw bytes).
Digest sha256(ByteView data);

// HMAC-SHA256 (RFC 2104 / RFC 4231). Any key length. Compare two MACs with `constant_time_equal`, never with `==`.
Digest hmac_sha256(ByteView key, ByteView data);

// HKDF-SHA256 (RFC 5869): `length` bytes derived from the input key material `ikm`, an optional `salt` (empty = 32
// zero bytes) and a context string `info`. `length` is at most 255 * 32 = 8160; more is an Error.
Result<Bytes> hkdf_sha256(ByteView ikm, ByteView salt, ByteView info, std::size_t length);

// A 32-byte key from a secret string (the "key" a game picks) and a context that names what it is for ("save-slots"):
// HKDF-SHA256 with a fixed salt. The same secret and context always give the same key, and a different context gives an
// unrelated key. It does NOT stretch the secret: it is for a long random secret, not a short password a player types
// (a password would need a slow function, which this module does not have).
Key key_from_secret(std::string_view secret, std::string_view context);

// ---- ChaCha20-Poly1305 (RFC 8439) -----------------------------------------------------------------------------------

// The largest plaintext of one message: RFC 8439 allows 2^38 - 64 bytes.
inline constexpr std::uint64_t kMaxMessageSize = (std::uint64_t(1) << 38) - 64;

// Encrypts and authenticates: returns the ciphertext (same length as `plaintext`) followed by the 16-byte tag. `aad` is
// authenticated but not encrypted (a slot name, a version: whatever must match when the data is opened); it may be empty.
// NEVER seal two messages with the same key and nonce: the key stream repeats and both messages leak. Use `seal_blob`,
// which picks a fresh random nonce each time, unless you manage nonces yourself. An Error only for a message larger
// than kMaxMessageSize.
Result<Bytes> aead_seal(const Key& key, const Nonce& nonce, ByteView aad, ByteView plaintext);

// Checks the tag, then decrypts. `sealed` is what `aead_seal` returned (ciphertext + tag). On any mismatch (wrong key,
// wrong nonce, wrong `aad`, one changed byte, truncation) returns an Error ("the data was changed or the key is
// wrong") and no plaintext at all: nothing is decrypted before the tag is verified.
Result<Bytes> aead_open(const Key& key, const Nonce& nonce, ByteView aad, ByteView sealed);

// ---- Small helpers --------------------------------------------------------------------------------------------------

// True when both have the same length and the same bytes. The time depends on the length only, not on where the first
// difference is, so a MAC or tag check does not leak how many bytes were right.
bool constant_time_equal(ByteView a, ByteView b);

// Overwrites `size` bytes with zeros in a way the optimizer may not remove (a plain memset of a buffer that is never read
// again is deleted). Use it on keys and key material on the stack or in a vector before they go out of scope.
void secure_zero(void* data, std::size_t size);
template <class T, std::size_t N>
void secure_zero(std::array<T, N>& a) {
    secure_zero(a.data(), N * sizeof(T));
}

// Fills `out` with random bytes from the operating system's CSPRNG. An Error only when the system refuses (it names the
// call and the system's message); never falls back to a weaker source.
Result<void> random_bytes(std::span<std::uint8_t> out);

// ---- Sealed blobs: the file format ----------------------------------------------------------------------------------
//
//   offset  size  field
//        0     4  magic "FASB"
//        4     1  format version (1)
//        5     1  reserved, 0 (authenticated like the rest of the header; a reader ignores its value)
//        6    16  salt (random per blob; the blob's encryption key is HKDF(key, salt))
//       22    12  nonce (random per blob)
//       34     n  ciphertext (the data, encrypted)
//     34+n    16  Poly1305 tag over the header, the caller's `aad` and the ciphertext
//
// A fresh random salt and nonce are drawn for every seal, so sealing the same data twice gives two unrelated files and a
// key can seal any number of files. The header is authenticated: changing any byte of the blob makes `open_blob` fail.

inline constexpr std::size_t kBlobOverhead = 34 + kTagSize;  // bytes a sealed blob is larger than its data
inline constexpr std::uint8_t kBlobVersion = 1;

// Encrypts and authenticates `data` into a sealed blob. `aad` (optional) is bound to the blob without being stored: the
// same bytes must be given to `open_blob` (a game can pass the slot number so a file copied into another slot is
// refused). Errors: the system random source failed, or `data` is too large.
Result<std::string> seal_blob(const Key& key, ByteView aad, ByteView data);
// The same for text (a std::string, a string_view, a string literal). It is a template so that `seal_blob(key, aad, {})`
// has one candidate (the ByteView one) instead of two equally good ones.
template <class Text, class = std::enable_if_t<std::is_convertible_v<const Text&, std::string_view> &&
                                               !std::is_convertible_v<const Text&, ByteView>>>
Result<std::string> seal_blob(const Key& key, ByteView aad, const Text& data) {
    return seal_blob(key, aad, as_bytes(std::string_view(data)));
}

// Verifies and decrypts a blob made by `seal_blob`. Errors say which problem it is: not a sealed blob (wrong magic: a
// plain file), a format version this engine does not know (a file from a newer version), too short (truncated), or the
// data was changed or the key or `aad` is wrong. On any error no data is returned.
Result<std::string> open_blob(const Key& key, ByteView aad, std::string_view blob);

// True when `blob` starts with the sealed-blob magic: lets a loader tell a sealed file from a plain one (a game that
// turns encryption on later still reads the plain saves of its players). It does not check anything else.
bool is_sealed_blob(std::string_view blob);

// ---- X25519 (RFC 7748) -----------------------------------------------------------------------------------------------
//
// Diffie-Hellman on Curve25519: two peers that exchange public keys get the same 32-byte secret, which nobody who only
// saw the public keys can compute. It says nothing about WHO the peer is: sign the exchange (Ed25519) or an attacker in
// the middle makes two exchanges of its own. Never use the secret as a key directly: put it through `hkdf_sha256` with
// the public keys in the salt or the info. Constant time in the private key.

inline constexpr std::size_t kX25519KeySize = 32;
using X25519Key = std::array<std::uint8_t, kX25519KeySize>;

// The function of RFC 7748, section 5: `scalar` (clamped here, as the RFC says) times the point with the u coordinate
// `u` (its top bit is ignored). Any input is accepted; a `u` of small order gives all zeros (see x25519_shared_secret).
X25519Key x25519(const X25519Key& scalar, const X25519Key& u);

// The public key of a private key (32 random bytes): x25519(privateKey, 9).
X25519Key x25519_public_key(const X25519Key& privateKey);

// The shared secret of `privateKey` and the other side's public key. An Error when the result is all zeros: the other
// side sent a point of small order, which would make the secret one that everybody knows (RFC 7748, section 6.1).
Result<X25519Key> x25519_shared_secret(const X25519Key& privateKey, const X25519Key& peerPublicKey);

// ---- SHA-512 ----------------------------------------------------------------------------------------------------------

inline constexpr std::size_t kDigest512Size = 64;
using Digest512 = std::array<std::uint8_t, kDigest512Size>;

// SHA-512 (FIPS 180-4) of `data`.
Digest512 sha512(ByteView data);

// SHA-512 over pieces: `update` as often as you like, `finish` once (a second `finish` or an `update` after it is a
// programming error and gives garbage). The state is wiped when the object goes away.
class Sha512 {
public:
    // Sha384 is SHA-512 with other start values and a digest cut to 48 bytes: `finish` of a Sha384 object returns the
    // full 64 bytes, of which only the first 48 are the SHA-384 digest (use `sha384`, below, unless you stream).
    enum class Variant { Sha512, Sha384 };
    explicit Sha512(Variant variant = Variant::Sha512);
    ~Sha512();
    Sha512(const Sha512&) = delete;
    Sha512& operator=(const Sha512&) = delete;
    void update(ByteView data);
    Digest512 finish();

private:
    void block(const std::uint8_t* p);
    std::array<std::uint64_t, 8> h_;
    std::array<std::uint8_t, 128> buf_{};
    std::size_t bufLen_ = 0;
    std::uint64_t total_ = 0;
};

inline constexpr std::size_t kDigest384Size = 48;
inline constexpr std::size_t kDigest1Size = 20;
using Digest384 = std::array<std::uint8_t, kDigest384Size>;
using Digest1 = std::array<std::uint8_t, kDigest1Size>;

// SHA-384 (FIPS 180-4) of `data`: what ES384 and the P-384 certificates of Apple's chain are signed over.
Digest384 sha384(ByteView data);

// SHA-1 (FIPS 180-4) of `data`. BROKEN for collisions: it is here only because Google Play signs purchases with
// SHA1withRSA, and `pubkey.h` refuses it for certificates. Never use it to make something new.
Digest1 sha1(ByteView data);

// ---- Signatures: Ed25519 (RFC 8032, 5.1), verifying only -------------------------------------------------------------
//
// WHAT IT GIVES: `ed25519_verify` says whether `signature` was made over exactly `message` by the holder of the private
// key that belongs to `publicKey`. A program that carries a public key (a release checker, a pack loader, a mod manager)
// can trust anything signed with the matching private key and nothing else: one changed bit of the message, the signature
// or the key makes it fail. The public key is not secret and may be compiled into code and docs (hex text, below).
//
// WHAT IT DOES NOT GIVE: this header only verifies: a game carries no release key and signs no files. Making keys and
// signatures is `fa_tooling` (the `crypto.keygen` and `crypto.sign_file` commands); the one signer inside a game is the
// server of the real-time transport (fa/platform/net/udp_transport.h), with a server key of its own. A signature proves who signed, not that the
// signed thing is current (an old signed file still verifies: put a version or a date inside what is signed) and not that
// the key is still trusted (there is no revocation: ship the next key beside the current one, `verify_detached` takes a
// list). Whoever has the private key can sign anything; losing it is the end of that key.
//
// THE RULES (strict: a signature that passes is one a careful signer made):
//  - S, the second half of the signature, must be below the group order L (a signature with S + L is a different byte
//    string for the same signature, so it is refused: no malleability).
//  - The public key and R, the first half of the signature, must be canonical encodings of points on the curve: the y
//    coordinate below 2^255 - 19, an x that exists, and the sign bit not set for x = 0.
//  - The public key and R must not be of small order (the eight points of order 1, 2, 4 and 8, where a signature can be
//    forged for any message without the private key): [8]P is not the identity. Points that merely have a small component
//    in their order (mixed order) are accepted, which is what RFC 8032 and libsodium accept.
//  - The check is the cofactorless one of RFC 8032, 5.1.7: [S]B = R + [k]A with k = SHA-512(R || A || message) mod L,
//    judged on the encodings, so the signature that fails by a hair fails.
// Pure Ed25519 only: not Ed25519ph, not Ed25519ctx. Verification takes variable time (everything it reads is public).

inline constexpr std::size_t kEd25519PublicKeySize = 32;
inline constexpr std::size_t kEd25519SignatureSize = 64;
inline constexpr std::size_t kEd25519SeedSize = 32;  // a private key: 32 secret random bytes

using Ed25519PublicKey = std::array<std::uint8_t, kEd25519PublicKeySize>;
using Ed25519Signature = std::array<std::uint8_t, kEd25519SignatureSize>;
using Ed25519Seed = std::array<std::uint8_t, kEd25519SeedSize>;

// Why a verification failed (Ok when it did not).
enum class VerifyStatus {
    Ok,
    SignatureScalarTooBig,  // S >= L
    PublicKeyInvalid,       // not a canonical encoding of a point of the curve
    PublicKeySmallOrder,    // a point of order 1, 2, 4 or 8
    SignatureRInvalid,      // R is not a canonical encoding of a point of the curve
    SignatureRSmallOrder,   // R is a point of order 1, 2, 4 or 8
    Mismatch,               // all well formed, but [S]B != R + [k]A: wrong key, changed message or changed signature
};
// One sentence for a status that teaches what is wrong and what to do ("the signature does not match this key and this
// message: the file was changed, or it was signed with another key").
const char* verify_status_text(VerifyStatus status);

// The verification with its reason.
VerifyStatus ed25519_check(const Ed25519PublicKey& publicKey, ByteView message, const Ed25519Signature& signature);
// `ed25519_check(...) == VerifyStatus::Ok`.
bool ed25519_verify(const Ed25519PublicKey& publicKey, ByteView message, const Ed25519Signature& signature);

// ---- Key ids, public key text -----------------------------------------------------------------------------------------

inline constexpr std::size_t kKeyIdSize = 8;
using KeyId = std::array<std::uint8_t, kKeyIdSize>;

// The id of a public key: the first 8 bytes of SHA-256 of its 32 bytes. It is what a signature file carries, so a binary
// with a current and a next key picks the right one without trying both (and an error can name the key a file wants).
// It is a label, not a security check: only the signature decides.
KeyId key_id_of(const Ed25519PublicKey& publicKey);

// Lower-case hex, two characters per byte: the text form of a public key (64 characters) or a key id (16), for source
// code, docs and config files. Input of the parsers is case-insensitive; surrounding white space is ignored.
std::string hex_encode(ByteView bytes);
Result<Ed25519PublicKey> public_key_from_hex(std::string_view text);
Result<KeyId> key_id_from_hex(std::string_view text);

// ---- Detached signature files: the file format ------------------------------------------------------------------------
//
//   offset  size  field
//        0     4  magic "FASG"
//        4     1  format version (1)
//        5     1  algorithm (1 = Ed25519, pure)
//        6     8  key id (key_id_of: the first 8 bytes of SHA-256 of the signer's public key)
//       14    64  the signature (Ed25519: R || S)
//
// 78 bytes, nothing after them. `<file>.sig` next to the file it signs is the convention. The file is not secret and is
// not signed itself: the signature covers the message only (the key id and the header just say which key to try, so
// changing them can only make a good signature fail to verify, never make a bad one pass).

inline constexpr std::size_t kSignatureFileSize = 78;
inline constexpr std::uint8_t kSignatureFileVersion = 1;
inline constexpr std::uint8_t kSignatureAlgorithmEd25519 = 1;

struct SignatureFile {
    std::uint8_t version = kSignatureFileVersion;
    std::uint8_t algorithm = kSignatureAlgorithmEd25519;
    KeyId keyId{};
    Ed25519Signature signature{};
};

// The 78 bytes of the file for a signature made by the key `keyId` names.
Bytes encode_signature_file(const KeyId& keyId, const Ed25519Signature& signature);

// Reads a signature file. Errors say what is wrong: not a signature file (wrong magic), a version or an algorithm this
// engine does not know (a file from a newer version), truncated, or bytes after the end.
Result<SignatureFile> parse_signature_file(ByteView bytes);

// True when `bytes` starts with the signature-file magic. It does not check anything else.
bool is_signature_file(ByteView bytes);

// Verifies `message` against the signature file `fileBytes`: parses it, picks the key of `publicKeys` whose id the file
// names (several may share an id; every one of them is tried), and verifies. Returns the index in `publicKeys` of the key
// that verified. Errors: the file is malformed; no key has the file's id (the message names the id the file wants and the
// ids it has: the file was signed by a key this program does not know, or by a newer one); the signature does not verify
// (with the reason of `verify_status_text`).
Result<std::size_t> verify_detached(std::span<const Ed25519PublicKey> publicKeys, ByteView message, ByteView fileBytes);

}  // namespace fa::crypto
