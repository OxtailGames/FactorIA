// What is drawn over the scene: the overlay's picture against what the geometry of its shapes asks for, and the layer
// that keeps the outlines of the whole world.
#include <algorithm>
#include <cmath>
#include <functional>
#include <span>
#include <vector>

#include "../../toolui/tests/raster.h"
#include "../../toolui/tests/widgets_test_support.h"
#include "alloc_count.h"
#include "doctest.h"
#include "fa/scene/components.h"
#include "fa/scene/world.h"
#include "fa/toolui/paint.h"
#include "scene_overlay.h"
#include "scene_world_layer.h"

using namespace fa;
using namespace fa::editor;
using toolui::CanvasOp;

namespace {

constexpr int kWide = 400, kHigh = 300;

// A canvas of the toolkit painted as the editor's window paints it, read back pixel by pixel.
struct Painted {
    std::shared_ptr<toolui::Canvas> canvas = std::make_shared<toolui::Canvas>();
    toolui_test::Stage stage{[this](toolui::Ui& ui) {
        toolui::NodeDesc node = toolui_test::box(float(kWide), float(kHigh));
        node.canvas = canvas;
        ui.leaf("scene", node);
    }};
    toolui::IconAtlas icons;
    render::UiGlyphAtlas glyphs;
    std::vector<render::UiGlyphQuad> scratch;
    toolui::DrawList list;
    SceneOverlay overlay;

    Painted() {
        icons.attach(5);
        overlay.begin(*canvas, &stage.ui, {}, {float(kWide), float(kHigh)}, 1.0f);
    }
    toolui_test::Canvas pixels() {
        stage.frame();
        glyphs.begin_frame();
        icons.begin_frame();
        list.begin({stage.width, stage.height, stage.scale}, icons.white());
        toolui::paint(stage.ui, list, icons, glyphs, scratch);
        return toolui_test::raster(list.frame());
    }
};

// What the shapes should cover, worked out from their geometry alone: each pixel is covered as far as its centre lies
// inside the shape, fading over one pixel at its edge, and shapes are laid over one another as the window blends them.
// A point is the corner of its pixel.
struct Expected {
    toolui_test::Canvas picture;

