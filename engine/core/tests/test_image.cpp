#include <doctest.h>

#include <array>
#include <cmath>
#include <filesystem>

#include "fa/core/asset_manifest.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/palette.h"

using namespace fa;

namespace {

Image solid(int w, int h, std::uint8_t r, std::uint8_t g, std::uint8_t b, std::uint8_t a) {
    Image img;
    img.width = w;
    img.height = h;
    img.rgba.resize(std::size_t(w) * h * 4);
    for (std::size_t i = 0; i < std::size_t(w) * h; ++i) {
        img.rgba[i * 4 + 0] = r;
        img.rgba[i * 4 + 1] = g;
        img.rgba[i * 4 + 2] = b;
        img.rgba[i * 4 + 3] = a;
    }
    return img;
}

void put(Image& img, int x, int y, std::uint8_t r, std::uint8_t g, std::uint8_t b, std::uint8_t a) {
    std::uint8_t* p = &img.rgba[(std::size_t(y) * img.width + x) * 4];
    p[0] = r;
    p[1] = g;
    p[2] = b;
    p[3] = a;
}

std::array<int, 4> px(const Image& img, int x, int y) {
    const std::uint8_t* p = &img.rgba[(std::size_t(y) * img.width + x) * 4];
    return {p[0], p[1], p[2], p[3]};
}

}  // namespace

TEST_CASE("resize_image: same size copies, bad sizes give an empty image") {
    Image a = solid(3, 2, 10, 20, 30, 255);
    Image same = resize_image(a, 3, 2);
    CHECK(same.width == 3);
    CHECK(same.rgba == a.rgba);
    CHECK(resize_image(a, 0, 4).empty());
    CHECK(resize_image(Image{}, 4, 4).empty());
}

TEST_CASE("resize_image: shrinking averages the pixels under each destination pixel") {
    Image a = solid(2, 2, 0, 0, 0, 255);
    put(a, 1, 0, 200, 200, 200, 255);
    put(a, 0, 1, 100, 100, 100, 255);
    put(a, 1, 1, 100, 100, 100, 255);
    Image one = resize_image(a, 1, 1);
    REQUIRE(one.width == 1);
    CHECK(px(one, 0, 0)[0] == 100);  // (0 + 200 + 100 + 100) / 4
    CHECK(px(one, 0, 0)[3] == 255);

    // A fractional ratio: 3 -> 2 gives weights 2/3 and 1/3 on the middle pixel.
    Image row = solid(3, 1, 0, 0, 0, 255);
    put(row, 0, 0, 0, 0, 0, 255);
    put(row, 1, 0, 90, 90, 90, 255);
    put(row, 2, 0, 180, 180, 180, 255);
    Image two = resize_image(row, 2, 1);
    CHECK(px(two, 0, 0)[0] == 30);   // (0 * 1 + 90 * 0.5) / 1.5
    CHECK(px(two, 1, 0)[0] == 150);  // (90 * 0.5 + 180 * 1) / 1.5
}

TEST_CASE("resize_image: enlarging is bilinear and keeps a flat colour flat") {
    Image flat = resize_image(solid(2, 2, 10, 120, 240, 255), 9, 7);
    REQUIRE(flat.width == 9);
    REQUIRE(flat.height == 7);
    for (int y = 0; y < 7; ++y)
        for (int x = 0; x < 9; ++x) CHECK(px(flat, x, y) == std::array<int, 4>{10, 120, 240, 255});

    Image ramp = solid(2, 1, 0, 0, 0, 255);
    put(ramp, 1, 0, 200, 200, 200, 255);
    Image up = resize_image(ramp, 4, 1);  // pixel centers at 0.25 .. 0.875 of the source: 0, 50, 150, 200
    CHECK(px(up, 0, 0)[0] == 0);
    CHECK(px(up, 1, 0)[0] == 50);
    CHECK(px(up, 2, 0)[0] == 150);
    CHECK(px(up, 3, 0)[0] == 200);
}

TEST_CASE("resize_image: transparent pixels do not darken or tint the colour of their neighbours") {
    // Left pixel opaque white, right pixel fully transparent black (the usual background of a PNG).
    Image a = solid(2, 1, 0, 0, 0, 0);
    put(a, 0, 0, 255, 255, 255, 255);
    Image one = resize_image(a, 1, 1);
    REQUIRE(one.width == 1);
    CHECK(px(one, 0, 0)[0] == 255);  // still white, not grey
    CHECK(px(one, 0, 0)[1] == 255);
    CHECK(px(one, 0, 0)[2] == 255);
    CHECK(px(one, 0, 0)[3] == 128);  // half covered: the alpha is averaged

    // A fully transparent result is (0, 0, 0, 0).
    Image clear = resize_image(solid(4, 4, 9, 9, 9, 0), 2, 2);
    CHECK(px(clear, 1, 1) == std::array<int, 4>{0, 0, 0, 0});
}

