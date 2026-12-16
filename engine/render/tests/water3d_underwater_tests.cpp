// M109 W2c: the underwater view (renderer_underwater.h, shaders/underwater.glsl). The CPU part (which camera is in which water: the shapes
// of a Water, its limits, the waves at the camera, the waterline that crosses the near plane, the plan the passes get) needs no GPU. The
// GPU part renders a camera under a lake and compares areas of the picture with each other (never exact colours), which holds on llvmpipe and
// WARP as well as on a real GPU.
#include "test_util.h"

#include <algorithm>
#include <cmath>
#include <format>
#include <limits>

#include "fa/scene/spline.h"
#include "fa/scene/water.h"
#include "postprocess.h"
#include "postprocess_resolve.h"
#include "render_internal.h"
#include "renderer_underwater.h"

using namespace fa;
using namespace fa::test;
using namespace fa::render;

namespace {

// A perspective camera at `p` looking down -z with the default lens (60 degrees, 16:9, near plane 0.1): what the detection reads of it.
CameraGeometry cam_at(Vec3 p) {
    CameraGeometry c;
    c.position = p;
    c.perspective = true;
    c.nearPlane = 0.1f;
    c.farPlane = 1000.0f;
    c.proj = Mat4::perspective(60.0f, 16.0f / 9.0f, 0.1f, 1000.0f, false);
    return c;
}

Entity add_lake(World& w, float size, Vec3 pos = {0, 0, 0}, float waveHeight = 0.0f) {
    Entity e = make(w, "lake", pos);
    auto& water = w.add<Water>(e);
    water.shape = WaterShape::Plane;
    water.size = {size, size};
    water.waveHeight = waveHeight;
    return e;
}

float diff_from(const Color& a, const Color& b) {
    return std::max({std::fabs(a.r - b.r), std::fabs(a.g - b.g), std::fabs(a.b - b.b)});
}

Color mean_color(const Image& img, int cx, int cy, int r) {
    Color sum{0, 0, 0, 0};
    int n = 0;
    for (int y = cy - r; y <= cy + r; ++y)
        for (int x = cx - r; x <= cx + r; ++x) {
            const Color c = img.pixel(x, y);
            sum.r += c.r;
            sum.g += c.g;
            sum.b += c.b;
            ++n;
        }
    return Color{sum.r / float(n), sum.g / float(n), sum.b / float(n), 1.0f};
}

int count_diff(const Image& a, const Image& b, int x0, int y0, int x1, int y1, float eps = 0.02f) {
    int n = 0;
    for (int y = y0; y < y1; ++y)
        for (int x = x0; x < x1; ++x)
            if (diff_from(a.pixel(x, y), b.pixel(x, y)) > eps) ++n;
    return n;
}

}  // namespace

TEST_CASE(
    "underwater: a camera under a plane is under, over it is out, and the near plane's reach makes the crossing") {
    World w;
    const Entity lake = add_lake(w, 40.0f);
    const CameraGeometry probe = cam_at({0, 0, 0});
    const float reach = underwater_reach(probe);
    CHECK(reach > 0.1f);  // the corner of the near plane is farther than the plane itself
    CHECK(reach < 0.3f);

    UnderwaterView v = detect_underwater(w, cam_at({0, -5, 0}), nullptr);
    CHECK(v.mode == UnderwaterMode::Under);
    CHECK(v.water == lake);
    CHECK(v.surface == doctest::Approx(0.0f).epsilon(0.001));
    CHECK(v.depth == doctest::Approx(5.0f).epsilon(0.001));

    CHECK(detect_underwater(w, cam_at({0, 5, 0}), nullptr).mode == UnderwaterMode::None);
    CHECK(detect_underwater(w, cam_at({0, 5, 0}), nullptr).depth < 0.0f);
    CHECK(detect_underwater(w, cam_at({0, -3.0f * reach, 0}), nullptr).mode == UnderwaterMode::Under);
    CHECK(detect_underwater(w, cam_at({0, 3.0f * reach, 0}), nullptr).mode == UnderwaterMode::None);
    // Within the reach, on either side, the surface crosses the near plane.
    CHECK(detect_underwater(w, cam_at({0, -0.5f * reach, 0}), nullptr).mode == UnderwaterMode::Crossing);
    CHECK(detect_underwater(w, cam_at({0, 0.0f, 0}), nullptr).mode == UnderwaterMode::Crossing);
    CHECK(detect_underwater(w, cam_at({0, 0.5f * reach, 0}), nullptr).mode == UnderwaterMode::Crossing);
}

