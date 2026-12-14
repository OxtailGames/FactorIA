// tilemap.apply_rules / tilemap.check_rules and the per-frame rules hook (M102): commands, targets by name, `previous` restoring
// exactly, a script that digs and the same step's physics seeing the dressed tiles, no work when nothing changed, a map that
// dresses itself when it first appears, determinism across two runs and hostile sizes.
#include <doctest.h>

#include <filesystem>
#include <fstream>

#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/tile_rules_runtime.h"
#include "fa/scene/tilemap.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1", "name": "Rules Test", "id": "com.example.rulestest",
  "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" }
})";

// An 8 x 6 map with a logic layer (0 empty, 1 ground, 2 wall) and rules: a wall is tile 5 on the map itself and, one row
// below it, tile 9 on the sibling "Decor"; ground is tile 1 or 2 by a deterministic pick. @AUTO@ is true or false.
const char* kSceneTemplate = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "cam", "name": "Camera", "components": { "Camera": {} } },
    { "id": "map", "name": "Map", "components": { "Tilemap": {
        "tileSize": [16, 16], "width": 8, "height": 6, "solidTiles": [5],
        "tiles": [ -1,-1,-1,-1,-1,-1,-1,-1,  -1,-1,-1,-1,-1,-1,-1,-1,  -1,-1,-1,-1,-1,-1,-1,-1,
                   -1,-1,-1,-1,-1,-1,-1,-1,  -1,-1,-1,-1,-1,-1,-1,-1,  -1,-1,-1,-1,-1,-1,-1,-1 ],
        "logic": [ 0,0,0,0,0,0,0,0,  0,0,0,0,0,0,0,0,  0,0,0,0,0,0,0,0,
                   0,0,0,0,0,0,0,0,  1,1,1,2,1,1,1,1,  1,1,1,1,1,1,1,1 ],
        "rules": { "values": {"ground": 1, "wall": 2}, "seed": 4, "auto": @AUTO@, "rules": [
            { "name": "wall", "pattern": ["wall"], "tiles": [5] },
            { "name": "wall shadow", "target": "Decor", "pattern": ["wall"], "tiles": [9], "offset": [0, 1], "stop": false },
            { "name": "grass", "pattern": ["ground"], "tiles": [1, 2] } ] } } } },
    { "id": "decor", "name": "Decor", "components": { "Tilemap": {
        "tileSize": [16, 16], "width": 8, "height": 6,
        "tiles": [ -1,-1,-1,-1,-1,-1,-1,-1,  -1,-1,-1,-1,-1,-1,-1,-1,  -1,-1,-1,-1,-1,-1,-1,-1,
                   -1,-1,-1,-1,-1,-1,-1,-1,  -1,-1,-1,-1,-1,-1,-1,-1,  -1,-1,-1,-1,-1,-1,-1,-1 ] } } }
  ]
})";

std::string scene_text(bool autoRules) {
    std::string s = kSceneTemplate;
    s.replace(s.find("@AUTO@"), 6, autoRules ? "true" : "false");
    return s;
}

struct Session {
    stdfs::path dir;
    Engine engine;
    explicit Session(bool autoRules = false) {
        dir = fs::make_temp_dir("fa_tile_rules_test").value();
        write("factoria.json", kProject);
        write("scenes/main.scene.json", scene_text(autoRules));
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        // The rules are data: no GPU. Several Sessions are alive in one case, and two headless engines with a graphics device
        // each abort on Mesa llvmpipe (sokol's one context, a GL error at the next buffer).
        c.graphics = false;
        c.audioDevice = false;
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
    std::vector<int> tiles(const char* id = "map") { return tilemap_grid(tm(id)).tiles; }
    void set_rules(const char* json) { tm().rules = Json::parse(json); }
};

std::string error_text(const CommandResult& r) {
    if (r.ok) return std::string();
    return r.error.value("message", std::string()) + " | " + r.error.value("hint", std::string());
}
bool contains(const std::string& s, const std::string& n) { return s.find(n) != std::string::npos; }

}  // namespace

