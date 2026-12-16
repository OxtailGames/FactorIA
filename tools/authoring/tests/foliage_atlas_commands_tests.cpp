// foliage.pack_atlas (M111.3, tools/authoring/src/foliage_atlas_commands.cpp): the argument errors, a scene with no Foliage, the
// draw calls counted from the meshes, a texture that tiles refused by name, an imported .glb that is only reported and `dryRun`.
// The model-document path (edit, bake, textureRect) needs fa_tooling's model.bake and is tested in tools/common/tests/foliage_atlas_test.cpp.
#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <string>

#include "fa/authoring/authoring.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/runtime/engine.h"
#include "fa/scene/mesh_store.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

struct AtlasProject {
    stdfs::path dir;
    Engine e;
    AtlasProject() {
        authoring::install();
        dir = fs::make_temp_dir("fa_foliage_atlas").value();
        stdfs::create_directories(dir / "scenes");
        std::ofstream(dir / "factoria.json", std::ios::binary)
            << R"({"format":"factoria.project/1","name":"Atlas","id":"com.example.atlas","mainScene":"scenes/forest.scene.json","display":{"width":320,"height":180}})";
        std::ofstream(dir / "scenes/forest.scene.json", std::ios::binary)
            << R"({"format": "factoria.scene/1", "entities": []})";
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        c.memoryStorage = true;
        std::string err;
        REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    }
    ~AtlasProject() {
        e.shutdown();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    CommandResult call(const std::string& args) { return e.commands().call("foliage.pack_atlas", Json::parse(args)); }
    Json ok(const std::string& args) {
        auto r = call(args);
        REQUIRE_MESSAGE(r.ok, args << " -> " << r.error.dump());
        return r.result;
    }
    void png(const std::string& rel, int w, int h) {
        Image img;
        img.width = w;
        img.height = h;
        img.rgba.assign(std::size_t(w) * std::size_t(h) * 4, 255);
        for (std::size_t i = 3; i < img.rgba.size(); i += 4) img.rgba[i] = (i / 4) % 2 ? 255 : 0;
        const auto bytes = encode_png(img);
        REQUIRE(fs::write_bytes(rel, bytes.data(), bytes.size()).ok());
    }
    // A quad (or two, one per texture) whose uvs span `uvMax`.
    void glb(const std::string& rel, std::vector<std::string> textures, float uvMax = 1.0f) {
        MeshInput in;
        for (std::size_t t = 0; t < textures.size(); ++t) {
            const float z = float(t);
            in.positions.insert(in.positions.end(), {0, 0, z, 1, 0, z, 1, 1, z, 0, 1, z});
            in.uvs.insert(in.uvs.end(), {0, 0, uvMax, 0, uvMax, uvMax, 0, uvMax});
            const std::uint32_t b = std::uint32_t(t * 4);
            in.indices.insert(in.indices.end(), {b, b + 1, b + 2, b, b + 2, b + 3});
            MeshSubmesh sm;
            sm.material.name = "leaf" + std::to_string(t);
            sm.material.texture = textures[t];
            sm.material.clip = true;
            sm.start = std::uint32_t(t * 6);
            sm.count = 6;
            in.submeshes.push_back(sm);
        }
        in.hasIndices = true;
        auto data = build_mesh_data(in);
        REQUIRE(data.ok());
        auto bytes = mesh_to_glb(*data, rel);
        REQUIRE(bytes.ok());
        REQUIRE(fs::write_bytes(rel, bytes->data(), bytes->size()).ok());
    }
    // A model document that "bakes" the .glb `rel` (dryRun reads it; nothing bakes it here): one material per texture, named as glb() does.
    void document(const std::string& rel, std::vector<std::string> textures, const std::string& extra = "") {
        std::string mats;
        for (std::size_t t = 0; t < textures.size(); ++t)
            mats += std::string(t ? "," : "") + "\"leaf" + std::to_string(t) + "\":{\"texture\":\"" + textures[t] +
                    "\",\"alphaMode\":\"clip\"" + extra + "}";
        std::ofstream(dir / (rel.substr(0, rel.size() - 4) + ".model.json"), std::ios::binary)
            << R"({"format":"factoria.model/1","materials":{)" << mats << R"(},"nodes":[{"op":"box"}]})";
    }
    void foliage(const std::string& id, const std::string& meshes) {
        auto r = e.commands().call(
            "scene.spawn", Json::parse(R"({"id":")" + id + R"(","components":{"Foliage":{"meshes":)" + meshes + "}}}"));
        REQUIRE_MESSAGE(r.ok, r.error.dump());
    }
};

}  // namespace

TEST_CASE("foliage.pack_atlas: a scene with no Foliage and bad arguments are refused with a hint") {
    AtlasProject p;
    auto none = p.call("{}");
    REQUIRE(!none.ok);
    CHECK(none.error.dump().find("foliage.scatter") != std::string::npos);
    p.foliage("grass", R"(["assets/a.glb"])");
    for (const char* bad :
         {R"({"maxSize":10})", R"({"padding":-1})", R"({"out":"x.txt"})", R"({"dryRun":1})", R"({"dryrun":true})"}) {
        auto r = p.call(bad);
        CHECK_MESSAGE(!r.ok, bad);
        if (!r.ok) CHECK(r.error.dump().find("/") != std::string::npos);
    }
    CHECK(p.call(R"({"dryrun":true})").error.dump().find("dryRun") != std::string::npos);  // did you mean
}

