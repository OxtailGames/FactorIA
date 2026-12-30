// Terrain relief on a GPU (Terrain.displacement, docs/BIG_WORLDS_RELIEF.md): the layers' height maps move the ground near the
// camera. The CPU side (levels, budget, watertight edges) is in terrain_lod_tests.cpp.
#include "test_util.h"

#include <algorithm>
#include <cmath>
#include <functional>

#include "fa/core/import_limits.h"
#include "fa/core/log.h"
#include "fa/scene/foliage.h"
#include "fa/scene/terrain.h"
#include "fa/scene/terrain_relief.h"
#include "render_internal.h"
#include "renderer_gpu_scene.h"
#include "renderer_test_access.h"

using namespace fa;
using namespace fa::test;

namespace {

constexpr float kGround = 4.0f;  // metres: every flat terrain here (0.1 of a 40 m scale)

std::string project_file(const char* name) { return fs::path_to_utf8(gfx().projectDir / name); }

std::string write_heights(const char* name, int samples, const std::function<double(int, int)>& at) {
    GrayImage16 g;
    g.width = g.height = samples;
    g.sixteenBit = true;
    g.samples.resize(std::size_t(samples) * std::size_t(samples));
    for (int r = 0; r < samples; ++r)
        for (int c = 0; c < samples; ++c)
            g.samples[std::size_t(r) * std::size_t(samples) + std::size_t(c)] =
                std::uint16_t(std::clamp(at(c, r), 0.0, 1.0) * 65535.0);
    const auto png = encode_png_gray16(g);
    const std::string file = project_file(name);
    REQUIRE(fs::write_bytes(file, png.data(), png.size()).ok());
    return file;
}

// A square grey picture: `at(x, y)` in 0..1.
std::string write_picture(const char* name, int size, const std::function<double(int, int)>& at) {
    Image img;
    img.width = img.height = size;
    img.rgba.resize(std::size_t(size) * std::size_t(size) * 4);
    for (int y = 0; y < size; ++y)
        for (int x = 0; x < size; ++x) {
            const auto v = std::uint8_t(std::lround(std::clamp(at(x, y), 0.0, 1.0) * 255.0));
            std::uint8_t* p = &img.rgba[std::size_t(y * size + x) * 4];
            p[0] = p[1] = p[2] = v;
            p[3] = 255;
        }
    const auto png = encode_png(img);
    const std::string file = project_file(name);
    REQUIRE(fs::write_bytes(file, png.data(), png.size()).ok());
    return file;
}

std::string noise_map(const char* name) {
    return write_picture(name, 64, [](int x, int y) {
        std::uint32_t h = std::uint32_t(x / 4) * 374761393u + std::uint32_t(y / 4) * 668265263u;
        h = (h ^ (h >> 13)) * 1274126177u;
        return double((h >> 8) & 255u) / 255.0;
    });
}

Entity add_camera(World& w, Vec3 pos, float pitchDeg, float orthoHalfHeight = 0.0f) {
    Entity cam = make(w, "cam", pos);
    auto& c = w.add<Camera>(cam);
    c.projection = orthoHalfHeight > 0.0f ? Projection::Orthographic : Projection::Perspective;
    c.fov = 60;
    if (orthoHalfHeight > 0.0f) c.orthoSize = orthoHalfHeight;
    c.farPlane = 500.0f;
    w.get<Transform>(cam)->rotation = {pitchDeg, 0, 0};
    return cam;
}

Entity add_sun(World& w, Vec3 rotation, bool shadows) {
    Entity sun = make(w, "sun", {0, 50, 0});
    w.get<Transform>(sun)->rotation = rotation;
    auto& l = w.add<Light>(sun);
    l.type = LightType::Directional;
    l.intensity = 1.4f;
    l.castShadows = shadows;
    w.settings().ambientLight = Color{0.3f, 0.3f, 0.3f, 1};
    return sun;
}

// A terrain of `side` metres with one layer whose map is `map` (tileSize metres a tile, `scale` metres from black to white).
Entity add_ground(World& w, const std::string& heights, float side, const std::string& map, float scale,
                  float tile = 4.0f, float middle = 0.5f) {
    Entity e = make(w, "ground", {0, 0, 0});
    auto& t = w.add<Terrain3D>(e);
    t.heightmap = heights;
    t.size = {side, side};
    t.heightScale = 40.0f;
    t.layers = Json::array();
    t.layers.push_back(Json{
        {"tileSize", tile}, {"displacementMap", map}, {"displacementScale", scale}, {"displacementMiddle", middle}});
    t.displacement = true;
    return e;
}

// The layers' maps are read by a job: the first frame draws the ground flat, the one after it is adopted moves it.
Image render_loaded(Gfx& g, World& w) {
    g.render(w);
    g.renderer.wait_terrain_loaded();
    return g.render(w);
}

int differing(const Image& a, const Image& b) {
    int n = 0;
    for (int y = 0; y < a.height; ++y)
        for (int x = 0; x < a.width; ++x) {
            const Color p = a.pixel(x, y), q = b.pixel(x, y);
            if (p.r != q.r || p.g != q.g || p.b != q.b) ++n;
        }
    return n;
}

float diff_from(const Color& a, const Color& b) {
    return std::max({std::fabs(a.r - b.r), std::fabs(a.g - b.g), std::fabs(a.b - b.b)});
}

}  // namespace

