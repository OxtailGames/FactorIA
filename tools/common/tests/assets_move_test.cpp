// assets.move: every kind of reference follows a rename or a move, all or nothing (fa/tooling/assets_move.h).
#include <doctest.h>

#include <map>

#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/project.h"
#include "fa/scene/components.h"
#include "fa/scene/gltf_mesh.h"
#include "fa/scene/serialize.h"
#include "fa/scene/world.h"
#include "fa/tooling/assets_move.h"
#include "fa/tooling/checkpoint.h"
#include "fa/tooling/project_graph.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/tooling.h"
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

void put(const testing::TempDir& tmp, const std::string& rel, const std::string& text) {
    testing::write_all(tmp.path / fs::path_from_utf8(rel), text);
}

std::string get(const testing::TempDir& tmp, const std::string& rel) {
    return testing::read_all(tmp.path / fs::path_from_utf8(rel));
}

bool there(const testing::TempDir& tmp, const std::string& rel) {
    std::error_code ec;
    return stdfs::exists(tmp.path / fs::path_from_utf8(rel), ec);
}

// Every file and folder with its bytes: what "nothing changed" means.
std::map<std::string, std::string> tree(const testing::TempDir& tmp) {
    std::map<std::string, std::string> out;
    for (const auto& e : stdfs::recursive_directory_iterator(tmp.path)) {
        const std::string rel = fs::path_to_utf8(e.path().lexically_relative(tmp.path));
        out[rel] = e.is_regular_file() ? testing::read_all(e.path()) : "<folder>";
    }
    return out;
}

struct Project {
    testing::TempDir tmp;
    CommandRegistry reg;
    explicit Project(AssetMoveHooks hooks = {}) { register_asset_move_command(reg, root(), std::move(hooks)); }
    std::string root() const { return fs::path_to_utf8(tmp.path); }
    CommandResult move(const Json& args) { return reg.call("assets.move", args); }
    CommandResult move(const std::string& from, const std::string& to) {
        return move(Json::object({{"from", from}, {"to", to}}));
    }
};

const char* const kScene = "{\"format\":\"factoria.scene/1\",\r\n"
                           "  \"entities\":[\r\n"
                           "  {\"id\":\"a\",\"components\":{\"Sprite\":{\"texture\":\"assets/hero.png\"}}},\r\n"
                           "  {\"id\":\"b\",\"prefab\":\"prefabs/hero.prefab.json\"}],\r\n"
                           "  \"note\":\"assets/heroine.png\"}\r\n";

void make_project(const testing::TempDir& tmp) {
    put(tmp, "factoria.json",
        R"({"format":"factoria.project/1","name":"g","mainScene":"scenes/main.scene.json","icon":"assets/hero.png"})");
    put(tmp, "scenes/main.scene.json", kScene);
    put(tmp, "prefabs/hero.prefab.json",
        R"({"format":"factoria.prefab/1","entity":{"id":"hero","components":{"Sprite":{"texture":"assets/hero.png"}}}})");
    put(tmp, "scripts/main.js",
        "// the hero is assets/hero.png\n"
        "import { help } from \"./lib/help\";\n"
        "const t = 'assets/hero.png';\n"
        "const u = `../assets/hero.png`;\n"
        "const dir = \"assets/\";\n"
        "const n = dir + \"hero\" + \".png\";\n");
    put(tmp, "scripts/lib/help.js", "export function help() { return \"../../assets/hero.png\"; }\n");
    put(tmp, "assets/hero.png", "hero");
    put(tmp, "assets/hero.png.import.json", R"({"filter":"nearest"})");
    put(tmp, "assets/heroine.png", "heroine");
    put(tmp, "assets.json", R"({"format":"factoria.assets/1","assets":{"assets/hero.png":{"license":"mine"}}})");
}

std::string error_code(const CommandResult& r) { return r.ok ? std::string("ok") : r.error.value("code", ""); }

std::string error_text(const CommandResult& r) {
    return r.ok ? std::string() : r.error.value("message", "") + " | " + r.error.value("hint", "");
}

std::string replaced(std::string text, const std::string& from, const std::string& to) {
    for (std::size_t p = text.find(from); p != std::string::npos; p = text.find(from, p + to.size()))
        text.replace(p, from.size(), to);
    return text;
}

