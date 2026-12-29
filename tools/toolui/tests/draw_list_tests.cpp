#include "fa/toolui/draw_list.h"

#include <doctest.h>

#include <algorithm>
#include <chrono>
#include <cmath>
#include <limits>
#include <vector>

#include "raster.h"

using namespace fa;
using namespace fa::toolui;
using toolui_test::Canvas;
using toolui_test::raster;

namespace {

constexpr float kHalfTurn = 3.14159265358979323846f;
const Color kWhite{1, 1, 1, 1};
const WhiteTexel kTexel{7, 0.5f, 0.5f};

Canvas draw(DrawList& list) { return raster(list.frame()); }

DrawList& fresh(DrawList& list, int width = 128, int height = 128, float scale = 1.0f) {
    list.begin({width, height, scale}, kTexel);
    return list;
}

// Every index names a vertex of its own command, within 16 bits.
void check_indices(const render::UiFrame& frame) {
    for (int l = 0; l < frame.listCount; ++l) {
        const render::UiDrawList& list = frame.lists[l];
        std::uint32_t indices = 0;
        for (int c = 0; c < list.commandCount; ++c) {
            const render::UiDrawCommand& cmd = list.commands[c];
            REQUIRE(cmd.indexOffset == indices);
            indices += cmd.indexCount;
            const std::uint32_t end =
                c + 1 < list.commandCount ? list.commands[c + 1].vertexOffset : std::uint32_t(list.vertexCount);
            REQUIRE(end - cmd.vertexOffset <= DrawList::kMaxCommandVertices);
            bool inside = true;
            for (std::uint32_t i = 0; i < cmd.indexCount; ++i)
                inside = inside && cmd.vertexOffset + list.indices[cmd.indexOffset + i] < end;
            REQUIRE(inside);
        }
        REQUIRE(indices == std::uint32_t(list.indexCount));
    }
}

}  // namespace

TEST_CASE("draw list: a rectangle on whole pixels is one crisp quad") {
    for (const float scale : {1.0f, 1.25f, 1.5f, 2.0f}) {
        CAPTURE(scale);
        DrawList list;
        fresh(list, 64, 64, scale).rect({10, 20, 30, 7}, kWhite);
        CHECK(list.vertex_count() == 4);
        CHECK(list.index_count() == 6);
        CHECK(list.command_count() == 1);
        const Canvas c = draw(list);
        CHECK(c.area() == doctest::Approx(30 * 7));
        CHECK(c.red(10, 20) == doctest::Approx(1));
        CHECK(c.red(39, 26) == doctest::Approx(1));
        CHECK(c.red(9, 20) == 0);
        CHECK(c.red(40, 20) == 0);
        CHECK(c.red(10, 27) == 0);
        const render::UiVertex* v = list.vertices(Layer::Content).data();
        CHECK(v[0].x == doctest::Approx(10 / scale));
        CHECK(v[2].y == doctest::Approx(27 / scale));
    }
}

TEST_CASE("draw list: the painter gets back the window's pixels from the display size and the clips") {
    DrawList list;
    for (const float scale : {1.0f, 1.1f, 1.25f, 1.5f, 1.75f, 2.0f, 2.25f, 3.0f}) {
        for (int width = 1; width < 4200; width += 1) {
            fresh(list, width, width, scale);
            const render::UiFrame& frame = list.frame();
            REQUIRE(int(frame.displayWidth * frame.scaleX) == width);
            REQUIRE(int(frame.displayHeight * frame.scaleY) == width);
        }
        for (int x = 0; x < 2000; x += 7) {
            fresh(list, 4096, 4096, scale);
            const int w = 1 + x % 61;
            list.push_clip({float(x), float(x + 3), float(w), float(w + 1)});
            list.rect({0, 0, 4096, 4096}, kWhite);
            const render::UiDrawCommand& cmd = list.commands(Layer::Content)[0];
            // The painter's own arithmetic.
            const int x0 = int(cmd.clipMinX * scale);
            const int y0 = int(cmd.clipMinY * scale);
            REQUIRE(x0 == x);
            REQUIRE(y0 == x + 3);
            REQUIRE(int((cmd.clipMaxX - cmd.clipMinX) * scale) == w);
            REQUIRE(int((cmd.clipMaxY - cmd.clipMinY) * scale) == w + 1);
        }
    }
}

