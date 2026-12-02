// PackReader::open_descriptor: a pack that lies inside a larger open file (the game.pak asset of an Android APK), read in
// place at an offset that is not a page boundary, mapped or by positional reads, plain, encrypted and signed.
#include <doctest.h>

#include <cstdint>
#include <filesystem>
#include <fstream>
#include <iterator>
#include <string>
#include <vector>

#include "fa/core/crypto.h"
#include "fa/core/detail/ed25519_internal.h"
#include "fa/core/fs.h"
#include "fa/core/pack.h"

#if !defined(_WIN32)
#include <fcntl.h>
#include <unistd.h>
#endif

using namespace fa;
namespace stdfs = std::filesystem;
using Bytes = std::vector<std::uint8_t>;

#if !defined(_WIN32)  // the region is an open descriptor: the tests open one with open(2)
namespace {

struct Dir {
    stdfs::path dir = fs::make_temp_dir("fa_test_pack_region").value();
    ~Dir() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
};

Bytes read_file(const stdfs::path& p) {
    std::ifstream in(p, std::ios::binary);
    return Bytes(std::istreambuf_iterator<char>(in), {});
}

crypto::Key region_key() {
    crypto::Key k;
    for (std::size_t i = 0; i < k.size(); ++i) k[i] = std::uint8_t(9 + 5 * i);
    return k;
}
crypto::Ed25519Seed region_seed() {
    crypto::Ed25519Seed s;
    for (std::size_t i = 0; i < s.size(); ++i) s[i] = std::uint8_t(3 + 11 * i);
    return s;
}

Bytes game_file(std::size_t n, std::uint32_t seed) {
    Bytes out(n);
    std::uint32_t k = seed;
    for (auto& b : out) {
        k = k * 1664525u + 1013904223u;
        b = std::uint8_t((k >> 24) % 7 == 0 ? k >> 24 : 'a' + (k >> 28));  // partly compressible
    }
    return out;
}

// Writes a pack, then a file with `before` junk bytes, the pack and `after` junk bytes. Returns the pack's bytes.
struct Region {
    stdfs::path file;
    std::uint64_t offset = 0, length = 0;
    Bytes pack;
};
Region make_region(const stdfs::path& dir, bool encrypt, bool sign, std::size_t before, std::size_t after) {
    PackWriter w;
    REQUIRE(w.add_bytes("scenes/main.scene.json", game_file(200000, 1)).ok());
    REQUIRE(w.add_bytes("small.txt", Bytes{'h', 'i'}).ok());
    if (encrypt) w.set_encryption(region_key());
    const auto seed = region_seed();
    const auto publicKey = crypto::detail::ed25519_public_from_seed(seed);
    if (sign)
        w.set_signer([seed, publicKey](std::span<const std::uint8_t> message) -> Result<Bytes> {
            return crypto::encode_signature_file(crypto::key_id_of(publicKey),
                                                 crypto::detail::ed25519_sign_with_seed(seed, message));
        });
    REQUIRE(w.write(dir / "game.pak").ok());
    Region r;
    r.pack = read_file(dir / "game.pak");
    r.length = r.pack.size();
    r.offset = before;
    Bytes all = game_file(before, 77);
    all.insert(all.end(), r.pack.begin(), r.pack.end());
    const Bytes tail = game_file(after, 78);
    all.insert(all.end(), tail.begin(), tail.end());
    r.file = dir / "apk.bin";
    std::ofstream out(r.file, std::ios::binary);
    out.write(reinterpret_cast<const char*>(all.data()), std::streamsize(all.size()));
    return r;
}

int open_fd(const stdfs::path& p) { return ::open(p.c_str(), O_RDONLY | O_CLOEXEC); }

PackOpenOptions options_of(bool encrypt, bool sign, bool map) {
    PackOpenOptions o;
    o.map = map;
    if (encrypt) o.key = region_key();
    if (sign) {
        o.trustedKeys = {crypto::detail::ed25519_public_from_seed(region_seed())};
        o.requireSignature = true;
    }
    return o;
}

}  // namespace