bool mentions(const Json& result, const std::string& file, int line, const std::string& why) {
    for (const Json& m : result["notRewritten"])
        if (m["file"] == file && m["line"] == line && m["why"] == why) return true;
    return false;
}

}  // namespace

TEST_CASE("assets.move: a texture takes its sidecar and every reference; only the paths change") {
    Project p;
    make_project(p.tmp);
    const auto before = tree(p.tmp);
    const auto dry = p.move({{"from", "assets/hero.png"}, {"to", "assets/people/knight.png"}, {"dryRun", true}});
    REQUIRE_MESSAGE(dry.ok, error_text(dry));
    CHECK(dry.result["dryRun"] == true);
    CHECK(tree(p.tmp) == before);  // a dry run writes nothing

    const auto r = p.move("assets/hero.png", "assets/people/knight.png");
    REQUIRE_MESSAGE(r.ok, error_text(r));
    CHECK(r.result["dryRun"] == false);
    // The dry run answered what the move did.
    for (const char* key :
         {"moved", "rewritten", "filesRewritten", "references", "scripts", "notRewritten", "notRewrittenTotal"})
        CHECK(dry.result[key] == r.result[key]);

    CHECK_FALSE(there(p.tmp, "assets/hero.png"));
    CHECK(get(p.tmp, "assets/people/knight.png") == "hero");
    CHECK(get(p.tmp, "assets/people/knight.png.import.json") == R"({"filter":"nearest"})");
    const std::string now = "assets/people/knight.png";
    // Byte for byte the same file but for the path: CRLF, spacing and the neighbour that starts the same way stay.
    CHECK(get(p.tmp, "scenes/main.scene.json") == replaced(kScene, "assets/hero.png", now));
    CHECK(get(p.tmp, "factoria.json").find("\"icon\":\"" + now + "\"") != std::string::npos);
    CHECK(get(p.tmp, "prefabs/hero.prefab.json").find(now) != std::string::npos);
    CHECK(get(p.tmp, "assets.json").find("\"" + now + "\":{") != std::string::npos);
    const std::string script = get(p.tmp, "scripts/main.js");
    CHECK(script.find("const t = 'assets/people/knight.png';") != std::string::npos);
    CHECK(script.find("const u = `../assets/people/knight.png`;") != std::string::npos);
    CHECK(script.find("// the hero is assets/hero.png") != std::string::npos);  // a comment is told, not touched
    CHECK(get(p.tmp, "scripts/lib/help.js").find("\"../../assets/people/knight.png\"") != std::string::npos);
    CHECK(r.result["filesRewritten"] == 6);
    CHECK(r.result["moved"].size() == 2);
    CHECK(r.result["scripts"].size() == 2);
    CHECK(mentions(r.result, "scripts/main.js", 1, "comment"));
    // Nothing left over, no temporary file.
    for (const auto& [path, bytes] : tree(p.tmp)) CHECK(path.find(".fa-tmp") == std::string::npos);

    // The undo of the answer puts back the very bytes.
    const auto u = p.move(r.result["undo"]["args"]);
    REQUIRE_MESSAGE(u.ok, error_text(u));
    auto after = tree(p.tmp);
    after.erase("assets/people");  // the folder the move made stays
    CHECK(after == before);
    // And the undo of the undo is the move again.
    const auto again = p.move(u.result["undo"]["args"]);
    REQUIRE_MESSAGE(again.ok, error_text(again));
    CHECK(get(p.tmp, "scenes/main.scene.json") == replaced(kScene, "assets/hero.png", now));
}

