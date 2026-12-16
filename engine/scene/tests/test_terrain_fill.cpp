// fill_terrain_region (M112): a grid of terrain names becomes terrain tiles of a Tilemap, retiled; untouched cells stay.
#include <doctest.h>

#include <string>
#include <vector>

#include "fa/scene/autotile.h"
#include "fa/scene/terrain_fill.h"

using namespace fa;

namespace {

Tilemap two_terrains(int w, int h) {
    Tilemap tm;
    tm.width = w;
    tm.height = h;
    tm.tileSize = {16, 16};
    set_tilemap_grid(tm, w, h, std::vector<int>(std::size_t(w) * std::size_t(h), -1));
    tm.terrains = Json::parse(
        R"([{"name":"water","mode":"blob47","first":0},{"name":"grass","mode":"blob47","first":100}])");
    return tm;
}

int at(const Tilemap& tm, int c, int r) { return tilemap_tile_at(tm, tilemap_size(tm), c, r); }

std::vector<std::string> rows(std::initializer_list<const char*> lines) {
    // one char per cell: w = water, g = grass, . = untouched
    std::vector<std::string> out;
    for (const char* l : lines)
        for (const char* p = l; *p; ++p) out.push_back(*p == 'w' ? "water" : *p == 'g' ? "grass" : "");
    return out;
}

}  // namespace

TEST_CASE("fill_terrain_region: places terrains with the transitions retiled, row 0 is the top") {
    Tilemap tm = two_terrains(4, 3);
    const auto grid = rows({"wwgg", "wwgg", "wwgg"});
    auto r = fill_terrain_region(tm, 0, 0, 4, 3, grid);
    REQUIRE(r.ok());
    CHECK(r->filled == 12);
    CHECK(r->outside == 0);
    CHECK(r->perTerrain.size() == 2);
    CHECK(r->perTerrain[0] == std::pair<std::string, int>{"water", 6});
    CHECK(r->perTerrain[1] == std::pair<std::string, int>{"grass", 6});
    // every cell belongs to its terrain
    const auto terrains = *parse_terrains(tm.terrains);
    for (int row = 0; row < 3; ++row)
        for (int col = 0; col < 4; ++col)
            CHECK(terrain_of_tile(terrains, at(tm, col, row)).terrain == (col < 2 ? "water" : "grass"));
    // an interior cell of a 2 wide strip is not the base tile: the border cells were retiled
    CHECK(at(tm, 0, 0) != 0);
    // the top-left of a water block differs from the bottom-left: row 0 is the top
    CHECK(at(tm, 0, 0) != at(tm, 0, 2));
}

TEST_CASE("fill_terrain_region: untouched cells keep their tiles and the call can be undone with previous") {
    Tilemap tm = two_terrains(4, 2);
    set_tilemap_tile(tm, 1, 0, 500);  // a hand placed tile under an untouched cell
    std::vector<int> before;
    for (int row = 0; row < 2; ++row)
        for (int col = 0; col < 4; ++col) before.push_back(at(tm, col, row));
    const auto grid = rows({"g.gg", "gggg"});
    auto r = fill_terrain_region(tm, 0, 0, 4, 2, grid);
    REQUIRE(r.ok());
    CHECK(r->filled == 7);
    CHECK(at(tm, 1, 0) == 500);
    auto back = tilemap_set_cells(tm, TileLayer::Tiles, r->previous, 0);
    REQUIRE(back.ok());
    std::vector<int> after;
    for (int row = 0; row < 2; ++row)
        for (int col = 0; col < 4; ++col) after.push_back(at(tm, col, row));
    CHECK(after == before);
}

TEST_CASE("fill_terrain_region: a dry run writes nothing, an offset region skips the cells outside the map") {
    Tilemap tm = two_terrains(3, 3);
    const auto grid = rows({"gg", "gg"});
    auto dry = fill_terrain_region(tm, 0, 0, 2, 2, grid, false);
    REQUIRE(dry.ok());
    CHECK(dry->filled == 4);
    CHECK(dry->changed > 0);
    CHECK(at(tm, 0, 0) == -1);
    auto edge = fill_terrain_region(tm, 2, 2, 2, 2, grid);
    REQUIRE(edge.ok());
    CHECK(edge->filled == 1);
    CHECK(edge->outside == 3);
    CHECK(at(tm, 2, 2) >= 100);
}

TEST_CASE("fill_terrain_region: mistakes teach and write nothing") {
    Tilemap tm = two_terrains(3, 3);
    auto typo = fill_terrain_region(tm, 0, 0, 2, 1, std::vector<std::string>{"grass", "grss"});
    REQUIRE_FALSE(typo.ok());
    CHECK(typo.error().message.find("'grss'") != std::string::npos);
    CHECK(typo.error().message.find("cell (1, 0)") != std::string::npos);
    CHECK(typo.error().hint.find("grass") != std::string::npos);
    CHECK(at(tm, 0, 0) == -1);
    auto size = fill_terrain_region(tm, 0, 0, 2, 2, std::vector<std::string>{"grass"});
    REQUIRE_FALSE(size.ok());
    CHECK(size.error().message.find("1 terrain names") != std::string::npos);
    CHECK(size.error().message.find("2 x 2") != std::string::npos);
    Tilemap bare = two_terrains(2, 2);
    bare.terrains = Json::array();
    auto none = fill_terrain_region(bare, 0, 0, 1, 1, std::vector<std::string>{"grass"});
    REQUIRE_FALSE(none.ok());
    CHECK(none.error().message.find("no terrains") != std::string::npos);
}
