// M109 W1 on a GPU: the 3D water surface (renderer_water.h, shaders/water3d.glsl) drawn by the mesh pipeline, and the CPU parts of the draw
// (the grid plan of a quality tier, the anchored wave pack). The waves themselves are tested with the CPU model in
// ../../scene/tests/test_water.cpp. Pixel checks compare a spot on the water with the background of the same frame, which holds on llvmpipe
// and WARP as well as on a real GPU.
#include "test_util.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <format>
#include <numbers>

#include <string>
#include <vector>

#include "fa/scene/spline.h"
#include "fa/render/raytracing.h"
#include "fa/scene/water.h"
#include "glsl_source.h"
#include "render_internal.h"
#include "renderer_ocean_fft.h"
#include "renderer_test_access.h"
#include "renderer_water.h"
#include "rt_scene.h"

using namespace fa;
using namespace fa::test;
using namespace fa::render;

namespace {

float diff_from(const Color& a, const Color& b) {
    return std::max({std::fabs(a.r - b.r), std::fabs(a.g - b.g), std::fabs(a.b - b.b)});
}

// An orthographic camera 50 m above the origin looking straight down: 1.5 pixels per metre, the centre of the picture is the origin and
// the picture is 213 m wide. The sky is red, so teal water is easy to tell from it.
void add_top_camera(World& w) {
    Entity cam = make(w, "cam", {0, 50, 0});
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Orthographic;
    c.orthoSize = 60.0f;
    c.farPlane = 200.0f;
    w.get<Transform>(cam)->rotation = {-90, 0, 0};
    Entity sun = make(w, "sun", {0, 50, 0});
    w.get<Transform>(sun)->rotation = {-60, 30, 0};
    auto& l = w.add<Light>(sun);
    l.type = LightType::Directional;
    l.intensity = 1.5f;
    l.castShadows = false;
    w.settings().skyColor = Color{0.9f, 0.1f, 0.1f, 1};
    w.settings().horizonColor = Color{0.9f, 0.1f, 0.1f, 1};
    w.settings().ambientLight = Color{0.4f, 0.4f, 0.4f, 1};
}

Entity add_plane(World& w, float size, Vec3 pos = {0, 0, 0}) {
    Entity e = make(w, "lake", pos);
    auto& water = w.add<Water>(e);
    water.shape = WaterShape::Plane;
    water.size = {size, size};
    return e;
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

float luminance(const Color& c) { return 0.3f * c.r + 0.59f * c.g + 0.11f * c.b; }

Entity add_river(World& w, float halfLength, float width, Vec3 pos = {0, 0, 0}) {
    Entity path = make(w, "river", pos);
    auto& sp = w.add<Spline>(path);
    sp.points = Json::parse(std::format(
        R"([{{"position":[{0},0,0],"width":{1}}},{{"position":[0,0,0],"width":{1}}},{{"position":[{2},0,0],"width":{1}}}])",
        -halfLength, width, halfLength));
    Entity e = make(w, "riverWater", pos);
    auto& water = w.add<Water>(e);
    water.shape = WaterShape::Spline;
    water.spline = path;
    return path;
}

// An opaque, unlit box of the given colour whose top face is at `top` and which covers x in [x0, x1] and all of z (the bottom of a pool).
Entity add_bottom(World& w, float top, Color c, float x0 = -150.0f, float x1 = 150.0f) {
    Entity e = make(w, "bottom", {(x0 + x1) * 0.5f, top - 0.5f, 0});
    w.get<Transform>(e)->scale = {x1 - x0, 1.0f, 300.0f};
    auto& m = w.add<MeshRenderer>(e);
    m.mesh = "cube";
    m.color = c;
    m.unlit = true;
    m.castShadows = false;
    return e;
}

// A lake on the plane at the origin, calm unless the test asks for waves, with the foam and the effects of the depth the test names.
Entity add_pool(World& w, float size = 60.0f) {
    Entity lake = add_plane(w, size);
    auto* water = w.get<Water>(lake);
    water->waveHeight = 0.05f;
    water->foamAmount = 0.0f;
    water->shoreFoamWidth = 0.0f;
    water->caustics = 0.0f;
    return lake;
}

// The number of pixels of the box [x0, x1) x [y0, y1) where the two pictures differ by more than `eps`.
int count_diff(const Image& a, const Image& b, int x0, int y0, int x1, int y1, float eps = 0.04f) {
    int n = 0;
    for (int y = y0; y < y1; ++y)
        for (int x = x0; x < x1; ++x)
            if (diff_from(a.pixel(x, y), b.pixel(x, y)) > eps) ++n;
    return n;
}

}  // namespace

TEST_CASE("water3d: the grid plan follows the tier, stays inside its vertex budget and is the same every time") {
    // A small pond: one chunk at every tier, with cells of at most a wavelength over `cells per wavelength`.
    for (float detail : {0.5f, 0.75f, 1.0f}) {
        const WaterGridPlan pond = plan_water_grid(20.0f, 20.0f, 12.0f, detail);
        CHECK(pond.chunksX == 1);
        CHECK(pond.chunksZ == 1);
        const float cpw = std::clamp(kWaterCellsPerWave * detail, 2.0f, kWaterCellsPerWave);
        CHECK(pond.cellX <= 12.0f / cpw * 1.001f);
        CHECK(pond.cellZ <= 12.0f / cpw * 1.001f);
    }
    // A big lake: more vertices at a higher tier, never over the budget of the tier.
    int previous = 0;
    for (float detail : {0.5f, 0.75f, 1.0f}) {
        const WaterGridPlan lake = plan_water_grid(2000.0f, 1000.0f, 12.0f, detail);
        CHECK(lake.vertices() <= int(double(kWaterVertexBudget) * detail * detail));
        CHECK(lake.vertices() > previous);
        previous = lake.vertices();
        const WaterGridPlan again = plan_water_grid(2000.0f, 1000.0f, 12.0f, detail);
        CHECK(again.chunksX == lake.chunksX);
        CHECK(again.chunksZ == lake.chunksZ);
        CHECK(again.cellX == lake.cellX);
    }
    // A medium lake is cut finer at a higher tier.
    const WaterGridPlan lo = plan_water_grid(100.0f, 100.0f, 12.0f, 0.5f),
                        hi = plan_water_grid(100.0f, 100.0f, 12.0f, 1.0f);
    CHECK(hi.cellX < lo.cellX);
    // A silly input still gives a plan.
    const WaterGridPlan odd = plan_water_grid(0.0f, std::nanf(""), -3.0f, 7.0f);
    CHECK(odd.chunksX >= 1);
    CHECK(odd.chunksZ >= 1);
    CHECK(odd.vertices() <= kWaterVertexBudget);
}

TEST_CASE("water3d: the ribbon plan keeps its columns and its vertices inside the limits of the tier") {
    for (float detail : {0.5f, 0.75f, 1.0f}) {
        const WaterRibbonPlan river = plan_water_ribbon(5000.0f, 30.0f, 12.0f, detail);
        CHECK(river.columns >= 1);
        CHECK(river.columns <= 16);
        CHECK(river.segments >= 1);
        CHECK(river.vertices() <= int(double(kWaterRibbonBudget) * detail * detail));
    }
    const WaterRibbonPlan brook = plan_water_ribbon(30.0f, 1.0f, 12.0f, 1.0f);
    CHECK(brook.columns == 1);
    CHECK(brook.segments >= 20);
    CHECK(plan_water_ribbon(100.0f, 10.0f, 12.0f, 1.0f).segments >
          plan_water_ribbon(100.0f, 10.0f, 12.0f, 0.5f).segments);
}

TEST_CASE("water3d: the pack the shader reads is pack_water_waves, and an anchor keeps the phase of a far lake") {
    Water water;
    water.waveCount = 6;
    const WaterWaveSet set = water_wave_set(water, WindField{});
    REQUIRE(set.count > 0);
    std::array<float, kWaterPackMaxFloats> plain{}, anchored0{}, far{};
    const std::size_t n = pack_water_waves(set, plain.data(), plain.size());
    CHECK(pack_water_waves_anchored(set, 0.0, 0.0, anchored0.data()) == n);
    CHECK(anchored0 == plain);
    // Far from the origin: the wave evaluated at (P - A) with the shifted phase equals the wave evaluated at P.
    const double ax = 100000.0, az = -250000.0;
    REQUIRE(pack_water_waves_anchored(set, ax, az, far.data()) == n);
    CHECK(far[0] == plain[0]);
    const double px = ax + 3.2, pz = az - 1.7, t = 123.456;
    for (int i = 0; i < set.count; ++i) {
        const WaterWave& w = set.waves[std::size_t(i)];
        const double k = 2.0 * std::numbers::pi / double(w.wavelength);
        const double world =
            k * (double(w.direction.x) * px + double(w.direction.y) * pz) - double(w.speed) * k * t + double(w.phase);
        const double shifted = k * (double(w.direction.x) * (px - ax) + double(w.direction.y) * (pz - az)) -
                               double(w.speed) * k * t + double(far[std::size_t(4 * (2 + 2 * i) + 2)]);
        double d = std::fmod(world - shifted, 2.0 * std::numbers::pi);
        if (d > std::numbers::pi) d -= 2.0 * std::numbers::pi;
        if (d < -std::numbers::pi) d += 2.0 * std::numbers::pi;
        CHECK(std::fabs(d) < 1e-3);
        // only the phase moved
        for (int c : {0, 1, 2, 3})
            CHECK(far[std::size_t(4 * (1 + 2 * i) + c)] == plain[std::size_t(4 * (1 + 2 * i) + c)]);
        CHECK(far[std::size_t(4 * (2 + 2 * i) + 1)] == plain[std::size_t(4 * (2 + 2 * i) + 1)]);
    }
}

TEST_CASE("water3d: a plane of water covers its rectangle and nothing outside; a disabled Water draws nothing") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World empty;
    add_top_camera(empty);
    const Image bare = g.render(empty);
    const Color sky = bare.pixel(160, 90);