TEST_CASE("assets.move: a folder keeps its scripts, models, tables and dialogues working") {
    Project p;
    put(p.tmp, "factoria.json", R"({"format":"factoria.project/1","name":"g","mainScene":"scenes/main.scene.json"})");
    put(p.tmp, "scenes/main.scene.json",
        R"({"format":"factoria.scene/1","entities":[{"id":"a","components":{"Script":{"path":"scripts/old/a.js"},
        "Model":{"mesh":"assets/kit/box.gltf"}}}]})");
    put(p.tmp, "scripts/old/a.js",
        "import { b } from \"./b.js\";\nimport { c } from \"../c\";\nimport levels from \"../../assets/data/*.json\";\n"
        "export default class A {}\n");
    put(p.tmp, "scripts/old/b.js", "export const b = 1;\n");
    put(p.tmp, "scripts/c.js", "export const c = 1;\n");
    put(p.tmp, "scripts/user.js",
        "import { b } from \"scripts/old/b\";\nimport A from \"./old/a.js?v=2\";\nconst p = \"scripts/old/\" + n;\n");
    put(p.tmp, "assets/data/one.json", "{}");
    put(p.tmp, "assets/kit/box.gltf", R"({"buffers":[{"uri":"box%20data.bin"}],"images":[{"uri":"tex/skin.png"}]})");
    put(p.tmp, "assets/kit/box data.bin", "b");
    put(p.tmp, "assets/kit/tex/skin.png", "s");
    put(p.tmp, "assets/kit/crate.obj", "mtllib crate.mtl\r\nv 0 0 0\r\n");
    put(p.tmp, "assets/kit/crate.mtl", "newmtl m\r\nmap_Kd tex/skin.png\r\n");
    const auto r = p.move({{"from", Json::array({"scripts/old", "assets/kit", "assets/data"})}, {"to", "stuff"}});
    CHECK(error_code(r) == "not_found");  // several paths move into a folder that exists
    put(p.tmp, "stuff/deep/keep.txt", "k");
    const auto m = p.move({{"from", Json::array({"scripts/old", "assets/kit", "assets/data"})}, {"to", "stuff/deep"}});
    REQUIRE_MESSAGE(m.ok, error_text(m));
    CHECK(there(p.tmp, "stuff/deep/kit/tex/skin.png"));
    CHECK(there(p.tmp, "stuff/deep/kit/box data.bin"));
    CHECK_FALSE(there(p.tmp, "scripts/old"));

    const std::string a = get(p.tmp, "stuff/deep/old/a.js");
    CHECK(a.find("from \"./b.js\"") != std::string::npos);  // moved together: unchanged
    CHECK(a.find("from \"../../../scripts/c\"") != std::string::npos);
    CHECK(a.find("from \"../data/*.json\"") != std::string::npos);
    const std::string user = get(p.tmp, "scripts/user.js");
    CHECK(user.find("from \"stuff/deep/old/b\"") != std::string::npos);
    CHECK(user.find("from \"../stuff/deep/old/a.js?v=2\"") != std::string::npos);
    CHECK(mentions(m.result, "scripts/user.js", 3, "built in code"));
    const std::string scene = get(p.tmp, "scenes/main.scene.json");
    CHECK(scene.find("\"stuff/deep/old/a.js\"") != std::string::npos);
    CHECK(scene.find("\"stuff/deep/kit/box.gltf\"") != std::string::npos);
    // The model and its .obj moved with what they read: their relative names did not change.
    CHECK(get(p.tmp, "stuff/deep/kit/box.gltf").find("\"tex/skin.png\"") != std::string::npos);
    CHECK(get(p.tmp, "stuff/deep/kit/crate.mtl") == "newmtl m\r\nmap_Kd tex/skin.png\r\n");
    CHECK(m.result["moved"][0]["folder"] == true);
    CHECK(m.result["moved"][1]["files"] == 5);
}

TEST_CASE("assets.move: what a model can only read from beside it goes along, or the move says why not") {
    Project p;
    put(p.tmp, "factoria.json", R"({"format":"factoria.project/1","name":"g"})");
    put(p.tmp, "assets/a/box.gltf", R"({"buffers":[{"uri":"box.bin"}]})");
    put(p.tmp, "assets/a/box.bin", "b");
    put(p.tmp, "assets/a/crate.obj", "mtllib crate.mtl\nv 0 0 0\n");
    put(p.tmp, "assets/a/crate.mtl", "map_Kd wood.png\n");
    put(p.tmp, "assets/a/wood.png", "w");
    put(p.tmp, "assets/b/keep.txt", "k");

    const auto m = p.move({{"from", Json::array({"assets/a/box.gltf", "assets/a/crate.obj"})}, {"to", "assets/b"}});
    REQUIRE_MESSAGE(m.ok, error_text(m));
    CHECK(there(p.tmp, "assets/b/box.bin"));
    CHECK(there(p.tmp, "assets/b/crate.mtl"));
    CHECK(there(p.tmp, "assets/a/wood.png"));  // the texture stays and the .mtl reaches back to it
    CHECK(get(p.tmp, "assets/b/crate.mtl") == "map_Kd ../a/wood.png\n");
    CHECK(get(p.tmp, "assets/b/crate.obj") == "mtllib crate.mtl\nv 0 0 0\n");

    // A rename keeps the pair's names together and rewrites the line that names it.
    const auto n = p.move("assets/b/crate.obj", "assets/b/chest.obj");
    REQUIRE_MESSAGE(n.ok, error_text(n));
    CHECK(get(p.tmp, "assets/b/chest.obj") == "mtllib chest.mtl\nv 0 0 0\n");

    put(p.tmp, "assets/b/twin.gltf", R"({"buffers":[{"uri":"box.bin"}]})");
    const auto shared = p.move("assets/b/box.gltf", "assets/a/box.gltf");
    CHECK(error_code(shared) == "unsupported");
    CHECK(error_text(shared).find("Move the whole folder") != std::string::npos);
    CHECK(there(p.tmp, "assets/b/box.gltf"));
}

