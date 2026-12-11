// M102 P9: animated tiles (Tilemap.tileAnimations). The table that picks the frame (tile_anim.h) is checked on its own; the
// renderer is checked through pixels (the colour pass) and through gi2d_gather (the emission and occluder pictures), so the
// frame a cell shows is the same everywhere it is drawn.
#include "test_util.h"

#include <algorithm>
#include <cmath>
#include <string>

#include "fa/scene/tilemap.h"
#include "fa/scene/camera_mask.h"
#include "frame.h"
#include "gi2d.h"
#include "render_internal.h"
#include "renderer_test_access.h"
#include "tile_anim.h"

using namespace fa;
using namespace fa::test;
using namespace fa::render;

namespace {

Json two_frames(int tile, int a, int b, double ms = 100) {
    return Json::array({Json::object({{"tile", tile},
                                      {"frames", Json::array({Json::object({{"tile", a}, {"ms", ms}}),
                                                              Json::object({{"tile", b}, {"ms", ms}})})}})});
}

// 4 tiles of 16 x 16 side by side: 0 red, 1 green left half and blue right half, 2 yellow, 3 magenta.
std::string write_anim_tileset() {
    const Color red = Color::hex(0xe02020), green = Color::hex(0x20e020), blue = Color::hex(0x2020e0),
                yellow = Color::hex(0xe0e020), magenta = Color::hex(0xe020e0);
    Image img;
    img.width = 64;
    img.height = 16;
    img.rgba.resize(std::size_t(img.width) * std::size_t(img.height) * 4);
    for (int y = 0; y < 16; ++y)
        for (int x = 0; x < 64; ++x) {
            Color c = red;
            if (x >= 48)
                c = magenta;
            else if (x >= 32)
                c = yellow;
            else if (x >= 16)
                c = (x - 16) < 8 ? green : blue;
            img.set_pixel(x, y, c);
        }
    const std::string path = "assets/anim_tiles.png";
    REQUIRE(save_png(img, path).ok());
    return path;
}

bool near_color(const Color& a, const Color& b, float tol = 0.03f) {
    return std::fabs(a.r - b.r) <= tol && std::fabs(a.g - b.g) <= tol && std::fabs(a.b - b.b) <= tol;
}

void set_clock(World& w, double seconds) {
    w.reset_clock();
    w.advance_clock(seconds);
}

// Cells (0,0) tile 0, (1,0) tile 0 flipped in X, (2,0) tile 3. Camera at the origin: cell (c, 0) covers pixels x 160+16c..176+16c,
// y 90..106.
Entity anim_map(World& w, const std::string& tileset, const Json& animations) {
    Entity cam = make(w, "cam", {0, 0, 0});
    auto& c = w.add<Camera>(cam);
    c.clearColor = Color::black();
    Entity map = make(w, "map", {0, 0, 0});
    auto& tm = w.add<Tilemap>(map);
    tm.tileset = tileset;
    tm.tileSize = {16, 16};
    tm.columns = 0;
    tm.tileAnimations = animations;
    set_tilemap_grid(tm, 3, 1, {0, make_tile(0, 0, true), 3});
    return map;
}

}  // namespace

TEST_CASE("tile animation table: the frame follows the clock, loops, and leaves other tiles alone") {
    TileAnimTable t;
    t.build(two_frames(5, 5, 6));
    REQUIRE_FALSE(t.empty());
    t.set_time(0);
    CHECK(t.frame_of(5) == 5);
    t.set_time(99.9);
    CHECK(t.frame_of(5) == 5);
    t.set_time(100);
    CHECK(t.frame_of(5) == 6);
    t.set_time(199.9);
    CHECK(t.frame_of(5) == 6);
    t.set_time(200);  // the loop is 200 ms long
    CHECK(t.frame_of(5) == 5);
    t.set_time(1e9 + 150);
    CHECK(t.frame_of(5) == 6);
    CHECK(t.frame_of(4) == 4);  // not animated, below the animated one
    CHECK(t.frame_of(7) == 7);  // not animated, above
    CHECK(t.frame_of(1 << 20) == (1 << 20));
    t.set_time(-5);  // a time that cannot be shows the first frame
    CHECK(t.frame_of(5) == 5);
    t.set_time(std::nan(""));
    CHECK(t.frame_of(5) == 5);
}