    World w;
    add_top_camera(w);
    Entity lake = add_plane(w, 40.0f);
    const Image img = g.render(w);
    CHECK(diff_from(img.pixel(160, 90), sky) > 0.15f);  // the middle of the lake
    CHECK(diff_from(img.pixel(160 + 25, 90 + 25), sky) > 0.15f);
    CHECK(diff_from(img.pixel(160 + 60, 90), sky) < 0.02f);  // 40 m from its edge
    CHECK(diff_from(img.pixel(160, 90 - 60), sky) < 0.02f);
    CHECK(g.renderer.stats().meshes >= 1);

    // Moved and turned: the rectangle follows the entity's frame.
    w.get<Transform>(lake)->position = {45.0f, 0.0f, 0.0f};
    const Image moved = g.render(w);
    CHECK(diff_from(moved.pixel(160 + 67, 90), sky) > 0.15f);
    CHECK(diff_from(moved.pixel(160, 90), sky) < 0.02f);

    // Disabled: the same picture as a scene without it.
    w.get<Transform>(lake)->position = {0.0f, 0.0f, 0.0f};
    w.set_active(lake, false);
    const Image off = g.render(w);
    CHECK(diff_from(off.pixel(160, 90), sky) < 0.02f);
    CHECK(g.renderer.stats().meshes == 0);
    w.set_active(lake, true);
    CHECK(diff_from(g.render(w).pixel(160, 90), sky) > 0.15f);
}

TEST_CASE("water3d: a ribbon along a Spline covers the curve, as wide as the curve says times widthScale") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    add_top_camera(w);
    const Color sky = g.render(w).pixel(160, 90);
    Entity path = make(w, "river", {0, 0, 0});
    auto& sp = w.add<Spline>(path);
    sp.points = Json::parse(
        R"([{"position":[-40,0,0],"width":10},{"position":[0,0,0],"width":10},{"position":[40,0,0],"width":10}])");
    Entity e = make(w, "water", {0, 0, 0});
    auto& water = w.add<Water>(e);
    water.shape = WaterShape::Spline;
    water.spline = path;
    const Image img = g.render(w);
    CHECK(diff_from(img.pixel(160, 90), sky) > 0.15f);       // on the curve
    CHECK(diff_from(img.pixel(160 - 45, 90), sky) > 0.15f);  // 30 m along it
    CHECK(diff_from(img.pixel(160 + 45, 90), sky) > 0.15f);
    CHECK(diff_from(img.pixel(160, 90 + 6), sky) > 0.15f);   // 4 m to the side: inside the 5 m half width
    CHECK(diff_from(img.pixel(160, 90 + 13), sky) < 0.02f);  // 9 m to the side: outside
    CHECK(diff_from(img.pixel(160 + 75, 90), sky) < 0.02f);  // 50 m along it: past the end

    // widthScale widens it.
    w.get<Water>(e)->widthScale = 2.0f;
    const Image wide = g.render(w);
    CHECK(diff_from(wide.pixel(160, 90 + 13), sky) > 0.15f);
    CHECK(diff_from(wide.pixel(160, 90 + 21), sky) < 0.02f);

    // The ribbon follows the entity of the Spline.
    w.get<Transform>(path)->position = {0.0f, 0.0f, 30.0f};
    const Image moved = g.render(w);
    CHECK(diff_from(moved.pixel(160, 90 + 45), sky) > 0.15f);
    CHECK(diff_from(moved.pixel(160, 90), sky) < 0.02f);
}

TEST_CASE("water3d: a Water of shape mesh draws the model flattened, and a plane far from the origin still shows") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    add_top_camera(w);
    const Color sky = g.render(w).pixel(160, 90);
    Entity e = make(w, "pool", {0, 0, 0});
    w.get<Transform>(e)->scale = {20.0f, 1.0f, 20.0f};
    auto& water = w.add<Water>(e);
    water.shape = WaterShape::Mesh;
    water.mesh = "plane";
    const Image img = g.render(w);
    CHECK(diff_from(img.pixel(160, 90), sky) > 0.15f);
    CHECK(diff_from(img.pixel(160 + 80, 90), sky) < 0.02f);

    // A lake 100 km away: the camera goes with it (the anchor keeps the waves steady; the picture must still be water).
    World far;
    add_top_camera(far);
    far.settings().skyColor = Color{0.9f, 0.1f, 0.1f, 1};
    for (Entity e2 : far.entities_with<Camera>()) far.get<Transform>(e2)->position = {100000.0f, 50.0f, -100000.0f};
    for (Entity e2 : far.entities_with<Light>()) far.get<Transform>(e2)->position = {100000.0f, 50.0f, -100000.0f};
    add_plane(far, 40.0f, {100000.0f, 0.0f, -100000.0f});
    const Image farImg = g.render(far);
    CHECK(diff_from(farImg.pixel(160, 90), sky) > 0.15f);
    CHECK(diff_from(farImg.pixel(160 + 60, 90), sky) < 0.02f);
}

