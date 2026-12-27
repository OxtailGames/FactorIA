// Light functions drawn (M127.3; docs/rendering/RENDERING_LIGHT_FUNCTIONS.md): the picture of a material of kind "light" on a spot,
// a directional and a point light, redrawn as the engine's clock moves and only then, shared by the lights that ask for the same one,
// read by the volumetric fog like any cookie, and a light without one draws the pixels it drew before. The tiles' bookkeeping is in
// light_atlas_tests.cpp (no GPU).
#include "test_util.h"

#include <cstdint>
#include <memory>
#include <mutex>
#include <string>

#include "fa/core/image.h"
#include "fa/core/log.h"

using namespace fa;
using namespace fa::test;

namespace {

constexpr const char* kQuad =
    "materials/lfquad.material.json";  // left half red, right half green, the top quarter has blue
constexpr const char* kTime = "materials/lftime.material.json";  // (0.5 + 0.5 sin 3t, fract t, 0.25)
constexpr const char* kDir = "materials/lfdir.material.json";    // step(0, direction)

// A white floor of 10 x 10 m seen from 7 m above (27.6 pixels a metre at its height), black sky, no ambient light.
struct Stage {
    World world;

    Stage() {
        Entity cam = make(world, "cam", {0, 7, 0});
        world.get<Transform>(cam)->rotation = {-90, 0, 0};
        auto& c = world.add<Camera>(cam);
        c.projection = Projection::Perspective;
        c.fov = 50;
        black();
        Entity floor = make(world, "floor", {0, 0, 0});
        world.get<Transform>(floor)->scale = {10, 1, 10};
        auto& m = world.add<MeshRenderer>(floor);
        m.mesh = "plane";
        m.color = Color{0.8f, 0.8f, 0.8f, 1};
        m.metallic = 0.0f;
        m.roughness = 0.7f;
    }
    void black() {
        world.settings().ambientLight = Color{0, 0, 0, 1};
        world.settings().skyColor = Color{0, 0, 0, 1};
        world.settings().horizonColor = Color{0, 0, 0, 1};
    }
    // A light `height` metres above the floor pointing down: its right is +x, its up -z (the top of the screen).
    Entity light(const char* name, LightType type, float height, const char* function, float x = 0.0f) {
        Entity e = make(world, name, {x, height, 0});
        world.get<Transform>(e)->rotation = {-90, 0, 0};
        Light& l = world.add<Light>(e);
        l.type = type;
        l.castShadows = false;
        l.spotAngle = 35.0f;
        l.range = 16.0f;
        l.intensity = type == LightType::Directional ? 1.0f : 3.0f;
        l.function = function;
        return e;
    }
    Light& get(Entity e) { return *world.get<Light>(e); }
};

int px(const Image& img, int x, int y, int c) {
    return img.rgba[(std::size_t(y) * std::size_t(img.width) + std::size_t(x)) * 4 + std::size_t(c)];
}

bool same_pixels(const Image& a, const Image& b) { return diff_images(a, b, 0.0f).maxError == 0.0f; }

// Errors logged while alive (the sink may run on a job thread).
struct ErrorLog {
    struct Lines {
        std::mutex mu;
        std::string text;
    };
    std::shared_ptr<Lines> shared = std::make_shared<Lines>();
    int id;
    ErrorLog()
        : id(add_log_sink([l = shared](const LogEntry& e) {
              if (e.level < LogLevel::Error) return;
              std::lock_guard<std::mutex> lk(l->mu);
              l->text += e.message + "\n";
          })) {}
    ~ErrorLog() { remove_log_sink(id); }
    ErrorLog(const ErrorLog&) = delete;
    ErrorLog& operator=(const ErrorLog&) = delete;
    std::string messages() const {
        std::lock_guard<std::mutex> lk(shared->mu);
        return shared->text;
    }
};

}  // namespace

