// Character effects of rich text ([wave], [shake], [pulse], [rainbow], [fade]): how the renderer turns the parsed tags (the parser
// has its own tests in engine/scene/tests/test_rich_text.cpp) into vertices. The text is gathered the way a frame does it and the
// quads of the glyph item are read back, so the checks are on exact positions and colours, never on pixels.
#include "test_util.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <string>
#include <vector>

#include "fa/render/text_reveal.h"
#include "fa/scene/components.h"
#include "fa/scene/rich_text.h"
#include "render_internal.h"
#include "renderer_test_access.h"
#include "scene2d.h"

using namespace fa;
using namespace fa::test;
using namespace fa::render;

namespace {

constexpr float kSize = 20.0f;  // the font size of every text here: 1 em = 20 world units at 1 pixel per unit
constexpr double kTwoPi = 6.283185307179586;

struct Rig {
    Assets assets;
    Fonts fonts;
    GradientRamps ramps;
    ShadowCache shadowCache;
    bool warnedLights = false, warnedMesh = false, warnedStops = false;
    explicit Rig(Gfx& g) : assets(*renderer_gpu(g.renderer)), fonts(*renderer_gpu(g.renderer), assets) {}
};

CameraInfo ortho_camera() {
    CameraInfo ci;
    ci.viewport = Rect{0, 0, 1, 1};
    ci.halfW = 160;
    ci.halfH = 90;
    ci.pixelsPerUnit = 1.0f;
    ci.view = Mat4::identity();
    ci.proj = Mat4::ortho(-160.0f, 160.0f, -90.0f, 90.0f, -1000.0f, 1000.0f, true);
    ci.viewProj = ci.proj * ci.view;
    ci.invViewProj = ci.viewProj.inverse();
    ci.queryViewProj = ci.viewProj;
    ci.queryInvViewProj = ci.invViewProj;
    ci.visible = Rect{-160, -90, 320, 180};
    return ci;
}

// What one gather of the world's 2D draws at engine time `time` made.
struct Gathered {
    Frame frame;
    RenderStats stats;
    const std::vector<Vertex2D>& raw() const { return frame.world.raw; }
    std::size_t quads() const { return frame.world.raw.size() / 4; }
    // The vertices are stored top-left, bottom-left, bottom-right, top-right (QuadList::quad).
    const Vertex2D& tl(std::size_t q) const { return frame.world.raw[q * 4]; }
    const Vertex2D& br(std::size_t q) const { return frame.world.raw[q * 4 + 2]; }
    float width(std::size_t q) const { return br(q).x - tl(q).x; }
    float cx(std::size_t q) const { return (br(q).x + tl(q).x) * 0.5f; }
    float cy(std::size_t q) const { return (br(q).y + tl(q).y) * 0.5f; }
    int channel(std::size_t q, int shift) const { return int((tl(q).color >> shift) & 0xFFu); }
    int r(std::size_t q) const { return channel(q, 0); }
    int g(std::size_t q) const { return channel(q, 8); }
    int b(std::size_t q) const { return channel(q, 16); }
    int a(std::size_t q) const { return channel(q, 24); }
};

void gather(Gathered& out, World& w, Rig& rig, float time) {
    Frame& f = out.frame;
    f.world.clear();  // a Gathered can be gathered again
    out.stats = RenderStats{};
    f.cam = ortho_camera();
    f.targetW = 320;
    f.targetH = 180;
    f.time = time;
    f.stats = &out.stats;
    f.assets = &rig.assets;
    f.fonts = &rig.fonts;
    f.warnedLights2d = &rig.warnedLights;
    f.warnedSpriteMesh = &rig.warnedMesh;
    f.warnedGradientStops = &rig.warnedStops;
    f.shadowCache = &rig.shadowCache;
    f.ramps = &rig.ramps;
    f.mask = CameraMask::of(w, f.cam.entity);
    rig.ramps.begin_frame();
    Scene2D scene;
    scene.set_single_destination(true);
    scene.gather(w, f);
}

// A world with one Text at (-100, 20), left aligned, markup on unless `markup` is false.
struct Scene : World {
    explicit Scene(const std::string& text, bool markup = true) {
        Entity e = make(*this, "t", {-100, 20, 0});
        Text& t = add<Text>(e);
        t.text = text;
        t.fontSize = kSize;
        t.markup = markup;
        t.pivot = {0, 1};
    }
};

// Runs a text twice (once for the layout's atlas glyphs to settle) and keeps the second gather.
void settled(Gathered& out, World& w, Rig& rig, float time) {
    Gathered warm;
    gather(warm, w, rig, time);
    gather(out, w, rig, time);
}

bool same_vertices(const Gathered& a, const Gathered& b) {
    return a.raw().size() == b.raw().size() &&
           (a.raw().empty() || std::memcmp(a.raw().data(), b.raw().data(), a.raw().size() * sizeof(Vertex2D)) == 0);
}

}  // namespace

