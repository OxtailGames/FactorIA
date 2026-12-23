// assets.optimize_skin, the `skin` setting of assets.import and the skin budgets a project sets (docs/assets/ASSETS_SKIN.md). The
// budgets themselves are tested in fa_scene (engine/scene/tests/test_gltf_validate.cpp).
#include <doctest.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <cstring>
#include <map>

#include "asset_test_helpers.h"
#include "fa/scene/skeleton.h"
#include "fa/tooling/validate.h"

using namespace fa;
using namespace fa::testing;

namespace {

struct Bin {
    std::vector<std::uint8_t> bytes;
    Json views = Json::array(), accessors = Json::array();

    int add(const void* data, std::size_t size, int componentType, const char* type, std::size_t count) {
        const std::size_t offset = bytes.size();
        bytes.resize(offset + size);
        std::memcpy(bytes.data() + offset, data, size);
        while (bytes.size() % 4) bytes.push_back(0);
        views.push_back(Json::object({{"buffer", 0}, {"byteOffset", offset}, {"byteLength", size}}));
        accessors.push_back(Json::object(
            {{"bufferView", views.size() - 1}, {"componentType", componentType}, {"count", count}, {"type", type}}));
        return int(accessors.size() - 1);
    }
};

// The joints of the hand-made skin, by skin index: root - spine - arm - tip, and four leaves under the root. The mesh
// follows root, spine and arm; with `eight` the last vertex also follows tip and, through the second set, spare.
const char* const kJoints[] = {"root", "spine", "arm", "tip", "spare", "grip", "tail", "lamp"};

// A skinned triangle. Vertex 0: spine. Vertex 1: arm. Vertex 2: spine 0.5, arm 0.3, root 0.2; with `eight` five
// joints (root 0.1, tip 0.05, spare 0.05).
Json skin_document(Bin& bin, bool eight) {
    const float positions[9] = {0, 0, 0, 1, 0, 0, 0, 1, 0};
    const std::uint16_t joints0[12] = {1, 0, 0, 0, 2, 0, 0, 0, 1, 2, 0, 3};
    const float weights0[12] = {1, 0, 0, 0, 1, 0, 0, 0, 0.5f, 0.3f, eight ? 0.1f : 0.2f, eight ? 0.05f : 0.0f};
    const std::uint16_t joints1[12] = {0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0};
    const float weights1[12] = {0, 0, 0, 0, 0, 0, 0, 0, 0.05f, 0, 0, 0};
    const std::uint16_t indices[3] = {0, 1, 2};

    Json attributes = Json::object();
    attributes["POSITION"] = bin.add(positions, sizeof(positions), 5126, "VEC3", 3);
    bin.accessors[0]["min"] = Json::array({0, 0, 0});
    bin.accessors[0]["max"] = Json::array({1, 1, 0});
    attributes["JOINTS_0"] = bin.add(joints0, sizeof(joints0), 5123, "VEC4", 3);
    attributes["WEIGHTS_0"] = bin.add(weights0, sizeof(weights0), 5126, "VEC4", 3);
    if (eight) {
        attributes["JOINTS_1"] = bin.add(joints1, sizeof(joints1), 5123, "VEC4", 3);
        attributes["WEIGHTS_1"] = bin.add(weights1, sizeof(weights1), 5126, "VEC4", 3);
    }
    const int idx = bin.add(indices, sizeof(indices), 5123, "SCALAR", 3);

    std::vector<float> ibm;
    for (int i = 0; i < 8; ++i) {
        const float m[16] = {1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, -float(i), 0, 1};
        ibm.insert(ibm.end(), m, m + 16);
    }
    const int inverse = bin.add(ibm.data(), ibm.size() * sizeof(float), 5126, "MAT4", 8);

    // one clip that moves "tail"
    const float times[2] = {0, 1};
    const float values[6] = {0, 0, 0, 0, 2, 0};
    const int in = bin.add(times, sizeof(times), 5126, "SCALAR", 2);
    bin.accessors[std::size_t(in)]["min"] = Json::array({0});
    bin.accessors[std::size_t(in)]["max"] = Json::array({1});
    const int out = bin.add(values, sizeof(values), 5126, "VEC3", 2);

    Json nodes = Json::array();
    nodes.push_back(Json::object({{"name", "body"}, {"mesh", 0}, {"skin", 0}}));
    for (const char* name : kJoints) nodes.push_back(Json::object({{"name", name}}));
    nodes[1]["children"] = Json::array({2, 5, 6, 7, 8});  // root: spine, spare, grip, tail, lamp
    nodes[2]["children"] = Json::array({3});
    nodes[3]["children"] = Json::array({4});
    Json joints = Json::array();
    for (int i = 0; i < 8; ++i) joints.push_back(i + 1);

    Json doc = Json::object({{"asset", Json::object({{"version", "2.0"}})}});
    doc["scene"] = 0;
    doc["scenes"] = Json::array({Json::object({{"nodes", Json::array({0, 1})}})});
    doc["nodes"] = nodes;
    doc["meshes"] = Json::array(
        {Json::object({{"primitives", Json::array({Json::object({{"attributes", attributes}, {"indices", idx}})})}})});
    doc["skins"] = Json::array({Json::object({{"joints", joints}, {"inverseBindMatrices", inverse}})});
    Json channel = Json::object({{"sampler", 0}, {"target", Json::object({{"node", 7}, {"path", "translation"}})}});
    Json sampler = Json::object({{"input", in}, {"output", out}});
    doc["animations"] = Json::array(
        {Json::object({{"name", "wag"}, {"channels", Json::array({channel})}, {"samplers", Json::array({sampler})}})});
    doc["accessors"] = bin.accessors;
    doc["bufferViews"] = bin.views;
    doc["buffers"] = Json::array({Json::object({{"byteLength", bin.bytes.size()}})});
    return doc;
}

std::string glb_of(bool eight) {
    Bin bin;
    std::string json = skin_document(bin, eight).dump();
    while (json.size() % 4) json += ' ';
    std::string out;
    const auto put = [&](std::size_t v) {
        for (int i = 0; i < 4; ++i) out += char((v >> (8 * i)) & 0xFF);
    };
    out += "glTF";
    put(2);
    put(12 + 8 + json.size() + 8 + bin.bytes.size());
    put(json.size());
    out += "JSON";
    out += json;
    put(bin.bytes.size());
    out.append("BIN\0", 4);
    out.append(bin.bytes.begin(), bin.bytes.end());
    return out;
}

SkeletonAsset skeleton_of(const std::filesystem::path& file) {
    const std::string s = read_all(file);
    auto sk = parse_skeleton(std::vector<std::uint8_t>(s.begin(), s.end()), "model.glb");
    REQUIRE_MESSAGE(sk.ok(), (sk.ok() ? std::string() : sk.error().to_string()));
    return *sk;
}

// Joint name -> weight, of each vertex of the first skinned primitive.
std::vector<std::map<std::string, float>> weights_by_name(const SkeletonAsset& sk) {
    REQUIRE_FALSE(sk.skinVertices.empty());
    const SkinVertices& v = sk.skinVertices[0];
    std::vector<std::map<std::string, float>> out(v.weights.size());
    for (std::size_t i = 0; i < v.weights.size(); ++i)
        for (int k = 0; k < v.influence_count(); ++k)
            if (v.weight(i, k) > 0.0f) {
                const int node = sk.skins[std::size_t(v.skin)].joints[v.joint(i, k)];
                out[i][sk.nodes[std::size_t(node)].name] += v.weight(i, k);
            }
    return out;
}

std::vector<std::string> joint_names(const SkeletonAsset& sk) {
    std::vector<std::string> out;
    for (const int node : sk.skins.at(0).joints) out.push_back(sk.nodes[std::size_t(node)].name);
    return out;
}

std::map<std::string, std::string> reasons(const Json& skinReport) {
    std::map<std::string, std::string> out;
    for (const Json& k : skinReport["keptWithoutWeight"])
        out[k["joint"].get<std::string>()] = k["why"].get<std::string>();
    return out;
}

bool has_issue(const std::vector<ValidationIssue>& list, const std::string& needle) {
    return std::any_of(list.begin(), list.end(),
                       [&](const ValidationIssue& w) { return w.message.find(needle) != std::string::npos; });
}

}  // namespace

