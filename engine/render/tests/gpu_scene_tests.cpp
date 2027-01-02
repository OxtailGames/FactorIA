// Renderer::set_gpu_driven (factoria.json "render.gpuDriven"): the static opaque meshes culled and drawn by the GPU give the
// picture and the counts of the CPU path, and what changes in the world changes on screen in the same frame.

#include <doctest.h>

#include <cmath>
#include <cstdint>
#include <cstring>
#include <fstream>
#include <functional>
#include <iterator>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/image.h"
#include "fa/core/jobs.h"
#include "fa/core/log.h"
#include "fa/core/reflect.h"
#include "fa/scene/animation.h"
#include "fa/scene/components.h"
#include "fa/scene/components_world.h"
#include "fa/scene/foliage.h"
#include "fa/scene/light_probes.h"
#include "fa/scene/lightmap_manifest.h"
#include "fa/scene/lightmap_uv.h"
#include "gpu/recording_device.h"
#include "light_grid_scene.h"
#include "render_internal.h"
#include "renderer_gpu_scene.h"
#include "renderer_test_access.h"
#include "rt_scene.h"
#include "soft_rays.h"
#include "test_util.h"

using namespace fa;
using namespace fa::test;

namespace {

constexpr const char* kSheet = "assets/gpu_two_sides.gltf";

// A 1 x 1 double-sided quad facing +Z.
void write_sheet() {
    const float pos[12] = {-0.5f, -0.5f, 0, 0.5f, -0.5f, 0, 0.5f, 0.5f, 0, -0.5f, 0.5f, 0};
    const std::uint16_t ix[6] = {0, 1, 2, 0, 2, 3};
    std::vector<std::uint8_t> bytes(60);
    std::memcpy(bytes.data(), pos, 48);
    std::memcpy(bytes.data() + 48, ix, 12);
    static const char* const t = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
    std::string b64;
    for (std::size_t i = 0; i < bytes.size(); i += 3) {
        const std::uint32_t n = (std::uint32_t(bytes[i]) << 16) | (std::uint32_t(bytes[i + 1]) << 8) | bytes[i + 2];
        for (int shift = 18; shift >= 0; shift -= 6) b64 += t[(n >> shift) & 63];
    }
    const std::string gltf =
        R"({"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0]}],"nodes":[{"mesh":0}],
        "materials":[{"doubleSided":true,"pbrMetallicRoughness":{"baseColorFactor":[0.2,0.8,0.3,1]}}],
        "meshes":[{"primitives":[{"attributes":{"POSITION":0},"indices":1,"material":0}]}],
        "buffers":[{"byteLength":60,"uri":"data:application/octet-stream;base64,)" +
        b64 + R"("}],
        "bufferViews":[{"buffer":0,"byteOffset":0,"byteLength":48},{"buffer":0,"byteOffset":48,"byteLength":12}],
        "accessors":[{"bufferView":0,"componentType":5126,"count":4,"type":"VEC3","min":[-0.5,-0.5,0],"max":[0.5,0.5,0]},
                     {"bufferView":1,"componentType":5123,"count":6,"type":"SCALAR"}]})";
    REQUIRE(fs::write_text(kSheet, gltf).ok());
}

Entity add_mesh(World& w, const char* mesh, Vec3 pos, Color color, float scale = 1.0f) {
    Entity e = make(w, mesh, pos);
    w.get<Transform>(e)->scale = {scale, scale, scale};
    auto& m = w.add<MeshRenderer>(e);
    m.mesh = mesh;
    m.color = color;
    return e;
}

struct Scene {
    std::vector<Entity> cubes;  // the grid
    std::uint32_t records = 0;  // the meshes the GPU path takes
    Entity camera;
};

// A camera that sees about half of a grid of cubes, a sun and two lamps with shadows (one on light channel 2), meshes of
// several materials and shapes, a mirrored one, a double-sided one, levels of detail, and meshes the CPU path keeps.
Scene build_scene(World& w) {
    write_sheet();
    Scene s;
    s.camera = make(w, "cam", {0, 6, 12});
    auto& c = w.add<Camera>(s.camera);
    c.projection = Projection::Perspective;
    c.fov = 55;
    w.get<Transform>(s.camera)->rotation = {-28, 0, 0};
    w.settings().ambientLight = Color{0.22f, 0.22f, 0.28f, 1};

    Entity sun = make(w, "sun", {0, 8, 0});
    w.get<Transform>(sun)->rotation = {-50, 35, 0};
    auto& sl = w.add<Light>(sun);
    sl.type = LightType::Directional;
    sl.castShadows = true;
    for (int i = 0; i < 2; ++i) {
        Entity lamp = make(w, "lamp", {i ? -3.0f : 3.0f, 2.5f, 1});
        auto& l = w.add<Light>(lamp);
        l.type = i ? LightType::Spot : LightType::Point;
        if (i) w.get<Transform>(lamp)->rotation = {-70, 0, 0};
        l.range = 9;
        l.intensity = 1.3f;
        l.castShadows = true;
        l.color = i ? Color::hex(0x8080ff) : Color::hex(0xffb060);
        l.lightChannels = i ? 2 : 1;
    }

    add_mesh(w, "plane", {0, -0.5f, 0}, Color::hex(0x909090), 40.0f);
    ++s.records;
    const Color colors[3] = {Color::hex(0x4080c0), Color::hex(0xc06040), Color::hex(0x60a060)};
    for (int i = 0; i < 400; ++i) {
        const float x = float(i % 40) - 19.5f, z = 3.0f - float(i / 40) * 1.4f;
        const Entity e = add_mesh(w, "cube", {x * 0.8f, -0.1f, z}, colors[i % 3], 0.45f);
        w.get<Transform>(e)->rotation = {0, float(i * 7 % 90), 0};
        auto& mr = *w.get<MeshRenderer>(e);
        if (i % 5 == 0) mr.tint = Color{0.5f, 1.0f, float(i % 3) * 0.4f, 1};
        if (i % 11 == 0) mr.lightChannels = 2;
        if (i % 13 == 0) mr.castShadows = false;
        if (i % 17 == 0) mr.receiveShadows = false;
        s.cubes.push_back(e);
        ++s.records;
    }
    for (int i = 0; i < 6; ++i) {  // one variant at three levels
        const Entity e =
            add_mesh(w, "cube", {-4.0f + float(i) * 1.6f, 0.9f, 3.0f - float(i) * 2.5f}, Color::hex(0xc0c040), 0.9f);
        auto& mr = *w.get<MeshRenderer>(e);
        mr.lods = Json::parse(R"([{"mesh":"sphere","distance":11},{"mesh":"cylinder","distance":15}])");
        ++s.records;
    }
    const Entity mirrored = add_mesh(w, "capsule", {-2.0f, 1.0f, 4.0f}, Color::hex(0x40c0c0), 0.8f);
    w.get<Transform>(mirrored)->scale = {-0.8f, 0.8f, 0.8f};
    ++s.records;
    const Entity sheet = add_mesh(w, kSheet, {1.0f, 0.8f, 4.0f}, Color::white(), 1.2f);
    w.get<Transform>(sheet)->rotation = {0, 180, 0};  // its back
    ++s.records;
    const Entity metal = add_mesh(w, "sphere", {2.5f, 0.6f, 4.0f}, Color::hex(0xd0d0d0), 0.9f);
    w.get<MeshRenderer>(metal)->metallic = 0.9f;
    w.get<MeshRenderer>(metal)->roughness = 0.25f;
    ++s.records;
    // The CPU path keeps these: blended, transmissive and subsurface.
    add_mesh(w, "cube", {0.0f, 1.2f, 4.5f}, Color{0.9f, 0.2f, 0.2f, 0.5f}, 0.7f);
    const Entity glass = add_mesh(w, "cube", {3.8f, 0.6f, 3.0f}, Color::hex(0xff6060), 0.8f);
    w.get<MeshRenderer>(glass)->transmission = 0.9f;
    const Entity wax = add_mesh(w, "sphere", {-3.6f, 0.6f, 3.6f}, Color::hex(0xe0b0a0));
    w.get<MeshRenderer>(wax)->subsurface = 0.8f;
    w.get<MeshRenderer>(wax)->subsurfaceRadius = 0.2f;
    return s;
}

// The renderer is every test's: as it was when the test ends.
struct DrivenOff {
    ~DrivenOff() {
        gfx().renderer.set_gpu_driven(false);
        gfx().renderer.clear_asset_cache();
    }
};

Image frames(Gfx& g, World& w, int n = 3) {
    Image img;
    for (int i = 0; i < n; ++i) img = g.render(w);
    return img;
}

// The backends without compute or indirect draws keep the CPU path: nothing to compare there. On any other, the path
// must be on: a change that turns it off would otherwise pass every comparison.
bool supported(Gfx& g, World& w) {
    const gpu::Features features = RendererTestAccess::device(g.renderer)->features();
    g.renderer.set_gpu_driven(true);
    g.render(w);
    const bool on = g.renderer.stats().gpuInstances > 0;
    g.renderer.set_gpu_driven(false);
    if (!features.compute || !features.drawIndirect) {
        MESSAGE("no compute or indirect draws here: render.gpuDriven draws with the CPU path");
        return false;
    }
    REQUIRE(on);
    return true;
}

// The meshes left on the CPU path by why (null when none).
nlohmann::json stayed(Gfx& g) {  // nlohmann::json: its objects compare whatever the order of the keys
    const Json stats = g.renderer.stats().to_json();
    return stats.contains("gpuDriven") && stats["gpuDriven"].contains("cpu")
               ? nlohmann::json::parse(stats["gpuDriven"]["cpu"].dump())
               : nlohmann::json();
}

// The picture of `w` as it is now, with the path `driven`.
Image shot(Gfx& g, World& w, bool driven) {
    g.renderer.set_gpu_driven(driven);
    return frames(g, w);
}

// The largest channel difference, and how many pixels differ.
void check_same(const Image& cpu, const Image& driven) {
    const ImageDiff diff = diff_images(cpu, driven, 0.0f);
    CHECK_MESSAGE(diff.maxError == 0.0, picture_difference(cpu, driven));
}

// Another value of `f` than the one `object` holds.
bool change_field(const FieldInfo& f, const TypeInfo& type, MeshRenderer& object) {
    const Json before = object_to_json(type, &object).at(f.name);
    if (f.kind == FieldKind::Entity) {  // an entity is named by its world: any other handle than none does
        World other;
        const Entity one = other.create("one");
        std::memcpy(reinterpret_cast<char*>(&object) + f.offset, &one, sizeof(one));
        return true;
    }
    std::vector<Json> tries;
    switch (f.kind) {
        case FieldKind::Bool: tries = {!before.get<bool>()}; break;
        case FieldKind::Int: tries = {before.get<int>() + 1, before.get<int>() - 1}; break;
        case FieldKind::Float: tries = {before.get<double>() + 0.125, before.get<double>() - 0.125}; break;
        case FieldKind::String:
        case FieldKind::Asset: tries = {before.get<std::string>() + "x"}; break;
        case FieldKind::Vec2:
        case FieldKind::Vec3:
        case FieldKind::Vec4:
        case FieldKind::Color:
        case FieldKind::Rect: {
            Json other = before;
            if (other.is_array()) other[0] = other[0].get<double>() > 0.5 ? 0.25 : 0.75;
            tries = {other};
            break;
        }
        case FieldKind::Enum:
            for (const std::string& name : f.enumNames) tries.emplace_back(name);
            break;
        case FieldKind::Json: {
            Json other = before;
            if (other.is_array())
                other.push_back(Json{{"mesh", "cube"}, {"distance", 3}});
            else
                other["x"] = Json::array({1, 0, 0, 1});
            tries = {other};
            break;
        }
        default: break;
    }
    for (const Json& value : tries) {
        MeshRenderer changed = object;
        if (!field_from_json(f, &changed, value).ok()) continue;
        if (object_to_json(type, &changed).at(f.name) == before) continue;
        object = changed;
        return true;
    }
    return false;
}

// A renderer on the RecordingDevice (checks and records every call; nothing runs) with the features of a desktop GPU.
struct Recorded {
    Renderer renderer;
    gpu::RecordingDevice* dev = nullptr;
    Recorded() {
        gpu::DeviceInit init;
        auto made = gpu::make_device(gpu::Backend::Recording, init);
        REQUIRE_MESSAGE(made.ok(), (made.ok() ? "" : made.error().message));
        dev = dynamic_cast<gpu::RecordingDevice*>(made.value().get());
        REQUIRE(dev);
        RendererDeviceAccess::set_next_device(std::move(made.value()));
        RendererDesc d;
        d.designWidth = 160;
        d.designHeight = 96;
        d.headless = true;
        d.backend = GpuBackend::Recording;
        std::string error;
        const bool ok = renderer.init(d, gfx().gpu.environment(), &error);
        RendererDeviceAccess::set_next_device(nullptr);
        REQUIRE_MESSAGE(ok, error);
    }
    void frame(World& w) {
        renderer.update(w);
        renderer.begin_frame();
        renderer.render_world(w, 0.0f);
        renderer.end_frame();
    }
};

// Sets SceneSettings.lightmaps to a bake with one grid of baked probes at the origin, red from +x, and no lightmap.
void bake_probes(World& w, Vec3 size = {30, 8, 30}, float spacing = 5.0f, Vec3 at = {0, 0, 0}) {
    ProbeSet set;
    LightProbeGroup group;
    group.size = size;
    group.spacing = spacing;
    REQUIRE(add_probe_group(set, "group", group, at).ok());
    ShL2 sh;
    for (Vec3& c : sh.c) c = {0, 0, 0};
    sh.c[0] = {1.7f, 1.7f, 1.7f};
    sh.c[3] = {2.5f, 0, 0};
    set.sh.assign(set.size(), sh);
    set.valid.assign(set.size(), 1);
    std::filesystem::create_directories(gfx().projectDir / "scenes");
    const std::vector<std::uint8_t> bytes = encode_probe_set(set);
    REQUIRE(fs::write_bytes("scenes/gpu_probes.lightmap.probes", bytes.data(), bytes.size()).ok());
    LightmapManifest m;
    m.uvVersion = kLightmapUvVersion;
    m.settingsHash = "0123456789abcdef";
    m.probes.file = "scenes/gpu_probes.lightmap.probes";
    m.probes.count = int(set.size());
    REQUIRE(fs::write_text("scenes/gpu_probes.lightmap.json", lightmap_manifest_to_json(m).dump(2)).ok());
    w.settings().lightmaps = "scenes/gpu_probes.lightmap.json";
}

// Sets SceneSettings.lightmaps to a bake whose one page, red, is the lightmap of the cube `e`.
void bake_one_lightmap(World& w, Entity e, const std::string& name = "gpu_one") {
    std::filesystem::create_directories(gfx().projectDir / "scenes");
    std::string hdr = "#?RADIANCE\nFORMAT=32-bit_rle_rgbe\n\n-Y 4 +X 4\n";
    for (int i = 0; i < 16; ++i) hdr += std::string("\xc0\x10\x10\x81", 4);
    REQUIRE(fs::write_text("scenes/" + name + ".lightmap.hdr", hdr).ok());
    LightmapManifest m;
    m.uvVersion = kLightmapUvVersion;
    m.settingsHash = "0123456789abcdef";
    m.pages.push_back({"scenes/" + name + ".lightmap.hdr", 4, 4});
    LightmapEntry entry;
    entry.id = w.id_of(e);
    entry.mesh = "cube";
    entry.uv = "generated";
    m.entities.push_back(entry);
    REQUIRE(fs::write_text("scenes/" + name + ".lightmap.json", lightmap_manifest_to_json(m).dump(2)).ok());
    w.settings().lightmaps = "scenes/" + name + ".lightmap.json";
}

// A camera looking down -Z from 6 units and a sun.
Entity add_view(World& w) {
    const Entity cam = make(w, "cam", {0, 0, 6});
    w.add<Camera>(cam).projection = Projection::Perspective;
    const Entity sun = make(w, "sun", {0, 8, 0});
    w.get<Transform>(sun)->rotation = {-50, 35, 0};
    w.add<Light>(sun).type = LightType::Directional;
    return cam;
}

// A renderer of its own: the grids, the volumes and the atlas of the probes start empty.
struct Own {
    Gfx& g;
    Renderer r;
    bool ok = false;
    explicit Own(Gfx& gx) : g(gx) {
        RendererDesc d;
        d.designWidth = 320;
        d.designHeight = 180;
        d.sampleCount = 1;
        d.headless = true;
        d.adoptContext = true;
        std::string error;
        ok = r.init(d, g.gpu.environment(), &error);
    }
    ~Own() { r.shutdown(); }
    Own(const Own&) = delete;
    Own& operator=(const Own&) = delete;
    Image frames(World& w, int n) {
        for (int i = 0; i < n; ++i) {
            r.begin_frame();
            r.render_world(w, 0.0f);
            r.end_frame();
            g.gpu.end_frame();
        }
        Image img;
        std::string error;
        REQUIRE_MESSAGE(r.capture(img, &error), error);
        return img;
    }
};

}  // namespace

TEST_CASE("gpu scene: every MeshRenderer field but tint keeps two records apart") {
    const World registers;  // the component types
    const TypeInfo& type = World::type_of<MeshRenderer>();
    const MeshRenderer plain;
    CHECK(render::same_mesh_renderer(plain, plain));
    for (const FieldInfo& f : type.fields) {
        CAPTURE(f.name);
        MeshRenderer changed;
        REQUIRE(change_field(f, type, changed));
        CHECK(render::same_mesh_renderer(plain, changed) == (f.name == "tint"));
    }
}

TEST_CASE("gpu scene: the pictures and the counts with render.gpuDriven are those of the CPU path") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    World w;
    const Scene s = build_scene(w);
    if (!supported(g, w)) return;
    for (const bool screenPasses : {false, true}) {
        CAPTURE(screenPasses);
        if (screenPasses) {
            auto& p = w.add<PostProcess>(make(w, "post"));
            p.ssaoEnabled = true;
            p.ssrEnabled = true;
        }
        const Image cpu = shot(g, w, false);
        CHECK(frames(g, w).rgba == cpu.rgba);  // the picture holds still: a difference below is the GPU path's
        const RenderStats before = g.renderer.stats();
        CHECK(before.gpuInstances == 0);
        CHECK(before.gpuDraws == 0);
        const Image driven = shot(g, w, true);
        check_same(cpu, driven);
        frames(g, w, 8);  // the counts are read back a few frames after they are made
        const RenderStats after = g.renderer.stats();
        CHECK(after.gpuInstances == int(s.records));
        CHECK(after.gpuDraws > 0);
        CHECK(after.gpuVisible < after.gpuInstances);
        CHECK(after.meshes == before.meshes);
        CHECK(after.meshesCulled == before.meshesCulled);
        CHECK(after.shadowCasters == before.shadowCasters);
        CHECK(after.triangles == before.triangles);
    }
}

