// play.to_test (fa/tooling/play_to_test.h): the recorded input read into steps, the JavaScript written for each step, and the command
// on a small fixture project (a menu) with a hand-written session.
#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <sstream>

#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/platform/input.h"
#include "fa/runtime/engine.h"
#include "fa/tooling/play_to_test.h"
#include "fa/tooling/tooling.h"
#include "test_helpers.h"

using namespace fa;
using namespace fa::play_to_test;
using fa::testing::TempDir;
namespace stdfs = std::filesystem;
using PInput = fa::play_to_test::Input;

namespace {

Json frames(std::initializer_list<std::pair<const char*, Json>> list) {
    Json f = Json::object();
    for (const auto& [n, e] : list) f[n] = e;
    return Json::object({{"frames", f}});
}

Json mouse(double x, double y, const char* button = nullptr, bool down = true) {
    Json m = Json::object({{"position", Json::array({x, y})}});
    if (button) m[button] = down;
    return Json::object({{"mouse", m}});
}

bool contains(const std::string& text, const std::string& part) { return text.find(part) != std::string::npos; }

std::string slurp(const stdfs::path& p) {
    std::ifstream in(p, std::ios::binary);
    std::ostringstream ss;
    ss << in.rdbuf();
    return ss.str();
}

}  // namespace

TEST_CASE("play.to_test reader: a mouse press is a click where the pointer was, a release adds nothing") {
    const RecordedInput r = read_recorded_input(frames({{"3", mouse(40, 50)},
                                                        {"4", mouse(40, 50, "left", true)},
                                                        {"5", mouse(40, 50, "left", false)},
                                                        {"9", mouse(70.5, 12, "right", true)},
                                                        {"10", mouse(70.5, 12, "right", false)}}),
                                                {});
    REQUIRE(r.inputs.size() == 2);
    CHECK(r.inputs[0].kind == PInput::Kind::Click);
    CHECK(r.inputs[0].frame == 4);
    CHECK(r.inputs[0].position.x == 40);
    CHECK(r.inputs[0].button == "left");
    CHECK(r.inputs[1].button == "right");
    CHECK(r.inputs[1].position.x == doctest::Approx(70.5));
    CHECK(r.skipped.empty());
}

TEST_CASE("play.to_test reader: a pointer that moves while the button is held is a click at its start, and says so") {
    const RecordedInput r = read_recorded_input(
        frames({{"1", mouse(10, 10, "left", true)}, {"2", mouse(60, 10)}, {"3", mouse(60, 10, "left", false)}}), {});
    REQUIRE(r.inputs.size() == 1);
    CHECK(r.inputs[0].position.x == 10);
    REQUIRE(r.skipped.size() == 1);
    CHECK(contains(r.skipped[0], "drag"));
    CHECK(contains(r.skipped[0], "game.drag"));
}

TEST_CASE("play.to_test reader: keys with their hold, a chord with its modifiers, a modifier alone is left out") {
    const RecordedInput r = read_recorded_input(
        frames({{"2", Json::object({{"keys", Json::object({{"Space", true}})}})},
                {"3", Json::object({{"keys", Json::object({{"Space", false}})}})},
                {"10", Json::object({{"keys", Json::object({{"Z", true}, {"LeftControl", true}})}})},
                {"11", Json::object({{"keys", Json::object({{"Z", false}, {"LeftControl", false}})}})},
                {"20", Json::object({{"keys", Json::object({{"LeftShift", true}})}})},
                {"21", Json::object({{"keys", Json::object({{"LeftShift", false}})}})},
                {"30", Json::object({{"keys", Json::object({{"Enter", true}})}})},
                {"39", Json::object({{"keys", Json::object({{"Enter", false}})}})}}),
        {});
    REQUIRE(r.inputs.size() == 3);
    CHECK(r.inputs[0].name == "Space");
    CHECK(r.inputs[0].hold == 1);
    CHECK(r.inputs[1].name == "Z");  // pressed before its modifier in the object, still a chord
    REQUIRE(r.inputs[1].mods.size() == 1);
    CHECK(r.inputs[1].mods[0] == "Ctrl");
    CHECK(r.inputs[2].name == "Enter");
    CHECK(r.inputs[2].hold == 9);
    REQUIRE(r.skipped.size() == 1);
    CHECK(contains(r.skipped[0], "Shift"));
}

