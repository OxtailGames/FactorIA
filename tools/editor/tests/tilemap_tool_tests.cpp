// The Tilemap tool's pure parts (tilemap_tool.cpp, tilemap_ui.h): the cells of a brush, a line, a rectangle and a flood fill, the stamp
// transforms, the picking of a cell (orthogonal and isometric), the ONE command a stroke becomes, what the picker reads, and (with a
// headless Engine) that such a command is one undo step and that update_tile_rules dresses the output layers in the same frame. No
// window, no renderer.
#include <algorithm>
#include <filesystem>
#include <fstream>
#include <set>

#include "doctest.h"
#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/scene/tilemap.h"
#include "tilemap_ui.h"
#include "undo_inverse.h"

using namespace fa;
using namespace fa::editor;
namespace stdfs = std::filesystem;

namespace {

std::set<std::pair<int, int>> as_set(const std::vector<CellPos>& cells) {
    std::set<std::pair<int, int>> s;
    for (const CellPos& c : cells) s.insert({c.col, c.row});
    return s;
}

Tilemap make_map(int w, int h, TilemapProjection p = TilemapProjection::Orthogonal) {
    Tilemap tm;
    tm.tileSize = {16.0f, 16.0f};
    tm.width = w;
    tm.height = h;
    tm.projection = p;
    tm.tiles.resize(std::size_t(w) * std::size_t(h), -1);
    return tm;
}

TilemapStroke stroke_of(TilemapMode mode) {
    TilemapStroke s;
    s.active = true;
    s.entity = "map";
    s.mode = mode;
    s.value = 7;
    s.mapWidth = 8;
    s.mapHeight = 6;
    return s;
}

}  // namespace

TEST_CASE("tilemap tool: a brush is a size x size square or its ellipse, clipped to the map") {
    CHECK(tilemap_brush_cells(3, 2, 1, false, 8, 6).size() == 1);
    CHECK(as_set(tilemap_brush_cells(3, 2, 3, false, 8, 6)).size() == 9);
    // clipped at the corner of the map
    const auto corner = as_set(tilemap_brush_cells(0, 0, 3, false, 8, 6));
    CHECK(corner == std::set<std::pair<int, int>>{{0, 0}, {1, 0}, {0, 1}, {1, 1}});
    // a round brush of 3 drops the four corners (a plus), of 2 stays a square
    CHECK(as_set(tilemap_brush_cells(4, 3, 3, true, 8, 6)) ==
          std::set<std::pair<int, int>>{{4, 2}, {3, 3}, {4, 3}, {5, 3}, {4, 4}});
    CHECK(tilemap_brush_cells(4, 3, 2, true, 8, 6).size() == 4);
    CHECK(tilemap_brush_cells(4, 3, 16, true, 0, 0).size() < 256);
    CHECK(tilemap_brush_cells(4, 3, 99, false, 0, 0).size() == 256);  // the size is clamped to 16
    CHECK(tilemap_brush_cells(-5, -5, 1, false, 8, 6).empty());       // outside the map
}

TEST_CASE("tilemap tool: a line is Bresenham with both ends, in any direction") {
    const auto l = tilemap_line_cells({0, 0}, {6, 2}, 8, 6);
    REQUIRE(l.size() == 7);
    CHECK(l.front() == CellPos{0, 0});
    CHECK(l.back() == CellPos{6, 2});
    CHECK(as_set(l) == std::set<std::pair<int, int>>{{0, 0}, {1, 0}, {2, 1}, {3, 1}, {4, 1}, {5, 2}, {6, 2}});
    const auto back = tilemap_line_cells({6, 2}, {0, 0}, 8, 6);  // reversed: as many cells, from the other end
    CHECK(back.size() == 7);
    CHECK(back.front() == CellPos{6, 2});
    CHECK(back.back() == CellPos{0, 0});
    CHECK(tilemap_line_cells({2, 2}, {2, 2}, 8, 6).size() == 1);
    CHECK(tilemap_line_cells({0, 3}, {7, 3}, 8, 6).size() == 8);
    CHECK(as_set(tilemap_line_cells({-2, 0}, {2, 0}, 8, 6)) ==
          std::set<std::pair<int, int>>{{0, 0}, {1, 0}, {2, 0}});  // clipped
    CHECK(tilemap_line_cells({0, 0}, {5, 5}, 8, 6).size() == 6);   // diagonal
}