TEST_CASE("gpu scene: twenty thousand cubes are the CPU path's picture") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    World w;
    const Entity cam = make(w, "cam", {0, 25, 30});
    w.add<Camera>(cam).projection = Projection::Perspective;
    w.get<Transform>(cam)->rotation = {-30, 0, 0};
    const Entity sun = make(w, "sun", {0, 8, 0});
    w.get<Transform>(sun)->rotation = {-50, 35, 0};
    auto& light = w.add<Light>(sun);
    light.type = LightType::Directional;
    light.castShadows = true;
    for (int i = 0; i < 20000; ++i)
        add_mesh(w, "cube", {float(i % 142 - 71) * 1.2f, 0, 15.0f - float(i / 142) * 1.2f},
                 i % 2 ? Color::hex(0x4080c0) : Color::hex(0xc06040));
    if (!supported(g, w)) return;
    const Image cpu = shot(g, w, false);
    const int meshes = g.renderer.stats().meshes;
    check_same(cpu, shot(g, w, true));
    frames(g, w, 8);
    CHECK(g.renderer.stats().gpuInstances == 20000);
    CHECK(g.renderer.stats().meshes == meshes);
}

TEST_CASE("gpu scene: a still mesh that starts to cast, or takes a bigger mesh, is shadowed as on the CPU path") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    write_sheet();
    World w;
    const Entity cam = make(w, "cam", {0, 8, 12});
    w.add<Camera>(cam).projection = Projection::Perspective;
    w.get<Transform>(cam)->rotation = {-32, 0, 0};
    const Entity sun = make(w, "sun", {0, 8, 0});
    w.get<Transform>(sun)->rotation = {-50, 35, 0};
    auto& light = w.add<Light>(sun);
    light.type = LightType::Directional;
    light.castShadows = true;
    const Entity ground = add_mesh(w, "plane", {0, -0.5f, 0}, Color::hex(0x909090), 40.0f);
    w.get<MeshRenderer>(ground)->castShadows = false;
    // The only mesh that can cast: it does not at first.
    const Entity e = add_mesh(w, kSheet, {0, 1.5f, 0}, Color::hex(0xc06040), 2.0f);
    w.get<MeshRenderer>(e)->castShadows = false;
    if (!supported(g, w)) return;
    // Each change is made with the GPU path on and the mesh still, then held against the CPU path's picture.
    const auto after = [&](auto&& change) {
        g.renderer.set_gpu_driven(true);
        frames(g, w);
        change();
        const Image driven = frames(g, w);
        CHECK(g.renderer.stats().gpuInstances == 2);
        check_same(shot(g, w, false), driven);
    };
    after([&] { w.get<MeshRenderer>(e)->castShadows = true; });
    after([&] { w.get<MeshRenderer>(e)->mesh = "capsule"; });
}

TEST_CASE("gpu scene: a wall hides what is behind it, and nothing is missing when the view changes") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    World w;
    const Entity cam = make(w, "cam", {0, 0, 0});
    w.add<Camera>(cam).projection = Projection::Perspective;
    const Entity sun = make(w, "sun", {0, 8, 0});
    w.get<Transform>(sun)->rotation = {-50, 35, 0};
    w.add<Light>(sun).type = LightType::Directional;
    // 200 x 100 cubes at 30 units, and a wall halfway that covers all but the top tenth of them.
    for (int i = 0; i < 20000; ++i)
        add_mesh(w, "cube", {float(i % 200 - 100) * 0.25f, float(i / 200 - 50) * 0.25f, -30},
                 i % 2 ? Color::hex(0x4080c0) : Color::hex(0xc06040), 0.2f);
    const Entity wall = add_mesh(w, "cube", {0, -0.7f, -15}, Color::hex(0x808080));
    w.get<Transform>(wall)->scale = {27, 11.4f, 0.2f};
    if (!supported(g, w)) return;
    // What each view looks like with nothing culled by depth.
    const auto truth = [&] {
        w.settings().occlusionMode = OcclusionMode::Cpu;
        const Image img = shot(g, w, false);
        w.settings().occlusionMode = OcclusionMode::Gpu;
        return img;
    };
    const Image front = truth();
    frames(g, w);  // the CPU path's own pyramid
    g.renderer.set_gpu_driven(true);
    check_same(front, frames(g, w, 8));
    const RenderStats stats = g.renderer.stats();
    CHECK(stats.gpuInstances == 20001);
    CHECK(stats.gpuOccluded >= 17000);
    CHECK(stats.gpuVisible >= 1500);
    CHECK(stats.gpuVisible + stats.gpuOccluded <= 20001);

    // The wall leaves: what it hid is there in that very frame.
    const Vec3 at = w.get<Transform>(wall)->position;
    w.get<Transform>(wall)->position = {0, 500, 0};
    const Image noWall = g.render(w);
    w.get<Transform>(wall)->position = at;
    frames(g, w, 4);
    // A cut to the other side of the cubes, where nothing hides them.
    w.get<Transform>(cam)->position = {0, 0, -60};
    w.get<Transform>(cam)->rotation = {0, 180, 0};
    const Image cut = g.render(w);

    g.renderer.set_gpu_driven(false);
    check_same(truth(), cut);
    w.get<Transform>(cam)->position = {0, 0, 0};
    w.get<Transform>(cam)->rotation = {0, 0, 0};
    w.get<Transform>(wall)->position = {0, 500, 0};
    check_same(truth(), noWall);
}

TEST_CASE("gpu scene: two cameras of one frame, the second in a CameraView, each cull their own lists") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    World w;
    const Entity cam = make(w, "cam", {0, 0, 10});
    w.add<Camera>(cam).projection = Projection::Perspective;
    const Entity other = make(w, "other", {100, 0, 10});
    auto& second = w.add<Camera>(other);
    second.projection = Projection::Perspective;
    second.primary = false;
    w.add<Light>(make(w, "sun", {0, 8, 0})).type = LightType::Directional;
    for (int i = 0; i < 200; ++i)
        add_mesh(w, "cube", {float(i % 20 - 10) + (i < 100 ? 0.0f : 100.0f), float((i % 100) / 20 - 2) * 1.5f, 0},
                 i < 100 ? Color::hex(0x4080c0) : Color::hex(0xc06040), 0.8f);
    CameraView& view = w.add<CameraView>(make(w, "view", {170, 10, 0}));
    view.camera = "other";
    view.size = {140, 90};
    view.pivot = {0, 1};
    if (!supported(g, w)) return;
    for (const OcclusionMode mode : {OcclusionMode::Cpu, OcclusionMode::Gpu}) {
        CAPTURE(int(mode));
        w.settings().occlusionMode = mode;
        const Image cpu = shot(g, w, false);
        check_same(cpu, shot(g, w, true));
        CHECK(g.renderer.stats().gpuInstances == 200);
        check_same(cpu, frames(g, w, 4));
    }
}

TEST_CASE("gpu scene: what changes in the world changes in the same frame") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    World w;
    Scene s = build_scene(w);
    if (!supported(g, w)) return;
    g.renderer.set_gpu_driven(true);
    frames(g, w);
    // One frame after each change, against the CPU path's picture of the same world. Turning the path off for that
    // picture and on again also covers building the records anew.
    const auto live = [&](const char* what, const std::function<void()>& change) {
        CAPTURE(what);
        g.renderer.set_gpu_driven(true);
        frames(g, w);
        change();
        const Image driven = g.render(w);
        CHECK(g.renderer.stats().gpuInstances > 0);
        check_same(shot(g, w, false), driven);
    };
    live("removed", [&] {
        for (int i = 0; i < 40; ++i) w.destroy(s.cubes[std::size_t(i * 3 + 200)]);
    });
    live("hidden", [&] {
        for (int i = 0; i < 40; ++i) w.set_active(s.cubes[std::size_t(i)], false);
    });
    live("shown again", [&] {
        for (int i = 0; i < 40; ++i) w.set_active(s.cubes[std::size_t(i)], true);
    });
    live("moved", [&] {
        for (int i = 40; i < 60; ++i) w.get<Transform>(s.cubes[std::size_t(i)])->position.y += 1.0f;
    });
    live("tinted", [&] {
        for (int i = 60; i < 80; ++i) w.get<MeshRenderer>(s.cubes[std::size_t(i)])->tint = Color{1, 0.1f, 0.1f, 1};
    });
    live("another material", [&] {
        for (int i = 80; i < 100; ++i) w.get<MeshRenderer>(s.cubes[std::size_t(i)])->color = Color::hex(0xff00ff);
    });
    live("another mesh", [&] {
        for (int i = 100; i < 120; ++i) w.get<MeshRenderer>(s.cubes[std::size_t(i)])->mesh = "sphere";
    });
    live("leaves the GPU path", [&] {
        for (int i = 120; i < 130; ++i) w.get<MeshRenderer>(s.cubes[std::size_t(i)])->color.a = 0.4f;
    });
    live("reparented", [&] {
        const Entity parent = make(w, "parent", {0, 1.5f, 0});
        for (int i = 130; i < 140; ++i) w.set_parent(s.cubes[std::size_t(i)], parent);
    });
    live("added", [&] {
        for (int i = 0; i < 30; ++i)
            add_mesh(w, "cylinder", {float(i) * 0.5f - 7.5f, 1.5f, 1.0f}, Color::white(), 0.4f);
    });
    live("the camera turns around", [&] { w.get<Transform>(s.camera)->rotation = {-28, 180, 0}; });
    live("and back", [&] { w.get<Transform>(s.camera)->rotation = {-28, 0, 0}; });
}

TEST_CASE("gpu scene: meshes that move have the motion vectors of the CPU path") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    World w;
    const Scene s = build_scene(w);
    if (!supported(g, w)) return;
    auto& p = w.add<PostProcess>(make(w, "post"));
    p.motionBlurEnabled = true;
    p.motionBlurIntensity = 1.0f;
    const auto run = [&](bool driven) {
        g.renderer.set_gpu_driven(driven);
        Image img;
        for (int frame = 0; frame < 5; ++frame) {
            for (int i = 40; i < 80; ++i)
                w.get<Transform>(s.cubes[std::size_t(i)])->position.y = -0.1f + float(frame) * 0.25f;
            img = g.render(w, 1.0f / 60.0f);
        }
        return img;
    };
    const Image cpu = run(false);
    check_same(cpu, run(true));
    // At rest again: no motion is left, in the step after the last move and in the one after that.
    for (int frame = 0; frame < 2; ++frame) {
        CAPTURE(frame);
        g.renderer.set_gpu_driven(false);
        run(false);
        for (int k = 0; k < frame; ++k) g.render(w, 1.0f / 60.0f);
        const Image still = g.render(w, 1.0f / 60.0f);
        run(true);
        for (int k = 0; k < frame; ++k) g.render(w, 1.0f / 60.0f);
        check_same(still, g.render(w, 1.0f / 60.0f));
    }
}

TEST_CASE("gpu scene: adding and removing meshes every frame does not grow the records") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    World w;
    build_scene(w);
    if (!supported(g, w)) return;
    g.renderer.set_gpu_driven(true);
    frames(g, w);
    const int base = g.renderer.stats().gpuInstances;
    const int draws = g.renderer.stats().drawCalls;
    std::vector<Entity> batch;
    for (int frame = 0; frame < 200; ++frame) {
        for (const Entity e : batch) w.destroy(e);
        batch.clear();
        for (int i = 0; i < 1000; ++i)
            batch.push_back(add_mesh(w, "cube", {float(i % 50) * 0.3f - 7.5f, 0.6f, float(i / 50) * -0.3f},
                                     Color::hex(0xffffff), 0.15f));
        g.render(w);
        REQUIRE(g.renderer.stats().gpuInstances == base + 1000);
        REQUIRE(g.renderer.stats().drawCalls < draws + 40);  // draws follow the materials, not the instances
    }
    const Image driven = g.render(w);
    check_same(shot(g, w, false), driven);
}

TEST_CASE("gpu scene: a still scene writes no instance again, and every indirect draw is one the device takes") {
    Recorded recorded;
    Renderer& renderer = recorded.renderer;
    gpu::RecordingDevice* dev = recorded.dev;
    const auto frame = [&](World& w) { recorded.frame(w); };
    // The bytes written to buffers in one frame, after a few frames of the same world.
    const auto written = [&](World& w) {
        for (int i = 0; i < 4; ++i) frame(w);
        dev->clear_commands();
        frame(w);
        long long bytes = 0;
        for (const gpu::RecordedCommand& c : dev->commands())
            if (c.kind == gpu::CommandKind::WriteBuffer) bytes += c.args[0];
        return bytes;
    };
    const auto count = [&](gpu::CommandKind kind) {
        int n = 0;
        for (const gpu::RecordedCommand& c : dev->commands()) n += c.kind == kind ? 1 : 0;
        return n;
    };
    long long bytes[2] = {0, 0};
    for (int size = 0; size < 2; ++size) {
        World w;
        Entity cam = make(w, "cam", {0, 6, 12});
        w.add<Camera>(cam).projection = Projection::Perspective;
        w.get<Transform>(cam)->rotation = {-28, 0, 0};
        Entity sun = make(w, "sun", {0, 8, 0});
        w.get<Transform>(sun)->rotation = {-50, 35, 0};
        w.add<Light>(sun).castShadows = true;
        w.get<Light>(sun)->type = LightType::Directional;
        for (int i = 0; i < (size ? 4000 : 400); ++i)
            add_mesh(w, i % 7 ? "cube" : "sphere", {float(i % 40) - 20.0f, 0, -float(i / 40)}, Color::white(), 0.5f);
        renderer.set_gpu_driven(true);
        bytes[size] = written(w);
        CHECK(renderer.stats().gpuInstances == (size ? 4000 : 400));
        CHECK(count(gpu::CommandKind::DrawIndexedIndirect) > 0);
        CHECK(count(gpu::CommandKind::Dispatch) > 0);
    }
    CHECK(bytes[0] == bytes[1]);
    renderer.set_gpu_driven(false);
    World w;
    add_mesh(w, "cube", {}, Color::white());
    written(w);
    CHECK(count(gpu::CommandKind::DrawIndexedIndirect) == 0);
    CHECK(count(gpu::CommandKind::Dispatch) == 0);
    CHECK(renderer.stats().gpuInstances == 0);
    const std::vector<std::string> errors = dev->errors();
    CHECK_MESSAGE(errors.empty(), (errors.empty() ? "" : errors.front()));
    renderer.shutdown();
}

TEST_CASE("gpu scene: the only user of a variant changing its mesh or its level distances changes what is drawn") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    World w;
    add_view(w);
    const Entity one = add_mesh(w, "cube", {-1.2f, 0, 0}, Color::hex(0xc06040));
    const Entity two = add_mesh(w, "cube", {1.2f, 0, 0}, Color::hex(0x4080c0));
    w.get<MeshRenderer>(two)->lods = Json::parse(R"([{"mesh":"sphere","distance":100}])");
    if (!supported(g, w)) return;
    const auto live = [&](const char* what, const std::function<void()>& change) {
        CAPTURE(what);
        g.renderer.set_gpu_driven(true);
        frames(g, w);
        change();
        const Image driven = g.render(w);
        CHECK(g.renderer.stats().gpuInstances == 2);
        check_same(shot(g, w, false), driven);
    };
    // Nothing else of the layout changes: the same buckets, the same capacities.
    live("its mesh", [&] { w.get<MeshRenderer>(one)->mesh = "sphere"; });
    live("its distances", [&] { w.get<MeshRenderer>(two)->lods = Json::parse(R"([{"mesh":"sphere","distance":1}])"); });
}

TEST_CASE("gpu scene: a mesh the CPU draws beside the records keeps its own tint") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    World w;
    add_view(w);
    add_mesh(w, "cube", {-1.4f, 0, 0}, Color::hex(0x4080c0));
    add_mesh(w, "cube", {0, 0, 0}, Color::hex(0x4080c0));
    const Entity wax = add_mesh(w, "sphere", {1.4f, 0, 0}, Color::white());  // subsurface: the CPU's, and opaque
    w.get<MeshRenderer>(wax)->subsurface = 0.5f;
    w.get<MeshRenderer>(wax)->tint = Color{1.0f, 0.1f, 0.1f, 1};
    if (!supported(g, w)) return;
    const Image cpu = shot(g, w, false);
    check_same(cpu, shot(g, w, true));
    CHECK(g.renderer.stats().gpuInstances == 2);
}

TEST_CASE("gpu scene: a render target's camera with a tag mask keeps the CPU path") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    World w;
    w.add<Camera>(make(w, "game"));
    const Entity page = make(w, "page", {1000, 0, 6});
    auto& c = w.add<Camera>(page);
    c.renderTarget = "gpu-page";
    c.renderTargetSize = {128, 64};
    c.projection = Projection::Perspective;
    w.add<Light>(make(w, "sun", {0, 8, 0})).type = LightType::Directional;
    add_mesh(w, "cube", {999, 0, 0}, Color::hex(0x4080c0));
    w.info(add_mesh(w, "cube", {1001, 0, 0}, Color::hex(0xc06040))).tags = {"secret"};
    auto& screen = w.add<Sprite>(make(w, "screen"));
    screen.texture = "target:gpu-page";
    screen.size = {128, 64};
    if (!supported(g, w)) return;
    w.get<Camera>(page)->hideTags = Json::array({"secret"});
    const Image cpu = shot(g, w, false);
    check_same(cpu, shot(g, w, true));
    CHECK(g.renderer.stats().gpuInstances == 0);
}