TEST_CASE("play.to_test reader: actions, press lists (an action or a key), touches, Back, and what it cannot replay") {
    const RecordedInput r = read_recorded_input(
        frames({{"1", Json::object({{"actions", Json::object({{"jump", true}})}})},
                {"6", Json::object({{"actions", Json::object({{"jump", false}})}})},
                {"7", Json::object({{"press", Json::array({"fire", "Tab"})}})},
                {"8", Json::object({{"release", Json::array({"fire", "Tab"})}})},
                {"9", Json::object({{"touch", Json::array({Json::object(
                                                  {{"id", 4}, {"position", Json::array({5, 6})}, {"down", true}})})}})},
                {"12", Json::object({{"touch", Json::array({Json::object({{"id", 4}, {"down", false}})})}})},
                {"14", Json::object({{"back", true}})},
                {"15", Json::object({{"gamepad", Json::array({Json::object({{"index", 0}})})}, {"clipboard", "x"}})}}),
        {"jump", "fire"});
    REQUIRE(r.inputs.size() == 5);
    CHECK(r.inputs[0].kind == PInput::Kind::Action);
    CHECK(r.inputs[0].name == "jump");
    CHECK(r.inputs[0].hold == 5);
    CHECK(r.inputs[1].kind == PInput::Kind::Action);  // a press list names an action...
    CHECK(r.inputs[1].name == "fire");
    CHECK(r.inputs[2].kind == PInput::Kind::Key);  // ...or a key
    CHECK(r.inputs[2].name == "Tab");
    CHECK(r.inputs[3].kind == PInput::Kind::Touch);
    CHECK(r.inputs[3].hold == 3);
    CHECK(r.inputs[3].position.y == 6);
    CHECK(r.inputs[4].kind == PInput::Kind::Back);
    REQUIRE(r.skipped.size() == 2);
    CHECK(contains(r.skipped[0], "gamepad"));
    CHECK(contains(r.skipped[1], "clipboard"));
}

TEST_CASE("play.to_test reader: nothing in it is not an error, and a held key at the end is still a step") {
    CHECK(read_recorded_input(Json::object(), {}).inputs.empty());
    CHECK(read_recorded_input(Json::array(), {}).inputs.empty());
    const RecordedInput r =
        read_recorded_input(frames({{"4", Json::object({{"keys", Json::object({{"A", true}})}})}}), {});
    REQUIRE(r.inputs.size() == 1);
    CHECK(r.inputs[0].hold == 1);
}

TEST_CASE("play.to_test ops: the statements of a step, by id or by position, a tap or a hold") {
    PInput click;
    click.kind = PInput::Kind::Click;
    click.position = Vec2(120, 80.5f);
    auto js = [](const std::vector<Op>& ops) {
        std::string out;
        for (const Op& op : ops) out += op_js(op) + "\n";
        return out;
    };
    CHECK(js(ops_for(click, "play")) == "game.click(\"play\");\n");
    CHECK(js(ops_for(click, "")) == "game.click({ x: 120, y: 80.5 });\n");
    click.button = "right";
    CHECK(js(ops_for(click, "a\"b")) == "game.click(\"a\\\"b\", \"right\");\n");
    CHECK(input_label(click, "") == "right click (120, 80.5)");
    CHECK(input_label(click, "play") == "right click \"play\"");

    PInput key;
    key.kind = PInput::Kind::Key;
    key.name = "Z";
    key.mods = {"Ctrl", "Shift"};
    CHECK(js(ops_for(key, "")) == "game.tapKey(\"Ctrl+Shift+Z\");\n");
    CHECK(input_label(key, "") == "key Ctrl+Shift+Z");
    key.mods.clear();
    key.name = "Space";
    key.hold = 12;
    CHECK(js(ops_for(key, "")) == "game.keyDown(\"Space\");\ngame.step(12);\ngame.keyUp(\"Space\");\ngame.step(1);\n");
    CHECK(input_label(key, "") == "key Space held 12 frames");

    PInput action;
    action.kind = PInput::Kind::Action;
    action.name = "jump";
    action.hold = 5;
    CHECK(js(ops_for(action, "")) == "game.press(\"jump\");\ngame.step(5);\ngame.release(\"jump\");\ngame.step(1);\n");

    PInput touch;
    touch.kind = PInput::Kind::Touch;
    touch.position = Vec2(5, 6);
    touch.hold = 3;
    CHECK(js(ops_for(touch, "")) == "game.touch({ x: 5, y: 6 }, 3);\n");
    CHECK(js(ops_for(touch, "go", Vec2(9, 9))) == "game.touch(\"go\", 3);\n");

    PInput back;
    back.kind = PInput::Kind::Back;
    CHECK(js(ops_for(back, "")) == "game.pressBack();\ngame.step(1);\n");
}

