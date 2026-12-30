// The glyph atlas of UiPainter clients (fa/render/glyph_atlas.h): the quads it gives for a layout, colour spans, the
// subpixel positions, growth and eviction, and the pictures it keeps in a painter (on a RecordingDevice, without a GPU).
#include "test_util.h"

#include <algorithm>
#include <cmath>
#include <memory>
#include <string>
#include <vector>

#include "fa/render/glyph_atlas.h"
#include "gpu/device.h"
#include "gpu/recording_device.h"
#include "ui_painter_internal.h"

using namespace fa::render;

namespace {

constexpr std::uint32_t kWhite = 0xFFFFFFFFu, kRed = 0xFF0000FFu, kGreen = 0xFF00FF00u;

// An atlas that keeps the pixels it writes, to read them back without a GPU.
UiGlyphAtlas::Options keeping_pixels() {
    UiGlyphAtlas::Options o;
    o.keepPixels = true;
    return o;
}

UiTextStyle atlas_style(float size) {
    UiTextStyle s;
    s.size = size;
    return s;
}

// The coverage under a quad, row by row, as the painter will sample it at 1:1.
std::vector<std::uint8_t> coverage(const UiGlyphAtlas& atlas, const UiGlyphQuad& q) {
    const int page = atlas.options().pageSize;
    const std::vector<std::uint8_t>& rgba = atlas.pixels(q.page);
    const int x = int(std::lround(q.u0 * float(page))), y = int(std::lround(q.v0 * float(page)));
    std::vector<std::uint8_t> out;
    for (int row = 0; row < int(q.y1 - q.y0); ++row)
        for (int col = 0; col < int(q.x1 - q.x0); ++col)
            out.push_back(rgba[(std::size_t(y + row) * std::size_t(page) + std::size_t(x + col)) * 4 + 3]);
    return out;
}

long ink(const std::vector<std::uint8_t>& pixels) {
    long sum = 0;
    for (const std::uint8_t p : pixels) sum += p;
    return sum;
}

}  // namespace

TEST_CASE("glyph atlas: whole pixel quads, each glyph rasterized once per subpixel position") {
    UiGlyphAtlas atlas(keeping_pixels());
    const UiTextLayout l = layout_text("abba", atlas_style(16.0f));
    std::vector<UiGlyphQuad> quads;
    atlas.add(l, 10.0f, 20.3f, kWhite, quads);
    REQUIRE(quads.size() == 4);
    CHECK(atlas.pages() == 1);
    for (const UiGlyphQuad& q : quads) {
        CHECK(q.x0 == std::floor(q.x0));
        CHECK(q.y0 == std::floor(q.y0));
        CHECK(q.x1 > q.x0);
        CHECK(q.y1 > q.y0);
        CHECK(q.u1 > q.u0);
        CHECK(q.u1 <= 1.0f);
        CHECK(q.v1 <= 1.0f);
        CHECK(q.color == kWhite);
        CHECK(ink(coverage(atlas, q)) > 0);
    }
    CHECK(quads[0].x0 < quads[1].x0);
    CHECK(quads[2].x0 < quads[3].x0);
    CHECK(coverage(atlas, quads[1]).size() > 0);

    // The same text at the same place again: nothing new is rasterized.
    const std::size_t made = atlas.rasterized(), held = atlas.glyphs();
    std::vector<UiGlyphQuad> again;
    atlas.add(l, 10.0f, 20.3f, kWhite, again);
    CHECK(atlas.rasterized() == made);
    CHECK(atlas.glyphs() == held);
    CHECK(again[3].u0 == quads[3].u0);

    // Two whole pixels to the right: the same pictures, two pixels further.
    std::vector<UiGlyphQuad> moved;
    atlas.add(l, 12.0f, 20.3f, kWhite, moved);
    CHECK(atlas.rasterized() == made);
    CHECK(moved[0].x0 == quads[0].x0 + 2.0f);

    // A quarter of a pixel further: another subpixel position, so other pictures; with one position, the same ones.
    std::vector<UiGlyphQuad> shifted;
    atlas.add(l, 10.25f, 20.3f, kWhite, shifted);
    CHECK(atlas.rasterized() > made);
    UiGlyphAtlas::Options one;
    one.subpixelPhases = 1;
    UiGlyphAtlas whole(one);
    std::vector<UiGlyphQuad> a, b;
    whole.add(layout_text("a", atlas_style(16.0f)), 3.0f, 0.0f, kWhite, a);
    whole.add(layout_text("a", atlas_style(16.0f)), 3.25f, 0.0f, kWhite, b);
    CHECK(whole.rasterized() == 1);
    CHECK(a[0].x0 == b[0].x0);

    // Spaces draw nothing, and coordinates that are no numbers draw nothing at all.
    std::vector<UiGlyphQuad> none;
    atlas.add(layout_text("   ", atlas_style(16.0f)), 0.0f, 0.0f, kWhite, none);
    atlas.add(l, std::nanf(""), 0.0f, kWhite, none);
    CHECK(none.empty());
}

