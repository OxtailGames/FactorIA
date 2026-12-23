// rig.templates, rig.create, rig.fit, rig.info and rig.bake: rig documents as project files (docs/RIGGING.md). The format, the templates and the
// fit are tested in fa_scene (engine/scene/tests/test_rig.cpp); here: the files, the baked skinned .glb read back through the skeleton loader, the
// recipe, staleness, validation and the teaching errors.
#include <doctest.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdlib>
#include <fstream>

#include "asset_test_helpers.h"
#include "fa/core/fs.h"
#include "fa/core/json_schema.h"
#include "fa/scene/animation.h"
#include "fa/scene/bone_attachment.h"
#include "fa/scene/components.h"
#include "fa/scene/rig_doc.h"
#include "fa/scene/skeleton.h"
#include "fa/scene/world.h"
#include "fa/tooling/rig_bake.h"
#include "fa/tooling/validate.h"
#include "fa_test_paths.h"

using namespace fa;
using namespace fa::testing;

namespace {

const char* kPerson = R"({"format":"factoria.model/1","nodes":[
  {"op":"box","size":[0.36,0.2,0.2],"position":[0,0.95,0],"part":"pelvis"},
  {"op":"box","size":[0.4,0.5,0.22],"position":[0,1.3,0],"part":"torso"},
  {"op":"box","size":[0.1,0.1,0.1],"position":[0,1.6,0],"part":"neck"},
  {"op":"box","size":[0.22,0.25,0.22],"position":[0,1.77,0.02],"part":"head"},
  {"op":"box","size":[0.7,0.1,0.1],"position":[0.55,1.5,0],"part":"arm_l"},
  {"op":"box","size":[0.7,0.1,0.1],"position":[-0.55,1.5,0],"part":"arm_r"},
  {"op":"box","size":[0.14,0.9,0.14],"position":[0.11,0.45,0],"part":"leg_l"},
  {"op":"box","size":[0.14,0.9,0.14],"position":[-0.11,0.45,0],"part":"leg_r"}]})";

const char* kModel = "assets/models/person.model.json";
const char* kRig = "assets/models/person.rig.json";
const char* kGlb = "assets/models/person.rig.glb";

Json create_args(const char* templateName = "humanoid") {
    return {{"path", kRig}, {"model", kModel}, {"template", templateName}};
}

std::vector<std::uint8_t> bytes_of(const std::filesystem::path& p) {
    const std::string s = read_all(p);
    return std::vector<std::uint8_t>(s.begin(), s.end());
}

const SkelNode* node_named(const SkeletonAsset& sk, const std::string& name) {
    for (const SkelNode& n : sk.nodes)
        if (n.name == name) return &n;
    return nullptr;
}

}  // namespace

TEST_CASE("rig.templates: the catalog, then the bones and landmarks of one template with its options") {
    AssetsProject p;
    const Json all = p.ok("rig.templates", {});
    std::vector<std::string> names;
    for (const Json& t : all["templates"]) {
        names.push_back(t["name"]);
        CHECK_FALSE(t["doc"].get<std::string>().empty());
        CHECK_FALSE(t["partWords"].empty());
    }
    CHECK(names == std::vector<std::string>{"humanoid", "quadruped", "bird", "tail", "chain", "generic"});

    const Json human = p.ok("rig.templates", {{"name", "humanoid"}});
    CHECK(human["bones"].size() == 22);
    CHECK(human["bones"][0]["name"] == "root");
    CHECK(human["bones"][0]["parent"] == "");
    bool toeLeaf = false, hasTailLandmark = false;
    for (const Json& b : human["bones"]) toeLeaf = toeLeaf || (b["name"] == "toe_l" && b["leaf"] == true);
    for (const Json& l : human["landmarks"]) hasTailLandmark = hasTailLandmark || l == "toe_l.tail";
    CHECK(toeLeaf);
    CHECK(hasTailLandmark);
    CHECK(p.ok("rig.templates", {{"name", "humanoid"}, {"options", {{"spine", 5}, {"tail", 3}}}})["bones"].size() ==
          22 + 2 + 3);
    CHECK(p.ok("rig.templates", {{"name", "tail"}, {"options", {{"segments", 4}}}})["bones"].size() == 5);

    const CommandResult typo = p.call("rig.templates", {{"name", "humanod"}});
    REQUIRE_FALSE(typo.ok);
    CHECK(typo.error.dump().find("humanoid") != std::string::npos);
    CHECK_FALSE(p.call("rig.templates", {{"name", "humanoid"}, {"options", {{"spine", 9}}}}).ok);
    CHECK_FALSE(p.call("rig.templates", {{"options", {{"spine", 2}}}}).ok);
}