TEST_CASE(
    "text effects: a text without effect tags gives the same vertices at any time, and tags that are not there change "
    "nothing") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Rig rig(g);
    Scene plain("Hello world", false), marked("Hello world", true);
    Gathered a0, a1, b0;
    settled(a0, plain, rig, 0.0f);
    settled(a1, plain, rig, 1.37f);
    settled(b0, marked, rig, 0.4f);
    REQUIRE(a0.quads() == 10);  // the letters; the space draws nothing
    CHECK(same_vertices(a0, a1));
    CHECK(same_vertices(a0, b0));  // markup on, no tags: the same vertices bit for bit
    CHECK(a0.stats.textGlyphs == b0.stats.textGlyphs);
}

TEST_CASE(
    "text effects: [wave] moves the glyphs of its tag in y with their place in the span, and the rest stay still") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Rig rig(g);
    Scene plain("HHHHH", false);
    Scene wave("H[wave:0.15,0.2,1]HHH[/wave]H");  // glyphs 1..3 are the span's 0..2
    Gathered base, t0, t1;
    settled(base, plain, rig, 0.0f);
    settled(t0, wave, rig, 0.0f);
    settled(t1, wave, rig, 0.25f);
    REQUIRE(base.quads() == 5);
    REQUIRE(t0.quads() == 5);
    for (std::size_t q = 0; q < 5; ++q) {
        CHECK(t0.cx(q) == base.cx(q));  // a wave moves glyphs up and down only
        CHECK(t0.width(q) == base.width(q));
    }
    const float amp = 0.15f * kSize;
    CHECK(t0.cy(0) == base.cy(0));  // outside the tag
    CHECK(t0.cy(4) == base.cy(4));
    CHECK(t1.cy(0) == base.cy(0));
    CHECK(t0.cy(1) - base.cy(1) == doctest::Approx(0.0f).epsilon(0.001).scale(1.0));  // sin(0)
    for (int i = 0; i < 3; ++i) {
        const double ph0 = 0.2 * i, ph1 = 0.2 * i - 0.25;  // frequency 0.2 per character, speed 1 cycle a second
        CHECK(t0.cy(std::size_t(i + 1)) - base.cy(std::size_t(i + 1)) ==
              doctest::Approx(amp * std::sin(kTwoPi * ph0)).epsilon(0.001).scale(1.0));
        CHECK(t1.cy(std::size_t(i + 1)) - base.cy(std::size_t(i + 1)) ==
              doctest::Approx(amp * std::sin(kTwoPi * ph1)).epsilon(0.001).scale(1.0));
    }
    CHECK(t0.cy(2) != t1.cy(2));  // it moves with the clock
    CHECK(t0.stats.textGlyphs == 5);
}

TEST_CASE("text effects: [shake] jitters each glyph within its amplitude, one jump per step, the same every time it is "
          "drawn") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Rig rig(g);
    Scene plain("HHHHHH", false);
    Scene shake("[shake:0.1,10]HHHHHH[/shake]");  // up to 2 units, a new jump every 0.1 s
    Gathered base, a, again, sameStep, nextStep;
    settled(base, plain, rig, 0.0f);
    settled(a, shake, rig, 0.03f);
    settled(again, shake, rig, 0.03f);
    settled(sameStep, shake, rig, 0.09f);
    settled(nextStep, shake, rig, 0.11f);
    REQUIRE(a.quads() == 6);
    CHECK(same_vertices(a, again));     // the same text at the same time: the same vertices, bit for bit
    CHECK(same_vertices(a, sameStep));  // inside one step nothing moves
    CHECK_FALSE(same_vertices(a, nextStep));
    bool differ = false;
    for (std::size_t q = 0; q < 6; ++q) {
        for (const Gathered* s : {&a, &nextStep}) {
            CHECK(std::fabs(s->cx(q) - base.cx(q)) <= 2.0f * 1.0001f);
            CHECK(std::fabs(s->cy(q) - base.cy(q)) <= 2.0f * 1.0001f);
            CHECK(s->width(q) == doctest::Approx(base.width(q)).epsilon(0.0001));
        }
        differ = differ || a.cx(q) - base.cx(q) != a.cx(0) - base.cx(0) || a.cy(q) - base.cy(q) != a.cy(0) - base.cy(0);
    }
    CHECK(differ);  // each glyph jumps on its own
}

