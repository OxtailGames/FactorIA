// M80.3: display screens in the engine (docs/rendering/RENDERING_SCREENS.md): the project key (parse, round trip, schema, teaching errors),
// window.screen, what the renderer is told (and that a screenshot at a scale is drawn without it) and render.supports.
#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <string>

#include "fa/core/fs.h"
#include "fa/render/renderer.h"
#include "fa/render/screen.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/project.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kScene = R"({ "format": "factoria.scene/1", "entities": [
  { "id": "cam", "components": { "Camera": {} } },
  { "id": "a", "components": { "Transform": { "position": [-40, 10] },
    "Sprite": { "size": [60, 40], "color": "#d04020" } } } ] })";

struct TempProject {
    stdfs::path dir;
    explicit TempProject(const std::string& name, const std::string& renderBlock = "") {
        dir = fs::make_temp_dir("fa_screen_test_" + name).value();
        stdfs::create_directories(dir / "scenes");
        std::ofstream(dir / "factoria.json", std::ios::binary)
            << R"({ "format": "factoria.project/1", "name": "Screen Test", "id": "com.example.screen",
  "mainScene": "scenes/main.scene.json", "display": { "width": 320, "height": 180, "scaleMode": "fit" })"
            << renderBlock << "\n}";
        std::ofstream(dir / "scenes" / "main.scene.json", std::ios::binary) << kScene;
    }
    ~TempProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    std::string path() const { return dir.generic_string(); }
};

EngineConfig cfg(const TempProject& p) {
    EngineConfig c;
    c.projectDir = p.path();
    c.headless = true;
    c.hotReload = false;
    return c;
}

Json eval(Engine& e, const std::string& code) {
    auto r = e.commands().call("script.eval", Json::object({{"code", code}}));
    INFO(code << " -> " << r.error.dump());
    REQUIRE(r.ok);
    return r.result["value"];
}

}  // namespace

TEST_CASE("project: render.screen loads, round-trips and is off by default") {
    TempProject plain("plain");
    auto s = load_project(plain.path());
    REQUIRE(s.ok());
    CHECK(s->screen == render::ScreenSettings{});
    CHECK_FALSE(s->to_json().contains("render"));  // nothing written for the default

    TempProject set("set", R"(, "render": { "screen": { "mode": "crt", "crt": { "scanlines": 0.8, "mask": "slot",
        "curvature": 0.25, "persistence": 0.4 }, "lcd": { "tint": [0.6, 0.8, 0.5] }, "composite": { "standard": "pal" } } })");
    auto t = load_project(set.path());
    REQUIRE_MESSAGE(t.ok(), t.error().message);
    CHECK(t->screen.mode == render::ScreenMode::Crt);
    CHECK(t->screen.crt.scanlines == doctest::Approx(0.8f));
    CHECK(t->screen.crt.mask == render::CrtMask::Slot);
    CHECK(t->screen.crt.persistence == doctest::Approx(0.4f));
    CHECK(t->screen.crt.bloom == doctest::Approx(0.15f));  // not named: the default
    CHECK(t->screen.lcd.tint[1] == doctest::Approx(0.8f));
    CHECK(t->screen.composite.standard == render::CompositeStandard::Pal);
    auto j = t->to_json();
    CHECK(j["render"]["screen"]["mode"] == "crt");
    CHECK(j["render"]["screen"]["crt"]["mask"] == "slot");

    // Written and read again: the same settings.
    const stdfs::path again = set.dir / "again";
    stdfs::create_directories(again / "scenes");
    std::ofstream(again / "factoria.json", std::ios::binary) << j.dump(2);
    std::ofstream(again / "scenes" / "main.scene.json", std::ios::binary) << kScene;
    auto u = load_project(again.generic_string());
    REQUIRE_MESSAGE(u.ok(), u.error().message);
    CHECK(u->screen == t->screen);
}

