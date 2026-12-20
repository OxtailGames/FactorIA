// TileMemory: run-length storage of the explored cells of a Tilemap (fa/scene/tile_memory.h).
#include <doctest.h>

#include "fa/core/reflect.h"
#include "fa/scene/components.h"
#include "fa/scene/tile_memory.h"

using namespace fa;

TEST_CASE("TileMemory: encode and decode round-trip as run lengths") {
    TileMemory m;
    std::vector<std::uint8_t> mask = {1, 1, 1, 1, 1, 0, 0, 0};  // 4 x 2: the top row and the first cell below
    tile_memory_encode(m, 4, 2, mask);
    REQUIRE(m.runs.size() == 3);
    CHECK(std::as_const(m.runs)[0] == 0);
    CHECK(std::as_const(m.runs)[1] == 5);
    CHECK(std::as_const(m.runs)[2] == 3);
    CHECK(tile_memory_fits(m, 4, 2));
    CHECK(tile_memory_decode(m, 4, 2) == mask);
    CHECK(tile_memory_count(m, 4, 2) == 5);
    mask = {0, 1, 0, 0, 1, 1, 0, 1};
    tile_memory_encode(m, 4, 2, mask);
    CHECK(tile_memory_decode(m, 4, 2) == mask);
    CHECK(tile_memory_count(m, 4, 2) == 4);
    // all seen is one run, nothing seen stores nothing
    tile_memory_encode(m, 4, 2, std::vector<std::uint8_t>(8, 1));
    CHECK(m.runs.size() == 2);
    tile_memory_encode(m, 4, 2, std::vector<std::uint8_t>(8, 0));
    CHECK(m.runs.empty());
    CHECK(tile_memory_decode(m, 4, 2) == std::vector<std::uint8_t>(8, 0));
}

TEST_CASE("TileMemory: a stale or malformed memory reads as nothing explored") {
    TileMemory m;
    tile_memory_encode(m, 4, 2, {1, 0, 0, 0, 0, 0, 0, 1});
    CHECK(tile_memory_fits(m, 4, 2));
    CHECK_FALSE(tile_memory_fits(m, 2, 4));  // same cell count, other shape
    CHECK_FALSE(tile_memory_fits(m, 5, 2));
    CHECK(tile_memory_count(m, 5, 2) == 0);
    CHECK(tile_memory_decode(m, 5, 2) == std::vector<std::uint8_t>(10, 0));
    TileMemory bad;
    bad.width = 4;
    bad.height = 2;
    const std::int32_t runs[] = {0, 9};
    bad.runs.assign(runs, 2);
    CHECK_FALSE(tile_memory_fits(bad, 4, 2));
    const std::int32_t neg[] = {-1, 9};
    bad.runs.assign(neg, 2);
    CHECK_FALSE(tile_memory_fits(bad, 4, 2));
    CHECK(tile_memory_decode(bad, 4, 2) == std::vector<std::uint8_t>(8, 0));
    CHECK_FALSE(tile_memory_fits(m, 0, 0));
}

TEST_CASE("TileMemory: the component is registered with documented fields") {
    ensure_builtin_components();
    const TypeInfo* t = TypeRegistry::global().find("TileMemory");
    REQUIRE(t);
    CHECK_FALSE(t->doc.empty());
    for (const char* f : {"width", "height", "runs"}) {
        bool found = false;
        for (const FieldInfo& fi : t->fields)
            if (fi.name == f) {
                found = true;
                CHECK_FALSE(fi.doc.empty());
            }
        CHECK(found);
    }
}
