// Palettes (fa/core/palette.h): the built-ins, every reader with its good files and its errors, the picture reader, the entry point
// that picks the format, the nearest-colour search, and the indexed PNG writer (fa/core/image.h).
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <limits>
#include <set>
#include <string>
#include <vector>

#include "fa/core/image.h"
#include "fa/core/palette.h"

using namespace fa;

namespace {

std::vector<std::uint8_t> bytes_of(const std::string& s) { return std::vector<std::uint8_t>(s.begin(), s.end()); }

bool fails_with(const Result<Palette>& r, const std::string& needle) {
    return !r.ok() && r.error().message.find(needle) != std::string::npos && !r.error().hint.empty();
}

PaletteColor col(std::uint8_t r, std::uint8_t g, std::uint8_t b, std::uint8_t a = 255) {
    return PaletteColor{r, g, b, a};
}

}  // namespace

TEST_CASE("built-in palettes: the names, the sizes and some colours") {
    const auto& names = builtin_palette_names();
    CHECK(names == std::vector<std::string>{"1bit", "handheld4", "grey4", "grey8", "pc16", "rgb332", "websafe216"});
    const std::size_t sizes[] = {2, 4, 4, 8, 16, 256, 216};
    for (std::size_t i = 0; i < names.size(); ++i) {
        const Palette* p = builtin_palette(names[i]);
        REQUIRE(p != nullptr);
        CHECK(p->name == names[i]);
        CHECK(p->size() == sizes[i]);
        CHECK(p->size() <= kMaxPaletteColors);
        for (const PaletteColor& c : p->colors) CHECK(c.a == 255);
    }
    CHECK(builtin_palette("1BIT") == builtin_palette("1bit"));  // case-insensitive
    CHECK(builtin_palette("nes") == nullptr);
    CHECK(builtin_palette("1bit")->colors == std::vector<PaletteColor>{col(0, 0, 0), col(255, 255, 255)});
    const Palette& green = *builtin_palette("handheld4");
    CHECK(green.colors[0].g < green.colors[3].g);  // dark to light
    CHECK(green.colors[0] == col(0x0f, 0x38, 0x0f));
    CHECK(builtin_palette("grey4")->colors[1] == col(85, 85, 85));
    CHECK(builtin_palette("grey8")->colors[7] == col(255, 255, 255));
    CHECK(builtin_palette("pc16")->colors[6] == col(0xaa, 0x55, 0x00));  // brown, not dark yellow
    CHECK(builtin_palette("pc16")->colors[15] == col(255, 255, 255));
    const Palette& rgb332 = *builtin_palette("rgb332");
    CHECK(rgb332.colors[0xE0] == col(255, 0, 0));
    CHECK(rgb332.colors[0x1C] == col(0, 255, 0));
    CHECK(rgb332.colors[0x03] == col(0, 0, 255));
    CHECK(rgb332.colors[0xFF] == col(255, 255, 255));
    const Palette& web = *builtin_palette("websafe216");
    CHECK(web.colors[1] == col(0, 0, 51));
    CHECK(web.colors[6] == col(0, 51, 0));
    CHECK(web.colors[215] == col(255, 255, 255));
}

TEST_CASE("palette readers: JASC text") {
    const std::string good = "JASC-PAL\r\n0100\r\n3\r\n255 0 0\r\n0 255 0\r\n  0 0 255\r\n\r\n";
    auto p = parse_palette_jasc(good, "dir/sky.pal");
    REQUIRE(p.ok());
    CHECK(p->name == "sky");
    CHECK(p->colors == std::vector<PaletteColor>{col(255, 0, 0), col(0, 255, 0), col(0, 0, 255)});

    auto badHeader = parse_palette_jasc("PAL\n0100\n1\n0 0 0\n", "a.pal");
    CHECK(fails_with(badHeader, "a.pal:1:"));
    CHECK(fails_with(parse_palette_jasc("JASC-PAL\n0200\n1\n0 0 0\n", "a.pal"), "a.pal:2:"));
    CHECK(fails_with(parse_palette_jasc("JASC-PAL\n0100\n", "a.pal"), "a.pal:3:"));
    CHECK(fails_with(parse_palette_jasc("JASC-PAL\n0100\nmany\n", "a.pal"), "a.pal:3:"));
    CHECK(fails_with(parse_palette_jasc("JASC-PAL\n0100\n257\n", "a.pal"), "more than the 256"));
    CHECK(fails_with(parse_palette_jasc("JASC-PAL\n0100\n2\n0 0 0\n", "a.pal"), "declares 2 colours but has 1"));
    CHECK(fails_with(parse_palette_jasc("JASC-PAL\n0100\n1\n0 0 0\n1 1 1\n", "a.pal"), "a.pal:5:"));
    auto big = parse_palette_jasc("JASC-PAL\n0100\n1\n0 300 0\n", "a.pal");
    CHECK(fails_with(big, "a.pal:4:"));
    CHECK(big.error().message.find("green value '300'") != std::string::npos);
    CHECK(fails_with(parse_palette_jasc("JASC-PAL\n0100\n1\n0 0\n", "a.pal"), "blue value is missing"));
    CHECK(fails_with(parse_palette_jasc("JASC-PAL\n0100\n1\n0 0 0 9\n", ""), "the palette:4:"));
}

