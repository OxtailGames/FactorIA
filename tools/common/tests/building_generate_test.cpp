// building.generate and the `building` operation as a model document (docs/modeling/MODELING_SHAPES.md, "Buildings"): the document it
// writes, its knobs, model.variants on it, and the errors with their JSON pointers. The generator itself is tested in
// engine/scene/tests/test_model_building.cpp.
#include <doctest.h>

#include <cmath>
#include <fstream>
#include <set>

#include "asset_test_helpers.h"
#include "fa/core/fs.h"
#include "fa/scene/model_doc.h"
#include "fa/scene/model_modifiers.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/tooling.h"

using namespace fa;
using namespace fa::testing;
namespace stdfs = std::filesystem;

namespace {

struct BuildingProject {
    ScratchShareHome home;
    TempDir tmp;
    std::string dir;
    CommandRegistry reg;
    BuildingProject() {
        dir = tmp.str();
        REQUIRE(create_project(dir, "3d-empty").ok());
        register_tooling_commands(reg, dir);
    }
    stdfs::path file(const std::string& rel) const {
        return stdfs::path(dir) / stdfs::path(std::u8string(rel.begin(), rel.end()));
    }
    CommandResult call(const std::string& name, const Json& args) const { return reg.call(name, args); }
    Json ok(const std::string& name, const Json& args) const {
        CommandResult r = reg.call(name, args);
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result;
    }
};

const Json kHouse = {{"path", "assets/models/house.model.json"},
                     {"footprint", {{0, 0}, {10, 0}, {10, 6}, {0, 6}}},
                     {"floors", 2},
                     {"roof", "gabled"},
                     {"roofPitch", 35},
                     {"windowSpacing", 2.6},
                     {"seed", 4},
                     {"bake", false}};

bool has(const std::string& s, const std::string& needle) { return s.find(needle) != std::string::npos; }

}  // namespace

TEST_CASE("building.generate: writes one building node with its knobs and the document builds closed") {
    BuildingProject p;
    const Json r = p.ok("building.generate", kHouse);
    CHECK(has(r.dump(), "house.model.json"));
    auto doc = parse_json(read_all(p.file("assets/models/house.model.json")), "house").value();
    REQUIRE(doc["nodes"].size() == 1);
    CHECK(doc["nodes"][0]["op"] == "building");
    for (const char* k : {"floors", "floorHeight", "roof", "roofPitch", "windowSpacing", "seed"}) {
        CHECK(doc["knobs"].contains(k));
        CHECK(doc["nodes"][0][k]["$knob"] == k);
    }
    CHECK(doc["knobs"]["floors"]["default"] == 2);
    CHECK(doc["knobs"]["roof"]["default"] == "gabled");

    const Json info = p.ok("model.info", {{"path", "assets/models/house.model.json"}});
    CHECK(info["valid"] == true);
    const std::string text = info.dump();
    CHECK(has(text, "\"wall\""));
    CHECK(has(text, "\"window\""));
    CHECK(has(text, "\"door\""));
    CHECK(has(text, "\"trim\""));
    CHECK(has(text, "\"roof\""));
}

TEST_CASE("building.generate: the same call writes the same bytes, and an existing file needs overwrite") {
    BuildingProject a, b;
    a.ok("building.generate", kHouse);
    b.ok("building.generate", kHouse);
    CHECK(read_all(a.file("assets/models/house.model.json")) == read_all(b.file("assets/models/house.model.json")));
    CommandResult again = a.call("building.generate", kHouse);
    CHECK_FALSE(again.ok);
    Json over = kHouse;
    over["overwrite"] = true;
    over["floors"] = 3;
    a.ok("building.generate", over);
    auto doc = parse_json(read_all(a.file("assets/models/house.model.json")), "house").value();
    CHECK(doc["knobs"]["floors"]["default"] == 3);
}

