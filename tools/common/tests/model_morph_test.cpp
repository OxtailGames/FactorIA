// The `morphs` section of a model document and model.morph.add / list / remove (docs/MODELING.md, "Morph targets"): every source kind,
// the bake into the .glb, a model of several parts, the teaching errors and the check.
#include <doctest.h>

#include <cmath>
#include <filesystem>

#include "asset_test_helpers.h"
#include "fa/scene/gltf_mesh.h"
#include "fa/scene/model_doc.h"
#include "fa/tooling/model_bake.h"
#include "fa/tooling/model_morph.h"

using namespace fa;
using namespace fa::testing;

namespace {

const char* kDoc = "assets/models/blob.model.json";
const char* kGlb = "assets/models/blob.glb";

// a box with enough rows to bend, a knob for its width and one for its rows (which changes the vertex count)
const char* kBase = R"({"format":"factoria.model/1",
  "knobs":{"width":{"default":1,"min":0.2,"max":4,"doc":"Width in metres."},
           "rows":{"default":6,"min":1,"max":32,"step":1,"doc":"Rows of vertices."}},
  "nodes":[{"op":"box","size":[{"$knob":"width"},2,1],"segments":[1,{"$knob":"rows"},1],"part":"body"}]})";

// two parts with two materials
const char* kTwoParts = R"({"format":"factoria.model/1",
  "knobs":{"width":{"default":1,"min":0.2,"max":4,"doc":"Width in metres."}},
  "materials":{"red":{"color":[1,0,0,1]},"blue":{"color":[0,0,1,1]}},
  "nodes":[{"op":"box","size":[{"$knob":"width"},1,1],"position":[0,0.5,0],"part":"a","material":"red"},
           {"op":"box","size":[0.5,0.5,0.5],"position":[0,1.3,0],"part":"b","material":"blue"}]})";

void put(const AssetsProject& p, const char* rel, const char* text) { write_all(p.file(rel), text); }

GltfMesh read_glb(const AssetsProject& p, const char* rel) {
    auto g = read_gltf_mesh(p.file(rel).string());
    REQUIRE_MESSAGE(g.ok(), (g.ok() ? std::string() : g.error().to_string()));
    return std::move(*g);
}

float max_abs(const std::vector<float>& v) {
    float m = 0;
    for (float x : v) m = std::max(m, std::fabs(x));
    return m;
}

std::string error_text(const CommandResult& r) { return r.error.dump(); }

// A smooth body that is unwrapped. Where an unwrap cuts depends on the shape, so a source unwrapped on its own ends with
// other vertices than the model.
const char* kBody = R"({"format":"factoria.model/1",
  "knobs":{"height":{"default":1.4,"min":0.6,"max":4,"doc":"Height in metres."}},
  "uv":{"method":"unwrap"},
  "nodes":[{"op":"capsule","radius":0.3,"height":{"$knob":"height"},"segments":32,"part":"body"}]})";

// The mesh of a document before its `uv` section cuts it (and before its vertex colours, which may split vertices too).
MeshData uncut(Json doc, const ModelKnobValues& knobs = {}) {
    doc.erase("uv");
    doc.erase("vertexColors");
    doc.erase("morphs");
    auto parsed = parse_model_doc(doc, kDoc, nullptr, knobs.empty() ? nullptr : &knobs);
    REQUIRE(parsed.ok());
    auto built = evaluate_model(*parsed);
    REQUIRE(built.ok());
    return built->data;
}

float distance3(const std::vector<float>& a, std::size_t i, const std::vector<float>& b, std::size_t j) {
    float d = 0;
    for (std::size_t k = 0; k < 3; ++k) d = std::max(d, std::fabs(a[i * 3 + k] - b[j * 3 + k]));
    return d;
}

