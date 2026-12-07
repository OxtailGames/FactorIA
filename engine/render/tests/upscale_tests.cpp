// M76-P3a: the upscale stage (src/renderer_upscale.cpp, render_upscale.h) and the HUD drawn at the output resolution. Headless, on the test GPU,
// with a renderer of its own (like dof_motion_tests.cpp): the picture is read from capture(), the passes from the frame graph.
#include "test_util.h"

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdlib>
#include <string>
#include <utility>
#include <vector>

#include "frame_graph.h"
#include "render_upscale.h"
#include "renderer_test_access.h"

using namespace fa;
using namespace fa::test;

namespace {

struct Own {
    Gfx& g;
    Renderer r;
    bool ok = false;
    std::string error;
    explicit Own(Gfx& gx, int samples = 1) : g(gx) {
        RendererDesc d;
        d.designWidth = 320;
        d.designHeight = 180;
        d.sampleCount = samples;
        d.headless = true;
        d.adoptContext = true;
        ok = r.init(d, g.gpu.environment(), &error);
    }
    ~Own() { r.shutdown(); }
    Own(const Own&) = delete;
    Own& operator=(const Own&) = delete;
    void frames(World& w, int n) {
        for (int i = 0; i < n; ++i) {
            r.begin_frame();
            r.render_world(w, 1.0f / 60.0f);
            r.end_frame();
            g.gpu.end_frame();
        }
    }
    Image draw(World& w) {
        r.begin_frame();
        r.render_world(w, 1.0f / 60.0f);
        r.end_frame();
        g.gpu.end_frame();
        Image img;
        std::string err;
        const bool captured = r.capture(img, &err);
        INFO("capture error: " << err);
        REQUIRE(captured);
        return img;
    }
    bool has_pass(const char* name) {
        const render::FrameGraph* graph = render::renderer_frame_graph(r);
        REQUIRE(graph != nullptr);
        const std::string tail = std::string("/") + name;  // a pass of a camera job is named "<job>/<pass>"
        for (const std::string& n : graph->order_names())
            if (n == name || (n.size() > tail.size() && n.compare(n.size() - tail.size(), tail.size(), tail) == 0))
                return true;
        return false;
    }
};

struct Ink {
    int x0 = 1 << 20, y0 = 1 << 20, x1 = -1, y1 = -1;
    bool any() const { return x1 >= x0; }
    int w() const { return x1 - x0 + 1; }
    int h() const { return y1 - y0 + 1; }
};
Ink ink(const Image& img, int rx0, int ry0, int rx1, int ry1, float threshold = 0.35f) {
    Ink k;
    for (int y = std::max(ry0, 0); y < std::min(ry1, img.height); ++y)
        for (int x = std::max(rx0, 0); x < std::min(rx1, img.width); ++x)
            if (img.pixel(x, y).r > threshold) {
                k.x0 = std::min(k.x0, x);
                k.y0 = std::min(k.y0, y);
                k.x1 = std::max(k.x1, x);
                k.y1 = std::max(k.y1, y);
            }
    return k;
}

void put_text(World& w, const char* name, Vec3 pos, RenderSpace space) {
    Entity e = make(w, name, pos);
    auto& t = w.add<Text>(e);
    t.text = "HHHH";
    t.fontSize = 20;
    t.space = space;
    t.pivot = {0, 1};
}

// A black picture with a HUD text at the top left (pixels 10 .. ~70, 10 .. ~25 of the design size) and a world text in the lower right.
struct Scene {
    World w;
    Scene() {
        w.add<Camera>(make(w, "cam")).clearColor = Color::black();
        put_text(w, "hud", {10, 10, 0}, RenderSpace::Screen);
        put_text(w, "world", {70, -30, 0}, RenderSpace::World);
    }
};

int max_diff(const Image& a, const Image& b) {
    REQUIRE(a.width == b.width);
    REQUIRE(a.height == b.height);
    int worst = 0;
    for (int y = 0; y < a.height; ++y)
        for (int x = 0; x < a.width; ++x) {
            const Color p = a.pixel(x, y), q = b.pixel(x, y);
            for (const float d : {p.r - q.r, p.g - q.g, p.b - q.b, p.a - q.a})
                worst = std::max(worst, int(std::abs(d) * 255.0f + 0.5f));
        }
    return worst;
}

}  // namespace

TEST_CASE("upscale stage: the selector knows 'stretch', 'spatial', 'temporal' and 'metalfx' and falls back to stretch "
          "for every "
          "other name") {
    bool known = true;
    CHECK(render::select_upscale_impl("stretch", &known) == render::UpscaleImpl::Stretch);
    CHECK(known);
    known = false;
    CHECK(render::select_upscale_impl("spatial", &known) == render::UpscaleImpl::Spatial);
    CHECK(known);
    known = false;
    CHECK(render::select_upscale_impl("temporal", &known) == render::UpscaleImpl::Temporal);  // M76-P4
    CHECK(known);
    known = false;
    CHECK(render::select_upscale_impl("metalfx", &known) == render::UpscaleImpl::MetalFx);  // M76-P5b
    CHECK(known);
    for (const char* name : {"", "bogus", "Stretch", "fsr2"}) {
        CAPTURE(name);
        known = true;
        CHECK(render::select_upscale_impl(name, &known) == render::UpscaleImpl::Stretch);
        CHECK_FALSE(known);
    }
    CHECK(render::select_upscale_impl("bogus") == render::UpscaleImpl::Stretch);  // `known` is optional
    CHECK(std::string(render::upscale_impl_name(render::UpscaleImpl::Stretch)) == "stretch");
    CHECK(std::string(render::upscale_impl_name(render::UpscaleImpl::Spatial)) == "spatial");
    CHECK(std::string(render::upscale_impl_name(render::UpscaleImpl::Temporal)) == "temporal");
    CHECK(std::string(render::upscale_impl_name(render::UpscaleImpl::MetalFx)) == "metalfx");
}

TEST_CASE("upscale stage: at scale 1 it is off, with no pass and no new picture, even when asked for") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    Scene s;
    const Image before = own.draw(s.w);
    CHECK_FALSE(own.has_pass("upscale"));
    REQUIRE(ink(before, 0, 0, 140, 65).any());
    own.r.set_upscale_stage(true);
    CHECK(own.r.upscale_stage());
    const Image on = own.draw(s.w);
    CHECK_FALSE(own.has_pass("upscale"));
    CHECK_FALSE(own.has_pass("hud-over-upscale"));
    CHECK(on.width == 320);
    CHECK(on.height == 180);
    CHECK(max_diff(on, before) == 0);
}

