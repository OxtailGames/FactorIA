// Renderer::set_geometry_pool: the static meshes drawn from the shared buffers look as they do from their own.

#include <doctest.h>

#include <algorithm>
#include <cstdint>
#include <cstring>
#include <filesystem>
#include <string>
#include <vector>

#include "fa/core/image_float.h"
#include "fa/render/lightmap_geometry.h"
#include "fa/scene/lightmap_manifest.h"
#include "fa/scene/lightmap_uv.h"
#include "render_internal.h"
#include "renderer_test_access.h"
#include "test_util.h"

using namespace fa;
using namespace fa::test;

namespace {

constexpr const char* kTwoSides = "assets/pool_two_sides.gltf";
constexpr const char* kBaked = "assets/pool_uv1.gltf";
constexpr const char* kHoles = "assets/pool_holes.png";

std::string base64(const std::vector<std::uint8_t>& bytes) {
    static const char* const t = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
    std::string out;
    for (std::size_t i = 0; i < bytes.size(); i += 3) {
        const std::uint32_t n = (std::uint32_t(bytes[i]) << 16) |
                                (i + 1 < bytes.size() ? std::uint32_t(bytes[i + 1]) << 8 : 0u) |
                                (i + 2 < bytes.size() ? std::uint32_t(bytes[i + 2]) : 0u);
        out += t[(n >> 18) & 63];
        out += t[(n >> 12) & 63];
        out += i + 1 < bytes.size() ? t[(n >> 6) & 63] : '=';
        out += i + 2 < bytes.size() ? t[n & 63] : '=';
    }
    return out;
}

// A 1 x 1 quad facing +Z at x = `at`: positions, one uv set and six 16-bit indices (92 bytes, appended to `bytes`).
void append_quad(std::vector<std::uint8_t>& bytes, float at) {
    const float pos[12] = {at - 0.5f, -0.5f, 0, at + 0.5f, -0.5f, 0, at + 0.5f, 0.5f, 0, at - 0.5f, 0.5f, 0};
    const float uv[8] = {0, 0, 1, 0, 1, 1, 0, 1};
    const std::uint16_t ix[6] = {0, 1, 2, 0, 2, 3};
    const std::size_t base = bytes.size();
    bytes.resize(base + 92);
    std::memcpy(bytes.data() + base, pos, 48);
    std::memcpy(bytes.data() + base + 48, uv, 32);
    std::memcpy(bytes.data() + base + 80, ix, 12);
}

// Two parts: a double-sided quad and an alpha-clipped one.
void write_two_sides() {
    std::vector<std::uint8_t> bytes;
    append_quad(bytes, -0.6f);
    append_quad(bytes, 0.6f);
    const std::string gltf =
        R"({"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0]}],"nodes":[{"mesh":0}],
        "materials":[{"doubleSided":true,"pbrMetallicRoughness":{"baseColorFactor":[0.2,0.8,0.3,1]}},
                     {"alphaMode":"MASK","alphaCutoff":0.5,"pbrMetallicRoughness":{"baseColorFactor":[0.9,0.4,0.2,1]}}],
        "meshes":[{"primitives":[{"attributes":{"POSITION":0,"TEXCOORD_0":1},"indices":2,"material":0},
                                 {"attributes":{"POSITION":3,"TEXCOORD_0":4},"indices":5,"material":1}]}],
        "buffers":[{"byteLength":184,"uri":"data:application/octet-stream;base64,)" +
        base64(bytes) + R"("}],
        "bufferViews":[{"buffer":0,"byteOffset":0,"byteLength":48},{"buffer":0,"byteOffset":48,"byteLength":32},
                       {"buffer":0,"byteOffset":80,"byteLength":12},{"buffer":0,"byteOffset":92,"byteLength":48},
                       {"buffer":0,"byteOffset":140,"byteLength":32},{"buffer":0,"byteOffset":172,"byteLength":12}],
        "accessors":[
         {"bufferView":0,"componentType":5126,"count":4,"type":"VEC3","min":[-1.1,-0.5,0],"max":[-0.1,0.5,0]},
         {"bufferView":1,"componentType":5126,"count":4,"type":"VEC2"},
         {"bufferView":2,"componentType":5123,"count":6,"type":"SCALAR"},
         {"bufferView":3,"componentType":5126,"count":4,"type":"VEC3","min":[0.1,-0.5,0],"max":[1.1,0.5,0]},
         {"bufferView":4,"componentType":5126,"count":4,"type":"VEC2"},
         {"bufferView":5,"componentType":5123,"count":6,"type":"SCALAR"}]})";
    REQUIRE(fs::write_text(kTwoSides, gltf).ok());
}

