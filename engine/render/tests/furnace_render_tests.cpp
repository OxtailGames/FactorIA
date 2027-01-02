// M88.3: the white furnace test. A white sphere in an environment that is the same radiance L in every direction must be drawn as L
// itself, in every pixel, when the lighting conserves energy: the light the surface takes in from all around is the light it gives back,
// so the sphere cannot be seen against the background (a surface that is darker or brighter than the furnace gains or loses energy; a
// sphere that is not one shade across has a lobe or a term that depends on the angle it should not depend on).
//
// Each case puts the sphere (albedo 1) in a furnace of one kind and compares the sphere's pixels (the inner 80 percent of its disc, seen at
// up to 37 degrees from the normal) with the background pixels of the same picture (or with the same scene without the effect).
//
// What the renderer's shading gives is not exactly 1 and the test says so: the diffuse term is albedo * light (no 1 - F weight) and the
// image-based specular, F0 * A + B of the split-sum BRDF, comes on top, so a dielectric sphere is brighter than the furnace by +1.6 percent
// (roughness 1) to +4.8 (roughness 0.1) in the model (the pictures show +0.8 to +4.5), and a metal (no multiple-scattering compensation) is darker: 0.45 of the light at roughness 1,
// 0.95 at 0.1. The cases assert that model (modelled_gain: the same formula the shader uses, integrated over the pixels of the disc), so a
// term that is lost or doubled fails them; the excess and the loss themselves are findings, not asserted (see RENDERING_LIGHTING.md).
//
//   covered:  the analytic ambient light under a sky of the same colour, in a gamma and a linear scene (dielectric); the image-based
//             environment (a uniform HDR picture), gamma and linear, dielectric and metal, three roughnesses; baked light probes (the SH of
//             a uniform sky; the sphere is black without them) and a lightmap page; a realtime reflection probe (dielectric and metal);
//             realtime GI inside a closed emissive room; the material layers (clear coat, sheen, transmission, subsurface, specular 0,
//             anisotropy, hair); screen-space AO and reflections on; the draw-distance fog of the furnace's colour; the volumetric fog
//             (no gain and no loss at any density); the progressive path tracer on a device that traces rays.
//   skipped:  a metal under the analytic ambient light (the gradient sky is darker below the horizon by design:
//             the environment-map case is the metal's furnace); the physical sky (not uniform by design: only "not black" is checked);
//             area lights (an intensity and a size, no uniform environment: area_light_render_tests.cpp); the directional, point and
//             spot lights (not an environment; rt_pathtrace_metal_tests.cpp sums them against a CPU reference); ray-traced GI, AO,
//             shadows and reflections (not run here: the realtime GI and the path tracer are the two global-illumination furnaces);
//             the CPU lightmap baker (an fa_scene feature with a uniform-sky test of its own: test_lightmap_bake.cpp, "a constant sky lights an open floor
//             with its radiance").
//             The path tracer case is skipped on a device that cannot trace rays (supports("raytracing")), like the rt_* tests.
// The picture is the 8-bit capture, so the furnace is 0.47 (not a value that rounds either way: 0.5 is 127.5) and the tolerances are of 8-bit rounding plus
// the terms of the model, measured on Metal; no golden image is compared. A scene colour is authored as an sRGB code: a linear scene turns
// the ambient 0.47 into the light 0.19, so the linear cases decode the picture before they compare it.
#include "test_util.h"

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <filesystem>
#include <string>
#include <vector>

#include "fa/core/image_float.h"
#include "fa/render/lightmap_geometry.h"
#include "fa/render/raytracing.h"
#include "fa/scene/components.h"
#include "fa/scene/light_probes.h"
#include "fa/scene/lightmap_manifest.h"
#include "fa/scene/lightmap_uv.h"
#include "fa/scene/postprocess.h"

using namespace fa;
using namespace fa::test;

namespace {

constexpr float kFurnace =
    0.47f;  // the radiance of the furnace, in every direction (not an 8-bit tie: 0.47 * 255 = 119.85)

struct Channel {
    double bg = 0, mean = 0, lo = 1, hi = 0;
};
struct Stats {
    Channel c[3];
    int pixels = 0;
    // The sphere's mean over the furnace's, worst channel (1 = energy conserved).
    double worst_ratio() const {
        double w = 1.0;
        for (const Channel& ch : c)
            if (std::fabs(ch.mean / ch.bg - 1.0) > std::fabs(w - 1.0)) w = ch.mean / ch.bg;
        return w;
    }
    // The sphere's brightest and darkest pixel over the furnace's: how far the shade moves across the sphere, worst channel.
    double spread() const {
        double s = 0.0;
        for (const Channel& ch : c) s = std::max(s, (ch.hi - ch.lo) / ch.bg);
        return s;
    }
};

// The sphere of radius r seen from distance d with a vertical field of view `fov`, in a picture 180 high: its radius in pixels.
double sphere_radius_px(double r, double d, double fov) {
    return 90.0 * std::tan(std::asin(r / d)) / std::tan(fov * 3.14159265358979 / 360.0);
}

// The pixels of the disc of `radius` (px) around (cx, cy), against the picture's four corners (the furnace seen directly).
// `linear` decodes the 8-bit values to linear light first (a linear scene is encoded on the way out; the furnace holds in light, not in code).
Stats measure(const Image& img, double radius, bool linear = false, int cx = 160, int cy = 90) {
    Stats s;
    const int w = img.width, h = img.height;
    auto dec = [&](float v) { return double(linear ? srgb_to_linear(v) : v); };
    const Color corners[4] = {img.pixel(6, 6), img.pixel(w - 7, 6), img.pixel(6, h - 7), img.pixel(w - 7, h - 7)};
    for (int k = 0; k < 4; ++k) {
        s.c[0].bg += dec(corners[k].r) / 4.0;
        s.c[1].bg += dec(corners[k].g) / 4.0;
        s.c[2].bg += dec(corners[k].b) / 4.0;
    }
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) {
            const double dx = x + 0.5 - cx, dy = y + 0.5 - cy;
            if (dx * dx + dy * dy > radius * radius) continue;
            const Color p = img.pixel(x, y);
            const double v[3] = {dec(p.r), dec(p.g), dec(p.b)};
            for (int k = 0; k < 3; ++k) {
                s.c[k].mean += v[k];
                s.c[k].lo = std::min(s.c[k].lo, v[k]);
                s.c[k].hi = std::max(s.c[k].hi, v[k]);
            }
            ++s.pixels;
        }
    for (Channel& ch : s.c) ch.mean /= std::max(1, s.pixels);
    return s;
}

