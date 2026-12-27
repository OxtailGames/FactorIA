// scene.set_components: one component of several entities in one call, the write the Inspector makes on a selection.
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
  "name": "Set Components Test",
  "id": "com.example.setcomponents",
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
        dir = fs::make_temp_dir("fa_setcomponents_test").value();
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
    Json entity(const char* id) {
        const CommandResult r = engine.commands().call("scene.get_entity", Json::object({{"id", id}}));
        REQUIRE(r.ok);
        return r.result;
    }
};

}  // namespace

TEST_CASE("scene.set_components: each entity gets its own fields, and a missing component is added") {
    Session s;
    const std::uint64_t mapWas = s.engine.world().entity_revision(s.engine.world().find("map"));
    const CommandResult r = s.call("scene.set_components", R"({"component":"Camera","entities":[
        {"id":"map","fields":{"orthoSize":2}}, {"id":"bare","fields":{"orthoSize":3}}]})");
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["component"] == "Camera");
    CHECK(r.result["count"] == 2);
    REQUIRE(r.result["revisions"].size() == 2);
    CHECK(r.result["revisions"][0] == s.entity("map")["revision"]);
    CHECK(r.result["revisions"][0] != mapWas);
    CHECK(s.entity("map")["components"]["Camera"]["orthoSize"] == 2);
    CHECK(s.entity("map")["components"]["Camera"]["hideTags"] == Json::array({"a", "b"}));
    CHECK(s.entity("bare")["components"]["Camera"]["orthoSize"] == 3);
}

TEST_CASE("scene.set_components: one entity that refuses leaves every entity as it was") {
    Session s;
    const auto scene = [&] { return Json::array({s.entity("map")["components"], s.entity("bare")["components"]}); };
    const Json before = scene();
    const auto refused = [&](const char* args, const std::string& code, const char* says) {
        INFO(args);
        const CommandResult bad = s.call("scene.set_components", args);
        CHECK_FALSE(bad.ok);
        CHECK(bad.error["code"] == code);
        const std::string message = bad.error["message"].get<std::string>() + " " + bad.error.value("hint", "");
        INFO(message);
        CHECK(message.find(says) != std::string::npos);
        CHECK(scene() == before);
    };
    // the first is written and then put back: a changed component, and an added one
    refused(R"({"component":"Transform","entities":[{"id":"map","fields":{"rotation":[0,0,5]}},
                {"id":"bare","fields":{"rotation":"x"}}]})",
            "invalid_argument", "/entities/1/fields");
    refused(R"({"component":"Camera","entities":[{"id":"bare","fields":{"orthoSize":3}},
                {"id":"map","fields":{"orthoSiz":3}}]})",
            "invalid_argument", "orthoSize");
    refused(R"({"component":"EntityInfo","entities":[{"id":"map","fields":{"name":"Changed"}},
                {"id":"bare","fields":{"active":7}}]})",
            "invalid_argument", "/entities/1/fields");
    CHECK(s.entity("map").value("name", "") != "Changed");
    // the one that refuses had taken its name before its tags were read
    refused(R"({"component":"EntityInfo","entities":[{"id":"bare","fields":{"name":"Changed","tags":5}}]})",
            "invalid_argument", "/entities/0/fields");
    CHECK(s.entity("bare").value("name", "") != "Changed");
    refused(R"({"component":"Transform","entities":[{"id":"map","fields":{"rotation":[0,0,5]}},
                {"id":"nobody","fields":{"rotation":[0,0,5]}}]})",
            "not_found", "/entities/1");
    refused(R"({"component":"Transform","entities":[{"id":"map","fields":{"rotation":[0,0,5]}},
                {"id":"map","fields":{"rotation":[0,0,6]}}]})",
            "invalid_argument", "listed twice");
    refused(R"({"component":"Transform","entities":[{"id":"map","fields":{"rotation":[0,0,5]}},
                {"id":"bare","fields":{"rotation":[0,0,5]},"expectedRevision":1}]})",
            "stale_revision", "/entities/1");
    refused(R"({"component":"EntityInfo","entities":[{"id":"bare","fields":{"id":"other"}}]})", "invalid_argument",
            "one at a time");
    refused(R"({"component":"SceneSettings","entities":[{"id":"bare"}]})", "invalid_argument", "SceneSettings");
    refused(R"({"component":"Transfom","entities":[{"id":"bare"}]})", "not_found", "Transform");
}

TEST_CASE("scene.set_components: merge patches each entity's own value") {
    Session s;
    REQUIRE(s.call("scene.set_component", R"({"id":"map","component":"Script","fields":{"props":{"a":1,"b":2}}})").ok);
    const CommandResult r = s.call("scene.set_components", R"({"component":"Script","merge":true,"entities":[
        {"id":"map","fields":{"props":{"b":3}}}, {"id":"bare","fields":{"props":{"c":4}}}]})");
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(s.entity("map")["components"]["Script"]["props"] == Json::object({{"a", 1}, {"b", 3}}));
    CHECK(s.entity("bare")["components"]["Script"]["props"] == Json::object({{"c", 4}}));
}
