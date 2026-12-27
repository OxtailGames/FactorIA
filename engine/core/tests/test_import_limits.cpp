#include <doctest.h>

#include <cstdint>
#include <string>
#include <string_view>

#include "fa/core/compress.h"
#include "fa/core/image.h"
#include "fa/core/import_limits.h"
#include "fa/core/import_limits_json.h"

using namespace fa;

namespace {
std::string both(const Error& e) { return e.message + " | " + e.hint; }
bool has(const std::string& text, const std::string& part) { return text.find(part) != std::string::npos; }
}  // namespace

TEST_CASE("import limits: the table lists every limit once and the defaults keep what the decoders always read") {
    const auto table = import_limit_table();
    REQUIRE(table.size() == 8);  // maxVirtualTexturePixels: pictures cut into pages have their own
    for (std::size_t i = 0; i < table.size(); ++i) {
        CHECK(std::size_t(table[i].id) == i);
        CHECK(std::string(table[i].measures).size() > 10);
    }
    const ImportLimits defaults;
    CHECK(defaults.maxImagePixels == kMaxImagePixels);
    CHECK(import_limit_value(defaults, ImportLimit::Layers) == defaults.maxLayers);
    CHECK(import_limits_to_json(defaults).empty());
}

TEST_CASE("import limits: an error names the file, what was measured, the limit and the setting that raises it") {
    ImportLimits limits;
    limits.maxImagePixels = 1000;
    CHECK(check_import_limit(limits, ImportLimit::ImagePixels, 1000, "a.png").ok());
    const auto over = check_image_size(limits, 30000, 20000, "assets/big.png");
    REQUIRE_FALSE(over.ok());
    const std::string text = both(over.error());
    CHECK(has(text, "assets/big.png"));
    CHECK(has(text, "30000 x 20000 pixels"));
    CHECK(has(text, "600.0 M"));
    CHECK(has(text, "maxImagePixels = 1000"));
    CHECK(has(text, "importLimits.maxImagePixels"));
    CHECK(is_import_limit_error(over.error()));
    // The side is checked first, and a huge product does not wrap.
    ImportLimits sides;
    sides.maxImageSide = 100;
    CHECK(has(both(check_image_size(sides, 101, 2, "x.png").error()), "maxImageSide = 100"));
    CHECK_FALSE(check_image_size(ImportLimits{}, 2000000000LL, 2000000000LL, "x.png").ok());
    // Byte limits print a unit.
    ImportLimits bytes;
    bytes.maxFileBytes = 1024;
    CHECK(has(both(check_import_limit(bytes, ImportLimit::FileBytes, 5u << 20, "m.glb").error()), "5.0 MiB"));
}

TEST_CASE("import limits: a deflate stream cannot claim more than 1032 times its size, and zlib_decompress checks "
          "before it allocates") {
    ImportLimits limits;
    CHECK(check_inflate_size(limits, 1000, 10, "f.psd").ok());
    const auto bomb = check_inflate_size(limits, 100000, 10, "f.psd");
    REQUIRE_FALSE(bomb.ok());
    CHECK(has(bomb.error().message, "f.psd"));
    CHECK_FALSE(is_import_limit_error(bomb.error()));

    const std::string z = zlib_compress(std::string(4096, 'a'));
    CHECK(zlib_decompress(z, 4096).ok());
    limits.maxDecompressedBytes = 1000;
    const auto cut = zlib_decompress(z, 4096, limits, "a.psd");
    REQUIRE_FALSE(cut.ok());
    CHECK(has(both(cut.error()), "maxDecompressedBytes = 1000"));
    CHECK(has(both(cut.error()), "a.psd"));
    // Unknown size: refused once the stream turns out bigger than the limit.
    CHECK_FALSE(zlib_decompress(z, 0, limits, "a.psd").ok());
    limits.maxDecompressedBytes = 5000;  // raising the setting lets it through
    CHECK(zlib_decompress(z, 0, limits, "a.psd").ok());
}

TEST_CASE("import limits: importLimits of factoria.json is read with a pointer, a did you mean and a range") {
    ImportLimits limits;
    REQUIRE(import_limits_from_json(Json::parse(R"({"maxLayers": 10, "maxNodes": 20})"), limits, "factoria.json").ok());
    CHECK(limits.maxLayers == 10);
    CHECK(limits.maxNodes == 20);
    CHECK(limits.maxVertices == ImportLimits{}.maxVertices);
    CHECK(import_limits_to_json(limits) == Json::parse(R"({"maxLayers": 10, "maxNodes": 20})"));

    ImportLimits other;
    const auto typo = import_limits_from_json(Json::parse(R"({"maxLayer": 10})"), other, "factoria.json");
    REQUIRE_FALSE(typo.ok());
    CHECK(has(typo.error().message, "factoria.json#/importLimits/maxLayer"));
    CHECK(has(typo.error().hint, "maxLayers"));
    CHECK_FALSE(import_limits_from_json(Json::parse(R"({"maxLayers": 0})"), other, "factoria.json").ok());
    CHECK_FALSE(import_limits_from_json(Json::parse(R"({"maxLayers": 1.5})"), other, "factoria.json").ok());
    CHECK_FALSE(import_limits_from_json(Json::parse(R"({"maxLayers": "10"})"), other, "factoria.json").ok());
    CHECK(other == ImportLimits{});  // a failed read changes nothing
}

