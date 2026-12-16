// M109 P11a: a Sprite with a Billboard in a 3D scene is drawn through the mesh pipeline as a quad with an alpha cutout: the meshes hide it by depth,
// the 3D Lights light it, and its alpha shape casts a shadow. The CPU part (the matrix of each billboard mode) needs no GPU.
#include "test_util.h"

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <string>

#include "fa/render/billboard.h"
#include "fa/core/image.h"

using namespace fa;
using namespace fa::test;

namespace {

constexpr float kEps = 1e-4f;

bool near(Vec3 a, Vec3 b, float eps = kEps) { return length(a - b) < eps; }

// The camera basis of a camera at yaw / pitch degrees (the Transform rotation the engine gives a Camera: pitch about X, then yaw about Y).
BillboardView view_of(float pitch, float yaw, Vec3 position = {0, 0, 0}) {
    const Mat4 r = Mat4::rotate_y_deg(yaw) * Mat4::rotate_x_deg(pitch);
    return {position, r.transform_dir({1, 0, 0}), r.transform_dir({0, 1, 0})};
}

}  // namespace

TEST_CASE("billboard: spherical faces the camera's plane, with the size and the pivot") {
    const Mat4 entity = Mat4::translate({0, 0, -5});
    const BillboardView cam = view_of(0, 0);
    const Mat4 m = billboard_model(BillboardMode::Spherical, entity, {2, 3}, {0.5f, 0.0f}, cam);
    CHECK(near(m.transform_point({0, 0, 0}), {-1, 0, -5}));    // the bottom-left corner
    CHECK(near(m.transform_point({1, 1, 0}), {1, 3, -5}));     // the top-right corner
    CHECK(near(m.transform_point({0.5f, 0, 0}), {0, 0, -5}));  // the pivot is the entity's position
    CHECK(near(m.transform_dir({0, 0, 1}), {0, 0, 1}));

    // A camera turned 90 degrees to the left looks along -X: the sprite turns with it and faces +X.
    const BillboardView left = view_of(0, 90);
    const BillboardAxes ax = billboard_axes(BillboardMode::Spherical, entity, left);
    CHECK(near(ax.right, {0, 0, -1}));
    CHECK(near(ax.up, {0, 1, 0}));
    CHECK(near(ax.normal, {1, 0, 0}));

    // Looking down it tilts with the camera.
    const BillboardAxes down = billboard_axes(BillboardMode::Spherical, entity, view_of(-45, 0));
    CHECK(down.normal.y > 0.7f);
    CHECK(down.up.z < -0.7f);
}

TEST_CASE("billboard: cylindrical stays upright and turns about Y only") {
    const Mat4 entity = Mat4::translate({3, 1, -5});
    const BillboardAxes level = billboard_axes(BillboardMode::Cylindrical, entity, view_of(0, 0));
    CHECK(near(level.up, {0, 1, 0}));
    CHECK(near(level.normal, {0, 0, 1}));
    CHECK(near(level.right, {1, 0, 0}));
    // A camera looking down at 45 degrees still gets an upright sprite facing it horizontally.
    const BillboardAxes tilted = billboard_axes(BillboardMode::Cylindrical, entity, view_of(-45, 0));
    CHECK(near(tilted.up, {0, 1, 0}));
    CHECK(near(tilted.normal, {0, 0, 1}));
    // Yawed 90 degrees: it faces +X.
    const BillboardAxes yawed = billboard_axes(BillboardMode::Cylindrical, entity, view_of(-30, 90));
    CHECK(near(yawed.up, {0, 1, 0}));
    CHECK(near(yawed.normal, {1, 0, 0}));
    CHECK(near(yawed.right, {0, 0, -1}));
    // Straight down (and straight up): no horizontal direction to take from the view, so it keeps the one it had just before (+Z here).
    const BillboardAxes topDown = billboard_axes(BillboardMode::Cylindrical, entity, view_of(-90, 0));
    CHECK(near(topDown.normal, {0, 0, 1}));
    CHECK(near(topDown.up, {0, 1, 0}));
    const BillboardAxes bottomUp = billboard_axes(BillboardMode::Cylindrical, entity, view_of(90, 0));
    CHECK(near(bottomUp.normal, {0, 0, 1}));
    // The entity's rotation is ignored, its position and scale are not.
    Mat4 turned = Mat4::translate({3, 1, -5}) * Mat4::rotate_y_deg(70) * Mat4::scale({2, 4, 2});
    const Mat4 m = billboard_model(BillboardMode::Cylindrical, turned, {1, 1}, {0.5f, 0.5f}, view_of(0, 0));
    CHECK(near(m.transform_point({0.5f, 0.5f, 0}), {3, 1, -5}));
    CHECK(near(m.transform_dir({1, 0, 0}), {2, 0, 0}));  // x scale 2
    CHECK(near(m.transform_dir({0, 1, 0}), {0, 4, 0}));  // y scale 4
}

