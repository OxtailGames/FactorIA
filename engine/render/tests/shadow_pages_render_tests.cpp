// M127.1 on a GPU: the sun's virtual shadow maps (SceneSettings.shadowMethod "virtual"). The pages themselves (the grid, the
// pool, the budget, the dirty rectangles) are tested without a GPU in shadow_pages_tests.cpp.
#include "fa/scene/animation.h"
#include "test_util.h"

#include <algorithm>
#include <cmath>
#include <fstream>
#include <iterator>

using namespace fa;
using namespace fa::test;

namespace {

bool supported(Gfx& g) {
    if (g.renderer.supports("virtualShadows")) return true;
    MESSAGE("virtualShadows is not supported on this GPU: the test did not run");
    return false;
}

Entity add_camera(World& w, Vec3 pos, Vec3 rotation) {
    Entity cam = make(w, "cam", pos);
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 60;
    w.get<Transform>(cam)->rotation = rotation;
    return cam;
}
Entity add_mesh(World& w, const char* mesh, Vec3 pos, Color color, Vec3 scale = {1, 1, 1}) {
    Entity e = make(w, mesh, pos);
    w.get<Transform>(e)->scale = scale;
    auto& m = w.add<MeshRenderer>(e);
    m.mesh = mesh;
    m.color = color;
    return e;
}
Entity add_sun(World& w, Vec3 rotation, ShadowFilter filter = ShadowFilter::Pcf) {
    Entity e = make(w, "sun", {0, 5, 0});
    w.get<Transform>(e)->rotation = rotation;
    auto& l = w.add<Light>(e);
    l.type = LightType::Directional;
    l.intensity = 1.0f;
    l.castShadows = true;
    l.shadowFilter = filter;
    return e;
}

// A ground with cubes along the view, from 0 to 30 m, lit by a sun that casts.
struct Yard {
    World w;
    Entity cam{}, sun{}, cube{};
    explicit Yard(ShadowMethod method = ShadowMethod::Virtual) {
        cam = add_camera(w, {0, 4, 9}, {-22, 0, 0});
        w.settings().ambientLight = Color{0.12f, 0.12f, 0.14f, 1};
        w.settings().shadowMethod = method;
        w.settings().shadowCascades = 4;
        w.settings().shadowDistance = 60;
        add_mesh(w, "plane", {0, -0.5f, -30}, Color::hex(0xb8b8b8), {120, 1, 120});
        cube = add_mesh(w, "cube", {-2.5f, 0.5f, 0}, Color::hex(0xd8d8d8), {1.5f, 2, 1.5f});
        for (int i = 1; i < 4; ++i)
            add_mesh(w, "cube", {(i % 2 ? 2.5f : -2.5f), 0.5f, -7.0f * float(i)}, Color::hex(0xd8c8b8),
                     {1.5f, 2, 1.5f});
        sun = add_sun(w, {-40, -35, 0});
    }
};

// The picture once every page the camera asks for has been drawn (what a screenshot does).
Image settle(Gfx& g, World& w) {
    g.render(w);
    for (int round = 0; round < 4 && g.renderer.complete_shadow_pages() > 0; ++round) g.draw(w);
    return g.draw(w);
}
// The same with nothing kept from before: every page is drawn again.
Image fresh(Gfx& g, World& w) {
    w.bump_scene_generation();
    return settle(g, w);
}

// The number of pixels of rows y0..y1 that differ by more than `t` in any channel.
int differing(const Image& a, const Image& b, float t = 0.04f, int y0 = 0, int y1 = 180) {
    int n = 0;
    for (int y = y0; y < y1; ++y)
        for (int x = 0; x < a.width; ++x) {
            const Color p = a.pixel(x, y), q = b.pixel(x, y);
            if (std::fabs(p.r - q.r) > t || std::fabs(p.g - q.g) > t || std::fabs(p.b - q.b) > t) ++n;
        }
    return n;
}
float grey(const Image& img, int x, int y) {
    const Color c = img.pixel(x, y);
    return (c.r + c.g + c.b) / 3.0f;
}

}  // namespace

