// terrain.from_map (M112 P4): a 3D Terrain from a painted map: orientation, biome paint, one undo, rerun, dryRun, errors.
#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <memory>
#include <string>

#include "fa/authoring/authoring.h"
#include "fa/core/capability.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/runtime/engine.h"
#include "fa/scene/components_world.h"
#include "fa/scene/spline.h"
#include "fa/scene/terrain.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

struct Project {
    stdfs::path dir;
    Engine e;
    Project() {
        authoring::install();
        dir = fs::make_temp_dir("fa_terrainfrommap").value();
        write(
            "factoria.json",
            R"({"format":"factoria.project/1","name":"FromMap","id":"com.example.tfrommap","mainScene":"scenes/main.scene.json",
                  "display":{"width":320,"height":180}})");
        write("scenes/main.scene.json", R"({"format": "factoria.scene/1", "entities": []})");
        // 9 x 9: the top-left 2 x 2 pixels are a mountain (white), the rest is the lowest ground
        GrayImage16 img;
        img.width = 9;
        img.height = 9;
        img.samples.assign(81, 0);
        for (int r = 0; r < 2; ++r)
            for (int c = 0; c < 2; ++c) img.samples[std::size_t(r) * 9 + std::size_t(c)] = 65535;
        const auto png = encode_png_gray16(img);
        stdfs::create_directories(dir / u8"assets/maps");
        std::ofstream(dir / u8"assets/maps/m.png", std::ios::binary)
            .write(reinterpret_cast<const char*>(png.data()), std::streamsize(png.size()));
        write("assets/maps/m.biomes.json",
              R"({"format":"factoria.biomes/1","biomes":[
                   {"name":"peak","minHeight":0.5,"layer":1},
                   {"name":"land","layer":0}]})");
        write("assets/maps/m.worldmap.json",
              R"({"format":"factoria.worldmap/1","elevation":"assets/maps/m.png","biomes":"assets/maps/m.biomes.json",
                  "size":64,"heightScale":100,"seaLevel":0})");
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        c.memoryStorage = true;
        std::string err;
        REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    }
    ~Project() {
        e.shutdown();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void write(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / stdfs::path(rel)).parent_path());
        std::ofstream(dir / stdfs::path(rel), std::ios::binary) << text;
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
    std::shared_ptr<TerrainHeights> heights(const char* id) {
        Entity en = e.world().find_by_id(id);
        REQUIRE(en);
        auto h = e.world().terrain().heights(e.world(), en);
        REQUIRE(h);
        return h;
    }
    double height(const char* id, double x, double z) {
        float h = 0;
        REQUIRE(terrain_height_at(e.world(), e.world().find_by_id(id), float(x), float(z), h));
        return double(h);
    }
    int count_prefix(const std::string& prefix) {
        int n = 0;
        for (Entity en : e.world().entities())
            if (e.world().id_of(en).compare(0, prefix.size(), prefix) == 0) ++n;
        return n;
    }
};

bool contains(const std::string& s, const std::string& part) { return s.find(part) != std::string::npos; }

const char* kArgs = R"({"entity":"world","map":"assets/maps/m.worldmap.json","resolution":33})";

}  // namespace

TEST_CASE("terrain.from_map makes the terrain and a mountain painted top-left lands at -X, -Z") {
    Project p;
    const Json r = p.ok("terrain.from_map", kArgs);
    CHECK(r["samples"] == 33);
    CHECK(r["size"] == 64);
    CHECK(r["createdEntity"] == true);
    CHECK(r["undoDepth"] == 1);
    Terrain3D* t = p.e.world().get<Terrain3D>(p.e.world().find_by_id("world"));
    REQUIRE(t);
    CHECK(t->size.x == 64.0f);
    CHECK(t->heightOffset == 0.0f);
    CHECK(t->heightScale == 100.0f);
    CHECK(p.height("world", -31.0, -31.0) > 70.0);  // the top-left of the picture is the north-west corner
    CHECK(p.height("world", 31.0, 31.0) < 1.0);
    CHECK(p.height("world", 31.0, -31.0) < 1.0);  // north-east
    CHECK(p.height("world", -31.0, 31.0) < 1.0);  // south-west
    // the peak biome (height >= 0.5) paints layer 1 at the mountain, layer 0 elsewhere
    auto h = p.heights("world");
    REQUIRE(h->splat[0].valid());
    const auto& s = h->splat[0];
    CHECK(s.rgba[1] == 255);  // texel (0,0): channel 1
    const std::size_t last = (std::size_t(s.size) * std::size_t(s.size) - 1) * 4;
    CHECK(s.rgba[last] == 255);  // the opposite corner: channel 0
    CHECK(r["biomes"]["peak"].get<int>() > 0);
    CHECK(r["biomes"]["land"].get<int>() > r["biomes"]["peak"].get<int>());
    CHECK(r["layersPainted"] == Json::parse("[0,1]"));
}