TEST_CASE("draw list: antialiased shapes cover their area") {
    DrawList list;
    SUBCASE("a rectangle off the pixel grid") {
        fresh(list).rect({10.3f, 10.6f, 40.4f, 20.2f}, kWhite);
        CHECK(draw(list).area() == doctest::Approx(40.4 * 20.2).epsilon(0.03));
    }
    SUBCASE("rounded corners, each its own") {
        fresh(list).rounded_rect({8, 8, 100, 80}, {20, 0, 40, 10}, kWhite);
        const float cut = (400 + 1600 + 100) * (1 - kHalfTurn / 4);
        const Canvas c = draw(list);
        CHECK(c.area() == doctest::Approx(8000 - cut).epsilon(0.005));
        CHECK(c.red(8, 8) == 0);                     // the top left corner is round
        CHECK(c.red(107, 8) == doctest::Approx(1));  // the top right one is sharp
        CHECK(c.red(58, 48) == doctest::Approx(1));
    }
    SUBCASE("radii larger than the box shrink together") {
        fresh(list).rounded_rect({10, 10, 40, 40}, Radii(500), kWhite);
        CHECK(draw(list).area() == doctest::Approx(kHalfTurn * 400).epsilon(0.01));
    }
    SUBCASE("a circle") {
        fresh(list).circle({64, 64}, 30, kWhite);
        CHECK(draw(list).area() == doctest::Approx(kHalfTurn * 900).epsilon(0.01));
    }
    SUBCASE("a convex triangle, either way round") {
        const Vec2 cw[3] = {{10, 10}, {110, 20}, {40, 100}};
        const Vec2 ccw[3] = {{40, 100}, {110, 20}, {10, 10}};
        const float area = 0.5f * (100 * 90 - 30 * 10);
        fresh(list).fill_convex(cw, kWhite);
        CHECK(draw(list).area() == doctest::Approx(area).epsilon(0.01));
        fresh(list).fill_convex(ccw, kWhite);
        CHECK(draw(list).area() == doctest::Approx(area).epsilon(0.01));
    }
    SUBCASE("a concave polygon, either way round") {
        std::vector<Vec2> l = {{10, 10}, {50, 10}, {50, 60}, {100, 60}, {100, 100}, {10, 100}};
        for (int pass = 0; pass < 2; ++pass) {
            fresh(list).fill_polygon(l, kWhite);
            CHECK(list.vertex_count() == 12);
            CHECK(list.index_count() == 4 * 3 + 6 * 6);
            const Canvas c = draw(list);
            CHECK(c.area() == doctest::Approx(40 * 90 + 50 * 40).epsilon(0.01));
            CHECK(c.red(75, 30) == 0);  // the notch stays empty
            std::reverse(l.begin(), l.end());
        }
    }
    SUBCASE("an arrow head with reflex corners") {
        const Vec2 arrow[4] = {{64, 10}, {110, 110}, {64, 80}, {18, 110}};
        fresh(list).fill_polygon(arrow, kWhite);
        const Canvas c = draw(list);
        CHECK(c.area() == doctest::Approx(0.5 * 92 * 70).epsilon(0.02));
        CHECK(c.red(64, 100) == 0);
    }
}

TEST_CASE("draw list: borders") {
    DrawList list;
    SUBCASE("one device pixel, crisp at any scale") {
        for (const float scale : {1.0f, 1.25f, 1.5f, 2.0f}) {
            CAPTURE(scale);
            fresh(list, 64, 64, scale).border({5, 6, 30, 20}, {}, kWhite);
            const Canvas c = draw(list);
            CHECK(c.area() == doctest::Approx(2 * 30 + 2 * 18));
            for (const auto& p : c.pixels) REQUIRE((p[0] == 0 || p[0] > 0.999f));
            CHECK(c.red(5, 6) == doctest::Approx(1));
            CHECK(c.red(34, 25) == doctest::Approx(1));
            CHECK(c.red(6, 7) == 0);
        }
    }
    SUBCASE("rounded") {
        fresh(list).border({10, 10, 80, 60}, Radii(12), kWhite, 2);
        const float middle = 2 * (78 + 58) - 8 * 11 + 2 * kHalfTurn * 11;
        const Canvas c = draw(list);
        CHECK(c.area() == doctest::Approx(middle * 2).epsilon(0.03));
        CHECK(c.red(50, 40) == 0);
        CHECK(c.red(10, 40) == doctest::Approx(1));
        CHECK(c.red(11, 40) == doctest::Approx(1));
        CHECK(c.red(12, 40) == 0);
    }
    SUBCASE("wider than half the box is a filled box") {
        fresh(list).border({10, 10, 8, 8}, {}, kWhite, 20);
        CHECK(draw(list).area() == doctest::Approx(64));
    }
    SUBCASE("thinner than a pixel is fainter") {
        fresh(list).border({10, 10, 20, 20}, {}, kWhite, 0.5f);
        CHECK(draw(list).red(10, 15) == doctest::Approx(0.5).epsilon(0.01));
        fresh(list).border({10, 10, 2, 2}, {}, kWhite, 0.25f);  // a box that is all border too
        CHECK(draw(list).area() == doctest::Approx(1).epsilon(0.02));
    }
}