TEST_CASE("resize_image: the two axes are independent") {
    Image a = solid(4, 2, 50, 60, 70, 255);
    Image b = resize_image(a, 2, 6);  // shrink x, enlarge y
    REQUIRE(b.width == 2);
    REQUIRE(b.height == 6);
    CHECK(px(b, 1, 5) == std::array<int, 4>{50, 60, 70, 255});
}

TEST_CASE("fit_image: centered over the background, aspect ratio kept") {
    // 2x1 image (red | blue) on a 4x4 canvas at scale 1 -> 4x2 centered, background above and below.
    Image a = solid(2, 1, 255, 0, 0, 255);
    put(a, 1, 0, 0, 0, 255, 255);
    Image f = fit_image(a, 4, 1.0f, Color::rgba8(0, 255, 0, 255));
    REQUIRE(f.width == 4);
    REQUIRE(f.height == 4);
    CHECK(px(f, 0, 0) == std::array<int, 4>{0, 255, 0, 255});
    CHECK(px(f, 3, 3) == std::array<int, 4>{0, 255, 0, 255});
    CHECK(px(f, 0, 1)[0] == 255);  // red half
    CHECK(px(f, 3, 2)[2] == 255);  // blue half
}

TEST_CASE(
    "fit_image: scale leaves a margin, a transparent background stays transparent, an opaque one fills the corners") {
    Image a = solid(8, 8, 255, 255, 255, 255);
    Image f = fit_image(a, 16, 0.5f, Color::clear());
    CHECK(px(f, 0, 0)[3] == 0);
    CHECK(px(f, 15, 15)[3] == 0);
    CHECK(px(f, 8, 8)[3] == 255);  // the middle 8x8 square
    CHECK(px(f, 3, 8)[3] == 0);
    CHECK(px(f, 4, 8)[3] == 255);
    CHECK(px(f, 11, 8)[3] == 255);
    CHECK(px(f, 12, 8)[3] == 0);

    Image opaque = fit_image(a, 16, 0.5f, Color::black());
    for (std::size_t i = 0; i < 16 * 16; ++i) CHECK(opaque.rgba[i * 4 + 3] == 255);
    CHECK(px(opaque, 0, 0) == std::array<int, 4>{0, 0, 0, 255});
    CHECK(px(opaque, 8, 8) == std::array<int, 4>{255, 255, 255, 255});
}

TEST_CASE("fit_image: an image with alpha is composed over the background") {
    Image a = solid(2, 2, 255, 255, 255, 0);
    put(a, 0, 0, 255, 255, 255, 255);  // opaque white
    put(a, 1, 0, 255, 255, 255, 128);  // half transparent white
    Image f = fit_image(a, 2, 1.0f, Color::black());
    CHECK(px(f, 0, 0) == std::array<int, 4>{255, 255, 255, 255});
    CHECK(px(f, 1, 0)[0] == 128);  // white over black at ~50%
    CHECK(px(f, 1, 0)[3] == 255);
    CHECK(px(f, 0, 1) == std::array<int, 4>{0, 0, 0, 255});  // fully transparent pixel: just the background
}

TEST_CASE("fit_image: edge cases") {
    CHECK(fit_image(solid(2, 2, 1, 2, 3, 255), 0, 1.0f, Color::white()).empty());
    Image just_bg = fit_image(Image{}, 3, 1.0f, Color::rgba8(10, 20, 30, 255));
    REQUIRE(just_bg.width == 3);
    CHECK(px(just_bg, 2, 2) == std::array<int, 4>{10, 20, 30, 255});
    // scale above 1 crops instead of failing
    Image crop = fit_image(solid(4, 4, 7, 7, 7, 255), 4, 2.0f, Color::black());
    CHECK(px(crop, 0, 0) == std::array<int, 4>{7, 7, 7, 255});
}

