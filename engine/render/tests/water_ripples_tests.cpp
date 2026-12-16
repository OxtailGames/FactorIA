// M109 W2d: the ripples bodies leave on the water (src/water_ripples.h, shaders/water_ripples.glsl). The first cases are CPU only (the field of
// waves and the sources that feed it); the last ones draw on a GPU and compare the water with and without a body that fell in. The zones are wide
// and the tolerances loose: they hold on llvmpipe and WARP as well as on a real GPU.
#include "test_util.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <fstream>
#include <sstream>
#include <vector>

#include "fa/scene/components.h"
#include "fa/scene/water.h"
#include "render_internal.h"
#include "renderer_test_access.h"
#include "renderer_water.h"
#include "water_ripples.h"

using namespace fa;
using namespace fa::test;
using namespace fa::render;

namespace {

// The distance from (0, 0) of the cell with the highest |height| (absolute metres).
float ring_radius(const WaterRippleField& f) {
    float best = 0.0f, at = 0.0f;
    for (int iz = -60; iz <= 60; ++iz)
        for (int ix = -60; ix <= 60; ++ix) {
            const double x = (double(ix) + 0.5) * double(kRippleCellSize),
                         z = (double(iz) + 0.5) * double(kRippleCellSize);
            const float h = std::fabs(f.height_at(x, z));
            if (h > best + 1e-9f) {
                best = h;
                at = float(std::sqrt(x * x + z * z));
            }
        }
    return at;
}

WaterRippleField drop_field() {
    WaterRippleField f;
    f.follow(0.0, 0.0);
    REQUIRE(f.splash(0.1, 0.1, 0.5f, 0.02f));
    return f;
}

Entity add_calm_lake(World& w, float size = 80.0f) {
    Entity e = make(w, "lake", {0, 0, 0});
    auto& water = w.add<Water>(e);
    water.shape = WaterShape::Plane;
    water.size = {size, size};
    water.waveHeight = 0.0f;
    return e;
}

Entity add_ball(World& w, Vec3 pos, float radius = 0.5f) {
    Entity e = make(w, "ball", pos);
    auto& rb = w.add<RigidBody3D>(e);
    rb.type = BodyType::Dynamic;
    auto& col = w.add<Collider3D>(e);
    col.shape = ColliderShape3D::Sphere;
    col.radius = radius;
    return e;
}

}  // namespace

TEST_CASE("water ripples: a drop spreads out as a ring, loses height and the field falls asleep") {
    WaterRippleField f = drop_field();
    CHECK(f.active());
    CHECK(f.height_at(0.1, 0.1) == 0.0f);  // a push changes the velocity: the height follows
    f.run_to(0.0);                         // the first call only sets the clock
    double t = 0.0;
    auto advance = [&](int steps) {
        for (int i = 0; i < steps; ++i) {
            t += kRippleStep;
            f.run_to(t);
        }
    };
    advance(3);
    CHECK(f.height_at(0.1, 0.1) > 0.0f);
    advance(17);
    const float r20 = ring_radius(f), peak20 = f.max_height();
    advance(40);
    const float r60 = ring_radius(f), peak60 = f.max_height();
    CHECK(r60 > r20 + 1.0f);  // the ring went outward (3 m/s: about 2 m in 40 steps)
    CHECK(peak60 < peak20);   // and it is lower
    CHECK(peak60 > 0.0f);
    // Radially symmetric: the same height one cell either side of the middle (the grid's own symmetry, within the float noise)
    CHECK(std::fabs(f.height_at(0.1 + 1.0, 0.1) - f.height_at(0.1 - 1.0, 0.1)) < 0.2f * peak60 + 1e-6f);
    advance(60 * 40);  // 40 s later
    CHECK_FALSE(f.active());
    CHECK(f.max_height() == 0.0f);
    std::vector<float> texels;
    f.pack(texels);
    CHECK(texels.size() == std::size_t(kRippleCells) * kRippleCells * 4);
    CHECK(*std::max_element(texels.begin(), texels.end()) == 0.0f);
    CHECK(*std::min_element(texels.begin(), texels.end()) == 0.0f);
}

