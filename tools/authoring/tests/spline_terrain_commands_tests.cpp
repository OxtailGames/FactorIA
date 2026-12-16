// M110 P5: terrain.apply_spline and terrain.remove_spline (tools/authoring/src/spline_terrain_commands.cpp): a road flattens a terrain, a
// river carves a bed, the physics collider follows, the foliage inside the band is cleared and comes back, a layer is painted, dryRun
// writes nothing and the errors teach.
#include <doctest.h>

#include <algorithm>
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

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

struct Project {
    stdfs::path dir;
    Engine e;
    Project() {
        authoring::install();
        dir = fs::make_temp_dir("fa_spline_terrain_cmd").value();
        stdfs::create_directories(dir / "scenes");
        std::ofstream(dir / "factoria.json", std::ios::binary)
            << R"({"format":"factoria.project/1","name":"SplineTerrain","id":"com.example.splineterrain","mainScene":"scenes/main.scene.json",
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
        // 65 x 65 samples over 64 x 64 m, a height range of 20 m (a sample is 0.0003 m), flat at y = 0
        ok("terrain.create", R"({"name":"g","size":[64,64],"resolution":65,"heightScale":20})");
        // a bumpy surface so that restoring is not trivially flat
        auto h = heights();
        for (int r = 0; r < 65; ++r)
            for (int col = 0; col < 65; ++col)
                h->data[std::size_t(r) * 65 + std::size_t(col)] = std::uint16_t(32768 + (col * 37 + r * 91) % 600);
        h->mark_dirty({0, 0, 64, 64});
        pristine = h->data;
    }
    ~Project() {
        e.shutdown();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    std::vector<std::uint16_t> pristine;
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
    std::shared_ptr<TerrainHeights> heights(const char* id = "g") {
        Entity en = e.world().find(id);
        REQUIRE(en);
        auto h = e.world().terrain().heights(e.world(), en);
        REQUIRE(h);
        return h;
    }
    // A road: a straight Spline from (-20, y, z) to (20, y, z) of width 6, at the world origin.
    void road(const char* id, double y, double z = 0.0, const char* axis = "x") {
        const std::string a = std::string(axis) == "x" ? "[-20," + std::to_string(y) + "," + std::to_string(z) + "]"
                                                       : "[" + std::to_string(z) + "," + std::to_string(y) + ",-20]";
        const std::string b = std::string(axis) == "x" ? "[20," + std::to_string(y) + "," + std::to_string(z) + "]"
                                                       : "[" + std::to_string(z) + "," + std::to_string(y) + ",20]";
        ok("scene.spawn", std::string(R"({"id":")") + id +
                              R"(","components":{"Spline":{"width":6,"points":[{"position":)" + a +
                              R"(,"mode":"corner"},{"position":)" + b + R"(,"mode":"corner"}]}}})");
    }
    double height(double x, double z) {
        float h = 0;
        REQUIRE(terrain_height_at(e.world(), e.world().find("g"), float(x), float(z), h));
        return double(h);
    }
    bool ray(double x, double z, double* y = nullptr) {
        auto r = call("physics.raycast", "{\"dimension\":\"3d\",\"origin\":[" + std::to_string(x) + ",300," +
                                             std::to_string(z) + "],\"direction\":[0,-1,0],\"maxDistance\":600}");
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        if (r.result["hit"] != true) return false;
        if (y) *y = r.result["point"][1].get<double>();
        return true;
    }
    // A Foliage entity with one instance per `positions` entry.
    void foliage(const char* id, const std::vector<Vec3>& positions) {
        std::vector<FoliageInstance> v(positions.size());
        for (std::size_t i = 0; i < v.size(); ++i) {
            v[i].position = positions[i];
            v[i].scale = 1.0f + float(i);
        }
        const std::string file = std::string("assets/foliage/") + id + ".foliage";
        REQUIRE(write_foliage(file, v, 1).ok());
        ok("scene.spawn", std::string(R"({"id":")") + id + R"(","components":{"Foliage":{"instances":")" + file +
                              R"(","meshes":["cube"]}}})");
    }
    std::vector<FoliageInstance> load(const char* id) {
        const Foliage* f = e.world().get<Foliage>(e.world().find(id));
        REQUIRE(f);
        auto r = read_foliage(f->instances, f->meshes.size());
        REQUIRE(r.ok());
        return *r;
    }
};

bool contains(const std::string& s, const char* part) { return s.find(part) != std::string::npos; }

}  // namespace

