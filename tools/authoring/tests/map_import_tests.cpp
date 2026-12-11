// scene.import_map: Tiled and LDtk maps become scene files, re-importing keeps what changed in the engine
// (tools/authoring/src/map_import_commands.cpp; the readers are tested in map_read_tests.cpp).
#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <functional>

#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/json.h"
#include "fa/runtime/engine.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/tilemap.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1", "name": "Map Import Test", "id": "com.example.mapimport",
  "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" },
  "physics": { "fixedHz": 60, "pixelsPerMeter": 100 }
})";

const char* kScene = R"({
  "format": "factoria.scene/1",
  "entities": [ { "id": "cam", "name": "Camera", "components": { "Camera": { "clearColor": "#102030" } } } ]
})";

const char* kCoinPrefab = R"({
  "format": "factoria.prefab/1",
  "entity": { "name": "Coin", "tags": ["coin"],
    "components": { "Shape2D": { "shape": "circle", "size": [12, 12], "color": "#ffd700", "layer": 5 },
                   "RigidBody2D": { "type": "static" },
                   "Collider2D": { "shape": "circle", "radius": 6, "isTrigger": true } } } })";

// 4x3 map of 32 px tiles; tile 2 (gid 3) animates, tile 1 (gid 2) is a solid cell.
std::string tiled_map(const std::string& data = "[1,2,0,0, 0,0,3,4, 2,2,2,2]", const std::string& objects = {},
                      const std::string& orientation = "orthogonal", const std::string& image = "../assets/tiles.png",
                      const std::string& opacity = "0.5") {
    const std::string objs = objects.empty()
                                 ? R"({"id":1,"name":"c1","type":"Coin","x":64,"y":32,"width":16,"height":16,
              "properties":[{"name":"layer","type":"int","value":9},{"name":"zzz","type":"string","value":"q"}]},
             {"id":2,"name":"w","type":"Wall","x":0,"y":96,"width":128,"height":8},
             {"id":3,"name":"dbg","type":"Debug","x":1,"y":1,"point":true},
             {"id":4,"name":"spawn","type":"Spawn","x":48,"y":48,"point":true})"
                                 : objects;
    return R"({"type":"map","orientation":")" + orientation +
           R"(","width":4,"height":3,"tilewidth":32,"tileheight":32,"infinite":false,
 "staggeraxis":"y","staggerindex":"odd",
 "tilesets":[{"firstgid":1,"name":"tiles","image":")" +
           image + R"(","imagewidth":128,"imageheight":32,"tilewidth":32,"tileheight":32,
   "tilecount":4,"columns":4,
   "tiles":[{"id":1,"objectgroup":{"type":"objectgroup","objects":[{"id":1,"x":0,"y":0,"width":32,"height":32}]}},
            {"id":2,"animation":[{"tileid":2,"duration":100},{"tileid":3,"duration":200}]}]}],
 "layers":[{"id":1,"name":"Ground","type":"tilelayer","width":4,"height":3,"opacity":)" +
           opacity + R"(,"data":)" + data + R"(},
           {"id":2,"name":"Things","type":"objectgroup","objects":[)" +
           objs + R"(]}]})";
}

struct TempProject {
    stdfs::path dir;
    explicit TempProject(const std::string& name) {
        dir = fs::make_temp_dir("fa_mapimport_" + name).value();
        write("factoria.json", kProject);
        write("scenes/main.scene.json", kScene);
        write("prefabs/coin.prefab.json", kCoinPrefab);
        Image img;
        img.width = 128;
        img.height = 32;
        img.rgba.assign(std::size_t(128) * 32 * 4, 255);
        for (int y = 0; y < 32; ++y)
            for (int x = 0; x < 128; ++x) img.set_pixel(x, y, Color{x / 128.0f, 0, 1, 1});
        std::vector<std::uint8_t> png = encode_png(img);
        stdfs::create_directories(dir / "assets");
        std::ofstream(dir / "assets" / "tiles.png", std::ios::binary)
            .write(reinterpret_cast<const char*>(png.data()), std::streamsize(png.size()));
    }
    ~TempProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void write(const stdfs::path& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    std::string read(const stdfs::path& rel) const {
        std::ifstream in(dir / rel, std::ios::binary);
        return std::string(std::istreambuf_iterator<char>(in), std::istreambuf_iterator<char>());
    }
    bool exists(const stdfs::path& rel) const { return stdfs::exists(dir / rel); }
    Json json(const stdfs::path& rel) const { return Json::parse(read(rel)); }
};

struct Session {
    TempProject project;
    Engine engine;
    explicit Session(const std::string& name) : project(name) {
        EngineConfig cfg;
        cfg.projectDir = project.dir.generic_string();
        cfg.headless = true;
        cfg.hotReload = false;
        // The import writes files and reads the scene back: no GPU. Several Sessions are alive in one case, and two headless
        // engines with a graphics device each abort on Mesa llvmpipe (sokol's one context, a GL error at the next buffer).
        cfg.graphics = false;
        cfg.audioDevice = false;
        std::string err;
        REQUIRE_MESSAGE(engine.init(cfg, nullptr, &err), err);
    }
    ~Session() { engine.shutdown(); }
    CommandResult call(const std::string& cmd, const Json& args) { return engine.commands().call(cmd, args); }
    CommandResult import(Json args) {
        if (!args.contains("scene")) args["scene"] = "scenes/level1.scene.json";
        if (!args.contains("file")) args["file"] = "maps/level1.tmj";
        return call("scene.import_map", args);
    }
};

std::string error_text(const CommandResult& r) {
    if (r.ok) return std::string();
    return r.error.value("message", std::string()) + " | " + r.error.value("hint", std::string());
}
bool contains(const std::string& s, const std::string& needle) { return s.find(needle) != std::string::npos; }

bool any_contains(const Json& list, const std::string& needle) {
    for (const Json& x : list)
        if (contains(x.is_string() ? x.get<std::string>() : x.dump(), needle)) return true;
    return false;
}

// The entity JSON with this id anywhere in a scene file.
Json* find_entity(Json& list, const std::string& id) {
    for (Json& e : list) {
        if (e.value("id", std::string()) == id) return &e;
        if (e.contains("children"))
            if (Json* f = find_entity(e["children"], id)) return f;
    }
    return nullptr;
}
Json* scene_entity(Json& scene, const std::string& id) { return find_entity(scene["entities"], id); }

bool scene_has(const TempProject& p, const std::string& id) {
    Json scene = p.json("scenes/level1.scene.json");
    return scene_entity(scene, id) != nullptr;
}

bool has_entity(const Json& result, const std::string& id, const std::string& action) {
    for (const Json& e : result["entities"])
        if (e["id"] == id && e["action"] == action) return true;
    return false;
}

std::vector<std::int32_t> grid_of(const World& w, const std::string& id) {
    Entity e = w.find_by_id(id);
    REQUIRE(!e.is_null());
    const Tilemap* tm = w.get<Tilemap>(e);
    REQUIRE(tm != nullptr);
    return std::vector<std::int32_t>(tm->tiles.cdata(), tm->tiles.cdata() + tm->tiles.size());
}

void load_scene(World& w, const TempProject& p, const char* rel) {
    LoadReport r = load_scene_file(w, (p.dir / rel).generic_string());
    CHECK(r.error_count() == 0);
}

void write_tiled(const TempProject& p, const std::string& map = tiled_map()) { p.write("maps/level1.tmj", map); }

const Json kCoinMapping = Json::parse(R"({"Coin":{"prefab":"prefabs/coin.prefab.json"},"Debug":{"skip":true}})");

}  // namespace

TEST_CASE("import_map: the command is documented and registered") {
    Session s("docs");
    const CommandInfo* info = s.engine.commands().info("scene.import_map");
    REQUIRE(info != nullptr);
    CHECK_FALSE(info->readOnly);
    CHECK(info->category == "scene");
    CHECK(contains(info->full_description(), "Example"));
    CHECK(contains(info->full_description(), "force"));
    for (const char* prop : {"file", "scene", "level", "into", "mapping", "rootDir", "force", "dryRun"}) {
        REQUIRE_MESSAGE(info->inputSchema["properties"].contains(prop), prop);
        CHECK_MESSAGE(info->inputSchema["properties"][prop].contains("description"), prop);
    }
}

TEST_CASE("import_map: a Tiled map becomes a new scene") {
    Session s("new");
    write_tiled(s.project);
    auto r = s.import(Json{{"mapping", kCoinMapping}});
    REQUIRE_MESSAGE(r.ok, error_text(r));
    CHECK(r.result["saved"] == "scenes/level1.scene.json");
    CHECK(r.result["root"] == "level1");
    CHECK(r.result["counts"]["tilemaps"] == 1);
    CHECK(r.result["counts"]["skippedObjects"] == 1);
    CHECK(s.project.exists("scenes/level1.import.json"));
    // property "layer" went to the prefab's Shape2D, "zzz" has no field
    CHECK(r.result["counts"]["unplacedProperties"] == 1);
    CHECK(r.result["unplacedProperties"][0]["property"] == "zzz");

    World w;
    load_scene(w, s.project, "scenes/level1.scene.json");
    CHECK(grid_of(w, "level1_ground") == std::vector<std::int32_t>{0, 1, -1, -1, -1, -1, 2, 3, 1, 1, 1, 1});
    const Tilemap* tm = w.get<Tilemap>(w.find_by_id("level1_ground"));
    REQUIRE(tm != nullptr);
    CHECK(tm->tileset == "assets/tiles.png");
    CHECK(tm->width == 4);
    CHECK(tm->height == 3);
    CHECK(tm->tileSize.x == 32);
    CHECK(tm->columns == 4);
    CHECK(tm->layer == -10);
    CHECK(tm->color.a == doctest::Approx(0.5f));
    REQUIRE(tm->solidTiles.is_array());
    CHECK(tm->solidTiles.size() == 1);
    REQUIRE(tm->tileAnimations.is_array());
    CHECK(tm->tileAnimations.size() == 1);
    // the parent is the map, the Tilemap its child
    Entity root = w.find_by_id("level1");
    REQUIRE(!root.is_null());
    CHECK(w.parent(w.find_by_id("level1_ground")) == root);

    Json scene = s.project.json("scenes/level1.scene.json");
    Json* coin = scene_entity(scene, "level1_things_c1_1");
    REQUIRE(coin != nullptr);
    CHECK(coin->value("prefab", std::string()) == "prefabs/coin.prefab.json");
    CHECK((*coin)["components"]["Shape2D"]["layer"] == 9);
    CHECK((*coin)["components"]["Transform"]["position"][0] == 72);   // 64 + 16/2
    CHECK((*coin)["components"]["Transform"]["position"][1] == -40);  // y points up
    Json* wall = scene_entity(scene, "level1_things_w_2");
    REQUIRE(wall != nullptr);
    CHECK_FALSE(wall->contains("prefab"));
    CHECK_FALSE((*wall)["components"].contains("Collider2D"));  // only when the mapping asks for it
    CHECK(scene_entity(scene, "level1_things_dbg_3") == nullptr);
    CHECK(scene_entity(scene, "level1_things_spawn_4") != nullptr);
    CHECK(any_contains(r.result["notes"], "no camera"));
}

TEST_CASE("import_map: into an existing scene keeps it, the wildcard mapping adds colliders") {
    Session s("existing");
    write_tiled(s.project);
    Json mapping = Json::parse(R"({"Wall":{"collider":true},"Coin":{"prefab":"prefabs/coin.prefab.json"},
                                   "*":{"collider":true}})");
    auto r = s.import(Json{{"scene", "scenes/main.scene.json"}, {"mapping", mapping}, {"into", "stage"}});
    REQUIRE_MESSAGE(r.ok, error_text(r));
    World w;
    load_scene(w, s.project, "scenes/main.scene.json");
    CHECK(!w.find_by_id("cam").is_null());
    CHECK(!w.find_by_id("stage").is_null());
    Entity wall = w.find_by_id("stage_things_w_2");
    REQUIRE(!wall.is_null());
    CHECK(w.has<Collider2D>(wall));
    // 128 x 8 box, its centre at (64, -100)
    Json scene = s.project.json("scenes/main.scene.json");
    Json* j = scene_entity(scene, "stage_things_w_2");
    REQUIRE(j != nullptr);
    CHECK((*j)["components"]["Collider2D"]["size"][0] == 128);
    CHECK((*j)["components"]["Transform"]["position"][1] == -100);
    // the prefab instance keeps its own collider, the point has none (with a warning)
    Json* spawn = scene_entity(scene, "stage_things_spawn_4");
    REQUIRE(spawn != nullptr);
    CHECK_FALSE((*spawn)["components"].contains("Collider2D"));
    CHECK(any_contains(r.result["warnings"], "point has no size"));
}

