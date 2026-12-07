// M80.1: low-resolution rendering in the engine (docs/UPSCALING.md, "Low-resolution rendering"): the project key (parse, round trip,
// schema, teaching errors), window.lowRes, what the renderer is told (its size, the render scale and the upscalers ignored while it is on),
// and the picture it draws (the size of a capture, off = the picture of a build without the feature).
#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <string>

#include "fa/core/fs.h"
#include "fa/render/lowres.h"
#include "fa/render/renderer.h"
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
        dir = fs::make_temp_dir("fa_lowres_test_" + name).value();
        stdfs::create_directories(dir / "scenes");
        std::ofstream(dir / "factoria.json", std::ios::binary)
            << R"({ "format": "factoria.project/1", "name": "Low Res Test", "id": "com.example.lowres",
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

TEST_CASE("project: render.lowRes loads, round-trips and is off by default") {
    TempProject plain("plain");
    auto s = load_project(plain.path());
    REQUIRE(s.ok());
    CHECK(s->lowRes == render::LowResSettings{});
    CHECK_FALSE(s->to_json().contains("render"));  // nothing written for the default

    TempProject set("set", R"(, "render": { "lowRes": { "enabled": true, "width": 256, "height": 224, "scaling": "fit",
        "filter": "sharpBilinear", "pixelAspect": 1.1428, "hud": "native" } })");
    auto t = load_project(set.path());
    REQUIRE_MESSAGE(t.ok(), t.error().message);
    CHECK(t->lowRes.enabled);
    CHECK(t->lowRes.width == 256);
    CHECK(t->lowRes.height == 224);
    CHECK(t->lowRes.scaling == render::LowResScaling::Fit);
    CHECK(t->lowRes.filter == render::LowResFilter::SharpBilinear);
    CHECK(t->lowRes.pixelAspect == doctest::Approx(1.1428f));
    CHECK(t->lowRes.hud == render::LowResHud::Native);
    auto j = t->to_json();
    CHECK(j["render"]["lowRes"]["scaling"] == "fit");
    CHECK(j["render"]["lowRes"]["filter"] == "sharpBilinear");
    CHECK(j["render"]["lowRes"]["hud"] == "native");

    // Written and read again: the same settings.
    const stdfs::path again = set.dir / "again";
    stdfs::create_directories(again / "scenes");
    std::ofstream(again / "factoria.json", std::ios::binary) << j.dump(2);
    std::ofstream(again / "scenes" / "main.scene.json", std::ios::binary) << kScene;
    auto u = load_project(again.generic_string());
    REQUIRE_MESSAGE(u.ok(), u.error().message);
    CHECK(u->lowRes == t->lowRes);

    // Only some keys: the others keep their defaults.
    TempProject some("some", R"(, "render": { "lowRes": { "enabled": true } })");
    auto v = load_project(some.path());
    REQUIRE(v.ok());
    CHECK(v->lowRes.enabled);
    CHECK(v->lowRes.width == 320);
    CHECK(v->lowRes.height == 240);
    CHECK(v->lowRes.scaling == render::LowResScaling::Integer);
    CHECK(v->lowRes.filter == render::LowResFilter::Nearest);
    CHECK(v->lowRes.hud == render::LowResHud::Low);
}

TEST_CASE("project: a wrong render.lowRes teaches with the JSON pointer, the valid values and a did you mean") {
    auto load = [](const char* name, const std::string& block) {
        TempProject p(name, block);
        auto s = load_project(p.path());
        REQUIRE_FALSE(s.ok());
        return s.error().message + " " + s.error().hint;
    };
    std::string text = load("scaling", R"(, "render": { "lowRes": { "scaling": "integr" } })");
    CHECK(text.find("/render/lowRes/scaling") != std::string::npos);
    CHECK(text.find("integer") != std::string::npos);
    text = load("filter", R"(, "render": { "lowRes": { "filter": "sharpBillinear" } })");
    CHECK(text.find("/render/lowRes/filter") != std::string::npos);
    CHECK(text.find("sharpBilinear") != std::string::npos);
    text = load("width", R"(, "render": { "lowRes": { "width": 4 } })");
    CHECK(text.find("/render/lowRes/width") != std::string::npos);
    CHECK(text.find("8 to 4096") != std::string::npos);
    text = load("height", R"(, "render": { "lowRes": { "height": 240.5 } })");
    CHECK(text.find("/render/lowRes/height") != std::string::npos);
    text = load("aspect", R"(, "render": { "lowRes": { "pixelAspect": 9 } })");
    CHECK(text.find("/render/lowRes/pixelAspect") != std::string::npos);
    text = load("key", R"(, "render": { "lowRes": { "widht": 320 } })");
    CHECK(text.find("/render/lowRes/widht") != std::string::npos);
    CHECK(text.find("width") != std::string::npos);
    text = load("type", R"(, "render": { "lowRes": { "enabled": "yes" } })");
    CHECK(text.find("/render/lowRes/enabled") != std::string::npos);
    text = load("obj", R"(, "render": { "lowRes": 320 })");
    CHECK(text.find("/render/lowRes") != std::string::npos);
}

