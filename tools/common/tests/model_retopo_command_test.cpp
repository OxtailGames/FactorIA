// model.retopo (assets_model_retopo.cpp): the files it writes from a dense mesh, what it refuses and when it may replace
// its own. The retopology and the bake are tested in model_retopo_test.cpp and model_bake_high_test.cpp.
#include <doctest.h>

#include <cmath>

#include "asset_test_helpers.h"
#include "fa/scene/gltf_mesh.h"
#include "fa/scene/mesh_store.h"

using namespace fa;
using namespace fa::testing;

namespace {

const char* kSource = "assets/models/ball.glb";
const char* kDoc = "assets/models/ball_retopo.model.json";
const char* kMesh = "assets/models/ball_retopo.mesh.glb";
const char* kOut = "assets/models/ball_retopo.glb";

// A dense UV sphere with a red texture and a metal-rough texture, written as `rel`.
void write_ball(const AssetsProject& p, const std::string& rel, float red = 200) {
    constexpr int kAround = 48, kDown = 32;
    MeshInput in;
    for (int j = 0; j <= kDown; ++j) {
        const float v = float(j) / kDown, polar = v * 3.14159265f;
        for (int i = 0; i <= kAround; ++i) {
            const float u = float(i % kAround) / kAround, turn = u * 6.2831853f;
            const float x = std::sin(polar) * std::cos(turn), y = std::cos(polar),
                        z = std::sin(polar) * std::sin(turn);
            in.positions.insert(in.positions.end(), {0.5f * x, 0.5f * y, 0.5f * z});
            in.normals.insert(in.normals.end(), {x, y, z});
            in.uvs.insert(in.uvs.end(), {float(i) / kAround, v});
        }
    }
    for (int j = 0; j < kDown; ++j)
        for (int i = 0; i < kAround; ++i) {
            const std::uint32_t a = std::uint32_t(j * (kAround + 1) + i), b = a + 1, c = a + kAround + 1, d = c + 1;
            if (j > 0) in.indices.insert(in.indices.end(), {a, b, c});
            if (j + 1 < kDown) in.indices.insert(in.indices.end(), {b, d, c});
        }
    in.hasIndices = true;
    MeshSubmesh sm;
    sm.count = std::uint32_t(in.indices.size());
    sm.material.name = "paint";
    sm.material.texture = "assets/tex/paint.png";
    sm.material.metalRoughTexture = "assets/tex/mr.png";
    in.submeshes.push_back(sm);
    auto data = build_mesh_data(in);
    REQUIRE(data.ok());
    auto glb = mesh_to_glb(*data, rel);
    REQUIRE(glb.ok());
    write_all(p.file(rel), std::string(glb->begin(), glb->end()));
    write_png(p.file("assets/tex/paint.png"), make_image(8, 8, {std::uint8_t(red), 30, 20, 255}));
    write_png(p.file("assets/tex/mr.png"), make_image(8, 8, {0, 100, 200, 255}));
}

Json quick(int faces = 300) {
    return {{"path", kSource}, {"faces", faces}, {"bake", {{"size", 64}, {"aoSamples", 4}}}};
}

Json parsed(const AssetsProject& p, const std::string& rel) { return parse_json(read_all(p.file(rel)), rel).value(); }

}  // namespace

