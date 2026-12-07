// M80.4: the retro 3D look of the meshes (docs/rendering/RENDERING_RETRO3D.md): vertex snapping, affine texture mapping, nearest
// filtering, the colour depth with its dither, and the linear draw-distance fog. Every effect has a golden of a small textured, lit and
// fogged scene; the tests also check that an effect that is off changes nothing, that a MeshRenderer value beats the scene's default
// and that two meshes with different overrides never share a draw.
#include "test_util.h"

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <filesystem>
#include <iterator>
#include <string>
#include <vector>

#include "fa/core/image.h"
#include "fa/scene/foliage.h"
#include "fa/scene/impostor.h"
#include "fa/scene/retro3d.h"
#include "fa/scene/terrain.h"

using namespace fa;
using namespace fa::test;

namespace {

void add_camera(World& w, Vec3 pos, Vec3 lookAt) {
    Entity cam = make(w, "cam", pos);
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 60;
    const Vec3 f = normalize(lookAt - pos);
    w.get<Transform>(cam)->rotation = {degrees(std::asin(f.y)), degrees(std::atan2(-f.x, -f.z)), 0};
}

Entity add_mesh(World& w, const char* mesh, Vec3 pos, Color color, Vec3 scale = {1, 1, 1}) {
    Entity e = make(w, mesh, pos);
    w.get<Transform>(e)->scale = scale;
    auto& m = w.add<MeshRenderer>(e);
    m.mesh = mesh;
    m.color = color;
    return e;
}

// A 4 x 4 texture of big flat cells in a diagonal pattern of four mid-bright colours: nearest and linear sampling of it differ over a whole texel
// (a cell is tens of pixels wide on screen), and no line or edge is thinner than a few pixels, so the backends agree on the picture.
void write_texture(const char* path) {
    static const std::uint8_t kPalette[4][3] = {{210, 120, 90}, {90, 170, 200}, {200, 190, 100}, {120, 190, 120}};
    Image img;
    img.width = img.height = 4;
    img.rgba.resize(4 * 4 * 4);
    for (int y = 0; y < 4; ++y)
        for (int x = 0; x < 4; ++x) {
            std::uint8_t* p = &img.rgba[(std::size_t(y) * 4 + std::size_t(x)) * 4];
            const std::uint8_t* c = kPalette[(x + 2 * y + (y & 1)) & 3];
            p[0] = c[0];
            p[1] = c[1];
            p[2] = c[2];
            p[3] = 255;
        }
    REQUIRE(save_png(img, path).ok());
}

struct Scene {
    World w;
    Entity ground, cube, ball, cube2;
};

// A textured ground seen from above at about 33 degrees (never grazing), three big lit meshes, the sun, an ambient light and a light
// exponential fog. The cells of the texture and the meshes are large on the 320 x 180 picture, so a pixel that flips between two
// backends is an edge pixel, not a region.
void build(Scene& s, const char* texture) {
    World& w = s.w;
    add_camera(w, {0, 4.5f, 7.0f}, {0, 0, -1});
    w.settings().ambientLight = Color{0.2f, 0.2f, 0.25f, 1};
    w.settings().fogColor = Color::hex(0x90a0b8);
    w.settings().fogDensity = 0.015f;
    s.ground = add_mesh(w, "plane", {0, -0.5f, -2}, Color::white(), {16, 1, 20});
    s.cube = add_mesh(w, "cube", {-2.8f, 0.5f, 0.5f}, Color::white(), {2, 2, 2});
    w.get<Transform>(s.cube)->rotation = {0, 28, 0};
    s.ball = add_mesh(w, "sphere", {0.6f, 0.7f, 0.5f}, Color::hex(0xe0e0e0), {2.4f, 2.4f, 2.4f});
    s.cube2 = add_mesh(w, "cube", {3.4f, 0.5f, -3}, Color::white(), {2, 2, 2});
    w.get<Transform>(s.cube2)->rotation = {0, 35, 0};
    w.get<MeshRenderer>(s.ground)->texture = texture;
    w.get<MeshRenderer>(s.ground)->uvScale = {1, 1};
    w.get<MeshRenderer>(s.cube)->texture = texture;
    w.get<MeshRenderer>(s.cube2)->texture = texture;
    Entity sun = make(w, "sun", {0, 5, 0});
    w.get<Transform>(sun)->rotation = {-50, 30, 0};
    auto& l = w.add<Light>(sun);
    l.type = LightType::Directional;
    l.intensity = 1.0f;
}

double mean_difference(const Image& a, const Image& b) {
    REQUIRE(a.rgba.size() == b.rgba.size());
    double sum = 0;
    for (std::size_t i = 0; i < a.rgba.size(); ++i) sum += std::abs(int(a.rgba[i]) - int(b.rgba[i]));
    return sum / double(a.rgba.size());
}

// The distinct values of the colour channels in the rows from `y0` down (the ground covers them: no sky gradient, which no mesh quantises).
std::size_t distinct_channel_values(const Image& img, int y0 = 150) {
    bool seen[256] = {};
    for (std::size_t i = std::size_t(y0) * std::size_t(img.width) * 4; i < img.rgba.size(); i += 4)
        for (int c = 0; c < 3; ++c) seen[img.rgba[i + std::size_t(c)]] = true;
    return std::size_t(std::count(std::begin(seen), std::end(seen), true));
}

}  // namespace

