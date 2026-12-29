// window_test.*: a project's window without the editor (fa/tooling/window_test.h), and the types of a window's file.
#include <doctest.h>

#include <algorithm>
#include <cctype>
#include <filesystem>
#include <string>
#include <vector>

#include "fa/core/capability.h"
#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/script/script.h"
#include "fa/tooling/project_trust.h"
#include "fa/tooling/scaffold.h"
#include "fa/tooling/tooling.h"
#include "fa/tooling/window_typings.h"
#include "fa/toolui/data.h"
#include "fa_test_paths.h"  // FA_REPO_ROOT
#include "test_helpers.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

constexpr const char* kChecker = R"js(const panel = {
  title: "Checker",
  state: { said: "nothing", names: [] },
  view: (ctx) => ({ kind: "column", id: "root", children: [
    { kind: "textField", id: "who", name: "Who", props: { value: "coin" } },
    { kind: "button", id: "greet", name: "Greet" },
    { kind: "button", id: "save", name: "Save" },
    { kind: "button", id: "write", name: "Write" },
    { kind: "text", id: "said", props: { text: ctx.state.said } },
  ] }),
  on: {
    greet(event, ctx) {
      const made = ctx.call("level.greet", { who: ctx.values.who || "coin" });
      ctx.state.said = "Hello " + made.name;
    },
    save(event, ctx) {
      try { ctx.call("scene.save", { path: "scenes/other.scene.json" }); ctx.state.said = "saved"; }
      catch (e) { ctx.state.said = "refused: " + e.message; }
    },
    wrte(event, ctx) {},
  },
};
export default panel;
)js";

struct Project {
    testing::TempDir tmp;
    testing::ScratchShareHome share;
    stdfs::path dir;
    Engine engine;

    Project() {
        dir = tmp.path / "game";
        REQUIRE(create_project(fs::path_to_utf8(dir), "2d-empty", {}).ok());
        EngineConfig cfg;
        cfg.projectDir = fs::path_to_utf8(dir);
        cfg.graphics = false;
        cfg.headless = true;
        cfg.audioDevice = false;
        cfg.hotReload = false;
        cfg.memoryStorage = true;
        cfg.platformBackend = "fake";
        std::string err;
        REQUIRE_MESSAGE(engine.init(cfg, nullptr, &err), err);
        register_project_commands(engine, cfg.projectDir);
    }

    void write(const std::string& path, const std::string& text) {
        const stdfs::path file = dir / fs::path_from_utf8(path);
        stdfs::create_directories(file.parent_path());
        testing::write_all(file, text);
    }

    // As `factoria test` drives a window: with the rights of a test.
    Json call(const std::string& name, const Json& args) {
        const CommandCapabilityScope asATest(capability_sets::test_script());
        const CommandResult r = engine.commands().call(name, args);
        REQUIRE_MESSAGE(r.ok, name << ": " << r.error.dump());
        return r.result;
    }

    Json refused(const std::string& name, const Json& args) {
        const CommandCapabilityScope asATest(capability_sets::test_script());
        const CommandResult r = engine.commands().call(name, args);
        REQUIRE_MESSAGE(!r.ok, name << " was not refused: " << r.result.dump());
        return r.error;
    }

    // The node with this id in a read of the window.
    Json node(const std::string& window, const std::string& id) {
        const Json read = call("window_test.read", Json{{"window", window}});
        for (const Json& n : read["nodes"])
            if (n["id"] == id) return n;
        FAIL("no node " << id << " in " << read.dump());
        return {};
    }
};

Json greeting() { return Json{{"level.greet", Json{{"result", Json{{"name", "Ada"}}}}}}; }

bool mentions(const Json& list, const std::string& what) {
    return std::any_of(list.begin(), list.end(),
                       [&what](const Json& s) { return s.get<std::string>().find(what) != std::string::npos; });
}

}  // namespace