TEST_CASE("water ripples: the same drops and the same clock give the same field bit for bit") {
    auto run = [] {
        WaterRippleField f;
        f.follow(5.0, -3.0);
        f.run_to(1.0);
        f.splash(4.0, -2.0, 0.6f, 0.03f);
        f.splash(7.5, -4.5, 0.4f, -0.02f);
        double t = 1.0;
        for (int i = 0; i < 90; ++i) {
            t += 1.0 / 60.0;
            f.run_to(t);
        }
        std::vector<float> texels;
        f.pack(texels);
        return texels;
    };
    const std::vector<float> a = run(), b = run();
    REQUIRE(a.size() == b.size());
    CHECK(std::memcmp(a.data(), b.data(), a.size() * sizeof(float)) == 0);
    CHECK(*std::max_element(a.begin(), a.end()) > 0.0f);
}

TEST_CASE("water ripples: the region sits on the grid and the waves stay where they are when the camera moves") {
    WaterRippleField f;
    f.follow(1.3, -0.7);
    const double snap = double(kRippleSnapCells) * double(kRippleCellSize);
    CHECK(std::fmod(std::fabs(f.origin_x()), snap) == doctest::Approx(0.0).epsilon(1e-9));
    CHECK(std::fmod(std::fabs(f.origin_z()), snap) == doctest::Approx(0.0).epsilon(1e-9));
    f.run_to(0.0);
    f.splash(2.3, 1.1, 0.6f, 0.03f);
    double t = 0.0;
    for (int i = 0; i < 12; ++i) f.run_to(t += kRippleStep);
    const float before = f.height_at(2.3, 1.1);
    CHECK(before > 0.0f);
    // A small move leaves the region where it is (no swimming), a big one moves it by whole snaps and keeps the wave at its place.
    const double ox = f.origin_x();
    f.follow(1.8, -0.4);
    CHECK(f.origin_x() == ox);
    f.follow(8.0, 1.0);
    CHECK(f.origin_x() != ox);
    CHECK(std::fmod(std::fabs(f.origin_x()), snap) == doctest::Approx(0.0).epsilon(1e-9));
    CHECK(f.height_at(2.3, 1.1) == before);
    // A jump farther than the region drops everything.
    f.follow(500.0, 0.0);
    CHECK(f.max_height() == 0.0f);
    CHECK_FALSE(f.active());
}

TEST_CASE(
    "water ripples: a long pause makes at most kRippleMaxSteps steps and a clock that went back clears the field") {
    WaterRippleField f;
    f.follow(0.0, 0.0);
    f.run_to(10.0);
    f.splash(0.0, 0.0, 0.5f, 0.02f);
    CHECK(f.run_to(10.0 + 5.0) == kRippleMaxSteps);
    f.splash(0.0, 0.0, 0.5f, 0.02f);
    CHECK(f.active());
    CHECK(f.run_to(2.0) == 0);  // a scene was loaded
    CHECK_FALSE(f.active());
    CHECK(f.max_height() == 0.0f);
}

TEST_CASE("water ripples: the push of a body grows with its speed and is bounded") {
    CHECK(ripple_splash_amount(0.0f, 0.0f, false) == 0.0f);
    CHECK(ripple_splash_amount(-2.0f, 0.0f, false) < ripple_splash_amount(-8.0f, 0.0f, false));
    CHECK(ripple_splash_amount(-8.0f, 0.0f, true) < ripple_splash_amount(-8.0f, 0.0f, false));
    CHECK(ripple_splash_amount(-1e6f, 1e6f, false) <= kRippleMaxSplash);
    CHECK(ripple_wake_amount(0.0f, 0.0f, 1.0 / 60.0) == 0.0f);
    CHECK(ripple_wake_amount(2.0f, 0.0f, 1.0 / 60.0) < ripple_wake_amount(6.0f, 0.0f, 1.0 / 60.0));
    CHECK(ripple_wake_amount(1e6f, 1e6f, 100.0) <= kRippleMaxSplash);
    CHECK(ripple_splash_amount(NAN, 0.0f, false) == 0.0f);
}