TEST_CASE("billboard: none keeps the entity's own plane") {
    const Mat4 entity = Mat4::translate({1, 2, 3}) * Mat4::rotate_y_deg(90) * Mat4::scale({2, 3, 1});
    const BillboardView cam = view_of(-20, 35);  // the camera does not matter
    const Mat4 m = billboard_model(BillboardMode::None, entity, {1, 1}, {0.0f, 0.0f}, cam);
    CHECK(near(m.transform_point({0, 0, 0}), {1, 2, 3}));  // pivot (0,0) at the position
    CHECK(near(m.transform_point({1, 0, 0}), entity.transform_point({1, 0, 0})));
    CHECK(near(m.transform_point({0, 1, 0}), entity.transform_point({0, 1, 0})));
    const BillboardAxes ax = billboard_axes(BillboardMode::None, entity, cam);
    CHECK(near(ax.normal, {1, 0, 0}));  // +Z turned 90 degrees about Y
    // The same matrix for another camera.
    const Mat4 other = billboard_model(BillboardMode::None, entity, {1, 1}, {0.0f, 0.0f}, view_of(40, -100));
    for (int i = 0; i < 16; ++i) CHECK(other.m[i] == m.m[i]);
}

TEST_CASE("billboard: the quad is sized by Sprite.size, else by the region and pixelsPerUnit") {
    CHECK(billboard_base_size({2, 3}, 64, 128, 100).x == 2.0f);
    CHECK(billboard_base_size({0, 0}, 64, 128, 100).x == doctest::Approx(0.64f));
    CHECK(billboard_base_size({0, 0}, 64, 128, 100).y == doctest::Approx(1.28f));
    CHECK(billboard_base_size({0, 0}, 64, 128, 32).y == doctest::Approx(4.0f));
    CHECK(billboard_base_size({0, 5}, 64, 128, 100).x ==
          doctest::Approx(0.64f));  // one side set, the other from the region
}

