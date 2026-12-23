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

TEST_CASE("outline: a mirrored model keeps a ring, its hull culling the other side, beside one that is not mirrored") {
    MaterialScope scope;
    World w;
    const Entity plain = add_ball(w, "materials/outline.material.json");
    w.get<Transform>(plain)->position = {-1.0f, 0, 0};
    const Entity mirrored = make(w, "mirrored", {1.0f, 0, 0});
    w.get<Transform>(mirrored)->scale = {-1, 1, 1};
    w.add<MeshRenderer>(mirrored) = *w.get<MeshRenderer>(plain);
    for (const bool prepass : {false, true}) {
        CAPTURE(prepass);
        if (prepass) {  // the depth and normal prepass draws the hulls too
            PostProcess& p = camera_post(w, make(w, "post"));
            p.fogEnabled = true;
            p.fogDensity = 0.0f;
        }
        const Image img = gfx().render(w);
        const int y = img.height / 2;
        for (const int centre : {img.width / 2 - 39, img.width / 2 + 39}) {
            CAPTURE(centre);
            CHECK_FALSE(is_red(img.pixel(centre, y)));
            int ring = 0;
            for (int x = centre - 30; x <= centre + 30; ++x)
                if (is_red(img.pixel(x, y))) ++ring;
            CHECK(ring >= 4);
            CHECK(ring <= 14);
        }
    }
}

TEST_CASE("outline: fog and depth of field give the ring the depth of its model, not of what is behind") {
    MaterialScope scope;
    // The ball 4 m from the camera in front of a grey wall 44 m away: the ring pixel is one of the wall's without the hull in the
    // depth prepass.
    const auto ring_pixel = [&](bool fog, bool dof) {
        World w;
        const Entity ball = add_ball(w, "materials/outline.material.json");
        w.get<MeshRenderer>(ball)->materialParams = Json::object({{"outlineWidth", 0.15}});
        const Entity wall = make(w, "wall", {0, 0, -40});
        w.get<Transform>(wall)->scale = {100, 100, 1};
        auto& m = w.add<MeshRenderer>(wall);
        m.mesh = "cube";
        m.color = Color{0.5f, 0.5f, 0.5f, 1};
        m.unlit = true;
        const Entity cam = w.find("cam");
        if (fog) {
            PostProcess& p = camera_post(w, cam);
            p.fogEnabled = true;
            p.fogColor = Color{0, 1, 0, 1};
            p.fogStart = 10.0f;
            p.fogDensity = 0.2f;
        }
        if (dof) {
            PostProcess& p = camera_post(w, cam);
            p.depthOfFieldEnabled = true;
            p.depthOfFieldFocusDistance = 4.0f;
            p.depthOfFieldFocusRange = 2.0f;
            p.depthOfFieldFarBlur = 16.0f;
        }
        const Image img = gfx().render(w);
        // A little inside the ring, left of the sphere (19.5 px of radius, about 5.8 px of ring).
        return img.pixel(img.width / 2 - 22, img.height / 2);
    };
    CHECK(is_red(ring_pixel(false, false)));
    CHECK(is_red(ring_pixel(true, false)));
    CHECK(is_red(ring_pixel(false, true)));
}