    Expected() {
        picture.width = kWide;
        picture.height = kHigh;
        picture.pixels.assign(std::size_t(kWide) * std::size_t(kHigh), {0, 0, 0});
    }
    // `outside(p)`: how far p is outside the shape (negative inside it).
    template <class Outside>
    void lay(Color color, Outside&& outside) {
        for (int y = 0; y < kHigh; ++y)
            for (int x = 0; x < kWide; ++x) {
                const float d = outside(Vec2{float(x) + 0.5f, float(y) + 0.5f});
                const float cover = std::clamp(0.5f - d, 0.0f, 1.0f) * color.a;
                auto& to = picture.pixels[std::size_t(y) * std::size_t(kWide) + std::size_t(x)];
                const float from[3] = {color.r, color.g, color.b};
                for (std::size_t i = 0; i < 3; ++i) to[i] = from[i] * cover + to[i] * (1.0f - cover);
            }
    }
    // Outside a straight stroke from a to b, cut square at its ends.
    static float stroke(Vec2 p, Vec2 a, Vec2 b, float width) {
        const float dx = b.x - a.x, dy = b.y - a.y, length = std::hypot(dx, dy);
        const float along = ((p.x - a.x) * dx + (p.y - a.y) * dy) / length;
        const float across = std::fabs((p.x - a.x) * dy - (p.y - a.y) * dx) / length;
        return std::max({across - width * 0.5f, -along, along - length});
    }
    void segment(Vec2 a, Vec2 b, float width, Color color) {
        lay(color, [&](Vec2 p) { return stroke(p, a, b, width); });
    }
    void loop(std::span<const Vec2> points, float width, Color color) {
        lay(color, [&](Vec2 p) {
            float d = 1e9f;
            for (std::size_t i = 0; i < points.size(); ++i)
                d = std::min(d, stroke(p, points[i], points[(i + 1) % points.size()], width));
            return d;
        });
    }
    void ring(Vec2 centre, float radius, float width, Color color) {
        lay(color,
            [&](Vec2 p) { return std::fabs(std::hypot(p.x - centre.x, p.y - centre.y) - radius) - width * 0.5f; });
    }
    void disc(Vec2 centre, float radius, Color color) {
        lay(color, [&](Vec2 p) { return std::hypot(p.x - centre.x, p.y - centre.y) - radius; });
    }
    void box(Vec2 min, Vec2 max, float rounding, Color color) {
        lay(color, [&](Vec2 p) {
            const float x = std::fabs(p.x - (min.x + max.x) * 0.5f) - (max.x - min.x) * 0.5f + rounding;
            const float y = std::fabs(p.y - (min.y + max.y) * 0.5f) - (max.y - min.y) * 0.5f + rounding;
            return std::hypot(std::max(x, 0.0f), std::max(y, 0.0f)) + std::min(std::max(x, y), 0.0f) - rounding;
        });
    }
    // A convex area, its corners in order either way round.
    void area(std::span<const Vec2> points, Color color) {
        float turn = 0.0f;
        for (std::size_t i = 0; i < points.size(); ++i) {
            const Vec2 a = points[i], b = points[(i + 1) % points.size()];
            turn += a.x * b.y - b.x * a.y;
        }
        const float side = turn > 0.0f ? 1.0f : -1.0f;
        lay(color, [&](Vec2 p) {
            float d = -1e9f;
            for (std::size_t i = 0; i < points.size(); ++i) {
                const Vec2 a = points[i], b = points[(i + 1) % points.size()];
                const float dx = b.x - a.x, dy = b.y - a.y;
                d = std::max(d, side * ((p.x - a.x) * dy - (p.y - a.y) * dx) / std::hypot(dx, dy));
            }
            return d;
        });
    }
};

float light(const toolui_test::Canvas& c, int x, int y) {
    if (x < 0 || y < 0 || x >= c.width || y >= c.height) return 0.0f;
    return std::max({c.red(x, y), c.green(x, y), c.blue(x, y)});
}

// Pixels that `a` lights clearly and `b` does not light at all there or one pixel around.
int strays(const toolui_test::Canvas& a, const toolui_test::Canvas& b) {
    int count = 0;
    for (int y = 0; y < kHigh; ++y)
        for (int x = 0; x < kWide; ++x) {
            if (light(a, x, y) < 0.45f) continue;
            float near3 = 0.0f;
            for (int dy = -1; dy <= 1; ++dy)
                for (int dx = -1; dx <= 1; ++dx) near3 = std::max(near3, light(b, x + dx, y + dy));
            if (near3 < 0.15f) ++count;
        }
    return count;
}

float covered(const toolui_test::Canvas& c) {
    float sum = 0;
    for (int y = 0; y < kHigh; ++y)
        for (int x = 0; x < kWide; ++x) sum += light(c, x, y);
    return sum;
}

// The same picture, within what two ways of smoothing an edge differ by.
void same_picture(const std::function<void(SceneOverlay&)>& draw, const std::function<void(Expected&)>& asked) {
    Painted painted;
    draw(painted.overlay);
    const toolui_test::Canvas a = painted.pixels();
    Expected expected;
    asked(expected);
    const toolui_test::Canvas& b = expected.picture;
    CHECK(painted.list.dropped() == 0);
    REQUIRE(covered(b) > 0.0f);
    CHECK(strays(a, b) == 0);
    CHECK(strays(b, a) == 0);
    CHECK(covered(a) == doctest::Approx(covered(b)).epsilon(0.15));
}

Entity box_at(World& w, const std::string& id, Vec3 position, Vec2 size = {20, 20}) {
    const Entity e = w.create(id, id);
    w.get<Transform>(e)->position = position;
    Collider2D& c = w.add<Collider2D>(e);
    c.size = size;
    w.bump_revision(e);
    return e;
}

// World units are design points from the middle of a 400x300 picture.
SceneProjector flat_camera() {
    SceneProjector camera;
    camera.viewProj.at(0, 0) = 1.0f / 200.0f;
    camera.viewProj.at(1, 1) = 1.0f / 150.0f;
    camera.center = {200, 150};
    camera.half = {200, 150};
    return camera;
}

std::size_t lines_of(const toolui::Canvas& canvas) {
    std::size_t lines = 0;
    for (const CanvasOp& op : canvas.ops)
        if (op.kind == CanvasOp::Kind::Segments) lines += op.count / 2;
    return lines;
}

}  // namespace

