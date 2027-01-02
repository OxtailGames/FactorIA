// M127.1 on a GPU: the sun's virtual shadow maps (SceneSettings.shadowMethod "virtual"). The pages themselves (the grid, the
// pool, the budget, the dirty rectangles) are tested without a GPU in shadow_pages_tests.cpp.
#include "fa/core/log.h"
#include "fa/core/image.h"
#include "fa/scene/animation.h"
#include "fa/scene/terrain.h"
#include "test_util.h"

#include <algorithm>
#include <cmath>
#include <fstream>
#include <functional>
#include <iterator>
#include <mutex>

#include "../../audio/tests/alloc_counter.h"
#include "morph.h"
#include "render_internal.h"
#include "render_scene.h"
#include "renderer_test_access.h"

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
        std::string row;
        for (int x = int(expected) - 6; x < int(expected) + 12; ++x) row += " " + std::to_string(grey(img, x, y));
        CHECK_MESSAGE(std::fabs(found - expected) <= 1.5f, "the row from x = ", int(expected) - 6, ":", row);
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
    CHECK(differing(first, fresh(g, y.w)) <= 4);
    CHECK(differing(fresh(g, y.w), fresh(g, y.w), 0.0f) == 0);  // two runs: the same picture
    // A shifted origin keeps the pages but not every pixel: the picture's own positions are floats around another zero (the
    // cascades move more pixels than the pages do here).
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
    // A capture draws pictures of its own between two frames: the next frame still counts the pages it asks for.
    settle(g, y.w);
    CHECK(g.renderer.stats().shadowPagesAsked > 0);
    CHECK(g.renderer.stats().shadowPagesMissing == 0);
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

namespace {

// After `change`, pages are drawn again, and the picture is the one a world with nothing kept draws.
void check_redrawn(Gfx& g, World& w, const std::function<void()>& change, const char* what) {
    CAPTURE(std::string(what));
    const Image before = settle(g, w);
    change();
    g.render(w);
    CHECK(g.renderer.stats().shadowPagesDrawn > 0);
    const Image kept = settle(g, w);
    const Image anew = fresh(g, w);
    CHECK(differing(before, anew) > 20);  // the change shows
    CHECK(differing(kept, anew) <= 4);
}

// Warnings that name virtual shadows, while alive.
struct VsmWarnings {
    struct Count {
        std::mutex mu;
        int n = 0;
    };
    std::shared_ptr<Count> shared = std::make_shared<Count>();
    int id;
    VsmWarnings()
        : id(add_log_sink([c = shared](const LogEntry& e) {
              if (e.level < LogLevel::Warn || e.message.find("\"virtual\" is not available") == std::string::npos)
                  return;
              std::lock_guard<std::mutex> lk(c->mu);
              ++c->n;
          })) {}
    ~VsmWarnings() { remove_log_sink(id); }
    VsmWarnings(const VsmWarnings&) = delete;
    VsmWarnings& operator=(const VsmWarnings&) = delete;
    int count() const {
        std::lock_guard<std::mutex> lk(shared->mu);
        return shared->n;
    }
};

// A second camera where the first one is, that leaves out the entities tagged "big".
Entity add_masked_camera(World& w, Entity like) {
    const Entity cam = make(w, "masked", w.get<Transform>(like)->position);
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 60;
    c.primary = false;
    c.hideTags = Json::array({"big"});
    w.get<Transform>(cam)->rotation = w.get<Transform>(like)->rotation;
    return cam;
}

Image capture(Gfx& g, World& w, Entity camera) {
    Renderer::CameraCapture spec;
    spec.camera = camera;
    spec.width = 320;
    spec.height = 180;
    Image out;
    std::string error;
    REQUIRE_MESSAGE(g.renderer.capture_camera(w, spec, out, &error), error);
    return out;
}

// A quad in the XY plane whose top edge goes 1.5 m up with its only morph target.
render::PreparedMesh morph_flag() {
    render::PreparedMesh m;
    render::PreparedPart part;
    const float xy[4][2] = {{-0.8f, -0.8f}, {0.8f, -0.8f}, {0.8f, 0.8f}, {-0.8f, 0.8f}};
    for (const auto& p : xy) {
        render::MeshVertex v{};
        v.px = p[0];
        v.py = p[1];
        v.nz = 1.0f;
        v.tx = 1.0f;
        part.verts.push_back(v);
    }
    part.idx = {0, 1, 2, 0, 2, 3};
    part.material.bmin = {-0.8f, -0.8f, 0.0f};
    part.material.bmax = {0.8f, 0.8f, 0.0f};
    part.material.doubleSided = true;
    auto d = std::make_shared<render::MorphData>();
    d->names = {"up"};
    d->targets = 1;
    d->vertices = 4;
    d->positions.assign(12, 0.0f);
    d->positions[7] = d->positions[10] = 1.5f;
    d->defaultWeights = {0.0f};
    part.morph = d;
    m.parts.push_back(std::move(part));
    m.bmin = {-0.8f, -0.8f, 0.0f};
    m.bmax = {0.8f, 0.8f, 0.0f};
    return m;
}

}  // namespace