TEST_CASE("terrain.apply_spline: a road flattens the ground, the collider follows, remove gives it back bit for bit") {
    Project p;
    p.road("road", 4.0);
    p.ok("game.step", R"({"frames":2})");
    double y = 0;
    REQUIRE(p.ray(0, 0, &y));
    CHECK(y == doctest::Approx(double(p.pristine[std::size_t(32) * 65 + 32]) / 65535.0 * 20.0 - 10.0)
                   .epsilon(1e-2)
                   .scale(1.0));

    Json r = p.ok("terrain.apply_spline", R"({"spline":"road","falloff":8})");
    CHECK(r["terrain"] == "g");
    CHECK(r["mode"] == "flatten");
    CHECK(r["dryRun"] == false);
    CHECK(r["changedSamples"].get<int>() > 500);
    CHECK(r["modifiers"] == 1);
    CHECK(r["unsaved"] == true);
    CHECK(r["bounds"].size() == 4);
    CHECK(contains(r["undo"].get<std::string>(), "terrain.remove_spline"));
    CHECK(p.height(0.0, 0.0) == doctest::Approx(4.0).epsilon(1e-3));
    CHECK(p.height(10.0, 2.0) == doctest::Approx(4.0).epsilon(1e-3));
    // 25 m off the road the ground is the original one, bit for bit
    auto h = p.heights();
    CHECK(h->data[std::size_t(60) * 65 + 20] == p.pristine[std::size_t(60) * 65 + 20]);
    CHECK(h->data != p.pristine);

    p.ok("game.step", R"({"frames":2})");  // the collider rebuilds
    REQUIRE(p.ray(0, 0, &y));
    CHECK(y == doctest::Approx(4.0).epsilon(1e-2).scale(1.0));
    REQUIRE(p.ray(10, -2, &y));
    CHECK(y == doctest::Approx(4.0).epsilon(1e-2).scale(1.0));
    REQUIRE(p.ray(0, 28, &y));
    CHECK(y == doctest::Approx(double(p.pristine[std::size_t(60) * 65 + 32]) / 65535.0 * 20.0 - 10.0)
                   .epsilon(1e-2)
                   .scale(1.0));

    Json gone = p.ok("terrain.remove_spline", R"({"spline":"road"})");
    CHECK(gone["modifiers"] == 0);
    CHECK(p.heights()->data == p.pristine);
    p.ok("game.step", R"({"frames":2})");
    REQUIRE(p.ray(0, 0, &y));
    CHECK(y == doctest::Approx(double(p.pristine[std::size_t(32) * 65 + 32]) / 65535.0 * 20.0 - 10.0)
                   .epsilon(1e-2)
                   .scale(1.0));
}

TEST_CASE("terrain.apply_spline: a river carves a bed of depth below the curve and never raises the ground") {
    Project p;
    p.road("river", -1.0);  // the bank is at y = -1, the ground at about 0.0
    Json r = p.ok("terrain.apply_spline",
                  R"({"spline":"river","mode":"carve","depth":2,"falloff":6,"falloffShape":"linear"})");
    CHECK(r["mode"] == "carve");
    CHECK(p.height(0.0, 0.0) == doctest::Approx(-3.0).epsilon(1e-3));
    CHECK(p.height(-15.0, 1.0) == doctest::Approx(-3.0).epsilon(1e-3));
    // a curve above the ground changes nothing (carve never raises)
    p.ok("terrain.remove_spline", R"({"spline":"river"})");
    p.road("high", 30.0, 10.0);
    p.ok("terrain.apply_spline", R"({"spline":"high","mode":"carve","depth":1})");
    CHECK(p.heights()->data == p.pristine);
}

