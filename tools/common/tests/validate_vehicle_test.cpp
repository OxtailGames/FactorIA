// factoria validate: vehicles against the rest of the scene and the project's ground surfaces.
#include <doctest.h>

#include <filesystem>
#include <string>

#include "fa/scene/serialize.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/validate.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

TEST_CASE("validate: a sail in a scene without vehicles or colliders is checked") {
    testing::TempDir tmp;
    REQUIRE(create_project(tmp.sub("game"), "2d-empty").ok());
    const stdfs::path dir = tmp.path / "game";
    auto scene = load_json_file((dir / "scenes/main.scene.json").string());
    REQUIRE(scene.ok());
    (*scene)["entities"].push_back(
        Json::object({{"id", "canvas"}, {"components", Json::parse(R"({"Transform": {}, "Sail": {}})")}}));
    REQUIRE(save_scene_json_file((dir / "scenes/main.scene.json").string(), *scene).ok());
    const ValidationReport r = validate_project(dir.string());
    int found = 0;
    for (const auto* list : {&r.errors, &r.warnings})
        for (const ValidationIssue& e : *list) found += e.message.find("'canvas'") != std::string::npos ? 1 : 0;
    CHECK(found == 1);
}

TEST_CASE("validate: a wheel without a vehicle is an error and a project surface is a known name") {
    testing::TempDir tmp;
    REQUIRE(create_project(tmp.sub("game"), "2d-empty").ok());
    const stdfs::path dir = tmp.path / "game";
    auto project = load_json_file((dir / "factoria.json").string());
    REQUIRE(project.ok());
    (*project)["surfaces"] = Json::parse(R"({"mud": {"base": "dirt"}})");
    REQUIRE(save_scene_json_file((dir / "factoria.json").string(), *project).ok());

    auto scene = load_json_file((dir / "scenes/main.scene.json").string());
    REQUIRE(scene.ok());
    auto add = [&](const char* id, const char* components) {
        (*scene)["entities"].push_back(Json::object({{"id", id}, {"components", Json::parse(components)}}));
    };
    add("lonely", R"({"Transform": {}, "Wheel": {}})");
    add("bog", R"({"Transform": {}, "Collider3D": {"surface": "mud"}, "RigidBody3D": {"type": "static"}})");
    add("moon", R"({"Transform": {"position": [9, 0, 0]}, "Collider3D": {"surface": "regolith"},
                    "RigidBody3D": {"type": "static"}})");
    REQUIRE(save_scene_json_file((dir / "scenes/main.scene.json").string(), *scene).ok());

    // A prefab a script spawns is checked too; one that is only a wheel is right.
    stdfs::create_directories(dir / "prefabs");
    const auto prefab = [&](const char* name, const char* components) {
        const Json file =
            Json::object({{"entity", Json::object({{"id", name}, {"components", Json::parse(components)}})}});
        REQUIRE(save_scene_json_file((dir / "prefabs" / (std::string(name) + ".prefab.json")).string(), file).ok());
    };
    prefab("rim", R"({"Transform": {}, "Wheel": {}})");
    prefab("slab", R"({"Transform": {}, "Collider3D": {"surface": "asfalt"}, "RigidBody3D": {"type": "static"}})");

    const ValidationReport r = validate_project(dir.string());
    int lonely = 0, moon = 0, slab = 0;
    for (const ValidationIssue& e : r.errors) {
        CHECK(e.message.find("'bog'") == std::string::npos);
        if (e.message.find("'lonely'") != std::string::npos) ++lonely;
        if (e.message.find("regolith") != std::string::npos) ++moon;
        if (e.message.find("asfalt") != std::string::npos) ++slab;
        CHECK(e.message.find("'rim'") == std::string::npos);
        if (e.message.find("'lonely'") != std::string::npos) CHECK(e.file == "scenes/main.scene.json");
    }
    CHECK(lonely == 1);
    CHECK(moon == 1);
    CHECK(slab == 1);
}
