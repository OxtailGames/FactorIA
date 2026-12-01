// The save slots behind `storage.*` (engine/script/src/script_storage.h): decode of a key file, plain, compressed (zlib) and
// encrypted, with and without key material. The file is whatever a player (or another program) left in the storage folder.
//
// Input: byte 0 bit 0 = key material given, bit 1 = `compress` in the encode/decode round trip (the decode of the input
// itself does not depend on it).
#include <cstddef>
#include <cstdint>
#include <optional>
#include <string>

#include "fuzz_support.h"
#include "script_storage.h"

extern "C" int LLVMFuzzerTestOneInput(const std::uint8_t* data, std::size_t size) {
    static const bool once = (fa::fuzz::quiet(), true);
    (void)once;
    static const fa::storage_files::KeyMaterial material{"a long enough secret for the fuzz target 0123456789",
                                                         "fuzz.game"};
    if (size == 0) return 0;
    const std::string text(reinterpret_cast<const char*>(data) + 1, size - 1);
    fa::storage_files::Decoded out;
    std::string problem;
    const bool withKey = (data[0] & 1) != 0;
    const bool ok = fa::storage_files::decode(text, out, problem, withKey ? &material : nullptr);
    if (!ok && problem.empty()) fa::fuzz::fail("decode failed without saying why");
    if (ok && out.key.empty()) fa::fuzz::fail("decode succeeded with an empty key");

    // What the engine writes must read back whatever the key and value are (the value is JSON text from the input when it
    // parses, else a string).
    std::string valueText = fa::Json(text).dump(-1, ' ', false, fa::Json::error_handler_t::replace);
    if (auto parsed = fa::parse_json(text); parsed)
        valueText = parsed->dump(-1, ' ', false, fa::Json::error_handler_t::replace);
    // A value too deep to save is refused (storage.set throws): the property is that nothing is written that cannot be read.
    if (!fa::storage_files::too_deep_problem("slot1", valueText).empty()) {
        if (fa::storage_files::encode("slot1", valueText, false, nullptr))
            fa::fuzz::fail("encode wrote a value that is too deep");
        return 0;
    }
    const bool compress = (data[0] & 2) != 0;
    std::optional<fa::crypto::Key> sealKey;
    if (withKey) {
        if (auto k = fa::storage_files::derive_key(material, "slot1")) sealKey = *k;
    }
    auto file = fa::storage_files::encode("slot1", valueText, compress, sealKey ? &*sealKey : nullptr);
    if (!file) fa::fuzz::fail("encode failed");
    fa::storage_files::Decoded back;
    std::string why;
    if (!fa::storage_files::decode(*file, back, why, withKey ? &material : nullptr))
        fa::fuzz::fail("a file that encode wrote does not decode");
    return 0;
}
