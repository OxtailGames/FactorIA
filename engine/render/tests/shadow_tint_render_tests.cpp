// M127.2: the coloured shadows made from shadow maps (shadow_tint.h), on the real device of this build, without ray tracing
// except where the two are compared. No golden image: each case compares pictures of its own.
#include "test_util.h"
#include <algorithm>
#include <cmath>
#include <string>
#include "fa/render/raytracing.h"
#include "fa/render/renderer.h"
#include "renderer_test_access.h"
#include "gpu/device.h"
#include "rt_effect.h"
#include "shadow_tint.h"
using namespace fa;
using namespace fa::test;

namespace {

struct TintScene {
    LightType light = LightType::Directional;  // up and to the left; the local kinds stand there
    int panes = 0;                             // red glass on the line from the light to the floor's middle
    float paneY = 2.5f;                        // the height of the first one (below 0: under the floor)
    bool blended = false;                      // the panes are blended meshes, not glass
    bool option = false;                       // MeshRenderer.translucentShadow on them
    bool solid = false;                        // MeshRenderer.solidShadow on them
    ShadowMethod method = ShadowMethod::Cascades;
    int cascades = 1;
    bool rays = false;
    int smoke = 0;           // particle emitters on the same line, at paneY
    int puffs = 1;           // particles of each
    bool smokeCasts = true;  // ParticleEmitter.castShadow
    bool floorCasts = true;
    Color smokeColour{0.2f, 0.2f, 0.2f, 0.6f};
};

// A white floor seen from above and in front.
void build(World& w, const TintScene& s) {
    Entity cam = make(w, "cam", {0, 5, 5});
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 60;
    w.get<Transform>(cam)->rotation = {-45, 0, 0};
    w.settings().ambientLight = Color{0, 0, 0, 1};
    w.settings().skyColor = Color{0, 0, 0, 1};
    w.settings().horizonColor = Color{0, 0, 0, 1};
    w.settings().shadowMethod = s.method;
    w.settings().shadowCascades = s.cascades;
    const Vec3 lamp{-8, 8, 0};
    const bool local = s.light != LightType::Directional;
    Entity light = make(w, "light", local ? lamp : Vec3{0, 5, 0});
    w.get<Transform>(light)->rotation = {-45, -90, 0};  // travels toward +x and down
    auto& l = w.add<Light>(light);
    l.type = s.light;
    l.range = 40;
    l.intensity = 0.8f;
    l.castShadows = true;
    const auto box = [&](const std::string& name, Vec3 at, Vec3 scale) -> MeshRenderer& {
        Entity e = make(w, name.c_str(), at);
        w.get<Transform>(e)->scale = scale;
        auto& m = w.add<MeshRenderer>(e);
        m.mesh = "cube";
        m.color = Color{0.8f, 0.8f, 0.8f, 1};
        return m;
    };
    box("floor", {0, -0.1f, 0}, {14, 0.2f, 14}).castShadows = s.floorCasts;
    for (int i = 0; i < s.panes; ++i) {
        const float y = s.paneY + float(i) * 0.7f;
        MeshRenderer& m = box("pane" + std::to_string(i), {-y, y, 0}, {1.6f, 0.05f, 1.6f});
        m.color = Color{0.95f, 0.7f, 0.7f, s.blended ? 0.6f : 1.0f};
        m.transmission = s.blended ? 0.0f : 1.0f;
        m.translucentShadow = s.option;
        m.solidShadow = s.solid;
    }
    for (int i = 0; i < s.smoke; ++i) {
        const float y = s.paneY;
        const Vec3 at{-y + 0.01f * float(i % 8), y, 0.01f * float(i / 8)};
        auto& p = w.add<ParticleEmitter>(make(w, ("smoke" + std::to_string(i)).c_str(), at));
        p.is3D = true;
        p.emitting = false;
        p.rate = 0;
        p.burst = s.puffs;
        p.maxParticles = s.puffs;
        p.lifetime = 1000;
        p.lifetimeVariance = 0;
        p.speed = 0;
        p.gravity = {0, 0, 0};
        p.startSize = p.endSize = 2.0f;
        p.startColor = p.endColor = s.smokeColour;
        p.castShadow = s.smokeCasts;
    }
}

Image picture(Gfx& g, const TintScene& s) {
    World w;
    build(w, s);
    render::RayTracingSettings rt;
    rt.enabled = s.rays;
    rt.shadows = s.rays ? render::RtShadows::Hard : render::RtShadows::Off;
    g.renderer.set_ray_tracing(rt);
    Image img;
    for (int i = 0; i < (s.rays ? 4 : 2); ++i) {
        g.update(w, 1.0f / 30.0f);  // the emitters' bursts are born at the first step
        img = g.draw(w);
    }
    for (int round = 0; round < 4 && g.renderer.complete_shadow_pages() > 0; ++round) g.draw(w);
    if (s.method == ShadowMethod::Virtual) img = g.draw(w);
    return img;
}

// The mean of 5 x 5 pixels at the image's middle: the floor's origin, where the first pane's shadow falls.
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

int differing(const Image& a, const Image& b) {
    int n = 0;
    for (int y = 0; y < a.height; ++y)
        for (int x = 0; x < a.width; ++x) {
            const Color p = a.pixel(x, y), q = b.pixel(x, y);
            n += p.r != q.r || p.g != q.g || p.b != q.b ? 1 : 0;
        }
    return n;
}

}  // namespace