TEST_CASE("light functions: a spot light shows the picture its material draws") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    Stage s;
    const Entity spot = s.light("spot", LightType::Spot, 4.0f, "");
    const Image plain = g.render(s.world);
    s.get(spot).function = kQuad;
    const Image img = g.render(s.world);
    CHECK(g.renderer.stats().materialFallbacks.empty());
    // Left half red, right half green, the far quarter also blue.
    CHECK(px(img, 130, 100, 0) > 80);
    CHECK(px(img, 130, 100, 1) < px(img, 130, 100, 0) / 2);
    CHECK(px(img, 190, 100, 1) > 80);
    CHECK(px(img, 190, 100, 0) < px(img, 190, 100, 1) / 2);
    CHECK(px(img, 130, 45, 2) > 60);
    CHECK(px(img, 130, 120, 2) < 40);
    // A param of the light reaches the function.
    s.get(spot).functionParams = Json::parse(R"({"tint": [0, 1, 0, 1]})");
    const Image tinted = g.render(s.world);
    CHECK(px(tinted, 130, 100, 0) < 20);
    CHECK(px(tinted, 190, 100, 1) > 80);
    // Without the function the light draws the pixels it drew before.
    s.get(spot).function.clear();
    s.get(spot).functionParams = Json::object();
    CHECK(same_pixels(plain, g.render(s.world)));
}

TEST_CASE("light functions: a directional light tiles the picture, a point light wraps it around its axes") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    {
        Stage s;
        const Entity sun = s.light("sun", LightType::Directional, 5.0f, kQuad);
        s.get(sun).size = {4.0f, 4.0f};
        const Image img = g.render(s.world);
        // 4 m a tile, one of them centred on the origin like a cookie's: red from x = -2 to 0 m, green from 0 to 2 m, and so on
        // (27.6 px a metre).
        for (int tile = 0; tile <= 1; ++tile) {
            const int redX = 160 - 28 + tile * 110, greenX = 160 + 28 - tile * 110;
            CHECK(px(img, redX, 100, 0) > px(img, redX, 100, 1) + 60);
            CHECK(px(img, greenX, 100, 1) > px(img, greenX, 100, 0) + 60);
        }
    }
    {
        Stage s;
        s.light("lamp", LightType::Point, 2.0f, kDir);
        const Image img = g.render(s.world);
        // The light's own axes: red where the direction goes to its right (+x), green where it goes to its up (-z, the top of
        // the screen), blue behind it, where no floor point is.
        CHECK(px(img, 200, 60, 0) > 60);
        CHECK(px(img, 200, 60, 1) > 60);
        CHECK(px(img, 200, 120, 0) > 60);
        CHECK(px(img, 200, 120, 1) < 20);
        CHECK(px(img, 120, 60, 0) < 20);
        CHECK(px(img, 120, 60, 1) > 60);
        CHECK(px(img, 120, 120, 0) < 20);
        CHECK(px(img, 120, 120, 1) < 20);
        CHECK(px(img, 200, 60, 2) < 20);
    }
}

TEST_CASE("light functions: a picture is drawn once while nothing it reads changes, and one tile serves equal lights") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    // The draws a frame at a new time costs over a frame at the same time: one for every animated picture.
    auto redraws = [&](Stage& s) {
        g.render(s.world);
        g.render(s.world);
        const int still = g.renderer.stats().drawCalls;
        g.render(s.world);
        CHECK(g.renderer.stats().drawCalls == still);
        s.world.advance_clock(0.25);
        g.render(s.world);
        return g.renderer.stats().drawCalls - still;
    };
    {
        Stage s;
        s.light("a", LightType::Spot, 4.0f, kQuad);
        CHECK(redraws(s) == 0);
    }
    {
        Stage s;
        const Entity a = s.light("a", LightType::Spot, 4.0f, kTime, -1.5f);
        CHECK(redraws(s) == 1);
        const Entity b = s.light("b", LightType::Spot, 4.0f, kTime, 1.5f);
        CHECK(redraws(s) == 1);  // the same function, params and cone: one tile
        s.get(b).spotAngle = 20.0f;
        CHECK(redraws(s) == 2);
        // A light that is not seen draws nothing.
        s.world.get<Transform>(a)->position = {200, 4, 0};
        s.get(a).range = 5.0f;
        CHECK(redraws(s) == 1);
    }
    {
        Stage s;
        s.light("a", LightType::Point, 2.0f, kTime, -1.5f);
        s.light("b", LightType::Point, 2.0f, kTime, 1.5f);
        CHECK(redraws(s) == 1);
    }
}