TEST_CASE("play.to_test: changed_widgets lists the new and the changed, in the observation's order") {
    const Json before = Json::parse(
        R"([{"id":"a","text":"A","visible":true,"interactable":true},{"id":"b","value":1,"visible":true,"interactable":false}])");
    const Json now = Json::parse(
        R"([{"id":"a","text":"A","visible":true,"interactable":true},{"id":"b","value":2,"visible":true,"interactable":false},{"id":"c","visible":true,"interactable":false}])");
    const Json changed = changed_widgets(before, now);
    REQUIRE(changed.size() == 2);
    CHECK(changed[0]["id"] == "b");
    CHECK(changed[1]["id"] == "c");
    CHECK(changed_widgets(Json(), now).size() == 3);
    CHECK(changed_widgets(now, now).empty());
}

TEST_CASE("play.to_test: rounded keeps whole numbers and cuts the last digits of the others") {
    const Json r = rounded(Json::parse(R"({"a":0.6000000238418579,"b":3,"c":[1.25,"x"]})"));
    CHECK(r["a"] == 0.6);
    CHECK(r["b"] == 3);
    CHECK(r["c"][0] == 1.25);
    CHECK(r["c"][1] == "x");
}

namespace {

Step observed_step(const std::string& label, std::vector<Op> ops, const char* widgets) {
    Step s;
    s.label = label;
    s.ops = std::move(ops);
    s.seen = Json::parse(std::string(R"({"scene":"scenes/main.scene.json","widgets":)") + widgets +
                         R"(,"state":{},"errors":0})");
    return s;
}

}  // namespace

TEST_CASE(
    "play.to_test emit: step 0 lists every widget, later steps the ones that changed, each step settles and asserts") {
    TestSpec spec;
    spec.name = "menu";
    spec.source = "the play session 20260101-000000";
    spec.scene = "scenes/main.scene.json";
    spec.steps.push_back(observed_step(
        "load", {},
        R"([{"id":"play","text":"Play","visible":true,"interactable":true},{"id":"title","text":"Menu","visible":true,"interactable":false}])"));
    PInput click;
    click.kind = PInput::Kind::Click;
    spec.steps.push_back(observed_step(
        input_label(click, "play"), ops_for(click, "play"),
        R"([{"id":"play","text":"Play","visible":true,"interactable":true},{"id":"title","text":"Level 1","visible":true,"interactable":false}])"));
    const std::string js = emit_play_test(spec);
    CAPTURE(js);
    CHECK(js.rfind("// Written by play.to_test from the play session 20260101-000000.", 0) == 0);
    CHECK(contains(js, "import { test, game } from \"factoria:test\";"));
    CHECK(contains(js, "test(\"menu\", () => {"));
    CHECK(contains(js, "  game.load(\"scenes/main.scene.json\");\n  game.settle({ timeoutMs: 5000 });\n"));
    CHECK(contains(js, "\"0: load\""));
    CHECK(contains(
        js, "// 1: click \"play\"\n  game.click(\"play\");\n  game.settle({ timeoutMs: 5000 });\n  game.expectSeen({"));
    CHECK(contains(js, "\"1: click \\\"play\\\"\""));
    const std::size_t first = js.find("\"0: load\"");
    const std::string head = js.substr(0, first), tail = js.substr(first);
    CHECK(contains(head, "{\"id\":\"play\",\"text\":\"Play\",\"visible\":true,\"interactable\":true}"));
    CHECK(contains(head, "{\"id\":\"title\",\"text\":\"Menu\""));
    // The second step lists only what changed: the title, not the button.
    CHECK(contains(tail, "{\"id\":\"title\",\"text\":\"Level 1\""));
    CHECK_FALSE(contains(tail, "{\"id\":\"play\""));
    CHECK(contains(js, "errors: 0,"));
    CHECK_FALSE(contains(js, "INCOMPLETE"));
    CHECK_FALSE(contains(js, "state:"));  // no keys asked for
}

TEST_CASE("play.to_test emit: an incomplete step is kept, says why, and asks for what cannot be seen") {
    TestSpec spec;
    spec.name = "t";
    spec.scene = "scenes/main.scene.json";
    spec.keys = {"score", "nope"};
    Step s = observed_step("load", {}, "[]");
    s.seen["state"]["score"] = 3;
    s.missingKeys = {"nope"};
    s.uiIncomplete = true;
    s.incomplete = "game.state has no key 'nope'; ui.state could not list every widget";
    spec.steps.push_back(s);
    const std::string js = emit_play_test(spec);
    CAPTURE(js);
    CHECK(contains(js, "game.settle({ timeoutMs: 5000, keys: [\"score\",\"nope\"] });"));
    CHECK(contains(js, "// INCOMPLETE: game.state has no key 'nope'"));
    // The step is an explicit throw that names it, says what was missing and how to write the test again: no expectSeen that
    // would fail with a misleading "expected X, seen Y".
    CHECK(contains(js, "  throw new Error(\"play.to_test: step '0: load (incomplete)' was recorded incomplete"));
    CHECK(contains(js, "What could not be observed: game.state has no key 'nope'"));
    CHECK(contains(js, "write the test again with play.to_test and overwrite"));
    CHECK(contains(js, "never a pass"));
    CHECK_FALSE(contains(js, "expectSeen({"));
    CHECK_FALSE(contains(js, "null"));
}

