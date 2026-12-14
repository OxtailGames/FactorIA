// tilemap.set_tiles / fill / stamp / copy: the block editing commands of a Tilemap (M102), on orthogonal and isometric maps,
// both layers, with `previous` restoring exactly and errors that teach.
#include <doctest.h>

#include <filesystem>
#include <fstream>

#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/runtime/engine.h"
#include "fa/scene/tilemap.h"
#include "fa/scene/tilemap_edit.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1", "name": "Edit Test", "id": "com.example.edittest",
  "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" }
})";

const char* kScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "cam", "name": "Camera", "components": { "Camera": {} } },
    { "id": "map", "name": "Map", "components": { "Tilemap": {
        "tileSize": [16, 16], "width": 6, "height": 4,
        "tiles": [ 0,0,0,0,0,0,  0,1,1,0,1,0,  0,1,0,0,1,0,  0,0,0,0,0,0 ] } } },
    { "id": "iso", "name": "Iso", "components": { "Tilemap": {
        "projection": "isometric", "tileSize": [32, 32], "groundHeight": 16, "width": 4, "height": 4,
        "tiles": [ -1,-1,-1,-1, -1,-1,-1,-1, -1,-1,-1,-1, -1,-1,-1,-1 ] } } },
    { "id": "plain", "name": "Plain", "components": { "Transform": { "position": [0, 0] } } }
  ]
})";

struct Session {
    stdfs::path dir;
    Engine engine;
    Session() {
        dir = fs::make_temp_dir("fa_tile_edit_test").value();
        write("factoria.json", kProject);
        write("scenes/main.scene.json", kScene);
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.hotReload = false;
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
    CommandResult call(const std::string& cmd, const std::string& args) {
        return engine.commands().call(cmd, Json::parse(args));
    }
    Tilemap& tm(const char* id = "map") { return *engine.world().get<Tilemap>(engine.world().find(id)); }
    int tile(int col, int row, const char* id = "map") {
        const Tilemap& t = tm(id);
        return tilemap_tile_at(t, tilemap_size(t), col, row);
    }
    int logic(int col, int row, const char* id = "map") {
        const Tilemap& t = tm(id);
        return tilemap_logic_at(t, tilemap_size(t), col, row);
    }
    std::vector<int> tiles(const char* id = "map") {
        const Tilemap& t = tm(id);
        return tilemap_grid(t).tiles;
    }
};

std::string error_text(const CommandResult& r) {
    if (r.ok) return std::string();
    return r.error.value("message", std::string()) + " | " + r.error.value("hint", std::string());
}
bool contains(const std::string& s, const std::string& n) { return s.find(n) != std::string::npos; }

// {"id":..., "cells": previous} to put the cells back.
std::string restore_args(const char* id, const char* layer, const Json& previous) {
    return Json::object({{"id", id}, {"layer", layer}, {"cells", previous}}).dump();
}

}  // namespace

TEST_CASE("tilemap.set_tiles writes a stroke, counts the cells outside, and `previous` restores exactly") {
    Session s;
    const std::vector<int> before = s.tiles();
    auto r =
        s.call("tilemap.set_tiles",
               R"({"id":"map","cells":[{"col":0,"row":0,"tile":7},{"col":1,"row":1,"tile":1},{"col":0,"row":0,"tile":8},
                        {"col":9,"row":9,"tile":3},{"col":5,"row":3,"tile":-1}]})");
    REQUIRE_MESSAGE(r.ok, error_text(r));
    CHECK(s.tile(0, 0) == 8);  // written twice: the last one stays
    CHECK(s.tile(5, 3) == -1);
    CHECK(r.result["outside"] == 1);
    CHECK(r.result["changed"] == 2);  // (1,1) already held 1
    CHECK(r.result["previous"].size() == 2);
    CHECK(r.result["previous"][0]["tile"] == 0);  // the value from before the call, not the intermediate 7
    auto back = s.call("tilemap.set_tiles", restore_args("map", "tiles", r.result["previous"]));
    REQUIRE_MESSAGE(back.ok, error_text(back));
    CHECK(s.tiles() == before);
}