// A camera that looks along -Z from 4 m at a sphere of radius 1 (87 px in the 320 x 180 picture); the disc the cases measure is the inner
// 80 percent of it.
constexpr double kDist = 4.0, kFov = 30.0;
double inner_radius() { return 0.8 * sphere_radius_px(1.0, kDist, kFov); }

struct Furnace {
    World w;
    Entity cam, sphere;
    Vec3 at;
    explicit Furnace(float roughness = 1.0f, float metallic = 0.0f, Vec3 where = {0, 0, 0}) : at(where) {
        cam = make(w, "cam", {at.x, at.y, at.z + float(kDist)});
        auto& c = w.add<Camera>(cam);
        c.projection = Projection::Perspective;
        c.fov = float(kFov);
        set_level(kFurnace);
        sphere = make(w, "sphere", at);
        w.get<Transform>(sphere)->scale = {2, 2, 2};
        auto& m = w.add<MeshRenderer>(sphere);
        m.mesh = "sphere";
        m.color = Color::white();
        m.metallic = metallic;
        m.roughness = roughness;
        m.castShadows = false;
    }
    // The analytic furnace: the ambient light and the gradient sky (so the background and the sky reflection) are one colour.
    void set_level(float level) {
        const Color c{level, level, level, 1.0f};
        w.settings().ambientLight = c;
        w.settings().skyColor = c;
        w.settings().horizonColor = c;
    }
    MeshRenderer& mesh() { return *w.get<MeshRenderer>(sphere); }
};

// What the renderer's shading gives a sphere of albedo 1 in a furnace of radiance 1: the diffuse term (1 - metallic) plus the image-based
// specular, F0 * A + B of the split-sum environment BRDF (fa_env_brdf in mesh_common.glsl, the same four constants), at the angle each pixel of
// the disc sees (the camera is 4 m from a sphere of radius 1). The mean over the pixels of the disc.
double modelled_gain(double roughness, double metallic, double radius) {
    const double rough = std::clamp(roughness, 0.05, 1.0);
    const double t = std::tan(kFov * 3.14159265358979 / 360.0), aspect = 320.0 / 180.0;
    double sum = 0.0;
    int n = 0;
    for (int y = 0; y < 180; ++y)
        for (int x = 0; x < 320; ++x) {
            const double dx = x + 0.5 - 160.0, dy = y + 0.5 - 90.0;
            if (dx * dx + dy * dy > radius * radius) continue;
            double d[3] = {(x + 0.5) / 160.0 - 1.0, 1.0 - (y + 0.5) / 90.0, 0.0};
            d[0] *= t * aspect;
            d[1] *= t;
            d[2] = -1.0;
            const double inv = 1.0 / std::sqrt(d[0] * d[0] + d[1] * d[1] + 1.0);
            for (double& v : d) v *= inv;
            // The ray from (0, 0, kDist) against the unit sphere at the origin.
            const double b = kDist * d[2], c = kDist * kDist - 1.0;
            const double disc = b * b - c;
            if (disc < 0.0) continue;
            const double hit = -b - std::sqrt(disc);
            const double nrm[3] = {hit * d[0], hit * d[1], kDist + hit * d[2]};
            const double ndv = std::max(-(nrm[0] * d[0] + nrm[1] * d[1] + nrm[2] * d[2]), 1e-4);
            // fa_env_brdf
            const double c0[4] = {-1.0, -0.0275, -0.572, 0.022}, c1[4] = {1.0, 0.0425, 1.04, -0.04};
            double r[4];
            for (int k = 0; k < 4; ++k) r[k] = rough * c0[k] + c1[k];
            const double a004 = std::min(r[0] * r[0], std::exp2(-9.28 * ndv)) * r[0] + r[1];
            const double a = -1.04 * a004 + r[2], bb = 1.04 * a004 + r[3];
            const double f0 = 0.04 * (1.0 - metallic) + 1.0 * metallic;
            sum += (1.0 - metallic) + f0 * a + bb;
            ++n;
        }
    return n ? sum / n : 0.0;
}

std::string describe(const Stats& s) {
    char buf[200];
    std::snprintf(buf, sizeof(buf), "bg %.4f %.4f %.4f, sphere %.4f %.4f %.4f, ratio %.4f, spread %.4f, %d px",
                  s.c[0].bg, s.c[1].bg, s.c[2].bg, s.c[0].mean, s.c[1].mean, s.c[2].mean, s.worst_ratio(), s.spread(),
                  s.pixels);
    return buf;
}