TEST_CASE("water3d: a river is lit like a lake of the same Water (the ribbon faces up, not down)") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World lake, river;
    add_top_camera(lake);
    add_top_camera(river);
    const Color sky = g.render(lake).pixel(160, 90);
    add_plane(lake, 40.0f);
    add_river(river, 20.0f, 40.0f);
    const Color a = mean_color(g.render(lake), 160, 90, 4), b = mean_color(g.render(river), 160, 90, 4);
    CHECK(diff_from(a, sky) > 0.15f);
    CHECK(diff_from(b, sky) > 0.15f);
    // The same colour (a ribbon facing down would show the deep colour and no sun: far from the lake's)
    CHECK(diff_from(a, b) < 0.06f);
    const Color a2 = mean_color(g.render(lake), 160 + 20, 90 + 10, 4),
                b2 = mean_color(g.render(river), 160 + 20, 90 + 10, 4);
    CHECK(diff_from(a2, b2) < 0.06f);
}

TEST_CASE("water3d: a still river builds its ribbon once, and moving the Spline entity builds nothing") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    add_top_camera(w);
    const Color sky = g.render(w).pixel(160, 90);
    const Entity path = add_river(w, 40.0f, 10.0f);
    WaterRenderer* waters = RendererTestAccess::waters(g.renderer);
    REQUIRE(waters != nullptr);
    const std::uint64_t base = waters->ribbon_builds();
    g.render(w);
    CHECK(waters->ribbon_builds() == base + 1);
    g.render(w);
    g.render(w);
    CHECK(waters->ribbon_builds() == base + 1);
    CHECK(waters->bytes() > 0);
    // Moved: the ribbon is the same mesh with another matrix.
    for (int i = 1; i <= 4; ++i) {
        w.get<Transform>(path)->position = {0.0f, 0.0f, 6.0f * float(i)};
        const Image moved = g.render(w);
        CHECK(diff_from(moved.pixel(160, 90 + int(9 * i)), sky) > 0.15f);
    }
    CHECK(waters->ribbon_builds() == base + 1);
    // A revision bump with the same content (a script that moves the entity does it every frame) builds nothing either.
    w.bump_revision(path);
    g.render(w);
    CHECK(waters->ribbon_builds() == base + 1);
    // Turned: the vertices change.
    w.get<Transform>(path)->rotation = {0.0f, 90.0f, 0.0f};
    g.render(w);
    CHECK(waters->ribbon_builds() == base + 2);
    // The interpolation of a moving entity changes the matrix in its last digits every frame: under 1e-4 the ribbon is kept.
    w.get<Transform>(path)->rotation = {0.0f, 90.001f, 0.0f};
    g.render(w);
    CHECK(waters->ribbon_builds() == base + 2);
    // Another scene in the same world: the cache starts again.
    w.bump_scene_generation();
    g.render(w);
    CHECK(waters->ribbon_builds() == base + 3);
}

TEST_CASE("water3d: the waves move with the clock, a replay at the same time gives the same picture") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    add_top_camera(w);
    Entity lake = add_plane(w, 60.0f);
    auto* water = w.get<Water>(lake);
    water->waveHeight = 2.0f;
    water->waveLength = 10.0f;
    auto count_different = [](const Image& a, const Image& b) {
        int n = 0;
        for (int y = 40; y < 140; ++y)
            for (int x = 110; x < 210; ++x)
                if (diff_from(a.pixel(x, y), b.pixel(x, y)) > 0.02f) ++n;
        return n;
    };
    w.advance_clock(1.0);
    const Image t0 = g.render(w);
    const Image again = g.render(w);
    CHECK(count_different(t0, again) == 0);
    w.advance_clock(0.8);
    const Image t1 = g.render(w);
    CHECK(count_different(t0, t1) > 200);
}

TEST_CASE("water3d: a lake of several chunks has no seam, and the quality knob lowers its triangles") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    add_top_camera(w);
    const Color sky = g.render(w).pixel(160, 90);
    add_plane(w, 100.0f);  // 3 x 3 chunks at the full tier
    const Image img = g.render(w);
    int missing = 0;
    for (int y = 90 - 70; y <= 90 + 70; y += 7)
        for (int x = 160 - 70; x <= 160 + 70; x += 7)
            if (diff_from(img.pixel(x, y), sky) < 0.1f) ++missing;
    CHECK(missing == 0);
    const int full = g.renderer.stats().triangles;
    CHECK(full >= 9 * 2 * 32 * 32 / 2);
    QualityLimits low;
    low.waterDetail = 0.5f;
    g.renderer.set_quality(low);
    g.render(w);
    const Image img2 = g.render(w);
    CHECK(g.renderer.stats().triangles < full);
    CHECK(g.renderer.stats().triangles > 0);
    int missing2 = 0;
    for (int y = 90 - 70; y <= 90 + 70; y += 7)
        for (int x = 160 - 70; x <= 160 + 70; x += 7)
            if (diff_from(img2.pixel(x, y), sky) < 0.1f) ++missing2;
    CHECK(missing2 == 0);
    g.renderer.set_quality(QualityLimits{});
    CHECK(water_fragment_waves(1.0f) == kWaterMaxWaves);
    CHECK(water_fragment_waves(0.5f) < water_fragment_waves(0.75f));
    CHECK(water_fragment_waves(0.0f) >= 4);
}

TEST_CASE("water3d: castShadows lets the surface shade the ground, and the default does not") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    add_top_camera(w);
    w.settings().shadowCascades = 1;
    w.settings().shadowDistance = 100;
    for (Entity l : w.entities_with<Light>()) w.get<Light>(l)->castShadows = true;
    Entity ground = make(w, "ground", {0, 0, 0});
    w.get<Transform>(ground)->scale = {100, 1, 100};
    w.add<MeshRenderer>(ground).mesh = "plane";
    Entity lake = add_plane(w, 20.0f, {0, 12, 0});
    const Image off = g.render(w);
    const int groundOnly = g.renderer.stats().shadowCasters;  // the ground itself is a caster, the water is none
    w.get<Water>(lake)->castShadows = true;
    const Image on = g.render(w);
    CHECK(g.renderer.stats().shadowCasters > groundOnly);
    // somewhere on the ground outside the lake's footprint the shadow made the picture darker
    float darkest = 0.0f;
    for (int y = 10; y < 170; ++y)
        for (int x = 60; x < 260; ++x) {
            if (std::abs(x - 160) < 18 && std::abs(y - 90) < 18) continue;  // under the lake itself
            darkest = std::max(darkest, luminance(off.pixel(x, y)) - luminance(on.pixel(x, y)));
        }
    CHECK(darkest > 0.05f);
}

// ---- the ocean (M109 W4a) ---------------------------------------------------------------------------------------------------

namespace {

// A perspective camera `height` metres over the origin looking along -z (the horizon is the middle row of the picture), red sky.
void add_sea_camera(World& w, float height, float farPlane) {
    Entity cam = make(w, "cam", {0, height, 0});
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 60.0f;
    c.farPlane = farPlane;
    Entity sun = make(w, "sun", {0, 50, 0});
    w.get<Transform>(sun)->rotation = {-50, 30, 0};
    auto& l = w.add<Light>(sun);
    l.type = LightType::Directional;
    l.intensity = 1.5f;
    l.castShadows = false;
    w.settings().skyColor = Color{0.9f, 0.1f, 0.1f, 1};
    w.settings().horizonColor = Color{0.9f, 0.1f, 0.1f, 1};
    w.settings().ambientLight = Color{0.4f, 0.4f, 0.4f, 1};
}

Entity add_sea(World& w, float wind, float whitecaps) {
    Entity e = make(w, "sea", {0, 0, 0});
    auto& water = w.add<Water>(e);
    water.shape = WaterShape::Ocean;
    water.windSpeed = wind;
    water.whitecaps = whitecaps;
    return e;
}

}  // namespace

