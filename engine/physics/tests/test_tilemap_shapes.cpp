// Tilemap.tileShapes (M102): a tile collides with its own rects and convex pieces of polygons instead of its whole cell.
#include <doctest.h>

#include <cmath>
#include <memory>
#include <mutex>
#include <optional>
#include <string>
#include <vector>

#include "../src/tile_shapes2d.h"
#include "fa/core/log.h"
#include "fa/physics/physics.h"
#include "fa/scene/tilemap.h"

using namespace fa;

namespace {

constexpr float kDt = 1.0f / 60.0f;

struct Sim {
    World world;
    Physics physics;
    Sim() { physics.init(PhysicsSettings{}); }
    void run(int steps) {
        for (int i = 0; i < steps; ++i) {
            world.events().clear();
            physics.step(world, kDt);
            world.advance_clock(kDt);
            world.flush();
        }
    }
};

// A 10 x 3 map of 16 px tiles with its top-left corner at (-80, 0); row 2 spans y in [-48, -32]. Tile 1 is a whole solid cell,
// tile 2 a slab on the bottom half, 3 a slope rising to the right over the whole tile, 4 a gentle slope (8 px high at the
// right edge), 5 an L (concave), 6 a bowtie, 7 a line.
Json shapes_json() {
    return Json::parse(R"([
        {"tile": 2, "shapes": [{"rect": [0, 8, 16, 8]}]},
        {"tile": 3, "shapes": [{"polygon": [[0, 16], [16, 16], [16, 0]]}]},
        {"tile": 4, "shapes": [{"polygon": [[0, 16], [16, 16], [16, 8]]}]},
        {"tile": 5, "shapes": [{"polygon": [[0, 0], [16, 0], [16, 8], [8, 8], [8, 16], [0, 16]]}]},
        {"tile": 6, "shapes": [{"polygon": [[0, 0], [16, 16], [16, 0], [0, 16]]}]},
        {"tile": 7, "shapes": [{"polygon": [[0, 8], [8, 8], [16, 8]]}]}
    ])");
}

// `row2` is the bottom row (10 cells); the two rows above are empty. Tile 1 and 2 are listed in solidTiles.
Entity add_map(Sim& s, const std::vector<int>& row2, const Json& shapes = shapes_json()) {
    Entity map = s.world.create("map", "map");
    s.world.get<Transform>(map)->position = {-80, 0, 0};
    Tilemap& tm = s.world.add<Tilemap>(map);
    tm.tileSize = {16, 16};
    tm.solidTiles = Json::array({1});
    tm.tileShapes = shapes;
    Json rows = Json::array();
    for (int r = 0; r < 3; ++r) {
        Json row = Json::array();
        for (int c = 0; c < 10; ++c) row.push_back(r == 2 ? row2[std::size_t(c)] : -1);
        rows.push_back(row);
    }
    set_tilemap_tiles(tm, rows);
    return map;
}

std::vector<int> row_of(int tile, int col = 0) {
    std::vector<int> row(10, -1);
    row[std::size_t(col)] = tile;
    return row;
}

// The y of the first surface a ray meets going down from y = -10 at `x` (world units), or nullopt.
std::optional<float> top_at(Sim& s, float x) {
    auto hit = s.physics.raycast2d(s.world, {x, -10}, {x, -100});
    if (!hit) return std::nullopt;
    return hit->point.y;
}
// The same going up from y = -100.
std::optional<float> under_at(Sim& s, float x) {
    auto hit = s.physics.raycast2d(s.world, {x, -100}, {x, -10});
    if (!hit) return std::nullopt;
    return hit->point.y;
}

int shape_count(Sim& s) {
    for (const Json& j : s.physics.debug_state(s.world))
        if (j.value("kind", "") == "tilemap") return j["shapeCount"].get<int>();
    return -1;
}
std::int64_t boxes_built(Sim& s) {
    for (const Json& j : s.physics.debug_state(s.world))
        if (j.value("kind", "") == "tilemap") return j["boxesBuilt"].get<std::int64_t>();
    return -1;
}

constexpr double kTol = 0.15;  // world units: Box2D's polygon skin is a few hundredths of a pixel

double area_of(const std::vector<Vec2>& p) {
    double a = 0;
    for (std::size_t i = 0; i < p.size(); ++i) {
        const Vec2 &u = p[i], &v = p[(i + 1) % p.size()];
        a += double(u.x) * double(v.y) - double(v.x) * double(u.y);
    }
    return std::fabs(a) * 0.5;
}