TEST_CASE("project: the schema describes render.lowRes with its enums and ranges") {
    const Json schema = project_json_schema();
    const Json& low = schema["properties"]["render"]["properties"]["lowRes"];
    REQUIRE(low.is_object());
    CHECK(low["properties"]["scaling"]["enum"].size() == 3);
    CHECK(low["properties"]["filter"]["enum"].size() == 3);
    CHECK(low["properties"]["hud"]["enum"].size() == 2);
    CHECK(low["properties"]["width"]["minimum"] == 8);
    CHECK(low["properties"]["width"]["maximum"] == 4096);
    CHECK(low["additionalProperties"] == false);
}

TEST_CASE("window.lowRes reads and sets the setting, refuses without changing anything, and the renderer follows") {
    TempProject p("script");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    CHECK(eval(e, "window.lowRes.enabled") == false);
    CHECK(eval(e, "window.lowRes.width") == 320);
    CHECK(eval(e, "window.lowRes.height") == 240);
    CHECK(eval(e, "window.lowRes.scaling") == "integer");
    CHECK(eval(e, "window.lowRes.filter") == "nearest");
    CHECK(eval(e, "window.lowRes.hud") == "low");
    auto sup = e.commands().call("render.supports", Json::parse(R"({"feature":"lowRes"})"));
    if (sup.ok) CHECK(sup.result["feature"] == "lowRes");  // without a GPU the command says so instead
    REQUIRE(e.renderer() != nullptr);
    CHECK_FALSE(e.renderer()->low_res().enabled);
    const int offW = e.renderer()->render_width();
    const int offH = e.renderer()->render_height();
    CHECK(offW == 320);
    CHECK(offH == 180);

    // A partial object changes only its keys.
    eval(e, "window.lowRes = { enabled: true, width: 160, height: 144 }; 0");
    CHECK(eval(e, "window.lowRes.enabled") == true);
    CHECK(eval(e, "window.lowRes.width") == 160);
    CHECK(eval(e, "window.lowRes.scaling") == "integer");
    CHECK(e.renderer()->low_res().enabled);
    CHECK(e.renderer()->render_width() == 160);
    CHECK(e.renderer()->render_height() == 144);

    // The render scale is ignored while the low resolution is on, and is the player's again after it.
    eval(e, "window.renderScale = 0.5; 0");
    CHECK(eval(e, "window.renderScale") == 0.5);
    CHECK(e.renderer()->render_width() == 160);
    CHECK(e.renderer()->render_height() == 144);
    eval(e, "window.lowRes = { enabled: false }; 0");
    CHECK(e.renderer()->render_width() == 160);  // 0.5 x the design's 320x180
    CHECK(e.renderer()->render_height() == 90);
    eval(e, "window.renderScale = 1; 0");
    CHECK(e.renderer()->render_width() == 320);
    CHECK(e.renderer()->render_height() == 180);

    // A wrong value throws and changes nothing.
    eval(e, "window.lowRes = { enabled: true, width: 200 }; 0");
    auto bad = [&](const std::string& value, const std::string& needle) {
        const Json msg = eval(e, "(() => { try { window.lowRes = " + value +
                                     "; return 'no error'; } catch (x) { return String(x); } })()");
        INFO(value << " -> " << msg.dump());
        REQUIRE(msg.is_string());
        CHECK(msg.get<std::string>().find(needle) != std::string::npos);
    };
    bad("{ scaling: 'integr' }", "integer");
    bad("{ width: 3 }", "8 to 4096");
    bad("{ filter: 'bilinear' }", "linear");
    bad("{ hud: 'both' }", "native");
    bad("{ pixelAspect: -1 }", "pixelAspect");
    bad("{ widht: 100 }", "width");
    bad("5", "lowRes");
    CHECK(eval(e, "window.lowRes.width") == 200);
    CHECK(eval(e, "window.lowRes.scaling") == "integer");
    e.shutdown();
}