TEST_CASE("terrain.from_map is one undo step and the undo lines take everything back") {
    Project p;
    p.ok("terrain.create", R"({"name":"world","size":[64,64],"resolution":33})");
    const auto before = p.heights("world")->data;
    const Json r = p.ok("terrain.from_map", kArgs);
    CHECK(r["createdEntity"] == false);
    CHECK(p.heights("world")->undo_depth() == r["undoDepth"].get<int>());
    CHECK(p.heights("world")->data != before);
    p.ok("terrain.undo", R"({"entity":"world"})");
    CHECK(p.heights("world")->data == before);
    CHECK(!p.heights("world")->splat[0].valid());  // the splat map the command made is gone with the step
    CHECK(p.refused("terrain.undo", R"({"entity":"world"})").find("nothing_to_undo") != std::string::npos);  // ONE step
    p.ok("terrain.redo", R"({"entity":"world"})");
    CHECK(p.heights("world")->data != before);
    CHECK(p.heights("world")->splat[0].valid());
}

TEST_CASE("terrain.from_map: the same input gives the same terrain, again and on another entity") {
    Project p;
    const Json a = p.ok("terrain.from_map", kArgs);
    const auto first = p.heights("world")->data;
    const Json b = p.ok("terrain.from_map", kArgs);
    CHECK(b["changedSamples"] == 0);
    CHECK(p.heights("world")->data == first);
    p.ok("terrain.from_map", R"({"entity":"other","map":"assets/maps/m.worldmap.json","resolution":33})");
    CHECK(p.heights("other")->data == first);
    CHECK(a["maxHeight"] == b["maxHeight"]);
}

TEST_CASE("terrain.from_map dryRun reports and writes nothing") {
    Project p;
    const Json r = p.ok("terrain.from_map",
                        R"({"entity":"world","map":"assets/maps/m.worldmap.json","resolution":33,"dryRun":true})");
    CHECK(r["dryRun"] == true);
    CHECK(r["biomes"]["peak"].get<int>() > 0);
    CHECK(!p.e.world().find_by_id("world"));
    CHECK(!stdfs::exists(p.dir / u8"assets/terrain"));
    CHECK(r["undo"].empty());
}

TEST_CASE("terrain.from_map errors name the pointer and teach") {
    Project p;
    CHECK(contains(p.refused("terrain.from_map", R"({"entity":"world"})"), "/map"));
    CHECK(
        contains(p.refused("terrain.from_map",
                           R"({"entity":"world","map":"assets/maps/m.worldmap.json","elevation":"assets/maps/m.png"})"),
                 "/elevation"));
    CHECK(contains(p.refused("terrain.from_map", R"({"entity":"world","map":"assets/maps/nope.worldmap.json"})"),
                   "nope"));
    CHECK(contains(
        p.refused("terrain.from_map", R"({"entity":"world","map":"assets/maps/m.worldmap.json","resolution":40})"),
        "/resolution"));
    CHECK(contains(p.refused("terrain.from_map",
                             R"({"entity":"world","map":"assets/maps/m.worldmap.json","save":true,"dryRun":true})"),
                   "/save"));
    CHECK(contains(
        p.refused("terrain.from_map", R"({"entity":"world","map":"assets/maps/m.worldmap.json","rivers":"yes"})"),
        "/rivers"));
    CHECK(contains(p.refused("terrain.from_map", R"({"entity":"world","map":"assets/maps/m.worldmap.json","seed":-1})"),
                   "seed"));
    const std::string bigSeed =
        p.refused("terrain.from_map", R"({"entity":"world","map":"assets/maps/m.worldmap.json","seed":2147483648})");
    CHECK(contains(bigSeed, "/seed"));
    CHECK(contains(bigSeed, "2147483647"));  // the message names the largest seed
    CHECK(contains(p.refused("terrain.from_map", R"({"entity":"world","map":"/etc/x.worldmap.json"})"), "/map"));
    CHECK(!p.e.world().find_by_id("world"));  // nothing was made by the refusals
    p.ok("scene.spawn", R"({"id":"plain"})");
    CHECK(contains(p.refused("terrain.from_map", R"({"entity":"plain","map":"assets/maps/m.worldmap.json"})"),
                   "no Terrain"));
}

