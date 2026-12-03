#include "fa/core/player_slot.h"

#include <array>
#include <cstring>
#include <tuple>
#include <string>

// The slot is data that nothing in the program writes and the optimiser would like to fold, drop or merge:
//  - it is NOT const (a const object may sit in a read-only section and be folded), and every read goes through volatile;
//  - `used` keeps the compiler from dropping it, `retain` keeps a linker's --gc-sections from dropping it, and MSVC gets a
//    /include for the same; the accessors below refer to it, and the player calls them from main(), so the object file is
//    pulled in from the static library and its data section is referenced;
//  - the unpatched content has one zero byte, its flags (see player_slot.h), and no second copy of the marker exists:
//    make_unpatched is consteval, so it never becomes code, and the marker is written only into the slot's initialiser.

#if defined(__has_attribute) && !defined(_WIN32)  // PE has no retained sections: GCC for MinGW warns that it ignores it
#if __has_attribute(retain)
#define FA_SLOT_RETAIN __attribute__((retain))
#endif
#endif
#ifndef FA_SLOT_RETAIN
#define FA_SLOT_RETAIN
#endif
#if defined(__GNUC__) || defined(__clang__)
#define FA_SLOT_KEEP __attribute__((used)) FA_SLOT_RETAIN
#else
#define FA_SLOT_KEEP
#endif

namespace {

struct SlotStorage {
    alignas(16) std::uint8_t bytes[fa::kPlayerSlotSize];
};

consteval SlotStorage make_unpatched() {
    SlotStorage s{};
    for (std::size_t i = 0; i < fa::kPlayerSlotSize; ++i) s.bytes[i] = 0xA5;
    constexpr std::uint8_t marker[fa::kPlayerSlotMarkerSize] = {0x94, 0x3b, 0x56, 0x2c, 0x9f, 0x76, 0x63, 0x8c,
                                                                0x0d, 0xe3, 0x3d, 0x07, 0x27, 0xdb, 0xf4, 0x9d};
    for (std::size_t i = 0; i < fa::kPlayerSlotMarkerSize; ++i) s.bytes[i] = marker[i];
    s.bytes[fa::kPlayerSlotVersionAt] = static_cast<std::uint8_t>(fa::kPlayerSlotVersion);
    s.bytes[fa::kPlayerSlotFlagsAt] = 0;  // no key present: the one zero byte of the slot
    return s;
}

}  // namespace

// C linkage: a fixed name for MSVC's /include below (the symbol of a namespaced variable is mangled).
// A GCC whose target or assembler has no retained sections (the Steam Runtime sniper SDK) says it ignores `retain`; the
// accessors below keep the slot anyway, so that warning is silenced here only.
#if defined(__GNUC__) && !defined(__clang__)
#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wattributes"
#endif
extern "C" {
FA_SLOT_KEEP SlotStorage fa_player_slot_data = make_unpatched();
}
#if defined(__GNUC__) && !defined(__clang__)
#pragma GCC diagnostic pop
#endif

#if defined(_MSC_VER)
#if defined(_M_IX86)
#pragma comment(linker, "/include:_fa_player_slot_data")
#else
#pragma comment(linker, "/include:fa_player_slot_data")
#endif
#endif

