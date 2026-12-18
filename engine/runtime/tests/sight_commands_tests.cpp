// tilemap.fov and tilemap.line_of_sight: the commands over a Tilemap and a TileMemory (the algorithm is tested in
// engine/physics/tests/test_grid_sight.cpp).
#include <doctest.h>

#include <filesystem>
#include <fstream>

#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/scene/components.h"
#include "fa/scene/tile_memory.h"
#include "fa/scene/tilemap.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1", "name": "Sight Test", "id": "com.example.sighttest",
  "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" },
  "physics": { "fixedHz": 60, "pixelsPerMeter": 100 }
})";

// 1 = wall (solidTiles), 0 = floor. A room with a pillar and a second, closed-off room on the right.
const char* kScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "cam", "name": "Camera", "components": { "Camera": { "clearColor": "#102030" } } },
    { "id": "ground", "name": "Ground", "components": { "Tilemap": {
        "tileSize": [16, 16], "width": 9, "height": 5, "solidTiles": [1],
        "tiles": [ 1,1,1,1,1,1,1,1,1,
                   1,0,0,0,0,0,1,0,1,
                   1,0,0,1,0,0,1,0,1,
                   1,0,0,0,0,0,1,0,1,
                   1,1,1,1,1,1,1,1,1 ] } } },
    { "id": "player", "name": "Player", "components": { "TileMemory": {} } },
    { "id": "plain", "name": "Plain", "components": { "Transform": { "position": [0, 0] } } }
  ]
})";

struct Session {
    stdfs::path dir;
    Engine engine;
    Session() {
        dir = fs::make_temp_dir("fa_sight_test").value();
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
    CommandResult call(const std::string& cmd, const Json& args) { return engine.commands().call(cmd, args); }
};

std::string error_text(const CommandResult& r) {
    if (r.ok) return std::string();
    return r.error.value("code", std::string()) + ": " + r.error.value("message", std::string()) + " | " +
           r.error.value("hint", std::string());
}
bool contains(const std::string& s, const std::string& n) { return s.find(n) != std::string::npos; }

}  // namespace

TEST_CASE("tilemap.fov: the cells in sight, walls included, a closed room stays hidden") {
    Session s;
    auto r = s.call("tilemap.fov", Json::parse(R"({"tilemap":"ground","from":[1,1]})"));
    REQUIRE_MESSAGE(r.ok, error_text(r));
    REQUIRE(r.result["rows"].size() == 5);
    CHECK(r.result["rows"][1].get<std::string>() ==
          "#######..");                                       // the wall at col 6 is seen, the room behind it is not
    CHECK(r.result["rows"][2].get<std::string>()[3] == '#');  // the pillar itself is seen
    CHECK(r.result["window"]["width"] == 9);
    CHECK(r.result["metric"] == "euclidean");
    CHECK(r.result["radius"] == -1);
}

TEST_CASE("tilemap.fov: radius and metric, cells list, option errors") {
    Session s;
    auto r = s.call("tilemap.fov",
                    Json::parse(R"({"tilemap":"ground","from":[2,2],"radius":1,"metric":"manhattan","cells":true})"));
    REQUIRE_MESSAGE(r.ok, error_text(r));
    CHECK(r.result["count"] == 5);  // the viewer, three open neighbours and the pillar at (3,2), which is seen too
    CHECK(r.result["cells"].size() == r.result["count"].get<std::size_t>());
    auto bad = s.call("tilemap.fov", Json::parse(R"({"tilemap":"ground","from":[2,2],"metric":"manhatan"})"));
    REQUIRE_FALSE(bad.ok);
    CHECK(contains(error_text(bad), "manhattan"));
    CHECK(contains(error_text(bad), "/metric"));
    bad = s.call("tilemap.fov", Json::parse(R"({"tilemap":"ground","from":[20,2]})"));
    REQUIRE_FALSE(bad.ok);
    CHECK(contains(error_text(bad), "/from"));
    bad = s.call("tilemap.fov", Json::parse(R"({"tilemap":"ground","from":[2,2],"radious":3})"));
    REQUIRE_FALSE(bad.ok);
    CHECK(contains(error_text(bad), "radius"));
    bad = s.call("tilemap.fov", Json::parse(R"({"tilemap":"plain","from":[0,0]})"));
    REQUIRE_FALSE(bad.ok);
    CHECK(contains(error_text(bad), "no Tilemap"));
    bad = s.call("tilemap.fov", Json::parse(R"({"tilemap":"ground","from":[2,2],"memory":"plain"})"));
    REQUIRE_FALSE(bad.ok);
    CHECK(contains(error_text(bad), "TileMemory"));
    bad = s.call("tilemap.fov", Json::parse(R"({"tilemap":"ground","from":[2,2],"blocking":["x"]})"));
    REQUIRE_FALSE(bad.ok);
    CHECK(contains(error_text(bad), "/blocking/0"));
}

