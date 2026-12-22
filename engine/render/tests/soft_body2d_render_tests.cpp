// SoftBody2D drawn (docs/SOFT_BODIES_2D.md, "Drawing"): a Sprite bent with the outline, a Shape2D filling it and the 2D shadows
// that follow it. The bodies are bent with `dents`, which needs no simulation: what is under test is the picture.
#include "test_util.h"

#include "fa/scene/soft_body2d.h"
#include "fa/scene/soft_body2d_draw.h"

using namespace fa;
using namespace fa::test;

namespace {

Entity soft_at(World& w, Vec3 position, const std::vector<float>& points, const std::vector<float>& dents = {}) {
    const Entity e = make(w, "blob", position);
    SoftBody2D& body = w.add<SoftBody2D>(e);
    body.shape = SoftBody2DShape::Polygon;
    body.points.assign(points.data(), points.size());
    body.dents.assign(dents.data(), dents.size());
    return e;
}

const std::vector<float> kSquare = {-32, -32, 32, -32, 32, 32, -32, 32};
const std::vector<float> kTopUp = {0, 0, 0, 0, 0, 20, 0, 20};

void black_camera(World& w) { w.add<Camera>(make(w, "cam")).clearColor = Color::black(); }

// The state of a running simulation that has not moved the body yet, filled by hand: the sprite is drawn as a mesh.
void run_at_rest(World& w, Entity e) {
    SoftBody2D& body = *w.get<SoftBody2D>(e);
    const Vec3 position = w.get<Transform>(e)->position;
    body.rt.owner = e.bits();
    body.rt.rest = soft_body2d_outline(body);
    for (const Vec2& q : body.rt.rest) body.rt.points.push_back(q + Vec2{position.x, position.y});
    body.rt.previous = body.rt.points;
    body.rt.center = body.rt.previousCenter = {position.x, position.y};
    body.rt.lastPos = position;
    SoftBody2DPose pose;
    REQUIRE(soft_body2d_pose(w, e, body, 1.0f, pose));
    REQUIRE(pose.deformed);
}

// The colour at a world position (one unit per pixel, y up, the camera at the origin of a 320 x 180 picture).
Color at(const Image& img, int x, int y) { return img.pixel(160 + x, 90 - y); }

Image solid_image(int w, int h, Color c) {
    Image img;
    img.width = w;
    img.height = h;
    img.rgba.resize(std::size_t(w) * std::size_t(h) * 4);
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) img.set_pixel(x, y, c);
    return img;
}

// Left half red, right half green, over a blue bottom quarter: flips and regions show.
void save_quadrants() {
    Image img = solid_image(64, 64, Color{1, 0, 0, 1});
    for (int y = 0; y < 64; ++y)
        for (int x = 0; x < 64; ++x) {
            if (x >= 32) img.set_pixel(x, y, Color{0, 1, 0, 1});
            if (y >= 48) img.set_pixel(x, y, Color{0, 0, 1, 1});
        }
    REQUIRE(save_png(img, "assets/soft_quadrants.png").ok());
}

}  // namespace

TEST_CASE("SoftBody2D: an unbent body draws the sprite as it is, and the bent mesh of a barely bent one matches it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    save_quadrants();
    for (int variant = 0; variant < 3; ++variant) {
        CAPTURE(variant);
        auto sprite = [&](World& w, Entity e) {
            Sprite& s = w.add<Sprite>(e);
            s.texture = "assets/soft_quadrants.png";
            s.size = {80, 80};  // larger than the outline
            if (variant == 1) {
                s.flipX = true;
                s.flipY = true;
                s.pivot = {0.25f, 0.5f};
            }
            if (variant == 2) s.region = Rect{16, 16, 32, 48};
        };
        World plain;
        black_camera(plain);
        sprite(plain, make(plain, "blob"));
        const Image reference = g.render(plain);

        World rest;
        black_camera(rest);
        sprite(rest, soft_at(rest, {}, kSquare));
        CHECK(diff_images(reference, g.render(rest), 2.0f / 255.0f).meanError < 0.0005);

        World bent;
        black_camera(bent);
        const Entity e = soft_at(bent, {}, kSquare, {0, 0, 0, 0, 0, 0.001f, 0, 0});  // the mesh path
        sprite(bent, e);
        CHECK(diff_images(reference, g.render(bent), 4.0f / 255.0f).meanError < 0.002);
        CHECK(g.renderer.stats().sprites == 1);
    }
}

