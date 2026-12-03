// The player slot (engine/core/include/fa/core/player_slot.h) and the patcher of tooling/player_slot_patch.h: on bytes made by
// the test, on a copy of a REAL linked program that reads its own slot (fa_player_slot_probe, tools/common/test_tools), and on
// the real player (one slot, found by the patcher).
#include <doctest.h>

#include <algorithm>
#include <cstring>
#include <filesystem>
#include <map>
#include <string>
#include <vector>

#if !defined(_WIN32)
#include <sys/stat.h>
#endif

#include "fa/core/crypto.h"
#include "fa/core/fs.h"
#include "fa/core/process.h"
#include "fa/tooling/player_slot_patch.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

crypto::Key key_of(std::uint8_t seed) {
    crypto::Key k{};
    for (std::size_t i = 0; i < k.size(); ++i) k[i] = static_cast<std::uint8_t>(seed + i * 7);
    return k;
}

crypto::Ed25519PublicKey public_of(std::uint8_t seed) {
    crypto::Ed25519PublicKey k{};
    for (std::size_t i = 0; i < k.size(); ++i) k[i] = static_cast<std::uint8_t>(seed ^ (i * 13));
    return k;
}

// A file of `count` slots between stretches of other bytes. A slot is the one this program carries, unpatched or not.
std::vector<std::uint8_t> fake_player(int count) {
    std::vector<std::uint8_t> bytes(1000, 0x11);
    const auto fields = player_slot_fields();
    REQUIRE(fields.has_value());
    const auto marker = player_slot_marker();
    for (int i = 0; i < count; ++i) {
        const std::size_t at = bytes.size();
        bytes.resize(at + kPlayerSlotSize, 0xA5);
        std::memcpy(bytes.data() + at, marker.data(), marker.size());
        bytes[at + kPlayerSlotVersionAt] = 1;
        bytes[at + kPlayerSlotFlagsAt] = 0;
        bytes.insert(bytes.end(), 500, 0x22);
    }
    return bytes;
}

std::map<std::string, std::string> parse_lines(const std::string& text) {
    std::map<std::string, std::string> out;
    std::size_t at = 0;
    while (at < text.size()) {
        std::size_t end = text.find('\n', at);
        if (end == std::string::npos) end = text.size();
        std::string line = text.substr(at, end - at);
        if (!line.empty() && line.back() == '\r') line.pop_back();
        const std::size_t eq = line.find('=');
        if (eq != std::string::npos) out[line.substr(0, eq)] = line.substr(eq + 1);
        at = end + 1;
    }
    return out;
}

}  // namespace

TEST_CASE("player_slot: this program carries exactly one slot, unpatched, with no key") {
    const auto fields = player_slot_fields();
    REQUIRE(fields.has_value());
    CHECK(fields->version == kPlayerSlotVersion);
    CHECK(fields->flags == 0);
    CHECK_FALSE(player_slot_pack_key().has_value());
    CHECK_FALSE(player_slot_public_key().has_value());
}

