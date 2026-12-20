// assets.bake_stack: a voxel document or a glTF model turned into the slice sheet of a SpriteStack (docs/assets/ASSETS_BAKE_STACK.md).
// No GPU is needed, so every case runs everywhere.
#include <doctest.h>

#include <cstdint>
#include <cstring>
#include <filesystem>
#include <string>
#include <vector>

#include "asset_test_helpers.h"
#include "fa/core/fs.h"
#include "fa/core/strings.h"
#include "fa/scene/voxel_doc.h"

using namespace fa;
using namespace fa::testing;

namespace {

void put_doc(const AssetsProject& p, const std::string& rel, const VoxelDoc& doc) {
    REQUIRE(fs::write_text(p.dir + "/" + rel, voxel_doc_to_json(doc).dump()).ok());
}

// 2 x 3 x 2: slice 0 is a full red square, slice 1 has one green voxel at (1, 1, 0), slice 2 one at (0, 2, 1).
VoxelDoc crate_doc() {
    VoxelDoc d = make_voxel_doc({2, 3, 2}).value();
    d.palette[1] = VoxelColor{255, 0, 0, 255};
    d.palette[2] = VoxelColor{0, 255, 0, 255};
    for (int z = 0; z < 2; ++z)
        for (int x = 0; x < 2; ++x) d.grid(0, 0).set(x, 0, z, 1);
    d.grid(0, 0).set(1, 1, 0, 2);
    d.grid(0, 0).set(0, 2, 1, 2);
    return d;
}

std::string message(const CommandResult& r) {
    return r.error.value("message", std::string()) + " " + r.error.value("hint", std::string());
}

const char* kSheet = "assets/sprites/crate.stack.png";

Json crate_args() { return Json{{"voxel", "assets/voxels/crate.voxel.json"}, {"out", kSheet}}; }

std::string cube_gltf() {
    std::vector<std::uint8_t> bytes(96 + 72);
    float pos[24];
    for (int i = 0; i < 8; ++i) {
        pos[i * 3] = float(i & 1);
        pos[i * 3 + 1] = float((i >> 1) & 1);
        pos[i * 3 + 2] = float((i >> 2) & 1);
    }
    std::memcpy(bytes.data(), pos, sizeof pos);
    const int quads[6][4] = {{0, 4, 6, 2}, {1, 3, 7, 5}, {0, 1, 5, 4}, {2, 6, 7, 3}, {0, 2, 3, 1}, {4, 5, 7, 6}};
    std::uint16_t idx[36];
    int n = 0;
    for (const auto& q : quads) {
        for (int i : {0, 1, 2, 0, 2, 3}) idx[n++] = std::uint16_t(q[i]);
    }
    std::memcpy(bytes.data() + 96, idx, sizeof idx);
    return R"({"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0]}],"nodes":[{"mesh":0}],
      "meshes":[{"primitives":[{"attributes":{"POSITION":0},"indices":1}]}],
      "buffers":[{"byteLength":168,"uri":"data:application/octet-stream;base64,)" +
           base64_encode(bytes.data(), bytes.size()) + R"("}],
      "bufferViews":[{"buffer":0,"byteOffset":0,"byteLength":96,"target":34962},
                     {"buffer":0,"byteOffset":96,"byteLength":72,"target":34963}],
      "accessors":[{"bufferView":0,"componentType":5126,"count":8,"type":"VEC3","min":[0,0,0],"max":[1,1,1]},
                   {"bufferView":1,"componentType":5123,"count":36,"type":"SCALAR"}]})";
}

}  // namespace