TEST_CASE("underwater: outside the water's limits, with no Water, for an orthographic or a broken camera: nothing") {
    World w;
    CHECK(detect_underwater(w, cam_at({0, -5, 0}), nullptr).mode == UnderwaterMode::None);  // no Water at all
    add_lake(w, 40.0f);
    CHECK(detect_underwater(w, cam_at({30, -5, 0}), nullptr).mode ==
          UnderwaterMode::None);  // past the edge of the rect
    CHECK(detect_underwater(w, cam_at({0, -5, -30}), nullptr).mode == UnderwaterMode::None);
    CHECK(detect_underwater(w, cam_at({15, -5, 15}), nullptr).mode == UnderwaterMode::Under);
    CameraGeometry ortho = cam_at({0, -5, 0});
    ortho.perspective = false;
    CHECK(detect_underwater(w, ortho, nullptr).mode == UnderwaterMode::None);
    CHECK(detect_underwater(w, cam_at({0, std::numeric_limits<float>::quiet_NaN(), 0}), nullptr).mode ==
          UnderwaterMode::None);
    CHECK(detect_underwater(w, cam_at({std::numeric_limits<float>::infinity(), -5, 0}), nullptr).mode ==
          UnderwaterMode::None);
    // A Water that is switched off covers nothing.
    for (Entity e : w.entities_with<Water>()) w.set_active(e, false);
    CHECK(detect_underwater(w, cam_at({0, -5, 0}), nullptr).mode == UnderwaterMode::None);
}

TEST_CASE("underwater: the surface is the one of the waves at the camera, not the still level") {
    World w;
    add_lake(w, 400.0f, {0, 0, 0}, 3.0f);
    w.advance_clock(2.0);
    // The wave height at a few places along x: some are well above and some well under the still level.
    float hi = -1e9f, lo = 1e9f, xHi = 0, xLo = 0;
    for (int i = -20; i <= 20; ++i) {
        const float x = float(i) * 3.7f;
        const auto s = water_sample_at(w, {x, -50.0f, 0}, nullptr);
        REQUIRE(s.has_value());
        if (s->height > hi) hi = s->height, xHi = x;
        if (s->height < lo) lo = s->height, xLo = x;
    }
    REQUIRE(hi - lo > 1.0f);  // a metre of difference between crest and trough, at least
    // A camera 0.8 m under the level's crest is under there; the same height at the trough (which is lower than that) is above the water.
    const float y = hi - 0.8f;
    CHECK(y > lo + 0.3f);
    CHECK(detect_underwater(w, cam_at({xHi, y, 0}), nullptr).mode == UnderwaterMode::Under);
    CHECK(detect_underwater(w, cam_at({xLo, y, 0}), nullptr).mode == UnderwaterMode::None);
    // The surface it reports is the waves' height at the camera's x and z.
    const UnderwaterView v = detect_underwater(w, cam_at({xHi, y, 0}), nullptr);
    CHECK(v.surface == doctest::Approx(hi).epsilon(0.001));
    CHECK(v.depth == doctest::Approx(0.8f).epsilon(0.01));
    // Crossing: the camera at the surface of a crest is crossed, a camera at the still level over a crest is not.
    CHECK(detect_underwater(w, cam_at({xHi, hi + 0.02f, 0}), nullptr).mode == UnderwaterMode::Crossing);
    // The same bits on every call.
    const UnderwaterView again = detect_underwater(w, cam_at({xHi, y, 0}), nullptr);
    CHECK(again.surface == v.surface);
    CHECK(again.depth == v.depth);
}

