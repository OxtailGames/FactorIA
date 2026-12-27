// M73.4d: baked light probes at runtime (docs/design/ARCHITECTURE_BAKING.md, "Light probes and mixed lights"): a mesh without a lightmap receives the
// probes' SH in place of the sky's ambient, a Baked light lights it only through them, and a scene without probes is drawn as before.
#include "test_util.h"

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <limits>
#include <map>
#include <memory>
#include <string>
#include <vector>

#include "fa/core/image_float.h"
#include "fa/core/jobs.h"
#include "fa/render/lightmap_geometry.h"
#include "fa/scene/light_probes.h"
#include "fa/scene/lightmap_manifest.h"
#include "fa/scene/lightmap_uv.h"
#include "fa/scene/probe_volume.h"
#include "fa/scene/probe_volume_world.h"
#include "fa/scene/time_of_day.h"
#include "fa/scene/world_index.h"
#include "gpu/recording_device.h"
#include "probe_volume_gpu.h"
#include "render_internal.h"
#include "render_scene.h"
#include "renderer_probe_volumes.h"
#include "renderer_test_access.h"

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
// The blocks of a residency on the CPU, for probe_table_sample().
struct TwinBlocks : render::PvBlocks {
    std::vector<float> data;
    const float* texel(int block, int x, int y) const override {
        return data.data() + std::size_t(block - render::kPvFirstBlock) * render::kPvBlockFloats +
               4 * std::size_t(y * render::kGiBlockW + x);
    }
    void put(const ProbeVolumeData& v, const render::PvResidency::Upload& u, const ProbeSkyTransfer& sky) {
        const std::size_t need = std::size_t(u.slot + 1) * render::kPvBlockFloats;
        if (data.size() < need) data.resize(need, 0.0f);
        float* block = data.data() + std::size_t(u.slot) * render::kPvBlockFloats;
        render::probe_volume_block(v, u.probe, block);
        const ShL2 sh = render::probe_volume_resolve(v, u.probe, {}, &sky);
        render::probe_volume_pack_sh(sh, block + 4 * std::size_t((render::kGiBlockH - 1) * render::kGiBlockW));
    }
};
// The same probes on the CPU: the residency the renderer plans for one camera, its blocks and a table per volume.
struct Twin {
    TwinBlocks blocks;
    std::vector<render::PvTable> tables;
    Twin(const std::vector<ProbeVolumeData>& volumes, Vec3 eye) {
        std::size_t probes = 0;
        for (const ProbeVolumeData& v : volumes) probes += v.probe_count();
        render::PvResidency residency;
        residency.reset(volumes, int(probes));
        residency.plan({eye});
        std::vector<render::PvResidency::Upload> uploads;
        residency.step(std::numeric_limits<int>::max(), uploads);
        REQUIRE(residency.settled());
        for (const render::PvResidency::Upload& u : uploads) {
            const ProbeVolumeData& v = volumes[std::size_t(u.volume)];
            blocks.put(v, u, probe_sky_transfer(v.bakedSky));
        }
        for (std::size_t i = 0; i < volumes.size(); ++i)
            tables.push_back(render::build_probe_table(residency.shown(int(i)), volumes[i].maxLevel));
    }
};
// The picture with every probe volume block in, as a capture by command gets it: after a load they arrive over some frames.
Image with_all_blocks(Gfx& g, World& w) {
    const Image first = g.render(w);
    return g.renderer.complete_probe_volumes() > 0 ? g.render(w) : first;
}
Entity add_mesh(World& w, const char* mesh, Vec3 pos, Color color, Vec3 scale = {1, 1, 1}) {
    Entity e = make(w, mesh, pos);
    w.get<Transform>(e)->scale = scale;
    auto& m = w.add<MeshRenderer>(e);
    m.mesh = mesh;
    m.color = color;
    return e;
}
Entity add_light(World& w, LightMode mode, float intensity = 1.0f) {
    Entity e = make(w, "light", {0, 5, 0});
    w.get<Transform>(e)->rotation = {-50, 30, 0};
    auto& l = w.add<Light>(e);
    l.type = LightType::Directional;
    l.intensity = intensity;
    l.mode = mode;
    return e;
}

// The SH of a radiance that is `base` all around plus `xTerm` along x (the real SH of band 1: c[3] is the x term): +x sees base + xTerm * 0.33
// (0.3257 per unit of c[3] after the cosine lobe), -x base - xTerm * 0.33.
ShL2 sh_gray_with_x(float base, Vec3 xTerm) {
    ShL2 s;
    for (Vec3& c : s.c) c = {0, 0, 0};
    s.c[0] = {base * 3.5449077f, base * 3.5449077f, base * 3.5449077f};
    s.c[3] = xTerm;
    return s;
}

// Writes scenes/<name>.lightmap.json with a probe file (one grid group of `size` at the origin, every probe holding `sh`) and, when `page`
// is not empty, one lightmapped entity. Sets SceneSettings.lightmaps.
void write_probe_manifest(World& w, const char* name, const ShL2& sh, Vec3 size = {6, 4, 6},
                          const std::vector<Entity>& lightmapped = {}, const char* pageFile = nullptr) {
    ProbeSet set;
    LightProbeGroup comp;
    comp.size = size;
    comp.spacing = 2.0f;
    REQUIRE(add_probe_group(set, "group", comp, {0, 0, 0}).ok());
    set.sh.assign(set.size(), sh);
    set.valid.assign(set.size(), 1);
    const std::string probesFile = std::string("scenes/") + name + ".lightmap.probes";
    const std::vector<std::uint8_t> bytes = encode_probe_set(set);
    REQUIRE(fs::write_bytes(probesFile, bytes.data(), bytes.size()).ok());
    LightmapManifest m;
    m.uvVersion = kLightmapUvVersion;
    m.settingsHash = "0123456789abcdef";
    if (pageFile) m.pages.push_back({pageFile, 4, 4});
    for (Entity e : lightmapped) {
        LightmapEntry en;
        en.id = w.id_of(e);
        en.mesh = "cube";
        en.page = 0;
        auto geo = render::lightmap_mesh_geometry("cube");
        REQUIRE(geo.ok());
        en.uv = geo->uvKind;
        en.meshHash = lightmap_hash_hex(geo->hash);
        m.entities.push_back(en);
    }
    m.probes.file = probesFile;
    m.probes.count = int(set.size());
    m.probes.invalid = 0;
    const std::string path = std::string("scenes/") + name + ".lightmap.json";
    REQUIRE(fs::write_text(path, lightmap_manifest_to_json(m).dump(2)).ok());
    w.settings().lightmaps = path;
}

float red_minus_blue(const Color& c) { return c.r - c.b; }

}  // namespace

TEST_CASE(
    "light probes: a mesh without a lightmap receives the probes' SH, directionally, in place of the ambient light") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    std::filesystem::create_directories(g.projectDir / "scenes");
    World w;
    add_camera(w, {0, 0, 5}, {0, 0, 0});
    w.settings().ambientLight = Color{0, 0, 0, 1};
    add_mesh(w, "sphere", {0, 0, 0}, Color::white(), {2, 2, 2});
    const Image plain = g.render(w);
    CHECK(plain.pixel(160 + 18, 90).r < 0.05f);
    // A sphere beside a red wall: red light comes from +x (the x term of the SH), nothing from -x.
    write_probe_manifest(w, "dyn", sh_gray_with_x(0.5f, {2.5f, 0, 0}));
    const Image img = g.render(w);
    const Color right = img.pixel(160 + 18, 90), left = img.pixel(160 - 18, 90);
    CHECK(red_minus_blue(right) > 0.2f);
    CHECK(red_minus_blue(left) < -0.2f);
    // A mesh that opts out of global illumination keeps the sky's ambient, a lightmapScale does not matter without a lightmap.
    World w2;
    add_camera(w2, {0, 0, 5}, {0, 0, 0});
    w2.settings().ambientLight = Color{0, 0, 0, 1};
    Entity noGi = add_mesh(w2, "sphere", {0, 0, 0}, Color::white(), {2, 2, 2});
    w2.get<MeshRenderer>(noGi)->receiveGI = false;
    write_probe_manifest(w2, "dyn", sh_gray_with_x(0.5f, {2.5f, 0, 0}));
    CHECK(diff_images(g.render(w2), plain, 0.0f).maxError == 0.0);
}

TEST_CASE(
    "light probes: outside the grid the sky's ambient stays, a probeAnchor inside brings the probes to a mesh outside, "
    "and a lightmapped mesh keeps its page") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    std::filesystem::create_directories(g.projectDir / "scenes");
    // The sphere is 12 m from the origin, 9 m outside the grid's edge: the sky's ambient (black) and the probes' SH is not read.
    World w;
    add_camera(w, {12, 0, 5}, {12, 0, 0});
    w.settings().ambientLight = Color{0, 0, 0, 1};
    Entity sphere = add_mesh(w, "sphere", {12, 0, 0}, Color::white(), {2, 2, 2});
    const Image none = g.render(w);
    write_probe_manifest(w, "far", sh_gray_with_x(0.5f, {2.5f, 0, 0}));
    CHECK(diff_images(g.render(w), none, 0.0f).maxError == 0.0);
    // An anchor at the centre of the grid: the sphere is lit as if it stood there.
    Entity anchor = make(w, "anchor", {0, 0, 0});
    w.get<MeshRenderer>(sphere)->probeAnchor = anchor;
    const Image anchored = g.render(w);
    CHECK(red_minus_blue(anchored.pixel(160 + 18, 90)) > 0.2f);
    CHECK(red_minus_blue(anchored.pixel(160 - 18, 90)) < -0.2f);
    // A lightmapped cube inside the grid reads its (red) page, never the probes' (blue) SH.
    {
        auto img = ImageF::create(4, 4, 3);
        REQUIRE(img.ok());
        for (int y = 0; y < 4; ++y)
            for (int x = 0; x < 4; ++x) {
                float* p = img->at(x, y);
                p[0] = 0.6f;
                p[1] = 0.0f;
                p[2] = 0.0f;
            }
        REQUIRE(save_hdr(*img, "scenes/probe_page.lightmap.0.hdr").ok());
    }
    World w3;
    add_camera(w3, {0, 0, 6}, {0, 0, 0});
    w3.settings().ambientLight = Color{0, 0, 0, 1};
    Entity cube = add_mesh(w3, "cube", {0, 0, 0}, Color::white(), {1.5f, 1.5f, 1.5f});
    write_probe_manifest(w3, "mixedmap", sh_gray_with_x(0.5f, {0, 0, 0}), {6, 4, 6}, {cube},
                         "scenes/probe_page.lightmap.0.hdr");
    const Color c = g.render(w3).pixel(160, 90);
    CHECK(red_minus_blue(c) > 0.15f);
}

TEST_CASE("light probes: a scene without probes is drawn exactly as before, with or without a manifest") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    std::filesystem::create_directories(g.projectDir / "scenes");
    World w;
    add_camera(w, {0, 1, 5}, {0, 0, 0});
    w.settings().ambientLight = Color{0.1f, 0.2f, 0.3f, 1};
    add_mesh(w, "sphere", {0, 0, 0}, Color::hex(0xc08040), {2, 2, 2});
    add_light(w, LightMode::Realtime);
    const Image plain = g.render(w);
    LightmapManifest m;
    m.uvVersion = kLightmapUvVersion;
    m.settingsHash = "0123456789abcdef";
    REQUIRE(fs::write_text("scenes/noprobes.lightmap.json", lightmap_manifest_to_json(m).dump(2)).ok());
    w.settings().lightmaps = "scenes/noprobes.lightmap.json";
    CHECK(diff_images(g.render(w), plain, 0.0f).maxError == 0.0);
}