TEST_CASE("palette readers: RIFF binary") {
    std::vector<std::uint8_t> riff = {'R', 'I', 'F', 'F', 0,    0,    0, 0, 'P', 'A', 'L', ' ', 'd', 'a', 't', 'a',
                                      0,   0,   0,   0,   0x00, 0x03, 2, 0, 10,  20,  30,  0,   40,  50,  60,  0};
    auto p = parse_palette_riff(riff, "w.pal");
    REQUIRE(p.ok());
    CHECK(p->colors == std::vector<PaletteColor>{col(10, 20, 30), col(40, 50, 60)});

    auto cut = riff;
    cut.resize(28);
    CHECK(fails_with(parse_palette_riff(cut, "w.pal"), "ends inside the colours"));
    auto wrongType = riff;
    wrongType[8] = 'W';
    CHECK(fails_with(parse_palette_riff(wrongType, "w.pal"), "not a palette"));
    auto noRiff = riff;
    noRiff[0] = 'X';
    CHECK(fails_with(parse_palette_riff(noRiff, "w.pal"), "starts with \"RIFF\""));
    auto version = riff;
    version[21] = 4;
    CHECK(fails_with(parse_palette_riff(version, "w.pal"), "version"));
    auto empty = riff;
    empty[22] = 0;
    CHECK(fails_with(parse_palette_riff(empty, "w.pal"), "no colours"));
    CHECK(fails_with(parse_palette_riff(std::vector<std::uint8_t>(riff.begin(), riff.begin() + 14), "w.pal"), "data"));
    CHECK(fails_with(parse_palette_riff(std::vector<std::uint8_t>{}, "w.pal"), "RIFF"));
}

TEST_CASE("palette readers: GIMP .gpl") {
    const std::string good =
        "GIMP Palette\nName: Sunset\nColumns: 4\n# a comment\n255   0   0  Red\n  0 128 255\tSky blue\n\n";
    auto p = parse_palette_gpl(good, "x.gpl");
    REQUIRE(p.ok());
    CHECK(p->name == "Sunset");
    CHECK(p->colors == std::vector<PaletteColor>{col(255, 0, 0), col(0, 128, 255)});
    auto unnamed = parse_palette_gpl("GIMP Palette\r\n1 2 3\r\n", "dir\\mine.gpl");
    REQUIRE(unnamed.ok());
    CHECK(unnamed->name == "mine");

    CHECK(fails_with(parse_palette_gpl("Palette\n1 2 3\n", "x.gpl"), "x.gpl:1:"));
    auto bad = parse_palette_gpl("GIMP Palette\n# c\nred green blue\n", "x.gpl");
    CHECK(fails_with(bad, "x.gpl:3:"));
    CHECK(fails_with(parse_palette_gpl("GIMP Palette\n1 2 256\n", "x.gpl"), "blue value '256'"));
    CHECK(fails_with(parse_palette_gpl("GIMP Palette\nName: only\n", "x.gpl"), "no colours"));
    std::string many = "GIMP Palette\n";
    for (int i = 0; i < 257; ++i) many += "1 2 3\n";
    CHECK(fails_with(parse_palette_gpl(many, "x.gpl"), "x.gpl:258:"));
}