TEST_CASE("water3d: an ocean covers the picture under a camera that looks down, and a Water that is not active leaves "
          "the sky") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    add_top_camera(w);
    const Color sky = g.render(w).pixel(160, 90);
    Entity sea = add_sea(w, 10.0f, 0.5f);
    const Image img = g.render(w);
    for (int y : {5, 90, 175})
        for (int x : {5, 160, 315}) CHECK(diff_from(img.pixel(x, y), sky) > 0.15f);
    CHECK(RendererTestAccess::waters(g.renderer)->ocean_nodes() > 0);
    // a pond over the sea still draws over it
    const Color seaColor = mean_color(img, 160, 90, 3);
    add_plane(w, 20.0f, {0, 1.0f, 0});
    CHECK(diff_from(mean_color(g.render(w), 160, 90, 3), seaColor) > 0.02f);
    // the level is the entity's height; where it stands in x and z does not matter
    w.get<Transform>(sea)->position = {400.0f, -10.0f, -900.0f};
    CHECK(diff_from(g.render(w).pixel(160, 90), sky) > 0.15f);
    w.set_active(sea, false);
    w.get<Transform>(sea)->position = {0, 0, 0};
    CHECK(diff_from(g.render(w).pixel(5, 5), sky) < 0.02f);
    CHECK(RendererTestAccess::waters(g.renderer)->ocean_nodes() == 0);
}

TEST_CASE("water3d: the ocean reaches the horizon and melts into the sky with no hard line") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    add_sea_camera(w, 3.0f, 3000.0f);
    const Color sky = g.render(w).pixel(160, 20);
    add_sea(w, 10.0f, 0.5f);
    const Image img = g.render(w);
    // Above the horizon (the picture's middle row) the sky is untouched, under it the water covers every pixel, and the sea
    // gets its colour of the sky toward the horizon, so the step between the rows next to it is small.
    for (int y = 5; y < 85; y += 10) CHECK(diff_from(img.pixel(160, y), sky) < 0.02f);
    float line = 0.0f;
    for (int x = 20; x < 300; x += 40) {
        CHECK(diff_from(img.pixel(x, 170), sky) > 0.3f);                                         // near water
        line = std::max(line, diff_from(mean_color(img, x, 91, 1), mean_color(img, x, 87, 1)));  // across the horizon
        CHECK(diff_from(img.pixel(x, 91), sky) < 0.35f);  // at the horizon the sea is about the sky's colour
    }
    CHECK(line < 0.3f);
    // the same sea seen with a far plane of 150 m ends there, not before: it is drawn out to what the camera sees (the near rows are the same)
    World near;
    add_sea_camera(near, 3.0f, 150.0f);
    add_sea(near, 10.0f, 0.5f);
    const Image shortSight = g.render(near);
    CHECK(diff_from(shortSight.pixel(160, 170), sky) > 0.3f);
    CHECK(diff_from(shortSight.pixel(160, 91), sky) < 0.35f);
}

TEST_CASE("water3d: more wind gives more foam, a calm sea gives none, and the same wind gives the same picture") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    auto foam_picture = [&](float wind, float whitecaps) {
        World w;
        add_top_camera(w);
        Entity sea = add_sea(w, wind, whitecaps);
        w.get<Water>(sea)->foamAmount = 1.0f;
        w.get<Water>(sea)->foamColor = Color{1, 1, 1, 1};
        w.get<Water>(sea)->deepColor = Color{0.02f, 0.1f, 0.2f, 1};
        w.get<Water>(sea)->shallowColor = Color{0.02f, 0.1f, 0.2f, 1};
        return g.render(w);
    };
    auto mean_luminance = [](const Image& img) {
        float sum = 0.0f;
        int n = 0;
        for (int y = 20; y < 160; y += 2)
            for (int x = 20; x < 300; x += 2) {
                sum += luminance(img.pixel(x, y));
                ++n;
            }
        return sum / float(n);
    };
    const float calm = mean_luminance(foam_picture(2.0f, 1.0f));
    const float calmNoCaps = mean_luminance(foam_picture(2.0f, 0.0f));
    const float breeze = mean_luminance(foam_picture(9.0f, 1.0f));
    const float gale = mean_luminance(foam_picture(16.0f, 1.0f));
    const float storm = mean_luminance(foam_picture(26.0f, 1.0f));
    const float stormNoCaps = mean_luminance(foam_picture(26.0f, 0.0f));
    CHECK(calm == doctest::Approx(calmNoCaps).epsilon(0.02));  // under 3 m/s whitecaps changes nothing
    CHECK(breeze > calm + 0.005f);
    CHECK(gale > breeze + 0.01f);
    CHECK(storm > gale + 0.01f);
    CHECK(storm > stormNoCaps + 0.05f);                        // whitecaps 0 gives no foam even at a gale
    CHECK(mean_luminance(foam_picture(16.0f, 1.0f)) == gale);  // deterministic
}

// ---- M109 W4b: the ocean's FFT detail ----

namespace {

// The mean over the box of the squared difference of the luminance of neighbouring pixels (along x and along y): the detail the eye finds in it.
float local_variance(const Image& img, int x0, int y0, int x1, int y1) {
    double sum = 0.0;
    int n = 0;
    for (int y = y0; y < y1; ++y)
        for (int x = x0; x < x1; ++x) {
            const float c = luminance(img.pixel(x, y));
            const float dx = c - luminance(img.pixel(x + 1, y)), dy = c - luminance(img.pixel(x, y + 1));
            sum += double(dx) * double(dx) + double(dy) * double(dy);
            n += 2;
        }
    return float(sum / double(n));
}

// A sea seen from 2 m over the water, wind 10 m/s, the surface rows of the lower third of the picture (5 to 20 m away).
Image fft_picture(Gfx& g, bool fftOff, double time = 3.0) {
    World w;
    add_sea_camera(w, 2.0f, 2000.0f);
    w.advance_clock(time);
    add_sea(w, 10.0f, 0.5f);
    RendererTestAccess::ocean_fft(g.renderer)->set_disabled(fftOff);
    const Image img = g.render(w);
    RendererTestAccess::ocean_fft(g.renderer)->set_disabled(false);
    return img;
}

}  // namespace

TEST_CASE("water3d fft: where the GPU has compute shaders the near sea has more fine detail, and the tile is made once "
          "a frame") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    OceanFft* fft = RendererTestAccess::ocean_fft(g.renderer);
    REQUIRE(fft != nullptr);
    const std::uint64_t before = fft->runs();
    const Image on = fft_picture(g, false);
    const Image off = fft_picture(g, true);
    if (!fft->available(*RendererTestAccess::gpu(g.renderer))) {
        // No compute shaders (GLES3, WebGL2, GL 4.1): the sea is the Gerstner sum alone, which the switch of the test gives too.
        MESSAGE("this backend has no compute shaders: ", fft->why());
        CHECK(fft->runs() == before);
        CHECK(count_diff(on, off, 0, 0, 320, 180, 0.0f) == 0);
        return;
    }
    CHECK(fft->runs() == before + 1);  // one tile for the frame with it on, none for the frame with it off
    CHECK(fft->size() ==
          ocean_fft_size(QualityLimits{}.waterDetail));  // the tier the renderer has (none was set: the default)
    const float vOn = local_variance(on, 20, 125, 300, 175), vOff = local_variance(off, 20, 125, 300, 175);
    CHECK(vOff > 0.0f);
    CHECK(vOn > 2.0f * vOff);  // measured ten times on Metal: the tile's normals and foam add detail under 1 m
    // the sky above the horizon is not touched
    CHECK(count_diff(on, off, 0, 0, 320, 80, 0.01f) == 0);
    // the same frame again gives the same picture, a later one moves the detail
    CHECK(count_diff(on, fft_picture(g, false), 0, 90, 320, 178, 0.005f) == 0);
    CHECK(count_diff(on, fft_picture(g, false, 3.4), 20, 125, 300, 175, 0.01f) > 200);
}