TEST_CASE("assets.bake_stack: a 2x3x2 document is a 3-cell sheet with the exact pixels") {
    AssetsProject p;
    put_doc(p, "assets/voxels/crate.voxel.json", crate_doc());
    const Json r = p.ok("assets.bake_stack", crate_args());
    CHECK(r["sheet"]["slices"] == 3);
    CHECK(r["sheet"]["columns"] == 3);
    CHECK(r["sheet"]["rows"] == 1);
    CHECK(r["sheet"]["width"] == 6);
    CHECK(r["sheet"]["height"] == 2);
    CHECK(r["size"] == Json::array({2, 3, 2}));
    const Image img = read_png(p.file(kSheet));
    REQUIRE(img.width == 6);
    REQUIRE(img.height == 2);
    const Rgba red{255, 0, 0, 255}, green{0, 255, 0, 255}, none{0, 0, 0, 0};
    // Cell k holds the layer y = k: x across, z down (+Z is the bottom row).
    for (int z = 0; z < 2; ++z)
        for (int x = 0; x < 2; ++x) CHECK(get(img, x, z) == red);
    CHECK(get(img, 2, 0) == none);
    CHECK(get(img, 3, 0) == green);
    CHECK(get(img, 2, 1) == none);
    CHECK(get(img, 3, 1) == none);
    CHECK(get(img, 4, 0) == none);
    CHECK(get(img, 5, 0) == none);
    CHECK(get(img, 4, 1) == green);
    CHECK(get(img, 5, 1) == none);
    CHECK_FALSE(p.exists("assets/sprites/crate.stack_n.png"));
}

TEST_CASE("assets.bake_stack: columns and cellSize lay the cells out left to right, top to bottom, scaled by nearest "
          "neighbour") {
    AssetsProject p;
    put_doc(p, "assets/voxels/crate.voxel.json", crate_doc());
    Json a = crate_args();
    a["columns"] = 2;
    a["cellSize"] = 2;
    const Json r = p.ok("assets.bake_stack", a);
    CHECK(r["sheet"]["width"] == 8);
    CHECK(r["sheet"]["height"] == 8);
    const Image img = read_png(p.file(kSheet));
    REQUIRE(img.width == 8);
    REQUIRE(img.height == 8);
    // Cell 2 (the third slice) is at column 0 of row 1: its green voxel (0, 2, 1) covers x 0..1, y 4 + (2..3).
    CHECK(get(img, 0, 6) == Rgba{0, 255, 0, 255});
    CHECK(get(img, 1, 7) == Rgba{0, 255, 0, 255});
    CHECK(get(img, 2, 6) == Rgba{});
    // Cell 1: the green voxel (1, 1, 0) covers x 4 + (2..3), y 0..1.
    CHECK(get(img, 6, 1) == Rgba{0, 255, 0, 255});
    CHECK(get(img, 4, 0) == Rgba{});
}

TEST_CASE("assets.bake_stack: the normal sheet is tangent space, +y up the picture, from the exposed faces") {
    AssetsProject p;
    put_doc(p, "assets/voxels/crate.voxel.json", crate_doc());
    Json a = crate_args();
    a["normals"] = true;
    const Json r = p.ok("assets.bake_stack", a);
    CHECK(r["normalMap"] == "assets/sprites/crate.stack_n.png");
    const Image n = read_png(p.file("assets/sprites/crate.stack_n.png"));
    REQUIRE(n.width == 6);
    REQUIRE(n.height == 2);
    // Slice 0, voxel (0, 0, 0): top, -x and up the picture exposed: (-1, 1, 1) / sqrt 3.
    CHECK(get(n, 0, 0) == Rgba{54, 201, 201, 255});
    // (1, 0, 1): top, +x and down the picture: (1, -1, 1) / sqrt 3. (0, 0, 1): (-1, -1, 1) / sqrt 3.
    CHECK(get(n, 1, 1) == Rgba{201, 54, 201, 255});
    CHECK(get(n, 0, 1) == Rgba{54, 54, 201, 255});
    // (1, 0, 0) has a voxel above it: only its +x and up-the-picture sides show, (1, 1, 0) / sqrt 2, no z.
    CHECK(get(n, 1, 0) == Rgba{218, 218, 128, 255});
    // The lone voxel of slice 1 shows the top and three sides that cancel out: flat. So does an empty one.
    CHECK(get(n, 3, 0) == Rgba{128, 128, 255, 255});
    CHECK(get(n, 2, 0) == Rgba{128, 128, 255, 255});
    CHECK(p.exists(kSheet));
}

