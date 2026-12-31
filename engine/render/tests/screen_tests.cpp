// M80.3: the display screens (include/fa/render/screen.h, src/screen.cpp, src/renderer_screen.cpp, shaders/screen.glsl). The settings (parse, serialise, errors)
// are pure; the passes run headless on the test GPU with a renderer of its own, the picture read from capture() and the passes from the output log.
#include "test_util.h"

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <string>
#include <vector>

#include "fa/render/screen.h"
#include "render_features.h"
#include "renderer_test_access.h"

using namespace fa;
using namespace fa::test;

namespace {

struct Own {
    Gfx& g;
    Renderer r;
    bool ok = false;
    std::string error;
    explicit Own(Gfx& gx) : g(gx) {
        RendererDesc d;
        d.designWidth = 320;
        d.designHeight = 180;
        d.headless = true;
        d.adoptContext = true;
        ok = r.init(d, g.gpu.environment(), &error);
    }
    ~Own() { r.shutdown(); }
    Own(const Own&) = delete;
    Own& operator=(const Own&) = delete;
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
};

// A flat bright picture: the camera's clear colour, nothing else (a screen's pattern is the only thing in it).
void flat_scene(World& w, float level) { w.add<Camera>(make(w, "cam")).clearColor = Color{level, level, level, 1.0f}; }

// A small 2D scene with colour: a clear colour, a red and a yellow box.
void shapes_scene(World& w) {
    w.add<Camera>(make(w, "cam")).clearColor = Color{0.05f, 0.1f, 0.2f, 1.0f};
    Entity a = make(w, "red", {-60, 20, 0});
    auto& s = w.add<Shape2D>(a);
    s.size = {90, 50};
    s.color = Color{0.85f, 0.25f, 0.1f, 1.0f};
    Entity b = make(w, "yellow", {55, -25, 0});
    auto& t = w.add<Shape2D>(b);
    t.size = {44, 44};
    t.color = Color{0.95f, 0.85f, 0.2f, 1.0f};
}

// A CRT with nothing but its scanlines: no mask, glow, bend or vignette.
render::ScreenSettings plain_crt(float scanlines) {
    render::ScreenSettings s;
    s.mode = render::ScreenMode::Crt;
    s.crt.scanlines = scanlines;
    s.crt.mask = render::CrtMask::None;
    s.crt.maskStrength = 0.0f;
    s.crt.curvature = 0.0f;
    s.crt.bloom = 0.0f;
    s.crt.vignette = 0.0f;
    s.crt.persistence = 0.0f;
    return s;
}

float lum(const Image& img, int x, int y) {
    const Color c = img.pixel(x, y);
    return 0.299f * c.r + 0.587f * c.g + 0.114f * c.b;
}

render::LowResSettings low_res(int w, int h, render::LowResHud hud) {
    render::LowResSettings low;
    low.enabled = true;
    low.width = w;
    low.height = h;
    low.scaling = render::LowResScaling::Integer;
    low.filter = render::LowResFilter::Nearest;
    low.hud = hud;
    return low;
}

}  // namespace

