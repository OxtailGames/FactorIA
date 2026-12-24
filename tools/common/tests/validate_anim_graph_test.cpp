// factoria validate: the Animator's state machine, inline and in *.animgraph.json files.
#include <doctest.h>

#include <filesystem>

#include "asset_test_helpers.h"
#include "fa/scene/serialize.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/validate.h"
#include "fa_test_paths.h"  // FA_REPO_ROOT
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kClip = R"({"format":"factoria.anim/1","duration":1,"loop":true,"tracks":[
  {"field":"rotation.z","keys":[{"t":0,"value":-20},{"t":1,"value":20}]}]})";

const char* kGraph = R"({"format":"factoria.animgraph/1","params":{"speed":0},
  "states":{"idle":{"clip":"walk"},"walk":{"clip":"walk"}},
  "transitions":[{"from":"idle","to":"walk","when":"speed > 1"},{"from":"walk","to":"idle","when":"speed < 1"}]})";

const ValidationIssue* at(const std::vector<ValidationIssue>& list, const std::string& file,
                          const std::string& pointer) {
    for (const ValidationIssue& i : list)
        if (i.file == file && i.pointer.ends_with(pointer)) return &i;
    return nullptr;
}

// A project whose hero has an Animator with these fields, playing the clip "walk".
stdfs::path make_project(testing::TempDir& tmp, const char* fields) {
    REQUIRE(create_project(tmp.sub("game"), "2d-empty").ok());
    const stdfs::path dir = tmp.path / "game";
    auto scene = load_json_file((dir / "scenes/main.scene.json").string());
    REQUIRE(scene.ok());
    Json hero = Json::parse(R"({"id":"hero","name":"hero","components":{"Animator":{}}})");
    hero["components"]["Animator"] = Json::parse(fields);
    hero["components"]["Animator"]["clips"] = Json::parse(R"({"walk":"anim/walk.anim.json"})");
    (*scene)["entities"].push_back(hero);
    REQUIRE(save_scene_json_file((dir / "scenes/main.scene.json").string(), *scene).ok());
    testing::write_all(dir / "anim/walk.anim.json", kClip);
    return dir;
}

void show(const ValidationReport& r) {
    for (const auto& e : r.errors) MESSAGE(e.to_string());
    for (const auto& w : r.warnings) MESSAGE(w.to_string());
}

}  // namespace

TEST_CASE("validate: an Animator with a sound graph file passes") {
    testing::TempDir tmp;
    const stdfs::path dir = make_project(tmp, R"({"graph":"anim/hero.animgraph.json"})");
    testing::write_all(dir / "anim/hero.animgraph.json", kGraph);
    const ValidationReport r = validate_project(dir.string());
    show(r);
    CHECK(r.ok);
    CHECK_FALSE(at(r.warnings, "anim/hero.animgraph.json", ""));
}

TEST_CASE("validate: what is wrong in an Animator's inline machine names the pointer and the column") {
    testing::TempDir tmp;
    const stdfs::path dir = make_project(tmp, R"({"params":{"speed":0},
        "states":{"idle":{"clip":"walk"},"walk":{"clip":"wlak"},"lost":{"clip":"walk"}},
        "transitions":[{"from":"idle","to":"walk","when":"speed >"},{"from":"walk","to":"ilde","when":"sped > 1"}],
        "layers":[{"name":"arm","states":{"down":{"clip":"walk"}},"transitions":[{"to":"up","when":"speed > 0"}]}]})");
    const ValidationReport r = validate_project(dir.string());
    show(r);
    CHECK_FALSE(r.ok);
    const std::string scene = "scenes/main.scene.json";
    const ValidationIssue* syntax = at(r.errors, scene, "/components/Animator/transitions/0/when");
    REQUIRE(syntax);
    CHECK(syntax->message.find("column 8") != std::string::npos);
    const ValidationIssue* name = at(r.errors, scene, "/components/Animator/transitions/1/when");
    REQUIRE(name);
    CHECK(name->message.find("Did you mean 'speed'?") != std::string::npos);
    CHECK(at(r.errors, scene, "/components/Animator/transitions/1/to"));
    CHECK(at(r.errors, scene, "/components/Animator/states/walk/clip"));
    CHECK(at(r.errors, scene, "/components/Animator/layers/0/transitions/0/to"));
    CHECK(at(r.warnings, scene, "/components/Animator/states/lost"));
}