TEST_CASE("import_map: dry run writes nothing and reports what a real run reports") {
    Session s("dry");
    write_tiled(s.project);
    auto dry = s.import(Json{{"mapping", kCoinMapping}, {"dryRun", true}});
    REQUIRE_MESSAGE(dry.ok, error_text(dry));
    CHECK(dry.result["dryRun"] == true);
    CHECK_FALSE(s.project.exists("scenes/level1.scene.json"));
    CHECK_FALSE(s.project.exists("scenes/level1.import.json"));
    auto real = s.import(Json{{"mapping", kCoinMapping}});
    REQUIRE_MESSAGE(real.ok, error_text(real));
    CHECK(dry.result["counts"] == real.result["counts"]);
    CHECK(dry.result["entities"] == real.result["entities"]);
}

TEST_CASE("import_map: re-import matrix") {
    Session s("reimport");
    write_tiled(s.project);
    const Json mapping = kCoinMapping;
    auto first = s.import(Json{{"mapping", mapping}});
    REQUIRE_MESSAGE(first.ok, error_text(first));

    // Nothing changed anywhere: nothing happens.
    auto same = s.import(Json{{"mapping", mapping}});
    REQUIRE_MESSAGE(same.ok, error_text(same));
    CHECK(same.result["counts"]["created"] == 0);
    CHECK(same.result["counts"]["updated"] == 0);
    CHECK_MESSAGE(same.result["counts"]["kept"] == 0, same.result["kept"].dump());
    CHECK(same.result["counts"]["removed"] == 0);

    // The engine: tint the ground (also changed in the map below), hand-paint nothing yet, delete the coin, add an entity,
    // move the spawn. The map: another opacity (the ground's colour), the wall moved, the spawn point moved too.
    Json scene = s.project.json("scenes/level1.scene.json");
    scene_entity(scene, "level1_ground")->operator[]("components")["Tilemap"]["color"] = Json::array({1, 0, 0, 1});
    Json* things = scene_entity(scene, "level1_things");
    REQUIRE(things != nullptr);
    Json& kids = (*things)["children"];
    for (std::size_t i = 0; i < kids.size(); ++i)
        if (kids[i]["id"] == "level1_things_c1_1") kids.erase(kids.begin() + std::ptrdiff_t(i)), i = kids.size();
    Json* spawn = scene_entity(scene, "level1_things_spawn_4");
    REQUIRE(spawn != nullptr);
    (*spawn)["components"]["Transform"]["position"] = Json::array({5, 5, 0});
    scene["entities"][0]["children"].push_back(Json{{"id", "mine"}, {"name", "Mine"}, {"components", Json::object()}});
    s.project.write("scenes/level1.scene.json", scene.dump(2));

    write_tiled(s.project, tiled_map("[1,2,0,0, 0,0,3,4, 2,2,2,2]",
                                     R"({"id":1,"name":"c1","type":"Coin","x":64,"y":32,"width":16,"height":16},
                              {"id":2,"name":"w","type":"Wall","x":8,"y":96,"width":128,"height":8},
                              {"id":4,"name":"spawn","type":"Spawn","x":60,"y":60,"point":true})",
                                     "orthogonal", "../assets/tiles.png", "0.25"));
    auto r = s.import(Json{{"mapping", mapping}});
    REQUIRE_MESSAGE(r.ok, error_text(r));
    CHECK(has_entity(r.result, "level1_things_w_2", "updated"));  // changed in the map only
    CHECK(any_contains(r.result["kept"], "level1_ground"));       // changed in both: the engine's value stays
    CHECK(any_contains(r.result["kept"], "Tilemap.color"));
    CHECK(any_contains(r.result["kept"], "level1_things_spawn_4"));
    CHECK(r.result["deletedInEngine"].size() == 1);
    CHECK(r.result["deletedInEngine"][0]["id"] == "level1_things_c1_1");

    Json after = s.project.json("scenes/level1.scene.json");
    CHECK((*scene_entity(after, "level1_things_w_2"))["components"]["Transform"]["position"][0] == 72);  // 8 + 128/2
    CHECK((*scene_entity(after, "level1_ground"))["components"]["Tilemap"]["color"] == Json::array({1, 0, 0, 1}));
    CHECK((*scene_entity(after, "level1_things_spawn_4"))["components"]["Transform"]["position"][0] == 5);
    CHECK(scene_entity(after, "level1_things_c1_1") == nullptr);
    CHECK(scene_entity(after, "mine") != nullptr);

    // force: the map's version wins and the deleted entity comes back.
    auto forced =
        s.import(Json{{"mapping", mapping},
                      {"force", Json::array({"level1_ground", "level1_things_spawn_4", "level1_things_c1_1"})}});
    REQUIRE_MESSAGE(forced.ok, error_text(forced));
    CHECK_MESSAGE(forced.result["kept"].empty(), forced.result["kept"].dump());
    CHECK(forced.result["deletedInEngine"].empty());
    Json again = s.project.json("scenes/level1.scene.json");
    CHECK((*scene_entity(again, "level1_things_spawn_4"))["components"]["Transform"]["position"][0] == 60);
    CHECK(scene_entity(again, "level1_things_c1_1") != nullptr);
    CHECK(scene_entity(again, "mine") != nullptr);
}