TEST_CASE("virtual shadows: two cameras with different masks each get the shadows of what they draw") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Yard y;
    y.w.info(y.cube).tags = {"big"};
    const Entity masked = add_masked_camera(y.w, y.cam);
    const Image main = settle(g, y.w);
    y.w.bump_scene_generation();
    const Image without = capture(g, y.w, masked);  // the masked camera asks first
    CHECK(differing(main, settle(g, y.w)) <= 4);    // ... and the screen still has the big cube's shadow
    CHECK(differing(without, capture(g, y.w, masked), 0.0f) == 0);
    y.w.destroy(y.cube);
    y.w.bump_scene_generation();
    CHECK(differing(without, capture(g, y.w, masked)) <= 4);  // as in a world that never had it
    CHECK(differing(without, main) > 200);
}

TEST_CASE("virtual shadows: a render texture camera has its own pages and the screen keeps its picture") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Yard y;
    y.w.info(y.cube).tags = {"big"};
    const Image alone = settle(g, y.w);
    const int pages = g.renderer.stats().shadowPagesResident;
    const Entity second = add_masked_camera(y.w, y.cam);
    Camera& c = *y.w.get<Camera>(second);
    c.primary = true;
    c.renderTarget = "map";
    c.renderTargetSize = Vec2{160, 90};
    const Image withTarget = settle(g, y.w);
    CHECK(differing(alone, withTarget) <= 4);
    CHECK(g.renderer.stats().shadowPagesResident > pages);
    CHECK(g.renderer.stats().shadowPagesMissing == 0);
}

TEST_CASE("virtual shadows: split screen with too few pages leaves neither half without shadows") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Yard y;
    y.w.settings().shadowPageBias = -2;
    y.w.get<Camera>(y.cam)->viewport = Rect{0, 0, 0.5f, 1};
    const Entity other = add_masked_camera(y.w, y.cam);
    Camera& c = *y.w.get<Camera>(other);
    c.primary = true;
    c.viewport = Rect{0.5f, 0, 0.5f, 1};
    c.hideTags = Json::array();
    const Image whole = settle(g, y.w);
    y.w.settings().shadowPageBudget = 64;
    Image few = fresh(g, y.w);
    for (int i = 0; i < 40; ++i) few = g.render(y.w);
    CHECK(g.renderer.stats().shadowPagesResident <= 64);
    int leftHoles = 0, rightHoles = 0;
    for (int py = 0; py < whole.height; ++py)
        for (int px = 0; px < whole.width; ++px)
            if (grey(few, px, py) > grey(whole, px, py) + 0.15f) ++(px < whole.width / 2 ? leftHoles : rightHoles);
    MESSAGE("lit pixels that were in shadow: " << leftHoles << " left, " << rightHoles << " right");
    CHECK(leftHoles < 600);
    CHECK(rightHoles < 600);
}

TEST_CASE("virtual shadows: a camera forgotten after a while takes its pages with it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Yard y;
    settle(g, y.w);
    y.w.settings().shadowMethod = ShadowMethod::Cascades;
    for (int i = 0; i < 130; ++i) g.draw(y.w);
    y.w.destroy(y.cube);  // while nothing is kept of what each page showed
    y.w.settings().shadowMethod = ShadowMethod::Virtual;
    const Image back = settle(g, y.w);
    CHECK(differing(back, fresh(g, y.w)) <= 4);
}

TEST_CASE("virtual shadows: a GPU that cannot gets the cascades' picture and one warning") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Yard y(ShadowMethod::Cascades);
    const Image cascades = g.render(y.w);
    y.w.settings().shadowMethod = ShadowMethod::Virtual;
    VsmWarnings warnings;
    const int was = RendererTestAccess::set_virtual_shadows_support(g.renderer, -1);
    const Image one = g.render(y.w);
    const Image two = g.render(y.w);
    RendererTestAccess::set_virtual_shadows_support(g.renderer, was);
    CHECK(warnings.count() == 1);
    CHECK(differing(cascades, one, 0.0f) == 0);
    CHECK(differing(cascades, two, 0.0f) == 0);
    CHECK(g.renderer.stats().shadowPagesResident == 0);
}