TEST_CASE("tilemap.fov: blocking overrides solidTiles, and the walls it names are the walls") {
    Session s;
    // with nothing blocking the closed room on the right is in sight too
    auto open = s.call("tilemap.fov", Json::parse(R"({"tilemap":"ground","from":[1,1],"blocking":[]})"));
    REQUIRE_MESSAGE(open.ok, error_text(open));
    CHECK(open.result["count"] == 45);
    auto solid = s.call("tilemap.fov", Json::parse(R"({"tilemap":"ground","from":[1,1]})"));
    REQUIRE(solid.ok);
    CHECK(solid.result["count"].get<int>() < 45);
}

TEST_CASE("tilemap.fov: memory marks the explored cells and survives a second look") {
    Session s;
    auto a = s.call("tilemap.fov", Json::parse(R"({"tilemap":"ground","from":[1,1],"radius":2,"memory":"player"})"));
    REQUIRE_MESSAGE(a.ok, error_text(a));
    const int seen = a.result["count"].get<int>();
    CHECK(a.result["memory"]["newlyExplored"] == seen);
    CHECK(a.result["memory"]["explored"] == seen);
    CHECK(a.result["memory"]["total"] == 45);
    CHECK(a.result["memory"]["reset"] == false);
    const TileMemory* mem = s.engine.world().get<TileMemory>(s.engine.world().find("player"));
    REQUIRE(mem);
    CHECK(mem->width == 9);
    CHECK(mem->height == 5);
    CHECK(tile_memory_count(*mem, 9, 5) == std::uint64_t(seen));
    auto b = s.call("tilemap.fov", Json::parse(R"({"tilemap":"ground","from":[1,1],"radius":2,"memory":"player"})"));
    REQUIRE(b.ok);
    CHECK(b.result["memory"]["newlyExplored"] == 0);
    auto c = s.call("tilemap.fov", Json::parse(R"({"tilemap":"ground","from":[5,3],"radius":2,"memory":"player"})"));
    REQUIRE(c.ok);
    CHECK(c.result["memory"]["explored"].get<int>() > seen);
    // without `memory` nothing is written
    auto d = s.call("tilemap.fov", Json::parse(R"({"tilemap":"ground","from":[7,2]})"));
    REQUIRE(d.ok);
    CHECK_FALSE(d.result.contains("memory"));
    // a memory of another map size starts over
    TileMemory* m2 = s.engine.world().get<TileMemory>(s.engine.world().find("player"));
    m2->width = 3;
    m2->height = 3;
    auto e = s.call("tilemap.fov", Json::parse(R"({"tilemap":"ground","from":[1,1],"radius":1,"memory":"player"})"));
    REQUIRE(e.ok);
    CHECK(e.result["memory"]["reset"] == true);
    CHECK(e.result["memory"]["explored"] == e.result["count"]);
}

TEST_CASE("tilemap.line_of_sight: visible, the cells and the first blocker") {
    Session s;
    auto r = s.call("tilemap.line_of_sight", Json::parse(R"({"tilemap":"ground","from":[1,2],"to":[5,2]})"));
    REQUIRE_MESSAGE(r.ok, error_text(r));
    CHECK(r.result["visible"] == false);  // the pillar at (3,2) is in the way
    CHECK(r.result["blocker"] == Json::array({3, 2}));
    CHECK(r.result["cells"].size() == 5);
    CHECK(r.result["distance"] == 4);
    auto v = s.call("tilemap.line_of_sight", Json::parse(R"({"tilemap":"ground","from":[1,1],"to":[5,1]})"));
    REQUIRE(v.ok);
    CHECK(v.result["visible"] == true);
    CHECK(v.result["blocker"].is_null());
    // a wall that is seen is the blocker
    auto w = s.call("tilemap.line_of_sight", Json::parse(R"({"tilemap":"ground","from":[1,1],"to":[3,2]})"));
    REQUIRE(w.ok);
    CHECK(w.result["visible"] == true);
    CHECK(w.result["blocker"] == Json::array({3, 2}));
    // symmetric between open cells, and a radius cuts it
    auto back = s.call("tilemap.line_of_sight", Json::parse(R"({"tilemap":"ground","from":[5,1],"to":[1,1]})"));
    CHECK(back.result["visible"] == true);
    auto far =
        s.call("tilemap.line_of_sight", Json::parse(R"({"tilemap":"ground","from":[1,1],"to":[5,1],"radius":3})"));
    CHECK(far.result["visible"] == false);
    auto bad = s.call("tilemap.line_of_sight", Json::parse(R"({"tilemap":"ground","from":[1,1]})"));
    REQUIRE_FALSE(bad.ok);
    CHECK(contains(error_text(bad), "'to'"));
}