TEST_CASE("encode_png_rgb: no alpha channel in the file, same pixels when decoded") {
    Image a = solid(3, 2, 200, 100, 50, 255);
    auto png = encode_png_rgb(a);
    REQUIRE(png.size() > 33);
    // IHDR: 8 byte signature, 4 length, "IHDR", width, height, bit depth (24), colour type (25).
    CHECK(png[1] == 'P');
    CHECK(png[24] == 8);
    CHECK(png[25] == 2);  // 2 = RGB, 6 = RGBA
    auto rgba = encode_png(a);
    CHECK(rgba[25] == 6);
    auto back = decode_image(png.data(), png.size());
    REQUIRE(back.ok());
    CHECK(back->width == 3);
    CHECK(px(*back, 2, 1) == std::array<int, 4>{200, 100, 50, 255});
    CHECK(encode_png_rgb(Image{}).empty());
}

TEST_CASE("image_size: reads the size from the header of a PNG or a JPG without decoding it") {
    const Image a = solid(7, 3, 10, 20, 30, 255);
    const auto png = encode_png(a);
    auto s = image_size(png.data(), png.size());
    REQUIRE(s.ok());
    CHECK(s->width == 7);
    CHECK(s->height == 3);
    const auto jpg = encode_jpeg(a, 80);
    s = image_size(jpg.data(), jpg.size());
    REQUIRE(s.ok());
    CHECK(s->width == 7);
    CHECK(s->height == 3);
    const std::uint8_t junk[] = {1, 2, 3, 4};
    CHECK_FALSE(image_size(junk, sizeof(junk)).ok());
    CHECK_FALSE(image_size(nullptr, 0).ok());
}

TEST_CASE("decode_image: a header that claims more than kMaxImagePixels is refused before any pixel is allocated") {
    auto png = encode_png(solid(2, 2, 1, 2, 3, 255));
    REQUIRE(png.size() > 24);
    auto set_size = [&](std::uint32_t w, std::uint32_t h) {  // IHDR: width at byte 16, height at byte 20, big endian
        for (int i = 0; i < 4; ++i) {
            png[16 + i] = std::uint8_t(w >> (24 - 8 * i));
            png[20 + i] = std::uint8_t(h >> (24 - 8 * i));
        }
    };
    set_size(16000, 16000);  // 256 million pixels, 1 GB of RGBA: within each side, over the pixel count
    auto huge = decode_image(png.data(), png.size());
    REQUIRE_FALSE(huge.ok());
    CHECK_MESSAGE(huge.error().message.find("16000 x 16000") != std::string::npos, huge.error().message);
    CHECK_FALSE(huge.error().hint.empty());
    set_size(16384, 16384);  // 268 million pixels
    CHECK_FALSE(decode_image(png.data(), png.size()).ok());
    // image_size still answers from the header, so a caller can say what the file is.
    const auto size = image_size(png.data(), png.size());
    REQUIRE(size.ok());
    CHECK(size->width == 16384);

    CHECK_FALSE(decode_image(nullptr, 0).ok());
    const std::uint8_t one = 0;
    CHECK_FALSE(decode_image(&one, 0).ok());
    const auto fine = encode_png(solid(3, 2, 9, 8, 7, 255));
    CHECK(decode_image(fine.data(), fine.size()).ok());
}

TEST_CASE("decode_image: a picture with no rows is an error, and mip_chain survives an empty image") {
    // A 24-bit BMP whose header says 8 x 0: stb_image returns an empty picture for it.
    std::vector<std::uint8_t> bmp(54 + 24, 0);
    bmp[0] = 'B';
    bmp[1] = 'M';
    bmp[2] = std::uint8_t(bmp.size());
    bmp[10] = 54;  // pixel data offset
    bmp[14] = 40;  // DIB header size
    bmp[18] = 8;   // width; the height at 22 stays 0
    bmp[26] = 1;   // planes
    bmp[28] = 24;  // bits per pixel
    const auto flat = decode_image(bmp.data(), bmp.size());
    CHECK_FALSE(flat.ok());
    if (!flat.ok()) CHECK_FALSE(flat.error().hint.empty());

    Image empty;
    empty.width = 8;  // a caller-built image that lies about its size: one level, no reads
    CHECK(mip_chain(empty).size() == 1);
    CHECK(mip_chain(Image{}).size() == 1);
}