TEST_CASE("terrain.apply_spline: dryRun counts and writes nothing") {
    Project p;
    p.road("road", 4.0);
    p.foliage("grass", {{0, 0, 0}, {5, 0, 1}, {0, 0, 20}});
    const auto before = p.load("grass");
    Json r = p.ok("terrain.apply_spline", R"({"spline":"road","paintLayer":1,"clearFoliage":true,"dryRun":true})");
    CHECK(r["dryRun"] == true);
    CHECK(r["changedSamples"].get<int>() > 300);
    CHECK(r["paintedTexels"].get<int>() > 100);
    CHECK(r["foliageRemoved"] == 2);
    CHECK(r.contains("created") == false);
    CHECK(p.heights()->data == p.pristine);
    CHECK_FALSE(p.heights()->splat[0].valid());      // no splat map was made
    CHECK(p.heights()->splines == nullptr);          // no modifier was kept
    CHECK(p.load("grass").size() == before.size());  // the foliage file is as it was
    CHECK(p.e.world().get<Terrain3D>(p.e.world().find("g"))->splatMaps.size() == 0);
    CHECK_FALSE(stdfs::exists(p.dir / "assets/terrain/g.splat0.png"));
    // remove has nothing to remove
    CHECK(contains(p.refused("terrain.remove_spline", R"({"spline":"road"})"), "/spline"));
}

TEST_CASE("terrain.apply_spline: paintLayer makes the splat maps and paints the band; save writes the files") {
    Project p;
    p.road("road", 4.0);
    Json r =
        p.ok("terrain.apply_spline", R"({"spline":"road","paintLayer":1,"paintStrength":1,"falloff":6,"save":true})");
    CHECK(r["created"].size() == 1);
    CHECK(r["sceneChanged"] == true);
    CHECK(r["paintedTexels"].get<int>() > 100);
    CHECK(r["unsaved"] == false);
    bool wroteHeights = false, wroteSplat = false;
    for (const Json& f : r["saved"]) {
        if (contains(f.get<std::string>(), "height")) wroteHeights = true;
        if (contains(f.get<std::string>(), "splat0")) wroteSplat = true;
    }
    CHECK(wroteHeights);
    CHECK(wroteSplat);
    auto h = p.heights();
    REQUIRE(h->splat[0].valid());
    const TerrainSplat& m = h->splat[0];
    CHECK(m.size == 64);
    auto texel = [&](int c, int rr, int ch) {
        return int(m.rgba[(std::size_t(rr) * 64 + std::size_t(c)) * 4 + std::size_t(ch)]);
    };
    CHECK(texel(32, 31, 1) == 255);  // on the road: layer 1
    CHECK(texel(32, 31, 0) == 0);
    CHECK(texel(32, 60, 0) == 255);  // far from it: layer 0
    // remove puts the first layer back
    p.ok("terrain.remove_spline", R"({"spline":"road"})");
    CHECK(texel(32, 31, 0) == 255);
    CHECK(texel(32, 31, 1) == 0);
    CHECK(h->data == p.pristine);
}