TEST_CASE("window test: a window is read by role and name, pressed and typed into") {
    Project p;
    p.write("tools/windows/checker.js", kChecker);
    const Json open = p.call("window_test.open", Json{{"window", "checker"}, {"answers", greeting()}});
    CHECK_MESSAGE(!open.contains("fault"), open.dump());
    CHECK(open["title"] == "Checker");
    CHECK(open["calls"].empty());
    const Json buttons = p.call("window_test.read", Json{{"window", "checker"}, {"role", "button"}})["nodes"];
    REQUIRE(buttons.size() == 3);
    CHECK(buttons[0]["name"] == "Greet");
    CHECK(buttons[0]["id"] == "root/greet");

    Json done = p.call("window_test.press", Json{{"window", "checker"}, {"role", "button"}, {"name", "Greet"}});
    REQUIRE(done["calls"].size() == 1);
    CHECK(done["calls"][0]["command"] == "level.greet");
    CHECK(done["calls"][0]["args"]["who"] == "coin");
    CHECK(done["calls"][0]["standIn"] == true);
    CHECK(p.node("checker", "root/said")["name"] == "Hello Ada");

    // Typing replaces what the field held, and the next press sends it.
    p.call("window_test.type", Json{{"window", "checker"}, {"role", "textField"}, {"name", "Who"}, {"text", "gem"}});
    CHECK(p.node("checker", "root/who")["value"] == "gem");
    done = p.call("window_test.press", Json{{"window", "checker"}, {"id", "root/greet"}});
    REQUIRE(done["calls"].size() == 1);
    CHECK(done["calls"][0]["args"]["who"] == "gem");

    CHECK(p.call("window_test.close", Json{{"window", "checker"}})["closed"] == true);
    const Json gone = p.refused("window_test.read", Json{{"window", "checker"}});
    CHECK(gone["hint"].get<std::string>().find("window_test.open") != std::string::npos);
}

TEST_CASE("window test: of a window that calls a lot, the newest calls are told and the others counted") {
    Project p;
    p.write("tools/windows/many.js", R"js(const panel = {
  view: () => ({ kind: "column", id: "root", children: [
    { kind: "button", id: "lots", name: "Lots" }, { kind: "button", id: "one", name: "One" } ] }),
  on: {
    lots(event, ctx) { for (let i = 0; i < 1002; ++i) ctx.call("level.greet", { i }); },
    one(event, ctx) { ctx.call("level.greet", { i: "last" }); },
  },
};
export default panel;
)js");
    p.call("window_test.open", Json{{"window", "many"}, {"answers", greeting()}});
    Json done = p.call("window_test.press", Json{{"window", "many"}, {"id", "root/lots"}});
    REQUIRE_MESSAGE(!done.contains("fault"), done["fault"].dump());
    REQUIRE(done["calls"].size() == 1000);
    CHECK(done["callsLeftOut"] == 2);
    CHECK(done["calls"][0]["args"]["i"] == 2);
    CHECK(done["calls"][999]["args"]["i"] == 1001);
    done = p.call("window_test.press", Json{{"window", "many"}, {"id", "root/one"}});
    REQUIRE(done["calls"].size() == 1);
    CHECK(done["calls"][0]["args"]["i"] == "last");
    CHECK_FALSE(done.contains("callsLeftOut"));
}

TEST_CASE("window test: a window's commands run for real, with the rights of who drives it") {
    Project p;
    p.write("tools/windows/checker.js", kChecker);
    // The window declares no capabilities, so it asks for writeProject too: a test gives it nothing more than its own.
    p.call("window_test.open", Json{{"window", "checker"}});
    const Json done = p.call("window_test.press", Json{{"window", "checker"}, {"id", "root/save"}});
    REQUIRE(done["calls"].size() == 1);
    CHECK(done["calls"][0]["ok"] == false);
    CHECK_MESSAGE(done["calls"][0]["error"].get<std::string>().find("writeProject") != std::string::npos, done.dump());
    CHECK(p.node("checker", "root/said")["name"].get<std::string>().starts_with("refused: "));
    CHECK_FALSE(stdfs::exists(p.dir / "scenes" / "other.scene.json"));
}

