// project.graph: who uses what, unused assets, what a rename or a delete breaks (fa/tooling/project_graph.h).
#include <doctest.h>

#include <atomic>

#include "fa/core/command.h"
#include "fa/core/fs.h"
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
    put(tmp, "scripts/main.js",
        "import { helper } from \"./lib/helper.js\";\n// \"assets/commented.png\"\n"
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
    CHECK(r.result["roots"].size() == 4);
    CHECK(has(r.result["unused"], "assets/orphan.png"));  // only assets.json (weak) names it
    CHECK(has(r.result["unused"], "assets/commented.png"));
    CHECK_FALSE(has(r.result["unused"], "assets/hero.png"));          // scene -> prefab -> texture
    CHECK_FALSE(has(r.result["unused"], "assets/extra.png"));         // a script names it
    CHECK_FALSE(has(r.result["unused"], "assets/icon.png"));          // factoria.json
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

TEST_CASE("project.graph: a JSON data dump over 4 MiB is read as text, with the same pointers and no document tree") {
    testing::TempDir tmp;
    make_project(tmp);
    std::string big = "{\"rows\":[";
    big.reserve(5u << 20);
    while (big.size() < (4u << 20) + (1u << 19)) big += "{\"id\":1234567,\"name\":\"filler row\"},";
    big += "{\"icon\":\"assets/hero.png\",\"esc\":\"assets\\/extra.png\",\"short\":\"a.b\"}]}";
    put(tmp, "data/dump.json", big);
    CommandRegistry registry;
    register_project_graph_commands(registry, tmp.str());
    auto r = call(registry, R"({"path":"data/dump.json"})");
    REQUIRE(r.ok);
    CHECK(has_path(r.result["uses"], "assets/hero.png", "json"));
    CHECK(has_path(r.result["uses"], "assets/extra.png", "json"));  // a JSON escape is read
    for (const Json& e : r.result["uses"]["items"])
        if (e["path"] == "assets/hero.png") CHECK(e["pointer"].get<std::string>().find("/rows/") == 0);
    CHECK(r.result["uses"]["items"].size() == 2);
    CHECK(r.result["warnings"].empty());
}

TEST_CASE("project.graph: a cancelled scan stops and says so") {
    testing::TempDir tmp;
    make_project(tmp);
    std::atomic<bool> cancel{true};
    auto r = build_project_graph(tmp.str(), &cancel);
    CHECK_FALSE(r.ok());
    cancel = false;
    CHECK(build_project_graph(tmp.str(), &cancel).ok());
}

TEST_CASE("project.graph: script lines are counted for every literal and import") {
    testing::TempDir tmp;
    make_project(tmp);
    std::string script = "import { helper } from \"./lib/helper.js\";\n";
    for (int i = 0; i < 40; ++i) script += "// line\n";
    script += "const a = \"assets/hero.png\";\n\nconst b = \"assets/icon.png\";\n";
    put(tmp, "scripts/lines.js", script);
    CommandRegistry registry;
    register_project_graph_commands(registry, tmp.str());
    auto r = call(registry, R"({"path":"scripts/lines.js"})");
    REQUIRE(r.ok);
    for (const Json& e : r.result["uses"]["items"]) {
        if (e["path"] == "scripts/lib/helper.js") CHECK(e["line"] == 1);
        if (e["path"] == "assets/hero.png") CHECK(e["line"] == 42);
        if (e["path"] == "assets/icon.png") CHECK(e["line"] == 44);
    }
}

TEST_CASE("project.graph: renaming a script reports its own relative imports and literals that stop working") {
    testing::TempDir tmp;
    make_project(tmp);
    put(tmp, "scripts/rel.js",
        "import { helper } from \"./lib/helper.js\";\nconst p = \"./data.json\";\nconst q = \"assets/hero.png\";\n");
    put(tmp, "scripts/data.json", "{}");
    CommandRegistry registry;
    register_project_graph_commands(registry, tmp.str());

    // another folder: the two relative paths break, the project-relative literal does not
    auto r = call(registry, R"({"rename":{"from":"scripts/rel.js","to":"game/rel.js"}})");
    REQUIRE(r.ok);
    int outgoing = 0;
    for (const Json& e : r.result["breaks"]["items"])
        if (e["kind"] == "outgoing") {
            ++outgoing;
            CHECK(e["path"] == "scripts/rel.js");
            CHECK((e["names"] == "scripts/lib/helper.js" || e["names"] == "scripts/data.json"));
        }
    CHECK(outgoing == 2);
    bool lineText = false;
    for (const Json& l : r.result["lines"])
        lineText = lineText || l.get<std::string>().find("relative path") != std::string::npos;
    CHECK(lineText);

    // the same folder: nothing breaks
    r = call(registry, R"({"rename":{"from":"scripts/rel.js","to":"scripts/rel2.js"}})");
    REQUIRE(r.ok);
    CHECK(r.result["breaks"]["total"] == 0);

    // a folder moves with what it holds: only the path out of it breaks
    put(tmp, "scripts/sub/in.js", "import { helper } from \"../lib/helper.js\";\nimport \"./peer.js\";\n");
    put(tmp, "scripts/sub/peer.js", "export {};\n");
    r = call(registry, R"({"rename":{"from":"scripts/sub","to":"other/sub"}})");
    REQUIRE(r.ok);
    CHECK(r.result["breaks"]["total"] == 1);
    CHECK(r.result["breaks"]["items"][0]["names"] == "scripts/lib/helper.js");
}

TEST_CASE("project.graph: a move breaks a relative path only when it stops naming the same file from the new folder") {
    testing::TempDir tmp;
    make_project(tmp);
    put(tmp, "scripts/a/m.js",
        "import { helper } from \"../lib/helper.js\";\nimport \"../lib/helper\";\nconst p = \"../data.json\";\n");
    put(tmp, "scripts/data.json", "{}");
    CommandRegistry registry;
    register_project_graph_commands(registry, tmp.str());
    const auto breaks = [&](const char* args) {
        auto r = call(registry, args);
        REQUIRE(r.ok);
        return r.result["breaks"]["total"].get<int>();
    };
    // a sibling folder at the same depth: "../lib/helper.js" and "../data.json" still name the same files
    CHECK(breaks(R"({"rename":{"from":"scripts/a/m.js","to":"scripts/b/m.js"}})") == 0);
    // the folder itself renamed next to its old place
    CHECK(breaks(R"({"rename":{"from":"scripts/a","to":"scripts/a2"}})") == 0);
    // one level deeper: "../lib/helper.js" would name scripts/b/lib/helper.js, and the other two paths break the same way
    CHECK(breaks(R"({"rename":{"from":"scripts/a/m.js","to":"scripts/b/c/m.js"}})") == 3);
    // one level up: "../lib/helper.js" would climb out of the project root
    CHECK(breaks(R"({"rename":{"from":"scripts/a/m.js","to":"m.js"}})") == 3);
    // the same depth, but under another top folder: "../lib/helper.js" names other/lib/helper.js
    CHECK(breaks(R"({"rename":{"from":"scripts/a/m.js","to":"other/a/m.js"}})") == 3);
}

TEST_CASE("project.graph: glTF uris, an OBJ's mtllib and an MTL's textures are edges") {
    testing::TempDir tmp;
    make_project(tmp);
    put(tmp, "models/ship.gltf", R"({"asset":{"version":"2.0"},"buffers":[{"uri":"ship.bin","byteLength":4},
        {"uri":"data:application/octet-stream;base64,AAAA","byteLength":3}],
        "images":[{"uri":"tex/hull%20a.png"},{"uri":"tex/gone.png"}]})");
    put(tmp, "models/ship.bin", "xxxx");
    put(tmp, "models/tex/hull a.png", "x");
    put(tmp, "models/rock.obj", "# rock\nmtllib rock.mtl\nv 0 0 0\n");
    put(tmp, "models/rock.mtl", "newmtl m\nmap_Kd -s 1 1 1 rock.png\nmap_Bump rock_n.png\n");
    put(tmp, "models/rock.png", "x");
    put(tmp, "scenes/m.scene.json", R"({"format":"factoria.scene/1","entities":[
        {"id":"a","components":{"MeshRenderer":{"mesh":"models/ship.gltf"}}}]})");
    CommandRegistry registry;
    register_project_graph_commands(registry, tmp.str());

    auto r = call(registry, R"({"path":"models/ship.gltf"})");
    REQUIRE(r.ok);
    CHECK(has_path(r.result["uses"], "models/ship.bin", "buffer"));
    CHECK(has_path(r.result["uses"], "models/tex/hull a.png", "image"));
    CHECK(has_path(r.result["uses"], "models/tex/gone.png", "image"));  // not there: a missing reference
    for (const Json& e : r.result["uses"]["items"])
        if (e["path"] == "models/tex/gone.png") CHECK(e["missing"] == true);
    CHECK(r.result["uses"]["total"] == 3);

    r = call(registry, R"({"path":"models/rock.obj"})");
    REQUIRE(r.ok);
    CHECK(has_path(r.result["uses"], "models/rock.mtl", "mtllib"));
    r = call(registry, R"({"path":"models/rock.mtl"})");
    REQUIRE(r.ok);
    CHECK(has_path(r.result["uses"], "models/rock.png", "map"));
    CHECK(has_path(r.result["uses"], "models/rock_n.png", "map"));  // missing, still named

    // deleting the texture breaks the glTF
    r = call(registry, R"({"delete":"models/ship.bin"})");
    REQUIRE(r.ok);
    CHECK(r.result["breaks"]["items"][0]["path"] == "models/ship.gltf");
}

