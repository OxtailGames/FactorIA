// The ground texture of a terrain (M128.3, renderer_ground.h): its layers, roads and decals composed into pages that the
// terrain reads with one lookup.
#include "test_util.h"

#include <algorithm>
#include <cmath>

#include "fa/scene/terrain.h"

using namespace fa;
using namespace fa::test;

namespace {

constexpr float kSide = 128.0f;

std::string write_heights(const char* name, bool wavy) {
    GrayImage16 g;
    g.width = g.height = 129;
    g.sixteenBit = true;
    g.samples.resize(std::size_t(129) * 129);
    for (int r = 0; r < 129; ++r)
        for (int c = 0; c < 129; ++c) {
            const double v = wavy ? 0.3 + 0.1 * std::sin(c * 0.11) * std::cos(r * 0.08) : 0.25;
            g.samples[std::size_t(r) * 129 + std::size_t(c)] = std::uint16_t(v * 65535.0);
        }
    const auto png = encode_png_gray16(g);
    const std::string file = fs::path_to_utf8(gfx().projectDir / name);
    REQUIRE(fs::write_bytes(file, png.data(), png.size()).ok());
    return file;
}

// A picture of `size` texels with squares of two colours, so a layer shows where it is and at what scale.
std::string write_checks(const char* name, int size, int square, const Color& a, const Color& b) {
    Image img;
    img.width = img.height = size;
    img.rgba.resize(std::size_t(size) * std::size_t(size) * 4);
    for (int y = 0; y < size; ++y)
        for (int x = 0; x < size; ++x) {
            const Color& c = ((x / square) + (y / square)) % 2 ? b : a;
            std::uint8_t* p = &img.rgba[(std::size_t(y) * std::size_t(size) + std::size_t(x)) * 4];
            p[0] = std::uint8_t(c.r * 255.0f);
            p[1] = std::uint8_t(c.g * 255.0f);
            p[2] = std::uint8_t(c.b * 255.0f);
            p[3] = 255;
        }
    const auto png = encode_png(img);
    const std::string file = fs::path_to_utf8(gfx().projectDir / name);
    REQUIRE(fs::write_bytes(file, png.data(), png.size()).ok());
    return file;
}

void add_camera(World& w, Vec3 pos, float pitchDeg, bool ortho, float orthoSize = 60.0f) {
    Entity cam = make(w, "cam", pos);
    auto& c = w.add<Camera>(cam);
    c.projection = ortho ? Projection::Orthographic : Projection::Perspective;
    c.fov = 60;
    c.orthoSize = orthoSize;
    c.farPlane = 2000.0f;
    w.get<Transform>(cam)->rotation = {pitchDeg, 0, 0};
}

void add_sun(World& w) {
    Entity sun = make(w, "sun", {0, 50, 0});
    w.get<Transform>(sun)->rotation = {-60, 35, 0};
    auto& l = w.add<Light>(sun);
    l.type = LightType::Directional;
    l.intensity = 1.4f;
    l.castShadows = false;
    w.settings().ambientLight = Color{0.3f, 0.3f, 0.3f, 1};
}

// A terrain of three layers, painted in three bands along x.
Entity add_terrain(World& w, const std::string& heightmap, const Vec3& at = {0, 0, 0}) {
    Entity e = make(w, "ground", at);
    auto& t = w.add<Terrain3D>(e);
    t.heightmap = heightmap;
    t.size = {kSide, kSide};
    t.heightScale = 40.0f;
    t.layers = Json::array();
    t.layers.push_back(
        Json{{"albedo", write_checks("gt_green.png", 64, 8, {0.2f, 0.5f, 0.15f, 1}, {0.3f, 0.6f, 0.2f, 1})},
             {"tileSize", 8.0}});
    t.layers.push_back(
        Json{{"albedo", write_checks("gt_red.png", 64, 16, {0.6f, 0.2f, 0.1f, 1}, {0.7f, 0.3f, 0.2f, 1})},
             {"tileSize", 12.0}});
    t.layers.push_back(
        Json{{"albedo", write_checks("gt_blue.png", 64, 32, {0.15f, 0.2f, 0.6f, 1}, {0.2f, 0.3f, 0.7f, 1})},
             {"tileSize", 16.0}});
    std::string problem;
    auto heights = w.terrain().heights(w, e, &problem);
    REQUIRE(heights);
    TerrainSplat& map = heights->splat[0];
    map.size = 64;
    map.rgba.assign(std::size_t(64) * 64 * 4, 0);
    for (int y = 0; y < 64; ++y)
        for (int x = 0; x < 64; ++x)
            map.rgba[std::size_t(y * 64 + x) * 4 + std::size_t(x < 22 ? 0 : x < 42 ? 1 : 2)] = 255;
    map.mark_dirty({0, 0, 63, 63});
    return e;
}

void set_ground(World& w, Entity e, bool on, float texelsPerMetre = 8.0f) {
    auto& t = *w.get<Terrain3D>(e);
    t.groundTexture = on ? GroundTextureMode::On : GroundTextureMode::Off;
    t.groundTexelsPerMetre = texelsPerMetre;
}

// Draws until the layers are in and a frame composes no page.
Image settled(Gfx& g, World& w) {
    g.render(w);
    g.renderer.wait_terrain_loaded();
    Image img;
    for (int i = 0; i < 80; ++i) {
        img = g.render(w);
        if (g.renderer.stats().groundPagesComposed == 0) return img;
    }
    FAIL("the ground texture still composes pages after 80 frames");
    return img;
}

// The mean difference of the colours of two pictures, 0..1, and the share of pixels further apart than `over`.
std::pair<float, float> differences(const Image& a, const Image& b, float over = 0.1f) {
    REQUIRE(a.width == b.width);
    REQUIRE(a.height == b.height);
    double sum = 0.0;
    int far_apart = 0;
    for (int y = 0; y < a.height; ++y)
        for (int x = 0; x < a.width; ++x) {
            const Color p = a.pixel(x, y), q = b.pixel(x, y);
            const float d = std::max({std::fabs(p.r - q.r), std::fabs(p.g - q.g), std::fabs(p.b - q.b)});
            sum += d;
            if (d > over) ++far_apart;
        }
    const double n = double(a.width) * a.height;
    return {float(sum / n), float(far_apart / n)};
}

}  // namespace

