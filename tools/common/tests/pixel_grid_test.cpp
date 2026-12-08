// The pixel grid (fa/tooling/image_clean.h): detect_pixel_grid and snap_to_pixel_grid on a 16 x 16 sprite scaled up by 3, 4 and 4.5
// with an offset, clean, box-blurred and through the JPEG encoder; a smooth picture that has no grid; the errors; and the commands
// image.detect_pixel_grid and image.to_pixel_art with pixelSize "auto".
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <fstream>

#include "asset_test_helpers.h"
#include "fa/tooling/image_clean.h"

using namespace fa;
using namespace fa::testing;

namespace {

constexpr int kCells = 16;

// Six colours that are far apart in OKLab; the first five are the palette of the command tests.
const Rgba kColours[6] = {{0x1a, 0x1c, 0x2c, 255}, {0xb0, 0x6a, 0x40, 255}, {0xe0, 0xa0, 0x70, 255},
                          {0xf8, 0xd0, 0xa8, 255}, {0x38, 0xb7, 0x64, 255}, {0x3b, 0x5d, 0xc9, 255}};

// A sprite of 17 x 17 cells (the first row and column are the cell that the offset cuts in the scaled picture): deterministic
// pseudo-random colours with some runs, so neighbours are often equal.
std::vector<int> make_sprite() {
    std::vector<int> s(17 * 17);
    std::uint32_t state = 12345;
    for (int y = 0; y < 17; ++y)
        for (int x = 0; x < 17; ++x) {
            state = state * 1664525u + 1013904223u;
            int c = int((state >> 16) % 6);
            if (x > 0 && ((state >> 8) & 3) == 0) c = s[std::size_t(y) * 17 + x - 1];
            if (y > 0 && ((state >> 10) & 3) == 0) c = s[std::size_t(y - 1) * 17 + x];
            s[std::size_t(y) * 17 + x] = c;
        }
    return s;
}

// Nearest-neighbour scale by `cell` with the first full cell starting at (ox, oy): the cell before it shows its last part.
Image scaled(const std::vector<int>& sprite, double cell, double ox, double oy) {
    const int w = int(std::ceil(ox + kCells * cell - 1e-9)), h = int(std::ceil(oy + kCells * cell - 1e-9));
    Image img = make_image(w, h);
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) {
            const int cx = int(std::floor((x + 0.5 - ox) / cell)), cy = int(std::floor((y + 0.5 - oy) / cell));
            const Rgba c = kColours[sprite[std::size_t(std::clamp(cy + 1, 0, 16)) * 17 + std::clamp(cx + 1, 0, 16)]];
            std::uint8_t* p = &img.rgba[(std::size_t(y) * w + x) * 4];
            p[0] = c.r, p[1] = c.g, p[2] = c.b, p[3] = c.a;
        }
    return img;
}

// A 3 x 3 box blur whose centre pixel counts `centre` times (1 is the plain box). A plain box over cells of 3 pixels leaves no
// trace of the grid at all (every boundary changes by the same amount), so that case keeps more of the centre.
Image box_blur(const Image& src, int centre) {
    Image out = src;
    for (int y = 0; y < src.height; ++y)
        for (int x = 0; x < src.width; ++x)
            for (int ch = 0; ch < 4; ++ch) {
                int sum = 0, n = 0;
                for (int dy = -1; dy <= 1; ++dy)
                    for (int dx = -1; dx <= 1; ++dx) {
                        const int xx = x + dx, yy = y + dy;
                        if (xx < 0 || yy < 0 || xx >= src.width || yy >= src.height) continue;
                        const int weight = dx == 0 && dy == 0 ? centre : 1;
                        sum += weight * src.rgba[(std::size_t(yy) * src.width + xx) * 4 + ch];
                        n += weight;
                    }
                out.rgba[(std::size_t(y) * src.width + x) * 4 + ch] = std::uint8_t((sum + n / 2) / n);
            }
    return out;
}

