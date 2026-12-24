// material.toon and the stock toon material (docs/SHADERS.md, "Toon"): what it writes, its teaching errors, and the
// snippet compiled by the real sokol-shdc for every dialect (skipped with a message where none is installed).
#include <doctest.h>

#include <algorithm>
#include <filesystem>

#include "fa/tooling/shaders.h"
#include "fa/tooling/tooling.h"
#include "fa_test_paths.h"  // FA_REPO_ROOT
#include "test_helpers.h"
#include "toon_material.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

struct ToonProject {
    testing::TempDir dir;
    CommandRegistry registry;
    ToonProject() { assets_detail::register_toon_material_command(registry, dir.str()); }
    CommandResult call(const char* args) { return registry.call("material.toon", Json::parse(args)); }
    stdfs::path file(const char* rel) const { return dir.path / rel; }
    void image(const char* rel) {
        stdfs::create_directories(file(rel).parent_path());
        stdfs::copy_file(stdfs::path(FA_REPO_ROOT) / "engine/render/tests/data/materials/textures/white.png",
                         file(rel));
    }
};

std::string without_cr(std::string s) {
    s.erase(std::remove(s.begin(), s.end(), '\r'), s.end());
    return s;
}

}  // namespace

TEST_CASE("material.toon writes the material and the stock snippet, and keeps what the project edited") {
    ToonProject p;
    p.image("textures/shade.png");
    auto made = p.call(R"({"path":"materials/hero.material.json","outline":"screen",
        "params":{"shadingToony":0.95,"outlineWidth":0.004,"outlineColor":[0.1,0,0,1]},
        "textures":{"shadeTex":"textures/shade.png"}})");
    INFO(made.error.dump());
    REQUIRE(made.ok);
    CHECK(made.result["written"].size() == 2);
    CHECK(without_cr(testing::read_all(p.file("shaders/stock_toon.surface.glsl"))) ==
          *assets_detail::toon_shader_source());

    const MaterialParse parsed = read_material(p.dir.str(), "materials/hero.material.json");
    INFO((parsed.ok() ? std::string() : parsed.errors.front().message));
    REQUIRE(parsed.ok());
    const Json doc = Json::parse(testing::read_all(p.file("materials/hero.material.json")));
    CHECK(doc["lighting"] == "custom");
    CHECK(doc["outline"] == "screen");
    CHECK(doc["params"]["shadingToony"]["default"] == 0.95);
    CHECK(doc["params"]["outlineWidth"]["default"] == 0.004);
    CHECK(doc["textures"]["shadeTex"]["default"] == "textures/shade.png");
    CHECK_FALSE(doc["textures"].contains("outlineMask"));
    CHECK_FALSE(doc.contains("alphaMode"));

    auto again = p.call(R"({"path":"materials/hero.material.json"})");
    CHECK_FALSE(again.ok);
    CHECK(again.error["code"] == "exists");

    testing::write_all(p.file("shaders/stock_toon.surface.glsl"),
                       "void surface(in SurfaceInput i, inout Surface s) {}\n"
                       "vec3 lighting(in SurfaceInput i, in Surface s) { return s.albedo; }\n");
    auto second = p.call(R"({"path":"materials/coat.material.json","alphaMode":"clip","doubleSided":true,
                             "params":{"alphaCutoff":0.3}})");
    INFO(second.error.dump());
    REQUIRE(second.ok);
    CHECK(second.result["written"].size() == 1);
    REQUIRE(second.result.contains("warnings"));
    CHECK(testing::read_all(p.file("shaders/stock_toon.surface.glsl")).find("return s.albedo") != std::string::npos);
    const Json coat = Json::parse(testing::read_all(p.file("materials/coat.material.json")));
    CHECK(coat["alphaMode"] == "clip");
    CHECK(coat["doubleSided"] == true);
    CHECK_FALSE(coat.contains("outline"));
}

TEST_CASE("material.toon errors say where and what, and leave no file behind") {
    ToonProject p;
    auto typo = p.call(R"({"path":"materials/a.material.json","params":{"shadingTony":0.5}})");
    CHECK_FALSE(typo.ok);
    CHECK(typo.error.dump().find("/params/shadingTony") != std::string::npos);
    CHECK(typo.error.dump().find("shadingToony") != std::string::npos);

    auto slot = p.call(R"({"path":"materials/a.material.json","textures":{"matcap":"x.png"}})");
    CHECK_FALSE(slot.ok);
    CHECK(slot.error.dump().find("matcapTex") != std::string::npos);

    auto orphan = p.call(R"({"path":"materials/a.material.json","params":{"outlineWidth":0.01}})");
    CHECK_FALSE(orphan.ok);
    CHECK(orphan.error.dump().find("/params/outlineWidth") != std::string::npos);

    auto range = p.call(R"({"path":"materials/a.material.json","params":{"shadingToony":4}})");
    CHECK_FALSE(range.ok);
    CHECK(range.error.dump().find("shadingToony") != std::string::npos);

    auto missing = p.call(R"({"path":"materials/a.material.json","textures":{"rimTex":"textures/none.png"}})");
    CHECK_FALSE(missing.ok);
    CHECK(missing.error.dump().find("textures/none.png") != std::string::npos);

    auto extension = p.call(R"({"path":"materials/a.json"})");
    CHECK_FALSE(extension.ok);

    CHECK_FALSE(stdfs::exists(p.file("materials/a.material.json")));
    CHECK_FALSE(stdfs::exists(p.file("shaders/stock_toon.surface.glsl")));
}

TEST_CASE("the render tests' copy of the toon snippet is the one the engine ships") {
    const stdfs::path fixture =
        stdfs::path(FA_REPO_ROOT) / "engine/render/tests/data/materials/shaders/stock_toon.surface.glsl";
    INFO("copy tools/common/data/toon.surface.glsl there and regenerate the twins");
    CHECK(without_cr(testing::read_all(fixture)) == *assets_detail::toon_shader_source());
}

TEST_CASE("real sokol-shdc: the toon material with outline and mask compiles to every dialect") {
    SetupContext context;
    if (find_sokol_shdc(context).empty()) {
        FA_FAIL_IF_SHDC_REQUIRED();
        MESSAGE("sokol-shdc is not installed: the toon compile test is skipped here and runs in CI");
        return;
    }
    ToonProject p;
    p.image("textures/mask.png");
    auto made = p.call(R"({"path":"materials/all.material.json","outline":"screen","alphaMode":"clip",
        "textures":{"outlineMask":"textures/mask.png"}})");
    INFO(made.error.dump());
    REQUIRE(made.ok);
    ShaderCompileOptions options;
    options.setup = context;
    options.useCache = false;
    auto r = compile_material(p.dir.str(), "materials/all.material.json", options);
    REQUIRE(r.ok());
    INFO((r->errors.empty() ? std::string() : r->errors[0].to_string()));
    REQUIRE(r->ok);
    CHECK(r->twins.size() == 6);
    for (const auto& [slang, twin] : r->twins) {
        CAPTURE(slang);
        CHECK(twin["programs"].contains("mesh"));
        CHECK(twin.contains("outline"));
    }
}
