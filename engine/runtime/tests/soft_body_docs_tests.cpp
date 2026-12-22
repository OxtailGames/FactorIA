// The playable scene of docs/SOFT_BODIES_2D.md, loaded and played as the page writes it.
#include <doctest.h>

#include <algorithm>
#include <cmath>

#include <filesystem>
#include <fstream>
#include <sstream>
#include <string>

#include "fa/core/fs.h"
#include "fa/core/log.h"
#include "fa/runtime/engine.h"
#include "fa/scene/components.h"
#include "fa/scene/world.h"
#include "fa_test_paths.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

// The text of the first ``` block of `language` at or after `from`; CRLF checkouts read the same.
std::string fenced(const std::string& page, std::size_t from, const std::string& language) {
    const std::size_t open = page.find("```" + language + "\n", from);
    if (open == std::string::npos) return {};
    const std::size_t start = page.find('\n', open) + 1;
    const std::size_t end = page.find("```", start);
    return end == std::string::npos ? std::string() : page.substr(start, end - start);
}

struct DocProject {
    stdfs::path dir = fs::make_temp_dir("fa_soft_docs").value();
    ~DocProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void put(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
};

}  // namespace

TEST_CASE("soft body docs: the playable scene loads, settles, and its player walks and jumps on the jelly") {
    const std::string root = FA_REPO_ROOT;
    const stdfs::path pagePath =
        stdfs::path(std::u8string(reinterpret_cast<const char8_t*>(root.data()), root.size())) / u8"docs" /
        u8"SOFT_BODIES_2D.md";
    std::ifstream in(pagePath, std::ios::binary);
    REQUIRE(in.good());
    std::stringstream raw;
    raw << in.rdbuf();
    std::string page = raw.str();
    std::erase(page, '\r');

    const std::size_t heading = page.find("## A playable scene");
    REQUIRE(heading != std::string::npos);
    const std::string scene = fenced(page, heading, "json");
    const std::string script = fenced(page, heading, "js");
    REQUIRE(!scene.empty());
    REQUIRE(!script.empty());

    DocProject project;
    project.put("factoria.json",
                R"({"format": "factoria.project/1", "name": "Soft", "mainScene": "scenes/soft.scene.json",
        "display": {"width": 1280, "height": 720},
        "input": {"actions": {"move_left": ["A", "Left"], "move_right": ["D", "Right"], "jump": ["Space"]}}})");
    project.put("scenes/soft.scene.json", scene);
    project.put("scripts/soft_player.js", script);

    EngineConfig config;
    config.projectDir = fs::path_to_utf8(project.dir);
    config.headless = true;
    config.hotReload = false;
    const std::uint64_t seq = log_last_seq();
    Engine engine;
    std::string error;
    REQUIRE_MESSAGE(engine.init(config, nullptr, &error), error);

    World& world = engine.world();
    auto at = [&](const char* id) { return world.world_position(world.find_by_id(id)); };
    for (const char* id : {"jelly", "player", "slime_1", "slime_2", "slime_3", "balloon_1", "balloon_2", "tyre"})
        REQUIRE_MESSAGE(world.alive(world.find_by_id(id)), id);

    const float tyreStart = at("tyre").x;
    engine.step(120);
    // Everything is still inside the room, above the floor's top at y = -300.
    for (const char* id : {"jelly", "player", "slime_1", "slime_2", "slime_3", "balloon_1", "balloon_2", "tyre"}) {
        CHECK_MESSAGE(at(id).y > -300.0f, id);
        CHECK_MESSAGE(std::fabs(at(id).x) < 620.0f, id);
    }
    CHECK(at("tyre").x < tyreStart - 60.0f);
    // The player rests on the jelly, well above the floor.
    CHECK(at("player").y > -225.0f);
    CHECK(at("player").y < -165.0f);

    auto step = [&](int frames, const char* key, const char* action) {
        const auto r =
            engine.commands().call("game.step", Json::object({{"frames", frames}, {key, Json::array({action})}}));
        REQUIRE_MESSAGE(r.ok, r.error.dump());
    };
    const float restY = at("player").y;
    step(1, "press", "jump");
    step(1, "release", "jump");
    float top = restY;
    for (int i = 0; i < 30; ++i) {
        engine.step(1);
        top = std::max(top, at("player").y);
    }
    CHECK(top > restY + 100.0f);
    engine.step(90);

    const float x = at("player").x;
    step(30, "press", "move_right");
    step(1, "release", "move_right");
    CHECK(at("player").x > x + 60.0f);
    CHECK(at("player").y > -300.0f);

    // Nothing to complain about in the scene, its script or its physics (a machine without a GPU or sound may warn).
    for (const LogEntry& entry : recent_logs(4096, LogLevel::Warn, seq))
        if (entry.category == "scene" || entry.category == "script" || entry.category == "physics")
            FAIL_CHECK(entry.message);
    engine.shutdown();
}