bool is_convex(const std::vector<Vec2>& p) {
    int sign = 0;
    for (std::size_t i = 0; i < p.size(); ++i) {
        const Vec2 &a = p[i], &b = p[(i + 1) % p.size()], &c = p[(i + 2) % p.size()];
        const double cr = double(b.x - a.x) * double(c.y - a.y) - double(b.y - a.y) * double(c.x - a.x);
        if (std::fabs(cr) < 1e-6) continue;
        const int sg = cr > 0 ? 1 : -1;
        if (sign != 0 && sg != sign) return false;
        sign = sg;
    }
    return true;
}

}  // namespace

TEST_CASE("tile shapes: a half-height slab collides only where its rect is, and a body rests on it") {
    Sim s;
    add_map(s, row_of(2, 3));
    s.run(2);
    REQUIRE(top_at(s, -80 + 3 * 16 + 8).has_value());
    CHECK(*top_at(s, -80 + 3 * 16 + 8) ==
          doctest::Approx(-40.0).epsilon(kTol / 40));      // the slab's top, not the cell's (-32)
    CHECK_FALSE(top_at(s, -80 + 2 * 16 + 8).has_value());  // the neighbour is empty
    CHECK(shape_count(s) == 1);
    Entity box = s.world.create("box", "box");
    s.world.get<Transform>(box)->position = {-80 + 3 * 16 + 8, 40, 0};
    s.world.add<Collider2D>(box).size = {12, 12};
    s.world.add<RigidBody2D>(box).type = BodyType::Dynamic;
    s.run(150);
    CHECK(s.world.world_position(box).y == doctest::Approx(-34.0).epsilon(0.05));  // -40 + 6
}

TEST_CASE("tile shapes: a slope polygon, and its flips, transpose and quarter turns") {
    Sim s;
    // Tile 3 (rises to the right over the whole tile) with no flags, flipX, flipY, then tile 4 with no flags, transposed and
    // turned a quarter clockwise. Cell columns 0..5; x offset 4 and 12 inside each cell.
    std::vector<int> row = {3, make_tile(3, 0, true, false),  make_tile(3, 0, false, true),
                            4, make_tile(4) | kTileTranspose, make_tile(4, 1)};
    row.resize(10, -1);
    add_map(s, row);
    s.run(2);
    auto at = [&](int col, float off) { return top_at(s, -80.0f + float(col) * 16.0f + off); };
    // Rises to the right: the surface is -48 + offset.
    REQUIRE(at(0, 4));
    CHECK(*at(0, 4) == doctest::Approx(-44.0).epsilon(kTol / 44));
    CHECK(*at(0, 12) == doctest::Approx(-36.0).epsilon(kTol / 36));
    // flipX: rises to the left.
    CHECK(*at(1, 4) == doctest::Approx(-36.0).epsilon(kTol / 36));
    CHECK(*at(1, 12) == doctest::Approx(-44.0).epsilon(kTol / 44));
    // flipY: the triangle hangs from the top: seen from below its hypotenuse is the first surface; from above it is the tile top.
    CHECK(*at(2, 4) == doctest::Approx(-32.0).epsilon(kTol / 32));
    REQUIRE(under_at(s, -80.0f + 2 * 16 + 4).has_value());
    CHECK(*under_at(s, -80.0f + 2 * 16 + 4) == doctest::Approx(-36.0).epsilon(kTol / 36));
    // Tile 4 plain: 8 px high at the right edge: -48 + offset / 2.
    CHECK(*at(3, 4) == doctest::Approx(-46.0).epsilon(kTol / 46));
    CHECK(*at(3, 12) == doctest::Approx(-42.0).epsilon(kTol / 42));
    // Transposed: the triangle (1,0) (1,1) (0.5,1): nothing on the left half, rising to the full height at the right edge.
    CHECK_FALSE(at(4, 4).has_value());
    REQUIRE(at(4, 12));
    CHECK(*at(4, 12) == doctest::Approx(-40.0).epsilon(kTol / 40));
    // A quarter turn clockwise (transpose + flipX): the triangle (0,0) (0,1) (0.5,1): full height on the left edge.
    REQUIRE(at(5, 4));
    CHECK(*at(5, 4) == doctest::Approx(-40.0).epsilon(kTol / 40));
    CHECK_FALSE(at(5, 12).has_value());
}