TEST_CASE("ground texture: the composed picture matches the layered one, from above, oblique and far") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string heightmap = write_heights("gt_wavy.png", true);
    struct Shot {
        const char* name;
        Vec3 camera;
        float pitch;
        bool ortho;
    };
    for (const Shot& shot : {Shot{"above", {0, 100, 0}, -90.0f, true}, Shot{"oblique", {0, 30, 55}, -28.0f, false},
                             Shot{"far", {0, 120, 220}, -28.0f, false}}) {
        CAPTURE(shot.name);
        World w;
        add_camera(w, shot.camera, shot.pitch, shot.ortho, 80.0f);
        add_sun(w);
        const Entity ground = add_terrain(w, heightmap);
        const Image layered = settled(g, w);
        CHECK(g.renderer.stats().groundPages == 0);
        set_ground(w, ground, true);
        const Image composed = settled(g, w);
        CHECK(g.renderer.stats().groundPages > 0);
        CHECK(g.renderer.stats().groundBytes > 0);
        const auto [mean, apart] = differences(layered, composed);
        CAPTURE(mean);
        CAPTURE(apart);
        CHECK(mean < 0.03f);
        CHECK(apart < 0.12f);  // the edges of the checks and of the bands
        // Off again: the picture is the layered one, byte for byte.
        set_ground(w, ground, false);
        CHECK(settled(g, w).rgba == layered.rgba);
    }
}