TEST_CASE("retro3d: a scene that sets nothing renders as one with every field at its default") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    write_texture("assets/retro_tex.png");
    Scene a, b;
    build(a, "assets/retro_tex.png");
    build(b, "assets/retro_tex.png");
    // The same values spelled out: inherit everywhere, the scene's defaults off.
    for (Entity e : {b.ground, b.cube, b.ball, b.cube2}) {
        auto* m = b.w.get<MeshRenderer>(e);
        m->vertexSnap = -1;
        m->colorDepth = -1;
        m->affine = Retro3dToggle::Inherit;
        m->filter = MeshFilter::Inherit;
        m->colorDither = Retro3dToggle::Inherit;
    }
    b.w.settings().retro3dVertexSnap = 0;
    b.w.settings().fogMode = FogMode::Exp2;
    const Image ia = g.render(a.w);
    const Image ib = g.render(b.w);
    CHECK(ia.rgba == ib.rgba);
}

TEST_CASE("retro3d: vertex snapping moves the vertices to a pixel grid") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    write_texture("assets/retro_tex.png");
    Scene base, snap;
    build(base, "assets/retro_tex.png");
    build(snap, "assets/retro_tex.png");
    snap.w.settings().retro3dVertexSnap = 30;
    const Image ib = g.render(base.w);
    const Image is = g.render(snap.w);
    CHECK(mean_difference(ib, is) > 0.3);
    expect_golden_edges(is, "retro3d_vertex_snap");
}

TEST_CASE("retro3d: a MeshRenderer vertexSnap of 0 turns the scene's snap off for that mesh") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    write_texture("assets/retro_tex.png");
    Scene base, snap;
    build(base, "assets/retro_tex.png");
    build(snap, "assets/retro_tex.png");
    snap.w.settings().retro3dVertexSnap = 40;
    for (Entity e : {snap.ground, snap.cube, snap.ball, snap.cube2}) snap.w.get<MeshRenderer>(e)->vertexSnap = 0;
    CHECK(g.render(base.w).rgba == g.render(snap.w).rgba);
}

TEST_CASE("retro3d: affine texture mapping bends the texture of a polygon seen at an angle") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    write_texture("assets/retro_tex.png");
    Scene base, aff;
    build(base, "assets/retro_tex.png");
    build(aff, "assets/retro_tex.png");
    aff.w.settings().retro3dAffine = true;
    const Image ib = g.render(base.w);
    const Image ia = g.render(aff.w);
    CHECK(mean_difference(ib, ia) > 0.5);
    expect_golden_edges(ia, "retro3d_affine");
}