TEST_CASE("terrain.apply_spline: clearFoliage removes the instances inside the flat band, and remove puts them back "
          "where they were") {
    Project p;
    p.road("road", 4.0);
    // 0, 1: on the road; 2: in the falloff; 3: far away; 4: past the road's end but within its width
    p.foliage("grass", {{0, 0, 0}, {-8, 0, 2.5f}, {0, 0, 5}, {0, 0, 20}, {22, 0, 0}});
    p.foliage("other", {{1, 0, 0}, {2, 0, 25}});
    const auto grass = p.load("grass");
    Json r = p.ok("terrain.apply_spline", R"({"spline":"road","clearFoliage":true,"foliage":["grass"]})");
    CHECK(r["foliageRemoved"] == 3);
    const auto left = p.load("grass");
    REQUIRE(left.size() == 2);
    CHECK(left[0].scale == grass[2].scale);
    CHECK(left[1].scale == grass[3].scale);
    CHECK(p.load("other").size() == 2);  // not named: untouched
    // apply again (a wider road): what was cleared is put back first, then the new band clears
    Json again =
        p.ok("terrain.apply_spline", R"({"spline":"road","clearFoliage":true,"foliage":["grass"],"width":12})");
    CHECK(again["foliageRestored"] == 3);
    CHECK(again["foliageRemoved"] == 4);  // (0,0,5) is inside the half-width 6 now
    CHECK(p.load("grass").size() == 1);
    p.ok("terrain.apply_spline", R"({"spline":"road","clearFoliage":true,"foliage":["grass"]})");
    CHECK(p.load("grass").size() == 2);
    Json gone = p.ok("terrain.remove_spline", R"({"spline":"road"})");
    CHECK(gone["foliageRestored"] == 3);
    const auto back = p.load("grass");
    REQUIRE(back.size() == grass.size());
    for (std::size_t i = 0; i < back.size(); ++i) {
        CHECK(back[i].scale == grass[i].scale);
        CHECK(back[i].position.x == grass[i].position.x);
        CHECK(back[i].position.z == grass[i].position.z);
    }
    // with no `foliage` list every Foliage entity that has a file is cleared
    p.ok("terrain.apply_spline", R"({"spline":"road","clearFoliage":true})");
    CHECK(p.load("grass").size() == 2);
    CHECK(p.load("other").size() == 1);
    p.ok("terrain.remove_spline", R"({"spline":"road"})");
    CHECK(p.load("other").size() == 2);
}

TEST_CASE("terrain.apply_spline: two splines compose by priority, in the same bits whatever the order of the calls") {
    Project p;
    p.road("a", 4.0);
    p.road("b", 7.0, 0.0, "z");
    p.ok("terrain.apply_spline", R"({"spline":"a"})");
    p.ok("terrain.apply_spline", R"({"spline":"b"})");
    const auto ab = p.heights()->data;
    CHECK(p.height(0.0, 0.0) == doctest::Approx(7.0).epsilon(1e-3));  // b is later in entity order
    p.ok("terrain.remove_spline", R"({"spline":"a"})");
    p.ok("terrain.remove_spline", R"({"spline":"b"})");
    CHECK(p.heights()->data == p.pristine);
    p.ok("terrain.apply_spline", R"({"spline":"b"})");
    p.ok("terrain.apply_spline", R"({"spline":"a"})");
    CHECK(p.heights()->data == ab);
    Json r = p.ok("terrain.apply_spline", R"({"spline":"a","priority":3})");
    CHECK(r["modifiers"] == 2);
    CHECK(p.height(0.0, 0.0) == doctest::Approx(4.0).epsilon(1e-3));
}

TEST_CASE("terrain.apply_spline: the spline's own edits apply again on the next frame") {
    Project p;
    p.road("road", 4.0);
    p.ok("terrain.apply_spline", R"({"spline":"road"})");
    CHECK(p.height(0.0, 0.0) == doctest::Approx(4.0).epsilon(1e-3));
    p.ok(
        "scene.set_component",
        R"({"id":"road","component":"Spline","fields":{"points":[{"position":[-20,9,0],"mode":"corner"},{"position":[20,9,0],"mode":"corner"}]}})");
    p.ok("game.step", R"({"frames":2})");
    CHECK(p.height(0.0, 0.0) == doctest::Approx(9.0).epsilon(1e-3));
    double y = 0;
    REQUIRE(p.ray(0, 0, &y));
    CHECK(y == doctest::Approx(9.0).epsilon(1e-2).scale(1.0));
    p.ok("scene.destroy", R"({"id":"road"})");
    p.ok("game.step", R"({"frames":2})");
    CHECK(p.heights()->data == p.pristine);
}