TEST_CASE("ground texture: a still view composes nothing, a paint stroke only its pages, and never past the budget") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string heightmap = write_heights("gt_flat.png", false);
    World w;
    add_camera(w, {0, 60, 0}, -90.0f, true, 20.0f);  // 71 x 40 m: some twenty pages of 16 texels a metre
    add_sun(w);
    const Entity ground = add_terrain(w, heightmap);
    set_ground(w, ground, true, 16.0f);
    g.render(w);
    g.renderer.wait_terrain_loaded();
    int frames = 0;
    for (; frames < 80; ++frames) {
        g.render(w);
        const int composed = g.renderer.stats().groundPagesComposed;
        CHECK(composed <= 16);  // the frame's budget
        if (composed == 0) break;
    }
    REQUIRE(frames < 80);
    const int resident = g.renderer.stats().groundPages;
    CHECK(resident > 8);
    for (int i = 0; i < 5; ++i) {
        g.render(w);
        CHECK(g.renderer.stats().groundPagesComposed == 0);
    }
    const Image before = settled(g, w);
    // One stroke near the middle: a few pages, not all of them, and the picture changes where it was painted.
    std::string problem;
    auto heights = w.terrain().heights(w, ground, &problem);
    REQUIRE(heights);
    TerrainSplat& map = heights->splat[0];
    for (int y = 30; y < 34; ++y)
        for (int x = 30; x < 34; ++x) {
            std::uint8_t* px = &map.rgba[std::size_t(y * 64 + x) * 4];
            px[0] = px[1] = 0;
            px[2] = 255;
        }
    map.mark_dirty({30, 30, 33, 33});
    g.render(w);
    const int redrawn = g.renderer.stats().groundPagesComposed;
    CHECK(redrawn > 0);
    CHECK(redrawn < resident / 2 + 1);
    const Image after = settled(g, w);
    CHECK(after.pixel(160, 90).b > after.pixel(160, 90).r);
    CHECK(before.pixel(160, 90).r > before.pixel(160, 90).b);
    CHECK(differences(before, after).second < 0.05f);
    // The same pages as composing from nothing: the old content is replaced, not blended with.
    set_ground(w, ground, false);
    const Image layered = settled(g, w);
    CHECK(differences(layered, after).first < 0.03f);
}

TEST_CASE("ground texture: a view that needs more pages than fit gets them coarser, and settles") {
    Gfx g(1280, 720);
    REQUIRE(g.ok);
    const std::string heightmap = write_heights("gt_flat.png", false);
    World w;
    // Straight down, a pixel 1.9 texels wide: the finest level over 76 x 43 m is some three hundred pages.
    add_camera(w, {0, 60, 0}, -90.0f, true, 21.4f);
    add_sun(w);
    const Entity ground = add_terrain(w, heightmap);
    set_ground(w, ground, true, 32.0f);
    const Image composed = settled(g, w);
    CHECK(g.renderer.stats().groundPages > 100);
    CHECK(g.renderer.stats().groundPages <= 224);  // seven eighths of the 256 the atlases hold
    for (int i = 0; i < 5; ++i) {
        g.render(w);
        CHECK(g.renderer.stats().groundPagesComposed == 0);
    }
    set_ground(w, ground, false);
    CHECK(differences(settled(g, w), composed).first < 0.03f);
}