TEST_CASE("assets.bake_stack: a procedural cube model becomes `slices` solid cells") {
    AssetsProject p;
    REQUIRE(fs::write_text(p.dir + "/assets/models/cube.gltf", cube_gltf()).ok());
    const Json r = p.ok("assets.bake_stack", Json{{"model", "assets/models/cube.gltf"}, {"slices", 4}});
    CHECK(r["sheet"]["path"] == "assets/sprites/cube.stack.png");
    CHECK(r["sheet"]["slices"] == 4);
    CHECK(r["sheet"]["width"] == 16);
    CHECK(r["sheet"]["height"] == 4);
    CHECK(r["size"] == Json::array({4, 4, 4}));
    const Image img = read_png(p.file("assets/sprites/cube.stack.png"));
    REQUIRE(img.width == 16);
    REQUIRE(img.height == 4);
    for (int y = 0; y < 4; ++y)
        for (int x = 0; x < 16; ++x) CHECK(get(img, x, y).a == 255);
}

TEST_CASE("assets.bake_stack: the prefab sets spacing, size and a collider from the base slice") {
    AssetsProject p;
    VoxelDoc d = make_voxel_doc({4, 2, 2}).value();
    d.palette[1] = VoxelColor{10, 20, 30, 255};
    for (int y = 0; y < 2; ++y)
        for (int z = 0; z < 2; ++z)
            for (int x = 0; x < 4; ++x) d.grid(0, 0).set(x, y, z, 1);
    put_doc(p, "assets/voxels/slab.voxel.json", d);
    const Json r = p.ok("assets.bake_stack", Json{{"voxel", "assets/voxels/slab.voxel.json"},
                                                  {"cellSize", 2},
                                                  {"normals", true},
                                                  {"pixelsPerUnit", 4},
                                                  {"prefab", true}});
    CHECK(r["prefab"] == "assets/sprites/slab.stack.prefab.json");
    const Json prefab = parse_json(read_all(p.file("assets/sprites/slab.stack.prefab.json")), "prefab").value();
    CHECK(prefab["format"] == "factoria.prefab/1");
    const Json& c = prefab["entity"]["components"];
    const Json& s = c["SpriteStack"];
    CHECK(s["texture"] == "assets/sprites/slab.stack.png");
    CHECK(s["normalMap"] == "assets/sprites/slab.stack_n.png");
    CHECK(s["slices"] == 2);
    CHECK(s["columns"] == 2);
    CHECK(s["lit"] == true);
    CHECK(s["spacing"].get<double>() == doctest::Approx(0.5));  // one voxel = 2 px = 0.5 units
    CHECK(s["size"][0].get<double>() == doctest::Approx(2.0));  // 8 px wide
    CHECK(s["size"][1].get<double>() == doctest::Approx(1.0));  // 4 px deep
    CHECK(c["Collider2D"]["shape"] == "box");
    CHECK(c["Collider2D"]["size"][0].get<double>() == doctest::Approx(2.0));
    CHECK(c["Collider2D"]["size"][1].get<double>() == doctest::Approx(1.0));
    CHECK(c["Collider2D"]["offset"][0].get<double>() == doctest::Approx(0.0));
    CHECK(c["Collider2D"]["offset"][1].get<double>() ==
          doctest::Approx(0.5));  // the box is the whole cell: its centre is 2 px up

    // A footprint that does not fill its box (corners cut) is round: auto picks a circle.
    VoxelDoc disc = make_voxel_doc({4, 1, 4}).value();
    disc.palette[1] = VoxelColor{1, 2, 3, 255};
    for (int z = 0; z < 4; ++z)
        for (int x = 0; x < 4; ++x)
            if (!((x == 0 || x == 3) && (z == 0 || z == 3))) disc.grid(0, 0).set(x, 0, z, 1);
    put_doc(p, "assets/voxels/disc.voxel.json", disc);
    p.ok("assets.bake_stack", Json{{"voxel", "assets/voxels/disc.voxel.json"}, {"prefab", true}});
    const Json round = parse_json(read_all(p.file("assets/sprites/disc.stack.prefab.json")), "prefab").value();
    const Json& col = round["entity"]["components"]["Collider2D"];
    CHECK(col["shape"] == "circle");
    CHECK(col["radius"].get<double>() == doctest::Approx(2.0));
}

TEST_CASE("assets.bake_stack: dryRun writes nothing") {
    AssetsProject p;
    put_doc(p, "assets/voxels/crate.voxel.json", crate_doc());
    Json a = crate_args();
    a["dryRun"] = true;
    a["normals"] = true;
    a["prefab"] = true;
    const Json r = p.ok("assets.bake_stack", a);
    CHECK(r["written"] == false);
    CHECK(r["sheet"]["width"] == 6);
    CHECK_FALSE(p.exists(kSheet));
    CHECK_FALSE(p.exists("assets/sprites/crate.stack_n.png"));
    CHECK_FALSE(p.exists("assets/sprites/crate.stack.prefab.json"));
    CHECK_FALSE(p.exists("assets.json"));
}

