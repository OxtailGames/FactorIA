// SpriteFx on Text and on UI (M105, docs/shaders/SHADERS_SPRITES.md, "Text and UI"), and the polish of the shader of the
// effects: hue shift, wind phase, clock precision, outline rings. Pixel checks use regions and tolerances: they must hold on
// every backend, not only on Metal.
#include "test_util.h"

#include <algorithm>
#include <cmath>
#include <memory>
#include <mutex>
#include <string>
#include <vector>

#include "fa/core/image.h"
#include "fa/core/log.h"
#include "render_internal.h"
#include "renderer_test_access.h"
#include "sprite_fx.h"

using namespace fa;
using namespace fa::test;

TEST_CASE("sprite fx scene wind: the lean and the sway follow the wind, a calm scene returns the effect itself") {
    SpriteFx fx;
    fx.windStrength = 1.0f;
    fx.windLean = 2.0f;
    SpriteFx store;
    CHECK(render::sprite_fx_in_wind(fx, WindField{}, {0, 0, 0}, false, store) == &fx);  // no wind: not even a copy

    SceneSettings ss;
    ss.wind = {8.0f, 0.0f, 0.0f};
    const WindField wind = scene_wind_field(ss, 0.0);
    const SpriteFx* windy = render::sprite_fx_in_wind(fx, wind, {0, 0, 0}, false, store);
    REQUIRE(windy == &store);
    CHECK(store.windLean == doctest::Approx(2.0f + 8.0f * render::kSpriteFxWindLeanPerMetre));
    CHECK(store.windStrength == doctest::Approx(1.0f + 8.0f * render::kSpriteFxWindSwayPerMetre));
    CHECK(fx.windLean == 2.0f);  // the component is never written

    // a wind to the left leans to the left, a wind along y only sways
    ss.wind = {-8.0f, 0.0f, 0.0f};
    render::sprite_fx_in_wind(fx, scene_wind_field(ss, 0.0), {0, 0, 0}, false, store);
    CHECK(store.windLean < 2.0f);
    ss.wind = {0.0f, 8.0f, 0.0f};
    render::sprite_fx_in_wind(fx, scene_wind_field(ss, 0.0), {0, 0, 0}, false, store);
    CHECK(store.windLean == doctest::Approx(2.0f));
    CHECK(store.windStrength > 1.0f);

    // sceneWind scales it and 0 turns it off
    ss.wind = {8.0f, 0.0f, 0.0f};
    fx.sceneWind = 0.5f;
    render::sprite_fx_in_wind(fx, scene_wind_field(ss, 0.0), {0, 0, 0}, false, store);
    CHECK(store.windLean == doctest::Approx(2.0f + 4.0f * render::kSpriteFxWindLeanPerMetre));
    fx.sceneWind = 0.0f;
    CHECK(render::sprite_fx_in_wind(fx, scene_wind_field(ss, 0.0), {0, 0, 0}, false, store) == &fx);

    // reduce motion keeps the steady lean but drops the gusts: the same at every place and time
    fx.sceneWind = 1.0f;
    ss.windGust = 1.0f;
    ss.windGustFrequency = 1.0f;
    SpriteFx a, b;
    render::sprite_fx_in_wind(fx, scene_wind_field(ss, 0.0), {0, 0, 0}, true, a);
    render::sprite_fx_in_wind(fx, scene_wind_field(ss, 4.7), {900, 300, 0}, true, b);
    CHECK(a.windLean == b.windLean);
    CHECK(a.windStrength == b.windStrength);
    bool differs = false;
    for (int i = 0; i < 20 && !differs; ++i) {
        render::sprite_fx_in_wind(fx, scene_wind_field(ss, double(i) * 0.9), {0, 0, 0}, false, a);
        differs = a.windLean != store.windLean;
    }
    CHECK(differs);
}