TEST_CASE("project.graph: UTF-8 file names and folders in rename and delete") {
    testing::TempDir tmp;
    make_project(tmp);
    const std::string folder = "assets/caf\xC3\xA9", file = folder + "/\xE6\x97\xA5\xE6\x9C\xAC.png";
    testing::write_all(tmp.path / fs::path_from_utf8(file), "x");
    put(tmp, "scenes/u.scene.json",
        std::string(R"({"format":"factoria.scene/1","entities":[{"id":"a","components":{
        "Sprite":{"texture":")") +
            file + R"("}}}]})");
    CommandRegistry registry;
    register_project_graph_commands(registry, tmp.str());

    auto r = call(registry, (std::string(R"({"delete":")") + folder + R"("})").c_str());
    REQUIRE(r.ok);
    CHECK(r.result["folder"] == true);
    CHECK(r.result["breaks"]["total"] == 1);
    CHECK(r.result["breaks"]["items"][0]["path"] == "scenes/u.scene.json");

    r = call(registry, (std::string(R"({"rename":{"from":")") + file + R"(","to":"assets/new.png"}})").c_str());
    REQUIRE(r.ok);
    CHECK(r.result["breaks"]["total"] == 1);
    CHECK(r.result["breaks"]["items"][0]["pointer"] == "/entities/0/components/Sprite/texture");
}

TEST_CASE("project.graph: a dialogue uses the voice files of its lines and the scripts its calls name") {
    testing::TempDir tmp;
    put(tmp, "factoria.json", R"({"format":"factoria.project/1","name":"g"})");
    put(tmp, "assets/dialogue/elder.dialogue",
        "@start a\n== a\nelder: Hello. #id:a1f3c9\nelder: Bye. #id:b2b2b2 #voice:assets/clips/bye.ogg\n"
        "call give_item(\"map\", 1)\ncall nothing_here()\n* Yes #id:c1c1c1 #voice:assets/clips/yes.ogg\n    -> end\n"
        "* No #id:c2c2c2\n    -> end\nend\n");
    put(tmp, "assets/dialogue/other.dialogue", "@start a\n== a\nother: Hi. #id:a1f3c9\nend\n");
    put(tmp, "assets/voice/es/other/a1f3c9.ogg", "x");  // the same id in another dialogue's folder
    put(tmp, "assets/clips/yes.ogg", "x");
    put(tmp, "assets/voice/es/elder/a1f3c9.ogg", "x");
    put(tmp, "assets/voice/es/elder/ffffff.ogg", "x");  // no such line: not an edge
    put(tmp, "assets/clips/bye.ogg", "x");
    put(tmp, "scripts/give_item.js", "export function give_item() {}\n");
    CommandRegistry registry;
    register_project_graph_commands(registry, tmp.str());
    auto r = call(registry, R"({"path":"assets/dialogue/elder.dialogue"})");
    REQUIRE(r.ok);
    CHECK(has_path(r.result["uses"], "assets/voice/es/elder/a1f3c9.ogg", "voice"));
    CHECK(has_path(r.result["uses"], "assets/clips/bye.ogg", "voice"));
    CHECK(has_path(r.result["uses"], "assets/clips/yes.ogg", "voice"));  // the `#voice:` of an option counts too
    CHECK(has_path(r.result["uses"], "scripts/give_item.js", "call"));
    CHECK_FALSE(has_path(r.result["uses"], "assets/voice/es/elder/ffffff.ogg"));
    CHECK_FALSE(has_path(r.result["uses"], "assets/voice/es/other/a1f3c9.ogg"));  // another dialogue's folder
    r = call(registry, R"({"path":"assets/dialogue/other.dialogue"})");
    REQUIRE(r.ok);
    CHECK(has_path(r.result["uses"], "assets/voice/es/other/a1f3c9.ogg", "voice"));
    CHECK_FALSE(has_path(r.result["uses"], "assets/voice/es/elder/a1f3c9.ogg"));
    r = call(registry, R"({"path":"assets/dialogue/elder.dialogue"})");
    REQUIRE(r.ok);
    r = call(registry, R"({"path":"assets/voice/es/elder/a1f3c9.ogg"})");
    REQUIRE(r.ok);
    CHECK(has_path(r.result["usedBy"], "assets/dialogue/elder.dialogue", "voice"));
    r = call(registry, R"({"unused":true})");
    REQUIRE(r.ok);
    CHECK(has(r.result["unused"], "assets/dialogue/elder.dialogue"));  // nothing names the dialogue yet
}

TEST_CASE("project.graph: a data table uses the assets its cells name and the tables its row columns point at") {
    testing::TempDir tmp;
    put(tmp, "factoria.json", R"({"format":"factoria.project/1","name":"g"})");
    put(tmp, "assets/data/loot.table.json",
        R"({"format":1,"columns":[{"name":"id","type":"id"}],"rows":[{"id":"glass"}]})");
    put(tmp, "assets/data/items.table.json", R"({"format":1,"columns":[{"name":"id","type":"id"},
        {"name":"icon","type":"asset","assetType":"texture"},
        {"name":"drops","type":"list","of":{"type":"row","table":"loot"}},
        {"name":"kind","type":"row","table":"nowhere","default":""}],
        "rows":[{"id":"sword","icon":"assets/icons/sword.png","drops":["glass"]}]})");
    put(tmp, "assets/icons/sword.png", "x");
    CommandRegistry registry;
    register_project_graph_commands(registry, tmp.str());
    auto r = call(registry, R"({"path":"assets/data/items.table.json"})");
    REQUIRE(r.ok);
    CHECK(has_path(r.result["uses"], "assets/icons/sword.png", "table"));
    CHECK(has_path(r.result["uses"], "assets/data/loot.table.json", "table"));
    r = call(registry, R"({"path":"assets/data/loot.table.json"})");
    REQUIRE(r.ok);
    CHECK(has_path(r.result["usedBy"], "assets/data/items.table.json", "table"));
    r = call(registry, R"({"path":"assets/icons/sword.png"})");
    REQUIRE(r.ok);
    CHECK(has_path(r.result["usedBy"], "assets/data/items.table.json", "table"));
    r = call(registry, R"({"unused":true})");
    REQUIRE(r.ok);
    CHECK(has(r.result["unused"], "assets/data/items.table.json"));  // nothing names the table yet
}