TEST_CASE("terrain relief: off by default, and nothing changes without a map or a budget") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string flat = write_heights("relief_flat.png", 33, [](int, int) { return 0.1; });
    const std::string map = noise_map("relief_noise.png");
    World w;
    add_camera(w, {0, kGround + 3.0f, 6.0f}, -35.0f);
    add_sun(w, {-50, 35, 0}, false);
    const Entity ground = add_ground(w, flat, 16.0f, map, 0.3f);
    auto& t = *w.get<Terrain3D>(ground);
    t.displacement = false;
    const Image off = render_loaded(g, w);
    const std::uint32_t trianglesOff = g.renderer.stats().terrainTriangles;
    t.displacement = true;
    const Image on = render_loaded(g, w);
    CHECK(g.renderer.stats().terrainTriangles > trianglesOff);
    CHECK(differing(off, on) > 200);
    // No budget: the same picture and the same triangles as off.
    const std::uint64_t budget = w.terrain_relief_triangles();
    CHECK(budget == 500'000);
    w.set_terrain_relief_triangles(0);
    const Image none = render_loaded(g, w);
    CHECK(g.renderer.stats().terrainTriangles == trianglesOff);
    CHECK(differing(off, none) == 0);
    w.set_terrain_relief_triangles(budget);
    // Turned off again: back to the first picture.
    t.displacement = false;
    CHECK(differing(off, render_loaded(g, w)) == 0);
    CHECK(g.renderer.stats().terrainTriangles == trianglesOff);
}