TEST_CASE("glyph atlas: synthetic bold is heavier than the face") {
    UiGlyphAtlas atlas(keeping_pixels());
    UiTextStyle bold = atlas_style(20.0f);
    bold.bold = true;
    std::vector<UiGlyphQuad> thin, thick;
    atlas.add(layout_text("l", atlas_style(20.0f)), 0.0f, 0.0f, kWhite, thin);
    atlas.add(layout_text("l", bold), 0.0f, 0.0f, kWhite, thick);
    REQUIRE(thin.size() == 1);
    REQUIRE(thick.size() == 1);
    CHECK(thick[0].x1 - thick[0].x0 > thin[0].x1 - thin[0].x0);
    CHECK(ink(coverage(atlas, thick[0])) > ink(coverage(atlas, thin[0])));
}

TEST_CASE("glyph atlas: colour spans colour the quads and cut a ligature between its letters") {
    UiGlyphAtlas atlas;
    const UiTextLayout l = layout_text("x fi", atlas_style(32.0f));
    REQUIRE(l.glyphs().size() == 3);  // x, space, the fi ligature
    std::vector<UiGlyphQuad> plain;
    atlas.add(l, 0.0f, 0.0f, kWhite, plain);
    REQUIRE(plain.size() == 2);

    const std::vector<UiColorSpan> spans = {{0, 1, kRed}, {3, 4, kGreen}};
    std::vector<UiGlyphQuad> colored;
    atlas.add(l, 0.0f, 0.0f, kWhite, colored, &spans);
    REQUIRE(colored.size() == 3);
    CHECK(colored[0].color == kRed);
    CHECK(colored[1].color == kWhite);  // the "f"
    CHECK(colored[2].color == kGreen);  // the "i"
    // The two slices are the ligature's quad, cut once.
    CHECK(colored[1].x0 == plain[1].x0);
    CHECK(colored[2].x1 == plain[1].x1);
    CHECK(colored[1].x1 == colored[2].x0);
    CHECK(colored[1].u0 == plain[1].u0);
    CHECK(colored[2].u1 == doctest::Approx(plain[1].u1));
    CHECK(colored[1].u1 == doctest::Approx(colored[2].u0));
    CHECK(colored[1].x1 == doctest::Approx(l.x_of(3)).epsilon(0.05));

    // A span over the whole ligature leaves it whole.
    const std::vector<UiColorSpan> both = {{2, 4, kRed}};
    std::vector<UiGlyphQuad> one;
    atlas.add(l, 0.0f, 0.0f, kWhite, one, &both);
    REQUIRE(one.size() == 2);
    CHECK(one[1].color == kRed);
}

TEST_CASE("glyph atlas: lines outside the clip rectangle are skipped") {
    UiGlyphAtlas atlas;
    std::string rows;
    for (int i = 0; i < 1000; ++i) rows += "row\n";
    const UiTextLayout l = layout_text(rows, atlas_style(12.0f));
    REQUIRE(l.lines().size() > 900);
    const fa::Rect clip{0.0f, 0.0f, 200.0f, 140.0f};
    std::vector<UiGlyphQuad> quads;
    atlas.add(l, 0.0f, 0.0f, kWhite, quads, nullptr, &clip);
    CHECK(quads.size() >= 27);
    CHECK(quads.size() < 60);
}

