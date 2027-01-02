// M127.1b on a GPU: the virtual shadow maps of the point and spot lights. The pages (their numbers, the levels, what a change
// dirties) are tested without a GPU in shadow_light_pages_tests.cpp; here the pictures: the same shadows as the atlas, nothing
// drawn while nothing moves, and nothing old after something does.
#include "fa/scene/animation.h"

#include "../../audio/tests/alloc_counter.h"
#include "render_internal.h"
#include "render_scene.h"
#include "renderer_test_access.h"
#include "test_util.h"

#include <algorithm>
#include <cmath>
#include <fstream>
#include <functional>
#include <iterator>
#include <memory>
#include <mutex>

using namespace fa;
using namespace fa::test;

namespace {

bool supported(Gfx& g) {
    if (g.renderer.supports("virtualShadows") && g.renderer.supports("pointShadows")) return true;
    MESSAGE("virtualShadows is not supported on this GPU: the test did not run");
    return false;
}

Entity add_mesh(World& w, const char* mesh, Vec3 pos, Color color, Vec3 scale = {1, 1, 1}) {
    Entity e = make(w, mesh, pos);
    w.get<Transform>(e)->scale = scale;
    auto& m = w.add<MeshRenderer>(e);
    m.mesh = mesh;
    m.color = color;
    return e;
}
Entity add_local(World& w, LightType type, Vec3 pos, Vec3 rot, float range, float intensity = 3.0f) {
    Entity e = make(w, "lamp", pos);
    w.get<Transform>(e)->rotation = rot;
    auto& l = w.add<Light>(e);
    l.type = type;
    l.intensity = intensity;
    l.range = range;
    l.spotAngle = 55;
    l.castShadows = true;
    return e;
}

// A floor, a back wall and two pillars, lit by the lamps a test adds.
struct Room {
    World w;
    Entity cam{}, pillar{};
    explicit Room(ShadowMethod method = ShadowMethod::Virtual) {
        cam = make(w, "cam", {0, 4, 9});
        auto& c = w.add<Camera>(cam);
        c.projection = Projection::Perspective;
        c.fov = 60;
        w.get<Transform>(cam)->rotation = {-20, 0, 0};
        w.settings().ambientLight = Color{0.05f, 0.05f, 0.06f, 1};
        w.settings().shadowMethod = method;
        add_mesh(w, "plane", {0, 0, 0}, Color::hex(0xc8c8c8), {16, 1, 16});
        add_mesh(w, "cube", {0, 3, -7}, Color::hex(0xc8c8c8), {16, 6, 0.4f});
        pillar = add_mesh(w, "cube", {-1.5f, 1, -1}, Color::hex(0xd8d0c8), {1, 2, 1});
        add_mesh(w, "cube", {2.5f, 0.75f, 1.5f}, Color::hex(0xc8d0d8), {1.2f, 1.5f, 1.2f});
    }
};

Image settle(Gfx& g, World& w) {
    g.render(w);
    for (int round = 0; round < 4 && g.renderer.complete_shadow_pages() > 0; ++round) g.draw(w);
    return g.draw(w);
}
Image fresh(Gfx& g, World& w) {
    w.bump_scene_generation();
    return settle(g, w);
}
int differing(const Image& a, const Image& b, float t = 0.04f, int y0 = 0, int y1 = 180) {
    int n = 0;
    for (int y = y0; y < y1; ++y)
        for (int x = 0; x < a.width; ++x) {
            const Color p = a.pixel(x, y), q = b.pixel(x, y);
            if (std::fabs(p.r - q.r) > t || std::fabs(p.g - q.g) > t || std::fabs(p.b - q.b) > t) ++n;
        }
    return n;
}
void set_casts(World& w, Entity lamp, bool on) { w.get<Light>(lamp)->castShadows = on; }
Entity add_sun(World& w, Vec3 rotation) {
    Entity e = make(w, "sun", {0, 10, 0});
    w.get<Transform>(e)->rotation = rotation;
    auto& l = w.add<Light>(e);
    l.type = LightType::Directional;
    l.castShadows = true;
    return e;
}

}  // namespace