TEST_CASE("window test: mistakes teach, with the file and the line") {
    Project p;
    p.write("tools/windows/checker.js", kChecker);
    p.write("tools/windows/wrong.js", R"js(export default {
  view: () => ({ kind: "column", id: "root", children: [
    { kind: "button", id: "go", name: "Go",
      props: { primry: true } },
    { kind: "buton", id: "two", name: "Two" },
    { kind: "button", name: "No id" },
  ] }),
};
)js");
    const Json open = p.call("window_test.open", Json{{"window", "wrong"}});
    REQUIRE_MESSAGE(open.contains("errors"), open.dump());
    const auto error = [&open](const std::string& what) {
        for (const Json& e : open["errors"])
            if (e["message"].get<std::string>().find(what) != std::string::npos) return e;
        FAIL("no error about " << what << ": " << open.dump());
        return Json();
    };
    CHECK(error("primry")["at"] == "tools/windows/wrong.js:4");
    CHECK(error("buton")["at"] == "tools/windows/wrong.js:5");
    CHECK(error("buton")["hint"].get<std::string>().find("button") != std::string::npos);
    CHECK(error("needs an \"id\"")["at"] == "tools/windows/wrong.js:6");

    // A handler whose key names no widget, and a press that ran nothing.
    p.call("window_test.open", Json{{"window", "checker"}});
    const Json done = p.call("window_test.press", Json{{"window", "checker"}, {"id", "root/write"}});
    REQUIRE_MESSAGE(done.contains("warnings"), done.dump());
    CHECK_MESSAGE(mentions(done["warnings"], "`on[\"wrte\"]` matches no widget"), done.dump());
    CHECK(mentions(done["warnings"], "Did you mean \"write\"?"));

    const Json noName =
        p.refused("window_test.press", Json{{"window", "checker"}, {"role", "button"}, {"name", "Gret"}});
    CHECK(noName["hint"].get<std::string>().find("Did you mean 'Greet'?") != std::string::npos);
    const Json noWindow = p.refused("window_test.open", Json{{"window", "cheker"}});
    CHECK(noWindow["hint"].get<std::string>().find("Did you mean 'checker'?") != std::string::npos);
}

TEST_CASE("window test: a key of the export that is nearly one that is read is told") {
    Project p;
    p.write("tools/windows/typo.js",
            "export default { titel: 'x', view: () => ({ kind: 'column', id: 'root', children: [] }) };\n");
    const Json open = p.call("window_test.open", Json{{"window", "typo"}});
    REQUIRE_MESSAGE(open.contains("warnings"), open.dump());
    CHECK(mentions(open["warnings"], "the key `titel` of the window is not read. Did you mean `title`?"));
}

TEST_CASE("window test: an untrusted project runs a window that asks for much only for who may do little") {
    Project p;
    p.write("tools/windows/wide.js", "export default { capabilities: ['read', 'state', 'writeProject'],\n"
                                     "  view: () => ({ kind: 'column', id: 'root', children: [] }) };\n");
    REQUIRE_FALSE(project_trusted(p.dir));
    // A person, or an agent that may write the project.
    const CommandResult opened = p.engine.commands().call("window_test.open", Json{{"window", "wide"}});
    REQUIRE_MESSAGE(opened.ok, opened.error.dump());
    const Json& user = opened.result;
    REQUIRE_MESSAGE(user.contains("fault"), user.dump());
    CHECK(user["fault"].get<std::string>().find("not trusted") != std::string::npos);
    const Json test = p.call("window_test.open", Json{{"window", "wide"}});
    CHECK_MESSAGE(!test.contains("fault"), test.dump());
}

TEST_CASE("window test: a list given its count shows the rows the window makes for it") {
    Project p;
    p.write("tools/windows/things.js", R"js(export default {
  state: { picked: -1 },
  rows: { things: (first, count) => Array.from({ length: count }, (_, i) => "thing " + (first + i)) },
  view: (ctx) => ({ kind: "column", id: "root", children: [
    { kind: "list", id: "things", name: "Things", props: { count: 100000 } },
    { kind: "text", id: "picked", props: { text: "picked " + ctx.state.picked } },
  ] }),
  on: { things(event, ctx) { if (event.event === "commit") ctx.state.picked = event.value; } },
};
)js");
    const Json open = p.call("window_test.open", Json{{"window", "things"}});
    CHECK_MESSAGE(!open.contains("fault"), open.dump());
    const Json rows = p.call("window_test.read", Json{{"window", "things"}, {"role", "listItem"}})["nodes"];
    REQUIRE_MESSAGE(rows.size() > 3, rows.dump());
    CHECK(rows.size() < 200);
    CHECK(rows[0]["name"] == "thing 0");
    p.call("window_test.press", Json{{"window", "things"}, {"role", "listItem"}, {"name", "thing 3"}});
    CHECK_MESSAGE(p.node("things", "root/picked")["name"] == "picked 3",
                  p.call("window_test.read", Json{{"window", "things"}}).dump().substr(0, 2000));
}