TEST_CASE("text effects: [pulse] scales each glyph about its own centre between its size and the peak") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Rig rig(g);
    Scene plain("HHH", false);
    Scene pulse("[pulse:2,1]HHH[/pulse]");
    Gathered base, rest, peak, mid;
    settled(base, plain, rig, 0.0f);
    settled(rest, pulse, rig, 0.0f);
    settled(peak, pulse, rig, 0.5f);
    settled(mid, pulse, rig, 0.25f);
    REQUIRE(base.quads() == 3);
    CHECK(same_vertices(base, rest));  // at rest: its own size
    for (std::size_t q = 0; q < 3; ++q) {
        CHECK(peak.width(q) == doctest::Approx(base.width(q) * 2.0f).epsilon(0.0001));
        CHECK(peak.cx(q) == doctest::Approx(base.cx(q)).epsilon(0.0001).scale(1.0));
        CHECK(peak.cy(q) == doctest::Approx(base.cy(q)).epsilon(0.0001).scale(1.0));
        CHECK(mid.width(q) == doctest::Approx(base.width(q) * 1.5f).epsilon(0.0001));  // half way up
    }
}

TEST_CASE("text effects: [rainbow] turns the hue along the span and with the clock, and [fade] breathes the alpha") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Rig rig(g);
    Scene rainbow("[rainbow:0.5,0.1]HHH[/rainbow]");
    Gathered r0, r1;
    settled(r0, rainbow, rig, 0.0f);
    settled(r1, rainbow, rig, 1.0f);
    REQUIRE(r0.quads() == 3);
    // hue 0 is red: the glyph's own white times (1, 0, 0); the next glyph is a tenth of the way to yellow
    CHECK(r0.r(0) == 255);
    CHECK(r0.g(0) == 0);
    CHECK(r0.b(0) == 0);
    CHECK(r0.a(0) == 255);
    CHECK(r0.g(1) == doctest::Approx(std::round(0.6 * 255.0)).epsilon(0.02).scale(1.0));  // hue 0.1: green 0.6
    CHECK(r0.g(2) > r0.g(1));
    CHECK(r1.g(0) ==
          doctest::Approx(std::round(255.0)).epsilon(0.02).scale(1.0));  // hue 0.5 a second later: cyan, red gone
    CHECK(r1.r(0) == 0);
    CHECK(r1.b(0) == 255);
    // a run colour is multiplied: the hue only lets its own light through
    Scene tinted("[c:good][rainbow:0,0.5]HH[/rainbow][/c]");
    rig.fonts.set_rich_style([] {
        RichTextStyle s;
        s.colors["good"] = Color{0.0f, 1.0f, 0.0f, 1.0f};
        return s;
    }());
    Gathered t;
    settled(t, tinted, rig, 0.0f);
    REQUIRE(t.quads() == 2);
    CHECK(t.r(0) == 0);
    CHECK(t.g(0) == 0);  // hue 0 = red, and the green run has no red to give
    CHECK(t.g(1) > 0);   // hue 0.5 of a cycle in: cyan, which keeps the green
    rig.fonts.set_rich_style({});

    Scene fade("[fade:0.2,1]HH[/fade]");
    Gathered f0, f5, f25;
    settled(f0, fade, rig, 0.0f);
    settled(f5, fade, rig, 0.5f);
    settled(f25, fade, rig, 0.25f);
    CHECK(f0.a(0) == 255);
    CHECK(f5.a(0) == doctest::Approx(std::round(0.2 * 255.0)).epsilon(0.02).scale(1.0));  // the lowest alpha
    CHECK(f25.a(0) < 255);
    CHECK(f25.a(0) > f5.a(0));
    CHECK(f5.r(0) == 255);  // only the alpha changes
    Scene dim("[fade:0.2,1]HH[/fade]");
    dim.get<Text>(dim.find("t"))->color.a = 0.5f;  // the Text's own opacity is kept
    Gathered d;
    settled(d, dim, rig, 0.5f);
    CHECK(d.a(0) == doctest::Approx(std::round(0.1 * 255.0)).epsilon(0.05).scale(1.0));
}

