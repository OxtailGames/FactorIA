#include "fa/tooling/player_slot_patch.h"

#include <algorithm>
#include <cstring>
#include <filesystem>
#include <vector>

#include "fa/core/fs.h"

namespace fa {

namespace {

namespace stdfs = std::filesystem;

// A player is some tens of megabytes; a file this large is no player, and it is read whole into memory.
constexpr std::uintmax_t kMaxPlayerBytes = std::uintmax_t(1) << 30;

constexpr std::uint8_t kFiller = 0xA5;  // what the slot holds for a value that is not there (see player_slot.h)

std::string quoted(std::string_view what) {
    return what.empty() ? std::string("the file") : "'" + std::string(what) + "'";
}

Error no_slot(std::string_view what) {
    return make_error(
        quoted(what) +
            " has no FactorIA player slot, so the keys of the game cannot be put in it: it is not a player of this "
            "FactorIA version (players built before 0.43 have no slot), or not a player at all.",
        "Update the players with `factoria setup players` (or rebuild the player from this checkout), then export "
        "again.");
}

Error many_slots(std::string_view what, std::size_t count) {
    return make_error(
        quoted(what) + " holds " + std::to_string(count) +
            " FactorIA player slots, and exactly one is expected: the keys could go to the wrong one.",
        "Use a player that FactorIA built or installed (`factoria setup players`), not a file that contains another "
        "player or was patched by another tool.");
}

}  // namespace

namespace {

std::uint32_t be32(const std::uint8_t* p) {
    return (std::uint32_t(p[0]) << 24) | (std::uint32_t(p[1]) << 16) | (std::uint32_t(p[2]) << 8) | std::uint32_t(p[3]);
}
std::uint64_t be64(const std::uint8_t* p) { return (std::uint64_t(be32(p)) << 32) | be32(p + 4); }

struct Range {
    std::size_t begin = 0, end = 0;
};

// The slices of a fat (universal) Mach-O: magic 0xCAFEBABE (fat_arch: cputype, cpusubtype, offset, size, align; 32-bit fields) or
// 0xCAFEBABF (fat_arch_64: offset and size 64-bit, then align and a reserved word), all big-endian. Empty when `bytes` is not one.
// A Java class file starts with the same 0xCAFEBABE, so a header only counts when every slice lies inside the file and the slices
// do not overlap.
std::vector<Range> fat_slices(std::span<const std::uint8_t> bytes) {
    std::vector<Range> out;
    if (bytes.size() < 8) return out;
    const std::uint32_t magic = be32(bytes.data());
    const bool is64 = magic == 0xCAFEBABFu;
    if (magic != 0xCAFEBABEu && !is64) return out;
    const std::uint32_t count = be32(bytes.data() + 4);
    const std::size_t entry = is64 ? 32 : 20;
    if (count == 0 || count > 64 || 8 + std::size_t(count) * entry > bytes.size()) return out;
    for (std::uint32_t i = 0; i < count; ++i) {
        const std::uint8_t* e = bytes.data() + 8 + std::size_t(i) * entry;
        const std::uint64_t off = is64 ? be64(e + 8) : be32(e + 8);
        const std::uint64_t size = is64 ? be64(e + 16) : be32(e + 12);
        if (size == 0 || off > bytes.size() || size > bytes.size() - off) return {};
        out.push_back({static_cast<std::size_t>(off), static_cast<std::size_t>(off + size)});
    }
    std::vector<Range> sorted = out;
    std::sort(sorted.begin(), sorted.end(), [](const Range& a, const Range& b) { return a.begin < b.begin; });
    for (std::size_t i = 1; i < sorted.size(); ++i)
        if (sorted[i].begin < sorted[i - 1].end) return {};
    return out;
}

// Every offset in [begin, end) where the marker starts.
std::vector<std::size_t> marker_hits(std::span<const std::uint8_t> bytes, std::size_t begin, std::size_t end) {
    std::vector<std::size_t> hits;
    const auto marker = player_slot_marker();
    const std::uint8_t* base = bytes.data();
    std::size_t from = begin;
    while (from + marker.size() <= end) {
        const void* hit = std::memchr(base + from, marker[0], end - from - marker.size() + 1);
        if (!hit) break;
        const std::size_t i = static_cast<std::size_t>(static_cast<const std::uint8_t*>(hit) - base);
        if (std::memcmp(base + i, marker.data(), marker.size()) == 0) hits.push_back(i);
        from = i + 1;
    }
    return hits;
}

Result<std::size_t> one_slot_in(std::span<const std::uint8_t> bytes, std::size_t begin, std::size_t end,
                                std::string_view what) {
    const auto hits = marker_hits(bytes, begin, end);
    if (hits.empty()) return no_slot(what);
    if (hits.size() > 1) return many_slots(what, hits.size());
    if (end - hits[0] < kPlayerSlotSize)
        return make_error(quoted(what) + " ends inside its player slot (" + std::to_string(end - hits[0]) + " of " +
                              std::to_string(kPlayerSlotSize) + " bytes are there): the file is damaged or cut short.",
                          "Download or build the player again.");
    return hits[0];
}

}  // namespace

Result<std::vector<std::size_t>> find_player_slots(std::span<const std::uint8_t> bytes, std::string_view what) {
    const auto slices = fat_slices(bytes);
    if (slices.empty()) {
        auto one = one_slot_in(bytes, 0, bytes.size(), what);
        if (!one) return one.error();
        return std::vector<std::size_t>{*one};
    }
    // A universal Mach-O: exactly one slot in each slice, and none anywhere else (the header, the padding between slices).
    std::vector<std::size_t> out;
    for (std::size_t i = 0; i < slices.size(); ++i) {
        auto one = one_slot_in(bytes, slices[i].begin, slices[i].end,
                               std::string(what) + " (slice " + std::to_string(i + 1) + " of " +
                                   std::to_string(slices.size()) + ")");
        if (!one) return one.error();
        out.push_back(*one);
    }
    const std::size_t total = marker_hits(bytes, 0, bytes.size()).size();
    if (total != out.size()) return many_slots(what, total);
    return out;
}

Result<std::size_t> find_player_slot(std::span<const std::uint8_t> bytes, std::string_view what) {
    auto all = find_player_slots(bytes, what);
    if (!all) return all.error();
    if (all->size() > 1)
        return make_error(quoted(what) + " is a universal Mach-O with " + std::to_string(all->size()) +
                              " slices, so it has one slot per slice and no single one.",
                          "Use find_player_slots, patch_player_slot or read_player_slot, which handle every slice.");
    return all->front();
}

namespace {

// Writes `values` into the slot at `slot` (kPlayerSlotSize bytes), masked with `mask`.
void patch_one(std::uint8_t* slot, const PlayerSlotValues& values, const crypto::Key& mask) {
    const std::uint8_t oldVersion = slot[kPlayerSlotVersionAt];
    std::uint8_t flags = static_cast<std::uint8_t>(
        slot[kPlayerSlotFlagsAt] & ~(kPlayerSlotHasPackKey | kPlayerSlotHasPublicKey | kPlayerSlotHasStorageSecret));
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

    // The storage secret field: the filler when there is none (a slot patched before never keeps an old masked secret).
    std::uint8_t secretField[1 + kPlayerSlotStorageSecretMax];
    std::memset(secretField, kFiller, sizeof secretField);
    if (values.storageSecret) {
        flags |= kPlayerSlotHasStorageSecret;
        const std::size_t n = values.storageSecret->size();  // checked by the caller: 1..kPlayerSlotStorageSecretMax
        secretField[0] = static_cast<std::uint8_t>(n);
        std::memcpy(secretField + 1, values.storageSecret->data(), n);
        player_slot_xor_storage_secret(mask, secretField + 1, n);
    }

    slot[kPlayerSlotVersionAt] = std::max<std::uint8_t>(oldVersion, static_cast<std::uint8_t>(kPlayerSlotVersion));
    slot[kPlayerSlotFlagsAt] = flags;
    std::memcpy(slot + kPlayerSlotMaskAt, mask.data(), mask.size());
    std::memcpy(slot + kPlayerSlotMaskedPackKeyAt, masked, sizeof masked);
    std::memcpy(slot + kPlayerSlotPublicKeyAt, publicKey, sizeof publicKey);
    std::memcpy(slot + kPlayerSlotStorageSecretAt, secretField, sizeof secretField);
    crypto::secure_zero(masked, sizeof masked);
    crypto::secure_zero(secretField, sizeof secretField);
}

}  // namespace

Result<void> patch_player_slot_bytes(std::span<std::uint8_t> bytes, const PlayerSlotValues& values,
                                     std::string_view what) {
    if (values.storageSecret &&
        (values.storageSecret->empty() || values.storageSecret->size() > kPlayerSlotStorageSecretMax))
        return make_error(quoted(what) + ": the storage secret is " + std::to_string(values.storageSecret->size()) +
                              " bytes, and the player slot holds 1 to " + std::to_string(kPlayerSlotStorageSecretMax) +
                              ".",
                          "Make a shorter secret: delete storage.encryptionSecret from factoria.json and run "
                          "`factoria call project.create_storage_secret` (saves written with the old secret cannot be "
                          "opened afterwards).");
    auto found = find_player_slots(bytes, what);
    if (!found) return found.error();

    // Everything is made before the first byte changes, so a failure of the random source leaves the file as it was. Each slot
    // (one per slice of a universal Mach-O) gets its own mask.
    std::vector<crypto::Key> masks(found->size());
    for (auto& m : masks)
        if (auto r = crypto::random_bytes(m); !r) return r.error();
    for (std::size_t i = 0; i < found->size(); ++i) {
        patch_one(bytes.data() + (*found)[i], values, masks[i]);
        crypto::secure_zero(masks[i]);
    }
    return {};
}

Result<void> patch_player_slot(const std::string& pathIn, const PlayerSlotValues& values) {
    // Absolute on entry: fs::read_bytes and fs::write_bytes resolve a relative path against project_root(), the status and
    // size checks below against the current folder; one absolute path makes all of them look at the same file.
    std::error_code ec;
    const stdfs::path p = stdfs::absolute(fs::path_from_utf8(pathIn), ec);
    const std::string path = ec ? pathIn : fs::path_to_utf8(p);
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

namespace {

Result<PlayerSlotInfo> read_one(std::span<const std::uint8_t> bytes, std::size_t at, std::string_view what) {
    auto fields = player_slot_parse(bytes.subspan(at, kPlayerSlotSize));
    if (!fields)
        return make_error(quoted(what) + " has a player slot with version 0, which no FactorIA version writes.",
                          "Download or build the player again.");
    PlayerSlotInfo info;
    info.offset = at;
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
    if (fields->flags & kPlayerSlotHasStorageSecret) {
        info.hasStorageSecret = true;
        info.storageSecretLength = fields->storageSecretLength;
        if (auto secret = player_slot_unmask_storage_secret(*fields)) {
            info.storageSecretSha256 = crypto::hex_encode(crypto::sha256(crypto::as_bytes(*secret)));
            crypto::secure_zero(secret->data(), secret->size());
        }
    }
    return info;
}

}  // namespace

Result<PlayerSlotInfo> read_player_slot_bytes(std::span<const std::uint8_t> bytes, std::string_view what) {
    auto found = find_player_slots(bytes, what);
    if (!found) return found.error();
    auto first = read_one(bytes, found->front(), what);
    if (!first) return first;
    first->slices = found->size();
    for (std::size_t i = 1; i < found->size(); ++i) {
        auto other = read_one(bytes, (*found)[i], what);
        if (!other) return other;
        if (other->hasPackKey != first->hasPackKey || other->packKeySha256 != first->packKeySha256 ||
            other->hasPublicKey != first->hasPublicKey || other->publicKeyHex != first->publicKeyHex ||
            other->hasStorageSecret != first->hasStorageSecret ||
            other->storageSecretSha256 != first->storageSecretSha256)
            return make_error(quoted(what) +
                                  " is a universal Mach-O whose slices do not hold the same keys (slice 1 and slice " +
                                  std::to_string(i + 1) + " differ).",
                              "Patch the whole file again with patch_player_slot, which writes every slice.");
    }
    return first;
}

Result<PlayerSlotInfo> read_player_slot(const std::string& pathIn) {
    // One absolute path, as patch_player_slot does: the messages and a relative path on Windows read the same file.
    std::error_code ec;
    const stdfs::path given = fs::path_from_utf8(pathIn);
    stdfs::path p = stdfs::absolute(given, ec);
    if (ec) p = given;
    const std::string path = fs::path_to_utf8(p);
    ec.clear();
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
