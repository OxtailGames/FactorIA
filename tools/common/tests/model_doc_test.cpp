// model.info, model.bake, model.create and model.edit: model documents as project files (docs/MODELING.md). The format, the kernel and the
// evaluator are tested in fa_scene (engine/scene/tests/test_model_doc.cpp, test_model_kernel.cpp); here: the files, the recipe, staleness,
// validation, the editing commands and their errors.
#include <doctest.h>

#include <cstdlib>
#include <fstream>

#include "asset_test_helpers.h"
#include "fa/core/json_schema.h"
#include "fa/scene/model_doc.h"
#include "fa/tooling/model_bake.h"
#include "fa/tooling/validate.h"
#include "fa_test_paths.h"

using namespace fa;
using namespace fa::testing;

namespace {

Json recipe_of_entry(const AssetsProject& p, const std::string& rel) {
    return p.manifest()["assets"][rel]["provenance"]["recipe"];
}

const char* kDoor = R"({"format": "factoria.model/1", "doc": "test door",
    "materials": {"wood": {"color": [0.55, 0.35, 0.2, 1]}, "brass": {"color": [0.8, 0.65, 0.3, 1], "metallic": 1}},
    "nodes": [
        {"op": "box", "id": "panel", "size": [1, 2, 0.08], "part": "door", "material": "wood"},
        {"op": "sphere", "id": "knob", "radius": 0.05, "position": [0.4, 0, 0.07], "part": "knob", "material": "brass"}]})";

bool contains(const Json& j, const std::string& needle) { return j.dump().find(needle) != std::string::npos; }

}  // namespace

TEST_CASE(
    "model.create: writes the document, bakes the .glb, records provenance and a recipe, and gives every node an id") {
    AssetsProject p;
    const Json r = p.ok(
        "model.create",
        {{"path", "assets/models/crate.model.json"},
         {"nodes", Json::array({{{"op", "box"}}, {{"op", "box"}, {"position", {0, 1, 0}}}, {{"op", "cylinder"}}})}});
    CHECK(r["output"] == "assets/models/crate.glb");
    CHECK(r["nodeCount"] == 3);
    CHECK(r["tree"][0]["id"] == "box_1");
    CHECK(r["tree"][1]["id"] == "box_2");
    CHECK(r["tree"][2]["id"] == "cylinder_1");
    CHECK(r["measurements"]["triangles"].get<int>() > 0);
    CHECK(r["provenance"]["provider"] == "factoria model.bake");

    const std::string glb = read_all(p.file("assets/models/crate.glb"));
    REQUIRE(glb.size() > 20);
    CHECK(glb.substr(0, 4) == "glTF");
    const Json saved = parse_json(read_all(p.file("assets/models/crate.model.json")), "doc").value();
    CHECK(saved["format"] == "factoria.model/1");
    CHECK(saved["nodes"][2]["id"] == "cylinder_1");

    const Json prov = p.manifest()["assets"]["assets/models/crate.glb"]["provenance"];
    CHECK(prov["kind"] == "model3d");
    CHECK(prov["source"] == "assets/models/crate.model.json");
    const Json recipe = recipe_of_entry(p, "assets/models/crate.glb");
    CHECK(recipe["command"] == "model.bake");
    CHECK(recipe["args"]["path"] == "assets/models/crate.model.json");
    REQUIRE(recipe["inputs"].size() == 1);
    CHECK(recipe["inputs"][0]["path"] == "assets/models/crate.model.json");

    auto again = p.call("model.create", {{"path", "assets/models/crate.model.json"}});
    CHECK_FALSE(again.ok);
    CHECK(again.error.dump().find("overwrite") != std::string::npos);
    CHECK(read_all(p.file("assets/models/crate.model.json")) == dump_json(saved));
    // the default is one box
    const Json def = p.ok("model.create", {{"path", "assets/models/one.model.json"}, {"bake", false}});
    CHECK(def["nodeCount"] == 1);
    CHECK(def["tree"][0]["op"] == "box");
    CHECK(def["bake"]["state"] == "missing");
    CHECK_FALSE(p.exists("assets/models/one.glb"));
}

TEST_CASE("model.create: a document with mistakes lists every issue with its pointer and writes nothing") {
    AssetsProject p;
    auto bad = p.call("model.create", {{"path", "assets/models/bad.model.json"},
                                       {"nodes", Json::array({{{"op", "cilinder"}},
                                                              {{"op", "box"}, {"sise", {1, 1, 1}}},
                                                              {{"op", "sphere"}, {"radius", -1}}})}});
    REQUIRE_FALSE(bad.ok);
    const std::string text = bad.error.dump();
    CHECK(text.find("cylinder") != std::string::npos);  // did you mean
    CHECK(text.find("/nodes/0") != std::string::npos);
    CHECK(text.find("size") != std::string::npos);
    CHECK(text.find("/nodes/2/radius") != std::string::npos);
    CHECK_FALSE(p.exists("assets/models/bad.model.json"));

    auto outside = p.call("model.create", {{"path", "models/x.model.json"}});
    CHECK_FALSE(outside.ok);
    auto suffix = p.call("model.create", {{"path", "assets/models/x.json"}});
    CHECK_FALSE(suffix.ok);
    auto typo = p.call("model.create", {{"path", "assets/models/x.model.json"}, {"nods", 1}});
    CHECK_FALSE(typo.ok);
}

TEST_CASE(
    "model.bake: bakes missing documents, skips fresh ones, dryRun writes nothing, the same bytes come out again") {
    AssetsProject p;
    write_all(p.file("assets/models/door.model.json"), kDoor);
    const Json plan = p.ok("model.bake", {{"dryRun", true}});
    REQUIRE(plan["wouldBake"].size() == 1);
    CHECK(plan["wouldBake"][0]["reason"] == "missing");
    CHECK_FALSE(p.exists("assets/models/door.glb"));

    const Json r = p.ok("model.bake", {});
    REQUIRE(r["count"] == 1);
    CHECK(r["baked"][0]["out"] == "assets/models/door.glb");
    const Json& m = r["baked"][0]["measurements"];
    REQUIRE(m["parts"].size() == 2);
    CHECK(m["parts"][0]["part"] == "door");
    CHECK(m["parts"][0]["material"] == "wood");
    CHECK(m["parts"][1]["part"] == "knob");
    CHECK(m["bounds"]["size"][1].get<double>() == doctest::Approx(2.0).epsilon(0.001));
    CHECK(m["closed"] == true);

    const std::string glb = read_all(p.file("assets/models/door.glb"));
    CHECK(glb.find("\"part\":\"door\"") != std::string::npos);
    CHECK(glb.find("\"part\":\"knob\"") != std::string::npos);
    CHECK(glb.find("brass") != std::string::npos);

    const Json second = p.ok("model.bake", {});
    CHECK(second["count"] == 0);
    CHECK(second["unchanged"].size() == 1);
    CHECK(p.ok("model.bake", {{"path", "assets/models/door.model.json"}, {"force", true}})["count"] == 1);
    CHECK(read_all(p.file("assets/models/door.glb")) == glb);
}

TEST_CASE("model.bake: output.path moves the .glb; a file nothing baked is never replaced unless overwrite") {
    AssetsProject p;
    write_all(
        p.file("assets/models/door.model.json"),
        R"({"format": "factoria.model/1", "output": {"path": "assets/baked/door.glb"}, "nodes": [{"op": "box"}]})");
    p.ok("model.bake", {});
    CHECK(p.exists("assets/baked/door.glb"));
    CHECK_FALSE(p.exists("assets/models/door.glb"));

    write_all(p.file("assets/models/other.model.json"), R"({"format": "factoria.model/1", "nodes": [{"op": "box"}]})");
    write_all(p.file("assets/models/other.glb"), "not mine");
    const Json all = p.ok("model.bake", {});
    REQUIRE(all.contains("failed"));
    CHECK(all["failed"][0]["error"]["message"].get<std::string>().find("already exists") != std::string::npos);
    CHECK(read_all(p.file("assets/models/other.glb")) == "not mine");
    auto single = p.call("model.bake", {{"path", "assets/models/other.model.json"}});
    CHECK_FALSE(single.ok);
    CHECK(single.error.dump().find("overwrite") != std::string::npos);
    CHECK(read_all(p.file("assets/models/other.glb")) == "not mine");
    p.ok("model.bake", {{"path", "assets/models/other.model.json"}, {"overwrite", true}});
    CHECK(read_all(p.file("assets/models/other.glb")).substr(0, 4) == "glTF");
}

TEST_CASE("model.bake: a changed document makes the .glb stale; validate warns, regenerate and bake build it again") {
    AssetsProject p;
    write_all(p.file("assets/models/door.model.json"), kDoor);
    p.ok("model.bake", {});
    const std::string first = read_all(p.file("assets/models/door.glb"));
    CHECK(p.ok("assets.regenerate", {{"stale", true}})["count"] == 0);
    CHECK(p.ok("model.info", {{"path", "assets/models/door.model.json"}})["bake"]["state"] == "fresh");

    std::string changed = kDoor;
    changed.replace(changed.find("\"radius\": 0.05"), 14, "\"radius\": 0.09");
    write_all(p.file("assets/models/door.model.json"), changed);
    CHECK(p.ok("model.info", {{"path", "assets/models/door.model.json"}})["bake"]["state"] == "stale");
    bool warned = false;
    for (const ValidationIssue& w : validate_project(p.dir).warnings)
        warned = warned || w.message.find("'assets/models/door.glb' is stale") != std::string::npos;
    CHECK(warned);
    const Json plan = p.ok("model.bake", {{"dryRun", true}});
    REQUIRE(plan["wouldBake"].size() == 1);
    CHECK(plan["wouldBake"][0]["reason"] == "stale");
    CHECK(read_all(p.file("assets/models/door.glb")) == first);
    CHECK(p.ok("assets.regenerate", {{"stale", true}})["count"] == 1);
    const std::string second = read_all(p.file("assets/models/door.glb"));
    CHECK(second != first);
    CHECK(p.ok("model.bake", {})["count"] == 0);

    // the bake before an export
    write_all(p.file("assets/models/door.model.json"), changed + " ");
    CHECK(model_bake_status(p.dir, "assets/models/door.model.json").state == ModelBakeState::Stale);
    auto baked = bake_model_documents_if_needed(p.dir);
    REQUIRE(baked.ok());
    CHECK(baked->size() == 1);
    CHECK(bake_model_documents_if_needed(p.dir)->empty());
    CHECK(without_source(read_all(p.file("assets/models/door.glb")), ".glb") == without_source(second, ".glb"));
}

TEST_CASE(
    "project.validate: a model document with mistakes is an error per issue; a document not baked yet is a warning") {
    AssetsProject p;
    write_all(p.file("assets/models/a.model.json"), R"({"format": "factoria.model/1", "nodes": [{"op": "box"}]})");
    write_all(p.file("assets/models/bad.model.json"),
              R"({"format": "factoria.model/1", "nodes": [{"op": "box", "size": -1}, {"op": "ball"}]})");
    const ValidationReport v = validate_project(p.dir);
    int pointers = 0;
    for (const ValidationIssue& e : v.errors)
        if (e.file == "assets/models/bad.model.json" && !e.pointer.empty()) ++pointers;
    CHECK(pointers >= 2);
    bool notBaked = false;
    for (const ValidationIssue& w : v.warnings)
        notBaked =
            notBaked || (w.file == "assets/models/a.model.json" && w.message.find("Not baked") != std::string::npos);
    CHECK(notBaked);
}