// A quad whose second uv set (TEXCOORD_1) is the unit square: its lightmap is read through a stream of its own.
void write_baked_quad() {
    std::vector<std::uint8_t> bytes;
    append_quad(bytes, 0.0f);
    const std::string gltf =
        R"({"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0]}],"nodes":[{"mesh":0}],
        "meshes":[{"primitives":[{"attributes":{"POSITION":0,"TEXCOORD_1":1},"indices":2}]}],
        "buffers":[{"byteLength":92,"uri":"data:application/octet-stream;base64,)" +
        base64(bytes) + R"("}],
        "bufferViews":[{"buffer":0,"byteOffset":0,"byteLength":48},{"buffer":0,"byteOffset":48,"byteLength":32},
                       {"buffer":0,"byteOffset":80,"byteLength":12}],
        "accessors":[
         {"bufferView":0,"componentType":5126,"count":4,"type":"VEC3","min":[-0.5,-0.5,0],"max":[0.5,0.5,0]},
         {"bufferView":1,"componentType":5126,"count":4,"type":"VEC2"},
         {"bufferView":2,"componentType":5123,"count":6,"type":"SCALAR"}]})";
    REQUIRE(fs::write_text(kBaked, gltf).ok());
}

Entity add_mesh(World& w, const char* mesh, Vec3 pos, Color color, float scale = 1.0f) {
    Entity e = make(w, mesh, pos);
    w.get<Transform>(e)->scale = {scale, scale, scale};
    auto& m = w.add<MeshRenderer>(e);
    m.mesh = mesh;
    m.color = color;
    return e;
}

