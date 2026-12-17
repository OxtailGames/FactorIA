// model.face and the face bones of a rig (docs/MODELING.md, "Face regions"; docs/RIGGING.md, "Face bones"): detecting the landmarks from named
// parts and from a head, setting and removing them, the teaching errors, the bones rig.create adds only when the model has them, and the
// weights those bones take.
#include <doctest.h>

#include <cmath>

#include "asset_test_helpers.h"
#include "fa/scene/model_doc.h"
#include "fa/tooling/model_bake.h"
#include "fa/tooling/rig_bake.h"

using namespace fa;
using namespace fa::testing;

namespace {

constexpr float kHeadBottom = 1.77f - 0.5f * 0.25f;  // the head box of the test document: centre y 1.77, height 0.25

const char* kBody = R"(
  {"op":"box","size":[0.36,0.2,0.2],"position":[0,0.95,0],"part":"pelvis"},
  {"op":"box","size":[0.4,0.5,0.22],"position":[0,1.3,0],"part":"torso"},
  {"op":"box","size":[0.1,0.1,0.1],"position":[0,1.6,0],"part":"neck"},
  {"op":"box","size":[0.22,0.25,0.22],"position":[0,1.77,0.02],"part":"head"},
  {"op":"box","size":[0.7,0.1,0.1],"position":[0.55,1.5,0],"part":"arm_l"},
  {"op":"box","size":[0.7,0.1,0.1],"position":[-0.55,1.5,0],"part":"arm_r"},
  {"op":"box","size":[0.14,0.9,0.14],"position":[0.11,0.45,0],"part":"leg_l"},
  {"op":"box","size":[0.14,0.9,0.14],"position":[-0.11,0.45,0],"part":"leg_r"})";

const char* kFaceParts = R"(,
  {"op":"box","size":[0.03,0.03,0.03],"position":[0.05,1.8,0.13],"part":"eye_l"},
  {"op":"box","size":[0.03,0.03,0.03],"position":[-0.05,1.8,0.13],"part":"eye_r"},
  {"op":"box","size":[0.08,0.02,0.02],"position":[0,1.71,0.13],"part":"mouth"},
  {"op":"box","size":[0.04,0.01,0.02],"position":[0.05,1.84,0.13],"part":"brow_l"},
  {"op":"box","size":[0.04,0.01,0.02],"position":[-0.05,1.84,0.13],"part":"brow_r"})";

const char* kHeadOnly = "assets/models/head.model.json";
const char* kFull = "assets/models/hero.model.json";
const char* kRig = "assets/models/hero.rig.json";

std::string model_text(bool withFaceParts, const std::string& extra = {}) {
    return std::string(R"({"format":"factoria.model/1",)") + extra + R"("nodes":[)" + std::string(kBody) +
           (withFaceParts ? kFaceParts : "") + "]}";
}

RigEvaluation rig_evaluate_for_test(const AssetsProject& p, const char* rig) {
    auto doc = load_rig_document(p.dir, rig);
    REQUIRE_MESSAGE(doc.ok(), (doc.ok() ? std::string() : doc.error().to_string()));
    auto e = rig_evaluate(p.dir, *doc, true);
    REQUIRE_MESSAGE(e.ok(), (e.ok() ? std::string() : e.error().to_string()));
    return std::move(*e);
}

const Json& landmark(const Json& result, const std::string& name) {
    for (const Json& l : result["landmarks"])
        if (l["name"] == name) return l;
    FAIL("no landmark " << name);
    return result;
}

double num(const Json& v) { return v.get<double>(); }

}  // namespace