TEST_CASE("rig.create: writes the document, fits and bakes a skinned .glb that loads as a skin and rests in the "
          "model's pose") {
    AssetsProject p;
    write_all(p.file(kModel), kPerson);
    const Json r = p.ok("rig.create", create_args());
    CHECK(r["output"] == kGlb);
    CHECK(r["boneCount"] == 22);
    CHECK(r["fit"]["state"] == "fitted");
    CHECK(r["fit"]["landmarks"]["estimated"] == 0);
    CHECK(r["fit"]["matched"].contains("arm_upper_l"));
    CHECK(r["bake"]["state"] == "baked");
    CHECK(r["bake"]["joints"] == 22);

    const Json saved = parse_json(read_all(p.file(kRig)), "doc").value();
    CHECK(saved["format"] == "factoria.rig/1");
    CHECK(saved["template"] == "humanoid");
    CHECK(saved["model"] == kModel);

    const Json prov = p.manifest()["assets"][kGlb]["provenance"];
    CHECK(prov["kind"] == "model3d");
    CHECK(prov["provider"] == "factoria rig.bake");
    CHECK(prov["source"] == kRig);
    CHECK(prov["recipe"]["command"] == "rig.bake");
    CHECK(prov["recipe"]["args"]["path"] == kRig);
    CHECK(prov["recipe"]["inputs"].size() == 2);

    auto sk = parse_skeleton(bytes_of(p.file(kGlb)), kGlb);
    REQUIRE_MESSAGE(sk.ok(), (sk.ok() ? std::string() : sk.error().to_string()));
    REQUIRE(sk->skins.size() >= 1);
    const SkelSkin& skin = sk->skins[0];
    REQUIRE(skin.joints.size() == 22);
    CHECK(sk->nodes[skin.joints[0]].name == "root");
    const SkelNode* head = node_named(*sk, "head");
    const SkelNode* hand = node_named(*sk, "hand_l");
    REQUIRE(head);
    REQUIRE(hand);
    CHECK(head->translation.y > 0);
    CHECK(hand->translation.x > 0);  // character-left is +X
    CHECK(node_named(*sk, "toe_r") != nullptr);

    // every vertex carries up to four bones whose weights sum to 1 (automatic skin weights, docs/RIGGING.md "Skin weights")
    REQUIRE_FALSE(sk->skinVertices.empty());
    for (const SkinVertices& v : sk->skinVertices) {
        REQUIRE_FALSE(v.joints.empty());
        CHECK(v.joints.size() == v.weights.size());
        for (std::size_t i = 0; i < v.joints.size(); ++i) {
            float total = 0;
            for (int k = 0; k < 4; ++k) {
                total += v.weights[i][k];
                if (v.weights[i][k] > 0) CHECK(v.joints[i][k] < skin.joints.size());
            }
            CHECK(total == doctest::Approx(1.0f).epsilon(1e-4));
            CHECK(v.weights[i][0] >= v.weights[i][1]);
        }
    }
    CHECK(r["skin"]["unweighted"] == 0);
    CHECK(r["skin"]["maxInfluences"].get<int>() <= 4);

    // at rest the skin palette is the identity: the model draws exactly as it was built
    const std::vector<Mat4> palette = skin_palette(*sk, rest_pose(*sk), 0);
    REQUIRE(palette.size() == 22);
    for (const Mat4& m : palette)
        for (int i = 0; i < 16; ++i)
            CHECK(m.m[i] == doctest::Approx((i % 5 == 0) ? 1.0f : 0.0f).epsilon(1e-5).scale(1.0));

    // the same inputs give the same bytes
    const std::string first = read_all(p.file(kGlb));
    CHECK(p.ok("rig.bake", {{"force", true}})["count"] == 1);
    CHECK(read_all(p.file(kGlb)) == first);
}

TEST_CASE("rig.create and rig.fit: a retopologised model keeps its parts, so the skeleton fits it") {
    AssetsProject p;
    write_all(p.file(kModel), kPerson);
    const Json made = p.ok("model.retopo", {{"path", kModel}, {"faces", 600}, {"bake", false}});
    CHECK(made["output"] == "assets/models/person_retopo.glb");
    Json args = create_args();
    args["model"] = made["path"];
    const Json r = p.ok("rig.create", args);
    CHECK(r["fit"]["state"] == "fitted");
    CHECK(r["fit"]["landmarks"]["estimated"] == 0);
    CHECK(r["fit"]["matched"].contains("arm_upper_l"));
    CHECK(r["bake"]["state"] == "baked");
    const Json fit = p.ok("rig.fit", {{"path", kRig}, {"strict", true}});
    CHECK(fit["fit"]["state"] == "fitted");
}

TEST_CASE("rig.create: a model that does not exist, a template typo, an existing document and a bad option teach") {
    AssetsProject p;
    write_all(p.file(kModel), kPerson);

    const CommandResult noModel =
        p.call("rig.create", {{"path", kRig}, {"model", "assets/models/persn.model.json"}, {"template", "humanoid"}});
    REQUIRE_FALSE(noModel.ok);
    CHECK(noModel.error["code"] == "not_found");
    CHECK(noModel.error.dump().find("person.model.json") != std::string::npos);

    const CommandResult typo = p.call("rig.create", create_args("quadruped_"));
    REQUIRE_FALSE(typo.ok);
    CHECK(typo.error.dump().find("quadruped") != std::string::npos);

    const CommandResult bad = p.call(
        "rig.create", {{"path", kRig}, {"model", kModel}, {"template", "humanoid"}, {"options", {{"spine", 99}}}});
    REQUIRE_FALSE(bad.ok);
    CHECK(bad.error.dump().find("/options/spine") != std::string::npos);
    CHECK_FALSE(p.exists(kRig));

    CHECK_FALSE(
        p.call("rig.create", {{"path", "assets/models/person.json"}, {"model", kModel}, {"template", "humanoid"}}).ok);
    CHECK_FALSE(
        p.call("rig.create", {{"path", "elsewhere/person.rig.json"}, {"model", kModel}, {"template", "humanoid"}}).ok);

    p.ok("rig.create", create_args());
    const CommandResult again = p.call("rig.create", create_args());
    REQUIRE_FALSE(again.ok);
    CHECK(again.error.dump().find("overwrite") != std::string::npos);
    p.ok("rig.create",
         {{"path", kRig}, {"model", kModel}, {"template", "humanoid"}, {"overwrite", true}, {"bake", false}});
}

TEST_CASE(
    "rig.create: other templates, a generic rig gets one bone per part, and bake false only writes the document") {
    AssetsProject p;
    write_all(p.file(kModel), kPerson);
    const Json generic =
        p.ok("rig.create",
             {{"path", "assets/models/g.rig.json"}, {"model", kModel}, {"template", "generic"}, {"bake", false}});
    CHECK(generic["boneCount"] == 9);  // root and the 8 parts
    CHECK(generic["bake"]["state"] == "missing");
    CHECK_FALSE(p.exists("assets/models/g.rig.glb"));
    const Json saved = parse_json(read_all(p.file("assets/models/g.rig.json")), "g").value();
    CHECK(saved["bones"].size() == 8);  // `root` is implicit

    const Json tail = p.ok("rig.create", {{"path", "assets/models/t.rig.json"},
                                          {"model", kModel},
                                          {"template", "tail"},
                                          {"options", {{"segments", 5}}}});
    CHECK(tail["boneCount"] == 6);
    CHECK(p.exists("assets/models/t.rig.glb"));
}

