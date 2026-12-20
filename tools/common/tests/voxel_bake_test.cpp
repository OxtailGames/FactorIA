// voxel.bake: a voxel document baked into a .glb with its palette picture, LOD files and collider hint (tools/common/src/voxel_bake.cpp).
// The meshers are tested in fa_scene (engine/scene/tests); here: the files, the pivot, the recipe, staleness, dryRun, determinism, the errors
// and `factoria export` baking a stale document.
#include <doctest.h>

#include <algorithm>
#include <set>

#include "asset_test_helpers.h"
#include "fa/core/json.h"
#include "fa/scene/gltf_mesh.h"
#include "fa/scene/voxel_doc.h"
#include "fa/tooling/export.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/validate.h"
#include "fa/tooling/voxel_bake.h"
#include "test_helpers.h"

using namespace fa;
using namespace fa::testing;

namespace {

const char* kDoc = "assets/voxels/tri.voxel.json";

void write_doc(const AssetsProject& p, const VoxelDoc& doc, const std::string& rel = kDoc) {
    write_all(p.file(rel), dump_json(voxel_doc_to_json(doc)));
}

// Three separate cubes of colours 1, 2, 3 in a 4 x 4 x 4 grid, voxel size 0.5, pivot (1, 0, 1).
VoxelDoc three_cubes() {
    VoxelDoc doc = *make_voxel_doc({4, 4, 4});
    doc.voxelSize = 0.5f;
    doc.pivot = {1, 0, 1};
    doc.palette[1] = {255, 0, 0, 255};
    doc.palette[2] = {0, 255, 0, 255};
    doc.palette[3] = {0, 0, 255, 255};
    doc.grid(0, 0).set(0, 0, 0, 1);
    doc.grid(0, 0).set(2, 0, 0, 2);
    doc.grid(0, 0).set(0, 0, 2, 3);
    return doc;
}

// A 8 x 8 x 8 grid of columns in a checkerboard: many faces, and a solid block after one halving.
VoxelDoc checker() {
    VoxelDoc doc = *make_voxel_doc({8, 8, 8});
    doc.palette[1] = {200, 120, 40, 255};
    for (int x = 0; x < 8; ++x)
        for (int z = 0; z < 8; ++z)
            if ((x + z) % 2 == 0)
                for (int y = 0; y < 8; ++y) doc.grid(0, 0).set(x, y, z, 1);
    return doc;
}

GltfMesh load_glb(const AssetsProject& p, const std::string& rel) {
    auto m = read_gltf_mesh(p.file(rel).generic_string());
    REQUIRE_MESSAGE(m.ok(), (m.ok() ? "" : m.error().to_string()));
    return std::move(*m);
}

Json args(Json extra = Json::object()) {
    extra["path"] = kDoc;
    return extra;
}

}  // namespace