TEST_CASE("palette readers: hex lists") {
    const std::string good =
        "; my colours\r\n#1a1c2c\r\n5d275d  ; plum\r\n\r\n// more\r\n# 8 digits next\r\n#FF000080\r\nb13e53 # red\r\n";
    auto p = parse_palette_hex(good, "col.hex");
    REQUIRE(p.ok());
    CHECK(p->name == "col");
    CHECK(p->colors == std::vector<PaletteColor>{col(0x1a, 0x1c, 0x2c), col(0x5d, 0x27, 0x5d), col(255, 0, 0, 0x80),
                                                 col(0xb1, 0x3e, 0x53)});

    auto bad = parse_palette_hex("ffffff\n12345\n", "col.hex");
    CHECK(fails_with(bad, "col.hex:2:"));
    CHECK(bad.error().message.find("'12345'") != std::string::npos);
    CHECK(fails_with(parse_palette_hex("ffffff\nzzzzzz\n", "col.hex"), "col.hex:2:"));
    CHECK(fails_with(parse_palette_hex("ffffff extra\n", "col.hex"), "unexpected text 'extra'"));
    CHECK(fails_with(parse_palette_hex("; nothing\n\n", "col.hex"), "no colours"));
    std::string many;
    for (int i = 0; i < 257; ++i) many += "010203\n";
    CHECK(fails_with(parse_palette_hex(many, "col.hex"), "col.hex:257:"));
}

TEST_CASE("palette_from_image: distinct colours in reading order") {
    Image img;
    img.width = 3;
    img.height = 2;
    // reading order: blue, red, blue (again), transparent, green, red (again)
    img.rgba = {0, 0, 255, 255, 255, 0, 0, 255, 0, 0, 255, 255, 9, 9, 9, 0, 0, 255, 0, 255, 255, 0, 0, 255};
    auto p = palette_from_image(img, "dir/art.png");
    REQUIRE(p.ok());
    CHECK(p->name == "art");
    CHECK(p->colors == std::vector<PaletteColor>{col(0, 0, 255), col(255, 0, 0), col(0, 255, 0)});

    Image many;
    many.width = 257;
    many.height = 1;
    for (int i = 0; i < 257; ++i)
        many.rgba.insert(many.rgba.end(), {std::uint8_t(i & 255), std::uint8_t(i >> 8), 0, 255});
    CHECK(fails_with(palette_from_image(many, "big.png"), "more than 256"));
    many.width = 256;
    many.rgba.resize(256 * 4);
    CHECK(palette_from_image(many, "ok.png").ok());

    Image clear;
    clear.width = 1;
    clear.height = 1;
    clear.rgba = {1, 2, 3, 0};
    CHECK(fails_with(palette_from_image(clear, "clear.png"), "no opaque pixels"));
}

TEST_CASE("load_palette picks the reader from the content, then the extension") {
    auto jasc = load_palette(bytes_of("JASC-PAL\n0100\n1\n1 2 3\n"), "x.pal");
    REQUIRE(jasc.ok());
    CHECK(jasc->colors[0] == col(1, 2, 3));
    auto jascNoExt = load_palette(bytes_of("\xEF\xBB\xBFJASC-PAL\n0100\n1\n1 2 3\n"));
    CHECK(jascNoExt.ok());
    auto gpl = load_palette(bytes_of("GIMP Palette\n4 5 6 n\n"), "renamed.txt");
    REQUIRE(gpl.ok());
    CHECK(gpl->colors[0] == col(4, 5, 6));
    auto riff = load_palette(std::vector<std::uint8_t>{'R', 'I', 'F', 'F', 0, 0, 0, 0, 'P', 'A', 'L', ' ', 'd', 'a',
                                                       't', 'a', 0,   0,   0, 0, 0, 3, 1,   0,   7,   8,   9,   0},
                             "x.pal");
    REQUIRE(riff.ok());
    CHECK(riff->colors[0] == col(7, 8, 9));
    auto hex = load_palette(bytes_of("ff0000\n00ff00\n"), "x.hex");
    REQUIRE(hex.ok());
    CHECK(hex->size() == 2);
    CHECK(load_palette(bytes_of("ff0000\n"), "colours").ok());  // no extension: a hex list

    Image img;
    img.width = 2;
    img.height = 1;
    img.rgba = {1, 2, 3, 255, 4, 5, 6, 255};
    const auto png = encode_png(img);
    auto fromPng = load_palette(png, "pal.png");
    REQUIRE(fromPng.ok());
    CHECK(fromPng->colors == std::vector<PaletteColor>{col(1, 2, 3), col(4, 5, 6)});
    CHECK(load_palette(png, "wrong-name.hex").ok());  // the content wins

    auto empty = load_palette({}, "x.pal");
    CHECK(!empty.ok());
    auto garbage = load_palette(bytes_of("this is not a palette\n"), "x.dat");
    CHECK(!garbage.ok());
    CHECK(garbage.error().hint.find("JASC") != std::string::npos);
    auto notPal = load_palette(bytes_of("hello"), "x.pal");
    CHECK(!notPal.ok());
    CHECK(notPal.error().message.find("JASC-PAL") != std::string::npos);
    auto badPng = load_palette(bytes_of("not really a picture"), "x.png");
    CHECK(!badPng.ok());
    CHECK(!load_palette(bytes_of("zz\n"), "x.hex").ok());
}