TEST_CASE("tilemap tool: a rectangle is filled or only its border, corners in any order, clipped") {
    CHECK(tilemap_rect_cells({1, 1}, {3, 2}, true, 8, 6).size() == 6);
    const auto border = as_set(tilemap_rect_cells({4, 4}, {1, 1}, false, 8, 6));
    CHECK(border.size() == 12);  // 4 x 4 -> 16 - 4 inside
    CHECK(border.count({2, 2}) == 0);
    CHECK(border.count({1, 1}) == 1);
    CHECK(border.count({4, 4}) == 1);
    CHECK(tilemap_rect_cells({2, 2}, {2, 2}, false, 8, 6).size() == 1);
    CHECK(tilemap_rect_cells({2, 1}, {2, 4}, false, 8, 6).size() == 4);  // a line is its own border
    // clipped: only the part inside the map
    CHECK(as_set(tilemap_rect_cells({-3, -3}, {1, 1}, true, 8, 6)).size() == 4);
    CHECK(tilemap_rect_cells({-9, -9}, {-3, -3}, true, 8, 6).empty());
    int c = 0, r = 0, w = 0, h = 0;
    REQUIRE(tilemap_rect_clip({6, 5}, {10, 9}, 8, 6, c, r, w, h));
    CHECK((c == 6 && r == 5 && w == 2 && h == 1));
    CHECK_FALSE(tilemap_rect_clip({20, 20}, {30, 30}, 8, 6, c, r, w, h));
}

TEST_CASE("tilemap tool: a flood region follows edges, or corners with diagonals, and stops at its cap") {
    // 5 x 3 map; a wall of 9s splits it, with one diagonal gap
    //  0 0 9 0 0
    //  0 9 0 0 0
    //  9 0 0 0 0
    const int g[3][5] = {{0, 0, 9, 0, 0}, {0, 9, 0, 0, 0}, {9, 0, 0, 0, 0}};
    auto at = [&](int c, int r) { return g[r][c]; };
    bool truncated = true;
    const auto four = tilemap_flood_cells(5, 3, at, {0, 0}, false, 1000, truncated);
    CHECK_FALSE(truncated);
    CHECK(as_set(four) == std::set<std::pair<int, int>>{{0, 0}, {1, 0}, {0, 1}});
    CHECK(tilemap_flood_cells(5, 3, at, {0, 0}, true, 1000, truncated).size() ==
          12);  // corner steps pass the diagonal wall
    CHECK(tilemap_flood_cells(5, 3, at, {3, 0}, false, 1000, truncated).size() == 9);
    CHECK(tilemap_flood_cells(5, 3, at, {2, 1}, true, 1000, truncated).size() == 12);  // every cell that is not a 9
    const auto capped = tilemap_flood_cells(5, 3, at, {3, 0}, false, 4, truncated);
    CHECK(truncated);
    CHECK(capped.size() == 4);
    CHECK(tilemap_flood_cells(5, 3, at, {9, 9}, false, 1000, truncated).empty());
}

TEST_CASE("tilemap tool: a stamp turns clockwise then mirrors, the flip bits of its tiles go along, -1 stays -1") {
    TileBlock b;
    b.w = 2;
    b.h = 1;
    b.tiles = {7, -1};
    const TileBlock same = tilemap_stamp_preview(b, 0, false, false);
    CHECK(same.tiles == b.tiles);
    const TileBlock turned = tilemap_stamp_preview(b, 1, false, false);  // 2 x 1 -> 1 x 2
    CHECK(turned.w == 1);
    CHECK(turned.h == 2);
    REQUIRE(turned.tiles.size() == 2);
    CHECK(tile_index(turned.tiles[0]) == 7);
    CHECK(turned.tiles[1] == -1);
    CHECK(tile_flags(turned.tiles[0]) == tile_flags(transform_tile_value(7, false, false, 90)));
    const TileBlock mirrored = tilemap_stamp_preview(b, 0, true, false);
    CHECK(mirrored.tiles[0] == -1);
    CHECK(tile_index(mirrored.tiles[1]) == 7);
    CHECK((mirrored.tiles[1] & kTileFlipX) != 0);
    // four quarter turns are the identity, also for a logic block (the values never change)
    CHECK(tilemap_stamp_preview(b, 4, false, false).tiles == b.tiles);
    TileBlock logic;
    logic.w = 2;
    logic.h = 1;
    logic.tiles = {3, 0};
    CHECK(tilemap_stamp_preview(logic, 1, true, false, true).tiles == std::vector<int>{3, 0});
    // the origin centres a block on the cell
    CHECK(tilemap_stamp_origin({5, 5}, 3, 3) == CellPos{4, 4});
    CHECK(tilemap_stamp_origin({5, 5}, 1, 1) == CellPos{5, 5});
    // R, X and Y on the current tile
    CHECK((tilemap_tile_flipped_x(4) & kTileFlipX) != 0);
    CHECK(tilemap_tile_flipped_x(tilemap_tile_flipped_x(4)) == 4);
    CHECK((tilemap_tile_flipped_y(4) & kTileFlipY) != 0);
    int v = 4;
    for (int i = 0; i < 4; ++i) v = tilemap_tile_turned(v);
    CHECK(v == 4);
    CHECK(tile_index(tilemap_tile_turned(4)) == 4);
}

