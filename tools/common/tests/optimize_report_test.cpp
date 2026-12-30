// assets.optimize_report (M88.1): the memory formulas, the findings per platform, the budgets, the scene estimate
// (docs/performance/PERFORMANCE_BUDGETS.md).
#include <doctest.h>

#include <algorithm>
#include <cstring>
#include <fstream>

#include "asset_test_helpers.h"
#include "fa/tooling/optimize_report.h"

using namespace fa;
using namespace fa::testing;

namespace {

const Json* find_finding(const Json& report, const std::string& kind, const std::string& file) {
    for (const Json& f : report["findings"])
        if (f["kind"] == kind && f["file"] == file) return &f;
    return nullptr;
}

bool applies_to(const Json& finding, const std::string& platform) {
    for (const Json& p : finding["platforms"])
        if (p == platform) return true;
    return false;
}

void write_text(const AssetsProject& p, const char* rel, const std::string& text) {
    std::filesystem::create_directories(p.file(rel).parent_path());
    std::ofstream(p.file(rel), std::ios::binary) << text;
}

}  // namespace

TEST_CASE("optimize report: texture memory counts the whole mip chain and the platform's format") {
    CHECK(texture_memory_bytes(256, 256, "rgba8") == 349524);  // 4 * (65536 + 16384 + ... + 1)
    CHECK(texture_memory_bytes(256, 256, "uastc") == 87408);   // 16 bytes a block, a block at the small levels too
    CHECK(texture_memory_bytes(0, 10, "rgba8") == 0);
    CHECK(texture_memory_bytes(1, 1, "rgba8") == 4);
    CHECK(texture_memory_format("android", "", 256, 256) == "uastc");
    CHECK(texture_memory_format("android", "etc1s", 256, 256) == "etc1s");
    CHECK(texture_memory_format("android", "none", 256, 256) == "rgba8");
    CHECK(texture_memory_format("android", "", 30, 30) == "rgba8");  // not whole blocks: stays a PNG
    CHECK(texture_memory_format("windows", "", 256, 256) == "rgba8");
    CHECK(texture_memory_format("windows", "uastc", 256, 256) == "uastc");
    CHECK(texture_memory_format("web", "uastc", 256, 256) == "rgba8");  // WebGL2: no guaranteed compressed format
    CHECK(mesh_memory_bytes(100, 300) == 100 * 52 + 300 * 4);
    CHECK(optimize_extra_mesh_fixes(MeshReportInfo{}, "web").empty());  // no file, nothing to estimate

    // The hook: a step the export would not run gives a fix with an estimate; one it runs, and a small file, give nothing.
    MeshReportInfo m;
    m.vertices = 2000;
    m.triangles = 3000;
    m.fileBytes = 80000;
    CHECK(optimize_extra_mesh_fixes(m, "web").empty());      // auto: compress on everywhere, quantize on web
    CHECK(optimize_extra_mesh_fixes(m, "windows").empty());  // auto: compress on, quantize is not offered on a desktop
    m.compress = "off";
    m.quantize = "off";
    auto web = optimize_extra_mesh_fixes(m, "web");
    REQUIRE(web.size() == 2);
    CHECK(web[0].command == "export.meshes.compress");
    CHECK(web[0].savedDiskBytes == 2000 * 8 + 9000 * 2);
    CHECK(web[0].text.find("ESTIMATED") != std::string::npos);
    CHECK(web[0].text.find("export.meshes.compress") != std::string::npos);
    CHECK(web[1].command == "export.meshes.quantize");
    CHECK(web[1].savedDiskBytes == 2000 * 12);
    auto desktop = optimize_extra_mesh_fixes(m, "linux");
    REQUIRE(desktop.size() == 1);
    CHECK(desktop[0].command == "export.meshes.compress");
    m.compress = "on";
    m.compressFromModel = true;
    CHECK(optimize_extra_mesh_fixes(m, "linux").empty());
    m.compress = "off";
    CHECK(optimize_extra_mesh_fixes(m, "linux")[0].text.find("assets.json") != std::string::npos);
    m.fileBytes = 1000;  // under the size the export leaves alone
    CHECK(optimize_extra_mesh_fixes(m, "web").empty());
}

