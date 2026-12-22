// The stock toon material (docs/SHADERS.md, "Toon"), from the fixture copy of its snippet: a white sphere two units from the
// camera, lit from the right by one white directional light and no ambient, so the lit side is white and the shaded side the
// fixture's shade colour (blue).
#include <doctest.h>

#include "test_util.h"

using namespace fa;
using namespace fa::test;

namespace {

bool is_white(const Color& c) { return c.r > 0.85f && c.g > 0.85f && c.b > 0.85f; }
bool is_blue(const Color& c) { return c.r < 0.15f && c.g < 0.15f && c.b > 0.85f; }

struct Toon {
    World w;
    Entity ball{};
    Entity sun{};
    explicit Toon(Json params = Json::object()) {
        w.settings().ambientLight = Color{0, 0, 0, 1};
        Entity cam = make(w, "cam", {0, 0, 2});
        auto& c = w.add<Camera>(cam);
        c.projection = Projection::Perspective;
        c.fov = 60;
        sun = make(w, "sun", {0, 5, 0});
        w.get<Transform>(sun)->rotation = {0, 90, 0};
        auto& l = w.add<Light>(sun);
        l.type = LightType::Directional;
        l.intensity = 1.0f;
        ball = make(w, "ball");
        auto& m = w.add<MeshRenderer>(ball);
        m.mesh = "sphere";
        m.material = "materials/stock_toon.material.json";
        m.materialParams = std::move(params);
    }
    Image render() { return gfx().render(w); }
};

// The sphere of radius 0.5 is about 40 px in radius in the 320x180 picture.
Color left_of(const Image& img) { return img.pixel(img.width / 2 - 22, img.height / 2); }
Color right_of(const Image& img) { return img.pixel(img.width / 2 + 22, img.height / 2); }

// Pixels of the middle row, inside the sphere, that are neither tone.
int between(const Image& img) {
    int n = 0;
    for (int x = img.width / 2 - 34; x <= img.width / 2 + 34; ++x) {
        const Color c = img.pixel(x, img.height / 2);
        if (!is_white(c) && !is_blue(c)) ++n;
    }
    return n;
}

}  // namespace

TEST_CASE("toon: two tones with a hard edge, moved by shadingShift and softened by shadingToony") {
    REQUIRE(gfx().ok);
    MaterialScope scope;
    const Image hard = Toon().render();
    CHECK(gfx().renderer.stats().materialFallbacks.empty());
    CHECK(is_white(right_of(hard)));
    CHECK(is_blue(left_of(hard)));
    CHECK(between(hard) <= 4);

    const Image shifted = Toon(Json::object({{"shadingShift", 1.0}})).render();
    CHECK(is_white(left_of(shifted)));
    CHECK(is_white(right_of(shifted)));

    const Image soft = Toon(Json::object({{"shadingToony", 0.0}})).render();
    CHECK(between(soft) >= 30);
}

TEST_CASE("toon: the shade texture, the matcap and the rim add their colours where they belong") {
    MaterialScope scope;
    const Image noShade = Toon(Json::object({{"shadeTex", "textures/black.png"}})).render();
    CHECK(left_of(noShade).b < 0.1f);
    CHECK(is_white(right_of(noShade)));

    const Image matcap =
        Toon(Json::object({{"matcapTex", "textures/white.png"}, {"matcapColor", Json::array({0, 1, 0, 1})}})).render();
    CHECK(left_of(matcap).g > 0.85f);
    CHECK(left_of(matcap).b > 0.85f);
    CHECK(left_of(matcap).r < 0.15f);

    const Image rim = Toon(Json::object({{"rimColor", Json::array({1, 0, 0, 1})}, {"rimPower", 1.0}})).render();
    const int y = rim.height / 2;
    CHECK(rim.pixel(rim.width / 2 - 36, y).r > 0.4f);  // the silhouette
    CHECK(rim.pixel(rim.width / 2 - 8, y).r < 0.2f);   // near the middle, facing the camera
    const Image masked = Toon(Json::object({{"rimColor", Json::array({1, 0, 0, 1})},
                                            {"rimPower", 1.0},
                                            {"rimTex", "textures/black.png"}}))
                             .render();
    CHECK(masked.pixel(masked.width / 2 - 36, y).r < 0.15f);
}

TEST_CASE("toon: a shadow is the shaded tone") {
    MaterialScope scope;
    auto top = [](bool blocked) {
        Toon t;
        t.w.get<Transform>(t.sun)->rotation = {-90, 0, 0};
        t.w.get<Light>(t.sun)->castShadows = true;
        if (blocked) {
            Entity roof = make(t.w, "roof", {0, 2.2f, 0});
            t.w.get<Transform>(roof)->scale = {3, 0.1f, 3};
            t.w.add<MeshRenderer>(roof).mesh = "cube";
        }
        const Image img = t.render();
        return img.pixel(img.width / 2, img.height / 2 - 22);
    };
    CHECK(is_white(top(false)));
    CHECK(is_blue(top(true)));
}

TEST_CASE("toon: a colour param shows the same in a gamma and in a linear scene, and the outline rings it") {
    MaterialScope scope;
    for (ColorSpace space : {ColorSpace::Gamma, ColorSpace::Linear}) {
        CAPTURE(int(space));
        Toon t(Json::object({{"shadeColor", Json::array({0.5, 0.5, 0.5, 1})}}));
        t.w.settings().colorSpace = space;
        const Color c = left_of(t.render());
        CHECK(c.r > 0.47f);
        CHECK(c.r < 0.53f);
    }
    const Image ringed = Toon(Json::object({{"outlineWidth", 0.05}})).render();
    int green = 0;
    for (int x = 0; x < ringed.width; ++x) {
        const Color c = ringed.pixel(x, ringed.height / 2);
        if (c.g > 0.85f && c.r < 0.15f && c.b < 0.15f) ++green;
    }
    CHECK(green >= 4);
}