namespace {

void camera(World& w, bool reduceMotion = false, double time = 0.0) {
    w.add<Camera>(make(w, "cam")).clearColor = Color::black();
    w.feel().reduceMotionSetting = reduceMotion;
    w.advance_clock(time);
}

// A screen-space Text with its top-left corner at pixel (x, y) of the 320x180 target.
Entity put_text(World& w, const std::string& s, float x, float y, float size, bool worldSpace = false) {
    Entity e = make(w, "text", {x, y, 0});
    Text& t = w.add<Text>(e);
    t.text = s;
    t.fontSize = size;
    t.pivot = {0, 1};
    t.space = worldSpace ? RenderSpace::World : RenderSpace::Screen;
    return e;
}

struct Box {
    int x0 = 1 << 20, y0 = 1 << 20, x1 = -1, y1 = -1;
    int n = 0;
    bool any() const { return n > 0; }
};
// The box and number of the pixels of the region that are not black.
Box lit_box(const Image& img, int rx0 = 0, int ry0 = 0, int rx1 = 320, int ry1 = 180) {
    Box b;
    for (int y = ry0; y < std::min(ry1, img.height); ++y)
        for (int x = rx0; x < std::min(rx1, img.width); ++x) {
            const Color c = img.pixel(x, y);
            if (c.r + c.g + c.b <= 0.15f) continue;
            b.x0 = std::min(b.x0, x);
            b.y0 = std::min(b.y0, y);
            b.x1 = std::max(b.x1, x);
            b.y1 = std::max(b.y1, y);
            ++b.n;
        }
    return b;
}

int count_where(const Image& img, int rx0, int ry0, int rx1, int ry1, bool (*pred)(const Color&)) {
    int n = 0;
    for (int y = ry0; y < std::min(ry1, img.height); ++y)
        for (int x = rx0; x < std::min(rx1, img.width); ++x) n += pred(img.pixel(x, y)) ? 1 : 0;
    return n;
}
bool is_white(const Color& c) { return c.r > 0.85f && c.g > 0.85f && c.b > 0.85f; }
bool is_reddish(const Color& c) { return c.r > 0.5f && c.g < 0.3f && c.b < 0.3f; }
bool is_greenish(const Color& c) { return c.g > 0.5f && c.r < 0.3f && c.b < 0.3f; }
bool has_green(const Color& c) { return c.g > 0.25f; }

// The warnings of the log, counted by a substring.
struct ProblemLog {
    struct Lines {
        std::mutex mu;
        std::vector<std::string> lines;
    };
    std::shared_ptr<Lines> shared = std::make_shared<Lines>();
    int id;
    ProblemLog()
        : id(add_log_sink([l = shared](const LogEntry& e) {
              if (e.level < LogLevel::Warn) return;
              std::lock_guard<std::mutex> lk(l->mu);
              l->lines.push_back(e.message);
          })) {}
    ~ProblemLog() { remove_log_sink(id); }
    ProblemLog(const ProblemLog&) = delete;
    ProblemLog& operator=(const ProblemLog&) = delete;
    int count(const std::string& needle) const {
        std::lock_guard<std::mutex> lk(shared->mu);
        return int(std::count_if(shared->lines.begin(), shared->lines.end(),
                                 [&](const std::string& x) { return x.find(needle) != std::string::npos; }));
    }
};

// The glyph boxes of a render of a line of glyphs apart from each other: the runs of columns that have a lit pixel (x0, x1 inclusive).
std::vector<std::pair<int, int>> column_runs(const Image& img) {
    std::vector<std::pair<int, int>> runs;
    int start = -1;
    for (int x = 0; x <= img.width; ++x) {
        bool lit = false;
        if (x < img.width)
            for (int y = 0; y < img.height && !lit; ++y) {
                const Color c = img.pixel(x, y);
                lit = c.r + c.g + c.b > 0.15f;
            }
        if (lit && start < 0) start = x;
        if (!lit && start >= 0) {
            runs.emplace_back(start, x - 1);
            start = -1;
        }
    }
    return runs;
}

}  // namespace