TEST_CASE("draw list: a rectangle thinner than a pixel is faint, not gone") {
    DrawList list;
    fresh(list).rect({10, 20.375f, 50, 0.25f}, kWhite);
    const Canvas c = draw(list);
    CHECK(c.area() == doctest::Approx(50 * 0.25).epsilon(0.1));
    CHECK(c.red(30, 20) > 0.1f);
}

TEST_CASE("draw list: strokes cover length times width") {
    DrawList list;
    SUBCASE("along a row of pixels") {
        fresh(list).line({10, 20.5f}, {90, 20.5f}, kWhite);
        const Canvas c = draw(list);
        CHECK(c.area() == doctest::Approx(80).epsilon(0.02));
        CHECK(c.red(50, 20) == doctest::Approx(1));
        CHECK(c.red(50, 19) == 0);
        CHECK(c.red(50, 21) == 0);
    }
    SUBCASE("diagonal and wide") {
        fresh(list).line({10, 10}, {90, 70}, kWhite, 3);
        CHECK(draw(list).area() == doctest::Approx(300).epsilon(0.04));
    }
    SUBCASE("a closed square") {
        const Vec2 square[4] = {{20, 20}, {100, 20}, {100, 100}, {20, 100}};
        fresh(list).polyline(square, kWhite, 4, true);
        const Canvas c = draw(list);
        CHECK(c.area() == doctest::Approx(320 * 4).epsilon(0.02));
        CHECK(c.red(19, 19) == doctest::Approx(1));  // the corner is a full miter
    }
    SUBCASE("a sharp turn does not spike far") {
        const Vec2 hairpin[3] = {{20, 60}, {100, 64}, {20, 68}};
        fresh(list).polyline(hairpin, kWhite, 4);
        const Canvas c = draw(list);
        for (int y = 0; y < c.height; ++y) REQUIRE(c.red(115, y) == 0);
    }
    SUBCASE("a cubic") {
        fresh(list).cubic({10, 64}, {40, 64}, {80, 64}, {110, 64}, kWhite, 2);
        CHECK(draw(list).area() == doctest::Approx(200).epsilon(0.02));
    }
    SUBCASE("an arc and a full circle") {
        fresh(list).arc({64, 64}, 40, 0, kHalfTurn, kWhite, 2);
        const Canvas half = draw(list);
        CHECK(half.area() == doctest::Approx(kHalfTurn * 40 * 2).epsilon(0.02));
        CHECK(half.red(64, 104) > 0.5f);  // clockwise on screen: the lower half
        CHECK(half.red(64, 24) == 0);
        fresh(list).arc({64, 64}, 40, 0, 7, kWhite, 2);
        CHECK(draw(list).area() == doctest::Approx(kHalfTurn * 80 * 2).epsilon(0.02));
    }
    SUBCASE("faint below a pixel") {
        fresh(list).line({10, 20.5f}, {90, 20.5f}, kWhite, 0.5f);
        CHECK(draw(list).red(50, 20) == doctest::Approx(0.5).epsilon(0.02));
    }
}