TEST_CASE(
    "player_slot_patch: the storage secret round-trips, is masked in the bytes, and a new patch leaves none behind") {
    auto bytes = fake_player(1);
    const std::string secret = "9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08";  // 64 hex characters
    PlayerSlotValues values{key_of(3), public_of(4)};
    values.storageSecret = secret;
    REQUIRE(patch_player_slot_bytes(bytes, values, "p").ok());
    CHECK(std::search(bytes.begin(), bytes.end(), secret.begin(), secret.end()) == bytes.end());  // not in the clear
    CHECK(std::search(bytes.begin(), bytes.end(), secret.begin(), secret.begin() + 8) == bytes.end());
    auto info = read_player_slot_bytes(bytes, "p");
    REQUIRE(info.ok());
    CHECK(info->version == 1);  // a new field is a new flag bit, not a new version
    CHECK(info->hasStorageSecret);
    CHECK(info->storageSecretLength == 64);
    CHECK(info->storageSecretSha256 == crypto::hex_encode(crypto::sha256(crypto::as_bytes(secret))));
    auto fields = player_slot_parse(std::span<const std::uint8_t>(bytes).subspan(1000));
    REQUIRE(fields.has_value());
    CHECK((fields->flags & kPlayerSlotHasStorageSecret) != 0);
    CHECK(player_slot_unmask_storage_secret(*fields) == std::optional<std::string>(secret));
    // The pack key and the public key are what they were: the field is additive.
    CHECK(player_slot_unmask_pack_key(*fields) == std::optional<crypto::Key>(key_of(3)));
    CHECK(info->publicKeyHex == crypto::hex_encode(public_of(4)));

    // The longest secret fits, a longer one and an empty one are refused with the limit, and nothing changed.
    PlayerSlotValues longest{key_of(3), public_of(4)};
    longest.storageSecret = std::string(kPlayerSlotStorageSecretMax, 'k');
    REQUIRE(patch_player_slot_bytes(bytes, longest, "p").ok());
    CHECK(read_player_slot_bytes(bytes, "p")->storageSecretLength == kPlayerSlotStorageSecretMax);
    const auto before = bytes;
    for (const std::string& bad : {std::string(kPlayerSlotStorageSecretMax + 1, 'k'), std::string()}) {
        PlayerSlotValues tooLong{key_of(3), public_of(4)};
        tooLong.storageSecret = bad;
        auto r = patch_player_slot_bytes(bytes, tooLong, "p");
        REQUIRE_FALSE(r.ok());
        CHECK(r.error().message.find("1 to 128") != std::string::npos);
        CHECK(r.error().hint.find("create_storage_secret") != std::string::npos);
        CHECK(bytes == before);
    }

    // Patched again without a secret: the flag is clear, and the old masked bytes are gone (the filler is back).
    REQUIRE(patch_player_slot_bytes(bytes, PlayerSlotValues{key_of(3), public_of(4)}, "p").ok());
    auto cleared = read_player_slot_bytes(bytes, "p");
    REQUIRE(cleared.ok());
    CHECK_FALSE(cleared->hasStorageSecret);
    for (std::size_t i = 0; i < 1 + kPlayerSlotStorageSecretMax; ++i)
        CHECK(bytes[1000 + kPlayerSlotStorageSecretAt + i] == 0xA5);
    // The 7 bytes after the field belong to later fields: the patcher keeps them.
    CHECK(bytes[1000 + kPlayerSlotSize - 1] == 0xA5);
}

TEST_CASE("player_slot_patch: a slot written before the storage secret (flag bit 2 clear) reads as having none") {
    auto bytes = fake_player(1);
    REQUIRE(patch_player_slot_bytes(bytes, PlayerSlotValues{key_of(3), std::nullopt}, "p").ok());
    // A slot of an older factoria: the reserved bytes are the filler and the flag is not set.
    auto fields = player_slot_parse(std::span<const std::uint8_t>(bytes).subspan(1000));
    REQUIRE(fields.has_value());
    CHECK_FALSE(player_slot_unmask_storage_secret(*fields).has_value());
    // A flag that is set with an impossible length (a damaged slot) reads as none too, never as a garbage secret.
    bytes[1000 + kPlayerSlotFlagsAt] |= kPlayerSlotHasStorageSecret;
    bytes[1000 + kPlayerSlotStorageSecretAt] = 200;
    fields = player_slot_parse(std::span<const std::uint8_t>(bytes).subspan(1000));
    REQUIRE(fields.has_value());
    CHECK_FALSE(player_slot_unmask_storage_secret(*fields).has_value());
}