TEST_CASE("model.info: with no arguments lists the operations; with a document checks and measures it, and reports "
          "every issue of a broken one") {
    AssetsProject p;
    const Json catalog = p.ok("model.info", {});
    REQUIRE(catalog["operations"].size() == 52);
    CHECK(catalog["operations"][0]["op"] == "box");
    // the modifiers are in the catalogue with their children, ranges and defaults
    const Json* array = nullptr;
    const Json* lathe = nullptr;
    for (const Json& op : catalog["operations"]) {
        if (op["op"] == "array") array = &op;
        if (op["op"] == "lathe") lathe = &op;
    }
    REQUIRE(array);
    CHECK((*array)["kind"] == "modifier");
    bool countOk = false, childrenOk = false;
    for (const Json& f : (*array)["fields"]) {
        if (f["key"] == "count") countOk = f["min"] == 1 && f["max"] == 4096 && f["default"] == 2;
        if (f["key"] == "children") childrenOk = f.contains("doc");
    }
    CHECK(countOk);
    CHECK(childrenOk);
    REQUIRE(lathe);
    CHECK((*lathe)["kind"] == "primitive");
    bool profileOk = false;
    for (const Json& f : (*lathe)["fields"])
        if (f["key"] == "profile")
            profileOk = f["type"] == "points2" && f["minItems"] == 2 && f["maxItems"] == 256 && f["required"] == true;
    CHECK(profileOk);
    CHECK(catalog["operations"][0]["fields"][0].contains("doc"));
    CHECK(catalog["commonFields"].size() > 8);

    write_all(p.file("assets/models/door.model.json"), kDoor);
    const Json info = p.ok("model.info", {{"path", "assets/models/door.model.json"}});
    CHECK(info["valid"] == true);
    CHECK(info["nodeCount"] == 2);
    CHECK(info["output"] == "assets/models/door.glb");
    CHECK(info["bake"]["state"] == "missing");
    CHECK(info["measurements"]["triangles"].get<int>() > 100);
    CHECK_FALSE(p.exists("assets/models/door.glb"));
    CHECK_FALSE(
        p.ok("model.info", {{"path", "assets/models/door.model.json"}, {"evaluate", false}}).contains("measurements"));

    const Json inlineDoc = p.ok("model.info", {{"document", {{"nodes", Json::array({{{"op", "torus"}}})}}}});
    CHECK(inlineDoc["valid"] == true);
    CHECK(inlineDoc["measurements"]["closed"] == true);

    write_all(p.file("assets/models/bad.model.json"),
              R"({"format": "factoria.model/1", "nodes": [{"op": "box", "sise": [1, 1, 1]}, {"op": "capsul"}]})");
    const Json bad = p.ok("model.info", {{"path", "assets/models/bad.model.json"}});
    CHECK(bad["valid"] == false);
    REQUIRE(bad["issues"].size() == 2);
    CHECK(bad["issues"][0]["pointer"] == "/nodes/0/sise");
    CHECK(contains(bad["issues"][0], "size"));
    CHECK(contains(bad["issues"][1], "capsule"));

    auto missing = p.call("model.info", {{"path", "assets/models/nope.model.json"}});
    CHECK_FALSE(missing.ok);
    CHECK(missing.error.dump().find("door.model.json") != std::string::npos);
    auto both = p.call("model.info", {{"path", "assets/models/door.model.json"}, {"document", Json::object()}});
    CHECK_FALSE(both.ok);
    auto typo = p.call("model.info", {{"pth", "x"}});
    CHECK_FALSE(typo.ok);
}

TEST_CASE("model.edit: add, set, remove, move and document change one node by id, check the whole document and rebuild "
          "the .glb") {
    AssetsProject p;
    write_all(p.file("assets/models/door.model.json"), kDoor);
    p.ok("model.bake", {});
    const std::string first = read_all(p.file("assets/models/door.glb"));
    const std::string path = "assets/models/door.model.json";

    // set: a field by id, and a null value removes it
    const Json set =
        p.ok("model.edit", {{"path", path}, {"op", "set"}, {"target", "knob"}, {"values", {{"radius", 0.09}}}});
    CHECK(set["edit"]["op"] == "set");
    CHECK(parse_json(read_all(p.file(path)), "d").value()["nodes"][1]["radius"] == 0.09);
    CHECK(read_all(p.file("assets/models/door.glb")) != first);
    p.ok("model.edit", {{"path", path}, {"op", "set"}, {"target", "knob"}, {"values", {{"radius", nullptr}}}});
    CHECK_FALSE(parse_json(read_all(p.file(path)), "d").value()["nodes"][1].contains("radius"));

    // add: into a group, with an auto id; then by index
    p.ok("model.edit",
         {{"path", path}, {"op", "add"}, {"node", {{"op", "group"}, {"id", "hinges"}, {"children", Json::array()}}}});
    const Json add =
        p.ok("model.edit",
             {{"path", path}, {"op", "add"}, {"parent", "hinges"}, {"node", {{"op", "cylinder"}, {"radius", 0.03}}}});
    CHECK(add["edit"]["id"] == "cylinder_1");
    CHECK(add["edit"]["pointer"] == "/nodes/2/children/0");
    CHECK(add["nodeCount"] == 4);
    p.ok("model.edit", {{"path", path}, {"op", "add"}, {"index", 0}, {"node", {{"op", "box"}, {"id", "base"}}}});
    CHECK(parse_json(read_all(p.file(path)), "d").value()["nodes"][0]["id"] == "base");

    // move: out of the group to the top level
    p.ok("model.edit", {{"path", path}, {"op", "move"}, {"target", "cylinder_1"}, {"index", 1}});
    Json doc = parse_json(read_all(p.file(path)), "d").value();
    CHECK(doc["nodes"][1]["id"] == "cylinder_1");
    CHECK(doc["nodes"][4]["children"].empty());
    auto into = p.call("model.edit", {{"path", path}, {"op", "move"}, {"target", "hinges"}, {"parent", "hinges"}});
    CHECK_FALSE(into.ok);

    // remove, and the id is gone
    p.ok("model.edit", {{"path", path}, {"op", "remove"}, {"target", "base"}});
    doc = parse_json(read_all(p.file(path)), "d").value();
    CHECK(doc["nodes"].size() == 4);
    CHECK(doc["nodes"][0]["id"] == "cylinder_1");

    // document: materials
    p.ok("model.edit", {{"path", path},
                        {"op", "document"},
                        {"doc", "a door"},
                        {"materials", {{"wood", {{"color", {1, 0, 0, 1}}}}, {"brass", Json::object()}}}});
    doc = parse_json(read_all(p.file(path)), "d").value();
    CHECK(doc["doc"] == "a door");
    CHECK(doc["materials"]["wood"]["color"][0] == 1);
}

TEST_CASE("model.create, model.edit and model.bake: modifiers wrap children, take edits by id and bake a closed .glb") {
    AssetsProject p;
    const std::string path = "assets/models/gear.model.json";
    const Json created = p.ok(
        "model.create",
        {{"path", path},
         {"nodes",
          Json::array(
              {{{"op", "boolean"},
                {"id", "cut"},
                {"mode", "difference"},
                {"children", Json::array({{{"op", "cylinder"}, {"id", "disc"}, {"radius", 1}, {"height", 0.3}},
                                          {{"op", "cylinder"}, {"id", "bore"}, {"radius", 0.3}, {"height", 1}}})}}})}});
    CHECK(created["nodeCount"] == 3);
    CHECK(created["tree"][0]["op"] == "boolean");
    CHECK(created["measurements"]["closed"] == true);
    const double bored = created["measurements"]["volume"].get<double>();

    // edit a child by id: the whole document is checked and the .glb baked again
    p.ok("model.edit", {{"path", path}, {"op", "set"}, {"target", "bore"}, {"values", {{"radius", 0.5}}}});
    const Json after = p.ok("model.info", {{"path", path}});
    CHECK(after["measurements"]["volume"].get<double>() < bored);
    CHECK(after["measurements"]["closed"] == true);

    // add into a modifier, and wrap an existing node by adding a modifier on top
    const Json add =
        p.ok("model.edit", {{"path", path},
                            {"op", "add"},
                            {"parent", "cut"},
                            {"node", {{"op", "box"}, {"size", {0.1, 0.1, 1}}, {"position", {0.8, 0, 0}}}}});
    CHECK(add["edit"]["pointer"] == "/nodes/0/children/2");
    p.ok("model.edit", {{"path", path},
                        {"op", "add"},
                        {"node",
                         {{"op", "radial_array"},
                          {"id", "ring"},
                          {"count", 3},
                          {"children", Json::array({{{"op", "sphere"}, {"position", {2, 0, 0}}}})}}}});
    const Json built = p.ok("model.info", {{"path", path}});
    CHECK(built["valid"] == true);
    CHECK(built["measurements"]["closed"] == true);

    // mistakes in a modifier come back with the pointer and did-you-mean, and nothing is written
    const std::string before = read_all(p.file(path));
    auto bad = p.call("model.edit",
                      {{"path", path}, {"op", "set"}, {"target", "ring"}, {"values", {{"count", 0}, {"axiss", "y"}}}});
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error.dump().find("/nodes/1/count") != std::string::npos);
    CHECK(bad.error.dump().find("axis") != std::string::npos);
    CHECK(read_all(p.file(path)) == before);

    // a boolean of something that is not a solid: the document is valid and kept, the bake says which operand and why
    const Json open = p.ok(
        "model.edit", {{"path", path}, {"op", "add"}, {"parent", "cut"}, {"node", {{"op", "grid"}, {"id", "sheet"}}}});
    CHECK(open["bake"]["state"] == "failed");
    CHECK(open["bake"]["message"].get<std::string>().find("not a closed solid") != std::string::npos);
    CHECK(open["bake"]["message"].get<std::string>().find("/nodes/0/children/3") != std::string::npos);
    p.ok("model.edit", {{"path", path}, {"op", "remove"}, {"target", "sheet"}});

    // a primitive is not a place to add children
    auto notParent =
        p.call("model.edit", {{"path", path}, {"op", "add"}, {"parent", "disc"}, {"node", {{"op", "box"}}}});
    CHECK_FALSE(notParent.ok);

    // the bake is the same twice
    p.ok("model.bake", {{"path", path}, {"force", true}});
    const std::string glb = read_all(p.file("assets/models/gear.glb"));
    p.ok("model.bake", {{"path", path}, {"force", true}});
    CHECK(read_all(p.file("assets/models/gear.glb")) == glb);
}

TEST_CASE("model.edit: a bad edit writes nothing and teaches; an unknown id suggests the ones that exist") {
    AssetsProject p;
    write_all(p.file("assets/models/door.model.json"), kDoor);
    const std::string path = "assets/models/door.model.json";
    const std::string before = read_all(p.file(path));

    auto bad = p.call("model.edit",
                      {{"path", path}, {"op", "set"}, {"target", "knob"}, {"values", {{"radius", -2}, {"raduis", 1}}}});
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error.dump().find("/nodes/1/radius") != std::string::npos);
    CHECK(bad.error.dump().find("radius") != std::string::npos);
    CHECK(read_all(p.file(path)) == before);

    auto unknown =
        p.call("model.edit", {{"path", path}, {"op", "set"}, {"target", "knb"}, {"values", {{"radius", 1}}}});
    REQUIRE_FALSE(unknown.ok);
    CHECK(unknown.error.dump().find("knob") != std::string::npos);
    CHECK(read_all(p.file(path)) == before);

    auto op = p.call("model.edit", {{"path", path}, {"op", "ad"}, {"node", {{"op", "box"}}}});
    REQUIRE_FALSE(op.ok);
    CHECK(op.error.dump().find("add") != std::string::npos);
    auto matt =
        p.call("model.edit", {{"path", path}, {"op", "set"}, {"target", "knob"}, {"values", {{"material", "gold"}}}});
    REQUIRE_FALSE(matt.ok);
    CHECK(matt.error.dump().find("brass") != std::string::npos);
    auto range = p.call("model.edit", {{"path", path}, {"op", "add"}, {"index", 9}, {"node", {{"op", "box"}}}});
    CHECK_FALSE(range.ok);
    auto notGroup =
        p.call("model.edit", {{"path", path}, {"op", "add"}, {"parent", "knob"}, {"node", {{"op", "box"}}}});
    CHECK_FALSE(notGroup.ok);
    auto opChange =
        p.call("model.edit", {{"path", path}, {"op", "set"}, {"target", "knob"}, {"values", {{"op", "box"}}}});
    CHECK_FALSE(opChange.ok);
    auto missing = p.call("model.edit", {{"path", "assets/models/nope.model.json"}, {"op", "remove"}, {"target", "x"}});
    CHECK_FALSE(missing.ok);
    CHECK(read_all(p.file(path)) == before);
}