TEST_CASE("window test: a test file of the project drives a window") {
    Project p;
    p.write("tools/windows/checker.js", kChecker);
    p.write("tests/checker.test.js", R"js(import { test, expect } from "factoria:test";
import { fa } from "factoria";
test("greets", () => {
  fa.call("window_test.open", { window: "checker", answers: { "level.greet": { result: { name: "Ada" } } } });
  const done = fa.call("window_test.press", { window: "checker", role: "button", name: "Greet" });
  expect(done.calls.length).toBe(1);
  const said = fa.call("window_test.read", { window: "checker", role: "text" }).nodes;
  expect(said.some((n) => n.name === "Hello Ada")).toBe(true);
});
)js");
    const TestReport report = p.engine.scripts().run_tests({"tests/checker.test.js"}, "");
    CHECK_MESSAGE(report.passed == 1, report.to_json().dump());
    CHECK_MESSAGE(report.failed == 0, report.to_json().dump());
}

TEST_CASE("window typings: every kind and property of the toolkit's table is there, written from it") {
    const std::string types = window_typings();
    CHECK(types.find("declare module \"factoria:window\"") != std::string::npos);
    for (const char* name : {"interface Window<", "interface Ctx<", "interface Event ", "type Node ="})
        CHECK_MESSAGE(types.find(name) != std::string::npos, name);
    for (const Json& kind : toolui::KindTable::standard().describe()) {
        const std::string name = kind["kind"].get<std::string>();
        const std::size_t at = types.find("    kind: \"" + name + "\";");
        REQUIRE_MESSAGE(at != std::string::npos, name);
        std::string pascal = name;
        pascal[0] = char(std::toupper(static_cast<unsigned char>(pascal[0])));
        const std::size_t props = types.find("interface " + pascal + "Props extends ");
        REQUIRE_MESSAGE(props != std::string::npos, name);
        const std::string body = types.substr(props, at - props);
        const std::size_t from = types.find("interface CommonProps {");
        const std::string common = types.substr(from, types.find("\n  }\n", from) - from);
        for (const Json& prop : kind["props"]) {
            const std::string member = "    " + prop["name"].get<std::string>() + "?: ";
            CHECK_MESSAGE((body.find(member) != std::string::npos || common.find(member) != std::string::npos),
                          name << "." << prop["name"].get<std::string>());
        }
    }
    // A kind the toolkit does not have is written too: nothing here is a list by hand.
    toolui::KindTable made = toolui::KindTable::core();
    toolui::KindSpec gauge = *made.find("spacer");
    gauge.name = "gauge";
    made.add(gauge);
    CHECK(window_typings(made).find("interface GaugeNode {") != std::string::npos);
    CHECK(types.find("GaugeNode") == std::string::npos);
}

TEST_CASE("window typings: the types of an Inspector control and of an action are there too") {
    const std::string types = window_typings();
    for (const char* name : {"interface ControlCtx<", "interface Control<", "interface ActionWhen ",
                             "interface ActionCtx<", "interface Action<", "interface FieldNode "})
        CHECK_MESSAGE(types.find(name) != std::string::npos, name);
    for (const char* member :
         {"component: string;", "mixed: string[];", "schema: ", "set(field: string", "preview(field: string",
          "fileKinds?: ", "playing?: boolean;", "selection: { ids: string[]; paths: string[] };"})
        CHECK_MESSAGE(types.find(member) != std::string::npos, member);
}

