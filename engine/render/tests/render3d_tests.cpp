#include "fa/core/engine_version.h"
#include "test_util.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <iterator>
#include <limits>
#include <memory>
#include <mutex>
#include <string>
#include <string_view>
#include <vector>

#include "fa/scene/anim_bake.h"
#include "fa/scene/animation.h"
#include "fa/scene/crowd_render.h"

#include "gpu/sokol_device.h"  // the sokol calls this test makes to check the GPU directly
#include "mesh_batch.h"
#include "gpu/recording_device.h"
#include "render_internal.h"  // material_shader_desc
#include "renderer_env.h"     // kEnvPasses: the draws of one bake of the sky environment
#include "renderer_test_access.h"
#include "shaders/mesh.glsl.h"  // mesh_mesh_shader_desc: what the converter of the twins must reproduce

using namespace fa;
using namespace fa::test;
using fa::render::kEnvPasses;
using fa::render::kEnvTimeStep;

namespace {
void add_camera(World& w, Vec3 pos, Vec3 lookAt) {
    Entity cam = make(w, "cam", pos);
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 60;
    Vec3 f = normalize(lookAt - pos);
    // forward = -Z rotated by (pitch, yaw): yaw = atan2(-f.x, -f.z), pitch = asin(f.y)
    float yaw = degrees(std::atan2(-f.x, -f.z));
    float pitch = degrees(std::asin(f.y));
    w.get<Transform>(cam)->rotation = {pitch, yaw, 0};
}
Entity add_mesh(World& w, const char* mesh, Vec3 pos, Color color, Vec3 scale = {1, 1, 1}) {
    Entity e = make(w, mesh, pos);
    w.get<Transform>(e)->scale = scale;
    auto& m = w.add<MeshRenderer>(e);
    m.mesh = mesh;
    m.color = color;
    return e;
}
Entity add_light(World& w, LightType type, Vec3 pos, Vec3 rot, float intensity = 1.0f, Color c = Color::white()) {
    Entity e = make(w, "light", pos);
    w.get<Transform>(e)->rotation = rot;
    auto& l = w.add<Light>(e);
    l.type = type;
    l.intensity = intensity;
    l.color = c;
    l.range = 12;
    return e;
}
}  // namespace

TEST_CASE("3D primitives with directional + point light, sky, fog off") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    add_camera(w, {0, 3, 7}, {0, 0.5f, 0});
    w.settings().ambientLight = Color{0.15f, 0.15f, 0.2f, 1};
    add_mesh(w, "plane", {0, -0.5f, 0}, Color::hex(0x808890), {12, 1, 12});
    add_mesh(w, "cube", {-3.2f, 0, 0}, Color::hex(0xe04040));
    add_mesh(w, "sphere", {-1.6f, 0, 0}, Color::hex(0x40c040));
    add_mesh(w, "cylinder", {0, 0, 0}, Color::hex(0x4060e0));
    add_mesh(w, "capsule", {1.6f, 0.5f, 0}, Color::hex(0xe0c040));
    add_mesh(w, "cone", {3.2f, 0, 0}, Color::hex(0xc040e0));
    add_light(w, LightType::Directional, {0, 5, 0}, {-50, 30, 0}, 0.9f);
    add_light(w, LightType::Point, {0, 2, 3}, {0, 0, 0}, 1.2f, Color::hex(0xffa040));
    Image img = g.render(w);
    CHECK(g.renderer.stats().meshes == 6);
    CHECK(g.renderer.stats().lights == 2);
    // sky at the top of the frame, lit geometry in the middle
    Color sky = img.pixel(160, 2);
    CHECK(sky.b > 0.5f);
    expect_golden(img, "3d_primitives");
}

TEST_CASE("3D shadows, spot light, emissive, unlit, fog, transparency") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    add_camera(w, {4, 4, 7}, {0, 0.3f, 0});
    w.settings().ambientLight = Color{0.1f, 0.1f, 0.12f, 1};
    w.settings().fogDensity = 0.03f;
    w.settings().fogColor = Color::hex(0xa0b0c0);
    add_mesh(w, "plane", {0, -0.5f, 0}, Color::hex(0xb0b0b0), {14, 1, 14});
    add_mesh(w, "cube", {0, 0.5f, 0}, Color::hex(0xd0d0d0), {1.5f, 2, 1.5f});
    Entity glow = add_mesh(w, "sphere", {-2.5f, 0, 1}, Color::hex(0x202020));
    w.get<MeshRenderer>(glow)->emissive = Color{1.0f, 0.4f, 0.1f, 1};
    Entity unlit = add_mesh(w, "cube", {2.5f, 0, 1}, Color::hex(0x40ff40), {0.8f, 0.8f, 0.8f});
    w.get<MeshRenderer>(unlit)->unlit = true;
    Entity glass = add_mesh(w, "sphere", {1, 0, 2.5f}, Color{0.3f, 0.6f, 1.0f, 0.4f});
    w.get<MeshRenderer>(glass)->castShadows = false;
    Entity sun = add_light(w, LightType::Directional, {0, 5, 0}, {-45, -35, 0}, 1.0f);
    w.get<Light>(sun)->castShadows = true;
    Image img = g.render(w);
    expect_golden(img, "3d_shadows_fog");
    // The unlit cube is pure green regardless of lighting/fog-free region.
    CHECK(img.width == 320);
}

TEST_CASE("3D scene mixes billboard particles, text and sprites") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    add_camera(w, {0, 2, 6}, {0, 0.5f, 0});
    add_mesh(w, "cube", {0, 0.5f, 0}, Color::hex(0xc0c0c0));
    add_light(w, LightType::Directional, {0, 5, 0}, {-50, 30, 0}, 1.0f);
    Entity fx = make(w, "fx", {1.5f, 0, 1});
    auto& p = w.add<ParticleEmitter>(fx);
    p.is3D = true;
    p.rate = 0;
    p.burst = 80;
    p.speed = 2;
    p.spread = 35;
    p.startSize = 0.3f;
    p.endSize = 0.05f;
    p.gravity = {0, -1, 0};
    p.startColor = Color::hex(0xffa020);
    p.endColor = Color{1, 0.3f, 0, 0};
    Entity label = make(w, "label", {-1, 2, 0});
    auto& t = w.add<Text>(label);
    t.text = "3D label";
    t.fontSize = 0.5f;
    t.pivot = {0.5f, 0.5f};
    t.align = Align::Center;
    Entity spr = make(w, "spr", {-2, 0.5f, 1});
    auto& s = w.add<Sprite>(spr);
    s.size = {1, 1};
    s.color = Color::hex(0xff4080);
    Image img;
    for (int i = 0; i < 10; ++i) img = g.render(w, 1.0f / 30.0f);
    CHECK(g.renderer.stats().particles > 10);
    expect_golden(img, "3d_mixed");
}

TEST_CASE("glTF loading builds meshes from a GLB") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    // Minimal embedded-buffer glTF: one triangle, node translated by (0,0,0) and scaled 2.
    const char* gltf = R"({
      "asset":{"version":"2.0"},
      "scene":0,"scenes":[{"nodes":[0]}],
      "nodes":[{"mesh":0,"scale":[2,2,2]}],
      "meshes":[{"primitives":[{"attributes":{"POSITION":0},"material":0}]}],
      "materials":[{"pbrMetallicRoughness":{"baseColorFactor":[0.2,0.8,0.2,1]},"doubleSided":true}],
      "buffers":[{"byteLength":36,"uri":"data:application/octet-stream;base64,AAAAAAAAAAAAAAAAAACAPwAAAAAAAAAAAAAAAAAAgD8AAAAA"}],
      "bufferViews":[{"buffer":0,"byteLength":36}],
      "accessors":[{"bufferView":0,"componentType":5126,"count":3,"type":"VEC3","min":[0,0,0],"max":[1,1,0]}]
    })";
    REQUIRE(fs::write_text("assets/tri.gltf", gltf).ok());
    World w;
    add_camera(w, {0.5f, 0.5f, 4}, {0.5f, 0.5f, 0});
    Entity e = make(w, "model", {-0.5f, -0.5f, 0});
    w.add<MeshRenderer>(e).mesh = "assets/tri.gltf";
    add_light(w, LightType::Directional, {0, 5, 0}, {-30, 0, 0}, 1.0f);
    clear_recent_logs();
    Image img = g.render(w);
    CHECK(error_count() == 0);
    CHECK(g.renderer.stats().triangles == 1);
    Color c = img.pixel(160, 100);
    CHECK(c.g > c.r);
}

TEST_CASE("a model read again gives back the pictures embedded in it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    // one triangle with a base colour picture inside the file (a 1x1 PNG as a data URI)
    const char* gltf = R"({
      "asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0]}],"nodes":[{"mesh":0}],
      "meshes":[{"primitives":[{"attributes":{"POSITION":0},"material":0}]}],
      "materials":[{"pbrMetallicRoughness":{"baseColorTexture":{"index":0}},"doubleSided":true}],
      "textures":[{"source":0}],
      "images":[{"uri":"data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8DwHwAFBQIAX8jx0gAAAABJRU5ErkJggg=="}],
      "buffers":[{"byteLength":36,"uri":"data:application/octet-stream;base64,AAAAAAAAAAAAAAAAAACAPwAAAAAAAAAAAAAAAAAAgD8AAAAA"}],
      "bufferViews":[{"buffer":0,"byteLength":36}],
      "accessors":[{"bufferView":0,"componentType":5126,"count":3,"type":"VEC3","min":[0,0,0],"max":[1,1,0]}]
    })";
    REQUIRE(fs::write_text("assets/embedded_tri.gltf", gltf).ok());
    World w;
    add_camera(w, {0.5f, 0.5f, 4}, {0.5f, 0.5f, 0});
    Entity e = make(w, "model", {0, 0, 0});
    w.add<MeshRenderer>(e).mesh = "assets/embedded_tri.gltf";
    add_light(w, LightType::Directional, {0, 5, 0}, {-30, 0, 0}, 1.0f);
    clear_recent_logs();
    const std::size_t before = g.renderer.embedded_texture_count();
    g.render(w);
    REQUIRE(g.renderer.embedded_texture_count() == before + 1);
    for (int i = 0; i < 4; ++i) {
        g.renderer.reload_asset("assets/embedded_tri.gltf");
        g.render(w);
        CHECK(g.renderer.embedded_texture_count() == before + 1);
    }
    CHECK(error_count() == 0);
    CHECK(g.renderer.stats().triangles == 1);
}

// ---------------------------------------------------------------------------
// M18: production 3D rendering (culling, instancing, lights, tangents, PBR + IBL)
// ---------------------------------------------------------------------------
namespace {
// Tiled "domes" normal map (tangent space, +Y up, glTF convention): a grid of round bumps.
void write_dome_normal_map(const char* path) {
    const int size = 64, cells = 2, cell = size / cells;
    Image img;
    img.width = img.height = size;
    img.rgba.resize(std::size_t(size) * size * 4);
    for (int y = 0; y < size; ++y) {
        for (int x = 0; x < size; ++x) {
            float lx = (float(x % cell) + 0.5f) / float(cell) * 2.0f - 1.0f;
            float ly =
                -((float(y % cell) + 0.5f) / float(cell) * 2.0f - 1.0f);  // image y is down, tangent-space y is up
            float r2 = lx * lx + ly * ly;
            Vec3 n = r2 < 1.0f ? normalize(Vec3{lx * 1.6f, ly * 1.6f, 1.0f}) : Vec3{0, 0, 1};
            std::uint8_t* p = &img.rgba[(std::size_t(y) * size + x) * 4];
            p[0] = std::uint8_t(std::lround((n.x * 0.5f + 0.5f) * 255.0f));
            p[1] = std::uint8_t(std::lround((n.y * 0.5f + 0.5f) * 255.0f));
            p[2] = std::uint8_t(std::lround((n.z * 0.5f + 0.5f) * 255.0f));
            p[3] = 255;
        }
    }
    REQUIRE(save_png(img, path).ok());
}
}  // namespace

TEST_CASE("10 000 instanced cubes draw in one draw call per material part") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    add_camera(w, {0, 120, 0.5f}, {0, 0, 0});
    add_light(w, LightType::Directional, {0, 5, 0}, {-60, 20, 0}, 1.0f);
    std::vector<Entity> cubes;
    for (int z = 0; z < 100; ++z)
        for (int x = 0; x < 100; ++x)
            cubes.push_back(
                add_mesh(w, "cube", {float(x) - 49.5f, 0, float(z) - 49.5f}, Color::hex(0xe04040), {0.6f, 0.6f, 0.6f}));
    Image img = g.render(w);
    RenderStats s = g.renderer.stats();
    CHECK(s.meshes == 10000);
    CHECK(s.meshesCulled == 0);
    CHECK(s.meshBatches == 1);
    CHECK(s.triangles == 12 * 10000);
    CHECK(s.drawCalls == 2);  // the sky + one instanced draw for the cube's only part
    Color mid = img.pixel(160, 90);
    CHECK(mid.r > mid.b);  // the red cubes cover the middle of the frame
    // A second material makes a second batch and a second draw, nothing more.
    for (std::size_t i = 0; i < cubes.size(); i += 2) w.get<MeshRenderer>(cubes[i])->color = Color::hex(0x40e040);
    g.render(w);
    s = g.renderer.stats();
    CHECK(s.meshes == 10000);
    CHECK(s.meshBatches == 2);
    CHECK(s.drawCalls == 3);
    CHECK(s.to_json()["meshBatches"] == 2);
}

TEST_CASE("meshes outside the camera frustum are not submitted") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    add_camera(w, {0, 2, 8}, {0, 0, 0});
    add_mesh(w, "cube", {0, 0, 0}, Color::hex(0xc0c0c0));
    for (int i = 0; i < 50; ++i) add_mesh(w, "cube", {float(i), 0, 30}, Color::hex(0xc0c0c0));    // behind the camera
    for (int i = 0; i < 50; ++i) add_mesh(w, "cube", {-500, 0, float(i)}, Color::hex(0xc0c0c0));  // far to the left
    Entity sun = add_light(w, LightType::Directional, {0, 5, 0}, {-60, 20, 0}, 1.0f);
    g.render(w);
    RenderStats s = g.renderer.stats();
    CHECK(s.meshes == 1);
    CHECK(s.meshesCulled == 100);
    CHECK(s.triangles == 12);
    CHECK(s.drawCalls == 2);  // sky + the one visible cube: the 100 others cost no draw at all
    CHECK(s.shadowCasters == 0);
    // With a shadow-casting sun the off-screen cubes still cast: the shadow pass draws them, the main pass does not.
    w.get<Light>(sun)->castShadows = true;
    g.render(w);
    s = g.renderer.stats();
    CHECK(s.meshes == 1);
    CHECK(s.meshesCulled == 100);
    CHECK(s.drawCalls == 3);        // shadow (one instanced draw) + sky + main
    CHECK(s.shadowCasters == 101);  // the visible cube and the 100 off-screen ones that still cast
    CHECK(s.to_json()["shadowCasters"] == 101);
}

TEST_CASE("frustum test of a box, both depth conventions") {
    for (bool z01 : {false, true}) {
        Mat4 vp = Mat4::perspective(60.0f, 1.0f, 0.1f, 100.0f, z01);  // camera at the origin looking down -Z
        Vec3 lo{-0.5f, -0.5f, -0.5f}, hi{0.5f, 0.5f, 0.5f};
        CHECK(fa::render::box_in_frustum(vp, z01, lo, hi, Mat4::translate({0, 0, -10})));
        CHECK_FALSE(fa::render::box_in_frustum(vp, z01, lo, hi, Mat4::translate({0, 0, 10})));     // behind
        CHECK_FALSE(fa::render::box_in_frustum(vp, z01, lo, hi, Mat4::translate({100, 0, -10})));  // to the side
        CHECK_FALSE(fa::render::box_in_frustum(vp, z01, lo, hi, Mat4::translate({0, 0, -200})));   // beyond far
        CHECK(fa::render::box_in_frustum(vp, z01, lo * 50.0f, hi * 50.0f,
                                         Mat4::translate({0, 0, -20})));  // contains the camera
    }
}

TEST_CASE("lights over the limit: the most relevant ones are kept") {
    using fa::render::LightData;
    static_assert(fa::render::kMaxLights == 1024 && fa::render::kMaxDirectionalLights == 32);
    std::vector<LightData> lights;
    for (int i = 0; i < 1040; ++i) {
        LightData l;
        l.rank = i == 1039 ? 0 : 2;
        l.score = float(i);
        lights.push_back(l);
    }
    int dropped = fa::render::select_lights(lights, fa::render::kMaxLights);
    CHECK(dropped == 16);
    REQUIRE(lights.size() == 1024);
    CHECK(lights[0].rank == 0);           // the shadow caster first
    CHECK(lights[1].score == 1038.0f);    // then the most relevant
    CHECK(lights.back().score == 16.0f);  // scores 0..15 are the ones gone
    // 40 directional lights: 32 stay, the brightest ones, and the local lights keep their place after them.
    lights.clear();
    for (int i = 0; i < 40; ++i) {
        LightData l;
        l.rank = 1;
        l.score = float(i);
        lights.push_back(l);
    }
    LightData local;
    local.score = 5.0f;
    lights.push_back(local);
    dropped = fa::render::select_lights(lights, fa::render::kMaxLights);
    CHECK(dropped == 8);
    REQUIRE(lights.size() == 33);
    CHECK(lights[0].score == 39.0f);
    CHECK(lights[31].score == 8.0f);
    CHECK(lights[32].rank == 2);
    // Through the renderer: 40 point lights in view all reach the shader (before the clusters of M73.1 it was 32).
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    add_camera(w, {0, 3, 7}, {0, 0, 0});
    add_mesh(w, "sphere", {0, 0, 0}, Color::hex(0xd0d0d0));
    for (int i = 0; i < 40; ++i) add_light(w, LightType::Point, {float(i) * 0.1f - 2, 2, 0}, {0, 0, 0}, 0.2f);
    g.render(w);
    CHECK(g.renderer.stats().lights == 40);
    CHECK(g.renderer.stats().lightsDropped == 0);
    CHECK(g.renderer.stats().lightClusters > 0);
    CHECK(g.renderer.stats().lightMaxPerCluster == 40);
}

TEST_CASE(
    "clustered lights: the frustum cull keeps a light outside the view whose range reaches in, with few lights too") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    add_camera(w, {0, 0, 10}, {0, 0, 0});
    add_mesh(w, "plane", {0, -0.5f, 0}, Color::hex(0xd0d0d0), {20, 1, 20});
    // Far to the side, outside the view: the first reaches into it, the second does not.
    Entity reaching = add_light(w, LightType::Point, {60, 0, 0}, {0, 0, 0}, 1.0f);
    w.get<Light>(reaching)->range = 100.0f;
    Entity outside = add_light(w, LightType::Point, {-60, 0, 0}, {0, 0, 0}, 1.0f);
    w.get<Light>(outside)->range = 2.0f;
    g.render(w);
    CHECK(g.renderer.stats().lights == 1);
    CHECK(g.renderer.stats().lightsCulled == 1);
    // With only the reaching light nothing is culled.
    w.destroy(outside);
    g.render(w);
    CHECK(g.renderer.stats().lights == 1);
    CHECK(g.renderer.stats().lightsCulled == 0);
}

TEST_CASE("clustered lights: 256 coloured point lights over a floor, every one reaches the shader (golden)") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    add_camera(w, {0, 11, 9}, {0, 0, 0});
    w.settings().ambientLight = Color{0.02f, 0.02f, 0.03f, 1};
    add_mesh(w, "plane", {0, -0.5f, 0}, Color::hex(0xd0d0d0), {20, 1, 20});
    add_mesh(w, "sphere", {-2.0f, 0.2f, 0}, Color::hex(0xf0f0f0));
    add_mesh(w, "cube", {2.0f, 0.1f, 1.0f}, Color::hex(0xf0f0f0), {1.2f, 1.2f, 1.2f});
    // A 16 x 16 grid, 1.4 m apart, each light with a range that reaches its neighbours: a floor lit by 256 lights, which the 32 of
    // the shader before M73.1 could not.
    for (int z = 0; z < 16; ++z)
        for (int x = 0; x < 16; ++x) {
            const float hue = float((x * 7 + z * 3) % 12) / 12.0f;
            const float r = std::fabs(hue * 6.0f - 3.0f) - 1.0f, gr = 2.0f - std::fabs(hue * 6.0f - 2.0f),
                        b = 2.0f - std::fabs(hue * 6.0f - 4.0f);
            Entity e = add_light(w, LightType::Point, {(float(x) - 7.5f) * 1.4f, 1.0f, (float(z) - 7.5f) * 1.4f},
                                 {0, 0, 0}, 1.0f,
                                 Color{std::min(std::max(r, 0.15f), 1.0f), std::min(std::max(gr, 0.15f), 1.0f),
                                       std::min(std::max(b, 0.15f), 1.0f), 1});
            w.get<Light>(e)->range = 2.2f;
        }
    Image img = g.render(w);
    const auto& st = g.renderer.stats();
    CHECK(st.lights + st.lightsCulled == 256);  // a light outside the view (the frustum cull) never reaches the shader
    CHECK(st.lights > 200);
    CHECK(st.lightsDropped == 0);
    CHECK(st.lightClusters > 0);
    CHECK(st.lightMaxPerCluster >= 2);
    CHECK(st.lightMaxPerCluster < 128);
    CHECK(st.lightClusterClipped == 0);
    // The corners of the floor are far from the middle, and are lit by their own lights: no part of the grid was left dark.
    int lit = 0;
    for (int y = 0; y < img.height; ++y)
        for (int x = 0; x < img.width; ++x) {
            const Color c = img.pixel(x, y);
            if (c.r + c.g + c.b > 0.15f) ++lit;
        }
    CHECK(lit > img.width * img.height / 3);
    expect_golden(img, "3d_clustered_256_lights", 0.006);
}