TEST_CASE("tilemap.set_tiles refuses a bad value without writing anything, and names what is wrong") {
    Session s;
    const std::vector<int> before = s.tiles();
    auto r =
        s.call("tilemap.set_tiles", R"({"id":"map","cells":[{"col":0,"row":0,"tile":4},{"col":1,"row":0,"tile":-7}]})");
    REQUIRE_FALSE(r.ok);
    CHECK(contains(error_text(r), "cells[1]"));
    CHECK(s.tiles() == before);
    auto frac = s.call("tilemap.set_tiles", R"({"id":"map","cells":[{"col":0.5,"row":0,"tile":4}]})");
    REQUIRE_FALSE(frac.ok);
    CHECK(contains(error_text(frac), "/cells/0/col"));
    auto logic =
        s.call("tilemap.set_tiles", R"({"id":"map","layer":"logic","cells":[{"col":0,"row":0,"tile":70000}]})");
    REQUIRE_FALSE(logic.ok);
    CHECK(contains(error_text(logic), "0..65535"));
    auto missing = s.call("tilemap.set_tiles", R"({"id":"map"})");
    REQUIRE_FALSE(missing.ok);
    CHECK_MESSAGE(contains(error_text(missing), "cells"), error_text(missing));
}

TEST_CASE("the tileset size limits the tile index (tile_edit_value_problem)") {
    CHECK(tile_edit_value_problem(TileLayer::Tiles, 5, 8).empty());
    CHECK(tile_edit_value_problem(TileLayer::Tiles, make_tile(7, 1), 8).empty());
    CHECK(contains(tile_edit_value_problem(TileLayer::Tiles, make_tile(8, 1), 8), "holds only 8"));
    CHECK(tile_edit_value_problem(TileLayer::Tiles, 99, 0).empty());  // unknown tileset size: not checked
    CHECK_FALSE(tile_edit_value_problem(TileLayer::Tiles, -2, 0).empty());
    CHECK(tile_edit_value_problem(TileLayer::Logic, 0, 0).empty());
    CHECK_FALSE(tile_edit_value_problem(TileLayer::Logic, -1, 0).empty());
}

TEST_CASE("the logic layer: set_tiles creates it, fill and copy read it, previous restores it") {
    Session s;
    CHECK(s.tm().logic.size() == 0);
    auto w = s.call("tilemap.set_tiles",
                    R"({"id":"map","layer":"logic","cells":[{"col":1,"row":1,"tile":2},{"col":2,"row":1,"tile":3}]})");
    REQUIRE_MESSAGE(w.ok, error_text(w));
    CHECK(s.tm().logic.size() == 24);
    CHECK(s.logic(1, 1) == 2);
    CHECK(s.logic(2, 1) == 3);
    CHECK(w.result["layer"] == "logic");
    auto f = s.call("tilemap.fill", R"({"id":"map","layer":"logic","value":9,"rect":{"col":0,"row":0,"w":2,"h":2}})");
    REQUIRE_MESSAGE(f.ok, error_text(f));
    CHECK(f.result["changed"] == 4);
    CHECK(s.logic(0, 0) == 9);
    CHECK(s.logic(1, 1) == 9);
    CHECK(s.tile(0, 0) == 0);  // the tiles are untouched
    auto c = s.call("tilemap.copy", R"({"id":"map","layer":"logic","rect":{"col":0,"row":0,"w":3,"h":2}})");
    REQUIRE_MESSAGE(c.ok, error_text(c));
    CHECK(c.result["block"]["tiles"] == Json::parse("[9,9,0, 9,9,3]"));
    auto back = s.call("tilemap.set_tiles", restore_args("map", "logic", f.result["previous"]));
    REQUIRE(back.ok);
    CHECK(s.logic(0, 0) == 0);
    CHECK(s.logic(1, 1) == 2);
    // a block stamped on the logic layer is only moved, never turned into flip bits
    auto st = s.call("tilemap.stamp",
                     R"({"id":"map","layer":"logic","col":3,"row":0,"rotate":90,"block":{"w":2,"h":1,"tiles":[5,6]}})");
    REQUIRE_MESSAGE(st.ok, error_text(st));
    CHECK(s.logic(3, 0) == 5);
    CHECK(s.logic(3, 1) == 6);
    // writing 0 to a map with no logic layer changes nothing and creates nothing
    auto none =
        s.call("tilemap.fill", R"({"id":"iso","layer":"logic","value":0,"rect":{"col":0,"row":0,"w":2,"h":2}})");
    REQUIRE(none.ok);
    CHECK(none.result["changed"] == 0);
    CHECK(s.tm("iso").logic.size() == 0);
}