TEST_CASE("SoftBody2D: the sprite bends with the outline, flipped or not") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    save_quadrants();
    for (const bool flip : {false, true}) {
        CAPTURE(flip);
        World w;
        black_camera(w);
        const Entity e = soft_at(w, {}, kSquare, kTopUp);
        Sprite& s = w.add<Sprite>(e);
        s.texture = "assets/soft_quadrants.png";
        s.size = {64, 64};
        s.flipX = flip;
        const Image img = g.render(w);
        const Color left = at(img, -16, 44), right = at(img, 16, 44);  // above where the flat square ended
        CHECK((flip ? left.g : left.r) > 0.9f);
        CHECK((flip ? right.r : right.g) > 0.9f);
        CHECK(at(img, -16, 56).r + at(img, -16, 56).g < 0.05f);  // past the new top
        CHECK(at(img, -16, -28).b > 0.9f);                       // the bottom did not move
        CHECK(at(img, -16, -38).b < 0.05f);
    }
}

TEST_CASE("SoftBody2D: a 9-slice sprite on a simulated body at rest draws as the plain one, flipped or not") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    // Borders of four widths and colours (left 6 red, right 10 green, top 4 blue, bottom 8 yellow), a stripe in the middle.
    Image img = solid_image(32, 32, Color::white());
    for (int y = 0; y < 32; ++y)
        for (int x = 0; x < 32; ++x) {
            if (x >= 8 && x < 12) img.set_pixel(x, y, Color{0, 1, 1, 1});
            if (x < 6) img.set_pixel(x, y, Color{1, 0, 0, 1});
            if (x >= 22) img.set_pixel(x, y, Color{0, 1, 0, 1});
            if (y < 4) img.set_pixel(x, y, Color{0, 0, 1, 1});
            if (y >= 24) img.set_pixel(x, y, Color{1, 1, 0, 1});
        }
    REQUIRE(save_png(img, "assets/soft_sliced.png").ok());
    for (const int flip : {0, 1, 2}) {  // none, flipX, both
        CAPTURE(flip);
        auto sprite = [&](World& w, Entity e) {
            Sprite& s = w.add<Sprite>(e);
            s.texture = "assets/soft_sliced.png";
            s.size = {200, 60};
            s.slice = {6, 4, 10, 8};
            s.flipX = flip > 0;
            s.flipY = flip > 1;
        };
        World plain;
        black_camera(plain);
        sprite(plain, make(plain, "blob"));
        const Image reference = g.render(plain);
        CHECK(at(reference, -97, 0).r + at(reference, -97, 0).g > 0.9f);  // a side border
        CHECK(at(reference, -85, 0).b > 0.9f);                            // past it: the stretched middle

        World live;
        black_camera(live);
        const Entity e = soft_at(live, {}, kSquare);
        sprite(live, e);
        run_at_rest(live, e);
        CHECK(diff_images(reference, g.render(live), 4.0f / 255.0f).meanError < 0.0005);
    }
}

TEST_CASE("SoftBody2D: the outer effects of a SpriteFx are not cut at a soft sprite's picture") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    // An opaque square with two clear pixels around it.
    Image img = solid_image(16, 16, Color{0, 0, 0, 0});
    for (int y = 2; y < 14; ++y)
        for (int x = 2; x < 14; ++x) img.set_pixel(x, y, Color::white());
    REQUIRE(save_png(img, "assets/soft_padded.png").ok());
    auto sprite = [&](World& w, Entity e) {
        Sprite& s = w.add<Sprite>(e);
        s.texture = "assets/soft_padded.png";
        s.size = {64, 64};  // 4 units per pixel
        SpriteFx& fx = w.add<SpriteFx>(e);
        fx.outlineWidth = 4;
        fx.outlineColor = Color{1, 0, 0, 1};
    };
    World plain;
    black_camera(plain);
    sprite(plain, make(plain, "blob"));
    const Image reference = g.render(plain);

    World live;
    black_camera(live);
    const Entity e = soft_at(live, {}, kSquare);
    sprite(live, e);
    run_at_rest(live, e);
    const Image soft = g.render(live);
    CHECK(at(soft, -36, 0).r > 0.9f);  // outside the sprite's box
    CHECK(at(soft, -36, 0).g < 0.1f);
    CHECK(at(soft, -30, 0).r > 0.9f);  // in the clear margin of the picture, away from any opaque pixel
    CHECK(diff_images(reference, soft, 4.0f / 255.0f).meanError < 0.0005);
}