TEST_CASE("glyph atlas: it grows page by page, drops what does not fit and makes room at the next frame") {
    UiGlyphAtlas::Options tiny = keeping_pixels();
    tiny.pageSize = 64;
    tiny.maxPages = 2;
    tiny.subpixelPhases = 1;
    UiGlyphAtlas atlas(tiny);
    atlas.begin_frame();
    std::vector<UiGlyphQuad> first;
    atlas.add(layout_text("A", atlas_style(24.0f)), 0.0f, 0.0f, kWhite, first);
    REQUIRE(first.size() == 1);
    const std::vector<std::uint8_t> pictureOfA = coverage(atlas, first[0]);

    std::vector<UiGlyphQuad> many;
    atlas.add(layout_text("BCDEFGHIJKLMNOPQRSTUVWXYZ", atlas_style(24.0f)), 0.0f, 0.0f, kWhite, many);
    CHECK(atlas.pages() == 2);
    CHECK(atlas.dropped() > 0);
    CHECK(many.size() < 25);
    // Nothing leaves in the middle of a frame: what was given still shows what it showed.
    CHECK(coverage(atlas, first[0]) == pictureOfA);

    // Next frame: every row holds a glyph the last one used, so no row can go by itself: all of them do, and there is
    // room for what a frame needs.
    atlas.begin_frame();
    std::uint64_t dropped = atlas.dropped();
    std::vector<UiGlyphQuad> later;
    atlas.add(layout_text("XYZ", atlas_style(24.0f)), 0.0f, 0.0f, kWhite, later);
    CHECK(later.size() == 3);
    CHECK(atlas.dropped() == dropped);

    // A row nothing of the last frame is in goes, and a row with a glyph in use stays as it was.
    atlas.begin_frame();
    std::vector<UiGlyphQuad> kept;
    atlas.add(layout_text("ABCDEFGHIJKL", atlas_style(24.0f)), 0.0f, 0.0f, kWhite, kept);
    REQUIRE(kept.size() == 12);
    const std::vector<std::uint8_t> picture = coverage(atlas, kept[0]);
    atlas.begin_frame();
    later.clear();
    atlas.add(layout_text("AMNOPQRSTUVW", atlas_style(24.0f)), 0.0f, 0.0f, kWhite, later);
    REQUIRE(atlas.dropped() > dropped);
    atlas.begin_frame();
    dropped = atlas.dropped();
    later.clear();
    atlas.add(layout_text("A", atlas_style(24.0f)), 0.0f, 0.0f, kWhite, later);
    REQUIRE(later.size() == 1);
    CHECK(later[0].u0 == kept[0].u0);
    CHECK(later[0].v0 == kept[0].v0);
    CHECK(coverage(atlas, later[0]) == picture);
    CHECK(atlas.dropped() == dropped);

    // Reused room holds nothing of the old glyphs: a narrow letter where wide ones were.
    std::vector<UiGlyphQuad> narrow;
    atlas.add(layout_text("i", atlas_style(24.0f)), 0.0f, 0.0f, kWhite, narrow);
    REQUIRE(narrow.size() == 1);
    UiGlyphAtlas fresh(keeping_pixels());
    std::vector<UiGlyphQuad> reference;
    fresh.add(layout_text("i", atlas_style(24.0f)), 0.0f, 0.0f, kWhite, reference);
    CHECK(coverage(atlas, narrow[0]) == coverage(fresh, reference[0]));

    // A glyph larger than a page is left out, not written outside it.
    std::vector<UiGlyphQuad> huge;
    atlas.add(layout_text("W", atlas_style(400.0f)), 0.0f, 0.0f, kWhite, huge);
    CHECK(huge.empty());
}