TEST_CASE(
    "light probes: light mode against receiver, a Baked light lights a probe-covered mesh only through its probes") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    std::filesystem::create_directories(g.projectDir / "scenes");
    // The probes hold black light: every pixel difference below is a light drawn in real time.
    const ShL2 black = sh_gray_with_x(0.0f, {0, 0, 0});
    auto frame = [&](bool withLight, LightMode mode, float x) {
        World w;
        add_camera(w, {x, 2.5f, 6}, {x, 0, 0});
        w.settings().ambientLight = Color{0, 0, 0, 1};
        add_mesh(w, "sphere", {x, 0, 0}, Color::hex(0xc08040), {2, 2, 2});
        if (withLight) add_light(w, mode);
        write_probe_manifest(w, "modes", black);
        return g.render(w);
    };
    // A covered receiver (x = 0): the Baked light is in its probes, so it is not drawn again; Realtime and Mixed light it.
    const Image dark = frame(false, LightMode::Realtime, 0.0f);
    const Image baked = frame(true, LightMode::Baked, 0.0f);
    const Image realtime = frame(true, LightMode::Realtime, 0.0f);
    const Image mixed = frame(true, LightMode::Mixed, 0.0f);
    CHECK(diff_images(dark, baked, 0.0f).maxError == 0.0);
    CHECK(diff_images(dark, realtime, 0.0f).maxError > 0.1);
    CHECK(diff_images(realtime, mixed, 0.0f).maxError ==
          0.0);  // Mixed lights everything in real time, its bounce is baked
    // An uncovered receiver (x = 20): no probe reaches it, so nothing holds the Baked light and it is drawn as a realtime one.
    const Image farBaked = frame(true, LightMode::Baked, 20.0f);
    const Image farRealtime = frame(true, LightMode::Realtime, 20.0f);
    const Image farDark = frame(false, LightMode::Realtime, 20.0f);
    CHECK(diff_images(farBaked, farRealtime, 0.0f).maxError == 0.0);
    CHECK(diff_images(farDark, farBaked, 0.0f).maxError > 0.1);
}

TEST_CASE("light probes: a disabled probeAnchor is the same as none (the bounds centre is used)") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    std::filesystem::create_directories(g.projectDir / "scenes");
    World w;
    add_camera(w, {12, 0, 5}, {12, 0, 0});
    w.settings().ambientLight = Color{0, 0, 0, 1};
    Entity sphere = add_mesh(w, "sphere", {12, 0, 0}, Color::white(), {2, 2, 2});
    write_probe_manifest(w, "anchoroff", sh_gray_with_x(0.5f, {2.5f, 0, 0}));
    const Image none = g.render(w);  // 9 m outside the grid and no anchor: the sky's ambient (black)
    Entity anchor = make(w, "anchor", {0, 0, 0});
    w.get<MeshRenderer>(sphere)->probeAnchor = anchor;
    CHECK(red_minus_blue(g.render(w).pixel(160 + 18, 90)) > 0.2f);  // enabled: lit by the probes at the anchor
    w.set_active(anchor, false);
    CHECK(diff_images(g.render(w), none, 0.0f).maxError == 0.0);  // disabled: as without an anchor
}

TEST_CASE("light probes: instances within a probe group share draws, and the shadow pass draws as without probes") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    std::filesystem::create_directories(g.projectDir / "scenes");
    constexpr int kCount = 48;
    // 48 cubes 5 cm apart along x (2.4 m): every probe holds another light, so the light changes along the row. The sample
    // points snap to a 0.25 m lattice, so the row has at most ten different keys.
    auto draws = [&](bool probes, bool shadows) {
        World w;
        add_camera(w, {0, 2, 6}, {0, 0, 0});
        w.settings().ambientLight = Color{0.1f, 0.1f, 0.1f, 1};
        for (int i = 0; i < kCount; ++i)
            add_mesh(w, "cube", {-1.2f + 0.05f * float(i), 0, 0}, Color::white(), {0.04f, 0.04f, 0.04f});
        Entity light = add_light(w, LightMode::Realtime);
        w.get<Light>(light)->castShadows = shadows;
        if (probes) {
            ProbeSet set;
            LightProbeGroup comp;
            comp.size = {6, 4, 6};
            comp.spacing = 1.0f;
            REQUIRE(add_probe_group(set, "group", comp, {0, 0, 0}).ok());
            set.sh.resize(set.size());
            for (std::size_t i = 0; i < set.size(); ++i)
                set.sh[i] = sh_gray_with_x(0.1f + 0.2f * (set.positions[i].x + 3.0f), {0, 0, 0});
            set.valid.assign(set.size(), 1);
            const std::vector<std::uint8_t> bytes = encode_probe_set(set);
            REQUIRE(fs::write_bytes("scenes/inst.lightmap.probes", bytes.data(), bytes.size()).ok());
            LightmapManifest m;
            m.uvVersion = kLightmapUvVersion;
            m.settingsHash = "0123456789abcdef";
            m.probes.file = "scenes/inst.lightmap.probes";
            m.probes.count = int(set.size());
            REQUIRE(fs::write_text("scenes/inst.lightmap.json", lightmap_manifest_to_json(m).dump(2)).ok());
            w.settings().lightmaps = "scenes/inst.lightmap.json";
        }
        g.render(w);
        return g.renderer.stats().drawCalls;
    };
    const int plainLit = draws(false, false), plainShadowed = draws(false, true);
    const int probeLit = draws(true, false), probeShadowed = draws(true, true);
    CHECK(plainShadowed > plainLit);                              // the shadow pass does draw
    CHECK(probeLit < kCount / 3);                                 // far fewer than one draw per cube
    CHECK(probeLit > plainLit);                                   // the light does differ along the row
    CHECK(probeShadowed - probeLit == plainShadowed - plainLit);  // shadow draws: as without probes
}

TEST_CASE(
    "light probes: render.light_probes tells a group edited after the bake (stale) and one added since (unbaked)") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    std::filesystem::create_directories(g.projectDir / "scenes");
    World w;
    Entity probes = make(w, "probes", {0, 0, 0});
    auto& comp = w.add<LightProbeGroup>(probes);
    comp.size = {6, 4, 6};
    comp.spacing = 2.0f;
    // The file holds what the scene asked for at the bake time.
    ProbeSet baked;
    REQUIRE(collect_probe_groups(w, baked).ok());
    REQUIRE(baked.groups.size() == 1);
    baked.sh.assign(baked.size(), sh_gray_with_x(0.5f, {0, 0, 0}));
    baked.valid.assign(baked.size(), 1);
    const std::vector<std::uint8_t> bytes = encode_probe_set(baked);
    REQUIRE(fs::write_bytes("scenes/stale.lightmap.probes", bytes.data(), bytes.size()).ok());
    LightmapManifest m;
    m.uvVersion = kLightmapUvVersion;
    m.settingsHash = "0123456789abcdef";
    m.probes.file = "scenes/stale.lightmap.probes";
    m.probes.count = int(baked.size());
    REQUIRE(fs::write_text("scenes/stale.lightmap.json", lightmap_manifest_to_json(m).dump(2)).ok());
    w.settings().lightmaps = "scenes/stale.lightmap.json";

    Json r = g.renderer.light_probes_report(w, kNullEntity);
    REQUIRE(r["groups"].size() == 1);
    CHECK(r["groups"][0]["stale"].get<bool>() == false);
    CHECK(r["unbaked"].size() == 0);
    // Resized after the bake: the baked group is stale and the scene's one is not in the file.
    w.get<LightProbeGroup>(probes)->size = {8, 4, 6};
    r = g.renderer.light_probes_report(w, kNullEntity);
    CHECK(r["groups"][0]["stale"].get<bool>() == true);
    REQUIRE(r["unbaked"].size() == 1);
    CHECK(r["unbaked"][0].get<std::string>() == w.id_of(probes));
    // Back as baked, plus a second group: the first is fine, the new one is unbaked.
    w.get<LightProbeGroup>(probes)->size = {6, 4, 6};
    Entity extra = make(w, "extra", {20, 0, 0});
    auto& c2 = w.add<LightProbeGroup>(extra);
    c2.size = {4, 4, 4};
    c2.spacing = 2.0f;
    r = g.renderer.light_probes_report(w, kNullEntity);
    CHECK(r["groups"][0]["stale"].get<bool>() == false);
    REQUIRE(r["unbaked"].size() == 1);
    CHECK(r["unbaked"][0].get<std::string>() == w.id_of(extra));
}

TEST_CASE("light probes: render.light_probes lists a ProbeVolume, tells when it is stale and lights a mesh with it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    std::filesystem::create_directories(g.projectDir / "scenes");
    World w;
    Entity floor = add_mesh(w, "cube", {0, -0.25f, 0}, {1, 1, 1, 1}, {6, 0.5f, 6});
    w.get<MeshRenderer>(floor)->lightmapScale = 0;
    Entity ball = add_mesh(w, "sphere", {0.2f, 1, 0.3f}, {1, 1, 1, 1});
    Entity gi = make(w, "gi", {0, 0, 0});
    w.add<ProbeVolumeComponent>(gi).minSpacing = 1.0f;

    auto specs = collect_probe_volumes(w);
    REQUIRE(specs.ok());
    REQUIRE(specs->size() == 1);
    // The volume as a bake would write it: a floor under an open sky.
    BakeScene scene;
    BakeMesh quad;
    quad.name = "floor";
    quad.positions = {{-3, 0, -3}, {3, 0, -3}, {3, 0, 3}, {-3, 0, 3}};
    quad.indices = {0, 2, 1, 0, 3, 2};
    quad.atlas = -1;
    scene.meshes = {quad};
    scene.sky.zenith = scene.sky.horizon = scene.sky.ground = {0.5f, 0.5f, 0.5f};
    ProbePlacement placement = (*specs)[0].placement;
    placement.triangles = {{-3, 0, -3}, {3, 0, 3}, {3, 0, -3}, {-3, 0, -3}, {-3, 0, 3}, {3, 0, 3}};
    auto layout = place_probe_bricks(placement);
    REQUIRE(layout.ok());
    BakeSettings st;
    st.samples = 16;
    st.bounces = 0;
    ProbeSet set;
    set.volumes.resize(1);
    REQUIRE(bake_probe_volume(scene, {}, *layout, st, (*specs)[0].bake, {}, set.volumes[0]).ok());
    set.volumes[0].id = (*specs)[0].id;
    set.volumes[0].hash = (*specs)[0].hash;
    set.volumes[0].bakedSky = probe_sky_sh(scene.sky);
    const std::vector<std::uint8_t> bytes = encode_probe_set(set);
    REQUIRE(fs::write_bytes("scenes/volume.lightmap.probes", bytes.data(), bytes.size()).ok());
    LightmapManifest m;
    m.uvVersion = kLightmapUvVersion;
    m.settingsHash = "0123456789abcdef";
    m.probes.file = "scenes/volume.lightmap.probes";
    m.probes.count = 0;
    REQUIRE(fs::write_text("scenes/volume.lightmap.json", lightmap_manifest_to_json(m).dump(2)).ok());
    w.settings().lightmaps = "scenes/volume.lightmap.json";

    Json r = g.renderer.light_probes_report(w, ball);
    CHECK(r["baked"] == true);
    REQUIRE(r["volumes"].size() == 1);
    CHECK(r["volumes"][0]["id"] == w.id_of(gi));
    CHECK(r["volumes"][0]["stale"] == false);
    CHECK(r["volumes"][0]["enabled"] == true);
    CHECK(r["volumes"][0]["probes"].get<std::size_t>() == set.volumes[0].probe_count());
    CHECK(r["unbakedVolumes"].size() == 0);
    CHECK(r["entity"]["source"] == "probes");
    CHECK(r["entity"]["coverage"].get<double>() > 0.9);

    w.get<ProbeVolumeComponent>(gi)->density = 2.0f;
    Entity extra = make(w, "extra", {0, 0, 0});
    w.add<ProbeVolumeComponent>(extra);
    r = g.renderer.light_probes_report(w, kNullEntity);
    CHECK(r["volumes"][0]["stale"] == true);
    REQUIRE(r["unbakedVolumes"].size() == 1);
    CHECK(r["unbakedVolumes"][0] == w.id_of(extra));
}

