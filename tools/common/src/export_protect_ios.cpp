// export.protect of an iOS release export: the content of the player slot, written to player_slot.bin for the build of
// the app (platforms/common/patch_player_slot.cmake). Xcode links the player after the export, so the export cannot
// patch it as it does a desktop player; it hands the slot's bytes to the build instead.
#include <algorithm>
#include <array>
#include <cstdint>
#include <functional>
#include <system_error>
#include <span>
#include <string>
#include <vector>

#include "export_internal.h"
#include "fa/core/player_slot.h"
#include "fa/tooling/player_slot_patch.h"

namespace fa::export_detail {

Result<std::vector<std::uint8_t>> ios_player_slot_blob(const ExportProtection& protection) {
    // A slot as an unpatched player holds it (filled with 0xA5, version 1), patched with the game's values by the same
    // function that patches a desktop player: the result is what such a player's slot would read after an export.
    std::vector<std::uint8_t> slot(kPlayerSlotSize, 0xA5);  // the filler of an unpatched slot (player_slot.h)
    const auto marker = player_slot_marker();
    std::copy(marker.begin(), marker.end(), slot.begin());
    slot[kPlayerSlotVersionAt] = static_cast<std::uint8_t>(kPlayerSlotVersion);
    slot[kPlayerSlotFlagsAt] =
        0;  // the patch keeps the other bits of the byte: start from none, so that the byte is exactly the flags
    PlayerSlotValues values;
    if (protection.encrypt) values.packKey = protection.keys.packKey;
    if (protection.sign) values.publicKey = protection.keys.signing.publicKey;
    values.storageSecret = protection.storageSecret;
    if (auto r = patch_player_slot_bytes(slot, values, "player_slot.bin"); !r.ok())
        return err("export: cannot build the player slot of the game's keys: " + r.error().message, r.error().hint);
    // The marker, version, flags, mask, masked pack key and public key; the reserved bytes only when the storage secret is
    // there (its field), and then up to the end of that field.
    slot.resize(protection.storageSecret ? kIosPlayerSlotBlobSizeWithSecret : kIosPlayerSlotBlobSize);
    return slot;
}

Result<void> check_ios_player_slot(const stdfs::path& dir, const std::string& slice) {
    // The slot is data of fa_core (engine/core/src/player_slot.cpp), so it sits in libfa_core.a, not in the player's own
    // archive: look at every archive of the slice and require exactly one that holds it.
    const std::string where = "the prebuilt iOS player libraries of " + slice + " (" + generic(dir) + ")";
    const std::string fix =
        "Install the players of this FactorIA version with `factoria setup players` (or use the mobile/ folder of the "
        "FactorIA download that matches this factoria with --mobile-dir), or compile the engine from this checkout "
        "(--engine-root <checkout>). Without a player slot of this version the app cannot open its game.pak.";
    std::vector<stdfs::path> libs;
    std::error_code ec;
    for (stdfs::directory_iterator it(dir, ec), end; !ec && it != end; it.increment(ec))
        if (it->path().extension() == ".a" && it->is_regular_file(ec)) libs.push_back(it->path());
    std::sort(libs.begin(), libs.end());
    const auto marker = player_slot_marker();
    std::vector<stdfs::path> holders;
    for (const stdfs::path& lib : libs) {
        const auto data = read_file(lib);
        if (!data) return err("export: export.protect: cannot read " + generic(lib) + " (" + slice + ")", fix);
        const std::span<const std::uint8_t> bytes(reinterpret_cast<const std::uint8_t*>(data->data()), data->size());
        const std::boyer_moore_horspool_searcher searcher(marker.begin(), marker.end());
        if (std::search(bytes.begin(), bytes.end(), searcher) == bytes.end()) continue;  // not the archive of fa_core
        holders.push_back(lib);
        const std::string what = "the prebuilt iOS player library " + generic(lib);
        auto slots = find_player_slots(bytes, generic(lib));  // one slot per slice of a universal file
        if (!slots.ok()) return err("export: export.protect: " + slots.error().message, fix);
        for (const std::size_t at : *slots) {
            const std::uint8_t version = bytes[at + kPlayerSlotVersionAt];
            // After the version byte an untouched slot holds the filler, except its flags byte, which is 0 (no key).
            bool unpatched = true;
            for (std::size_t i = kPlayerSlotVersionAt + 1; i < kPlayerSlotSize; ++i)
                if (bytes[at + i] != (i == kPlayerSlotFlagsAt ? 0x00 : 0xA5)) unpatched = false;
            if (version != kPlayerSlotVersion)
                return err("export: export.protect: the player slot of " + what + " has version " +
                               std::to_string(version) + ", this factoria writes version " +
                               std::to_string(kPlayerSlotVersion) + ": the library is of another FactorIA version",
                           fix);
            if (!unpatched)
                return err("export: export.protect: the player slot of " + what +
                               " is not the empty slot of a new build: something already wrote keys or other bytes "
                               "into it",
                           fix);
        }
    }
    if (holders.empty())
        return err("export: export.protect: none of " + where +
                       " has a FactorIA player slot (libfa_core.a of a build "
                       "before 0.43 has none): the app could not open its game.pak",
                   fix);
    if (holders.size() > 1)
        return err("export: export.protect: " + std::to_string(holders.size()) + " of " + where +
                       " have a player slot (" + generic(holders[0].filename()) + ", " +
                       generic(holders[1].filename()) + (holders.size() > 2 ? ", ..." : "") +
                       "), the build would patch only one of them",
                   fix);
    return {};
}

}  // namespace fa::export_detail