// Every vertex of the baked .glb, with its morph target at full weight, is where (and faces where) the source puts the
// vertex of the uncut mesh that it copies.
void check_follows(const GltfMesh& g, std::size_t target, const MeshData& base, const MeshData& source) {
    REQUIRE(base.vertex_count() == source.vertex_count());
    REQUIRE(target < g.targets.targets.size());
    const MeshMorphTarget& t = g.targets.targets[target];
    REQUIRE(t.positions.size() == g.data.positions.size());
    std::vector<float> positions = g.data.positions, normals = g.data.normals;
    for (std::size_t i = 0; i < positions.size(); ++i) {
        positions[i] += t.positions[i];
        if (!t.normals.empty()) normals[i] += t.normals[i];
    }
    std::size_t astray = 0;
    for (std::size_t j = 0; j < g.data.vertex_count(); ++j) {
        bool found = false;
        for (std::size_t v = 0; v < base.vertex_count() && !found; ++v)
            found = distance3(g.data.positions, j, base.positions, v) < 1e-5f &&
                    distance3(g.data.normals, j, base.normals, v) < 1e-3f &&
                    distance3(positions, j, source.positions, v) < 1e-4f &&
                    distance3(normals, j, source.normals, v) < 2e-3f;
        if (!found) ++astray;
    }
    CHECK(astray == 0);
}

}  // namespace

TEST_CASE("model.morph.add: a knobs source becomes a target of the baked .glb") {
    AssetsProject p;
    put(p, kDoc, kBase);
    p.ok("model.bake", {{"path", kDoc}});
    const Json r = p.ok("model.morph.add", {{"path", kDoc}, {"name", "wide"}, {"from", {{"knobs", {{"width", 2}}}}}});
    CHECK(r["morph"]["name"] == "wide");
    CHECK(r["morph"]["source"] == "knobs");
    CHECK(r["morph"]["maxDisplacement"].get<double>() == doctest::Approx(0.5).epsilon(0.001));  // x from +-0.5 to +-1
    CHECK(r["morph"]["movedVertices"].get<int>() > 0);
    CHECK(r["bake"]["state"] == "baked");
    CHECK(model_bake_status(p.dir, kDoc).state == ModelBakeState::Fresh);
    const GltfMesh g = read_glb(p, kGlb);
    REQUIRE(g.targets.targets.size() == 1);
    CHECK(g.targets.targets[0].name == "wide");
    CHECK(max_abs(g.targets.targets[0].positions) == doctest::Approx(0.5).epsilon(0.001));
    // a weight the model shows by itself
    p.ok("model.morph.add",
         {{"path", kDoc}, {"name", "wider"}, {"from", {{"knobs", {{"width", 3}}}}}, {"defaultWeight", 0.25}});
    const GltfMesh g2 = read_glb(p, kGlb);
    REQUIRE(g2.targets.targets.size() == 2);
    CHECK(g2.targets.targets[1].defaultWeight == doctest::Approx(0.25f));
    // the document says the same thing
    const Json info = p.ok("model.info", {{"path", kDoc}});
    CHECK(info["morphs"].size() == 2);
}

TEST_CASE("model.morph.add: a document copy and a glTF file are sources too") {
    AssetsProject p;
    put(p, kDoc, kBase);
    put(p, "assets/models/tall.model.json",
        R"({"format":"factoria.model/1","nodes":[{"op":"box","size":[1,3,1],"segments":[1,6,1],"part":"body"}]})");
    const Json a = p.ok("model.morph.add",
                        {{"path", kDoc}, {"name", "tall"}, {"from", {{"doc", "assets/models/tall.model.json"}}}});
    CHECK(a["morph"]["maxDisplacement"].get<double>() == doctest::Approx(0.5).epsilon(0.001));
    p.ok("model.bake", {{"path", "assets/models/tall.model.json"}});
    const Json b =
        p.ok("model.morph.add", {{"path", kDoc}, {"name", "tall_glb"}, {"from", {{"mesh", "assets/models/tall.glb"}}}});
    CHECK(b["morph"]["maxDisplacement"].get<double>() == doctest::Approx(0.5).epsilon(0.001));
    p.ok("model.bake", {{"path", kDoc}});
    const GltfMesh g = read_glb(p, kGlb);
    REQUIRE(g.targets.targets.size() == 2);
    // both sources made the same shape
    CHECK(g.targets.targets[0].positions == g.targets.targets[1].positions);
    // the sources are inputs of the recipe: changing the other document makes the .glb stale
    const Json recipe = p.manifest()["assets"][kGlb]["provenance"]["recipe"];
    CHECK(recipe["inputs"].dump().find("tall.model.json") != std::string::npos);
    CHECK(recipe["inputs"].dump().find("tall.glb") != std::string::npos);
}

