// tilemap.from_map (M112 P3): a 2D overworld Tilemap from a painted elevation: biomes, terrains, retiling, one undo, dryRun, errors.
#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <string>

#include "fa/authoring/authoring.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/runtime/engine.h"
#include "fa/scene/autotile.h"
#include "fa/scene/tilemap.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

struct Project {
    stdfs::path dir;
    Engine e;
    Project() {
        authoring::install();
        dir = fs::make_temp_dir("fa_tilefrommap").value();
        write(
            "factoria.json",
            R"({"format":"factoria.project/1","name":"FromMap","id":"com.example.frommap","mainScene":"scenes/main.scene.json",
                  "display":{"width":320,"height":180}})");
        write("scenes/main.scene.json", R"({"format": "factoria.scene/1", "entities": []})");
        // 8 x 8: the west half low (0.1), the east half 0.7, the two top cells of the east edge peaks (1.0)
        GrayImage16 img;
        img.width = 8;
        img.height = 8;
        img.samples.assign(64, 0);
        for (int r = 0; r < 8; ++r)
            for (int c = 0; c < 8; ++c)
                img.samples[std::size_t(r) * 8 + std::size_t(c)] = c < 4 ? 6554 : (c == 7 && r < 2 ? 65535 : 45875);
        const auto png = encode_png_gray16(img);
        stdfs::create_directories(dir / "assets/maps");
        std::ofstream(dir / "assets/maps/m.png", std::ios::binary)
            .write(reinterpret_cast<const char*>(png.data()), std::streamsize(png.size()));
        write("assets/maps/m.biomes.json",
              R"({"format":"factoria.biomes/1","biomes":[
                   {"name":"peak","minHeight":0.9},
                   {"name":"sea","maxHeight":0.5,"tilemapTerrain":"water"},
                   {"name":"land","tilemapTerrain":"grass"}]})");
        write(
            "assets/maps/m.worldmap.json",
            R"({"format":"factoria.worldmap/1","elevation":"assets/maps/m.png","biomes":"assets/maps/m.biomes.json"})");
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        c.memoryStorage = true;
        std::string err;
        REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
        std::string empty = "[-1";
        for (int i = 1; i < 64; ++i) empty += ",-1";
        empty += "]";
        ok("scene.spawn",
           R"({"id":"map","components":{"Tilemap":{"width":8,"height":8,"tileSize":[16,16],"tiles":)" + empty +
               R"(,"terrains":[{"name":"water","mode":"blob47","first":0},{"name":"grass","mode":"blob47","first":100}]}}})");
    }
    ~Project() {
        e.shutdown();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void write(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    CommandResult call(const char* name, const std::string& args) { return e.commands().call(name, Json::parse(args)); }
    Json ok(const char* name, const std::string& args) {
        auto r = call(name, args);
        REQUIRE_MESSAGE(r.ok, name << " " << args << " -> " << r.error.dump());
        return r.result;
    }
    std::string refused(const char* name, const std::string& args) {
        auto r = call(name, args);
        REQUIRE_MESSAGE(!r.ok, name << " " << args << " was accepted");
        return r.error.dump();
    }
    std::vector<int> tiles() {
        Entity ent = e.world().find_by_id("map");
        const Tilemap& tm = *e.world().get<Tilemap>(ent);
        std::vector<int> out;
        for (int r = 0; r < 8; ++r)
            for (int c = 0; c < 8; ++c) out.push_back(tilemap_tile_at(tm, tilemap_size(tm), c, r));
        return out;
    }
};

bool contains(const std::string& s, const std::string& part) { return s.find(part) != std::string::npos; }

}  // namespace

