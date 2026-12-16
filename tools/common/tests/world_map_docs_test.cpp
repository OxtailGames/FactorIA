// *.worldmap.json and *.biomes.json tooling (docs/BIG_WORLDS_WORLDMAP.md): project.validate and the project graph.
#include <doctest.h>

#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/tooling/project_graph.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/validate.h"
#include "test_helpers.h"

using namespace fa;

namespace {

struct Project {
    testing::TempDir tmp;
    std::string dir;
    Project() {
        REQUIRE(create_project(tmp.sub("game"), "2d-empty").ok());
        dir = tmp.sub("game");
    }
    void file(const std::string& rel, const std::string& text) const {
        REQUIRE(fs::write_text(dir + "/" + rel, text).ok());
    }
    void gray(const std::string& rel) const {
        GrayImage16 img;
        img.width = img.height = 4;
        img.sixteenBit = true;
        img.samples.assign(16, 1000);
        const auto png = encode_png_gray16(img);
        REQUIRE(fs::write_bytes(dir + "/" + rel, png.data(), png.size()).ok());
    }
    void colour(const std::string& rel) const {
        Image img;
        img.width = img.height = 4;
        img.rgba.assign(4 * 4 * 4, 200);
        const auto png = encode_png(img);
        REQUIRE(fs::write_bytes(dir + "/" + rel, png.data(), png.size()).ok());
    }
};

const ValidationIssue* find(const std::vector<ValidationIssue>& list, const std::string& file,
                            const std::string& pointer) {
    for (const auto& i : list)
        if (i.file == file && i.pointer == pointer) return &i;
    return nullptr;
}

}  // namespace

TEST_CASE("validate: good world map documents add nothing; a missing picture, a layer above 7 and a colour elevation "
          "are found") {
    Project p;
    p.gray("assets/maps/good.png");
    p.file("assets/maps/good.biomes.json", R"({"format":"factoria.biomes/1","biomes":[{"name":"grass","layer":0}]})");
    p.file(
        "assets/maps/good.worldmap.json",
        R"({"format":"factoria.worldmap/1","elevation":"assets/maps/good.png","biomes":"assets/maps/good.biomes.json"})");
    p.colour("assets/maps/colour.png");
    p.file(
        "assets/maps/bad.worldmap.json",
        R"({"format":"factoria.worldmap/1","elevation":"assets/maps/colour.png","rainfall":"assets/maps/gone.png","biomes":"assets/maps/nope.biomes.json"})");
    p.file("assets/maps/bad.biomes.json",
           R"({"format":"factoria.biomes/1","biomes":[{"name":"a","layer":0},{"name":"b","layer":9}]})");
    p.file("assets/maps/typo.worldmap.json", R"({"format":"factoria.worldmap/1","elevaton":"x.png"})");
    p.file("assets/maps/notjson.worldmap.json", "{ nope");
    const ValidationReport r = validate_project(p.dir);
    CHECK_FALSE(r.ok);
    for (const auto& e : r.errors) CHECK_MESSAGE(e.file.find("assets/maps/good.") == std::string::npos, e.to_string());
    for (const auto& e : r.warnings)
        CHECK_MESSAGE(e.file.find("assets/maps/good.") == std::string::npos, e.to_string());
    const std::string bad = "assets/maps/bad.worldmap.json";
    const ValidationIssue* rain = find(r.errors, bad, "/rainfall");
    REQUIRE(rain);
    CHECK(rain->message.find("gone.png") != std::string::npos);
    CHECK(find(r.errors, bad, "/biomes"));
    CHECK(find(r.warnings, bad, "/elevation"));
    const ValidationIssue* layer = find(r.errors, "assets/maps/bad.biomes.json", "/biomes/1/layer");
    REQUIRE_MESSAGE(layer, "layer above 7");
    CHECK(layer->message.find("7") != std::string::npos);
    bool typo = false, broken = false;
    for (const auto& e : r.errors) {
        typo = typo || (e.file == "assets/maps/typo.worldmap.json" && e.hint.find("elevation") != std::string::npos);
        broken = broken || e.file == "assets/maps/notjson.worldmap.json";
    }
    CHECK(typo);
    CHECK(broken);
}