TEST_CASE("assets.bake_stack: the same input gives the same bytes; an existing sheet needs overwrite; regenerate "
          "follows the document") {
    AssetsProject p;
    put_doc(p, "assets/voxels/crate.voxel.json", crate_doc());
    p.ok("assets.bake_stack", crate_args());
    const std::string first = without_source(read_all(p.file(kSheet)), kSheet);
    const CommandResult again = p.call("assets.bake_stack", crate_args());
    CHECK_FALSE(again.ok);
    CHECK(message(again).find("overwrite") != std::string::npos);
    Json a = crate_args();
    a["overwrite"] = true;
    p.ok("assets.bake_stack", a);
    CHECK(without_source(read_all(p.file(kSheet)), kSheet) == first);

    // The document changes: assets.regenerate runs the recipe and the sheet follows.
    VoxelDoc d = crate_doc();
    d.palette[1] = VoxelColor{0, 0, 255, 255};
    put_doc(p, "assets/voxels/crate.voxel.json", d);
    p.ok("assets.regenerate", Json{{"path", kSheet}});
    const Image img = read_png(p.file(kSheet));
    CHECK(get(img, 0, 0) == Rgba{0, 0, 255, 255});
}

TEST_CASE("assets.bake_stack: both or neither of voxel and model, and a wrong slices, say what to do") {
    AssetsProject p;
    put_doc(p, "assets/voxels/crate.voxel.json", crate_doc());
    CommandResult r = p.call("assets.bake_stack",
                             Json{{"voxel", "assets/voxels/crate.voxel.json"}, {"model", "assets/models/a.glb"}});
    REQUIRE_FALSE(r.ok);
    CHECK(message(r).find("/model") != std::string::npos);
    CHECK(message(r).find("both") != std::string::npos);
    CHECK(message(r).find("exactly one") != std::string::npos);
    r = p.call("assets.bake_stack", Json::object());
    REQUIRE_FALSE(r.ok);
    CHECK(message(r).find("/voxel") != std::string::npos);
    CHECK(message(r).find("neither") != std::string::npos);
    CHECK(message(r).find("exactly one") != std::string::npos);
    Json a = crate_args();
    a["slices"] = 5;
    r = p.call("assets.bake_stack", a);
    REQUIRE_FALSE(r.ok);
    CHECK(message(r).find("/slices") != std::string::npos);
    CHECK(message(r).find("voxel.resize") != std::string::npos);
    a = crate_args();
    a["cellSizee"] = 2;
    r = p.call("assets.bake_stack", a);
    REQUIRE_FALSE(r.ok);
    CHECK(message(r).find("cellSize") != std::string::npos);
    CHECK_FALSE(p.exists(kSheet));
}

TEST_CASE(
    "assets.bake_stack: the sheet limits, a frame out of range and a bad model are errors that name the argument") {
    AssetsProject p;
    // 32 x 256 x 32 voxels at 16 pixels: cells of 512 x 512, 256 slices.
    VoxelDoc big = make_voxel_doc({32, 256, 32}).value();
    big.palette[1] = VoxelColor{255, 0, 0, 255};
    big.grid(0, 0).set(0, 0, 0, 1);
    put_doc(p, "assets/voxels/big.voxel.json", big);
    Json a = Json{{"voxel", "assets/voxels/big.voxel.json"}, {"cellSize", 16}, {"columns", 32}};
    CommandResult r = p.call("assets.bake_stack", a);  // 16384 x 4096 = 64 million pixels
    REQUIRE_FALSE(r.ok);
    CHECK(message(r).find("/cellSize") != std::string::npos);
    CHECK(message(r).find("million pixels") != std::string::npos);
    a["columns"] = 256;  // 131072 pixels wide
    r = p.call("assets.bake_stack", a);
    REQUIRE_FALSE(r.ok);
    CHECK(message(r).find("/cellSize") != std::string::npos);
    CHECK(message(r).find("16384") != std::string::npos);

    put_doc(p, "assets/voxels/crate.voxel.json", crate_doc());
    a = crate_args();
    a["frame"] = 3;
    r = p.call("assets.bake_stack", a);
    REQUIRE_FALSE(r.ok);
    CHECK(message(r).find("/frame") != std::string::npos);
    CHECK(message(r).find("frame(s)") != std::string::npos);

    REQUIRE(fs::write_text(p.dir + "/assets/models/bad.glb", "not a model").ok());
    r = p.call("assets.bake_stack", Json{{"model", "assets/models/bad.glb"}});
    REQUIRE_FALSE(r.ok);
    CHECK(message(r).find("/model") != std::string::npos);
}

