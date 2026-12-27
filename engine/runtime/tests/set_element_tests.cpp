// scene.set_element: one element of an array field, the write the Inspector makes on a long array.
#include <doctest.h>

#include <filesystem>
#include <fstream>

#include "fa/core/fs.h"
#include "fa/runtime/engine.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1",
  "name": "Set Element Test",
  "id": "com.example.setelement",
  "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" },
  "physics": { "fixedHz": 60, "pixelsPerMeter": 100 }
})";

const char* kScene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "map", "components": { "Transform": {}, "Tilemap": { "width": 3, "height": 2, "tiles": [0, 1, 2, 3, 4, 5] },
                                   "Camera": { "hideTags": ["a", "b"] } } },
    { "id": "bare", "components": { "Transform": {} } }
  ]
})";

struct Session {
    stdfs::path dir;
    Engine engine;
    Session() {
        dir = fs::make_temp_dir("fa_setelement_test").value();
        stdfs::create_directories(dir / "scenes");
        std::ofstream(dir / "factoria.json", std::ios::binary) << kProject;
        std::ofstream(dir / "scenes/main.scene.json", std::ios::binary) << kScene;
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        std::string err;
        REQUIRE_MESSAGE(engine.init(c, nullptr, &err), err);
    }
    ~Session() {
        engine.shutdown();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    CommandResult call(const std::string& cmd, const char* args) {
        return engine.commands().call(cmd, Json::parse(args));
    }
    Json component(const char* name) {
        const CommandResult r = call("scene.get_entity", R"({"id":"map"})");
        REQUIRE(r.ok);
        return r.result["components"][name];
    }
};

}  // namespace

TEST_CASE("scene.set_element: one element is written, checked as the whole array is") {
    Session s;
    const CommandResult r =
        s.call("scene.set_element", R"({"id":"map","component":"Tilemap","field":"tiles","index":4,"value":9})");
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["value"] == 9);
    CHECK(r.result["previous"] == 4);
    CHECK(r.result["index"] == 4);
    CHECK(s.component("Tilemap")["tiles"] == Json::array({0, 1, 2, 3, 9, 5}));
    REQUIRE(s.call("scene.set_element", R"({"id":"map","component":"Camera","field":"hideTags","index":1,"value":"c"})")
                .ok);
    CHECK(s.component("Camera")["hideTags"] == Json::array({"a", "c"}));

    const auto refused = [&](const char* args, const std::string& code, const char* says) {
        INFO(args);
        const CommandResult bad = s.call("scene.set_element", args);
        CHECK_FALSE(bad.ok);
        CHECK(bad.error["code"] == code);
        const std::string message = bad.error["message"].get<std::string>() + " " + bad.error.value("hint", "");
        INFO(message);
        CHECK(message.find(says) != std::string::npos);
    };
    refused(R"({"id":"map","component":"Tilemap","field":"tiles","index":6,"value":1})", "invalid_argument",
            "past the end");
    refused(R"({"id":"map","component":"Tilemap","field":"tiles","index":0,"value":1.5})", "invalid_argument",
            "integer");
    refused(R"({"id":"map","component":"Tilemap","field":"tile","index":0,"value":1})", "invalid_argument", "tiles");
    refused(R"({"id":"map","component":"Tilemap","field":"width","index":0,"value":1})", "invalid_argument",
            "not an array");
    refused(R"({"id":"bare","component":"Tilemap","field":"tiles","index":0,"value":1})", "not_found",
            "scene.set_component");
    refused(R"({"id":"map","component":"Tilemap","field":"tiles","index":0,"value":1,"expectedRevision":1})",
            "stale_revision", "revision");
    CHECK(s.component("Tilemap")["tiles"] == Json::array({0, 1, 2, 3, 9, 5}));
}