TEST_CASE("clustered lights: a view with meshes and no local light has no clusters (a zeroed fa_cl_info once read "
          "cluster -1)") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    float info[4];
    // No Light at all, ambient only: the early return of upload_lights must still leave "no clusters" (x = -1).
    {
        World w;
        add_camera(w, {0, 3, 7}, {0, 0, 0});
        w.settings().ambientLight = Color{0.3f, 0.3f, 0.3f, 1};
        add_mesh(w, "sphere", {0, 0, 0}, Color::hex(0xd0d0d0));
        const Image img = g.render(w);
        fa::render::renderer_last_cluster_info(g.renderer, info);
        CHECK(info[0] == -1.0f);
        CHECK(info[1] == 0.0f);
        CHECK(info[2] == 0.0f);
        CHECK(info[3] == 0.0f);
        CHECK(g.renderer.stats().lights == 0);
        CHECK(g.renderer.stats().lightClusters == 0);
        // Ambient only: the middle of the sphere is dark (a ghost white point light would make it bright).
        const Color mid = img.pixel(img.width / 2, img.height / 2);
        CHECK(mid.r < 0.5f);
    }
    // Only a directional light: no clusters either, and the table holds its one light.
    {
        World w;
        add_camera(w, {0, 3, 7}, {0, 0, 0});
        add_mesh(w, "sphere", {0, 0, 0}, Color::hex(0xd0d0d0));
        add_light(w, LightType::Directional, {0, 5, 0}, {-0.5f, -1, -0.3f}, 1.0f);
        g.render(w);
        fa::render::renderer_last_cluster_info(g.renderer, info);
        CHECK(info[0] == -1.0f);
        CHECK(info[2] == 1.0f);
        CHECK(g.renderer.stats().lightClusters == 0);
    }
    // A point light: the clusters exist (x is a texel index, not -1).
    {
        World w;
        add_camera(w, {0, 3, 7}, {0, 0, 0});
        add_mesh(w, "sphere", {0, 0, 0}, Color::hex(0xd0d0d0));
        add_light(w, LightType::Point, {0, 2, 0}, {0, 0, 0}, 1.0f);
        g.render(w);
        fa::render::renderer_last_cluster_info(g.renderer, info);
        CHECK(info[0] >= 0.0f);
        CHECK(info[1] == 24.0f);
        CHECK(info[3] > 0.0f);
    }
}

TEST_CASE("lights with a NaN score sort last and the order stays total") {
    using fa::render::LightData;
    const float nan = std::numeric_limits<float>::quiet_NaN();
    std::vector<LightData> lights;
    for (int i = 0; i < 60; ++i) {
        LightData l;
        l.score = i % 5 == 0 ? nan : float(i);
        l.pos.x = float(i);  // names the light
        lights.push_back(l);
    }
    CHECK(fa::render::select_lights(lights, 40) == 20);
    REQUIRE(lights.size() == 40);
    // The 48 lights with a real score come first, best first; the NaN ones only fill what is left (none here).
    for (std::size_t i = 0; i < lights.size(); ++i) {
        CHECK_FALSE(std::isnan(lights[i].score));
        if (i > 0) CHECK(lights[i - 1].score >= lights[i].score);
    }
}

TEST_CASE("primitives have unit tangents across their normals, with a handedness") {
    for (const char* name : {"cube", "sphere", "plane", "cylinder", "capsule", "cone", "quad"}) {
        std::vector<fa::render::MeshVertex> v;
        std::vector<std::uint32_t> idx;
        REQUIRE(fa::render::build_primitive(name, v, idx));
        for (const auto& x : v) {
            Vec3 n{x.nx, x.ny, x.nz}, t{x.tx, x.ty, x.tz};
            INFO(std::string(name) << " n=" << n.x << "," << n.y << "," << n.z << " t=" << t.x << "," << t.y << ","
                                   << t.z);
            CHECK(length(t) == doctest::Approx(1.0f).epsilon(1e-3));
            CHECK(std::fabs(dot(n, t)) < 1e-3f);
            CHECK(std::fabs(std::fabs(x.tw) - 1.0f) < 1e-6f);
        }
    }
    // The +Z face of the cube: u grows along +X, v (up) along +Y, so the tangent is +X and the frame is right-handed.
    std::vector<fa::render::MeshVertex> v;
    std::vector<std::uint32_t> idx;
    REQUIRE(fa::render::build_primitive("cube", v, idx));
    CHECK(v[0].nz == 1.0f);
    CHECK(v[0].tx == doctest::Approx(1.0f));
    CHECK(v[0].tw == 1.0f);
}

TEST_CASE("glTF materials: emissiveFactor lights a black surface") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const char* gltf = R"({
      "asset":{"version":"2.0"},
      "scene":0,"scenes":[{"nodes":[0]}],
      "nodes":[{"mesh":0,"scale":[2,2,2]}],
      "meshes":[{"primitives":[{"attributes":{"POSITION":0},"material":0}]}],
      "materials":[{"pbrMetallicRoughness":{"baseColorFactor":[0,0,0,1],"metallicFactor":0},"emissiveFactor":[1,0,0],"doubleSided":true}],
      "buffers":[{"byteLength":36,"uri":"data:application/octet-stream;base64,AAAAAAAAAAAAAAAAAACAPwAAAAAAAAAAAAAAAAAAgD8AAAAA"}],
      "bufferViews":[{"buffer":0,"byteLength":36}],
      "accessors":[{"bufferView":0,"componentType":5126,"count":3,"type":"VEC3","min":[0,0,0],"max":[1,1,0]}]
    })";
    REQUIRE(fs::write_text("assets/emissive_tri.gltf", gltf).ok());
    World w;
    add_camera(w, {0.5f, 0.5f, 4}, {0.5f, 0.5f, 0});
    Entity e = make(w, "model", {-0.5f, -0.5f, 0});
    w.add<MeshRenderer>(e).mesh = "assets/emissive_tri.gltf";
    add_light(w, LightType::Directional, {0, 5, 0}, {-30, 0, 0}, 1.0f);
    clear_recent_logs();
    Image img = g.render(w);
    CHECK(error_count() == 0);
    Color c = img.pixel(160, 100);
    CHECK(c.r > 0.9f);
    CHECK(c.g < 0.2f);
}

TEST_CASE("materialColors: one material of a two-material model changes colour, the other does not") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    // Two triangles side by side: "Left" (grey) on x in [-1, 0], "Right" (grey) on x in [0, 1], one material each.
    const char* gltf = R"({
      "asset":{"version":"2.0"},
      "scene":0,"scenes":[{"nodes":[0]}],
      "nodes":[{"mesh":0}],
      "meshes":[{"primitives":[{"attributes":{"POSITION":0},"material":0},{"attributes":{"POSITION":1},"material":1}]}],
      "materials":[{"name":"Left","pbrMetallicRoughness":{"baseColorFactor":[0.5,0.5,0.5,1],"metallicFactor":0},"doubleSided":true},
                   {"name":"Right","pbrMetallicRoughness":{"baseColorFactor":[0.5,0.5,0.5,1],"metallicFactor":0},"doubleSided":true}],
      "buffers":[{"byteLength":72,"uri":"data:application/octet-stream;base64,AACAvwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAvwAAgD8AAAAAAAAAAAAAAAAAAAAAAACAPwAAAAAAAAAAAAAAPwAAgD8AAAAA"}],
      "bufferViews":[{"buffer":0,"byteOffset":0,"byteLength":36},{"buffer":0,"byteOffset":36,"byteLength":36}],
      "accessors":[{"bufferView":0,"componentType":5126,"count":3,"type":"VEC3","min":[-1,0,0],"max":[0,1,0]},
                   {"bufferView":1,"componentType":5126,"count":3,"type":"VEC3","min":[0,0,0],"max":[1,1,0]}]
    })";
    REQUIRE(fs::write_text("assets/two_materials.gltf", gltf).ok());
    auto frame = [&](const char* colors) {
        World w;
        add_camera(w, {0, 0.4f, 4}, {0, 0.4f, 0});
        Entity e = make(w, "model", {0, 0, 0});
        auto& mr = w.add<MeshRenderer>(e);
        mr.mesh = "assets/two_materials.gltf";
        if (colors) mr.materialColors = Json::parse(colors);
        add_light(w, LightType::Directional, {0, 5, 0}, {-30, 0, 0}, 1.0f);
        clear_recent_logs();
        Image img = g.render(w);
        CHECK(error_count() == 0);
        return img;
    };
    // The camera sees 4.6 m across the 200 px height: the centroids of the two triangles are at these pixels.
    const int lx = 139, ly = 103, rx = 181, ry = 103;
    Image base = frame(nullptr);
    Image red = frame(R"({"Right": [1, 0, 0, 1]})");
    const Color l0 = base.pixel(lx, ly), l1 = red.pixel(lx, ly);
    const Color r0 = base.pixel(rx, ry), r1 = red.pixel(rx, ry);
    CHECK(l1.r == doctest::Approx(l0.r).epsilon(0.01));  // "Left" is not named: unchanged
    CHECK(l1.g == doctest::Approx(l0.g).epsilon(0.01));
    CHECK(r1.r > r1.g * 3.0f);  // red after
    CHECK(r1.r > r0.r);
    CHECK(r0.r < r0.g * 2.0f);  // not red before

    // A name that is not in the model changes nothing.
    Image typo = frame(R"({"Rite": [1, 0, 0, 1]})");
    CHECK(typo.pixel(rx, ry).g == doctest::Approx(r0.g).epsilon(0.01));
}

TEST_CASE("materialColors: entities that differ only in materialColors do not share a batch") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    std::vector<render::MeshItem> items(2);
    MeshRenderer a, b;
    b.materialColors = Json::parse(R"({"Body": [1, 0, 0, 1]})");
    for (auto& it : items) it.visible = true;
    items[0].mr = &a;
    items[1].mr = &b;
    items[1].colorsHash = std::hash<std::string>{}(b.materialColors.dump());
    std::vector<render::MeshBatch> batches;
    std::vector<Mat4> mainMats, shadowMats;
    render::build_batches(items, true, batches, mainMats, shadowMats);
    CHECK(batches.size() == 2);
    items[1].colorsHash = 0;
    batches.clear();
    mainMats.clear();
    shadowMats.clear();
    render::build_batches(items, true, batches, mainMats, shadowMats);
    CHECK(batches.size() == 1);
}

TEST_CASE("3D PBR: metal and rough spheres, sky reflections and a normal-mapped floor") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    write_dome_normal_map("assets/normal_domes.png");
    World w;
    add_camera(w, {0, 3.2f, 7.5f}, {0, 0.3f, 0});
    w.settings().ambientLight = Color{0.12f, 0.13f, 0.16f, 1};
    Entity floor = add_mesh(w, "plane", {0, -0.5f, 0}, Color::hex(0xa08060), {14, 1, 14});
    {
        auto& m = *w.get<MeshRenderer>(floor);
        m.normalMap = "assets/normal_domes.png";
        m.uvScale = {7, 7};
        m.roughness = 0.45f;
    }
    const Color gold = Color::hex(0xe8b84a), red = Color::hex(0xd03030);
    for (int i = 0; i < 4; ++i) {  // back row: metal, roughness 0.1 .. 0.8
        Entity s = add_mesh(w, "sphere", {-2.7f + 1.8f * float(i), 0, -1.2f}, gold);
        w.get<MeshRenderer>(s)->metallic = 1.0f;
        w.get<MeshRenderer>(s)->roughness = 0.1f + 0.7f * float(i) / 3.0f;
    }
    for (int i = 0; i < 4; ++i) {  // front row: plastic, roughness 0.1 .. 0.8
        Entity s = add_mesh(w, "sphere", {-2.7f + 1.8f * float(i), -0.1f, 1.2f}, red, {0.8f, 0.8f, 0.8f});
        w.get<MeshRenderer>(s)->roughness = 0.1f + 0.7f * float(i) / 3.0f;
    }
    add_light(w, LightType::Directional, {0, 5, 0}, {-50, 25, 0}, 0.9f);
    add_light(w, LightType::Point, {-3, 2.5f, 2.5f}, {0, 0, 0}, 1.0f, Color::hex(0xffc080));
    Image img = g.render(w);
    CHECK(g.renderer.stats().meshes == 9);
    CHECK(g.renderer.stats().meshBatches == 1 + 4 + 4);
    expect_golden(img, "3d_pbr_normalmap_ibl");
    // The normal map matters: with normalScale 0 the floor is flat shaded and the picture changes.
    w.get<MeshRenderer>(floor)->normalScale = 0.0f;
    Image flat = g.render(w);
    CHECK(diff_images(img, flat, 4.0f / 255.0f).meanError > 0.002);
}

namespace {
Entity add_rig(World& w, Vec3 pos, const char* clip) {
    Entity e = make(w, "rig", pos);
    w.add<MeshRenderer>(e).mesh = "assets/rig.gltf";
    w.add<Animator>(e).clip = clip;
    return e;
}
Entity setup_rig_scene(World& w) {
    std::ifstream in(std::string(FA_REPO_ROOT) + "/engine/render/tests/data/skinned_two_bone.gltf", std::ios::binary);
    std::string text((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    REQUIRE(fs::write_text("assets/rig.gltf", text).ok());
    add_camera(w, {0.5f, 1.2f, 4}, {0.5f, 1.0f, 0});
    Entity sun = add_light(w, LightType::Directional, {0, 5, 0}, {-40, 25, 0}, 1.0f);
    add_mesh(w, "plane", {0, -0.01f, 0}, Color::hex(0x909090), {8, 1, 8});
    return sun;
}
}  // namespace

TEST_CASE("3D GPU skinning: bind pose, a clip at a known time, a cross-fade, shadows and batching") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    Entity sun = setup_rig_scene(w);
    w.get<Light>(sun)->castShadows = true;
    Entity rig = add_rig(w, {0, 0, 0}, "Bend");
    clear_recent_logs();
    // Before the first fixed step there is no palette: the model shows in its bind pose (the straight bar).
    Image bind = g.render(w);
    CHECK(error_count() == 0);
    CHECK(w.get<Animator>(rig)->palette.empty());
    CHECK(g.renderer.stats().meshes == 2);
    // Bend at 0.5 s: the tip is rotated 45 degrees about Z.
    update_animators(w, 0.0f);
    update_animators(w, 0.5f);
    REQUIRE(w.get<Animator>(rig)->palette.size() == 2);
    CHECK(w.get<Animator>(rig)->time == doctest::Approx(0.5f));
    Image bend = g.render(w);
    CHECK(error_count() == 0);
    CHECK(diff_images(bind, bend, 4.0f / 255.0f).meanError > 0.002);
    expect_golden(bend, "3d_skinned_bend");
    // Mid cross-fade from Bend to Slide: a third picture.
    REQUIRE(animator_play(w, rig, "Slide", 0.4f).ok());
    update_animators(w, 0.2f);
    Image fade = g.render(w);
    CHECK(diff_images(bend, fade, 4.0f / 255.0f).meanError > 0.002);
    expect_golden(fade, "3d_skinned_crossfade");
    // Skinned meshes of one asset are instanced together (each instance carries the base of its own palette): two rigs are one batch, and
    // one more draw call than none for the second one.
    const int oneRigCalls = g.renderer.stats().drawCalls;
    add_rig(w, {2, 0, 0}, "Bend");
    update_animators(w, 0.1f);
    g.render(w);
    CHECK(g.renderer.stats().meshes == 3);
    CHECK(g.renderer.stats().meshBatches == 2);  // the floor and the two rigs
    CHECK(g.renderer.stats().drawCalls == oneRigCalls);
}

namespace {
void install_data_file(const char* file, const char* asset) {
    std::ifstream in(std::string(FA_REPO_ROOT) + "/engine/render/tests/data/" + file, std::ios::binary);
    std::string text((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    REQUIRE(fs::write_text(asset, text).ok());
}
// How many of the pixels where `solo` differs from `empty` (the entity, and its shadow) are not what `all` shows: the entity drawn in a
// batch with the others is the one drawn alone. `covered` is the number of those pixels.
int pixels_unlike_solo(const Image& all, const Image& solo, const Image& empty, int& covered) {
    REQUIRE(all.rgba.size() == solo.rgba.size());
    REQUIRE(all.rgba.size() == empty.rgba.size());
    int wrong = 0;
    covered = 0;
    for (std::size_t i = 0; i < all.rgba.size(); i += 4) {
        int fromEmpty = 0, fromAll = 0;
        for (std::size_t c = 0; c < 3; ++c) {
            fromEmpty = std::max(fromEmpty, std::abs(int(solo.rgba[i + c]) - int(empty.rgba[i + c])));
            fromAll = std::max(fromAll, std::abs(int(solo.rgba[i + c]) - int(all.rgba[i + c])));
        }
        if (fromEmpty <= 3) continue;
        ++covered;
        wrong += fromAll > 3 ? 1 : 0;
    }
    return wrong;
}
struct RigPose {
    const char* clip;
    float time;
};
// Five characters of one model 4 m apart, each seeked to its own clip time (an animator that does not play: the pose stays), the ones in
// `which` only. `sun` casts shadows on the floor.
void build_rig_row(World& w, const std::vector<int>& which, bool shadows) {
    static const RigPose poses[5] = {{"Bend", 0.3f}, {"Slide", 0.6f}, {"Bend", 0.9f}, {"Bend", 0.0f}, {"Slide", 0.2f}};
    add_camera(w, {0, 1.5f, 12}, {0, 1, 0});
    Entity sun = add_light(w, LightType::Directional, {0, 5, 0}, {-55, 25, 0}, 1.0f);
    w.get<Light>(sun)->castShadows = shadows;
    add_mesh(w, "plane", {0, -0.01f, 0}, Color::hex(0x909090), {30, 1, 30});
    std::vector<Entity> rigs;
    for (int k : which) rigs.push_back(add_rig(w, {-8.0f + 4.0f * float(k), 0, 0}, poses[k].clip));
    update_animators(w, 0.0f);
    for (std::size_t i = 0; i < rigs.size(); ++i) {
        Animator& a = *w.get<Animator>(rigs[i]);
        a.speed = 0.0f;
        a.time = poses[which[i]].time;
    }
    update_animators(w, 0.0f);  // a seek: the pose is evaluated again
}
}  // namespace

TEST_CASE(
    "3D GPU skinning: characters that share a mesh are one batch and one draw call, each in its own pose, shadows "
    "included") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    install_data_file("skinned_two_bone.gltf", "assets/rig.gltf");
    for (const bool shadows : {false, true}) {
        CAPTURE(shadows);
        auto draw = [&](const std::vector<int>& which, RenderStats* stats) {
            World w;
            build_rig_row(w, which, shadows);
            Image img = g.render(w);
            if (stats) *stats = g.renderer.stats();
            return img;
        };
        RenderStats none, solo, all;
        const Image empty = draw({}, &none);
        const Image batched = draw({0, 1, 2, 3, 4}, &all);
        // Five characters, five poses: the floor's batch and ONE batch for them, the same number of draws as for a single character.
        CHECK(all.meshes == 6);
        CHECK(all.meshBatches == 2);
        for (int k = 0; k < 5; ++k) {
            CAPTURE(k);
            const Image alone = draw({k}, &solo);
            CHECK(solo.meshBatches == 2);
            CHECK(all.drawCalls == solo.drawCalls);
            int covered = 0;
            const int wrong = pixels_unlike_solo(batched, alone, empty, covered);
            CHECK(covered > 40);  // the character is on the picture
            CHECK(wrong == 0);
            if (k > 0)
                CHECK(diff_images(alone, draw({0}, nullptr), 1.0f / 255.0f).meanError > 1e-5);  // the poses differ
        }
        if (shadows) {
            // The shadows are the posed ones: switching them off changes the picture where the characters stand.
            World w;
            build_rig_row(w, {0, 1, 2, 3, 4}, false);
            CHECK(diff_images(batched, g.render(w), 2.0f / 255.0f).meanError > 1e-4);
        }
        CHECK(none.meshBatches == 1);
    }
}

TEST_CASE("3D GPU skinning: a model of two skins with two Animators keeps each skin's palette offset, and a full image "
          "places an Animator whole or not at all") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    install_data_file("skinned_two_skins.gltf", "assets/two_skins.gltf");
    // "Slide" (STEP) moves the Left column (skin 0) +0.5 m along x and the Right column (skin 1) -0.5 m from t = 0.5 on.
    // Two entities at x = -3 and x = 3; the first stays in the bind pose, the second is slid; so the columns are at
    //   first : -4 and -2 (bind),  second : 2.5 (Left, +0.5) and 3.5 (Right, -0.5).
    auto make_world = [&](World& w, float firstTime, float secondTime) {
        add_camera(w, {0, 1, 12}, {0, 1, 0});
        add_light(w, LightType::Directional, {0, 5, 0}, {-55, 25, 0}, 1.0f);
        Entity e[2];
        for (int i = 0; i < 2; ++i) {
            e[i] = make(w, "two skins", {i == 0 ? -3.0f : 3.0f, 0, 0});
            auto& m = w.add<MeshRenderer>(e[i]);
            m.mesh = "assets/two_skins.gltf";
            m.color = Color{1, 0, 0, 1};
            m.unlit = true;
            w.add<Animator>(e[i]).clip = "Slide";
        }
        update_animators(w, 0.0f);
        const float times[2] = {firstTime, secondTime};
        for (int i = 0; i < 2; ++i) {
            Animator& a = *w.get<Animator>(e[i]);
            a.speed = 0.0f;
            a.time = times[i];
        }
        update_animators(w, 0.0f);
    };
    const float tanHalf = std::tan(radians(30.0f)), pixelsPerMetre = 160.0f / (12.0f * tanHalf * (320.0f / 180.0f));
    auto red_at = [&](const Image& img, float x) {
        const Color c = img.pixel(int(std::lround(160.0f + x * pixelsPerMetre)), 90);
        return c.r > 0.55f && c.g < 0.3f && c.b < 0.3f;
    };
    clear_recent_logs();
    World w;
    make_world(w, 0.0f, 0.6f);
    const Image img = g.render(w);
    CHECK(error_count() == 0);
    // Both Animators in one batch (and the sky and nothing else): the skin of each part reads its own palette.
    CHECK(g.renderer.stats().meshes == 2);
    CHECK(g.renderer.stats().meshBatches == 1);
    for (const float x : {-4.0f, -2.0f, 2.5f, 3.5f}) {
        CAPTURE(x);
        CHECK(red_at(img, x));
    }
    for (const float x :
         {2.0f, 4.0f, -3.0f, 0.0f}) {  // where the second entity's columns would be in the bind pose, and the gaps
        CAPTURE(x);
        CHECK_FALSE(red_at(img, x));
    }
    // The image holds one row of 1024 texels: an Animator of two skins of 128 joints takes 768, so one fits, and the second is whole in its
    // bind pose, never one skin posed and one not. Both are slid here (t = 0.6): their columns are at -3.5 and -2.5, and at 2.5 and 3.5.
    struct Restore {
        Renderer& r;
        ~Restore() { RendererTestAccess::set_palette_row_cap(r, fa::render::kPrevPaletteMaxRows); }
    } restore{g.renderer};
    RendererTestAccess::set_palette_row_cap(g.renderer, 1);
    World full;
    make_world(full, 0.6f, 0.6f);
    clear_recent_logs();
    const Image cut = g.render(full);
    CHECK(g.renderer.stats().meshBatches == 1);
    // x of the columns of an entity at `at` when slid and in the bind pose
    auto posed = [&](const Image& i, float at) { return red_at(i, at - 0.5f) && red_at(i, at + 0.5f); };
    auto bind = [&](const Image& i, float at) { return red_at(i, at - 1.0f) && red_at(i, at + 1.0f); };
    const bool firstPosed = posed(cut, -3.0f), secondPosed = posed(cut, 3.0f);
    const bool firstBind = bind(cut, -3.0f), secondBind = bind(cut, 3.0f);
    CHECK((firstPosed != secondPosed));  // one Animator got its palettes
    CHECK((firstBind != secondBind));    // the other is in the bind pose, both of its columns
    CHECK(firstPosed == !firstBind);
    CHECK(secondPosed == !secondBind);
    CHECK(error_count() == 0);  // a warning is not an error
}

TEST_CASE("3D GPU skinning: skins of 100 to 512 joints draw the picture of the two-joint rig (M82: the palette is an "
          "image; M119: a joint index of 9 bits)") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    // The same column with joints that carry no vertex, "Tip" the last joint of the skin: the upper rings read a joint past 64, past 100,
    // past 128, at 255 (the last of a byte), at 256 (the first that needs the sign of its weight) and at 511. The pose is the same, so the
    // picture, its shadow included, is the same as the two-joint rig's, pixel for pixel.
    struct Skin {
        const char* file;
        const char* asset;
        std::size_t joints;
    };
    const Skin skins[] = {{"skinned_two_bone.gltf", "assets/rig.gltf", 2},
                          {"skinned_hundred_joints.gltf", "assets/rig100.gltf", 100},
                          {"skinned_max_joints.gltf", "assets/rig128.gltf", 128},
                          {"skinned_129_joints.gltf", "assets/rig129.gltf", 129},
                          {"skinned_256_joints.gltf", "assets/rig256.gltf", 256},
                          {"skinned_257_joints.gltf", "assets/rig257.gltf", 257},
                          {"skinned_512_joints.gltf", "assets/rig512.gltf", 512}};
    Image first;
    for (const Skin& skin : skins) {
        CAPTURE(skin.joints);
        World w;
        const Entity sun = setup_rig_scene(w);
        w.get<Light>(sun)->castShadows = true;
        install_data_file(skin.file, skin.asset);
        Entity rig = make(w, "rig", {0, 0, 0});
        w.add<MeshRenderer>(rig).mesh = skin.asset;
        w.add<Animator>(rig).clip = "Bend";
        clear_recent_logs();
        update_animators(w, 0.0f);
        update_animators(w, 0.5f);
        REQUIRE(w.get<Animator>(rig)->palette.size() == skin.joints);
        Image bend = g.render(w);
        CHECK(error_count() == 0);
        if (skin.joints == 2) {
            first = bend;
        } else {
            REQUIRE(bend.rgba.size() == first.rgba.size());
            CHECK(diff_images(first, bend, 1.0f / 255.0f).meanError < 1e-4);
        }
    }
}

