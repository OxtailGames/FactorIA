// M18 2D features: flipped and rotated tiles, 9-slice sprites, lit sprites with normal maps (Light2D), parallax layers.
// Default camera: the 320x180 target shows world (x, y) at pixel (160 + x, 90 - y).
#include "test_util.h"

#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <string>
#include <vector>

#include "fa/scene/bounds.h"
#include "fa/scene/tilemap.h"

using namespace fa;
using namespace fa::test;

namespace {

bool near(const Color& a, const Color& b, float tol = 0.03f) {
    return std::fabs(a.r - b.r) <= tol && std::fabs(a.g - b.g) <= tol && std::fabs(a.b - b.b) <= tol;
}

Entity camera_at(World& w, Vec3 pos = {0, 0, 0}) {
    Entity cam = make(w, "cam", pos);
    w.add<Camera>(cam).clearColor = Color::black();
    return cam;
}

void save(const Image& img, const char* path) { REQUIRE(save_png(img, path).ok()); }

// 16x16 tile whose quadrants are red (top-left), green (top-right), blue (bottom-left) and yellow (bottom-right).
Image quadrant_tile() {
    Image img;
    img.width = img.height = 16;
    img.rgba.resize(16 * 16 * 4);
    const Color c[4] = {Color::hex(0xe02020), Color::hex(0x20e020), Color::hex(0x2020e0), Color::hex(0xe0e020)};
    for (int y = 0; y < 16; ++y)
        for (int x = 0; x < 16; ++x) img.set_pixel(x, y, c[(y / 8) * 2 + x / 8]);
    return img;
}

// 24x24 texture: four 8x8 corners with different checker patterns, dark-rimmed edges, flat centre (as the UI 9-slice test).
Image nine_slice_texture() {
    Image img;
    img.width = img.height = 24;
    img.rgba.resize(24 * 24 * 4);
    const Color corner[4] = {Color::hex(0xe04040), Color::hex(0x40e040), Color::hex(0x4040e0), Color::hex(0xe0e040)};
    for (int y = 0; y < 24; ++y)
        for (int x = 0; x < 24; ++x) {
            const int cx = x / 8, cy = y / 8;
            Color c;
            if (cx != 1 && cy != 1) {
                c = corner[(cy / 2) * 2 + cx / 2];
                if (((x % 8) / 2 + (y % 8) / 2) % 2 == 1) c = Color{c.r * 0.5f, c.g * 0.5f, c.b * 0.5f, 1};
            } else if (cx == 1 && cy == 1) {
                c = Color::hex(0xd8d8b0);
            } else {
                const int rim = cy == 0 ? y : cy == 2 ? 23 - y : cx == 0 ? x : 23 - x;
                c = rim < 2 ? Color::hex(0x202020) : Color::hex(0x808080);
            }
            img.set_pixel(x, y, c);
        }
    return img;
}

Image solid(int w, int h, Color c) {
    Image img;
    img.width = w;
    img.height = h;
    img.rgba.resize(std::size_t(w) * std::size_t(h) * 4);
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) img.set_pixel(x, y, c);
    return img;
}

// A normal map that tilts every normal towards +x of the picture by 45 degrees.
Image tilted_normal_map(int w, int h) {
    return solid(w, h, Color{(0.7071f + 1) * 0.5f, 0.5f, (0.7071f + 1) * 0.5f, 1});
}

}  // namespace

// ------------------------------------------------------------------------------------------------------ tile flags

TEST_CASE("tile flags: make_tile composes turns and mirrors, tile_index/tile_flags take them apart") {
    CHECK(make_tile(5) == 5);
    CHECK(make_tile(5, 1) == 5 + 1342177280);
    CHECK(make_tile(5, 2) == 5 + 805306368);
    CHECK(make_tile(5, 3) == 5 + 1610612736);
    CHECK(make_tile(5, 0, true) == 5 + kTileFlipX);
    CHECK(make_tile(5, 0, false, true) == 5 + kTileFlipY);
    CHECK(make_tile(5, -1) == make_tile(5, 3));
    CHECK(make_tile(5, 2, true, true) == 5);  // a half turn undone by both mirrors
    CHECK(make_tile(-1, 1) == -1);
    CHECK(tile_index(make_tile(77, 1, true)) == 77);
    CHECK(tile_flags(77) == 0);
    CHECK(tile_index(-1) == -1);
    CHECK(tile_flags(-1) == 0);
}

TEST_CASE("tile flags: flipped and rotated tiles are drawn turned") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    save(quadrant_tile(), "assets/quadrants.png");
    World w;
    camera_at(w);
    Entity map = make(w, "map", {-160, 90, 0});
    auto& tm = w.add<Tilemap>(map);
    tm.tileset = "assets/quadrants.png";
    tm.tileSize = {16, 16};
    // plain, flipX, flipY, 90 cw, 180, 90 ccw, transpose (a mirror across the diagonal)
    const int flags[7] = {0,
                          kTileFlipX,
                          kTileFlipY,
                          kTileTranspose | kTileFlipX,
                          kTileFlipX | kTileFlipY,
                          kTileTranspose | kTileFlipY,
                          kTileTranspose};
    Json row = Json::array();
    for (int f : flags) row.push_back(f);
    set_tilemap_tiles(tm, Json::array({row}));
    const Color R = Color::hex(0xe02020), G = Color::hex(0x20e020), B = Color::hex(0x2020e0), Y = Color::hex(0xe0e020);
    // expected [TL, TR, BL, BR] of each tile
    const Color expect[7][4] = {{R, G, B, Y}, {G, R, Y, B}, {B, Y, R, G}, {B, R, Y, G},
                                {Y, B, G, R}, {G, Y, R, B}, {R, B, G, Y}};
    const std::uint64_t tilesVersion = tm.tiles.version();
    const TilemapStamp stamp = tilemap_stamp(tm);
    Image img = g.render(w);
    img = g.render(w);
    // Drawing a map only reads it: a mutable read here would make every cache of the map rebuild every frame.
    CHECK(tm.tiles.version() == tilesVersion);
    CHECK(tilemap_stamp(tm) == stamp);
    for (int t = 0; t < 7; ++t)
        for (int q = 0; q < 4; ++q) {
            INFO("tile " << t << " quadrant " << q);
            CHECK(near(img.pixel(t * 16 + (q % 2) * 8 + 4, (q / 2) * 8 + 4), expect[t][q]));
        }
    // the helper builds the same values: a 90 degree turn then a left-right mirror is the diagonal mirror
    CHECK(make_tile(0, 1, true) == kTileTranspose);
    CHECK(make_tile(0, 1) == flags[3]);
    CHECK(make_tile(0, 3) == flags[5]);
    expect_golden(img, "2d_tile_flags");
}