TEST_CASE("text effects: a combining mark and its base move together, as one character") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Rig rig(g);
    // "b" + U+0301 has no precomposed letter, so the mark is a glyph of its own, shaped after its base
    const std::string text = "[wave:0.15,0.2,1]b\xCC\x81"
                             "H[/wave]";
    Scene plain("b\xCC\x81"
                "H",
                false);
    Scene wave(text);
    Gathered base, t;
    settled(base, plain, rig, 0.0f);
    settled(t, wave, rig, 0.25f);
    REQUIRE(base.quads() == 3);
    REQUIRE(t.quads() == 3);
    const TextLayout lay = rig.fonts.layout(*wave.get<Text>(wave.find("t")), kSize, 1.0f);
    REQUIRE(lay.quads.size() == 3);
    CHECK(lay.quads[0].fxChar == lay.quads[1].fxChar);  // the base and the mark start at the base
    CHECK(lay.quads[2].fxChar != lay.quads[0].fxChar);
    const float dBase = t.cy(0) - base.cy(0), dMark = t.cy(1) - base.cy(1), dNext = t.cy(2) - base.cy(2);
    CHECK(dBase == doctest::Approx(-0.15f * kSize).epsilon(0.001));  // sin(-pi / 2) at the base
    CHECK(dMark == doctest::Approx(dBase).epsilon(0.001));           // the same offset: never a phase of its own
    CHECK(dNext != dBase);
}

TEST_CASE("text effects: every effect at once is still one glyph item, and the layout (the box) does not change") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Rig rig(g);
    Scene plain("Some moving text", false);
    Scene all("[wave][shake][pulse][rainbow][fade]Some moving[/fade][/rainbow][/pulse][/shake][/wave] text");
    Gathered base, a;
    settled(base, plain, rig, 0.3f);
    settled(a, all, rig, 0.3f);
    CHECK(a.frame.world.items.size() == 1);
    CHECK(a.frame.world.items[0].quadCount == a.quads());
    CHECK(a.stats.textGlyphs == base.stats.textGlyphs);
    CHECK(a.quads() == base.quads());
    const TextLayout p = rig.fonts.layout(*plain.get<Text>(plain.find("t")), kSize, 1.0f);
    const TextLayout l = rig.fonts.layout(*all.get<Text>(all.find("t")), kSize, 1.0f);
    CHECK(l.size.x == p.size.x);
    CHECK(l.size.y == p.size.y);
    for (std::size_t q = 0; q < p.quads.size(); ++q) {  // the same places before the effects
        CHECK(l.quads[q].x0 == p.quads[q].x0);
        CHECK(l.quads[q].y0 == p.quads[q].y0);
    }
}

TEST_CASE("text effects: reduce motion freezes wave, shake and pulse and slows rainbow and fade") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Rig rig(g);
    Scene plain("HHHH", false);
    Scene moving("[wave][shake][pulse]HHHH[/pulse][/shake][/wave]");
    Scene rainbow("[rainbow:0.5,0]HH[/rainbow]");
    Scene fade("[fade:0,1]HH[/fade]");
    Gathered base;
    settled(base, plain, rig, 0.0f);
    Gathered full, still;
    settled(full, moving, rig, 0.3f);
    CHECK_FALSE(same_vertices(full, base));
    moving.feel().systemReduceMotion = true;
    for (const float time : {0.0f, 0.3f, 0.77f, 12.5f}) {
        settled(still, moving, rig, time);
        CHECK(still.frame.reduceMotion);
        CHECK(same_vertices(still, base));
    }
    // the colour effects keep going at a quarter of their speed: hue 0.5 * 0.25 * 1 s = 0.125
    Gathered fast, slow;
    settled(fast, rainbow, rig, 1.0f);
    rainbow.feel().systemReduceMotion = true;
    settled(slow, rainbow, rig, 1.0f);
    CHECK(fast.r(0) == 0);    // hue 0.5: cyan
    CHECK(slow.r(0) == 255);  // hue 0.125: orange, red kept
    CHECK(slow.g(0) == doctest::Approx(std::round(0.75 * 255.0)).epsilon(0.02).scale(1.0));
    Gathered fadeFast, fadeSlow;
    settled(fadeFast, fade, rig, 0.5f);
    fade.feel().systemReduceMotion = true;
    settled(fadeSlow, fade, rig, 0.5f);
    CHECK(fadeFast.a(0) == 0);   // half a cycle: the lowest alpha
    CHECK(fadeSlow.a(0) > 200);  // an eighth of a cycle: still nearly full
    // the player's own choice wins over the system's
    fade.feel().reduceMotionSetting = false;
    settled(fadeFast, fade, rig, 0.5f);
    CHECK_FALSE(fadeFast.frame.reduceMotion);
    CHECK(fadeFast.a(0) == 0);
}