TEST_CASE("nearest_index and PaletteMatcher: OKLab nearest, first entry on a tie") {
    const Palette& pc16 = *builtin_palette("pc16");
    PaletteMatcher matcher(pc16);
    for (std::size_t i = 0; i < pc16.size(); ++i) {
        const PaletteColor& c = pc16.colors[i];
        CHECK(nearest_index(pc16, c.r, c.g, c.b) == int(i));
        CHECK(matcher.nearest(c.r, c.g, c.b) == int(i));
        const float rgb[3] = {c.r / 255.0f, c.g / 255.0f, c.b / 255.0f};
        CHECK(matcher.nearest(rgb) == int(i));
    }
    const Palette& bit = *builtin_palette("1bit");
    CHECK(nearest_index(bit, 20, 20, 20) == 0);
    CHECK(nearest_index(bit, 235, 235, 235) == 1);
    CHECK(nearest_index(Palette{}, 1, 2, 3) == -1);
    const float none[3] = {0.5f, 0.5f, 0.5f};
    CHECK(PaletteMatcher(Palette{}).nearest(none) == -1);
    // Equal colours: the first wins.
    Palette twins;
    twins.colors = {col(10, 10, 10), col(200, 0, 0), col(10, 10, 10)};
    CHECK(nearest_index(twins, 10, 10, 10) == 0);
    const float dark[3] = {10 / 255.0f, 10 / 255.0f, 10 / 255.0f};
    CHECK(PaletteMatcher(twins).nearest(dark) == 0);
    // A colour that is NaN compares less than nothing: it takes entry 0, never "no entry" (-1) on a palette that has some.
    const float nan = std::numeric_limits<float>::quiet_NaN(), inf = std::numeric_limits<float>::infinity();
    const float notANumber[3] = {nan, 0.5f, nan}, infinite[3] = {inf, -inf, nan};
    CHECK(PaletteMatcher(twins).nearest(notANumber) == 0);
    CHECK(PaletteMatcher(twins).nearest(infinite) >= 0);
    CHECK(PaletteMatcher(Palette{}).nearest(notANumber) == -1);
    const auto lab = oklab_from_srgb(none);
    CHECK(lab[0] == doctest::Approx(0.5981f).epsilon(0.001));  // OKLab lightness of sRGB 0.5 grey
    CHECK(std::abs(lab[1]) < 0.001f);
}

