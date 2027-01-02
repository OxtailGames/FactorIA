// Uncompressed KTX2 files with a level index (fa/core/ktx2_file.h), what a streamed texture is stored as.
#include <doctest.h>

#include <cstring>
#include <filesystem>

#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/ktx2_file.h"

using namespace fa;

namespace {

Image checker(int w, int h) {
    Image img;
    img.width = w;
    img.height = h;
    img.rgba.resize(std::size_t(w) * std::size_t(h) * 4);
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) {
            std::uint8_t* p = &img.rgba[(std::size_t(y) * std::size_t(w) + std::size_t(x)) * 4];
            p[0] = std::uint8_t(x * 7);
            p[1] = std::uint8_t(y * 5);
            p[2] = std::uint8_t(((x / 4 + y / 4) % 2) * 255);
            p[3] = std::uint8_t(255 - x);
        }
    return img;
}

std::vector<std::uint8_t> file_of(const Image& img, bool zstd, const std::string& source = {}) {
    RawKtx2Options options;
    options.zstd = zstd;
    options.source = source;
    auto bytes = encode_ktx2_rgba(mip_chain(img), options);
    REQUIRE(bytes.ok());
    return *bytes;
}

Result<Ktx2Info> info_of(const std::vector<std::uint8_t>& file, const ImportLimits& limits = {}) {
    return read_ktx2_info(ktx2_memory_reader(file.data(), file.size()), file.size(), limits, "picture");
}

void poke(std::vector<std::uint8_t>& file, std::size_t at, std::uint64_t value, int bytes) {
    for (int i = 0; i < bytes; ++i) file[at + std::size_t(i)] = std::uint8_t(value >> (8 * i));
}

}  // namespace

TEST_CASE("ktx2 file: every level comes back bit for bit, packed or not, and can be read on its own") {
    const Image img = checker(200, 120);
    const std::vector<Image> chain = mip_chain(img);
    for (const bool zstd : {false, true}) {
        CAPTURE(zstd);
        const auto file = file_of(img, zstd, "abc123");
        CHECK(is_raw_ktx2(file.data(), file.size()));
        auto info = info_of(file);
        REQUIRE(info.ok());
        CHECK(info->width == 200);
        CHECK(info->height == 120);
        CHECK(info->source == "abc123");
        CHECK(info->levels.size() == chain.size());
        CHECK(int(chain.size()) == full_mip_levels(200, 120));
        for (const int first : {0, 1, int(chain.size()) - 1}) {
            CAPTURE(first);
            std::uint64_t asked = 0;
            const Ktx2Reader inner = ktx2_memory_reader(file.data(), file.size());
            const Ktx2Reader counting = [&](std::uint64_t offset, std::uint64_t size) {
                asked += size;
                return inner(offset, size);
            };
            auto pixels = read_raw_levels(counting, *info, first, {}, "picture");
            REQUIRE(pixels.ok());
            CHECK(pixels->width == chain[std::size_t(first)].width);
            CHECK(pixels->height == chain[std::size_t(first)].height);
            REQUIRE(pixels->levels.size() == chain.size() - std::size_t(first));
            for (std::size_t i = 0; i < pixels->levels.size(); ++i)
                CHECK(pixels->levels[i] == chain[std::size_t(first) + i].rgba);
            std::uint64_t stored = 0;
            for (std::size_t i = std::size_t(first); i < info->levels.size(); ++i) stored += info->levels[i].length;
            CHECK(asked == stored);  // nothing of the levels above `first` is read
        }
    }
}