TEST_CASE("upscale stage: at scale 0.5 the picture is the design size and the HUD text is as sharp as at scale 1") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    Scene s;
    const Image full = own.draw(s.w);
    const Ink hudFull = ink(full, 0, 0, 140, 65);
    const Ink worldFull = ink(full, 220, 100, 320, 180);
    REQUIRE(hudFull.any());
    REQUIRE(worldFull.any());

    // Without the stage (the screenshot scale of the CLI): the image has the scaled size and the HUD is half as big.
    own.r.set_render_scale(0.5f);
    const Image small = own.draw(s.w);
    CHECK(small.width == 160);
    CHECK(small.height == 90);
    CHECK_FALSE(own.has_pass("upscale"));
    const Ink hudSmall = ink(small, 0, 0, 70, 33);
    REQUIRE(hudSmall.any());
    CHECK(std::abs(hudSmall.w() * 2 - hudFull.w()) <= 3);

    // With it: the design size, the world text from the smaller picture, the HUD text drawn at the output size.
    own.r.set_upscale_stage(true);
    const Image out = own.draw(s.w);
    CHECK(out.width == 320);
    CHECK(out.height == 180);
    CHECK(own.has_pass("upscale"));
    CHECK(own.has_pass("hud-over-upscale"));
    const Ink hudOut = ink(out, 0, 0, 140, 65);
    REQUIRE(hudOut.any());
    CHECK(hudOut.x0 == hudFull.x0);
    CHECK(hudOut.y0 == hudFull.y0);
    CHECK(hudOut.w() == hudFull.w());
    CHECK(hudOut.h() == hudFull.h());
    // Same glyph raster as at scale 1: the HUD part of the picture is identical (the world text is not in that corner).
    int worst = 0;
    for (int y = 0; y < 65; ++y)
        for (int x = 0; x < 140; ++x)
            worst = std::max(worst, int(std::abs(out.pixel(x, y).r - full.pixel(x, y).r) * 255.0f + 0.5f));
    CHECK(worst <= 2);
    // The world text is there, drawn at the lower resolution and scaled up (about the same place and size as at scale 1).
    const Ink worldOut = ink(out, 220, 100, 320, 180);
    REQUIRE(worldOut.any());
    CHECK(std::abs(worldOut.w() - worldFull.w()) <= 4);
    CHECK(std::abs(worldOut.x0 - worldFull.x0) <= 3);

    // Back to the whole picture at scale 1: no pass, the first picture.
    own.r.set_render_scale(1.0f);
    const Image again = own.draw(s.w);
    CHECK_FALSE(own.has_pass("upscale"));
    CHECK(max_diff(again, full) == 0);
}

// How many 2x2 blocks of the output (cells x0..x1, y0..y1 of the half size picture) are not one flat value.
int mixed_blocks(const Image& img, int x0, int y0, int x1, int y1) {
    int n = 0;
    for (int y = y0; y < y1; ++y)
        for (int x = x0; x < x1; ++x) {
            const float a = img.pixel(2 * x, 2 * y).r;
            for (const auto& d : {std::pair<int, int>{1, 0}, std::pair<int, int>{0, 1}, std::pair<int, int>{1, 1}})
                if (std::abs(a - img.pixel(2 * x + d.first, 2 * y + d.second).r) > 0.01f) {
                    ++n;
                    break;
                }
        }
    return n;
}

TEST_CASE("upscale stage: pixel-perfect scaling keeps hard pixel edges (Nearest), the default scaling is smooth") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    own.r.set_render_scale(0.5f);
    own.r.set_upscale_stage(true);
    Scene s;
    // The world text (lower right, half size cells 110 .. 160 x 50 .. 90) is drawn at 160x90 and scaled by exactly 2: with Nearest every
    // 2x2 block of the output is one pixel of it. The HUD text is in the other corner, drawn at the output size.
    own.r.set_scale_mode(ScaleMode::PixelPerfect);
    const Image hard = own.draw(s.w);
    REQUIRE(own.has_pass("upscale"));
    REQUIRE(ink(hard, 220, 100, 320, 180).any());
    CHECK(mixed_blocks(hard, 110, 50, 160, 90) == 0);

    own.r.set_scale_mode(ScaleMode::Fit);
    const Image soft = own.draw(s.w);
    REQUIRE(own.has_pass("upscale"));
    CHECK(mixed_blocks(soft, 110, 50, 160, 90) > 20);
}

// The scene of the tests below with a bloom on its camera.
void add_bloom(Scene& s, bool screenSpace) {
    PostProcess& p = s.w.add<PostProcess>(s.w.find("cam"));
    p.bloomEnabled = true;
    p.bloomIntensity = 1.5f;
    p.bloomThreshold = 0.2f;
    p.bloomRadius = 12.0f;
    p.bloomScreenSpace = screenSpace;
}

// The picture of a half size image scaled up by two with a bilinear filter, as the stretch stage and the present draw it.
float bilinear_r(const Image& small, int x, int y) {
    const float fx = (float(x) + 0.5f) / 2.0f - 0.5f, fy = (float(y) + 0.5f) / 2.0f - 0.5f;
    const int x0 = int(std::floor(fx)), y0 = int(std::floor(fy));
    const float tx = fx - float(x0), ty = fy - float(y0);
    auto at = [&](int px, int py) {
        return small.pixel(std::clamp(px, 0, small.width - 1), std::clamp(py, 0, small.height - 1)).r;
    };
    return (at(x0, y0) * (1 - tx) + at(x0 + 1, y0) * tx) * (1 - ty) +
           (at(x0, y0 + 1) * (1 - tx) + at(x0 + 1, y0 + 1) * tx) * ty;
}

TEST_CASE("upscale stage: a HUD that glows (bloomScreenSpace) stays in the game image, as without the stage") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    Scene s;
    add_bloom(s, true);
    own.r.set_render_scale(0.5f);
    const Image base = own.draw(s.w);  // no stage: 160x90, the HUD in the game image, glowing
    REQUIRE(base.width == 160);
    own.r.set_upscale_stage(true);
    const Image out = own.draw(s.w);
    CHECK(out.width == 320);
    CHECK(out.height == 180);
    CHECK(own.has_pass("upscale"));
    CHECK_FALSE(own.has_pass("hud-over-upscale"));
    // The same picture as the base one, scaled up: the HUD was drawn, glow included, at the render resolution. (The scene image may be
    // filtered in linear light, so the comparison is of the mean over the picture and of the HUD's size, not of every edge pixel.)
    double sum = 0.0;
    for (int y = 0; y < 180; ++y)
        for (int x = 0; x < 320; ++x) sum += std::abs(out.pixel(x, y).r - bilinear_r(base, x, y));
    CHECK(sum / (320.0 * 180.0) * 255.0 < 1.0);
    const Ink hudBase = ink(base, 0, 0, 70, 33);
    const Ink hudOutInk = ink(out, 0, 0, 140, 65);
    REQUIRE(hudBase.any());
    REQUIRE(hudOutInk.any());
    CHECK(std::abs(hudOutInk.w() - 2 * hudBase.w()) <= 3);  // blurred like the game, not sharp text at the output size
    // And it does glow: next to the HUD text the picture is lighter than the black clear colour.
    const Ink hud = ink(out, 0, 0, 140, 65);
    REQUIRE(hud.any());
    CHECK(out.pixel(hud.x1 + 3, (hud.y0 + hud.y1) / 2).r > 0.02f);
}

