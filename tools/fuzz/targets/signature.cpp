// The two readers of untrusted signature bytes: parse_signature_file (a detached "FASG" file) and ed25519_check /
// verify_detached (a public key, a signature and a message, whatever they hold). Every byte string is an answer or an error,
// never a crash, a hang or a read past the end.
//
// The input is read three ways: as a whole signature file; as `public key (32) | signature (64) | message` (a signature
// that is rejected for being malformed does not tell much, so a few bytes of the input also form a file that names the
// key, which sends the check past the key id and into the arithmetic); and as the file itself with the first 32 bytes
// as the key.
#include <array>
#include <cstddef>
#include <cstdint>
#include <cstring>
#include <span>

#include "fa/core/crypto.h"
#include "fuzz_support.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    using namespace fa::crypto;
    const ByteView all(data, size);

    // 1. The bytes as a signature file.
    auto parsed = parse_signature_file(all);
    if (parsed) {
        const Bytes again = encode_signature_file(parsed->keyId, parsed->signature);
        if (again.size() != size || (size > 0 && std::memcmp(again.data(), data, size) != 0))
            fa::fuzz::fail("a signature file that parses does not encode back to the same bytes");
        if (!is_signature_file(all))
            fa::fuzz::fail("a signature file that parses is not recognised by is_signature_file");
    }

    // 2. public key | signature | message.
    Ed25519PublicKey key{};
    Ed25519Signature sig{};
    ByteView message;
    if (size >= key.size() + sig.size()) {
        std::memcpy(key.data(), data, key.size());
        std::memcpy(sig.data(), data + key.size(), sig.size());
        message = all.subspan(key.size() + sig.size());
        const VerifyStatus status = ed25519_check(key, message, sig);
        if ((status == VerifyStatus::Ok) != ed25519_verify(key, message, sig))
            fa::fuzz::fail("ed25519_verify and ed25519_check disagree");
        (void)verify_status_text(status);

        // The same signature in a file that names the key: verify_detached goes on to the arithmetic.
        const Bytes file = encode_signature_file(key_id_of(key), sig);
        const Ed25519PublicKey keys[2] = {Ed25519PublicKey{}, key};
        auto found = verify_detached(keys, message, file);
        if (found.ok() != (status == VerifyStatus::Ok)) fa::fuzz::fail("verify_detached and ed25519_check disagree");
        if (found.ok() && *found != 1) fa::fuzz::fail("verify_detached named a key that did not verify");
    }

    // 3. The input as the file, its first 32 bytes as the key.
    if (size >= key.size()) {
        std::memcpy(key.data(), data, key.size());
        const Ed25519PublicKey keys[1] = {key};
        (void)verify_detached(keys, all.subspan(key.size()), all);
        (void)verify_detached(std::span<const Ed25519PublicKey>(), all, all);
    }
    (void)public_key_from_hex(std::string_view(reinterpret_cast<const char*>(data), size));
    (void)key_id_from_hex(std::string_view(reinterpret_cast<const char*>(data), size));
    return 0;
}