TEST_CASE("terrain.apply_spline: errors say which argument is wrong and how to fix it") {
    Project p;
    p.road("road", 4.0);
    p.ok("scene.spawn", R"({"id":"rock","components":{"Transform":{}}})");
    const std::vector<std::uint16_t> before = p.heights()->data;

    CHECK(contains(p.refused("terrain.apply_spline", "{}"), "spline"));
    const std::string typo = p.refused("terrain.apply_spline", R"({"spline":"raod"})");
    CHECK(contains(typo, "road"));  // did you mean
    const std::string noSpline = p.refused("terrain.apply_spline", R"({"spline":"rock"})");
    CHECK(contains(noSpline, "no Spline"));
    CHECK(contains(noSpline, "/spline"));
    CHECK(contains(noSpline, "road"));  // the entities that have one
    const std::string notTerrain = p.refused("terrain.apply_spline", R"({"spline":"road","terrain":"rock"})");
    CHECK(contains(notTerrain, "/terrain"));
    CHECK(contains(notTerrain, "g"));
    const std::string mode = p.refused("terrain.apply_spline", R"({"spline":"road","mode":"flatte"})");
    CHECK(contains(mode, "/mode"));
    CHECK(contains(mode, "flatten"));
    CHECK(contains(p.refused("terrain.apply_spline", R"({"spline":"road","falloffShape":"round"})"), "/falloffShape"));
    CHECK(contains(p.refused("terrain.apply_spline", R"({"spline":"road","width":-3})"), "width"));
    CHECK(contains(p.refused("terrain.apply_spline", R"({"spline":"road","falloff":1e300})"), "falloff"));
    CHECK(contains(p.refused("terrain.apply_spline", R"({"spline":"road","depth":99999})"), "depth"));
    CHECK(contains(p.refused("terrain.apply_spline", R"({"spline":"road","paintLayer":1.5})"), "/paintLayer"));
    CHECK(contains(p.refused("terrain.apply_spline", R"({"spline":"road","paintLayer":9})"), "paintLayer"));
    CHECK(contains(p.refused("terrain.apply_spline", R"({"spline":"road","paintStrength":2})"), "paintStrength"));
    CHECK(contains(p.refused("terrain.apply_spline", R"({"spline":"road","foliage":["rock"]})"), "/foliage"));
    const std::string notFoliage =
        p.refused("terrain.apply_spline", R"({"spline":"road","clearFoliage":true,"foliage":["rock"]})");
    CHECK(contains(notFoliage, "/foliage/0"));
    CHECK(contains(notFoliage, "no Foliage"));
    p.ok("scene.spawn", R"({"id":"point","components":{"Spline":{"points":[{"position":[0,0,0]}]}}})");
    CHECK(contains(p.refused("terrain.apply_spline", R"({"spline":"point"})"), "fewer than 2"));
    p.ok("scene.spawn", R"({"id":"flat2d","components":{"Spline":{"space":"2d"}}})");
    CHECK(contains(p.refused("terrain.apply_spline", R"({"spline":"flat2d"})"), "2D"));
    // nothing above changed anything
    CHECK(p.heights()->data == before);
    CHECK(p.heights()->splines == nullptr);

    // a second terrain makes `terrain` necessary
    p.ok("terrain.create", R"({"name":"h","size":[64,64],"resolution":65})");
    const std::string two = p.refused("terrain.apply_spline", R"({"spline":"road"})");
    CHECK(contains(two, "/terrain"));
    CHECK(contains(two, "g, h"));
    p.ok("terrain.apply_spline", R"({"spline":"road","terrain":"g"})");
    // removing: a spline with no modifier lists the ones that have one
    p.ok("scene.spawn", R"({"id":"road2","components":{"Spline":{}}})");
    const std::string none = p.refused("terrain.remove_spline", R"({"spline":"road2","terrain":"g"})");
    CHECK(contains(none, "/spline"));
    CHECK(contains(none, "road"));
}