TEST_CASE("import_map: objects that left the map are removed only when unchanged; a painted grid is kept whole") {
    Session s("removal");
    write_tiled(s.project);
    auto first = s.import(Json{{"mapping", kCoinMapping}});
    REQUIRE_MESSAGE(first.ok, error_text(first));

    // hand-paint the engine's copy of the grid and move one object the map is about to drop
    Json scene = s.project.json("scenes/level1.scene.json");
    Json& tm = (*scene_entity(scene, "level1_ground"))["components"]["Tilemap"];
    REQUIRE(tm.contains("tiles"));
    tm["tiles"][2] = 3;
    (*scene_entity(scene, "level1_things_spawn_4"))["components"]["Transform"]["position"] = Json::array({1, 2, 0});
    s.project.write("scenes/level1.scene.json", scene.dump(2));

    write_tiled(s.project, tiled_map("[1,1,1,1, 0,0,3,4, 2,2,2,2]",
                                     R"({"id":2,"name":"w","type":"Wall","x":0,"y":96,"width":128,"height":8})"));
    auto r = s.import(Json{{"mapping", kCoinMapping}});
    REQUIRE_MESSAGE(r.ok, error_text(r));
    CHECK(any_contains(r.result["kept"], "grid"));
    CHECK(any_contains(r.result["kept"], "force"));
    CHECK(any_contains(r.result["removed"], "level1_things_c1_1"));  // untouched: removed
    CHECK_FALSE(any_contains(r.result["removed"], "level1_things_spawn_4"));
    CHECK(any_contains(r.result["kept"], "level1_things_spawn_4"));  // moved in the engine: kept
    World w;
    load_scene(w, s.project, "scenes/level1.scene.json");
    CHECK(grid_of(w, "level1_ground")[2] == 3);  // the painted grid stayed as it was
    CHECK(w.find_by_id("level1_things_c1_1").is_null());
    CHECK(!w.find_by_id("level1_things_spawn_4").is_null());

    auto forced = s.import(Json{{"mapping", kCoinMapping}, {"force", Json::array({"Ground"})}});
    REQUIRE_MESSAGE(forced.ok, error_text(forced));
    World w2;
    load_scene(w2, s.project, "scenes/level1.scene.json");
    CHECK(grid_of(w2, "level1_ground") == std::vector<std::int32_t>{0, 0, 0, 0, -1, -1, 2, 3, 1, 1, 1, 1});
}