TEST_CASE("screen: the settings default to none, serialise every key and read partial objects") {
    const render::ScreenSettings def;
    CHECK(def.mode == render::ScreenMode::None);
    const Json j = render::screen_to_json(def);
    CHECK(j["mode"].get<std::string>() == "none");
    CHECK(j.contains("crt"));
    CHECK(j.contains("lcd"));
    CHECK(j.contains("composite"));
    CHECK(j.contains("vhs"));
    // The round trip of every key.
    auto back = render::parse_screen_settings(j, "x", render::ScreenSettings{});
    REQUIRE(back);
    CHECK(back.value() == def);

    auto crt =
        render::parse_screen_settings(Json::parse(R"({"mode":"crt","crt":{"scanlines":0.8,"mask":"slot"}})"), "p", def);
    REQUIRE(crt);
    CHECK(crt.value().mode == render::ScreenMode::Crt);
    CHECK(crt.value().crt.scanlines == doctest::Approx(0.8f));
    CHECK(crt.value().crt.mask == render::CrtMask::Slot);
    CHECK(crt.value().crt.curvature == doctest::Approx(def.crt.curvature));  // a key that is not named keeps its value
    auto again = render::parse_screen_settings(render::screen_to_json(crt.value()), "p", def);
    REQUIRE(again);
    CHECK(again.value() == crt.value());

    auto lcd = render::parse_screen_settings(
        Json::parse(R"({"mode":"lcd","lcd":{"gridStrength":0.5,"ghosting":0.4,"tint":[0.6,0.8,0.5]}})"), "p", def);
    REQUIRE(lcd);
    CHECK(lcd.value().lcd.tint[1] == doctest::Approx(0.8f));
    auto comp =
        render::parse_screen_settings(Json::parse(R"({"mode":"composite","composite":{"standard":"pal"}})"), "p", def);
    REQUIRE(comp);
    CHECK(comp.value().composite.standard == render::CompositeStandard::Pal);
    auto vhs = render::parse_screen_settings(Json::parse(R"({"mode":"vhs","vhs":{"tracking":1}})"), "p", def);
    REQUIRE(vhs);
    CHECK(vhs.value().vhs.tracking == doctest::Approx(1.0f));

    CHECK(render::screen_persistence(plain_crt(0.5f)) == doctest::Approx(0.0f));
    render::ScreenSettings glow = plain_crt(0.5f);
    glow.crt.persistence = 1.0f;
    CHECK(render::screen_persistence(glow) == doctest::Approx(render::kScreenMaxPersistence));
}

TEST_CASE("screen: errors name the place, the valid values and a suggestion") {
    const render::ScreenSettings def;
    auto bad_mode =
        render::parse_screen_settings(Json::parse(R"({"mode":"cart"})"), "factoria.json#/render/screen", def);
    REQUIRE_FALSE(bad_mode);
    CHECK(bad_mode.error().message.find("factoria.json#/render/screen/mode") != std::string::npos);
    CHECK(bad_mode.error().message.find("crt") != std::string::npos);
    CHECK(bad_mode.error().hint.find("crt") != std::string::npos);  // did you mean

    auto bad_range = render::parse_screen_settings(Json::parse(R"({"mode":"crt","crt":{"scanlines":2}})"), "w", def);
    REQUIRE_FALSE(bad_range);
    CHECK(bad_range.error().message.find("w/crt/scanlines") != std::string::npos);
    CHECK(bad_range.error().message.find("0") != std::string::npos);

    auto bad_key = render::parse_screen_settings(Json::parse(R"({"mode":"crt","crt":{"scanline":0.5}})"), "w", def);
    REQUIRE_FALSE(bad_key);
    CHECK(bad_key.error().message.find("w/crt/scanline") != std::string::npos);
    CHECK((bad_key.error().message + bad_key.error().hint).find("scanlines") != std::string::npos);

    auto bad_mask = render::parse_screen_settings(Json::parse(R"({"crt":{"mask":"apperture"}})"), "w", def);
    REQUIRE_FALSE(bad_mask);
    CHECK((bad_mask.error().message + bad_mask.error().hint).find("aperture") != std::string::npos);

    auto bad_tint = render::parse_screen_settings(Json::parse(R"({"lcd":{"tint":[1,1]}})"), "w", def);
    REQUIRE_FALSE(bad_tint);
    CHECK(bad_tint.error().message.find("w/lcd/tint") != std::string::npos);

    auto bad_type = render::parse_screen_settings(Json::parse(R"({"vhs":{"noise":"loud"}})"), "w", def);
    REQUIRE_FALSE(bad_type);
    CHECK(bad_type.error().message.find("w/vhs/noise") != std::string::npos);
}