TEST_CASE("tilemap tool: the texture corners of a flipped tile follow transpose, then X, then Y") {
    Vec2 uv[4];
    tilemap_tile_quad_uv(3, {0.25f, 0.5f}, {0.5f, 0.75f}, uv);
    CHECK((uv[0].x == 0.25f && uv[0].y == 0.5f));
    CHECK((uv[2].x == 0.5f && uv[2].y == 0.75f));
    tilemap_tile_quad_uv(3 | kTileFlipX, {0.25f, 0.5f}, {0.5f, 0.75f}, uv);
    CHECK((uv[0].x == 0.5f && uv[1].x == 0.25f));  // mirrored in x
    tilemap_tile_quad_uv(3 | kTileFlipY, {0.25f, 0.5f}, {0.5f, 0.75f}, uv);
    CHECK((uv[0].y == 0.75f && uv[3].y == 0.5f));  // mirrored in y
    tilemap_tile_quad_uv(3 | kTileTranspose, {0.25f, 0.5f}, {0.5f, 0.75f}, uv);
    CHECK((uv[1].x == 0.25f && uv[1].y == 0.75f));  // the top-right shows the source's bottom-left
}

TEST_CASE(
    "tilemap tool: picking a cell from the world works in orthogonal and isometric maps and under a moved entity") {
    for (TilemapProjection p : {TilemapProjection::Orthogonal, TilemapProjection::Isometric}) {
        Tilemap tm = make_map(6, 5, p);
        tm.groundHeight = p == TilemapProjection::Isometric ? 8.0f : 0.0f;
        const Mat4 m = Mat4::translate({100.0f, -40.0f, 2.0f});
        for (int row = 0; row < 5; ++row)
            for (int col = 0; col < 6; ++col) {
                const Vec2 c = tilemap_cell_center(tm, col, row);
                int pc = -99, pr = -99;
                REQUIRE(tilemap_cell_at_world(tm, m, Vec2{c.x + 100.0f, c.y - 40.0f}, 2.0f, pc, pr));
                CHECK((pc == col && pr == row));
                Vec2 corners[4];
                tilemap_cell_corners(tm, col, row, corners);
                // a point a little inside each corner is in the same cell
                for (const Vec2& k : corners) {
                    const Vec2 q{c.x + (k.x - c.x) * 0.9f + 100.0f, c.y + (k.y - c.y) * 0.9f - 40.0f};
                    REQUIRE(tilemap_cell_at_world(tm, m, q, 2.0f, pc, pr));
                    CHECK((pc == col && pr == row));
                }
            }
    }
    Tilemap bad = make_map(2, 2);
    bad.tileSize = {0.0f, 0.0f};
    int c = 0, r = 0;
    CHECK_FALSE(tilemap_cell_at_world(bad, Mat4::identity(), Vec2{1, 1}, 0.0f, c, r));
    // the isometric corners are a diamond: top, right, bottom, left of the cell centre
    Tilemap iso = make_map(3, 3, TilemapProjection::Isometric);
    iso.groundHeight = 8.0f;
    Vec2 k[4];
    tilemap_cell_corners(iso, 1, 1, k);
    const Vec2 mid = tilemap_cell_center(iso, 1, 1);
    CHECK(k[0].x == mid.x);
    CHECK(k[0].y > mid.y);
    CHECK(k[1].x > mid.x);
    CHECK(k[1].y == mid.y);
}

TEST_CASE("tilemap tool: the picker reads the tile with its flips and the logic value, and nothing outside the map") {
    Tilemap tm = make_map(4, 3);
    REQUIRE(set_tilemap_tile(tm, 2, 1, 5 | kTileFlipX | kTileTranspose));
    tm.logic.resize(12, 0);
    tm.logic[std::size_t(1) * 4 + 2] = 3;
    const std::optional<int> t = tilemap_pick_value(tm, false, {2, 1});
    REQUIRE(t.has_value());
    CHECK(tile_index(*t) == 5);
    CHECK((*t & kTileFlipX) != 0);
    CHECK((*t & kTileFlipY) == 0);
    CHECK((*t & kTileTranspose) != 0);
    CHECK(*tilemap_pick_value(tm, false, {0, 0}) == -1);  // empty
    CHECK(*tilemap_pick_value(tm, true, {2, 1}) == 3);
    CHECK(*tilemap_pick_value(tm, true, {0, 0}) == 0);
    CHECK_FALSE(tilemap_pick_value(tm, false, {4, 0}).has_value());
    CHECK_FALSE(tilemap_pick_value(tm, true, {0, -1}).has_value());
}

