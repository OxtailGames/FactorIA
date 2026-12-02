#include "fa/tooling/player_slot_patch.h"

#include <algorithm>
#include <cstring>
#include <filesystem>

#include "fa/core/fs.h"

namespace fa {

namespace {

namespace stdfs = std::filesystem;

// A player is some tens of megabytes; a file this large is no player, and it is read whole into memory.
constexpr std::uintmax_t kMaxPlayerBytes = std::uintmax_t(1) << 30;

constexpr std::uint8_t kFiller = 0xA5;  // what the slot holds for a value that is not there (see player_slot.h)

std::string quoted(std::string_view what) { return what.empty() ? std::string("the file") : "'" + std::string(what) + "'"; }

Error no_slot(std::string_view what) {
    return make_error(
        quoted(what) + " has no FactorIA player slot, so the keys of the game cannot be put in it: it is not a player of this "
                       "FactorIA version (players built before 0.43 have no slot), or not a player at all.",
        "Update the players with `factoria setup players` (or rebuild the player from this checkout), then export again.");
}

Error many_slots(std::string_view what, std::size_t count) {
    return make_error(quoted(what) + " holds " + std::to_string(count) +
                          " FactorIA player slots, and exactly one is expected: the keys could go to the wrong one.",
                      "Use a player that FactorIA built or installed (`factoria setup players`), not a file that contains another "
                      "player or was patched by another tool.");
}

}  // namespace

Result<std::size_t> find_player_slot(std::span<const std::uint8_t> bytes, std::string_view what) {
    const auto marker = player_slot_marker();
    std::size_t found = 0, at = 0;
    const std::uint8_t* base = bytes.data();
    const std::size_t n = bytes.size();
    std::size_t from = 0;
    while (from + marker.size() <= n) {
        const void* hit = std::memchr(base + from, marker[0], n - from - marker.size() + 1);
        if (!hit) break;
        const std::size_t i = static_cast<std::size_t>(static_cast<const std::uint8_t*>(hit) - base);
        if (std::memcmp(base + i, marker.data(), marker.size()) == 0) {
            if (found == 0) at = i;
            ++found;
        }
        from = i + 1;
    }
    if (found == 0) return no_slot(what);
    if (found > 1) return many_slots(what, found);
    if (n - at < kPlayerSlotSize)
        return make_error(quoted(what) + " ends inside its player slot (" + std::to_string(n - at) + " of " +
                              std::to_string(kPlayerSlotSize) + " bytes are there): the file is damaged or cut short.",
                          "Download or build the player again.");
    return at;
}

Result<void> patch_player_slot_bytes(std::span<std::uint8_t> bytes, const PlayerSlotValues& values, std::string_view what) {
    auto found = find_player_slot(bytes, what);
    if (!found) return found.error();
    std::uint8_t* slot = bytes.data() + *found;

    // Everything is made before the first byte changes, so a failure of the random source leaves the file as it was.
    crypto::Key mask{};
    if (auto r = crypto::random_bytes(mask); !r) return r.error();
    const std::uint8_t oldVersion = slot[kPlayerSlotVersionAt];
    std::uint8_t flags = static_cast<std::uint8_t>(slot[kPlayerSlotFlagsAt] & ~(kPlayerSlotHasPackKey | kPlayerSlotHasPublicKey));
    std::uint8_t masked[crypto::kKeySize];
    std::memset(masked, kFiller, sizeof masked);
    if (values.packKey) {
        flags |= kPlayerSlotHasPackKey;
        for (std::size_t i = 0; i < sizeof masked; ++i) masked[i] = (*values.packKey)[i] ^ mask[i];
    }
    std::uint8_t publicKey[crypto::kEd25519PublicKeySize];
    std::memset(publicKey, kFiller, sizeof publicKey);
    if (values.publicKey) {
        flags |= kPlayerSlotHasPublicKey;
        std::memcpy(publicKey, values.publicKey->data(), sizeof publicKey);
    }

    slot[kPlayerSlotVersionAt] = std::max<std::uint8_t>(oldVersion, static_cast<std::uint8_t>(kPlayerSlotVersion));
    slot[kPlayerSlotFlagsAt] = flags;
    std::memcpy(slot + kPlayerSlotMaskAt, mask.data(), mask.size());
    std::memcpy(slot + kPlayerSlotMaskedPackKeyAt, masked, sizeof masked);
    std::memcpy(slot + kPlayerSlotPublicKeyAt, publicKey, sizeof publicKey);
    crypto::secure_zero(mask);
    crypto::secure_zero(masked, sizeof masked);
    return {};
}

Result<void> patch_player_slot(const std::string& path, const PlayerSlotValues& values) {
    const stdfs::path p = fs::path_from_utf8(path);
    std::error_code ec;
    const auto status = stdfs::status(p, ec);
    if (ec || !stdfs::is_regular_file(status))
        return make_error("The player '" + path + "' does not exist or is not a file.",
                          "Install the players with `factoria setup players`, or build the player, then export again.");
    const std::uintmax_t size = stdfs::file_size(p, ec);
    if (!ec && size > kMaxPlayerBytes)
        return make_error("The player '" + path + "' is " + std::to_string(size) + " bytes, more than the " +
                              std::to_string(kMaxPlayerBytes) + " a player may have.",
                          "This is not a FactorIA player.");
    auto bytes = fs::read_bytes(path);
    if (!bytes) return bytes.error();
    if (auto r = patch_player_slot_bytes(*bytes, values, path); !r) return r.error();

    // fs::write_bytes: a temporary file next to the player, the permissions of the player (the executable bit) put on it, an
    // atomic replace. A read-only player cannot be replaced on Windows (the flag refuses the swap), so the flag is lifted for
    // the swap and put back; on POSIX the folder decides and the file keeps its mode.
    bool lifted = false;
#if defined(_WIN32)
    if ((status.permissions() & stdfs::perms::owner_write) == stdfs::perms::none) {
        stdfs::permissions(p, stdfs::perms::owner_write, stdfs::perm_options::add, ec);
        lifted = !ec;
    }
#endif
    auto wrote = fs::write_bytes(path, bytes->data(), bytes->size());
    if (lifted) stdfs::permissions(p, stdfs::perms::owner_write, stdfs::perm_options::remove, ec);
    if (!wrote)
        return make_error("Cannot write the keys into the player '" + path + "': " + wrote.error().message,
                          wrote.error().hint);
    return {};
}

Result<PlayerSlotInfo> read_player_slot_bytes(std::span<const std::uint8_t> bytes, std::string_view what) {
    auto found = find_player_slot(bytes, what);
    if (!found) return found.error();
    auto fields = player_slot_parse(bytes.subspan(*found, kPlayerSlotSize));
    if (!fields)
        return make_error(quoted(what) + " has a player slot with version 0, which no FactorIA version writes.",
                          "Download or build the player again.");
    PlayerSlotInfo info;
    info.offset = *found;
    info.version = fields->version;
    if (auto key = player_slot_unmask_pack_key(*fields)) {
        info.hasPackKey = true;
        info.packKeySha256 = crypto::hex_encode(crypto::sha256(*key));
        crypto::secure_zero(*key);
    }
    if (fields->flags & kPlayerSlotHasPublicKey) {
        info.hasPublicKey = true;
        info.publicKeyHex = crypto::hex_encode(fields->publicKey);
        info.keyIdHex = crypto::hex_encode(crypto::key_id_of(fields->publicKey));
    }
    return info;
}

Result<PlayerSlotInfo> read_player_slot(const std::string& path) {
    const stdfs::path p = fs::path_from_utf8(path);
    std::error_code ec;
    if (!stdfs::is_regular_file(p, ec))
        return make_error("The player '" + path + "' does not exist or is not a file.",
                          "Install the players with `factoria setup players`, or build the player.");
    const std::uintmax_t size = stdfs::file_size(p, ec);
    if (!ec && size > kMaxPlayerBytes)
        return make_error("The player '" + path + "' is " + std::to_string(size) + " bytes, more than the " +
                              std::to_string(kMaxPlayerBytes) + " a player may have.",
                          "This is not a FactorIA player.");
    auto bytes = fs::read_bytes(path);
    if (!bytes) return bytes.error();
    return read_player_slot_bytes(*bytes, path);
}

}  // namespace fa