TEST_CASE("building.generate: a footprint that crosses itself is refused with its JSON pointer and writes nothing") {
    BuildingProject p;
    Json bad = kHouse;
    bad["footprint"] = {{0, 0}, {4, 4}, {4, 0}, {0, 4}};
    CommandResult r = p.call("building.generate", bad);
    REQUIRE_FALSE(r.ok);
    const std::string text = r.error.dump();
    CHECK(has(text, "/nodes/0/footprint"));
    CHECK(has(text, "crosses or touches"));
    CHECK_FALSE(stdfs::exists(p.file("assets/models/house.model.json")));

    Json noFootprint = kHouse;
    noFootprint.erase("footprint");
    CHECK_FALSE(p.call("building.generate", noFootprint).ok);

    Json badDoor = kHouse;
    badDoor["door"] = 9;
    r = p.call("building.generate", badDoor);
    REQUIRE_FALSE(r.ok);
    CHECK(has(r.error.dump(), "/nodes/0/door"));

    Json crowded = kHouse;
    crowded["windowWidth"] = 2.5;  // wider than the spacing minus 0.2
    r = p.call("building.generate", crowded);
    REQUIRE_FALSE(r.ok);
    CHECK(has(r.error.dump(), "/nodes/0/windowSpacing"));

    Json tall = kHouse;
    tall["windowHeight"] = 3;
    r = p.call("building.generate", tall);
    REQUIRE_FALSE(r.ok);
    CHECK(has(r.error.dump(), "/nodes/0/windowHeight"));
}

TEST_CASE(
    "building.generate: a footprint with a roof other than flat on an L gets a warning, parts take their materials") {
    BuildingProject p;
    Json l = kHouse;
    l["footprint"] = {{0, 0}, {8, 0}, {8, 4}, {4, 4}, {4, 8}, {0, 8}};
    l["materials"] = {{"brick", {{"color", {0.6, 0.25, 0.2, 1}}}}, {"tile", {{"color", {0.4, 0.1, 0.1, 1}}}}};
    l["wallMaterial"] = "brick";
    l["roofMaterial"] = "tile";
    const Json info = (p.ok("building.generate", l), p.ok("model.info", {{"path", "assets/models/house.model.json"}}));
    const std::string text = info.dump();
    CHECK(has(text, "the roof is flat"));
    CHECK(has(text, "brick"));
    CHECK(has(text, "tile"));

    Json unknown = kHouse;
    unknown["path"] = "assets/models/other.model.json";
    unknown["wallMaterial"] = "nope";
    unknown["footprint"] = {{0, 0}, {8, 0}, {8, 4}, {0, 4}};
    CommandResult r = p.call("building.generate", unknown);
    REQUIRE_FALSE(r.ok);
    CHECK(has(r.error.dump(), "/nodes/0/wallMaterial"));
}

TEST_CASE("building.generate: model.variants draws other buildings from the knobs") {
    BuildingProject p;
    p.ok("building.generate", kHouse);
    const Json r = p.ok("model.variants", {{"path", "assets/models/house.model.json"},
                                           {"count", 6},
                                           {"seed", 3},
                                           {"dryRun", true},
                                           {"vary", {"floors", "roof", "roofPitch", "seed"}}});
    REQUIRE(r["variants"].size() >= 2);
    std::set<std::string> seen;
    for (const Json& v : r["variants"]) {
        seen.insert(v["knobs"].dump());
        const long floors = v["knobs"]["floors"].get<long>();
        CHECK(floors >= 1);
        CHECK(floors <= kBuildingMaxFloors);
        const std::string roof = v["knobs"]["roof"].get<std::string>();
        CHECK((roof == "flat" || roof == "gabled" || roof == "shed" || roof == "hipped"));
    }
    CHECK(seen.size() == r["variants"].size());
}

