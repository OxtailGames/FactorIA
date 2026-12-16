// foliage.pack_atlas on a model that a *.model.json bakes (M111.3): the document gets the atlas as the texture and `textureRect`,
// the .glb is baked again with its uvs inside the rectangle and the batches drop. Also the `textureRect` field itself.
#include <doctest.h>

#include <filesystem>
#include <fstream>

#include "fa/authoring/authoring.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/runtime/engine.h"
#include "fa/scene/gltf_mesh.h"
#include "fa/scene/model_doc.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/tooling.h"
#include "asset_test_helpers.h"

using namespace fa;
using namespace fa::testing;
namespace stdfs = std::filesystem;

namespace {

void write_test_png(const std::string& rel, int w, int h) {
    Image img;
    img.width = w;
    img.height = h;
    img.rgba.assign(std::size_t(w) * std::size_t(h) * 4, 200);
    const auto bytes = encode_png(img);
    REQUIRE(fs::write_bytes(rel, bytes.data(), bytes.size()).ok());
}

const char* kBush = R"({"format": "factoria.model/1", "doc": "a bush of two leaf cards",
  "materials": {
    "leafA": {"color": [1, 1, 1, 1], "texture": "assets/leaf_a.png", "alphaMode": "clip"},
    "leafB": {"color": [1, 1, 1, 1], "texture": "assets/leaf_b.png", "alphaMode": "clip"}},
  "nodes": [{"op": "box", "size": [1, 1, 0.02], "material": "leafA"},
            {"op": "box", "size": [1, 1, 0.02], "material": "leafB", "position": [0, 1, 0]}]})";

}  // namespace

TEST_CASE(
    "foliage.pack_atlas: a model document gets the atlas and a textureRect, and its uvs are baked into the rectangle") {
    ScratchShareHome home;
    TempDir tmp;
    REQUIRE(create_project(tmp.str(), "3d-empty").ok());
    authoring::install();
    Engine e;
    EngineConfig c;
    c.projectDir = tmp.str();
    c.headless = true;
    c.hotReload = false;
    c.memoryStorage = true;
    std::string err;
    REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    register_tooling_commands(e.commands(), tmp.str());

    write_test_png("assets/leaf_a.png", 32, 32);
    write_test_png("assets/leaf_b.png", 16, 64);
    write_all(stdfs::path(tmp.str()) / "assets/models/bush.model.json", kBush);
    auto baked = e.commands().call("model.bake", Json::parse(R"({"path":"assets/models/bush.model.json"})"));
    REQUIRE_MESSAGE(baked.ok, baked.error.dump());
    auto spawn = e.commands().call(
        "scene.spawn", Json::parse(R"({"id":"bush","components":{"Foliage":{"meshes":["assets/models/bush.glb"]}}})"));
    REQUIRE_MESSAGE(spawn.ok, spawn.error.dump());

    auto dry = e.commands().call("foliage.pack_atlas", Json::parse(R"({"dryRun":true})"));
    REQUIRE_MESSAGE(dry.ok, dry.error.dump());
    CHECK(dry.result["drawCallsBefore"] == 2);
    CHECK(dry.result["drawCallsAfter"] == 1);
    CHECK(dry.result["saved"] == 1);
    CHECK(dry.result["models"][0]["action"] == "would_edit");
    CHECK(!fs::exists("assets/atlases/main_foliage.png"));

    auto run = e.commands().call("foliage.pack_atlas", Json::parse("{}"));
    REQUIRE_MESSAGE(run.ok, run.error.dump());
    CHECK(run.result["written"] == true);
    CHECK(run.result["models"][0]["action"] == "edited");
    const std::string atlas = run.result["atlas"].get<std::string>();
    REQUIRE(fs::exists(atlas));
    const Json doc = parse_json(read_all(stdfs::path(tmp.str()) / "assets/models/bush.model.json"), "doc").value();
    CHECK(doc["materials"]["leafA"]["texture"] == atlas);
    REQUIRE(doc["materials"]["leafA"]["textureRect"].size() == 4);
    CHECK(doc["materials"]["leafB"]["texture"] == atlas);

    auto g = read_gltf_mesh("assets/models/bush.glb");
    REQUIRE(g.ok());
    for (const MeshMaterial& m : g->materials) CHECK(m.texture == atlas);
    // every uv lies inside the rectangle of its material
    for (std::size_t s = 0; s < g->data.submeshes.size(); ++s) {
        const MeshMaterial& m = g->materials[g->submeshMaterial[s]];
        const Json& rc = doc["materials"][m.name]["textureRect"];
        const MeshSubmesh& sm = g->data.submeshes[s];
        for (std::uint32_t i = sm.start; i < sm.start + sm.count; ++i) {
            const std::size_t v = g->data.indices[i];
            CHECK(g->data.uvs[v * 2] >= rc[0].get<float>() - 1e-4f);
            CHECK(g->data.uvs[v * 2] <= rc[0].get<float>() + rc[2].get<float>() + 1e-4f);
            CHECK(g->data.uvs[v * 2 + 1] >= rc[1].get<float>() - 1e-4f);
            CHECK(g->data.uvs[v * 2 + 1] <= rc[1].get<float>() + rc[3].get<float>() + 1e-4f);
        }
    }
    // run again: the pictures are the atlas now, there is nothing left to pack
    auto again = e.commands().call("foliage.pack_atlas", Json::parse("{}"));
    REQUIRE_MESSAGE(again.ok, again.error.dump());
    CHECK(again.result["saved"] == 0);
    e.shutdown();
}