TEST_CASE("tilemap.from_map paints the biomes' terrains, counts them and leaves a biome without a terrain alone") {
    Project p;
    const Json r = p.ok("tilemap.from_map", R"({"entity":"map","map":"assets/maps/m.worldmap.json"})");
    CHECK(r["width"] == 8);
    CHECK(r["height"] == 8);
    CHECK(r["terrains"]["water"] == 32);
    CHECK(r["terrains"]["grass"] == 30);
    CHECK(r["biomes"]["peak"] == 2);
    CHECK(r["untouchedBiomes"]["peak"] == 2);
    CHECK(r["filled"] == 62);
    const auto t = p.tiles();
    // the two peak cells (column 7, rows 0 and 1) stay empty; west is water, east grass; row 0 is the top
    CHECK(t[7] == -1);
    CHECK(t[15] == -1);
    const auto terrains = *parse_terrains(
        Json::parse(R"([{"name":"water","mode":"blob47","first":0},{"name":"grass","mode":"blob47","first":100}])"));
    CHECK(terrain_of_tile(terrains, t[0]).terrain == "water");
    CHECK(terrain_of_tile(terrains, t[6]).terrain == "grass");
    CHECK(terrain_of_tile(terrains, t[7 * 8 + 3]).terrain == "water");
    CHECK(t[3] != t[2]);  // the coast was retiled: the shore column differs from the sea's inside
}

TEST_CASE("tilemap.from_map is deterministic, takes the pictures directly, and offsets with origin") {
    Project p;
    p.ok("tilemap.from_map", R"({"entity":"map","map":"assets/maps/m.worldmap.json"})");
    const auto first = p.tiles();
    p.ok("tilemap.fill", R"({"id":"map","value":-1,"rect":{"col":0,"row":0,"w":8,"h":8}})");
    p.ok("tilemap.from_map",
         R"({"entity":"map","elevation":"assets/maps/m.png","biomes":"assets/maps/m.biomes.json"})");
    CHECK(p.tiles() == first);
    p.ok("tilemap.fill", R"({"id":"map","value":-1,"rect":{"col":0,"row":0,"w":8,"h":8}})");
    const Json r = p.ok("tilemap.from_map",
                        R"({"entity":"map","map":"assets/maps/m.worldmap.json","width":4,"height":4,"origin":[6,6]})");
    CHECK(r["cells"] == 16);
    CHECK(r["filled"] == 4);
    CHECK(r["outside"] == 11);  // 4 inside, 1 peak cell (no terrain)
}

TEST_CASE("tilemap.from_map is one undo and dryRun writes nothing") {
    Project p;
    const auto empty = p.tiles();
    const Json dry = p.ok("tilemap.from_map", R"({"entity":"map","map":"assets/maps/m.worldmap.json","dryRun":true})");
    CHECK(dry["dryRun"] == true);
    CHECK(dry["terrains"]["water"] == 32);
    CHECK(dry["undo"].size() == 0);
    CHECK(p.tiles() == empty);
    const Json r = p.ok("tilemap.from_map", R"({"entity":"map","map":"assets/maps/m.worldmap.json"})");
    CHECK(r["changed"] == dry["changed"]);
    REQUIRE(r["undo"].size() == 1);
    const std::string line = r["undo"][0].get<std::string>();
    const auto space = line.find(' ');
    p.ok(line.substr(0, space).c_str(), line.substr(space + 1));
    CHECK(p.tiles() == empty);
}

TEST_CASE("tilemap.from_map errors teach") {
    Project p;
    CHECK(contains(p.refused("tilemap.from_map", R"({"entity":"map"})"), "neither /map nor /elevation"));
    CHECK(contains(p.refused("tilemap.from_map", R"({"entity":"map","map":"a.worldmap.json","elevation":"a.png"})"),
                   "both /map and /elevation"));
    CHECK(
        contains(p.refused("tilemap.from_map", R"({"entity":"map","elevation":"assets/maps/none.png"})"), "none.png"));
    CHECK(contains(p.refused("tilemap.from_map", R"({"entity":"map","elevation":"assets/maps/m.png","width":0})"),
                   "/width"));
    CHECK(
        contains(p.refused("tilemap.from_map", R"({"entity":"nothing","elevation":"assets/maps/m.png"})"), "nothing"));
    // a biome naming a terrain the Tilemap lacks
    p.write("assets/maps/typo.biomes.json",
            R"({"format":"factoria.biomes/1","biomes":[{"name":"land","tilemapTerrain":"gras"}]})");
    const std::string typo =
        p.refused("tilemap.from_map",
                  R"({"entity":"map","elevation":"assets/maps/m.png","biomes":"assets/maps/typo.biomes.json"})");
    CHECK(contains(typo, "/biomes/0/tilemapTerrain"));
    CHECK(contains(typo, "grass"));
    CHECK(p.tiles() == std::vector<int>(64, -1));
}