TEST_CASE("project graph: a world map references its pictures and biomes") {
    Project p;
    p.gray("assets/maps/a.png");
    p.gray("assets/maps/a.rain.png");
    p.file("assets/maps/a.biomes.json", R"({"format":"factoria.biomes/1","biomes":[{"name":"grass"}]})");
    p.file(
        "assets/maps/a.worldmap.json",
        R"({"format":"factoria.worldmap/1","elevation":"assets/maps/a.png","rainfall":"assets/maps/a.rain.png","biomes":"assets/maps/a.biomes.json"})");
    CommandRegistry registry;
    register_project_graph_commands(registry, p.dir);
    auto g = registry.call("project.graph", Json::parse(R"({"path":"assets/maps/a.biomes.json"})"));
    REQUIRE_MESSAGE(g.ok, g.error.dump());
    bool edge = false;
    for (const Json& e : g.result["usedBy"]["items"])
        edge = edge || (e["path"] == "assets/maps/a.worldmap.json" && e["kind"] == "worldmap");
    CHECK_MESSAGE(edge, g.result.dump());
    auto png = registry.call("project.graph", Json::parse(R"({"path":"assets/maps/a.rain.png"})"));
    REQUIRE_MESSAGE(png.ok, png.error.dump());
    bool pngEdge = false;
    for (const Json& e : png.result["usedBy"]["items"])
        pngEdge = pngEdge || (e["path"] == "assets/maps/a.worldmap.json" && e["pointer"] == "/rainfall");
    CHECK_MESSAGE(pngEdge, png.result.dump());
}

TEST_CASE(
    "validate: world map documents in a folder with a non-ASCII name are checked; a missing sculpt is a warning") {
    Project p;
    p.gray(reinterpret_cast<const char*>(u8"mapa_Adrià/a.png"));
    p.file(
        reinterpret_cast<const char*>(u8"mapa_Adrià/a.worldmap.json"),
        R"({"format":"factoria.worldmap/1","elevation":"mapa_Adrià/a.png","sculpt":"mapa_Adrià/a.sculpt.png","rainfall":"mapa_Adrià/gone.png"})");
    const std::string rel = reinterpret_cast<const char*>(u8"mapa_Adrià/a.worldmap.json");
    const ValidationReport r = validate_project(p.dir);
    CHECK(find(r.errors, rel, "/rainfall"));
    CHECK_FALSE(find(r.errors, rel, "/elevation"));
    CHECK_FALSE(find(r.errors, rel, "/sculpt"));
    CHECK(find(r.warnings, rel, "/sculpt"));
}

TEST_CASE("project unused: a world map is a root, so its pictures and biomes are used and a folder name with dots is "
          "not an escape") {
    Project p;
    p.gray("assets/maps/a.png");
    p.gray("assets/maps/b..c.png");
    p.gray("assets/maps/lonely.png");
    p.file("assets/maps/a.biomes.json", R"({"format":"factoria.biomes/1","biomes":[{"name":"grass"}]})");
    p.file(
        "assets/maps/a.worldmap.json",
        R"({"format":"factoria.worldmap/1","elevation":"assets/maps/a.png","rainfall":"assets/maps/b..c.png","biomes":"assets/maps/a.biomes.json"})");
    CommandRegistry registry;
    register_project_graph_commands(registry, p.dir);
    auto unused = registry.call("project.graph", Json::parse(R"({"unused":true})"));
    REQUIRE_MESSAGE(unused.ok, unused.error.dump());
    for (const Json& u : unused.result["unused"]) {
        CHECK(u != "assets/maps/a.png");
        CHECK(u != "assets/maps/b..c.png");
        CHECK(u != "assets/maps/a.biomes.json");
        CHECK(u != "assets/maps/a.worldmap.json");
    }
    const ValidationReport r = validate_project(p.dir);
    CHECK_FALSE(find(r.errors, "assets/maps/a.worldmap.json", "/rainfall"));
}
