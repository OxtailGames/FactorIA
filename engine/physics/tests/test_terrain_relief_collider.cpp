// Terrain.displacedCollision (docs/BIG_WORLDS_RELIEF.md "Collision"): the collider's samples are the heightmap's plus the
// layers' relief at the sample spacing, and painting the layers moves it.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <filesystem>
#include <functional>
#include <string>

#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/physics/physics.h"
#include "fa/scene/terrain.h"
#include "fa/scene/terrain_relief.h"
#include "fa/scene/world.h"

using namespace fa;

namespace {

constexpr int kSamples = 33;  // over 32 m: 1 m apart

std::string write_grey(const std::filesystem::path& dir, const char* name, int size,
                       const std::function<int(int, int)>& at) {
    Image img;
    img.width = img.height = size;
    img.rgba.resize(std::size_t(size) * std::size_t(size) * 4);
    for (int y = 0; y < size; ++y)
        for (int x = 0; x < size; ++x) {
            std::uint8_t* p = &img.rgba[std::size_t(y * size + x) * 4];
            p[0] = p[1] = p[2] = std::uint8_t(std::clamp(at(x, y), 0, 255));
            p[3] = 255;
        }
    const auto png = encode_png(img);
    const std::string file = fs::path_to_utf8(dir / name);
    REQUIRE(fs::write_bytes(file, png.data(), png.size()).ok());
    return file;
}

Entity add_ground(World& w, const std::filesystem::path& dir) {
    GrayImage16 g;
    g.width = g.height = kSamples;
    g.sixteenBit = true;
    g.samples.resize(std::size_t(kSamples) * std::size_t(kSamples));
    for (int r = 0; r < kSamples; ++r)
        for (int c = 0; c < kSamples; ++c)
            g.samples[std::size_t(r) * kSamples + std::size_t(c)] =
                std::uint16_t(20000 + 3000 * std::sin(c * 0.4) * std::cos(r * 0.3));
    const auto png = encode_png_gray16(g);
    const std::string file = fs::path_to_utf8(dir / "heights.png");
    REQUIRE(fs::write_bytes(file, png.data(), png.size()).ok());
    Entity e = w.create("ground", "ground");
    Terrain3D& t = w.add<Terrain3D>(e);
    t.heightmap = file;
    t.size = {32.0f, 32.0f};
    t.heightScale = 20.0f;
    return e;
}

// The height a ray straight down meets at every sample away from the edge, minus what `want` says for it: the worst.
float worst_error(World& w, Physics& physics, const std::function<float(int, int, float, float)>& want) {
    float worst = 0.0f;
    for (int r = 1; r < kSamples - 1; ++r)
        for (int c = 1; c < kSamples - 1; ++c) {
            const float x = float(c) - 16.0f, z = float(r) - 16.0f;
            const auto hit = physics.raycast3d(w, {x, 100.0f, z}, {0, -1, 0}, 200.0f);
            REQUIRE(hit.has_value());
            worst = std::max(worst, std::fabs(hit->point.y - want(c, r, x, z)));
        }
    return worst;
}

}  // namespace

TEST_CASE("terrain collider: displacedCollision adds the layers' relief at the samples, and painting moves it") {
    const std::filesystem::path dir = fs::make_temp_dir("fa_terrain_relief_collider").value();
    {
        World w;
        Physics physics;
        physics.init(PhysicsSettings{});
        const Entity ground = add_ground(w, dir);
        const std::string noise = write_grey(dir, "noise.png", 64, [](int x, int y) {
            return int((std::uint32_t(x / 8) * 97u + std::uint32_t(y / 8) * 57u) % 256u);
        });
        // Layer 0 has no map; layer 1, painted by the splat map nowhere at first, has one.
        const std::string splat = fs::path_to_utf8(dir / "splat0.png");
        {
            Image img;
            img.width = img.height = 32;
            img.rgba.assign(32 * 32 * 4, 0);
            for (std::size_t i = 0; i < img.rgba.size(); i += 4) img.rgba[i] = 255;
            const auto png = encode_png(img);
            REQUIRE(fs::write_bytes(splat, png.data(), png.size()).ok());
        }
        Terrain3D& t = *w.get<Terrain3D>(ground);
        t.splatMaps = Json::array({splat});
        t.layers = Json::array();
        t.layers.push_back(Json{{"tileSize", 16.0}});
        t.layers.push_back(Json{{"tileSize", 16.0},
                                {"displacementMap", noise},
                                {"displacementScale", 2.0},
                                {"displacementMiddle", 0.0}});
        std::string problem;
        const auto heights = w.terrain().heights(w, ground, &problem);
        REQUIRE(heights);
        const fa::TerrainReliefLayers layers = fa::terrain_relief_layers(t);
        const fa::TerrainReliefMaps maps = fa::load_terrain_relief_maps(layers, ImportLimits{});
        REQUIRE(maps.mask == 2u);
        auto base = [&](int c, int r) { return 20.0f * float(heights->at(c, r)) / 65535.0f; };
        auto flat = [&](int c, int r, float, float) { return base(c, r); };
        auto moved = [&](int c, int r, float x, float z) {
            return base(c, r) + fa::terrain_relief_height(maps, layers, *heights, 0.0f, float(c) / (kSamples - 1),
                                                          float(r) / (kSamples - 1), x, z, 1.0f);
        };
        physics.sync(w);
        CHECK(worst_error(w, physics, flat) < 2e-3f);
        t.displacedCollision = true;
        physics.sync(w);
        CHECK(worst_error(w, physics, moved) < 2e-3f);  // nothing painted with layer 1 yet
        CHECK(worst_error(w, physics, flat) < 2e-3f);
        // Paint layer 1 over a rectangle: the collider follows in that rectangle.
        TerrainSplat& map = heights->splat[0];
        REQUIRE(map.size == 32);
        for (int y = 8; y <= 20; ++y)
            for (int x = 8; x <= 20; ++x) {
                std::uint8_t* p = &map.rgba[std::size_t(y * 32 + x) * 4];
                p[0] = 0;
                p[1] = 255;
            }
        map.mark_dirty(TerrainRect{8, 8, 20, 20});
        physics.sync(w);
        CHECK(worst_error(w, physics, moved) < 2e-3f);
        CHECK(worst_error(w, physics, flat) > 0.5f);
        // A sculpt keeps the relief on top of the new height.
        for (int r = 4; r <= 12; ++r)
            for (int c = 4; c <= 12; ++c) heights->set(c, r, std::uint16_t(heights->at(c, r) + 6000));
        heights->mark_dirty(TerrainRect{4, 4, 12, 12});
        physics.sync(w);
        CHECK(worst_error(w, physics, moved) < 2e-3f);
        // Off again: the heightmap alone.
        t.displacedCollision = false;
        physics.sync(w);
        CHECK(worst_error(w, physics, flat) < 2e-3f);
    }
    std::error_code ec;
    fs::remove_tree(dir, ec);
}