TEST_CASE("gpu scene: baked probes keep on the CPU the meshes that read them, from the frame they arrive") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    World w;
    add_view(w);
    w.settings().ambientLight = Color{0, 0, 0, 1};
    add_mesh(w, "sphere", {-1.2f, 0, 0}, Color::white());
    add_mesh(w, "cube", {1.2f, 0, 0}, Color::white());
    const Entity flat = add_mesh(w, "cube", {0, 1.6f, 0}, Color::white());
    w.get<MeshRenderer>(flat)->receiveGI = false;  // reads no probe: a record holds it
    if (!supported(g, w)) return;
    g.renderer.set_gpu_driven(true);
    frames(g, w);
    const Image before = g.render(w);
    CHECK(g.renderer.stats().gpuInstances == 3);
    bake_probes(w);  // no asset is reloaded and no MeshRenderer changes
    const Image driven = g.render(w);
    CHECK(g.renderer.stats().gpuInstances == 1);
    CHECK(stayed(g) == nlohmann::json{{"bakedLight", 2}});
    CHECK(diff_images(before, driven, 0.0f).maxError > 0.1);  // the probes light the meshes
    check_same(shot(g, w, false), driven);
    w.settings().lightmaps.clear();
    g.renderer.set_gpu_driven(true);
    frames(g, w);
    CHECK(g.renderer.stats().gpuInstances == 3);
    CHECK(stayed(g).is_null());
}

TEST_CASE("gpu scene: each mesh that needs what a record does not hold stays on the CPU, the rest go by the GPU") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    World w;
    const Entity cam = add_view(w);
    w.settings().ambientLight = Color{0.3f, 0.3f, 0.3f, 1};
    add_mesh(w, "plane", {0, -1.5f, 0}, Color::hex(0x909090), 12.0f);
    const Entity plain = add_mesh(w, "cube", {-2.4f, 0, 0}, Color::hex(0x4080c0));
    add_mesh(w, "cube", {-1.2f, 0, 0}, Color{0.9f, 0.2f, 0.2f, 0.5f});  // blended
    const Entity lit = add_mesh(w, "cube", {0, 0, 0}, Color::white());  // with a lightmap of its own
    const Entity secret = add_mesh(w, "cube", {1.2f, 0, 0}, Color::hex(0x60a060));
    w.info(secret).tags = {"secret"};
    const Entity group = make(w, "group", {2.4f, 0, 0});
    w.add<LodGroup>(group).thresholds.push_back(20.0f);
    for (const char* shape : {"cube", "sphere"}) {
        const Entity kid = add_mesh(w, shape, {0, 0, 0}, Color::hex(0xc0c040));
        w.set_parent(kid, group);
    }
    bake_one_lightmap(w, lit);
    if (!supported(g, w)) return;
    const Entity probe = make(w, "probe", {0, 0, 0});
    auto& rp = w.add<ReflectionProbe>(probe);
    rp.mode = ProbeMode::Realtime;
    rp.update = ProbeUpdate::OnDemand;  // captured once: the picture holds still
    rp.boxSize = {10, 10, 10};
    rp.hideTags = Json::array({"secret"});  // what a capture leaves out is drawn by the CPU
    const auto both = [&] {
        const Image cpu = shot(g, w, false);
        CHECK(frames(g, w).rgba == cpu.rgba);  // the picture holds still: a difference below is the GPU path's
        g.renderer.set_gpu_driven(true);
        const Image driven = frames(g, w);
        check_same(cpu, driven);
    };
    frames(g, w, 16);  // the probe is captured
    both();
    CHECK(g.renderer.stats().gpuInstances == 2);
    CHECK(stayed(g) == nlohmann::json{{"blended", 1}, {"captureTags", 1}, {"lightmap", 1}, {"lodGroup", 2}});
    w.get<Transform>(cam)->position = {0, 6, 30};  // past the threshold of the group
    w.get<Transform>(cam)->rotation = {-11, 0, 0};
    both();
    // A record put under a LodGroup is the CPU's from that frame, and a record again when it leaves.
    w.set_parent(plain, group);
    g.render(w);
    CHECK(g.renderer.stats().gpuInstances == 1);
    CHECK(stayed(g)["lodGroup"] == 3);
    w.set_parent(plain, kNullEntity);
    both();
    CHECK(g.renderer.stats().gpuInstances == 2);
}

TEST_CASE("gpu scene: reflection probes are picked per mesh, the records pick what the CPU path picks") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    {
        World w;
        build_scene(w);
        if (!supported(g, w) || !g.renderer.supports("floatTargets")) return;
    }
    // A new world of each path: captures are spread over frames.
    const auto run = [&](bool driven) {
        g.renderer.set_gpu_driven(driven);
        World w;
        build_scene(w);
        const Entity probe = make(w, "probe", {3, 1, 2});
        auto& rp = w.add<ReflectionProbe>(probe);
        rp.mode = ProbeMode::Realtime;
        rp.boxSize = {7, 5, 8};
        rp.clear = ProbeClear::Color;
        rp.clearColor = Color{0.8f, 0.1f, 0.6f, 1};
        const Entity mover = add_mesh(w, "sphere", {2.0f, 1.2f, 4.0f}, Color::white(), 1.4f);
        w.get<MeshRenderer>(mover)->metallic = 1.0f;
        w.get<MeshRenderer>(mover)->roughness = 0.1f;
        std::vector<Image> shots{frames(g, w, 20)};
        CHECK((g.renderer.stats().gpuInstances > 400) == driven);
        w.get<Transform>(mover)->position = {-4.0f, 1.2f, 4.0f};  // out of the box: another pick, another variant
        shots.push_back(frames(g, w, 20));
        return shots;
    };
    const std::vector<Image> cpu = run(false), driven = run(true);
    check_same(cpu[0], driven[0]);
    check_same(cpu[1], driven[1]);
}

// The faces of a realtime probe are spread over frames and the schedule is the renderer's own, so each path gets a renderer
// of its own: in a shared one the second run would capture on other frames and reflect another moment.
TEST_CASE("gpu scene: a realtime probe reflects a moving object as on the CPU path") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    {
        World w;
        build_scene(w);
        if (!supported(g, w) || !g.renderer.supports("floatTargets")) return;
    }
    for (const ProbeUpdate update : {ProbeUpdate::EveryFrame, ProbeUpdate::TimeSliced}) {
        CAPTURE(int(update));
        std::vector<Image> pictures[2];
        std::vector<std::vector<float>> captures[2];
        for (const bool driven : {false, true}) {
            Own o(g);
            REQUIRE(o.ok);
            o.r.set_gpu_driven(driven);
            World w;
            add_view(w);
            const Entity probe = make(w, "probe", {0, 0, 0});
            auto& rp = w.add<ReflectionProbe>(probe);
            rp.mode = ProbeMode::Realtime;
            rp.update = update;
            rp.boxSize = {6, 6, 6};
            rp.blendDistance = 2.0f;
            rp.clear = ProbeClear::Color;
            rp.clearColor = Color{0.8f, 0.1f, 0.6f, 1};
            const Entity mover = add_mesh(w, "sphere", {1.5f, 0, 0}, Color::white(), 1.4f);
            w.get<MeshRenderer>(mover)->metallic = 1.0f;
            w.get<MeshRenderer>(mover)->roughness = 0.2f;
            o.frames(w, 20);
            for (int k = 1; k <= 12; ++k) {  // out of the probe's blend band, then at rest
                const float at = float(std::min(k, 8));
                w.get<Transform>(mover)->position = {1.5f + at * 0.2f, at * 0.15f, 0};
                pictures[driven].push_back(o.frames(w, 1));
                render::ProbeTile tile;
                REQUIRE(render::renderer_probe_tile(o.r, probe.bits(), tile));
                std::vector<float> texels;
                std::string error;
                REQUIRE(render::renderer_read_probe_atlas(o.r, tile.x, tile.y, tile.resolution, tile.resolution, texels,
                                                          &error));
                captures[driven].push_back(std::move(texels));
            }
            CHECK((o.r.stats().gpuInstances > 0) == driven);
        }
        CHECK(captures[0].front() != captures[0].back());  // the capture does follow the object
        for (std::size_t k = 0; k < pictures[0].size(); ++k) {
            CAPTURE(k);
            CHECK(captures[0][k] == captures[1][k]);
            check_same(pictures[0][k], pictures[1][k]);
        }
    }
}

TEST_CASE("gpu scene: render.gpuDriven toggled in a running game, the realtime probe is right within one round") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    {
        World w;
        build_scene(w);
        if (!supported(g, w) || !g.renderer.supports("floatTargets")) return;
    }
    for (const ProbeUpdate update : {ProbeUpdate::EveryFrame, ProbeUpdate::TimeSliced}) {
        CAPTURE(int(update));
        World w;
        add_view(w);
        const Entity probe = make(w, "probe", {0, 0, 0});
        auto& rp = w.add<ReflectionProbe>(probe);
        rp.mode = ProbeMode::Realtime;
        rp.update = update;
        rp.boxSize = {6, 6, 6};
        rp.blendDistance = 2.0f;
        rp.clear = ProbeClear::Color;
        rp.clearColor = Color{0.8f, 0.1f, 0.6f, 1};
        const Entity mover = add_mesh(w, "sphere", {1.5f, 0, 0}, Color::white(), 1.4f);
        w.get<MeshRenderer>(mover)->metallic = 1.0f;
        const auto atlas = [&](Renderer& r) {
            render::ProbeTile tile;
            REQUIRE(render::renderer_probe_tile(r, probe.bits(), tile));
            std::vector<float> texels;
            std::string error;
            REQUIRE(
                render::renderer_read_probe_atlas(r, tile.x, tile.y, tile.resolution, tile.resolution, texels, &error));
            return texels;
        };
        // A frame draws at most the face budget (2 here, probe_report "faceBudget") and a tile is filtered when its sixth
        // face is in: a change made in the middle of a round is in the tile when the next round ends.
        const int round = update == ProbeUpdate::TimeSliced ? 11 : 5;
        Own toggled(g);
        REQUIRE(toggled.ok);
        toggled.frames(w, 20);
        std::vector<float> before = atlas(toggled.r);
        int step = 0;
        for (const bool driven : {true, false, true}) {
            CAPTURE(driven);
            ++step;
            w.get<Transform>(mover)->position = {1.5f + 0.4f * float(step), 0.3f * float(step), 0};
            toggled.frames(w, 2);  // in the middle of a round
            toggled.r.set_gpu_driven(driven);
            toggled.frames(w, round);
            const std::vector<float> got = atlas(toggled.r);
            CHECK((toggled.r.stats().gpuInstances > 0) == driven);
            Own plain(g);  // one that drew this world on this path from its first frame
            REQUIRE(plain.ok);
            plain.r.set_gpu_driven(driven);
            plain.frames(w, 20);
            CHECK(got == atlas(plain.r));
            CHECK(got != before);  // the capture does follow the object
            before = got;
        }
    }
}

TEST_CASE("gpu scene: the capture lists of a frame share a staging buffer, however many faces it draws") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    World w;
    build_scene(w);
    if (!supported(g, w) || !g.renderer.supports("floatTargets")) return;
    Own o(g);
    REQUIRE(o.ok);
    o.r.set_gpu_driven(true);
    const Entity e = make(w, "gi", {0, 1.5f, 0});
    auto& gi = w.add<RealtimeGI>(e);
    gi.size = {12, 3, 12};
    gi.spacing = 2.0f;
    gi.probesPerFrame = 32;  // 192 capture faces a frame, each with its views and arguments to upload
    o.frames(w, 6);
    CHECK(o.r.stats().gpuInstances > 400);
    render::GpuScene* scene = RendererTestAccess::gpu_scene(o.r);
    REQUIRE(scene);
    CHECK(scene->staging_buffers() < 16);
}

TEST_CASE("gpu scene: realtime GI and probe volumes light the records as they light the CPU path") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    {
        World w;
        build_scene(w);
        if (!supported(g, w) || !g.renderer.supports("floatTargets")) return;
    }
    for (const bool volume : {false, true}) {
        CAPTURE(volume);
        const auto run = [&](bool driven) {
            Own o(g);
            REQUIRE(o.ok);
            o.r.set_gpu_driven(driven);
            World w;
            build_scene(w);
            const Entity e = make(w, "gi", {0, 1.5f, 0});
            if (volume) {
                auto& v = w.add<ProbeVolumeComponent>(e);
                v.mode = ProbeVolumeMode::Realtime;
                v.size = {12, 3, 12};
            } else {
                auto& gi = w.add<RealtimeGI>(e);
                gi.size = {12, 3, 12};
                gi.spacing = 4.0f;
                gi.probesPerFrame = 16;
            }
            const Image img = o.frames(w, 24);  // 16 probes a frame: 96 capture faces
            CHECK((o.r.stats().gpuInstances > 400) == driven);
            return img;
        };
        check_same(run(false), run(true));
    }
}

TEST_CASE("gpu scene: a rebase of the floating origin adds no motion to the records") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    bool able = true;
    // The frame of the rebase, of a new world each time.
    const auto run = [&](bool driven) {
        World w;
        build_scene(w);
        if (driven && !(able = supported(g, w))) return Image{};
        auto& p = w.add<PostProcess>(make(w, "post"));
        p.motionBlurEnabled = true;
        p.motionBlurIntensity = 1.0f;
        g.renderer.set_gpu_driven(driven);
        for (int frame = 0; frame < 3; ++frame) g.render(w, 1.0f / 60.0f);
        const std::uint64_t shifts = RendererTestAccess::origin_shifts(g.renderer);
        w.rebase(Vec3{256.0f, 0.0f, 0.0f});
        CHECK(RendererTestAccess::origin_shifts(g.renderer) == shifts + 1);
        const Image img = g.render(w, 1.0f / 60.0f);
        CHECK((g.renderer.stats().gpuInstances > 0) == driven);
        return img;
    };
    const Image cpu = run(false);
    const Image driven = run(true);
    if (able) check_same(cpu, driven);
}

TEST_CASE("gpu scene: a buffer that cannot be made is said once, and the CPU path draws from then on") {
    Recorded recorded;
    World w;
    add_view(w);
    add_mesh(w, "cube", {0, 0, 0}, Color::white());
    int warnings = 0;
    const int sink = add_log_sink([&](const LogEntry& e) {
        warnings += e.level == LogLevel::Warn && e.message.find("render.gpuDriven") != std::string::npos ? 1 : 0;
    });
    recorded.dev->fail_next_make_buffer("gpu-scene-instances", 1);
    recorded.renderer.set_gpu_driven(true);
    for (int i = 0; i < 4; ++i) recorded.frame(w);
    remove_log_sink(sink);
    CHECK(warnings == 1);
    CHECK(recorded.renderer.stats().gpuInstances == 0);
    CHECK(recorded.renderer.stats().meshes == 1);
}

namespace {

// The picture of each step of a movement, `pose(k)` placing what moves, after some frames at pose 0. `path(k)`: whether
// render.gpuDriven is on in step k. Motion blur shows the motion vectors.
std::vector<Image> motion(Gfx& g, World& w, const std::function<void(int)>& pose, const std::function<bool(int)>& path,
                          int steps = 6, int warm = 3) {
    pose(0);
    g.renderer.set_gpu_driven(path(0));
    for (int i = 0; i < warm; ++i) g.render(w, 1.0f / 60.0f);
    std::vector<Image> out;
    for (int k = 1; k <= steps; ++k) {
        pose(k);
        g.renderer.set_gpu_driven(path(k));
        out.push_back(g.render(w, 1.0f / 60.0f));
    }
    return out;
}

void add_motion_blur(World& w) {
    auto& p = w.add<PostProcess>(make(w, "post"));
    p.motionBlurEnabled = true;
    p.motionBlurIntensity = 1.0f;
}

bool on_cpu(int) { return false; }
bool on_gpu(int) { return true; }

}  // namespace

TEST_CASE("gpu scene: a probe with hideTags and thousands of records, judged by the jobs") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    const bool threads = jobs::threads_supported();
    if (threads) REQUIRE(jobs::start(jobs::Settings::threads(8)).ok());
    struct Stop {
        bool on;
        ~Stop() {
            if (on) jobs::stop();
        }
    } stop{threads};
    World w;
    const Entity cam = make(w, "cam", {0, 25, 30});
    w.add<Camera>(cam).projection = Projection::Perspective;
    w.get<Transform>(cam)->rotation = {-30, 0, 0};
    w.add<Light>(make(w, "sun", {0, 8, 0})).type = LightType::Directional;
    const Entity probe = make(w, "probe", {0, 2, 0});
    auto& rp = w.add<ReflectionProbe>(probe);
    rp.mode = ProbeMode::Realtime;
    rp.boxSize = {30, 10, 30};
    rp.hideTags = Json::array({"secret"});
    Entity group{};
    for (int i = 0; i < 20000; ++i) {
        if (i % 200 == 0) group = make(w, "group");
        const Entity e = add_mesh(w, "cube", {float(i % 142 - 71) * 1.2f, 0, 15.0f - float(i / 142) * 1.2f},
                                  i % 2 ? Color::hex(0x4080c0) : Color::hex(0xc06040));
        w.set_parent(e, group);  // a chain for the mask to walk
        if (i % 1000 == 7) w.info(e).tags = {"secret"};
    }
    if (!supported(g, w) || !g.renderer.supports("floatTargets")) return;
    const Image cpu = shot(g, w, false);
    g.renderer.set_gpu_driven(true);
    check_same(cpu, frames(g, w, 8));
    CHECK(g.renderer.stats().gpuInstances == 19980);
    CHECK(stayed(g) == nlohmann::json{{"captureTags", 20}});
}

TEST_CASE("gpu scene: a mesh keeps its motion vector with baked probes, and from one path to the other") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    World w;
    add_view(w);
    add_motion_blur(w);
    add_mesh(w, "cube", {-1.6f, -1.2f, 0}, Color::white(), 0.8f);                      // still, in the probes' box
    const Entity free = add_mesh(w, "cube", {1.8f, 0, 0}, Color::white(), 0.8f);       // never near a probe
    const Entity crosses = add_mesh(w, "sphere", {0, 1.2f, 0}, Color::white(), 0.8f);  // in and out of the box
    bake_probes(w, {2, 8, 4}, 1.0f, {-2, 0, 0});                                       // x in [-3, -1]
    if (!supported(g, w)) return;
    const auto pose = [&](int k) {
        w.get<Transform>(free)->position = {1.8f, float(k) * 0.2f, 0};
        w.get<Transform>(crosses)->position = {-2.0f + float(k < 4 ? k : 8 - k) * 0.6f, 1.2f, 0};
    };
    const std::vector<Image> cpu = motion(g, w, pose, on_cpu, 8);
    const std::vector<Image> driven = motion(g, w, pose, on_gpu, 8);
    CHECK(g.renderer.stats().gpuInstances >= 1);
    for (std::size_t k = 0; k < cpu.size(); ++k) {
        CAPTURE(k);
        check_same(cpu[k], driven[k]);
    }
    // The path itself turned on and off under meshes that move.
    const std::vector<Image> mixed = motion(g, w, pose, [](int k) { return (k / 2) % 2 == 1; }, 8);
    for (std::size_t k = 0; k < cpu.size(); ++k) {
        CAPTURE(k);
        check_same(cpu[k], mixed[k]);
    }
}