TEST_CASE(
    "building.generate: knob ranges follow the operation, so any value it accepts is written and variants stay valid") {
    BuildingProject p;
    Json tall = kHouse;
    tall["floors"] = 20;
    tall["floorHeight"] = 7.5;
    tall["roofPitch"] = 70;
    tall["seed"] = 123456;
    tall["windowSpacing"] = 8;
    p.ok("building.generate", tall);

    Json wide = kHouse;
    wide["path"] = "assets/models/wide.model.json";
    wide["windowWidth"] = 1.5;
    wide["windowSpacing"] = 1.8;
    wide["footprint"] = {{0, 0}, {14, 0}, {14, 8}, {0, 8}};
    p.ok("building.generate", wide);

    for (const char* path : {"assets/models/house.model.json", "assets/models/wide.model.json"}) {
        for (const char* knob : {"floorHeight", "windowSpacing"}) {
            const Json r = p.ok("model.variants",
                                {{"path", path}, {"count", 24}, {"seed", 11}, {"dryRun", true}, {"vary", {knob}}});
            CHECK(r["variants"].size() >= 2);
        }
    }
}

// ---- building.street ------------------------------------------------------------------------------------------------------------

namespace {

const char* kSceneFile = "scenes/main.scene.json";

// Adds the entity "road" (a straight Spline 100 m long and 6 m wide along +X) to the scene of the project.
void add_road(const BuildingProject& p, const char* splineJson = nullptr) {
    auto scene = parse_json(read_all(p.file(kSceneFile)), "scene").value();
    scene["entities"].push_back(Json::object(
        {{"id", "road"},
         {"name", "Main Road"},
         {"components",
          Json::object(
              {{"Transform", Json::object({{"position", Json::array({0, 0, 0})}})},
               {"Spline",
                parse_json(
                    splineJson
                        ? splineJson
                        : R"({"points":[{"position":[0,0,0],"mode":"corner"},{"position":[100,0,0],"mode":"corner"}],"width":6})",
                    "spline")
                    .value()}})}}));
    std::ofstream(p.file(kSceneFile), std::ios::binary | std::ios::trunc) << scene.dump(2);
}

Json street_args() {
    return Json::object(
        {{"scene", kSceneFile}, {"spline", "road"}, {"floors", {2, 3}}, {"variants", 3}, {"bake", false}});
}

Json scene_of(const BuildingProject& p) { return parse_json(read_all(p.file(kSceneFile)), "scene").value(); }

const Json* find_named(const Json& list, const std::string& name) {
    for (const Json& e : list) {
        if (e.value("name", std::string()) == name) return &e;
        if (e.contains("children"))
            if (const Json* c = find_named(e["children"], name)) return c;
    }
    return nullptr;
}

std::size_t count_named(const Json& list, const std::string& name) {
    std::size_t n = 0;
    for (const Json& e : list) {
        if (e.value("name", std::string()) == name) ++n;
        if (e.contains("children")) n += count_named(e["children"], name);
    }
    return n;
}

}  // namespace

TEST_CASE("building.street: writes the documents and one entity per lot under a parent next to the spline") {
    BuildingProject p;
    add_road(p);
    const Json r = p.ok("building.street", street_args());
    CHECK(r["lots"]["count"] == 14);  // floor(100 / 13) per side
    CHECK(r["lots"]["left"] == 7);
    CHECK(r["lots"]["right"] == 7);
    CHECK(r["parent"]["created"] == true);
    CHECK(r["variants"] == 3);
    REQUIRE(r["documents"].size() >= 2);
    for (const Json& d : r["documents"]) {
        CHECK(stdfs::exists(p.file(d["path"].get<std::string>())));
        CHECK(p.ok("model.info", {{"path", d["path"]}})["valid"] == true);
    }
    const Json scene = scene_of(p);
    const Json* parent = find_named(scene["entities"], "Main Road_street");
    REQUIRE(parent);
    CHECK((*parent)["children"].size() == 14);
    CHECK(scene["entities"].size() == 3);  // camera, road, the street right after the road
    CHECK(scene["entities"][2]["name"] == "Main Road_street");
    std::set<std::string> ids, meshes;
    for (const Json& e : (*parent)["children"]) {
        ids.insert(e["id"].get<std::string>());
        meshes.insert(e["components"]["MeshRenderer"]["mesh"].get<std::string>());
        const Json& t = e["components"]["Transform"];
        const double z = t["position"][2].get<double>(), yaw = t["rotation"][1].get<double>();
        CHECK(std::fabs(std::fabs(z) - 13.0) < 1e-3);  // 3 (half the road) + 2 (setback) + 8 (half the depth)
        // the door faces the road: yaw 180 on the right side (z > 0), 0 on the left
        CHECK(std::fabs(z > 0 ? std::fabs(yaw) - 180.0 : yaw) < 1e-3);
    }
    CHECK(ids.size() == 14);
    CHECK(meshes.size() >= 2);
    CHECK(meshes.size() <= 3);
    for (const std::string& m : meshes) CHECK(has(m, "assets/models/main_road_street/"));
}

