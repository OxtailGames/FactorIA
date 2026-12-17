// biomes.create and worldmap.create (docs/BIG_WORLDS_WORLDMAP.md): both write a document the game's parser loads back equal to what the
// command built, refuse to replace a file without `overwrite`, write nothing on `dryRun` and teach on a wrong argument.
#include <doctest.h>

#include <filesystem>
#include <fstream>

#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/runtime/engine.h"
#include "fa/scene/world_map_doc.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

struct TempProject {
    stdfs::path dir;
    TempProject() {
        dir = fs::make_temp_dir("fa_wmdoc_test").value();
        std::ofstream(dir / "factoria.json", std::ios::binary) << R"({
  "format": "factoria.project/1", "name": "World Map Docs Test", "id": "com.example.wmdoc",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" },
  "physics": { "fixedHz": 60, "pixelsPerMeter": 100 }
})";
    }
    ~TempProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    bool has(const std::string& rel) const { return stdfs::exists(dir / rel); }
    std::string abs(const std::string& rel) const { return (dir / rel).generic_string(); }
};

EngineConfig cfg(const TempProject& p) {
    EngineConfig c;
    c.projectDir = p.dir.generic_string();
    c.headless = true;
    c.hotReload = false;
    return c;
}

}  // namespace

TEST_CASE("biomes.create writes the default set that loads back; dryRun and overwrite behave; a wrong preset teaches") {
    TempProject p;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    const CommandInfo* info = c.info("biomes.create");
    REQUIRE(info != nullptr);
    CHECK(info->description.find("Example") != std::string::npos);
    CHECK(info->inputSchema["additionalProperties"] == false);
    for (auto it = info->inputSchema["properties"].begin(); it != info->inputSchema["properties"].end(); ++it)
        CHECK_MESSAGE(it.value().contains("description"), it.key());

    const std::string rel = "assets/maps/a.biomes.json";
    auto r = c.call("biomes.create", Json{{"path", rel}, {"dryRun", true}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["written"] == false);
    CHECK_FALSE(p.has(rel));

    r = c.call("biomes.create", Json{{"path", rel}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["written"] == true);
    auto loaded = load_biomes(p.abs(rel));
    REQUIRE_MESSAGE(loaded.ok(), (loaded.ok() ? "" : loaded.error().message));
    CHECK(*loaded == default_biomes());

    r = c.call("biomes.create", Json{{"path", rel}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find("overwrite") != std::string::npos);
    r = c.call("biomes.create", Json{{"path", rel}, {"overwrite", true}});
    CHECK(r.ok);

    r = c.call("biomes.create", Json{{"path", "assets/maps/x.biomes.json"}, {"preset", "defalt"}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find("default") != std::string::npos);
    r = c.call("biomes.create", Json{{"path", "assets/maps/x.json"}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find(".biomes.json") != std::string::npos);
    CHECK_FALSE(p.has("assets/maps/x.biomes.json"));
}

TEST_CASE(
    "worldmap.create writes a document and a blank 16-bit elevation that load back; the options reach the document") {
    TempProject p;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    const CommandInfo* info = c.info("worldmap.create");
    REQUIRE(info != nullptr);
    CHECK(info->description.find("Example") != std::string::npos);
    CHECK(info->inputSchema["additionalProperties"] == false);
    for (auto it = info->inputSchema["properties"].begin(); it != info->inputSchema["properties"].end(); ++it)
        CHECK_MESSAGE(it.value().contains("description"), it.key());

    const std::string rel = "assets/maps/island.worldmap.json", png = "assets/maps/island.png";
    auto r = c.call("worldmap.create", Json{{"path", rel}, {"dryRun", true}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["elevation"] == png);
    CHECK(r.result["written"] == false);
    CHECK_FALSE(p.has(rel));
    CHECK_FALSE(p.has(png));

    r = c.call("worldmap.create", Json{{"path", rel},
                                       {"seed", 7},
                                       {"size", 4096},
                                       {"heightScale", 250},
                                       {"biomes", "assets/maps/a.biomes.json"},
                                       {"resolution", 33}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["elevationWritten"] == true);
    auto doc = load_worldmap(p.abs(rel));
    REQUIRE_MESSAGE(doc.ok(), (doc.ok() ? "" : doc.error().message));
    CHECK(doc->elevation == png);
    CHECK(doc->seed == 7);
    CHECK(doc->size == 4096.0f);
    CHECK(doc->heightScale == 250.0f);
    CHECK(doc->biomes == "assets/maps/a.biomes.json");
    auto bytes = fs::read_bytes(p.abs(png));
    REQUIRE(bytes.ok());
    auto img = decode_gray16(bytes->data(), bytes->size());
    REQUIRE(img.ok());
    CHECK(img->width == 33);
    CHECK(img->height == 33);
    CHECK(img->sixteenBit);
    CHECK(img->samples[16 * 33 + 16] > img->samples[0]);  // the middle is the island, the rim the sea floor

    r = c.call("worldmap.create", Json{{"path", rel}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find("overwrite") != std::string::npos);
    r = c.call("worldmap.create", Json{{"path", rel}, {"overwrite", true}});
    CHECK(r.ok);

    // a named elevation writes no picture
    r = c.call("worldmap.create", Json{{"path", "assets/maps/b.worldmap.json"},
                                       {"elevation", "assets/maps/own.png"},
                                       {"rainfall", "assets/maps/own.rain.png"}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["elevationWritten"] == false);
    CHECK_FALSE(p.has("assets/maps/own.png"));
    CHECK_FALSE(p.has("assets/maps/b.png"));
    auto b = load_worldmap(p.abs("assets/maps/b.worldmap.json"));
    REQUIRE(b.ok());
    CHECK(b->rainfall == "assets/maps/own.rain.png");

    // errors that teach and write nothing
    r = c.call("worldmap.create", Json{{"path", "assets/maps/c.worldmap.json"}, {"size", 0}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find("size") != std::string::npos);
    r = c.call("worldmap.create", Json{{"path", "assets/maps/c.worldmap.json"}, {"elevation", "assets/maps/c.jpg"}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find("PNG") != std::string::npos);
    r = c.call("worldmap.create", Json{{"path", "assets/maps/c.worldmap.json"}, {"elevation", "../outside.png"}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find("inside the project") != std::string::npos);
    r = c.call("worldmap.create", Json{{"path", "assets/maps/c.json"}});
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find(".worldmap.json") != std::string::npos);
    CHECK_FALSE(p.has("assets/maps/c.worldmap.json"));
    CHECK_FALSE(p.has("assets/maps/c.png"));
}