TEST_CASE("tile animation table: unequal frame lengths, a tile above the dense range, bad entries skipped") {
    const Json j = Json::parse(R"([
        {"tile": 2, "frames": [{"tile": 2, "ms": 50}, {"tile": 9, "ms": 300}, {"tile": 3, "ms": 50}]},
        {"tile": 70000, "frames": [{"tile": 70000, "ms": 10}, {"tile": 70001, "ms": 10}]},
        {"tile": 4, "frames": []},
        {"tile": 5, "frames": [{"tile": 6, "ms": -1}]},
        {"tile": 2, "frames": [{"tile": 8, "ms": 10}]},
        "junk",
        {"tile": 7, "frames": [{"tile": 8, "ms": 10}]}
    ])");
    TileAnimTable t;
    t.build(j);
    CHECK(t.size() == 3);  // 2, 70000 and 7 survive; the empty, the negative, the repeated tile and the string do not
    t.set_time(49);
    CHECK(t.frame_of(2) == 2);
    t.set_time(50);
    CHECK(t.frame_of(2) == 9);
    t.set_time(349);
    CHECK(t.frame_of(2) == 9);
    t.set_time(350);
    CHECK(t.frame_of(2) == 3);
    t.set_time(400);
    CHECK(t.frame_of(2) == 2);
    CHECK(t.frame_of(4) == 4);
    CHECK(t.frame_of(5) == 5);
    t.set_time(15);
    CHECK(t.frame_of(70000) == 70001);
    CHECK(t.frame_of(70002) == 70002);
    CHECK(t.frame_of(7) == 8);
    TileAnimTable none;
    none.build(Json::parse("5"));
    CHECK(none.empty());
}

TEST_CASE("tile animation cache: parsed once per change, nothing for an empty field, dropped when unused") {
    TileAnimCache cache;
    TileAnimTable scratch;
    const Json a = two_frames(1, 1, 2), b = two_frames(1, 1, 3);
    cache.begin_frame();
    CHECK(tile_anim_table(&cache, 7, Json::array(), 0, scratch) == nullptr);
    CHECK(tile_anim_table(&cache, 7, Json(), 0, scratch) == nullptr);
    CHECK(cache.builds == 0);  // an empty field costs a comparison and nothing else
    const TileAnimTable* t = tile_anim_table(&cache, 7, a, 100, scratch);
    REQUIRE(t != nullptr);
    CHECK(t->frame_of(1) == 2);
    CHECK(cache.builds == 1);
    for (int i = 0; i < 5; ++i) {
        cache.begin_frame();
        t = tile_anim_table(&cache, 7, a, 100.0 * i, scratch);
        REQUIRE(t != nullptr);
        CHECK(t->frame_of(1) == (i % 2 == 0 ? 1 : 2));
    }
    CHECK(cache.builds == 1);
    cache.begin_frame();
    t = tile_anim_table(&cache, 7, b, 100, scratch);  // the field changed: parsed again
    REQUIRE(t != nullptr);
    CHECK(t->frame_of(1) == 3);
    CHECK(cache.builds == 2);
    CHECK(cache.entries.size() == 1);
    cache.begin_frame();
    cache.begin_frame();  // one frame in which nobody asked for it, then it goes
    CHECK(cache.entries.empty());
    // A field with only bad entries gives no table, and is not parsed again every frame.
    const Json bad = Json::parse(R"([{"tile": 1, "frames": []}])");
    cache.begin_frame();
    CHECK(tile_anim_table(&cache, 9, bad, 0, scratch) == nullptr);
    CHECK(tile_anim_table(&cache, 9, bad, 0, scratch) == nullptr);
    CHECK(cache.builds == 3);
    // Without a cache the table is built into the scratch one.
    TileAnimTable local;
    t = tile_anim_table(nullptr, 1, a, 100, local);
    REQUIRE(t == &local);
    CHECK(t->frame_of(1) == 2);
}

TEST_CASE("animated tiles: a cell draws the frame of the engine clock, keeps its flip, loops; others stay") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string tileset = write_anim_tileset();
    const Color red = Color::hex(0xe02020), green = Color::hex(0x20e020), blue = Color::hex(0x2020e0),
                yellow = Color::hex(0xe0e020), magenta = Color::hex(0xe020e0);
    World w;
    anim_map(w, tileset, two_frames(0, 1, 2));
    // x: 164 = left half of cell 0, 172 = right half; 180 / 188 the same for cell 1 (flipped in X); 200 the third cell.
    auto at = [&](const Image& img, int x) { return img.pixel(x, 98); };
    set_clock(w, 0.0);
    Image img = g.render(w);
    CHECK(near_color(at(img, 164), green));
    CHECK(near_color(at(img, 172), blue));
    CHECK(near_color(at(img, 180), blue));  // the same frame turned
    CHECK(near_color(at(img, 188), green));
    CHECK(near_color(at(img, 200), magenta));
    set_clock(w, 0.15);
    img = g.render(w);
    CHECK(near_color(at(img, 164), yellow));
    CHECK(near_color(at(img, 172), yellow));
    CHECK(near_color(at(img, 180), yellow));
    CHECK(near_color(at(img, 200), magenta));
    set_clock(w, 0.2 + 0.05);  // looped back
    img = g.render(w);
    CHECK(near_color(at(img, 164), green));
    CHECK(near_color(at(img, 188), green));
    // The tiles array never changed.
    const Tilemap& tm = *w.get<Tilemap>(w.find("map"));
    CHECK(tilemap_tile_at(tm, tilemap_size(tm), 0, 0) == 0);
    CHECK(tilemap_tile_at(tm, tilemap_size(tm), 1, 0) == make_tile(0, 0, true));
}