TEST_CASE("tile shapes: a concave polygon is split into convex pieces, and the notch stays empty") {
    Sim s;
    add_map(s, row_of(5, 2));  // the L: its right-bottom corner (x 8..16, y 8..16 of the tile) is empty
    s.run(2);
    CHECK(shape_count(s) >= 2);
    const float x = -80.0f + 2 * 16 + 12;
    REQUIRE(top_at(s, x));
    CHECK(*top_at(s, x) == doctest::Approx(-32.0).epsilon(0.01));  // the top arm
    REQUIRE(under_at(s, x));
    CHECK(*under_at(s, x) ==
          doctest::Approx(-40.0).epsilon(kTol / 40));  // seen from below: the arm's underside, not the cell's
    const float x2 = -80.0f + 2 * 16 + 4;              // the stem: solid all the way down
    REQUIRE(under_at(s, x2));
    CHECK(*under_at(s, x2) == doctest::Approx(-48.0).epsilon(kTol / 48));
}

TEST_CASE("tile shapes: the pieces of a concave or long polygon are convex, within 8 points and cover its area") {
    auto cut = [](std::vector<Vec2> poly, std::vector<std::vector<Vec2>>& out, std::string& why) {
        return detail::convex_pieces(poly, out, why);
    };
    std::vector<std::vector<Vec2>> pieces;
    std::string why;
    // A U shape (area 16*16 - 8*12 = 160).
    REQUIRE(cut({{0, 0}, {4, 0}, {4, 12}, {12, 12}, {12, 0}, {16, 0}, {16, 16}, {0, 16}}, pieces, why));
    double total = 0;
    for (const auto& p : pieces) {
        CHECK(is_convex(p));
        CHECK(p.size() >= 3);
        CHECK(p.size() <= 8);
        total += area_of(p);
    }
    CHECK(total == doctest::Approx(160.0));
    // A convex polygon of 24 points: more than a Box2D polygon holds, so it is cut, and nothing is lost.
    std::vector<Vec2> circle;
    for (int i = 0; i < 24; ++i)
        circle.push_back(
            {8.0f + 8.0f * std::cos(float(i) * 0.2617994f), 8.0f + 8.0f * std::sin(float(i) * 0.2617994f)});
    pieces.clear();
    REQUIRE(cut(circle, pieces, why));
    CHECK(pieces.size() >= 3);
    total = 0;
    for (const auto& p : pieces) {
        CHECK(is_convex(p));
        CHECK(p.size() <= 8);
        total += area_of(p);
    }
    CHECK(total == doctest::Approx(area_of(circle)).epsilon(1e-4));
    // A convex polygon with 6 points and a clockwise order stays one piece.
    pieces.clear();
    REQUIRE(cut({{0, 0}, {0, 8}, {4, 12}, {12, 12}, {16, 8}, {16, 0}}, pieces, why));
    CHECK(pieces.size() == 1);
    // Points on a line in the middle of an edge are dropped, not turned into a degenerate corner.
    pieces.clear();
    REQUIRE(cut({{0, 0}, {8, 0}, {16, 0}, {16, 16}, {0, 16}}, pieces, why));
    REQUIRE(pieces.size() == 1);
    CHECK(pieces[0].size() == 4);
}

TEST_CASE("tile shapes: degenerate polygons are refused with a reason and never become colliders") {
    std::vector<std::vector<Vec2>> pieces;
    std::string why;
    CHECK_FALSE(detail::convex_pieces(std::vector<Vec2>{{0, 0}, {8, 8}, {16, 16}}, pieces, why));  // a line
    CHECK(why.find("area") != std::string::npos);
    CHECK_FALSE(detail::convex_pieces(std::vector<Vec2>{{0, 0}, {16, 16}, {16, 0}, {0, 16}}, pieces, why));  // bowtie
    CHECK(why.find("itself") != std::string::npos);
    CHECK_FALSE(detail::convex_pieces(std::vector<Vec2>{{3, 3}, {3, 3}, {3, 3}}, pieces, why));  // one point
    CHECK_FALSE(
        detail::convex_pieces(std::vector<Vec2>{{0, 0}, {16, 0}, {8, 0}, {8, 16}}, pieces, why));  // doubles back
    CHECK_FALSE(detail::convex_pieces(std::vector<Vec2>{{0, 0}, {16, 0}, {16, 16}, {8, 0}, {0, 16}}, pieces,
                                      why));  // an edge cuts another
    CHECK(pieces.empty());

    Sim s;
    add_map(s, {6, 7, 1, 2, -1, -1, -1, -1, -1, -1});  // bowtie, line, whole solid, slab
    s.run(2);
    CHECK(shape_count(s) == 2);  // the whole-cell box and the slab; the bowtie and the line made nothing
    CHECK_FALSE(top_at(s, -80 + 8).has_value());
    CHECK_FALSE(top_at(s, -80 + 16 + 8).has_value());
    CHECK(top_at(s, -80 + 2 * 16 + 8).has_value());
}

