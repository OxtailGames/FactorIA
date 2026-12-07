// M80-P3b: the text screen (render.screen.mode "text": include/fa/render/screen.h, src/screen_text.cpp, src/renderer_screen.cpp, shaders/screen.glsl, modes 8 and 5).
// The charset and edge maths are pure; the atlas is drawn on the CPU; the passes run headless on the test GPU with a renderer of their own, and
// what they draw is compared with the CPU's atlas (the glyph a cell picks is the one the CPU maths picks).
#include "test_util.h"

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <limits>
#include <memory>
#include <mutex>
#include <string>
#include <vector>

#include "fa/core/log.h"
#include "fa/render/screen.h"
#include "glsl_source.h"
#include "render_features.h"
#include "renderer_test_access.h"
#include "screen_text.h"

using namespace fa;
using namespace fa::test;

namespace {

// The errors logged while the object lives.
struct ErrorLog {
    struct Lines {
        std::mutex mu;
        std::vector<std::string> lines;
    };
    std::shared_ptr<Lines> shared = std::make_shared<Lines>();
    int id;
    ErrorLog()
        : id(add_log_sink([l = shared](const LogEntry& e) {
              if (e.level < LogLevel::Error) return;
              std::lock_guard<std::mutex> lk(l->mu);
              l->lines.push_back(e.message);
          })) {}
    ~ErrorLog() { remove_log_sink(id); }
    ErrorLog(const ErrorLog&) = delete;
    ErrorLog& operator=(const ErrorLog&) = delete;
    int count(const std::string& needle) const {
        std::lock_guard<std::mutex> lk(shared->mu);
        return int(std::count_if(shared->lines.begin(), shared->lines.end(),
                                 [&](const std::string& x) { return x.find(needle) != std::string::npos; }));
    }
};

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

void flat_scene(World& w, float level) { w.add<Camera>(make(w, "cam")).clearColor = Color{level, level, level, 1.0f}; }

// A clear colour, a red and a yellow box (the scene of screen_tests.cpp).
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

// A lit 3D scene: a floor and a box under a sun, seen from above and in front.
void lit_scene(World& w) {
    Entity cam = make(w, "cam", {0.5f, 3.0f, 5.0f});
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 60;
    const Vec3 f = normalize(Vec3{-0.5f, 0.0f, 0.0f} - Vec3{0.5f, 3.0f, 5.0f});
    w.get<Transform>(cam)->rotation = {degrees(std::asin(f.y)), degrees(std::atan2(-f.x, -f.z)), 0};
    w.settings().ambientLight = Color{0.1f, 0.1f, 0.12f, 1};
    Entity floor = make(w, "floor", {0, 0, 0});
    w.get<Transform>(floor)->scale = {16, 1, 16};
    auto& fm = w.add<MeshRenderer>(floor);
    fm.mesh = "plane";
    fm.color = Color::hex(0xc8c8c8);
    Entity box = make(w, "box", {0, 0.3f, 0});
    w.get<Transform>(box)->scale = {1.2f, 0.6f, 1.2f};
    auto& bm = w.add<MeshRenderer>(box);
    bm.mesh = "cube";
    bm.color = Color::hex(0xd8c8b0);
    Entity sun = make(w, "sun", {0, 5, 0});
    w.get<Transform>(sun)->rotation = {-40, 60, 0};
    auto& l = w.add<Light>(sun);
    l.type = LightType::Directional;
    l.intensity = 1.5f;
}

render::ScreenSettings text_screen(render::TextColors colors = render::TextColors::Mono) {
    render::ScreenSettings s;
    s.mode = render::ScreenMode::Text;
    s.text.colors = colors;
    return s;
}

float luma01(const Color& c) { return render::text_luma(c.r, c.g, c.b); }

// The mean coverage of the cell (cx, cy) of an image (a white glyph on black: the mean brightness of the pixels).
float mean_cell(const Image& img, int cx, int cy, int cw, int ch) {
    float sum = 0.0f;
    for (int y = 0; y < ch; ++y)
        for (int x = 0; x < cw; ++x) sum += luma01(img.pixel(cx * cw + x, cy * ch + y));
    return sum / float(cw * ch);
}

// The mean coverage of one glyph slot of a CPU atlas.
float mean_slot(const render::TextAtlas& a, int slot) {
    const int x0 = (slot % a.perRow) * a.cellW, y0 = (slot / a.perRow) * a.cellH;
    float sum = 0.0f;
    for (int y = 0; y < a.cellH; ++y)
        for (int x = 0; x < a.cellW; ++x)
            sum += float(a.rgba[(std::size_t(y0 + y) * std::size_t(a.width) + std::size_t(x0 + x)) * 4]) / 255.0f;
    return sum / float(a.cellW * a.cellH);
}

}  // namespace