TEST_CASE("3D GPU skinning: a skin of 513 joints is drawn in its bind pose and says so (M119)") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    install_data_file("skinned_513_joints.gltf", "assets/rig513.gltf");
    World w;
    setup_rig_scene(w);
    const Entity rig = make(w, "rig", {0, 0, 0});
    w.add<MeshRenderer>(rig).mesh = "assets/rig513.gltf";
    w.add<Animator>(rig).clip = "Bend";
    clear_recent_logs();
    const Image bind = g.render(w);  // before the first step: the bind pose
    update_animators(w, 0.0f);
    update_animators(w, 0.5f);
    REQUIRE(w.get<Animator>(rig)->palette.size() == 513);
    const Image bend = g.render(w);
    CHECK(error_count() == 0);
    REQUIRE(bend.rgba.size() == bind.rgba.size());
    CHECK(diff_images(bind, bend, 1.0f / 255.0f).meanError < 1e-4);
    int warnings = 0;
    for (const LogEntry& e : recent_logs(200, LogLevel::Warn))
        warnings += e.message.find("the skin has 513 joints - drawn in bind pose") != std::string::npos &&
                            e.message.find("at most 512 joints") != std::string::npos
                        ? 1
                        : 0;
    CHECK(warnings == 1);
}

// Skins of 2, 257 and 512 joints share one palette image: the large ones take more than a row of 1024 texels, so a small skin's palette
// starts in the middle of a row and a large one's wraps into the next. Each character is drawn as it is drawn alone.
TEST_CASE("3D GPU skinning: small and large skins share the palette image, and its rows wrap (M119)") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    install_data_file("skinned_two_bone.gltf", "assets/rig2.gltf");
    install_data_file("skinned_257_joints.gltf", "assets/rig257.gltf");
    install_data_file("skinned_512_joints.gltf", "assets/rig512.gltf");
    const char* models[5] = {"assets/rig2.gltf", "assets/rig512.gltf", "assets/rig2.gltf", "assets/rig257.gltf",
                             "assets/rig512.gltf"};
    auto draw = [&](const std::vector<int>& which) {
        World w;
        add_camera(w, {0, 1.5f, 12}, {0, 1, 0});
        add_light(w, LightType::Directional, {0, 5, 0}, {-55, 25, 0}, 1.0f);
        add_mesh(w, "plane", {0, -0.01f, 0}, Color::hex(0x909090), {30, 1, 30});
        std::vector<Entity> rigs;
        for (int k : which) {
            const Entity rig = make(w, "rig", {-8.0f + 4.0f * float(k), 0, 0});
            w.add<MeshRenderer>(rig).mesh = models[k];
            w.add<Animator>(rig).clip = "Bend";
            rigs.push_back(rig);
        }
        update_animators(w, 0.0f);
        for (std::size_t i = 0; i < rigs.size(); ++i) {
            Animator& a = *w.get<Animator>(rigs[i]);
            a.speed = 0.0f;
            a.time = 0.2f + 0.2f * float(which[i]);
        }
        update_animators(w, 0.0f);
        return g.render(w);
    };
    clear_recent_logs();
    const Image empty = draw({});
    const Image all = draw({0, 1, 2, 3, 4});
    for (int k = 0; k < 5; ++k) {
        CAPTURE(k);
        const Image alone = draw({k});
        int covered = 0;
        const int wrong = pixels_unlike_solo(all, alone, empty, covered);
        CHECK(covered > 40);
        CHECK(wrong == 0);
    }
    CHECK(error_count() == 0);
}

TEST_CASE("instance data: the 4th row of the instance matrix round-trips the palette bases and the tint exactly") {
    using namespace fa::render;
    Mat4 m = Mat4::translate({1, 2, 3});
    const float keep[] = {m.m[0], m.m[1],  m.m[2],  m.m[4],  m.m[5],  m.m[6], m.m[8],
                          m.m[9], m.m[10], m.m[12], m.m[13], m.m[14], m.m[15]};
    // A freshly made matrix (and one written by older code) reads as: no palette, no previous palette, white.
    CHECK(instance_tint_rgb(m) == 0xFFFFFFu);
    CHECK(m.m[kInstTintSlot] == 0.0f);
    struct Case {
        int base, prev;
        std::uint32_t rgb;
    };
    // The extremes: no base, the first texel, the last texel of the biggest image (1024 rows of 1024), white, black, one channel, a mixed colour.
    const int last = kPrevPaletteWidth * kPrevPaletteMaxRows - 1;
    for (const Case& c :
         {Case{-1, -1, 0xFFFFFFu}, Case{0, 0, 0x000000u}, Case{384, -1, 0xFF0000u}, Case{-1, 768, 0x00FF00u},
          Case{last, last, 0x0000FFu}, Case{123457, 99999, 0x123456u}, Case{5, 6, 0xFEFFFFu}}) {
        CAPTURE(c.base);
        CAPTURE(c.prev);
        CAPTURE(c.rgb);
        set_instance_extra(m, c.base, c.prev, c.rgb);
        CHECK(instance_palette_base(m) == c.base);
        CHECK(instance_prev_palette_base(m) == c.prev);
        CHECK(instance_tint_rgb(m) == c.rgb);
        // Exact integers in the floats (what the shaders turn back with int()), and the rest of the matrix is the model's.
        CHECK(m.m[kInstPaletteSlot] == float(c.base));
        CHECK(m.m[kInstPrevPaletteSlot] == float(c.prev));
        CHECK(m.m[kInstTintSlot] == float(0xFFFFFFu - c.rgb));
        const float after[] = {m.m[0], m.m[1],  m.m[2],  m.m[4],  m.m[5],  m.m[6], m.m[8],
                               m.m[9], m.m[10], m.m[12], m.m[13], m.m[14], m.m[15]};
        for (std::size_t i = 0; i < std::size(keep); ++i) CHECK(after[i] == keep[i]);
    }
    // A colour packs to eight bits per channel, clamped; the alpha does not count.
    CHECK(pack_instance_tint(Color{1, 1, 1, 0}) == 0xFFFFFFu);
    CHECK(pack_instance_tint(Color{0, 0, 0, 1}) == 0u);
    CHECK(pack_instance_tint(Color{2.0f, -1.0f, 0.5f, 1}) == 0xFF0080u);
    CHECK(pack_instance_tint(Color::hex(0x336699)) == 0x336699u);
}

TEST_CASE("instance data: a tint multiplies the base colour of a static mesh, and white or none changes nothing") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    add_camera(w, {0, 0, 4}, {0, 0, 0});
    Entity cube = add_mesh(w, "cube", {0, 0, 0}, Color::white(), {1.5f, 1.5f, 1.5f});
    w.get<MeshRenderer>(cube)->unlit = true;
    const Image plain = g.render(w);
    const std::size_t centre =
        (std::size_t(plain.height / 2) * std::size_t(plain.width) + std::size_t(plain.width / 2)) * 4;
    REQUIRE(plain.rgba[centre] > 100);
    REQUIRE(plain.rgba[centre + 1] > 100);
    REQUIRE(plain.rgba[centre + 2] > 100);
    // White is the default: the same picture.
    w.get<MeshRenderer>(cube)->tint = Color::white();
    CHECK(diff_images(plain, g.render(w), 1.0f / 255.0f).meanError < 1e-6);
    // A red tint keeps the red channel and takes the others away; the cube stays where it was.
    w.get<MeshRenderer>(cube)->tint = Color{1, 0, 0, 1};
    const Image red = g.render(w);
    CHECK(std::abs(int(red.rgba[centre]) - int(plain.rgba[centre])) <= 2);
    CHECK(red.rgba[centre + 1] <= 2);
    CHECK(red.rgba[centre + 2] <= 2);
    // Half the green: about the middle between the two pictures (the display curve is the same for both).
    w.get<MeshRenderer>(cube)->tint = Color{1, 0.5f, 1, 1};
    const Image half = g.render(w);
    CHECK(half.rgba[centre + 1] < plain.rgba[centre + 1]);
    CHECK(half.rgba[centre + 1] > red.rgba[centre + 1]);
    CHECK(std::abs(int(half.rgba[centre]) - int(plain.rgba[centre])) <= 2);
    // Back to white (the entry stays, with white): the first picture again.
    w.get<MeshRenderer>(cube)->tint = Color::white();
    CHECK(diff_images(plain, g.render(w), 1.0f / 255.0f).meanError < 1e-6);
}

TEST_CASE(
    "instance data: two skinned rigs with different clips read their own palette, and a tint reaches a skinned mesh") {
    // 3d_skinned_bend and 3d_skinned_crossfade (above) are the goldens of a skinned mesh whose instance carries its palette base; this one
    // draws two rigs in one frame: the second one's clip decides the right of the picture and leaves the left one alone.
    Gfx& g = gfx();
    REQUIRE(g.ok);
    auto frame = [&](const char* clipB, bool tintB) {
        World w;
        setup_rig_scene(w);
        add_rig(w, {0, 0, 0}, "Bend");
        Entity b = add_rig(w, {2, 0, 0}, clipB);
        update_animators(w, 0.0f);
        update_animators(w, 0.5f);
        w.get<MeshRenderer>(b)->tint = tintB ? Color{1, 0, 0, 1} : Color::white();
        return g.render(w);
    };
    const Image same = frame("Bend", false);
    const Image other = frame("Slide", false);
    const Image red = frame("Bend", true);
    REQUIRE(same.width == other.width);
    auto half_error = [&](const Image& a, const Image& b, bool right) {
        double sum = 0.0;
        long n = 0;
        for (int y = 0; y < a.height; ++y)
            for (int x = right ? a.width * 3 / 5 : 0; x < (right ? a.width : a.width * 2 / 5); ++x)
                for (int c = 0; c < 3; ++c, ++n)
                    sum += std::abs(
                        int(a.rgba[(std::size_t(y) * std::size_t(a.width) + std::size_t(x)) * 4 + std::size_t(c)]) -
                        int(b.rgba[(std::size_t(y) * std::size_t(b.width) + std::size_t(x)) * 4 + std::size_t(c)]));
        return sum / double(n) / 255.0;
    };
    CHECK(half_error(same, other, false) < 1e-6);   // the first rig is the same in both
    CHECK(half_error(same, other, true) > 0.0005);  // the second moved with its own clip
    CHECK(half_error(same, red, false) < 1e-6);     // a tint of the second rig leaves the first alone
    CHECK(half_error(same, red, true) > 0.0005);    // and shows on the second
}

TEST_CASE("instance data: MeshRenderer.tint varies instances of one batch, static and skinned, each in its own tint") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    install_data_file("skinned_two_bone.gltf", "assets/rig.gltf");
    // The covered pixels of `img` (those that differ from `empty`), split at the middle of their x range: the mean colour of each side.
    struct Side {
        double r = 0, g = 0, b = 0;
        int n = 0;
    };
    auto sides = [](const Image& img, const Image& empty, Side& left, Side& right) {
        int lo = img.width, hi = -1;
        auto covered = [&](int x, int y) {
            const std::size_t i = (std::size_t(y) * std::size_t(img.width) + std::size_t(x)) * 4;
            return std::abs(int(img.rgba[i]) - int(empty.rgba[i])) +
                       std::abs(int(img.rgba[i + 1]) - int(empty.rgba[i + 1])) +
                       std::abs(int(img.rgba[i + 2]) - int(empty.rgba[i + 2])) >
                   30;
        };
        for (int y = 0; y < img.height; ++y)
            for (int x = 0; x < img.width; ++x)
                if (covered(x, y)) lo = std::min(lo, x), hi = std::max(hi, x);
        REQUIRE(hi > lo);
        for (int y = 0; y < img.height; ++y)
            for (int x = lo; x <= hi; ++x)
                if (covered(x, y)) {
                    Side& s = x < (lo + hi) / 2 ? left : right;
                    const std::size_t i = (std::size_t(y) * std::size_t(img.width) + std::size_t(x)) * 4;
                    s.r += img.rgba[i], s.g += img.rgba[i + 1], s.b += img.rgba[i + 2], ++s.n;
                }
        REQUIRE(left.n > 40);
        REQUIRE(right.n > 40);
        left.r /= left.n, left.g /= left.n, left.b /= left.n;
        right.r /= right.n, right.g /= right.n, right.b /= right.n;
    };
    SUBCASE("two cubes of one mesh, one batch") {
        auto draw = [&](bool cubes, Color a, Color b, RenderStats* stats) {
            World w;
            add_camera(w, {0, 0, 7}, {0, 0, 0});
            if (cubes) {
                Entity l = add_mesh(w, "cube", {-1.5f, 0, 0}, Color::white(), {1.5f, 1.5f, 1.5f});
                Entity r = add_mesh(w, "cube", {1.5f, 0, 0}, Color::white(), {1.5f, 1.5f, 1.5f});
                w.get<MeshRenderer>(l)->unlit = true;
                w.get<MeshRenderer>(r)->unlit = true;
                w.get<MeshRenderer>(l)->tint = a;
                w.get<MeshRenderer>(r)->tint = b;
            }
            Image img = g.render(w);
            if (stats) *stats = g.renderer.stats();
            return img;
        };
        RenderStats stats;
        const Image empty = draw(false, {}, {}, nullptr);
        const Image img =
            draw(true, Color{1, 0, 0, 1}, Color{0, 1, 0, 0.1f}, &stats);  // the alpha of a tint is ignored
        CHECK(stats.meshBatches == 1);
        Side left, right;
        sides(img, empty, left, right);
        CHECK(left.r > 100);
        CHECK(left.g < 3);
        CHECK(left.b < 3);
        CHECK(right.g > 100);
        CHECK(right.r < 3);
        CHECK(right.b < 3);
    }
    SUBCASE("two skinned characters, two poses, one batch") {
        auto draw = [&](bool rigs, RenderStats* stats) {
            World w;
            build_rig_row(w, rigs ? std::vector<int>{0, 1} : std::vector<int>{}, false);
            if (rigs) {
                std::vector<Entity> found;
                w.each<MeshRenderer, Animator>([&](Entity e, MeshRenderer&, Animator&) { found.push_back(e); });
                REQUIRE(found.size() == 2);
                std::sort(found.begin(), found.end(), [&](Entity a, Entity b) {
                    return w.get<Transform>(a)->position.x < w.get<Transform>(b)->position.x;
                });
                w.get<MeshRenderer>(found[0])->tint = Color{1, 0, 0, 1};
                w.get<MeshRenderer>(found[1])->tint = Color{0, 1, 0, 1};
            }
            Image img = g.render(w);
            if (stats) *stats = g.renderer.stats();
            return img;
        };
        RenderStats stats;
        const Image empty = draw(false, nullptr);
        const Image img = draw(true, &stats);
        CHECK(stats.meshBatches == 2);  // the floor and the two characters
        Side left, right;
        sides(img, empty, left, right);
        CHECK(left.r > 4 * left.g);
        CHECK(left.r > 4 * left.b);
        CHECK(right.g > 4 * right.r);
        CHECK(right.g > 4 * right.b);
    }
}

TEST_CASE("skinned bounds cover every pose of the palette") {
    std::vector<Mat4> palette = {Mat4::identity(), Mat4::translate({3, 0, 0})};
    Vec3 lo, hi;
    render::skinned_bounds(palette, {-1, 0, -1}, {1, 2, 1}, lo, hi);
    CHECK(lo.x == doctest::Approx(-1));
    CHECK(hi.x == doctest::Approx(4));
    CHECK(hi.y == doctest::Approx(2));
    render::skinned_bounds({}, {-1, 0, -1}, {1, 2, 1}, lo, hi);  // no palette: the mesh's own bounds
    CHECK(hi.x == doctest::Approx(1));
}

