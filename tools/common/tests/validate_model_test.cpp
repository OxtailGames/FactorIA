// assets.validate_model (docs/assets/ASSETS_IMPORT.md, "Checking a model file") and the findings assets.import adds as warnings.
// The validator itself is tested in fa_scene (engine/scene/tests/test_gltf_validate.cpp).
#include <doctest.h>

#include <cstring>
#include <string>

#include "asset_test_helpers.h"

using namespace fa;
using namespace fa::testing;

namespace {

// One triangle, positions then 16-bit indices in a base64 data URI. `goodIndices` false makes the last index 7 (three vertices).
std::string triangle(bool goodIndices, const std::string& extra = "") {
    const std::string data = goodIndices ? "AAAAAAAAAAAAAAAAAACAPwAAAAAAAAAAAAAAAAAAgD8AAAAAAAABAAIAAAA="
                                         : "AAAAAAAAAAAAAAAAAACAPwAAAAAAAAAAAAAAAAAAgD8AAAAAAAABAAcAAAA=";
    return R"({"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0]}],"nodes":[{"mesh":0}],
      "meshes":[{"primitives":[{"attributes":{"POSITION":0},"indices":1}]}],)" +
           extra +
           R"("bufferViews":[{"buffer":0,"byteOffset":0,"byteLength":36},{"buffer":0,"byteOffset":36,"byteLength":6}],
      "accessors":[{"bufferView":0,"componentType":5126,"count":3,"type":"VEC3","min":[0,0,0],"max":[1,1,0]},
                   {"bufferView":1,"componentType":5123,"count":3,"type":"SCALAR"}],
      "buffers":[{"byteLength":44,"uri":"data:application/octet-stream;base64,)" +
           data + R"("}]})";
}

bool has_finding(const Json& result, const std::string& code) {
    for (const Json& f : result["findings"])
        if (f["code"] == code) return true;
    return false;
}

}  // namespace

TEST_CASE("assets.validate_model: a clean file is ok, a broken one lists what to fix, and ignore silences a code") {
    AssetsProject p;
    write_all(p.file("assets/models/good.gltf"), triangle(true));
    write_all(p.file("assets/models/bad.gltf"), triangle(false));

    const Json good = p.ok("assets.validate_model", {{"path", "assets/models/good.gltf"}});
    CHECK(good["ok"] == true);
    CHECK(good["findings"].empty());
    CHECK(good["model"]["triangles"] == 1);

    const Json bad = p.ok("assets.validate_model", {{"path", "assets/models/bad.gltf"}});
    CHECK(bad["ok"] == false);
    CHECK(has_finding(bad, "index_out_of_range"));
    CHECK(bad["errors"] >= 1);
    for (const Json& f : bad["findings"]) {
        CHECK_FALSE(f["hint"].get<std::string>().empty());
        if (f.contains("samples")) CHECK(f["samples"].size() <= 6);
    }

    const Json quiet = p.ok("assets.validate_model",
                            {{"path", "assets/models/bad.gltf"}, {"ignore", Json::array({"index_out_of_range"})}});
    CHECK_FALSE(has_finding(quiet, "index_out_of_range"));
}