TEST_CASE("assets.optimize_skin: unused joints leave the skin, the used ones stay with the reason") {
    AssetsProject p;
    write_all(p.file("assets/models/a.glb"), glb_of(false));
    write_all(p.file("scenes/main.scene.json"), R"({"entities":[{"components":{"Grip":{"bone":"root/grip"}}}]})");
    write_all(p.file("scripts/light.js"), "// spare is only in this comment\nconst bone = 'lamp';\n");
    const std::string before = read_all(p.file("assets/models/a.glb"));
    const auto source = weights_by_name(skeleton_of(p.file("assets/models/a.glb")));

    const Json plan =
        p.ok("assets.optimize_skin", {{"path", "assets/models/a.glb"}, {"pruneJoints", true}, {"dryRun", true}});
    CHECK(plan["changed"] == true);
    CHECK(plan["written"].empty());
    CHECK(read_all(p.file("assets/models/a.glb")) == before);

    const CommandResult exists =
        p.call("assets.optimize_skin", {{"path", "assets/models/a.glb"}, {"pruneJoints", true}});
    REQUIRE_FALSE(exists.ok);
    CHECK(exists.error.dump().find("overwrite") != std::string::npos);

    const Json r = p.ok("assets.optimize_skin",
                        {{"path", "assets/models/a.glb"}, {"out", "assets/models/b.glb"}, {"pruneJoints", true}});
    REQUIRE(r["skins"].size() == 1);
    CHECK(r["skins"][0]["joints"] == 8);
    CHECK(r["skins"][0]["jointsAfter"] == 6);
    CHECK(r["skins"][0]["removed"] == Json::array({"tip", "spare"}));
    const auto why = reasons(r["skins"][0]);
    CHECK(why.at("grip") == "named in scenes/main.scene.json");
    CHECK(why.at("lamp") == "named in scripts/light.js");
    CHECK(why.at("tail") == "moved by the clip 'wag'");

    const SkeletonAsset out = skeleton_of(p.file("assets/models/b.glb"));
    CHECK(joint_names(out) == std::vector<std::string>{"root", "spine", "arm", "grip", "tail", "lamp"});
    CHECK(out.find_node("tip") >= 0);  // the node stays: only the skin lets it go
    REQUIRE(out.skins[0].inverseBind.size() == 6);
    const SkeletonAsset in = skeleton_of(p.file("assets/models/a.glb"));
    for (std::size_t i = 0; i < 16; ++i)
        CHECK(out.skins[0].inverseBind[3].m[i] == doctest::Approx(in.skins[0].inverseBind[5].m[i]));
    const auto kept = weights_by_name(out);
    REQUIRE(kept.size() == source.size());
    for (std::size_t v = 0; v < kept.size(); ++v) {
        REQUIRE(kept[v].size() == source[v].size());
        for (const auto& [name, w] : source[v]) CHECK(kept[v].at(name) == doctest::Approx(w));
    }
    CHECK(p.ok("assets.validate_model", {{"path", "assets/models/b.glb"}})["errors"] == 0);

    // a second run finds nothing left to do, and writes nothing
    const Json again =
        p.ok("assets.optimize_skin", {{"path", "assets/models/b.glb"}, {"pruneJoints", true}, {"overwrite", true}});
    CHECK(again["changed"] == false);
    CHECK(again["written"].empty());
}