TEST_CASE("ktx2 file: the readers of pictures take it as they take a PNG") {
    const Image img = checker(96, 40);
    const auto file = file_of(img, true);
    auto whole = decode_image(file.data(), file.size());
    REQUIRE(whole.ok());
    CHECK(whole->rgba == img.rgba);
    auto size = image_size(file.data(), file.size());
    REQUIRE(size.ok());
    CHECK(size->width == 96);
    CHECK(size->height == 40);
    // The 16 bit reading of an 8 bit picture is the one a PNG of the same pixels gives.
    const std::vector<std::uint8_t> png = encode_png(img);
    auto fromPng = decode_gray16(png.data(), png.size());
    auto fromKtx = decode_gray16(file.data(), file.size());
    REQUIRE(fromPng.ok());
    REQUIRE(fromKtx.ok());
    CHECK(fromKtx->samples == fromPng->samples);

    // An export replaced picture.png by picture.png.ktx2: asking for the PNG finds it.
    const std::string dir = (std::filesystem::temp_directory_path() / "fa_ktx2_file_test").generic_string();
    std::filesystem::create_directories(dir);
    const std::string path = dir + "/picture.png";
    std::filesystem::remove(path);
    REQUIRE(fs::write_bytes(path + ".ktx2", file.data(), file.size()).ok());
    CHECK(picture_file(path) == path + ".ktx2");
    auto loaded = load_image(path);
    REQUIRE(loaded.ok());
    CHECK(loaded->rgba == img.rgba);
    CHECK(usable_texture_twin(path + ".ktx2"));
    // The PNG itself wins when it is there, and a twin that is not one of these is left alone.
    REQUIRE(fs::write_bytes(path, png.data(), png.size()).ok());
    CHECK(picture_file(path) == path);
    std::filesystem::remove(path);
    const std::vector<std::uint8_t> junk(64, 1);
    REQUIRE(fs::write_bytes(path + ".ktx2", junk.data(), junk.size()).ok());
    CHECK(picture_file(path) == path);
    std::filesystem::remove(path + ".ktx2");
}

TEST_CASE("ktx2 file: hostile headers and level indexes are errors, never a read outside or a huge allocation") {
    const Image img = checker(64, 64);
    const auto good = file_of(img, false);
    REQUIRE(info_of(good).ok());

    auto broken = [&](std::size_t at, std::uint64_t value, int bytes) {
        auto file = good;
        poke(file, at, value, bytes);
        auto info = info_of(file);
        CHECK_FALSE(info.ok());
        return info.ok() ? std::string() : info.error().message;
    };
    CHECK(broken(20, 0, 4).find("0 x 64") != std::string::npos);  // width
    CHECK_FALSE(broken(20, 0xFFFFFFFFu, 4).empty());              // over every limit
    CHECK_FALSE(broken(40, 0, 4).empty());                        // no levels
    CHECK(broken(40, 0x7FFFFFFF, 4).find("mip levels") != std::string::npos);
    CHECK_FALSE(broken(12, 44, 4).empty());                                 // another pixel format
    CHECK_FALSE(broken(44, 1, 4).empty());                                  // BasisLZ on raw pixels
    CHECK_FALSE(broken(36, 6, 4).empty());                                  // a cube map
    CHECK(broken(80, ~0ull, 8).find("outside") != std::string::npos);       // level 0 offset
    CHECK_FALSE(broken(80, 0, 8).empty());                                  // a level on top of the header
    CHECK(broken(88, ~0ull - 16, 8).find("outside") != std::string::npos);  // offset + length overflows
    CHECK_FALSE(broken(96, 1ull << 62, 8).empty());                         // unpacked size
    CHECK_FALSE(broken(52, 0xFFFFFFFFu, 4).empty());                        // data format descriptor
    CHECK_FALSE(broken(72, ~0ull, 8).empty());                              // supercompression data

    // Cut anywhere: an error or, past the last level asked for, the same pixels. Never a crash.
    for (std::size_t length = 0; length < good.size(); length += 37) {
        const std::vector<std::uint8_t> cut(good.begin(), good.begin() + std::ptrdiff_t(length));
        CHECK_FALSE(decode_raw_ktx2(cut.data(), cut.size(), {}, "cut").ok());
    }
    // A level that does not unpack.
    auto packed = file_of(img, true);
    auto info = info_of(packed);
    REQUIRE(info.ok());
    poke(packed, std::size_t(info->levels[0].offset), 0xDEADBEEF, 4);
    auto levels = read_raw_levels(ktx2_memory_reader(packed.data(), packed.size()), *info, 0, {}, "picture");
    REQUIRE_FALSE(levels.ok());
    CHECK(levels.error().message.find("level 0 does not unpack") != std::string::npos);

    // The import limits hold here too.
    ImportLimits limits;
    limits.maxImageSide = 32;
    CHECK_FALSE(info_of(good, limits).ok());
}