TEST_CASE("gpu scene: a mesh keeps its motion vector when its reflection probes change") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    {
        World w;
        build_scene(w);
        if (!supported(g, w) || !g.renderer.supports("floatTargets")) return;
    }
    // Moving in the blend band of a probe, then the probe itself moving.
    for (const bool probeMoves : {false, true}) {
        CAPTURE(probeMoves);
        const auto run = [&](bool driven) {
            World w;
            add_view(w);
            add_motion_blur(w);
            const Entity probe = make(w, "probe", {0, 0, 0});
            auto& rp = w.add<ReflectionProbe>(probe);
            rp.mode = ProbeMode::Realtime;
            rp.boxSize = {6, 6, 6};
            rp.blendDistance = 2.0f;
            rp.update = ProbeUpdate::OnDemand;  // one capture: the pictures differ by the mesh alone
            rp.clear = ProbeClear::Color;
            rp.clearColor = Color{0.8f, 0.1f, 0.6f, 1};
            const Entity mover = add_mesh(w, "sphere", {1.5f, 0, 0}, Color::white(), 1.4f);
            w.get<MeshRenderer>(mover)->metallic = 1.0f;
            w.get<MeshRenderer>(mover)->roughness = 0.2f;
            const auto pose = [&](int k) {
                w.get<Transform>(mover)->position = {probeMoves ? 1.5f : 1.5f + float(k) * 0.2f, float(k) * 0.15f, 0};
                w.get<Transform>(probe)->position = {probeMoves ? float(k) * -0.2f : 0.0f, 0, 0};
            };
            return motion(g, w, pose, [driven](int) { return driven; }, 6, 20);
        };
        const std::vector<Image> cpu = run(false), driven = run(true);
        CHECK(g.renderer.stats().gpuInstances == 1);
        for (std::size_t k = 0; k < cpu.size(); ++k) {
            CAPTURE(k);
            check_same(cpu[k], driven[k]);
        }
    }
}

TEST_CASE("gpu scene: the motion history does not grow while no camera asks for velocity") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    World w;
    add_view(w);
    std::vector<Entity> cubes;
    for (int i = 0; i < 40; ++i)
        cubes.push_back(
            add_mesh(w, "cube", {float(i % 8) * 0.5f - 2, float(i / 8) * 0.5f - 1, 0}, Color::white(), 0.3f));
    if (!supported(g, w)) return;
    g.renderer.set_gpu_driven(true);
    frames(g, w, 3);
    for (const Entity e : cubes) {
        w.get<MeshRenderer>(e)->transmission = 0.9f;  // off the path: its history is handed to the CPU path's
        g.render(w);
        CHECK(RendererTestAccess::motion_histories(g.renderer) <= 2);
    }
    CHECK(g.renderer.stats().gpuInstances == 0);
}

TEST_CASE("gpu scene: a probe that moves judges again only the records whose pick changed") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    World w;
    const Entity cam = make(w, "cam", {0, 40, 40});
    w.add<Camera>(cam).projection = Projection::Perspective;
    w.get<Transform>(cam)->rotation = {-45, 0, 0};
    w.add<Light>(make(w, "sun", {0, 8, 0})).type = LightType::Directional;
    const Entity probe = make(w, "probe", {0.25f, 0, 0});
    auto& rp = w.add<ReflectionProbe>(probe);
    rp.mode = ProbeMode::Realtime;
    rp.boxSize = {20, 10, 200};  // the columns at x = -9 to 10
    rp.blendDistance = 0.0f;
    for (int i = 0; i < 10000; ++i)
        add_mesh(w, "cube", {float(i % 100 - 50), 0, float(i / 100 - 50)}, Color::hex(0xc0c0c0), 0.5f);
    if (!supported(g, w) || !g.renderer.supports("floatTargets")) return;
    g.renderer.set_gpu_driven(true);
    frames(g, w, 20);
    render::GpuScene* scene = RendererTestAccess::gpu_scene(g.renderer);
    REQUIRE(scene);
    CHECK(scene->rejudged() == 0);
    w.get<Transform>(probe)->position.x = 0.3f;  // the same meshes inside
    g.render(w);
    CHECK(scene->rejudged() == 0);
    w.get<Transform>(probe)->position.x = 1.3f;  // one column leaves and one enters
    g.render(w);
    CHECK(scene->rejudged() == 200);
    CHECK(g.renderer.stats().gpuInstances == 10000);
    const Image driven = frames(g, w, 20);
    CHECK(scene->rejudged() == 0);
    check_same(shot(g, w, false), driven);
}

TEST_CASE("gpu scene: another lightmap set is another judgement, wherever the set lives in memory") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    World w;
    add_view(w);
    w.settings().ambientLight = Color{0.2f, 0.2f, 0.2f, 1};
    const Entity a = add_mesh(w, "cube", {-1.2f, 0, 0}, Color::white());
    const Entity b = add_mesh(w, "cube", {1.2f, 0, 0}, Color::white());
    if (!supported(g, w)) return;
    bake_one_lightmap(w, b, "gpu_set_b");
    bake_one_lightmap(w, a, "gpu_set_a");
    const auto use = [&](int set) {
        w.settings().lightmaps = set ? "scenes/gpu_set_b.lightmap.json" : "scenes/gpu_set_a.lightmap.json";
    };
    std::vector<Image> cpu;
    for (int set = 0; set < 2; ++set) {
        use(set);
        cpu.push_back(shot(g, w, false));
    }
    // The path stays on across the changes: the record of the mesh the new set covers must be judged again.
    g.renderer.set_gpu_driven(true);
    std::uint64_t asked = 0;
    for (int i = 0; i < 6; ++i) {
        CAPTURE(i);
        use(i % 2);
        check_same(cpu[std::size_t(i % 2)], frames(g, w));
        CHECK(g.renderer.stats().gpuInstances == 1);
        // The judgement is keyed by the set's serial, a count of loads. The pictures alone would not notice a key made
        // of the set's address unless the allocator happened to hand the same one to the next set.
        render::GpuScene* scene = RendererTestAccess::gpu_scene(g.renderer);
        REQUIRE(scene);
        const std::uint64_t now = scene->lightmaps_asked();
        CHECK(now > asked);
        if (asked) CHECK(now - asked < 16);
        asked = now;
    }
}

TEST_CASE("gpu scene: more probe picks than there are variants leaves the rest on the CPU path") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    World w;
    const Entity cam = make(w, "cam", {-8, 18, 6});
    w.add<Camera>(cam).projection = Projection::Perspective;
    w.get<Transform>(cam)->rotation = {-55, 0, 0};
    w.add<Light>(make(w, "sun", {0, 8, 0})).type = LightType::Directional;
    // Two probes whose weights change, one along x and the other along z, over the grid.
    for (int i = 0; i < 2; ++i) {
        const Entity probe = make(w, "probe", i ? Vec3{0, 0, -16} : Vec3{-16, 0, 0});
        auto& rp = w.add<ReflectionProbe>(probe);
        rp.mode = ProbeMode::Realtime;
        rp.boxSize = i ? Vec3{200, 100, 32} : Vec3{32, 100, 200};
        rp.blendDistance = 16.0f;
        rp.update = ProbeUpdate::OnDemand;
        rp.clear = ProbeClear::Color;
        rp.clearColor = i ? Color{0.1f, 0.6f, 0.2f, 1} : Color{0.8f, 0.1f, 0.6f, 1};
    }
    std::vector<Entity> cubes;
    for (int i = 0; i < 1600; ++i) {
        cubes.push_back(add_mesh(w, "cube", {float(i % 40) * -0.4f, 0, float(i / 40) * -0.4f}, Color::white(), 0.3f));
        w.get<MeshRenderer>(cubes.back())->metallic = 1.0f;
    }
    if (!supported(g, w) || !g.renderer.supports("floatTargets")) return;
    g.renderer.set_gpu_driven(true);
    const Image driven = frames(g, w, 20);
    CHECK(g.renderer.stats().gpuInstances > 0);
    CHECK(g.renderer.stats().gpuInstances < 1600);
    CHECK(stayed(g).contains("full"));
    check_same(shot(g, w, false), driven);
    // Every pick changes: the variants the records leave are taken again.
    g.renderer.set_gpu_driven(true);
    frames(g, w, 3);
    for (const Entity e : cubes) w.get<Transform>(e)->position.x -= 0.21f;
    const Image moved = frames(g, w, 3);
    CHECK(g.renderer.stats().gpuInstances > 400);
    check_same(shot(g, w, false), moved);
}

namespace {

// build_scene with what a ray asks of a mesh beside its picture: meshes that glow, one of them tinted, and a mirror.
Scene build_ray_scene(World& w) {
    Scene s = build_scene(w);
    for (int i = 0; i < 3; ++i) {
        const Entity e = add_mesh(w, "cube", {-2.5f + 2.5f * float(i), 0.3f, 1.0f}, Color::white(), 0.8f);
        auto& mr = *w.get<MeshRenderer>(e);
        mr.emissive = i ? Color::hex(0xff8020) : Color::hex(0x20ff80);
        mr.emissiveStrength = 2.0f;
        if (i == 2) mr.tint = Color{0.3f, 0.5f, 1.0f, 1};
        s.cubes.push_back(e);
        ++s.records;
    }
    const Entity mirror = add_mesh(w, "cube", {0.0f, 0.8f, -1.5f}, Color::hex(0xe0e0e0), 1.0f);
    w.get<Transform>(mirror)->scale = {6.0f, 2.0f, 0.2f};
    w.get<MeshRenderer>(mirror)->metallic = 1.0f;
    w.get<MeshRenderer>(mirror)->roughness = 0.02f;
    s.cubes.push_back(mirror);
    ++s.records;
    return s;
}

// What rays are given of the records follows the scene: cubes move, one leaves, one changes its colour and its glow.
void change_ray_scene(World& w, const Scene& s) {
    for (std::size_t i = 0; i < 8; ++i) w.get<Transform>(s.cubes[i * 3])->position.y += 0.6f;
    w.destroy(s.cubes[1]);
    auto& mr = *w.get<MeshRenderer>(s.cubes[2]);
    mr.color = Color::hex(0x3060ff);
    mr.emissive = Color::hex(0xff2060);
    mr.emissiveStrength = 1.5f;
}

}  // namespace

// Rays keep a history from frame to frame (noise, filtered and cached light) that nothing but a new renderer clears, so
// each path is drawn by one of its own, through the same frames: then the two pictures are comparable pixel by pixel.
TEST_CASE("gpu scene: ray tracing sees the records as it sees the CPU path's meshes") {
    if (!RendererTestAccess::device(gfx().renderer)->features().rayQuery) {
        MESSAGE("skipped: no ray queries here");
        return;
    }
    render::RayTracingSettings rt;
    rt.enabled = true;
    rt.shadows = render::RtShadows::Hard;
    rt.reflections = true;
    Image pictures[2], none;
    std::uint32_t instances[2]{}, candidates[2]{};
    std::size_t glows[2]{}, glowsLeft[2]{};
    for (const bool driven : {false, true}) {
        CAPTURE(driven);
        Gfx g;
        REQUIRE_MESSAGE(g.ok, g.error);
        g.renderer.set_ray_tracing(rt);
        World w;
        const Scene s = build_ray_scene(w);
        if (!supported(g, w)) return;  // in both runs: they draw the same frames
        shot(g, w, driven);
        change_ray_scene(w, s);
        pictures[driven] = frames(g, w, 8);
        CHECK((g.renderer.stats().gpuInstances > 0) == driven);
        instances[driven] = RendererTestAccess::rt_scene(g.renderer)->stats().instances;
        candidates[driven] = RendererTestAccess::rt_scene(g.renderer)->stats().candidates;
        // What glows is in the grid of lights, which only the path tracer asks for here.
        render::PathTracerSettings pt;
        pt.enabled = true;
        g.renderer.set_path_tracer(pt);
        frames(g, w);
        glows[driven] = RendererTestAccess::light_grid(g.renderer)->input.glows.size();
        // Kept from frame to frame, and made again when the records change.
        w.destroy(s.cubes[s.cubes.size() - 2]);  // one that glows
        frames(g, w);
        glowsLeft[driven] = RendererTestAccess::light_grid(g.renderer)->input.glows.size();
        if (driven) {
            g.renderer.set_path_tracer({});
            g.renderer.set_ray_tracing({});
            none = frames(g, w);
        }
    }
    CHECK(instances[0] > 400);
    CHECK(instances[1] == instances[0]);
    CHECK(candidates[1] == candidates[0]);
    CHECK(glows[0] >= 4);
    CHECK(glows[1] == glows[0]);
    CHECK(glowsLeft[0] < glows[0]);
    CHECK(glowsLeft[1] == glowsLeft[0]);
    check_same(pictures[0], pictures[1]);
    CHECK(diff_images(none, pictures[1], 0.0f).maxError > 0.05);  // the rays do change this picture
}