TEST_CASE("voxel.bake: a three colour model bakes to a .glb with the right triangles and bounds, pivot applied") {
    AssetsProject p;
    write_doc(p, three_cubes());
    const Json r = p.ok("voxel.bake", args({{"ambientOcclusion", false}}));
    CHECK(r["output"] == "assets/voxels/tri.glb");
    CHECK(r["palette"] == "assets/voxels/tri.palette.png");
    CHECK(r["triangles"] == 36);
    CHECK(r["written"] == true);
    CHECK(r["meshRenderer"]["mesh"] == "assets/voxels/tri.glb");
    const GltfMesh m = load_glb(p, "assets/voxels/tri.glb");
    CHECK(m.data.triangle_count() == 36);
    // the cube cells x 0..1, 2..3 and z 0..1, 2..3 at 0.5 per cell, the pivot cell (1, 0, 1) at the origin
    CHECK(m.data.bmin.x == doctest::Approx(-0.5f));
    CHECK(m.data.bmin.y == doctest::Approx(0.0f));
    CHECK(m.data.bmin.z == doctest::Approx(-0.5f));
    CHECK(m.data.bmax.x == doctest::Approx(1.0f));
    CHECK(m.data.bmax.y == doctest::Approx(0.5f));
    CHECK(m.data.bmax.z == doctest::Approx(1.0f));
    CHECK(r["bounds"]["min"][0].get<double>() == doctest::Approx(-0.5));
    // the collider hint: three cubes of 0.5
    CHECK(r["collider"]["boxCount"] == 3);
    CHECK(r["collider"]["boxes"].size() == 3);
    CHECK(r["collider"]["boxes"][0]["size"][0].get<double>() == doctest::Approx(0.5));
    CHECK(r["collider"]["boxes"][0]["min"][0].get<double>() == doctest::Approx(-0.5));
    CHECK(r["collider"]["suggested"]["shape"] == "box");
    CHECK(r["collider"]["suggested"]["size"][0].get<double>() == doctest::Approx(1.5));
    // the recipe and provenance in assets.json
    const Json recipe = p.manifest()["assets"]["assets/voxels/tri.glb"]["provenance"]["recipe"];
    CHECK(recipe["command"] == "voxel.bake");
    CHECK(recipe["args"]["path"] == kDoc);
    CHECK(p.manifest()["assets"]["assets/voxels/tri.glb"]["provenance"]["extras"][0] ==
          "assets/voxels/tri.palette.png");
}

TEST_CASE("voxel.bake: the palette picture holds the palette colours where the uvs point") {
    AssetsProject p;
    write_doc(p, three_cubes());
    p.ok("voxel.bake", args());
    const Image png = read_png(p.file("assets/voxels/tri.palette.png"));
    REQUIRE(png.width == 16);
    REQUIRE(png.height == 16);
    CHECK(get(png, 1, 0) == Rgba{255, 0, 0, 255});
    CHECK(get(png, 2, 0) == Rgba{0, 255, 0, 255});
    CHECK(get(png, 3, 0) == Rgba{0, 0, 255, 255});
    CHECK(get(png, 0, 0).a == 0);
    // every uv of the model lies in the centre of the texel of one of the three colours
    const GltfMesh m = load_glb(p, "assets/voxels/tri.glb");
    for (std::size_t v = 0; v < m.data.vertex_count(); ++v) {
        const int tx = int(m.data.uvs[v * 2] * 16.0f), ty = int(m.data.uvs[v * 2 + 1] * 16.0f);
        CHECK(ty == 0);
        CHECK((tx >= 1 && tx <= 3));
    }
    REQUIRE(m.data.submeshes.size() == 1);
    CHECK(m.data.submeshes[0].material.texture.find("tri.palette.png") != std::string::npos);
}

TEST_CASE("voxel.bake: LOD files, with the MeshRenderer hint") {
    AssetsProject p;
    write_doc(p, checker());
    const Json r = p.ok("voxel.bake", args({{"lods", 2}}));
    REQUIRE(r["lods"].size() == 2);
    CHECK(r["lods"][0]["file"] == "assets/voxels/tri.lod1.glb");
    CHECK(r["lods"][1]["file"] == "assets/voxels/tri.lod2.glb");
    CHECK(r["lods"][0]["triangles"].get<int>() < r["triangles"].get<int>());
    CHECK(r["lods"][0]["distance"].get<double>() < r["lods"][1]["distance"].get<double>());
    REQUIRE(r["meshRenderer"]["lods"].size() == 2);
    CHECK(r["meshRenderer"]["lods"][0]["mesh"] == "assets/voxels/tri.lod1.glb");
    CHECK(load_glb(p, "assets/voxels/tri.lod1.glb").data.triangle_count() ==
          std::size_t(r["lods"][0]["triangles"].get<int>()));
    CHECK(p.exists("assets/voxels/tri.lod2.glb"));
    CHECK(p.manifest()["assets"].contains("assets/voxels/tri.lod1.glb"));
    // fewer LODs the next time removes the file the last bake made
    p.ok("voxel.bake", args({{"lods", 1}}));
    CHECK(p.exists("assets/voxels/tri.lod1.glb"));
    CHECK_FALSE(p.exists("assets/voxels/tri.lod2.glb"));
}