TEST_CASE("underwater: an ocean covers everywhere, a river only its width, a mesh the bounds the host gives it") {
    {  // the ocean: the entity's height, any x and z
        World w;
        Entity e = make(w, "sea", {0, 2.0f, 0});
        auto& water = w.add<Water>(e);
        water.shape = WaterShape::Ocean;
        water.waveHeight = 0.0f;
        CHECK(detect_underwater(w, cam_at({5000, -4, -3000}), nullptr).mode == UnderwaterMode::Under);
        CHECK(detect_underwater(w, cam_at({-8000, 6, 12000}), nullptr).mode == UnderwaterMode::None);
    }
    {  // a river: a spline along x with a width of 8 m
        World w;
        Entity path = make(w, "river", {0, 0, 0});
        auto& sp = w.add<Spline>(path);
        sp.points = Json::parse(
            R"([{"position":[-40,0,0],"width":8},{"position":[0,0,0],"width":8},{"position":[40,0,0],"width":8}])");
        Entity e = make(w, "riverWater", {0, 0, 0});
        auto& water = w.add<Water>(e);
        water.shape = WaterShape::Spline;
        water.spline = path;
        water.waveHeight = 0.0f;
        CHECK(detect_underwater(w, cam_at({10, -3, 2}), nullptr).mode == UnderwaterMode::Under);
        CHECK(detect_underwater(w, cam_at({10, -3, 9}), nullptr).mode == UnderwaterMode::None);  // the bank
        CHECK(detect_underwater(w, cam_at({60, -3, 0}), nullptr).mode == UnderwaterMode::None);  // past the end
    }
    {  // a mesh: the bounds of the model as a plane at the entity's height; without the host's bounds, a plane of `size`
        World w;
        Entity e = make(w, "pond", {0, 1.0f, 0});
        auto& water = w.add<Water>(e);
        water.shape = WaterShape::Mesh;
        water.mesh = "models/pond.glb";
        water.size = {4.0f, 4.0f};
        water.waveHeight = 0.0f;
        WaterCache withBounds;
        withBounds.meshBounds = [](const std::string& path, Vec3& lo, Vec3& hi) {
            if (path != "models/pond.glb") return false;
            lo = {-20, 0, -20};
            hi = {20, 0, 20};
            return true;
        };
        WaterCache without;
        CHECK(detect_underwater(w, cam_at({15, -2, 0}), &withBounds).mode == UnderwaterMode::Under);
        CHECK(detect_underwater(w, cam_at({25, -2, 0}), &withBounds).mode == UnderwaterMode::None);
        CHECK(detect_underwater(w, cam_at({15, -2, 0}), &without).mode == UnderwaterMode::None);
        CHECK(detect_underwater(w, cam_at({1, -2, 0}), &without).mode == UnderwaterMode::Under);
    }
}

