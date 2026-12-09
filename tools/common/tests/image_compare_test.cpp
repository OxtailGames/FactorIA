// compare_images (fa/tooling/image_compare.h): generated pictures, so each test says which dimension must come first.
#include <doctest.h>

#include <cmath>

#include "asset_test_helpers.h"
#include "fa/tooling/image_compare.h"

using namespace fa;
using namespace fa::testing;

namespace {

// A grey-blue backdrop with a few boxes: some edges, a few colours.
Image scene_picture(int w, int h, Rgba box = {200, 50, 50, 255}) {
    Image img = make_image(w, h, {90, 100, 120, 255});
    fill_rect(img, w / 8, h / 4, w / 4, h / 2, box);
    fill_rect(img, w / 2, h / 8, w / 3, h / 4, {230, 220, 60, 255});
    return img;
}

Image scaled(const Image& src, double k) {
    Image out = src;
    for (std::size_t i = 0; i < out.rgba.size(); i += 4)
        for (std::size_t c = 0; c < 3; ++c) out.rgba[i + c] = std::uint8_t(std::lround(out.rgba[i + c] * k));
    return out;
}

const ImageDifference* find(const ImageComparison& c, const std::string& dim) {
    for (const ImageDifference& d : c.differences)
        if (d.dimension == dim) return &d;
    return nullptr;
}

ImageComparison must_compare(const Image& game, const Image& ref, const ImageCompareOptions& o = {}) {
    auto r = compare_images(game, ref, o);
    REQUIRE_MESSAGE(r.ok(), r.error().to_string());
    return *r;
}

}  // namespace

TEST_CASE("compare_images: identical pictures differ in nothing, and every dimension is listed") {
    const Image a = scene_picture(256, 128);
    const ImageComparison c = must_compare(a, a);
    REQUIRE(c.differences.size() == 5);
    for (const ImageDifference& d : c.differences) {
        CHECK(d.severity == 0.0);
        CHECK_FALSE(d.summary.empty());
        if (d.measured) CHECK_FALSE(d.fix.empty());
    }
    CHECK(find(c, "palette")->measured);
    CHECK(find(c, "palette")->details["missing"].empty());
}

TEST_CASE("compare_images: a darker copy differs in value first and says to raise the mid tones") {
    const Image ref = scene_picture(256, 128);
    const ImageComparison c = must_compare(scaled(ref, 0.6), ref);
    REQUIRE_FALSE(c.differences.empty());
    CHECK(c.differences.front().dimension == "value");
    const ImageDifference& v = *find(c, "value");
    CHECK(v.game < v.reference);
    CHECK(v.severity > 0.5);
    CHECK(v.fix.find("darker") != std::string::npos);
    CHECK(v.fix.find("raise") != std::string::npos);
    CHECK(v.details["low"]["game"].get<double>() < v.details["low"]["reference"].get<double>());
}

TEST_CASE("compare_images: a hue shift at the same lightness and chroma differs in palette first") {
    const Image ref = scene_picture(256, 128);
    const OkLab want = srgb_to_oklab(200, 50, 50);
    const double wantC = std::sqrt(want.a * want.a + want.b * want.b);
    // Another hue with the same lightness and chroma, so only the palette changes.
    double best = 1e9;
    Rgba pick{};
    for (int r = 0; r < 256; r += 2)
        for (int g = 0; g < 256; g += 2)
            for (int b = 0; b < 256; b += 3) {
                const OkLab lab = srgb_to_oklab(std::uint8_t(r), std::uint8_t(g), std::uint8_t(b));
                const double chroma = std::sqrt(lab.a * lab.a + lab.b * lab.b);
                const double dot = (lab.a * want.a + lab.b * want.b) / (std::max(chroma, 1e-6) * wantC);
                if (dot > 0.0) continue;  // at least 90 degrees away
                const double err = std::abs(lab.L - want.L) + std::abs(chroma - wantC);
                if (err < best) {
                    best = err;
                    pick = {std::uint8_t(r), std::uint8_t(g), std::uint8_t(b), 255};
                }
            }
    REQUIRE(best < 0.01);
    const ImageComparison c = must_compare(scene_picture(256, 128, pick), ref);
    CHECK(c.differences.front().dimension == "palette");
    const ImageDifference& p = *find(c, "palette");
    CHECK(p.severity > 0.5);
    CHECK_FALSE(p.details["missing"].empty());  // the reference's red is lacking
    CHECK(p.summary.find("lacks") != std::string::npos);
    CHECK(find(c, "value")->severity < p.severity);
    CHECK(find(c, "silhouette")->severity < p.severity);
}