TEST_CASE("light functions: the picture follows the engine's clock, and the same time gives the same picture") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    Stage a;
    a.get(a.light("spot", LightType::Spot, 4.0f, kTime)).intensity = 1.0f;
    const Image t0 = g.render(a.world);
    a.world.advance_clock(0.5);
    const Image t1 = g.render(a.world);
    CHECK(diff_images(t0, t1).maxError > 0.1f);
    // t = 0: (0.5, 0, 0.25); t = 0.5: (0.99, 0.5, 0.25).
    CHECK(px(t0, 160, 90, 1) < 8);
    CHECK(px(t1, 160, 90, 1) > 60);
    CHECK(px(t1, 160, 90, 0) > px(t0, 160, 90, 0) + 30);
    Stage b;
    b.get(b.light("spot", LightType::Spot, 4.0f, kTime)).intensity = 1.0f;
    CHECK(same_pixels(t0, g.render(b.world)));
}

TEST_CASE("light functions: a material of another kind or a missing one leaves the light plain and says why") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    Stage s;
    const Entity spot = s.light("spot", LightType::Spot, 4.0f, "");
    const Image plain = g.render(s.world);
    for (const char* bad : {"materials/empty.material.json", "materials/no_such.material.json"}) {
        ErrorLog log;
        s.get(spot).function = bad;
        CHECK(same_pixels(plain, g.render(s.world)));
        g.render(s.world);
        CHECK(g.renderer.stats().materialFallbacks.size() == 1);
        INFO(log.messages());
        CHECK(log.messages().find(bad) != std::string::npos);
    }
}

TEST_CASE("light functions: the volumetric fog shows the picture of a light's cookie") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!g.renderer.supports("volumetricFog")) {
        MESSAGE("SKIPPED: this GPU does not draw the volumetric fog");
        return;
    }
    MaterialScope scope;
    // The shaft of a spot light seen from the side, with no surface behind it.
    World w;
    Entity cam = make(w, "cam", {0, 3, 9});
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 50;
    w.settings().ambientLight = Color{0, 0, 0, 1};
    w.settings().skyColor = Color{0, 0, 0, 1};
    w.settings().horizonColor = Color{0, 0, 0, 1};
    w.settings().volumetricFog = true;
    w.settings().volumetricDensity = 0.08f;
    w.settings().fogColor = Color{1, 1, 1, 1};
    // Something to draw, out of the shaft's way.
    Entity cube = make(w, "cube", {-6, 0, 0});
    w.add<MeshRenderer>(cube).mesh = "cube";
    Entity e = make(w, "spot", {0, 6, 0});
    w.get<Transform>(e)->rotation = {-90, 0, 0};
    Light& l = w.add<Light>(e);
    l.type = LightType::Spot;
    l.castShadows = false;
    l.spotAngle = 30.0f;
    l.range = 12.0f;
    l.intensity = 8.0f;
    l.volumetric = 1.0f;
    const Image plain = g.render(w);
    w.get<Light>(e)->function = kQuad;
    Image img = g.render(w);
    for (int i = 0; i < 3; ++i) img = g.render(w);
    CHECK(g.renderer.stats().volumetricCameras == 1);
    CHECK(px(plain, 140, 100, 0) > 20);
    CHECK(px(img, 140, 100, 0) > px(img, 140, 100, 1) + 15);
    CHECK(px(img, 180, 100, 1) > px(img, 180, 100, 0) + 15);
}