TEST_CASE("model.bake: a text node reads the engine's own font; the bake is deterministic and the document stays a "
          "plain recipe") {
    AssetsProject p;
    write_all(
        p.file("assets/models/sign.model.json"),
        R"({"format": "factoria.model/1", "nodes": [{"op": "text", "id": "label", "text": "Hi", "size": 0.5, "depth": 0.1}]})");
    const Json r = p.ok("model.bake", {});
    REQUIRE(r["count"] == 1);
    CHECK(r["baked"][0]["measurements"]["triangles"].get<int>() > 20);
    const std::string glb = read_all(p.file("assets/models/sign.glb"));
    p.ok("model.bake", {{"path", "assets/models/sign.model.json"}, {"force", true}});
    CHECK(read_all(p.file("assets/models/sign.glb")) == glb);
    // the built-in font is data of the engine, not a project file: the only input is the document
    CHECK(recipe_of_entry(p, "assets/models/sign.glb")["inputs"].size() == 1);
}

TEST_CASE("model.create, model.edit and model.bake: an sdf node melts shapes into a closed .glb, takes edits by id and "
          "teaches on a misplaced shape") {
    AssetsProject p;
    const std::string path = "assets/models/rock.model.json";
    const Json created =
        p.ok("model.create",
             {{"path", path},
              {"materials", {{"stone", {{"color", {0.5, 0.5, 0.5, 1}}}}}},
              {"nodes",
               Json::array(
                   {{{"op", "sdf"},
                     {"id", "rock"},
                     {"quality", "draft"},
                     {"noiseAmplitude", 0.05},
                     {"noiseSeed", 3},
                     {"align", "bottom"},
                     {"children",
                      Json::array(
                          {{{"op", "sdf_ellipsoid"}, {"id", "base"}, {"radii", {0.8, 0.5, 0.6}}, {"material", "stone"}},
                           {{"op", "sdf_sphere"},
                            {"id", "lump"},
                            {"radius", 0.4},
                            {"position", {0.5, 0.3, 0}},
                            {"smooth", 0.2},
                            {"material", "stone"}}})}}})}});
    CHECK(created["nodeCount"] == 3);
    CHECK(created["tree"][0]["op"] == "sdf");
    CHECK(created["measurements"]["closed"] == true);
    CHECK(created["measurements"]["bounds"]["min"][1].get<double>() == doctest::Approx(0.0).epsilon(0.001));
    const double before = created["measurements"]["volume"].get<double>();

    // an edit by id rebuilds the .glb: the lump grows and so does the volume
    p.ok("model.edit", {{"path", path}, {"op", "set"}, {"target", "lump"}, {"values", {{"radius", 0.6}}}});
    const Json bigger = p.ok("model.info", {{"path", path}});
    CHECK(bigger["measurements"]["volume"].get<double>() > before);
    CHECK(bigger["measurements"]["closed"] == true);

    // add a shape into the sdf and a group of shapes into it; a cut is a shape with blend "subtract"
    const Json add = p.ok(
        "model.edit",
        {{"path", path},
         {"op", "add"},
         {"parent", "rock"},
         {"node",
          {{"op", "sdf_group"},
           {"id", "pits"},
           {"blend", "subtract"},
           {"smooth", 0.05},
           {"mirror", "z"},
           {"children", Json::array({{{"op", "sdf_sphere"}, {"radius", 0.15}, {"position", {0.2, 0.4, 0.3}}}})}}}});
    CHECK(add["edit"]["pointer"] == "/nodes/0/children/2");
    const Json pitted = p.ok("model.info", {{"path", path}});
    CHECK(pitted["valid"] == true);
    CHECK(pitted["measurements"]["closed"] == true);
    CHECK(pitted["measurements"]["volume"].get<double>() < bigger["measurements"]["volume"].get<double>());

    // a shape outside an sdf, and a mesh inside one, are refused with the pointer and the way out; nothing is written
    const std::string saved = read_all(p.file(path));
    auto outside = p.call("model.edit", {{"path", path}, {"op", "add"}, {"node", {{"op", "sdf_sphere"}}}});
    REQUIRE_FALSE(outside.ok);
    CHECK(outside.error.dump().find("works only inside") != std::string::npos);
    auto inside = p.call("model.edit", {{"path", path}, {"op", "add"}, {"parent", "rock"}, {"node", {{"op", "box"}}}});
    REQUIRE_FALSE(inside.ok);
    CHECK(inside.error.dump().find("cannot go inside") != std::string::npos);
    CHECK(read_all(p.file(path)) == saved);

    // a modifier wraps the sdf and a boolean takes it as an operand
    p.ok("model.edit",
         {{"path", path},
          {"op", "add"},
          {"node",
           {{"op", "mirror"},
            {"id", "twin"},
            {"axis", "x"},
            {"children", Json::array({{{"op", "sdf"},
                                       {"quality", "draft"},
                                       {"position", {2, 0, 0}},
                                       {"children", Json::array({{{"op", "sdf_sphere"}, {"radius", 0.5}}})}}})}}}});
    CHECK(p.ok("model.info", {{"path", path}})["measurements"]["closed"] == true);

    // the bake is the same twice
    p.ok("model.bake", {{"path", path}, {"force", true}});
    const std::string glb = read_all(p.file("assets/models/rock.glb"));
    REQUIRE(glb.size() > 100);
    p.ok("model.bake", {{"path", path}, {"force", true}});
    CHECK(read_all(p.file("assets/models/rock.glb")) == glb);
}

TEST_CASE("model.info: the catalogue lists the sdf shapes with their kind and the ranges the checker uses") {
    AssetsProject p;
    const Json catalog = p.ok("model.info", {});
    const Json* sdf = nullptr;
    const Json* sphere = nullptr;
    for (const Json& op : catalog["operations"]) {
        if (op["op"] == "sdf") sdf = &op;
        if (op["op"] == "sdf_sphere") sphere = &op;
    }
    REQUIRE(sdf);
    REQUIRE(sphere);
    CHECK((*sdf)["kind"] == "sdf");
    CHECK((*sphere)["kind"] == "sdf_shape");
    bool qualityOk = false, blendOk = false;
    for (const Json& f : (*sdf)["fields"])
        if (f["key"] == "quality") qualityOk = f["default"] == "normal" && f["choices"].size() == 4;
    for (const Json& f : (*sphere)["fields"])
        if (f["key"] == "blend") blendOk = f["default"] == "union" && f["choices"].size() == 3;
    CHECK(qualityOk);
    CHECK(blendOk);
}

TEST_CASE("docs/modeling/MODELING_SHAPES.md: every sdf example is a valid document that builds a closed surface") {
    namespace stdfs = std::filesystem;
    const std::string text = read_text(stdfs::path(FA_REPO_ROOT) / "docs" / "modeling" / "MODELING_SHAPES.md");
    int found = 0;
    for (std::size_t at = text.find("```json\n"); at != std::string::npos; at = text.find("```json\n", at + 1)) {
        const std::size_t begin = at + 8, end = text.find("```", begin);
        REQUIRE(end != std::string::npos);
        const std::string block = text.substr(begin, end - begin);
        if (block.find("\"op\": \"sdf\"") == std::string::npos) continue;
        ++found;
        auto json = parse_json(block, "MODELING_SHAPES.md");
        REQUIRE_MESSAGE(json.ok(), (json.ok() ? std::string() : json.error().to_string()));
        auto doc = parse_model_doc(*json, "MODELING_SHAPES.md");
        REQUIRE_MESSAGE(doc.ok(), (doc.ok() ? std::string() : doc.error().to_string()));
        auto build = evaluate_model(*doc);
        REQUIRE_MESSAGE(build.ok(), (build.ok() ? std::string() : build.error().to_string()));
        CHECK_MESSAGE(build->stats.closed(), block.substr(0, 120));
        CHECK(build->warnings.empty());
        CHECK(build->stats.triangles > 100);
    }
    CHECK(found == 5);  // the creature, the rock, the layered rock, the tree and the mushroom
}

TEST_CASE("model.select: tries a query on the mesh a node receives; model.info lists the queries and what each edit "
          "node selected") {
    AssetsProject p;
    const Json catalog = p.ok("model.info", {});
    REQUIRE(catalog.contains("selections"));
    bool normal = false, loop = false;
    for (const Json& q : catalog["selections"]["queries"]["faces"])
        if (q["by"] == "normal") normal = !q["doc"].get<std::string>().empty();
    for (const Json& q : catalog["selections"]["queries"]["edges"])
        if (q["by"] == "loop") loop = !q["doc"].get<std::string>().empty();
    CHECK(normal);
    CHECK(loop);

    const Json doc = Json::object(
        {{"format", "factoria.model/1"},
         {"nodes", Json::array({{{"op", "extrude_faces"},
                                 {"id", "bump"},
                                 {"distance", 0.2},
                                 {"newPart", "bump"},
                                 {"faces", {{"by", "normal"}, {"direction", "top"}}},
                                 {"children", Json::array({{{"op", "box"}, {"id", "base"}, {"part", "body"}}})}}})}});
    p.ok("model.create", {{"path", "assets/models/crate.model.json"}, {"nodes", doc["nodes"]}});

    // on the primitive's mesh, with a query of the call, and with the edit node's own selection
    const Json top = p.ok("model.select", {{"path", "assets/models/crate.model.json"},
                                           {"node", "base"},
                                           {"faces", {{"by", "normal"}, {"direction", "top"}}}});
    CHECK(top["matched"] == 2);
    CHECK(top["total"] == 12);
    CHECK(top["area"].get<double>() == doctest::Approx(1.0));
    CHECK(top["parts"][0]["part"] == "body");
    CHECK(top["bounds"]["max"][1].get<double>() == doctest::Approx(0.5));
    const Json own = p.ok("model.select", {{"path", "assets/models/crate.model.json"}, {"node", "bump"}});
    CHECK(own["matched"] == 2);

    // nothing matched: a warning that teaches, not an error
    const Json none = p.ok(
        "model.select",
        {{"path", "assets/models/crate.model.json"}, {"node", "base"}, {"faces", {{"by", "part"}, {"part", "bodi"}}}});
    CHECK(none["matched"] == 0);
    REQUIRE(none.contains("warnings"));
    CHECK(contains(none["warnings"], "body"));

    // errors teach
    auto wrong = p.call("model.select",
                        {{"path", "assets/models/crate.model.json"}, {"node", "base"}, {"faces", {{"by", "nromal"}}}});
    REQUIRE_FALSE(wrong.ok);
    CHECK(contains(wrong.error, "normal"));
    auto missing = p.call("model.select",
                          {{"path", "assets/models/crate.model.json"}, {"node", "bas"}, {"faces", {{"by", "all"}}}});
    REQUIRE_FALSE(missing.ok);
    CHECK(contains(missing.error, "base"));

    // model.info of a document lists what each edit node selected
    const Json info = p.ok("model.info", {{"path", "assets/models/crate.model.json"}});
    REQUIRE(info["measurements"].contains("edits"));
    CHECK(info["measurements"]["edits"][0]["matched"] == 2);
    CHECK(info["measurements"]["edits"][0]["op"] == "extrude_faces");
    CHECK(info["measurements"]["closed"] == true);
}

