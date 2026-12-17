// LipSync through the real engine: a *.visemes.json read from the project drives the mouth of a Puppet2D on the fixed step, and a
// track file that changes on disk is read again.
#include <chrono>
#include <filesystem>
#include <fstream>
#include <string>

#include "doctest.h"
#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/scene/components.h"
#include "fa/scene/puppet2d.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {
std::string track_json(const char* viseme, double seconds) {
    return std::string(R"({"format":"factoria.visemes/1","seconds":)") + std::to_string(seconds) +
           R"(,"cues":[{"t":0,"viseme":"sil"},{"t":0.1,"viseme":")" + viseme + R"("}]})";
}
}  // namespace

TEST_CASE(
    "lip sync: a visemes track moves the mouth of a Puppet2D in the running engine, and a changed file is read again") {
    const stdfs::path dir = fs::make_temp_dir("fa_lipsync").value();
    stdfs::create_directories(dir / "assets");
    REQUIRE(
        fs::write_text((dir / "factoria.json").generic_string(),
                       R"({"format":"factoria.project/1","name":"G","id":"com.example.g","mainScene":"main.scene.json",
                               "display":{"width":64,"height":64},"physics":{"fixedHz":60}})")
            .ok());
    const stdfs::path track = dir / "assets/hello.visemes.json";
    REQUIRE(fs::write_text(track.generic_string(), track_json("aa", 30.0)).ok());
    REQUIRE(fs::write_text((dir / "main.scene.json").generic_string(),
                           R"({"format":"factoria.scene/1","entities":[
      {"id":"cam","components":{"Camera":{}}},
      {"id":"hero","components":{"Transform":{},"Puppet2D":{},
        "LipSync":{"visemes":"assets/hello.visemes.json","playing":true,"smoothing":0}}}]})")
                .ok());
    EngineConfig c;
    c.projectDir = dir.generic_string();
    c.headless = true;
    c.hotReload = false;
    c.hotReloadAssets = true;
    c.memoryStorage = true;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    e.step(30);
    const Entity hero = e.world().find("hero");
    REQUIRE(!hero.is_null());
    const Puppet2D* pd = e.world().get<Puppet2D>(hero);
    REQUIRE(pd != nullptr);
    CHECK(pd->mouthOpen == doctest::Approx(0.8f).epsilon(0.05));
    CHECK(pd->mouthRound < 0.01f);
    CHECK(e.world().get<LipSync>(hero)->viseme == "aa");

    // The file changes on disk: the watcher drops the cached track and the playing mouth carries on in the new one.
    REQUIRE(fs::write_text(track.generic_string(), track_json("O", 30.0)).ok());
    stdfs::last_write_time(track, stdfs::file_time_type::clock::now() + std::chrono::seconds(30));
    e.step(60);
    CHECK(pd->mouthRound == doctest::Approx(0.8f).epsilon(0.05));
    CHECK(pd->mouthOpen == doctest::Approx(0.5f).epsilon(0.05));
    e.shutdown();
    std::error_code ec;
    stdfs::remove_all(dir, ec);
}

TEST_CASE("lip sync: a track that was missing is read when it exists, with hot reload off") {
    const stdfs::path dir = fs::make_temp_dir("fa_lipsync_late").value();
    stdfs::create_directories(dir / "assets");
    REQUIRE(
        fs::write_text((dir / "factoria.json").generic_string(),
                       R"({"format":"factoria.project/1","name":"G","id":"com.example.g","mainScene":"main.scene.json",
                               "display":{"width":64,"height":64},"physics":{"fixedHz":60}})")
            .ok());
    const stdfs::path track = dir / "assets/late.visemes.json";
    REQUIRE(fs::write_text((dir / "main.scene.json").generic_string(),
                           R"({"format":"factoria.scene/1","entities":[
      {"id":"cam","components":{"Camera":{}}},
      {"id":"hero","components":{"Transform":{},"Puppet2D":{},
        "LipSync":{"visemes":"assets/late.visemes.json","playing":true,"smoothing":0}}}]})")
                .ok());
    EngineConfig c;
    c.projectDir = dir.generic_string();
    c.headless = true;
    c.hotReload = false;
    c.hotReloadAssets = false;
    c.memoryStorage = true;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    e.step(10);  // the file does not exist: the voice does not start
    const Entity hero = e.world().find("hero");
    REQUIRE(!hero.is_null());
    LipSync* lip = e.world().get<LipSync>(hero);
    REQUIRE(lip != nullptr);
    CHECK_FALSE(lip->playing);
    // The track is made later in the session: the next start reads it (a read error is not remembered).
    REQUIRE(fs::write_text(track.generic_string(), track_json("aa", 30.0)).ok());
    lip->playing = true;
    e.step(30);
    const Puppet2D* pd = e.world().get<Puppet2D>(hero);
    REQUIRE(pd != nullptr);
    CHECK(lip->playing);
    CHECK(pd->mouthOpen == doctest::Approx(0.8f).epsilon(0.05));
    e.shutdown();
    std::error_code ec;
    stdfs::remove_all(dir, ec);
}