TEST_CASE("model.face detect: parts named like the face give high-confidence landmarks on the right sides") {
    AssetsProject p;
    write_all(p.file(kFull), model_text(true));
    const Json r = p.ok("model.face", {{"path", kFull}, {"detect", true}});
    CHECK(r["changed"] == true);
    const Json& eyeL = landmark(r, "eyeL");
    const Json& eyeR = landmark(r, "eyeR");
    CHECK(eyeL["source"] == "part");
    CHECK(eyeL["confidence"] == "high");
    CHECK(eyeL["part"] == "eye_l");
    CHECK(num(eyeL["at"][0]) == doctest::Approx(0.05).epsilon(0.01));  // character-left is +X
    CHECK(num(eyeR["at"][0]) == doctest::Approx(-0.05).epsilon(0.01));
    CHECK(num(eyeL["radius"]) > 0.015);
    CHECK(landmark(r, "mouth")["source"] == "part");
    CHECK(landmark(r, "browL")["source"] == "part");
    CHECK(landmark(r, "browR")["part"] == "brow_r");
    // what no part gives comes from the head, and says so
    CHECK(landmark(r, "jaw")["source"] == "geometry");
    CHECK(landmark(r, "jaw")["confidence"] == "low");
    CHECK(r["confidence"] == "low");
    // the section is in the document and parses
    auto doc = parse_model_doc(parse_json(read_all(p.file(kFull)), kFull).value(), kFull);
    REQUIRE(doc.ok());
    REQUIRE(doc->face.has_value());
    CHECK(doc->face->find("eyeL") != nullptr);
}

TEST_CASE("model.face detect: a head part alone gives estimates from its front, symmetric about its centre plane") {
    AssetsProject p;
    write_all(p.file(kHeadOnly), model_text(false));
    const Json r = p.ok("model.face", {{"path", kHeadOnly}, {"detect", true}});
    CHECK(r["confidence"] == "low");
    // the head is 0.22 wide, 0.25 tall (y 1.645 to 1.895) and 0.22 deep (z -0.09 to 0.13)
    const Json& eyeL = landmark(r, "eyeL");
    const Json& eyeR = landmark(r, "eyeR");
    CHECK(eyeL["source"] == "geometry");
    CHECK(num(eyeL["at"][1]) == doctest::Approx(1.645 + 0.6 * 0.25).epsilon(0.01));
    CHECK(num(eyeL["at"][0]) == doctest::Approx(0.2 * 0.22).epsilon(0.02));
    CHECK(num(eyeR["at"][0]) == doctest::Approx(-num(eyeL["at"][0])).epsilon(0.001));
    CHECK(num(eyeL["at"][2]) == doctest::Approx(0.13).epsilon(0.05));  // on the front of the head
    CHECK(num(landmark(r, "mouth")["at"][1]) == doctest::Approx(1.645 + 0.3 * 0.25).epsilon(0.01));
    CHECK(std::fabs(num(landmark(r, "mouth")["at"][0])) < 1e-4);
    CHECK(num(landmark(r, "jaw")["at"][1]) == doctest::Approx(1.645 + 0.4 * 0.25).epsilon(0.01));
    CHECK(r.contains("notes"));
    // the same call again changes nothing
    CHECK(p.ok("model.face", {{"path", kHeadOnly}, {"detect", true}})["changed"] == false);
}

