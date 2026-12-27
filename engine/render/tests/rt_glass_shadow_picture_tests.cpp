// M125: pictures of the coloured shadow of glass together with casters the rays do not see (a terrain, a mesh past the
// instance limit), on the real device of this build. A receiver takes the darker of its rays and its shadow map, so the
// glass the rays colour is left out of those maps: what the unseen casters cover stays dark, and the coloured shadow has
// no dark rim. A machine without ray tracing says so and skips. No golden image: the values hold on every GPU that traces.
#include "test_util.h"
#include <algorithm>
#include <cmath>
#include <string>
#include "fa/render/raytracing.h"
#include "fa/render/renderer.h"
#include "renderer_test_access.h"
#include "gpu/device.h"
#include "rt_effect.h"
#include "rt_scene.h"
using namespace fa;
using namespace fa::test;

namespace {

enum class Unseen { None, Terrain, OverCap };

struct GlassScene {
    LightType light = LightType::Directional;  // up and to the left; the local kinds stand there
    bool pane = false;
    bool far = false;  // the unseen caster off to the side: it covers nothing that is looked at
    Unseen unseen = Unseen::None;
    bool terrain = false;  // the floor is a flat terrain
};

// A white floor seen from above and in front; a red pane up and to the left, on the line from the light to the floor's
// middle; the unseen caster farther along the same line (or aside, with `far`).
Image glass_picture(Gfx& g, const GlassScene& s) {
    World w;
    Entity cam = make(w, "cam", {0, 5, 5});
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 60;
    w.get<Transform>(cam)->rotation = {-45, 0, 0};
    w.settings().ambientLight = Color{0, 0, 0, 1};
    w.settings().skyColor = Color{0, 0, 0, 1};
    w.settings().horizonColor = Color{0, 0, 0, 1};
    const Vec3 lamp{-8, 8, 0};
    const bool local = s.light != LightType::Directional;
    Entity light = make(w, "light", local ? lamp : Vec3{0, 5, 0});
    w.get<Transform>(light)->rotation = {-45, -90, 0};  // travels toward +x and down
    auto& l = w.add<Light>(light);
    l.type = s.light;
    l.range = 40;
    l.intensity = 0.8f;
    l.castShadows = true;
    const auto box = [&](const char* name, Vec3 at, Vec3 scale) -> MeshRenderer& {
        Entity e = make(w, name, at);
        w.get<Transform>(e)->scale = scale;
        auto& m = w.add<MeshRenderer>(e);
        m.mesh = "cube";
        m.color = Color{0.8f, 0.8f, 0.8f, 1};
        return m;
    };
    if (s.terrain)
        w.add<Terrain3D>(make(w, "floor", {0, 0, 0})).size = {14, 14};
    else
        box("floor", {0, -0.1f, 0}, {14, 0.2f, 14});
    if (s.pane) {
        MeshRenderer& m = box("pane", {-2.5f, 2.5f, 0}, {1.6f, 0.05f, 1.6f});
        m.transmission = 1.0f;
        m.color = Color{1.0f, 0.3f, 0.3f, 1};
    }
    // The sun's: 8 m up on the ray from the middle. A local light's: just below the light.
    Vec3 at = local ? Vec3{-7, 7, 0} : Vec3{-8, 8, 0};
    const float side = local ? 2.5f : 6.0f;
    if (s.far) at.z = local ? 4.0f : 9.0f;
    if (s.unseen == Unseen::Terrain)
        w.add<Terrain3D>(make(w, "roof", at)).size = {side, side};
    else if (s.unseen == Unseen::OverCap)
        box("roof", at, {side, 0.1f, side});

    render::RayTracingSettings rt;
    rt.enabled = true;
    rt.shadows = render::RtShadows::Hard;
    if (s.unseen == Unseen::OverCap) rt.maxInstances = s.pane ? 2 : 1;  // the floor and the pane: the roof is farther
    g.renderer.set_ray_tracing(rt);
    Image img;
    // The BLASes are built in the first frames.
    for (int i = 0; i < 4; ++i) {
        g.renderer.update(w);
        img = g.draw(w);
    }
    return img;
}

Color middle(const Image& img) {
    Color sum{0, 0, 0, 1};
    for (int dy = -2; dy <= 2; ++dy)
        for (int dx = -2; dx <= 2; ++dx) {
            const Color c = img.pixel(img.width / 2 + dx, img.height / 2 + dy);
            sum.r += c.r / 25.0f;
            sum.g += c.g / 25.0f;
            sum.b += c.b / 25.0f;
        }
    return sum;
}

// The lowest red along the rows through the middle, across the pane's shadow and the lit floor on both sides of it.
float lowest_red(const Image& img) {
    float low = 1.0f;
    for (int y = img.height / 2 - 4; y <= img.height / 2 + 4; ++y)
        for (int x = img.width / 2 - 50; x <= img.width / 2 + 50; ++x) low = std::min(low, img.pixel(x, y).r);
    return low;
}

bool traces(Gfx& g) {
    render::RayTracingSettings rt;
    rt.enabled = true;
    rt.shadows = render::RtShadows::Hard;
    g.renderer.set_ray_tracing(rt);
    glass_picture(g, {});
    if (RendererTestAccess::rt_shadow_draws(g.renderer).mask > 0 &&
        render::rt_effect_kernel_ready(RendererTestAccess::device(g.renderer)->backend(), "rt_shadow_tint"))
        return true;
    MESSAGE("this device does not trace the colour of glass: the pictures are not checked");
    g.renderer.set_ray_tracing(render::RayTracingSettings{});
    return false;
}

}  // namespace