TEST_CASE("player_slot_patch: zero or two slots are refused with an error that says what to do") {
    auto none = fake_player(0);
    auto r0 = patch_player_slot_bytes(none, PlayerSlotValues{key_of(1), std::nullopt}, "game.exe");
    REQUIRE_FALSE(r0.ok());
    CHECK(r0.error().message.find("game.exe") != std::string::npos);
    CHECK(r0.error().message.find("no FactorIA player slot") != std::string::npos);
    CHECK(r0.error().hint.find("setup players") != std::string::npos);

    auto two = fake_player(2);
    const auto before = two;
    auto r2 = patch_player_slot_bytes(two, PlayerSlotValues{key_of(1), std::nullopt}, "game.exe");
    REQUIRE_FALSE(r2.ok());
    CHECK(r2.error().message.find("2 FactorIA player slots") != std::string::npos);
    CHECK(two == before);  // nothing changed

    auto cut = fake_player(1);
    cut.resize(cut.size() - 600);  // the file ends inside the slot
    auto rc = patch_player_slot_bytes(cut, PlayerSlotValues{}, "cut.exe");
    REQUIRE_FALSE(rc.ok());
    CHECK(rc.error().message.find("ends inside") != std::string::npos);
}

TEST_CASE(
    "player_slot_patch: values round-trip, the pack key is masked in the bytes, and a patch replaces what was there") {
    auto bytes = fake_player(1);
    const crypto::Key packKey = key_of(40);
    const crypto::Ed25519PublicKey pub = public_of(9);
    const std::vector<std::uint8_t> untouchedOutside(bytes.begin(), bytes.begin() + 1000);
    REQUIRE(patch_player_slot_bytes(bytes, PlayerSlotValues{packKey, pub}, "p").ok());

    CHECK(std::equal(untouchedOutside.begin(), untouchedOutside.end(), bytes.begin()));
    CHECK(std::search(bytes.begin(), bytes.end(), packKey.begin(), packKey.end()) == bytes.end());  // not in the clear
    auto info = read_player_slot_bytes(bytes, "p");
    REQUIRE(info.ok());
    CHECK(info->offset == 1000);
    CHECK(info->hasPackKey);
    CHECK(info->packKeySha256 == crypto::hex_encode(crypto::sha256(packKey)));
    CHECK(info->hasPublicKey);
    CHECK(info->publicKeyHex == crypto::hex_encode(pub));
    CHECK(info->keyIdHex == crypto::hex_encode(crypto::key_id_of(pub)));

    auto fields = player_slot_parse(std::span<const std::uint8_t>(bytes).subspan(1000));
    REQUIRE(fields.has_value());
    CHECK(player_slot_unmask_pack_key(*fields) == std::optional<crypto::Key>(packKey));

    // Patching again with another mask: the key bytes change, the key does not; with fewer values, the others are cleared.
    const auto first = bytes;
    REQUIRE(patch_player_slot_bytes(bytes, PlayerSlotValues{packKey, pub}, "p").ok());
    CHECK(bytes != first);
    CHECK(read_player_slot_bytes(bytes, "p")->packKeySha256 == info->packKeySha256);
    REQUIRE(patch_player_slot_bytes(bytes, PlayerSlotValues{std::nullopt, pub}, "p").ok());
    auto onlyPublic = read_player_slot_bytes(bytes, "p");
    REQUIRE(onlyPublic.ok());
    CHECK_FALSE(onlyPublic->hasPackKey);
    CHECK(onlyPublic->hasPublicKey);
    REQUIRE(patch_player_slot_bytes(bytes, PlayerSlotValues{}, "p").ok());
    CHECK_FALSE(read_player_slot_bytes(bytes, "p")->hasPublicKey);
}

TEST_CASE("player_slot_patch: the bytes the slot keeps for later fields are left as found") {
    auto bytes = fake_player(1);
    for (std::size_t i = kPlayerSlotReservedAt; i < kPlayerSlotSize; ++i)
        bytes[1000 + i] = static_cast<std::uint8_t>(i);
    bytes[1000 + 17] = 0x77;  // a byte next to the version
    REQUIRE(patch_player_slot_bytes(bytes, PlayerSlotValues{key_of(3), public_of(4)}, "p").ok());
    for (std::size_t i = kPlayerSlotReservedAt; i < kPlayerSlotSize; ++i)
        CHECK(bytes[1000 + i] == static_cast<std::uint8_t>(i));
    CHECK(bytes[1000 + 17] == 0x77);
}

