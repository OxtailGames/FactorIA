#include <doctest.h>

#include <string>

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
    REQUIRE(table.size() == 7);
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