TEST_CASE("retro3d: nearest filtering samples the texture without smoothing") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    write_texture("assets/retro_tex.png");
    Scene base, near;
    build(base, "assets/retro_tex.png");
    build(near, "assets/retro_tex.png");
    near.w.settings().retro3dFilter = SceneFilter::Nearest;
    const Image ib = g.render(base.w);
    const Image in = g.render(near.w);
    CHECK(mean_difference(ib, in) > 0.5);
    expect_golden_edges(in, "retro3d_nearest");
    // The same look from the MeshRenderers alone.
    Scene perMesh;
    build(perMesh, "assets/retro_tex.png");
    for (Entity e : {perMesh.ground, perMesh.cube, perMesh.ball, perMesh.cube2})
        perMesh.w.get<MeshRenderer>(e)->filter = MeshFilter::Nearest;
    CHECK(g.render(perMesh.w).rgba == in.rgba);
}

TEST_CASE("retro3d: the colour depth quantises the lit colour, the dither breaks the bands") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    write_texture("assets/retro_tex.png");
    Scene base, depth, dither;
    build(base, "assets/retro_tex.png");
    build(depth, "assets/retro_tex.png");
    build(dither, "assets/retro_tex.png");
    depth.w.settings().retro3dColorDepth = 3;
    dither.w.settings().retro3dColorDepth = 3;
    dither.w.settings().retro3dColorDither = true;
    const Image ib = g.render(base.w);
    const Image id = g.render(depth.w);
    const Image idd = g.render(dither.w);
    CHECK(distinct_channel_values(ib) > 30);
    CHECK(distinct_channel_values(id) <= 8);  // 3 bits: 8 levels a channel
    CHECK(distinct_channel_values(idd) <= 8);
    CHECK(mean_difference(id, idd) > 0.5);
    // The golden is an untextured scene: the colour is a smooth gradient (light, fog), so a band edge moves by float noise only, never by
    // the filtering of a texture, which differs between backends. The edges between the bands are contours: the edge limits.
    Scene flat;
    build(flat, "");
    for (Entity e : {flat.ground, flat.cube, flat.cube2})
        flat.w.get<MeshRenderer>(e)->color = Color::hex(0x7a8a9a);  // not white: no clipping
    flat.w.settings().retro3dColorDepth = 3;
    expect_golden_edges(g.render(flat.w), "retro3d_color_depth");
}

TEST_CASE("retro3d: the colour depth is quantised on the sRGB colour of a linear scene too") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    write_texture("assets/retro_tex.png");
    Scene lin;
    build(lin, "assets/retro_tex.png");
    lin.w.settings().colorSpace = ColorSpace::Linear;
    lin.w.settings().retro3dColorDepth = 3;
    CHECK(distinct_channel_values(g.render(lin.w)) <=
          24);  // 8 levels, each re-encoded at the end of the frame (a step of 1 either way)
}

TEST_CASE("retro3d: a MeshRenderer colorDepth of 0 beats the scene's default") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    write_texture("assets/retro_tex.png");
    Scene base, over;
    build(base, "assets/retro_tex.png");
    build(over, "assets/retro_tex.png");
    over.w.settings().retro3dColorDepth = 2;
    for (Entity e : {over.ground, over.cube, over.ball, over.cube2}) over.w.get<MeshRenderer>(e)->colorDepth = 0;
    CHECK(g.render(base.w).rgba == g.render(over.w).rgba);
}