TEST_CASE("tilemap.fill: a rect is clipped to the map and counted; hostile sizes cost nothing") {
    Session s;
    auto r = s.call("tilemap.fill", R"({"id":"map","value":4,"rect":{"col":4,"row":2,"w":5,"h":5}})");
    REQUIRE_MESSAGE(r.ok, error_text(r));
    CHECK(r.result["changed"] == 4);  // 2 x 2 inside
    CHECK(r.result["outside"] == 21);
    CHECK(s.tile(5, 3) == 4);
    CHECK(s.tile(3, 3) == 0);
    auto huge =
        s.call("tilemap.fill",
               R"({"id":"map","value":4,"rect":{"col":-2000000000,"row":-2000000000,"w":2000000000,"h":2000000000}})");
    REQUIRE_MESSAGE(huge.ok, error_text(huge));
    CHECK(huge.result["changed"] == 0);
    auto big =
        s.call("tilemap.fill", R"({"id":"map","value":4,"rect":{"col":0,"row":0,"w":2100000000,"h":2100000000}})");
    REQUIRE_MESSAGE(big.ok, error_text(big));
    CHECK(big.result["outside"].get<int>() > 0);
    auto neg = s.call("tilemap.fill", R"({"id":"map","value":4,"rect":{"col":0,"row":0,"w":-1,"h":2}})");
    REQUIRE_FALSE(neg.ok);
    CHECK_MESSAGE(contains(error_text(neg), "/rect/w"), error_text(neg));
    auto both = s.call("tilemap.fill",
                       R"({"id":"map","value":4,"rect":{"col":0,"row":0,"w":1,"h":1},"flood":{"col":0,"row":0}})");
    REQUIRE_FALSE(both.ok);
    CHECK(contains(error_text(both), "/rect and /flood"));
    auto none = s.call("tilemap.fill", R"({"id":"map","value":4})");
    REQUIRE_FALSE(none.ok);
    CHECK(contains(error_text(none), "/rect"));
}

TEST_CASE("tilemap.fill flood: 4-connected stops at a diagonal gap, 8-connected crosses it") {
    Session s;
    // 0 1 0 / 1 0 0 : the empty (value 5) cells touch only diagonally
    REQUIRE(s.call("tilemap.fill", R"({"id":"map","value":5,"rect":{"col":0,"row":0,"w":6,"h":4}})").ok);
    REQUIRE(
        s.call("tilemap.set_tiles", R"({"id":"map","cells":[{"col":1,"row":0,"tile":9},{"col":0,"row":1,"tile":9}]})")
            .ok);
    // (0,0) is isolated for 4-connectivity: its neighbours (1,0) and (0,1) are 9
    auto four = s.call("tilemap.fill", R"({"id":"map","value":7,"flood":{"col":0,"row":0}})");
    REQUIRE_MESSAGE(four.ok, error_text(four));
    CHECK(four.result["changed"] == 1);
    CHECK(s.tile(0, 0) == 7);
    CHECK(s.tile(1, 1) == 5);
    // from (1,1), 4-connected: the whole 5 region (22 cells); 8-connected would not add (0,0) as it is 7 now
    auto big = s.call("tilemap.fill", R"({"id":"map","value":6,"flood":{"col":1,"row":1}})");
    REQUIRE(big.ok);
    CHECK(big.result["changed"] == 21);
    // diagonal: (0,0) holds 7, alone among 6s and 9s; flooding from (1,1)... reaches only 6 cells, so use a fresh pattern
    REQUIRE(s.call("tilemap.fill", R"({"id":"map","value":0,"rect":{"col":0,"row":0,"w":6,"h":4}})").ok);
    REQUIRE(
        s.call(
             "tilemap.set_tiles",
             R"({"id":"map","cells":[{"col":0,"row":0,"tile":1},{"col":1,"row":1,"tile":1},{"col":2,"row":2,"tile":1}]})")
            .ok);
    auto d4 = s.call("tilemap.fill", R"({"id":"map","value":8,"flood":{"col":0,"row":0}})");
    REQUIRE(d4.ok);
    CHECK(d4.result["changed"] == 1);
    auto d8 = s.call("tilemap.fill", R"({"id":"map","value":9,"flood":{"col":1,"row":1,"diagonal":true}})");
    REQUIRE(d8.ok);
    CHECK(d8.result["changed"] == 2);  // (1,1) and (2,2) are 1s joined by a corner
    CHECK(s.tile(2, 2) == 9);
    // same value as the start: nothing changes; a start outside the map is an error
    auto same = s.call("tilemap.fill", R"({"id":"map","value":9,"flood":{"col":1,"row":1}})");
    REQUIRE(same.ok);
    CHECK(same.result["changed"] == 0);
    auto out = s.call("tilemap.fill", R"({"id":"map","value":9,"flood":{"col":6,"row":0}})");
    REQUIRE_FALSE(out.ok);
    CHECK(contains(error_text(out), "outside"));
}