TEST_CASE("scene overlay: the shapes land where they are asked, as thick and as large") {
    const Color white = Color::rgba8(255, 255, 255);
    const Color veil = Color::rgba8(255, 255, 255, 150);
    SUBCASE("lines") {
        same_picture(
            [&](SceneOverlay& o) {
                o.line({10, 10}, {150, 40}, white);
                o.line({10, 60}, {150, 60}, white, 2.0f);
                o.line({200.5f, 20}, {260.25f, 190}, white, 3.0f);
            },
            [&](Expected& e) {  // a line runs through the middles of the pixels its points name
                e.segment({10.5f, 10.5f}, {150.5f, 40.5f}, 1.0f, white);
                e.segment({10.5f, 60.5f}, {150.5f, 60.5f}, 2.0f, white);
                e.segment({201, 20.5f}, {260.75f, 190.5f}, 3.0f, white);
            });
    }
    SUBCASE("outlines") {
        const Vec2 star[5] = {{300, 40}, {330, 130}, {260, 70}, {350, 75}, {275, 135}};
        same_picture(
            [&](SceneOverlay& o) {
                o.quad({20, 20}, {120.5f, 30}, {110, 100.25f}, {15, 90}, white);
                o.rect({140, 20}, {200, 80}, white);
                o.rect({140, 100}, {230, 160}, white, 2.0f);
                o.circle({80, 200}, 40, white);
                o.circle({200, 220}, 6, white, 2.0f);
                o.polyline(star, white, 1.5f, true);
            },
            [&](Expected& e) {
                const Vec2 quad[4] = {{20, 20}, {120.5f, 30}, {110, 100.25f}, {15, 90}};
                e.loop(quad, 1.0f, white);
                // A rectangle's line runs half a point inside its corners, a circle's half a point inside its radius.
                const Vec2 thin[4] = {{140.5f, 20.5f}, {199.5f, 20.5f}, {199.5f, 79.5f}, {140.5f, 79.5f}};
                e.loop(thin, 1.0f, white);
                const Vec2 thick[4] = {{140.5f, 100.5f}, {229.5f, 100.5f}, {229.5f, 159.5f}, {140.5f, 159.5f}};
                e.loop(thick, 2.0f, white);
                e.ring({80, 200}, 39.5f, 1.0f, white);
                e.ring({200, 220}, 5.5f, 2.0f, white);
                e.loop(star, 1.5f, white);
            });
    }
    SUBCASE("areas") {
        same_picture(
            [&](SceneOverlay& o) {
                o.rect_filled({10, 10}, {90, 60}, veil);
                o.rect_filled({100, 10}, {180, 60}, white, 6.0f);
                o.quad_filled({20, 80}, {120, 90}, {100, 150}, {30, 140}, veil);
                o.triangle_filled({150, 80}, {230, 100}, {170, 160}, white);
                o.circle_filled({300, 120}, 30, white);
                o.circle_filled({300, 200}, 4, white);
            },
            [&](Expected& e) {
                e.box({10, 10}, {90, 60}, 0.0f, veil);
                e.box({100, 10}, {180, 60}, 6.0f, white);
                const Vec2 quad[4] = {{20, 80}, {120, 90}, {100, 150}, {30, 140}};
                e.area(quad, veil);
                const Vec2 triangle[3] = {{150, 80}, {230, 100}, {170, 160}};
                e.area(triangle, white);
                e.disc({300, 120}, 30, white);
                e.disc({300, 200}, 4, white);
            });
    }
    SUBCASE("the outlines of the world, a part kept from frame to frame") {
        World w;
        box_at(w, "a", {-100, 50, 0}, {80, 40});
        const Entity round = box_at(w, "b", {60, -20, 0});
        w.get<Collider2D>(round)->shape = ColliderShape::Circle;
        w.get<Collider2D>(round)->radius = 35.0f;
        SceneWorldLayer layer;
        layer.update(w, nullptr, {});
        const Color green = Color::rgba8(80, 255, 120, 150);
        same_picture([&](SceneOverlay& o) { o.kept(layer.picture(flat_camera(), {}, 1.0f, {}, {400, 300})); },
                     [&](Expected& e) {
                         const Vec2 box[4] = {{60, 120}, {140, 120}, {140, 80}, {60, 80}};
                         e.loop(box, 1.0f, green);
                         e.ring({260, 170}, 35, 1.0f, green);
                     });
    }
}