TEST_CASE("model.retopo: a dense textured mesh becomes a light quad mesh with its maps, and the source stays") {
    AssetsProject p;
    write_ball(p, kSource);
    const std::string before = read_all(p.file(kSource));
    const Json r = p.ok("model.retopo", quick());
    CHECK(r["path"] == kDoc);
    CHECK(r["mesh"] == kMesh);
    CHECK(r["output"] == kOut);
    CHECK(read_all(p.file(kSource)) == before);

    const Json& rep = r["report"];
    CHECK(rep["sourceTriangles"].get<int>() > 2900);
    CHECK(rep["faces"].get<int>() >= 150);
    CHECK(rep["faces"].get<int>() <= 600);
    CHECK(rep["quadShare"].get<double>() > 0.9);
    CHECK(rep["uv"]["method"] == "hidden");
    CHECK(rep["uv"].contains("seamInSight"));
    CHECK(rep["bake"]["size"] == 64);
    CHECK(rep["bake"]["texels"].get<int>() > 500);
    CHECK(rep.contains("maxDistance"));
    CHECK(rep["warnings"].is_array());
    CHECK(r["summary"].get<std::string>().find("faces") != std::string::npos);

    for (const char* key : {"color", "normal", "occlusion", "metalRough"}) {
        CAPTURE(key);
        REQUIRE(r["maps"].contains(key));
        CHECK(p.exists(r["maps"][key].get<std::string>()));
    }
    CHECK_FALSE(r["maps"].contains("emissive"));
    const Image color = read_png(p.file("assets/models/ball_retopo_color.png"));
    CHECK(color.width == 64);
    const Image mr = read_png(p.file("assets/models/ball_retopo_metalrough.png"));
    int painted = 0;
    for (std::size_t i = 0; i + 3 < mr.rgba.size(); i += 4)
        painted += std::abs(int(mr.rgba[i + 1]) - 100) <= 3 && std::abs(int(mr.rgba[i + 2]) - 200) <= 3;
    CHECK(painted > 2000);  // the charts and their bleed cover most of the 4096 texels

    const Json doc = parsed(p, kDoc);
    CHECK(doc["nodes"].size() == 1);
    CHECK(doc["nodes"][0]["op"] == "mesh");
    CHECK(doc["nodes"][0]["source"] == kMesh);
    CHECK_FALSE(doc.contains("uv"));
    CHECK(doc["materials"]["paint"]["texture"] == "assets/models/ball_retopo_color.png");
    CHECK(doc["materials"]["paint"]["normalTexture"] == "assets/models/ball_retopo_normal.png");
    CHECK(doc["materials"]["paint"]["metallic"] == 1.0);

    // the quads are in the mesh and in the baked model the document makes
    for (const char* rel : {kMesh, kOut}) {
        CAPTURE(rel);
        const std::string bytes = read_all(p.file(rel));
        CHECK(bytes.find("\"quads\":true") != std::string::npos);
    }
    const Json info = p.ok("model.info", {{"path", kDoc}});
    CHECK(info["valid"] == true);
    CHECK(info["bake"]["state"] == "fresh");

    const Json prov = p.manifest()["assets"][kMesh]["provenance"];
    CHECK(prov["provider"] == "factoria model.retopo");
    CHECK(prov["recipe"]["command"] == "model.retopo");
    CHECK(prov["recipe"]["args"]["faces"] == 300);
    CHECK(prov["recipe"]["args"]["uv"] == "hidden");
    CHECK(prov["recipe"]["inputs"].size() == 3);  // the .glb and its two pictures
    CHECK(prov["files"].contains("assets/models/ball_retopo_color.png"));
}

TEST_CASE("model.retopo: the same call replaces its own files; a changed or foreign file needs overwrite") {
    AssetsProject p;
    write_ball(p, kSource);
    p.ok("model.retopo", quick());
    p.ok("model.retopo", quick());  // nothing changed by hand: remade

    const CommandResult other = p.call("model.retopo", quick(200));
    REQUIRE_FALSE(other.ok);
    CHECK(other.error.dump().find("exists") != std::string::npos);

    const std::string mesh = read_all(p.file(kMesh));
    write_png(p.file("assets/models/ball_retopo_color.png"), make_image(4, 4, {1, 2, 3, 255}));
    const std::string edited = read_all(p.file("assets/models/ball_retopo_color.png"));
    const CommandResult again = p.call("model.retopo", quick());
    REQUIRE_FALSE(again.ok);
    CHECK(again.error.dump().find("ball_retopo_color.png") != std::string::npos);
    CHECK(read_all(p.file("assets/models/ball_retopo_color.png")) == edited);
    CHECK(read_all(p.file(kMesh)) == mesh);

    Json forced = quick();
    forced["overwrite"] = true;
    p.ok("model.retopo", forced);
    CHECK(read_all(p.file("assets/models/ball_retopo_color.png")) != edited);

    // a file of another maker at one of the names stops the call before anything is written
    Json elsewhere = quick();
    elsewhere["out"] = "assets/models/mine.model.json";
    write_png(p.file("assets/models/mine_normal.png"), make_image(4, 4, {1, 2, 3, 255}));
    const CommandResult foreign = p.call("model.retopo", elsewhere);
    REQUIRE_FALSE(foreign.ok);
    CHECK(foreign.error.dump().find("mine_normal.png") != std::string::npos);
    CHECK_FALSE(p.exists("assets/models/mine.mesh.glb"));
    CHECK_FALSE(p.exists("assets/models/mine.model.json"));
    CHECK_FALSE(p.exists("assets/models/mine_color.png"));
}