TEST_CASE("terrain relief: the drawn silhouette follows the CPU height within a pixel") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    // An 8 m terrain with one wave of the map every 4 m along x: the far edge is the top of the picture.
    const std::string flat = write_heights("relief_edge.png", 33, [](int, int) { return 0.1; });
    const std::string map = write_picture(
        "relief_wave.png", 64, [](int x, int) { return 0.5 + 0.5 * std::sin(6.283185307 * (x + 0.5) / 64); });
    World w;
    const float pitch = -10.0f, camZ = 3.5f, camY = kGround + 1.3f, halfHeight = 1.5f;
    add_camera(w, {0, camY, camZ}, pitch, halfHeight);
    add_sun(w, {-50, 35, 0}, false);
    const Entity ground = add_ground(w, flat, 8.0f, map, 0.6f);
    const Image img = render_loaded(g, w);
    std::string problem;
    const auto heights = w.terrain().heights(w, ground, &problem);
    REQUIRE(heights);
    const fa::TerrainReliefLayers layers = fa::terrain_relief_layers(*w.get<Terrain3D>(ground));
    const fa::TerrainReliefMaps maps = fa::load_terrain_relief_maps(layers, ImportLimits{});
    REQUIRE(maps.mask == 1u);
    // The vertices near the far edge are 0.125 m apart (two levels of 0.25 m cells: a 4 m tile over 32 vertices).
    const float spacing = 0.125f;
    auto height_at = [&](float x) {
        return fa::terrain_relief_height(maps, layers, *heights, 0.0f, x / 8.0f + 0.5f, 0.0f, x, -4.0f, spacing);
    };
    const float cs = std::cos(radians(-pitch)), sn = std::sin(radians(-pitch));
    const float perMetre = 90.0f / halfHeight;
    const Color sky = img.pixel(1, 1);
    int checked = 0;
    float worst = 0.0f;
    for (int px = 4; px < img.width - 4; px += 3) {
        const float x = (float(px) + 0.5f - 160.0f) / perMetre;
        const float x0 = std::floor(x / spacing) * spacing;
        const float t = (x - x0) / spacing;
        const float h = kGround + height_at(x0) * (1.0f - t) + height_at(x0 + spacing) * t;
        const float edge = 90.0f - ((h - camY) * cs + (camZ + 4.0f) * sn) * perMetre;  // the row the edge crosses
        int top = -1;
        for (int py = 0; py < img.height; ++py)
            if (diff_from(img.pixel(px, py), sky) > 0.04f) {
                top = py;
                break;
            }
        REQUIRE(top >= 0);
        worst = std::max(worst, std::fabs(float(top) + 0.5f - std::max(edge, 0.5f) - 0.5f));
        ++checked;
    }
    CHECK(checked > 90);
    CHECK(worst <= 1.0f);
    // The wave is there to be followed: without it the edge is a straight line.
    w.get<Terrain3D>(ground)->displacement = false;
    CHECK(differing(img, render_loaded(g, w)) > 1000);
}

TEST_CASE("terrain relief: no cracks seen against a magenta sky from eight distances") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string hill = write_heights("relief_hill.png", 129, [](int c, int r) {
        return 0.1 + 0.05 * std::sin(c * 0.23) * std::cos(r * 0.31) + 0.02 * std::sin(c * 0.9 + r * 0.7);
    });
    const std::string map = noise_map("relief_noise2.png");
    World w;
    const Entity cam = add_camera(w, {0.3f, kGround, 20.0f}, -60.0f);
    add_sun(w, {-50, 35, 0}, false);
    w.settings().skyColor = Color{1, 0, 1, 1};
    w.settings().horizonColor = Color{1, 0, 1, 1};
    add_ground(w, hill, 128.0f, map, 0.5f, 2.0f);
    render_loaded(g, w);
    for (const float above : {1.5f, 3.0f, 5.0f, 8.0f, 11.0f, 15.0f, 21.0f, 30.0f}) {
        w.get<Transform>(cam)->position = {0.3f, kGround + 3.0f + above, above * 0.55f};
        const Image img = g.render(w);
        int holes = 0;
        for (int y = 0; y < img.height; ++y)
            for (int x = 0; x < img.width; ++x) {
                const Color p = img.pixel(x, y);
                holes += p.r > 0.8f && p.g < 0.2f && p.b > 0.8f;
            }
        CAPTURE(above);
        CHECK(holes == 0);
    }
}

TEST_CASE("terrain relief: a camera that turns and turns back sees the same ground") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string flat = write_heights("relief_turn.png", 33, [](int, int) { return 0.1; });
    const std::string map = noise_map("relief_noise3.png");
    World w;
    const Entity cam = add_camera(w, {0, kGround + 3.0f, 4.0f}, -40.0f);
    add_sun(w, {-50, 35, 0}, false);
    add_ground(w, flat, 16.0f, map, 0.3f);
    const Image first = render_loaded(g, w);
    w.get<Transform>(cam)->rotation = {-40, 140, 0};
    g.render(w);
    w.get<Transform>(cam)->rotation = {-40, 0, 0};
    CHECK(differing(first, g.render(w)) == 0);
}

