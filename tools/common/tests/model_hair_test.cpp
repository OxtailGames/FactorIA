// model.hair_cards: the node, the strand pictures, the hair material, the bake and the chain of bones in one call
// (docs/modeling/MODELING_EDITING.md, "Hair cards"). The cards themselves are tested in fa_scene (test_model_hair_cards.cpp).
#include <doctest.h>

#include <filesystem>

#include "asset_test_helpers.h"
#include "fa/core/hash.h"

using namespace fa;
using namespace fa::testing;

namespace {

const char* kHead = R"({"format":"factoria.model/1","nodes":[
  {"op":"box","id":"head","size":[0.22,0.25,0.22],"position":[0,1.77,0.02],"part":"head","segments":[3,3,3]},
  {"op":"box","size":[0.4,0.5,0.22],"position":[0,1.3,0],"part":"torso","segments":[4,6,2]}]})";
const char* kModel = "assets/models/person.model.json";
const char* kRig = "assets/models/person.rig.json";
const char* kTex = "assets/models/person.hair.png";

Json hair_args() {
    return Json{{"path", kModel},
                {"scalp", "head"},
                {"region", {{"by", "normal"}, {"direction", "top"}}},
                {"guides", Json::array({Json::array({Json::array({0, 1.9, 0}), Json::array({0, 1.93, -0.1}),
                                                     Json::array({0, 1.7, -0.2})})})},
                {"density", 400},
                {"picture", false}};
}

}  // namespace

TEST_CASE("model.hair_cards: grows the cards, writes the strand picture and the hair material") {
    AssetsProject p;
    write_all(p.file(kModel), kHead);
    const Json r = p.ok("model.hair_cards", hair_args());
    CHECK(r["created"] == true);
    CHECK(r["cards"]["triangles"].get<int>() > 0);
    CHECK(r["cards"]["part"] == "hair");
    CHECK(r["material"]["alphaMode"] == "clip");
    const std::string png = read_all(p.file(kTex));
    CHECK(png.substr(1, 3) == "PNG");
    const Json doc = parse_json(read_all(p.file(kModel)), "doc").value();
    CHECK(doc["materials"]["hair"]["doubleSided"] == true);
    CHECK(doc["materials"]["hair"]["hair"]["strength"] == 1.0);
    CHECK(doc["nodes"][0]["op"] == "hair_cards");
    CHECK(doc["nodes"].size() == 2);
    CHECK(doc["nodes"][0]["children"].size() == 1);

    // the same call again updates the node and writes the same bytes
    const Json again = p.ok("model.hair_cards", hair_args());
    CHECK(again["created"] == false);
    CHECK(read_all(p.file(kTex)) == png);
    CHECK(parse_json(read_all(p.file(kModel)), "doc").value()["nodes"].size() == 2);
}

TEST_CASE("model.hair_cards: with a rig it adds the chain, and a second call keeps it") {
    AssetsProject p;
    write_all(p.file(kModel), kHead);
    p.ok("rig.create", {{"path", kRig}, {"model", kModel}, {"template", "humanoid"}});
    Json a = hair_args();
    a["rig"] = kRig;
    a["chainSegments"] = 3;
    const Json r = p.ok("model.hair_cards", a);
    CHECK(r["rig"]["kept"] == false);
    const Json rig = parse_json(read_all(p.file(kRig)), "rig").value();
    CHECK(rig["chains"].size() == 1);
    const Json again = p.ok("model.hair_cards", a);
    CHECK(again["rig"]["kept"] == true);
    CHECK(parse_json(read_all(p.file(kRig)), "rig").value()["chains"].size() == 1);
}

TEST_CASE("model.hair_cards: bad arguments fail with a teaching error and write nothing") {
    AssetsProject p;
    write_all(p.file(kModel), kHead);
    const std::string before = read_all(p.file(kModel));
    auto expect_fail = [&](Json a, const char* needle) {
        const CommandResult r = p.call("model.hair_cards", a);
        CHECK_FALSE(r.ok);
        CHECK(r.error.dump().find(needle) != std::string::npos);
        CHECK(read_all(p.file(kModel)) == before);
    };
    Json a = hair_args();
    a.erase("guides");
    expect_fail(a, "guides");
    a = hair_args();
    a["chains"] = 2;
    expect_fail(a, "rig");
    a = hair_args();
    a["strands"] = 500;
    expect_fail(a, "strands");
    a = hair_args();
    a["scalp"] = "nope";
    expect_fail(a, "scalp");
    a = hair_args();
    a["name"] = "Bad Name";
    expect_fail(a, "name");
    a = hair_args();
    a["textureSize"] = 100000;
    expect_fail(a, "textureSize");
    CHECK_FALSE(std::filesystem::exists(p.file(kTex)));
}