TEST_CASE("underwater: the plan carries the water's look, the clock and the stack's wobble, and is empty when there is "
          "nothing to draw") {
    World w;
    const Entity lake = add_lake(w, 40.0f);
    Water* water = w.get<Water>(lake);
    water->underwaterColor = Color{0.1f, 0.4f, 0.2f, 1.0f};
    water->underwaterFogDensity = 0.5f;
    water->absorption = Vec3{0.7f, 0.2f, 0.1f};
    w.advance_clock(10.0);

    UnderwaterPlan p = make_underwater_plan(w, cam_at({0, -5, 0}), nullptr, false, true, nullptr);
    REQUIRE(p.any());
    CHECK(p.mode == UnderwaterMode::Under);
    CHECK(p.color[0] == doctest::Approx(0.1f));
    CHECK(p.color[1] == doctest::Approx(0.4f));
    CHECK(p.density == doctest::Approx(0.5f));
    CHECK(p.absorption[0] == doctest::Approx(0.7f));
    CHECK(p.absorption[2] == doctest::Approx(0.1f));
    CHECK(p.depth == doctest::Approx(5.0f).epsilon(0.001));
    CHECK(p.time == doctest::Approx(10.0f / 64.0f).epsilon(0.001));  // the engine clock, wrapped to 64 s as 0..1
    CHECK(p.lightK > 0.02f);
    const float wobble = p.wobble;
    CHECK(wobble > 0.0f);
    CHECK(wobble < 0.01f);  // a slight wobble: a fraction of a percent of the picture

    // A linear scene gets the colour as linear light.
    CHECK(make_underwater_plan(w, cam_at({0, -5, 0}), nullptr, true, true, nullptr).color[1] < 0.4f);
    // The clock wraps: 64 s later the picture is the same.
    w.advance_clock(64.0);
    CHECK(make_underwater_plan(w, cam_at({0, -5, 0}), nullptr, false, true, nullptr).time ==
          doctest::Approx(p.time).epsilon(0.001));

    // The stack's switch scales the wobble.
    PostStack stack;
    stack.mask |= 1u << int(PostEffect::Underwater);
    stack.fx.underwaterDistortion = 3.0f;
    CHECK(make_underwater_plan(w, cam_at({0, -5, 0}), &stack, false, true, nullptr).wobble ==
          doctest::Approx(3.0f * wobble));
    stack.fx.underwaterDistortion = std::numeric_limits<float>::quiet_NaN();
    CHECK(make_underwater_plan(w, cam_at({0, -5, 0}), &stack, false, true, nullptr).wobble == doctest::Approx(wobble));
    stack.fx.underwaterDistortion = 100.0f;
    CHECK(make_underwater_plan(w, cam_at({0, -5, 0}), &stack, false, true, nullptr).wobble ==
          doctest::Approx(4.0f * wobble));
    // A stack without the effect (PostProcess.underwaterEnabled = false) turns the view off, whatever the number says; a camera with no stack
    // (no PostProcess) sees it with the default wobble.
    stack.mask = 0;
    CHECK_FALSE(make_underwater_plan(w, cam_at({0, -5, 0}), &stack, false, true, nullptr).any());
    CHECK_FALSE(make_underwater_plan(w, cam_at({0, 0, 0}), &stack, false, true, nullptr).any());  // crossing too
    CHECK(make_underwater_plan(w, cam_at({0, -5, 0}), nullptr, false, true, nullptr).wobble == doctest::Approx(wobble));

    // Out of the water, or with the quality off: no plan.
    CHECK_FALSE(make_underwater_plan(w, cam_at({0, 5, 0}), nullptr, false, true, nullptr).any());
    CHECK_FALSE(make_underwater_plan(w, cam_at({0, -5, 0}), nullptr, false, false, nullptr).any());
    CHECK(make_underwater_plan(w, cam_at({0, 0, 0}), nullptr, false, true, nullptr).mode == UnderwaterMode::Crossing);

    // Clear water in a still picture has nothing to draw.
    water->underwaterFogDensity = 0.0f;
    water->absorption = Vec3{0, 0, 0};
    PostStack still;
    still.mask |= 1u << int(PostEffect::Underwater);
    still.fx.underwaterDistortion = 0.0f;
    CHECK_FALSE(make_underwater_plan(w, cam_at({0, -5, 0}), &still, false, true, nullptr).any());
    CHECK(make_underwater_plan(w, cam_at({0, -5, 0}), nullptr, false, true, nullptr)
              .any());  // the default wobble still shows
}

TEST_CASE("underwater: the switch is on by default, the camera's own PostProcess wins over the volumes, and a camera "
          "without one is not asked") {
    {
        PostProcess p;
        CHECK(p.underwaterEnabled);                            // the one effect that is on by default
        CHECK_FALSE(postprocess_neutral().underwaterEnabled);  // a stack starts with every effect off
    }
    World w;
    const Entity cam = make(w, "cam", {0, 0, 0});
    w.add<Camera>(cam);
    CameraGeometry geo = cam_at({0, 0, 0});
    geo.entity = cam;
    // No PostProcess in the world: the stack is empty (the renderer keeps none for such a camera, and renderer_underwater.h reads that as "on").
    CHECK_FALSE(resolve_post_stack(w, geo).has(PostEffect::Underwater));
    // A default PostProcess on the camera has it on; false turns it off.
    PostProcess& own = w.add<PostProcess>(cam);
    CHECK(resolve_post_stack(w, geo).has(PostEffect::Underwater));
    own.underwaterEnabled = false;
    CHECK_FALSE(resolve_post_stack(w, geo).has(PostEffect::Underwater));
    // A volume with the default (on) does not turn it back on for a camera that switched it off, and the report does not list it.
    const Entity vol = make(w, "vol", {0, 0, 0});
    w.add<PostProcess>(vol).bloomEnabled = true;
    PostTrace trace;
    const PostStack both = resolve_post_stack(w, geo, &trace);
    CHECK(both.has(PostEffect::Bloom));
    CHECK_FALSE(both.has(PostEffect::Underwater));
    CHECK(trace.effectLayers[std::size_t(PostEffect::Underwater)].empty());
    // The camera on (the default) and the volume off: on. A camera with no PostProcess of its own follows its volumes: off only when all are off.
    own.underwaterEnabled = true;
    w.get<PostProcess>(vol)->underwaterEnabled = false;
    CHECK(resolve_post_stack(w, geo).has(PostEffect::Underwater));
    w.remove<PostProcess>(cam);
    CHECK_FALSE(resolve_post_stack(w, geo).has(PostEffect::Underwater));
    w.get<PostProcess>(vol)->underwaterEnabled = true;
    CHECK(resolve_post_stack(w, geo).has(PostEffect::Underwater));
}