TEST_CASE("window typings: a project's types hold them") {
    Project p;
    const std::string types = testing::read_all(p.dir / "types" / "factoria.d.ts");
    CHECK(types.find("declare module \"factoria:window\"") != std::string::npos);
}

namespace {
// As the person, who may write: the result, or what the refusal says.
Json made_by(Project& p, const std::string& name, const Json& args) {
    const CommandResult r = p.engine.commands().call(name, args);
    REQUIRE_MESSAGE(r.ok, name << ": " << r.error.dump());
    return r.result;
}

std::string why_not(Project& p, const std::string& name, const Json& args) {
    const CommandResult r = p.engine.commands().call(name, args);
    REQUIRE_MESSAGE(!r.ok, name << " was not refused: " << r.result.dump());
    return r.error.value("message", std::string()) + " " + r.error.value("hint", std::string());
}
}  // namespace

TEST_CASE("new window, new tool: the files they write run as they are") {
    Project p;
    const Json made = made_by(p, "project.new_window", {{"name", "level_check"}});
    CHECK(made["file"] == "tools/windows/level_check.js");
    CHECK(made["panel"] == "window.level_check");
    const Json opened = p.call("window_test.open", {{"window", "level_check"}});
    CHECK_FALSE(opened.contains("fault"));
    CHECK_FALSE(opened.contains("errors"));
    CHECK(opened["title"] == "Level check");
    REQUIRE(opened["calls"].size() == 1);
    CHECK(opened["calls"][0]["command"] == "scene.list_entities");
    CHECK(opened["calls"][0]["ok"] == true);
    const Json pressed =
        p.call("window_test.press", {{"window", "level_check"}, {"role", "button"}, {"name", "Refresh"}});
    CHECK_FALSE(pressed.contains("errors"));
    CHECK_FALSE(pressed.contains("warnings"));
    CHECK(pressed["calls"].size() == 1);
    p.call("window_test.close", {{"window", "level_check"}});

    // A title with quotes and an accent is a literal of the file, so the Panels menu reads it without running it.
    made_by(p, "project.new_window", {{"name", "quoted"}, {"title", "The \"best\" p\xC3\xA1gina"}});
    CHECK(p.call("window_test.open", {{"window", "quoted"}})["title"] == "The \"best\" p\xC3\xA1gina");

    const Json dry = made_by(p, "project.new_tool", {{"name", "count_coins"}, {"dryRun", true}});
    CHECK(dry["command"] == "project.count_coins");
    CHECK(dry["text"].get<std::string>().find("summary: \"Count coins\"") != std::string::npos);
    CHECK_FALSE(stdfs::exists(p.dir / "tools" / "count_coins.js"));
    made_by(p, "project.new_tool", {{"name", "count_coins"}});
    p.engine.scripts().reload_tools();
    const Json counted = p.call("project.count_coins", Json::object());
    CHECK(counted["total"] == 1);
    CHECK(counted["names"].size() == 1);
}

TEST_CASE("new window, new tool: a name that cannot be is told why, and no file is written over") {
    Project p;
    CHECK(why_not(p, "project.new_window", {{"name", "My Window!"}}).find("Try \"my_window\"") != std::string::npos);
    CHECK(why_not(p, "project.new_window", {{"name", "../out"}}).find("cannot be the name") != std::string::npos);
    CHECK(why_not(p, "project.new_window", {{"name", "nul.check"}}).find("cannot be the name") != std::string::npos);
    CHECK(why_not(p, "project.new_tool", {{"name", "a.b"}}).find("Try \"a_b\"") != std::string::npos);
    CHECK(why_not(p, "project.new_tool", {{"name", "validate"}}).find("project.validate") != std::string::npos);
    p.write("tools/windows/mine.js", "// kept\n");
    CHECK(why_not(p, "project.new_window", {{"name", "mine"}}).find("already there") != std::string::npos);
    CHECK(testing::read_all(p.dir / "tools" / "windows" / "mine.js") == "// kept\n");
}