TEST_CASE("foliage.pack_atlas: a second run with a big atlas does not pack the atlas into a page") {
    ScratchShareHome home;
    TempDir tmp;
    REQUIRE(create_project(tmp.str(), "3d-empty").ok());
    authoring::install();
    Engine e;
    EngineConfig c;
    c.projectDir = tmp.str();
    c.headless = true;
    c.hotReload = false;
    c.memoryStorage = true;
    std::string err;
    REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    register_tooling_commands(e.commands(), tmp.str());
    // Two pictures of 1004 pixels and the default 8 pixels of padding fill a 2048 page almost to its edge (2040 wide): the
    // atlas as a candidate of its own would need 2056 and no longer fit.
    write_test_png("assets/leaf_a.png", 1004, 1004);
    write_test_png("assets/leaf_b.png", 1004, 1004);
    write_all(stdfs::path(tmp.str()) / "assets/models/bush.model.json", kBush);
    REQUIRE(e.commands().call("model.bake", Json::parse(R"({"path":"assets/models/bush.model.json"})")).ok);
    REQUIRE(e.commands()
                .call("scene.spawn",
                      Json::parse(R"({"id":"bush","components":{"Foliage":{"meshes":["assets/models/bush.glb"]}}})"))
                .ok);
    auto first = e.commands().call("foliage.pack_atlas", Json::parse("{}"));
    REQUIRE_MESSAGE(first.ok, first.error.dump());
    CHECK(first.result["written"] == true);
    CHECK(first.result["size"][0] == 2040);
    auto again = e.commands().call("foliage.pack_atlas", Json::parse("{}"));
    REQUIRE_MESSAGE(again.ok, again.error.dump());
    CHECK(again.result["written"] == false);
    CHECK(again.result["entries"].size() == 0);
    CHECK(again.result["saved"] == 0);
    e.shutdown();
}

TEST_CASE("model document: textureRect must lie inside the picture, with a pointer") {
    const char* text =
        R"({"format": "factoria.model/1", "materials": {"m": {"texture": "a.png", "textureRect": [0.5, 0, 0.75, 1]}},
        "nodes": [{"op": "box"}]})";
    auto json = parse_json(text, "doc");
    REQUIRE(json.ok());
    std::vector<ModelIssue> issues;
    (void)parse_model_doc(*json, "doc", &issues);
    bool found = false;
    for (const ModelIssue& i : issues) found = found || i.pointer == "/materials/m/textureRect";
    CHECK(found);
}
