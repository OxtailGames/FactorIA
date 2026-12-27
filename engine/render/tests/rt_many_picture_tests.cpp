// M125.3b: pictures of the shadows from every light (rayTracing.localShadows "many", docs/design/ARCHITECTURE_RT_MANY_LIGHTS.md)
// on the real device of this build. A receiver's light from the point, spot and area lights comes from one or two rays a
// pixel, so the means over frames are what is compared: with the raster's own lights and with the path tracer. A machine
// that cannot run the mode says so and skips. No golden image.
#include "test_util.h"

#include <algorithm>
#include <cmath>
#include <string>
#include <vector>

#include "fa/render/raytracing.h"
#include "fa/render/renderer.h"
#include "renderer_test_access.h"
#include "gpu/device.h"
#include "rt_effect.h"

using namespace fa;
using namespace fa::test;

namespace {

struct ManyScene {
    int lights = 1;          // point lights on a grid above the floor
    bool firstOn = true;     // false: the first light is off (intensity 0)
    float boxX = 0.0f;       // the box's place
    float cameraX = 0.0f;    // the camera's
    bool shadows = true;     // Light.castShadows
};

void fill_world(World& w, const ManyScene& s) {
    Entity cam = make(w, "cam", {s.cameraX, 7, 8});
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 55;
    w.get<Transform>(cam)->rotation = {-42, 0, 0};
    w.settings().ambientLight = Color{0, 0, 0, 1};
    w.settings().skyColor = Color{0, 0, 0, 1};
    w.settings().horizonColor = Color{0, 0, 0, 1};
    w.settings().colorSpace = ColorSpace::Linear;
    const auto box = [&](const char* name, Vec3 at, Vec3 scale) {
        Entity e = make(w, name, at);
        w.get<Transform>(e)->scale = scale;
        auto& m = w.add<MeshRenderer>(e);
        m.mesh = "cube";
        m.color = Color{0.8f, 0.8f, 0.8f, 1};
    };
    box("floor", {0, -0.1f, 0}, {16, 0.2f, 16});
    box("box", {s.boxX, 0.75f, 0}, {1.5f, 1.5f, 1.5f});
    // A square grid over 10 x 10 m, 3 m up; the whole set's intensity does not depend on how many there are.
    const int side = std::max(1, int(std::ceil(std::sqrt(double(s.lights)))));
    for (int i = 0; i < s.lights; ++i) {
        const float x = side == 1 ? -2.5f : -5.0f + 10.0f * float(i % side) / float(side - 1);
        const float z = side == 1 ? 1.0f : -5.0f + 10.0f * float(i / side) / float(side - 1);
        Entity light = make(w, ("light" + std::to_string(i)).c_str(), {x, 3.0f, z});
        auto& l = w.add<Light>(light);
        l.type = LightType::Point;
        l.range = s.lights > 50 ? 5.0f : 14.0f;
        l.intensity = (i == 0 && !s.firstOn) ? 0.0f : 6.0f / float(std::max(1, s.lights > 50 ? s.lights / 8 : s.lights));
        l.castShadows = s.shadows;
    }
}

render::RayTracingSettings many_settings() {
    render::RayTracingSettings rt;
    rt.enabled = true;
    rt.shadows = render::RtShadows::Hard;
    rt.localShadows = render::RtLocalShadows::Many;
    return rt;
}

// The mean of `frames` pictures, in linear light, on a coarse grid of blocks.
constexpr int kBx = 16, kBy = 9;
using Blocks = std::vector<float>;

float linear_of(float c) { return c <= 0.04045f ? c / 12.92f : std::pow((c + 0.055f) / 1.055f, 2.4f); }

void add_blocks(const Image& img, Blocks& into, float weight) {
    into.resize(std::size_t(kBx * kBy), 0.0f);
    for (int by = 0; by < kBy; ++by)
        for (int bx = 0; bx < kBx; ++bx) {
            float sum = 0;
            int n = 0;
            for (int y = by * img.height / kBy; y < (by + 1) * img.height / kBy; ++y)
                for (int x = bx * img.width / kBx; x < (bx + 1) * img.width / kBx; ++x) {
                    const Color c = img.pixel(x, y);
                    sum += (linear_of(c.r) + linear_of(c.g) + linear_of(c.b)) / 3.0f;
                    ++n;
                }
            into[std::size_t(by * kBx + bx)] += weight * sum / float(std::max(n, 1));
        }
}

float mean_of(const Blocks& b) {
    float sum = 0;
    for (float v : b) sum += v;
    return sum / float(std::max<std::size_t>(b.size(), 1));
}

// The mean difference of the blocks, as a share of the reference's mean.
float difference(const Blocks& a, const Blocks& reference) {
    float sum = 0;
    for (std::size_t i = 0; i < a.size(); ++i) sum += std::fabs(a[i] - reference[i]);
    return sum / float(a.size()) / std::max(mean_of(reference), 1e-6f);
}

Image one_frame(Gfx& g, World& w) {
    g.renderer.update(w);
    return g.draw(w);
}

Blocks average(Gfx& g, World& w, int warmup, int frames) {
    for (int i = 0; i < warmup; ++i) one_frame(g, w);
    Blocks b;
    for (int i = 0; i < frames; ++i) add_blocks(one_frame(g, w), b, 1.0f / float(frames));
    return b;
}

struct Settings {
    Gfx& g;
    ~Settings() {
        g.renderer.set_ray_tracing(render::RayTracingSettings{});
        g.renderer.set_path_tracer(render::PathTracerSettings{});
    }
};

// Whether the mode draws here; the reason when not.
bool runs_many(Gfx& g) {
    g.renderer.set_ray_tracing(many_settings());
    World w;
    fill_world(w, {});
    for (int i = 0; i < 4; ++i) one_frame(g, w);
    const render::RtManyStatus st = g.renderer.ray_tracing_many_status();
    if (st.active) return true;
    MESSAGE("SKIPPED: the mode \"many\" does not run on this device: " << st.reason);
    return false;
}

}  // namespace