TEST_CASE("tilemap.fill and set_tiles work the same on an isometric map, and previous restores it") {
    Session s;
    auto r = s.call("tilemap.fill", R"({"id":"iso","value":3,"rect":{"col":1,"row":1,"w":2,"h":3}})");
    REQUIRE_MESSAGE(r.ok, error_text(r));
    CHECK(r.result["changed"] == 6);
    CHECK(s.tile(2, 3, "iso") == 3);
    auto fl = s.call("tilemap.fill", R"({"id":"iso","value":4,"flood":{"col":0,"row":0}})");
    REQUIRE(fl.ok);
    CHECK(fl.result["changed"] == 10);
    auto back = s.call("tilemap.set_tiles", restore_args("iso", "tiles", fl.result["previous"]));
    REQUIRE(back.ok);
    CHECK(s.tile(0, 0, "iso") == -1);
    CHECK(s.tile(1, 1, "iso") == 3);
    auto st =
        s.call("tilemap.stamp", R"({"id":"iso","col":0,"row":0,"block":{"w":2,"h":2,"tiles":[1,2,3,4]},"rotate":180})");
    REQUIRE(st.ok);
    CHECK(s.tile(0, 0, "iso") == make_tile(4, 2));
    CHECK(s.tile(1, 0, "iso") == make_tile(3, 2));
}

TEST_CASE("transform_tile_value: every rotation and mirror agrees with make_tile, and turns compose") {
    for (int rotate : {0, 90, 180, 270})
        for (int fx = 0; fx < 2; ++fx)
            for (int fy = 0; fy < 2; ++fy)
                CHECK(transform_tile_value(5, fx != 0, fy != 0, rotate) == make_tile(5, rotate / 90, fx != 0, fy != 0));
    CHECK(transform_tile_value(-1, true, true, 90) == -1);
    // a tile that is already turned keeps turning: every starting orientation, every turn
    for (int turns = 0; turns < 4; ++turns)
        for (int fx = 0; fx < 2; ++fx)
            for (int fy = 0; fy < 2; ++fy) {
                const int t = make_tile(3, turns, fx != 0, fy != 0);
                CHECK(transform_tile_value(t, false, false, 0) == t);
                CHECK(transform_tile_value(transform_tile_value(t, false, false, 90), false, false, 270) == t);
                CHECK(transform_tile_value(transform_tile_value(t, true, false, 0), true, false, 0) == t);
                CHECK(transform_tile_value(transform_tile_value(t, false, false, 90), false, false, 90) ==
                      transform_tile_value(t, false, false, 180));
                CHECK(transform_tile_value(t, true, true, 0) == transform_tile_value(t, false, false, 180));
                CHECK(transform_tile_value(t, false, false, 180) == (t ^ (kTileFlipX | kTileFlipY)));
            }
}

