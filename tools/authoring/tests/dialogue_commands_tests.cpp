// dialogue.* authoring commands (tools/authoring/src/dialogue_commands.cpp): dialogue.check (file problems with line and column,
// stem collisions, translations and voice files against the line ids), dialogue.fix_ids (only the ids change, undo and redo through
// dialogue.restore).
#include <doctest.h>

#include <filesystem>
#include <fstream>

#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/scene/dialogue.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1",
  "name": "Dialogue Commands Test",
  "id": "com.example.dialoguecommands",
  "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" },
  "physics": { "fixedHz": 60, "pixelsPerMeter": 100 },
  "localization": { "defaultLanguage": "en", "languages": ["en", "es"] }
})";

struct TempProject {
    stdfs::path dir;
    TempProject() {
        dir = fs::make_temp_dir("fa_dlgcmd_test").value();
        put("factoria.json", kProject);
        put("scenes/main.scene.json", R"({"format":"factoria.scene/1","entities":[]})");
    }
    ~TempProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void put(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    std::string get(const std::string& rel) const {
        std::ifstream in(dir / rel, std::ios::binary);
        return std::string((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    }
};

struct Fixture {
    TempProject p;
    Engine e;
    Fixture() {
        EngineConfig c;
        c.projectDir = p.dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        std::string err;
        REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    }
    CommandResult call(const char* cmd, Json args) { return e.commands().call(cmd, args); }
};

bool has_code(const Json& list, const std::string& code, const std::string& file = {}) {
    for (const Json& i : list)
        if (i["code"] == code && (file.empty() || i["file"] == file)) return true;
    return false;
}

const char* kElder = "// The elder.\n@start a\n\n== a\nelder: Hello. #id:aaaaaa\nelder: Bye.\n-> end\n";

}  // namespace

TEST_CASE("dialogue.check: a file's problems come with line, column, code and a fix") {
    Fixture f;
    f.p.put("assets/dialogue/bad.dialogue", "@start a\n== a\nelder: Hi. #id:111111\n-> nowhere\n");
    auto r = f.call("dialogue.check", Json{{"path", "assets/dialogue/bad.dialogue"}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["ok"] == false);
    REQUIRE(r.result["errors"].size() >= 1);
    const Json& err = r.result["errors"][0];
    CHECK(err["file"] == "assets/dialogue/bad.dialogue");
    CHECK(err["line"] == 4);
    CHECK(err["column"].get<int>() >= 1);
    CHECK_FALSE(err["code"].get<std::string>().empty());
    CHECK_FALSE(err["hint"].get<std::string>().empty());

    r = f.call("dialogue.check", Json{{"path", "assets/dialogue/bda.dialogue"}});
    CHECK_FALSE(r.ok);
    CHECK(r.error["code"] == "not_found");
    r = f.call("dialogue.check", Json{{"path", "assets/dialogue/bad.txt"}});
    CHECK_FALSE(r.ok);
}

TEST_CASE("dialogue.check: a clean file is ok; a line with no id is a warning") {
    Fixture f;
    f.p.put("assets/dialogue/elder.dialogue", kElder);
    auto r = f.call("dialogue.check", Json::object());
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["ok"] == true);
    CHECK(r.result["files"].size() == 1);
    CHECK(has_code(r.result["warnings"], "missing-id", "assets/dialogue/elder.dialogue"));
}

TEST_CASE("dialogue.check: files with one name, translations and voice files of lines that do not exist") {
    Fixture f;
    f.p.put("assets/dialogue/elder.dialogue", kElder);
    f.p.put("assets/other/Elder.dialogue", kElder);
    f.p.put("locales/en.json", R"({"dialogue":{"elder":{"aaaaaa":"Hello."}}})");
    f.p.put("locales/es.json", R"({"dialogue":{"elder":{"zzzzzz":"Adios."},"ghost":{"aaaaaa":"x"}}})");
    f.p.put("assets/voice/es/elder/aaaaaa.ogg", "x");
    f.p.put("assets/voice/es/elder/bbbbbb.ogg", "x");
    f.p.put("assets/voice/es/ghost/aaaaaa.ogg", "x");

    auto r = f.call("dialogue.check", Json::object());
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["ok"] == false);
    CHECK(has_code(r.result["errors"], "stem-collision", "assets/dialogue/elder.dialogue"));
    CHECK(has_code(r.result["errors"], "stem-collision", "assets/other/Elder.dialogue"));
    CHECK(has_code(r.result["warnings"], "missing-translation", "assets/dialogue/elder.dialogue"));
    CHECK(has_code(r.result["warnings"], "unused-translation", "locales/es.json"));
    CHECK(has_code(r.result["warnings"], "orphan-voice", "assets/voice/es/elder/bbbbbb.ogg"));
    CHECK(has_code(r.result["warnings"], "orphan-voice", "assets/voice/es/ghost/aaaaaa.ogg"));
    CHECK_FALSE(has_code(r.result["warnings"], "orphan-voice", "assets/voice/es/elder/aaaaaa.ogg"));
    int unusedEs = 0;
    for (const Json& w : r.result["warnings"])
        if (w["code"] == "unused-translation") ++unusedEs;
    CHECK(unusedEs == 2);  // dialogue.elder.zzzzzz, and the keys of the dialogue "ghost"

    // One file: the voice of other dialogues is not its business.
    r = f.call("dialogue.check", Json{{"path", "assets/dialogue/elder.dialogue"}});
    REQUIRE(r.ok);
    CHECK(has_code(r.result["warnings"], "orphan-voice", "assets/voice/es/elder/bbbbbb.ogg"));
    CHECK_FALSE(has_code(r.result["warnings"], "orphan-voice", "assets/voice/es/ghost/aaaaaa.ogg"));
    CHECK(has_code(r.result["errors"], "stem-collision"));
}

TEST_CASE("dialogue.fix_ids appends the ids and nothing else; undo, redo and a second run") {
    Fixture f;
    const std::string text = "// Intro\r\n@start a\r\n\r\n// about a\r\n== a #mood:calm\r\n// a comment inside\r\n"
                             "elder: Hello. #voice:hi\r\n: Narration\r\n* Yes\r\n    elder: Fine.\r\n"
                             "* [enable 1 == 1 else \"No.\"] No #id:keep01\r\n    -> end\r\n-> end";
    f.p.put("assets/dialogue/e.dialogue", text);

    auto r = f.call("dialogue.fix_ids", Json{{"path", "assets/dialogue/e.dialogue"}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["assigned"] == 4);
    const std::string after = f.p.get("assets/dialogue/e.dialogue");
    // Line by line: the same line, or the same line plus " #id:xxxxxx" before its line end.
    auto split_lines = [](const std::string& t) {
        std::vector<std::string> out;
        std::size_t at = 0;
        while (at < t.size()) {
            const std::size_t nl = t.find('\n', at);
            const std::size_t end = nl == std::string::npos ? t.size() : nl + 1;
            out.push_back(t.substr(at, end - at));
            at = end;
        }
        return out;
    };
    const auto was = split_lines(text), now = split_lines(after);
    REQUIRE(was.size() == now.size());
    int ids = 0;
    for (std::size_t i = 0; i < was.size(); ++i) {
        if (was[i] == now[i]) continue;
        ++ids;
        std::string body = was[i], ending;
        while (!body.empty() && (body.back() == '\r' || body.back() == '\n')) {
            ending.insert(ending.begin(), body.back());
            body.pop_back();
        }
        CHECK(now[i].size() == body.size() + 11 + ending.size());
        CHECK(now[i].compare(0, body.size() + 5, body + " #id:") == 0);
        CHECK(now[i].substr(now[i].size() - ending.size()) == ending);
    }
    CHECK(ids == 4);
    CHECK(after.find("#id:keep01") != std::string::npos);

    auto parsed = parse_dialogue(after, "assets/dialogue/e.dialogue");
    CHECK(parsed.ok());
    for (const DialogueTextRef& t : dialogue_texts(parsed.doc)) CHECK(t.explicitId);

    // Second run: nothing to do.
    r = f.call("dialogue.fix_ids", Json{{"path", "assets/dialogue/e.dialogue"}});
    REQUIRE(r.ok);
    CHECK(r.result["assigned"] == 0);
    CHECK(f.p.get("assets/dialogue/e.dialogue") == after);

    // Undo and redo through dialogue.restore.
    r = f.call("dialogue.fix_ids", Json{{"path", "assets/dialogue/e.dialogue"}});
    f.p.put("assets/dialogue/e.dialogue", text);
    r = f.call("dialogue.fix_ids", Json{{"path", "assets/dialogue/e.dialogue"}});
    REQUIRE(r.ok);
    const Json undo = r.result["undo"];
    CHECK(undo["command"] == "dialogue.restore");
    auto u = f.call("dialogue.restore", undo["args"]);
    REQUIRE_MESSAGE(u.ok, u.error.dump());
    CHECK(f.p.get("assets/dialogue/e.dialogue") == text);
    auto redo = f.call("dialogue.restore", u.result["undo"]["args"]);
    REQUIRE(redo.ok);
    CHECK(f.p.get("assets/dialogue/e.dialogue") == after);
}

TEST_CASE("dialogue.fix_ids refuses a file with errors and writes nothing; restore with null deletes") {
    Fixture f;
    const std::string bad = "@start a\n== a\nelder: Hi.\n-> nowhere\n";
    f.p.put("assets/dialogue/bad.dialogue", bad);
    auto r = f.call("dialogue.fix_ids", Json{{"path", "assets/dialogue/bad.dialogue"}});
    CHECK_FALSE(r.ok);
    CHECK(r.error["code"] == "invalid_argument");
    CHECK(f.p.get("assets/dialogue/bad.dialogue") == bad);

    auto d = f.call("dialogue.restore", Json{{"path", "assets/dialogue/bad.dialogue"}, {"text", nullptr}});
    REQUIRE(d.ok);
    CHECK_FALSE(stdfs::exists(f.p.dir / "assets/dialogue/bad.dialogue"));
    auto back = f.call("dialogue.restore", d.result["undo"]["args"]);
    REQUIRE(back.ok);
    CHECK(f.p.get("assets/dialogue/bad.dialogue") == bad);
}

TEST_CASE("dialogue.fix_ids keeps a byte-order mark, in the file and in its undo") {
    Fixture f;
    const std::string text = std::string("\xEF\xBB\xBF") + "@start a\n== a\nelder: Hi.\n-> end\n";
    f.p.put("assets/dialogue/b.dialogue", text);
    auto r = f.call("dialogue.fix_ids", Json{{"path", "assets/dialogue/b.dialogue"}});
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["assigned"] == 1);
    CHECK(f.p.get("assets/dialogue/b.dialogue").compare(0, 3, "\xEF\xBB\xBF") == 0);
    auto u = f.call("dialogue.restore", r.result["undo"]["args"]);
    REQUIRE(u.ok);
    CHECK(f.p.get("assets/dialogue/b.dialogue") == text);
    auto s = f.call("dialogue.set_node",
                    Json{{"path", "assets/dialogue/b.dialogue"}, {"node", "a"}, {"text", "elder: Yo.\n-> end"}});
    REQUIRE_MESSAGE(s.ok, s.error.dump());
    CHECK(f.p.get("assets/dialogue/b.dialogue") ==
          std::string("\xEF\xBB\xBF") + "@start a\n== a\nelder: Yo.\n-> end\n");
    auto back = f.call("dialogue.restore", s.result["undo"]["args"]);
    REQUIRE(back.ok);
    CHECK(f.p.get("assets/dialogue/b.dialogue") == text);
}

TEST_CASE("dialogue.create refuses to overwrite; dialogue.list reads nodes, texts and targets") {
    Fixture f;
    auto c = f.call(
        "dialogue.create",
        Json{{"path", "assets/dialogue/n.dialogue"}, {"speakers", Json::array({"elder", "hero"})}, {"start", "intro"}});
    REQUIRE_MESSAGE(c.ok, c.error.dump());
    CHECK(f.p.get("assets/dialogue/n.dialogue") == "@speakers elder, hero\n@start intro\n\n== intro\nend\n");
    CHECK_FALSE(f.call("dialogue.create", Json{{"path", "assets/dialogue/n.dialogue"}}).ok);
    CHECK_FALSE(f.call("dialogue.create", Json{{"path", "assets/dialogue/x.dialogue"}, {"start", "end"}}).ok);
    CHECK_FALSE(stdfs::exists(f.p.dir / "assets/dialogue/x.dialogue"));
    auto d = f.call("dialogue.restore", c.result["undo"]["args"]);
    REQUIRE(d.ok);
    CHECK_FALSE(stdfs::exists(f.p.dir / "assets/dialogue/n.dialogue"));

    f.p.put("assets/dialogue/elder.dialogue", kElder);
    auto l = f.call("dialogue.list", Json{{"path", "assets/dialogue/elder.dialogue"}});
    REQUIRE_MESSAGE(l.ok, l.error.dump());
    CHECK(l.result["start"] == "a");
    REQUIRE(l.result["nodes"].size() == 1);
    const Json& n = l.result["nodes"][0];
    CHECK(n["name"] == "a");
    CHECK(n["line"] == 4);
    CHECK(n["endLine"] == 7);
    CHECK(n["targets"].size() == 0);  // `-> end` is the end, not a target
    REQUIRE(n["texts"].size() == 2);
    CHECK(n["texts"][0]["id"] == "aaaaaa");
    CHECK(n["texts"][0]["explicitId"] == true);
}

TEST_CASE("dialogue node edits keep every other byte, CRLF and comments; refusals list the issues") {
    Fixture f;
    const std::string text =
        "// top\r\n@var gold = 1\r\n@start a\r\n\r\n// about a\r\n== a\r\nelder: Hi. #id:111111\r\n-> b\r\n\r\n"
        "// about b\r\n== b\r\nelder: Bye. #id:222222\r\nif visits(\"a\") > 0\r\n    -> a\r\nend\r\n";
    const std::string path = "assets/dialogue/m.dialogue";
    f.p.put(path, text);

    // set_node: body only, CRLF kept, the comments and node b untouched.
    auto s =
        f.call("dialogue.set_node", Json{{"path", path}, {"node", "a"}, {"text", "elder: Hello. #id:111111\n-> b"}});
    REQUIRE_MESSAGE(s.ok, s.error.dump());
    std::string want = text;
    want.replace(want.find("elder: Hi."), 10, "elder: Hello.");
    CHECK(f.p.get(path) == want);
    CHECK(f.call("dialogue.restore", s.result["undo"]["args"]).ok);
    CHECK(f.p.get(path) == text);

    // A text with a new error is refused with the issues; the file is unchanged.
    auto bad = f.call("dialogue.set_node", Json{{"path", path}, {"node", "a"}, {"text", "elder: Hi.\n-> nowhere"}});
    CHECK_FALSE(bad.ok);
    CHECK(bad.error["data"]["errors"].size() >= 1);
    CHECK(f.p.get(path) == text);
    // A header of another name, or two nodes, are refused.
    CHECK_FALSE(f.call("dialogue.set_node", Json{{"path", path}, {"node", "a"}, {"text", "== z\nend"}}).ok);
    CHECK_FALSE(f.call("dialogue.set_node", Json{{"path", path}, {"node", "a"}, {"text", "end\n== z\nend"}}).ok);
    CHECK_FALSE(f.call("dialogue.set_node", Json{{"path", path}, {"node", "nope"}, {"text", "end"}}).ok);
    CHECK(f.p.get(path) == text);

    // add_node after a.
    auto add = f.call("dialogue.add_node",
                      Json{{"path", path}, {"node", "c"}, {"after", "a"}, {"text", ": Narration\n-> end"}});
    REQUIRE_MESSAGE(add.ok, add.error.dump());
    const std::string added = f.p.get(path);
    CHECK(added.find("== c\r\n: Narration\r\n-> end\r\n\r\n// about b") != std::string::npos);
    CHECK(f.call("dialogue.restore", add.result["undo"]["args"]).ok);
    CHECK(f.p.get(path) == text);
    CHECK_FALSE(f.call("dialogue.add_node", Json{{"path", path}, {"node", "a"}}).ok);
    // At the end of a file with no final line end.
    f.p.put("assets/dialogue/t.dialogue", "== a\nend");
    auto tail = f.call("dialogue.add_node", Json{{"path", "assets/dialogue/t.dialogue"}, {"node", "b"}});
    REQUIRE_MESSAGE(tail.ok, tail.error.dump());
    CHECK(f.p.get("assets/dialogue/t.dialogue") == "== a\nend\n\n== b\nend\n");

    // remove_node refuses while it is named; force removes it with its comment.
    auto rm = f.call("dialogue.remove_node", Json{{"path", path}, {"node", "b"}});
    CHECK_FALSE(rm.ok);
    CHECK(rm.error["data"]["references"].size() == 1);
    CHECK(f.p.get(path) == text);
    auto rmf = f.call("dialogue.remove_node", Json{{"path", path}, {"node", "b"}, {"force", true}});
    REQUIRE_MESSAGE(rmf.ok, rmf.error.dump());
    const std::string removed = f.p.get(path);
    CHECK(removed.find("== b") == std::string::npos);
    CHECK(removed.find("about b") == std::string::npos);
    CHECK(removed.find("about a") != std::string::npos);
    CHECK(f.call("dialogue.restore", rmf.result["undo"]["args"]).ok);
    CHECK(f.p.get(path) == text);

    // rename_node updates the header, `->`, visits and @start.
    auto rn = f.call("dialogue.rename_node", Json{{"path", path}, {"from", "a"}, {"to", "hub"}});
    REQUIRE_MESSAGE(rn.ok, rn.error.dump());
    CHECK(rn.result["changes"] == 4);  // @start, header, visits, -> a
    std::string renamed = text;
    renamed.replace(renamed.find("@start a"), 8, "@start hub");
    renamed.replace(renamed.find("== a"), 4, "== hub");
    renamed.replace(renamed.find("visits(\"a\")"), 11, "visits(\"hub\")");
    renamed.replace(renamed.find("-> a\r\nend"), 4, "-> hub");
    CHECK(f.p.get(path) == renamed);
    CHECK(f.call("dialogue.restore", rn.result["undo"]["args"]).ok);
    CHECK(f.p.get(path) == text);
    CHECK_FALSE(f.call("dialogue.rename_node", Json{{"path", path}, {"from", "a"}, {"to", "b"}}).ok);
    CHECK_FALSE(f.call("dialogue.rename_node", Json{{"path", path}, {"from", "a"}, {"to", "end"}}).ok);
    CHECK_FALSE(f.call("dialogue.rename_node", Json{{"path", path}, {"from", "a"}, {"to", "1x"}}).ok);
    CHECK(f.p.get(path) == text);
}

TEST_CASE("dialogue.cover reads dialogueSeen of a session") {
    Fixture f;
    f.p.put("assets/dialogue/elder.dialogue", kElder);
    auto none = f.call("dialogue.cover", Json::object());
    CHECK_FALSE(none.ok);
    f.p.put(".factoria/sessions/20260101-000000/session.json", R"({"frames":1})");
    CHECK_FALSE(f.call("dialogue.cover", Json::object()).ok);
    f.p.put(".factoria/sessions/20260101-000100/session.json",
            R"({"frames":1,"dialogueSeen":{"assets\\dialogue\\elder.dialogue":["aaaaaa","old001"]}})");
    auto r = f.call("dialogue.cover", Json::object());
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["session"] == "20260101-000100");
    REQUIRE(r.result["files"].size() == 1);
    const Json& file = r.result["files"][0];
    CHECK(file["total"] == 2);
    CHECK(file["seen"] == 1);
    CHECK(file["percent"] == 50.0);
    REQUIRE(file["unseen"].size() == 1);
    CHECK(file["unseen"][0]["text"] == "Bye.");
    CHECK(file["unseen"][0]["node"] == "a");
    CHECK(file["staleSeen"][0] == "old001");
    CHECK(file["unseenNodes"].size() == 0);
    CHECK_FALSE(f.call("dialogue.cover", Json{{"session", "nope"}}).ok);
}