TEST_CASE("terrain relief: the relief casts shadows") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string flat = write_heights("relief_ridge_flat.png", 33, [](int, int) { return 0.1; });
    // A thin ridge along x at z = 0 (the map repeats every 8 m: its first and last rows).
    const std::string ridge =
        write_picture("relief_ridge_map.png", 64, [](int, int y) { return y < 2 || y > 61 ? 1.0 : 0.0; });
    World w;
    add_camera(w, {0, kGround + 8.0f, 0}, -90.0f, 4.0f);  // straight down: 22.5 pixels a metre
    add_sun(w, {-20, 180, 0}, true);                      // low, from -Z or +Z: one side of the ridge is in its shadow
    const Entity ground = add_ground(w, flat, 16.0f, ridge, 0.8f, 8.0f, 0.0f);
    const Image on = render_loaded(g, w);
    w.get<Terrain3D>(ground)->displacement = false;
    const Image off = render_loaded(g, w);
    // 1.5 m to either side of the ridge: one side went dark, the other did not.
    const int row = int(1.5f * 22.5f);
    const float before = on.pixel(160, 90 - row).g - off.pixel(160, 90 - row).g;
    const float after = on.pixel(160, 90 + row).g - off.pixel(160, 90 + row).g;
    CHECK(std::min(before, after) < -0.08f);
    CHECK(std::fabs(std::max(before, after)) < 0.03f);
}

TEST_CASE("terrain relief: a constant map lifts the ground and the foliage that stands on it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string flat = write_heights("relief_lift.png", 33, [](int, int) { return 0.1; });
    const std::string white = write_picture("relief_white.png", 4, [](int, int) { return 1.0; });
    const auto field = [](const char* name, float y) {
        std::vector<FoliageInstance> plants;
        for (int k = 0; k < 9; ++k) {
            FoliageInstance f;
            f.position = {float(k % 3 - 1) * 2.0f, y, float(k / 3 - 1) * 2.0f};
            f.scale = 0.5f;
            plants.push_back(f);
        }
        const std::string file = project_file(name);
        const auto wrote = write_foliage(file, plants, 1);
        REQUIRE_MESSAGE(wrote.ok(), (wrote.ok() ? "" : wrote.error().message));
        return file;
    };
    auto scene = [&](World& w, bool relief) {
        add_camera(w, {0, kGround + 8.0f, 6.0f}, -55.0f, 4.0f);
        add_sun(w, {-50, 35, 0}, false);
        const Entity ground = add_ground(w, flat, 16.0f, white, 0.3f, 4.0f, 0.0f);
        auto& t = *w.get<Terrain3D>(ground);
        t.displacement = relief;
        if (!relief) t.heightOffset = 0.3f;  // the same ground, made with the heightmap
        const Entity forest = make(w, "forest", {0, 0, 0});
        w.add<Foliage>(forest).instances =
            field(relief ? "relief_on.foliage" : "relief_ref.foliage", relief ? kGround : kGround + 0.3f);
    };
    auto picture = [&](World& w) {
        g.render(w);
        g.renderer.wait_terrain_loaded();
        g.renderer.wait_foliage_loaded();
        g.render(w);
        return g.render(w);
    };
    World moved, built;
    scene(moved, true);
    scene(built, false);
    const Image a = picture(moved);
    const Image b = picture(built);
    int unlike = 0;
    for (int y = 0; y < a.height; ++y)
        for (int x = 0; x < a.width; ++x) unlike += diff_from(a.pixel(x, y), b.pixel(x, y)) > 0.02f;
    CHECK(unlike < 30);
    // Not on the ground (2 m above it): left where it is.
    World high;
    scene(high, true);
    high.get<Foliage>(high.find("forest"))->instances = field("relief_high.foliage", kGround + 2.0f);
    World highRef;
    scene(highRef, false);
    highRef.get<Foliage>(highRef.find("forest"))->instances = field("relief_high.foliage", kGround + 2.0f);
    const Image c = picture(high);
    const Image d = picture(highRef);
    int apart = 0;
    for (int y = 0; y < c.height; ++y)
        for (int x = 0; x < c.width; ++x) apart += diff_from(c.pixel(x, y), d.pixel(x, y)) > 0.02f;
    CHECK(apart < 30);
}