TEST_CASE("text screen: the charset picks a glyph by brightness in equal steps, dark to light") {
    const std::vector<char32_t> glyphs = render::text_charset_glyphs(render::kTextDefaultCharset);
    REQUIRE(glyphs.size() == 10);
    CHECK(glyphs.front() == U' ');
    CHECK(glyphs.back() == U'@');
    const int n = int(glyphs.size());
    CHECK(render::text_glyph_for_luma(0.0f, n) == 0);
    CHECK(render::text_glyph_for_luma(0.099f, n) == 0);
    CHECK(render::text_glyph_for_luma(0.1f, n) == 1);
    CHECK(render::text_glyph_for_luma(0.55f, n) == 5);
    CHECK(render::text_glyph_for_luma(0.999f, n) == 9);
    CHECK(render::text_glyph_for_luma(1.0f, n) == 9);  // white is the last glyph, not one past it
    CHECK(render::text_glyph_for_luma(7.0f, n) == 9);
    CHECK(render::text_glyph_for_luma(-1.0f, n) == 0);
    CHECK(render::text_glyph_for_luma(std::numeric_limits<float>::quiet_NaN(), n) == 0);
    CHECK(render::text_glyph_for_luma(0.9f, 1) == 0);
    // A multi-byte glyph is one glyph; a malformed byte too.
    CHECK(render::text_charset_glyphs("\xE2\x96\x91\xE2\x96\x92\xE2\x96\x93").size() == 3);
    for (int count : {2, 3, 7, 10, 64, 128}) {
        int last = 0;
        for (int i = 0; i <= 1000; ++i) {
            const int g = render::text_glyph_for_luma(float(i) / 1000.0f, count);
            CHECK(g >= last);  // darker never picks a later glyph
            CHECK(g < count);
            last = g;
        }
        CHECK(last == count - 1);
    }
}

TEST_CASE("text screen: the grid covers the image with whole cells and clamps the cell size") {
    const render::TextGrid g = render::text_grid(320, 180, 8, 8);
    CHECK(g.cols == 40);
    CHECK(g.rows == 23);  // 22.5: the last row reaches past the edge
    const render::TextGrid small = render::text_grid(10, 10, 1, 1000);
    CHECK(small.cellW == render::kTextMinCell);
    CHECK(small.cellH == render::kTextMaxCell);
    CHECK(small.cols == 3);
    CHECK(small.rows == 1);
    const render::TextGrid empty = render::text_grid(0, 0, 8, 8);
    CHECK(empty.cols == 1);
    CHECK(empty.rows == 1);
}

TEST_CASE("text screen: the edge glyph follows the edge, perpendicular to the gradient") {
    using render::text_edge_glyph;
    CHECK(text_edge_glyph(1.0f, 0.0f) == render::EdgeVertical);  // bright on the right: a vertical edge
    CHECK(text_edge_glyph(-1.0f, 0.0f) == render::EdgeVertical);
    CHECK(text_edge_glyph(0.0f, 1.0f) == render::EdgeHorizontal);  // bright below: a horizontal one
    CHECK(text_edge_glyph(0.0f, -1.0f) == render::EdgeHorizontal);
    CHECK(text_edge_glyph(1.0f, 1.0f) == render::EdgeSlash);  // bright to the bottom right: the edge rises to the right
    CHECK(text_edge_glyph(-1.0f, -1.0f) == render::EdgeSlash);
    CHECK(text_edge_glyph(1.0f, -1.0f) == render::EdgeBackslash);
    CHECK(text_edge_glyph(-1.0f, 1.0f) == render::EdgeBackslash);
    // 22.5 degrees splits the diagonals from the axes.
    CHECK(text_edge_glyph(1.0f, 0.4f) == render::EdgeVertical);
    CHECK(text_edge_glyph(1.0f, 0.5f) == render::EdgeSlash);
    CHECK(text_edge_glyph(0.4f, 1.0f) == render::EdgeHorizontal);
    // A weak gradient has no edge, a strong one has, and the threshold is where the brightness steps by a quarter.
    CHECK(text_edge_glyph(0.2f, 0.0f) == -1);
    CHECK(text_edge_glyph(0.3f, 0.0f) == render::EdgeVertical);
    CHECK(text_edge_glyph(std::numeric_limits<float>::quiet_NaN(), 0.0f) == -1);

    // A step from 0 to 1 across the cell is a gradient of length 1 (the Sobel weights are normalised).
    const float vertical[9] = {0, 0, 1, 0, 0, 1, 0, 0, 1};
    float gx = 0.0f, gy = 0.0f;
    render::text_sobel(vertical, gx, gy);
    CHECK(gx == doctest::Approx(1.0f));
    CHECK(gy == doctest::Approx(0.0f));
    const float horizontal[9] = {0, 0, 0, 0, 0, 0, 1, 1, 1};
    render::text_sobel(horizontal, gx, gy);
    CHECK(gx == doctest::Approx(0.0f));
    CHECK(gy == doctest::Approx(1.0f));
    const float flat[9] = {0.5f, 0.5f, 0.5f, 0.5f, 0.5f, 0.5f, 0.5f, 0.5f, 0.5f};
    CHECK(render::text_pick_slot(flat, 10, true) == 5);  // no edge: the brightness glyph
    CHECK(render::text_pick_slot(vertical, 10, true) ==
          10 + render::EdgeVertical);  // the edge glyphs follow the charset's
    CHECK(render::text_pick_slot(horizontal, 10, true) == 10 + render::EdgeHorizontal);
    CHECK(render::text_pick_slot(vertical, 10, false) ==
          render::text_glyph_for_luma(vertical[4], 10));  // edges off: never one
}