TEST_CASE("SpriteFx on Text: an outline is drawn around the glyphs and stays inside its width") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const auto render = [&](bool outline) {
        World w;
        camera(w);
        const Entity e = put_text(w, "Hi", 100, 60, 40);
        if (outline) {
            SpriteFx& fx = w.add<SpriteFx>(e);
            fx.outlineWidth = 4.0f;
            fx.outlineColor = Color{1, 0, 0, 1};
        }
        return g.render(w);
    };
    const Image plain = render(false), outlined = render(true);
    const Box p = lit_box(plain), o = lit_box(outlined);
    REQUIRE(p.any());
    CHECK(o.n > p.n + 100);  // the ring adds pixels
    CHECK(count_where(outlined, 0, 0, 320, 180, is_reddish) > 100);
    // Nothing further than the width (and a texel of filtering) from the plain glyphs: the quads of a glyph grow by their margin and
    // the outline reads only the frame of its own glyph, so no neighbour of the atlas leaks in.
    CHECK(o.x0 >= p.x0 - 6);
    CHECK(o.y0 >= p.y0 - 6);
    CHECK(o.x1 <= p.x1 + 6);
    CHECK(o.y1 <= p.y1 + 6);
    CHECK(o.x0 <= p.x0 - 2);  // and it reaches the margin that was asked
    CHECK(o.y0 <= p.y0 - 2);
    // The letters themselves are still white inside.
    CHECK(count_where(outlined, 0, 0, 320, 180, is_white) > count_where(plain, 0, 0, 320, 180, is_white) * 8 / 10);
}

TEST_CASE("SpriteFx on Text: the outline of a glyph never covers the body of the glyph next to it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const auto render = [&](bool outline) {
        World w;
        camera(w);
        const Entity e = put_text(w, "HHHH", 40, 60, 36);
        if (outline) {
            SpriteFx& fx = w.add<SpriteFx>(e);
            fx.outlineWidth = 6.0f;  // wider than the gap between two letters
            fx.outlineColor = Color{1, 0, 0, 1};
        }
        return g.render(w);
    };
    const Image plain = render(false), outlined = render(true);
    int covered = 0, body = 0;
    for (int y = 0; y < 180; ++y)
        for (int x = 0; x < 320; ++x)
            if (is_white(plain.pixel(x, y))) {
                ++body;
                covered += is_white(outlined.pixel(x, y)) ? 0 : 1;
            }
    REQUIRE(body > 200);
    CHECK(covered * 50 < body);  // the glyphs are drawn over the layers under them: a few edge pixels at most
}

TEST_CASE("SpriteFx on Text: a hit flash colours the glyphs and keeps their shape") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const auto render = [&](float flash, bool world) {
        World w;
        camera(w);
        const Entity e = put_text(w, "Flash", 60, 60, 36, world);
        if (flash > 0.0f) {
            SpriteFx& fx = w.add<SpriteFx>(e);
            fx.flashAmount = flash;
            fx.flashColor = Color{1, 0, 0, 1};
        }
        return g.render(w);
    };
    for (const bool world : {false, true}) {
        const Image plain = render(0.0f, world), flashed = render(1.0f, world);
        const Box p = lit_box(plain), f = lit_box(flashed);
        REQUIRE(p.any());
        CHECK(std::abs(f.n - p.n) * 10 < p.n);
        CHECK(f.x0 == p.x0);
        CHECK(f.x1 == p.x1);
        CHECK(count_where(flashed, 0, 0, 320, 180, has_green) == 0);  // every pixel is red
        CHECK(count_where(flashed, 0, 0, 320, 180, is_reddish) > p.n / 3);
    }
}