TEST_CASE("transform_tile_block moves a non-square block and turns every tile in it") {
    TileBlock b;
    b.w = 3;
    b.h = 2;
    b.tiles = {1, 2, 3, 4, 5, 6};
    // 90 clockwise: the left column read bottom-up becomes the top row
    TileBlock r90 = transform_tile_block(b, TileLayer::Logic, false, false, 90);
    CHECK(r90.w == 2);
    CHECK(r90.h == 3);
    CHECK(r90.tiles == std::vector<int>{4, 1, 5, 2, 6, 3});
    TileBlock r180 = transform_tile_block(b, TileLayer::Logic, false, false, 180);
    CHECK(r180.tiles == std::vector<int>{6, 5, 4, 3, 2, 1});
    TileBlock r270 = transform_tile_block(b, TileLayer::Logic, false, false, 270);
    CHECK(r270.w == 2);
    CHECK(r270.tiles == std::vector<int>{3, 6, 2, 5, 1, 4});
    CHECK(transform_tile_block(b, TileLayer::Logic, true, false, 0).tiles == std::vector<int>{3, 2, 1, 6, 5, 4});
    CHECK(transform_tile_block(b, TileLayer::Logic, false, true, 0).tiles == std::vector<int>{4, 5, 6, 1, 2, 3});
    // flip after the turn: the 2 x 3 result is mirrored across its own width
    CHECK(transform_tile_block(b, TileLayer::Logic, true, false, 90).tiles == std::vector<int>{1, 4, 2, 5, 3, 6});
    // on the tiles layer the tile bits turn too
    TileBlock t = transform_tile_block(b, TileLayer::Tiles, false, false, 90);
    CHECK(t.tiles[0] == make_tile(4, 1));
    CHECK(t.tiles[1] == make_tile(1, 1));
    CHECK(t.tiles[5] == make_tile(3, 1));
    TileBlock m = transform_tile_block(b, TileLayer::Tiles, true, false, 270);
    CHECK(m.tiles[0] == make_tile(6, 3, true, false));
    // a block with the wrong number of entries is empty, never read out of bounds
    TileBlock bad;
    bad.w = 4;
    bad.h = 4;
    bad.tiles = {1, 2};
    CHECK(transform_tile_block(bad, TileLayer::Tiles, false, false, 90).tiles.empty());
}

TEST_CASE("tilemap.stamp: -1 leaves cells, clipping is counted, rotations land where the block says") {
    Session s;
    auto r =
        s.call("tilemap.stamp", R"({"id":"map","col":4,"row":2,"block":{"w":3,"h":2,"tiles":[10,-1,12,13,14,15]}})");
    REQUIRE_MESSAGE(r.ok, error_text(r));
    CHECK(s.tile(4, 2) == 10);
    CHECK(s.tile(5, 2) == 0);  // -1 in the block: the cell is as it was
    CHECK(s.tile(4, 3) == 13);
    CHECK(s.tile(5, 3) == 14);
    CHECK(r.result["outside"] == 2);  // (6,2) and (6,3) are outside the 6-wide map; the -1 does not count
    CHECK(r.result["changed"] == 3);
    // negative anchors clip on the left and top
    auto neg = s.call("tilemap.stamp", R"({"id":"map","col":-1,"row":-1,"block":{"w":2,"h":2,"tiles":[20,21,22,23]}})");
    REQUIRE(neg.ok);
    CHECK(neg.result["outside"] == 3);
    CHECK(s.tile(0, 0) == 23);
    // rotate 90 of a 3 x 2 block is 2 x 3 with each tile turned
    auto rot = s.call("tilemap.stamp",
                      R"({"id":"map","col":0,"row":1,"rotate":90,"block":{"w":3,"h":2,"tiles":[1,2,3,4,5,6]}})");
    REQUIRE_MESSAGE(rot.ok, error_text(rot));
    CHECK(s.tile(0, 1) == make_tile(4, 1));
    CHECK(s.tile(1, 1) == make_tile(1, 1));
    CHECK(s.tile(0, 3) == make_tile(6, 1));
    CHECK(s.tile(1, 3) == make_tile(3, 1));
    auto fl = s.call("tilemap.stamp",
                     R"({"id":"map","col":0,"row":0,"flipX":true,"flipY":true,"block":{"w":2,"h":1,"tiles":[1,2]}})");
    REQUIRE(fl.ok);
    CHECK(s.tile(0, 0) == make_tile(2, 2));
    CHECK(s.tile(1, 0) == make_tile(1, 2));
    // previous restores the map exactly
    const std::vector<int> mid = s.tiles();
    auto again =
        s.call("tilemap.stamp",
               R"({"id":"map","col":1,"row":0,"rotate":270,"flipX":true,"block":{"w":2,"h":3,"tiles":[1,2,3,4,5,6]}})");
    REQUIRE(again.ok);
    CHECK(s.tiles() != mid);
    REQUIRE(s.call("tilemap.set_tiles", restore_args("map", "tiles", again.result["previous"])).ok);
    CHECK(s.tiles() == mid);
}