TEST_CASE("virtual shadows: a still scene uploads no page table and allocates no more than with cascades") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Yard y;
    settle(g, y.w);
    for (int i = 0; i < 20; ++i) g.draw(y.w);  // past the pools' first frames
    const std::uint64_t rows = RendererTestAccess::kept_rows_written(g.renderer);
    const auto frame_allocations = [&] {
        std::size_t least = std::size_t(-1);
        for (int i = 0; i < 8; ++i) {
            const audio_test::AllocCounter::Scope scope;
            g.renderer.begin_frame();
            g.renderer.render_world(y.w, 0.0f);
            g.renderer.end_frame();
            least = std::min(least, scope.count());
        }
        return least;
    };
    const std::size_t paged = frame_allocations();
    CHECK(RendererTestAccess::kept_rows_written(g.renderer) == rows);
    CHECK(g.renderer.stats().shadowPagesDrawn == 0);
    y.w.settings().shadowMethod = ShadowMethod::Cascades;
    for (int i = 0; i < 20; ++i) g.draw(y.w);
    const std::size_t plain = frame_allocations();
    MESSAGE("allocations of a still frame: " << paged << " with pages, " << plain << " with cascades");
    if constexpr (audio_test::AllocCounter::available) CHECK(paged <= plain);
    // Another place of the camera asks for other pages: the table goes up again.
    y.w.settings().shadowMethod = ShadowMethod::Virtual;
    settle(g, y.w);
    const std::uint64_t again = RendererTestAccess::kept_rows_written(g.renderer);
    y.w.get<Transform>(y.cam)->position = {6, 4, 4};
    settle(g, y.w);
    CHECK(RendererTestAccess::kept_rows_written(g.renderer) > again);
}

TEST_CASE("virtual shadows: a change of mesh or of a cut-out's threshold redraws the shadow") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Yard y;
    check_redrawn(g, y.w, [&] { y.w.get<MeshRenderer>(y.cube)->mesh = "sphere"; }, "mesh");
    // A leaf card: its left half has alpha 0.6, so a cut-out threshold of 0.8 takes it away.
    Image leaf;
    leaf.width = leaf.height = 16;
    leaf.rgba.assign(16 * 16 * 4, 255);
    for (int py = 0; py < 16; ++py)
        for (int px = 0; px < 8; ++px) leaf.rgba[std::size_t(py * 16 + px) * 4 + 3] = 153;
    const std::vector<std::uint8_t> leafPng = encode_png(leaf);
    REQUIRE(
        fs::write_bytes(fs::path_to_utf8(g.projectDir / "assets/vsm_leaf.png"), leafPng.data(), leafPng.size()).ok());
    const Entity card = make(y.w, "card", {0, 2, 0});
    auto& s = y.w.add<Sprite>(card);
    s.texture = "assets/vsm_leaf.png";
    s.size = {3, 3};
    y.w.add<Billboard>(card);
    check_redrawn(g, y.w, [&] { y.w.get<Billboard>(card)->alphaCutoff = 0.8f; }, "cutout");
}

TEST_CASE("virtual shadows: a morph weight and a level of detail redraw the shadow") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    if (!RendererTestAccess::find_mesh(g.renderer, "assets/vsm_flag.gltf")) {
        render::PreparedMesh mesh = morph_flag();
        REQUIRE(RendererTestAccess::adopt_mesh(g.renderer, "assets/vsm_flag.gltf", mesh));
    }
    Yard y;
    const Entity flag = add_mesh(y.w, "assets/vsm_flag.gltf", {0, 1, 0}, Color::hex(0xd8d8d8));
    check_redrawn(
        g, y.w,
        [&] {
            MorphWeights& m = y.w.add<MorphWeights>(flag);
            m.names = Json::array({"up"});
            m.weights.push_back(1.0f);
        },
        "morph");
    // A group that hands over to a proxy sphere beyond its threshold: a small box before, a ball after.
    const Entity group = make(y.w, "group", {1.5f, 1.5f, 1});
    y.w.get<Transform>(group)->scale = {2, 2, 2};
    auto& lod = y.w.add<LodGroup>(group);
    lod.hlodProxy = "sphere";
    lod.hlodThreshold = 60.0f;
    const Entity kid = add_mesh(y.w, "cube", {0, 0, 0}, Color::hex(0xd8d8d8), {0.3f, 0.3f, 0.3f});
    y.w.set_parent(kid, group);
    check_redrawn(g, y.w, [&] { y.w.get<LodGroup>(group)->hlodThreshold = 2.0f; }, "level of detail");
}