TEST_CASE("validate: a graph file that is wrong names the file and the JSON pointer") {
    testing::TempDir tmp;
    const stdfs::path dir = make_project(tmp, R"({"graph":"anim/hero.animgraph.json"})");
    testing::write_all(dir / "anim/hero.animgraph.json", R"({"format":"factoria.animgraph/1",
        "states":{"idle":{"clip":"run"}},"transitions":[{"from":"idle","to":"gone","when":"true"}]})");
    // Named by nothing, but still checked: one with the wrong shape, one whose machine is wrong.
    testing::write_all(dir / "anim/shape.animgraph.json", R"({"format":"factoria.animgraph/1","states":[]})");
    testing::write_all(dir / "anim/loose.animgraph.json", R"({"format":"factoria.animgraph/1",
        "states":{"a":{}},"transitions":[{"from":"a","to":"b","when":"x >"}]})");
    testing::write_all(dir / "anim/syntax.animgraph.json", "{ not json");
    const ValidationReport r = validate_project(dir.string());
    show(r);
    CHECK_FALSE(r.ok);
    CHECK(at(r.errors, "anim/hero.animgraph.json", "/states/idle/clip"));
    CHECK(at(r.errors, "anim/hero.animgraph.json", "/transitions/0/to"));
    CHECK(at(r.errors, "anim/shape.animgraph.json", "/states"));
    CHECK(at(r.errors, "anim/loose.animgraph.json", "/transitions/0/to"));
    CHECK(at(r.errors, "anim/loose.animgraph.json", "/transitions/0/when"));
    CHECK(at(r.errors, "anim/syntax.animgraph.json", ""));
}

TEST_CASE("validate: what depends on the Animator names it, for each Animator that shares the graph") {
    testing::TempDir tmp;
    const stdfs::path dir = make_project(tmp, R"({"graph":"anim/hero.animgraph.json"})");
    const std::string scenePath = (dir / "scenes/main.scene.json").string();
    auto scene = load_json_file(scenePath);
    REQUIRE(scene.ok());
    Json twin = (*scene)["entities"].back();
    twin["id"] = "twin";
    twin["name"] = "twin";
    (*scene)["entities"].push_back(twin);
    REQUIRE(save_scene_json_file(scenePath, *scene).ok());
    testing::write_all(dir / "anim/hero.animgraph.json", R"({"format":"factoria.animgraph/1","params":{"speed":0},
        "states":{"idle":{"clip":"walk"},"jump":{"clip":"jmup"}},
        "transitions":[{"from":"idle","to":"jump","when":"armed > 0"}]})");
    const ValidationReport r = validate_project(dir.string());
    show(r);
    for (const char* pointer : {"/states/jump/clip", "/transitions/0/when"}) {
        INFO(pointer);
        int hero = 0, other = 0;
        for (const ValidationIssue& i : r.errors) {
            if (i.file != "anim/hero.animgraph.json" || !i.pointer.ends_with(pointer)) continue;
            hero += i.message.find("'hero'") != std::string::npos ? 1 : 0;
            other += i.message.find("'twin'") != std::string::npos ? 1 : 0;
        }
        CHECK(hero == 1);
        CHECK(other == 1);
    }
}

TEST_CASE("validate: an Animator whose graph file is missing") {
    testing::TempDir tmp;
    const stdfs::path dir = make_project(tmp, R"({"graph":"anim/heor.animgraph.json"})");
    testing::write_all(dir / "anim/hero.animgraph.json", kGraph);
    const ValidationReport r = validate_project(dir.string());
    show(r);
    CHECK_FALSE(r.ok);
    CHECK(at(r.errors, "scenes/main.scene.json", "/components/Animator/graph"));
}

TEST_CASE("validate: a blend state of a 2D clip Animator is an error") {
    testing::TempDir tmp;
    const stdfs::path dir = make_project(tmp, R"({"states":{"move":{"blend":{"type":"1d","x":"v",
        "points":[{"clip":"walk","at":0}]}}},"params":{"v":0}})");
    const ValidationReport r = validate_project(dir.string());
    show(r);
    CHECK_FALSE(r.ok);
    CHECK(at(r.errors, "scenes/main.scene.json", "/Animator/states/move/blend"));
}

TEST_CASE("validate: the blend states of a skinned Animator") {
    testing::TempDir tmp;
    REQUIRE(create_project(tmp.sub("game"), "2d-empty").ok());
    const stdfs::path dir = tmp.path / "game";
    stdfs::create_directories(dir / "models");
    stdfs::copy_file(stdfs::path(FA_REPO_ROOT) / "engine/render/tests/data/skinned_two_bone.gltf",
                     dir / "models/rig.gltf");
    const auto clip = [&](const char* name, const char* loop) {
        testing::write_all(dir / "anim" / (std::string(name) + ".anim.json"),
                           std::string(R"({"format":"factoria.anim3d/1","duration":1,"loop":)") + loop +
                               R"(,"tracks":[{"bone":"Tip","channel":"rotation","keys":[{"t":0,"value":[0,0,0]},
                                  {"t":1,"value":[0,0,0]}]}]})");
    };
    clip("walk", "true");
    clip("jump", "false");
    testing::write_all(dir / "anim/hero.animgraph.json", R"({"format":"factoria.animgraph/1","params":{"v":0},
        "markers":{"walk":[{"name":"footL","time":2}]},
        "states":{"mixed":{"blend":{"type":"1d","x":"v","points":[{"clip":"walk","at":0},{"clip":"jump","at":1}]}},
                  "said":{"loop":true,"blend":{"type":"1d","x":"w",
                      "points":[{"clip":"walk","at":0},{"clip":"jmp","at":1}]}}},
        "transitions":[{"from":"mixed","to":"said","when":"v > 1"}]})");
    auto scene = load_json_file((dir / "scenes/main.scene.json").string());
    REQUIRE(scene.ok());
    (*scene)["entities"].push_back(Json::parse(R"({"id":"hero","name":"hero","components":{
        "MeshRenderer":{"mesh":"models/rig.gltf"},"MotionMatcher":{},
        "Animator":{"graph":"anim/hero.animgraph.json",
                    "clips":{"walk":"anim/walk.anim.json","jump":"anim/jump.anim.json"}}}})"));
    REQUIRE(save_scene_json_file((dir / "scenes/main.scene.json").string(), *scene).ok());
    const ValidationReport r = validate_project(dir.string());
    show(r);
    const std::string graph = "anim/hero.animgraph.json";
    CHECK(at(r.errors, graph, "/states/mixed/blend/points"));  // loops and does not
    CHECK(at(r.errors, graph, "/states/said/blend/x"));        // no parameter `w`
    CHECK(at(r.errors, graph, "/states/said/blend/points"));   // no clip `jmp`
    CHECK(at(r.warnings, graph, "/markers/walk/0/time"));
    CHECK(at(r.warnings, "scenes/main.scene.json", "/components/Animator"));
}