TEST_CASE("compare_images: a busier picture differs in silhouette first") {
    Image flat = make_image(256, 128, {70, 70, 70, 255});
    fill_rect(flat, 154, 0, 102, 128, {170, 170, 170, 255});  // 60% dark, one edge
    Image busy = make_image(256, 128, {70, 70, 70, 255});
    for (int x = 0; x < 256; ++x)
        if (x % 5 >= 3) fill_rect(busy, x, 0, 1, 128, {170, 170, 170, 255});  // 60% dark, many edges
    const ImageComparison c = must_compare(busy, flat);
    CHECK(c.differences.front().dimension == "silhouette");
    const ImageDifference& s = c.differences.front();
    CHECK(s.game > s.reference);
    CHECK(s.severity > 0.5);
    CHECK(s.fix.find("busier") != std::string::npos);
    CHECK(find(c, "palette")->severity == 0.0);
}

TEST_CASE(
    "compare_images: pictures of different sizes are compared at one size, and are the same when they look the same") {
    const ImageComparison c = must_compare(scene_picture(128, 64), scene_picture(512, 256));
    REQUIRE(c.differences.size() == 5);
    for (const ImageDifference& d : c.differences) CHECK(d.severity < 0.3);
    // Another aspect ratio still works.
    CHECK(compare_images(scene_picture(100, 300), scene_picture(640, 360), {}).ok());
}

TEST_CASE("compare_images: uiScale says why it is not measured, and never invents the reference side") {
    const Image a = scene_picture(256, 128);
    {
        const ImageComparison c = must_compare(a, a);
        const ImageDifference& u = *find(c, "uiScale");
        CHECK_FALSE(u.measured);
        CHECK(u.severity == 0.0);
        CHECK(u.details["reason"].get<std::string>().find("widget rects") != std::string::npos);
    }
    ImageCompareOptions o;
    o.hasWidgets = true;
    o.widgets = {{10, 10, 50, 12}, {10, 40, 50, 12}, {10, 70, 50, 16}};
    const ImageComparison c = must_compare(a, a, o);
    const ImageDifference& u = *find(c, "uiScale");
    CHECK_FALSE(u.measured);
    CHECK(u.game == doctest::Approx(12.0 / 128.0).epsilon(0.001));
    CHECK(u.reference == 0.0);
    CHECK(u.details["reason"].get<std::string>().find("reference") != std::string::npos);
}

TEST_CASE("compare_images: bad options and empty pictures are errors that say the fix") {
    const Image a = scene_picture(64, 64);
    ImageCompareOptions small;
    small.size = 8;
    CHECK_FALSE(compare_images(a, a, small).ok());
    ImageCompareOptions colours;
    colours.paletteColours = 1;
    CHECK_FALSE(compare_images(a, a, colours).ok());
    const auto r = compare_images(Image{}, a, {});
    REQUIRE_FALSE(r.ok());
    CHECK_FALSE(r.error().hint.empty());
    CHECK_FALSE(compare_images(a, Image{}, {}).ok());
}

TEST_CASE("compare_images: the same pictures give the same numbers twice") {
    const Image g = scaled(scene_picture(200, 100), 0.7), r = scene_picture(300, 150);
    const ImageComparison a = must_compare(g, r), b = must_compare(g, r);
    REQUIRE(a.differences.size() == b.differences.size());
    for (std::size_t i = 0; i < a.differences.size(); ++i) {
        CHECK(a.differences[i].dimension == b.differences[i].dimension);
        CHECK(a.differences[i].game == b.differences[i].game);
        CHECK(a.differences[i].severity == b.differences[i].severity);
        CHECK(a.differences[i].summary == b.differences[i].summary);
    }
}