TEST_CASE("scene overlay: what follows in one colour is drawn together, and a picture still in use stays") {
    toolui::Canvas canvas;
    SceneOverlay overlay;
    overlay.begin(canvas, nullptr, {10, 20}, {800, 600}, 2.0f);
    const Color a = Color::rgba8(1, 2, 3), b = Color::rgba8(4, 5, 6);
    overlay.line({10, 20}, {20, 20}, a);
    overlay.line({10, 30}, {20, 30}, a);
    overlay.line({10, 40}, {20, 40}, b);
    REQUIRE(canvas.ops.size() == 2);
    CHECK(canvas.ops[0].count == 4);
    CHECK(canvas.ops[0].width == 2.0f);
    CHECK(canvas.points[0].x == 1.0f);  // half a design point in, in the pixels of the node
    CHECK(canvas.points[0].y == 1.0f);
    CHECK(overlay.size().x == 400.0f);
    CHECK(overlay.text({0, 0}, a, "no window, no letters").x == 0.0f);
}

TEST_CASE("scene overlay: a hot frame asks the heap for nothing") {
    // What a frame of the running game draws over the scene again: the same shapes, words and kept outlines.
    toolui::Canvas canvas;
    toolui_test::Stage stage{[](toolui::Ui& ui) { ui.leaf("scene", toolui_test::box(float(kWide), float(kHigh))); }};
    stage.frame();
    const auto kept = std::make_shared<const toolui::Canvas>();
    SceneOverlay overlay;
    const Color white = Color::rgba8(255, 255, 255);
    const Vec2 corners[4] = {{10, 10}, {90, 12}, {80, 70}, {12, 60}};
    const auto draw = [&](float at) {
        overlay.begin(canvas, &stage.ui, {}, {float(kWide), float(kHigh)}, 1.0f);
        for (int i = 0; i < 100; ++i) overlay.line({at, float(i)}, {at + 50.0f, float(i)}, white);
        overlay.polyline(corners, white, 1.5f, true);
        overlay.circle({at, 100}, 20, white, 2.0f);
        overlay.circle_filled({at, 150}, 8, white);
        overlay.rect({at, at}, {at + 30, at + 30}, white, 1.0f, 3.0f);
        overlay.rect_filled({at, at}, {at + 30, at + 30}, white);
        overlay.convex_filled(corners, white);
        overlay.quad(corners[0], corners[1], corners[2], corners[3], white);
        overlay.triangle_solid(corners[0], corners[1], corners[2], white);
        overlay.text({at, 200}, white, "View: Depth");
        overlay.kept(kept);
    };
    for (int i = 0; i < 4; ++i) draw(20.0f + float(i));
    const std::size_t before = testing::allocations();
    draw(30.0f);  // the shapes moved
    const std::size_t asked = testing::allocations() - before;
    MESSAGE("a hot frame of the scene's overlay asks the heap " << asked << " times");
    if (testing::kCountsAllocations) CHECK(asked == 0);
}