TEST_CASE("model.morph.add: ops that move vertices work, ops that subdivide say which one breaks the topology") {
    AssetsProject p;
    put(p, kDoc, kBase);
    const Json r =
        p.ok("model.morph.add",
             {{"path", kDoc}, {"name", "bent"}, {"from", {{"ops", Json::array({{{"op", "bend"}, {"angle", 40}}})}}}});
    CHECK(r["morph"]["movedVertices"].get<int>() > 0);
    const std::string before = read_all(p.file(kDoc));
    const CommandResult bad =
        p.call("model.morph.add",
               {{"path", kDoc},
                {"name", "smooth"},
                {"from", {{"ops", Json::array({{{"op", "bend"}, {"angle", 40}}, {{"op", "subdivide"}}})}}}});
    REQUIRE_FALSE(bad.ok);
    const std::string text = error_text(bad);
    CHECK(text.find("vertices") != std::string::npos);
    CHECK(text.find("subdivide") != std::string::npos);
    CHECK(text.find("/morphs/1/from/ops") != std::string::npos);
    CHECK(read_all(p.file(kDoc)) == before);  // nothing was written
}

TEST_CASE("model.morph.add: a model of several parts keeps one delta per evaluated vertex") {
    AssetsProject p;
    put(p, kDoc, kTwoParts);
    p.ok("model.morph.add", {{"path", kDoc}, {"name", "wide"}, {"from", {{"knobs", {{"width", 2}}}}}});
    auto parsed = parse_model_doc(parse_json(read_all(p.file(kDoc)), kDoc).value(), kDoc);
    REQUIRE(parsed.ok());
    auto built = evaluate_model(*parsed);
    REQUIRE(built.ok());
    auto eval = evaluate_model_morphs(p.dir, kDoc, *parsed, *built);
    REQUIRE_MESSAGE(eval.ok(), (eval.ok() ? std::string() : eval.error().to_string()));
    REQUIRE(eval->morphs.targets.size() == 1);
    CHECK(eval->morphs.targets[0].positions.size() == built->data.vertex_count() * 3);
    CHECK(eval->info[0].movedVertices < built->data.vertex_count());  // the small part does not move
    CHECK(eval->info[0].movedVertices > 0);
    p.ok("model.bake", {{"path", kDoc}});
    const GltfMesh g = read_glb(p, kGlb);
    REQUIRE(g.targets.targets.size() == 1);
    CHECK(max_abs(g.targets.targets[0].positions) == doctest::Approx(0.5).epsilon(0.001));
    CHECK(g.data.submeshes.size() == 2);
}

TEST_CASE("model.morph.add: a document with gameReady merge cannot carry morphs: rejected before writing, and why") {
    AssetsProject p;
    put(p, kDoc, kTwoParts);
    p.ok("model.edit", {{"path", kDoc}, {"op", "document"}, {"doc", "x"}});
    Json doc = parse_json(read_all(p.file(kDoc)), kDoc).value();
    doc["gameReady"] = {{"merge", true}};
    write_all(p.file(kDoc), doc.dump());
    const std::string before = read_all(p.file(kDoc));
    const CommandResult r =
        p.call("model.morph.add", {{"path", kDoc}, {"name", "wide"}, {"from", {{"knobs", {{"width", 2}}}}}});
    REQUIRE_FALSE(r.ok);
    CHECK(error_text(r).find("merge") != std::string::npos);
    CHECK(error_text(r).find("model.morph.remove") != std::string::npos);
    CHECK(read_all(p.file(kDoc)) == before);  // nothing was written
}