TEST_CASE("assets.move: names the engine reads by convention follow (tables, dialogues, voices, calls)") {
    Project p;
    put(p.tmp, "factoria.json", R"({"format":"factoria.project/1","name":"g"})");
    put(p.tmp, "assets/items.table.json",
        R"({"format":"factoria.table/1","columns":[{"name":"id","type":"string"}],"rows":[]})");
    put(p.tmp, "assets/shop.table.json",
        R"({"format":"factoria.table/1","columns":[{"name":"item","type":"row","table":"items"}],"rows":[]})");
    put(p.tmp, "scripts/give.js", "export default function give() {}\n");
    put(p.tmp, "assets/guard.dialogue", "== start\nguard: Halt! #id:halt\ncall give(1)\n  call  give(2)\nend\n");
    put(p.tmp, "assets/voice/en/guard/halt.wav", "v");
    put(p.tmp, "scripts/talk.js", "fa.dialogue.start(\"guard\");\n");

    const auto t = p.move("assets/items.table.json", "assets/goods.table.json");
    REQUIRE_MESSAGE(t.ok, error_text(t));
    CHECK(get(p.tmp, "assets/shop.table.json").find("\"table\":\"goods\"") != std::string::npos);

    const auto c = p.move("scripts/give.js", "scripts/hand.js");
    REQUIRE_MESSAGE(c.ok, error_text(c));
    CHECK(get(p.tmp, "assets/guard.dialogue") ==
          "== start\nguard: Halt! #id:halt\ncall hand(1)\n  call  hand(2)\nend\n");

    const auto d = p.move("assets/guard.dialogue", "assets/sentry.dialogue");
    REQUIRE_MESSAGE(d.ok, error_text(d));
    CHECK(there(p.tmp, "assets/voice/en/sentry/halt.wav"));
    CHECK(mentions(d.result, "scripts/talk.js", 1, "built in code"));
}

TEST_CASE("assets.move: a rename that only changes the case, under the Windows file rules") {
    struct Rules {
        const bool was = fs::windows_rules();
        Rules() { fs::set_windows_rules(true); }
        ~Rules() { fs::set_windows_rules(was); }
    } rules;
    Project p;
    make_project(p.tmp);
    const auto r = p.move("assets/hero.png", "assets/Hero.png");
    REQUIRE_MESSAGE(r.ok, error_text(r));
    CHECK(get(p.tmp, "scenes/main.scene.json") == replaced(kScene, "assets/hero.png", "assets/Hero.png"));
    bool upper = false, lower = false;
    for (const auto& e : stdfs::directory_iterator(p.tmp.path / "assets")) {
        const std::string name = fs::path_to_utf8(e.path().filename());
        upper = upper || name == "Hero.png";
        lower = lower || name == "hero.png";
    }
    CHECK(upper);
    CHECK_FALSE(lower);
    const auto folder = p.move("prefabs", "Prefabs");
    CHECK(error_code(folder) == "protected_path");

    // A file another program holds open cannot move; the answer names it and nothing changed.
    const auto before = tree(p.tmp);
    {
        fs::ReadStream held(p.tmp.path / "assets" / "Hero.png");
        const auto busy = p.move("assets/Hero.png", "assets/held.png");
        CHECK(error_code(busy) == "file_in_use");
        CHECK(error_text(busy).find("Hero.png") != std::string::npos);
    }
    CHECK(tree(p.tmp) == before);
}