TEST_CASE("rig.fit: parts and landmarks change the fit and re-bake; a name that does not exist writes nothing and says "
          "what to use") {
    AssetsProject p;
    write_all(p.file(kModel), kPerson);
    p.ok("rig.create", create_args());
    const std::string before = read_all(p.file(kRig));
    const std::string glbBefore = read_all(p.file(kGlb));

    const CommandResult missing = p.call("rig.fit", {{"path", kRig}, {"parts", {{"head", Json::array({"hed"})}}}});
    REQUIRE_FALSE(missing.ok);
    CHECK(missing.error["code"] == "fit_failed");
    CHECK(missing.error.dump().find("Did you mean 'head'") != std::string::npos);
    const CommandResult badBone = p.call("rig.fit", {{"path", kRig}, {"landmarks", {{"hed", {0, 1, 0}}}}});
    REQUIRE_FALSE(badBone.ok);
    CHECK(badBone.error["code"] == "invalid_document");
    CHECK(badBone.error.dump().find("/landmarks/hed") != std::string::npos);
    CHECK(read_all(p.file(kRig)) == before);

    const Json plan = p.ok("rig.fit", {{"path", kRig}, {"landmarks", {{"head", {0, 1.6, 0.02}}}}, {"dryRun", true}});
    CHECK(plan["written"] == false);
    CHECK(read_all(p.file(kRig)) == before);
    CHECK(read_all(p.file(kGlb)) == glbBefore);

    const Json r = p.ok("rig.fit", {{"path", kRig}, {"landmarks", {{"head", {0, 1.6, 0.02}}}}, {"strict", true}});
    CHECK(r["written"] == true);
    CHECK(r["fit"]["landmarks"]["override"] == 1);
    CHECK(r["bake"]["state"] == "baked");
    CHECK(read_all(p.file(kGlb)) != glbBefore);
    const Json saved = parse_json(read_all(p.file(kRig)), "doc").value();
    CHECK(saved["landmarks"]["head"][1] == doctest::Approx(1.6));
    CHECK(saved["strict"] == true);
    auto sk = parse_skeleton(bytes_of(p.file(kGlb)), kGlb);
    REQUIRE(sk.ok());
    const SkelNode* neck = node_named(*sk, "head");
    REQUIRE(neck);
    CHECK(neck->translation.y == doctest::Approx(1.6f - 1.55f).epsilon(0.001));  // relative to the neck's head

    // null removes an entry, then the entry is gone
    p.ok("rig.fit", {{"path", kRig}, {"landmarks", {{"head", nullptr}}}});
    CHECK_FALSE(parse_json(read_all(p.file(kRig)), "doc").value().contains("landmarks"));

    // nothing to change: only shows the fit
    const Json show = p.ok("rig.fit", {{"path", kRig}});
    CHECK(show["written"] == false);
    CHECK(show["fit"]["state"] == "fitted");
}

TEST_CASE("rig.fit: strict turns an estimated joint into an error that says what to give; a model without the parts "
          "only warns otherwise") {
    AssetsProject p;
    write_all(p.file("assets/models/blob.model.json"),
              R"({"format":"factoria.model/1","nodes":[{"op":"box","size":[0.5,1.8,0.3],"position":[0,0.9,0]}]})");
    const Json r = p.ok("rig.create", {{"path", "assets/models/blob.rig.json"},
                                       {"model", "assets/models/blob.model.json"},
                                       {"template", "humanoid"}});
    CHECK(r["fit"]["landmarks"]["estimated"].get<int>() > 0);
    CHECK_FALSE(r["fit"]["warnings"].empty());
    const CommandResult strict = p.call("rig.fit", {{"path", "assets/models/blob.rig.json"}, {"strict", true}});
    REQUIRE_FALSE(strict.ok);
    CHECK(strict.error["code"] == "fit_failed");
    CHECK(strict.error.dump().find("landmarks") != std::string::npos);
    CHECK_FALSE(parse_json(read_all(p.file("assets/models/blob.rig.json")), "d").value().contains("strict"));
}

TEST_CASE("rig.info: validity with every issue, the output, the bake state and the fit") {
    AssetsProject p;
    write_all(p.file(kModel), kPerson);
    p.ok("rig.create", create_args());
    const Json info = p.ok("rig.info", {{"path", kRig}});
    CHECK(info["valid"] == true);
    CHECK(info["template"] == "humanoid");
    CHECK(info["bake"]["state"] == "fresh");
    CHECK(info["fit"]["boneCount"] == 22);
    CHECK(p.ok("rig.info", {{"path", kRig}, {"fit", false}}).contains("fit") == false);

    write_all(
        p.file("assets/models/bad.rig.json"),
        R"({"format":"factoria.rig/1","model":"assets/models/person.model.json","template":"humanod","options":{"spine":99},"bogus":1})");
    const Json bad = p.ok("rig.info", {{"path", "assets/models/bad.rig.json"}});
    CHECK(bad["valid"] == false);
    CHECK(bad["issues"].size() >= 2);
    CHECK(bad["issues"].dump().find("humanoid") != std::string::npos);

    const CommandResult gone = p.call("rig.info", {{"path", "assets/models/persn.rig.json"}});
    REQUIRE_FALSE(gone.ok);
    CHECK(gone.error["code"] == "not_found");
    CHECK(gone.error.dump().find("person.rig.json") != std::string::npos);
}

