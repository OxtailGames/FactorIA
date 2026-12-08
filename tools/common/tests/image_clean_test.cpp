// clean_edges and remove_background (M81.3): halos of both colours, an image without a fringe, noisy backgrounds,
// contiguous or global keying, the errors, and the two commands. The fringe is measured the way a user sees it: through
// assets.check_art on the written PNG.
#include <doctest.h>

#include <cmath>
#include <cstdint>

#include "asset_test_helpers.h"
#include "fa/tooling/image_clean.h"

using namespace fa;
using namespace fa::testing;

namespace {

constexpr Rgba kClearPx{0, 0, 0, 0};

// A 24x24 picture with a 14x14 shape of `fill` and a 1 px ring of `halo` (any alpha) around it.
Image haloed(Rgba fill, Rgba halo, Rgba clear = kClearPx) {
    Image img = make_image(24, 24, clear);
    fill_rect(img, 5, 5, 14, 14, fill);
    fill_rect(img, 4, 4, 16, 1, halo);
    fill_rect(img, 4, 19, 16, 1, halo);
    fill_rect(img, 4, 4, 1, 16, halo);
    fill_rect(img, 19, 4, 1, 16, halo);
    return img;
}

// The fringe value check_art measures for `img` (0 when the rule is not reported).
double fringe_value(AssetsProject& p, const Image& img, const char* rule = "fringe.partial") {
    write_png(p.file("assets/probe.png"), img);
    const Json r = p.ok("assets.check_art", Json{{"paths", Json::array({"assets/probe.png"})},
                                                 {"backgrounds", Json::array({"#808080"})},
                                                 {"onScreenPx", 24}});
    for (const Json& rule_ : r["assets"][0]["rules"])
        if (rule_["rule"] == rule) return rule_["verdict"] == "ok" ? 0.0 : rule_["value"].get<double>();
    return 0;
}

// Deterministic noise in -8..8 from the pixel position.
int noise(int x, int y) {
    std::uint32_t h = std::uint32_t(x) * 73856093u ^ std::uint32_t(y) * 19349663u;
    h ^= h >> 13;
    h *= 0x5bd1e995u;
    h ^= h >> 15;
    return int(h % 17u) - 8;
}

std::uint8_t clamp8(int v) { return std::uint8_t(v < 0 ? 0 : v > 255 ? 255 : v); }

}  // namespace

TEST_CASE("clean_edges: a dark half-transparent halo is removed and the fringe measure drops") {
    AssetsProject p;
    const Image img = haloed({250, 240, 150, 255}, {0, 0, 0, 128});
    CHECK(fringe_value(p, img) > 0.1);
    auto r = clean_edges_detailed(img);
    REQUIRE(r.ok());
    CHECK(r->partialPixels > 0);
    CHECK(r->changedPixels > 0);
    CHECK(fringe_value(p, r->image) < 0.1);
    // the shape itself is untouched
    CHECK(get(r->image, 10, 10) == Rgba{250, 240, 150, 255});
}

TEST_CASE("clean_edges: a wide soft edge that check_art reports is clean after the fix check_art proposes") {
    AssetsProject p;
    // a nearly solid mid-tone ring (alpha 230: a neighbour for check_art, not "solid" at 250) and a soft one (alpha 100) outside it
    Image img = haloed({250, 240, 150, 255}, {120, 115, 70, 230});
    fill_rect(img, 3, 3, 18, 1, {0, 0, 0, 100});
    fill_rect(img, 3, 20, 18, 1, {0, 0, 0, 100});
    fill_rect(img, 3, 3, 1, 18, {0, 0, 0, 100});
    fill_rect(img, 20, 3, 1, 18, {0, 0, 0, 100});
    write_png(p.file("assets/soft.png"), img);
    CHECK(fringe_value(p, img) > 0.1);
    p.ok("image.clean_edges", Json{{"png", "assets/soft.png"}, {"trimRim", false}, {"out", "assets/soft.clean.png"}});
    CHECK(fringe_value(p, read_png(p.file("assets/soft.clean.png"))) < 0.1);
}

TEST_CASE("clean_edges: a contaminated dark halo (the shape colour mixed with black) takes the shape's colour back") {
    AssetsProject p;
    // a = 128 of the shape mixed with black: colour is half the shape's
    const Image img = haloed({200, 160, 100, 255}, {100, 80, 50, 128});
    CHECK(fringe_value(p, img) > 0.1);
    auto r = clean_edges_detailed(img);
    REQUIRE(r.ok());
    REQUIRE(r->matte.has_value());
    CHECK(r->matte->r < 12);
    CHECK(r->matte->g < 12);
    CHECK(r->matte->b < 12);
    const Rgba edge = get(r->image, 4, 10);
    CHECK(edge.a == 128);  // the alpha is kept
    CHECK(std::abs(int(edge.r) - 200) <= 12);
    CHECK(std::abs(int(edge.g) - 160) <= 12);
    CHECK(fringe_value(p, r->image) < 0.1);
}