TEST_CASE("new control, new action: the files and what a name that does not exist is told") {
    Project p;
    const auto text_of = [&](const Json& args) {
        Json dry = args;
        dry["dryRun"] = true;
        return made_by(p, "project.new_control", dry)["text"].get<std::string>();
    };
    CHECK(text_of({{"name", "a"}}).find("for: \"Transform\"") != std::string::npos);
    CHECK(text_of({{"name", "a"}}).find("const ONLY = null;") != std::string::npos);
    const std::string one = text_of({{"name", "a"}, {"for", "Transform.position"}});
    CHECK(one.find("const ONLY = [\"position\"];") != std::string::npos);
    p.write("scripts/enemy.js", "export default class {}\n");
    CHECK(text_of({{"name", "a"}, {"for", "scripts/enemy.js#patrol"}}).find("const ONLY = [\"patrol\"];") !=
          std::string::npos);

    CHECK(why_not(p, "project.new_control", {{"name", "a"}, {"for", "Transfrom"}}).find("Transform") !=
          std::string::npos);
    CHECK(why_not(p, "project.new_control", {{"name", "a"}, {"for", "Transform.positon"}}).find("position") !=
          std::string::npos);
    CHECK(why_not(p, "project.new_control", {{"name", "a"}, {"for", "scripts/nobody.js"}}).find("no script") !=
          std::string::npos);
    CHECK_FALSE(stdfs::exists(p.dir / "tools" / "inspector"));

    const Json control = made_by(p, "project.new_control", {{"name", "surface"}, {"for", "MeshRenderer"}});
    CHECK(control["file"] == "tools/inspector/surface.js");
    CHECK(control["for"] == "MeshRenderer");
    const Json action = made_by(p, "project.new_action", {{"name", "snap_to_units"}});
    CHECK(action["file"] == "tools/actions/snap_to_units.js");
    const std::string written = testing::read_all(p.dir / "tools" / "actions" / "snap_to_units.js");
    CHECK(written.find("title: \"Snap to units\"") != std::string::npos);
    CHECK(written.find("{{") == std::string::npos);
    CHECK(why_not(p, "project.new_action", {{"name", "snap_to_units"}}).find("already there") != std::string::npos);
}

TEST_CASE("window typings: every key the editor reads of an extension's file is typed, and every kind of shape") {
    const std::string types = window_typings();
    const auto block = [&types](const std::string& head) {
        const std::size_t at = types.find(head);
        REQUIRE_MESSAGE(at != std::string::npos, head);
        return types.substr(at, types.find("\n  }\n", at) - at);
    };
    // The keys window_runtime.cpp and project_file_editors.cpp read; any other is warned about or refused.
    const std::vector<std::pair<const char*, std::vector<std::string>>> read{
        {"export interface Window<", {"title", "minSize", "capabilities", "state", "open", "view", "rows", "on"}},
        {"export interface Control<", {"for", "fields", "capabilities", "state", "open", "view", "rows", "on"}},
        {"export interface Action<", {"title", "where", "when", "capabilities", "state", "open", "run", "on"}},
        {"export interface SceneFile<",
         {"title", "for", "always", "brush", "capabilities", "state", "open", "draw", "on"}},
        {"export interface FileEditor<",
         {"title", "kind", "new", "format", "schema", "capabilities", "state", "open", "view", "rows", "on"}},
        {"export interface FileKind ", {"endings", "name", "badge", "icon"}},
        {"export interface SceneCtx<",
         {"entities", "component", "values", "mixed", "ids", "schema", "flat", "playing", "brush", "stroke", "set"}},
        {"export interface EditorCtx<", {"doc", "file", "errors", "edit", "replace"}},
    };
    for (const auto& [head, keys] : read) {
        const std::string body = block(head);
        for (const std::string& key : keys) {
            bool typed = false;
            for (const char* after : {"?: ", ": ", "(", "?("})
                typed = typed || body.find(" " + key + after) != std::string::npos;
            CHECK_MESSAGE(typed, head << " has no " << key);
        }
    }
    const std::size_t shapes = types.find("export type Shape = ");
    REQUIRE(shapes != std::string::npos);
    const std::string body = types.substr(shapes, types.find("export interface SceneEntity", shapes) - shapes);
    for (const char* kind :
         {"line", "polyline", "circle", "disc", "arc", "rect", "box", "sphere", "cone", "text", "icon", "handle"})
        CHECK_MESSAGE(body.find('"' + std::string(kind) + '"') != std::string::npos, kind);
}