TEST_CASE("retro3d: linear fog ramps from fogStart to fogEnd") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    write_texture("assets/retro_tex.png");
    Scene expo, lin;
    build(expo, "assets/retro_tex.png");
    build(lin, "assets/retro_tex.png");
    lin.w.settings().fogMode = FogMode::Linear;
    lin.w.settings().fogStart = 6.0f;
    lin.w.settings().fogEnd = 22.0f;
    const Image ie = g.render(expo.w);
    const Image il = g.render(lin.w);
    CHECK(mean_difference(ie, il) > 0.5);
    expect_golden(il, "retro3d_linear_fog", 0.004);
    // An end that is not above the start switches the fog off: the picture is the unfogged one.
    Scene none, off;
    build(none, "assets/retro_tex.png");
    build(off, "assets/retro_tex.png");
    none.w.settings().fogDensity = 0.0f;
    off.w.settings().fogMode = FogMode::Linear;
    off.w.settings().fogStart = 10.0f;
    off.w.settings().fogEnd = 10.0f;
    CHECK(g.render(none.w).rgba == g.render(off.w).rgba);
}

TEST_CASE("retro3d: every effect at once") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    write_texture("assets/retro_tex.png");
    Scene all;
    build(all, "assets/retro_tex.png");
    SceneSettings& ss = all.w.settings();
    ss.retro3dVertexSnap = 90;
    ss.retro3dAffine = true;
    ss.retro3dFilter = SceneFilter::Nearest;
    ss.retro3dColorDepth = 5;
    ss.retro3dColorDither =
        false;  // the dither is anchored to the pixels of the render target: its pattern is not part of a golden
    ss.fogMode = FogMode::Linear;
    ss.fogStart = 4.0f;
    ss.fogEnd = 26.0f;
    expect_golden_edges(g.render(all.w), "retro3d_all");
}

TEST_CASE("retro3d: meshes whose overrides differ do not share a draw") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    write_texture("assets/retro_tex.png");
    Scene same, mixed;
    for (Scene* s : {&same, &mixed}) {
        add_camera(s->w, {0, 2, 7}, {0, 0.5f, 0});
        for (int i = 0; i < 4; ++i) {
            Entity e = add_mesh(s->w, "cube", {-3.0f + 2.0f * float(i), 0.5f, 0}, Color::white());
            s->w.get<MeshRenderer>(e)->texture = "assets/retro_tex.png";
            if (s == &mixed && i % 2 == 1) s->w.get<MeshRenderer>(e)->filter = MeshFilter::Nearest;
        }
    }
    g.render(same.w);
    const auto sameCalls = g.renderer.stats().drawCalls;
    g.render(mixed.w);
    const auto mixedCalls = g.renderer.stats().drawCalls;
    CHECK(mixedCalls > sameCalls);
}

TEST_CASE("retro3d: the override key is zero for a MeshRenderer that overrides nothing") {
    MeshRenderer m;
    CHECK(retro3d_override_key(m) == 0);
    MeshRenderer a = m, b = m;
    a.vertexSnap = 0;  // off is an override too
    b.colorDepth = 5;
    CHECK(retro3d_override_key(a) != 0);
    CHECK(retro3d_override_key(b) != 0);
    CHECK(retro3d_override_key(a) != retro3d_override_key(b));
    SceneSettings ss;
    ss.retro3dVertexSnap = 240;
    ss.retro3dFilter = SceneFilter::Nearest;
    Retro3dLook look = resolve_retro3d(m, ss);
    CHECK(look.snap == 240);
    CHECK(look.nearest);
    look = resolve_retro3d(a, ss);
    CHECK(look.snap == 0);
    CHECK(look.nearest);
    m.filter = MeshFilter::Linear;
    CHECK_FALSE(resolve_retro3d(m, ss).nearest);
}