TEST_CASE("decode_image: a lowered limit refuses from the header, naming the file and the setting") {
    Image img;
    img.width = 20;
    img.height = 20;
    img.rgba.assign(20 * 20 * 4, 255);
    const auto png = encode_png(img);
    ImportLimits limits;
    limits.maxImagePixels = 100;
    const auto r = decode_image(png.data(), png.size(), limits, "assets/tiles.png");
    REQUIRE_FALSE(r.ok());
    CHECK(has(both(r.error()), "assets/tiles.png"));
    CHECK(has(both(r.error()), "20 x 20 pixels"));
    CHECK(has(both(r.error()), "importLimits.maxImagePixels"));
    limits.maxImagePixels = 400;
    CHECK(decode_image(png.data(), png.size(), limits, "assets/tiles.png").ok());
}

TEST_CASE("decode_image: the bytes a picture unpacks to count against maxDecompressedBytes, from the header") {
    Image img;
    img.width = 20;
    img.height = 20;
    img.rgba.assign(20 * 20 * 4, 255);
    const auto png = encode_png(img);
    ImportLimits limits;
    CHECK(decode_image(png.data(), png.size(), limits, "a.png").ok());
    limits.maxDecompressedBytes = 1599;  // 20 x 20 x 4 = 1600
    const auto r = decode_image(png.data(), png.size(), limits, "a.png");
    REQUIRE_FALSE(r.ok());
    CHECK(has(both(r.error()), "maxDecompressedBytes = 1599"));
    CHECK(has(both(r.error()), "a.png"));
    CHECK(is_import_limit_error(r.error()));
    limits.maxDecompressedBytes = 1600;
    CHECK(decode_image(png.data(), png.size(), limits, "a.png").ok());
}

TEST_CASE("zlib_decompress: a stream of unknown size stops at maxDecompressedBytes instead of growing to its size") {
    // 8 MB of zeros deflate to under 256 KB (stb's compressor is no zlib -9): a decoder that allocates what the stream turns out to ask for would hold 8 MB.
    const std::string z = zlib_compress(std::string(std::size_t(8) << 20, '\0'));
    REQUIRE(z.size() < (std::size_t(256) << 10));
    ImportLimits limits;
    limits.maxDecompressedBytes = 100000;
    const auto cut = zlib_decompress(z, 0, limits, "layer.psd");
    REQUIRE_FALSE(cut.ok());
    CHECK(has(both(cut.error()), "layer.psd"));
    CHECK(has(both(cut.error()), "maxDecompressedBytes = 100000"));
    CHECK(has(cut.error().message, "more than 100000 bytes"));
    CHECK(is_import_limit_error(cut.error()));
    // The same stream with a wrong (smaller) size hint is cut at the limit too, not at the hint.
    CHECK_FALSE(zlib_decompress(z, 1000, limits, "layer.psd").ok());
    // Exactly at the limit passes; one byte under does not.
    const std::string text(5000, 'x');
    const std::string zt = zlib_compress(text);
    limits.maxDecompressedBytes = 5000;
    const auto exact = zlib_decompress(zt, 0, limits, "t");
    REQUIRE(exact.ok());
    CHECK(exact.value() == text);
    limits.maxDecompressedBytes = 4999;
    CHECK_FALSE(zlib_decompress(zt, 0, limits, "t").ok());
    // The default limit lets a normal stream through whatever its size.
    CHECK(zlib_decompress(z, 0, ImportLimits{}, "x").ok());
}

