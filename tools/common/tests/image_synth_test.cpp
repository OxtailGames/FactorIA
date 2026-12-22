// Textures from an example picture (fa/tooling/image_synth.h): make_seamless, synthesize_image and their two commands.
#include <algorithm>
#include <atomic>
#include <cstdint>
#include <set>
#include <string>
#include <vector>

#include "asset_test_helpers.h"
#include "fa/core/command.h"
#include "fa/core/hash.h"
#include "fa/core/math.h"
#include "fa/tooling/image_synth.h"
#include "fa/tooling/image_tile.h"

using namespace fa;
using namespace fa::testing;

namespace {

// Soft blotches of two sizes and grain, none of them repeating: a stand-in for a photograph of stone.
Image stone(int w, int h, std::uint64_t seed) {
    Rng rng(seed);
    const int cell = 12, gw = w / cell + 2, gh = h / cell + 2;
    std::vector<int> lattice(std::size_t(gw) * gh);
    for (int& v : lattice) v = 70 + int(rng.next_u32() % 100);
    Image img = make_image(w, h);
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) {
            const int cx = x / cell, cy = y / cell, fx = x % cell, fy = y % cell;
            auto at = [&](int i, int j) { return lattice[std::size_t(j) * gw + i]; };
            const int top = at(cx, cy) * (cell - fx) + at(cx + 1, cy) * fx;
            const int bottom = at(cx, cy + 1) * (cell - fx) + at(cx + 1, cy + 1) * fx;
            const int v = (top * (cell - fy) + bottom * fy) / (cell * cell) + int(rng.next_u32() % 13) - 6;
            std::uint8_t* p = &img.rgba[(std::size_t(y) * w + x) * 4];
            p[0] = std::uint8_t(v);
            p[1] = std::uint8_t(v * 9 / 10);
            p[2] = std::uint8_t(v * 8 / 10);
            p[3] = 255;
        }
    return img;
}

// Exact colours: a brick wall whose size is no multiple of the brick's.
Image bricks(int w, int h) {
    Image img = make_image(w, h, {150, 60, 40, 255});
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) {
            const int course = y / 8, shifted = x + (course % 2) * 8;
            if (y % 8 == 0 || shifted % 16 == 0)
                fill_rect(img, x, y, 1, 1, {190, 180, 170, 255});
            else if ((shifted / 16 * 7 + course * 3) % 5 == 0)
                fill_rect(img, x, y, 1, 1, {120, 45, 35, 255});
        }
    return img;
}

std::set<std::uint32_t> palette_of(const Image& img) {
    std::set<std::uint32_t> out;
    for (std::size_t i = 0; i < img.rgba.size(); i += 4)
        out.insert(std::uint32_t(img.rgba[i]) << 24 | std::uint32_t(img.rgba[i + 1]) << 16 |
                   std::uint32_t(img.rgba[i + 2]) << 8 | img.rgba[i + 3]);
    return out;
}

bool subset(const Image& a, const Image& b) {
    const auto pa = palette_of(a), pb = palette_of(b);
    return std::includes(pb.begin(), pb.end(), pa.begin(), pa.end());
}

// The largest mean difference between two neighbouring columns (`rows` false) or rows, the pair across the edge included when
// `wraps`: a seam is a line that differs much more than any line of the original.
double worst_line(const Image& img, bool rows, bool wraps) {
    const int length = rows ? img.height : img.width, across = rows ? img.width : img.height;
    double worst = 0;
    for (int i = wraps ? 0 : 1; i < length; ++i) {
        const int before = (i + length - 1) % length;
        long long sum = 0;
        for (int j = 0; j < across; ++j) {
            const std::size_t a = rows ? std::size_t(before) * img.width + j : std::size_t(j) * img.width + before;
            const std::size_t b = rows ? std::size_t(i) * img.width + j : std::size_t(j) * img.width + i;
            sum += tile_pixel_distance(&img.rgba[a * 4], &img.rgba[b * 4]);
        }
        worst = std::max(worst, double(sum) / across);
    }
    return worst;
}