TEST_CASE("new scene, new editor: the files and what cannot be is told") {
    Project p;
    const auto text_of = [&](const char* command, Json args) {
        args["dryRun"] = true;
        return made_by(p, command, args)["text"].get<std::string>();
    };
    const std::string drawing = text_of("project.new_scene", {{"name", "reach"}, {"for", "Light"}});
    CHECK(drawing.find("for: \"Light\"") != std::string::npos);
    CHECK(drawing.find("@type {import(\"factoria:window\").SceneFile}") != std::string::npos);
    CHECK(text_of("project.new_scene", {{"name", "a"}}).find("for: \"Transform\"") != std::string::npos);
    const std::string brush = text_of("project.new_scene", {{"name", "rocks"}, {"brush", true}});
    CHECK(brush.find("stroke(ctx, dabs)") != std::string::npos);
    CHECK(brush.find("name: \"rocks\"") != std::string::npos);
    const std::string editor = text_of("project.new_editor", {{"name", "Loot_table"}});
    CHECK(editor.find("endings: [\".loot_table.json\"], name: \"Loot table\"") != std::string::npos);
    CHECK(editor.find("{{") == std::string::npos);
    CHECK_FALSE(stdfs::exists(p.dir / "tools" / "scene"));
    CHECK_FALSE(stdfs::exists(p.dir / "tools" / "editors"));

    CHECK(why_not(p, "project.new_scene", {{"name", "a"}, {"for", "Transform.position"}}).find("not for one field") !=
          std::string::npos);
    CHECK(why_not(p, "project.new_scene", {{"name", "a"}, {"for", "Lihgt"}}).find("Light") != std::string::npos);
    CHECK(why_not(p, "project.new_scene", {{"name", "a"}, {"for", "Light"}, {"brush", true}}).find("brush") !=
          std::string::npos);
    for (const char* ending : {".json", "quest.json", ".Quest.json", "./x"})
        CHECK_MESSAGE(why_not(p, "project.new_editor", {{"name", "a"}, {"ending", ending}}).find("ending") !=
                          std::string::npos,
                      ending);
    const Json made = made_by(p, "project.new_editor", {{"name", "recipe"}, {"ending", ".recipe.json"}});
    CHECK(made["file"] == "tools/editors/recipe.js");
    CHECK(made["ending"] == ".recipe.json");
    CHECK(why_not(p, "project.new_editor", {{"name", "recipe"}}).find("already there") != std::string::npos);
}

namespace {

// The `js` block under a heading of docs/PROJECT_WINDOWS.md, as a person copies it.
std::string example_of_the_docs(const std::string& heading) {
    std::string doc = testing::read_all(stdfs::path(FA_REPO_ROOT) / "docs" / "PROJECT_WINDOWS.md");
    std::erase(doc, '\r');
    const std::size_t at = doc.find("\n" + heading + "\n");
    REQUIRE_MESSAGE(at != std::string::npos, "docs/PROJECT_WINDOWS.md has no heading \"" << heading << "\"");
    const std::size_t open = doc.find("```js\n", at);
    const std::size_t end = doc.find("\n```", open + 6);
    REQUIRE(end != std::string::npos);
    return doc.substr(open + 6, end - open - 5);
}

// The names of the rows a window's list shows.
std::vector<std::string> rows_of(Project& p, const std::string& window) {
    const Json read = p.call("window_test.read", Json{{"window", window}, {"role", "listItem"}});
    std::vector<std::string> names;
    for (const Json& n : read["nodes"]) names.push_back(n.value("name", std::string()));
    return names;
}

std::string spawn(Project& p, const std::string& name, const std::string& tag, double y) {
    const Json transform{{"position", Json::array({1.0, y, 0.0})}};
    const Json entity{{"name", name}, {"tags", Json::array({tag})}, {"components", Json{{"Transform", transform}}}};
    return p.call("scene.spawn", Json{{"entity", entity}})["id"].get<std::string>();
}

Json press(Project& p, const std::string& window, const std::string& name) {
    const Json done = p.call("window_test.press", Json{{"window", window}, {"role", "button"}, {"name", name}});
    CHECK_MESSAGE(!done.contains("fault"), done.dump());
    CHECK_MESSAGE(!done.contains("warnings"), done.dump());
    return done;
}

Json opened_clean(Project& p, const std::string& window) {
    Json open = p.call("window_test.open", Json{{"window", window}});
    CHECK_MESSAGE(!open.contains("fault"), open.dump());
    CHECK_MESSAGE(!open.contains("errors"), open.dump());
    CHECK_MESSAGE(!open.contains("warnings"), open.dump());
    return open;
}

}  // namespace

