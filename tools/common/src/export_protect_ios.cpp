// export.protect of an iOS release export: the content of the player slot, written to player_slot.bin for the build of the app
// (platforms/common/patch_player_slot.cmake). Xcode links the player after the export, so the export cannot patch it as it
// does a desktop player; it hands the slot's bytes to the build instead.
#include <algorithm>
#include <array>
#include <cstdint>
#include <vector>

#include "export_internal.h"
#include "fa/core/player_slot.h"
#include "fa/tooling/player_slot_patch.h"

namespace fa::export_detail {

Result<std::vector<std::uint8_t>> ios_player_slot_blob(const ExportProtection& protection) {
    // A slot as an unpatched player holds it (filled with 0xA5, version 1), patched with the game's values by the same function
    // that patches a desktop player: the result is what such a player's slot would read after an export.
    std::vector<std::uint8_t> slot(kPlayerSlotSize, 0xA5);  // the filler of an unpatched slot (player_slot.h)
    const auto marker = player_slot_marker();
    std::copy(marker.begin(), marker.end(), slot.begin());
    slot[kPlayerSlotVersionAt] = static_cast<std::uint8_t>(kPlayerSlotVersion);
    slot[kPlayerSlotFlagsAt] =
        0;  // the patch keeps the other bits of the byte: start from none, so that the byte is exactly the flags
    PlayerSlotValues values;
    if (protection.encrypt) values.packKey = protection.keys.packKey;
    if (protection.sign) values.publicKey = protection.keys.signing.publicKey;
    if (auto r = patch_player_slot_bytes(slot, values, "player_slot.bin"); !r.ok())
        return err("export: cannot build the player slot of the game's keys: " + r.error().message, r.error().hint);
    slot.resize(
        kIosPlayerSlotBlobSize);  // the marker, version, flags, mask, masked pack key and public key; no reserved bytes
    return slot;
}

}  // namespace fa::export_detail
