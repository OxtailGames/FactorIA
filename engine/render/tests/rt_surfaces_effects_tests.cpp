// What the ray traced effects show with real surfaces (M125; docs/design/ARCHITECTURE_RT_SURFACE.md), through the renderer
// on the device of this build where it traces rays: a cutout has its holes in a traced shadow and in the ambient
// occlusion, a mirror shows a texture, and a far textured floor seen in that mirror does not shimmer.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <filesystem>
#include <fstream>
#include <iterator>
#include <string>

#include "fa/core/image.h"
#include "fa/render/raytracing.h"
#include "renderer_test_access.h"
#include "rt_scene.h"
#include "test_util.h"

using namespace fa;
using namespace fa::test;

namespace {

// The fence and the checker of the comparison scene, and a fence whose texture is clear all over.
void install_surface_files(const Gfx& g) {
    const std::filesystem::path from = fs::path_from_utf8(FA_REPO_ROOT) / "tools/cli/tests/fixtures/rt_compare/assets";
    const std::filesystem::path to = g.projectDir / "assets" / "rtsurf";
    std::filesystem::create_directories(to);
    for (const char* name : {"checker.png", "fence.png", "fence.gltf"})
        std::filesystem::copy_file(from / name, to / name, std::filesystem::copy_options::overwrite_existing);
    std::ifstream in(from / "fence.gltf", std::ios::binary);
    std::string gltf((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    const std::size_t at = gltf.find("fence.png");
    REQUIRE(at != std::string::npos);
    gltf.replace(at, 9, "clear.png");
    REQUIRE(fs::write_text("assets/rtsurf/clear.gltf", gltf).ok());
    Image clear;
    clear.width = 4;
    clear.height = 4;
    clear.rgba.assign(4 * 4 * 4, 0);
    REQUIRE(save_png(clear, "assets/rtsurf/clear.png").ok());
}

Entity camera(World& w, Vec3 at, float pitch) {
    Entity cam = make(w, "cam", at);
    w.get<Transform>(cam)->rotation = {pitch, 0, 0};
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 55;
    c.farPlane = 500.0f;
    return cam;
}

void sun(World& w, float pitch, bool shadows) {
    Entity e = make(w, "sun", {0, 10, 0});
    w.get<Transform>(e)->rotation = {pitch, 0, 0};
    auto& l = w.add<Light>(e);
    l.type = LightType::Directional;
    l.intensity = 1.0f;
    l.castShadows = shadows;
}

Entity floor_plane(World& w, float size) {
    Entity e = make(w, "floor", {0, 0, 0});
    w.get<Transform>(e)->scale = {size, 1, size};
    auto& mr = w.add<MeshRenderer>(e);
    mr.mesh = "plane";
    mr.roughness = 1.0f;
    return e;
}

// The fence quad (2 x 1.2 standing on y = 0) laid flat, facing up, `scale` times as big and centred on (0, y, 0).
void lying_fence(World& w, const char* mesh, float y, float scale) {
    Entity e = make(w, "fence", {0, y, 0.6f * scale});
    w.get<Transform>(e)->rotation = {-90, 0, 0};
    w.get<Transform>(e)->scale = {scale, scale, scale};
    w.add<MeshRenderer>(e).mesh = mesh;
}

Image settle(Gfx& g, World& w) {
    Image img;
    for (int i = 0; i < 8; ++i) img = g.render(w);  // the first frames build the structures
    return img;
}

float luma(const Image& img, int x, int y) {
    const std::size_t at = (std::size_t(y) * std::size_t(img.width) + std::size_t(x)) * 4;
    return 0.299f * float(img.rgba[at]) + 0.587f * float(img.rgba[at + 1]) + 0.114f * float(img.rgba[at + 2]);
}

struct Box {
    int x0, y0, x1, y1;
};

float mean_luma(const Image& img, Box b) {
    double sum = 0;
    for (int y = b.y0; y < b.y1; ++y)
        for (int x = b.x0; x < b.x1; ++x) sum += double(luma(img, x, y));
    return float(sum / double((b.x1 - b.x0) * (b.y1 - b.y0)));
}

float deviation(const Image& img, Box b) {
    const float mean = mean_luma(img, b);
    double sum = 0;
    for (int y = b.y0; y < b.y1; ++y)
        for (int x = b.x0; x < b.x1; ++x) sum += double((luma(img, x, y) - mean) * (luma(img, x, y) - mean));
    return float(std::sqrt(sum / double((b.x1 - b.x0) * (b.y1 - b.y0))));
}

float change(const Image& a, const Image& b, Box box) {
    double sum = 0;
    for (int y = box.y0; y < box.y1; ++y)
        for (int x = box.x0; x < box.x1; ++x) sum += double(std::fabs(luma(a, x, y) - luma(b, x, y)));
    return float(sum / double((box.x1 - box.x0) * (box.y1 - box.y0)));
}

// Restores the shared renderer's ray tracing setting.
struct RayTracingOn {
    Gfx& g;
    bool supported = false;
    explicit RayTracingOn(Gfx& gfx) : g(gfx) {
        supported = g.renderer.supports("raytracing") && g.renderer.supports("raytracingTextures");
        if (!supported) MESSAGE("skipped: this device does not trace textured surfaces");
    }
    ~RayTracingOn() { g.renderer.set_ray_tracing(render::RayTracingSettings{}); }
    int untraced() const {
        const render::RtScene* scene = RendererTestAccess::rt_scene(g.renderer);
        REQUIRE(scene != nullptr);
        REQUIRE(scene->active());
        return int(scene->stats().untracedCasters);
    }
};

}  // namespace

TEST_CASE("rt surfaces: a traced shadow has the holes of a cutout, and needs no cascade beside it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    RayTracingOn rays(g);
    if (!rays.supported) return;
    install_surface_files(g);
    World w;
    camera(w, {0, 4, 0}, -90);
    sun(w, -90, true);  // straight down
    floor_plane(w, 20);
    lying_fence(w, "assets/rtsurf/fence.gltf", 6.0f, 2.5f);  // above the camera: only its shadow is in the picture

    render::RayTracingSettings s;
    s.enabled = true;
    s.shadows = render::RtShadows::Hard;
    g.renderer.set_ray_tracing(s);
    const Image full = settle(g, w);
    CHECK(rays.untraced() == 0);
    s.surfaces = render::RtSurfaceDetail::Flat;
    g.renderer.set_ray_tracing(s);
    const Image flatHits = settle(g, w);
    CHECK(rays.untraced() == 1);  // without surfaces the rays pass through the cutout: the cascade draws its shadow
    g.renderer.set_ray_tracing(render::RayTracingSettings{});
    const Image mapped = settle(g, w);

    const Box under{100, 60, 220, 120};  // inside the fence's shadow
    const float lit = mean_luma(full, {4, 60, 24, 120});
    float darkest = lit;
    for (int y = under.y0; y < under.y1; ++y)
        for (int x = under.x0; x < under.x1; ++x) darkest = std::min(darkest, luma(full, x, y));
    REQUIRE(lit - darkest > 30.0f);
    int dark = 0, bright = 0;
    for (int y = under.y0; y < under.y1; ++y)
        for (int x = under.x0; x < under.x1; ++x) {
            dark += luma(full, x, y) < 0.5f * (lit + darkest) ? 1 : 0;
            bright += luma(full, x, y) >= 0.5f * (lit + darkest) ? 1 : 0;
        }
    const float total = float(dark + bright);
    CHECK(float(dark) / total > 0.3f);
    CHECK(float(bright) / total > 0.25f);
    int agree = 0;  // the same holes in the same places as the shadow map's, whose edge is another
    for (int y = under.y0; y < under.y1; ++y)
        for (int x = under.x0; x < under.x1; ++x)
            agree +=
                (luma(full, x, y) < 0.5f * (lit + darkest)) == (luma(mapped, x, y) < 0.5f * (lit + darkest)) ? 1 : 0;
    MESSAGE("dark share under the fence: ", float(dark) / total,
            "; agreeing with the shadow map: ", float(agree) / total,
            " (flat hits against it: ", change(flatHits, mapped, under), ")");
    CHECK(float(agree) / total > 0.85f);
}

TEST_CASE("rt surfaces: the holes of a cutout occlude no ambient light") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    RayTracingOn rays(g);
    if (!rays.supported) return;
    install_surface_files(g);
    render::RayTracingSettings s;
    s.enabled = true;
    s.ao = true;
    auto picture = [&](bool covered, render::RtSurfaceDetail detail) {
        World w;
        camera(w, {0, 4, 0}, -90);
        sun(w, -90, false);
        w.get<Light>(w.find("sun"))->intensity = 0.5f;
        w.get<MeshRenderer>(floor_plane(w, 20))->color = Color{0.4f, 0.4f, 0.4f, 1};  // grey: occlusion is not clipped
        if (covered) lying_fence(w, "assets/rtsurf/clear.gltf", 0.25f, 2.5f);
        s.surfaces = detail;
        g.renderer.set_ray_tracing(s);
        return settle(g, w);
    };
    const Box under{100, 60, 220, 120};
    const Image bare = picture(false, render::RtSurfaceDetail::Full);
    const Image holes = picture(true, render::RtSurfaceDetail::Full);
    const Image solid = picture(true, render::RtSurfaceDetail::Flat);
    MESSAGE("floor: ", mean_luma(bare, under), ", under the clear quad: ", mean_luma(holes, under),
            ", with flat hits: ", mean_luma(solid, under));
    CHECK(change(holes, bare, under) < 3.0f);
    CHECK(mean_luma(bare, under) - mean_luma(solid, under) > 10.0f);
}

TEST_CASE("rt surfaces: a mirror shows the texture of the floor, and a far floor in it does not shimmer") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    RayTracingOn rays(g);
    if (!rays.supported) return;
    install_surface_files(g);
    World w;
    const Entity cam = camera(w, {0, 1.5f, 4}, 0);
    sun(w, -60, false);
    const Entity ground = floor_plane(w, 80);
    w.get<MeshRenderer>(ground)->texture = "assets/rtsurf/checker.png";
    w.get<MeshRenderer>(ground)->uvScale = {30, 30};  // squares of 0.67 m
    Entity wall = make(w, "mirror", {0, 1.5f, -2});
    w.get<Transform>(wall)->scale = {10, 3, 0.1f};
    auto& m = w.add<MeshRenderer>(wall);
    m.mesh = "cube";
    m.metallic = 1.0f;
    m.roughness = 0.0f;

    render::RayTracingSettings s;
    s.enabled = true;
    s.reflections = true;
    g.renderer.set_ray_tracing(s);
    Image previous = settle(g, w);
    // Rows of the mirror below the horizon: `nearby` reflects floor 7 to 10 m away, `distant` 20 to 40 m away. The
    // composite mixes a fifth of the traced colour in where a mirror is seen head on, so the checker is faint in both.
    const Box nearby{60, 117, 260, 127}, distant{60, 97, 260, 102};
    const float close = deviation(previous, nearby), remote = deviation(previous, distant);
    MESSAGE("deviation in the mirror: near ", close, ", far ", remote);
    CHECK(close > 6.0f);   // the checker is there
    CHECK(remote < 3.0f);  // far away it is its average, not a pattern of single texels

    float worst = 0;
    for (int step = 1; step <= 6; ++step) {  // less than a pixel of the far floor per step
        w.get<Transform>(cam)->position.x = 0.013f * float(step);
        const Image next = g.render(w);
        worst = std::max(worst, change(previous, next, distant));
        previous = next;
    }
    MESSAGE("largest frame to frame change of the far floor: ", worst);
    CHECK(worst < 1.5f);
}
