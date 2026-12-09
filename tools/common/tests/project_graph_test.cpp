// project.graph: who uses what, unused assets, what a rename or a delete breaks (fa/tooling/project_graph.h).
#include <doctest.h>

#include "fa/core/command.h"
#include "fa/tooling/project_graph.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

void put(const testing::TempDir& tmp, const std::string& rel, const std::string& text) {
    testing::write_all(tmp.path / rel, text);
}

// factoria.json -> main scene -> prefab -> texture; a script that imports another and names a picture; a timeline -> sound;
// an unused texture; a reference that differs from its file only in case.
void make_project(const testing::TempDir& tmp) {
    put(tmp, "factoria.json", R"({"format":"factoria.project/1","name":"g","mainScene":"scenes/main.scene.json",
        "icon":"assets/icon.png"})");
    put(tmp, "scenes/main.scene.json", R"({"format":"factoria.scene/1","entities":[
        {"id":"hero","prefab":"prefabs/hero.prefab.json"},
        {"id":"bg","components":{"Sprite":{"texture":"assets/Bg.png"},
            "Script":{"path":"scripts/main.js"}}},
        {"id":"gone","components":{"Sprite":{"texture":"assets/missing.png"}}}]})");
    put(tmp, "prefabs/hero.prefab.json", R"({"format":"factoria.prefab/1","entity":{"id":"hero","components":{
        "Sprite":{"texture":"assets/hero.png"}}}})");
    put(tmp, "scripts/main.js", "import { helper } from \"./lib/helper.js\";\n// \"assets/commented.png\"\n"
                                "const t = \"assets/extra.png\";\nconst x = \"assets/\" + n;\n");
    put(tmp, "scripts/lib/helper.js", "export function helper() { return 1; }\n");
    put(tmp, "cutscenes/intro.timeline.json", R"({"format":"factoria.timeline/1","duration":4,"tracks":[
        {"kind":"sound","items":[{"at":0,"sound":"audio/boom.wav"}]}]})");
    put(tmp, "assets/hero.png", "x");
    put(tmp, "assets/bg.png", "x");  // the scene writes "Bg.png"
    put(tmp, "assets/icon.png", "x");
    put(tmp, "assets/extra.png", "x");
    put(tmp, "assets/orphan.png", "x");
    put(tmp, "assets/commented.png", "x");
    put(tmp, "audio/boom.wav", "x");
    put(tmp, "assets.json", R"({"format":"factoria.assets/1","assets":{"assets/orphan.png":{"import":{}}}})");
}

bool has_path(const Json& list, const std::string& path, const std::string& kind = {}) {
    for (const Json& e : list["items"])
        if (e["path"] == path && (kind.empty() || e["kind"] == kind)) return true;
    return false;
}

bool has(const Json& list, const std::string& v) {
    for (const Json& e : list)
        if (e == v) return true;
    return false;
}

CommandResult call(CommandRegistry& r, const char* json) { return r.call("project.graph", Json::parse(json)); }

}  // namespace

TEST_CASE("project.graph: a file's uses and users, with the pointer or line of each reference") {
    testing::TempDir tmp;
    make_project(tmp);
    CommandRegistry registry;
    register_project_graph_commands(registry, tmp.str());
    REQUIRE(registry.info("project.graph") != nullptr);
    CHECK(registry.info("project.graph")->readOnly);

    // scene -> prefab -> texture
    auto r = call(registry, R"({"path":"prefabs/hero.prefab.json"})");
    REQUIRE(r.ok);
    CHECK(has_path(r.result["usedBy"], "scenes/main.scene.json", "prefab"));
    CHECK(has_path(r.result["uses"], "assets/hero.png", "texture"));
    for (const Json& e : r.result["usedBy"]["items"]) CHECK(e["pointer"] == "/entities/0/prefab");

    // the scene lists its three uses, one of them missing, and the factoria.json names the scene
    r = call(registry, R"({"path":"scenes/main.scene.json"})");
    REQUIRE(r.ok);
    CHECK(has_path(r.result["usedBy"], "factoria.json", "project"));
    CHECK(has_path(r.result["uses"], "scripts/main.js", "script"));
    bool missing = false;
    for (const Json& e : r.result["uses"]["items"])
        if (e["path"] == "assets/missing.png") missing = e["missing"] == true;
    CHECK(missing);

    // script: an import, a literal, no edge for a comment or a path built at run time
    r = call(registry, R"({"path":"scripts/main.js"})");
    REQUIRE(r.ok);
    CHECK(has_path(r.result["uses"], "scripts/lib/helper.js", "import"));
    CHECK(has_path(r.result["uses"], "assets/extra.png", "literal"));
    CHECK_FALSE(has_path(r.result["uses"], "assets/commented.png"));
    for (const Json& e : r.result["uses"]["items"])
        if (e["path"] == "assets/extra.png") CHECK(e["line"] == 3);

    // timeline -> sound
    r = call(registry, R"({"path":"audio/boom.wav"})");
    REQUIRE(r.ok);
    CHECK(has_path(r.result["usedBy"], "cutscenes/intro.timeline.json", "timeline"));
}