TEST_CASE("tilemap.copy returns the block stamp takes; cells outside the map read as empty") {
    Session s;
    auto c = s.call("tilemap.copy", R"({"id":"map","rect":{"col":0,"row":1,"w":3,"h":2}})");
    REQUIRE_MESSAGE(c.ok, error_text(c));
    CHECK(c.result["block"]["w"] == 3);
    CHECK(c.result["block"]["h"] == 2);
    CHECK(c.result["block"]["tiles"] == Json::parse("[0,1,1, 0,1,0]"));
    auto edge = s.call("tilemap.copy", R"({"id":"map","rect":{"col":5,"row":3,"w":2,"h":2}})");
    REQUIRE(edge.ok);
    CHECK(edge.result["block"]["tiles"] == Json::parse("[0,-1,-1,-1]"));
    // copy then stamp elsewhere: the same cells appear
    Json stamp = Json::object({{"id", "map"}, {"col", 3}, {"row", 2}, {"block", c.result["block"]}});
    REQUIRE(s.engine.commands().call("tilemap.stamp", stamp).ok);
    CHECK(s.tile(3, 2) == 0);
    CHECK(s.tile(4, 2) == 1);
    CHECK(s.tile(5, 2) == 1);
    CHECK(s.tile(4, 3) == 1);
    auto huge = s.call("tilemap.copy", R"({"id":"map","rect":{"col":0,"row":0,"w":100000,"h":100000}})");
    REQUIRE_FALSE(huge.ok);
    CHECK(contains(error_text(huge), "over"));
}

TEST_CASE("the edit commands refuse bad arguments with a pointer and a suggestion") {
    Session s;
    auto noEntity = s.call("tilemap.fill", R"({"id":"Mapp","value":1,"rect":{"col":0,"row":0,"w":1,"h":1}})");
    REQUIRE_FALSE(noEntity.ok);
    CHECK_MESSAGE(contains(error_text(noEntity), "Did you mean 'map'"), error_text(noEntity));
    auto noMap = s.call("tilemap.copy", R"({"id":"plain","rect":{"col":0,"row":0,"w":1,"h":1}})");
    REQUIRE_FALSE(noMap.ok);
    CHECK(contains(error_text(noMap), "no Tilemap"));
    auto layer =
        s.call("tilemap.fill", R"({"id":"map","layer":"logc","value":1,"rect":{"col":0,"row":0,"w":1,"h":1}})");
    REQUIRE_FALSE(layer.ok);
    CHECK(contains(error_text(layer), "logic"));
    auto rot = s.call("tilemap.stamp", R"({"id":"map","col":0,"row":0,"rotate":45,"block":{"w":1,"h":1,"tiles":[1]}})");
    REQUIRE_FALSE(rot.ok);
    CHECK(contains(error_text(rot), "/rotate"));
    auto size = s.call("tilemap.stamp", R"({"id":"map","col":0,"row":0,"block":{"w":2,"h":2,"tiles":[1,2,3]}})");
    REQUIRE_FALSE(size.ok);
    CHECK(contains(error_text(size), "/block/tiles has 3"));
    auto huge = s.call("tilemap.stamp", R"({"id":"map","col":0,"row":0,"block":{"w":100000,"h":100000,"tiles":[1]}})");
    REQUIRE_FALSE(huge.ok);
    CHECK(contains(error_text(huge), "over"));
    auto badTile = s.call("tilemap.stamp", R"({"id":"map","col":0,"row":0,"block":{"w":1,"h":2,"tiles":[1,"x"]}})");
    REQUIRE_FALSE(badTile.ok);
    CHECK(contains(error_text(badTile), "/block/tiles/1"));
    auto noBlock = s.call("tilemap.stamp", R"({"id":"map","col":0,"row":0})");
    REQUIRE_FALSE(noBlock.ok);
    CHECK_MESSAGE(contains(error_text(noBlock), "block"), error_text(noBlock));
    CHECK(s.tile(0, 0) == 0);
}