TEST_CASE("the project's low resolution is applied when the engine starts, and expand keeps the height") {
    TempProject p("start",
                  R"(, "render": { "lowRes": { "enabled": true, "width": 256, "height": 224, "hud": "native" } })");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    REQUIRE(e.renderer() != nullptr);
    CHECK(e.renderer()->low_res().enabled);
    CHECK(e.renderer()->low_res().hud == render::LowResHud::Native);
    CHECK(e.renderer()->render_width() == 256);
    CHECK(e.renderer()->render_height() == 224);
    auto s = e.commands().call("game.render_stats", Json::object());
    REQUIRE_MESSAGE(s.ok, s.error.dump());
    CHECK(s.result["width"] == 256);
    CHECK(s.result["height"] == 224);
    e.shutdown();
}

TEST_CASE(
    "without a renderer the caps say what a player would see: low resolution follows the scale that will be used") {
    TempProject p("nogfx", R"(, "render": { "lowRes": { "enabled": true, "width": 256, "height": 224 } })");
    EngineConfig c = cfg(p);
    c.graphics = false;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    REQUIRE(e.renderer() == nullptr);
    CHECK(e.upscaler_caps().lowRes);
    // The only scale a run without a renderer can hold is the player's option (a size cannot be held: hold_render_scale refuses), and the
    // low resolution wins over it, as it does with a renderer.
    CHECK(eval(e, "window.renderScale = 0.5; window.renderScale") == 0.5);
    CHECK(e.upscaler_caps().lowRes);
    CHECK(eval(e, "window.upscaler.effectiveMode") == "stretch");
    std::string why;
    CHECK_FALSE(e.hold_render_scale(0.5, &why));  // a size needs a renderer
    CHECK(e.upscaler_caps().lowRes);
    e.shutdown();
}

TEST_CASE("the editor's game view shows the game's low resolution (only the dynamic resolution is left out there)") {
    TempProject p("editor", R"(, "render": { "lowRes": { "enabled": true, "width": 256, "height": 224 } })");
    EngineConfig c = cfg(p);
    c.editorMode = true;
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    REQUIRE(e.renderer() != nullptr);
    CHECK(e.renderer()->low_res().enabled);
    CHECK(e.renderer()->render_width() == 256);
    CHECK(e.renderer()->render_height() == 224);
    e.shutdown();
}

TEST_CASE("low resolution: a capture is the low-resolution picture (hud low), off draws what a build without the "
          "feature draws") {
    TempProject plain("plain_image");
    TempProject low("low_image", R"(, "render": { "lowRes": { "enabled": true, "width": 160, "height": 90 } })");
    std::string err;
    auto picture = [&](const TempProject& p, Image& img) {
        Engine e;
        REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
        const bool ok = e.capture_frame(img, &err);
        e.shutdown();
        return ok;
    };
    Image reference, lowImg;
    if (!picture(plain, reference)) {
        MESSAGE("no picture can be captured on this machine's graphics: the image checks are skipped");
        return;
    }
    CHECK(reference.width == 320);
    CHECK(reference.height == 180);
    REQUIRE(picture(low, lowImg));
    CHECK(lowImg.width == 160);
    CHECK(lowImg.height == 90);
    CHECK(lowImg.rgba != reference.rgba);
}

TEST_CASE("low resolution: a screenshot at a scale is drawn without it, and the setting is back after") {
    TempProject p("shot", R"(, "render": { "lowRes": { "enabled": true, "width": 160, "height": 90 } })");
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
    CHECK(r.result["width"] == 640);  // 2 x the design size, not 2 x the low resolution
    CHECK(r.result["height"] == 360);
    CHECK(e.renderer()->low_res().enabled);
    CHECK(e.renderer()->render_width() == 160);
    CHECK(e.renderer()->render_height() == 90);
    e.shutdown();
}