TEST_CASE(
    "upscale stage: a bloom that does not reach the HUD, or a final pass, leaves the HUD sharp at the output size") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    Scene plain;
    const Image fullPlain = own.draw(plain.w);
    const Ink hudFull = ink(fullPlain, 0, 0, 140, 65);
    REQUIRE(hudFull.any());
    own.r.set_render_scale(0.5f);
    own.r.set_upscale_stage(true);
    for (const int mode :
         {0, 1, 2}) {  // 0: bloom, bloomScreenSpace false; 1: tonemap (a final pass); 2: no post at all
        CAPTURE(mode);
        Scene s;
        if (mode == 0) add_bloom(s, false);
        if (mode == 1) {
            PostProcess& p = s.w.add<PostProcess>(s.w.find("cam"));
            p.tonemapEnabled = true;
            p.bloomEnabled = true;  // a final pass: the HUD never glows, whatever bloomScreenSpace says
            p.bloomScreenSpace = true;
        }
        const Image out = own.draw(s.w);
        CHECK(out.width == 320);
        CHECK(own.has_pass("upscale"));
        CHECK(own.has_pass("hud-over-upscale"));
        const Ink hud = ink(out, 0, 0, 140, 65);
        REQUIRE(hud.any());
        CHECK(hud.x0 == hudFull.x0);
        CHECK(hud.w() == hudFull.w());
        CHECK(hud.h() == hudFull.h());
    }
}

// ---- M76 POL-UPSCALE: what the HUD at the output size decides, and the images it keeps ------------------------------------------------------

namespace {

// The worst difference of the red channel between two pictures over the HUD's corner (the first 140 x 65 pixels).
int corner_diff(const Image& a, const Image& b) {
    int worst = 0;
    for (int y = 0; y < 65; ++y)
        for (int x = 0; x < 140; ++x)
            worst = std::max(worst, int(std::abs(a.pixel(x, y).r - b.pixel(x, y).r) * 255.0f + 0.5f));
    return worst;
}

// The brightest pixel of the corner, whatever the channel.
float corner_peak(const Image& img) {
    float peak = 0.0f;
    for (int y = 0; y < 65; ++y)
        for (int x = 0; x < 140; ++x) {
            const Color p = img.pixel(x, y);
            peak = std::max(peak, std::max(p.r, std::max(p.g, p.b)));
        }
    return peak;
}

}  // namespace

TEST_CASE("upscale stage: a final pass and the colour filter reach the HUD at the output size, sharp, as at scale 1") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    for (const bool linear : {false, true}) {
        CAPTURE(linear);
        Scene s;
        s.w.settings().colorSpace = linear ? ColorSpace::Linear : ColorSpace::Gamma;
        s.w.get<Text>(s.w.find("hud"))->color = Color{1, 0.2f, 0.1f, 1};
        PostProcess& p = s.w.add<PostProcess>(s.w.find("cam"));
        p.tonemapEnabled = true;
        p.colorFilterEnabled = true;
        p.colorFilterMode = ColorFilter::Greyscale;
        own.r.set_render_scale(1.0f);
        own.r.set_upscale_stage(false);
        const Image full = own.draw(s.w);
        own.r.set_render_scale(0.5f);
        own.r.set_upscale_stage(true);
        const Image out = own.draw(s.w);
        REQUIRE(out.width == 320);
        CHECK(own.has_pass("upscale"));
        CHECK(own.has_pass("hud-over-upscale"));
        CHECK(own.has_pass("output-color-filter"));  // after the items: the HUD is grey too
        REQUIRE(corner_peak(out) > 0.1f);
        // The filter reached the HUD: no pixel of the corner has a colour (grey: the three channels within the 8-bit noise).
        for (int y = 0; y < 65; ++y)
            for (int x = 0; x < 140; ++x) {
                const Color c = out.pixel(x, y);
                REQUIRE(std::abs(c.r - c.g) < 0.02f);
                REQUIRE(std::abs(c.g - c.b) < 0.02f);
            }
        CHECK(corner_diff(out, full) <= 3);  // the same glyph raster and the same pipeline as at scale 1
        const Ink a = ink(out, 0, 0, 140, 65, 0.1f), b = ink(full, 0, 0, 140, 65, 0.1f);
        REQUIRE(a.any());
        CHECK(a.x0 == b.x0);
        CHECK(a.w() == b.w());
        CHECK(a.h() == b.h());
    }
}

TEST_CASE("upscale stage: a split screen keeps the HUD at the output size, and a first camera with no pixel does not "
          "decide for "
          "the bloom of the second") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    // Two halves, a HUD over both: sharp at the output size, in the same place as at scale 1.
    World split;
    for (int i = 0; i < 2; ++i) {
        Entity e = make(split, i == 0 ? "left" : "right", {0, 0, 0});
        auto& c = split.add<Camera>(e);
        c.viewport = {i == 0 ? 0.0f : 0.5f, 0, 0.5f, 1};
        c.clearColor = Color::black();
        c.depth = i;
    }
    put_text(split, "hud", {10, 10, 0}, RenderSpace::Screen);
    const Image full = own.draw(split);
    const Ink hudFull = ink(full, 0, 0, 140, 65);
    REQUIRE(hudFull.any());
    own.r.set_render_scale(0.5f);
    own.r.set_upscale_stage(true);
    const Image out = own.draw(split);
    CHECK(own.has_pass("hud-over-upscale"));
    const Ink hudOut = ink(out, 0, 0, 140, 65);
    REQUIRE(hudOut.any());
    CHECK(hudOut.x0 == hudFull.x0);
    CHECK(hudOut.w() == hudFull.w());
    CHECK(hudOut.h() == hudFull.h());

    // The bloom of the frame is the first camera that draws a pixel. A camera with an empty rectangle first and a glowing camera second
    // give the picture of the glowing camera alone: the HUD glows in the game image in both, there is no HUD pass over the upscale.
    own.r.set_render_scale(0.5f);
    Scene alone;
    add_bloom(alone, true);
    const Image ref = own.draw(alone.w);
    CHECK_FALSE(own.has_pass("hud-over-upscale"));
    Scene twice;
    add_bloom(twice, true);
    Entity empty = make(twice.w, "empty", {0, 0, 0});
    auto& ec = twice.w.add<Camera>(empty);
    ec.viewport = {0, 0, 0.0005f, 0.0005f};  // valid, but under half a pixel: draws nothing
    ec.depth = -5;                           // drawn first
    const Image two = own.draw(twice.w);
    CHECK_FALSE(own.has_pass("hud-over-upscale"));
    CHECK(max_diff(ref, two) <= 2);
}