TEST_CASE(
    "water3d fft: a quality tier picks the size of the tile or none, and a frame without a tile is the sea as it was") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    OceanFft* fft = RendererTestAccess::ocean_fft(g.renderer);
    REQUIRE(fft != nullptr);
    if (!fft->available(*RendererTestAccess::gpu(g.renderer))) return;  // nothing to choose where there is no compute
    auto runs_at = [&](float detail) {
        QualityLimits q;
        q.waterDetail = detail;
        g.renderer.set_quality(q);
        const std::uint64_t before = fft->runs();
        fft_picture(g, false);
        return fft->runs() - before;
    };
    CHECK(runs_at(0.75f) == 1);
    CHECK(fft->size() == 128);
    CHECK(runs_at(0.6f) == 1);
    CHECK(fft->size() == 64);
    CHECK(runs_at(0.5f) == 0);  // the low tier: no tile
    CHECK(runs_at(1.0f) == 1);
    CHECK(fft->size() == ocean_fft_size(1.0f));
    g.renderer.set_quality(QualityLimits{});
    // no ocean in view: nothing is made
    World w;
    add_sea_camera(w, 2.0f, 2000.0f);
    const std::uint64_t before = fft->runs();
    g.render(w);
    CHECK(fft->runs() == before);
    // two oceans in one frame still cost one tile
    World two;
    add_sea_camera(two, 2.0f, 2000.0f);
    add_sea(two, 10.0f, 0.5f);
    add_sea(two, 6.0f, 0.5f);
    g.render(two);
    CHECK(fft->runs() == before + 1);
}

TEST_CASE("water3d: the ocean's patch is built once, and a camera that moves builds nothing") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    add_sea_camera(w, 3.0f, 2000.0f);
    add_sea(w, 10.0f, 0.5f);
    WaterRenderer* waters = RendererTestAccess::waters(g.renderer);
    REQUIRE(waters != nullptr);
    const std::uint64_t base = waters->ocean_patch_builds();
    g.render(w);
    const std::uint64_t built = waters->ocean_patch_builds();
    CHECK(built <= base + 1);  // an earlier test of this renderer may have built it already
    CHECK(built >= 1);
    CHECK(waters->ocean_nodes() > 4);
    CHECK(waters->bytes() > 0);
    const Entity cam = w.entities_with<Camera>().front();
    std::size_t nodes = 0;
    for (int i = 1; i <= 6; ++i) {
        w.get<Transform>(cam)->position = {0.9f * float(i), 3.0f + 0.2f * float(i), -0.7f * float(i)};
        g.render(w);
        nodes = std::max(nodes, waters->ocean_nodes());
    }
    CHECK(nodes > 4);
    CHECK(waters->ocean_patch_builds() == built);
    // far away from where it began, and high up: the same patch
    w.get<Transform>(cam)->position = {50000.0f, 200.0f, -30000.0f};
    g.render(w);
    CHECK(waters->ocean_patch_builds() == built);
}

TEST_CASE("water3d: Water.nearDetail draws finer patches near the camera and no sky shows between the levels") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    WaterRenderer* waters = RendererTestAccess::waters(g.renderer);
    REQUIRE(waters != nullptr);
    const Color magenta{1.0f, 0.0f, 1.0f, 1.0f};
    for (float height : {1.0f, 2.5f, 5.0f, 9.0f}) {
        World w;
        add_sea_camera(w, height, 2000.0f);
        const Entity cam = w.entities_with<Camera>().front();
        w.get<Transform>(cam)->rotation = {-45.0f, 0.0f, 0.0f};  // only water in sight
        w.settings().skyColor = magenta;
        w.settings().horizonColor = magenta;
        auto sky_at = [](const Image& img, int x, int y) {
            const Color c = img.pixel(x, y);
            return c.r > 0.9f && c.g < 0.1f && c.b > 0.9f;
        };
        REQUIRE(sky_at(g.render(w), 160, 90));  // without the sea, a hole reads as this
        const Entity sea = add_sea(w, 10.0f, 0.5f);
        w.get<Water>(sea)->reflection = 0.0f;  // the sea must not be the sky's colour itself
        g.render(w);
        const std::size_t plain = waters->ocean_nodes();
        w.get<Water>(sea)->nearDetail = 2;
        const Image img = g.render(w);
        INFO("camera " << height << " m up");
        CHECK(waters->ocean_nodes() > plain);
        int holes = 0;
        for (int y = 0; y < img.height; ++y)
            for (int x = 0; x < img.width; ++x) holes += sky_at(img, x, y) ? 1 : 0;
        CHECK(holes == 0);
    }
}

// ---- W2a: what the water does with what is under it ----

TEST_CASE("water3d depth: a shallow bottom shows through and is lighter than a deep one") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    float lum[2] = {0, 0};
    const float depths[2] = {0.5f, 12.0f};
    for (int k = 0; k < 2; ++k) {
        World w;
        add_top_camera(w);
        add_pool(w);
        add_bottom(w, -depths[k], Color{1, 1, 1, 1});
        const Image img = g.render(w);
        lum[k] = luminance(mean_color(img, 160, 90, 10));
        if (k == 0) CHECK(g.renderer.stats().transmissionCopies >= 1);  // the picture behind the water is asked for
    }
    CHECK(lum[0] > lum[1] + 0.12f);
    CHECK(lum[1] < 0.35f);  // a deep lake is dark
}

TEST_CASE(
    "water3d depth: the refraction moves the bottom with the slope of the waves, and zero leaves it where it is") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    auto render = [&](float refraction) {
        World w;
        add_top_camera(w);
        Entity lake = add_pool(w);
        auto* water = w.get<Water>(lake);
        water->waveHeight = 3.0f;
        water->waveLength = 8.0f;
        water->refraction = refraction;
        add_bottom(w, -2.0f, Color{1, 1, 1, 1});
        add_bottom(w, -1.99f, Color{0, 0, 0, 1}, 0.0f,
                   150.0f);  // the right half of the bottom is black: an edge along x = 0
        w.advance_clock(1.0);
        return g.render(w);
    };
    const Image straight = render(0.0f);
    CHECK(g.renderer.stats().transmissionCopies >= 1);  // the absorption alone asks for the picture behind
    const Image bent = render(1.0f);
    CHECK(g.renderer.stats().transmissionCopies >= 1);
    // The edge sits at pixel 160. With refraction 0 it is a straight line; with 1 it wanders, so the pictures differ along it.
    CHECK(count_diff(straight, bent, 140, 30, 180, 150) > 40);
    // Far from the edge the bottom is one colour and the displacement changes nothing.
    CHECK(count_diff(straight, bent, 110, 30, 130, 150) < 40);
    CHECK(count_diff(straight, bent, 190, 30, 210, 150) < 40);
    // The picture is the same every time.
    CHECK(count_diff(bent, render(1.0f), 100, 20, 220, 160, 0.005f) == 0);
}