TEST_CASE(
    "rig.bake: a changed model or document makes the .glb stale; validate warns, regenerate and bake build it again") {
    AssetsProject p;
    write_all(p.file(kModel), kPerson);
    p.ok("rig.create", create_args());
    CHECK(p.ok("assets.regenerate", {{"stale", true}})["count"] == 0);
    CHECK(p.ok("rig.bake", {})["count"] == 0);
    CHECK(rig_bake_status(p.dir, kRig).state == RigBakeState::Fresh);

    std::string changed = kPerson;
    changed.replace(changed.find("[0.7,0.1,0.1],\"position\":[0.55"), 5, "[0.9,");
    write_all(p.file(kModel), changed);
    CHECK(rig_bake_status(p.dir, kRig).state == RigBakeState::Stale);
    CHECK(p.ok("rig.info", {{"path", kRig}, {"fit", false}})["bake"]["state"] == "stale");
    bool warned = false;
    for (const ValidationIssue& w : validate_project(p.dir).warnings)
        warned = warned || w.message.find("'assets/models/person.rig.glb' is stale") != std::string::npos;
    CHECK(warned);
    const Json plan = p.ok("rig.bake", {{"dryRun", true}});
    REQUIRE(plan["wouldBake"].size() == 1);
    CHECK(plan["wouldBake"][0]["reason"] == "stale");
    const std::string first = read_all(p.file(kGlb));
    CHECK(p.ok("assets.regenerate", {{"stale", true}})["count"] == 1);
    const std::string second = read_all(p.file(kGlb));
    CHECK(second != first);
    CHECK(rig_bake_status(p.dir, kRig).state == RigBakeState::Fresh);

    // the bake before an export
    write_all(p.file(kRig), read_all(p.file(kRig)) + " ");
    CHECK(rig_bake_status(p.dir, kRig).state == RigBakeState::Stale);
    auto baked = bake_rig_documents_if_needed(p.dir);
    REQUIRE(baked.ok());
    CHECK(baked->size() == 1);
    CHECK(bake_rig_documents_if_needed(p.dir)->empty());
}

TEST_CASE("rig.bake: a file nobody baked is not replaced unless overwrite is true") {
    AssetsProject p;
    write_all(p.file(kModel), kPerson);
    p.ok("rig.create", {{"path", kRig}, {"model", kModel}, {"template", "humanoid"}, {"bake", false}});
    write_all(p.file(kGlb), "not mine");
    const CommandResult r = p.call("rig.bake", {{"path", kRig}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find("overwrite") != std::string::npos);
    CHECK(read_all(p.file(kGlb)) == "not mine");
    p.ok("rig.bake", {{"path", kRig}, {"overwrite", true}});
    CHECK(read_all(p.file(kGlb)).substr(0, 4) == "glTF");
}

TEST_CASE(
    "rig.add_chain: a chain of bones along a part is recorded, fitted, baked and listed; mistakes write nothing") {
    AssetsProject p;
    const char* styled = R"({"format":"factoria.model/1","nodes":[
  {"op":"box","size":[0.36,0.2,0.2],"position":[0,0.95,0],"part":"pelvis"},
  {"op":"box","size":[0.4,0.5,0.22],"position":[0,1.3,0],"part":"torso"},
  {"op":"box","size":[0.1,0.1,0.1],"position":[0,1.6,0],"part":"neck"},
  {"op":"box","size":[0.22,0.25,0.22],"position":[0,1.77,0.02],"part":"head"},
  {"op":"box","size":[0.26,0.4,0.1],"position":[0,1.85,-0.12],"part":"hair"},
  {"op":"box","size":[0.5,0.4,0.4],"position":[0,0.8,0],"part":"skirt"},
  {"op":"box","size":[0.7,0.1,0.1],"position":[0.55,1.5,0],"part":"arm_l"},
  {"op":"box","size":[0.7,0.1,0.1],"position":[-0.55,1.5,0],"part":"arm_r"},
  {"op":"box","size":[0.14,0.9,0.14],"position":[0.11,0.45,0],"part":"leg_l"},
  {"op":"box","size":[0.14,0.9,0.14],"position":[-0.11,0.45,0],"part":"leg_r"}]})";
    write_all(p.file(kModel), styled);
    p.ok("rig.create", create_args());
    const std::string before = read_all(p.file(kRig));

    // mistakes: nothing is written, the answer says what to use
    const CommandResult badPart = p.call("rig.add_chain", {{"path", kRig}, {"part", "hai"}, {"from", "head"}});
    REQUIRE_FALSE(badPart.ok);
    CHECK(badPart.error.dump().find("Did you mean 'hair'") != std::string::npos);
    const CommandResult badFrom = p.call("rig.add_chain", {{"path", kRig}, {"part", "hair"}, {"from", "hed"}});
    REQUIRE_FALSE(badFrom.ok);
    CHECK(badFrom.error.dump().find("Did you mean 'head'") != std::string::npos);
    const CommandResult badSegments = p.call("rig.add_chain", {{"path", kRig}, {"part", "hair"}, {"segments", 40}});
    REQUIRE_FALSE(badSegments.ok);
    CHECK(badSegments.error.dump().find("segments") != std::string::npos);
    const CommandResult tooMany =
        p.call("rig.add_chain", {{"path", kRig}, {"part", "skirt"}, {"segments", 16}, {"count", 32}});
    REQUIRE_FALSE(tooMany.ok);
    const std::string budget = tooMany.error.dump();
    CHECK(budget.find("'skirt' 512") != std::string::npos);
    CHECK(budget.find("at most 512") != std::string::npos);
    CHECK(read_all(p.file(kRig)) == before);

    const Json r = p.ok("rig.add_chain", {{"path", kRig}, {"part", "hair"}, {"from", "head"}, {"segments", 3}});
    CHECK(r["written"] == true);
    CHECK(r["chain"]["name"] == "hair");
    CHECK(r["chain"]["bones"] == Json::array({"hair_0_1", "hair_0_2", "hair_0_3"}));
    CHECK(r["chain"]["length"].get<double>() == doctest::Approx(0.4).epsilon(0.02));
    CHECK(r["boneCount"] == 25);
    CHECK(r["bake"]["state"] == "baked");
    CHECK(r["bake"]["joints"] == 25);
    CHECK(r["nextSteps"].dump().find("SpringBones") != std::string::npos);
    CHECK(r["fit"]["bones"][22]["chain"] == "hair");
    auto sk = parse_skeleton(bytes_of(p.file(kGlb)), kGlb);
    REQUIRE(sk.ok());
    const SkelNode* h2 = node_named(*sk, "hair_0_2");
    REQUIRE(h2);
    CHECK(h2->chain == "hair");
    CHECK(h2->role == "chain");

    const Json saved = parse_json(read_all(p.file(kRig)), "doc").value();
    CHECK(saved["chains"][0]["part"] == "hair");
    CHECK(saved["chains"][0]["segments"] == 3);

    // the same name twice is refused; a second chain needs its own
    const CommandResult dup = p.call("rig.add_chain", {{"path", kRig}, {"part", "hair"}});
    REQUIRE_FALSE(dup.ok);
    CHECK(dup.error.dump().find("already has a chain called 'hair'") != std::string::npos);
    p.ok("rig.add_chain", {{"path", kRig}, {"part", "skirt"}, {"from", "root"}, {"segments", 2}, {"count", 6}});

    const Json info = p.ok("rig.info", {{"path", kRig}});
    REQUIRE(info["chains"].size() == 2);
    CHECK(info["chains"][0]["name"] == "hair");
    CHECK(info["chains"][0]["bones"].size() == 3);
    CHECK(info["chains"][1]["boneCount"] == 12);
    CHECK(info["chains"][1]["length"].get<double>() > 0.3);

    // remove: the document and the .glb go back to the template's bones
    const CommandResult noChain = p.call("rig.remove_chain", {{"path", kRig}, {"name", "har"}});
    REQUIRE_FALSE(noChain.ok);
    CHECK(noChain.error.dump().find("Did you mean 'hair'") != std::string::npos);
    p.ok("rig.remove_chain", {{"path", kRig}, {"name", "hair"}});
    p.ok("rig.remove_chain", {{"path", kRig}, {"name", "skirt"}});
    CHECK_FALSE(parse_json(read_all(p.file(kRig)), "doc").value().contains("chains"));
    CHECK(read_all(p.file(kRig)) == before);
    auto back = parse_skeleton(bytes_of(p.file(kGlb)), kGlb);
    REQUIRE(back.ok());
    CHECK(back->skins[0].joints.size() == 22);
}