TEST_CASE("upscale stage: a camera with a scene-colour effect and a glowing HUD keeps the HUD in the game image") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    Scene s;
    add_bloom(s, true);
    PostProcess& p = *s.w.get<PostProcess>(s.w.find("cam"));
    p.depthOfFieldEnabled = true;
    own.r.set_render_scale(0.5f);
    const Image base = own.draw(s.w);
    own.r.set_upscale_stage(true);
    const Image out = own.draw(s.w);
    REQUIRE(out.width == 320);
    CHECK(own.has_pass("upscale"));
    CHECK_FALSE(own.has_pass("hud-over-upscale"));
    const Ink hudBase = ink(base, 0, 0, 70, 33), hudOut = ink(out, 0, 0, 140, 65);
    REQUIRE(hudBase.any());
    REQUIRE(hudOut.any());
    CHECK(std::abs(hudOut.w() - 2 * hudBase.w()) <= 3);  // drawn at the render resolution, as without the stage
}

TEST_CASE("upscale stage: the images at the output size are made for the items, the depth only when there are items, "
          "and they go "
          "when the stage is off") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    for (const int samples : {1, 4}) {
        CAPTURE(samples);
        Own own(g, samples);
        REQUIRE_MESSAGE(own.ok, own.error);
        // A world with no screen-space item.
        World w;
        w.add<Camera>(make(w, "cam")).clearColor = Color::black();
        put_text(w, "world", {70, -30, 0}, RenderSpace::World);
        const auto none = RendererTestAccess::output_targets(own.r);
        CHECK_FALSE(none.out);
        own.r.set_render_scale(0.5f);
        own.r.set_upscale_stage(true);
        (void)own.draw(w);
        const auto idle = RendererTestAccess::output_targets(own.r);
        CHECK(
            idle.out);  // made for the decision of the frame (the glyphs' size), before there is anything to draw in it
        CHECK_FALSE(idle.outDepth);
        CHECK(idle.outW == 320);
        CHECK(idle.outH == 180);
        CHECK(idle.outSamples == 1);  // the upscaled picture is a single-sample image, whatever the game image has
        CHECK_FALSE(idle.filter);
        // A HUD item appears: the depth image is made, and kept when the item goes away again.
        const Entity hud = make(w, "hud", {10, 10, 0});
        auto& t = w.add<Text>(hud);
        t.text = "HHHH";
        t.fontSize = 20;
        t.space = RenderSpace::Screen;
        t.pivot = {0, 1};
        const Image with = own.draw(w);
        CHECK(own.has_pass("hud-over-upscale"));
        CHECK(ink(with, 0, 0, 140, 65).any());
        CHECK(RendererTestAccess::output_targets(own.r).outDepth);
        w.destroy(hud);
        (void)own.draw(w);
        CHECK_FALSE(own.has_pass("hud-over-upscale"));
        CHECK(RendererTestAccess::output_targets(own.r).outDepth);
        // The colour filter after the items gets its own image.
        PostProcess& p = w.add<PostProcess>(w.find("cam"));
        p.colorFilterEnabled = true;
        p.colorFilterMode = ColorFilter::Greyscale;
        (void)own.draw(w);
        CHECK(RendererTestAccess::output_targets(own.r).out);
        // Back to the whole picture: nothing of the stage is kept (after the idle frames: see the case of the hysteresis below).
        own.r.set_render_scale(1.0f);
        own.frames(w, RendererTestAccess::output_idle_frames());
        const auto off = RendererTestAccess::output_targets(own.r);
        CHECK_FALSE(off.out);
        CHECK_FALSE(off.filter);
        CHECK_FALSE(off.spatial);
    }
}

TEST_CASE("upscale stage: a frame without the stage keeps the output images, the idle frames in a row free them") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    World w;
    w.add<Camera>(make(w, "cam")).clearColor = Color::black();
    const int idle = RendererTestAccess::output_idle_frames();
    own.r.set_render_scale(0.5f, 0.5f);
    own.r.set_upscale_stage(true);
    own.frames(w, 2);
    REQUIRE(RendererTestAccess::output_targets(own.r).out);
    // A scale that crosses 1 for one frame (a dynamic resolution at its ceiling) keeps the image, and the count starts again.
    for (int round = 0; round < 3; ++round) {
        own.r.set_render_scale(1.0f, 0.5f);  // a dynamic step: only the render size moves
        own.frames(w, idle - 1);
        CHECK(RendererTestAccess::output_targets(own.r).out);
        own.r.set_render_scale(0.5f, 0.5f);
        own.frames(w, 1);
        CHECK(RendererTestAccess::output_targets(own.r).out);
    }
    own.r.set_render_scale(1.0f, 0.5f);  // a dynamic step: only the render size moves
    own.frames(w, idle - 1);
    CHECK(RendererTestAccess::output_targets(own.r).out);
    own.frames(w, 1);
    CHECK_FALSE(RendererTestAccess::output_targets(own.r).out);
}

// ---------------------------------------------------------------------------------------------------------------------------------------
// M80.1: low-resolution rendering (fa/render/lowres.h, the absolute internal resolution of the upscale stage). The pure part first.
// ---------------------------------------------------------------------------------------------------------------------------------------