TEST_CASE("underwater: the stack's switch alone reads no depth, and the effect is drawn and needs the depth") {
    CHECK(post_effect_needs_depth(PostEffect::Underwater));
    CHECK(post_effect_from_name("underwater") == PostEffect::Underwater);
    CHECK(post_field_effect("underwaterDistortion") == int(PostEffect::Underwater));
    CHECK(post_field_effect("underwaterEnabled") == int(PostEffect::Underwater));
    // A camera whose stack only switches the effect on draws no prepass for it (the camera in the water asks for it in plan_job).
    CameraInfo info;
    auto stack = std::make_shared<PostStack>();
    stack->mask = 1u << int(PostEffect::Underwater);
    stack->fx.underwaterEnabled = true;
    info.postStack = stack;
    const PostPlan plan = make_post_plan(info, false);
    CHECK_FALSE(plan.needsDepth);
    CHECK_FALSE(plan.underwater.any());
}

// ---- on a GPU ----

namespace {

// A perspective camera at (0, y, 0) looking down -z. The sky is a bright green, so what the underwater view paints over it is easy to see.
Entity add_diver(World& w, float y) {
    Entity cam = make(w, "cam", {0, y, 0});
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 60.0f;
    c.nearPlane = 0.1f;
    c.farPlane = 300.0f;
    w.settings().skyColor = Color{0.2f, 0.9f, 0.2f, 1};
    w.settings().horizonColor = Color{0.2f, 0.9f, 0.2f, 1};
    w.settings().ambientLight = Color{0.5f, 0.5f, 0.5f, 1};
    return cam;
}

// An opaque, unlit white wall facing the camera across x in [x0, x1], z = `z`, tall enough to fill the picture above and below the lake.
Entity add_wall(World& w, float z, float x0, float x1) {
    Entity e = make(w, "wall", {(x0 + x1) * 0.5f, 0.0f, z});
    w.get<Transform>(e)->scale = {x1 - x0, 80.0f, 1.0f};
    auto& m = w.add<MeshRenderer>(e);
    m.mesh = "cube";
    m.color = Color{1, 1, 1, 1};
    m.unlit = true;
    m.castShadows = false;
    return e;
}

// A calm lake of the default look, 400 m wide, with the effects of its surface off (what is tested is the view from under it).
Entity add_calm_lake(World& w) {
    Entity lake = add_lake(w, 400.0f, {0, 0, 0}, 0.05f);
    auto* water = w.get<Water>(lake);
    water->foamAmount = 0.0f;
    water->shoreFoamWidth = 0.0f;
    water->caustics = 0.0f;
    return lake;
}

}  // namespace

TEST_CASE("underwater: under a lake the far wall is the underwater colour and the fog grows with distance") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    auto render = [&](float density, float distortion) {
        World w;
        const Entity cam = add_diver(w, -3.0f);
        Entity lake = add_calm_lake(w);
        w.get<Water>(lake)->underwaterFogDensity = density;
        add_wall(w, -5.0f, -100.0f, 0.0f);  // the left half of the picture sees a wall 5 m away
        add_wall(w, -60.0f, 0.0f, 400.0f);  // the right half one 60 m away
        PostProcess& pp = camera_post(w, cam);
        pp.underwaterEnabled = true;
        pp.underwaterDistortion = distortion;
        w.advance_clock(1.5);
        return g.render(w);
    };
    const Image img = render(0.08f, 1.0f);
    CHECK(g.renderer.stats().drawCalls > 0);
    const Color uw{0.05f, 0.25f, 0.35f, 1};  // the default underwaterColor
    const Color nearWall = mean_color(img, 80, 90, 6);
    const Color farWall = mean_color(img, 240, 90, 6);
    // The far wall is lost in the fog: the colour of the water, a little dimmed by the depth.
    CHECK(diff_from(farWall, uw) < 0.14f);
    CHECK(farWall.b > farWall.r + 0.1f);
    // The near one is still the white wall, but red goes first: it is green-blue and far brighter than the fog.
    CHECK(diff_from(nearWall, uw) > diff_from(farWall, uw) + 0.1f);
    CHECK(nearWall.g > nearWall.r + 0.15f);
    CHECK(nearWall.g > farWall.g + 0.1f);
    // A thicker fog covers the near wall as well (it looks like the far one); the picture is the same every time.
    const Image thick = render(1.5f, 1.0f);
    CHECK(diff_from(mean_color(thick, 80, 90, 6), mean_color(thick, 240, 90, 6)) < 0.08f);
    CHECK(diff_from(mean_color(thick, 80, 90, 6), nearWall) > 0.15f);
    CHECK(count_diff(img, render(0.08f, 1.0f), 0, 0, 320, 180, 0.004f) == 0);
    // The wobble moves the picture, and its scale 0 holds it still.
    const Image still = render(0.08f, 0.0f);
    CHECK(count_diff(img, still, 0, 0, 320, 180, 0.01f) > 0);
}