TEST_CASE("retro3d: a custom mesh material still compiles and draws with the retro look on") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    write_texture("assets/retro_tex.png");
    Scene s;
    build(s, "assets/retro_tex.png");
    s.w.settings().retro3dVertexSnap = 180;
    s.w.settings().retro3dColorDepth = 4;
    s.w.settings().retro3dColorDither = true;
    s.w.settings().retro3dAffine = true;
    s.w.get<MeshRenderer>(s.cube)->material = "materials/glow.material.json";
    const Image img = g.render(s.w);
    CHECK(g.renderer.stats().materialFallbacks.empty());
    CHECK(g.renderer.stats().materials == 1);
    // Plain defaults draw the same custom material without a fallback too.
    Scene plain;
    build(plain, "assets/retro_tex.png");
    plain.w.get<MeshRenderer>(plain.cube)->material = "materials/glow.material.json";
    g.render(plain.w);
    CHECK(g.renderer.stats().materialFallbacks.empty());
    CHECK(mean_difference(img, g.render(plain.w)) > 0.5);
}

// ---- The other mesh programs: terrain, foliage, impostor cards and the subsurface pass use the same fragment stage (mesh_common.glsl), so the
// scene's colour depth reaches them. Each case draws one of them with the look on and checks that it draws and that the colour depth is applied.

namespace {

// The distinct values of the colour channels of the whole picture. The tests below use a flat sky (the sky is not quantised: it adds at most
// three values), so a picture the colour depth reached has few values and one it did not has many (the light and the fog are gradients).
std::size_t distinct_values(const Image& img) { return distinct_channel_values(img, 0); }

constexpr std::size_t kSkyValues = 3;  // the flat sky, at most one value a channel

Entity add_flat_sky_camera(World& w, Vec3 pos, float pitchDeg) {
    Entity cam = make(w, "cam", pos);
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 60;
    c.farPlane = 500.0f;
    c.clearColor = Color::hex(0x202830);
    w.settings().skyColor = w.settings().horizonColor = Color::hex(0x202830);
    w.get<Transform>(cam)->rotation = {pitchDeg, 0, 0};
    return cam;
}

void add_retro_sun(World& w) {
    Entity sun = make(w, "sun", {0, 50, 0});
    w.get<Transform>(sun)->rotation = {-55, 30, 0};
    auto& l = w.add<Light>(sun);
    l.type = LightType::Directional;
    l.intensity = 1.4f;
    l.castShadows = false;
    w.settings().ambientLight = Color{0.3f, 0.3f, 0.3f, 1};
}

}  // namespace

TEST_CASE("retro3d: terrain is drawn with the look on, and the colour depth reaches it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    REQUIRE(g.renderer.supports("terrain"));
    constexpr int kSamples = 65;
    GrayImage16 h;
    h.width = h.height = kSamples;
    h.sixteenBit = true;
    h.samples.resize(std::size_t(kSamples) * kSamples);
    for (int r = 0; r < kSamples; ++r)
        for (int c = 0; c < kSamples; ++c) {
            const double dx = (c - 32) / 32.0, dz = (r - 32) / 32.0;
            const double v = 0.15 + 0.5 * std::max(0.0, 1.0 - std::sqrt(dx * dx + dz * dz) * 1.4);
            h.samples[std::size_t(r) * kSamples + std::size_t(c)] = std::uint16_t(std::clamp(v, 0.0, 1.0) * 65535.0);
        }
    const auto png = encode_png_gray16(h);
    const std::string file = fs::path_to_utf8(g.projectDir / "retro_terrain.png");
    REQUIRE(fs::write_bytes(file, png.data(), png.size()).ok());
    auto scene = [&](World& w) {
        add_flat_sky_camera(w, {0, 45, 55}, -30.0f);
        add_retro_sun(w);
        Entity e = make(w, "ground", {0, 0, 0});
        auto& t = w.add<Terrain3D>(e);
        t.heightmap = file;
        t.size = {64.0f, 64.0f};
        t.heightScale = 20.0f;
    };
    World plain, retro;
    scene(plain);
    scene(retro);
    retro.settings().retro3dColorDepth = 3;
    const Image ip = g.render(plain);
    const Image ir = g.render(retro);
    CHECK(g.renderer.stats().terrainTiles > 0);
    CHECK(distinct_values(ip) > 30);
    CHECK(distinct_values(ir) <= 8 + kSkyValues);  // 3 bits: 8 levels a channel
    g.renderer.clear_asset_cache();
}