// Materials (MeshRenderer.material) -------------------------------------------------------------------------------------
// The fixture materials of tests/data/materials are copied into the test project; every twin gets this build's engine
// version (its "template" stays, so a template change without regenerating the twins fails loudly).
namespace {
// Errors logged while alive. The sink runs on the thread that logs (a job worker too) and may run once after
// remove_log_sink: it writes a shared, locked buffer; messages() is a copy.
struct ErrorLog {
    struct Lines {
        std::mutex mu;
        std::vector<std::string> lines;
    };
    std::shared_ptr<Lines> shared = std::make_shared<Lines>();
    int id;
    ErrorLog()
        : id(add_log_sink([l = shared](const LogEntry& e) {
              if (e.level != LogLevel::Error) return;
              std::lock_guard<std::mutex> lk(l->mu);
              l->lines.push_back(e.message);
          })) {}
    ~ErrorLog() { remove_log_sink(id); }
    ErrorLog(const ErrorLog&) = delete;
    ErrorLog& operator=(const ErrorLog&) = delete;
    std::vector<std::string> messages() const {
        std::lock_guard<std::mutex> lk(shared->mu);
        return shared->lines;
    }
    int count(const std::string& needle) const {
        const std::vector<std::string> m = messages();
        return int(std::count_if(m.begin(), m.end(),
                                 [&](const std::string& x) { return x.find(needle) != std::string::npos; }));
    }
};

Entity add_material_mesh(World& w, const char* mesh, const char* material, Vec3 pos, Color color = Color::hex(0x202020),
                         Vec3 scale = {1.5f, 1.5f, 1.5f}) {
    Entity e = add_mesh(w, mesh, pos, color, scale);
    w.get<MeshRenderer>(e)->material = material;
    return e;
}

// The scene most material tests draw: a ground, a sun with shadows and a camera looking at the origin.
void add_stage(World& w, bool shadows = true) {
    add_camera(w, {0, 1.5f, 4}, {0, 0, 0});
    add_mesh(w, "plane", {0, -1.0f, 0}, Color::hex(0x909090), {8, 1, 8});
    w.get<Light>(add_light(w, LightType::Directional, {0, 5, 0}, {-50, 30, 0}, 0.8f))->castShadows = shadows;
}

// Everything of a shader desc that does not point at source text, as text: the stages, the reflection and the binding
// numbers of every backend (hlsl, msl, wgsl, spirv, glsl) of every slot the shader uses.
std::string describe_desc(const gpu::ShaderDesc& d) {
    std::string o;
    auto s = [&](const char* p) {
        o += p ? p : "<null>";
        o += ';';
    };
    auto n = [&](long long v) { o += std::to_string(v) + ';'; };
    auto bind = [&](const gpu::BackendBinding& b) {
        n(b.hlslRegister);
        n(b.hlslSpace);
        n(b.mslIndex);
        n(b.wgslBinding);
        n(b.spirvSet);
        n(b.spirvBinding);
        n(b.glslBinding);
    };
    for (const gpu::ShaderFunction* f : {&d.vertexFunc, &d.fragmentFunc}) {
        s(f->entry);
        s(f->d3d11Target);
    }
    for (const auto& a : d.attrs) {
        n((long long)(a.baseType));
        s(a.glslName);
        s(a.hlslSemName);
        n(a.hlslSemIndex);
    }
    for (const auto& u : d.uniformBlocks) {
        n((long long)(u.stage));
        n(u.size);
        n((long long)(u.layout));
        if (u.stage != gpu::ShaderStage::None) bind(u.binding);
        for (const auto& g : u.glslUniforms) {
            n((long long)(g.type));
            n(g.arrayCount);
            s(g.glslName);
        }
    }
    for (const auto& v : d.views) {
        const auto& t = v.texture;
        n((long long)(t.stage));
        n((long long)(t.imageType));
        n((long long)(t.sampleType));
        n(t.multisampled);
        if (t.stage != gpu::ShaderStage::None) bind(t.binding);
    }
    for (const auto& m : d.samplers) {
        n((long long)(m.stage));
        n((long long)(m.samplerType));
        if (m.stage != gpu::ShaderStage::None) bind(m.binding);
    }
    for (const auto& p : d.textureSamplerPairs) {
        n((long long)(p.stage));
        n(p.viewSlot);
        n(p.samplerSlot);
        s(p.glslName);
    }
    return o;
}
}  // namespace

TEST_CASE("materials: the shader desc built from a twin equals the generated one of the built-in mesh program") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    const std::string dialect = g.renderer.shader_dialect();
    auto twin = load_json_file("materials/empty.material.json." + dialect + ".shader");
    REQUIRE(twin.ok());
    render::MaterialProgram slots;
    const Json& program = (*twin)["programs"]["mesh"];
    auto desc = render::material_shader_desc("empty mesh", program, slots);
    REQUIRE(desc.ok());
    // The engine's own program also reads the lightmap UV (a uv1 attribute: the template's FA_LM_BUILTIN); a material's twin has it only
    // when the material declares "uv1".
    sg_shader_desc builtin = *mesh_mesh_shader_desc(sg_query_backend());
    builtin.attrs[ATTR_mesh_mesh_fa_attr_uv1] = {};
    CHECK(describe_desc(*desc) == describe_desc(gpu::from_sg(builtin)));
    CHECK(slots.ubMask == 0b10000011);  // vs params, fs params, and the shadows (binding 7); the lights are in view 24
    CHECK(
        slots.viewMask ==
        (0b111111u | 1u << render::kMaterialEnvView | 1u << VIEW_mesh_fa_light_tex | 1u << VIEW_mesh_fa_decal_tex |
         1u << VIEW_mesh_fa_light_atlas | 1u << VIEW_mesh_fa_lightmap |
         1u << VIEW_mesh_fa_screen_tex));  // + the sky environment, the light data, the light atlas, the decal atlas, the lightmap and the screen slot
    // M73.2c: the screen slot (view 28) is the prepass of the contact shadows, read with texelFetch through the nearest sampler 1.
    CHECK(VIEW_mesh_fa_screen_tex == 28);
    // M73.3a: the irradiance cube (view 15) is gone, its unit is the reserved screen slot, and the program binds fewer than 16 units
    // (the material's four textures of its own are not in this program's mask: they are views 6..9 of the mask above).
    CHECK((slots.viewMask & (1u << 15)) == 0);
    CHECK(render::mesh_fragment_units(1) <= render::kMeshMaxFragmentUnits);
    CHECK(slots.samplerMask == (0b11u | 1u << render::kMaterialEnvSampler));
    CHECK(slots.ubSize[0] == sizeof(mesh_fa_mesh_vs_params_t));
    CHECK(slots.ubSize[1] == sizeof(mesh_fa_mesh_fs_params_t));
    CHECK(slots.ubSize[7] == sizeof(mesh_fa_shadows_t));

    Json broken = program;
    broken["reflection"]["uniform_blocks"][0]["slot"] = 99;
    render::MaterialProgram ignored;
    auto bad = render::material_shader_desc("broken", broken, ignored);
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("uniform block slot") != std::string::npos);
    CHECK_FALSE(bad.error().hint.empty());
}

TEST_CASE("materials: a custom material program is created on a RecordingDevice with the bindings of its twin") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    auto twin = load_json_file("materials/empty.material.json." + g.renderer.shader_dialect() + ".shader");
    REQUIRE(twin.ok());
    const Json& program = (*twin)["programs"]["mesh"];
    render::MaterialProgram slots;
    auto desc = render::material_shader_desc("empty mesh", program, slots);
    REQUIRE(desc.ok());
    // The desc is the gpu one, with the binding numbers of every backend where the reflection has them.
    sg_shader_desc builtin = *mesh_mesh_shader_desc(sg_query_backend());
    const gpu::ShaderDesc generated = gpu::from_sg(builtin);
    REQUIRE(desc->uniformBlocks[0].stage == gpu::ShaderStage::Vertex);
    CHECK(desc->uniformBlocks[0].size == sizeof(mesh_fa_mesh_vs_params_t));
    CHECK(desc->uniformBlocks[1].size == sizeof(mesh_fa_mesh_fs_params_t));
    CHECK(desc->uniformBlocks[7].size == sizeof(mesh_fa_shadows_t));
    for (int i : {0, 1, 7}) {
        const auto& a = desc->uniformBlocks[std::size_t(i)];
        const auto& b = generated.uniformBlocks[std::size_t(i)];
        CHECK(a.stage == b.stage);
        CHECK(a.binding.hlslRegister == b.binding.hlslRegister);
        CHECK(a.binding.mslIndex == b.binding.mslIndex);
        CHECK(a.binding.wgslBinding == b.binding.wgslBinding);
        CHECK(a.binding.spirvBinding == b.binding.spirvBinding);
        CHECK(a.binding.glslBinding == b.binding.glslBinding);
    }

    // A RecordingDevice validates the desc like a real one: no misuse, a valid shader, the same slots.
    auto made = gpu::make_device(gpu::Backend::Recording);
    REQUIRE(made.ok());
    gpu::Device& device = **made;
    auto program2 = render::make_material_program(device, "empty mesh", program);
    if (!program2.ok()) MESSAGE(program2.error().message);
    REQUIRE(program2.ok());
    CHECK(device.state(program2->shader) == gpu::ResourceState::Valid);
    CHECK(program2->ubMask == slots.ubMask);
    CHECK(program2->viewMask == slots.viewMask);
    CHECK(program2->samplerMask == slots.samplerMask);
    CHECK(program2->ubSize[0] == sizeof(mesh_fa_mesh_vs_params_t));
    auto* recording = dynamic_cast<gpu::RecordingDevice*>(&device);
    REQUIRE(recording != nullptr);
    CHECK(recording->errors().empty());
    device.destroy_shader(program2->shader);
}

TEST_CASE(
    "materials: a sprite program at 16 image-sampler pairs per stage is accepted, one at 17 says who takes how many") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    auto twin = load_json_file("materials/sprite_pool.material.json." + g.renderer.shader_dialect() + ".shader");
    REQUIRE(twin.ok());
    // Only the program is borrowed from the twin; the pair list is built here, so the numbers do not depend on how many
    // bindings the engine gives that fixture or in which order.
    Json program = (*twin)["programs"]["quad"];
    Json& pairs = program["reflection"]["texture_sampler_pairs"];
    pairs = Json::array();
    auto add = [&](const std::string& name, const char* stage, int viewSlot) {
        pairs.push_back({{"slot", int(pairs.size())},
                         {"stage", stage},
                         {"name", name + "_smp"},
                         {"view_name", name},
                         {"sampler_name", "smp"},
                         {"view_slot", viewSlot},
                         {"sampler_slot", 0}});
    };
    // The engine's own 8 fragment bindings: tex, normal, GI, light, shadow, cookie, emissive, scene.
    const char* const engineNames[] = {"tex",        "normal_tex",    "fx_gi_tex",       "light_tex",
                                       "shadow_tex", "fx_cookie_tex", "fx_emissive_tex", "fa_scene_tex"};
    for (int i = 0; i < 8; ++i) add(engineNames[i], "fragment", i);
    std::vector<std::string> own;  // the material's textures, as the caller (the material) names them
    for (int i = 0; i < 8; ++i) own.push_back("mask" + std::to_string(i));
    // A full sprite material: the material's four textures read by the fragment stage and the vertex copies of them, 16 pairs in all.
    for (int i = 0; i < 4; ++i) add(own[std::size_t(i)], "fragment", 4 + i);
    for (int i = 0; i < 4; ++i) add("fa_vs_" + own[std::size_t(i)], "vertex", 8 + i);
    REQUIRE(pairs.size() == 16);
    render::MaterialProgram full;
    CHECK(render::material_shader_desc("full sprite", program, full, nullptr, &own).ok());

    // The fragment stage alone at exactly 16 (8 more of the material's own) is accepted, a 17th is not.
    for (int i = 4; i < 8; ++i) add(own[std::size_t(i)], "fragment", 4 + i);
    REQUIRE(pairs.size() == 20);
    render::MaterialProgram atLimit;
    CHECK(render::material_shader_desc("sixteen", program, atLimit, nullptr, &own)
              .ok());  // fragment 8 + 8 = 16, vertex 4

    own.push_back("one_more");
    add("one_more", "fragment", 20);
    render::MaterialProgram over;
    auto bad = render::material_shader_desc("seventeen", program, over, nullptr, &own);
    REQUIRE_FALSE(bad.ok());
    const std::string& m = bad.error().message;
    CHECK(m.find("17 in its fragment stage") != std::string::npos);
    CHECK(m.find("at most 16 can be bound per stage") != std::string::npos);
    CHECK(m.find("D3D11 and Metal too") != std::string::npos);  // refused on every backend
    CHECK(m.find("in its vertex stage") == std::string::npos);  // the vertex stage (4) is within its limit
    CHECK(m.find("the engine's own bindings take 8 (tex, normal_tex, fx_gi_tex, light_tex, shadow_tex, fx_cookie_tex, "
                 "fx_emissive_tex, fa_scene_tex)") != std::string::npos);
    CHECK(m.find("material's own textures 9 (mask0, mask1, mask2, mask3, mask4, mask5, mask6, mask7, one_more)") !=
          std::string::npos);
    CHECK(bad.error().hint.find("Drop 1 or more") != std::string::npos);
    CHECK(bad.error().hint.find("fa_scene_color()") != std::string::npos);  // the program reads fa_scene_tex
    CHECK(bad.error().hint.find("merge maps") != std::string::npos);
    // The vertex copies are not what takes the fragment stage's units: no advice on vertex().
    CHECK(bad.error().hint.find("vertex()") == std::string::npos);

    // What the material declares tells the classes apart, not a list of names: a texture the material calls like an
    // engine view is still its own, and an unknown engine view is the engine's.
    std::vector<std::string> named = {"tex"};
    for (int i = 0; i < 8; ++i) named.push_back("mask" + std::to_string(i));
    named.push_back("one_more");
    render::MaterialProgram byName;
    auto byNameErr = render::material_shader_desc("by name", program, byName, nullptr, &named);
    REQUIRE_FALSE(byNameErr.ok());
    CHECK(byNameErr.error().message.find("the engine's own bindings take 7 (normal_tex, ") != std::string::npos);
    CHECK(byNameErr.error().message.find("material's own textures 10 (tex, mask0") != std::string::npos);

    // Both stages over their limit: both are reported, and the hint knows the vertex copies are there.
    for (int i = 0; i < 17; ++i) add("fa_vs_mask" + std::to_string(i % 8), "vertex", 8 + i % 4);
    render::MaterialProgram both;
    auto bothErr = render::material_shader_desc("both", program, both, nullptr, &own);
    REQUIRE_FALSE(bothErr.ok());
    CHECK(bothErr.error().message.find("17 in its fragment stage") != std::string::npos);
    CHECK(bothErr.error().message.find("21 in its vertex stage") != std::string::npos);
    CHECK(bothErr.error().hint.find("Drop 5 or more") != std::string::npos);
    CHECK(bothErr.error().hint.find("vertex()") != std::string::npos);
}

TEST_CASE("materials: the hint of a stage over its pair limit offers only the advice that applies to that shader") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    auto twin = load_json_file("materials/sprite_pool.material.json." + g.renderer.shader_dialect() + ".shader");
    REQUIRE(twin.ok());
    Json program = (*twin)["programs"]["quad"];
    Json& pairs = program["reflection"]["texture_sampler_pairs"];
    pairs = Json::array();
    auto add = [&](const std::string& name, const char* stage) {
        pairs.push_back({{"slot", int(pairs.size())},
                         {"stage", stage},
                         {"name", name + "_smp"},
                         {"view_name", name},
                         {"sampler_name", "smp"},
                         {"view_slot", 0},
                         {"sampler_slot", 0}});
    };
    // (Two stages of 16 never reach the 32 of sokol, so the stage limit is the one a program can break.)
    std::vector<std::string> own;
    for (int i = 0; i < 16; ++i) {
        own.push_back("m" + std::to_string(i));
        add(own.back(), "fragment");
    }
    add("fa_vs_m0", "vertex");
    render::MaterialProgram ok;
    CHECK(render::material_shader_desc("sixteen fragment", program, ok, nullptr, &own).ok());
    add("m16", "fragment");
    own.push_back("m16");
    render::MaterialProgram bad;
    auto err = render::material_shader_desc("over", program, bad, nullptr, &own);
    REQUIRE_FALSE(err.ok());
    // No vertex copy takes this stage's units, no fa_scene_tex is read: the advice is the merge of maps only.
    CHECK(err.error().hint.find("fa_scene_color()") == std::string::npos);
    CHECK(err.error().hint.find("merge maps") != std::string::npos);
}

TEST_CASE("materials: a material with an empty surface() renders pixel-identical to the same mesh without a material, "
          "shadows on") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    auto frame = [&](const char* material) {
        World w;
        add_stage(w);
        Entity cube = add_mesh(w, "cube", {0, 0, 0}, Color::hex(0xc08040), {1.5f, 1.5f, 1.5f});
        w.get<MeshRenderer>(cube)->material = material;
        return g.render(w);
    };
    ErrorLog log;
    const Image plain = frame("");
    const Image withMaterial = frame("materials/empty.material.json");
    CHECK(log.messages().empty());
    CHECK(g.renderer.stats().materials == 1);
    CHECK(diff_images(plain, withMaterial, 0.0f).maxError == 0.0);
}

TEST_CASE("materials: an emission-from-param material renders its golden and a materialParams override changes it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    auto frame = [&](const Json& params) {
        World w;
        add_stage(w);
        Entity cube = add_material_mesh(w, "cube", "materials/glow.material.json", {0, 0, 0});
        w.get<MeshRenderer>(cube)->materialParams = params;
        return g.render(w);
    };
    const Image orange = frame(Json::object());
    const Image green = frame(Json::object({{"glow", Json::array({0.0, 1.0, 0.0, 1.0})}}));
    CHECK(diff_images(orange, green, 4.0f / 255.0f).meanError > 0.01);
    const Color c = orange.pixel(160, 90);  // the default glow is [1, 0.35, 0]
    CHECK(c.r > c.g);
    CHECK(c.g > c.b);
    expect_golden(orange, "3d_material_glow");
    expect_golden(green, "3d_material_glow_override");
}

TEST_CASE("materials: 100 cubes with one material share one batch, two different overrides make two") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    auto frame = [&](bool overrides) {
        World w;
        add_camera(w, {0, 9, 14}, {0, 0, 0});
        add_light(w, LightType::Directional, {0, 5, 0}, {-50, 30, 0}, 0.8f);
        for (int i = 0; i < 100; ++i) {
            Entity e = add_material_mesh(w, "cube", "materials/glow.material.json",
                                         {float(i % 10) - 4.5f, 0, float(i / 10) - 4.5f}, Color::hex(0x404040),
                                         {0.7f, 0.7f, 0.7f});
            if (overrides)
                w.get<MeshRenderer>(e)->materialParams =
                    Json::object({{"glow", Json::array({0.0, i % 2 ? 1.0 : 0.0, i % 2 ? 0.0 : 1.0, 1.0})}});
        }
        g.render(w);
        return g.renderer.stats();
    };
    RenderStats plain = frame(false);
    CHECK(plain.meshes == 100);
    CHECK(plain.meshBatches == 1);
    CHECK(plain.materials == 1);
    CHECK(plain.materialFallbacks.empty());
    CHECK(frame(true).meshBatches == 2);
}

TEST_CASE("materials: a skinned glTF with a material renders its golden and still casts its shadow") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    std::ifstream in(std::string(FA_REPO_ROOT) + "/engine/render/tests/data/skinned_two_bone.gltf", std::ios::binary);
    std::string text((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    REQUIRE(fs::write_text("assets/rig_material.gltf", text).ok());
    auto frame = [&](bool casts) {
        World w;
        add_camera(w, {0.5f, 1.2f, 4}, {0.5f, 1.0f, 0});
        w.get<Light>(add_light(w, LightType::Directional, {0, 5, 0}, {-40, 25, 0}, 1.0f))->castShadows = true;
        add_mesh(w, "plane", {0, -0.01f, 0}, Color::hex(0x909090), {8, 1, 8});
        Entity rig = make(w, "rig");
        auto& mr = w.add<MeshRenderer>(rig);
        mr.mesh = "assets/rig_material.gltf";
        mr.material = "materials/glow.material.json";
        mr.castShadows = casts;
        w.add<Animator>(rig).clip = "Bend";
        update_animators(w, 0.0f);
        update_animators(w, 0.5f);
        return g.render(w);
    };
    ErrorLog log;
    const Image casting = frame(true);
    CHECK(log.messages().empty());
    CHECK(g.renderer.stats().materials == 1);
    CHECK(diff_images(casting, frame(false), 4.0f / 255.0f).meanError > 0.0005);
    expect_golden(casting, "3d_material_skinned_glow");
}

TEST_CASE("materials: vertex() moves the shadow with the mesh") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    auto frame = [&](bool lifted) {
        World w;
        add_stage(w);
        if (lifted)
            add_material_mesh(w, "cube", "materials/lift.material.json", {-1.5f, 0, 0}, Color::hex(0xc08040),
                              {1, 1, 1});
        else
            add_mesh(w, "cube", {-1.5f + 0.8f, 1.2f, 0}, Color::hex(0xc08040));  // where the lift material puts it
        return g.render(w);
    };
    const Image lift = frame(true);
    // The same picture as the plain cube standing at the displaced place: the shadow on the ground included.
    const Image placed = frame(false);
    CHECK(diff_images(lift, placed, 2.0f / 255.0f).meanError < 0.001);
    expect_golden(lift, "3d_material_lift");
}

TEST_CASE(
    "materials: a texture read in vertex() lifts the mesh and its shadow, and the same texture is read in surface()") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    auto frame = [&](bool material, float lift) {
        World w;
        add_stage(w);
        if (material) {
            Entity e = add_material_mesh(w, "cube", "materials/bump.material.json", {-1.5f, 0, 0}, Color::hex(0xc08040),
                                         {1, 1, 1});
            w.get<MeshRenderer>(e)->materialParams = Json::object({{"lift", lift}});
        } else {
            add_mesh(w, "cube", {-1.5f, lift, 0}, Color::hex(0xc08040));  // where the material puts it
        }
        return g.render(w);
    };
    ErrorLog log;
    const Image lifted = frame(true, 1.2f);
    CHECK(log.messages().empty());
    CHECK(g.renderer.stats().materials == 1);
    // The white height map lifts every vertex by `lift`: the same picture as the plain cube standing there, the shadow
    // on the ground included (the shadow pass reads the texture too), and the white texel leaves the albedo as it is.
    CHECK(diff_images(lifted, frame(false, 1.2f), 2.0f / 255.0f).meanError < 0.001);
    // A lift of 0 is the cube on the ground: the silhouette and the shadow moved.
    const Image grounded = frame(true, 0.0f);
    CHECK(diff_images(grounded, frame(false, 0.0f), 2.0f / 255.0f).meanError < 0.001);
    CHECK(diff_images(lifted, grounded, 4.0f / 255.0f).meanError > 0.005);
}