TEST_CASE("model.retopo: assets.regenerate remakes the result when the source changes") {
    AssetsProject p;
    write_ball(p, kSource);
    p.ok("model.retopo", quick());
    const std::string color = read_all(p.file("assets/models/ball_retopo_color.png"));
    write_ball(p, kSource, 40);  // the same shape, another colour
    const Json r = p.ok("assets.regenerate", {{"path", kMesh}});
    CAPTURE(r.dump());
    CHECK(read_all(p.file("assets/models/ball_retopo_color.png")) != color);
}

TEST_CASE("model.retopo: a model document as the source; without a bake the pictures are left out, with a word") {
    AssetsProject p;
    write_all(p.file("assets/models/orb.model.json"),
              R"({"format":"factoria.model/1","materials":{"clay":{"color":[0.8,0.4,0.2,1],"roughness":0.9}},
                  "nodes":[{"op":"sphere","radius":0.5,"segments":48,"material":"clay"}]})");
    const Json r = p.ok("model.retopo",
                        {{"path", "assets/models/orb.model.json"}, {"faces", 200}, {"bake", false}, {"uv", "none"}});
    CHECK(r["path"] == "assets/models/orb_retopo.model.json");
    CHECK_FALSE(r.contains("maps"));
    CHECK_FALSE(r["report"].contains("uv"));
    const Json doc = parsed(p, "assets/models/orb_retopo.model.json");
    CHECK(doc["materials"]["clay"]["roughness"].get<double>() == doctest::Approx(0.9));
    CHECK_FALSE(doc["materials"]["clay"].contains("texture"));
    CHECK(read_all(p.file("assets/models/orb_retopo.glb")).find("\"quads\":true") != std::string::npos);

    write_ball(p, kSource);
    const Json plain = p.ok("model.retopo", {{"path", kSource}, {"faces", 200}, {"bake", false}});
    CHECK(plain["report"]["warnings"].dump().find("without `bake`") != std::string::npos);
    CHECK_FALSE(parsed(p, kDoc)["materials"]["paint"].contains("texture"));
}

TEST_CASE("model.retopo: a skinned or morphed source and bad arguments are refused with nothing written") {
    AssetsProject p;
    write_all(p.file("assets/models/rigged.gltf"),
              R"({"asset":{"version":"2.0"},"skins":[{"joints":[0]}],"animations":[{}]})");
    const CommandResult skinned = p.call("model.retopo", {{"path", "assets/models/rigged.gltf"}, {"faces", 100}});
    REQUIRE_FALSE(skinned.ok);
    CHECK(skinned.error.dump().find("skeleton") != std::string::npos);
    CHECK(skinned.error.dump().find("animations") != std::string::npos);
    write_all(p.file("assets/models/face.gltf"),
              R"({"asset":{"version":"2.0"},"meshes":[{"primitives":[{"targets":[{"POSITION":0}]}]}]})");
    const CommandResult morphed = p.call("model.retopo", {{"path", "assets/models/face.gltf"}, {"faces", 100}});
    REQUIRE_FALSE(morphed.ok);
    CHECK(morphed.error.dump().find("morph targets") != std::string::npos);
    CHECK_FALSE(p.exists("assets/models/rigged_retopo.model.json"));
    CHECK_FALSE(p.exists("assets/models/face_retopo.mesh.glb"));

    write_ball(p, kSource);
    const auto refused = [&](const Json& args, const char* pointer) {
        CAPTURE(args.dump());
        const CommandResult r = p.call("model.retopo", args);
        REQUIRE_FALSE(r.ok);
        CAPTURE(r.error.dump());
        CHECK(r.error.dump().find(pointer) != std::string::npos);
        CHECK_FALSE(p.exists(kDoc));
    };
    refused({{"path", kSource}}, "faces");
    refused({{"path", kSource}, {"faces", 2.5}}, "faces");
    refused({{"path", kSource}, {"faces", 100}, {"uv", "none"}}, "/uv");
    refused({{"path", kSource}, {"faces", 100}, {"symmetry", "w"}}, "symmetry");
    refused({{"path", kSource}, {"faces", 100}, {"out", "scenes/ball.model.json"}}, "/out");
    refused({{"path", kSource}, {"faces", 100}, {"bake", {{"size", 8}}}}, "size");
    refused({{"path", "assets/models/none.glb"}, {"faces", 100}}, "/path");
    refused({{"path", "assets/tex/paint.png"}, {"faces", 100}}, "/path");
}
