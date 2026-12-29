// M125.3b: pictures of the shadows from every light (rayTracing.localShadows "many", docs/design/ARCHITECTURE_RT_MANY_LIGHTS.md)
// on the real device of this build. A receiver's light from the point, spot and area lights comes from one or two rays a
// pixel, so the means over frames are what is compared: with the raster's own lights and with the path tracer. A machine
// that cannot run the mode says so and skips. No golden image.
#include "test_util.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <string>
#include <vector>

#include "fa/render/raytracing.h"
#include "fa/render/renderer.h"
#include "fa/scene/terrain.h"
#include "renderer_test_access.h"
#include "gpu/device.h"
#include "mesh_batch.h"
#include "rt_effect.h"

using namespace fa;
using namespace fa::test;

namespace {

struct ManyScene {
    int lights = 1;        // point lights on a grid above the floor
    bool firstOn = true;   // false: the first light is off (intensity 0)
    float boxX = 0.0f;     // the box's place
    float cameraX = 0.0f;  // the camera's
    bool shadows = true;   // Light.castShadows
    bool terrain = false;  // the floor is a flat Terrain3D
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
    if (s.terrain)
        w.add<Terrain3D>(make(w, "floor", {0, 0, 0})).size = {16, 16};
    else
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
        l.intensity =
            (i == 0 && !s.firstOn) ? 0.0f : 6.0f / float(std::max(1, s.lights > 50 ? s.lights / 8 : s.lights));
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

// Of the mean of the three channels, or of one of them.
void add_blocks(const Image& img, Blocks& into, float weight, int channel = -1) {
    into.resize(std::size_t(kBx * kBy), 0.0f);
    for (int by = 0; by < kBy; ++by)
        for (int bx = 0; bx < kBx; ++bx) {
            float sum = 0;
            int n = 0;
            for (int y = by * img.height / kBy; y < (by + 1) * img.height / kBy; ++y)
                for (int x = bx * img.width / kBx; x < (bx + 1) * img.width / kBx; ++x) {
                    const Color c = img.pixel(x, y);
                    const float rgb[3] = {linear_of(c.r), linear_of(c.g), linear_of(c.b)};
                    sum += channel < 0 ? (rgb[0] + rgb[1] + rgb[2]) / 3.0f : rgb[channel];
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

namespace {

// The largest difference of a block.
float worst(const Blocks& a, const Blocks& b) {
    float w = 0;
    for (std::size_t i = 0; i < a.size(); ++i) w = std::max(w, std::fabs(a[i] - b[i]));
    return w;
}

Blocks single(Gfx& g, World& w) {
    Blocks b;
    add_blocks(one_frame(g, w), b, 1.0f);
    return b;
}

void add_camera(World& w, const char* name, float x, Rect viewport) {
    Entity cam = make(w, name, {x, 7, 8});
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 55;
    c.viewport = viewport;
    w.get<Transform>(cam)->rotation = {-42, 0, 0};
}

}  // namespace

TEST_CASE("rt many picture: a light switched off is gone within a few frames") {
    // Its own renderer: the noise is seeded by the frames it has drawn, so the shared one would make what lingers here
    // depend on the tests that ran before.
    Gfx g;
    REQUIRE(g.ok);
    const Settings restore{g};
    if (!runs_many(g)) return;
    g.renderer.set_ray_tracing(many_settings());
    // What is left of the light after 8 and after 32 frames, as a share of what it gave the block it lit most. One frame
    // is noisy, so it is the mean over several runs (each with its own samples) and with its sign: the noise averages
    // out and what lingers stays.
    for (const auto& [lights, at8, at32] :
         {std::array<float, 3>{2.0f, 0.15f, 0.06f}, std::array<float, 3>{9.0f, 0.15f, 0.07f},
          std::array<float, 3>{100.0f, 0.3f, 0.06f}}) {
        ManyScene s;
        s.lights = int(lights);
        CAPTURE(s.lights);
        ManyScene off = s;
        off.firstOn = false;
        World w, without;
        fill_world(w, s);
        fill_world(without, off);
        const Blocks steady = average(g, without, 96, 64);
        Blocks before = average(g, w, 96, 32);
        std::size_t lit = 0;
        for (std::size_t i = 1; i < before.size(); ++i)
            if (before[i] - steady[i] > before[lit] - steady[lit]) lit = i;
        const float had = before[lit] - steady[lit];
        CHECK(had > 0.05f);
        const float full = s.lights > 50 ? 6.0f / float(s.lights / 8) : 6.0f / float(s.lights);
        constexpr int kRuns = 6;
        float left8 = 0.0f, left32 = 0.0f;
        for (int run = 0; run < kRuns; ++run) {
            w.each<Light>([&](Entity e, Light& l) {
                if (e == w.find("light0")) l.intensity = full;
            });
            for (int i = 0; i < 64; ++i) one_frame(g, w);
            w.each<Light>([&](Entity e, Light& l) {
                if (e == w.find("light0")) l.intensity = 0.0f;
            });
            for (int k = 1; k <= 32; ++k) {
                const Blocks now = single(g, w);
                if (k == 8) left8 += (now[lit] - steady[lit]) / had / float(kRuns);
                if (k == 32) left32 += (now[lit] - steady[lit]) / had / float(kRuns);
            }
        }
        MESSAGE(s.lights << " lights: of one that went off, " << left8 << " is left after 8 frames and " << left32
                         << " after 32");
        CHECK(std::fabs(left8) < at8);
        CHECK(std::fabs(left32) < at32);
    }
}

TEST_CASE("rt many picture: eight lights that come or go leave what the others light alone") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const Settings restore{g};
    if (!runs_many(g)) return;
    g.renderer.set_ray_tracing(many_settings());
    // 8 blue lights, made first so that every other light comes after them in the grid's list, and 16 red ones: the red
    // channel is what the others light. The blue ones are switched off at once, or come on at once.
    for (const bool adds : {false, true}) {
        CAPTURE(adds);
        ManyScene none;
        none.lights = 0;
        World w;
        fill_world(w, none);
        std::vector<Entity> blue;
        for (int i = 0; i < 24; ++i) {
            const int at = i < 8 ? i * 3 : (i - 8) + (i - 8) / 2 + 1;  // every third place of the grid is a blue one
            const Vec3 p{-5.0f + 2.0f * float(at % 6), 3.0f, -4.5f + 3.0f * float(at / 6)};
            Entity e = make(w, ("lamp" + std::to_string(i)).c_str(), p);
            if (i < 8) {
                blue.push_back(e);
                if (adds) continue;
            }
            auto& l = w.add<Light>(e);
            l.type = LightType::Point;
            l.range = 14.0f;
            l.intensity = 0.4f;
            l.color = i < 8 ? Color{0, 0, 1, 1} : Color{1, 0, 0, 1};
        }
        for (int i = 0; i < 96; ++i) one_frame(g, w);
        Blocks before;
        for (int i = 0; i < 32; ++i) add_blocks(one_frame(g, w), before, 1.0f / 32.0f, 0);
        const float had = mean_of(before);
        CHECK(had > 0.02f);
        CHECK(g.renderer.ray_tracing_many_status().lights == (adds ? 16 : 24));
        for (const Entity e : blue) {
            if (!adds) {
                w.get<Light>(e)->intensity = 0.0f;
                continue;
            }
            auto& l = w.add<Light>(e);
            l.type = LightType::Point;
            l.range = 14.0f;
            l.intensity = 0.4f;
            l.color = Color{0, 0, 1, 1};
        }
        float least = 1e9f, most = 0.0f;
        for (int k = 1; k <= 8; ++k) {
            Blocks now;
            add_blocks(one_frame(g, w), now, 1.0f, 0);
            const float share = mean_of(now) / had;
            CAPTURE(k);
            CHECK(share > 0.9f);
            least = std::min(least, share);
            most = std::max(most, share);
        }
        CHECK(g.renderer.ray_tracing_many_status().lights == (adds ? 24 : 16));
        MESSAGE("8 lights " << std::string(adds ? "on" : "off")
                            << ": in the next 8 frames the others' light is between " << least << " and " << most
                            << " of what it was");
    }
}

namespace {

// The root mean square difference of two pictures' pixels, in linear light.
float pixel_error(const Image& img, const std::vector<float>& reference) {
    double sum = 0;
    for (int y = 0; y < img.height; ++y)
        for (int x = 0; x < img.width; ++x) {
            const Color c = img.pixel(x, y);
            const float d =
                (linear_of(c.r) + linear_of(c.g) + linear_of(c.b)) / 3.0f - reference[std::size_t(y * img.width + x)];
            sum += double(d) * double(d);
        }
    return float(std::sqrt(sum / double(img.width * img.height)));
}

}  // namespace

TEST_CASE("rt many picture: light channels light what they light without the reservoirs") {
    Light plain, function, other, baked;
    function.function = "mat/stripes.mat.json";
    other.lightChannels = 6;
    baked.mode = LightMode::Baked;
    CHECK_FALSE(render::light_in_loop(plain));
    CHECK(render::light_in_loop(function));
    CHECK(render::light_in_loop(other));
    CHECK(render::light_in_loop(baked));

    Gfx& g = gfx();
    REQUIRE(g.ok);
    const Settings restore{g};
    if (!runs_many(g)) return;
    // Without shadows the two ways give the same light. Lights 0 to 2 are off channel 0: the floor must not take them, and
    // a box of their channel must. Lights 3 to 5 are on both.
    ManyScene s;
    s.lights = 9;
    s.shadows = false;
    for (const int boxChannels : {1, 2, 3}) {
        CAPTURE(boxChannels);
        World w;
        fill_world(w, s);
        for (int i = 0; i < 6; ++i) w.get<Light>(w.find("light" + std::to_string(i)))->lightChannels = i < 3 ? 2 : 3;
        w.get<MeshRenderer>(w.find("box"))->lightChannels = boxChannels;
        render::RayTracingSettings loop = many_settings();
        loop.localShadows = render::RtLocalShadows::Traced;
        g.renderer.set_ray_tracing(loop);
        const Blocks reference = average(g, w, 8, 4);
        g.renderer.set_ray_tracing(many_settings());
        const Blocks many = average(g, w, 64, 32);
        CHECK(g.renderer.ray_tracing_many_status().active);
        const float d = difference(many, reference);
        // The box fills the blocks at the centre: the whole picture's mean would hide a light it lost.
        float boxMany = 0.0f, boxReference = 0.0f;
        for (int by = 3; by <= 4; ++by)
            for (int bx = 7; bx <= 8; ++bx) {
                boxMany += many[std::size_t(by * kBx + bx)];
                boxReference += reference[std::size_t(by * kBx + bx)];
            }
        const float box = boxMany / std::max(boxReference, 1e-6f);
        MESSAGE("box on channels " << boxChannels << ": the picture differs by " << d << ", the box has " << box
                                   << " of its light (" << boxReference / 4.0f << ")");
        CHECK(d < 0.05f);
        CHECK(std::fabs(box - 1.0f) < 0.05f);
    }
}

TEST_CASE("rt many picture: a step of the render scale keeps the reservoirs") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const Settings restore{g};
    if (!runs_many(g)) return;
    // Without the denoiser, which also starts again on a step and would hide what the reservoirs keep.
    struct Raw {
        Gfx& g;
        explicit Raw(Gfx& gfx) : g(gfx) { RendererTestAccess::rt_many_raw(g.renderer, true); }
        ~Raw() {
            RendererTestAccess::rt_many_raw(g.renderer, false);
            g.renderer.set_render_scale(1.0f, 1.0f);
        }
    } raw{g};
    g.renderer.set_ray_tracing(many_settings());
    ManyScene s;
    s.lights = 500;
    World w;
    fill_world(w, s);
    // What a picture at the smaller scale converges to.
    g.renderer.set_render_scale(0.5f, 1.0f);
    for (int i = 0; i < 16; ++i) one_frame(g, w);
    std::vector<float> reference;
    constexpr int kFrames = 64;
    for (int i = 0; i < kFrames; ++i) {
        const Image img = one_frame(g, w);
        reference.resize(std::size_t(img.width * img.height), 0.0f);
        for (int y = 0; y < img.height; ++y)
            for (int x = 0; x < img.width; ++x) {
                const Color c = img.pixel(x, y);
                reference[std::size_t(y * img.width + x)] +=
                    (linear_of(c.r) + linear_of(c.g) + linear_of(c.b)) / 3.0f / float(kFrames);
            }
    }
    // The first frame after a step, down and up: the reservoirs of the other size join.
    g.renderer.set_render_scale(1.0f, 1.0f);
    for (int i = 0; i < 16; ++i) one_frame(g, w);
    CHECK(RendererTestAccess::rt_many_reused(g.renderer));
    g.renderer.set_render_scale(0.5f, 1.0f);
    const float stepped = pixel_error(one_frame(g, w), reference);
    CHECK(RendererTestAccess::rt_many_reused(g.renderer));
    g.renderer.set_render_scale(1.0f, 1.0f);
    one_frame(g, w);
    CHECK(RendererTestAccess::rt_many_reused(g.renderer));
    // The same first frame with no history to join: a frame without the mode in between.
    g.renderer.set_render_scale(0.5f, 1.0f);
    render::RayTracingSettings traced = many_settings();
    traced.localShadows = render::RtLocalShadows::Traced;
    g.renderer.set_ray_tracing(traced);
    one_frame(g, w);
    g.renderer.set_ray_tracing(many_settings());
    const float fresh = pixel_error(one_frame(g, w), reference);
    CHECK_FALSE(RendererTestAccess::rt_many_reused(g.renderer));
    MESSAGE("first frame after a step of the render scale: error " << stepped << " with the reservoirs, " << fresh
                                                                   << " without any");
    CHECK(stepped < 0.85f * fresh);
}

TEST_CASE("rt many picture: a moved box leaves no trail, and a still scene does not boil") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const Settings restore{g};
    if (!runs_many(g)) return;
    g.renderer.set_ray_tracing(many_settings());
    for (const int lights : {1, 10}) {
        CAPTURE(lights);
        ManyScene s;
        s.lights = lights;
        ManyScene at = s;
        at.boxX = 3.0f;
        ManyScene from = s;
        from.boxX = -3.0f;
        World w, end;
        fill_world(w, from);
        fill_world(end, at);
        const Blocks steady = average(g, end, 96, 32);
        const Blocks start = average(g, w, 96, 32);
        for (int k = 1; k <= 24; ++k) {
            w.get<Transform>(w.find("box"))->position.x = -3.0f + 0.25f * float(k);
            one_frame(g, w);
        }
        for (int k = 1; k <= 8; ++k) {
            const Blocks now = single(g, w);
            if (k != 4 && k != 8) continue;
            const float left = worst(now, steady) / worst(start, steady);
            MESSAGE(lights << " lights, " << k << " frames after the box stopped: " << left
                           << " of the change is left");
            CHECK(left < 0.15f);
        }
    }
    for (const int lights : {1, 10, 500}) {
        CAPTURE(lights);
        ManyScene s;
        s.lights = lights;
        World w;
        fill_world(w, s);
        for (int i = 0; i < 96; ++i) one_frame(g, w);
        std::vector<float> sum, squares;
        for (int f = 0; f < 32; ++f) {
            const Image img = one_frame(g, w);
            sum.resize(std::size_t(img.width * img.height), 0.0f);
            squares.resize(sum.size(), 0.0f);
            for (int y = 0; y < img.height; ++y)
                for (int x = 0; x < img.width; ++x) {
                    const float v = img.pixel(x, y).g;
                    sum[std::size_t(y * img.width + x)] += v;
                    squares[std::size_t(y * img.width + x)] += v * v;
                }
        }
        std::vector<float> spread(sum.size());
        double total = 0;
        for (std::size_t i = 0; i < sum.size(); ++i) {
            const float m = sum[i] / 32.0f;
            spread[i] = std::sqrt(std::max(0.0f, squares[i] / 32.0f - m * m));
            total += spread[i];
        }
        std::sort(spread.begin(), spread.end());
        const double mean = total / double(spread.size());
        const float high = spread[spread.size() * 99 / 100];
        MESSAGE(lights << " lights: standard deviation of a pixel over 32 frames: mean " << mean << ", 99% " << high
                       << " (display values 0..1)");
        CHECK(mean < 0.006);
        CHECK(high < 0.04f);
    }
}

TEST_CASE(
    "rt many picture: two runs give the same pictures, and neither a camera cut nor a second view mixes histories") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const Settings restore{g};
    if (!runs_many(g)) return;
    g.renderer.set_ray_tracing(render::RayTracingSettings{});
    ManyScene s;
    s.lights = 10;
    World w;
    fill_world(w, s);
    // Two renderers that draw the same frames from their first one.
    std::vector<std::uint8_t> first;
    for (int run = 0; run < 2; ++run) {
        Renderer r;
        RendererDesc d;
        d.designWidth = 320;
        d.designHeight = 180;
        d.sampleCount = 1;
        d.headless = true;
        d.adoptContext = true;
        std::string err;
        REQUIRE_MESSAGE(r.init(d, g.gpu.environment(), &err), err);
        r.set_ray_tracing(many_settings());
        Image img;
        for (int i = 0; i < 12; ++i) {
            r.update(w);
            r.begin_frame();
            r.render_world(w, 0.0f);
            r.end_frame();
            g.gpu.end_frame();
        }
        REQUIRE_MESSAGE(r.capture(img, &err), err);
        CHECK(r.ray_tracing_many_status().active);
        if (run == 0)
            first = img.rgba;
        else
            CHECK(img.rgba == first);
        r.shutdown();
    }
    g.renderer.set_ray_tracing(many_settings());
    // A cut: the first frame from the new place already shows it, within the noise of a first frame.
    ManyScene moved = s;
    moved.cameraX = 5.0f;
    World there;
    fill_world(there, moved);
    const Blocks steady = average(g, there, 96, 32);
    const Blocks here = average(g, w, 96, 32);
    w.get<Transform>(w.find("cam"))->position.x = 5.0f;
    const Blocks cut = single(g, w);
    MESSAGE("first frame after a cut: difference " << difference(cut, steady) << " (from the old view "
                                                   << difference(here, steady) << ")");
    CHECK(difference(cut, steady) < 0.06f);
    // Two cameras side by side: each half is its own camera's picture, against the lights' raster loop with shadow maps.
    World two;
    fill_world(two, ManyScene{});
    two.destroy(two.find("cam"));
    two.flush();
    add_camera(two, "left", -4.0f, Rect{0.0f, 0.0f, 0.5f, 1.0f});
    add_camera(two, "right", 4.0f, Rect{0.5f, 0.0f, 0.5f, 1.0f});
    render::RayTracingSettings raster = many_settings();
    raster.localShadows = render::RtLocalShadows::Traced;
    g.renderer.set_ray_tracing(raster);
    const Blocks reference = average(g, two, 8, 1);
    g.renderer.set_ray_tracing(many_settings());
    const Blocks both = average(g, two, 64, 32);
    MESSAGE("two cameras: block difference " << difference(both, reference));
    CHECK(difference(both, reference) < 0.04f);
}

TEST_CASE("rt many picture: two levels of detail cross-fading are both lit by the reservoirs") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const Settings restore{g};
    if (!runs_many(g)) return;
    g.renderer.set_ray_tracing(many_settings());
    ManyScene s;
    s.lights = 10;
    World w;
    fill_world(w, s);
    // Both levels are the same cube, so the picture of a fade is the picture of a settled frame: the discard program's
    // fragments read the reservoirs' light like the others.
    Entity box = w.find("box");
    auto& m = *w.get<MeshRenderer>(box);
    m.lods = Json::array({Json{{"mesh", "cube"}, {"distance", 30.0f}}});
    m.lodCrossFade = 4.0f;
    const Blocks settled = average(g, w, 64, 16);
    CHECK(g.renderer.stats().lodCrossFades == 0);
    const int plain = RendererTestAccess::rt_shadow_draws(g.renderer).many;
    CHECK(plain > 0);
    w.get<MeshRenderer>(box)->lods = Json::array({Json{{"mesh", "cube"}, {"distance", 2.0f}}});
    Blocks fading;
    int frames = 0;
    for (int i = 0; i < 12; ++i) {
        const Image img = one_frame(g, w);
        if (g.renderer.stats().lodCrossFades == 0) continue;
        add_blocks(img, fading, 1.0f);
        ++frames;
        CHECK(RendererTestAccess::rt_shadow_draws(g.renderer).many > plain);  // the box left its batch, as two draws
    }
    REQUIRE(frames > 0);
    for (float& v : fading) v /= float(frames);
    MESSAGE("block difference during a cross-fade: " << difference(fading, settled) << " over " << frames << " frames");
    CHECK(difference(fading, settled) < 0.02f);
}