bool passes(const Image& img, bool exact) {
    return check_tile_opposites(img, img.width, img.height, -1, exact).seamless();
}

std::string hash_of(const Image& img) { return sha256_hex(img.rgba.data(), img.rgba.size()); }

}  // namespace

TEST_CASE("make_seamless: a picture that does not tile comes out passing the seam check, with no line across it") {
    const Image source = stone(96, 80, 3);
    REQUIRE_FALSE(passes(source, false));
    const auto made = make_seamless(source);
    REQUIRE_MESSAGE(made.ok(), made.error().message);
    CHECK(made->image.width == 96);
    CHECK(made->image.height == 80);
    CHECK(passes(made->image, false));
    CHECK(worst_line(made->image, false, true) < worst_line(source, false, false) * 1.8);
    CHECK(worst_line(made->image, true, true) < worst_line(source, true, false) * 1.8);
    CHECK(made->edgeAdjusted < (96 + 80) / 4);
    // the cuts alone, not a blend: all but the few pixels of `edgeAdjusted` are pixels of the original
    const auto colours = palette_of(source);
    int foreign = 0;
    for (const std::uint32_t c : palette_of(made->image)) foreign += colours.count(c) ? 0 : 1;
    CHECK(foreign <= made->edgeAdjusted);
}

TEST_CASE("make_seamless: exact colours are copied, never mixed") {
    const Image source = bricks(70, 52);
    REQUIRE_FALSE(passes(source, true));
    ImageSeamlessOptions options;
    options.exact = true;
    const auto made = make_seamless(source, options);
    REQUIRE_MESSAGE(made.ok(), made.error().message);
    CHECK(passes(made->image, true));
    CHECK(subset(made->image, source));
    CHECK(made->remap.mix.empty() == (made->remap.other.empty()));
    for (const std::uint8_t m : made->remap.mix) CHECK((m == 0));
}

TEST_CASE("make_seamless and synthesize keep transparency, and pixels nobody sees do not count") {
    Image source = stone(64, 64, 5);
    for (int y = 0; y < 64; ++y)
        for (int x = 0; x < 64; ++x)
            if ((x / 9 + y / 9) % 2) fill_rect(source, x, y, 1, 1, {std::uint8_t(x * 4), std::uint8_t(y * 4), 7, 0});
    const auto made = make_seamless(source);
    REQUIRE_MESSAGE(made.ok(), made.error().message);
    CHECK(passes(made->image, false));
    std::set<std::uint8_t> alphas;
    for (std::size_t i = 3; i < made->image.rgba.size(); i += 4) alphas.insert(made->image.rgba[i]);
    CHECK(alphas.count(0) == 1);
    CHECK(alphas.count(255) == 1);

    ImageSynthesizeOptions options;
    options.width = options.height = 100;
    const auto big = synthesize_image(source, options);
    REQUIRE_MESSAGE(big.ok(), big.error().message);
    CHECK(subset(big->image, source));
}

TEST_CASE("the same picture and seed give the same bytes, another seed other ones") {
    const Image source = stone(48, 48, 9);
    ImageSynthesizeOptions options;
    options.width = 120;
    options.height = 90;
    options.tile = true;
    options.seed = 4;
    const auto a = synthesize_image(source, options), b = synthesize_image(source, options);
    REQUIRE(a.ok());
    REQUIRE(b.ok());
    CHECK(a->image.rgba == b->image.rgba);
    options.seed = 5;
    const auto other = synthesize_image(source, options);
    REQUIRE(other.ok());
    CHECK(other->image.rgba != a->image.rgba);
    // Integer arithmetic and PCG only: these two hashes hold on every platform. A change of the algorithm changes them, and then
    // the recipes made before no longer give their old pictures: say so in the CHANGELOG.
    options.seed = 4;
    CHECK(hash_of(a->image) == "67bee8bf14c7ec557c7c55bbb3bf69415a968f27fce6fa28e77d9864a3cacd22");
    const auto seamless = make_seamless(source);
    REQUIRE(seamless.ok());
    CHECK(hash_of(seamless->image) == "fdb8b4c5157ce07dcb8f3d40c6c07c061d47cee8596909c855ce92be466b51e0");
}