TEST_CASE("voxel.bake: frames, layers, smooth and voxelSize") {
    AssetsProject p;
    VoxelDoc doc = three_cubes();
    doc.layers.push_back({"extra", false});
    doc.grids.push_back(VoxelGrid(4, 4, 4));
    doc.grid(0, 1).set(3, 3, 3, 2);
    write_doc(p, doc);
    // the hidden layer is left out by default, and baked when named
    CHECK(p.ok("voxel.bake", args({{"ambientOcclusion", false}}))["triangles"] == 36);
    CHECK(p.ok("voxel.bake", args({{"ambientOcclusion", false}, {"layers", {"extra"}}}))["triangles"] == 12);
    const Json both = p.ok("voxel.bake", args({{"ambientOcclusion", false}, {"layers", {"Layer 1", 1}}}));
    CHECK(both["triangles"] == 48);
    CHECK(both["layers"].size() == 2);
    CHECK(p.ok("voxel.bake", args({{"smooth", true}, {"smoothing", 0}}))["triangles"].get<int>() > 0);
    const Json big = p.ok("voxel.bake", args({{"voxelSize", 1.0}, {"ambientOcclusion", false}}));
    CHECK(big["bounds"]["size"][1].get<double>() == doctest::Approx(1.0));
}

TEST_CASE("voxel.bake: the same document gives the same bytes twice") {
    AssetsProject p;
    write_doc(p, checker());
    p.ok("voxel.bake", args({{"lods", 1}}));
    const std::string glb = read_all(p.file("assets/voxels/tri.glb")),
                      png = read_all(p.file("assets/voxels/tri.palette.png")),
                      lod = read_all(p.file("assets/voxels/tri.lod1.glb"));
    p.ok("voxel.bake", args({{"lods", 1}}));
    CHECK(read_all(p.file("assets/voxels/tri.glb")) == glb);
    CHECK(read_all(p.file("assets/voxels/tri.palette.png")) == png);
    CHECK(read_all(p.file("assets/voxels/tri.lod1.glb")) == lod);
    // a second project with the same document: the model without the source it carries is the same
    AssetsProject q;
    write_doc(q, checker());
    q.ok("voxel.bake", args({{"lods", 1}}));
    CHECK(without_source(read_all(q.file("assets/voxels/tri.glb")), "tri.glb") == without_source(glb, "tri.glb"));
    CHECK(read_all(q.file("assets/voxels/tri.palette.png")) == png);
}