TEST_CASE("SpriteFx on Text: the effects of the markup and the effects of the component combine") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    camera(w);
    RichTextStyle style;
    style.colors["good"] = Color{0.2f, 1.0f, 0.2f, 1.0f};
    g.renderer.set_rich_text_style(style);
    struct Reset {
        Renderer& r;
        ~Reset() { r.set_rich_text_style({}); }
    } reset{g.renderer};
    const Entity e = put_text(w, "[c:good]AB[/c]", 60, 60, 36);
    w.get<Text>(e)->markup = true;
    SpriteFx& fx = w.add<SpriteFx>(e);
    fx.outlineWidth = 3.0f;
    fx.outlineColor = Color{1, 0, 0, 1};
    const Image img = g.render(w);
    CHECK(count_where(img, 0, 0, 320, 180, is_greenish) > 100);  // the run colour is kept
    CHECK(count_where(img, 0, 0, 320, 180, is_reddish) > 50);    // and the outline is drawn
}

TEST_CASE("SpriteFx on Text: a gradient runs over each glyph, not over the whole line") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    camera(w);
    const Entity e = put_text(w, "HHHH", 40, 50, 40);
    SpriteFx& fx = w.add<SpriteFx>(e);
    fx.gradientAmount = 1.0f;
    fx.gradientAngle = 0.0f;  // along x
    fx.gradientColorA = Color{1, 0, 0, 1};
    fx.gradientColorB = Color{0, 0, 1, 1};
    const Image img = g.render(w);
    // The box of each H is a run of lit columns (the letters do not touch): read from the picture, so no font metric is assumed.
    const auto runs = column_runs(img);
    REQUIRE(runs.size() == 4);
    // Each H goes from red at its left stem to blue at its right stem: in every letter the left fifth is redder than blue and the
    // right fifth bluer than red. A gradient over the whole line would leave the last letter all blue.
    for (std::size_t i = 0; i < runs.size(); ++i) {
        CAPTURE(i);
        const int x0 = runs[i].first, x1 = runs[i].second, w5 = std::max(1, (x1 - x0 + 1) / 5);
        int leftRed = 0, leftBlue = 0, rightRed = 0, rightBlue = 0;
        for (int y = 0; y < img.height; ++y) {
            for (int x = x0; x < x0 + w5; ++x) {
                const Color c = img.pixel(x, y);
                leftRed += c.r > c.b + 0.2f, leftBlue += c.b > c.r + 0.2f;
            }
            for (int x = x1 - w5 + 1; x <= x1; ++x) {
                const Color c = img.pixel(x, y);
                rightRed += c.r > c.b + 0.2f, rightBlue += c.b > c.r + 0.2f;
            }
        }
        CHECK(leftRed > leftBlue);
        CHECK(rightBlue > rightRed);
    }
}

TEST_CASE("SpriteFx on Text: reduce motion removes the sway and the clock moves the others") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const auto render = [&](bool fxOn, bool reduce, double time) {
        World w;
        camera(w, reduce, time);
        const Entity e = put_text(w, "Wind", 100, 70, 40);
        if (fxOn) {
            SpriteFx& fx = w.add<SpriteFx>(e);
            fx.windStrength = 6.0f;
            fx.wobbleAmount = 3.0f;
        }
        return g.render(w);
    };
    const Image none = render(false, true, 0.3), reduced = render(true, true, 0.3);
    // No sway, no wobble. The effect quads are drawn grown by the effect margin, so a glyph edge may be resampled a little
    // differently (0.07 on GL/llvmpipe, 0 on Metal); a 6 px sway or a 3 px wobble moves whole stems, a difference near 1.
    CHECK(diff_images(none, reduced, 2.0f / 255.0f).maxError < 0.25);
    const Image a = render(true, false, 0.1), b = render(true, false, 0.55);
    CHECK(diff_images(a, b, 2.0f / 255.0f).meanError > 0.001);              // played: the glyphs move with the clock
    CHECK(diff_images(render(true, false, 0.1), a, 0.0f).maxError == 0.0);  // and the same time is the same frame
}