TEST_CASE("tilemap tool: the logic names come from rules.values, only whole numbers 1..65535") {
    const Json rules = Json::parse(R"({"values":{"wall":2,"ground":1,"bad":-1,"huge":70000,"frac":1.5,"txt":"x"}})");
    const auto names = tilemap_logic_names(rules);
    REQUIRE(names.size() == 2);
    CHECK(names[0] == std::make_pair(1, std::string("ground")));
    CHECK(names[1] == std::make_pair(2, std::string("wall")));
    CHECK(tilemap_logic_name(rules, 2) == "wall");
    CHECK(tilemap_logic_name(rules, 9).empty());
    CHECK(tilemap_logic_names(Json()).empty());
    CHECK(tilemap_logic_names(Json::object()).empty());
}

TEST_CASE("tilemap tool: the layers of a map are the Tilemap siblings (and the parent) by draw order") {
    World w;
    const Entity group = w.create("Level");
    const Entity a = w.create("Front"), b = w.create("Back"), c = w.create("Sign");
    for (Entity e : {a, b, c}) w.set_parent(e, group);
    w.add<Tilemap>(a).layer = 5;
    w.add<Tilemap>(b).layer = 1;  // c has no Tilemap
    auto ids = [&](Entity sel) {
        std::vector<std::string> out;
        for (Entity e : tilemap_layer_entities(w, sel)) out.push_back(w.info(e).name);
        return out;
    };
    CHECK(ids(a) == std::vector<std::string>{"Back", "Front"});
    CHECK(ids(b) == ids(a));
    CHECK(ids(group).empty());  // not a Tilemap itself
    w.add<Tilemap>(group).layer = 3;
    CHECK(ids(a) == std::vector<std::string>{"Back", "Level", "Front"});
    CHECK(ids(c).empty());
}

TEST_CASE("tilemap tool: a brush stroke collects each cell once, along the line between mouse positions") {
    TilemapStroke s = stroke_of(TilemapMode::Brush);
    s.size = 1;
    s.start = s.end = {0, 0};
    CHECK(tilemap_stroke_extend(s, {0, 0}, {0, 0}) == 1);
    CHECK(tilemap_stroke_extend(s, {0, 0}, {4, 0}) == 4);  // a fast move leaves no gaps; (0,0) is not repeated
    CHECK(tilemap_stroke_extend(s, {4, 0}, {0, 0}) == 0);  // back over the same cells adds nothing
    CHECK(s.cells.size() == 5);
    s.size = 3;
    const std::size_t before = s.cells.size();
    tilemap_stroke_extend(s, {2, 3}, {2, 3});
    CHECK(s.cells.size() > before);
}

TEST_CASE("tilemap tool: a mouse that jumps far outside the map collects only the part of the line that reaches it") {
    TilemapStroke s = stroke_of(TilemapMode::Brush);  // an 8 x 6 map
    s.size = 1;
    // a line from far left of the map to a cell inside it: the walk is about a million steps, the stroke holds the cells of the map
    CHECK(tilemap_stroke_extend(s, {-1'000'000, 2}, {3, 2}) == 4);  // columns 0..3 of row 2
    CHECK(s.cells.size() == 4);
    // a line that never comes near the map adds nothing
    CHECK(tilemap_stroke_extend(s, {-900'000, 900'000}, {900'000, 900'000}) == 0);
    // the brush footprint of a step just outside the map still reaches in
    s.size = 5;
    const std::size_t before = s.cells.size();
    tilemap_stroke_extend(s, {-2, 2}, {-2, 2});
    CHECK(s.cells.size() > before);
    CHECK(kTilemapMaxStrokeCells == kMaxTileEditCells);
}