// Static, instanced, double-sided, alpha-clipped, glass (its shadow is tinted), subsurface and both kinds of lightmapped
// meshes under a sun and a lamp that cast shadows.
void build_scene(Gfx& g, World& w) {
    std::filesystem::create_directories(g.projectDir / "scenes");
    write_two_sides();
    write_baked_quad();
    Image holes;
    holes.width = holes.height = 8;
    for (int y = 0; y < 8; ++y)
        for (int x = 0; x < 8; ++x) {
            const std::uint8_t a = (x + y) % 3 == 0 ? 0 : 255;
            holes.rgba.insert(holes.rgba.end(), {255, 255, 255, a});
        }
    REQUIRE(save_png(holes, kHoles).ok());

    Entity cam = make(w, "cam", {0, 5, 9});
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 60;
    w.get<Transform>(cam)->rotation = {-30, 0, 0};
    w.settings().ambientLight = Color{0.25f, 0.25f, 0.3f, 1};

    Entity sun = make(w, "sun", {0, 8, 0});
    w.get<Transform>(sun)->rotation = {-50, 35, 0};
    auto& s = w.add<Light>(sun);
    s.type = LightType::Directional;
    s.intensity = 1.0f;
    s.castShadows = true;
    Entity lamp = make(w, "lamp", {2, 2.5f, 1});
    auto& l = w.add<Light>(lamp);
    l.type = LightType::Point;
    l.range = 8;
    l.intensity = 1.2f;
    l.castShadows = true;

    add_mesh(w, "plane", {0, -0.5f, 0}, Color::hex(0x909090), 14.0f);
    for (int i = 0; i < 24; ++i)  // one instanced draw
        add_mesh(w, "cube", {float(i % 8) - 3.5f, 0.0f, -3.0f + float(i / 8)}, Color::hex(0x4080c0), 0.6f);
    add_mesh(w, "sphere", {-3.0f, 0.3f, 1.0f}, Color::hex(0xc04040));
    add_mesh(w, "capsule", {-1.5f, 0.6f, 1.0f}, Color::hex(0x40c040), 0.8f);
    add_mesh(w, "cylinder", {0.0f, 0.3f, 1.0f}, Color::hex(0xc0c040), 0.8f);
    const Entity wax = add_mesh(w, "sphere", {1.5f, 0.3f, 1.0f}, Color::hex(0xe0b0a0));
    w.get<MeshRenderer>(wax)->subsurface = 0.8f;
    w.get<MeshRenderer>(wax)->subsurfaceRadius = 0.2f;
    const Entity glass = add_mesh(w, "cube", {3.0f, 0.8f, 1.0f}, Color::hex(0xff6060), 0.8f);
    w.get<MeshRenderer>(glass)->transmission = 0.9f;
    const Entity parts = add_mesh(w, kTwoSides, {-2.0f, 0.4f, 2.8f}, Color::white(), 1.2f);
    w.get<Transform>(parts)->rotation = {0, 180, 0};  // the back of the double-sided quad
    w.get<MeshRenderer>(parts)->texture = kHoles;

    // Lightmaps: one read with the model's own uv set (its buffers stay), one with rebuilt buffers.
    const Entity quad = add_mesh(w, kBaked, {1.0f, 0.4f, 2.8f}, Color::white(), 1.2f);
    const Entity box = add_mesh(w, "cube", {2.6f, 0.0f, 2.8f}, Color::white(), 0.8f);
    auto page = ImageF::create(8, 8, 3);
    REQUIRE(page.ok());
    for (int y = 0; y < 8; ++y)
        for (int x = 0; x < 8; ++x) {
            float* p = page->at(x, y);
            p[0] = float(x) / 8.0f;
            p[1] = float(y) / 8.0f;
            p[2] = 0.2f;
        }
    REQUIRE(save_hdr(*page, "scenes/pool.lightmap.0.hdr").ok());
    LightmapManifest m;
    m.uvVersion = kLightmapUvVersion;
    m.settingsHash = "0123456789abcdef";
    m.pages.push_back({"scenes/pool.lightmap.0.hdr", 8, 8});
    for (const auto& [e, mesh] : {std::pair<Entity, const char*>{quad, kBaked}, {box, "cube"}}) {
        LightmapEntry entry;
        entry.id = w.id_of(e);
        entry.mesh = mesh;
        entry.page = 0;
        const float so[4] = {1, 1, 0, 0};
        for (int i = 0; i < 4; ++i) entry.scaleOffset[i] = so[i];
        auto geo = render::lightmap_mesh_geometry(mesh);
        REQUIRE(geo.ok());
        entry.uv = geo->uvKind;
        entry.meshHash = lightmap_hash_hex(geo->hash);
        m.entities.push_back(entry);
    }
    REQUIRE(fs::write_text("scenes/pool.lightmap.json", lightmap_manifest_to_json(m).dump(2)).ok());
    w.settings().lightmaps = "scenes/pool.lightmap.json";
}

// Off again when the test ends: the renderer is every test's.
struct PoolOff {
    ~PoolOff() {
        gfx().renderer.set_geometry_pool(false);
        gfx().renderer.set_ray_tracing({});
        gfx().renderer.set_debug_view(DebugView::None);
        gfx().renderer.clear_asset_cache();
    }
};

Image frames(Gfx& g, World& w, int n = 3) {
    Image img;
    for (int i = 0; i < n; ++i) img = g.render(w);
    return img;
}

}  // namespace

