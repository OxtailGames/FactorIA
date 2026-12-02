// Export: the asset steps (tools/common/src/export_assets.cpp) and the assets.json that ships.
#include <doctest.h>

#include <cctype>
#include <filesystem>

#include "fa/core/asset_manifest.h"
#include "fa/core/json.h"
#include "fa/tooling/export.h"
#include "fa/tooling/scaffold.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

// A 2d-platformer project in tmp/proj and a fake desktop player, so the export needs no built player.
struct ExportFixture {
    testing::TempDir tmp;
    std::string proj = tmp.sub("proj");
    std::string player = tmp.sub("fake_player/factoria_player");
    ExportFixture() {
        auto r = create_project(proj, "2d-platformer");
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        testing::write_all(player, testing::fake_player_script());
    }
    Result<ExportReport> export_linux() {
        ExportOptions o;
        o.projectDir = proj;
        o.platform = "linux";
        o.outDir = tmp.sub("out");
        o.playerBinary = player;
        return export_project(o);
    }
};

}  // namespace

TEST_CASE("export: the shipped assets.json keeps import settings and drops provenance and style") {
    ExportFixture f;
    const char* manifest = R"({
      "format": "factoria.assets/1",
      "style": {"prompt": "pixel art"},
      "defaults": {"audio": {"normalize": true}},
      "assets": {
        "assets/tileset.png": {"provenance": {"origin": "generated", "date": "2026-10-16", "prompt": "secret plans"}},
        "assets/music.ogg": {"import": {"stream": "always"}, "provenance": {"origin": "original", "date": "2026-10-16"}}
      }
    })";
    testing::write_all(stdfs::path(f.proj) / "assets.json", manifest);

    auto r = f.export_linux();
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    const std::string shipped = testing::read_all(f.tmp.sub("out/proj-linux/game/assets.json"));
    auto j = parse_json(shipped);
    REQUIRE(j.ok());
    CHECK_FALSE(j->contains("style"));
    CHECK((*j)["defaults"]["audio"]["normalize"] == true);
    CHECK((*j)["assets"]["assets/music.ogg"]["import"]["stream"] == "always");
    CHECK_FALSE((*j)["assets"]["assets/music.ogg"].contains("provenance"));
    CHECK_FALSE((*j)["assets"].contains("assets/tileset.png"));  // nothing left but provenance
    CHECK(shipped.find("secret plans") == std::string::npos);
    // The project keeps its own file.
    CHECK(testing::read_all(stdfs::path(f.proj) / "assets.json") == manifest);
}

TEST_CASE(
    "export: the sheet entry (grid, padding, pivot, clips) ships, and the game reads its clips from the shipped file") {
    ExportFixture f;
    testing::write_all(stdfs::path(f.proj) / "assets.json", R"({
      "format": "factoria.assets/1",
      "assets": {
        "assets/hero.png": {
          "provenance": {"origin": "generated", "date": "2026-10-16"},
          "sheet": {"columns": 2, "rows": 1, "frameWidth": 8, "frameHeight": 8, "frames": 2, "padding": 1, "pivot": [0.5, 1],
                    "clips": [{"name": "walk", "firstFrame": 0, "lastFrame": 1, "fps": 6, "loop": true, "pivot": [0.5, 0.9]}]}
        }
      }
    })");
    auto r = f.export_linux();
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    auto j = parse_json(testing::read_all(f.tmp.sub("out/proj-linux/game/assets.json")));
    REQUIRE(j.ok());
    REQUIRE((*j)["assets"].contains("assets/hero.png"));
    CHECK_FALSE((*j)["assets"]["assets/hero.png"].contains("provenance"));
    const auto sheet = assets::parse_sheet((*j)["assets"]["assets/hero.png"]["sheet"]);
    REQUIRE(sheet);
    CHECK(sheet->padding == 1);
    REQUIRE(sheet->pivot);
    REQUIRE(sheet->find("walk") != nullptr);
    CHECK(sheet->find("walk")->fps == doctest::Approx(6.0f));
    REQUIRE(sheet->find("walk")->pivot);
    CHECK((*sheet->find("walk")->pivot)[1] == doctest::Approx(0.9f));
}

TEST_CASE("export: a project without assets.json ships none") {
    ExportFixture f;
    auto r = f.export_linux();
    REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
    CHECK_FALSE(stdfs::exists(f.tmp.sub("out/proj-linux/game/assets.json")));
}

TEST_CASE("export: scripts/autoplay.js, the bot of play.auto, never ships, whatever its capitalization") {
    for (const char* spelling : {"autoplay.js", "AutoPlay.JS"}) {
        INFO("spelling " << spelling);
        ExportFixture f;
        const stdfs::path scripts = stdfs::path(f.proj) / "scripts";
        stdfs::remove(scripts / "autoplay.js");  // the template's own
        testing::write_all(scripts / spelling, "game.autoplay(() => []);\n");
        REQUIRE(stdfs::exists(scripts / spelling));
        auto r = f.export_linux();
        REQUIRE_MESSAGE(r.ok(), (r.ok() ? "" : r.error().to_string()));
        bool shippedBot = false;
        std::error_code ec;
        for (stdfs::recursive_directory_iterator it(f.tmp.sub("out"), ec), end; !ec && it != end; it.increment(ec)) {
            std::string name = it->path().filename().generic_string();
            for (char& c : name) c = char(std::tolower((unsigned char)c));
            shippedBot = shippedBot || name == "autoplay.js";
        }
        CHECK_FALSE(shippedBot);
        CHECK(stdfs::exists(f.tmp.sub("out/proj-linux/game/factoria.json")));  // the export itself worked
        CHECK(stdfs::exists(scripts / spelling));                              // the project keeps it
    }
}