namespace fa {

namespace {

std::array<std::uint8_t, kPlayerSlotSize> snapshot() {
    std::array<std::uint8_t, kPlayerSlotSize> out{};
    const volatile std::uint8_t* p = fa_player_slot_data.bytes;
    for (std::size_t i = 0; i < out.size(); ++i) out[i] = p[i];
    return out;
}

}  // namespace

std::optional<PlayerSlotFields> player_slot_parse(std::span<const std::uint8_t> slot) {
    if (slot.size() < kPlayerSlotSize) return std::nullopt;
    PlayerSlotFields f;
    f.version = slot[kPlayerSlotVersionAt];
    if (f.version == 0) return std::nullopt;
    f.flags = slot[kPlayerSlotFlagsAt];
    std::memcpy(f.mask.data(), slot.data() + kPlayerSlotMaskAt, f.mask.size());
    std::memcpy(f.maskedPackKey.data(), slot.data() + kPlayerSlotMaskedPackKeyAt, f.maskedPackKey.size());
    std::memcpy(f.publicKey.data(), slot.data() + kPlayerSlotPublicKeyAt, f.publicKey.size());
    f.storageSecretLength = slot[kPlayerSlotStorageSecretAt];
    std::memcpy(f.maskedStorageSecret.data(), slot.data() + kPlayerSlotStorageSecretAt + 1,
                f.maskedStorageSecret.size());
    return f;
}

std::optional<crypto::Key> player_slot_unmask_pack_key(const PlayerSlotFields& fields) {
    if ((fields.flags & kPlayerSlotHasPackKey) == 0) return std::nullopt;
    crypto::Key key{};
    for (std::size_t i = 0; i < key.size(); ++i) key[i] = fields.maskedPackKey[i] ^ fields.mask[i];
    return key;
}

void player_slot_xor_storage_secret(const crypto::Key& mask, std::uint8_t* data, std::size_t size) {
    static constexpr char kLabel[] = "factoria.slot.storage-secret";
    for (std::size_t block = 0; block * crypto::kDigestSize < size; ++block) {
        // A fixed array, not a vector (GCC 13's -Wstringop-overflow misreads the vector's growth here).
        constexpr std::size_t kLabelSize = sizeof kLabel - 1;
        std::array<std::uint8_t, kLabelSize + std::tuple_size_v<crypto::Key> + 1> input{};
        std::memcpy(input.data(), kLabel, kLabelSize);
        std::memcpy(input.data() + kLabelSize, mask.data(), mask.size());
        input.back() = static_cast<std::uint8_t>(block);
        crypto::Digest stream = crypto::sha256(input);
        for (std::size_t i = 0; i < crypto::kDigestSize && block * crypto::kDigestSize + i < size; ++i)
            data[block * crypto::kDigestSize + i] ^= stream[i];
        crypto::secure_zero(stream);
        crypto::secure_zero(input.data(), input.size());
    }
}

std::optional<std::string> player_slot_unmask_storage_secret(const PlayerSlotFields& fields) {
    if ((fields.flags & kPlayerSlotHasStorageSecret) == 0) return std::nullopt;
    const std::size_t n = fields.storageSecretLength;
    if (n == 0 || n > kPlayerSlotStorageSecretMax) return std::nullopt;
    std::array<std::uint8_t, kPlayerSlotStorageSecretMax> bytes = fields.maskedStorageSecret;
    player_slot_xor_storage_secret(fields.mask, bytes.data(), n);
    std::string out(reinterpret_cast<const char*>(bytes.data()), n);
    crypto::secure_zero(bytes.data(), bytes.size());
    return out;
}

std::optional<PlayerSlotFields> player_slot_fields() {
    auto bytes = snapshot();
    auto fields = player_slot_parse(bytes);
    crypto::secure_zero(bytes.data(), bytes.size());  // the copy holds the masked key and its mask
    return fields;
}

std::optional<crypto::Key> player_slot_pack_key() {
    auto f = player_slot_fields();
    if (!f) return std::nullopt;
    return player_slot_unmask_pack_key(*f);
}

std::optional<std::string> player_slot_storage_secret() {
    auto f = player_slot_fields();
    if (!f) return std::nullopt;
    auto secret = player_slot_unmask_storage_secret(*f);
    crypto::secure_zero(f->maskedStorageSecret.data(), f->maskedStorageSecret.size());
    return secret;
}

std::optional<crypto::Ed25519PublicKey> player_slot_public_key() {
    auto f = player_slot_fields();
    if (!f || (f->flags & kPlayerSlotHasPublicKey) == 0) return std::nullopt;
    return f->publicKey;
}

std::array<std::uint8_t, kPlayerSlotMarkerSize> player_slot_marker() {
    std::array<std::uint8_t, kPlayerSlotMarkerSize> m{};
    const volatile std::uint8_t* p = fa_player_slot_data.bytes;
    for (std::size_t i = 0; i < m.size(); ++i) m[i] = p[i];
    return m;
}

}  // namespace fa