// What `snapped` should hold: the sprite, without its first row / column when the offset cut a cell that is less than half there.
bool near_colour(const Rgba& a, const Rgba& b, int tolerance) {
    return std::abs(int(a.r) - int(b.r)) <= tolerance && std::abs(int(a.g) - int(b.g)) <= tolerance &&
           std::abs(int(a.b) - int(b.b)) <= tolerance && a.a == b.a;
}

// `tolerance`: how far each channel may be from the sprite colour (JPEG does not keep exact colours).
double match(const Image& snapped, const std::vector<int>& sprite, int tolerance = 0) {
    if ((snapped.width != 16 && snapped.width != 17) || (snapped.height != 16 && snapped.height != 17)) return 0;
    const int dx = 17 - snapped.width, dy = 17 - snapped.height;
    int same = 0;
    for (int y = 0; y < snapped.height; ++y)
        for (int x = 0; x < snapped.width; ++x)
            if (near_colour(get(snapped, x, y), kColours[sprite[std::size_t(y + dy) * 17 + x + dx]], tolerance)) ++same;
    return double(same) / double(snapped.width * snapped.height);
}

struct Case {
    double cell;
    double ox, oy;
};
const Case kCases[] = {{3, 2, 1}, {4, 2, 1}, {4.5, 2, 1}};

void check_grid(const PixelGrid& g, const Case& c, double tolerance) {
    CHECK(std::abs(g.cellWidth - c.cell) <= tolerance * c.cell);
    CHECK(std::abs(g.cellHeight - c.cell) <= tolerance * c.cell);
    CHECK(std::abs(g.offsetX - c.ox) <= 0.5);
    CHECK(std::abs(g.offsetY - c.oy) <= 0.5);
    CHECK(g.columns >= 16);
    CHECK(g.columns <= 17);
    CHECK(g.rows >= 16);
    CHECK(g.rows <= 17);
    CHECK(g.confidence >= 0.5f);
    CHECK(g.confidence <= 1.0f);
}

void write_png(const AssetsProject& p, const std::string& rel, const Image& img) {
    std::filesystem::create_directories(p.file(rel).parent_path());
    const auto bytes = encode_png(img);
    std::ofstream f(p.file(rel), std::ios::binary);
    f.write(reinterpret_cast<const char*>(bytes.data()), std::streamsize(bytes.size()));
}

std::string error_of(const CommandResult& r) { return r.error.dump(); }

}  // namespace

TEST_CASE("pixel grid: a sprite scaled by nearest neighbour gives the exact grid and snaps back to the sprite") {
    const std::vector<int> sprite = make_sprite();
    for (const Case& c : kCases) {
        CAPTURE(c.cell);
        const Image img = scaled(sprite, c.cell, c.ox, c.oy);
        auto grid = detect_pixel_grid(img);
        REQUIRE_MESSAGE(grid.ok(), grid.error().message);
        check_grid(*grid, c, 0.01);
        CHECK(grid->method == "edges");
        auto snapped = snap_to_pixel_grid(img, *grid);
        REQUIRE(snapped.ok());
        CHECK(snapped->width == grid->columns);
        CHECK(snapped->height == grid->rows);
        CHECK(match(*snapped, sprite) == 1.0);
        // the same call again gives the same bytes
        auto again = snap_to_pixel_grid(img, *grid);
        REQUIRE(again.ok());
        CHECK(again->rgba == snapped->rgba);
    }
}