// hud "native" with a letterboxed picture: the pointer is in design pixels, the camera queries follow the picture, the bars hit nothing.
TEST_CASE("low resolution: with hud native and bars, the camera queries follow the picture and a world Interactable "
          "under a bar "
          "is not hit") {
    TempProject p("pick",
                  R"(, "render": { "lowRes": { "enabled": true, "width": 160, "height": 120, "scaling": "integer",
                                                        "hud": "native" } })");
    // The scene: the camera sees (-160..160, -90..90) at one unit per design pixel. "mid" is at the world origin (the picture's centre),
    // "far" at (-200, 0): outside the camera's view, where the plain linear mapping would put it over the left bar.
    std::ofstream(p.dir / "scenes" / "main.scene.json", std::ios::binary)
        << R"({ "format": "factoria.scene/1", "entities": [
  { "id": "cam", "components": { "Camera": {} } },
  { "id": "mid", "components": { "Transform": { "position": [0, 0] }, "Shape2D": { "size": [40, 40], "color": "#d04020" },
                                 "Interactable": { "kind": "toggle" } } },
  { "id": "far", "components": { "Transform": { "position": [-200, 0] }, "Shape2D": { "size": [60, 60], "color": "#20c040" },
                                 "Interactable": { "kind": "toggle" } } },
  { "id": "sl", "components": { "Transform": { "position": [0, -60] }, "Shape2D": { "size": [100, 10], "color": "#2040d0" },
                                "Interactable": { "kind": "slider" } } } ] })";
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    REQUIRE(e.renderer() != nullptr);
    e.step(2);
    // Integer scaling: 160x120 at 1x, at (80, 30) of the 320x180 design image: bars left and right (80 px) and above and below (30 px).
    REQUIRE(e.renderer()->design_to_view({80, 30}).has_value());
    REQUIRE_FALSE(e.renderer()->design_to_view({40, 90}).has_value());

    // The picture's centre is the world's origin; a point over a bar gives no camera.
    CHECK(eval(e, "camera.screenToWorld({x: 160, y: 90}).x") == doctest::Approx(0.0));
    CHECK(eval(e, "camera.at({x: 160, y: 90}) !== null") == true);
    CHECK(eval(e, "camera.at({x: 40, y: 90}) === null") == true);
    // screenToWorld still answers over a bar (the view extrapolated: 40 px left of the picture's edge is 80 view pixels).
    CHECK(eval(e, "camera.screenToWorld({x: 40, y: 90}).x") == doctest::Approx(-240.0));

    auto click = [&](Vec2 at) {
        for (bool down : {true, false}) {
            e.commands().call("game.input",
                              Json{{"mouse", Json{{"position", Json::array({at.x, at.y})}, {"left", down}}}});
            e.step(1);
        }
    };
    Interactable& mid = *e.world().get<Interactable>(e.world().find("mid"));
    Interactable& far = *e.world().get<Interactable>(e.world().find("far"));
    click({160, 90});  // the picture's centre
    CHECK(mid.on);
    CHECK_FALSE(far.on);
    // "far" is at world x -200, view x -40: the pointer at design x 60 (over the left bar) maps linearly to exactly there, but a bar hits
    // nothing in the world.
    click({60, 90});
    CHECK_FALSE(far.on);

    // ui.state with the pointer resting over a bar (it starts at 0, 0) reports the real rect: the view is 2x wide, so "mid" (40 view pixels)
    // is 20 design pixels wide and 40 * 120/180 high, centred on the picture.
    const Json state = e.commands().call("ui.state", Json::object()).result;
    bool found = false;
    for (const Json& w : state["widgets"]) {
        if (w["id"] != "mid") continue;
        found = true;
        CHECK(w["rect"][2].get<double>() == doctest::Approx(20.0).epsilon(0.01));
        CHECK(w["rect"][0].get<double>() == doctest::Approx(150.0).epsilon(0.01));
    }
    CHECK(found);

    // A slider pressed inside the picture and dragged onto the right bar keeps following the pointer (it saturates at its end).
    Interactable& sl = *e.world().get<Interactable>(e.world().find("sl"));
    auto input = [&](Vec2 at, bool down) {
        e.commands().call("game.input", Json{{"mouse", Json{{"position", Json::array({at.x, at.y})}, {"left", down}}}});
        e.step(1);
    };
    input({160, 130}, true);
    CHECK(sl.value == doctest::Approx(0.5).epsilon(0.05));
    input({260, 130}, true);  // over the right bar, the press goes on
    CHECK(sl.value == doctest::Approx(1.0));
    input({260, 130}, false);
    e.shutdown();
}