TEST_CASE("model.morph.add: the teaching errors write nothing") {
    AssetsProject p;
    put(p, kDoc, kBase);
    p.ok("model.morph.add", {{"path", kDoc}, {"name", "wide"}, {"from", {{"knobs", {{"width", 2}}}}}});
    const std::string before = read_all(p.file(kDoc));
    auto fails = [&](const Json& args, const char* what) {
        const CommandResult r = p.call("model.morph.add", args);
        CHECK_MESSAGE(!r.ok, what);
        CHECK(read_all(p.file(kDoc)) == before);
        return error_text(r);
    };
    CHECK(fails({{"path", kDoc}, {"name", "wide"}, {"from", {{"knobs", {{"width", 3}}}}}}, "duplicate")
              .find("already has a morph") != std::string::npos);
    const std::string unknownKnob =
        fails({{"path", kDoc}, {"name", "x"}, {"from", {{"knobs", {{"widht", 3}}}}}}, "unknown knob");
    CHECK(unknownKnob.find("width") != std::string::npos);
    CHECK(unknownKnob.find("/morphs/1/from/knobs/widht") != std::string::npos);
    const std::string topo = fails({{"path", kDoc}, {"name", "x"}, {"from", {{"knobs", {{"rows", 3}}}}}}, "topology");
    CHECK(topo.find("vertices") != std::string::npos);
    CHECK(topo.find("/morphs/1/from/knobs") != std::string::npos);
    CHECK(fails({{"path", kDoc}, {"name", "x"}, {"from", {{"doc", kDoc}}}}, "cycle").find("same document") !=
          std::string::npos);
    CHECK(fails({{"path", kDoc}, {"name", "x"}, {"from", {{"doc", "../outside.model.json"}}}}, "outside")
              .find("project") != std::string::npos);
    CHECK(fails({{"path", kDoc}, {"name", "x"}, {"from", {{"mesh", "assets/models/missing.glb"}}}}, "missing file")
              .find("missing.glb") != std::string::npos);
    CHECK(fails({{"path", kDoc}, {"name", "x"}, {"from", {{"knobs", {{"width", 2}}}, {"doc", "a.model.json"}}}},
                "two sources")
              .find("one source") != std::string::npos);
    CHECK(fails({{"path", kDoc}, {"name", "x"}, {"from", {{"knob", {{"width", 2}}}}}}, "typo").find("knobs") !=
          std::string::npos);
    CHECK(fails({{"path", kDoc}, {"name", "x"}, {"from", {{"knobs", {{"width", 1}}}}}}, "same shape")
              .find("same shape") != std::string::npos);
    CHECK(fails({{"path", kDoc}, {"name", "x"}, {"from", {{"generator", "nope"}}}}, "generator").find("no generator") !=
          std::string::npos);
}