TEST_CASE("mip_chain: halves down to 1x1, averaging 2x2 pixels and repeating the edge of an odd size") {
    const std::vector<Image> one = mip_chain(solid(1, 1, 9, 8, 7, 6));
    REQUIRE(one.size() == 1);
    CHECK(px(one[0], 0, 0) == std::array<int, 4>{9, 8, 7, 6});

    Image quad = solid(2, 2, 0, 0, 0, 255);
    put(quad, 0, 0, 100, 0, 0, 255);
    put(quad, 1, 1, 100, 0, 0, 255);
    const std::vector<Image> two = mip_chain(quad);
    REQUIRE(two.size() == 2);
    CHECK(px(two[1], 0, 0) == std::array<int, 4>{50, 0, 0, 255});

    // 5x3 -> 2x1 -> 1x1; the odd last column and row are not dropped, they pair with themselves.
    Image odd = solid(5, 3, 40, 40, 40, 255);
    put(odd, 4, 2, 200, 40, 40, 255);
    const std::vector<Image> chain = mip_chain(odd);
    REQUIRE(chain.size() == 3);
    CHECK(chain[1].width == 2);
    CHECK(chain[1].height == 1);
    CHECK(chain[2].width == 1);
    CHECK(chain[2].height == 1);
    CHECK(chain[1].rgba.size() == 2 * 1 * 4);

    // A 1-pixel-wide strip keeps halving the other side.
    const std::vector<Image> strip = mip_chain(solid(1, 8, 1, 2, 3, 4));
    REQUIRE(strip.size() == 4);
    CHECK(strip.back().height == 1);
}

TEST_CASE("mip_chain: an sRGB texture averages its colour in linear light, its alpha as it is") {
    // Black and white in a checker: the bytes' mean is 128 (50% grey encoded), the light's mean is 0.5, which sRGB encodes as 188.
    Image checker = solid(2, 2, 0, 0, 0, 0);
    put(checker, 0, 0, 255, 255, 255, 255);
    put(checker, 1, 1, 255, 255, 255, 255);
    const std::vector<Image> plain = mip_chain(checker);
    const std::vector<Image> srgb = mip_chain(checker, true);
    REQUIRE(plain.size() == 2);
    REQUIRE(srgb.size() == 2);
    CHECK(px(plain[1], 0, 0) == std::array<int, 4>{128, 128, 128, 128});
    const std::array<int, 4> lit = px(srgb[1], 0, 0);
    CHECK(std::abs(lit[0] - 188) <= 1);
    CHECK(lit[1] == lit[0]);
    CHECK(lit[2] == lit[0]);
    CHECK(lit[3] == 128);  // alpha is a coverage, never encoded
    // A flat colour keeps its exact value through every level.
    const std::vector<Image> flat = mip_chain(solid(4, 4, 200, 30, 0, 255), true);
    for (const Image& level : flat) CHECK(px(level, 0, 0) == std::array<int, 4>{200, 30, 0, 255});
}

namespace {
// The first bytes of a KTX2 file: identifier, vkFormat, typeSize, pixelWidth, pixelHeight.
std::string ktx2_header(std::uint32_t w, std::uint32_t h) {
    std::string s("\xAB"
                  "KTX 20"
                  "\xBB\r\n\x1A\n",
                  12);
    for (std::uint32_t v : {0u, 1u, w, h})
        for (int i = 0; i < 4; ++i) s.push_back(char((v >> (8 * i)) & 255));
    return s;
}
}  // namespace

TEST_CASE("ktx2_size: reads the first level from the header, rejects anything else") {
    const std::string ok = ktx2_header(300, 17);
    auto size = ktx2_size(reinterpret_cast<const std::uint8_t*>(ok.data()), ok.size());
    REQUIRE(size.ok());
    CHECK(size->width == 300);
    CHECK(size->height == 17);

    CHECK_FALSE(ktx2_size(reinterpret_cast<const std::uint8_t*>(ok.data()), 20).ok());  // truncated
    std::string wrong = ok;
    wrong[1] = 'X';
    CHECK_FALSE(ktx2_size(reinterpret_cast<const std::uint8_t*>(wrong.data()), wrong.size()).ok());
    const std::string zero = ktx2_header(0, 4);
    CHECK_FALSE(ktx2_size(reinterpret_cast<const std::uint8_t*>(zero.data()), zero.size()).ok());
}

