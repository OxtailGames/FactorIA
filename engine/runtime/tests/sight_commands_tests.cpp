// tilemap.fov and tilemap.line_of_sight: the commands over a Tilemap and a TileMemory (the algorithm is tested in
// engine/physics/tests/test_grid_sight.cpp).
#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <string>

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
    { "id": "big", "name": "Big", "components": { "Tilemap": { "tileSize": [16, 16], "width": 200, "height": 100, "tiles": [BIGTILES] } } },
    GATEENTITY
    { "id": "player", "name": "Player", "components": { "TileMemory": {} } },
    { "id": "plain", "name": "Plain", "components": { "Transform": { "position": [0, 0] } } }
  ]
})";

// A Tilemap with a wrong entry in solidTiles: only the tests that need it ask for it (it logs an ERROR when the scene loads).
const char* kGateEntity = R"({ "id": "gate", "name": "Gate", "components": { "Tilemap": {
        "tileSize": [16, 16], "width": 3, "height": 1, "tiles": [0, 1, 0], "solidTiles": [1, "x"] } } },)";

struct Session {
    stdfs::path dir;
    Engine engine;
    explicit Session(bool withGate = false) {
        dir = fs::make_temp_dir("fa_sight_test").value();
        write("factoria.json", kProject);
        std::string scene = kScene;
        std::string tiles = "-1";  // 200 x 100 empty cells
        for (int i = 1; i < 200 * 100; ++i) tiles += ",-1";
        scene.replace(scene.find("BIGTILES"), 8, tiles);
        scene.replace(scene.find("GATEENTITY"), 10, withGate ? kGateEntity : "");
        write("scenes/main.scene.json", scene);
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

TEST_CASE("tilemap.fov: radius 0 sees only the viewer; chebyshev is a square, euclidean a disc") {
    Session s;
    auto zero = s.call("tilemap.fov", Json::parse(R"({"tilemap":"ground","from":[1,1],"radius":0})"));
    REQUIRE_MESSAGE(zero.ok, error_text(zero));
    CHECK(zero.result["count"] == 1);
    CHECK(zero.result["window"]["width"] == 1);
    auto sq = s.call("tilemap.fov",
                     Json::parse(R"({"tilemap":"ground","from":[1,1],"radius":2,"metric":"chebyshev","blocking":[]})"));
    auto disc =
        s.call("tilemap.fov",
               Json::parse(R"({"tilemap":"ground","from":[1,1],"radius":2,"metric":"euclidean","blocking":[]})"));
    REQUIRE(sq.ok);
    REQUIRE(disc.ok);
    CHECK(sq.result["count"] == 16);    // cols 0..3 x rows 0..3
    CHECK(disc.result["count"] == 11);  // the corners and the cells at (2,1) and (1,2) of the viewer are too far
}

TEST_CASE("tilemap.fov: rows are left out above 16384 cells and cells are cut at 4096") {
    Session s;
    auto r = s.call("tilemap.fov", Json::parse(R"({"tilemap":"big","from":[0,0],"cells":true})"));
    REQUIRE_MESSAGE(r.ok, error_text(r));
    CHECK(r.result["rowsOmitted"] == true);
    CHECK_FALSE(r.result.contains("rows"));
    CHECK(r.result["count"] == 20000);
    CHECK(r.result["cells"].size() == 4096);
    CHECK(r.result["cellsTruncated"] == true);
    auto small = s.call("tilemap.fov", Json::parse(R"({"tilemap":"big","from":[0,0],"radius":10,"cells":true})"));
    REQUIRE(small.ok);
    CHECK_FALSE(small.result.contains("rowsOmitted"));
    CHECK(small.result["rows"].size() == 11);
    CHECK_FALSE(small.result.contains("cellsTruncated"));
}

TEST_CASE("tilemap.fov: a memory of the right size but malformed starts over and is rewritten") {
    Session s;
    TileMemory* mem = s.engine.world().get<TileMemory>(s.engine.world().find("player"));
    REQUIRE(mem);
    const std::int32_t bad[] = {3, 3};  // adds up to 6, not 45
    mem->width = 9;
    mem->height = 5;
    mem->runs.assign(bad, 2);
    auto r = s.call("tilemap.fov", Json::parse(R"({"tilemap":"ground","from":[1,1],"radius":1,"memory":"player"})"));
    REQUIRE_MESSAGE(r.ok, error_text(r));
    CHECK(r.result["memory"]["reset"] == true);
    CHECK(r.result["memory"]["explored"] == r.result["count"]);
    mem = s.engine.world().get<TileMemory>(s.engine.world().find("player"));
    CHECK(tile_memory_fits(*mem, 9, 5));
    CHECK(tile_memory_count(*mem, 9, 5) == r.result["count"].get<std::uint64_t>());
}

TEST_CASE("tilemap.fov: blocking accepts -1 (empty cells block) and names the entry that is wrong") {
    Session s;
    // no cell of `ground` is empty (-1), so nothing blocks: the closed room is in sight too
    auto all = s.call("tilemap.fov", Json::parse(R"({"tilemap":"ground","from":[1,1],"blocking":[-1]})"));
    REQUIRE_MESSAGE(all.ok, error_text(all));
    CHECK(all.result["count"] == 45);
    auto bad = s.call("tilemap.fov", Json::parse(R"({"tilemap":"ground","from":[1,1],"blocking":[1,-2]})"));
    REQUIRE_FALSE(bad.ok);
    CHECK(contains(error_text(bad), "/blocking/1"));
}

TEST_CASE("tilemap.fov: a wrong entry of Tilemap.solidTiles is named by its own pointer") {
    Session s(true);
    auto bad = s.call("tilemap.fov", Json::parse(R"({"tilemap":"gate","from":[0,0]})"));
    REQUIRE_FALSE(bad.ok);
    const std::string t = error_text(bad);
    CHECK(contains(t, "/components/Tilemap/solidTiles/"));
    CHECK_FALSE(contains(t, "/blocking/"));
    auto ok =
        s.call("tilemap.line_of_sight", Json::parse(R"({"tilemap":"gate","from":[0,0],"to":[2,0],"blocking":[1]})"));
    REQUIRE_MESSAGE(ok.ok, error_text(ok));
    CHECK(ok.result["blocker"] == Json::array({1, 0}));
}

TEST_CASE("tilemap.line_of_sight: a long line finds the blocker; both directions agree") {
    Session s(true);
    auto fwd =
        s.call("tilemap.line_of_sight", Json::parse(R"({"tilemap":"big","from":[0,0],"to":[199,99],"blocking":[-1]})"));
    REQUIRE_MESSAGE(fwd.ok, error_text(fwd));
    CHECK(fwd.result["blocker"] ==
          Json::array({1, 0}));  // every cell is empty (-1) and blocks: the first cell after the start
    auto a =
        s.call("tilemap.line_of_sight", Json::parse(R"({"tilemap":"gate","from":[0,0],"to":[2,0],"blocking":[1]})"));
    auto b =
        s.call("tilemap.line_of_sight", Json::parse(R"({"tilemap":"gate","from":[2,0],"to":[0,0],"blocking":[1]})"));
    REQUIRE(a.ok);
    REQUIRE(b.ok);
    CHECK(a.result["blocker"] == b.result["blocker"]);
    CHECK(a.result["cells"].size() == 3);
}

TEST_CASE("tilemap.fov: a TileMemory saved with the scene comes back and keeps the explored cells") {
    Session s;
    auto a = s.call("tilemap.fov", Json::parse(R"({"tilemap":"ground","from":[1,1],"radius":3,"memory":"player"})"));
    REQUIRE_MESSAGE(a.ok, error_text(a));
    const int seen = a.result["memory"]["explored"].get<int>();
    auto save = s.call("scene.save", Json::parse(R"({"path":"scenes/saved.scene.json"})"));
    REQUIRE_MESSAGE(save.ok, error_text(save));
    auto load = s.call("scene.load", Json::parse(R"({"path":"scenes/saved.scene.json"})"));
    REQUIRE_MESSAGE(load.ok, error_text(load));
    const TileMemory* mem = s.engine.world().get<TileMemory>(s.engine.world().find("player"));
    REQUIRE(mem);
    CHECK(mem->width == 9);
    CHECK(tile_memory_count(*mem, 9, 5) == std::uint64_t(seen));
    auto b = s.call("tilemap.fov", Json::parse(R"({"tilemap":"ground","from":[1,1],"radius":3,"memory":"player"})"));
    REQUIRE_MESSAGE(b.ok, error_text(b));
    CHECK(b.result["memory"]["reset"] == false);
    CHECK(b.result["memory"]["newlyExplored"] == 0);
    CHECK(b.result["memory"]["explored"] == seen);
}

TEST_CASE("tilemap.fov and tilemap.lineOfSight from a script: an Entity and {col,row} reach the real commands") {
    Session s;
    auto r = s.call("script.eval", Json::object({{"code", R"JS(
      const r = tilemap.fov({ tilemap: world.find("ground"), from: { col: 1, row: 1 }, radius: 2, memory: world.find("player") });
      const l = tilemap.lineOfSight({ tilemap: "ground", from: { col: 1, row: 2 }, to: [5, 2] });
      let msg = "";
      try { tilemap.fov({ tilemap: "ground", from: [20, 2] }); } catch (e) { msg = e.message; }
      JSON.stringify({ count: r.count, newly: r.memory.newlyExplored, visible: l.visible, blocker: l.blocker, msg });
    )JS"}}));
    REQUIRE_MESSAGE(r.ok, error_text(r));
    const Json v = Json::parse(r.result["value"].get<std::string>());
    CHECK(v["count"].get<int>() > 1);
    CHECK(v["newly"] == v["count"]);
    CHECK(v["visible"] == false);
    CHECK(v["blocker"] == Json::array({3, 2}));
    CHECK(contains(v["msg"].get<std::string>(), "/from"));
    const TileMemory* mem = s.engine.world().get<TileMemory>(s.engine.world().find("player"));
    CHECK(tile_memory_count(*mem, 9, 5) == v["count"].get<std::uint64_t>());
}