TEST_CASE("rt many picture: area lights, emissive surfaces and the colour of glass agree with the path tracer") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const Settings restore{g};
    if (!runs_many(g)) return;
    for (const int what :
         {0, 1, 2}) {  // an area light, an emissive cube, a red pane between a point light and the floor
        CAPTURE(what);
        ManyScene s;
        s.lights = 1;
        World w;
        fill_world(w, s);
        Entity light = w.find("light0");
        const auto box = [&](const char* name, Vec3 at, Vec3 scale) -> MeshRenderer& {
            Entity e = make(w, name, at);
            w.get<Transform>(e)->scale = scale;
            auto& m = w.add<MeshRenderer>(e);
            m.mesh = "cube";
            return m;
        };
        if (what == 0) {
            auto& l = *w.get<Light>(light);
            l.type = LightType::Area;
            l.size = {2.0f, 2.0f};
            l.intensity = 4.0f;
            w.get<Transform>(light)->rotation = {-90, 0, 0};
        } else if (what == 1) {
            w.get<Light>(light)->intensity = 0.0f;
            MeshRenderer& m = box("lamp", {-3.0f, 0.5f, 1.0f}, {1.0f, 1.0f, 1.0f});
            m.emissive = Color{6.0f, 5.4f, 4.8f, 1};
        } else {
            MeshRenderer& m = box("pane", {-1.25f, 1.6f, 0.5f}, {2.5f, 0.05f, 2.5f});
            m.transmission = 1.0f;
            m.color = Color{1.0f, 0.3f, 0.3f, 1};
        }
        render::PathTracerSettings pt;
        pt.enabled = true;
        pt.maxBounces = 1;
        pt.samplesPerFrame = 32;
        pt.maxSamples = 2048;
        render::RayTracingSettings rt = many_settings();
        rt.localShadows = render::RtLocalShadows::Traced;
        rt.surfaces = render::RtSurfaceDetail::Full;
        g.renderer.set_ray_tracing(rt);
        g.renderer.set_path_tracer(pt);
        for (int i = 0; i < 66; ++i) one_frame(g, w);
        const render::PathTracerStatus st = g.renderer.path_tracer_status();
        REQUIRE_MESSAGE(st.active, st.failure);
        const Image expected = one_frame(g, w);
        g.renderer.set_path_tracer(render::PathTracerSettings{});
        g.renderer.set_ray_tracing(many_settings());
        for (int i = 0; i < 16; ++i) one_frame(g, w);
        Blocks reference[3], many[3];
        for (int c = 0; c < 3; ++c) add_blocks(expected, reference[c], 1.0f, c);
        for (int i = 0; i < 32; ++i) {
            const Image img = one_frame(g, w);
            for (int c = 0; c < 3; ++c) add_blocks(img, many[c], 1.0f / 32.0f, c);
        }
        const render::RtManyStatus status = g.renderer.ray_tracing_many_status();
        CHECK(status.active);
        CHECK(status.emitters == (what == 1 ? 1 : 0));
        for (int c = 0; c < 3; ++c) {
            MESSAGE("case " << what << " channel " << c << ": path tracer mean " << mean_of(reference[c]) << ", many "
                            << mean_of(many[c]) << ", block difference " << difference(many[c], reference[c]));
            CHECK(mean_of(reference[c]) > 0.01f);
            CHECK(difference(many[c], reference[c]) < 0.08f);
        }
    }
}

TEST_CASE("rt many picture: a terrain is lit by the reservoirs like a mesh") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const Settings restore{g};
    if (!runs_many(g)) return;
    ManyScene s;
    s.lights = 10;
    s.shadows = false;  // nothing casts: the raster's own light loop is the reference
    s.terrain = true;
    World w;
    fill_world(w, s);
    g.renderer.set_ray_tracing(render::RayTracingSettings{});
    const Blocks raster = average(g, w, 16, 1);
    g.renderer.set_ray_tracing(many_settings());
    const Blocks many = average(g, w, 16, 32);
    CHECK(g.renderer.ray_tracing_many_status().active);
    MESSAGE("terrain: raster mean " << mean_of(raster) << ", many " << mean_of(many) << ", block difference "
                                    << difference(many, raster));
    CHECK(mean_of(raster) > 0.02f);
    CHECK(difference(many, raster) < 0.04f);
}