TEST_CASE("rt glass shadow picture: a caster the rays do not see keeps its shadow where glass is in front of it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!traces(g)) return;
    for (LightType light : {LightType::Directional, LightType::Point, LightType::Area}) {
        INFO("light type " << int(light));
        const Color lit = middle(glass_picture(g, {light, false, false, Unseen::None}));
        const Color tinted = middle(glass_picture(g, {light, true, false, Unseen::None}));
        INFO("lit " << lit.r << " " << lit.g << ", tinted " << tinted.r << " " << tinted.g);
        CHECK(lit.r > 0.15f);
        CHECK(tinted.r > 0.5f * lit.r);  // red passes, green does not: the standard lit shader takes the glass's colour
        CHECK(tinted.g < 0.6f * lit.g);
        for (Unseen unseen : {Unseen::Terrain, Unseen::OverCap}) {
            INFO("unseen caster " << int(unseen));
            const Color covered = middle(glass_picture(g, {light, false, false, unseen}));
            const Color under = middle(glass_picture(g, {light, true, false, unseen}));
            const render::RtSceneStats st = RendererTestAccess::rt_scene(g.renderer)->stats();
            CHECK(st.untracedCasters > 0);
            CHECK(st.tintCasters == 1);
            INFO("covered " << covered.r << " " << covered.g << ", under glass " << under.r << " " << under.g);
            CHECK(covered.r < 0.2f * lit.r);
            CHECK(std::fabs(under.r - covered.r) < 0.02f);
            CHECK(std::fabs(under.g - covered.g) < 0.02f);
        }
    }
    g.renderer.set_ray_tracing(render::RayTracingSettings{});
}

TEST_CASE("rt glass shadow picture: an unseen caster elsewhere leaves no dark rim round the coloured shadow") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!traces(g)) return;
    for (LightType light : {LightType::Directional, LightType::Point}) {
        INFO("light type " << int(light));
        const Image alone = glass_picture(g, {light, true, false, Unseen::None});
        for (Unseen unseen : {Unseen::Terrain, Unseen::OverCap}) {
            INFO("unseen caster " << int(unseen));
            const Image beside = glass_picture(g, {light, true, true, unseen});
            CHECK(RendererTestAccess::rt_scene(g.renderer)->stats().untracedCasters > 0);
            const Color a = middle(alone), b = middle(beside);
            CHECK(std::fabs(a.r - b.r) < 0.02f);
            CHECK(std::fabs(a.g - b.g) < 0.02f);
            // Nothing on the floor is darker than the tinted shadow itself: red goes through, so a dark edge would be the
            // glass of the maps.
            INFO("lowest red " << lowest_red(beside) << " alone " << lowest_red(alone));
            CHECK(lowest_red(beside) > lowest_red(alone) - 0.03f);
            CHECK(lowest_red(beside) > 0.8f * a.r);
        }
    }
    g.renderer.set_ray_tracing(render::RayTracingSettings{});
}

TEST_CASE("rt glass shadow picture: a terrain takes the glass's colour") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!traces(g)) return;
    for (LightType light : {LightType::Directional, LightType::Point}) {
        INFO("light type " << int(light));
        const Color lit = middle(glass_picture(g, {light, false, false, Unseen::None, true}));
        const Color tinted = middle(glass_picture(g, {light, true, false, Unseen::None, true}));
        INFO("lit " << lit.r << " " << lit.g << ", tinted " << tinted.r << " " << tinted.g);
        CHECK(lit.r > 0.05f);
        CHECK(tinted.r > 0.5f * lit.r);
        CHECK(tinted.g < 0.6f * lit.g);
    }
    g.renderer.set_ray_tracing(render::RayTracingSettings{});
}