TEST_CASE("tilemap.apply_rules dresses the map and its named target, and `previous` restores each layer exactly") {
    Session s;
    const std::vector<int> mapBefore = s.tiles(), decorBefore = s.tiles("decor");
    auto r = s.call("tilemap.apply_rules", R"({"id":"map"})");
    REQUIRE_MESSAGE(r.ok, error_text(r));
    // the ground cells of rows 4 (7) and 5 (8) are grass 1 or 2, the wall at (3, 4) is tile 5 and shadows (3, 5) in Decor.
    CHECK(s.tile(3, 4) == 5);
    CHECK((s.tile(0, 4) == 1 || s.tile(0, 4) == 2));
    CHECK(s.tile(0, 0) == -1);  // no rule writes it
    CHECK(s.tile(3, 5, "decor") == 9);
    CHECK(s.tile(3, 4, "decor") == -1);
    CHECK(r.result["region"] == Json::parse(R"({"col":0,"row":0,"w":8,"h":6})"));
    REQUIRE(r.result["outputs"].size() == 2);
    CHECK(r.result["outputs"][0]["target"] == "");
    CHECK(r.result["outputs"][0]["id"] == "map");
    CHECK(r.result["outputs"][0]["changed"] == 16);  // 15 ground cells and the wall
    CHECK(r.result["outputs"][1]["target"] == "Decor");
    CHECK(r.result["outputs"][1]["id"] == "decor");
    CHECK(r.result["outputs"][1]["changed"] == 1);
    CHECK(r.result["changed"] == 17);
    CHECK(r.result["outputs"][0]["previous"][0]["tile"] == -1);
    for (const Json& out : r.result["outputs"]) {
        auto back = s.call("tilemap.set_tiles", Json::object({{"id", out["id"]}, {"cells", out["previous"]}}).dump());
        REQUIRE_MESSAGE(back.ok, error_text(back));
    }
    CHECK(s.tiles() == mapBefore);
    CHECK(s.tiles("decor") == decorBefore);
}

TEST_CASE("tilemap.apply_rules over a rect rewrites only that rect; a second call changes nothing") {
    Session s;
    auto r = s.call("tilemap.apply_rules", R"({"id":"map","rect":{"col":0,"row":4,"w":4,"h":1}})");
    REQUIRE_MESSAGE(r.ok, error_text(r));
    CHECK(r.result["region"] == Json::parse(R"({"col":0,"row":4,"w":4,"h":1})"));
    CHECK(s.tile(3, 4) == 5);
    CHECK(s.tile(4, 4) == -1);  // outside the rect
    CHECK(s.tile(0, 5) == -1);
    auto again = s.call("tilemap.apply_rules", R"({"id":"map","rect":{"col":0,"row":4,"w":4,"h":1}})");
    REQUIRE_MESSAGE(again.ok, error_text(again));
    CHECK(again.result["changed"] == 0);
    // A rect partly outside the map is clipped; one that misses the map evaluates nothing.
    auto clipped = s.call("tilemap.apply_rules", R"({"id":"map","rect":{"col":-3,"row":4,"w":100,"h":100}})");
    REQUIRE_MESSAGE(clipped.ok, error_text(clipped));
    CHECK(clipped.result["region"] == Json::parse(R"({"col":0,"row":4,"w":8,"h":2})"));
    auto none = s.call("tilemap.apply_rules", R"({"id":"map","rect":{"col":50,"row":50,"w":2,"h":2}})");
    REQUIRE_MESSAGE(none.ok, error_text(none));
    CHECK(none.result["changed"] == 0);
}

TEST_CASE("tilemap.apply_rules: a hand edit on an output layer lasts until the next evaluation around it") {
    Session s;
    REQUIRE(s.call("tilemap.apply_rules", R"({"id":"map"})").ok);
    REQUIRE(s.call("tilemap.set_tiles", R"({"id":"map","cells":[{"col":0,"row":0,"tile":7}]})").ok);
    CHECK(s.tile(0, 0) == 7);
    REQUIRE(s.call("tilemap.apply_rules", R"({"id":"map","rect":{"col":5,"row":4,"w":2,"h":2}})").ok);
    CHECK(s.tile(0, 0) == 7);
    auto r = s.call("tilemap.apply_rules", R"({"id":"map"})");
    REQUIRE_MESSAGE(r.ok, error_text(r));
    CHECK(s.tile(0, 0) == -1);
    CHECK(r.result["outputs"][0]["previous"][0] == Json::parse(R"({"col":0,"row":0,"tile":7})"));
}