TEST_CASE("virtual shadows: off by default, and a scene that asked for them and went back draws the same picture") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    CHECK(SceneSettings{}.shadowMethod == ShadowMethod::Cascades);
    Yard y(ShadowMethod::Cascades);
    const Image before = g.render(y.w);
    const RenderStats off = g.renderer.stats();
    CHECK(off.shadowPagesResident == 0);
    CHECK(off.shadowPagesAsked == 0);
    CHECK(off.shadowPagesDrawn == 0);
    y.w.settings().shadowMethod = ShadowMethod::Virtual;
    settle(g, y.w);
    y.w.settings().shadowMethod = ShadowMethod::Cascades;
    const Image after = g.render(y.w);
    CHECK(differing(before, after, 0.0f) == 0);
    CHECK(g.renderer.stats().drawCalls == off.drawCalls);
    CHECK(g.renderer.stats().shadowPagesDrawn == 0);
}

TEST_CASE("virtual shadows: a simple scene looks as it does with cascades, and a still one draws no page") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Yard y;
    const Image paged = settle(g, y.w);
    const Image again = g.render(y.w);
    const RenderStats still = g.renderer.stats();
    CHECK(differing(paged, again, 0.0f) == 0);
    CHECK(still.shadowPagesResident > 0);
    CHECK(still.shadowPagesAsked > 0);
    CHECK(still.shadowPagesDrawn == 0);
    CHECK(still.shadowPagesMissing == 0);
    y.w.settings().shadowMethod = ShadowMethod::Cascades;
    const Image cascades = g.render(y.w);
    y.w.get<Light>(y.sun)->castShadows = false;
    const Image plain = g.render(y.w);
    // There are shadows to compare, and the two methods agree but for their edges: under 0.7 % of the picture.
    CHECK(differing(paged, plain, 0.08f) > 250);
    MESSAGE("pixels that differ from the cascades: " << differing(paged, cascades, 0.08f));
    CHECK(differing(paged, cascades, 0.08f) < 400);
}

TEST_CASE("virtual shadows: the edge of a shadow is where the light says, near the camera and 200 m from it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    for (float height : {10.0f, 200.0f}) {
        CAPTURE(height);
        World w;
        add_camera(w, {0, height, 0}, {-90, 0, 0});  // straight down: +x to the right
        w.settings().ambientLight = Color{0.15f, 0.15f, 0.15f, 1};
        w.settings().shadowMethod = ShadowMethod::Virtual;
        w.settings().shadowDistance = 400;
        add_mesh(w, "plane", {0, 0, 0}, Color::hex(0xc8c8c8), {600, 1, 600});
        // A thin slab a tenth of the height up, its right edge left of the middle; the sun travels to +x at 45 degrees.
        const float h = height * 0.1f, t = height * 0.005f, right = -0.8f * h;
        add_mesh(w, "cube", {right - height * 0.2f, h + 0.5f * t, 0}, Color::hex(0x808080),
                 {height * 0.4f, t, height * 0.8f});
        add_sun(w, {-45, -90, 0});
        const Image img = settle(g, w);
        const float edge = right + h + t;  // where the ray over the slab's upper right edge meets the ground
        const float pixel = 2.0f * height * std::tan(radians(30.0f)) / float(img.height);
        const float expected = float(img.width) * 0.5f + edge / pixel;  // in pixels, from the left
        const int y = img.height / 2;
        const float dark = grey(img, int(expected) - 6, y), lit = grey(img, int(expected) + 12, y);
        REQUIRE(lit - dark > 0.2f);
        float found = -1;
        for (int x = int(expected) - 6; x < int(expected) + 12; ++x) {
            const float a = grey(img, x, y), b = grey(img, x + 1, y), mid = 0.5f * (dark + lit);
            if (a <= mid && b > mid) {
                found = float(x) + 0.5f + (mid - a) / (b - a);
                break;
            }
        }
        CAPTURE(expected);
        CAPTURE(found);
        CHECK(std::fabs(found - expected) <= 1.5f);
        // ... and it is sharp: from a fifth to four fifths of the way takes at most three pixels.
        int soft = 0;
        for (int x = int(expected) - 6; x < int(expected) + 12; ++x) {
            const float v = (grey(img, x, y) - dark) / (lit - dark);
            if (v > 0.2f && v < 0.8f) ++soft;
        }
        CHECK(soft <= 3);
    }
}