TEST_CASE("assets.move: what it refuses, with a way out") {
    Project p;
    make_project(p.tmp);
    put(p.tmp, "locales/en.json", "{}");
    put(p.tmp, "factoria.json", R"({"format":"factoria.project/1","name":"g","localization":{"languages":["en"]}})");
    put(p.tmp, "build/out.txt", "o");
    put(p.tmp, "assets/sub/x.txt", "x");
    put(p.tmp, "assets/walk.anim.json", "{}");
    const auto before = tree(p.tmp);
    const auto missing = p.move("assets/hero.pgn", "assets/x.png");
    CHECK(error_code(missing) == "not_found");
    CHECK(error_text(missing).find("Did you mean 'assets/hero.png'?") != std::string::npos);
    CHECK(error_code(p.move("assets/Hero.png", "assets/x.png")) == "not_found");
    CHECK(error_code(p.move("assets/hero.png", "assets/heroine.png")) == "already_exists");
    CHECK(error_code(p.move("assets/hero.png", "assets/HEROINE.png")) == "already_exists");
    CHECK(error_code(p.move("assets/hero.png", "../hero.png")) == "invalid_argument");
    CHECK(error_code(p.move("assets/hero.png", "assets/hero.jpg")) == "invalid_argument");
    CHECK(error_code(p.move("scenes/main.scene.json", "scenes/main.json")) == "invalid_argument");
    CHECK(error_code(p.move("assets/walk.anim.json", "assets/walk.json")) == "invalid_argument");
    CHECK(error_code(p.move("assets/hero.png", ".git/hero.png")) != "ok");
    CHECK(error_code(p.move("assets/hero.png", "build/hero.png")) == "protected_path");
    CHECK(error_code(p.move("build/out.txt", "assets/out.txt")) == "protected_path");
    CHECK(error_code(p.move("factoria.json", "assets/factoria.json")) == "protected_path");
    CHECK(error_code(p.move("assets", "stuff")) == "protected_path");
    CHECK(error_code(p.move("locales/en.json", "locales/fr.json")) == "unsupported");
    CHECK(error_code(p.move("assets/sub", "assets/sub/inner")) == "invalid_argument");
    CHECK(error_code(p.move({{"from", Json::array()}, {"to", "assets"}})) == "invalid_argument");
    CHECK(error_code(p.move("assets/hero.png", "assets/hero.png")) == "invalid_argument");
    CHECK(tree(p.tmp) == before);
}

TEST_CASE("assets.move: a write that fails half way leaves everything as it was") {
    for (const char* step : {"write", "rename", "replace"}) {
        CAPTURE(std::string(step));
        for (int after : {0, 1, 3}) {
            CAPTURE(after);
            AssetMoveHooks hooks;
            auto seen = std::make_shared<int>(0);
            hooks.fault = [step, after, seen](std::string_view at, const std::string&) {
                return at == step && (*seen)++ == after;
            };
            Project p(hooks);
            make_project(p.tmp);
            const auto before = tree(p.tmp);
            const auto r = p.move("assets/hero.png", "assets/new/deep/hero.png");
            if (std::string(step) == "rename" && after > 1) {  // only two renames to fail
                CHECK(r.ok);
                continue;
            }
            CHECK(error_code(r) == "io_error");
            CHECK(error_text(r).find("put back") != std::string::npos);
            CHECK(tree(p.tmp) == before);
        }
    }
}

TEST_CASE("assets.move: a checkpoint taken before it (what a chat's Revert restores) takes the whole move back") {
    Project p;
    make_project(p.tmp);
    register_checkpoint_commands(p.reg, p.root());
    const auto files = [&] {
        std::map<std::string, std::string> out;
        for (auto& [path, bytes] : tree(p.tmp))
            if (!path.starts_with(".factoria") && bytes != "<folder>") out[path] = bytes;
        return out;
    };
    const auto before = files();
    const auto made = p.reg.call("checkpoint.create", Json::object({{"label", "before"}}));
    REQUIRE_MESSAGE(made.ok, error_text(made));
    REQUIRE(p.move("assets/hero.png", "art/hero.png").ok);
    REQUIRE(files() != before);
    const auto restored = p.reg.call("checkpoint.restore", Json::object({{"id", made.result["id"]}}));
    REQUIRE_MESSAGE(restored.ok, error_text(restored));
    CHECK(files() == before);
}