TEST_CASE("import_map: refusals teach") {
    Session s("refuse");
    write_tiled(s.project, tiled_map("[1,2,0,0, 0,0,3,4, 2,2,2,2]", {}, "staggered"));
    auto hex = s.import(Json::object());
    CHECK_FALSE(hex.ok);
    CHECK(contains(error_text(hex), "orthogonal"));
    CHECK(contains(error_text(hex), "isometric"));
    CHECK_FALSE(s.project.exists("scenes/level1.scene.json"));

    write_tiled(s.project, tiled_map("[1,2,0,0, 0,0,3,4, 2,2,2,2]", {}, "orthogonal", "../../outside.png"));
    auto out = s.import(Json::object());
    CHECK_FALSE(out.ok);
    CHECK(contains(error_text(out), "Copy the image into the project"));
    CHECK_FALSE(s.project.exists("scenes/level1.scene.json"));

    write_tiled(s.project);
    auto bad = s.import(Json{{"mapping", Json::parse(R"({"Coin":{"prefab":"prefabs/coni.prefab.json"}})")}});
    CHECK_FALSE(bad.ok);
    CHECK(contains(error_text(bad), "/mapping/Coin/prefab"));
    CHECK(contains(error_text(bad), "coin.prefab.json"));
    auto unknownKey = s.import(Json{{"mapping", Json::parse(R"({"Coin":{"prefabs":"x"}})")}});
    CHECK_FALSE(unknownKey.ok);
    CHECK(contains(error_text(unknownKey), "/mapping/Coin/prefabs"));
    auto unknownComp = s.import(Json{{"mapping", Json::parse(R"({"Coin":{"components":{"Colider2D":{}}}})")}});
    CHECK_FALSE(unknownComp.ok);
    CHECK(contains(error_text(unknownComp), "Collider2D"));
    auto absolute = s.import(Json{{"file", "/etc/passwd"}});
    CHECK_FALSE(absolute.ok);
    CHECK_FALSE(s.project.exists("scenes/level1.scene.json"));

    // a second map cannot take over an entity another map made
    auto ok = s.import(Json::object());
    REQUIRE_MESSAGE(ok.ok, error_text(ok));
    write_tiled(s.project);
    s.project.write("maps/other.tmj", tiled_map());
    auto clash = s.import(Json{{"file", "maps/other.tmj"}, {"into", "level1"}});
    CHECK_FALSE(clash.ok);
    CHECK(contains(error_text(clash), "into"));
}