TEST_CASE("texture_size: the file, else the packed rectangle, else the header of the .ktx2 twin") {
    namespace stdfs = std::filesystem;
    const stdfs::path oldRoot = fs::project_root();
    const stdfs::path dir = fs::make_temp_dir("fa_test_texture_size").value();
    fs::set_project_root(dir);
    const auto write = [&](const char* rel, const std::string& data) {
        REQUIRE(fs::write_bytes(rel, data.data(), data.size()).ok());
    };

    REQUIRE(save_png(solid(6, 4, 1, 2, 3, 255), "assets/plain.png").ok());
    write("assets/twin.png.ktx2", ktx2_header(64, 32));
    write(
        "assets.json",
        R"({"format": "factoria.assets/1", "assets": {"assets/packed.png": {"packed": {"atlas": "assets/atlases/a.png", "rect": [2, 2, 20, 10]}}}})");

    auto plain = texture_size("assets/plain.png");
    REQUIRE(plain.ok());
    CHECK(plain->width == 6);
    CHECK(plain->height == 4);
    auto twin = texture_size("assets/twin.png");  // only the twin exists: the export replaced the PNG
    REQUIRE(twin.ok());
    CHECK(twin->width == 64);
    CHECK(twin->height == 32);
    auto packed = texture_size("assets/packed.png");  // no file at all: it lives in an atlas
    REQUIRE(packed.ok());
    CHECK(packed->width == 20);
    CHECK(packed->height == 10);
    CHECK_FALSE(texture_size("assets/missing.png").ok());

    const assets::PackedTexture p = assets::packed_texture("assets/packed.png");
    CHECK(p.atlas == "assets/atlases/a.png");
    CHECK((p.x == 2 && p.y == 2 && p.w == 20 && p.h == 10));
    CHECK(assets::packed_texture("assets/plain.png").atlas.empty());

    fs::set_project_root(oldRoot);
    std::error_code ec;
    stdfs::remove_all(dir, ec);
}

// ---- colour vision simulation (Machado 2009, severity 1.0, linear light) ----------------------------------------------

namespace {
bool near_color(Color a, float r, float g, float b, float tol = 1.5f / 255.0f) {
    return std::fabs(a.r - r) <= tol && std::fabs(a.g - g) <= tol && std::fabs(a.b - b) <= tol;
}
}  // namespace

TEST_CASE("color simulation: names parse and a typo teaches") {
    CHECK(parse_color_simulation("deuteranopia").value() == ColorSimulation::Deuteranopia);
    CHECK(parse_color_simulation("none").value() == ColorSimulation::None);
    auto bad = parse_color_simulation("deuteranopa");
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().hint.find("deuteranopia") != std::string::npos);
}

TEST_CASE("color simulation: white and greys are unchanged by the dichromacy matrices, alpha is kept") {
    for (ColorSimulation m :
         {ColorSimulation::Protanopia, ColorSimulation::Deuteranopia, ColorSimulation::Tritanopia}) {
        CHECK(near_color(simulate_color_vision(Color{1, 1, 1, 1}, m), 1, 1, 1));
        CHECK(near_color(simulate_color_vision(Color{0.5f, 0.5f, 0.5f, 1}, m), 0.5f, 0.5f, 0.5f));
        CHECK(near_color(simulate_color_vision(Color{0, 0, 0, 1}, m), 0, 0, 0));
    }
    CHECK(simulate_color_vision(Color{1, 0, 0, 0.25f}, ColorSimulation::Protanopia).a == doctest::Approx(0.25f));
}

TEST_CASE("color simulation: pure red, green and blue through each matrix (known values)") {
    // Each column of the Machado 2009 matrix is what a pure primary becomes (linear), shown here sRGB encoded.
    CHECK(near_color(simulate_color_vision(Color{1, 0, 0, 1}, ColorSimulation::Protanopia), 0.4266f, 0.3727f, 0.0f));
    CHECK(near_color(simulate_color_vision(Color{0, 1, 0, 1}, ColorSimulation::Protanopia), 1.0f, 0.8994f, 0.0f));
    CHECK(near_color(simulate_color_vision(Color{0, 0, 1, 1}, ColorSimulation::Protanopia), 0.0f, 0.3479f, 1.0f));
    CHECK(near_color(simulate_color_vision(Color{1, 0, 0, 1}, ColorSimulation::Deuteranopia), 0.6401f, 0.5658f, 0.0f));
    CHECK(
        near_color(simulate_color_vision(Color{0, 1, 0, 1}, ColorSimulation::Deuteranopia), 0.9361f, 0.8392f, 0.2292f));
    CHECK(near_color(simulate_color_vision(Color{0, 0, 1, 1}, ColorSimulation::Deuteranopia), 0.0f, 0.2412f, 0.9862f));
    CHECK(near_color(simulate_color_vision(Color{1, 0, 0, 1}, ColorSimulation::Tritanopia), 1.0f, 0.0f, 0.0584f));
    CHECK(near_color(simulate_color_vision(Color{0, 1, 0, 1}, ColorSimulation::Tritanopia), 0.0f, 0.9689f, 0.8496f));
    CHECK(near_color(simulate_color_vision(Color{0, 0, 1, 1}, ColorSimulation::Tritanopia), 0.0f, 0.4204f, 0.5873f));
}