TEST_CASE("tile flags: a flipped solid tile is still solid, validation reads the index only") {
    Tilemap tm;
    tm.tileSize = {16, 16};
    tm.width = 2;
    tm.height = 1;
    set_tilemap_tiles(tm, Json::array({make_tile(3, 1), make_tile(3, 0, true, true)}));
    tm.solidTiles = Json::array({3});
    CHECK(check_tilemap(tm).empty());
    const TilemapGrid grid = tilemap_grid(tm);
    CHECK(tile_index(grid.at(0, 0)) == 3);
    CHECK(tile_index(grid.at(1, 0)) == 3);
    CHECK(tile_flags(grid.at(0, 0)) == (kTileTranspose | kTileFlipX));
    set_tilemap_tiles(tm, Json::array({-5}));
    CHECK(tilemap_tile_at(tm, tilemap_size(tm), 0, 0) == -1);  // a negative number is an empty cell
}

// ----------------------------------------------------------------------------------------------------- 9-slice sprites

TEST_CASE("9-slice sprite: corners keep their texture size at any sprite size, flips mirror them") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const Image tex = nine_slice_texture();
    save(tex, "assets/sprite_nine.png");
    World w;
    camera_at(w);
    struct Spot {
        float x, y, width, height;
        bool flipX, flipY;
    };
    const Spot spots[4] = {{10, 10, 40, 40, false, false},
                           {60, 10, 100, 60, false, false},
                           {10, 80, 90, 90, true, false},
                           {110, 80, 90, 90, false, true}};
    for (const Spot& s : spots) {
        Entity e = make(w, "nine", {s.x - 160, 90 - s.y, 0});  // pivot top-left at pixel (x, y)
        auto& sp = w.add<Sprite>(e);
        sp.texture = "assets/sprite_nine.png";
        sp.slice = {8, 8, 8, 8};
        sp.size = {s.width, s.height};
        sp.pivot = {0, 1};
        sp.flipX = s.flipX;
        sp.flipY = s.flipY;
    }
    Image img = g.render(w);
    for (const Spot& s : spots) {
        const int x0 = int(s.x), y0 = int(s.y), x1 = int(s.x + s.width) - 8, y1 = int(s.y + s.height) - 8;
        for (int j = 0; j < 8; ++j)
            for (int i = 0; i < 8; ++i) {
                INFO("sprite " << x0 << "," << y0 << " pixel " << i << "," << j);
                // The texture pixel shown at a corner pixel: mirrored when the sprite is flipped.
                auto src = [&](int cornerX, int cornerY, int px, int py) {
                    int tx = cornerX * 16 + px, ty = cornerY * 16 + py;  // unflipped source pixel of that corner
                    if (s.flipX) tx = (1 - cornerX) * 16 + (7 - px);
                    if (s.flipY) ty = (1 - cornerY) * 16 + (7 - py);
                    return tex.pixel(tx, ty);
                };
                CHECK(near(img.pixel(x0 + i, y0 + j), src(0, 0, i, j)));
                CHECK(near(img.pixel(x1 + i, y0 + j), src(1, 0, i, j)));
                CHECK(near(img.pixel(x0 + i, y1 + j), src(0, 1, i, j)));
                CHECK(near(img.pixel(x1 + i, y1 + j), src(1, 1, i, j)));
            }
        // the middle is the stretched centre colour
        CHECK(near(img.pixel(x0 + int(s.width) / 2, y0 + int(s.height) / 2), Color::hex(0xd8d8b0)));
    }
    expect_golden(img, "2d_sprite_nine_slice");
}

TEST_CASE("9-slice sprite: slices are measured inside the region") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    // The 24x24 frame sits at x = 24 of a 48x24 sheet whose left half is plain magenta.
    Image sheet = solid(48, 24, Color::hex(0xff00ff));
    const Image frame = nine_slice_texture();
    for (int y = 0; y < 24; ++y)
        for (int x = 0; x < 24; ++x) sheet.set_pixel(24 + x, y, frame.pixel(x, y));
    save(sheet, "assets/sprite_nine_sheet.png");
    World w;
    camera_at(w);
    Entity e = make(w, "nine", {-100, 40, 0});
    auto& sp = w.add<Sprite>(e);
    sp.texture = "assets/sprite_nine_sheet.png";
    sp.region = {24, 0, 24, 24};
    sp.slice = {8, 8, 8, 8};
    sp.size = {80, 50};
    sp.pivot = {0, 1};
    Image img = g.render(w);
    const int x0 = 60, y0 = 50;  // pixel of the top-left corner
    for (int j = 0; j < 8; ++j)
        for (int i = 0; i < 8; ++i) {
            CHECK(near(img.pixel(x0 + i, y0 + j), frame.pixel(i, j)));
            CHECK(near(img.pixel(x0 + 80 - 8 + i, y0 + 50 - 8 + j), frame.pixel(16 + i, 16 + j)));
        }
    for (int y = y0; y < y0 + 50; ++y)
        for (int x = x0; x < x0 + 80; ++x)
            CHECK(img.pixel(x, y).g > 0.1f);  // never the magenta of the neighbouring frame (g = 0)
}