TEST_CASE("import_map: paths with spaces and non-ASCII names") {
    Session s("paths");
    s.project.write(stdfs::path(u8"maps/niv el é.tmj"), tiled_map());
    auto r = s.import(Json{{"file", "maps/niv el \xC3\xA9.tmj"}, {"scene", "scenes/ni\xC3\xB1o s.scene.json"}});
    REQUIRE_MESSAGE(r.ok, error_text(r));
    CHECK(s.project.exists(stdfs::path(u8"scenes/niño s.scene.json")));
    CHECK(s.project.exists(stdfs::path(u8"scenes/niño s.import.json")));
    // again: found through the record
    auto again = s.import(Json{{"file", "maps/niv el \xC3\xA9.tmj"}, {"scene", "scenes/ni\xC3\xB1o s.scene.json"}});
    REQUIRE_MESSAGE(again.ok, error_text(again));
    CHECK(again.result["counts"]["created"] == 0);
    CHECK(again.result["counts"]["updated"] == 0);
}

namespace {
const char* kLdtkMap = R"({
 "jsonVersion":"1.5.3","defaultGridSize":16,"externalLevels":false,
 "defs":{
  "layers":[
   {"uid":1,"identifier":"Entities","type":"Entities","gridSize":16},
   {"uid":2,"identifier":"Auto","type":"AutoLayer","gridSize":16,"tilesetDefUid":10,"autoSourceLayerDefUid":3,
    "autoRuleGroups":[{"uid":50,"name":"walls","active":true,"isOptional":false,"rules":[
      {"uid":60,"active":true,"size":3,"pattern":[0,0,0,0,1,0,0,-1000000,0],"tileRectsIds":[[4],[5]],"chance":0.5,"flipX":true,"breakOnMatch":true,
       "xModulo":1,"yModulo":1,"xOffset":0,"yOffset":0,"tileMode":"Single","outOfBoundsValue":0},
      {"uid":61,"active":true,"size":3,"pattern":[0,0,0,0,2,0,0,0,0],"tileRectsIds":[[1]],"checker":"Horizontal"}]}]},
   {"uid":3,"identifier":"Ground","type":"IntGrid","gridSize":16,"tilesetDefUid":10,
    "intGridValues":[{"value":1,"identifier":"wall","color":"#FF0000"},{"value":2,"identifier":"water","color":"#0000FF"}],"autoRuleGroups":[]}
  ],
  "tilesets":[{"uid":10,"identifier":"Tiles","relPath":"../assets/tiles.png","pxWid":128,"pxHei":32,"tileGridSize":16,"spacing":0,"padding":0,"__cWid":8,"__cHei":2}],
  "enums":[]},
 "levels":[
  {"identifier":"Level_0","iid":"aaa","uid":100,"worldX":0,"worldY":0,"pxWid":64,"pxHei":32,
   "layerInstances":[
    {"__identifier":"Entities","__type":"Entities","__cWid":4,"__cHei":2,"__gridSize":16,"layerDefUid":1,"visible":true,"__opacity":1,
     "entityInstances":[{"__identifier":"Player","iid":"e1","width":16,"height":24,"px":[16,32],"__pivot":[0.5,1],"__tags":["hero"],
        "fieldInstances":[{"__identifier":"Layer","__type":"Int","__value":4}]}]},
    {"__identifier":"Auto","__type":"AutoLayer","__cWid":4,"__cHei":2,"__gridSize":16,"__tilesetDefUid":10,"layerDefUid":2,"__opacity":1,"visible":true,
     "autoLayerTiles":[{"px":[0,0],"src":[64,0],"f":0,"t":4},{"px":[48,16],"src":[16,16],"f":3,"t":9}]},
    {"__identifier":"Ground","__type":"IntGrid","__cWid":4,"__cHei":2,"__gridSize":16,"__tilesetDefUid":10,"layerDefUid":3,"visible":true,"__opacity":1,
     "intGridCsv":[1,1,0,2, 0,0,2,2],"autoLayerTiles":[]}]},
  {"identifier":"Level_1","iid":"bbb","uid":101,"worldX":64,"worldY":0,"pxWid":32,"pxHei":32,
   "layerInstances":[{"__identifier":"Ground","__type":"IntGrid","__cWid":2,"__cHei":2,"__gridSize":16,"layerDefUid":3,"visible":true,"intGridCsv":[1,0,0,1],"__opacity":1}]}]})";
}  // namespace