TEST_CASE("building.street: it bakes each document, and a second run replaces the lots") {
    BuildingProject p;
    add_road(p);
    Json args = street_args();
    args["bake"] = true;
    args["variants"] = 2;
    const Json first = p.ok("building.street", args);
    for (const Json& d : first["documents"]) CHECK(stdfs::exists(p.file(d["output"].get<std::string>())));
    const std::string sceneAfterFirst = read_all(p.file(kSceneFile));
    const Json again = p.ok("building.street", args);
    CHECK(again["parent"]["created"] == false);
    CHECK(again["lots"]["replaced"] == 14);
    CHECK(read_all(p.file(kSceneFile)) == sceneAfterFirst);
    CHECK(count_named(scene_of(p)["entities"], "Main Road_street") == 1);

    // another size replaces the children of the same parent: one side, wider lots
    args["side"] = "right";
    args["lotWidth"] = 20;
    const Json other = p.ok("building.street", args);
    CHECK(other["lots"]["count"] == 4);  // floor(100 / 21)
    CHECK(other["lots"]["replaced"] == 14);
    const Json scene = scene_of(p);
    CHECK(count_named(scene["entities"], "Main Road_street") == 1);
    CHECK((*find_named(scene["entities"], "Main Road_street"))["children"].size() == 4);
    // another seed gives another street
    const std::string before = read_all(p.file(kSceneFile));
    args["seed"] = 99;
    p.ok("building.street", args);
    CHECK(read_all(p.file(kSceneFile)) != before);
}

TEST_CASE("building.street: an existing parent keeps its place and its other children; a tight bend skips lots") {
    BuildingProject p;
    add_road(p, R"({"closed":true,"width":6,"points":[
        {"position":[20,0,0],"mode":"bezier","tangentIn":[0,0,-11.046],"tangentOut":[0,0,11.046]},
        {"position":[0,0,20],"mode":"bezier","tangentIn":[11.046,0,0],"tangentOut":[-11.046,0,0]},
        {"position":[-20,0,0],"mode":"bezier","tangentIn":[0,0,11.046],"tangentOut":[0,0,-11.046]},
        {"position":[0,0,-20],"mode":"bezier","tangentIn":[-11.046,0,0],"tangentOut":[11.046,0,0]}]})");
    auto scene = scene_of(p);
    scene["entities"].push_back(
        Json::object({{"id", "town"},
                      {"name", "Town"},
                      {"children", Json::array({Json::object({{"id", "old"}, {"name", "Old"}})})}}));
    std::ofstream(p.file(kSceneFile), std::ios::binary | std::ios::trunc) << scene.dump(2);
    Json args = street_args();
    args["parent"] = "Town";
    const Json r = p.ok("building.street", args);
    CHECK(r["parent"]["created"] == false);
    CHECK(r["parent"]["id"] == "town");
    CHECK(r["lots"]["replaced"] == 0);  // "Old" is not one of the street's lots: it stays, and the result says so
    CHECK(has(r["warnings"].dump(), "old"));
    const int cells = int(125.66 / 13.0);
    CHECK(r["lots"]["count"].get<int>() < 2 * cells);
    CHECK(r["lots"]["skippedOverlap"].get<int>() + r["lots"]["skippedRoad"].get<int>() > 0);
    CHECK(has(r.dump(), "inside of a bend"));
    const Json after = scene_of(p);
    CHECK(count_named(after["entities"], "Old") == 1);
    CHECK(after["entities"].size() == 3);  // camera, road, town: no new parent

    // a second run replaces the lots (town_l<n>, town_r<n>) and still keeps "Old"
    const Json again = p.ok("building.street", args);
    CHECK(again["lots"]["replaced"] == r["lots"]["count"]);
    const Json final = scene_of(p);
    const Json* town = find_named(final["entities"], "Town");
    REQUIRE(town);
    CHECK((*town)["children"].size() == 1 + r["lots"]["count"].get<std::size_t>());
    CHECK(count_named(final["entities"], "Old") == 1);
}