TEST_CASE("SpriteFx on Text: many Texts with different effects draw in the calls of Texts without") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const auto calls = [&](bool withFx) {
        World w;
        camera(w);
        for (int i = 0; i < 24; ++i) {
            const Entity e = put_text(w, "Score " + std::to_string(i), 10.0f + float(i % 3) * 100.0f,
                                      10.0f + float(i / 3) * 20.0f, 14);
            if (!withFx) continue;
            SpriteFx& fx = w.add<SpriteFx>(e);
            switch (i % 6) {
                case 0: fx.outlineWidth = 1.0f + float(i % 5); break;
                case 1: fx.flashAmount = 0.1f * float(i % 10); break;
                case 2: fx.shadowColor = Color{0, 0, 0, 0.8f}; break;
                case 3:
                    fx.gradientAmount = 1.0f;
                    fx.gradientAngle = float(i * 7);
                    break;
                case 4: fx.glowAmount = 1.0f; break;
                default:
                    fx.hueShift = float(i * 11);
                    fx.wobbleAmount = 1.0f;
                    break;
            }
        }
        const Image img = g.render(w);
        CHECK(lit_box(img).n > 200);
        return g.renderer.stats().drawCalls;
    };
    const int plain = calls(false), withFx = calls(true);
    CHECK(plain > 0);
    CHECK(withFx == plain);
}

TEST_CASE("SpriteFx on Text: a long text with an outline draws every glyph") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const auto render = [&](bool outline) {
        World w;
        camera(w);
        const Entity e =
            put_text(w, std::string(40, 'W') + "\n" + std::string(40, 'm') + "\n" + std::string(40, 'g'), 4, 4, 12);
        if (outline) {
            SpriteFx& fx = w.add<SpriteFx>(e);
            fx.outlineWidth = 1.0f;
            fx.outlineColor = Color{1, 0, 0, 1};
        }
        return g.render(w);
    };
    const Box p = lit_box(render(false)), o = lit_box(render(true));
    REQUIRE(p.any());
    CHECK(o.n > p.n);
    CHECK(o.x1 >= p.x1);
    CHECK(o.y1 >= p.y1);
}

TEST_CASE("SpriteFx on Text: a right-to-left run and a combining mark with an outline keep every glyph and its body") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    // Latin, Hebrew and a letter with a combining acute: whatever the built-in fonts have for them, the outline must only add a ring.
    const std::string s = "ab \xD7\xA9\xD7\x9C\xD7\x95\xD7\x9D e\xCC\x81 ab";
    const auto render = [&](bool outline) {
        World w;
        camera(w);
        const Entity e = put_text(w, s, 20, 60, 36);
        if (outline) {
            SpriteFx& fx = w.add<SpriteFx>(e);
            fx.outlineWidth = 3.0f;
            fx.outlineColor = Color{1, 0, 0, 1};
        }
        return g.render(w);
    };
    const Image plain = render(false), outlined = render(true);
    const Box p = lit_box(plain), o = lit_box(outlined);
    REQUIRE(p.any());
    CHECK(o.n > p.n);
    CHECK(count_where(outlined, 0, 0, 320, 180, is_reddish) > 50);
    CHECK(o.x0 >= p.x0 - 6);
    CHECK(o.x1 <= p.x1 + 6);
    CHECK(o.y0 >= p.y0 - 6);
    CHECK(o.y1 <= p.y1 + 6);
    int covered = 0, body = 0;
    for (int y = 0; y < 180; ++y)
        for (int x = 0; x < 320; ++x)
            if (is_white(plain.pixel(x, y))) {
                ++body;
                covered += is_white(outlined.pixel(x, y)) ? 0 : 1;
            }
    REQUIRE(body > 100);
    CHECK(covered * 20 < body);  // the bodies are drawn over the layers under them
}