TEST_CASE("terrain relief: virtual shadow pages follow painted splats and heightBlend under a still camera") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    if (!g.renderer.supports("virtualShadows")) return;
    const std::string flat = write_heights("relief_vsm_flat.png", 33, [](int, int) { return 0.1; });
    const std::string level = write_picture("relief_vsm_level.png", 4, [](int, int) { return 0.5; });
    const std::string ridge =
        write_picture("relief_vsm_ridge.png", 64, [](int, int y) { return y < 2 || y > 61 ? 1.0 : 0.0; });
    const std::string splat = project_file("relief_vsm_splat.png");
    {
        Image img;
        img.width = img.height = 32;
        img.rgba.assign(32 * 32 * 4, 0);
        for (std::size_t i = 0; i < img.rgba.size(); i += 4) img.rgba[i] = 255;  // layer 0 everywhere
        const auto png = encode_png(img);
        REQUIRE(fs::write_bytes(splat, png.data(), png.size()).ok());
    }
    World w;
    add_camera(w, {0, kGround + 8.0f, 0}, -90.0f);
    add_sun(w, {-20, 180, 0}, true);
    w.settings().shadowMethod = ShadowMethod::Virtual;
    w.settings().shadowDistance = 40.0f;
    // Layer 0 is level ground, layer 1 a thin ridge every 8 m.
    const Entity ground = add_ground(w, flat, 16.0f, level, 0.5f, 8.0f);
    Terrain3D& t = *w.get<Terrain3D>(ground);
    t.layers.push_back(
        Json{{"tileSize", 8.0}, {"displacementMap", ridge}, {"displacementScale", 0.8}, {"displacementMiddle", 0.0}});
    t.splatMaps = Json::array({splat});
    const Entity sun = w.find("sun");
    // The pages a picture shows were asked for by the frames before it: a few frames pass before one is compared.
    auto settled = [&] {
        for (int i = 0; i < 3; ++i) g.render(w);
        return g.render(w);
    };
    // The same scene with every page drawn again: the sun turns away and back.
    auto redrawn = [&] {
        w.get<Transform>(sun)->rotation = {-25, 180, 0};
        g.render(w);
        w.get<Transform>(sun)->rotation = {-20, 180, 0};
        return settled();
    };
    render_loaded(g, w);
    const Image before = settled();
    CHECK(g.renderer.stats().shadowPagesResident > 0);
    std::string problem;
    const auto heights = w.terrain().heights(w, ground, &problem);
    REQUIRE(heights);
    TerrainSplat& map = heights->splat[0];
    REQUIRE(map.size == 32);
    auto paint = [&](std::uint8_t first, std::uint8_t second) {
        for (std::size_t i = 0; i < map.rgba.size(); i += 4) {
            map.rgba[i] = first;
            map.rgba[i + 1] = second;
        }
        map.mark_dirty(TerrainRect{0, 0, 31, 31});
    };
    SUBCASE("painting the splat map") {
        paint(0, 255);
        const Image cached = settled();
        CHECK(differing(before, cached) > 500);
        const Image fresh = redrawn();
        CHECK(differing(cached, fresh) < 50);
    }
    SUBCASE("heightBlend") {
        paint(128, 127);
        const Image mixed = settled();
        t.heightBlend = 1.0f;
        g.render(w);  // the maps are read again when the blend asks for them
        g.renderer.wait_terrain_loaded();
        const Image cached = settled();
        CHECK(differing(mixed, cached) > 500);
        const Image fresh = redrawn();
        CHECK(differing(cached, fresh) < 50);
    }
}