TEST_CASE("rt many picture: the mean over frames agrees with the path tracer's direct light") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const Settings restore{g};
    if (!runs_many(g)) return;
    for (const int lights : {1, 10, 500}) {
        CAPTURE(lights);
        ManyScene s;
        s.lights = lights;
        World w;
        fill_world(w, s);
        render::PathTracerSettings pt;
        pt.enabled = true;
        pt.maxBounces = 1;
        pt.samplesPerFrame = 32;
        pt.maxSamples = 1024;
        render::RayTracingSettings rt = many_settings();
        rt.localShadows = render::RtLocalShadows::Traced;
        rt.surfaces = render::RtSurfaceDetail::Full;
        g.renderer.set_ray_tracing(rt);
        g.renderer.set_path_tracer(pt);
        for (int i = 0; i < 34; ++i) one_frame(g, w);
        const render::PathTracerStatus st = g.renderer.path_tracer_status();
        REQUIRE_MESSAGE(st.active, st.failure);
        Blocks reference;
        add_blocks(one_frame(g, w), reference, 1.0f);
        g.renderer.set_path_tracer(render::PathTracerSettings{});
        g.renderer.set_ray_tracing(many_settings());
        const Blocks many = average(g, w, 8, 32);
        const render::RtManyStatus status = g.renderer.ray_tracing_many_status();
        CHECK(status.active);
        CHECK(status.lights == lights);
        const float ref = mean_of(reference), got = mean_of(many);
        MESSAGE(lights << " lights: path tracer mean " << ref << ", many " << got << ", block difference "
                       << difference(many, reference));
        CHECK(ref > 0.02f);
        CHECK(got == doctest::Approx(ref).epsilon(0.04));
        CHECK(difference(many, reference) < 0.04f);
    }
}
