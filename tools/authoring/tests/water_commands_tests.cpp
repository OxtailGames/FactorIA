// M109 W5: water.add_river, water.add_lake and water.add_ocean (tools/authoring/src/water_commands.cpp): a river binds a Water to a
// Spline and carves the bed, a second call updates it, a lake and an ocean are one call, the errors teach and the undo lines work.
#include <doctest.h>

#include <cmath>
#include <filesystem>
#include <fstream>
#include <string>

#include "fa/authoring/authoring.h"
#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/scene/foliage.h"
#include "fa/scene/terrain.h"
#include "fa/scene/terrain_spline.h"
#include "fa/scene/water.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

struct Project {
    stdfs::path dir;
    Engine e;
    explicit Project(bool terrain = true) {
        authoring::install();
        dir = fs::make_temp_dir("fa_water_cmd").value();
        stdfs::create_directories(dir / "scenes");
        std::ofstream(dir / "factoria.json", std::ios::binary)
            << R"({"format":"factoria.project/1","name":"WaterCmd","id":"com.example.watercmd","mainScene":"scenes/main.scene.json",
                   "display":{"width":320,"height":180}})";
        std::ofstream(dir / "scenes/main.scene.json", std::ios::binary)
            << R"({"format": "factoria.scene/1", "entities": []})";
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        c.memoryStorage = true;
        std::string err;
        REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
        if (terrain) ok("terrain.create", R"({"name":"g","size":[64,64],"resolution":65,"heightScale":20})");
    }
    ~Project() {
        e.shutdown();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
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
    // A straight Spline of width 6 from (-20, y, 0) to (20, y, 0).
    void spline(const char* id, double y) {
        const std::string ys = std::to_string(y);
        ok("scene.spawn", std::string(R"({"id":")") + id +
                              R"(","components":{"Spline":{"width":6,"points":[{"position":[-20,)" + ys +
                              R"(,0],"mode":"corner"},{"position":[20,)" + ys + R"(,0],"mode":"corner"}]}}})");
    }
    double ground(double x, double z) {
        float h = 0;
        REQUIRE(terrain_height_at(e.world(), e.world().find("g"), float(x), float(z), h));
        return double(h);
    }
    // Runs the command lines of an `undo` list as they stand ("name {json}").
    void run_undo(const Json& undo) {
        REQUIRE(undo.is_array());
        for (const Json& l : undo) {
            const std::string text = l.get<std::string>();
            const std::size_t sp = text.find(' ');
            REQUIRE(sp != std::string::npos);
            ok(text.substr(0, sp).c_str(), text.substr(sp + 1));
        }
    }
    int water_count() { return int(e.world().entities_with<Water>().size()); }
};

bool contains(const std::string& s, const char* part) { return s.find(part) != std::string::npos; }

}  // namespace

TEST_CASE("water.add_river: a Spline Water bound to the spline, the bed carved, and a second call updates it") {
    Project p;
    p.spline("river", -1.0);
    Json r = p.ok("water.add_river", R"({"spline":"river","depth":2,"falloff":6,"flowSpeed":1.5})");
    CHECK(r["created"] == true);
    CHECK(r["carved"] == true);
    CHECK(r["water"] == "river_water");
    CHECK(r["carve"]["changedSamples"].get<int>() > 100);
    CHECK(p.ground(0.0, 0.0) == doctest::Approx(-3.0).epsilon(1e-3));  // the curve at -1, minus depth 2
    REQUIRE(p.water_count() == 1);
    const Entity w = p.e.world().find("river_water");
    REQUIRE(w);
    const Water* water = p.e.world().get<Water>(w);
    REQUIRE(water);
    CHECK(water->shape == WaterShape::Spline);
    CHECK(water->spline == p.e.world().find("river"));
    CHECK(water->flowSpeed == doctest::Approx(1.5f));

    // the water covers the centre of the river at the curve's height, with the current
    Json s = p.ok("water.sample", R"({"position":[0,-2,0]})");
    CHECK(s["covered"] == true);
    CHECK(s["water"] == "river_water");
    CHECK(s["height"].get<double>() == doctest::Approx(-1.0).epsilon(0.5));
    CHECK(std::fabs(s["flow"][0].get<double>()) > 1.0);
    CHECK(p.ok("water.sample", R"({"position":[0,-2,10]})")["covered"] == false);

    // again: the same river, new numbers, no second Water
    Json again = p.ok("water.add_river", R"({"spline":"river","depth":3,"flowSpeed":0.5,"width":8})");
    CHECK(again["created"] == false);
    CHECK(again["updated"] == true);
    CHECK(p.water_count() == 1);
    CHECK(p.e.world().get<Water>(w)->flowSpeed == doctest::Approx(0.5f));
    CHECK(p.e.world().get<Water>(w)->widthScale == doctest::Approx(8.0f / 6.0f));
    CHECK(p.ground(0.0, 0.0) == doctest::Approx(-4.0).epsilon(1e-3));
}

TEST_CASE("water.add_river: carve false and a scene with no Terrain make only the Water") {
    // One engine at a time: two headless engines alive on one thread share the GL context (llvmpipe asserts in sokol).
    {
        Project p;
        p.spline("river", 2.0);
        Json r = p.ok("water.add_river", R"({"spline":"river","carve":false})");
        CHECK(r["carved"] == false);
        CHECK(r["created"] == true);
        CHECK(p.ground(0.0, 0.0) ==
              doctest::Approx(p.ground(0.0, 10.0)).epsilon(1e-3).scale(1.0));  // no bed: the ground is flat
    }
    {
        Project q(false);
        q.spline("river", 0.0);
        Json n = q.ok("water.add_river", R"({"spline":"river"})");
        CHECK(n["carved"] == false);
        CHECK(contains(n["note"].get<std::string>(), "terrain.create"));
        CHECK(q.water_count() == 1);
    }
}

TEST_CASE("water.add_river: errors name the argument and suggest the ids") {
    Project p;
    p.spline("river", 0.0);
    p.ok("scene.spawn", R"({"id":"rock","components":{"Transform":{}}})");
    const std::string missing = p.refused("water.add_river", R"({"spline":"rivr"})");
    CHECK(contains(missing, "river"));
    const std::string notSpline = p.refused("water.add_river", R"({"spline":"rock"})");
    CHECK(contains(notSpline, "no Spline"));
    CHECK(contains(notSpline, "river"));
    CHECK(contains(notSpline, "/spline"));
    CHECK(contains(p.refused("water.add_river", R"({})"), "spline"));
    CHECK(contains(p.refused("water.add_river", R"({"spline":"river","depth":-1})"), "/depth"));
    CHECK(contains(p.refused("water.add_river", R"({"spline":"river","carve":false,"layer":1})"), "/layer"));
    CHECK(contains(p.refused("water.add_river", R"({"spline":"river","terrain":"nope"})"), "nope"));
    CHECK(contains(p.refused("water.add_river", R"({"spline":"river","water":{"shape":"plane"}})"), "/water/shape"));
    CHECK(p.water_count() == 0);  // nothing was half done
    CHECK(p.ground(0.0, 0.0) == doctest::Approx(p.ground(0.0, 1.0)).epsilon(1e-2).scale(1.0));
}

TEST_CASE("water.add_river: the undo lines of a creation take the river away and give the ground back") {
    Project p;
    p.spline("river", -1.0);
    const double before = p.ground(0.0, 0.0);
    Json r = p.ok("water.add_river", R"({"spline":"river"})");
    CHECK(p.ground(0.0, 0.0) < before - 1.0);
    CHECK(r["undo"].size() == 2);
    p.run_undo(r["undo"]);
    CHECK(p.water_count() == 0);
    CHECK(p.ground(0.0, 0.0) == doctest::Approx(before).epsilon(1e-4));
}

TEST_CASE("water.add_river: an update keeps the bed it has, and its undo restores the old values") {
    Project p;
    p.spline("river", -1.0);
    p.ok("water.add_river", R"({"spline":"river","depth":2,"falloff":4,"width":9,"flowSpeed":1})");
    CHECK(p.ground(0.0, 0.0) == doctest::Approx(-3.0).epsilon(1e-3));
    const Entity w = p.e.world().find("river_water");
    REQUIRE(w);
    // only the current changes: the bed keeps its depth, falloff and width
    Json up = p.ok("water.add_river", R"({"spline":"river","flowSpeed":2,"width":0})");
    CHECK(up["updated"] == true);
    CHECK(p.ground(0.0, 0.0) == doctest::Approx(-3.0).epsilon(1e-3));
    CHECK(p.e.world().get<Water>(w)->widthScale == doctest::Approx(9.0f / 6.0f));
    const TerrainSplineState* st = terrain_spline_state(p.e.world(), p.e.world().find("g"));
    REQUIRE(st);
    REQUIRE(st->entries.size() == 1);
    CHECK(st->entries[0].params.width == doctest::Approx(9.0f));
    CHECK(st->entries[0].params.falloff == doctest::Approx(4.0f));
    CHECK(st->entries[0].params.depth == doctest::Approx(2.0f));

    Json r = p.ok("water.add_river", R"({"spline":"river","depth":4,"flowSpeed":0.5})");
    CHECK(p.ground(0.0, 0.0) == doctest::Approx(-5.0).epsilon(1e-3));
    p.run_undo(r["undo"]);
    CHECK(p.ground(0.0, 0.0) == doctest::Approx(-3.0).epsilon(1e-3));
    CHECK(p.e.world().get<Water>(w)->flowSpeed == doctest::Approx(2.0f));
    CHECK(p.water_count() == 1);
}

TEST_CASE("water.add_river: a modifier the spline had before the call survives the undo") {
    Project p;
    p.spline("river", -1.0);
    p.ok("terrain.apply_spline", R"({"spline":"river","mode":"carve","depth":1,"falloff":3})");
    CHECK(p.ground(0.0, 0.0) == doctest::Approx(-2.0).epsilon(1e-3));
    Json r = p.ok("water.add_river", R"({"spline":"river","depth":3})");
    CHECK(r["created"] == true);
    CHECK(p.ground(0.0, 0.0) == doctest::Approx(-4.0).epsilon(1e-3));
    p.run_undo(r["undo"]);
    CHECK(p.water_count() == 0);
    CHECK(p.ground(0.0, 0.0) == doctest::Approx(-2.0).epsilon(1e-3));  // the old bed is back, not removed
}

TEST_CASE("water.add_river: the bed keeps clearFoliage on a repeat and in its undo") {
    Project p;
    p.spline("river", -1.0);
    p.ok("terrain.apply_spline", R"({"spline":"river","mode":"carve","depth":1,"falloff":3,"clearFoliage":true})");
    const TerrainSplineState* st = terrain_spline_state(p.e.world(), p.e.world().find("g"));
    REQUIRE(st);
    REQUIRE(st->entries.size() == 1);
    CHECK(st->entries[0].params.clearFoliage);
    Json r = p.ok("water.add_river", R"({"spline":"river","depth":2})");
    st = terrain_spline_state(p.e.world(), p.e.world().find("g"));
    REQUIRE(st);
    REQUIRE(st->entries.size() == 1);
    CHECK(st->entries[0].params.clearFoliage);  // a call that does not say it keeps it
    CHECK(st->entries[0].params.depth == doctest::Approx(2.0f));
    // the undo line puts the old modifier back, still clearing
    bool clearsInUndo = false;
    for (const Json& l : r["undo"])
        if (l.get<std::string>().find("terrain.apply_spline") == 0 &&
            l.get<std::string>().find("\"clearFoliage\":true") != std::string::npos)
            clearsInUndo = true;
    CHECK(clearsInUndo);
    p.run_undo(r["undo"]);
    st = terrain_spline_state(p.e.world(), p.e.world().find("g"));
    REQUIRE(st);
    REQUIRE(st->entries.size() == 1);
    CHECK(st->entries[0].params.clearFoliage);
    CHECK(st->entries[0].params.depth == doctest::Approx(1.0f));
}

TEST_CASE("water.add_river: a repeat keeps the foliage list the bed cleared from, and so does its undo") {
    Project p;
    p.spline("river", -1.0);
    auto foliage = [&](const char* id, float z) {
        std::vector<FoliageInstance> v(2);
        v[0].position = {0, 0, z};   // inside the bed (the Spline runs along z = 0)
        v[1].position = {5, 0, 30};  // far away
        const std::string file = std::string("assets/foliage/") + id + ".foliage";
        REQUIRE(write_foliage(file, v, 1).ok());
        p.ok("scene.spawn", std::string(R"({"id":")") + id + R"(","components":{"Foliage":{"instances":")" + file +
                                R"(","meshes":["cube"]}}})");
    };
    auto count = [&](const char* id) {
        const Foliage* f = p.e.world().get<Foliage>(p.e.world().find(id));
        REQUIRE(f);
        auto r = read_foliage(f->instances, f->meshes.size());
        REQUIRE(r.ok());
        return r->size();
    };
    foliage("grass", 0.0f);
    foliage("trees", 0.5f);
    // the bed was made by a call that named only "grass"
    p.ok("terrain.apply_spline",
         R"({"spline":"river","mode":"carve","depth":1,"falloff":3,"clearFoliage":true,"foliage":["grass"]})");
    CHECK(count("grass") == 1);
    CHECK(count("trees") == 2);
    Json r = p.ok("water.add_river", R"({"spline":"river","depth":2})");
    CHECK(count("trees") == 2);  // the repeat did not widen the list to every Foliage
    CHECK(count("grass") == 1);
    bool namesGrass = false;
    for (const Json& l : r["undo"]) {
        const std::string text = l.get<std::string>();
        if (text.find("terrain.apply_spline") == 0 && contains(text, "\"foliage\":[\"grass\"]")) namesGrass = true;
    }
    CHECK(namesGrass);
    p.run_undo(r["undo"]);
    CHECK(count("trees") == 2);  // nor does the undo
    CHECK(count("grass") == 1);
}