TEST_CASE("zlib_decompress: reads dynamic and stored deflate blocks written by zlib, and refuses damaged streams") {
    // zlib.compress(text, 9) of Python: a dynamic-Huffman block (BTYPE 2).
    std::string text;
    for (int i = 0; i < 40; ++i) text += "line " + std::to_string(i) + ": the value is " + std::to_string(i * i) + "\n";
    const char* hex = "78da65923b0ec3300c43f79ec247b0247f7b9b0e011a20e8d2cff9dbc262066a65228b7ce2b13fb694afe975dfd2e776"
                      "bcb7b43f53be1c7f594896252bc965c946f25c72e147dad22be95a97de4837ffbff3567f7f90dedcce247db87be1b092"
                      "1137e455cc706429be452cc4735f12824f4f22213ab24b0b5030c3f175600f033085b71950e282cca080813283523013"
                      "ce3e7c8f3283aaee4d9941ed9e47994103036506ed9c6106fddcc30cfae92dd400798c194c30306630c1cd420f32605b"
                      "2842c6852c34417056aba172e0602d7c42818c4188a175366253e1905148fdf5fb0bf6083434";
    std::string dynamic;
    for (const char* c = hex; *c; c += 2) dynamic.push_back(char(std::stoi(std::string(c, 2), nullptr, 16)));
    const auto back = zlib_decompress(dynamic);
    REQUIRE(back.ok());
    CHECK(back.value() == text);
    // Every cut is an error, never a crash or an over-read.
    for (std::size_t cut = 0; cut + 4 < dynamic.size(); cut += 3)
        CHECK_FALSE(zlib_decompress(std::string_view(dynamic).substr(0, cut)).ok());
    // A stored block (zlib level 0).
    const unsigned char stored[] = {0x78, 0x01, 0x01, 0x13, 0x00, 0xec, 0xff, 0x73, 0x74, 0x6f,
                                    0x72, 0x65, 0x64, 0x20, 0x62, 0x6c, 0x6f, 0x63, 0x6b, 0x20,
                                    0x62, 0x79, 0x74, 0x65, 0x73, 0x21, 0x4a, 0x3a, 0x07, 0x25};
    const auto s = zlib_decompress(std::string_view(reinterpret_cast<const char*>(stored), sizeof(stored)));
    REQUIRE(s.ok());
    CHECK(s.value() == "stored block bytes!");
    // A damaged length complement, a distance before the start of the output, and a bad header.
    std::string bad(reinterpret_cast<const char*>(stored), sizeof(stored));
    bad[5] = 0;
    CHECK_FALSE(zlib_decompress(bad).ok());
    CHECK_FALSE(zlib_decompress(std::string("\x79\x9c\x03\x00", 4)).ok());  // method 9, not deflate
    // Random bytes behind a valid header never crash.
    std::uint32_t seed = 12345;
    for (int round = 0; round < 200; ++round) {
        std::string junk = "\x78\x9c";
        for (int i = 0; i < 64; ++i) {
            seed = seed * 1664525u + 1013904223u;
            junk.push_back(char(seed >> 24));
        }
        (void)zlib_decompress(junk);
    }
}

TEST_CASE(
    "zlib_decompress: a tiny output cap on a small stream refuses at the byte over it, with the setting in the error") {
    const std::string text = "abcdefabcdefabcdef";  // 18 bytes
    const std::string z = zlib_compress(text);
    REQUIRE(z.size() < 40);
    ImportLimits limits;
    limits.maxDecompressedBytes = 1;
    const auto cut = zlib_decompress(z, 0, limits, "tiny.psd");
    REQUIRE_FALSE(cut.ok());
    CHECK(is_import_limit_error(cut.error()));
    CHECK(has(both(cut.error()), "importLimits.maxDecompressedBytes"));
    CHECK(has(both(cut.error()), "tiny.psd"));
    // The same cap with the size known: refused before anything is inflated, still naming the setting.
    const auto known = zlib_decompress(z, text.size(), limits, "tiny.psd");
    REQUIRE_FALSE(known.ok());
    CHECK(is_import_limit_error(known.error()));
    // Zero bytes allowed: only an empty stream comes through.
    limits.maxDecompressedBytes = 0;
    CHECK_FALSE(zlib_decompress(z, 0, limits, "tiny.psd").ok());
    // The stream of nothing: zlib_compress writes a valid one (stb's compressor wrote no block for an empty input), and
    // so does zlib itself (zlib.compress(b"")).
    const auto empty = zlib_decompress(zlib_compress(""), 0, limits, "tiny.psd");
    REQUIRE(empty.ok());
    CHECK(empty.value().empty());
    const unsigned char zlibEmpty[] = {0x78, 0x9c, 0x03, 0x00, 0x00, 0x00, 0x00, 0x01};
    const auto fromZlib =
        zlib_decompress(std::string_view(reinterpret_cast<const char*>(zlibEmpty), 8), 0, limits, "t");
    REQUIRE(fromZlib.ok());
    CHECK(fromZlib.value().empty());
    // The cap is on the output, not on the input: a one-byte cap still reads a one-byte stream.
    limits.maxDecompressedBytes = 1;
    const auto one = zlib_decompress(zlib_compress("x"), 0, limits, "tiny.psd");
    REQUIRE(one.ok());
    CHECK(one.value() == "x");
    // A stored block (no compression) is cut by the cap as well.
    const unsigned char stored[] = {0x78, 0x01, 0x01, 0x03, 0x00, 0xfc, 0xff, 'a', 'b', 'c', 0x02, 0x4d, 0x01, 0x27};
    const std::string_view storedView(reinterpret_cast<const char*>(stored), sizeof(stored));
    limits.maxDecompressedBytes = 2;
    CHECK_FALSE(zlib_decompress(storedView, 0, limits, "tiny.psd").ok());
    limits.maxDecompressedBytes = 3;
    const auto abc = zlib_decompress(storedView, 0, limits, "tiny.psd");
    REQUIRE(abc.ok());
    CHECK(abc.value() == "abc");
}
