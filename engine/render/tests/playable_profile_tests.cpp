// The slim "playable" player (M89): a scene with 3D content still renders its 2D part when the profile has no 3D features.
// The renderer library is built without FA_FEATURES_FIXED, so this tests the run-time guards (`feature_on(player_features(),
// Feature::X) && ...`); the folding of the same guards in a fixed build is the web-playable link (docs/exporting/EXPORTING_PLAYABLE.md).
#include "test_util.h"

#include <algorithm>
#include <string>
#include <vector>

#include "fa/core/features.h"
#include "fa/render/compute.h"
#include "fa/render/raytracing.h"
#include "fa/render/upscaler.h"
#include "frame_graph.h"
#include "render_features.h"
#include "render_upscale.h"
#include "renderer_test_access.h"

using namespace fa;
using namespace fa::test;
using fa::render::UpscaleImpl;

namespace {

const Color kClear{0.2f, 0.2f, 0.2f, 1.0f};

// Sets the run-time profile for one test and puts the full one back, whatever the test does (the Gfx of the process is shared).
struct ProfileScope {
    explicit ProfileScope(const FeatureSet& fs) { REQUIRE(set_player_features(fs)); }
    ~ProfileScope() { set_player_features(FeatureSet::full()); }
};

// A perspective camera with a red 2D square at the left of the frame and a green lit cube at the right, a sun and a sky.
struct MixedScene {
    World world;
    Entity cube;
    Entity cam;
    MixedScene() {
        cam = make(world, "cam", {0, 0, 6});
        auto& c = world.add<Camera>(cam);
        c.projection = Projection::Perspective;
        c.fov = 50;
        c.clearColor = kClear;
        Entity sq = make(world, "square", {-2.0f, 0, 3.5f});
        auto& sh = world.add<Shape2D>(sq);
        sh.shape = ShapeType::Rectangle;
        sh.size = {1.0f, 1.0f};
        sh.color = Color{1, 0, 0, 1};
        cube = make(world, "cube", {1.5f, 0, 0});
        auto& m = world.add<MeshRenderer>(cube);
        m.mesh = "cube";
        m.color = Color{0, 1, 0, 1};
        Entity sun = make(world, "sun");
        auto& light = world.add<Light>(sun);
        light.type = LightType::Directional;
    }
};

}  // namespace

TEST_CASE("playable profile: a scene with a MeshRenderer and a Sprite renders without the 3D pipeline") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MixedScene s;
    {
        ProfileScope scope(FeatureSet::playable());
        Image img = g.render(s.world);
        CHECK(img.width > 0);
        CHECK(img.height > 0);
        // The cube is a mesh: the slim player draws nothing of it, so the frame is the one of the scene without the cube.
        s.world.destroy_immediate(s.cube);
        Image without = g.render(s.world);
        CHECK(img.rgba == without.rgba);
        // The 2D part is there: the red square (a Shape2D at the left of the frame) is drawn by the slim renderer.
        CHECK(without.pixel(20, 90).r > 0.9f);
        CHECK(without.pixel(20, 90).g < 0.1f);
    }
    // The full profile again, on a scene that has its cube: the cube is drawn and the renderer kept nothing of the slim frames.
    MixedScene again;
    Image full = g.render(again.world);
    CHECK(full.pixel(208, 90).g > 0.5f);
}

TEST_CASE("playable profile: only Lighting3D off keeps the meshes and the 2D part") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MixedScene s;
    ProfileScope scope(FeatureSet::full().without(Feature::Lighting3D));
    Image img = g.render(s.world);
    CHECK(img.pixel(20, 90).r > 0.9f);
    // The cube is drawn (lit by the sun, without the probes, the realtime GI or the shadow cascades): the frame differs from the one
    // of the scene without it, at the cube's pixel.
    s.world.destroy_immediate(s.cube);
    Image without = g.render(s.world);
    CHECK(img.pixel(208, 90).g != without.pixel(208, 90).g);
}