TEST_CASE("9-slice sprite: borders that do not fit shrink together") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    save(nine_slice_texture(), "assets/sprite_nine.png");
    World w;
    camera_at(w);
    Entity e = make(w, "tiny", {0, 0, 0});
    auto& sp = w.add<Sprite>(e);
    sp.texture = "assets/sprite_nine.png";
    sp.slice = {8, 8, 8, 8};
    sp.size = {8, 8};  // smaller than left + right
    Image img = g.render(w);
    CHECK(
        near(img.pixel(156, 86), nine_slice_texture().pixel(2, 2), 0.2f));  // some corner pixel, not a stretched centre
    CHECK(img.pixel(170, 86).r < 0.05f);                                    // nothing outside the 8x8 box
}

// ------------------------------------------------------------------------------------------------------- lit sprites

namespace {

Entity lit_sprite(World& w, const char* normalMap, Vec3 pos, Vec2 size = {32, 32}) {
    Entity e = make(w, "lit", pos);
    auto& sp = w.add<Sprite>(e);
    sp.texture = "assets/white16.png";
    sp.size = size;
    sp.lit = true;
    sp.normalMap = normalMap;
    return e;
}

Entity sun(World& w, float directionDeg, float elevationDeg, float intensity = 1.0f) {
    Entity e = make(w, "sun");
    auto& l = w.add<Light2D>(e);
    l.type = Light2DType::Directional;
    l.direction = directionDeg;
    l.elevation = elevationDeg;
    l.intensity = intensity;
    return e;
}

float brightness(const Image& img, int x, int y) { return img.pixel(x, y).r; }

}  // namespace

TEST_CASE("lit sprites: a point light fades with distance, unlit sprites ignore it") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    save(solid(16, 16, Color::white()), "assets/white16.png");
    World w;
    camera_at(w);
    w.settings().ambientLight = Color{0, 0, 0, 1};
    Entity wall = lit_sprite(w, "", {0, 0, 0}, {240, 60});
    (void)wall;
    Entity plain = make(w, "plain", {0, 70, 0});
    auto& ps = w.add<Sprite>(plain);
    ps.texture = "assets/white16.png";
    ps.size = {240, 20};
    Entity lamp = make(w, "lamp", {-50, 0, 0});
    auto& l = w.add<Light2D>(lamp);
    l.radius = 100;
    l.falloff = 1;
    l.intensity = 1;
    Image img = g.render(w);
    CHECK(brightness(img, 110, 90) == doctest::Approx(1.0f).epsilon(0.03));       // at the lamp
    CHECK(brightness(img, 160, 90) == doctest::Approx(0.5f).epsilon(0.03));       // 50 units away: (1 - 50/100)
    CHECK(brightness(img, 190, 90) == doctest::Approx(0.2f).epsilon(0.05));       // 80 away
    CHECK(brightness(img, 215, 90) < 0.02f);                                      // beyond the radius
    CHECK(brightness(img, 160, 90 - 70) == doctest::Approx(1.0f).epsilon(0.02));  // the unlit sprite keeps its colour
}

TEST_CASE("lit sprites: ambient light, light colour and intensity") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    save(solid(16, 16, Color::white()), "assets/white16.png");
    World w;
    camera_at(w);
    w.settings().ambientLight = Color{0.2f, 0.1f, 0.0f, 1};
    lit_sprite(w, "", {0, 0, 0});
    Image img = g.render(w);
    CHECK(near(img.pixel(160, 90), Color{0.2f, 0.1f, 0.0f, 1}));  // no Light2D: only the ambient
    Entity s = sun(w, 270, 90, 0.5f);
    w.get<Light2D>(s)->color = Color{0, 1, 0, 1};
    img = g.render(w);
    CHECK(
        near(img.pixel(160, 90), Color{0.2f, 0.6f, 0.0f, 1}));  // ambient + the green sun at half strength, flat sprite
}