TEST_CASE("rig.add_chain: a part called like the template's own chain gets another chain name") {
    AssetsProject p;
    write_all(p.file(kModel), R"({"format":"factoria.model/1","nodes":[
      {"op":"box","size":[0.6,0.4,1.0],"position":[0,0.6,0],"part":"body"},
      {"op":"box","size":[0.1,0.1,0.6],"position":[0,0.6,-0.8],"part":"tail"}]})");
    p.ok("rig.create", {{"path", kRig}, {"model", kModel}, {"template", "quadruped"}, {"bake", false}});
    const Json r = p.ok("rig.add_chain", {{"path", kRig}, {"part", "tail"}, {"from", "root"}, {"bake", false}});
    CHECK(r["chain"]["name"] == "tail_2");
    // a second chain of the same part skips the name the document already uses
    const Json r3 = p.ok("rig.add_chain", {{"path", kRig}, {"part", "tail"}, {"from", "root"}, {"bake", false}});
    CHECK(r3["chain"]["name"] == "tail_3");
    const CommandResult named =
        p.call("rig.add_chain", {{"path", kRig}, {"part", "body"}, {"name", "tail"}, {"bake", false}});
    REQUIRE_FALSE(named.ok);
    CHECK(named.error.dump().find("Choose another `name`") != std::string::npos);
}

namespace {

// kPerson with one more part: `extra` is the node text
std::string person_with(const std::string& extra) {
    std::string text = kPerson;
    text.replace(text.rfind("]}"), 2, "," + extra + "]}");
    return text;
}

}  // namespace

