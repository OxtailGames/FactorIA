// fa/scene/world_canvas.h: UI on a rectangle of the world.
#include <doctest.h>

#include "fa/scene/components.h"
#include "fa/scene/ui_rect.h"
#include "fa/scene/world.h"
#include "fa/scene/world_canvas.h"

using namespace fa;

namespace {

struct Fixture {
    World w;
    Entity canvas = w.create("canvas", "canvas");
    Fixture() {
        WorldCanvas& c = w.add<WorldCanvas>(canvas);
        c.size = {0.8f, 0.6f};
    }
    WorldCanvas& data() { return *w.get<WorldCanvas>(canvas); }
    Transform& place() { return *w.get<Transform>(canvas); }
    Entity button(const char* id, Vec3 pos) {
        Entity e = w.create(id, id);
        w.set_parent(e, canvas);
        Button& b = w.add<Button>(e);
        b.size = {100, 50};
        w.get<Transform>(e)->position = pos;
        return e;
    }
};

}  // namespace

TEST_CASE("world canvas: its pixels come from its size in metres, and each side is capped") {
    WorldCanvas c;
    c.size = {0.8f, 0.6f};
    CHECK(canvas_pixels(c).x == 800.0f);
    CHECK(canvas_pixels(c).y == 600.0f);
    c.pixelsPerMetre = 100000;
    CHECK(canvas_pixels(c).x == float(kMaxCanvasSide));
    c.size = {0, -1};
    CHECK(canvas_pixels(c).x >= 1.0f);
    c.curve = 0.001f;
    c.size = {3.0f, 1.0f};
    CHECK(canvas_curve_radius(c) == doctest::Approx(3.0f / (1.8f * 3.14159265f)));
    c.curve = 0;
    CHECK(canvas_curve_radius(c) == 0.0f);
}

TEST_CASE("world canvas: the widgets below it are laid out in its pixels, wherever it stands") {
    Fixture f;
    f.place().position = {3, 2, -5};
    f.place().rotation = {0, 90, 30};
    f.place().scale = {2, 2, 2};
    const Entity b = f.button("b", {20, 30, 0});
    f.w.get<Button>(b)->pivot = {0, 1};
    CHECK(canvas_of(f.w, b) == f.canvas);
    CHECK(canvas_of(f.w, f.canvas) == Entity{});
    const Vec2 screen{1920, 1080};
    CHECK(ui_design_size(f.w, b, screen).x == 800.0f);
    const std::optional<Rect> r = ui_rect(f.w, b, screen);
    REQUIRE(r);
    CHECK(r->x == 20.0f);
    CHECK(r->y == 30.0f);
    CHECK(r->w == 100.0f);
    CHECK(ui_transform(f.w, b, screen).is_identity());
    CHECK(ui_layout_translation(f.w, b).x == 20.0f);
    // The anchor is a fraction of the canvas, and a phone's safe area does not reach inside one.
    f.w.get<Button>(b)->anchor = {1, 1};
    f.w.get<Button>(b)->safeArea = true;
    f.w.set_safe_insets({50, 50, 50, 50});
    CHECK(ui_rect(f.w, b, screen)->x == 820.0f);
    CHECK(ui_rect(f.w, b, screen)->y == 630.0f);
}

TEST_CASE("world canvas: a ray finds the pixel it points at, from the front") {
    Fixture f;
    f.place().position = {0, 1, -2};
    const auto hit = canvas_raycast(f.w, f.canvas, {0.1f, 1.15f, 0}, {0, 0, -1}, 10);
    REQUIRE(hit);
    CHECK(hit->front);
    CHECK(hit->distance == doctest::Approx(2.0f));
    CHECK(hit->px.x == doctest::Approx(500.0f));
    CHECK(hit->px.y == doctest::Approx(150.0f));
    CHECK_FALSE(canvas_raycast(f.w, f.canvas, {0.5f, 1, 0}, {0, 0, -1}, 10));  // past the edge
    CHECK_FALSE(canvas_raycast(f.w, f.canvas, {0, 1, 0}, {0, 0, -1}, 1.5f));   // too far
    // From behind there is nothing, unless it has two sides.
    CHECK_FALSE(canvas_raycast(f.w, f.canvas, {0, 1, -4}, {0, 0, 1}, 10));
    f.data().doubleSided = true;
    const auto back = canvas_raycast(f.w, f.canvas, {0, 1, -4}, {0, 0, 1}, 10);
    REQUIRE(back);
    CHECK_FALSE(back->front);
}

TEST_CASE("world canvas: a curved one bends towards the viewer and its points come back to their pixels") {
    Fixture f;
    f.data().size = {1.2f, 0.6f};
    f.data().curve = 1.0f;
    f.place().position = {0, 0, -1};  // the axis of the cylinder goes through the origin
    for (const Vec2 px : {Vec2{5, 5}, Vec2{600, 300}, Vec2{1190, 590}, Vec2{300, 100}}) {
        CAPTURE(px.x);
        const std::optional<Vec3> p = canvas_world_point(f.w, f.canvas, px);
        REQUIRE(p);
        const Vec3 dir = normalize(*p);  // from the axis: straight onto the surface
        const auto hit = canvas_raycast(f.w, f.canvas, {0, p->y, 0}, normalize(Vec3{dir.x, 0, dir.z}), 10);
        REQUIRE(hit);
        CHECK(hit->front);
        CHECK(hit->distance == doctest::Approx(1.0f).epsilon(1e-3));
        CHECK(hit->px.x == doctest::Approx(px.x).epsilon(1e-3));
        CHECK(hit->px.y == doctest::Approx(px.y).epsilon(1e-3));
    }
    CHECK(canvas_world_point(f.w, f.canvas, {0, 300})->z > -1.0f);  // the ends come forward
}

TEST_CASE("world canvas: a finger tip is in front or behind") {
    Fixture f;
    f.place().position = {0, 0, -1};
    f.place().scale = {2, 2, 1};
    const auto front = canvas_probe(f.w, f.canvas, {0.4f, 0, -0.97f});
    REQUIRE(front);
    CHECK(front->inside);
    CHECK(front->front == doctest::Approx(0.03f).epsilon(1e-3));
    CHECK(front->px.x == doctest::Approx(600.0f).epsilon(1e-3));
    CHECK(front->px.y == doctest::Approx(300.0f));
    CHECK(canvas_probe(f.w, f.canvas, {0, 0, -1.02f})->front == doctest::Approx(-0.02f).epsilon(1e-3));
    CHECK_FALSE(canvas_probe(f.w, f.canvas, {1.0f, 0, -0.99f})->inside);
}

TEST_CASE("world canvas: the mip level a sampler picks at a distance") {
    // A 1000 px/m canvas at 1 m seen with 60 degrees on 1080 lines: 935 screen pixels per metre, just under one texel each.
    CHECK(canvas_texel_size(1000, 1.0f, 60, 1080) == doctest::Approx(0.9353f).epsilon(1e-3));
    CHECK(canvas_mip_level(1000, 1.0f, 60, 1080) == doctest::Approx(0.0965f).epsilon(1e-2));
    CHECK(canvas_mip_level(1000, 0.5f, 60, 1080) == 0.0f);
    CHECK(canvas_mip_level(1000, 4.0f, 60, 1080) == doctest::Approx(2.0965f).epsilon(1e-3));
}