TEST_CASE("play.to_test emit: a line break in a label, a source or a reason never leaves its // comment") {
    TestSpec spec;
    spec.name = "t";
    spec.source = "the input file a\nthrow new Error('source');";
    spec.scene = "scenes/main.scene.json";
    Step s = observed_step("load", {}, "[]");
    s.incomplete = "game.state has no key 'a\r\nthrow new Error(\"x\")\xE2\x80\xA8"
                   "evil();\xE2\x80\xA9"
                   "more'";
    spec.steps.push_back(s);
    PInput click;
    click.kind = PInput::Kind::Click;
    Step second = observed_step(input_label(click, "id\nthrow new Error('label');"), ops_for(click, "play"), "[]");
    spec.steps.push_back(second);
    const std::string js = emit_play_test(spec);
    CAPTURE(js);
    std::size_t from = 0;
    while (
        from <
        js.size()) {  // every line that mentions the injected text is a comment, a throw play.to_test wrote or a string
        std::size_t end = js.find('\n', from);
        if (end == std::string::npos) end = js.size();
        const std::string line = js.substr(from, end - from);
        CHECK_FALSE(line.rfind("throw new Error('", 0) == 0);
        CHECK_FALSE(line.rfind("evil", 0) == 0);
        CHECK_FALSE(line.rfind("more", 0) == 0);
        CHECK_FALSE(line.find("\xE2\x80\xA8") != std::string::npos);
        CHECK_FALSE(line.find("\xE2\x80\xA9") != std::string::npos);
        from = end + 1;
    }
    CHECK(contains(js, "// INCOMPLETE: game.state has no key 'a  throw new Error(\"x\") evil(); more'"));
    CHECK(contains(js, "// Written by play.to_test from the input file a throw new Error('source');."));
}

TEST_CASE("play.to_test ops: a click by position runs exactly the position the test writes") {
    PInput click;
    click.kind = PInput::Kind::Click;
    click.position = Vec2(10.123456f, 20.9996f);
    const std::vector<Op> ops = ops_for(click, "");
    REQUIRE(ops.size() == 1);
    CHECK(op_js(ops[0]) == "game.click({ x: 10.123, y: 21 });");
    CHECK(ops[0].position.x == doctest::Approx(10.123f).epsilon(1e-6));
    CHECK(ops[0].position.y == doctest::Approx(21.0f).epsilon(1e-6));
}

TEST_CASE("play.to_test emit: the errors the game logged while it was replayed are expected by the test") {
    TestSpec spec;
    spec.name = "t";
    spec.scene = "scenes/main.scene.json";
    spec.expectedErrors = {"boom in start"};
    spec.steps.push_back(observed_step("load", {}, "[]"));
    const std::string js = emit_play_test(spec);
    CAPTURE(js);
    CHECK(contains(js, "  game.expectErrors(\"boom in start\");\n  game.load("));
}

// ------------------------------------------------------------------------------------------------ the command

namespace {

const char* kProject = R"({
  "format": "factoria.project/1",
  "name": "To Test",
  "id": "com.example.totest",
  "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" },
  "input": { "actions": { "jump": ["Space"] } }
})";

const char* kMenu = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "cam", "components": { "Camera": {} } },
    { "id": "menu",
      "components": { "Transform": { "position": [160, 20] },
                      "Panel": { "size": [240, 140], "pivot": [0.5, 1], "layout": "column", "spacing": 8, "padding": [8, 8, 8, 8] } },
      "children": [
        { "id": "play", "components": { "Button": { "text": "Play", "size": [200, 30] } } },
        { "id": "options", "components": { "Button": { "text": "Options", "size": [200, 30] } } }
      ] }
  ]
})";