TEST_CASE("pixel grid: a box blur and JPEG noise still give the grid and at least 95% of the pixels") {
    const std::vector<int> sprite = make_sprite();
    for (const Case& c : kCases) {
        CAPTURE(c.cell);
        const Image clean = scaled(sprite, c.cell, c.ox, c.oy);
        const Image blurred = box_blur(clean, c.cell < 3.5 ? 5 : 1);
        auto bg = detect_pixel_grid(blurred);
        REQUIRE_MESSAGE(bg.ok(), bg.error().message);
        check_grid(*bg, c, 0.02);
        auto bs = snap_to_pixel_grid(blurred, *bg);
        REQUIRE(bs.ok());
        CHECK(match(*bs, sprite) >= 0.95);

        const auto jpg = encode_jpeg(clean, 80);
        auto noisy = decode_image(jpg.data(), jpg.size());
        REQUIRE(noisy.ok());
        auto jg = detect_pixel_grid(*noisy);
        REQUIRE_MESSAGE(jg.ok(), jg.error().message);
        check_grid(*jg, c, 0.02);
        auto js = snap_to_pixel_grid(*noisy, *jg);
        REQUIRE(js.ok());
        CHECK(match(*js, sprite, 50) >= 0.95);
    }
}

TEST_CASE("pixel grid: a 1024 pixel picture with 64 art pixels across") {
    std::vector<int> big(17 * 17);
    std::uint32_t state = 99;
    for (int& c : big) {
        state = state * 1664525u + 1013904223u;
        c = int((state >> 16) % 6);
    }
    // 17 x 17 cells of 60.2 pixels: a cell size no integer scale gives
    const Image img = scaled(big, 60.2, 20, 11);
    auto grid = detect_pixel_grid(img, PixelGridOptions{.minCell = 2, .maxCell = 200});
    REQUIRE_MESSAGE(grid.ok(), grid.error().message);
    CHECK(std::abs(grid->cellWidth - 60.2) < 0.2);
    CHECK(std::abs(grid->cellHeight - 60.2) < 0.2);
    auto snapped = snap_to_pixel_grid(img, *grid);
    REQUIRE(snapped.ok());
    CHECK(match(*snapped, big) == 1.0);
}

TEST_CASE("pixel grid: a smooth picture has no grid, and the errors say how to fix the call") {
    Image photo = make_image(160, 128);
    for (int y = 0; y < photo.height; ++y)
        for (int x = 0; x < photo.width; ++x) {
            std::uint8_t* p = &photo.rgba[(std::size_t(y) * photo.width + x) * 4];
            p[0] = std::uint8_t(x * 255 / 159);
            p[1] = std::uint8_t(128 + 100 * std::sin(x * 0.05 + y * 0.03));
            p[2] = std::uint8_t(y * 255 / 127);
            p[3] = 255;
        }
    auto none = detect_pixel_grid(photo);
    REQUIRE_FALSE(none.ok());
    CHECK(none.error().message.find("no pixel grid found") != std::string::npos);
    CHECK_FALSE(none.error().hint.empty());

    // a picture of one colour, one that is too small, and options that contradict
    auto flat = detect_pixel_grid(make_image(64, 64, {10, 20, 30, 255}));
    REQUIRE_FALSE(flat.ok());
    CHECK(flat.error().message.find("no pixel grid found") != std::string::npos);
    auto tiny = detect_pixel_grid(make_image(6, 6));
    REQUIRE_FALSE(tiny.ok());
    CHECK(tiny.error().message.find("too small") != std::string::npos);
    auto badMin = detect_pixel_grid(photo, PixelGridOptions{.minCell = 1});
    REQUIRE_FALSE(badMin.ok());
    CHECK(badMin.error().message.find("minCell") != std::string::npos);
    auto badRange = detect_pixel_grid(photo, PixelGridOptions{.minCell = 8, .maxCell = 4});
    REQUIRE_FALSE(badRange.ok());
    CHECK(detect_pixel_grid(Image{}).ok() == false);

    PixelGrid hand;
    hand.cellWidth = hand.cellHeight = 0.5;
    auto small = snap_to_pixel_grid(photo, hand);
    REQUIRE_FALSE(small.ok());
    CHECK(small.error().message.find("0.5") != std::string::npos);
    hand.cellWidth = hand.cellHeight = 4;
    SnapOptions bad;
    bad.alphaThreshold = 0;
    CHECK_FALSE(snap_to_pixel_grid(photo, hand, bad).ok());
}