TEST_CASE("retro3d: foliage is drawn with the look on, and the colour depth reaches it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    REQUIRE(g.renderer.supports("foliage"));
    std::vector<FoliageInstance> in;
    for (int j = 0; j < 6; ++j)
        for (int i = 0; i < 6; ++i) {
            FoliageInstance f;
            f.position = {(float(i) - 2.5f) * 1.6f, 0.0f, -8.0f - float(j) * 1.6f};
            f.scale = 0.7f;
            f.yaw = float(i + j) * 0.7f;
            in.push_back(f);
        }
    const std::string file = fs::path_to_utf8(g.projectDir / "retro_foliage.foliage");
    {
        const auto r = write_foliage(file, in, 1);
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().message));
    }
    auto scene = [&](World& w) {
        add_flat_sky_camera(w, {0, 2, 0}, 0.0f);
        add_retro_sun(w);
        Entity e = make(w, "forest", {0, 0, 0});
        w.add<Foliage>(e).instances = file;
    };
    auto render_loaded = [&](World& w) {
        g.render(w);
        g.renderer.wait_foliage_loaded();
        return g.render(w);
    };
    World plain, retro;
    scene(plain);
    scene(retro);
    retro.settings().retro3dColorDepth = 3;
    retro.settings().retro3dAffine = true;  // the other stages of the look go through the same program: no crash
    retro.settings().retro3dVertexSnap = 180;
    const Image ip = render_loaded(plain);
    const Image ir = render_loaded(retro);
    CHECK(g.renderer.stats().foliageInstances == 36);
    CHECK(distinct_values(ip) > 12);
    CHECK(distinct_values(ir) <= 8 + kSkyValues);
    g.renderer.clear_asset_cache();
}

TEST_CASE("retro3d: an impostor card is drawn with the look on, and the colour depth reaches it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    REQUIRE(g.renderer.supports("impostors"));
    // A 3 x 3 atlas of 16-pixel frames, a disc of one colour in each (transparent around it): the card at 40 m shows one frame.
    constexpr int kViews = 3, kFrame = 16, kSide = kViews * kFrame;
    ImpostorAtlas a;
    a.mode = ImpostorMode::Octahedral;
    a.views = kViews;
    a.frameSize = kFrame;
    a.albedo = "assets/imp/retro.impostor.png";
    a.normal = "assets/imp/retro.impostor.normal.png";
    a.center = {0, 0, 0};
    a.radius = 1.0f;
    Image albedo, normal;
    albedo.width = albedo.height = normal.width = normal.height = kSide;
    albedo.rgba.assign(std::size_t(kSide) * kSide * 4, 0);
    normal.rgba.assign(std::size_t(kSide) * kSide * 4, 0);
    for (int y = 0; y < kSide; ++y)
        for (int x = 0; x < kSide; ++x) {
            const std::size_t at = (std::size_t(y) * kSide + std::size_t(x)) * 4;
            const float fx = float(x % kFrame) + 0.5f - kFrame * 0.5f, fy = float(y % kFrame) + 0.5f - kFrame * 0.5f;
            const bool inside = std::sqrt(fx * fx + fy * fy) < kFrame * 0.45f;
            albedo.rgba[at] = std::uint8_t(60 + 20 * (x / kFrame) + (x % kFrame) * 5);  // a gradient: many values
            albedo.rgba[at + 1] = std::uint8_t(90 + 30 * (y / kFrame) + (y % kFrame) * 4);
            albedo.rgba[at + 2] = 200;
            albedo.rgba[at + 3] = inside ? 255 : 0;
            normal.rgba[at] = 128;
            normal.rgba[at + 1] = 255;
            normal.rgba[at + 2] = 128;
            normal.rgba[at + 3] = 255;
        }
    std::filesystem::create_directories(g.projectDir / "assets" / "imp");
    for (auto [img, path] : {std::pair<const Image*, std::string>{&albedo, a.albedo}, {&normal, a.normal}}) {
        const auto png = encode_png(*img);
        REQUIRE(
            fs::write_bytes(fs::path_to_utf8(g.projectDir / fs::path_from_utf8(path)), png.data(), png.size()).ok());
    }
    const std::string atlas = "assets/imp/retro.impostor.json";
    const std::string text = impostor_to_json(a).dump(2);
    REQUIRE(fs::write_bytes(fs::path_to_utf8(g.projectDir / fs::path_from_utf8(atlas)), text.data(), text.size()).ok());
    auto scene = [&](World& w) {
        add_flat_sky_camera(w, {0, 0, 10}, 0.0f);
        Entity e = make(w, "tree", {0, 0, -30});  // 40 m from the camera: the card
        w.get<Transform>(e)->scale = {6, 6, 6};
        auto& m = w.add<MeshRenderer>(e);
        m.mesh = "cube";
        m.unlit = true;
        m.impostor = atlas;
        m.impostorDistance = 40.0f;
    };
    World plain, retro;
    scene(plain);
    scene(retro);
    retro.settings().retro3dColorDepth = 3;
    const Image ip = g.render(plain);
    CHECK(g.renderer.stats().impostors == 1);
    const Image ir = g.render(retro);
    CHECK(g.renderer.stats().impostors == 1);
    CHECK(distinct_values(ip) > 20);
    CHECK(distinct_values(ir) <= 8 + kSkyValues);
    g.renderer.clear_asset_cache();
}