namespace {

// The chunks of a PNG file: tag -> data (the first of each tag).
struct Chunks {
    std::vector<std::pair<std::string, std::vector<std::uint8_t>>> list;
    const std::vector<std::uint8_t>* find(const std::string& tag) const {
        for (const auto& c : list)
            if (c.first == tag) return &c.second;
        return nullptr;
    }
};

Chunks chunks_of(const std::vector<std::uint8_t>& png) {
    Chunks out;
    std::size_t at = 8;
    while (at + 12 <= png.size()) {
        const std::size_t len =
            std::size_t(png[at]) << 24 | std::size_t(png[at + 1]) << 16 | std::size_t(png[at + 2]) << 8 | png[at + 3];
        out.list.push_back({std::string(png.begin() + std::ptrdiff_t(at + 4), png.begin() + std::ptrdiff_t(at + 8)),
                            std::vector<std::uint8_t>(png.begin() + std::ptrdiff_t(at + 8),
                                                      png.begin() + std::ptrdiff_t(at + 8 + len))});
        at += 12 + len;
    }
    return out;
}

Palette ramp(std::size_t n, bool alpha) {
    Palette p;
    for (std::size_t i = 0; i < n; ++i)
        p.colors.push_back(
            col(std::uint8_t(i * 7), std::uint8_t(255 - i), std::uint8_t(i * 3), alpha && i % 2 == 1 ? 100 : 255));
    return p;
}

}  // namespace

TEST_CASE("encode_png_indexed: PLTE in palette order, tRNS only with alpha, depth by palette size, decodes to the "
          "palette colours") {
    struct Case {
        std::size_t colors;
        int depth;
        int width, height;
    };
    for (const Case& c : {Case{2, 1, 13, 3}, Case{3, 2, 7, 5}, Case{4, 2, 16, 2}, Case{9, 4, 5, 4}, Case{16, 4, 33, 2},
                          Case{17, 8, 9, 3}, Case{256, 8, 20, 20}}) {
        CAPTURE(c.colors);
        for (bool alpha : {false, true}) {
            const Palette palette = ramp(c.colors, alpha);
            std::vector<std::uint8_t> indices(std::size_t(c.width) * std::size_t(c.height));
            for (std::size_t i = 0; i < indices.size(); ++i) indices[i] = std::uint8_t((i * 5 + 1) % c.colors);
            const auto png = encode_png_indexed(c.width, c.height, indices, palette);
            REQUIRE(!png.empty());
            CHECK(png == encode_png_indexed(c.width, c.height, indices, palette));  // deterministic
            const Chunks ch = chunks_of(png);
            REQUIRE(ch.find("IHDR") != nullptr);
            CHECK((*ch.find("IHDR"))[8] == c.depth);
            CHECK((*ch.find("IHDR"))[9] == 3);  // colour type: indexed
            REQUIRE(ch.find("PLTE") != nullptr);
            const auto& plte = *ch.find("PLTE");
            REQUIRE(plte.size() == c.colors * 3);
            for (std::size_t i = 0; i < c.colors; ++i) {
                CHECK(plte[i * 3] == palette.colors[i].r);
                CHECK(plte[i * 3 + 1] == palette.colors[i].g);
                CHECK(plte[i * 3 + 2] == palette.colors[i].b);
            }
            CHECK((ch.find("tRNS") != nullptr) == alpha);
            if (alpha) {
                const auto& trns = *ch.find("tRNS");
                REQUIRE(trns.size() == (c.colors % 2 == 0 ? c.colors : c.colors - 1));  // up to the last odd index
                for (std::size_t i = 0; i < trns.size(); ++i) CHECK(trns[i] == palette.colors[i].a);
            }
            CHECK(ch.find("IDAT") != nullptr);
            CHECK(ch.list.back().first == "IEND");

            auto img = decode_image(png.data(), png.size());
            REQUIRE(img.ok());
            REQUIRE(img->width == c.width);
            REQUIRE(img->height == c.height);
            bool same = true;
            for (std::size_t i = 0; i < indices.size() && same; ++i) {
                const PaletteColor& want = palette.colors[indices[i]];
                const std::uint8_t* got = &img->rgba[i * 4];
                same = got[0] == want.r && got[1] == want.g && got[2] == want.b && got[3] == want.a;
            }
            CHECK(same);
        }
    }
}