TEST_CASE("assets.optimize_skin: fewer influences keep the heaviest joints, renormalised, in a .glb and a .gltf") {
    AssetsProject p;
    write_all(p.file("assets/models/a.glb"), glb_of(true));
    const auto source = weights_by_name(skeleton_of(p.file("assets/models/a.glb")));
    REQUIRE(source[2].size() == 5);

    const Json r = p.ok("assets.optimize_skin",
                        {{"path", "assets/models/a.glb"}, {"out", "assets/models/two.glb"}, {"maxInfluences", 2}});
    CHECK(r["influences"]["before"] == 5);
    CHECK(r["influences"]["after"] == 2);
    CHECK(r["verticesReduced"] == 1);
    CHECK(r["largestWeightDropped"].get<double>() == doctest::Approx(0.2));
    const SkeletonAsset out = skeleton_of(p.file("assets/models/two.glb"));
    CHECK_FALSE(out.skinVertices.at(0).wide());
    CHECK(joint_names(out).size() == 8);  // nothing was pruned
    const auto two = weights_by_name(out);
    for (std::size_t v = 0; v < 2; ++v) CHECK(two[v] == source[v]);
    REQUIRE(two[2].size() == 2);
    CHECK(two[2].at("spine") == doctest::Approx(0.5 / 0.8));
    CHECK(two[2].at("arm") == doctest::Approx(0.3 / 0.8));

    // the same from a .gltf with a .bin: the data goes to <name>.skin.bin and the old buffer stays as it was
    Bin bin;
    Json doc = skin_document(bin, true);
    doc["buffers"][0]["uri"] = "body.bin";
    write_all(p.file("assets/models/body.gltf"), doc.dump());
    write_all(p.file("assets/models/body.bin"), std::string(bin.bytes.begin(), bin.bytes.end()));
    const Json g =
        p.ok("assets.optimize_skin", {{"path", "assets/models/body.gltf"}, {"maxInfluences", 4}, {"overwrite", true}});
    CHECK(g["written"] == Json::array({"assets/models/body.skin.bin", "assets/models/body.gltf"}));
    CHECK(read_all(p.file("assets/models/body.bin")) == std::string(bin.bytes.begin(), bin.bytes.end()));
    const Json checked = p.ok("assets.validate_model", {{"path", "assets/models/body.gltf"}});
    CHECK(checked["errors"] == 0);
}