TEST_CASE("text effects: a picture in the tag moves and fades with it, and keeps its colours") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Image img;
    img.width = img.height = 8;
    img.rgba.resize(std::size_t(8 * 8 * 4));
    for (int y = 0; y < 8; ++y)
        for (int x = 0; x < 8; ++x) img.set_pixel(x, y, Color{1, 0, 0, 1});
    REQUIRE(save_png(img, "assets/fx_icon.png").ok());
    Rig rig(g);
    RichTextStyle style;
    style.icons["dot"] = {"assets/fx_icon.png", 0, 0, 8, 8};
    rig.fonts.set_rich_style(style);
    Scene plain("[icon:dot]", true);
    Scene wave("[wave:0.2,0,1][fade:0.5,1][rainbow][icon:dot][/rainbow][/fade][/wave]");
    Gathered base, t;
    settled(base, plain, rig, 0.0f);
    settled(t, wave, rig, 0.25f);  // wave: sin(-pi/2) = -1 -> down by 0.2 em; fade: half a quarter cycle
    REQUIRE(base.quads() == 1);
    REQUIRE(t.quads() == 1);
    CHECK(t.cy(0) - base.cy(0) == doctest::Approx(-0.2f * kSize).epsilon(0.001));
    CHECK(t.cx(0) == base.cx(0));
    CHECK(t.a(0) < 255);
    CHECK(t.r(0) == 255);  // a rainbow does not recolour a picture
    CHECK(t.g(0) == 255);
    CHECK(t.b(0) == 255);
    rig.fonts.set_rich_style({});
}

// ---------------------------------------------------------------------------------------------------------------------------
// The timed reveal (Text.revealSpeed): hidden characters emit nothing, a half-revealed text has its first glyphs at rest, pop and
// slide move the vertices only inside their window, reduce motion fades, and a text with no reveal is the one it always was.
// ---------------------------------------------------------------------------------------------------------------------------
namespace {

Text& only_text(World& w) {
    Text* found = nullptr;
    w.each<Text>([&](Entity, Text& t) { found = &t; });
    return *found;
}

// "HHHHH" revealing at 10 characters a second: character i starts at 0.1 i.
void reveal(Scene& s, TextRevealStyle style, float elapsed, float duration = 0.2f) {
    Text& t = only_text(s);
    t.revealSpeed = 10.0f;
    t.revealStyle = style;
    t.revealGlyphDuration = duration;
    t.revealElapsed = elapsed;
    t.revealSeen = text_reveal_hash(t.text);  // a step has run: a text no step touched is drawn whole
}

}  // namespace