TEST_CASE("text screen: settings round-trip and errors name the place, the valid values and a suggestion") {
    const render::ScreenSettings def;
    CHECK(def.text == render::TextScreenSettings{});
    const Json j = render::screen_to_json(def);
    REQUIRE(j.contains("text"));
    CHECK(j["text"]["font"].get<std::string>() == "builtin:pixel");
    CHECK(j["text"]["charset"].get<std::string>() == " .:-=+*#%@");
    CHECK(j["text"]["colors"].get<std::string>() == "cell");

    auto t = render::parse_screen_settings(
        Json::parse(
            R"({"mode":"text","text":{"font":"","cellWidth":10,"cellHeight":12,"charset":" \u2591\u2592\u2593\u2588","edges":true,
                        "colors":"palette","palette":"handheld4","background":"cell","foreground":[0.2,1,0.4]}})"),
        "p", def);
    REQUIRE(t);
    CHECK(t.value().mode == render::ScreenMode::Text);
    CHECK(t.value().text.font.empty());
    CHECK(t.value().text.cellWidth == 10);
    CHECK(t.value().text.cellHeight == 12);
    CHECK(render::text_charset_glyphs(t.value().text.charset).size() == 5);
    CHECK(t.value().text.edges);
    CHECK(t.value().text.colors == render::TextColors::Palette);
    CHECK(t.value().text.background == render::TextBackground::Cell);
    CHECK(t.value().text.foreground[1] == doctest::Approx(1.0f));
    auto again = render::parse_screen_settings(render::screen_to_json(t.value()), "p", def);
    REQUIRE(again);
    CHECK(again.value() == t.value());

    auto bad_colors = render::parse_screen_settings(Json::parse(R"({"text":{"colors":"palete"}})"), "w", def);
    REQUIRE_FALSE(bad_colors);
    CHECK(bad_colors.error().message.find("w/text/colors") != std::string::npos);
    CHECK((bad_colors.error().message + bad_colors.error().hint).find("palette") != std::string::npos);
    auto bad_key = render::parse_screen_settings(Json::parse(R"({"text":{"charsets":"ab"}})"), "w", def);
    REQUIRE_FALSE(bad_key);
    CHECK((bad_key.error().message + bad_key.error().hint).find("charset") != std::string::npos);
    auto small = render::parse_screen_settings(Json::parse(R"({"text":{"cellWidth":3}})"), "w", def);
    REQUIRE_FALSE(small);
    CHECK(small.error().message.find("w/text/cellWidth") != std::string::npos);
    auto big = render::parse_screen_settings(Json::parse(R"({"text":{"cellHeight":65}})"), "w", def);
    REQUIRE_FALSE(big);
    CHECK(big.error().message.find("w/text/cellHeight") != std::string::npos);
    auto huge = render::parse_screen_settings(Json::parse(R"({"text":{"cellHeight":1e30}})"), "w", def);
    REQUIRE_FALSE(huge);
    auto frac = render::parse_screen_settings(Json::parse(R"({"text":{"cellWidth":8.5}})"), "w", def);
    REQUIRE_FALSE(frac);
    auto empty = render::parse_screen_settings(Json::parse(R"({"text":{"charset":""}})"), "w", def);
    REQUIRE_FALSE(empty);
    CHECK(empty.error().message.find("w/text/charset") != std::string::npos);
    auto many = render::parse_screen_settings(
        Json::parse(std::string(R"({"text":{"charset":")") + std::string(129, 'x') + R"("}})"), "w", def);
    REQUIRE_FALSE(many);
    CHECK(many.error().message.find("w/text/charset") != std::string::npos);
    auto fg = render::parse_screen_settings(Json::parse(R"({"text":{"foreground":[1,2,0]}})"), "w", def);
    REQUIRE_FALSE(fg);
    CHECK(fg.error().message.find("w/text/foreground") != std::string::npos);
    auto bad_mode = render::parse_screen_settings(Json::parse(R"({"mode":"txt"})"), "w", def);
    REQUIRE_FALSE(bad_mode);
    CHECK((bad_mode.error().message + bad_mode.error().hint).find("text") != std::string::npos);
    CHECK(render::screen_feature_name(render::ScreenMode::Text) == "screen.text");
    CHECK(render::find_feature("screen.text") >= 0);
}