TEST_CASE("pixel grid: snapping drops colours seen in a few samples and keeps transparency by majority") {
    // cells of 8: one stray pixel of another colour does not change the cell; a cell that is mostly transparent is
    Image img = make_image(32, 16);
    for (int y = 0; y < 16; ++y)
        for (int x = 0; x < 32; ++x) {
            std::uint8_t* p = &img.rgba[(std::size_t(y) * 32 + x) * 4];
            const int cell = x / 8;
            const Rgba c = cell == 0   ? kColours[1]
                           : cell == 1 ? kColours[4]
                           : cell == 2 ? kColours[5]
                                       : Rgba{0, 0, 0, 0};
            p[0] = c.r, p[1] = c.g, p[2] = c.b, p[3] = c.a;
        }
    auto put = [&](int x, int y, Rgba c) {
        std::uint8_t* p = &img.rgba[(std::size_t(y) * 32 + x) * 4];
        p[0] = c.r, p[1] = c.g, p[2] = c.b, p[3] = c.a;
    };
    put(3, 4, kColours[0]);
    put(3, 3, kColours[0]);
    put(20, 5, {0, 0, 0, 0});
    PixelGrid grid;
    grid.cellWidth = grid.cellHeight = 8;
    auto snapped = snap_to_pixel_grid(img, grid);
    REQUIRE(snapped.ok());
    REQUIRE(snapped->width == 4);
    REQUIRE(snapped->height == 2);
    CHECK(get(*snapped, 0, 0) == kColours[1]);
    CHECK(get(*snapped, 2, 0) == kColours[5]);
    CHECK(get(*snapped, 3, 0).a == 0);
    CHECK(get(*snapped, 3, 1).a == 0);
}

TEST_CASE("pixel grid: the dominant colour of a cell wins even when the first sample is the stray one") {
    Image img = make_image(16, 8);
    for (int y = 0; y < 8; ++y)
        for (int x = 0; x < 16; ++x) {
            const Rgba c = kColours[x < 8 ? 1 : 4];
            std::uint8_t* q = &img.rgba[(std::size_t(y) * 16 + x) * 4];
            q[0] = c.r, q[1] = c.g, q[2] = c.b, q[3] = c.a;
        }
    // cells of 8 sample x, y in 2..5 row by row: (2, 2) is the first sample of the cell
    auto put = [&](int x, int y, Rgba c) {
        std::uint8_t* q = &img.rgba[(std::size_t(y) * 16 + x) * 4];
        q[0] = c.r, q[1] = c.g, q[2] = c.b, q[3] = c.a;
    };
    put(2, 2, kColours[0]);
    put(10, 2, kColours[0]);
    PixelGrid grid;
    grid.cellWidth = grid.cellHeight = 8;
    auto snapped = snap_to_pixel_grid(img, grid);
    REQUIRE(snapped.ok());
    REQUIRE(snapped->width == 2);
    CHECK(get(*snapped, 0, 0) == kColours[1]);
    CHECK(get(*snapped, 1, 0) == kColours[4]);
}