TEST_CASE("screen: the layout follows the source pixels with low resolution and the output pixels without") {
    // Without low resolution: a few output pixels per cell, the picture is the whole image, no scale.
    const render::ScreenLayout out = render::screen_layout(render::ScreenMode::Crt, nullptr, false, 320, 180, 320, 180);
    CHECK(out.scale == 1);
    CHECK(out.outW == 320);
    CHECK(out.snap == false);
    CHECK(out.grid[1] == doctest::Approx(90.0f));
    // 64x36 placed whole in 320x180: one cell per source row, placed (the HUD already drawn over it).
    render::LowResSettings low = low_res(64, 36, render::LowResHud::Native);
    const render::ScreenLayout placed = render::screen_layout(render::ScreenMode::Crt, &low, true, 64, 36, 320, 180);
    CHECK(placed.grid[1] == doctest::Approx(36.0f));
    CHECK(placed.scale == 1);
    CHECK(placed.snap == false);
    // The same picture on its own: it sits in the image where the scaling rule puts it, and reads snap to the centre of a row.
    const render::ScreenLayout own = render::screen_layout(render::ScreenMode::Crt, &low, false, 64, 36, 320, 180);
    CHECK(own.snap == true);
    CHECK(own.grid[0] == doctest::Approx(64.0f));
    // A picture whose rows cover fewer than kScreenMinRowPixels output rows makes the pass bigger, whole multiples only, and capped.
    CHECK(render::screen_scale(144, 144, 320, 180) == render::kScreenMinRowPixels);
    CHECK(render::screen_scale(36, 180, 320, 180) == 1);
    CHECK(render::screen_scale(1, 1, 3000, 1500) * 3000 <= render::kScreenMaxSide);
    CHECK(render::screen_scale(0, 0, 320, 180) == 1);
}

TEST_CASE("screen: render.supports has a row for every mode") {
    for (const char* n : {"screen.crt", "screen.lcd", "screen.composite", "screen.vhs", "screen.text"}) {
        INFO(n);
        CHECK(render::find_feature(n) >= 0);
    }
    CHECK(render::screen_feature_name(render::ScreenMode::Crt) == "screen.crt");
    CHECK(render::screen_feature_name(render::ScreenMode::Vhs) == "screen.vhs");
    CHECK(render::screen_feature_name(render::ScreenMode::None).empty());
}

TEST_CASE("screen: mode none draws no pass and the picture is the one without a screen") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    World w;
    shapes_scene(w);
    const Image base = own.draw(w);
    CHECK(RendererTestAccess::output_passes(own.r).empty());
    own.r.set_screen(render::ScreenSettings{});
    const Image none = own.draw(w);
    CHECK(none.width == base.width);
    CHECK(none.rgba == base.rgba);
    CHECK(RendererTestAccess::output_passes(own.r).empty());
    // On: one pass, then off again: no pass.
    own.r.set_screen(plain_crt(0.5f));
    own.draw(w);
    CHECK(RendererTestAccess::output_passes(own.r) == std::vector<std::string>{"screen"});
    own.r.set_screen(render::ScreenSettings{});
    const Image off = own.draw(w);
    CHECK(RendererTestAccess::output_passes(own.r).empty());
    CHECK(off.rgba == base.rgba);
}

TEST_CASE("screen: scanlines follow the rows of the low-resolution picture") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    World w;
    flat_scene(w, 0.6f);
    // 64x36 shown by 5: a row of the source is five output rows, the middle one (y = 5 r + 2) is the beam.
    for (const render::LowResHud hud : {render::LowResHud::Native, render::LowResHud::Low}) {
        const char* what = hud == render::LowResHud::Native ? "hud native (the picture is placed by the upscale stage)"
                                                            : "hud low (the screen places it)";
        INFO(what);
        own.r.set_low_res(low_res(64, 36, hud));
        own.r.set_upscale_stage(hud == render::LowResHud::Native);
        own.r.set_screen(plain_crt(1.0f));
        const Image img = own.draw(w);
        REQUIRE(img.width == 320);
        REQUIRE(img.height == 180);
        for (int row : {3, 10, 20}) {
            const float centre = lum(img, 160, row * 5 + 2);
            const float edge = lum(img, 160, row * 5);
            CHECK(centre > 0.3f);
            CHECK(centre > edge * 1.5f);
            // The pattern repeats every source row.
            CHECK(centre == doctest::Approx(lum(img, 160, (row + 1) * 5 + 2)).epsilon(0.02));
        }
        // Without scanlines the picture is flat.
        own.r.set_screen(plain_crt(0.0f));
        const Image flat = own.draw(w);
        CHECK(lum(flat, 160, 12) == doctest::Approx(lum(flat, 160, 10)).epsilon(0.02));
    }
}