struct MenuProject {
    TempDir dir;
    CommandRegistry reg;
    MenuProject() {
        write("factoria.json", kProject);
        write("scenes/main.scene.json", kMenu);
        register_tooling_commands(reg, dir.str());
    }
    void write(const char* rel, const std::string& text) const {
        REQUIRE(fs::write_text((dir.path / rel).generic_string(), text).ok());
    }
    // A session with the given input frames, as the editor writes it (session.json names the scene and the input file).
    void session(const char* name, const Json& input) const {
        write((std::string(".factoria/sessions/") + name + "/session.json").c_str(),
              R"({"scene":"scenes/main.scene.json","inputFile":"input.json","inputFrames":10})");
        write((std::string(".factoria/sessions/") + name + "/input.json").c_str(), input.dump());
    }
    // The centre of a widget of the menu, and a point where there is none.
    Vec2 centre_of(const char* id) {
        Engine engine;
        EngineConfig cfg;
        cfg.projectDir = dir.str();
        cfg.headless = true;
        cfg.graphics = false;
        cfg.audioDevice = false;
        cfg.memoryStorage = true;
        cfg.platformBackend = "fake";
        std::string err;
        REQUIRE_MESSAGE(engine.init(cfg, nullptr, &err), err);
        engine.step(2);
        CommandResult ui = engine.commands().call("ui.state", Json::object());
        REQUIRE(ui.ok);
        for (const Json& w : ui.result["widgets"])
            if (w["id"] == id)
                return Vec2(w["rect"][0].get<float>() + w["rect"][2].get<float>() / 2,
                            w["rect"][1].get<float>() + w["rect"][3].get<float>() / 2);
        FAIL("the menu has no widget " << id);
        return {};
    }
    CommandResult to_test(Json args) { return reg.call("play.to_test", args); }
    std::string code(const CommandResult& r) const { return r.error.value("code", std::string()); }
    std::string message(const CommandResult& r) const { return r.error.value("message", std::string()); }
};

}  // namespace

TEST_CASE("play.to_test: exactly one of session and input, judged before anything is read") {
    MenuProject p;
    CommandResult r = p.to_test(Json::object());
    REQUIRE_FALSE(r.ok);
    CHECK(p.code(r) == "invalid_argument");
    CHECK(contains(p.message(r), "/session"));
    CHECK(contains(p.message(r), "exactly one"));
    CHECK_FALSE(r.error.value("hint", std::string()).empty());
    r = p.to_test(Json::object({{"session", "x"}, {"input", "y.json"}}));
    REQUIRE_FALSE(r.ok);
    CHECK(contains(p.message(r), "/input"));
    CHECK(contains(p.message(r), "both"));
}

TEST_CASE("play.to_test: an unknown session suggests the sessions there are") {
    MenuProject p;
    p.session("20260101-120000", frames({{"1", mouse(1, 1, "left", true)}}));
    CommandResult r = p.to_test(Json::object({{"session", "20260101-12000"}}));
    REQUIRE_FALSE(r.ok);
    CHECK(contains(p.message(r), "/session"));
    CHECK(contains(p.message(r), "20260101-120000"));
    CHECK(contains(p.message(r), "Did you mean"));
    r = p.to_test(Json::object({{"session", "../x"}}));
    REQUIRE_FALSE(r.ok);
    CHECK(contains(p.message(r), "not a session name"));
}

TEST_CASE("play.to_test: out stays in the project, ends in .test.js and never replaces a file without overwrite") {
    MenuProject p;
    p.session("s1", frames({{"1", mouse(1, 1, "left", true)}}));
    for (const char* out : {".git/x.test.js", ".factoria/state/x.test.js", "../x.test.js"}) {
        CAPTURE(out);
        CommandResult r = p.to_test(Json::object({{"session", "s1"}, {"out", out}}));
        REQUIRE_FALSE(r.ok);
        CHECK_FALSE(r.error.value("hint", std::string()).empty());
    }
    CommandResult r = p.to_test(Json::object({{"session", "s1"}, {"out", "tests/menu.js"}}));
    REQUIRE_FALSE(r.ok);
    CHECK(contains(p.message(r), "/out"));
    CHECK(contains(p.message(r), ".test.js"));
    p.write("tests/s1.test.js", "// mine\n");
    r = p.to_test(Json::object({{"session", "s1"}}));
    REQUIRE_FALSE(r.ok);
    CHECK(contains(p.message(r), "/out"));
    CHECK(contains(p.message(r), "already exists"));
    CHECK(contains(r.error.value("hint", std::string()), "overwrite"));
    CHECK(slurp(p.dir.path / "tests/s1.test.js") == "// mine\n");
    CHECK_FALSE(stdfs::exists(p.dir.path / "tests/s1.test.js.tmp"));
}