TEST_CASE("color simulation: greyscale uses Rec. 709 luminance in linear light") {
    CHECK(near_color(simulate_color_vision(Color{1, 1, 1, 1}, ColorSimulation::Greyscale), 1, 1, 1));
    CHECK(near_color(simulate_color_vision(Color{0.5f, 0.5f, 0.5f, 1}, ColorSimulation::Greyscale), 0.5f, 0.5f, 0.5f));
    CHECK(near_color(simulate_color_vision(Color{1, 0, 0, 1}, ColorSimulation::Greyscale), 0.4984f, 0.4984f, 0.4984f));
    CHECK(near_color(simulate_color_vision(Color{0, 1, 0, 1}, ColorSimulation::Greyscale), 0.8625f, 0.8625f, 0.8625f));
    CHECK(near_color(simulate_color_vision(Color{0, 0, 1, 1}, ColorSimulation::Greyscale), 0.2979f, 0.2979f, 0.2979f));
}

TEST_CASE("color simulation: an image is converted in place and None leaves it alone") {
    Image img;
    img.width = 2;
    img.height = 1;
    img.rgba = {255, 0, 0, 255, 0, 255, 0, 255};
    Image copy = img;
    simulate_color_vision(copy, ColorSimulation::None);
    CHECK(copy.rgba == img.rgba);
    simulate_color_vision(copy, ColorSimulation::Deuteranopia);
    CHECK(copy.rgba != img.rgba);
    CHECK(copy.rgba[3] == 255);
}

TEST_CASE("cover_image: the middle part with the target's aspect ratio is cut out, nothing is distorted") {
    // 8 x 4: left half red, right half blue.
    Image wide = solid(8, 4, 255, 0, 0, 255);
    for (int y = 0; y < 4; ++y)
        for (int x = 4; x < 8; ++x) put(wide, x, y, 0, 0, 255, 255);
    // Into a square: the middle 4 x 4 (columns 2..5) is two red and two blue columns.
    Image sq = cover_image(wide, 4, 4);
    REQUIRE(sq.width == 4);
    REQUIRE(sq.height == 4);
    CHECK(px(sq, 0, 1) == std::array<int, 4>{255, 0, 0, 255});
    CHECK(px(sq, 1, 1) == std::array<int, 4>{255, 0, 0, 255});
    CHECK(px(sq, 2, 1) == std::array<int, 4>{0, 0, 255, 255});
    CHECK(px(sq, 3, 1) == std::array<int, 4>{0, 0, 255, 255});
    // The same aspect ratio is a plain resize; a tall target cuts the rows instead.
    CHECK(cover_image(wide, 4, 2).width == 4);
    Image tall = cover_image(solid(4, 8, 9, 8, 7, 255), 2, 2);
    CHECK(tall.width == 2);
    CHECK(px(tall, 1, 1) == std::array<int, 4>{9, 8, 7, 255});
    // Bad sizes and an empty image give an empty image.
    CHECK(cover_image(wide, 0, 4).empty());
    CHECK(cover_image(Image{}, 4, 4).empty());
}

TEST_CASE("decode_gray16: a 16-bit greyscale PNG keeps every bit; an 8-bit one is widened and says so") {
    GrayImage16 g;
    g.width = 3;
    g.height = 2;
    g.samples = {0, 1, 256, 40000, 65534, 65535};
    const auto png = encode_png_gray16(g);
    REQUIRE(png.size() > 33);
    CHECK(png[24] == 16);  // bit depth
    CHECK(png[25] == 0);   // greyscale
    auto back = decode_gray16(png.data(), png.size());
    REQUIRE(back.ok());
    CHECK(back->sixteenBit);
    CHECK(back->width == 3);
    CHECK(back->height == 2);
    CHECK(back->samples == g.samples);

    // An 8-bit PNG (the RGBA encoder writes colour): the luminance, widened v -> v * 257, sixteenBit false.
    const auto rgba = encode_png(solid(2, 2, 100, 100, 100, 255));
    auto eight = decode_gray16(rgba.data(), rgba.size());
    REQUIRE(eight.ok());
    CHECK_FALSE(eight->sixteenBit);
    CHECK(eight->samples[0] == 100 * 257);

    CHECK(encode_png_gray16(GrayImage16{}).empty());
}

TEST_CASE("decode_gray16: empty, damaged and over-limit files are errors that say so") {
    CHECK_FALSE(decode_gray16(nullptr, 0).ok());
    const std::uint8_t junk[] = {1, 2, 3, 4, 5, 6, 7, 8};
    auto bad = decode_gray16(junk, sizeof(junk));
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("Cannot decode image") == 0);
    CHECK_FALSE(bad.error().hint.empty());
}