TEST_CASE("import_map: an LDtk level gives logic, rules and untranslated rules") {
    Session s("ldtk");
    s.project.write("maps/a.ldtk", kLdtkMap);
    auto noLevel = s.call("scene.import_map", Json{{"file", "maps/a.ldtk"}, {"scene", "scenes/a.scene.json"}});
    CHECK_FALSE(noLevel.ok);
    CHECK(contains(error_text(noLevel), "Level_1"));
    auto typo = s.call("scene.import_map",
                       Json{{"file", "maps/a.ldtk"}, {"scene", "scenes/a.scene.json"}, {"level", "Level_00"}});
    CHECK_FALSE(typo.ok);
    CHECK(contains(error_text(typo), "Level_0"));

    auto r = s.call("scene.import_map",
                    Json{{"file", "maps/a.ldtk"},
                         {"scene", "scenes/a.scene.json"},
                         {"level", "Level_0"},
                         {"mapping", Json::parse(R"({"Player":{"prefab":"prefabs/coin.prefab.json"}})")}});
    REQUIRE_MESSAGE(r.ok, error_text(r));
    CHECK(r.result["root"] == "level_0");
    World w;
    load_scene(w, s.project, "scenes/a.scene.json");
    Entity ground = w.find_by_id("level_0_ground");
    REQUIRE(!ground.is_null());
    const Tilemap* tm = w.get<Tilemap>(ground);
    REQUIRE(tm != nullptr);
    REQUIRE(tm->logic.size() == 8);
    CHECK(tm->logic.cdata()[3] == 2);
    REQUIRE(tm->rules.is_object());
    CHECK(tm->rules["values"]["wall"] == 1);
    CHECK(tm->rules["values"]["water"] == 2);
    REQUIRE(tm->rules["rules"].size() == 1);
    CHECK(tm->rules["rules"][0]["tiles"] == Json::array({4, 5}));
    CHECK(tm->rules["rules"][0]["mirrorX"] == true);
    // the checker rule has no equivalent
    REQUIRE(r.result["untranslatedRules"].size() == 1);
    CHECK(contains(r.result["untranslatedRules"][0]["reason"].get<std::string>(), "checker"));
    // LDtk's own tiles are kept on the auto layer
    CHECK(grid_of(w, "level_0_auto")[0] == 4);
    // the player's "Layer" property went to the prefab's Shape2D.layer, at its pivot
    Json scene = s.project.json("scenes/a.scene.json");
    Json* p = scene_entity(scene, "level_0_entities_player_1");
    REQUIRE(p != nullptr);
    CHECK((*p)["components"]["Shape2D"]["layer"] == 4);
    CHECK((*p)["components"]["Transform"]["position"][0] == 16);
    CHECK((*p)["components"]["Transform"]["position"][1] == -32);
    CHECK(r.result["checkIssues"].empty());
}

TEST_CASE("import_map: several tilesets, flips and an isometric map") {
    Session s("multi");
    const std::string ts =
        R"("image":"../assets/tiles.png","imagewidth":128,"imageheight":32,"tilewidth":32,"tileheight":32,"tilecount":4,"columns":4)";
    // 2147483649 = tile 0 flipped horizontally; gid 5 is the first tile of the second tileset
    s.project.write(
        "maps/level1.tmj",
        R"({"type":"map","orientation":"isometric","width":2,"height":2,"tilewidth":32,"tileheight":16,"infinite":false,
 "tilesets":[{"firstgid":1,"name":"a",)" +
            ts + R"(},{"firstgid":5,"name":"b",)" + ts + R"(}],
 "layers":[{"id":1,"name":"Ground","type":"tilelayer","width":2,"height":2,"data":[1,5,2147483649,0],"parallaxx":0.25,"parallaxy":0.25}]})");
    auto r = s.import(Json::object());
    REQUIRE_MESSAGE(r.ok, error_text(r));
    CHECK(any_contains(r.result["notes"], "2 tilesets"));
    World w;
    load_scene(w, s.project, "scenes/level1.scene.json");
    CHECK(grid_of(w, "level1_ground_a") == std::vector<std::int32_t>{0, -1, 0 | kTileFlipX, -1});
    CHECK(grid_of(w, "level1_ground_b") == std::vector<std::int32_t>{-1, 0, -1, -1});
    const Tilemap* tm = w.get<Tilemap>(w.find_by_id("level1_ground_a"));
    REQUIRE(tm != nullptr);
    CHECK(tm->projection == TilemapProjection::Isometric);
    CHECK(tm->groundHeight == 16);
    Json scene = s.project.json("scenes/level1.scene.json");
    Json* a = scene_entity(scene, "level1_ground_a");
    REQUIRE(a != nullptr);
    CHECK((*a)["components"]["Transform"]["position"][0] == 32);  // height * tileWidth / 2
    CHECK((*a)["components"]["Parallax"]["factor"] == Json::array({0.25, 0.25}));
    CHECK((*a)["name"] == "Ground (a)");
}

namespace {
// The same map with the ground layer parallax-scrolled.
std::string parallax_map() {
    std::string m = tiled_map();
    const std::string key = R"("type":"tilelayer",)";
    m.replace(m.find(key), key.size(), key + R"("parallaxx":0.25,"parallaxy":0.25,)");
    return m;
}
}  // namespace

TEST_CASE("import_map: a component the map brings after the first import arrives; one added in the engine is kept") {
    Session s("newcomp");
    write_tiled(s.project);
    auto first = s.import(Json::object());
    REQUIRE_MESSAGE(first.ok, error_text(first));

    // The map now gives the ground a parallax and the mapping asks for a collider on walls.
    write_tiled(s.project, parallax_map());
    const Json mapping = Json::parse(R"({"Wall":{"collider":true}})");
    auto second = s.import(Json{{"mapping", mapping}});
    REQUIRE_MESSAGE(second.ok, error_text(second));
    CHECK_MESSAGE(second.result["kept"].empty(), second.result["kept"].dump());
    {
        Json scene = s.project.json("scenes/level1.scene.json");
        Json* ground = scene_entity(scene, "level1_ground");
        REQUIRE(ground != nullptr);
        CHECK((*ground)["components"]["Parallax"]["factor"] == Json::array({0.25, 0.25}));
        Json* wall = scene_entity(scene, "level1_things_w_2");
        REQUIRE(wall != nullptr);
        CHECK((*wall)["components"].contains("Collider2D"));
    }
    // and the third import has nothing to do
    auto third = s.import(Json{{"mapping", mapping}});
    REQUIRE_MESSAGE(third.ok, error_text(third));
    CHECK(third.result["counts"]["updated"] == 0);
    CHECK(third.result["counts"]["kept"] == 0);

    // A component the user added by hand, with the map bringing the same one later: the user's stays.
    Session t("usercomp");
    write_tiled(t.project);
    REQUIRE(t.import(Json::object()).ok);
    Json scene = t.project.json("scenes/level1.scene.json");
    (*scene_entity(scene, "level1_ground"))["components"]["Parallax"] = Json{{"factor", Json::array({0.9, 0.9})}};
    t.project.write("scenes/level1.scene.json", scene.dump(2));
    write_tiled(t.project, parallax_map());
    auto kept = t.import(Json::object());
    REQUIRE_MESSAGE(kept.ok, error_text(kept));
    CHECK(any_contains(kept.result["kept"], "added in the engine"));
    Json after = t.project.json("scenes/level1.scene.json");
    CHECK((*scene_entity(after, "level1_ground"))["components"]["Parallax"]["factor"] == Json::array({0.9, 0.9}));
}