TEST_CASE("scene world layer: the world is read when it changed, the screen worked out when the camera did") {
    World w;
    const Entity a = box_at(w, "a", {-100, 0, 0});
    box_at(w, "b", {0, 0, 0});
    box_at(w, "far", {5000, 0, 0});
    SceneWorldLayer layer;
    SceneProjector camera = flat_camera();
    const auto draw = [&]() -> const toolui::Canvas& {
        layer.update(w, nullptr, {});
        return *layer.picture(camera, {}, 1.0f, {}, {400, 300});
    };
    CHECK(lines_of(draw()) == 8);  // the far one is not in sight
    CHECK(layer.reads() == 1);
    CHECK(layer.pictures() == 1);
    for (int i = 0; i < 5; ++i) draw();
    CHECK(layer.reads() == 1);
    CHECK(layer.pictures() == 1);
    camera.center.x += 3;
    draw();
    CHECK(layer.reads() == 1);
    CHECK(layer.pictures() == 2);
    w.get<Collider2D>(a)->isTrigger = true;
    w.bump_revision(a);
    const toolui::Canvas& two = draw();
    CHECK(layer.reads() == 2);
    REQUIRE(two.ops.size() == 2);  // one colour of lines each
    CHECK_FALSE(two.ops[0].color == two.ops[1].color);
    w.destroy_immediate(a);
    CHECK(lines_of(draw()) == 4);
    CHECK(layer.reads() == 3);
    layer.clear();
    CHECK(lines_of(*layer.picture(camera, {}, 1.0f, {}, {400, 300})) == 0);
    CHECK(lines_of(draw()) == 4);
    CHECK(layer.reads() == 4);
}

TEST_CASE("scene world layer: a drag reads again what it moves, and what hangs from that") {
    World w;
    const Entity parent = box_at(w, "parent", {-100, 0, 0});
    const Entity child = box_at(w, "child", {50, 0, 0});
    w.set_parent(child, parent);
    box_at(w, "other", {100, 0, 0});
    SceneWorldLayer layer;
    const std::vector<Entity> dragged{parent};
    const auto draw = [&](std::span<const Entity> with) {
        layer.update(w, nullptr, with);
        return layer.picture(flat_camera(), {}, 1.0f, {}, {400, 300});
    };
    const auto leftmost = [](const toolui::Canvas& canvas) {
        float x = 1e9f;
        for (const Vec2 p : canvas.points) x = std::min(x, p.x);
        return x;
    };
    CHECK(leftmost(*draw({})) == doctest::Approx(90));  // the parent's left side, 200 - 100 - 10
    draw(dragged);
    CHECK(layer.refreshes() == 0);  // nothing moved yet
    for (int step = 1; step <= 3; ++step) {
        w.get<Transform>(parent)->position.x = -100.0f - float(step);
        w.bump_revision(parent);
        CHECK(leftmost(*draw(dragged)) == doctest::Approx(90 - step));
    }
    CHECK(layer.reads() == 1);
    CHECK(layer.refreshes() == 3);
    // The child went with it: its left side is 200 - 103 + 50 - 10.
    const auto canvas = draw(dragged);
    CHECK(std::any_of(canvas->points.begin(), canvas->points.end(),
                      [](Vec2 p) { return std::fabs(p.x - 137.0f) < 0.01f; }));
    draw({});
    CHECK(layer.reads() == 2);  // the drag is over: the whole world, once
    draw({});
    CHECK(layer.reads() == 2);
}

TEST_CASE("scene world layer: the cap is a number of lines, and it says that it left some out") {
    World w;
    for (int i = 0; i < 8000; ++i)
        box_at(w, "b" + std::to_string(i), {float(i % 100), float(i / 100), 0}, {0.5f, 0.5f});
    SceneWorldLayer layer;
    layer.update(w, nullptr, {});
    CHECK(lines_of(*layer.picture(flat_camera(), {}, 1.0f, {}, {400, 300})) == SceneWorldLayer::kMaxSegments);
    CHECK(layer.left_out());
    SceneProjector away = flat_camera();
    away.center.x += 100000;
    CHECK(lines_of(*layer.picture(away, {}, 1.0f, {}, {400, 300})) == 0);
    CHECK_FALSE(layer.left_out());
}