TEST_CASE("tile shapes: an edit of a shaped cell rebuilds only that cell's pieces and keeps the merged boxes") {
    Sim s;
    // A floor of whole solid cells with a shaped cell at column 4 and a gap at column 7.
    std::vector<int> row = {1, 1, 1, 1, 3, 1, 1, -1, 1, 1};
    Entity map = add_map(s, row);
    s.run(2);
    Tilemap& tm = *s.world.get<Tilemap>(map);
    CHECK(shape_count(s) == 4);  // boxes: columns 0-3, 5-6, 8-9; the slope: one piece
    const std::int64_t built = boxes_built(s);
    // Slope -> slab: only the cell's own piece changes, no box is made.
    REQUIRE(set_tilemap_tile(tm, 4, 2, 2));
    s.run(1);
    CHECK(boxes_built(s) == built);
    CHECK(shape_count(s) == 4);
    CHECK(*top_at(s, -80.0f + 4 * 16 + 12) == doctest::Approx(-40.0).epsilon(kTol / 40));
    // A flag alone moves the pieces (the written indices carry none).
    REQUIRE(set_tilemap_tile(tm, 4, 2, make_tile(3, 0, true, false)));
    s.run(1);
    CHECK(boxes_built(s) == built);
    CHECK(*top_at(s, -80.0f + 4 * 16 + 4) == doctest::Approx(-36.0).epsilon(kTol / 36));
    REQUIRE(set_tilemap_tile(tm, 4, 2, make_tile(3, 0, false, false)));
    s.run(1);
    CHECK(*top_at(s, -80.0f + 4 * 16 + 4) == doctest::Approx(-44.0).epsilon(kTol / 44));
    // Removing the shaped tile takes its pieces away; a whole solid tile written there joins its neighbours.
    REQUIRE(set_tilemap_tile(tm, 4, 2, -1));
    s.run(1);
    CHECK(shape_count(s) == 3);
    CHECK_FALSE(top_at(s, -80.0f + 4 * 16 + 8).has_value());
    REQUIRE(set_tilemap_tile(tm, 4, 2, 1));
    s.run(1);
    CHECK(shape_count(s) == 2);  // columns 0-6 one box, 8-9 another
    // Adding a shaped tile in the gap.
    REQUIRE(set_tilemap_tile(tm, 7, 2, 2));
    s.run(1);
    CHECK(shape_count(s) == 3);
    CHECK(*top_at(s, -80.0f + 7 * 16 + 8) == doctest::Approx(-40.0).epsilon(kTol / 40));
    // A write that records no edit is read again in full: the same colliders a fresh build gives.
    tm.tiles.set(std::size_t(2 * 10 + 7), -1);
    s.run(1);
    CHECK_FALSE(top_at(s, -80.0f + 7 * 16 + 8).has_value());
    CHECK(shape_count(s) == 2);
}

TEST_CASE("tile shapes: a tile in both solidTiles and tileShapes uses its shapes; no tileShapes changes nothing") {
    {
        Sim s;
        Entity map = add_map(s, row_of(2, 1));
        s.world.get<Tilemap>(map)->solidTiles = Json::array({1, 2});
        s.run(2);
        CHECK(*top_at(s, -80.0f + 16 + 8) ==
              doctest::Approx(-40.0).epsilon(kTol / 40));  // the slab, not the whole cell
    }
    {
        Sim s;
        Entity map = add_map(s, row_of(1, 1), Json::array());
        s.run(2);
        CHECK(shape_count(s) == 1);
        CHECK(*top_at(s, -80.0f + 16 + 8) == doctest::Approx(-32.0).epsilon(0.01));
        s.world.get<Tilemap>(map)->tileShapes = shapes_json();  // listing other tiles keeps the floor as it is
        s.run(2);
        CHECK(shape_count(s) == 1);
        CHECK(*top_at(s, -80.0f + 16 + 8) == doctest::Approx(-32.0).epsilon(0.01));
    }
}