TEST_CASE(
    "foliage.pack_atlas: a plain .glb is reported, the batches are counted from the mesh and dryRun writes nothing") {
    AtlasProject p;
    p.png("assets/leaf_a.png", 16, 16);
    p.png("assets/grass_b.png", 20, 8);
    p.glb("assets/bush.glb", {"assets/leaf_a.png", "assets/grass_b.png"});
    p.foliage("bush", R"(["assets/bush.glb"])");
    const Json r = p.ok(R"({"dryRun":true})");
    CHECK(r["atlas"] == "assets/atlases/forest_foliage.png");
    CHECK(r["entries"].size() == 0);  // a model that is only reported takes no room in the page
    CHECK(r["drawCallsBefore"] == 2);
    CHECK(r["models"][0]["action"] == "report_only");
    CHECK(r["drawCallsAfter"] == 2);  // nothing can change an imported model
    CHECK(r["saved"] == 0);
    CHECK(r["written"] == false);
    CHECK(!fs::exists("assets/atlases/forest_foliage.png"));
    // a real run changes no file either: the only model is not editable
    const Json real = p.ok("{}");
    CHECK(real["written"] == false);
    CHECK(real["note"].is_string());
}

TEST_CASE("foliage.pack_atlas: a texture that repeats is refused and named; entries do not overlap and stay inside the "
          "page") {
    AtlasProject p;
    p.png("assets/leaf_a.png", 30, 12);
    p.png("assets/leaf_b.png", 10, 40);
    p.png("assets/grass_tile.png", 16, 16);
    p.glb("assets/a.glb", {"assets/leaf_a.png", "assets/leaf_b.png"});
    p.document("assets/a.glb", {"assets/leaf_a.png", "assets/leaf_b.png"});
    p.glb("assets/tile.glb", {"assets/grass_tile.png"}, 4.0f);
    p.document("assets/tile.glb", {"assets/grass_tile.png"});
    p.foliage("a", R"(["assets/a.glb"])");
    p.foliage("t", R"(["assets/tile.glb"])");
    const Json r = p.ok(R"({"dryRun":true,"padding":4})");
    REQUIRE(r["rejected"].size() == 1);
    CHECK(r["rejected"][0]["texture"] == "assets/grass_tile.png");
    CHECK(r["rejected"][0]["reason"].get<std::string>().find("tiling") != std::string::npos);
    REQUIRE(r["entries"].size() == 2);
    const int w = r["size"][0].get<int>(), h = r["size"][1].get<int>();
    for (const Json& e : r["entries"]) {
        const Json& q = e["rect"];
        CHECK(q[0].get<int>() >= 4);
        CHECK(q[1].get<int>() >= 4);
        CHECK(q[0].get<int>() + q[2].get<int>() + 4 <= w);
        CHECK(q[1].get<int>() + q[3].get<int>() + 4 <= h);
    }
    const Json& a = r["entries"][0]["rect"];
    const Json& b = r["entries"][1]["rect"];
    const bool apart = a[0].get<int>() + a[2].get<int>() + 8 <= b[0].get<int>() ||
                       b[0].get<int>() + b[2].get<int>() + 8 <= a[0].get<int>() ||
                       a[1].get<int>() + a[3].get<int>() + 8 <= b[1].get<int>() ||
                       b[1].get<int>() + b[3].get<int>() + 8 <= a[1].get<int>();
    CHECK(apart);  // the margins do not overlap either
    CHECK(w % 4 == 0);
    CHECK(h % 4 == 0);
}

TEST_CASE("foliage.pack_atlas: only the pictures of the models that are edited go into the page; a non-string mapping "
          "is reported") {
    AtlasProject p;
    p.png("assets/leaf_a.png", 16, 16);
    p.png("assets/leaf_b.png", 16, 16);
    p.png("assets/leaf_c.png", 16, 16);
    p.glb("assets/a.glb", {"assets/leaf_a.png"});
    p.document("assets/a.glb", {"assets/leaf_a.png"});
    p.glb("assets/b.glb", {"assets/leaf_b.png"});  // imported: no document
    p.glb("assets/c.glb", {"assets/leaf_c.png"});
    p.document("assets/c.glb", {"assets/leaf_c.png"}, R"(,"mapping":7)");  // not a string: reported, no throw
    p.foliage("a", R"(["assets/a.glb", "assets/b.glb", "assets/c.glb"])");
    const Json r = p.ok(R"({"dryRun":true})");
    REQUIRE(r["entries"].size() == 1);
    CHECK(r["entries"][0]["texture"] == "assets/leaf_a.png");
    int reported = 0;
    for (const Json& m : r["models"]) {
        if (m["action"] != "report_only") continue;
        ++reported;
        if (m["model"] == "assets/c.glb") CHECK(m["reason"].get<std::string>().find("mapping") != std::string::npos);
    }
    CHECK(reported == 2);
}