TEST_CASE("playable profile: only PostFx3D off keeps the meshes and the 2D part, and a camera that asks for TAA is not "
          "jittered") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MixedScene s;
    camera_post(s.world, s.cam).temporalAAEnabled = true;
    ProfileScope scope(FeatureSet::full().without(Feature::PostFx3D));
    for (int i = 0; i < 4; ++i) g.render(s.world);
    Image img = g.render(s.world);
    CHECK(img.pixel(208, 90).g > 0.5f);
    CHECK(img.pixel(20, 90).r > 0.9f);
    for (const Vec2& j : RendererTestAccess::last_jitter(g.renderer)) {
        CHECK(j.x == 0.0f);
        CHECK(j.y == 0.0f);
    }
}

TEST_CASE("playable profile: the same TAA camera is jittered under the full profile (the control of the test above)") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MixedScene s;
    camera_post(s.world, s.cam).temporalAAEnabled = true;
    bool jittered = false;
    for (int i = 0; i < 4; ++i) {
        g.render(s.world);
        for (const Vec2& j : RendererTestAccess::last_jitter(g.renderer))
            jittered = jittered || j.x != 0.0f || j.y != 0.0f;
    }
    CHECK(jittered);
}

namespace {
bool is_ray_tracing_name(const std::string& n) {
    for (const char* word : {"ray", "accel", "tlas", "blas", "rt-"})
        if (n.find(word) != std::string::npos) return true;
    return false;
}
}  // namespace

namespace {
// Puts the ray tracing settings back to off, whatever the test does (the Gfx of the process is shared).
struct RayTracingScope {
    Renderer& r;
    explicit RayTracingScope(Renderer& renderer) : r(renderer) {}
    ~RayTracingScope() { r.set_ray_tracing(render::RayTracingSettings{}); }
};

bool frame_graph_has_ray_tracing(Renderer& r) {
    const render::FrameGraph* graph = render::renderer_frame_graph(r);
    if (!graph) return false;
    for (const std::string& n : graph->order_names())
        if (is_ray_tracing_name(n)) return true;
    return false;
}
}  // namespace

TEST_CASE("playable profile: a camera that asks for ray tracing adds nothing to the frame without the feature") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MixedScene s;
    RayTracingScope restore(g.renderer);
    render::RayTracingSettings rt;
    rt.enabled = true;
    rt.shadows = render::RtShadows::Hard;
    rt.ao = true;
    rt.reflections = true;
    rt.gi = render::RtGi::PerPixel;
    g.renderer.set_ray_tracing(rt);
    {
        ProfileScope scope(FeatureSet::full().without(Feature::RayTracing));
        Image img = g.render(s.world);
        CHECK(img.pixel(208, 90).g > 0.5f);  // the cube is drawn the raster way
        const render::FrameGraph* graph = render::renderer_frame_graph(g.renderer);
        REQUIRE(graph != nullptr);
        for (const std::string& n : graph->order_names()) CHECK_FALSE(is_ray_tracing_name(n));
        const Json j = graph->to_json();
        for (const Json& r : j["resources"]) CHECK_FALSE(is_ray_tracing_name(r["name"].get<std::string>()));
    }
    // The control: the same setup under the full profile traces when the device can (llvmpipe and most CI devices cannot: then the
    // half above proved nothing about the frame graph here, and the test says so instead of passing quietly).
    g.render(s.world);
    g.render(s.world);
    if (frame_graph_has_ray_tracing(g.renderer)) {
        CHECK(true);
    } else {
        MESSAGE("SKIPPED, this device does not trace rays ("
                << g.renderer.ray_tracing_failure()
                << "): the positive control of the ray tracing profile test is skipped");
    }
}