TEST_CASE("voxel.bake: dryRun writes nothing, a stale bake is reported and baked again") {
    AssetsProject p;
    write_doc(p, three_cubes());
    const Json plan = p.ok("voxel.bake", args({{"dryRun", true}}));
    CHECK(plan["dryRun"] == true);
    CHECK(plan["written"] == false);
    CHECK(plan["triangles"].get<int>() > 0);
    CHECK_FALSE(p.exists("assets/voxels/tri.glb"));
    CHECK_FALSE(p.exists("assets/voxels/tri.palette.png"));
    CHECK_FALSE(p.exists("assets.json"));
    CHECK(voxel_bake_status(p.dir, kDoc).state == VoxelBakeState::Missing);

    p.ok("voxel.bake", args());
    CHECK(voxel_bake_status(p.dir, kDoc).state == VoxelBakeState::Fresh);
    VoxelDoc doc = three_cubes();
    doc.grid(0, 0).set(1, 1, 1, 3);
    write_doc(p, doc);
    const VoxelBakeStatus stale = voxel_bake_status(p.dir, kDoc);
    CHECK(stale.state == VoxelBakeState::Stale);
    CHECK(stale.output == "assets/voxels/tri.glb");
    // project.validate says so too (the recipe check)
    const ValidationReport report = validate_project(p.dir);
    bool found = false;
    for (const ValidationIssue& w : report.warnings) found = found || w.message.find("tri.glb") != std::string::npos;
    CHECK(found);
    p.ok("voxel.bake", args());
    CHECK(voxel_bake_status(p.dir, kDoc).state == VoxelBakeState::Fresh);
    // a file nothing baked is not replaced, unless overwrite
    write_all(p.file("assets/voxels/other.glb"), "x");
    write_doc(p, three_cubes(), "assets/voxels/other.voxel.json");
    auto refused = p.call("voxel.bake", {{"path", "assets/voxels/other.voxel.json"}});
    CHECK_FALSE(refused.ok);
    CHECK(refused.error.dump().find("overwrite") != std::string::npos);
    p.ok("voxel.bake", {{"path", "assets/voxels/other.voxel.json"}, {"overwrite", true}});
    CHECK(voxel_bake_status(p.dir, "assets/voxels/other.voxel.json").state == VoxelBakeState::Fresh);
    // assets.regenerate builds it again from the recipe
    VoxelDoc changed = three_cubes();
    changed.grid(0, 0).set(3, 3, 3, 1);
    write_doc(p, changed);
    CHECK(voxel_bake_status(p.dir, kDoc).state == VoxelBakeState::Stale);
    const Json regen = p.ok("assets.regenerate", {{"path", "assets/voxels/tri.glb"}});
    CHECK(regen.dump().find("error") == std::string::npos);
    CHECK(voxel_bake_status(p.dir, kDoc).state == VoxelBakeState::Fresh);
}

TEST_CASE("voxel.bake: errors name the pointer and say how to fix it") {
    AssetsProject p;
    write_doc(p, three_cubes());
    auto text = [&](Json a) {
        auto r = p.call("voxel.bake", a);
        CHECK_FALSE(r.ok);
        return r.error.dump();
    };
    CHECK(text(args({{"frame", 3}})).find("/frame") != std::string::npos);
    CHECK(text(args({{"layers", {"bodyy"}}})).find("/layers/0") != std::string::npos);
    CHECK(text(args({{"smoothing", 1}})).find("/smoothing") != std::string::npos);
    CHECK(text(args({{"smooth", true}, {"ambientOcclusion", true}})).find("/ambientOcclusion") != std::string::npos);
    CHECK(text(args({{"lods", 9}})).find("/lods") != std::string::npos);
    CHECK(text(args({{"voxelsize", 1}})).find("voxelSize") != std::string::npos);  // did you mean
    CHECK(text({{"path", "assets/voxels/trii.voxel.json"}}).find("tri.voxel.json") != std::string::npos);
    CHECK(text({{"path", "assets/voxels/tri.json"}}).find("/path") != std::string::npos);
    write_all(p.file("assets/voxels/bad.voxel.json"), "{\"format\": \"nope\"}");
    CHECK_FALSE(p.call("voxel.bake", {{"path", "assets/voxels/bad.voxel.json"}}).ok);
    write_doc(p, *make_voxel_doc({2, 2, 2}), "assets/voxels/empty.voxel.json");
    CHECK(text({{"path", "assets/voxels/empty.voxel.json"}}).find("no cells") != std::string::npos);
    CHECK_FALSE(p.exists("assets/voxels/empty.glb"));
    CHECK(voxel_bake_status(p.dir, "assets/voxels/bad.voxel.json").state == VoxelBakeState::Broken);
}