TEST_CASE("optimize report: the device table names every platform's class") {
    for (const char* platform : {"windows", "macos", "linux", "ios", "android", "web"}) {
        const DeviceBudget& d = default_device_budget(platform);
        CHECK(d.gpuMemoryMB > 0);
        CHECK(std::find(d.platforms.begin(), d.platforms.end(), platform) != d.platforms.end());
    }
}

TEST_CASE("optimize report: findings per platform, with what each saves") {
    AssetsProject p;
    write_png(p.file("assets/big.png"), make_image(2200, 1100, {10, 20, 30, 255}));  // over 2048 on phones and web
    write_png(p.file("assets/odd.png"), make_image(30, 30, {200, 0, 0, 255}));       // not whole blocks
    write_png(p.file("assets/flat.png"), make_image(1024, 1024, {0, 200, 0, 255}));  // uncompressed on desktop
    write_png(p.file("assets/copy_a.png"), make_image(64, 64, {1, 2, 3, 255}));
    write_png(p.file("assets/copy_b.png"), make_image(64, 64, {1, 2, 3, 255}));
    const Json r = p.ok("assets.optimize_report", Json::object());
    CHECK(r["estimate"] == true);
    CHECK(r["summary"]["textures"] == 5);

    const Json* big = find_finding(r, "texture_oversized", "assets/big.png");
    REQUIRE(big);
    CHECK(applies_to(*big, "android"));
    CHECK(applies_to(*big, "web"));
    CHECK_FALSE(applies_to(*big, "windows"));  // 4096 on desktop
    CHECK((*big)["saved"]["web"]["memoryBytes"].get<std::uint64_t>() > 0);
    CHECK((*big)["saved"]["web"]["diskBytes"].get<std::uint64_t>() > 0);
    CHECK((*big)["fix"].get<std::string>().find("assets.import") != std::string::npos);

    const Json* odd = find_finding(r, "texture_not_block_sized", "assets/odd.png");
    REQUIRE(odd);
    CHECK(applies_to(*odd, "android"));
    CHECK(applies_to(*odd, "ios"));
    CHECK_FALSE(applies_to(*odd, "windows"));  // desktop ships PNG by default: nothing to say
    CHECK_FALSE(applies_to(*odd, "web"));

    const Json* flat = find_finding(r, "texture_uncompressed", "assets/flat.png");
    REQUIRE(flat);
    CHECK(applies_to(*flat, "windows"));
    CHECK_FALSE(applies_to(*flat, "web"));      // the web never gets a compression fix
    CHECK_FALSE(applies_to(*flat, "android"));  // auto already compresses there
    CHECK((*flat)["fix"].get<std::string>().find("uastc") != std::string::npos);
    CHECK((*flat)["saved"]["windows"]["memoryBytes"].get<std::uint64_t>() > 1000000);

    const Json* dup = find_finding(r, "texture_duplicate", "assets/copy_b.png");
    REQUIRE(dup);
    CHECK((*dup)["message"].get<std::string>().find("assets/copy_a.png") != std::string::npos);
    CHECK(applies_to(*dup, "linux"));
    CHECK(find_finding(r, "texture_duplicate", "assets/copy_a.png") == nullptr);  // the first is the one kept

    // an android phone holds the flat picture compressed, a desktop as RGBA8
    bool seen = false;
    for (const Json& t : r["textures"])
        if (t["file"] == "assets/flat.png") {
            seen = true;
            CHECK(t["format"]["android"] == "uastc");
            CHECK(t["format"]["windows"] == "rgba8");
            CHECK(t["memoryBytes"]["android"].get<std::uint64_t>() * 3 <
                  t["memoryBytes"]["windows"].get<std::uint64_t>());
        }
    CHECK(seen);

    // the same call again gives the same text (sorted, no clock)
    CHECK(p.ok("assets.optimize_report", Json::object()).dump() == r.dump());
}