TEST_CASE("text screen: the atlas has the charset's glyphs, then the four edge glyphs, each in its cell") {
    render::TextScreenSettings t;
    t.edges = true;
    Result<render::TextAtlas> made = render::build_text_atlas(t);
    INFO("atlas: " << (made.ok() ? std::string("ok") : made.error().to_string()));
    REQUIRE(made.ok());
    const render::TextAtlas& a = made.value();
    CHECK(a.cellW == 8);
    CHECK(a.cellH == 8);
    CHECK(a.glyphs == 10);
    CHECK(a.slots == 14);
    CHECK(a.width == a.perRow * a.cellW);
    CHECK(a.width <= render::kTextAtlasSide);
    CHECK(a.rgba.size() == std::size_t(a.width) * std::size_t(a.height) * 4);
    CHECK(mean_slot(a, 0) == doctest::Approx(0.0f));  // a space has no ink
    float last = 0.0f;
    for (int i = 1; i < 10; ++i) {
        INFO("slot " << i);
        CHECK(mean_slot(a, i) > 0.0f);
    }
    last = mean_slot(a, 9);
    CHECK(last > mean_slot(a, 1));  // '@' has more ink than '.'
    // The edge glyphs: | is taller than it is wide, - the other way round, / and \ are mirror images.
    auto extent = [&](int slot, int& w, int& h) {
        const int x0 = (slot % a.perRow) * a.cellW, y0 = (slot / a.perRow) * a.cellH;
        int minX = a.cellW, maxX = -1, minY = a.cellH, maxY = -1;
        for (int y = 0; y < a.cellH; ++y)
            for (int x = 0; x < a.cellW; ++x)
                if (a.rgba[(std::size_t(y0 + y) * std::size_t(a.width) + std::size_t(x0 + x)) * 4] > 100) {
                    minX = std::min(minX, x);
                    maxX = std::max(maxX, x);
                    minY = std::min(minY, y);
                    maxY = std::max(maxY, y);
                }
        w = maxX - minX + 1;
        h = maxY - minY + 1;
    };
    int w = 0, h = 0;
    extent(10 + render::EdgeVertical, w, h);
    CHECK(h > w);
    extent(10 + render::EdgeHorizontal, w, h);
    CHECK(w > h);
    // / has its ink in the top right and the bottom left, \ in the top left and the bottom right.
    auto diagonal = [&](int slot) {
        const int x0 = (slot % a.perRow) * a.cellW, y0 = (slot / a.perRow) * a.cellH;
        float rising = 0.0f, falling = 0.0f;
        for (int y = 0; y < a.cellH; ++y)
            for (int x = 0; x < a.cellW; ++x) {
                const float v = float(a.rgba[(std::size_t(y0 + y) * std::size_t(a.width) + std::size_t(x0 + x)) * 4]);
                const bool right = x >= a.cellW / 2, top = y < a.cellH / 2;
                (right == top ? rising : falling) += v;
            }
        return rising - falling;
    };
    CHECK(diagonal(10 + render::EdgeSlash) > 0.0f);
    CHECK(diagonal(10 + render::EdgeBackslash) < 0.0f);
    CHECK(a.same_as(t, render::text_cell_of(t)));
    render::TextScreenSettings other = t;
    other.charset = " #";
    CHECK_FALSE(a.same_as(other, render::text_cell_of(other)));
    other = t;
    other.cellWidth = 12;
    CHECK_FALSE(a.same_as(other, render::text_cell_of(other)));

    // The font's own cell, the settings' own cell, and a charset the atlas refuses.
    CHECK(render::text_font_cell("").h == 16);
    render::TextScreenSettings big;
    big.cellWidth = 64;
    big.cellHeight = 64;
    big.charset = std::string(128, '#');
    Result<render::TextAtlas> wide = render::build_text_atlas(big);
    REQUIRE(wide.ok());
    CHECK(wide.value().width <= render::kTextAtlasSide);
    CHECK(wide.value().height <= render::kTextAtlasSide);
    big.charset = std::string(129, '#');
    CHECK_FALSE(render::build_text_atlas(big).ok());
    big.charset.clear();
    CHECK_FALSE(render::build_text_atlas(big).ok());
    render::TextScreenSettings nofont;
    nofont.font = "no/such/font.ttf";
    Result<render::TextAtlas> missing = render::build_text_atlas(nofont);
    REQUIRE_FALSE(missing.ok());
    CHECK(missing.error().message.find("render.screen.text.font") != std::string::npos);
}