TEST_CASE("water ripples: a body that falls into the water, moves through it and leaves it makes waves where it is") {
    World w;
    add_calm_lake(w);
    Entity ball = add_ball(w, {3, 3, 2});
    WaterCache cache;
    WaterRippleField f;
    WaterRippleSources src;
    f.follow(0.0, 0.0);
    double t = 0.0;
    auto frame = [&](Vec3 p) {
        w.advance_clock(1.0 / 60.0);
        t = w.time();
        w.get<Transform>(ball)->position = p;
        const int made = src.emit(w, cache, f, t);
        f.run_to(t);
        return made;
    };
    // In the air: nothing.
    CHECK(frame({3, 3, 2}) == 0);
    CHECK(frame({3, 2.5f, 2}) == 0);
    CHECK_FALSE(f.active());
    // It reaches the surface at 8 m/s: a splash around it.
    CHECK(frame({3, 0.4f, 2}) >= 1);
    CHECK(f.active());
    for (int i = 0; i < 20; ++i) frame({3, 0.4f, 2});
    const float near =
        std::fabs(f.height_at(3.0, 2.0)) + std::fabs(f.height_at(3.5, 2.0)) + std::fabs(f.height_at(2.5, 2.0));
    CHECK(near > 1e-4f);
    CHECK(std::fabs(f.height_at(-10.0, -10.0)) == 0.0f);
    CHECK(f.max_height() > 1e-3f);
    // Resting in the surface it makes no more (the ripples die down), moving through it makes a wake along the way.
    WaterRippleField calm;
    calm.follow(0.0, 0.0);
    WaterRippleSources src2;
    WaterCache cache2;
    w.advance_clock(0.0);
    int still = 0;
    for (int i = 0; i < 10; ++i) {
        w.advance_clock(1.0 / 60.0);
        still += src2.emit(w, cache2, calm, w.time());
    }
    CHECK(still == 0);
    int wake = 0;
    for (int i = 0; i < 20; ++i) {
        w.advance_clock(1.0 / 60.0);
        w.get<Transform>(ball)->position = {3.0f + 0.1f * float(i), 0.4f, 2.0f};  // 6 m/s along x
        wake += src2.emit(w, cache2, calm, w.time());
    }
    CHECK(wake >= 10);
    CHECK(calm.active());
    // Out of the water again: a (smaller) splash.
    WaterRippleField out;
    out.follow(0.0, 0.0);
    WaterRippleSources src3;
    WaterCache cache3;
    w.get<Transform>(ball)->position = {3, 0.4f, 2};
    w.advance_clock(1.0 / 60.0);
    src3.emit(w, cache3, out, w.time());
    w.advance_clock(1.0 / 60.0);
    w.get<Transform>(ball)->position = {3, 1.2f, 2};
    CHECK(src3.emit(w, cache3, out, w.time()) >= 1);
}

TEST_CASE("water ripples: the numbers the shader shares with the C++ are equal") {
    std::ifstream in(std::string(FA_REPO_ROOT) + "/engine/render/shaders/water_ripples.glsl", std::ios::binary);
    std::stringstream ss;
    ss << in.rdbuf();
    const std::string glsl = ss.str();
    REQUIRE_FALSE(glsl.empty());
    const std::string key = "const int FA_RIPPLE_CELLS = ";
    const std::size_t at = glsl.find(key);
    REQUIRE(at != std::string::npos);
    CHECK(std::stoi(glsl.substr(at + key.size())) == kRippleCells);
    // the texel of a cell is read from a 1024 wide image: kRippleTexelRows rows of it hold the field
    CHECK(glsl.find("idx / 1024") != std::string::npos);
    CHECK(kRippleCells * kRippleCells == kRippleTexelRows * 1024);
}