TEST_CASE("terrain relief: a map over the project's import limits leaves the ground flat and says why") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string flat = write_heights("relief_limit.png", 33, [](int, int) { return 0.1; });
    const std::string map = noise_map("relief_limit_map.png");  // 64 pixels a side
    World w;
    add_camera(w, {0, kGround + 3.0f, 6.0f}, -35.0f);
    add_sun(w, {-20, 35, 0}, true);  // low, so that the bumps throw shadows
    const Entity ground = add_ground(w, flat, 16.0f, map, 0.5f);
    const Image moved = render_loaded(g, w);
    w.get<Terrain3D>(ground)->displacement = false;
    const Image off = render_loaded(g, w);
    w.get<Terrain3D>(ground)->displacement = true;
    CHECK(differing(moved, off) > 1000);
    ImportLimits small;
    small.maxImageSide = 48;  // takes the heightmap
    w.set_import_limits(small);
    clear_recent_logs();
    const Image refused = render_loaded(g, w);
    CHECK(differing(refused, off) == 0);
    bool told = false;
    for (const LogEntry& e : recent_logs(200, LogLevel::Error))
        told |= e.message.find("/layers/0/displacementMap") != std::string::npos;
    CHECK(told);
    w.set_import_limits(ImportLimits{});
}

TEST_CASE("terrain relief: plants drawn from records fade with the ground as on the CPU path") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string flat = write_heights("relief_far.png", 33, [](int, int) { return 0.1; });
    const std::string white = write_picture("relief_far_white.png", 4, [](int, int) { return 1.0; });
    std::vector<FoliageInstance> plants;
    for (int k = 0; k < 40; ++k) {
        FoliageInstance f;
        f.position = {float(k % 5) * 1.5f - 3.0f, kGround, 2.0f - float(k / 5) * 2.5f};
        f.scale = 0.6f;
        plants.push_back(f);
    }
    const std::string file = project_file("relief_far.foliage");
    REQUIRE(write_foliage(file, plants, 1).ok());
    World w;
    add_camera(w, {0, kGround + 3.0f, 7.0f}, -22.0f);
    add_sun(w, {-50, 35, 0}, false);
    // The relief is whole to 7 m, gone past 10: the near rows stand on it, the far ones on the heightmap.
    const Entity ground = add_ground(w, flat, 64.0f, white, 0.5f, 4.0f, 0.0f);
    w.get<Terrain3D>(ground)->displacementDistance = 10.0f;
    w.add<Foliage>(make(w, "forest", {0, 0, 0})).instances = file;
    const auto picture = [&](bool driven) {
        g.renderer.set_gpu_driven(driven);
        g.render(w);
        g.renderer.wait_terrain_loaded();
        g.renderer.wait_foliage_loaded();
        Image img;
        for (int i = 0; i < 4; ++i) img = g.render(w);
        return img;
    };
    const Image cpu = picture(false);
    const std::uint64_t made = RendererTestAccess::gpu_scene(g.renderer)->plants_made();
    const Image driven = picture(true);
    const gpu::Features features = RendererTestAccess::device(g.renderer)->features();
    if (features.compute && features.drawIndirect && features.drawIndirectFirstInstance) {
        CHECK(RendererTestAccess::gpu_scene(g.renderer)->plants_made() - made == plants.size());
        CHECK(diff_images(cpu, driven, 0.05f).differingPixels < 10);
    }
    g.renderer.set_gpu_driven(false);
    g.renderer.clear_asset_cache();
}

TEST_CASE("terrain relief: a decal lands on the moved surface") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string flat = write_heights("relief_decal.png", 33, [](int, int) { return 0.1; });
    const std::string white = write_picture("relief_decal_white.png", 4, [](int, int) { return 1.0; });
    World w;
    add_camera(w, {0, kGround + 4.0f, 0}, -90.0f);
    add_sun(w, {-50, 35, 0}, false);
    const Entity ground = add_ground(w, flat, 16.0f, white, 0.3f, 4.0f, 0.0f);  // the whole ground 0.3 m up
    const Image moved = render_loaded(g, w);
    w.get<Terrain3D>(ground)->displacement = false;
    const Image down = render_loaded(g, w);
    // A thin red box around the moved surface: 0.2 to 0.4 m above the heightmap.
    const Entity mark = make(w, "mark", {0, kGround + 0.3f, 0});
    w.get<Transform>(mark)->rotation = {-90, 0, 0};
    w.get<Transform>(mark)->scale = {1.5f, 1.5f, 0.2f};
    w.add<Decal>(mark).color = Color::hex(0xe02010);
    const Image missed = g.render(w);
    CHECK(g.renderer.stats().decals == 1);
    CHECK(differing(down, missed) == 0);
    w.get<Terrain3D>(ground)->displacement = true;
    const Image landed = render_loaded(g, w);
    CHECK(differing(moved, landed) > 500);
    const Color centre = landed.pixel(160, 90);
    CHECK(centre.r > centre.g + 0.2f);
}