TEST_CASE("water3d depth: foam on the shore band and none in the middle, and no band at width 0") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    auto render = [&](float width) {
        World w;
        add_top_camera(w);
        Entity lake = add_pool(w);
        w.get<Water>(lake)->shoreFoamWidth = width;
        add_bottom(w, -6.0f, Color{0, 0, 0, 1});
        add_bottom(w, -0.1f, Color{0, 0, 0, 1}, 10.0f, 40.0f);  // a shelf 10 cm under the surface
        return g.render(w);
    };
    const Image none = render(0.0f);
    const Image foam = render(1.5f);
    // On the shelf (x 12..28 m is pixels 178..202) the band is white; over the deep part it is not there.
    const float shelfNone = luminance(mean_color(none, 190, 90, 8));
    const float shelfFoam = luminance(mean_color(foam, 190, 90, 8));
    CHECK(shelfFoam > shelfNone + 0.25f);
    const float deepNone = luminance(mean_color(none, 120, 90, 8));
    const float deepFoam = luminance(mean_color(foam, 120, 90, 8));
    CHECK(std::fabs(deepFoam - deepNone) < 0.02f);
    CHECK(count_diff(none, foam, 100, 20, 140, 160) == 0);
}

TEST_CASE("water3d depth: the caustics light the bottom, follow the sun and change nothing without it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    auto render = [&](float caustics, float sun) {
        World w;
        add_top_camera(w);
        Entity lake = add_pool(w);
        w.get<Water>(lake)->caustics = caustics;
        w.get<Water>(lake)->waveHeight = 0.4f;
        add_bottom(w, -1.5f, Color{0.5f, 0.5f, 0.5f, 1});
        for (Entity l : w.entities_with<Light>()) w.get<Light>(l)->intensity = sun;
        w.advance_clock(2.0);
        return g.render(w);
    };
    const Image off = render(0.0f, 1.5f);
    const Image on = render(1.0f, 1.5f);
    CHECK(count_diff(off, on, 110, 40, 210, 140, 0.03f) > 1000);
    CHECK(luminance(mean_color(on, 160, 90, 20)) > luminance(mean_color(off, 160, 90, 20)) + 0.01f);
    // Without the sun there is nothing to focus.
    CHECK(count_diff(render(0.0f, 0.0f), render(1.0f, 0.0f), 110, 40, 210, 140, 0.01f) == 0);
}

TEST_CASE("water3d depth: without the depth the water draws as before and the effects do not run") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    auto render = [&](float refraction, float caustics, float shore, Vec3 absorption) {
        World w;
        add_top_camera(w);
        Entity lake = add_pool(w);
        auto* water = w.get<Water>(lake);
        water->refraction = refraction;
        water->caustics = caustics;
        water->shoreFoamWidth = shore;
        water->absorption = absorption;
        add_bottom(w, -3.0f, Color{1, 1, 1, 1});
        return g.render(w);
    };
    QualityLimits noDepth;
    noDepth.waterDepth = false;
    g.renderer.set_quality(noDepth);
    const Image a = render(0.0f, 0.0f, 0.0f, {0.4f, 0.08f, 0.04f});
    CHECK(g.renderer.stats().transmissionCopies == 0);
    const Image b = render(1.0f, 1.0f, 2.0f, {3.0f, 3.0f, 3.0f});
    CHECK(g.renderer.stats().transmissionCopies == 0);
    CHECK(count_diff(a, b, 0, 0, 320, 180, 0.002f) == 0);
    // It is still water: over the bottom the picture is not the bottom's.
    World bare;
    add_top_camera(bare);
    add_bottom(bare, -3.0f, Color{1, 1, 1, 1});
    const Image ground = g.render(bare);
    CHECK(diff_from(a.pixel(160, 90), ground.pixel(160, 90)) > 0.05f);
    CHECK(diff_from(a.pixel(160, 90), ground.pixel(160, 90)) < 0.9f);
    // With the depth the same lake looks different: it knows how deep it is.
    g.renderer.set_quality(QualityLimits{});
    const Image c = render(0.0f, 0.0f, 0.0f, {0.4f, 0.08f, 0.04f});
    CHECK(count_diff(a, c, 120, 50, 200, 130, 0.03f) > 1000);
}

// ---- W2b: reflections in the surface ----

namespace {

// A perspective camera 3 m over a calm lake looking a little down along -z (the camera's forward), with a white unlit tower floating 0.5 m over the water 6 m past the origin.
// The tower's mirror image is under it in the picture (about columns 145..175, rows 95..145 of the 320 x 180 frame); the sky is red.
void add_tower_scene(World& w, float reflection) {
    Entity cam = make(w, "cam", {0, 3, 16});
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 60.0f;
    c.farPlane = 300.0f;
    w.get<Transform>(cam)->rotation = {-8, 0, 0};
    Entity sun = make(w, "sun", {0, 50, 0});
    w.get<Transform>(sun)->rotation = {-60, 30, 0};
    auto& l = w.add<Light>(sun);
    l.type = LightType::Directional;
    l.intensity = 1.0f;
    l.castShadows = false;
    w.settings().skyColor = Color{0.9f, 0.1f, 0.1f, 1};
    w.settings().horizonColor = Color{0.9f, 0.1f, 0.1f, 1};
    w.settings().ambientLight = Color{0.4f, 0.4f, 0.4f, 1};
    Entity lake = add_plane(w, 240.0f);
    auto* water = w.get<Water>(lake);
    water->waveHeight = 0.02f;
    water->foamAmount = 0.0f;
    water->shoreFoamWidth = 0.0f;
    water->caustics = 0.0f;
    water->reflection = reflection;
    add_bottom(w, -8.0f, Color{0.1f, 0.1f, 0.1f, 1});
    Entity tower = make(w, "tower", {0, 4.0f, -6});
    w.get<Transform>(tower)->scale = {3, 7, 3};
    auto& m = w.add<MeshRenderer>(tower);
    m.mesh = "cube";
    m.color = Color{1, 1, 1, 1};
    m.unlit = true;
    m.castShadows = false;
}

}  // namespace

TEST_CASE("water3d reflections: a bright tower is mirrored in the surface, and reflection 0 shows none") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.set_quality(QualityLimits{});
    auto render = [&](float reflection, bool ssr) {
        QualityLimits q;
        q.ssr = ssr;
        g.renderer.set_quality(q);
        World w;
        add_tower_scene(w, reflection);
        return g.render(w);
    };
    const Image on = render(1.0f, true);
    const float mirrored = luminance(mean_color(on, 160, 118, 6));
    const Image flat = render(0.0f, true);
    const Image env = render(1.0f, false);  // the same lake without the walk: the sky and the probes only
    CHECK(mirrored > luminance(mean_color(flat, 160, 118, 6)) + 0.05f);
    CHECK(mirrored > luminance(mean_color(env, 160, 118, 6)) + 0.05f);
    // The tower itself is the same in the three pictures, and so is the water far from its image.
    CHECK(diff_from(on.pixel(160, 40), env.pixel(160, 40)) < 0.01f);
    CHECK(count_diff(on, env, 20, 100, 90, 160, 0.03f) < 100);
    // The same scene is the same picture.
    CHECK(count_diff(on, render(1.0f, true), 0, 0, 320, 180, 0.005f) == 0);
    g.renderer.set_quality(QualityLimits{});
}