TEST_CASE("SpriteFx on Text: a half revealed text with an outline draws neither layer of the glyphs not revealed yet") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const auto render = [&](int visible, bool outline) {
        World w;
        camera(w);
        const Entity e = put_text(w, "HHHHHH", 20, 50, 36);
        w.get<Text>(e)->visibleCharacters = visible;
        if (outline) {
            SpriteFx& fx = w.add<SpriteFx>(e);
            fx.outlineWidth = 2.0f;
            fx.outlineColor = Color{1, 0, 0, 1};
        }
        return g.render(w);
    };
    const auto runs = column_runs(render(-1, false));
    REQUIRE(runs.size() == 6);
    const Image half = render(3, true);
    // The first three letters have their body and their ring...
    CHECK(count_where(half, runs[0].first, 0, runs[2].second + 1, 180, is_white) > 100);
    CHECK(count_where(half, runs[0].first - 3, 0, runs[2].second + 4, 180, is_reddish) > 50);
    // ... and from the fourth letter on nothing is lit: not its body, not its ring.
    CHECK(lit_box(half, runs[3].first + 1, 0, 320, 180).n == 0);
}

// ---- UI ----

TEST_CASE("SpriteFx on UI: a box and its label take the effect, a child does not inherit it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const auto render = [&](bool fxOn, bool onParent) {
        World w;
        camera(w);
        const Entity b = make(w, "btn", {10, 30, 0});
        Button& btn = w.add<Button>(b);
        btn.size = {140, 50};
        btn.pivot = {0, 1};
        btn.color = Color{0.1f, 0.3f, 0.8f, 1};
        btn.text = "HHHH";
        btn.fontSize = 24;
        const Entity other = make(w, "panel", {170, 30, 0});
        Panel& panel = w.add<Panel>(other);
        panel.size = {100, 50};
        panel.pivot = {0, 1};
        panel.color = Color{0.1f, 0.3f, 0.8f, 1};
        if (fxOn) {
            SpriteFx& fx = w.add<SpriteFx>(onParent ? other : b);
            fx.flashAmount = 1.0f;
            fx.flashColor = Color{1, 0, 0, 1};
        }
        if (fxOn && onParent) {
            // a child of the flashed panel: its own look is kept
            const Entity c = make(w, "child", {10, 10, 0});  // relative to the panel
            w.set_parent(c, other);
            Panel& cp = w.add<Panel>(c);
            cp.size = {20, 20};
            cp.pivot = {0, 1};
            cp.color = Color{0.1f, 0.8f, 0.1f, 1};
        }
        return g.render(w);
    };
    const Image plain = render(false, false), onButton = render(true, false), onPanel = render(true, true);
    // The button: its box is red now, the panel next to it is untouched.
    const auto is_blue = [](const Color& c) { return c.b > 0.6f && c.r < 0.3f; };
    CHECK(count_where(plain, 20, 10, 150, 60, is_blue) > 1000);
    CHECK(count_where(onButton, 20, 10, 150, 60, is_blue) == 0);
    CHECK(count_where(onButton, 20, 10, 150, 60, is_reddish) > 1000);
    CHECK(count_where(onButton, 180, 10, 270, 60, is_blue) > 1000);
    CHECK(count_where(onButton, 0, 0, 160, 180, has_green) == 0);  // the label is flashed too: no white left in it
    // The flashed panel is red, the child on it keeps its green.
    CHECK(count_where(onPanel, 170, 10, 270, 60, is_reddish) > 1000);
    CHECK(count_where(onPanel, 0, 0, 320, 180, is_greenish) > 100);
}

TEST_CASE("SpriteFx on UI: an outline grows around a plain box") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const auto render = [&](bool outline) {
        World w;
        camera(w);
        const Entity e = make(w, "panel", {100, 60, 0});
        Panel& p = w.add<Panel>(e);
        p.size = {80, 40};
        p.pivot = {0, 1};
        p.color = Color{0.2f, 0.4f, 0.9f, 1};
        if (outline) {
            SpriteFx& fx = w.add<SpriteFx>(e);
            fx.outlineWidth = 4.0f;
            fx.outlineColor = Color{1, 0, 0, 1};
        }
        return g.render(w);
    };
    const Box p = lit_box(render(false)), o = lit_box(render(true));
    REQUIRE(p.any());
    CHECK(o.x0 <= p.x0 - 2);
    CHECK(o.x0 >= p.x0 - 5);
    CHECK(o.y0 <= p.y0 - 2);
    CHECK(o.x1 >= p.x1 + 2);
    CHECK(o.y1 >= p.y1 + 2);
}