TEST_CASE("pixel grid: a silhouette on a transparent background, a wide maxCell and a big noisy picture") {
    const std::vector<int> sprite = make_sprite();
    Image img = scaled(sprite, 4, 2, 1);
    for (std::size_t i = 0; i + 3 < img.rgba.size(); i += 4)
        if (img.rgba[i] == kColours[5].r && img.rgba[i + 1] == kColours[5].g && img.rgba[i + 2] == kColours[5].b)
            img.rgba[i + 3] = 0;
    auto grid = detect_pixel_grid(img);
    REQUIRE_MESSAGE(grid.ok(), grid.error().message);
    CHECK(std::abs(grid->cellWidth - 4.0) < 0.05);
    auto snapped = snap_to_pixel_grid(img, *grid);
    REQUIRE(snapped.ok());
    REQUIRE((snapped->width == 16 || snapped->width == 17));
    const int dx = 17 - snapped->width, dy = 17 - snapped->height;
    int same = 0, total = 0;
    for (int y = 0; y < snapped->height; ++y)
        for (int x = 0; x < snapped->width; ++x) {
            const int idx = sprite[std::size_t(y + dy) * 17 + x + dx];
            const Rgba got = get(*snapped, x, y);
            ++total;
            if (idx == 5 ? got.a == 0 : got == kColours[idx]) ++same;
        }
    CHECK(same == total);

    // maxCell far above a quarter of the picture is clamped, not an error
    auto wide = detect_pixel_grid(scaled(sprite, 4.5, 2, 1), PixelGridOptions{.minCell = 2, .maxCell = 4096});
    REQUIRE_MESSAGE(wide.ok(), wide.error().message);
    CHECK(std::abs(wide->cellWidth - 4.5) < 0.05);

    // a large noisy picture with a wide search ends (the work is bounded by a count of candidate periods)
    Image noise = make_image(3000, 600);
    std::uint32_t state = 5;
    for (std::size_t i = 0; i + 3 < noise.rgba.size(); i += 4) {
        state = state * 1664525u + 1013904223u;
        noise.rgba[i] = std::uint8_t(state >> 24);
        noise.rgba[i + 1] = std::uint8_t(state >> 16);
        noise.rgba[i + 2] = std::uint8_t(state >> 8);
        noise.rgba[i + 3] = 255;
    }
    auto big = detect_pixel_grid(noise, PixelGridOptions{.minCell = 2, .maxCell = 1024});
    CHECK_FALSE(big.ok());
}