void show(const char* what, const Stats& s) {
    const std::string line = std::string(what) + ": " + describe(s);
    MESSAGE(line);
    if (std::getenv("FA_FURNACE_PRINT")) std::fprintf(stderr, "FURNACE %s\n", line.c_str());
}

void write_file(const std::string& path, const std::vector<std::uint8_t>& bytes) {
    REQUIRE(fs::write_bytes(path, bytes.data(), bytes.size()).ok());
}

// A Radiance picture of 16 x 8 texels that is `level` in all of them (what hdri_tests.cpp's hdr_bytes writes, flat).
std::vector<std::uint8_t> flat_hdr(float level) {
    ImageF img;
    img.width = 16;
    img.height = 8;
    img.channels = 3;
    img.data.assign(std::size_t(16) * 8 * 3, level);
    return encode_hdr(img);
}

// A second renderer on the test's GPU: the cases that need frames (a probe captured over several, the GI grid) run on it.
struct Own {
    Gfx& g;
    Renderer r;
    bool ok = false;
    std::string error;
    explicit Own(Gfx& gx) : g(gx) {
        RendererDesc d;
        d.designWidth = 320;
        d.designHeight = 180;
        d.sampleCount = 1;
        d.headless = true;
        d.adoptContext = true;
        ok = r.init(d, g.gpu.environment(), &error);
    }
    ~Own() { r.shutdown(); }
    Own(const Own&) = delete;
    Own& operator=(const Own&) = delete;
    void frame(World& w) {
        r.begin_frame();
        r.render_world(w, 0.0f);
        r.end_frame();
        g.gpu.end_frame();
    }
    Image picture(World& w) {
        frame(w);
        Image img;
        std::string err;
        INFO("capture error: " << err);
        REQUIRE(r.capture(img, &err));
        return img;
    }
};

// The SH of a radiance that is `level` in every direction: coefficient 0 is level * sqrt(4 pi) (the real SH of band 0 is 1 / sqrt(4 pi)).
ShL2 uniform_sh(float level) {
    ShL2 s;
    for (Vec3& c : s.c) c = {0, 0, 0};
    s.c[0] = {level * 3.5449077f, level * 3.5449077f, level * 3.5449077f};
    return s;
}

// scenes/<name>.lightmap.json with a probe file (one grid of `size` at the origin, every probe holding `sh`) and, with `pageFile`, one
// lightmapped cube. Sets SceneSettings.lightmaps.
void write_probe_manifest(World& w, const char* name, const ShL2& sh, const std::vector<Entity>& lightmapped = {},
                          const char* pageFile = nullptr) {
    ProbeSet set;
    LightProbeGroup comp;
    comp.size = {6, 4, 6};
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

// The verdict on one picture: the sphere's mean over the furnace (`ref`, or the picture's own background) within `tol` of `want`, and the
// shade across the sphere no wider than `maxSpread` (of the furnace).
void expect_furnace(const std::string& what, const Stats& s, double want, double tol, double maxSpread,
                    double ref = 0.0) {
    show(what.c_str(), s);
    double worst = want;
    for (const Channel& ch : s.c) {
        const double r = ch.mean / (ref > 0.0 ? ref : ch.bg);
        if (std::fabs(r - want) > std::fabs(worst - want)) worst = r;
    }
    INFO(what << ": " << describe(s) << ", wanted " << want << " +- " << tol);
    CHECK(s.pixels > 5000);
    CHECK(std::fabs(worst - want) <= tol);
    CHECK(s.spread() <= maxSpread);
}

constexpr double kTol =
    0.03;  // the model (it keeps the gradient sky below the horizon out: 1.5 percent), the 8-bit rounding (0.4) and a backend's filtering
constexpr double kSpreadDielectric =
    0.07;                             // the Fresnel term of the model moves the shade 2 to 4 percent across the disc
constexpr double kSpreadFlat = 0.03;  // a metal in a uniform environment, or a flat face: 8-bit rounding only

std::string label(const char* kind, ColorSpace space, float metallic, float roughness) {
    char b[120];
    std::snprintf(b, sizeof(b), "%s %s metallic %.0f roughness %.2f", kind,
                  space == ColorSpace::Gamma ? "gamma" : "linear", metallic, roughness);
    return b;
}

}  // namespace

TEST_CASE(
    "furnace: the analytic ambient light under a sky of one colour is energy conserving up to the engine's own model") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    // The sphere is brighter than the furnace by the specular term of the split-sum BRDF, 0.04 * A + B, which the diffuse term (albedo, with
    // no 1 - F weight) does not give back: +1.6 percent at roughness 1 to +4.8 at roughness 0.1 (modelled_gain). The case asserts that
    // model per pixel's mean, so an engine that loses energy (or a term that doubles) fails it; the excess itself is the engine's choice
    // (docs/rendering/RENDERING_LIGHTING.md, "The white furnace test"). A metal is not asserted here: the gradient sky is
    // darker below the horizon (0.55 of the horizon colour) by design, so a mirror sphere is not one shade; the metal is in the
    // environment map case, where the environment is uniform.
    for (ColorSpace space : {ColorSpace::Gamma, ColorSpace::Linear})
        for (float roughness : {1.0f, 0.5f, 0.1f}) {
            Furnace f(roughness);
            f.w.settings().colorSpace = space;
            const Stats s = measure(g.render(f.w), inner_radius(), space == ColorSpace::Linear);
            expect_furnace(label("ambient", space, 0, roughness), s, modelled_gain(roughness, 0, inner_radius()), kTol,
                           kSpreadDielectric);
        }
}