TEST_CASE("building.street: a parent that is a level root loses none of its children") {
    BuildingProject p;
    add_road(p);
    auto scene = scene_of(p);
    scene["entities"].push_back(Json::object(
        {{"id", "level"},
         {"name", "Level"},
         {"children",
          Json::array(
              {Json::object({{"id", "hero"}, {"name", "Hero"}}),
               Json::object({{"id", "l1"},
                             {"name", "Tree"},
                             {"children", Json::array({Json::object({{"id", "leaf"}, {"name", "Leaf"}})})}})})}}));
    std::ofstream(p.file(kSceneFile), std::ios::binary | std::ios::trunc) << scene.dump(2);
    Json args = street_args();
    args["parent"] = "Level";
    const Json r = p.ok("building.street", args);
    CHECK(r["lots"]["replaced"] == 0);
    const Json after = scene_of(p);
    CHECK(count_named(after["entities"], "Hero") == 1);
    CHECK(count_named(after["entities"], "Leaf") == 1);
    CHECK((*find_named(after["entities"], "Level"))["children"].size() == 2 + r["lots"]["count"].get<std::size_t>());
}

TEST_CASE("building.street: two streets that share a folder do not overwrite each other; fewer variants leave stale "
          "documents") {
    BuildingProject p;
    add_road(p);
    Json args = street_args();
    args["parent"] = "Houses A";  // slug houses_a
    const Json first = p.ok("building.street", args);
    CHECK(first["stale"].empty());
    const std::string doc = first["documents"][0]["path"].get<std::string>();
    const std::string before = read_all(p.file(doc));
    // another parent with the same slug and no `folder`: refused, nothing changes
    args["parent"] = "houses-a";
    const std::string sceneBefore = read_all(p.file(kSceneFile));
    CommandResult clash = p.call("building.street", args);
    CHECK_FALSE(clash.ok);
    CHECK(has(clash.error.dump(), "folder"));
    CHECK(read_all(p.file(doc)) == before);
    CHECK(read_all(p.file(kSceneFile)) == sceneBefore);
    args["folder"] = "assets/models/main_road_b";
    p.ok("building.street", args);
    CHECK(read_all(p.file(doc)) == before);

    // the same street with fewer variants: the documents of the later variants are listed, not deleted
    args = street_args();
    args["parent"] = "Houses A";
    args["variants"] = 1;
    const Json fewer = p.ok("building.street", args);
    CHECK(fewer["stale"].size() >= 2);
    for (const Json& s : fewer["stale"]) CHECK(stdfs::exists(p.file(s["path"].get<std::string>())));
    CHECK(has(fewer["warnings"].dump(), "stale"));
}