// A character moving among still meshes: the records are not read again, their instances stay at the front of the TLAS
// and only the lists' are made again.
TEST_CASE("gpu scene: rays with a skinned mesh among the records read them once, and see what the CPU path sees") {
    if (!RendererTestAccess::device(gfx().renderer)->features().rayQuery) {
        MESSAGE("skipped: no ray queries here");
        return;
    }
    std::ifstream in(std::string(FA_REPO_ROOT) + "/engine/render/tests/data/skinned_two_bone.gltf", std::ios::binary);
    const std::string rigText((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    REQUIRE(!rigText.empty());
    render::RayTracingSettings rt;
    rt.enabled = true;
    rt.shadows = render::RtShadows::Hard;
    rt.reflections = true;
    Image moving[2], changed[2], traced[2];
    std::uint32_t instances[2]{};
    for (const bool driven : {false, true}) {
        CAPTURE(driven);
        Gfx g;
        REQUIRE_MESSAGE(g.ok, g.error);
        REQUIRE(fs::write_text("assets/rig.gltf", rigText).ok());
        g.renderer.set_ray_tracing(rt);
        World w;
        const Scene s = build_ray_scene(w);
        const auto add_rig = [&](Vec3 at) {
            const Entity rig = make(w, "rig", at);
            w.add<MeshRenderer>(rig).mesh = "assets/rig.gltf";
            w.add<Animator>(rig).clip = "Bend";
        };
        add_rig({0, 0.2f, 5.0f});
        if (!supported(g, w)) return;  // in both runs: they draw the same frames
        const auto step = [&](int n) {
            Image img;
            for (int i = 0; i < n; ++i) {
                update_animators(w, 1.0f / 30.0f);
                img = g.render(w);
            }
            return img;
        };
        g.renderer.set_gpu_driven(driven);
        step(8);
        const render::RtScene& scene = *RendererTestAccess::rt_scene(g.renderer);
        CHECK(scene.stats().skinnedInstances == 1);
        const std::uint64_t walked = scene.records_walked();
        moving[driven] = step(6);
        CHECK((g.renderer.stats().gpuInstances > 0) == driven);
        CHECK(scene.records_walked() == walked);
        // Records that change are read again, and more of the lists' go behind them.
        change_ray_scene(w, s);
        add_rig({1.5f, 0.2f, 5.0f});
        changed[driven] = step(8);
        CHECK((scene.records_walked() > walked) == driven);
        instances[driven] = scene.stats().instances;
        CHECK(scene.stats().skinnedInstances == 2);
        CHECK(scene.stats().surfaceInstances == instances[driven]);
        // The records' marks of the grid of lights, which only the path tracer asks for here.
        render::PathTracerSettings pt;
        pt.enabled = true;
        g.renderer.set_path_tracer(pt);
        step(4);
        const std::uint64_t whole = scene.records_walked();
        traced[driven] = step(3);
        CHECK(scene.records_walked() == whole);
        g.renderer.set_path_tracer({});
        g.renderer.set_ray_tracing({});
    }
    CHECK(instances[0] > 400);
    CHECK(instances[1] == instances[0]);
    check_same(moving[0], moving[1]);
    check_same(changed[0], changed[1]);
    check_same(traced[0], traced[1]);
}

TEST_CASE("gpu scene: the software rays' world holds the records as it holds the CPU path's meshes") {
    if (!gfx().renderer.supports("softwareRays")) {
        MESSAGE("skipped: this backend does not run softwareRays (render.supports)");
        return;
    }
    Image pictures[2];
    int instances[2]{};
    for (const bool driven : {false, true}) {
        CAPTURE(driven);
        Gfx g;
        REQUIRE_MESSAGE(g.ok, g.error);
        World w;
        const Scene s = build_ray_scene(w);
        w.settings().softwareRays = SoftwareRays::On;
        if (!supported(g, w)) return;
        shot(g, w, driven);
        change_ray_scene(w, s);
        pictures[driven] = frames(g, w, 8);
        CHECK((g.renderer.stats().gpuInstances > 0) == driven);
        instances[driven] = RendererTestAccess::soft_rays(g.renderer)->stats().instances;
    }
    CHECK(instances[0] > 10);
    CHECK(instances[1] == instances[0]);
    check_same(pictures[0], pictures[1]);
}

TEST_CASE("gpu scene: the records the rays are given do not outlive their frame") {
    if (!gfx().renderer.supports("softwareRays")) {
        MESSAGE("skipped: this backend does not run softwareRays (render.supports)");
        return;
    }
    // A record points into the world and into the assets: a capture, which gathers its own meshes, must find none left
    // over from a frame, whether an entity of that frame is gone or the world is another one.
    Image destroyed[2], other[2];
    for (const bool driven : {false, true}) {
        CAPTURE(driven);
        Gfx g;
        REQUIRE_MESSAGE(g.ok, g.error);
        World w;
        const Scene s = build_ray_scene(w);
        w.settings().softwareRays = SoftwareRays::On;
        World second;
        const Entity camera = make(second, "cam", {0, 6, 12});
        second.add<Camera>(camera).projection = Projection::Perspective;
        second.get<Transform>(camera)->rotation = {-28, 0, 0};
        second.settings().softwareRays = SoftwareRays::On;
        add_mesh(second, "plane", {0, 0, 0}, Color::white(), 12.0f);
        add_mesh(second, "cube", {0, 0.5f, 0}, Color::hex(0x3060ff), 1.0f);
        if (!supported(g, w)) return;
        shot(g, w, driven);
        CHECK(RendererTestAccess::soft_rays(g.renderer)->stats().instances > 10);
        CHECK(RendererTestAccess::ray_records(g.renderer) == 0);
        const auto capture = [&](World& world, Entity cam, Image& out) {
            Renderer::CameraCapture spec;
            spec.camera = cam;
            spec.width = 160;
            spec.height = 90;
            std::string error;
            REQUIRE_MESSAGE(g.renderer.capture_camera(world, spec, out, &error), error);
            CHECK(RendererTestAccess::ray_records(g.renderer) == 0);
        };
        w.destroy(s.cubes[s.cubes.size() - 2]);  // one that glows
        capture(w, s.camera, destroyed[driven]);
        frames(g, w);
        capture(second, camera, other[driven]);
    }
    check_same(destroyed[0], destroyed[1]);
    check_same(other[0], other[1]);
}

TEST_CASE("gpu scene: the gather's rays have the records though softwareRays is off") {
    if (!gfx().renderer.supports("giGather")) {
        MESSAGE("skipped: this backend does not draw the gather (render.supports)");
        return;
    }
    Image pictures[2];
    int instances[2]{};
    for (const bool driven : {false, true}) {
        CAPTURE(driven);
        Gfx g;
        REQUIRE_MESSAGE(g.ok, g.error);
        World w;
        const Scene s = build_ray_scene(w);
        w.settings().globalIllumination = GlobalIllumination::Gather;
        w.settings().softwareRays = SoftwareRays::Off;
        if (!supported(g, w)) return;
        shot(g, w, driven);
        change_ray_scene(w, s);
        pictures[driven] = frames(g, w, 8);
        CHECK((g.renderer.stats().gpuInstances > 0) == driven);
        instances[driven] = RendererTestAccess::soft_rays(g.renderer)->stats().instances;
    }
    CHECK(instances[0] > 10);
    CHECK(instances[1] == instances[0]);
    check_same(pictures[0], pictures[1]);
}

// What rays hold of the records stays from frame to frame: a frame that changes nothing reads none of them, and every
// change (of a record, or of a mesh the CPU draws beside them) is in the picture as the CPU path has it.
TEST_CASE("gpu scene: a still frame reads no record for the rays, and a change is seen as on the CPU path") {
    enum class Mode { RayTracing, SoftwareRays, Gather, PathTracer };
    for (const Mode mode : {Mode::RayTracing, Mode::SoftwareRays, Mode::Gather, Mode::PathTracer}) {
        CAPTURE(int(mode));
        const bool traced = mode == Mode::RayTracing || mode == Mode::PathTracer;
        if (traced && !RendererTestAccess::device(gfx().renderer)->features().rayQuery) continue;
        if (mode == Mode::SoftwareRays && !gfx().renderer.supports("softwareRays")) continue;
        if (mode == Mode::Gather && !gfx().renderer.supports("giGather")) continue;
        std::vector<Image> pictures[2];
        for (const bool driven : {false, true}) {
            CAPTURE(driven);
            Gfx g;
            REQUIRE_MESSAGE(g.ok, g.error);
            World w;
            const Scene s = build_ray_scene(w);
            const Entity glass = add_mesh(w, "cube", {1.5f, 1.2f, 2.0f}, Color{0.2f, 0.8f, 0.9f, 0.5f}, 0.7f);
            if (traced) {
                render::RayTracingSettings rt;
                rt.enabled = true;
                rt.shadows = render::RtShadows::Hard;
                rt.reflections = true;
                g.renderer.set_ray_tracing(rt);
            }
            if (mode == Mode::PathTracer) {
                render::PathTracerSettings pt;
                pt.enabled = true;
                g.renderer.set_path_tracer(pt);
            }
            if (mode == Mode::SoftwareRays) w.settings().softwareRays = SoftwareRays::On;
            if (mode == Mode::Gather) {
                w.settings().globalIllumination = GlobalIllumination::Gather;
                w.settings().softwareRays = SoftwareRays::Off;
            }
            if (!supported(g, w)) return;
            const auto first = RendererTestAccess::ray_walks(g.renderer);  // supported() draws with the path on
            shot(g, w, driven);
            frames(g, w, 8);
            const auto walks = [&] { return RendererTestAccess::ray_walks(g.renderer); };
            const std::size_t walker = traced ? 1 : 2;
            const auto still = [&] {
                const auto before = walks();
                pictures[driven].push_back(frames(g, w, 4));
                const auto after = walks();
                CHECK(after[0] == before[0]);
                CHECK(after[1] == before[1]);
                CHECK(after[2] == before[2]);
            };
            const auto moves = [&](bool records) {
                const auto before = walks();
                pictures[driven].push_back(frames(g, w, 8));
                if (driven && records) CHECK(walks()[walker] > before[walker]);
            };
            still();
            CHECK((walks()[walker] > first[walker]) == driven);
            // A record moves, another changes what it gives off.
            w.get<Transform>(s.cubes[20])->position.y += 1.2f;
            moves(true);
            still();
            auto& mr = *w.get<MeshRenderer>(s.cubes[s.cubes.size() - 2]);
            mr.emissive = Color::hex(0x2040ff);
            mr.emissiveStrength = 4.0f;
            moves(true);
            still();
            // A mesh of the CPU path's lists moves: the ray tracing scene holds it, the software world does not, and no
            // record is read for it.
            const auto before = walks();
            w.get<Transform>(glass)->position.x -= 3.0f;
            moves(false);
            CHECK(walks()[walker] == before[walker]);
            still();
        }
        REQUIRE(pictures[0].size() == pictures[1].size());
        for (std::size_t i = 0; i < pictures[0].size(); ++i) {
            CAPTURE(i);
            check_same(pictures[0][i], pictures[1][i]);
        }
        CHECK(diff_images(pictures[1].front(), pictures[1].back(), 0.0f).maxError > 0.05);
    }
}

namespace {

// Draws until every shadow page the camera asks for is drawn.
Image paged(Gfx& g, World& w, bool driven) {
    g.renderer.set_gpu_driven(driven);
    frames(g, w);
    for (int round = 0; round < 4 && g.renderer.complete_shadow_pages() > 0; ++round) g.draw(w);
    return g.draw(w);
}

}  // namespace

// M129.4c1d: the virtual shadow pages make their record batches themselves. The trees stand outside the picture, which holds only
// their shadows on the floor.
TEST_CASE("gpu scene: the virtual shadow of records with cut leaf cards sways as on the CPU path") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    const char* file = "assets/vsm_wind_tree.gltf";
    write_wind_tree_gltf(file, Crown::Cut, 1.6f);
    World w;
    const Entity cam = make(w, "cam", {0, 12, -2});
    w.add<Camera>(cam).projection = Projection::Perspective;
    w.get<Camera>(cam)->fov = 20.0f;
    w.get<Transform>(cam)->rotation = {-90, 0, 0};
    w.settings().ambientLight = Color{0.3f, 0.3f, 0.3f, 1};
    const Entity sun = make(w, "sun", {0, 8, 0});
    w.get<Transform>(sun)->rotation = {-45, 0, 0};
    auto& l = w.add<Light>(sun);
    l.type = LightType::Directional;
    l.castShadows = true;
    add_mesh(w, "plane", {0, 0, 0}, Color::hex(0xc0c0c0), 40.0f);
    for (const float x : {-2.4f, 0.0f, 2.4f}) w.add<MeshRenderer>(make(w, "tree", {x, 0, 1.5f})).mesh = file;
    w.settings().shadowMethod = ShadowMethod::Virtual;
    w.settings().shadowDistance = 60.0f;
    if (!g.renderer.supports("virtualShadows") || !supported(g, w) ||
        !RendererTestAccess::device(g.renderer)->features().drawIndirectFirstInstance)
        return;
    const Image calm = paged(g, w, true);
    w.settings().wind = {12.0f, 0.0f, 0.0f};
    w.advance_clock(0.43);
    const Image cpu = paged(g, w, false);
    const Image driven = paged(g, w, true);
    CHECK(g.renderer.stats().gpuInstances >= 3);
    CHECK(g.renderer.stats().shadowPagesResident > 0);
    CHECK(diff_images(calm, cpu, 0.1f).differingPixels > 100);  // the shadow does move
    check_same(cpu, driven);
}

TEST_CASE("gpu scene: virtual shadow maps draw the records, and redraw only the pages of what changed") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    write_sheet();
    World w;
    const Entity cam = make(w, "cam", {0, 6, 12});
    w.add<Camera>(cam).projection = Projection::Perspective;
    w.get<Transform>(cam)->rotation = {-28, 0, 0};
    w.settings().ambientLight = Color{0.15f, 0.15f, 0.18f, 1};
    w.settings().shadowMethod = ShadowMethod::Virtual;
    w.settings().shadowDistance = 40;
    const Entity sun = make(w, "sun", {0, 8, 0});
    w.get<Transform>(sun)->rotation = {-45, -35, 0};
    auto& l = w.add<Light>(sun);
    l.type = LightType::Directional;
    l.castShadows = true;
    const Entity lamp = make(w, "lamp", {-3, 2.5f, 1});
    auto& point = w.add<Light>(lamp);
    point.type = LightType::Point;
    point.range = 7;
    point.intensity = 2;
    point.castShadows = true;
    add_mesh(w, "plane", {0, -0.5f, 0}, Color::hex(0xb0b0b0), 40.0f);
    std::vector<Entity> cubes;
    for (int i = 0; i < 15; ++i)
        cubes.push_back(add_mesh(w, i % 4 ? "cube" : "capsule",
                                 {float(i % 5) * 3.0f - 6.0f, 0.3f, -float(i / 5) * 3.5f}, Color::hex(0xd0a060), 0.9f));
    add_mesh(w, kSheet, {1.5f, 0.8f, 2.0f}, Color::white(), 1.4f);
    w.get<Transform>(cubes[1])->scale.x = -0.9f;  // mirrored
    if (!supported(g, w) || !g.renderer.supports("virtualShadows")) return;
    const DrivenOff off;

    const Image cpu = paged(g, w, false);
    const Image driven = paged(g, w, true);
    REQUIRE(g.renderer.stats().gpuInstances > 0);
    REQUIRE(g.renderer.stats().shadowPagesResident > 0);
    {
        INFO("first");
        check_same(cpu, driven);
    }

    // A still camera and still casters draw no page.
    for (int i = 0; i < 3; ++i) {
        g.render(w);
        CHECK(g.renderer.stats().shadowPagesDrawn == 0);
    }

    // The pages kept are those of the scene as it is: the same picture as with every page drawn anew.
    Image before = driven;
    const auto changed = [&](const char* what, const std::function<void()>& change, bool some = true) {
        CAPTURE(what);
        change();
        g.render(w);
        const int drawn = g.renderer.stats().shadowPagesDrawn;
        CHECK(drawn > 0);
        if (some) CHECK(drawn < g.renderer.stats().shadowPagesResident);
        const Image kept = paged(g, w, true);
        CHECK(diff_images(before, kept, 0.0f).maxError > 0.0);
        w.bump_scene_generation();
        before = paged(g, w, true);
        check_same(before, kept);
    };
    changed("moved", [&] { w.get<Transform>(cubes[7])->position.x += 1.3f; });
    changed("hidden", [&] { w.set_active(cubes[12], false); });
    changed("shown", [&] { w.set_active(cubes[12], true); });
    changed("another mesh", [&] { w.get<MeshRenderer>(cubes[6])->mesh = "sphere"; });
    changed("casts no more", [&] { w.get<MeshRenderer>(cubes[2])->castShadows = false; });
    changed("casts again", [&] { w.get<MeshRenderer>(cubes[2])->castShadows = true; });
    changed("destroyed", [&] { w.destroy(cubes[11]); });
    changed("a level of detail",
            [&] { w.get<MeshRenderer>(cubes[3])->lods = Json::parse(R"([{"mesh":"sphere","distance":1}])"); });
    changed("the sun turns", [&] { w.get<Transform>(sun)->rotation = {-55, 40, 0}; }, false);
    {
        INFO("after all the changes");
        check_same(paged(g, w, false), paged(g, w, true));
    }

    // The camera moving away changes the level a record is drawn at, and its pages follow: what is kept through the move
    // is what the CPU path keeps through the same one.
    w.get<MeshRenderer>(cubes[3])->lods = Json::parse(R"([{"mesh":"sphere","distance":14.5}])");
    std::vector<Image> away;
    for (const bool driven2 : {false, true}) {
        w.get<Transform>(cam)->position.z = 12.0f;
        w.bump_scene_generation();
        paged(g, w, driven2);
        w.get<Transform>(cam)->position.z = 16.0f;
        away.push_back(paged(g, w, driven2));
    }
    check_same(away[0], away[1]);
}

namespace {

// A flat card of 1 x 1 m whose glTF material has alphaMode MASK: its shadow is cut by the alpha of the texture it wears.
void write_masked_card(const char* path) {
    const float data[20] = {-0.5f, 0, -0.5f, 0.5f, 0, -0.5f, 0.5f, 0, 0.5f, -0.5f, 0, 0.5f,  // positions
                            0,     0, 1,     0,    1, 1,     0,    1};                       // texture coordinates
    const std::uint16_t ix[6] = {0, 2, 1, 0, 3, 2};
    std::string bin(reinterpret_cast<const char*>(data), sizeof(data));
    bin.append(reinterpret_cast<const char*>(ix), sizeof(ix));
    REQUIRE(fs::write_text("assets/swap_card.bin", bin).ok());
    REQUIRE(fs::write_text(path, R"({"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0]}],"nodes":[{"mesh":0}],
        "materials":[{"alphaMode":"MASK","alphaCutoff":0.5,"doubleSided":true}],
        "meshes":[{"primitives":[{"attributes":{"POSITION":0,"TEXCOORD_0":1},"indices":2,"material":0}]}],
        "buffers":[{"byteLength":92,"uri":"swap_card.bin"}],
        "bufferViews":[{"buffer":0,"byteOffset":0,"byteLength":48},{"buffer":0,"byteOffset":48,"byteLength":32},
                       {"buffer":0,"byteOffset":80,"byteLength":12}],
        "accessors":[{"bufferView":0,"componentType":5126,"count":4,"type":"VEC3","min":[-0.5,0,-0.5],"max":[0.5,0,0.5]},
                     {"bufferView":1,"componentType":5126,"count":4,"type":"VEC2"},
                     {"bufferView":2,"componentType":5123,"count":6,"type":"SCALAR"}]})")
                .ok());
}

// What streaming does with a finer mip level: the same TextureAsset, another view with another alpha. `cut`: the record
// that wears it is a masked card, whose shadow is that alpha; else an opaque box.
void swap_worn_texture(bool cut) {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    Image image;
    image.width = image.height = 64;
    image.rgba.assign(64 * 64 * 4, 255);
    REQUIRE(save_png(image, "assets/swap_full.png").ok());
    for (int y = 0; y < 64; ++y)
        for (int x = 0; x < 64; ++x)
            if ((x / 16 + y / 16) % 2) image.set_pixel(x, y, Color{1, 1, 1, 0});
    REQUIRE(save_png(image, "assets/swap_holes.png").ok());
    write_masked_card("assets/swap_card.gltf");
    World w;
    const Entity cam = make(w, "cam", {0, 6, 12});
    w.add<Camera>(cam).projection = Projection::Perspective;
    w.get<Transform>(cam)->rotation = {-28, 0, 0};
    w.settings().ambientLight = Color{0.15f, 0.15f, 0.18f, 1};
    w.settings().shadowMethod = ShadowMethod::Virtual;
    w.settings().shadowDistance = 40;
    const Entity sun = make(w, "sun", {0, 8, 0});
    w.get<Transform>(sun)->rotation = {-60, -35, 0};
    auto& l = w.add<Light>(sun);
    l.type = LightType::Directional;
    l.castShadows = true;
    add_mesh(w, "plane", {0, -0.5f, 0}, Color::hex(0xb0b0b0), 40.0f);
    const Entity card = add_mesh(w, cut ? "assets/swap_card.gltf" : "cube", {0, 2.0f, 0}, Color::white(), 3.0f);
    if (!cut) w.get<Transform>(card)->scale.y = 0.05f;
    w.get<MeshRenderer>(card)->texture = "assets/swap_holes.png";
    w.get<MeshRenderer>(card)->cutoutShadow = CutoutShadow::Hard;
    if (!supported(g, w) || !g.renderer.supports("virtualShadows")) return;
    const DrivenOff off;

    const Image before = paged(g, w, true);
    REQUIRE(g.renderer.stats().gpuInstances == 2);
    render::Assets* assets = RendererTestAccess::assets(g.renderer);
    render::TextureAsset* worn = assets->streamed_texture("assets/swap_holes.png");
    render::TextureAsset* other = assets->texture("assets/swap_full.png");
    const auto swap = [&] {
        std::swap(worn->image, other->image);
        std::swap(worn->view, other->view);
    };
    swap();
    g.render(w);
    if (cut)
        CHECK(g.renderer.stats().shadowPagesDrawn > 0);
    else
        CHECK(g.renderer.stats().shadowPagesDrawn == 0);
    const Image kept = paged(g, w, true);
    CHECK(diff_images(before, kept, 0.0f).maxError > 0.0);
    w.bump_scene_generation();
    check_same(paged(g, w, true), kept);
    swap();
    g.renderer.clear_asset_cache();
}

}  // namespace

TEST_CASE("gpu scene: a texture swapped in place redraws the shadow pages of the records that wear it") {
    swap_worn_texture(true);
}

TEST_CASE("gpu scene: a texture swapped on an opaque record redraws no shadow page") { swap_worn_texture(false); }