TEST_CASE("assets.move: a host's check stops it before anything is written") {
    AssetMoveHooks hooks;
    hooks.check = [](const AssetMove& move) {
        CHECK(move.moved_to("assets/hero.png") == "assets/x.png");
        CHECK(move.moved_to("assets/other.png").empty());
        CHECK(move.other_files_rewritten() == 6);
        throw CommandError("locked", "held", "wait");
    };
    Project p(hooks);
    make_project(p.tmp);
    const auto before = tree(p.tmp);
    CHECK(error_code(p.move("assets/hero.png", "assets/x.png")) == "locked");
    CHECK(error_code(p.move({{"from", "assets/hero.png"}, {"to", "assets/x.png"}, {"dryRun", true}})) == "locked");
    CHECK(tree(p.tmp) == before);
}

TEST_CASE("assets.move: two files that would land on one name are refused, both named, before anything is written") {
    Project p;
    put(p.tmp, "factoria.json", R"({"format":"factoria.project/1","name":"g"})");
    const char* const gltf = R"({"asset":{"version":"2.0"},"buffers":[{"uri":"scene.bin","byteLength":4}]})";
    put(p.tmp, "a/x.gltf", gltf);
    put(p.tmp, "a/scene.bin", "aaaa");
    put(p.tmp, "b/y.gltf", gltf);
    put(p.tmp, "b/scene.bin", "bbbb");
    put(p.tmp, "a/hero.png", "a");
    put(p.tmp, "a/hero.image.json", "{}");
    put(p.tmp, "b/hero.jpg", "b");
    put(p.tmp, "b/hero.image.json", "{}");
    put(p.tmp, "pack/note.txt", "1");
    put(p.tmp, "other/pack/keep.txt", "k");
    put(p.tmp, "pack.txt", "2");
    put(p.tmp, "models/keep.txt", "k");
    const auto before = tree(p.tmp);
    const auto both = [&](const Json& args, const std::string& first, const std::string& second) {
        const auto r = p.move(args);
        CHECK(error_code(r) == "already_exists");
        CHECK_MESSAGE(error_text(r).find("'" + first + "'") != std::string::npos, error_text(r));
        CHECK_MESSAGE(error_text(r).find("'" + second + "'") != std::string::npos, error_text(r));
        CHECK(tree(p.tmp) == before);
    };
    both({{"from", Json::array({"a/x.gltf", "b/y.gltf"})}, {"to", "models"}}, "a/scene.bin", "b/scene.bin");
    both({{"from", Json::array({"a/hero.png", "b/hero.jpg"})}, {"to", "models"}}, "a/hero.image.json",
         "b/hero.image.json");
    // Into the place a folder of the same move takes, whatever the case.
    both({{"from", Json::array({"pack", "pack.txt"})}, {"to", Json::array({"moved", "Moved/pack.txt"})}}, "pack.txt",
         "pack");
}

TEST_CASE("assets.move: what appears or is saved while it writes is not overwritten") {
    for (const std::string step : {"rename", "replace"}) {
        CAPTURE(step);
        const auto tmpPath = std::make_shared<stdfs::path>();
        auto done = std::make_shared<bool>(false);
        AssetMoveHooks hooks;
        hooks.fault = [step, tmpPath, done](std::string_view at, const std::string& path) {
            if (at != step || *done) return false;
            *done = true;  // another program writes, right before the step
            testing::write_all(*tmpPath / fs::path_from_utf8(step == "rename" ? "assets/knight.png" : path), "theirs");
            return false;
        };
        Project p(hooks);
        *tmpPath = p.tmp.path;
        make_project(p.tmp);
        auto expected = tree(p.tmp);
        const auto r = p.move("assets/hero.png", "assets/knight.png");
        CHECK(error_code(r) == "io_error");
        CHECK(error_text(r).find(step == "rename" ? "appeared" : "was saved") != std::string::npos);
        const auto after = tree(p.tmp);
        std::size_t theirs = 0;
        for (const auto& [path, text] : after) {
            if (text == "theirs") {
                ++theirs;
                continue;
            }
            CHECK_MESSAGE((expected.count(path) && expected.at(path) == text), path);
        }
        CHECK(theirs == 1);
    }
}