TEST_CASE("geometry pool: the pictures with the shared buffers and without are identical") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const PoolOff off;
    World w;
    build_scene(g, w);
    struct Look {
        const char* name;
        bool screenPasses;
        DebugView view;
    };
    for (const Look& look :
         {Look{"lit", false, DebugView::None}, Look{"with the passes that read a prepass", true, DebugView::None},
          Look{"overdraw view", false, DebugView::Overdraw}}) {
        CAPTURE(look.name);
        if (look.screenPasses) {
            auto& p = w.add<PostProcess>(make(w, "post"));
            p.ssaoEnabled = true;
            p.ssrEnabled = true;
        }
        g.renderer.set_debug_view(look.view);
        g.renderer.set_geometry_pool(false);
        const Image own = frames(g, w);
        CHECK(frames(g, w).rgba == own.rgba);  // the picture holds still: a difference below is the pool's
        g.renderer.set_geometry_pool(true);
        const Image shared = frames(g, w);
        const GeometryPoolStats stats = g.renderer.geometry_pool_stats();
        // plane, cube, sphere, capsule, cylinder, the two parts and the uv1 quad.
        CHECK(stats.meshes == 8);
        CHECK(stats.usedBytes > 0);
        if (look.view == DebugView::None) CHECK(g.renderer.stats().translucentShadowCasters >= 1);
        const ImageDiff diff = diff_images(own, shared, 0.0f);
        CHECK(diff.maxError == 0.0);
        g.renderer.set_geometry_pool(false);
        CHECK(frames(g, w).rgba == own.rgba);
    }
    CHECK(g.renderer.asset_report().dump().find("lightmap-stale") == std::string::npos);
}

TEST_CASE("geometry pool: ray traced scenes keep every mesh in buffers of its own") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const PoolOff off;
    World w;
    build_scene(g, w);
    render::RayTracingSettings rt;
    rt.enabled = true;
    rt.shadows = render::RtShadows::Hard;
    g.renderer.set_ray_tracing(rt);
    const Image own = frames(g, w, 5);
    g.renderer.set_geometry_pool(true);
    const Image shared = frames(g, w, 5);
    // Without ray tracing on this GPU the pool takes the meshes as ever; the pictures match either way.
    if (RendererTestAccess::device(g.renderer)->features().rayQuery)
        CHECK(g.renderer.geometry_pool_stats().meshes == 0);
    CHECK(diff_images(own, shared, 0.0f).maxError == 0.0);
    // Switched off, the meshes loaded meanwhile come back to the pool.
    g.renderer.set_ray_tracing({});
    frames(g, w, 5);
    CHECK(g.renderer.geometry_pool_stats().meshes == 8);
}

TEST_CASE("geometry pool: 100 loads and unloads of a scene do not grow it, and a reload in flight is drawn right") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const PoolOff off;
    World w;
    build_scene(g, w);
    g.renderer.set_geometry_pool(true);
    const Image first = frames(g, w);
    const GeometryPoolStats loaded = g.renderer.geometry_pool_stats();
    REQUIRE(loaded.meshes == 8);
    std::uint64_t early = 0, late = 0;
    for (int cycle = 0; cycle < 100; ++cycle) {
        g.renderer.clear_asset_cache();
        CHECK(g.renderer.geometry_pool_stats().meshes == 0);
        const Image img = frames(g, w, 1);
        const GeometryPoolStats s = g.renderer.geometry_pool_stats();
        CHECK(s.meshes == loaded.meshes);
        CHECK(s.usedBytes == loaded.usedBytes);
        (cycle < 10 ? early : late) = std::max(cycle < 10 ? early : late, s.reservedBytes);
        if (cycle % 25 == 0) CHECK(img.rgba == first.rgba);
    }
    MESSAGE("geometry pool: " << loaded.usedBytes << " bytes used; reserved " << loaded.reservedBytes
                              << " at first, at most " << late << " with a reload every frame");
    CHECK(late <= early);

    // A model reloaded while the frames that drew it are still on the GPU: its new ranges are other ones.
    frames(g, w, 4);
    g.renderer.reload_asset(kTwoSides);
    CHECK(g.renderer.geometry_pool_stats().pendingBytes > 0);
    CHECK(frames(g, w, 1).rgba == first.rgba);
    CHECK(frames(g, w, 4).rgba == first.rgba);
    CHECK(g.renderer.geometry_pool_stats().pendingBytes == 0);
}