TEST_CASE("optimize report: budgets of factoria.json move the limits, per platform") {
    AssetsProject p;
    write_png(p.file("assets/mid.png"), make_image(1500, 1500, {10, 20, 30, 255}));
    write_text(
        p, "factoria.json",
        R"({"name":"x","budgets":{"maxTextureSize":{"default":4096,"web":1000},"textureMemoryMB":{"default":1000,"ios":1}}})");
    const Json r = p.ok("assets.optimize_report", Json{{"platforms", Json::array({"web", "windows", "ios"})}});
    const Json* mid = find_finding(r, "texture_oversized", "assets/mid.png");
    REQUIRE(mid);
    CHECK(applies_to(*mid, "web"));
    CHECK_FALSE(applies_to(*mid, "windows"));
    CHECK_FALSE(applies_to(*mid, "ios"));  // default 4096 here
    CHECK((*mid)["message"].get<std::string>().find("budgets.maxTextureSize") != std::string::npos);
    CHECK(r["platforms"]["ios"]["budgets"]["textureMemoryMB"]["over"] == true);
    CHECK(r["platforms"]["windows"]["budgets"]["textureMemoryMB"]["over"] == false);
    CHECK(find_finding(r, "texture_memory_over_budget", "(project)") != nullptr);
}

TEST_CASE("optimize report: with texture streaming, each platform says the memory the textures are kept within") {
    AssetsProject p;
    write_png(p.file("assets/a.png"), make_image(256, 256, {10, 20, 30, 255}));
    write_text(p, "factoria.json",
               R"({"name":"x","render":{"textureStreaming":{"enabled":true,"budgetMB":400,"mobileBudgetMB":200}}})");
    const Json r = p.ok("assets.optimize_report", Json{{"platforms", Json::array({"web", "windows", "ios"})}});
    CHECK(r["platforms"]["windows"]["streamingBudgetMB"] == 400);
    CHECK(r["platforms"]["ios"]["streamingBudgetMB"] == 200);
    CHECK(r["platforms"]["web"]["streamingBudgetMB"] == 192);
}

TEST_CASE("optimize report: a model over its triangle budget names model.generate_lods") {
    AssetsProject p;
    write_text(
        p, "assets/models/crate.model.json",
        R"({"format":"factoria.model/1","nodes":[{"op":"rounded_box","size":[1,1,1],"radius":0.05,"position":[0,0.5,0]}]})");
    p.ok("model.bake", Json{{"path", "assets/models/crate.model.json"}});
    write_text(p, "factoria.json", R"({"name":"x","budgets":{"modelTriangles":100}})");
    const Json r = p.ok("assets.optimize_report", Json{{"platforms", Json::array({"android"})}});
    const Json* m = find_finding(r, "mesh_over_budget", "assets/models/crate.glb");
    REQUIRE(m);
    CHECK((*m)["fix"].get<std::string>().find("model.generate_lods") != std::string::npos);
    CHECK((*m)["saved"]["android"]["memoryBytes"].get<std::uint64_t>() > 0);
    CHECK(r["summary"]["meshes"] == 1);
    CHECK(r["meshes"][0]["vertices"].get<int>() > 0);
}

TEST_CASE("optimize report: the scene estimate adds textures, meshes and render targets per platform") {
    AssetsProject p;
    write_png(p.file("assets/hero.png"), make_image(256, 256, {200, 100, 50, 255}));
    write_text(
        p, "scenes/main.scene.json",
        Json::object(
            {{"format", "factoria.scene/1"},
             {"entities",
              Json::array({Json::object(
                  {{"id", "hero"},
                   {"components", Json::object({{"Sprite", Json::object({{"texture", "assets/hero.png"}})}})}})})}})
            .dump());
    const Json r = p.ok("assets.optimize_report",
                        Json{{"scene", "scenes/main.scene.json"}, {"platforms", Json::array({"android", "windows"})}});
    const Json& s = r["scene"];
    CHECK(s["estimate"] == true);
    CHECK(s["textures"] == 1);
    CHECK(s["platforms"]["windows"]["textureMB"].get<double>() > s["platforms"]["android"]["textureMB"].get<double>());
    CHECK(s["platforms"]["android"]["renderTargetsMB"].get<double>() > 20);  // 1280x720 at 32 bytes a pixel
    CHECK(s["platforms"]["android"]["totalMB"].get<double>() >
          s["platforms"]["android"]["renderTargetsMB"].get<double>());
    CHECK(s["platforms"]["android"]["overBudget"] == false);
    CHECK(s["platforms"]["android"]["devices"].size() >= 2);
    CHECK(s["basis"].size() >= 3);
}