namespace {

void add_camera(World& w, Vec3 pos, Vec3 lookAt) {
    Entity cam = make(w, "cam", pos);
    auto& c = w.add<Camera>(cam);
    c.projection = Projection::Perspective;
    c.fov = 60;
    c.clearColor = Color{0, 0, 0, 1};
    const Vec3 f = normalize(lookAt - pos);
    w.get<Transform>(cam)->rotation = {degrees(std::asin(f.y)), degrees(std::atan2(-f.x, -f.z)), 0};
    w.settings().skyColor = Color{0, 0, 0, 1};
    w.settings().horizonColor = Color{0, 0, 0, 1};
}

Entity add_cube(World& w, Vec3 pos, Color color, float size) {
    Entity e = make(w, "cube", pos);
    w.get<Transform>(e)->scale = {size, size, size};
    auto& m = w.add<MeshRenderer>(e);
    m.mesh = "cube";
    m.color = color;
    m.unlit = true;
    return e;
}

Entity add_sun(World& w, Vec3 rotation, bool casts) {
    Entity e = make(w, "sun", {0, 5, 0});
    w.get<Transform>(e)->rotation = rotation;
    auto& l = w.add<Light>(e);
    l.type = LightType::Directional;
    l.intensity = 1.0f;
    l.castShadows = casts;
    return e;
}

// size x size pixels: a disc (alpha 255 inside, 0 outside) of white, or a full square when `disc` is false.
void write_disc(const char* path, bool disc, int size = 32) {
    Image img;
    img.width = img.height = size;
    img.rgba.resize(std::size_t(size) * std::size_t(size) * 4);
    for (int y = 0; y < size; ++y)
        for (int x = 0; x < size; ++x) {
            const float dx = (float(x) + 0.5f) / float(size) - 0.5f, dy = (float(y) + 0.5f) / float(size) - 0.5f;
            std::uint8_t* p = &img.rgba[(std::size_t(y) * std::size_t(size) + std::size_t(x)) * 4];
            p[0] = p[1] = p[2] = 255;
            p[3] = (!disc || std::sqrt(dx * dx + dy * dy) < 0.44f) ? 255 : 0;
        }
    REQUIRE(save_png(img, path).ok());
}

// Left half red, right half green (opaque), 16 x 16.
void write_halves(const char* path) {
    Image img;
    img.width = img.height = 16;
    img.rgba.resize(16 * 16 * 4);
    for (int y = 0; y < 16; ++y)
        for (int x = 0; x < 16; ++x) {
            std::uint8_t* p = &img.rgba[(std::size_t(y) * 16 + std::size_t(x)) * 4];
            p[0] = x < 8 ? 255 : 0;
            p[1] = x < 8 ? 0 : 255;
            p[2] = 0;
            p[3] = 255;
        }
    REQUIRE(save_png(img, path).ok());
}

Entity add_billboard(World& w, const char* texture, Vec3 pos, Vec2 size, BillboardMode mode,
                     Color color = Color{1, 1, 1, 1}, bool unlit = true) {
    Entity e = make(w, "billboard", pos);
    auto& s = w.add<Sprite>(e);
    s.texture = texture;
    s.size = size;
    s.color = color;
    s.pixelArt = true;
    auto& b = w.add<Billboard>(e);
    b.mode = mode;
    b.unlit = unlit;
    return e;
}

float luma(const Color& c) { return 0.299f * c.r + 0.587f * c.g + 0.114f * c.b; }

float mean_luma(const Image& img, int x0, int y0, int x1, int y1) {
    double sum = 0;
    int n = 0;
    for (int y = y0; y < y1; ++y)
        for (int x = x0; x < x1; ++x) {
            sum += double(luma(img.pixel(x, y)));
            ++n;
        }
    return float(sum / double(std::max(n, 1)));
}

int differing(const Image& a, const Image& b, float t = 0.06f) {
    REQUIRE(a.rgba.size() == b.rgba.size());
    int n = 0;
    for (int y = 0; y < a.height; ++y)
        for (int x = 0; x < a.width; ++x) {
            const Color p = a.pixel(x, y), q = b.pixel(x, y);
            if (std::fabs(p.r - q.r) > t || std::fabs(p.g - q.g) > t || std::fabs(p.b - q.b) > t) ++n;
        }
    return n;
}

bool is_red(const Color& c) { return c.r > 0.7f && c.g < 0.25f && c.b < 0.25f; }
bool is_blue(const Color& c) { return c.b > 0.7f && c.r < 0.25f && c.g < 0.25f; }
bool is_black(const Color& c) { return c.r < 0.1f && c.g < 0.1f && c.b < 0.1f; }

}  // namespace

TEST_CASE("billboard: a meshes hides a sprite behind it and the sprite hides the meshes behind it (depth)") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    write_disc("assets/bb_full.png", false);
    const Color red{1, 0, 0, 1}, blue{0, 0, 1, 1};
    for (const float z : {2.0f, -2.0f}) {
        World w;
        add_camera(w, {0, 1, 6}, {0, 1, 0});
        add_cube(w, {0, 1, 0}, blue, 1.5f);
        add_billboard(w, "assets/bb_full.png", {0, 1, z}, {4, 4}, BillboardMode::Spherical, red);
        const Image img = g.render(w);
        if (z > 0) {  // in front of the cube: red everywhere on it
            CHECK(is_red(img.pixel(160, 90)));
            CHECK(is_red(img.pixel(190, 90)));
        } else {  // behind it: the cube in the middle, the sprite around it
            CHECK(is_blue(img.pixel(160, 90)));
            CHECK(is_red(img.pixel(190, 90)));
        }
        CHECK(is_black(img.pixel(5, 5)));
    }
}

