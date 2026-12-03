// The player slot: a reserved block of 256 bytes inside every player executable that `factoria export --release` patches with
// the keys of the game (docs/design/ARCHITECTURE_FILES.md, "The player slot").
//
//   The slot is an ordinary initialised object of the player (a Windows .exe, a Mach-O, an ELF, the .so of an APK, a .wasm).
//   Its first 16 bytes are a fixed marker that no other data in a player has. The export finds the marker in the bytes of
//   the copy of the player it ships (tools: fa::patch_player_slot, tooling/player_slot_patch.h) and writes the values over the
//   slot; the player reads them back with the accessors below.
//
//   offset  size  field
//        0    16  marker (unique; see "One copy" below)
//       16     1  version (1). A later version only ADDS fields inside `reserved`: the fields below keep their offsets and
//                 meaning, so a patcher or a player that knows version 1 reads any later slot correctly. A field added
//                 there is announced by a flag bit (the storage secret, bit 2, is one: version 1 still); the version
//                 changes only when a field that exists now changes its meaning.
//       17     3  not used (the patcher leaves them as they are)
//       20     1  flags: bit 0 = a pack key is present, bit 1 = a pack-signing public key is present, bit 2 = a storage
//                 secret is present (other bits: later)
//       21     3  not used
//       24    32  mask: random bytes, new on every patch
//       56    32  the pack key XOR the mask
//       88    32  the Ed25519 public key that signs the game's packs (public: not masked)
//      120   136  reserved for later fields. The first 129 bytes hold the STORAGE SECRET when flag bit 2 is set: one length
//                 byte (1 to 128), then that many bytes of storage.encryptionSecret XOR a keystream of the mask (block i =
//                 SHA-256("factoria.slot.storage-secret" || mask || i), i = 0, 1, 2, 3 as one byte), then filler. The 7
//                 bytes after (249..255) are for later fields; the patcher keeps what it finds in them.
//
// THE MASK IS OBFUSCATION, NOT PROTECTION. It stops `strings`, a hex editor and a script that greps the executable for 32
// random-looking bytes from finding the pack key; it does not stop anyone who runs the game under a debugger or reads its
// memory, since the player has to unmask the key to open the pack. A pack key protects the files of the game against being
// copied out of the pack at a glance, not against a determined player.
//
// ONE COPY. The marker exists exactly once in any binary that links the slot: as the first bytes of the slot's own initialiser
// (player_slot.cpp), never as a second literal. The code that recognises a slot reads the flags and the version, not the marker;
// the only caller that needs the marker's bytes (the patcher, in a developer tool) takes them from the slot's own copy
// (player_slot_marker()). The unpatched slot holds one zero byte, its flags (no key); everything else is the filler 0xA5 (a
// Web build's optimiser splits a data segment at long runs of zeros, and the patcher needs the slot in one piece; that is
// also why version and flags are one byte each), so a field that was never patched reads as a filler pattern and the
// flags say it is empty.
#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <optional>
#include <span>
#include <string>

#include "fa/core/crypto.h"

namespace fa {

inline constexpr std::size_t kPlayerSlotSize = 256;
inline constexpr std::size_t kPlayerSlotMarkerSize = 16;
inline constexpr std::uint32_t kPlayerSlotVersion = 1;  // the layout this build reads and writes

inline constexpr std::uint32_t kPlayerSlotHasPackKey = 1u << 0;
inline constexpr std::uint32_t kPlayerSlotHasPublicKey = 1u << 1;
inline constexpr std::uint32_t kPlayerSlotHasStorageSecret = 1u << 2;

// Where each field starts (see the table above).
inline constexpr std::size_t kPlayerSlotVersionAt = 16;
inline constexpr std::size_t kPlayerSlotFlagsAt = 20;
inline constexpr std::size_t kPlayerSlotMaskAt = 24;
inline constexpr std::size_t kPlayerSlotMaskedPackKeyAt = 56;
inline constexpr std::size_t kPlayerSlotPublicKeyAt = 88;
// The storage secret field: a length byte, then the masked bytes (so 1 + kPlayerSlotStorageSecretMax bytes in all).
inline constexpr std::size_t kPlayerSlotStorageSecretAt = 120;
inline constexpr std::size_t kPlayerSlotStorageSecretMax = 128;
inline constexpr std::size_t kPlayerSlotReservedAt =
    kPlayerSlotStorageSecretAt + 1 + kPlayerSlotStorageSecretMax;  // 249

// The fields of a slot as they sit in the bytes.
struct PlayerSlotFields {
    std::uint32_t version = 0;
    std::uint32_t flags = 0;
    crypto::Key mask{};
    crypto::Key maskedPackKey{};
    crypto::Ed25519PublicKey publicKey{};
    std::uint32_t storageSecretLength = 0;  // the length byte as found (meaningful when the flag is set)
    std::array<std::uint8_t, kPlayerSlotStorageSecretMax> maskedStorageSecret{};
};

// Reads the fields of the first kPlayerSlotSize bytes of `slot`. Empty when there are fewer, or when the version is 0 (not a
// slot). The marker is not checked: the caller found it.
std::optional<PlayerSlotFields> player_slot_parse(std::span<const std::uint8_t> slot);

// The pack key of parsed fields: maskedPackKey XOR mask, when the flag says there is one.
std::optional<crypto::Key> player_slot_unmask_pack_key(const PlayerSlotFields& fields);

// The storage secret of parsed fields (unmasked), when the flag says there is one and the length is 1..128. A slot that
// claims a secret with another length is damaged and reads as none.
std::optional<std::string> player_slot_unmask_storage_secret(const PlayerSlotFields& fields);

// XORs `data` with the keystream of `mask` (the same call masks and unmasks). The patcher and the reader share it so that
// the keystream exists once.
void player_slot_xor_storage_secret(const crypto::Key& mask, std::uint8_t* data, std::size_t size);

// ---- The slot of THIS binary (what the player calls) ----------------------------------------------------------------

// The fields of this program's own slot, read through volatile memory so that no optimiser folds the unpatched values into
// the code. Empty only when the slot is damaged (version 0).
std::optional<PlayerSlotFields> player_slot_fields();

// The pack key the export put in this program, unmasked into a new array the caller wipes (crypto::secure_zero) after use.
// Empty when the program was not exported with one (an unpatched player, the editor, a debug build run from the repo).
std::optional<crypto::Key> player_slot_pack_key();

// The storage secret (`storage.encryptionSecret`) the export put in this program, so that it need not travel in the
// packed factoria.json. Empty when the program was not exported with one. A copy the caller may wipe.
std::optional<std::string> player_slot_storage_secret();

// The public key packs are signed with, when the export put one in this program.
std::optional<crypto::Ed25519PublicKey> player_slot_public_key();

// The marker's 16 bytes, copied from this program's own slot. For the patcher of a developer tool, which links the slot too
// and so needs no second literal; a player never calls it.
std::array<std::uint8_t, kPlayerSlotMarkerSize> player_slot_marker();

}  // namespace fa