namespace {
struct Band {
    int count = 0;
    double sumX = 0, sumY = 0;
    double meanX() const { return count ? sumX / count : 0; }
    double meanY() const { return count ? sumY / count : 0; }
};

// The pixels of a disc around the sphere's center, by the green channel (0..255).
std::vector<std::pair<int, std::pair<int, int>>> sphere_pixels(const Image& img) {
    std::vector<std::pair<int, std::pair<int, int>>> px;
    const int cx = img.width / 2, cy = img.height / 2;
    for (int y = cy - 34; y <= cy + 34; ++y)
        for (int x = cx - 34; x <= cx + 34; ++x)
            if ((x - cx) * (x - cx) + (y - cy) * (y - cy) <= 34 * 34)
                px.push_back({int(std::lround(img.pixel(x, y).g * 255.0f)), {x, y}});
    return px;
}

// A sphere on its own: one directional light from the upper right, a dim grey ambient, no shadows.
Image sphere_frame(Gfx& g, const char* material, Color albedo, Color ambient = Color{0.2f, 0.2f, 0.2f, 1}) {
    World w;
    add_camera(w, {0, 1.5f, 4}, {0, 0, 0});
    w.settings().ambientLight = ambient;
    w.get<Light>(add_light(w, LightType::Directional, {0, 5, 0}, {-50, 30, 0}, 0.8f))->castShadows = false;
    Entity s = add_mesh(w, "sphere", {0, 0, 0}, albedo, {2.4f, 2.4f, 2.4f});
    w.get<MeshRenderer>(s)->material = material;
    return g.render(w);
}
}  // namespace

TEST_CASE("materials: custom lighting calls light() per light: a two-band toon with the lit side brighter") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    ErrorLog log;
    const Image toon = sphere_frame(g, "materials/toon.material.json", Color::hex(0xe0e0e0));
    CHECK(log.messages().empty());
    CHECK(g.renderer.stats().materials == 1);
    const auto px = sphere_pixels(toon);
    int hi = 0, lo = 255;
    for (const auto& p : px) {
        hi = std::max(hi, p.first);
        lo = std::min(lo, p.first);
    }
    CHECK(hi - lo > 40);  // the two bands differ clearly
    Band bright, dim;
    int between = 0;
    for (const auto& p : px) {
        Band* b = nullptr;
        if (std::abs(p.first - hi) <= 4)
            b = &bright;
        else if (std::abs(p.first - lo) <= 4)
            b = &dim;
        else
            ++between;
        if (!b) continue;
        ++b->count;
        b->sumX += p.second.first;
        b->sumY += p.second.second;
    }
    // Two bands and nothing else (a hard step: only the pixels on the edge of the band may be in between).
    CHECK(bright.count > int(px.size()) / 10);
    CHECK(dim.count > int(px.size()) / 10);
    CHECK(between < int(px.size()) / 10);
    // The sun comes from the right and above: the bright band is on that side of the sphere.
    CHECK(bright.meanX() > dim.meanX() + 4.0);
    CHECK(bright.meanY() < dim.meanY());

    // The built-in lighting of the same sphere is a smooth gradient: many more levels than two.
    const auto plain = sphere_pixels(sphere_frame(g, "", Color::hex(0xe0e0e0)));
    std::vector<bool> seen(256, false);
    for (const auto& p : plain) seen[size_t(p.first)] = true;
    CHECK(std::count(seen.begin(), seen.end(), true) > 12);
}

TEST_CASE("materials: a light() that returns 0 leaves only the ambient term, and ambient() replaces that term") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    ErrorLog log;
    const Color white = Color::hex(0xffffff);
    const Image dark = sphere_frame(g, "materials/dark.material.json", white);
    const Image plain = sphere_frame(g, "", white);
    CHECK(log.messages().empty());
    int hi = 0, lo = 255;
    double sum = 0, plainSum = 0;
    for (const auto& p : sphere_pixels(dark)) {
        hi = std::max(hi, p.first);
        lo = std::min(lo, p.first);
        sum += p.first;
    }
    for (const auto& p : sphere_pixels(plain)) plainSum += p.first;
    CHECK(hi - lo <= 4);    // no light: the same color all over the sphere
    CHECK(lo >= 10);        // the ambient term is there
    CHECK(sum < plainSum);  // and the sun is not

    // ambient() keeps only the green of the scene's ambient light; light() adds nothing: the sphere is pure green.
    const Image green = sphere_frame(g, "materials/ambient.material.json", white, Color{0.5f, 0.5f, 0.5f, 1});
    CHECK(log.messages().empty());
    const Color c = green.pixel(green.width / 2, green.height / 2);
    CHECK(c.g > 0.1f);
    CHECK(c.r < 0.02f);
    CHECK(c.b < 0.02f);
}

namespace {
// The largest per-channel difference (0..255) over the pixels of the disc of sphere_pixels(), and how many pixels
// differ by more than `limit`. Neither depends on the order of the image rows.
struct DiscDiff {
    int maxDiff = 0;
    int over = 0;
    int total = 0;
};
DiscDiff disc_diff(const Image& a, const Image& b, int limit) {
    DiscDiff d;
    for (const auto& p : sphere_pixels(a)) {
        const int x = p.second.first, y = p.second.second;
        const Color ca = a.pixel(x, y), cb = b.pixel(x, y);
        const int m = std::max({std::abs(int(std::lround((ca.r - cb.r) * 255.0f))),
                                std::abs(int(std::lround((ca.g - cb.g) * 255.0f))),
                                std::abs(int(std::lround((ca.b - cb.b) * 255.0f)))});
        d.maxDiff = std::max(d.maxDiff, m);
        if (m > limit) ++d.over;
        ++d.total;
    }
    return d;
}
}  // namespace

TEST_CASE(
    "materials: lighting() is the whole light loop: only the brightest of two lights shades, the sky is optional") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    ErrorLog log;
    auto frame = [&](const char* material, bool bright, bool dim, const Json& params = Json::object()) {
        World w;
        add_camera(w, {0, 1.5f, 4}, {0, 0, 0});
        w.settings().ambientLight = Color{0.2f, 0.2f, 0.2f, 1};
        if (dim)
            w.get<Light>(add_light(w, LightType::Directional, {0, 5, 0}, {-30, -120, 0}, 0.3f))->castShadows = false;
        if (bright)
            w.get<Light>(add_light(w, LightType::Directional, {0, 5, 0}, {-50, 30, 0}, 0.8f))->castShadows = false;
        Entity s = add_mesh(w, "sphere", {0, 0, 0}, Color::hex(0xe0e0e0), {2.4f, 2.4f, 2.4f});
        w.get<MeshRenderer>(s)->material = material;
        w.get<MeshRenderer>(s)->materialParams = params;
        return g.render(w);
    };
    const char* loop = "materials/lightloop.material.json";
    const Image onlyBright = frame(loop, true, false);
    const Image both = frame(loop, true, true);
    const Image perLight = frame("materials/toon.material.json", true, true);
    const Image plainToonOne = frame("materials/toon.material.json", true, false);
    CHECK(log.messages().empty());
    // The loop reads every light and shades with the brightest one: the dim light changes nothing.
    const DiscDiff same = disc_diff(onlyBright, both, 2);
    CHECK(same.maxDiff <= 2);
    // The per-light toon of the same two lights does add the dim one: its frame is not the one-light frame.
    const DiscDiff added = disc_diff(plainToonOne, perLight, 10);
    CHECK(added.over > added.total / 20);
    // The loop is a two-band toon (its first light is the same as toon.material's): a few levels, not a gradient.
    const DiscDiff alike = disc_diff(onlyBright, plainToonOne, 3);
    CHECK(alike.over < alike.total / 20);
    // No light at all: the ambient term the snippet wrote is what is left, flat.
    const Image none = frame(loop, false, false);
    int hi = 0, lo = 255;
    for (const auto& p : sphere_pixels(none)) {
        hi = std::max(hi, p.first);
        lo = std::min(lo, p.first);
    }
    CHECK(hi - lo <= 4);
    CHECK(lo >= 10);
}

TEST_CASE("materials: light() gets an area light from the closest point of its emitter, not from its centre") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    ErrorLog log;
    // A tube 8 m long, 1 m over a floor with the two-band toon (lit above a cosine of 0.5): a point of the floor 2.5 m from the middle of
    // the tube sees its centre at 68 degrees (the dark band) but the tube straight above it (the lit band).
    auto frame = [&](LightType type) {
        World w;
        Entity cam = make(w, "cam", {0, 6, 0});
        w.get<Transform>(cam)->rotation = {-90, 0, 0};
        auto& c = w.add<Camera>(cam);
        c.projection = Projection::Perspective;
        c.fov = 60;
        w.settings().ambientLight = Color{0, 0, 0, 1};
        Entity f = add_mesh(w, "plane", {0, 0, 0}, Color::white(), {12, 1, 12});
        w.get<MeshRenderer>(f)->material = "materials/toon.material.json";
        Entity e = add_light(w, type, {0, 1, 0}, {-90, 0, 0}, 1.0f);
        Light* l = w.get<Light>(e);
        l->castShadows = false;
        l->range = 20.0f;
        l->shape = LightShape::Tube;
        l->size = {8.0f, 0.2f};
        return g.render(w);
    };
    const Image area = frame(LightType::Area);
    const Image point = frame(LightType::Point);
    CHECK(log.messages().empty());
    const double perMetre = double(area.height) / (2.0 * 6.0 * std::tan(30.0 * 3.14159265 / 180.0));
    const int cx = area.width / 2, cy = area.height / 2, side = cx + int(2.5 * perMetre);
    auto lum = [&](const Image& img, int x) {
        return double(img.rgba[(std::size_t(cy) * std::size_t(img.width) + std::size_t(x)) * 4 + 1]);
    };
    // The point light at the tube's centre: the side of the floor is in the dark band, far under the lit one.
    CHECK(lum(point, side) < 0.6 * lum(point, cx));
    // The area light: the closest point of the tube keeps the side in the lit band, like the floor under the middle.
    CHECK(lum(area, side) > 0.75 * lum(area, cx));
}

TEST_CASE(
    "materials: the contact shadow of a light reaches light() through the LightSample, and a full shader has none") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!g.renderer.supports("contactShadows")) return;
    MaterialScope scope;
    ErrorLog log;
    // A grazing sun without a shadow map and a box on a floor drawn with the two-band toon (custom lighting): the contact ray darkens the
    // LightSample the snippet gets (ls.shadow, ls.color), so the lit band turns to the dark one next to the box.
    auto frame = [&](bool contact) {
        World w;
        Entity cam = make(w, "cam", {0.5f, 3.0f, 5.0f});
        w.get<Transform>(cam)->rotation = {-30.0f, 5.0f, 0};
        auto& c = w.add<Camera>(cam);
        c.projection = Projection::Perspective;
        c.fov = 60;
        w.settings().ambientLight = Color{0, 0, 0, 1};
        w.settings().contactShadows = true;
        Entity f = add_mesh(w, "plane", {0, 0, 0}, Color::white(), {16, 1, 16});
        w.get<MeshRenderer>(f)->material = "materials/toon.material.json";
        add_mesh(w, "cube", {0, 0.3f, 0}, Color::white(), {1.2f, 0.6f, 1.2f});
        Entity e = add_light(w, LightType::Directional, {0, 5, 0}, {-20, 60, 0}, 1.5f);
        Light* l = w.get<Light>(e);
        l->castShadows = false;
        l->contactShadowLength = contact ? 1.5f : 0.0f;
        return g.render(w);
    };
    const Image plain = frame(false);
    const Image shaded = frame(true);
    CHECK(log.messages().empty());
    int darker = 0, lighter = 0;
    for (std::size_t i = 0; i < plain.rgba.size(); i += 4) {
        const int d = int(plain.rgba[i + 1]) - int(shaded.rgba[i + 1]);
        darker += d > 20;
        lighter += d < -20;
    }
    CHECK(darker > 100);
    CHECK(lighter == 0);
}

TEST_CASE("materials: the sky (IBL) is one call away from lighting(), ambient() and a full shader") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    ErrorLog log;
    // A shiny metal sphere under an orange horizon and a blue sky, no lights and no ambient: the sky is all there is.
    auto frame = [&](const char* material, const Json& params) {
        World w;
        add_camera(w, {0, 1.5f, 4}, {0, 0, 0});
        w.settings().ambientLight = Color{0, 0, 0, 1};
        w.settings().skyColor = Color{0.1f, 0.2f, 1.0f, 1};
        w.settings().horizonColor = Color{1.0f, 0.5f, 0.1f, 1};
        Entity s = add_mesh(w, "sphere", {0, 0, 0}, Color::white(), {2.4f, 2.4f, 2.4f});
        auto* m = w.get<MeshRenderer>(s);
        m->material = material;
        m->materialParams = params;
        m->metallic = 1.0f;
        m->roughness = 0.1f;
        return g.render(w);
    };
    // The sphere's two ends along the image's vertical axis, one reflecting the sky above, the other the ground below.
    // Which end is first in the image (GL counts rows from the bottom) does not matter: one is blue, the other orange.
    auto ends_differ = [&](const Image& img) {
        const Color a = img.pixel(img.width / 2, img.height / 2 - 25);
        const Color b = img.pixel(img.width / 2, img.height / 2 + 25);
        const bool aBlue = a.b > a.r + 0.1f && b.r > b.b + 0.1f;
        const bool bBlue = b.b > b.r + 0.1f && a.r > a.b + 0.1f;
        return aBlue || bBlue;
    };
    auto brightest = [&](const Image& img) {
        float m = 0;
        for (const auto& p : sphere_pixels(img)) {
            const Color c = img.pixel(p.second.first, p.second.second);
            m = std::max({m, c.r, c.g, c.b});
        }
        return m;
    };
    const Image off = frame("materials/lightloop.material.json", Json::object());
    const Image on = frame("materials/lightloop.material.json", Json::object({{"skyAmount", 1.0}}));
    const Image viaAmbient = frame("materials/skylit.material.json", Json::object());
    const Image full = frame("materials/full_sky.material.json", Json::object());
    CHECK(log.messages().empty());
    CHECK(brightest(off) < 0.02f);  // skyAmount 0: no lights, no ambient, no sky
    CHECK(brightest(on) > 0.2f);
    CHECK(ends_differ(on));
    CHECK(ends_differ(viaAmbient));
    CHECK(ends_differ(full));
    // The three ways to the sky are the engine's own sky reflection: the same colors in the same places.
    CHECK(disc_diff(on, viaAmbient, 2).maxDiff <= 2);
    CHECK(disc_diff(on, full, 8).over < disc_diff(on, full, 8).total / 10);
}

TEST_CASE("materials: alphaMode clip cuts holes in the mesh and in its shadow") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    auto frame = [&](const char* material) {
        World w;
        add_camera(w, {0, 3, 4}, {0, 0, 0});
        add_mesh(w, "plane", {0, -0.5f, 0}, Color::hex(0x909090), {8, 1, 8});
        w.get<Light>(add_light(w, LightType::Directional, {0, 5, 0}, {-60, 20, 0}, 0.9f))->castShadows = true;
        Entity leaf = add_mesh(w, "plane", {0, 0.8f, 0}, Color::hex(0xe0e0e0), {2, 1, 2});
        w.get<MeshRenderer>(leaf)->material = material;
        return g.render(w);
    };
    ErrorLog log;
    const Image cut = frame("materials/cutout.material.json");
    CHECK(log.messages().empty());
    const Image solid = frame("");
    CHECK(diff_images(cut, solid, 4.0f / 255.0f).meanError > 0.005);
    expect_golden_edges(cut, "3d_material_cutout");
}

TEST_CASE("materials: the alpha of a vertex color cuts a clip material's mesh and its shadow, and custom materials "
          "keep the tint") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    // A leaf of 2 x 2 at height 0.8: its left corners have an alpha of 0, its right ones 1, so alpha 0.5 (alphaCutoff) is at x = 0.
    auto leaf_input = [](float x0, bool alphaGradient) {
        MeshInput in;
        in.positions = {x0, 0.8f, 1, 1, 0.8f, 1, 1, 0.8f, -1, x0, 0.8f, -1};
        in.indices = {0, 1, 2, 0, 2, 3};
        in.hasIndices = true;
        if (alphaGradient) in.colors = {1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0};
        return in;
    };
    auto frame = [&](bool vertexAlpha) {
        World w;
        add_camera(w, {0, 3, 4}, {0, 0, 0});
        add_mesh(w, "plane", {0, -0.5f, 0}, Color::hex(0x909090), {8, 1, 8});
        w.get<Light>(add_light(w, LightType::Directional, {0, 5, 0}, {-60, 20, 0}, 0.9f))->castShadows = true;
        // vertexAlpha: the whole leaf with the alpha gradient and the clip material; else only its right half, plain.
        auto id = w.meshes().create(vertexAlpha ? leaf_input(-1, true) : leaf_input(0, false));
        REQUIRE(id.ok());
        Entity leaf = add_mesh(w, id->c_str(), {0, 0, 0}, Color::hex(0xe0e0e0));
        if (vertexAlpha) w.get<MeshRenderer>(leaf)->material = "materials/vcut.material.json";
        return g.render(w);
    };
    ErrorLog log;
    const Image cut = frame(true);
    CHECK(log.messages().empty());
    CHECK(g.renderer.stats().materials == 1);
    const Image half = frame(false);
    // The same picture as the leaf that only has its right half, shadow included.
    CHECK(diff_images(cut, half, 6.0f / 255.0f).meanError < 0.002);
    // And the shadow is really cut: without the vertex alpha the whole leaf casts it.
    World w;
    add_camera(w, {0, 3, 4}, {0, 0, 0});
    add_mesh(w, "plane", {0, -0.5f, 0}, Color::hex(0x909090), {8, 1, 8});
    w.get<Light>(add_light(w, LightType::Directional, {0, 5, 0}, {-60, 20, 0}, 0.9f))->castShadows = true;
    auto solid = w.meshes().create(leaf_input(-1, false));
    REQUIRE(solid.ok());
    Entity leaf = add_mesh(w, solid->c_str(), {0, 0, 0}, Color::hex(0xe0e0e0));
    w.get<MeshRenderer>(leaf)->material = "materials/vcut.material.json";
    CHECK(diff_images(g.render(w), cut, 4.0f / 255.0f).meanError > 0.003);
}

TEST_CASE("materials: a material that does not compile is drawn magenta and logged once with its file, line and hint") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    REQUIRE(fs::write_text("materials/broken.material.json",
                           R"({"format": "factoria.material/1", "shader": "shaders/broken.surface.glsl"})")
                .ok());
    g.renderer.set_shader_compiler([](const std::string&, const std::string&) -> Result<Json> {
        // As the tooling's compiler gives it: every diagnostic with its hint, and the first hint again.
        return make_error("shaders/broken.surface.glsl:3:5: error: 'colour' : no such field in structure 'Surface'\n  "
                          "hint: did you mean albedo?",
                          "did you mean albedo?");
    });
    ErrorLog log;
    World w;
    add_stage(w);
    add_material_mesh(w, "cube", "materials/broken.material.json", {0, 0, 0});
    Image img;
    for (int i = 0; i < 3; ++i) img = g.render(w);
    const Color c = img.pixel(160, 90);
    CHECK(c.r > 0.9f);
    CHECK(c.g < 0.1f);
    CHECK(c.b > 0.9f);
    CHECK(log.count("broken.surface.glsl:3:5") == 1);
    CHECK(log.count("did you mean albedo?") == 1);
    CHECK(log.count("Hint: did you mean albedo?") == 0);  // the diagnostic has the hint: it is not added again
    REQUIRE(g.renderer.stats().materialFallbacks.size() == 1);
    CHECK(g.renderer.stats().materialFallbacks[0] == "materials/broken.material.json");
    CHECK(g.renderer.stats().materials == 0);
    CHECK(g.renderer.stats().to_json()["materialFallbacks"][0] == "materials/broken.material.json");
    CHECK(g.renderer.asset_report()["failures"].size() == 1);
}

TEST_CASE("materials: hot reload swaps the shader, keeps the last good one on a broken edit and recovers") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    const std::string dialect = g.renderer.shader_dialect();
    REQUIRE(fs::write_text("materials/hot.material.json",
                           R"({"format": "factoria.material/1", "shader": "shaders/hot.txt",
                               "params": {"glow": {"type": "color", "default": [1.0, 0.35, 0.0, 1.0], "doc": "Glow."}}})")
                .ok());
    // Stands in for the tooling: the snippet on disk names the fixture twin to use ("glow" or "empty"), or is broken.
    g.renderer.set_shader_compiler([dialect](const std::string&, const std::string&) -> Result<Json> {
        auto snippet = fs::read_text("shaders/hot.txt");
        if (!snippet.ok()) return snippet.error();
        if (*snippet == "broken")
            return make_error("shaders/hot.txt:1:1: error: 'broken' : undeclared identifier", "Write glow or empty.");
        return load_json_file("materials/" + *snippet + ".material.json." + dialect + ".shader");
    });
    auto frame = [&]() {
        World w;
        add_stage(w);
        add_material_mesh(w, "cube", "materials/hot.material.json", {0, 0, 0});
        return g.render(w);
    };
    ErrorLog log;
    REQUIRE(fs::write_text("shaders/hot.txt", "glow").ok());
    const Image glowing = frame();
    REQUIRE(fs::write_text("shaders/hot.txt", "empty").ok());
    g.renderer.reload_asset("shaders/hot.txt");
    const Image plain = frame();
    CHECK(diff_images(glowing, plain, 4.0f / 255.0f).meanError > 0.01);
    CHECK(log.messages().empty());

    REQUIRE(fs::write_text("shaders/hot.txt", "broken").ok());
    g.renderer.reload_asset("shaders/hot.txt");
    const Image kept = frame();
    frame();
    CHECK(diff_images(plain, kept, 0.0f).maxError == 0.0);
    CHECK(log.count("shaders/hot.txt:1:1") == 1);
    CHECK(g.renderer.stats().materialFallbacks.empty());
    CHECK(g.renderer.asset_report()["failures"].size() == 1);

    REQUIRE(fs::write_text("shaders/hot.txt", "glow").ok());
    g.renderer.reload_asset("shaders/hot.txt");
    const Image back = frame();
    CHECK(diff_images(glowing, back, 0.0f).maxError == 0.0);
    CHECK(log.messages().size() == 1);
    CHECK(g.renderer.asset_report()["failures"].empty());
}