TEST_CASE("tilemap.apply_rules refuses what it cannot run, writes nothing and teaches") {
    Session s;
    const std::vector<int> before = s.tiles();
    s.set_rules(R"({"values":{"wall":2},"rules":[{"name":"shadow","target":"Decro","pattern":["wall"],"tiles":[9]}]})");
    auto missing = s.call("tilemap.apply_rules", R"({"id":"map"})");
    REQUIRE_FALSE(missing.ok);
    const std::string text = error_text(missing);
    CHECK(contains(text, "/rules/rules/0/target"));
    CHECK(contains(text, "shadow"));
    CHECK(contains(text, "Decor"));  // did you mean
    CHECK(s.tiles() == before);

    s.set_rules(R"({"rules":[{"name":"a","pattern":["* *","* *"],"tiles":[1]}]})");
    auto shape = s.call("tilemap.apply_rules", R"({"id":"map"})");
    REQUIRE_FALSE(shape.ok);
    CHECK(contains(error_text(shape), "/rules/rules/0/pattern"));

    s.set_rules("{}");
    auto none = s.call("tilemap.apply_rules", R"({"id":"map"})");
    REQUIRE_FALSE(none.ok);
    CHECK(contains(error_text(none), "no rules"));

    auto rect = s.call("tilemap.apply_rules", R"({"id":"map","rect":{"col":0,"row":0,"w":-1,"h":2}})");
    REQUIRE_FALSE(rect.ok);
    auto rect2 = s.call("tilemap.apply_rules", R"({"id":"map","rect":{"col":0.5,"row":0,"w":1,"h":2}})");
    REQUIRE_FALSE(rect2.ok);
    CHECK(contains(error_text(rect2), "/rect/col"));
    auto noTilemap = s.call("tilemap.apply_rules", R"({"id":"cam"})");
    REQUIRE_FALSE(noTilemap.ok);
    CHECK(contains(error_text(noTilemap), "no Tilemap"));
}

TEST_CASE("tilemap.apply_rules and check_rules refuse a hostile map before sizing anything from it") {
    Session s;
    Tilemap& t = s.tm();
    t.width = 100000;
    t.height = 100000;  // claims 10^10 cells
    t.tiles.clear();
    t.logic.clear();
    auto empty = s.call("tilemap.apply_rules", R"({"id":"map"})");
    REQUIRE_FALSE(empty.ok);
    CHECK(contains(error_text(empty), "no tiles"));
    t.tiles.assign(std::vector<std::int32_t>(10, -1));  // a short array behind a huge claim
    auto shortTiles = s.call("tilemap.apply_rules", R"({"id":"map"})");
    REQUIRE_FALSE(shortTiles.ok);
    CHECK(contains(error_text(shortTiles), "10 tiles"));
    auto check = s.call("tilemap.check_rules", R"({"id":"map"})");
    REQUIRE_MESSAGE(check.ok, error_text(check));
    CHECK(check.result["ok"] == false);
    CHECK(check.result["semantic"] == false);
    // The hook skips it too, in a single pass with no work.
    TileRulesRuntime rt;
    CHECK(rt.update(s.engine.world()) == 0);

    // A logic layer of another size than the tiles.
    Session s2;
    s2.tm().logic.assign(std::vector<std::int32_t>(5, 1));
    auto logic = s2.call("tilemap.apply_rules", R"({"id":"map"})");
    REQUIRE_FALSE(logic.ok);
    CHECK(contains(error_text(logic), "5 logic values"));
    // A target with the wrong number of tiles.
    Session s3;
    s3.tm("decor").tiles.assign(std::vector<std::int32_t>(3, -1));
    auto target = s3.call("tilemap.apply_rules", R"({"id":"map"})");
    REQUIRE_FALSE(target.ok);
    CHECK(contains(error_text(target), "/rules/rules/1/target"));
}

