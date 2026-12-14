// game.screenshot {keep} on a real (headless) engine, and game.screenshot_diff over the kept pictures.
#include <doctest.h>

#include <chrono>
#include <filesystem>
#include <format>

#include "fa/core/fs.h"
#include "fa/core/screenshot_files.h"
#include "fa/runtime/engine.h"
#include "fa/tooling/tooling.h"
#include "test_helpers.h"

using namespace fa;
using fa::testing::TempDir;
namespace stdfs = std::filesystem;

TEST_CASE(
    "game.screenshot {keep}: the name is checked, the file stays, the cap prunes the oldest, and the diff reads it") {
    TempDir dir;
    REQUIRE(
        fs::write_text(
            (dir.path / "factoria.json").generic_string(),
            R"({"format":"factoria.project/1","name":"K","id":"com.example.k","mainScene":"scenes/main.scene.json"})")
            .ok());
    REQUIRE(fs::write_text((dir.path / "scenes/main.scene.json").generic_string(),
                           R"({"format":"factoria.scene/1","entities":[]})")
                .ok());
    EngineConfig cfg;
    cfg.projectDir = dir.str();
    cfg.headless = true;
    cfg.hotReload = false;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg, nullptr, &err), err);
    register_tooling_commands(e.commands(), dir.str());
    auto& c = e.commands();
    e.step(1);

    CHECK_FALSE(c.call("game.screenshot", Json::object({{"keep", "Bad Name"}})).ok);
    CHECK_FALSE(c.call("game.screenshot", Json::object({{"keep", "../x"}})).ok);
    CHECK_FALSE(c.call("game.screenshot", Json::object({{"keep", "a"}, {"path", "shots/a.png"}})).ok);

    const stdfs::path shots = dir.path / ".factoria" / "screenshots";
    auto keep = [&](const std::string& name) {
        CommandResult r = c.call("game.screenshot", Json::object({{"keep", name}}));
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        CHECK(r.result["kept"] == name);
        CHECK_FALSE(r.result.contains("temporary"));
        CHECK_FALSE(r.result["$image"].contains("temporary"));
        CHECK_FALSE(discard_temporary_image(r.result["$image"], dir.path));  // not a temporary picture
        CHECK(stdfs::exists(shots / ("keep_" + name + ".png")));
    };
    keep("x");
    keep("y");
    CommandResult diff = c.call("game.screenshot_diff", Json::object({{"a", "keep:x"}, {"b", "keep:y"}}));
    CHECK_MESSAGE(diff.ok, diff.error.dump());

    // The cap: 16 stay. Age the kept pictures (the later the name, the newer), then take one more.
    for (std::size_t i = 0; i < kKeptScreenshotMax; ++i) {
        const std::string name = std::format("old{:02}", i);
        keep(name);
        stdfs::last_write_time(shots / ("keep_" + name + ".png"),
                               stdfs::file_time_type::clock::now() - std::chrono::hours(100 - int(i)));
    }
    stdfs::last_write_time(shots / "keep_x.png", stdfs::file_time_type::clock::now() - std::chrono::hours(200));
    stdfs::last_write_time(shots / "keep_y.png", stdfs::file_time_type::clock::now() - std::chrono::hours(199));
    keep("fresh");
    std::size_t kept = 0;
    for (const auto& f : stdfs::directory_iterator(shots))
        if (f.path().filename().string().rfind("keep_", 0) == 0) ++kept;
    CHECK(kept == kKeptScreenshotMax);
    CHECK_FALSE(stdfs::exists(shots / "keep_x.png"));  // the oldest went
    CHECK(stdfs::exists(shots / "keep_fresh.png"));    // the one just written never does
    e.shutdown();
}