TEST_CASE("model.face detect: a model with no head and no face parts teaches") {
    AssetsProject p;
    write_all(p.file("assets/models/rock.model.json"),
              R"({"format":"factoria.model/1","nodes":[{"op":"box","part":"stone"}]})");
    const CommandResult r = p.call("model.face", {{"path", "assets/models/rock.model.json"}, {"detect", true}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find("head") != std::string::npos);
    CHECK(r.error.dump().find("set") != std::string::npos);
}

TEST_CASE("model.face: set merges and marks manual, detect keeps what is there, replace overwrites, remove drops") {
    AssetsProject p;
    write_all(p.file(kFull), model_text(true));
    p.ok("model.face", {{"path", kFull}, {"set", {{"mouth", {{"at", {0, 1.7, 0.12}}, {"radius", 0.05}}}}}});
    Json r = p.ok("model.face", {{"path", kFull}, {"detect", true}});
    CHECK(landmark(r, "mouth")["source"] == "manual");
    CHECK(num(landmark(r, "mouth")["radius"]) == doctest::Approx(0.05));
    CHECK(r["notes"].dump().find("mouth") != std::string::npos);
    CHECK(landmark(r, "eyeL")["source"] == "part");  // found by this detect
    r = p.ok("model.face", {{"path", kFull}, {"detect", true}, {"replace", true}});
    CHECK(landmark(r, "mouth")["source"] == "part");
    // a field merge, then a removal
    r = p.ok("model.face", {{"path", kFull}, {"set", {{"mouth", {{"radius", 0.04}}}}}});
    CHECK(num(landmark(r, "mouth")["radius"]) == doctest::Approx(0.04));
    CHECK(landmark(r, "mouth").contains("at"));
    r = p.ok("model.face", {{"path", kFull}, {"remove", {"nose", "mouth", "jaw"}}});
    bool hasMouth = false;
    for (const Json& l : r["landmarks"]) hasMouth = hasMouth || l["name"] == "mouth";
    CHECK_FALSE(hasMouth);
    // removing everything takes the section out
    r = p.ok("model.face", {{"path", kFull}, {"remove", {"eyeL", "eyeR", "browL", "browR"}}});
    CHECK(r["face"].is_null());
    CHECK(read_all(p.file(kFull)).find("\"face\"") == std::string::npos);
}

TEST_CASE("model.face: mistakes list their JSON pointer, teach, and write nothing") {
    AssetsProject p;
    write_all(p.file(kFull), model_text(true));
    const std::string before = read_all(p.file(kFull));
    auto expect_error = [&](const Json& args, const std::string& pointer, const std::string& needle) {
        const CommandResult r = p.call("model.face", args);
        REQUIRE_FALSE(r.ok);
        const std::string text = r.error.dump();
        CHECK_MESSAGE(text.find(pointer) != std::string::npos, text);
        CHECK_MESSAGE(text.find(needle) != std::string::npos, text);
        CHECK(read_all(p.file(kFull)) == before);
    };
    expect_error({{"path", kFull}, {"set", {{"eyeLeft", {{"at", {0, 1, 0}}, {"radius", 0.1}}}}}}, "/face/eyeLeft",
                 "eyeL");
    expect_error({{"path", kFull}, {"set", {{"mouth", {{"at", {0, 1, 0}}, {"radius", 0}}}}}}, "/face/mouth/radius",
                 "above 0");
    expect_error({{"path", kFull}, {"set", {{"mouth", {{"at", {0, 1}}, {"radius", 0.1}}}}}}, "/face/mouth/at",
                 "[x, y, z]");
    expect_error({{"path", kFull}, {"set", {{"mouth", {{"at", {0, 1, 0}}, {"radius", 0.1}, {"part", "lipz"}}}}}},
                 "/face/mouth/part", "part");
    expect_error({{"path", kFull}, {"set", {{"forward", {0, 0, 0}}}}}, "/face/forward", "zero");
    expect_error({{"path", kFull}, {"set", {{"up", {0, 0, 1}}}}}, "/face/up", "differ");
    expect_error({{"path", kFull}, {"remove", {"mouht"}}}, "/remove/0", "mouth");
    expect_error({{"path", kFull}, {"replace", true}}, "/replace", "detect");
    expect_error({{"path", "assets/models/nope.model.json"}, {"detect", true}}, "nope", "hero.model.json");

    // brows need both eyes
    write_all(p.file(kHeadOnly), model_text(false));
    const CommandResult brows =
        p.call("model.face", {{"path", kHeadOnly}, {"set", {{"browL", {{"at", {0.05, 1.8, 0.1}}, {"radius", 0.02}}}}}});
    REQUIRE_FALSE(brows.ok);
    CHECK(brows.error.dump().find("eyeL and eyeR") != std::string::npos);
}

TEST_CASE("model.info lists the face section, and model.edit keeps it") {
    AssetsProject p;
    write_all(p.file(kFull), model_text(true));
    p.ok("model.face", {{"path", kFull}, {"detect", true}});
    CHECK(p.ok("model.info", {{"path", kFull}}).contains("face"));
    p.ok("model.edit", {{"path", kFull}, {"op", "document"}, {"doc", "a hero"}});
    CHECK(p.ok("model.info", {{"path", kFull}}).contains("face"));
}

TEST_CASE("rig.create: a model with face landmarks gets jaw, eye_l and eye_r bones; without them nothing changes") {
    for (const char* tmpl : {"humanoid", "quadruped", "bird"}) {
        CAPTURE(tmpl);
        AssetsProject p;
        write_all(p.file(kFull), model_text(true));
        const Json plain = p.ok("rig.create", {{"path", kRig}, {"model", kFull}, {"template", tmpl}});
        CHECK(plain["boneCount"].get<int>() > 0);
        auto before = rig_evaluate_for_test(p, kRig);
        for (const RigBoneFit& b : before.fit.bones) CHECK(b.role != "jaw");
        CHECK(before.fit.find("eye_l") < 0);

        p.ok("model.face", {{"path", kFull}, {"detect", true}});
        p.ok("rig.fit", {{"path", kRig}});
        auto after = rig_evaluate_for_test(p, kRig);
        REQUIRE(after.fit.bones.size() == before.fit.bones.size() + 3);
        // the template's bones are where they were, in the same order; the face bones come after them
        for (std::size_t i = 0; i < before.fit.bones.size(); ++i) {
            CHECK(after.fit.bones[i].name == before.fit.bones[i].name);
            CHECK(after.fit.bones[i].head.x == before.fit.bones[i].head.x);
            CHECK(after.fit.bones[i].head.y == before.fit.bones[i].head.y);
            CHECK(after.fit.bones[i].head.z == before.fit.bones[i].head.z);
        }
        const int jaw = after.fit.find("jaw"), eyeL = after.fit.find("eye_l"), eyeR = after.fit.find("eye_r");
        REQUIRE(jaw >= 0);
        REQUIRE(eyeL >= 0);
        REQUIRE(eyeR >= 0);
        CHECK(after.fit.bones[std::size_t(jaw)].parent == "head");
        CHECK(after.fit.bones[std::size_t(eyeL)].role == "eye");
        CHECK(after.fit.bones[std::size_t(eyeL)].side == "l");
        CHECK(after.fit.bones[std::size_t(eyeL)].head.x > 0);
        CHECK(after.fit.bones[std::size_t(eyeR)].head.x < 0);
        // the weights: the eyes only move vertices within their radius, every vertex still sums to 1, and a leg vertex moves with no face bone
        p.ok("rig.bake", {{"force", true}});
        const RigEvaluation& e = after;
        REQUIRE(e.hasSkin);
        const RigWeights& w = e.skin.weights;
        const ModelFace& face = *e.model.face;
        std::size_t eyeVertices = 0, jawVertices = 0;
        const float mouthY = face.find("mouth")->at.y;
        for (std::size_t v = 0; v < e.mesh.vertex_count(); ++v) {
            const Vec3 pos{e.mesh.positions[v * 3], e.mesh.positions[v * 3 + 1], e.mesh.positions[v * 3 + 2]};
            float sum = 0;
            for (int k = 0; k < 4; ++k) {
                const std::uint16_t j = w.joints[v * 4 + k];
                const float wt = w.weights[v * 4 + k];
                sum += wt;
                if (wt <= 0) continue;
                if (j == eyeL) {
                    CHECK(length(pos - face.find("eyeL")->at) <= face.find("eyeL")->radius + 1e-5f);
                    ++eyeVertices;
                }
                if (j == eyeR) CHECK(length(pos - face.find("eyeR")->at) <= face.find("eyeR")->radius + 1e-5f);
                if (j == jaw) {
                    CHECK(length(pos - face.find("jaw")->at) <= face.find("jaw")->radius + 1e-5f);
                    CHECK(pos.y <= mouthY + 1e-4f);  // nothing above the mouth line follows the jaw
                    CHECK(pos.y >=
                          kHeadBottom -
                              1e-4f);  // and no vertex of the neck (the head's own box starts at 1.77 - 0.25 / 2)
                    ++jawVertices;
                }
            }
            CHECK(sum == doctest::Approx(1.0f).epsilon(1e-4));
            if (pos.y < 1.0f)
                for (int k = 0; k < 4; ++k)
                    if (w.weights[v * 4 + k] > 0) {
                        CHECK(w.joints[v * 4 + k] != jaw);
                        CHECK(w.joints[v * 4 + k] != eyeL);
                        CHECK(w.joints[v * 4 + k] != eyeR);
                    }
        }
        CHECK(eyeVertices > 0);
        CHECK(jawVertices > 0);
        // the eye part follows the eye bone fully
        for (std::size_t v = 0; v < e.mesh.vertex_count(); ++v) {
            const Vec3 pos{e.mesh.positions[v * 3], e.mesh.positions[v * 3 + 1], e.mesh.positions[v * 3 + 2]};
            if (length(pos - Vec3{0.05f, 1.8f, 0.13f}) < 0.03f) {
                CHECK(w.joints[v * 4] == eyeL);
                CHECK(w.weights[v * 4] > 0.99f);
            }
        }
    }
}

TEST_CASE("rig.create: with the face section removed again the rig and its weights are the ones it had before") {
    for (const char* tmpl : {"humanoid", "quadruped", "bird"}) {
        CAPTURE(tmpl);
        AssetsProject p;
        write_all(p.file(kFull), model_text(true));
        p.ok("rig.create", {{"path", kRig}, {"model", kFull}, {"template", tmpl}});
        const RigEvaluation plain = rig_evaluate_for_test(p, kRig);

        p.ok("model.face", {{"path", kFull}, {"detect", true}});
        const RigEvaluation withFace = rig_evaluate_for_test(p, kRig);
        const std::size_t template_bones = plain.fit.bones.size();
        REQUIRE(withFace.fit.bones.size() == template_bones + 3);
        // a vertex no face bone touches keeps its weights exactly
        const RigWeights& a = plain.skin.weights;
        const RigWeights& b = withFace.skin.weights;
        std::size_t same = 0;
        for (std::size_t v = 0; v < plain.mesh.vertex_count(); ++v) {
            bool touched = false;
            for (int k = 0; k < 4; ++k)
                touched = touched || (b.weights[v * 4 + k] > 0 && b.joints[v * 4 + k] >= template_bones);
            if (touched) continue;
            ++same;
            for (int k = 0; k < 4; ++k) {
                CHECK(a.joints[v * 4 + k] == b.joints[v * 4 + k]);
                CHECK(a.weights[v * 4 + k] == b.weights[v * 4 + k]);
            }
        }
        CHECK(same > 0);

        p.ok("model.face", {{"path", kFull}, {"remove", {"eyeL", "eyeR", "mouth", "jaw", "browL", "browR", "nose"}}});
        const RigEvaluation again = rig_evaluate_for_test(p, kRig);
        REQUIRE(again.fit.bones.size() == template_bones);
        REQUIRE(again.skin.weights.joints == a.joints);
        CHECK(again.skin.weights.weights == a.weights);
    }
}

TEST_CASE("model.face: a model with a baked .glb is baked again, and stale only with bake false") {
    AssetsProject p;
    write_all(p.file(kFull), model_text(true));
    p.ok("model.bake", {{"path", kFull}});
    REQUIRE(model_bake_status(p.dir, kFull).state == ModelBakeState::Fresh);
    const Json r = p.ok("model.face", {{"path", kFull}, {"detect", true}});
    CHECK(r["bake"]["state"] == "baked");
    CHECK(model_bake_status(p.dir, kFull).state == ModelBakeState::Fresh);
    const Json r2 =
        p.ok("model.face",
             {{"path", kFull}, {"set", {{"nose", {{"at", {0, 1.76, 0.14}}, {"radius", 0.02}}}}}, {"bake", false}});
    CHECK(r2["bake"]["state"] == "stale");
    CHECK(model_bake_status(p.dir, kFull).state == ModelBakeState::Stale);
    CHECK(r2["nextSteps"].dump().find("model.bake") != std::string::npos);
    // no .glb yet: none is made
    write_all(p.file("assets/models/other.model.json"), model_text(true));
    const Json r3 = p.ok("model.face", {{"path", "assets/models/other.model.json"}, {"detect", true}});
    CHECK(r3["bake"]["state"] == "missing");
}

TEST_CASE("rig: a landmark whose part is gone from the model warns, naming the landmark and the part") {
    AssetsProject p;
    write_all(p.file(kFull), model_text(true));
    p.ok("rig.create", {{"path", kRig}, {"model", kFull}, {"template", "humanoid"}});
    p.ok("model.face", {{"path", kFull}, {"detect", true}});
    Json doc = parse_json(read_all(p.file(kFull)), kFull).value();
    for (Json& n : doc["nodes"])
        if (n.contains("part") && n["part"] == "eye_l")
            n["part"] = "eyeball_l";  // a rename the face section does not know about
    write_all(p.file(kFull), doc.dump(2));
    const RigEvaluation e = rig_evaluate_for_test(p, kRig);
    bool warned = false;
    for (const std::string& w : e.warnings)
        warned = warned || (w.find("/face/eyeL/part") != std::string::npos && w.find("eye_l") != std::string::npos);
    CHECK_MESSAGE(warned, "no warning about the lost part");
}