TEST_CASE("synthesize_image: a larger picture of the example's own pixels, and with `tile` one that repeats") {
    const Image source = stone(64, 64, 11);
    ImageSynthesizeOptions options;
    options.width = 200;
    options.height = 150;
    const auto made = synthesize_image(source, options);
    REQUIRE_MESSAGE(made.ok(), made.error().message);
    CHECK(made->image.width == 200);
    CHECK(made->image.height == 150);
    CHECK(made->edgeAdjusted == 0);
    CHECK(subset(made->image, source));
    CHECK(worst_line(made->image, false, false) < worst_line(source, false, false) * 1.8);
    CHECK(worst_line(made->image, true, false) < worst_line(source, true, false) * 1.8);

    options.tile = true;
    const auto tiled = synthesize_image(source, options);
    REQUIRE_MESSAGE(tiled.ok(), tiled.error().message);
    CHECK(passes(tiled->image, false));
    CHECK(worst_line(tiled->image, false, true) < worst_line(source, false, false) * 1.8);
    CHECK(worst_line(tiled->image, true, true) < worst_line(source, true, false) * 1.8);

    ImageSynthesizeOptions pixel;
    pixel.width = pixel.height = 96;
    pixel.tile = true;
    pixel.exact = true;
    const Image wall = bricks(70, 52);
    const auto exact = synthesize_image(wall, pixel);
    REQUIRE_MESSAGE(exact.ok(), exact.error().message);
    CHECK(passes(exact->image, true));
    CHECK(subset(exact->image, wall));

    // the smallest sizes work, and a result smaller than the example
    ImageSynthesizeOptions small;
    small.width = small.height = 8;
    small.tile = true;
    const auto tiny = synthesize_image(source, small);
    REQUIRE_MESSAGE(tiny.ok(), tiny.error().message);
    CHECK(passes(tiny->image, false));
    CHECK(make_seamless(stone(8, 8, 1)).ok());
    CHECK(make_seamless(stone(9, 40, 2)).ok());
}

TEST_CASE("the cut applies to another map of the same size: each pixel comes from the same place") {
    const Image colour = stone(80, 64, 21);
    // a second map that names its own pixels
    Image places = make_image(80, 64);
    for (int y = 0; y < 64; ++y)
        for (int x = 0; x < 80; ++x) fill_rect(places, x, y, 1, 1, {std::uint8_t(x), std::uint8_t(y), 128, 255});
    const auto made = make_seamless(colour);
    REQUIRE(made.ok());
    const auto again = apply_image_remap(made->remap, colour);
    REQUIRE(again.ok());
    CHECK(again->rgba == made->image.rgba);
    const auto moved = apply_image_remap(made->remap, places);
    REQUIRE(moved.ok());
    for (std::size_t i = 0; i < made->remap.from.size(); ++i) {
        if (!made->remap.mix.empty() && made->remap.mix[i]) continue;
        const std::uint32_t from = made->remap.from[i];
        REQUIRE(int(moved->rgba[i * 4]) == int(from % 80));
        REQUIRE(int(moved->rgba[i * 4 + 1]) == int(from / 80));
    }
    const auto wrong = apply_image_remap(made->remap, stone(40, 32, 1));
    REQUIRE_FALSE(wrong.ok());
    CHECK(wrong.error().message.find("80 x 64") != std::string::npos);
    ImageRemap broken = made->remap;
    broken.from[0] = 80 * 64;
    CHECK_FALSE(apply_image_remap(broken, colour).ok());
}