TEST_CASE("the examples of docs/PROJECT_WINDOWS.md: the level checker finds what is wrong and repairs it") {
    Project p;
    p.write("tools/windows/level_check.js", example_of_the_docs("### A level checker"));
    const std::string sunk = spawn(p, "sunk", "coin", -5.0);
    spawn(p, "fine", "coin", 2.0);
    opened_clean(p, "level_check");
    CHECK(rows_of(p, "level_check") ==
          std::vector<std::string>{"sunk is under the floor", "Nothing has the tag player"});
    CHECK(press(p, "level_check", "Check")["calls"][0]["command"] == "scene.list_entities");
    const Json lifted = press(p, "level_check", "Lift the coins");
    REQUIRE(lifted["calls"].size() == 3);
    CHECK(lifted["calls"][1]["command"] == "scene.set_components");
    CHECK_MESSAGE(lifted["calls"][1]["ok"] == true, lifted.dump());
    CHECK(rows_of(p, "level_check") == std::vector<std::string>{"Nothing has the tag player"});
    const Json now = p.call("scene.list_entities", Json{{"tag", "coin"}});
    for (const Json& e : now["entities"]) CHECK(e["position"][1].get<double>() >= 0.0);
}

TEST_CASE("the examples of docs/PROJECT_WINDOWS.md: a table of 100,000 rows is found in and chosen from") {
    Project p;
    p.write("tools/windows/items.js", example_of_the_docs("### A table of 100,000 rows"));
    opened_clean(p, "items");
    std::vector<std::string> rows = rows_of(p, "items");
    REQUIRE(!rows.empty());
    CHECK(rows.size() < 200);  // the rows in sight, not the 100,000
    CHECK(rows.front() == "item 0 · 0");
    p.call("window_test.type",
           Json{{"window", "items"}, {"role", "textField"}, {"name", "Find"}, {"text", "item 99999"}});
    const std::string price = std::to_string(99999 * 37 % 997);
    rows = rows_of(p, "items");
    REQUIRE(rows == std::vector<std::string>{"item 99999 · " + price});
    CHECK(p.node("items", "root/count")["name"] == "1 of 100000");
    p.call("window_test.press", Json{{"window", "items"}, {"role", "listItem"}, {"name", rows.front()}});
    CHECK(p.node("items", "root/chosen")["name"] == "item 99999 costs " + price);
}

TEST_CASE("the examples of docs/PROJECT_WINDOWS.md: the batch job resizes every coin, a part at a time") {
    Project p;
    p.write("tools/windows/resize.js", example_of_the_docs("### A batch job with progress"));
    for (int i = 0; i < 120; ++i) spawn(p, "coin " + std::to_string(i), "coin", 0.0);
    opened_clean(p, "resize");
    p.call("window_test.set", Json{{"window", "resize"}, {"role", "slider"}, {"name", "Size"}, {"value", 3.0}});
    const Json done = press(p, "resize", "Start");
    REQUIRE(done["calls"].size() == 4);  // the list, then 50, 50 and 20
    CHECK(done["calls"][3]["args"]["entities"].size() == 20);
    CHECK(p.node("resize", "root/said")["name"] == "120 of 120 coins");
    const Json coins = p.call("scene.list_entities", Json{{"tag", "coin"}, {"limit", 1}});
    const Json one = p.call("scene.get_entity", Json{{"id", coins["entities"][0]["id"]}});
    CHECK_MESSAGE(one.dump().find("\"scale\":[3.0,3.0,3.0]") != std::string::npos, one.dump());
}