TEST_CASE("clean_edges: a light halo (cut from white) is removed") {
    AssetsProject p;
    const Image img = haloed({30, 60, 140, 255}, {255, 255, 255, 128});
    CHECK(fringe_value(p, img) > 0.1);
    auto r = clean_edges_detailed(img);
    REQUIRE(r.ok());
    CHECK(fringe_value(p, r->image) < 0.1);
    CHECK(get(r->image, 10, 10) == Rgba{30, 60, 140, 255});
}

TEST_CASE("clean_edges: a given matte is used and reported") {
    const Image img = haloed({30, 60, 140, 255}, {143, 158, 197, 128});  // half of the shape and half of white
    CleanEdgesOptions o;
    o.matte = Rgba8{255, 255, 255, 255};
    auto r = clean_edges_detailed(img, o);
    REQUIRE(r.ok());
    REQUIRE(r->matte.has_value());
    CHECK(r->matte->r == 255);
    const Rgba edge = get(r->image, 4, 10);
    CHECK(edge.a == 128);
    CHECK(std::abs(int(edge.r) - 30) <= 6);
    CHECK(std::abs(int(edge.b) - 140) <= 6);
}

TEST_CASE("clean_edges: a picture without a fringe comes back unchanged") {
    Image img = make_image(24, 24, {200, 80, 60, 0});  // transparent pixels of the shape's own colour: nothing bleeds
    fill_rect(img, 5, 5, 14, 14, {200, 80, 60, 255});
    // a clean anti-aliased edge: partial alpha of the shape's own colour
    fill_rect(img, 4, 5, 1, 14, {200, 80, 60, 100});
    fill_rect(img, 19, 5, 1, 14, {200, 80, 60, 100});
    auto r = clean_edges_detailed(img);
    REQUIRE(r.ok());
    CHECK(r->changedPixels == 0);
    CHECK(r->bledPixels == 0);
    CHECK_FALSE(r->matte.has_value());
    CHECK(r->image.rgba == img.rgba);  // every byte, transparent pixels included
}

TEST_CASE("clean_edges: the opaque rim of the matte colour is trimmed, and trimRim:false keeps it") {
    Image img = make_image(24, 24, kClearPx);
    fill_rect(img, 5, 5, 14, 14, {230, 200, 90, 255});
    // an opaque black rim and one half-transparent black ring outside it so the matte is known
    fill_rect(img, 5, 5, 14, 1, {0, 0, 0, 255});
    fill_rect(img, 5, 18, 14, 1, {0, 0, 0, 255});
    fill_rect(img, 5, 5, 1, 14, {0, 0, 0, 255});
    fill_rect(img, 18, 5, 1, 14, {0, 0, 0, 255});
    CleanEdgesOptions o;
    o.matte = Rgba8{0, 0, 0, 255};
    auto trimmed = clean_edges_detailed(img, o);
    REQUIRE(trimmed.ok());
    CHECK(trimmed->trimmedPixels > 0);
    CHECK(get(trimmed->image, 5, 10).a < 255);
    o.trimRim = false;
    auto kept = clean_edges_detailed(img, o);
    REQUIRE(kept.ok());
    CHECK(kept->trimmedPixels == 0);
    CHECK(get(kept->image, 5, 10) == Rgba{0, 0, 0, 255});
}

TEST_CASE("clean_edges: errors name the option") {
    const Image img = haloed({250, 240, 150, 255}, {0, 0, 0, 128});
    CleanEdgesOptions o;
    o.strength = 2;
    auto a = clean_edges_detailed(img, o);
    REQUIRE_FALSE(a.ok());
    CHECK(a.error().message.find("strength") != std::string::npos);
    o = {};
    o.radius = 0;
    auto b = clean_edges_detailed(img, o);
    REQUIRE_FALSE(b.ok());
    CHECK(b.error().message.find("radius") != std::string::npos);
    auto c = clean_edges_detailed(Image{});
    CHECK_FALSE(c.ok());
}