namespace {

// A solid box of the bake scene (and of the placement), its faces wound to look outwards.
void add_bake_box(BakeScene& scene, ProbePlacement& placement, Vec3 lo, Vec3 hi) {
    BakeMesh m;
    m.name = "box";
    m.atlas = -1;
    const Vec3 c[6][4] = {{{hi.x, lo.y, lo.z}, {hi.x, hi.y, lo.z}, {hi.x, hi.y, hi.z}, {hi.x, lo.y, hi.z}},
                          {{lo.x, lo.y, lo.z}, {lo.x, lo.y, hi.z}, {lo.x, hi.y, hi.z}, {lo.x, hi.y, lo.z}},
                          {{lo.x, hi.y, lo.z}, {lo.x, hi.y, hi.z}, {hi.x, hi.y, hi.z}, {hi.x, hi.y, lo.z}},
                          {{lo.x, lo.y, lo.z}, {hi.x, lo.y, lo.z}, {hi.x, lo.y, hi.z}, {lo.x, lo.y, hi.z}},
                          {{lo.x, lo.y, hi.z}, {hi.x, lo.y, hi.z}, {hi.x, hi.y, hi.z}, {lo.x, hi.y, hi.z}},
                          {{lo.x, lo.y, lo.z}, {lo.x, hi.y, lo.z}, {hi.x, hi.y, lo.z}, {hi.x, lo.y, lo.z}}};
    for (const auto& face : c) {
        const std::uint32_t base = std::uint32_t(m.positions.size());
        m.positions.insert(m.positions.end(), std::begin(face), std::end(face));
        for (std::uint32_t k : {0u, 1u, 2u, 0u, 2u, 3u}) {
            m.indices.push_back(base + k);
            placement.triangles.push_back(face[k]);
        }
    }
    scene.meshes.push_back(std::move(m));
}

// `set` as the baked probes of scenes/<name>, and `w` reading them, with no ambient light of its own.
void write_probe_bake(World& w, const char* name, const ProbeSet& set) {
    const std::vector<std::uint8_t> bytes = encode_probe_set(set);
    const std::string base = std::string("scenes/") + name + ".lightmap";
    REQUIRE(fs::write_bytes(base + ".probes", bytes.data(), bytes.size()));
    LightmapManifest m;
    m.uvVersion = kLightmapUvVersion;
    m.settingsHash = "0123456789abcdef";
    m.probes.file = base + ".probes";
    REQUIRE(fs::write_text(base + ".json", lightmap_manifest_to_json(m).dump(2)));
    w.settings().lightmaps = base + ".json";
    w.settings().ambientLight = Color{0, 0, 0, 1};
}

// A dark closed room (x < 0.18) next to open ground under a grey sky (x > 0.28), a 10 cm wall between them, with a ProbeVolume over
// both baked as `scenes/<name>`. The world holds the volume only: what the tests draw is what they add.
// `cellSize` above 0: the chunks of the file follow world cells that wide, from the origin.
ProbeSet write_two_rooms(World& w, const char* name, ProbeSkySource sky = ProbeSkySource::None, float ground = 0.2f,
                         double cellSize = 0.0) {
    Entity gi = make(w, "gi", {0.5f, 1.25f, 0});
    auto& v = w.add<ProbeVolumeComponent>(gi);
    v.fitScene = false;
    v.size = {5, 2.5f, 4};
    v.minSpacing = 0.5f;
    v.skyOcclusion = sky != ProbeSkySource::None;
    auto specs = collect_probe_volumes(w);
    REQUIRE(specs);
    REQUIRE(specs.value().size() == 1);
    const ProbeVolumeSpec& spec = specs.value()[0];
    BakeScene scene;
    ProbePlacement placement = spec.placement;
    add_bake_box(scene, placement, {-2, -ground, -2}, {3, 0, 2});            // ground
    add_bake_box(scene, placement, {-1.9f, 0, -1.6f}, {-1.8f, 2, 1.6f});     // the dark room: back,
    add_bake_box(scene, placement, {-1.9f, 0, -1.6f}, {0.28f, 2, -1.5f});    // sides,
    add_bake_box(scene, placement, {-1.9f, 0, 1.5f}, {0.28f, 2, 1.6f});      //
    add_bake_box(scene, placement, {-1.9f, 2, -1.6f}, {0.28f, 2.1f, 1.6f});  // ceiling,
    add_bake_box(scene, placement, {0.18f, 0, -1.5f}, {0.28f, 2, 1.5f});     // and the wall to the lit side
    scene.sky.zenith = scene.sky.horizon = scene.sky.ground = {1, 1, 1};
    auto layout = place_probe_bricks(placement);
    REQUIRE(layout);
    BakeSettings st;
    st.samples = 64;
    st.bounces = 0;
    ProbeSet set;
    set.volumes.resize(1);
    REQUIRE(bake_probe_volume(scene, {}, layout.value(), st, spec.bake, {}, set.volumes[0]));
    set.volumes[0].id = spec.id;
    set.volumes[0].hash = spec.hash;
    set.volumes[0].skySource = sky;
    set.volumes[0].cellSize = cellSize;
    write_probe_bake(w, name, set);
    return set;
}

}  // namespace

TEST_CASE("light probes: a mesh 5 cm from a thin wall gets the light of its side of a ProbeVolume") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    std::filesystem::create_directories(g.projectDir / "scenes");
    // The grey of a small ball as the camera sees it, the camera on the same side of the wall as the ball.
    auto seen = [&](Vec3 at, float camX) {
        g.renderer.clear_asset_cache();
        World w;
        write_two_rooms(w, "rooms");
        add_camera(w, {camX, at.y, at.z}, at);
        add_mesh(w, "sphere", at, Color::white(), {0.06f, 0.06f, 0.06f});
        const Image img = g.render(w);
        return img.pixel(img.width / 2, img.height / 2).r;
    };
    // 0.13 and 0.33 are 5 cm from the faces of the wall (0.18 and 0.28). Their points rounded to 0.25 m are both 0.25: inside it.
    const float dark = seen({0.13f, 1, 0}, -0.6f);
    const float farDark = seen({-0.6f, 1, 0}, -1.4f);
    const float lit = seen({0.33f, 1, 0}, 1.2f);
    MESSAGE("dark " << dark << ", far dark " << farDark << ", lit " << lit);
    CHECK(lit > 0.5f);
    CHECK(farDark < 0.1f);
    CHECK(dark < farDark + 0.015f);  // as dark as in the middle of its room
}

TEST_CASE("light probes: a still frame of the renderer's scene works out no sky table of a ProbeVolume") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    std::filesystem::create_directories(g.projectDir / "scenes");
    g.renderer.clear_asset_cache();
    World w;
    write_two_rooms(w, "skyrooms", ProbeSkySource::Ambient);
    w.settings().ambientLight = Color{0.5f, 0.5f, 0.5f, 1};
    add_mesh(w, "sphere", {1.5f, 0.5f, 0}, Color::white(), {0.1f, 0.1f, 0.1f});
    render::Assets assets(*render::renderer_gpu(g.renderer));
    render::RenderScene scene;
    scene.build(w, assets, kNullEntity, false);
    REQUIRE(scene.has_probes());
    CHECK(scene.sky_tables_computed() == 1);
    for (int i = 0; i < 3; ++i) scene.build(w, assets, kNullEntity, false);
    CHECK(scene.sky_tables_computed() == 1);
    w.settings().ambientLight = Color{0.25f, 0.5f, 0.75f, 1};
    scene.build(w, assets, kNullEntity, false);
    CHECK(scene.sky_tables_computed() == 2);
    scene.reset();
    assets.clear();
}

TEST_CASE("light probes: equal meshes in even light of a ProbeVolume share draws") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    std::filesystem::create_directories(g.projectDir / "scenes");
    // 100 coins 10 cm apart: on open ground (even light), along the lit face of the wall and in the dark room (dim, uneven).
    auto draws = [&](Vec3 corner) {
        g.renderer.clear_asset_cache();
        World w;
        write_two_rooms(w, "coins");
        add_camera(w, corner + Vec3{0.45f, 2.5f, 2}, corner + Vec3{0.45f, 0, 0.45f});
        for (int i = 0; i < 100; ++i)
            add_mesh(w, "cube", corner + Vec3{0.1f * float(i % 10), 0, 0.1f * float(i / 10)}, Color::white(),
                     {0.04f, 0.04f, 0.04f});
        g.render(w);
        return g.renderer.stats().drawCalls;
    };
    const int open = draws({1.5f, 0.1f, -0.5f}), atWall = draws({0.3f, 0.1f, -0.5f}), dim = draws({-1.0f, 0.1f, -0.5f});
    MESSAGE("draws of 100 coins: open " << open << ", at the wall " << atWall << ", dark room " << dim);
    CHECK(open < 100 / 2);
}

namespace {

// A black sky and clear colour, so a pixel that sees no mesh is black.
void black_sky(World& w) { w.settings().skyColor = w.settings().horizonColor = Color{0, 0, 0, 1}; }

// The floor and the wall of the two rooms as meshes (the bake's boxes are not drawn).
void add_two_rooms_meshes(World& w) {
    add_mesh(w, "cube", {-0.81f, -0.1f, 0}, Color::white(), {1.98f, 0.2f, 3});
    add_mesh(w, "cube", {1.14f, -0.1f, 0}, Color::white(), {1.72f, 0.2f, 3});
    add_mesh(w, "cube", {0.23f, 1, 0}, Color::white(), {0.1f, 2, 3});
}

Image crop(const Image& img, int x, int y, int w, int h) {
    Image out{w, h, std::vector<std::uint8_t>(std::size_t(w) * std::size_t(h) * 4)};
    for (int j = 0; j < h; ++j)
        for (int i = 0; i < w; ++i) out.set_pixel(i, j, img.pixel(x + i, y + j));
    return out;
}

float max_red(const Image& img, int x0, int y0, int x1, int y1) {
    float best = 0.0f;
    for (int y = y0; y < y1; ++y)
        for (int x = x0; x < x1; ++x) best = std::max(best, img.pixel(x, y).r);
    return best;
}
float mean_red(const Image& img, int x0, int y0, int x1, int y1) {
    double sum = 0;
    for (int y = y0; y < y1; ++y)
        for (int x = x0; x < x1; ++x) sum += img.pixel(x, y).r;
    return float(sum / double((x1 - x0) * (y1 - y0)));
}
float min_red(const Image& img, int x0, int y0, int x1, int y1) {
    float best = 1.0f;
    for (int y = y0; y < y1; ++y)
        for (int x = x0; x < x1; ++x) best = std::min(best, img.pixel(x, y).r);
    return best;
}

}  // namespace