TEST_CASE("virtual shadows of lights: a spot and a point light cast what the atlas casts, with every filter") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    for (const LightType type : {LightType::Spot, LightType::Point}) {
        const bool spot = type == LightType::Spot;
        CAPTURE(spot);
        for (const ShadowFilter filter : {ShadowFilter::Hard, ShadowFilter::Pcf, ShadowFilter::Pcss}) {
            CAPTURE(int(filter));
            Room r;
            const Entity lamp = spot ? add_local(r.w, type, {0, 6, 2}, {-80, 0, 0}, 14)
                                     : add_local(r.w, type, {0.5f, 3.2f, 0.5f}, {0, 0, 0}, 12);
            r.w.get<Light>(lamp)->shadowFilter = filter;
            r.w.get<Light>(lamp)->shadowSoftness = 2;
            const Image paged = settle(g, r.w);
            CHECK(g.renderer.stats().shadowPagesResident > 0);
            CHECK(g.renderer.stats().shadowPagesMissing == 0);
            for (int again = 0; again < 3; ++again) CHECK(differing(g.draw(r.w), paged) == 0);
            r.w.settings().shadowMethod = ShadowMethod::Cascades;
            const Image atlas = g.render(r.w);
            set_casts(r.w, lamp, false);
            const Image plain = g.render(r.w);
            CHECK(differing(paged, plain, 0.08f) > 150);  // there is a shadow
            const int shadow = differing(atlas, plain, 0.08f);
            const int fine = differing(paged, atlas, 0.08f), gross = differing(paged, atlas, 0.2f);
            MESSAGE("pixels that differ from the atlas: " << fine << " (" << gross << " by a lot) of " << shadow);
            CHECK(gross < shadow / 5);  // the shadow is where the atlas has it
            // Its soft edge is a shade off: the two maps have other texels, and pcf and pcss size their blur in texels.
            CHECK(fine < std::max(shadow / 4, 150));
        }
    }
}

TEST_CASE("virtual shadows of lights: still lights draw nothing; colour and intensity draw nothing") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Room r;
    const Entity lamp = add_local(r.w, LightType::Point, {0.5f, 3.2f, 0.5f}, {0, 0, 0}, 12);
    add_local(r.w, LightType::Spot, {-2, 5, 3}, {-70, -20, 0}, 14);
    settle(g, r.w);
    g.draw(r.w);
    g.draw(r.w);
    const RenderStats still = g.renderer.stats();
    CHECK(still.shadowPagesDrawn == 0);
    CHECK(still.shadowPagesMissing == 0);
    CHECK(still.shadowPagesAsked > 0);
    r.w.get<Light>(lamp)->intensity = 1.5f;
    r.w.get<Light>(lamp)->color = Color{1, 0.5f, 0.2f, 1};
    g.draw(r.w);
    CHECK(g.renderer.stats().shadowPagesDrawn == 0);
    CHECK(g.renderer.stats().drawCalls == still.drawCalls);
}

TEST_CASE("virtual shadows of lights: nothing old is left after a light or a caster changes") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Room r;
    const Entity point = add_local(r.w, LightType::Point, {0.5f, 3.2f, 0.5f}, {0, 0, 0}, 12);
    const Entity spot = add_local(r.w, LightType::Spot, {-2, 5, 3}, {-70, -20, 0}, 14);
    const auto check = [&](const char* what, const std::function<void()>& change) {
        CAPTURE(std::string(what));
        const Image before = settle(g, r.w);
        change();
        const Image kept = settle(g, r.w);
        const Image anew = fresh(g, r.w);
        CHECK(differing(before, anew) > 20);
        CHECK(differing(kept, anew) <= 4);
    };
    check("a light moves a little", [&] { r.w.get<Transform>(point)->position = {0.9f, 3.2f, 0.5f}; });
    check("a light jumps", [&] { r.w.get<Transform>(point)->position = {-3, 4, 1}; });
    check("a range flickers", [&] { r.w.get<Light>(point)->range = 3.5f; });
    check("a spot turns", [&] { r.w.get<Transform>(spot)->rotation = {-70, 10, 0}; });
    check("a spot opens", [&] { r.w.get<Light>(spot)->spotAngle = 30; });
    check("a caster moves", [&] { r.w.get<Transform>(r.pillar)->position = {1, 1, -2}; });
    check("a caster goes", [&] { r.w.destroy(r.pillar); });
}