TEST_CASE("furnace: the environment map of one radiance, in a gamma and in a linear scene, dielectric and metal") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!g.renderer.supports("environmentMap")) {
        MESSAGE("SKIPPED: environmentMap is not supported on this GPU");
        return;
    }
    write_file("assets/furnace_flat.hdr", flat_hdr(kFurnace));
    for (float metallic : {0.0f, 1.0f})
        for (float roughness : {1.0f, 0.5f, 0.1f}) {
            double code[2] = {0, 0};
            int k = 0;
            for (ColorSpace space : {ColorSpace::Linear, ColorSpace::Gamma}) {
                Furnace f(roughness, metallic);
                f.w.settings().ambientLight = Color{0, 0, 0, 1};  // the environment is all there is
                f.w.settings().environmentMap = "assets/furnace_flat.hdr";
                f.w.settings().colorSpace = space;
                const Image img = g.render(f.w);
                const double want = modelled_gain(roughness, metallic, inner_radius());
                expect_furnace(label("environment", space, metallic, roughness),
                               measure(img, inner_radius(), space == ColorSpace::Linear), want, kTol,
                               metallic > 0.5f ? kSpreadFlat : kSpreadDielectric);
                code[k++] = measure(img, inner_radius()).c[0].bg;
            }
            // The environment is the same picture either way (docs/rendering/RENDERING_LIGHTING.md, "Brightness"): the background codes agree.
            // (The sphere is not: a gamma scene shades in the codes, so its metal is 0.45 of the code, a linear one 0.45 of the light.)
            INFO("metallic " << metallic << " roughness " << roughness << ": background code linear " << code[0]
                             << " gamma " << code[1]);
            CHECK(std::fabs(code[0] - code[1]) < 0.01);
        }
}

TEST_CASE("furnace: baked light probes and a lightmap page of the furnace's radiance") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.clear_asset_cache();
    std::filesystem::create_directories(g.projectDir / "scenes");
    for (float roughness : {1.0f, 0.5f}) {
        Furnace f(roughness);
        f.w.settings().ambientLight = Color{0, 0, 0, 1};  // the probes are what lights the sphere
        const Stats dark = measure(g.render(f.w), inner_radius());
        INFO("roughness " << roughness << ": " << describe(dark));
        CHECK(dark.worst_ratio() <
              0.1);  // without the probes the sphere is nearly black, so the next picture is their doing
        write_probe_manifest(f.w, "furnace", uniform_sh(kFurnace));
        expect_furnace(label("light probes SH", ColorSpace::Gamma, 0, roughness),
                       measure(g.render(f.w), inner_radius()), modelled_gain(roughness, 0, inner_radius()), kTol,
                       kSpreadDielectric);
    }
    // A cube whose lightmap page holds the furnace's radiance: its front face (the camera looks at it square on) is the furnace again.
    auto img = ImageF::create(4, 4, 3);
    REQUIRE(img.ok());
    for (int y = 0; y < 4; ++y)
        for (int x = 0; x < 4; ++x) {
            float* p = img->at(x, y);
            p[0] = p[1] = p[2] = kFurnace;
        }
    REQUIRE(save_hdr(*img, "scenes/furnace_page.lightmap.0.hdr").ok());
    World w;
    Entity cam = make(w, "cam", {0, 0, 6});
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 30;
    const Color furnace{kFurnace, kFurnace, kFurnace, 1};
    w.settings().ambientLight = Color{0, 0, 0, 1};
    w.settings().skyColor = w.settings().horizonColor = furnace;
    Entity cube = make(w, "cube", {0, 0, 0});
    auto& m = w.add<MeshRenderer>(cube);
    m.mesh = "cube";
    m.color = Color::white();
    m.roughness = 1.0f;
    m.castShadows = false;
    write_probe_manifest(w, "furnacemap", uniform_sh(0.0f), {cube}, "scenes/furnace_page.lightmap.0.hdr");
    // A flat face at ndv = 1: the specular term of the model is 0.04 * A + B at that angle (+0.4 percent).
    expect_furnace("lightmap page", measure(g.render(w), 50.0), 1.0, 0.02, kSpreadFlat);
}