TEST_CASE("low resolution: the placement maths of integer, fit and stretch, with square and 8/7 pixels") {
    using render::LowResScaling;
    // Integer: the largest whole multiple of the height that fits, centred; the rest is the letterbox.
    auto p = render::low_res_placement(LowResScaling::Integer, 320, 240, 0.0f, 1920, 1080);
    CHECK(p.w == 1280);  // 4 x 320 (1080 / 240 = 4.5 -> 4)
    CHECK(p.h == 960);
    CHECK(p.x == 320);
    CHECK(p.y == 60);
    CHECK(p.scaleX == doctest::Approx(4.0f));
    CHECK(p.scaleY == doctest::Approx(4.0f));
    // Fit: as large as fits, any ratio.
    p = render::low_res_placement(LowResScaling::Fit, 320, 240, 0.0f, 1920, 1080);
    CHECK(p.h == 1080);
    CHECK(p.w == 1440);
    CHECK(p.x == 240);
    CHECK(p.y == 0);
    // Stretch: the whole output.
    p = render::low_res_placement(LowResScaling::Stretch, 320, 240, 0.0f, 1920, 1080);
    CHECK(p.x == 0);
    CHECK(p.y == 0);
    CHECK(p.w == 1920);
    CHECK(p.h == 1080);
    CHECK(p.scaleX == doctest::Approx(6.0f));
    CHECK(p.scaleY == doctest::Approx(4.5f));
    // Integer in a window smaller than the picture falls back to fit (never a 0 multiple).
    p = render::low_res_placement(LowResScaling::Integer, 320, 240, 0.0f, 160, 120);
    CHECK(p.w == 160);
    CHECK(p.h == 120);
    // A pixel aspect of 8/7: 256x224 is 256 * 8/7 = 292.6 pixel heights wide on the screen (1.306:1, close to 4:3).
    p = render::low_res_placement(LowResScaling::Fit, 256, 224, 8.0f / 7.0f, 1024, 768);
    CHECK(p.h == 768);   // the height limits: 768 / 224 = 3.43 < 1024 / 292.6 = 3.5
    CHECK(p.w == 1003);  // 292.6 * 3.43
    CHECK(p.scaleX == doctest::Approx(1003.0f / 256.0f));
    CHECK(p.scaleY == doctest::Approx(768.0f / 224.0f));
    p = render::low_res_placement(LowResScaling::Integer, 256, 224, 8.0f / 7.0f, 1024, 768);
    CHECK(p.h == 672);  // 3 x 224 (768 / 224 = 3.43; the width gives 3.5)
    CHECK(p.w == 878);  // 256 * 8/7 * 3 = 877.7
    CHECK(p.x == (1024 - p.w) / 2);
    CHECK(p.y == 48);
    // Nothing to place: the empty rectangle.
    CHECK(render::low_res_placement(LowResScaling::Fit, 0, 240, 0.0f, 100, 100).w == 0);
    CHECK(render::low_res_placement(LowResScaling::Fit, 320, 240, 0.0f, 0, 100).w == 0);
    // The sharp-bilinear prescale of a scale.
    CHECK(render::low_res_prescale(0.5f) == doctest::Approx(1.0f));
    CHECK(render::low_res_prescale(1.0f) == doctest::Approx(1.0f));
    CHECK(render::low_res_prescale(3.4f) == doctest::Approx(3.0f));
    CHECK(render::low_res_prescale(4.0f) == doctest::Approx(4.0f));
}

TEST_CASE("low resolution: the picture size follows the settings, and in expand mode the window's aspect") {
    render::LowResSettings s;
    s.width = 320;
    s.height = 240;
    CHECK(render::low_res_size(s, 1280, 720, false).w == 320);
    CHECK(render::low_res_size(s, 1280, 720, false).h == 240);
    // Expand keeps the height and gives the width the target's aspect (16:9 -> 427 for 240), through the pixel aspect.
    CHECK(render::low_res_size(s, 1280, 720, true).w == 427);
    CHECK(render::low_res_size(s, 1280, 720, true).h == 240);
    s.pixelAspect = 8.0f / 7.0f;
    CHECK(render::low_res_size(s, 1280, 720, true).w == 373);  // 240 * 16/9 / (8/7)
}

TEST_CASE(
    "low resolution: settings round-trip through JSON and a wrong value is named with its place and a did-you-mean") {
    render::LowResSettings s;
    s.enabled = true;
    s.width = 256;
    s.height = 224;
    s.scaling = render::LowResScaling::Fit;
    s.filter = render::LowResFilter::SharpBilinear;
    s.pixelAspect = 1.5f;
    s.hud = render::LowResHud::Native;
    auto back = render::parse_low_res_settings(render::low_res_to_json(s), "p", render::LowResSettings{});
    REQUIRE(back.ok());
    CHECK(back.value() == s);
    // A partial object changes only its keys.
    auto part = render::parse_low_res_settings(Json::parse(R"({"width": 160})"), "p", s);
    REQUIRE(part.ok());
    CHECK(part.value().width == 160);
    CHECK(part.value().height == 224);
    CHECK(part.value().filter == render::LowResFilter::SharpBilinear);
    // The defaults: off, 320x240, integer, nearest, square pixels, hud low.
    const render::LowResSettings d;
    CHECK_FALSE(d.enabled);
    CHECK(d.width == 320);
    CHECK(d.height == 240);
    CHECK(d.scaling == render::LowResScaling::Integer);
    CHECK(d.filter == render::LowResFilter::Nearest);
    CHECK(d.pixelAspect == 0.0f);
    CHECK(d.hud == render::LowResHud::Low);
    auto bad = render::parse_low_res_settings(Json::parse(R"({"filter": "sharpBilinar"})"),
                                              "factoria.json#/render/lowRes", render::LowResSettings{});
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("factoria.json#/render/lowRes/filter") != std::string::npos);
    CHECK(bad.error().hint.find("sharpBilinear") != std::string::npos);
    bad = render::parse_low_res_settings(Json::parse(R"({"scaling": "intger"})"), "p", render::LowResSettings{});
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().hint.find("integer") != std::string::npos);
    bad = render::parse_low_res_settings(Json::parse(R"({"hud": "nativ"})"), "p", render::LowResSettings{});
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().hint.find("native") != std::string::npos);
    bad = render::parse_low_res_settings(Json::parse(R"({"widht": 100})"), "p", render::LowResSettings{});
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().hint.find("width") != std::string::npos);
    CHECK_FALSE(render::parse_low_res_settings(Json::parse(R"({"width": 4})"), "p", render::LowResSettings{}).ok());
    CHECK_FALSE(render::parse_low_res_settings(Json::parse(R"({"width": 99999})"), "p", render::LowResSettings{}).ok());
    CHECK_FALSE(
        render::parse_low_res_settings(Json::parse(R"({"height": 100.5})"), "p", render::LowResSettings{}).ok());
    CHECK_FALSE(
        render::parse_low_res_settings(Json::parse(R"({"pixelAspect": 0.1})"), "p", render::LowResSettings{}).ok());
    CHECK_FALSE(
        render::parse_low_res_settings(Json::parse(R"({"pixelAspect": "wide"})"), "p", render::LowResSettings{}).ok());
    CHECK_FALSE(render::parse_low_res_settings(Json::parse(R"({"enabled": 1})"), "p", render::LowResSettings{}).ok());
    CHECK_FALSE(render::parse_low_res_settings(Json::parse("3"), "p", render::LowResSettings{}).ok());
    CHECK(render::parse_low_res_settings(Json::parse(R"({"pixelAspect": 0})"), "p", render::LowResSettings{}).ok());
    // The upscaler's capabilities: a low-resolution picture is always stretched.
    render::UpscalerSettings us;
    us.mode = render::UpscalerMode::Spatial;
    render::UpscalerCaps caps;
    caps.spatial = true;
    CHECK(render::effective_upscaler_mode(us, caps) == render::UpscalerMode::Spatial);
    caps.lowRes = true;
    CHECK(render::effective_upscaler_mode(us, caps) == render::UpscalerMode::Stretch);
}