TEST_CASE("probe volumes on the GPU: no light comes through a 10 cm wall, on the floor, the wall or in the fog") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    std::filesystem::create_directories(g.projectDir / "scenes");
    ProbeSet set;
    auto picture = [&](Vec3 eye, Vec3 at, bool fog) {
        g.renderer.clear_asset_cache();
        World w;
        // On solid ground: under a thin slab is open sky, and the probes there would light the foot of the wall from below.
        set = write_two_rooms(w, "floors", ProbeSkySource::None, 2.0f);
        black_sky(w);
        add_camera(w, eye, at);
        add_two_rooms_meshes(w);
        // The fog is drawn where a mesh is: a black board across the way out, past the volume, so the open air ahead shows alone.
        add_mesh(w, "cube", {3.5f, 1.4f, 0}, Color{0, 0, 0, 1}, {0.1f, 3, 3});
        w.settings().volumetricFog = fog;
        w.settings().volumetricDensity = 0.3f;
        return with_all_blocks(g, w);
    };
    const Image dark = picture({-1.2f, 1.4f, 0}, {0.18f, 0, 0}, false);
    // The middle of the picture: the wall and the floor up to 1.2 m to each side. Nearer than 30 cm to the room's side walls
    // the probes beyond them (10 cm too) are within a cell and give some light, to sample_probe_volume as much as here.
    CHECK(max_red(dark, 60, 0, 260, dark.height) < 0.08f);
    const Image lit = picture({1.6f, 1.4f, 0}, {0.6f, 0, 0}, false);
    MESSAGE("dark side: max " << max_red(dark, 60, 0, 260, dark.height));
    MESSAGE("lit side: centre " << lit.pixel(lit.width / 2, lit.height / 2).r);
    CHECK(min_red(lit, lit.width / 2 - 20, lit.height / 2 - 20, lit.width / 2 + 20, lit.height / 2 + 20) > 0.3f);
    // The pixel reads what the CPU reads (the GPU reads a little off the surface, where this open floor is as lit).
    const ProbeVolumeSample cpu = sample_probe_volume(set.volumes[0], {0.6f, 0.08f, 0}, {}, nullptr);
    CHECK(cpu.coverage == doctest::Approx(1.0f));
    CHECK(lit.pixel(lit.width / 2, lit.height / 2).r ==
          doctest::Approx(sh_irradiance(cpu.sh, {0, 1, 0}).x).epsilon(0.08));
    // The medium in the dark room gets none of the sky either, that outside does.
    const Image darkFog = picture({-1.2f, 1.4f, 0}, {0.18f, 0, 0}, true);
    const Image litFog = picture({1.6f, 1.4f, 0}, {2.6f, 1.4f, 0}, true);
    MESSAGE("fog: dark room max " << max_red(darkFog, 60, 0, 260, darkFog.height) << ", outside "
                                  << mean_red(litFog, 140, 60, 180, 100));
    CHECK(max_red(darkFog, 60, 0, 260, darkFog.height) < 0.08f);
    CHECK(mean_red(litFog, 140, 60, 180, 100) > 0.1f);
}

TEST_CASE("probe volumes on the GPU: the pixels read what the CPU twin reads, with the normal and the view") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    std::filesystem::create_directories(g.projectDir / "scenes");
    g.renderer.clear_asset_cache();
    World w;
    const ProbeSet set = write_two_rooms(w, "twin", ProbeSkySource::None, 2.0f);
    black_sky(w);
    const Vec3 eye{2.4f, 2.6f, 1.1f};
    add_camera(w, eye, {0.6f, 0.2f, -0.2f});
    add_two_rooms_meshes(w);
    const Image img = with_all_blocks(g, w);

    const std::vector<ProbeVolumeData>& volumes = set.volumes;
    const Twin twin(volumes, eye);
    const render::PvTable& table = twin.tables[0];
    const TwinBlocks& blocks = twin.blocks;
    int points = 0, moved = 0;
    double worst = 0;
    auto compare = [&](Vec3 p, Vec3 n) {
        const Vec3 view = normalize(eye - p);
        const render::PvSample s =
            render::probe_table_sample(table, blocks, volumes[0].minSpacing, volumes[0].maxDistance, p, &n, &view);
        const render::PvSample flat =
            render::probe_table_sample(table, blocks, volumes[0].minSpacing, volumes[0].maxDistance, p);
        const float want = std::min(1.0f, sh_irradiance(s.sh, n).x * s.coverage);
        moved += std::fabs(want - std::min(1.0f, sh_irradiance(flat.sh, n).x * flat.coverage)) > 4.0f / 255.0f;
        const Vec2 at = g.renderer.world_to_screen(p);
        REQUIRE(at.x >= 1);
        REQUIRE(at.x < float(img.width - 1));
        REQUIRE(at.y >= 1);
        REQUIRE(at.y < float(img.height - 1));
        // The pixel the point falls in: its centre is up to half a pixel off, where the light hardly changes.
        const float have = img.pixel(int(at.x), int(at.y)).r;
        worst = std::max(worst, double(std::fabs(have - want)));
        INFO("point " << p.x << ", " << p.y << ", " << p.z << ": pixel " << have << ", CPU " << want);
        CHECK(std::fabs(have - want) <= 4.0f / 255.0f);
        ++points;
    };
    for (int i = 0; i < 6; ++i)  // the floor of the lit side
        for (int k = 0; k < 6; ++k) compare({0.43f + 0.25f * float(i), 0.0f, -1.2f + 0.45f * float(k)}, {0, 1, 0});
    for (int i = 0; i < 4; ++i)  // and the face of the wall
        for (int k = 0; k < 4; ++k) compare({0.28f, 0.12f + 0.4f * float(i), -1.0f + 0.6f * float(k)}, {1, 0, 0});
    MESSAGE(points << " points, worst " << worst * 255.0 << "/255, " << moved << " where the normal matters");
    CHECK(points == 52);
    CHECK(moved > 3);  // or the offset and the backface weight are not under test
}

TEST_CASE("probe volumes on the GPU: two volumes that overlap are combined as the CPU twin combines them") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    std::filesystem::create_directories(g.projectDir / "scenes");
    g.renderer.clear_asset_cache();
    World w;
    const ProbeSet first = write_two_rooms(w, "overlap", ProbeSkySource::None, 2.0f);
    black_sky(w);
    // A finer volume over a part of the first one, second in the scene and darker: it goes over the first where it covers.
    Entity fine = make(w, "fine", {1.3f, 0.5f, 0});
    {
        auto& v = w.add<ProbeVolumeComponent>(fine);
        v.fitScene = false;
        v.size = {1.4f, 1.0f, 1.4f};
        v.minSpacing = 0.25f;
        v.skyOcclusion = false;
        v.intensity = 0.4f;
    }
    auto specs = collect_probe_volumes(w);
    REQUIRE(specs);
    REQUIRE(specs.value().size() == 2);
    ProbeSet set = first;
    set.volumes.resize(2);
    {
        const std::size_t at = specs.value()[0].id == first.volumes[0].id ? 1 : 0;
        const ProbeVolumeSpec& spec = specs.value()[at];
        BakeScene scene;
        ProbePlacement placement = spec.placement;
        add_bake_box(scene, placement, {-2, -2, -2},
                     {3, 0, 2});  // the ground alone: its light differs from the first one's
        scene.sky.zenith = scene.sky.horizon = scene.sky.ground = {1, 1, 1};
        auto layout = place_probe_bricks(placement);
        REQUIRE(layout);
        BakeSettings st;
        st.samples = 64;
        st.bounces = 0;
        REQUIRE(bake_probe_volume(scene, {}, layout.value(), st, spec.bake, {}, set.volumes[1]));
        set.volumes[1].id = spec.id;
        set.volumes[1].hash = spec.hash;
        set.volumes[1].skySource = ProbeSkySource::None;
    }
    write_probe_bake(w, "overlap", set);
    const Vec3 eye{2.4f, 2.6f, 1.1f};
    add_camera(w, eye, {0.9f, 0.1f, -0.2f});
    add_two_rooms_meshes(w);
    const Image img = with_all_blocks(g, w);

    const Twin twin(set.volumes, eye);
    std::vector<render::PvVolumeView> views;
    for (std::size_t i = 0; i < set.volumes.size(); ++i)
        views.push_back({&twin.tables[i], set.volumes[i].minSpacing, set.volumes[i].maxDistance, i == 0 ? 1.0f : 0.4f});
    const std::vector<render::PvVolumeView> alone{views[0]};

    int points = 0, mixed = 0;
    for (int i = 0; i < 9; ++i)
        for (int k = 0; k < 7; ++k) {
            const Vec3 p{0.4f + 0.18f * float(i), 0.0f, -0.93f + 0.31f * float(k)};  // on the lit floor
            const Vec3 n{0, 1, 0}, view = normalize(eye - p);
            const render::PvSample s = render::probe_tables_sample(views, twin.blocks, p, &n, &view);
            const render::PvSample one = render::probe_tables_sample(alone, twin.blocks, p, &n, &view);
            const float want = std::min(1.0f, sh_irradiance(s.sh, n).x * s.coverage);
            mixed += std::fabs(want - std::min(1.0f, sh_irradiance(one.sh, n).x * one.coverage)) > 4.0f / 255.0f;
            const Vec2 at = g.renderer.world_to_screen(p);
            REQUIRE(at.x >= 1);
            REQUIRE(at.x < float(img.width - 1));
            REQUIRE(at.y >= 1);
            REQUIRE(at.y < float(img.height - 1));
            const float have = img.pixel(int(at.x), int(at.y)).r;
            INFO("point " << p.x << ", " << p.z << ": pixel " << have << ", CPU " << want);
            CHECK(std::fabs(have - want) <= 6.0f / 255.0f);
            ++points;
        }
    MESSAGE(points << " points, " << mixed << " where the second volume matters");
    CHECK(points == 63);
    CHECK(mixed > 8);
}

TEST_CASE("probe volumes on the GPU: a RealtimeGI or a ReflectionProbe that goes stops lighting, the volume stays") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    std::filesystem::create_directories(g.projectDir / "scenes");
    g.renderer.clear_asset_cache();
    World w;
    write_two_rooms(w, "leftovers");
    black_sky(w);
    add_camera(w, {1.6f, 1.4f, 0}, {0.6f, 0, 0});
    add_two_rooms_meshes(w);
    const std::string bake = w.settings().lightmaps;
    const Entity gi = make(w, "gi", {0, 1.5f, 0});
    auto add_grid = [&] {
        auto& c = w.add<RealtimeGI>(gi);
        c.size = {4, 2, 4};
        c.spacing = 2.0f;
        c.resolution = 16;
    };
    const Entity probe = make(w, "probe", {1.6f, 1.4f, 0});
    auto add_probe = [&] {
        auto& c = w.add<ReflectionProbe>(probe);
        c.mode = ProbeMode::Realtime;
        c.resolution = 64;
    };
    auto frames = [&](int n) {
        Image img;
        for (int i = 0; i < n; ++i) img = with_all_blocks(g, w);
        return img;
    };
    const Image alone = frames(3);
    REQUIRE(g.renderer.gi_report().empty());
    REQUIRE(g.renderer.probe_report().empty());
    const int used = RendererTestAccess::probe_volume_counters(g.renderer).used;
    REQUIRE(used > 0);

    // Each goes (removed, or its entity disabled) in one frame, with nothing else left but the volume, and comes back.
    for (const bool disable : {false, true}) {
        INFO("disable " << disable);
        add_grid();
        frames(3);
        const Json grids = g.renderer.gi_report();
        if (!grids.empty()) REQUIRE(grids["grids"].size() == 1);  // empty: this GPU keeps no report of it
        if (disable)
            w.set_active(gi, false);
        else
            w.remove<RealtimeGI>(gi);
        frames(1);
        CHECK(g.renderer.gi_report().empty());
        CHECK(RendererTestAccess::probe_volume_counters(g.renderer).used == used);
        CHECK(RendererTestAccess::probe_volume_counters(g.renderer).uploads == 0);  // the volume's pool stayed
        if (disable) {
            w.set_active(gi, true);
            frames(3);
            CHECK(g.renderer.gi_report().empty() == grids.empty());
            w.remove<RealtimeGI>(gi);
        }

        add_probe();
        frames(8);
        REQUIRE(g.renderer.probe_report()["probes"].size() == 1);
        if (disable)
            w.set_active(probe, false);
        else
            w.remove<ReflectionProbe>(probe);
        frames(1);
        CHECK(g.renderer.probe_report().empty());
        CHECK(RendererTestAccess::probe_volume_counters(g.renderer).uploads == 0);
        if (disable) {
            w.set_active(probe, true);
            frames(8);
            CHECK(g.renderer.probe_report()["probes"].size() == 1);
            w.remove<ReflectionProbe>(probe);
        }
        const Image after = frames(2);
        CHECK(diff_images(after, alone, 0.0f).maxError <= 2.0 / 255.0);
    }

    // The volume goes (the scene names no bake) with each of the two there, and comes back: the atlas is made again both
    // times and they capture again.
    for (const bool grid : {true, false}) {
        INFO("grid " << grid);
        grid ? add_grid() : add_probe();
        auto ready = [&] {
            const char* list = grid ? "grids" : "probes";
            Json report;
            for (int i = 0; i < 120; ++i) {
                frames(1);
                report = grid ? g.renderer.gi_report() : g.renderer.probe_report();
                if (grid && report.empty()) return;  // this GPU keeps no grid
                if (!report.empty() && report[list][0]["state"] == "ready") break;
            }
            INFO("report " << report.dump(2));
            REQUIRE(!report.empty());
            CHECK(report[list][0]["state"] == "ready");
        };
        ready();
        w.settings().lightmaps.clear();
        ready();
        CHECK(RendererTestAccess::probe_volume_counters(g.renderer).used == 0);
        w.settings().lightmaps = bake;
        ready();
        CHECK(RendererTestAccess::probe_volume_counters(g.renderer).used == used);
        grid ? w.remove<RealtimeGI>(gi) : w.remove<ReflectionProbe>(probe);
        frames(1);
    }
}