TEST_CASE("materials: a twin from another factoria version is refused with the re-export hint") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    auto twin = load_json_file("materials/empty.material.json." + g.renderer.shader_dialect() + ".shader");
    REQUIRE(twin.ok());
    (*twin)["engine"] = "0.0.0";
    REQUIRE(fs::write_text("materials/old.material.json",
                           R"({"format": "factoria.material/1", "shader": "shaders/empty.surface.glsl"})")
                .ok());
    REQUIRE(
        fs::write_text("materials/old.material.json." + g.renderer.shader_dialect() + ".shader", twin->dump()).ok());
    ErrorLog log;
    World w;
    add_stage(w);
    add_material_mesh(w, "cube", "materials/old.material.json", {0, 0, 0});
    const Image img = g.render(w);
    CHECK(img.pixel(160, 90).g < 0.1f);  // magenta
    REQUIRE(log.messages().size() == 1);
    CHECK(log.messages()[0].find("0.0.0") != std::string::npos);
    CHECK(log.messages()[0].find("Export the game again with this factoria version") != std::string::npos);
    CHECK(g.renderer.stats().materialFallbacks.size() == 1);
}

// The kind of a material (M72): the twin must carry the material's kind (a twin without one is a mesh twin), and a kind
// that is not a mesh one is not drawn by a MeshRenderer (the engine shader is used, with one warning).
TEST_CASE("materials: a twin of another kind than its material is refused with the re-export hint") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    const std::string dialect = g.renderer.shader_dialect();
    auto twin = load_json_file("materials/empty.material.json." + dialect + ".shader");
    REQUIRE(twin.ok());
    CHECK_FALSE(twin->contains("kind"));  // the committed twins are mesh twins as they were before kinds
    auto draw = [&](const std::string& name, const std::string& material, const Json& twinDoc) {
        REQUIRE(fs::write_text("materials/" + name + ".material.json", material).ok());
        REQUIRE(fs::write_text("materials/" + name + ".material.json." + dialect + ".shader", twinDoc.dump()).ok());
        World w;
        add_stage(w);
        const std::string path = "materials/" + name + ".material.json";
        add_material_mesh(w, "cube", path.c_str(), {0, 0, 0});
        return g.render(w);
    };
    {  // a sprite twin on a mesh material
        Json other = *twin;
        other["kind"] = "sprite";
        ErrorLog log;
        const Image img =
            draw("kindtwin", R"({"format": "factoria.material/1", "shader": "shaders/empty.surface.glsl"})", other);
        CHECK(img.pixel(160, 90).g < 0.1f);  // magenta
        REQUIRE(log.messages().size() == 1);
        CHECK(log.messages()[0].find("\"sprite\" shader") != std::string::npos);
        CHECK(log.messages()[0].find("kind \"mesh\"") != std::string::npos);
        CHECK(log.messages()[0].find("Export the game again with this factoria version") != std::string::npos);
    }
    {  // "mesh" written out is the same as no kind
        Json same = *twin;
        same["kind"] = "mesh";
        ErrorLog log;
        draw("kindmesh", R"({"format": "factoria.material/1", "kind": "mesh", "shader": "shaders/empty.surface.glsl"})",
             same);
        CHECK(log.messages().empty());
        CHECK(g.renderer.stats().materialFallbacks.empty());
    }
    {  // a post material on a MeshRenderer: only mesh materials draw one, so the engine's shader draws it, with one warning
        std::vector<std::string> warnings;
        const int sink = add_log_sink([&warnings](const LogEntry& e) {
            if (e.level == LogLevel::Warn) warnings.push_back(e.message);
        });
        World w;
        add_stage(w);
        add_material_mesh(w, "cube", "materials/post_empty.material.json", {0, 0, 0});
        const Image img = g.render(w);
        g.render(w);  // the second frame says nothing more
        remove_log_sink(sink);
        CHECK(img.pixel(160, 90).g > 0.1f);  // not magenta
        REQUIRE(warnings.size() == 1);
        CHECK(warnings[0].find("is a \"post\" material") != std::string::npos);
        CHECK(g.renderer.stats().materialFallbacks.empty());
    }
    {  // a sprite material on a MeshRenderer (quad programs, another vertex layout): the same, one warning over several frames
        std::vector<std::string> warnings;
        const int sink = add_log_sink([&warnings](const LogEntry& e) {
            if (e.level == LogLevel::Warn) warnings.push_back(e.message);
        });
        World w;
        add_stage(w);
        add_material_mesh(w, "cube", "materials/sprite_empty.material.json", {0, 0, 0});
        const Image img = g.render(w);
        g.render(w);
        g.render(w);
        remove_log_sink(sink);
        CHECK(img.pixel(160, 90).g > 0.1f);  // drawn by the engine's own shader, not magenta
        REQUIRE(warnings.size() == 1);
        CHECK(warnings[0].find("is a \"sprite\" material") != std::string::npos);
        CHECK(g.renderer.stats().materialFallbacks.empty());
    }
    {  // a kind that does not exist
        ErrorLog log;
        draw("kindtypo",
             R"({"format": "factoria.material/1", "kind": "spirte", "shader": "shaders/empty.surface.glsl"})", *twin);
        REQUIRE(log.messages().size() == 1);
        CHECK(log.messages()[0].find("unknown kind \"spirte\"") != std::string::npos);
        CHECK(log.messages()[0].find("sprite") != std::string::npos);
    }
}

TEST_CASE("materials: the template hash is per kind and the mesh one is unchanged by the other kinds") {
    CHECK(mesh_template_hash() == material_template_hash(MaterialKind::Mesh));
    CHECK(mesh_template_hash().size() == 64);
    CHECK(material_template_hash(MaterialKind::Sprite).size() == 64);
    CHECK(material_template_hash(MaterialKind::Sprite) != mesh_template_hash());
    CHECK(material_template_hash(MaterialKind::Sky) != material_template_hash(MaterialKind::Post));
    CHECK(material_template_hash(MaterialKind::Compute).size() == 64);  // compute_common.glsl (M72.4)
    CHECK(material_template_hash(MaterialKind::Compute) != mesh_template_hash());
    CHECK(material_kind_names().size() == 6);  // mesh, sprite, sky, post, compute and light (M127.3)
    CHECK(material_kind_from_name("light") == MaterialKind::Light);
    CHECK(material_template_hash(MaterialKind::Light) != mesh_template_hash());
    CHECK(std::string(material_kind_name(MaterialKind::Post)) == "post");
    CHECK(material_kind_from_name("sky") == MaterialKind::Sky);
    CHECK_FALSE(material_kind_from_name("mesh2").has_value());
}

// fa_time is the engine clock (World::time, advanced by the fixed steps), so a material that animates with it draws the
// same picture after the same number of steps, whatever ran before in the process.
TEST_CASE("3D mesh template: a material's emission driven by fa_time is the same after the same fixed steps") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    auto frame = [&](int steps) {
        World w;
        add_camera(w, {0, 1.5f, 4}, {0, 0, 0});
        add_material_mesh(w, "cube", "materials/time.material.json", {0, 0, 0});
        add_light(w, LightType::Directional, {0, 5, 0}, {-50, 30, 0}, 0.8f);
        for (int i = 0; i < steps; ++i) w.advance_clock(1.0 / 60.0);
        return g.render(w);
    };
    const Image start = frame(0);
    const Image a = frame(45);
    const Image b = frame(45);
    CHECK(diff_images(a, b, 0.0f).maxError == 0.0);
    // 0.75 s: red emission 0.5 + 0.5 sin(2.25) = 0.89 and green 0.19, against 0.5 and 0 at the start.
    CHECK(diff_images(start, a, 4.0f / 255.0f).meanError > 0.01);
    const Color c = a.pixel(160, 90);
    CHECK(c.r > 0.85f);
    CHECK(c.g > 0.15f);
    expect_golden(a, "3d_fa_time_emission");
}

// Sky materials (SceneSettings.skyMaterial)
// ---------------------------------------------------------------------------------
namespace {
// A camera looking slightly down at a cube: the top of the frame is sky, the middle is the mesh.
void add_sky_scene(World& w, const char* skyMaterial, const Json& params = Json()) {
    add_camera(w, {0, 1.5f, 4}, {0, 0, 0});
    add_mesh(w, "cube", {0, 0, 0}, Color::hex(0xc08040), {1.5f, 1.5f, 1.5f});
    add_light(w, LightType::Directional, {0, 5, 0}, {-50, 30, 0}, 0.8f);
    w.settings().skyMaterial = skyMaterial;
    if (!params.is_null()) w.settings().skyMaterialParams = params;
}
}  // namespace

namespace {
// The largest per-channel difference (0..255) between the top `rows` rows of two frames: the rows that hold only the
// sky. The mean absolute difference of the colour channels over the pixels of a rectangle (the part of the frame the
// mesh covers).
double rect_mean_diff(const Image& a, const Image& b, int x0, int y0, int x1, int y1) {
    double sum = 0.0;
    int n = 0;
    for (int y = y0; y < y1; ++y)
        for (int x = x0; x < x1; ++x) {
            const Color p = a.pixel(x, y), q = b.pixel(x, y);
            sum += std::fabs(p.r - q.r) + std::fabs(p.g - q.g) + std::fabs(p.b - q.b);
            ++n;
        }
    return n ? sum / (3.0 * n) : 0.0;
}

int top_rows_diff(const Image& a, const Image& b, int rows) {
    int worst = 0;
    for (int y = 0; y < rows; ++y)
        for (int x = 0; x < a.width; ++x) {
            const Color p = a.pixel(x, y), q = b.pixel(x, y);
            worst = std::max({worst, int(std::lround(std::fabs(p.r - q.r) * 255.0f)),
                              int(std::lround(std::fabs(p.g - q.g) * 255.0f)),
                              int(std::lround(std::fabs(p.b - q.b) * 255.0f))});
        }
    return worst;
}
}  // namespace

TEST_CASE("sky materials: a material whose sky() is empty draws exactly the built-in sky") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    ErrorLog log;
    auto frame = [&](const char* material) {
        World w;
        add_sky_scene(w, material);
        // colours no other test baked: the count of draws below needs a bake that has not happened yet
        // One colour for the whole sky, and the same one as the scene's ambient light: the sky a mesh is lit by is then
        // the same light as the analytic path (ambientLight + gradient) gave it, so the two frames can be compared on
        // the cube itself.
        w.settings().skyColor = Color{0.31f, 0.43f, 0.57f, 1};
        w.settings().horizonColor = Color{0.31f, 0.43f, 0.57f, 1};
        w.settings().ambientLight = Color{0.31f, 0.43f, 0.57f, 1};
        return g.render(w);
    };
    const Image builtIn = frame("");
    const auto builtInCalls = g.renderer.stats().drawCalls;
    const Image material = frame("materials/skyempty.material.json");
    const auto firstCalls = g.renderer.stats().drawCalls;
    const Image again = frame("materials/skyempty.material.json");
    CHECK(log.messages().empty());
    CHECK(g.renderer.stats().materialFallbacks.empty());
    // The sky is one draw either way; the first frame with a sky material also bakes the environment the meshes are lit
    // with (kEnvPasses draws), the next one finds it in place.
    CHECK(firstCalls == builtInCalls + kEnvPasses);
    CHECK(g.renderer.stats().drawCalls == builtInCalls);
    // The sky itself: the top rows are the very same pixels (the meshes are lit by the baked sky now, so the rest may
    // differ a little).
    CHECK(top_rows_diff(builtIn, material, 30) == 0);
    CHECK(diff_images(material, again, 0.0f).maxError == 0.0);
    // the sky is really in the picture: the top of the frame is not the clear colour of a frame without a sky
    CHECK(builtIn.pixel(160, 2).b > 0.3f);
    // A sky of one colour lights the mesh like an ambient light and a gradient of that colour did (the sky's SH ambient
    // is the colour itself and the prefiltered cube holds the colour): measured on the pixels of the cube (the middle of the
    // frame), where a difference would be, not diluted by the sky around it.
    const double cubeDiff = rect_mean_diff(builtIn, material, 138, 76, 182, 104);
    MESSAGE("mean difference on the cube: " << cubeDiff);
    CHECK(cubeDiff < 0.05);
}

TEST_CASE(
    "sky materials: a gradient sky replaces the background, skyMaterialParams change it and the meshes keep their "
    "light") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    ErrorLog log;
    auto frame = [&](const char* material, const Json& params = Json()) {
        World w;
        add_sky_scene(w, material, params);
        return g.render(w);
    };
    const Image builtIn = frame("");
    const Image red = frame("materials/skygrad.material.json");
    const Image green =
        frame("materials/skygrad.material.json", Json::object({{"zenith", Json::array({0.0, 1.0, 0.0, 1.0})}}));
    CHECK(log.messages().empty());
    CHECK(diff_images(builtIn, red, 4.0f / 255.0f).meanError > 0.01);
    CHECK(diff_images(red, green, 4.0f / 255.0f).meanError > 0.01);
    const Color top = red.pixel(160, 2);  // the default zenith [0.9, 0.2, 0.1], the default ground [0.1, 0.1, 0.6]
    CHECK(top.r > top.b);
    const Color topGreen = green.pixel(160, 2);
    CHECK(topGreen.g > topGreen.r);
    // the cube in the middle is still lit (by the sun and now by the sky that is seen): not black, and a little redder
    // under the red zenith than under the green one
    const Color a = red.pixel(160, 90), b = green.pixel(160, 90);
    CHECK(std::max({a.r, a.g, a.b}) > 0.1f);
    CHECK(a.r >= b.r);
    CHECK(b.g >= a.g);
}

TEST_CASE("sky materials: SkyInput.time follows the engine clock and is the same after the same fixed steps") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    auto frame = [&](int steps) {
        World w;
        add_sky_scene(w, "materials/skytime.material.json");
        for (int i = 0; i < steps; ++i) w.advance_clock(1.0 / 60.0);
        return g.render(w);
    };
    const Image start = frame(0);
    const Image a = frame(45);
    const Image b = frame(45);
    CHECK(diff_images(a, b, 0.0f).maxError == 0.0);
    CHECK(diff_images(start, a, 4.0f / 255.0f).meanError > 0.01);
}

// The sky lights the meshes (M72 P15)
// ---------------------------------------------------------------------------------------
namespace {
// A sphere in the middle of the frame, no lights, no ambient and a sky of the scene's own colors that the test must not
// see.
void sky_sphere_world(World& w, const char* skyMaterial, const Json& params, float metallic, float roughness) {
    add_camera(w, {0, 1.5f, 4}, {0, 0, 0});
    w.settings().ambientLight = Color{0, 0, 0, 1};
    w.settings().skyColor = Color{0.2f, 0.2f, 0.2f, 1};
    w.settings().horizonColor = Color{0.2f, 0.2f, 0.2f, 1};
    w.settings().skyMaterial = skyMaterial;
    if (!params.is_null()) w.settings().skyMaterialParams = params;
    Entity s = add_mesh(w, "sphere", {0, 0, 0}, Color::white(), {2.4f, 2.4f, 2.4f});
    auto* m = w.get<MeshRenderer>(s);
    m->metallic = metallic;
    m->roughness = roughness;
}
}  // namespace

TEST_CASE("sky materials: a metal sphere reflects the sky that is seen, each side its own color") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    ErrorLog log;
    // skyquad: +x red, -x blue, above the horizon green added. The sphere is mirror-like, so each part of it shows the
    // quarter of the sky it reflects: a face of the baked cube turned the wrong way (or mirrored) puts the colors in
    // the wrong corners. The image's row 0 is the top on every backend (the capture flips OpenGL's).
    World w;
    sky_sphere_world(w, "materials/skyquad.material.json", Json(), 1.0f, 0.05f);
    const Image img = g.render(w);
    CHECK(log.messages().empty());
    const int cx = img.width / 2, cy = img.height / 2, d = 22;
    const Color upRight = img.pixel(cx + d, cy - d), upLeft = img.pixel(cx - d, cy - d);
    const Color downRight = img.pixel(cx + d, cy + d), downLeft = img.pixel(cx - d, cy + d);
    // red = +x, blue = -x, green = up: right-up yellow, right-down red, left-up cyan, left-down blue
    CHECK((upRight.r > 0.5f && upRight.g > 0.5f && upRight.b < 0.25f));
    CHECK((downRight.r > 0.5f && downRight.g < 0.25f && downRight.b < 0.25f));
    CHECK((upLeft.b > 0.5f && upLeft.g > 0.5f && upLeft.r < 0.25f));
    CHECK((downLeft.b > 0.5f && downLeft.g < 0.25f && downLeft.r < 0.25f));
}

TEST_CASE("sky materials: a diffuse mesh takes the ambient light of the sky that is seen") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    ErrorLog log;
    const Json params =
        Json::object({{"zenith", Json::array({0.0, 1.0, 0.0, 1.0})}, {"ground", Json::array({1.0, 0.0, 0.0, 1.0})}});
    // No lights, no ambient: what lights the sphere is the sky. Green above, red below: the top of the sphere is green,
    // the bottom red.
    World w;
    sky_sphere_world(w, "materials/skygrad.material.json", params, 0.0f, 1.0f);
    const Image lit = g.render(w);
    const int cx = lit.width / 2, cy = lit.height / 2;
    const Color top = lit.pixel(cx, cy - 34), bottom = lit.pixel(cx, cy + 34);
    // What the sky lights is a ratio, not an absolute brightness (the SH and the filtering differ per driver):
    // the green side is lit and its green is well above its red, the red side the other way round.
    INFO("top " << top.r << " " << top.g << " " << top.b << ", bottom " << bottom.r << " " << bottom.g << " "
                << bottom.b);
    CHECK(top.g > 0.02f);
    CHECK(top.g > 1.5f * top.r);
    CHECK(bottom.r > 0.02f);
    CHECK(bottom.r > 1.5f * bottom.g);
    // Without the material the scene's own ambient (black) is all there is, and a rough dielectric shows no reflection:
    // dark.
    World bare;
    sky_sphere_world(bare, "", Json(), 0.0f, 1.0f);
    const Image dark = g.render(bare);
    const Color d = dark.pixel(cx, cy - 34);
    CHECK(std::max({d.r, d.g, d.b}) < 0.1f);
    // A sky of one color gives that color as ambient (the SH ambient is the radiance, not the irradiance): the same light on every side.
    const Json flat =
        Json::object({{"zenith", Json::array({0.5, 0.5, 0.5, 1.0})}, {"ground", Json::array({0.5, 0.5, 0.5, 1.0})}});
    World uniform;
    sky_sphere_world(uniform, "materials/skygrad.material.json", flat, 0.0f, 1.0f);
    const Image grey = g.render(uniform);
    const Color a = grey.pixel(cx, cy - 34), b = grey.pixel(cx, cy + 34);
    CHECK(std::fabs(a.r - b.r) < 0.03f);
    CHECK(a.r > 0.1f);
    CHECK(log.messages().empty());
}

TEST_CASE("sky materials: removing the sky material gives back the frame without it, pixel for pixel") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    auto frame = [&](const char* material) {
        World w;
        add_sky_scene(w, material);
        return g.render(w);
    };
    const Image before = frame("");
    const auto calls = g.renderer.stats().drawCalls;
    frame("materials/skygrad.material.json");
    const Image after = frame("");
    CHECK(g.renderer.stats().drawCalls == calls);  // no pass of the environment without a sky material
    CHECK(diff_images(before, after, 0.0f).maxError == 0.0);
}

TEST_CASE("sky materials: the environment is baked again when the sky changes, and an animated sky every kEnvTimeStep "
          "of game time") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    auto calls = [&]() { return g.renderer.stats().drawCalls; };
    {  // a still sky: baked once, again for new params or colors, not for time
        World w;
        add_sky_scene(w, "materials/skygrad.material.json");
        w.settings().skyColor = Color{0.11f, 0.12f, 0.13f, 1};  // a sky no other test baked
        g.render(w);
        const auto baked = calls();  // the sky, the meshes and the bake
        w.advance_clock(1.0);
        g.render(w);
        CHECK(calls() == baked - kEnvPasses);
        w.settings().skyMaterialParams = Json::object({{"zenith", Json::array({0.0, 1.0, 0.0, 1.0})}});
        g.render(w);
        CHECK(calls() == baked);  // the params changed: baked again
        w.settings().skyColor = Color{0.3f, 0.4f, 0.5f, 1};
        g.render(w);
        CHECK(calls() == baked);  // the scene's sky color is an input of the sky() of every material
    }
    {  // an animated sky: the same step of game time is one bake, the next step another
        World w;
        add_sky_scene(w, "materials/skytime.material.json");
        w.settings().skyColor = Color{0.21f, 0.22f, 0.23f, 1};
        g.render(w);
        const auto baked = calls();
        w.advance_clock(kEnvTimeStep * 0.25);
        g.render(w);
        CHECK(calls() == baked - kEnvPasses);  // a quarter of a step later: the same image
        w.advance_clock(kEnvTimeStep * 2.0);
        g.render(w);
        CHECK(calls() == baked);  // two steps later: baked again
    }
}