TEST_CASE("playable profile: without Upscalers the temporal upscaler falls to the spatial one and the frame is not "
          "jittered") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Renderer r;
    RendererDesc d;
    d.designWidth = 320;
    d.designHeight = 180;
    d.sampleCount = 1;
    d.headless = true;
    d.adoptContext = true;
    std::string error;
    REQUIRE_MESSAGE(r.init(d, g.gpu.environment(), &error), error);
    r.set_render_scale(0.5f);
    r.set_upscale_stage(true);
    render::UpscalerSettings u;
    u.mode = render::UpscalerMode::Temporal;
    u.quality = render::UpscalerQuality::Performance;
    r.set_upscaler(u);
    MixedScene s;
    {
        ProfileScope scope(FeatureSet::full().without(Feature::Upscalers));
        for (int i = 0; i < 4; ++i) {
            s.world.advance_clock(1.0 / 60.0);
            r.begin_frame();
            r.render_world(s.world, 1.0f / 60.0f);
            r.end_frame();
            g.gpu.end_frame();
        }
        CHECK(RendererTestAccess::upscale_phases(r) == 0);
        CHECK(RendererTestAccess::upscale_impl(r) != int(UpscaleImpl::Temporal));
        Image img;
        std::string err;
        REQUIRE(r.capture(img, &err));
        CHECK(img.width == 320);
        CHECK(img.pixel(208, 90).g > 0.5f);  // the spatial upscaler still draws the frame (dynamic resolution uses it)
        for (const Vec2& j : RendererTestAccess::last_jitter(r)) {
            CHECK(j.x == 0.0f);
            CHECK(j.y == 0.0f);
        }
    }
    // The control: the full profile again, same renderer and scene, jitters where the device runs a temporal upscaler.
    if (r.upscaler_caps().temporal) {
        for (int i = 0; i < 4; ++i) {
            s.world.advance_clock(1.0 / 60.0);
            r.begin_frame();
            r.render_world(s.world, 1.0f / 60.0f);
            r.end_frame();
            g.gpu.end_frame();
        }
        CHECK(RendererTestAccess::upscale_phases(r) > 0);
    } else {
        MESSAGE("this device has no temporal upscaler: the positive control is skipped");
    }
    r.shutdown();
}

TEST_CASE("playable profile: a Sprite with a custom shader is drawn with the default shader without CustomShaders") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World world;
    Entity cam = make(world, "cam");
    world.add<Camera>(cam).clearColor = Color{0, 0, 0, 1};
    Entity e = make(world, "sprite");
    auto& sp = world.add<Sprite>(e);
    sp.color = Color{0, 0, 1, 1};
    sp.size = {40, 40};
    sp.material = "assets/never_made.material.json";
    ProfileScope scope(FeatureSet::full().without(Feature::CustomShaders));
    Image img = g.render(world);
    CHECK(img.pixel(160, 90).b > 0.9f);  // the plain blue quad; the material is named once in the log
    Image again = g.render(world);
    CHECK(again.pixel(160, 90).b > 0.9f);
}

TEST_CASE("playable profile: without ComputeShaders the compute calls say they are not in the player") {
    Gfx& g = gfx();
    REQUIRE(g.ok);

    ProfileScope scope(FeatureSet::full().without(Feature::ComputeShaders));
    std::string why;
    CHECK_FALSE(g.renderer.compute().available(&why));
    CHECK(why.find("not in this player") != std::string::npos);
    CHECK(why.find("playable") != std::string::npos);
}

TEST_CASE("playable profile: the feature report cuts the custom post, motion vector and temporal upscaler rows") {
    render::FeatureEnv env;
    env.backend = render::FeatureBackend::Gl;
    env.halfTargets = env.sampledDepth = env.r11g11b10 = env.compute = env.float32 = true;
    const char* rows[] = {"postMaterials", "motionVectors", "temporalUpscaler"};
    for (const char* name : rows) {
        const int i = render::find_feature(name);
        REQUIRE(i >= 0);
        CHECK(render::feature_supported(env, i));
        ProfileScope scope(FeatureSet::playable());
        std::string why;
        CHECK_FALSE(render::feature_supported(env, i, &why));
        CHECK(why.find("not in this player") != std::string::npos);
    }
    // The spatial upscaler stays (dynamic resolution uses it).
    ProfileScope scope(FeatureSet::playable());
    CHECK(render::feature_supported(env, render::find_feature("spatialUpscaler")));
}

TEST_CASE("playable profile: a model preload has nothing to prepare without Mesh3D") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string path = "assets/never_made_preload.glb";
    CHECK_FALSE(g.renderer.background_cached(path, Renderer::BackgroundKind::Model));
    ProfileScope scope(FeatureSet::full().without(Feature::Mesh3D));
    CHECK(g.renderer.background_cached(path,
                                       Renderer::BackgroundKind::Model));  // the loader skips it: no decode, no mesh
    // A caller that asks for the work anyway gets the teaching error from its read, never a decoded mesh.
    Renderer::BackgroundWork w = g.renderer.background_work(path, Renderer::BackgroundKind::Model);
    REQUIRE(static_cast<bool>(w.read));
    auto f = w.read();
    REQUIRE_FALSE(f);
    CHECK(f.error().message.find("not in this player") != std::string::npos);
}