TEST_CASE(
    "text reveal draw: characters that have not started emit no quad, the others are where the whole text puts them") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Rig rig(g);
    Scene plain("HHHHH", false);
    Scene none("HHHHH", false);
    reveal(none, TextRevealStyle::None, 0.25f);
    Gathered base, part;
    settled(base, plain, rig, 0.0f);
    settled(part, none, rig, 0.0f);
    REQUIRE(base.quads() == 5);
    REQUIRE(part.quads() == 3);  // starts 0, 0.1, 0.2 have come; 0.3 and 0.4 have not
    CHECK(part.stats.textGlyphs == 3);
    for (std::size_t q = 0; q < 3; ++q) {
        CHECK(part.cx(q) == base.cx(q));  // the layout is the whole text's: nothing moves while it appears
        CHECK(part.cy(q) == base.cy(q));
        CHECK(part.a(q) == 255);
    }
    Scene start("HHHHH", false);
    reveal(start, TextRevealStyle::None, 0.0f);
    Gathered first;
    settled(first, start, rig, 0.0f);
    CHECK(first.quads() == 1);  // the first character is there at 0
    Scene fade0("HHHHH", false);
    reveal(fade0, TextRevealStyle::Fade, 0.0f);
    Gathered nothing;
    settled(nothing, fade0, rig, 0.0f);
    CHECK(nothing.quads() == 0);  // a fading character starts invisible
    // finished, or not revealing at all: the same vertices bit for bit
    Scene done("HHHHH", false);
    reveal(done, TextRevealStyle::Pop, 5.0f);
    Gathered all;
    settled(all, done, rig, 0.0f);
    CHECK(same_vertices(all, base));
    Scene off("HHHHH", false);
    reveal(off, TextRevealStyle::Pop, 0.25f);
    only_text(off).revealSpeed = 0.0f;
    settled(all, off, rig, 0.0f);
    CHECK(same_vertices(all, base));
    // visibleCharacters still caps it: the lower of the two
    Scene capped("HHHHH", false);
    reveal(capped, TextRevealStyle::None, 0.25f);
    only_text(capped).visibleCharacters = 2;
    settled(all, capped, rig, 0.0f);
    CHECK(all.quads() == 2);
}

TEST_CASE("text reveal draw: fade raises the alpha of a half-revealed text from its first glyphs at full alpha") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Rig rig(g);
    Scene s("HHHHH", false);
    reveal(s, TextRevealStyle::Fade, 0.25f);  // glyph 0 is 0.25 s in (rest at 0.2), glyph 1 0.15 s, glyph 2 0.05 s
    Gathered t;
    settled(t, s, rig, 0.0f);
    REQUIRE(t.quads() == 3);
    CHECK(t.a(0) == 255);
    CHECK(t.a(1) == doctest::Approx(std::round(0.75 * 255.0)).epsilon(0.02).scale(1.0));
    CHECK(t.a(2) == doctest::Approx(std::round(0.25 * 255.0)).epsilon(0.02).scale(1.0));
    CHECK(t.r(2) == 255);  // only the alpha changes
    // after the markup's effects: a [fade] tag and the reveal multiply
    Scene fx("[fade:0.5,0]HHHHH[/fade]");
    Text& ft = only_text(fx);
    ft.revealSpeed = 10.0f;
    ft.revealStyle = TextRevealStyle::Fade;
    ft.revealGlyphDuration = 0.2f;
    ft.revealElapsed = 0.25f;
    Gathered m;
    settled(m, fx, rig, 0.0f);  // speed 0: the tag's own alpha stays at 1
    REQUIRE(m.quads() == 3);
    CHECK(m.a(1) == t.a(1));
}