TEST_CASE("player_slot_patch: a file is patched atomically, keeps its mode and a refused patch leaves it whole") {
    testing::TempDir dir;
    const stdfs::path file = dir.path / stdfs::path(u8"pläyer 日本.bin");
    const auto bytes = fake_player(1);
    testing::write_all(file, std::string(bytes.begin(), bytes.end()));
#if !defined(_WIN32)
    ::chmod(file.c_str(), 0755);
#endif
    const std::string path = fs::path_to_utf8(file);
    REQUIRE(patch_player_slot(path, PlayerSlotValues{key_of(5), public_of(6)}).ok());
    auto info = read_player_slot(path);
    REQUIRE(info.ok());
    CHECK(info->hasPackKey);
    CHECK(info->packKeySha256 == crypto::hex_encode(crypto::sha256(key_of(5))));
    CHECK(stdfs::file_size(file) == bytes.size());
#if !defined(_WIN32)
    struct stat st{};
    REQUIRE(::stat(file.c_str(), &st) == 0);
    CHECK((st.st_mode & 0777) == 0755);  // the executable bit survives the swap
#endif
    // No temporary file is left next to it.
    int files = 0;
    for (const auto& e : stdfs::directory_iterator(dir.path)) {
        (void)e;
        ++files;
    }
    CHECK(files == 1);

    // A file with no slot is refused and stays as it is.
    const stdfs::path plain = dir.path / "plain.bin";
    testing::write_all(plain, "no slot here at all");
    auto refused = patch_player_slot(fs::path_to_utf8(plain), PlayerSlotValues{key_of(5), std::nullopt});
    REQUIRE_FALSE(refused.ok());
    CHECK(testing::read_all(plain) == "no slot here at all");
    CHECK_FALSE(patch_player_slot(fs::path_to_utf8(dir.path / "missing.bin"), PlayerSlotValues{}).ok());
    CHECK_FALSE(read_player_slot(fs::path_to_utf8(dir.path / "missing.bin")).ok());

#if !defined(_WIN32)
    // A read-only player is replaced all the same (the folder decides), and stays read-only.
    ::chmod(file.c_str(), 0555);
    REQUIRE(patch_player_slot(path, PlayerSlotValues{key_of(8), std::nullopt}).ok());
    CHECK(read_player_slot(path)->packKeySha256 == crypto::hex_encode(crypto::sha256(key_of(8))));
    REQUIRE(::stat(file.c_str(), &st) == 0);
    CHECK((st.st_mode & 0777) == 0555);
    ::chmod(file.c_str(), 0755);
#endif
}

#if defined(FA_PLAYER_SLOT_PROBE)
TEST_CASE("player_slot_patch: a relative path is the current folder's, not the project root's") {
    testing::TempDir dir;
    testing::TempDir other;
    const stdfs::path file = dir.path / "player.bin";
    const auto bytes = fake_player(1);
    testing::write_all(file, std::string(bytes.begin(), bytes.end()));
    struct Restore {
        stdfs::path cwd = stdfs::current_path();
        stdfs::path root = fs::project_root();
        ~Restore() {
            std::error_code ec;
            stdfs::current_path(cwd, ec);
            fs::set_project_root(root);
        }
    } restore;
    fs::set_project_root(other.path);  // a different folder than the one the relative path means
    stdfs::current_path(dir.path);
    auto r = patch_player_slot("player.bin", PlayerSlotValues{key_of(5), public_of(6)});
    REQUIRE_MESSAGE(r.ok(), r.error().message);
    auto info = read_player_slot(fs::path_to_utf8(file));
    REQUIRE(info.ok());
    CHECK(info->packKeySha256 == crypto::hex_encode(crypto::sha256(key_of(5))));
}

