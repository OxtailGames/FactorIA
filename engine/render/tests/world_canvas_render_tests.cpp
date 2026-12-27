// WorldCanvas: UI widgets on a rectangle standing in the world, drawn from an image of its own that is made again only
// when something in it changed. Geometry is checked with a panel of a flat colour in front of a perspective camera.
#include "test_util.h"

#include <cmath>

#include "fa/scene/world_canvas.h"

using namespace fa;
using namespace fa::test;

namespace {

// Eyes 1 m in front of the origin, looking down -Z, 60 degrees: at z = 0 the 180 rows show 1.155 m (156 px a metre).
Entity eyes(World& w, Vec3 pos = {0, 0, 1}) {
    Entity e = make(w, "eyes", pos);
    Camera& c = w.add<Camera>(e);
    c.projection = Projection::Perspective;
    c.fov = 60;
    c.clearColor = Color{0.0f, 0.0f, 0.3f, 1};
    return e;
}

// A canvas of 0.8 x 0.6 m at the origin with a panel filling `panel` of its 800 x 600 pixels.
Entity canvas(World& w, Color color, Vec2 panel = {800, 600}, Entity* panelOut = nullptr) {
    Entity e = make(w, "canvas");
    w.add<WorldCanvas>(e);
    Entity p = make(w, "panel");
    w.set_parent(p, e);
    Panel& box = w.add<Panel>(p);
    box.size = panel;
    box.anchor = {0.5f, 0.5f};
    box.color = color;
    if (panelOut) *panelOut = p;
    return e;
}

bool is_red(const Color& c) { return c.r > 0.7f && c.g < 0.25f && c.b < 0.25f; }
bool is_green(const Color& c) { return c.g > 0.5f && c.r < 0.3f; }

const Color kRed{1, 0, 0, 1};

}  // namespace

TEST_CASE("world canvas render: a panel stands on its rectangle in the world, at its size in metres") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    eyes(w);
    canvas(w, kRed);
    const Image img = g.render(w);
    CHECK(g.renderer.stats().uiCanvases == 1);
    CHECK(g.renderer.stats().uiCanvasRedraws == 1);
    CHECK(is_red(img.pixel(160, 90)));
    // 0.8 m is 125 px wide (97..222) and 0.6 m is 94 px tall (43..137).
    CHECK(is_red(img.pixel(100, 90)));
    CHECK(is_red(img.pixel(219, 90)));
    CHECK(is_red(img.pixel(160, 46)));
    CHECK(is_red(img.pixel(160, 134)));
    CHECK_FALSE(is_red(img.pixel(93, 90)));
    CHECK_FALSE(is_red(img.pixel(227, 90)));
    CHECK_FALSE(is_red(img.pixel(160, 39)));
    CHECK_FALSE(is_red(img.pixel(160, 141)));
}

TEST_CASE("world canvas render: where the widgets do not draw, the world is seen through") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    eyes(w);
    canvas(w, kRed, {400, 300});  // the middle quarter
    const Image img = g.render(w);
    CHECK(is_red(img.pixel(160, 90)));
    CHECK_FALSE(is_red(img.pixel(105, 50)));
    CHECK(img.pixel(105, 50).b > 0.2f);  // the camera's clear colour
}

TEST_CASE("world canvas render: hidden by what stands in front of it, unless it is drawn on top") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    eyes(w);
    const Entity c = canvas(w, kRed);
    const Entity wall = make(w, "wall", {0, 0, 0.3f});
    w.get<Transform>(wall)->scale = {0.2f, 0.2f, 0.02f};
    MeshRenderer& m = w.add<MeshRenderer>(wall);
    m.mesh = "cube";
    m.color = Color{0, 1, 0, 1};
    m.unlit = true;
    const Image hidden = g.render(w);
    CHECK(is_green(hidden.pixel(160, 90)));
    CHECK(is_red(hidden.pixel(105, 50)));
    w.get<WorldCanvas>(c)->onTop = true;
    const Image onTop = g.render(w);
    CHECK(is_red(onTop.pixel(160, 90)));
    CHECK(is_red(onTop.pixel(105, 50)));
}