TEST_CASE("project.graph: a row column names its table by the `name` field, not the file name") {
    testing::TempDir tmp;
    put(tmp, "factoria.json", R"({"format":"factoria.project/1","name":"g"})");
    put(tmp, "assets/data/l.table.json",
        R"({"format":1,"name":"loot","columns":[{"name":"id","type":"id"}],"rows":[]})");
    put(tmp, "assets/data/i.table.json", R"({"format":1,"columns":[{"name":"id","type":"id"},
        {"name":"drop","type":"row","table":"loot","default":""}],"rows":[]})");
    CommandRegistry registry;
    register_project_graph_commands(registry, tmp.str());
    auto r = call(registry, R"({"path":"assets/data/i.table.json"})");
    REQUIRE(r.ok);
    CHECK(has_path(r.result["uses"], "assets/data/l.table.json", "table"));
}

TEST_CASE("project.graph: a rewrite document is named by a script and unused when nothing names it") {
    testing::TempDir tmp;
    make_project(tmp);
    put(tmp, "rules/cave.rewrite.json",
        R"({"rules":{"r":{"from":["."],"to":["."]}},"program":[{"apply":"r","times":1}]})");
    put(tmp, "rules/spare.rewrite.json",
        R"({"rules":{"r":{"from":["."],"to":["."]}},"program":[{"apply":"r","times":1}]})");
    put(tmp, "scripts/gen.js",
        "import { tilemap } from \"factoria\";\ntilemap.rewrite({ file: \"rules/cave.rewrite.json\", seed: 1 });\n");
    CommandRegistry registry;
    register_project_graph_commands(registry, tmp.str());
    auto r = call(registry, R"({"path":"rules/cave.rewrite.json"})");
    REQUIRE(r.ok);
    CHECK(has_path(r.result["usedBy"], "scripts/gen.js"));
    r = call(registry, R"({"path":"scripts/gen.js"})");
    REQUIRE(r.ok);
    CHECK(has_path(r.result["uses"], "rules/cave.rewrite.json", "literal"));
    r = call(registry, R"({"unused":true})");
    REQUIRE(r.ok);
    CHECK(has(r.result["unused"], "rules/spare.rewrite.json"));  // a candidate nothing names
    CHECK_FALSE(has(r.result["unused"], "rules/cave.rewrite.json"));
}

