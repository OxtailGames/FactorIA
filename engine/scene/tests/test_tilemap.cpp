#include <doctest.h>

#include <limits>
#include <tuple>

#include "fa/scene/serialize.h"
#include "fa/scene/tilemap.h"

using namespace fa;

namespace {

Tilemap map_with(int w, int h, const char* tilesJson, const char* solidJson = "[]") {
    Tilemap tm;
    tm.width = w;
    tm.height = h;
    set_tilemap_tiles(tm, Json::parse(tilesJson));
    tm.solidTiles = Json::parse(solidJson);
    tm.tileSize = {16, 16};
    return tm;
}

const TilemapIssue* find_issue(const std::vector<TilemapIssue>& issues, const std::string& pointer,
                               const std::string& needle = "") {
    for (const TilemapIssue& i : issues)
        if (i.pointer == pointer && i.message.find(needle) != std::string::npos) return &i;
    return nullptr;
}

}  // namespace

TEST_CASE("tilemap: valid data in both forms has no issues") {
    CHECK(check_tilemap(Tilemap{}).empty());  // an empty default tilemap is fine
    CHECK(check_tilemap(map_with(3, 2, "[-1,0,1, 2,2,2]", "[0,1]")).empty());
    CHECK(check_tilemap(map_with(3, 2, "[[-1,0,1],[2,2,2]]", "[0]")).empty());
    // Rows form: the rows define the size, so width/height are not needed (even with solid tiles).
    CHECK(check_tilemap(map_with(0, 0, "[[-1,0,1],[2,2,2]]", "[0,2]")).empty());
}

TEST_CASE("tilemap: a flat array must have width*height entries") {
    auto issues = check_tilemap(map_with(3, 3, "[0,0,0, 1,1,1]"));
    REQUIRE(issues.size() == 1);
    CHECK(issues[0].error);
    CHECK(issues[0].pointer == "/tiles");
    CHECK(issues[0].message.find("6 entries") != std::string::npos);
    CHECK(issues[0].message.find("3 x 3 = 9") != std::string::npos);
    CHECK(issues[0].hint.find("row 0 at the TOP") != std::string::npos);
    CHECK(issues[0].hint.find("scene.place_ascii") != std::string::npos);
    CHECK(issues[0].hint.find("scene.import_ascii") != std::string::npos);
}

TEST_CASE("tilemap: a rows form must be equal rows that match width and height (flatten_tilemap_rows)") {
    auto flatten = [](const char* json) {
        Json fields = Json::parse(json);
        auto issues = flatten_tilemap_rows(fields);
        return std::make_pair(issues, fields);
    };
    auto [issues, fields] = flatten(R"({"width":3,"height":2,"tiles":[[0,0,0],[1,1]]})");
    REQUIRE(issues.size() == 1);
    CHECK(issues[0].pointer == "/tiles/1");
    CHECK(issues[0].message.find("row 1") != std::string::npos);
    CHECK(issues[0].message.find("2 entries") != std::string::npos);
    CHECK(fields["tiles"].is_array());
    CHECK(fields["tiles"][0].is_array());  // left as it was

    std::tie(issues, fields) = flatten(R"({"width":3,"height":3,"tiles":[[0,0,0],[1,1,1]]})");
    REQUIRE(issues.size() == 1);
    CHECK(issues[0].pointer == "/tiles");
    CHECK(issues[0].message.find("2 rows but height is 3") != std::string::npos);

    std::tie(issues, fields) = flatten(R"({"tiles":[[0,0,0], 5]})");
    REQUIRE(issues.size() >= 1);
    CHECK(issues[0].pointer == "/tiles/1");
    CHECK(issues[0].message.find("mixes") != std::string::npos);

    // The good case: flat list, size from the rows.
    std::tie(issues, fields) = flatten(R"({"width":9,"tiles":[[0,1],[2,3]]})");
    CHECK(issues.size() == 2);  // width says 9 but the rows are 2 wide
    std::tie(issues, fields) = flatten(R"({"tiles":[[0,1],[2,3],[4,5]]})");
    CHECK(issues.empty());
    CHECK(fields["tiles"] == Json::parse("[0,1,2,3,4,5]"));
    CHECK(fields["width"] == 2);
    CHECK(fields["height"] == 3);
    // Whole numbers written as floats (3.0) are stored as integers, so the array takes them.
    std::tie(issues, fields) = flatten(R"({"tiles":[[3.0,1],[-1.0,0.0]]})");
    CHECK(issues.empty());
    CHECK(fields["tiles"] == Json::parse("[3,1,-1,0]"));
    for (const Json& v : fields["tiles"]) CHECK(v.is_number_integer());
    // A flat or missing list is not touched.
    std::tie(issues, fields) = flatten(R"({"tiles":[0,1,2]})");
    CHECK(issues.empty());
    CHECK(fields["tiles"] == Json::parse("[0,1,2]"));
}