// ---------------------------------------------------------------------------------------------------------------------------------------
// The renderer: the picture's size, the two places of the HUD, the letterbox and the pointer mapping.
// ---------------------------------------------------------------------------------------------------------------------------------------

TEST_CASE("low resolution: off allocates nothing and draws as before; on draws at the absolute size and ignores the "
          "render scale") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    Scene s;
    const Image before = own.draw(s.w);
    CHECK(own.r.render_width() == 320);
    CHECK(own.r.render_height() == 180);
    own.r.set_low_res(render::LowResSettings{});  // enabled false: the same
    CHECK_FALSE(own.r.low_res().enabled);
    CHECK(max_diff(own.draw(s.w), before) == 0);

    render::LowResSettings low;
    low.enabled = true;
    low.width = 160;
    low.height = 90;
    own.r.set_low_res(low);
    CHECK(own.r.render_width() == 160);
    CHECK(own.r.render_height() == 90);
    CHECK(own.r.render_scale() == doctest::Approx(0.5f));
    CHECK(own.r.target_width() == 320);  // the design size does not change
    CHECK(own.r.target_height() == 180);
    // The player's render scale is ignored while it is on, and comes back when it goes off.
    own.r.set_render_scale(0.75f);
    CHECK(own.r.render_width() == 160);
    CHECK(own.r.render_scale() == doctest::Approx(0.5f));
    low.width = 200;
    low.height = 100;
    own.r.set_low_res(low);
    CHECK(own.r.render_width() == 200);
    CHECK(own.r.render_height() == 100);
    own.r.set_low_res(render::LowResSettings{});
    CHECK(own.r.render_width() == 240);  // 0.75 of 320
    CHECK(own.r.render_height() == 135);
    CHECK(own.r.render_scale() == doctest::Approx(0.75f));
    own.r.set_render_scale(1.0f);
    CHECK(max_diff(own.draw(s.w), before) == 0);
    // Expand: the height is kept, the width follows the design's aspect (here the design is 16:9: 160x90 stays 160x90 for a 90-high picture).
    low.width = 100;
    low.height = 90;
    own.r.set_low_res(low);
    own.r.set_scale_mode(ScaleMode::Expand);
    CHECK(own.r.render_width() == 160);
    CHECK(own.r.render_height() == 90);
    own.r.set_scale_mode(ScaleMode::Fit);
    CHECK(own.r.render_width() == 100);
}

TEST_CASE("low resolution: with the HUD in the low picture the text is as pixelated as the world, with the HUD native "
          "it is sharp") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    Scene s;
    const Image full = own.draw(s.w);
    const Ink hudFull = ink(full, 0, 0, 140, 65);
    REQUIRE(hudFull.any());

    render::LowResSettings low;
    low.enabled = true;
    low.width = 160;
    low.height = 90;
    own.r.set_low_res(low);  // hud "low" (the default): the picture goes to present() as it is
    const Image lowPic = own.draw(s.w);
    CHECK(lowPic.width == 160);
    CHECK(lowPic.height == 90);
    CHECK_FALSE(own.has_pass("upscale"));
    CHECK_FALSE(own.has_pass("hud-over-upscale"));
    const Ink hudLow = ink(lowPic, 0, 0, 70, 33);
    REQUIRE(hudLow.any());
    CHECK(std::abs(hudLow.w() * 2 - hudFull.w()) <= 3);  // half the size: drawn into the low picture

    low.hud = render::LowResHud::Native;
    own.r.set_low_res(low);
    own.r.set_upscale_stage(true);  // what the engine does for hud "native"
    const Image native = own.draw(s.w);
    CHECK(native.width == 320);
    CHECK(native.height == 180);
    CHECK(own.has_pass("upscale"));
    CHECK(own.has_pass("hud-over-upscale"));
    const Ink hudNative = ink(native, 0, 0, 140, 65);
    REQUIRE(hudNative.any());
    CHECK(std::abs(hudNative.w() - hudFull.w()) <= 2);  // the design size: as sharp as without it
    CHECK(std::abs(hudNative.h() - hudFull.h()) <= 2);
    // The world is the low picture scaled by 2 with nearest: every 2x2 block of the world's region is one colour (the HUD is left out).
    int blocks = 0, differing = 0;
    for (int y = 100; y < 178; y += 2)
        for (int x = 150; x < 318; x += 2) {
            ++blocks;
            const Color a = native.pixel(x, y), b = native.pixel(x + 1, y + 1);
            if (std::abs(a.r - b.r) > 1.0f / 255.0f) ++differing;
        }
    CHECK(blocks > 1000);
    CHECK(differing == 0);
}

TEST_CASE("low resolution: the picture is placed by the scaling rule and the rest is black") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    Scene s;
    render::LowResSettings low;
    low.enabled = true;
    low.width = 100;
    low.height = 100;
    low.hud = render::LowResHud::Native;
    own.r.set_low_res(low);
    own.r.set_upscale_stage(true);
    // Integer: the largest whole multiple of 100x100 inside 320x180 is 1: a 100x100 square at (110, 40), black around it.
    Image img = own.draw(s.w);
    CHECK(img.width == 320);
    CHECK(img.height == 180);
    CHECK_FALSE(ink(img, 215, 0, 320, 180, 0.01f).any());
    CHECK_FALSE(ink(img, 0, 142, 320, 180, 0.01f).any());
    CHECK(ink(img, 110, 40, 210, 140).any());  // the world text lands inside the square
    // Fit: as large as fits, 180x180 centred; the text is bigger than at integer scale.
    const Ink small = ink(img, 110, 40, 210, 140);
    low.scaling = render::LowResScaling::Fit;
    own.r.set_low_res(low);
    img = own.draw(s.w);
    const Ink fit = ink(img, 140, 40, 320, 180);
    REQUIRE(fit.any());
    CHECK(fit.w() > small.w());
    // Stretch: fills the 320x180 image, so the picture reaches the right edge.
    low.scaling = render::LowResScaling::Stretch;
    own.r.set_low_res(low);
    img = own.draw(s.w);
    CHECK(ink(img, 150, 90, 320, 180).any());  // the world text, in the lower right of the design view, is drawn there
}