TEST_CASE("model.hair_cards: a document the evaluator refuses writes nothing") {
    AssetsProject p;
    write_all(p.file(kModel), kHead);
    const std::string before = read_all(p.file(kModel));
    Json a = hair_args();
    a["segments"] = 99;
    CHECK_FALSE(p.call("model.hair_cards", a).ok);
    a = hair_args();
    a["guides"] = Json::array({Json::array({Json::array({0, 1.9, 0})})});  // one point
    CHECK_FALSE(p.call("model.hair_cards", a).ok);
    a = hair_args();
    a["guides"] =
        Json::array({Json::array({Json::array({0, 1.9, 0}), Json::array({0, 1.9, 0})})});  // coincident points
    CHECK_FALSE(p.call("model.hair_cards", a).ok);
    CHECK(read_all(p.file(kModel)) == before);
    CHECK_FALSE(std::filesystem::exists(p.file(kTex)));
    CHECK_FALSE(std::filesystem::exists(p.file("assets/models/person.glb")));
}

TEST_CASE("model.hair_cards: a .glb no model document made is not replaced, and nothing is written") {
    AssetsProject p;
    write_all(p.file(kModel), kHead);
    write_all(p.file("assets/models/person.glb"), "not a model");
    CHECK_FALSE(p.call("model.hair_cards", hair_args()).ok);
    CHECK(read_all(p.file(kModel)) == std::string(kHead));
    CHECK_FALSE(std::filesystem::exists(p.file(kTex)));
    CHECK(p.call("model.hair_cards",
                 [] {
                     Json a = hair_args();
                     a["overwrite"] = true;
                     return a;
                 }())
              .ok);
}

TEST_CASE("model.hair_cards: bad chain settings fail before anything is written") {
    AssetsProject p;
    write_all(p.file(kModel), kHead);
    p.ok("rig.create", {{"path", kRig}, {"model", kModel}, {"template", "humanoid"}});
    const std::string before = read_all(p.file(kModel)), rigBefore = read_all(p.file(kRig));
    for (const Json& bad : {Json{{"chains", 99}}, Json{{"chainSegments", 0}}, Json{{"from", "heed"}}}) {
        Json a = hair_args();
        a["rig"] = kRig;
        for (auto it = bad.begin(); it != bad.end(); ++it) a[it.key()] = it.value();
        const CommandResult r = p.call("model.hair_cards", a);
        CHECK_FALSE(r.ok);
        CHECK(read_all(p.file(kModel)) == before);
        CHECK(read_all(p.file(kRig)) == rigBefore);
        CHECK_FALSE(std::filesystem::exists(p.file(kTex)));
    }
    Json a = hair_args();
    a["rig"] = kRig;
    a["from"] = "heed";
    CHECK(p.call("model.hair_cards", a).error.dump().find("head") != std::string::npos);
}

TEST_CASE("model.hair_cards: an existing picture that is not the command's is refused without overwrite") {
    AssetsProject p;
    write_all(p.file(kModel), kHead);
    write_all(p.file(kTex), "mine");
    CHECK_FALSE(p.call("model.hair_cards", hair_args()).ok);
    CHECK(read_all(p.file(kTex)) == "mine");
    CHECK(read_all(p.file(kModel)) == std::string(kHead));
    Json a = hair_args();
    a["overwrite"] = true;
    p.ok("model.hair_cards", a);
    CHECK(read_all(p.file(kTex)) != "mine");
}