TEST_CASE("entity.tilemap.setTiles / fill / stamp / copy / logicAt / setLogic: block editing from scripts") {
    Session s;
    s.engine.step(1);
    auto eval = [&](const std::string& code) {
        CommandResult r = s.engine.commands().call("script.eval", Json::object({{"code", code}}));
        INFO(code << " -> " << r.error.dump());
        REQUIRE(r.ok);
        return r.result["value"];
    };
    CHECK(eval(R"(const t = world.find('map').tilemap;
      const r = t.setTiles([{ col: 0, row: 0, tile: 3 }, [1, 0, 4], { col: 9, row: 9, tile: 1 }]);
      r.changed === 2 && r.outside === 1 && t.getTile(1, 0) === 4)")
              .get<bool>());
    CHECK(eval(R"(const t = world.find('map').tilemap;
      const r = t.fill(7, { rect: { col: 0, row: 3, w: 6, h: 1 } });
      const f = t.fill(8, { flood: { col: 0, row: 3 } });
      r.changed === 6 && f.changed === 6 && t.getTile(5, 3) === 8)")
              .get<bool>());
    CHECK(eval(R"(const t = world.find('map').tilemap;
      const b = t.copy({ col: 0, row: 0, w: 2, h: 1 });
      t.stamp(2, 0, b, { rotate: 180 });
      b.w === 2 && b.tiles[0] === 3 && t.getTile(2, 0) === (4 | (1 << 28) | (1 << 29)) && t.getTile(3, 0) === (3 | (1 << 28) | (1 << 29)))")
              .get<bool>());
    CHECK(eval(R"(const t = world.find('map').tilemap;
      const before = t.logicAt(1, 1);
      t.setLogic(1, 1, 5);
      t.setTiles([{ col: 2, row: 1, tile: 6 }], { layer: 'logic' });
      before === 0 && t.logicAt(1, 1) === 5 && t.logicAt(2, 1) === 6 && t.copy({ col: 1, row: 1, w: 2, h: 1 }, { layer: 'logic' }).tiles.join() === '5,6')")
              .get<bool>());
    CHECK(s.logic(1, 1) == 5);
    auto bad = s.engine.commands().call("script.eval",
                                        Json::object({{"code", "world.find('map').tilemap.setLogic(1, 1, 70000)"}}));
    REQUIRE_FALSE(bad.ok);
    CHECK(contains(error_text(bad), "setLogic"));
    auto badLayer = s.engine.commands().call(
        "script.eval",
        Json::object(
            {{"code",
              "world.find('map').tilemap.fill(1, { rect: { col: 0, row: 0, w: 1, h: 1 } }, { layer: 'logc' })"}}));
    REQUIRE_FALSE(badLayer.ok);
    CHECK(contains(error_text(badLayer), "logic"));
    // a number far outside int is clamped before the cast (it was undefined behaviour): the cell is simply outside the map
    CHECK(eval(R"(const t = world.find('map').tilemap;
      t.getTile(1e30, 1e30) === -1 && t.getTile(-1e30, NaN) === -1 && t.logicAt(1e30, -1e30) === 0)")
              .get<bool>());
    for (const char* code :
         {"world.find('map').tilemap.setLogic(1e30, 0, 1)", "world.find('map').tilemap.setTile(-1e300, 1e30, 2)"}) {
        auto far = s.engine.commands().call("script.eval", Json::object({{"code", code}}));
        REQUIRE_FALSE(far.ok);
        CHECK(contains(error_text(far), "inside"));
    }
}

TEST_CASE("polish: the did-you-mean is checked and a real tileset rejects an index") {
    Session s;
    auto noEntity = s.call("tilemap.fill", R"({"id":"Mapp","value":1,"rect":{"col":0,"row":0,"w":1,"h":1}})");
    REQUIRE_FALSE(noEntity.ok);
    CHECK_MESSAGE(contains(error_text(noEntity), "Did you mean"), error_text(noEntity));

    // a 128 x 32 tileset of 32 x 32 tiles holds 4 tiles: index 4 is refused and nothing is written
    Image img;
    img.width = 128;
    img.height = 32;
    img.rgba.assign(std::size_t(128) * 32 * 4, 255);
    const std::vector<std::uint8_t> png = encode_png(img);
    s.write("assets/tiles.png", std::string(png.begin(), png.end()));
    s.tm().tileset = "assets/tiles.png";
    s.tm().tileSize = {32, 32};
    const std::vector<int> before = s.tiles();
    auto bad =
        s.call("tilemap.set_tiles", R"({"id":"map","cells":[{"col":0,"row":0,"tile":3},{"col":1,"row":0,"tile":4}]})");
    REQUIRE_FALSE(bad.ok);
    CHECK_MESSAGE(contains(error_text(bad), "4 tiles"), error_text(bad));
    CHECK(s.tiles() == before);
    CHECK(s.call("tilemap.set_tiles", R"({"id":"map","cells":[{"col":0,"row":0,"tile":3}]})").ok);
}