TEST_CASE("tilemap tool: every kind of stroke becomes exactly one command with the right arguments") {
    {  // brush: set_tiles in the order drawn
        TilemapStroke s = stroke_of(TilemapMode::Brush);
        tilemap_stroke_extend(s, {1, 1}, {3, 1});
        const auto call = tilemap_stroke_call(s);
        REQUIRE(call.has_value());
        CHECK(call->command == "tilemap.set_tiles");
        CHECK(call->args["id"] == "map");
        CHECK_FALSE(call->args.contains("layer"));
        REQUIRE(call->args["cells"].size() == 3);
        CHECK(call->args["cells"][0] == Json::parse(R"({"col":1,"row":1,"tile":7})"));
        CHECK(call->args["cells"][2]["col"] == 3);
        s.invert = true;  // Ctrl: the brush erases
        CHECK(tilemap_stroke_call(s)->args["cells"][0]["tile"] == -1);
        s.logic = true;  // on the logic layer an empty cell is 0
        const auto lc = tilemap_stroke_call(s);
        CHECK(lc->args["layer"] == "logic");
        CHECK(lc->args["cells"][0]["tile"] == 0);
    }
    {  // eraser (and Ctrl paints)
        TilemapStroke s = stroke_of(TilemapMode::Eraser);
        tilemap_stroke_extend(s, {2, 2}, {2, 2});
        CHECK(tilemap_stroke_call(s)->args["cells"][0]["tile"] == -1);
        s.invert = true;
        CHECK(tilemap_stroke_call(s)->args["cells"][0]["tile"] == 7);
    }
    {  // line: the cells of the Bresenham line, clipped
        TilemapStroke s = stroke_of(TilemapMode::Line);
        s.start = {0, 0};
        s.end = {4, 2};
        const auto call = tilemap_stroke_call(s);
        CHECK(call->command == "tilemap.set_tiles");
        CHECK(call->args["cells"].size() == 5);
    }
    {  // rectangle: filled is one fill rect (clipped), an outline is set_tiles
        TilemapStroke s = stroke_of(TilemapMode::Rect);
        s.start = {6, 4};
        s.end = {9, 8};
        s.filled = true;
        auto call = tilemap_stroke_call(s);
        CHECK(call->command == "tilemap.fill");
        CHECK(call->args["value"] == 7);
        CHECK(call->args["rect"] == Json::parse(R"({"col":6,"row":4,"w":2,"h":2})"));
        s.filled = false;
        call = tilemap_stroke_call(s);
        CHECK(call->command == "tilemap.set_tiles");
        CHECK(call->args["cells"].size() ==
              3);  // the right and bottom borders lie outside the map: only what is inside is written
        s.start = s.end = {-4, -4};
        CHECK_FALSE(tilemap_stroke_call(s).has_value());  // nothing inside the map
    }
    {  // flood fill
        TilemapStroke s = stroke_of(TilemapMode::Fill);
        s.start = {2, 3};
        auto call = tilemap_stroke_call(s);
        CHECK(call->command == "tilemap.fill");
        CHECK(call->args["flood"] == Json::parse(R"({"col":2,"row":3})"));
        CHECK(call->args["value"] == 7);
        s.diagonal = true;
        CHECK(tilemap_stroke_call(s)->args["flood"]["diagonal"] == true);
        s.start = {40, 0};
        CHECK_FALSE(tilemap_stroke_call(s).has_value());
    }
    {  // stamp: the block as copied plus the transforms, the origin centres it (a 2 x 1 block turned is 1 x 2)
        TilemapStroke s = stroke_of(TilemapMode::Stamp);
        s.stamp = TileBlock{2, 1, {3, -1}};
        s.end = {4, 3};
        s.rotate = 90;
        s.flipX = true;
        const auto call = tilemap_stroke_call(s);
        CHECK(call->command == "tilemap.stamp");
        CHECK(call->args["block"] == Json::parse(R"({"w":2,"h":1,"tiles":[3,-1]})"));
        CHECK(call->args["rotate"] == 90);
        CHECK(call->args["flipX"] == true);
        CHECK_FALSE(call->args.contains("flipY"));
        CHECK(call->args["col"] == 4);  // 1 wide after the turn: 4 - 0
        CHECK(call->args["row"] == 2);  // 2 high after the turn: 3 - 1
        s.stamp = TileBlock{};
        CHECK_FALSE(tilemap_stroke_call(s).has_value());
    }
    {  // terrain
        TilemapStroke s = stroke_of(TilemapMode::Terrain);
        tilemap_stroke_extend(s, {1, 1}, {2, 1});
        CHECK_FALSE(tilemap_stroke_call(s).has_value());  // no terrain name yet
        s.terrain = "water";
        auto call = tilemap_stroke_call(s);
        CHECK(call->command == "tilemap.paint_terrain");
        CHECK(call->args["terrain"] == "water");
        CHECK(call->args["cells"] == Json::parse("[[1,1],[2,1]]"));
        CHECK_FALSE(call->args.contains("erase"));
        s.invert = true;
        CHECK(tilemap_stroke_call(s)->args["erase"] == true);
    }
    CHECK_FALSE(tilemap_stroke_call(stroke_of(TilemapMode::Picker)).has_value());  // picking writes nothing
    CHECK_FALSE(tilemap_stroke_call(stroke_of(TilemapMode::Select)).has_value());  // copying writes nothing
}