TEST_CASE(
    "animated tiles: no entry or only bad entries draw exactly the plain map; editing the field is seen next frame") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string tileset = write_anim_tileset();
    World plain;
    anim_map(plain, tileset, Json::array());
    set_clock(plain, 0.3);
    const Image base = g.render(plain);
    auto same = [&](const Image& a) {
        REQUIRE(a.width == base.width);
        REQUIRE(a.rgba.size() == base.rgba.size());
        CHECK(a.rgba == base.rgba);
    };
    {
        World w;
        anim_map(w, tileset, Json::parse(R"([{"tile": 0, "frames": []}, {"tile": 3, "frames": [{"tile": 1}]}])"));
        set_clock(w, 0.3);
        same(g.render(w));
    }
    {
        World w;  // an animation of a tile no cell uses
        anim_map(w, tileset, two_frames(2, 2, 1));
        set_clock(w, 0.3);
        same(g.render(w));
    }
    World w;
    Entity map = anim_map(w, tileset, two_frames(0, 1, 2));
    set_clock(w, 0.0);
    Image img = g.render(w);
    CHECK(near_color(img.pixel(164, 98), Color::hex(0x20e020)));
    w.get<Tilemap>(map)->tileAnimations = two_frames(0, 2, 1);  // the field changes: the other order
    img = g.render(w);
    CHECK(near_color(img.pixel(164, 98), Color::hex(0xe0e020)));
    w.get<Tilemap>(map)->tileAnimations = Json::array();
    img = g.render(w);
    CHECK(near_color(img.pixel(164, 98), Color::hex(0xe02020)));
}

TEST_CASE("animated tiles: the 2D GI emission and occluder pictures use the frame, solid stays the authored tile") {
    Gfx& g = gfx();
    REQUIRE(g.ok);
    const std::string tileset = write_anim_tileset();
    Assets assets(*renderer_gpu(g.renderer));
    World w;
    Entity map = anim_map(w, tileset, two_frames(0, 1, 2));
    Tilemap& tm = *w.get<Tilemap>(map);
    tm.emissive = Color{0, 0, 1, 1};
    tm.occludesLight = true;
    tm.solidTiles = Json::array({0});
    set_tilemap_grid(tm, 1, 1, {0});
    Gi2dSettings s;
    s.on = true;
    s.range = 32.0f;
    s.resolutionScale = 1.0f;
    const Gi2dGeometry geom = gi2d_geometry(Rect{-160, -90, 320, 180}, 1.0f, s);
    REQUIRE(geom.valid);
    TileAnimCache cache;
    auto gather = [&](double seconds, Gi2dGather& out) {
        set_clock(w, seconds);
        cache.begin_frame();
        Frame f;
        f.assets = &assets;
        f.linear = false;
        f.tileAnims = &cache;
        f.mask = CameraMask::of(w, w.find("cam"));
        gi2d_gather(w, f, geom, out);
    };
    auto min_u = [](const std::vector<GiVertex>& v) {
        float m = 1e9f;
        for (const GiVertex& x : v) m = std::min(m, x.u);
        return m;
    };
    Gi2dGather first, second;
    gather(0.0, first);
    gather(0.15, second);
    REQUIRE(first.emitVerts.size() == 6);
    REQUIRE(second.emitVerts.size() == 6);
    CHECK(min_u(first.emitVerts) == doctest::Approx(16.0f / 64.0f).epsilon(0.01));   // tile 1
    CHECK(min_u(second.emitVerts) == doctest::Approx(32.0f / 64.0f).epsilon(0.01));  // tile 2
    // The occluder is made for the authored tile 0, whichever frame it shows, and its picture follows the frame.
    REQUIRE(first.occVerts.size() == 6);
    REQUIRE(second.occVerts.size() == 6);
    CHECK(min_u(first.occVerts) == doctest::Approx(16.0f / 64.0f).epsilon(0.01));
    CHECK(min_u(second.occVerts) == doctest::Approx(32.0f / 64.0f).epsilon(0.01));
    CHECK(cache.builds == 1);
}