TEST_CASE("polish: a flood over the cell limit is refused, and a hostile size is refused before it allocates") {
    Session s;
    // 1100 x 1000 = 1,100,000 empty cells, over kMaxTileEditCells (1,048,576)
    set_tilemap_grid(s.tm("iso"), 1100, 1000, std::vector<int>(1100000, -1));
    auto flood = s.call("tilemap.fill", R"({"id":"iso","value":2,"flood":{"col":0,"row":0}})");
    REQUIRE_FALSE(flood.ok);
    CHECK_MESSAGE(contains(error_text(flood), "over"), error_text(flood));
    CHECK(s.tile(5, 5, "iso") == -1);
    // 100000 x 100000 claimed with two tiles
    Tilemap& hostile = s.tm("iso");
    hostile.width = 100000;
    hostile.height = 100000;
    hostile.tiles.assign(std::vector<std::int32_t>{-1, -1}.data(), 2);
    auto huge = s.call("tilemap.fill", R"({"id":"iso","value":2,"flood":{"col":0,"row":0}})");
    REQUIRE_FALSE(huge.ok);
    // every writing command says so instead of returning ok with changed: 0
    auto rect = s.call("tilemap.fill", R"({"id":"iso","value":2,"rect":{"col":0,"row":0,"w":10,"h":10}})");
    REQUIRE_FALSE(rect.ok);
    CHECK_MESSAGE(contains(error_text(rect), "a Tilemap can hold"), error_text(rect));
    auto cells = s.call("tilemap.set_tiles", R"({"id":"iso","cells":[{"col":0,"row":0,"tile":2}]})");
    REQUIRE_FALSE(cells.ok);
    CHECK_MESSAGE(contains(error_text(cells), "a Tilemap can hold"), error_text(cells));
    auto stamp = s.call("tilemap.stamp", R"({"id":"iso","col":0,"row":0,"block":{"w":1,"h":1,"tiles":[2]}})");
    REQUIRE_FALSE(stamp.ok);
    CHECK_MESSAGE(contains(error_text(stamp), "a Tilemap can hold"), error_text(stamp));
    CHECK(hostile.tiles.size() == 2);  // nothing could be written, nothing was allocated
}

TEST_CASE("tilemap commands: only a successful write moves the entity revision (reads and refused edits do not)") {
    Session s;
    World& w = s.engine.world();
    const Entity map = w.find("map");
    const std::uint64_t r0 = w.entity_revision(map);
    REQUIRE(s.call("tilemap.copy", R"({"id":"map","rect":{"col":0,"row":0,"w":2,"h":2}})").ok);
    REQUIRE(s.call("tilemap.terrains", R"({"id":"map"})").ok);
    CHECK(w.entity_revision(map) == r0);
    // refused before anything is written: a cell without `tile`, and a tile the map cannot hold
    REQUIRE_FALSE(s.call("tilemap.set_tiles", R"({"id":"map","cells":[{"col":1,"row":1}]})").ok);
    REQUIRE_FALSE(s.call("tilemap.fill", R"({"id":"map","value":1})").ok);
    CHECK(w.entity_revision(map) == r0);
    REQUIRE(s.call("tilemap.set_tiles", R"({"id":"map","cells":[{"col":0,"row":0,"tile":3}]})").ok);
    CHECK(w.entity_revision(map) != r0);
    const std::uint64_t r1 = w.entity_revision(map);
    REQUIRE(s.call("tilemap.fill", R"({"id":"map","value":2,"rect":{"col":0,"row":0,"w":2,"h":2}})").ok);
    CHECK(w.entity_revision(map) != r1);
}