TEST_CASE("rig.add_chain: a flat part is a row of strands side by side, a tiny part stays finite, a part on the right "
          "side still gets both sides") {
    AssetsProject p;
    // a cape: flat (0.8 wide, 0.6 tall, 1 cm thick), three strands in a row across its width; a dot; an ear on the right
    write_all(p.file(kModel), person_with(R"({"op":"box","size":[0.8,0.6,0.01],"position":[0,1.3,-0.2],"part":"cape"},
        {"op":"box","size":[0.001,0.001,0.001],"position":[0,1.3,-0.2],"part":"dot"},
        {"op":"box","size":[0.1,0.4,0.1],"position":[-0.6,1.8,0],"part":"ear"})"));
    p.ok("rig.create", {{"path", kRig}, {"model", kModel}, {"template", "humanoid"}, {"bake", false}});
    const Json row =
        p.ok("rig.add_chain",
             {{"path", kRig}, {"part", "cape"}, {"from", "spine_3"}, {"segments", 2}, {"count", 3}, {"bake", false}});
    CHECK(row["chain"]["bones"].size() == 6);
    CHECK(row["bake"]["state"] != "baked");  // bake:false writes the document only
    CHECK_FALSE(std::filesystem::exists(p.file(kGlb)));
    std::vector<double> xs, ys, zs;
    for (const Json& b : row["fit"]["bones"])
        if (b.value("chain", std::string()) == "cape" && b["segment"] == 1) {
            xs.push_back(b["head"][0].get<double>());
            ys.push_back(b["head"][1].get<double>());
            zs.push_back(b["head"][2].get<double>());
        }
    REQUIRE(xs.size() == 3);
    std::sort(xs.begin(), xs.end());
    CHECK(xs[1] - xs[0] > 0.15);  // spread across the width...
    CHECK(xs[2] - xs[1] > 0.15);
    CHECK(xs[2] - xs[0] < 0.8);              // ...inside the cape
    CHECK(std::fabs(ys[0] - ys[1]) < 1e-4);  // and all at the same height and depth
    CHECK(std::fabs(zs[0] - zs[2]) < 1e-4);

    // the smallest part a model can have (a 1 mm box; the fit's "no length" guard, 0.1 mm, is out of reach of the model
    // ops): a chain along it is accepted and every bone is a finite number, not a NaN
    const Json dot =
        p.ok("rig.add_chain", {{"path", kRig}, {"part", "dot"}, {"from", "head"}, {"segments", 3}, {"bake", false}});
    for (const Json& b : dot["fit"]["bones"])
        if (b.value("chain", std::string()) == "dot")
            for (const char* end : {"head", "tail"})
                for (int k = 0; k < 3; ++k) CHECK(std::isfinite(b[end][std::size_t(k)].get<double>()));

    // every part on the right (-X): the chain with `mirror` still has a strand on each side, the left one at +X
    const Json both =
        p.ok("rig.add_chain",
             {{"path", kRig}, {"part", "ear"}, {"from", "head"}, {"segments", 2}, {"mirror", true}, {"bake", false}});
    const double plane = both["fit"]["symmetryX"].get<double>();
    int left = 0, right = 0;
    for (const Json& b : both["fit"]["bones"])
        if (b.value("chain", std::string()) == "ear" && b["segment"] == 1) {
            if (b["side"] == "l") {
                CHECK(b["head"][0].get<double>() > plane);
                ++left;
            } else {
                CHECK(b["head"][0].get<double>() < plane);
                ++right;
            }
        }
    CHECK(left == 1);
    CHECK(right == 1);
}

TEST_CASE("rig.add_chain: a .glb that no rig document baked is not replaced unless overwrite is true") {
    AssetsProject p;
    write_all(p.file(kModel),
              person_with(R"({"op":"box","size":[0.26,0.4,0.1],"position":[0,1.85,-0.12],"part":"hair"})"));
    p.ok("rig.create", {{"path", kRig}, {"model", kModel}, {"template", "humanoid"}, {"bake", false}});
    write_all(p.file(kGlb), "not mine");
    const Json r = p.ok("rig.add_chain", {{"path", kRig}, {"part", "hair"}, {"from", "head"}});
    CHECK(r["written"] == true);  // the document is written, the bake says why it did not happen
    CHECK(r["bake"]["state"] == "failed");
    CHECK(r["bake"].dump().find("overwrite") != std::string::npos);  // the hint says what to pass
    CHECK(read_all(p.file(kGlb)) == "not mine");
    p.ok("rig.remove_chain", {{"path", kRig}, {"name", "hair"}, {"bake", false}});
    const Json again = p.ok("rig.add_chain", {{"path", kRig}, {"part", "hair"}, {"from", "head"}, {"overwrite", true}});
    CHECK(again["bake"]["state"] == "baked");
    CHECK(read_all(p.file(kGlb)).substr(0, 4) == "glTF");
}

TEST_CASE("project.validate: a rig document with mistakes is an error per issue; one not baked yet is a warning") {
    AssetsProject p;
    write_all(p.file(kModel), kPerson);
    p.ok("rig.create", {{"path", kRig}, {"model", kModel}, {"template", "humanoid"}, {"bake", false}});
    bool notBaked = false;
    const ValidationReport warn = validate_project(p.dir);
    for (const ValidationIssue& w : warn.warnings)
        notBaked = notBaked || (w.file == kRig && w.hint.find("rig.bake") != std::string::npos);
    CHECK(notBaked);
    for (const ValidationIssue& e : warn.errors) CHECK_MESSAGE(e.file != kRig, e.message);

    write_all(
        p.file("assets/models/bad.rig.json"),
        R"({"format":"factoria.rig/1","model":"assets/models/person.model.json","template":"humanoid","landmarks":{"hed":[0,1,0]},"parts":{"head":["nothing"]}})");
    int onBad = 0;
    for (const ValidationIssue& e : validate_project(p.dir).errors)
        if (e.file == "assets/models/bad.rig.json") ++onBad;
    CHECK(onBad >= 1);
}

TEST_CASE("rig schema: schemas/rig.schema.json is the schema the catalog builds, and valid documents pass it") {
    namespace stdfs = std::filesystem;
    const stdfs::path file = stdfs::path(FA_REPO_ROOT) / "schemas" / "rig.schema.json";
    const Json built = rig_doc_schema();
    if (const char* regenerate = std::getenv("FA_REGENERATE_RIG_SCHEMA");
        regenerate && std::string(regenerate) == "1") {
        std::ofstream out(file, std::ios::binary);
        out << built.dump(2) << "\n";
    }
    auto schema = parse_json(read_all(file), "rig.schema.json");
    REQUIRE(schema.ok());
    CHECK_MESSAGE(
        *schema == built,
        "schemas/rig.schema.json is out of date: run the tests with FA_REGENERATE_RIG_SCHEMA=1 to write it again");

    Json sample = *parse_json(
        R"({"format":"factoria.rig/1","model":"assets/models/a.model.json","template":"quadruped","options":{"tail":4},
        "parts":{"head":["skull","jaw"]},"landmarks":{"head":[0,1,0.5],"tail_1.tail":[0,0.8,-1]},"symmetryX":0,"strict":true,
        "skin":{"method":"heat","maxInfluences":3,"smooth":2,"parts":{"sleeve":{"method":"rigid","bone":"arm_upper_l"}},
                "edits":[{"op":"set","bone":"hand_l","weight":1,"part":"glove"},{"op":"mirror","from":"l"},{"op":"limit","max":2,"part":["a","b"]}]}})",
        "sample");
    CHECK(validate_json(*schema, sample).empty());
    Json broken = sample;
    broken["template"] = "dragon";
    CHECK_FALSE(validate_json(*schema, broken).empty());
    broken = sample;
    broken["landmarks"]["head"] = Json::array({0, 1});
    CHECK_FALSE(validate_json(*schema, broken).empty());
    broken = sample;
    broken["skin"]["method"] = "magic";
    CHECK_FALSE(validate_json(*schema, broken).empty());
    broken = sample;
    broken["skin"]["edits"][0]["op"] = "paint";
    CHECK_FALSE(validate_json(*schema, broken).empty());
}