TEST_CASE("furnace: a reflection probe of the furnace, and realtime GI inside a closed emissive room") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!g.renderer.supports("floatTargets")) {
        MESSAGE("SKIPPED: this GPU has no half-float render targets (the probes' atlas)");
        return;
    }
    for (float metallic : {0.0f, 1.0f}) {
        Own o(g);
        REQUIRE(o.ok);
        Furnace f(1.0f, metallic);
        f.w.info(f.sphere).tags = {"furnace"};
        // The probe sits between the camera and the sphere and does not draw the sphere (its capture is the furnace, a sky of the clear colour).
        Entity probe = make(f.w, "probe", {0, 0, 2.5f});
        auto& rp = f.w.add<ReflectionProbe>(probe);
        rp.mode = ProbeMode::Realtime;
        rp.update = ProbeUpdate::EveryFrame;
        rp.resolution = 128;
        rp.boxSize = {10, 10, 10};
        rp.clear = ProbeClear::Color;
        rp.clearColor = Color{kFurnace, kFurnace, kFurnace, 1};
        rp.hideTags = Json::array({"furnace"});
        o.r.probe_set_budget(12);
        for (int i = 0; i < 3; ++i) o.frame(f.w);
        expect_furnace(label("reflection probe", ColorSpace::Gamma, metallic, 1.0f),
                       measure(o.picture(f.w), inner_radius()), modelled_gain(1.0, metallic, inner_radius()), kTol,
                       kSpreadFlat);
    }
    // A room whose six walls emit the furnace (a unit of light each way), with the sphere off the grid's probes (the grid has a probe every
    // 4 m, the sphere is at (2, 2, 2) between them). The room's own light reaches the sphere only through the grid.
    Own o(g);
    REQUIRE(o.ok);
    World w;
    Entity cam = make(w, "cam", {2, 2, 6});
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = float(kFov);
    const Color furnace{kFurnace, kFurnace, kFurnace, 1};
    w.settings().ambientLight = Color{0, 0, 0, 1};
    w.settings().skyColor = w.settings().horizonColor = furnace;
    const float half = 8.0f;
    auto wall = [&](const char* n, Vec3 pos, Vec3 scale) {
        Entity e = make(w, n, pos);
        w.get<Transform>(e)->scale = scale;
        auto& m = w.add<MeshRenderer>(e);
        m.mesh = "cube";
        m.color = Color{0, 0, 0, 1};
        m.unlit = true;
        m.emissive = furnace;
        m.castShadows = false;
    };
    const float s2 = 2 * half + 0.4f;
    wall("px", {half + 0.1f, 0, 0}, {0.2f, s2, s2});
    wall("nx", {-half - 0.1f, 0, 0}, {0.2f, s2, s2});
    wall("py", {0, half + 0.1f, 0}, {s2, 0.2f, s2});
    wall("ny", {0, -half - 0.1f, 0}, {s2, 0.2f, s2});
    wall("pz", {0, 0, half + 0.1f}, {s2, s2, 0.2f});
    wall("nz", {0, 0, -half - 0.1f}, {s2, s2, 0.2f});
    Entity sph = make(w, "sphere", {2, 2, 2});
    w.get<Transform>(sph)->scale = {2, 2, 2};
    auto& m = w.add<MeshRenderer>(sph);
    m.mesh = "sphere";
    m.color = Color::white();
    m.roughness = 1.0f;
    m.castShadows = false;
    Entity gi = make(w, "gi", {0, 0, 0});
    auto& rg = w.add<RealtimeGI>(gi);
    rg.size = {2 * half, 2 * half, 2 * half};
    rg.spacing = 4.0f;
    rg.probesPerFrame = 32;
    rg.resolution = 16;
    rg.maxDistance = 40.0f;
    for (int i = 0; i < 12; ++i) o.frame(w);
    const Json report = o.r.gi_report();
    INFO("GI report: " << report.dump());
    REQUIRE(report.contains("grids"));
    REQUIRE(report["grids"].size() == 1);
    if (report["grids"][0].value("state", std::string()) == "unsupported") {
        MESSAGE("SKIPPED: this GPU cannot blend into RGBA16F (the GI atlas)");
        return;
    }
    CHECK(report["grids"][0].value("state", std::string()) == "ready");
    // The camera is level with the sphere's centre: the picture's centre.
    const Stats s = measure(o.picture(w), inner_radius());
    // The grid's own accuracy (SH of 16-texel captures, the visibility test) is looser than the analytic ones.
    expect_furnace("realtime GI, closed emissive room", s, modelled_gain(1.0, 0, inner_radius()), 0.04, 0.07);
}

TEST_CASE("furnace: the material layers keep the energy of a white sphere (clear coat, sheen, transmission, subsurface "
          "and the rest)") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    // Each layer on a rough white dielectric in a linear scene, against the plain model (+1.6 percent at roughness 1 in the model). The bounds are of what
    // the layer is allowed to do: the clear coat adds its own specular (the coat's 0.04 * A + B on top of the base's: up to +2 percent), the sheen
    // scales the base down by its own albedo and adds itself back (it loses up to 3 percent against a white sphere, measured -2.3), and
    // the others give the plain model back.
    struct Layer {
        const char* name;
        void (*apply)(MeshRenderer&);
        double lo, hi;
    };
    const Layer layers[] = {
        {"clearcoat 1 (roughness 0.03)", [](MeshRenderer& m) { m.clearcoat = 1.0f; }, 0.99, 1.04},
        {"clearcoat 1 (roughness 0.5)",
         [](MeshRenderer& m) {
             m.clearcoat = 1.0f;
             m.clearcoatRoughness = 0.5f;
         },
         0.99, 1.04},
        {"sheen white (roughness 0.5)", [](MeshRenderer& m) { m.sheenColor = Color{1, 1, 1, 1}; }, 0.96, 1.02},
        {"sheen white (roughness 1)",
         [](MeshRenderer& m) {
             m.sheenColor = Color{1, 1, 1, 1};
             m.sheenRoughness = 1.0f;
         },
         0.96, 1.02},
        {"transmission 1", [](MeshRenderer& m) { m.transmission = 1.0f; }, 0.99, 1.01},
        {"transmission 1, thickness 0.5",
         [](MeshRenderer& m) {
             m.transmission = 1.0f;
             m.thickness = 0.5f;
         },
         0.99, 1.01},
        {"subsurface 1", [](MeshRenderer& m) { m.subsurface = 1.0f; }, 0.99, 1.04},
        {"specular 0", [](MeshRenderer& m) { m.specular = 0.0f; }, 0.99, 1.01},
        {"anisotropy 1", [](MeshRenderer& m) { m.anisotropy = 1.0f; }, 0.99, 1.04},
        {"hair 1", [](MeshRenderer& m) { m.hair = 1.0f; }, 0.99, 1.04},
    };
    for (const Layer& l : layers) {
        Furnace f(1.0f);
        f.w.settings().colorSpace = ColorSpace::Linear;
        l.apply(f.mesh());
        const Stats s = measure(g.render(f.w), inner_radius(), true);
        show((std::string("layer ") + l.name).c_str(), s);
        INFO(l.name << ": " << describe(s));
        CHECK(s.worst_ratio() >= l.lo);
        CHECK(s.worst_ratio() <= l.hi);
        CHECK(s.spread() <= 0.12);
    }
}