TEST_CASE("sky materials: a turning sun bakes again only a sky whose snippet reads the sun") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    auto calls = [&]() { return g.renderer.stats().drawCalls; };
    auto turn_sun = [](World& w, float yaw) {
        w.each<Light>([&](Entity e, Light&) { w.get<Transform>(e)->rotation = Vec3{-50, yaw, 0}; });
    };
    // colours no other test baked, one per material, so the first frame of each is a bake
    for (const char* material : {"materials/skygrad.material.json", "materials/skysun.material.json"}) {
        const bool readsSun = std::string(material).find("skysun") != std::string::npos;
        World w;
        add_sky_scene(w, material);
        w.settings().skyColor = readsSun ? Color{0.41f, 0.42f, 0.43f, 1} : Color{0.44f, 0.45f, 0.46f, 1};
        g.render(w);
        const auto baked = calls();
        turn_sun(w, 80.0f);
        g.render(w);
        // the sun moved: a sky that reads it is baked again (the draws of the bake come back), one that does not is not
        CHECK(calls() == (readsSun ? baked : baked - kEnvPasses));
        turn_sun(w, 80.0f);
        g.render(w);
        CHECK(calls() == baked - kEnvPasses);  // the sun stood still: nothing to bake
    }
}

TEST_CASE("sky materials: a sky that appears after the first frame of meshes renders without fallbacks") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    {  // a frame of meshes without a sky material
        World w;
        add_sky_scene(w, "");
        g.render(w);
    }
    {  // then the sky, through the renderer
        World w;
        add_sky_scene(w, "materials/skygrad.material.json");
        w.settings().skyColor = Color{0.47f, 0.48f, 0.49f, 1};
        g.render(w);
        CHECK(g.renderer.stats().materialFallbacks.empty());
    }
}

TEST_CASE("sky materials: what one bake of the environment costs (reported, never asserted)") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    // The wall time of a whole frame including the read-back of the picture (so the GPU work is in it), median of 15
    // frames: with no sky material, with a sky that is baked once, and with a sky baked in every frame (its colour
    // changes each time).
    auto median_ms = [&](const char* material, bool changeEveryFrame) {
        World w;
        add_sky_scene(w, material);
        g.render(w);
        std::vector<double> ms;
        double bakeCpu = 0.0;
        for (int f = 0; f < 15; ++f) {
            if (changeEveryFrame) w.settings().skyColor = Color{0.1f + 0.01f * float(f), 0.2f, 0.3f, 1};
            const auto t0 = std::chrono::steady_clock::now();
            g.render(w);
            ms.push_back(std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t0).count());
            for (const auto& p : g.renderer.stats().passes)
                if (p.name.find("sky-env") != std::string::npos) bakeCpu = p.cpuMs;
        }
        std::sort(ms.begin(), ms.end());
        return std::pair<double, double>(ms[ms.size() / 2], bakeCpu);
    };
    const auto none = median_ms("", false);
    const auto cached = median_ms("materials/skygrad.material.json", false);
    const auto baked = median_ms("materials/skygrad.material.json", true);
    std::string why;
    char line[300];
    std::snprintf(line, sizeof line,
                  "frame wall time: no sky material %.2f ms, sky cached %.2f ms, sky baked every frame %.2f ms (the "
                  "bake: about %.2f ms; "
                  "its passes took %.2f ms of CPU to record); GPU timer: %s",
                  none.first, cached.first, baked.first, baked.first - cached.first, baked.second,
                  g.renderer.gpu_timing_supported(&why) ? "supported" : why.c_str());
    MESSAGE(line);
}

TEST_CASE("sky materials: a render target planned first with another sky does not take the environment from the main "
          "camera") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    ErrorLog log;
    // The sky reads the texture "target:mirror": for the camera that renders into "mirror" it is the checker (its own
    // picture would be a loop), for the main camera it is the mirror's picture, here plain green. The two jobs bake
    // different skies; the job of the picture is planned last, and the sphere it draws must be lit by the sky it shows
    // (green above) however the jobs are ordered.
    World w;
    sky_sphere_world(w, "materials/skytex.material.json", Json::object({{"map", "target:mirror"}}), 0.0f, 1.0f);
    w.settings().skyColor = w.settings().horizonColor = Color{0.12f, 0.12f, 0.12f, 1};
    // The mirror's camera is orthographic (it draws no sky of its own: the picture is not the checker) and far from the
    // sphere: its picture is its green clear colour.
    Entity mirror = make(w, "mirror", {1000, 1.5f, -400});
    Camera& mc = w.add<Camera>(mirror);
    mc.projection = Projection::Orthographic;
    mc.renderTarget = "mirror";
    mc.renderTargetSize = Vec2{64, 64};
    mc.clearColor = Color{0, 1, 0, 1};
    const Image img = g.render(w);
    CHECK(g.renderer.stats().renderTargets == 1);
    const int cx = img.width / 2, cy = img.height / 2;
    const Color top = img.pixel(cx, cy - 34);
    CAPTURE(top.r);
    CAPTURE(top.g);
    CAPTURE(top.b);
    CHECK(top.g > top.r + 0.1f);  // lit by the green picture of the mirror, not by the checker or the dark gradient
    CHECK(log.messages().empty());
}

TEST_CASE("sky materials: a texture of the material is bound from view 0") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    ErrorLog log;
    auto frame = [&](const char* material) {
        World w;
        add_sky_scene(w, material);
        return g.render(w);
    };
    const Image builtIn = frame("");
    const Image textured = frame("materials/skytex.material.json");
    CHECK(log.messages().empty());
    CHECK(diff_images(builtIn, textured, 4.0f / 255.0f).meanError > 0.01);
    // the checker has dark and light cells: the sky is not one flat colour
    float lo = 1.0f, hi = 0.0f;
    for (int x = 0; x < 320; x += 4) {
        const float v = textured.pixel(x, 2).r;
        lo = std::min(lo, v);
        hi = std::max(hi, v);
    }
    CHECK(hi - lo > 0.1f);
}

TEST_CASE("sky materials: a material that does not compile, or is not a sky, shows the built-in sky and logs once") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    REQUIRE(
        fs::write_text("materials/brokensky.material.json",
                       R"({"format": "factoria.material/1", "kind": "sky", "shader": "shaders/brokensky.sky.glsl"})")
            .ok());
    g.renderer.set_shader_compiler([](const std::string& material, const std::string& dialect) -> Result<Json> {
        if (material.find("brokensky") == std::string::npos)  // every other material is the fixture's empty mesh one
            return load_json_file("materials/empty.material.json." + dialect + ".shader");
        return make_error(
            "shaders/brokensky.sky.glsl:2:5: error: 'colour' : no such field in structure 'SkySurface'\n  "
            "hint: did you mean color?",
            "did you mean color?");
    });
    auto frame = [&](const char* material) {
        World w;
        add_sky_scene(w, material);
        return g.render(w);
    };
    const Image builtIn = frame("");
    {
        ErrorLog log;
        Image img;
        for (int i = 0; i < 3; ++i) img = frame("materials/brokensky.material.json");
        CHECK(diff_images(builtIn, img, 0.0f).maxError == 0.0);  // the gradient, not magenta
        CHECK(log.count("brokensky.sky.glsl:2:5") == 1);
        REQUIRE(g.renderer.stats().materialFallbacks.size() == 1);
        CHECK(g.renderer.stats().materialFallbacks[0] == "materials/brokensky.material.json");
    }
    {  // a mesh material is not a sky: said once, with the way out
        ErrorLog log;
        Image img;
        for (int i = 0; i < 3; ++i) img = frame("materials/empty.material.json");
        CHECK(diff_images(builtIn, img, 0.0f).maxError == 0.0);
        REQUIRE(log.messages().size() == 1);
        CHECK(log.messages()[0].find("is a \"mesh\" material, not a \"sky\" one") != std::string::npos);
        CHECK(log.messages()[0].find("\"kind\": \"sky\"") != std::string::npos);
        REQUIRE(g.renderer.stats().materialFallbacks.size() == 1);
        CHECK(g.renderer.stats().materialFallbacks[0] == "materials/empty.material.json");
    }
    {  // a path that does not exist
        ErrorLog log;
        const Image img = frame("materials/nowhere.material.json");
        CHECK(diff_images(builtIn, img, 0.0f).maxError == 0.0);
        CHECK_FALSE(log.messages().empty());
    }
}

TEST_CASE("sky materials: hot reload swaps the sky, keeps the last good one on a broken edit and recovers") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    const std::string dialect = g.renderer.shader_dialect();
    REQUIRE(fs::write_text("materials/hotsky.material.json",
                           R"({"format": "factoria.material/1", "kind": "sky", "shader": "shaders/hotsky.txt",
                               "params": {"zenith": {"type": "color", "default": [0.9, 0.2, 0.1, 1.0], "doc": "Up."},
                                          "ground": {"type": "color", "default": [0.1, 0.1, 0.6, 1.0], "doc": "Down."}}})")
                .ok());
    // Stands in for the tooling: the snippet on disk names the fixture twin to use, or is broken.
    g.renderer.set_shader_compiler([dialect](const std::string&, const std::string&) -> Result<Json> {
        auto snippet = fs::read_text("shaders/hotsky.txt");
        if (!snippet.ok()) return snippet.error();
        if (*snippet == "broken")
            return make_error("shaders/hotsky.txt:1:1: error: 'broken' : undeclared identifier",
                              "Write skygrad or skyempty.");
        return load_json_file("materials/" + *snippet + ".material.json." + dialect + ".shader");
    });
    auto frame = [&]() {
        World w;
        add_sky_scene(w, "materials/hotsky.material.json");
        return g.render(w);
    };
    ErrorLog log;
    REQUIRE(fs::write_text("shaders/hotsky.txt", "skygrad").ok());
    const Image gradient = frame();
    REQUIRE(fs::write_text("shaders/hotsky.txt", "skyempty").ok());
    g.renderer.reload_asset("shaders/hotsky.txt");
    const Image plain = frame();
    CHECK(diff_images(gradient, plain, 4.0f / 255.0f).meanError > 0.01);
    CHECK(log.messages().empty());

    REQUIRE(fs::write_text("shaders/hotsky.txt", "broken").ok());
    g.renderer.reload_asset("shaders/hotsky.txt");
    const Image kept = frame();
    frame();
    CHECK(diff_images(plain, kept, 0.0f).maxError == 0.0);
    CHECK(log.count("shaders/hotsky.txt:1:1") == 1);
    CHECK(g.renderer.stats().materialFallbacks.empty());

    REQUIRE(fs::write_text("shaders/hotsky.txt", "skygrad").ok());
    g.renderer.reload_asset("shaders/hotsky.txt");
    const Image back = frame();
    CHECK(diff_images(gradient, back, 0.0f).maxError == 0.0);
}

// ---- per-instance params and declared vertex channels (materials/inst and materials/chan) ----

namespace {
Json tint_params(double r, double g, double b) { return Json::object({{"tint", Json::array({r, g, b, 1.0})}}); }

// Per channel: |pixel - (r, g, b)| <= tol.
bool near_color(const Color& c, float r, float g, float b, float tol = 0.2f) {
    return std::abs(c.r - r) <= tol && std::abs(c.g - g) <= tol && std::abs(c.b - b) <= tol;
}

// A quad facing +Z (x -1.5..1.5) with a second UV set and a second colour set (red on the left, blue on the right);
// `withChannels` false leaves them out.
void write_channel_quad(const char* name, bool withChannels) {
    const float pos[12] = {-1.5f, -1.5f, 0, 1.5f, -1.5f, 0, 1.5f, 1.5f, 0, -1.5f, 1.5f, 0};
    const float uv1[8] = {0.5f, 0, 0.5f, 0, 0.5f, 1, 0.5f, 1};
    const std::uint8_t cols[16] = {255, 0, 0, 255, 0, 0, 255, 255, 0, 0, 255, 255, 255, 0, 0, 255};
    const std::uint16_t ix[6] = {0, 1, 2, 0, 2, 3};
    std::vector<std::uint8_t> bytes(48 + 12 + 32 + 16);
    std::memcpy(bytes.data(), pos, 48);
    std::memcpy(bytes.data() + 48, ix, 12);
    std::memcpy(bytes.data() + 60, uv1, 32);
    std::memcpy(bytes.data() + 92, cols, 16);
    static const char* t = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
    std::string b64;
    for (std::size_t i = 0; i < bytes.size(); i += 3) {
        const std::uint32_t n = (bytes[i] << 16) | (i + 1 < bytes.size() ? bytes[i + 1] << 8 : 0) |
                                (i + 2 < bytes.size() ? bytes[i + 2] : 0);
        b64 += t[(n >> 18) & 63];
        b64 += t[(n >> 12) & 63];
        b64 += i + 1 < bytes.size() ? t[(n >> 6) & 63] : '=';
        b64 += i + 2 < bytes.size() ? t[n & 63] : '=';
    }
    const std::string attrs = withChannels ? R"("POSITION":0,"TEXCOORD_1":2,"COLOR_1":3)" : R"("POSITION":0)";
    const Json gltf = Json::parse(
        R"({"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0]}],"nodes":[{"mesh":0}],
        "meshes":[{"primitives":[{"attributes":{)" +
        attrs + R"(},"indices":1}]}],
        "buffers":[{"byteLength":)" +
        std::to_string(bytes.size()) + R"(,"uri":"data:application/octet-stream;base64,)" + b64 + R"("}],
        "bufferViews":[{"buffer":0,"byteOffset":0,"byteLength":48},{"buffer":0,"byteOffset":48,"byteLength":12},
                       {"buffer":0,"byteOffset":60,"byteLength":32},{"buffer":0,"byteOffset":92,"byteLength":16}],
        "accessors":[{"bufferView":0,"componentType":5126,"count":4,"type":"VEC3","min":[-1.5,-1.5,0],"max":[1.5,1.5,0]},
                     {"bufferView":1,"componentType":5123,"count":6,"type":"SCALAR"},
                     {"bufferView":2,"componentType":5126,"count":4,"type":"VEC2"},
                     {"bufferView":3,"componentType":5121,"normalized":true,"count":4,"type":"VEC4"}]})");
    REQUIRE(fs::write_text(name, gltf.dump()).ok());
}
}  // namespace

TEST_CASE("materials: 100 cubes with different instanced values are one batch and one draw, a per-draw param splits") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    // mode 0: every cube the same; 1: a different tint per cube; 2: a different tint and `raise`; 3: two `boost`
    // values.
    auto frame = [&](int mode) {
        World w;
        add_camera(w, {0, 9, 14}, {0, 0, 0});
        add_light(w, LightType::Directional, {0, 5, 0}, {-50, 30, 0}, 0.8f);
        for (int i = 0; i < 100; ++i) {
            Entity e = add_material_mesh(w, "cube", "materials/inst.material.json",
                                         {float(i % 10) - 4.5f, 0, float(i / 10) - 4.5f}, Color::hex(0x404040),
                                         {0.7f, 0.7f, 0.7f});
            Json params = Json::object();
            if (mode == 1 || mode == 2) params = tint_params(i % 3 == 0, i % 3 == 1, i % 3 == 2);
            if (mode == 2) params["raise"] = double(i % 4) * 0.3;
            if (mode == 3) params["boost"] = i % 2 ? 2.0 : 1.0;
            w.get<MeshRenderer>(e)->materialParams = params;
        }
        g.render(w);
        return g.renderer.stats();
    };
    ErrorLog log;
    const RenderStats same = frame(0);
    CHECK(same.meshes == 100);
    CHECK(same.meshBatches == 1);
    for (int mode : {1, 2}) {
        const RenderStats s = frame(mode);
        CAPTURE(mode);
        CHECK(s.meshBatches == 1);
        CHECK(s.drawCalls == same.drawCalls);
        CHECK(s.materialFallbacks.empty());
    }
    CHECK(frame(3).meshBatches == 2);
    CHECK(log.messages().empty());
}

TEST_CASE("materials: instanced values reach surface() per entity, in one draw") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    World w;
    add_stage(w);
    const double col[3][3] = {{1, 0, 0}, {0, 1, 0}, {0, 0, 1}};
    for (int i = 0; i < 3; ++i) {
        Entity e = add_material_mesh(w, "cube", "materials/inst.material.json", {(i - 1) * 2.2f, 0, 0},
                                     Color::hex(0x202020), {1, 1, 1});
        w.get<MeshRenderer>(e)->materialParams = tint_params(col[i][0], col[i][1], col[i][2]);
    }
    ErrorLog log;
    const Image img = g.render(w);
    CHECK(log.messages().empty());
    CHECK(g.renderer.stats().meshBatches == 2);  // the three cubes, and the ground plane of the stage
    CHECK(near_color(img.pixel(80, 90), 1, 0, 0, 0.25f));
    CHECK(near_color(img.pixel(160, 90), 0, 1, 0, 0.25f));
    CHECK(near_color(img.pixel(240, 90), 0, 0, 1, 0.25f));
}

TEST_CASE("materials: a per-instance value read in vertex() moves the mesh and its shadow, and still batches") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    auto frame = [&](bool instanced) {
        World w;
        add_stage(w);
        if (instanced) {
            // Two entities with different `raise`: one batch; the one at 1.2 must equal a plain cube placed there.
            Entity a = add_material_mesh(w, "cube", "materials/inst.material.json", {-1.5f, 0, 0}, Color::hex(0xc08040),
                                         {1, 1, 1});
            Entity b = add_material_mesh(w, "cube", "materials/inst.material.json", {1.5f, 0, 0}, Color::hex(0xc08040),
                                         {1, 1, 1});
            auto set = [&](Entity e, double raise) {
                w.get<MeshRenderer>(e)->materialParams =
                    Json::object({{"raise", raise}, {"tint", Json::array({0.0, 0.0, 0.0, 1.0})}});
            };
            set(a, 1.2);
            set(b, 0.0);
        } else {
            add_mesh(w, "cube", {-1.5f, 1.2f, 0}, Color::hex(0xc08040));
            add_mesh(w, "cube", {1.5f, 0.0f, 0}, Color::hex(0xc08040));
        }
        return g.render(w);
    };
    ErrorLog log;
    const Image lifted = frame(true);
    CHECK(g.renderer.stats().meshBatches == 2);  // the two cubes, and the ground plane of the stage
    const Image placed = frame(false);
    CHECK(log.messages().empty());
    // The ground shadow of both cubes is part of the picture: the shadow pass saw the same per-instance values.
    CHECK(diff_images(lifted, placed, 2.0f / 255.0f).meanError < 0.001);
}

TEST_CASE("materials: instanced params on a skinned glTF draw, with the per-instance data after the joints") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    std::ifstream in(std::string(FA_REPO_ROOT) + "/engine/render/tests/data/skinned_two_bone.gltf", std::ios::binary);
    std::string text((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    REQUIRE(fs::write_text("assets/rig_instanced.gltf", text).ok());
    auto frame = [&](double r, double gr) {
        World w;
        add_camera(w, {0.5f, 1.2f, 4}, {0.5f, 1.0f, 0});
        w.get<Light>(add_light(w, LightType::Directional, {0, 5, 0}, {-40, 25, 0}, 1.0f))->castShadows = true;
        add_mesh(w, "plane", {0, -0.01f, 0}, Color::hex(0x909090), {8, 1, 8});
        Entity rig = make(w, "rig");
        auto& mr = w.add<MeshRenderer>(rig);
        mr.mesh = "assets/rig_instanced.gltf";
        mr.material = "materials/inst.material.json";
        mr.materialParams = tint_params(r, gr, 0.0);
        w.add<Animator>(rig).clip = "Bend";
        update_animators(w, 0.0f);
        update_animators(w, 0.5f);
        return g.render(w);
    };
    ErrorLog log;
    const Image red = frame(1, 0);
    const Image green = frame(0, 1);
    CHECK(log.messages().empty());
    CHECK(g.renderer.stats().materialFallbacks.empty());
    CHECK(diff_images(red, green, 4.0f / 255.0f).meanError > 0.002);
}

TEST_CASE("materials: vertexAttributes reads the second UV set and colour set of a glTF mesh") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    write_channel_quad("assets/chan_quad.gltf", true);
    World w;
    add_camera(w, {0, 0, 4}, {0, 0, 0});
    add_material_mesh(w, "assets/chan_quad.gltf", "materials/chan.material.json", {0, 0, 0}, Color::white(), {1, 1, 1});
    ErrorLog log;
    const Image img = g.render(w);
    CHECK(log.messages().empty());
    CHECK(g.renderer.stats().materialFallbacks.empty());
    // Red on the left, blue on the right: the emission is color1 * (uv1.x * 2) = color1.
    CHECK(near_color(img.pixel(160 - 40, 90), 1, 0, 0, 0.3f));
    CHECK(near_color(img.pixel(160 + 40, 90), 0, 0, 1, 0.3f));
}

// M129.4c1: the second UV set, the second colour and the wind channel of a pooled mesh are ranges of shared buffers; the
// second mesh's do not start at 0.
TEST_CASE("materials: a pooled mesh reads its second UV set, colour and wind weights as from buffers of its own") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    write_channel_quad("assets/pool_chan_a.gltf", true);
    write_channel_quad("assets/pool_chan_b.gltf", true);
    World w;
    add_camera(w, {0, 0, 9}, {0, 0, 0});
    add_material_mesh(w, "assets/pool_chan_a.gltf", "materials/chan.material.json", {-4.5f, 0, 0}, Color::white(),
                      {1, 1, 1});
    add_material_mesh(w, "assets/pool_chan_b.gltf", "materials/chan.material.json", {-1.5f, 0, 0}, Color::white(),
                      {1, 1, 1});
    // The engine's material: the wind programs read the wind channel made of the second colour.
    for (const char* mesh : {"assets/pool_chan_a.gltf", "assets/pool_chan_b.gltf"}) {
        const Entity e = add_mesh(w, mesh, {mesh == std::string_view("assets/pool_chan_a.gltf") ? 1.5f : 4.5f, 0, 0},
                                  Color::hex(0xc0c0c0));
        w.get<MeshRenderer>(e)->windStrength = 0.6f;
    }
    w.settings().wind = {8.0f, 0.0f, 0.0f};
    struct PoolOff {
        ~PoolOff() {
            gfx().renderer.set_geometry_pool(false);
            gfx().renderer.clear_asset_cache();
        }
    } const off;
    ErrorLog log;
    g.renderer.clear_asset_cache();
    g.renderer.set_geometry_pool(false);
    g.render(w);
    const Image own = g.render(w);
    g.renderer.set_geometry_pool(true);
    g.render(w);
    const Image shared = g.render(w);
    CHECK(g.renderer.geometry_pool_stats().meshes == 2);
    CHECK(g.renderer.stats().materialFallbacks.empty());
    CHECK(log.messages().empty());
    CHECK(diff_images(own, shared, 0.0f).maxError == 0.0);
}