TEST_CASE("billboard: the alpha cutout leaves the corners of the quad empty; blend and layer are not used") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    write_disc("assets/bb_disc.png", true);
    World w;
    add_camera(w, {0, 1, 6}, {0, 1, 0});
    const Entity e =
        add_billboard(w, "assets/bb_disc.png", {0, 1, 0}, {4, 4}, BillboardMode::Spherical, Color{1, 0, 0, 1});
    const Image once = g.render(w);
    CHECK(is_red(once.pixel(160, 90)));
    CHECK(is_black(once.pixel(160 + 46, 90 - 46)));  // inside the quad, outside the disc
    CHECK(is_black(once.pixel(160 - 46, 90 + 46)));
    // The Sprite is drawn by the mesh path only: its 2D blend mode and layer change nothing (drawn again as a 2D quad it would add to itself).
    w.get<Sprite>(e)->blend = BlendMode::Additive;
    w.get<Sprite>(e)->layer = 5;
    CHECK(g.render(w).rgba == once.rgba);
}

TEST_CASE("billboard: region, flipX and pixelArt choose what the quad shows") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    write_halves("assets/bb_halves.png");
    World w;
    add_camera(w, {0, 1, 6}, {0, 1, 0});
    const Entity e = add_billboard(w, "assets/bb_halves.png", {0, 1, 0}, {4, 4}, BillboardMode::Spherical);
    Image img = g.render(w);
    CHECK(is_red(img.pixel(130, 90)));
    CHECK(img.pixel(190, 90).g > 0.7f);
    w.get<Sprite>(e)->flipX = true;
    img = g.render(w);
    CHECK(img.pixel(130, 90).g > 0.7f);
    CHECK(is_red(img.pixel(190, 90)));
    w.get<Sprite>(e)->flipX = false;
    w.get<Sprite>(e)->region = Rect{8, 0, 8, 16};  // the green half only
    img = g.render(w);
    CHECK(img.pixel(130, 90).g > 0.7f);
    CHECK(img.pixel(190, 90).g > 0.7f);
}

TEST_CASE("billboard: a lit sprite is brighter on the side facing a light") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    write_disc("assets/bb_full.png", false);
    auto scene = [&](World& w, bool lit) {
        add_camera(w, {0, 1, 6}, {0, 1, 0});
        w.settings().ambientLight = Color{0.05f, 0.05f, 0.05f, 1};
        add_billboard(w, "assets/bb_full.png", {0, 1, 0}, {4, 2}, BillboardMode::Spherical, Color{1, 1, 1, 1}, !lit);
        Entity l = make(w, "lamp", {-2.2f, 1, 0.8f});
        auto& light = w.add<Light>(l);
        light.type = LightType::Point;
        light.intensity = 1.0f;
        light.range = 5.0f;
    };
    World lit;
    scene(lit, true);
    const Image img = g.render(lit);
    const float left = mean_luma(img, 112, 70, 140, 110), right = mean_luma(img, 180, 70, 208, 110);
    CHECK(left > right + 0.1f);
    CHECK(left > 0.3f);
    // Unlit: the lights do not shade it, both sides show the texture.
    World flat;
    scene(flat, false);
    const Image plain = g.render(flat);
    CHECK(mean_luma(plain, 112, 70, 140, 110) == doctest::Approx(mean_luma(plain, 180, 70, 208, 110)).epsilon(0.02));
}

TEST_CASE("billboard: the sun lights the face it shines on and not the one turned away") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    write_disc("assets/bb_full.png", false);
    auto render_with = [&](Vec3 sunRotation) {
        World w;
        add_camera(w, {0, 1, 6}, {0, 1, 0});
        w.settings().ambientLight = Color{0.04f, 0.04f, 0.04f, 1};
        add_billboard(w, "assets/bb_full.png", {0, 1, 0}, {4, 2}, BillboardMode::None, Color{1, 1, 1, 1}, false);
        add_sun(w, sunRotation, false);
        return mean_luma(g.render(w), 120, 70, 200, 110);
    };
    const float facing = render_with({0, 0, 0});  // shines along -Z onto the +Z face the camera sees
    const float away = render_with({0, 180, 0});  // shines along +Z onto its back
    CHECK(facing > away + 0.3f);
}