TEST_CASE("import_map: a force entry that matches nothing warns with a suggestion") {
    Session s("forcetypo");
    write_tiled(s.project);
    auto r = s.import(Json{{"force", Json::array({"level1_gorund"})}});
    REQUIRE_MESSAGE(r.ok, error_text(r));
    CHECK(any_contains(r.result["warnings"], "level1_gorund"));
    CHECK(any_contains(r.result["warnings"], "level1_ground"));
}

TEST_CASE("import_map: a component the map stops bringing is removed when unchanged, kept when changed") {
    // unchanged: removed and listed
    Session s("compgone");
    write_tiled(s.project, parallax_map());
    REQUIRE(s.import(Json::object()).ok);
    {
        Json scene = s.project.json("scenes/level1.scene.json");
        REQUIRE((*scene_entity(scene, "level1_ground"))["components"].contains("Parallax"));
    }
    write_tiled(s.project);
    auto gone = s.import(Json::object());
    REQUIRE_MESSAGE(gone.ok, error_text(gone));
    CHECK(any_contains(gone.result["removed"], "Parallax"));
    CHECK(gone.result["kept"].empty());
    {
        Json scene = s.project.json("scenes/level1.scene.json");
        CHECK_FALSE((*scene_entity(scene, "level1_ground"))["components"].contains("Parallax"));
    }
    // and the next import has nothing to do
    auto again = s.import(Json::object());
    REQUIRE(again.ok);
    CHECK(again.result["removed"].empty());

    // changed in the engine: kept, with the way to remove it; `force` removes it
    Session t("compchanged");
    write_tiled(t.project, parallax_map());
    REQUIRE(t.import(Json::object()).ok);
    Json scene = t.project.json("scenes/level1.scene.json");
    (*scene_entity(scene, "level1_ground"))["components"]["Parallax"]["factor"] = Json::array({0.9, 0.9});
    t.project.write("scenes/level1.scene.json", scene.dump(2));
    write_tiled(t.project);
    auto kept = t.import(Json::object());
    REQUIRE_MESSAGE(kept.ok, error_text(kept));
    CHECK(any_contains(kept.result["kept"], "Parallax"));
    CHECK(any_contains(kept.result["kept"], "force"));
    {
        Json after = t.project.json("scenes/level1.scene.json");
        CHECK((*scene_entity(after, "level1_ground"))["components"].contains("Parallax"));
    }
    auto forced = t.import(Json{{"force", Json::array({"level1_ground"})}});
    REQUIRE_MESSAGE(forced.ok, error_text(forced));
    CHECK(any_contains(forced.result["removed"], "Parallax"));
    Json after = t.project.json("scenes/level1.scene.json");
    CHECK_FALSE((*scene_entity(after, "level1_ground"))["components"].contains("Parallax"));
}

TEST_CASE("import_map: a component the user removed stays removed; an import record without its scene is ignored") {
    Session s("userremoved");
    write_tiled(s.project, parallax_map());
    REQUIRE(s.import(Json::object()).ok);
    Json scene = s.project.json("scenes/level1.scene.json");
    (*scene_entity(scene, "level1_ground"))["components"].erase("Parallax");
    s.project.write("scenes/level1.scene.json", scene.dump(2));
    auto r = s.import(Json::object());
    REQUIRE_MESSAGE(r.ok, error_text(r));
    CHECK(any_contains(r.result["kept"], "Parallax"));  // listed, not added again
    Json after = s.project.json("scenes/level1.scene.json");
    CHECK_FALSE((*scene_entity(after, "level1_ground"))["components"].contains("Parallax"));

    // the scene is gone, the record is not: a new scene is made, nothing counts as deleted in the engine
    stdfs::remove(s.project.dir / "scenes" / "level1.scene.json");
    REQUIRE(s.project.exists("scenes/level1.import.json"));
    auto fresh = s.import(Json::object());
    REQUIRE_MESSAGE(fresh.ok, error_text(fresh));
    CHECK(fresh.result["deletedInEngine"].empty());
    CHECK(fresh.result["counts"]["created"].get<int>() >= 3);
    CHECK(any_contains(fresh.result["warnings"], "was ignored"));
    Json scene2 = s.project.json("scenes/level1.scene.json");
    CHECK(scene_entity(scene2, "level1_ground") != nullptr);
}

TEST_CASE("import_map: force by layer name does not overwrite the objects of an object layer") {
    Session s("forcelayer");
    write_tiled(s.project);
    REQUIRE(s.import(Json::object()).ok);
    Json scene = s.project.json("scenes/level1.scene.json");
    (*scene_entity(scene, "level1_things_spawn_4"))["components"]["Transform"]["position"] = Json::array({5, 5, 0});
    s.project.write("scenes/level1.scene.json", scene.dump(2));
    // "Things" is the object layer: it names the group, not each object
    auto layer = s.import(Json{{"force", Json::array({"Things"})}});
    REQUIRE_MESSAGE(layer.ok, error_text(layer));
    CHECK(any_contains(layer.result["kept"], "level1_things_spawn_4"));
    {
        Json now = s.project.json("scenes/level1.scene.json");
        CHECK((*scene_entity(now, "level1_things_spawn_4"))["components"]["Transform"]["position"][0] == 5);
    }
    CHECK(layer.result["warnings"].empty());  // the entry matched something
    // the object's own id overwrites it
    auto own = s.import(Json{{"force", Json::array({"level1_things_spawn_4"})}});
    REQUIRE_MESSAGE(own.ok, error_text(own));
    Json after = s.project.json("scenes/level1.scene.json");
    CHECK((*scene_entity(after, "level1_things_spawn_4"))["components"]["Transform"]["position"][0] == 48);
}