TEST_CASE("lit sprites: the normal map turns with the sprite's rotation and flips") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    save(solid(16, 16, Color::white()), "assets/white16.png");
    save(tilted_normal_map(16, 16), "assets/normal_tilt_x.png");
    World w;
    camera_at(w);
    w.settings().ambientLight = Color{0, 0, 0, 1};
    // Light travelling left (comes from +x) 30 degrees above the picture: L = (cos 30, 0, sin 30).
    sun(w, 180, 30);
    const Vec3 L{std::cos(radians(30.0f)), 0.0f, std::sin(radians(30.0f))};
    struct Case {
        float rotation;
        bool flipX, flipY;
    };
    const Case cases[6] = {{0, false, false},   {0, true, false},  {90, false, false},
                           {180, false, false}, {90, false, true}, {-90, true, false}};
    std::vector<float> expected;
    for (int i = 0; i < 6; ++i) {
        Entity e = lit_sprite(w, "assets/normal_tilt_x.png", {-125.0f + 50.0f * float(i), 0, 0});
        w.get<Transform>(e)->rotation.z = cases[i].rotation;
        w.get<Sprite>(e)->flipX = cases[i].flipX;
        w.get<Sprite>(e)->flipY = cases[i].flipY;
        // First principles: the map tilts towards the picture's right edge; that edge points along rotation (mirrored by flipX).
        const float a = radians(cases[i].rotation);
        const float dir = cases[i].flipX ? -1.0f : 1.0f;
        const Vec2 right{dir * std::cos(a), dir * std::sin(a)};
        expected.push_back(std::max(0.0f, 0.7071f * (right.x * L.x + right.y * L.y) + 0.7071f * L.z));
    }
    Image img = g.render(w);
    for (int i = 0; i < 6; ++i) {
        INFO("case " << i << " rotation " << cases[i].rotation << " flipX " << cases[i].flipX << " flipY "
                     << cases[i].flipY);
        CHECK(brightness(img, 35 + 50 * i, 90) == doctest::Approx(expected[std::size_t(i)]).epsilon(0.06));
    }
    CHECK(expected[0] > 0.9f);
    CHECK(expected[1] < 0.3f);  // the mirrored sprite faces away from the sun
}

TEST_CASE("lit sprites: golden - a dome normal map under a point light and a sun") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    // 64x64 dome (hemisphere) normal map and a warm stone-coloured diffuse.
    Image normals = solid(64, 64, Color{0.5f, 0.5f, 1.0f, 1});
    Image diffuse = solid(64, 64, Color::hex(0xc8b08c));
    for (int y = 0; y < 64; ++y)
        for (int x = 0; x < 64; ++x) {
            const float nx = (float(x) + 0.5f - 32.0f) / 28.0f,
                        ny = -(float(y) + 0.5f - 32.0f) / 28.0f;  // +y up the picture
            const float r2 = nx * nx + ny * ny;
            if (r2 < 1.0f) {
                const float nz = std::sqrt(1.0f - r2);
                normals.set_pixel(x, y, Color{(nx + 1) * 0.5f, (ny + 1) * 0.5f, (nz + 1) * 0.5f, 1});
            } else {
                diffuse.set_pixel(x, y, Color::hex(0x786450));
            }
        }
    save(normals, "assets/dome_n.png");
    save(diffuse, "assets/dome_d.png");
    World w;
    camera_at(w);
    w.settings().ambientLight = Color{0.12f, 0.12f, 0.2f, 1};
    for (int i = 0; i < 3; ++i) {
        Entity e = make(w, "dome", {-90.0f + 90.0f * float(i), 0, 0});
        auto& sp = w.add<Sprite>(e);
        sp.texture = "assets/dome_d.png";
        sp.normalMap = "assets/dome_n.png";
        sp.size = {64, 64};
        sp.lit = i != 2;  // the right one is unlit for comparison
        sp.pixelArt = false;
        if (i == 1) w.get<Transform>(e)->rotation.z = 90;
    }
    Entity lamp = make(w, "lamp", {-60, 30, 0});
    auto& l = w.add<Light2D>(lamp);
    l.color = Color{1.0f, 0.85f, 0.6f, 1};
    l.radius = 220;
    l.height = 40;
    l.intensity = 1.1f;
    sun(w, 225, 50, 0.35f);
    Image img = g.render(w);
    expect_golden(img, "2d_lit_normal_map");
}

TEST_CASE("lit tilemaps: a tilemap is shaded and a rotated tile turns its normals") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    save(solid(16, 16, Color::white()), "assets/white16.png");
    save(tilted_normal_map(16, 16), "assets/normal_tilt_x.png");
    World w;
    camera_at(w);
    w.settings().ambientLight = Color{0, 0, 0, 1};
    sun(w, 180, 30);
    Entity map = make(w, "map", {-160, 90, 0});
    auto& tm = w.add<Tilemap>(map);
    tm.tileset = "assets/white16.png";
    tm.normalMap = "assets/normal_tilt_x.png";
    tm.lit = true;
    tm.tileSize = {16, 16};
    set_tilemap_tiles(tm, Json::array({Json::array({0, make_tile(0, 1), make_tile(0, 2), make_tile(0, 0, true)})}));
    Image img = g.render(w);
    const Vec3 L{std::cos(radians(30.0f)), 0.0f, std::sin(radians(30.0f))};
    // tile 0 faces the sun, 1 (90 cw: right edge points down) is lit by L.z only, 2 (180) and 3 (mirrored) face away
    const float s = 0.7071f;
    CHECK(brightness(img, 8, 8) == doctest::Approx(s * L.x + s * L.z).epsilon(0.06));
    CHECK(brightness(img, 24, 8) == doctest::Approx(s * L.z).epsilon(0.08));
    CHECK(brightness(img, 40, 8) == doctest::Approx(std::max(0.0f, -s * L.x + s * L.z)).epsilon(0.1));
    CHECK(brightness(img, 56, 8) == doctest::Approx(std::max(0.0f, -s * L.x + s * L.z)).epsilon(0.1));
}

// ----------------------------------------------------------------------------------------------------------- parallax

namespace {

Entity block(World& w, Vec3 pos, Vec2 size, Color c, Vec2 factor) {
    Entity e = make(w, "layer", pos);
    auto& sp = w.add<Sprite>(e);
    sp.size = size;
    sp.color = c;
    w.add<Parallax>(e).factor = factor;
    return e;
}

}  // namespace