TEST_CASE("docs/modeling/MODELING_EDITING.md: every example of Selections and edits is a valid document that builds a "
          "closed surface "
          "without warnings") {
    namespace stdfs = std::filesystem;
    const std::string text = read_text(stdfs::path(FA_REPO_ROOT) / "docs" / "modeling" / "MODELING_EDITING.md");
    const std::size_t from = text.find("## Selections and edits");
    REQUIRE(from != std::string::npos);
    const std::size_t to = text.find("\n## ", from + 5);
    REQUIRE(to != std::string::npos);
    const std::string section = text.substr(from, to - from);
    int found = 0;
    for (std::size_t at = section.find("```json\n"); at != std::string::npos; at = section.find("```json\n", at + 1)) {
        const std::size_t begin = at + 8, end = section.find("```", begin);
        REQUIRE(end != std::string::npos);
        const std::string block = section.substr(begin, end - begin);
        ++found;
        auto json = parse_json(block, "MODELING_EDITING.md");
        REQUIRE_MESSAGE(json.ok(), (json.ok() ? std::string() : json.error().to_string()));
        auto doc = parse_model_doc(*json, "MODELING_EDITING.md");
        REQUIRE_MESSAGE(doc.ok(), (doc.ok() ? block.substr(0, 80) : doc.error().to_string()));
        auto build = evaluate_model(*doc);
        REQUIRE_MESSAGE(build.ok(), (build.ok() ? std::string() : build.error().to_string()));
        CHECK_MESSAGE(build->stats.closed(), block.substr(0, 120));
        CHECK_MESSAGE(build->warnings.empty(), block.substr(0, 120));
        CHECK(!build->edits.empty());
        for (const ModelSelectionReport& r : build->edits) CHECK_MESSAGE(r.matched > 0, block.substr(0, 120));
    }
    CHECK(found == 4);  // the button, the rim, the belt and the recess
}

TEST_CASE("model schema: schemas/model.schema.json is the schema the catalog builds, and valid documents pass it") {
    namespace stdfs = std::filesystem;
    const stdfs::path file = stdfs::path(FA_REPO_ROOT) / "schemas" / "model.schema.json";
    const Json built = model_doc_schema();
    if (const char* regenerate = std::getenv("FA_REGENERATE_MODEL_SCHEMA");
        regenerate && std::string(regenerate) == "1") {
        std::ofstream out(file, std::ios::binary);
        out << built.dump(2) << "\n";
    }
    auto schema = parse_json(read_all(file), "model.schema.json");
    REQUIRE(schema.ok());
    CHECK_MESSAGE(
        *schema == built,
        "schemas/model.schema.json is out of date: run the tests with FA_REGENERATE_MODEL_SCHEMA=1 to write it again");
    for (const ModelOpInfo& op : model_ops()) CHECK((*schema)["$defs"].contains(op.op));

    auto sample = parse_json(kDoor, "door");
    REQUIRE(sample.ok());
    CHECK(validate_json(*schema, *sample).empty());
    Json nested =
        *parse_json(R"({"format": "factoria.model/1", "nodes": [{"op": "group", "position": [1, 0, 0], "children": [
        {"op": "stairs", "steps": 5}, {"op": "arch"}, {"op": "pipe"}, {"op": "text", "text": "A"},
        {"op": "mirror", "axis": "x", "children": [{"op": "lathe", "profile": [[0.2, 0], [0.4, 1]]}]},
        {"op": "boolean", "mode": "intersection", "children": [{"op": "box"}, {"op": "sphere"}]},
        {"op": "sdf", "quality": "fine", "align": "bottom", "children": [{"op": "sdf_group", "mirror": "x", "children": [{"op": "sdf_capsule"}, {"op": "sdf_torus", "blend": "subtract"}]}]}]}]})",
                    "nested");
    CHECK(validate_json(*schema, nested).empty());
    Json broken = *sample;
    broken["nodes"][0]["op"] = "cube";
    CHECK_FALSE(validate_json(*schema, broken).empty());
    broken = *sample;
    broken["nodes"][0]["sise"] = 1;
    CHECK_FALSE(validate_json(*schema, broken).empty());
}

// ---- model.uv ---------------------------------------------------------------------------------------------------

namespace {

const char* kCrate = R"({"format": "factoria.model/1", "doc": "a crate with a barrel on it",
    "materials": {"wood": {"color": [0.55, 0.35, 0.2, 1]}},
    "nodes": [
        {"op": "box", "id": "crate", "size": [1, 1, 1], "part": "crate", "material": "wood"},
        {"op": "cylinder", "id": "barrel", "radius": 0.3, "height": 0.8, "position": [0, 0.9, 0], "part": "barrel", "material": "wood"}]})";
const char* kCratePath = "assets/models/crate.model.json";

}  // namespace

TEST_CASE("model.uv: a document with no uv section is measured on the primitives' own uvs and nothing is written") {
    AssetsProject p;
    write_all(p.file(kCratePath), kCrate);
    const std::string before = read_all(p.file(kCratePath));
    const Json r = p.ok("model.uv", {{"path", kCratePath}});
    CHECK(r["changed"] == false);
    CHECK(r["uv"].is_null());
    CHECK(r["source"].get<std::string>().find("primitives' own uvs") != std::string::npos);
    CHECK(r["report"]["triangles"].get<int>() > 0);
    CHECK(r["report"]["parts"].size() == 2);
    CHECK(r["report"].contains("seamInSight"));
    CHECK(read_all(p.file(kCratePath)) == before);
    CHECK_FALSE(p.exists("assets/models/crate.glb"));  // an unchanged document is not baked by a measurement
    REQUIRE(r.contains("$image"));
    CHECK(r["$image"]["mimeType"] == "image/png");
    CHECK(r["$image"]["temporary"] == true);
    CHECK(std::filesystem::exists(r["$image"]["path"].get<std::string>()));
    CHECK(read_all(r["$image"]["path"].get<std::string>()).substr(1, 3) == "PNG");
    CHECK_FALSE(p.ok("model.uv", {{"path", kCratePath}, {"picture", false}}).contains("$image"));
}

TEST_CASE("model.uv: set writes the section, bakes the .glb with the uvs and measures them; set merges, replace "
          "replaces, clear removes") {
    AssetsProject p;
    write_all(p.file(kCratePath), kCrate);
    const Json r = p.ok("model.uv", {{"path", kCratePath}, {"set", {{"method", "unwrap"}, {"texelsPerUnit", 256}}}});
    CHECK(r["changed"] == true);
    CHECK(r["uv"]["method"] == "unwrap");
    CHECK(r["uv"]["texelsPerUnit"] == 256);
    CHECK(r["bake"]["state"] == "baked");
    CHECK(p.exists("assets/models/crate.glb"));
    CHECK(r["report"]["texelsPerUnit"] == 256);
    REQUIRE(r["report"].contains("seamInSight"));
    CHECK(r["report"]["seamInSight"].value("share", 0.0) > 0.5);  // a barrel on a crate, in the open
    CHECK(r["report"]["seamInSight"].value("share", 2.0) <= 1.0);
    CHECK(r["report"]["seamInSight"].value("length", 0.0) > 0.0);
    CHECK(r["report"]["seamInSight"].value("directions", 0) == 128);
    const Json info = p.ok("model.info", {{"path", kCratePath}});  // the same numbers in the model's measurements
    CHECK(info["measurements"]["uv"]["seamInSight"] == r["report"]["seamInSight"]);
    CHECK(r["report"]["overlap"].get<double>() < 0.001);
    CHECK(r["report"]["flippedTriangles"] == 0);
    CHECK(r["report"]["utilization"].get<double>() > 0.2);
    CHECK(r["report"]["texelsPerMeter"]["mean"].get<double>() > 200);
    CHECK(r["report"]["texelsPerMeter"]["mean"].get<double>() < 300);
    CHECK(r["report"]["textureSize"].get<int>() >= 512);
    const Json saved = parse_json(read_all(p.file(kCratePath)), "doc").value();
    CHECK(saved["uv"]["method"] == "unwrap");
    CHECK(saved["nodes"].size() == 2);  // the rest of the document is untouched

    // a merge keeps what is not named; a null removes a field; a part merges field by field
    const Json m = p.ok("model.uv",
                        {{"path", kCratePath},
                         {"set", {{"seams", "many"}, {"parts", {{"barrel", {{"method", "cylinder"}, {"axis", "y"}}}}}}},
                         {"picture", false}});
    CHECK(m["uv"]["method"] == "unwrap");
    CHECK(m["uv"]["texelsPerUnit"] == 256);
    CHECK(m["uv"]["seams"] == "many");
    CHECK(m["uv"]["parts"]["barrel"]["method"] == "cylinder");
    bool cylinder = false;
    for (const Json& part : m["report"]["parts"])
        cylinder = cylinder || (part["part"] == "barrel" && part["method"] == "cylinder");
    CHECK(cylinder);
    const Json n =
        p.ok("model.uv", {{"path", kCratePath},
                          {"set", {{"texelsPerUnit", nullptr}, {"parts", {{"barrel", {{"axis", nullptr}}}}}}},
                          {"picture", false}});
    CHECK_FALSE(n["uv"].contains("texelsPerUnit"));
    CHECK(n["uv"]["parts"]["barrel"]["method"] == "cylinder");
    CHECK_FALSE(n["uv"]["parts"]["barrel"].contains("axis"));
    const Json same = p.ok("model.uv", {{"path", kCratePath}, {"set", {{"seams", "many"}}}, {"picture", false}});
    CHECK(same["changed"] == false);

    const Json rep =
        p.ok("model.uv", {{"path", kCratePath}, {"set", {{"method", "box"}}}, {"replace", true}, {"picture", false}});
    CHECK(rep["uv"]["method"] == "box");
    CHECK(rep["uv"]["seams"] == "balanced");  // the settings come back with their defaults filled in
    CHECK_FALSE(rep["uv"].contains("parts"));

    const Json cleared = p.ok("model.uv", {{"path", kCratePath}, {"clear", true}, {"picture", false}});
    CHECK(cleared["changed"] == true);
    CHECK(cleared["uv"].is_null());
    CHECK_FALSE(parse_json(read_all(p.file(kCratePath)), "doc").value().contains("uv"));
}

TEST_CASE("model.uv: bake false leaves the .glb stale; the tile layout and a mistake that writes nothing and teaches") {
    AssetsProject p;
    write_all(p.file(kCratePath), kCrate);
    p.ok("model.bake", {});
    const std::string glb = read_all(p.file("assets/models/crate.glb"));
    const Json r = p.ok("model.uv", {{"path", kCratePath},
                                     {"set", {{"layout", "tile"}, {"texelsPerUnit", 64}, {"textureSize", 512}}},
                                     {"bake", false},
                                     {"picture", false}});
    CHECK(r["report"]["layout"] == "tile");
    CHECK(r["bake"]["state"] == "stale");
    CHECK(read_all(p.file("assets/models/crate.glb")) == glb);
    CHECK(p.ok("model.uv", {{"path", kCratePath}, {"set", {{"method", "box"}}}, {"picture", false}})["bake"]["state"] ==
          "baked");

    const std::string before = read_all(p.file(kCratePath));
    CommandResult bad = p.call(
        "model.uv", {{"path", kCratePath},
                     {"set", {{"method", "unwarp"}, {"padding", 99}, {"parts", {{"barell", {{"method", "box"}}}}}}}});
    CHECK_FALSE(bad.ok);
    CHECK(bad.error["code"] == "invalid_document");
    const Json issues = bad.error["data"]["issues"];
    REQUIRE(issues.size() >= 2);
    CHECK(issues[0]["pointer"].get<std::string>().rfind("/uv/", 0) == 0);
    CHECK(read_all(p.file(kCratePath)) == before);

    // a tile layout cannot unwrap: the evaluation says so
    CommandResult tileUnwrap =
        p.call("model.uv", {{"path", kCratePath}, {"set", {{"layout", "tile"}, {"method", "unwrap"}}}});
    CHECK_FALSE(tileUnwrap.ok);
    CHECK(tileUnwrap.error.dump().find("cannot use") != std::string::npos);
    CHECK(tileUnwrap.error.dump().find("Nothing was written.") != std::string::npos);

    CHECK_FALSE(p.call("model.uv", {{"path", kCratePath}, {"set", {{"method", "box"}}}, {"clear", true}}).ok);
    CHECK_FALSE(p.call("model.uv", {{"path", kCratePath}, {"replace", true}}).ok);
    CHECK_FALSE(p.call("model.uv", {{"path", "assets/models/nope.model.json"}}).ok);
    CHECK_FALSE(p.call("model.uv", {{"path", "assets/models/crate.glb"}}).ok);
    CHECK_FALSE(p.call("model.uv", {{"path", kCratePath}, {"colour", 1}}).ok);

    // an unknown part name is a warning of the build, not an error
    const Json warn =
        p.ok("model.uv",
             {{"path", kCratePath}, {"set", {{"parts", {{"barell", {{"method", "box"}}}}}}}, {"picture", false}});
    bool did = false;
    for (const Json& w : warn["warnings"]) did = did || w.get<std::string>().find("barrel") != std::string::npos;
    CHECK(did);
}