TEST_CASE("remove_background: a noisy flat background keys out cleanly and the colour and coverage are reported") {
    Image img = make_image(40, 40, {255, 255, 255, 255});
    for (int y = 0; y < 40; ++y)
        for (int x = 0; x < 40; ++x) {
            std::uint8_t* px = &img.rgba[(std::size_t(y) * 40 + x) * 4];
            const bool inside = x >= 10 && x < 30 && y >= 10 && y < 30;
            const int base[3] = {inside ? 40 : 240, inside ? 90 : 240, inside ? 200 : 240};
            for (int c = 0; c < 3; ++c) px[c] = clamp8(base[c] + noise(x + c * 7, y));
        }
    auto r = remove_background(img);
    REQUIRE(r.ok());
    CHECK(std::abs(int(r->colour.r) - 240) <= 8);
    CHECK(r->borderShare > 0.9f);
    CHECK(r->coverage == doctest::Approx(1200.0 / 1600.0).epsilon(0.03));
    int opaqueInside = 0, clearOutside = 0;
    for (int y = 0; y < 40; ++y)
        for (int x = 0; x < 40; ++x) {
            const bool inside = x >= 11 && x < 29 && y >= 11 && y < 29;
            const bool outside = x < 8 || x >= 32 || y < 8 || y >= 32;
            if (inside && get(r->image, x, y).a == 255) ++opaqueInside;
            if (outside && get(r->image, x, y).a == 0) ++clearOutside;
        }
    CHECK(opaqueInside == 18 * 18);
    CHECK(clearOutside == 1600 - 24 * 24);
}

TEST_CASE("remove_background: contiguous keeps an enclosed hole, global removes it") {
    Image img = make_image(30, 30, {255, 255, 255, 255});
    fill_rect(img, 5, 5, 20, 20, {200, 40, 40, 255});
    fill_rect(img, 12, 12, 6, 6, {255, 255, 255, 255});  // an eye of the background colour
    BackgroundKeyOptions o;
    o.colour = Rgba8{255, 255, 255, 255};
    auto keep = remove_background(img, o);
    REQUIRE(keep.ok());
    CHECK(get(keep->image, 14, 14).a == 255);
    CHECK(get(keep->image, 1, 1).a == 0);
    o.contiguous = false;
    auto all = remove_background(img, o);
    REQUIRE(all.ok());
    CHECK(get(all->image, 14, 14).a == 0);
    CHECK(all->coverage > keep->coverage);
}

TEST_CASE("remove_background: the rim between shape and background gets a partial alpha and the shape's colour") {
    Image img = make_image(30, 30, {255, 255, 255, 255});
    fill_rect(img, 5, 5, 20, 20, {200, 40, 40, 255});
    fill_rect(img, 4, 4, 22, 1, {228, 148, 148, 255});  // a 50% mix of shape and white
    fill_rect(img, 4, 25, 22, 1, {228, 148, 148, 255});
    fill_rect(img, 4, 4, 1, 22, {228, 148, 148, 255});
    fill_rect(img, 25, 4, 1, 22, {228, 148, 148, 255});
    BackgroundKeyOptions o;
    o.colour = Rgba8{255, 255, 255, 255};
    auto r = remove_background(img, o);
    REQUIRE(r.ok());
    const Rgba rim = get(r->image, 4, 12);
    CHECK(rim.a > 0);
    CHECK(rim.a < 255);
    CHECK(std::abs(int(rim.r) - 200) <= 16);
    CHECK(std::abs(int(rim.g) - 40) <= 16);
}

TEST_CASE(
    "remove_background: with tolerance 0 and softness 0, a shape whose colour is near the background gets no noisy "
    "alpha") {
    // a grey shape 13 levels from the grey background, with a rim of the colour between them: the shape colour is too close to
    // the background to say how much of the rim is background, so the rim is left alone and every alpha is 0 or 255
    Image img = make_image(30, 30, {200, 200, 200, 255});
    fill_rect(img, 6, 6, 18, 18, {213, 213, 213, 255});
    fill_rect(img, 5, 5, 20, 1, {206, 206, 206, 255});
    fill_rect(img, 5, 24, 20, 1, {206, 206, 206, 255});
    fill_rect(img, 5, 5, 1, 20, {206, 206, 206, 255});
    fill_rect(img, 24, 5, 1, 20, {206, 206, 206, 255});
    BackgroundKeyOptions o;
    o.colour = Rgba8{200, 200, 200, 255};
    o.tolerance = 0;
    o.softness = 0;
    auto r = remove_background(img, o);
    REQUIRE(r.ok());
    int partial = 0;
    for (int y = 0; y < 30; ++y)
        for (int x = 0; x < 30; ++x) {
            const int a = get(r->image, x, y).a;
            if (a != 0 && a != 255) ++partial;
        }
    CHECK(partial == 0);
    CHECK(get(r->image, 1, 1).a == 0);
    CHECK(get(r->image, 15, 15).a == 255);
}

TEST_CASE("remove_background: errors teach") {
    Image gradient = make_image(32, 32, {0, 0, 0, 255});
    for (int y = 0; y < 32; ++y)
        for (int x = 0; x < 32; ++x) {
            std::uint8_t* px = &gradient.rgba[(std::size_t(y) * 32 + x) * 4];
            px[0] = std::uint8_t(x * 8);
            px[1] = std::uint8_t(y * 8);
            px[2] = std::uint8_t((x + y) * 4);
        }
    auto g = remove_background(gradient);
    REQUIRE_FALSE(g.ok());
    CHECK(g.error().message.find("colour") != std::string::npos);
}