TEST_CASE("voxel.bake: a palette entry past the first row, and emission that does not split submeshes") {
    AssetsProject p;
    VoxelDoc doc = *make_voxel_doc({4, 4, 4});
    doc.palette[17] = {10, 20, 30, 255};
    doc.palette[35] = {40, 50, 60, 255};
    doc.palette[36] = {40, 50, 60, 255};
    doc.materials[17].roughness = 0.2f;  // a material of its own
    doc.materials[35].emissive = 0.5f;
    doc.materials[36].emissive = 0.9f;
    doc.grid(0, 0).set(0, 0, 0, 17);
    doc.grid(0, 0).set(2, 0, 0, 35);
    doc.grid(0, 0).set(0, 0, 2, 36);
    write_doc(p, doc);
    const Json r = p.ok("voxel.bake", args());
    const Image png = read_png(p.file("assets/voxels/tri.palette.png"));
    CHECK(get(png, 1, 1) == Rgba{10, 20, 30, 255});
    CHECK(get(png, 3, 2) == Rgba{40, 50, 60, 255});
    const GltfMesh m = load_glb(p, "assets/voxels/tri.glb");
    std::set<std::pair<int, int>> texels;
    for (std::size_t v = 0; v < m.data.vertex_count(); ++v)
        texels.insert({int(m.data.uvs[v * 2] * 16.0f), int(m.data.uvs[v * 2 + 1] * 16.0f)});
    CHECK(texels == std::set<std::pair<int, int>>{{1, 1}, {3, 2}, {4, 2}});
    CHECK(m.data.submeshes.size() == 2);  // entries 35 and 36 differ only in emission: one submesh
    REQUIRE(r["warnings"].size() == 1);
    const std::string w = r["warnings"][0].get<std::string>();
    CHECK(w.find("35, 36") != std::string::npos);
}

TEST_CASE("voxel.bake: a file made from another document is never replaced or deleted") {
    AssetsProject p;
    write_doc(p, checker(), "assets/voxels/tree.voxel.json");
    write_doc(p, checker(), "assets/voxels/tree.lod1.voxel.json");
    p.ok("voxel.bake", {{"path", "assets/voxels/tree.voxel.json"}, {"lods", 1}});
    // tree.lod1.voxel.json bakes to tree.lod1.glb, which tree.voxel.json made
    auto refused = p.call("voxel.bake", {{"path", "assets/voxels/tree.lod1.voxel.json"}});
    CHECK_FALSE(refused.ok);
    CHECK(refused.error.dump().find("tree.lod1.glb") != std::string::npos);
    // a foreign entry listed among the extras is left alone when the LOD count drops
    Json manifest = p.manifest();
    manifest["assets"]["assets/voxels/tree.glb"]["provenance"]["extras"].push_back("assets/voxels/keep.glb");
    write_all(p.file("assets.json"), manifest.dump(2));
    write_all(p.file("assets/voxels/keep.glb"), "x");
    p.ok("voxel.bake", {{"path", "assets/voxels/tree.voxel.json"}, {"lods", 0}});
    CHECK(p.exists("assets/voxels/keep.glb"));
    CHECK_FALSE(p.exists("assets/voxels/tree.lod1.glb"));
}

TEST_CASE("voxel.bake: project.validate warns about a lost bake file and an unrecorded .glb, not about a document "
          "never baked") {
    AssetsProject p;
    write_doc(p, three_cubes());
    auto warns = [&](const char* needle) {
        for (const ValidationIssue& w : validate_project(p.dir).warnings)
            if (w.file == kDoc && w.message.find(needle) != std::string::npos) return true;
        return false;
    };
    CHECK_FALSE(warns("bake"));
    CHECK_FALSE(warns(".glb"));
    p.ok("voxel.bake", args());
    CHECK_FALSE(warns("bake"));
    std::filesystem::remove(p.file("assets/voxels/tri.palette.png"));
    CHECK(warns("incomplete"));
    p.ok("voxel.bake", args());
    CHECK_FALSE(warns("incomplete"));
    write_all(p.file("assets.json"), "{\"assets\":{}}");
    CHECK(warns("not recorded"));
    write_all(p.file("assets/voxels/tri.glb"), "x");
    CHECK(voxel_bake_status(p.dir, kDoc).state == VoxelBakeState::Unrecorded);
    CHECK(warns("not recorded"));
}