TEST_CASE("tilemap tool: the rules warning line says the counts and the first problem") {
    CHECK(tilemap_rules_warning(Json::parse(R"({"ok":true,"errors":0,"warnings":0,"issues":[]})")).empty());
    CHECK(
        tilemap_rules_warning(Json::parse(
            R"({"errors":1,"warnings":2,"issues":[{"severity":"error","pointer":"/rules/rules/0/target","message":"no such layer"}]})")) ==
        "Rules: 1 error, 2 warnings. /rules/rules/0/target: no such layer");
    CHECK(tilemap_rules_warning(Json::parse(R"({"errors":0,"warnings":1,"issues":[{"message":"never matches"}]})")) ==
          "Rules: 1 warning. never matches");
    CHECK(tilemap_rules_warning(Json::parse(R"({"errors":2,"warnings":0,"issues":[]})")) == "Rules: 2 errors.");
    CHECK(tilemap_rules_warning(Json()) == "Rules: the check could not run.");
    CHECK(tilemap_rules_warning(Json::object()) == "Rules: the check could not run.");
}

TEST_CASE("tilemap tool: only the commands that edit a tilemap run the rules") {
    CHECK(tilemap_command_runs_rules("tilemap.set_tiles"));
    CHECK(tilemap_command_runs_rules("tilemap.fill"));
    CHECK(tilemap_command_runs_rules("tilemap.stamp"));
    CHECK(tilemap_command_runs_rules("tilemap.paint_terrain"));
    CHECK_FALSE(tilemap_command_runs_rules("scene.set_component"));  // no arguments: no way to know it is a Tilemap
    CHECK_FALSE(tilemap_command_runs_rules("terrain.paint"));
    // a Tilemap component set from the Inspector, the Console or the AI, and the commands that put maps in the scene
    CHECK(tilemap_command_runs_rules("scene.set_component", Json::object({{"id", "m"}, {"component", "Tilemap"}})));
    CHECK_FALSE(
        tilemap_command_runs_rules("scene.set_component", Json::object({{"id", "m"}, {"component", "Sprite"}})));
    CHECK(tilemap_command_runs_rules("scene.import_map", Json::object({{"path", "maps/a.tmj"}})));
    CHECK(tilemap_command_runs_rules("scene.import_ascii", Json::object({{"text", "#"}})));
    CHECK(tilemap_command_runs_rules("scene.place_ascii", Json::object({{"text", "#"}})));
    CHECK_FALSE(
        tilemap_command_runs_rules("scene.import_ascii", Json::object({{"path", "a.scene.json"}})));  // file mode
}

namespace {

const char* kProject = R"({
  "format": "factoria.project/1", "name": "Tilemap Tool Test", "id": "com.example.tilemaptool",
  "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" }
})";

// A 6 x 4 map: logic 0 empty, 1 ground, 2 wall; a wall is tile 5 on its own tiles. The rules have `auto: true`; the tests call
// update_tile_rules() themselves where the editor's after_command hook would.
const char* kScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "cam", "name": "Camera", "components": { "Camera": {} } },
    { "id": "map", "name": "Map", "components": { "Tilemap": {
        "tileSize": [16, 16], "width": 6, "height": 4,
        "tiles": [ -1,-1,-1,-1,-1,-1,  -1,-1,-1,-1,-1,-1,  -1,-1,-1,-1,-1,-1,  -1,-1,-1,-1,-1,-1 ],
        "logic": [ 0,0,0,0,0,0,  0,0,0,0,0,0,  0,0,0,0,0,0,  1,1,1,1,1,1 ],
        "rules": { "values": {"ground": 1, "wall": 2}, "seed": 1, "auto": true, "rules": [
            { "name": "wall", "pattern": ["wall"], "tiles": [5] },
            { "name": "grass", "pattern": ["ground"], "tiles": [1] } ] } } } }
  ]
})";