TEST_CASE("tilemap.check_rules lists shape problems and map problems with pointers and rule names") {
    Session s;
    auto good = s.call("tilemap.check_rules", R"({"id":"map"})");
    REQUIRE_MESSAGE(good.ok, error_text(good));
    CHECK(good.result["ok"] == true);
    CHECK(good.result["semantic"] == true);
    CHECK(good.result["errors"] == 0);

    s.set_rules(R"({"values":{"ground":1,"wall":2},"rules":[
        {"name":"shadow","target":"Decro","pattern":["wall"],"tiles":[9]},
        {"name":"never","pattern":["swamp"],"tiles":[3]}]})");
    auto bad = s.call("tilemap.check_rules", R"({"id":"map"})");
    REQUIRE_MESSAGE(bad.ok, error_text(bad));
    CHECK(bad.result["ok"] == false);
    CHECK(bad.result["semantic"] == false);  // "swamp" is not a value: a shape problem
    REQUIRE(bad.result["issues"].size() >= 1);
    CHECK(bad.result["issues"][0]["pointer"] == "/rules/rules/1/pattern/0");
    CHECK(bad.result["issues"][0]["rule"] == "never");

    s.set_rules(R"({"values":{"ground":1,"wall":2},"rules":[
        {"name":"shadow","target":"Decro","pattern":["wall"],"tiles":[9]},
        {"name":"water","pattern":["!ground"],"tiles":[3]}]})");
    auto sem = s.call("tilemap.check_rules", R"({"id":"map"})");
    REQUIRE_MESSAGE(sem.ok, error_text(sem));
    CHECK(sem.result["semantic"] == true);
    CHECK(sem.result["ok"] == false);
    bool sawTarget = false;
    for (const Json& issue : sem.result["issues"])
        if (issue["pointer"] == "/rules/rules/0/target") {
            sawTarget = true;
            CHECK(issue["rule"] == "shadow");
            CHECK(issue["severity"] == "error");
            CHECK(contains(issue["message"].get<std::string>() + issue.value("hint", std::string()), "Decor"));
        }
    CHECK(sawTarget);
}

TEST_CASE("a Tilemap with auto rules dresses itself when it first appears and again around every logic edit") {
    Session s(true);
    s.engine.step(1);
    CHECK(s.tile(3, 4) == 5);  // dressed by the first step, no command called
    CHECK(s.tile(3, 5, "decor") == 9);
    const std::uint64_t id = s.engine.world().get<Tilemap>(s.engine.world().find("map"))->logic.id();
    CHECK(id != 0);
    // A command that edits the logic is dressed by the next step.
    REQUIRE(s.call("tilemap.set_tiles", R"({"id":"map","layer":"logic","cells":[{"col":1,"row":2,"tile":2}]})").ok);
    CHECK(s.tile(1, 2) == -1);                 // no step yet
    CHECK(s.engine.update_tile_rules() == 1);  // the editor's path: the same pass without playing
    CHECK(s.tile(1, 2) == 5);
    CHECK(s.tile(1, 3, "decor") == 9);
    // Walls removed: the cells they dressed are rewritten (the wall tile goes, the shadow goes).
    REQUIRE(s.call("tilemap.set_tiles", R"({"id":"map","layer":"logic","cells":[{"col":1,"row":2,"tile":0}]})").ok);
    s.engine.step(1);
    CHECK(s.tile(1, 2) == -1);
    CHECK(s.tile(1, 3, "decor") == -1);
    // Rules with auto off are left to apply_rules.
    s.tm().rules["auto"] = false;
    s.engine.world().bump_revision(s.engine.world().find("map"));  // what scene.set_component does
    s.engine.step(1);
    REQUIRE(s.call("tilemap.set_tiles", R"({"id":"map","layer":"logic","cells":[{"col":1,"row":2,"tile":2}]})").ok);
    s.engine.step(1);
    CHECK(s.tile(1, 2) == -1);
}