TEST_CASE("player_slot_patch: a patched copy of a real linked program reads the patched values") {
    testing::TempDir dir;
    const std::string probe = FA_PLAYER_SLOT_PROBE;
    const stdfs::path copy = dir.path / stdfs::path(u8"pröbe copy").concat(stdfs::path(probe).extension().native());
    std::error_code ec;
    stdfs::copy_file(fs::path_from_utf8(probe), copy, stdfs::copy_options::overwrite_existing, ec);
    REQUIRE_MESSAGE(!ec, ec.message());
    const std::string path = fs::path_to_utf8(copy);

    const auto run = [&](const std::string& exe) {
        ProcessOptions opt;
        opt.argv = {exe};
        opt.timeoutSeconds = 60;
        auto r = run_process(opt);
        REQUIRE(r.ok());
        INFO("probe output: " << r->stdoutText << " " << r->stderrText);
        REQUIRE(r->exitCode == 0);
        return parse_lines(r->stdoutText);
    };

    // The program as built: one slot, nothing in it.
    auto before = read_player_slot(path);
    REQUIRE_MESSAGE(before.ok(), (before.ok() ? "" : before.error().message));
    CHECK_FALSE(before->hasPackKey);
    auto plain = run(path);
    CHECK(plain["slot"] == "ok");
    CHECK(plain["flags"] == "0");
    CHECK(plain["packKeySha256"] == "none");
    CHECK(plain["publicKey"] == "none");
    CHECK(plain["storageSecretSha256"] == "none");

    const crypto::Key packKey = key_of(77);
    const crypto::Ed25519PublicKey pub = public_of(31);
    REQUIRE(patch_player_slot(path, PlayerSlotValues{packKey, pub}).ok());
#if defined(__APPLE__)
    // The patch broke the ad-hoc signature the linker made: arm64 macOS refuses to run a file whose signature does not match.
    // The export patches BEFORE it signs; the test does the same.
    ProcessOptions sign;
    sign.argv = {"codesign", "--force", "-s", "-", path};
    auto signed_ = run_process(sign);
    REQUIRE(signed_.ok());
    REQUIRE_MESSAGE(signed_->exitCode == 0, signed_->stderrText);
#endif
    auto patched = run(path);
    CHECK(patched["slot"] == "ok");
    CHECK(patched["flags"] == "3");
    CHECK(patched["packKeySha256"] == crypto::hex_encode(crypto::sha256(packKey)));
    CHECK(patched["publicKey"] == crypto::hex_encode(pub));
    CHECK(patched["keyId"] == crypto::hex_encode(crypto::key_id_of(pub)));
    CHECK(patched["storageSecretSha256"] == "none");

    // The storage secret: the program reads back exactly the bytes the patcher wrote, 64 hex characters or the longest one.
    const std::string secret = "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef";
    PlayerSlotValues withSecret{packKey, pub};
    withSecret.storageSecret = secret;
    REQUIRE(patch_player_slot(path, withSecret).ok());
#if defined(__APPLE__)
    REQUIRE(run_process(sign).ok());
#endif
    auto stored = run(path);
    CHECK(stored["flags"] == "7");
    CHECK(stored["storageSecretSha256"] == crypto::hex_encode(crypto::sha256(crypto::as_bytes(secret))));
    CHECK(stored["storageSecretLength"] == "64");

    // Patched again with only a public key: the program sees no pack key.
    REQUIRE(patch_player_slot(path, PlayerSlotValues{std::nullopt, pub}).ok());
#if defined(__APPLE__)
    REQUIRE(run_process(sign).ok());
#endif
    auto second = run(path);
    CHECK(second["flags"] == "2");
    CHECK(second["packKeySha256"] == "none");
}
#endif

#if defined(FA_PLAYER_EXE_FOR_SLOT)
TEST_CASE("player_slot_patch: the real player carries exactly one slot") {
    auto info = read_player_slot(FA_PLAYER_EXE_FOR_SLOT);
    REQUIRE_MESSAGE(info.ok(), (info.ok() ? "" : info.error().message));
    CHECK_FALSE(info->hasPackKey);
    CHECK_FALSE(info->hasPublicKey);
    CHECK(info->version == kPlayerSlotVersion);
}
#endif