TEST_CASE("assets.bake_stack: arguments with no effect and a columns beyond the slices warn; an existing prefab hint "
          "says overwrite replaces it all") {
    AssetsProject p;
    REQUIRE(fs::write_text(p.dir + "/assets/models/cube.gltf", cube_gltf()).ok());
    Json r = p.ok("assets.bake_stack", Json{{"model", "assets/models/cube.gltf"},
                                            {"slices", 4},
                                            {"frame", 2},
                                            {"pixelsPerUnit", 8},
                                            {"columns", 9},
                                            {"dryRun", true}});
    std::string all = r["warnings"].dump();
    CHECK(all.find("`frame` 2 is ignored") != std::string::npos);
    CHECK(all.find("`pixelsPerUnit` is ignored without `prefab`") != std::string::npos);
    CHECK(all.find("`columns` 9 is more than the 4 slices") != std::string::npos);

    put_doc(p, "assets/voxels/crate.voxel.json", crate_doc());
    Json a = crate_args();
    a["prefab"] = true;
    p.ok("assets.bake_stack", a);
    std::filesystem::remove(std::filesystem::path(fs::path_from_utf8(p.dir)) / kSheet);  // the prefab stays
    const CommandResult again = p.call("assets.bake_stack", a);
    REQUIRE_FALSE(again.ok);
    CHECK(message(again).find("including what was changed in it by hand") != std::string::npos);
}

namespace {

// cube_gltf() with an embedded picture that cannot be decoded (a data URI of 9 bytes of text), owned by a material. `drawn` says whether
// the cube is drawn with that material (else with a plain second one, and the picture's owner has no submesh).
std::string cube_with_bad_embedded_picture(bool drawn) {
    std::string g = cube_gltf();
    const std::string prim = R"("indices":1})";
    const std::string textured =
        R"({"pbrMetallicRoughness":{"baseColorFactor":[1,0,0,1],"baseColorTexture":{"index":0}}})";
    const std::string plain = R"({"pbrMetallicRoughness":{"baseColorFactor":[1,0,0,1]}})";
    g.replace(g.find(prim), prim.size(), R"("indices":1,"material":0})");
    g.insert(g.rfind('}'), std::string(R"(,"materials":[)") +
                               (drawn ? textured + "," + plain : plain + "," + textured) + "]" +
                               R"(,"textures":[{"source":0}],"images":[{"uri":"data:image/png;base64,bm90YXBuZyEh"}])");
    return g;
}

}  // namespace

TEST_CASE(
    "assets.bake_stack: an embedded picture that cannot be decoded warns only when a submesh would have used it") {
    AssetsProject p;
    // The cube is drawn with the material that owns the picture: its colour is baked instead, and the report says so.
    REQUIRE(fs::write_text(p.dir + "/assets/models/used.gltf", cube_with_bad_embedded_picture(true)).ok());
    Json r = p.ok("assets.bake_stack", Json{{"model", "assets/models/used.gltf"}, {"slices", 4}, {"dryRun", true}});
    REQUIRE(r.contains("warnings"));
    CHECK(r["warnings"].dump().find("was not decoded") != std::string::npos);
    // The picture belongs to a material no submesh is drawn with: nothing is lost, no warning about it.
    REQUIRE(fs::write_text(p.dir + "/assets/models/unused.gltf", cube_with_bad_embedded_picture(false)).ok());
    r = p.ok("assets.bake_stack", Json{{"model", "assets/models/unused.gltf"}, {"slices", 4}, {"dryRun", true}});
    CHECK((!r.contains("warnings") || r["warnings"].dump().find("was not decoded") == std::string::npos));
}