TEST_CASE("probe volumes on the GPU: cells of a streamed world come and go, memory and pool flat, no job left") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    std::filesystem::create_directories(g.projectDir / "scenes");
    struct JobsGuard {
        bool started = jobs::threads_supported() && jobs::start(jobs::Settings::threads(2)).ok();
        ~JobsGuard() {
            if (started) jobs::stop();
        }
    } jobsGuard;
    g.renderer.clear_asset_cache();
    World w;
    const ProbeSet baked = write_two_rooms(w, "streamed", ProbeSkySource::None, 0.2f, 2.0);
    black_sky(w);
    add_camera(w, {1.6f, 1.4f, 1.0f}, {1.2f, 0, 0});
    add_two_rooms_meshes(w);

    // The world's cells: everything in, the lit side alone (x >= 0), nothing.
    WorldCellSet all, lit, none;
    for (std::int32_t j = -4; j <= 4; ++j)  // sorted by j, then i; past every brick of the volume
        for (std::int32_t i = -4; i <= 4; ++i) {
            all.all.push_back({i, j});
            all.in.push_back({i, j});
            if (i >= 0) lit.in.push_back({i, j});
        }
    lit.all = none.all = all.all;
    std::uint64_t version = 1;
    auto counters = [&] { return RendererTestAccess::probe_volume_counters(g.renderer); };
    const Image whole = with_all_blocks(g, w);
    REQUIRE(counters().chunks == 0);

    const WorldCellSet* cells = nullptr;
    auto frame = [&] {
        g.renderer.set_streamed_cells(w, cells);
        return g.render(w);
    };
    auto use = [&](WorldCellSet& set) {
        set.version = ++version;
        cells = &set;
    };
    auto until_ready = [&] {
        Image img = frame();
        for (int i = 0; i < 1000 && !g.renderer.probe_volumes_ready(w, true); ++i) img = frame();
        REQUIRE(g.renderer.probe_volumes_ready(w, true));
        return frame();
    };
    auto floor_red = [](const Image& img) {
        return min_red(img, img.width / 2 - 10, img.height / 2 - 10, img.width / 2 + 10, img.height / 2 + 10);
    };

    use(all);
    const Image streamed = until_ready();
    CHECK(diff_images(streamed, whole, 0.0f).maxError <= 2.0 / 255.0);
    const render::PvCounters full = counters();
    CHECK(full.chunks == int(baked.volumes[0].chunks.empty() ? full.chunks : baked.volumes[0].chunks.size()));
    CHECK(full.chunks > 1);
    CHECK(full.chunksIn == full.chunks);
    CHECK(full.used > 0);
    // Reports still see every probe of the file.
    const ProbeSet* seen = g.renderer.light_probes(w);
    REQUIRE(seen);
    REQUIRE(seen->volumes.size() == 1);
    CHECK(seen->volumes[0].probe_count() == baked.volumes[0].probe_count());

    use(lit);
    until_ready();
    const render::PvCounters half = counters();
    CHECK(half.chunksIn < full.chunksIn);
    CHECK(half.chunksIn > 0);
    CHECK(half.used < full.used);
    CHECK(half.used > 0);

    for (int round = 0; round < 100; ++round) {
        INFO("round " << round);
        WorldCellSet& next = round % 2 == 0 ? all : lit;
        use(next);
        float darkest = 1.0f;
        for (int i = 0; i < 1000; ++i) {
            darkest = std::min(darkest, floor_red(frame()));
            if (g.renderer.probe_volumes_ready(w, true)) break;
        }
        CHECK(darkest > 0.2f);  // the lit floor's cell stays: never black while the others come and go
        const render::PvCounters c = counters();
        const render::PvCounters& want = &next == &all ? full : half;
        CHECK(c.pool == full.pool);
        CHECK(c.used == want.used);
        CHECK(c.chunksIn == want.chunksIn);
        CHECK(c.pending == 0);
        CHECK(c.failed == 0);
        CHECK(c.queued == 0);
    }

    // A cell that leaves before its chunk is in: the read is cancelled.
    use(none);
    until_ready();
    CHECK(counters().used == 0);
    use(all);
    frame();
    CHECK(!g.renderer.probe_volumes_ready(w, true));
    use(none);
    frame();
    CHECK(counters().queued == 0);
    CHECK(counters().pending == 0);
    CHECK(counters().chunksIn == 0);
    CHECK(counters().used == 0);

    // The scene goes while chunks are being read: everything of it is dropped at once.
    use(all);
    frame();
    w.bump_scene_generation();
    g.renderer.set_streamed_cells(w, cells);
    CHECK(counters().chunks == 0);
    CHECK(counters().queued == 0);
    CHECK(until_ready().width > 0);
    CHECK(counters().chunksIn == full.chunks);

    // A picture that is asked for waits for every chunk.
    use(lit);
    frame();
    use(all);
    g.renderer.set_streamed_cells(w, cells);
    CHECK(g.renderer.complete_probe_volumes() > 0);
    const Image asked = g.render(w);
    CHECK(counters().pending == 0);
    CHECK(diff_images(asked, streamed, 0.0f).maxError <= 2.0 / 255.0);

    // An exact run (a replay, headless) takes two chunks a frame whether or not the jobs are done with them.
    use(none);
    until_ready();
    use(all);
    for (int n = 1; n <= full.chunks / 2 + 2; ++n) {
        g.renderer.set_streamed_cells(w, cells, true);
        CHECK(counters().chunksIn == std::min(2 * (n - 1), full.chunks));
    }

    // No world streaming: the whole file again.
    cells = nullptr;
    frame();
    CHECK(diff_images(with_all_blocks(g, w), whole, 0.0f).maxError <= 2.0 / 255.0);
    CHECK(counters().chunks == 0);
}

TEST_CASE("probe volumes on the GPU: a change of the sky uses the same bake and uploads nothing") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    std::filesystem::create_directories(g.projectDir / "scenes");
    g.renderer.clear_asset_cache();
    World w;
    write_two_rooms(w, "skyswap", ProbeSkySource::Ambient);
    black_sky(w);
    add_camera(w, {1.6f, 1.4f, 0}, {0.6f, 0, 0});
    add_two_rooms_meshes(w);
    w.settings().ambientLight = Color{0.5f, 0.5f, 0.5f, 1};
    const Image grey = with_all_blocks(g, w);
    CHECK(RendererTestAccess::probe_volume_counters(g.renderer).uploads > 0);
    w.settings().ambientLight = Color{0.6f, 0.2f, 0.2f, 1};
    const Image red = g.render(w);
    const render::PvCounters after = RendererTestAccess::probe_volume_counters(g.renderer);
    CHECK(after.uploads == 0);
    CHECK(after.resolved > 0);
    const Color a = grey.pixel(grey.width / 2, grey.height / 2), b = red.pixel(red.width / 2, red.height / 2);
    MESSAGE("grey " << a.r << " " << a.b << ", red " << b.r << " " << b.b);
    CHECK(std::fabs(a.r - a.b) < 0.03f);
    CHECK(b.r > b.b + 0.1f);
    g.render(w);
    CHECK(RendererTestAccess::probe_volume_counters(g.renderer).resolved == 0);
}

TEST_CASE("probe volumes on the GPU: a pool smaller than the volume keeps every point lit while the camera moves") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    std::filesystem::create_directories(g.projectDir / "scenes");
    struct Run {
        Image first, back;
        float darkest = 1.0f;
        int most = 0;
        render::PvCounters end;
    };
    auto run = [&]() {
        g.renderer.clear_asset_cache();
        World w;
        write_two_rooms(w, "smallpool");
        black_sky(w);
        add_camera(w, {1.0f, 1.4f, 1.2f}, {0.8f, 0, 0.6f});
        add_two_rooms_meshes(w);
        Run out;
        const auto camera = w.find("cam");
        auto look = [&](Vec3 eye, Vec3 at) {
            w.get<Transform>(camera)->position = eye;
            const Vec3 f = normalize(at - eye);
            w.get<Transform>(camera)->rotation = {degrees(std::asin(f.y)), degrees(std::atan2(-f.x, -f.z)), 0};
        };
        auto frame = [&](bool onLitFloor) {
            const Image img = g.render(w);
            const render::PvCounters c = RendererTestAccess::probe_volume_counters(g.renderer);
            CHECK(c.used <= c.pool);
            if (onLitFloor)
                out.darkest = std::min(out.darkest, min_red(img, img.width / 2 - 10, img.height / 2 - 10,
                                                            img.width / 2 + 10, img.height / 2 + 10));
            return img;
        };
        auto settle = [&]() {
            Image img = frame(true);
            out.most = 0;
            for (int i = 0; i < 40 && !RendererTestAccess::probe_volume_counters(g.renderer).settled; ++i) {
                img = frame(true);
                out.most = std::max(out.most, RendererTestAccess::probe_volume_counters(g.renderer).uploads);
            }
            return img;
        };
        out.first = settle();
        CHECK(RendererTestAccess::probe_volume_counters(g.renderer).pool == 768);
        look({1.8f, 1.4f, -1.2f}, {1.6f, 0, -0.6f});
        settle();
        look({1.0f, 1.4f, 1.2f}, {0.8f, 0, 0.6f});
        out.back = settle();
        CHECK(out.most <= render::kPvUploadsPerFrame);
        frame(true);
        out.end = RendererTestAccess::probe_volume_counters(g.renderer);
        return out;
    };
    render::QualityLimits tight;
    tight.probeVolumeBlocks = 768;  // under half of what the two rooms take
    g.renderer.set_quality(tight);
    const Run a = run(), b = run();
    g.renderer.set_quality({});
    MESSAGE("darkest lit floor " << a.darkest << ", used " << a.end.used << " of " << a.end.pool);
    CHECK(a.darkest > 0.3f);
    CHECK(a.end.settled);
    CHECK(a.end.uploads == 0);  // a still camera
    CHECK(a.end.resolved == 0);
    // Back where it was: the floor at the camera's own cell is the same; a neighbour may keep the fine level it took on the way
    // (hysteresis), which is a slightly different light, never none.
    CHECK(diff_images(crop(a.back, 170, 60, 100, 80), crop(a.first, 170, 60, 100, 80), 0.0f).maxError <= 4.0 / 255.0);
    CHECK(diff_images(a.back, a.first, 0.0f).maxError <= 32.0 / 255.0);
    // Two runs of the same are the same.
    CHECK(a.first.rgba == b.first.rgba);
    CHECK(a.back.rgba == b.back.rgba);
}

namespace {

// The recording GPU, which keeps count of the images and buffers that are alive and can refuse a tall probe atlas.
class ProbeGpuSpy : public gpu::RecordingDevice {
public:
    using gpu::RecordingDevice::RecordingDevice;
    int tallest = 1 << 20;  // no probe atlas taller than this is made
    int refused = 0;
    std::map<std::uint32_t, std::string> images, buffers;  // alive: "label size"