TEST_CASE("project.graph: unused assets, with the roots named") {
    testing::TempDir tmp;
    make_project(tmp);
    CommandRegistry registry;
    register_project_graph_commands(registry, tmp.str());
    auto r = call(registry, R"({"unused":true})");
    REQUIRE(r.ok);
    CHECK(r.result["roots"].size() == 3);
    CHECK(has(r.result["unused"], "assets/orphan.png"));  // only assets.json (weak) names it
    CHECK(has(r.result["unused"], "assets/commented.png"));
    CHECK_FALSE(has(r.result["unused"], "assets/hero.png"));   // scene -> prefab -> texture
    CHECK_FALSE(has(r.result["unused"], "assets/extra.png"));  // a script names it
    CHECK_FALSE(has(r.result["unused"], "assets/icon.png"));   // factoria.json
    CHECK(has(r.result["unused"], "cutscenes/intro.timeline.json"));  // nothing names the timeline...
    CHECK(has(r.result["unused"], "audio/boom.wav"));                 // ...so its sound is not reached either
    CHECK_FALSE(has(r.result["unused"], "assets/bg.png"));            // the scene names it (in another case)
}

TEST_CASE("project.graph: rename and delete report what would point nowhere") {
    testing::TempDir tmp;
    make_project(tmp);
    CommandRegistry registry;
    register_project_graph_commands(registry, tmp.str());

    auto r = call(registry, R"({"rename":{"from":"assets/hero.png","to":"assets/hero2.png"}})");
    REQUIRE(r.ok);
    CHECK(r.result["breaks"]["total"] == 1);
    CHECK(r.result["breaks"]["items"][0]["path"] == "prefabs/hero.prefab.json");
    CHECK(r.result["breaks"]["items"][0]["pointer"] == "/entity/components/Sprite/texture");
    CHECK(r.result["fixedByCommand"] == false);
    CHECK(r.result["toExists"] == false);

    // renaming onto the name a broken reference already uses fixes that reference
    r = call(registry, R"({"rename":{"from":"assets/extra.png","to":"assets/missing.png"}})");
    REQUIRE(r.ok);
    CHECK(r.result["fixes"].size() == 1);

    // a folder: everything under it, and the weak reference of assets.json is listed as a note
    r = call(registry, R"({"delete":"assets"})");
    REQUIRE(r.ok);
    CHECK(r.result["folder"] == true);
    CHECK(r.result["breaks"]["total"].get<int>() >= 5);
    bool manifest = false;
    for (const Json& e : r.result["breaks"]["items"]) manifest = manifest || e["kind"] == "manifest";
    CHECK(manifest);
    CHECK(r.result["lines"].size() == r.result["breaks"]["total"].get<std::size_t>());

    r = call(registry, R"({"delete":"scripts/lib/helper.js"})");
    REQUIRE(r.ok);
    CHECK(r.result["breaks"]["items"][0]["path"] == "scripts/main.js");
    CHECK(r.result["breaks"]["items"][0]["line"] == 1);

    r = call(registry, R"({"delete":"assets/commented.png"})");
    REQUIRE(r.ok);
    CHECK(r.result["breaks"]["total"] == 0);
}

TEST_CASE("project.graph: a reference that differs from its file only in case is reported") {
    testing::TempDir tmp;
    make_project(tmp);
    CommandRegistry registry;
    register_project_graph_commands(registry, tmp.str());
    auto r = call(registry, "{}");
    REQUIRE(r.ok);
    REQUIRE(r.result["caseMismatches"].size() == 1);
    CHECK(r.result["caseMismatches"][0]["written"] == "assets/Bg.png");
    CHECK(r.result["caseMismatches"][0]["actual"] == "assets/bg.png");
    CHECK(r.result["caseMismatches"][0]["pointer"] == "/entities/1/components/Sprite/texture");
    CHECK(r.result["missingReferences"] == 1);

    // the argument is compared case-sensitively too: another case is found, and says so
    r = call(registry, R"({"path":"Assets/HERO.png"})");
    REQUIRE(r.ok);
    CHECK(r.result["path"] == "assets/hero.png");
    CHECK(r.result["warnings"].size() == 1);
}

TEST_CASE("project.graph: arguments that contradict or point outside fail before any scan, with a pointer") {
    testing::TempDir tmp;
    make_project(tmp);
    CommandRegistry registry;
    register_project_graph_commands(registry, tmp.str());
    auto r = call(registry, R"({"path":"assets/hero.png","unused":true})");
    CHECK_FALSE(r.ok);
    CHECK(r.error["message"].get<std::string>().find("/unused") == 0);
    r = call(registry, R"({"delete":"../outside.png"})");
    CHECK_FALSE(r.ok);
    CHECK(r.error["message"].get<std::string>().find("/delete") == 0);
    r = call(registry, R"({"path":"assets/hreo.png"})");
    CHECK_FALSE(r.ok);
    CHECK(r.error["hint"].get<std::string>().find("assets/hero.png") != std::string::npos);  // did you mean
    r = call(registry, R"({"path":"assets"})");
    CHECK_FALSE(r.ok);
}