TEST_CASE("screen: an LCD draws its pixel grid and a bent CRT is black outside the tube") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    World w;
    flat_scene(w, 0.7f);
    render::ScreenSettings lcd;
    lcd.mode = render::ScreenMode::Lcd;
    lcd.lcd.gridStrength = 1.0f;
    own.r.set_screen(lcd);
    const Image grid = own.draw(w);
    // Across a whole row the three phases of a 3 pixel cell are not alike: the gap between cells is darker.
    float phase[3] = {0, 0, 0};
    for (int x = 30; x < 290; ++x) phase[x % 3] += lum(grid, x, 91);
    const float hi = std::max({phase[0], phase[1], phase[2]}), lo = std::min({phase[0], phase[1], phase[2]});
    CHECK(lo < hi * 0.8f);
    lcd.lcd.gridStrength = 0.0f;
    own.r.set_screen(lcd);
    const Image none = own.draw(w);
    float flat[3] = {0, 0, 0};
    for (int x = 30; x < 290; ++x) flat[x % 3] += lum(none, x, 91);
    CHECK(std::min({flat[0], flat[1], flat[2]}) > std::max({flat[0], flat[1], flat[2]}) * 0.98f);

    render::ScreenSettings crt = plain_crt(0.0f);
    crt.crt.curvature = 1.0f;
    own.r.set_screen(crt);
    const Image bent = own.draw(w);
    CHECK(lum(bent, 0, 0) < 0.02f);
    CHECK(lum(bent, 319, 179) < 0.02f);
    CHECK(lum(bent, 160, 90) > 0.4f);
}

TEST_CASE("screen: the colour filter runs at the end of the screen pass, on what the screen shows") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    World w;
    shapes_scene(w);
    PostProcess& p = w.add<PostProcess>(w.find("cam"));
    p.colorFilterEnabled = true;
    p.colorFilterMode = ColorFilter::Greyscale;
    // A strong phosphor mask tints the pixels red, green and blue: a filter that ran BEFORE the screen would leave that colour in.
    render::ScreenSettings crt = plain_crt(0.0f);
    crt.crt.mask = render::CrtMask::Aperture;
    crt.crt.maskStrength = 1.0f;
    own.r.set_low_res(low_res(64, 36, render::LowResHud::Native));
    own.r.set_upscale_stage(true);
    own.r.set_screen(crt);
    const Image img = own.draw(w);
    const std::vector<std::string> passes = RendererTestAccess::output_passes(own.r);
    REQUIRE_FALSE(passes.empty());
    CHECK(passes.back() == "screen");
    CHECK(std::count(passes.begin(), passes.end(), std::string("output-color-filter")) == 0);
    int grey = 0, total = 0;
    for (int y = 70; y < 110; ++y)
        for (int x = 70; x < 130; ++x) {
            const Color c = img.pixel(x, y);
            ++total;
            if (std::fabs(c.r - c.g) < 0.02f && std::fabs(c.g - c.b) < 0.02f) ++grey;
        }
    CHECK(grey == total);
    // The same scene without the filter keeps its colour (the test above is not grey by accident).
    own.r.set_screen(crt);
    p.colorFilterEnabled = false;
    const Image colour = own.draw(w);
    int tinted = 0;
    for (int y = 70; y < 110; ++y)
        for (int x = 70; x < 130; ++x)
            if (std::fabs(colour.pixel(x, y).r - colour.pixel(x, y).b) > 0.1f) ++tinted;
    CHECK(tinted > 100);
}