TEST_CASE("furnace: screen-space ambient occlusion and reflections, the distance fog and the physical sky") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const double model = modelled_gain(1.0, 0.0, inner_radius());
    // A backend without half floats or the depth prepass (the effects' "needs", render.supports) runs neither pass: the case has nothing
    // to check there, which is not a failure.
    const bool hasSsao = g.renderer.supports("ssao"), hasSsr = g.renderer.supports("ssr");
    if (!hasSsao) MESSAGE("skipped: this backend does not run ssao (render.supports)");
    if (!hasSsr) MESSAGE("skipped: this backend does not run ssr (render.supports)");
    if (hasSsao || hasSsr) {
        Furnace f(1.0f);
        PostProcess& p = f.w.add<PostProcess>(f.cam);
        p.ssaoEnabled = hasSsao;
        const auto ran = [&](const char* pass) {
            for (const RenderStats::PassTime& t : g.renderer.stats().passes)
                if (t.name.find(pass) != std::string::npos) return true;
            return false;
        };
        // Nothing else is in the scene: a convex sphere occludes nothing of itself, so the occlusion must leave it alone.
        if (hasSsao) {
            expect_furnace("ssao on", measure(g.render(f.w), inner_radius()), model, kTol, kSpreadDielectric);
            CHECK_MESSAGE(ran("ssao"), "the ssao pass did not run: the case would pass without the effect");
        }
        p.ssaoEnabled = false;
        p.ssrEnabled = hasSsr;
        if (hasSsr) {
            // The reflection rays leave the scene without a hit: the sky's reflection stays, nothing is added.
            expect_furnace("ssr on", measure(g.render(f.w), inner_radius()), model, kTol, kSpreadDielectric);
            CHECK_MESSAGE(ran("ssr"), "the ssr pass did not run: the case would pass without the effect");
        }
    }
    {
        // The draw-distance fog of the furnace's own colour: what the sphere loses to the fog the background has.
        Furnace f(1.0f);
        PostProcess& p = f.w.add<PostProcess>(f.cam);
        p.fogEnabled = true;
        p.fogColor = Color{kFurnace, kFurnace, kFurnace, 1};
        p.fogDensity = 0.1f;
        expect_furnace("distance fog of the furnace's colour", measure(g.render(f.w), inner_radius()), model, kTol,
                       kSpreadDielectric);
        // Control: the same fog in black must darken the sphere (the sky is not fogged), so the case above does exercise the fog.
        p.fogColor = Color{0, 0, 0, 1};
        const Stats dark = measure(g.render(f.w), inner_radius());
        Furnace plain(1.0f);
        const Stats ref = measure(g.render(plain.w), inner_radius());
        CHECK_MESSAGE(dark.c[0].mean < 0.95 * ref.c[0].mean,
                      "a black distance fog did not darken the sphere: the fog did not run");
    }
    {
        // The physical sky is not uniform (a blue sky, a sun, a ground): only that nothing is black or NaN (8-bit zero) is asserted.
        Furnace f(1.0f);
        f.w.settings().skyModel = SkyModel::Physical;
        const Stats s = measure(g.render(f.w), inner_radius());
        show("physical sky", s);
        INFO(describe(s));
        for (const Channel& ch : s.c) {
            CHECK(ch.bg > 0.05);
            CHECK(ch.mean > 0.05);
            CHECK(ch.bg < 1.0);
            CHECK(ch.hi <= 1.0);
        }
    }
}