TEST_CASE("model.morph.list and remove: sources, moved vertices, preset budgets, removed targets") {
    AssetsProject p;
    put(p, kDoc, kBase);
    p.ok("model.bake", {{"path", kDoc}});
    for (int i = 1; i <= 5; ++i)
        p.ok("model.morph.add",
             {{"path", kDoc}, {"name", "w" + std::to_string(i)}, {"from", {{"knobs", {{"width", 1 + 0.5 * i}}}}}});
    const Json l = p.ok("model.morph.list", {{"path", kDoc}});
    CHECK(l["count"] == 5);
    CHECK(l["evaluates"] == true);
    CHECK(l["morphs"][0]["source"] == "knobs");
    CHECK(l["morphs"][4]["maxDisplacement"].get<double>() == doctest::Approx(1.25).epsilon(0.001));
    bool lowFits = true, highFits = false;
    for (const Json& b : l["budgets"]) {
        if (b["preset"] == "low") lowFits = b["fits"].get<bool>();
        if (b["preset"] == "ultra") highFits = b["fits"].get<bool>();
    }
    CHECK_FALSE(lowFits);  // 5 targets, low keeps 4
    CHECK(highFits);

    const CommandResult bad = p.call("model.morph.remove", {{"path", kDoc}, {"names", Json::array({"w9"})}});
    REQUIRE_FALSE(bad.ok);
    CHECK(error_text(bad).find("w1") != std::string::npos);
    const Json r = p.ok("model.morph.remove", {{"path", kDoc}, {"names", Json::array({"w1", "w2", "w3", "w4"})}});
    CHECK(r["targets"] == 1);
    CHECK(r["bake"]["state"] == "baked");
    CHECK(read_glb(p, kGlb).targets.targets.size() == 1);
    p.ok("model.morph.remove", {{"path", kDoc}, {"names", Json::array({"w5"})}});
    CHECK(read_glb(p, kGlb).targets.targets.empty());
    CHECK_FALSE(parse_json(read_all(p.file(kDoc)), kDoc).value().contains("morphs"));
    CHECK(p.ok("model.morph.list", {{"path", kDoc}})["count"] == 0);
}

TEST_CASE("model.morph.add: bake false leaves the .glb stale, and regenerate makes the same targets again") {
    AssetsProject p;
    put(p, kDoc, kBase);
    put(p, "assets/models/tall.model.json",
        R"({"format":"factoria.model/1","nodes":[{"op":"box","size":[1,3,1],"segments":[1,6,1],"part":"body"}]})");
    p.ok("model.bake", {{"path", kDoc}});
    const Json r =
        p.ok("model.morph.add",
             {{"path", kDoc}, {"name", "tall"}, {"from", {{"doc", "assets/models/tall.model.json"}}}, {"bake", false}});
    CHECK(r["bake"]["state"] == "stale");
    CHECK(r["nextSteps"].dump().find("model.bake") != std::string::npos);
    CHECK(p.ok("assets.regenerate", {{"stale", true}})["count"] == 1);
    const GltfMesh first = read_glb(p, kGlb);
    REQUIRE(first.targets.targets.size() == 1);
    // the other document changes: the .glb is stale because it is an input, and regenerate follows it
    put(p, "assets/models/tall.model.json",
        R"({"format":"factoria.model/1","nodes":[{"op":"box","size":[1,4,1],"segments":[1,6,1],"part":"body"}]})");
    CHECK(model_bake_status(p.dir, kDoc).state == ModelBakeState::Stale);
    CHECK(p.ok("assets.regenerate", {{"stale", true}})["count"] == 1);
    const GltfMesh second = read_glb(p, kGlb);
    REQUIRE(second.targets.targets.size() == 1);
    CHECK(max_abs(second.targets.targets[0].positions) == doctest::Approx(1.0).epsilon(0.001));
    CHECK(p.ok("assets.regenerate", {{"stale", true}})["count"] == 0);
}

TEST_CASE("rig.bake: the skinned .glb carries the morph targets of the model") {
    AssetsProject p;
    put(p, kDoc, R"({"format":"factoria.model/1",
      "knobs":{"width":{"default":0.4,"min":0.1,"max":2,"doc":"Torso width."}},
      "nodes":[{"op":"box","size":[0.36,0.2,0.2],"position":[0,0.95,0],"part":"pelvis"},
               {"op":"box","size":[{"$knob":"width"},0.5,0.22],"position":[0,1.3,0],"part":"torso"},
               {"op":"box","size":[0.1,0.1,0.1],"position":[0,1.6,0],"part":"neck"},
               {"op":"box","size":[0.22,0.25,0.22],"position":[0,1.77,0.02],"part":"head"},
               {"op":"box","size":[0.7,0.1,0.1],"position":[0.55,1.5,0],"part":"arm_l"},
               {"op":"box","size":[0.7,0.1,0.1],"position":[-0.55,1.5,0],"part":"arm_r"},
               {"op":"box","size":[0.14,0.9,0.14],"position":[0.11,0.45,0],"part":"leg_l"},
               {"op":"box","size":[0.14,0.9,0.14],"position":[-0.11,0.45,0],"part":"leg_r"}]})");
    p.ok("model.morph.add", {{"path", kDoc}, {"name", "broad"}, {"from", {{"knobs", {{"width", 0.8}}}}}});
    p.ok("rig.create", {{"path", "assets/models/blob.rig.json"}, {"model", kDoc}, {"template", "humanoid"}});
    p.ok("rig.bake", {{"path", "assets/models/blob.rig.json"}});
    const GltfMesh g = read_glb(p, "assets/models/blob.rig.glb");
    REQUIRE(g.targets.targets.size() == 1);
    CHECK(g.targets.targets[0].name == "broad");
    CHECK(max_abs(g.targets.targets[0].positions) == doctest::Approx(0.2).epsilon(0.001));
}