TEST_CASE("billboard: the sprite casts a shadow with the shape of its alpha") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!g.renderer.supports("cascadedShadows")) {
        MESSAGE("cascadedShadows is not supported on this GPU: the test did not run");
        return;
    }
    write_disc("assets/bb_disc.png", true, 64);
    write_disc("assets/bb_full.png", false, 64);
    // The pixels of the ground that the sprite's shadow darkens: the picture with the shadow against the one without it.
    auto shadow_pixels = [&](const char* texture, std::uint64_t* casters) {
        World w;
        add_camera(w, {0, 10, 0}, {0, 0, -1.2f});
        w.settings().ambientLight = Color{0.1f, 0.1f, 0.1f, 1};
        w.settings().shadowCascades = 1;
        w.settings().shadowDistance = 40;
        Entity ground = make(w, "ground", {0, 0, 0});
        w.get<Transform>(ground)->scale = {14, 1, 14};
        auto& m = w.add<MeshRenderer>(ground);
        m.mesh = "plane";
        m.color = Color{0.8f, 0.8f, 0.8f, 1};
        // A flat sprite (mode none, turned to lie down) floating over the ground: its shadow falls beside it, in plain view of the camera.
        const Entity sprite =
            add_billboard(w, texture, {0, 2.5f, 0}, {1.5f, 1.5f}, BillboardMode::None, Color{1, 0, 0, 1});
        w.get<Transform>(sprite)->rotation = {-90, 0, 0};
        add_sun(w, {-45, 0, 0}, true);
        const Image withShadow = g.render(w);
        if (casters) *casters = g.renderer.stats().shadowCasters;
        w.get<Billboard>(sprite)->castShadows = false;
        const Image without = g.render(w);
        if (casters) *casters -= g.renderer.stats().shadowCasters;
        return differing(withShadow, without, 0.08f);
    };
    std::uint64_t castersDisc = 0, castersFull = 0;
    const int disc = shadow_pixels("assets/bb_disc.png", &castersDisc);
    const int full = shadow_pixels("assets/bb_full.png", &castersFull);
    CHECK(castersDisc == 1);  // the sprite is one more shadow caster
    CHECK(castersFull == 1);
    CHECK(full > 200);
    // A disc of diameter 0.88 of the square covers pi / 4 * 0.88^2 = 0.61 of it, and its shadow the same share of the square's.
    const float ratio = float(disc) / float(std::max(full, 1));
    CHECK(ratio > 0.45f);
    CHECK(ratio < 0.8f);
}