TEST_CASE("screen: persistence keeps the last frame and two runs of the same frames agree") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    World w;
    flat_scene(w, 0.9f);
    Camera& cam = *w.get<Camera>(w.find("cam"));
    auto two_frames = [&](render::ScreenSettings s) {
        own.r.set_screen(render::ScreenSettings{});  // starts the history over
        own.r.set_screen(s);
        cam.clearColor = Color{0.9f, 0.9f, 0.9f, 1.0f};
        own.draw(w);
        cam.clearColor = Color{0.0f, 0.0f, 0.0f, 1.0f};
        return own.draw(w);
    };
    render::ScreenSettings crt = plain_crt(0.0f);
    crt.crt.persistence = 0.5f;
    const Image a = two_frames(crt);
    const Image b = two_frames(crt);
    CHECK(a.rgba == b.rgba);        // the same frames, the same picture
    CHECK(lum(a, 160, 90) > 0.3f);  // the light of the first frame is still there
    CHECK(own.r.still_work().history == render::still_frames(0.5) + 1);
    crt.crt.persistence = 0.0f;
    const Image none = two_frames(crt);
    CHECK(lum(none, 160, 90) < 0.02f);  // without persistence the second frame is black
    CHECK(own.r.still_work().frames() == 0);
    // An LCD ghosts too.
    render::ScreenSettings lcd;
    lcd.mode = render::ScreenMode::Lcd;
    lcd.lcd.gridStrength = 0.0f;
    lcd.lcd.ghosting = 0.5f;
    const Image ghost = two_frames(lcd);
    CHECK(lum(ghost, 160, 90) > 0.4f);
    lcd.lcd.ghosting = 0.0f;
    CHECK(lum(two_frames(lcd), 160, 90) < 0.15f);  // black with the little light a backlight leaks
    // The history is allocated only while a mode keeps one: the passes of a frame say it.
    own.r.set_screen(plain_crt(0.5f));
    own.draw(w);
    CHECK(RendererTestAccess::output_passes(own.r) == std::vector<std::string>{"screen"});
    crt.crt.persistence = 0.5f;
    own.r.set_screen(crt);
    own.draw(w);
    CHECK(RendererTestAccess::output_passes(own.r) == std::vector<std::string>{"screen-history", "screen"});
}

TEST_CASE("screen: persistence leaves no ghost of the other point of view after a cut (M164.1)") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    World w;
    flat_scene(w, 0.9f);
    Camera& cam = *w.get<Camera>(w.find("cam"));
    render::ScreenSettings crt = plain_crt(0.0f);
    crt.crt.persistence = 0.5f;
    own.r.set_screen(crt);
    own.draw(w);
    cam.clearColor = Color{0.0f, 0.0f, 0.0f, 1.0f};
    own.r.set_view(ViewCamera{});
    CHECK(lum(own.draw(w), 160, 90) < 0.02f);  // the game's bright frame is not in it
    cam.clearColor = Color{0.9f, 0.9f, 0.9f, 1.0f};
    own.draw(w);  // bright in the view's own history
    cam.clearColor = Color{0.0f, 0.0f, 0.0f, 1.0f};
    own.r.set_view(std::nullopt);
    CHECK(lum(own.draw(w), 160, 90) < 0.02f);  // nor the view's in the game's
}

TEST_CASE("screen: the pointer maps onto the low-resolution picture the screen placed") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    World w;
    flat_scene(w, 0.5f);
    // 160x144 integer scaled in 320x180: a 160x144 picture in the middle with bars around it.
    own.r.set_low_res(low_res(160, 144, render::LowResHud::Low));
    own.r.set_screen(plain_crt(0.5f));
    own.draw(w);
    const Vec2 d = own.r.framebuffer_to_design({160, 90}, 320, 180, ScaleMode::Fit);
    CHECK(d.x == doctest::Approx(160.0f).epsilon(0.02));
    CHECK(d.y == doctest::Approx(90.0f).epsilon(0.02));
    // The corner of the picture (not of the window) is the design origin.
    const Vec2 corner = own.r.framebuffer_to_design({80, 18}, 320, 180, ScaleMode::Fit);
    CHECK(std::fabs(corner.x) < 2.0f);
    CHECK(std::fabs(corner.y) < 2.0f);
}