TEST_CASE("water.add_river: width range, layer, save, two terrains") {
    Project p;
    p.spline("river", -1.0);
    const std::string e1 = p.refused("water.add_river", R"({"spline":"river","width":0.01})");
    CHECK(contains(e1, "/width"));
    CHECK(contains(e1, "metres"));
    CHECK(contains(p.refused("water.add_river", R"({"spline":"river","width":900})"), "/width"));
    CHECK(p.water_count() == 0);
    Json z = p.ok("water.add_river", R"({"spline":"river","width":0,"carve":false})");  // 0 = not given
    CHECK(z["widthScale"] == 1.0);
    p.ok("scene.destroy", R"({"id":"river_water"})");

    Json r = p.ok("water.add_river", R"({"spline":"river","layer":1,"save":true})");
    CHECK(r["carve"]["paintedTexels"].get<int>() > 10);
    CHECK(r["createdFiles"].size() >= 1);
    CHECK(r["saved"].size() >= 1);
    CHECK(r["unsavedTerrain"] == false);
    CHECK(contains(p.refused("water.add_river", R"({"spline":"river","carve":false,"save":true})"), "/save"));

    p.ok("terrain.create", R"({"name":"g2","size":[64,64],"resolution":65,"heightScale":20})");
    CHECK(contains(p.refused("water.add_river", R"({"spline":"river"})"), "/terrain"));
    p.ok("water.add_river", R"({"spline":"river","terrain":"g"})");
}