TEST_CASE("terrain relief: a still ground has no motion of its own, also while its levels follow the camera") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string flat = write_heights("relief_motion.png", 33, [](int, int) { return 0.1; });
    const std::string white = write_picture("relief_motion_white.png", 4, [](int, int) { return 1.0; });
    World w;
    const Vec3 from{0, kGround + 2.5f, 6.0f}, to{0.25f, kGround + 2.5f, 5.0f};
    const Entity cam = add_camera(w, from, -35.0f);
    add_sun(w, {-30, 35, 0}, false);
    add_ground(w, flat, 32.0f, white, 0.3f, 4.0f, 0.0f);  // the whole ground 0.3 m up, with every level of the relief
    RendererTestAccess::force_velocity(g.renderer, true);
    render_loaded(g, w);
    std::vector<float> velocity;
    int width = 0, height = 0;
    std::string error;
    auto read = [&] {
        const bool ok = RendererTestAccess::read_velocity(g.renderer, velocity, width, height, &error);
        INFO(error);
        REQUIRE(ok);
    };
    // The same place: no motion anywhere the ground is.
    g.render(w);
    g.render(w);
    read();
    int ground = 0, moving = 0;
    for (std::size_t i = 0; i < velocity.size(); i += 4) {
        if (velocity[i] > 1000.0f) continue;  // nothing drawn there
        ++ground;
        moving += std::fabs(velocity[i]) > 1e-4f || std::fabs(velocity[i + 1]) > 1e-4f;
    }
    CHECK(ground > width * height / 2);
    CHECK(moving == 0);
    // Moved: every near pixel of the ground moves as its point of the raised plane does between the two cameras.
    w.get<Transform>(cam)->position = to;
    g.render(w);
    read();
    RendererTestAccess::force_velocity(g.renderer, false);
    const float pitch = 35.0f * 3.14159265f / 180.0f, tangent = std::tan(30.0f * 3.14159265f / 180.0f);
    const float aspect = float(width) / float(height);
    const Vec3 ahead{0, -std::sin(pitch), -std::cos(pitch)}, up{0, std::cos(pitch), -std::sin(pitch)};
    int compared = 0, wrong = 0;
    float largest = 0.0f;
    for (int y = height / 2; y < height; ++y)
        for (int x = 0; x < width; ++x) {
            const float* v = &velocity[(std::size_t(y) * std::size_t(width) + std::size_t(x)) * 4];
            const float u = (float(x) + 0.5f) / float(width), t = (float(y) + 0.5f) / float(height);
            const Vec3 ray =
                ahead + Vec3{1, 0, 0} * ((2.0f * u - 1.0f) * tangent * aspect) + up * ((1.0f - 2.0f * t) * tangent);
            const Vec3 q = to + ray * ((kGround + 0.3f - to.y) / ray.y) - from;
            const float z = dot(q, ahead);
            const float du = 0.5f * (q.x / (z * tangent * aspect) + 1.0f) - u;
            const float dv = 0.5f * (1.0f - dot(q, up) / (z * tangent)) - t;
            ++compared;
            largest = std::max({largest, std::fabs(du), std::fabs(dv)});
            wrong += std::fabs(v[0] - du) > 0.002f || std::fabs(v[1] - dv) > 0.002f;
        }
    CHECK(largest > 0.1f);  // the move is far above the tolerance
    CHECK(compared > 10000);
    CHECK(wrong == 0);
}
