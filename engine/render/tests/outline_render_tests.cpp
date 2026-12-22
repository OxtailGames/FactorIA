// Material "outline": the mesh drawn a second time as an inverted hull. A sphere of radius 0.5 four units from a 60 degree camera
// is about 19 px in radius in the 320x180 picture (39 px per unit), so the widths below are a few pixels.
#include <doctest.h>

#include "test_util.h"

using namespace fa;
using namespace fa::test;

namespace {

bool is_red(const Color& c) { return c.r > 0.6f && c.g < 0.25f && c.b < 0.25f; }

struct Ring {
    int left = 0, right = 0;  // red pixels of the middle row on each side of the middle column
    bool middle = false;      // the middle of the sphere is red
    int total = 0;            // red pixels of the whole picture
};

Ring ring_of(const Image& img) {
    Ring r;
    for (int x = 0; x < img.width; ++x)
        if (is_red(img.pixel(x, img.height / 2))) ++(x < img.width / 2 ? r.left : r.right);
    r.middle = is_red(img.pixel(img.width / 2, img.height / 2));
    for (int y = 0; y < img.height; ++y)
        for (int x = 0; x < img.width; ++x)
            if (is_red(img.pixel(x, y))) ++r.total;
    return r;
}

Entity add_ball(World& w, const char* material, float distance = 4.0f) {
    Entity cam = make(w, "cam", {0, 0, distance});
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 60;
    Entity e = make(w, "ball", {0, 0, 0});
    auto& m = w.add<MeshRenderer>(e);
    m.mesh = "sphere";
    m.material = material;
    return e;
}

}  // namespace

TEST_CASE("outline: a material with \"outline\" draws a ring of its colour around the silhouette, as one more draw") {
    MaterialScope scope;
    World plain;
    add_ball(plain, "materials/empty.material.json");
    const Ring without = ring_of(gfx().render(plain));
    const int plainDraws = gfx().renderer.stats().drawCalls;
    CHECK(without.total == 0);

    World w;
    add_ball(w, "materials/outline.material.json");
    const Ring ring = ring_of(gfx().render(w));
    CHECK(gfx().renderer.stats().drawCalls == plainDraws + 1);
    CHECK(gfx().renderer.stats().materialFallbacks.empty());
    CHECK_FALSE(ring.middle);
    CHECK(ring.left >= 2);
    CHECK(ring.left <= 7);
    CHECK(ring.right >= 2);
    CHECK(ring.right <= 7);
}

TEST_CASE("outline: a screen width stays as many pixels wide at any distance, a world width shrinks") {
    MaterialScope scope;
    auto left = [&](const char* material, float distance) {
        World w;
        add_ball(w, material, distance);
        return ring_of(gfx().render(w)).left;
    };
    const int screenNear = left("materials/outline_screen.material.json", 3.0f);
    const int screenFar = left("materials/outline_screen.material.json", 8.0f);
    CHECK(screenNear >= 5);  // 4 percent of 180 px = 7.2
    CHECK(screenNear <= 9);
    CHECK(screenFar >= 5);
    CHECK(screenFar <= 9);
    CHECK(left("materials/outline.material.json", 2.0f) > left("materials/outline.material.json", 8.0f));
}

TEST_CASE("outline: a black outlineMask leaves no width") {
    MaterialScope scope;
    World w;
    add_ball(w, "materials/outline_mask.material.json");
    CHECK(ring_of(gfx().render(w)).total == 0);
}

TEST_CASE("outline: the colour is the written one in a gamma and in a linear scene") {
    MaterialScope scope;
    for (const ColorSpace space : {ColorSpace::Gamma, ColorSpace::Linear}) {
        CAPTURE(int(space));
        World w;
        w.settings().colorSpace = space;
        const Entity e = add_ball(w, "materials/outline.material.json");
        w.get<MeshRenderer>(e)->materialParams =
            Json::object({{"outlineColor", Json::array({0.5, 0.25, 0.75, 1.0})}, {"outlineWidth", 0.2}});
        const Image img = gfx().render(w);
        // The pixel a little inside the ring, left of the sphere (19.5 px of radius, 7.8 px of ring).
        const Color c = img.pixel(img.width / 2 - 23, img.height / 2);
        CHECK(c.r == doctest::Approx(0.5f).epsilon(0.04));
        CHECK(c.g == doctest::Approx(0.25f).epsilon(0.06));
        CHECK(c.b == doctest::Approx(0.75f).epsilon(0.04));
    }
}