// M126.1. A floor and a wall in the furnace see each other. The pass replaces the ambient light A of the share c of the hemisphere the wall
// covers by the wall's own light v_w, so a floor pixel v becomes v + albedo * c * (v_w - A), exactly. With albedo 1 the wall gives back
// v_w = A + its specular term (2 percent of A), so the floor stays at v within 2 percent. With albedo 0.5 it gives back about half of A and
// the floor gets darker by 0.5 * c * (A - v_w): one bounce of a furnace that is no longer lossless. c at the two points (0.5 and 1 m from a
// wall 2 m high, radius 4) is 0.3753 and 0.2693; the march finds 0.65 to 1.25 of it (ssgi_render_tests.cpp).
TEST_CASE("furnace: screen-space global illumination neither adds nor loses light of its own") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!g.renderer.supports("ssgi") || !g.renderer.supports("environmentMap")) {
        MESSAGE("skipped: this backend does not run ssgi with an environment map (render.supports)");
        return;
    }
    write_file("assets/furnace_flat.hdr", flat_hdr(kFurnace));
    for (ColorSpace space : {ColorSpace::Gamma, ColorSpace::Linear})
        for (float albedo : {1.0f, 0.5f}) {
            INFO((space == ColorSpace::Gamma ? "gamma" : "linear") << " albedo " << albedo);
            World w;
            w.settings().colorSpace = space;
            w.settings().ambientLight = Color{0, 0, 0, 1};  // the environment is all there is
            w.settings().environmentMap = "assets/furnace_flat.hdr";
            const Entity cam = make(w, "cam", {0, 4, 4});
            w.get<Transform>(cam)->rotation = {-45, 0, 0};
            auto& c = w.add<Camera>(cam);
            c.projection = Projection::Perspective;
            c.fov = 60.0f;
            Own own(g);
            REQUIRE_MESSAGE(own.ok, own.error);
            const auto value = [&](const Image& img, int row) {
                double sum = 0.0;
                for (int y = row - 1; y <= row + 1; ++y)
                    for (int x = 152; x <= 168; ++x) {
                        const float v = img.pixel(x, y).r;
                        sum += space == ColorSpace::Linear ? srgb_to_linear(v) : v;
                    }
                return sum / 51.0;
            };
            // The sky straight ahead of a level camera: the ambient light itself, in the scene's colour space.
            w.get<Transform>(cam)->rotation = {0, 0, 0};
            const double A = value(own.picture(w), 90);
            w.get<Transform>(cam)->rotation = {-45, 0, 0};
            const auto surface = [&](const char* mesh, Vec3 at, Vec3 scale) {
                const Entity e = make(w, mesh, at);
                w.get<Transform>(e)->scale = scale;
                auto& m = w.add<MeshRenderer>(e);
                m.mesh = mesh;
                m.color = Color{albedo, albedo, albedo, 1};
                m.roughness = 1.0f;
                m.castShadows = false;
            };
            surface("plane", {0, 0, 0}, {40, 1, 40});
            surface("cube", {0, 1, -0.5f}, {40, 2, 1});
            const Image off = own.picture(w);
            PostProcess& p = w.add<PostProcess>(cam);
            p.ssgiEnabled = true;
            p.ssgiRadius = 4.0f;
            p.ssgiThickness = 1.0f;
            for (int i = 0; i < 31; ++i) own.frame(w);
            const Image on = own.picture(w);
            const double wall = value(off, 64);  // the lower half of the wall
            const struct {
                int row;
                double share;
            } spots[] = {{100, 0.3753}, {112, 0.2693}};
            // The albedo in the space the shading runs in.
            const double a = space == ColorSpace::Linear ? double(srgb_to_linear(albedo)) : double(albedo);
            for (const auto& spot : spots) {
                const double before = value(off, spot.row), after = value(on, spot.row);
                const double want = a * spot.share * (wall - A);
                INFO("row " << spot.row << ": A " << A << " wall " << wall << " floor " << before << " -> " << after
                            << ", expected change " << want);
                if (albedo == 1.0f) {
                    CHECK(std::fabs(after - before) <= 0.02 * before);
                } else {
                    CHECK(want < -0.03 * before);  // the case would prove nothing if the bounce changed nothing
                    CHECK(after - before < 0.65 * want);
                    CHECK(after - before > 1.25 * want);
                }
            }
        }
}

TEST_CASE("furnace: the volumetric fog scatters the furnace's ambient light back") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!g.renderer.supports("volumetricFog")) {
        MESSAGE("SKIPPED: this GPU does not draw the volumetric fog");
        return;
    }
    Furnace plain(1.0f);
    const Stats ref = measure(g.render(plain.w), inner_radius());
    const double L = ref.c[0].bg;
    {
        // Control: the same fog in black takes light and adds none, so the background must get darker.
        Furnace f(1.0f);
        f.w.settings().volumetricFog = true;
        f.w.settings().fogColor = Color{0, 0, 0, 1};
        f.w.settings().volumetricDensity = 0.1f;
        const Stats s = measure(g.render(f.w), inner_radius());
        CHECK(g.renderer.stats().volumetricCameras == 1);
        CHECK(s.c[0].bg / L < 0.5);
    }
    for (float density : {0.005f, 0.02f, 0.1f}) {
        Furnace f(1.0f);
        f.w.settings().volumetricFog = true;
        f.w.settings().fogColor = Color{1, 1, 1, 1};
        f.w.settings().volumetricDensity = density;
        const Stats s = measure(g.render(f.w), inner_radius());
        CHECK(g.renderer.stats().volumetricCameras == 1);
        char name[100];
        std::snprintf(name, sizeof(name), "volumetric fog density %.3f (background %.4f of the furnace)", density,
                      s.c[0].bg / L);
        show(name, s);
        INFO(name << ": " << describe(s));
        // What the fog adds over the sphere (3 m of it) and over the sky (the whole 100 m, all scattered) is the ambient light: no gain.
        CHECK(s.c[0].bg / L <= 1.02);
        CHECK(s.c[0].mean / L <= 1.06);
        // The march weighs each stretch with the exact transmittance difference T(start) - T(end), so the stretches add up to
        // 1 - T(100 m) and a fog of albedo 1 returns the furnace's light at every density (8-bit rounding and the jitter's noise only).
        CHECK(s.c[0].bg / L >= 0.985);
        CHECK(s.c[0].mean / L >= 0.985);
    }
}