TEST_CASE(
    "water3d reflections: the quality's ssr and the depth switch the walk off, the surface keeps drawing the sky") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    auto render = [&](const QualityLimits& q, float absorption, float refraction) {
        g.renderer.set_quality(q);
        World w;
        add_tower_scene(w, 1.0f);
        auto* water = w.get<Water>(w.entities_with<Water>().front());
        water->absorption = Vec3{absorption, absorption, absorption};
        water->refraction = refraction;
        return g.render(w);
    };
    QualityLimits noSsr;
    noSsr.ssr = false;
    QualityLimits noDepth;
    noDepth.waterDepth = false;
    QualityLimits few;
    few.ssrSteps = 12;
    // With absorption, refraction and caustics at 0 only the mirror asks for the picture behind the water, and only with the walk on.
    render(noSsr, 0.0f, 0.0f);
    CHECK(g.renderer.stats().transmissionCopies == 0);
    const Image sky = render(noDepth, 0.0f, 0.0f);
    CHECK(g.renderer.stats().transmissionCopies == 0);
    render(QualityLimits{}, 0.0f, 0.0f);
    CHECK(g.renderer.stats().transmissionCopies >= 1);
    // No depth at all: the plain blended look, which still draws (the picture over the lake is not the background of the same frame without it).
    World bare;
    add_tower_scene(bare, 1.0f);
    bare.destroy_immediate(bare.entities_with<Water>().front());
    const Image ground = g.render(bare);
    CHECK(count_diff(sky, ground, 20, 100, 300, 170, 0.03f) > 2000);
    // The walk finds the tower's image with the full steps and with few of them; without it (the preset's ssr off) the same lake shows no tower.
    const Image none = render(noSsr, 0.4f, 0.6f);
    const Image fewSteps = render(few, 0.4f, 0.6f);
    const Image full = render(QualityLimits{}, 0.4f, 0.6f);
    const float lNone = luminance(mean_color(none, 160, 118, 6));
    CHECK(luminance(mean_color(fewSteps, 160, 118, 6)) > lNone + 0.04f);
    CHECK(luminance(mean_color(full, 160, 118, 6)) > lNone + 0.04f);
    g.renderer.set_quality(QualityLimits{});
}

TEST_CASE("water3d reflections: where the walk finds nothing the surface shows the reflection probe, then the sky") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    QualityLimits noSsr;
    noSsr.ssr = false;
    g.renderer.set_quality(noSsr);
    auto render = [&](bool probe) {
        World w;
        add_tower_scene(w, 1.0f);
        if (probe) {
            Entity e = make(w, "probe", {0, 20, 0});
            auto& rp = w.add<ReflectionProbe>(e);
            rp.mode = ProbeMode::Realtime;
            rp.update = ProbeUpdate::EveryFrame;
            rp.resolution = 64;
            rp.boxSize = {400, 100, 400};
            rp.boxProjection = false;
            rp.clear = ProbeClear::Color;
            rp.clearColor = Color{0.0f, 1.0f, 0.0f, 1};
        }
        Image img = g.render(w);
        for (int k = 0; k < 3; ++k) img = g.render(w);  // the probe's capture takes a frame or two
        return img;
    };
    const Image sky = render(false);
    const Image probe = render(true);
    // Far from the tower's image the mirror shows what the lighting reflects: the sky's red, or the probe's green where one reaches the draw.
    const Color s = mean_color(sky, 40, 110, 8), p = mean_color(probe, 40, 110, 8);
    CHECK(s.r > s.g + 0.05f);
    CHECK(p.g > s.g + 0.1f);
    g.renderer.set_quality(QualityLimits{});
}

// ---- W2e: the mirror traced with rays ----

namespace {

// A camera 2 m over a calm lake looking 20 degrees down along -z (the picture spans 10 degrees over the horizon to 50 under it), under a green
// unlit slab 12 m up and 36 to 54 m ahead: it is over the top of the picture (more than 10 degrees up), so the screen-space walk cannot find it,
// and its mirror image is in the middle of the picture (about rows 75..93 of the 320 x 180 frame). The sky is red.
void add_slab_scene(World& w) {
    Entity cam = make(w, "cam", {0, 2, 16});
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 60.0f;
    c.farPlane = 300.0f;
    w.get<Transform>(cam)->rotation = {-20, 0, 0};
    Entity sun = make(w, "sun", {0, 50, 0});
    w.get<Transform>(sun)->rotation = {-60, 30, 0};
    auto& l = w.add<Light>(sun);
    l.type = LightType::Directional;
    l.intensity = 1.0f;
    l.castShadows = false;
    w.settings().skyColor = Color{0.9f, 0.1f, 0.1f, 1};
    w.settings().horizonColor = Color{0.9f, 0.1f, 0.1f, 1};
    w.settings().ambientLight = Color{0.4f, 0.4f, 0.4f, 1};
    Entity lake = add_plane(w, 240.0f);
    auto* water = w.get<Water>(lake);
    water->waveHeight = 0.02f;
    water->foamAmount = 0.0f;
    water->shoreFoamWidth = 0.0f;
    water->caustics = 0.0f;
    water->reflection = 1.0f;
    add_bottom(w, -8.0f, Color{0.1f, 0.1f, 0.1f, 1});
    Entity slab = make(w, "slab", {0, 12.0f, -29.0f});
    w.get<Transform>(slab)->scale = {60, 1, 18};
    auto& m = w.add<MeshRenderer>(slab);
    m.mesh = "cube";
    m.color = Color{0, 1, 0, 1};
    m.unlit = true;
    m.castShadows = false;
}

}  // namespace

TEST_CASE("water3d rt reflections: a slab over the top of the picture is in the mirror with ray traced reflections, "
          "not without, and turning them off gives the same picture back") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    g.renderer.set_quality(QualityLimits{});
    g.renderer.set_ray_tracing(RayTracingSettings{});
    World w;
    add_slab_scene(w);
    Image off;
    for (int i = 0; i < 3; ++i) off = g.render(w);
    const Color plain = mean_color(off, 160, 84, 5);
    INFO("without rays: " << plain.r << " " << plain.g << " " << plain.b);
    // The slab is not in the picture, so the walk has nothing green to find: the mirror shows the red sky.
    CHECK(off.pixel(160, 10).g < 0.3f);
    CHECK(plain.g < plain.r);

    RayTracingSettings s;
    s.enabled = true;
    s.shadows = RtShadows::Off;
    s.reflections = true;
    g.renderer.set_ray_tracing(s);
    Image on;
    for (int i = 0; i < 12; ++i) on = g.render(w);  // the BLASes and the TLAS take a frame or two
    const RtScene* scene = RendererTestAccess::rt_scene(g.renderer);
    if (!scene || !scene->active()) {
        MESSAGE("this device does not trace rays: the picture is not checked (the RecordingDevice cases of "
                "rt_effect_tests.cpp cover the frame)");
        g.renderer.set_ray_tracing(RayTracingSettings{});
        return;
    }
    CHECK(RendererTestAccess::waters(g.renderer)->prepass_built());
    INFO("rt effect failure: " << RendererTestAccess::rt_effect_failure(g.renderer));
    const Color traced = mean_color(on, 160, 84, 5);
    INFO("with rays: " << traced.r << " " << traced.g << " " << traced.b);
    CHECK(traced.g > plain.g + 0.05f);  // the slab's green is in the mirror
    // The sky over the lake is the same picture.
    CHECK(diff_from(on.pixel(160, 10), off.pixel(160, 10)) < 0.01f);

    // Off again: the first picture, bit for bit.
    g.renderer.set_ray_tracing(RayTracingSettings{});
    Image back;
    for (int i = 0; i < 3; ++i) back = g.render(w);
    CHECK(back.rgba == off.rgba);
}

// ---- M109 W6: the checks of the second polish round ----