TEST_CASE("draw list: clips nest and an empty one drops everything") {
    DrawList list;
    fresh(list);
    list.push_clip({10, 10, 50, 50});
    CHECK(list.clip() == Rect{10, 10, 50, 50});
    list.push_clip({40, 0, 100, 30});
    CHECK(list.clip() == Rect{40, 10, 20, 20});
    CHECK(list.visible({50, 20, 5, 5}));
    CHECK_FALSE(list.visible({10, 10, 5, 5}));
    list.rect({0, 0, 128, 128}, kWhite);
    CHECK(draw(list).area() == doctest::Approx(400));

    list.push_clip({100, 100, 10, 10});  // outside its parent
    CHECK(list.clip() == Rect{});
    const std::size_t before = list.vertex_count();
    list.rect({0, 0, 128, 128}, kWhite);
    list.circle({105, 105}, 4, kWhite);
    list.line({0, 0}, {128, 128}, kWhite);
    list.push_clip({0, 0, 128, 128});  // cannot widen an empty one
    list.rect({0, 0, 128, 128}, kWhite);
    CHECK(list.vertex_count() == before);
    CHECK(list.dropped() == 0);
    list.pop_clip();
    list.pop_clip();
    CHECK(list.clip() == Rect{40, 10, 20, 20});
    list.pop_clip();
    CHECK(list.clip() == Rect{10, 10, 50, 50});
    list.rect({0, 0, 128, 128}, {1, 0, 0, 1});
    CHECK(draw(list).area() == doctest::Approx(2500));
    CHECK(list.command_count() == 2);
    list.pop_clip();
    list.pop_clip();  // one too many: the window stays
    CHECK(list.clip() == Rect{0, 0, 128, 128});

    list.push_clip({0, 0, std::numeric_limits<float>::quiet_NaN(), 10});
    CHECK(list.clip() == Rect{});
}

TEST_CASE("draw list: shapes outside the clip cost nothing") {
    DrawList list;
    fresh(list);
    list.rect({200, 0, 10, 10}, kWhite);
    list.rounded_rect({-50, -50, 20, 20}, Radii(4), kWhite);
    list.border({0, 300, 10, 10}, {}, kWhite);
    list.line({300, 0}, {300, 100}, kWhite);
    list.shadow({300, 300, 10, 10}, {}, 8, {0, 2}, kWhite);
    list.image(9, {-20, 0, 10, 10}, {0, 0}, {1, 1});
    list.checkerboard({0, 200, 40, 40}, 8, kWhite, kWhite);
    list.rect({0, 0, 10, 10}, {1, 1, 1, 0});  // and so do invisible ones
    CHECK(list.vertex_count() == 0);
    CHECK(list.command_count() == 0);
    CHECK(list.frame().listCount == 0);
}

TEST_CASE("draw list: layers are drawn in order, with another producer's lists between two") {
    DrawList list;
    fresh(list);
    list.set_layer(Layer::Tooltip);
    list.rect({0, 0, 10, 10}, {0, 0, 1, 1});
    list.set_layer(Layer::Overlay);
    list.rect({0, 0, 20, 10}, {0, 1, 0, 1});
    list.set_layer(Layer::Content);
    list.rect({0, 0, 30, 10}, {1, 0, 0, 1});

    const Canvas c = draw(list);
    CHECK(c.blue(5, 5) == 1);
    CHECK(c.green(15, 5) == 1);
    CHECK(c.red(25, 5) == 1);
    CHECK(c.red(5, 5) == 0);

    DrawList other;
    fresh(other).rect({0, 0, 128, 10}, {1, 1, 1, 1});
    const render::UiDrawList theirs = other.frame().lists[0];
    for (const Layer below : {Layer::Content, Layer::Overlay, Layer::Tooltip}) {
        const render::UiFrame& frame = list.frame({&theirs, 1}, below);
        REQUIRE(frame.listCount == 4);
        CHECK(frame.lists[int(below) + 1].vertices == theirs.vertices);
    }
    const Canvas between = raster(list.frame({&theirs, 1}, Layer::Content));
    CHECK(between.blue(5, 5) == 1);  // the tooltip covers theirs
    CHECK(between.red(5, 5) == 0);
    CHECK(between.green(25, 5) == 1);  // theirs covers the content
    CHECK(between.red(25, 5) == 1);

    // With nothing of its own, theirs are still drawn; clips belong to their layer.
    fresh(list);
    list.push_clip({0, 0, 1, 1});
    list.set_layer(Layer::Overlay);
    CHECK(list.clip() == Rect{0, 0, 128, 128});
    CHECK(list.frame({&theirs, 1}, Layer::Tooltip).listCount == 1);
}