TEST_CASE("voxel.bake: errors name the document, and list_voxel_documents ignores the case of the suffix") {
    AssetsProject p;
    write_doc(p, three_cubes());
    auto r = p.call("voxel.bake", args({{"frame", 3}}));
    CHECK_FALSE(r.ok);
    CHECK(r.error.dump().find("tri.voxel.json: /frame") != std::string::npos);
    r = p.call("voxel.bake", args({{"layers", {"bodyy"}}}));
    CHECK(r.error.dump().find("tri.voxel.json: /layers/0") != std::string::npos);
    write_doc(p, three_cubes(), "assets/voxels/Big.VOXEL.JSON");
    const auto list = list_voxel_documents(p.dir);
    CHECK(std::find(list.begin(), list.end(), "assets/voxels/Big.VOXEL.JSON") != list.end());
}

TEST_CASE("export bakes again a stale voxel document, and leaves one that was never baked") {
    TempDir tmp;
    const std::string dir = tmp.sub("game");
    auto created = create_project(dir, "2d-platformer");
    REQUIRE_MESSAGE(created.ok(), (created.ok() ? "" : created.error().to_string()));
    const std::string player = tmp.sub("fake_player/factoria_player");
    write_all(player, fake_player_script());
    write_all(std::filesystem::path(dir) / kDoc, dump_json(voxel_doc_to_json(three_cubes())));
    // an empty document that was never baked would fail a bake: export skips it
    write_all(std::filesystem::path(dir) / "assets/voxels/empty.voxel.json",
              dump_json(voxel_doc_to_json(*make_voxel_doc({2, 2, 2}))));
    REQUIRE(voxel_bake_status(dir, kDoc).state == VoxelBakeState::Missing);
    ExportOptions o;
    o.projectDir = dir;
    o.platform = "linux";
    o.outDir = tmp.sub("out");
    o.playerBinary = player;
    auto never = export_project(o);
    REQUIRE_MESSAGE(never.ok(), (never.ok() ? "" : never.error().to_string()));
    CHECK(voxel_bake_status(dir, kDoc).state == VoxelBakeState::Missing);
    CHECK_FALSE(std::filesystem::exists(std::filesystem::path(dir) / "assets/voxels/tri.glb"));

    // baked once, then edited: export makes it again
    REQUIRE(bake_voxel_document(dir, kDoc).ok());
    VoxelDoc edited = three_cubes();
    edited.grid(0, 0).set(1, 1, 1, 3);
    write_all(std::filesystem::path(dir) / kDoc, dump_json(voxel_doc_to_json(edited)));
    REQUIRE(voxel_bake_status(dir, kDoc).state == VoxelBakeState::Stale);
    o.outDir = tmp.sub("out2");
    auto r = export_project(o);
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    CHECK(voxel_bake_status(dir, kDoc).state == VoxelBakeState::Fresh);
    CHECK(std::filesystem::exists(tmp.path / "out2/game-linux/game/assets/voxels/tri.glb"));
    CHECK(std::filesystem::exists(tmp.path / "out2/game-linux/game/assets/voxels/tri.palette.png"));

    // baked, then emptied: the export fails and names the document
    VoxelDoc empty = *make_voxel_doc({4, 4, 4});
    write_all(std::filesystem::path(dir) / kDoc, dump_json(voxel_doc_to_json(empty)));
    o.outDir = tmp.sub("out3");
    auto bad = export_project(o);
    REQUIRE_FALSE(bad.ok());
    CHECK(bad.error().message.find("assets/voxels/tri.voxel.json") != std::string::npos);
}

TEST_CASE("voxel.bake: a document whose suffix is in capitals bakes next to its stem") {
    AssetsProject p;
    write_doc(p, three_cubes(), "assets/voxels/Big.VOXEL.JSON");
    p.ok("voxel.bake", Json{{"path", "assets/voxels/Big.VOXEL.JSON"}});
    CHECK(p.exists("assets/voxels/Big.glb"));
    CHECK(p.exists("assets/voxels/Big.palette.png"));
}