TEST_CASE("text reveal draw: pop and the slides move a glyph only while it appears, reduce motion fades them") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Rig rig(g);
    Scene plain("HHHHH", false);
    Gathered base;
    settled(base, plain, rig, 0.0f);
    {
        Scene up("HHHHH", false);
        reveal(up, TextRevealStyle::SlideUp, 0.25f);
        Gathered t;
        settled(t, up, rig, 0.0f);
        REQUIRE(t.quads() == 3);
        CHECK(t.cy(0) == base.cy(0));  // at rest: where the whole text puts it
        CHECK(t.cx(1) == base.cx(1));
        CHECK(t.cy(1) < base.cy(1));  // rising from below (y is up)
        CHECK(t.cy(2) < t.cy(1));     // the later glyph is still lower
        CHECK(t.cy(2) > base.cy(2) - 0.5f * kSize - 0.01f);
        Scene late("HHHHH", false);
        reveal(late, TextRevealStyle::SlideUp, 0.6f);  // the window is over for every glyph
        Gathered done;
        settled(done, late, rig, 0.0f);
        CHECK(same_vertices(done, base));
    }
    {
        Scene down("HHHHH", false);
        reveal(down, TextRevealStyle::SlideDown, 0.25f);
        Gathered t;
        settled(t, down, rig, 0.0f);
        CHECK(t.cy(0) == base.cy(0));
        CHECK(t.cy(1) > base.cy(1));  // dropping from above
    }
    {
        Scene pop("HHHHH", false);
        reveal(pop, TextRevealStyle::Pop, 0.25f);
        Gathered t;
        settled(t, pop, rig, 0.0f);
        REQUIRE(t.quads() == 3);
        CHECK(t.width(0) == base.width(0));
        CHECK(t.width(2) < base.width(2));                                         // growing from nothing
        CHECK(t.cx(2) == doctest::Approx(base.cx(2)).epsilon(0.0001).scale(1.0));  // about its own centre
        Scene over("HHHHH", false);
        reveal(over, TextRevealStyle::Pop, 0.16f, 0.2f);  // glyph 0 is 0.8 of the way: past its size
        Gathered o;
        settled(o, over, rig, 0.0f);
        CHECK(o.width(0) > base.width(0));
    }
    // reduce motion: a plain fade, no offset and no size change
    Scene slide("HHHHH", false);
    reveal(slide, TextRevealStyle::SlideUp, 0.25f);
    slide.feel().systemReduceMotion = true;
    Scene fade("HHHHH", false);
    reveal(fade, TextRevealStyle::Fade, 0.25f);
    fade.feel().systemReduceMotion = true;
    Gathered s, f;
    settled(s, slide, rig, 0.0f);
    settled(f, fade, rig, 0.0f);
    CHECK(s.frame.reduceMotion);
    CHECK(same_vertices(s, f));
    Scene pop("HHHHH", false);
    reveal(pop, TextRevealStyle::Pop, 0.25f);
    pop.feel().systemReduceMotion = true;
    Gathered p;
    settled(p, pop, rig, 0.0f);
    CHECK(p.width(2) == base.width(2));
    CHECK(p.a(2) < 255);
}

TEST_CASE("text reveal draw: the reveal restarts when the text changes before the system has run") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Rig rig(g);
    Scene s("HHHHH", false);
    reveal(s, TextRevealStyle::None, 5.0f);
    Text& t = only_text(s);
    t.revealSeen = text_reveal_hash(t.text);  // a finished reveal the system has seen
    t.revealEnded = true;
    t.revealEnd = 0.4f;
    Gathered all, restarted;
    settled(all, s, rig, 0.0f);
    CHECK(all.quads() == 5);
    t.text = "HHHHH";  // same text: still whole
    settled(all, s, rig, 0.0f);
    CHECK(all.quads() == 5);
    t.text = "HHHH";
    settled(restarted, s, rig, 0.0f);  // a script assigned a new text this frame: from its first character, never whole
    CHECK(restarted.quads() == 1);
}

TEST_CASE("text reveal draw: a picture appears with its character") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Image img;
    img.width = img.height = 8;
    img.rgba.resize(std::size_t(8 * 8 * 4));
    for (int y = 0; y < 8; ++y)
        for (int x = 0; x < 8; ++x) img.set_pixel(x, y, Color{0, 1, 0, 1});
    REQUIRE(save_png(img, "assets/fx_reveal_icon.png").ok());
    Rig rig(g);
    RichTextStyle style;
    style.icons["dot"] = {"assets/fx_reveal_icon.png", 0, 0, 8, 8};
    rig.fonts.set_rich_style(style);
    Scene s("H[icon:dot]H");
    Text& t = only_text(s);
    t.revealSpeed = 10.0f;
    t.revealElapsed = 0.05f;  // "H" is there, the icon (0.1) and the last "H" (0.2) are not
    Gathered a, b;
    settled(a, s, rig, 0.0f);
    CHECK(a.quads() == 1);
    t.revealElapsed = 0.15f;
    settled(b, s, rig, 0.0f);
    CHECK(b.quads() == 2);  // the icon came, the last H has not
    t.revealElapsed = 0.25f;
    settled(b, s, rig, 0.0f);
    CHECK(b.quads() == 3);
    rig.fonts.set_rich_style({});
}