TEST_CASE("project.graph: a VoxelVolume uses a voxel document (kind voxel), which names no file itself") {
    testing::TempDir tmp;
    put(tmp, "factoria.json", R"({"format":"factoria.project/1","name":"g","mainScene":"scenes/main.scene.json"})");
    put(tmp, "scenes/main.scene.json", R"({"format":"factoria.scene/1","entities":[
        {"id":"tree","components":{"VoxelVolume":{"document":"assets/voxels/tree.voxel.json"}}},
        {"id":"gone","components":{"VoxelVolume":{"document":"assets/voxels/gone.voxel.json"}}}]})");
    put(tmp, "assets/voxels/tree.voxel.json",
        R"({"format":"factoria.voxel/1","size":[2,2,2],"palette":["#ff0000"],"layers":[{"name":"assets/not.a.reference.png"}]})");
    put(tmp, "assets/voxels/spare.voxel.json", R"({"format":"factoria.voxel/1","size":[2,2,2]})");
    CommandRegistry registry;
    register_project_graph_commands(registry, tmp.str());

    auto r = call(registry, R"({"path":"assets/voxels/tree.voxel.json"})");
    REQUIRE(r.ok);
    CHECK(has_path(r.result["usedBy"], "scenes/main.scene.json", "voxel"));
    for (const Json& e : r.result["usedBy"]["items"])
        CHECK(e["pointer"] == "/entities/0/components/VoxelVolume/document");
    CHECK(r.result["uses"]["items"].empty());  // the strings of a document are not references

    r = call(registry, R"({"path":"scenes/main.scene.json"})");
    REQUIRE(r.ok);
    bool missing = false;
    for (const Json& e : r.result["uses"]["items"])
        if (e["path"] == "assets/voxels/gone.voxel.json") missing = e["missing"] == true && e["kind"] == "voxel";
    CHECK(missing);

    r = call(registry, R"({"unused":true})");
    REQUIRE(r.ok);
    CHECK(has(r.result["unused"], "assets/voxels/spare.voxel.json"));  // a document nothing names is a candidate
    CHECK_FALSE(has(r.result["unused"], "assets/voxels/tree.voxel.json"));
}

