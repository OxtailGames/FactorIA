// assets.bake_displacement (docs/assets/ASSETS_DISPLACEMENT.md): the files it makes and their numbers, a current file
// kept, the pairs it skips and why.
#include <doctest.h>

#include <cstdint>
#include <filesystem>
#include <fstream>
#include <string>
#include <system_error>

#include "fa/authoring/authoring.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/runtime/engine.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

struct DisplacedProject {
    stdfs::path dir;
    Engine e;
    DisplacedProject() {
        authoring::install();
        dir = fs::make_temp_dir("fa_displacement_command").value();
        stdfs::create_directories(dir / "scenes");
        stdfs::create_directories(dir / "assets");
        std::ofstream(dir / "factoria.json", std::ios::binary)
            << R"({"format": "factoria.project/1", "name": "Relief", "id": "com.example.relief",
                   "mainScene": "scenes/main.scene.json"})";
        std::ofstream(dir / "scenes/main.scene.json", std::ios::binary)
            << R"({"format": "factoria.scene/1", "entities": [
                 {"id": "rock", "name": "Rock", "components": {"MeshRenderer": {"mesh": "cube",
                     "displacementMap": "assets/height.png", "displacementScale": 0.1}}},
                 {"id": "wave", "name": "Wave", "components": {"MeshRenderer": {"mesh": "cube",
                     "displacementMap": "assets/height.png", "displacementScale": 0.1,
                     "material": "assets/wave.material.json"}}},
                 {"id": "plain", "name": "Plain", "components": {"MeshRenderer": {"mesh": "cube"}}}]})";
        std::ofstream(dir / "assets/wave.material.json", std::ios::binary) << R"({"mode": "full"})";
        Image height;
        height.width = height.height = 32;
        height.rgba.assign(32 * 32 * 4, 255);
        for (std::size_t i = 0; i < 32 * 32; ++i) height.rgba[i * 4] = std::uint8_t((i % 32) * 8);
        EngineConfig c;
        c.projectDir = fs::path_to_utf8(dir);
        c.headless = true;
        c.hotReload = false;
        std::string err;
        REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
        REQUIRE(save_png(height, "assets/height.png").ok());
    }
    ~DisplacedProject() {
        e.shutdown();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    CommandResult bake(const char* args) { return e.commands().call("assets.bake_displacement", Json::parse(args)); }
};

}  // namespace

TEST_CASE("assets.bake_displacement: one file per pair, kept when current, and why a pair is skipped") {
    DisplacedProject p;
    const CommandResult first = p.bake("{}");
    REQUIRE_MESSAGE(first.ok, first.error.dump());
    REQUIRE(first.result["baked"].size() == 1);
    const Json& made = first.result["baked"][0];
    CHECK(made["entities"] == Json::array({"rock"}));
    CHECK(made["built"] == true);
    CHECK(made["triangles"].get<std::uint64_t>() > 12);
    CHECK(made["fileBytes"].get<std::uint64_t>() > 0);
    CHECK(made.contains("errorReached"));
    REQUIRE(first.result["skipped"].size() == 1);
    CHECK(first.result["skipped"][0]["entity"] == "wave");
    CHECK(first.result["skipped"][0]["why"].get<std::string>().find("vertex()") != std::string::npos);

    const CommandResult again = p.bake(R"({"entity": "rock"})");
    REQUIRE_MESSAGE(again.ok, again.error.dump());
    REQUIRE(again.result["baked"].size() == 1);
    CHECK(again.result["baked"][0]["built"] == false);
    CHECK(again.result["baked"][0]["file"] == made["file"]);
    CHECK(again.result["skipped"].empty());

    const CommandResult none = p.bake(R"({"entity": "plain"})");
    REQUIRE_FALSE(none.ok);
    CHECK(none.error.dump().find("displacementMap") != std::string::npos);
}