TEST_CASE("world canvas render: an image is made again only when something in it changed") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    const Entity head = eyes(w);
    Entity panel;
    const Entity c = canvas(w, kRed, {800, 600}, &panel);
    g.render(w);
    for (int i = 0; i < 3; ++i) {
        g.render(w);
        CHECK(g.renderer.stats().uiCanvases == 1);
        CHECK(g.renderer.stats().uiCanvasRedraws == 0);
    }
    // Moving the eyes or the canvas changes the picture of the world, not the canvas's own.
    w.get<Transform>(head)->position = {0.1f, 0, 1.2f};
    w.get<Transform>(c)->rotation = {0, 20, 0};
    g.render(w);
    CHECK(g.renderer.stats().uiCanvasRedraws == 0);
    w.get<Panel>(panel)->color = Color{0, 1, 0, 1};
    const Image changed = g.render(w);
    CHECK(g.renderer.stats().uiCanvasRedraws == 1);
    CHECK(is_green(changed.pixel(160, 90)));
    g.render(w);
    CHECK(g.renderer.stats().uiCanvasRedraws == 0);
    // Without a canvas nothing of the feature is left in the frame.
    w.destroy(c);
    w.flush();
    g.render(w);
    CHECK(g.renderer.stats().uiCanvases == 0);
}

TEST_CASE("world canvas render: seen from behind only when it is double sided") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    eyes(w);
    const Entity c = canvas(w, kRed);
    w.get<Transform>(c)->rotation = {0, 180, 0};
    CHECK_FALSE(is_red(g.render(w).pixel(160, 90)));
    w.get<WorldCanvas>(c)->doubleSided = true;
    CHECK(is_red(g.render(w).pixel(160, 90)));
    w.get<WorldCanvas>(c)->onTop = true;
    CHECK(is_red(g.render(w).pixel(160, 90)));
    w.get<WorldCanvas>(c)->doubleSided = false;
    CHECK_FALSE(is_red(g.render(w).pixel(160, 90)));
}

TEST_CASE("world canvas render: a curved canvas brings its sides towards the viewer") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    eyes(w);
    const Entity c = canvas(w, kRed);
    const Image flat = g.render(w);
    w.get<WorldCanvas>(c)->curve = 0.5f;
    const Image curved = g.render(w);
    CHECK(is_red(curved.pixel(160, 90)));
    // The arc of 0.8 m on a radius of 0.5 m: its ends are 0.359 m to the sides and 0.151 m nearer (0.849 m away), so
    // they stand taller than the middle: 110 rows against 94.
    CHECK_FALSE(is_red(flat.pixel(110, 40)));
    CHECK(is_red(curved.pixel(100, 40)));
    CHECK_FALSE(is_red(curved.pixel(160, 40)));
}

TEST_CASE("world canvas render: a ScrollList cuts its content in the canvas's own pixels, at any render scale") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    eyes(w);
    const Entity c = make(w, "canvas");
    w.add<WorldCanvas>(c);  // 800 x 600 pixels, more than the 320 x 180 of the game
    const Entity list = make(w, "list");
    w.set_parent(list, c);
    ScrollList& s = w.add<ScrollList>(list);
    s.anchor = {0.5f, 0.5f};
    s.size = {600, 400};  // x 100..700, y 100..500
    s.color = Color{0, 0, 0, 0};
    s.padding = {0, 0, 0, 0};
    const Entity row = make(w, "row");
    w.set_parent(row, list);
    Panel& box = w.add<Panel>(row);
    box.size = {600, 800};  // taller than the list, around its middle: cut above and below
    box.anchor = {0.5f, 0.5f};
    box.color = kRed;
    for (const float scale : {1.0f, 0.5f}) {
        CAPTURE(scale);
        g.renderer.set_render_scale(scale);
        w.get<Panel>(row)->color = scale < 1.0f ? Color{0.99f, 0, 0, 1} : kRed;  // the image is made again
        const Image img = g.render(w);
        const auto at = [&](float x, float y) {
            return img.pixel(int(x * float(img.width)), int(y * float(img.height)));
        };
        CHECK(is_red(at(0.5f, 0.5f)));
        CHECK(is_red(at(0.62f, 0.5f)));        // canvas x 640
        CHECK(is_red(at(0.5f, 0.62f)));        // canvas y 440
        CHECK_FALSE(is_red(at(0.5f, 0.71f)));  // canvas y 540: under the list
        CHECK_FALSE(is_red(at(0.5f, 0.29f)));  // canvas y 60: over it
    }
    g.renderer.set_render_scale(1.0f);
}

