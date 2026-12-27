// Light channels drawn (M127.3; docs/rendering/RENDERING_LIGHT_FUNCTIONS.md): a Light lights a mesh only when Light.lightChannels and
// MeshRenderer.lightChannels share a bit, for every light type, the engine's lighting and a full shader's; meshes that differ only
// in their channels are drawn apart, shadows are cast whatever the channels say, and a scene that sets none draws what it drew.
#include "test_util.h"

#include <cstdint>
#include <string>

#include "fa/core/image.h"

using namespace fa;
using namespace fa::test;

namespace {

int px(const Image& img, int x, int y, int c) {
    return img.rgba[(std::size_t(y) * std::size_t(img.width) + std::size_t(x)) * 4 + std::size_t(c)];
}

bool same_pixels(const Image& a, const Image& b) { return diff_images(a, b, 0.0f).maxError == 0.0f; }

// Two white floors side by side, left and right of the middle, seen from 7 m above; black sky, no ambient light.
struct Halves {
    World world;
    Entity left, right, light;

    Halves(LightType type) {
        Entity cam = make(world, "cam", {0, 7, 0});
        world.get<Transform>(cam)->rotation = {-90, 0, 0};
        auto& c = world.add<Camera>(cam);
        c.projection = Projection::Perspective;
        c.fov = 50;
        world.settings().ambientLight = Color{0, 0, 0, 1};
        world.settings().skyColor = Color{0, 0, 0, 1};
        world.settings().horizonColor = Color{0, 0, 0, 1};
        left = floor("left", -2.5f);
        right = floor("right", 2.5f);
        light = make(world, "light", {0, 4, 0});
        world.get<Transform>(light)->rotation = {-90, 0, 0};
        Light& l = world.add<Light>(light);
        l.type = type;
        l.castShadows = false;
        l.spotAngle = 60.0f;
        l.range = 16.0f;
        l.size = {2.0f, 1.0f};
        l.intensity = type == LightType::Directional ? 1.0f : 4.0f;
    }
    Entity floor(const char* name, float x) {
        Entity e = make(world, name, {x, 0, 0});
        world.get<Transform>(e)->scale = {5, 1, 10};
        auto& m = world.add<MeshRenderer>(e);
        m.mesh = "plane";
        m.color = Color{0.8f, 0.8f, 0.8f, 1};
        m.roughness = 0.7f;
        return e;
    }
    void channels(int lightMask, int leftMask, int rightMask) {
        world.get<Light>(light)->lightChannels = lightMask;
        world.get<MeshRenderer>(left)->lightChannels = leftMask;
        world.get<MeshRenderer>(right)->lightChannels = rightMask;
    }
};

// The red of a pixel of each floor.
int left_of(const Image& img) { return px(img, 130, 90, 0); }
int right_of(const Image& img) { return px(img, 190, 90, 0); }

}  // namespace

TEST_CASE("light channels: a light lights the meshes that share a bit with it, whatever its type") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    for (LightType type : {LightType::Directional, LightType::Point, LightType::Spot, LightType::Area}) {
        CAPTURE(int(type));
        Halves s(type);
        const Image plain = g.render(s.world);
        CHECK(left_of(plain) > 40);
        CHECK(right_of(plain) > 40);
        s.channels(2, 1, 2);
        const Image second = g.render(s.world);
        CHECK(left_of(second) < 5);
        CHECK(std::abs(right_of(second) - right_of(plain)) <= 1);
        s.channels(1, 1, 2);
        const Image first = g.render(s.world);
        CHECK(std::abs(left_of(first) - left_of(plain)) <= 1);
        CHECK(right_of(first) < 5);
        // A mask of several bits, -1 for every channel, and masks that are not the default but share a bit: the same pixels.
        for (int lightMask : {3, -1}) {
            s.channels(lightMask, 1, 2);
            CHECK(same_pixels(plain, g.render(s.world)));
        }
        s.channels(4, 4, 6);
        CHECK(same_pixels(plain, g.render(s.world)));
        // No channel: nothing reaches the mesh, and a light with none lights nothing.
        s.channels(1, 0, 1);
        const Image none = g.render(s.world);
        CHECK(left_of(none) < 5);
        CHECK(right_of(none) > 40);
        s.channels(0, 1, 1);
        const Image dark = g.render(s.world);
        CHECK(left_of(dark) < 5);
        CHECK(right_of(dark) < 5);
    }
}