TEST_CASE("encode_png_indexed: tRNS stops at the last entry that is not opaque; bad input gives no bytes") {
    Palette p = ramp(4, false);
    p.colors[1].a = 0;
    const std::vector<std::uint8_t> indices = {0, 1, 2, 3};
    const Chunks ch = chunks_of(encode_png_indexed(2, 2, indices, p));
    REQUIRE(ch.find("tRNS") != nullptr);
    CHECK(*ch.find("tRNS") == std::vector<std::uint8_t>{255, 0});

    CHECK(encode_png_indexed(0, 2, indices, p).empty());
    CHECK(encode_png_indexed(2, 0, indices, p).empty());
    CHECK(encode_png_indexed(2, 2, std::vector<std::uint8_t>{0, 1, 2}, p).empty());  // too few indices
    CHECK(encode_png_indexed(2, 2, std::vector<std::uint8_t>{0, 1, 2, 4}, p)
              .empty());  // index 4 is not in a 4-colour palette
    CHECK(encode_png_indexed(2, 2, indices, Palette{}).empty());
    CHECK(encode_png_indexed(1, 1, std::vector<std::uint8_t>{0}, ramp(257, false)).empty());
    CHECK(encode_png_indexed(1, 1, std::vector<std::uint8_t>{0}, ramp(1, false)).size() >
          8);  // one colour is fine (depth 1)
}

// ---- quantize_colours ---------------------------------------------------------------------------------------------------

namespace {

Image strip(int w, int h) {
    Image img;
    img.width = w;
    img.height = h;
    img.rgba.assign(std::size_t(w) * std::size_t(h) * 4, 255);
    return img;
}

void put(Image& img, int x, int y, PaletteColor c) {
    std::uint8_t* p = &img.rgba[(std::size_t(y) * std::size_t(img.width) + std::size_t(x)) * 4];
    p[0] = c.r, p[1] = c.g, p[2] = c.b, p[3] = c.a;
}

bool has_colour(const Palette& p, PaletteColor c) {
    return std::find(p.colors.begin(), p.colors.end(), c) != p.colors.end();
}

}  // namespace

TEST_CASE("quantize_colours: a picture with few colours gets exactly those colours, most used first") {
    Image img = strip(10, 10);
    for (int y = 0; y < 10; ++y)
        for (int x = 0; x < 10; ++x)
            put(img, x, y, x < 6 ? col(200, 30, 30) : y < 5 ? col(20, 90, 220) : col(250, 240, 20));
    put(img, 0, 0, col(1, 2, 3, 0));  // transparent: not a colour
    const Palette p = quantize_colours(img, 3);
    REQUIRE(p.size() == 3);
    CHECK(p.colors[0] == col(200, 30, 30));
    CHECK(has_colour(p, col(20, 90, 220)));
    CHECK(has_colour(p, col(250, 240, 20)));
    // more colours allowed than the picture has: still those three
    CHECK(quantize_colours(img, 40).colors == p.colors);
    // fewer: two colours (cluster means, so not necessarily colours of the picture)
    CHECK(quantize_colours(img, 2).size() == 2);
    // nothing opaque, or an empty picture: an empty palette
    Image clear = strip(2, 2);
    for (std::size_t i = 3; i < clear.rgba.size(); i += 4) clear.rgba[i] = 0;
    CHECK(quantize_colours(clear, 4).empty());
    CHECK(quantize_colours(Image{}, 4).empty());
}

TEST_CASE("quantize_colours: a gradient to 8 colours is the same every run and every seed, and pinned") {
    Image img = strip(256, 1);
    for (int x = 0; x < 256; ++x)
        put(img, x, 0, col(std::uint8_t(x), std::uint8_t(255 - x), std::uint8_t((x * 3) & 255)));
    const Palette a = quantize_colours(img, 8), b = quantize_colours(img, 8), c = quantize_colours(img, 8, 12345);
    REQUIRE(a.size() == 8);
    CHECK(a.colors == b.colors);
    CHECK(a.colors == c.colors);
    for (const PaletteColor& k : a.colors) CHECK(k.a == 255);
    // distinct colours and each one near some pixel of the gradient (the mean of a slice of it)
    for (std::size_t i = 0; i < a.size(); ++i)
        for (std::size_t j = i + 1; j < a.size(); ++j) CHECK(!(a.colors[i] == a.colors[j]));
    const std::vector<PaletteColor> pinned = {col(109, 148, 76), col(150, 107, 194), col(20, 237, 64),
                                              col(185, 71, 48),  col(241, 18, 211),  col(213, 44, 127),
                                              col(50, 206, 150), col(74, 181, 222)};
    CHECK(a.colors == pinned);
}

