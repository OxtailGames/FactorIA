// Puts the keys of a game into the player slot of a player executable (engine/core/include/fa/core/player_slot.h) and reads
// them back. The functions work on BYTES, so the same one serves a Windows .exe, a Mach-O, an ELF, the libfactoria_player.so
// an export took out of an APK, and a .wasm: the slot is plain initialised data, stored raw in each of them (for a .wasm that is by
// design: the unpatched slot has no run of zero bytes, which an optimiser would split a data segment at; not yet checked on a
// real Web build).
//
// ORDER. Patching changes the file, which breaks its code signature (a macOS ad-hoc or Developer ID signature, a Windows
// Authenticode signature, an APK signature): patch FIRST, sign afterwards. A signed file patched afterwards fails its own check;
// on macOS arm64 the kernel refuses to start it.
//
// A universal macOS player (a fat Mach-O, 0xCAFEBABE or 0xCAFEBABF) holds one slot per slice: patch_player_slot patches every slice
// (each with its own random mask) and read_player_slot reads them all and requires that they agree.
//
// A player that has no slot (built before this version) or has more than one is refused with an error that names the file:
// zero markers mean the file is no player of this version, two or more mean something else carries a copy of the slot too (a
// program that bundles a player, a file patched by another tool).
#pragma once

#include <cstddef>
#include <cstdint>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/crypto.h"
#include "fa/core/player_slot.h"
#include "fa/core/types.h"

namespace fa {

// What to write. A value that is not given is cleared: the slot then says "none" for it (the flag), so a patch always leaves
// the slot as exactly this describes, whatever it held before. The 7 reserved bytes after the storage secret field are left as found.
struct PlayerSlotValues {
    std::optional<crypto::Key> packKey;                 // the key the game's pack is encrypted with
    std::optional<crypto::Ed25519PublicKey> publicKey;  // the key that signs the game's packs (public)
    // storage.encryptionSecret, 1 to kPlayerSlotStorageSecretMax bytes (patch_player_slot_bytes refuses another length).
    // The player then reads it from the slot instead of the packed factoria.json.
    std::optional<std::string> storageSecret;
};

// What a slot holds, without the secret: the pack key shows only as the SHA-256 of the key (64 hex characters), which tells
// two keys apart and reveals nothing of either.
struct PlayerSlotInfo {
    std::size_t offset = 0;  // where the marker is in the file (of the first slice in a universal Mach-O)
    std::size_t slices =
        1;  // 1, or the number of slices of a universal Mach-O (each has its own slot; they must agree)
    std::uint32_t version = 0;
    bool hasPackKey = false;
    std::string packKeySha256;  // hex of the SHA-256 of the unmasked pack key; "" when there is none
    bool hasPublicKey = false;
    std::string publicKeyHex;  // 64 lower-case hex characters; "" when there is none
    std::string keyIdHex;      // crypto::key_id_of(publicKey) as 16 hex characters; "" when there is none
    bool hasStorageSecret = false;
    std::size_t storageSecretLength = 0;  // bytes; the secret itself is never returned
    std::string storageSecretSha256;      // hex of the SHA-256 of the secret; "" when there is none
};

// The offset of the slot's marker in `bytes`. An Error when there is none, more than one, or fewer than kPlayerSlotSize bytes
// follow it. `what` names the file in the error ("game.exe").
Result<std::size_t> find_player_slot(std::span<const std::uint8_t> bytes, std::string_view what);

// Every slot of the file: one offset, or, for a universal (fat) Mach-O (`factoria setup players` installs one on macOS: x86_64 and
// arm64 in one file), one per slice, in the order of the fat header. A universal file must hold exactly one marker in each slice
// and none outside the slices; every other file exactly one in all. find_player_slot gives an Error for a file with several.
Result<std::vector<std::size_t>> find_player_slots(std::span<const std::uint8_t> bytes, std::string_view what);

// Writes `values` into the slot of `bytes`, in place. The marker is found first: nothing changes when it is not found exactly once.
Result<void> patch_player_slot_bytes(std::span<std::uint8_t> bytes, const PlayerSlotValues& values,
                                     std::string_view what);

// patch_player_slot_bytes on a file (UTF-8 path), written the safe way: a temporary file in the same folder, then an atomic
// replace (fs::replace_file: it waits for a reader that holds the file for a moment on Windows), so a failure leaves the
// original file whole. The permissions are kept (the executable bit of a Unix player, a read-only flag: a read-only file is
// replaced all the same, as the folder decides on POSIX and the flag is lifted for the swap on Windows, then put back).
// The file's other attributes (extended attributes, ACLs other than the permission bits) are not carried over, and a code
// signature does not survive: see the note at the top.
Result<void> patch_player_slot(const std::string& path, const PlayerSlotValues& values);

// What the slot holds. Never returns or prints a key.
Result<PlayerSlotInfo> read_player_slot_bytes(std::span<const std::uint8_t> bytes, std::string_view what);
Result<PlayerSlotInfo> read_player_slot(const std::string& path);

}  // namespace fa