struct Session {
    stdfs::path dir;
    Engine engine;
    Session() {
        dir = fs::make_temp_dir("fa_tilemap_tool_test").value();
        write("factoria.json", kProject);
        write("scenes/main.scene.json", kScene);
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        c.editorMode = true;
        std::string err;
        REQUIRE_MESSAGE(engine.init(c, nullptr, &err), err);
    }
    ~Session() {
        engine.shutdown();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void write(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    Tilemap& tm() { return *engine.world().get<Tilemap>(engine.world().find("map")); }
    int tile(int c, int r) {
        const Tilemap& t = tm();
        return tilemap_tile_at(t, tilemap_size(t), c, r);
    }
    int logic(int c, int r) {
        const Tilemap& t = tm();
        return tilemap_logic_at(t, tilemap_size(t), c, r);
    }
};

}  // namespace

TEST_CASE("tilemap tool: a stroke is one undo step and Undo gives the cells back exactly") {
    Session s;
    TilemapStroke st = stroke_of(TilemapMode::Brush);
    st.mapWidth = 6;
    st.mapHeight = 4;
    st.value = 4;
    tilemap_stroke_extend(st, {0, 0}, {3, 0});
    tilemap_stroke_extend(st, {3, 0}, {3, 2});
    const std::optional<TilemapCall> call = tilemap_stroke_call(st);
    REQUIRE(call.has_value());
    const World& w = s.engine.world();
    std::optional<UndoPlan> plan = plan_undo(w, call->command, call->args);
    REQUIRE(plan.has_value());
    const CommandResult r = s.engine.commands().call(call->command, call->args);
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    REQUIRE(finish_undo_plan(w, call->command, *plan, r.result));
    CHECK(s.tile(0, 0) == 4);
    CHECK(s.tile(3, 2) == 4);
    CHECK(s.tile(5, 3) == -1);
    REQUIRE(plan->forward.size() == 1);
    REQUIRE(plan->inverse.size() == 1);  // the whole stroke is one step
    CHECK(plan->inverse[0].cmd == "tilemap.set_tiles");
    REQUIRE(s.engine.commands().call(plan->inverse[0].cmd, plan->inverse[0].args).ok);
    for (int row = 0; row < 4; ++row)
        for (int col = 0; col < 6; ++col) CHECK(s.tile(col, row) == -1);
    REQUIRE(s.engine.commands().call(plan->forward[0].cmd, plan->forward[0].args).ok);  // redo
    CHECK(s.tile(2, 0) == 4);
}

TEST_CASE("tilemap tool: after a logic stroke update_tile_rules dresses the output layer in the same frame") {
    Session s;
    s.engine.step(1);  // the first evaluation: the ground row is dressed
    CHECK(s.tile(0, 3) == 1);
    CHECK(s.tile(2, 1) == -1);
    TilemapStroke st = stroke_of(TilemapMode::Line);
    st.logic = true;
    st.value = 2;  // wall
    st.mapWidth = 6;
    st.mapHeight = 4;
    st.start = {1, 1};
    st.end = {3, 1};
    const std::optional<TilemapCall> call = tilemap_stroke_call(st);
    REQUIRE(call.has_value());
    REQUIRE(tilemap_command_runs_rules(call->command));
    std::optional<UndoPlan> plan = plan_undo(s.engine.world(), call->command, call->args);
    REQUIRE(plan.has_value());
    const CommandResult r = s.engine.commands().call(call->command, call->args);
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    REQUIRE(finish_undo_plan(s.engine.world(), call->command, *plan, r.result));
    CHECK(s.logic(2, 1) == 2);
    CHECK(s.tile(2, 1) == -1);  // the rules have not run: nothing is dressed yet
    // What Editor::after_command does after the command, in edit mode (no step, the game is not playing):
    CHECK(s.engine.update_tile_rules() == 1);
    CHECK(s.tile(1, 1) == 5);
    CHECK(s.tile(2, 1) == 5);
    CHECK(s.tile(3, 1) == 5);
    CHECK(s.tile(4, 1) == -1);
    // The Undo of the stroke runs the same hook: the walls go and their tiles with them.
    REQUIRE(plan->inverse.size() == 1);
    REQUIRE(s.engine.commands().call(plan->inverse[0].cmd, plan->inverse[0].args).ok);
    CHECK(s.logic(2, 1) == 0);
    CHECK(s.engine.update_tile_rules() == 1);
    CHECK(s.tile(2, 1) == -1);
    CHECK(s.tile(0, 3) == 1);  // the ground row is still dressed
}

// ------------------------------------------------------------------------------------------------------------- palette --
TEST_CASE("tilemap palette: the tileset is cut by tileSize, margin and spacing") {
    Tilemap tm = make_map(4, 4);
    tm.tileSize = {16.0f, 16.0f};
    tm.margin = 2;
    tm.spacing = 1;
    // 2 + 4 * 16 + 3 * 1 + 2 = 71 wide, 2 + 2 * 16 + 1 + 2 = 37 high: 4 columns and 2 rows
    const TilesetCut cut = tilemap_tileset_cut(tm, 71, 37);
    CHECK(cut.columns == 4);
    CHECK(cut.rows == 2);
    CHECK(cut.count == 8);
    float x = 0, y = 0;
    REQUIRE(tilemap_tileset_tile_origin(tm, cut, 71, 37, 5, x, y));  // column 1, row 1
    CHECK(x == doctest::Approx(2 + 17));
    CHECK(y == doctest::Approx(2 + 17));
    CHECK_FALSE(tilemap_tileset_tile_origin(tm, cut, 71, 37, 8, x, y));
    CHECK_FALSE(tilemap_tileset_tile_origin(tm, cut, 71, 37, -1, x, y));
    // the pixel under the mouse: inside tile 5, in its gap (still tile 5), in the margin and outside
    CHECK(tilemap_tileset_index_at(tm, cut, 71, 37, 25.0f, 25.0f) == 5);
    CHECK(tilemap_tileset_index_at(tm, cut, 71, 37, 35.5f, 35.5f) == 5);
    CHECK(tilemap_tileset_index_at(tm, cut, 71, 37, 1.0f, 5.0f) == -1);
    CHECK(tilemap_tileset_index_at(tm, cut, 71, 37, 500.0f, 5.0f) == -1);
    CHECK(tilemap_tileset_index_at(tm, cut, 71, 37, 5.0f, 5.0f) == 0);
    CHECK(tilemap_tileset_cut(tm, 0, 0).count == 0);
    // a Tilemap.columns wider than the picture: the tiles that do not fit are not pickable
    tm.margin = 0;
    tm.spacing = 0;
    tm.columns = 6;
    const TilesetCut wide = tilemap_tileset_cut(tm, 64, 32);
    CHECK(wide.columns == 6);
    CHECK_FALSE(tilemap_tileset_tile_origin(tm, wide, 64, 32, 5, x, y));
    CHECK(tilemap_tileset_index_at(tm, wide, 64, 32, 40.0f, 5.0f) == 2);
    CHECK(tilemap_tileset_index_at(tm, wide, 64, 32, 80.0f, 5.0f) == -1);
}

TEST_CASE("tilemap palette: a tileSize far below a pixel has no palette, and a sensible one still does") {
    Tilemap tm = make_map(4, 4);
    tm.tileSize = {1e-9f, 1e-9f};
    const TilesetCut tiny = tilemap_tileset_cut(tm, 4096, 4096);
    CHECK(tiny.count == 0);
    CHECK(tiny.columns == 0);
    CHECK(tilemap_palette_block(tiny, 0, 0, 0).tiles.empty());
    tm.tileSize = {2.0f, 2.0f};  // 2048 x 2048 tiles: well inside what a palette holds
    CHECK(tilemap_tileset_cut(tm, 4096, 4096).count == 2048 * 2048);
    tm.tileSize = {0.5f, 0.5f};  // 8192 x 8192 tiles: over the 1 << 24 a palette holds
    CHECK(tilemap_tileset_cut(tm, 4096, 4096).count == 0);
}

TEST_CASE("tilemap palette: a drag picks the block between two tiles, with the flips of the current pick") {
    TilesetCut cut;
    cut.columns = 4;
    cut.rows = 3;
    cut.count = 12;
    const TileBlock b = tilemap_palette_block(cut, 9, 2, 0);  // the corners in any order: columns 1..2, rows 0..2
    CHECK(b.w == 2);
    CHECK(b.h == 3);
    CHECK(b.tiles == std::vector<int>{1, 2, 5, 6, 9, 10});
    const TileBlock f = tilemap_palette_block(cut, 5, 5, kTileFlipX);
    CHECK(f.w == 1);
    CHECK(f.tiles == std::vector<int>{5 | kTileFlipX});
    CHECK(tilemap_palette_block(cut, 5, 12, 0).tiles.empty());
    CHECK(tilemap_palette_block(cut, -1, 3, 0).w == 0);
}

TEST_CASE("tilemap palette: an animated tile shows the frame of the clock, the other tiles themselves") {
    Tilemap tm = make_map(2, 2);
    tm.tileAnimations = Json::parse(R"([{"tile": 5, "frames": [{"tile": 5, "ms": 100}, {"tile": 6, "ms": 300}]}])");
    TilemapPaletteMarks marks;
    tm.solidTiles = Json::parse("[1, 3, -4, \"x\"]");
    tm.tileShapes =
        Json::parse(R"([{"tile": 7, "shapes": [{"rect": [0, 0, 8, 8]}]}, {"tile": 8, "shapes": []}, {"tile": "a"}])");
    tilemap_palette_marks_update(marks, tm);
    REQUIRE(marks.animations.size() == 1);
    CHECK(tilemap_animated_tile(marks.animations, 5, 0.0) == 5);
    CHECK(tilemap_animated_tile(marks.animations, 5, 99.0) == 5);
    CHECK(tilemap_animated_tile(marks.animations, 5, 100.0) == 6);
    CHECK(tilemap_animated_tile(marks.animations, 5, 400.0) == 5);  // loops after 400 ms
    CHECK(tilemap_animated_tile(marks.animations, 3, 123.0) == 3);
    CHECK(marks.solid == std::unordered_set<int>{1, 3});
    CHECK(marks.shapes == std::unordered_set<int>{7});
    // a change of the Json is read again
    tm.solidTiles = Json::parse("[2]");
    tilemap_palette_marks_update(marks, tm);
    CHECK(marks.solid == std::unordered_set<int>{2});
}