TEST_CASE(
    "underwater: above the lake the picture is the same whatever the underwater look is, and nothing extra is drawn") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    auto render = [&](float cameraY, float density, Color colour) {
        World w;
        add_diver(w, cameraY);
        Entity lake = add_calm_lake(w);
        w.get<Water>(lake)->underwaterFogDensity = density;
        w.get<Water>(lake)->underwaterColor = colour;
        add_wall(w, -30.0f, -300.0f, 300.0f);
        return g.render(w);
    };
    const Image a = render(4.0f, 0.08f, Color{0.05f, 0.25f, 0.35f, 1});
    const int callsA = g.renderer.stats().drawCalls;
    const Image b = render(4.0f, 5.0f, Color{1.0f, 0.0f, 0.0f, 1});
    const int callsB = g.renderer.stats().drawCalls;
    CHECK(count_diff(a, b, 0, 0, 320, 180, 0.002f) == 0);
    CHECK(callsA == callsB);
    // Under the same lake the look does count, and two passes more are drawn.
    const Image under = render(-4.0f, 0.08f, Color{0.05f, 0.25f, 0.35f, 1});
    const int callsUnder = g.renderer.stats().drawCalls;
    const Image underRed = render(-4.0f, 5.0f, Color{1.0f, 0.0f, 0.0f, 1});
    CHECK(count_diff(under, underRed, 0, 0, 320, 180, 0.05f) > 20000);
    CHECK(callsUnder >= callsA + 2);
}

TEST_CASE("underwater: with the quality's water depth off the camera under a lake sees the plain picture") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    auto render = [&]() {
        World w;
        add_diver(w, -4.0f);
        add_calm_lake(w);
        add_wall(w, -30.0f, -300.0f, 300.0f);
        return g.render(w);
    };
    const Image with = render();
    QualityLimits noDepth;
    noDepth.waterDepth = false;
    g.renderer.set_quality(noDepth);
    const Image without = render();
    g.renderer.set_quality(QualityLimits{});
    // The wall is white: with the view it is the fog's blue-green, without it it is the picture as drawn.
    CHECK(mean_color(without, 160, 90, 6).r > mean_color(with, 160, 90, 6).r + 0.2f);
    CHECK(count_diff(with, without, 100, 60, 220, 120, 0.1f) > 5000);
}

TEST_CASE("underwater: at the surface the waterline splits the screen, the part above is untouched") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    auto render = [&](float density, float absorb) {
        World w;
        add_diver(w, 0.0f);
        Entity lake = add_calm_lake(w);
        w.get<Water>(lake)->waveHeight = 0.0f;
        w.get<Water>(lake)->underwaterFogDensity = density;
        w.get<Water>(lake)->absorption = Vec3{absorb, absorb, absorb};
        add_wall(w, -8.0f, -300.0f, 300.0f);
        return g.render(w);
    };
    // The camera sits on the surface of a flat lake: the near plane is half in the water. The same lake with no fog and no absorption but the wobble
    // still draws the view; the top of the picture is the wall in both.
    const Image fogged = render(0.5f, 0.5f);
    const Image clear = render(0.0f, 0.0f);
    // Above the waterline (rows 10..70 of 180) the picture does not depend on the water's look.
    CHECK(count_diff(fogged, clear, 20, 10, 300, 70, 0.03f) < 120);
    // Below it (rows 120..170) the wall is seen through 8 m of dense water.
    const Color top = mean_color(fogged, 160, 40, 8);
    const Color bottom = mean_color(fogged, 160, 150, 8);
    CHECK(top.r > 0.8f);  // the white wall
    CHECK(bottom.r < top.r - 0.3f);
    CHECK(bottom.b > bottom.r);
}