TEST_CASE("make_seamless: a picture that already tiles is returned as it is, and a change of light is reported") {
    const Image flat = make_image(32, 32, {10, 20, 30, 255});
    const auto same = make_seamless(flat);
    REQUIRE(same.ok());
    CHECK(same->image.rgba == flat.rgba);
    REQUIRE(same->warnings.size() == 1);
    CHECK(same->warnings[0].find("unchanged") != std::string::npos);

    Image shaded = stone(64, 64, 2);
    for (int y = 0; y < 64; ++y)
        for (int x = 0; x < 64; ++x)
            for (int c = 0; c < 3; ++c) {
                std::uint8_t& v = shaded.rgba[(std::size_t(y) * 64 + x) * 4 + c];
                v = std::uint8_t(std::min(255, v / 2 + x * 2));
            }
    const auto made = make_seamless(shaded);
    REQUIRE(made.ok());
    CHECK(passes(made->image, false));
    CHECK(std::any_of(made->warnings.begin(), made->warnings.end(),
                      [](const std::string& w) { return w.find("lighting") != std::string::npos; }));
}

TEST_CASE("sizes and options that cannot work are refused with their place") {
    auto message = [](const auto& r) {
        REQUIRE_FALSE(r.ok());
        return r.error().message;
    };
    CHECK(message(make_seamless(stone(7, 20, 1))).starts_with("/path: "));
    CHECK(message(make_seamless(Image{})).starts_with("/path: "));
    ImageSeamlessOptions wide;
    wide.overlap = 200;
    CHECK(message(make_seamless(stone(32, 32, 1), wide)).starts_with("/overlap: "));

    const Image source = stone(32, 32, 1);
    ImageSynthesizeOptions options;
    options.width = 4097;
    options.height = 64;
    CHECK(message(synthesize_image(source, options)).starts_with("/size: "));
    options.width = 64;
    options.patch = 33;
    CHECK(message(synthesize_image(source, options)).starts_with("/patch: "));
    options.patch = 16;
    options.overlap = 9;
    CHECK(message(synthesize_image(source, options)).starts_with("/overlap: "));
    options.overlap = 8;
    options.patch = 32;
    options.tile = true;  // a piece would meet itself
    options.width = options.height = 40;
    CHECK(message(synthesize_image(source, options)).starts_with("/patch: "));
    options = {};
    options.width = options.height = 4096;
    options.patch = 4;
    options.overlap = 2;
    CHECK(message(synthesize_image(source, options)).find("pieces") != std::string::npos);
    options.patch = options.overlap = 0;  // no piece of an 8 x 8 example is big enough
    const auto tooSmall = synthesize_image(stone(8, 8, 1), options);
    CHECK(message(tooSmall).starts_with("/size: "));
    CHECK(tooSmall.error().hint.find("larger example") != std::string::npos);
}

TEST_CASE("synthesize: the patch chosen for a small example grows until a large result has few enough pieces") {
    ImageSynthesizeOptions options;
    options.width = options.height = 512;
    CHECK(synthesize_patch(64, 64, options) == 16);
    options.width = options.height = 4096;
    for (const bool tile : {false, true})
        for (const int side : {32, 64}) {
            options.tile = tile;
            const int patch = synthesize_patch(side, side, options);
            CAPTURE(side);
            CAPTURE(patch);
            CHECK(patch > std::max(8, side / 4));
            CHECK(patch <= side);
            const long long along = 4096 / (patch - patch / 4) + 1;
            CHECK(along * along <= 100000);
        }
    options.patch = 20;
    CHECK(synthesize_patch(64, 64, options) == 20);
}