TEST_CASE("virtual shadows: plants in the wind draw their pages again, and terrain edits do") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    write_wind_bar_gltf("assets/vsm_bar.gltf", true, 1.0f);
    Yard y;
    const Entity bar = add_mesh(y.w, "assets/vsm_bar.gltf", {0, 0.5f, 2}, Color::hex(0xd8d8d8), {2, 2, 2});
    y.w.get<MeshRenderer>(bar)->windStrength = 1.0f;
    settle(g, y.w);
    g.render(y.w);
    CHECK(g.renderer.stats().shadowPagesDrawn > 0);  // every frame, while it is windy
    check_redrawn(g, y.w, [&] { y.w.advance_clock(0.35); }, "wind");

    World w;
    add_camera(w, {0, 20, 40}, {-28, 0, 0});
    w.settings().ambientLight = Color{0.12f, 0.12f, 0.14f, 1};
    w.settings().shadowMethod = ShadowMethod::Virtual;
    w.settings().shadowDistance = 100;
    add_sun(w, {-25, 60, 0});
    GrayImage16 flat;
    flat.width = flat.height = 129;
    flat.sixteenBit = true;
    flat.samples.assign(std::size_t(129) * 129, std::uint16_t(1000));
    const auto png = encode_png_gray16(flat);
    const std::string file = fs::path_to_utf8(g.projectDir / "assets/vsm_flat.png");
    REQUIRE(fs::write_bytes(file, png.data(), png.size()).ok());
    const Entity ground = make(w, "ground", {0, 0, 0});
    auto& t = w.add<Terrain3D>(ground);
    t.heightmap = file;
    t.size = {64.0f, 64.0f};
    t.heightScale = 20.0f;
    check_redrawn(
        g, w,
        [&] {
            std::string problem;
            auto heights = w.terrain().heights(w, ground, &problem);
            REQUIRE(heights);
            const TerrainRect rect{50, 50, 70, 70};
            for (int r = rect.r0; r <= rect.r1; ++r)
                for (int c = rect.c0; c <= rect.c1; ++c) heights->set(c, r, 40000);
            heights->mark_dirty(rect);
        },
        "terrain");
}

TEST_CASE("virtual shadows: glass with nothing opaque behind it takes the shadows the cascades draw, and fog too") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    World w;
    add_camera(w, {0, 4, 9}, {-30, 0, 0});
    w.settings().ambientLight = Color{0.12f, 0.12f, 0.14f, 1};
    w.settings().shadowMethod = ShadowMethod::Virtual;
    w.settings().shadowCascades = 4;
    w.settings().shadowDistance = 400;  // the coarsest level is then metres a texel
    const Entity glass = add_mesh(w, "plane", {0, -0.5f, -30}, Color{0.8f, 0.8f, 0.8f, 0.7f}, {120, 1, 120});
    // The casters are above the picture: no opaque pixel asks for a page.
    for (int i = 0; i < 5; ++i)
        add_mesh(w, "cube", {float(i) * 2.5f - 5.0f, 12.0f, -float(i) * 2.5f}, Color::hex(0xd8d8d8),
                 {2.4f, 0.2f, 2.4f});
    // A few pixels far from every shadow: a camera that draws nothing opaque has no depth image, and so no fog.
    add_mesh(w, "cube", {0, 1, -120}, Color::hex(0x808080), {3, 3, 3});
    const Entity sun = add_sun(w, {-75, -20, 0});
    w.get<Light>(sun)->volumetric = 3.0f;      // 0, the default, lights no fog: there would be no shafts to compare
    for (int round = 0; round < 3; ++round) {  // the glass, both, the fog alone
        CAPTURE(round);
        if (round == 2) w.destroy(glass);
        w.settings().volumetricFog = round > 0;
        w.settings().volumetricDensity = 0.08f;
        w.settings().shadowMethod = ShadowMethod::Virtual;
        const Image paged = settle(g, w);
        CHECK(g.renderer.stats().shadowPagesResident > 0);
        CHECK(g.renderer.stats().shadowPagesMissing == 0);
        for (int again = 0; again < 4; ++again) CHECK(differing(g.draw(w), paged) == 0);  // nothing is left to chance
        w.settings().shadowMethod = ShadowMethod::Cascades;
        const Image cascades = settle(g, w);
        w.get<Light>(sun)->castShadows = false;
        const Image unshadowed = g.render(w);
        w.get<Light>(sun)->castShadows = true;
        CHECK(g.renderer.stats().volumetricCameras == (round > 0 ? 1 : 0));
        CHECK(differing(cascades, unshadowed) > 500);  // there are shadows to compare
        CHECK(differing(paged, cascades, 0.08f) < 300);
    }
}
