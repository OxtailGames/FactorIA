// assets.optimize_report (M88.1): the memory formulas, the findings per platform, the budgets, the scene estimate
// (docs/performance/PERFORMANCE_BUDGETS.md).
#include <doctest.h>

#include <algorithm>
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