TEST_CASE("rig.bake mergeParts: parts that share a material become one submesh, the vertices and so the pose stay the "
          "same, and the choice is kept") {
    AssetsProject p;
    write_all(p.file(kModel), kPerson);
    const Json created = p.ok("rig.create", create_args());
    CHECK(created["bake"]["state"] == "baked");
    const std::vector<std::uint8_t> unmerged = bytes_of(p.file(kGlb));

    const Json r = p.ok("rig.bake", {{"path", kRig}, {"mergeParts", true}});
    REQUIRE(r["baked"].size() == 1);
    CHECK(r["baked"][0]["mergeParts"] == true);
    CHECK(r["baked"][0]["submeshesBefore"] == 8);
    CHECK(r["baked"][0]["submeshes"] == 1);
    CHECK(bytes_of(p.file(kGlb)) != unmerged);
    CHECK(p.manifest()["assets"][kGlb]["provenance"]["recipe"]["args"]["mergeParts"] == true);

    // omitted: the last bake's choice is repeated; false turns it off again and gives the first bytes back
    p.ok("rig.bake", {{"path", kRig}});
    CHECK(p.manifest()["assets"][kGlb]["provenance"]["recipe"]["args"]["mergeParts"] == true);
    p.ok("rig.bake", {{"path", kRig}, {"mergeParts", false}});
    CHECK(bytes_of(p.file(kGlb)) == unmerged);
    // with no path, an explicit mergeParts bakes only the documents whose choice changes: the others would write the same bytes
    CHECK(p.ok("rig.bake", {{"mergeParts", false}})["count"] == 0);
    CHECK(p.ok("rig.bake", {{"mergeParts", true}})["count"] == 1);
    CHECK(p.ok("rig.bake", {{"mergeParts", true}})["count"] == 0);
    p.ok("rig.bake", {{"path", kRig}, {"mergeParts", false}});

    // the merge itself: same vertex arrays, same set of triangles, one submesh per material
    auto doc = load_rig_document(p.dir, kRig);
    REQUIRE(doc.ok());
    auto eval = rig_evaluate(p.dir, *doc, true);
    REQUIRE(eval.ok());
    MeshData merged = eval->mesh;
    CHECK(rig_merge_parts(merged) == 1);
    CHECK(merged.positions == eval->mesh.positions);
    CHECK(merged.indices.size() == eval->mesh.indices.size());
    CHECK(merged.submeshes.size() == 1);
    CHECK(merged.submeshes[0].count == merged.indices.size());
    CHECK(merged.submeshes[0].part.find("head") != std::string::npos);
    auto triangles = [](const MeshData& m) {
        std::vector<std::array<std::uint32_t, 3>> t;
        for (const MeshSubmesh& s : m.submeshes)
            for (std::uint32_t i = s.start; i < s.start + s.count; i += 3)
                t.push_back({m.indices[i], m.indices[i + 1], m.indices[i + 2]});
        std::sort(t.begin(), t.end());
        return t;
    };
    CHECK(triangles(merged) == triangles(eval->mesh));

    // a part with alphaMode clip does not join the opaque parts of otherwise equal fields, and a clip cutoff tells two clip parts apart
    MeshData cut = eval->mesh;
    REQUIRE(cut.submeshes.size() >= 3);
    cut.submeshes[1].material.clip = true;
    cut.submeshes[1].material.alphaCutoff = 0.3f;
    MeshData cutAgain = cut;
    CHECK(rig_merge_parts(cut) == 2);
    cutAgain.submeshes[2].material.clip = true;
    cutAgain.submeshes[2].material.alphaCutoff = 0.6f;
    CHECK(rig_merge_parts(cutAgain) == 3);
}