TEST_CASE("building.street: dryRun reports an existing .glb that no document made, and a closed that is not a bool") {
    BuildingProject p;
    add_road(p);
    Json args = street_args();
    args["bake"] = true;
    args["dryRun"] = true;
    const Json dry = p.ok("building.street", args);
    const std::string glb = dry["documents"][0]["output"].get<std::string>();
    stdfs::create_directories(p.file(glb).parent_path());
    std::ofstream(p.file(glb), std::ios::binary) << "not a model";
    CommandResult r = p.call("building.street", args);
    CHECK_FALSE(r.ok);
    CHECK(has(r.error.dump(), "overwrite"));
    args["overwrite"] = true;
    p.ok("building.street", args);

    BuildingProject q;
    add_road(
        q,
        R"({"closed":"yes","width":6,"points":[{"position":[0,0,0],"mode":"corner"},{"position":[100,0,0],"mode":"corner"}]})");
    CommandResult c = q.call("building.street", street_args());
    CHECK_FALSE(c.ok);
    CHECK(has(c.error.dump(), "closed"));
}

TEST_CASE("building.street: a fractional seed is refused, and an empty parent is the default name and folder") {
    BuildingProject p;
    add_road(p);
    Json args = street_args();
    args["seed"] = 1.5;
    CommandResult r = p.call("building.street", args);
    CHECK_FALSE(r.ok);
    CHECK(has(r.error.dump(), "/seed"));
    args = street_args();
    args["parent"] = "";
    const Json ok = p.ok("building.street", args);
    CHECK(ok["parent"]["name"] == "Main Road_street");
    CHECK(has(ok["documents"][0]["path"].get<std::string>(), "assets/models/main_road_street/"));
}

TEST_CASE("building.street: dryRun writes nothing") {
    BuildingProject p;
    add_road(p);
    const std::string before = read_all(p.file(kSceneFile));
    Json args = street_args();
    args["dryRun"] = true;
    const Json r = p.ok("building.street", args);
    CHECK(r["dryRun"] == true);
    CHECK(r["lots"]["count"] == 14);
    CHECK(read_all(p.file(kSceneFile)) == before);
    CHECK(!stdfs::exists(p.file("assets/models/main_road_street")));
}

TEST_CASE("building.street: errors name the argument, what is wrong and the fix") {
    BuildingProject p;
    add_road(p);
    const std::string before = read_all(p.file(kSceneFile));
    auto fails = [&](Json args, const std::string& needle) {
        CommandResult r = p.call("building.street", args);
        CHECK_FALSE(r.ok);
        CHECK_MESSAGE(has(r.error.dump(), needle), r.error.dump());
        CHECK(read_all(p.file(kSceneFile)) == before);
    };
    Json a = street_args();
    a["spline"] = "Main Raod";
    fails(a, "Did you mean");
    a["spline"] = "camera";
    fails(a, "no Spline component");
    a = street_args();
    a["scene"] = "scenes/mian.scene.json";
    fails(a, "scenes/main.scene.json");
    a = street_args();
    a["side"] = "lefft";
    fails(a, "/side");
    a = street_args();
    a["lotWidth"] = 0;
    fails(a, "/lotWidth");
    a = street_args();
    a["roofs"] = {"gabled", "hippd"};
    fails(a, "hipped");
    a = street_args();
    a["floors"] = {4, 2};
    fails(a, "/floors");
    a = street_args();
    a["margin"] = 7;
    fails(a, "/margin");
    a = street_args();
    a["building"] = {{"wallThicknes", 0.3}};
    fails(a, "/building/wallThicknes");
    a = street_args();
    a["variants"] = 100;
    fails(a, "/variants");
    a = street_args();
    a["colour"] = 1;
    fails(a, "colour");
}

TEST_CASE("building.generate: a hipped roof on any footprint, and the knob lists it") {
    BuildingProject p;
    Json l = kHouse;
    l["roof"] = "hipped";
    l["footprint"] = {{0, 0}, {12, 0}, {12, 5}, {6, 5}, {6, 9}, {0, 9}};
    p.ok("building.generate", l);
    auto doc = parse_json(read_all(p.file("assets/models/house.model.json")), "house").value();
    CHECK(doc["knobs"]["roof"]["default"] == "hipped");
    CHECK(has(doc["knobs"]["roof"]["choices"].dump(), "hipped"));
    CHECK(p.ok("model.info", {{"path", "assets/models/house.model.json"}})["valid"] == true);
}