TEST_CASE("terrain.from_map refuses a resolution that differs from the terrain's heightmap and a biome layer the "
          "terrain lacks") {
    Project p;
    p.ok("terrain.create", R"({"name":"world","size":[64,64],"resolution":65})");
    CHECK(contains(
        p.refused("terrain.from_map", R"({"entity":"world","map":"assets/maps/m.worldmap.json","resolution":33})"),
        "/resolution"));
    p.ok("scene.set_component", R"({"id":"world","component":"Terrain","fields":{"layers":[{"name":"grass"}]}})");
    const std::string err = p.refused("terrain.from_map", R"({"entity":"world","map":"assets/maps/m.worldmap.json"})");
    CHECK(contains(err, "/biomes/0/layer"));
}

TEST_CASE("terrain.from_map: the biomes' scatter rules become entities and a rerun replaces them") {
    Project p;
    p.write("assets/maps/m.biomes.json",
            R"({"format":"factoria.biomes/1","biomes":[
                 {"name":"peak","minHeight":0.5,"layer":1},
                 {"name":"land","layer":0,"scatter":[{"meshes":[{"mesh":"assets/models/oak.glb","weight":1}],"density":0.02}]}]})");
    const Json r = p.ok("terrain.from_map", kArgs);
    CHECK(r["scatterRules"] == 1);
    CHECK(p.count_prefix("world_map_scatter_") == 1);
    Entity rule = p.e.world().find_by_id("world_map_scatter_1_land_1");
    REQUIRE(rule);
    const ScatterRule* sr = p.e.world().get<ScatterRule>(rule);
    REQUIRE(sr);
    CHECK(sr->layerMask == 1);
    const Json again = p.ok("terrain.from_map", kArgs);
    CHECK(again["replaced"]["scatterRules"] == 1);
    CHECK(p.count_prefix("world_map_scatter_") == 1);
    // the undo lines take the rule away again
    for (const Json& l : again["undo"]) {
        const std::string text = l.get<std::string>();
        const auto sp = text.find(' ');
        p.ok(text.substr(0, sp).c_str(), text.substr(sp + 1));
    }
    CHECK(p.count_prefix("world_map_scatter_") == 0);
}

namespace {

// A 33 x 33 picture that slopes from the west (high) to the east (low) with a round bowl in the east half: it has a river system
// and a lake. Written as assets/maps/w.png + w.worldmap.json (size 256 m, 100 m high, sea at 0).
void write_valley(Project& p) {
    GrayImage16 img;
    img.width = 33;
    img.height = 33;
    img.samples.assign(33 * 33, 0);
    for (int r = 0; r < 33; ++r)
        for (int c = 0; c < 33; ++c) {
            double v = 0.15 + 0.6 * (1.0 - double(c) / 32.0);
            const double dx = c - 22.0, dy = r - 16.0;
            if (dx * dx + dy * dy < 36.0) v -= 0.12 * (1.0 - (dx * dx + dy * dy) / 36.0);
            img.samples[std::size_t(r) * 33 + std::size_t(c)] = std::uint16_t(v * 65535.0);
        }
    const auto png = encode_png_gray16(img);
    std::ofstream(p.dir / u8"assets/maps/w.png", std::ios::binary)
        .write(reinterpret_cast<const char*>(png.data()), std::streamsize(png.size()));
    p.write(
        "assets/maps/w.worldmap.json",
        R"({"format":"factoria.worldmap/1","elevation":"assets/maps/w.png","size":256,"heightScale":100,"seaLevel":0,"seed":3})");
}

const char* kValley = R"({"entity":"world","map":"assets/maps/w.worldmap.json","resolution":129})";

}  // namespace

