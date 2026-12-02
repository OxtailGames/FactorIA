// game.pak format 3: encryption (ChaCha20-Poly1305 per block and for the index) and signatures (SHA-256 per block, a detached
// Ed25519 signature over header and index): round trips, wrong and missing keys, tampering, requireSignature, the DirectStorage
// refusal, and that a plain pack stays format 2.
#include <doctest.h>

#include <algorithm>
#include <cstdint>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <iterator>
#include <string>
#include <vector>

#include "fa/core/crypto.h"
#include "fa/core/detail/ed25519_internal.h"
#include "fa/core/fs.h"
#include "fa/core/pack.h"
#include "fa_test_paths.h"

using namespace fa;
namespace stdfs = std::filesystem;
using Bytes = std::vector<std::uint8_t>;

namespace {

constexpr std::uint64_t B = kPackBlockSize;
constexpr std::size_t kHeaderV3 = 40, kFooter = 24;

struct Scratch {
    stdfs::path oldRoot, dir;
    Scratch() : oldRoot(fs::project_root()), dir(fs::make_temp_dir("fa_test_pack3").value()) {}
    ~Scratch() {
        fs::unmount_pack();
        fs::set_project_root(oldRoot);
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    stdfs::path pak() const { return dir / "game.pak"; }
};

Bytes read_file(const stdfs::path& p) {
    std::ifstream in(p, std::ios::binary);
    return Bytes(std::istreambuf_iterator<char>(in), {});
}

Bytes text_bytes(std::size_t n, int salt = 0) {
    static const char* words[] = {"entity ", "transform ", "sprite ", "{\"x\":1,", "\"y\":2}, ", "collider ", "\n"};
    Bytes out;
    out.reserve(n);
    std::uint32_t k = std::uint32_t(salt);
    while (out.size() < n) {
        k = k * 1103515245u + 12345u;
        for (const char* c = words[(k >> 16) % 7]; *c && out.size() < n; ++c) out.push_back(std::uint8_t(*c));
    }
    return out;
}
Bytes noise_bytes(std::size_t n, std::uint32_t seed) {
    Bytes out(n);
    std::uint32_t k = seed;
    for (auto& b : out) {
        k = k * 1664525u + 1013904223u;
        b = std::uint8_t(k >> 24);
    }
    return out;
}

crypto::Key test_key(std::uint8_t first = 1) {
    crypto::Key k;
    for (std::size_t i = 0; i < k.size(); ++i) k[i] = std::uint8_t(first + 3 * i);
    return k;
}
crypto::Ed25519Seed test_seed(std::uint8_t first = 1) {
    crypto::Ed25519Seed s;
    for (std::size_t i = 0; i < s.size(); ++i) s[i] = std::uint8_t(first + 7 * i);
    return s;
}
crypto::Ed25519PublicKey public_of(std::uint8_t first = 1) {
    return crypto::detail::ed25519_public_from_seed(test_seed(first));
}
PackSignFn signer(std::uint8_t first = 1) {
    return [first](std::span<const std::uint8_t> message) -> Result<Bytes> {
        const auto seed = test_seed(first);
        return crypto::encode_signature_file(crypto::key_id_of(public_of(first)),
                                             crypto::detail::ed25519_sign_with_seed(seed, message));
    };
}

struct Sample {
    std::vector<std::pair<std::string, Bytes>> files;
    Sample() {
        files.emplace_back("a/one.bin", Bytes{0x42});
        files.emplace_back("assets/noise.bin", noise_bytes(2 * B + 10, 7));  // three blocks, none compresses
        files.emplace_back("assets/big.txt", text_bytes(3 * B + 5, 3));      // four blocks that do compress
        files.emplace_back("empty.txt", Bytes{});
        files.emplace_back("scenes/main.scene.json", text_bytes(100000));
    }
};

struct Mode {
    bool encrypt = false, sign = false;
};
constexpr Mode kEnc{true, false}, kSign{false, true}, kBoth{true, true}, kPlain{false, false};

// Writes the sample (every file with `codec`, or the type's default when empty) to `out`; returns the stats.
Result<PackStats> write_sample(const stdfs::path& out, Mode mode, std::optional<Codec> codec = std::nullopt,
                               std::uint8_t keyFirst = 1, std::uint8_t seedFirst = 1) {
    PackWriter w;
    for (const auto& [path, data] : Sample().files)
        if (auto r = w.add_bytes(path, data, codec); !r.ok()) return r.error();
    if (mode.encrypt) w.set_encryption(test_key(keyFirst));
    if (mode.sign) w.set_signer(signer(seedFirst));
    return w.write(out);
}

PackOpenOptions options_for(Mode mode, bool require = false) {
    PackOpenOptions o;
    if (mode.encrypt) o.key = test_key();
    if (mode.sign) o.trustedKeys = {public_of()};
    o.requireSignature = require;
    return o;
}

Bytes sample_pack(Mode mode, std::optional<Codec> codec = std::nullopt) {
    Scratch s;
    REQUIRE(write_sample(s.pak(), mode, codec).ok());
    return read_file(s.pak());
}

std::uint64_t get_le(const Bytes& b, std::size_t at, int n) {
    std::uint64_t v = 0;
    for (int i = n - 1; i >= 0; --i) v = (v << 8) | b[at + std::size_t(i)];
    return v;
}
std::uint64_t index_offset(const Bytes& b) { return get_le(b, b.size() - kFooter, 8); }
std::uint64_t index_size(const Bytes& b) { return get_le(b, b.size() - kFooter + 8, 8); }

Result<std::shared_ptr<const PackReader>> open_bytes(Bytes bytes, const PackOpenOptions& o) {
    return PackReader::open_memory(std::move(bytes), "test.pak", o);
}

bool contains_bytes(const Bytes& hay, std::string_view needle) {
    return std::search(hay.begin(), hay.end(), needle.begin(), needle.end()) != hay.end();
}

void check_all_files(const PackReader& p) {
    for (const auto& [path, data] : Sample().files) {
        auto got = p.read(path);
        REQUIRE_MESSAGE(got.ok(), path);
        CHECK(got.value() == data);
        if (data.size() > 20) {
            auto part = p.read_range(path, data.size() / 2, 10);
            REQUIRE(part.ok());
            CHECK(part.value() == Bytes(data.begin() + std::ptrdiff_t(data.size() / 2),
                                        data.begin() + std::ptrdiff_t(data.size() / 2 + 10)));
        }
    }
}

}  // namespace

TEST_CASE("pack v3: round trip with every codec, encrypted, signed and both") {
    const Codec codecs[] = {Codec::Store, Codec::Lz4, Codec::Zstd, Codec::GDeflate};
    for (const Codec codec : codecs) {
        for (const Mode mode : {kEnc, kSign, kBoth}) {
            CAPTURE(int(codec));
            CAPTURE(mode.encrypt);
            CAPTURE(mode.sign);
            Scratch s;
            auto stats = write_sample(s.pak(), mode, codec);
            REQUIRE(stats.ok());
            CHECK(stats.value().encrypted == mode.encrypt);
            CHECK(stats.value().isSigned == mode.sign);
            const Bytes file = read_file(s.pak());
            CHECK(stats.value().packBytes == file.size());
            CHECK(get_le(file, 8, 4) == 3);
            CHECK(get_le(file, 12, 4) ==
                  ((mode.encrypt ? kPackFlagEncrypted : 0u) | (mode.sign ? kPackFlagSigned : 0u)));
            // The paths are inside the sealed index: nothing in an encrypted file names one.
            CHECK(contains_bytes(file, "scenes/main.scene.json") == !mode.encrypt);
            for (const bool map : {true, false}) {
                PackOpenOptions o = options_for(mode, mode.sign);
                o.map = map;
                auto opened = PackReader::open(s.pak(), o);
                if (!opened.ok()) MESSAGE(opened.error().to_string());
                REQUIRE(opened.ok());
                const PackReader& p = *opened.value();
                CHECK(p.format_version() == 3);
                CHECK(p.is_encrypted() == mode.encrypt);
                CHECK(p.is_signed() == mode.sign);
                CHECK(p.signature_verified() == mode.sign);
                CHECK(p.signer().has_value() == mode.sign);
                CHECK(!p.direct_storage_possible());
                CHECK(p.file_count() == 5);
                CHECK(p.list("", true).size() == 5);
                check_all_files(p);
                auto view = p.view("assets/noise.bin");
                REQUIRE(view.ok());
                CHECK(view.value().size() == 2 * B + 10);
                const auto c = p.counters();
                CHECK((c.bytesDecrypted > 0) == mode.encrypt);
                CHECK((c.bytesHashed > 0) == mode.sign);
            }
        }
    }
}

TEST_CASE("pack v3: an encrypted pack is not the same bytes twice, a signed one is") {
    Scratch s;
    REQUIRE(write_sample(s.pak(), kEnc).ok());
    const Bytes e1 = read_file(s.pak());
    REQUIRE(write_sample(s.pak(), kEnc).ok());
    CHECK(read_file(s.pak()) != e1);  // a random salt per pack
    REQUIRE(write_sample(s.pak(), kSign).ok());
    const Bytes g1 = read_file(s.pak());
    REQUIRE(write_sample(s.pak(), kSign).ok());
    CHECK(read_file(s.pak()) == g1);  // nothing random: the same files give the same bytes
}

TEST_CASE("pack v3: a plain pack stays format 2, byte for byte") {
    Scratch s;
    REQUIRE(write_sample(s.pak(), kPlain).ok());
    const Bytes plain = read_file(s.pak());
    CHECK(get_le(plain, 8, 4) == 2);
    CHECK(get_le(plain, 12, 4) == 0);
    // Turning encryption and signing on and off again changes nothing.
    PackWriter w;
    for (const auto& [path, data] : Sample().files) REQUIRE(w.add_bytes(path, data).ok());
    w.set_encryption(test_key());
    w.set_signer(signer());
    w.clear_encryption();
    w.set_signer({});
    REQUIRE(w.write(s.dir / "again.pak").ok());
    CHECK(read_file(s.dir / "again.pak") == plain);
    // It opens as it did, also when the options ask for nothing special and when a key is offered that it does not need.
    auto opened = open_bytes(plain, {});
    REQUIRE(opened.ok());
    CHECK(opened.value()->format_version() == 2);
    CHECK(opened.value()->direct_storage_possible());
    PackOpenOptions withKey;
    withKey.key = test_key();
    withKey.trustedKeys = {public_of()};
    CHECK(open_bytes(plain, withKey).ok());
    check_all_files(*opened.value());
    // Release flag still works with the new bits around.
    PackWriter r;
    r.set_flags(kPackFlagRelease);
    REQUIRE(r.add_bytes("x.txt", Bytes{1, 2, 3}).ok());
    r.set_encryption(test_key());
    REQUIRE(r.write(s.dir / "rel.pak").ok());
    auto rel = PackReader::open(s.dir / "rel.pak", options_for(kEnc));
    REQUIRE(rel.ok());
    CHECK(rel.value()->is_release());
    CHECK(rel.value()->is_encrypted());
    // The writer refuses the new bits in set_flags.
    PackWriter bad;
    bad.set_flags(kPackFlagEncrypted);
    REQUIRE(bad.add_bytes("x.txt", Bytes{1}).ok());
    CHECK(!bad.write(s.dir / "bad.pak").ok());
}

TEST_CASE("pack v3: a plain format 2 pack with a format 3 flag is refused") {
    Bytes plain = sample_pack(kPlain);
    plain[12] |= std::uint8_t(kPackFlagEncrypted);
    auto r = open_bytes(plain, options_for(kEnc));
    REQUIRE(!r.ok());
    CHECK(r.error().message.find("pack flags this FactorIA does not know") != std::string::npos);
}

TEST_CASE("pack v3: an empty pack, encrypted and signed") {
    for (const Mode mode : {kEnc, kSign, kBoth}) {
        Scratch s;
        PackWriter w;
        if (mode.encrypt) w.set_encryption(test_key());
        if (mode.sign) w.set_signer(signer());
        auto stats = w.write(s.pak());
        REQUIRE(stats.ok());
        auto opened = PackReader::open(s.pak(), options_for(mode, mode.sign));
        REQUIRE(opened.ok());
        CHECK(opened.value()->file_count() == 0);
        CHECK(opened.value()->list("", true).empty());
        CHECK(!opened.value()->read("nothing.txt").ok());
    }
}

TEST_CASE("pack v3: a file of many blocks reads whole and by ranges, and a range decrypts only its blocks") {
    Scratch s;
    const Bytes data = noise_bytes(std::size_t(9 * B + 123), 11);
    PackWriter w;
    REQUIRE(w.add_bytes("big.bin", data).ok());
    w.set_encryption(test_key());
    w.set_signer(signer());
    REQUIRE(w.write(s.pak()).ok());
    auto opened = PackReader::open(s.pak(), options_for(kBoth, true));
    REQUIRE(opened.ok());
    const PackReader& p = *opened.value();
    auto part = p.read_range("big.bin", 4 * B + 5, 10);  // inside block 5 only
    REQUIRE(part.ok());
    CHECK(part.value() == Bytes(data.begin() + std::ptrdiff_t(4 * B + 5), data.begin() + std::ptrdiff_t(4 * B + 15)));
    CHECK(p.counters().bytesDecrypted == B);
    CHECK(p.counters().bytesHashed == B + crypto::kTagSize);
    auto across = p.read_range("big.bin", 2 * B - 3, 6);  // the end of block 2 and the start of block 3
    REQUIRE(across.ok());
    CHECK(across.value() == Bytes(data.begin() + std::ptrdiff_t(2 * B - 3), data.begin() + std::ptrdiff_t(2 * B + 3)));
    auto whole = p.read("big.bin");
    REQUIRE(whole.ok());
    CHECK(whole.value() == data);
}

TEST_CASE("pack v3: a missing or wrong key is told apart from a damaged pack") {
    for (const Mode mode : {kEnc, kBoth}) {
        const Bytes pack = sample_pack(mode);
        PackOpenOptions none = options_for(mode);
        none.key.reset();
        auto missing = open_bytes(pack, none);
        REQUIRE(!missing.ok());
        CHECK(pack_error_kind(missing.error()) == PackErrorKind::KeyMissing);
        CHECK(missing.error().message.find("no key") != std::string::npos);

        PackOpenOptions wrong = options_for(mode);
        wrong.key = test_key(9);
        auto bad = open_bytes(pack, wrong);
        REQUIRE(!bad.ok());
        CHECK(pack_error_kind(bad.error()) == PackErrorKind::WrongKey);

        // The key never shows up in an error.
        const std::string keyHex = crypto::hex_encode(test_key(9));
        CHECK(bad.error().to_string().find(keyHex) == std::string::npos);

        // A changed salt is damage, not a wrong key (the key check does not depend on the salt).
        Bytes salted = pack;
        salted[20] ^= 0x01;
        auto s = open_bytes(salted, options_for(mode));
        REQUIRE(!s.ok());
        CHECK(pack_error_kind(s.error()) == PackErrorKind::Tampered);
    }
}

TEST_CASE("pack v3: a changed block is reported with the file and the block, in a player's words") {
    for (const Mode mode : {kEnc, kSign, kBoth}) {
        CAPTURE(mode.encrypt);
        CAPTURE(mode.sign);
        Bytes pack = sample_pack(mode);
        // a/one.bin comes first in the data: its only block starts right after the header.
        pack[kHeaderV3] ^= 0x01;
        auto opened = open_bytes(pack, options_for(mode));
        REQUIRE(opened.ok());  // the index is fine; the block is checked when it is read
        auto r = opened.value()->read("a/one.bin");
        REQUIRE(!r.ok());
        CHECK(pack_error_kind(r.error()) == PackErrorKind::Tampered);
        CHECK(r.error().message.find("changed or damaged") != std::string::npos);
        CHECK(r.error().message.find("a/one.bin") != std::string::npos);
        CHECK(r.error().message.find("block 1 of 1") != std::string::npos);
        CHECK(r.error().hint.find("Install the game again") != std::string::npos);
        CHECK(!opened.value()->read_range("a/one.bin", 0, 1).ok());
        CHECK(opened.value()->read("empty.txt").ok());  // the other files still read
        CHECK(opened.value()->read("scenes/main.scene.json").ok());
        auto stored = opened.value()->check_stored("a/one.bin", 0, 1);
        CHECK(!stored.ok());
    }
}

TEST_CASE("pack v3: every byte flipped in the index, the signature or the header is refused at open") {
    for (const Mode mode : {kEnc, kSign, kBoth}) {
        CAPTURE(mode.encrypt);
        CAPTURE(mode.sign);
        const Bytes pack = sample_pack(mode);
        const std::uint64_t off = index_offset(pack), size = index_size(pack);
        const PackOpenOptions o = options_for(mode, mode.sign);
        REQUIRE(open_bytes(pack, o).ok());
        // The index: the first, a middle and the last byte (the AEAD tag, or the signed bytes).
        for (const std::uint64_t at : {off, off + size / 2, off + size - 1}) {
            Bytes bad = pack;
            bad[std::size_t(at)] ^= 0x10;
            auto r = open_bytes(bad, o);
            REQUIRE(!r.ok());
            CHECK(pack_error_kind(r.error()) == PackErrorKind::Tampered);
        }
        // The header: version stays valid on purpose (2 would be read as another format), flags and the salt change.
        for (const std::size_t at : {std::size_t(12), std::size_t(16), std::size_t(23), std::size_t(31)}) {
            Bytes bad = pack;
            bad[at] ^= 0x01;
            CHECK(!open_bytes(bad, o).ok());
        }
        if (mode.sign) {
            const std::size_t sig = std::size_t(off + size);
            for (const std::size_t at : {sig, sig + 5, sig + 6, sig + 14, sig + 40, sig + 77}) {
                Bytes bad = pack;
                bad[at] ^= 0x01;
                auto r = open_bytes(bad, o);
                CAPTURE(at - sig);
                REQUIRE(!r.ok());
                CHECK(pack_error_kind(r.error()) != PackErrorKind::Other);
            }
        }
        // The footer's marker and sizes.
        Bytes bad = pack;
        bad.back() ^= 0x01;
        CHECK(!open_bytes(bad, o).ok());
        bad = pack;
        bad[bad.size() - kFooter + 8] ^= 0x01;
        CHECK(!open_bytes(bad, o).ok());
    }
}

TEST_CASE("pack v3: a block moved to another place is refused") {
    for (const Mode mode : {kEnc, kSign, kBoth}) {
        CAPTURE(mode.encrypt);
        CAPTURE(mode.sign);
        Scratch s;
        PackWriter w;  // two files of the same size whose blocks are raw: swapping their bytes changes nothing else
        REQUIRE(w.add_bytes("a.bin", noise_bytes(std::size_t(B), 1)).ok());
        REQUIRE(w.add_bytes("b.bin", noise_bytes(std::size_t(B), 2)).ok());
        if (mode.encrypt) w.set_encryption(test_key());
        if (mode.sign) w.set_signer(signer());
        REQUIRE(w.write(s.pak()).ok());
        Bytes pack = read_file(s.pak());
        const std::size_t stored = std::size_t(B) + (mode.encrypt ? crypto::kTagSize : 0);
        REQUIRE(index_offset(pack) == kHeaderV3 + 2 * stored);
        for (std::size_t i = 0; i < stored; ++i) std::swap(pack[kHeaderV3 + i], pack[kHeaderV3 + stored + i]);
        auto opened = open_bytes(pack, options_for(mode));
        REQUIRE(opened.ok());
        for (const char* path : {"a.bin", "b.bin"}) {
            auto r = opened.value()->read(path);
            REQUIRE_MESSAGE(!r.ok(), path);
            CHECK(pack_error_kind(r.error()) == PackErrorKind::Tampered);
        }
    }
}

TEST_CASE("pack v3: a truncated pack is refused at any length") {
    for (const Mode mode : {kEnc, kSign, kBoth}) {
        const Bytes pack = sample_pack(mode);
        const PackOpenOptions o = options_for(mode);
        for (const std::size_t keep :
             {std::size_t(0), std::size_t(10), std::size_t(39), std::size_t(40), std::size_t(64), std::size_t(1000),
              pack.size() / 2, pack.size() - kFooter - 1, pack.size() - kFooter, pack.size() - 1}) {
            CAPTURE(keep);
            Bytes cut(pack.begin(), pack.begin() + std::ptrdiff_t(keep));
            CHECK(!open_bytes(std::move(cut), o).ok());
        }
        // Bytes added at the end are damage too.
        Bytes longer = pack;
        longer.insert(longer.end(), 5, 0);
        CHECK(!open_bytes(std::move(longer), o).ok());
    }
}

TEST_CASE("pack v3: requireSignature and the trusted keys") {
    // An unsigned pack: plain (format 2) and encrypted only.
    for (const Mode mode : {kPlain, kEnc}) {
        const Bytes pack = sample_pack(mode);
        PackOpenOptions o = options_for(mode, true);
        o.trustedKeys = {public_of()};
        auto r = open_bytes(pack, o);
        REQUIRE(!r.ok());
        CHECK(pack_error_kind(r.error()) == PackErrorKind::NotSigned);
        o.requireSignature = false;
        CHECK(open_bytes(pack, o).ok());
    }
    const Bytes signedPack = sample_pack(kBoth);
    // A signer that is not trusted.
    PackOpenOptions other = options_for(kBoth, true);
    other.trustedKeys = {public_of(5)};
    auto untrusted = open_bytes(signedPack, other);
    REQUIRE(!untrusted.ok());
    CHECK(pack_error_kind(untrusted.error()) == PackErrorKind::UntrustedSigner);
    CHECK(untrusted.error().message.find(crypto::hex_encode(crypto::key_id_of(public_of()))) != std::string::npos);
    // No trusted key at all, and the signature is demanded.
    PackOpenOptions noKeys = options_for(kBoth, true);
    noKeys.trustedKeys.clear();
    auto nobody = open_bytes(signedPack, noKeys);
    REQUIRE(!nobody.ok());
    CHECK(pack_error_kind(nobody.error()) == PackErrorKind::UntrustedSigner);
    // Not demanded: it opens, unverified (the block hashes still guard against damage).
    other.requireSignature = false;
    auto lenient = open_bytes(signedPack, other);
    REQUIRE(lenient.ok());
    CHECK(!lenient.value()->signature_verified());
    CHECK(lenient.value()->signer().has_value());
    check_all_files(*lenient.value());
    // Several trusted keys: the right one is picked by id.
    PackOpenOptions many = options_for(kBoth, true);
    many.trustedKeys = {public_of(5), public_of(), public_of(9)};
    auto okMany = open_bytes(signedPack, many);
    REQUIRE(okMany.ok());
    CHECK(okMany.value()->signature_verified());
    // A pack signed by a key we trust but changed afterwards: refused even without requireSignature.
    Bytes bad = signedPack;
    bad[std::size_t(index_offset(bad) + index_size(bad)) + 30] ^= 0x01;
    PackOpenOptions soft = options_for(kBoth, false);
    auto mismatch = open_bytes(bad, soft);
    REQUIRE(!mismatch.ok());
    CHECK(pack_error_kind(mismatch.error()) == PackErrorKind::Tampered);
}

TEST_CASE("pack v3: a signer that fails or returns garbage stops the write and leaves no file") {
    Scratch s;
    PackWriter w;
    REQUIRE(w.add_bytes("x.txt", Bytes{1}).ok());
    w.set_signer([](std::span<const std::uint8_t>) -> Result<Bytes> { return make_error("no private key here", "x"); });
    auto r = w.write(s.pak());
    REQUIRE(!r.ok());
    CHECK(r.error().message.find("no private key here") != std::string::npos);
    CHECK(!stdfs::exists(s.pak()));
    CHECK(!stdfs::exists(s.dir / "game.pak.tmp"));
    w.set_signer([](std::span<const std::uint8_t>) -> Result<Bytes> { return Bytes{1, 2, 3}; });
    CHECK(!w.write(s.pak()).ok());
    CHECK(!stdfs::exists(s.dir / "game.pak.tmp"));
}

TEST_CASE("pack v3: DirectStorage is not available for an encrypted or signed pack") {
    Scratch s;
    REQUIRE(write_sample(s.pak(), kBoth, Codec::GDeflate).ok());
    auto opened = PackReader::open(s.pak(), options_for(kBoth));
    REQUIRE(opened.ok());
    CHECK(!opened.value()->direct_storage_possible());
    auto layout = opened.value()->range_layout("assets/big.txt", 0, 10);
    REQUIRE(!layout.ok());
    CHECK(layout.error().message.find("Not available") != std::string::npos);
    check_all_files(*opened.value());  // every read takes the CPU path
    CHECK(opened.value()->counters().directBlocks == 0);

    REQUIRE(write_sample(s.dir / "plain.pak", kPlain, Codec::GDeflate).ok());
    auto plain = PackReader::open(s.dir / "plain.pak");
    REQUIRE(plain.ok());
    CHECK(plain.value()->direct_storage_possible());
    CHECK(plain.value()->range_layout("assets/big.txt", 0, 10).ok());
}

TEST_CASE("pack v3: fs::mount_pack takes the options") {
    Scratch s;
    REQUIRE(write_sample(s.pak(), kBoth).ok());
    fs::set_project_root(s.dir / "game");
    auto without = fs::mount_pack(s.pak());
    REQUIRE(!without.ok());
    CHECK(pack_error_kind(without.error()) == PackErrorKind::KeyMissing);
    CHECK(!fs::pack_mounted());
    PackOpenOptions wrong = options_for(kBoth);
    wrong.key = test_key(3);
    auto bad = fs::mount_pack(s.pak(), wrong);
    REQUIRE(!bad.ok());
    CHECK(pack_error_kind(bad.error()) == PackErrorKind::WrongKey);
    REQUIRE(fs::mount_pack(s.pak(), options_for(kBoth, true)).ok());
    CHECK(fs::pack_mounted());
    CHECK(fs::exists("scenes/main.scene.json"));
    auto data = fs::read_bytes("assets/noise.bin");
    REQUIRE(data.ok());
    CHECK(data.value() == Sample().files[1].second);
    auto view = fs::read_view("assets/noise.bin");
    REQUIRE(view.ok());
    CHECK(view.value().size() == 2 * B + 10);
    fs::unmount_pack();
}

TEST_CASE("pack v3: requireEncryption refuses a pack that is not encrypted, even with a key") {
    // A plain pack ignores the key it is given, so without the demand an encrypt-only player would run it.
    for (const Mode mode : {kPlain, kSign}) {
        const Bytes pack = sample_pack(mode);
        PackOpenOptions o = options_for(mode);
        o.key = test_key();
        CHECK(open_bytes(pack, o).ok());
        o.requireEncryption = true;
        auto refused = open_bytes(pack, o);
        REQUIRE(!refused.ok());
        CHECK(pack_error_kind(refused.error()) == PackErrorKind::WrongKey);
        CHECK(refused.error().message.find("not encrypted") != std::string::npos);
    }
    for (const Mode mode : {kEnc, kBoth}) {
        PackOpenOptions o = options_for(mode);
        o.requireEncryption = true;
        CHECK(open_bytes(sample_pack(mode), o).ok());
    }
}

TEST_CASE("pack v3: the tamper handler hears a changed block read through fs, once per failed read, and only that") {
    Scratch s;
    REQUIRE(write_sample(s.pak(), kBoth).ok());
    Bytes pack = read_file(s.pak());
    pack[kHeaderV3] ^= 0x01;  // the only block of a/one.bin
    {
        std::ofstream out(s.pak(), std::ios::binary | std::ios::trunc);
        out.write(reinterpret_cast<const char*>(pack.data()), std::streamsize(pack.size()));
    }
    fs::set_project_root(s.dir / "game");
    REQUIRE(fs::mount_pack(s.pak(), options_for(kBoth, true)).ok());
    std::vector<std::string> heard;
    // Whatever way the case ends (a failed REQUIRE too), the handler that points at `heard` and the mount are gone.
    struct HandlerReset {
        ~HandlerReset() {
            fs::set_pack_tamper_handler({});
            fs::unmount_pack();
        }
    } handlerReset;
    fs::set_pack_tamper_handler([&](const Error& e) { heard.push_back(e.message); });
    CHECK(fs::read_bytes("empty.txt").ok());
    CHECK(fs::read_bytes("scenes/main.scene.json").ok());
    CHECK(fs::read_bytes("missing.bin").ok() == false);
    CHECK(heard.empty());  // a missing file and good blocks are not tampering
    CHECK(!fs::read_bytes("a/one.bin").ok());
    REQUIRE(heard.size() == 1);
    CHECK(pack_error_kind(Error{heard[0], ""}) == PackErrorKind::Tampered);
    CHECK(!fs::read_view("a/one.bin").ok());
    CHECK(!fs::read_text("a/one.bin").ok());
    CHECK(heard.size() == 3);
    fs::set_pack_tamper_handler({});
    CHECK(!fs::read_bytes("a/one.bin").ok());
    CHECK(heard.size() == 3);
}

TEST_CASE("pack v3: fs::mount_pack takes a pack that is open already") {
    Scratch s;
    REQUIRE(write_sample(s.pak(), kBoth).ok());
    fs::set_project_root(s.dir / "game");
    CHECK(!fs::mount_pack(std::shared_ptr<const PackReader>()).ok());
    auto reader = PackReader::open(s.pak(), options_for(kBoth, true));
    REQUIRE(reader.ok());
    REQUIRE(fs::mount_pack(reader.value()).ok());
    CHECK(fs::pack_mounted());
    CHECK(fs::exists("scenes/main.scene.json"));
    fs::unmount_pack();
}

TEST_CASE("pack v3: the index of an encrypted pack hides the file table") {
    const Bytes pack = sample_pack(kEnc);
    for (const char* needle : {"a/one.bin", "assets", "noise.bin", "main.scene.json", ".json"})
        CHECK(!contains_bytes(pack, needle));
    // The data is not readable either: the plaintext of a text file does not appear.
    CHECK(!contains_bytes(pack, "entity "));
    const Bytes plain = sample_pack(kSign, Codec::Store);
    CHECK(contains_bytes(plain, "entity "));  // signed only: readable, as a stored pack is
}

// The v3 seeds of the pak fuzz target (tools/fuzz/corpus/pak/v3_*.pak) were written with these keys; the target reads them
// with the same ones. FA_WRITE_PACK_SEEDS=<folder> rewrites the files there (they differ at every run: the salt is random).
TEST_CASE("pack v3: the fuzz seeds open with the fuzz target's key and public key") {
    const auto make = [&](const stdfs::path& out, Mode mode, bool cut) {
        PackWriter w;
        REQUIRE(w.add_bytes("scenes/main.scene.json", text_bytes(3000), Codec::Lz4).ok());
        REQUIRE(w.add_bytes("assets/hero.bin", noise_bytes(700, 5), Codec::Store).ok());
        REQUIRE(w.add_bytes("docs/readme.txt", text_bytes(1500, 2), Codec::Zstd).ok());
        REQUIRE(w.add_bytes("empty.txt", {}).ok());
        if (mode.encrypt) w.set_encryption(test_key());
        if (mode.sign) w.set_signer(signer());
        REQUIRE(w.write(out).ok());
        if (cut) {
            Bytes b = read_file(out);
            b.resize(b.size() - 40);
            std::ofstream(out, std::ios::binary | std::ios::trunc)
                .write(reinterpret_cast<const char*>(b.data()), std::streamsize(b.size()));
        }
    };
    CHECK(crypto::hex_encode(public_of()) == "e4030998cfd5ad1723c169f956aa0b9eb8619b5992bd612c2af428ebc79f8df0");
    if (const char* dir = std::getenv("FA_WRITE_PACK_SEEDS")) {
        make(stdfs::path(dir) / "v3_encrypted_signed.pak", kBoth, false);
        make(stdfs::path(dir) / "v3_encrypted.pak", kEnc, false);
        make(stdfs::path(dir) / "v3_signed.pak", kSign, false);
        make(stdfs::path(dir) / "v3_signed_cut.pak", kSign, true);
    }
    const stdfs::path corpus = stdfs::path(FA_REPO_ROOT) / "tools" / "fuzz" / "corpus" / "pak";
    struct Seed {
        const char* name;
        Mode mode;
        bool opens;
    };
    for (const Seed& seed : {Seed{"v3_encrypted_signed.pak", kBoth, true}, Seed{"v3_encrypted.pak", kEnc, true},
                             Seed{"v3_signed.pak", kSign, true}, Seed{"v3_signed_cut.pak", kSign, false}}) {
        CAPTURE(seed.name);
        auto opened = PackReader::open(corpus / seed.name, options_for(seed.mode, seed.mode.sign));
        CHECK(opened.ok() == seed.opens);
        if (!opened.ok()) continue;
        CHECK(opened.value()->file_count() == 4);
        CHECK(opened.value()->read("scenes/main.scene.json").value() == text_bytes(3000));
        CHECK(opened.value()->read("assets/hero.bin").value() == noise_bytes(700, 5));
    }
}

// ---- The key check, the block hash of a signed pack, and the index parser of format 3 ---------------------------------------

namespace {

void put_le(Bytes& out, std::uint64_t v, int n) {
    for (int i = 0; i < n; ++i) out.push_back(std::uint8_t(v >> (8 * i)));
}

crypto::Nonce nonce_of(std::uint8_t domain, std::uint64_t counter) {
    crypto::Nonce n{};
    n[0] = domain;
    for (int i = 0; i < 8; ++i) n[4 + std::size_t(i)] = std::uint8_t(counter >> (8 * i));
    return n;
}

// A format 3 header as the writer lays it out (40 bytes): `salt` is zeros in a signed-only pack.
Bytes forged_header(Mode mode) {
    Bytes h = {'F', 'A', 'P', 'A', 'C', 'K', '\r', '\n'};
    put_le(h, 3, 4);
    put_le(h, (mode.encrypt ? kPackFlagEncrypted : 0u) | (mode.sign ? kPackFlagSigned : 0u), 4);
    h.insert(h.end(), 16, std::uint8_t(mode.encrypt ? 0x5a : 0x00));
    Bytes check(8, 0);
    if (mode.encrypt)
        check = crypto::hkdf_sha256(test_key(), {}, crypto::as_bytes("FactorIA pack key check"), 8).value();
    h.insert(h.end(), check.begin(), check.end());
    return h;
}

crypto::Key forged_data_key(const Bytes& header) {
    const auto okm = crypto::hkdf_sha256(test_key(), crypto::ByteView(header.data() + 16, 16),
                                         crypto::as_bytes("FactorIA pack data key v3"), crypto::kKeySize)
                         .value();
    crypto::Key key;
    std::copy(okm.begin(), okm.end(), key.begin());
    return key;
}

Bytes block_aad_of(const Bytes& header, std::uint32_t index, bool raw) {
    Bytes aad = header;
    aad.push_back('B');
    put_le(aad, index, 4);
    aad.push_back(raw ? 1 : 0);
    return aad;
}

// KEEP IN SYNC with forge_v3 in tools/fuzz/targets/pak.cpp (the v3_forged_*.bin seeds are inputs of that forger).
// A whole format 3 pack from a data region and the (plain) index body, which the test writes byte by byte: the way to reach
// the index parser with an index the writer would never write.
Bytes forge_pack(Mode mode, const Bytes& data, const Bytes& indexBody) {
    Bytes header = forged_header(mode);
    Bytes stored = indexBody;
    if (mode.encrypt) {
        Bytes aad = header;
        aad.push_back('I');
        stored = crypto::aead_seal(forged_data_key(header), nonce_of(1, 0), aad, indexBody).value();
    }
    Bytes pack = header;
    pack.insert(pack.end(), data.begin(), data.end());
    const std::uint64_t indexOffset = pack.size();
    pack.insert(pack.end(), stored.begin(), stored.end());
    if (mode.sign) {
        const char domain[] = "FactorIA pack signature v3\n";
        Bytes message(domain, domain + sizeof domain - 1);
        message.insert(message.end(), header.begin(), header.end());
        put_le(message, indexOffset, 8);
        message.insert(message.end(), stored.begin(), stored.end());
        const Bytes sig = signer()(message).value();
        pack.insert(pack.end(), sig.begin(), sig.end());
    }
    put_le(pack, indexOffset, 8);
    put_le(pack, stored.size(), 8);
    pack.insert(pack.end(), {'F', 'A', 'P', 'K', 'E', 'N', 'D', '!'});
    return pack;
}

const char kForgedPath[] = "dir/hello.txt";
const Bytes kForgedPayload = {'h', 'e', 'l', 'l', 'o', ' ', 'p', 'a', 'c', 'k'};

// The data region and the index body of a pack with one stored file, one block.
void forged_one_file(Mode mode, Bytes& data, Bytes& body) {
    const Bytes header = forged_header(mode);
    data = kForgedPayload;
    if (mode.encrypt)
        data = crypto::aead_seal(forged_data_key(header), nonce_of(0, 0), block_aad_of(header, 0, true), kForgedPayload)
                   .value();
    body.clear();
    const std::string path = kForgedPath;
    put_le(body, 1, 4);  // files
    put_le(body, kPackBlockSize, 4);
    put_le(body, 1, 4);  // blocks
    put_le(body, path.size(), 2);
    body.insert(body.end(), path.begin(), path.end());
    body.push_back(std::uint8_t(Codec::Store));
    put_le(body, kForgedPayload.size(), 8);
    put_le(body, kHeaderV3, 8);  // offset
    put_le(body, data.size(), 8);
    put_le(body, 0, 4);  // first block
    put_le(body, std::uint32_t(data.size()) | (1u << 31), 4);
    if (mode.sign) {
        const auto d = crypto::sha256(data);
        body.insert(body.end(), d.begin(), d.end());
    } else {
        put_le(body, pack_checksum(data), 4);
    }
}

}  // namespace

TEST_CASE("pack v3: changing any byte of the key check is a changed pack, not a wrong key") {
    for (const Mode mode : {kEnc, kBoth}) {
        CAPTURE(mode.encrypt);
        CAPTURE(mode.sign);
        const Bytes pack = sample_pack(mode);
        const PackOpenOptions o = options_for(mode, mode.sign);
        REQUIRE(open_bytes(pack, o).ok());
        for (std::size_t at = 32; at < 40; ++at) {
            for (const std::uint8_t flip : {std::uint8_t(0x01), std::uint8_t(0x80), std::uint8_t(0xff)}) {
                CAPTURE(at);
                Bytes bad = pack;
                bad[at] ^= flip;
                auto r = open_bytes(bad, o);
                REQUIRE(!r.ok());
                CHECK(pack_error_kind(r.error()) == PackErrorKind::Tampered);
            }
        }
        // Another key is still a wrong key, with the check as written and with the check changed as well.
        PackOpenOptions other = o;
        other.key = test_key(9);
        auto wrong = open_bytes(pack, other);
        REQUIRE(!wrong.ok());
        CHECK(pack_error_kind(wrong.error()) == PackErrorKind::WrongKey);
        if (!mode.sign) {  // a signed pack's header is covered by the signature, which refuses first
            Bytes bad = pack;
            bad[35] ^= 0x01;
            auto both = open_bytes(bad, other);
            REQUIRE(!both.ok());
            CHECK(pack_error_kind(both.error()) == PackErrorKind::WrongKey);
        }
    }
}

TEST_CASE("pack v3: a block sealed again with the pack key is refused in a signed pack") {
    // The pack key ships with the game, so whoever has it can seal other bytes for a block: the tag opens. Only the SHA-256 in
    // the signed index ties the block to the publisher, which is why an encrypted AND signed pack checks it too.
    for (const Mode mode : {kEnc, kBoth}) {
        CAPTURE(mode.encrypt);
        CAPTURE(mode.sign);
        Bytes pack = sample_pack(mode);
        const Bytes header(pack.begin(), pack.begin() + kHeaderV3);
        // a/one.bin is the first file in the data: block 0, raw, one byte.
        const Bytes forgedPlain = {0x43};
        const Bytes sealed =
            crypto::aead_seal(forged_data_key(header), nonce_of(0, 0), block_aad_of(header, 0, true), forgedPlain)
                .value();
        REQUIRE(sealed.size() == 1 + crypto::kTagSize);
        std::copy(sealed.begin(), sealed.end(), pack.begin() + std::ptrdiff_t(kHeaderV3));
        auto opened = open_bytes(pack, options_for(mode, mode.sign));
        REQUIRE(opened.ok());
        auto r = opened.value()->read("a/one.bin");
        REQUIRE(!r.ok());  // the block's SHA-256 (signed) or XXH32 (encrypted only) no longer matches the index
        CHECK(pack_error_kind(r.error()) == PackErrorKind::Tampered);
        CHECK(!opened.value()->check_stored("a/one.bin", 0, 1).ok());
        // The counters: the hash of a signed pack was computed for the refused block, and the tag was never tried.
        const auto c = opened.value()->counters();
        CHECK(c.bytesHashed ==
              (mode.sign ? std::uint64_t(1 + crypto::kTagSize) * 2 : 0u));  // the read and check_stored
        CHECK(c.bytesDecrypted == 0);
    }
}

TEST_CASE("pack v3: a forged one-file pack reads, and the index parser refuses what is cut or hostile") {
    for (const Mode mode : {kEnc, kSign, kBoth}) {
        CAPTURE(mode.encrypt);
        CAPTURE(mode.sign);
        Bytes data, body;
        forged_one_file(mode, data, body);
        {  // the forger makes a pack the reader accepts
            auto opened = open_bytes(forge_pack(mode, data, body), options_for(mode, mode.sign));
            REQUIRE(opened.ok());
            auto r = opened.value()->read(kForgedPath);
            REQUIRE(r.ok());
            CHECK(r.value() == kForgedPayload);
        }
        // An index cut at any length is refused, never read past its end.
        for (std::size_t n = 0; n < body.size(); ++n) {
            CAPTURE(n);
            const Bytes cut(body.begin(), body.begin() + std::ptrdiff_t(n));
            CHECK(!open_bytes(forge_pack(mode, data, cut), options_for(mode, mode.sign)).ok());
        }
        // Every byte of the index set to 0x00 and to 0xff (counts, block size, path length, codec, sizes, offsets, block
        // words): the pack opens or says why it does not; when it opens, reading its files does not run past anything.
        std::size_t refused = 0;
        for (std::size_t at = 0; at < body.size(); ++at) {
            for (const std::uint8_t value : {std::uint8_t(0x00), std::uint8_t(0xff)}) {
                if (body[at] == value) continue;
                Bytes hostile = body;
                hostile[at] = value;
                auto opened = open_bytes(forge_pack(mode, data, hostile), options_for(mode, mode.sign));
                if (!opened.ok()) {
                    refused++;
                    continue;
                }
                for (const std::string& path : opened.value()->list("", true)) (void)opened.value()->read(path);
            }
        }
        CHECK(refused > body.size() / 2);  // most single-byte changes of the index are not a valid pack
    }
}

// The seeds v3_forged_*.bin of the pak fuzz target are the plain index of a pack the target seals and signs itself (byte 0:
// 0 encrypted, 1 signed, 2 both; byte 1: the data region in 16-byte units; then the data and the index body).
TEST_CASE("pack v3: the forged fuzz seeds reach the index parser") {
    const stdfs::path corpus = stdfs::path(FA_REPO_ROOT) / "tools" / "fuzz" / "corpus" / "pak";
    struct Seed {
        const char* name;
        Mode mode;
    };
    for (const Seed& seed : {Seed{"v3_forged_encrypted.bin", kEnc}, Seed{"v3_forged_signed.bin", kSign},
                             Seed{"v3_forged_both.bin", kBoth}}) {
        CAPTURE(seed.name);
        const Bytes in = read_file(corpus / seed.name);
        REQUIRE(in.size() > 2);
        const std::size_t dataSize = std::size_t(in[1]) * 16;
        REQUIRE(in.size() > 2 + dataSize);
        const Bytes data(in.begin() + 2, in.begin() + 2 + std::ptrdiff_t(dataSize));
        const Bytes body(in.begin() + 2 + std::ptrdiff_t(dataSize), in.end());
        auto opened = open_bytes(forge_pack(seed.mode, data, body), options_for(seed.mode, seed.mode.sign));
        REQUIRE(opened.ok());
        CHECK(opened.value()->contains("dir/hello.txt"));
        if (!seed.mode.encrypt) {  // sealed data would need a real seal; the signed one is stored and hashed
            auto r = opened.value()->read("dir/hello.txt");
            REQUIRE(r.ok());
            CHECK(r.value() == Bytes(data.begin(), data.end()));
        }
    }
}