TEST_CASE("ground texture: a road and a ground decal are composed, follow their moves and are not drawn again") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string heightmap = write_heights("gt_flat_road.png", false);
    World w;
    add_camera(w, {0, 60, 0}, -90.0f, true, 30.0f);
    add_sun(w);
    const Entity ground = add_terrain(w, heightmap);  // flat at y = 10
    set_ground(w, ground, true);
    const Entity road = make(w, "road", {0, 10.0f, -10.0f});
    {
        auto& m = w.add<MeshRenderer>(road);
        m.mesh = "cube";
        m.color = Color{0.9f, 0.9f, 0.1f, 1};
        m.inGroundTexture = true;
        w.get<Transform>(road)->scale = {40.0f, 0.05f, 4.0f};
    }
    const Entity paint = make(w, "paint", {0, 10.0f, 12.0f});
    {
        auto& d = w.add<Decal>(paint);
        d.color = Color{0.05f, 0.9f, 0.9f, 1};
        d.inGroundTexture = true;
        w.get<Transform>(paint)->rotation = {-90.0f, 0, 0};  // a decal projects along its forward
        w.get<Transform>(paint)->scale = {8.0f, 8.0f, 4.0f};
    }
    // The camera looks down: 3 pixels per metre, -z is up.
    auto at = [](const Image& img, float x, float z) {
        return img.pixel(int(std::floor(160.0f + x * 3.0f)), int(std::floor(90.0f + z * 3.0f)));
    };
    auto yellow = [](const Color& c) { return c.r > 0.5f && c.g > 0.5f && c.b < 0.3f; };
    auto cyan = [](const Color& c) { return c.g > 0.5f && c.b > 0.5f && c.r < 0.3f; };
    Image img = settled(g, w);
    CHECK(g.renderer.stats().groundPages > 0);
    CHECK(g.renderer.stats().meshes == 0);  // the road is the ground's now
    CHECK(g.renderer.stats().decals == 0);
    CHECK(yellow(at(img, -5.0f, -10.0f)));
    CHECK(cyan(at(img, 0.0f, 12.0f)));
    // With the meshes in shared buffers (Renderer::set_geometry_pool) the pages are composed again and look the same.
    // Two meshes: one of them starts past the beginning of the shared vertex buffer.
    {
        const Entity disc = make(w, "disc", {-30.0f, 10.0f, 2.0f});
        auto& m = w.add<MeshRenderer>(disc);
        m.mesh = "cylinder";
        m.color = Color{0.9f, 0.9f, 0.1f, 1};
        m.inGroundTexture = true;
        w.get<Transform>(disc)->scale = {6.0f, 0.05f, 6.0f};
        g.renderer.clear_asset_cache();  // other cases leave meshes loaded: the count below is of this world
        const Image own = settled(g, w);
        CHECK(yellow(at(own, -30.0f, 2.0f)));
        g.renderer.set_geometry_pool(true);
        g.render(w);
        CHECK(g.renderer.stats().groundPagesComposed > 0);
        const Image shared = settled(g, w);
        CHECK(g.renderer.geometry_pool_stats().meshes == 2);
        CHECK(shared.rgba == own.rgba);
        g.renderer.set_geometry_pool(false);
        w.destroy(disc);
        img = settled(g, w);
    }
    // Both move: the old places are the ground again, the new ones have them.
    w.get<Transform>(road)->position = {0, 10.0f, 0.0f};
    w.get<Transform>(paint)->position = {20.0f, 10.0f, 12.0f};
    img = settled(g, w);
    CHECK(yellow(at(img, -5.0f, 0.0f)));
    CHECK_FALSE(yellow(at(img, -5.0f, -10.0f)));
    CHECK(cyan(at(img, 20.0f, 12.0f)));
    CHECK_FALSE(cyan(at(img, 0.0f, 12.0f)));
    // Without the ground texture both are drawn as ever.
    set_ground(w, ground, false);
    img = settled(g, w);
    CHECK(g.renderer.stats().meshes == 1);
    CHECK(g.renderer.stats().decals == 1);
    CHECK(yellow(at(img, -5.0f, 0.0f)));
    CHECK(cyan(at(img, 20.0f, 12.0f)));
    // And removed: nothing of them is left in the pages.
    set_ground(w, ground, true);
    w.destroy(road);
    w.destroy(paint);
    img = settled(g, w);
    CHECK_FALSE(yellow(at(img, -5.0f, 0.0f)));
    CHECK_FALSE(cyan(at(img, 20.0f, 12.0f)));
}

TEST_CASE("ground texture: two terrains, two cameras and a hole") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string heightmap = write_heights("gt_flat_two.png", false);
    World w;
    add_camera(w, {0, 100, 0}, -90.0f, true, 80.0f);
    add_sun(w);
    const Entity left = add_terrain(w, heightmap, {-70.0f, 0, 0});
    const Entity right = add_terrain(w, heightmap, {70.0f, 0, 0});
    const Entity second = make(w, "cam2", {-70.0f, 40.0f, 30.0f});
    {
        auto& c = w.add<Camera>(second);
        c.fov = 60;
        c.viewport = {0.6f, 0.0f, 0.4f, 0.4f};
        w.get<Transform>(second)->rotation = {-50.0f, 0, 0};
    }
    std::string problem;
    auto heights = w.terrain().heights(w, right, &problem);
    REQUIRE(heights);
    const auto cells = std::size_t(heights->cells());
    heights->holes.assign(cells * cells, 0);
    for (std::size_t r = 50; r < 80; ++r)
        for (std::size_t c = 50; c < 80; ++c) heights->holes[r * cells + c] = 1;
    heights->holes_replaced();
    const Image layered = settled(g, w);
    set_ground(w, left, true);
    set_ground(w, right, true);
    const Image composed = settled(g, w);
    CHECK(g.renderer.stats().groundPages >= 2);
    const auto [mean, apart] = differences(layered, composed);
    CHECK(mean < 0.03f);
    CHECK(apart < 0.12f);
    // One on, one off: the other keeps its layers.
    set_ground(w, left, false);
    CHECK(differences(layered, settled(g, w)).first < 0.03f);
}