TEST_CASE("rig.add_socket: a socket of a rig document is baked into the .glb, a thing hangs from it, mistakes write "
          "nothing") {
    AssetsProject p;
    write_all(p.file(kModel), kPerson);
    p.ok("rig.create", create_args());
    const std::string before = read_all(p.file(kRig));

    const CommandResult badBone = p.call("rig.add_socket", {{"path", kRig}, {"name", "grip"}, {"bone", "hnd_r"}});
    REQUIRE_FALSE(badBone.ok);
    CHECK(badBone.error.dump().find("Did you mean 'hand_r'") != std::string::npos);
    CHECK(badBone.error.dump().find("/sockets/0/bone") != std::string::npos);
    const CommandResult boneName = p.call("rig.add_socket", {{"path", kRig}, {"name", "head"}, {"bone", "hand_r"}});
    REQUIRE_FALSE(boneName.ok);
    CHECK(boneName.error.dump().find("is the name of a bone") != std::string::npos);
    const CommandResult badName = p.call("rig.add_socket", {{"path", kRig}, {"name", "Grip 1"}, {"bone", "hand_r"}});
    REQUIRE_FALSE(badName.ok);
    CHECK(badName.error.value("code", std::string()) == "invalid_argument");
    CHECK(read_all(p.file(kRig)) == before);

    const Json added = p.ok("rig.add_socket", {{"path", kRig},
                                               {"name", "grip"},
                                               {"bone", "hand_r"},
                                               {"offset", Json::array({0.0, -0.05, 0.0})},
                                               {"rotation", Json::array({90, 0, 0})}});
    CHECK(added["bake"]["state"] == "baked");
    CHECK(added["bake"]["joints"] == 22);  // a socket is no joint
    CHECK(added["sockets"] == Json::array({"grip"}));
    auto sk = parse_skeleton(bytes_of(p.file(kGlb)), kGlb);
    REQUIRE(sk.ok());
    const SkelNode* grip = node_named(*sk, "grip");
    REQUIRE(grip);
    CHECK(grip->socket);
    REQUIRE(grip->parent >= 0);
    CHECK(sk->nodes[std::size_t(grip->parent)].name == "hand_r");
    CHECK(attach_names(*sk, {}).sockets == std::vector<std::string>{"grip"});
    CHECK(p.ok("rig.info", {{"path", kRig}, {"fit", false}})["sockets"][0]["bone"] == "hand_r");

    const CommandResult twice = p.call("rig.add_socket", {{"path", kRig}, {"name", "grip"}, {"bone", "hand_l"}});
    REQUIRE_FALSE(twice.ok);
    CHECK(twice.error.value("code", std::string()) == "exists");
    p.ok("rig.add_socket", {{"path", kRig}, {"name", "grip"}, {"bone", "hand_l"}, {"replace", true}});
    CHECK(parse_json(read_all(p.file(kRig)), "doc").value()["sockets"][0]["bone"] == "hand_l");

    // loaded from the .glb, a thing on the socket stands where the hand bone plus the offset are
    {
        ensure_builtin_components();
        const std::filesystem::path old = fs::project_root();
        fs::set_project_root(p.dir);
        World world;
        const Entity hero = world.create("hero", "hero");
        world.add<Animator>(hero).model = kGlb;
        const Entity sword = world.create("sword", "sword");
        world.set_parent(sword, hero, false);
        world.add<BoneAttachment>(sword).bone = "grip";
        const Entity probe = world.create("probe", "probe");
        world.set_parent(probe, hero, false);
        world.add<BoneAttachment>(probe).bone = "hand_l";
        update_animators(world, 0.0f);
        update_bone_attachments(world);
        CHECK(world.bone_frame(sword) != nullptr);
        CHECK(length(world.world_position(sword) - world.world_position(probe)) == doctest::Approx(0.0).epsilon(1e-4));
        CHECK(length(world.world_position(probe)) > 0.5f);
        fs::set_project_root(old);
    }

    const CommandResult unknown = p.call("rig.remove_socket", {{"path", kRig}, {"name", "gripp"}});
    REQUIRE_FALSE(unknown.ok);
    CHECK(unknown.error.dump().find("Did you mean 'grip'") != std::string::npos);
    p.ok("rig.remove_socket", {{"path", kRig}, {"name", "grip"}});
    CHECK(read_all(p.file(kRig)) == before);
}

TEST_CASE("rig.add_socket: a model keeps its sockets in the import settings of assets.json") {
    AssetsProject p;
    write_all(p.file(kModel), kPerson);
    p.ok("rig.create", create_args());
    const std::string glb = read_all(p.file(kGlb));

    const CommandResult badBone = p.call("rig.add_socket", {{"path", kGlb}, {"name", "back"}, {"bone", "spine_9"}});
    REQUIRE_FALSE(badBone.ok);
    CHECK(badBone.error.dump().find("has no bone or rig role 'spine_9'") != std::string::npos);
    const CommandResult missing = p.call("rig.add_socket", {{"path", "assets/no.glb"}, {"name", "a"}, {"bone", "b"}});
    REQUIRE_FALSE(missing.ok);
    CHECK(missing.error.value("code", std::string()) == "not_found");

    const CommandResult joint = p.call("rig.add_socket", {{"path", kGlb}, {"name", "head"}, {"bone", "hand_r"}});
    REQUIRE_FALSE(joint.ok);
    CHECK(joint.error.dump().find("is the name of a bone") != std::string::npos);
    // A node that is no joint (an empty of a modelling tool) does not keep its name from a socket: the socket wins.
    std::string other =
        read_all(std::filesystem::path(FA_REPO_ROOT) / "engine/render/tests/data/skinned_two_bone.gltf");
    const std::size_t column = other.find("\"Column\"");
    REQUIRE(column != std::string::npos);
    write_all(p.file("assets/models/crate.gltf"), other.replace(column, 8, "\"crate\""));
    const Json over =
        p.ok("rig.add_socket", {{"path", "assets/models/crate.gltf"}, {"name", "crate"}, {"bone", "Tip"}});
    CHECK(over["sockets"] == Json::array({"crate"}));

    const Json added = p.ok("rig.add_socket", {{"path", kGlb}, {"name", "back"}, {"bone", "spine_1"}});
    CHECK(added["sockets"] == Json::array({"back"}));
    CHECK(read_all(p.file(kGlb)) == glb);  // the file is not written
    Json manifest = parse_json(read_all(p.file("assets.json")), "assets.json").value();
    CHECK(manifest["assets"][kGlb]["import"]["sockets"][0]["bone"] == "spine_1");
    CHECK(manifest["assets"][kGlb].contains("provenance"));

    const Json info = p.ok("rig.info", {{"path", kGlb}});
    CHECK(info["sockets"][0]["name"] == "back");
    CHECK(info["sockets"][0]["from"] == "assets.json");
    CHECK(info["sockets"][0]["missingBone"] == false);
    CHECK(info["bones"].size() == 22);

    p.ok("rig.remove_socket", {{"path", kGlb}, {"name", "back"}});
    manifest = parse_json(read_all(p.file("assets.json")), "assets.json").value();
    CHECK_FALSE(manifest["assets"][kGlb].contains("import"));
    const CommandResult gone = p.call("rig.remove_socket", {{"path", kGlb}, {"name", "back"}});
    REQUIRE_FALSE(gone.ok);
    CHECK(gone.error.value("code", std::string()) == "not_found");
}