TEST_CASE(
    "quantize_colours: a noisy picture with over 200000 distinct colours still gives k colours, the same every run") {
    Image img = strip(512, 512);
    for (int i = 0; i < 512 * 512; ++i) {
        const std::uint32_t v =
            (std::uint32_t(i) * 2654435u + 12345u) & 0xFFFFFFu;  // odd multiplier: every i is a distinct colour
        put(img, i % 512, i / 512, col(std::uint8_t(v >> 16), std::uint8_t(v >> 8), std::uint8_t(v)));
    }
    const Palette a = quantize_colours(img, 16), b = quantize_colours(img, 16, 99);
    CHECK(a.size() == 16);
    CHECK(a.colors == b.colors);
    for (const PaletteColor& k : a.colors) CHECK(k.a == 255);
}

TEST_CASE(
    "quantize_colours: a picture over the histogram cap is cut to the fewest bits that fit, and says nothing else") {
    // The cut is the same as quantizing a picture whose channels were cut that way first (the low bits set to the middle of the step).
    const auto cut = [](const Image& src, int shift) {
        Image out = src;
        for (std::size_t i = 0; i < out.rgba.size(); i += 4)
            for (int k = 0; k < 3; ++k)
                out.rgba[i + k] = std::uint8_t(std::min(255, ((out.rgba[i + k] >> shift) << shift) + (1 << shift) / 2));
        return out;
    };
    const auto distinct = [](const Image& img) {
        std::set<std::uint32_t> colours;
        for (std::size_t i = 0; i < img.rgba.size(); i += 4)
            colours.insert(std::uint32_t(img.rgba[i]) << 16 | std::uint32_t(img.rgba[i + 1]) << 8 | img.rgba[i + 2]);
        return colours.size();
    };
    // 262144 distinct colours at 8 bits, 32768 at 7 bits: the 7-bit cut is enough
    Image seven = strip(512, 512);
    for (int i = 0; i < 512 * 512; ++i)
        put(seven, i % 512, i / 512,
            col(std::uint8_t(i & 63), std::uint8_t((i >> 6) & 63), std::uint8_t((i >> 12) & 63)));
    REQUIRE(distinct(seven) == 262144);
    REQUIRE(distinct(cut(seven, 1)) == 32768);
    const Palette a = quantize_colours(seven, 16);
    REQUIRE(a.size() == 16);
    CHECK(a.colors == quantize_colours(cut(seven, 1), 16).colors);
    CHECK(a.colors != quantize_colours(cut(seven, 2), 16).colors);  // not the 6-bit cut

    // 262144 distinct colours at 7 bits (all even values at 8): the 7-bit cut is still over the cap, so 6 bits
    Image six = strip(512, 512);
    for (int i = 0; i < 512 * 512; ++i)
        put(six, i % 512, i / 512,
            col(std::uint8_t((i & 127) << 1), std::uint8_t(((i >> 7) & 127) << 1),
                std::uint8_t(((i >> 14) & 127) << 1)));
    REQUIRE(distinct(six) == 262144);
    REQUIRE(distinct(cut(six, 1)) == 262144);
    REQUIRE(distinct(cut(six, 2)) < 200000);
    const Palette b = quantize_colours(six, 16);
    REQUIRE(b.size() == 16);
    CHECK(b.colors == quantize_colours(cut(six, 2), 16).colors);
}

TEST_CASE("quantize_colours: the weight of the pixels decides, and the limit is clamped") {
    // 1000 near-black pixels and 4 different bright ones: two colours keep the black apart from the brights
    Image img = strip(1004, 1);
    for (int x = 0; x < 1000; ++x) put(img, x, 0, col(std::uint8_t(x % 4), 0, 0));
    put(img, 1000, 0, col(255, 255, 0));
    put(img, 1001, 0, col(250, 250, 10));
    put(img, 1002, 0, col(255, 250, 0));
    put(img, 1003, 0, col(240, 255, 20));
    const Palette two = quantize_colours(img, 2);
    REQUIRE(two.size() == 2);
    CHECK(two.colors[0].r < 10);
    CHECK(two.colors[1].r > 230);
    CHECK(two.colors[1].g > 230);
    CHECK(quantize_colours(img, 0).size() == 1);       // clamped up to one colour
    CHECK(quantize_colours(img, 100000).size() == 8);  // clamped to 256, the picture has 8 distinct colours
}