TEST_CASE("assets.validate_model: a missing file suggests the models there are, a wrong extension is refused") {
    AssetsProject p;
    write_all(p.file("assets/models/tree.glb"), "x");
    CommandResult r = p.call("assets.validate_model", {{"path", "assets/models/tre.glb"}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find("tree.glb") != std::string::npos);
    write_all(p.file("assets/models/a.obj"), "o");
    CHECK_FALSE(p.call("assets.validate_model", {{"path", "assets/models/a.obj"}}).ok);
    CHECK_FALSE(p.call("assets.validate_model", {{"path", "../outside.glb"}}).ok);
}

TEST_CASE("assets.validate_model: a file that is not glTF is a finding, not a failure of the command") {
    AssetsProject p;
    write_all(p.file("assets/models/junk.glb"), "this is not a model at all");
    const Json r = p.ok("assets.validate_model", {{"path", "assets/models/junk.glb"}});
    CHECK(r["ok"] == false);
    CHECK(has_finding(r, "unreadable"));
}

TEST_CASE("assets.import: the findings of a model come as warnings and in details.validate, a clean model has none") {
    AssetsProject p;
    write_all(p.tmp.path / "src/good.gltf", triangle(true));
    write_all(p.tmp.path / "src/unit.gltf", triangle(true, R"("materials":[{"name":"never used"}],)"));
    const Json good = p.ok("assets.import", {{"source", (p.tmp.path / "src/good.gltf").string()}});
    CHECK_FALSE(good.contains("warnings"));
    CHECK_FALSE(good["details"].contains("validate"));

    // an unused material is an info finding: in details.validate, not a warning
    const Json info = p.ok("assets.import", {{"source", (p.tmp.path / "src/unit.gltf").string()}});
    CHECK_FALSE(info.contains("warnings"));
    REQUIRE(info["details"].contains("validate"));
    CHECK(info["details"]["validate"]["infos"] >= 1);

    // a broken one is brought in, with the findings as warnings and in details.validate
    write_all(p.tmp.path / "src/bad.gltf", triangle(false));
    const Json bad = p.ok("assets.import", {{"source", (p.tmp.path / "src/bad.gltf").string()}});
    CHECK(has_warning(bad, "assets.validate_model index_out_of_range"));
    CHECK(has_warning(bad, "Fix:"));
    CHECK(bad["details"]["validate"]["errors"] >= 1);
}

namespace {

// The triangle with its buffer in an external file: 36 bytes of positions then 3 indices (plus padding to 44).
std::string external_triangle(const std::string& uri, std::size_t declared = 44) {
    std::string j = triangle(true);
    const std::size_t a = j.find("\"uri\":\"");
    const std::size_t b = j.find('"', a + 7) + 0;
    (void)b;
    const std::size_t end = j.find('"', a + 7);
    j.replace(a, end - a + 1, "\"uri\":\"" + uri + "\"");
    const std::size_t n = j.find("\"byteLength\":44");
    j.replace(n, 15, "\"byteLength\":" + std::to_string(declared));
    return j;
}

std::string triangle_bin(std::uint16_t lastIndex) {
    std::string b(44, '\0');
    const float pos[9] = {0, 0, 0, 1, 0, 0, 0, 1, 0};
    std::memcpy(b.data(), pos, 36);
    const std::uint16_t idx[3] = {0, 1, lastIndex};
    std::memcpy(b.data() + 36, idx, 6);
    return b;
}

}  // namespace

TEST_CASE("assets.validate_model: an external .bin is read, and a short, missing or too big one says which") {
    AssetsProject p;
    write_all(p.file("assets/models/ext.gltf"), external_triangle("ext.bin"));
    // no .bin yet
    const Json missing = p.ok("assets.validate_model", {{"path", "assets/models/ext.gltf"}});
    CHECK(has_finding(missing, "buffer_missing"));
    CHECK(missing["findings"][0]["message"].get<std::string>().find("Missing: 'ext.bin'") != std::string::npos);

    // a good one, then one with an index past the vertices, found through the .bin
    write_all(p.file("assets/models/ext.bin"), triangle_bin(2));
    const Json good = p.ok("assets.validate_model", {{"path", "assets/models/ext.gltf"}});
    CHECK(good["ok"] == true);
    write_all(p.file("assets/models/ext.bin"), triangle_bin(9));
    CHECK(has_finding(p.ok("assets.validate_model", {{"path", "assets/models/ext.gltf"}}), "index_out_of_range"));

    // a .bin shorter than the file says
    write_all(p.file("assets/models/ext.bin"), std::string(20, '\0'));
    const Json shortBin = p.ok("assets.validate_model", {{"path", "assets/models/ext.gltf"}});
    REQUIRE(has_finding(shortBin, "buffer_missing"));
    CHECK(shortBin["findings"][0]["message"].get<std::string>().find("holds 20 bytes") != std::string::npos);

    // a .bin over the project's file limit is named as too big, not as missing
    write_all(p.file("factoria.json"), R"({"name":"t","importLimits":{"maxFileBytes":3000}})");
    write_all(p.file("assets/models/ext.gltf"), external_triangle("big.bin"));
    write_all(p.file("assets/models/big.bin"), std::string(5000, '\0'));
    const Json big = p.ok("assets.validate_model", {{"path", "assets/models/ext.gltf"}});
    REQUIRE(has_finding(big, "buffer_missing"));
    const std::string message = big["findings"][0]["message"].get<std::string>();
    CHECK(message.find("maxFileBytes") != std::string::npos);
    CHECK(message.find("Missing") == std::string::npos);
}

TEST_CASE("assets.validate_model: several buffers naming one .bin share one read, and a refusal is the same for each") {
    AssetsProject p;
    // Positions in buffer 0, indices in buffer 1: both are "ext.bin".
    const std::string twoBuffers =
        R"({"asset":{"version":"2.0"},"scene":0,"scenes":[{"nodes":[0]}],"nodes":[{"mesh":0}],
      "meshes":[{"primitives":[{"attributes":{"POSITION":0},"indices":1}]}],
      "bufferViews":[{"buffer":0,"byteOffset":0,"byteLength":36},{"buffer":1,"byteOffset":36,"byteLength":6}],
      "accessors":[{"bufferView":0,"componentType":5126,"count":3,"type":"VEC3","min":[0,0,0],"max":[1,1,0]},
                   {"bufferView":1,"componentType":5123,"count":3,"type":"SCALAR"}],
      "buffers":[{"byteLength":44,"uri":"ext.bin"},{"byteLength":44,"uri":"ext.bin"}]})";
    write_all(p.file("assets/models/two.gltf"), twoBuffers);
    write_all(p.file("assets/models/ext.bin"), triangle_bin(2));
    const Json good = p.ok("assets.validate_model", {{"path", "assets/models/two.gltf"}});
    CHECK(good["ok"] == true);
    CHECK_FALSE(has_finding(good, "buffer_missing"));
    write_all(p.file("assets/models/ext.bin"), triangle_bin(9));
    CHECK(has_finding(p.ok("assets.validate_model", {{"path", "assets/models/two.gltf"}}), "index_out_of_range"));

    // A .bin over the project's limit is refused once and the answer is given to each buffer that names it.
    write_all(p.file("factoria.json"), R"({"name":"t","importLimits":{"maxFileBytes":3000}})");
    write_all(p.file("assets/models/ext.bin"), std::string(5000, '\0'));
    const Json big = p.ok("assets.validate_model", {{"path", "assets/models/two.gltf"}});
    // The validator groups a code: one finding that counts both buffers, with the reason of the refusal.
    int refused = 0;
    for (const Json& f : big["findings"])
        if (f["code"] == "buffer_missing" && f["message"].get<std::string>().find("maxFileBytes") != std::string::npos)
            refused += f.contains("count") ? f["count"].get<int>() : 1;
    CHECK(refused == 2);
}

TEST_CASE("assets.import: the .bin next to a model is checked too, from the files the import writes") {
    AssetsProject p;
    write_all(p.tmp.path / "src/ext.gltf", external_triangle("ext.bin"));
    write_all(p.tmp.path / "src/ext.bin", triangle_bin(9));
    const Json r = p.ok("assets.import", {{"source", (p.tmp.path / "src/ext.gltf").string()}});
    CHECK(has_warning(r, "assets.validate_model index_out_of_range"));
    CHECK(r["details"]["validate"]["errors"] >= 1);

    write_all(p.tmp.path / "src/ok.gltf", external_triangle("ok.bin"));
    write_all(p.tmp.path / "src/ok.bin", triangle_bin(2));
    const Json clean = p.ok("assets.import", {{"source", (p.tmp.path / "src/ok.gltf").string()}});
    CHECK_FALSE(clean.contains("warnings"));
}