TEST_CASE("image.detect_pixel_grid and image.to_pixel_art pixelSize auto") {
    AssetsProject p;
    const std::vector<int> sprite = make_sprite();
    write_png(p, "assets/art/up.png", scaled(sprite, 4.5, 2, 1));
    write_png(p, "assets/art/photo.png", [] {
        Image photo = make_image(160, 128);
        for (int y = 0; y < photo.height; ++y)
            for (int x = 0; x < photo.width; ++x) {
                std::uint8_t* q = &photo.rgba[(std::size_t(y) * photo.width + x) * 4];
                q[0] = std::uint8_t(x * 255 / 159);
                q[1] = std::uint8_t(128 + 100 * std::sin(x * 0.05 + y * 0.03));
                q[2] = std::uint8_t(y * 255 / 127);
                q[3] = 255;
            }
        return photo;
    }());

    Json r = p.ok("image.detect_pixel_grid", {{"png", "assets/art/up.png"}});
    CHECK(std::abs(r["cellWidth"].get<double>() - 4.5) < 0.05);
    CHECK(r["confidence"].get<double>() >= 0.5);
    CHECK(r["method"].is_string());
    CHECK(r["sourceSize"] == Json({{"width", 74}, {"height", 73}}));
    CHECK(r["nextSteps"].is_array());
    CHECK(r["artSize"]["width"].get<int>() >= 16);

    // a layer of a document, and a frame of it
    p.ok("image.create", {{"path", "assets/art/doc.image.json"}, {"width", 74}, {"height", 73}});
    p.ok("image.layer.add", {{"path", "assets/art/doc.image.json"},
                             {"layer", {{"kind", "pixels"}, {"name", "art"}, {"source", "assets/art/up.png"}}}});
    Json fromLayer = p.ok("image.detect_pixel_grid", {{"path", "assets/art/doc.image.json"}, {"source", "art"}});
    CHECK(std::abs(fromLayer["cellWidth"].get<double>() - 4.5) < 0.05);
    p.ok("image.frame.add", {{"path", "assets/art/doc.image.json"}, {"count", 1}});
    Json fromFrame =
        p.ok("image.detect_pixel_grid", {{"path", "assets/art/doc.image.json"}, {"source", "art"}, {"frame", 1}});
    CHECK(std::abs(fromFrame["cellWidth"].get<double>() - 4.5) < 0.05);
    auto noFrame =
        p.call("image.detect_pixel_grid", {{"path", "assets/art/doc.image.json"}, {"source", "art"}, {"frame", 9}});
    CHECK_FALSE(noFrame.ok);
    auto noPath = p.call("image.detect_pixel_grid", {{"source", "art"}});
    CHECK_FALSE(noPath.ok);

    auto noGrid = p.call("image.detect_pixel_grid", {{"png", "assets/art/photo.png"}});
    REQUIRE_FALSE(noGrid.ok);
    CHECK(error_of(noGrid).find("no pixel grid found") != std::string::npos);
    // noise has colour changes everywhere and no spacing: the answer names the measured confidence
    write_png(p, "assets/art/noise.png", [] {
        Image noise = make_image(120, 100);
        std::uint32_t state = 7;
        for (std::size_t i = 0; i + 3 < noise.rgba.size(); i += 4)
            for (int ch = 0; ch < 3; ++ch) {
                state = state * 1664525u + 1013904223u;
                noise.rgba[i + std::size_t(ch)] = std::uint8_t(state >> 24);
            }
        for (std::size_t i = 3; i < noise.rgba.size(); i += 4) noise.rgba[i] = 255;
        return noise;
    }());
    auto noisy = p.call("image.detect_pixel_grid", {{"png", "assets/art/noise.png"}});
    REQUIRE_FALSE(noisy.ok);
    CHECK((error_of(noisy).find("no pixel grid found") != std::string::npos ||
           error_of(noisy).find("confidence") != std::string::npos));
    auto both = p.call("image.detect_pixel_grid", {{"png", "assets/art/up.png"}, {"source", "x"}});
    REQUIRE_FALSE(both.ok);
    CHECK(error_of(both).find("not both") != std::string::npos);
    auto badKey = p.call("image.detect_pixel_grid", {{"png", "assets/art/up.png"}, {"minCel", 2}});
    REQUIRE_FALSE(badKey.ok);
    CHECK(error_of(badKey).find("minCell") != std::string::npos);
    auto badRange = p.call("image.detect_pixel_grid", {{"png", "assets/art/up.png"}, {"minCell", 9}, {"maxCell", 3}});
    REQUIRE_FALSE(badRange.ok);
    CHECK(error_of(badRange).find("/maxCell") != std::string::npos);

    // to_pixel_art: the palette is the five colours of the sprite, the art is the sprite
    Json palette = Json::array();
    for (int i = 0; i < 6; ++i) {
        char hex[8];
        std::snprintf(hex, sizeof hex, "#%02x%02x%02x", kColours[i].r, kColours[i].g, kColours[i].b);
        palette.push_back(Json({{"name", "c" + std::to_string(i)}, {"color", hex}}));
    }
    p.ok("image.create", {{"path", "assets/art/hero.image.json"}, {"width", 16}, {"height", 16}, {"palette", palette}});
    Json art = p.ok("image.to_pixel_art", {{"path", "assets/art/hero.image.json"},
                                           {"png", "assets/art/up.png"},
                                           {"into", "sprite"},
                                           {"pixelSize", "auto"}});
    CHECK(art["grid"]["method"].is_string());
    CHECK(std::abs(art["grid"]["cellWidth"].get<double>() - 4.5) < 0.05);
    CHECK(art["sourceSize"] == Json({{"width", 74}, {"height", 73}}));
    CHECK(art["size"]["width"] == art["grid"]["columns"]);
    CHECK(art["size"]["height"] == art["grid"]["rows"]);
    CHECK(art["colorsUsed"].get<int>() <= 6);

    auto badSize = p.call("image.to_pixel_art", {{"path", "assets/art/hero.image.json"},
                                                 {"png", "assets/art/up.png"},
                                                 {"into", "sprite2"},
                                                 {"pixelSize", "automatic"}});
    REQUIRE_FALSE(badSize.ok);
    CHECK(error_of(badSize).find("auto") != std::string::npos);
    auto photoArt = p.call("image.to_pixel_art", {{"path", "assets/art/hero.image.json"},
                                                  {"png", "assets/art/photo.png"},
                                                  {"into", "sprite2"},
                                                  {"pixelSize", "auto"}});
    REQUIRE_FALSE(photoArt.ok);
    CHECK(error_of(photoArt).find("/pixelSize") != std::string::npos);
    CHECK(error_of(photoArt).find("no pixel grid found") != std::string::npos);
    CHECK(error_of(photoArt).find("by hand") != std::string::npos);
    auto noiseArt = p.call("image.to_pixel_art", {{"path", "assets/art/hero.image.json"},
                                                  {"png", "assets/art/noise.png"},
                                                  {"into", "sprite2"},
                                                  {"pixelSize", "auto"}});
    REQUIRE_FALSE(noiseArt.ok);
    CHECK(error_of(noiseArt).find("confidence") != std::string::npos);
    CHECK(error_of(noiseArt).find("by hand") != std::string::npos);

    // the grid options belong to "auto": with a hand-given size they are ignored, and the result says so
    Json manual = p.ok("image.to_pixel_art", {{"path", "assets/art/hero.image.json"},
                                              {"png", "assets/art/up.png"},
                                              {"into", "sprite3"},
                                              {"pixelSize", 4},
                                              {"minCell", 3},
                                              {"minConfidence", 0.7}});
    REQUIRE(manual.contains("warnings"));
    const std::string warned = manual["warnings"].dump();
    CHECK(warned.find("minCell") != std::string::npos);
    CHECK(warned.find("minConfidence") != std::string::npos);
    CHECK(warned.find("maxCell") == std::string::npos);
    CHECK(warned.find("\\\"auto\\\"") != std::string::npos);
}