namespace {

constexpr const char* kPlant = "assets/gpu_wind_bar.gltf";

Entity add_plant(World& w, Vec3 pos, float strength) {
    const Entity e = add_mesh(w, kPlant, pos, Color::hex(0x50c060), 0.7f);
    auto& mr = *w.get<MeshRenderer>(e);
    mr.windStrength = strength;
    mr.windFrequency = 0.8f;
    return e;
}

// Rows of plants with the wind channel on a ground, a sun with shadows, gusty wind across them.
std::vector<Entity> build_plants(World& w) {
    write_wind_bar_gltf(kPlant, true);
    const Entity cam = make(w, "cam", {0, 4, 11});
    w.add<Camera>(cam).projection = Projection::Perspective;
    w.get<Transform>(cam)->rotation = {-15, 0, 0};
    w.settings().ambientLight = Color{0.25f, 0.25f, 0.3f, 1};
    w.settings().wind = {6.0f, 0.0f, 2.0f};
    w.settings().windGust = 0.5f;
    const Entity sun = make(w, "sun", {0, 8, 0});
    w.get<Transform>(sun)->rotation = {-50, 35, 0};
    auto& l = w.add<Light>(sun);
    l.type = LightType::Directional;
    l.castShadows = true;
    add_mesh(w, "plane", {0, 0, 0}, Color::hex(0x909090), 40.0f);
    std::vector<Entity> plants;
    for (int i = 0; i < 15; ++i)
        plants.push_back(add_plant(w, {float(i % 5) * 2.0f - 4.0f, 0.0f, -float(i / 5) * 2.5f}, 0.1f * float(i % 4)));
    return plants;
}

}  // namespace

// M129.4c1: a mesh with wind weights is a record like any other.
TEST_CASE("gpu scene: plants in the wind are records, drawn, shadowed and moved as on the CPU path") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    {
        World w;
        const std::vector<Entity> plants = build_plants(w);
        if (!supported(g, w)) return;
        Image before;
        for (const double t : {1.3, 0.9}) {
            w.advance_clock(t);
            const Image cpu = shot(g, w, false);
            const Image driven = shot(g, w, true);
            check_same(cpu, driven);
            CHECK(g.renderer.stats().gpuInstances == std::int64_t(plants.size()) + 1);
            CHECK(stayed(g).is_null());
            if (before.width) CHECK(diff_images(before, driven, 0.0f).maxError > 0.0);
            before = driven;
        }
    }
    // The motion vectors: the sway of the frame before at the time of the frame before (motion blur shows them). Two
    // worlds, so that both paths run over the same times.
    std::vector<Image> moving;
    for (const bool driven : {false, true}) {
        World w;
        build_plants(w);
        auto& p = w.add<PostProcess>(make(w, "post"));
        p.motionBlurEnabled = true;
        p.motionBlurIntensity = 1.0f;
        g.renderer.clear_asset_cache();
        g.renderer.set_gpu_driven(driven);
        Image img;
        for (int frame = 0; frame < 6; ++frame) img = g.render(w, 1.0f / 20.0f);
        moving.push_back(img);
    }
    check_same(moving[0], moving[1]);
}

// M129.4c1d: the leaf cards of alphaMode "clip" sway as records too.
TEST_CASE("gpu scene: plants with cut leaf cards in the wind are drawn, shadowed and moved as on the CPU path") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    World w;
    const std::vector<Entity> plants = build_plants(w);
    constexpr const char* kTree = "assets/gpu_wind_tree.gltf";
    write_wind_tree_gltf(kTree, Crown::Cut);
    for (const Entity e : plants) w.get<MeshRenderer>(e)->mesh = kTree;
    if (!supported(g, w)) return;
    w.advance_clock(1.3);
    const Image cpu = shot(g, w, false);
    const Image driven = shot(g, w, true);
    check_same(cpu, driven);
    CHECK(g.renderer.stats().gpuInstances == std::int64_t(plants.size()) + 1);
    CHECK(stayed(g).is_null());
    w.advance_clock(0.9);
    const Image later = shot(g, w, true);
    check_same(shot(g, w, false), later);
    CHECK(diff_images(driven, later, 0.0f).maxError > 0.0);
    // Calm and with no sway of their own, the records keep the programs without wind and draw what the CPU path does.
    w.settings().wind = {0.0f, 0.0f, 0.0f};
    for (const Entity e : plants) w.get<MeshRenderer>(e)->windStrength = 0.0f;
    check_same(shot(g, w, false), shot(g, w, true));
}

TEST_CASE("gpu scene: a plant whose box is outside the view is drawn when the wind leans it in") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    write_wind_bar_gltf(kPlant, true);
    World w;
    const Entity cam = add_view(w);
    w.settings().ambientLight = Color{0.6f, 0.6f, 0.6f, 1};
    w.settings().wind = {40.0f, 0.0f, 0.0f};  // the top leans between 1 and 2 m
    w.settings().windGust = 0.0f;
    const Image empty = frames(g, w);
    const float aspect = float(empty.width) / float(empty.height);
    const float halfWidth =
        6.0f * std::tan(w.get<Camera>(cam)->fov * 0.5f * 3.14159265f / 180.0f) * aspect;  // at the plant's depth
    const Entity plant = add_plant(w, {-halfWidth - 0.45f, -2.0f, 0.0f}, 0.0f);
    w.get<MeshRenderer>(plant)->windFrequency = 0.0f;  // it leans and holds
    if (!supported(g, w)) return;
    CHECK(diff_images(empty, shot(g, w, false), 0.0f).maxError == 0.0);  // the CPU path culls it by its box at rest
    CHECK(diff_images(empty, shot(g, w, true), 0.0f).maxError > 0.0);
}

TEST_CASE("gpu scene: the cached shadow pages of swaying plants are drawn again, and of still ones are not") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    World w;
    const std::vector<Entity> plants = build_plants(w);
    w.settings().shadowMethod = ShadowMethod::Virtual;
    w.settings().shadowDistance = 300;
    if (!supported(g, w) || !g.renderer.supports("virtualShadows")) return;
    const DrivenOff off;

    paged(g, w, true);
    REQUIRE(g.renderer.stats().shadowPagesResident > 0);
    // The kept pages are those of the plants as they are now: the same picture as with every page drawn anew.
    const auto fresh = [&] {
        g.render(w);
        const Image kept = paged(g, w, true);
        w.bump_scene_generation();
        check_same(paged(g, w, true), kept);
    };
    w.advance_clock(0.7);
    g.render(w);
    CHECK(g.renderer.stats().shadowPagesDrawn > 0);
    fresh();
    // No sway of their own and no wind: nothing is drawn again.
    w.settings().wind = {0, 0, 0};
    for (const Entity e : plants) w.get<MeshRenderer>(e)->windStrength = 0.0f;
    fresh();
    for (int i = 0; i < 3; ++i) {
        w.advance_clock(0.1);
        g.render(w);
        CHECK(g.renderer.stats().shadowPagesDrawn == 0);
    }
    // The wind picks up: their pages again.
    w.settings().wind = {5.0f, 0.0f, 0.0f};
    fresh();
    g.render(w);
    CHECK(g.renderer.stats().shadowPagesDrawn > 0);
    // vegetationQuality off: once more, without the sway, then never.
    render::QualityLimits still;
    still.vegetationQuality = render::VegetationQuality::Off;
    g.renderer.set_quality(still);
    g.render(w);
    CHECK(g.renderer.stats().shadowPagesDrawn > 0);
    fresh();
    w.advance_clock(0.1);
    g.render(w);
    CHECK(g.renderer.stats().shadowPagesDrawn == 0);
    g.renderer.set_quality(render::QualityLimits{});
    fresh();
    // Past the distance their shadow keeps the shape it was drawn with.
    for (const Entity e : plants) w.get<Transform>(e)->position.z -= render::GpuScene::kSwayRedrawDistance + 30.0f;
    paged(g, w, true);
    for (int i = 0; i < 3; ++i) {
        w.advance_clock(0.1);
        g.render(w);
        CHECK(g.renderer.stats().shadowPagesDrawn == 0);
    }
}

namespace {

// One pass of the camera's cached pages over plants in the wind: what a frame that changes nothing draws.
std::int64_t pages_drawn(Gfx& g, World& w) {
    g.render(w);
    return g.renderer.stats().shadowPagesDrawn;
}

}  // namespace

// An orthographic camera may stand any distance away along its axis: what counts is what its picture covers.
TEST_CASE("gpu scene: a top-down orthographic camera far above swaying plants redraws their cached shadows") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    World w;
    const std::vector<Entity> plants = build_plants(w);
    const Entity cam = w.find("cam");
    w.get<Camera>(cam)->projection = Projection::Orthographic;
    w.get<Camera>(cam)->orthoSize = 6.0f;
    w.get<Transform>(cam)->position = {0, render::GpuScene::kSwayRedrawDistance + 50.0f, -3};
    w.get<Transform>(cam)->rotation = {-90, 0, 0};
    w.settings().shadowMethod = ShadowMethod::Virtual;
    w.settings().shadowDistance = 300;
    if (!supported(g, w) || !g.renderer.supports("virtualShadows")) return;
    const DrivenOff off;
    paged(g, w, true);
    REQUIRE(g.renderer.stats().shadowPagesResident > 0);
    w.advance_clock(0.3);
    CHECK(pages_drawn(g, w) > 0);
}

TEST_CASE("gpu scene: after a storm the pages under calm plants are those of the calm wind") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    World w;
    build_plants(w);
    w.settings().windGust = 0.0f;
    w.settings().wind = {1.0f, 0.0f, 0.0f};
    w.settings().shadowMethod = ShadowMethod::Virtual;
    w.settings().shadowDistance = 100;
    if (!supported(g, w) || !g.renderer.supports("virtualShadows")) return;
    const DrivenOff off;
    paged(g, w, true);
    pages_drawn(g, w);
    const std::int64_t calm = pages_drawn(g, w);
    REQUIRE(calm > 0);
    // From one wind to another, neither still.
    w.settings().wind = {40.0f, 0.0f, 0.0f};
    paged(g, w, true);
    CHECK(pages_drawn(g, w) >= calm);
    w.settings().wind = {1.0f, 0.0f, 0.0f};
    paged(g, w, true);
    pages_drawn(g, w);
    CHECK(pages_drawn(g, w) == calm);
}

TEST_CASE("gpu scene: another direction of the wind redraws the pages of the plants and keeps the others") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    World w;
    build_plants(w);
    // Still casters away from the plants, with pages of their own.
    for (int i = 0; i < 12; ++i)
        add_mesh(w, "cube", {i % 2 ? 9.0f : -9.0f, 1.0f, -float(i / 2) * 4.0f}, Color::hex(0xc0a060), 2.0f);
    w.settings().windGust = 0.0f;
    w.settings().wind = {4.0f, 0.0f, 0.0f};
    w.settings().shadowMethod = ShadowMethod::Virtual;
    w.settings().shadowDistance = 100;
    if (!supported(g, w) || !g.renderer.supports("virtualShadows")) return;
    const DrivenOff off;
    paged(g, w, true);
    w.settings().wind = {0.0f, 0.0f, 4.0f};
    const std::int64_t turned = pages_drawn(g, w);
    paged(g, w, true);
    pages_drawn(g, w);
    CHECK(turned > 0);
    CHECK(turned == pages_drawn(g, w));  // what the swaying plants alone take, not every page
}

// The cell of a plant let go just before a rebase, and taken again by another, counts it once.
TEST_CASE("gpu scene: a rebase of the floating origin leaves no sway cell behind") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    World w;
    build_plants(w);
    std::vector<Entity> plants;
    w.each<MeshRenderer>([&](Entity e, MeshRenderer& mr) {
        if (mr.mesh == kPlant) plants.push_back(e);
    });
    for (const Entity e : plants) w.destroy(e);
    const Vec3 at{1.0f, 0.0f, -2.0f};
    const Entity first = add_plant(w, at, 0.3f);
    w.settings().shadowMethod = ShadowMethod::Virtual;
    w.settings().shadowDistance = 100;
    if (!supported(g, w) || !g.renderer.supports("virtualShadows")) return;
    const DrivenOff off;
    paged(g, w, true);
    REQUIRE(pages_drawn(g, w) > 0);
    // With cascades nothing counts the cells: the record goes, and the rebase comes before anything did.
    w.settings().shadowMethod = ShadowMethod::Cascades;
    w.destroy(first);
    g.render(w);
    w.rebase(Vec3{256.0f, 0.0f, 0.0f});
    g.render(w);
    w.rebase(Vec3{-256.0f, 0.0f, 0.0f});  // back, so the same square of the ground is near the camera again
    const Entity second = add_plant(w, at, 0.3f);
    g.render(w);
    w.settings().shadowMethod = ShadowMethod::Virtual;
    paged(g, w, true);
    w.destroy(second);
    paged(g, w, true);
    for (int i = 0; i < 3; ++i) CHECK(pages_drawn(g, w) == 0);
}

namespace {

// The bin of view depth the kernel's near-to-far order gives a point (gpu_cull.glsl, gc_count): sixteen to each doubling
// from 4 to 128 m and four from there on.
int view_bin(Vec3 p, Vec3 eye, Vec3 ahead) {
    const float doublings = std::log2(std::max(dot(p - eye, ahead), 4.0f) * 0.25f);
    return int(std::clamp(doublings < 5.0f ? doublings * 16.0f : 80.0f + (doublings - 5.0f) * 4.0f, 0.0f, 95.0f));
}

}  // namespace

TEST_CASE("gpu scene: the camera's lists and draws go near to far") {
    Gfx& g = gfx();
    for (const OcclusionMode occlusion : {OcclusionMode::Cpu, OcclusionMode::Gpu}) {
        CAPTURE(int(occlusion));
        World w;
        const Entity cam = make(w, "cam", {0, 3, 2});
        auto& c = w.add<Camera>(cam);
        c.projection = Projection::Perspective;
        c.fov = 55;
        w.settings().occlusionMode = occlusion;
        // Made far first; the spheres, a mesh of their own made after the cubes, stand in front of them all.
        for (int i = 59; i >= 0; --i)
            add_mesh(w, "cube", {float(i % 5 - 2) * 1.5f, float(i % 3), -10.0f - 3.0f * float(i)}, Color::white());
        for (int i = 2; i >= 0; --i)
            add_mesh(w, "sphere", {float(i - 1) * 1.5f, 3.0f, -1.0f - 0.5f * float(i)}, Color::white(), 0.5f);
        if (!supported(g, w)) return;
        g.renderer.set_gpu_driven(true);
        frames(g, w, 6);
        std::vector<std::vector<Vec3>> draws;
        REQUIRE(
            RendererTestAccess::gpu_scene(g.renderer)->read_camera_list(*RendererTestAccess::gpu(g.renderer), draws));
        REQUIRE(draws.size() == 2);
        CHECK(draws[0].size() == 3);   // the spheres' draw first: it holds the nearest instance
        CHECK(draws[1].size() >= 15);  // every column's nearest cube at least: the pyramid hides some of the rest
        const Vec3 eye{0, 3, 2}, ahead{0, 0, -1};
        CHECK(view_bin(draws[1].back(), eye, ahead) >= view_bin(draws[1].front(), eye, ahead) + 3);
        for (const std::vector<Vec3>& draw : draws) {
            int last = 0;
            for (const Vec3 p : draw) {
                const int bin = view_bin(p, eye, ahead);
                CHECK(bin >= last);
                last = bin;
            }
        }
        g.renderer.set_gpu_driven(false);
    }
}

namespace {

std::string plant_file(const char* name) { return fs::path_to_utf8(gfx().projectDir / fs::path_from_utf8(name)); }

// Instances of two meshes, turned, leaning and of several sizes, in rows from 4 m to 50 m ahead of the camera.
std::vector<FoliageInstance> garden() {
    std::vector<FoliageInstance> in;
    for (int j = 0; j < 30; ++j)
        for (int i = 0; i < 24; ++i) {
            FoliageInstance f;
            f.position = {(float(i) - 11.5f) * 1.7f, 0.0f, -4.0f - float(j) * 1.6f};
            f.scale = 0.4f + 0.1f * float((i + 3 * j) % 5);
            f.yaw = float(i + j) * 0.7f;
            if (i % 7 == 0) f.up = normalize(Vec3{0.3f, 1.0f, 0.1f});
            f.mesh = std::uint16_t((i + j) % 2);
            in.push_back(f);
        }
    return in;
}

void write_garden(const std::string& file, const std::vector<FoliageInstance>& in) {
    const auto r = write_foliage(file, in, 2);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().message));
}

// A camera 3 m up looking down -z, a sun with shadows, a ground and the garden.
Entity build_garden(World& w, const std::string& file) {
    const Entity cam = make(w, "cam", {0, 3, 0});
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 60;
    w.get<Transform>(cam)->rotation = {-12, 0, 0};
    w.settings().ambientLight = Color{0.3f, 0.3f, 0.34f, 1};
    const Entity sun = make(w, "sun", {0, 20, 0});
    w.get<Transform>(sun)->rotation = {-50, 35, 0};
    auto& l = w.add<Light>(sun);
    l.type = LightType::Directional;
    l.castShadows = true;
    add_mesh(w, "plane", {0, 0, -20}, Color::hex(0x909090), 90.0f);
    const Entity e = make(w, "garden", {0, 0, 0});
    auto& f = w.add<Foliage>(e);
    f.instances = file;
    f.meshes = Json::array({"cube", "sphere"});
    f.density = 0.8f;
    f.fadeStart = 20.0f;
    f.fadeEnd = 40.0f;
    f.castShadows = true;
    return e;
}

// The picture with the path `driven`, the Foliage files read.
Image garden_shot(Gfx& g, World& w, bool driven) {
    g.renderer.set_gpu_driven(driven);
    g.render(w);
    g.renderer.wait_foliage_loaded();
    return frames(g, w, 4);
}

std::uint64_t plants_made(Gfx& g) { return RendererTestAccess::gpu_scene(g.renderer)->plants_made(); }
// Records held now: a field that was made and then refused counts in plants_made() and not here.
std::uint32_t plants_held(Gfx& g) { return RendererTestAccess::gpu_scene(g.renderer)->plants(); }

// Both paths' pictures and counts of instances; true when the records drew the Foliage.
bool same_plants(Gfx& g, World& w, const char* what, bool records = true) {
    INFO(what);
    const Image cpu = garden_shot(g, w, false);
    const int drawn = g.renderer.stats().foliageInstances;
    const std::uint64_t made = plants_made(g);
    const Image driven = garden_shot(g, w, true);
    check_same(cpu, driven);
    CHECK(g.renderer.stats().foliageInstances == drawn);
    CHECK((plants_made(g) > made) == records);
    if (records) CHECK(plants_held(g) > 0);
    return plants_made(g) > made;
}

}  // namespace