TEST_CASE("a script that digs in onFixedUpdate: the physics step of the same frame collides with the dressed tiles") {
    Session s(true);
    s.write("scripts/dig.js",
            "import { Behaviour, world } from 'factoria';\n"
            "export default class Dig extends Behaviour {\n"
            "  onFixedUpdate() {\n"
            "    if (globalThis.dig && !this.done) { this.done = true; world.find('map').tilemap.setLogic(3, 2, 2); }\n"
            "  }\n"
            "}\n");
    s.write("scenes/dig.scene.json", [&] {
        std::string t = scene_text(true);
        const std::string tail = "\n  ]\n}";
        t.replace(t.rfind(tail), tail.size(),
                  R"(,
    { "id": "digger", "components": { "Transform": {}, "Script": { "path": "scripts/dig.js" } } }
  ]
})");
        return t;
    }());
    std::string err;
    REQUIRE_MESSAGE(s.engine.load_scene("scenes/dig.scene.json", &err), err);
    s.engine.step(2);
    auto a = s.call("tilemap.cell_to_world", R"({"id":"map","col":0,"row":2})");
    auto b = s.call("tilemap.cell_to_world", R"({"id":"map","col":7,"row":2})");
    REQUIRE_MESSAGE(a.ok, error_text(a));
    REQUIRE_MESSAGE(b.ok, error_text(b));
    const Vec2 from{a.result["x"].get<float>(), a.result["y"].get<float>()};
    const Vec2 to{b.result["x"].get<float>(), b.result["y"].get<float>()};
    CHECK_FALSE(s.engine.physics().raycast2d(s.engine.world(), from, to).has_value());
    REQUIRE(s.engine.commands().call("script.eval", Json::object({{"code", "globalThis.dig = true"}})).ok);
    s.engine.step(
        1);  // ONE step: the script writes the logic, the hook dresses it, the physics step reads the new tile
    CHECK(s.tile(3, 2) == 5);
    const auto hit = s.engine.physics().raycast2d(s.engine.world(), from, to);
    REQUIRE(hit.has_value());
    CHECK(hit->entity == s.engine.world().find("map"));
}

TEST_CASE("a Tilemap whose logic did not change costs no evaluation; an edit evaluates only the cells around it") {
    World world;
    const Entity e = world.create("Map");
    Tilemap& tm = world.add<Tilemap>(e);
    tm.width = 40;
    tm.height = 30;
    tm.tiles.resize(40 * 30, -1);
    tm.logic.resize(40 * 30, 0);
    tm.rules = Json::parse(R"({"values":{"wall":2},"rules":[{"name":"wall","pattern":["wall"],"tiles":[5]}]})");
    const Entity plain = world.create("Plain");  // a Tilemap without rules: never evaluated
    Tilemap& other = world.add<Tilemap>(plain);
    other.width = 4;
    other.height = 4;
    other.tiles.resize(16, -1);

    TileRulesRuntime rt;
    CHECK(rt.update(world) == 1);  // first sight: the whole map
    CHECK(rt.evaluations() == 1);
    for (int i = 0; i < 20; ++i) CHECK(rt.update(world) == 0);
    CHECK(rt.evaluations() == 1);

    // Mark three cells by hand: the edited one, its neighbour and a far one. Only the edited cell is rewritten.
    REQUIRE(set_tilemap_tile(tm, 10, 10, 7));
    REQUIRE(set_tilemap_tile(tm, 11, 10, 7));
    REQUIRE(set_tilemap_tile(tm, 35, 25, 7));
    REQUIRE(set_tilemap_logic(tm, 10, 10, 2));
    CHECK(rt.update(world) == 1);
    CHECK(rt.evaluations() == 2);
    const TilemapSize size = tilemap_size(tm);
    CHECK(tilemap_tile_at(tm, size, 10, 10) == 5);
    CHECK(tilemap_tile_at(tm, size, 11, 10) == 7);  // a 1 x 1 pattern reaches only the edited cell
    CHECK(tilemap_tile_at(tm, size, 35, 25) == 7);  // far away: not evaluated
    CHECK(rt.update(world) == 0);

    // An edit that changes nothing (the same value) costs nothing; a whole-array write evaluates the whole map.
    REQUIRE(set_tilemap_logic(tm, 10, 10, 2));
    CHECK(rt.update(world) == 0);
    tm.logic.assign(std::vector<std::int32_t>(40 * 30, 0));
    CHECK(rt.update(world) == 1);
    CHECK(tilemap_tile_at(tm, size, 35, 25) == -1);
    CHECK(tilemap_tile_at(tm, size, 10, 10) == -1);

    // Changed rules are parsed again and evaluate the whole map; rules that do not parse are not used.
    REQUIRE(set_tilemap_logic(tm, 3, 3, 2));
    CHECK(rt.update(world) == 1);
    world.bump_revision(e);
    tm.rules = Json::parse(R"({"values":{"wall":2},"rules":[{"name":"wall","pattern":["wall"],"tiles":[6]}]})");
    world.bump_revision(e);
    CHECK(rt.update(world) == 1);
    CHECK(tilemap_tile_at(tm, size, 3, 3) == 6);
    tm.rules = Json::parse(R"({"rules":[{"name":"broken","pattern":["* *","* *"],"tiles":[1]}]})");
    world.bump_revision(e);
    const std::uint64_t n = rt.evaluations();
    rt.update(world);
    REQUIRE(set_tilemap_logic(tm, 4, 4, 2));
    CHECK(rt.update(world) == 0);
    CHECK(rt.evaluations() == n);
}