TEST_CASE("tilemap.from_map: rainfall, seed, width 1, a negative origin, no terrains and the cell limit") {
    Project p;
    // Rainfall: a black picture dries every cell, a white one does not.
    p.write("assets/maps/r.biomes.json",
            R"({"format":"factoria.biomes/1","biomes":[
                 {"name":"dry","maxMoisture":0.2,"tilemapTerrain":"water"},
                 {"name":"wet","tilemapTerrain":"grass"}]})");
    for (const char* name : {"black", "white"}) {
        GrayImage16 img;
        img.width = 8;
        img.height = 8;
        img.samples.assign(64, std::string(name) == "white" ? 65535 : 0);
        const auto png = encode_png_gray16(img);
        std::ofstream(p.dir / (std::string("assets/maps/") + name + ".png"), std::ios::binary)
            .write(reinterpret_cast<const char*>(png.data()), std::streamsize(png.size()));
    }
    const std::string base = R"({"entity":"map","elevation":"assets/maps/m.png","biomes":"assets/maps/r.biomes.json")";
    const Json dry = p.ok("tilemap.from_map", base + R"(,"rainfall":"assets/maps/black.png"})");
    CHECK(dry["biomes"]["dry"] == 64);
    const Json wet = p.ok("tilemap.from_map", base + R"(,"rainfall":"assets/maps/white.png","dryRun":true})");
    CHECK(wet["biomes"].contains("wet"));

    // The seed is read (and 0 .. 2147483647 are the values it takes).
    const Json s1 = p.ok("tilemap.from_map", base + R"(,"seed":1,"dryRun":true})");
    const Json s1b = p.ok("tilemap.from_map", base + R"(,"seed":1,"dryRun":true})");
    CHECK(s1["biomes"] == s1b["biomes"]);
    const std::string bigSeed = p.refused("tilemap.from_map", base + R"(,"seed":2147483648})");
    CHECK(contains(bigSeed, "/seed"));
    CHECK(contains(bigSeed, "2147483647"));  // the message names the largest seed

    // A region of one cell has no first and last pixel to sit on: 2 is the least, with a hint.
    const std::string one = p.refused("tilemap.from_map", base + R"(,"width":1})");
    CHECK(contains(one, "/width"));
    CHECK(contains(one, "hint"));

    // A negative origin puts the region's top-left cell off the map: its other cells are inside.
    p.ok("tilemap.fill", R"({"id":"map","value":-1,"rect":{"col":0,"row":0,"w":8,"h":8}})");
    const Json neg =
        p.ok("tilemap.from_map", R"({"entity":"map","map":"assets/maps/m.worldmap.json","origin":[-4,-4]})");
    CHECK(neg["origin"] == Json::array({-4, -4}));
    CHECK(neg["outside"].get<int>() >= 40);  // 48 cells are off the map; the peak ones count as untouched
    CHECK(neg["filled"].get<int>() <= 16);

    // A Tilemap with no terrains: an error that says what to add.
    p.ok("scene.spawn", R"({"id":"bare","components":{"Tilemap":{"width":8,"height":8,"tileSize":[16,16]}}})");
    const std::string bare = p.refused("tilemap.from_map", R"({"entity":"bare","map":"assets/maps/m.worldmap.json"})");
    CHECK(contains(bare, "no terrains"));
    CHECK(contains(bare, "tilemap.set_terrains"));

    // More cells than one write takes.
    const std::string big =
        p.refused("tilemap.from_map", R"({"entity":"map","elevation":"assets/maps/m.png","width":1025,"height":1024})");
    CHECK(contains(big, "/width"));
    CHECK(contains(big, "1048576"));
}