TEST_CASE("water ripples: a request of water.ripple pushes the field where it was asked, the same every time") {
    CHECK(ripple_request_amount(0.0f) == 0.0f);
    CHECK(ripple_request_amount(0.5f) == doctest::Approx(0.5f * kRippleMaxSplash));
    CHECK(ripple_request_amount(1.0f) == kRippleMaxSplash);
    CHECK(ripple_request_amount(9.0f) == kRippleMaxSplash);
    CHECK(ripple_request_amount(-1.0f) == 0.0f);
    CHECK(ripple_request_amount(NAN) == 0.0f);

    auto field_after = [](float strength, double asked, Entity water, bool lakeRipples, int* made) {
        World w;
        Entity lake = add_calm_lake(w);
        w.get<Water>(lake)->ripples = lakeRipples;
        WaterRippleField f;
        f.follow(0.0, 0.0);
        f.run_to(0.0);
        WaterRippleRequest r;
        r.x = 3.0;
        r.z = 2.0;
        r.radius = 0.8f;
        r.strength = strength;
        r.water = water == kNullEntity ? lake : water;
        r.time = asked;
        water_ripple_queue(w).push(r);
        *made = apply_ripple_requests(w, f, 0.0);
        CHECK(water_ripple_queue(w).size() == 0);  // taken
        for (int i = 1; i <= 20; ++i) f.run_to(double(i) * kRippleStep);
        return f;
    };
    int made = 0;
    const WaterRippleField a = field_after(0.5f, 0.0, kNullEntity, true, &made);
    CHECK(made == 1);
    CHECK(a.active());
    CHECK(std::fabs(a.height_at(3.0, 2.0)) + std::fabs(a.height_at(3.5, 2.0)) + std::fabs(a.height_at(2.5, 2.0)) >
          1e-4f);
    CHECK(std::fabs(a.height_at(-10.0, -10.0)) == 0.0f);
    // the same request, the same bits
    const WaterRippleField b = field_after(0.5f, 0.0, kNullEntity, true, &made);
    std::vector<float> ta, tb;
    a.pack(ta);
    b.pack(tb);
    CHECK(ta == tb);
    // stronger, higher
    const WaterRippleField strong = field_after(1.0f, 0.0, kNullEntity, true, &made);
    CHECK(strong.max_height() > a.max_height());
    // nothing for a request that waited too long, a Water with ripples off or one that is gone
    field_after(0.5f, -kWaterRippleMaxAge - 0.1, kNullEntity, true, &made);
    CHECK(made == 0);
    field_after(0.5f, 0.0, kNullEntity, false, &made);
    CHECK(made == 0);
    World w;
    WaterRippleField f;
    f.follow(0.0, 0.0);
    WaterRippleRequest dead;
    dead.x = 1.0;
    dead.z = 1.0;
    dead.water = make(w, "gone", {0, 0, 0});
    w.destroy(dead.water);
    water_ripple_queue(w).push(dead);
    CHECK(apply_ripple_requests(w, f, w.time()) == 0);
    CHECK_FALSE(f.active());
}

TEST_CASE("water ripples: Water.ripples false, a trigger and a disabled collider make nothing") {
    World w;
    Entity lake = add_calm_lake(w);
    Entity ball = add_ball(w, {0, 3, 0});
    WaterCache cache;
    WaterRippleField f;
    WaterRippleSources src;
    f.follow(0.0, 0.0);
    auto drop = [&](bool trigger, bool enabled) {
        w.get<Collider3D>(ball)->isTrigger = trigger;
        w.get<Collider3D>(ball)->enabled = enabled;
        w.get<Transform>(ball)->position = {0, 3, 0};
        w.advance_clock(1.0 / 60.0);
        src.emit(w, cache, f, w.time());
        w.get<Transform>(ball)->position = {0, 0.3f, 0};
        w.advance_clock(1.0 / 60.0);
        return src.emit(w, cache, f, w.time());
    };
    w.get<Water>(lake)->ripples = false;
    CHECK(drop(false, true) == 0);
    w.get<Water>(lake)->ripples = true;
    CHECK(drop(true, true) == 0);
    CHECK(drop(false, true) >= 1);
}

// ---- on a GPU ----

namespace {

// A camera 50 m up looking down at the origin with a 20 m tall picture: 9 pixels a metre in a 320 x 180 picture.
void add_close_camera(World& w) {
    Entity cam = make(w, "cam", {0, 50, 0});
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Orthographic;
    c.orthoSize = 10.0f;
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

// The picture of a lake after a ball fell into it at the origin (or none), a few frames later.
Image fall_picture(Gfx& g, bool ripples, bool ball, int frames = 14) {
    World w;
    add_close_camera(w);
    Entity lake = add_calm_lake(w);
    w.get<Water>(lake)->ripples = ripples;
    w.get<Water>(lake)->foamAmount = 0.0f;
    w.get<Water>(lake)->shoreFoamWidth = 0.0f;
    w.get<Water>(lake)->caustics = 0.0f;
    Entity b = ball ? add_ball(w, {0, 0.8f, 0}) : kNullEntity;
    Image img;
    for (int i = 0; i < frames; ++i) {
        w.advance_clock(1.0 / 60.0);
        if (ball)
            w.get<Transform>(b)->position = {0, i == 0 ? 0.8f : 0.4f,
                                             0};  // the first frame in the air, then it touches the surface
        img = g.render(w);
    }
    return img;
}

float diff_between(const Color& a, const Color& b) {
    return std::max({std::fabs(a.r - b.r), std::fabs(a.g - b.g), std::fabs(a.b - b.b)});
}

int count_differ(const Image& a, const Image& b, int x0, int y0, int x1, int y1, float eps) {
    int n = 0;
    for (int y = y0; y < y1; ++y)
        for (int x = x0; x < x1; ++x)
            if (diff_between(a.pixel(x, y), b.pixel(x, y)) > eps) ++n;
    return n;
}

}  // namespace

TEST_CASE("water ripples: a body that falls in disturbs the picture of the water near it and not far away") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const Image still = fall_picture(g, true, false);
    const Image fell = fall_picture(g, true, true);
    // Near the ball (+-5 m around the middle: 90 pixels a side) the surface is not the calm one ...
    CHECK(count_differ(still, fell, 115, 45, 205, 135, 0.01f) > 150);
    // ... and 12 m or more away (the ripples cover 3 m/s over 14 frames: well under 1 m) it is the same picture.
    CHECK(count_differ(still, fell, 270, 0, 320, 180, 0.003f) == 0);
    CHECK(count_differ(still, fell, 0, 0, 50, 180, 0.003f) == 0);
    WaterRenderer* waters = RendererTestAccess::waters(g.renderer);
    REQUIRE(waters != nullptr);
    CHECK(waters->ripples_active());
}