TEST_CASE("virtual shadows of lights: a sun that goes and comes back leaves no old shadow") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Room r;
    add_local(r.w, LightType::Spot, {0, 6, 2}, {-80, 0, 0}, 14);
    const Entity sun = add_sun(r.w, {-50, 30, 0});
    const Image before = settle(g, r.w);
    // While there is no sun its casters are not compared: what moved then must not show where it was.
    set_casts(r.w, sun, false);
    settle(g, r.w);
    r.w.get<Transform>(r.pillar)->position = {2, 1, -3};
    settle(g, r.w);
    set_casts(r.w, sun, true);
    const Image kept = settle(g, r.w);
    const Image anew = fresh(g, r.w);
    CHECK(differing(before, anew) > 20);
    CHECK(differing(kept, anew) <= 4);
}

TEST_CASE("virtual shadows of lights: more lights have a shadow than the atlas holds, and capture repeats") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Room r;
    for (int i = 0; i < 24; ++i)
        add_local(r.w, LightType::Point, {float(i % 6) * 2.0f - 5.0f, 2.5f, float(i / 6) * 2.0f - 3.0f}, {0, 0, 0}, 6,
                  0.6f);
    const Image paged = settle(g, r.w);
    CHECK(g.renderer.stats().shadowPagesResident >= 24);
    CHECK(g.renderer.stats().shadowPagesMissing == 0);
    Renderer::CameraCapture spec;
    spec.camera = r.cam;
    spec.width = paged.width;
    spec.height = paged.height;
    Image first, second;
    std::string error;
    r.w.bump_scene_generation();
    REQUIRE_MESSAGE(g.renderer.capture_camera(r.w, spec, first, &error), error);
    REQUIRE_MESSAGE(g.renderer.capture_camera(r.w, spec, second, &error), error);
    CHECK(differing(first, second, 0.0f) == 0);
    CHECK(differing(first, paged) <= 60);
    const auto frame_allocations = [&] {
        for (int i = 0; i < 20; ++i) g.draw(r.w);
        std::size_t least = std::size_t(-1);
        for (int i = 0; i < 8; ++i) {
            const audio_test::AllocCounter::Scope scope;
            g.renderer.begin_frame();
            g.renderer.render_world(r.w, 0.0f);
            g.renderer.end_frame();
            least = std::min(least, scope.count());
        }
        return least;
    };
    settle(g, r.w);
    const std::size_t in_pages = frame_allocations();
    r.w.settings().shadowMethod = ShadowMethod::Cascades;
    g.render(r.w);
    const std::size_t in_tiles = frame_allocations();
    MESSAGE("allocations of a still frame: " << in_pages << " in pages, " << in_tiles << " in tiles");
    if constexpr (audio_test::AllocCounter::available) CHECK(in_pages <= in_tiles);
}

TEST_CASE("virtual shadows of lights: the debug view paints the level each pixel reads") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Room r;
    add_local(r.w, LightType::Point, {0.5f, 3.2f, 0.5f}, {0, 0, 0}, 12);
    const Image plain = settle(g, r.w);
    g.renderer.set_debug_view(DebugView::ShadowPages);
    const Image debug = settle(g, r.w);
    g.renderer.set_debug_view(DebugView::None);
    CHECK(differing(plain, debug, 0.1f, 60, 180) > 3000);
}