TEST_CASE("ground texture: a mesh with groundBlend fades into the ground at its base, and only with a ground texture") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string heightmap = write_heights("gt_flat_blend.png", false);
    World w;
    add_camera(w, {0, 14.0f, 40.0f}, 0.0f, true, 9.0f);  // looks along -z: 10 pixels a metre, y = 14 in the middle
    add_sun(w);
    const Entity ground = add_terrain(w, heightmap);  // flat at y = 10, green on the left third (x < -20)
    const Entity rock = make(w, "rock", {-32.0f, 13.0f, 0.0f});
    {
        auto& m = w.add<MeshRenderer>(rock);
        m.mesh = "cube";
        m.color = Color{0.9f, 0.9f, 0.9f, 1};
        m.groundBlend = 3.0f;
        w.get<Transform>(rock)->scale = {8.0f, 8.0f, 8.0f};  // from y = 9 to 17
    }
    w.get<Transform>(w.find("cam"))->position.x = -32.0f;
    // The pixel of the front face at the height y.
    auto at = [](const Image& img, float y) { return img.pixel(160, int(std::floor(90.0f - (y - 14.0f) * 10.0f))); };
    auto white = [](const Color& c) { return std::fabs(c.r - c.g) < 0.08f && std::fabs(c.g - c.b) < 0.12f; };
    auto green = [](const Color& c) { return c.g > c.r + 0.08f && c.g > c.b + 0.08f; };
    const Image plain = settled(g, w);
    CHECK(white(at(plain, 10.2f)));  // no ground texture: the mesh as it is
    set_ground(w, ground, true);
    const Image img = settled(g, w);
    CHECK(green(at(img, 10.1f)));
    CHECK(white(at(img, 14.0f)));
    CHECK(white(at(img, 16.5f)));
    CHECK(g.renderer.stats().meshes == 1);  // drawn by itself, over the ground
    // The virtualPages view colours the ground by the level of the pages it reads.
    World above;
    add_camera(above, {0, 60, 0}, -90.0f, true, 20.0f);
    add_sun(above);
    set_ground(above, add_terrain(above, heightmap), true);
    const Image lit = settled(g, above);
    g.renderer.set_debug_view(DebugView::VirtualPages);
    const Image pages = settled(g, above);
    g.renderer.set_debug_view(DebugView::None);
    CHECK(differences(lit, pages).second > 0.5f);
    CHECK(differences(lit, settled(g, above)).second == 0.0f);
    w.get<MeshRenderer>(rock)->groundBlend = 0.0f;
    CHECK(white(at(settled(g, w), 10.1f)));
}

TEST_CASE("ground texture: another splat map in the same place is composed again, whatever its version") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string heightmap = write_heights("gt_flat_swap.png", false);
    World w;
    add_camera(w, {0, 60, 0}, -90.0f, true, 30.0f);
    add_sun(w);
    const Entity ground = add_terrain(w, heightmap);
    set_ground(w, ground, true);
    const Image before = settled(g, w);
    CHECK(before.pixel(160, 90).r > before.pixel(160, 90).b);  // the red band
    std::string problem;
    auto heights = w.terrain().heights(w, ground, &problem);
    REQUIRE(heights);
    TerrainSplat other;  // all of the blue layer
    other.size = 64;
    other.rgba.assign(std::size_t(64) * 64 * 4, 0);
    for (std::size_t i = 0; i < std::size_t(64) * 64; ++i) other.rgba[i * 4 + 2] = 255;
    while (other.version < heights->splat[0].version) other.mark_dirty({0, 0, 0, 0});
    REQUIRE(other.version == heights->splat[0].version);
    heights->splat[0] = other;
    const Image after = settled(g, w);
    CHECK(after.pixel(160, 90).b > after.pixel(160, 90).r);
    CHECK(after.pixel(20, 90).b > after.pixel(20, 90).g);
}