TEST_CASE("materials: a mesh without a declared channel is drawn magenta and reported once, naming material, mesh and "
          "channel") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    write_channel_quad("assets/plain_quad.gltf", false);
    World w;
    add_camera(w, {0, 0, 4}, {0, 0, 0});
    add_material_mesh(w, "assets/plain_quad.gltf", "materials/chan.material.json", {-2, 0, 0}, Color::white(),
                      {1, 1, 1});
    add_material_mesh(w, "cube", "materials/chan.material.json", {2, 0, 0}, Color::white(), {1, 1, 1});
    ErrorLog log;
    const Image img = g.render(w);
    g.render(w);
    CHECK(log.count("materials/chan.material.json") == 2);  // one per mesh, not one per frame
    CHECK(log.count("TEXCOORD_1") == 2);
    CHECK(log.count("assets/plain_quad.gltf") == 1);
    REQUIRE(g.renderer.stats().materialFallbacks.size() == 1);
    CHECK(g.renderer.stats().materialFallbacks[0] == "materials/chan.material.json");
    CHECK(near_color(img.pixel(160 - 78, 90), 1, 0, 1, 0.3f));  // the quad's centre, magenta
}

TEST_CASE("materials: a glTF reloaded with the declared channel leaves the report and draws normally") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    write_channel_quad("assets/reload_quad.gltf", false);
    World w;
    add_camera(w, {0, 0, 4}, {0, 0, 0});
    add_material_mesh(w, "assets/reload_quad.gltf", "materials/chan.material.json", {0, 0, 0}, Color::white(),
                      {1, 1, 1});
    auto reported = [&] {
        int n = 0;
        const Json report = g.renderer.asset_report();
        for (const Json& f : report["failures"])
            if (f["kind"] == "material-mesh") ++n;
        return n;
    };
    ErrorLog log;
    const Image before = g.render(w);
    CHECK(near_color(before.pixel(160, 90), 1, 0, 1, 0.3f));
    CHECK(reported() == 1);
    // The file now has the channels; the material itself is not rebuilt.
    write_channel_quad("assets/reload_quad.gltf", true);
    g.renderer.reload_asset("assets/reload_quad.gltf");
    const Image after = g.render(w);
    CHECK(reported() == 0);
    CHECK(g.renderer.stats().materialFallbacks.empty());
    CHECK(near_color(after.pixel(160 - 40, 90), 1, 0, 0, 0.3f));
    CHECK(near_color(after.pixel(160 + 40, 90), 0, 0, 1, 0.3f));
    // Reloaded again without them: reported again, once.
    write_channel_quad("assets/reload_quad.gltf", false);
    g.renderer.reload_asset("assets/reload_quad.gltf");
    g.render(w);
    g.render(w);
    CHECK(reported() == 1);
}

// ---- full shaders (mode "full": the file is the whole vertex and fragment stage; docs/shaders/SHADERS_FULL.md) ----

TEST_CASE("full shaders: an unlit colour from the fragment stage, drawn with no light and no surface()") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    World w;
    add_camera(w, {0, 0, 4}, {0, 0, 0});
    add_material_mesh(w, "cube", "materials/full_flat.material.json", {0, 0, 0}, Color::white(), {1.5f, 1.5f, 1.5f});
    ErrorLog log;
    const Image img = g.render(w);
    CHECK(log.messages().empty());
    CHECK(g.renderer.stats().materialFallbacks.empty());
    CHECK(g.renderer.stats().materials == 1);
    const Color c = img.pixel(160, 90);
    CAPTURE(c.r);
    CAPTURE(c.g);
    CAPTURE(c.b);
    CHECK(c.g > c.b);  // (0.2, 0.8, 0.4): the order survives any encoding
    CHECK(c.b > c.r);
    // A materialParams override reaches the params block of the full shader.
    World w2;
    add_camera(w2, {0, 0, 4}, {0, 0, 0});
    Entity e = add_material_mesh(w2, "cube", "materials/full_flat.material.json", {0, 0, 0}, Color::white(),
                                 {1.5f, 1.5f, 1.5f});
    w2.get<MeshRenderer>(e)->materialParams = tint_params(1, 0, 0);
    CHECK(near_color(g.render(w2).pixel(160, 90), 1, 0, 0, 0.12f));
}

TEST_CASE("full shaders: two passes draw in order, the outline from the back faces pushed along the normals") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    World w;
    add_camera(w, {0, 0, 4}, {0, 0, 0});
    Entity e = add_material_mesh(w, "sphere", "materials/full_outline.material.json", {0, 0, 0}, Color::white(),
                                 {1.5f, 1.5f, 1.5f});
    w.get<MeshRenderer>(e)->materialParams = Json::object({{"outlineWidth", 0.2}});
    ErrorLog log;
    const Image img = g.render(w);
    CHECK(log.messages().empty());
    CHECK(g.renderer.stats().materialFallbacks.empty());
    CHECK(near_color(img.pixel(160, 90), 0.1f, 0.7f, 0.2f, 0.25f));  // the body pass, in the middle
    int firstRed = -1, firstBody = -1, red = 0;
    for (int x = 0; x < img.width; ++x) {
        const Color c = img.pixel(x, 90);
        const bool isRed = c.r > 0.8f && c.g < 0.25f && c.b < 0.25f;
        if (isRed) ++red;
        if (isRed && firstRed < 0) firstRed = x;
        if (c.g > 0.5f && c.r < 0.4f && firstBody < 0) firstBody = x;
    }
    CHECK(red >= 4);  // a ring of the outline pass around the body
    CHECK(firstRed >= 0);
    CHECK(firstRed < firstBody);  // the ring is outside the body
}

TEST_CASE("full shaders: stats.triangles and drawCalls count each pass of a part, not the part once") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    auto frame = [&](const char* material) {
        World w;
        add_camera(w, {0, 0, 4}, {0, 0, 0});
        if (material)
            add_material_mesh(w, "sphere", material, {0, 0, 0}, Color::white(), {1.5f, 1.5f, 1.5f});
        else
            add_mesh(w, "sphere", {0, 0, 0}, Color::white(), {1.5f, 1.5f, 1.5f});
        g.render(w);
        return g.renderer.stats();
    };
    const RenderStats plain = frame(nullptr);
    const RenderStats flat = frame("materials/full_flat.material.json");        // one pass
    const RenderStats outline = frame("materials/full_outline.material.json");  // two passes
    REQUIRE(plain.triangles > 0);
    CHECK(flat.triangles == plain.triangles);
    CHECK(outline.triangles == 2 * plain.triangles);
    CHECK(outline.drawCalls == flat.drawCalls + 1);
    CHECK(outline.meshes == 1);  // one entity, one batch: the passes are not more instances
    CHECK(outline.meshBatches == 1);
}

TEST_CASE("full shaders: a pass without the depth test shows the mesh through what hides it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    auto frame = [&](const char* material) {
        World w;
        add_camera(w, {0, 0, 6}, {0, 0, 0});
        add_mesh(w, "cube", {0, 0, 2}, Color::hex(0x808080), {3, 3, 0.5f});  // the wall, in front
        add_material_mesh(w, "cube", material, {0, 0, -1}, Color::white(), {1, 1, 1});
        return g.render(w);
    };
    ErrorLog log;
    const Image xray = frame("materials/full_xray.material.json");
    const Image flat = frame("materials/full_flat.material.json");
    CHECK(log.messages().empty());
    CHECK(near_color(xray.pixel(160, 90), 1, 1, 0, 0.12f));  // the xray pass over the wall
    CHECK_FALSE(near_color(flat.pixel(160, 90), 1, 1, 0, 0.3f));
}

TEST_CASE("full shaders: an own light loop over fa_light_count() lights, adding up") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    auto frame = [&](int lights) {
        World w;
        add_camera(w, {0, 0, 4}, {0, 0, 0});
        w.settings().ambientLight = Color{0.1f, 0.1f, 0.1f, 1};
        for (int i = 0; i < lights; ++i)
            w.get<Light>(add_light(w, LightType::Directional, {0, 5, 0}, {-20.0f - 5 * i, 20, 0}, 0.4f))->castShadows =
                false;
        add_material_mesh(w, "sphere", "materials/full_lights.material.json", {0, 0, 0}, Color::white(),
                          {2.0f, 2.0f, 2.0f});
        return g.render(w).pixel(160, 90);
    };
    ErrorLog log;
    const Color none = frame(0), one = frame(1), two = frame(2);
    CHECK(log.messages().empty());
    CAPTURE(none.g);
    CAPTURE(one.g);
    CAPTURE(two.g);
    CHECK(one.g > none.g + 0.03f);
    CHECK(two.g > one.g + 0.03f);
}

TEST_CASE("full shaders: a declared vertex channel is read, a mesh without it is drawn magenta and reported once") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    write_channel_quad("assets/full_quad.gltf", true);
    write_channel_quad("assets/full_plain.gltf", false);
    World w;
    add_camera(w, {0, 0, 4}, {0, 0, 0});
    add_material_mesh(w, "assets/full_quad.gltf", "materials/full_chan.material.json", {-2.5f, 0, 0}, Color::white(),
                      {1, 1, 1});
    add_material_mesh(w, "assets/full_plain.gltf", "materials/full_chan.material.json", {2.5f, 0, 0}, Color::white(),
                      {1, 1, 1});
    ErrorLog log;
    const Image img = g.render(w);
    g.render(w);
    CHECK(
        near_color(img.pixel(160 - 98 - 30, 90), 1, 0, 0, 0.3f));  // color1 * (uv1.x * 2): red on the left of the quad
    CHECK(near_color(img.pixel(160 + 98, 90), 1, 0, 1, 0.3f));     // the mesh without the channels: magenta
    CHECK(log.count("assets/full_plain.gltf") == 1);
    CHECK(log.count("TEXCOORD_1") == 1);
    REQUIRE(g.renderer.stats().materialFallbacks.size() == 1);
    CHECK(g.renderer.stats().materialFallbacks[0] == "materials/full_chan.material.json");
}

TEST_CASE("full shaders: per-instance params and a texture read in both stages, one batch, an own shadow program") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    World w;
    add_stage(w);
    const double col[3][3] = {{1, 0, 0}, {0, 1, 0}, {0, 0, 1}};
    for (int i = 0; i < 3; ++i) {
        Entity e = add_material_mesh(w, "cube", "materials/full_inst.material.json", {(i - 1) * 2.2f, 0, 0},
                                     Color::white(), {1, 1, 1});
        w.get<MeshRenderer>(e)->materialParams = tint_params(col[i][0], col[i][1], col[i][2]);
    }
    ErrorLog log;
    const Image img = g.render(w);
    CHECK(log.messages().empty());
    CHECK(g.renderer.stats().materialFallbacks.empty());
    CHECK(g.renderer.stats().meshBatches == 2);  // the three cubes in one batch, and the ground
    CHECK(near_color(img.pixel(80, 90), 1, 0, 0, 0.3f));
    CHECK(near_color(img.pixel(160, 90), 0, 1, 0, 0.3f));
    CHECK(near_color(img.pixel(240, 90), 0, 0, 1, 0.3f));
}

TEST_CASE(
    "full shaders: a skinned glTF draws with the skinned program of every pass, instanced params after the joints") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    std::ifstream in(std::string(FA_REPO_ROOT) + "/engine/render/tests/data/skinned_two_bone.gltf", std::ios::binary);
    std::string text((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    REQUIRE(fs::write_text("assets/rig_full.gltf", text).ok());
    auto frame = [&](const char* material, double r, double gr) {
        World w;
        add_camera(w, {0.5f, 1.2f, 4}, {0.5f, 1.0f, 0});
        w.get<Light>(add_light(w, LightType::Directional, {0, 5, 0}, {-40, 25, 0}, 1.0f))->castShadows = true;
        add_mesh(w, "plane", {0, -0.01f, 0}, Color::hex(0x909090), {8, 1, 8});
        Entity rig = make(w, "rig");
        auto& mr = w.add<MeshRenderer>(rig);
        mr.mesh = "assets/rig_full.gltf";
        mr.material = material;
        mr.materialParams = tint_params(r, gr, 0.0);
        w.add<Animator>(rig).clip = "Bend";
        update_animators(w, 0.0f);
        update_animators(w, 0.5f);
        return g.render(w);
    };
    ErrorLog log;
    const Image red = frame("materials/full_inst.material.json", 1, 0);
    const Image green = frame("materials/full_inst.material.json", 0, 1);
    frame("materials/full_outline.material.json", 1, 0);  // two passes, both skinned
    CHECK(log.messages().empty());
    CHECK(g.renderer.stats().materialFallbacks.empty());
    CHECK(diff_images(red, green, 4.0f / 255.0f).meanError > 0.002);
}

TEST_CASE("full shaders: hot reload swaps the shader, keeps the last good one on a broken edit and recovers") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    const std::string dialect = g.renderer.shader_dialect();
    REQUIRE(fs::write_text(
                "materials/hotfull.material.json",
                R"({"format": "factoria.material/1", "mode": "full", "shader": "shaders/hotfull.txt", "prepass": false,
                    "params": {"tint": {"type": "color", "default": [0.2, 0.8, 0.4, 1.0], "doc": "Colour."}}})")
                .ok());
    g.renderer.set_shader_compiler([dialect](const std::string&, const std::string&) -> Result<Json> {
        auto text = fs::read_text("shaders/hotfull.txt");
        if (!text.ok()) return text.error();
        if (*text == "broken")
            return make_error("shaders/hotfull.txt:2:1: error: 'broken' : undeclared identifier", "Write flat or alt.");
        return load_json_file("materials/full_" + *text + ".material.json." + dialect + ".shader");
    });
    auto frame = [&]() {
        World w;
        add_camera(w, {0, 0, 4}, {0, 0, 0});
        add_material_mesh(w, "cube", "materials/hotfull.material.json", {0, 0, 0}, Color::white(), {1.5f, 1.5f, 1.5f});
        return g.render(w);
    };
    ErrorLog log;
    REQUIRE(fs::write_text("shaders/hotfull.txt", "flat").ok());
    const Image flat = frame();
    REQUIRE(fs::write_text("shaders/hotfull.txt", "alt").ok());
    g.renderer.reload_asset("shaders/hotfull.txt");
    const Image alt = frame();
    CHECK(diff_images(flat, alt, 4.0f / 255.0f).meanError > 0.003);
    CHECK(alt.pixel(160, 90).r > alt.pixel(160, 90).b);  // flat: (0.2, 0.8, 0.4), alt: (0.4, 0.8, 0.2)
    CHECK(flat.pixel(160, 90).b > flat.pixel(160, 90).r);
    CHECK(log.messages().empty());

    REQUIRE(fs::write_text("shaders/hotfull.txt", "broken").ok());
    g.renderer.reload_asset("shaders/hotfull.txt");
    const Image kept = frame();
    frame();
    CHECK(diff_images(alt, kept, 0.0f).maxError == 0.0);
    CHECK(log.count("shaders/hotfull.txt:2:1") == 1);
    CHECK(g.renderer.stats().materialFallbacks.empty());

    REQUIRE(fs::write_text("shaders/hotfull.txt", "flat").ok());
    g.renderer.reload_asset("shaders/hotfull.txt");
    CHECK(diff_images(flat, frame(), 0.0f).maxError == 0.0);
}

// M75.1: only the engine's own program (its mesh_lod variant) and a clip material (the discard it has) dither; any other custom
// material switches its levels at once.
TEST_CASE("materials: a LOD cross-fade dithers a clip material and the engine's program, and a custom material that is "
          "not clip switches at once") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    auto fading_draws = [&](const char* material) {
        World w;
        add_camera(w, {0, 0, 10}, {0, 0, 0});
        Entity e = add_mesh(w, "cube", {0, 0, 0}, Color::hex(0xe0e0e0));
        auto* mr = w.get<MeshRenderer>(e);
        mr->material = material;
        mr->lods = Json::array({Json{{"mesh", "sphere"}, {"distance", 30.0}}});
        mr->lodCrossFade = 0.5f;
        g.render(w, 0.125f);  // settled at the cube; both levels load
        g.render(w, 0.125f);
        w.get<Transform>(e)->position = {0, 0, -30};
        g.render(w, 0.125f);  // the sphere is picked: a fade starts when the material can dither
        const RenderStats st = g.renderer.stats();
        return std::make_pair(st.lodCrossFades, st.meshes);
    };
    ErrorLog log;
    CHECK(fading_draws("") == std::make_pair(2, 2));                                // the engine's mesh_lod program
    CHECK(fading_draws("materials/cutout.material.json") == std::make_pair(2, 2));  // the clip program's own discard
    CHECK(fading_draws("materials/glow.material.json") ==
          std::make_pair(0, 1));  // no dither in its program: a hard switch
    CHECK(log.messages().empty());
}

TEST_CASE("rt sun: the shadow-casting sun, else the brightest directional light, whatever the order of the lights") {
    using fa::render::LightData;
    const auto make = [](int rank, float brightness) {
        LightData l;
        l.rank = rank;
        l.color = Vec4{brightness, brightness * 0.5f, 0.0f, 0.0f};
        return l;
    };
    std::vector<LightData> lights;
    CHECK(fa::render::pick_rt_sun(lights) == nullptr);
    lights.push_back(make(2, 50.0f));  // a point light is never the sun
    CHECK(fa::render::pick_rt_sun(lights) == nullptr);
    lights.push_back(make(1, 2.0f));
    lights.push_back(make(1, 5.0f));  // not the first one: the brightest
    lights.push_back(make(1, 5.0f));
    const LightData* sun = fa::render::pick_rt_sun(lights);
    REQUIRE(sun != nullptr);
    CHECK(sun == &lights[2]);  // the first of the two equal ones
    // The caster that gives light is the sun, even when another directional light is brighter.
    lights.push_back(make(0, 1.0f));
    CHECK(fa::render::pick_rt_sun(lights) == &lights[4]);
    // A caster that gives no light is not the sun: the brightest of the others is.
    lights[4].color = Vec4{0.0f, 0.0f, 0.0f, 0.0f};
    CHECK(fa::render::pick_rt_sun(lights) == &lights[2]);
    lights[2].color = Vec4{std::nanf(""), 0.0f, 0.0f, 0.0f};  // a NaN colour counts as dark
    CHECK(fa::render::pick_rt_sun(lights) == &lights[3]);
}

TEST_CASE("3D GPU skinning: a baked clip frame draws the pixels of the live palette at that time") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    install_data_file("skinned_two_bone.gltf", "assets/rig.gltf");
    struct Scope {
        Renderer& r;
        ~Scope() { RendererTestAccess::submit_baked(r, {}, {}); }
    } scope{g.renderer};
    auto sk = load_skeleton("assets/rig.gltf");
    REQUIRE(sk.ok());
    auto baked = bake_named_clip(**sk, "Bend", 30, true);
    REQUIRE(baked.ok());
    const BakedClip& clip = **baked;
    // The live character (an Animator that is seeked to the time of each frame, a fresh world each time) and the baked one (the same model as a
    // Crowd entity with no Animator, one agent).
    World crowd;
    setup_rig_scene(crowd);
    const Entity model = make(crowd, "rig", {0, 0, 0});
    crowd.add<MeshRenderer>(model).mesh = "assets/rig.gltf";
    Image lastBaked;
    for (const float phase : {0.2f, 0.55f, 0.9f, 0.55f}) {
        CAPTURE(phase);
        const int frame = clip.frame_at_phase(phase);
        World live;  // a fresh world per frame: the renderer keeps what it gathered of a world while its entities stay
        setup_rig_scene(live);
        const Entity rig = add_rig(live, {0, 0, 0}, "Bend");
        update_animators(live, 0.0f);  // the first step starts the clip (at 0)
        Animator& a = *live.get<Animator>(rig);
        a.speed = 0.0f;
        a.time = clip.frame_time(frame);
        update_animators(live, 0.0f);
        RendererTestAccess::submit_baked(g.renderer, {},
                                         {});  // a submission stays until replaced: the live world has no crowd
        const Image want = g.render(live);
        CrowdInstance agent;
        agent.crowd = model;
        agent.clipTime = phase;
        agent.tier = std::uint8_t(CrowdTier::Baked);
        RendererTestAccess::submit_baked(g.renderer, {{model, {*baked}}}, {agent});
        clear_recent_logs();
        const Image got = g.render(crowd);
        CHECK(error_count() == 0);
        CHECK(RendererTestAccess::baked_probe(g.renderer).items == 1);
        CHECK(diff_images(want, got, 2.0f / 255.0f).meanError < 1e-4);
        if (phase < 0.5f) lastBaked = got;
    }
    // The baked frames are poses, not the bind pose: the same model with no baked binding is drawn straight, and it differs.
    RendererTestAccess::submit_baked(g.renderer, {}, {});
    World bind;
    setup_rig_scene(bind);
    const Entity bm = make(bind, "rig", {0, 0, 0});
    bind.add<MeshRenderer>(bm).mesh = "assets/rig.gltf";
    const Image rest = g.render(bind);
    CHECK(diff_images(rest, lastBaked, 4.0f / 255.0f).meanError > 0.0005);
}