TEST_CASE("text screen: the glyph a cell draws is the one the CPU maths picks, at the colour of the cell") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    const render::TextScreenSettings def;
    Result<render::TextAtlas> atlas = render::build_text_atlas(def);
    REQUIRE(atlas.ok());
    // Levels in the middle of a step of the 10 glyphs (a step is a tenth wide): a GPU that rounds a tenth of a step differently must pick the same glyph.
    for (float level : {0.0f, 0.25f, 0.55f, 0.85f, 1.0f}) {
        INFO("level " << level);
        World w;
        flat_scene(w, level);
        own.r.set_screen(render::ScreenSettings{});
        const Image plain = own.draw(w);
        const float shown = luma01(plain.pixel(160, 90));
        if (level > 0.0f && level < 1.0f) {
            const float frac = shown * 10.0f - std::floor(shown * 10.0f);
            CHECK(frac > 0.15f);  // not near a boundary between two glyphs
            CHECK(frac < 0.85f);
        }
        const int slot = render::text_glyph_for_luma(shown, 10);
        own.r.set_screen(text_screen());
        const Image img = own.draw(w);
        REQUIRE(img.width == plain.width);
        // A cell in the middle of the picture: white glyph on black, the brightness of the CPU atlas's glyph.
        CHECK(mean_cell(img, 20, 11, 8, 8) == doctest::Approx(mean_slot(atlas.value(), slot)).epsilon(0.02).scale(1.0));
        CHECK(RendererTestAccess::output_passes(own.r) == std::vector<std::string>{"screen-cells", "screen"});
    }
    // Colours "cell": the glyph's ink has the colour of the picture under it, black elsewhere (the background is black).
    World w;
    shapes_scene(w);
    own.r.set_screen(text_screen(render::TextColors::Cell));
    const Image cell = own.draw(w);
    float red = 0.0f, green = 0.0f;
    for (int y = 56; y < 80; ++y)
        for (int x = 70; x < 130; ++x) {
            red += cell.pixel(x, y).r;
            green += cell.pixel(x, y).g;
        }
    CHECK(red > 2.0f * green);  // the middle of the red box: red ink
    // Colours "mono": the foreground colour at the ink's brightness, whatever the picture.
    render::ScreenSettings mono = text_screen();
    mono.text.foreground = {0.2f, 1.0f, 0.4f};
    own.r.set_screen(mono);
    const Image m = own.draw(w);
    for (int y = 0; y < m.height; y += 3)
        for (int x = 0; x < m.width; x += 3) {
            const Color c = m.pixel(x, y);
            CHECK(c.r == doctest::Approx(0.2f * c.g).epsilon(0.02).scale(1.0));
            CHECK(c.b == doctest::Approx(0.4f * c.g).epsilon(0.02).scale(1.0));
        }
    // A brighter part of the picture has more ink than a darker one.
    auto ink = [&](int x0, int y0, int x1, int y1) {
        float sum = 0.0f;
        for (int y = y0; y < y1; ++y)
            for (int x = x0; x < x1; ++x) sum += m.pixel(x, y).g;
        return sum / float((x1 - x0) * (y1 - y0));
    };
    const float yellow = ink(200, 100, 230, 130);  // inside the yellow box
    const float dark = ink(4, 4, 44, 30);          // the dark clear colour
    CHECK(yellow > dark);
}