TEST_CASE("draw list: the same texture and clip make one command") {
    DrawList list;
    fresh(list);
    list.rect({0, 0, 10, 10}, kWhite);
    list.rounded_rect({20, 0, 10, 10}, Radii(3), kWhite);
    list.image(kTexel.view, {40, 0, 10, 10}, {0, 0}, {1, 1});
    list.line({0, 20}, {30, 40}, kWhite);
    CHECK(list.command_count() == 1);
    list.image(9, {0, 40, 10, 10}, {0, 0}, {1, 1});
    list.image(9, {20, 40, 10, 10}, {0, 0}, {1, 1});
    CHECK(list.command_count() == 2);
    list.image(9, {40, 40, 10, 10}, {0, 0}, {1, 1}, kWhite, true);  // another sampler
    CHECK(list.command_count() == 3);
    list.rect({0, 60, 10, 10}, kWhite);
    CHECK(list.command_count() == 4);
    list.push_clip({0, 0, 64, 64});
    list.rect({0, 0, 10, 10}, kWhite);
    CHECK(list.command_count() == 5);
    list.pop_clip();
    list.push_clip({0, 0, 128, 128});  // the same pixels as the window: still one command from here
    list.rect({0, 0, 10, 10}, kWhite);
    list.rect({0, 0, 10, 10}, kWhite);
    CHECK(list.command_count() == 6);
    check_indices(list.frame());
}

TEST_CASE("draw list: the 16-bit index limit splits the commands") {
    DrawList list;
    fresh(list, 1024, 1024);
    for (int i = 0; i < 40000; ++i) list.rect({float(i % 1000), float(i / 1000), 1, 1}, kWhite);
    CHECK(list.vertex_count() == 160000);
    CHECK(list.command_count() == 3);
    check_indices(list.frame());
    CHECK(draw(list).area() == doctest::Approx(40000));

    std::vector<Vec2> wave;
    for (int i = 0; i < 16384; ++i) wave.emplace_back(float(i) / 16.0f, i % 2 ? 100.0f : 110.0f);
    // One stroke is 65,552 vertices in three runs (the third starts a second command); two are 131,104 in three commands.
    fresh(list, 1024, 1024).polyline(wave, kWhite);
    CHECK(list.command_count() == 2);
    list.polyline(wave, kWhite);
    CHECK(list.command_count() == 3);
    CHECK(list.dropped() == 0);
    check_indices(list.frame());

    wave.emplace_back(0.0f, 0.0f);
    fresh(list).polyline(wave, kWhite);  // over kMaxPathPoints
    CHECK(list.dropped() == 1);
    CHECK(list.vertex_count() == 0);
}

TEST_CASE("draw list: the vertex cap drops shapes and counts them") {
    DrawList list;
    fresh(list);
    const std::size_t fit = DrawList::kMaxVertices / 4;
    for (std::size_t i = 0; i < fit + 10; ++i) list.rect({1, 1, 2, 2}, kWhite);
    CHECK(list.vertex_count() == DrawList::kMaxVertices);
    CHECK(list.dropped() == 10);
    check_indices(list.frame());
}