    gpu::Image make_image(const gpu::ImageDesc& d) override {
        const std::string label = d.label ? d.label : "";
        if (label == "probe-atlas" && d.height > tallest) {
            ++refused;
            return {};
        }
        const gpu::Image out = gpu::RecordingDevice::make_image(d);
        // Without the "job/" a pooled target's label starts with: which job asked first is not what is alive.
        images[out.id] = label.substr(label.find('/') + 1) + " " + std::to_string(d.width) + "x" +
                         std::to_string(d.height) + "x" + std::to_string(d.numSlices);
        return out;
    }
    gpu::Buffer make_buffer(const gpu::BufferDesc& d) override {
        const gpu::Buffer out = gpu::RecordingDevice::make_buffer(d);
        buffers[out.id] = std::string(d.label ? d.label : "") + " " + std::to_string(d.size);
        return out;
    }
    void destroy_image(gpu::Image image) override {
        images.erase(image.id);
        gpu::RecordingDevice::destroy_image(image);
    }
    void destroy_buffer(gpu::Buffer buffer) override {
        buffers.erase(buffer.id);
        gpu::RecordingDevice::destroy_buffer(buffer);
    }
    std::vector<std::string> alive() const {
        std::vector<std::string> out;
        for (const auto& [id, what] : images) out.push_back("image " + what);
        for (const auto& [id, what] : buffers) out.push_back("buffer " + what);
        std::sort(out.begin(), out.end());
        return out;
    }
};

// add_camera(), answering the entity.
Entity a_camera(World& w, const char* name, Vec3 pos, Vec3 lookAt) {
    const Entity cam = make(w, name, pos);
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 60;
    const Vec3 f = normalize(lookAt - pos);
    w.get<Transform>(cam)->rotation = {degrees(std::asin(f.y)), degrees(std::atan2(-f.x, -f.z)), 0};
    return cam;
}

// A renderer of 160 x 96 on a ProbeGpuSpy.
ProbeGpuSpy* init_on_spy(Renderer& renderer, Gfx& g) {
    gpu::RecordingDevice defaults;
    gpu::DeviceInit init;
    init.recordingDefaultCaps = false;
    init.recordingFeatures = defaults.features();
    init.recordingLimits = defaults.limits();
    auto owned = std::make_unique<ProbeGpuSpy>(init);
    ProbeGpuSpy* dev = owned.get();
    RendererDeviceAccess::set_next_device(std::move(owned));
    RendererDesc desc;
    desc.designWidth = 160;
    desc.designHeight = 96;
    desc.headless = true;
    desc.backend = GpuBackend::Recording;
    std::string error;
    const bool ok = renderer.init(desc, g.gpu.environment(), &error);
    RendererDeviceAccess::set_next_device(nullptr);
    REQUIRE_MESSAGE(ok, error);
    return dev;
}

void draw_frames(Renderer& renderer, World& w, int n) {
    for (int i = 0; i < n; ++i) {
        renderer.update(w);
        renderer.begin_frame();
        renderer.render_world(w, 0.0f);
        renderer.end_frame();
    }
}

}  // namespace

TEST_CASE("probe volumes on the GPU: a probe atlas the GPU refuses is asked for once, and reflections go on") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    std::filesystem::create_directories(g.projectDir / "scenes");
    Renderer renderer;
    ProbeGpuSpy* dev = init_on_spy(renderer, g);

    World w;
    const ProbeSet baked = write_two_rooms(w, "refused");
    add_camera(w, {1.6f, 1.4f, 0}, {0.6f, 0, 0});
    add_two_rooms_meshes(w);
    const Entity probe = make(w, "probe", {1.6f, 1.4f, 0});
    auto& reflection = w.add<ReflectionProbe>(probe);
    reflection.mode = ProbeMode::Realtime;
    reflection.resolution = 64;
    REQUIRE(baked.volumes[0].probe_count() > 1024);  // so there is a smaller pool to fall back to

    int clears = 0;  // of a probe atlas, one for each that is made
    auto frames = [&](int n) {
        dev->clear_commands();
        draw_frames(renderer, w, n);
        clears = 0;
        for (const gpu::RecordedCommand& c : dev->commands())
            clears += c.kind == gpu::CommandKind::BeginPass && c.text.find("probe-atlas-clear") != std::string::npos;
    };
    auto counters = [&] { return RendererTestAccess::probe_volume_counters(renderer); };

    // No atlas taller than the reflections' own: the volume is off, and it asks for its two sizes once.
    dev->tallest = render::probe_volume_atlas_height(0);
    frames(3);
    CHECK(counters().pool == 0);
    CHECK(dev->refused == 2);
    CHECK(clears >= 1);  // the reflections have their atlas
    REQUIRE(renderer.probe_report()["probes"].size() == 1);
    frames(5);
    CHECK(dev->refused == 2);  // not asked for again every frame
    CHECK(clears == 0);        // and the atlas the reflections are in stays

    // Other blocks in the preset, and a GPU that has room for the smallest pool: tried again, with fewer probes.
    dev->tallest = render::probe_volume_atlas_height(1024);
    render::QualityLimits q;
    q.probeVolumeBlocks = 4096;
    renderer.set_quality(q);
    frames(3);
    CHECK(counters().pool == 1024);
    CHECK(counters().used > 0);
    CHECK(counters().used <= 1024);
    const int refused = dev->refused;
    CHECK(refused == 3);
    frames(5);
    CHECK(dev->refused == refused);
    CHECK(clears == 0);

    // A new bake is asked for in full again; what is refused then leaves the atlas there is, with the volume in it.
    renderer.clear_asset_cache();
    frames(3);
    CHECK(dev->refused == refused + 1);
    CHECK(counters().pool == 1024);
    CHECK(clears == 0);

    // And with room for all of it, the next change of the preset takes all of it.
    dev->tallest = 1 << 20;
    renderer.set_quality({});
    frames(3);
    CHECK(counters().pool > 1024);
    CHECK(dev->refused == refused + 1);
    CHECK(dev->errors().empty());
    renderer.shutdown();
}

TEST_CASE("probe volumes on the GPU: the first fill is bounded a frame after the coarse level, a capture has it all") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    std::filesystem::create_directories(g.projectDir / "scenes");
    Renderer renderer;
    ProbeGpuSpy* dev = init_on_spy(renderer, g);
    World w;
    write_two_rooms(w, "first-fill");
    const Entity camera = a_camera(w, "cam", {1.6f, 1.4f, 0}, {0.6f, 0, 0});
    add_two_rooms_meshes(w);
    auto counters = [&] { return RendererTestAccess::probe_volume_counters(renderer); };
    auto biggest_staging = [&] {
        std::size_t most = 0;
        for (const auto& [id, what] : dev->buffers)
            if (what.rfind("probe-volume-staging ", 0) == 0)
                most = std::max(most, std::size_t(std::stoull(what.substr(what.find(' ') + 1))));
        return most;
    };

    draw_frames(renderer, w, 1);
    const int first = counters().uploads;
    CHECK_FALSE(counters().settled);
    CHECK(first > render::kPvUploadsPerFrame);  // the coarse level of everything
    int most = 0, total = first, frames = 1;
    for (; frames < 100 && !counters().settled; ++frames) {
        draw_frames(renderer, w, 1);
        most = std::max(most, counters().uploads);
        total += counters().uploads;
    }
    CHECK(counters().settled);
    CHECK(most == render::kPvUploadsPerFrame);
    CHECK(total == counters().used);
    CHECK(first < total / 2);
    draw_frames(renderer, w, 1);
    CHECK(biggest_staging() <= 1024 * 1024);  // what a bounded frame needs

    // A picture asked for by command right after a load waits for all of it.
    renderer.clear_asset_cache();
    Renderer::CameraCapture shot;
    shot.camera = camera;
    shot.width = 160;
    shot.height = 96;
    Image img;
    std::string error;
    REQUIRE_MESSAGE(renderer.capture_camera(w, shot, img, &error), error);
    CHECK(counters().settled);
    CHECK(counters().used == total);
    CHECK(dev->errors().empty());
    renderer.shutdown();
}

TEST_CASE("probe volumes on the GPU: a capture from another camera leaves the pool as the picture's cameras have it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    std::filesystem::create_directories(g.projectDir / "scenes");
    Renderer renderer;
    ProbeGpuSpy* dev = init_on_spy(renderer, g);
    render::QualityLimits tight;
    tight.probeVolumeBlocks = 768;  // not all of it fits: where the eyes are matters
    renderer.set_quality(tight);
    World w;
    write_two_rooms(w, "elsewhere");
    const Entity camera = a_camera(w, "cam", {3.5f, 1.4f, 0}, {0.6f, 0, 0});
    add_two_rooms_meshes(w);
    const Vec3 there{-3.5f, 1.4f, 0};
    const Entity other = a_camera(w, "other", there, {-0.6f, 0, 0});
    w.get<Camera>(other)->primary = false;
    auto counters = [&] { return RendererTestAccess::probe_volume_counters(renderer); };
    draw_frames(renderer, w, 30);
    REQUIRE(counters().settled);
    REQUIRE(counters().uploads == 0);
    const int used = counters().used;

    Renderer::CameraCapture shot;
    shot.camera = other;
    shot.width = 160;
    shot.height = 96;
    Image img;
    std::string error;
    REQUIRE_MESSAGE(renderer.capture_camera(w, shot, img, &error), error);
    CHECK(counters().uploads == 0);
    CHECK(counters().used == used);
    draw_frames(renderer, w, 1);
    CHECK(counters().uploads == 0);

    // A reflection probe's capture goes into the project: the pool is planned for its position as well, and the picture
    // takes its blocks back afterwards.
    const Entity probe = make(w, "probe", there);
    w.add<ReflectionProbe>(probe).resolution = 64;
    Renderer::ProbePage page;
    REQUIRE_MESSAGE(renderer.probe_capture(w, probe, page, &error), error);
    CHECK(counters().used <= counters().pool);
    draw_frames(renderer, w, 1);
    CHECK(counters().uploads > 0);
    draw_frames(renderer, w, 30);
    REQUIRE(counters().settled);
    REQUIRE(counters().uploads == 0);

    // It does matter where a picture's camera is.
    w.get<Transform>(camera)->position = there;
    draw_frames(renderer, w, 1);
    CHECK(counters().uploads > 0);
    CHECK(dev->errors().empty());
    renderer.shutdown();
}

TEST_CASE("probe volumes on the GPU: a scene without one is drawn as before one was") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    std::filesystem::create_directories(g.projectDir / "scenes");
    auto plain = [&](std::uint32_t* draws) {
        g.renderer.clear_asset_cache();
        World w;
        add_camera(w, {1.6f, 1.4f, 0}, {0.6f, 0, 0});
        add_light(w, LightMode::Realtime);
        add_two_rooms_meshes(w);
        w.settings().volumetricFog = true;
        const Image img = g.render(w);
        *draws = std::uint32_t(g.renderer.stats().drawCalls);
        return img;
    };
    std::uint32_t before = 0, after = 0;
    const Image first = plain(&before);
    {
        World w;
        write_two_rooms(w, "between");
        add_camera(w, {1.6f, 1.4f, 0}, {0.6f, 0, 0});
        add_two_rooms_meshes(w);
        with_all_blocks(g, w);
        CHECK(RendererTestAccess::probe_volume_counters(g.renderer).used > 0);
    }
    const Image second = plain(&after);
    CHECK(second.rgba == first.rgba);
    CHECK(after == before);
    CHECK(RendererTestAccess::probe_volume_counters(g.renderer).pool == 0);

    // The same passes and commands of a frame, and the same images and buffers alive.
    Renderer renderer;
    ProbeGpuSpy* dev = init_on_spy(renderer, g);
    std::vector<std::string> commands, alive;
    auto recorded = [&] {
        renderer.clear_asset_cache();
        World w;
        add_camera(w, {1.6f, 1.4f, 0}, {0.6f, 0, 0});
        add_light(w, LightMode::Realtime);
        add_two_rooms_meshes(w);
        w.settings().volumetricFog = true;
        draw_frames(renderer, w, 3);
        dev->clear_commands();
        draw_frames(renderer, w, 1);
        commands.clear();
        for (const gpu::RecordedCommand& c : dev->commands()) commands.push_back(c.text);
        alive = dev->alive();
    };
    recorded();
    const std::vector<std::string> commandsBefore = commands, aliveBefore = alive;
    for (const std::string& what : aliveBefore) CHECK(what.find("probe") == std::string::npos);  // nothing of theirs
    {
        World w;
        write_two_rooms(w, "between-recorded");
        add_camera(w, {1.6f, 1.4f, 0}, {0.6f, 0, 0});
        add_two_rooms_meshes(w);
        draw_frames(renderer, w, 30);
        for (int i = 0; i < 300 && !RendererTestAccess::probe_volume_counters(renderer).settled; ++i)
            draw_frames(renderer, w, 1);
        CHECK(RendererTestAccess::probe_volume_counters(renderer).settled);
        CHECK(dev->alive().size() > aliveBefore.size());
    }
    recorded();
    CHECK(commands == commandsBefore);
    // The one thing a volume leaves: its lookup table's place in the GPU's pool of data textures, which holds on to them
    // as it does to every other one.
    for (const char* pooled : {"image light-data-kept 1024x2x0", "buffer light-data-kept-staging 32768"}) {
        const auto at = std::find(alive.begin(), alive.end(), pooled);
        CHECK(at != alive.end());
        if (at != alive.end()) alive.erase(at);
    }
    CHECK(alive == aliveBefore);
    renderer.shutdown();
}