TEST_CASE(
    "world canvas render: a ScrollList of the screen is cut at its rectangle in a headset's window, at any scale") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    const Entity head = eyes(w);
    const Entity list = make(w, "list");  // of the 320 x 180 window: x 60..260, y 50..130
    ScrollList& s = w.add<ScrollList>(list);
    s.anchor = {0.5f, 0.5f};
    s.size = {200, 80};
    s.color = Color{0, 0, 0, 0};
    s.padding = {0, 0, 0, 0};
    const Entity row = make(w, "row");
    w.set_parent(row, list);
    Panel& box = w.add<Panel>(row);
    box.size = {200, 160};
    box.anchor = {0.5f, 0.5f};
    box.color = kRed;
    render::StereoView v;
    v.head = head;
    v.width = v.height = 128;
    for (render::StereoEye& eye : v.eyes) {
        eye.left = eye.down = radians(-45.0f);
        eye.right = eye.up = radians(45.0f);
    }
    for (const float scale : {1.0f, 0.5f}) {
        CAPTURE(scale);
        g.renderer.set_render_scale(scale);
        g.renderer.set_stereo(&v);
        const Image img = g.render(w);
        const auto at = [&](float x, float y) {
            return img.pixel(int(x * float(img.width)), int(y * float(img.height)));
        };
        CHECK(is_red(at(0.5f, 0.5f)));
        CHECK(is_red(at(0.75f, 0.5f)));        // x 240
        CHECK(is_red(at(0.5f, 0.68f)));        // y 122
        CHECK_FALSE(is_red(at(0.5f, 0.78f)));  // y 140: under the list
        CHECK_FALSE(is_red(at(0.5f, 0.22f)));  // y 40: over it
    }
    g.renderer.set_stereo(nullptr);
    g.renderer.set_render_scale(1.0f);
}

TEST_CASE("world canvas render: a capture without the screen's items keeps the panels in the world") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    eyes(w);
    canvas(w, kRed);
    g.renderer.set_screen_items(false);  // from the first picture of the canvas on
    const Image img = g.render(w);
    g.renderer.set_screen_items(true);
    CHECK(is_red(img.pixel(160, 90)));
}

TEST_CASE("world canvas render: panels on top are ordered by their depth along an orthographic view") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    Camera& cam = w.add<Camera>(make(w, "eyes", {0, 0, 1}));
    cam.projection = Projection::Orthographic;
    cam.orthoSize = 0.9f;  // 180 rows show 1.8 m: 100 px a metre
    const auto panel_at = [&](const char* name, Vec3 at, Color color) {
        const Entity e = make(w, name, at);
        WorldCanvas& c = w.add<WorldCanvas>(e);
        c.size = {1.2f, 0.6f};
        c.pixelsPerMetre = 500.0f;
        c.onTop = true;
        const Entity p = make(w, (std::string(name) + "Fill").c_str());
        w.set_parent(p, e);
        Panel& box = w.add<Panel>(p);
        box.size = {600, 300};
        box.anchor = {0.5f, 0.5f};
        box.color = color;
    };
    // The red one is nearer along the view, though farther from the eye: they overlap from x = 0.3 to 0.6.
    panel_at("near", {0.9f, 0, 0}, kRed);
    panel_at("far", {0, 0, -0.2f}, Color{0, 1, 0, 1});
    const Image img = g.render(w);
    CHECK(is_red(img.pixel(160 + 45, 90)));
    CHECK(is_green(img.pixel(160 - 30, 90)));
}

TEST_CASE("world canvas render: from far away the stripes of a canvas blend through its mip levels") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    eyes(w, {0, 0, 4});  // the 800 pixels of the canvas are 31 wide on screen: 25 texels a pixel
    const Entity c = make(w, "canvas");
    w.add<WorldCanvas>(c);
    for (int i = 0; i < 100; ++i) {  // 4 red pixels, 4 black ones
        const Entity p = make(w, ("stripe" + std::to_string(i)).c_str());
        w.set_parent(p, c);
        Panel& box = w.add<Panel>(p);
        box.pivot = {0, 0.5f};
        box.anchor = {float(i * 8) / 800.0f, 0.5f};
        box.size = {4, 600};
        box.color = kRed;
    }
    for (int i = 100; i < 200; ++i) {
        const Entity p = make(w, ("gap" + std::to_string(i)).c_str());
        w.set_parent(p, c);
        Panel& box = w.add<Panel>(p);
        box.pivot = {0, 0.5f};
        box.anchor = {float((i - 100) * 8 + 4) / 800.0f, 0.5f};
        box.size = {4, 600};
        box.color = Color{0, 0, 0, 1};
    }
    const Image img = g.render(w);
    // Without the levels the sampler would pick single texels, red or black, and they would crawl as the eyes move.
    float low = 1.0f, high = 0.0f;
    for (int x = 150; x <= 170; ++x) {
        low = std::min(low, img.pixel(x, 90).r);
        high = std::max(high, img.pixel(x, 90).r);
    }
    MESSAGE("red from " << low << " to " << high);
    CHECK(low > 0.3f);
    CHECK(high < 0.7f);
    CHECK(high - low < 0.15f);
}