TEST_CASE("assets.move: undoing also follows what named the new path since, and redo puts it back") {
    Project p;
    make_project(p.tmp);
    put(p.tmp, "assets/hero.image.json", "{}");
    const auto original = tree(p.tmp);
    const auto moved = p.move({{"from", Json::array({"assets/hero.png", "assets/heroine.png"})},
                               {"to", Json::array({"art/hero.png", "art/queen.png"})}});
    REQUIRE_MESSAGE(moved.ok, error_text(moved));
    // Since the move: a scene that names a new path, a sidecar beside a moved file, a file that shares a name.
    put(p.tmp, "scenes/second.scene.json",
        R"({"format":"factoria.scene/1","entities":[{"id":"q","components":{"Sprite":{"texture":"art/queen.png"}}}]})");
    put(p.tmp, "art/queen.png.import.json", "{}");
    put(p.tmp, "art/hero.jpg", "another");
    const auto changed = tree(p.tmp);
    const auto undone = p.move(moved.result["undo"]["args"]);
    REQUIRE_MESSAGE(undone.ok, error_text(undone));
    CHECK(get(p.tmp, "scenes/second.scene.json").find("\"assets/heroine.png\"") != std::string::npos);
    CHECK(there(p.tmp, "assets/heroine.png.import.json"));
    CHECK(there(p.tmp, "assets/hero.image.json"));  // what went along comes back
    for (const auto& [path, text] : original)
        if (text != "<folder>") CHECK_MESSAGE(get(p.tmp, path) == text, path);
    const auto redone = p.move(undone.result["undo"]["args"]);
    REQUIRE_MESSAGE(redone.ok, error_text(redone));
    for (const auto& [path, text] : changed)
        if (text != "<folder>") CHECK_MESSAGE(get(p.tmp, path) == text, path);
}

TEST_CASE("assets.move: a file with more references than project.graph lists has all of them rewritten") {
    Project p;
    make_project(p.tmp);
    std::string big = "[";
    for (int i = 0; i < 25000; ++i) big += "\"assets/hero.png\",";
    big += "\"end\"]";
    put(p.tmp, "data/big.json", big);
    const auto graph = build_project_graph(p.root());
    REQUIRE(graph.ok());
    CHECK(graph->cut == "data/big.json");
    const auto r = p.move("assets/hero.png", "assets/knight.png");
    REQUIRE_MESSAGE(r.ok, error_text(r));
    CHECK(get(p.tmp, "data/big.json").find("hero") == std::string::npos);
}

TEST_CASE("assets.move: a name, a tag or a shown text that reads like a path stays on disk") {
    // Every process that runs the command has the component types (an engine registers them); they say what a field holds.
    if (!TypeRegistry::global().find("Text")) register_builtin_components(TypeRegistry::global());
    Project p;
    put(p.tmp, "factoria.json", R"({"format":"factoria.project/1","name":"g"})");
    put(p.tmp, "assets/a.png", "a");
    const auto doc = [](const std::string& texture) {
        return R"({"format":"factoria.scene/1","entities":[{"id":"e","name":"assets/a.png","tags":["assets/a.png"],)"
               R"("components":{"Sprite":{"texture":")" +
               texture + R"("},"Text":{"text":"assets/a.png"}}}]})";
    };
    put(p.tmp, "scenes/main.scene.json", doc("assets/a.png"));
    const auto r = p.move("assets/a.png", "assets/b.png");
    REQUIRE_MESSAGE(r.ok, error_text(r));
    CHECK(get(p.tmp, "scenes/main.scene.json") == doc("assets/b.png"));
}

TEST_CASE("assets.move: a non-ASCII letter changes case, and what is not searched is said") {
    Project p;
    put(p.tmp, "factoria.json", R"({"format":"factoria.project/1","name":"g"})");
    put(p.tmp, "assets/\xC3\xA9.png", "e");
    const auto r = p.move("assets/\xC3\xA9.png", "assets/\xC3\x89.png");
    REQUIRE_MESSAGE(r.ok, error_text(r));
    CHECK(tree(p.tmp).count("assets/\xC3\x89.png") == 1);
    CHECK_FALSE(r.result.contains("note"));
    Json many = Json::array();
    for (int i = 0; i < 80; ++i) {
        put(p.tmp, "assets/f" + std::to_string(i) + ".txt", "x");
        many.push_back("assets/f" + std::to_string(i) + ".txt");
    }
    put(p.tmp, "data/keep.txt", "k");
    const auto all = p.move({{"from", many}, {"to", "data"}});
    REQUIRE_MESSAGE(all.ok, error_text(all));
    CHECK(all.result.value("note", "").find("of 80 renamed paths") != std::string::npos);
}