TEST_CASE("text reveal draw: a text no step has touched is whole, and hidden once the engine's settle has run") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Rig rig(g);
    Scene s("HHHHH", false);
    Text& t = only_text(s);
    t.revealSpeed = 10.0f;
    t.revealStyle = TextRevealStyle::Fade;
    Gathered whole, hidden;
    settled(whole, s, rig, 0.0f);
    CHECK(whole.quads() == 5);                        // revealElapsed 0 and no step: the editor's edit view
    update_text_reveal(s, 0.0f, RenderSpace::World);  // what the engine's settle runs, in both spaces
    update_text_reveal(s, 0.0f, RenderSpace::Screen);
    settled(hidden, s, rig, 0.0f);
    CHECK(hidden.quads() == 0);  // the game starts hidden: the first character is at alpha 0
}

TEST_CASE(
    "text reveal draw: the plan's characters are the layout's, for icons, combining marks, CJK and right-to-left") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Image img;
    img.width = img.height = 8;
    img.rgba.resize(std::size_t(8 * 8 * 4));
    for (int y = 0; y < 8; ++y)
        for (int x = 0; x < 8; ++x) img.set_pixel(x, y, Color{0, 1, 0, 1});
    REQUIRE(save_png(img, "assets/fx_reveal_icon.png").ok());
    Rig rig(g);
    RichTextStyle style;
    style.icons["dot"] = {"assets/fx_reveal_icon.png", 0, 0, 8, 8};
    rig.fonts.set_rich_style(style);
    const std::vector<std::pair<std::string, bool>> texts = {
        {"H[icon:dot]H", true},
        {"e\xCC\x81x\xCC\x82 H", false},
        {"\xE4\xBD\xA0\xE5\xA5\xBD\xE5\x90\x97H", false},
        {"\xD7\xA9\xD7\x9C\xD7\x95\xD7\x9D H", false},
        {"\xD8\xA7\xD9\x84\xD8\xB9\xD8\xB1\xD8\xA8\xD9\x8A\xD8\xA9", false},
    };
    for (const auto& [text, markup] : texts) {
        Scene probe(text, markup);
        Text& pt = only_text(probe);
        pt.revealSpeed = 10.0f;
        const int clusters = text_reveal_plan(pt).clusters();
        REQUIRE(clusters >= 3);
        for (int k = 1; k <= clusters; ++k) {
            Scene revealed(text, markup);
            reveal(revealed, TextRevealStyle::None, 0.1f * float(k - 1) + 0.05f);  // k characters have started
            Scene capped(text, markup);
            only_text(capped).visibleCharacters = k;
            Gathered a, b;
            settled(a, revealed, rig, 0.0f);
            settled(b, capped, rig, 0.0f);
            CHECK_MESSAGE(same_vertices(a, b), "text '", text, "' with ", k, " of ", clusters, " characters");
        }
    }
    rig.fonts.set_rich_style({});
}

TEST_CASE("text reveal draw: reveal and visibleCharacters together show the smaller of the two") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Rig rig(g);
    Gathered a;
    Scene more("HHHHH", false);  // 3 have started, 2 are allowed
    reveal(more, TextRevealStyle::None, 0.25f);
    only_text(more).visibleCharacters = 2;
    settled(a, more, rig, 0.0f);
    CHECK(a.quads() == 2);
    Scene less("HHHHH", false);  // 1 has started, 4 are allowed
    reveal(less, TextRevealStyle::None, 0.05f);
    only_text(less).visibleCharacters = 4;
    settled(a, less, rig, 0.0f);
    CHECK(a.quads() == 1);
    Scene zero("HHHHH", false);  // all revealed, 0 allowed
    reveal(zero, TextRevealStyle::None, 5.0f);
    only_text(zero).visibleCharacters = 0;
    settled(a, zero, rig, 0.0f);
    CHECK(a.quads() == 0);
}

TEST_CASE("text effects: a Text without SpriteFx pays nothing for it: no row on its glyphs and the same quads as with "
          "an idle one") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Rig rig(g);
    Scene plain("Hello world", false), idle("Hello world", false);
    idle.add<SpriteFx>(idle.find("t"));  // every effect off: no mask, no row, no second pass
    Gathered a, b;
    settled(a, plain, rig, 0.3f);
    settled(b, idle, rig, 0.3f);
    REQUIRE(a.quads() == 10);
    CHECK(b.quads() == a.quads());
    for (const Vertex2D& v : a.raw()) CHECK(v.halfH == 0.0f);
    for (const Vertex2D& v : b.raw()) CHECK(v.halfH == 0.0f);
    CHECK(same_vertices(a, b));
}