TEST_CASE("play.to_test: a recording with nothing to replay, or too much, is refused with how to fix it") {
    MenuProject p;
    p.session("empty", frames({{"1", mouse(5, 5)}}));  // the pointer only moved
    CommandResult r = p.to_test(Json::object({{"session", "empty"}}));
    REQUIRE_FALSE(r.ok);
    CHECK(contains(p.message(r), "no click"));
    CHECK_FALSE(stdfs::exists(p.dir.path / "tests/empty.test.js"));
    Json many = Json::object();
    for (int i = 0; i < kMaxSteps + 1; ++i) many[std::to_string(i * 4 + 1)] = Json::object({{"back", true}});
    p.session("long", Json::object({{"frames", many}}));
    r = p.to_test(Json::object({{"session", "long"}}));
    REQUIRE_FALSE(r.ok);
    CHECK(contains(p.message(r), "at most 200 steps"));
    CHECK_FALSE(stdfs::exists(p.dir.path / "tests/long.test.js"));
}

TEST_CASE("play.to_test: a click on a button is game.click by id, a click on nothing is by position, keys and actions "
          "keep their hold") {
    MenuProject p;
    const Vec2 play = p.centre_of("play");
    p.session("menu", frames({{"2", mouse(play.x + 3, play.y - 2, "left", true)},
                              {"3", mouse(play.x + 3, play.y - 2, "left", false)},
                              {"6", mouse(1, 1, "left", true)},
                              {"7", mouse(1, 1, "left", false)},
                              {"10", Json::object({{"keys", Json::object({{"Space", true}})}})},
                              {"11", Json::object({{"keys", Json::object({{"Space", false}})}})},
                              {"14", Json::object({{"actions", Json::object({{"jump", true}})}})},
                              {"22", Json::object({{"actions", Json::object({{"jump", false}})}})}}));
    CommandResult r = p.to_test(Json::object({{"session", "menu"}}));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["path"] == "tests/menu.test.js");
    CHECK(r.result["steps"] == 4);
    CHECK(r.result["byId"] == 1);
    CHECK(r.result["byPosition"] == 1);
    CHECK(r.result["incomplete"] == 0);
    CHECK(r.result["nextSteps"].is_array());
    CHECK_FALSE(r.result["nextSteps"].empty());
    const std::string js = slurp(p.dir.path / "tests/menu.test.js");
    CAPTURE(js);
    CHECK(contains(js, "test(\"menu\", () => {"));
    CHECK(contains(js, "game.load(\"scenes/main.scene.json\");"));
    CHECK(contains(js, "// 1: click \"play\"\n  game.click(\"play\");\n"));
    CHECK(contains(js, "// 2: click (1, 1)\n  game.click({ x: 1, y: 1 });\n"));
    CHECK(contains(js, "// 3: key Space\n  game.tapKey(\"Space\");\n"));
    CHECK(contains(
        js,
        "// 4: action \"jump\" held 8 frames\n  game.press(\"jump\");\n  game.step(8);\n  game.release(\"jump\");\n"));
    CHECK(contains(js, "{\"id\":\"play\",\"text\":\"Play\",\"visible\":true,\"interactable\":true}"));
    CHECK(contains(js, "{\"id\":\"options\",\"text\":\"Options\""));
    CHECK(contains(js, "\"4: action \\\"jump\\\" held 8 frames\""));
    CHECK_FALSE(contains(js, "INCOMPLETE"));
    // Nothing on screen changed after the first step, so the later steps list no widget (and the scene and error count only).
    const std::size_t step1 = js.find("// 1: click");
    CHECK_FALSE(contains(js.substr(step1), "{\"id\":\"options\""));
    // A second run does not replace the file, with overwrite it does, and the same game writes the same file.
    CHECK_FALSE(p.to_test(Json::object({{"session", "menu"}})).ok);
    CommandResult again = p.to_test(Json::object({{"session", "menu"}, {"overwrite", true}}));
    REQUIRE_MESSAGE(again.ok, again.error.dump());
    CHECK(slurp(p.dir.path / "tests/menu.test.js") == js);
}