TEST_CASE("text screen: edges draw | where the picture has a vertical edge") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    // The right half of the picture is white.
    World w;
    w.add<Camera>(make(w, "cam")).clearColor = Color{0, 0, 0, 1};
    Entity half = make(w, "half", {80, 0, 0});
    auto& s = w.add<Shape2D>(half);
    s.size = {160, 180};
    s.color = Color{1, 1, 1, 1};
    render::ScreenSettings sc = text_screen();
    sc.text.edges = true;
    own.r.set_screen(sc);
    const Image on = own.draw(w);
    render::TextScreenSettings t = sc.text;
    Result<render::TextAtlas> atlas = render::build_text_atlas(t);
    REQUIRE(atlas.ok());
    const float bar = mean_slot(atlas.value(), 10 + render::EdgeVertical);
    CHECK(mean_cell(on, 19, 11, 8, 8) == doctest::Approx(bar).epsilon(0.02).scale(1.0));
    CHECK(mean_cell(on, 20, 11, 8, 8) == doctest::Approx(bar).epsilon(0.02).scale(1.0));
    CHECK(mean_cell(on, 21, 11, 8, 8) ==
          doctest::Approx(mean_slot(atlas.value(), 9)).epsilon(0.02).scale(1.0));  // inside the white: '@'
    CHECK(mean_cell(on, 5, 11, 8, 8) == doctest::Approx(0.0f).scale(1.0));         // inside the black: ' '
    // Edges off: the same picture has no bar.
    sc.text.edges = false;
    own.r.set_screen(sc);
    const Image off = own.draw(w);
    CHECK(mean_cell(off, 19, 11, 8, 8) == doctest::Approx(0.0f).scale(1.0));
    CHECK(mean_cell(off, 20, 11, 8, 8) == doctest::Approx(mean_slot(atlas.value(), 9)).epsilon(0.02).scale(1.0));
}

TEST_CASE("text screen: palette colours take the nearest colour of the palette") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    World w;
    shapes_scene(w);
    own.r.set_screen(text_screen(render::TextColors::Cell));
    const Image cell = own.draw(w);
    render::ScreenSettings pal = text_screen(render::TextColors::Palette);
    pal.text.palette = "handheld4";
    own.r.set_screen(pal);
    const Image img = own.draw(w);
    CHECK(RendererTestAccess::screen_text(own.r).palette);
    CHECK(img.rgba != cell.rgba);
    // A palette that does not exist draws the glyphs in the cell's colour (the cache logs it once).
    pal.text.palette = "no-such-palette";
    own.r.set_screen(pal);
    const Image missing = own.draw(w);
    CHECK_FALSE(RendererTestAccess::screen_text(own.r).palette);
    CHECK(missing.rgba == cell.rgba);
}

TEST_CASE("text screen: the atlas, the cells and the screen image exist only while the mode is on") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    World w;
    shapes_scene(w);
    auto none = RendererTestAccess::screen_text(own.r);
    CHECK_FALSE(none.atlas);
    CHECK_FALSE(none.cells);
    CHECK_FALSE(none.target);
    own.draw(w);
    none = RendererTestAccess::screen_text(own.r);
    CHECK_FALSE(none.atlas);
    CHECK_FALSE(none.cells);

    own.r.set_screen(text_screen());
    own.draw(w);
    auto on = RendererTestAccess::screen_text(own.r);
    CHECK(on.atlas);
    CHECK(on.cells);
    CHECK(on.target);
    CHECK(on.cellW == 8);
    CHECK(on.cellsW == 40);
    CHECK(on.cellsH == 23);
    CHECK(on.glyphs == 10);

    // A bigger cell and a longer charset make them again.
    render::ScreenSettings bigger = text_screen();
    bigger.text.cellWidth = 16;
    bigger.text.cellHeight = 16;
    bigger.text.charset = " .oO0@";
    bigger.text.edges = true;
    own.r.set_screen(bigger);
    own.draw(w);
    on = RendererTestAccess::screen_text(own.r);
    CHECK(on.cellW == 16);
    CHECK(on.cellsW == 20);
    CHECK(on.cellsH == 12);
    CHECK(on.glyphs == 10);  // 6 + 4 edge glyphs

    // Another screen mode: the text resources are gone, the screen's own image stays.
    render::ScreenSettings crt;
    crt.mode = render::ScreenMode::Crt;
    own.r.set_screen(crt);
    auto other = RendererTestAccess::screen_text(own.r);
    CHECK_FALSE(other.atlas);
    CHECK_FALSE(other.cells);
    own.draw(w);
    other = RendererTestAccess::screen_text(own.r);
    CHECK_FALSE(other.atlas);
    CHECK_FALSE(other.cells);
    CHECK(other.target);

    own.r.set_screen(text_screen());
    own.draw(w);
    CHECK(RendererTestAccess::screen_text(own.r).atlas);
    own.r.set_screen(render::ScreenSettings{});
    const auto off = RendererTestAccess::screen_text(own.r);
    CHECK_FALSE(off.atlas);
    CHECK_FALSE(off.cells);
    CHECK_FALSE(off.target);
    own.draw(w);
    CHECK(RendererTestAccess::output_passes(own.r).empty());
}