TEST_CASE("model.uv: the texel density comes from assets.json style.texelsPerUnit and the .glb goes stale when the "
          "style changes it") {
    AssetsProject p;
    auto set_style = [&](const Json& density) {
        Json m = p.exists("assets.json") ? p.manifest() : Json({{"format", "factoria.assets/1"}});
        if (density.is_null())
            m.erase("style");
        else
            m["style"] = Json::object({{"texelsPerUnit", density}});
        write_all(p.file("assets.json"), m.dump(2) + "\n");
    };
    auto glb_state = [&]() {
        const Json r = p.ok("assets.regenerate", {{"path", "assets/models/crate.glb"}, {"dryRun", true}});
        return r["wouldRun"].empty() ? Json(false) : r["wouldRun"][0]["stale"];
    };
    write_all(p.file(kCratePath), kCrate);
    p.ok("model.bake", {});  // creates the manifest
    set_style(64);
    p.ok("model.uv", {{"path", kCratePath}, {"set", {{"method", "unwrap"}}}, {"picture", false}});
    const Json r = p.ok("model.uv", {{"path", kCratePath}, {"picture", false}});
    CHECK(r["report"]["texelsPerUnit"] == 64);
    CHECK(r["report"]["texelsPerMeter"]["mean"].get<double>() < 80);
    CHECK(r["styleTexelsPerUnit"] == 64);
    CHECK(glb_state() == false);
    set_style(128);
    CHECK(glb_state() == true);
    p.ok("assets.regenerate", {{"stale", true}});
    CHECK(glb_state() == false);
    CHECK(
        p.ok("model.uv", {{"path", kCratePath}, {"picture", false}})["report"]["texelsPerMeter"]["mean"].get<double>() >
        110);
    // a density of the section's own does not depend on the style
    p.ok("model.uv", {{"path", kCratePath}, {"set", {{"texelsPerUnit", 200}}}, {"picture", false}});
    set_style(32);
    CHECK(glb_state() == false);
    CHECK(
        p.ok("model.uv", {{"path", kCratePath}, {"picture", false}})["report"]["texelsPerMeter"]["mean"].get<double>() >
        170);
}

TEST_CASE("model.create and model.edit: the uv section can be given with the document and replaced through the "
          "document operation") {
    AssetsProject p;
    const Json r = p.ok("model.create", {{"path", "assets/models/box.model.json"},
                                         {"nodes", Json::array({{{"op", "box"}}})},
                                         {"uv", {{"method", "unwrap"}, {"texelsPerUnit", 64}}}});
    CHECK(r["measurements"]["uv"]["layout"] == "atlas");
    CHECK(r["measurements"]["uv"]["charts"].get<int>() >= 1);
    CHECK(parse_json(read_all(p.file("assets/models/box.model.json")), "doc").value()["uv"]["texelsPerUnit"] == 64);
    const Json info = p.ok("model.info", {{"path", "assets/models/box.model.json"}});
    CHECK(info["measurements"]["uv"]["layout"] == "atlas");
    const Json edited = p.ok(
        "model.edit", {{"path", "assets/models/box.model.json"}, {"op", "document"}, {"uv", {{"layout", "tile"}}}});
    CHECK(edited["measurements"]["uv"]["layout"] == "tile");
    CHECK(p.ok("model.edit",
               {{"path", "assets/models/box.model.json"}, {"op", "document"}, {"uv", nullptr}})["measurements"]
              .contains("uv") == false);
}

TEST_CASE("model.game_ready: collider.part fits the collider to one part, a short capsule height warns, and a part "
          "name with + is refused") {
    AssetsProject p;
    write_all(
        p.file("assets/models/tree.model.json"),
        R"({"format": "factoria.model/1", "nodes": [{"op": "cylinder", "radius": 0.2, "height": 2, "position": [0, 1, 0], "part": "trunk"},
                                                          {"op": "sphere", "radius": 1.5, "position": [0, 3.5, 0], "part": "canopy"}]})");
    p.ok("model.game_ready", {{"path", "assets/models/tree.model.json"}, {"collider", {{"shape", "box"}}}});
    p.ok("model.game_ready",
         {{"path", "assets/models/tree.model.json"}, {"collider", {{"shape", "box"}, {"part", "trunk"}}}});
    const Json doc = parse_json(read_all(p.file("assets/models/tree.model.json")), "doc").value();
    CHECK(doc["gameReady"]["collider"]["part"] == "trunk");
    const Json prefab = parse_json(read_all(p.file("assets/models/tree.prefab.json")), "prefab").value();
    const Json size = prefab["entity"]["components"]["Collider3D"]["size"];
    REQUIRE(size.is_array());
    CHECK(size[0].get<double>() < 0.5);  // the trunk is 0.4 wide; the canopy is 3 wide
    CHECK(size[1].get<double>() < 2.5);
    // a part that does not exist teaches
    const CommandResult missing = p.call("model.game_ready", {{"path", "assets/models/tree.model.json"},
                                                              {"collider", {{"shape", "box"}, {"part", "trunc"}}}});
    const std::string missingText = missing.ok ? missing.result.dump() : missing.error.dump();
    CHECK(missingText.find("no part named") != std::string::npos);
    CHECK(missingText.find("trunk") != std::string::npos);
    // a capsule shorter than its two caps is raised, and the result says so
    const Json capsule =
        p.ok("model.game_ready",
             {{"path", "assets/models/tree.model.json"},
              {"collider", {{"shape", "capsule"}, {"part", "trunk"}, {"radius", 0.5}, {"height", 0.6}}}});
    CHECK(capsule.dump().find("less than twice the radius") != std::string::npos);
    // "+" joins merged part names, so a part may not contain it
    const CommandResult plus = p.call("model.create", {{"path", "assets/models/bad.model.json"},
                                                       {"nodes", Json::array({{{"op", "box"}, {"part", "a+b"}}})}});
    REQUIRE_FALSE(plus.ok);
    CHECK(plus.error.dump().find("a_b") != std::string::npos);
}

TEST_CASE("model.game_ready: settings go into the document, the bake writes LODs, the collider and a prefab, and fewer "
          "LODs remove the old files") {
    AssetsProject p;
    write_all(
        p.file("assets/models/ball.model.json"),
        R"({"format": "factoria.model/1", "nodes": [{"op": "sphere", "id": "s", "radius": 0.5, "position": [0, 2, 0], "part": "ball"}]})");
    // no settings: a report, nothing written
    const Json report = p.ok("model.game_ready", {{"path", "assets/models/ball.model.json"}});
    CHECK(report.contains("report"));
    CHECK_FALSE(p.exists("assets/models/ball.glb"));

    const Json r = p.ok("model.game_ready", {{"path", "assets/models/ball.model.json"},
                                             {"origin", "bottom_center"},
                                             {"lods", Json::array({{{"ratio", 0.5}}, {{"ratio", 0.2}}})},
                                             {"collider", {{"shape", "convex"}}}});
    CHECK(r["gameReady"].contains("lods"));
    CHECK(r["extras"].size() == 4);
    for (const char* f : {"ball.glb", "ball.lod1.glb", "ball.lod2.glb", "ball.collider.glb", "ball.prefab.json"})
        CHECK(p.exists(std::string("assets/models/") + f));
    const Json prefab = parse_json(read_all(p.file("assets/models/ball.prefab.json")), "prefab").value();
    CHECK(prefab["format"] == "factoria.prefab/1");
    CHECK(prefab["entity"]["components"]["MeshRenderer"]["lods"].size() == 2);
    CHECK(prefab["entity"]["components"]["Collider3D"]["shape"] == "convex");
    const Json doc = parse_json(read_all(p.file("assets/models/ball.model.json")), "doc").value();
    CHECK(doc["gameReady"]["origin"] == "bottom_center");
    CHECK(p.manifest()["assets"].contains("assets/models/ball.lod2.glb"));
    CHECK(model_bake_status(p.dir, "assets/models/ball.model.json").state == ModelBakeState::Fresh);
    // what the bake records (extras on the model, kind "prefab" on the prefab) is valid for assets.json's schema: project.validate has no error for it
    for (const ValidationIssue& e : validate_project(p.dir).errors) CHECK_MESSAGE(e.file != "assets.json", e.message);

    // a LOD file that is gone makes the document's bake missing
    std::filesystem::remove(p.file("assets/models/ball.lod1.glb"));
    CHECK(model_bake_status(p.dir, "assets/models/ball.model.json").state == ModelBakeState::Missing);
    p.ok("model.bake", {{"path", "assets/models/ball.model.json"}});
    CHECK(p.exists("assets/models/ball.lod1.glb"));

    // one LOD less: its file and manifest entry go
    p.ok("model.game_ready", {{"path", "assets/models/ball.model.json"}, {"lods", Json::array({{{"ratio", 0.5}}})}});
    CHECK_FALSE(p.exists("assets/models/ball.lod2.glb"));
    CHECK_FALSE(p.manifest()["assets"].contains("assets/models/ball.lod2.glb"));
    // the same settings, the same bytes
    const std::string lod1 = read_all(p.file("assets/models/ball.lod1.glb"));
    p.ok("model.bake", {{"path", "assets/models/ball.model.json"}, {"force", true}});
    CHECK(read_all(p.file("assets/models/ball.lod1.glb")) == lod1);

    // a bad setting teaches and writes nothing
    const std::string before = read_all(p.file("assets/models/ball.model.json"));
    CHECK_FALSE(
        p.call("model.game_ready", {{"path", "assets/models/ball.model.json"}, {"collider", {{"shape", "convx"}}}}).ok);
    CHECK(read_all(p.file("assets/models/ball.model.json")) == before);
    // clear
    p.ok("model.game_ready", {{"path", "assets/models/ball.model.json"}, {"clear", true}});
    CHECK_FALSE(p.exists("assets/models/ball.lod1.glb"));
    CHECK_FALSE(p.exists("assets/models/ball.prefab.json"));
}

// ---- knobs (docs/MODELING.md, "Knobs") ----

namespace {

const char* kKit = R"({"format": "factoria.model/1", "doc": "a kit",
    "knobs": {
        "width": {"default": 2, "min": 1, "max": 4, "step": 0.5, "doc": "Width in metres."},
        "wall": {"default": "stone", "choices": ["stone", "wood"], "doc": "Which material the box uses."},
        "spare": {"default": 1, "doc": "Nothing uses this one."}},
    "materials": {"stone": {"color": [0.5, 0.5, 0.5, 1]}, "wood": {"color": [0.5, 0.3, 0.1, 1]}},
    "nodes": [{"op": "box", "id": "body", "size": [{"$knob": "width"}, 1, 1], "material": {"$knob": "wall"}}]})";

double width_of(const Json& r) { return r["measurements"]["bounds"]["size"][0].get<double>(); }

}  // namespace

TEST_CASE("model.info: lists the knobs of a document with their values and where they are used, and takes overrides") {
    AssetsProject p;
    const std::string path = "assets/models/kit.model.json";
    write_all(p.file(path), kKit);
    const Json info = p.ok("model.info", {{"path", path}});
    CHECK(info["valid"] == true);
    REQUIRE(info["knobs"].size() == 3);
    CHECK(info["knobs"][0]["name"] == "width");
    CHECK(info["knobs"][0]["type"] == "number");
    CHECK(info["knobs"][0]["default"] == 2);
    CHECK(info["knobs"][0]["min"] == 1);
    CHECK(info["knobs"][0]["max"] == 4);
    CHECK(info["knobs"][0]["doc"] == "Width in metres.");
    CHECK(info["knobs"][0]["usedBy"][0] == "/nodes/0/size/0");
    CHECK(info["knobs"][1]["choices"].size() == 2);
    CHECK(info["knobs"][2]["usedBy"].empty());
    REQUIRE(info["knobWarnings"].size() == 1);
    CHECK(info["knobWarnings"][0]["pointer"] == "/knobs/spare");
    CHECK(width_of(info) == doctest::Approx(2.0).epsilon(0.001));
    CHECK(info["knobs"][0]["value"] == 2);

    const Json wide = p.ok("model.info", {{"path", path}, {"knobs", {{"width", 3.5}}}});
    CHECK(width_of(wide) == doctest::Approx(3.5).epsilon(0.001));
    CHECK(wide["knobs"][0]["value"] == 3.5);
    CHECK(wide["knobs"][0]["overridden"] == true);

    // the catalogue names the field, a document without knobs has no `knobs` in its answer
    CHECK(contains(p.ok("model.info", {})["document"], "knobs"));
    write_all(p.file("assets/models/door.model.json"), kDoor);
    const Json door = p.ok("model.info", {{"path", "assets/models/door.model.json"}});
    CHECK_FALSE(door.contains("knobs"));
    CHECK_FALSE(door.contains("knobWarnings"));
}