TEST_CASE("two runs of the same edits give the same tiles, whatever the edit order and the number of frames") {
    auto run = [](bool oneByOne) {
        World world;
        const Entity e = world.create("Map");
        Tilemap& tm = world.add<Tilemap>(e);
        tm.width = 24;
        tm.height = 16;
        tm.tiles.resize(24 * 16, -1);
        tm.logic.resize(24 * 16, 0);
        tm.rules = Json::parse(R"({"values":{"ground":1,"wall":2},"seed":11,"rules":[
            {"name":"wall","pattern":["* . *","* wall *","* * *"],"tiles":[5,6,7],"chance":0.7,"seed":3},
            {"name":"ground","pattern":["ground"],"tiles":[1,2,3],"weights":[3,1,1],"mirrorX":true},
            {"name":"tree","pattern":["ground"],"stamp":{"w":2,"h":2,"tiles":[20,21,22,-1]},"anchor":[0,1],"every":[5,4],"stop":false}]})");
        TileRulesRuntime rt;
        rt.update(world);
        std::vector<std::pair<int, int>> cells;
        for (int i = 0; i < 90; ++i) cells.push_back({(i * 7) % 24, (i * 5) % 16});
        for (std::size_t i = 0; i < cells.size(); ++i) {
            set_tilemap_logic(tm, cells[i].first, cells[i].second, 1 + int(i % 2));
            if (oneByOne) rt.update(world);
        }
        rt.update(world);
        return tilemap_grid(tm).tiles;
    };
    const std::vector<int> a = run(true), b = run(true), c = run(false);
    CHECK(a == b);
    CHECK(a == c);  // evaluating after each edit equals evaluating once after all of them
}

TEST_CASE(
    "the hook keeps a map it could not evaluate: short tiles are retried, not forgotten, and the count is of runs") {
    World world;
    const Entity e = world.create("Map");
    Tilemap& tm = world.add<Tilemap>(e);
    tm.width = 6;
    tm.height = 6;
    std::vector<std::int32_t> logic(36, 0);
    logic[2 * 6 + 2] = 2;
    tm.logic.assign(logic);  // logic is set and `tiles` is still empty: a map under construction
    tm.rules = Json::parse(R"({"values":{"wall":2},"rules":[{"name":"wall","pattern":["wall"],"tiles":[5]}]})");
    TileRulesRuntime rt;
    for (int i = 0; i < 3; ++i) CHECK(rt.update(world) == 0);  // refused, and not counted as an evaluation
    CHECK(rt.evaluations() == 0);
    tm.tiles.assign(std::vector<std::int32_t>(36, -1));  // the map is completed: the pending cell is dressed
    CHECK(rt.update(world) == 1);
    CHECK(tilemap_tile_at(tm, tilemap_size(tm), 2, 2) == 5);
    CHECK(rt.update(world) == 0);
}