TEST_CASE("play.to_test: a key game.state does not have is an incomplete step that stays in the test, counted") {
    MenuProject p;
    p.session("m", frames({{"2", Json::object({{"keys", Json::object({{"Space", true}})}})},
                           {"3", Json::object({{"keys", Json::object({{"Space", false}})}})}}));
    CommandResult r = p.to_test(
        Json::object({{"session", "m"}, {"keys", Json::array({"noSuchKey"})}, {"out", "tests/sub/m.test.js"}}));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["path"] == "tests/sub/m.test.js");
    CHECK(r.result["steps"] == 0);  // the run stopped at the load: the key was never played
    CHECK(r.result["recordedInputs"] == 1);
    CHECK(r.result["stoppedAt"] == 0);
    CHECK(r.result["incomplete"] == 1);  // the load is never dropped and never passes
    const std::string js = slurp(p.dir.path / "tests/sub/m.test.js");
    CAPTURE(js);
    CHECK(contains(js, "// INCOMPLETE: game.state has no key 'noSuchKey'"));
    CHECK(contains(js, "throw new Error(\"play.to_test: step '0: load (incomplete)' was recorded incomplete"));
    CHECK_FALSE(contains(js, "1: key Space"));
    CHECK_FALSE(contains(js, "game.expectSeen({"));
    CHECK(contains(js, "keys: [\"noSuchKey\"]"));
    bool named = false;
    for (const Json& n : r.result["nextSteps"])
        named = named || contains(n.get<std::string>(), "could not be observed completely");
    CHECK(named);
    bool stopped = false;
    for (const Json& n : r.result["nextSteps"])
        stopped = stopped || contains(n.get<std::string>(), "run stopped at step 0 of 1 recorded inputs");
    CHECK(stopped);
}

TEST_CASE("play.to_test: a click on a slider is by id near its centre and by position away from it") {
    MenuProject p;
    p.write("scenes/main.scene.json", R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "cam", "components": { "Camera": {} } },
    { "id": "volume", "components": { "Transform": { "position": [60, 40] }, "Slider": { "size": [200, 20], "value": 0.5 } } }
  ]
})");
    const Vec2 c = p.centre_of("volume");
    p.session("sl", frames({{"2", mouse(c.x + 4, c.y, "left", true)},
                            {"3", mouse(c.x + 4, c.y, "left", false)},
                            {"6", mouse(c.x + 70, c.y, "left", true)},
                            {"7", mouse(c.x + 70, c.y, "left", false)}}));
    CommandResult r = p.to_test(Json::object({{"session", "sl"}}));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["byId"] == 1);
    CHECK(r.result["byPosition"] == 1);
    const std::string js = slurp(p.dir.path / "tests/sl.test.js");
    CAPTURE(js);
    CHECK(contains(js, "game.click(\"volume\");"));
    CHECK(contains(js, "game.click({ x: "));
}

TEST_CASE("play.to_test emit: U+2028 in a value the test writes is escaped, not a raw line separator") {
    TestSpec spec;
    spec.name = "t";
    spec.scene = "scenes/main.scene.json";
    spec.steps.push_back(observed_step(
        "load", {}, "[{\"id\":\"a\",\"text\":\"x\\u2028y\\u2029z\",\"visible\":true,\"interactable\":false}]"));
    const std::string js = emit_play_test(spec);
    CAPTURE(js);
    CHECK(contains(js, "x\\u2028y\\u2029z"));
    CHECK_FALSE(contains(js, "\xE2\x80\xA8"));
    CHECK_FALSE(contains(js, "\xE2\x80\xA9"));
}

TEST_CASE("play.to_test: an incomplete step in the middle stops the run there; the inputs after it are left out") {
    MenuProject p;
    p.write("scenes/main.scene.json", R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "cam", "components": { "Camera": {}, "Script": { "path": "scripts/busy.js" } } },
    { "id": "play", "components": { "Button": { "text": "Play", "size": [100, 30] } } }
  ]
})");
    p.write("scripts/busy.js",
            "import { Behaviour, ui, world } from \"factoria\";\nexport default class Busy extends Behaviour {\n"
            "  onStart() { this.n = 0; this.go = false; ui.on(\"click\", \"play\", () => { this.go = true; }); }\n"
            "  onUpdate() { if (this.go) world.find(\"play\").get(\"Button\").text = \"n\" + (this.n++); }\n}\n");
    const Vec2 c = p.centre_of("play");
    p.session("mid", frames({{"2", mouse(c.x, c.y, "left", true)},
                             {"3", mouse(c.x, c.y, "left", false)},
                             {"8", Json::object({{"back", true}})},
                             {"12", Json::object({{"back", true}})}}));
    CommandResult r = p.to_test(Json::object({{"session", "mid"}}));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["recordedInputs"] == 3);
    CHECK(r.result["stoppedAt"] == 1);
    CHECK(r.result["steps"] == 1);
    CHECK(r.result["incomplete"] == 1);
    const std::string js = slurp(p.dir.path / "tests/mid.test.js");
    CAPTURE(js);
    CHECK(contains(js, "// 1: click \"play\" (incomplete)"));
    CHECK_FALSE(contains(js, "// 2:"));
    CHECK_FALSE(contains(js, "pressBack"));
}