TEST_CASE("validate: a marker after the end of its clip, in a graph without blends") {
    testing::TempDir tmp;
    REQUIRE(create_project(tmp.sub("game"), "2d-empty").ok());
    const stdfs::path dir = tmp.path / "game";
    stdfs::create_directories(dir / "models");
    stdfs::create_directories(dir / "anim");
    stdfs::copy_file(stdfs::path(FA_REPO_ROOT) / "engine/render/tests/data/skinned_two_bone.gltf",
                     dir / "models/rig.gltf");
    testing::write_all(dir / "anim/hero.animgraph.json", R"({"format":"factoria.animgraph/1",
        "markers":{"Bend":[{"name":"footL","time":50}]},
        "states":{"a":{"clip":"Bend"},"b":{"clip":"Slide"}},
        "transitions":[{"from":"a","to":"b","onFinish":true,"sync":true}]})");
    auto scene = load_json_file((dir / "scenes/main.scene.json").string());
    REQUIRE(scene.ok());
    (*scene)["entities"].push_back(Json::parse(R"({"id":"hero","name":"hero","components":{
        "MeshRenderer":{"mesh":"models/rig.gltf"},"Animator":{"graph":"anim/hero.animgraph.json"}}})"));
    REQUIRE(save_scene_json_file((dir / "scenes/main.scene.json").string(), *scene).ok());
    const ValidationReport r = validate_project(dir.string());
    show(r);
    CHECK(r.ok);
    CHECK(at(r.warnings, "anim/hero.animgraph.json", "/markers/Bend/0/time"));
}

TEST_CASE("validate: the layers of a skinned Animator, inline and of its graph file") {
    testing::TempDir tmp;
    REQUIRE(create_project(tmp.sub("game"), "2d-empty").ok());
    const stdfs::path dir = tmp.path / "game";
    stdfs::create_directories(dir / "models");
    stdfs::copy_file(stdfs::path(FA_REPO_ROOT) / "engine/render/tests/data/skinned_two_bone.gltf",
                     dir / "models/rig.gltf");
    testing::write_all(dir / "anim/hold.anim.json", R"({"format":"factoria.anim3d/1","duration":1,"loop":true,
        "tracks":[{"bone":"Tip","channel":"rotation","keys":[{"t":0,"value":[0,0,45]}]}]})");
    testing::write_all(dir / "anim/hero.animgraph.json", R"({"format":"factoria.animgraph/1",
        "masks":{"upper":{"bones":["Tpi"]}},
        "layers":[{"name":"arms","clip":"hold","mask":"upper"}]})");
    auto scene = load_json_file((dir / "scenes/main.scene.json").string());
    REQUIRE(scene.ok());
    (*scene)["entities"].push_back(Json::parse(R"({"id":"hero","name":"hero","components":{
        "MeshRenderer":{"mesh":"models/rig.gltf"},
        "Animator":{"graph":"anim/hero.animgraph.json","clips":{"hold":"anim/hold.anim.json"},
                    "layers":[{"name":"lean","clip":"hodl","mode":"additive","weight":"aim"}]}}})"));
    REQUIRE(save_scene_json_file((dir / "scenes/main.scene.json").string(), *scene).ok());
    const ValidationReport r = validate_project(dir.string());
    show(r);
    CHECK_FALSE(r.ok);
    const ValidationIssue* bone = at(r.errors, "anim/hero.animgraph.json", "/layers/0/mask/bones/0");
    REQUIRE(bone);
    CHECK(bone->to_string().find("Tip") != std::string::npos);
    const std::string mainScene = "scenes/main.scene.json";
    CHECK(at(r.errors, mainScene, "/components/Animator/layers/0/clip"));
    CHECK(at(r.errors, mainScene, "/components/Animator/layers/0/weight"));
    CHECK(at(r.warnings, mainScene, "/components/Animator/layers/0/mode"));
    CHECK_FALSE(at(r.warnings, mainScene, "/components/Animator/layers"));
}