TEST_CASE("the hook: a target that appears or is renamed makes the rules that write to it run again; inactive and "
          "destroyed maps") {
    World world;
    const Entity root = world.create("Root");
    const Entity e = world.create("Map");
    world.set_parent(e, root);
    Tilemap& tm = world.add<Tilemap>(e);
    tm.width = 4;
    tm.height = 4;
    tm.tiles.resize(16, -1);
    tm.logic.resize(16, 0);
    tm.rules = Json::parse(R"({"values":{"wall":2},"rules":[
        {"name":"wall","pattern":["wall"],"tiles":[5]},
        {"name":"shadow","target":"Decor","pattern":["wall"],"tiles":[9],"stop":false}]})");
    REQUIRE(set_tilemap_logic(tm, 1, 1, 2));
    TileRulesRuntime rt;
    CHECK(rt.update(world) == 1);
    CHECK(tilemap_tile_at(tm, tilemap_size(tm), 1, 1) == 5);  // the rule with the missing target is skipped
    CHECK(rt.update(world) == 0);
    // The target appears (a sibling): no logic edit, and the whole map is dressed again.
    const Entity decor = world.create("Decorr");
    world.set_parent(decor, root);
    Tilemap& dt = world.add<Tilemap>(decor);
    dt.width = 4;
    dt.height = 4;
    dt.tiles.resize(16, -1);
    CHECK(rt.update(world) == 0);  // renamed away: still not found
    world.info(decor).name = "Decor";
    CHECK(rt.update(world) == 1);
    CHECK(tilemap_tile_at(dt, tilemap_size(dt), 1, 1) == 9);
    CHECK(rt.update(world) == 0);
    // Renamed again: the next change of the signature runs the map once more, and nothing is written in the vanished target.
    world.info(decor).name = "Other";
    CHECK(rt.update(world) == 1);
    CHECK(rt.update(world) == 0);

    // An inactive map is not evaluated; once active it is dressed from its first edit.
    REQUIRE(set_tilemap_logic(tm, 2, 2, 2));
    world.set_active(e, false);
    CHECK(rt.update(world) == 0);
    CHECK(tilemap_tile_at(tm, tilemap_size(tm), 2, 2) == -1);
    world.set_active(e, true);
    CHECK(rt.update(world) == 1);
    CHECK(tilemap_tile_at(tm, tilemap_size(tm), 2, 2) == 5);

    // A destroyed map and a new one that reuses its slot start from nothing.
    world.destroy_immediate(e);
    CHECK(rt.update(world) == 0);
    const Entity again = world.create("Map2");
    Tilemap& tm2 = world.add<Tilemap>(again);
    tm2.width = 2;
    tm2.height = 2;
    tm2.tiles.resize(4, -1);
    tm2.logic.resize(4, 2);
    tm2.rules = Json::parse(R"({"values":{"wall":2},"rules":[{"name":"wall","pattern":["wall"],"tiles":[5]}]})");
    CHECK(rt.update(world) == 1);
    CHECK(tilemap_tile_at(tm2, tilemap_size(tm2), 1, 1) == 5);
}

TEST_CASE("tilemap.apply_rules moves the revision of the layers it changed, and of none when nothing changed") {
    Session s;
    World& w = s.engine.world();
    const Entity map = w.find("map"), decor = w.find("decor");
    const std::uint64_t m0 = w.entity_revision(map), d0 = w.entity_revision(decor);
    REQUIRE(s.call("tilemap.apply_rules", R"({"id":"map"})").ok);
    CHECK(w.entity_revision(map) != m0);
    CHECK(w.entity_revision(decor) != d0);
    const std::uint64_t m1 = w.entity_revision(map), d1 = w.entity_revision(decor);
    auto again = s.call("tilemap.apply_rules", R"({"id":"map"})");
    REQUIRE(again.ok);
    CHECK(again.result["changed"] == 0);
    CHECK(w.entity_revision(map) == m1);
    CHECK(w.entity_revision(decor) == d1);
}