TEST_CASE("gpu scene: Foliage drawn from records is the CPU path's picture, and is walked only when it changes") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const std::string file = plant_file("gpu_garden.foliage"), erased = plant_file("gpu_garden_erased.foliage");
    std::vector<FoliageInstance> in = garden();
    write_garden(file, in);
    in.erase(in.begin() + 36);  // one near the camera
    write_garden(erased, in);
    World w;
    const Entity e = build_garden(w, file);
    if (!supported(g, w) || !RendererTestAccess::device(g.renderer)->features().drawIndirectFirstInstance) return;
    const DrivenOff off;

    same_plants(g, w, "near, far, density and fade");
    const int drawn = g.renderer.stats().foliageInstances;
    REQUIRE(drawn > 100);
    CHECK(g.renderer.stats().foliageInstancesCulled > 0);

    // Still, then the camera walking and the density and the distances changing: the records stand, no instance is walked.
    const std::uint64_t made = plants_made(g);
    frames(g, w, 5);
    w.get<Transform>(w.find("cam"))->position.z = -6.0f;
    w.get<Foliage>(e)->density = 0.5f;
    w.get<Foliage>(e)->fadeEnd = 30.0f;
    frames(g, w, 4);
    CHECK(plants_made(g) == made);
    CHECK(g.renderer.stats().foliageInstances != drawn);
    same_plants(g, w, "walked, thinned and a shorter fade");

    w.get<Foliage>(e)->instances = erased;
    same_plants(g, w, "one instance erased");
    w.get<Foliage>(e)->instances = file;
    same_plants(g, w, "and brought back");

    // Streamed out and in (the component goes with the entity of its chunk).
    const Foliage kept = *w.get<Foliage>(e);
    w.remove<Foliage>(e);
    same_plants(g, w, "streamed out", false);
    CHECK(g.renderer.stats().foliageInstances == 0);
    w.add<Foliage>(e) = kept;
    same_plants(g, w, "streamed in");

    g.renderer.set_gpu_driven(true);
    frames(g, w, 3);
    w.rebase(Vec3{256.0f, 0.0f, 0.0f});
    same_plants(g, w, "an origin shift");

    // A second field: each keeps its own range of the records, and only the one that changed is copied.
    const Entity other = make(w, "other", {-256.0f, 1.0f, 0.0f});
    w.add<Foliage>(other) = *w.get<Foliage>(e);
    same_plants(g, w, "a second field over the first");
    const std::uint32_t both = plants_held(g);
    const auto sent = [&] { return RendererTestAccess::gpu_scene(g.renderer)->plants_sent(); };
    g.renderer.set_gpu_driven(true);
    frames(g, w, 3);
    std::uint64_t before = sent();
    w.get<Foliage>(other)->instances = erased;
    garden_shot(g, w, true);
    CHECK(sent() - before == both / 2 - 1);
    same_plants(g, w, "the second field changed");
    // The first one leaves a hole (after the frames it takes its records to be let go), then fills it again.
    const Foliage first = *w.get<Foliage>(e);
    g.renderer.set_gpu_driven(true);
    frames(g, w, 3);
    before = sent();
    w.remove<Foliage>(e);
    frames(g, w, 12);
    CHECK(plants_held(g) == both / 2 - 1);
    w.add<Foliage>(e) = first;
    garden_shot(g, w, true);
    CHECK(sent() - before == both / 2);
    same_plants(g, w, "the hole filled");
    w.remove<Foliage>(e);
    g.renderer.set_gpu_driven(true);
    frames(g, w, 12);
    same_plants(g, w, "a hole before the second");
}

// M129.4c1c: what a limit refused is tried again when there is room, and fields and entities have variants of their own.
TEST_CASE("gpu scene: a refused Foliage field comes back, and fields do not take the entities' variants") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    World w;
    const Entity cam = make(w, "cam", {0, 3, 0});
    w.add<Camera>(cam).projection = Projection::Perspective;
    add_mesh(w, "cube", {0, 0, -5}, Color::hex(0x808080), 1.0f);
    if (!supported(g, w) || !RendererTestAccess::device(g.renderer)->features().drawIndirectFirstInstance) return;
    const DrivenOff off;
    g.renderer.set_gpu_driven(true);
    frames(g, w, 2);
    render::GpuScene* records = RendererTestAccess::gpu_scene(g.renderer);
    render::MeshAsset* cube = RendererTestAccess::assets(g.renderer)->mesh("cube");
    REQUIRE(records);
    REQUIRE(cube);
    MeshRenderer mr;
    const auto field = [&](Entity e, std::uint64_t key, std::size_t count, std::size_t meshes) {
        return records->plant_field(e, key, {}, ~std::uint64_t(0), [&](render::GpuPlantField& from) {
            from.meshes.assign(meshes, render::GpuPlantMesh{cube, nullptr, &mr, "cube", ""});
            from.plants.assign(count, render::GpuPlant{});
            for (std::size_t i = 0; i < count; ++i) from.plants[i].mesh = std::uint16_t(i % meshes);
            from.chunks = {{Vec3{0.0f, 0.0f, 0.0f}, Vec3{1.0f, 1.0f, 1.0f}}};
            from.radius = 1.0f;
        });
    };
    const Entity a = make(w, "a", {0, 0, 0}), b = make(w, "b", {0, 0, 0});
    CHECK(field(a, 1, 200000, 1) >= 0);
    CHECK(field(b, 1, 100000, 1) < 0);  // over kMaxPlants beside a
    std::uint64_t made = records->plants_made();
    CHECK(field(b, 1, 100000, 1) < 0);
    CHECK(records->plants_made() == made);  // not walked again while there is no room
    CHECK(field(a, 2, 1000, 1) >= 0);
    made = records->plants_made();
    CHECK(field(b, 1, 100000, 1) >= 0);
    CHECK(records->plants_made() == made + 100000);
    CHECK(records->plants() == 101000);

    // 512 variants of fields: an entity of a new content still has one.
    CHECK(field(a, 3, 4, 4) >= 0);
    CHECK(field(b, 3, 4, 4) >= 0);
    std::vector<Entity> more;
    for (int i = 0; i < 126; ++i) {
        more.push_back(make(w, ("f" + std::to_string(i)).c_str(), {0, 0, 0}));
        CHECK(field(more.back(), 1, 4, 4) >= 0);
    }
    CHECK(records->plants() == 512);
    const Entity late = add_mesh(w, "sphere", {2, 0, -5}, Color::hex(0x808080), 1.0f);
    w.get<MeshRenderer>(late)->roughness = 0.25f;
    frames(g, w, 1);
    CHECK(g.renderer.stats().gpuInstances == 2);
}

TEST_CASE("gpu scene: Foliage records with the wind channel, a lower level and pushers are the CPU path's picture") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    write_wind_bar_gltf("assets/gpu_reed.gltf", true, 0.6f);
    write_wind_bar_gltf("assets/gpu_reed.lod1.gltf", true, 1.2f);  // wider: the level a plant takes shows
    const std::string file = plant_file("gpu_reeds.foliage");
    std::vector<FoliageInstance> in = garden();
    for (FoliageInstance& f : in) f.mesh = 0;
    write_garden(file, in);
    World w;
    const Entity e = build_garden(w, file);
    {
        auto& f = *w.get<Foliage>(e);
        f.meshes = Json::array({"assets/gpu_reed.gltf"});
        f.lodDistance = 14.0f;
        f.windStrength = 0.5f;
        f.pushRadius = 4.0f;
        f.pushStrength = 0.8f;
        f.pushTag = "walker";
    }
    const Entity walker = make(w, "walker", {0.4f, 0, -8});
    w.info(walker).tags = {"walker"};
    if (!supported(g, w) || !RendererTestAccess::device(g.renderer)->features().drawIndirectFirstInstance) return;
    const DrivenOff off;

    same_plants(g, w, "wind, levels and a walker");
    const std::uint64_t made = plants_made(g);
    const Image before = frames(g, w, 2);
    w.get<Transform>(walker)->position.x += 3.0f;
    const Image after = frames(g, w, 2);
    CHECK(diff_images(before, after, 0.0f).differingPixels > 0);
    CHECK(plants_made(g) == made);  // the walker moves, no instance is walked
    same_plants(g, w, "the walker moved");

    // Sheared wind (no wind channel) stays on the CPU path: the same picture, no records.
    w.get<Foliage>(e)->meshes = Json::array({"cube"});
    same_plants(g, w, "sheared wind", false);
}

TEST_CASE("gpu scene: Foliage with cut leaf cards sways as records as it does on the CPU path") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    write_wind_tree_gltf("assets/gpu_leaf_tree.gltf", Crown::Cut);
    const std::string file = plant_file("gpu_leaf_trees.foliage");
    std::vector<FoliageInstance> in = garden();
    for (FoliageInstance& f : in) f.mesh = 0;
    write_garden(file, in);
    World w;
    const Entity e = build_garden(w, file);
    w.get<Foliage>(e)->meshes = Json::array({"assets/gpu_leaf_tree.gltf"});
    w.get<Foliage>(e)->windStrength = 0.6f;
    w.get<Foliage>(e)->windFrequency = 0.5f;
    if (!supported(g, w) || !RendererTestAccess::device(g.renderer)->features().drawIndirectFirstInstance) return;
    const DrivenOff off;

    same_plants(g, w, "cut crowns");
    const Image before = garden_shot(g, w, true);
    w.advance_clock(0.9);
    CHECK(diff_images(before, garden_shot(g, w, true), 0.0f).differingPixels > 0);
    same_plants(g, w, "cut crowns, later");
}

TEST_CASE("gpu scene: virtual shadow maps draw the Foliage records and follow their changes") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const std::string file = plant_file("gpu_shadow_garden.foliage"), erased = plant_file("gpu_shadow_erased.foliage");
    std::vector<FoliageInstance> in = garden();
    write_garden(file, in);
    in.erase(in.begin() + 36, in.begin() + 39);
    write_garden(erased, in);
    World w;
    const Entity e = build_garden(w, file);
    w.settings().shadowMethod = ShadowMethod::Virtual;
    w.settings().shadowDistance = 60;
    if (!supported(g, w) || !g.renderer.supports("virtualShadows") ||
        !RendererTestAccess::device(g.renderer)->features().drawIndirectFirstInstance)
        return;
    const DrivenOff off;

    const auto loaded = [&](bool driven) {
        g.renderer.set_gpu_driven(driven);
        g.render(w);
        g.renderer.wait_foliage_loaded();
        return paged(g, w, driven);
    };
    const Image cpu = loaded(false);
    const Image driven = loaded(true);
    check_same(cpu, driven);
    REQUIRE(plants_made(g) > 0);
    REQUIRE(plants_held(g) > 0);
    for (int i = 0; i < 3; ++i) {
        g.render(w);
        CHECK(g.renderer.stats().shadowPagesDrawn == 0);
    }
    w.get<Foliage>(e)->instances = erased;
    g.render(w);
    int redrawn = g.renderer.stats().shadowPagesDrawn;
    g.renderer.wait_foliage_loaded();
    g.render(w);
    redrawn += g.renderer.stats().shadowPagesDrawn;
    CHECK(redrawn > 0);
    const Image kept = paged(g, w, true);
    w.bump_scene_generation();
    check_same(paged(g, w, true), kept);
    check_same(paged(g, w, false), kept);  // and no shadow of an erased instance stays behind

    // M129.4c1c: with the camera still, another density or distance of the preset draws the fields' pages again.
    paged(g, w, true);
    render::GpuScene* records = RendererTestAccess::gpu_scene(g.renderer);
    const render::GpuRayLens lens{{0, 3, 0}, 1.0f, {}};
    render::GpuPageSync sync;
    render::GpuPlantView view;
    std::vector<Vec3> boxes;
    const auto changes = [&] {
        boxes.clear();
        CHECK(records->page_changes(sync, lens, 540, false, boxes, true, &view));
        return boxes.size();
    };
    changes();  // the first: every page is drawn
    CHECK(changes() == 0);
    view.density = 0.5f;
    CHECK(changes() > 0);
    CHECK(changes() == 0);
    view.distanceScale = 0.5f;
    CHECK(changes() > 0);
    CHECK(changes() == 0);

    // A lean that stands still (no swing, no gusts) is one shape for every frame; a swing is not.
    write_wind_bar_gltf("assets/gpu_leaning.gltf", true);
    w.get<Foliage>(e)->meshes = Json::array({"assets/gpu_leaning.gltf", "assets/gpu_leaning.gltf"});  // as the file
    w.get<Foliage>(e)->windStrength = 0.5f;
    w.get<Foliage>(e)->windFrequency = 0.0f;
    const auto settled = [&] {
        g.render(w);
        g.renderer.wait_foliage_loaded();
        paged(g, w, true);
        changes();
    };
    const std::uint64_t made = plants_made(g);
    settled();
    REQUIRE(plants_made(g) > made);
    CHECK(changes() == 0);
    for (int i = 0; i < 3; ++i) {
        g.render(w);
        CHECK(g.renderer.stats().shadowPagesDrawn == 0);
    }
    w.get<Foliage>(e)->windFrequency = 0.5f;
    settled();
    CHECK(changes() > 0);
}

// ---- M129.4c2: skinned and morphed meshes are records ----

namespace {

std::string test_data(const char* name) {
    std::ifstream in(std::string(FA_REPO_ROOT) + "/engine/render/tests/data/" + name, std::ios::binary);
    std::string text((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    REQUIRE(!text.empty());
    return text;
}

// The rigs of tests/data: a two-bone column ("Bend"), a model of two skins ("Slide"), the textured column with alphaMode
// MASK (its holes bend with it) and the column with a morph target that makes it half as big again.
void write_rigs() {
    REQUIRE(fs::write_text("assets/gpu_rig.gltf", test_data("skinned_two_bone.gltf")).ok());
    REQUIRE(fs::write_text("assets/gpu_rig_two.gltf", test_data("skinned_two_skins.gltf")).ok());
    Json cut = Json::parse(test_data("skinned_two_bone_uv.gltf"));
    cut["materials"] = Json::parse(R"([{"alphaMode":"MASK","alphaCutoff":0.5,"doubleSided":true,
        "pbrMetallicRoughness":{"baseColorTexture":{"index":0}}}])");
    cut["textures"] = Json::parse(R"([{"source":0}])");
    cut["images"] = Json::parse(R"([{"uri":"gpu_rig_holes.png"}])");
    cut["meshes"][0]["primitives"][0]["material"] = 0;
    REQUIRE(fs::write_text("assets/gpu_rig_cut.gltf", cut.dump()).ok());
    Json morph = Json::parse(test_data("skinned_two_bone.gltf"));
    morph["meshes"][0]["primitives"][0]["targets"] = Json::parse(R"([{"POSITION":0}])");
    morph["meshes"][0]["extras"] = Json::parse(R"({"targetNames":["puff"]})");
    REQUIRE(fs::write_text("assets/gpu_rig_morph.gltf", morph.dump()).ok());
    Image holes;
    holes.width = holes.height = 64;
    holes.rgba.assign(64 * 64 * 4, 255);
    for (int y = 0; y < 64; ++y)
        for (int x = 0; x < 64; ++x)
            if ((x / 8 + y / 8) % 2) holes.set_pixel(x, y, Color{1, 1, 1, 0});
    REQUIRE(save_png(holes, "assets/gpu_rig_holes.png").ok());
}

struct Characters {
    Entity camera;
    std::vector<Entity> rigs;
    Entity morphed;
};

// Eight characters of the four rigs, each at its own speed, on a floor under a sun and a lamp that cast shadows.
Characters build_characters(World& w, bool virtualShadows) {
    write_rigs();
    Characters c;
    c.camera = add_view(w);
    w.get<Transform>(c.camera)->position = {0, 4, 9};
    w.get<Transform>(c.camera)->rotation = {-20, 0, 0};
    w.settings().ambientLight = Color{0.2f, 0.2f, 0.25f, 1};
    if (virtualShadows) w.settings().shadowMethod = ShadowMethod::Virtual;
    w.settings().shadowDistance = 40;
    const Entity sun = make(w, "sun", {0, 8, 0});
    w.get<Transform>(sun)->rotation = {-45, 35, 0};
    auto& sl = w.add<Light>(sun);
    sl.type = LightType::Directional;
    sl.castShadows = true;
    const Entity lamp = make(w, "lamp", {-3, 3.0f, 2});
    auto& point = w.add<Light>(lamp);
    point.type = LightType::Point;
    point.range = 8;
    point.intensity = 1.5f;
    point.castShadows = true;
    add_mesh(w, "plane", {0, -0.5f, 0}, Color::hex(0xb0b0b0), 30.0f);
    const char* rigs[4] = {"assets/gpu_rig.gltf", "assets/gpu_rig_two.gltf", "assets/gpu_rig_cut.gltf",
                           "assets/gpu_rig_morph.gltf"};
    for (int i = 0; i < 8; ++i) {
        const Entity e = make(w, "rig", {float(i) * 1.3f - 4.5f, -0.5f, i % 2 ? -2.0f : 0.5f});
        auto& mr = w.add<MeshRenderer>(e);
        mr.mesh = rigs[i % 4];
        mr.color = i % 3 ? Color::hex(0xd09060) : Color::hex(0x6090d0);
        auto& a = w.add<Animator>(e);
        a.clip = i % 4 == 1 ? "Slide" : "Bend";
        a.speed = 0.4f + 0.2f * float(i);
        if (i == 4) w.get<Transform>(e)->scale.x = -1.0f;  // mirrored
        if (i % 4 == 3) c.morphed = e;
        c.rigs.push_back(e);
    }
    return c;
}

void puff(World& w, Entity e, float weight) {
    MorphWeights& m = w.has<MorphWeights>(e) ? *w.get<MorphWeights>(e) : w.add<MorphWeights>(e);
    m.names = Json::array({"puff"});
    m.weights = {weight};
}

}  // namespace