namespace {

void put_be32(std::vector<std::uint8_t>& v, std::size_t at, std::uint32_t x) {
    for (int i = 0; i < 4; ++i) v[at + i] = static_cast<std::uint8_t>(x >> (24 - 8 * i));
}
void put_be64(std::vector<std::uint8_t>& v, std::size_t at, std::uint64_t x) {
    put_be32(v, at, static_cast<std::uint32_t>(x >> 32));
    put_be32(v, at + 4, static_cast<std::uint32_t>(x));
}

// A universal Mach-O made of `slices` (each one a fake player), 0xCAFEBABE (fat_arch) or 0xCAFEBABF (fat_arch_64), the slices
// 4 KiB aligned as lipo lays them out.
std::vector<std::uint8_t> make_fat(const std::vector<std::vector<std::uint8_t>>& slices, bool is64,
                                   std::vector<std::size_t>* starts = nullptr) {
    const std::size_t entry = is64 ? 32 : 20;
    std::vector<std::uint8_t> out(8 + slices.size() * entry, 0);
    put_be32(out, 0, is64 ? 0xCAFEBABFu : 0xCAFEBABEu);
    put_be32(out, 4, static_cast<std::uint32_t>(slices.size()));
    for (std::size_t i = 0; i < slices.size(); ++i) {
        out.resize((out.size() + 4095) / 4096 * 4096, 0);
        const std::size_t off = out.size();
        out.insert(out.end(), slices[i].begin(), slices[i].end());
        if (starts) starts->push_back(off);
        const std::size_t e = 8 + i * entry;
        put_be32(out, e, i == 0 ? 0x01000007u : 0x0100000Cu);  // x86_64, arm64
        put_be32(out, e + 4, 3);
        if (is64) {
            put_be64(out, e + 8, off);
            put_be64(out, e + 16, slices[i].size());
            put_be32(out, e + 24, 12);
        } else {
            put_be32(out, e + 8, static_cast<std::uint32_t>(off));
            put_be32(out, e + 12, static_cast<std::uint32_t>(slices[i].size()));
            put_be32(out, e + 16, 12);
        }
    }
    return out;
}

}  // namespace

TEST_CASE("player_slot_patch: a universal Mach-O is patched in every slice, each with its own mask") {
    for (const bool is64 : {false, true}) {
        CAPTURE(is64);
        std::vector<std::size_t> starts;
        auto fat = make_fat({fake_player(1), fake_player(1)}, is64, &starts);
        const crypto::Key packKey = key_of(50);
        const crypto::Ed25519PublicKey pub = public_of(12);
        auto slots = find_player_slots(fat, "game");
        REQUIRE(slots.ok());
        REQUIRE(slots->size() == 2);
        CHECK((*slots)[0] == starts[0] + 1000);
        CHECK((*slots)[1] == starts[1] + 1000);
        CHECK_FALSE(find_player_slot(fat, "game").ok());  // two slots, no single one

        const auto header = std::vector<std::uint8_t>(fat.begin(), fat.begin() + 8 + 2 * (is64 ? 32 : 20));
        REQUIRE(patch_player_slot_bytes(fat, PlayerSlotValues{packKey, pub}, "game").ok());
        CHECK(std::equal(header.begin(), header.end(), fat.begin()));
        auto info = read_player_slot_bytes(fat, "game");
        REQUIRE(info.ok());
        CHECK(info->slices == 2);
        CHECK(info->hasPackKey);
        CHECK(info->packKeySha256 == crypto::hex_encode(crypto::sha256(packKey)));
        CHECK(info->publicKeyHex == crypto::hex_encode(pub));
        // Own mask per slice: the masked bytes of the two slots differ although the key is the same.
        CHECK(!std::equal(fat.begin() + (*slots)[0] + kPlayerSlotMaskAt,
                          fat.begin() + (*slots)[0] + kPlayerSlotMaskAt + 32,
                          fat.begin() + (*slots)[1] + kPlayerSlotMaskAt));
        CHECK(std::search(fat.begin(), fat.end(), packKey.begin(), packKey.end()) == fat.end());

        // Slices that disagree are reported, not read as one.
        auto odd = fat;
        REQUIRE(patch_player_slot_bytes(std::span<std::uint8_t>(odd).subspan(starts[1]),
                                        PlayerSlotValues{key_of(51), pub}, "slice")
                    .ok());
        auto disagree = read_player_slot_bytes(odd, "game");
        REQUIRE_FALSE(disagree.ok());
        CHECK(disagree.error().message.find("do not hold the same keys") != std::string::npos);
    }
}