TEST_CASE("tile shapes: a map with only shaped tiles collides, and changing tileShapes rebuilds it") {
    Sim s;
    Entity map = add_map(s, row_of(2, 3));
    s.world.get<Tilemap>(map)->solidTiles = Json::array();  // nothing whole: the slab is the only collider
    s.run(2);
    CHECK(shape_count(s) == 1);
    CHECK(*top_at(s, -80.0f + 3 * 16 + 8) == doctest::Approx(-40.0).epsilon(kTol / 40));
    s.world.get<Tilemap>(map)->tileShapes = Json::parse(R"([{"tile": 2, "shapes": [{"rect": [0, 0, 16, 4]}]}])");
    s.run(2);
    CHECK(*top_at(s, -80.0f + 3 * 16 + 8) == doctest::Approx(-32.0).epsilon(0.01));  // now a thin plate at the top
    // An invalid tileShapes (a negative size) is reported and ignored: no collider, no crash, every frame.
    s.world.get<Tilemap>(map)->tileShapes = Json::parse(R"([{"tile": 2, "shapes": [{"rect": [0, 0, -16, 4]}]}])");
    s.run(5);
    CHECK_FALSE(top_at(s, -80.0f + 3 * 16 + 8).has_value());
    CHECK(shape_count(s) == -1);  // no body at all
}

TEST_CASE("tile shapes: an isometric map keeps its whole diamonds and ignores tileShapes") {
    Sim s;
    Entity map = s.world.create("iso", "iso");
    Tilemap& tm = s.world.add<Tilemap>(map);
    tm.projection = TilemapProjection::Isometric;
    tm.tileSize = {100, 50};
    tm.solidTiles = Json::array({1});
    tm.tileShapes = Json::parse(
        R"([{"tile": 1, "shapes": [{"rect": [0, 0, 10, 10]}]}, {"tile": 2, "shapes": [{"rect": [0, 0, 10, 10]}]}])");
    tm.width = 3;
    tm.height = 3;
    set_tilemap_tiles(tm, Json::parse("[-1,-1,-1, -1,1,2, -1,-1,-1]"));
    s.run(2);
    CHECK(shape_count(s) == 1);  // the diamond of tile 1 only: tile 2 is not solid and its shapes are ignored
    CHECK(s.physics.raycast2d(s.world, {0, -45}, {0, -105}).has_value());
}

TEST_CASE("tile shapes: a body rests on a gentle slope made of shaped tiles") {
    Sim s;
    add_map(s, {4, 4, 4, 4, 4, 4, 4, 4, 4, 4});  // ten teeth, each rising 8 px over 16 px (about 27 degrees)
    s.run(2);
    CHECK(shape_count(s) == 10);
    Entity ball = s.world.create("ball", "ball");
    s.world.get<Transform>(ball)->position = {-80 + 5 * 16 + 8, 20, 0};
    Collider2D& col = s.world.add<Collider2D>(ball);
    col.shape = ColliderShape::Circle;
    col.radius = 6;
    s.world.add<RigidBody2D>(ball).type = BodyType::Dynamic;
    s.run(240);
    const Vec3 p = s.world.world_position(ball);
    // It rolled into a valley between two teeth and stays on the surface: above the lowest point of the tiles (-48).
    CHECK(p.y > -48.0f);
    CHECK(p.y < -30.0f);
}