TEST_CASE(
    "low resolution: the filters read the picture as asked (nearest hard, sharp bilinear hard inside, linear soft)") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    // A 50 x 28 low picture of a white square on black, scaled by 6.4 (not a whole number) into the 320x180 stage image: the edge of the
    // square is where the filters differ.
    World w;
    w.add<Camera>(make(w, "cam")).clearColor = Color::black();
    Entity e = make(w, "box", {0, 0, 0});
    auto& sh = w.add<Shape2D>(e);
    sh.size = {100, 100};
    sh.color = Color::white();
    auto edge_levels = [&](render::LowResFilter f) {
        render::LowResSettings low;
        low.enabled = true;
        low.width = 50;
        low.height = 28;
        low.scaling = render::LowResScaling::Stretch;
        low.filter = f;
        low.hud = render::LowResHud::Native;
        own.r.set_low_res(low);
        own.r.set_upscale_stage(true);
        const Image img = own.draw(w);
        // The row through the middle: the number of pixels that are neither black nor white (the width of the soft edges).
        int soft = 0, white = 0;
        const int y = img.height / 2;
        for (int x = 0; x < img.width; ++x) {
            const float v = img.pixel(x, y).r;
            if (v > 0.98f)
                ++white;
            else if (v > 0.02f)
                ++soft;
        }
        return std::pair<int, int>{soft, white};
    };
    const auto nearest = edge_levels(render::LowResFilter::Nearest);
    const auto sharp = edge_levels(render::LowResFilter::SharpBilinear);
    const auto linear = edge_levels(render::LowResFilter::Linear);
    INFO("soft / white pixels: nearest ", nearest.first, " / ", nearest.second, ", sharp bilinear ", sharp.first, " / ",
         sharp.second, ", linear ", linear.first, " / ", linear.second);
    CHECK(nearest.second > 100);  // the square is there
    CHECK(nearest.first == 0);    // hard edges
    // A smooth edge, about one output pixel wide on each of the two sides (at most 6 on Metal; Mesa's llvmpipe, a software rasterizer, gives
    // 8), narrower than bilinear, which blends across a whole picture pixel (6.4 output pixels) on each side.
    CHECK(sharp.first >= 1);
    CHECK(sharp.first <= 8);
    CHECK(linear.first >= 8);
    CHECK(sharp.first < linear.first);
    CHECK(sharp.second > linear.second);  // the interior stays hard with sharp bilinear
}

TEST_CASE("low resolution: the pointer mapping follows the low-resolution picture's placement in the window") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    // Off: the display's scale mode (Fit: 320x180 in 800x600 is 800x450 at y = 75).
    Vec2 d = own.r.framebuffer_to_design({400, 300}, 800, 600, ScaleMode::Fit);
    CHECK(d.x == doctest::Approx(160.0f));
    CHECK(d.y == doctest::Approx(90.0f));
    render::LowResSettings low;
    low.enabled = true;
    low.width = 160;
    low.height = 90;  // the design's aspect: the picture is the whole design view
    own.r.set_low_res(low);
    // Integer: 5 x 160x90 = 800x450 in 800x600, at y = 75: the same placement here, so the same answers.
    d = own.r.framebuffer_to_design({400, 300}, 800, 600, ScaleMode::Fit);
    CHECK(d.x == doctest::Approx(160.0f));
    CHECK(d.y == doctest::Approx(90.0f));
    d = own.r.framebuffer_to_design({0, 75}, 800, 600, ScaleMode::Fit);
    CHECK(d.x == doctest::Approx(0.0f));
    CHECK(d.y == doctest::Approx(0.0f));
    d = own.r.framebuffer_to_design({800, 525}, 800, 600, ScaleMode::Fit);
    CHECK(d.x == doctest::Approx(320.0f));
    CHECK(d.y == doctest::Approx(180.0f));
    // A window of 1000x700: integer scaling is 6 x 160x90 = 960x540 at (20, 80), where the display's Fit would give 1000x562.5.
    d = own.r.framebuffer_to_design({20, 80}, 1000, 700,
                                    ScaleMode::Stretch);  // the display's mode is not read for the low picture
    CHECK(d.x == doctest::Approx(0.0f));
    CHECK(d.y == doctest::Approx(0.0f));
    d = own.r.framebuffer_to_design({980, 620}, 1000, 700, ScaleMode::Fit);
    CHECK(d.x == doctest::Approx(320.0f));
    CHECK(d.y == doctest::Approx(180.0f));
    const Vec2 fb = own.r.design_to_framebuffer({160, 90}, 1000, 700, ScaleMode::Fit);
    CHECK(fb.x == doctest::Approx(500.0f));
    CHECK(fb.y == doctest::Approx(350.0f));
    // Stretch scaling: the whole window is the design view.
    low.scaling = render::LowResScaling::Stretch;
    own.r.set_low_res(low);
    d = own.r.framebuffer_to_design({500, 350}, 1000, 700, ScaleMode::Fit);
    CHECK(d.x == doctest::Approx(160.0f));
    CHECK(d.y == doctest::Approx(90.0f));
    d = own.r.framebuffer_to_design({1000, 700}, 1000, 700, ScaleMode::Fit);
    CHECK(d.x == doctest::Approx(320.0f));
    CHECK(d.y == doctest::Approx(180.0f));
    // Off again: back to the display's scale mode.
    own.r.set_low_res(render::LowResSettings{});
    d = own.r.framebuffer_to_design({500, 350}, 1000, 700, ScaleMode::Stretch);
    CHECK(d.x == doctest::Approx(160.0f));
    CHECK(d.y == doctest::Approx(90.0f));
}