TEST_CASE("SoftBody2D: a Shape2D fills the bent outline, concave too, and a crossed one leaves no hole") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::vector<float> ell = {-40, -40, 40, -40, 40, 0, 0, 0, 0, 40, -40, 40};  // the top right is notched
    auto draw = [&](const std::vector<float>& points, const std::vector<float>& dents, bool filled) {
        World w;
        black_camera(w);
        const Entity e = soft_at(w, {}, points, dents);
        Shape2D& s = w.add<Shape2D>(e);
        s.color = Color{1, 0, 0, 1};
        s.filled = filled;
        s.thickness = 4;
        const Image img = g.render(w);
        CHECK(g.renderer.stats().shapes == 1);
        return img;
    };
    const Image solid = draw(ell, {}, true);
    CHECK(at(solid, -20, 30).r > 0.9f);
    CHECK(at(solid, 30, -20).r > 0.9f);
    CHECK(at(solid, 26, 26).r < 0.05f);  // the notch
    const Image border = draw(ell, {}, false);
    CHECK(at(border, -38, 0).r > 0.9f);  // the band inside the left edge, at x -40
    CHECK(at(border, -16, -16).r < 0.05f);

    const Image bent = draw(kSquare, kTopUp, true);
    CHECK(at(bent, 0, 46).r > 0.9f);
    CHECK(at(bent, 0, 56).r < 0.05f);

    const Image crossed = draw(kSquare, {0, 0, 0, 0, -64, 0, 64, 0}, true);  // the two top corners swapped
    CHECK(at(crossed, 0, -20).r > 0.9f);
    CHECK(at(crossed, 0, 20).r > 0.9f);
}

TEST_CASE("SoftBody2D: polygon and spriteAlpha shadow casters follow the bent outline") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    REQUIRE(save_png(solid_image(16, 16, Color::white()), "assets/soft_white.png").ok());
    const std::vector<float> small = {-10, -10, 10, -10, 10, 10, -10, 10};
    for (const bool alpha : {false, true}) {
        CAPTURE(alpha);
        auto draw = [&](const std::vector<float>& dents) {
            World w;
            black_camera(w);
            w.settings().ambientLight = Color{0, 0, 0, 1};
            Sprite& floor = w.add<Sprite>(make(w, "floor"));
            floor.texture = "assets/soft_white.png";
            floor.size = {320, 180};
            floor.lit = true;
            Light2D& lamp = w.add<Light2D>(make(w, "lamp", {-150, 0, 0}));
            lamp.radius = 600;
            lamp.falloff = 0.01f;
            lamp.castShadows = true;
            lamp.size = 0;
            const Entity e = soft_at(w, {-100, 0, 0}, small, dents);
            ShadowCaster2D& caster = w.add<ShadowCaster2D>(e);
            caster.shape = alpha ? ShadowCaster2DShape::SpriteAlpha : ShadowCaster2DShape::Polygon;
            if (alpha) {
                Sprite& s = w.add<Sprite>(e);
                s.texture = "assets/soft_white.png";
                s.size = {20, 20};
                s.color = Color{1, 1, 1, 0};  // only its shadow shows
            }
            return g.render(w);
        };
        const Image flat = draw({});
        const Image bent = draw({0, 0, 0, 0, 0, 20, 0, 20});
        CHECK(flat.pixel(120, 35).r > 0.5f);   // world (-40, 55): the light passes over the flat square
        CHECK(bent.pixel(120, 35).r < 0.05f);  // the raised top blocks it
        CHECK(flat.pixel(120, 90).r < 0.05f);  // behind the caster, in both
        CHECK(bent.pixel(120, 90).r < 0.05f);
    }
}