TEST_CASE("water.add_lake: a plane Water at a level, updated by id, with contradictions refused") {
    Project p(false);
    Json r = p.ok("water.add_lake", R"({"position":[40,-12],"size":[60,40],"level":3.5})");
    CHECK(r["created"] == true);
    CHECK(r["water"] == "lake");
    CHECK(r["level"] == 3.5);
    const Entity w = p.e.world().find("lake");
    REQUIRE(w);
    CHECK(p.e.world().get<Water>(w)->shape == WaterShape::Plane);
    CHECK(p.e.world().get<Water>(w)->size.x == doctest::Approx(60.0f));
    CHECK(p.e.world().get<Transform>(w)->position.y == doctest::Approx(3.5f));
    Json s = p.ok("water.sample", R"({"position":[40,3,-12]})");
    CHECK(s["covered"] == true);
    CHECK(s["depth"].get<double>() > 0.0);
    CHECK(p.ok("water.sample", R"({"position":[100,3,-12]})")["covered"] == false);

    Json up = p.ok("water.add_lake", R"({"id":"lake","position":[40,5,-12],"size":[10,10]})");
    CHECK(up["updated"] == true);
    CHECK(p.water_count() == 1);
    CHECK(p.e.world().get<Transform>(w)->position.y == doctest::Approx(5.0f));
    // moved with [x, z] and no level: the height stays
    p.ok("water.add_lake", R"({"id":"lake","position":[1,2]})");
    CHECK(p.e.world().get<Transform>(w)->position.y == doctest::Approx(5.0f));
    CHECK(p.e.world().get<Transform>(w)->position.x == doctest::Approx(1.0f));
    // a yaw turns it, and the undo of an update puts everything back
    Json turned = p.ok("water.add_lake", R"({"id":"lake","position":[9,9],"yaw":30,"size":[20,20]})");
    CHECK(p.e.world().get<Transform>(w)->rotation.y == doctest::Approx(30.0f));
    p.run_undo(turned["undo"]);
    CHECK(p.e.world().get<Transform>(w)->rotation.y == doctest::Approx(0.0f));
    CHECK(p.e.world().get<Transform>(w)->position.x == doctest::Approx(1.0f));
    CHECK(p.e.world().get<Water>(w)->size.x == doctest::Approx(10.0f));
    // moved with [x, z] and no level, then undone: the position and the height come back
    Json moved = p.ok("water.add_lake", R"({"id":"lake","position":[-7,-8]})");
    CHECK(p.e.world().get<Transform>(w)->position.x == doctest::Approx(-7.0f));
    CHECK(p.e.world().get<Transform>(w)->position.y == doctest::Approx(5.0f));
    p.run_undo(moved["undo"]);
    CHECK(p.e.world().get<Transform>(w)->position.x == doctest::Approx(1.0f));
    CHECK(p.e.world().get<Transform>(w)->position.y == doctest::Approx(5.0f));
    // a second lake with another id
    p.ok("water.add_lake", R"({"position":[0,0,0]})");
    CHECK(p.water_count() == 2);

    Json fresh = p.ok("water.add_lake", R"({"position":[3,4],"id":"pond"})");
    p.run_undo(fresh["undo"]);
    CHECK_FALSE(p.e.world().find("pond"));
    CHECK(contains(p.refused("water.add_lake", R"({"position":[0,1,0],"level":4})"), "/level"));
    CHECK(contains(p.refused("water.add_lake", R"({"size":[3,3]})"), "position"));
    CHECK(contains(p.refused("water.add_lake", R"({"position":[0,0],"size":[3]})"), "/size"));
    p.ok("scene.spawn", R"({"id":"rock","components":{"Transform":{}}})");
    CHECK(contains(p.refused("water.add_lake", R"({"id":"rock","position":[0,0]})"), "no Water"));
    p.ok("scene.destroy", R"({"id":"lake"})");
    CHECK(p.water_count() == 1);
}