TEST_CASE("model.bake: knobs bake one member of the kit, the recipe records them and every mistake has its pointer") {
    AssetsProject p;
    const std::string path = "assets/models/kit.model.json";
    write_all(p.file(path), kKit);
    const Json plain = p.ok("model.bake", {{"path", path}});
    CHECK_FALSE(plain["baked"][0].contains("knobs"));
    CHECK_FALSE(recipe_of_entry(p, "assets/models/kit.glb")["args"].contains("knobs"));
    const std::string defaults = read_all(p.file("assets/models/kit.glb"));

    const Json wide = p.ok("model.bake", {{"path", path}, {"knobs", {{"width", 3}, {"wall", "wood"}}}});
    CHECK(wide["baked"][0]["knobs"]["width"] == 3);
    CHECK(width_of(wide["baked"][0]) == doctest::Approx(3.0).epsilon(0.001));
    const std::string member = read_all(p.file("assets/models/kit.glb"));
    CHECK(member != defaults);
    CHECK(member.find("wood") != std::string::npos);
    const Json recipe = recipe_of_entry(p, "assets/models/kit.glb");
    CHECK(recipe["args"]["path"] == path);
    CHECK(recipe["args"]["knobs"]["width"] == 3);
    CHECK(recipe["args"]["knobs"]["wall"] == "wood");
    // the same values, the same bytes
    p.ok("model.bake", {{"path", path}, {"knobs", {{"wall", "wood"}, {"width", 3}}}});
    CHECK(read_all(p.file("assets/models/kit.glb")) == member);
    // the bake is fresh (the document did not change); a bake with no `knobs` keeps the recorded member, `knobs: {}` goes back
    // to the defaults
    CHECK(model_bake_status(p.dir, path).state == ModelBakeState::Fresh);
    p.ok("model.bake", {{"path", path}});
    CHECK(read_all(p.file("assets/models/kit.glb")) == member);
    CHECK(recipe_of_entry(p, "assets/models/kit.glb")["args"]["knobs"]["width"] == 3);
    p.ok("model.bake", {{"path", path}, {"knobs", Json::object()}});
    CHECK(read_all(p.file("assets/models/kit.glb")) == defaults);
    CHECK_FALSE(recipe_of_entry(p, "assets/models/kit.glb")["args"].contains("knobs"));

    // each mistake names its knob and the pointer, and nothing is written
    for (const auto& [knobs, pointer] : std::vector<std::pair<Json, std::string>>{{{{"width", 9}}, "/knobs/width"},
                                                                                  {{{"width", "wide"}}, "/knobs/width"},
                                                                                  {{{"wall", "glass"}}, "/knobs/wall"},
                                                                                  {{{"widht", 2}}, "/knobs/widht"}}) {
        auto bad = p.call("model.bake", {{"path", path}, {"knobs", knobs}});
        REQUIRE_FALSE(bad.ok);
        CHECK(bad.error.dump().find("invalid_document") != std::string::npos);
        CHECK(bad.error.dump().find(pointer) != std::string::npos);
    }
    CHECK(contains(p.call("model.bake", {{"path", path}, {"knobs", {{"widht", 2}}}}).error, "width"));  // did you mean
    CHECK(read_all(p.file("assets/models/kit.glb")) == defaults);
    // knobs belong to one document; a list is not a map
    CHECK_FALSE(p.call("model.bake", {{"knobs", {{"width", 2}}}}).ok);
    CHECK_FALSE(p.call("model.bake", {{"path", path}, {"knobs", Json::array({1})}}).ok);
}

TEST_CASE("model.bake: a stale document is baked again with the knob values of its last bake") {
    AssetsProject p;
    const std::string path = "assets/models/kit.model.json";
    write_all(p.file(path), kKit);
    p.ok("model.bake", {{"path", path}, {"knobs", {{"width", 3}}}});
    const std::string member = without_source(read_all(p.file("assets/models/kit.glb")), ".glb");

    std::string changed = kKit;
    changed.replace(changed.find("\"doc\": \"a kit\""), 14, "\"doc\": \"a kit.\"");
    write_all(p.file(path), changed);
    REQUIRE(model_bake_status(p.dir, path).state == ModelBakeState::Stale);
    auto baked = bake_model_documents_if_needed(p.dir);
    REQUIRE(baked.ok());
    REQUIRE(baked->size() == 1);
    CHECK((*baked)[0].knobs.at("width") == 3);
    CHECK((*baked)[0].warnings.empty());
    CHECK(without_source(read_all(p.file("assets/models/kit.glb")), ".glb") == member);

    // model.bake with no path and assets.regenerate do the same
    write_all(p.file(path), changed + " ");
    const Json all = p.ok("model.bake", {});
    CHECK(all["baked"][0]["knobs"]["width"] == 3);
    CHECK(without_source(read_all(p.file("assets/models/kit.glb")), ".glb") == member);
    write_all(p.file(path), changed + "  ");
    p.ok("assets.regenerate", {{"stale", true}});
    CHECK(without_source(read_all(p.file("assets/models/kit.glb")), ".glb") == member);

    // values the document no longer allows: the defaults are baked and the result says so
    std::string narrow = changed;
    narrow.replace(narrow.find("\"max\": 4"), 8, "\"max\": 2");
    write_all(p.file(path), narrow);
    auto again = bake_model_documents_if_needed(p.dir);
    REQUIRE(again.ok());
    REQUIRE(again->size() == 1);
    REQUIRE((*again)[0].warnings.size() == 1);
    CHECK((*again)[0].warnings[0].find("no longer fit") != std::string::npos);
    CHECK((*again)[0].knobs.empty());

    // assets.regenerate does the same: the defaults and a warning, not invalid_document
    write_all(p.file(path), changed);
    p.ok("model.bake", {{"path", path}, {"knobs", {{"width", 3}}}});
    write_all(p.file(path), narrow + " ");
    const Json regen = p.ok("assets.regenerate", {{"stale", true}});
    CHECK(regen["count"] == 1);
    CHECK(regen["regenerated"][0]["warnings"][0].get<std::string>().find("no longer fit") != std::string::npos);
}

TEST_CASE(
    "model.bake: recorded knobs are only taken from this document's recipe, and a recipe without args is no crash") {
    AssetsProject p;
    const std::string a = "assets/models/kit.model.json", b = "assets/models/other.model.json";
    write_all(p.file(a), kKit);
    p.ok("model.bake", {{"path", a}, {"knobs", {{"width", 3}}}});
    // another document that bakes onto A's .glb (overwrite) must not inherit A's knobs
    std::string other = kKit;
    other.replace(other.find("\"doc\": \"a kit\""), 14,
                  "\"doc\": \"b kit\", \"output\": {\"path\": \"assets/models/kit.glb\"}");
    write_all(p.file(b), other);
    auto baked = bake_model_document(p.dir, b, {false, true});
    REQUIRE(baked.ok());
    CHECK(baked->knobs.empty());
    CHECK(baked->warnings.empty());
    // a hand-edited recipe with no args is read without indexing a missing key
    Json manifest = parse_json(read_all(p.file("assets.json")), "assets.json").value();
    for (auto& [name, entry] : manifest["assets"].items())
        if (entry.contains("provenance") && entry["provenance"].contains("recipe"))
            entry["provenance"]["recipe"].erase("args");
    write_all(p.file("assets.json"), manifest.dump(2));
    auto again = bake_model_document(p.dir, b, {false, true});
    REQUIRE(again.ok());
    CHECK(again->knobs.empty());
    // the command that asks whether a bake is up to date reads the same recipe: no crash, and the answer is "not up to date"
    const auto viaCommand = p.call("model.bake", {{"path", b}, {"overwrite", true}});
    CHECK_MESSAGE(viaCommand.ok, viaCommand.error.dump());
    Json again2 = parse_json(read_all(p.file("assets.json")), "assets.json").value();
    CHECK(again2["assets"].contains("assets/models/kit.glb"));
}

TEST_CASE("model knobs: a document without knobs bakes the same bytes as before, and as its knob twin") {
    AssetsProject p;
    const std::string plain = R"({"format": "factoria.model/1", "doc": "a box",
        "output": {"path": "assets/models/%s.glb"},
        "materials": {"stone": {"color": [0.5, 0.5, 0.5, 1]}},
        "nodes": [{"op": "box", "id": "body", "size": [2, 1, 1], "material": "stone"}]})";
    const std::string twin = R"({"format": "factoria.model/1", "doc": "a box",
        "output": {"path": "assets/models/%s.glb"},
        "knobs": {"width": {"default": 2, "doc": "Width."}, "mat": {"default": "stone", "choices": ["stone"], "doc": "Material."}},
        "materials": {"stone": {"color": [0.5, 0.5, 0.5, 1]}},
        "nodes": [{"op": "box", "id": "body", "size": [{"$knob": "width"}, 1, 1], "material": {"$knob": "mat"}}]})";
    const auto make = [](std::string text, const char* name) {
        text.replace(text.find("%s"), 2, name);
        return text;
    };
    write_all(p.file("assets/models/a.model.json"), make(plain, "a"));
    write_all(p.file("assets/models/b.model.json"), make(twin, "b"));
    p.ok("model.bake", {{"path", "assets/models/a.model.json"}});
    p.ok("model.bake", {{"path", "assets/models/b.model.json"}});
    REQUIRE(p.exists("assets/models/a.glb"));
    CHECK(read_all(p.file("assets/models/a.glb")).size() > 100);
    CHECK(without_source(read_all(p.file("assets/models/a.glb")), ".glb") ==
          without_source(read_all(p.file("assets/models/b.glb")), ".glb"));
}

TEST_CASE("model knobs: a knob with no default is reported once, not as an unknown knob at every reference; a pointer "
          "escapes ~ and /") {
    const auto parse = [](const char* text, std::vector<ModelIssue>& issues) {
        auto json = parse_json(text, "t.model.json");
        REQUIRE(json.ok());
        return parse_model_doc(*json, "t.model.json", &issues);
    };
    std::vector<ModelIssue> issues;
    const auto doc = parse(R"({"format": "factoria.model/1",
        "knobs": {"width": {"doc": "no default here"}},
        "materials": {"m": {"color": [1, 1, 1, 1]}},
        "nodes": [{"op": "box", "id": "a", "size": [{"$knob": "width"}, 1, 1], "material": "m"},
                  {"op": "box", "id": "b", "size": [1, {"$knob": "width"}, 1], "material": "m"}]})",
                           issues);
    CHECK_FALSE(doc.ok());
    std::string all = doc.ok() ? std::string() : doc.error().message;
    for (const ModelIssue& i : issues) all += "\n" + i.pointer + ": " + i.message;
    INFO(all);
    CHECK(all.find("/knobs/width") != std::string::npos);
    CHECK(all.find("unknown knob") == std::string::npos);
    CHECK(all.find("is not a knob") == std::string::npos);

    std::vector<ModelIssue> escaped;
    const auto odd = parse(R"({"format": "factoria.model/1",
        "knobs": {"a/b~c": {"default": 1, "min": "low"}},
        "materials": {"m": {"color": [1, 1, 1, 1]}},
        "nodes": [{"op": "box", "id": "a", "size": [1, 1, 1], "material": "m"}]})",
                           escaped);
    std::string text = odd.ok() ? std::string() : odd.error().message;
    for (const ModelIssue& i : escaped) text += "\n" + i.pointer + ": " + i.message;
    INFO(text);
    CHECK(text.find("/knobs/a~1b~0c") != std::string::npos);
    CHECK(text.find("/knobs/a/b") == std::string::npos);
}