TEST_CASE("underwater: PostProcess.underwaterEnabled switches the view off for its camera, a camera without a "
          "PostProcess sees it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    auto render = [&](float y, bool post, bool enabled) {
        World w;
        const Entity cam = add_diver(w, y);
        add_calm_lake(w);
        add_wall(w, -30.0f, -300.0f, 300.0f);
        if (post) camera_post(w, cam).underwaterEnabled = enabled;
        return g.render(w);
    };
    const Image above = render(4.0f, false, true);
    const Image bare = render(-4.0f, false, true);  // under the lake, no PostProcess
    const Image on = render(-4.0f, true, true);     // under the lake, the default switch
    const Image off = render(-4.0f, true, false);   // under the lake, switched off
    // The wall is white in the air, the fog's blue-green under the water (as in "the plain picture" above).
    CHECK(mean_color(above, 160, 90, 6).r > 0.8f);
    CHECK(mean_color(bare, 160, 90, 6).r < 0.5f);
    CHECK(count_diff(bare, on, 0, 0, 320, 180, 0.004f) == 0);  // a PostProcess left at its default is the same picture
    CHECK(mean_color(off, 160, 90, 6).r > 0.8f);               // no view: the wall as drawn
    CHECK(count_diff(on, off, 100, 60, 220, 120, 0.1f) > 5000);
}

TEST_CASE("underwater: with two cameras the half of the one under the lake is the underwater view and the other half "
          "does not change") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    // The left camera is at `leftY` (with a PostProcess whose switch is on or off, or none), the right one 4 m over the lake.
    enum class Left { NoPost, On, Off };
    auto render = [&](float leftY, Left left, bool rightPost) {
        World w;
        const Entity l = add_diver(w, leftY);
        w.get<Camera>(l)->viewport = Rect{0.0f, 0.0f, 0.5f, 1.0f};
        const Entity r = make(w, "right", {0, 4.0f, 0});
        auto& rc = w.add<Camera>(r);
        rc.projection = Projection::Perspective;
        rc.fov = 60.0f;
        rc.nearPlane = 0.1f;
        rc.farPlane = 300.0f;
        rc.viewport = Rect{0.5f, 0.0f, 0.5f, 1.0f};
        rc.depth = 1;
        add_calm_lake(w);
        add_wall(w, -30.0f, -300.0f, 300.0f);
        if (left != Left::NoPost) camera_post(w, l).underwaterEnabled = left == Left::On;
        if (rightPost) camera_post(w, r).bloomEnabled = false;  // a PostProcess with the default switch
        return g.render(w);
    };
    const Image dry = render(4.0f, Left::NoPost, false);   // both over the lake
    const Image wet = render(-4.0f, Left::NoPost, false);  // the left one under it
    const Image wetPost = render(-4.0f, Left::On, true);
    const Image wetOff = render(-4.0f, Left::Off, true);
    // The right half is the same picture whatever the left camera sees.
    CHECK(count_diff(dry, wet, 160, 0, 320, 180, 0.004f) == 0);
    CHECK(count_diff(dry, wetPost, 160, 0, 320, 180, 0.004f) == 0);
    CHECK(count_diff(dry, wetOff, 160, 0, 320, 180, 0.004f) == 0);
    // The left half: the white wall of the air, or the fog's colour under the water, with or without a PostProcess; switched off it is the
    // picture as drawn (the white wall, seen through the surface).
    CHECK(mean_color(dry, 80, 90, 6).r > 0.8f);
    CHECK(mean_color(wet, 80, 90, 6).r < 0.5f);
    CHECK(count_diff(dry, wet, 20, 40, 140, 140, 0.1f) > 5000);
    CHECK(count_diff(wet, wetPost, 0, 0, 160, 180, 0.004f) == 0);
    CHECK(mean_color(wetOff, 80, 90, 6).r > 0.8f);
    CHECK(count_diff(wet, wetOff, 20, 40, 140, 140, 0.1f) > 5000);
}