TEST_CASE("virtual shadows: no seam where a page or a level ends, lit or in shadow") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    for (ShadowFilter filter : {ShadowFilter::Hard, ShadowFilter::Pcf, ShadowFilter::Pcss}) {
        CAPTURE(int(filter));
        World w;
        add_camera(w, {0, 3, 8}, {-12, 0, 0});  // the ground up to the horizon: many levels of pages
        w.settings().ambientLight = Color{0.2f, 0.2f, 0.2f, 1};
        w.settings().shadowMethod = ShadowMethod::Virtual;
        w.settings().shadowDistance = 200;
        add_mesh(w, "plane", {0, -0.5f, -250}, Color::hex(0xc0c0c0), {600, 1, 600});
        const Entity sun = add_sun(w, {-70, 20, 0}, filter);
        const Image lit = settle(g, w);
        w.get<Light>(sun)->castShadows = false;
        const Image plain = g.render(w);
        CHECK(differing(lit, plain, 0.02f, 90, 180) == 0);  // the receiver does not shadow itself, nor at any edge
        w.get<Light>(sun)->castShadows = true;
        // A roof over everything, out of the picture: the whole ground has one value.
        add_mesh(w, "cube", {0, 60, -150}, Color::white(), {700, 1, 700});
        const Image covered = settle(g, w);
        // ... which is the one the cascades give the ground when all of it is in shadow, and darker than in the sun.
        w.settings().shadowMethod = ShadowMethod::Cascades;
        w.settings().shadowCascades = 4;
        const Image reference = g.render(w);
        CHECK(grey(covered, 160, 150) < grey(plain, 160, 150) - 0.2f);
        CHECK(differing(covered, reference, 0.02f, 100, 180) == 0);
    }
}

TEST_CASE("virtual shadows: a caster that moves, hides or goes leaves no old shadow") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Yard y;
    const Image first = settle(g, y.w);
    y.w.get<Transform>(y.cube)->position.x += 2.0f;
    const Image moved = settle(g, y.w);
    CHECK(differing(first, moved) > 100);
    CHECK(differing(moved, fresh(g, y.w)) <= 4);
    y.w.set_active(y.cube, false);
    const Image hidden = settle(g, y.w);
    CHECK(differing(moved, hidden) > 100);
    CHECK(differing(hidden, fresh(g, y.w)) <= 4);
    y.w.set_active(y.cube, true);
    y.w.get<MeshRenderer>(y.cube)->mesh = "sphere";
    const Image sphere = settle(g, y.w);
    CHECK(differing(sphere, fresh(g, y.w)) <= 4);
    y.w.destroy(y.cube);
    const Image gone = settle(g, y.w);
    CHECK(differing(sphere, gone) > 100);
    CHECK(differing(gone, fresh(g, y.w)) <= 4);
    y.w.get<Transform>(y.sun)->rotation = {-55, 40, 0};  // the light turns: every page again
    const Image turned = settle(g, y.w);
    CHECK(differing(gone, turned) > 100);
    CHECK(differing(turned, fresh(g, y.w)) <= 4);
}

TEST_CASE("virtual shadows: the grid is fixed in the world, through camera steps and a shift of the origin") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Yard y;
    const Image first = settle(g, y.w);
    Transform* cam = y.w.get<Transform>(y.cam);
    cam->position.x += 0.001f;
    const Image nudged = settle(g, y.w);
    CHECK(differing(first, nudged, 0.1f) <= 60);  // no shimmer
    cam->position = {6.0f, 4, 2};
    settle(g, y.w);
    cam->position = {0, 4, 9};
    CHECK(differing(first, settle(g, y.w)) <= 4);  // there and back: the same pages in the same places
    CHECK(differing(first, fresh(g, y.w)) <= 4);   // two runs
    y.w.rebase({4096.0f, 0.0f, 0.0f});
    const Image shifted = g.render(y.w);
    CHECK(g.renderer.stats().shadowPagesDrawn == 0);  // the pages stay
    CHECK(differing(first, shifted, 0.08f) <= 300);
}