TEST_CASE("ground texture: decals that cross follow their sortOrder when it changes") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string heightmap = write_heights("gt_flat_order.png", false);
    World w;
    add_camera(w, {0, 60, 0}, -90.0f, true, 30.0f);
    add_sun(w);
    const Entity ground = add_terrain(w, heightmap);
    set_ground(w, ground, true);
    auto paint = [&](const char* name, const Color& color, int order) {
        const Entity e = make(w, name, {0, 10.0f, 0});
        auto& d = w.add<Decal>(e);
        d.color = color;
        d.sortOrder = order;
        d.inGroundTexture = true;
        w.get<Transform>(e)->rotation = {-90.0f, 0, 0};
        w.get<Transform>(e)->scale = {8.0f, 8.0f, 4.0f};
        return e;
    };
    const Entity cyan = paint("cyan", {0.05f, 0.9f, 0.9f, 1}, 0);
    const Entity yellow = paint("yellow", {0.9f, 0.9f, 0.05f, 1}, 1);
    Color c = settled(g, w).pixel(160, 90);
    CHECK(c.r > c.b);
    w.get<Decal>(cyan)->sortOrder = 2;
    c = settled(g, w).pixel(160, 90);
    CHECK(c.b > c.r);
    // Level: the later entity is on top, and stays there.
    w.get<Decal>(cyan)->sortOrder = 1;
    c = settled(g, w).pixel(160, 90);
    CHECK((c.r > c.b) == (yellow.bits() > cyan.bits()));
    g.render(w);
    CHECK(g.renderer.stats().groundPagesComposed == 0);
}

TEST_CASE("ground texture: normal maps light the composed ground as they light the layers") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string heightmap = write_heights("gt_wavy_normal.png", true);
    // Squares that lean to one side and the other, in x and in y: a flipped or forgotten axis changes the light.
    const std::string normals = write_checks("gt_lean.png", 64, 32, {0.8f, 0.7f, 0.85f, 1}, {0.2f, 0.4f, 0.85f, 1});
    World w;
    add_camera(w, {0, 30, 55}, -28.0f, false);
    add_sun(w);
    w.get<Transform>(w.find("sun"))->rotation = {-20, 60, 0};  // grazing
    const Entity ground = add_terrain(w, heightmap);
    const Image smooth = settled(g, w);
    for (Json& layer : w.get<Terrain3D>(ground)->layers) layer["normal"] = normals;
    const Image layered = settled(g, w);
    REQUIRE(differences(smooth, layered).first > 0.03f);  // the maps do something here
    set_ground(w, ground, true);
    const Image composed = settled(g, w);
    CHECK(g.renderer.stats().groundPages > 0);
    const auto [mean, apart] = differences(layered, composed);
    CAPTURE(mean);
    CAPTURE(apart);
    CHECK(mean < 0.03f);
    CHECK(apart < 0.12f);
}

TEST_CASE("ground texture: the children of a LodGroup are drawn by themselves") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string heightmap = write_heights("gt_flat_lod.png", false);
    World w;
    add_camera(w, {0, 60, 0}, -90.0f, true, 30.0f);
    add_sun(w);
    const Entity ground = add_terrain(w, heightmap);
    set_ground(w, ground, true);
    const Entity group = make(w, "group", {0, 10.0f, 0});
    w.add<LodGroup>(group).thresholds = ArrayF32{1000.0f};
    for (const char* name : {"near", "away"}) {
        const Entity child = make(w, name, {0, 0, 0});
        w.set_parent(child, group);
        auto& m = w.add<MeshRenderer>(child);
        m.mesh = "cube";
        m.inGroundTexture = true;
        w.get<Transform>(child)->scale = {8.0f, 0.05f, 8.0f};
    }
    settled(g, w);
    CHECK(g.renderer.stats().meshes == 1);  // the child this camera shows, not one painted into the ground
}