TEST_CASE("parallax: layers follow the camera by their factor") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    camera_at(w, {100, 0, 0});
    block(w, {0, 40, 0}, {10, 10}, Color::hex(0xff0000), {1, 1});       // normal object: world x 0
    block(w, {0, 0, 0}, {10, 10}, Color::hex(0x00ff00), {0.5f, 0.5f});  // drawn at world x 50
    block(w, {0, -40, 0}, {10, 10}, Color::hex(0x0000ff), {0, 0});      // glued to the camera: drawn at world x 100
    block(w, {0, 70, 0}, {10, 10}, Color::hex(0xffff00), {2, 1});       // foreground: drawn at world x -100
    Image img = g.render(w);
    // pixel x = 160 + (world x - camera x)
    CHECK(near(img.pixel(60, 90 - 40), Color::hex(0xff0000)));
    CHECK(near(img.pixel(110, 90), Color::hex(0x00ff00)));
    CHECK(near(img.pixel(160, 90 + 40), Color::hex(0x0000ff)));
    // the entity's own position did not change, bounds() reports where it is drawn
    for (Entity e : w.entities()) {
        const Parallax* p = w.get<Parallax>(e);
        if (!p) continue;
        const Vec3 pos = w.get<Transform>(e)->position;
        const std::optional<Rect> box = entity_world_rect(w, e);
        REQUIRE(box.has_value());
        CHECK(box->x + 5 == doctest::Approx(pos.x + 100 * (1 - p->factor.x)));
        CHECK(p->offset.x == doctest::Approx(100 * (1 - p->factor.x)));
    }
}

TEST_CASE("parallax: a repeating strip never runs out and the result is deterministic") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    // 20x20 tile: left half orange, right half dark.
    Image strip = solid(20, 20, Color::hex(0x303040));
    for (int y = 0; y < 20; ++y)
        for (int x = 0; x < 10; ++x) strip.set_pixel(x, y, Color::hex(0xff8000));
    save(strip, "assets/strip.png");
    auto scene = [&](World& w, float camX) {
        camera_at(w, {camX, 0, 0});
        Entity e = make(w, "hills", {0, -60, 0});
        auto& sp = w.add<Sprite>(e);
        sp.texture = "assets/strip.png";
        sp.pivot = {0, 0.5f};
        auto& pa = w.add<Parallax>(e);
        pa.factor = {0.5f, 1};
        pa.repeatX = true;
        block(w, {-100, 60, 0}, {20, 20}, Color::hex(0x20c0ff), {0.8f, 1});
    };
    World a, b;
    scene(a, 0);
    scene(b, 0);
    Image ia = g.render(a), ib = g.render(b);
    CHECK(diff_images(ia, ib, 0.0f).differingPixels == 0);
    // Along the strip row (world y -60 = pixel y 150) the 20-unit pattern repeats across the whole width.
    for (int x = 0; x < 320; ++x) {
        const bool orange = (x % 20) < 10;
        INFO("camera 0, pixel x " << x);
        CHECK(near(ia.pixel(x, 150), orange ? Color::hex(0xff8000) : Color::hex(0x303040)));
    }
    // Camera at x = 37: the strip moves half as far (18.5 units left).
    World c;
    scene(c, 37);
    Image ic = g.render(c);
    for (int x = 0; x < 320; ++x) {
        const float worldX = float(x) - 160.0f + 37.0f;  // the world position under the pixel
        const float local = worldX - 37.0f * 0.5f;       // minus the strip's drawn offset (camera * (1 - 0.5))
        const float m = local - 20.0f * std::floor(local / 20.0f);           // position within its 20-unit period
        if (std::fabs(m - 10.0f) < 1.0f || m < 1.0f || m > 19.0f) continue;  // skip the pixel seams
        INFO("camera 37, pixel x " << x);
        CHECK(near(ic.pixel(x, 150), m < 10.0f ? Color::hex(0xff8000) : Color::hex(0x303040)));
    }
    expect_golden_edges(ic, "2d_parallax");
}

TEST_CASE("lit shapes: shaded by Light2D and the ambient light, unlit shapes keep their colour (golden)") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    World w;
    camera_at(w);
    w.settings().ambientLight = Color{0.15f, 0.15f, 0.2f, 1};
    const ShapeType kinds[5] = {ShapeType::Rectangle, ShapeType::Circle, ShapeType::Triangle, ShapeType::Star,
                                ShapeType::Line};
    for (int row = 0; row < 2; ++row)  // top row lit, bottom row unlit
        for (int i = 0; i < 5; ++i) {
            Entity e = make(w, "shape", {-112.0f + 56.0f * float(i), row == 0 ? 36.0f : -36.0f, 0});
            auto& sh = w.add<Shape2D>(e);
            sh.shape = kinds[i];
            sh.size = kinds[i] == ShapeType::Line ? Vec2{40, 40} : Vec2{44, 44};
            sh.color = Color{0.9f, 0.6f, 0.3f, 1};
            sh.filled = i != 1 || row == 1;  // the lit circle is an outline ring
            sh.thickness = 6;
            sh.lit = row == 0;
        }
    Entity lamp = make(w, "lamp", {-60, 36, 0});
    auto& l = w.add<Light2D>(lamp);
    l.radius = 200;
    l.intensity = 1.0f;
    Image img = g.render(w);
    // Lit rectangle near the lamp: darker than its colour, brighter than the ambient light alone; the one below is not
    // lit: exactly its colour.
    CHECK(img.pixel(48, 54).r > 0.35f);
    CHECK(img.pixel(48, 54).r < 0.85f);
    CHECK(near(img.pixel(48, 126), Color{0.9f, 0.6f, 0.3f, 1}));
    // The lit star on the far side is out of the lamp's reach: only the ambient light (0.15, 0.15, 0.2).
    CHECK(near(img.pixel(272, 54), Color{0.9f * 0.15f, 0.6f * 0.15f, 0.3f * 0.2f, 1}, 0.03f));
    expect_golden(img, "2d_lit_shapes");
}