TEST_CASE("assets.move: a model whose buffer moved out of its folder still loads") {
    Project p;
    put(p.tmp, "factoria.json", R"({"format":"factoria.project/1","name":"g"})");
    put(p.tmp, "models/a.gltf", R"({"asset":{"version":"2.0"},"buffers":[{"uri":"a.bin","byteLength":4}]})");
    put(p.tmp, "models/a.bin", "abcd");
    const auto r = p.move("models/a.bin", "data/a.bin");
    REQUIRE_MESSAGE(r.ok, error_text(r));
    CHECK(get(p.tmp, "models/a.gltf").find("\"../data/a.bin\"") != std::string::npos);
    const auto nodes = read_gltf_nodes(p.root() + "/models/a.gltf");
    CHECK_MESSAGE(nodes.ok(), (nodes.ok() ? std::string() : nodes.error().message));
}

TEST_CASE("assets.move: the open scene of a running engine follows, and its file is not loaded over it") {
    testing::TempDir tmp;
    const stdfs::path dir = tmp.path / "game";
    REQUIRE(create_project(fs::path_to_utf8(dir), "2d-empty", {}).ok());
    testing::write_all(dir / "assets" / "hero.png", "x");
    EngineConfig cfg;
    cfg.projectDir = fs::path_to_utf8(dir);
    cfg.graphics = false;
    cfg.headless = true;
    cfg.audioDevice = false;
    cfg.hotReload = false;
    cfg.memoryStorage = true;
    cfg.platformBackend = "fake";
    const stdfs::path oldRoot = fs::project_root();
    {
        Engine engine;
        std::string err;
        REQUIRE_MESSAGE(engine.init(cfg, nullptr, &err), err);
        register_project_commands(engine, cfg.projectDir, false);
        auto& commands = engine.commands();
        REQUIRE(commands
                    .call("scene.spawn",
                          Json::parse(R"({"id":"hero","components":{"Sprite":{"texture":"assets/hero.png"}}})"))
                    .ok);
        REQUIRE(commands.call("scene.save", Json::object()).ok);
        const std::string scene = engine.world().scene_path();
        REQUIRE_FALSE(scene.empty());
        const auto r = commands.call("assets.move", {{"from", "assets/hero.png"}, {"to", "assets/knight.png"}});
        REQUIRE_MESSAGE(r.ok, error_text(r));
        const Entity hero = engine.world().find("hero");
        REQUIRE(engine.world().get<Sprite>(hero));
        CHECK(engine.world().get<Sprite>(hero)->texture == "assets/knight.png");

        const auto s = commands.call("assets.move", {{"from", scene}, {"to", "scenes/first.scene.json"}});
        REQUIRE_MESSAGE(s.ok, error_text(s));
        CHECK(engine.world().scene_path() == "scenes/first.scene.json");
        CHECK(engine.project().mainScene == "scenes/first.scene.json");

        // A folder, with names, tags and shown texts that say its name or the path of a file in it.
        testing::write_all(dir / "enemies" / "orc.png", "x");
        REQUIRE(commands
                    .call("scene.spawn", Json::parse(R"({"id":"orc","name":"enemies","tags":["enemies"],
                            "components":{"Sprite":{"texture":"enemies/orc.png"},"Text":{"text":"enemies"}}})"))
                    .ok);
        REQUIRE(commands
                    .call("scene.spawn", Json::parse(R"({"id":"sign","name":"enemies/orc.png",
                            "components":{"Text":{"text":"enemies/orc.png"}}})"))
                    .ok);
        REQUIRE(commands.call("scene.save", Json::object()).ok);
        const auto folder = commands.call("assets.move", {{"from", "enemies"}, {"to", "foes"}});
        REQUIRE_MESSAGE(folder.ok, error_text(folder));
        CHECK(engine.world().get<Sprite>(engine.world().find("orc"))->texture == "foes/orc.png");
        const Json followed = save_scene(engine.world());
        REQUIRE(commands.call("scene.load", {{"path", engine.world().scene_path()}}).ok);
        CHECK(save_scene(engine.world()) == followed);

        engine.set_play_world(true);
        CHECK(error_code(commands.call("assets.move", {{"from", "assets/knight.png"}, {"to", "assets/x.png"}})) ==
              "invalid_state");
        engine.set_play_world(false);
        engine.shutdown();
    }
    fs::set_project_root(oldRoot);
}