TEST_CASE("text screen: a resize, a low-resolution change and a dynamic step keep the glyph atlas") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    World w;
    shapes_scene(w);
    own.r.set_screen(text_screen());
    own.draw(w);
    const auto first = RendererTestAccess::screen_text(own.r);
    REQUIRE(first.atlas);
    CHECK(first.builds == 1);
    CHECK(first.cellsW == 40);

    own.r.set_target_size(400, 225);
    own.draw(w);
    auto now = RendererTestAccess::screen_text(own.r);
    CHECK(now.atlas);
    CHECK(now.builds == 1);   // the atlas does not depend on the size of the picture
    CHECK(now.cellsW == 50);  // the cells follow it

    own.r.set_render_scale(0.5f, 0.5f);
    own.draw(w);
    now = RendererTestAccess::screen_text(own.r);
    CHECK(now.atlas);
    CHECK(now.builds == 1);

    render::LowResSettings low;
    low.enabled = true;
    low.width = 64;
    low.height = 36;
    own.r.set_low_res(low);
    own.draw(w);
    now = RendererTestAccess::screen_text(own.r);
    CHECK(now.atlas);
    CHECK(now.builds == 1);
    own.r.set_low_res(render::LowResSettings{});
    own.draw(w);
    CHECK(RendererTestAccess::screen_text(own.r).builds == 1);

    // What the atlas is made from changes it: a new charset draws it again; the mode off frees it, back on draws it again.
    render::ScreenSettings other = text_screen();
    other.text.charset = " .oO0@";
    own.r.set_screen(other);
    own.draw(w);
    CHECK(RendererTestAccess::screen_text(own.r).builds == 2);
    own.r.set_screen(render::ScreenSettings{});
    CHECK_FALSE(RendererTestAccess::screen_text(own.r).atlas);
    own.r.set_screen(text_screen());
    own.draw(w);
    CHECK(RendererTestAccess::screen_text(own.r).builds == 3);
}

TEST_CASE("text screen: a font that cannot be read leaves the picture without the screen and says so once") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    World w;
    shapes_scene(w);
    const Image plain = own.draw(w);
    render::ScreenSettings s = text_screen();
    s.text.font = "fonts/no-such-font.ttf";
    ErrorLog errors;
    own.r.set_screen(s);
    CHECK(own.draw(w).rgba == plain.rgba);
    // Said once: the screen stays off over the next frames, which do not try the font again.
    CHECK(own.draw(w).rgba == plain.rgba);
    CHECK(own.draw(w).rgba == plain.rgba);
    CHECK(errors.count("no-such-font.ttf") == 1);
    const auto info = RendererTestAccess::screen_text(own.r);
    CHECK_FALSE(info.atlas);
    CHECK_FALSE(info.cells);
    CHECK_FALSE(info.target);
}

TEST_CASE("text screen: the colour filter runs once, at the end of the screen pass") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    World w;
    shapes_scene(w);
    PostProcess& p = w.add<PostProcess>(w.find("cam"));
    p.colorFilterEnabled = true;
    p.colorFilterMode = ColorFilter::Greyscale;
    own.r.set_screen(text_screen(render::TextColors::Cell));
    const Image img = own.draw(w);
    const std::vector<std::string> passes = RendererTestAccess::output_passes(own.r);
    CHECK(passes == std::vector<std::string>{"screen-cells", "screen"});
    int coloured = 0;
    for (int y = 0; y < img.height; ++y)
        for (int x = 0; x < img.width; ++x) {
            const Color c = img.pixel(x, y);
            if (std::fabs(c.r - c.g) > 0.02f || std::fabs(c.g - c.b) > 0.02f) ++coloured;
        }
    CHECK(coloured == 0);
    // The colours of the picture are in it without the filter (the check above is not grey by accident).
    p.colorFilterEnabled = false;
    own.r.set_screen(text_screen(render::TextColors::Cell));
    const Image colour = own.draw(w);
    int tinted = 0;
    for (int y = 0; y < colour.height; ++y)
        for (int x = 0; x < colour.width; ++x)
            if (std::fabs(colour.pixel(x, y).r - colour.pixel(x, y).b) > 0.1f) ++tinted;
    CHECK(tinted > 100);
}