// M29.1 kept the first 16 lights in view; since M29.14 lit visuals without a normal map read a light buffer and the budget
// is kMaxLights2D = 256 (docs/PERFORMANCE.md), so all the lights in view stay and only the off-view ones are left out.
TEST_CASE(
    "Light2D: the lights in view are all kept and the off-view ones are the ones left out, counted in the stats") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    save(solid(16, 16, Color::white()), "assets/white16.png");
    World w;
    camera_at(w);
    lit_sprite(w, "", {0, 0, 0});
    // Four bright lights far off the view come first in the entity order: still left out.
    for (int i = 0; i < 4; ++i) {
        Entity e = make(w, "far", {1000.0f + float(i) * 10.0f, 0, 0});
        auto& l = w.add<Light2D>(e);
        l.radius = 50;
        l.intensity = 5;
    }
    for (int i = 0; i < 16; ++i) {
        Entity e = make(w, "near", {-150.0f + float(i) * 20.0f, 0, 0});
        auto& l = w.add<Light2D>(e);
        l.radius = 30;
    }
    g.render(w);
    CHECK(g.renderer.stats().lights2d == 16);
    CHECK(g.renderer.stats().lights2dDropped == 4);
    CHECK(g.renderer.stats().lights == 0);
    // A directional light is one more light (it was one of the 16 slots before the light buffer): nothing in view is left out.
    sun(w, 270, 45);
    g.render(w);
    CHECK(g.renderer.stats().lights2d == 17);
    CHECK(g.renderer.stats().lights2dDropped == 4);
}

// ------------------------------------------------------------------------------------------ light buffer and tile shadows

namespace {

bool light_format_is(const char* name) {
    const char* v = std::getenv("FA_LIGHT_FORMAT");
    return v && std::string(v) == name;
}

// A flat lit floor over the whole view, no ambient light: only the lights show. Returns nothing; the tests add lights.
void lit_floor(World& w) {
    camera_at(w);
    w.settings().ambientLight = Color{0, 0, 0, 1};
    lit_sprite(w, "", {0, 0, 0}, {320, 180});
}

// A vertical wall of solid tiles one tile wide covering world x in [0, 16), taller than the view. Returns the tilemap entity.
Entity tile_wall(World& w, bool occludes = true) {
    Entity map = make(w, "wall", {0, 96, 0});
    auto& tm = w.add<Tilemap>(map);
    tm.tileset = "assets/white16.png";
    tm.tileSize = {16, 16};
    Json rows = Json::array();
    for (int r = 0; r < 12; ++r) rows.push_back(Json::array({0}));
    set_tilemap_tiles(tm, rows);
    tm.solidTiles = Json::array({0});
    tm.occludesLight = occludes;
    tm.layer = -20;  // behind the floor: the wall tiles do not paint over the sampled pixels
    return map;
}

Entity point_light(World& w, Vec3 pos, float radius = 200, bool shadows = true) {
    Entity e = make(w, "lamp", pos);
    auto& l = w.add<Light2D>(e);
    l.radius = radius;
    l.falloff = 1;
    l.intensity = 1;
    l.castShadows = shadows;
    return e;
}

// The brightness at world (x, y) of the default camera.
float at(const Image& img, float x, float y) { return img.pixel(int(160 + x), int(90 - y)).r; }

}  // namespace

TEST_CASE(
    "Light2D buffer: a wall of solid tiles leaves the far side dark, a light without castShadows shines through") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    save(solid(16, 16, Color::white()), "assets/white16.png");
    World w;
    lit_floor(w);
    tile_wall(w);
    Entity lamp = point_light(w, {-80, 0, 0});
    Image img = g.render(w);
    CHECK(at(img, -40, 0) == doctest::Approx(0.8f).epsilon(0.04));  // 40 from the lamp: 1 - 40/200
    CHECK(at(img, -40, 60) > 0.4f);                                 // the near side is lit all over
    CHECK(at(img, 40, 0) < 0.02f);                                  // behind the wall: 120 away would be 0.4
    CHECK(at(img, 40, 50) < 0.02f);
    CHECK(at(img, 40, -50) < 0.02f);
    CHECK(at(img, 100, 10) < 0.02f);
    CHECK(g.renderer.stats().lights2dShadowed == 1);
    CHECK(g.renderer.stats().lights2d == 1);
    // Lit from the side: the lamp's own picture of the wall is its front face, which stays lit (x just before the wall).
    CHECK(at(img, -2, 0) > 0.5f);

    // The same lamp without castShadows: the wall does not matter.
    w.get<Light2D>(lamp)->castShadows = false;
    img = g.render(w);
    CHECK(at(img, 40, 0) == doctest::Approx(0.4f).epsilon(0.05));
    CHECK(g.renderer.stats().lights2dShadowed == 0);

    // castShadows but a tilemap that does not occlude: also shines through.
    w.get<Light2D>(lamp)->castShadows = true;
    w.get<Tilemap>(w.find("wall"))->occludesLight = false;
    img = g.render(w);
    CHECK(at(img, 40, 0) == doctest::Approx(0.4f).epsilon(0.05));
    CHECK(g.renderer.stats().lights2dShadowed == 0);
}

