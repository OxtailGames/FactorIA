// Sealed blobs (fa/core/crypto.h): open_blob on bytes that somebody may have written or changed, with a fixed key and the
// associated data the input names, plus the readers of key text. Almost every random blob fails authentication, so the
// target also seals the input's bytes with the same key and opens them again (the round trip must give the bytes back, and a
// changed byte must be refused), which sends the decoder past the tag check.
//
// Input: byte 0 = the length of the associated data (taken from the bytes that follow), then the associated data, then the
// blob (and the data to seal).
#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <cstring>
#include <string>

#include "fa/core/crypto.h"
#include "fuzz_support.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    using namespace fa::crypto;
    static const Key key = key_from_secret("fuzz secret for the sealed blob target", "fuzz");

    (void)public_key_from_hex(fa::fuzz::as_text(data, size));
    (void)key_id_from_hex(fa::fuzz::as_text(data, size));
    if (size == 0) return 0;
    const std::size_t aadLen = std::min<std::size_t>(data[0], size - 1);
    const ByteView aad(data + 1, aadLen);
    const std::string_view rest = fa::fuzz::as_text(data + 1 + aadLen, size - 1 - aadLen);

    (void)is_sealed_blob(rest);
    (void)open_blob(key, aad, rest);

    auto sealed = seal_blob(key, aad, as_bytes(rest));
    if (!sealed) fa::fuzz::fail("seal_blob refused a small input");
    auto opened = open_blob(key, aad, *sealed);
    if (!opened) fa::fuzz::fail("a blob that was just sealed does not open");
    if (opened->size() != rest.size() || (!rest.empty() && std::memcmp(opened->data(), rest.data(), rest.size()) != 0))
        fa::fuzz::fail("open_blob(seal_blob(x)) is not x");
    // A changed byte (chosen by the input) must never open.
    std::string damaged = *sealed;
    damaged[(size * 31 + data[0]) % damaged.size()] ^= 0x40;
    if (open_blob(key, aad, damaged)) fa::fuzz::fail("a blob with a changed byte opened");
    // Other associated data (one byte more) must never open.
    std::string otherAad(reinterpret_cast<const char*>(aad.data()), aad.size());
    otherAad.push_back('x');
    if (open_blob(key, as_bytes(otherAad), *sealed)) fa::fuzz::fail("a blob opened with other associated data");
    return 0;
}