TEST_CASE("draw list: zero sizes draw nothing and bad numbers are counted, never drawn") {
    const float nan = std::numeric_limits<float>::quiet_NaN();
    const float inf = std::numeric_limits<float>::infinity();
    DrawList list;
    fresh(list);
    list.rect({10, 10, 0, 5}, kWhite);
    list.rect({10, 10, 5, -1}, kWhite);
    list.rounded_rect({10, 10, 0, 0}, Radii(3), kWhite);
    list.circle({10, 10}, 0, kWhite);
    list.border({10, 10, 5, 5}, {}, kWhite, 0);
    list.shadow({10, 10, 5, 5}, {}, 0, {0, 0}, kWhite);
    list.line({10, 10}, {10, 10}, kWhite);
    list.line({0, 0}, {10, 10}, kWhite, 0);
    list.polyline({}, kWhite);
    list.fill_convex({}, kWhite);
    const Vec2 flat[3] = {{0, 0}, {10, 10}, {20, 20}};
    list.fill_convex(flat, kWhite);
    list.fill_polygon(flat, kWhite);
    list.image(9, {0, 0, 0, 10}, {0, 0}, {1, 1});
    list.image(0, {0, 0, 10, 10}, {0, 0}, {1, 1});  // no texture
    list.nine_slice(9, {0, 0}, {0, 0, 10, 10}, {});
    list.checkerboard({0, 0, 10, 10}, 0, kWhite, kWhite);
    CHECK(list.vertex_count() == 0);
    CHECK(list.dropped() == 0);

    list.rect({nan, 0, 10, 10}, kWhite);
    list.rect({0, 0, inf, 10}, kWhite);
    list.rect({0, 0, 10, 10}, {nan, 0, 0, 1});
    list.rounded_rect({0, 0, 10, 10}, {nan, 0, 0, 0}, kWhite);
    list.border({0, 0, 10, 10}, {}, kWhite, nan);
    list.circle({nan, 0}, 5, kWhite);
    list.line({0, 0}, {nan, 1}, kWhite);
    list.cubic({0, 0}, {1, nan}, {2, 2}, {3, 3}, kWhite, 1);
    list.arc({0, 0}, 5, 0, inf, kWhite, 1);
    const Vec2 bad[3] = {{0, 0}, {10, 0}, {inf, 10}};
    list.fill_convex(bad, kWhite);
    list.fill_polygon(bad, kWhite);
    list.shadow({0, 0, 10, 10}, {}, inf, {0, 0}, kWhite);
    list.image(9, {0, 0, 10, 10}, {nan, 0}, {1, 1});
    list.nine_slice(9, {16, 16}, {0, 0, 10, 10}, {nan});
    list.checkerboard({0, 0, 10, 10}, nan, kWhite, kWhite);
    list.rect({0, 0, 3e9f, 10}, kWhite);
    list.push_clip({nan, 0, 10, 10});
    list.rect({0, 0, 10, 10}, kWhite);
    list.pop_clip();
    CHECK(list.vertex_count() == 0);
    CHECK(list.dropped() == 17);
    CHECK(list.frame().listCount == 0);

    // A list that was never begun, a window of no size and a scale that makes no sense draw nothing wrong.
    DrawList unused;
    unused.rect({0, 0, 10, 10}, kWhite);
    CHECK(unused.vertex_count() == 0);
    fresh(unused, 0, 0, nan).rect({0, 0, 10, 10}, kWhite);
    CHECK(unused.vertex_count() == 0);
    CHECK(unused.size().scale == 1);
}

TEST_CASE("draw list: pictures, nine slices and checkerboards") {
    DrawList list;
    SUBCASE("a picture keeps its coordinates and tint") {
        fresh(list).image(9, {4, 6, 10, 20}, {0.25f, 0.5f}, {0.75f, 1}, {1, 0, 0, 1}, true);
        const auto v = list.vertices(Layer::Content);
        REQUIRE(v.size() == 4);
        CHECK(v[0].u == 0.25f);
        CHECK(v[0].v == 0.5f);
        CHECK(v[2].u == 0.75f);
        CHECK(v[2].v == 1.0f);
        CHECK(v[1].color == 0xFF0000FFu);
        CHECK(list.commands(Layer::Content)[0].view == 9);
        CHECK(list.commands(Layer::Content)[0].nearest);
    }
    SUBCASE("nine slices keep the corners") {
        fresh(list).nine_slice(9, {32, 32}, {10, 10, 100, 50}, {8, 8, 8, 8});
        const auto v = list.vertices(Layer::Content);
        REQUIRE(v.size() == 36);
        CHECK(v[2].x == 18);
        CHECK(v[2].y == 18);
        CHECK(v[2].u == 0.25f);
        CHECK(v[34].x == 110);
        CHECK(v[34].y == 60);
        CHECK(v[34].u == 1.0f);
        CHECK(draw(list).area() == doctest::Approx(5000));
        // Too small for its insets: they shrink, and the empty middle is left out.
        fresh(list).nine_slice(9, {32, 32}, {10, 10, 8, 50}, {8, 8, 8, 8});
        CHECK(list.vertex_count() == 24);
        CHECK(draw(list).area() == doctest::Approx(400));
    }
    SUBCASE("a checkerboard fills its box with two colours") {
        fresh(list).checkerboard({0, 0, 40, 20}, 8, {1, 0, 0, 1}, {0, 1, 0, 1});
        const Canvas c = draw(list);
        CHECK(list.vertex_count() == 4 * 5 * 3);
        CHECK(c.red(0, 0) == 1);
        CHECK(c.green(8, 0) == 1);
        CHECK(c.green(0, 8) == 1);
        CHECK(c.red(8, 8) == 1);
        CHECK(c.red(39, 19) + c.green(39, 19) == 1);
        CHECK(c.red(0, 20) + c.green(0, 20) == 0);
    }
    SUBCASE("a checkerboard off the pixel grid has no gaps between its cells") {
        for (const float cell : {8.75f, 7.5f, 1.25f}) {
            CAPTURE(cell);
            fresh(list).checkerboard({10.5f, 0.25f, 35, 35}, cell, kWhite, kWhite);
            const Canvas c = draw(list);
            float least = 1;
            for (int y = 1; y < 35; ++y)
                for (int x = 11; x < 45; ++x) least = std::min(least, c.red(x, y));
            CHECK(least > 0.99f);
            CHECK(c.area() == doctest::Approx(35 * 35).epsilon(0.01));
        }
    }
    SUBCASE("a huge checkerboard with tiny cells stays bounded") {
        fresh(list, 4096, 4096).checkerboard({0, 0, 1e6f, 1e6f}, 1, kWhite, kWhite);
        CHECK(list.vertex_count() <= 4 * 17000);
        CHECK(list.vertex_count() > 0);
    }
}

