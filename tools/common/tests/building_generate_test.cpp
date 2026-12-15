// building.generate and the `building` operation as a model document (docs/modeling/MODELING_SHAPES.md, "Buildings"): the document it
// writes, its knobs, model.variants on it, and the errors with their JSON pointers. The generator itself is tested in
// engine/scene/tests/test_model_building.cpp.
#include <doctest.h>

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
        CHECK((roof == "flat" || roof == "gabled" || roof == "shed"));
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