TEST_CASE("screen: golden images of each mode") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    World w;
    shapes_scene(w);
    {
        render::ScreenSettings s;
        s.mode = render::ScreenMode::Crt;
        own.r.set_screen(s);
        CHECK(expect_golden_edges(own.draw(w), "screen_crt").ok());
    }
    {
        render::ScreenSettings s;
        s.mode = render::ScreenMode::Lcd;
        s.lcd.tint = {0.75f, 0.9f, 0.55f};
        own.r.set_screen(s);
        CHECK(expect_golden_edges(own.draw(w), "screen_lcd").ok());
    }
    {
        render::ScreenSettings s;
        s.mode = render::ScreenMode::Composite;
        own.r.set_screen(s);
        CHECK(expect_golden_edges(own.draw(w), "screen_composite").ok());
    }
    {
        render::ScreenSettings s;
        s.mode = render::ScreenMode::Vhs;
        own.r.set_screen(s);
        CHECK(expect_golden_edges(own.draw(w), "screen_vhs").ok());
    }
    {
        // The scanlines follow the 160x144 picture, not the window.
        render::ScreenSettings s;
        s.mode = render::ScreenMode::Crt;
        own.r.set_low_res(low_res(160, 144, render::LowResHud::Low));
        own.r.set_screen(s);
        CHECK(expect_golden_edges(own.draw(w), "screen_crt_lowres").ok());
    }
}

TEST_CASE("low resolution: turning it off and setting the scale in one update makes the images once") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    World w;
    shapes_scene(w);
    own.r.set_low_res(low_res(64, 36, render::LowResHud::Low));
    own.draw(w);
    CHECK(own.r.render_width() == 64);
    // Without the pair each call remakes the images: off (at the scale asked before), then the new scale.
    int builds = RendererTestAccess::target_builds(own.r);
    own.r.set_low_res(render::LowResSettings{});
    own.r.set_render_scale(0.5f, 0.5f);
    CHECK(RendererTestAccess::target_builds(own.r) == builds + 2);
    CHECK(own.r.render_width() == 160);
    // Back on, then both together: one rebuild, and the size is the new scale's.
    own.r.set_low_res(low_res(64, 36, render::LowResHud::Low));
    own.draw(w);
    builds = RendererTestAccess::target_builds(own.r);
    own.r.begin_resolution_update();
    own.r.set_low_res(render::LowResSettings{});
    own.r.set_render_scale(0.75f, 0.75f);
    CHECK(RendererTestAccess::target_builds(own.r) == builds);  // nothing is made inside the pair
    own.r.end_resolution_update();
    CHECK(RendererTestAccess::target_builds(own.r) == builds + 1);
    CHECK(own.r.render_width() == 240);
    CHECK(own.r.render_height() == 135);
    own.draw(w);
    // A pair that changes nothing makes nothing, and the pairs nest.
    builds = RendererTestAccess::target_builds(own.r);
    own.r.begin_resolution_update();
    own.r.begin_resolution_update();
    own.r.set_low_res(render::LowResSettings{});
    own.r.set_render_scale(0.75f, 0.75f);
    own.r.end_resolution_update();
    own.r.end_resolution_update();
    CHECK(RendererTestAccess::target_builds(own.r) == builds);
    // Two changes of the size in one pair are one rebuild at the last one.
    own.r.begin_resolution_update();
    own.r.set_render_scale(0.5f, 0.5f);
    own.r.set_render_scale(1.0f, 1.0f);
    own.r.end_resolution_update();
    CHECK(RendererTestAccess::target_builds(own.r) == builds + 1);
    CHECK(own.r.render_width() == 320);
}