TEST_CASE("draw list: a shadow fades out around its box") {
    DrawList list;
    fresh(list).shadow({32, 32, 64, 48}, Radii(8), 16, {0, 4}, kWhite);
    const Canvas c = draw(list);
    CHECK(c.red(64, 60) == doctest::Approx(1));  // inside
    CHECK(c.red(64, 22) == 0);                   // beyond half the blur, above the box moved by the offset
    float last = 1.0f;
    for (int y = 76; y < 93; ++y) {
        CHECK(c.red(64, y) <= last);
        last = c.red(64, y);
    }
    CHECK(c.red(64, 83) == doctest::Approx(0.5).epsilon(0.15));
    CHECK(c.red(64, 93) == 0);  // the box moved by 4 ends at 84, and half the blur is 8
    check_indices(list.frame());
}

TEST_CASE("draw list: glyph quads are placed in pixels on their page") {
    DrawList list;
    fresh(list, 128, 128, 2.0f);
    const GlyphQuad quads[3] = {
        {10, 20, 18, 32, 0.0f, 0.0f, 0.1f, 0.2f, 0xFFFFFFFFu, 0},
        {20, 20, 28, 32, 0.1f, 0.0f, 0.2f, 0.2f, 0xFF00FF00u, 0},
        {30, 20, 38, 32, 0.0f, 0.0f, 0.1f, 0.2f, 0xFFFFFFFFu, 1},
    };
    list.glyphs(std::span<const GlyphQuad>(quads), [](int page) { return std::uint32_t(20 + page); });
    REQUIRE(list.command_count() == 2);
    CHECK(list.commands(Layer::Content)[0].view == 20);
    CHECK(list.commands(Layer::Content)[1].view == 21);
    const auto v = list.vertices(Layer::Content);
    CHECK(v[0].x == 5);
    CHECK(v[0].y == 10);
    CHECK(v[6].u == 0.2f);
    CHECK(v[5].color == 0xFF00FF00u);
}

TEST_CASE("draw list: glyphs of a page without a picture get it after the flush") {
    DrawList list;
    list.begin({64, 64, 1.0f}, WhiteTexel{});  // no atlas yet: shapes have view 0 too and still keep their own command
    const GlyphQuad quads[3] = {{0, 0, 8, 8, 0, 0, 1, 1, 0xFFFFFFFFu, 0},
                                {8, 0, 16, 8, 0, 0, 1, 1, 0xFFFFFFFFu, 0},
                                {16, 0, 24, 8, 0, 0, 1, 1, 0xFFFFFFFFu, 1}};
    list.rect({0, 20, 4, 4}, kWhite);
    list.glyphs(std::span<const GlyphQuad>(quads), [](int) { return std::uint32_t(0); });
    list.rect({0, 30, 4, 4}, kWhite);
    REQUIRE(list.command_count() == 4);
    list.resolve_pages([](int page) { return std::uint32_t(page == 0 ? 30 : 0); });
    const auto& commands = list.commands(Layer::Content);
    CHECK(commands[0].view == 0);
    CHECK(commands[1].view == 30);
    CHECK(commands[1].indexCount == 12);
    CHECK(commands[2].view == 0);  // still no picture: the painter skips it
    CHECK(commands[3].view == 0);
    check_indices(list.frame());
    // The next frame starts with nothing waiting.
    fresh(list).rect({0, 0, 4, 4}, kWhite);
    list.resolve_pages([](int) { return std::uint32_t(99); });
    CHECK(list.commands(Layer::Content)[0].view == kTexel.view);
}