TEST_CASE("SpriteFx on UI: a UiMeter takes the effect on its bar") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const auto render = [&](bool fxOn) {
        World w;
        camera(w);
        const Entity m = make(w, "m", {160, 90, 0});
        UiMeter& meter = w.add<UiMeter>(m);
        meter.size = {200, 40};
        meter.color = Color{0, 0, 0.4f, 1};
        meter.fillColor = Color{0, 1, 0, 1};
        meter.shownStarted = true;
        meter.shownFill = 0.5f;
        meter.shownOther = 0.5f;
        if (fxOn) {
            SpriteFx& fx = w.add<SpriteFx>(m);
            fx.flashAmount = 1.0f;
            fx.flashColor = Color{1, 0, 0, 1};
        }
        return g.render(w);
    };
    const Image plain = render(false), flashed = render(true);
    CHECK(count_where(plain, 60, 70, 260, 110, is_greenish) > 2000);
    CHECK(count_where(flashed, 60, 70, 260, 110, is_greenish) == 0);
    CHECK(count_where(flashed, 60, 70, 260, 110, is_reddish) > 5000);  // the fill and the back are both flashed
    // The bar keeps its place: the fill ends half way in both.
    CHECK(lit_box(flashed, 0, 0, 320, 180).x0 == lit_box(plain, 0, 0, 320, 180).x0);
    CHECK(lit_box(flashed, 0, 0, 320, 180).x1 == lit_box(plain, 0, 0, 320, 180).x1);
}

// ---- The polish of the shader ----

namespace {

Entity fx_sprite(World& w, Vec3 p, Color c, Vec2 size = {60, 40}) {
    Entity e = make(w, "sprite", p);
    Sprite& s = w.add<Sprite>(e);
    s.size = size;
    s.color = c;
    return e;
}

}  // namespace

TEST_CASE("SpriteFx: the wind sways with the x of the entity, and not at all under reduce motion") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const auto sway = [&](float x, bool reduce) {
        World w;
        camera(w, reduce);
        const Entity e = fx_sprite(w, {x, 0, 0}, Color{0.8f, 0.7f, 0.9f, 1});
        w.add<SpriteFx>(e).windStrength = 8.0f;
        const Image img = g.render(w);
        const int left = 160 + int(x) - 30;  // the left edge of the sprite
        int top = -1;
        for (int xx = left - 20; xx < left + 20 && top < 0; ++xx)
            if (lit_box(img, xx, 72, xx + 1, 73).any()) top = xx;
        return top < 0 ? 1000 : top - left;
    };
    const int a = sway(-40.0f, false), b = sway(40.0f, false);
    CHECK(std::abs(a) <= 12);
    CHECK(std::abs(b) <= 12);
    CHECK(std::abs(a - b) >= 2);  // another x, another phase of the same wind (0.02 cycles per unit)
    CHECK(std::abs(sway(-40.0f, true)) <= 1);
    CHECK(std::abs(sway(40.0f, true)) <= 1);
}

TEST_CASE("SpriteFx: ten hours into the game the effects look as they do a quarter of a second in") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const auto render = [&](double time) {
        World w;
        camera(w, false, time);
        const Entity e = fx_sprite(w, {0, 0, 0}, Color{0.8f, 0.7f, 0.9f, 1});
        SpriteFx& fx = w.add<SpriteFx>(e);
        fx.wobbleAmount = 3.0f;
        fx.waveAmplitude = Vec2{3, 3};
        fx.windStrength = 4.0f;
        fx.hologramAmount = 0.5f;
        fx.hologramFlicker = 0.0f;
        return g.render(w);
    };
    // 36000.25 s is a whole number of cycles plus a quarter for every rate here (wobble 2, wave 1, wind 0.7, hologram scroll 0.5 per
    // second): the phases of both frames are equal. The CPU reduces each in double; a clock of 7 digits would be off by whole seconds.
    const Image early = render(0.25), late = render(36000.25);
    CHECK(diff_images(early, late, 4.0f / 255.0f).meanError < 0.002);
}