TEST_CASE("light channels: meshes that differ only in their channels are drawn apart, and each gets its own lights") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    Halves s(LightType::Directional);
    g.render(s.world);
    const int together = g.renderer.stats().drawCalls;
    // Two lights of two colours; the floors are alike but for their channels.
    s.world.get<Light>(s.light)->color = Color{1, 0, 0, 1};
    Entity green = make(s.world, "green", {0, 4, 0});
    s.world.get<Transform>(green)->rotation = {-90, 0, 0};
    Light& l = s.world.add<Light>(green);
    l.type = LightType::Directional;
    l.color = Color{0, 1, 0, 1};
    l.castShadows = false;
    l.lightChannels = 2;
    s.channels(1, 1, 2);
    const Image img = g.render(s.world);
    CHECK(g.renderer.stats().drawCalls == together + 1);
    CHECK(px(img, 130, 90, 0) > 40);
    CHECK(px(img, 130, 90, 1) < 5);
    CHECK(px(img, 190, 90, 0) < 5);
    CHECK(px(img, 190, 90, 1) > 40);
}

TEST_CASE("light channels: a mesh casts its shadow from a light that does not light it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    for (LightType type : {LightType::Directional, LightType::Spot}) {
        CAPTURE(int(type));
        Halves s(type);
        s.world.get<Light>(s.light)->castShadows = true;
        // A sun straight down would hide its shadow under the box: tilted, it falls beside it.
        if (type == LightType::Directional) s.world.get<Transform>(s.light)->rotation = {-55, 0, 0};
        s.channels(2, 2, 2);
        Entity box = make(s.world, "box", {0, 1.5f, 0});
        s.world.get<Transform>(box)->scale = {1.5f, 0.2f, 1.5f};
        auto& m = s.world.add<MeshRenderer>(box);
        m.mesh = "cube";
        m.color = Color{0.8f, 0.8f, 0.8f, 1};
        const Image img = g.render(s.world);
        // The box is on channel 1: black on top, and the floor under it is dark where the floor beside it is lit.
        CHECK(px(img, 160, 90, 0) < 5);
        s.world.get<MeshRenderer>(box)->castShadows = false;
        const Image open = g.render(s.world);
        CHECK(px(open, 160, 90, 0) < 5);
        // A floor pixel the box hides from the light and not from the camera: just outside the box as the camera sees it.
        int darker = 0;
        for (int x = 100; x < 220; ++x)
            for (int y = 50; y < 130; ++y)
                if (px(open, x, y, 0) > 40 && px(img, x, y, 0) < 5) ++darker;
        CHECK(darker > 50);
    }
}

TEST_CASE("light channels: a full shader gets no colour from a light of another channel") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    MaterialScope scope;
    World w;
    w.add<Camera>(make(w, "cam", {0, 0, 4})).projection = Projection::Perspective;
    w.settings().ambientLight = Color{0.1f, 0.1f, 0.1f, 1};
    Entity sun = make(w, "sun", {0, 5, 0});
    w.get<Transform>(sun)->rotation = {-20, 20, 0};
    auto& l = w.add<Light>(sun);
    l.type = LightType::Directional;
    l.intensity = 0.8f;
    l.castShadows = false;
    Entity ball = make(w, "ball", {0, 0, 0});
    w.get<Transform>(ball)->scale = {2, 2, 2};
    auto& m = w.add<MeshRenderer>(ball);
    m.mesh = "sphere";
    m.material = "materials/full_lights.material.json";
    const Color lit = g.render(w).pixel(160, 90);
    w.get<Light>(sun)->lightChannels = 2;
    const Color other = g.render(w).pixel(160, 90);
    w.destroy(sun);
    const Color none = g.render(w).pixel(160, 90);
    CHECK(lit.g > other.g + 0.1f);
    CHECK(std::abs(other.g - none.g) < 0.01f);
}