TEST_CASE("gpu scene: skinned and morphed characters are records, drawn, shadowed and moved as on the CPU path") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    {
        World w;
        build_scene(w);
        if (!supported(g, w)) return;
    }
    for (const bool virtualShadows : {false, true}) {
        CAPTURE(virtualShadows);
        if (virtualShadows && !g.renderer.supports("virtualShadows")) continue;
        std::vector<Image> pictures[2];
        for (const bool driven : {false, true}) {
            CAPTURE(driven);
            World w;
            const Characters c = build_characters(w, virtualShadows);
            add_motion_blur(w);
            g.renderer.set_gpu_driven(driven);
            const auto step = [&](float dt) {
                update_animators(w, dt);
                // Every virtual page drawn anew: a kept page keeps the depth range it was drawn with, and the paths dirty
                // different pages, which moves a pixel at a shadow's edge by up to 3/255 (kept pages: the two tests after).
                if (virtualShadows) w.bump_scene_generation();
                return g.render(w, 1.0f / 60.0f);
            };
            const auto keep = [&](Image img) {
                pictures[driven].push_back(std::move(img));
                const RenderStats& s = g.renderer.stats();
                if (!driven) return;
                CHECK(s.gpuInstances == 9);  // the floor and the eight characters
                CHECK(stayed(g).is_null());
            };
            puff(w, c.morphed, 0.3f);
            for (int i = 0; i < 6; ++i) step(0.05f);
            if (virtualShadows) paged(g, w, driven);
            keep(step(0.0f));  // a pose held: no motion
            for (int i = 0; i < 4; ++i) {
                puff(w, c.morphed, 0.3f + 0.1f * float(i + 1));
                keep(step(0.08f));  // moving: the vectors of the pose before
            }
            keep(step(0.0f));  // stopped in the step after the last move
            keep(step(0.0f));
            // One stops being animated and is drawn at rest by the CPU path, then comes back.
            w.remove<Animator>(c.rigs[0]);
            g.render(w, 1.0f / 60.0f);
            if (driven) {
                CHECK(g.renderer.stats().gpuInstances == 8);
                CHECK(stayed(g) == nlohmann::json{{"vertexData", 1}});
            }
            w.add<Animator>(c.rigs[0]).clip = "Bend";
            for (int i = 0; i < 3; ++i) step(0.05f);
            w.destroy(c.rigs[1]);
            w.get<Transform>(c.rigs[2])->position.x += 0.4f;
            step(0.05f);
            if (virtualShadows) paged(g, w, driven);
            pictures[driven].push_back(step(0.0f));
            if (driven) CHECK(g.renderer.stats().gpuInstances == 8);
        }
        REQUIRE(pictures[0].size() == pictures[1].size());
        CHECK(diff_images(pictures[0][0], pictures[0][4], 0.0f).maxError > 0.0);  // the characters do move
        for (std::size_t k = 0; k < pictures[0].size(); ++k) {
            CAPTURE(k);
            check_same(pictures[0][k], pictures[1][k]);
        }
    }
}

TEST_CASE("gpu scene: an animated caster redraws only its virtual shadow pages") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    World w;
    const Characters c = build_characters(w, true);
    if (!supported(g, w) || !g.renderer.supports("virtualShadows")) return;
    for (const Entity rig : c.rigs) w.get<Animator>(rig)->speed = 0.0f;
    update_animators(w, 0.05f);
    paged(g, w, true);
    for (int i = 0; i < 3; ++i) {
        update_animators(w, 0.05f);
        g.render(w);
        CHECK(g.renderer.stats().gpuInstances == 9);
        CHECK(g.renderer.stats().shadowPagesDrawn == 0);
    }
    w.get<Animator>(c.rigs[0])->speed = 1.0f;
    for (int i = 0; i < 3; ++i) {
        update_animators(w, 0.1f);
        g.render(w);
        CHECK(g.renderer.stats().shadowPagesDrawn > 0);
        CHECK(g.renderer.stats().shadowPagesDrawn < g.renderer.stats().shadowPagesResident);
    }
    const Image kept = paged(g, w, true);
    w.bump_scene_generation();
    check_same(kept, paged(g, w, true));
}

// The pages kept from one step to the next on the CPU path hold the pose of the picture, not the one before.
TEST_CASE("gpu scene: on the CPU path an animated caster leaves no virtual shadow page a pose behind") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    World w;
    const Characters c = build_characters(w, true);
    if (!supported(g, w) || !g.renderer.supports("virtualShadows")) return;
    update_animators(w, 0.05f);
    paged(g, w, false);
    float weight = 0.0f;
    for (int i = 0; i < 4; ++i) {
        CAPTURE(i);
        Image kept;
        for (int step = 0; step < 2; ++step) {  // two poses over the pages the first one drew
            update_animators(w, 0.1f);
            puff(w, c.morphed, weight += 0.1f);
            kept = g.draw(w);  // the picture of the step itself: a later frame could make up for a late page
            CHECK(g.renderer.stats().gpuInstances == 0);
            CHECK(g.renderer.stats().shadowPagesDrawn > 0);
            CHECK(g.renderer.stats().shadowPagesDrawn < g.renderer.stats().shadowPagesResident);
        }
        w.bump_scene_generation();  // every page is drawn anew
        // Not check_same: a kept page keeps the depth range it was drawn with, and an edge pixel of the filter may read
        // one or two levels of 255 apart (the same pixel on the path of the records). A shadow a pose behind is far more.
        const Image anew = paged(g, w, false);
        CHECK_MESSAGE(diff_images(kept, anew, 0.0f).maxError <= 2.5 / 255.0, picture_difference(kept, anew, 2));
    }
}

TEST_CASE("gpu scene: still characters write no palettes, and a growing image keeps the poses before") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    {
        World w;
        build_scene(w);
        if (!supported(g, w)) return;
    }
    std::vector<Image> pictures[2];
    for (const bool driven : {false, true}) {
        CAPTURE(driven);
        Own o(g);  // its images of palettes start at their smallest
        REQUIRE(o.ok);
        o.r.set_gpu_driven(driven);
        World w;
        const Characters c = build_characters(w, false);
        add_motion_blur(w);
        const auto step = [&](float dt) {
            update_animators(w, dt);
            return o.frames(w, 1);
        };
        const auto rows = [&] {
            const render::GpuScene* scene = RendererTestAccess::gpu_scene(o.r);
            return scene ? scene->skin_rows_written() : std::uint64_t(0);
        };
        puff(w, c.morphed, 0.3f);
        for (int i = 0; i < 6; ++i) step(0.05f);
        for (const Entity rig : c.rigs) w.get<Animator>(rig)->speed = 0.0f;
        for (int i = 0; i < 2; ++i) step(0.05f);  // both images take the pose that stays
        const std::uint64_t still = rows();
        for (int i = 0; i < 3; ++i) pictures[driven].push_back(step(0.05f));
        CHECK(rows() == still);
        for (const Entity rig : c.rigs) w.get<Animator>(rig)->speed = 1.0f;
        step(0.05f);
        // More records than the images hold, out of sight, in a step where the characters in sight move.
        for (int i = 0; i < 2000; ++i) {
            const Entity e = make(w, "far", {float(i % 50), 0.0f, 200.0f + float(i / 50)});
            w.add<MeshRenderer>(e).mesh = "assets/gpu_rig.gltf";
            w.add<Animator>(e).clip = "Bend";
        }
        const std::uint64_t before = rows();
        pictures[driven].push_back(step(0.08f));
        if (driven) {
            CHECK(o.r.stats().gpuInstances == 2009);
            CHECK(rows() - before >= 64);  // both images, 32 rows each
        }
        pictures[driven].push_back(step(0.08f));
    }
    REQUIRE(pictures[0].size() == pictures[1].size());
    CHECK(diff_images(pictures[0][2], pictures[0][3], 0.0f).maxError > 0.0);  // the characters do move
    for (std::size_t k = 0; k < pictures[0].size(); ++k) {
        CAPTURE(k);
        check_same(pictures[0][k], pictures[1][k]);
    }
}

TEST_CASE("gpu scene: a skinned record with lods changes level with its pose, as on the CPU path") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    {
        World w;
        build_scene(w);
        if (!supported(g, w)) return;
    }
    std::vector<Image> pictures[2];
    for (const bool driven : {false, true}) {
        CAPTURE(driven);
        World w;
        const Characters c = build_characters(w, false);
        add_motion_blur(w);
        for (const Entity rig : {c.rigs[0], c.rigs[4]})  // the second is mirrored
            w.get<MeshRenderer>(rig)->lods = Json::parse(R"([{"mesh":"assets/gpu_rig_cut.gltf","distance":13},
                                                             {"mesh":"assets/gpu_rig_morph.gltf","distance":18}])");
        g.renderer.set_gpu_driven(driven);
        for (int i = 0; i < 3; ++i) {  // the poses before of the motion vectors are one path's own
            update_animators(w, 0.08f);
            g.render(w, 1.0f / 60.0f);
        }
        for (const float back : {0.0f, 4.0f, 9.0f, 4.0f, 0.0f}) {
            CAPTURE(back);
            w.get<Transform>(c.camera)->position = {0, 4.0f + back * 0.36f, 9.0f + back};
            for (int i = 0; i < 2; ++i) {
                update_animators(w, 0.08f);
                pictures[driven].push_back(g.render(w, 1.0f / 60.0f));
                if (!driven) continue;
                CHECK(g.renderer.stats().gpuInstances == 9);
                CHECK(stayed(g).is_null());
            }
        }
    }
    REQUIRE(pictures[0].size() == pictures[1].size());
    for (std::size_t k = 0; k < pictures[0].size(); ++k) {
        CAPTURE(k);
        check_same(pictures[0][k], pictures[1][k]);
    }
}

// The engine has no planar reflection of its own: this is the usual one, a camera under the floor that draws into a
// texture shown in the picture.
TEST_CASE("gpu scene: a mirrored camera under the floor draws the moving characters as on the CPU path") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    {
        World w;
        build_scene(w);
        if (!supported(g, w)) return;
    }
    std::vector<Image> pictures[2];
    for (const bool driven : {false, true}) {
        CAPTURE(driven);
        World w;
        const Characters c = build_characters(w, false);
        const Entity under = make(w, "under", {0, -5, 9});  // the floor is a plane: from below it is not drawn
        auto& camera = w.add<Camera>(under);
        camera = *w.get<Camera>(c.camera);
        camera.renderTarget = "gpu-mirror";
        camera.renderTargetSize = {256, 128};
        w.get<Transform>(under)->rotation = {20, 0, 0};
        const Entity screen = add_mesh(w, "cube", {-1.6f, 2.3f, 6.2f}, Color::white(), 1.0f);  // past the other's view
        w.get<MeshRenderer>(screen)->texture = "target:gpu-mirror";
        w.get<MeshRenderer>(screen)->unlit = true;
        g.renderer.set_gpu_driven(driven);
        for (int i = 0; i < 8; ++i) {
            update_animators(w, 0.08f);
            const Image img = g.render(w, 1.0f / 60.0f);
            if (i < 3) continue;  // the texture is of the frame before
            pictures[driven].push_back(img);
            if (driven) CHECK(g.renderer.stats().gpuVisible > 9);  // records in both views: there are only 9
        }
    }
    REQUIRE(pictures[0].size() == pictures[1].size());
    CHECK(diff_images(pictures[0].front(), pictures[0].back(), 0.0f).maxError > 0.0);
    for (std::size_t k = 0; k < pictures[0].size(); ++k) {
        CAPTURE(k);
        check_same(pictures[0][k], pictures[1][k]);
    }
}

TEST_CASE("gpu scene: a teleported character, out of the picture and back, is as on the CPU path") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    {
        World w;
        build_scene(w);
        if (!supported(g, w)) return;
    }
    std::vector<Image> pictures[2];
    for (const bool driven : {false, true}) {
        CAPTURE(driven);
        World w;
        const Characters c = build_characters(w, false);
        add_motion_blur(w);
        g.renderer.set_gpu_driven(driven);
        const auto step = [&] {
            update_animators(w, 0.08f);
            pictures[driven].push_back(g.render(w, 1.0f / 60.0f));
            if (driven) CHECK(g.renderer.stats().gpuInstances == 9);
        };
        for (int i = 0; i < 3; ++i) {  // the poses before of the motion vectors are one path's own
            update_animators(w, 0.08f);
            g.render(w, 1.0f / 60.0f);
        }
        step();
        const Vec3 home = w.get<Transform>(c.rigs[1])->position;
        for (const Vec3 to : {Vec3{300, -0.5f, 0}, home, Vec3{2.0f, -0.5f, 3.0f}}) {
            w.get<Transform>(c.rigs[1])->position = to;
            w.interp_teleport(c.rigs[1]);
            w.get<Animator>(c.rigs[1])->time += 0.6f;  // and its pose jumps with it
            step();
            step();
        }
    }
    REQUIRE(pictures[0].size() == pictures[1].size());
    for (std::size_t k = 0; k < pictures[0].size(); ++k) {
        CAPTURE(k);
        check_same(pictures[0][k], pictures[1][k]);
    }
}

TEST_CASE("gpu scene: a character whose parent teleports leaves no trail, on both paths") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    {
        World w;
        build_scene(w);
        if (!supported(g, w)) return;
    }
    for (const bool driven : {false, true}) {
        CAPTURE(driven);
        World w;
        const Characters c = build_characters(w, false);
        add_motion_blur(w);
        const Entity root = w.create("root");
        w.add<Transform>(root);
        w.set_parent(c.rigs[1], root);
        g.renderer.set_gpu_driven(driven);
        update_animators(w, 0.08f);
        for (int i = 0; i < 4; ++i) g.render(w, 1.0f / 60.0f);
        w.get<Transform>(root)->position = {1.5f, 0, 1.0f};
        w.interp_teleport(root);
        const Image jumped = g.render(w, 1.0f / 60.0f);
        if (driven) CHECK(g.renderer.stats().gpuInstances == 9);
        g.render(w, 1.0f / 60.0f);
        check_same(jumped, g.render(w, 1.0f / 60.0f));  // as it is when it has stood there for a while
    }
}

TEST_CASE("gpu scene: a raised maxActiveMorphTargets reaches the records already made") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    {
        World w;
        build_scene(w);
        if (!supported(g, w)) return;
    }
    write_rigs();
    // Eight targets of one displacement: how far the mesh swells says how many are blended.
    Json model = Json::parse(test_data("skinned_two_bone.gltf"));
    Json targets = Json::array(), names = Json::array();
    for (int t = 0; t < 8; ++t) {
        targets.push_back(Json::parse(R"({"POSITION":0})"));
        names.push_back("t" + std::to_string(t));
    }
    model["meshes"][0]["primitives"][0]["targets"] = targets;
    model["meshes"][0]["extras"] = Json{{"targetNames", names}};
    REQUIRE(fs::write_text("assets/gpu_rig_eight.gltf", model.dump()).ok());
    const render::QualityLimits full = g.renderer.quality();
    std::vector<Image> pictures[2];
    for (const bool driven : {false, true}) {
        CAPTURE(driven);
        World w;
        add_view(w);
        const Entity rig = make(w, "rig", {0.0f, -0.8f, 0});
        w.add<MeshRenderer>(rig).mesh = "assets/gpu_rig_eight.gltf";
        w.add<Animator>(rig).clip = "Bend";
        auto& m = w.add<MorphWeights>(rig);
        m.names = names;
        m.weights = {0.1f, 0.1f, 0.1f, 0.1f, 0.1f, 0.1f, 0.1f, 0.1f};
        update_animators(w, 0.05f);
        g.renderer.set_gpu_driven(driven);
        for (const int cap : {2, 8}) {
            render::QualityLimits limits = full;
            limits.maxActiveMorphTargets = cap;
            g.renderer.set_quality(limits);
            for (int i = 0; i < 2; ++i) g.render(w);
            pictures[driven].push_back(g.render(w));
            if (driven) CHECK(g.renderer.stats().gpuInstances == 1);
        }
    }
    g.renderer.set_quality(full);
    CHECK(diff_images(pictures[0][0], pictures[0][1], 0.0f).maxError > 0.0);
    for (std::size_t k = 0; k < 2; ++k) {
        CAPTURE(k);
        check_same(pictures[0][k], pictures[1][k]);
    }
}

TEST_CASE("gpu scene: a realtime probe reflects a moving character as on the CPU path") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    const DrivenOff off;
    {
        World w;
        build_scene(w);
        if (!supported(g, w) || !g.renderer.supports("floatTargets")) return;
    }
    std::vector<Image> pictures[2];
    std::vector<std::vector<float>> captures[2];
    for (const bool driven : {false, true}) {
        Own o(g);
        REQUIRE(o.ok);
        o.r.set_gpu_driven(driven);
        write_rigs();
        World w;
        add_view(w);
        const Entity probe = make(w, "probe", {0, 0, 0});
        auto& rp = w.add<ReflectionProbe>(probe);
        rp.mode = ProbeMode::Realtime;
        rp.update = ProbeUpdate::EveryFrame;
        rp.boxSize = {6, 6, 6};
        rp.clear = ProbeClear::Color;
        rp.clearColor = Color{0.8f, 0.1f, 0.6f, 1};
        const Entity mirror = add_mesh(w, "sphere", {-0.8f, 0, 0}, Color::white(), 1.4f);
        w.get<MeshRenderer>(mirror)->metallic = 1.0f;
        w.get<MeshRenderer>(mirror)->roughness = 0.1f;
        const Entity rig = make(w, "rig", {0.9f, -0.8f, 0});
        w.add<MeshRenderer>(rig).mesh = "assets/gpu_rig.gltf";
        w.add<Animator>(rig).clip = "Bend";
        update_animators(w, 0.01f);
        o.frames(w, 20);
        for (int k = 1; k <= 6; ++k) {
            update_animators(w, 0.1f);
            pictures[driven].push_back(o.frames(w, 1));
            render::ProbeTile tile;
            REQUIRE(render::renderer_probe_tile(o.r, probe.bits(), tile));
            std::vector<float> texels;
            std::string error;
            REQUIRE(render::renderer_read_probe_atlas(o.r, tile.x, tile.y, tile.resolution, tile.resolution, texels,
                                                      &error));
            captures[driven].push_back(std::move(texels));
        }
        CHECK((o.r.stats().gpuInstances > 0) == driven);
    }
    CHECK(captures[0].front() != captures[0].back());  // the capture does follow the character
    for (std::size_t k = 0; k < pictures[0].size(); ++k) {
        CAPTURE(k);
        CHECK(captures[0][k] == captures[1][k]);
        check_same(pictures[0][k], pictures[1][k]);
    }
}