TEST_CASE("Light2D buffer: editing a solid tile updates the shadow on the next frame") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    save(solid(16, 16, Color::white()), "assets/white16.png");
    World w;
    lit_floor(w);
    Entity map = tile_wall(w);
    point_light(w, {-80, 0, 0});
    Image img = g.render(w);
    CHECK(at(img, 40, 0) < 0.02f);
    // Open a doorway: rows 5 and 6 are the ones at y in [16, 0) and [0, -16) of the 96-high origin: y = 96 - 16 * row.
    Tilemap& tm = *w.get<Tilemap>(map);
    REQUIRE(set_tilemap_tile(tm, 0, 5, -1));
    REQUIRE(set_tilemap_tile(tm, 0, 6, -1));
    img = g.render(w);
    CHECK(at(img, 40, 0) > 0.3f);    // through the doorway
    CHECK(at(img, 40, 60) < 0.02f);  // still behind the rest of the wall
    // Close it again.
    REQUIRE(set_tilemap_tile(tm, 0, 5, 0));
    REQUIRE(set_tilemap_tile(tm, 0, 6, 0));
    img = g.render(w);
    CHECK(at(img, 40, 0) < 0.02f);
    // A tile that is not solid does not block.
    tm.solidTiles = Json::array();
    img = g.render(w);
    CHECK(at(img, 40, 0) > 0.3f);
}

TEST_CASE("Light2D buffer: a moving light and a light that stays both cast the shadow of the current frame") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    save(solid(16, 16, Color::white()), "assets/white16.png");
    World w;
    lit_floor(w);
    tile_wall(w);
    Entity lamp = point_light(w, {-80, 0, 0});
    Image a = g.render(w);
    Image b = g.render(w);  // a light that did not move: the same picture
    CHECK(diff_images(a, b, 1.0f / 255.0f).differingPixels == 0);
    // Over the wall: on the far side now.
    w.get<Transform>(lamp)->position = {80, 0, 0};
    Image c = g.render(w);
    CHECK(at(c, 40, 0) > 0.7f);
    CHECK(at(c, -40, 0) < 0.02f);
}

TEST_CASE("Light2D buffer: 64 lights all light the scene") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    save(solid(16, 16, Color::white()), "assets/white16.png");
    World w;
    lit_floor(w);
    struct Spot {
        float x, y;
    };
    std::vector<Spot> spots;
    for (int j = 0; j < 8; ++j)
        for (int i = 0; i < 8; ++i) {
            const Spot s{-140.0f + 40.0f * float(i), 77.0f - 22.0f * float(j)};
            spots.push_back(s);
            point_light(w, {s.x, s.y, 0}, 14, false);
        }
    Image img = g.render(w);
    CHECK(g.renderer.stats().lights2d == 64);
    CHECK(g.renderer.stats().lights2dDropped == 0);
    int lit = 0;
    for (const Spot& s : spots) {
        const float v = at(img, s.x, s.y);
        if (v > 0.9f) ++lit;
        // Between two lamps (20 from each of the two nearest horizontally, beyond radius 14): dark.
        CHECK(at(img, s.x + 20, s.y) < 0.02f);
    }
    if (light_format_is("none")) {
        // No light buffer on this GPU: the per-pixel path keeps the first 16 lights, as before M29.14.
        CHECK(lit >= 16);
        CHECK(lit < 64);
    } else {
        CHECK(lit == 64);
        CHECK(at(img, spots[63].x, spots[63].y) == doctest::Approx(1.0f).epsilon(0.03));
    }
}

TEST_CASE("Light2D buffer: lights add up and 40 lights that ask for shadows all get one") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    save(solid(16, 16, Color::white()), "assets/white16.png");
    World w;
    lit_floor(w);
    tile_wall(w);
    // 40 lights next to the wall on its left, all asking for shadows: all 40 get one (the cap is 256, shadow2d tests).
    for (int i = 0; i < 40; ++i) point_light(w, {-8.0f - 0.1f * float(i), 80.0f - 4.0f * float(i), 0}, 30, true);
    g.render(w);
    CHECK(g.renderer.stats().lights2d == 40);
    CHECK(g.renderer.stats().lights2dShadowed == 40);
    // Two overlapping lights add up: 0.5 + 0.5.
    World w2;
    lit_floor(w2);
    point_light(w2, {-50, 0, 0}, 100, false);
    point_light(w2, {50, 0, 0}, 100, false);
    Image img = g.render(w2);
    CHECK(at(img, 0, 0) == doctest::Approx(1.0f).epsilon(0.04));
}

TEST_CASE("Light2D buffer: a lit sprite with a normal map is shadowed too") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    save(solid(16, 16, Color::white()), "assets/white16.png");
    save(tilted_normal_map(16, 16), "assets/normal_tilt_x.png");
    World w;
    camera_at(w);
    w.settings().ambientLight = Color{0, 0, 0, 1};
    lit_sprite(w, "assets/normal_tilt_x.png", {0, 0, 0}, {320, 180});
    tile_wall(w);
    Entity lamp = point_light(w, {80, 0, 0});  // the normals lean towards +x: lit from the right
    Image img = g.render(w);
    CHECK(at(img, 40, 0) > 0.1f);
    CHECK(at(img, -40, 0) < 0.02f);
    w.get<Light2D>(lamp)->castShadows = false;
    img = g.render(w);
    CHECK(at(img, -40, 0) > 0.05f);
}