TEST_CASE("virtual shadows: with too few pages the shadows get coarser and never have holes") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Yard y;
    y.w.settings().shadowPageBias = -2;  // pages four times finer than the pixels: many of them
    const Image whole = settle(g, y.w);
    const int asked = g.renderer.stats().shadowPagesAsked;
    CHECK(g.renderer.stats().shadowPagesBias == 0.0f);
    y.w.settings().shadowPageBudget = 64;
    Image few = fresh(g, y.w);
    for (int i = 0; i < 40; ++i) few = g.render(y.w);
    const RenderStats s = g.renderer.stats();
    CAPTURE(asked);
    REQUIRE(asked > 64);
    CHECK(s.shadowPagesResident <= 64);
    CHECK(s.shadowPagesBias > 0.0f);
    // What is in shadow with every page is still in shadow: the lit pixels that were dark are those of the edges.
    int holes = 0;
    for (int py = 0; py < whole.height; ++py)
        for (int px = 0; px < whole.width; ++px)
            if (grey(few, px, py) > grey(whole, px, py) + 0.15f) ++holes;
    CHECK(holes < 600);
}

TEST_CASE("virtual shadows: render.debug_view shadowPages paints the level of the page each pixel reads") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Yard y;
    const Image plain = settle(g, y.w);
    g.renderer.set_debug_view(DebugView::ShadowPages);
    const Image debug = settle(g, y.w);
    g.renderer.set_debug_view(DebugView::None);
    CHECK(differing(plain, debug, 0.1f, 100, 180) > 5000);
}

TEST_CASE("virtual shadows: camera.capture draws every page its picture needs, the same twice") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Yard y;
    const Image frame = settle(g, y.w);
    Renderer::CameraCapture spec;
    spec.camera = y.cam;
    spec.width = frame.width;
    spec.height = frame.height;
    Image first, second;
    std::string error;
    y.w.bump_scene_generation();  // nothing kept: the capture alone asks for the pages and draws them
    REQUIRE_MESSAGE(g.renderer.capture_camera(y.w, spec, first, &error), error);
    REQUIRE_MESSAGE(g.renderer.capture_camera(y.w, spec, second, &error), error);
    CHECK(differing(first, second, 0.0f) == 0);
    CHECK(differing(first, frame) <= 60);
}

TEST_CASE("virtual shadows: a skinned caster that bends leaves no shadow of the pose before") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    std::ifstream in(std::string(FA_REPO_ROOT) + "/engine/render/tests/data/skinned_two_bone.gltf", std::ios::binary);
    const std::string text((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    REQUIRE(fs::write_text("assets/rig.gltf", text).ok());
    World w;
    add_camera(w, {0.5f, 2.5f, 3.5f}, {-28, 0, 0});
    w.settings().ambientLight = Color{0.12f, 0.12f, 0.14f, 1};
    w.settings().shadowMethod = ShadowMethod::Virtual;
    w.settings().shadowDistance = 30;
    add_mesh(w, "plane", {0, -0.01f, 0}, Color::hex(0xb0b0b0), {20, 1, 20});
    add_sun(w, {-40, 25, 0});
    Entity rig = make(w, "rig", {0, 0, 0});
    w.add<MeshRenderer>(rig).mesh = "assets/rig.gltf";
    w.add<Animator>(rig).clip = "Bend";
    update_animators(w, 0.0f);
    const Image straight = settle(g, w);
    update_animators(w, 0.5f);  // the tip turns 45 degrees: the box of the model may stay, its pose does not
    const Image bent = settle(g, w);
    CHECK(differing(straight, bent) > 50);
    CHECK(differing(bent, fresh(g, w)) <= 4);
}