TEST_CASE("image.clean_edges and image.remove_background: commands") {
    AssetsProject p;
    write_png(p.file("assets/halo.png"), haloed({250, 240, 150, 255}, {0, 0, 0, 128}));
    // dry run writes no file
    Json r = p.ok("image.clean_edges", Json{{"png", "assets/halo.png"}, {"dryRun", true}});
    CHECK(r["written"] == false);
    CHECK(r["changedPixels"].get<int>() > 0);
    CHECK_FALSE(p.exists("assets/halo.clean.png"));
    // default out is next to the picture
    r = p.ok("image.clean_edges", Json{{"png", "assets/halo.png"}});
    CHECK(r["written"] == true);
    CHECK(r["out"] == "assets/halo.clean.png");
    REQUIRE(p.exists("assets/halo.clean.png"));
    {
        const Image back = read_png(p.file("assets/halo.clean.png"));
        CHECK(fringe_value(p, back) < 0.1);
    }
    // an existing out needs overwrite
    CommandResult c = p.call("image.clean_edges", Json{{"png", "assets/halo.png"}});
    CHECK_FALSE(c.ok);
    p.ok("image.clean_edges", Json{{"png", "assets/halo.png"}, {"overwrite", true}});
    // in place
    p.ok("image.clean_edges", Json{{"png", "assets/halo.png"}, {"out", "assets/halo.png"}});
    // errors
    CHECK_FALSE(p.call("image.clean_edges", Json{{"png", "assets/halo.png"}, {"bogus", 1}}).ok);
    CHECK_FALSE(p.call("image.clean_edges", Json{{"png", "assets/halo.png"}, {"source", "x"}}).ok);
    c = p.call("image.clean_edges", Json{{"png", "assets/halo.png"}, {"strength", 2}});
    REQUIRE_FALSE(c.ok);
    CHECK(c.error.dump().find("/strength") != std::string::npos);
    // remove_background
    Image flat = make_image(20, 20, {255, 255, 255, 255});
    fill_rect(flat, 6, 6, 8, 8, {10, 120, 30, 255});
    write_png(p.file("assets/flat.png"), flat);
    r = p.ok("image.remove_background", Json{{"png", "assets/flat.png"}});
    CHECK(r["written"] == true);
    CHECK(r["colour"] == "#ffffff");
    CHECK(r["coverage"].get<double>() > 0.8);
    REQUIRE(p.exists("assets/flat.clean.png"));
    CHECK(get(read_png(p.file("assets/flat.clean.png")), 0, 0).a == 0);
    r = p.ok("image.remove_background", Json{{"png", "assets/flat.png"}, {"dryRun", true}, {"contiguous", false}});
    CHECK(r["written"] == false);
}

TEST_CASE("remove_background: a transparent border is an error that says so") {
    Image img = make_image(20, 20, kClearPx);
    fill_rect(img, 5, 5, 8, 8, {10, 120, 30, 255});
    auto r = remove_background(img);
    REQUIRE_FALSE(r.ok());
    CHECK(r.error().message.find("transparent") != std::string::npos);
}

TEST_CASE("remove_background: a noisy black background keys out as cleanly as a light one") {
    Image img = make_image(40, 40, {0, 0, 0, 255});
    for (int y = 0; y < 40; ++y)
        for (int x = 0; x < 40; ++x) {
            std::uint8_t* px = &img.rgba[(std::size_t(y) * 40 + x) * 4];
            const bool inside = x >= 10 && x < 30 && y >= 10 && y < 30;
            for (int c = 0; c < 3; ++c) {
                const int base = inside ? 180 - c * 40 : 0;
                px[c] = clamp8(base + (inside ? noise(x + c * 7, y) : std::abs(noise(x + c * 7, y))));
            }
        }
    auto r = remove_background(img);
    REQUIRE(r.ok());
    CHECK(r->colour.r < 12);
    CHECK(r->borderShare > 0.9f);
    int opaqueInside = 0, clearOutside = 0;
    for (int y = 0; y < 40; ++y)
        for (int x = 0; x < 40; ++x) {
            if (x >= 11 && x < 29 && y >= 11 && y < 29 && get(r->image, x, y).a == 255) ++opaqueInside;
            if ((x < 8 || x >= 32 || y < 8 || y >= 32) && get(r->image, x, y).a == 0) ++clearOutside;
        }
    CHECK(opaqueInside == 18 * 18);
    CHECK(clearOutside == 1600 - 24 * 24);
}