TEST_CASE("probe volumes on the GPU: no seam where two levels of probes meet on a flat floor") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    std::filesystem::create_directories(g.projectDir / "scenes");
    g.renderer.clear_asset_cache();
    World w;
    Entity gi = make(w, "gi", {0, 1.0f, 0});
    auto& v = w.add<ProbeVolumeComponent>(gi);
    v.fitScene = false;
    v.size = {12, 2.5f, 8};
    v.minSpacing = 0.5f;
    v.maxSpacing = 2;
    v.skyOcclusion = false;
    auto specs = collect_probe_volumes(w);
    REQUIRE(specs);
    REQUIRE(specs.value().size() == 1);
    const ProbeVolumeSpec& spec = specs.value()[0];
    BakeScene scene;
    ProbePlacement placement = spec.placement, unplaced = spec.placement;
    add_bake_box(scene, unplaced, {-9, -0.2f, -7}, {9, 0, 7});              // ground: it lights, but draws no probes
    add_bake_box(scene, placement, {-4.1f, 0, -3}, {-3.9f, 1.5f, 3});       // a wall: probes are dense beside it
    add_bake_box(scene, placement, {5.4f, 0, -2.5f}, {5.5f, 0.1f, -2.4f});  // two pebbles stretch the volume over there
    add_bake_box(scene, placement, {5.4f, 0, 2.4f}, {5.5f, 0.1f, 2.5f});
    scene.sky.zenith = scene.sky.horizon = scene.sky.ground = {1, 1, 1};
    auto layout = place_probe_bricks(placement);
    REQUIRE(layout);
    BakeSettings st;
    st.samples = 256;
    st.bounces = 0;
    ProbeSet set;
    set.volumes.resize(1);
    REQUIRE(bake_probe_volume(scene, {}, layout.value(), st, spec.bake, {}, set.volumes[0]));
    set.volumes[0].id = spec.id;
    set.volumes[0].hash = spec.hash;
    set.volumes[0].skySource = ProbeSkySource::None;
    write_probe_bake(w, "seam", set);
    black_sky(w);
    add_camera(w, {0, 8, 0.01f}, {0, 0, 0});
    add_mesh(w, "cube", {0, -0.1f, 0}, Color::white(), {18, 0.2f, 14});

    // The floor of the picture crosses levels: the debug view paints the finest green and the coarser ones with red in them.
    int fine = 0, coarse = 0;
    {
        g.renderer.set_debug_view(DebugView::ProbeVolumes);
        const Image img = with_all_blocks(g, w);
        g.renderer.set_debug_view(DebugView::None);
        for (int x = 100; x < 260; ++x) {
            const Color c = img.pixel(x, img.height / 2);
            fine += c.g > 0.3f && c.r < 0.4f * c.g ? 1 : 0;
            coarse += c.r > 0.3f && c.r > 0.7f * c.g && c.b < 0.5f * c.r ? 1 : 0;
        }
    }
    CHECK(fine > 10);
    CHECK(coarse > 10);

    // And no step shows where they meet: two pixels side by side differ by a few values at most, along x and along z.
    const Image img = g.render(w);
    float step = 0, lo = 1, hi = 0;
    for (int y = 20; y < 160; ++y)
        for (int x = 104; x < 260; ++x) {  // from where the levels meet: further left the wall shades the floor steeply
            const float here = img.pixel(x, y).r;
            lo = std::min(lo, here);
            hi = std::max(hi, here);
            step = std::max({step, std::abs(here - img.pixel(x + 1, y).r), std::abs(here - img.pixel(x, y + 1).r)});
        }
    MESSAGE("fine " << fine << ", coarse " << coarse << " pixels; floor " << lo << " to " << hi << ", largest step "
                    << step);
    CHECK(lo > 0.5f);
    CHECK(step <= 5.0f / 255.0f);
}

namespace {

// A white floor under a board the camera sees from below, in a ProbeVolume captured while the game runs: nothing but its
// probes lights the underside (the ambient light is black).
Entity live_scene(World& w) {
    w.settings().ambientLight = Color{0, 0, 0, 1};
    black_sky(w);
    add_camera(w, {0, 0.4f, 2.2f}, {0, 1.5f, 0});
    add_mesh(w, "cube", {0, -0.1f, 0}, Color::white(), {6, 0.2f, 5});
    add_mesh(w, "cube", {0, 1.6f, 0}, Color::white(), {1.2f, 0.2f, 1.2f});
    const Entity gi = make(w, "gi", {0, 1.25f, 0});
    auto& v = w.add<ProbeVolumeComponent>(gi);
    v.mode = ProbeVolumeMode::Realtime;
    v.fitScene = false;
    v.size = {4, 2.5f, 3};
    v.minSpacing = v.maxSpacing = 1.0f;
    v.probesPerFrame = 16;
    v.hysteresis = 0.5f;  // settled after a few captures
    return gi;
}

// Frames until every probe of the volumes is settled and a frame captures nothing. Returns the last picture.
Image until_settled(Gfx& g, World& w, int most) {
    Image img;
    for (int i = 0; i < 3000; ++i) {
        img = g.render(w);
        const render::PvCounters c = RendererTestAccess::probe_volume_counters(g.renderer);
        CHECK(c.frameCaptures <= most);
        if (c.captureBlocks > 0 && c.settled && c.frameCaptures == 0) return img;
        if (c.captureBlocks == 0) g.renderer.complete_probe_volumes();  // the placement is a job
    }
    FAIL("the captures never settled");
    return img;
}

float centre(const Image& img) { return img.pixel(img.width / 2, img.height / 2).r; }

}  // namespace

TEST_CASE("probe volumes in real time: a light that goes off and on is followed, and a still scene does no work") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    World w;
    live_scene(w);
    const Entity sun = add_light(w, LightMode::Realtime, 0.6f);
    w.get<Transform>(sun)->rotation = {-90, 0, 0};  // straight down on the floor
    const Image lit = until_settled(g, w, 16);
    MESSAGE("underside lit by the floor " << centre(lit));
    CHECK(centre(lit) > 0.08f);

    // Still: no capture, no upload, no resolve.
    for (int i = 0; i < 3; ++i) g.render(w);
    const render::PvCounters still = RendererTestAccess::probe_volume_counters(g.renderer);
    CHECK(still.settled);
    CHECK(still.frameCaptures == 0);
    CHECK(still.uploads == 0);
    CHECK(still.resolved == 0);
    CHECK(still.capturePending == 0);

    w.get<Light>(sun)->intensity = 0.0f;
    g.render(w);
    CHECK(RendererTestAccess::probe_volume_counters(g.renderer).capturePending > 0);
    const Image dark = until_settled(g, w, 16);
    MESSAGE("underside with the light off " << centre(dark));
    CHECK(centre(dark) < 0.02f);

    w.get<Light>(sun)->intensity = 0.6f;
    g.render(w);
    const Image again = until_settled(g, w, 16);
    CHECK(centre(again) == doctest::Approx(centre(lit)).epsilon(0.05));

    // A light that moves: low over the horizon it gives the floor less, and what the floor gives back follows.
    w.get<Transform>(sun)->rotation = {-20, 0, 0};
    g.render(w);
    CHECK(RendererTestAccess::probe_volume_counters(g.renderer).capturePending > 0);
    const Image low = until_settled(g, w, 16);
    MESSAGE("underside with the light low " << centre(low));
    CHECK(centre(low) < 0.8f * centre(lit));
    CHECK(centre(low) > 0.02f);
}

TEST_CASE("probe volumes in real time: a mesh that moves out of the way lets the sky in, within the frame's budget") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    World w;
    const Entity gi = live_scene(w);
    w.get<ProbeVolumeComponent>(gi)->probesPerFrame = 3;
    w.settings().skyColor = w.settings().horizonColor = Color::white();
    const Entity lid = add_mesh(w, "cube", {0, 3.0f, 0}, Color{0.05f, 0.05f, 0.05f, 1}, {14, 0.2f, 12});
    const Image closed = until_settled(g, w, 3);
    w.get<Transform>(lid)->position = {40, 3.0f, 0};
    g.render(w);
    CHECK(RendererTestAccess::probe_volume_counters(g.renderer).capturePending > 0);
    const Image open = until_settled(g, w, 3);
    MESSAGE("under the lid " << centre(closed) << ", open " << centre(open));
    CHECK(centre(open) > centre(closed) + 0.1f);
}

TEST_CASE("probe volumes in real time: a MeshRenderer written by code wakes a settled volume") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    World w;
    live_scene(w);
    const Entity lamp = add_mesh(w, "cube", {1.4f, 0.5f, 0}, Color::white(), {0.5f, 0.5f, 0.5f});
    w.get<MeshRenderer>(lamp)->emissive = Color::white();
    w.get<MeshRenderer>(lamp)->emissiveStrength = 0.0f;
    const Image off = until_settled(g, w, 16);
    for (int i = 0; i < 3; ++i) g.render(w);
    CHECK(RendererTestAccess::probe_volume_counters(g.renderer).capturePending == 0);

    w.get<MeshRenderer>(lamp)->emissiveStrength = 5.0f;  // no command, no Transform: nothing else says so
    g.render(w);
    CHECK(RendererTestAccess::probe_volume_counters(g.renderer).capturePending > 0);
    const Image on = until_settled(g, w, 16);
    MESSAGE("underside with the lamp off " << centre(off) << ", on " << centre(on));
    CHECK(centre(on) > centre(off) + 0.02f);
}

TEST_CASE("probe volumes in real time: intensity applies at once, bounce and resolution capture again") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    World w;
    const Entity gi = live_scene(w);
    const Entity sun = add_light(w, LightMode::Realtime, 0.6f);
    w.get<Transform>(sun)->rotation = {-90, 0, 0};
    const Image lit = until_settled(g, w, 16);
    auto counters = [&] { return RendererTestAccess::probe_volume_counters(g.renderer); };
    const std::uint64_t captures = counters().captures;

    w.get<ProbeVolumeComponent>(gi)->intensity = 0.0f;
    const Image none = g.render(w);
    CHECK(centre(none) < 0.02f);
    w.get<ProbeVolumeComponent>(gi)->intensity = 1.0f;
    CHECK(centre(g.render(w)) == doctest::Approx(centre(lit)).epsilon(0.02));
    CHECK(counters().capturePending == 0);
    CHECK(counters().captures == captures);

    w.get<ProbeVolumeComponent>(gi)->bounce = 0.0f;
    g.render(w);
    CHECK(counters().capturePending > 0);
    until_settled(g, w, 16);
    w.get<ProbeVolumeComponent>(gi)->resolution = 32;
    g.render(w);
    CHECK(counters().capturePending > 0);
    until_settled(g, w, 16);
}