TEST_CASE("optimize report: bad arguments say where and how to fix them") {
    AssetsProject p;
    {
        auto r = p.call("assets.optimize_report", Json{{"platforms", Json::array({"andriod"})}});
        REQUIRE_FALSE(r.ok);
        CHECK(r.error.dump().find("/platforms/0") != std::string::npos);
        CHECK(r.error.dump().find("android") != std::string::npos);
    }
    {
        auto r = p.call("assets.optimize_report", Json{{"measure", true}});
        REQUIRE_FALSE(r.ok);
        CHECK(r.error.dump().find("scene") != std::string::npos);
    }
    {
        auto r = p.call("assets.optimize_report", Json{{"scene", "scenes/none.scene.json"}});
        REQUIRE_FALSE(r.ok);
        CHECK(r.error.dump().find("/scene") != std::string::npos);
    }
    {
        auto r = p.call("assets.optimize_report", Json{{"folder", "nope"}});
        REQUIRE_FALSE(r.ok);
        CHECK(r.error.dump().find("/folder") != std::string::npos);
    }
    {
        auto r = p.call("assets.optimize_report", Json{{"largest", 0}});
        REQUIRE_FALSE(r.ok);
    }
}

TEST_CASE(
    "optimize report: a mesh the export would not compress gets a fix with an estimate, one it compresses gets none") {
    AssetsProject p;
    write_text(p, "assets/models/ball.model.json",
               R"({"format":"factoria.model/1","nodes":[{"op":"sphere","radius":0.5,"position":[0,0.5,0]}]})");
    p.ok("model.bake", Json{{"path", "assets/models/ball.model.json"}});
    const std::string file = "assets/models/ball.glb";

    // the default: compression runs everywhere, quantisation on the web: nothing to say
    write_text(p, "factoria.json", R"({"name":"x"})");
    Json r = p.ok("assets.optimize_report", Json{{"platforms", Json::array({"web", "windows"})}});
    CHECK(find_finding(r, "mesh_fix", file) == nullptr);

    write_text(p, "factoria.json", R"({"name":"x","export":{"meshes":{"compress":"off","quantize":"off"}}})");
    r = p.ok("assets.optimize_report", Json{{"platforms", Json::array({"web", "windows"})}});
    const Json* fix = find_finding(r, "mesh_fix", file);
    REQUIRE(fix);
    CHECK(applies_to(*fix, "web"));
    bool onWindows = false;  // one finding per platform: the fix text names the platform
    for (const Json& f : r["findings"])
        if (f["kind"] == "mesh_fix" && f["file"] == file && applies_to(f, "windows")) onWindows = true;
    CHECK(onWindows);
    CHECK((*fix)["fix"].get<std::string>().find("ESTIMATED") != std::string::npos);
    CHECK((*fix)["saved"]["web"]["diskBytes"].get<std::uint64_t>() > 0);

    // the model's own import setting wins over the project's
    write_text(
        p, "assets.json",
        R"({"format": "factoria.assets/1", "assets": {"assets/models/ball.glb": {"import": {"compress": "on", "quantize": "on"}}}})");
    r = p.ok("assets.optimize_report", Json{{"platforms", Json::array({"web", "windows"})}});
    CHECK(find_finding(r, "mesh_fix", file) == nullptr);
}

namespace {

std::string scene_with(const Json& entities, const Json& settings = Json::object()) {
    Json j = Json::object({{"format", "factoria.scene/1"}, {"entities", entities}});
    if (!settings.empty()) j["settings"] = settings;
    return j.dump();
}

void bake_ball(AssetsProject& p, const char* name, double radius) {
    write_text(p, (std::string("assets/models/") + name + ".model.json").c_str(),
               R"({"format":"factoria.model/1","nodes":[{"op":"sphere","radius":)" + std::to_string(radius) +
                   R"(,"position":[0,0.5,0]}]})");
    p.ok("model.bake", Json{{"path", std::string("assets/models/") + name + ".model.json"}});
}

const Json* scene_platform(const Json& r, const char* platform) { return &r["scene"]["platforms"][platform]; }

}  // namespace