TEST_CASE("project: render.screen.text loads, round-trips and teaches with the JSON pointer") {
    TempProject set("text",
                    R"(, "render": { "screen": { "mode": "text", "text": { "font": "builtin:pixel", "cellWidth": 6,
        "cellHeight": 10, "charset": " .oO@", "edges": true, "colors": "mono", "foreground": [0.2, 1, 0.3],
        "palette": "pc16", "background": "cell" } } })");
    auto t = load_project(set.path());
    REQUIRE_MESSAGE(t.ok(), t.error().message);
    CHECK(t->screen.mode == render::ScreenMode::Text);
    CHECK(t->screen.text.cellWidth == 6);
    CHECK(t->screen.text.cellHeight == 10);
    CHECK(t->screen.text.charset == " .oO@");
    CHECK(t->screen.text.edges);
    CHECK(t->screen.text.colors == render::TextColors::Mono);
    CHECK(t->screen.text.foreground[1] == doctest::Approx(1.0f));
    CHECK(t->screen.text.palette == "pc16");
    CHECK(t->screen.text.background == render::TextBackground::Cell);
    auto j = t->to_json();
    CHECK(j["render"]["screen"]["mode"] == "text");
    CHECK(j["render"]["screen"]["text"]["colors"] == "mono");
    const stdfs::path again = set.dir / "again";
    stdfs::create_directories(again / "scenes");
    std::ofstream(again / "factoria.json", std::ios::binary) << j.dump(2);
    std::ofstream(again / "scenes" / "main.scene.json", std::ios::binary) << kScene;
    auto u = load_project(again.generic_string());
    REQUIRE_MESSAGE(u.ok(), u.error().message);
    CHECK(u->screen == t->screen);

    auto load = [](const char* name, const std::string& block) {
        TempProject p(name, block);
        auto s = load_project(p.path());
        REQUIRE_FALSE(s.ok());
        return s.error().message + " " + s.error().hint;
    };
    std::string text = load("mode", R"(, "render": { "screen": { "mode": "txt" } })");
    CHECK(text.find("/render/screen/mode") != std::string::npos);
    CHECK(text.find("text") != std::string::npos);
    text = load("colors", R"(, "render": { "screen": { "text": { "colors": "monoo" } } })");
    CHECK(text.find("/render/screen/text/colors") != std::string::npos);
    CHECK(text.find("mono") != std::string::npos);
    text = load("cell", R"(, "render": { "screen": { "text": { "cellWidth": 2 } } })");
    CHECK(text.find("/render/screen/text/cellWidth") != std::string::npos);
    text = load("charset", R"(, "render": { "screen": { "text": { "charset": "" } } })");
    CHECK(text.find("/render/screen/text/charset") != std::string::npos);
    text = load("key", R"(, "render": { "screen": { "text": { "charsett": "ab" } } })");
    CHECK(text.find("/render/screen/text/charsett") != std::string::npos);
    CHECK(text.find("charset") != std::string::npos);
    text = load("fg", R"(, "render": { "screen": { "text": { "foreground": [1, 2, 0] } } })");
    CHECK(text.find("/render/screen/text/foreground") != std::string::npos);
}

TEST_CASE("project: a wrong render.screen teaches with the JSON pointer, the valid values and a did you mean") {
    auto load = [](const char* name, const std::string& block) {
        TempProject p(name, block);
        auto s = load_project(p.path());
        REQUIRE_FALSE(s.ok());
        return s.error().message + " " + s.error().hint;
    };
    std::string text = load("mode", R"(, "render": { "screen": { "mode": "crtt" } })");
    CHECK(text.find("/render/screen/mode") != std::string::npos);
    CHECK(text.find("crt") != std::string::npos);
    text = load("mask", R"(, "render": { "screen": { "crt": { "mask": "slott" } } })");
    CHECK(text.find("/render/screen/crt/mask") != std::string::npos);
    CHECK(text.find("slot") != std::string::npos);
    text = load("range", R"(, "render": { "screen": { "crt": { "scanlines": 3 } } })");
    CHECK(text.find("/render/screen/crt/scanlines") != std::string::npos);
    text = load("key", R"(, "render": { "screen": { "vhs": { "wobbel": 0.5 } } })");
    CHECK(text.find("/render/screen/vhs/wobbel") != std::string::npos);
    CHECK(text.find("wobble") != std::string::npos);
    text = load("obj", R"(, "render": { "screen": "crt" })");
    CHECK(text.find("/render/screen") != std::string::npos);
}

TEST_CASE("project: the schema describes render.screen with its enums and ranges") {
    const Json schema = project_json_schema();
    const Json& sc = schema["properties"]["render"]["properties"]["screen"];
    REQUIRE(sc.is_object());
    CHECK(sc["properties"]["mode"]["enum"].size() == 6);
    const Json& tx = sc["properties"]["text"];
    REQUIRE(tx.is_object());
    CHECK(tx["properties"]["colors"]["enum"].size() == 3);
    CHECK(tx["properties"]["background"]["enum"].size() == 2);
    CHECK(tx["properties"]["cellWidth"]["maximum"] == 64);
    CHECK(tx["additionalProperties"] == false);
    for (const char* key :
         {"font", "cellWidth", "cellHeight", "charset", "edges", "colors", "foreground", "palette", "background"})
        CHECK_MESSAGE(tx["properties"][key].contains("description"), key);
    CHECK(sc["properties"]["crt"]["properties"]["mask"]["enum"].size() == 4);
    CHECK(sc["properties"]["composite"]["properties"]["standard"]["enum"].size() == 2);
    CHECK(sc["properties"]["crt"]["properties"]["scanlines"]["maximum"] == 1);
    CHECK(sc["additionalProperties"] == false);
}