TEST_CASE("shadow tint: glass throws a coloured shadow from the shadow maps, one pane and three") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    for (LightType light : {LightType::Directional, LightType::Point, LightType::Spot, LightType::Area}) {
        INFO("light type " << int(light));
        TintScene s;
        s.light = light;
        const Color lit = middle(picture(g, s));
        CHECK(g.renderer.stats().translucentShadowBytes == 0);
        CHECK(g.renderer.stats().translucentShadowCasters == 0);
        s.panes = 1;
        const Color one = middle(picture(g, s));
        CHECK(g.renderer.stats().translucentShadowBytes > 0);
        CHECK(g.renderer.stats().translucentShadowCasters >= 1);
        s.panes = 3;
        const Color three = middle(picture(g, s));
        s.panes = 1;
        s.solid = true;
        const Color solid = middle(picture(g, s));
        CHECK(g.renderer.stats().translucentShadowBytes == 0);
        INFO("lit " << lit.r << " " << lit.g << ", one " << one.r << " " << one.g << ", three " << three.r << " "
                    << three.g << ", solid " << solid.r << " " << solid.g);
        CHECK(lit.r > 0.15f);
        CHECK(solid.r < 0.2f * lit.r);
        CHECK(one.r > 0.7f * lit.r);  // red passes, green less: the colour of the glass
        CHECK(one.g < 0.85f * lit.g);
        CHECK(one.g > 0.3f * lit.g);
        CHECK(three.g < 0.75f * one.g);
        CHECK(three.r > three.g + 0.05f);
    }
}

TEST_CASE("shadow tint: a receiver in front of the glass is not tinted; the glass adds nothing once it is gone") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    for (LightType light : {LightType::Directional, LightType::Point}) {
        INFO("light type " << int(light));
        TintScene s;
        s.light = light;
        const Image none = picture(g, s);
        s.panes = 1;
        s.paneY = -2.5f;  // under the floor: the floor is between the light and the glass
        const Color under = middle(picture(g, s));
        const Color lit = middle(none);
        INFO("lit " << lit.r << " " << lit.g << ", glass behind the floor " << under.r << " " << under.g);
        CHECK(std::fabs(under.r - lit.r) < 0.02f);
        CHECK(std::fabs(under.g - lit.g) < 0.02f);
        const Image again = picture(g, TintScene{.light = light});
        CHECK(g.renderer.stats().translucentShadowBytes == 0);
        CHECK(differing(none, again) == 0);
    }
}

TEST_CASE("shadow tint: a blended mesh throws a coloured shadow only when it asks") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    TintScene s;
    const Color lit = middle(picture(g, s));
    s.panes = 1;
    s.blended = true;
    const Color off = middle(picture(g, s));
    CHECK(g.renderer.stats().translucentShadowBytes == 0);
    s.option = true;
    const Color on = middle(picture(g, s));
    CHECK(g.renderer.stats().translucentShadowBytes > 0);
    INFO("lit " << lit.r << " " << lit.g << ", off " << off.r << " " << off.g << ", on " << on.r << " " << on.g);
    CHECK(off.r < 0.2f * lit.r);
    CHECK(on.r > 2.0f * off.r);
    CHECK(on.r < 0.95f * lit.r);  // the alpha takes its part of the light
    CHECK(on.g < on.r);
}

TEST_CASE("shadow tint: four cascades and virtual shadow maps tint like one cascade") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    for (LightType light : {LightType::Directional, LightType::Point}) {
        INFO("light type " << int(light));
        TintScene s;
        s.light = light;
        s.panes = 1;
        const Color one = middle(picture(g, s));
        s.cascades = 4;
        const Color four = middle(picture(g, s));
        s.method = ShadowMethod::Virtual;
        const Color paged = middle(picture(g, s));
        INFO("one " << one.r << " " << one.g << ", four " << four.r << " " << four.g << ", virtual " << paged.r << " "
                    << paged.g);
        CHECK(std::fabs(four.r - one.r) < 0.03f);
        CHECK(std::fabs(four.g - one.g) < 0.03f);
        CHECK(std::fabs(paged.r - one.r) < 0.03f);
        CHECK(std::fabs(paged.g - one.g) < 0.03f);
    }
}