TEST_CASE("SpriteFx: an outline of 1.5 and of 2 texels has its first ring on the neighbouring texel") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    for (const float width : {1.5f, 2.0f}) {
        World w;
        camera(w);
        const Entity e = fx_sprite(w, {0, 0, 0}, Color{0.8f, 0.7f, 0.9f, 1});
        SpriteFx& fx = w.add<SpriteFx>(e);
        fx.outlineWidth = width;
        fx.outlineColor = Color{1, 0, 0, 1};
        const Image img = g.render(w);
        const Color left = img.pixel(129, 90), above = img.pixel(160, 69);  // the texel next to the edge (130 and 70)
        CHECK(left.r > 0.8f);
        CHECK(left.g < 0.25f);
        CHECK(above.r > 0.8f);
        CHECK(above.g < 0.25f);
        CHECK(img.pixel(125, 90).r < 0.05f);  // and not three texels out
    }
}

TEST_CASE("SpriteFx on Text: a long Text past the cap of the table is drawn plain, with one warning") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    struct Restore {
        Renderer& r;
        ~Restore() { RendererTestAccess::set_palette_row_cap(r, fa::render::kPrevPaletteMaxRows); }
    } restore{g.renderer};
    RendererTestAccess::reset_sprite_fx_warning(g.renderer);
    RendererTestAccess::set_palette_row_cap(g.renderer, 1);  // the table holds one line of 1024 texels
    ProblemLog log;
    std::string text;
    for (int i = 0; i < 10; ++i) text += std::string(40, 'W') + (i < 9 ? "\n" : "");
    const auto render = [&](bool outline) {
        World w;
        camera(w);
        const Entity e = put_text(w, text, 4, 4, 6);
        w.get<Text>(e)->color.a = 0.5f;  // a glyph drawn twice would show as a brighter one
        if (outline) {
            SpriteFx& fx = w.add<SpriteFx>(e);  // 400 glyphs x 2 texels x 2 passes: 1600 texels, past the 1023 that fit
            fx.outlineWidth = 1.0f;
            fx.outlineColor = Color{1, 0, 0, 1};
        }
        return g.render(w);
    };
    const Image plain = render(false), over = render(true);
    CHECK(log.count("Too many things with SpriteFx") == 1);
    CHECK(count_where(over, 0, 0, 320, 180, is_reddish) == 0);  // no outline: the Text lost every effect
    const Box p = lit_box(plain), o = lit_box(over);
    REQUIRE(p.any());
    // Every glyph, none twice. The shrunk quad is a few ulps from the plain one, so an edge on a pixel centre may
    // flip a transparent column on GL/D3D11; a glyph drawn twice shows in the intensity sum (+50% at alpha 0.5).
    CHECK(std::abs(int(o.n) - int(p.n)) <= std::max(2, int(p.n) / 100));
    double sumPlain = 0, sumOver = 0;
    for (int y = 0; y < 180; ++y)
        for (int x = 0; x < 320; ++x) {
            const Color a = plain.pixel(x, y), b = over.pixel(x, y);
            sumPlain += a.r + a.g + a.b;
            sumOver += b.r + b.g + b.b;
        }
    CHECK(sumOver == doctest::Approx(sumPlain).epsilon(0.01));
    CHECK(diff_images(plain, over, 2.0f / 255.0f).maxError < 0.02);  // a double glyph differs by ~0.25
    render(true);
    CHECK(log.count("Too many things with SpriteFx") == 1);
}