TEST_CASE("model.check: a morph that no longer evaluates is an error; generators come from a registry") {
    AssetsProject p;
    put(p, kDoc, R"({"format":"factoria.model/1",
      "morphs":[{"name":"soft","from":{"ops":[{"op":"subdivide"}]}}],
      "nodes":[{"op":"box","size":[1,2,1],"segments":[1,4,1],"part":"body"}]})");
    const Json c = p.ok("model.check", {{"path", kDoc}});
    CHECK(c["ok"] == false);
    CHECK(c["findings"][0]["code"] == "morph_invalid");
    CHECK(p.ok("model.check", {{"path", kDoc}, {"ignore", Json::array({"morph_invalid"})}})["errors"] == 0);
    CHECK(p.ok("model.morph.list", {{"path", kDoc}})["evaluates"] == false);
    CHECK_FALSE(p.call("model.bake", {{"path", kDoc}}).ok);

    // a generator registered for this test: no name registered before it
    register_model_morph_generator("test_lift", [](const ModelMorphGeneratorInput& in) -> Result<MeshMorphTarget> {
        MeshMorphTarget t;
        t.positions.assign(in.base.data.vertex_count() * 3, 0.0f);
        for (std::size_t v = 0; v < in.base.data.vertex_count(); ++v) t.positions[v * 3 + 1] = 0.1f;
        return t;
    });
    put(p, kDoc, R"({"format":"factoria.model/1",
      "morphs":[{"name":"lift","from":{"generator":"test_lift"}}],
      "nodes":[{"op":"box","size":[1,2,1],"part":"body"}]})");
    const Json l = p.ok("model.morph.list", {{"path", kDoc}});
    CHECK(l["evaluates"] == true);
    CHECK(l["morphs"][0]["maxDisplacement"].get<double>() == doctest::Approx(0.1).epsilon(0.001));
    put(p, kDoc, R"({"format":"factoria.model/1",
      "morphs":[{"name":"lift","from":{"generator":"test_lfit"}}],
      "nodes":[{"op":"box","size":[1,2,1],"part":"body"}]})");
    const Json bad = p.ok("model.morph.list", {{"path", kDoc}});
    CHECK(bad["error"]["hint"].get<std::string>().find("test_lift") != std::string::npos);
}