TEST_CASE("player_slot_patch: a universal Mach-O with a slice without a slot, or a stray one, is refused whole") {
    auto noSlot = make_fat({fake_player(1), fake_player(0)}, false);
    const auto before = noSlot;
    auto r = patch_player_slot_bytes(noSlot, PlayerSlotValues{key_of(1), std::nullopt}, "game");
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("slice 2 of 2") != std::string::npos);
    CHECK(noSlot == before);  // the first slice was not patched either

    auto twoInSlice = make_fat({fake_player(1), fake_player(2)}, false);
    CHECK_FALSE(patch_player_slot_bytes(twoInSlice, PlayerSlotValues{}, "game").ok());

    // A slot in the padding between the header and the first slice belongs to no slice.
    auto stray = make_fat({fake_player(1), fake_player(1)}, false);
    const auto marker = player_slot_marker();
    std::copy(marker.begin(), marker.end(), stray.begin() + 100);
    auto rs = patch_player_slot_bytes(stray, PlayerSlotValues{}, "game");
    REQUIRE_FALSE(rs.ok());
    CHECK(rs.error().message.find("3 FactorIA player slots") != std::string::npos);

    // 0xCAFEBABE with a slice that does not fit (a Java class file starts so too) is an ordinary file: one slot, as before.
    auto notFat = fake_player(1);
    put_be32(notFat, 0, 0xCAFEBABEu);
    put_be32(notFat, 4, 52);
    CHECK(patch_player_slot_bytes(notFat, PlayerSlotValues{key_of(2), std::nullopt}, "class").ok());
}

TEST_CASE("player_slot_patch: a universal Mach-O file is patched and read through its path") {
    testing::TempDir dir;
    const stdfs::path file = dir.path / "universal_player";
    const auto fat = make_fat({fake_player(1), fake_player(1)}, false);
    testing::write_all(file, std::string(fat.begin(), fat.end()));
    const std::string path = fs::path_to_utf8(file);
    REQUIRE(patch_player_slot(path, PlayerSlotValues{key_of(60), public_of(61)}).ok());
    auto info = read_player_slot(path);
    REQUIRE(info.ok());
    CHECK(info->slices == 2);
    CHECK(info->packKeySha256 == crypto::hex_encode(crypto::sha256(key_of(60))));
}

TEST_CASE("player_slot_patch: read_player_slot makes its path absolute like patch_player_slot") {
    testing::TempDir dir;
    const stdfs::path file = dir.path / stdfs::path(u8"rél.bin");
    const auto bytes = fake_player(1);
    testing::write_all(file, std::string(bytes.begin(), bytes.end()));
    REQUIRE(patch_player_slot(fs::path_to_utf8(file), PlayerSlotValues{key_of(5), std::nullopt}).ok());
    // A path relative to the current folder reads the same file, and a message names the absolute path.
    struct RestoreCwd {  // the error_code form of current_path: a failed restore never throws out of a destructor
        std::error_code ec;
        stdfs::path old = stdfs::current_path(ec);
        ~RestoreCwd() {
            if (!old.empty()) stdfs::current_path(old, ec);
        }
    } restore;
    std::error_code cwdEc;
    stdfs::current_path(dir.path, cwdEc);
    REQUIRE_FALSE(cwdEc);
    const stdfs::path nowHere = stdfs::current_path(cwdEc);  // as the OS names the folder (macOS: /private/var)
    auto rel = read_player_slot(fs::path_to_utf8(stdfs::path(u8"rél.bin")));
    auto missing = read_player_slot("nope.bin");
    REQUIRE(rel.ok());
    CHECK(rel->packKeySha256 == crypto::hex_encode(crypto::sha256(key_of(5))));
    REQUIRE_FALSE(missing.ok());
    CHECK(missing.error().message.find(fs::path_to_utf8(nowHere / "nope.bin")) != std::string::npos);
}