TEST_CASE("virtual shadows of lights: glass with nothing opaque behind it takes their shadows, and the fog too") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    World w;
    const Entity cam = make(w, "cam", {0, 4, 9});
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 60;
    w.get<Transform>(cam)->rotation = {-30, 0, 0};
    w.settings().ambientLight = Color{0.12f, 0.12f, 0.14f, 1};
    const Entity glass = add_mesh(w, "plane", {0, -0.5f, -30}, Color{0.8f, 0.8f, 0.8f, 0.7f}, {120, 1, 120});
    // The casters are above the picture: no opaque pixel asks for a page.
    for (int i = 0; i < 4; ++i)
        add_mesh(w, "cube", {float(i) * 1.8f - 2.7f, 6.0f, -8.0f - float(i % 2) * 2.0f}, Color::hex(0xd8d8d8),
                 {1.4f, 0.2f, 1.4f});
    // A few pixels far from every shadow: a camera that draws nothing opaque has no depth image, and so no fog.
    add_mesh(w, "cube", {0, 1, -120}, Color::hex(0x808080), {3, 3, 3});
    const Entity lamp = add_local(w, LightType::Spot, {0, 10, -9}, {-90, 0, 0}, 30, 1.5f);
    w.get<Light>(lamp)->spotAngle = 90;
    w.get<Light>(lamp)->volumetric = 3.0f;
    for (int round = 0; round < 3; ++round) {  // the glass, both, the fog alone
        CAPTURE(round);
        if (round == 2) w.destroy(glass);
        w.settings().volumetricFog = round > 0;
        w.settings().volumetricDensity = 0.08f;
        w.settings().shadowMethod = ShadowMethod::Virtual;
        const Image paged = fresh(g, w);
        CHECK(g.renderer.stats().shadowPagesResident > 0);
        CHECK(g.renderer.stats().shadowPagesMissing == 0);
        for (int again = 0; again < 4; ++again) CHECK(differing(g.draw(w), paged) == 0);  // nothing is left to chance
        w.settings().shadowMethod = ShadowMethod::Cascades;
        const Image atlas = fresh(g, w);
        set_casts(w, lamp, false);
        const Image unshadowed = fresh(g, w);
        set_casts(w, lamp, true);
        const int shadow = differing(atlas, unshadowed);
        MESSAGE("pixels that differ from the atlas: " << differing(paged, atlas, 0.08f) << " of " << shadow);
        CHECK(shadow > 500);  // there are shadows to compare
        CHECK(differing(paged, atlas, 0.08f) < shadow / 5);
    }
}

TEST_CASE("virtual shadows of lights: with too few pages they get coarser, stay put and come out the same twice") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    // The fewest pages there are (64) for the sun and six point lamps: a small case, software GPUs run every frame of it.
    Room r;
    r.w.settings().shadowPageBudget = 64;
    add_sun(r.w, {-55, -30, 0});
    for (int i = 0; i < 6; ++i)
        add_local(r.w, LightType::Point, {float(i % 4) * 3.0f - 4.5f, 2.5f, float(i / 4) * 2.5f - 1.5f}, {0, 0, 0}, 6,
                  0.6f);
    const auto run = [&] {
        fresh(g, r.w);
        for (int i = 0; i < 24; ++i) g.draw(r.w);
        int drawn = 0;
        for (int i = 0; i < 10; ++i) {
            g.draw(r.w);
            drawn += g.renderer.stats().shadowPagesDrawn;
        }
        CHECK(drawn == 0);  // no flapping between two levels
        return g.draw(r.w);
    };
    const Image first = run();
    const RenderStats a = g.renderer.stats();
    CHECK(a.shadowPagesResident <= 64);
    CHECK(a.shadowPagesBias > 0.0f);
    const Image second = run();
    CHECK(g.renderer.stats().shadowPagesBias == a.shadowPagesBias);
    CHECK(differing(first, second, 0.04f) <= 60);
    MESSAGE("resident " << a.shadowPagesResident << ", asked " << a.shadowPagesAsked << ", missing "
                        << a.shadowPagesMissing << ", bias " << a.shadowPagesBias);
}

TEST_CASE("virtual shadows of lights: a GPU that cannot use pages keeps the atlas for them") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Room r(ShadowMethod::Cascades);
    add_local(r.w, LightType::Point, {0.5f, 3.2f, 0.5f}, {0, 0, 0}, 12);
    add_local(r.w, LightType::Spot, {-2, 5, 3}, {-70, -20, 0}, 14);
    const Image atlas = g.render(r.w);
    r.w.settings().shadowMethod = ShadowMethod::Virtual;
    const int was = RendererTestAccess::set_virtual_shadows_support(g.renderer, -1);
    const Image fallback = g.render(r.w);
    RendererTestAccess::set_virtual_shadows_support(g.renderer, was);
    CHECK(differing(atlas, fallback, 0.0f) == 0);
    CHECK(g.renderer.stats().shadowPagesResident == 0);
}