// A cylindrical billboard that casts and receives shadows under a sun (the diorama case): its shadow on the ground has the shape of its alpha, and
// the sprite does not shadow itself (no dark stripes of shadow acne on its lit face).
TEST_CASE(
    "billboard: a cylindrical sprite that casts and receives shadows has an alpha-shaped ground shadow and no acne") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!g.renderer.supports("cascadedShadows")) {
        MESSAGE("cascadedShadows is not supported on this GPU: the test did not run");
        return;
    }
    write_disc("assets/bb_disc.png", true, 64);
    write_disc("assets/bb_full.png", false, 64);
    // The sprite's own picture (a box well inside the disc around its centre, which sits at the middle of the frame) and the rest.
    constexpr int kX0 = 152, kX1 = 168, kY0 = 86, kY1 = 94;
    struct Out {
        Image with, without;
    };
    auto render_pair = [&](const char* texture) {
        World w;
        add_camera(w, {0, 9, 3},
                   {0, 1, 0});  // steeply down: the sprite is a thin strip, the shadow behind it is in plain view
        w.settings().ambientLight = Color{0.1f, 0.1f, 0.1f, 1};
        w.settings().shadowCascades = 1;
        w.settings().shadowDistance = 40;
        Entity ground = make(w, "ground", {0, 0, 0});
        w.get<Transform>(ground)->scale = {14, 1, 14};
        auto& m = w.add<MeshRenderer>(ground);
        m.mesh = "plane";
        m.color = Color{0.8f, 0.8f, 0.8f, 1};
        // The sun shines from behind the camera toward -Z: the sprite's front is lit and its shadow falls behind it on the ground.
        const Entity sprite =
            add_billboard(w, texture, {0, 1, 0}, {2, 2}, BillboardMode::Cylindrical, Color{1, 0.4f, 0.3f, 1}, false);
        REQUIRE(w.get<Billboard>(sprite)->castShadows);
        REQUIRE(w.get<Billboard>(sprite)->receiveShadows);
        add_sun(w, {-45, 0, 0}, true);
        Out o;
        o.with = g.render(w);
        w.get<Billboard>(sprite)->castShadows = false;
        o.without = g.render(w);
        return o;
    };
    const Out disc = render_pair("assets/bb_disc.png");
    const Out full = render_pair("assets/bb_full.png");

    // No acne: the face of the sprite is drawn the same with its own shadow pass as without it, and it is lit evenly.
    for (const Out* o : {&disc, &full}) {
        int changed = 0;
        float lo = 1e9f, hi = -1.0f;
        for (int y = kY0; y < kY1; ++y)
            for (int x = kX0; x < kX1; ++x) {
                const Color a = o->with.pixel(x, y), b = o->without.pixel(x, y);
                if (std::fabs(a.r - b.r) > 0.04f || std::fabs(a.g - b.g) > 0.04f || std::fabs(a.b - b.b) > 0.04f)
                    ++changed;
                lo = std::min(lo, luma(a));
                hi = std::max(hi, luma(a));
            }
        CHECK(changed == 0);
        CHECK(hi > 0.15f);       // the sun lights it
        CHECK(lo > hi * 0.85f);  // no dark stripes across the face
    }

    // The ground shadow: the pixels the shadow darkens (the sprite's own face is the same with and without it, checked above).
    auto shadow_pixels = [&](const Out& o) {
        int n = 0;
        for (int y = 0; y < o.with.height; ++y)
            for (int x = 0; x < o.with.width; ++x) {
                const Color a = o.with.pixel(x, y), b = o.without.pixel(x, y);
                if (std::fabs(a.r - b.r) > 0.08f || std::fabs(a.g - b.g) > 0.08f || std::fabs(a.b - b.b) > 0.08f) ++n;
            }
        return n;
    };
    const int discShadow = shadow_pixels(disc), fullShadow = shadow_pixels(full);
    const float ratio = float(discShadow) / float(std::max(fullShadow, 1));
    MESSAGE("ground shadow pixels: disc ", discShadow, ", full ", fullShadow, ", ratio ", ratio);
    CHECK(fullShadow > 100);
    CHECK(discShadow > 60);
    CHECK(ratio >
          0.45f);  // a disc of 0.88 of the square covers 0.61 of it (a little more shows: the edge of a shadow is soft)
    CHECK(ratio < 0.92f);
}

TEST_CASE("billboard: the same scene draws the same picture twice") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    write_disc("assets/bb_disc.png", true);
    auto scene = [&](World& w) {
        add_camera(w, {1, 2, 6}, {0, 1, 0});
        w.settings().ambientLight = Color{0.1f, 0.1f, 0.1f, 1};
        add_billboard(w, "assets/bb_disc.png", {0, 1, 0}, {2, 2}, BillboardMode::Cylindrical, Color{1, 0.5f, 0.2f, 1},
                      false);
        add_billboard(w, "assets/bb_disc.png", {1.5f, 1, -1}, {2, 2}, BillboardMode::Spherical, Color{0.2f, 1, 0.2f, 1},
                      false);
        add_billboard(w, "assets/bb_disc.png", {-1.5f, 1, -1}, {2, 2}, BillboardMode::None, Color{0.2f, 0.4f, 1, 1},
                      false);
        add_sun(w, {-40, 20, 0}, false);
    };
    World a, b;
    scene(a);
    scene(b);
    const Image ia = g.render(a);
    const Image ib = g.render(b);
    CHECK(ia.rgba == ib.rgba);
    CHECK(g.render(a).rgba == ia.rgba);
    CHECK(differing(ia, g.render(a)) == 0);
}