TEST_CASE(
    "terrain.remove_spline: a sculpt made outside the band stays, and undo says the modifiers are not in its history") {
    Project p;
    p.road("road", 4.0);
    p.ok("terrain.apply_spline", R"({"spline":"road","falloff":6})");
    // a bump at x = -28, z = 8: inside the rectangle the modifier covers (its curve's box grown by width / 2 + falloff = 9 m) and beyond
    // the band at its end (8 m from the road's end at x = -20, farther than the 9 m reach)
    const auto before = p.heights()->data;
    Json s = p.ok("terrain.sculpt",
                  R"({"entity":"g","tool":"raise","center":[-28,8],"radius":2.5,"amount":3,"strength":1})");
    const auto sculpted = p.heights()->data;
    CHECK(sculpted != before);
    Json u = p.ok("terrain.undo", R"({"entity":"g"})");
    CHECK(contains(u["note"].get<std::string>(), "spline modifiers"));
    p.ok("terrain.redo", R"({"entity":"g"})");
    CHECK(p.heights()->data == sculpted);
    Json r = p.ok("terrain.remove_spline", R"({"spline":"road"})");
    CHECK(r["restoredSamples"].get<int>() > 300);
    // the road is gone, the bump is not: exactly the sculpted samples differ from the original
    int differing = 0;
    for (std::size_t i = 0; i < p.pristine.size(); ++i) {
        if (p.heights()->data[i] != p.pristine[i]) {
            ++differing;
            CHECK(sculpted[i] != before[i]);  // only samples of the stroke
        }
    }
    CHECK(differing > 5);
    // no modifier left: no note
    CHECK(
        p.ok("terrain.sculpt", R"({"entity":"g","tool":"raise","center":[-28,-8],"radius":2,"amount":1,"strength":1})")
            .contains("note") == false);
    CHECK_FALSE(p.ok("terrain.undo", R"({"entity":"g"})").contains("note"));
}

TEST_CASE("terrain.apply_spline: a curve outside the height range is reported, and a modifier lost to a reload is "
          "explained") {
    Project p;
    p.road("sky", 40.0);  // heightScale 20: the terrain holds 0 .. 20 m
    Json r = p.ok("terrain.apply_spline", R"({"spline":"sky"})");
    CHECK(r["clamped"].get<int>() > 300);
    REQUIRE(r.contains("warnings"));
    CHECK(contains(r["warnings"][0].get<std::string>(), "height range"));
    Json dry = p.ok("terrain.apply_spline", R"({"spline":"sky","dryRun":true})");
    CHECK(dry["clamped"] == r["clamped"]);
    p.road("fine", 5.0, 10.0);
    CHECK(p.ok("terrain.apply_spline", R"({"spline":"fine"})")["clamped"] == 0);
    CHECK_FALSE(p.ok("terrain.apply_spline", R"({"spline":"fine"})").contains("warnings"));
    // a spline with no modifier: the error says where modifiers live
    p.ok("terrain.remove_spline", R"({"spline":"sky"})");
    const std::string none = p.refused("terrain.remove_spline", R"({"spline":"sky"})");
    CHECK(contains(none, "memory"));
    CHECK(contains(none, "new original"));
}

TEST_CASE(
    "terrain.apply_spline: a paused engine (the editor's edit mode) shows an edit of the spline on its next frame") {
    Project p;
    p.road("road", 4.0);
    p.ok("terrain.apply_spline", R"({"spline":"road"})");
    CHECK(p.height(0.0, 0.0) == doctest::Approx(4.0).epsilon(1e-3));
    p.e.set_paused(true);
    p.ok(
        "scene.set_component",
        R"({"id":"road","component":"Spline","fields":{"points":[{"position":[-20,9,0],"mode":"corner"},{"position":[20,9,0],"mode":"corner"}]}})");
    CHECK(p.height(0.0, 0.0) == doctest::Approx(4.0).epsilon(1e-3));  // not before a frame
    p.e.frame(0.016);
    CHECK(p.height(0.0, 0.0) == doctest::Approx(9.0).epsilon(1e-3));
    p.ok("scene.destroy", R"({"id":"road"})");
    p.e.frame(0.016);
    CHECK(p.heights()->data == p.pristine);
}