TEST_CASE("screen: a step of the dynamic resolution keeps the screen's image and a resize makes it again") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    World w;
    shapes_scene(w);
    render::ScreenSettings s = plain_crt(0.5f);
    s.crt.persistence = 0.5f;  // the history images exist
    own.r.set_screen(s);
    own.r.set_render_scale(1.0f, 1.0f);
    const Image first = own.draw(w);
    const std::uint64_t image = RendererTestAccess::screen_image_id(own.r);
    REQUIRE(image != 0);
    // Only the dynamic part moved (the base scale is the same): the screen's image follows the design size, so it stays; the picture it reads
    // is drawn at another size, so the history is made again.
    own.r.set_render_scale(0.5f, 1.0f);
    CHECK(own.r.render_width() == 160);
    CHECK(RendererTestAccess::screen_image_id(own.r) == image);
    const Image step = own.draw(w);
    CHECK(RendererTestAccess::screen_image_id(own.r) == image);
    CHECK_FALSE(RendererTestAccess::output_passes(own.r).empty());
    CHECK(step.width == first.width);
    CHECK(step.height == first.height);
    // A change of the player's scale (another base) and a resize are not dynamic steps: the image is made again.
    own.r.set_render_scale(0.75f, 0.75f);
    CHECK(RendererTestAccess::screen_image_id(own.r) == 0);
    own.draw(w);
    REQUIRE(RendererTestAccess::screen_image_id(own.r) != 0);
    own.r.set_target_size(400, 225);
    CHECK(RendererTestAccess::screen_image_id(own.r) == 0);
    own.draw(w);
    CHECK(RendererTestAccess::screen_image_id(own.r) != 0);
}

TEST_CASE("screen: images that fail between update and the render leave the picture with its colour filter") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    // The colour filter of a scene with and without a final pass of the stack (a vignette is one: the picture then goes through the filter image
    // and the filter has to go to another), at the render size and through the upscale stage (the output size).
    struct Case {
        const char* name;
        bool finalPass, lowNative;
    };
    for (const Case c :
         {Case{"filter only", false, false}, Case{"final pass", true, false}, Case{"upscale stage", false, true}}) {
        INFO(c.name);
        World w;
        shapes_scene(w);
        PostProcess& p = w.add<PostProcess>(w.find("cam"));
        p.colorFilterEnabled = true;
        p.colorFilterMode = ColorFilter::Greyscale;
        if (c.finalPass) {
            p.vignetteEnabled = true;
            p.vignetteIntensity = 0.1f;
        }
        own.r.set_low_res(c.lowNative ? low_res(64, 36, render::LowResHud::Native) : render::LowResSettings{});
        own.r.set_upscale_stage(c.lowNative);
        // The reference: the same frame with no screen at all.
        own.r.set_screen(render::ScreenSettings{});
        const Image plain = own.draw(w);
        auto coloured = [](const Image& img) {
            int n = 0;
            for (int y = 0; y < img.height; ++y)
                for (int x = 0; x < img.width; ++x) {
                    const Color px = img.pixel(x, y);
                    if (std::fabs(px.r - px.g) > 0.02f || std::fabs(px.g - px.b) > 0.02f) ++n;
                }
            return n;
        };
        REQUIRE(coloured(plain) == 0);
        // The screen's images are made by update() and fail when the frame is drawn.
        RendererTestAccess::screen_fail_prepare(own.r, true);
        own.r.set_screen(plain_crt(0.5f));
        const Image failed = own.draw(w);
        const std::vector<std::string> passes = RendererTestAccess::output_passes(own.r);
        CHECK(std::count(passes.begin(), passes.end(), std::string("screen")) == 0);  // no screen pass
        CHECK(coloured(failed) == 0);  // the colour filter still ran, once
        int bright = 0;
        for (int y = 0; y < failed.height; ++y)
            for (int x = 0; x < failed.width; ++x) bright += lum(failed, x, y) > 0.3f ? 1 : 0;
        CHECK(bright > 500);  // and the picture is there
        // Said once and off until the next set_screen: the frame after is the plain one.
        CHECK(coloured(own.draw(w)) == 0);
        RendererTestAccess::screen_fail_prepare(own.r, false);
        own.r.set_screen(plain_crt(0.5f));
        own.draw(w);
        const std::vector<std::string> again = RendererTestAccess::output_passes(own.r);
        CHECK(std::count(again.begin(), again.end(), std::string("screen")) == 1);
    }
    own.r.set_upscale_stage(false);
    own.r.set_low_res(render::LowResSettings{});
}