TEST_CASE("project.graph: a LevelGeometry uses a level document (kind level), whose slots name the files they use") {
    testing::TempDir tmp;
    put(tmp, "factoria.json", R"({"format":"factoria.project/1","name":"g","mainScene":"scenes/main.scene.json"})");
    put(tmp, "scenes/main.scene.json", R"({"format":"factoria.scene/1","entities":[
        {"id":"lvl","components":{"LevelGeometry":{"document":"assets/levels/a.level.json"}}}]})");
    put(tmp, "assets/levels/a.level.json",
        R"({"format":"factoria.level/1","materials":{"brick":{"texture":"assets/tex/brick.png"}},
            "brushes":[{"id":"a","kind":"box","size":[2,2,2],"material":"brick"}]})");
    put(tmp, "assets/levels/spare.level.json", R"({"format":"factoria.level/1"})");
    put(tmp, "assets/tex/brick.png", "x");
    CommandRegistry registry;
    register_project_graph_commands(registry, tmp.str());

    auto r = call(registry, R"({"path":"assets/levels/a.level.json"})");
    REQUIRE(r.ok);
    CHECK(has_path(r.result["usedBy"], "scenes/main.scene.json", "level"));
    CHECK(has_path(r.result["uses"], "assets/tex/brick.png"));

    r = call(registry, R"({"unused":true})");
    REQUIRE(r.ok);
    CHECK(has(r.result["unused"], "assets/levels/spare.level.json"));
    CHECK_FALSE(has(r.result["unused"], "assets/levels/a.level.json"));
    CHECK_FALSE(has(r.result["unused"], "assets/tex/brick.png"));
}