TEST_CASE("shadow tint: the maps and the rays give the glass's shadow the same colour") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    for (LightType light : {LightType::Directional, LightType::Point}) {
        INFO("light type " << int(light));
        TintScene s;
        s.light = light;
        s.panes = 1;
        s.rays = true;
        const Color rays = middle(picture(g, s));
        const auto draws = RendererTestAccess::rt_shadow_draws(g.renderer);
        if ((light == LightType::Directional ? draws.mask : draws.local) == 0 ||
            !render::rt_effect_kernel_ready(RendererTestAccess::device(g.renderer)->backend(), "rt_shadow_tint")) {
            MESSAGE("this device does not trace the colour of glass: the two paths are not compared");
            break;
        }
        s.rays = false;
        const Color maps = middle(picture(g, s));
        INFO("rays " << rays.r << " " << rays.g << " " << rays.b << ", maps " << maps.r << " " << maps.g << " "
                     << maps.b);
        CHECK(std::fabs(rays.r - maps.r) < 0.05f);
        CHECK(std::fabs(rays.g - maps.g) < 0.05f);
        CHECK(std::fabs(rays.b - maps.b) < 0.05f);
    }
    g.renderer.set_ray_tracing(render::RayTracingSettings{});
}

TEST_CASE("shadow tint: particles that cast darken and colour what is under them") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    for (LightType light : {LightType::Directional, LightType::Point, LightType::Spot}) {
        INFO("light type " << int(light));
        TintScene s;
        s.light = light;
        const Color lit = middle(picture(g, s));
        s.smoke = 1;
        s.smokeCasts = false;
        const Color off = middle(picture(g, s));
        CHECK(g.renderer.stats().translucentShadowBytes == 0);
        CHECK(std::fabs(off.r - lit.r) < 0.02f);
        s.smokeCasts = true;
        const Color grey = middle(picture(g, s));
        CHECK(g.renderer.stats().translucentShadowBytes > 0);
        CHECK(g.renderer.stats().translucentShadowCasters >= 1);
        s.smokeColour = Color{1.0f, 0.1f, 0.1f, 0.8f};
        const Color red = middle(picture(g, s));
        s.paneY = -2.5f;  // behind the floor, seen from the light
        const Color under = middle(picture(g, s));
        INFO("lit " << lit.r << " " << lit.g << ", grey " << grey.r << " " << grey.g << ", red " << red.r << " "
                    << red.g << ", under " << under.r << " " << under.g);
        CHECK(grey.r < 0.85f * lit.r);
        CHECK(grey.r > 0.2f * lit.r);
        CHECK(std::fabs(grey.r - grey.g) < 0.02f);
        CHECK(red.r > 1.7f * red.g);  // it keeps its own colour of what it does not take
        CHECK(std::fabs(under.r - lit.r) < 0.02f);
        CHECK(std::fabs(under.g - lit.g) < 0.02f);
    }
}

TEST_CASE("shadow tint: 32 emitters and virtual maps; the maps are freed when the smoke is gone") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    for (ShadowMethod method : {ShadowMethod::Cascades, ShadowMethod::Virtual}) {
        INFO("method " << int(method));
        TintScene s;
        s.method = method;
        const Image none = picture(g, s);
        s.smoke = 32;
        s.puffs = 2;
        s.smokeColour.a = 0.05f;
        const Color cloud = middle(picture(g, s));
        const int casters = g.renderer.stats().translucentShadowCasters;
        const Color lit = middle(none);
        INFO("lit " << lit.r << ", cloud " << cloud.r << ", casters " << casters);
        CHECK(cloud.r < 0.8f * lit.r);
        CHECK(casters >= 64);  // every particle, once for each map that holds it
        const Image again = picture(g, TintScene{.method = method});
        CHECK(g.renderer.stats().translucentShadowBytes == 0);
        CHECK(differing(none, again) == 0);
    }
}

TEST_CASE("shadow tint: an emitter with more particles than a map takes draws every n-th, denser") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    TintScene s;
    const Color lit = middle(picture(g, s));
    s.smoke = 1;
    s.puffs = 100;
    s.smokeColour.a = 0.006f;
    const Color few = middle(picture(g, s));
    s.puffs = 10000;
    const Color many = middle(picture(g, s));
    CHECK(g.renderer.stats().translucentShadowCasters > 0);
    CHECK(g.renderer.stats().translucentShadowCasters <= 4096);
    INFO("lit " << lit.r << ", few " << few.r << ", many " << many.r);
    CHECK(many.r < few.r);
}

