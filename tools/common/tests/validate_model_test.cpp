// assets.validate_model (docs/assets/ASSETS_IMPORT.md, "Checking a model file") and the findings assets.import adds as warnings.
// The validator itself is tested in fa_scene (engine/scene/tests/test_gltf_validate.cpp).
#include <doctest.h>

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
      "meshes":[{"primitives":[{"attributes":{"POSITION":0},"indices":1}]}],)" + extra +
           R"("bufferViews":[{"buffer":0,"byteOffset":0,"byteLength":36},{"buffer":0,"byteOffset":36,"byteLength":6}],
      "accessors":[{"bufferView":0,"componentType":5126,"count":3,"type":"VEC3","min":[0,0,0],"max":[1,1,0]},
                   {"bufferView":1,"componentType":5123,"count":3,"type":"SCALAR"}],
      "buffers":[{"byteLength":44,"uri":"data:application/octet-stream;base64,)" + data + R"("}]})";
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

    // a broken one: the import either refuses it (and says why) or brings it with the findings as warnings
    write_all(p.tmp.path / "src/bad.gltf", triangle(false));
    CommandResult bad = p.call("assets.import", {{"source", (p.tmp.path / "src/bad.gltf").string()}});
    if (bad.ok) {
        CHECK(has_warning(bad.result, "assets.validate_model index_out_of_range"));
        CHECK(has_warning(bad.result, "Fix:"));
        CHECK(bad.result["details"]["validate"]["errors"] >= 1);
    } else {
        CHECK_FALSE(bad.error["message"].get<std::string>().empty());
    }
}