TEST_CASE("pixel grid: a large picture with 4.5 pixel cells and a wide maxCell still gives the exact cell") {
    // 266 x 266 art pixels of 4.5 px: a 1200 px picture, searched between 2 and 4096 (clamped to a quarter of the picture)
    constexpr int kArt = 266;
    std::vector<int> art(std::size_t(kArt) * kArt);
    std::uint32_t state = 4242;
    for (int y = 0; y < kArt; ++y)
        for (int x = 0; x < kArt; ++x) {
            state = state * 1664525u + 1013904223u;
            int c = int((state >> 16) % 6);
            if (x > 0 && ((state >> 8) & 3) == 0) c = art[std::size_t(y) * kArt + x - 1];
            if (y > 0 && ((state >> 10) & 3) == 0) c = art[std::size_t(y - 1) * kArt + x];
            art[std::size_t(y) * kArt + x] = c;
        }
    const double cell = 4.5;
    const int size = int(std::ceil(kArt * cell));
    Image img = make_image(size, size);
    for (int y = 0; y < size; ++y)
        for (int x = 0; x < size; ++x) {
            const int cx = std::min(kArt - 1, int(std::floor((x + 0.5) / cell)));
            const int cy = std::min(kArt - 1, int(std::floor((y + 0.5) / cell)));
            const Rgba c = kColours[art[std::size_t(cy) * kArt + cx]];
            std::uint8_t* q = &img.rgba[(std::size_t(y) * size + x) * 4];
            q[0] = c.r, q[1] = c.g, q[2] = c.b, q[3] = c.a;
        }
    auto grid = detect_pixel_grid(img, PixelGridOptions{.minCell = 2, .maxCell = 4096});
    REQUIRE_MESSAGE(grid.ok(), grid.error().message);
    CHECK(std::abs(grid->cellWidth - cell) < 0.01);
    CHECK(std::abs(grid->cellHeight - cell) < 0.01);
    CHECK(grid->columns >= kArt - 1);
    CHECK(grid->columns <= kArt);
}
