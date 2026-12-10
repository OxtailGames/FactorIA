// Commands by feature profile (runtime/command_features.h, docs/design/ARCHITECTURE_CORE.md, "Feature profiles"): the table names
// only commands that exist, and a playable-like profile leaves the cut ones out with the teaching error and keeps the rest.
#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <string>

#include "fa/core/features.h"
#include "fa/core/fs.h"
#include "fa/core/reflect.h"
#include "fa/runtime/command_features.h"
#include "fa/runtime/engine.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1",
  "name": "Command Features Test",
  "id": "com.example.commandfeatures",
  "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" },
  "physics": { "fixedHz": 60, "pixelsPerMeter": 100 }
})";

const char* kScene = R"({
  "format": "factoria.scene/1",
  "entities": [ { "id": "cam", "name": "Camera", "components": { "Camera": { "clearColor": "#202020" } } } ]
})";

struct TempProject {
    stdfs::path dir;
    TempProject() {
        dir = fs::make_temp_dir("fa_command_features_test").value();
        stdfs::create_directories(dir / "scenes");
        std::ofstream(dir / "factoria.json", std::ios::binary) << kProject;
        std::ofstream(dir / "scenes/main.scene.json", std::ios::binary) << kScene;
    }
    ~TempProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
};

// Sets the run-time profile for one test and puts the full one back.
struct ProfileScope {
    explicit ProfileScope(const FeatureSet& fs) { set = set_player_features(fs); }
    ~ProfileScope() { set_player_features(FeatureSet::full()); }
    bool set = false;
};

EngineConfig headless_config(const TempProject& p) {
    EngineConfig c;
    c.projectDir = p.dir.generic_string();
    c.headless = true;
    c.hotReload = false;
    return c;
}

bool covers(const std::string& name, std::string_view entry) {
    if (entry.back() == '.') return name.compare(0, entry.size(), entry) == 0;
    return name == entry;
}

}  // namespace

TEST_CASE("command features: every name of the table is a command of the full engine, and the table has no duplicates") {
    TempProject p;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(headless_config(p), nullptr, &err), err);
    const auto table = command_features();
    CHECK(table.size() > 10);
    for (std::size_t i = 0; i < table.size(); ++i) {
        const CommandFeature& cf = table[i];
        bool found = false;
        for (const CommandInfo* info : e.commands().list())
            if (covers(info->name, cf.name)) found = true;
        CHECK_MESSAGE(found, "command_features() names '" << cf.name << "', which no command of the full engine matches");
        for (std::size_t j = i + 1; j < table.size(); ++j) CHECK(table[i].name != table[j].name);
        Feature f{};
        REQUIRE(command_feature_of(cf.name, f));
        CHECK(f == cf.feature);
    }
    Feature f{};
    CHECK(command_feature_of("compute.dispatch", f));
    CHECK(f == Feature::ComputeShaders);
    CHECK_FALSE(command_feature_of("game.step", f));
    CHECK_FALSE(command_feature_of("nav.find_tile_path", f));
}

TEST_CASE("command features: a playable-like profile leaves the cut commands out and keeps the others") {
    if (kFeaturesFixed) return;  // a tree that fixed its profile cannot change it
    TempProject p;
    ProfileScope scope(FeatureSet::playable());
    REQUIRE(scope.set);
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(headless_config(p), nullptr, &err), err);
    const CommandRegistry& cmds = e.commands();

    for (const CommandFeature& cf : command_features()) {
        for (const CommandInfo* info : cmds.list()) CHECK_MESSAGE(!covers(info->name, cf.name), info->name << " is registered");
        const auto gone = cmds.find_unavailable(cf.name.back() == '.' ? std::string(cf.name) + "x" : std::string(cf.name));
        REQUIRE(gone.has_value());
        CHECK(gone->feature == cf.feature);
    }

    const CommandResult cut = cmds.call("game.screenshot", Json::object());
    CHECK_FALSE(cut.ok);
    CHECK(cut.error.value("code", std::string()) == "feature_unavailable");
    CHECK(cut.error.value("message", std::string()).find("not in this player") != std::string::npos);
    CHECK(cut.error.value("message", std::string()).find("game.screenshot") != std::string::npos);
    CHECK_FALSE(cut.error.value("hint", std::string()).empty());
    CHECK(cmds.call("compute.dispatch", Json::object()).error.value("code", std::string()) == "feature_unavailable");
    CHECK(cmds.call("platform.state", Json::object()).error.value("code", std::string()) == "feature_unavailable");
    CHECK(cmds.call("nav.bake", Json::object()).error.value("code", std::string()) == "feature_unavailable");

    // What stays: the game, the scene, 2D physics and tile navigation, the 2D look.
    CHECK(cmds.call("engine.info", Json::object()).ok);
    CHECK(cmds.call("game.step", Json::object({{"frames", 1}})).ok);
    CHECK(cmds.has("physics.raycast"));
    CHECK(cmds.has("nav.find_tile_path"));
    CHECK(cmds.has("postprocess.get"));
    CHECK(cmds.has("graphics.backend"));

    // Every command that is registered still declares its capabilities.
    for (const CommandInfo* info : cmds.list())
        CHECK_MESSAGE(info->capabilitiesDeclared, info->name << " declares no capabilities");
}

TEST_CASE("command features: a component the scene table marks unavailable answers the teaching error") {
    if (kFeaturesFixed) return;
    TempProject p;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(headless_config(p), nullptr, &err), err);
    TypeRegistry::global().mark_unavailable("FakeCutComponent", Feature::Terrain);
    const CommandResult r = e.commands().call(
        "scene.set_component", Json::object({{"id", "Camera"}, {"component", "FakeCutComponent"}, {"fields", Json::object()}}));
    TypeRegistry::global().unmark_unavailable("FakeCutComponent");
    CHECK_FALSE(r.ok);
    CHECK(r.error.value("code", std::string()) == "feature_unavailable");
    CHECK(r.error.value("message", std::string()).find("FakeCutComponent is not in this player") != std::string::npos);
    CHECK(r.error.value("message", std::string()).find("Did you mean") == std::string::npos);
}