TEST_CASE("draw list: a hundred thousand rectangles") {
    DrawList list;
    const auto start = std::chrono::steady_clock::now();
    fresh(list, 1920, 1080);
    for (int i = 0; i < 100000; ++i) list.rect({float(i % 400) * 4, float(i / 400) * 4, 3, 3}, kWhite);
    const render::UiFrame& frame = list.frame();
    const double ms = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - start).count();
    MESSAGE("100000 rectangles: " << ms << " ms");
    CHECK(list.vertex_count() == 400000);
    CHECK(frame.lists[0].commandCount == 7);
    CHECK(ms < 2000);  // a safety net far above what it takes
}

TEST_CASE("draw list: many segments at once cover what as many lines cover, in commands of their own size") {
    DrawList list;
    fresh(list, 64, 64);
    const std::vector<Vec2> ends = {{2.0f, 10.5f}, {42.0f, 10.5f}, {20.5f, 0.0f}, {20.5f, 30.0f}};
    list.segments(ends, {10, 5}, kWhite, 1.0f);  // the offset is added to every end
    const Canvas picture = draw(list);
    CHECK(picture.red(32, 15) == doctest::Approx(1.0f));
    CHECK(picture.red(30, 20) == doctest::Approx(1.0f));
    CHECK(picture.red(32, 25) == 0.0f);
    CHECK(picture.area() == doctest::Approx(70.0f).epsilon(0.05));

    // More than one run: every index stays within its command.
    std::vector<Vec2> many;
    for (int i = 0; i < 9000; ++i) {
        many.push_back({1.0f, float(i % 60) + 0.5f});
        many.push_back({60.0f, float(i % 60) + 0.5f});
    }
    fresh(list, 64, 64).segments(many, {}, kWhite);
    CHECK(list.vertex_count() == 9000 * 8);
    check_indices(list.frame());

    // Out of the clip, of no length or no number: nothing.
    const float nan = std::numeric_limits<float>::quiet_NaN();
    const std::vector<Vec2> none = {{100, 0}, {100, 60}, {5, 5}, {5, 5}, {nan, 1}, {9, 9}};
    fresh(list, 64, 64).segments(none, {}, kWhite);
    CHECK(list.vertex_count() == 0);
}

TEST_CASE("draw list: triangles that share a side cover their area with no seam") {
    DrawList list;
    fresh(list, 64, 64);
    const std::vector<Vec2> corners = {{0, 0}, {20, 0}, {20, 20}, {0, 0}, {20, 20}, {0, 20}};
    list.triangles(corners, {8, 8}, kWhite);
    const Canvas picture = draw(list);
    CHECK(picture.area() == doctest::Approx(400.0f));
    CHECK(picture.red(18, 18) == 1.0f);

    std::vector<Vec2> many;
    for (int i = 0; i < 2500; ++i) many.insert(many.end(), corners.begin(), corners.begin() + 3);
    fresh(list, 64, 64).triangles(many, {}, kWhite);
    CHECK(list.vertex_count() == 2500 * 3);
    check_indices(list.frame());
    fresh(list, 64, 64).triangles(corners, {200, 0}, kWhite);
    CHECK(list.vertex_count() == 0);
}

TEST_CASE("draw list: a picture on a quad of any shape keeps its texture and its clip") {
    DrawList list;
    fresh(list, 64, 64);
    const std::array<Vec2, 4> corners = {Vec2{32, 4}, Vec2{60, 32}, Vec2{32, 60}, Vec2{4, 32}};
    const std::array<Vec2, 4> uv = {Vec2{0, 0}, Vec2{1, 0}, Vec2{1, 1}, Vec2{0, 1}};
    list.image_quad(9, corners, uv);
    REQUIRE(list.command_count() == 1);
    CHECK(list.frame().lists[0].commands[0].view == 9);
    CHECK(draw(list).area() == doctest::Approx(28.0f * 28.0f * 2.0f).epsilon(0.05));
    fresh(list, 64, 64).image_quad(0, corners, uv);  // no picture
    CHECK(list.vertex_count() == 0);
}