TEST_CASE("tile shapes: a rebuild with the same tileShapes keeps the collision of a map with no solidTiles") {
    // Scale: the body is rebuilt (the layout hash has the scale), the shapes did not change.
    {
        Sim s;
        Entity map = add_map(s, row_of(2, 3));
        s.world.get<Tilemap>(map)->solidTiles = Json::array();
        s.run(2);
        REQUIRE(shape_count(s) == 1);
        s.world.get<Transform>(map)->scale = {2, 2, 1};
        s.run(2);
        CHECK(shape_count(s) == 1);
        // Tiles are 32 px now: cell (3, 2) spans x in [16, 48]; its slab top is at -(2 + 0.5) * 32.
        auto hit = s.physics.raycast2d(s.world, {32, -10}, {32, -120});
        REQUIRE(hit.has_value());
        CHECK(hit->point.y == doctest::Approx(-80.0).epsilon(kTol / 80));
    }
    // tileSize: the same, and the rect is now a quarter to a half of the taller tile, on its left half.
    {
        Sim s;
        Entity map = add_map(s, row_of(2, 3));
        s.world.get<Tilemap>(map)->solidTiles = Json::array();
        s.run(2);
        REQUIRE(shape_count(s) == 1);
        s.world.get<Tilemap>(map)->tileSize = {32, 32};
        s.run(2);
        CHECK(shape_count(s) == 1);
        auto hit = s.physics.raycast2d(s.world, {24, -10}, {24, -120});
        REQUIRE(hit.has_value());
        CHECK(hit->point.y == doctest::Approx(-72.0).epsilon(kTol / 72));
    }
}

namespace {
// The warnings of the "physics" log category while alive.
struct PhysicsWarnings {
    struct Lines {
        std::mutex mu;
        std::vector<std::string> lines;
    };
    std::shared_ptr<Lines> shared = std::make_shared<Lines>();
    int id;
    PhysicsWarnings() {
        id = add_log_sink([l = shared](const LogEntry& e) {
            if (e.category != "physics" || e.level < LogLevel::Warn) return;
            std::lock_guard<std::mutex> lk(l->mu);
            l->lines.push_back(e.message);
        });
    }
    ~PhysicsWarnings() { remove_log_sink(id); }
    PhysicsWarnings(const PhysicsWarnings&) = delete;
    PhysicsWarnings& operator=(const PhysicsWarnings&) = delete;
    std::vector<std::string> lines() const {
        std::lock_guard<std::mutex> lk(shared->mu);
        return shared->lines;
    }
};
}  // namespace

TEST_CASE("tile shapes: a piece the physics engine cannot take is said once, not dropped silently") {
    PhysicsWarnings log;
    Sim s;
    // 1e-6 px high: a valid rect for the parser, far below any weld threshold, so a sliver for Box2D
    Entity map = add_map(s, row_of(2, 3), Json::parse(R"([{"tile": 2, "shapes": [{"rect": [0, 8, 16, 0.000001]}]}])"));
    s.world.get<Tilemap>(map)->solidTiles = Json::array();
    s.run(5);
    int said = 0;
    for (const std::string& line : log.lines())
        if (line.find("too thin") != std::string::npos) ++said;
    CHECK(said == 1);
}

TEST_CASE("tile shapes: a map found to have no collision is not parsed again, and starts to collide when it changes") {
    PhysicsWarnings log;
    Sim s;
    // an invalid shape (negative size) and no solidTiles: no collision, said once over many steps
    Entity map = add_map(s, row_of(2, 3), Json::parse(R"([{"tile": 2, "shapes": [{"rect": [0, 0, -16, 4]}]}])"));
    s.world.get<Tilemap>(map)->solidTiles = Json::array();
    s.run(30);
    CHECK(shape_count(s) == -1);
    CHECK(log.lines().size() == 1);
    // a layout change that keeps the map without collision (the scale moves every step) does not say it again
    for (int i = 0; i < 6; ++i) {
        s.world.get<Tilemap>(map)->tileSize = {16.0f + float(i), 16.0f};
        s.run(1);
    }
    CHECK(log.lines().size() == 1);
    s.world.get<Tilemap>(map)->tileSize = {16.0f, 16.0f};
    s.run(1);
    // a change of tileShapes is seen at once by the layout hash, which is still read every step
    s.world.get<Tilemap>(map)->tileShapes = Json::parse(R"([{"tile": 2, "shapes": [{"rect": [0, 8, 16, 8]}]}])");
    s.run(2);
    CHECK(shape_count(s) == 1);
    // and so is a change of solidTiles
    Sim t;
    Entity none = add_map(t, row_of(1, 3), Json::array());
    t.world.get<Tilemap>(none)->solidTiles = Json::array();
    t.run(10);
    CHECK(shape_count(t) == -1);
    t.world.get<Tilemap>(none)->solidTiles = Json::array({1});
    t.run(2);
    CHECK(shape_count(t) >= 1);
}