TEST_CASE("terrain.from_map makes the rivers and the lakes, the rivers carve and a rerun does not stack them") {
    Project p;
    write_valley(p);
    const Json a = p.ok("terrain.from_map", kValley);
    CHECK(a["rivers"].get<int>() > 0);
    CHECK(a["lakes"].get<int>() > 0);
    const int rivers = p.count_prefix("world_map_river_");
    const int lakes = p.count_prefix("world_map_lake_");
    CHECK(rivers == 2 * a["rivers"].get<int>());  // a Spline and its Water each
    CHECK(lakes == a["lakes"].get<int>());
    const auto first = p.heights("world")->data;
    const Json b = p.ok("terrain.from_map", kValley);
    CHECK(p.count_prefix("world_map_river_") == rivers);
    CHECK(p.count_prefix("world_map_lake_") == lakes);
    CHECK(b["replaced"]["rivers"] == a["rivers"]);
    CHECK(b["replaced"]["lakes"] == a["lakes"]);
    CHECK(b["changedSamples"] == 0);  // the carve is over the pristine heights: the stored ones do not change
    CHECK(p.heights("world")->data == first);
    // the same map without rivers is the pristine ground: next to the first river's spline the carved ground is lower
    Entity river = p.e.world().find_by_id("world_map_river_1");
    REQUIRE(river);
    const Spline* sp = p.e.world().get<Spline>(river);
    REQUIRE(sp);
    REQUIRE(sp->points.is_array());
    REQUIRE(sp->points.size() >= 2);
    const auto carved = p.heights("world")->data;
    p.ok("terrain.from_map",
         R"({"entity":"plain","map":"assets/maps/w.worldmap.json","resolution":129,"rivers":false})");
    const auto pristine = p.heights("plain")->data;
    REQUIRE(carved.size() == pristine.size());
    std::size_t lower = 0, higher = 0;
    for (std::size_t i = 0; i < carved.size(); ++i) {
        if (carved[i] < pristine[i]) ++lower;
        if (carved[i] > pristine[i]) ++higher;
    }
    CHECK(higher == 0);
    CHECK(lower > 0);
    const Json& mid = sp->points[sp->points.size() / 2]["position"];
    const double x = mid[0].get<double>(), z = mid[2].get<double>();
    CHECK(p.height("world", x, z) < p.height("plain", x, z));
}

TEST_CASE("terrain.from_map: the undo lines of a run with rivers and lakes leave only the terrain") {
    Project p;
    write_valley(p);
    const Json a = p.ok("terrain.from_map", kValley);
    REQUIRE(a["undo"].size() > 2);
    for (const Json& l : a["undo"]) {
        const std::string text = l.get<std::string>();
        const auto sp = text.find(' ');
        p.ok(text.substr(0, sp).c_str(), text.substr(sp + 1));
    }
    CHECK(p.count_prefix("world_map_") == 0);
    CHECK(!p.e.world().find_by_id("world"));  // the terrain was made by the run: it goes too
}

TEST_CASE("terrain.from_map: the undo lines put an existing terrain back, heights and fields") {
    Project p;
    write_valley(p);
    p.ok("terrain.create", R"({"name":"world","size":[64,64],"resolution":129})");
    const auto before = p.heights("world")->data;
    const Json a = p.ok("terrain.from_map", kValley);
    REQUIRE(a["rivers"].get<int>() > 0);
    CHECK(p.heights("world")->data != before);
    for (const Json& l : a["undo"]) {
        const std::string text = l.get<std::string>();
        const auto sp = text.find(' ');
        p.ok(text.substr(0, sp).c_str(), text.substr(sp + 1));
    }
    CHECK(p.count_prefix("world_map_") == 0);
    CHECK(p.heights("world")->data == before);
    const Terrain3D* t = p.e.world().get<Terrain3D>(p.e.world().find_by_id("world"));
    REQUIRE(t);
    CHECK(t->size.x == 64.0f);
    CHECK(t->heightScale == 100.0f);  // terrain.create's default
}