TEST_CASE("pack region: a pack inside a file reads like the pack file, mapped or not, at an unaligned offset") {
    Dir d;
    const struct {
        bool encrypt, sign;
    } modes[] = {{false, false}, {true, false}, {false, true}, {true, true}};
    for (const auto& mode : modes) {
        CAPTURE(mode.encrypt);
        CAPTURE(mode.sign);
        // 5001 junk bytes in front (neither a page nor an allocation granularity multiple), a tail after the pack.
        const Region r = make_region(d.dir, mode.encrypt, mode.sign, 5001, 3333);
        auto direct = PackReader::open(d.dir / "game.pak", options_of(mode.encrypt, mode.sign, true));
        REQUIRE(direct.ok());
        for (const bool map : {true, false}) {
            CAPTURE(map);
            const int fd = open_fd(r.file);
            REQUIRE(fd >= 0);
            auto opened = PackReader::open_descriptor(fd, r.offset, r.length, "game.pak (inside apk.bin)",
                                                      options_of(mode.encrypt, mode.sign, map));
            REQUIRE(opened.ok());
            const auto& pack = *opened.value();
            CHECK(pack.file_count() == 2);
            CHECK(pack.is_encrypted() == mode.encrypt);
            CHECK(pack.signature_verified() == mode.sign);
            for (const char* name : {"scenes/main.scene.json", "small.txt"}) {
                auto a = pack.read(name);
                auto b = direct.value()->read(name);
                REQUIRE(a.ok());
                REQUIRE(b.ok());
                CHECK(a.value() == b.value());
            }
            auto range = pack.read_range("scenes/main.scene.json", 70000, 100);
            REQUIRE(range.ok());
            const Bytes content = game_file(200000, 1);
            CHECK(range.value() == Bytes(content.begin() + 70000, content.begin() + 70100));
            auto view = pack.view("small.txt");
            REQUIRE(view.ok());
            CHECK(view.value().size() == 2);
            if (auto layout = pack.range_layout("small.txt", 0, 2); layout.ok()) CHECK(layout.value().packFile.empty());
        }
    }
}

TEST_CASE("pack region: it mounts in the file system and the descriptor closes with the last reader") {
    Dir d;
    const Region r = make_region(d.dir, false, false, 12345, 0);
    const int fd = open_fd(r.file);
    REQUIRE(fd >= 0);
    {
        auto opened = PackReader::open_descriptor(fd, r.offset, r.length, "game.pak");
        REQUIRE(opened.ok());
        REQUIRE(fs::mount_pack(opened.value()).ok());
        auto text = fs::read_bytes("small.txt");
        REQUIRE(text.ok());
        CHECK(text.value() == Bytes{'h', 'i'});
        fs::unmount_pack();
        CHECK(::fcntl(fd, F_GETFD) != -1);  // `opened` still holds the pack
    }
    CHECK(::fcntl(fd, F_GETFD) == -1);  // closed with the reader
}

TEST_CASE("pack region: a wrong length, a flipped byte and a wrong key are errors, and the descriptor is closed") {
    Dir d;
    const Region r = make_region(d.dir, true, true, 777, 100);
    {
        // The pack cut short: its footer is not where the length says.
        const int fd = open_fd(r.file);
        auto cut = PackReader::open_descriptor(fd, r.offset, r.length - 10, "cut.pak", options_of(true, true, true));
        CHECK(!cut.ok());
        CHECK(::fcntl(fd, F_GETFD) == -1);
    }
    {
        // A length that reaches past the end of the file: the footer is never found.
        const int fd = open_fd(r.file);
        auto past = PackReader::open_descriptor(fd, r.offset, r.length + 100, "past.pak", options_of(true, true, true));
        CHECK(!past.ok());
    }
    {
        const int fd = open_fd(r.file);
        auto none = PackReader::open_descriptor(fd, ~std::uint64_t(0) - 5, 100, "huge.pak");
        CHECK(!none.ok());
        CHECK(::fcntl(fd, F_GETFD) == -1);
        CHECK(!PackReader::open_descriptor(-1, 0, 100, "none.pak").ok());
    }
    {
        // Wrong key.
        const int fd = open_fd(r.file);
        PackOpenOptions wrong = options_of(true, true, true);
        (*wrong.key)[0] ^= 1;
        auto opened = PackReader::open_descriptor(fd, r.offset, r.length, "wrong.pak", wrong);
        CHECK(!opened.ok());
        CHECK(pack_error_kind(opened.error()) != PackErrorKind::Other);
    }
    {
        // A flipped byte inside the pack's data: the block is refused when it is read (the open itself may pass).
        const Region copy = make_region(d.dir, true, true, 777, 100);
        {
            std::fstream f(copy.file, std::ios::in | std::ios::out | std::ios::binary);
            f.seekp(std::streamoff(copy.offset + 200));
            char c = 0;
            f.seekg(std::streamoff(copy.offset + 200));
            f.read(&c, 1);
            c = char(c ^ 0x40);
            f.seekp(std::streamoff(copy.offset + 200));
            f.write(&c, 1);
        }
        const int fd = open_fd(copy.file);
        auto opened =
            PackReader::open_descriptor(fd, copy.offset, copy.length, "flipped.pak", options_of(true, true, true));
        bool refused = !opened.ok();
        if (opened.ok()) {
            auto read = opened.value()->read("scenes/main.scene.json");
            refused = !read.ok();
            if (!read.ok()) CHECK(pack_error_kind(read.error()) == PackErrorKind::Tampered);
        }
        CHECK(refused);
    }
}
#endif
