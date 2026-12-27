// xr.info through the engine, against the simulated OpenXR runtime (engine/platform/tests/programs/xr_fake): what it
// says, that it closes what it opens, that it takes no arguments and that a player without XR does not have it.
// Nothing here looks at the runtime of this machine: every case names its manifest.
#include <doctest.h>

#include <filesystem>
#include <fstream>

#include "fa/core/features.h"
#include "fa/core/fs.h"
#include "fa/platform/xr.h"
#include "fa/runtime/engine.h"

#if defined(FA_XR_FAKE_MANIFEST)
#include "programs/xr_fake/fake_client.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

struct XrProject {
    stdfs::path dir;
    XrProject() {
        dir = fs::make_temp_dir("fa_xr_cmd_test").value();
        put("factoria.json", R"({"format": "factoria.project/1", "name": "XR Test", "id": "com.example.xr",
                                 "mainScene": "scenes/main.scene.json"})");
        put("scenes/main.scene.json", R"({"format": "factoria.scene/1", "entities": []})");
    }
    ~XrProject() {
        xr::set_default_runtime_manifest({});
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void put(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    EngineConfig config() const {
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.graphics = false;
        c.hotReload = false;
        return c;
    }
};

Json info(Engine& e) {
    auto r = e.commands().call("xr.info", Json::object());
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    return r.result;
}

bool has_entry(const Json& list, const char* value) {
    for (const Json& item : list)
        if (item == value) return true;
    return false;
}

}  // namespace

TEST_CASE("xr commands: xr.info says what the runtime and the headset offer, and leaves nothing open") {
    XrProject p;
    const fa_xr_fake::Control& runtime = fa_xr_fake::control();
    runtime.reset();
    runtime.bounds(2.5f, 1.75f);
    xr::set_default_runtime_manifest(fa_xr_fake::manifest());
    Engine engine;
    std::string err;
    REQUIRE_MESSAGE(engine.init(p.config(), nullptr, &err), err);
    REQUIRE(engine.commands().info("xr.info") != nullptr);
    CHECK(engine.commands().info("xr.info")->readOnly);
    CHECK(runtime.calls("xrCreateInstance") == 0);  // a game that does not ask opens nothing

    const Json r = info(engine);
    CHECK(r.value("installed", false));
    CHECK(r.value("headset", false));
    CHECK(r.value("state", "") == "off");
    CHECK(r.value("tested", "") == "only with the simulated runtime: not yet verified on a headset");
    REQUIRE(r.contains("runtime"));
    CHECK(r.at("runtime").value("name", "") != "");
    CHECK(r.at("runtime").value("version", "") != "");
    CHECK(r.value("apiVersion", "") == "1.1");
    REQUIRE(r.contains("extensions"));
    CHECK(has_entry(r.at("extensions"), "XR_MND_headless"));
    REQUIRE(r.contains("system"));
    CHECK(r.at("system").value("name", "") != "");
    REQUIRE(r.contains("views"));
    CHECK(r.at("views").value("count", 0) == 2);
    REQUIRE(r.contains("spaces"));
    CHECK(has_entry(r.at("spaces"), "stage"));
    REQUIRE(r.contains("bounds"));
    CHECK(r.at("bounds").value("width", 0.0) == doctest::Approx(2.5));
    CHECK(r.at("bounds").value("depth", 0.0) == doctest::Approx(1.75));
    CHECK_FALSE(r.contains("problem"));
    CHECK(std::string(runtime.violations()) == "");
    CHECK(runtime.liveHandles() == 0);

    auto refused = engine.commands().call("xr.info", Json{{"manifest", "other.json"}});
    CHECK_FALSE(refused.ok);
    CHECK(refused.error.dump().find("manifest") != std::string::npos);
}

TEST_CASE("xr commands: xr.info says why a runtime cannot be used") {
    XrProject p;
    p.put("broken.json", "{\"file_format_version\": \"1.0.0\"}");
    xr::set_default_runtime_manifest(p.dir / "broken.json");
    Engine engine;
    std::string err;
    REQUIRE_MESSAGE(engine.init(p.config(), nullptr, &err), err);
    const Json r = info(engine);
    CHECK(r.value("state", "") == "off");
    CHECK_FALSE(r.value("headset", true));
    CHECK_FALSE(r.contains("runtime"));
    REQUIRE(r.contains("problem"));
    CHECK(r.at("problem").value("message", "").find("/runtime") != std::string::npos);
    CHECK(r.at("problem").value("hint", "") != "");
}

TEST_CASE(
    "xr commands: xr.info says how old the poses are when a frame is seen, where the runtime converts the clock") {
#if defined(_WIN32)
    const char* extension = "XR_KHR_win32_convert_performance_counter_time";
#else
    const char* extension = "XR_KHR_convert_timespec_time";
#endif
    for (const bool offered : {true, false}) {
        CAPTURE(offered);
        XrProject p;
        const fa_xr_fake::Control& runtime = fa_xr_fake::control();
        runtime.reset();
        if (offered) runtime.extension(extension, 1);
        runtime.set("poseAgeUs", 18000);
        xr::set_default_runtime_manifest(fa_xr_fake::manifest());
        Engine engine;
        std::string err;
        REQUIRE_MESSAGE(engine.init(p.config(), nullptr, &err), err);
        REQUIRE(engine.commands().call("xr.start", Json::object()).ok);
        for (int i = 0; i < 5; ++i) engine.frame(1.0 / 60.0);
        const Json r = info(engine);
        REQUIRE(r.contains("timing"));
        REQUIRE(r.at("timing").contains("latencyMs"));
        if (offered)
            CHECK(r.at("timing").at("latencyMs") == 18.0);
        else
            CHECK(r.at("timing").at("latencyMs") == "unknown");
        CHECK(std::string(runtime.violations()) == "");
    }
}

TEST_CASE("xr commands: a player without XR has no xr.info") {
    XrProject p;
    struct ProfileScope {
        ProfileScope() { set_player_features(player_features().without(Feature::XR)); }
        ~ProfileScope() { set_player_features(FeatureSet::full()); }
    } scope;
    Engine engine;
    std::string err;
    REQUIRE_MESSAGE(engine.init(p.config(), nullptr, &err), err);
    CHECK(engine.commands().info("xr.info") == nullptr);
    CHECK_FALSE(FeatureSet::playable().has(Feature::XR));
}

#endif