TEST_CASE("optimize report: the web follows the export's rule for an explicit compression, and `none` is left alone") {
    AssetsProject p;
    write_png(p.file("assets/odd.png"), make_image(30, 30, {200, 0, 0, 255}));
    write_png(p.file("assets/flat.png"), make_image(1024, 1024, {0, 200, 0, 255}));
    write_png(p.file("assets/plain.png"), make_image(1024, 1024, {0, 0, 200, 255}));
    write_text(p, "assets.json",
               R"({"format": "factoria.assets/1", "assets": {"assets/odd.png": {"import": {"compression": "uastc"}},
                   "assets/flat.png": {"import": {"compression": "none"}}}})");
    const Json r = p.ok("assets.optimize_report", Json::object());
    // The export ships an explicit uastc on the web too: a size that is not whole blocks stays a PNG there as well.
    const Json* odd = find_finding(r, "texture_not_block_sized", "assets/odd.png");
    REQUIRE(odd);
    CHECK(applies_to(*odd, "web"));
    CHECK(applies_to(*odd, "windows"));
    CHECK(applies_to(*odd, "android"));
    // The web holds RGBA8 whatever it ships (the loader transcodes KTX2 when the browser has no compressed format).
    CHECK((*odd)["saved"]["web"]["memoryBytes"].get<std::uint64_t>() == 0);
    CHECK((*odd)["saved"]["windows"]["memoryBytes"].get<std::uint64_t>() >
          0);  // 32x32 as blocks is smaller than 30x30 RGBA8
    // compression "none" was chosen on purpose: no advice to compress it; a texture without the setting still gets it.
    CHECK(find_finding(r, "texture_uncompressed", "assets/flat.png") == nullptr);
    const Json* plain = find_finding(r, "texture_uncompressed", "assets/plain.png");
    REQUIRE(plain);
    CHECK_FALSE(applies_to(*plain, "web"));
    CHECK(r["notes"].dump().find("uastc or etc1s") != std::string::npos);
}

TEST_CASE("optimize report: only pictures of the same size are hashed, so a copy is found and a lookalike is not") {
    AssetsProject p;
    write_png(p.file("assets/a.png"), make_image(64, 64, {1, 2, 3, 255}));
    write_png(p.file("assets/b.png"), make_image(64, 64, {1, 2, 3, 255}));  // a copy of a
    write_png(p.file("assets/c.png"), make_image(64, 64, {9, 8, 7, 255}));  // same size as a, other pixels
    write_png(p.file("assets/d.png"), make_image(32, 32, {1, 2, 3, 255}));  // same colour, other size
    const Json r = p.ok("assets.optimize_report", Json::object());
    CHECK(r["summary"]["textures"] == 4);
    CHECK(find_finding(r, "texture_duplicate", "assets/b.png") != nullptr);
    CHECK(find_finding(r, "texture_duplicate", "assets/c.png") == nullptr);
    CHECK(find_finding(r, "texture_duplicate", "assets/d.png") == nullptr);
}

TEST_CASE("optimize report: the folder is matched without regard to case, and only that folder is read") {
    AssetsProject p;
    write_png(p.file("assets/Tex/a.png"), make_image(64, 64, {1, 2, 3, 255}));
    write_png(p.file("assets/other/b.png"), make_image(64, 64, {9, 8, 7, 255}));
    Json r = p.ok("assets.optimize_report", Json{{"folder", "assets/Tex"}});
    CHECK(r["summary"]["textures"] == 1);
    CHECK(r["textures"][0]["file"] == "assets/Tex/a.png");
    // On Windows and macOS "ASSETS/tex" names the same folder; on a case-sensitive disk it is refused as not a folder.
    std::error_code ec;
    if (std::filesystem::is_directory(p.file("ASSETS/tex"), ec)) {
        r = p.ok("assets.optimize_report", Json{{"folder", "ASSETS/tex"}});
        CHECK(r["summary"]["textures"] == 1);
        CHECK(r["textures"][0]["file"] == "assets/Tex/a.png");
    }
}

TEST_CASE("optimize report: the scene budget falls back to the device class on a platform the project does not set") {
    AssetsProject p;
    write_text(p, "scenes/main.scene.json", scene_with(Json::array()));
    write_text(p, "factoria.json", R"({"name":"x","budgets":{"sceneMemoryMB":{"android":900}}})");
    const Json r = p.ok("assets.optimize_report",
                        Json{{"scene", "scenes/main.scene.json"}, {"platforms", Json::array({"android", "windows"})}});
    CHECK(scene_platform(r, "android")->at("budgetMB") == 900);
    CHECK(scene_platform(r, "android")->at("budgetFrom") == "factoria.json budgets.sceneMemoryMB");
    CHECK(scene_platform(r, "windows")->at("budgetFrom") == "device class desktop-integrated");
    CHECK(scene_platform(r, "windows")->at("budgetMB") == 1024);
}