TEST_CASE("shadow tint: smoke alone, with no solid caster in the scene, still darkens") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    for (ShadowMethod method : {ShadowMethod::Cascades, ShadowMethod::Virtual}) {
        INFO("method " << int(method));
        TintScene s;
        s.method = method;
        s.floorCasts = false;
        const Color lit = middle(picture(g, s));
        s.smoke = 1;
        const Color smoke = middle(picture(g, s));
        INFO("lit " << lit.r << ", smoke " << smoke.r);
        CHECK(smoke.r < 0.85f * lit.r);
    }
}

TEST_CASE("shadow tint: a glass that comes, goes or turns solid redraws the virtual pages already kept") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    for (LightType light : {LightType::Directional, LightType::Point}) {
        INFO("light type " << int(light));
        TintScene s;
        s.light = light;
        s.method = ShadowMethod::Virtual;
        const Color lit = middle(picture(g, s));
        s.panes = 1;
        const Color glass = middle(picture(g, s));
        s.solid = true;
        const Color solid = middle(picture(g, s));

        // One world from here on: its pages stay from one picture to the next.
        s.solid = false;
        World w;
        build(w, s);
        Entity pane = w.find("pane0");
        REQUIRE(w.get<MeshRenderer>(pane) != nullptr);
        const auto settled = [&] {
            for (int i = 0; i < 3; ++i) g.draw(w);
            for (int round = 0; round < 4 && g.renderer.complete_shadow_pages() > 0; ++round) g.draw(w);
            return middle(g.draw(w));
        };
        const auto near_to = [](const Color& a, const Color& b) {
            return std::fabs(a.r - b.r) < 0.03f && std::fabs(a.g - b.g) < 0.03f && std::fabs(a.b - b.b) < 0.03f;
        };
        CHECK(near_to(settled(), glass));
        w.get<MeshRenderer>(pane)->solidShadow = true;
        CHECK(near_to(settled(), solid));
        w.get<MeshRenderer>(pane)->solidShadow = false;
        CHECK(near_to(settled(), glass));
        w.set_active(pane, false);
        CHECK(near_to(settled(), lit));
        w.set_active(pane, true);
        CHECK(near_to(settled(), glass));
    }
}

TEST_CASE("shadow tint: smoke in or out of the scene draws no virtual page again") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    TintScene s;
    s.method = ShadowMethod::Virtual;
    s.smoke = 1;
    World w;
    build(w, s);
    Entity smoke = w.find("smoke0");
    REQUIRE(w.get<ParticleEmitter>(smoke) != nullptr);
    g.update(w, 1.0f / 30.0f);
    for (int i = 0; i < 3; ++i) g.draw(w);
    for (int round = 0; round < 4 && g.renderer.complete_shadow_pages() > 0; ++round) g.draw(w);
    g.draw(w);
    CHECK(g.renderer.stats().translucentShadowCasters > 0);
    for (bool casts : {false, true}) {
        w.get<ParticleEmitter>(smoke)->castShadow = casts;
        for (int i = 0; i < 3; ++i) {
            g.draw(w);
            CHECK(g.renderer.stats().shadowPagesDrawn == 0);
        }
    }
}

TEST_CASE("shadow tint: smoke that spreads leaves the solid shadows as they were") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    TintScene s;
    s.panes = 1;
    s.solid = true;
    s.cascades = 4;
    const Image before = picture(g, s);
    World w;
    build(w, s);
    // Far behind the camera's back: it shades nothing in view, but the box of the casters now reaches it.
    auto& p = w.add<ParticleEmitter>(make(w, "far smoke", {0, 5, 400}));
    p.is3D = true;
    p.emitting = false;
    p.rate = 0;
    p.burst = p.maxParticles = 1;
    p.lifetime = 1000;
    p.speed = 0;
    p.gravity = {0, 0, 0};
    p.castShadow = true;
    g.update(w, 1.0f / 30.0f);
    g.draw(w);
    const Image after = g.draw(w);
    CHECK(differing(before, after) < before.width * before.height / 200);
}

TEST_CASE("shadow tint: the emitters share the frame's particles") {
    CHECK(render::tint_particle_step(1, 1) == 1);
    CHECK(render::tint_particle_step(4096, 4096) == 1);
    CHECK(render::tint_particle_step(4097, 4096) == 2);
    // 256 full emitters: together no more than the frame's.
    const int step = render::tint_particle_step(4096, 256LL * 4096);
    CHECK((4096 + step - 1) / step * 256 <= render::kTintParticleFrame);
    CHECK(render::tint_particle_step(3, 1LL << 40) == 3);  // the least an emitter draws is one
}