TEST_CASE("png_text: a text set under a key is read back, the picture still decodes, and a second set replaces it") {
    const Image img = solid(3, 2, 10, 20, 30, 255);
    std::vector<std::uint8_t> png = encode_png(img);
    const std::size_t plain = png.size();
    CHECK_FALSE(png_text_get(png, "factoria.recipe").has_value());

    REQUIRE(png_text_set(png, "factoria.recipe", R"({"command":"assets.bake_sheet","args":{"path":"a.png"}})").ok());
    CHECK(png.size() > plain);
    CHECK(png_text_get(png, "factoria.recipe") ==
          std::optional<std::string>(R"({"command":"assets.bake_sheet","args":{"path":"a.png"}})"));
    CHECK_FALSE(png_text_get(png, "other").has_value());
    // the chunk sits right after IHDR (8 signature + 25 IHDR bytes)
    CHECK(std::string(png.begin() + 37, png.begin() + 41) == "iTXt");
    auto decoded = decode_image(png.data(), png.size());
    REQUIRE(decoded.ok());
    CHECK(decoded->width == 3);
    CHECK(decoded->height == 2);
    CHECK(decoded->rgba == img.rgba);

    // the same key again replaces the chunk; another key sits next to it
    REQUIRE(png_text_set(png, "other", "x").ok());
    const std::size_t two = png.size();
    REQUIRE(png_text_set(png, "factoria.recipe", "short").ok());
    CHECK(png_text_get(png, "factoria.recipe") == std::optional<std::string>("short"));
    CHECK(png_text_get(png, "other") == std::optional<std::string>("x"));
    CHECK(png.size() < two);
    REQUIRE(decode_image(png.data(), png.size()).ok());
}

TEST_CASE("png_text: non-ASCII UTF-8, an empty value and an indexed PNG") {
    std::vector<std::uint8_t> png = encode_png(solid(2, 2, 1, 2, 3, 255));
    const std::string text = "{\"notes\":\"caf\xC3\xA9 \xE3\x82\xB9\xE3\x83\x97 \xF0\x9F\x98\x80\"}";
    REQUIRE(png_text_set(png, "factoria.recipe", text).ok());
    CHECK(png_text_get(png, "factoria.recipe") == std::optional<std::string>(text));
    REQUIRE(png_text_set(png, "empty", "").ok());
    CHECK(png_text_get(png, "empty") == std::optional<std::string>(""));

    Palette palette;
    palette.colors = {PaletteColor{0, 0, 0, 255}, PaletteColor{255, 255, 255, 255}};
    std::vector<std::uint8_t> indexed = encode_png_indexed(2, 1, std::vector<std::uint8_t>{0, 1}, palette);
    REQUIRE_FALSE(indexed.empty());
    REQUIRE(png_text_set(indexed, "k", "v").ok());
    CHECK(png_text_get(indexed, "k") == std::optional<std::string>("v"));
    auto decoded = decode_image(indexed.data(), indexed.size());
    REQUIRE(decoded.ok());
    CHECK(decoded->width == 2);
}

TEST_CASE("png_text_get reads a tEXt chunk (Latin-1) and skips a chunk with a wrong CRC") {
    std::vector<std::uint8_t> png = encode_png(solid(1, 1, 0, 0, 0, 255));
    REQUIRE(png_text_set(png, "k", "value").ok());
    // hand-made tEXt chunk with the Latin-1 byte 0xE9 (e acute), inserted after IHDR: CRC taken from an iTXt-free computation
    const std::vector<std::uint8_t> body = {'t', 'E', 'X', 't', 'L', 0, 'c', 'a', 'f', 0xE9};
    // CRC-32 of the body (type and data)
    std::uint32_t crc = 0xFFFFFFFFu;
    for (std::uint8_t b : body) {
        crc ^= b;
        for (int k = 0; k < 8; ++k) crc = (crc & 1) ? 0xEDB88320u ^ (crc >> 1) : crc >> 1;
    }
    crc ^= 0xFFFFFFFFu;
    auto make = [&](std::uint32_t c) {
        std::vector<std::uint8_t> chunk = {0, 0, 0, 6};
        chunk.insert(chunk.end(), body.begin(), body.end());
        for (int s = 24; s >= 0; s -= 8) chunk.push_back(std::uint8_t(c >> s));
        return chunk;
    };
    std::vector<std::uint8_t> good = png, bad = png;
    const std::vector<std::uint8_t> g = make(crc), b = make(crc ^ 1u);
    good.insert(good.begin() + 33, g.begin(), g.end());
    bad.insert(bad.begin() + 33, b.begin(), b.end());
    CHECK(png_text_get(good, "L") == std::optional<std::string>("caf\xC3\xA9"));
    CHECK_FALSE(png_text_get(bad, "L").has_value());
    CHECK(png_text_get(bad, "k") == std::optional<std::string>("value"));  // the other chunks still read
}