TEST_CASE("low resolution: the camera queries map the pointer through the picture placed inside the design image (hud "
          "native)") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    World w;
    const Entity cam = make(w, "cam");
    w.add<Camera>(cam);
    own.frames(w, 1);
    const Vec3 probe{-60, 20, 0};
    const Vec2 viewOfProbe = own.r.world_to_screen(probe);  // lowRes off: the view is the design image
    CHECK(own.r.design_to_view({10, 20}).value() == Vec2{10, 20});
    CHECK(own.r.view_to_design({10, 20}) == Vec2{10, 20});

    render::LowResSettings low;
    low.enabled = true;
    low.width = 160;
    low.height =
        120;  // 4:3 in a 16:9 design: integer scaling is 1 x 160x120 at (80, 30), bars left and right and above and below
    low.scaling = render::LowResScaling::Integer;
    low.hud = render::LowResHud::Native;
    own.r.set_low_res(low);
    own.r.set_upscale_stage(true);
    own.frames(w, 1);

    // The corners and the centre of the picture are the corners and the centre of the view.
    auto view = own.r.design_to_view({80, 30});
    REQUIRE(view.has_value());
    CHECK(view->x == doctest::Approx(0.0f));
    CHECK(view->y == doctest::Approx(0.0f));
    view = own.r.design_to_view(
        {239.5f, 149.5f});  // the last pixel of the picture (its far edge, 240 x 150, belongs to the bar)
    REQUIRE(view.has_value());
    CHECK(view->x == doctest::Approx(319.0f));
    CHECK(view->y == doctest::Approx(179.25f));
    const Vec2 farCorner = own.r.view_to_design({320, 180});
    CHECK(farCorner.x == doctest::Approx(240.0f));
    CHECK(farCorner.y == doctest::Approx(150.0f));
    view = own.r.design_to_view({160, 90});
    REQUIRE(view.has_value());
    CHECK(view->x == doctest::Approx(160.0f));
    CHECK(view->y == doctest::Approx(90.0f));
    view = own.r.design_to_view({120, 60});  // a quarter of the way: 40 of 160 and 30 of 120
    REQUIRE(view.has_value());
    CHECK(view->x == doctest::Approx(80.0f));
    CHECK(view->y == doctest::Approx(45.0f));
    // A bar has no view.
    CHECK_FALSE(own.r.design_to_view({10, 90}).has_value());
    CHECK_FALSE(own.r.design_to_view({160, 10}).has_value());
    CHECK_FALSE(own.r.design_to_view({250, 90}).has_value());
    CHECK_FALSE(own.r.design_to_view({160, 150}).has_value());  // the far edge is not inside
    // The way back.
    const Vec2 back = own.r.view_to_design({80, 45});
    CHECK(back.x == doctest::Approx(120.0f));
    CHECK(back.y == doctest::Approx(60.0f));

    // A world point lands where the picture shows it: the view position of before, placed in the picture.
    const Vec2 shown = own.r.world_to_screen(probe);
    CHECK(shown.x == doctest::Approx(80.0f + viewOfProbe.x * 0.5f));
    CHECK(shown.y == doctest::Approx(30.0f + viewOfProbe.y * (120.0f / 180.0f)));
    // And the pointer there gives the world point back (z = 0 of the 2D view).
    const Vec3 world = own.r.screen_to_world(shown);
    CHECK(world.x == doctest::Approx(probe.x).epsilon(1e-3));
    CHECK(world.y == doctest::Approx(probe.y).epsilon(1e-3));
    const Vec2 again = own.r.world_to_screen(world);
    CHECK(again.x == doctest::Approx(shown.x).epsilon(1e-3));
    CHECK(again.y == doctest::Approx(shown.y).epsilon(1e-3));
    // The picture's centre is the world's origin; a bar extrapolates (the pointer left of the picture is left of the view).
    const Vec3 centre = own.r.screen_to_world({160, 90});
    CHECK(centre.x == doctest::Approx(0.0f).epsilon(1e-3));
    CHECK(centre.y == doctest::Approx(0.0f).epsilon(1e-3));
    CHECK(own.r.screen_to_world({20, 90}).x < own.r.screen_to_world({80, 90}).x);

    // The camera: on the picture, and none over a bar.
    CHECK(own.r.camera_at({160, 90}) == cam);
    CHECK(own.r.camera_at({10, 90}) == kNullEntity);
    CHECK(own.r.camera_at({160, 10}) == kNullEntity);

    // Fit: 240x180 at (40, 0): no bar above or below.
    low.scaling = render::LowResScaling::Fit;
    own.r.set_low_res(low);
    own.frames(w, 1);
    view = own.r.design_to_view({40, 0});
    REQUIRE(view.has_value());
    CHECK(view->x == doctest::Approx(0.0f));
    CHECK(view->y == doctest::Approx(0.0f));
    CHECK_FALSE(own.r.design_to_view({20, 90}).has_value());
    CHECK(own.r.camera_at({20, 90}) == kNullEntity);

    // hud "low": the picture is what the window shows, so the pointer is the view.
    low.hud = render::LowResHud::Low;
    own.r.set_low_res(low);
    own.frames(w, 1);
    CHECK(own.r.design_to_view({20, 90}).value() == Vec2{20, 90});
    CHECK(own.r.camera_at({20, 90}) == cam);
    // Stretch: the picture fills the design image, nothing to map.
    low.hud = render::LowResHud::Native;
    low.scaling = render::LowResScaling::Stretch;
    own.r.set_low_res(low);
    own.frames(w, 1);
    CHECK(own.r.design_to_view({20, 90}).value() == Vec2{20, 90});
    CHECK(own.r.view_to_design({20, 90}) == Vec2{20, 90});
    CHECK(own.r.camera_at({20, 90}) == cam);
    CHECK(own.r.world_to_screen(probe).x == doctest::Approx(viewOfProbe.x));
    // Off: the same.
    own.r.set_low_res(render::LowResSettings{});
    own.frames(w, 1);
    CHECK(own.r.world_to_screen(probe).y == doctest::Approx(viewOfProbe.y));
    CHECK(own.r.camera_at({20, 90}) == cam);
}

// Golden images of what the player sees (hud "native": the capture is the design-size picture with the low-resolution picture placed in it,
// the bars black), one per scaling, filter and pixel aspect.
TEST_CASE("low resolution: golden images of the placed picture") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    World w;
    w.add<Camera>(make(w, "cam")).clearColor = Color{0.05f, 0.1f, 0.2f, 1.0f};
    {
        Entity a = make(w, "red", {-60, 20, 0});
        auto& s = w.add<Shape2D>(a);
        s.size = {90, 50};
        s.color = Color{0.85f, 0.25f, 0.1f, 1.0f};
        Entity b = make(w, "yellow", {55, -25, 0});
        auto& t = w.add<Shape2D>(b);
        t.size = {44, 44};
        t.color = Color{0.95f, 0.85f, 0.2f, 1.0f};
    }
    put_text(w, "hud", {10, 10, 0}, RenderSpace::Screen);
    put_text(w, "world", {-40, -50, 0}, RenderSpace::World);
    struct Case {
        const char* name;
        int width, height;
        render::LowResScaling scaling;
        render::LowResFilter filter;
        float pixelAspect;
        render::LowResHud hud;
    };
    using S = render::LowResScaling;
    using F = render::LowResFilter;
    using H = render::LowResHud;
    for (const Case& c : {
             Case{"lowres_integer_nearest", 64, 48, S::Integer, F::Nearest, 0.0f, H::Native},
             Case{"lowres_stretch_sharp_bilinear", 50, 28, S::Stretch, F::SharpBilinear, 0.0f, H::Native},
             Case{"lowres_fit_pixel_aspect_linear", 128, 112, S::Fit, F::Linear, 8.0f / 7.0f, H::Native},
             Case{"lowres_hud_low", 80, 45, S::Integer, F::Nearest, 0.0f, H::Low},
         }) {
        INFO(c.name);
        render::LowResSettings low;
        low.enabled = true;
        low.width = c.width;
        low.height = c.height;
        low.scaling = c.scaling;
        low.filter = c.filter;
        low.pixelAspect = c.pixelAspect;
        low.hud = c.hud;
        own.r.set_low_res(low);
        own.r.set_upscale_stage(c.hud == H::Native);
        const Image img = own.draw(w);
        CHECK(img.width == (c.hud == H::Native ? 320 : c.width));
        CHECK(img.height == (c.hud == H::Native ? 180 : c.height));
        CHECK(expect_golden_edges(img, c.name).ok());
    }
}