TEST_CASE("water.add_ocean: one ocean per scene, a second call updates it") {
    Project p(false);
    Json r = p.ok("water.add_ocean", R"({"level":2,"windSpeed":14,"swellHeight":1.5})");
    CHECK(r["created"] == true);
    CHECK(r["water"] == "ocean");
    const Entity w = p.e.world().find("ocean");
    REQUIRE(w);
    CHECK(p.e.world().get<Water>(w)->shape == WaterShape::Ocean);
    CHECK(p.e.world().get<Water>(w)->windSpeed == doctest::Approx(14.0f));
    CHECK(p.e.world().get<Transform>(w)->position.y == doctest::Approx(2.0f));
    Json s = p.ok("water.sample", R"({"position":[1000,0,-500]})");
    CHECK(s["covered"] == true);

    Json again = p.ok("water.add_ocean", R"({"windSpeed":6,"level":-1})");
    CHECK(again["updated"] == true);
    CHECK(p.water_count() == 1);
    CHECK(p.e.world().get<Water>(w)->windSpeed == doctest::Approx(6.0f));
    CHECK(p.e.world().get<Water>(w)->swellHeight == doctest::Approx(1.5f));  // a field left out stays
    CHECK(p.e.world().get<Transform>(w)->position.y == doctest::Approx(-1.0f));
    Json oc = p.ok("water.add_ocean", R"({"windSpeed":20,"level":7})");
    p.run_undo(oc["undo"]);
    CHECK(p.e.world().get<Water>(w)->windSpeed == doctest::Approx(6.0f));
    CHECK(p.e.world().get<Transform>(w)->position.y == doctest::Approx(-1.0f));
    CHECK(contains(p.refused("water.add_ocean", R"({"fetch":0})"), "/fetch"));
    CHECK(contains(p.refused("water.add_ocean", R"({"swellHeight":31})"), "/swellHeight"));
    p.ok("water.add_ocean", R"({"windSpeed":150})");
    CHECK(contains(p.refused("water.add_ocean", R"({"whitecaps":2})"), "/whitecaps"));
    CHECK(contains(p.refused("water.add_ocean", R"({"water":{"spline":"x"}})"), "/water/spline"));
}