TEST_CASE("morphs section: a model.edit keeps it, and parse errors point into /morphs") {
    AssetsProject p;
    put(p, kDoc, kBase);
    p.ok("model.morph.add", {{"path", kDoc}, {"name", "wide"}, {"from", {{"knobs", {{"width", 2}}}}}});
    p.ok("model.edit", {{"path", kDoc}, {"op", "document"}, {"doc", "a blob"}});
    CHECK(parse_json(read_all(p.file(kDoc)), kDoc).value()["morphs"].size() == 1);

    auto issues_of = [](const char* morphs) {
        Json j = parse_json(kBase, "x").value();
        j["morphs"] = parse_json(morphs, "m").value();
        std::vector<ModelIssue> issues;
        auto d = parse_model_doc(j, "x.model.json", &issues);
        CHECK_FALSE(d.ok());
        return issues;
    };
    CHECK(issues_of(R"([{"name":"a","from":{"knobs":{"width":2}}},{"name":"a","from":{"knobs":{"width":3}}}])")[0]
              .pointer == "/morphs/1/name");
    CHECK(issues_of(R"([{"name":"a"}])")[0].pointer == "/morphs/0/from");
    CHECK(issues_of(R"([{"name":"a","from":{"doc":"/etc/x.model.json"}}])")[0].pointer == "/morphs/0/from/doc");
    CHECK(issues_of(R"([{"name":"a","from":{"mesh":"assets/x.png"}}])")[0].pointer == "/morphs/0/from/mesh");
    CHECK(issues_of(R"([{"name":"a","from":{"knobs":{"width":2}},"defaultWeight":2}])")[0].pointer ==
          "/morphs/0/defaultWeight");
    CHECK(issues_of(R"([{"name":"a","frm":{}}])")[0].message.find("frm") != std::string::npos);
}

TEST_CASE(
    "model.morph.add: an op of `ops` with its own children is refused, and model.edit says when it breaks a morph") {
    AssetsProject p;
    put(p, kDoc, kBase);
    const CommandResult kids =
        p.call("model.morph.add",
               {{"path", kDoc},
                {"name", "bent"},
                {"from", {{"ops", Json::array({{{"op", "bend"}, {"angle", 40}, {"children", Json::array()}}})}}}});
    REQUIRE_FALSE(kids.ok);
    CHECK(error_text(kids).find("children") != std::string::npos);

    p.ok("model.morph.add", {{"path", kDoc}, {"name", "wide"}, {"from", {{"knobs", {{"width", 2}}}}}});
    // the body no longer reads the knob: the morph moves nothing, and a bake is not asked for, so the edit must say it
    const Json r = p.ok("model.edit", {{"path", kDoc},
                                       {"op", "set"},
                                       {"target", "/nodes/0"},
                                       {"values", {{"size", Json::array({1, 2, 1})}}},
                                       {"bake", false}});
    REQUIRE(r.contains("warnings"));
    CHECK(r["warnings"][0].get<std::string>().find("morph") != std::string::npos);
}

TEST_CASE("model.morph: the sources of a morph take the uvs of the model, whatever its method and the source") {
    for (const char* method : {"unwrap", "hidden", "box"}) {
        CAPTURE(method);
        AssetsProject p;
        Json body = parse_json(kBody, kDoc).value();
        body["uv"]["method"] = method;
        if (std::string(method) == "hidden") body["vertexColors"] = {{"color", {1, 0, 0, 1}}, {"flat", true}};
        write_all(p.file(kDoc), body.dump());
        // other documents as sources: one with its own uv section (baked by itself first) and one without
        const char* kTall = "assets/models/tall.model.json";
        const char* kPlain = "assets/models/plain.model.json";
        Json tall = body;
        tall["knobs"]["height"]["default"] = 2.6;
        write_all(p.file(kTall), tall.dump());
        p.ok("model.bake", {{"path", kTall}});
        const std::string tallGlb = read_all(p.file("assets/models/tall.glb"));
        Json plain = tall;
        plain.erase("uv");
        write_all(p.file(kPlain), plain.dump());

        auto add = [&p](const char* name, const Json& from) {
            const CommandResult r = p.call("model.morph.add", {{"path", kDoc}, {"name", name}, {"from", from}});
            REQUIRE_MESSAGE(r.ok, error_text(r));
        };
        add("bent", {{"ops", Json::array({{{"op", "bend"}, {"angle", 60}}})}});
        add("tall", {{"knobs", {{"height", 2.6}}}});
        add("copy", {{"doc", kTall}});
        add("plain", {{"doc", kPlain}});
        p.ok("model.bake", {{"path", kDoc}});

        const GltfMesh g = read_glb(p, kGlb);
        REQUIRE(g.targets.targets.size() == 4);
        const MeshData base = uncut(body);
        CHECK(g.data.vertex_count() > base.vertex_count());  // the model is cut
        Json bent = body;
        bent["nodes"] = Json::array({{{"op", "bend"}, {"angle", 60}, {"children", body["nodes"]}}});
        check_follows(g, 0, base, uncut(bent));
        const MeshData grown = uncut(body, {{"height", 2.6}});
        for (std::size_t target = 1; target < 4; ++target) check_follows(g, target, base, grown);
        CHECK_FALSE(g.targets.targets[0].normals.empty());  // a source whose normals differ keeps its own

        // what was evaluated as a source of a morph is not what the document alone evaluates to
        p.ok("model.bake", {{"path", kTall}});
        CHECK(without_source(read_all(p.file("assets/models/tall.glb")), "tall.glb") ==
              without_source(tallGlb, "tall.glb"));
    }
}