TEST_CASE("Light2D buffer: a scene without point lights or without lit visuals draws no light pass") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    save(solid(16, 16, Color::white()), "assets/white16.png");
    World none;
    lit_floor(none);
    g.render(none);
    const int withoutLight = g.renderer.stats().drawCalls;
    World one;
    lit_floor(one);
    point_light(one, {0, 0, 0}, 100, false);
    g.render(one);
    if (!light_format_is("none"))
        CHECK(g.renderer.stats().drawCalls == withoutLight + 1);
    else
        CHECK(g.renderer.stats().drawCalls == withoutLight);
    // A light and only unlit visuals: no pass.
    World unlit;
    camera_at(unlit);
    Entity plain = make(unlit, "plain", {0, 0, 0});
    auto& ps = unlit.add<Sprite>(plain);
    ps.texture = "assets/white16.png";
    point_light(unlit, {0, 0, 0}, 100, true);
    g.render(unlit);
    const int unlitCalls = g.renderer.stats().drawCalls;
    World noLight;
    camera_at(noLight);
    Entity plain2 = make(noLight, "plain", {0, 0, 0});
    noLight.add<Sprite>(plain2).texture = "assets/white16.png";
    g.render(noLight);
    CHECK(g.renderer.stats().drawCalls == unlitCalls);
}

// ------------------------------------------------------------------------------------------------------- sprite stacks (M107)

TEST_CASE("sprite stacks: a lit stack with a normal sheet is lit slice by slice and turns with the entity") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    // A sheet of two 16 x 16 cells: cell 0 (the base) has normals tilted towards +x, cell 1 (above it) flat ones.
    save(solid(32, 16, Color::white()), "assets/stack_sheet.png");
    Image normals = solid(32, 16, Color{(0.7071f + 1) * 0.5f, 0.5f, (0.7071f + 1) * 0.5f, 1});
    for (int y = 0; y < 16; ++y)
        for (int x = 16; x < 32; ++x) normals.set_pixel(x, y, Color{0.5f, 0.5f, 1.0f, 1});
    save(normals, "assets/stack_sheet_n.png");
    World w;
    camera_at(w);
    w.settings().ambientLight = Color{0, 0, 0, 1};
    sun(w, 180, 30);  // travels left: comes from +x, 30 degrees above the picture
    const float rotations[3] = {0, 90, 45};
    for (int i = 0; i < 3; ++i) {
        Entity e = make(w, "stack", {-100.0f + 100.0f * float(i), 0, 0});
        w.get<Transform>(e)->rotation.z = rotations[i];
        auto& st = w.add<SpriteStack>(e);
        st.texture = "assets/stack_sheet.png";
        st.normalMap = "assets/stack_sheet_n.png";
        st.slices = 2;
        st.columns = 2;
        st.spacing = 24;
        st.pivot = {0.5f, 0.5f};
        st.lit = true;
    }
    Image img = g.render(w);
    // Only comparisons between pixels of the same picture: the absolute values depend on the transfer curve of the target (sRGB or not), the
    // order of two brightnesses does not. The tilted normals get 0.97, 0.35 and 0.79 of the sun's light for the three rotations, the flat ones 0.5.
    float low[3],
        up[3];  // the base slice (cell 0, tilted normals) and the one above it (cell 1, flat normals) of each stack
    for (int i = 0; i < 3; ++i) {
        INFO("rotation " << rotations[i]);
        const int px = 160 - 100 + 100 * i;
        low[i] = brightness(img, px, 90);
        up[i] = brightness(img, px, 90 - 24);                                 // cell 1, 24 units UP: flat normals
        CHECK(up[i] > 0.1f);                                                  // the upper slice is lit
        CHECK(brightness(img, px + 40, 90 - 24) < 0.02f);                     // nothing beside the stack
        if (rotations[i] != 45) CHECK(brightness(img, px, 90 - 12) < 0.02f);  // the gap between two slices
    }
    CHECK(low[0] > up[0]);   // facing the light (0 degrees: 0.97 against 0.5)
    CHECK(low[2] > up[2]);   // 45 degrees: 0.79 against 0.5
    CHECK(low[1] < up[1]);   // turned 90 degrees away: 0.35 against 0.5
    CHECK(low[0] > low[2]);  // the more the normals turn away from the light, the darker the base
    CHECK(low[2] > low[1]);
    CHECK(up[0] == doctest::Approx(up[1]).epsilon(0.03));  // flat normals do not change with the rotation
    CHECK(up[0] == doctest::Approx(up[2]).epsilon(0.03));
    CHECK(g.renderer.stats().sprites == 3);  // a stack counts once, whatever its slices
}

TEST_CASE("sprite stacks: a linear sampler does not mix the next cell of the sheet into a slice") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    // Two 16 x 16 cells side by side: red, then blue. Enlarged to 32 x 32 with a linear filter, the last screen column of the red slice
    // reads a quarter of the way to the blue texel next to it unless the uv stay half a texel inside the cell.
    Image sheet = solid(32, 16, Color{1, 0, 0, 1});
    for (int y = 0; y < 16; ++y)
        for (int x = 16; x < 32; ++x) sheet.set_pixel(x, y, Color{0, 0, 1, 1});
    save(sheet, "assets/stack_two_cells.png");
    for (bool pixelArt : {false, true}) {
        INFO("pixelArt " << pixelArt);
        World w;
        camera_at(w);
        w.settings().ambientLight = Color{1, 1, 1, 1};
        Entity e = make(w, "stack", {0, 0, 0});
        auto& st = w.add<SpriteStack>(e);
        st.texture = "assets/stack_two_cells.png";
        st.slices = 2;
        st.columns = 2;
        st.size = {32, 32};
        st.spacing = 60;  // the second slice is far above the first
        st.pivot = {0.5f, 0.5f};
        st.pixelArt = pixelArt;
        const Image img = g.render(w);
        const Color left = img.pixel(160 - 16, 90),
                    right = img.pixel(160 + 15, 90);  // the first and last column of the red slice
        CHECK(right.r > 0.5f);
        CHECK(right.b < 0.05f);  // no blue from the next cell
        CHECK(left.b < 0.05f);
    }
}
