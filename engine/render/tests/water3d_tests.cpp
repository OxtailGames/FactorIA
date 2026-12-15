// M109 W1 on a GPU: the 3D water surface (renderer_water.h, shaders/water3d.glsl) drawn by the mesh pipeline, and the CPU parts of the draw
// (the grid plan of a quality tier, the anchored wave pack). The waves themselves are tested with the CPU model in
// ../../scene/tests/test_water.cpp. Pixel checks compare a spot on the water with the background of the same frame, which holds on llvmpipe
// and WARP as well as on a real GPU.
#include "test_util.h"

#include <algorithm>
#include <cmath>
#include <numbers>

#include "fa/scene/spline.h"
#include "fa/scene/water.h"
#include "render_internal.h"
#include "renderer_water.h"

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
    const WaterGridPlan lo = plan_water_grid(100.0f, 100.0f, 12.0f, 0.5f), hi = plan_water_grid(100.0f, 100.0f, 12.0f, 1.0f);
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
    CHECK(plan_water_ribbon(100.0f, 10.0f, 12.0f, 1.0f).segments > plan_water_ribbon(100.0f, 10.0f, 12.0f, 0.5f).segments);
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
        const double world = k * (double(w.direction.x) * px + double(w.direction.y) * pz) - double(w.speed) * k * t + double(w.phase);
        const double shifted = k * (double(w.direction.x) * (px - ax) + double(w.direction.y) * (pz - az)) -
                               double(w.speed) * k * t + double(far[std::size_t(4 * (2 + 2 * i) + 2)]);
        double d = std::fmod(world - shifted, 2.0 * std::numbers::pi);
        if (d > std::numbers::pi) d -= 2.0 * std::numbers::pi;
        if (d < -std::numbers::pi) d += 2.0 * std::numbers::pi;
        CHECK(std::fabs(d) < 1e-3);
        // only the phase moved
        for (int c : {0, 1, 2, 3}) CHECK(far[std::size_t(4 * (1 + 2 * i) + c)] == plain[std::size_t(4 * (1 + 2 * i) + c)]);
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

TEST_CASE("water3d: a Water of shape ocean draws nothing yet, and the other shapes beside it still do") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    add_top_camera(w);
    const Color sky = g.render(w).pixel(160, 90);
    Entity sea = make(w, "sea", {0, 0, 0});
    w.add<Water>(sea).shape = WaterShape::Ocean;
    CHECK(diff_from(g.render(w).pixel(160, 90), sky) < 0.02f);
    add_plane(w, 20.0f, {0, 0, 0});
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
    sp.points = Json::parse(R"([{"position":[-40,0,0],"width":10},{"position":[0,0,0],"width":10},{"position":[40,0,0],"width":10}])");
    Entity e = make(w, "water", {0, 0, 0});
    auto& water = w.add<Water>(e);
    water.shape = WaterShape::Spline;
    water.spline = path;
    const Image img = g.render(w);
    CHECK(diff_from(img.pixel(160, 90), sky) > 0.15f);        // on the curve
    CHECK(diff_from(img.pixel(160 - 45, 90), sky) > 0.15f);   // 30 m along it
    CHECK(diff_from(img.pixel(160 + 45, 90), sky) > 0.15f);
    CHECK(diff_from(img.pixel(160, 90 + 6), sky) > 0.15f);    // 4 m to the side: inside the 5 m half width
    CHECK(diff_from(img.pixel(160, 90 + 13), sky) < 0.02f);   // 9 m to the side: outside
    CHECK(diff_from(img.pixel(160 + 75, 90), sky) < 0.02f);   // 50 m along it: past the end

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