TEST_CASE("import_map: a prefab that changes is kept, or replaced with force and the lost children are listed") {
    Session s("prefabchange");
    write_tiled(s.project);
    REQUIRE(s.import(Json{{"mapping", Json::parse(R"({"Debug":{"skip":true}})")}}).ok);  // Coin is a plain entity
    Json scene = s.project.json("scenes/level1.scene.json");
    (*scene_entity(scene, "level1_things_c1_1"))["children"] =
        Json::array({Json{{"id", "coin_hat"}, {"name", "Hat"}, {"components", Json::object()}}});
    s.project.write("scenes/level1.scene.json", scene.dump(2));

    auto kept = s.import(Json{{"mapping", kCoinMapping}});
    REQUIRE_MESSAGE(kept.ok, error_text(kept));
    CHECK(any_contains(kept.result["kept"], "prefabs/coin.prefab.json"));
    CHECK(scene_has(s.project, "coin_hat"));

    auto dry =
        s.import(Json{{"mapping", kCoinMapping}, {"force", Json::array({"level1_things_c1_1"})}, {"dryRun", true}});
    REQUIRE_MESSAGE(dry.ok, error_text(dry));
    CHECK(any_contains(dry.result["notes"], "coin_hat"));
    CHECK(scene_has(s.project, "coin_hat"));

    auto forced = s.import(Json{{"mapping", kCoinMapping}, {"force", Json::array({"level1_things_c1_1"})}});
    REQUIRE_MESSAGE(forced.ok, error_text(forced));
    CHECK(forced.result["counts"]["recreated"] == 1);
    CHECK(any_contains(forced.result["notes"], "coin_hat"));
    CHECK(!scene_has(s.project, "coin_hat"));
}

TEST_CASE(
    "import_map: a corrupt record or a scene with load errors is refused; a dry run of a re-import writes nothing") {
    Session s("refusals2");
    write_tiled(s.project);
    REQUIRE(s.import(Json::object()).ok);
    const std::string sceneText = s.project.read("scenes/level1.scene.json");

    s.project.write("scenes/level1.import.json", "{ not json");
    auto corrupt = s.import(Json::object());
    CHECK_FALSE(corrupt.ok);
    CHECK(contains(error_text(corrupt), "import record"));
    CHECK(s.project.read("scenes/level1.scene.json") == sceneText);

    // a valid record again (the first import's), then a scene that does not load cleanly
    stdfs::remove(s.project.dir / "scenes" / "level1.import.json");
    s.project.write("scenes/level1.scene.json",
                    R"({"format":"factoria.scene/1","entities":[{"id":"a","components":{"NoSuchComponent":{}}}]})");
    auto broken = s.import(Json::object());
    CHECK_FALSE(broken.ok);
    CHECK(contains(error_text(broken), "load error"));

    // a dry run of a re-import with a changed map writes neither the scene nor the record
    Session t("dryreimport");
    write_tiled(t.project);
    REQUIRE(t.import(Json::object()).ok);
    const std::string before = t.project.read("scenes/level1.scene.json");
    const std::string lockBefore = t.project.read("scenes/level1.import.json");
    write_tiled(t.project, tiled_map("[1,1,1,1, 0,0,3,4, 2,2,2,2]"));
    auto dry = t.import(Json{{"dryRun", true}});
    REQUIRE_MESSAGE(dry.ok, error_text(dry));
    CHECK(dry.result["counts"]["updated"].get<int>() >= 1);
    CHECK(t.project.read("scenes/level1.scene.json") == before);
    CHECK(t.project.read("scenes/level1.import.json") == lockBefore);
}

TEST_CASE(
    "import_map: the hint of an object deleted in the engine names its id, and force with that name creates it again") {
    Session s("deletedhint");
    write_tiled(s.project);
    REQUIRE(s.import(Json::object()).ok);
    Json scene = s.project.json("scenes/level1.scene.json");
    std::function<void(Json&)> drop = [&](Json& list) {
        for (std::size_t i = 0; i < list.size(); ++i) {
            if (list[i].value("id", std::string()) == "level1_things_spawn_4") {
                list.erase(i);
                return;
            }
            if (list[i].contains("children")) drop(list[i]["children"]);
        }
    };
    drop(scene["entities"]);
    REQUIRE(scene_entity(scene, "level1_things_spawn_4") == nullptr);
    s.project.write("scenes/level1.scene.json", scene.dump(2));
    auto r = s.import(Json::object());
    REQUIRE_MESSAGE(r.ok, error_text(r));
    REQUIRE(r.result["deletedInEngine"].size() == 1);
    const std::string hint = r.result["deletedInEngine"][0]["hint"].get<std::string>();
    CHECK(hint.find("\"level1_things_spawn_4\"") != std::string::npos);
    CHECK(hint.find("Things") == std::string::npos);
    auto forced = s.import(Json{{"force", Json::array({"level1_things_spawn_4"})}});
    REQUIRE_MESSAGE(forced.ok, error_text(forced));
    CHECK(forced.result["deletedInEngine"].empty());
    CHECK(forced.result["warnings"].empty());
    Json after = s.project.json("scenes/level1.scene.json");
    CHECK(scene_entity(after, "level1_things_spawn_4") != nullptr);
}