TEST_CASE(
    "image.make_seamless and image.synthesize: the PNG, its record, and assets.regenerate giving the same bytes") {
    AssetsProject p;
    std::filesystem::create_directories(p.file("assets/art"));
    write_png(p.file("assets/art/stone.png"), stone(64, 64, 13));

    const Json seamless = p.ok("image.make_seamless", {{"path", "assets/art/stone.png"}});
    CHECK(seamless["out"] == "assets/art/stone-seamless.png");
    CHECK(seamless["exact"] == false);
    CHECK(seamless["before"]["seamless"] == false);
    CHECK(seamless["seamCheck"]["seamless"] == true);
    CHECK(seamless["seamCheck"]["mismatched"] == 0);
    CHECK(seamless.contains("$image"));
    CHECK(p.exists(".factoria/previews/assets/art/stone-seamless.png.repeat.png"));

    const Json large = p.ok("image.synthesize", {{"example", "assets/art/stone.png"},
                                                 {"size", Json::array({128, 96})},
                                                 {"out", "assets/art/large.png"},
                                                 {"tile", true},
                                                 {"seed", 7}});
    CHECK(large["width"] == 128);
    CHECK(large["height"] == 96);
    CHECK(large["seamCheck"]["seamless"] == true);

    for (const char* rel : {"assets/art/stone-seamless.png", "assets/art/large.png"}) {
        const std::string first = read_all(p.file(rel));
        const Json entry = p.manifest()["assets"][rel];
        CHECK(entry["provenance"]["source"] == "assets/art/stone.png");
        CHECK(entry["provenance"]["recipe"]["inputs"][0]["path"] == "assets/art/stone.png");
        write_png(p.file(rel), make_image(8, 8));
        const Json again = p.ok("assets.regenerate", {{"path", rel}});
        CHECK(again["count"] == 1);
        CHECK(read_all(p.file(rel)) == first);
        // the picture alone says how it was made
        Json manifest = p.manifest();
        manifest["assets"].erase(rel);
        write_all(p.file("assets.json"), manifest.dump(2));
        const Json fromPicture = p.ok("assets.regenerate", {{"path", rel}});
        CHECK(fromPicture["count"] == 1);
        CHECK(pixels_of(read_all(p.file(rel))) == pixels_of(first));
    }

    // exact colours are noticed by themselves
    write_png(p.file("assets/art/wall.png"), bricks(70, 52));
    CHECK(p.ok("image.make_seamless", {{"path", "assets/art/wall.png"}})["exact"] == true);
}

TEST_CASE("image.make_seamless and image.synthesize refuse what they cannot do and leave the files alone") {
    AssetsProject p;
    std::filesystem::create_directories(p.file("assets/art"));
    write_png(p.file("assets/art/stone.png"), stone(64, 64, 13));
    write_png(p.file("assets/art/mine.png"), make_image(16, 16, {1, 2, 3, 255}));
    const std::string mine = read_all(p.file("assets/art/mine.png"));

    auto refused = [&](const char* command, const Json& args, const std::string& code, const std::string& needle) {
        const CommandResult r = p.call(command, args);
        REQUIRE_FALSE(r.ok);
        CHECK(r.error["code"] == code);
        CHECK_MESSAGE(r.error.dump().find(needle) != std::string::npos, r.error.dump());
    };
    refused("image.make_seamless", {{"path", "assets/art/stone.png"}, {"out", "assets/art/mine.png"}}, "exists",
            "overwrite");
    refused("image.make_seamless", {{"path", "assets/art/stone.png"}, {"out", "assets/art/Stone.png"}},
            "invalid_argument", "/out");
    refused("image.make_seamless", {{"path", "assets/art/stone.png"}, {"out", "elsewhere/x.png"}}, "invalid_argument",
            "assets/");
    refused("image.make_seamless", {{"path", "assets/art/none.png"}}, "invalid_argument", "/path");
    refused("image.make_seamless", {{"path", "assets/art/sky.image.json"}}, "invalid_argument", "sky.png");
    refused("image.make_seamless", {{"path", "assets/art/stone.png"}, {"overlap", 900}}, "invalid_argument",
            "/overlap");
    refused("image.synthesize", {{"example", "assets/art/stone.png"}, {"out", "assets/art/l.png"}, {"size", 5000}},
            "invalid_argument", "/size");
    refused("image.synthesize",
            {{"example", "assets/art/stone.png"}, {"out", "assets/art/l.png"}, {"size", 64}, {"seed", -1}},
            "invalid_arguments", "seed");
    CHECK(read_all(p.file("assets/art/mine.png")) == mine);
    CHECK_FALSE(p.exists("assets/art/stone-seamless.png"));
    CHECK_FALSE(p.exists("assets/art/l.png"));

    // a cancelled request: the library stops between pieces and returns no picture
    const std::atomic<bool> stop{true};
    const CommandCancelScope cancel(&stop);
    const auto stopped = make_seamless(stone(64, 64, 13));
    REQUIRE_FALSE(stopped.ok());
    CHECK(stopped.error().message.find("Cancelled") != std::string::npos);
}