TEST_CASE("text screen: a screen whose images cannot be made leaves the picture with its colour filter") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    World w;
    shapes_scene(w);
    PostProcess& p = w.add<PostProcess>(w.find("cam"));
    p.colorFilterEnabled = true;
    p.colorFilterMode = ColorFilter::Greyscale;
    for (render::ScreenMode mode : {render::ScreenMode::Text, render::ScreenMode::Crt}) {
        INFO("mode " << render::screen_mode_name(mode));
        render::ScreenSettings s;
        s.mode = mode;
        RendererTestAccess::screen_fail_images(own.r, true);
        own.r.set_screen(s);
        const Image img = own.draw(w);
        CHECK(RendererTestAccess::output_passes(own.r).empty());  // no screen
        int coloured = 0, bright = 0;
        for (int y = 0; y < img.height; ++y)
            for (int x = 0; x < img.width; ++x) {
                const Color c = img.pixel(x, y);
                if (std::fabs(c.r - c.g) > 0.02f || std::fabs(c.g - c.b) > 0.02f) ++coloured;
                if (luma01(c) > 0.3f) ++bright;
            }
        CHECK(coloured == 0);  // the colour filter still ran
        CHECK(bright > 1000);  // and the picture is there
        const auto info = RendererTestAccess::screen_text(own.r);
        CHECK_FALSE(info.atlas);
        CHECK_FALSE(info.cells);
        CHECK_FALSE(info.target);
        // Said once and off until the next set_screen: the frame after is the same, and a new setting tries again.
        CHECK(own.draw(w).rgba == img.rgba);
        RendererTestAccess::screen_fail_images(own.r, false);
        own.draw(w);
        CHECK(RendererTestAccess::output_passes(own.r).empty());
        own.r.set_screen(s);
        own.draw(w);
        CHECK_FALSE(RendererTestAccess::output_passes(own.r).empty());
    }
}

TEST_CASE("text screen: a set_screen between update and the render that turns the mode off draws no screen") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    World w;
    shapes_scene(w);
    own.r.set_screen(text_screen());
    own.draw(w);
    own.r.update(w);  // decides this frame draws the screen
    own.r.set_screen(render::ScreenSettings{});
    const Image img = own.draw(w);
    CHECK(RendererTestAccess::output_passes(own.r).empty());
    CHECK_FALSE(RendererTestAccess::screen_text(own.r).cells);
    own.r.set_screen(render::ScreenSettings{});
    CHECK(own.draw(w).rgba == img.rgba);
}

TEST_CASE("text screen: every float of the GLES3 and WebGL2 source of the screen shader is highp (pixel and cell "
          "coordinates need more than fp16)") {
    // Cells and pixels count to thousands; an fp16 coordinate has about 11 bits of mantissa. sokol-shdc qualifies every declaration of the GLSL ES
    // 3.00 source highp (its `precision mediump float;` is only the default of what has no qualifier); this reads the generated source.
    const std::string src = glsl_source_from_header("screen.glsl.h", "screen_fs_source_glsl300es");
    REQUIRE(!src.empty());
    CHECK(src.find("highp") != std::string::npos);
    CHECK(src.find("cell_mean") != std::string::npos);  // the text modes are in it
    const std::vector<std::string> bad = unqualified_floats(src);
    for (const std::string& l : bad) MESSAGE("not highp: " << l);
    CHECK(bad.empty());
}

TEST_CASE("text screen: golden images") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Own own(g);
    REQUIRE_MESSAGE(own.ok, own.error);
    {
        World w;
        shapes_scene(w);
        own.r.set_screen(text_screen(render::TextColors::Mono));
        CHECK(expect_golden_edges(own.draw(w), "screen_text_2d_mono").ok());
        render::ScreenSettings s = text_screen(render::TextColors::Cell);
        s.text.edges = true;
        s.text.background = render::TextBackground::Cell;
        own.r.set_screen(s);
        CHECK(expect_golden_edges(own.draw(w), "screen_text_2d_cell").ok());
    }
    {
        World w;
        lit_scene(w);
        render::ScreenSettings s = text_screen(render::TextColors::Mono);
        s.text.foreground = {0.4f, 1.0f, 0.5f};
        s.text.charset = " .,:;i1tfLCG08@";
        own.r.set_screen(s);
        CHECK(expect_golden_edges(own.draw(w), "screen_text_3d_mono").ok());
        s = text_screen(render::TextColors::Cell);
        s.text.edges = true;
        own.r.set_screen(s);
        CHECK(expect_golden_edges(own.draw(w), "screen_text_3d_cell").ok());
    }
}