TEST_CASE("model.hair_cards: the strand picture has fixed bytes, and the glb carries the hair material") {
    AssetsProject p;
    write_all(p.file(kModel), kHead);
    const Json r = p.ok("model.hair_cards", hair_args());
    const std::string png = read_all(p.file(kTex));
    CHECK(sha256_hex(png) == "b79bed9e78920a31c2a7714e2a9831a89dab57b8698a5bca828abf4318358b2d");
    const std::string glb = read_all(p.file(r["output"].get<std::string>()));
    CHECK(glb.find("factoriaHair") != std::string::npos);
    CHECK(glb.find("KHR_materials_anisotropy") != std::string::npos);
    CHECK(glb.find("anisotropyRotation") != std::string::npos);
    CHECK(glb.find("1.5707") != std::string::npos);
}

TEST_CASE("model.hair_cards: flowMap writes the direction picture, an update keeps what it is not given, flowMap false "
          "leaves the file") {
    AssetsProject p;
    write_all(p.file(kModel), kHead);
    Json a = hair_args();
    a["flowMap"] = true;
    a["part"] = "wig";
    a["color"] = Json::array({0.9, 0.8, 0.1});
    p.ok("model.hair_cards", a);
    const char* flow = "assets/models/person.hair_flow.png";
    CHECK(std::filesystem::exists(p.file(flow)));
    Json doc = parse_json(read_all(p.file(kModel)), "doc").value();
    CHECK(doc["materials"]["hair"]["hair"]["flowMap"] == true);

    Json b = hair_args();  // no part, color or flowMap
    b["density"] = 300;
    const Json r = p.ok("model.hair_cards", b);
    CHECK(r["cards"]["part"] == "wig");
    CHECK(std::filesystem::exists(p.file(flow)));
    doc = parse_json(read_all(p.file(kModel)), "doc").value();
    CHECK(doc["materials"]["hair"]["color"][0] == 0.9);
    CHECK(doc["materials"]["hair"]["hair"]["flowMap"] == true);

    b["flowMap"] = false;
    const Json dropped = p.ok("model.hair_cards", b);
    CHECK(dropped["nextSteps"].dump().find("no longer uses the strand direction picture") != std::string::npos);
    // the picture stays (a normalMap of a scene may use it) and nextSteps says so
    CHECK(std::filesystem::exists(p.file(flow)));
    doc = parse_json(read_all(p.file(kModel)), "doc").value();
    CHECK_FALSE(doc["materials"]["hair"]["hair"].contains("flowMap"));
    CHECK(doc["materials"]["hair"]["hair"]["rotation"] == 90);
}

TEST_CASE("model.hair_cards: a rig .glb that no rig document baked is refused before the model is written") {
    AssetsProject p;
    write_all(p.file(kModel), kHead);
    p.ok("rig.create", {{"path", kRig}, {"model", kModel}, {"template", "humanoid"}, {"bake", false}});
    const char* rigGlb = "assets/models/person.rig.glb";
    write_all(p.file(rigGlb), "not mine");
    const std::string before = read_all(p.file(kModel)), rigBefore = read_all(p.file(kRig));
    Json a = hair_args();
    a["rig"] = kRig;
    const CommandResult r = p.call("model.hair_cards", a);
    REQUIRE_FALSE(r.ok);
    const std::string text = r.error.dump();
    CHECK(text.find("was not baked by a rig document") != std::string::npos);
    CHECK(text.find("Nothing was written") != std::string::npos);
    CHECK(text.find("overwrite") != std::string::npos);
    CHECK(read_all(p.file(kModel)) == before);  // not even the model
    CHECK(read_all(p.file(kRig)) == rigBefore);
    CHECK(read_all(p.file(rigGlb)) == "not mine");
    CHECK_FALSE(std::filesystem::exists(p.file(kTex)));
    a["overwrite"] = true;
    p.ok("model.hair_cards", a);
    CHECK(read_all(p.file(rigGlb)).substr(0, 4) == "glTF");
}

TEST_CASE("model.info lists hair_cards in its catalog and its description") {
    AssetsProject p;
    const Json catalog = p.ok("model.info", Json::object());
    bool listed = false;
    for (const Json& op : catalog["operations"])
        if (op.value("op", std::string()) == "hair_cards") {
            listed = true;
            CHECK_FALSE(op.value("doc", std::string()).empty());
        }
    CHECK(listed);
    const CommandInfo* info = p.registry.info("model.info");
    REQUIRE(info != nullptr);
    CHECK(info->description.find("hair_cards") != std::string::npos);
}