TEST_CASE("assets.optimize_skin: mistakes are answered before anything is written") {
    AssetsProject p;
    write_all(p.file("assets/models/a.glb"), glb_of(false));
    const auto fails = [&](const Json& args, const std::string& needle) {
        const CommandResult r = p.call("assets.optimize_skin", args);
        REQUIRE_FALSE(r.ok);
        CHECK_MESSAGE(r.error.dump().find(needle) != std::string::npos, r.error.dump());
    };
    fails({{"path", "assets/models/a.glb"}}, "nothing to do");
    fails({{"path", "assets/models/a.glb"}, {"maxInfluences", 9}}, "maximum 8");
    fails({{"path", "assets/models/a.glb"}, {"maxInfluences", 2.5}}, "expected integer");
    fails({{"path", "assets/models/no.glb"}, {"pruneJoints", true}}, "does not exist");
    fails({{"path", "../a.glb"}, {"pruneJoints", true}}, "project-relative");
    fails({{"path", "assets/models/a.glb"}, {"out", "assets/models/a.gltf"}, {"pruneJoints", true}}, "kind");
    write_all(p.file("assets/models/bad.glb"), "glTF");
    fails({{"path", "assets/models/bad.glb"}, {"pruneJoints", true}}, "bad.glb");
    CHECK_FALSE(p.exists("assets/models/a.gltf"));
}

TEST_CASE("assets.import: `skin` reduces the model it writes and is remembered for the next import") {
    AssetsProject p;
    const std::filesystem::path source = std::filesystem::path(p.tmp.sub("outside")) / "hero.glb";
    write_all(source, glb_of(true));
    const std::u8string from = source.u8string();
    const Json args = {{"source", std::string(from.begin(), from.end())}};

    Json first = args;
    first["skin"] = {{"maxInfluences", 2}, {"pruneJoints", true}};
    const Json r = p.ok("assets.import", first);
    const std::string path = r["path"];
    CHECK(r["details"]["skin"]["influences"]["after"] == 2);
    CHECK(r["details"]["skin"]["skins"][0]["jointsAfter"] == 4);  // root, spine, arm, and tail (the clip moves it)
    CHECK_FALSE(skeleton_of(p.file(path)).skinVertices.at(0).wide());
    CHECK(p.manifest()["assets"][path]["import"]["skin"] == first["skin"]);

    Json again = args;
    again["overwrite"] = true;
    const Json second = p.ok("assets.import", again);
    CHECK(second["details"]["skin"]["influences"]["after"] == 2);
    CHECK(skeleton_of(p.file(path)).skins[0].joints.size() == 4);

    Json wrong = again;
    wrong["skin"] = {{"influences", 2}};
    CHECK_FALSE(p.call("assets.import", wrong).ok);
}

TEST_CASE("assets.validate_model and project.validate: the skin budgets of factoria.json, per platform") {
    AssetsProject p;
    write_all(p.file("assets/models/a.glb"), glb_of(true));
    write_all(p.file("scenes/main.scene.json"),
              R"({"format":"factoria.scene/1","entities":[{"name":"a","components":{"Transform":{},)"
              R"("Model":{"path":"assets/models/a.glb"}}}]})");
    write_all(p.file("factoria.json"),
              R"({"name":"game","mainScene":"scenes/main.scene.json","budgets":{)"
              R"("skinJoints":{"default":200,"android":7},"vertexInfluences":{"default":8,"web":4}}})");

    const Json r = p.ok("assets.validate_model", {{"path", "assets/models/a.glb"}});
    std::string joints, influences;
    for (const Json& f : r["findings"]) {
        if (f["code"] == "skin_joints_heavy")
            joints = f["message"].get<std::string>() + " " + f["hint"].get<std::string>();
        if (f["code"] == "skin_influences_heavy") influences = f["message"].get<std::string>();
    }
    CHECK(joints.find("android") != std::string::npos);
    CHECK(joints.find("7") != std::string::npos);
    CHECK(joints.find("assets.optimize_skin") != std::string::npos);
    CHECK(influences.find("web") != std::string::npos);

    const ValidationReport project = validate_project(p.dir);
    CHECK(has_issue(project.warnings, "skin_joints_heavy"));
    CHECK(has_issue(project.warnings, "skin_influences_heavy"));
}