TEST_CASE(
    "play.to_test: an error message cut at 160 bytes is cut between characters, and more than 8 errors are said") {
    MenuProject p;
    p.write("scenes/main.scene.json", R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "cam", "components": { "Camera": {}, "Script": { "path": "scripts/many.js" } } }
  ]
})");
    std::string accents;
    for (int i = 0; i < 90; ++i)
        accents +=
            "\xC3\xA9";  // 180 bytes; the number before them has 1 or 2 digits, so the cut at 160 splits a pair for one of them
    p.write("scripts/many.js",
            "import { Behaviour } from \"factoria\";\nexport default class Many extends Behaviour {\n"
            "  onStart() { this.n = 0; }\n  onUpdate() { if (this.n < 12) throw new Error((this.n++) + \"" +
                accents + "\"); }\n}\n");
    p.session("many", frames({{"2", Json::object({{"back", true}})}}));
    CommandResult r = p.to_test(Json::object({{"session", "many"}}));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    const std::string js = slurp(p.dir.path / "tests/many.test.js");
    CAPTURE(js);
    CHECK_FALSE(contains(js, "\xEF\xBF\xBD"));  // no replacement character: the text is a part of the real message
    CHECK(contains(js, "game.expectErrors("));
    bool capped = false;
    for (const Json& n : r.result["nextSteps"])
        capped = capped || contains(n.get<std::string>(), "more than 8 different errors");
    CHECK(capped);
}

TEST_CASE("play.to_test: errors the game logs while it is replayed become game.expectErrors, and nextSteps say so") {
    MenuProject p;
    p.write("scenes/main.scene.json", R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "cam", "components": { "Camera": {}, "Script": { "path": "scripts/boom.js" } } },
    { "id": "play", "components": { "Button": { "text": "Play", "size": [100, 30] } } }
  ]
})");
    p.write("scripts/boom.js",
            "import { Behaviour } from \"factoria\";\nexport default class Boom extends Behaviour {\n"
            "  onStart() { throw new Error(\"boom in start\"); }\n}\n");
    p.session("err", frames({{"2", Json::object({{"back", true}})}}));
    CommandResult r = p.to_test(Json::object({{"session", "err"}}));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    const std::string js = slurp(p.dir.path / "tests/err.test.js");
    CAPTURE(js);
    CHECK(contains(js, "game.expectErrors(\""));
    CHECK(contains(js, "boom in start"));
    bool said = false;
    for (const Json& n : r.result["nextSteps"]) said = said || contains(n.get<std::string>(), "game.expectErrors");
    CHECK(said);
}

TEST_CASE("play.to_test: an input file of the project works like a session, in the main scene") {
    MenuProject p;
    const Vec2 options = p.centre_of("options");
    p.write("replays/bug.json", frames({{"4", mouse(options.x, options.y, "left", true)},
                                        {"5", mouse(options.x, options.y, "left", false)}})
                                    .dump());
    CommandResult r = p.to_test(Json::object({{"input", "replays/bug.json"}}));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["path"] == "tests/bug.test.js");
    CHECK(r.result["byId"] == 1);
    CHECK(contains(slurp(p.dir.path / "tests/bug.test.js"), "game.click(\"options\");"));
    r = p.to_test(Json::object({{"input", "replays/missing.json"}}));
    REQUIRE_FALSE(r.ok);
    CHECK(contains(p.message(r), "/input"));
    r = p.to_test(Json::object({{"input", "../outside.json"}}));
    REQUIRE_FALSE(r.ok);
}

TEST_CASE("play.to_test: it is registered with its paths marked and the capability of writing one project file") {
    MenuProject p;
    const CommandInfo* info = p.reg.info("play.to_test");
    REQUIRE(info != nullptr);
    CHECK(info->capabilitiesDeclared);
    CHECK_FALSE(info->readOnly);
    CHECK(info->capabilities == capability_sets::writes_project());
    CHECK(info->inputSchema["properties"]["out"]["x-fa-path"] == "write");
    CHECK(info->inputSchema["properties"]["input"]["x-fa-path"] == "read");
    CHECK_FALSE(info->description.empty());
    for (auto it = info->inputSchema["properties"].begin(); it != info->inputSchema["properties"].end(); ++it)
        CHECK_FALSE(it.value().value("description", std::string()).empty());
    CommandCapabilityScope readOnly(capability_sets::mcp_read_only());
    CommandResult r = p.to_test(Json::object({{"session", "x"}}));
    REQUIRE_FALSE(r.ok);
    CHECK(p.code(r) == "capability_denied");
}