TEST_CASE("window.screen reads and sets the setting, refuses without changing anything, and the renderer follows") {
    TempProject p("script");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    CHECK(eval(e, "window.screen.mode") == "none");
    CHECK(eval(e, "window.screen.crt.mask") == "aperture");
    CHECK(eval(e, "window.screen.composite.standard") == "ntsc");
    for (const char* f : {"screen.crt", "screen.lcd", "screen.composite", "screen.vhs", "screen.text"}) {
        auto sup = e.commands().call("render.supports", Json::object({{"feature", f}}));
        if (sup.ok) CHECK(sup.result["feature"] == f);  // without a GPU the command says so instead
    }
    REQUIRE(e.renderer() != nullptr);
    CHECK(e.renderer()->screen().mode == render::ScreenMode::None);

    // A partial object changes only its keys.
    eval(e, "window.screen = { mode: 'vhs', vhs: { noise: 0.7 } }; 0");
    CHECK(eval(e, "window.screen.mode") == "vhs");
    CHECK(eval(e, "window.screen.vhs.noise").get<double>() == doctest::Approx(0.7));
    CHECK(eval(e, "window.screen.vhs.tracking").get<double>() == doctest::Approx(0.3));
    CHECK(e.renderer()->screen().mode == render::ScreenMode::Vhs);

    // The text screen: a partial object, and a wrong value teaches.
    eval(e,
         "window.screen = { mode: 'text', text: { charset: ' .oO@', colors: 'mono', foreground: [0.2, 1, 0.3] } }; 0");
    CHECK(eval(e, "window.screen.mode") == "text");
    CHECK(eval(e, "window.screen.text.charset") == " .oO@");
    CHECK(eval(e, "window.screen.text.colors") == "mono");
    CHECK(eval(e, "window.screen.text.font") == "builtin:pixel");
    CHECK(eval(e, "window.screen.text.foreground[1]").get<double>() == doctest::Approx(1.0));
    CHECK(e.renderer()->screen().mode == render::ScreenMode::Text);
    CHECK(e.renderer()->screen().text.charset == " .oO@");
    eval(e, "window.screen = { mode: 'vhs' }; 0");
    CHECK(eval(e, "window.screen.text.charset") == " .oO@");  // kept for when the script comes back

    // A wrong value throws and changes nothing.
    auto bad = [&](const std::string& value, const std::string& needle) {
        const Json msg = eval(e, "(() => { try { window.screen = " + value +
                                     "; return 'no error'; } catch (x) { return String(x); } })()");
        INFO(value << " -> " << msg.dump());
        REQUIRE(msg.is_string());
        CHECK(msg.get<std::string>().find(needle) != std::string::npos);
    };
    bad("{ mode: 'lcdd' }", "lcd");
    bad("{ crt: { scanlines: 2 } }", "scanlines");
    bad("{ lcd: { tint: [1, 1] } }", "tint");
    bad("{ composite: { standard: 'secam' } }", "ntsc");
    bad("{ text: { colors: 'duo' } }", "mono");
    bad("{ text: { cellWidth: 1 } }", "cellWidth");
    bad("{ text: { charsett: 'ab' } }", "charset");
    bad("5", "screen");
    CHECK(eval(e, "window.screen.mode") == "vhs");
    CHECK(eval(e, "window.screen.vhs.noise").get<double>() == doctest::Approx(0.7));
    e.shutdown();
}

TEST_CASE("the project's screen is applied when the engine starts") {
    TempProject p("start", R"(, "render": { "screen": { "mode": "lcd", "lcd": { "ghosting": 0.5 } } })");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    REQUIRE(e.renderer() != nullptr);
    CHECK(e.renderer()->screen().mode == render::ScreenMode::Lcd);
    CHECK(e.renderer()->screen().lcd.ghosting == doctest::Approx(0.5f));
    CHECK(eval(e, "window.screen.mode") == "lcd");
    e.shutdown();
}

TEST_CASE("a screenshot at a scale is drawn without the screen, and the setting is back after") {
    TempProject p("shot", R"(, "render": { "screen": { "mode": "crt" } })");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    e.step(1);
    REQUIRE(e.renderer() != nullptr);
    Json args = Json::object({{"path", (p.dir / "s.png").generic_string()}, {"scale", 2}});
    auto r = e.commands().call("game.screenshot", args);
    if (!r.ok) {
        MESSAGE("no screenshot can be taken on this machine's graphics: skipped (" << r.error.dump() << ")");
        return;
    }
    CHECK(r.result["width"] == 640);
    CHECK(r.result["height"] == 360);
    CHECK(e.renderer()->screen().mode == render::ScreenMode::Crt);
    e.shutdown();
}
