// What is drawn over the scene: the overlay's picture against the one Dear ImGui drew of the same shapes, and the
// layer that keeps the outlines of the whole world.
#include <algorithm>
#include <cmath>
#include <functional>
#include <vector>

#include "../../toolui/tests/raster.h"
#include "../../toolui/tests/widgets_test_support.h"
#include "alloc_count.h"
#include "doctest.h"
#include "fa/scene/components.h"
#include "fa/scene/world.h"
#include "fa/toolui/paint.h"
#include "imgui.h"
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

// The same shapes as Dear ImGui draws them, rasterized the same way.
toolui_test::Canvas imgui_pixels(const std::function<void(ImDrawList&)>& draw) {
    ImGuiContext* const before = ImGui::GetCurrentContext();
    ImGuiContext* const own = ImGui::CreateContext();
    ImGui::SetCurrentContext(own);
    ImGuiIO& io = ImGui::GetIO();
    io.IniFilename = nullptr;
    io.LogFilename = nullptr;
    io.DisplaySize = ImVec2(800, 600);
    io.DeltaTime = 1.0f / 60.0f;
    io.BackendFlags |= ImGuiBackendFlags_RendererHasTextures;
    ImGui::GetStyle().AntiAliasedLinesUseTex = false;  // the textured lines cannot be read without the texture
    ImGui::NewFrame();
    draw(*ImGui::GetForegroundDrawList());
    ImGui::Render();
    const ImDrawData& data = *ImGui::GetDrawData();
    std::vector<std::vector<render::UiVertex>> vertices;
    std::vector<std::vector<render::UiDrawCommand>> commands;
    std::vector<render::UiDrawList> lists;
    for (const ImDrawList* from : data.CmdLists) {
        auto& v = vertices.emplace_back();
        for (const ImDrawVert& in : from->VtxBuffer) v.push_back({in.pos.x, in.pos.y, in.uv.x, in.uv.y, in.col});
        auto& c = commands.emplace_back();
        for (const ImDrawCmd& in : from->CmdBuffer) {
            render::UiDrawCommand out;
            out.clipMaxX = 800;
            out.clipMaxY = 600;
            out.indexOffset = in.IdxOffset;
            out.indexCount = in.ElemCount;
            out.vertexOffset = in.VtxOffset;
            c.push_back(out);
        }
        lists.push_back({v.data(), int(v.size()), from->IdxBuffer.Data, from->IdxBuffer.Size, c.data(), int(c.size())});
    }
    render::UiFrame frame;
    frame.displayWidth = 800;
    frame.displayHeight = 600;
    frame.lists = lists.data();
    frame.listCount = int(lists.size());
    toolui_test::Canvas out = toolui_test::raster(frame);
    ImGui::DestroyContext(own);
    ImGui::SetCurrentContext(before);
    return out;
}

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
void same_picture(const std::function<void(SceneOverlay&)>& now, const std::function<void(ImDrawList&)>& before) {
    Painted painted;
    now(painted.overlay);
    const toolui_test::Canvas a = painted.pixels();
    const toolui_test::Canvas b = imgui_pixels(before);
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

TEST_CASE("scene overlay: the toolkit draws the shapes where Dear ImGui drew them") {
    const Color white = Color::rgba8(255, 255, 255);
    const Color veil = Color::rgba8(255, 255, 255, 150);
    const ImU32 iwhite = IM_COL32(255, 255, 255, 255), iveil = IM_COL32(255, 255, 255, 150);
    SUBCASE("lines") {
        same_picture(
            [&](SceneOverlay& o) {
                o.line({10, 10}, {150, 40}, white);
                o.line({10, 60}, {150, 60}, white, 2.0f);
                o.line({200.5f, 20}, {260.25f, 190}, white, 3.0f);
            },
            [&](ImDrawList& d) {
                d.AddLine({10, 10}, {150, 40}, iwhite);
                d.AddLine({10, 60}, {150, 60}, iwhite, 2.0f);
                d.AddLine({200.5f, 20}, {260.25f, 190}, iwhite, 3.0f);
            });
    }
    SUBCASE("outlines") {
        const Vec2 star[5] = {{300, 40}, {330, 130}, {260, 70}, {350, 75}, {275, 135}};
        const ImVec2 istar[5] = {{300, 40}, {330, 130}, {260, 70}, {350, 75}, {275, 135}};
        same_picture(
            [&](SceneOverlay& o) {
                o.quad({20, 20}, {120.5f, 30}, {110, 100.25f}, {15, 90}, white);
                o.rect({140, 20}, {200, 80}, white);
                o.rect({140, 100}, {230, 160}, white, 2.0f);
                o.circle({80, 200}, 40, white);
                o.circle({200, 220}, 6, white, 2.0f);
                o.polyline(star, white, 1.5f, true);
            },
            [&](ImDrawList& d) {
                d.AddQuad({20, 20}, {120.5f, 30}, {110, 100.25f}, {15, 90}, iwhite);
                d.AddRect({140, 20}, {200, 80}, iwhite);
                d.AddRect({140, 100}, {230, 160}, iwhite, 0.0f, 2.0f);
                d.AddCircle({80, 200}, 40, iwhite);
                d.AddCircle({200, 220}, 6, iwhite, 0, 2.0f);
                d.AddPolyline(istar, 5, iwhite, 1.5f, ImDrawFlags_Closed);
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
            [&](ImDrawList& d) {
                d.AddRectFilled({10, 10}, {90, 60}, iveil);
                d.AddRectFilled({100, 10}, {180, 60}, iwhite, 6.0f);
                d.AddQuadFilled({20, 80}, {120, 90}, {100, 150}, {30, 140}, iveil);
                d.AddTriangleFilled({150, 80}, {230, 100}, {170, 160}, iwhite);
                d.AddCircleFilled({300, 120}, 30, iwhite);
                d.AddCircleFilled({300, 200}, 4, iwhite);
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
        const ImU32 green = IM_COL32(80, 255, 120, 150);
        same_picture([&](SceneOverlay& o) { o.kept(layer.picture(flat_camera(), {}, 1.0f, {}, {400, 300})); },
                     [&](ImDrawList& d) {
                         d.AddQuad({60, 120}, {140, 120}, {140, 80}, {60, 80}, green);
                         d.AddCircle({260, 170}, 35, green);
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