TEST_CASE("terrain.from_map: a Terrain with no heightmap gets one, and the undo lines take it away again") {
    Project p;
    write_valley(p);
    p.ok("scene.spawn", R"({"id":"world","components":{"Terrain":{}}})");
    const Json a = p.ok("terrain.from_map", kValley);
    REQUIRE(a["rivers"].get<int>() > 0);
    const Terrain3D* t = p.e.world().get<Terrain3D>(p.e.world().find_by_id("world"));
    REQUIRE(t);
    CHECK(!t->heightmap.empty());
    CHECK(p.heights("world")->splat[0].valid());
    for (const Json& l : a["undo"]) {
        const std::string text = l.get<std::string>();
        const auto sp = text.find(' ');
        p.ok(text.substr(0, sp).c_str(),
             text.substr(sp + 1));  // terrain.undo must find its step before the heightmap goes
    }
    t = p.e.world().get<Terrain3D>(p.e.world().find_by_id("world"));
    REQUIRE(t);
    CHECK(t->heightmap.empty());
    bool anySplat = false;
    if (t->splatMaps.is_array())
        for (const Json& s : t->splatMaps) anySplat = anySplat || (s.is_string() && !s.get<std::string>().empty());
    CHECK(!anySplat);
    CHECK(p.count_prefix("world_map_") == 0);
}

TEST_CASE("terrain.from_map: a Terrain.splatMaps path outside the project is refused before any change") {
    Project p;
    CommandCapabilityScope scope(capability_sets::mcp());
    p.ok("terrain.create", R"({"name":"world","size":[64,64],"resolution":33})");
    p.ok("scene.set_component",
         R"({"id":"world","component":"Terrain","fields":{"splatMaps":["../fa_outside_splat.png"]}})");
    const auto before = p.heights("world")->data;
    CHECK(contains(p.refused("terrain.from_map", kArgs), "Terrain.splatMaps[0]"));
    CHECK(p.heights("world")->data == before);
    CHECK(p.heights("world")->undo_depth() == 0);
}

TEST_CASE("terrain.from_map: rivers false and lakes false make neither") {
    Project p;
    write_valley(p);
    const Json a =
        p.ok("terrain.from_map",
             R"({"entity":"world","map":"assets/maps/w.worldmap.json","resolution":129,"rivers":false,"lakes":false})");
    CHECK(a["rivers"] == 0);
    CHECK(a["lakes"] == 0);
    CHECK(p.count_prefix("world_map_") == 0);
}

TEST_CASE("terrain.from_map: a rerun warns about a user entity that shares the prefix of the ones it deletes") {
    Project p;
    p.ok("terrain.from_map", kArgs);
    p.ok("scene.spawn", R"({"id":"world_map_river_mine"})");
    const Json again = p.ok("terrain.from_map", kArgs);
    bool warned = false;
    for (const Json& w : again["warnings"])
        if (w.get<std::string>().find("world_map_river_mine") != std::string::npos) warned = true;
    CHECK(warned);
    CHECK_FALSE(p.e.world().find_by_id("world_map_river_mine"));
}

TEST_CASE("terrain.from_map: a rerun warns about a user entity under the lake and the scatter prefixes too") {
    Project p;
    p.ok("terrain.from_map", kArgs);
    p.ok("scene.spawn", R"({"id":"world_map_lake_mine"})");
    p.ok("scene.spawn", R"({"id":"world_map_scatter_mine"})");
    const Json again = p.ok("terrain.from_map", kArgs);
    bool lake = false, scatter = false;
    for (const Json& w : again["warnings"]) {
        const std::string text = w.get<std::string>();
        if (text.find("world_map_lake_mine") != std::string::npos) lake = true;
        if (text.find("world_map_scatter_mine") != std::string::npos) scatter = true;
    }
    CHECK(lake);
    CHECK(scatter);
    CHECK_FALSE(p.e.world().find_by_id("world_map_lake_mine"));  // like the river one: a rerun takes it away
    CHECK_FALSE(p.e.world().find_by_id("world_map_scatter_mine"));
}