TEST_CASE(
    "optimize report: the scene estimate counts LODs, prefabs and the environment, and says what it could not read") {
    AssetsProject p;
    bake_ball(p, "ball", 0.5);
    bake_ball(p, "ball_lod1", 0.4);
    write_png(p.file("assets/hero.png"), make_image(256, 256, {200, 100, 50, 255}));
    write_text(p, "prefabs/tree.prefab.json",
               R"({"format":"factoria.prefab/1","entity":{"id":"tree","components":{"Transform":{},
                   "Sprite":{"texture":"assets/hero.png"}}}})");
    const Json lods = Json::array({Json::object({{"mesh", "assets/models/ball_lod1.glb"}, {"distance", 12}})});
    const Json ball = Json::object(
        {{"id", "ball"},
         {"components",
          Json::object({{"Transform", Json::object()},
                        {"MeshRenderer", Json::object({{"mesh", "assets/models/ball.glb"}, {"lods", lods}})},
                        {"Sprite", Json::object({{"texture", "assets/missing.png"}})}})}});
    write_text(p, "scenes/main.scene.json",
               scene_with(Json::array({ball}), Json{{"environmentMap", "assets/sky.hdr"}}));
    // A small Radiance header: the size line is all the report reads of it.
    write_text(p, "assets/sky.hdr", "#?RADIANCE\nFORMAT=32-bit_rle_rgbe\n\n-Y 512 +X 1024\n");
    const Json one = Json{{"scene", "scenes/main.scene.json"}, {"platforms", Json::array({"windows"})}};
    Json r = p.ok("assets.optimize_report", one);
    const Json& s = r["scene"];
    CHECK(s["meshes"] == 2);  // the mesh and its LOD
    CHECK(s["platforms"]["windows"]["meshMB"].get<double>() > 0);
    CHECK(s["platforms"]["windows"]["environmentMB"].get<double>() > 5);  // 1024x512 RGBA16F with mips
    CHECK(s["missing"] == Json::array({"assets/missing.png"}));
    CHECK(s["notRead"].empty());
    CHECK_FALSE(s.contains("warnings"));

    // A prefab is a scene of its own: its texture is counted.
    r = p.ok("assets.optimize_report",
             Json{{"scene", "prefabs/tree.prefab.json"}, {"platforms", Json::array({"windows"})}});
    CHECK(r["scene"]["textures"] == 1);
    CHECK(r["scene"]["entities"] == 1);

    // An environment map that is not there is "missing"; one that is there but is not a .hdr is "notRead", not missing.
    write_text(p, "scenes/main.scene.json", scene_with(Json::array(), Json{{"environmentMap", "assets/none.hdr"}}));
    r = p.ok("assets.optimize_report", one);
    CHECK(r["scene"]["missing"] == Json::array({"assets/none.hdr"}));
    CHECK(r["scene"]["notRead"].empty());
    write_text(p, "assets/sky.exr", "not a radiance file");
    write_text(p, "scenes/main.scene.json", scene_with(Json::array(), Json{{"environmentMap", "assets/sky.exr"}}));
    r = p.ok("assets.optimize_report", one);
    CHECK(r["scene"]["missing"].empty());
    REQUIRE(r["scene"]["notRead"].size() == 1);
    CHECK(r["scene"]["notRead"][0]["file"] == "assets/sky.exr");
    CHECK(r["scene"]["notRead"][0]["reason"].get<std::string>().find(".hdr") != std::string::npos);

    // Lightmaps: a manifest that is not there is missing, one that does not parse is not read.
    write_text(p, "scenes/main.scene.json", scene_with(Json::array(), Json{{"lightmaps", "lightmaps/none.json"}}));
    r = p.ok("assets.optimize_report", one);
    CHECK(r["scene"]["missing"] == Json::array({"lightmaps/none.json"}));
    write_text(p, "lightmaps/bad.json", "{ not json");
    write_text(p, "scenes/main.scene.json", scene_with(Json::array(), Json{{"lightmaps", "lightmaps/bad.json"}}));
    r = p.ok("assets.optimize_report", one);
    CHECK(r["scene"]["missing"].empty());
    REQUIRE(r["scene"]["notRead"].size() == 1);
    CHECK(r["scene"]["notRead"][0]["file"] == "lightmaps/bad.json");
}