TEST_CASE("model.morph: a source with other parts or vertex colours is refused, and the hint names them") {
    AssetsProject p;
    Json body = parse_json(kBody, kDoc).value();
    body["uv"]["method"] = "box";
    body["vertexColors"] = {{"color", {1, 0, 0, 1}}, {"flat", true}};
    write_all(p.file(kDoc), body.dump());
    const char* kOther = "assets/models/other.model.json";
    const auto refused = [&](const Json& other) {
        write_all(p.file(kOther), other.dump());
        const CommandResult r =
            p.call("model.morph.add", {{"path", kDoc}, {"name", "other"}, {"from", {{"doc", kOther}}}});
        REQUIRE_FALSE(r.ok);
        return error_text(r);
    };
    Json plain = body;
    plain.erase("vertexColors");
    const std::string colours = refused(plain);
    CHECK_MESSAGE(colours.find("give the source the `vertexColors` of the model") != std::string::npos, colours);

    // the same two boxes, the parts the other way round: same vertices, other triangles per part
    const auto boxes = [&body](const char* a, const char* b) {
        Json d = body;
        d.erase("vertexColors");
        d["nodes"] =
            Json::array({{{"op", "box"}, {"part", a}}, {{"op", "box"}, {"part", b}}, {{"op", "box"}, {"part", a}}});
        return d;
    };
    write_all(p.file(kDoc), boxes("a", "b").dump());
    Json grouped = boxes("a", "b");
    grouped["nodes"][2]["part"] = "b";
    const std::string parts = refused(grouped);
    CHECK_MESSAGE(parts.find("belong to other parts") != std::string::npos, parts);
}

TEST_CASE("model.morph: with an unwrap, a source that changes the vertex count still fails and names the op") {
    AssetsProject p;
    put(p, kDoc, kBody);
    const Json bend = {{"op", "bend"}, {"angle", 60}};
    const std::string before = read_all(p.file(kDoc));
    const CommandResult bad =
        p.call("model.morph.add",
               {{"path", kDoc}, {"name", "smooth"}, {"from", {{"ops", Json::array({bend, {{"op", "subdivide"}}})}}}});
    REQUIRE_FALSE(bad.ok);
    const std::string text = error_text(bad);
    // the two counts are of the meshes before the unwrap
    const Json body = parse_json(kBody, kDoc).value();
    Json smooth = body;
    smooth["nodes"] =
        Json::array({{{"op", "subdivide"},
                      {"children", Json::array({{{"op", "bend"}, {"angle", 60}, {"children", body["nodes"]}}})}}});
    const std::string counts = "the source has " + std::to_string(uncut(smooth).vertex_count()) +
                               " vertices and the model " + std::to_string(uncut(body).vertex_count());
    CHECK_MESSAGE(text.find(counts) != std::string::npos, text);
    CHECK(text.find("Operation 1 (subdivide)") != std::string::npos);
    CHECK(text.find("/morphs/0/from/ops") != std::string::npos);
    CHECK(read_all(p.file(kDoc)) == before);  // nothing was written
}