namespace {

// The declarations of float, vector and matrix type in a GLSL ES 3.00 source that have no `highp` before them (as in light_atlas_tests.cpp).
std::vector<std::string> water_unqualified_floats(const std::string& src) {
    std::vector<std::string> bad;
    static const char* const kTypes[] = {"float", "vec2", "vec3", "vec4", "mat2", "mat3", "mat4"};
    auto is_word = [](char c) { return std::isalnum(static_cast<unsigned char>(c)) || c == '_'; };
    for (const char* type : kTypes) {
        const std::string t = type;
        for (std::size_t at = src.find(t); at != std::string::npos; at = src.find(t, at + 1)) {
            if (at > 0 && is_word(src[at - 1])) continue;
            const std::size_t nl = src.rfind('\n', at);
            const std::size_t lineStart = nl == std::string::npos ? 0 : nl + 1;
            if (src.compare(lineStart, 9, "precision") == 0) continue;
            if (src.compare(lineStart, 13, "const float _") == 0)
                continue;  // a literal table (spirv-cross), not a variable
            std::size_t after = at + t.size();
            if (after < src.size() && is_word(src[after])) continue;
            while (after < src.size() && src[after] == ' ') ++after;
            if (after < src.size() && src[after] == '(') continue;  // a constructor
            std::size_t before = at;
            while (before > 0 && src[before - 1] == ' ') --before;
            if (!(before >= 5 && src.compare(before - 5, 5, "highp") == 0)) bad.push_back(src.substr(lineStart, 80));
        }
    }
    return bad;
}

}  // namespace

TEST_CASE("water3d: the GLSL ES 3.00 programs keep every float highp, the prepass shades with the waves and the "
          "ripples, and the "
          "fragment stage stays inside 16 texture-sampler pairs") {
    // The wave phases, the world positions and the FFT's tile coordinates are far over what an fp16 value holds. sokol-shdc qualifies every
    // declaration of the GLES3 / WebGL2 source highp; this reads the generated text so a change of the tool or a `mediump` in the shader shows.
    for (const char* program : {"water3d_vs", "water3d_fs", "water3d_shadow_vs", "water3d_shadow_fs",
                                "water3d_prepass_vs", "water3d_prepass_fs"}) {
        CAPTURE(program);
        const std::string src = glsl_source_from_header("water3d.glsl.h", std::string(program) + "_source_glsl300es");
        REQUIRE(!src.empty());
        // A vertex shader has no default precision statement (its floats are highp); a fragment shader's default is mediump, and every
        // declaration of it carries its own highp, so the only `mediump` allowed is that default line.
        const bool fragment = std::string(program).ends_with("_fs");
        const std::string defaultLine = "precision mediump float;";
        std::string body = src;
        if (fragment) {
            const std::size_t d = body.find(defaultLine);
            REQUIRE(d != std::string::npos);
            body.erase(d, defaultLine.size());
        } else {
            CHECK(src.find("precision mediump") == std::string::npos);
        }
        CHECK(body.find("mediump") == std::string::npos);
        CHECK(body.find("lowp") == std::string::npos);
        if (!fragment) continue;
        const std::vector<std::string> bad = water_unqualified_floats(body);
        for (const std::string& l : bad) MESSAGE("not highp: " << l);
        CHECK(bad.empty());
    }
    // The prepass writes the normal of the SURFACE (waves and ripples), not the flat one: the water's own surface() runs in it.
    const std::string prepass = glsl_source_from_header("water3d.glsl.h", "water3d_prepass_fs_source_glsl300es");
    REQUIRE(!prepass.empty());
    CHECK(prepass.find("fa_ripple_normal") != std::string::npos);
    CHECK(prepass.find("fa_water_normal") != std::string::npos);
    // GLES 3 guarantees 16 texture units in the fragment stage; a combined sampler of that source is one of them.
    const std::string fs = glsl_source_from_header("water3d.glsl.h", "water3d_fs_source_glsl300es");
    REQUIRE(!fs.empty());
    int pairs = 0;
    std::size_t at = 0;
    while ((at = fs.find("uniform ", at)) != std::string::npos) {
        const std::size_t end = fs.find('\n', at);
        const std::string line = fs.substr(at, end == std::string::npos ? std::string::npos : end - at);
        if (line.find("sampler") != std::string::npos) ++pairs;
        at += 8;
    }
    CAPTURE(pairs);
    CHECK(pairs > 0);
    CHECK(pairs <= 16);
}

TEST_CASE("water3d: a Water on a box looks like a plane of the same footprint (the bottom of the box is not drawn)") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    auto lake = [&](const char* mesh) {
        World w;
        add_top_camera(w);
        Entity e = make(w, "pool", {0, 0, 0});
        w.get<Transform>(e)->scale = {20.0f, 1.0f, 20.0f};
        auto& water = w.add<Water>(e);
        water.shape = WaterShape::Mesh;
        water.mesh = mesh;
        return g.render(w);
    };
    const Image plane = lake("plane"), box = lake("cube");
    const Color sky = plane.pixel(300, 20);
    CHECK(diff_from(mean_color(plane, 160, 90, 4), sky) > 0.15f);
    CHECK(diff_from(mean_color(plane, 160, 90, 4), mean_color(box, 160, 90, 4)) < 0.04f);
    CHECK(diff_from(mean_color(plane, 160 + 20, 90 + 10, 4), mean_color(box, 160 + 20, 90 + 10, 4)) < 0.04f);
    CHECK(diff_from(box.pixel(300, 20), sky) < 0.02f);  // and nothing outside the footprint
}

TEST_CASE("water3d: seen from 200 m the ocean melts into the sky at the far plane with no hard edge") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    // The camera looks 11.5 degrees down: the middle ray meets the water 1000 m along the axis, the far plane of the camera, so the middle row
    // of the picture is where the water is cut. The haze goes by the depth along the axis (not by the distance to the eye), so it is complete there.
    World w;
    add_sea_camera(w, 200.0f, 1000.0f);
    w.get<Transform>(w.entities_with<Camera>().front())->rotation = {-11.5f, 0, 0};
    const Color sky = g.render(w).pixel(160, 20);
    add_sea(w, 10.0f, 0.5f);
    const Image img = g.render(w);
    for (int x : {20, 160, 300}) {
        CAPTURE(x);
        CHECK(diff_from(img.pixel(x, 20), sky) < 0.02f);   // the sky above
        CHECK(diff_from(img.pixel(x, 170), sky) > 0.15f);  // the water near
        // the rows on both sides of the cut: the last of the water is the sky's colour
        CHECK(diff_from(mean_color(img, x, 93, 1), sky) < 0.12f);
        CHECK(diff_from(mean_color(img, x, 93, 1), mean_color(img, x, 87, 1)) < 0.12f);
    }
}

TEST_CASE("water3d fft: the tile is freed when the tier asks for none and after a while with no ocean in view") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    OceanFft* fft = RendererTestAccess::ocean_fft(g.renderer);
    REQUIRE(fft != nullptr);
    Gpu& gpu = *RendererTestAccess::gpu(g.renderer);
    if (!fft->available(gpu)) return;
    fft_picture(g, false);
    REQUIRE(fft->size() > 0);
    // frames that ask for it keep it, however many; frames that do not keep it for a while
    for (int i = 0; i < 3 * OceanFft::kIdleFrames; ++i) fft->end_frame(gpu, true, true);
    CHECK(fft->size() > 0);
    for (int i = 0; i < OceanFft::kIdleFrames - 1; ++i) fft->end_frame(gpu, false, true);
    CHECK(fft->size() > 0);
    fft->end_frame(gpu, false, true);
    CHECK(fft->size() == 0);
    // the next ocean makes it again
    const std::uint64_t before = fft->runs();
    fft_picture(g, false);
    CHECK(fft->runs() == before + 1);
    CHECK(fft->size() > 0);
    // a tier that wants no tile frees it at once
    fft->end_frame(gpu, false, false);
    CHECK(fft->size() == 0);
}
