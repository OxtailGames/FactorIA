// model.hair_cards: the node, the strand pictures, the hair material, the bake and the chain of bones in one call
// (docs/modeling/MODELING_EDITING.md, "Hair cards"). The cards themselves are tested in fa_scene (test_model_hair_cards.cpp).
#include <doctest.h>

#include <filesystem>

#include "asset_test_helpers.h"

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
                {"guides", Json::array({Json::array({Json::array({0, 1.9, 0}), Json::array({0, 1.93, -0.1}), Json::array({0, 1.7, -0.2})})})},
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