TEST_CASE("retro3d: the subsurface pass draws with the look on, and does not quantise the colour (as the docs say)") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!g.renderer.supports("subsurface"))
        return;  // the pass needs RGBA16F targets and a sampled depth (docs/RENDERING.md)
    auto scene = [&](World& w) {
        add_flat_sky_camera(w, {0, 0, 4}, 0.0f);
        w.settings().ambientLight = Color{0.04f, 0.04f, 0.05f, 1};
        Entity e = add_mesh(w, "sphere", {0, 0, 0}, Color::hex(0xe8d8c0), {2, 2, 2});
        auto& m = *w.get<MeshRenderer>(e);
        m.roughness = 0.8f;
        m.subsurface = 0.5f;
        m.subsurfaceRadius = 0.3f;
        m.subsurfaceColor = Color{1.0f, 0.5f, 0.3f, 1.0f};
        Entity sun = make(w, "sun", {0, 5, 0});
        w.get<Transform>(sun)->rotation = {0, 90, 0};
        auto& l = w.add<Light>(sun);
        l.type = LightType::Directional;
        l.intensity = 2.0f;
        l.castShadows = false;
    };
    World plain, retro;
    scene(plain);
    scene(retro);
    retro.settings().retro3dColorDepth = 3;
    retro.settings().retro3dVertexSnap = 180;
    retro.settings().retro3dAffine = true;
    const Image ip = g.render(plain);
    CHECK(g.renderer.stats().subsurfaceDraws >= 1);
    const Image ir = g.render(retro);
    CHECK(g.renderer.stats().subsurfaceDraws >= 1);  // the pass ran with the look on
    CHECK(distinct_values(ip) > 30);
    // docs/rendering/RENDERING_RETRO3D.md, "Subsurface meshes": the scatter is added over the colour after the main pass, so the colour depth
    // does not reach a mesh the pass scatters. A mesh that does not scatter (subsurface 0) is quantised as any other.
    CHECK(distinct_values(ir) > 8 + kSkyValues);
    retro.get<MeshRenderer>(retro.find("sphere"))->subsurface = 0.0f;
    CHECK(distinct_values(g.render(retro)) <= 8 + kSkyValues);
}