TEST_CASE("model.preview: knobs draw another member of the kit; a bad value teaches") {
    AssetsProject p;
    const std::string path = "assets/models/kit.model.json";
    write_all(p.file(path), kKit);
    const Json view = p.ok("model.preview", {{"path", path}, {"knobs", {{"width", 4}}}});
    CHECK(view["knobs"][0]["value"] == 4);
    CHECK(view["stats"]["bounds"]["size"][0].get<double>() == doctest::Approx(4.0).epsilon(0.01));
    auto bad = p.call("model.preview", {{"path", path}, {"knobs", {{"width", 40}}}});
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error.dump().find("/knobs/width") != std::string::npos);
    CHECK_FALSE(p.exists("assets/models/kit.glb"));
}

TEST_CASE("model.create and model.edit: knob, bind and remove_knob change the section, the whole document is checked "
          "and a bad edit writes nothing") {
    AssetsProject p;
    const std::string path = "assets/models/crate.model.json";
    const Json made = p.ok(
        "model.create",
        {{"path", path},
         {"knobs", {{"size", {{"default", 1}, {"min", 0.5}, {"max", 2}, {"doc", "Edge length."}}}}},
         {"nodes",
          Json::array({{{"op", "box"}, {"id", "crate"}, {"size", Json::array({Json({{"$knob", "size"}}), 1, 1})}}})}});
    CHECK(made["knobs"][0]["name"] == "size");
    CHECK(made["knobs"][0]["usedBy"][0] == "/nodes/0/size/0");
    CHECK(width_of(made) == doctest::Approx(1.0).epsilon(0.001));
    CHECK(parse_json(read_all(p.file(path)), "doc").value()["knobs"]["size"]["doc"] == "Edge length.");

    // knob: a new knob, and the fields of an existing one merged (null removes one)
    const Json added = p.ok("model.edit", {{"path", path},
                                           {"op", "knob"},
                                           {"knob", "height"},
                                           {"values", {{"default", 3}, {"max", 6}, {"doc", "Height in metres."}}}});
    CHECK(added["edit"]["created"] == true);
    CHECK(added["knobWarnings"][0]["pointer"] == "/knobs/height");  // nothing uses it yet
    p.ok("model.edit",
         {{"path", path}, {"op", "knob"}, {"knob", "height"}, {"values", {{"max", nullptr}, {"default", 2}}}});
    Json saved = parse_json(read_all(p.file(path)), "doc").value();
    CHECK(saved["knobs"]["height"]["default"] == 2);
    CHECK_FALSE(saved["knobs"]["height"].contains("max"));
    CHECK(saved["knobs"]["height"]["doc"] == "Height in metres.");

    // bind: a whole field, and one entry of a list
    p.ok("model.edit", {{"path", path}, {"op", "bind"}, {"target", "crate"}, {"param", "size/1"}, {"knob", "height"}});
    // the first entry goes through scale and offset
    p.ok("model.edit", {{"path", path},
                        {"op", "bind"},
                        {"target", "crate"},
                        {"param", "size/0"},
                        {"knob", "size"},
                        {"scale", 2},
                        {"offset", 0.5}});
    saved = parse_json(read_all(p.file(path)), "doc").value();
    CHECK(saved["nodes"][0]["size"][1] == Json({{"$knob", "height"}}));
    CHECK(saved["nodes"][0]["size"][0]["scale"] == 2);
    const Json bound = p.ok("model.info", {{"path", path}});
    CHECK_FALSE(bound.contains("knobWarnings"));
    CHECK(bound["knobs"][1]["usedBy"][0] == "/nodes/0/size/1");

    const std::string before = read_all(p.file(path));
    // remove_knob while a node still uses it: refused with the pointer of the reference, nothing written
    auto used = p.call("model.edit", {{"path", path}, {"op", "remove_knob"}, {"knob", "height"}});
    REQUIRE_FALSE(used.ok);
    CHECK(used.error.dump().find("/nodes/0/size/1") != std::string::npos);
    // a bind to a knob that does not exist suggests the ones that do
    auto unknown = p.call("model.edit",
                          {{"path", path}, {"op", "bind"}, {"target", "crate"}, {"param", "size"}, {"knob", "hieght"}});
    REQUIRE_FALSE(unknown.ok);
    CHECK(unknown.error.dump().find("height") != std::string::npos);
    // a value outside the knob's range, a knob that is no number given scale, a param that is not a list entry
    auto range = p.call("model.edit", {{"path", path}, {"op", "knob"}, {"knob", "size"}, {"values", {{"default", 5}}}});
    CHECK_FALSE(range.ok);
    auto noName = p.call("model.edit", {{"path", path}, {"op", "knob"}, {"values", {{"default", 5}}}});
    CHECK_FALSE(noName.ok);
    auto noDoc =
        p.call("model.edit", {{"path", path}, {"op", "knob"}, {"knob", "depth"}, {"values", {{"default", 5}}}});
    REQUIRE_FALSE(noDoc.ok);
    CHECK(noDoc.error.dump().find("/knobs/depth") != std::string::npos);
    auto listEntry = p.call(
        "model.edit", {{"path", path}, {"op", "bind"}, {"target", "crate"}, {"param", "size/7"}, {"knob", "size"}});
    CHECK_FALSE(listEntry.ok);
    auto missing = p.call("model.edit", {{"path", path}, {"op", "remove_knob"}, {"knob", "nope"}});
    CHECK_FALSE(missing.ok);
    CHECK(read_all(p.file(path)) == before);

    // point the nodes away, then the knob can go; the last knob takes the section with it
    p.ok("model.edit", {{"path", path}, {"op", "set"}, {"target", "crate"}, {"values", {{"size", {1, 1, 1}}}}});
    p.ok("model.edit", {{"path", path}, {"op", "remove_knob"}, {"knob", "height"}});
    p.ok("model.edit", {{"path", path}, {"op", "remove_knob"}, {"knob", "size"}});
    CHECK_FALSE(parse_json(read_all(p.file(path)), "doc").value().contains("knobs"));
    // `document` replaces the section as a whole
    p.ok("model.edit", {{"path", path}, {"op", "document"}, {"knobs", {{"w", {{"default", 1}, {"doc", "x"}}}}}});
    CHECK(parse_json(read_all(p.file(path)), "doc").value()["knobs"].contains("w"));
}

TEST_CASE("project.validate: an unused knob is a warning, a reference to a missing knob an error with its pointer") {
    AssetsProject p;
    write_all(p.file("assets/models/kit.model.json"), kKit);
    bool warned = false;
    const ValidationReport ok = validate_project(p.dir);
    for (const ValidationIssue& w : ok.warnings)
        warned = warned || (w.message.find("knob \"spare\" is not used") != std::string::npos);
    CHECK(warned);
    for (const ValidationIssue& e : ok.errors) CHECK_MESSAGE(e.file != "assets/models/kit.model.json", e.message);

    std::string broken = kKit;
    broken.replace(broken.find("{\"$knob\": \"width\"}"), 18, "{\"$knob\": \"widht\"}");
    write_all(p.file("assets/models/kit.model.json"), broken);
    bool found = false;
    for (const ValidationIssue& e : validate_project(p.dir).errors)
        found = found || (e.message.find("/nodes/0/size/0") != std::string::npos ||
                          e.message.find("widht") != std::string::npos);
    CHECK(found);
}

TEST_CASE(
    "docs/MODELING.md: the house kit of the Knobs section is a valid document, and its knobs change what it builds") {
    namespace stdfs = std::filesystem;
    const std::string text = read_text(stdfs::path(FA_REPO_ROOT) / "docs" / "MODELING.md");
    const std::size_t section = text.find("## Knobs");
    REQUIRE(section != std::string::npos);
    const std::size_t begin = text.find("```json\n", section) + 8, end = text.find("```", begin);
    REQUIRE(end != std::string::npos);
    auto json = parse_json(text.substr(begin, end - begin), "MODELING.md");
    REQUIRE_MESSAGE(json.ok(), (json.ok() ? std::string() : json.error().to_string()));
    std::vector<ModelIssue> issues;
    auto doc = parse_model_doc(*json, "MODELING.md", &issues);
    REQUIRE_MESSAGE(doc.ok(), (doc.ok() ? std::string() : doc.error().to_string()));
    CHECK(doc->warnings.empty());
    CHECK(doc->knobs.size() == 4);
    auto base = evaluate_model(*doc);
    REQUIRE(base.ok());
    CHECK(base->warnings.empty());
    const ModelKnobValues wide = {{"width", 8}, {"roofPitch", 45}, {"wear", 1}, {"palette", "plaster"}};
    auto other_doc = parse_model_doc(*json, "MODELING.md", &issues, &wide);
    REQUIRE_MESSAGE(other_doc.ok(), (other_doc.ok() ? std::string() : other_doc.error().to_string()));
    auto other = evaluate_model(*other_doc);
    REQUIRE(other.ok());
    CHECK(other->stats.bmax.x - other->stats.bmin.x > base->stats.bmax.x - base->stats.bmin.x);
}

TEST_CASE("model document face section: reads, normalises, writes back the same, and every mistake has its pointer") {
    const Json good = parse_json(R"({"format":"factoria.model/1","face":{
        "eyeL":{"at":[0.03,1.7,0.1],"radius":0.02,"part":"eye_l"},"eyeR":{"at":[-0.03,1.7,0.1],"radius":0.02},
        "browL":{"at":[0.03,1.74,0.1],"radius":0.02},"jaw":{"at":[0,1.65,0],"radius":0.12},"forward":[0,0,2]},
        "nodes":[{"op":"box","part":"head"},{"op":"box","part":"eye_l"}]})",
                                 "face")
                          .value();
    std::vector<ModelIssue> issues;
    auto doc = parse_model_doc(good, "face", &issues);
    REQUIRE_MESSAGE(doc.ok(), (doc.ok() ? std::string() : doc.error().to_string()));
    REQUIRE(doc->face.has_value());
    CHECK(doc->face->landmarks.size() == 4);
    CHECK(doc->face->landmarks[0].name == "eyeL");         // canonical order
    CHECK(doc->face->forward.z == doctest::Approx(1.0f));  // normalised
    CHECK(doc->face->up.y == doctest::Approx(1.0f));
    const Json written = model_face_to_json(*doc->face);
    std::vector<ModelIssue> again;
    auto round = parse_model_face(written, again);
    REQUIRE(round.has_value());
    CHECK(model_face_to_json(*round) == written);
    CHECK(model_doc_schema()["properties"].contains("face"));

    auto problems = [&](const char* faceJson) {
        Json j = good;
        j["face"] = parse_json(faceJson, "face").value();
        std::vector<ModelIssue> list;
        (void)parse_model_doc(j, "face", &list);
        std::string all;
        for (const ModelIssue& i : list) all += i.pointer + ": " + i.message + " | " + i.hint + "\n";
        return all;
    };
    CHECK(problems(R"({"eyeLeft":{"at":[0,1,0],"radius":0.1}})").find("/face/eyeLeft") != std::string::npos);
    CHECK(problems(R"({"eyeLeft":{"at":[0,1,0],"radius":0.1}})").find("eyeL") != std::string::npos);
    CHECK(problems(R"({"mouth":{"at":[0,1,0],"radius":-1}})").find("/face/mouth/radius") != std::string::npos);
    CHECK(problems(R"({"mouth":{"at":[0,1],"radius":1}})").find("/face/mouth/at") != std::string::npos);
    CHECK(problems(R"({"mouth":{"radius":1}})").find("/face/mouth/at") != std::string::npos);
    CHECK(problems(R"({"mouth":{"at":[0,1,0],"radius":1,"colour":1}})").find("/face/mouth/colour") !=
          std::string::npos);
    CHECK(problems(R"({"browL":{"at":[0,1,0],"radius":1}})").find("eyeL and eyeR") != std::string::npos);
    CHECK(problems(R"({"eyeL":{"at":[0,1,0],"radius":1},"forward":[0,1,0]})").find("/face/up") != std::string::npos);
    CHECK(problems(R"({})").find("no landmark") != std::string::npos);
    CHECK(problems("3").find("/face") != std::string::npos);
}