TEST_CASE("virtual shadows of lights: a surface does not shadow itself, at the edges of a cube's faces neither") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    // A floor and a wall alone: any shadow is a seam between faces or pages, or too small a bias.
    World w;
    const Entity cam = make(w, "cam", {0, 4, 9});
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 60;
    w.get<Transform>(cam)->rotation = {-20, 0, 0};
    w.settings().ambientLight = Color{0.05f, 0.05f, 0.06f, 1};
    w.settings().shadowMethod = ShadowMethod::Virtual;
    add_mesh(w, "plane", {0, 0, 0}, Color::hex(0xc8c8c8), {16, 1, 16});
    add_mesh(w, "cube", {0, 3, -7}, Color::hex(0xc8c8c8), {16, 6, 0.4f});
    const Entity lamp = add_local(w, LightType::Point, {0.5f, 2.0f, -3.0f}, {0, 0, 0}, 14);
    for (const ShadowFilter filter : {ShadowFilter::Hard, ShadowFilter::Pcf, ShadowFilter::Pcss}) {
        CAPTURE(int(filter));
        w.get<Light>(lamp)->shadowFilter = filter;
        set_casts(w, lamp, true);
        const Image paged = fresh(g, w);
        CHECK(g.renderer.stats().shadowPagesResident > 0);
        set_casts(w, lamp, false);
        const Image plain = fresh(g, w);
        CHECK(differing(paged, plain, 0.08f) <= 6);  // a few pixels of another GPU's rounding, never a surface
    }
}

TEST_CASE("virtual shadows of lights: a skinned caster that bends leaves no shadow of the pose before") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    std::ifstream in(std::string(FA_REPO_ROOT) + "/engine/render/tests/data/skinned_two_bone.gltf", std::ios::binary);
    const std::string text((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    REQUIRE(fs::write_text("assets/rig.gltf", text).ok());
    Room r;
    const Entity lamp = add_local(r.w, LightType::Point, {1.0f, 2.4f, 3.6f}, {0, 0, 0}, 9);
    Entity rig = make(r.w, "rig", {0.4f, 0, 2.4f});
    r.w.add<MeshRenderer>(rig).mesh = "assets/rig.gltf";
    r.w.add<Animator>(rig).clip = "Bend";
    update_animators(r.w, 0.0f);
    const Image straight = settle(g, r.w);
    update_animators(r.w, 0.5f);  // the tip turns 45 degrees: the box of the model may stay, its pose does not
    const Image bent = settle(g, r.w);
    CHECK(differing(straight, bent) > 20);
    CHECK(differing(bent, fresh(g, r.w)) <= 4);
    set_casts(r.w, lamp, false);
    CHECK(differing(bent, fresh(g, r.w), 0.08f) > 50);  // the lamp does cast it
}

TEST_CASE("virtual shadows of lights: a shift of the origin keeps the pages of the lamps") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Room r;
    add_local(r.w, LightType::Point, {0.5f, 3.2f, 0.5f}, {0, 0, 0}, 12);
    add_local(r.w, LightType::Spot, {-2, 5, 3}, {-70, -20, 0}, 14);
    add_sun(r.w, {-50, 30, 0});
    const Image first = settle(g, r.w);
    r.w.rebase({4096.0f, 0.0f, 0.0f});
    const Image shifted = g.render(r.w);
    CHECK(g.renderer.stats().shadowPagesDrawn == 0);
    CHECK(differing(first, shifted, 0.08f) <= 300);  // the picture's own positions are floats around another zero
    CHECK(differing(shifted, fresh(g, r.w), 0.08f) <= 300);
}

