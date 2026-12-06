// M80.4: the retro 3D look of the meshes (docs/rendering/RENDERING_RETRO3D.md): vertex snapping, affine texture mapping, nearest
// filtering, the colour depth with its dither, and the linear draw-distance fog. Every effect has a golden of a small textured, lit and
// fogged scene; the tests also check that an effect that is off changes nothing, that a MeshRenderer value beats the scene's default
// and that two meshes with different overrides never share a draw.
#include "test_util.h"

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <iterator>
#include <string>

#include "fa/scene/retro3d.h"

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