namespace {

// A picture of `w` x `h` pixels of `back`, with `ink` where `inside(x, y)`.
template <class F>
Image drawing(int w, int h, std::uint32_t back, std::uint32_t ink, F&& inside) {
    Image img;
    img.width = w;
    img.height = h;
    img.rgba.resize(std::size_t(w) * std::size_t(h) * 4);
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x) {
            const std::uint32_t c = inside(x, y) ? ink : back;  // 0xRRGGBBAA
            for (int k = 0; k < 4; ++k)
                img.rgba[(std::size_t(y) * std::size_t(w) + std::size_t(x)) * 4 + std::size_t(k)] =
                    std::uint8_t(c >> (24 - 8 * k));
        }
    return img;
}

void check_closed(const Json& r) {
    CHECK(r["measurements"]["closed"] == true);
    CHECK(r["measurements"]["boundaryEdges"] == 0);
    CHECK(r["measurements"]["nonManifoldEdges"] == 0);
}

// A frame (a square with a square hole) on the left, a small square on the right and a speck of two pixels.
bool frame_and_square(int x, int y) {
    const bool frame = x >= 8 && x < 72 && y >= 16 && y < 80 && !(x >= 28 && x < 52 && y >= 36 && y < 60);
    const bool square = x >= 90 && x < 114 && y >= 56 && y < 80;
    const bool speck = x >= 100 && x < 102 && y == 4;
    return frame || square || speck;
}

}  // namespace

TEST_CASE("model.from_outline: points make a document and a closed .glb; mistakes are told and write nothing") {
    AssetsProject p;
    const std::string rel = "assets/models/sign.model.json";
    const Json square = Json::array({{0, 0}, {1, 0}, {1, 1}, {0, 1}});
    const Json r = p.ok("model.from_outline", {{"path", rel},
                                               {"points", square},
                                               {"holes", Json::array({{{0.3, 0.3}, {0.7, 0.3}, {0.5, 0.7}}})},
                                               {"profile", "cone"},
                                               {"thickness", 0.4}});
    check_closed(r);
    CHECK(r["tree"][0]["op"] == "outline");
    CHECK_FALSE(r.contains("trace"));
    CHECK(p.exists("assets/models/sign.glb"));
    const Json saved = parse_json(read_all(p.file(rel)), "doc").value();
    CHECK(saved["nodes"][0]["points"] == square);
    CHECK(saved["nodes"][0]["holes"].size() == 1);
    CHECK(saved["nodes"][0]["profile"] == "cone");
    CHECK_FALSE(saved["nodes"][0].contains("back"));

    auto again = p.call("model.from_outline", {{"path", rel}, {"points", square}});
    CHECK_FALSE(again.ok);
    CHECK(contains(again.error, "overwrite"));
    CHECK(read_all(p.file(rel)) == dump_json(saved));
    check_closed(p.ok("model.from_outline", {{"path", rel}, {"points", square}, {"overwrite", true}}));

    const Json dry =
        p.ok("model.from_outline", {{"path", "assets/models/dry.model.json"}, {"points", square}, {"dryRun", true}});
    CHECK(dry["nodes"][0]["op"] == "outline");
    CHECK_FALSE(p.exists("assets/models/dry.model.json"));

    const std::string no = "assets/models/no.model.json";
    auto refused = [&](Json args, const std::string& say) {
        args["path"] = no;
        const CommandResult result = p.call("model.from_outline", args);
        CHECK_FALSE(result.ok);
        CHECK_MESSAGE(contains(result.error, say), result.error.dump());
        CHECK_FALSE(p.exists(no));
    };
    refused(Json::object(), "/points");
    refused({{"points", square}, {"image", "assets/a.png"}}, "not both");
    refused({{"points", square}, {"size", 2}}, "/size");
    refused({{"image", "assets/a.png"}, {"holes", Json::array()}}, "/holes");
    refused({{"image", "assets/missing.png"}}, "missing.png");
    refused({{"points", square}, {"thickness", -1}}, "/thickness");
    refused({{"points", Json::array({{0, 0}, {1, 1}, {1, 0}, {0, 1}})}}, "/points");
    CHECK_FALSE(p.call("model.from_outline", {{"path", "assets/../../out.model.json"}, {"points", square}}).ok);

    // an MCP client writes and reads inside the project only, and a caller that may not write is refused
    TempDir other;
    write_png(other.path / "secret.png", drawing(16, 16, 0x00000000, 0x000000ff, [](int x, int) { return x < 8; }));
    {
        const CommandCallerScope mcp(CommandCaller::Mcp);
        refused({{"image", (other.path / "secret.png").generic_string()}}, "absolute_path_denied");
        // a protected folder of the project: a model document lives under assets/ only
        const CommandResult git = p.call("model.from_outline", {{"path", ".git/evil.model.json"}, {"points", square}});
        CHECK_FALSE(git.ok);
        CHECK_MESSAGE(contains(git.error, "under assets/"), git.error.dump());
        CHECK_FALSE(p.exists(".git/evil.model.json"));
    }
    const CommandCapabilityScope readOnly(CapabilitySet{Capability::Read, Capability::State});
    refused({{"points", square}}, "write");
}

TEST_CASE("model.from_outline: traces a transparent picture, the largest shape or all of them") {
    AssetsProject p;
    write_png(p.file("assets/art/two.png"), drawing(128, 96, 0x00000000, 0x2040a0ff, frame_and_square));
    const Json r = p.ok("model.from_outline", {{"path", "assets/models/frame.model.json"},
                                               {"image", "assets/art/two.png"},
                                               {"size", 2},
                                               {"profile", "flat"}});
    check_closed(r);
    CHECK(r["trace"]["shapes"] == 2);
    CHECK(r["trace"]["used"] == 1);
    CHECK(r["trace"]["leftOut"] == 1);
    CHECK(r["trace"]["specks"].get<int>() >= 1);
    CHECK(r["trace"]["holes"] == 1);
    CHECK(r["trace"]["mask"] == "alpha");
    CHECK(contains(r["warnings"], "left out"));
    const Json bounds = r["measurements"]["bounds"];
    CHECK(bounds["size"][0].get<double>() == doctest::Approx(2.0).epsilon(0.01));
    CHECK(bounds["size"][1].get<double>() == doctest::Approx(2.0).epsilon(0.01));
    CHECK(bounds["min"][0].get<double>() == doctest::Approx(-1.0).epsilon(0.01));
    CHECK(std::abs(bounds["min"][1].get<double>()) < 0.001);
    // the points are few, whatever the size of the picture
    CHECK(r["trace"]["points"].get<int>() < 40);

    const Json all =
        p.ok("model.from_outline",
             {{"path", "assets/models/both.model.json"}, {"image", "assets/art/two.png"}, {"shapes", "all"}});
    check_closed(all);
    CHECK(all["trace"]["used"] == 2);
    CHECK(all["trace"]["leftOut"] == 0);
    CHECK(all["nodeCount"] == 2);
    CHECK_FALSE(all.contains("warnings"));
    const Json saved = parse_json(read_all(p.file("assets/models/both.model.json")), "doc").value();
    // cells of one size: the small shape gets fewer
    CHECK(saved["nodes"][1]["resolution"].get<int>() < saved["nodes"][0]["resolution"].get<int>());
}

TEST_CASE("model.from_outline: a tiny shape among others is left out, and a bad setting keeps its own hint") {
    AssetsProject p;
    write_png(p.file("assets/art/dot.png"), drawing(128, 64, 0x00000000, 0x000000ff, [](int x, int y) {
                  return (x >= 10 && x < 70 && y >= 2 && y < 62) || (x >= 100 && x < 106 && y >= 2 && y < 8);
              }));
    // the small square would be 0.6 mm wide
    const Json r = p.ok("model.from_outline", {{"path", "assets/models/dot.model.json"},
                                               {"image", "assets/art/dot.png"},
                                               {"size", 0.01},
                                               {"thickness", 0.002},
                                               {"shapes", "all"}});
    CHECK(r["trace"]["used"] == 1);
    CHECK(r["trace"]["leftOut"] == 1);
    CHECK(contains(r["warnings"], "too small at this `size`"));
    CHECK_FALSE(contains(r["warnings"], "at most"));
    CHECK(r["measurements"]["bounds"]["size"][0].get<double>() == doctest::Approx(0.01).epsilon(0.01));

    const std::string no = "assets/models/no.model.json";
    const CommandResult huge =
        p.call("model.from_outline", {{"path", no}, {"image", "assets/art/dot.png"}, {"size", 2000}});
    CHECK_FALSE(huge.ok);
    CHECK_MESSAGE(contains(huge.error, "/size"), huge.error.dump());
    // too thin only for an outline this long, which is known once the picture is traced
    const CommandResult thin = p.call(
        "model.from_outline", {{"path", no}, {"image", "assets/art/dot.png"}, {"size", 1000}, {"thickness", 0.05}});
    CHECK_FALSE(thin.ok);
    CHECK_MESSAGE(contains(thin.error, "/thickness"), thin.error.dump());
    CHECK_MESSAGE(contains(thin.error, "visible share"), thin.error.dump());
    CHECK_FALSE(contains(thin.error, "tolerance"));
    CHECK_FALSE(p.exists(no));
}

TEST_CASE("model.from_outline: opaque pictures, the border, an empty picture and pixels that touch at a corner") {
    AssetsProject p;
    write_png(p.file("assets/art/flat.png"),
              drawing(64, 64, 0xf0f0f0ff, 0x101010ff, [](int x, int y) { return x >= 16 && x < 64 && y >= 16; }));
    const Json r =
        p.ok("model.from_outline", {{"path", "assets/models/flat.model.json"}, {"image", "assets/art/flat.png"}});
    check_closed(r);
    CHECK(r["trace"]["mask"] == "background #f0f0f0");
    CHECK(contains(r["warnings"], "border"));

    write_png(p.file("assets/art/empty.png"), drawing(32, 32, 0x00000000, 0x00000000, [](int, int) { return false; }));
    write_png(p.file("assets/art/plain.png"), drawing(32, 32, 0x336699ff, 0x336699ff, [](int, int) { return false; }));
    write_png(p.file("assets/art/specks.png"),
              drawing(32, 32, 0x00000000, 0x000000ff, [](int x, int y) { return x % 8 == 0 && y % 8 == 0; }));
    for (const char* image : {"assets/art/empty.png", "assets/art/plain.png", "assets/art/specks.png"}) {
        const CommandResult bad =
            p.call("model.from_outline", {{"path", "assets/models/empty.model.json"}, {"image", image}});
        CHECK_FALSE(bad.ok);
        CHECK_MESSAGE(contains(bad.error, "/image"), bad.error.dump());
        CHECK_FALSE(p.exists("assets/models/empty.model.json"));
    }

    // squares that share corners, and noise: every corner the tracer could turn into two loops through one vertex
    write_png(p.file("assets/art/checks.png"),
              drawing(64, 64, 0x00000000, 0x000000ff, [](int x, int y) { return (x / 8 + y / 8) % 2 == 0; }));
    check_closed(
        p.ok("model.from_outline", {{"path", "assets/models/checks.model.json"}, {"image", "assets/art/checks.png"}}));
    for (std::uint32_t seed = 1; seed <= 4; ++seed) {
        std::uint32_t state = seed;
        const Image noise = drawing(48, 40, 0x00000000, 0x000000ff, [&](int, int) {
            state = state * 1664525u + 1013904223u;
            return (state >> 16) % 100 < 45 + seed * 5;
        });
        write_png(p.file("assets/art/noise.png"), noise);
        const Json n = p.ok("model.from_outline", {{"path", "assets/models/noise.model.json"},
                                                   {"image", "assets/art/noise.png"},
                                                   {"shapes", "all"},
                                                   {"overwrite", true}});
        INFO("seed " << seed);
        check_closed(n);
    }
}