TEST_CASE("glyph atlas: one glyph in use on every row does not keep new ones out for ever") {
    UiGlyphAtlas::Options tiny;
    tiny.pageSize = 64;
    tiny.maxPages = 1;
    tiny.subpixelPhases = 1;
    const std::string letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz";
    const UiTextStyle style = atlas_style(16.0f);
    std::vector<UiGlyphQuad> quads;
    const auto add = [&](UiGlyphAtlas& atlas, const std::string& text) {
        quads.clear();
        atlas.add(layout_text(text, style), 0.0f, 0.0f, kWhite, quads);
    };
    std::size_t fit = 0;  // the letters the page holds, in this order
    UiGlyphAtlas probe(tiny);
    for (; fit < letters.size(); ++fit) {
        add(probe, letters.substr(fit, 1));
        if (probe.dropped() > 0) break;
    }
    REQUIRE(fit < letters.size());

    UiGlyphAtlas atlas(tiny);
    atlas.begin_frame();
    std::string live;  // one letter of each row
    std::vector<float> rows;
    for (std::size_t i = 0; i < fit; ++i) {
        add(atlas, letters.substr(i, 1));
        REQUIRE(quads.size() == 1);
        if (std::find(rows.begin(), rows.end(), quads[0].v0) != rows.end()) continue;
        rows.push_back(quads[0].v0);
        live += letters[i];
    }
    REQUIRE(atlas.dropped() == 0);
    REQUIRE(rows.size() > 1);
    live += letters[fit];  // and one the page has no room for

    atlas.begin_frame();
    add(atlas, live);
    CHECK(quads.size() < live.size());
    atlas.begin_frame();  // no row can go, so every glyph does
    const std::uint64_t dropped = atlas.dropped();
    add(atlas, live);
    CHECK(quads.size() == live.size());
    CHECK(atlas.dropped() == dropped);

    // A frame that needs more than the page holds stays short, without drawing every glyph again every frame.
    for (int frame = 0; frame < 3; ++frame) {
        atlas.begin_frame();
        add(atlas, letters);
    }
    const std::uint64_t drawn = atlas.rasterized();
    for (int frame = 0; frame < 5; ++frame) {
        atlas.begin_frame();
        add(atlas, letters);
    }
    CHECK(atlas.rasterized() == drawn);
}

TEST_CASE("glyph atlas: a glyph larger than a page is no reason to make room") {
    UiGlyphAtlas::Options tiny;
    tiny.pageSize = 32;
    tiny.subpixelPhases = 1;
    UiGlyphAtlas atlas(tiny);
    std::vector<UiGlyphQuad> quads;
    for (int frame = 0; frame < 2; ++frame) {
        atlas.begin_frame();
        atlas.add(layout_text("W", atlas_style(100.0f)), 0.0f, 0.0f, kWhite, quads);
    }
    CHECK(quads.empty());
    CHECK(atlas.dropped() == 0);
    CHECK(atlas.glyphs() == 1);  // remembered, so it is not measured again
    CHECK(atlas.rasterized() == 0);
}

TEST_CASE("glyph atlas: its pictures live in the painter and are made again after a lost device") {
    fa::test::Gfx& g = fa::test::gfx();
    REQUIRE(g.ok);
    fa::gpu::RecordingDevice dev;
    std::string error;
    std::unique_ptr<UiPainter> painter = make_ui_painter_on(dev, &error);
    REQUIRE_MESSAGE(painter != nullptr, error);

    UiGlyphAtlas atlas;
    std::vector<UiGlyphQuad> quads;
    atlas.add(layout_text("hi", atlas_style(14.0f)), 0.0f, 0.0f, kWhite, quads);
    CHECK(atlas.view(0) == 0);  // not in a picture yet
    CHECK(atlas.flush(*painter, &error));
    const std::uint32_t view = atlas.view(0);
    CHECK(view != 0);
    CHECK(atlas.view(1) == 0);
    CHECK(atlas.view(-1) == 0);
    CHECK(atlas.flush(*painter, &error));  // nothing new: nothing to do
    CHECK(atlas.view(0) == view);
    atlas.add(layout_text("ho", atlas_style(14.0f)), 0.0f, 0.0f, kWhite, quads);
    CHECK(atlas.flush(*painter, &error));
    CHECK(atlas.view(0) == view);

    // The device is lost: the pictures are forgotten (they died with it), and so are the glyphs, which the atlas keeps
    // no pixels of: the next frame draws them again and the flush makes the pictures again.
    const std::uint64_t drawn = atlas.rasterized();
    atlas.device_lost();
    CHECK(atlas.view(0) == 0);
    CHECK(atlas.glyphs() == 0);
    CHECK(atlas.pixels(0).empty());
    atlas.add(layout_text("ho", atlas_style(14.0f)), 0.0f, 0.0f, kWhite, quads);
    CHECK(atlas.rasterized() == drawn + 2);
    CHECK(atlas.flush(*painter, &error));
    CHECK(atlas.view(0) != 0);
    CHECK(atlas.view(0) != view);

    atlas.release(*painter);
    CHECK(atlas.view(0) == 0);
    CHECK(dev.errors().empty());
}