TEST_CASE("water ripples: with Water.ripples false, or on the lowest tier, the water is the one without a body") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const Image still = fall_picture(g, true, false);
    const Image off = fall_picture(g, false, true);
    CHECK(count_differ(still, off, 0, 0, 320, 180, 0.002f) == 0);
    WaterRenderer* waters = RendererTestAccess::waters(g.renderer);
    REQUIRE(waters != nullptr);
    CHECK_FALSE(waters->ripples_active());
    QualityLimits low;
    low.waterDepth = false;
    g.renderer.set_quality(low);
    const Image lowStill = fall_picture(g, true, false);
    const Image lowFell = fall_picture(g, true, true);
    CHECK(count_differ(lowStill, lowFell, 0, 0, 320, 180, 0.002f) == 0);
    CHECK_FALSE(waters->ripples_active());
    g.renderer.set_quality(QualityLimits{});
    // The ripples are visual: they went back on and changed nothing about where the surface is (water.sample reads the waves only).
    const Image back = fall_picture(g, true, true);
    CHECK(count_differ(still, back, 115, 45, 205, 135, 0.01f) > 150);
}

TEST_CASE("water ripples: a request of water.ripple disturbs the picture near it, and a camera with no water in it "
          "does not stop it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const Image still = fall_picture(g, true, false);
    auto asked = [&](bool minimap) {
        World w;
        if (minimap) {  // a camera that hides the lake comes first: it must not decide for the frame
            Entity mini = make(w, "mini", {200, 50, 200});
            auto& c = w.add<Camera>(mini);
            c.projection = Projection::Orthographic;
            c.orthoSize = 5.0f;
            c.hideTags = Json::array({"water"});
            c.viewport = Rect{0, 0, 0.25f, 0.25f};
            c.primary = true;
            w.get<Transform>(mini)->rotation = {-90, 0, 0};
        }
        add_close_camera(w);
        Entity lake = add_calm_lake(w);
        w.info(lake).tags.push_back("water");
        w.get<Water>(lake)->foamAmount = 0.0f;
        w.get<Water>(lake)->shoreFoamWidth = 0.0f;
        w.get<Water>(lake)->caustics = 0.0f;
        Image img;
        for (int i = 0; i < 14; ++i) {
            w.advance_clock(1.0 / 60.0);
            if (i == 0) {
                WaterRippleRequest r;
                r.x = 0.0;
                r.z = 0.0;
                r.radius = 1.0f;
                r.strength = 0.6f;
                r.water = lake;
                r.time = w.time();
                water_ripple_queue(w).push(r);
            }
            img = g.render(w);
        }
        return img;
    };
    const Image rippled = asked(false);
    CHECK(count_differ(still, rippled, 115, 45, 205, 135, 0.01f) > 150);
    CHECK(count_differ(still, rippled, 270, 0, 320, 180, 0.003f) == 0);
    WaterRenderer* waters = RendererTestAccess::waters(g.renderer);
    REQUIRE(waters != nullptr);
    CHECK(waters->ripples_active());
    asked(true);
    CHECK(waters->ripples_active());
}