TEST_CASE("virtual shadows of lights: two cameras with different masks each get the shadows of what they draw") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Room r;
    add_local(r.w, LightType::Point, {0.5f, 3.2f, 0.5f}, {0, 0, 0}, 12);
    r.w.info(r.pillar).tags = {"big"};
    const Entity masked = make(r.w, "masked", r.w.get<Transform>(r.cam)->position);
    auto& c = r.w.add<Camera>(masked);
    c.projection = Projection::Perspective;
    c.fov = 60;
    c.primary = false;
    c.hideTags = Json::array({"big"});
    r.w.get<Transform>(masked)->rotation = r.w.get<Transform>(r.cam)->rotation;
    const auto capture = [&] {
        Renderer::CameraCapture spec;
        spec.camera = masked;
        spec.width = 320;
        spec.height = 180;
        Image out;
        std::string error;
        REQUIRE_MESSAGE(g.renderer.capture_camera(r.w, spec, out, &error), error);
        return out;
    };
    const Image main = settle(g, r.w);
    r.w.bump_scene_generation();
    const Image without = capture();              // the masked camera asks first
    CHECK(differing(main, settle(g, r.w)) <= 4);  // ... and the screen still has the pillar's shadow
    CHECK(differing(without, capture(), 0.0f) == 0);
    CHECK(differing(without, main) > 100);
    r.w.destroy(r.pillar);
    r.w.bump_scene_generation();
    CHECK(differing(without, capture()) <= 4);  // as in a world that never had it
}

TEST_CASE("virtual shadows of lights: past 256 lamps the least important go without, with one warning") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    Room r;
    const Entity main = add_local(r.w, LightType::Point, {0.5f, 3.2f, 0.5f}, {0, 0, 0}, 12);
    for (int i = 0; i < 270; ++i)
        add_local(r.w, LightType::Point, {float(i % 18) * 0.7f - 6, 0.4f, float(i / 18) * 0.7f - 5}, {0, 0, 0}, 0.8f,
                  0.2f);
    auto count = std::make_shared<std::pair<std::mutex, int>>();
    const int sink = add_log_sink([count](const LogEntry& e) {
        if (e.message.find("in virtual shadow maps") == std::string::npos) return;
        std::lock_guard<std::mutex> lk(count->first);
        ++count->second;
    });
    const Image one = settle(g, r.w);
    const Image two = g.draw(r.w);
    remove_log_sink(sink);
    CHECK(count->second == 1);
    CHECK(g.renderer.stats().shadowPagesResident > 0);
    CHECK(differing(one, two) <= 4);
    set_casts(r.w, main, false);  // the lamp that matters most is among the 256
    CHECK(differing(two, settle(g, r.w), 0.08f) > 100);
}

TEST_CASE("virtual shadows of lights: a material that casts no shadow takes the caster's shadow away") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!supported(g)) return;
    MaterialScope scope;
    Room r;
    add_local(r.w, LightType::Point, {0.5f, 3.2f, 0.5f}, {0, 0, 0}, 12);
    add_sun(r.w, {-50, 30, 0});
    const Image casting = settle(g, r.w);
    r.w.get<MeshRenderer>(r.pillar)->material = "materials/full_lights.material.json";  // "shadow": "none"
    const Image kept = settle(g, r.w);
    CHECK(g.renderer.stats().materialFallbacks.empty());
    const auto state = [&] {
        const auto& s = g.renderer.stats();
        return "; pages drawn " + std::to_string(s.shadowPagesDrawn) + " of " + std::to_string(s.shadowPagesResident);
    };
    const Image anew = fresh(g, r.w);
    CHECK_MESSAGE(differing(kept, anew) <= 4, picture_difference(kept, anew, 10), state());
    r.w.get<MeshRenderer>(r.pillar)->castShadows = false;
    const Image off = settle(g, r.w);
    CHECK_MESSAGE(differing(kept, off) <= 4, picture_difference(kept, off, 10), state());
    CHECK(differing(casting, off, 0.08f) > 100);
    r.w.get<MeshRenderer>(r.pillar)->castShadows = true;
    r.w.get<MeshRenderer>(r.pillar)->material = "";
    const Image back = settle(g, r.w);
    CHECK_MESSAGE(differing(casting, back) <= 4, picture_difference(casting, back, 10), state());
    if (differing(casting, back) > 4) {  // does it come back later, or never?
        const Image later = settle(g, r.w);
        MESSAGE("settled once more: " << picture_difference(casting, later, 10) << state());
    }
}