TEST_CASE("png_text: the chunk type of a damaged file is shown escaped in the error, never as raw bytes") {
    const std::vector<std::uint8_t> png = encode_png(solid(4, 4, 9, 9, 9, 255));
    // the chunk after IHDR starts at byte 33: its length points past the end and its type is not letters
    std::vector<std::uint8_t> bad = png;
    bad[33] = 0x00;
    bad[34] = 0xFF;
    bad[35] = 0xFF;
    bad[36] = 0xFF;
    bad[37] = 0x01;  // a control character
    bad[38] = 'a';
    bad[39] = 0xFF;  // not ASCII
    bad[40] = '\n';
    const std::vector<std::uint8_t> before = bad;
    const auto r = png_text_set(bad, "k", "v");
    REQUIRE_FALSE(r.ok());
    const std::string& message = r.error().message;
    CHECK(message.find("\\x01a\\xff\\x0a") != std::string::npos);
    CHECK(message.find('\x01') == std::string::npos);
    CHECK(message.find('\xFF') == std::string::npos);
    CHECK(message.find('\n') == std::string::npos);
    CHECK(bad == before);
    // letters stay as they are
    std::vector<std::uint8_t> letters = png;
    letters[33] = 0x00;
    letters[34] = 0xFF;
    letters[35] = 0xFF;
    letters[36] = 0xFF;
    const auto named = png_text_set(letters, "k", "v");
    REQUIRE_FALSE(named.ok());
    CHECK(named.error().message.find("a chunk '" + std::string(reinterpret_cast<const char*>(&png[37]), 4) + "'") !=
          std::string::npos);
}

TEST_CASE("png_text: bytes that are not a whole PNG, a bad key and a bad value are errors, never out-of-bounds reads") {
    std::vector<std::uint8_t> png = encode_png(solid(4, 4, 9, 9, 9, 255));
    REQUIRE(png_text_set(png, "k", "some text that is a little longer").ok());

    std::vector<std::uint8_t> junk = {1, 2, 3};
    CHECK_FALSE(png_text_set(junk, "k", "v").ok());
    CHECK(junk == std::vector<std::uint8_t>{1, 2, 3});
    std::vector<std::uint8_t> none;
    CHECK_FALSE(png_text_set(none, "k", "v").ok());
    CHECK_FALSE(png_text_get(none, "k").has_value());

    // every truncation: no crash, no read outside, no text from a cut chunk; the set refuses a file without IEND
    for (std::size_t n = 0; n < png.size(); ++n) {
        std::vector<std::uint8_t> cut(png.begin(), png.begin() + std::ptrdiff_t(n));
        const auto got = png_text_get(cut, "k");
        if (n < 84) CHECK_FALSE(got.has_value());
        std::vector<std::uint8_t> copy = cut;
        CHECK_FALSE(png_text_set(copy, "x", "y").ok());
        CHECK(copy == cut);
    }
    // a length field that points far past the end
    std::vector<std::uint8_t> huge = png;
    huge[33] = 0xFF;
    huge[34] = 0xFF;
    huge[35] = 0xFF;
    huge[36] = 0xF0;
    CHECK_FALSE(png_text_get(huge, "k").has_value());
    CHECK_FALSE(png_text_set(huge, "k", "v").ok());
    // IHDR not first
    std::vector<std::uint8_t> swapped = png;
    swapped[12] = 'X';
    CHECK_FALSE(png_text_set(swapped, "k", "v").ok());

    CHECK_FALSE(png_text_set(png, "", "v").ok());
    CHECK_FALSE(png_text_set(png, " lead", "v").ok());
    CHECK_FALSE(png_text_set(png, std::string(80, 'a'), "v").ok());
    CHECK_FALSE(png_text_set(png, "caf\xC3\xA9", "v").ok());
    CHECK_FALSE(png_text_set(png, "k", std::string("a\0b", 3)).ok());
    CHECK_FALSE(png_text_set(png, "k", "bad \xFF utf8").ok());
    CHECK(png_text_get(png, "k") == std::optional<std::string>("some text that is a little longer"));  // unchanged
}