TEST_CASE("tilemap: tile values must be integers >= -1 (strings point at scene.place_ascii)") {
    Json fields = Json::parse(R"({"tiles":[[0,"#"],[-2,1.5]]})");
    auto issues = flatten_tilemap_rows(fields);
    REQUIRE(issues.size() == 2);
    const TilemapIssue* str = find_issue(issues, "/tiles/0/1", "string");
    REQUIRE(str != nullptr);
    CHECK(str->hint.find("scene.place_ascii") != std::string::npos);
    CHECK(find_issue(issues, "/tiles/1/1", "integer") != nullptr);
    // -2 is a whole number, so it reaches the array and check_tilemap names it.
    Tilemap bad = map_with(2, 1, "[0, 0]");
    const std::int32_t withNegative[] = {0, -2};
    bad.tiles.assign(withNegative, 2);  // set_tilemap_tiles turns a negative number into -1; a direct write keeps it
    issues = check_tilemap(bad);
    REQUIRE(issues.size() == 1);
    CHECK(issues[0].pointer == "/tiles/1");
    CHECK(issues[0].message.find("-2") != std::string::npos);

    // A flat list: strings (ASCII art rows), fractions and a value that is not an array.
    issues = check_tilemap_tiles_json(Json::parse(R"({"tiles":[0,"#",1.5]})"));
    REQUIRE(issues.size() == 2);
    CHECK(find_issue(issues, "/tiles/1", "string") != nullptr);
    CHECK(find_issue(issues, "/tiles/2", "integer") != nullptr);
    issues = check_tilemap_tiles_json(Json::parse(R"({"tiles":"##"})"));
    REQUIRE(issues.size() == 1);
    CHECK(issues[0].message.find("must be an array") != std::string::npos);
    CHECK(check_tilemap_tiles_json(Json::parse(R"({"tiles":[0,1,-1]})")).empty());

    // A broken map does not flood the output.
    std::string many = R"({"tiles":[)";
    for (int i = 0; i < 100; ++i) many += std::string(i ? "," : "") + "\"x\"";
    many += "]}";
    issues = check_tilemap_tiles_json(Json::parse(many));
    CHECK(issues.size() <= 7);
    CHECK(find_issue(issues, "/tiles", "more invalid tiles") != nullptr);
}

TEST_CASE("tilemap: a flat array without width is read as one row (warning); solidTiles and tileSize are checked") {
    // Collision and drawing both read it as ONE row of 3 tiles, so it is a warning, never an error.
    auto issues = check_tilemap(map_with(0, 0, "[0,1,0]", "[0]"));
    REQUIRE(issues.size() == 1);
    CHECK_FALSE(issues[0].error);
    CHECK(issues[0].pointer == "/width");
    CHECK(issues[0].message.find("3 x 1") != std::string::npos);
    CHECK(issues[0].hint.find("array of rows") != std::string::npos);

    // Width alone is enough when the list fills whole rows; a ragged last row is a warning.
    CHECK(check_tilemap(map_with(3, 0, "[0,1,0, 1,1,1]")).empty());
    issues = check_tilemap(map_with(3, 0, "[0,1,0, 1]"));
    REQUIRE(issues.size() == 1);
    CHECK_FALSE(issues[0].error);
    CHECK(issues[0].pointer == "/height");

    issues = check_tilemap(map_with(1, 1, "[0]", "[0, \"a\", 1.5]"));
    REQUIRE(issues.size() == 2);
    CHECK(issues[0].pointer == "/solidTiles/1");

    Tilemap tm = map_with(1, 1, "[0]");
    tm.tileSize = {0, 16};
    issues = check_tilemap(tm);
    REQUIRE(issues.size() == 1);
    CHECK(issues[0].pointer == "/tileSize");
}

TEST_CASE("tilemap: the scene loader reports bad tilemap data with file pointers, and the entity still loads") {
    World w;
    Json scene = Json::parse(R"({
      "format": "factoria.scene/1",
      "entities": [
        { "id": "ok", "components": { "Tilemap": { "width": 2, "height": 1, "tiles": [0, 1] } } },
        { "id": "map", "components": { "Tilemap": { "width": 3, "height": 2, "tiles": [0, 1, 0, 1], "solidTiles": [0] } } }
      ] })");
    LoadReport r = load_scene(w, scene, "level.scene.json");
    REQUIRE(r.messages.size() == 1);
    const LoadMessage& m = r.messages[0];
    CHECK(m.severity == LoadMessage::Severity::Error);
    CHECK(m.pointer == "/entities/1/components/Tilemap/tiles");
    CHECK(m.source == "level.scene.json");
    CHECK(m.message.find("4 entries") != std::string::npos);
    CHECK_FALSE(m.hint.empty());
    CHECK(w.entity_count() == 2);

    // Patching another field of an already inconsistent tilemap is not blocked (checks run on load, not on patch).
    Entity map = w.find_by_id("map");
    REQUIRE(bool(map));
    auto patched = patch_component(w, map, World::type_of<Tilemap>(), Json::parse(R"({"layer": 3})"));
    CHECK(patched.ok());
    CHECK(w.get<Tilemap>(map)->layer == 3);
}

TEST_CASE("tilemap: grid helpers") {
    Tilemap tm;
    tm.tileSize = {32, 16};
    set_tilemap_grid(tm, 3, 2, {0, -1, 2, 3, 4, 5});
    CHECK(tm.width == 3);
    CHECK(tm.height == 2);
    CHECK(std::vector<std::int32_t>(tm.tiles.cdata(), tm.tiles.cdata() + tm.tiles.size()) ==
          std::vector<std::int32_t>{0, -1, 2, 3, 4, 5});
    CHECK(check_tilemap(tm).empty());

    // Cell (col 2, row 1): centre ((2 + 0.5) * 32, -(1 + 0.5) * 16), row 0 is the top row.
    Vec2 c = tilemap_cell_center(tm, 2, 1);
    CHECK(c.x == doctest::Approx(80.0f));
    CHECK(c.y == doctest::Approx(-24.0f));

    // 128x32 image of 32x32 tiles: 4 columns x 1 row.
    tm.tileSize = {32, 32};
    tm.columns = 4;
    CHECK(tileset_tile_count(tm, 128, 32) == 4);
    tm.columns = 2;
    CHECK(tileset_tile_count(tm, 128, 64) == 4);  // columns * whole tile rows
    tm.columns = 0;
    CHECK(tileset_tile_count(tm, 128, 64) == 8);  // columns derived from the image width
    CHECK(tileset_tile_count(tm, 0, 64) == 0);
    CHECK(tileset_tile_count(tm, 128, 16) == 0);  // shorter than one tile row
}

TEST_CASE("tilemap: tilemap_grid is the one definition of the map size, for both forms") {
    // Rows form: size from the rows, width/height fields not needed.
    TilemapGrid g = tilemap_grid(map_with(0, 0, "[[-1,0,1],[2,2,2]]"));
    CHECK(g.width == 3);
    CHECK(g.height == 2);
    CHECK(g.tiles == std::vector<int>{-1, 0, 1, 2, 2, 2});
    CHECK(g.at(2, 0) == 1);
    CHECK(g.at(0, 1) == 2);
    CHECK(g.at(3, 0) == -1);  // outside the map
    CHECK(g.at(0, -1) == -1);
    CHECK_FALSE(g.empty());

    // Rows form ignores width/height (check_tilemap reports a disagreement); short rows are padded, junk is -1.
    g = tilemap_grid(map_with(9, 9, "[[0,1,2],[3],\"x\"]"));
    CHECK(g.width == 3);
    CHECK(g.height == 3);
    CHECK(g.tiles == std::vector<int>{0, 1, 2, 3, -1, -1, -1, -1, -1});

    // Flat form: width/height fields.
    g = tilemap_grid(map_with(3, 2, "[-1,0,1, 2,2,2]"));
    CHECK(g.width == 3);
    CHECK(g.height == 2);
    CHECK(g.tiles == std::vector<int>{-1, 0, 1, 2, 2, 2});
    // ... too few entries are -1, extra ones are ignored.
    CHECK(tilemap_grid(map_with(3, 2, "[1,1,1, 2]")).tiles == std::vector<int>{1, 1, 1, 2, -1, -1});
    CHECK(tilemap_grid(map_with(2, 1, "[1,1,1,1]")).tiles == std::vector<int>{1, 1});
    // ... a missing width is ONE row (or tiles / height columns), a missing height is the rows the list needs.
    g = tilemap_grid(map_with(0, 0, "[0,1,0]"));
    CHECK((g.width == 3 && g.height == 1));
    g = tilemap_grid(map_with(0, 2, "[0,1,0, 1,1,1]"));
    CHECK((g.width == 3 && g.height == 2));
    g = tilemap_grid(map_with(3, 0, "[0,1,0, 1,1]"));
    CHECK((g.width == 3 && g.height == 2));
    CHECK(g.tiles == std::vector<int>{0, 1, 0, 1, 1, -1});

    // Anything that is not a tile index is empty: strings, negatives other than -1, null.
    CHECK(tilemap_grid(map_with(4, 1, "[\"a\", -5, null, 7]")).tiles == std::vector<int>{-1, -1, -1, 7});

    // No tiles, no grid; the size alone agrees with the grid.
    CHECK(tilemap_grid(Tilemap{}).empty());
    CHECK(tilemap_grid(map_with(3, 2, "[]")).empty());
    CHECK(tilemap_size(map_with(0, 0, "[[0,1],[2,3],[4,5]]")).height == 3);
    CHECK(tilemap_size(map_with(0, 0, "[[0,1],[2,3],[4,5]]")).width == 2);
    CHECK(tilemap_size(map_with(0, 0, "[0,1,2,3,4]")).width == 5);
}

TEST_CASE("tilemap: columns 0 (the default) is derived from the tileset image") {
    Tilemap tm;
    CHECK(tm.columns == 0);
    tm.tileSize = {32, 32};
    CHECK(tileset_columns(tm, 128) == 4);  // 128 / 32
    CHECK(tileset_columns(tm, 16) == 1);   // narrower than one tile: at least 1
    CHECK(tileset_columns(tm, 0) == 0);    // unknown image
    tm.columns = 3;
    CHECK(tileset_columns(tm, 128) == 3);  // an explicit value wins
    CHECK(tileset_columns(tm, 0) == 3);

    // A tileSize far below a pixel: the count is clamped in float and saturated, never an int overflow.
    Tilemap tiny;
    tiny.tileSize = {1e-9f, 1e-9f};
    CHECK(tileset_columns(tiny, 4096) == 16777216);
    CHECK(tileset_tile_count(tiny, 4096, 4096) == std::numeric_limits<int>::max());
    tiny.tileSize = {0.001f, 0.001f};
    tiny.spacing = 3;
    CHECK(tileset_tile_count(tiny, 64, 64) > 0);

    // A scene that does not mention columns loads with 0; an explicit 0 is accepted, an explicit 1 stays 1.
    World w;
    Json scene = Json::parse(R"({
      "format": "factoria.scene/1",
      "entities": [
        { "id": "auto", "components": { "Tilemap": { "tileSize": [32, 32] } } },
        { "id": "zero", "components": { "Tilemap": { "columns": 0 } } },
        { "id": "one", "components": { "Tilemap": { "columns": 1 } } }
      ] })");
    LoadReport r = load_scene(w, scene, "level.scene.json");
    CHECK(r.messages.empty());
    CHECK(w.get<Tilemap>(w.find_by_id("auto"))->columns == 0);
    CHECK(w.get<Tilemap>(w.find_by_id("zero"))->columns == 0);
    CHECK(w.get<Tilemap>(w.find_by_id("one"))->columns == 1);
}

namespace {

Tilemap iso_map(int w, int h) {
    Tilemap tm;
    tm.projection = TilemapProjection::Isometric;
    tm.tileSize = {100, 50};
    std::vector<int> tiles(std::size_t(w) * std::size_t(h), 0);
    set_tilemap_grid(tm, w, h, tiles);
    return tm;
}

}  // namespace

TEST_CASE("tilemap: isometric cell centres, cell_at and bounds") {
    Tilemap tm = iso_map(4, 3);
    // Cell (0, 0) sits under the map's top vertex; +col runs down-right, +row down-left.
    CHECK(tilemap_cell_center(tm, 0, 0).x == doctest::Approx(0));
    CHECK(tilemap_cell_center(tm, 0, 0).y == doctest::Approx(-25));
    CHECK(tilemap_cell_center(tm, 1, 0).x == doctest::Approx(50));
    CHECK(tilemap_cell_center(tm, 1, 0).y == doctest::Approx(-50));
    CHECK(tilemap_cell_center(tm, 0, 1).x == doctest::Approx(-50));
    CHECK(tilemap_cell_center(tm, 0, 1).y == doctest::Approx(-50));
    CHECK(tilemap_cell_center(tm, 2, 2).x == doctest::Approx(0));
    CHECK(tilemap_cell_center(tm, 2, 2).y == doctest::Approx(-125));
    // Every centre maps back to its own cell, and so do points a little off the centre but inside the diamond.
    for (int r = -2; r < 6; ++r)
        for (int c = -2; c < 6; ++c) {
            Vec2 p = tilemap_cell_center(tm, c, r);
            for (Vec2 d : {Vec2{0, 0}, Vec2{30, 0}, Vec2{-30, 0}, Vec2{0, 15}, Vec2{0, -15}}) {
                int cc = 99, rr = 99;
                REQUIRE(tilemap_cell_at_local(tm, {p.x + d.x, p.y + d.y}, cc, rr));
                CHECK(cc == c);
                CHECK(rr == r);
            }
        }
    // The ground height decouples the diamond from the image height.
    tm.groundHeight = 40;
    CHECK(tilemap_ground_height(tm) == 40);
    CHECK(tilemap_cell_center(tm, 1, 1).y == doctest::Approx(-60));
    // The orthogonal map is untouched by the iso fields.
    Tilemap o = map_with(2, 2, "[0,0,0,0]");
    o.groundHeight = 99;
    CHECK(tilemap_ground_height(o) == 16);
    CHECK(tilemap_cell_center(o, 1, 1).x == doctest::Approx(24));
    CHECK(tilemap_cell_center(o, 1, 1).y == doctest::Approx(-24));
    int c = 0, r = 0;
    REQUIRE(tilemap_cell_at_local(o, {17, -33}, c, r));
    CHECK(c == 1);
    CHECK(r == 2);

    // Bounds of the iso map cover every drawn image: the leftmost cell (0, h-1), the rightmost (w-1, 0).
    Tilemap b = iso_map(4, 3);
    Rect box = tilemap_local_bounds(b, tilemap_size(b));
    CHECK(box.x == doctest::Approx(-150));
    CHECK(box.x + box.w == doctest::Approx(200));
    CHECK(box.y + box.h == doctest::Approx(0));
    CHECK(box.y == doctest::Approx(-(4 + 3 - 2) * 25.0f - 50.0f));
    b.groundOffset = 10;
    b.tileSize = {100, 60};
    Rect tall = tilemap_local_bounds(b, tilemap_size(b));
    CHECK(tall.y + tall.h == doctest::Approx(10));
}

TEST_CASE("tilemap: isometric ground fields are checked") {
    Tilemap tm = iso_map(2, 2);
    CHECK(check_tilemap(tm).empty());
    tm.groundHeight = 40;
    tm.groundOffset = 10;
    CHECK(check_tilemap(tm).empty());
    tm.groundOffset = 20;  // 20 + 40 > 50: the diamond sticks out of the image
    auto issues = check_tilemap(tm);
    REQUIRE(issues.size() == 1);
    CHECK_FALSE(issues[0].error);
    CHECK(issues[0].pointer == "/groundOffset");
    tm.groundHeight = -1;
    issues = check_tilemap(tm);
    REQUIRE(issues.size() == 1);
    CHECK(issues[0].error);
    CHECK(issues[0].pointer == "/groundHeight");
}

TEST_CASE("tilemap: the projection is saved and loaded by name") {
    World w;
    Json scene = Json::parse(R"({
      "format": "factoria.scene/1",
      "entities": [
        { "id": "iso", "components": { "Tilemap": { "projection": "isometric", "tileSize": [100, 60], "groundHeight": 50, "groundOffset": 5 } } }
      ] })");
    LoadReport r = load_scene(w, scene, "level.scene.json");
    for (const auto& m : r.messages) MESSAGE(m.to_string());
    CHECK(r.messages.empty());
    const Tilemap* tm = w.get<Tilemap>(w.find_by_id("iso"));
    REQUIRE(tm);
    CHECK(tm->projection == TilemapProjection::Isometric);
    CHECK(tm->groundOffset == 5);
    Json out = save_scene(w);
    CHECK(out.dump().find("\"isometric\"") != std::string::npos);
}

// ---- the logic layer (M102)

TEST_CASE("tilemap logic: writes are counted and explained like tile edits") {
    Tilemap tm;
    tm.tileSize = {16, 16};
    set_tilemap_grid(tm, 4, 3, std::vector<int>(12, -1));
    const TilemapSize size = tilemap_size(tm);
    CHECK(tm.logic.empty());
    CHECK(tilemap_logic_at(tm, size, 1, 1) == 0);
    // Writing 0 to a map with no logic layer does nothing.
    CHECK(set_tilemap_logic(tm, 1, 1, 0));
    CHECK(tm.logic.empty());
    // Out of range and out-of-bounds values are refused.
    CHECK_FALSE(set_tilemap_logic(tm, 4, 0, 1));
    CHECK_FALSE(set_tilemap_logic(tm, 0, 3, 1));
    CHECK_FALSE(set_tilemap_logic(tm, -1, 0, 1));
    CHECK_FALSE(set_tilemap_logic(tm, 0, 0, -1));
    CHECK_FALSE(set_tilemap_logic(tm, 0, 0, 65536));
    CHECK(tm.logic.empty());
    // The first non-zero write creates the layer (a whole-array change), then edits are explained one by one.
    REQUIRE(set_tilemap_logic(tm, 2, 1, 5));
    REQUIRE(tm.logic.size() == 12);
    CHECK(tilemap_logic_at(tm, size, 2, 1) == 5);
    CHECK(tilemap_logic_at(tm, size, 0, 0) == 0);
    const TilemapStamp s0 = tilemap_logic_stamp(tm);
    CHECK(s0.arrayId == tm.logic.id());
    CHECK(s0.count == 12);
    CHECK(tilemap_logic_stamp(tm) == s0);
    const std::uint32_t v0 = tilemap_logic_version(tm);
    std::span<const TileEdit> edits;
    CHECK(tilemap_logic_edits_since(tm, s0, edits));
    CHECK(edits.empty());

    CHECK(set_tilemap_logic(tm, 0, 0, 65535));
    CHECK(set_tilemap_logic(tm, 2, 1, 7));
    CHECK(set_tilemap_logic(tm, 2, 1, 7));  // already there: nothing
    CHECK(tilemap_logic_version(tm) == v0 + 2);
    CHECK_FALSE(tilemap_logic_stamp(tm) == s0);
    REQUIRE(tilemap_logic_edits_since(tm, s0, edits));
    REQUIRE(edits.size() == 2);
    CHECK(edits[0].cell == 0);
    CHECK(edits[0].oldIndex == 0);
    CHECK(edits[0].newIndex == 65535);
    CHECK(edits[1].cell == 1 * 4 + 2);
    CHECK(edits[1].oldIndex == 5);
    CHECK(edits[1].newIndex == 7);
    CHECK(edits[1].version == tm.logic.version());
    // The tile edit log is a different list: tiles are untouched.
    CHECK(tm.edits.empty());
    const std::uint64_t tileVersion = tilemap_stamp(tm).version;
    REQUIRE(set_tilemap_tile(tm, 1, 1, 3));
    CHECK(tilemap_stamp(tm).version == tileVersion + 1);
    REQUIRE(tilemap_logic_edits_since(tm, s0, edits));
    CHECK(edits.size() == 2);
    // Logic edits do not enter the tile log.
    std::span<const TileEdit> tileEdits;
    const TilemapStamp t0 = tilemap_stamp(tm);
    CHECK(set_tilemap_logic(tm, 3, 2, 1));
    CHECK(tilemap_edits_since(tm, t0, tileEdits));
    CHECK(tileEdits.empty());
}

TEST_CASE("tilemap logic: a whole-array write means everything changed") {
    Tilemap tm;
    set_tilemap_grid(tm, 3, 3, std::vector<int>(9, 0));
    REQUIRE(set_tilemap_logic(tm, 1, 1, 2));
    const TilemapStamp s = tilemap_logic_stamp(tm);
    std::span<const TileEdit> edits;
    REQUIRE(tilemap_logic_edits_since(tm, s, edits));
    std::vector<std::int32_t> all(9, 1);
    tm.logic.assign(all.data(), all.size());  // what load and set_component do
    CHECK_FALSE(tilemap_logic_edits_since(tm, s, edits));
    CHECK(edits.empty());
    // A write through the array's own call between two edits breaks the chain too.
    const TilemapStamp s1 = tilemap_logic_stamp(tm);
    REQUIRE(set_tilemap_logic(tm, 0, 0, 9));
    tm.logic.set(4, 8);
    REQUIRE(set_tilemap_logic(tm, 2, 2, 9));
    CHECK_FALSE(tilemap_logic_edits_since(tm, s1, edits));
    // A copy is another array: a stamp of the original explains nothing about it and its log starts empty.
    Tilemap copy = tm;
    CHECK(copy.logicEdits.empty());
    CHECK_FALSE(tilemap_logic_stamp(copy) == s1);
    CHECK_FALSE(tilemap_logic_edits_since(copy, s1, edits));
    // A size change of the map is a different stamp.
    const TilemapStamp s2 = tilemap_logic_stamp(tm);
    tm.width = 9;
    CHECK_FALSE(tilemap_logic_edits_since(tm, s2, edits));
}

TEST_CASE("tilemap logic: the edit list drops its oldest half when full, and then says false") {
    Tilemap tm;
    set_tilemap_grid(tm, 100, 100, std::vector<int>(10000, -1));
    REQUIRE(set_tilemap_logic(tm, 0, 0, 1));
    const TilemapStamp first = tilemap_logic_stamp(tm);
    for (int i = 1; i < 5000; ++i) REQUIRE(set_tilemap_logic(tm, i % 100, i / 100, 1 + (i % 7)));
    std::span<const TileEdit> edits;
    CHECK_FALSE(tilemap_logic_edits_since(tm, first, edits));  // far more than the list holds
    CHECK(tm.logicEdits.size() <= 4096);
    const TilemapStamp recent = tilemap_logic_stamp(tm);
    REQUIRE(set_tilemap_logic(tm, 50, 49, 60000));
    REQUIRE(tilemap_logic_edits_since(tm, recent, edits));
    CHECK(edits.size() == 1);
}

TEST_CASE("tilemap logic: set_tilemap_grid keeps a non-empty logic layer the size of the tiles") {
    Tilemap tm;
    set_tilemap_grid(tm, 3, 2, std::vector<int>(6, 0));
    // No logic layer: it stays none.
    set_tilemap_grid(tm, 4, 4, std::vector<int>(16, 0));
    CHECK(tm.logic.empty());
    REQUIRE(set_tilemap_logic(tm, 0, 0, 1));
    REQUIRE(set_tilemap_logic(tm, 3, 0, 2));
    REQUIRE(set_tilemap_logic(tm, 1, 3, 3));
    REQUIRE(set_tilemap_logic(tm, 3, 3, 4));
    // Grow: the cells keep their column and row, the new ones are 0.
    set_tilemap_grid(tm, 5, 5, std::vector<int>(25, -1));
    REQUIRE(tm.logic.size() == 25);
    const TilemapSize size = tilemap_size(tm);
    CHECK(tilemap_logic_at(tm, size, 0, 0) == 1);
    CHECK(tilemap_logic_at(tm, size, 3, 0) == 2);
    CHECK(tilemap_logic_at(tm, size, 1, 3) == 3);
    CHECK(tilemap_logic_at(tm, size, 3, 3) == 4);
    CHECK(tilemap_logic_at(tm, size, 4, 4) == 0);
    CHECK(tilemap_logic_at(tm, size, 4, 0) == 0);
    CHECK(check_tilemap(tm).empty());
    // Shrink: what falls outside is gone.
    set_tilemap_grid(tm, 2, 2, std::vector<int>(4, -1));
    REQUIRE(tm.logic.size() == 4);
    CHECK(tilemap_logic_at(tm, tilemap_size(tm), 0, 0) == 1);
    CHECK(tilemap_logic_at(tm, tilemap_size(tm), 1, 1) == 0);
    CHECK(check_tilemap(tm).empty());
    // The resize is a whole-array change: an older stamp is answered with false.
    set_tilemap_grid(tm, 0, 0, {});
    CHECK(tm.logic.empty());
}

TEST_CASE("tilemap logic: check_tilemap reports its size, its values and the three json fields") {
    Tilemap tm = map_with(3, 2, "[0,0,0, 0,0,0]");
    CHECK(check_tilemap(tm).empty());
    std::vector<std::int32_t> logic = {0, 1, 2, 3, 4, 5};
    tm.logic.assign(logic.data(), logic.size());
    CHECK(check_tilemap(tm).empty());
    logic.push_back(1);
    tm.logic.assign(logic.data(), logic.size());
    {
        const auto issues = check_tilemap(tm);
        const TilemapIssue* i = find_issue(issues, "/logic", "7 entries");
        REQUIRE(i);
        CHECK(i->error);
        CHECK_FALSE(i->hint.empty());
    }
    logic = {0, 1, 70000, -3, 4, 5};
    tm.logic.assign(logic.data(), logic.size());
    {
        const auto issues = check_tilemap(tm);
        CHECK(find_issue(issues, "/logic/2", "70000"));
        CHECK(find_issue(issues, "/logic/3", "-3"));
    }
    // A logic layer with no tiles at all.
    Tilemap empty;
    empty.logic.assign(logic.data(), logic.size());
    CHECK(find_issue(check_tilemap(empty), "/logic", "6 entries"));

    tm = map_with(3, 2, "[0,0,0, 0,0,0]");
    tm.rules = Json::parse(R"({"rules":[{"name":"a","pattern":["* * *","* wal *","* * *"],"tiles":[1]}]})");
    tm.tileAnimations = Json::parse(R"([{"tile":1}])");
    tm.tileShapes = Json::parse(R"([{"tile":1,"shapes":[{"rect":[0,0,32,4]}]}])");
    const auto issues = check_tilemap(tm);
    CHECK(find_issue(issues, "/rules/rules/0/pattern/1", "wal"));
    CHECK(find_issue(issues, "/tileAnimations/0/frames"));
    const TilemapIssue* w = find_issue(issues, "/tileShapes/0/shapes/0", "outside");
    REQUIRE(w);
    CHECK_FALSE(w->error);
}

TEST_CASE("tilemap logic: the rows form is flattened at load, saved flat, and every new field round-trips") {
    World w;
    Json scene = Json::parse(R"({
      "format": "factoria.scene/1",
      "entities": [
        { "id": "map", "components": { "Tilemap": {
            "tileSize": [16, 16], "tiles": [[0, 1, 2], [3, 4, 5]], "logic": [[0, 1, 2], [3, 0, 65535]],
            "rules": {"values": {"wall": 2}, "seed": 4, "rules": [{"name": "r", "pattern": ["* wall *", "* * *", "* * *"], "tiles": [7]}]},
            "tileAnimations": [{"tile": 1, "frames": [{"tile": 1, "ms": 100}, {"tile": 2, "ms": 50}]}],
            "tileShapes": [{"tile": 3, "shapes": [{"rect": [0, 8, 16, 8]}]}] } } }
      ] })");
    LoadReport r = load_scene(w, scene, "logic.scene.json");
    for (const auto& m : r.messages) MESSAGE(m.to_string());
    CHECK(r.messages.empty());
    const Tilemap* tm = w.get<Tilemap>(w.find_by_id("map"));
    REQUIRE(tm);
    CHECK(tm->width == 3);
    CHECK(tm->height == 2);
    REQUIRE(tm->logic.size() == 6);
    CHECK(tilemap_logic_at(*tm, tilemap_size(*tm), 2, 1) == 65535);
    CHECK(tilemap_logic_at(*tm, tilemap_size(*tm), 1, 0) == 1);
    CHECK(tm->rules["rules"][0]["name"] == "r");
    CHECK(tm->tileAnimations.size() == 1);
    CHECK(tm->tileShapes.size() == 1);

    const Json saved = save_scene(w);
    const Json& fields = saved["entities"][0]["components"]["Tilemap"];
    REQUIRE(fields.contains("logic"));
    CHECK(fields["logic"].is_array());
    CHECK(fields["logic"].size() == 6);
    CHECK(fields["logic"][0].is_number());  // flat
    CHECK(fields.contains("rules"));
    CHECK(fields.contains("tileAnimations"));
    CHECK(fields.contains("tileShapes"));

    World w2;
    LoadReport r2 = load_scene(w2, saved, "again.scene.json");
    CHECK(r2.messages.empty());
    const Tilemap* tm2 = w2.get<Tilemap>(w2.find_by_id("map"));
    REQUIRE(tm2);
    CHECK(tm2->logic == tm->logic);
    CHECK(tm2->rules == tm->rules);
    CHECK(tm2->tileAnimations == tm->tileAnimations);
    CHECK(tm2->tileShapes == tm->tileShapes);
    // The defaults are not written.
    World w3;
    w3.add<Tilemap>(w3.create("empty", "empty"));
    const Json plain = save_scene(w3);
    const Json& pf = plain["entities"][0]["components"]["Tilemap"];
    CHECK_FALSE(pf.contains("logic"));
    CHECK_FALSE(pf.contains("rules"));
    CHECK_FALSE(pf.contains("tileAnimations"));
    CHECK_FALSE(pf.contains("tileShapes"));
}

TEST_CASE("tilemap logic: wrong logic in a file is reported with its pointer") {
    auto load = [](const char* tilemapJson) {
        World w;
        Json scene = Json::parse(
            std::string(R"({"format":"factoria.scene/1","entities":[{"id":"map","components":{"Tilemap":)") +
            tilemapJson + "}}]}");
        return load_scene(w, scene, "bad.scene.json");
    };
    auto has = [](const LoadReport& r, const std::string& pointer, const std::string& needle = "") {
        for (const auto& m : r.messages)
            if (m.pointer.find(pointer) != std::string::npos && m.message.find(needle) != std::string::npos)
                return true;
        return false;
    };
    // A ragged logic rows form.
    LoadReport ragged = load(R"({"tileSize":[16,16],"tiles":[[0,1,2],[3,4,5]],"logic":[[0,1,2],[3,4]]})");
    CHECK(has(ragged, "/components/Tilemap/logic/1"));
    // Rows that do not match the tiles' height.
    LoadReport tall = load(R"({"tileSize":[16,16],"tiles":[[0,1,2],[3,4,5]],"logic":[[0,1,2],[3,4,5],[0,0,0]]})");
    CHECK(has(tall, "/components/Tilemap/logic", "3 rows"));
    // Not a number in a row.
    LoadReport text = load(R"({"tileSize":[16,16],"tiles":[[0,1],[3,4]],"logic":[[0,"w"],[0,0]]})");
    CHECK(has(text, "/components/Tilemap/logic/0/1"));
    // A flat logic of the wrong size is reported by check_tilemap.
    LoadReport size = load(R"({"tileSize":[16,16],"width":2,"height":2,"tiles":[0,1,2,3],"logic":[1,2,3]})");
    CHECK(has(size, "/components/Tilemap/logic", "3 entries"));
    // A rules error shows with the scene pointer.
    LoadReport rules = load(R"({"tileSize":[16,16],"rules":{"rules":[{"name":"a","tiles":[1]}]}})");
    CHECK(has(rules, "/components/Tilemap/rules/rules/0/pattern"));
    // A logic rows form next to a tiles rows form with a bad tile does not lose the logic report.
    LoadReport both = load(R"({"tileSize":[16,16],"tiles":[[0,1],[3,"x"]],"logic":[[0,1],[2,3]]})");
    CHECK(has(both, "/components/Tilemap/tiles/1/1"));
    // And good tiles stay when only the logic is wrong.
    World w;
    Json scene = Json::parse(
        R"({"format":"factoria.scene/1","entities":[{"id":"map","components":{"Tilemap":{"tileSize":[16,16],"tiles":[[0,1],[3,4]],"logic":[[0],[1,2]]}}}]})");
    load_scene(w, scene, "x.scene.json");
    const Tilemap* tm = w.get<Tilemap>(w.find_by_id("map"));
    REQUIRE(tm);
    CHECK(tm->tiles.size() == 4);
    CHECK(tm->logic.empty());
}

TEST_CASE("a Tilemap whose size is far beyond its tiles is not written or flattened without a check") {
    Tilemap tm = map_with(100000, 100000, "[0, 1]");
    CHECK_FALSE(tilemap_cells_ok(tm));
    CHECK(tilemap_cell_count(tilemap_size(tm)) == 10000000000ull);
    CHECK_FALSE(set_tilemap_tile(tm, 50000, 50000, 2));  // would resize `tiles` to 5 * 10^9
    CHECK_FALSE(set_tilemap_logic(tm, 5, 5, 2));
    CHECK(tm.tiles.size() == 2);
    CHECK(tilemap_cells_ok(map_with(4, 4, "[0]")));
    // rows with a width so large that rows * width would overflow a signed 64-bit product are refused, not undefined
    Json fields = Json::parse(R"({"width": 9223372036854775807, "tiles": [[0, 1]], "logic": [[0, 1]]})");
    CHECK_FALSE(flatten_tilemap_logic_rows(fields).empty());
    CHECK_FALSE(flatten_tilemap_rows(fields).empty());
}