TEST_CASE("furnace: the path tracer, in a gamma and in a linear scene") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!g.renderer.supports("raytracing")) {
        MESSAGE("SKIPPED: this device cannot trace rays here, the path tracer case is not run: "
                << g.renderer.supports_report().dump());
        return;
    }
    // The path tracer's miss is the gradient sky (darker below the horizon: not a furnace) plus the ambient light, so the sky is black and the
    // ambient light is the furnace; the picture's background is an environment map of the same light. SceneSettings colours are authored as
    // sRGB codes: a linear scene turns the ambient 0.47 into the light 0.19, and so does the picture file of that light.
    write_file("assets/furnace_pt.hdr", flat_hdr(srgb_to_linear(kFurnace)));
    for (ColorSpace space : {ColorSpace::Gamma, ColorSpace::Linear}) {
        Own o(g);
        REQUIRE(o.ok);
        Furnace f(1.0f);
        f.w.settings().colorSpace = space;
        f.w.settings().skyColor = f.w.settings().horizonColor = Color{0, 0, 0, 1};
        f.w.settings().environmentMap = "assets/furnace_pt.hdr";
        render::PathTracerSettings s;
        s.enabled = true;
        s.maxBounces = 4;
        s.samplesPerFrame = 16;
        s.maxSamples = 128;
        o.r.set_path_tracer(s);
        for (int i = 0; i < 8; ++i) o.frame(f.w);
        const render::PathTracerStatus st = o.r.path_tracer_status();
        if (!st.failure.empty()) {
            MESSAGE("SKIPPED: the path tracer cannot run on this device: " << st.failure);
            return;
        }
        CHECK(st.active);
        CHECK(st.samples == 128);
        // The mean is what is asserted (the spread of a 128-sample picture is its noise).
        expect_furnace(label("path tracer", space, 0, 1.0f),
                       measure(o.picture(f.w), inner_radius(), space == ColorSpace::Linear),
                       modelled_gain(1.0, 0, inner_radius()), 0.03, 0.4);
    }
}

// The random numbers of the ray traced passes are seeded by pixel and sample: two renderers that draw the same scene give the same
// bytes. A kernel the GPU's compiler gets wrong shows here first (rt_ray_visibility in rt_hit.msli).
TEST_CASE(
    "ray traced pictures repeat: the path tracer, reflections, global illumination, translucency and many lights") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!g.renderer.supports("raytracing")) {
        MESSAGE("no ray tracing here (" << g.renderer.backend_name() << "): nothing to compare");
        return;
    }
    write_file("assets/furnace_pt.hdr", flat_hdr(kFurnace));
    enum class What { PathTracer, Reflections, Gi, Translucency, Many };
    const auto picture = [&g](What what, bool lamps) {
        Own o(g);
        REQUIRE_MESSAGE(o.ok, o.error);
        Furnace f(what == What::Reflections ? 0.1f : 1.0f, what == What::Reflections ? 1.0f : 0.0f);
        f.w.settings().environmentMap = "assets/furnace_pt.hdr";
        const Entity floor = make(f.w, "floor", {0, -1.2f, 0});
        f.w.get<Transform>(floor)->scale = {8, 0.2f, 8};
        f.w.add<MeshRenderer>(floor).mesh = "cube";
        const Entity pane = make(f.w, "pane", {0.8f, 0, 1.5f});
        auto& glass = f.w.add<MeshRenderer>(pane);
        glass.mesh = "sphere";
        glass.transmission = 1.0f;
        glass.color = Color{0.7f, 0.9f, 1.0f, 1.0f};
        for (int i = 0; lamps && i < 12; ++i) {
            const float a = float(i) * 0.5236f;
            const Entity e =
                make(f.w, ("lamp" + std::to_string(i)).c_str(), {2.0f * std::cos(a), 1.0f, 2.0f * std::sin(a)});
            auto& l = f.w.add<Light>(e);
            l.type = LightType::Point;
            l.range = 6.0f;
            l.intensity = 0.5f;
            l.castShadows = true;
        }
        if (what == What::PathTracer) {
            render::PathTracerSettings s;
            s.enabled = true;
            s.maxBounces = 4;
            s.samplesPerFrame = 8;
            s.maxSamples = 32;
            o.r.set_path_tracer(s);
        } else {
            render::RayTracingSettings s;
            s.enabled = true;
            s.reflections = what == What::Reflections;
            s.gi = what == What::Gi ? render::RtGi::PerPixel : render::RtGi::Off;
            s.translucency = what == What::Translucency;
            s.shadows = render::RtShadows::Soft;
            if (what == What::Many) s.localShadows = render::RtLocalShadows::Many;
            o.r.set_ray_tracing(s);
        }
        for (int i = 0; i < 4; ++i) o.frame(f.w);
        return o.picture(f.w);
    };
    const std::pair<What, const char*> all[] = {{What::PathTracer, "path tracer"},
                                                {What::Reflections, "reflections"},
                                                {What::Gi, "global illumination"},
                                                {What::Translucency, "translucency"},
                                                {What::Many, "many lights"}};
    for (const auto& [what, name] : all) {
        for (const bool lamps : {false, true}) {
            CAPTURE(std::string(name));
            CAPTURE(lamps);
            picture(what, lamps);  // builds the pipelines: the frame each one is ready on is not what is compared
            const Image first = picture(what, lamps);
            for (int again = 0; again < 2; ++again) {
                const Image other = picture(what, lamps);
                REQUIRE(other.width == first.width);
                int differ = 0;
                for (int y = 0; y < first.height; ++y) {
                    for (int x = 0; x < first.width; ++x) {
                        const Color a = first.pixel(x, y), b = other.pixel(x, y);
                        if (a.r != b.r || a.g != b.g || a.b != b.b) ++differ;
                    }
                }
                CHECK(differ == 0);
            }
        }
    }
}