TEST_CASE("probe volumes in real time: grids that take the whole frame leave the volumes a probe") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    World w;
    live_scene(w);
    auto& grid = w.add<RealtimeGI>(make(w, "grid", {0, 1, 0}));
    grid.size = {8, 4, 8};
    grid.spacing = 2.0f;
    grid.probesPerFrame = 32;  // kGiMaxFrameProbes
    const render::QualityLimits before = g.renderer.quality();
    render::QualityLimits all = before;
    all.realtimeGiProbesPerFrame = 32;
    g.renderer.set_quality(all);
    render::PvCounters c;
    for (int i = 0; i < 40 && c.captures < 4; ++i) {
        g.render(w);
        c = RendererTestAccess::probe_volume_counters(g.renderer);
        if (c.captureBlocks == 0) g.renderer.complete_probe_volumes();
    }
    g.renderer.set_quality(before);
    CHECK(c.captureBlocks > 0);
    CHECK(c.captures >= 4);
}

TEST_CASE("probe volumes in real time: the preset caps the captures, and a GPU that cannot capture shows the bake") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    {
        World w;
        live_scene(w);
        w.settings().skyColor = w.settings().horizonColor = Color::white();
        const render::QualityLimits before = g.renderer.quality();
        render::QualityLimits small = before;
        small.realtimeGiProbesPerFrame = 2;  // what the low preset (web, mobile) gives
        g.renderer.set_quality(small);
        const Image img = until_settled(g, w, 2);
        g.renderer.set_quality(before);
        CHECK(centre(img) > 0.1f);
    }

    // Without the means: the light of the scene's .probes file, the same as a baked volume's, and nothing is captured.
    std::filesystem::create_directories(g.projectDir / "scenes");
    auto picture = [&](ProbeVolumeMode mode) {
        g.renderer.clear_asset_cache();
        World w;
        write_two_rooms(w, "floors", ProbeSkySource::None, 2.0f);
        w.each<ProbeVolumeComponent>([&](Entity, ProbeVolumeComponent& v) { v.mode = mode; });
        black_sky(w);
        add_camera(w, {1.6f, 1.4f, 0}, {0.6f, 0, 0});
        add_two_rooms_meshes(w);
        const Image img = with_all_blocks(g, w);
        CHECK(RendererTestAccess::probe_volume_counters(g.renderer).captureBlocks == 0);
        return img;
    };
    const Image baked = picture(ProbeVolumeMode::Baked);
    RendererTestAccess::deny_probe_captures(g.renderer, true);
    const Image fallback = picture(ProbeVolumeMode::Realtime);
    RendererTestAccess::deny_probe_captures(g.renderer, false);
    CHECK(centre(baked) > 0.3f);
    CHECK(centre(fallback) == doctest::Approx(centre(baked)).epsilon(0.02));
}

TEST_CASE("probe volumes in real time: a volume or a cell that goes with captures pending leaves nothing behind") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    auto counters = [&] { return RendererTestAccess::probe_volume_counters(g.renderer); };
    // Frames until some probes are captured and others still wait.
    auto half_way = [&](World& w, const WorldCellSet* cells) {
        for (int i = 0; i < 3000; ++i) {
            if (cells) g.renderer.set_streamed_cells(w, cells);
            g.render(w);
            const render::PvCounters c = counters();
            if (c.captures > 0 && c.capturePending > 0) return;
            if (c.captureBlocks == 0) g.renderer.complete_probe_volumes();
        }
        FAIL("no capture was made");
    };
    // Every block with a capture to make is one the pool holds.
    auto nothing_left = [&] {
        const render::PvCounters c = counters();
        CHECK(c.captureBlocks == c.used);
        CHECK(c.capturePending <= c.captureBlocks);
        CHECK(c.captureFresh <= c.capturePending);
    };

    {
        g.renderer.clear_asset_cache();
        World w;
        live_scene(w);
        add_mesh(w, "cube", {9, -0.1f, 0}, Color::white(), {4, 0.2f, 3});
        const Entity other = make(w, "other", {9, 1.25f, 0});
        auto& v = w.add<ProbeVolumeComponent>(other);
        v.mode = ProbeVolumeMode::Realtime;
        v.fitScene = false;
        v.size = {4, 2.5f, 3};
        v.minSpacing = v.maxSpacing = 1.0f;
        v.probesPerFrame = 2;
        v.hysteresis = 0.5f;
        half_way(w, nullptr);
        const int both = counters().captureBlocks;
        w.remove<ProbeVolumeComponent>(other);
        g.render(w);
        nothing_left();
        until_settled(g, w, 16);
        nothing_left();
        CHECK(counters().captureBlocks < both);
    }

    // A streamed world: the bricks are the file's, and they come and go with their cells.
    std::filesystem::create_directories(g.projectDir / "scenes");
    g.renderer.clear_asset_cache();
    World w;
    const Entity gi = live_scene(w);
    w.get<ProbeVolumeComponent>(gi)->probesPerFrame = 4;
    const auto specs = collect_probe_volumes(w);
    REQUIRE(specs);
    const ProbeVolumeSpec& spec = specs.value()[0];
    BakeScene scene;
    ProbePlacement placement = spec.placement;
    add_bake_box(scene, placement, {-3, -0.2f, -2}, {3, 0, 2});
    const auto layout = place_probe_bricks(placement);
    REQUIRE(layout);
    BakeSettings st;
    st.samples = 8;
    st.bounces = 0;
    ProbeSet set;
    set.volumes.resize(1);
    REQUIRE(bake_probe_volume(scene, {}, layout.value(), st, spec.bake, {}, set.volumes[0]));
    set.volumes[0].id = spec.id;
    set.volumes[0].hash = spec.hash;
    set.volumes[0].cellSize = 2.0;
    write_probe_bake(w, "live-cells", set);
    WorldCellSet all, half, none;
    for (std::int32_t j = -3; j <= 3; ++j)
        for (std::int32_t i = -3; i <= 3; ++i) {
            all.all.push_back({i, j});
            if (i >= 0) half.in.push_back({i, j});
        }
    all.in = half.all = none.all = all.all;
    all.version = 1;
    half.version = 2;
    none.version = 3;
    auto settle = [&](const WorldCellSet& cells) {
        for (int i = 0; i < 3000; ++i) {
            g.renderer.set_streamed_cells(w, &cells);
            g.render(w);
            const render::PvCounters c = counters();
            if (c.pending == 0 && c.queued == 0 && c.settled && c.frameCaptures == 0) return;
        }
        FAIL("the captures never settled");
    };

    half_way(w, &all);
    const int whole = counters().used;
    g.renderer.set_streamed_cells(w, &half);
    g.render(w);
    nothing_left();
    CHECK(counters().used < whole);
    settle(half);
    nothing_left();
    all.version = 4;
    half_way(w, &all);
    g.renderer.set_streamed_cells(w, &none);
    g.render(w);
    CHECK(counters().used == 0);
    CHECK(counters().captureBlocks == 0);
    CHECK(counters().capturePending == 0);
    CHECK(counters().captureFresh == 0);
    all.version = 5;
    settle(all);
    nothing_left();
    CHECK(counters().used == whole);
    g.renderer.set_streamed_cells(w, nullptr);
}

TEST_CASE("light probes: the sets of a ProbeVolume baked by hours follow TimeOfDay, in a streamed world too") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    std::filesystem::create_directories(g.projectDir / "scenes");
    g.renderer.clear_asset_cache();
    World w;
    const Entity gi = make(w, "gi", {0, 1.25f, 0});
    auto& v = w.add<ProbeVolumeComponent>(gi);
    v.fitScene = false;
    v.size = {4, 2.5f, 3};
    v.minSpacing = 1.0f;
    v.skyOcclusion = false;
    v.hours = Json::array({0, 6, 12, 18});
    const Entity dayEntity = make(w, "day", {0, 0, 0});
    w.add<TimeOfDay>(dayEntity);
    const auto specs = collect_probe_volumes(w);
    REQUIRE(specs);
    const ProbeVolumeSpec& spec = specs.value()[0];
    BakeScene scene;
    ProbePlacement placement = spec.placement;
    add_bake_box(scene, placement, {-3, -0.2f, -2}, {3, 0, 2});
    const auto layout = place_probe_bricks(placement);
    REQUIRE(layout);
    std::vector<ProbeHourScene> hours;
    for (const auto& [hour, sky] : {std::pair{0.0f, 0.1f}, {6.0f, 0.4f}, {12.0f, 0.9f}, {18.0f, 0.6f}}) {
        ProbeHourScene h;
        h.hour = hour;
        h.sky.zenith = h.sky.horizon = h.sky.ground = {sky, sky, sky};
        hours.push_back(std::move(h));
    }
    BakeSettings st;
    st.samples = 64;
    st.bounces = 0;
    ProbeSet set;
    set.volumes.resize(1);
    REQUIRE(bake_probe_volume(scene, hours, layout.value(), st, spec.bake, {}, set.volumes[0]));
    REQUIRE(set.volumes[0].sets() == 4);
    set.volumes[0].id = spec.id;
    set.volumes[0].hash = spec.hash;
    set.volumes[0].cellSize = 2.0;
    write_probe_bake(w, "hours", set);
    black_sky(w);
    add_camera(w, {0, 2.5f, 3.5f}, {0, 0, 0});
    Entity floor = make(w, "floor", {0, -0.1f, 0});
    w.add<MeshRenderer>(floor).mesh = "cube";
    w.get<Transform>(floor)->scale = {6, 0.2f, 4};

    auto counters = [&] { return RendererTestAccess::probe_volume_counters(g.renderer); };
    auto red = [](const Image& img) { return img.pixel(img.width / 2, img.height / 2).r; };
    // The first picture after the clock moves: a jump of hour is in it.
    auto at = [&](float time) {
        w.get<TimeOfDay>(dayEntity)->time = time;
        return g.render(w);
    };
    with_all_blocks(g, w);
    const float noon = red(at(12));
    const float morning = red(at(6)), evening = red(at(18)), night = red(at(0));
    CHECK(night < morning);
    CHECK(morning < evening);
    CHECK(evening < noon);
    CHECK(red(at(9)) > morning);
    CHECK(red(at(9)) < noon);
    // Across midnight, and across every set: no step.
    CHECK(std::fabs(red(at(23.9f)) - night) < 0.03f);
    CHECK(std::fabs(red(at(0.1f)) - night) < 0.03f);
    for (const float hour : {0.0f, 6.0f, 12.0f, 18.0f}) {
        CAPTURE(hour);
        CHECK(std::fabs(red(at(std::fmod(hour + 23.99f, 24.0f))) - red(at(hour + 0.01f))) <= 1.5f / 255.0f);
    }
    // A clock that stands does no work, and the picture is a function of the hour.
    const Image first = at(9);
    CHECK(counters().resolved > 0);
    const Image still = g.render(w);
    CHECK(counters().resolved == 0);
    CHECK(counters().uploads == 0);
    at(20);
    CHECK(diff_images(at(9), first, 0.0f).maxError <= 1.0 / 255.0);
    CHECK(diff_images(still, first, 0.0f).maxError <= 1.0 / 255.0);

    // A cell that arrives brings its hours.
    WorldCellSet all, none;
    for (std::int32_t j = -3; j <= 3; ++j)
        for (std::int32_t i = -3; i <= 3; ++i) all.all.push_back({i, j});
    all.in = none.all = all.all;
    none.version = 1;
    all.version = 2;
    for (int i = 0; i < 1000; ++i) {
        g.renderer.set_streamed_cells(w, &none);
        g.render(w);
        if (g.renderer.probe_volumes_ready(w, true)) break;
    }
    CHECK(counters().used == 0);
    for (int i = 0; i < 1000; ++i) {
        g.renderer.set_streamed_cells(w, &all);
        g.render(w);
        if (g.renderer.probe_volumes_ready(w, true)) break;
    }
    g.renderer.set_streamed_cells(w, &all);
    CHECK(diff_images(g.render(w), first, 0.0f).maxError <= 2.0 / 255.0);
    g.renderer.set_streamed_cells(w, nullptr);
}