TEST_CASE("optimize report: a scene that does not load completely says so, the estimate is for what loaded") {
    AssetsProject p;
    write_text(p, "scenes/broken.scene.json", "{ this is not json");
    const Json r = p.ok("assets.optimize_report", Json{{"scene", "scenes/broken.scene.json"}});
    REQUIRE(r["scene"].contains("warnings"));
    const std::string w = r["scene"]["warnings"][0].get<std::string>();
    CHECK(w.find("scenes/broken.scene.json") != std::string::npos);
    CHECK(w.find("did not load completely") != std::string::npos);
}

TEST_CASE(
    "optimize report: the meshes' total over meshMemoryMB is a finding, and the LOD advice starts with a document") {
    AssetsProject p;
    bake_ball(p, "ball", 0.5);
    write_text(p, "factoria.json", R"({"name":"x","budgets":{"meshMemoryMB":0.001,"modelTriangles":50}})");
    const Json r = p.ok("assets.optimize_report", Json{{"platforms", Json::array({"android"})}});
    const Json* total = find_finding(r, "mesh_memory_over_budget", "(project)");
    REQUIRE(total);
    CHECK(applies_to(*total, "android"));
    CHECK((*total)["message"].get<std::string>().find("budgets.meshMemoryMB") != std::string::npos);
    CHECK((*total)["saved"]["android"]["memoryBytes"].get<std::uint64_t>() > 0);
    CHECK(r["platforms"]["android"]["budgets"]["meshMemoryMB"]["over"] == true);
    const Json* over = find_finding(r, "mesh_over_budget", "assets/models/ball.glb");
    REQUIRE(over);
    const std::string fix = (*over)["fix"].get<std::string>();
    CHECK(fix.find("model.import_clean") != std::string::npos);
    CHECK(fix.find("model.generate_lods") != std::string::npos);
}

TEST_CASE("optimize report: a .gltf counts its .bin buffers, for the export's size rule and for its row") {
    AssetsProject p;
    const std::string gltf =
        R"({"asset":{"version":"2.0"},"buffers":[{"uri":"tri%2Dbuf.bin","byteLength":6000}],
            "bufferViews":[{"buffer":0,"byteOffset":0,"byteLength":36,"target":34962},
                           {"buffer":0,"byteOffset":36,"byteLength":6,"target":34963}],
            "accessors":[{"bufferView":0,"componentType":5126,"count":3,"type":"VEC3","min":[0,0,0],"max":[1,1,0]},
                         {"bufferView":1,"componentType":5123,"count":3,"type":"SCALAR"}],
            "meshes":[{"primitives":[{"attributes":{"POSITION":0},"indices":1}]}],
            "nodes":[{"mesh":0}],"scenes":[{"nodes":[0]}],"scene":0})";
    write_text(p, "assets/models/tri.gltf", gltf);
    float positions[9] = {0, 0, 0, 1, 0, 0, 0, 1, 0};
    std::string bin(6000, '\0');
    std::memcpy(bin.data(), positions, sizeof positions);
    const std::uint16_t idx[3] = {0, 1, 2};
    std::memcpy(bin.data() + 36, idx, sizeof idx);
    write_text(p, "assets/models/tri-buf.bin", bin);
    write_text(p, "factoria.json", R"({"name":"x","export":{"meshes":{"compress":"off"}}})");
    const Json r = p.ok("assets.optimize_report", Json{{"platforms", Json::array({"windows"})}});
    REQUIRE(r["meshes"].size() == 1);
    CHECK(r["meshes"][0]["fileBytes"].get<std::uint64_t>() == gltf.size() + 6000);
    CHECK(r["summary"]["diskBytes"].get<std::uint64_t>() >= gltf.size() + 6000);
    // The JSON alone is under the 4 KB the export leaves alone; with its buffer the model is over it, so there is a fix.
    CHECK(gltf.size() < 4096);
    const Json* fix = find_finding(r, "mesh_fix", "assets/models/tri.gltf");
    REQUIRE(fix);
    CHECK((*fix)["saved"]["windows"]["diskBytes"].get<std::uint64_t>() > 0);
}
